--!nocheck
-- Checks the rules data and formulas. Run: lune run tests/rules
local Sim = require("../tools/lune/sim")
local sim = Sim.new("dist/game.rbxl")
local need = function(p)
	return sim:need("ReplicatedStorage/Shared/" .. p)
end
local Config, Content, Net = need("Config"), need("Content"), need("Net")
local Boosts, Power, Rounds, Economy, Odds, Goals = need("Rules/Boosts"), need("Rules/Power"), need("Rules/Rounds"), need("Rules/Economy"), need("Rules/Odds"), need("Rules/Goals")
local Fmt = need("Util/Fmt")

local passed = 0
local function check(name, ok, note)
	assert(ok, `FAILED: {name} {note or ""}`)
	passed += 1
end

-- content is complete and consistent
check("8 areas, 6 open", #Content.areas == 8 and #Content.openAreas == 6)
local SHAPES = { bolt = 1, burst = 1, fan = 1, ring = 1, line = 1, rain = 1, zone = 1, chain = 1, orbit = 1, sweep = 1, charge = 1, summon = 1, flood = 1 }
local STATS = { damage = 1, ink = 1, xp = 1, health = 1, speed = 1, luck = 1, torn = 1, ultimate = 1 }
local needs = { burst = { "radius" }, fan = { "range", "angle" }, ring = { "range", "speed", "radius" }, line = { "range", "radius" }, rain = { "count", "gap", "range", "radius" }, zone = { "radius", "time", "gap" }, chain = { "count", "range" }, orbit = { "radius", "time", "gap" }, sweep = { "range", "angle", "time", "radius" }, charge = { "range", "radius" }, flood = { "count", "radius" }, bolt = { "speed" }, summon = { "count", "summon" } }
for id, a in Content.attack do
	check(id .. " shape", SHAPES[a.shape] ~= nil, a.shape)
	for _, field in needs[a.shape] do
		check(id .. " has " .. field, a[field] ~= nil)
	end
	local _, words = string.gsub(a.name, "%S+", "")
	check(id .. " name is short", words <= 4, a.name)
end
for id, k in Content.knight do
	check(id .. " perk", STATS[k.ally.stat] ~= nil)
	check(id .. " warns", (k.attack.warn or 0) >= 0.8)
	check(id .. " text is short", #k.about <= 40, k.about)
end
for id, b in Content.boss do
	check(id .. " attacks", #b.attacks >= 3)
	for _, a in b.attacks do
		check(a.id .. " warns", (a.warn or 0) >= 0.8)
	end
	if b.kind == "captain" then
		check(id .. " book", Content.book[b.book] ~= nil)
	end
end
for _, area in Content.openAreas do
	local bosses = 0
	for i, r in area.rounds do
		if i % 3 == 0 then
			check(area.id .. " boss every third round", r.boss ~= nil)
			bosses += 1
		else
			check(area.id .. " wave", r.kind == "wave" and r.knights ~= nil)
			local n = 0
			for kid, count in r.knights do
				check(kid .. " exists", Content.knight[kid] ~= nil)
				n += count
			end
			check(area.id .. " wave size", n <= Config.Fight.maxEnemies, tostring(n))
		end
	end
	check(area.id .. " ends on a captain", area.rounds[#area.rounds].kind == "captain")
	for _, id in area.wild do
		check(id .. " exists", Content.beast[id] ~= nil)
	end
end
for id, b in Content.beast do
	check(id .. " wild warns", #b.wild.attacks == 3)
	local s = Content.spells[b.element]
	check(id .. " element", s ~= nil)
end
local specials = {}
for _, b in Content.beasts do
	local a = b.special
	local key = `{b.element} {a.shape}`
	check("special shapes differ inside an element", not specials[key], key)
	specials[key] = true
end
for _, b in Content.books do
	check(b.id .. " spells", Content.spellsOf(b.id).basic ~= nil)
end

-- a new player
local function fresh(book)
	return {
		clan = "", clanSwaps = 0, level = 1, xp = 0, ink = 0, torn = 0, rebirths = 0, bookLevel = 1, bookFeed = 0,
		books = { [book] = { n = 1 } }, book = book, beasts = {}, beast = "", allies = {}, squad = {}, wild = {}, vessels = 0, beastPity = 0,
		bookPity = {}, areas = { chimewick = { open = true, colour = 0, captain = 0, depth = 0, bookPity = 0 } }, seen = {}, farm = { ink = 2, xp = 1, at = 0 },
	}
end
local p = fresh("matchbook")
check("start power is 100", Power.of(p) == 100, tostring(Power.of(p)))
check("uncommon starts at 120", Power.of(fresh("hearthbook")) == 120)
p.clan = "lanternMoths"
check("moths add 10%", Power.of(p) == 110)
p.beasts.puddle = { star = 0, aspect = "bright" }
p.beast = "puddle"
check("rare beast adds 40%", Power.of(p) == 154, tostring(Power.of(p)))
check("words", Power.word(100, 100) == "Easy" and Power.word(70, 100) == "Fair" and Power.word(50, 100) == "Hard")

-- odds always add up, and pity holds
for _, luck in { 0, 0.15, 1, 3 } do
	local total = 0
	for _, e in Odds.altar(luck) do
		total += e.units
		check("no negative odds", e.units >= 0)
	end
	check("altar adds to 100%", total == Odds.Total)
end
local worst = { epic = 0, legendary = 0, mythic = 0 }
local since = { epic = 0, legendary = 0, mythic = 0 }
local counters = {}
local seed = 7
local function rng()
	seed = seed * 16807 % 2147483647
	return (seed - 1) / 2147483646
end
local rank = { common = 1, uncommon = 2, rare = 3, epic = 4, legendary = 5, mythic = 6 }
local got = {}
for _ = 1, 200000 do
	local r = rank[Content.book[Odds.rollBook(counters, 0, rng)].rarity]
	got[r] = (got[r] or 0) + 1
	for _, tier in { "epic", "legendary", "mythic" } do
		since[tier] += 1
		if r >= rank[tier] then
			worst[tier] = math.max(worst[tier], since[tier])
			since[tier] = 0
		end
	end
end
check("epic by 30", worst.epic <= 30, tostring(worst.epic))
check("legendary by 100", worst.legendary <= 100, tostring(worst.legendary))
check("mythic by 500", worst.mythic <= 500, tostring(worst.mythic))
p.wild = { amberhorn = 1, puddle = 1, candlehorn = 1 }
p.areas.paperwood = { open = true }
local total = 0
for _, e in Odds.beasts(p) do
	total += e.units
end
check("beasts add to 100%", total == Odds.Total)
total = 0
for _, e in Odds.allies(p) do
	total += e.units
end
check("allies add to 100%", total == Odds.Total)
local q = fresh("matchbook")
q.wild = { amberhorn = 1 }
check("first vessel is a beast", Odds.openVessel(q, rng).kind == "beast")
q.beasts.amberhorn = { star = 0, aspect = "bright" }
local gap, longest, beasts = 0, 0, 0
for _ = 1, 20000 do
	gap += 1
	if Odds.openVessel(q, rng).kind == "beast" then
		longest = math.max(longest, gap)
		beasts += 1
		gap = 0
	end
end
check("beast by 10", longest <= 10, tostring(longest))

-- rounds climb and loop
for _, area in Content.openAreas do
	local last = 0
	for n = 1, #area.rounds do
		local r = Rounds.get(area, n)
		check("climbs", r.recommended >= last)
		last = r.recommended
	end
	check("second loop is harder at the end", Rounds.get(area, #area.rounds * 2).recommended > last)
end

-- network packing survives a round trip
local list = {}
for i = 1, 8 do
	list[i] = { id = i * 7, x = 1500 + i * 3.3, z = -60 - i, face = i * 40, hp = i * 10, max = 80, state = i % 4 }
end
local snap = Net.unpack(Net.pack(300, 1.8e9 + 12.35, 1500, -60, list), 1500, -60)
check("snap", #snap.list == 8 and math.abs(snap.list[3].x - list[3].x) < 0.03 and math.abs(snap.list[8].health - 1) < 0.01 and snap.seq == 300 % 256)

check("numbers", Fmt.number(940) == "940" and Fmt.number(9400) == "9,400" and Fmt.number(12400) == "12.4K" and Fmt.number(1.5e6) == "1.5M" and Fmt.number(999999) == "999K")
check("percent", Fmt.percent(0.0412) == "4.12%" and Fmt.percent(0.4) == "40%")
print(`rules: {passed} checks passed`)
print(string.format("altar over 200,000 rolls: common %.1f%% uncommon %.1f%% rare %.1f%% epic %.1f%% legendary %.2f%% mythic %.2f%%", got[1] / 2000, got[2] / 2000, got[3] / 2000, got[4] / 2000, got[5] / 2000, (got[6] or 0) / 2000))
print(string.format("vessels: 1 beast in every %.1f, never more than %d", 20000 / beasts, longest))
