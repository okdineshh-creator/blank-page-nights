--!nocheck
-- Boss fights at exactly the recommended power. Whoever stands in one place and only casts must lose, whoever gets out of
-- the red marks must win, also on a slow phone, and the automatic fight does not dodge for anybody.
-- Usage: tools/bin/lune run tests/bosses [boss id or level] [fights each] [power, 1 = as recommended]
local Bot = require("./bot")
local Harness = require("./harness")
local process = require("@lune/process")

local only, fights, ratio = process.args[1], tonumber(process.args[2]) or 24, tonumber(process.args[3]) or 1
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
-- frame: seconds between two decisions, moves: false = stands in one place, hands: false = the automatic fight does it all
local PLAYERS = {
	still = { react = 0, lag = 0.05, sees = 0, frame = 0.05, moves = false, hands = true },
	auto = { react = 0, lag = 0.05, sees = 0, frame = 0.05, moves = false, hands = false },
	dodge = { react = 0.32, lag = 0.08, sees = 0.92, frame = 0.05, moves = true, hands = true },
	phone = { react = 0.5, lag = 0.16, sees = 0.85, frame = 0.12, moves = true, hands = true },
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
	local clock, marks, log = 0, {}, { hits = 0, warns = 0, open = 0, took = {} }
	local fight, boss
	local me = { x = 0, z = 18, dash = 0, dx = 0, dz = 0, dodgeAt = 0, decide = 0, tx = 0, tz = 18, last = "", lastAt = 0 }
	local radius = Content.area[info.area].ringRadius
	fight = Fight.new({ x = 0, z = 0, radius = radius, now = 0, rng = rng, emit = function(event, e)
		if event == "warn" then
			log.warns += 1
			if rng() < who.sees then
				local attack = Content.attack[e.attack]
				-- the same thing once more: everybody is on their toes
				local ready = if e.attack == me.last and clock - me.lastAt < 3 then 0.5 else 1
				me.last, me.lastAt = e.attack, clock
				table.insert(marks, { from = clock + who.react * ready + who.lag, pieces = Shapes.pieces(attack, {
					x = e.x, z = e.z, face = e.face, tx = e.tx, tz = e.tz, hitAt = e.hitAt, spots = e.spots, arena = radius + 6, way = e.way,
				}) })
			end
		elseif event == "hurt" then
			log.hits += 1
			log.took[e.attack] = (log.took[e.attack] or 0) + e.n / e.max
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
	local nextBasic, combo, lastBasic, nextSkill = 0, 0, 0, 0
	while clock < 240 do
		clock += STEP
		if who.moves and clock >= me.decide then
			me.decide = clock + who.frame
			plan()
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
					if clock >= (f.ready[slot] or 0) + 0.3 and fight:cast(7, slot) then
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
	local sum = { won = 0, time = 0, hits = 0, warns = 0, left = 0, took = {} }
	for i = 1, fights do
		local log = duel(info, stats, who, 7919 * i + 13)
		sum.won += if log.won then 1 else 0
		sum.time += log.time
		sum.hits += log.hits
		sum.warns += log.warns
		sum.left += log.left
		for id, n in log.took do
			sum.took[id] = (sum.took[id] or 0) + n / fights
		end
	end
	return sum
end

for level = 1, 6 do
	for index = 1, Rounds.count(level) do
		local info = Rounds.get(level, index)
		if info.boss and (not only or only == info.boss or tonumber(only) == level) then
			local spec = shared("Rules/Levels").get(level)
			info.area = spec.area.id
			info.health = info.recommended * Rounds.seconds(info) * Config.Fight.efficiency[info.kind]
			local stats = statsFor(level, info.recommended * ratio)
			print(string.format("%s, level %d, recommended %d, power %d, beast %s", info.boss, level, info.recommended, stats.power, stats.beast))
			for _, name in { "still", "auto", "dodge", "phone" } do
				local s = series(info, stats, PLAYERS[name])
				local took = {}
				for id, n in s.took do
					table.insert(took, string.format("%s %.2f", string.match(id, "%.(.+)$"), n))
				end
				table.sort(took)
				print(string.format("  %-6s wins %3d%%  %5.1f s  hits %4.1f of %4.1f marks  left %3d%%   %s", name, s.won / fights * 100, s.time / fights,
					s.hits / fights, s.warns / fights, s.left / fights * 100, table.concat(took, "  ")))
			end
		end
	end
end
