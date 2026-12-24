--!nocheck
-- The long climb, worked out in seconds instead of played: how far somebody gets in days of farming. Fights are not
-- simulated; how long a round takes at which strength comes from the test bot (see tests/play). Everything else is the
-- game's own code: rounds, pay, prices, odds, stars, book levels, rebirth.
-- Usage: tools/bin/lune run tests/weeks [hours] [hand|auto] [doubleXp,doubleInk,...] [Level.xpGrowth=1.1;Pay.ink=12]
local Harness = require("./harness")
local process = require("@lune/process")

local hours, kind, bought, changes = tonumber(process.args[1]) or 336, process.args[2] or "auto", process.args[3] or "", process.args[4] or ""
local sim = Harness.new({ quiet = true })
local function system(name)
	return sim:need("ServerScriptService/Server/Systems/" .. name)
end
local function shared(name)
	return sim:need("ReplicatedStorage/Shared/" .. name)
end
local Config, Content = shared("Config"), shared("Content")
-- numbers to try without touching the file
for path, value in string.gmatch(changes, "([%w%.]+)=([%d%.]+)") do
	local at, names = Config, string.split(path, ".")
	for i = 1, #names - 1 do
		at = at[names[i]]
	end
	local last = names[#names]
	at[if tonumber(last) then tonumber(last) else last] = tonumber(value)
end
local Economy, Rounds, Odds, Boosts, Shop = shared("Rules/Economy"), shared("Rules/Rounds"), shared("Rules/Odds"), shared("Rules/Boosts"), shared("Rules/Shop")
local Blank, People, Pay, Runs, Library = system("Blank"), system("People"), system("Pay"), system("Runs"), system("Library")

local state = 77
local function rng()
	state = state * 16807 % 2147483647
	return (state - 1) / 2147483646
end
Pay.rng = rng

-- seconds a round takes when power equals recommended, and the weakest share of it at which it is still won
local LONG = { wave = 18, mid = 31, captain = 48, wild = 47, barrier = 14 }
local WON = if kind == "auto" then { wave = 0.85, mid = 1.05, captain = 1.2, wild = 1.15, barrier = 0 } else { wave = 0.55, mid = 0.6, captain = 0.65, wild = 0.7, barrier = 0 }
local GAP = 5 -- spawning, walking, the pause between rounds

local profile = Blank.new(0)
local person = People.add({ Name = "Model", UserId = 1, Parent = nil }, profile)
Pay.book(profile, "matchbook")
profile.clan = "lanternMoths"
for id in string.gmatch(bought, "%a+%d*") do
	Shop.give(profile, Content.shopItem[id])
end
People.changed(person)

local now, marks, seenMark, fights, falls = 0, {}, {}, 0, 0
local function mark(what)
	if not seenMark[what] then
		seenMark[what] = true
		table.insert(marks, string.format("%s %s", what, if now < 7200 then string.format("%.0fm", now / 60) else string.format("%.1fh", now / 3600)))
	end
end

local function openVessels()
	while profile.torn >= Config.Vessel.pages and #Odds.beastPool(profile) > 0 do
		profile.torn -= Config.Vessel.pages
		profile.vessels += 1
		local got = Odds.openVessel(profile, rng)
		if got.kind == "ally" then
			Library.giveAlly(person, got.id)
			continue
		end
		Library.giveBeast(person, got.id, got.aspect)
		mark("first beast")
		local best = -1
		for id, own in profile.beasts do
			local share = Config.Power.beast[Content.beast[id].rarity] * (1 + Config.Power.beastStar * own.star)
			if share > best then
				best, profile.beast = share, id
			end
		end
	end
end

-- Buys what a sensible player buys: the next book level while it is cheap, the altar with the rest.
local function spend()
	local level = profile.bookLevel
	while profile.bookLevel < Config.Book.maxLevel and profile.ink >= Economy.bookPrice(profile.bookLevel) do
		profile.ink -= Economy.bookPrice(profile.bookLevel)
		profile.bookLevel += 1
	end
	if profile.bookLevel < Config.Book.maxLevel and Economy.bookPrice(profile.bookLevel) < 12 * Economy.rollPrice(profile) then
		return level ~= profile.bookLevel
	end
	local rolls = math.min(400, profile.ink // Economy.rollPrice(profile))
	profile.ink -= rolls * Economy.rollPrice(profile)
	for _ = 1, rolls do
		Pay.book(profile, Odds.rollBook(profile.bookPity, person.boosts.luck, rng))
	end
	profile.stats.rolls = (profile.stats.rolls or 0) + rolls
	return true
end

-- One round. Returns whether it was won.
local function fight(area, info)
	local ratio = person.stats.power / info.recommended
	fights += 1
	now += GAP + LONG[info.kind] / math.max(ratio, 0.4) ^ 0.85
	if ratio < WON[info.kind] then
		falls += 1
		Pay.console(person, area, info, 0.7)
		now += Config.Fight.getUp
		People.changed(person)
		return false
	end
	Pay.round(person, area, info, now)
	openVessels()
	People.changed(person)
	return true
end

local function unbeaten(area, loop)
	for _, id in Rounds.wildIn(area, loop) do
		if (profile.wild[id] or 0) == 0 then
			return id
		end
	end
	return nil
end

-- Plays one area until it is time to go elsewhere.
local function visit(area)
	local save = Pay.area(profile, area.id)
	if not save.open then
		fight(area, Rounds.barrier(area))
		save.open = true
		mark(area.id)
	end
	local care = if kind == "auto" then 1 else nil
	local number, losses, wild = Runs.startNumber(profile, area, person.stats.power, care), 0, nil
	for _ = 1, 60 do
		local loop = (number - 1) // Rounds.count(area) + 1
		local here = Rounds.wildIn(area, loop)
		local info = Rounds.get(area, number, if #here > 0 then here[loop % #here + 1] else nil)
		if wild then
			info = Rounds.wild(area, number, wild)
		elseif care then
			number = Runs.sensible(profile, area, info, person.stats.power, care)
			info = Rounds.get(area, number, info.beast)
		end
		if fight(area, info) then
			losses = 0
			if info.kind == "captain" then
				mark("captain " .. area.id)
				wild = unbeaten(area, loop)
			elseif info.kind == "wild" then
				wild = nil
			end
			if not wild then
				number += 1
			end
		else
			losses += 1
		end
		spend()
		if Economy.canRebirth(profile) then
			Economy.rebirth(profile)
			mark("r" .. profile.rebirths)
			People.changed(person, true)
			return
		end
		People.changed(person)
		if losses >= Config.Auto.losses or Runs.best(person).order > area.order then
			return
		end
	end
end

local function row(at)
	local rank, kinds, stars, allies, allyStars, books = 0, 0, 0, 0, 0, 0
	for id in profile.books do
		books += 1
		rank = math.max(rank, table.find(Odds.Order, Content.book[id].rarity))
	end
	for _, own in profile.beasts do
		kinds += 1
		stars += own.star
	end
	for _, own in profile.allies do
		allies += 1
		allyStars += own.star
	end
	local best = Economy.bestArea(profile)
	print(string.format(
		"%6.2f  %4d %5d  %8.3g  %-12s %4d  %4d %-9s %5d/%d  %4d/%-3d %4d/%-3d  %6d %7d %9.3g %5d %5d", at, profile.rebirths, profile.level, person.stats.power, best.id,
		profile.areas[best.id].depth, profile.bookLevel, Odds.Order[rank], books, #Content.books, kinds, stars, allies, allyStars, profile.vessels, profile.waves, profile.inkEver, fights, falls
	))
end

local checks, nextCheck = { 0.25, 0.5, 1, 2, 4, 8, 16, 24, 48, 72, 120, 168, 240, 336 }, 1
print(`{kind}, {if bought == "" then "free" else bought} {changes}`)
print(" hours  born level     power  best area   depth  book best      found    beasts/stars allies/stars vessels waves    ink ever fights falls")
while now < hours * 3600 do
	-- the strongest place where the first round can be won
	visit(Runs.best(person))
	while checks[nextCheck] and now >= checks[nextCheck] * 3600 and checks[nextCheck] <= hours do
		row(checks[nextCheck])
		nextCheck += 1
	end
end
print("  " .. table.concat(marks, ", "))
