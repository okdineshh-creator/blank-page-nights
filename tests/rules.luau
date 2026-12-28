--!nocheck
-- Checks the rules data and formulas. Run: lune run tests/rules
local Sim = require("../tools/lune/sim")
local sim = Sim.new("dist/game.rbxl")
local need = function(p)
	return sim:need("ReplicatedStorage/Shared/" .. p)
end
local Config, Content, Net = need("Config"), need("Content"), need("Net")
local Power, Rounds, Economy, Odds, Goals = need("Rules/Power"), need("Rules/Rounds"), need("Rules/Economy"), need("Rules/Odds"), need("Rules/Goals")
local Levels, Skills, Path = need("Rules/Levels"), need("Rules/Skills"), need("Rules/Path")
local Fmt = need("Util/Fmt")
local Blank = sim:need("ServerScriptService/Server/Systems/Blank")

local passed = 0
local function check(name, ok, note)
	assert(ok, `FAILED: {name} {note or ""}`)
	passed += 1
end

-- content is complete and consistent
check("8 areas, 6 open", #Content.areas == 8 and #Content.openAreas == 6)
local SHAPES = { bolt = 1, burst = 1, fan = 1, ring = 1, line = 1, rain = 1, zone = 1, chain = 1, orbit = 1, sweep = 1, charge = 1, summon = 1, flood = 1, star = 1 }
local STATS = { damage = 1, ink = 1, gain = 1, health = 1, speed = 1, luck = 1, torn = 1, ultimate = 1 }
local needs = { burst = { "radius" }, fan = { "range", "angle" }, ring = { "range", "speed", "radius" }, line = { "range", "radius" }, rain = { "count", "gap", "range", "radius" }, zone = { "radius", "time", "gap" }, chain = { "count", "range" }, orbit = { "radius", "time", "gap" }, sweep = { "range", "angle", "time", "radius" }, charge = { "range", "radius" }, flood = { "count", "radius" }, bolt = { "speed" }, summon = { "count", "summon" }, star = { "count", "range", "radius" } }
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
		if i % 4 == 0 then
			check(area.id .. " boss after three waves", r.boss ~= nil)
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
		check("devils stay a secret", need("Content/Grind").Beast.devils[id] == nil, `{area.id} shows {id}`)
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
	if b.tier or b.rank == "DEVIL" then
		continue -- the beasts that follow after a boss and the devils are families of their own
	end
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
	local p = Blank.new(0)
	p.book, p.books = book, { [book] = { n = 1 } }
	return p
end
local p = fresh("matchbook")
check("start power is 1,000", Power.of(p) == 1000, tostring(Power.of(p)))
check("uncommon starts at 1,200", Power.of(fresh("hearthbook")) == 1200)
p.clan = "lanternMoths"
check("moths add 10%", Power.of(p) == 1100)
p.beasts.puddle = { star = 0, aspect = "bright" }
p.beast = "puddle"
check("a rare beast adds power", Power.of(p) > 1300, tostring(Power.of(p)))
-- a round follows nobody, only a fall makes it softer
local times = need("Rules/Adapt").times
check("everybody meets the same enemies", times(0) == 1)
check("every fall helps, down to a floor", times(1) < 1 and times(2) < times(1) and times(99) == Config.Adapt.floor)
local easy = need("Rules/Race").easy
check("far ahead a round is run through", easy(1000 * Config.Race.ahead, 1000) and not easy(1000 * Config.Race.ahead - 1, 1000))
check("words", Power.word(150, 100) == "Easy" and Power.word(100, 100) == "Fair" and Power.word(80, 100) == "Hard")

-- levels: the six areas, then the same six again as a stronger version, one step after another without a gap
for n = 1, 60 do
	local level = Levels.get(n)
	check("level " .. n, level.area == Content.openAreas[(n - 1) % 6 + 1] and level.tier == (n - 1) // 6 + 1)
	check("harder than the one before", n == 1 or level.base > Levels.get(n - 1).base)
	local last = 0
	for i = 1, Rounds.count(n) do
		local info = Rounds.get(n, i)
		check("climbs", info.recommended > last, `level {n} round {i}`)
		check("a boss after every three waves", (info.kind == "wave") == (i % 4 ~= 0), `level {n} round {i} is {info.kind}`)
		check("one step at a time", i == 1 or n == 1 or info.recommended < last * 1.4, `level {n} round {i} asks for {info.recommended}, before {last}`)
		last = info.recommended
	end
	check("a level ends with its captain", Rounds.get(n, Rounds.count(n)).kind == "captain")
	check("the next level goes on from there", Rounds.get(n + 1, 1).recommended / last > 1 and Rounds.get(n + 1, 1).recommended / last < 1.25)
end
do -- a new player with the first beast: strong enough for the first wave, and then the hill comes first
	local new = fresh("matchbook")
	new.clan, new.beasts.emberhound, new.beast, new.forges = "lanternMoths", { star = 0, aspect = "bright", rank = "F" }, "emberhound", 1
	local power = Power.of(new)
	check("the first wave is a sure win", power > Rounds.get(1, 1).recommended * 1.3, power)
	check("the second one is not", power < Rounds.get(1, 2).recommended * 0.5, power)
	check("a new player goes straight to the first wave", Goals.next(new).go ~= "train", Goals.next(new).go)
	new.waves, new.yard.level, new.yard.waves = 1, 1, 1
	check("and then to the hill", Goals.next(new).go == "train", Goals.next(new).go)
	new.might *= 3
	new.beasts.emberhound.train = 1
	check("until the next one is worth a try", Goals.next(new).go ~= "train", Goals.next(new).go)
end
check("numbers stay finite", Levels.get(5000).base < math.huge and Rounds.get(5000, 6).recommended < math.huge)

-- six levels for each rebirth, and a rebirth only resets power
local q = fresh("matchbook")
check("first only level 1", Levels.top(q) == 1)
q.clan, q.cleared = "thornOwls", 4
check("no rebirth at level 5", Levels.top(q) == 5 and not Economy.canRebirth(q))
q.cleared = 5
check("reaching level 6 opens the rebirth", Levels.top(q) == 6 and Economy.canRebirth(q))
q.cleared = 6
check("no level 7 before the rebirth", Levels.top(q) == 6 and Economy.canRebirth(q) and Goals.next(q).go == "rebirth")
q.might, q.ink, q.torn, q.beasts, q.skills.skill1 = 9000, 777, 5, { puddle = { star = 2, aspect = "bright" } }, 3
q.loot = { scrap = 4 }
local before = Power.of(q)
Economy.rebirth(q)
check("power is back at the start", q.might == Config.Power.base and Power.of(q) < before)
check("from there it comes back much faster", Economy.again(q) > Config.Pay.back, Economy.again(q))
q.might = q.back
check("until the old power is there again", Economy.again(q) == 1 and math.abs(Power.of(q) / before - 1) < 0.01, Power.of(q) / before)
q.might = Config.Power.base
check("all else stays", q.cleared == 6 and q.ink == 777 and q.torn == 5 and q.beasts.puddle.star == 2 and q.skills.skill1 == 3 and q.loot.scrap == 4 and q.books.matchbook ~= nil)
check("level 7 is open, up to 12", Levels.top(q) == 7 and Levels.cap(q.rebirths) == 12 and not Economy.canRebirth(q))

-- a save from the first version of the game
local old = {
	version = 1, clan = "pennyHares", level = 23, xp = 400, ink = 1234, torn = 7, rebirths = 1, bookLevel = 9, book = "hearthbook",
	books = { hearthbook = { n = 3 }, gone = { n = 1 } }, beasts = { amberhorn = { star = 1, aspect = "burning" } }, beast = "amberhorn",
	allies = { ringer = { star = 2 } }, squad = { "ringer" }, wild = { amberhorn = 2 }, waves = 88, powerBest = 5000,
	areas = { chimewick = { open = true, colour = 100, captain = 2, depth = 2, bookPity = 1 }, paperwood = { open = true, colour = 100, captain = 1, depth = 1, bookPity = 0 } },
	settings = { music = "25", tutorial = "done" }, farm = { ink = 3, xp = 9, at = 5 }, owned = { doubleXp = true }, bought = { starter = 1 }, receipts = { a = 1 },
	timers = { power = 30 }, stats = { captains = 3 },
}
local fixed = Blank.repair(old, 10)
check("old save: version", fixed.version == 3 and fixed.level == nil and fixed.xp == nil)
check("old save: levels became power", math.abs(fixed.might - 1000 * 1.07 ^ 22) < 1, fixed.might)
check("old save: captains became levels", fixed.cleared == 2 and Levels.top(fixed) == 3, fixed.cleared)
check("old save: spells stay learned", fixed.skills.skill1 == 1 and fixed.skills.skill2 == 1)
check("old save: everything earned is there", fixed.ink == 1234 and fixed.torn == 7 and fixed.rebirths == 1 and fixed.bookLevel == 9 and fixed.book == "hearthbook" and fixed.books.gone == nil
	and fixed.allies.ringer.star == 2 and fixed.squad[1] == "ringer" and fixed.waves == 88)
check("old save: the animal turned into the beast that names it", fixed.beasts.amberhorn == nil and fixed.beasts.cairnhorn.star == 1 and fixed.beast == "cairnhorn")
check("old save: what was paid for is there", fixed.owned.doubleXp and fixed.bought.starter == 1 and fixed.receipts.a == 1 and fixed.timers.power == 30)
check("old save: settings", fixed.settings.music == "25" and fixed.settings.tutorial == "done" and fixed.settings.bookAuto == "on")
check("old save: best power for the board", fixed.powerBest == 50000)
check("version 2 save", Blank.repair({ version = 2, might = 250, powerBest = 300, farm = { ink = 1, power = 2, at = 3 } }, 1).might == 2500)
check("old save: loading it again changes nothing", Blank.repair(fixed, 11).might == fixed.might)
for i, odd in { "text", 5, {}, { version = 1 }, { version = 2, might = 0 / 0, skills = "x", areas = 3, beasts = { puddle = 4 } }, { version = 99, ink = -5 } } do
	local ok, back = pcall(Blank.repair, odd, 1)
	check("odd save " .. i, ok and back.might >= 1000 and back.ink >= 0 and Power.of(back) >= 0, tostring(back))
end

-- the way along the line always leads through the gaps, and arrives
local line = Content.areas[1]
for from = 1, 8 do
	for to = 1, 8 do
		for try = 1, 12 do
			local x, z = line.rings[from].x + (try * 37 % 60) - 30, line.rings[from].z + (try * 53 % 60) - 30
			local gx, gz = line.rings[to].x + (try * 29 % 50) - 25, line.rings[to].z + (try * 17 % 50) - 25
			local here = false
			for _ = 1, 1300 do
				local nx, nz = Path.next(x, z, gx, gz)
				local far = math.sqrt((nx - x) ^ 2 + (nz - z) ^ 2)
				if math.abs(nx - gx) < 0.01 and math.abs(nz - gz) < 0.01 and far < 1 then
					here = true
					break
				end
				local oz = z
				x += (nx - x) / math.max(far, 1)
				z += (nz - z) / math.max(far, 1)
				for i = 2, 8 do
					local w = Path.wall(line, i)
					check("walks through the gap", (oz - w.z) * (z - w.z) >= 0 or math.abs(x - w.x) <= w.width / 2, `{from} to {to}: {x} {z}`)
				end
			end
			check("arrives", here, `{from} to {to}, now {x} {z}`)
		end
	end
end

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
p.areas.chimewick, p.areas.paperwood = Blank.area(), Blank.area()
p.areas.chimewick.open, p.areas.paperwood.open = true, true
check("beasts come from the forge, not from the library", #Odds.beasts(p) == 0 and Odds.canOpen(p))
local total = 0
for _, e in Odds.allies(p) do
	total += e.units
end
check("allies add to 100%", total == Odds.Total)
for _ = 1, 2000 do
	check("a vessel holds an ally", Odds.openVessel(p, rng).kind == "ally")
end

-- network packing survives a round trip
local list = {}
for i = 1, 8 do
	list[i] = { id = i * 7, x = 1500 + i * 3.3, z = -60 - i, face = i * 40, hp = i * 10, max = 80, state = i % 4 }
end
local snap = Net.unpack(Net.pack(300, 1.8e9 + 12.35, 1500, -60, list), 1500, -60)
check("snap", #snap.list == 8 and math.abs(snap.list[3].x - list[3].x) < 0.03 and math.abs(snap.list[8].health - 1) < 0.01 and snap.seq == 300 % 256)

check("numbers", Fmt.number(940) == "940" and Fmt.number(9400) == "9,400" and Fmt.number(12400) == "12.4K" and Fmt.number(1.5e6) == "1.5M" and Fmt.number(999999) == "999K" and Fmt.number(2.5e33) == "2.5Dc" and Fmt.number(1.26e66) == "1.26e66")
check("skills cost more each time", Skills.price(p, "basic") < Skills.price({ skills = { basic = 2 } }, "basic"))
check("percent", Fmt.percent(0.0412) == "4.12%" and Fmt.percent(0.4) == "40%")
-- the bond with a beast
do
	local Bond = need("Rules/Bond")
	local B, most = Config.Bond, Config.Beast.maxStar
	check("one need for each stage", #B.need == most and #B.names == most and #B.strength == most and B.strength[0] == 1)
	local pet: any = { star = 0 }
	local have, need = Bond.progress(pet)
	check("a new beast starts at nothing", have == 0 and need == B.need[1] and Bond.name(0) == nil)
	check("no stage before its time", Bond.grow(pet, B.need[1] - 1) == nil and pet.star == 0)
	check("the first stage", Bond.grow(pet, 1) == 1 and pet.star == 1 and pet.bond == 0 and Bond.name(1) == B.names[1])
	for stage = 2, most do
		check("next stage", Bond.grow(pet, B.need[stage]) == stage and Bond.strength(stage) > Bond.strength(stage - 1))
	end
	check("nothing after the last", Bond.grow(pet, 1e9) == nil and pet.star == most and Bond.progress(pet) == nil)
	local q = Blank.new(1)
	q.beasts = { emberhound = { star = 9, bond = 0 / 0, aspect = "bright" }, cairnhorn = { star = 1, bond = 12, aspect = "bright" } } :: any
	q = Blank.repair(q, 1)
	check("broken bonds are mended", q.beasts.emberhound.star == most and q.beasts.emberhound.bond == 0 and q.beasts.cairnhorn.bond == 12)

	-- the day the new beasts open: every animal in a save becomes one, with its stage and its training
	local animals, byId = Content.beasts, Content.beast
	local function beast(id: string, rank: string, was: { string }?): any
		return { id = id, name = id, rank = rank, was = was, rarity = "rare", element = "fire" }
	end
	local list = { beast("emberhound", "F"), beast("titivillus", "E", { "amberhorn" }), beast("andras", "C"), beast("cerberus", "SS"), beast("lilith", "DEVIL") }
	Content.beasts, Content.beast = list :: any, table.clone(byId)
	for _, one in list do
		Content.beast[one.id] = one
	end
	q.beast = "puddle"
	q.beasts = {
		puddle = { star = 3, bond = 40, rank = "C", waves = 77 }, amberhorn = { star = 1, rank = "S" }, emberhound = { star = 2, rank = "F" }, candlehorn = { star = 1, rank = "SS" }, smokestack = { star = 4, rank = "C" },
	} :: any
	Bond.repair(q)
	local all: any = q.beasts
	check("animals became the new beasts", all.puddle == nil and all.amberhorn == nil and all.candlehorn == nil and all.smokestack == nil and all.emberhound.star == 2)
	check("the named heir counts more than the rank", all.titivillus.star == 1 and all.titivillus.rank == "E")
	check("same rank, the best of two stays, and nobody becomes a devil", all.andras.star == 4 and all.andras.rank == "C" and all.cerberus.star == 1 and all.lilith == nil)
	check("the one you wear changes with it", q.beast == "andras")
	Bond.repair(q)
	check("a second time changes nothing", all.andras.star == 4 and q.beast == "andras")
	Content.beasts, Content.beast = animals, byId
end

-- A devil nobody has upgraded is stronger than the last boss of level 1 asks for, even with the plainest book and no skills.
-- In a fight it counts for at least four times what is asked (tests/devil, tests/unbeatable)
for id in need("Content/Grind").Beast.devils do
	if Content.beast[id] then
		local q = Blank.new(1)
		q.book, q.books, q.clan = "matchbook", { matchbook = { n = 1 } }, "lanternMoths"
		q.beasts, q.beast = { [id] = { star = 0, aspect = "bright" } } :: any, id
		q = Blank.repair(q, 1)
		need("Rules/Loot").repair(q)
		local power = Power.steady(q)
		local last = Rounds.get(1, Rounds.count(1)).recommended
		check("a devil wins level 1 without upgrades", power > last, `{id}: {math.floor(power)} against {last}`)
	end
end

-- animals among the knights
do
	local seen = 0
	for level = 1, 12 do
		for index = 1, Rounds.count(level) do
			local info = Rounds.get(level, index)
			for id, count in info.beasts or {} do
				local beast: any = Content.beast[id]
				check("an animal that can fight", info.kind == "wave" and beast ~= nil and beast.wild ~= nil and count >= 1 and count <= 2)
				check("none before the first mid boss", level > 1 or index >= 4)
				seen += 1
			end
		end
	end
	check("animals in every level", seen >= 12 * 3, tostring(seen))
end

print(`rules: {passed} checks passed`)
print(string.format("altar over 200,000 rolls: common %.1f%% uncommon %.1f%% rare %.1f%% epic %.1f%% legendary %.2f%% mythic %.2f%%", got[1] / 2000, got[2] / 2000, got[3] / 2000, got[4] / 2000, got[5] / 2000, (got[6] or 0) / 2000))
