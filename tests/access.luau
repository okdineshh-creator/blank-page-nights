--!strict
-- Only server-confirmed ownership or a payment can change a non-owner's entitlements.
-- The game and MarketplaceService are local test doubles. No call reaches Roblox.
local H = require("./harness")
local Sim = require("../tools/lune/sim")
local roblox = require("@lune/roblox")
local check, done = H.checks("access")
local market = H.market
local root = "ServerScriptService/Server/Systems/"
local sim = H.server({owner = 101, quiet = true, strict = false, flags = { IsStudio = false }})
local People, Access, Shop = sim:need(root.."People"), sim:need(root.."Access"), sim:need(root.."Shop")
local Content = sim:need("ReplicatedStorage/Shared/Content")
local function join(id)
	local p = sim:join("Tester"..id,id)
	sim:run(1)
	local person = People.get(p)
	local s = person.profile
	s.book, s.clan, s.forges, s.cleared = "matchbook", "lanternMoths", 1, 3
	People.changed(person)
	return person
end
local a, b, former = join(101), join(102), join(9494327869)
local function ask(person, event, ...)
	Sim.signalOf(sim.game:GetService("ReplicatedStorage").Net[event],"OnServerEvent"):Fire(person.player,...)
end
local function owns(p,item)
	return if item.kind=="pass" then p.owned[item.id] == true else (p.bought[item.id] or 0)>0
end
check("user creator verified on server", Access.owner(a.player) and not Access.owner(b.player))
sim.game.CreatorType = roblox.Enum.CreatorType.Group
check("a group number is not a user", not Access.owner(a.player))
sim.game.CreatorType = roblox.Enum.CreatorType.User
for _, person in { b, former } do
	person.player:SetAttribute("TestTools",true)
	check("UI changes do not authorize access",not Access.owner(person.player))
	for _, item in Content.shop do
		Shop.buy(person,item.id)
		check("unconfigured "..item.id.." stays locked", not owns(person.profile,item) and not Shop.sells(person,item))
	end
	ask(person, "Cheat", "own", "vip")
	ask(person, "BuyStation", "L1P")
	ask(person, "Buy", "vip")
	sim:run(1)
	check("no pass, product or station through shortcuts",not person.profile.owned.vip and next(person.profile.bought)==nil and next(person.profile.yard.own)==nil)
end
local prompts = #market.prompts
local saved = a.profile
local Blank = sim:need(root.."Blank")
for i,item in Content.shop do
	-- Test every item separately, so a previous bundle does not make the next pass redundant.
	a.profile = Blank.new(os.time())
	local p = a.profile
	p.book,p.clan,p.forges,p.cleared="matchbook","lanternMoths",1,4
	People.changed(a)
	if i%2==0 then item.productId=2000+i end
	Shop.buy(a,item.id)
	check(item.id.." for owner without prompt, receipt or spend",owns(p,item) and #market.prompts==prompts and not p.stats.spent and not next(p.receipts))
end
a.profile = saved
People.changed(a)
for i,item in Content.shop do
	item.productId=2000+i
end
for _,item in Content.shop do
	local n = #market.prompts
	Shop.buy(b,item.id)
	check(item.id.." only opens the matching prompt",#market.prompts==n+1 and market.prompts[n+1].number==item.productId and not owns(b.profile,item))
end
local vip, product = Content.shopItem.vip, Content.shopItem.levels10
local id = vip.productId
for _,number in { -1, 0, 0.5, math.huge, 0/0, product.productId } do
	vip.productId = number
	check("no invalid or ambiguous pass",not Shop.sells(b,vip))
end
vip.productId = id
local function receipt(amount,key)
	return Shop.receipt({PlayerId=102,ProductId=product.productId,PurchaseId=key,CurrencySpent=amount}).Name
end
check("malformed or zero-value payment is not a receipt",receipt(0,"no-money")=="NotProcessedYet" and receipt(1,"")=="NotProcessedYet" and receipt(1,nil)=="NotProcessedYet" and not owns(b.profile,product))
Sim.signalOf(sim.game:GetService("MarketplaceService"),"PromptGamePassPurchaseFinished"):Fire(b.player,id,true)
sim:run(3)
check("prompt completion alone grants nothing", not b.profile.owned.vip)
check("other people's existing ownership stays intact",not former.profile.owned.vip and not b.profile.owned.vip)
check("no unexpected runtime errors",#sim.errors==0,sim.errors[1])
done()
