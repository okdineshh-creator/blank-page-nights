--!strict
-- Grimoires from loot. Every book can be made for sure, a captain's book asks for that captain's trophy.
-- Right page: all books. Left page: the one you tapped, what it takes, and the button.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Rule = require(Rules:WaitForChild("Forge"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Bar = require(Parts.Bar)
local Button = require(Parts.Button)
local Card = require(Parts.Card)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)
local Show = require(Parts.Show)

local C = Theme.Color
local at = Fit.at
local MIDDLE = Vector2.new(0.5, 0.5)
local CENTER, RIGHT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local COLUMNS = 5

local ForgeBook = {}

-- books that have a recipe, in the order of the forge
local list: { any } = {}
for _, recipe in Content.recipes do
	if recipe.kind == "book" and Content.book[recipe.book or ""] then
		table.insert(list, recipe)
	end
end

local chosen: string? = nil -- stays until you leave the game

-- how far along a recipe is, from 0 to 1
local function share(view: any, recipe: any): number
	local have, need = 0, 0
	local _, there = Rule.cost(view, recipe.id)
	for id, n in recipe.needs do
		have += math.min(n, there[id])
		need += n
	end
	return have / need
end

-- one you do not have yet and can make, or the one you are closest to
local function first(view: any): string
	local id, most = list[1].id, -1
	for _, recipe in list do
		local far = if view.books[recipe.book] then -0.5 else share(view, recipe)
		if far >= most then
			id, most = recipe.id, far
		end
	end
	return id
end

-- one kind of loot it takes: the piece, a bar and "12 of 20"
local function need(page: Frame, x: number, y: number, w: number, h: number, id: string, have: number, n: number, roomy: boolean)
	local item, enough = Content.lootItem[id], have >= n
	local size = math.min(h * 0.9, if roomy then 42 else 28)
	local stone = Make.box(page, at(0, size, 0, size), at(0, x, 0, y + (h - size) / 2), { Name = item.name })
	local deep = item.color:Lerp(C.ink, 0.55)
	Plate.gem(stone, UDim2.fromScale(0.5, 0.5), size * 1.28, C.ink)
	Plate.gem(stone, UDim2.fromScale(0.5, 0.5), size * 1.12, deep, { ZIndex = 2 })
	local sign = Piece.sign(stone, id, size * 0.68, deep)
	sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, UDim2.fromScale(0.5, 0.5), 3
	local text = if roomy then 21 else 16
	local left = x + size * 1.28
	Make.text(page, "label", text, item.name, C.textOnPage, { Size = at(0, w * 0.6, 0, text), Position = at(0, left, 0, y + h / 2 - text - 1) })
	Make.text(page, "number", text, `{Fmt.number(math.min(have, n))} of {n}`, if enough then C.easy:Lerp(C.ink, 0.45) else Page.quiet, { Size = at(0, w * 0.4, 0, text), Position = at(0, x + w * 0.6, 0, y + h / 2 - text - 1), TextXAlignment = RIGHT })
	local rail = Bar.new(page, x + w - left, if roomy then 13 else 9, at(0, left, 0, y + h / 2 + 3), { color = if enough then C.easy else item.color, border = 1.6 })
	rail:set(have / n, true)
end

local function left(page: Frame, spread: any, inner: any, api: any, recipe: any, again: boolean)
	local view = Link.State.view
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local book = Content.book[recipe.book]
	local magic = Content.element[book.element]
	local owned = view.books[book.id] ~= nil
	local needs = {}
	for id, n in recipe.needs do
		table.insert(needs, { id = id, n = n })
	end
	Piece.sort(needs)
	-- seven kinds fill two columns, one or two get a row each
	local columns = if #needs > 3 then 2 else 1
	local lines = math.ceil(#needs / columns)
	local buttonH = if roomy then 66 else 48
	local lineH = if columns == 2 then (if roomy then 44 else 29) else (if roomy then 60 else 36)
	local gap = if roomy then 12 else 6
	local tall = h - buttonH - lines * lineH - 2 * gap
	local art = Make.box(page, UDim2.fromScale(1, 1), nil, { Name = "Art" })
	local panel = Page.picture(art, roomy, w, tall, magic, book.name, if owned then "Already yours" else recipe.line)
	Page.rarity(panel, book.rarity, roomy)
	local sign = Icon.draw(panel, Icon.ofElement(magic.id), tall * 0.8, magic.deep:Lerp(magic.main, 0.55), magic.deep, magic.deep:Lerp(magic.main, 0.28))
	sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.42)
	local model = Make.box(panel, at(0, math.min(tall, w) * 0.98, 0.86, 0), UDim2.fromScale(0.5, 0.44), { AnchorPoint = MIDDLE, Name = "Model" })
	inner:add(Show.model(model, "Grimoires", book.id, UDim2.fromScale(1, 1), UDim2.new(), {}))
	if again then
		art.Position = at(0, 0, 0, 7)
		Motion.to(art, "normal", { Position = UDim2.new() })
	end

	local y = pad + tall + gap
	local cw = (w - (columns - 1) * 14) / columns
	local cost, there = Rule.cost(view, recipe.id)
	for i, one in needs do
		need(page, pad + (i - 1) % columns * (cw + 14), y + (i - 1) // columns * lineH, cw, lineH, one.id, there[one.id], one.n, roomy)
	end

	local size, spot, text = at(0, w, 0, buttonH), at(0, pad, 0, h + pad - buttonH), if roomy then 30 else 22
	if owned then
		Button.color(page, "Open it", size, spot, magic.main:Lerp(C.ink, 0.1), function()
			api.open("book", book.id)
		end, { text = text, icon = "book" })
	elseif Rule.can(view, recipe.id) then
		local other = Piece.instead(cost, recipe.needs)
		local b = Button.gold(page, if other then "" else "Forge this book", size, spot, function()
			Link.sound("ui.perfect")
			Link.call(Link.Actions, "ask", "Forge", recipe.id, 1, "none")
		end, { text = text, icon = if other then nil else "forge" })
		if other then
			Button.lines(b, "Forge this book", other, text, { icon = "forge" })
		end
	else
		Button.gold(page, "Fight for more", size, spot, function()
			api.fight()
		end, { text = text, sound = "ui.slash" })
	end
end

function ForgeBook.build(spread: any, clean: any, api: any, detail: any?)
	local State = Link.State
	if not State or not State.view then
		return
	end
	if type(detail) == "string" and Content.recipe["book." .. detail] then
		chosen = "book." .. detail
	elseif not chosen then
		chosen = first(State.view)
	end
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local top = Page.tabs(spread.right, Page.lootTabs, "pages", w, spread.color, api.open)
	local inner, grid = Clean.new(), Clean.new()
	clean:add(function()
		inner:clean()
		grid:clean()
	end)
	local cards: { [string]: Card.Card } = {}

	local function show(again: boolean)
		inner:clean()
		left(inner:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Book" })), spread, inner, api, Content.recipe[chosen :: string], again)
		for id, card in cards do
			card.on(id == chosen)
		end
	end
	local function shelf()
		grid:clean()
		local view = State.view
		local page = grid:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Shelf" }))
		local gap = if roomy then 9 else 6
		local rows = math.ceil(#list / COLUMNS)
		local cw, ch = (w - gap * (COLUMNS - 1)) / COLUMNS, (h + pad - top - gap * (rows - 1)) / rows
		local text = if roomy then 20 else 15
		for i, recipe in list do
			local book = Content.book[recipe.book]
			local owned, far = view.books[book.id] ~= nil, share(view, recipe)
			local card = Card.new(page, grid, {
				kind = "Grimoires", id = book.id, x = pad + (i - 1) % COLUMNS * (cw + gap), y = top + (i - 1) // COLUMNS * (ch + gap), w = cw, h = ch,
				magic = Content.element[book.element], rarity = book.rarity, met = true, wait = 0.06 + 0.03 * i, still = true,
			}, function()
				if chosen ~= recipe.id then
					chosen = recipe.id
					show(true)
				end
			end)
			cards[recipe.id] = card
			-- yours, ready, or how much of it is there
			local word = if owned then "Yours" elseif far >= 1 then "Ready" else `{math.floor(far * 100)}%`
			Page.loud(card.box, "number", text, word, if owned then C.parchment elseif far >= 1 then C.goldPale else C.white, { Size = at(1, 0, 0, text), Position = at(0, 0, 1, -text - 4), TextXAlignment = CENTER, ZIndex = 5 })
		end
	end
	shelf()
	show(false)
	clean:add(State.on("*", function(_, old)
		if old.loot ~= nil or old.books ~= nil then
			shelf()
			show(false)
		end
	end))
end

return ForgeBook
