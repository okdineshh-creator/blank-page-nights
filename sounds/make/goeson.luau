--!nocheck
-- run from the project folder after a build: lune run sounds/make/goeson
-- a hum that is asked for again in time goes on: one beginning, no dip, one soft end
local Bot = require("../../tests/bot")
local Harness = require("../../tests/harness")
local roblox = require("@lune/roblox")
local sim = Harness.server({ quiet = true, strict = false, step = 1 / 60 })
local bot = Bot.new(sim, "Tester", 101, { kind = "hand", dodge = 0.6, seed = 5, element = "earth" })
local Sounds = sim:need("ReplicatedStorage/Shared/Content/Sounds")
for file in Sounds.files do Sounds.files[file] = "file:" .. file end
local get = Harness.client(sim, bot.player)
local Sound = get("Sound")
sim:run(12)
local V = roblox.Vector3
local function heard(cut)
	local loud, n = 0, 0
	for _, d in sim.game:GetService("Workspace"):GetDescendants() do
		if d.ClassName == "Sound" and d.Parent.Name == "Voice" and d.Looped and math.abs(d.PlaybackRegion.Min - cut) < 0.01 and d.Volume > 0 then
			loud, n = math.max(loud, d.Volume), n + 1
		end
	end
	return loud, n
end
local only = require("@lune/process").args[1]
local function try(title, name, period, seconds, at, total)
	if only and only ~= string.match(title, "%S+$") then return end
	Sound.stop(name)
	sim:run(1.2)
	local cut = Sounds.list[name].cuts[1][1]
	local start, asked, line, low, top, most = sim.now, -1, {}, 9, 0, 0
	while sim.now - start < total + seconds + 1.5 do
		local t = sim.now - start
		if t < total and (asked < 0 or t - asked >= period) then
			asked = t
			Sound.play(name, { at = at, seconds = seconds })
		end
		sim:run(0.1)
		local v, n = heard(cut)
		most = math.max(most, n)
		if t > 0.5 and t < total then low, top = math.min(low, v), math.max(top, v) end
		if t < 0.45 or t > total and #line < 32 then table.insert(line, string.format("%.2f", v)) end
	end
	print(title, "between", string.format("%.3f and %.3f", low, top), "voices at once", most, "begin and end:", table.concat(line, " "))
end
local eye = sim.camera.CFrame.Position
try("asked in time", "devil.aura", 1.5, 3.5, eye + V.new(0, 0, -10), 9)
try("asked at the last moment", "devil.aura", 3, 3, eye + V.new(0, 0, -10), 9)
try("moving", "devil.aura", 3, 5, function() return eye + V.new(math.sin(sim.now) * 9, 0, -10) end, 9)
print("errors", #sim.errors, sim.errors[1])
