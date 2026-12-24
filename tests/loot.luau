--!nocheck
-- Loot, the bag, selling, the forge and luck: every chance adds up, every promise holds, nobody gets something for nothing.
-- Usage: tools/bin/lune run tests/loot
local Harness = require("./harness")
local Sim = require("../tools/lune/sim")
local Instance = require("@lune/roblox").Instance
local market = Harness.market
local check, done = Harness.checks("loot")

local Shared, Systems = "ReplicatedStorage/Shared/", "ServerScriptService/Server/Systems/"
local stores = {}
local hooks -- what Loot told Runs to call

local function server(options)
	options = options or {}
	hooks = {}
	local sim = Harness.new({ stores = stores, jobId = options.jobId, quiet = true, storeLag = 0.1, flags = { IsStudio = false } })
	local Runs, View, People = sim:need(Systems .. "Runs"), sim:need(Systems .. "View"), sim:need(Systems .. "People")
	-- listen in on what Loot and Forge register
	for name, of in { onKill = Runs, onStep = Runs, onOver = Runs, onWin = Runs, onJoin = People, extra = View } do
		local real = of[name]
		of[name] = function(fn)
			hooks[name] = hooks[name] or {}
			table.insert(hooks[name], fn)
			real(fn)
		end
	end
	Runs.say = function(person, name, fields)
		table.insert(hooks, { person = person, name = name, fields = fields })
	end
	local home = Runs.inLobby
	Runs.inLobby = function(person)
		if hooks.away ~= nil then
			return not hooks.away
		end
		return home(person)
	end
	sim:start("ServerScriptService/Server")
	sim:run(0.3)
	sim.People, sim.Loot = People, sim:need(Systems .. "Loot")
	sim.out = {}
	table.insert(sim.taps, function(player, message, ...)
		table.insert(sim.out, { player = player, name = message, args = { ... } })
	end)
	return sim
end
local function ask(sim, player, name, ...)
	Sim.signalOf(sim.game:GetService("ReplicatedStorage"):FindFirstChild("Net"):FindFirstChild(name), "OnServerEvent"):Fire(player, ...)
end
local function start(sim, name, id)
	local player = sim:join(name, id)
	sim:run(1)
	local person = sim.People.get(player)
	if person.profile.book == "" then
		ask(sim, player, "ChooseElement", "fire")
		sim:run(1)
		ask(sim, player, "ChooseClan", "pennyHares")
		sim:run(1)
	end
	return player, person
end
local function said(name)
	for i = #hooks, 1, -1 do
		if hooks[i].name == name then
			return hooks[i].fields
		end
	end
	return nil
end
local function last(sim, player, message)
	for i = #sim.out, 1, -1 do
		if sim.out[i].player == player and sim.out[i].name == message then
			return sim.out[i].args[1]
		end
	end
	return nil
end
local function each(list, ...)
	for _, fn in list do
		fn(...)
	end
end
local function total(list)
	local n = 0
	for _, some in list do
		n += some
	end
	return n
end

local sim = server()
local Content, Loot, Forge = sim:need(Shared .. "Content"), sim:need(Shared .. "Rules/Loot"), sim:need(Shared .. "Rules/Forge")
local Grind, Total = Content.grind, sim:need(Shared .. "Rules/Odds").Total
local Look = sim:need(Shared .. "Looks/Loot")

-- ───────────────────────── the lists ─────────────────────────
for _, item in Content.loot do
	check(item.id .. " has a rank and words", Content.rank[item.rank] ~= nil and #item.name > 2 and #item.line > 5)
	check(item.id .. " belongs to a real captain", item.boss == nil or Content.boss[item.boss] ~= nil)
end
for _, recipe in Content.recipes do
	check(recipe.id .. " fits in a message", #recipe.id <= 40 and string.match(recipe.id, "^[%w_:%.%-]+$") ~= nil)
	for id in recipe.needs or {} do
		check(`{recipe.id} takes real loot`, Content.lootItem[id] ~= nil, id)
	end
	check(recipe.id .. " makes something real", recipe.book == nil or (Content.book[recipe.book] ~= nil and recipe.name ~= ""))
	check(recipe.id .. " does not give a great devil's book away", recipe.book == nil or (Content.book[recipe.book] :: any).withBeast == nil)
end
for _, beast in Content.beasts do
	local born = false
	for _, list in Grind.Beast.born do
		born = born or list[beast.id] ~= nil
	end
	check(beast.id .. " can be forged", born)
end
for rank, list in Grind.Beast.born do
	for id in list do
		check(`{id}, rank {rank}, is a beast`, Content.beast[id] ~= nil)
	end
end
do -- every piece can be drawn
	local n = 0
	local pen = { low = false }
	for _, name in { "shape", "post", "cone", "ring", "light", "sheet" } do
		pen[name] = function()
			n += 1
		end
	end
	local d = sim:need(Shared .. "Kit/Draw").new(pen)
	for _, item in Content.loot do
		n = 0
		Look.draw(d, item.id, sim.env.CFrame.new(0, 2, 0), 1.3)
		check(item.id .. " has a shape", n >= 3 and n <= 32, n)
		Look.glow(d, item.id, sim.env.Vector3.new(0, 0, 0), 1.3, 1)
	end
end

-- ───────────────────────── drops ─────────────────────────
for _, who in { "light", "caster", "heavy", "mid", "captain", "wild" } do
	local before = 0
	for level = 1, 80 do
		local sum, middle = 0, 0
		for rank, share in Loot.chances(level, who, 1) do
			sum += share
			middle += share * rank
		end
		if math.abs(sum - 1) > 1e-9 then
			check(`{who} on level {level} adds up`, false, sum)
		end
		if middle < before - 1e-9 then
			check(`{who} gets better with every level`, false, level)
		end
		before = middle
	end
end
do
	local roll = 12345
	local function rng()
		roll = roll * 16807 % 2147483647
		return (roll - 1) / 2147483646
	end
	local n = { captain = 0, light = 0 }
	for _ = 1, 2000 do
		n.light += #Loot.drops(1, { kind = "knight", role = "light" }, 0, {}, rng)
		local list = Loot.drops(6, { kind = "boss", captain = true, content = "ladyFrostpane" }, 1, {}, rng)
		n.captain += #list
		if not table.find(list, "frostTear") then
			check("a captain always leaves the trophy", false)
		end
	end
	check("a small animal in a wave counts like a heavy knight", Loot.who({ kind = "beast", role = "beast", boss = false }) == "heavy")
	check("a wild one that comes alone leaves a pile", Loot.who({ kind = "beast", role = "beast", boss = true }) == "wild")
	check("a small knight leaves seven pieces in ten", math.abs(n.light / 2000 - Grind.Drop.pieces.light) < 0.06, n.light / 2000)
	check("a captain leaves a pile", n.captain / 2000 >= Grind.Drop.pieces.captain, n.captain / 2000)
end

-- ───────────────────────── chances of a beast ─────────────────────────
local function chances(Content, Forge)
	for _, recipe in Content.recipes do
		if recipe.kind == "beast" then
			for _, charm in { "none", "lucky", "ultra" } do
				local best = 0
				for _, luck in { 1, 1.4, 2, 5, 20, 300, 1e6 } do
					for _, start in { { forges = 0, ultraDry = 0, beasts = {} }, { forges = 9, ultraDry = 0, beasts = {} }, { forges = 9, ultraDry = 14, beasts = { overlord = {} } } } do
						local list = Forge.odds(start, recipe.id, if charm == "none" then nil else charm, luck)
						local sum, devil, high, small = 0, 0, 0, 0
						for _, entry in list do
							sum += entry.units
							devil += if entry.devil then entry.units else 0
							high += if entry.rank == "S" or entry.rank == "SS" then entry.units else 0
							small += if entry.rank == "F" or entry.rank == "E" then entry.units else 0
							if entry.units < 0 or not Content.beast[entry.id] then
								check(`{recipe.id} {charm} has only real entries`, false, entry.id)
							end
							if entry.devil and not (entry.book and (Content.book[entry.book] :: any).withBeast == entry.id) then
								check(`{entry.id} brings its own grimoire`, false, entry.book)
							end
						end
						if sum ~= Total then
							check(`{recipe.id} {charm} luck {luck} adds up to 100%`, false, sum)
						end
						if charm == "ultra" then
							check(`{recipe.id} ultra luck {luck} is S or SS for sure`, high == Total, high)
							if start.ultraDry == 14 then
								check("the 15th is the devil", devil == Total, devil)
							else
								check(`the devil has 5% to 10% with luck {luck}`, devil >= 0.05 * Total - 1 and devil <= 0.1 * Total + 1, devil / Total)
							end
						elseif start.forges == 0 then
							check("the first beast is D or better", small == 0, small)
						else
							check(`{recipe.id} {charm}: more luck never hurts`, high >= best, `{high} after {best}`)
							best = high
						end
					end
				end
			end
		end
	end
end
chances(Content, Forge)

-- The same with the devils open: a pretend list goes into the game before anything reads it.
do
	local function row(id, rank)
		local function attack(slot, damage)
			return `{slot} = \{ id = "{id}.{slot}", name = "{slot}", shape = "burst", radius = 6, damage = {damage}, cooldown = 10 \}`
		end
		return `\{ id = "{id}", rank = "{rank}", name = "{id}", element = "fire", rarity = "rare", {attack("basic", 0.5)}, {attack("special", 3)}, {attack("ultimate", 18)} \}`
	end
	local function open(list)
		local other = Harness.new({ quiet = true, flags = { IsStudio = false } })
		local shared = other.game:GetService("ReplicatedStorage").Shared
		local rows = {}
		for _, one in list do
			table.insert(rows, row(one[1], one[2]))
			if one[3] ~= "no look" and not shared.Looks.Beasts:FindFirstChild(one[1]) then
				local look = Instance.new("ModuleScript")
				look.Name, look.Parent = one[1], shared.Looks.Beasts
			end
		end
		local old = shared.Content:FindFirstChild("Devils")
		if old then
			old:Destroy()
		end
		local file = Instance.new("ModuleScript")
		file.Name, file.Source, file.Parent = "Devils", `return \{ open = true, list = \{ {table.concat(rows, ", ")} \} \}`, shared.Content
		return other:need(Shared .. "Content"), other:need(Shared .. "Rules/Forge")
	end
	local all = {
		{ "emberhound", "F" }, { "titivillus", "E" }, { "naberius", "D" }, { "andras", "C" }, { "mammon", "B" }, { "naamah", "A" },
		{ "astaroth", "S" }, { "adramelech", "S" }, { "overlord", "SS" },
	}
	local C, F = open(all)
	chances(C, F)
	local born = C.grind.Beast.born
	check("players own the devils", #C.beasts == #all and C.beasts[1].id == "emberhound")
	check("the animals still fight", C.beast.puddle ~= nil and #C.wilds >= 8, #C.wilds)
	check("a devil comes with its own rank or one better", born.C.andras == 2 and born.C.naberius == 1 and born.B.andras == 1 and born.A.andras == nil)
	check("the first rank has only its own", born.F.emberhound == 2 and born.F.titivillus == nil)
	check("a great devil only comes as a great devil", born.devil.overlord == 1 and born.SS.overlord == nil and born.SS.astaroth == 1)

	C, F = open({ { "emberhound", "F" }, { "titivillus", "E", "no look" }, { "astaroth", "S" }, { "overlord", "SS" } })
	chances(C, F)
	born = C.grind.Beast.born
	check("a rank without a devil takes the nearest below", born.C.emberhound == 1 and born.C.astaroth == nil and born.A.emberhound == 1)
	check("one without a look stays out", born.E.titivillus == nil and born.E.emberhound == 1)
	C, F = open({ { "naberius", "D" }, { "overlord", "SS" } })
	check("with none below it takes the nearest above", C.grind.Beast.born.F.naberius == 1)

	-- great devils one after another
	C, F = open({ { "emberhound", "F" }, { "astaroth", "S" }, { "overlord", "SS" }, { "lilith", "SS" } })
	C.grind.Beast.great.lilith = "cinderbound" -- a pretend book until hers is there
	C.grind.Beast.born.devil, C.grind.Beast.born.SS.lilith = { overlord = 1, lilith = 1 }, nil
	local function greats(have)
		local out = {}
		for _, entry in F.odds({ forges = 9, ultraDry = 14, beasts = have }, "beast.F", "ultra", 1) do
			out[entry.id] = entry.units
		end
		return out
	end
	check("great devils have equal shares", greats({}).overlord == Total / 2 and greats({}).lilith == Total / 2)
	check("never one you have", greats({ overlord = {} }).lilith == Total and greats({ overlord = {} }).overlord == nil)
	check("until you have them all", greats({ overlord = {}, lilith = {} }).overlord == Total / 2)
end
do
	local list = Forge.odds({ forges = 3, ultraDry = 0, beasts = {} }, "beast.F", nil, 1)
	check("the smallest roll gives the first entry", Forge.pick(list, 0) == list[1])
	check("the biggest roll gives the last entry", Forge.pick(list, 0.9999999999) == list[#list])
	local units, seen = {}, {}
	for _, entry in list do
		units[entry] = entry.units
	end
	for i = 0, 99999 do
		local got = Forge.pick(list, i / 100000)
		seen[got] = (seen[got] or 0) + 1
	end
	for entry, n in units do
		if seen[entry] ~= n then
			check(`{entry.id} {entry.rank} comes out exactly as often as shown`, false, `{seen[entry]} of {n}`)
		end
	end
	local short = Forge.byRank(list)
	check("the short list has nine rows", #short == 9, #short)
end

-- ───────────────────────── endless levels ─────────────────────────
do
	local profile = { ups = {}, loot = {}, ink = 0, forges = 1, beasts = {} }
	local pieces, before = 0, 0
	for level = 0, 60 do
		profile.ups["power.strength"] = level
		local needs = Forge.needs(profile, "power.strength")
		local id, n = next(needs)
		local worth = Loot.value(id) * 1000 + n
		if worth <= before then
			check("each level costs more", false, level)
		end
		before, pieces = worth, pieces + n
	end
	check("sixty levels stay possible", pieces < 3000, pieces)
	profile.ups["power.reach"] = 25
	local ok, why = Forge.can(profile, "power.reach")
	check("long arms end somewhere", not ok and why == "As good as it gets", why)
end

-- ───────────────────────── what a level promises ─────────────────────────
do
	local before, top = 0, 0
	local words = {}
	for level = 1, 40 do
		local usual, best = Loot.range(level)
		local low, high = Content.rank[usual].order, Content.rank[best].order
		check("a higher level never leaves worse loot", low >= before and high >= top and high > low - 1, level)
		before, top = low, high
		if level <= 6 or level % 6 == 0 then
			table.insert(words, `{level}: {usual} to {best}`)
		end
	end
	check("the first level leaves F, a late one the best", Loot.range(1) == "F" and top == 8)
	print("  loot by level: " .. table.concat(words, ", "))
end

-- ───────────────────────── double loot ─────────────────────────
do
	local plain, double = 0, 0
	local b = { ink = 0, luck = 0, torn = 0, might = 1, life = 1, timesInk = 1, timesGain = 1 }
	local save = Loot.fresh()
	save.owned = { doubleLoot = true }
	Loot.boost(save, b)
	for i = 1, 400 do
		local roll = (i * 0.618) % 1
		local function rng()
			roll = (roll * 7.13 + 0.217) % 1
			return roll
		end
		plain += #Loot.drops(3, { kind = "knight", role = "light" }, 0, {}, rng)
		double += #Loot.drops(3, { kind = "knight", role = "light" }, 0, b, rng)
	end
	check("Double Loot is really double", math.abs(double / plain - 2) < 0.2, double / plain)
end

-- ───────────────────────── better pieces also pay ─────────────────────────
do
	local function same(a, b)
		for id, n in a or { missing = 1 } do
			if b[id] ~= n then
				return false
			end
		end
		for id, n in b do
			if (a or {})[id] ~= n then
				return false
			end
		end
		return true
	end
	local cost, there = Loot.cover({ scrap = 9, gear = 4 }, { scrap = 6 })
	check("the pieces asked for go first", same(cost, { scrap = 6 }) and there.scrap == 9)
	cost, there = Loot.cover({ scrap = 2, gear = 3, gem = 9 }, { scrap = 6 })
	check("then the next better ones", same(cost, { scrap = 2, gear = 3, gem = 1 }) and there.scrap == 6, there.scrap)
	cost, there = Loot.cover({ scrap = 50, shard = 3 }, { scrap = 20, shard = 20 })
	check("worse ones never do", cost == nil and there.scrap == 50 and there.shard == 3)
	cost, there = Loot.cover({ shard = 25 }, { scrap = 20, shard = 20 })
	check("no piece pays twice", cost == nil and there.shard == 25 and there.scrap == 5, there.scrap)
	cost = Loot.cover({ bellTongue = 30, gem = 1 }, { scrap = 2 })
	check("trophies stand in for nothing", cost == nil)
	cost, there = Loot.cover({ bellTongue = 7, gem = 400 }, { bellTongue = 8, shard = 30 })
	check("and nothing stands in for trophies", cost == nil and there.bellTongue == 7 and there.shard == 30)
	cost = Loot.cover({ bellTongue = 9, shard = 10, gear = 40 }, { bellTongue = 8, shard = 30 })
	check("a captain's book can be paid with both", same(cost, { bellTongue = 8, shard = 10, gear = 20 }))
	local rich = { ups = { ["power.strength"] = 38 }, loot = { gem = 100, horn = 900 }, ink = 0, forges = 1, beasts = {} }
	local most = 0
	for id, n in Forge.needs(rich, "power.strength") do
		most = Loot.value(id) * 100 + n
	end
	check("high levels still want the best loot", most > 800 and Forge.can(rich, "power.strength"), most)
	check("beasts want exactly their own", not Forge.can({ ups = {}, loot = { scrap = 19, gem = 500 }, ink = 0, forges = 1, beasts = {} }, "beast.F"))
end

-- ───────────────────────── a broken save ─────────────────────────
do
	local bad = {
		bag = { scrap = 3, nonsense = 5, gem = -4, shard = 0 / 0, gear = 2.7 }, loot = "what", ups = { ["power.bag"] = 1e99, other = 3 }, autoSell = "Z",
		kills = -5, forges = "x", lucky = 1e99, ultra = 0 / 0, used = 7, ultraBar = 900, ultraDry = 3, beasts = { puddle = { star = 1 }, stormtrunk = { star = 0, rank = "Q" } }, owned = {},
	}
	local ok, whyNot = pcall(Loot.repair, bad)
	check("a broken save is repaired", ok, whyNot)
	check("only real loot stays", bad.bag.scrap == 3 and bad.bag.nonsense == nil and bad.bag.gem == nil and bad.bag.shard == nil)
	check("numbers are whole and sane", bad.kills == 0 and bad.ultra == 0 and bad.ultraBar <= 100 and bad.autoSell == "off" and bad.ultraDry == 3)
	check("old beasts get a rank", Content.rank[bad.beasts.puddle.rank] ~= nil and Content.rank[bad.beasts.stormtrunk.rank] ~= nil)
end

-- ───────────────────────── the server: bag ─────────────────────────
local player, person = start(sim, "Anna", 101)
local profile = person.profile
local run = { level = 1, tier = 1, area = Content.areas[1], index = 1, kind = "wave", recommended = 100, bonus = 0, auto = false }
check("a new save has an empty bag", next(profile.bag) == nil and next(profile.loot) == nil and profile.kills == 0)
check("the bag starts with 40 places", Loot.room(profile) == 40, Loot.room(profile))

hooks.away = true
local captain = { kind = "boss", content = "crackbell", role = "boss", boss = true, captain = true, x = 10, z = 10, last = true }
each(hooks.onKill, person, captain, run)
local drop = said("drop")
check("a captain drops loot", drop ~= nil and #drop.list >= Grind.Drop.pieces.captain, drop and #drop.list)
check("beaten enemies are counted", profile.kills == 1)
local clock = sim.env.workspace:GetServerTimeNow()
each(hooks.onStep, person, run, clock, 10, 10)
check("loot settles before it can be taken", said("take") == nil)
each(hooks.onStep, person, run, clock + 1, 200, 200)
check("loot far away stays", said("take") == nil and next(profile.bag) == nil)
each(hooks.onStep, person, run, clock + 1, 10, 10)
local take = said("take")
check("walking over loot picks it up", take ~= nil and total(profile.bag) == #drop.list, total(profile.bag))
check("the message says how full the bag is", take and take.count == total(profile.bag) and take.room == 40 and #take.ids == #drop.list)

do
	-- a small knight leaves nothing three times in ten, but never one of a new player's first
	local kept = profile.kills
	local empty = 0
	for i = 1, 60 do
		profile.kills = if i <= 30 then i % Grind.Drop.sure else 100
		local before = said("drop")
		each(hooks.onKill, person, { kind = "knight", content = "ringer", role = "light", x = 900, z = 900 }, run)
		if said("drop") == before then
			empty += 1
			check("a new player's first enemies always leave something", i > 30, i)
		end
	end
	check("later some leave nothing", empty > 2 and empty < 20, empty)
	profile.kills = kept
	each(hooks.onStep, person, run, clock + 1e4, 0, 0) -- all of it is gone after a while
end

-- a full bag keeps the better piece
profile.bag = { scrap = 40 }
each(hooks.onKill, person, { kind = "beast", content = "stormtrunk", role = "beast", boss = true, x = 0, z = 0 }, { level = 30, tier = 5, area = run.area, index = 1, bonus = 1, auto = false })
each(hooks.onStep, person, run, clock + 2, 0, 0)
check("a full bag never holds more than its places", total(profile.bag) == 40, total(profile.bag))
check("better loot pushes out the worst", (profile.bag.scrap or 0) < 40 and said("take").out == "scrap")
profile.bag = { gem = 40 }
each(hooks.onKill, person, { kind = "knight", content = "ringer", role = "heavy", x = 0, z = 0 }, run)
each(hooks.onStep, person, run, clock + 3, 0, 0)
check("worse loot stays on the ground", profile.bag.gem == 40 and total(profile.bag) == 40)
check("the player hears that the bag is full", said("bagFull") ~= nil)

-- auto-farm walks to the loot, and what it does not reach comes by itself
profile.bag = {}
person.auto = true
each(hooks.onKill, person, { kind = "knight", content = "ringer", role = "heavy", x = 500, z = 0 }, run)
each(hooks.onStep, person, run, clock + 2.5, -300, 0)
check("auto-farm first gets a moment to walk there", total(profile.bag) == 0)
each(hooks.onStep, person, run, clock + 6, nil, nil)
check("then the loot comes by itself", total(profile.bag) > 0)
person.auto = false
profile.bag = {}
profile.owned.magnet = true
each(hooks.onKill, person, { kind = "knight", content = "ringer", role = "heavy", x = 500, z = 0 }, run)
each(hooks.onStep, person, run, clock + 5, 0, 0)
check("the Loot Magnet brings it at once", total(profile.bag) > 0)
profile.owned.magnet = nil

-- falling loses the bag, going home keeps it
profile.bag, profile.loot = { gem = 3, scrap = 5 }, { bone = 2 }
each(hooks.onOver, person, "fell", run)
check("falling loses the bag", next(profile.bag) == nil and profile.loot.bone == 2 and profile.loot.gem == nil)
sim:run(0.2)
profile.bag, profile.loot = { gem = 3, scrap = 5 }, { bone = 2 }
each(hooks.onOver, person, "home", run)
check("going home brings the bag into the chest", next(profile.bag) == nil and profile.loot.gem == 3 and profile.loot.scrap == 5 and profile.loot.bone == 2)

-- selling by itself, but never a trophy
ask(sim, player, "AutoSell", "E")
sim:run(0.2)
check("auto-sell is remembered", profile.autoSell == "E")
profile.bag, profile.loot = { scrap = 5, shard = 5, gear = 5, bellTongue = 1 }, {}
local ink = profile.ink
each(hooks.onOver, person, "home", run)
check("auto-sell takes that rank and below", profile.loot.scrap == nil and profile.loot.shard == nil and profile.loot.gear == 5 and profile.loot.bellTongue == 1)
check("auto-sell pays", profile.ink > ink)
ask(sim, player, "AutoSell", "nonsense")
sim:run(0.5)
check("auto-sell only knows ranks", profile.autoSell == "E")
ask(sim, player, "AutoSell", "off")
sim:run(0.5)

-- ───────────────────────── the server: selling ─────────────────────────
profile.loot = { gear = 10 }
ink = profile.ink
ask(sim, player, "SellLoot", "gear", 4)
sim:run(0.2)
check("nobody sells in the middle of a run", profile.loot.gear == 10 and profile.ink == ink)
hooks.away = false
ask(sim, player, "SellLoot", "gear", 4)
sim:run(0.2)
check("selling pays the shown price", profile.loot.gear == 6 and profile.ink > ink and math.abs(profile.ink - ink - 4 * Forge.price(profile, "gear", person.boosts)) < 1.01, profile.ink - ink)
ask(sim, player, "SellLoot", "gear", 1000000)
sim:run(0.2)
check("selling more than there is sells what there is", profile.loot.gear == nil)
ink = profile.ink
ask(sim, player, "SellLoot", "gear", 1)
ask(sim, player, "SellLoot", "gear", -5)
ask(sim, player, "SellLoot", "gear", 1.5)
ask(sim, player, "SellLoot", "nothing", 1)
sim:run(0.5)
check("selling nothing pays nothing", profile.ink == ink)

profile.loot = { gear = 3, gem = 2, bellTongue = 1 }
local worth = Forge.worth(profile, { gear = 3, gem = 2 }, person.boosts)
ask(sim, player, "SellAll")
sim:run(0.5)
check("selling everything keeps the trophies", profile.loot.gear == nil and profile.loot.gem == nil and profile.loot.bellTongue == 1)
check("and pays for all of it", math.abs(profile.ink - ink - worth) < 1.01, `{profile.ink - ink} of {worth}`)

-- ───────────────────────── the server: forge ─────────────────────────
local Pay = sim:need(Systems .. "Pay")
local realRng = Pay.rng
local function roll(...)
	local list, i = { ... }, 0
	Pay.rng = function()
		i = i % #list + 1
		return list[i]
	end
end
profile.loot = { scrap = 9 }
ask(sim, player, "Forge", "beast.F", 1)
sim:run(0.5)
check("nine pieces are not enough", profile.forges == 0 and next(profile.beasts) == nil and profile.loot.scrap == 9)
profile.loot = { scrap = 500 }
roll(0)
ask(sim, player, "Forge", "beast.F", 10)
sim:run(0.5)
local reveal = last(sim, player, "Reveal")
check("the first beast is made alone and is D or better", profile.forges == 1 and reveal and #reveal.items == 1 and reveal.items[1].rank == "D" and reveal.first == true)
check("it walks beside you at once", profile.beast == reveal.items[1].id and reveal.items[1].isNew)
check("it cost ten pieces", profile.loot.scrap == 490)
check("the scene can offer another one", reveal.again ~= nil and reveal.again.recipe == "beast.F")
ask(sim, player, "Forge", "beast.F", 10, "none")
sim:run(0.5)
reveal = last(sim, player, "Reveal")
check("ten at once work after that", profile.forges == 11 and #reveal.items == 10 and profile.loot.scrap == 290, profile.forges)
check("doubles become stars", profile.beasts.emberhound.star == 5, profile.beasts.emberhound.star)
check("and then fill the Ultra Luck bar", profile.ultraBar > 11 * Grind.Beast.bar.F, profile.ultraBar)
-- a better rank lifts a beast you have and keeps what it learned
profile.beasts.emberhound.train = 77
local function rollOf(id, rank) -- the roll that gives exactly this
	local at = 0
	for _, entry in Forge.odds(profile, "beast.F", nil, Forge.luck(profile, person.boosts)) do
		if entry.id == id and entry.rank == rank then
			return (at + 0.5) / Total
		end
		at += entry.units
	end
	return nil
end
roll(rollOf("emberhound", "E"))
ask(sim, player, "Forge", "beast.F", 1)
sim:run(0.5)
reveal = last(sim, player, "Reveal")
check("a better rank lifts your beast", profile.beasts.emberhound.rank == "E" and reveal.items[1].from == "F" and profile.beasts.emberhound.train == 77 and profile.beasts.emberhound.star == 5, reveal.items[1].id)
roll(0)
ask(sim, player, "Forge", "beast.F", 1)
sim:run(0.5)
check("a worse rank never lowers it", profile.beasts.emberhound.rank == "E")

-- Ultra Luck, with somebody else in the lobby
local ben = start(sim, "Ben", 102)
profile.ultra, profile.loot = 1, { scrap = 60 }
roll(0.9999999)
ask(sim, player, "Forge", "beast.F", 1, "ultra")
sim:run(0.5)
reveal = last(sim, player, "Reveal")
check("Ultra Luck can bring the devil and its grimoire", reveal.items[1].devil and reveal.items[1].id == "overlord" and reveal.items[2] and reveal.items[2].kind == "book" and reveal.items[2].id == "cinderbound")
check("both are really there", profile.beasts.overlord ~= nil and profile.beasts.overlord.rank == "SS" and profile.books.cinderbound ~= nil and profile.beast == "overlord")
local text
for _, one in sim.out do
	if one.player == ben and one.name == "Toast" then
		text = one.args[1]
	end
end
check("the others hear about a devil beast", text ~= nil and string.find(text, "Anna") ~= nil and string.find(text, "Infernal") ~= nil, text)
check("and see the fire", last(sim, ben, "Run") ~= nil and last(sim, ben, "Run")[1].name == "forged")
check("the Ultra Luck is used up", profile.ultra == 0 and profile.ultraDry == 0)
check("the reveal counts to the sure devil", reveal.before >= 1 and reveal.pity == Grind.Beast.ultraSure, reveal.before)
local before = profile.forges
ask(sim, player, "Forge", "beast.F", 1, "ultra")
sim:run(0.5)
check("without Ultra Luck nothing happens", profile.forges == before and profile.loot.scrap == 40)
profile.ultra = 2
roll(0)
ask(sim, player, "Forge", "beast.F", 10, "ultra")
sim:run(0.5)
reveal = last(sim, player, "Reveal")
check("Ultra Luck gives S at the least, one at a time", reveal.items[1].rank == "S" and profile.ultra == 1 and profile.ultraDry == 1)
check("and the count goes down by one", reveal.before == Grind.Beast.ultraSure and reveal.pity == reveal.before - 1)

-- bought luck
profile.ultra, profile.lucky, profile.loot = 0, 0, { scrap = 400 }
profile.bought.ultraLuck, profile.bought.luckyInk = 1, 1
check("bought luck counts where it may be sold", Forge.charms(profile, "ultra", true) == 1 and Forge.charms(profile, "lucky", true) == 10)
check("and does not count where it may not", Forge.charms(profile, "ultra", false) == 0 and Forge.charms(profile, "lucky", false) == 0)
before = profile.forges
ask(sim, player, "Forge", "beast.F", 4, "lucky")
sim:run(0.5)
check("Lucky Ink is used up one for each beast", profile.forges == before + 4 and Forge.charms(profile, "lucky", true) == 6)
sim:run(1)
ask(sim, player, "Forge", "beast.F", 1, "nonsense")
ask(sim, player, "Forge", "power.nonsense", 1)
ask(sim, player, "Forge", "beast.F", 0)
ask(sim, player, "Forge", "power.strength", 1, "lucky")
sim:run(1)
check("nonsense does nothing", profile.forges == before + 4 and Forge.charms(profile, "lucky", true) == 6 and profile.ups["power.strength"] == nil)

-- grimoires, power-ups, stars
profile.loot = { scrap = 40, shard = 40, bone = 100, gear = 100 }
ask(sim, player, "Forge", "book.hearthbook", 5)
sim:run(1)
reveal = last(sim, player, "Reveal")
check("a grimoire is made for sure, one at a time", profile.books.hearthbook ~= nil and profile.loot.scrap == 20 and profile.loot.shard == 20 and #reveal.items == 1 and reveal.items[1].kind == "book")
ask(sim, player, "Forge", "power.strength", 1)
sim:run(1)
check("a power-up gains a level", profile.ups["power.strength"] == 1 and profile.loot.scrap == 14)
profile.loot.scrap = 3
ask(sim, player, "Forge", "power.strength", 1)
sim:run(1)
check("better pieces fill the gap", profile.ups["power.strength"] == 2 and profile.loot.scrap == nil and profile.loot.shard == 15, profile.loot.shard)
profile.ink = 100
ask(sim, player, "Forge", "power.luck", 1)
sim:run(1)
check("luck can be raised with ink", profile.ups["power.luck"] == 1 and profile.ink == 40, profile.ink)
check("and it counts", person.boosts.luck == nil or person.boosts.luck > 0)
ask(sim, player, "Forge", "power.luck", 1)
sim:run(1)
check("not without enough ink", profile.ups["power.luck"] == 1 and profile.ink >= 0)
do -- luck for ink
	local lucky, ultra = profile.lucky, profile.ultra
	local price = Forge.ink(profile, "charm.lucky")
	profile.ink = price * 2
	ask(sim, player, "Forge", "charm.lucky", 5)
	sim:run(1)
	check("ink buys one Lucky Ink at a time", profile.lucky == lucky + 1 and profile.ink == price, profile.ink)
	check("the next one costs more", Forge.ink(profile, "charm.lucky") > price)
	ask(sim, player, "Forge", "charm.lucky", 1)
	sim:run(1)
	check("too little ink buys nothing", profile.lucky == lucky + 1 and profile.ink == price)
	profile.ink = Forge.ink(profile, "charm.ultra")
	ask(sim, player, "Forge", "charm.ultra", 1)
	sim:run(1)
	check("and an Ultra Luck for a lot", profile.ultra == ultra + 1 and profile.ink == 0 and price * 15 < Forge.ink(profile, "charm.ultra"))
	profile.lucky, profile.ultra = lucky, ultra
end
profile.beasts.puddle = { star = 0, aspect = "bright", rank = "D" }
ask(sim, player, "Enhance", "puddle")
sim:run(0.5)
check("a star costs loot of its rank", profile.beasts.puddle.star == 1 and profile.loot.gear == 88)
profile.beasts.puddle.star = 5
ask(sim, player, "Enhance", "puddle")
ask(sim, player, "Enhance", "stillwing")
sim:run(0.5)
check("five stars are the end", profile.beasts.puddle.star == 5 and profile.loot.gear == 88)
hooks.away = true
ask(sim, player, "Forge", "power.strength", 1)
ask(sim, player, "Enhance", "puddle")
sim:run(1)
check("the forge is only in the lobby", profile.ups["power.strength"] == 2)
hooks.away = false

-- what the screens see
local view = {}
each(hooks.extra, person, view)
check("the screens know luck and room", view.luck >= 1 and view.bagRoom >= 40 and view.paidLuck == true and view.lucky == 6 and view.ultra >= 0 and #view.luckFrom >= 1)
local shown = 0
for _, part in view.luckFrom do
	shown += part.amount
end
check("every bit of luck is explained", math.abs(shown - (view.luck - 1)) < 0.002, shown)
Pay.rng = realRng

-- a rebirth brings an Ultra Luck, once
local ultra = profile.ultra
profile.rebirths += 1
sim.People.changed(person)
sim.People.changed(person)
check("every rebirth brings one Ultra Luck", profile.ultra == ultra + 1, profile.ultra)

-- a wild beast leaves Lucky Ink
local lucky = profile.lucky
each(hooks.onWin, person, Content.areas[1], { kind = "wild", index = 13 }, {})
check("a wild beast leaves Lucky Ink", profile.lucky == lucky + 1)

-- leaving in the middle of a run: the bag is in the chest next time
profile.bag, profile.loot = { gem = 2 }, { scrap = 1 }
sim:leave(player)
sim:run(3)
local again = server({ jobId = "server-2" })
player, person = start(again, "Anna", 101)
check("a bag left behind by a crash comes home", person.profile.loot.gem == 2 and person.profile.loot.scrap == 1 and next(person.profile.bag) == nil)
check("everything was saved", person.profile.beasts.overlord ~= nil and person.profile.ups["power.strength"] == 2 and person.profile.autoSell == "off")

-- ───────────────────────── the phone ─────────────────────────
local get = Harness.client(again, player)
local Drops = get("Drops")
local Link = again:need(Systems .. "Link")
local function tell(name, fields)
	Link.send(player, "Run", { { name = name, fields = fields } })
	again:run(0.2)
end
local list, ids = {}, {}
for i, item in Content.loot do
	table.insert(list, { id = i, item = item.id, x = i * 2, z = 4 })
	if i <= 6 then
		table.insert(ids, i)
	end
end
tell("drop", { list = list, x = 0, z = 0 })
again:run(1.5)
check("loot lies on the ground", Drops.count() == #list, Drops.count())
local V3 = again.env.Vector3
local near = Drops.near(V3.new(7, 3, 0))
check("the way to the nearest piece is known", near ~= nil and (near.X == 6 or near.X == 8) and near.Z == 4, near)
tell("take", { list = { { item = "scrap", n = 6 } }, ids = ids, count = 6, room = 40 })
again:run(1)
check("taken loot is gone from the ground", Drops.count() == #list - 6, Drops.count())
tell("lootGone", { ids = { 7, 8 } })
again:run(1)
check("so is loot that lay too long", Drops.count() == #list - 8, Drops.count())
tell("bagLost", { list = { scrap = 30, gem = 2 } })
tell("bagHome", { list = { scrap = 200, gem = 2, bellTongue = 1 } })
again:run(3)
do
	local State = get("State")
	local bag = State.view.bag
	State.view.bag = { frostTear = State.view.bagRoom }
	check("nobody is sent to loot that does not fit", Drops.near(V3.new(0, 0, 0)) == nil)
	State.view.bag = { gem = State.view.bagRoom }
	check("a trophy always finds a place", Drops.near(V3.new(0, 0, 0)) ~= nil)
	State.view.bag = bag
end
tell("over", { how = "home", level = 1, index = 1, power = 1, ink = 1, seconds = 1, things = {} })
again:run(1)
check("nothing stays behind after a run", Drops.count() == 0 and Drops.near(V3.new(0, 0, 0)) == nil, Drops.count())

done()
