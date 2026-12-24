--!strict
-- Your grimoire. Left page: the book itself, its level and the way to the next one.
-- Right page: its four spells, and every book there is. Tap one to look at it, once it is yours you can use it.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Economy = require(Shared:WaitForChild("Rules"):WaitForChild("Economy"))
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
local Show = require(Parts.Show)
local Words = require(Parts.Words)

local C = Theme.Color
local at = Fit.at
local MIDDLE = Vector2.new(0.5, 0.5)
local MAX = Config.Book.maxLevel

local Grimoire = {}

-- where a book comes from, in a few words
local function source(book: any): string
	if book.starter then
		return "Found at the altar"
	end
	for _, boss in Content.boss do
		if boss.book == book.id then
			return `{boss.name} or the altar`
		end
	end
	return "Only at the altar"
end

-- ───────────── left page: the book ─────────────
-- a line of ink with a stone at every level that gives a new cover
local function track(page: Frame, x: number, y: number, w: number, level: number, color: Color3): Frame
	local line = Make.box(page, at(0, w, 0, 5), at(0, x, 0, y), { BackgroundColor3 = C.ink, Name = "Track" })
	local fill = Make.box(line, UDim2.new(0, 0, 1, -2), UDim2.fromOffset(0, 1), { BackgroundColor3 = color })
	Motion.to(fill, "big", { Size = UDim2.new((level - 1) / (MAX - 1), 0, 1, -2) })
	for _, stop in Config.Book.lookLevels do
		local spot = UDim2.fromScale((stop - 1) / (MAX - 1), 0.5)
		Plate.gem(line, spot, 20, C.ink, { ZIndex = 2 })
		Plate.gem(line, spot, 14, if level >= stop then C.gold else C.oldPage, { ZIndex = 3 })
	end
	return line
end

local function cover(page: Frame, spread: any, clean: any, book: any)
	local view = Link.State.view
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local magic = Content.element[book.element]
	local mine, using = view.books[book.id] ~= nil, view.book == book.id
	local buttonH = if roomy then 64 else 47
	local rowH = if roomy then 104 else 66
	local tall = h - buttonH - rowH - (if roomy then 14 else 6)

	local panel = Plate.panel(page, at(0, w, 0, tall), at(0, pad, 0, pad), magic.deep)
	panel.ClipsDescendants = true
	Plate.rays(panel, UDim2.fromScale(1.4, 1.6), UDim2.fromScale(-0.2, -0.42), magic.main, 0.36, 7)
	local sign = Icon.draw(panel, Icon.ofElement(book.element), tall * 0.8, magic.deep:Lerp(magic.main, 0.6), magic.deep, magic.deep:Lerp(magic.main, 0.3))
	sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.38)
	local model = Make.box(panel, at(0, tall * 1.06, 1, 0), at(0.5, 0, 0.44, 0), { AnchorPoint = MIDDLE, Name = "Model" })
	clean:add(Show.model(model, "Grimoires", book.id, UDim2.fromScale(1, 1), UDim2.new(), { tier = if mine then Show.tier(view.bookLevel) else 0, dark = not mine, fade = 0.12 }))
	Motion.sway(model, 1.7, { Position = at(0.5, 0, 0.44, -5) })
	local shade = Make.box(panel, UDim2.fromScale(1, 0.5), UDim2.fromScale(0, 0.5), { BackgroundColor3 = C.ink, ZIndex = 2 })
	Make.fade(shade, 90, { 0, 0, 1, 0.8 })
	local letters = if roomy then 54 else 35
	Page.loud(panel, "title", letters, book.name, C.white, { Size = at(1, -20, 0, letters), Position = at(0, 11, 1, -letters - (if roomy then 31 else 23)), ZIndex = 3 })
	Page.loud(panel, "label", if roomy then 21 else 16, if mine then book.about else source(book), C.goldPale, { Size = at(1, -20, 0, 24), Position = at(0, 12, 1, if roomy then -33 else -26), ZIndex = 3 })
	local rarity = (Theme.Rarity :: any)[book.rarity]
	local size = if roomy then 21 else 16
	local wide = #rarity.name * size * 0.42 + size * 0.7
	Page.chip(panel, rarity.name, rarity.color, at(1, -wide / 2 - size, 0, size * 1.1), size, wide, { ZIndex = 3 })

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
	Make.text(page, "label", if roomy then 20 else 15, if nextLook then `New cover at level {nextLook}` else "Every cover is yours", C.goldDeep, { Size = at(0, w * 0.6, 0, 20), Position = at(0, pad + w * 0.4, 0, y + big * 0.28), TextXAlignment = Enum.TextXAlignment.Right })
	track(page, pad + 8, y + big + (if roomy then 18 else 11), w - 18, level, magic.main)
	if roomy then
		local need = Economy.feedNeed(level)
		Make.text(page, "label", 18, if level >= MAX then "Nothing left to learn" else `Doubles help too: {Fmt.number(view.bookFeed)} of {Fmt.number(need)}`, C.goldDeep, { Size = at(0, w, 0, 20), Position = at(0, pad, 0, y + big + 34) })
	end

	local spot, box = at(0, pad, 0, h + pad - buttonH), at(0, w, 0, buttonH)
	local text = if roomy then 30 else 22
	if not mine then
		Button.enable(Button.ink(page, "Not yours yet", box, spot, function() end, { text = text * 0.85, icon = "lock" }), false)
	elseif not using then
		Button.gold(page, "Use this book", box, spot, function()
			Link.call(Link.Actions, "equipBook", book.id)
		end, { text = text, sound = "ui.take" })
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
local function spells(page: Frame, roomy: boolean, x: number, y: number, w: number, h: number, book: any)
	local magic = Content.element[book.element]
	local set: any = Content.spellsOf(book.id)
	local level = Link.State.view.level
	local gap = if roomy then 10 else 6
	local cw, ch = (w - gap) / 2, (h - gap) / 2
	for i, slot in SLOTS do
		local attack = set[slot]
		local open = level >= ((Config.Skill :: any)[slot] or 1)
		local cell = Make.box(page, at(0, cw, 0, ch), at(0, x + (i - 1) % 2 * (cw + gap), 0, y + (i - 1) // 2 * (ch + gap)), { Name = slot })
		local well = Make.box(cell, at(0, ch, 0, ch), nil, { BackgroundColor3 = C.ink })
		Make.round(well)
		Make.stroke(well, if slot == "burst" then C.gold else magic.main, if roomy then 2.4 else 1.8)
		local sign = Icon.draw(well, if open then Icon.ofAttack(attack) else "lock", ch * 0.62, if open then magic.light else C.textQuiet, C.ink, C.white)
		sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.5)
		local size = if roomy then 23 else 17
		Make.text(cell, "number", size, attack.name, C.textOnPage, { Size = at(1, -ch - 6, 0, size), Position = at(0, ch + 6, 0.5, -size), TextTruncate = Enum.TextTruncate.AtEnd })
		Make.text(cell, "label", size * 0.82, if open then Words.shape(attack) else `Opens at level {(Config.Skill :: any)[slot]}`, C.goldDeep, { Size = at(1, -ch - 6, 0, size), Position = at(0, ch + 6, 0.5, 1), TextTruncate = Enum.TextTruncate.AtEnd })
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
	local top = Page.tabs(right, Page.bookTabs, "book", w, api.open)
	local spellH = if roomy then 128 else 88
	local cards: { [string]: Card.Card } = {}
	local spellBox: Frame? = nil

	local function draw(again: boolean)
		inner:clean()
		local book = Content.book[chosen]
		local page = inner:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Cover" }))
		cover(page, spread, inner, book)
		if again then
			page.Position = at(0, 0, 0, 7)
			Motion.to(page, "normal", { Position = UDim2.new() })
		end
		spellBox = inner:add(Make.box(right, UDim2.fromScale(1, 1), nil, { Name = "Spells" }))
		spells(spellBox :: Frame, roomy, pad, top, w, spellH, book)
		for id, card in cards do
			card.on(id == chosen)
		end
	end

	-- every book, five in a row
	local listY = top + spellH + (if roomy then 18 else 8)
	local count = 0
	for _ in State.view.books do
		count += 1
	end
	Page.label(right, `Your books, {count} of {#Content.books}`, pad + 1, listY, w, if roomy then { TextSize = Fit.px(20) } else nil)
	local gridY = listY + (if roomy then 26 else 18)
	local gap = if roomy then 9 else 6
	local rows = math.ceil(#Content.books / 5)
	local cw, ch = (w - 4 * gap) / 5, (h + pad - gridY - gap * (rows - 1)) / rows
	for i, book in Content.books do
		local owned = State.view.books[book.id]
		local card = Card.new(right, clean, {
			kind = "Grimoires", id = book.id, x = pad + (i - 1) % 5 * (cw + gap), y = gridY + (i - 1) // 5 * (ch + gap), w = cw, h = ch,
			magic = Content.element[book.element], rarity = book.rarity, met = owned ~= nil, wait = 0.15 + 0.03 * i, still = true, tier = if owned then Show.tier(State.view.bookLevel) else 0,
		}, function()
			if chosen ~= book.id then
				chosen = book.id
				draw(true)
			end
		end)
		cards[book.id] = card
		if State.view.book == book.id then
			local mark = Plate.gem(card.box, at(1, -2, 0, 2), if roomy then 18 else 14, C.gold, { ZIndex = 6, Name = "InUse" })
			Make.stroke(mark, C.ink, 1.6)
		end
	end
	draw(false)

	local level, using = State.view.bookLevel, State.view.book
	clean:add(State.on("*", function(view, old)
		if view.book ~= using then
			using = view.book
			for id, card in cards do
				local mark = card.box:FindFirstChild("InUse")
				if mark then
					mark:Destroy()
				end
				if id == using then
					Make.stroke(Plate.gem(card.box, at(1, -2, 0, 2), if roomy then 18 else 14, C.gold, { ZIndex = 6, Name = "InUse" }), C.ink, 1.6)
					card.beat()
				end
			end
			draw(false)
		elseif old.bookLevel ~= nil or old.ink ~= nil or old.bookFeed ~= nil or old.level ~= nil then
			draw(false)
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
