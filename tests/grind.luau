--!nocheck
-- The pace of loot and the forge, worked out instead of played: when a player gets the first beast, the first S, a free
-- Ultra Luck and the devil beast. Chances and prices are the game's own (see looter.luau). Only two things are guessed:
-- how fast a player climbs (climb) and how long the walk to the next fight takes.
-- Usage: tools/bin/lune run tests/grind [hours] [players]
local Harness = require("./harness")
local Looter = require("./looter")
local process = require("@lune/process")

local HOURS, PLAYERS = tonumber(process.args[1]) or 30, tonumber(process.args[2]) or 40
local WALK, HOME = 7, 45 -- seconds from one fight to the next, and in the lobby between two runs

local sim = Harness.new({ quiet = true })
local function shared(name)
	return sim:need("ReplicatedStorage/Shared/" .. name)
end
local Config, Content, Loot = shared("Config"), shared("Content"), shared("Rules/Loot")

local function climb(hours) -- the best open level after so many hours of play
	return math.floor(1 + 5 * hours ^ 0.62)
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
local sum = { pieces = 0, forges = 0, ultras = 0, trips = 0, away = 0, luck = 0, chance = 0 }
local made, ups = {}, {}

for player = 1, PLAYERS do
	local p = Loot.fresh()
	p.beasts, p.bought, p.owned, p.ink, p.rebirths = {}, {}, {}, 0, 0
	local looter = Looter.new(sim, p, random(player))
	local seconds, left, round, bonus, had = 0, 0, 1, 0, {}
	looter.said = function(what)
		if not had[what] then
			had[what] = true
			when[what] = when[what] or {}
			table.insert(when[what], seconds / 3600)
		end
	end
	while seconds < HOURS * 3600 do
		local level = climb(seconds / 3600)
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
			-- a rebirth every six levels, and each brings an Ultra Luck
			local rebirths = (level - 1) // 6
			p.ultra += rebirths - p.rebirths
			p.rebirths = rebirths
			seconds += HOME
			left, bonus = seconds, 0
		else
			bonus = math.min(1, bonus + 0.04)
		end
	end
	sum.pieces += looter.pieces
	sum.forges += p.forges
	sum.ultras += looter.ultras + p.rebirths
	sum.luck += looter.devils.luck
	sum.chance += looter.devils.chance
	for name, n in looter.made do
		made[name] = (made[name] or 0) + n
	end
	for id, n in p.ups do
		ups[id] = (ups[id] or 0) + n
	end
end

print(`{PLAYERS} players, {HOURS} hours of play each`)
local ORDER = { "beast", "F", "E", "D", "C", "B", "A", "S", "SS", "ultra", "devil" }
local half = {}
for _, what in ORDER do
	local list = when[what] or {}
	table.sort(list)
	half[what] = if #list * 2 >= PLAYERS then list[math.ceil(PLAYERS / 2)] else math.huge
	if #list > 0 then
		print(string.format("  %-6s %3d%% got it, half of them within %5.2f h, first %5.2f h, last %5.2f h",
			what, #list / PLAYERS * 100, list[math.ceil(#list / 2)], list[1], list[#list]))
	end
end
print(string.format("  each: %d pieces an hour, %.1f beasts an hour, home every %.1f minutes, %.1f free Ultra Lucks, %.1f devil beasts from them and %.1f by chance",
	sum.pieces / PLAYERS / HOURS, sum.forges / PLAYERS / HOURS, sum.away / sum.trips / 60, sum.ultras / PLAYERS, sum.luck / PLAYERS, sum.chance / PLAYERS))
local words = {}
for _, what in ORDER do
	if made[what] then
		table.insert(words, string.format("%s %.1f%%", what, made[what] / sum.forges * 100))
	end
end
print("  forged: " .. table.concat(words, "  "))
words = {}
for _, row in Content.recipes do
	if ups[row.id] then
		table.insert(words, string.format("%s %.0f", row.name, ups[row.id] / PLAYERS))
	end
end
print("  power-up levels at the end: " .. table.concat(words, "  "))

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
	need(half.A > 0.5 and half.A < 3, "the first A within half an hour to 3 hours")
	need(half.S > 1 and half.S < 5, "the first S within 1 to 5 hours")
	need(half.devil > 6 and half.devil < 22, "the devil beast within 6 to 22 hours")
	need(#when.devil == PLAYERS or HOURS < 45, "after 45 hours everybody has the devil beast")
	print(if bad == 0 then "grind: the pace fits" else `grind: {bad} numbers are off`)
	process.exit(if bad == 0 then 0 else 1)
end
