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
local Content, Loot, Forge, Mix = sim:need(Shared .. "Content"), sim:need(Shared .. "Rules/Loot"), sim:need(Shared .. "Rules/Forge"), sim:need(Shared .. "Rules/Mix")
local MOST = sim:need(Shared .. "Config").Beast.maxStar
local Grind, Total = Content.grind, sim:need(Shared .. "Rules/Odds").Total
local Look = sim:need(Shared .. "Looks/Loot")

-- ───────────────────────── the lists ─────────────────────────
for _, item in Content.loot do
	check(item.id .. " has a rank, an element and words", Content.rank[item.rank] ~= nil and Content.element[item.element] ~= nil and #item.name > 2 and #item.line > 5)
	check(item.id .. " belongs to a real captain", item.boss == nil or Content.boss[item.boss] ~= nil)
end
for _, recipe in Content.recipes do
	check(recipe.id .. " fits in a message", #recipe.id <= 40 and string.match(recipe.id, "^[%w_:%.%-]+$") ~= nil)
	for id in recipe.needs or {} do
		check(`{recipe.id} takes real loot`, Content.lootItem[id] ~= nil, id)
	end
	check(recipe.id .. " makes something real", recipe.book == nil or (Content.book[recipe.book] ~= nil and recipe.name ~= ""))
	check(recipe.id .. " does not give a devil's book away", recipe.book == nil or (Content.book[recipe.book] :: any).withBeast == nil)
end
for _, beast in Content.beasts do
	local born = false
	for _, list in Grind.Beast.born do
		born = born or list[beast.id] ~= nil
	end
	check(beast.id .. " can be forged once it has a look", born == (sim.game:GetService("ReplicatedStorage").Shared.Looks.Beasts:FindFirstChild(beast.id) ~= nil))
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
				for i, luck in { 1, 1.4, 2, 5, 20, 300, 1e6 } do
					local ink = i % 2 == 0 -- every second time with Devil Ink from the shop
					for _, start in { { forges = 0, beasts = {} }, { forges = 9, beasts = {} }, { forges = 900, beasts = { overlord = {} } } } do
						local list = Forge.odds(start, recipe.id, if charm == "none" then nil else charm, luck, ink)
						local sum, devil, high, small, top = 0, 0, 0, 0, 0
						for _, entry in list do
							sum += entry.units
							devil += if entry.devil then entry.units else 0
							high += if entry.rank == "S" or entry.rank == "SS" then entry.units else 0
							small += if entry.rank == "F" or entry.rank == "E" then entry.units else 0
							top += if entry.rank == "SS" and not entry.devil then entry.units else 0
							if entry.units < 0 or not Content.beast[entry.id] then
								check(`{recipe.id} {charm} has only real entries`, false, entry.id)
							end
							if entry.book and (not entry.devil or (Content.book[entry.book] :: any).withBeast ~= entry.id) then
								check(`only a devil brings a grimoire, its own ({entry.id})`, false, entry.book)
							end
						end
						if sum ~= Total then
							check(`{recipe.id} {charm} luck {luck} adds up to 100%`, false, sum)
						end
						-- exactly, not nearly: no luck, no charm and no number of forges may move it by the smallest step
						if devil ~= (if ink then 100 else 10) then
							check(`a devil is 1 in 10,000, and 1 in 1,000 with Devil Ink ({recipe.id} {charm}, luck {luck})`, false, devil)
						end
						if charm == "ultra" then
							check(`{recipe.id} ultra luck {luck} is S or SS for sure`, high == Total, high)
							check(`{recipe.id} ultra luck {luck} gives SS a quarter or more`, top >= 0.249 * Total and top <= 0.42 * Total, top / Total)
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

-- ───────────────────────── the five emblems ─────────────────────────

-- Every mix there is, 8,568 of them, and what each emblem does.
local function emblems(Content, Mix)
	local ids, F = {}, Content.grind.Forge
	for _, item in Content.loot do
		table.insert(ids, item.id)
	end
	local start = { forges = 9, beasts = {} }
	local function rows(mix, luck, charm)
		local out = {}
		for _, row in Mix.byRank(Mix.odds(start, mix, charm, luck, false)) do
			out[if row.devil then "devil" else row.rank] = row.units
		end
		return out
	end
	local function devilsOf(mix, luck, charm, ink)
		local out = {}
		for _, entry in Mix.odds(start, mix, charm, luck, ink) do
			if entry.devil then
				table.insert(out, `{entry.id} {entry.units}`)
			end
		end
		return table.concat(out, ", ")
	end
	local scraps = Mix.same("F")
	local usual = { [false] = devilsOf(scraps, 1, nil, false), [true] = devilsOf(scraps, 1, nil, true) }

	local n, charms, lucks = 0, { "none", "lucky", "ultra" }, { 1, 1.37, 2, 6.5, 80, 1e7 }
	for a = 1, #ids do
		for b = a, #ids do
			for c = b, #ids do
				for d = c, #ids do
					for e = d, #ids do
						n += 1
						local mix = { ids[a], ids[b], ids[c], ids[d], ids[e] }
						local charm, luck, ink = charms[n % 3 + 1], lucks[n % 6 + 1], n % 7 == 0
						local sum = 0
						for _, entry in Mix.odds(start, mix, if charm == "none" then nil else charm, luck, ink) do
							sum += entry.units
							if entry.units < 0 then
								check("no chance is below zero", false, table.concat(mix, " "))
							end
						end
						if sum ~= Total then
							check("the chances of every mix add up to exactly 100%", false, `{table.concat(mix, " ")}: {sum}`)
						end
						if devilsOf(mix, luck, if charm == "none" then nil else charm, ink) ~= usual[ink] then
							check("no emblem moves a devil, and none of them is called", false, table.concat(mix, " "))
						end
						local factor = Mix.factor(mix, 100)
						if factor < 1 + F.work or factor > 1 + F.work + F.sockets * F.link + 1e-9 then
							check("the forge factor stays in its range", false, factor)
						end
					end
				end
			end
		end
	end
	check("every mix was looked at", n == 8568, n)

	-- a better emblem makes more luck, and every good rank likelier
	local plain = { "scrap", "shard", "gear", "bone", "feather", "scale", "horn", "gem" }
	for _, rest in { "scrap", "gear", "scale", "gem" } do
		for socket = 1, 5 do
			local before, luck = nil, 0
			for _, id in plain do
				local mix = { rest, rest, rest, rest, rest }
				mix[socket] = id
				local now, strength = rows(mix, 1.3), Mix.strength(1.3, mix)
				if strength <= luck then
					check("a better emblem makes more luck", false, id)
				end
				if before then
					local was, is = 0, 0
					for i = #Content.ranks, 2, -1 do
						local rank = Content.ranks[i].id
						was += before[rank]
						is += now[rank]
						if is <= was then
							check(`with {id} instead, {rank} or better comes more often`, false, `{is} after {was}`)
						end
					end
				end
				before, luck = now, strength
			end
		end
	end
	local low, high = rows(Mix.same("F"), 1), rows(Mix.same("SS"), 1)
	check("the best emblems make a clear difference", high.S + high.SS > 100 * (low.S + low.SS) and high.F + high.E < 0.15 * (low.F + low.E), `{high.S + high.SS} and {low.S + low.SS}`)

	-- the element calls a kind of beast and leaves the ranks alone, to the last step
	for _, pair in { { "gear", "bellTongue" }, { "bone", "paperCrown" }, { "feather", "glassFang" }, { "scale", "anchorRing" }, { "gem", "frostTear" } } do
		for luck = 1, 9 do
			local a, b = {}, {}
			for i = 1, 5 do
				a[i], b[i] = pair[1], pair[if i <= luck % 5 + 1 then 2 else 1]
			end
			local one, two = rows(a, luck), rows(b, luck)
			for rank, units in one do
				if units ~= two[rank] then
					check(`{pair[1]} and {pair[2]} have the same rank and the same chances`, false, `{rank}: {units} and {two[rank]}`)
				end
			end
		end
	end
	local function share(mix, id)
		for _, row in Mix.kinds(Mix.odds(start, mix, nil, 1)) do
			if row.id == id then
				return row.units
			end
		end
		return 0
	end
	local called, forged = 0, {}
	for _, rank in Content.ranks do
		for id in Content.grind.Beast.born[rank.id] do
			forged[id] = true
		end
	end
	for _, item in Content.loot do
		for _, beast in Content.beasts do
			local mine = beast.element == item.element and forged[beast.id]
			if mine then
				called += 1
				local five = table.create(5, item.id)
				-- the same luck from another element
				local other = if item.trophy then Mix.same(item.rank) else nil
				local toward, loud = Mix.toward(five)
				check(`{item.name} calls {beast.name}`, toward == item.element and loud == 1, toward)
				if other and Content.lootItem[other[1]].element ~= item.element then
					check(`{beast.name} listens to {item.name}`, share(five, beast.id) > share(other, beast.id), share(five, beast.id))
				end
			end
		end
	end
	check("emblems call beasts", called > 0, called)
	local lean = Mix.lean({ "gem", "scrap", "anchorRing" })
	check("a trophy calls twice as loud, an empty socket is silent", math.abs(lean.water - 2 / 6) < 1e-9 and math.abs(lean.glass - 1 / 6) < 1e-9, lean.water)

	-- neighbours in the ring
	local function links(...)
		local count = 0
		for _, on in Mix.links({ ... }) do
			count += if on then 1 else 0
		end
		return count
	end
	check("five alike are five links", links("gem", "gem", "glassFang", "gem", "gem") == 5)
	check("the last socket touches the first", links("gem", "scrap", "gear", "bone", "gem") == 1)
	check("the order counts", links("gem", "gem", "gem", "scale", "scale") == 3 and links("gem", "scale", "gem", "scale", "gem") == 1)
	check("two empty sockets are no link", links("gem") == 0 and links() == 0)
	check("the factor counts links and work", math.abs(Mix.factor({ "gem", "gem", "gem", "scale", "scale" }, 50) - (1 + 3 * F.link + F.work / 2)) < 1e-9)
	check("work is capped", Mix.worked(1e9) == F.work and Mix.worked(-5) == 0)

	-- while the sockets fill up
	local luck = -1
	for n = 0, 5 do
		local mix = table.create(n, "scrap")
		local now, sum = Mix.strength(1, mix), 0
		for _, entry in Mix.odds(start, mix, nil, 1) do
			sum += entry.units
		end
		check(`{n} emblems: luck grows and the chances still add up`, now > luck and sum == Total, now)
		luck = now
	end
	check("five scraps are 100% luck", math.abs(luck - 1) < 1e-9, luck)
	check("five sockets have to be full", Mix.can({ forges = 1, loot = { scrap = 99 } }, table.create(4, "scrap")) == false and Mix.can({ forges = 1, loot = { scrap = 99 } }, table.create(5, "scrap")) == true)
	check("each emblem is paid", same(Mix.needs({ forges = 1 }, { "scrap", "gem", "scrap", "bellTongue", "gem" }), { scrap = 8, gem = 8, bellTongue = 1 }) and same(Mix.needs({ forges = 0 }, { "scrap", "scrap", "gem", "gem", "gem" }), { scrap = 4, gem = 6 }))
	check("the quick way takes the best and leaves the trophies", table.concat(Mix.best({ forges = 1, loot = { gem = 7, bone = 9, scrap = 50, frostTear = 3 } }), " ") == "gem bone bone scrap scrap")
	check("and says when there is too little", not Mix.ready({ forges = 1, loot = { gem = 7, bone = 9 } }) and Mix.ready({ forges = 0, loot = { gem = 3, bone = 9 } }))
end
emblems(Content, Mix)

-- The same with the devils open: a pretend list goes into the game before anything reads it.
do
	local function row(id, rank, element)
		local function attack(slot, damage)
			return `{slot} = \{ id = "{id}.{slot}", name = "{slot}", shape = "burst", radius = 6, damage = {damage}, cooldown = 10 \}`
		end
		return `\{ id = "{id}", rank = "{rank}", name = "{id}", element = "{element or "fire"}", rarity = "rare", {attack("basic", 0.5)}, {attack("special", 3)}, {attack("ultimate", 18)} \}`
	end
	local function open(list)
		local other = Harness.new({ quiet = true, flags = { IsStudio = false } })
		local shared = other.game:GetService("ReplicatedStorage").Shared
		local rows = {}
		for _, one in list do
			table.insert(rows, row(one[1], one[2], one[3]))
			if one[4] ~= "no look" and not shared.Looks.Beasts:FindFirstChild(one[1]) then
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
		return other:need(Shared .. "Content"), other:need(Shared .. "Rules/Forge"), other:need(Shared .. "Rules/Mix")
	end
	local all = {
		{ "emberhound", "F", "fire" }, { "tollwing", "E", "sound" }, { "cairnhorn", "D", "earth" }, { "shardtail", "C", "glass" }, { "drownlight", "B", "water" },
		{ "hollowstag", "A", "frost" }, { "gatewarden", "S", "storm" }, { "duskwyrm", "SS", "ink" },
		{ "overlord", "DEVIL", "fire" }, { "lilith", "DEVIL", "glass" }, { "beelzebub", "DEVIL", "ink" },
	}
	local C, F, M = open(all)
	chances(C, F)
	emblems(C, M)
	local born = C.grind.Beast.born
	check("players own the new beasts and the devils", #C.beasts == #all and C.beasts[1].id == "emberhound")
	check("the animals still fight", C.beast.puddle ~= nil and #C.wilds >= 8, #C.wilds)
	for _, beast in C.beasts do
		local calls = false
		for _, item in C.loot do
			calls = calls or item.element == beast.element
		end
		check(`some emblem calls {beast.id}`, calls or C.grind.Beast.devils[beast.id] ~= nil)
	end
	check("a beast comes with its own rank or one better", born.C.shardtail == 2 and born.C.cairnhorn == 1 and born.B.shardtail == 1 and born.A.shardtail == nil)
	check("the first rank has only its own", born.F.emberhound == 2 and born.F.tollwing == nil)
	check("a devil only comes as a devil", born.devil.overlord == 1 and born.SS.overlord == nil and born.SS.duskwyrm == 2)
	local L = C.grind.Beast.devils
	check("three devils", L.overlord and L.lilith and L.beelzebub and not L.duskwyrm)

	C, F = open({ { "emberhound", "F" }, { "tollwing", "E", "sound", "no look" }, { "gatewarden", "S" }, { "overlord", "DEVIL" } })
	chances(C, F)
	born = C.grind.Beast.born
	check("a rank without a beast takes the nearest below", born.C.emberhound == 1 and born.C.gatewarden == nil and born.A.emberhound == 1)
	check("one without a look stays out", born.E.tollwing == nil and born.E.emberhound == 1)
	C, F = open({ { "cairnhorn", "D" }, { "overlord", "DEVIL" } })
	check("with none below it takes the nearest above", C.grind.Beast.born.F.cairnhorn == 1)

	-- devils one after another
	C, F = open(all)
	local function devils(have)
		local out = {}
		for _, entry in F.odds({ forges = 9, beasts = have }, "beast.F", nil, 1, true) do
			out[entry.id] = if entry.devil then entry.units else nil
		end
		return out
	end
	local some, one, everyone = devils({}), devils({ overlord = {}, lilith = {} }), devils({ overlord = {}, lilith = {}, beelzebub = {} })
	check("devils share their chance fairly", math.abs(some.overlord - some.lilith) <= 1 / 64 and math.abs(some.lilith - 100 / 3) < 1 / 32, some.lilith)
	check("never one you have", one.overlord == nil and one.lilith == nil and one.beelzebub == 100)
	check("until you have them all", everyone.overlord ~= nil and everyone.beelzebub ~= nil)

	local Chance = sim:need(Shared .. "Util/Chance")
	for share, words in { [0.0001] = "0.01%, 1 in 10,000", [0.001] = "0.1%, 1 in 1,000", [0.0001 / 8] = "0.00125%, 1 in 80,000", [0.31761] = "31.761%", [0.1] = "10%", [1] = "100%" } do
		check(`{words} in plain words`, Chance(share) == words, Chance(share))
	end
end
do
	local list = Forge.odds({ forges = 3, beasts = {} }, "beast.F", nil, 1)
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
		if math.abs((seen[entry] or 0) - n) > 1 then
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
		kills = -5, forges = "x", lucky = 1e99, ultra = 0 / 0, used = 7, ultraBar = 900, beasts = { puddle = { star = 1 }, stormtrunk = { star = 0, rank = "Q" } }, owned = {},
	}
	local ok, whyNot = pcall(Loot.repair, bad)
	check("a broken save is repaired", ok, whyNot)
	check("only real loot stays", bad.bag.scrap == 3 and bad.bag.nonsense == nil and bad.bag.gem == nil and bad.bag.shard == nil)
	check("numbers are whole and sane", bad.kills == 0 and bad.ultra == 0 and bad.ultraBar <= 100 and bad.autoSell == "off")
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
check("the scene can offer another one", reveal.again ~= nil and table.concat(reveal.again.recipe, " ") == "scrap scrap scrap scrap scrap")
ask(sim, player, "Forge", "beast.F", 10, "none")
sim:run(0.5)
reveal = last(sim, player, "Reveal")
check("ten at once work after that", profile.forges == 11 and #reveal.items == 10 and profile.loot.scrap == 290, profile.forges)
check("doubles become stars", profile.beasts.emberhound.star == MOST, profile.beasts.emberhound.star)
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
check("a better rank lifts your beast", profile.beasts.emberhound.rank == "E" and reveal.items[1].from == "F" and profile.beasts.emberhound.train == 77 and profile.beasts.emberhound.star == MOST, reveal.items[1].id)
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
check("the Ultra Luck is used up", profile.ultra == 0)
check("nothing promises a devil", reveal.before == nil and reveal.pity == nil)
local before = profile.forges
ask(sim, player, "Forge", "beast.F", 1, "ultra")
sim:run(0.5)
check("without Ultra Luck nothing happens", profile.forges == before and profile.loot.scrap == 40)
profile.ultra = 2
roll(0)
ask(sim, player, "Forge", "beast.F", 10, "ultra")
sim:run(0.5)
reveal = last(sim, player, "Reveal")
check("Ultra Luck gives S at the least, one at a time", reveal.items[1].rank == "S" and profile.ultra == 1)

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

-- five different emblems, and the work of the player's own hands
do
	local mix = { "shard", "horn", "shard", "bellTongue", "gem" }
	profile.loot = { shard = 20, horn = 9, bellTongue = 2, gem = 4, scrap = 3 }
	profile.beasts.emberhound.factor = nil
	local count = profile.forges
	roll(rollOf("emberhound", "F") or 0)
	ask(sim, player, "Forge", mix, 1, "none")
	sim:run(0.5)
	reveal = last(sim, player, "Reveal")
	local shown = {}
	for i, row in reveal.loot do
		shown[i] = `{row.id} {row.n}`
	end
	check("five emblems make one beast", profile.forges == count + 1 and same(profile.loot, { shard = 12, horn = 5, bellTongue = 1, scrap = 3 }))
	check("the scene gets them in the order of the sockets", table.concat(shown, ", ") == "shard 4, horn 4, shard 4, bellTongue 1, gem 4", table.concat(shown, ", "))
	check("and what they do", reveal.lean == Mix.toward(mix) and reveal.factor == Mix.factor(mix) and reveal.work.most == Grind.Forge.work)
	check("again needs enough of every emblem", reveal.again == nil)

	local got = reveal.items[1].id
	local own, base = profile.beasts[got], reveal.factor
	own.factor = base
	local share = Loot.beastShare(got, own)
	local function work(who, id, points)
		sim:run(1.1)
		ask(sim, who, "ForgeWork", id, points)
		sim:run(0.2)
	end
	work(ben, reveal.work.id, 100)
	work(player, reveal.work.id + 1, 100)
	work(player, reveal.work.id, 1000)
	work(player, reveal.work.id, 50.5)
	work(player, reveal.work.id, "100")
	check("nobody else's work counts, and no nonsense", own.factor == base, own.factor)
	local rank, star = own.rank, own.star
	work(player, reveal.work.id, 80)
	check("good work makes the beast stronger, as shown", math.abs(own.factor - (base + Mix.worked(80))) < 1e-9 and math.abs(Loot.beastShare(got, own) / share - own.factor / base) < 1e-9, own.factor)
	check("and nothing else", own.rank == rank and own.star == star and profile.forges == count + 1)
	work(player, reveal.work.id, 100)
	check("it counts once", math.abs(own.factor - (base + Mix.worked(80))) < 1e-9)

	profile.loot = { scrap = 40 }
	roll(rollOf("emberhound", "F") or 0)
	ask(sim, player, "Forge", table.create(5, "scrap"), 1)
	sim:run(Grind.Forge.wait + 1)
	reveal = last(sim, player, "Reveal")
	own = profile.beasts[reveal.items[1].id]
	local held = own.factor
	work(player, reveal.work.id, 100)
	check("not after five minutes", own.factor == held, own.factor)

	count = profile.forges
	profile.loot = { scrap = 400, gem = 400 }
	for _, bad in { {}, { "scrap" }, table.create(4, "scrap"), table.create(6, "scrap"), { "scrap", "scrap", "nothing", "scrap", "scrap" }, { "scrap", "scrap", "scrap", "scrap", 5 }, { "scrap", {}, "scrap", "scrap", "scrap" }, { a = "scrap" } } do
		ask(sim, player, "Forge", bad, 1, "none")
		sim:run(1)
	end
	check("a broken mix does nothing", profile.forges == count and same(profile.loot, { scrap = 400, gem = 400 }), profile.forges)
	local save = { bag = {}, loot = {}, ups = {}, owned = {}, beasts = { puddle = { star = 0, factor = 99 }, stormtrunk = { star = 0, factor = 0 / 0 }, amberhorn = { star = 0, factor = 1.2 } } }
	Loot.repair(save)
	check("a save cannot claim more than the forge gives", math.abs(save.beasts.puddle.factor - 1.5) < 1e-9 and save.beasts.stormtrunk.factor == nil and save.beasts.amberhorn.factor == 1.2, save.beasts.puddle.factor)
end

-- the devil: what the server really rolls with, forge by forge
do
	local pick, saw = Mix.pick, {}
	Mix.pick = function(list, at)
		local sum = 0
		for _, entry in list do
			sum += if entry.devil then entry.units else 0
		end
		table.insert(saw, sum)
		return pick(list, at)
	end
	local function forge(times, charm) -- forges and says which chances the server used: "10 x5"
		saw = {}
		profile.loot.scrap = 20 * times
		ask(sim, player, "Forge", "beast.F", times, charm or "none")
		sim:run(1)
		local same = true
		for _, units in saw do
			same = same and units == saw[1]
		end
		return if same then `{saw[1]} x{#saw}` else table.concat(saw, " ")
	end
	local keep = { bought = profile.bought, used = profile.used, ups = profile.ups, kills = profile.kills, rebirths = profile.rebirths, ink = profile.ink, clan = profile.clan }
	profile.bought, profile.used = {}, {}
	roll(0.3)

	-- everything a player can earn or be given, all of it at once
	profile.ups = { ["power.luck"] = 900, ["power.strength"] = 40 }
	profile.kills, profile.rebirths, profile.ink = 1e9, 60, 1e30
	profile.lucky, profile.ultra, profile.ultraBar = 50, 50, 99
	for _, clan in Content.clans do
		profile.clan = clan.id
		sim.People.changed(person)
		check(`{clan.name}: no luck moves the devil`, forge(1) == "10 x1" and forge(1, "lucky") == "10 x1" and forge(1, "ultra") == "10 x1", saw[1])
	end
	check("the luck itself is huge", Forge.luck(profile, person.boosts) > 40, Forge.luck(profile, person.boosts))
	check("ten at once are ten times the same chance", forge(10) == "10 x10", saw[1])
	profile.loot = { gem = 200, frostTear = 50, horn = 50 }
	saw = {}
	ask(sim, player, "Forge", { "gem", "frostTear", "gem", "horn", "gem" }, 3, "lucky")
	sim:run(1)
	check("the best emblems do not move the devil", #saw == 3 and saw[1] == 10 and saw[2] == 10 and saw[3] == 10, saw[1])
	profile.rebirths += 3
	sim.People.changed(person)
	each(hooks.onWin, person, Content.areas[1], { kind = "wild", index = 13 }, {})
	for _, recipe in Content.recipes do
		if recipe.kind == "charm" or recipe.kind == "power" then
			ask(sim, player, "Forge", recipe.id, 1)
			sim:run(0.5)
		end
	end
	for _, code in { "BLANKPAGE", "FIRSTINK", "LANTERNS" } do
		ask(sim, player, "RedeemCode", code)
		sim:run(0.5)
	end
	check("rebirths, wild beasts, ink and gift codes bring no Devil Ink", Forge.charms(profile, "devil", true) == 0 and next(profile.bought) == nil and forge(5) == "10 x5", saw[1])
	profile.devil = 7
	Loot.repair(profile)
	check("a save cannot bring its own", profile.devil == nil)
	check("no luck item from the shop does it either", (function()
		profile.bought = { luckyInk = 9, ultraLuck = 9, ultraLuck5 = 9 }
		return Forge.charms(profile, "devil", true) == 0 and forge(1, "lucky") == "10 x1" and forge(1, "ultra") == "10 x1"
	end)(), saw[1])

	-- Devil Ink from the shop
	local RulesShop, item = sim:need(Shared .. "Rules/Shop"), Content.shopItem.devilInk
	local n = Grind.Beast.devilInk.forges
	profile.bought = {}
	RulesShop.give(profile, item)
	local function seen()
		local out = {}
		each(hooks.extra, person, out)
		return out.devil
	end
	check("one Devil Ink covers ten forges", Forge.charms(profile, "devil", true) == n and n == 10 and seen() == n, seen())
	check("each of them is 1 in 1,000", forge(4) == "100 x4" and seen() == n - 4, saw[1])
	check("with other luck it stays 1 in 1,000", forge(1, "lucky") == "100 x1" and forge(1, "ultra") == "100 x1" and seen() == n - 6, saw[1])
	check("a big order stops where the ink ends", forge(10) == "100 x4" and seen() == 0, #saw)
	check("after that it is 1 in 10,000 again", forge(3) == "10 x3", saw[1])
	RulesShop.give(profile, item)
	RulesShop.give(profile, item)
	check("two of them last twice as long, no more", seen() == 2 * n and forge(1) == "100 x1", saw[1])

	-- where the law forbids paid chances
	local ShopSystem = sim:need(Systems .. "Shop")
	local random, left = ShopSystem.random, Forge.charms(profile, "devil", true)
	ShopSystem.random = function()
		return false
	end
	check("in such a country the normal chance counts and nothing is used up", forge(2) == "10 x2" and seen() == 0 and Forge.charms(profile, "devil", true) == left, saw[1])
	check("and it is not for sale", ShopSystem.sale(person).devilInk == nil)
	ShopSystem.random = random

	-- what the texts promise is what the numbers say
	check("the text says both chances", string.find(item.detail, "0.01%, 1 in 10,000", 1, true) ~= nil and string.find(item.detail, "0.1%, 1 in 1,000", 1, true) ~= nil and string.find(item.detail, "about 1%", 1, true) ~= nil, item.detail)
	for _, other in Content.shop do
		check(`{other.name} promises no devil`, not string.find(other.detail, "devil for sure") and not string.find(other.detail, "5%% to 10%%"))
	end
	check("the other luck items say that the devil stays", string.find(Content.shopItem.luckyInk.detail, "stays 0.01%, 1 in 10,000", 1, true) ~= nil and string.find(Content.shopItem.ultraLuck.detail, "stays 0.01%, 1 in 10,000", 1, true) ~= nil)
	check("everything that touches chances is marked for Roblox", item.random == true and Content.shopItem.luckyInk.random == true and Content.shopItem.ultraLuck.random == true)

	Mix.pick = pick
	for key, value in keep do
		profile[key] = value
	end
	profile.lucky, profile.ultra, profile.ultraBar, profile.ultraFrom = 0, 0, 0, profile.rebirths
	sim.People.changed(person)
end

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
profile.beasts.puddle.star = MOST
ask(sim, player, "Enhance", "puddle")
ask(sim, player, "Enhance", "stillwing")
sim:run(0.5)
check("all stars are the end", profile.beasts.puddle.star == MOST and profile.loot.gear == 88)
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
