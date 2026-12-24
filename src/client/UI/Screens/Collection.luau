--!strict
-- Everything there is to find. Each thing you have met adds a little ink to everything you earn.
-- Right page: books, beasts, knights or bosses as cards. Left page: one of them up close.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Loot = require(Shared:WaitForChild("Rules"):WaitForChild("Loot"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Button = require(Parts.Button)
local Card = require(Parts.Card)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Piece = require(Parts.Piece)
local Secret = require(Parts.Secret)
local Show = require(Parts.Show)
local Tier = require(Parts.Tier)

local C = Theme.Color
local at = Fit.at
local CENTER = Enum.TextXAlignment.Center
local MIDDLE = Vector2.new(0.5, 0.5)

local Collection = {}

type Thing = { id: string, name: string, line: string, where: string, magic: any, rarity: string?, rank: string? }
type Kind = { id: string, word: string, icon: string, look: string, color: Color3, list: { Thing } }

local function inOrder(set: { [string]: any }): { any }
	local out: { any } = {}
	for _, area in Content.areas do
		local here: { any } = {}
		for _, thing in set do
			if thing.area == area.id then
				table.insert(here, thing)
			end
		end
		table.sort(here, function(a: any, b: any): boolean
			return a.id < b.id
		end)
		for _, thing in here do
			table.insert(out, thing)
		end
	end
	return out
end

local KINDS: { Kind } = {
	{ id = "books", word = "Books", icon = "book", look = "Grimoires", color = Content.element.paper.deep, list = {} }, { id = "beasts", word = "Beasts", icon = "beast", look = "Beasts", color = Content.element.water.main, list = {} },
	{ id = "knights", word = "Knights", icon = "allies", look = "Knights", color = Content.element.storm.main, list = {} }, { id = "bosses", word = "Bosses", icon = "crown", look = "Bosses", color = Content.element.fire.main, list = {} },
}
for _, book in Content.books do
	table.insert(KINDS[1].list, { id = book.id, name = book.name, line = book.about, where = if (book :: any).withBeast then "Comes with a devil" else "Somewhere in the altar", magic = Content.element[book.element], rarity = book.rarity })
end
-- a beast you can own shows its rank, a devil its mask
local mine: { [string]: boolean } = {}
for _, beast in Content.beasts :: { any } do
	mine[beast.id] = true
	local tier = Tier.of(beast.id)
	local rank = if tier then tier.id elseif Loot.isDevil(beast.id) then "devil" elseif beast.rank and Content.rank[beast.rank] then beast.rank else nil
	table.insert(KINDS[2].list, { id = beast.id, name = beast.name, line = beast.about, where = if tier then "Follows you home after a boss" else "The forge can bring it to life", magic = Content.element[beast.element], rarity = beast.rarity, rank = rank })
end
for _, knight in inOrder(Content.knight) do
	local area = Content.area[knight.area]
	table.insert(KINDS[3].list, { id = knight.id, name = knight.name, line = knight.about, where = `Fights in {area.name}`, magic = Content.element[area.element], rarity = knight.rarity })
end
for _, boss in inOrder(Content.boss) do
	table.insert(KINDS[4].list, { id = boss.id, name = boss.name, line = boss.title, where = `Rules in {Content.area[boss.area].name}`, magic = Content.element[boss.element] })
end

-- the animals of the wild have a shelf of their own once none of them can be yours
local wild: { Thing } = {}
for _, beast in inOrder(Content.beast) do
	if not mine[beast.id] then
		table.insert(wild, { id = beast.id, name = beast.name, line = beast.about, where = `Hides in {Content.area[beast.area].name}`, magic = Content.element[beast.element], rarity = beast.rarity })
	end
end
if #wild > 0 then
	table.insert(KINDS, 3, { id = "wild", word = "Wild", icon = "train", look = "Beasts", color = Content.element.earth.main, list = wild })
end

local function found(view: any, kind: Kind, id: string): boolean
	return view.seen[id] == true or (kind.id == "books" and view.books[id] ~= nil) or (kind.look == "Beasts" and (view.wild[id] or 0) > 0)
end
local function count(view: any, kind: Kind): number
	local n = 0
	for _, thing in kind.list do
		n += if found(view, kind, thing.id) then 1 else 0
	end
	return n
end

local current = KINDS[1] -- stays chosen until you leave the game

function Collection.build(spread: any, clean: any, api: any)
	local State = Link.State
	if not State or not State.view then
		return
	end
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local top = Page.tabs(spread.right, Page.moreTabs, "collection", w, spread.color, api.open)
	local inner, grid = Clean.new(), Clean.new()
	clean:add(function()
		inner:clean()
		grid:clean()
	end)
	local cards: { [string]: Card.Card } = {}
	local chosen: Thing = current.list[1]

	-- the last one you found is the nicest one to open with
	local function first()
		chosen = current.list[1]
		for _, thing in current.list do
			if found(State.view, current, thing.id) then
				chosen = thing
			end
		end
	end

	local buttonH = if roomy then 82 else 54
	local all: () -> ()
	local function left(again: boolean)
		inner:clean()
		local view = State.view
		local page = inner:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "One" }))
		local tall = h - buttonH - (if roomy then 14 else 8)
		local dark = Secret.is(view, chosen.id)
		local met = found(view, current, chosen.id) and not dark
		local magic = if dark then Secret.magic else chosen.magic
		local art = Make.box(page, UDim2.fromScale(1, 1), nil, { Name = "Art" })
		local panel = Page.picture(art, roomy, w, tall, magic, if met then chosen.name else "Not found yet", if met then chosen.line else chosen.where)
		if dark then
			Secret.draw(panel, tall * 0.76, UDim2.fromScale(0.5, 0.4))
		else
			local sign = Icon.draw(panel, Icon.ofElement(magic.id), tall * 0.8, magic.deep:Lerp(magic.main, 0.55), magic.deep, magic.deep:Lerp(magic.main, 0.28))
			sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.42)
			local model = Make.box(panel, at(0, math.min(tall, w) * 0.98, 0.86, 0), UDim2.fromScale(0.5, 0.45), { AnchorPoint = MIDDLE, Name = "Model" })
			inner:add(Show.model(model, current.look, chosen.id, UDim2.fromScale(1, 1), UDim2.new(), { dark = not met, fade = 0.12 }))
		end
		if chosen.rank then
			local stone = if roomy then 66 else 44
			Piece.rank(panel, chosen.rank, stone, at(1, -stone * 0.62, 0, stone * 0.62), { ZIndex = 4 })
		elseif chosen.rarity then
			Page.rarity(panel, chosen.rarity, roomy)
		end
		if again then
			art.Position = at(0, 0, 0, 7)
			Motion.to(art, "normal", { Position = UDim2.new() })
		end
		-- the shelves
		local gap = if #KINDS > 4 then 5 else 6
		local cw = (w - (#KINDS - 1) * gap) / #KINDS
		for i, kind in KINDS do
			local on = kind == current
			local color = if on then kind.color else kind.color:Lerp(C.ink, 0.5)
			local b = Button.color(page, "", at(0, cw, 0, buttonH), at(0, pad + (i - 1) * (cw + gap), 0, h + pad - buttonH), color, function()
				if not on then
					current = kind
					first()
					all()
					left(true)
				end
			end, { sound = "ui.page" })
			b.Name = kind.word
			local face, words = b:FindFirstChild("Paint", true) :: Frame, Make.over(color)
			local size = if roomy then 22 else 17
			local icon = Icon.draw(face, kind.icon, size * 1.2, words, color)
			icon.AnchorPoint, icon.Position = MIDDLE, at(0.5, 0, 0.3, 0)
			Make.text(face, "number", size, `{count(view, kind)}{if #KINDS > 4 and not roomy then "/" else " of "}{#kind.list}`, words, { Size = at(1, 0, 0, size), Position = at(0, 0, 0.72, -size / 2), TextXAlignment = CENTER })
		end
		for id, card in cards do
			card.on(id == chosen.id)
		end
	end
	function all()
		grid:clean()
		table.clear(cards)
		local view = State.view
		local page = grid:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "All" }))
		local n, most, seen = 0, 0, 0
		for _, kind in KINDS do
			n += count(view, kind)
			most += #kind.list
		end
		for _ in view.seen do
			seen += 1
		end
		local size = if roomy then 21 else 16
		Page.label(page, `Found {n} of {most}`, pad + 1, top - 2, w, { TextSize = Fit.px(size) })
		Page.label(page, `+{Fmt.percent(seen * Config.Collection.ink)} ink for all of them`, pad, top - 2, w, { TextSize = Fit.px(size), TextXAlignment = Enum.TextXAlignment.Right })
		local gridY = top + size + (if roomy then 8 else 3)
		local gap = if roomy then 9 else 6
		local across = math.max(3, math.ceil(#current.list / 3))
		local rows = math.ceil(#current.list / across)
		local cw, ch = (w - gap * (across - 1)) / across, (h + pad - gridY - gap * (rows - 1)) / rows
		for i, thing in current.list do
			local dark = Secret.is(view, thing.id)
			local card = Card.new(page, grid, {
				secret = dark, kind = current.look, id = thing.id, x = pad + (i - 1) % across * (cw + gap), y = gridY + (i - 1) // across * (ch + gap), w = cw, h = ch,
				magic = if dark then Secret.magic else thing.magic, name = if cw <= 62 then nil elseif dark then "Devil" else thing.name, rarity = if thing.rank then nil else thing.rarity, rank = thing.rank, met = found(view, current, thing.id), wait = 0.08 + 0.03 * i, still = true,
			}, function()
				if chosen ~= thing then
					chosen = thing
					left(true)
				end
			end)
			cards[thing.id] = card
		end
	end
	first()
	all()
	left(false)
	clean:add(State.on("seen", function()
		all()
		left(false)
	end))
end

return Collection
