--!strict
-- Donations. Finds the donation products of this game, opens Roblox's payment windows and counts what Roblox confirms.
-- Nobody gets anything for it in the game, only a thank you and their name on the board of top donators.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Rules = require(Shared.Rules.Donate)
local Access = require(script.Parent.Access)
local Boards = require(script.Parent.Boards)
local Flags = require(script.Parent.Flags)
local Link = require(script.Parent.Link)
local People = require(script.Parent.People)
local Shop = require(script.Parent.Shop)
local View = require(script.Parent.View)

type Person = People.Person
type Way = { parts: { number }, at: number } -- a wish as payments, and which of them is open

local Donations = {}
local products: { [number]: number } = {} -- amount -> number of its product
local amounts: { [number]: number } = {} -- number of a product -> amount
local have: { number } = {} -- every amount there is a product for, biggest first
local paying: { [Player]: Way } = {}

-- ───────────────────────── the products ─────────────────────────

-- "Donation 50" is a product to give 50 Robux with, as long as it does not cost more than that.
local function found(): { [number]: number }?
	local out: { [number]: number } = {}
	local ok = pcall(function()
		local pages = MarketplaceService:GetDeveloperProductsAsync() :: Pages
		while true do
			for _, product in pages:GetCurrentPage() :: { any } do
				local amount, price = Rules.named(product.Name), product.PriceInRobux
				if amount and type(price) == "number" and price >= 1 then
					if price <= amount then
						out[amount] = product.ProductId
					else
						warn(`[Blank Page Nights] the product "{product.Name}" costs {price} Robux, so nobody can donate with it`)
					end
				end
			end
			if pages.IsFinished then
				break
			end
			pages:AdvanceToNextPageAsync()
		end
	end)
	return if ok then out else nil
end

-- New products are found while the game runs. If Roblox does not answer, the ones we know stay.
local function look()
	local new = found()
	if not new then
		return
	end
	products, amounts, have = new, {}, {}
	for amount, number in new do
		amounts[number] = amount
		table.insert(have, amount)
	end
	table.sort(have, function(a: number, b: number)
		return a > b
	end)
	for _, person in People.all() do
		View.push(person)
	end
end

-- ───────────────────────── the payment windows ─────────────────────────

local function open(player: Player, way: Way)
	local number = products[way.parts[way.at]]
	if number then
		paying[player] = way
		MarketplaceService:PromptProductPurchase(player, number)
	end
end

local function ask(person: Person, wish: number)
	if not Flags.on("donate") then
		return
	end
	local parts = Rules.split(wish, have)
	if parts then
		open(person.player, { parts = parts, at = 1 })
	else
		Link.toast(person.player, "This amount does not work. Try another one", "bad")
	end
end

-- A window has closed. The next one of the same wish only comes if this one was paid.
local function closed(userId: number, number: number, paid: boolean)
	local player = Players:GetPlayerByUserId(userId)
	local way = if player then paying[player] else nil
	if not player or not way or products[way.parts[way.at]] ~= number then
		return
	end
	paying[player] = nil
	if paid == true and way.at < #way.parts then
		task.wait(Config.Donate.pause)
		if player.Parent == Players and not paying[player] and Flags.on("donate") then
			open(player, { parts = way.parts, at = way.at + 1 })
		end
	end
end

-- ───────────────────────── what Roblox confirms ─────────────────────────

-- What this product stands for. One that is not on our list, such as a payment from before this server, is looked up.
local function amountOf(number: number): number?
	if amounts[number] then
		return amounts[number]
	end
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfoAsync(number, Enum.InfoType.Product)
	end)
	return if ok and type(info) == "table" then Rules.named(info.Name) else nil
end

local function sold(number: number): Shop.Sold?
	local amount = amountOf(number)
	if not amount then
		return nil
	end
	return { price = amount, give = function(person: Person, paid: number)
		Boards.donated(person, Rules.counted(amount, paid))
		View.push(person)
		Link.toast(person.player, `Thank you for {amount} Robux!`, "good")
	end }
end

function Donations.start()
	Shop.also(sold)
	Link.on("Donate", function(player, wish)
		local person = People.get(player)
		if person then
			ask(person, wish)
		end
	end)
	-- the screen shows the button as soon as there is something to pay with. The owner sees it before that, to know what is missing
	View.extra(function(person, out)
		if Flags.on("donate") and (#have > 0 or Access.owner(person.player)) then
			out.donate = have
		end
	end)
	MarketplaceService.PromptProductPurchaseFinished:Connect(closed)
	Players.PlayerRemoving:Connect(function(player)
		paying[player] = nil
	end)
	task.spawn(function()
		while true do
			look()
			task.wait(Config.Donate.look)
		end
	end)
end

return Donations
