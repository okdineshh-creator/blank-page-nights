--!nocheck
-- run from the project folder after a build: lune run sounds/make/devil <id> [other]
-- One of the ten devils by itself: every attack, then the whole ultimate, with the time, the length and the end of every sound.
-- "!!" stands where a sound was asked for and not played. The hum and the fires of the town are left out.
-- "other": as somebody sees it who only stands by, on the Light setting.
local process = require("@lune/process")
local Harness = require("../../tests/harness")
local ID, OTHER = process.args[1] or "deadweight", process.args[2] == "other"
local sim = Harness.new({ quiet = true })
local row = sim:need("ReplicatedStorage/Shared/Content/Ten/" .. ID)
row.open = true
sim:start("ServerScriptService/Server")
sim:run(0.2)
local V3, CF = sim.env.Vector3, sim.env.CFrame
local me = sim:join("Tester", 101)
sim:run(0.5)
local Sounds = sim:need("ReplicatedStorage/Shared/Content/Sounds")
for file in Sounds.files do Sounds.files[file] = "file:" .. file end
local get = Harness.client(sim, me)
local Painter, Stage, Rigs, Sound = get("Painter"), get("Stage"), get("Rigs"), get("Sound")
local Fx = sim:need("StarterPlayer/StarterPlayerScripts/Client/Fx")
local Content = sim:need("ReplicatedStorage/Shared/Content")
local Depth = sim:need("ReplicatedStorage/Shared/Kit").Depth
get("Screen").low = function() return OTHER end
sim:run(10)

local log, start, on = {}, 0, false
local real = Sound.play
local function long(name, pitch)
	local one = Sounds.list[name]
	if not one then return 0 end
	local most = 0
	for _, cut in one.cuts or {} do most = math.max(most, cut[2] - cut[1]) end
	most /= (if type(one.pitch) == "number" then one.pitch else 1) * (pitch or 1)
	for _, more in one.also or {} do most = math.max(most, (more.at or 0) + long(more.name, (more.pitch or 1) * (pitch or 1))) end
	return most
end
Sound.play = function(name, o)
	local ok = real(name, o)
	if on and not string.find(name, "^world%.") and name ~= "seal.hum" and name ~= "fire.crackle" then table.insert(log, { t = sim.now - start, name = name, ok = ok, long = if o and o.seconds then o.seconds else long(name, o and o.pitch) }) end
	return ok
end
local hush = Sound.hush
Sound.hush = function(s) if on then table.insert(log, { t = sim.now - start, name = "- - silence - -", ok = true, long = s or 0.22 }) end return hush(s) end
local function show(title, till)
	print(string.format("== %s (%.2f s)", title, till))
	table.sort(log, function(a, b) return a.t < b.t end)
	local last, count = 0, {}
	for _, l in log do
		count[l.name] = (count[l.name] or 0) + 1
		if l.t - last > 0.3 and l.t < till then print(string.format("      nothing sounds for %.2f s", l.t - last)) end
		last = math.max(last, l.t + l.long)
		if count[l.name] <= 3 then print(string.format(" %s %6.2f  %-24s %.2f s, ends %.2f%s", if l.ok then "  " else "!!", l.t, l.name, l.long, l.t + l.long, if l.t + l.long > till + 1.5 then "  LONG" else "")) end
	end
	for name, n in count do if n > 3 then print("      ", name, n, "times") end end
	table.clear(log)
end
local to = V3.new(0, 0, -20)
sim.camera.CFrame = CF.lookAt(V3.new(0, 11, 26), to)
local info = Content.beast[ID]
local adult = Rigs.spawn("Beasts", ID, { at = CF.new(), detail = 3 })
local function cast(attack, hit)
	adult.at = CF.new()
	return setmetatable({
		attack = attack, color = Content.magic(info), root = CF.new(), start = CF.new(), home = CF.new(3, 0, 5), to = to, hit = hit, enemy = false,
		hits = { { t = hit, at = to, big = false } }, spots = { to, to + V3.new(5, 0, 3), to + V3.new(-6, 0, -2) }, seed = 3, power = 1, mine = not OTHER, low = OTHER,
		calm = false, arena = 48, centre = V3.new(0, 0, -10), radius = attack.radius, target = function() return to end,
		socket = function(name) return adult:socket(name) end, bone = function(name) return adult:socket(name) end,
	}, { __index = function(t, key) return if key == "from" then t.socket(nil) else nil end })
end
local attacks = { row.basic, row.special }
for _, wild in if row.wild then row.wild.attacks else {} do table.insert(attacks, wild) end
for _, attack in attacks do
	adult:play(attack.clip or (if attack == row.basic then "attack" else "special"), { hit = attack.warn })
	local c = cast(attack, attack.warn or 0.4)
	local entry = Fx.entry(attack.id)
	local length = entry and entry.length
	start, on = sim.now, true
	Fx.play(attack.id, c)
	sim:run(3.5, 1 / 30)
	on = false
	show(attack.id .. string.format(", hits at %.2f", attack.warn or 0.4), if type(length) == "function" then length(c) else length or 0)
end
sim:run(2, 0.1)
Fx.clear()
sim:run(1, 0.1)
local depth = Depth.of(ID .. ".ultimate", false)
local c = cast(row.ultimate, depth.hit)
Painter.limit = 1e9
start, on = sim.now, true
local begun = Stage.ultimate(c, { beast = ID, rig = adult })
sim:run(depth.hold + 3, 1 / 30)
on = false
local blows = {}
for _, blow in depth.blows do table.insert(blows, string.format("%.2f", depth.hit + blow.at)) end
show(ID .. ".ultimate" .. (if begun then "" else " (NOT BEGUN)") .. ", blows at " .. table.concat(blows, " "), depth.hold)
print("errors", #sim.errors, sim.errors[1])
