--!strict
-- The vessel of the Endless Library: torn pages fill it, then a knight climbs out. Left page: how full it is. Right
-- page: every knight with its chance, a column for each place and a row for each rarity.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Odds = require(Shared:WaitForChild("Rules"):WaitForChild("Odds"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Card = require(Parts.Card)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Plate = require(Parts.Plate)

local C = Theme.Color
local at = Fit.at
local CENTER = Enum.TextXAlignment.Center
local MIDDLE = Vector2.new(0.5, 0.5)
local PAGES = Config.Vessel.pages

local TIERS = { "rare", "uncommon", "common" } -- the rows, from the top

local Vessel = {}

-- a chance in words that fit on a card: 2.7%
local function chanceWords(share: number): string
	return Fmt.percent(math.floor(share * 1000 + 0.5) / 1000)
end

-- a glass jar with ink in it. share = how full
local function jar(parent: Frame, h: number, share: number): Frame
	local w = h * 0.72
	local box = Make.box(parent, at(0, w, 0, h), nil, { Name = "Jar" })
	local magic = Content.element.ink
	-- glass
	local body = Make.box(box, at(0, w, 0, h * 0.74), at(0, 0, 0, h * 0.26), { BackgroundColor3 = C.night, Name = "Glass" })
	Make.corner(body, h * 0.13)
	Make.stroke(body, C.goldPale, math.max(2, h * 0.02))
	-- ink, a little smaller than the glass so its round corners never show
	local gap = h * 0.035
	local room = Make.box(body, at(1, -2 * gap, 1, -2 * gap), at(0, gap, 0, gap), { Name = "Room" })
	local fill = Make.box(room, UDim2.fromScale(1, 0), UDim2.fromScale(0, 1), { AnchorPoint = Vector2.new(0, 1), BackgroundColor3 = magic.main, Name = "Ink" })
	Make.corner(fill, h * 0.1)
	Make.blend(fill, 90, C.white, C.white:Lerp(magic.deep, 0.7))
	Motion.over(fill, 0.8, { Size = UDim2.fromScale(1, math.max(0.12, share)) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0.2)
	local top = Make.box(fill, at(1, 0, 0, h * 0.045), nil, { BackgroundColor3 = magic.glow, Name = "Surface" })
	Make.round(top)
	for i, dot in { { 0.24, 0.5, 0.06 }, { 0.7, 0.36, 0.045 }, { 0.55, 0.74, 0.075 } } do
		local bubble = Make.box(room, at(0, h * dot[3], 0, h * dot[3]), UDim2.fromScale(dot[1], dot[2]), { AnchorPoint = MIDDLE, BackgroundColor3 = magic.glow, BackgroundTransparency = 0.45, Visible = dot[2] > 1 - share + 0.08 })
		Make.round(bubble)
		Motion.sway(bubble, 1.1 + i * 0.35, { Position = UDim2.fromScale(dot[1], dot[2] - 0.05) })
	end
	-- a streak of light on the glass
	local shine = Make.box(body, at(0, h * 0.035, 0.46, 0), at(0, h * 0.075, 0.2, 0), { BackgroundColor3 = C.white, BackgroundTransparency = 0.55 })
	Make.round(shine)
	-- neck, rim and cork
	local neck = Make.box(box, at(0, w * 0.5, 0, h * 0.13), at(0.5, 0, 0, h * 0.16), { AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = C.night })
	Make.stroke(neck, C.goldPale, math.max(2, h * 0.02))
	Make.corner(Make.box(box, at(0, w * 0.66, 0, h * 0.06), at(0.5, 0, 0, h * 0.115), { AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = C.gold, ZIndex = 2 }), 2)
	Make.corner(Make.box(box, at(0, w * 0.4, 0, h * 0.11), at(0.5, 0, 0, h * 0.01), { AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = C.goldDeep }), 3)
	Plate.gem(body, UDim2.fromScale(0.5, 0.5), h * 0.3, C.ink, { ZIndex = 3 })
	Plate.gem(body, UDim2.fromScale(0.5, 0.5), h * 0.26, C.gold, { ZIndex = 4 })
	Plate.gem(body, UDim2.fromScale(0.5, 0.5), h * 0.23, C.ink, { ZIndex = 5 })
	local sign = Icon.draw(body, "page", h * 0.12, C.parchment, C.ink)
	sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, UDim2.fromScale(0.5, 0.5), 6
	return box
end

local function left(page: Frame, spread: any)
	local view = Link.State.view
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local buttonH = if roomy then 66 else 48
	local textH = if roomy then 74 else 42
	local tall = h - buttonH - textH - (if roomy then 20 else 8)
	local panel = Plate.panel(page, at(0, w, 0, tall), at(0, pad, 0, pad), C.night)
	panel.ClipsDescendants = true
	Motion.turn(Plate.rays(panel, UDim2.fromScale(1.5, 1.8), UDim2.fromScale(-0.02, -0.4), Content.element.ink.glow, 0.36, 7), 70)
	Burst.motes(panel, Content.element.ink.glow, 8)
	local glass = jar(panel, math.min(tall * 0.86, w * 0.68), view.torn / PAGES)
	glass.AnchorPoint, glass.Position = MIDDLE, UDim2.fromScale(0.73, 0.5)
	Motion.sway(glass, 1.8, { Position = at(0.73, 0, 0.5, -4) })
	local big = if roomy then 74 else 46
	Page.loud(panel, "number", big, tostring(math.min(view.torn, 999)), C.goldPale, { Size = at(0.5, 0, 0, big), Position = at(0, 14, 0.42, -big / 2) })
	Page.loud(panel, "label", if roomy then 23 else 17, `of {PAGES} torn pages`, C.parchment, { Size = at(0.5, 0, 0, 24), Position = at(0, 15, 0.42, big / 2 - 2) })
	local letters = if roomy then 50 else 33
	Page.loud(panel, "title", letters, "The vessel", C.white, { Size = at(0.6, 0, 0, letters), Position = at(0, 12, 1, -letters - 8) })

	local open, full = Odds.canOpen(view), view.torn >= PAGES
	local words = if full then "It is full. A knight is already climbing up. One you have gains a star."
		else "Captains and wild beasts drop torn pages. Higher levels drop more."
	Make.text(page, "body", if roomy then 22 else 16, words, C.textOnPage, { Size = at(0, w, 0, textH), Position = at(0, pad, 0, pad + tall + (if roomy then 12 else 5)), TextWrapped = true })

	local size, spot = at(0, w, 0, buttonH), at(0, pad, 0, h + pad - buttonH)
	if full and open then
		Button.gold(page, "Open the vessel", size, spot, function()
			Link.call(Link.Actions, "openVessel")
		end, { text = if roomy then 31 else 23, sound = "ui.take" })
	else
		local short = if not open then "Beat your first wave" else `{PAGES - view.torn} pages to go`
		Button.enable(Button.ink(page, short, size, spot, function() end, { text = if roomy then 27 else 20, icon = if open then "page" else "lock" }), false)
	end
end

-- ───────────── right page: who can come out ─────────────
local function right(page: Frame, spread: any, clean: any, api: any, top: number)
	local view = Link.State.view
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local size, headH = if roomy then 25 else 18, if roomy then 50 else 44
	local share: { [string]: number }, by: { [string]: number } = {}, {}
	local count = 0
	for _, entry in Odds.allies(view) do
		local rarity = Content.knight[entry.id].rarity
		share[entry.id] = entry.units / Odds.Total
		by[rarity] = (by[rarity] or 0) + entry.units / Odds.Total
	end
	for _ in view.allies do
		count += 1
	end
	Make.text(page, "number", size, "A knight for your team", C.textOnPage, { Size = at(0, w, 0, size), Position = at(0, pad, 0, top + headH / 2 - size) })
	Make.text(page, "label", size * 0.86, `You have {count} of {#Content.openAreas * 3}`, Page.quiet, { Size = at(0, w, 0, size), Position = at(0, pad, 0, top + headH / 2 + 1) })
	Page.details(page, roomy, spread.color, top + headH / 2, w, function()
		api.open("chances", "library")
	end)

	local gap, sideW, signH = if roomy then 8 else 5, if roomy then 92 else 60, if roomy then 34 else 23
	local gridY = top + headH + (if roomy then 14 else 5)
	local across = #Content.openAreas
	local cw, ch = (w - sideW - gap * (across - 1)) / across, (h + pad - gridY - signH - gap * 2) / 3
	for row, tier in TIERS do
		local rarity = (Theme.Rarity :: any)[tier]
		local mid = gridY + signH + (row - 1) * (ch + gap) + ch / 2
		Make.text(page, "label", size * 0.84, rarity.name, Page.quiet, { Size = at(0, sideW, 0, size), Position = at(0, pad, 0, mid - size) })
		Make.text(page, "number", size, chanceWords(by[tier] or 0), rarity.color:Lerp(C.ink, 0.4), { Size = at(0, sideW, 0, size), Position = at(0, pad, 0, mid + 1) })
	end
	for column, area in Content.openAreas do
		local magic = Content.element[area.element]
		local x = pad + sideW + (column - 1) * (cw + gap)
		Page.sign(page, Icon.ofElement(magic.id), signH * 0.78, magic.main, at(0, x + cw / 2 - signH * 0.39, 0, gridY))
		for id, knight in Content.knight do
			local row = table.find(TIERS, knight.rarity)
			if knight.area == area.id and row then
				local own = view.allies[id]
				local card = Card.new(page, clean, {
					kind = "Knights", id = id, x = x, y = gridY + signH + (row - 1) * (ch + gap), w = cw, h = ch,
					magic = magic, met = share[id] ~= nil or own ~= nil, star = if own then own.star else nil, wait = 0.05 * (column + row), still = true,
				}, function()
					api.toast(if share[id] then `{knight.name}, {(Theme.Rarity :: any)[knight.rarity].name}` else `Waits in {area.name}`, "plain")
				end)
				if share[id] then
					local text = if roomy then 19 else 14
					Page.loud(card.box, "number", text, chanceWords(share[id]), C.white, { Size = at(1, 0, 0, text), Position = at(0, 0, 1, -text - 3), TextXAlignment = CENTER, ZIndex = 5 })
				end
			end
		end
	end
end

function Vessel.build(spread: any, clean: any, api: any)
	local State = Link.State
	if not State or not State.view then
		return
	end
	local inner = Clean.new()
	clean:add(function()
		inner:clean()
	end)
	local top = Page.tabs(spread.right, Page.bookTabs, "library", spread.w - 2 * Page.pad, spread.color, api.open)
	local function draw()
		inner:clean()
		left(inner:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Vessel" })), spread)
		right(inner:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Inside" })), spread, inner, api, top)
	end
	draw()
	clean:add(State.on("*", function(_, old)
		if old.torn ~= nil or old.allies ~= nil or old.areas ~= nil then
			draw()
		end
	end))
end

return Vessel
