--!nocheck
-- run from the project folder after a build: lune run sounds/make/attacks <boss,boss,...> [low]
-- Every attack of a boss by itself, and every sound of it: when it begins against the blow, how long it is, and whether it was played.
-- Attacks that come several times in a row are shown for the first and the last time.
local process = require("@lune/process")
local Harness = require("../../tests/harness")
local LOW = process.args[2] == "low"
local sim = Harness.new({ quiet = true })
sim:start("ServerScriptService/Server")
sim:run(0.2)
local V3, CF = sim.env.Vector3, sim.env.CFrame
local me = sim:join("Tester", 101)
sim:run(0.5)
local Sounds = sim:need("ReplicatedStorage/Shared/Content/Sounds")
for file in Sounds.files do Sounds.files[file] = "file:" .. file end
local get = Harness.client(sim, me)
local Rigs, Sound, Painter = get("Rigs"), get("Sound"), get("Painter")
local Fx = sim:need("StarterPlayer/StarterPlayerScripts/Client/Fx")
local Content = sim:need("ReplicatedStorage/Shared/Content")
get("Screen").low = function() return LOW end
sim:run(8, 1 / 20)

local log, start, on = {}, 0, false
local real = Sound.play
local function long(name, pitch)
	local one = Sounds.list[name]
	if not one then return 0 end
	local most = 0
	for _, cut in one.cuts or {} do most = math.max(most, cut[2] - cut[1]) end
	most /= (one.pitch or 1) * (pitch or 1)
	for _, more in one.also or {} do most = math.max(most, (more.at or 0) + long(more.name, (more.pitch or 1) * (pitch or 1))) end
	return most
end
local inside = 0 -- the layers of a sound are not told again
Sound.play = function(name, o)
	local ok = real(name, o)
	if on and not string.find(name, "^world%.") and name ~= "seal.hum" and name ~= "fire.crackle" then table.insert(log, { t = sim.now - start, name = name, ok = ok, long = if o and o.seconds then o.seconds else long(name, o and o.pitch), weight = (Sounds.list[name] or {}).weight or 1, volume = ((Sounds.list[name] or {}).volume or 1) * (o and o.volume or 1) }) end
	return ok
end
local to = V3.new(0, 0, -20)
sim.camera.CFrame = CF.lookAt(V3.new(0, 11, 12), to)
Painter.limit = 1e9
for id in string.gmatch(process.args[1] or "dob", "[^,]+") do
	local boss = Content.boss[id]
	if not boss then print("no such boss", id) continue end
	print("######", id, boss.name, boss.element or boss.magic or "")
	local rig = Rigs.spawn("Bosses", id, { at = CF.new(), detail = 3 })
	for _, attack in boss.attacks do
		local times = attack.hunt or 1
		for _, n in if times > 1 then { 1, times } else { 0 } do
			local hit = attack.warn or 1
			local spots = {}
			for k = 1, attack.spots or attack.count or 6 do table.insert(spots, to + V3.new(math.cos(k * 2.2) * 9, 0, math.sin(k * 2.2) * 9)) end
			local socket = function(name) local ok, at = pcall(function() return rig:socket(name or "Hand") end) return if ok and at then at else CF.new(0, 7, 0) end
			local c = setmetatable({
				attack = attack, color = Content.magic(boss), root = CF.new(), home = CF.new(), to = to, hit = hit, spots = spots, hits = { { t = hit, at = to, big = true } }, seed = 311,
				power = 1, mine = false, enemy = true, low = LOW, calm = false, arena = 48, centre = V3.new(0, 0, -10), way = 1, n = if n > 0 then n else nil,
				socket = socket, bone = function(name) local ok, at = pcall(function() return rig:bone(name) end) return if ok and at then at else CF.new(0, 4, 0) end,
				target = function() return to end,
			}, { __index = function(_, key) return if key == "from" then socket(nil) else nil end })
			rig:play(attack.clip or "attack", { hit = hit })
			start, on = sim.now, true
			local entry = Fx.entry(attack.fx or attack.id)
			local length = entry and (if type(entry.length) == "function" then entry.length(c) else entry.length) or 0
			Fx.play(attack.fx or attack.id, c)
			sim:run(math.max(length, hit) + 0.6, 1 / 30)
			on = false
			local text = {}
			table.sort(log, function(a, b) return a.t < b.t end)
			for _, l in log do
				table.insert(text, string.format("%s%+.2f %s (%.1f s, %.1f)", if l.ok then "" else "!!", l.t - hit, string.gsub(l.name, "^" .. id .. "%.", "."), l.long, l.volume))
			end
			print(string.format("%-14s %s%s blow %.2f, ends %.2f, r %s x%s: %s", string.gsub(attack.id, "^" .. id .. "%.", ""), attack.shape or "", if n > 0 then " #" .. n .. "/" .. times else "", hit, length, tostring(attack.radius or attack.range), string.format("%.1f", attack.damage or 0), table.concat(text, " | ")))
			table.clear(log)
			sim:run(0.8, 0.1)
		end
	end
	rig:Destroy()
	Fx.clear()
	sim:run(0.5, 0.1)
end
print("errors", #sim.errors, sim.errors[1])
