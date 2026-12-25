--!nocheck
-- Ultimates by rarity on the server alone: when each blow lands, how much it all adds up to, how long the ground burns,
-- when enemies may move again, and that a wild beast's fire only hurts whoever stands in it.
-- Usage: tools/bin/lune run tests/deep
local Harness = require("./harness")
local process = require("@lune/process")

local sim = Harness.server()
local Fight = sim:need("ServerScriptService/Server/Systems/Fight")
local Content = sim:need("ReplicatedStorage/Shared/Content")
local Depth = sim:need("ReplicatedStorage/Shared/Kit/Depth")
local Net = sim:need("ReplicatedStorage/Shared/Net")

local passed, failed = 0, 0
local function check(name, ok, more)
	if ok then
		passed += 1
	else
		failed += 1
		print("  FAIL " .. name .. (if more then "  " .. tostring(more) else ""))
	end
end
local function near(a, b, room)
	return math.abs(a - b) <= room
end

local POWER = 1000
local function stats(beast)
	local spells = Content.spellsOf("matchbook")
	local times = {}
	for _, slot in { "basic", "skill1", "skill2", "burst", "special", "ultimate", "beastUltimate" } do
		times[slot] = 1
	end
	return { times = times, health = 5000, power = POWER, book = POWER, share = 0.4, speed = 0, ultimate = 0, beast = beast, second = nil, secondShare = 0, spells = spells }
end

local function arena(beast)
	local log, clock = {}, 0
	local fight = Fight.new({ x = 0, z = 0, radius = 48, now = 0, rng = function() return 0.5 end, emit = function(event, fields) table.insert(log, { t = clock, event = event, e = fields }) end })
	local f = fight:join(7, stats(beast))
	f.auto, f.bookAuto, f.beastAuto = false, false, false
	local at = { x = 0, z = 18 }
	local function run(seconds)
		for _ = 1, math.floor(seconds * 20 + 0.5) do
			clock += 0.05
			fight:place(7, at.x, at.z, 0)
			fight:step(clock, 0.05)
		end
	end
	return { fight = fight, f = f, log = log, run = run, at = at, now = function() return clock end }
end

local function only(log, event, more)
	local out = {}
	for _, item in log do
		if item.event == event and (not more or more(item.e)) then table.insert(out, item) end
	end
	return out
end

-- one boss that stands still and never dies
local function dummy(a)
	a.fight:begin({ kind = "captain", boss = "crackbell" }, 100, 1e9)
	local foe
	for _, one in a.fight.foes do foe = one end
	foe.attacks, foe.phases, foe.x, foe.z = {}, {}, 0, 0
	return foe
end

print("ultimate of          hit  hold  blows  ground  damage")
for _, beast in Content.beasts do
	local a = arena(beast.id)
	dummy(a)
	a.f.beastAt = 1e9 -- its own small attacks would get in the way
	a.run(3)
	table.clear(a.log)
	local start = a.now()
	check(beast.id .. " casts", a.fight:cast(7, "ultimate"))
	local depth = Depth.of(beast.ultimate.id, false)
	check(beast.id .. " holds the enemies", near(a.fight.holdUntil - start, depth.hold, 0.06), a.fight.holdUntil - start)
	check(beast.id .. " keeps the caster safe", near(a.f.safeUntil - start, depth.safe, 0.06) and depth.safe >= depth.hold)
	a.run(18)
	local blows = only(a.log, "hit", function(e) return not e.burn end)
	local ticks = only(a.log, "hit", function(e) return e.burn end)
	local starts = only(a.log, "burn")
	local total = 0
	for _, item in only(a.log, "hit") do total += item.e.n end
	total /= POWER
	check(beast.id .. " number of blows", #blows == #depth.blows, #blows)
	for i, blow in depth.blows do
		check(`{beast.id} blow {i} on time`, blows[i] and near(blows[i].t - start, depth.hit + blow.at, 0.11), blows[i] and blows[i].t - start)
	end
	check(beast.id .. " ground", #starts == (if depth.burn > 0 then 1 else 0), #starts)
	if depth.burn > 0 then
		local last = depth.blows[#depth.blows].at
		check(beast.id .. " burns on time", near(ticks[1].t - start, depth.hit + last + 0.75, 0.16), ticks[1].t - start)
		check(beast.id .. " stops burning", ticks[#ticks].t - start <= depth.hit + depth.after + 0.06, ticks[#ticks].t - start)
	end
	local want = beast.ultimate.damage * (1 + depth.burn * 0.75 * #ticks)
	check(beast.id .. " damage", near(total, want, want * 0.03), total)
	print(string.format("%-18s %4.1f %5.1f %5d %7.1f %7.1f", beast.id, depth.hit, depth.hold, #blows, if #ticks > 0 then ticks[#ticks].t - blows[1].t else 0, total))
end

-- rarer is always stronger: among the beasts of the forge, and among those that follow a player home. The two families are
-- not held against each other, because a tier's strength comes from its share of your power
local function climbs(title, order, mine)
	local by, before = {}, nil
	for _, beast in Content.beasts do
		if mine(beast) then by[beast.rarity] = beast.ultimate end
	end
	for _, rarity in order do
		local u = by[rarity]
		check(`{title}: {rarity} exists`, u ~= nil)
		if before and u then
			check(`{title}: {rarity} hits harder`, u.damage > before.damage and u.damage / u.cooldown >= before.damage / before.cooldown - 0.01, u.damage / u.cooldown)
		end
		before = u
	end
end
climbs("forge", { "uncommon", "rare", "epic", "legendary", "mythic" }, function(beast) return beast.tier == nil end)
climbs("tiers", { "common", "uncommon", "rare", "legendary" }, function(beast) return beast.tier ~= nil end)

-- auto-farm uses the short one in waves and the whole scene on a captain
do
	local a = arena("overlord")
	a.f.auto = true
	a.fight:begin({ kind = "wave", knights = { ringer = 4 } }, 100, 1e9)
	a.run(1.5)
	table.clear(a.log)
	a.fight:cast(7, "ultimate")
	local cast = only(a.log, "cast", function(e) return e.attack == "overlord.ultimate" end)[1]
	check("short on a wave", cast and cast.e.short == true)
	a.run(4)
	check("short leaves no fire", #only(a.log, "burn") == 0)
	local b = arena("overlord")
	b.f.auto = true
	dummy(b)
	b.run(3)
	b.fight:cast(7, "ultimate")
	check("whole on a captain", (only(b.log, "cast", function(e) return e.attack == "overlord.ultimate" end)[1] or { e = { short = true } }).e.short == nil)
end

-- the ground burns on into the next round, and hurts who comes in
do
	local a = arena("overlord")
	dummy(a)
	a.run(3)
	a.f.beastAt = 1e9
	a.fight:cast(7, "ultimate")
	a.run(4.6)
	table.clear(a.log)
	a.fight:begin({ kind = "wave", knights = { ringer = 4 } }, 100, 1e9)
	for _, foe in a.fight.foes do foe.x, foe.z = 2, 2 end
	a.run(3)
	check("fire waits for the next round", #only(a.log, "hit", function(e) return e.burn end) > 4)
end

-- the wild Overlord: standing in its fire hurts, leaving it does not
for _, stay in { true, false } do
	local a = arena(nil)
	a.fight:begin({ kind = "wild", beast = "overlord" }, 100, 1e9)
	local foe
	for _, one in a.fight.foes do foe = one end
	foe.attacks, foe.x, foe.z = { Content.attack["overlord.wild3"] }, 0, 0
	a.f.hp, a.f.max = 1e7, 1e7
	local tries = 0
	while #only(a.log, "warn") == 0 and tries < 200 do
		a.run(0.05)
		tries += 1
	end
	foe.attacks = {}
	table.clear(a.log)
	if not stay then a.at.x, a.at.z = 40, 18 end
	a.run(12)
	local hurts = only(a.log, "hurt")
	check("wild fire is announced", #only(a.log, "burn", function(e) return e.id == foe.id end) == 1)
	check(if stay then "staying hurts" else "leaving is safe", if stay then #hurts >= 10 else #hurts == 0, #hurts)
	if stay then
		local whole = 0
		for _, item in hurts do whole += item.e.n end
		print(string.format("standing in the Overlord's fire the whole time costs %.0f%% of the health of a player at its level", whole / 500 * 100))
	end
	table.clear(a.log)
	a.fight:clear()
	a.run(2)
	check("fire goes out with its beast", #only(a.log, "hurt") == 0)
end

print(`deep: {passed} checks passed` .. (if failed > 0 then `, {failed} FAILED` else "") .. `, errors {#sim.errors}`)
process.exit(if failed == 0 and #sim.errors == 0 then 0 else 1)
