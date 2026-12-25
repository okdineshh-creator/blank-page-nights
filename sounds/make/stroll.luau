--!nocheck
-- the proud walk: its own steps instead of the usual ones, a slowed song that comes back by itself, a hum that follows its loudness
local Bot = require("../../bpn/tests/bot")
local Harness = require("../../bpn/tests/harness")
local roblox = require("@lune/roblox")
local sim = Harness.server({ quiet = true, strict = false, step = 1 / 60 })
local bot = Bot.new(sim, "Tester", 101, { kind = "hand", dodge = 0.6, seed = 5, element = "earth" })
local Sounds = sim:need("ReplicatedStorage/Shared/Content/Sounds")
for file in Sounds.files do Sounds.files[file] = "file:" .. file end
local get = Harness.client(sim, bot.player)
local Sound = get("Sound")
sim:run(6)
local Heard = sim:need("StarterPlayer/StarterPlayerScripts/Client/Fx/Common/Heard")
local calm, group
for _, d in sim.game:GetService("SoundService"):GetDescendants() do
	if d.Name == "city.calm" then calm = d end
	if d.ClassName == "SoundGroup" and d.Name == "Music" then group = d end
end
local eye = sim.camera.CFrame.Position
local place = eye + roblox.Vector3.new(0, 0, -20)
local counts = {}
local play = Sound.play
Sound.play = function(name, o)
	local did = play(name, o)
	if did then counts[name] = (counts[name] or 0) + 1 end
	return did
end
local function hum()
	for _, d in sim.game:GetService("Workspace"):GetDescendants() do
		if d.ClassName == "Sound" and d.Parent.Name == "Voice" and d.Looped and d.Volume > 0 and d.PlaybackSpeed < 0.7 and math.abs(d.PlaybackRegion.Min - 38.774) < 0.01 then
			return string.format("%.2f at %.3f", d.Volume, d.PlaybackSpeed)
		end
	end
	return "none"
end
local function state(what)
	local low, hall = group:FindFirstChildOfClass("EqualizerSoundEffect"), group:FindFirstChildOfClass("ReverbSoundEffect")
	print(string.format("%-28s", what), "music speed", string.format("%.3f", calm.PlaybackSpeed), "bass", string.format("%.1f", low.LowGain), "hall", hall.Enabled, "hum", hum())
end
state("before")
local t0, nextStep, asked = sim.now, 0.3, -1
Sound.play("stroll.on", { at = place })
while sim.now - t0 < 6 do
	local t = sim.now - t0
	Sound.slow(0.85)
	Sound.level("stroll.hum", math.min(1, t / 4))
	if t - asked > 0.5 then asked = t; Sound.play("stroll.hum", { at = place, seconds = 1 }) end
	if t > nextStep then nextStep += 0.62; Sound.play("stroll.step", { at = place }); Heard.step(place) end
	sim:run(1 / 60)
	if math.abs(t - 1) < 0.009 or math.abs(t - 5) < 0.009 then state(string.format("walking for %.0f s", t)) end
end
sim:run(0.2) state("0.2 s after")
sim:run(1.5) state("1.7 s after")
sim:run(1.5) state("3.2 s after")
Heard.step(place)
local text = {}
for name, n in counts do table.insert(text, name .. " " .. n) end
table.sort(text)
print(table.concat(text, ", "))
table.clear(counts)
t0 = sim.now
while sim.now - t0 < 3.5 do
	Sound.lesson()
	sim:run(1 / 60)
end
state("lesson, 3.5 s")
sim:run(0.5)
state("0.5 s after")
sim:run(1.2)
state("1.7 s after")
text = {}
for name, n in counts do table.insert(text, name .. " " .. n) end
table.sort(text)
print("lesson:", table.concat(text, ", "))
print("errors", #sim.errors, sim.errors[1])
