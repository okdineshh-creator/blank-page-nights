--!strict
-- The Robux shop. Opens Roblox's payment window, hands goods out exactly once for every payment and runs the clocks of
-- bought boosts. The list is Content/Shop, the sums are Rules/Shop, the numbers from Creator Hub are Content/ShopIds.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Boosts = require(Shared.Rules.Boosts)
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Access = require(script.Parent.Access)
local Rules = require(Shared.Rules.Shop)
local Types = require(Shared.Types)
local Boards = require(script.Parent.Boards)
local Flags = require(script.Parent.Flags)
local Link = require(script.Parent.Link)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)

type Person = People.Person
type Item = Types.ShopItem
export type Sold = { price: number, give: (Person, number) -> () } -- give(person, paid Robux) may not wait for anything

local Shop = {}

local KEEP = 200 -- payments remembered for each player
local RECHECK = { 0, 2, 4, 8, 15, 30 } -- seconds between questions while Roblox still books a new pass
local free: { [Player]: boolean } = {} -- the rules of their country allow items that touch random rewards
local asking: { [Player]: { [string]: boolean } } = {} -- passes somebody has paid for while Roblox still books them
local host: Person? = nil -- whose Power Party is on
local others: { (number) -> Sold? } = {}

-- A missing, malformed or ambiguous catalog number must never sell or fulfill an item.
local function validId(n: any): boolean
	return type(n) == "number" and n > 0 and n < 2 ^ 53 and math.floor(n) == n
end

local function byNumber(kind: string, number: number): Item?
	if not validId(number) then return nil end
	local found: Item? = nil
	for _, item in Content.shop do
		if item.productId == number then
			if found or item.kind ~= kind then return nil end
			found = item
		end
	end
	return found
end

function Shop.sells(person: Person, item: Item): boolean
	if not Flags.on("shop") or ((item :: any).heat and not Flags.on("forgeRest")) then return false end
	if Access.owner(person.player) then return true end
	return byNumber(item.kind, item.productId) == item and (not item.random or Shop.random(person.player))
end

-- id -> true for everything this player can buy. The shop page leaves out the stations: those are sold where they stand.
function Shop.sale(person: Person): { [string]: boolean }
	local out = {}
	for _, item in Content.shop do
		if Shop.sells(person, item) and Rules.useful(person.profile, item) then
			out[item.id] = true
		end
	end
	return out
end

-- May this player pay for a chance? Some countries forbid it, and until Roblox has answered nobody may.
function Shop.random(player: Player): boolean
	return free[player] == true
end

local function hand(person: Person, item: Item)
	Rules.give(person.profile, item)
	People.changed(person, true)
	Link.toast(person.player, `{item.name} is yours. Thank you!`, "good")
end

function Shop.buy(person: Person, id: string)
	local item = Content.shopItem[id]
	if not item or not Shop.sells(person, item) or not Rules.useful(person.profile, item) then
		Link.toast(person.player, "Not for sale right now", "bad")
	elseif Access.owner(person.player) then
		hand(person, item)
		Profiles.soon(person.player)
	elseif item.kind == "pass" then
		MarketplaceService:PromptGamePassPurchase(person.player, item.productId)
	else
		MarketplaceService:PromptProductPurchase(person.player, item.productId)
	end
end

-- ───────────────────────── products ─────────────────────────

-- A payment can arrive before the save has loaded, for example one made on the website.
local function waitFor(userId: number): Person?
	local stop = os.clock() + Config.Shop.wait
	while os.clock() < stop do
		local player = Players:GetPlayerByUserId(userId)
		if not player then
			return nil
		end
		local person = People.get(player)
		if person then
			return person
		end
		task.wait(0.5)
	end
	return nil
end

local function remember(receipts: { [string]: number }, id: string)
	receipts[id] = os.time()
	local n, oldest = 0, id
	for other, at in receipts do
		n += 1
		oldest = if at < receipts[oldest] then other else oldest
	end
	if n > KEEP then
		receipts[oldest] = nil
	end
end

-- Another part of the game takes payments too. find(number of a product) tells what one of its products costs and what
-- happens when it is paid, and gives nothing back for a product that is not its own.
function Shop.also(find: (number) -> Sold?)
	table.insert(others, find)
end

local function soldAs(number: number): Sold?
	local item = byNumber("product", number)
	if item then
		return { price = item.price, give = function(person)
			hand(person, item)
		end }
	end
	for _, find in if validId(number) then others else {} do
		local sold = find(number)
		if sold then
			return sold
		end
	end
	return nil
end

-- Roblox calls this for every payment and again later until it hears "granted". The payment's id goes into the save
-- together with the goods, so they are either both kept or both lost, and nothing is given twice.
function Shop.receipt(info: { [string]: any }): Enum.ProductPurchaseDecision
	local later = Enum.ProductPurchaseDecision.NotProcessedYet
	if not validId(info.PlayerId) or type(info.PurchaseId) ~= "string" or not info.PurchaseId:find("%S") then
		return later
	end
	local sold = soldAs(info.ProductId)
	if not sold then
		warn(`[Blank Page Nights] somebody paid for product {info.ProductId}, which is not in Content/ShopIds`)
		return later
	end
	-- a pretended payment in Studio can say 0 Robux, there the usual price counts
	local paid = if info.CurrencySpent == 0 and RunService:IsStudio() then sold.price else info.CurrencySpent
	if not validId(paid) then
		return later
	end
	local person = waitFor(info.PlayerId)
	if not person then
		return later
	end
	local id = tostring(info.PurchaseId)
	if not person.profile.receipts[id] then
		remember(person.profile.receipts, id)
		Boards.paid(person, paid)
		sold.give(person, paid)
	end
	return if Profiles.now(person.player) then Enum.ProductPurchaseDecision.PurchaseGranted else later
end

-- ───────────────────────── passes ─────────────────────────

-- Asks Roblox itself. A phone saying "I have paid" is never enough.
local function owns(player: Player, item: Item): boolean
	local ok, yes = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, item.productId)
	end)
	return ok and yes == true
end

local function finished(player: Player, number: number, paid: boolean)
	local item, mine = byNumber("pass", number), asking[player] or {}
	if not item or paid ~= true or mine[item.id] then
		return
	end
	asking[player], mine[item.id] = mine, true
	for i, seconds in RECHECK do
		task.wait(seconds)
		local person = People.get(player)
		if not person or Boosts.owns(person.profile, item.id) then
			break
		elseif owns(player, item) and People.get(player) == person and not Boosts.owns(person.profile, item.id) then
			Boards.paid(person, item.price)
			hand(person, item)
			Profiles.soon(player)
			break
		elseif i == 1 then
			Link.toast(player, `{item.name} is on its way`, "plain")
		end
	end
	mine[item.id] = false
end

-- Has this player paid for the pass while Roblox still books it?
function Shop.waiting(player: Player, id: string): boolean
	return asking[player] ~= nil and asking[player][id] == true
end

-- Passes bought on the website or on another day, and what this player's country allows.
function Shop.join(person: Person)
	local player = person.player
	local ok, policy = pcall(function()
		return PolicyService:GetPolicyInfoForPlayerAsync(player)
	end)
	if People.get(player) ~= person then return end
	free[player] = ok and type(policy) == "table" and policy.ArePaidRandomItemsRestricted == false
	for _, item in Content.shop do
		if item.kind == "pass" and byNumber("pass", item.productId) == item and not Boosts.owns(person.profile, item.id) and owns(player, item) then
			if People.get(player) ~= person then return end
			if Boosts.owns(person.profile, item.id) then continue end
			Boards.paid(person, item.price)
			hand(person, item)
		end
	end
	People.changed(person)
end

function Shop.leave(player: Player)
	free[player], asking[player] = nil, nil
end

-- ───────────────────────── clocks ─────────────────────────

local function everybody()
	for _, person in People.all() do
		People.changed(person)
	end
end

local function left(person: Person, clock: string): number
	return person.profile.timers[clock] or 0
end

-- One party at a time: when it ends or its host leaves, the next one starts. No bought minute is lost.
local function party()
	local before = host
	if host and (People.get(host.player) ~= host or left(host, "party") <= 0) then
		host = nil
	end
	if not host then
		for _, person in People.all() do
			if left(person, "party") > 0 then
				host = person
				break
			end
		end
	end
	if host ~= before then
		People.party = host ~= nil
		Workspace:SetAttribute("PartyBy", if host then host.player.DisplayName else nil)
		everybody()
		Link.all("Toast", if host then `{host.player.DisplayName} started a Power Party. Everybody gains power twice as fast!` else "The Power Party is over", if host then "good" else "plain")
	end
	if host then
		host.profile.timers.party = left(host, "party") - 1
		Workspace:SetAttribute("PartyEnds", math.floor(Workspace:GetServerTimeNow() + left(host, "party") + 0.5))
	end
end

-- Double Power only counts down inside a fight area. The screen counts along and is put right now and then.
local function second()
	for _, person in People.all() do
		local rest = left(person, "power")
		if rest > 0 and person.run then
			person.profile.timers.power = rest - 1
			if rest == 1 then
				Link.toast(person.player, "Double Power is over", "plain")
			end
			if rest == 1 or rest % 15 == 0 then
				People.changed(person)
			end
		end
	end
	party()
end

function Shop.start()
	MarketplaceService.ProcessReceipt = Shop.receipt
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(finished)
	task.spawn(function()
		while true do
			task.wait(1)
			second()
		end
	end)
end

return Shop
