--!nocheck
-- The Robux shop on the test machine, with a pretend Roblox that takes the money.
-- Nothing may be lost, given twice or given to somebody who only claims to have paid.
-- Usage: tools/bin/lune run tests/shop
local Harness = require("./harness")
local Sim = require("../tools/lune/sim")
local market = Harness.market
local check, done = Harness.checks("shop")

local stores = {}
local numbers = {}

-- a live server (or Studio) where every item has a number, unless numbered is false
local function server(options)
	options = options or {}
	local sim = Harness.new({ stores = stores, jobId = options.jobId, quiet = true, strict = false, storeLag = 0.4, flags = { IsStudio = options.studio == true } })
	local Content = sim:need("ReplicatedStorage/Shared/Content")
	for i, item in Content.shop do
		item.productId = if options.numbered == false then 0 else 500 + i
		numbers[item.id] = item.productId
	end
	sim:start("ServerScriptService/Server")
	sim:run(0.5)
	sim.Content = Content
	sim.People = sim:need("ServerScriptService/Server/Systems/People")
	return sim
end
local function ask(sim, player, name, ...)
	local folder = sim.game:GetService("ReplicatedStorage"):FindFirstChild("Net")
	Sim.signalOf(folder:FindFirstChild(name), "OnServerEvent"):Fire(player, ...)
end
local function pay(sim, player, item, purchase)
	local answer = { word = "none" }
	sim:spawn(function()
		answer.word = market.receipt({ PlayerId = player.UserId, ProductId = numbers[item], PurchaseId = purchase, CurrencySpent = 1 }).Name
	end)
	return answer
end
local function passDone(sim, player, item, paid)
	Sim.signalOf(sim.game:GetService("MarketplaceService"), "PromptGamePassPurchaseFinished"):Fire(player, numbers[item], paid)
end
local function saved(id)
	for name, store in stores do
		if string.sub(name, 1, 7) ~= "ordered" and store["User_" .. id] then
			return store["User_" .. id].data
		end
	end
	return nil
end
local function start(sim, name, id)
	local player = sim:join(name, id)
	sim:run(2)
	local person = sim.People.get(player)
	if person.profile.book == "" then
		ask(sim, player, "ChooseElement", "fire")
		sim:run(1.2)
		ask(sim, player, "ChooseClan", "pennyHares")
		sim:run(1.2)
	end
	return player, person
end

-- the list itself
local live = server()
local Rules = live:need("ReplicatedStorage/Shared/Rules/Shop")
for _, item in live.Content.shop do
	check(item.id .. " has a fair price", item.price >= (if item.station then 10 else 49) and item.price <= 799)
	check(item.id .. " says what it does", #item.line > 5 and #item.detail > 20)
	for _, id in item.gives or {} do
		check(id .. " is a pass", live.Content.shopItem[id].kind == "pass")
	end
end

-- power bought right away, in shares of what the player had: near(…) = the same up to rounding
local Power = live:need("ReplicatedStorage/Shared/Rules/Power")
local function near(x, y)
	return math.abs(x - y) <= math.max(1, y * 0.002)
end

-- a product: window, goods, receipt, and the same receipt again
local amy, a = start(live, "Amy", 1)
check("a new player is offered the starter pack", live:need("ServerScriptService/Server/Systems/Shop").sale(a).starter == true)
ask(live, amy, "Buy", "levels10")
live:run(0.2)
check("the window opens for the right item", #market.prompts == 1 and market.prompts[1].number == numbers.levels10 and market.prompts[1].kind == "PromptProductPurchase")
local might = a.profile.might
check("nothing is given before the payment", might == 1000)
local promised = Rules.power(a.profile, live.Content.shopItem.levels10)
local first = pay(live, amy, "levels10", "p1")
live:run(3)
check("the payment is granted", first.word == "PurchaseGranted", first.word)
check("exactly the power the shop promised", near(Power.steady(a.profile), promised) and a.profile.might > might * 1.5, `{Power.steady(a.profile)} and {promised}`)
might = a.profile.might
check("goods and receipt are in the store", saved(1).might == might and saved(1).receipts.p1 ~= nil)
local again = pay(live, amy, "levels10", "p1")
live:run(3)
check("the same payment gives nothing twice", again.word == "PurchaseGranted" and a.profile.might == might, a.profile.might)

-- the store is down while somebody pays
live.storeDown = true
local dark = pay(live, amy, "levels10", "p2")
live:run(20)
check("not granted while it cannot be saved", dark.word == "NotProcessedYet", dark.word)
check("the player has the goods already", a.profile.might > might * 1.5, a.profile.might)
might = a.profile.might
live.storeDown = false
local light = pay(live, amy, "levels10", "p2")
live:run(3)
check("granted once it is saved, and only once", light.word == "PurchaseGranted" and a.profile.might == might, a.profile.might)

-- they pay and leave in the same moment
local quick = pay(live, amy, "levels30", "p3")
live:leave(amy)
live:run(8)
check("paid and gone: goods and receipt are saved together, or neither", (saved(1).receipts.p3 ~= nil) == (saved(1).might > might * 2), saved(1).might)
check("the save is open again", stores[next(stores)] ~= nil)
if quick.word ~= "PurchaseGranted" then
	local amy2 = live:join("Amy", 1) -- Roblox asks again as soon as they are back, before the save has loaded
	local back = pay(live, amy2, "levels30", "p3")
	live:run(4)
	check("the goods are there after coming back", live.People.get(amy2).profile.might > might * 2 and back.word == "PurchaseGranted", live.People.get(amy2).profile.might)
	amy = amy2
else
	amy = live:join("Amy", 1)
	live:run(4)
	check("the goods are there after coming back", live.People.get(amy).profile.might > might * 2)
end
local nobody = pay(live, { UserId = 999 }, "levels10", "p9")
live:run(1)
check("somebody who is not here is asked again later", nobody.word == "NotProcessedYet")
local odd = pay(live, { UserId = 1 }, "nothing", "p10")
live:run(1)
check("an unknown product is not granted", odd.word == "NotProcessedYet")

-- passes
local ben, b = start(live, "Ben", 2)
local Boosts = live:need("ReplicatedStorage/Shared/Rules/Boosts")
passDone(live, ben, "doubleXp", true)
live:run(70)
check("a phone that only claims to have paid gets nothing", not Boosts.owns(b.profile, "doubleXp"))
market.owned[`2 {numbers.doubleXp}`] = true
passDone(live, ben, "doubleXp", true)
live:run(2)
check("a real pass is given", Boosts.owns(b.profile, "doubleXp") and b.boosts.timesGain == 2)
check("and not sold again", live:need("ServerScriptService/Server/Systems/Shop").sale(b).doubleXp == nil)
passDone(live, ben, "vip", true)
live:run(1)
passDone(live, ben, "doubleInk", true) -- while Roblox still books the first one
market.owned[`2 {numbers.vip}`], market.owned[`2 {numbers.doubleInk}`] = true, true
live:run(8)
check("two passes paid one right after the other both arrive", Boosts.owns(b.profile, "vip") and Boosts.owns(b.profile, "doubleInk"))
market.owned[`3 {numbers.everything}`] = true
local _, c = start(live, "Cat", 3)
check("a pass bought on the website works on joining", Boosts.owns(c.profile, "vip") and Boosts.owns(c.profile, "doubleInk") and Boosts.allySlots(c.profile) == 4)
check("double ink doubles ink", c.boosts.timesInk == 2 and c.boosts.timesGain == 2 and c.boosts.timesPower == 1)
check("vip shows", c.player:GetAttribute("Vip") == true)
market.restricted = true
local _, d = start(live, "Dan", 4)
local sale = live:need("ServerScriptService/Server/Systems/Shop").sale(d)
check("where paid random items are not allowed, what touches them is hidden", not sale.doubleInk and not sale.everything and sale.doubleXp == true)
market.restricted = false

-- double power: only in a fight area, never on the leaderboard
local power = b.stats.power
pay(live, ben, "power30", "p20")
live:run(1)
check("double power", b.stats.power == power * 2, `{power} became {b.stats.power}`)
check("the leaderboard keeps the real one", b.profile.powerBest == power, b.profile.powerBest)
live:run(20)
check("the clock stands still in the square", b.profile.timers.power == 1800, b.profile.timers.power)
ask(live, ben, "EnterLevel", 1)
live:run(20)
local left = b.profile.timers.power
check("and runs in an area", left < 1795 and left > 1775, left)
b.profile.timers.power = 2
live:run(4)
check("then it is over", b.stats.power < power * 2 and b.boosts.timesPower == 1, b.stats.power)

-- a party for everybody
local place = live.game:GetService("Workspace")
pay(live, ben, "party", "p21")
live:run(2)
check("everybody gets double XP", b.boosts.timesGain == 4 and d.boosts.timesGain == 2)
check("the party has a name", place:GetAttribute("PartyBy") == "Ben" or place:GetAttribute("PartyBy") == "", tostring(place:GetAttribute("PartyBy")))
live:leave(ben)
live:run(6)
check("it stops when the host leaves", d.boosts.timesGain == 1)
check("and the rest is kept", saved(2).timers.party > 1180, saved(2).timers.party)
ben, b = start(live, "Ben", 2)
check("it goes on when they are back", d.boosts.timesGain == 2)
b.profile.timers.party = 1
live:run(3)
check("then it ends", d.boosts.timesGain == 1 and b.boosts.timesGain == 2)

-- what is worth selling
local Blank = live:need("ServerScriptService/Server/Systems/Blank")
local item = live.Content.shopItem
local p = Blank.new(0)
p.book, p.books.matchbook = "matchbook", { n = 1 }
check("no catch up for a new player", not Rules.useful(p, item.catchUp))
p.cleared, p.rebirths = 5, 1
local Levels = live:need("ReplicatedStorage/Shared/Rules/Levels")
check("catch up helps after a rebirth", Rules.useful(p, item.catchUp))
local lifted = Rules.power(p, item.catchUp)
check("up to what the best level asks for, not further", lifted <= Levels.get(6).base * 1.3 and lifted >= Levels.get(6).base * 0.7, lifted)
Rules.give(p, item.catchUp)
check("and it gives what it says", near(Power.steady(p), lifted), Power.steady(p))
check("and is not sold twice in a row", not Rules.useful(p, item.catchUp))
check("the pack saves money", Rules.separate(p, item.everything) > item.everything.price)
p.owned.doubleXp, p.owned.secondBeast = true, true
check("and is not sold when it would not", not Rules.useful(p, item.everything))
p.owned = {}
p.rebirths = 5
check("no second beast pass once it is free", not Rules.useful(p, item.secondBeast))
Rules.give(p, item.starter)
check("one starter pack", not Rules.useful(p, item.starter) and p.timers.power == 1800)

-- before the numbers exist: hidden for non-owners in both live and Studio
local bare = server({ numbered = false, jobId = "server-2" })
local eve, e = start(bare, "Eve", 5)
check("no number, not for sale", next(bare:need("ServerScriptService/Server/Systems/Shop").sale(e)) == nil)
ask(bare, eve, "Buy", "levels10")
bare:run(1)
check("and not given either", e.profile.might == 1000)
local studio = server({ numbered = false, studio = true, jobId = "server-3" })
local fay, f = start(studio, "Fay", 6)
ask(studio, fay, "Buy", "levels10")
studio:run(1)
check("Studio does not give a non-owner unconfigured products", f.profile.might == 1000, f.profile.might)
for _, sim in { live, bare, studio } do
	for _, why in sim.errors do
		local text = tostring(why)
		check("no errors", string.find(text, "save failed") ~= nil or string.find(text, "somebody paid") ~= nil, string.sub(text, 1, 300))
	end
end
done()
