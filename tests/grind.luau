--!nocheck
-- The pace of loot and the forge, worked out instead of played: when a player gets the first beast, the first S, a free
-- Ultra Luck and the first SS. Chances and prices are the game's own (see looter.luau). Only three things come from outside:
-- how fast a player climbs (CLIMB), how long the walk to the next fight takes, and when the first beast is made.
-- Usage: tools/bin/lune run tests/grind [hours] [players]
local Harness = require("./harness")
local Looter = require("./looter")
local process = require("@lune/process")

local HOURS, PLAYERS = tonumber(process.args[1]) or 30, tonumber(process.args[2]) or 40
local WALK, HOME = 7, 45 -- seconds from one fight to the next, and in the lobby between two runs
local START = 120 -- seconds for the grimoire, the first fight and the clan. Then comes the first beast, and after it the first wave

-- hours of play -> the best open level: the column "level" of tests/weeks (by hand, without Robux). That test plays about as
-- many rounds an hour as this one, its time on the hill included. When the climb changes, run it and copy the column.
local CLIMB = { { 0, 1 }, { 0.32, 2 }, { 0.55, 3 }, { 1, 6 }, { 2, 17 }, { 4, 34 }, { 8, 74 }, { 16, 184 }, { 24, 272 }, { 30, 322 } }

local sim = Harness.new({ quiet = true })
local function shared(name)
	return sim:need("ReplicatedStorage/Shared/" .. name)
end
for _, file in sim.game:GetService("ReplicatedStorage").Shared.Content.Tiers:GetChildren() do
	shared("Content/Tiers/" .. file.Name).open = true -- the pace has to fit with all of them, finished or not
end
local Config, Content, Loot = shared("Config"), shared("Content"), shared("Rules/Loot")

local function climb(hours) -- straight lines between the rows of CLIMB, and the last one goes on
	local i = 2
	while i < #CLIMB and hours >= CLIMB[i][1] do
		i += 1
	end
	local a, b = CLIMB[i - 1], CLIMB[i]
	return math.floor(a[2] + (b[2] - a[2]) * (hours - a[1]) / (b[1] - a[1]))
end

local function inkOf(level, row)
	local waves = if row.kind == "wave" then 1 else Config.Pay[row.kind]
	return Config.Pay.ink * 2.7 ^ math.min(level - 1, 5) * 1.5 ^ math.max(0, level - 6) * waves
end

local function random(seed)
	local state = seed * 7919 + 13
	return function()
		state = state * 16807 % 2147483647
		return (state - 1) / 2147483646
	end
end

local when = {} -- what -> { hours, one for each player that got it }
local sum = { pieces = 0, forges = 0, ultras = 0, trips = 0, away = 0 }
local made, ups, tame = {}, {}, {}
local PART = { 2, 8, 24 } -- hours: what the forge makes until then, and after that until the next one
local parts = {} -- part -> rank -> how many
local best = { hours = 0, forged = 0 } -- how often the strongest beast a player has is one from the forge

for player = 1, PLAYERS do
	local p = Loot.fresh()
	p.beasts, p.bought, p.owned, p.ink, p.rebirths, p.cleared = {}, {}, {}, 0, 0, 0
	p.loot = Loot.starter()
	local looter = Looter.new(sim, p, random(player))
	local seconds, left, round, bonus, had = START, START, 1, 0, {}
	looter.said = function(what)
		if not had[what] then
			had[what] = true
			when[what] = when[what] or {}
			table.insert(when[what], seconds / 3600)
		end
		if Content.rank[what] or what == "devil" then
			local part = 1
			while PART[part] and seconds >= PART[part] * 3600 do
				part += 1
			end
			parts[part] = parts[part] or { all = 0 }
			parts[part][what], parts[part].all = (parts[part][what] or 0) + 1, parts[part].all + 1
		end
	end
	looter.now = 1e6 + seconds
	looter:home(0) -- the sure first beast
	while seconds < HOURS * 3600 do
		looter.now = 1e6 + seconds -- some things need a rest in between
		local level = climb(seconds / 3600)
		p.cleared = level - 1
		local area = Content.openAreas[(level - 1) % #Content.openAreas + 1]
		local row = area.rounds[(round - 1) % #area.rounds + 1]
		seconds += Config.Fight[row.kind] + WALK
		p.ink += inkOf(level, row) * looter:boosts().timesInk
		round += 1
		if looter:round(level, row, bonus) then
			sum.trips += 1
			sum.away += seconds - left
			looter:home(0.35)
			p.ink *= 0.4 -- the rest goes into spells and books
			while p.rebirths < (level - 1) // 6 do -- one every six levels
				p.rebirths += 1
				looter:reborn()
			end
			local id, top = nil, 0
			for beast, own in p.beasts do
				local share = Loot.beastShare(beast, own)
				if share > top then
					id, top = beast, share
				end
			end
			best.hours += (seconds - left) / 3600
			best.forged += if id and not Content.beast[id].tier then (seconds - left) / 3600 else 0
			seconds += HOME
			left, bonus = seconds, 0
		else
			bonus = math.min(1, bonus + 0.04)
		end
	end
	sum.pieces += looter.pieces
	sum.forges += p.forges
	sum.ultras += looter.ultras
	for name, n in looter.made do
		made[name] = (made[name] or 0) + n
	end
	for id, n in p.ups do
		ups[id] = (ups[id] or 0) + n
	end
	for tier, n in looter.tame do
		tame[tier] = (tame[tier] or 0) + n
	end
end

print(`{PLAYERS} players, {HOURS} hours of play each`)
local ORDER = { "beast", "F", "E", "D", "C", "B", "A", "S", "SS", "ultra", "devil", "common", "uncommon", "rare", "legendary" }
local half = {}
for _, what in ORDER do
	local list = when[what] or {}
	table.sort(list)
	half[what] = if #list * 2 >= PLAYERS then list[math.ceil(PLAYERS / 2)] else math.huge
	if #list > 0 then
		print(string.format("  %-9s %3d%% got it, half of them within %5.2f h, first %5.2f h, last %5.2f h",
			what, #list / PLAYERS * 100, list[math.ceil(#list / 2)], list[1], list[#list]))
	end
end
print(string.format("  each: %d pieces an hour, %.1f beasts an hour, home every %.1f minutes, %.1f free Ultra Lucks",
	sum.pieces / PLAYERS / HOURS, sum.forges / PLAYERS / HOURS, sum.away / sum.trips / 60, sum.ultras / PLAYERS))
local words = {}
for _, what in ORDER do
	if made[what] then
		table.insert(words, string.format("%s %.3g%%", what, made[what] / sum.forges * 100))
	end
end
print("  forged: " .. table.concat(words, "  "))
local function share(part, ranks) -- of all that is forged in this part, 0 to 1
	local n = 0
	for _, rank in ranks do
		n += parts[part] and parts[part][rank] or 0
	end
	return n / math.max(1, parts[part] and parts[part].all or 0)
end
for part in parts do
	words = {}
	for _, what in ORDER do
		if share(part, { what }) > 0 then
			table.insert(words, string.format("%s %.0f%%", what, share(part, { what }) * 100))
		end
	end
	print(string.format("    %s %s: %s", if part == 1 then "the first" else `after {PART[part - 1]}`, if PART[part] then `to {PART[part]} hours` else "hours", table.concat(words, "  ")))
end
local follows = 0
words = {}
for _, tier in Content.tiers do
	local n = tame[tier.id] or 0
	follows += n
	table.insert(words, string.format("%s %.2f", tier.name, n / PLAYERS / HOURS))
end
print(string.format("  followed them home, each hour: %s, together %.2f. The best beast is a forged one in %.0f%% of the time",
	table.concat(words, "  "), follows / PLAYERS / HOURS, best.forged / best.hours * 100))
words = {}
for _, row in Content.recipes do
	if ups[row.id] then
		table.insert(words, string.format("%s %.0f", row.name, ups[row.id] / PLAYERS))
	end
end
print("  power-up levels at the end: " .. table.concat(words, "  "))

-- The speed run: somebody far too strong runs through an old level again and again, does nothing else and makes beasts of
-- all of it. The seconds are measured in the real game (14 for a level, 15 until the next run).
local race = { hours = 4, forges = 0, ultras = 0, emblems = 0, follows = 0 }
for player = 1, 12 do
	local p = Loot.fresh()
	p.beasts, p.bought, p.owned, p.ink, p.rebirths, p.cleared = {}, {}, {}, 0, 0, 5
	p.loot = Loot.starter()
	local looter = Looter.new(sim, p, random(100 + player))
	looter.share = Loot.share(100, 1)
	looter.said = function(what)
		race.emblems += if what == "emblem" then 1 / 12 / race.hours else 0
	end
	local seconds, round, area = 0, 0, Content.openAreas[2]
	while seconds < race.hours * 3600 do
		looter.now = 1e6 + seconds
		seconds += 14 / #area.rounds
		round += 1
		if looter:round(2, area.rounds[(round - 1) % #area.rounds + 1], math.min(1, round * 0.04)) then
			looter:home(0)
			seconds, round = seconds + 15, 0
		end
	end
	race.forges += p.forges / 12 / race.hours
	race.ultras += looter.ultras / 12 / race.hours
	race.follows += p.follows / 12 / race.hours
end
print(string.format("  a speed runner on level 2, each hour: %.0f beasts, %.1f free Ultra Lucks, %.1f beasts that follow, %.2f Devil Emblems", race.forges, race.ultras, race.follows, race.emblems))

-- What we promise. Only checked for a run that is long enough.
if HOURS >= 30 then
	local bad = 0
	local function need(ok, words)
		if not ok then
			bad += 1
			print("  TOO FAR OFF: " .. words)
		end
	end
	need(half.beast < 0.1, "the first beast within 6 minutes")
	need(half.E < 0.3 and half.D < 0.8 and half.C < 2 and half.B < 3, "every rank has its time: E in the first run or two, then D, C and B")
	need(half.A > 1.5 and half.A < 4, "the first A within 1.5 to 4 hours")
	need(half.S > 1 and half.S < 3, "the first S soon after the first rebirth")
	need(half.SS > 3 and half.SS < 12, "the first SS within 3 to 12 hours")
	need(share(2, { "S", "SS" }) < 0.55, "S and SS stay special in the first eight hours")
	need(share(3, { "SS" }) < 0.45, "and SS for a whole day")
	need((made.devil or 0) / sum.forges < 0.001, "a devil stays rarer than 1 in 1,000")
	need(half.common < 1, "the first beast that follows within the first hour")
	need(half.legendary > 2 and half.legendary < 15, "the first legendary one within 2 to 15 hours")
	need(follows / sum.forges < 0.6, "more beasts from the forge than from bosses")
	need(best.forged / best.hours > 0.7, "forging stays worth it: most of the time the best beast is a forged one")
	need(race.forges > sum.forges / PLAYERS / HOURS and race.forges < 200, "a speed runner makes more beasts than others, but not hundreds")
	need(race.ultras < 4, "and earns fewer than four Ultra Lucks an hour")
	need(race.follows < 6 and race.emblems == 0, "a beast follows every ten minutes at most, and weak bosses leave no Devil Emblem")
	print(if bad == 0 then "grind: the pace fits" else `grind: {bad} numbers are off`)
	process.exit(if bad == 0 then 0 else 1)
end
