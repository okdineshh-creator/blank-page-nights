--!nocheck
-- Boss fights at exactly the recommended power. Whoever stands in one place, clings to the boss or just runs in circles must
-- lose, whoever gets out of the red marks must win, also on a slow phone, and the automatic fight does not dodge for anybody.
-- Usage: tools/bin/lune run tests/bosses = all twelve, checked.
-- With what did how much damage, but without the checks: tests/bosses <boss id or level> [fights each] [power, 1 = as recommended]
local Bot = require("./bot")
local Harness = require("./harness")
local process = require("@lune/process")

local only, fights, ratio = process.args[1], tonumber(process.args[2]) or 12, tonumber(process.args[3]) or 1
local sim = Harness.server()
local function shared(name)
	return sim:need("ReplicatedStorage/Shared/" .. name)
end
local Fight = sim:need("ServerScriptService/Server/Systems/Fight")
local People, Blank = sim:need("ServerScriptService/Server/Systems/People"), sim:need("ServerScriptService/Server/Systems/Blank")
local Combo, Config, Content, Rounds, Shapes = shared("Rules/Combo"), shared("Config"), shared("Content"), shared("Rules/Rounds"), shared("Rules/Shapes")

local WALK, DASH, DASHES = 20, 62, 0.24
local STEP = 0.05

-- What somebody has who arrives there for the first time: a few ranks, a level or two of the book, a forged beast.
local GEAR = {
	{ book = 2, basic = 2, skill1 = 1, skill2 = 0, burst = 1, rank = "F" },
	{ book = 4, basic = 4, skill1 = 3, skill2 = 1, burst = 2, rank = "E" },
	{ book = 6, basic = 6, skill1 = 5, skill2 = 3, burst = 4, rank = "D" },
	{ book = 8, basic = 8, skill1 = 7, skill2 = 5, burst = 6, rank = "C" },
	{ book = 10, basic = 9, skill1 = 8, skill2 = 7, burst = 7, rank = "C" },
	{ book = 12, basic = 10, skill1 = 9, skill2 = 8, burst = 8, rank = "B" },
}

local function beastOf(rank)
	for _, beast in Content.beasts do
		if beast.rank == rank then
			return beast.id
		end
	end
	return nil
end

local function statsFor(level, power)
	local gear, profile = GEAR[math.min(level, #GEAR)], Blank.new(0)
	profile.book, profile.bookLevel = "matchbook", gear.book
	for _, slot in { "basic", "skill1", "skill2", "burst" } do
		profile.skills[slot] = gear[slot]
	end
	local beast = beastOf(gear.rank)
	profile.beast, profile.beasts[beast] = beast, { star = 0, aspect = "bright", rank = gear.rank }
	local _, now = People.numbers(profile, 0)
	profile.might *= power / now.power
	local _, stats = People.numbers(profile, 0)
	return stats
end

-- react: seconds until a mark is noticed, lag: until the server sees a step or a press, sees: share of marks noticed at all,
-- frame: seconds between two decisions, moves: how it walks, nil = not at all, hands: false = the automatic fight does it all
local PLAYERS = {
	still = { react = 0, lag = 0.05, sees = 0, frame = 0.05, hands = true },
	close = { react = 0, lag = 0.05, sees = 0, frame = 0.05, moves = "close", hands = true }, -- always at its feet
	round = { react = 0, lag = 0.05, sees = 0, frame = 0.05, moves = "round", hands = true }, -- runs round it and never looks
	auto = { react = 0, lag = 0.05, sees = 0, frame = 0.05, hands = false },
	dodge = { react = 0.32, lag = 0.08, sees = 0.92, frame = 0.05, moves = "dodge", hands = true },
	phone = { react = 0.5, lag = 0.16, sees = 0.85, frame = 0.12, moves = "dodge", hands = true },
}

local function gap(ax, az, bx, bz)
	return math.sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
end

local function duel(info, stats, who, seed)
	local state = seed
	local function rng()
		state = state * 16807 % 2147483647
		return (state - 1) / 2147483646
	end
	for _ = 1, 5 do
		rng()
	end
	local clock, marks, told, log = 0, {}, {}, { hits = 0, warns = 0, open = 0, sudden = 0, ultimate = 0, took = {}, gave = {} }
	local fight, boss
	local me = { x = 0, z = 18, dash = 0, dx = 0, dz = 0, dodgeAt = 0, decide = 0, tx = 0, tz = 18, last = "", lastAt = 0 }
	local radius = Content.area[info.area].ringRadius
	fight = Fight.new({ x = 0, z = 0, radius = radius, now = 0, rng = rng, emit = function(event, e)
		if event == "warn" then
			log.warns += 1
			told[e.attack] = told[e.attack] or {}
			table.insert(told[e.attack], { clock, e.hitAt })
			if rng() < who.sees then
				local attack = Content.attack[e.attack]
				-- the same thing once more: everybody is on their toes
				local ready = if e.attack == me.last and clock - me.lastAt < 3 then 0.5 else 1
				me.last, me.lastAt = e.attack, clock
				table.insert(marks, { from = clock + who.react * ready + who.lag, pieces = Shapes.pieces(attack, {
					x = e.x, z = e.z, face = e.face, tx = e.tx, tz = e.tz, hitAt = e.hitAt, spots = e.spots, arena = radius + 6, way = e.way,
				}) })
			end
		elseif event == "open" then
			log.open = clock + e.time
		elseif event == "hurt" then
			log.hits += 1
			log.took[e.attack] = (log.took[e.attack] or 0) + e.n / e.max
			local fair = false -- it was marked on the ground, a boss's blow at least so long before
			for _, mark in told[e.attack] or {} do
				local seen = mark[2] - mark[1]
				fair = fair or (clock >= mark[2] - 0.01 and seen >= (if string.find(e.attack, info.boss, 1, true) then Config.Boss.least - STEP else 0.3))
			end
			log.sudden += if fair then 0 else 1
		elseif event == "hit" and boss and e.id == boss.id then
			log.gave[e.attack] = (log.gave[e.attack] or 0) + e.n / boss.max
			if string.find(e.attack, "ultimate", 1, true) then
				log.now = (log.now or 0) + e.n / boss.max
				log.ultimate = math.max(log.ultimate, log.now)
			end
		end
	end })
	local f = fight:join(7, stats)
	f.auto, f.bookAuto, f.beastAuto = not who.hands, true, true
	fight:begin(info, info.recommended, info.health)
	for _, foe in fight.foes do
		boss = foe
	end
	local function dodge()
		me.dodgeAt = clock + Config.Cast.dodge + 0.1
		fight:dodge(7)
	end
	local function plan()
		local due, safe = Bot.flee(Shapes, marks, me.x, me.z, clock, function(x, z)
			return gap(x, z, 0, 0) < radius - 2
		end, boss, 16)
		if safe then
			me.tx, me.tz = safe.x, safe.z
			if safe.time > due - clock - who.lag and clock >= me.dodgeAt then
				me.dash = clock + DASHES
				dodge()
			end
		elseif due then
			if clock >= me.dodgeAt and due - clock < 0.3 then -- nowhere to go: right through it
				dodge()
			end
		else -- back to a good distance, if the way there is not marked
			local far = gap(me.x, me.z, boss.x, boss.z)
			me.tx, me.tz = me.x, me.z
			if far < 9 or far > 24 then
				local go = (far - 16) / math.max(far, 0.1)
				local x, z = me.x + (boss.x - me.x) * go, me.z + (boss.z - me.z) * go
				if gap(x, z, 0, 0) > radius - 4 then
					x, z = boss.x * -0.4, boss.z * -0.4
				end
				if not Bot.flee(Shapes, marks, x, z, clock, function()
					return false
				end) then
					me.tx, me.tz = x, z
				end
			end
		end
	end
	local function wander()
		local x, z = me.x - boss.x, me.z - boss.z
		if who.moves == "close" then
			me.tx, me.tz = boss.x + x * 0.2, boss.z + z * 0.2
			return
		end
		local way = math.atan2(x, z) + 0.5
		me.tx, me.tz = boss.x + math.sin(way) * 17, boss.z + math.cos(way) * 17
		local out = gap(me.tx, me.tz, 0, 0)
		if out > radius - 3 then
			me.tx, me.tz = me.tx / out * (radius - 3), me.tz / out * (radius - 3)
		end
	end
	local nextBasic, combo, lastBasic, nextSkill = 0, 0, 0, 0
	while clock < 240 do
		clock += STEP
		if who.moves and clock >= me.decide then
			me.decide = clock + who.frame
			if who.moves == "dodge" then
				plan()
			else
				wander()
			end
		end
		local far = gap(me.x, me.z, me.tx, me.tz)
		if far > 0.2 and clock >= f.stunUntil then
			local go = math.min(far, (if clock < me.dash then DASH else WALK) * STEP)
			me.x += (me.tx - me.x) / far * go
			me.z += (me.tz - me.z) / far * go
		end
		fight:place(7, me.x, me.z, 0)
		if who.hands then
			if clock >= nextBasic then
				fight:cast(7, "basic")
				combo = Combo.step(combo, clock - lastBasic)
				lastBasic, nextBasic = clock, clock + Combo.wait(combo, stats.speed) * 1.05
			end
			if clock >= nextSkill then
				for _, slot in { "ultimate", "special", "skill2", "skill1" } do
					local wait = slot == "ultimate" and who.moves == "dodge" and clock > log.open -- it is kept for the moment the boss is out of breath
					if not wait and clock >= (f.ready[slot] or 0) + 0.3 and fight:cast(7, slot) then
						log.now = if slot == "ultimate" then 0 else log.now
						nextSkill = clock + 0.5
						break
					end
				end
			end
		end
		fight:step(clock, STEP)
		for i = #marks, 1, -1 do
			local last = 0
			for _, p in marks[i].pieces do
				last = math.max(last, p.till)
			end
			if clock > last + 0.3 then
				table.remove(marks, i)
			end
		end
		if f.down then
			log.won, log.time, log.left = false, clock, boss.hp / boss.max
			return log
		elseif boss.hp <= 0 then
			log.won, log.time, log.left = true, clock, f.hp / f.max
			return log
		end
	end
	log.won, log.time, log.left = false, clock, 1
	return log
end

local function series(info, stats, who)
	local sum = { won = 0, time = 0, hits = 0, warns = 0, left = 0, sudden = 0, ultimate = 0, took = {}, gave = {} }
	for i = 1, fights do
		local log = duel(info, stats, who, 7919 * i + 13)
		sum.won += (if log.won then 1 else 0) / fights
		sum.ultimate = math.max(sum.ultimate, log.ultimate)
		for _, name in { "time", "hits", "warns", "left", "sudden" } do
			sum[name] += log[name] / fights
		end
		for _, list in { "took", "gave" } do
			for id, n in log[list] do
				sum[list][id] = (sum[list][id] or 0) + n / fights
			end
		end
	end
	return sum
end

local function words(shares) -- what did how much of the damage
	local out = {}
	for id, n in shares do
		if n >= 0.01 then
			table.insert(out, string.format("%s %.2f", string.match(id, "%.(.+)$"), n))
		end
	end
	table.sort(out)
	return table.concat(out, "  ")
end

local passed, failed = 0, 0
local function check(name, ok, note)
	if ok then
		passed += 1
	else
		failed += 1
		print(`FAILED: {name} {note or ""}`)
	end
end

-- Every boss needs different kinds of attacks, or there is a place where none of them reaches.
local function written(boss)
	local shapes, used, kinds = {}, {}, 0
	for _, list in boss.rows do
		for _, row in list do
			for name in string.gmatch(row, "%a+") do
				used[name] = true
				local shape = Content.attack[`{boss.id}.{name}`].shape
				kinds += if shapes[shape] then 0 else 1
				shapes[shape] = true
			end
		end
	end
	check(`{boss.id} has rows for every phase`, #boss.rows == #boss.phases + 1)
	check(`{boss.id} has three kinds of marks`, kinds >= 3, tostring(kinds))
	for id in Content.attack do
		local name = string.match(id, `^{boss.id}%.(%a+)$`)
		check(`{id} is in a row`, not name or used[name])
	end
end

-- wins at the recommended power: at most, at least
local GOALS = { still = { 0, 0.1 }, close = { 0, 0.1 }, round = { 0, 0.5 }, auto = { 0, 0.1 }, dodge = { 0.8, 1 }, phone = { 0.5, 1 } }

local function goals(info)
	local id, line = info.boss, string.format("%-18s", info.boss)
	for _, name in { "still", "close", "round", "auto", "dodge", "phone" } do
		local s, goal = series(info, statsFor(info.level, info.recommended), PLAYERS[name]), GOALS[name]
		line ..= string.format(" %s %3d%%", name, s.won * 100)
		check(`{id}: {name}`, s.won >= goal[1] and s.won <= goal[2], string.format("won %d%%", s.won * 100))
		check(`{id}: no blow without a mark`, s.sudden == 0, name)
		check(`{id}: one ultimate does not win the fight`, s.ultimate <= Config.Boss.ultimate[if info.kind == "captain" then "captain" else "mid"] * 1.15, string.format("%.2f", s.ultimate))
		if name == "dodge" then
			check(`{id}: neither short nor endless`, s.time > 28 and s.time < 65, string.format("%.1f s", s.time))
			line ..= string.format(" in %2d s", s.time)
		end
	end
	local need = Config.Auto.need[if info.kind == "captain" then "captain" else "mid"]
	local s = series(info, statsFor(info.level, info.recommended * need), PLAYERS.auto)
	check(`{id}: the automatic fight wins where it dares to go`, s.won >= 0.9, string.format("%d%% at %.1f times the power", s.won * 100, need))
	print(line .. string.format(", auto at %.1f times %3d%%", need, s.won * 100))
end

local function details(info)
	local stats = statsFor(info.level, info.recommended * ratio)
	print(string.format("%s, level %d, recommended %d, power %d, beast %s", info.boss, info.level, info.recommended, stats.power, stats.beast))
	for _, name in { "still", "close", "round", "auto", "dodge", "phone" } do
		local s = series(info, stats, PLAYERS[name])
		print(string.format("  %-6s wins %3d%%  %5.1f s  hits %4.1f of %4.1f marks  left %3d%%   %s   |   %s", name, s.won * 100, s.time,
			s.hits, s.warns, s.left * 100, words(s.took), words(s.gave)))
	end
end

for level = 1, 6 do
	for index = 1, Rounds.count(level) do
		local info = Rounds.get(level, index)
		if info.boss and (not only or only == info.boss or tonumber(only) == level) then
			info.level, info.area = level, shared("Rules/Levels").get(level).area.id
			info.health = info.recommended * Rounds.seconds(info) * Config.Fight.efficiency[info.kind]
			if only then
				details(info)
			else
				written(Content.boss[info.boss])
				goals(info)
			end
		end
	end
end
if not only then
	print(`bosses: {passed} checks passed, {failed} failed`)
	process.exit(if failed > 0 then 1 else 0)
end
