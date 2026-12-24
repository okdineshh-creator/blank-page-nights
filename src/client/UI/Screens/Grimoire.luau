--!strict
-- Your grimoire. Left page: the book itself, its level and the way to the next one.
-- Right page: its four spells, and every book there is. Tap one to look at it, once it is yours you can use it.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Chapters = require(Rules:WaitForChild("Chapters"))
local Economy = require(Rules:WaitForChild("Economy"))
local Skills = require(Rules:WaitForChild("Skills"))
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
local Plate = require(Parts.Plate)
local Secret = require(Parts.Secret)
local Show = require(Parts.Show)
local Spell = require(Parts.Spell)

local C = Theme.Color
local at = Fit.at
local MIDDLE = Vector2.new(0.5, 0.5)
local MAX = Config.Book.maxLevel
local SECOND = Content.element.glass.main -- the colour of the second book

local Grimoire = {}

-- where a book comes from, in a few words
local function source(book: any): string
	return if Content.recipe["book." .. book.id] then "From the forge or the altar" else "From the altar"
end
-- the book that fights beside yours, once Twin Books is open
local function second(view: any): any
	local id = Chapters.open(view, "twin") and view.chapters and view.chapters.twin
	return if id and id ~= "" and id ~= view.book then Content.book[id] else nil
end

-- ───────────── left page: the book ─────────────
-- a line of ink with a stone at every level that gives a new cover
local function track(page: Frame, x: number, y: number, w: number, level: number, color: Color3): Frame
	local stops = Config.Book.lookLevels
	local last = stops[#stops]
	local line = Make.box(page, at(0, w, 0, 5), at(0, x, 0, y), { BackgroundColor3 = C.ink, Name = "Track" })
	local fill = Make.box(line, UDim2.new(0, 0, 1, -2), UDim2.fromOffset(0, 1), { BackgroundColor3 = color })
	Motion.to(fill, "big", { Size = UDim2.new(math.min(1, (level - 1) / (last - 1)), 0, 1, -2) })
	for _, stop in stops do
		local spot = UDim2.fromScale((stop - 1) / (last - 1), 0.5)
		Plate.gem(line, spot, 20, C.ink, { ZIndex = 2 })
		Plate.gem(line, spot, 14, if level >= stop then C.gold else C.oldPage, { ZIndex = 3 })
	end
	return line
end

local function cover(page: Frame, spread: any, clean: any, api: any, book: any)
	local view = Link.State.view
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local magic = Content.element[book.element]
	local mine, using = view.books[book.id] ~= nil, view.book == book.id
	local buttonH = if roomy then 64 else 47
	local rowH = if roomy then 104 else 66
	local tall = h - buttonH - rowH - (if roomy then 14 else 6)

	local panel = Page.picture(page, roomy, w, tall, magic, book.name, if mine then book.about else source(book))
	local sign = Icon.draw(panel, Icon.ofElement(book.element), tall * 0.8, magic.deep:Lerp(magic.main, 0.6), magic.deep, magic.deep:Lerp(magic.main, 0.3))
	sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.38)
	local model = Make.box(panel, at(0, tall * 0.98, 0.94, 0), at(0.5, 0, 0.45, 0), { AnchorPoint = MIDDLE, Name = "Model" })
	clean:add(Show.model(model, "Grimoires", book.id, UDim2.fromScale(1, 1), UDim2.new(), { tier = if mine then Show.tier(view.bookLevel) else 0, dark = not mine, fade = 0.12 }))
	Motion.sway(model, 1.7, { Position = at(0.5, 0, 0.45, -5) })
	Page.rarity(panel, book.rarity, roomy)

	-- the level belongs to you, not to one book: it stays when you change books
	local y = pad + tall + (if roomy then 14 else 7)
	local level = view.bookLevel
	local big = if roomy then 38 else 27
	Make.text(page, "number", big, `Level {level}`, C.textOnPage, { Size = at(0, w / 2, 0, big), Position = at(0, pad, 0, y) })
	local nextLook: number? = nil
	for _, stop in Config.Book.lookLevels do
		if stop > level then
			nextLook = stop
			break
		end
	end
	Make.text(page, "label", if roomy then 21 else 17, if nextLook then `New cover at level {nextLook}` else "Every cover is yours", Page.quiet, { Size = at(0, w * 0.6, 0, 20), Position = at(0, pad + w * 0.4, 0, y + big * 0.28), TextXAlignment = Enum.TextXAlignment.Right })
	track(page, pad + 8, y + big + (if roomy then 18 else 11), w - 18, level, magic.main)
	local twin = second(view)
	if roomy then
		local line = if twin and twin.id == book.id then `Fights beside {Content.book[view.book].name}` elseif twin then `{twin.name} fights beside it` elseif level >= MAX then "Nothing left to learn" else `Doubles help too: {Fmt.number(view.bookFeed)} of {Fmt.number(Economy.feedNeed(level))}`
		Make.text(page, "label", 20, line, Page.quiet, { Size = at(0, w, 0, 20), Position = at(0, pad, 0, y + big + 34) })
	end
	if twin and (using or twin.id == book.id) then
		-- what the two of them do together
		local mix = Chapters.mix(Content.book[view.book].element, twin.element)
		Page.chip(panel, mix.name, SECOND, at(1, if roomy then -86 else -58, 1, if roomy then -28 else -20), if roomy then 24 else 17, if roomy then 130 else 88, { ZIndex = 5 })
	end

	local spot, box = at(0, pad, 0, h + pad - buttonH), at(0, w, 0, buttonH)
	local text = if roomy then 30 else 22
	if not mine then
		local forged = Content.recipe["book." .. book.id] ~= nil
		Button.color(page, if forged then "Forge this book" else "Go to the altar", box, spot, magic.main, function()
			api.open(if forged then "pages" else "altar", if forged then book.id else nil)
		end, { text = text, icon = if forged then "forge" else "altar", sound = "ui.page" })
	elseif not using then
		-- one book to fight with, and a second one beside it when that chapter is open
		local both = Chapters.open(view, "twin")
		local half = at(0, (w - 8) / 2, 0, buttonH)
		Button.gold(page, if both then "Use it" else "Use this book", if both then half else box, spot, function()
			Link.call(Link.Actions, "equipBook", book.id)
		end, { text = text, sound = "ui.take" })
		if both then
			local beside = twin ~= nil and twin.id == book.id
			Button.color(page, if beside then "Put it away" else "Second book", half, spot + at(0, (w + 8) / 2, 0, 0), SECOND, function()
				Link.call(Link.Actions, "ask", "Twin", if beside then "" else book.id)
			end, { text = text * 0.92, icon = if beside then nil else "twin", sound = "ui.take" })
		end
	elseif level >= MAX then
		Button.ink(page, "Highest level", box, spot, function() end, { text = text * 0.85, icon = "check", color = C.gold }).Active = false
	else
		local enough = view.ink >= view.bookPrice
		local b = Button.gold(page, `Level up for {Fmt.number(view.bookPrice)}`, box, spot, function()
			if Link.State.view.ink >= Link.State.view.bookPrice then
				Link.call(Link.Actions, "upgradeBook")
			end
		end, { text = text, icon = "ink", sound = "ui.take" })
		Button.enable(b, enough)
	end
end

-- ───────────── right page: spells and all books ─────────────
local SLOTS = { "basic", "skill1", "skill2", "burst" }
local function spells(page: Frame, roomy: boolean, api: any, x: number, y: number, w: number, h: number, book: any)
	local magic = Content.element[book.element]
	local set: any = Content.spellsOf(book.id)
	local gap = if roomy then 10 else 6
	local cw, ch = (w - gap) / 2, (h - gap) / 2
	-- a tap leads to the page where spells are learned
	local all = Button.bare(page, at(0, w, 0, h), at(0, x, 0, y), function()
		api.open("skills")
	end, nil, "ui.page")
	all.Name = "Skills"
	for i, slot in SLOTS do
		Spell.cell(all, roomy, slot, set[slot], magic, (i - 1) % 2 * (cw + gap), (i - 1) // 2 * (ch + gap), cw, ch, if Skills.rank(Link.State.view, slot) == 0 then "Learn it first" else nil)
	end
end

function Grimoire.build(spread: any, clean: any, api: any, detail: any?)
	local State = Link.State
	if not State or not State.view or State.view.book == "" then
		return
	end
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local chosen: string = if type(detail) == "string" and Content.book[detail] then detail else State.view.book
	local inner = Clean.new()
	clean:add(function()
		inner:clean()
	end)

	local right = spread.right
	local top = Page.tabs(right, Page.bookTabs, "book", w, spread.color, api.open)
	local spellH = if roomy then 128 else 88
	local cards: { [string]: Card.Card } = {}
	local spellBox: Frame? = nil

	local function draw(again: boolean)
		inner:clean()
		local book = Content.book[chosen]
		local page = inner:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Cover" }))
		cover(page, spread, inner, api, book)
		if again then
			page.Position = at(0, 0, 0, 7)
			Motion.to(page, "normal", { Position = UDim2.new() })
		end
		spellBox = inner:add(Make.box(right, UDim2.fromScale(1, 1), nil, { Name = "Spells" }))
		spells(spellBox :: Frame, roomy, api, pad, top, w, spellH, book)
		local view = State.view
		local twin = second(view)
		for id, card in cards do
			card.on(id == chosen)
			local beside = twin ~= nil and twin.id == id
			card.use(id == view.book or beside, if beside then SECOND else nil)
		end
	end

	-- every book there is, except the one a devil brings, which nobody knows before
	local listY = top + spellH + (if roomy then 18 else 8)
	local books: { any } = {}
	for _, book in Content.books :: { any } do
		if not Secret.is(State.view, book.id) then
			table.insert(books, book)
		end
	end
	local count = 0
	for _ in State.view.books do
		count += 1
	end
	Page.label(right, `Your books, {count} of {#books}`, pad + 1, listY, w, if roomy then { TextSize = Fit.px(20) } else nil)
	local gridY = listY + (if roomy then 26 else 18)
	local gap = if roomy then 9 else 6
	local columns, cw, ch = Page.grid(#books, w, h + pad - gridY, gap)
	for i, book in books do
		local owned = State.view.books[book.id]
		local card = Card.new(right, clean, {
			kind = "Grimoires", id = book.id, x = pad + (i - 1) % columns * (cw + gap), y = gridY + (i - 1) // columns * (ch + gap), w = cw, h = ch,
			magic = Content.element[book.element], rarity = book.rarity, met = owned ~= nil, wait = 0.15 + 0.03 * i, still = true, tier = if owned then Show.tier(State.view.bookLevel) else 0,
		}, function()
			if chosen ~= book.id then
				chosen = book.id
				draw(true)
			end
		end)
		cards[book.id] = card
	end
	draw(false)

	local level, using = State.view.bookLevel, State.view.book
	clean:add(State.on("*", function(view, old)
		if view.book ~= using or old.bookLevel ~= nil or old.ink ~= nil or old.bookFeed ~= nil or old.skills ~= nil or old.chapters ~= nil then
			draw(false)
		end
		if view.book ~= using then
			using = view.book
			if cards[using] then
				cards[using].beat()
			end
		end
		if view.bookLevel > level then
			level = view.bookLevel
			local model = spread.left:FindFirstChild("Model", true)
			if model then
				Motion.beat(model, 1.25)
			end
			Link.sound("ui.good")
		end
	end))
end

return Grimoire
