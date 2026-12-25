--!nocheck
-- run from the project folder after a build: lune run sounds/make/fight <minutes> <full|light> <on|off> <element> [sound log file]
local Bot = require("../../tests/bot")
local Harness = require("../../tests/harness")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local minutes = tonumber(process.args[1]) or 2
local sim = Harness.server({ quiet = true, strict = false, step = 1 / 60 })
sim.camera.ViewportSize = sim.viewport or sim.camera.ViewportSize
local bot = Bot.new(sim, "Tester", 101, { kind = "hand", dodge = 0.6, seed = 5, element = process.args[4] or "fire" })
-- pretend that the files are uploaded
local Sounds = sim:need("ReplicatedStorage/Shared/Content/Sounds")
for file in Sounds.files do Sounds.files[file] = "file:" .. file end
local get = Harness.client(sim, bot.player)
local Fx = sim:need("StarterPlayer/StarterPlayerScripts/Client/Fx")
local Screen, Sound, State, Run = get("Screen"), get("Sound"), get("State"), get("RunView")
local People = sim:need("ServerScriptService/Server/Systems/People")
local person = People.get(bot.player)
person.profile.settings.effects = process.args[2] or "full"
person.profile.settings.flashes = process.args[3] or "on"
People.changed(person)

local asked, silent, log, moods = {}, {}, {}, {}
local real, realMusic = Sound.play, Sound.music
Sound.play = function(name, o)
	asked[name] = (asked[name] or 0) + 1
	local root = bot.player.Character and bot.player.Character:FindFirstChild("HumanoidRootPart")
	if root then -- nobody closes the library in this test, and it keeps the camera
		sim.camera.CFrame = roblox.CFrame.new(root.CFrame.Position + roblox.Vector3.new(0, 9, 17))
	end
	local ok = real(name, o)
	if ok then
		-- the voice that was just started is the one with the newest region
		local at = o and o.at
		if type(at) == "function" then at = at() end
		local eye = sim.camera.CFrame.Position
		local far = if typeof(at) == "CFrame" then (at.Position - eye).Magnitude elseif at then (at - eye).Magnitude else 0
		table.insert(log, string.format("%.3f\t%s\t%.3f\t%s\t%s\t%s\t%.0f", sim.now, name, (o and o.volume) or 1, tostring(o and o.pitch or 1), tostring(o and o.step or 0), tostring(o and o.heavy or false), far))
	else
		silent[name] = (silent[name] or 0) + 1
		local at = o and o.at
		if type(at) == "function" then at = at() end
		if silent[name] <= 1 then print("silent", string.format("%.2f", sim.now), name, tostring(at), tostring(sim.camera.CFrame.Position), type(ok)) end
	end
	return ok
end
Sound.music = function(name, mood)
	table.insert(log, string.format("%.3f\t#music\t%s\t%s", sim.now, tostring(name), tostring(mood)))
	return realMusic(name, mood)
end
local played = {}
local realPlay = Fx.play
Fx.play = function(id, ...) played[id] = (played[id] or 0) + 1 return realPlay(id, ...) end
local most, mostSounds = 0, 0
local before = os.clock()
for step = 1, minutes * 60 do
	Bot.play(sim, { bot }, 1)
	if bot.phase == "hub" and bot.setsOut then -- the way to the door is longer than the test player thinks
		bot:ask("EnterLevel", 1)
	end
	most = math.max(most, Fx.count())
	local on = 0
	for _, s in sim.game:GetService("SoundService"):GetDescendants() do if s:IsA("Sound") then on += 1 end end
	mostSounds = math.max(mostSounds, on)
end
print(string.format("%d minutes took %.1f s, level %s, low %s calm %s", minutes, os.clock() - before, tostring(bot.view.level), tostring(Screen.low()), tostring(Screen.calm())))
local kinds = {}
for _, e in sim.errors do local k = tostring(e):sub(1, 260); kinds[k] = (kinds[k] or 0) + 1 end
print("errors", #sim.errors)
local shown = 0
for k, n in kinds do shown += 1 if shown < 14 then print("  ", n, k) end end
local function list(t) local l = {} for k, n in t do table.insert(l, k .. "×" .. n) end table.sort(l) return table.concat(l, ", ") end
print("effects", list(played))
print("without an effect file:")
for id in played do if not Fx.has(id) then print("   ", id) end end
print("sounds asked for", list(asked))
local missing = {}
for name in asked do
	local word = name:match("^%w+%.(%a+)")
	if not Sounds.list[name] and not Sounds.words[name] and not (word and Sounds.words[word:lower()]) then table.insert(missing, name) end
end
print("UNKNOWN sounds:", table.concat(missing, " "))
print("not played (too many at once, too soon or too far):", list(silent))
print("most effects at once", most, "most loops", mostSounds)
if process.args[5] then fs.writeFile(process.args[5], table.concat(log, "\n")) end
