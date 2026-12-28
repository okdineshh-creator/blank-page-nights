--!strict
-- The gifting menu. Only the owner of the game has it, and the server asks again for every gift (Systems/Gifts).
-- Left page: who gets it, somebody in this server or any Roblox username. Right page: what, in five chapters, and Send.
-- What you have chosen stays while the book is closed, so the same gift can go to several players one after the other.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = require(Shared:WaitForChild("Rules"):WaitForChild("Gifts"))
local Yard = require(Shared:WaitForChild("Rules"):WaitForChild("Yard"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Page = require(Parts.Page)
local Plate = require(Parts.Plate)

local C = Theme.Color
local at = Fit.at
local CENTER = Enum.TextXAlignment.Center
local MIDDLE = Vector2.new(0.5, 0.5)

local Gifts = {}

local TABS = { { id = "title", word = "Title" }, { id = "cape", word = "Cape" }, { id = "beast", word = "Beast" }, { id = "station", word = "Station" }, { id = "other", word = "Other" } }
local STEPS = { -10, -1, 1, 10 }
local others = Rules.others()

-- what is chosen right now
local now = {
	who = "", typed = "", tab = "title",
	title = "", tint = "gold", cloak = "crimson", trim = "gold", sign = "own",
	beast = Content.beasts[1].id, name = "", star = 0, beastLeaf = 1,
	station = Rules.stations()[1], level = 1,
	other = 1, amount = 1, leaf = 1,
}

type Area = { page: Frame, x: number, y: number, w: number, h: number, roomy: boolean, color: Color3, again: () -> () }

-- a line to type in
local function entry(parent: Instance, x: number, y: number, w: number, h: number, size: number, hint: string, text: string, name: string, fn: (string) -> ()): TextBox
	local plate = Plate.ink(parent, at(0, w, 0, h), at(0, x, 0, y), { alpha = 1, inset = 3, gem = 6, gems = false })
	local box = Make.new("TextBox", plate, {
		Size = at(1, -24, 1, 0), Position = at(0, 12, 0, 0), FontFace = Make.fonts.number, TextSize = Fit.px(size), TextColor3 = C.textOnInk, PlaceholderColor3 = C.textQuiet,
		PlaceholderText = hint, Text = text, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true, Name = name,
	})
	box:GetPropertyChangedSignal("Text"):Connect(function()
		fn(box.Text)
	end)
	return box
end

-- one of several things to choose from. The chosen one has the colour of the chapter
local function pick(a: Area, word: string, x: number, y: number, w: number, h: number, on: boolean, fn: () -> (), icon: string?, tint: Color3?)
	local size = math.min(if a.roomy then 23 else 16, (w - 14 - (if icon then h * 0.6 else 0)) / math.max(1, utf8.len(word) or #word) / 0.46)
	local b = Button.bare(a.page, at(0, w, 0, h), at(0, x, 0, y), fn)
	b.Name = if word ~= "" then word else icon or "Choice"
	local fill = if on then a.color else C.ink
	local panel = Plate.panel(b, UDim2.fromScale(1, 1), UDim2.new(), fill, if on then 2.4 else 1.4)
	local row = Make.box(panel, UDim2.fromScale(1, 1), nil, { Name = "Row", ZIndex = 2 })
	Make.list(row, true, 6, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	if icon then
		Icon.draw(row, icon, h * 0.5, if on then Make.over(fill) else tint or C.gold, fill)
	end
	Make.word(row, "number", size, word, if on then Make.over(fill) else C.textOnInk)
end

-- a row of colours as stones
local function paints(a: Area, words: string, y: number, h: number, chosen: string, fn: (string) -> ())
	local label = if a.roomy then 22 else 15
	Make.text(a.page, "label", label, `{words}: {Rules.color[chosen].word}`, C.textOnPage, { Size = at(0, a.w, 0, label + 2), Position = at(0, a.x, 0, y) })
	local each, high = a.w / #Rules.colors, h - label - 4
	local size = math.min(each * 0.94, high) * 0.92
	for i, paint in Rules.colors do
		local b = Button.bare(a.page, at(0, each, 0, high), at(0, a.x + (i - 1) * each, 0, y + label + 4), function()
			fn(paint.id)
		end)
		b.Name = `{words} {paint.word}`
		local middle = UDim2.fromScale(0.5, 0.5)
		local on = paint.id == chosen
		Plate.gem(b, middle, size, if on then C.gold else C.ink)
		Plate.gem(b, middle, size * (if on then 0.72 else 0.8), paint.color, { ZIndex = 2 })
	end
end

local chapters: { [string]: (Area) -> () } = {}

function chapters.title(a: Area)
	local boxH, gap = if a.roomy then 62 else 40, if a.roomy then 18 else 7
	local rowH = if a.roomy then 84 else 52
	local show: TextLabel
	local function look()
		show.Text = if now.title == "" then "Their title" else now.title
		show.TextColor3 = Rules.color[now.tint].color
	end
	entry(a.page, a.x, a.y, a.w, boxH, if a.roomy then 26 else 19, "Type any title", now.title, "Title", function(text)
		now.title = text
		look()
	end)
	local y = a.y + boxH + gap
	paints(a, "Colour", y, rowH, now.tint, function(id)
		now.tint = id
		a.again()
	end)
	y += rowH + gap
	-- how it looks above the head
	local rest = a.y + a.h - y
	local panel = Plate.panel(a.page, at(0, a.w, 0, rest), at(0, a.x, 0, y), C.night)
	local tint = Rules.color[now.tint].color
	show = Make.text(panel, "title", if a.roomy then 34 else 23, "", tint, { Size = UDim2.fromScale(1, 0.56), TextXAlignment = CENTER, TextTruncate = Enum.TextTruncate.AtEnd, Name = "Shown" })
	Make.outline(show, if Make.over(tint) == C.ink then C.ink else C.pageWhite, 2)
	Make.text(panel, "label", if a.roomy then 20 else 14, "Above the head and in the chat. Leave it empty to take a title away", C.textQuiet, { Size = at(1, -16, 0.44, 0), Position = at(0, 8, 0.52, 0), TextXAlignment = CENTER, TextWrapped = true })
	look()
end

function chapters.cape(a: Area)
	local gap = if a.roomy then 14 else 5
	local rowH, signH = if a.roomy then 84 else 44, if a.roomy then 54 else 34
	paints(a, "Cloth", a.y, rowH, if now.cloak == "" then "ink" else now.cloak, function(id)
		now.cloak = id
		a.again()
	end)
	local y = a.y + rowH + gap
	paints(a, "Edges and sign", y, rowH, now.trim, function(id)
		now.trim = id
		a.again()
	end)
	y += rowH + gap
	local each = (a.w - 4 * 6) / 5
	for i, sign in Rules.signs do
		pick(a, if sign == "own" then "Clan" else "", a.x + (i - 1) * (each + 6), y, each, signH, now.sign == sign, function()
			now.sign = sign
			a.again()
		end, if sign == "own" then nil else sign)
	end
	y += signH + gap
	-- the cape from behind, and a way back to the usual one
	local rest = a.y + a.h - y
	local cloth, edge = Rules.color[now.cloak].color, Rules.color[now.trim].color
	local wide = math.min(rest * 1.5, a.w * 0.46)
	local piece = Plate.panel(a.page, at(0, wide, 0, rest), at(0, a.x, 0, y), edge)
	piece.Name = "Shown"
	local inner = Make.box(piece, at(1, -12, 1, -10), at(0, 6, 0, 4), { BackgroundColor3 = cloth })
	if now.sign ~= "own" then
		local sign = Icon.draw(inner, now.sign, rest * 0.6, edge, cloth, C.pageWhite)
		sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.5)
	else
		Make.text(inner, "label", if a.roomy then 20 else 14, "Their clan's sign", edge, { TextXAlignment = CENTER, TextWrapped = true })
	end
	local backH = math.min(rest, if a.roomy then 54 else 36)
	Button.ink(a.page, "Take cape away", at(0, a.w - wide - 10, 0, backH), at(0, a.x + wide + 10, 0, y + (rest - backH) / 2), function()
		Gifts.send({ kind = "cape" })
	end, { text = if a.roomy then 21 else 15 })
end

-- names in a grid with a leaf to turn. Returns nothing: fn hears which one
local function shelf(a: Area, count: number, leaf: number, across: number, h: number, turn: (number) -> (), draw: (i: number, x: number, y: number, w: number, h: number) -> ())
	local rowH, gap, foot = if a.roomy then 48 else 31, if a.roomy then 8 else 5, if a.roomy then 44 else 33
	local rows = math.max(1, math.floor((h - foot) / (rowH + gap)))
	local each = rows * across
	local leaves = math.ceil(count / each)
	leaf = math.clamp(leaf, 1, leaves)
	local cw = (a.w - gap * (across - 1)) / across
	for i = (leaf - 1) * each + 1, math.min(count, leaf * each) do
		local n = i - (leaf - 1) * each - 1
		draw(i, a.x + n % across * (cw + gap), a.y + n // across * (rowH + gap), cw, rowH)
	end
	Page.turner(a.page, `{leaf} of {leaves}`, a.x + a.w * 0.2, a.y + rows * (rowH + gap), a.w * 0.6, foot - 2, a.color, leaf > 1, leaf < leaves, function(way)
		turn(leaf + way)
	end)
end

function chapters.beast(a: Area)
	local boxH, gap = if a.roomy then 56 else 36, if a.roomy then 10 else 5
	shelf(a, #Content.beasts, now.beastLeaf, 3, a.h - boxH - gap, function(leaf)
		now.beastLeaf = leaf
		a.again()
	end, function(i, x, y, w, h)
		local beast = Content.beasts[i]
		pick(a, beast.name, x, y, w, h, now.beast == beast.id, function()
			now.beast = beast.id
			a.again()
		end)
	end)
	-- a name of its own, and how close the two are from the start
	local y = a.y + a.h - boxH
	local half = a.w * 0.46
	entry(a.page, a.x, y, half, boxH, if a.roomy then 22 else 15, "Its own name", now.name, "Name", function(text)
		now.name = text
	end)
	local each = (a.w - half) / (Config.Beast.maxStar + 1) - 5
	for star = 0, Config.Beast.maxStar do
		pick(a, if star == 0 then "New" else "", a.x + half + 5 + star * (each + 5), y, each, boxH, now.star == star, function()
			now.star = star
			a.again()
		end, if star == 0 then nil else Page.bondSigns[star])
	end
end

function chapters.station(a: Area)
	local gap = if a.roomy then 14 else 6
	local rowH = if a.roomy then 74 else 46
	local list = Rules.stations()
	local each = (a.w - gap) / 2
	for i, id in list do
		local paid = Yard.paid[i]
		pick(a, `x{Fmt.number(Yard.top(now.level) * paid.by)}`, a.x + (i - 1) % 2 * (each + gap), a.y + (i - 1) // 2 * (rowH + gap), each, rowH, now.station == id, function()
			now.station = id
			a.again()
		end, "power")
	end
	local y = a.y + 2 * (rowH + gap)
	-- the level: big in the middle, steps on both sides
	local stepW, high = a.w * 0.16, if a.roomy then 66 else 44
	for i, by in STEPS do
		local x = if i <= 2 then a.x + (i - 1) * (stepW + 6) else a.x + a.w - (5 - i) * stepW - (4 - i) * 6
		Button.color(a.page, if by > 0 then `+{by}` else tostring(by), at(0, stepW, 0, high), at(0, x, 0, y), a.color, function()
			now.level = math.clamp(now.level + by, 1, Rules.topLevel)
			a.again()
		end, { text = if a.roomy then 24 else 17 }).Name = `Level {by}`
	end
	Make.text(a.page, "title", if a.roomy then 32 else 21, `Level {now.level}`, C.textOnPage, { Size = at(0, a.w, 0, high), Position = at(0, a.x, 0, y), TextXAlignment = CENTER, Name = "Level" })
	y += high + gap
	Make.text(a.page, "label", if a.roomy then 21 else 15, "Theirs forever. Opens when they reach the level", Page.quiet, { Size = at(0, a.w, 0, a.y + a.h - y), Position = at(0, a.x, 0, y), TextWrapped = true, TextXAlignment = CENTER, TextYAlignment = Enum.TextYAlignment.Top })
end

function chapters.other(a: Area)
	local rowH, gap = if a.roomy then 54 else 36, if a.roomy then 10 else 6
	shelf(a, #others, now.leaf, 2, a.h - rowH - gap, function(leaf)
		now.leaf = leaf
		a.again()
	end, function(i, x, y, w, h)
		local thing = others[i]
		pick(a, thing.name, x, y, w, h, now.other == i, function()
			now.other, now.amount = i, 1
			a.again()
		end, thing.icon, thing.color:Lerp(C.white, 0.25))
	end)
	-- how many of it
	local y = a.y + a.h - rowH
	local amounts = Rules.amounts[others[now.other].kind]
	if not amounts then
		Make.text(a.page, "label", if a.roomy then 21 else 15, "Exactly what the shop or the altar gives", Page.quiet, { Size = at(0, a.w, 0, rowH), Position = at(0, a.x, 0, y), TextXAlignment = CENTER })
		return
	end
	local each = (a.w - 3 * gap) / #amounts
	for i, n in amounts do
		pick(a, Fmt.number(n), a.x + (i - 1) * (each + gap), y, each, rowH, now.amount == i, function()
			now.amount = i
			a.again()
		end)
	end
end

type Want = { kind: string, words: string?, thing: string?, n: number?, a: string?, b: string?, c: string? }

local function want(): Want
	if now.tab == "title" then
		return { kind = "title", words = now.title, a = now.tint }
	elseif now.tab == "cape" then
		return { kind = "cape", a = now.cloak, b = now.trim, c = now.sign }
	elseif now.tab == "beast" then
		return { kind = "beast", thing = now.beast, words = now.name, n = now.star }
	elseif now.tab == "station" then
		return { kind = "station", thing = now.station, n = now.level }
	end
	local thing = others[now.other]
	local amounts = Rules.amounts[thing.kind]
	return { kind = thing.kind, thing = thing.id, n = if amounts then amounts[now.amount] else 1 }
end

function Gifts.send(gift: Want)
	local typed = string.gsub(now.typed, "%s", "")
	local who = if typed ~= "" then typed else now.who
	if who == "" then
		Link.call(Link.Actions, "toast", "Choose a player first", "bad")
		return
	end
	-- the server checks all of it again. This only says at once what is wrong
	local good, wrong = Rules.make("", gift.kind, gift.words, gift.thing, gift.n, gift.a, gift.b, gift.c)
	if not good then
		Link.call(Link.Actions, "toast", wrong or "Choose a gift", "bad")
		return
	end
	Link.call(Link.Actions, "ask", "Gift", who, good.kind, good.words, good.thing, good.n, good.a, good.b, good.c)
end

-- everybody in this server, and a line for any other name
local function people(page: Frame, spread: any, again: () -> ())
	local pad, roomy = Page.pad, spread.roomy
	local w = spread.w - 2 * pad
	local y = pad + (if spread.clear > 0 then 26 else 0)
	local title, small = if roomy then 48 else 28, if roomy then 21 else 15
	Page.title(page, "Give a gift", pad, y, title, w)
	y += title + (if roomy then 10 else 3)
	if roomy then
		Make.text(page, "label", small, "Only you have this page. Who gets it?", Page.quiet, { Size = at(0, w, 0, small + 2), Position = at(0, pad, 0, y) })
		y += small + 16
	else
		y += 4
	end
	local boxH = if roomy then 62 else 40
	local list = Players:GetPlayers()
	table.sort(list, function(a, b)
		return string.lower(a.DisplayName) < string.lower(b.DisplayName)
	end)
	local gap = if roomy then 10 else 5
	local rows = math.max(5, math.ceil(#list / 2)) -- ten in a server
	local rowH = math.min(if roomy then 62 else 40, (spread.h - pad - y - boxH - small - 3 * gap) / rows - gap)
	local cw = (w - gap) / 2
	local a: Area = { page = page, x = pad, y = y, w = w, h = 0, roomy = roomy, color = spread.color, again = again }
	for i, player in list do
		local id = `#{player.UserId}`
		pick(a, if player == Players.LocalPlayer then `{player.DisplayName} (you)` else player.DisplayName, pad + (i - 1) % 2 * (cw + gap), y + (i - 1) // 2 * (rowH + gap), cw, rowH, now.who == id and now.typed == "", function()
			now.who, now.typed = id, ""
			again()
		end)
	end
	y = spread.h - pad - boxH
	Make.text(page, "label", small, "Somebody else, even if they are offline", Page.quiet, { Size = at(0, w, 0, small + 2), Position = at(0, pad, 0, y - small - gap) })
	local box = entry(page, pad, y, w, boxH, if roomy then 26 else 19, "Roblox username", now.typed, "Username", function(text)
		now.typed = text
	end)
	box.FocusLost:Connect(function()
		task.delay(0.35, function() -- the choice above fades, but not under a finger that is just pressing it
			if box.Parent then
				again()
			end
		end)
	end)
end

function Gifts.build(spread: any, clean: any, api: any, detail: any)
	if chapters[detail] then
		now.tab = detail
	end
	local pad, roomy = Page.pad, spread.roomy
	local w = spread.w - 2 * pad
	local top = Page.tabs(spread.right, Page.more(), "gifts", w, spread.color, api.open)
	local left, right = Clean.new(), Clean.new()
	clean:add(function()
		left:clean()
		right:clean()
	end)
	local function who()
		left:clean()
		people(left:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Who" })), spread, who)
	end
	local function what()
		right:clean()
		local page = right:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "What" }))
		local gap = if roomy then 14 else 6
		local tabH, sendH = if roomy then 46 else 32, if roomy then 66 else 44
		local each = (w - 4 * 5) / #TABS
		local a: Area = { page = page, x = pad, y = top + tabH + gap, w = w, h = spread.h - pad - sendH - gap - (top + tabH + gap), roomy = roomy, color = spread.color, again = what }
		for i, tab in TABS do
			pick(a, tab.word, pad + (i - 1) * (each + 5), top, each, tabH, now.tab == tab.id, function()
				now.tab = tab.id
				what()
			end)
		end
		chapters[now.tab](a)
		Button.gold(page, "Send gift", at(0, w, 0, sendH), at(0, pad, 0, spread.h - pad - sendH), function()
			Gifts.send(want())
		end, { text = if roomy then 30 else 22, icon = "gift" }).Name = "Send"
	end
	who()
	what()
	clean:add(Players.PlayerAdded:Connect(who))
	clean:add(Players.PlayerRemoving:Connect(function(player)
		if now.who == `#{player.UserId}` then
			now.who = ""
		end
		task.defer(who)
	end))
end

return Gifts
