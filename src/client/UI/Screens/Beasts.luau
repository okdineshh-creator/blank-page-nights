--!strict
-- Your beasts. Left page: one beast, what it can do and how much power it brings. Right page: all of them, as shadows
-- until you have beaten them in the wild.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Power = require(Shared:WaitForChild("Rules"):WaitForChild("Power"))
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
local Show = require(Parts.Show)
local Spell = require(Parts.Spell)

local C = Theme.Color
local at = Fit.at
local MIDDLE = Vector2.new(0.5, 0.5)
local MOST = Config.Beast.maxStar

local Beasts = {}

local function met(view: any, id: string): boolean
	return view.seen[id] == true or (view.wild[id] or 0) > 0 or view.beasts[id] ~= nil
end

local function one(page: Frame, spread: any, clean: any, api: any, id: string)
	local view = Link.State.view
	local beast = Content.beast[id]
	local own = view.beasts[id]
	local known = met(view, id)
	local home = Content.area[beast.area]
	local magic = Content.element[beast.element]
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local buttonH = if roomy then 64 else 47
	local rowH = if roomy then 62 else 41
	local gap = if roomy then 16 else 9
	local tall = h - buttonH - rowH - 2 * gap

	local panel = Page.picture(page, roomy, w, tall, magic, if known then beast.name else "Not met yet", if known then beast.title else `It hides in {home.name}`)
	local sign = Icon.draw(panel, Icon.ofElement(beast.element), tall * 0.86, magic.deep:Lerp(magic.main, 0.55), magic.deep, magic.deep:Lerp(magic.main, 0.28))
	sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.44, 0.42)
	local model = Make.box(panel, at(0, tall * 1.02, 0.94, 0), UDim2.fromScale(0.46, 0.47), { AnchorPoint = MIDDLE, Name = "Model" })
	clean:add(Show.model(model, "Beasts", id, UDim2.fromScale(1, 1), UDim2.new(), { dark = not known, fade = 0.12 }))
	Page.rarity(panel, beast.rarity, roomy)

	if known then
		local star = if own then own.star else 0
		local share = Config.Power.beast[beast.rarity] * (1 + Config.Power.beastStar * star)
		Page.worth(panel, roomy, star, MOST, `+{Fmt.percent(share)}`, "power", own ~= nil)
	end

	-- its two big attacks
	local y = pad + tall + gap
	local half = (w - 8) / 2
	if known then
		Spell.cell(page, roomy, "special", beast.special, magic, pad, y, half, rowH)
		Spell.cell(page, roomy, "ultimate", beast.ultimate, magic, pad + half + 8, y, half, rowH)
	else
		Make.text(page, "body", if roomy then 23 else 17, "Beat the captain of its home. Sometimes a wild beast comes after.", C.textOnPage, { Size = at(0, w, 0, rowH), Position = at(0, pad, 0, y), TextWrapped = true })
	end

	local box, spot = at(0, w, 0, buttonH), at(0, pad, 0, h + pad - buttonH)
	local text = if roomy then 30 else 22
	if own and view.beast == id then
		Button.ink(page, "Fights beside you", box, spot, function() end, { text = text * 0.85, icon = "check", color = C.gold }).Active = false
	elseif own then
		Button.gold(page, if Power.secondBeast(view) == id then "Put it first" else "Take it along", box, spot, function()
			Link.call(Link.Actions, "equipBeast", id)
		end, { text = text, sound = "ui.take" })
	elseif known then
		Button.color(page, "Call it with the vessel", box, spot, spread.color, function()
			api.open("library")
		end, { text = text * 0.85, icon = "library" })
	else
		Button.color(page, "Show me on the map", box, spot, spread.color, function()
			api.open("map", beast.area)
		end, { text = text * 0.85, icon = "map" })
	end
end

function Beasts.build(spread: any, clean: any, api: any, detail: any?)
	local State = Link.State
	if not State or not State.view then
		return
	end
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local right = spread.right
	local top = Page.tabs(right, Page.teamTabs, "beasts", w, spread.color, api.open)

	-- the one you asked for, the one you use, the first one you know, or simply the first
	local chosen: string = if type(detail) == "string" and Content.beast[detail] then detail else State.view.beast
	if not Content.beast[chosen] then
		chosen = Content.beasts[1].id
		for _, beast in Content.beasts do
			if met(State.view, beast.id) then
				chosen = beast.id
				break
			end
		end
	end

	local inner, grid = Clean.new(), Clean.new()
	clean:add(function()
		inner:clean()
		grid:clean()
	end)
	local cards: { [string]: Card.Card } = {}
	local function left(again: boolean)
		inner:clean()
		local page = inner:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Beast" }))
		one(page, spread, inner, api, chosen)
		if again then
			page.Position = at(0, 0, 0, 7)
			Motion.to(page, "normal", { Position = UDim2.new() })
		end
		for id, card in cards do
			card.on(id == chosen)
		end
	end
	local function all()
		grid:clean()
		table.clear(cards)
		local view = State.view
		local page = grid:add(Make.box(right, UDim2.fromScale(1, 1), nil, { Name = "All" }))
		local count = 0
		for _ in view.beasts do
			count += 1
		end
		local size = if roomy then 21 else 17
		Page.label(page, `Your beasts, {count} of {#Content.beasts}`, pad + 1, top - 2, w, { TextSize = Fit.px(size) })
		local gridY = top + size + (if roomy then 8 else 3)
		local gap = if roomy then 10 else 7
		local across = if #Content.beasts > 9 then 4 else 3
		local rows = math.ceil(#Content.beasts / across)
		local cw, ch = (w - gap * (across - 1)) / across, (h + pad - gridY - gap * (rows - 1)) / rows
		for i, beast in Content.beasts do
			local own = view.beasts[beast.id]
			local card = Card.new(page, grid, {
				kind = "Beasts", id = beast.id, x = pad + (i - 1) % across * (cw + gap), y = gridY + (i - 1) // across * (ch + gap), w = cw, h = ch,
				magic = Content.element[beast.element], name = beast.name, rarity = beast.rarity, met = met(view, beast.id), veil = own == nil,
				star = if own then own.star else nil, wait = 0.1 + 0.05 * i, still = true,
			}, function()
				if chosen ~= beast.id then
					chosen = beast.id
					left(true)
				end
			end)
			card.use(view.beast == beast.id)
			cards[beast.id] = card
		end
	end
	all()
	left(false)

	clean:add(State.on("*", function(view, old)
		if old.beasts ~= nil or old.wild ~= nil or old.seen ~= nil then
			all()
			left(false)
		elseif old.beast ~= nil then
			for id, card in cards do
				card.use(id == view.beast)
				if id == view.beast then
					card.beat()
				end
			end
			left(false)
		end
	end))
end

return Beasts
