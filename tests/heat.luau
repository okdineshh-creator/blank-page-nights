--!nocheck
-- The heat of the forge: three beasts in a row, then 40 minutes of rest, whatever anybody tries, and less for a new player's
-- first rows. And the item from the Robux shop that keeps it hot. What the emblems make is tested in tests/loot, the pages in tests/odds.
-- Usage: tools/bin/lune run tests/heat
local Harness = require("./harness")
local Sim = require("../tools/lune/sim")
local check, done = Harness.checks("heat")
local SERVER, RULES = "ServerScriptService/Server/Systems/", "ReplicatedStorage/Shared/Rules/"
local market, stores = Harness.market, {}

local function server(id)
	local sim = Harness.server({ stores = stores, jobId = id, quiet = true, flags = { IsStudio = false } })
	sim.People, sim.Flags, sim.Shop = sim:need(SERVER .. "People"), sim:need(SERVER .. "Flags"), sim:need(SERVER .. "Shop")
	sim.told = {} -- the newest message of every kind the server has sent
	table.insert(sim.taps, function(_, name, what)
		sim.told[name] = what
	end)
	return sim
end
local sim = server("heat-1")
local Grind, Content = sim:need("ReplicatedStorage/Shared/Content/Grind"), sim:need("ReplicatedStorage/Shared/Content")
local Heat, Loot, Mix, RulesShop = sim:need(RULES .. "Heat"), sim:need(RULES .. "Loot"), sim:need(RULES .. "Mix"), sim:need(RULES .. "Shop")
local ROW, REST, SKIP = Grind.Heat.row, Grind.Heat.rest, Grind.Heat.skip
check("the numbers the player asked for", ROW == 3 and REST == 40 * 60 and SKIP.S + SKIP.SS == 5 and Content.shopItem.hotForge.price == 59)
local function due(n) -- how long the forge rests after a player's n-th beast, not counting the sure first one
	return Grind.Heat.first[math.ceil(n / ROW)] or REST
end

-- ───────────── the rules alone ─────────────
do
	local p, now = Loot.fresh(), 5e8
	p.forges = 100 -- not new any more
	local function left()
		return table.concat({ Heat.left(p, now) }, " ")
	end
	check("a new save is hot", left() == "3 0")
	Heat.use(p, 1, now)
	check("one beast: two are left, and the rest has begun", left() == `2 {REST}`, left())
	now += 100
	Heat.use(p, 1, now)
	check("the rest begins again with every beast", left() == `1 {REST}`, left())
	Heat.use(p, 1, now)
	now += REST - 1
	check("a second before the end it is still cold", left() == "0 1", left())
	now += 1
	check("then all three are back", left() == "3 0", left())
	Heat.use(p, 2, now)
	now += REST
	check("a row that was not used up is whole again as well", left() == "3 0", left())
	p.forgeRow, p.forgeAt = 3, now + 1e9
	check("a clock that is wrong never locks anybody out for longer than the rest", left() == `0 {REST}`, left())
	check("saves from before are hot", table.concat({ Heat.left({ forges = 9 }, now) }, " ") == "3 0")

	-- broken saves
	for _, bad in { { forgeRow = -5, forgeAt = -1 }, { forgeRow = 0 / 0, forgeAt = 0 / 0, forgeFree = 0 / 0 }, { forgeRow = "x", forgeAt = {}, forgeFree = "forever" }, { forgeFree = -7 } } do
		local save = Loot.fresh()
		save.beasts = {}
		for key, value in bad do
			save[key] = value
		end
		Loot.repair(save)
		check("a broken save is hot and has bought nothing", table.concat({ Heat.left(save, now) }, " ") == "3 0" and save.forgeFree == 0, save.forgeFree)
	end
	local save = Loot.fresh()
	save.beasts, save.forgeRow, save.forgeAt, save.forgeFree = {}, 3, now + 60, -1
	Loot.repair(save)
	check("a good one keeps all three", save.forgeRow == 3 and save.forgeAt == now + 60 and save.forgeFree == -1)

	-- the item
	p.forgeRow, p.forgeAt = 3, now + REST
	Heat.buy(p, now)
	check("the item heats it at once", Heat.free(p, now) and Heat.left(p, now) == math.huge)
	local counted = Heat.use(p, 10, now)
	check("and nothing is counted while it runs", p.forgeRow == 0 and p.forgeAt == 0)
	check("only the Ultra Luck bar keeps its row", counted == ROW and Heat.use(p, 5, now + REST - 1) == 0 and Heat.use(p, 1, now + REST) == 1 and Heat.use(p, 9, now + REST) == ROW - 1)
	now += SKIP.hours * 3600 - 1
	local item, long = Content.shopItem.hotForge, if SKIP.hours < 2 then `for {math.floor(SKIP.hours * 60 + 0.5)} minutes` else `for {SKIP.hours} hours`
	check("it runs as long as its text says", Heat.free(p, now) and string.find(item.detail, long, 1, true) ~= nil and string.find(item.line, long, 1, true) ~= nil)
	now += 1
	check("then the rule is back, with a whole row", not Heat.free(p, now) and left() == "3 0", left())
	Heat.buy(p, now)
	Heat.buy(p, now + 100)
	check("a second one adds its time to the first", p.forgeFree == now + 2 * SKIP.hours * 3600, p.forgeFree - now)
	local hours = SKIP.hours
	SKIP.hours = math.huge
	Heat.buy(p, now)
	check("one number makes it last forever", p.forgeFree == -1 and Heat.free(p, 1e15))
	SKIP.hours = hours
	Heat.buy(p, now)
	check("and forever stays forever, so it is not sold again", p.forgeFree == -1 and not RulesShop.useful(p, Content.shopItem.hotForge))
end

-- a new player's first rows
do
	local p, now, wrong = Loot.fresh(), 5e8, nil
	p.forges = 1 -- the sure one
	for n = 1, 5 * ROW do
		Heat.use(p, 1, now)
		p.forges += 1
		if p.forgeAt - now ~= due(n) or Heat.rest(p) ~= due(n) or Heat.left(p, now) ~= (ROW - n % ROW) % ROW then
			wrong = `beast {n}: {p.forgeAt - now} seconds, the page says {Heat.rest(p)}`
		end
		now = if n % ROW == 0 then p.forgeAt else now + 1
	end
	check("a new player waits 5 minutes, then 15, then 40 like everybody", wrong == nil and due(ROW) == 300 and due(2 * ROW) == 900 and due(2 * ROW + 1) == REST, wrong)
	p = Loot.fresh()
	p.forges = ROW -- the sure one and two more, after a night away
	Heat.use(p, 2, now)
	check("two at once that begin the next row rest as long as that row", p.forgeAt - now == due(ROW + 1), p.forgeAt - now)
end

-- ───────────── the server ─────────────
local function ask(on, player, name, ...)
	Sim.signalOf(on.game:GetService("ReplicatedStorage"):FindFirstChild("Net"):FindFirstChild(name), "OnServerEvent"):Fire(player, ...)
end
local function view(on, player) -- what the phone knows
	return table.clone(on:need(SERVER .. "View").build(on.People.get(player)))
end
local five, clock = table.create(5, "scrap.2"), function(on)
	return on.env.workspace:GetServerTimeNow()
end

local player = sim:join("Smith", 1)
sim:run(1)
ask(sim, player, "ChooseElement", "fire")
sim:run(1.2)
ask(sim, player, "ChooseClan", "lanternMoths")
sim:run(1.2)
local profile = sim.People.get(player).profile
ask(sim, player, "Forge", table.create(4, "scrap"), 1, "none")
sim:run(1)
check("the sure first beast needs no heat", profile.forges == 1 and profile.forgeRow == 0 and profile.forgeAt == 0)
profile.cleared, profile.loot = 3, { ["scrap.2"] = 20 * 30, scrap = 100 }

ask(sim, player, "Forge", five, 1, "none")
sim:run(0.6)
check("the first of the row", profile.forges == 2 and profile.forgeRow == 1 and math.abs(profile.forgeAt - clock(sim) - due(1)) < 2, profile.forgeAt - clock(sim))
local reveal = sim.told.Reveal
check("the scene offers another one", reveal.again ~= nil and reveal.again.count == 1)
ask(sim, player, "Forge", five, 10, "none")
ask(sim, player, "Forge", five, 10, "none")
ask(sim, player, "Forge", five, 1, "none")
sim:run(0.6)
reveal = sim.told.Reveal
check("ten at once are only the two that are left, and all presses together make no more", profile.forges == 4 and #reveal.items >= 2 and profile.loot["scrap.2"] == 20 * 27, profile.forges)
check("the scene offers no fourth one", reveal.again == nil)
check("the player reads how long it takes", string.find(sim.told.Toast or "", "The forge has to cool down, ", 1, true) ~= nil, sim.told.Toast)
local seen = view(sim, player)
check("the phone knows it", seen.forgeLeft == 0 and Heat.left(seen, clock(sim)) == 0 and math.abs(select(2, Heat.left(seen, clock(sim))) - due(3)) < 5 and not Mix.ready(seen, clock(sim)), seen.forgeLeft)
check("no charm and no other emblems get around it", (function()
	profile.lucky, profile.ultra, profile.loot["gem.2"], profile.loot.devilEmblem = 5, 5, 100, 9
	for _, one in { { five, "lucky" }, { five, "ultra" }, { table.create(5, "gem.2"), "none" }, { table.create(5, "devilEmblem"), "ultra" }, { table.create(5, "scrap"), "none" }, { "beast.F", "none" } } do
		ask(sim, player, "Forge", one[1], 1, one[2])
		sim:run(0.4)
	end
	return profile.forges == 4 and profile.lucky == 5 and profile.ultra == 5 and profile.loot["gem.2"] == 100 and profile.loot.devilEmblem == 9 and profile.loot["scrap.2"] == 20 * 27
end)(), profile.forges)
profile.loot.scrap, profile.ink = 100, 1e12
ask(sim, player, "Forge", "book.raindropReader", 1)
ask(sim, player, "Forge", "power.strength", 1)
local id = profile.beast
profile.beasts[id].star, profile.beasts[id].level, profile.beasts[id].rank = 0, 1, "F"
sim:run(0.4)
ask(sim, player, "Enhance", id)
sim:run(0.6)
check("grimoires, skills and stars need no heat", profile.books.raindropReader ~= nil and profile.ups["power.strength"] == 1 and profile.beasts[id].star == 1)

-- leaving and coming back somewhere else does not help, waiting does
profile.forgeAt -= due(3) - 120
local till = profile.forgeAt
sim:leave(player)
sim:run(3)
local other = server("heat-2")
other.now = sim.now -- one clock for all servers
player = other:join("Smith", 1)
other:run(2)
profile = other.People.get(player).profile
check("another server knows the rest", profile.forgeRow == 3 and math.abs(profile.forgeAt - till) <= 1, profile.forgeAt)
ask(other, player, "Forge", five, 1, "none")
other:run(1)
check("and keeps it", profile.forges == 4, profile.forges)
seen = view(other, player)
check("the phone still sees it as cold", not Mix.ready(seen, clock(other)) and seen.forgeLeft == 0)
other:run(math.max(0, profile.forgeAt - clock(other)) + 0.5, 0.5)
check("when the time is over it is hot by itself, without a word from the server", Mix.ready(seen, clock(other)) and Heat.left(seen, clock(other)) == ROW)
ask(other, player, "Forge", five, 3, "none")
other:run(1)
check("three more, and the second row rests as long as it should", profile.forges == 7 and profile.forgeRow == 3 and math.abs(profile.forgeAt - clock(other) - due(6)) < 2, profile.forgeAt - clock(other))

-- the live switch
other.Flags.on = (function(real)
	return function(name)
		return name ~= "forgeRest" and real(name)
	end
end)(other.Flags.on)
check("with the live switch off nobody waits", view(other, player).forgeLeft == ROW and Mix.ready(view(other, player), clock(other)))
ask(other, player, "Forge", five, 3, "none")
other:run(1)
ask(other, player, "Forge", five, 3, "none")
other:run(1)
check("and it is still three at once", profile.forges == 13, profile.forges)
other.Flags.on = function(name)
	return name ~= "blocks"
end

-- ───────────── the item from the shop ─────────────
local item, person = Content.shopItem.hotForge, other.People.get(player)
check("without a number from Creator Hub nobody can buy it", item.productId == 0 and not other.Shop.sells(person, item) and other.Shop.sale(person).hotForge == nil)
local here = other:need("ReplicatedStorage/Shared/Content").shopItem.hotForge
here.productId = 4711
check("with one it is for sale", other.Shop.sale(person).hotForge == true)
check("but not to somebody who has not made the first beast yet", not RulesShop.useful({ forges = 0, bought = {}, owned = {}, timers = {}, forgeFree = 0 }, item))
market.restricted = true
other.Shop.join(person)
check("and not where paid chances are forbidden", other.Shop.sale(person).hotForge == nil)
market.restricted = false
other.Shop.join(person)
check("the forge is cold", Heat.left(profile, clock(other)) == 0)
local answer
other:spawn(function()
	answer = market.receipt({ PlayerId = 1, ProductId = 4711, PurchaseId = "hot-1", CurrencySpent = 59 }).Name
end)
other:run(3)
check("paid, and hot at once", answer == "PurchaseGranted" and Heat.free(profile, clock(other)) and view(other, player).forgeLeft == ROW, answer)
local till = profile.forgeFree
check("it can be bought again while it runs", other.Shop.sale(person).hotForge == true)
other:spawn(function()
	answer = market.receipt({ PlayerId = 1, ProductId = 4711, PurchaseId = "hot-2", CurrencySpent = 59 }).Name
end)
other:run(3)
check("and the time is added, nothing is lost", answer == "PurchaseGranted" and profile.forgeFree == till + SKIP.hours * 3600, profile.forgeFree - till)
other:spawn(function()
	answer = market.receipt({ PlayerId = 1, ProductId = 4711, PurchaseId = "hot-2", CurrencySpent = 59 }).Name
end)
other:run(3)
check("the same receipt twice counts once", answer == "PurchaseGranted" and profile.forgeFree == till + SKIP.hours * 3600, profile.forgeFree - till)
local before = profile.forges
profile.loot["scrap.2"], profile.ultraBar, profile.ultra = 20 * 35, 0, 0
for _ = 1, 3 do
	ask(other, player, "Forge", five, 10, "none")
	other:run(1)
end
check("ten at once, again and again", profile.forges == before + 30 and Heat.left(profile, clock(other)) == math.huge, profile.forges - before)
local points = ROW * Grind.Beast.bar.F
check("it sells no free Ultra Luck: three beasts fill the bar and the other 27 do not", profile.ultra == 0 and profile.ultraBar >= points - 0.01 and profile.ultraBar <= points + ROW * Grind.Beast.barExtra + 0.01, profile.ultraBar)

-- its chance: 5 of 100 come out better, for everybody the same, and the devil never moves
local Total = other:need(RULES .. "Odds").Total
local lists, wrong = 0, nil
for _, level in { 1, 2 } do
	for _, rank in Content.ranks do
		for _, charm in { "none", "lucky", "ultra" } do
			for _, luck in { 1, 1.7, 4, 30 } do
				for _, ink in { false, true } do
					local mix, word = Mix.same(rank.id, nil, level), if charm == "none" then nil else charm
					local plain, hot = Mix.odds(profile, mix, word, luck, ink, nil, false), Mix.odds(profile, mix, word, luck, ink, nil, true)
					local sum, devils, was, better, first = 0, 0, 0, 0, plain[1].rank
					for _, entry in plain do
						was += if entry.devil then entry.units else 0
					end
					for _, entry in hot do
						sum += entry.units
						devils += if entry.devil then entry.units else 0
						better += if not entry.devil and entry.rank ~= first then entry.units else 0
						if not entry.devil and Content.rank[entry.rank].order < Content.rank[first].order then
							wrong = `{first} became {entry.rank}`
						end
					end
					local more = (if Content.rank[first].order < 7 then SKIP.S else 0) + (if first ~= "SS" then SKIP.SS else 0)
					lists += 1
					if sum ~= Total or devils ~= was or better ~= Total * more / 100 or Mix.sure(profile, mix, word, luck, true).bonus ~= more then
						wrong = `{rank.id} {charm} luck {luck}: {sum}, devils {was} and {devils}, better {better}`
					end
				end
			end
		end
	end
end
check(`the item adds {SKIP.S}% S and {SKIP.SS}% SS, never makes anything worse and never moves a devil ({lists} lists)`, wrong == nil and lists == 384, wrong)

profile.forgeFree = clock(other) + 2
other:run(3)
before = profile.forges
ask(other, player, "Forge", five, 10, "none")
other:run(1)
check("when it is over the rule is back: three and no more", profile.forges == before + ROW and profile.forgeRow == ROW, profile.forges - before)
other.Flags.on = function(name)
	return name ~= "blocks" and name ~= "forgeRest"
end
check("nobody can pay for skipping a rest that is switched off", other.Shop.sale(person).hotForge == nil)

for _, one in { sim, other } do
	check("no errors", #one.errors == 0, one.errors[1])
end
done()
