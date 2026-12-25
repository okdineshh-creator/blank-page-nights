--!nocheck
-- run from the project folder after a build: lune run sounds/make/clock
-- "time.stop" and "time.go": the music runs down and goes silent with everything that hums, new sounds are heard as always,
-- and afterwards the song goes on where it stood.
local Bot = require("../../tests/bot")
local Harness = require("../../tests/harness")
local roblox = require("@lune/roblox")
local sim = Harness.server({ quiet = true, strict = false, step = 1 / 30 })
local bot = Bot.new(sim, "Tester", 101, { kind = "hand", dodge = 0.6, seed = 5, element = "earth" })
local Sounds = sim:need("ReplicatedStorage/Shared/Content/Sounds")
for file in Sounds.files do Sounds.files[file] = "file:" .. file end
local get = Harness.client(sim, bot.player)
local Sound = get("Sound")
sim:run(14)
local V = roblox.Vector3
local eye = sim.camera.CFrame.Position
local function named(name)
	local cut = Sounds.list[name].cuts[1][1]
	for _, d in sim.game:GetService("Workspace"):GetDescendants() do
		if d.ClassName == "Sound" and d.Parent.Name == "Voice" and math.abs(d.PlaybackRegion.Min - cut) < 0.01 and d.Volume > 0 then return d end
	end
	return nil
end
local function state(title)
	local text = {}
	for _, s in sim.game:GetService("SoundService"):GetDescendants() do
		if s.ClassName == "Sound" and (string.find(s.Name, "calm") or string.find(s.Name, "^Air")) then
			table.insert(text, string.format("%s %.2f at %.2f", s.Name, s.Volume, s.PlaybackSpeed))
		end
	end
	local name, at = Sound.song()
	for _, n in { "forge.boil", "halfpast.aura", "halfpast.transform", "halfpast.strike" } do
		local d = named(n)
		if d then table.insert(text, string.format("%s %.2f at %.2f", n, d.Volume, d.PlaybackSpeed)) end
	end
	print(string.format("%-22s %s %.2f  %s", title, tostring(name), at or 0, table.concat(text, ", ")))
end
local function keepOn() Sound.play("forge.boil", { at = eye + V.new(0, 0, -10), seconds = 2 }) end
for _ = 1, 3 do keepOn() sim:run(0.5) end
state("before")
print("for somebody who only watches", Sound.play("time.stop", { volume = 0.5 }))
print("for the owner", Sound.play("time.stop", { volume = 1 }))
local t0 = sim.now
for i = 1, 6 do sim:run(0.1) state(string.format("stopped %.1f s", sim.now - t0)) end
keepOn()
Sound.play("halfpast.aura", { at = eye + V.new(0, 0, -8), seconds = 3 })
Sound.play("halfpast.transform", { at = eye + V.new(0, 0, -8) })
sim:run(0.4)
state("new sounds in it")
keepOn()
sim:run(0.6)
Sound.play("time.go", { volume = 1 })
t0 = sim.now
for i = 1, 6 do keepOn() sim:run(0.2) state(string.format("runs again %.1f s", sim.now - t0)) end
Sound.play("time.stop", { seconds = 1 })
sim:run(0.9) state("stop of 1 s, 0.9 s")
sim:run(1.1) state("without time.go, 2 s")
print("errors", #sim.errors, sim.errors[1])
