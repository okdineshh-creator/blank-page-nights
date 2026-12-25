--!nocheck
-- Loot and the forge when everything happens at once: two presses, a save, a payment and a goodbye in the same moment, a bag
-- that is full, and saves from before the beasts of today. Nothing may be lost and nothing may be there twice.
-- Usage: tools/bin/lune run tests/moments [busy | leave | bag | old]
local Harness = require("./harness")
local Sim = require("../tools/lune/sim")
local process = require("@lune/process")
local serde = require("@lune/serde")
local only = process.args[1]
local check, done = Harness.checks(if only then `moments {only}` else "moments")
local market = Harness.market
local SERVER, RULES = "ServerScriptService/Server/Systems/", "ReplicatedStorage/Shared/Rules/"

local function server(stores, id, lag)
	local sim = Harness.new({ stores = stores, jobId = id, quiet = true, strict = false, storeLag = lag or 0.6, flags = { IsStudio = false } })
	sim.Content = sim:need("ReplicatedStorage/Shared/Content")
	for i, item in sim.Content.shop do
		item.productId = 500 + i
	end
	sim:start("ServerScriptService/Server")
	sim:run(0.5)
	sim.People, sim.Profiles, sim.Runs, sim.Pay = sim:need(SERVER .. "People"), sim:need(SERVER .. "Profiles"), sim:need(SERVER .. "Runs"), sim:need(SERVER .. "Pay")
	sim.Loot, sim.Mix, sim.Forge = sim:need(RULES .. "Loot"), sim:need(RULES .. "Mix"), sim:need(RULES .. "Forge")
	table.insert(sim.taps, function(_, name, what)
		sim.shown = if name == "Reveal" then what else sim.shown -- the newest show of the forge
	end)
	return sim
end
local function ask(sim, player, name, ...)
	Sim.signalOf(sim.game:GetService("ReplicatedStorage"):FindFirstChild("Net"):FindFirstChild(name), "OnServerEvent"):Fire(player, ...)
end
local function pay(sim, player, item, purchase)
	local answer = { word = "none" }
	sim:spawn(function()
		answer.word = market.receipt({ PlayerId = player.UserId, ProductId = sim.Content.shopItem[item].productId, PurchaseId = purchase, CurrencySpent = 1 }).Name
	end)
	return answer
end
local function kept(stores, id)
	for name, store in stores do
		if not string.find(name, "board") and string.sub(name, 1, 7) ~= "ordered" and store["User_" .. id] then
			return store["User_" .. id]
		end
	end
	return nil
end
local function total(list)
	local n = 0
	for _, some in list do
		n += some
	end
	return n
end
local function count(list)
	local n = 0
	for _ in list do
		n += 1
	end
	return n
end
-- somebody who has made their first beast and stands in the lobby with this chest
local function smith(sim, name, id, loot)
	local player = sim:join(name, id)
	sim:run(2)
	ask(sim, player, "ChooseElement", "fire")
	sim:run(1.2)
	ask(sim, player, "ChooseClan", "lanternMoths")
	sim:run(1.2)
	local person = sim.People.get(player)
	ask(sim, player, "Forge", table.create(4, "scrap"), 1, "none")
	sim:run(1)
	person.profile.loot = loot or {}
	person.profile.cleared = 3
	person.profile.forgeFree = -1 -- the forge never cools down in here, see tests/heat
	sim:run(6)
	return player, person, person.profile
end
local function clean(what, ...)
	for _, sim in { ... } do
		check(`{what}: no errors`, #sim.errors == 0, sim.errors[1])
	end
end

-- ───────────── two things at once ─────────────
if not only or only == "busy" then
	local stores = {}
	local sim = server(stores, "busy")
	local player, person, profile = smith(sim, "Anna", 1, { scrap = 20 })
	local forges, ink = profile.forges, profile.ink
	check("the first beast is there", forges == 1 and count(profile.beasts) == 1)
	local five = table.create(5, "scrap")
	ask(sim, player, "Forge", five, 1, "none")
	ask(sim, player, "Forge", five, 1, "none")
	sim:run(1)
	check("two presses with emblems for one make one beast", profile.forges == forges + 1 and next(profile.loot) == nil, profile.forges - forges)

	profile.loot = { scrap = 20 }
	forges = profile.forges
	ask(sim, player, "Forge", five, 1, "none")
	ask(sim, player, "SellAll")
	sim:run(1)
	check("forged is not sold as well", profile.forges == forges + 1 and profile.ink == ink and next(profile.loot) == nil)
	profile.loot = { scrap = 20 }
	forges = profile.forges
	ask(sim, player, "SellAll")
	ask(sim, player, "Forge", five, 1, "none")
	sim:run(1)
	check("sold is not forged as well", profile.forges == forges and profile.ink > ink and next(profile.loot) == nil)

	-- a star and a beast from the same emblems
	local id = profile.beast
	profile.beasts[id].star = 0
	local needs = select(3, sim.Forge.starCost(profile, id)) or sim.Forge.starCost(profile, id)
	profile.loot = table.clone(needs)
	local star, had = profile.beasts[id].star, total(profile.loot)
	forges = profile.forges
	ask(sim, player, "Enhance", id)
	ask(sim, player, "Enhance", id)
	ask(sim, player, "Forge", five, 1, "none")
	sim:run(1)
	check("the emblems of a star are paid once", profile.beasts[id].star == star + 1 and next(profile.loot) == nil and profile.forges == forges, `{had} pieces, star {profile.beasts[id].star}`)

	-- ten beasts, again and again, while the shop hands out ink and the store is writing
	profile.loot = { ["scrap.2"] = 20 * 60 }
	forges, profile.bought.devilInk, profile.used.devilInk = profile.forges, nil, nil
	local answers = {}
	for i = 1, 8 do
		ask(sim, player, "Forge", table.create(5, "scrap.2"), 10, "none")
		if i == 2 then
			answers[1], answers[2] = pay(sim, player, "devilInk", "a-1"), pay(sim, player, "devilInk", "a-2")
			answers[3] = pay(sim, player, "devilInk", "a-1") -- the same payment, once more in the same moment
		end
		ask(sim, player, "Forge", table.create(5, "scrap.2"), 10, "none")
		sim:run(0.35)
	end
	sim:run(5)
	local made = profile.forges - forges
	check("every beast has cost its emblems", total(profile.loot) + 20 * made == 1200 and made >= 40, `{made} beasts, {total(profile.loot)} pieces`)
	check("three calls for two payments bring two Devil Inks", profile.bought.devilInk == 2 and answers[1].word == "PurchaseGranted" and answers[2].word == "PurchaseGranted" and answers[3].word == "PurchaseGranted", profile.bought.devilInk)
	check("and each covers ten forges, not more", (profile.used.devilInk or 0) == math.min(20, made - 20) or (profile.used.devilInk or 0) <= 20, profile.used.devilInk)
	check("two orders in one moment are two orders", made % 10 == 0, made)
	check("all of it is in the store", kept(stores, 1).data.forges == profile.forges and kept(stores, 1).data.bought.devilInk == 2)

	-- a save is on its way while the forge works: at every tenth of a second what lies in the store fits together
	profile.loot = { ["scrap.2"] = 20 * 40 }
	local sum, from = 800 + 20 * profile.forges, profile.forges
	local whole, seen, last = true, {}, nil
	for i = 1, 24 do
		if i % 4 == 1 then
			sim:spawn(function()
				sim.Profiles.now(player)
			end)
		end
		if i % 3 == 0 then
			ask(sim, player, "Forge", table.create(5, "scrap.2"), 1, "none")
		end
		sim:run(0.1)
		local data = kept(stores, 1).data
		if data.forges >= from and data.loot["scrap.2"] and data.loot["scrap.2"] <= 800 then
			whole = whole and data.loot["scrap.2"] + 20 * data.forges == sum
			seen[data.forges] = true
			last = data.forges
		end
	end
	check("a save in the middle of a forge is never half", whole and count(seen) >= 3, `{count(seen)} different saves`)
	check("the last one is newer than the first", last ~= nil and last > from, last)

	-- the store is down: the game goes on, the payment waits, nothing is given twice when it is back
	profile.loot, sim.storeDown = { ["scrap.2"] = 100 }, true
	local held = profile.bought.devilInk
	local dark = pay(sim, player, "devilInk", "a-3")
	sim:run(1)
	ask(sim, player, "Forge", table.create(5, "scrap.2"), 5, "none")
	sim:run(16)
	check("without a store: forged and paid, but the payment is not closed yet", profile.loot["scrap.2"] == nil and profile.bought.devilInk == held + 1 and dark.word == "NotProcessedYet", dark.word)
	sim.storeDown = false
	local light = pay(sim, player, "devilInk", "a-3")
	sim:run(4)
	check("afterwards it is closed and was given once", light.word == "PurchaseGranted" and profile.bought.devilInk == held + 1 and kept(stores, 1).data.bought.devilInk == held + 1)
	check("and the beasts are saved", kept(stores, 1).data.forges == profile.forges and kept(stores, 1).data.loot["scrap.2"] == nil)
end

-- ───────────── leaving during a forge ─────────────
if not only or only == "leave" then
	-- so many seconds after the emblems went in: at once, during the hammering, during the save, after it
	local fine, why, worked = 0, "", 0
	local waits = { 0, 0.1, 0.4, 1, 2.9, 3.2, 3.5, 5 }
	local stores = {}
	local a = server(stores, "leave-a")
	local players = {}
	for i in waits do
		players[i] = { smith(a, "Guest" .. i, 100 + i, { ["scrap.2"] = 60 }) }
	end
	for i, wait in waits do
		local player = players[i][1]
		ask(a, player, "Forge", table.create(5, "scrap.2"), 2, "none")
		a:run(wait, 0.05)
		ask(a, player, "ForgeWork", 1e6, 100) -- nobody else's forge
		a:leave(player)
		ask(a, player, "Forge", table.create(5, "scrap.2"), 1, "none") -- a message that arrives after the goodbye
	end
	a:run(6)
	local b = server(stores, "leave-b")
	for i in waits do
		local player = b:join("Guest" .. i, 100 + i)
		b:run(2)
		local person = b.People.get(player)
		local p = person and person.profile
		if p and p.forges >= 3 and total(p.loot) + 20 * p.forges == 80 and next(p.beasts) and p.beasts[p.beast] then
			fine += 1
		else
			why = if p then `{waits[i]} s: {p.forges} forged, {total(p.loot)} pieces, {count(p.beasts)} beasts` else "no save"
		end
	end
	check("whoever leaves during a forge finds the beasts, paid once", fine == #waits, `{fine} of {#waits}, {why}`)

	-- the hammer work counts when it arrives before they go, and comes back with them on the same server
	local player, person, profile = smith(a, "Hanna", 150, { ["gem.2"] = 20 })
	a.Pay.rng = function()
		return 0.7
	end
	ask(a, player, "Forge", table.create(5, "gem.2"), 1, "none")
	a:run(0.5)
	local got, id = a.shown.items[1], a.shown.work.id
	local before = profile.beasts[got.id].factor
	ask(a, player, "ForgeWork", id, 100)
	a:run(0.2)
	worked = profile.beasts[got.id].factor
	a:leave(player)
	a:run(0.2)
	local again = a:join("Hanna", 150)
	a:run(3)
	local p = a.People.get(again).profile
	check("the hammer work is kept", worked > before and p.beasts[got.id].factor == worked, `{before} {worked}`)
	ask(a, again, "ForgeWork", id, 100)
	a:run(0.5)
	check("and does not count again after coming back", p.beasts[got.id].factor == worked)

	-- the very first forge: leaving before it keeps the four emblems, leaving after it gives no new ones
	local new = a:join("Nora", 160)
	a:run(2)
	ask(a, new, "ChooseElement", "water")
	a:run(1.2)
	ask(a, new, "ChooseClan", "saltHerons")
	a:run(1.2)
	a:leave(new)
	a:run(4)
	new = b:join("Nora", 160)
	b:run(2)
	p = b.People.get(new).profile
	check("before the first forge: the four emblems wait", p.forges == 0 and p.loot.scrap == 4 and count(p.loot) == 1 and p.book ~= "", p.loot.scrap)
	ask(b, new, "Forge", table.create(4, "scrap"), 1, "none")
	b:leave(new) -- in the same moment
	b:run(4)
	new = a:join("Nora", 160)
	a:run(2)
	p = a.People.get(new).profile
	check("after it: one beast, no emblems, and it walks beside you", p.forges == 1 and next(p.loot) == nil and count(p.beasts) == 1 and p.beasts[p.beast] ~= nil, p.loot.scrap)
	ask(a, new, "Forge", table.create(4, "scrap"), 1, "none")
	a:run(1)
	check("nobody gets a second first beast", p.forges == 1)

	-- the server closes in the middle of it
	player, person, profile = smith(a, "Otto", 170, { ["scrap.2"] = 200 })
	ask(a, player, "Forge", table.create(5, "scrap.2"), 10, "none")
	for _, fn in a.onClose do
		a:spawn(fn)
	end
	a:run(8)
	local data = kept(stores, 170)
	check("a server that closes saves the ten beasts", data.lock == nil and data.data.forges == 11 and data.data.loot["scrap.2"] == nil, data.data.forges)
	clean("leaving", a, b)
end

-- ───────────── a full bag ─────────────
if not only or only == "bag" then
	local stores = {}
	local sim = server(stores, "bag")
	local player, person, profile = smith(sim, "Bea", 1)
	local LootSystem, Runs = sim:need(SERVER .. "Loot"), sim.Runs
	profile.follows = 1
	person.auto = false
	local entered
	sim:spawn(function()
		entered = Runs.enter(person, 3)
	end)
	sim:run(1)
	check("a run is on", entered == true and person.run ~= nil)
	local room = LootSystem.room(person)
	local Rules = sim.Loot
	-- what is worth the most always finds a place, and never more places than there are
	local order = { "scrap.3", "gem.3", "bellTongue.3", "devilEmblem" }
	local fits = true
	for i = 2, #order do
		local bag = { [order[i - 1]] = room }
		local ok, out = Rules.fits(bag, room, order[i])
		fits = fits and ok and out == order[i - 1]
	end
	check("a full bag makes room for a gem, a trophy and a Devil Emblem", fits)
	local ok, out = Rules.fits({ devilEmblem = room }, room, "scrap.3")
	check("and never throws a Devil Emblem away for a scrap", ok == false and out == nil)
	-- a captain falls while the bag is full, the player goes home with loot still on the ground
	profile.bag, profile.loot = { ["scrap.3"] = room }, {}
	for _, item in { "devilEmblem", "bellTongue.3", "gem.3" } do
		local good, worst = Rules.fits(profile.bag, room, item)
		if worst then
			Rules.add(profile.bag, worst, -1)
		end
		if good then
			Rules.add(profile.bag, item, 1)
		end
	end
	check("the bag stays at its places", total(profile.bag) == room, total(profile.bag))
	local bag = table.clone(profile.bag)
	ask(sim, player, "Leave")
	sim:run(3)
	check("home: everything from the bag is in the chest, once", person.run == nil and next(profile.bag) == nil and profile.loot.devilEmblem == bag.devilEmblem and total(profile.loot) >= room, total(profile.loot))
	sim:run(12)
	check("and in the store", kept(stores, 1).data.loot.devilEmblem == 1 and next(kept(stores, 1).data.bag) == nil)
	-- a lost connection with a full bag, and a bag that is fuller than allowed (a pass that is gone, an old save)
	sim:spawn(function()
		Runs.enter(person, 3)
	end)
	sim:run(1)
	profile.bag, profile.loot = { ["gem.3"] = room + 30 }, {}
	sim:leave(player)
	sim:run(4)
	player = sim:join("Bea", 1)
	sim:run(3)
	person = sim.People.get(player)
	check("a lost connection with a bag that is too full loses nothing", total(person.profile.bag) == 0 and person.profile.loot["gem.3"] == room + 30, person.profile.loot["gem.3"])
	clean("the bag", sim)
end

-- ───────────── saves from before ─────────────
if not only or only == "old" then
	local stores = {}
	local sim = server(stores, "old")
	local Blank, Content = sim:need(SERVER .. "Blank"), sim.Content
	local now = sim.env.os.time()
	local store = sim:store(sim:need("ReplicatedStorage/Shared/Config").StoreName)
	local animals = {}
	for _, beast in Content.wilds do
		if beast.rank == nil then
			table.insert(animals, beast.id)
		end
	end
	check("the animals of old saves are known", #animals >= 8, #animals)
	local cases = { beelzebub = { "beelzebub" }, all = table.clone(animals) }
	for _, id in animals do
		cases[id] = { id }
	end
	table.insert(cases.all, "beelzebub")
	local n, bad = 0, ""
	for name, list in cases do
		n += 1
		local p = Blank.new(now)
		p.book, p.books, p.clan, p.forges, p.cleared, p.loot = "matchbook", { matchbook = { n = 1 } }, "lanternMoths", 5, 4, { scrap = 40, ["gem.2"] = 3 }
		for i, id in list do
			p.beasts[id] = { star = 2, aspect = "bright", rank = if id == "beelzebub" then "SS" else "C", train = 300 + i, factor = 1.3, bond = 4 }
			p.beast, p.yard.beast = id, id
		end
		sim:spawn(function()
			store:SetAsync("User_" .. (700 + n), { data = serde.decode("json", serde.encode("json", p)) })
		end)
		sim:run(1)
		local player = sim:join("Old" .. n, 700 + n)
		sim:run(3)
		local person = sim.People.get(player)
		local q = person and person.profile
		local ok, why = pcall(function()
			assert(q, "it did not load")
			assert(next(q.beasts) ~= nil, "no beast is left")
			for id, owned in q.beasts do
				local row = Content.beast[id]
				assert(row and row.rank, `{id} is still there`)
				assert(row.rank ~= "DEVIL", `{id} came out of an old beast`)
				assert(owned.star == 2 and owned.train and owned.train > 300 and owned.factor == 1.3, `{id} forgot what it learned`)
				assert(owned.rank == row.rank, `{id} has rank {owned.rank}`)
			end
			assert(q.beasts[q.beast], `nobody walks beside the player ({q.beast})`)
			assert(q.loot.scrap == 40 and q.loot["gem.2"] == 3 and q.forges == 5, "the chest has changed")
			if name == "beelzebub" then
				assert(q.beasts.hivecrown and count(q.beasts) == 1, "Beelzebub is not Hivecrown")
			end
			-- and it can be played
			sim:spawn(function()
				sim.Runs.enter(person, 2)
			end)
			sim:run(3, 0.1)
			assert(person.run, "no run")
		end)
		if not ok then
			bad ..= `{name}: {string.gsub(tostring(why), "^.-:%d+: ", "")}. `
		end
		sim:leave(player)
		sim:run(3)
	end
	check(`{n} old saves with animals and with Beelzebub load, and nobody loses a beast`, bad == "", bad)

	-- somebody forged every devil before their grimoires were written, all but one
	local books, said = sim:need("ReplicatedStorage/Shared/Content/Grind").Beast.books, {}
	local first, own = next(books)
	local p = Blank.new(now)
	p.book, p.books, p.clan, p.forges, p.cleared = "matchbook", { matchbook = { n = 1 }, [own] = { n = 2 } }, "lanternMoths", 5, 4
	for devil in books do
		p.beasts[devil] = { star = 0, aspect = "bright", rank = "DEVIL", level = 2, factor = 1 }
	end
	p.beast = first
	sim:spawn(function()
		store:SetAsync("User_900", { data = serde.decode("json", serde.encode("json", p)) })
	end)
	sim:run(1)
	table.insert(sim.taps, function(_, name, text)
		if name == "Toast" then
			table.insert(said, text)
		end
	end)
	for visit, news in { count(books) - 1, 0 } do
		table.clear(said)
		local player = sim:join("Devils", 900)
		sim:run(3)
		local q, missing = sim.People.get(player).profile, {}
		for devil, book in books do
			local has = q.books[book]
			if not has or has.n ~= (if book == own then 2 else 1) or book ~= own and visit == 1 and not string.find(table.concat(said, "|"), `{Content.beast[devil].name} brought you its grimoire, {Content.book[book].name}`, 1, true) then
				table.insert(missing, book)
			end
		end
		check(`visit {visit}: every devil has brought its grimoire, once`, #missing == 0, table.concat(missing, " "))
		check(`visit {visit}: and it is said {news} times`, #said == news, table.concat(said, " | "))
		check(`visit {visit}: the better book is in the hand`, q.books[q.book] and Content.book[q.book].rarity == "mythic", q.book)
		sim:leave(player)
		sim:run(15) -- two saves of one player need a few seconds between them
	end
	clean("old saves", sim)
end
done()
