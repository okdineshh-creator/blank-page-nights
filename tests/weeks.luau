--!nocheck
-- The long climb, worked out in a minute instead of played: how far somebody gets in days of farming. Fights are not
-- simulated; how long a round takes at which strength comes from the test bot (tests/play). Everything else is the
-- game's own code: rounds, pay, loot, forge, skills, prices, chapters, rebirth.
-- Usage: tools/bin/lune run tests/weeks [hours] [hand|auto|yard] [doubleXp,doubleInk,...] [Level.later=1.6;Pay.power=0.05]
--   yard = at night (8 hours of every day) the beast trains in the lobby instead of fighting
--   without anything it plays two days and checks the pace that all prices are made for
--   an item can also be "devil": a new player who has one from the first minute. Grind.Beast.power.devil=30 tries its strength
local Harness = require("./harness")
local Looter = require("./looter")
local process = require("@lune/process")

local hours, kind, bought, changes = tonumber(process.args[1]) or 48, process.args[2] or "auto", process.args[3] or "", process.args[4] or ""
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
	local names = string.split(path, ".")
	local own = names[1] == "Grind"
	local at = if own then Content.grind else Config
	for i = if own then 2 else 1, #names - 1 do
		at = at[names[i]]
	end
	local last = names[#names]
	at[if tonumber(last) then tonumber(last) else last] = tonumber(value)
end
local Economy, Rounds, Levels, Farm, Odds = shared("Rules/Economy"), shared("Rules/Rounds"), shared("Rules/Levels"), shared("Rules/Farm"), shared("Rules/Odds")
local Adapt, Race = shared("Rules/Adapt"), shared("Rules/Race")
local Skills, Boosts, Shop, Yard = shared("Rules/Skills"), shared("Rules/Boosts"), shared("Rules/Shop"), shared("Rules/Yard")
local Blank, People, Pay, Library = system("Blank"), system("People"), system("Pay"), system("Library")

local state = 77
local function rng()
	state = state * 16807 % 2147483647
	return (state - 1) / 2147483646
end
Pay.rng = rng

-- seconds a round takes when power equals recommended, how much faster it gets with more power, and the least it takes
local LONG = { wave = { 19, 0.55, 3 }, mid = { 14, 0.6, 3 }, captain = { 35, 0.5, 6 }, wild = { 42, 0.8, 4 } }
local RACE = { wave = 1, mid = 1.6, captain = 2.6, wild = 2.6 } -- the speed run of somebody far ahead, see tests/race
local GAP = 4.4 -- from the last enemy of one round to the first of the next, with loot and wall
local HOME = if kind == "hand" then 40 else 14 -- the way home, a look at the forge and the way back
local FAIR = { wave = 0.75, mid = 0.95, captain = 0.95, wild = 0.95 } -- what a hand player dares

local profile = Blank.new(0)
local person = People.add({ Name = "Model", UserId = 1, Parent = nil }, profile)
Pay.book(profile, "matchbook")
profile.book, profile.clan = "matchbook", "lanternMoths"
for id in string.gmatch(bought, "%a+%d*") do
	if id == "devil" then
		profile.beast = next(Content.grind.Beast.devils)
		profile.beasts[profile.beast] = { star = 0, aspect = "bright", rank = "SS" }
	else
		Shop.give(profile, Content.shopItem[id])
	end
end
People.changed(person)
local looter = Looter.new(sim, profile, rng)

local now, marks, seenMark, fights, homes = 0, {}, {}, 0, 0
local won, pace = 0, 0 -- power won in this run, and what a second of the last runs brought, with the way home
local stood = { 0, 0, 0 } -- the best free station against fighting, the golden one, seconds
local bornAt, longest = 0, { 0, 0 }
local reached, reborn = {}, {} -- hours -> level, rebirth -> its hour
local function mark(what)
	if not seenMark[what] then
		seenMark[what] = true
		table.insert(marks, string.format("%s %s", what, if now < 7200 then string.format("%.0fm", now / 60) else string.format("%.1fh", now / 3600)))
	end
end
looter.said = function(what)
	mark("first " .. what)
end

local function wear()
	local best = -1
	for id, own in profile.beasts do
		local share = shared("Rules/Loot").beastShare(id, own) * Yard.beastTimes(own)
		if share > best then
			best, profile.beast = share, id
		end
	end
end

-- At home: the forge, then ink on the cheapest useful thing, vessels, rebirth.
local function home()
	now += HOME
	homes += 1
	looter.now = now
	looter:home(0.35)
	wear()
	while profile.torn >= Config.Vessel.pages and Odds.canOpen(profile) do
		profile.torn -= Config.Vessel.pages
		profile.vessels += 1
		Library.giveAlly(person, Odds.openVessel(profile, rng).id)
	end
	for _ = 1, 400 do
		local slot, cost = nil, math.huge
		for _, s in Skills.slots do
			local price = Skills.price(profile, s)
			if price < cost then
				slot, cost = s, price
			end
		end
		local book, roll = Economy.bookPrice(profile.bookLevel), Economy.rollPrice(profile)
		if profile.ink >= cost and cost <= book then
			profile.ink -= cost
			profile.skills[slot] += 1
		elseif profile.ink >= book and book <= roll * 6 then
			profile.ink -= book
			profile.bookLevel += 1
		elseif profile.ink >= roll * 1.5 then
			profile.ink -= roll
			Pay.book(profile, Odds.rollBook(profile.bookPity, person.boosts.luck, rng))
		else
			break
		end
	end
	if Economy.canRebirth(profile) then
		Economy.rebirth(profile)
		mark("r" .. profile.rebirths)
		reborn[profile.rebirths] = now / 3600
		local took = now - bornAt
		bornAt = now
		if took > longest[1] then
			longest = { took, profile.rebirths }
		end
		People.changed(person, true)
	else
		People.changed(person)
	end
end

local function dares(info)
	return if kind == "hand" then person.stats.power >= info.recommended * FAIR[info.kind] else Farm.sure(info, person.stats.power, 1)
end

-- One run, from the first wall until it is time to go home.
local function run()
	local n = Farm.level(profile, person.stats.power, 1)
	if not Boosts.perk(profile, "climb") and kind ~= "hand" then
		n = math.min(n, Levels.top(profile))
	end
	local waves = 0
	while n <= Levels.top(profile) do
		local seen = {}
		for i = 1, Rounds.count(n) + 1 do
			local info
			if i > Rounds.count(n) then -- the wild beast after the captain
				for _, id in Rounds.wildIn(Levels.get(n).area, Levels.get(n).tier) do
					if (profile.wild[id] or 0) == 0 and not seen[id] then
						info = Rounds.wild(n, id)
						seen[id] = true
						break
					end
				end
				if not info then
					break
				end
			else
				info = Rounds.get(n, i)
			end
			if not dares(info) then
				return
			end
			local long, race = LONG[info.kind], Race.easy(person.stats.power, info.recommended)
			local enemies = info.recommended * Adapt.times(info.recommended, person.stats.power, 0)
			now += if race then RACE[info.kind] else GAP + math.max(long[3], long[1] * (person.stats.power / enemies) ^ -long[2])
			fights += 1
			local bonus = math.min(Config.Bonus.most, Config.Bonus.step * waves)
			waves += 1
			won += Pay.round(person, info, bonus, now, race).power
			local row = Levels.get(n).area.rounds[math.min(i, Rounds.count(n))]
			looter.now = now
			local full = looter:round(n, row, bonus)
			People.changed(person)
			if info.kind == "captain" then
				mark("level " .. n + 1)
			end
			if full and n <= profile.cleared and not race then
				return
			end
		end
		n += 1
	end
end

-- The night at the strongest station: power only, no ink and no loot. With nobody there to strike, it pays the least.
local function sleepInYard(seconds)
	for _ = 1, 96 do
		local step = seconds / 96
		now += step
		Economy.learn(profile, person.boosts, Yard.pay(profile, person.boosts, Yard.best(profile).times, #Yard.team(profile, profile.beast), step))
		People.changed(person)
	end
end

-- What a second at the best free and at the golden station pays while nobody strikes, as a share of a second of fighting
local function standing()
	local function share(times)
		return Yard.pay(profile, person.boosts, times, #Yard.team(profile, profile.beast), 1) / math.max(1, pace)
	end
	local top = Levels.top(profile)
	return share(Yard.top(top)), share(Yard.get(profile, `L{top}P`).times)
end

local function show(at)
	local rank, kinds, stars, books = 0, 0, 0, 0
	for id in profile.books do
		books += 1
		rank = math.max(rank, table.find(Odds.Order, Content.book[id].rarity))
	end
	for _, own in profile.beasts do
		kinds += 1
		stars += own.star
	end
	local sum = 0
	for _, slot in Skills.slots do
		sum += profile.skills[slot]
	end
	local free, golden = standing()
	reached[at] = profile.cleared + 1
	print(string.format("%6.2f %5d %6d %9.3g %6.1f %5d %-9s %3d/%-2d %4d/%-3d %5d %8d %9.3g %7d %6d %5.2f %6.2f", at, profile.rebirths, profile.cleared + 1, person.stats.power,
		person.stats.power / Levels.get(Levels.top(profile)).base, profile.bookLevel, Odds.Order[rank], books, #Content.books, kinds, stars, sum, profile.waves, profile.inkEver, fights, homes, free, golden))
end

local checks, nextCheck = { 0.25, 0.5, 1, 2, 4, 8, 16, 24, 48, 72, 120, 168, 240, 336 }, 1
print(`{kind}, {if bought == "" then "free" else bought} {changes}`)
print(" hours  born  level     power  ratio  book best       found beasts/stars skills waves   ink ever  fights  homes  free golden")
local night = 0
while now < hours * 3600 do
	if kind == "yard" and now % 86400 > 16 * 3600 and now // 86400 >= night then
		night = now // 86400 + 1
		sleepInYard(8 * 3600)
	end
	local from = now
	won = 0
	run()
	home()
	pace += 0.2 * (won / (now - from) - pace)
	local free, golden = standing()
	stood[1] += free * (now - from)
	stood[2] += golden * (now - from)
	stood[3] += now - from
	while checks[nextCheck] and now >= checks[nextCheck] * 3600 and checks[nextCheck] <= hours do
		show(checks[nextCheck])
		nextCheck += 1
	end
end
print("  " .. table.concat(marks, ", "))
print(string.format("  longest wait for a rebirth: %.1f hours, before rebirth %d", longest[1] / 3600, longest[2]))
print(string.format("  standing at a station while nobody strikes pays %.2f of a fight, at the golden one %.2f", stood[1] / stood[3], stood[2] / stood[3]))

if #process.args == 0 then
	local check, done = Harness.checks("weeks")
	check("the first rebirth takes 10 to 40 minutes", reborn[1] > 1 / 6 and reborn[1] < 2 / 3, reborn[1])
	check("the first unlock comes on the first evening, the last one of six does not", reborn[5] < 3 and reborn[30] > 6, `{reborn[5]} and {reborn[30]} hours`)
	check("a day of farming ends between level 150 and 400", reached[24] > 150 and reached[24] < 400, reached[24])
	check("the second day still gets on", reached[48] > reached[24] * 1.15, reached[48])
	check("fighting pays at least twice as much as standing at a free station", stood[1] / stood[3] < 0.5, stood[1] / stood[3])
	done()
end
