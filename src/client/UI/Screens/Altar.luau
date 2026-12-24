--!strict
-- The altar: ink for books. The chances and the "sure by" counters stand right beside the buttons.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Odds = require(Shared:WaitForChild("Rules"):WaitForChild("Odds"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Bar = require(Parts.Bar)
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Plate = require(Parts.Plate)
local Show = require(Parts.Show)

local C = Theme.Color
local at = Fit.at
local MIDDLE = Vector2.new(0.5, 0.5)
local RIGHT = Enum.TextXAlignment.Right

-- what the altar holds, the worst first. The grimoire of a devil only ever comes with it
local BOOKS: { any } = {}
for _, book in Content.books :: { any } do
	if not book.withBeast then
		table.insert(BOOKS, book)
	end
end

local Altar = {}

-- the three best books float over the stone, dark while you do not have them
local function scene(page: Frame, clean: any, x: number, y: number, w: number, h: number, roomy: boolean)
	local view = Link.State.view
	local panel = Plate.panel(page, at(0, w, 0, h), at(0, x, 0, y), C.night)
	panel.ClipsDescendants = true
	Motion.turn(Plate.rays(panel, UDim2.fromScale(1.4, 1.8), UDim2.fromScale(-0.2, -0.56), C.gold, 0.34, 8), 80)
	Burst.motes(panel, C.goldPale, 9)
	for i, spot in { { 0.5, 0.36, 0.78 }, { 0.2, 0.42, 0.56 }, { 0.8, 0.42, 0.56 } } do
		local book = BOOKS[#BOOKS + 1 - i]
		local size = h * spot[3]
		local box = Make.box(panel, at(0, size, 0, size), UDim2.fromScale(spot[1], spot[2]), { AnchorPoint = MIDDLE, ZIndex = if i == 1 then 2 else 1 })
		local owned = view.books[book.id] ~= nil
		local magic = Content.element[book.element]
		if not owned then
			local sign = Icon.draw(box, Icon.ofElement(book.element), size * 0.5, C.night:Lerp(magic.main, 0.45), C.night)
			sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.5)
		end
		clean:add(Show.model(box, "Grimoires", book.id, UDim2.fromScale(1, 1), UDim2.new(), { dark = not owned, fade = 0.15, wait = 0.06 * i }))
		Motion.sway(box, 1.4 + i * 0.25, { Position = UDim2.fromScale(spot[1], spot[2] - 0.035) })
	end
	local shade = Make.box(panel, UDim2.fromScale(1, 0.6), UDim2.fromScale(0, 0.4), { BackgroundColor3 = C.ink, ZIndex = 3 })
	Make.fade(shade, 90, { 0, 0, 1, 0.86 })
	local letters = if roomy then 54 else 35
	Page.loud(panel, "title", letters, "The altar", C.white, { Size = at(1, -20, 0, letters), Position = at(0, 11, 1, -letters - (if roomy then 31 else 22)), ZIndex = 4 })
	Page.loud(panel, "label", if roomy then 21 else 16, "Ink in, a grimoire out", C.goldPale, { Size = at(1, -20, 0, 24), Position = at(0, 12, 1, if roomy then -33 else -25), ZIndex = 4 })
end

local function left(page: Frame, spread: any, clean: any)
	local view = Link.State.view
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local buttonH = if roomy then 74 else 50
	local rowH = if roomy then 40 else 25
	local tall = h - buttonH - 3 * rowH - (if roomy then 34 else 16)
	scene(page, clean, pad, pad, w, tall, roomy)

	-- how far the sure ones are
	local y = pad + tall + (if roomy then 16 else 8)
	local size = if roomy then 21 else 17
	for i, tier in { "epic", "legendary", "mythic" } do
		local rarity = (Theme.Rarity :: any)[tier]
		local sure = Config.Altar.sure[tier]
		local done = view.bookPity[tier] or 0
		local mid = y + (i - 0.5) * rowH
		Plate.gem(page, at(0, pad + 9, 0, mid), if roomy then 17 else 14, C.ink)
		Plate.gem(page, at(0, pad + 9, 0, mid), if roomy then 12 else 9.5, rarity.color, { ZIndex = 2 })
		Make.text(page, "number", size, `{rarity.name} for sure`, C.textOnPage, { Size = at(0, w * 0.5, 0, size), Position = at(0, pad + 24, 0, mid - size / 2) })
		local bar = Bar.new(page, w * 0.3, if roomy then 13 else 10, at(0, pad + w * 0.5, 0, mid - (if roomy then 6.5 else 5)), { color = rarity.color, border = 1.4 })
		bar:set(0, true)
		bar:set(done / sure)
		Make.text(page, "label", size, `in {sure - done}`, Page.quiet, { Size = at(0, w * 0.2, 0, size), Position = at(0, pad + w * 0.8, 0, mid - size / 2), TextXAlignment = RIGHT })
	end

	-- one roll or ten
	local gap = 8
	local cw = (w - gap) / 2
	local top = h + pad - buttonH
	for i, times in { 1, 10 } do
		local price = view.rollPrice * times
		local size2, spot = at(0, cw, 0, buttonH), at(0, pad + (i - 1) * (cw + gap), 0, top)
		local words = `Roll {times}`
		local press = function()
			if Link.State.view.ink >= Link.State.view.rollPrice * times then
				Link.call(Link.Actions, "rollBook", times)
			end
		end
		local text = if roomy then 29 else 21
		local back = if times == 10 then C.gold else spread.color
		local b = if times == 10 then Button.gold(page, "", size2, spot, press, { sound = "ui.take" }) else Button.color(page, "", size2, spot, back, press, { sound = "ui.take" })
		local face, color = b:FindFirstChild("Paint", true) :: Frame, Make.over(back)
		Make.text(face, "number", text, words, color, { Size = at(1, 0, 0, text), Position = at(0, 0, 0.5, -text), TextXAlignment = Enum.TextXAlignment.Center, Name = "Words" })
		local row = Make.box(face, at(1, 0, 0, text), at(0, 0, 0.5, 1))
		Make.list(row, true, 4, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
		Icon.draw(row, "ink", text * 0.72, color, back)
		Make.word(row, "label", text * 0.84, Fmt.number(price), color, { Name = "Words" })
		if view.ink < price then
			Button.enable(b, false)
		end
	end
end

local function chances(page: Frame, spread: any, api: any, top: number)
	local view = Link.State.view
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local luck = view.boosts and view.boosts.luck or 0
	local foot = if roomy then 58 else 44
	local rowH = (h + pad - top - foot) / 6
	local size = if roomy then 25 else 18
	for i, entry in Odds.altar(luck) do
		local rarity = (Theme.Rarity :: any)[entry.id]
		local y = top + (i - 1) * rowH
		local total, found = 0, 0
		for _, book in BOOKS do
			if book.rarity == entry.id then
				total += 1
				found += if view.books[book.id] then 1 else 0
			end
		end
		if i > 1 then
			Make.box(page, at(0, w, 0, 1), at(0, pad, 0, y), { BackgroundColor3 = C.goldDeep, BackgroundTransparency = 0.6 })
		end
		local mid = y + rowH / 2
		Page.ribbon(page, rarity.name, rarity.color, pad, mid, size, w * 0.35, 0.05 * i)
		Make.text(page, "label", size * 0.92, `{found} of {total} yours`, Page.quiet, { Size = at(0, w * 0.34, 0, size), Position = at(0, pad + w * 0.45, 0, mid - size / 2) })
		Make.text(page, "number", size, Fmt.percent(entry.units / Odds.Total), C.textOnPage, { Size = at(0, w * 0.26, 0, size), Position = at(0, pad + w * 0.74, 0, mid - size / 2), TextXAlignment = RIGHT })
	end
	local line = if luck > 0 then `Your luck, {Fmt.percent(luck)}, is counted in` else "For one roll"
	Make.text(page, "label", if roomy then 21 else 17, line, Page.quiet, { Size = at(0, w * 0.7, 0, foot), Position = at(0, pad, 0, h + pad - foot + 4) })
	Page.details(page, roomy, spread.color, h + pad - foot / 2 + 4, w, function()
		api.open("chances", "altar")
	end)
end

function Altar.build(spread: any, clean: any, api: any)
	local State = Link.State
	if not State or not State.view then
		return
	end
	local inner = Clean.new()
	clean:add(function()
		inner:clean()
	end)
	local top = Page.tabs(spread.right, Page.bookTabs, "altar", spread.w - 2 * Page.pad, spread.color, api.open)
	local function draw()
		inner:clean()
		left(inner:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Altar" })), spread, inner)
		chances(inner:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Chances" })), spread, api, top)
	end
	draw()
	clean:add(State.on("*", function(_, old)
		if old.ink ~= nil or old.books ~= nil or old.bookPity ~= nil or old.rollPrice ~= nil then
			draw()
		end
	end))
end

return Altar
