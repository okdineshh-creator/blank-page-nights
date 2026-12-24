--!strict
-- The vessel of the Endless Library: torn pages fill it, then something climbs out. Shows how full it is, what can
-- come out with its chance, and when a beast is certain.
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
local RIGHT = Enum.TextXAlignment.Right
local MIDDLE = Vector2.new(0.5, 0.5)
local PAGES = Config.Vessel.pages

local Chances = require(script.Parent.Chances)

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

	local met = #Odds.beastPool(view) > 0
	local full = view.torn >= PAGES
	local words = if not met then "A wild beast hides after the captain of Paperwood. Beat one, then the vessel can call it."
		elseif full then "It is full. Something in the library is already looking up."
		else "Captains drop torn pages from Paperwood on. Wild beasts drop three or more."
	Make.text(page, "body", if roomy then 22 else 16, words, C.textOnPage, { Size = at(0, w, 0, textH), Position = at(0, pad, 0, pad + tall + (if roomy then 12 else 5)), TextWrapped = true })

	local size, spot = at(0, w, 0, buttonH), at(0, pad, 0, h + pad - buttonH)
	if full and met then
		Button.gold(page, "Open the vessel", size, spot, function()
			Link.call(Link.Actions, "openVessel")
		end, { text = if roomy then 31 else 23, sound = "ui.take" })
	else
		local short = if not met then "Beat a wild beast first" else `{PAGES - view.torn} pages to go`
		Button.enable(Button.ink(page, short, size, spot, function() end, { text = if roomy then 27 else 20, icon = if met then "page" else "lock" }), false)
	end
end

-- ───────────── right page: what can come out ─────────────
local function right(page: Frame, spread: any, clean: any, api: any, top: number)
	local view = Link.State.view
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local pool = Odds.beastPool(view)
	local sure, chance = Odds.beastSure(view), Chances.beast(view)
	local size = if roomy then 25 else 18

	Make.text(page, "number", size, `A beast, {Fmt.percent(chance)}`, C.textOnPage, { Size = at(0, w * 0.5, 0, size), Position = at(0, pad, 0, top) })
	Make.text(page, "label", size * 0.86, if #pool == 0 then "" elseif chance >= 1 then "Certain this time" elseif sure == 1 then "Certain next time" else `Certain by vessel {sure}`, Page.quiet, { Size = at(0, w * 0.5, 0, size), Position = at(0, pad + w * 0.5, 0, top), TextXAlignment = RIGHT })
	local gridY = top + size + (if roomy then 12 else 6)
	local knightsH, headH = if roomy then 148 else 94, if roomy then 50 else 44
	local gap = if roomy then 9 else 6
	local shown = Content.beasts
	local across = 5
	local rows = math.ceil(#shown / across)
	local cw, ch = (w - gap * (across - 1)) / across, (h + pad - gridY - knightsH - gap * rows) / rows
	local share: { [string]: number } = {}
	if #pool > 0 then
		for _, entry in Odds.beasts(view) do
			share[entry.id] = entry.units / Odds.Total * chance
		end
	end
	for i, beast in shown do
		local met = share[beast.id] ~= nil
		local card = Card.new(page, clean, {
			kind = "Beasts", id = beast.id, x = pad + (i - 1) % across * (cw + gap), y = gridY + (i - 1) // across * (ch + gap), w = cw, h = ch,
			magic = Content.element[beast.element], rarity = beast.rarity, met = met, wait = 0.1 + 0.04 * i, still = true,
		}, function()
			api.toast(if met then `{beast.name}, {(Theme.Rarity :: any)[beast.rarity].name}` else `Beat it in {Content.area[beast.area].name} first`, "plain")
		end)
		if met then
			local text = if roomy then 20 else 16
			Page.loud(card.box, "number", text, chanceWords(share[beast.id]), C.white, { Size = at(1, 0, 0, text), Position = at(0, 0, 1, -text - 3), TextXAlignment = CENTER, ZIndex = 5 })
		end
	end

	-- the knights, by rarity
	local y = h + pad - knightsH + (if roomy then 12 else 6)
	Make.box(page, at(0, w, 0, 1), at(0, pad, 0, y - (if roomy then 8 else 4)), { BackgroundColor3 = C.goldDeep, BackgroundTransparency = 0.5 })
	Make.text(page, "number", size, `A knight, {Fmt.percent(1 - chance)}`, C.textOnPage, { Size = at(0, w, 0, headH), Position = at(0, pad, 0, y) })
	Page.details(page, roomy, spread.color, y + headH / 2, w, function()
		api.open("chances", "library")
	end)
	local by: { [string]: number } = {}
	for _, entry in Odds.allies(view) do
		local rarity = Content.knight[entry.id].rarity
		by[rarity] = (by[rarity] or 0) + entry.units / Odds.Total * (1 - chance)
	end
	local each = w / 3
	for i, tier in { "common", "uncommon", "rare" } do
		local rarity = (Theme.Rarity :: any)[tier]
		local x, mid = pad + (i - 1) * each, y + headH + (if roomy then 36 else 22)
		Plate.gem(page, at(0, x + 9, 0, mid), if roomy then 21 else 16, C.ink)
		Plate.gem(page, at(0, x + 9, 0, mid), if roomy then 15 else 11, rarity.color, { ZIndex = 2 })
		Make.text(page, "label", size * 0.86, rarity.name, Page.quiet, { Size = at(0, each - 24, 0, size), Position = at(0, x + (if roomy then 28 else 23), 0, mid - size) })
		Make.text(page, "number", size * 0.95, chanceWords(by[tier] or 0), C.textOnPage, { Size = at(0, each - 24, 0, size), Position = at(0, x + (if roomy then 28 else 23), 0, mid) })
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
		if old.torn ~= nil or old.beasts ~= nil or old.wild ~= nil or old.beastPity ~= nil then
			draw()
		end
	end))
end

return Vessel
