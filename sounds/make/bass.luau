--!nocheck
-- run from the project folder after a build: lune run sounds/make/bass
-- the bass line of the grinding aura: every blow on its beat, in tune with the song, one bass for a full hill
local Bot = require("../../tests/bot")
local Harness = require("../../tests/harness")
local roblox = require("@lune/roblox")
local sim = Harness.server({ quiet = true, strict = false, step = 1 / 60 })
local bot = Bot.new(sim, "Tester", 101, { kind = "hand", dodge = 0.6, seed = 5, element = "earth" })
local Sounds = sim:need("ReplicatedStorage/Shared/Content/Sounds")
for file in Sounds.files do Sounds.files[file] = "file:" .. file end
local get = Harness.client(sim, bot.player)
local Sound = get("Sound")
sim:run(7)
local Bass = sim:need("StarterPlayer/StarterPlayerScripts/Client/Fx/Common/Bass")
local V = roblox.Vector3
local BEAT = 60 / 76
local log = {}
local play = Sound.play
Sound.play = function(name, o)
	local did = play(name, o)
	if string.find(name, "^aura") and name ~= "aura.hum" or string.find(name, "^any.boom") or name == "library.down" then
		table.insert(log, { sim.now, name, did, o and o.pitch or 1, o and o.volume or 1 })
	end
	return did
end
local service = sim.game:GetService("SoundService")
local calm = nil
for _, d in service:GetDescendants() do if d.Name == "city.calm" then calm = d end end
print("song there:", calm ~= nil, "Sound.song():", Sound.song())
local eye = sim.camera.CFrame.Position
local place = eye + V.new(0, 0, -20)

local function clock() -- where the beat is by the module's own reckoning
	local song, s = Sound.song()
	if song ~= "city" then s = sim.game:GetService("Workspace"):GetServerTimeNow() % (96 * BEAT) end
	return s / BEAT
end
local told = 0
local function music(base) -- the time that Roblox tells jumps in steps of 21 ms
	if base and calm then
		told += 1 / 60
		calm.TimePosition = base + math.floor(told / 0.0213) * 0.0213
	end
end
local function run(title, seconds, want, base, others)
	table.clear(log)
	local began, blows, off, bad, steps, last = sim.now, 0, 0, 0, {}, -1
	while sim.now - began < seconds do
		music(base)
		local before = #log
		local hit, step = Bass.at("me", place, want(sim.now - began), true)
		for i = 1, others or 0 do Bass.at("other" .. i, place + V.new(i * 3, 0, 0), 4, false) end
		if step ~= last then
			table.insert(steps, string.format("%.2fs:%d(beat %.2f)", sim.now - began, step, clock() % 4))
			last = step
		end
		for i = before + 1, #log do
			local name = log[i][2]
			if name == "aura.bass" or name == "aura.tap" then
				blows += 1
				local at = clock() % 4
				local near = math.abs(at * 4 - math.floor(at * 4 + 0.02)) / 4 * BEAT
				off = math.max(off, near)
				if hit < 0.3 then bad += 1 end
			end
		end
		sim:run(1 / 60)
	end
	print(title, "blows", blows, "latest", string.format("%.0f ms", off * 1000), "without ring", bad, "steps", table.concat(steps, " "))
end
run("no song, step 1 to 4", 17, function(t) return if t < 3.3 then 1 elseif t < 6.5 then 2 elseif t < 9.7 then 3 else 4 end)
local names = {}
for _, l in log do names[l[2]] = (names[l[2]] or 0) + 1 end
for name, n in names do print("   ", name, n) end
if calm then
	run("song, time from the start of the file", 8, function() return 4 end, 0.9)
	print("    song", Sound.song(), "told", calm.TimePosition - 0.9)
end
run("with 19 others", 4, function() return 4 end, 0.9, 19)
run("song stands still", 4, function() return 4 end)
print("    song", Sound.song())
sim:run(1.1)
table.clear(log)
local t0 = sim.now
while sim.now - t0 < 6.4 do
	for i = 1, 19 do Bass.at("other" .. i, place + V.new(i * 3, 0, 0), 4, false) end
	sim:run(1 / 60)
end
local n = 0
for _, l in log do if l[2] == "aura.bass" or l[2] == "aura.tap" then n += 1 end end
print("only others: blows heard", n, "expected about", math.floor(6.4 / (4 * BEAT) * 6))
print("errors", #sim.errors, sim.errors[1])
