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
	if beast.tier then
		check(beast.id .. " only follows after a boss and never comes out of the forge", not born)
	else
		check(beast.id .. " can be forged once it has a look", born == (sim.game:GetService("ReplicatedStorage").Shared.Looks.Beasts:FindFirstChild(beast.id) ~= nil))
	end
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
		if not table.find(list, "frostTear.6") then
			check("a captain always leaves the trophy", false)
		end
	end
	check("a small animal in a wave counts like a heavy knight", Loot.who({ kind = "beast", role = "beast", boss = false }) == "heavy")
	check("a wild one that comes alone leaves a pile", Loot.who({ kind = "beast", role = "beast", boss = true }) == "wild")
	check("a small knight leaves seven pieces in ten", math.abs(n.light / 2000 - Grind.Drop.pieces.light) < 0.06, n.light / 2000)
	check("a captain leaves a pile", n.captain / 2000 >= Grind.Drop.pieces.captain, n.captain / 2000)

	-- somebody far too strong for a level gets less from each enemy, but never anything else than what the map shows
	local D = Grind.Drop
	check("a fair fight leaves everything", Loot.share(1, 1000) == 1 and Loot.share(1000, 1000) == 1 and Loot.share(D.easy * 1000, 1000) == 1)
	check("somebody twice too strong gets half of it", math.abs(Loot.share(2 * D.easy * 1000, 1000) - 0.5) < 1e-9)
	check("and never less than the least", Loot.share(1e30, 1000) == D.least and Loot.share(0, 0) == D.least and D.least > 0)
	local ranks, trophies, all = { {}, {} }, { 0, 0 }, { 0, 0 }
	for i, share in { 1, D.least } do
		for _ = 1, 12000 do
			for _, id in Loot.drops(6, { kind = "boss", captain = true, content = "ladyFrostpane" }, 0, {}, rng, share, true) do
				local item = Content.lootItem[id]
				if item.trophy then
					trophies[i] += 1
				else
					ranks[i][item.rank] = (ranks[i][item.rank] or 0) + 1
					all[i] += 1
				end
			end
		end
	end
	check("the least is what it says, for pieces", math.abs(all[2] / all[1] - D.least) < 0.01, all[2] / all[1])
	check("and for trophies", trophies[1] == 12000 and math.abs(trophies[2] / 12000 - D.least) < 0.02, trophies[2] / 12000)
	local far = 0
	for _, rank in Content.ranks do
		far = math.max(far, math.abs((ranks[1][rank.id] or 0) / all[1] - (ranks[2][rank.id] or 0) / all[2]))
	end
	check("what a piece can be stays the same", far < 0.015, far)
end

-- ───────────────────────── what comes out ─────────────────────────

-- The rank these numbers have to make, worked out here a second time. dial: 1 = 100%
local function wished(Content, dial, charm, level)
	local B, percent = Content.grind.Beast, math.floor(dial * 100 + 0.5)
	if charm == "ultra" then
		return if percent >= B.ultra.from * 100 then "SS" else "S"
	end
	local best
	local asks = if level and level >= 2 then B.advanced else B.asks
	for _, rank in Content.ranks do
		best = if percent >= math.floor(asks[rank.id] * 100 + 0.5) then rank.id else best
	end
	return best
end

local function chances(Content, Mix)
	local B, looked = Content.grind.Beast, 0
	for _, recipe in Content.recipes do
		if recipe.kind == "beast" then
			for case = 0, 5 do
				local charm, level = ({ "none", "lucky", "ultra" })[case % 3 + 1], case // 3 + 1
				for i, luck in { 1, 1.4, 2, 5, 20, 300, 1e6 } do
					local ink = i % 2 == 0 -- every second time with Devil Ink from the shop
					local dial = luck * B.quality[recipe.rank] * (if charm == "lucky" then B.lucky else 1)
					local rank, same = wished(Content, dial, charm, level), nil
					for _, start in { { forges = 0, beasts = {} }, { forges = 9, beasts = {} }, { forges = 900, beasts = { overlord = {} } } } do
						local list = Mix.odds(start, Mix.same(recipe.rank, start, level), if charm == "none" then nil else charm, luck, ink)
						local sum, devil, sure = 0, 0, {}
						for _, entry in list do
							sum += entry.units
							devil += if entry.devil then entry.units else 0
							if not entry.devil then
								table.insert(sure, entry)
							end
							if entry.units < 0 or not Content.beast[entry.id] then
								check(`{recipe.id} {charm} has only real entries`, false, entry.id)
							end
							if entry.book and (not entry.devil or (Content.book[entry.book] :: any).withBeast ~= entry.id) then
								check(`only a devil brings a grimoire, its own ({entry.id})`, false, entry.book)
							end
						end
						looked += 1
						if sum ~= Total then
							check(`{recipe.id} {charm} luck {luck} adds up to 100%`, false, sum)
						end
						-- exactly, not nearly: no luck, no charm and no number of forges may move it by the smallest step
						if start.forges > 0 and devil ~= (if level == 1 then 0 elseif ink then 100 else 10) then
							check(`level 1 has no devils, from level 2 on it is 1 in 10,000, and 1 in 1,000 with Devil Ink ({recipe.id} {charm}, level {level}, luck {luck})`, false, devil)
						end
						if #sure ~= 1 then
							check(`{recipe.id} {charm} luck {luck}: one sure beast, no roll`, false, #sure)
						elseif start.forges == 0 then
							if sure[1].rank ~= "F" or devil ~= 0 then
								check(`the very first beast is one sure beast ({recipe.id} {charm}, luck {luck})`, false, #list)
							end
						else
							if sure[1].rank ~= rank then
								check(`{recipe.id} {charm} luck {luck} makes rank {rank}`, false, sure[1].rank)
							end
							same = same or sure[1].id
							if sure[1].id ~= same then
								check(`{recipe.id} {charm} luck {luck}: the same beast for everybody`, false, sure[1].id)
							end
						end
					end
				end
			end
		end
	end
	check("the same emblems and the same luck make one sure beast", looked == 8 * 6 * 7 * 3, looked)
end
chances(Content, Mix)

-- ───────────────────────── the five emblems ─────────────────────────

-- Every mix there is, 11,628 of them, and what each emblem does.
local function emblems(Content, Mix)
	local ids, F = {}, Content.grind.Forge
	for _, item in Content.loot do
		table.insert(ids, item.id)
	end
	local start = { forges = 9, beasts = {}, cleared = 1 } -- has reached level 2
	local new, strong = { forges = 9, beasts = {} }, { forges = 900, beasts = {}, cleared = 60, rebirths = 12 }
	local function rows(mix, luck, charm)
		local out = {}
		for _, row in Mix.byRank(Mix.odds(start, mix, charm, luck, false)) do
			out[if row.devil then "devil" else row.rank] = row.units
		end
		return out
	end
	local function devilsOf(mix, luck, charm, ink, who)
		local out = {}
		for _, entry in Mix.odds(who or start, mix, charm, luck, ink) do
			if entry.devil then
				table.insert(out, `{entry.id} {entry.units}`)
			end
		end
		return table.concat(out, ", ")
	end
	local scraps = Mix.same("F", nil, 2)
	local usual = { [false] = devilsOf(scraps, 1, nil, false), [true] = devilsOf(scraps, 1, nil, true) }

	-- rank -> the beasts at home there that no mix has made yet
	local B, missing = Content.grind.Beast, {}
	local function home(rank)
		local out, most = {}, 0
		for _, weight in B.born[rank] do
			most = math.max(most, weight)
		end
		for id, weight in B.born[rank] do
			out[id] = if weight == most then true else nil
		end
		return out
	end
	for _, rank in Content.ranks do
		missing[rank.id] = home(rank.id)
	end

	local n, charms, lucks = 0, { "none", "lucky", "ultra" }, { 1, 1.37, 2, 6.5, 80, 1e7 }
	for a = 1, #ids do
		for b = a, #ids do
			for c = b, #ids do
				for d = c, #ids do
					for e = d, #ids do
						n += 1
						local mix = { Loot.at(ids[a], 2), Loot.at(ids[b], 2), Loot.at(ids[c], 2), Loot.at(ids[d], 2), Loot.at(ids[e], 2) }
						local charm, luck, ink = charms[n % 3 + 1], lucks[n % 6 + 1], n % 7 == 0
						local word = if charm == "none" then nil else charm
						local sum, sure = 0, 0
						for _, entry in Mix.odds(start, mix, word, luck, ink) do
							sum += entry.units
							sure += if entry.devil then 0 else 1
							if entry.units < 0 then
								check("no chance is below zero", false, table.concat(mix, " "))
							end
						end
						if sum ~= Total or sure ~= 1 then
							check("the chances of every mix add up to exactly 100%, and one beast is sure", false, `{table.concat(mix, " ")}: {sum}, {sure} beasts`)
						end
						-- the same five in another order, on another level, for somebody else: the same beast
						local one = Mix.sure(start, mix, word, luck)
						local turned = Mix.sure(strong, { Loot.at(ids[e],6), Loot.at(ids[c],6), Loot.at(ids[a],6), Loot.at(ids[d],6), Loot.at(ids[b],6) }, word, luck)
						local base = Mix.sure(start, {ids[a],ids[b],ids[c],ids[d],ids[e]}, word, luck)
						local reverse = Mix.sure(strong, {ids[e],ids[c],ids[a],ids[d],ids[b]}, word, luck)
						if base.id ~= reverse.id or base.rank ~= reverse.rank or base.rank ~= wished(Content,base.luck,word,1) then
							check("level one still has the same results regardless of order",false,table.concat(mix," "))
						end
						local level = if Mix.devils(mix) == 5 then 1 else 2
						local asks = if level == 2 then B.advanced else B.asks
						if one.id ~= turned.id or one.rank ~= turned.rank or one.rank ~= wished(Content, one.luck, word, level) then
							check("the order of the sockets never matters", false, `{table.concat(mix, " ")}: {one.id} {one.rank}, {turned.id} {turned.rank}`)
						end
						if one.luck < one.from - 0.005 or (one.to and one.luck >= one.to) then
							check("the luck lies between this rank and the next", false, `{one.from}, {one.luck}, {one.to}`)
						end
						-- who can ever come with these five, for lucks that players really have and without Robux
						for i, rank in Content.ranks do
							local from, to = asks[rank.id], if Content.ranks[i + 1] then asks[Content.ranks[i + 1].id] else math.huge
							local own = math.max(1, (from + 0.001) / Mix.quality(mix))
							if missing[rank.id] and own * Mix.quality(mix) < to - 0.01 then
								local got = Mix.sure(start, mix, nil, own)
								if got.rank ~= rank.id then
									check(`luck {own} makes rank {rank.id} of {table.concat(mix, " ")}`, false, got.rank)
								end
								missing[rank.id][got.id] = nil
								missing[rank.id] = if next(missing[rank.id]) then missing[rank.id] else nil
							end
						end
						if Mix.devils(mix) < 5 and devilsOf(mix, luck, word, ink) ~= usual[ink] then
							check("no emblem moves a devil, and none of them is called", false, table.concat(mix, " "))
						end
						-- the same five from level 1: no devil for anybody, however strong, lucky or rich
						local low, all = { ids[a], ids[b], ids[c], ids[d], ids[e] }, 0
						local who = if Mix.level(low) and n % 2 == 0 then strong else new
						for _, entry in Mix.odds(who, low, word, luck, n % 5 > 0) do
							all += entry.units
							if entry.devil then
								check("level 1 has no devils", false, table.concat(low, " "))
							end
						end
						if all ~= Total or Mix.devilOpen(who, low) then
							check("and its chances still add up to exactly 100%", false, `{table.concat(low, " ")}: {all}`)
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
	check("every mix was looked at", n == 11628, n)
	local rank, never = next(missing)
	check("some emblems make every beast there is, without Robux", rank == nil, if rank then `nothing makes {next(never)}, rank {rank}. Give it an element that the emblems of about its rank have` else nil)

	-- five Devil Emblems, enough luck and Devil Ink: only all three together make 1 in 10
	local rite, five = Content.grind.Beast.rite, table.create(5, "devilEmblem")
	local four = table.clone(five)
	four[3] = "gem.2"
	for _, charm in charms do
		for _, luck in { 0.01, 1, 1.2, 1.481, 1.482, 2, 7, 1e6 } do
			local word = if charm == "none" then nil else charm
			local enough = Mix.strength(luck, five, word) >= rite.luck
			local free, inked = Mix.odds(start, five, word, luck, false), Mix.odds(start, five, word, luck, true)
			local sum, devil = 0, 0
			for _, entry in inked do
				sum += entry.units
				devil += if entry.devil then entry.units else 0
			end
			local wish = if enough then Total / 10 else Total / 1000
			if sum ~= Total or devil ~= wish then
				check(`five Devil Emblems with Devil Ink, luck {luck} {charm}`, false, `{devil} of {sum}, not {wish}`)
			end
			devil = 0
			for _, entry in free do
				devil += if entry.devil then entry.units else 0
			end
			if devil ~= Total / 10000 then
				check(`five Devil Emblems without Devil Ink change nothing, luck {luck} {charm}`, false, devil)
			end
			if devilsOf(four, luck, word, true) ~= usual[true] then
				check(`four Devil Emblems are not enough, luck {luck} {charm}`, false)
			end
			-- locked in level 1: for somebody who has never left it, and for everybody as soon as one emblem is from there
			for _, ink in { false, true } do
				local low = { "devilEmblem", "devilEmblem", "gem", "devilEmblem", "devilEmblem" }
				if devilsOf(five, luck, word, ink, new) ~= "" or devilsOf(low, luck, word, ink, new) ~= "" or devilsOf(low, luck, word, ink, strong) ~= "" then
					check(`Devil Emblems do not open level 1, luck {luck} {charm}`, false)
				end
			end
		end
	end
	check("the dial shows 1,350% for five of them, times your own luck", math.abs(Mix.strength(1, five) - 13.5) < 1e-9 and Mix.strength(1.482, five) >= rite.luck and Mix.strength(1.481, five) < rite.luck)
	check("no rebirth opens level 1", not Mix.devilOpen({ forges = 9, beasts = {}, cleared = 0, rebirths = 50 }, five) and not Mix.devilOpen(strong, table.create(5, "gem")))
	check("level 2 is open, for whoever has reached it", Mix.devilOpen(start, five) and Mix.devilOpen(new, table.create(5, "scrap.2")) and Mix.devilOpen(strong, { "gem.2", "devilEmblem" }))
	check("and the list follows it", #Mix.byRank(Mix.odds(strong, {}, nil, 5, true, 1)) == 1 and #Mix.byRank(Mix.odds(strong, {}, nil, 5, true, 2)) == 2 and #Mix.byRank(Mix.odds(strong, five, nil, 5, true, 1)) == 2)
	check("with empty sockets the level on the forge counts", not Mix.devilOpen(strong, {}, 1) and Mix.devilOpen(strong, {}, 2) and Mix.devilOpen(strong, {}) and not Mix.devilOpen(new, {}))
	check("one is an emblem by itself", same(Mix.needs(start, five), { devilEmblem = 5 }))
	check("the quick way never takes them", not table.find(Mix.best({ forges = 3, loot = { devilEmblem = 9, scrap = 40 } }), "devilEmblem"))

	-- a better emblem makes more luck, and never a worse rank
	local plain = { "scrap", "shard", "gear", "bone", "feather", "scale", "horn", "gem" }
	for _, rest in { "scrap", "gear", "scale", "gem" } do
		for socket = 1, 5 do
			local before, luck = 0, 0
			for _, id in plain do
				local mix = { rest, rest, rest, rest, rest }
				mix[socket] = id
				local got = Mix.sure(start, mix, nil, 1.3)
				if got.luck <= luck or Content.rank[got.rank].order < before then
					check("a better emblem makes more luck and never a worse rank", false, `{id} among {rest}`)
				end
				before, luck = Content.rank[got.rank].order, got.luck
			end
		end
	end
	check("the best emblems make a clear difference", Mix.sure(start, Mix.same("F"), nil, 1).rank == "F" and Mix.sure(start, Mix.same("SS"), nil, 1).rank == "A")
	for _, rank in Content.ranks do
		local got = Mix.sure(start, Mix.same(rank.id), nil, 1)
		check(`five emblems of rank {rank.id} make a beast of about that rank, without any luck of your own`, Content.rank[got.rank].order <= rank.order and Content.rank[got.rank].order >= rank.order - 2, got.rank)
	end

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
	-- five emblems of one element: within the rank, the beast of that element comes
	local called = 0
	for _, item in Content.loot do
		local five = table.create(5, item.id)
		local toward, loud = Mix.toward(five, start)
		for _, rank in Content.ranks do
			local mine
			for id in home(rank.id) do
				mine = mine or Content.beast[id].element == item.element
			end
			if mine then
				called += 1
				local got = Mix.sure(start, five, nil, (B.asks[rank.id] + 0.001) / Mix.quality(five))
				check(`{item.name} calls the {item.element} beast of rank {rank.id}`, got.rank == rank.id and Content.beast[got.id].element == item.element, got.id)
				check(`and the dial leans to {item.element}`, toward == item.element and loud == 1, toward)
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
	check("each emblem is paid", same(Mix.needs({ forges = 1 }, { "scrap", "gem", "scrap", "bellTongue", "gem" }), { scrap = 8, gem = 8, bellTongue = 1 }))
	check("the quick way takes the best and leaves the trophies", table.concat(Mix.best({ forges = 1, loot = { gem = 7, bone = 9, scrap = 50, frostTear = 3 } }), " ") == "gem bone bone scrap scrap")
	check("and says when there is too little", not Mix.ready({ forges = 1, loot = { gem = 7, bone = 9 } }))
end
emblems(Content, Mix)

-- The very first beast: four plain emblems that everybody has, no roll, and the beast of the grimoire's element.
do
	local First = Grind.First
	local came = {}
	for _, book in Content.books do
		local new = { forges = 0, beasts = {}, book = book.id, loot = Loot.starter(), luck = 50, devil = 10 }
		local mix = Mix.best(new)
		local list = Mix.odds(new, mix, nil, 1e6, true)
		local beast = Content.beast[list[1].id]
		if book.starter then
			came[book.element] = beast.id
			check(`{book.name}: the four emblems are enough`, #mix == 4 and Mix.sockets(new) == 4 and Mix.ready(new) and Mix.can(new, mix) == true and Mix.most(new, mix) == 1)
			check(`{book.name}: they are all used up`, same(Mix.needs(new, mix), Loot.starter()))
			check(`{book.name}: the fire takes the colour of the grimoire`, Mix.toward(mix, new) == book.element and select(2, Mix.toward(mix, new)) == 1 and select(2, Mix.toward({ "scrap" }, new)) == 0.25)
		end
		check(`{book.name}: one sure beast and never a devil`, #list == 1 and list[1].units == Total and list[1].rank == First.rank and not list[1].devil and not Grind.Beast.devils[beast.id], beast.id)
	end
	check("the beast belongs to the grimoire", same(came, First.beast) and Content.beast[came.fire].element == "fire" and Content.beast[came.water].element == "water" and Content.beast[came.earth].element == "earth")
	local each = Loot.starter()
	each.scrap = 99
	check("everybody gets emblems of their own", Loot.starter().scrap == 4)
	for id in Loot.starter() do
		check("they are the most common loot there is", Content.lootItem[id].rank == "F")
	end
	local new = { forges = 0, beasts = {}, book = "matchbook", loot = { scrap = 9, gem = 9 }, lucky = 5, ultra = 5, used = {}, bought = {} }
	check("the fifth socket is shut", Mix.can(new, table.create(5, "scrap")) == false and Mix.can(new, table.create(3, "scrap")) == false and Mix.can(new, table.create(4, "gem")) == true)
	check("no ink is wasted on it", Mix.can(new, table.create(4, "scrap"), 1, "lucky") == false and Mix.can(new, table.create(4, "scrap"), 1, "ultra") == false)
	check("the four cannot be sold", Forge.spare(new, "scrap") == 5 and Forge.spare(new, "gem") == 9 and Forge.spare({ forges = 0, loot = Loot.starter() }, "scrap") == 0 and Forge.spare({ forges = 1, loot = { scrap = 4 } }, "scrap") == 4)
	new.forges = 1
	check("from the second one on there are five", Mix.sockets(new) == 5 and #Mix.odds(new, table.create(5, "scrap.2"), nil, 1) > 1 and Mix.can(new, table.create(4, "scrap")) == false)
end

-- What the skill stall sells for ink: more luck and more drops, and neither ever touches a devil.
do
	local function devils(ups, ink, id)
		local p = { ups = ups, kills = 0, forges = 3, beasts = {}, owned = {} }
		local b = { ink = 0, luck = 0, torn = 0, might = 1, life = 1, timesInk = 1, timesGain = 1 }
		Loot.boost(p, b)
		local sum = 0
		for _, entry in Mix.odds(p, table.create(5, id or "scrap.2"), nil, 1 + b.luck, ink) do
			sum += if entry.devil then entry.units else 0
		end
		return sum, b
	end
	for _, level in { 0, 1, 7, 40, 500, 100000 } do
		local ups = { ["power.luck"] = level, ["power.drops"] = level, ["power.bag"] = level, ["power.strength"] = math.min(level, 900) }
		local free, b = devils(ups, false)
		check(`skills at level {level}: a devil stays 1 in 10,000, and 1 in 1,000 with Devil Ink`, free == 10 and devils(ups, true) == 100, free)
		check(`skills at level {level}: level 1 stays without devils`, devils(ups, false, "scrap") == 0 and devils(ups, true, "gem") == 0)
		check(`skills at level {level}: the luck and the drops really grow`, math.abs(b.luck - level * Grind.Luck.step) < 1e-6 and math.abs(b.loot - level * Grind.Drop.step) < 1e-6, b.loot)
	end
	local b = { ink = 0, luck = 0, torn = 0, might = 1, life = 1, timesInk = 1, timesGain = 1 }
	Loot.boost({ ups = { ["power.drops"] = 4 }, kills = 0, owned = { doubleLoot = true } }, b)
	check("the pass doubles what the skill gives as well", math.abs(1 + b.loot - 2 * (1 + 4 * Grind.Drop.step)) < 1e-9, b.loot)
	local at = 4711
	local function pieces(loot)
		local n = 0
		for _ = 1, 4000 do
			n += #Loot.drops(1, { kind = "knight", content = "ringer", role = "light", boss = false, captain = false }, 0, { loot = loot }, function()
				at = (at * 16807) % 2147483647
				return at / 2147483647
			end)
		end
		return n
	end
	check("half as much again is half as much again", math.abs(pieces(0.5) / pieces(0) - 1.5) < 0.06, pieces(0.5) / pieces(0))
end

-- What turns up while somebody trains: exact chances, and better ones at the stations for Robux.
do
	local order = { "free", "robux10", "robux20", "robux30", "premium" }
	for _, level in { 1, 4, 12, 41, 5001 } do
		local before
		for _, station in order do
			local sum, worth, last = 0, 0, 0
			for _, row in Loot.foundOdds(level, station) do
				local rank = Content.rank[row.rank].order
				sum += row.units
				worth += row.units * rank
				if row.units < 1 or row.units % 1 ~= 0 or rank <= last then
					check(`{station} on level {level}: only whole chances, in order`, false, row.units)
				end
				last = rank
			end
			check(`{station} on level {level}: the chances are exactly 100%`, sum == Total, sum)
			check(`{station} on level {level}: no worse than the one before`, not before or worth >= before, worth)
			before = worth
		end
	end
	-- the list that is shown is the list that is rolled
	local seen, n = {}, 0
	for i = 0, Total - 1, 7 do
		local id = Loot.found(3, "premium", function()
			return (i + 0.5) / Total
		end)
		local item = Content.lootItem[id]
		seen[item.rank] = (seen[item.rank] or 0) + 1
		n += 1
		if item.trophy or item.level ~= 3 then
			check("a find is a plain emblem of the station's level", false, id)
		end
	end
	local function words(level, station)
		local out = {}
		for _, row in Loot.foundOdds(level, station) do
			table.insert(out, `{row.rank} {row.units / 1000}%`)
		end
		return table.concat(out, ", ")
	end
	for _, row in Loot.foundOdds(3, "premium") do
		check(`premium, rank {row.rank}: rolled as shown`, math.abs((seen[row.rank] or 0) / n - row.units / Total) < 0.0002, seen[row.rank])
	end
	print(`     finds on level 1: free {words(1, "free")}; premium {words(1, "premium")}`)
end

-- Where the gold line leads in the lobby: each stall once, as soon as there is something to do there.
do
	local p = { forges = 0, loot = Loot.starter(), ups = {}, stats = {}, ink = 0, beasts = {}, beast = "", books = {} }
	check("before the first beast no stall gets in the way", Forge.stall(p) == nil)
	p.forges, p.loot, p.beasts, p.beast = 1, {}, { emberhound = { star = 0, rank = "F" } }, "emberhound"
	check("with nothing in the chest there is nothing to do", Forge.stall(p) == nil)
	p.loot = { scrap = 5 }
	check("the first loot leads to the merchant", Forge.stall(p) == "seller", Forge.stall(p))
	p.loot, p.stats, p.ink = {}, { sold = 5 }, 60
	check("the first ink leads to the skills", Forge.stall(p) == "power", Forge.stall(p))
	p.ups, p.loot = { ["power.luck"] = 1 }, { scrap = 12 }
	check("enough for a star leads to the enhancer", Forge.stall(p) == "enhance", Forge.stall(p))
	p.beasts.emberhound.star = 1
	check("and then the line leaves you alone", Forge.stall(p) == nil, Forge.stall(p))
end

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
		{ "overlord", "DEVIL", "fire" }, { "lilith", "DEVIL", "glass" }, { "naberius", "DEVIL", "ink" },
	}
	local C, F, M = open(all)
	chances(C, M)
	emblems(C, M)
	local born = C.grind.Beast.born
	local forged = 0
	for _, beast in C.beasts do
		forged += if beast.tier then 0 else 1 -- the others follow after a boss, see tests/tiers
	end
	check("players own the new beasts and the devils", forged == #all and C.beasts[1].id == "emberhound", forged)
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
	check("three devils", L.overlord and L.lilith and L.naberius and not L.duskwyrm)

	C, F, M = open({ { "emberhound", "F" }, { "notYet", "E", "sound", "no look" }, { "gatewarden", "S" }, { "overlord", "DEVIL" } })
	chances(C, M)
	born = C.grind.Beast.born
	check("a rank without a beast takes the nearest below", born.C.emberhound == 1 and born.C.gatewarden == nil and born.A.emberhound == 1)
	check("one without a look stays out", born.E.notYet == nil and born.E.emberhound == 1)
	C, F, M = open({ { "cairnhorn", "D" }, { "overlord", "DEVIL" } })
	check("with none below it takes the nearest above", C.grind.Beast.born.F.cairnhorn == 1)

	-- devils one after another
	C, F, M = open(all)
	local function devils(have)
		local out = {}
		for _, entry in M.odds({ forges = 9, beasts = have }, table.create(5, "scrap.2"), nil, 1, true) do
			out[entry.id] = if entry.devil then entry.units else nil
		end
		return out
	end
	local some, one, everyone = devils({}), devils({ overlord = {}, lilith = {} }), devils({ overlord = {}, lilith = {}, naberius = {} })
	check("devils share their chance fairly", math.abs(some.overlord - some.lilith) <= 1 / 64 and math.abs(some.lilith - 100 / 3) < 1 / 32, some.lilith)
	check("never one you have", one.overlord == nil and one.lilith == nil and one.naberius == 100)
	check("until you have them all", everyone.overlord ~= nil and everyone.naberius ~= nil)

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
	check("level 1 shows one sure rank and no devil", #short == 1 and short[1].units == Total and not short[1].devil, #short)
	short = Mix.byRank(Mix.odds({ forges = 3, beasts = {} }, Mix.same("F", nil, 2), nil, 1))
	check("from level 2 on there is a second row, the devils", #short == 2 and short[2].devil == true and short[2].units == 10, #short)
end

-- ───────────────────────── endless levels ─────────────────────────
do
	local profile = { ups = {}, loot = {}, ink = 0, forges = 1, beasts = {}, cleared = 0, rebirths = 0 }
	for _, recipe in Content.recipes do
		if recipe.kind == "power" then
			local before = 0
			for level = 0, 60 do
				profile.ups[recipe.id] = level
				local ink = Forge.ink(profile, recipe.id)
				if ink <= before or next(Forge.needs(profile, recipe.id)) then
					check(`{recipe.id}: each level costs more ink and nothing else`, false, level)
				end
				before = ink
			end
		end
	end
	profile.ups = {}
	local first = Forge.ink(profile, "power.strength")
	check("the first Strength costs a wave or two", first >= 7 and first <= 21, first)
	check("a skill needs the ink", not Forge.can(profile, "power.strength"))
	profile.ink = first
	check("and nothing else", Forge.can(profile, "power.strength"))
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
	check("beasts want exactly their own", not Forge.can({ ups = {}, loot = { scrap = 19, gem = 500 }, ink = 0, forges = 1, beasts = {} }, "beast.F"))
end

-- ───────────────────────── every emblem belongs to its level ─────────────────────────
do
	local item = Content.lootItem
	local seven = item["gem.7"]
	check("a gem from level 7 is a gem", seven and seven.level == 7 and seven.plain == "gem" and seven.id == "gem.7" and seven.rank == "SS" and seven.name == item.gem.name and seven.element == item.gem.element)
	check("one from level 1 keeps its old name, so old saves are level 1", item.gem.level == 1 and item.gem.plain == "gem" and Loot.at("gem.7", 1) == "gem" and Loot.at("gem", 7) == "gem.7" and Loot.at("gem.3", 7) == "gem.7")
	for _, id in { "gem.1", "gem.0", "gem.07", "gem.-2", "gem.1.5", "gem.", ".7", "gem.99999999", "nonsense.3", "gem.7 ", "devilEmblem.4", "", "beast.F" } do
		check(`"{id}" is no loot`, item[id] == nil)
	end
	check("nothing is no loot either", item[nil] == nil and item[7] == nil)
	check("the Devil Emblem belongs to every level", Loot.at("devilEmblem", 9) == "devilEmblem")

	local chest = { scrap = 9, ["scrap.2"] = 30, ["gem.2"] = 4, ["horn.12"] = 3, bellTongue = 2, devilEmblem = 1 }
	check("the levels in a chest", table.concat(Loot.levels(chest), " ") == "1 2 12")
	check("what belongs to one level", same(Loot.only(chest, 2), { ["scrap.2"] = 30, ["gem.2"] = 4, devilEmblem = 1 }) and same(Loot.only(chest, 5), { devilEmblem = 1 }))
	local rows = {}
	for _, row in Loot.rows({ gem = 1, ["gem.3"] = 1, ["scrap.9"] = 1, bellTongue = 1, devilEmblem = 1 }) do
		table.insert(rows, row.id)
	end
	check("the best first, and the higher level first", table.concat(rows, " ") == "devilEmblem bellTongue gem.3 gem scrap.9", table.concat(rows, " "))

	-- drops, trophies and finds come from the level they are made on
	local at = 77
	local function rng()
		at = at * 16807 % 2147483647
		return (at - 1) / 2147483646
	end
	for _, level in { 1, 2, 9, 143 } do
		local devils = 0
		for _ = 1, 3000 do
			for _, id in Loot.drops(level, { kind = "boss", captain = true, boss = true, content = "crackbell" }, 1, { luck = 99, loot = 3, torn = 5 }, rng) do
				if item[id].devil then
					devils += 1
				elseif item[id].level ~= level then
					check(`an enemy on level {level} leaves emblems of that level`, false, id)
				end
			end
		end
		if level == 1 then
			check("level 1: the last boss never leaves a Devil Emblem", devils == 0, devils)
		else
			check(`level {level}: the last boss leaves a Devil Emblem in {Grind.Drop.devil}% of fights, however lucky you are`, math.abs(devils / 3000 - Grind.Drop.devil / 100) < 0.009, devils / 3000)
		end
	end
	local none = 0
	for _ = 1, 20000 do
		for _, id in Loot.drops(9, { kind = "boss", captain = false, boss = true, content = "crackbell" }, 1, { luck = 99, loot = 3 }, rng) do
			none += if item[id].devil then 1 else 0
		end
	end
	check("nobody else leaves one", none == 0, none)
	-- a strong player runs through the levels in seconds. The emblems stay rare for them too: one, and then a long rest
	local rested, now = true, 5e6
	for _, id in Loot.drops(9, { kind = "boss", captain = true, boss = true, content = "crackbell" }, 1, {}, function()
		return 0
	end, nil, true) do
		rested = rested and not item[id].devil
	end
	check("during the rest nobody leaves one", rested)
	local weak = true
	for _, id in Loot.drops(9, { kind = "boss", captain = true, boss = true, content = "crackbell" }, 1, {}, function()
		return 0
	end, 0.99) do
		weak = weak and not item[id].devil
	end
	check("a boss that is no match leaves none", weak)
	check("the rest begins with an emblem and ends by itself", Loot.devilRests({ devilAt = now }, now + 5) and not Loot.devilRests({ devilAt = now }, now + Grind.Drop.devilRest) and not Loot.devilRests({ devilAt = 0 }, now) and not Loot.devilRests({}, now))

	-- the forge
	local p = { forges = 5, beasts = {}, loot = chest, ups = {}, cleared = 20, rebirths = 9 }
	local mixed = { "scrap", "scrap.2", "scrap.2", "scrap.2", "scrap.2" }
	p.loot = { scrap = 99, ["scrap.2"] = 99, ["gem.12"] = 3, devilEmblem = 5 }
	local ok, why = Mix.can(p, mixed)
	check("two levels do not work together", not ok and why == "All emblems must be from one level", why)
	check("emblems of one level do", Mix.can(p, table.create(5, "scrap.2")) == true and Mix.level(table.create(5, "scrap.2")) == 2 and Mix.level(table.create(5, "scrap")) == 1)
	check("a Devil Emblem goes with every level", Mix.can(p, { "scrap.2", "devilEmblem", "scrap.2", "devilEmblem", "scrap.2" }) == true and Mix.level({ "scrap.2", "devilEmblem" }) == 2 and Mix.level(table.create(5, "devilEmblem")) == nil and Mix.can(p, table.create(5, "devilEmblem")) == true)
	check("the quick way stays on one level", table.concat(Mix.best(p, 1), " ") == string.rep("scrap ", 4) .. "scrap" and Mix.level(Mix.best(p)) == 2 and #Mix.best(p, 12) == 0)
	check("too little on every level is too little", not Mix.ready({ forges = 5, loot = { scrap = 12, ["scrap.2"] = 12, ["scrap.3"] = 19 } }) and Mix.ready({ forges = 5, loot = { scrap = 12, ["scrap.3"] = 20 } }))
	local function words(mix)
		local out = {}
		for _, entry in Mix.odds(p, mix, nil, 1.7, true) do
			table.insert(out, `{entry.id} {entry.rank} {entry.units}`)
		end
		return table.concat(out, ", ")
	end
	-- The level two roster can be forged with earned luck alone. Compare the dial to a real roll on the odds list.
	local player = {forges = 1, beasts = {}, loot = {}, cleared = 1, luck = 1.3, ups = {}, rebirths = 0}
	for input, expected in {E = "C", D = "B", C = "A", A = "S"} do
		local five = Mix.same(input,player,2)
		player.loot = Mix.needs(player,five)
		local sure = Mix.sure(player,five)
		local list = Mix.odds(player,five)
		local rolled = Mix.pick(list,0.5)
		local total = 0
		for _, row in list do total += row.units end
		check(`five level 2 {input} emblems reach {expected} with 130% player luck`,
			Mix.can(player,five) == true and sure.rank == expected and rolled.rank == sure.rank and rolled.id == sure.id and total == 100000, sure.rank)
	end
	local high = Mix.same("A",player,2)
	player.loot = Mix.needs(player,high)
	player.loot["scrap.3"] = 40
	check("quick fill selects the stronger complete level",Mix.level(Mix.best(player)) == 2)
	check("an empty shelf previews the right thresholds", Mix.asks({},nil,2).S == Mix.asks(high).S and Mix.asks(high).SS == Grind.Beast.asks.SS)
	check("trophies alone and level one never borrow the second shelf", Mix.asks(table.create(5,"devilEmblem"),nil,2).S == Grind.Beast.asks.S and Mix.asks(Mix.same("A"),nil,2).S == Grind.Beast.asks.S)
	check("levels two through six use the same rank thresholds", words({ "gem.2", "gem.2", "horn.2", "scrap.2", "scrap.2" }) == words({ "gem.6", "gem.6", "horn.6", "scrap.6", "scrap.6" }))
	check("the original S threshold returns after the first six lands", Mix.asks(Mix.same("A",player,7)).S == Grind.Beast.asks.S and Mix.sure(player,Mix.same("A",player,7)).rank == "A")

	-- the beast
	local plain = Loot.beastShare("emberhound", { rank = "C", star = 0, factor = 1.2 })
	check("a beast from level 1 is as strong as before", plain == Loot.beastShare("emberhound", { rank = "C", star = 0, factor = 1.2, level = 1 }))
	check("one from level 11 is half as strong again", math.abs(Loot.beastShare("emberhound", { rank = "C", star = 0, factor = 1.2, level = 11 }) / plain - (1 + 10 * Grind.Forge.level)) < 1e-9)
	p.beasts.emberhound = { rank = "D", star = 1, level = 3 }
	p.loot = { gear = 500, ["gear.3"] = 20 }
	local cost, there, needs = Forge.starCost(p, "emberhound")
	check("its stars want emblems of its own level", cost == nil and there["gear.3"] == 20 and needs["gear.3"] == 24 and needs.gear == nil)
	p.loot["horn.3"] = 9
	cost = Forge.starCost(p, "emberhound")
	check("better ones of that level help out", same(cost, { ["gear.3"] = 20, ["horn.3"] = 4 }))
	p.beasts.emberhound.star = MOST
	cost, there, needs = Forge.starCost(p, "emberhound")
	check("with every star there is nothing left to pay", cost == nil and needs == nil)

	-- grimoires take what is there, the oldest level first
	cost, there = Loot.cover({ scrap = 4, ["scrap.2"] = 8, ["scrap.10"] = 90, ["gem.2"] = 1 }, { scrap = 15 })
	check("a grimoire takes emblems of every level, the lowest first", same(cost, { scrap = 4, ["scrap.2"] = 8, ["scrap.10"] = 3 }) and there.scrap == 102, there.scrap)

	-- selling
	local flat = { timesInk = 1, ink = 0 }
	local poor, rich = { cleared = 0, rebirths = 1 }, { cleared = 11, rebirths = 1 }
	check("old emblems keep their old price", Forge.price(poor, "gem", flat) == Forge.price(rich, "gem", flat))
	check("later ones are worth more", Forge.price(rich, "gem.12", flat) > 2 * Forge.price(rich, "gem.6", flat) and Forge.price(rich, "gem.6", flat) > Forge.price(rich, "gem", flat))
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
	check("and belong to level 1", bad.beasts.puddle.level == 1 and bad.beasts.stormtrunk.level == 1)
	local odd = { bag = { ["gem.4"] = 2, ["gem.04"] = 2 }, loot = { ["scrap.3"] = 6, scrap = 1, ["scrap.x"] = 9 }, ups = {}, beasts = { puddle = { star = 0, rank = "F", level = 1e99 } } }
	Loot.repair(odd)
	check("emblems keep their level in a save", same(odd.bag, { ["gem.4"] = 2 }) and same(odd.loot, { ["scrap.3"] = 6, scrap = 1 }) and odd.beasts.puddle.level == 1e7)
end

-- ───────────────────────── the server: bag ─────────────────────────
local player, person = start(sim, "Anna", 101)
local profile = person.profile
local run = { level = 1, tier = 1, area = Content.areas[1], index = 1, kind = "wave", recommended = 1000, bonus = 0, auto = false }
check("a new save has an empty bag", next(profile.bag) == nil and profile.kills == 0)
profile.loot = {}
profile.follows, profile.followAt = 1, math.floor(sim.env.workspace:GetServerTimeNow()) -- no beast follows here, see tests/tiers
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
	-- the server counts how strong you are for this round
	local kept, easy = profile.kills, table.clone(run)
	easy.recommended = person.stats.power / 1000
	local function pieces(where)
		local n = 0
		for _ = 1, 400 do
			local before = #hooks
			each(hooks.onKill, person, captain, where)
			n += if #hooks > before then #said("drop").list else 0
		end
		return n
	end
	local much, little = pieces(run), pieces(easy)
	check("somebody far too strong for a level gets the least", math.abs(little / much - Grind.Drop.least) < 0.03, little / much)
	each(hooks.onOver, person, "fell", run)
	profile.kills = kept
end
do
	-- a Devil Emblem in the hand of the server: the first boss leaves one, the next leaves none, an hour later one again
	local Pay = sim:need("ServerScriptService/Server/Systems/Pay")
	local kept, dice = profile.kills, Pay.rng
	Pay.rng = function()
		return 0
	end
	local deep = table.clone(run)
	deep.level = 5
	local function devils()
		each(hooks.onKill, person, captain, deep)
		local n = 0
		for _, one in said("drop").list do
			n += if one.item == "devilEmblem" then 1 else 0
		end
		return n
	end
	check("a last boss can leave a Devil Emblem", devils() == 1 and profile.devilAt > 0)
	check("the one right after it can not", devils() == 0)
	profile.devilAt -= Grind.Drop.devilRest
	check("an hour later one can again", devils() == 1)
	Pay.rng, profile.kills, profile.devilAt = dice, kept, 0
	each(hooks.onStep, person, run, clock + 1e4, 0, 0)
end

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
each(hooks.onKill, person, { kind = "beast", content = "stormtrunk", role = "beast", boss = true, x = 0, z = 0 }, { level = 30, tier = 5, area = run.area, index = 1, recommended = 1e9, bonus = 1, auto = false })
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
profile.loot = { scrap = 3 }
ask(sim, player, "Forge", table.create(3, "scrap"), 1)
ask(sim, player, "Forge", table.create(4, "scrap"), 1)
sim:run(0.5)
check("three emblems are not enough", profile.forges == 0 and next(profile.beasts) == nil and profile.loot.scrap == 3)
profile.loot = Loot.starter()
ask(sim, player, "SellAll")
ask(sim, player, "SellLoot", "scrap", 4)
sim:run(0.5)
check("nobody can sell the four and be stuck", profile.loot.scrap == 4)
profile.lucky, profile.bought.devilInk = 1, 1
ask(sim, player, "Forge", table.create(4, "scrap"), 1, "lucky")
sim:run(0.5)
check("no ink goes into the first one", profile.forges == 0 and profile.lucky == 1 and profile.loot.scrap == 4)
roll(0.9999999) -- the roll that brings a devil on every other forge
ask(sim, player, "Forge", table.create(4, "scrap"), 1, "none")
sim:run(0.5)
local reveal = last(sim, player, "Reveal")
check("the first beast is the one of the grimoire", profile.forges == 1 and #reveal.items == 1 and reveal.items[1].id == Mix.first(profile) and reveal.items[1].rank == "F" and not reveal.items[1].devil, reveal and reveal.items[1].id)
check("the scene knows that it is the first", reveal.first == true and reveal.sure == "F" and reveal.lean == Content.book[profile.book].element and #reveal.loot == 4 and reveal.loot[4].n == 1)
check("it walks beside you at once", profile.beast == reveal.items[1].id and reveal.items[1].isNew)
check("it cost the four emblems and no Devil Ink", next(profile.loot) == nil and Forge.charms(profile, "devil", true) == Grind.Beast.devilInk.forges)
profile.lucky, profile.bought.devilInk = 0, nil
profile.forgeFree = -1 -- the forge never cools down in here, see tests/heat
profile.loot = { scrap = 490 }
roll(0)
ask(sim, player, "Forge", "beast.F", 1)
sim:run(0.5)
reveal = last(sim, player, "Reveal")
check("from now on it takes five emblems of four pieces", profile.forges == 2 and profile.loot.scrap == 470 and reveal.first == nil and #reveal.loot == 5)
check("the scene can offer another one", reveal.again ~= nil and table.concat(reveal.again.recipe, " ") == "scrap scrap scrap scrap scrap")
ask(sim, player, "Forge", "beast.F", 10, "none")
sim:run(0.5)
reveal = last(sim, player, "Reveal")
check("ten at once work after that", profile.forges == 12 and #reveal.items == 10 and profile.loot.scrap == 270, profile.forges)
check("doubles become stars", profile.beasts.emberhound.star == MOST, profile.beasts.emberhound.star)
local bar = profile.ultraBar
check("the forge is only this hot by an item: the first beast and one row fill the Ultra Luck bar, the other eight do not", bar == (Grind.First.emblems / Grind.Forge.sockets + Grind.Heat.row) * Grind.Beast.bar.F, bar)
profile.barAt = 0 -- the rest of that row is over
ask(sim, player, "Forge", "beast.F", 1, "none")
sim:run(0.5)
check("and a double with every star fills it more", profile.ultraBar == bar + Grind.Beast.bar.F + Grind.Beast.barExtra and last(sim, player, "Reveal").items[1].ultra == Grind.Beast.barExtra, profile.ultraBar)
-- a better rank lifts a beast you have and keeps what it learned
profile.beasts.tollwing = { star = MOST, rank = "F", aspect = "bright", train = 77 }
profile.loot.shard = 20
ask(sim, player, "Forge", "beast.E", 1)
sim:run(0.5)
reveal = last(sim, player, "Reveal")
local tollwing = profile.beasts.tollwing
check("a better rank lifts your beast", tollwing.rank == "E" and reveal.items[1].id == "tollwing" and reveal.items[1].from == "F" and tollwing.train == 77 and tollwing.star == MOST, reveal.items[1].id)
profile.beasts.emberhound.rank = "E"
ask(sim, player, "Forge", "beast.F", 1)
sim:run(0.5)
check("a worse rank never lowers it", last(sim, player, "Reveal").items[1].id == "emberhound" and profile.beasts.emberhound.rank == "E")

-- Ultra Luck, with somebody else in the lobby
local ben = start(sim, "Ben", 102)
profile.ultra, profile.loot = 1, { scrap = 60, ["scrap.2"] = 20 }
roll(0.9999999)
ask(sim, player, "Forge", table.create(5, "scrap.2"), 1, "ultra")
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
check("the others hear about a devil beast", text ~= nil and string.find(text, "Anna") ~= nil, text)
check("and see the fire", last(sim, ben, "Run") ~= nil and last(sim, ben, "Run")[1].name == "forged")
local function names(value): boolean -- does a message say which devil it was, anywhere in it?
	if type(value) == "table" then
		for key, inner in value do
			if names(key) or names(inner) then
				return true
			end
		end
		return false
	end
	local word = string.lower(tostring(value))
	return string.find(word, "overlord") ~= nil or string.find(word, "cinderbound") ~= nil
end
local told = 0
for _, one in sim.out do -- everything the server ever sent to the other player
	if one.player == ben and names(one.args) then
		told += 1
	end
end
check("but nobody else is ever told which devil it was", told == 0, told)
check("the Ultra Luck is used up", profile.ultra == 0)
check("nothing promises a devil", reveal.before == nil and reveal.pity == nil)
local before = profile.forges
ask(sim, player, "Forge", "beast.F", 1, "ultra")
sim:run(0.5)
check("without Ultra Luck nothing happens", profile.forges == before and profile.loot.scrap == 60)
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
	roll(0)
	ask(sim, player, "Forge", mix, 1, "none")
	sim:run(0.5)
	reveal = last(sim, player, "Reveal")
	local shown = {}
	for i, row in reveal.loot do
		shown[i] = `{row.id} {row.n}`
	end
	check("five emblems make one beast", profile.forges == count + 1 and same(profile.loot, { shard = 12, horn = 5, bellTongue = 1, scrap = 3 }))
	check("the scene gets them in the order of the sockets", table.concat(shown, ", ") == "shard 4, horn 4, shard 4, bellTongue 1, gem 4", table.concat(shown, ", "))
	check("and what they do", reveal.lean == Mix.toward(mix, profile) and reveal.factor == Mix.factor(mix) and reveal.work.most == Grind.Forge.work)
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
	roll(0)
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
	local function forge(times, charm, id) -- forges and says which chances the server used: "10 x5"
		saw = {}
		id = id or "scrap.2"
		profile.loot[id] = if id == "devilEmblem" then 5 * times else 20 * times
		ask(sim, player, "Forge", table.create(5, id), times, charm or "none")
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
	profile.loot = { ["gem.2"] = 200, ["frostTear.2"] = 50, ["horn.2"] = 50 }
	saw = {}
	ask(sim, player, "Forge", { "gem.2", "frostTear.2", "gem.2", "horn.2", "gem.2" }, 3, "lucky")
	sim:run(1)
	check("the best emblems do not move the devil", #saw == 3 and saw[1] == 10 and saw[2] == 10 and saw[3] == 10, saw[1])
	profile.rebirths += 3
	sim.People.changed(person)
	each(hooks.onWin, person, Content.areas[1], { kind = "wild", index = 13, recommended = 1000 }, {})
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

	-- devils are locked in level 1: with all of it at once, and nothing that was paid for is used up
	local ShopSystem = sim:need(Systems .. "Shop")
	local cleared, ink = profile.cleared, seen()
	for _, cleared in { 0, 1, 40 } do
		profile.cleared = cleared
		local zero = forge(3, nil, "gem") == "0 x3" and forge(1, "lucky", "gem") == "0 x1" and forge(1, "ultra", "scrap") == "0 x1" and forge(10, nil, "scrap") == "0 x10"
		check(`{cleared} levels cleared: with emblems from level 1 no devil can come, and no Devil Ink is used up`, zero and seen() == ink and ink > 0, `{saw[1]}, {seen()} of {ink}`)
	end
	profile.cleared = 0
	check("five Devil Emblems do not open it either", forge(1, "lucky", "devilEmblem") == "0 x1" and seen() == ink, saw[1])
	local sells = ShopSystem.sells -- in the real game the number from Creator Hub decides, here everything may be sold
	ShopSystem.sells = function()
		return true
	end
	local bought = profile.bought.devilInk
	check("nobody can buy Devil Ink before level 2", ShopSystem.sale(person).devilInk == nil and not RulesShop.useful(profile, item) and ShopSystem.sale(person).luckyInk == true)
	ask(sim, player, "Buy", "devilInk")
	sim:run(0.5)
	check("not even with a request of their own", profile.bought.devilInk == bought, profile.bought.devilInk)
	profile.cleared = 1
	check("from level 2 on it is there", ShopSystem.sale(person).devilInk == true and RulesShop.useful(profile, item))
	check("and five Devil Emblems work", forge(1, "lucky", "devilEmblem") == "10000 x1" and seen() == ink - 1, saw[1])
	RulesShop.give(profile, item)
	check("what is paid for is always handed out", profile.bought.devilInk == bought + 1)
	ShopSystem.sells, profile.cleared = sells, cleared

	-- where the law forbids paid chances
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
		check(`the text of {other.name} fits on a phone`, #other.detail <= 300, #other.detail)
		check(`{other.name} promises no devil`, not string.find(other.detail, "devil for sure") and not string.find(other.detail, "5%% to 10%%"))
	end
	check("and that level 1 is locked", item.from == 2 and string.find(item.detail, "Devils are locked in level 1", 1, true) ~= nil)
	local same = "It does not change the chance of a devil: 0.01%, 1 in 10,000, and 0% with emblems from level 1."
	check("the other luck items say that the devil stays", string.find(Content.shopItem.luckyInk.detail, same, 1, true) ~= nil and string.find(Content.shopItem.ultraLuck.detail, same, 1, true) ~= nil)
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
local price = Forge.ink(profile, "power.strength")
profile.ink = price + 1
ask(sim, player, "Forge", "power.strength", 1)
sim:run(1)
check("a skill gains a level for ink", profile.ups["power.strength"] == 1 and profile.ink == 1 and profile.loot.scrap == 20, profile.ink)
ask(sim, player, "Forge", "power.strength", 1)
sim:run(1)
check("and not without", profile.ups["power.strength"] == 1 and profile.ink == 1)
price = Forge.ink(profile, "power.luck")
profile.ink = price + 2
ask(sim, player, "Forge", "power.luck", 1)
sim:run(1)
check("luck can be raised with ink", profile.ups["power.luck"] == 1 and profile.ink == 2, profile.ink)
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
profile.ink = 1e6
ask(sim, player, "Forge", "power.strength", 1)
ask(sim, player, "Enhance", "puddle")
sim:run(1)
check("the forge is only in the lobby", profile.ups["power.strength"] == 1)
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

-- the first rebirth brings an Ultra Luck, every later one a part of it, and each of them only once
local ultra, reborn = profile.ultra, profile.rebirths
profile.rebirths, profile.ultraFrom, profile.ultraBar = 1, 0, 0
sim.People.changed(person)
sim.People.changed(person)
check("the first rebirth brings an Ultra Luck", profile.ultra == ultra + 1 and profile.ultraBar == 0, profile.ultra)
profile.rebirths = 2
sim.People.changed(person)
sim.People.changed(person)
check("every later one fills a part of the bar", profile.ultra == ultra + 1 and profile.ultraBar == Grind.Luck.rebirth.later, profile.ultraBar)
profile.rebirths = 2 + math.ceil(200 / Grind.Luck.rebirth.later)
sim.People.changed(person)
check("and enough of them another Ultra Luck", profile.ultra == ultra + 3, profile.ultra)
profile.rebirths, profile.ultraFrom, profile.ultraBar = reborn + 1, reborn + 1, 0
sim.People.changed(person)

-- a wild beast leaves Lucky Ink
local lucky = profile.lucky
each(hooks.onWin, person, Content.areas[1], { kind = "wild", index = 13, recommended = 1000 }, {})
check("a wild beast leaves Lucky Ink", profile.lucky == lucky + 1)

-- leaving in the middle of a run: the bag is in the chest next time
profile.bag, profile.loot = { gem = 2 }, { scrap = 1 }
sim:leave(player)
sim:run(3)
local again = server({ jobId = "server-2" })
player, person = start(again, "Anna", 101)
check("a bag left behind by a crash comes home", person.profile.loot.gem == 2 and person.profile.loot.scrap == 1 and next(person.profile.bag) == nil)
check("everything was saved", person.profile.beasts.overlord ~= nil and person.profile.ups["power.strength"] == 1 and person.profile.autoSell == "off")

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
	State.view.bag = { devilEmblem = State.view.bagRoom }
	check("nobody is sent to loot that does not fit", Drops.near(V3.new(0, 0, 0)) == nil)
	State.view.bag = { gem = State.view.bagRoom }
	check("a trophy always finds a place", Drops.near(V3.new(0, 0, 0)) ~= nil)
	State.view.bag = bag
end
tell("over", { how = "home", level = 1, index = 1, power = 1, ink = 1, seconds = 1, things = {} })
again:run(1)
check("nothing stays behind after a run", Drops.count() == 0 and Drops.near(V3.new(0, 0, 0)) == nil, Drops.count())

done()
