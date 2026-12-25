--!nocheck
-- Long moves of a beast, as the ten devils have them: a special that holds everybody it will hit (grip) and keeps the
-- beast's own small attacks away until it is through (busy), and an ultimate with a scene of its own length (depth).
-- Usage: tools/bin/lune run tests/long
local Harness = require("./harness")
local process = require("@lune/process")

local sim = Harness.server()
local Fight = sim:need("ServerScriptService/Server/Systems/Fight")
local Content = sim:need("ReplicatedStorage/Shared/Content")
local Depth = sim:need("ReplicatedStorage/Shared/Kit/Depth")
local Rounds = sim:need("ReplicatedStorage/Shared/Rules/Rounds")
local Config = sim:need("ReplicatedStorage/Shared/Config")

local passed, failed = 0, 0
local function check(name, ok, more)
	if ok then
		passed += 1
	else
		failed += 1
		print("  FAIL " .. name .. (if more ~= nil then "  " .. tostring(more) else ""))
	end
end

local BEAST = "overlord"
local function stats(power)
	local times = {}
	for _, slot in { "basic", "skill1", "skill2", "burst", "special", "ultimate", "beastUltimate" } do
		times[slot] = 1
	end
	return {
		times = times, health = 1e6, power = power, book = power, share = 0.4, speed = 0, ultimate = 0, beast = BEAST, second = nil, secondShare = 0,
		spells = Content.spellsOf("matchbook"),
	}
end

-- one player in the middle of a wave. race = the player is far ahead
local function arena(power, health, race)
	local log, clock = {}, 0
	local fight = Fight.new({ x = 0, z = 0, radius = 48, now = 0, rng = function() return 0.5 end, emit = function(event, fields) table.insert(log, { t = clock, event = event, e = fields }) end })
	local f = fight:join(7, stats(power))
	f.auto, f.bookAuto, f.beastAuto = false, false, false
	local a = { fight = fight, f = f, log = log, now = function() return clock end }
	function a.run(seconds, each)
		for _ = 1, math.floor(seconds * 20 + 0.5) do
			clock += 0.05
			fight:place(7, 0, 30, 0)
			fight:step(clock, 0.05)
			if each then
				each(clock)
			end
		end
	end
	function a.casts(name, from)
		local out = {}
		for _, item in log do
			if item.event == "cast" and item.e.by == 7 and item.e.attack == name and item.t >= (from or 0) then
				table.insert(out, item)
			end
		end
		return out
	end
	fight:begin(Rounds.get(2, 1), 100, health, race)
	return a
end

local row = Content.beast[BEAST]
local basics = {}
for _, attack in row.chain or { row.basic } do
	basics[attack.id] = true
end
local function basic(a, from) -- when the beast's next small attack began
	for _, item in a.log do
		if item.event == "cast" and item.e.by == 7 and basics[item.e.attack] and item.t >= from then
			return item.t
		end
	end
	return nil
end

-- ───────────────────────── a special that takes its time ─────────────────────────
local before = table.clone(row.special)
row.special.radius, row.special.count, row.special.gap, row.special.warn = 12, 2, 1.1, 2.1
for _, long in { false, true } do
	row.special.busy, row.special.grip = if long then 4.2 else nil, if long then 2.1 else nil
	local a = arena(100, 1e9)
	a.run(4) -- everybody has climbed out
	local foes = {}
	for _, foe in a.fight.foes do
		table.insert(foes, foe)
	end
	table.sort(foes, function(p, q) return p.id < q.id end)
	local inside, edge, outside = foes[1], foes[2], foes[3]
	for i, foe in foes do
		foe.busyUntil, foe.stunUntil, foe.nextAt, foe.strikeAt = 0, 0, 0, 0
		foe.x, foe.z = 0, -30 - i
	end
	inside.x, inside.z, edge.x, edge.z, outside.x, outside.z = 0, 0, 8, 0, 25, 0
	local at = { [inside] = { 0, 0 }, [edge] = { 8, 0 }, [outside] = { 25, 0 } }
	a.f.ready.special, a.f.busyUntil, a.f.beastAt = 0, 0, a.now()
	local t0 = a.now()
	check("the special is cast", a.fight:cast(7, "special", inside.id) == true)
	local moved, stunned = {}, 0
	a.run(1.95, function()
		for foe, spot in at do
			if math.abs(foe.x - spot[1]) + math.abs(foe.z - spot[2]) > 0.3 then
				moved[foe] = true
			end
		end
		stunned += if inside.state == edge.state and inside.stunUntil > a.now() then 1 else 0
	end)
	if long then
		check("whoever stands where it lands stays there", not moved[inside] and not moved[edge])
		check("and shows it", stunned > 30, stunned)
		check("everybody else goes on", moved[outside] == true)
	else
		check("without grip they come closer", moved[inside] == true)
	end
	a.run(3.5)
	local next = basic(a, t0)
	if long then
		check("the beast's small attacks wait until the long move is through", next ~= nil and next >= t0 + 4.15 and next < t0 + 4.6, next and next - t0)
	else
		check("without busy they go on", next ~= nil and next < t0 + 0.6, next and next - t0)
	end
end

-- a boss shakes most of it off, and a wall is no enemy
do
	local a = arena(100, 1e9)
	a.fight:begin({ kind = "captain", boss = "crackbell" }, 100, 1e9)
	a.run(4)
	local boss
	for _, foe in a.fight.foes do
		boss = if foe.boss then foe else boss
	end
	boss.busyUntil, boss.stunUntil = 0, 0
	a.f.ready.special, a.f.busyUntil, a.f.stunUntil = 0, 0, 0
	check("the special finds the boss", a.fight:cast(7, "special", boss.id) == true)
	local held = boss.stunUntil - a.now()
	check("a boss is held for a shorter time", held > 0 and held <= 2.1 * Config.Fight.bossStun + 0.01, held)
end

-- in a race the next wave does not wait for a move whose enemies are gone
do
	local a = arena(1e6, 100, true)
	a.run(2)
	a.f.ready.special, a.f.busyUntil, a.f.beastAt = 0, 0, 0
	if next(a.fight.foes) then
		a.fight:cast(7, "special")
	end
	a.run(2)
	a.fight:begin(Rounds.get(2, 2), 100, 100, true)
	local t0 = a.now()
	a.run(2)
	local first = basic(a, t0)
	check("in a race the beast strikes the next wave at once", first ~= nil and first < t0 + 1.2, first and first - t0)
end
for key in row.special do
	row.special[key] = before[key]
end

-- ───────────────────────── a scene of its own length ─────────────────────────
local own = {
	level = 7, open = 0, hit = 8.6, hold = 13.4, safe = 13.8, after = 10, burn = 0.02, radius = 26, camera = true, realm = true,
	blows = { { at = 0, share = 0.7 }, { at = 0.8, share = 0.3 } },
}
local was = Depth.of
Depth.of = function(id, short)
	return if id == row.ultimate.id and not short then own else was(id, short)
end
row.depth = own
for _, race in { false, true } do
	local word = if race then "in a race" else "in a fight"
	local a = arena(1e6, 100, race)
	a.f.beastAt = 1e9 -- one small attack would be enough for them
	a.run(0.4)
	local n = 0
	for _ in a.fight.foes do
		n += 1
	end
	a.f.ready.ultimate, a.f.busyUntil = 0, 0
	local t0 = a.now()
	check(word .. " a press gives the whole scene", a.fight:cast(7, "ultimate") == true and math.abs(a.f.sceneUntil - t0 - 13.4) < 0.01)
	local fell
	a.run(9.6, function(t)
		local left = 0
		for _, foe in a.fight.foes do
			if foe.hp > 0 then left += 1 end
		end
		fell = fell or (if left < n then t - t0 else nil)
	end)
	check(word .. " everybody stands until its first blow", fell ~= nil and fell >= 8.55 and fell < 8.9, fell)
	check(word .. " nobody can be hurt while it runs", a.f.safeUntil - t0 > 13.4)
end
local a = arena(1e6, 100, true)
a.f.beastAt = 1e9
a.run(0.4)
a.f.ready.ultimate, a.f.busyUntil, a.f.auto = 0, 0, true
a.fight:cast(7, "ultimate", nil, true)
check("by itself it is the short one", a.f.sceneUntil - a.now() < 6)
Depth.of, row.depth = was, nil

print(`long: {passed} checks passed` .. (if failed > 0 then `, {failed} FAILED` else ""))
process.exit(if failed > 0 then 1 else 0)
