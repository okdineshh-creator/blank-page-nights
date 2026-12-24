--!strict
-- Your knights. Left page: one knight with the boost it gives, and the squad that walks with you.
-- Right page: every knight there is, one column for each place they come from.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Boosts = require(Shared:WaitForChild("Rules"):WaitForChild("Boosts"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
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
local CENTER = Enum.TextXAlignment.Center
local MIDDLE = Vector2.new(0.5, 0.5)
local MOST = Config.Ally.maxStar
local ORDER = { common = 1, uncommon = 2, rare = 3 }

local Allies = {}

-- the knights of every open place, weakest first
local columns: { { any } } = {}
for _, area in Content.areas do
	local list: { any } = {}
	for _, knight in Content.knight do
		if knight.area == area.id then
			table.insert(list, knight)
		end
	end
	if #list > 0 then
		table.sort(list, function(a: any, b: any): boolean
			return (ORDER :: any)[a.rarity] < (ORDER :: any)[b.rarity]
		end)
		table.insert(columns, list)
	end
end

local function magicOf(knight: any): any
	return Content.element[Content.area[knight.area].element]
end

type Seats = { slot: number, count: number }

-- an empty place in the squad
local function empty(parent: Instance, x: number, y: number, w: number, h: number, on: boolean, fn: () -> ())
	local b = Button.bare(parent, at(0, w, 0, h), at(0, x, 0, y), fn, nil, "ui.tap")
	local panel = Plate.panel(b, UDim2.fromScale(1, 1), UDim2.new(), C.oldPage, 2)
	panel.ClipsDescendants = true
	Plate.hatch(panel, UDim2.fromScale(1, 1), UDim2.new(), C.goldDeep, 0.13, 6, 45)
	local edge = panel:FindFirstChildOfClass("UIStroke") :: UIStroke
	if on then
		edge.Color, edge.Thickness = C.gold, math.max(1, 3.4 * Fit.unit)
	end
	local none = Icon.draw(panel, "allies", math.min(w, h) * 0.4, C.goldDeep:Lerp(C.oldPage, 0.35), C.oldPage)
	none.AnchorPoint, none.Position = MIDDLE, UDim2.fromScale(0.5, 0.42)
	Make.text(panel, "label", 16, "Empty", Page.quiet, { Size = at(1, 0, 0, 17), Position = at(0, 0, 1, -21), TextXAlignment = CENTER })
end

local function squad(page: Frame, clean: any, spread: any, seats: Seats, y: number, h: number, pick: (number) -> ())
	local view = Link.State.view
	local pad = Page.pad
	local w = spread.w - 2 * pad
	local gap = if spread.roomy then 9 else 6
	local cw = (w - gap * (seats.count - 1)) / seats.count
	for i = 1, seats.count do
		local x = pad + (i - 1) * (cw + gap)
		local knight = Content.knight[view.squad[i] or ""]
		local own = if knight then view.allies[knight.id] else nil
		if knight and own then
			local card = Card.new(page, clean, {
				kind = "Knights", id = knight.id, x = x, y = y, w = cw, h = h, magic = magicOf(knight), name = if cw > 62 then knight.name else nil,
				rarity = knight.rarity, met = true, wait = 0.04 * i, still = true,
			}, function()
				pick(i)
			end)
			card.on(i == seats.slot)
		else
			empty(page, x, y, cw, h, i == seats.slot, function()
				pick(i)
			end)
		end
	end
end

local function known(view: any, id: string): boolean
	return view.allies[id] ~= nil or view.seen[id] == true
end

local function one(page: Frame, spread: any, clean: any, api: any, seats: Seats, id: string, tall: number)
	local view = Link.State.view
	local knight = Content.knight[id]
	local own, met = view.allies[id], known(view, id)
	local magic = magicOf(knight)
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local home = Content.area[knight.area]

	local panel = Page.picture(page, roomy, w, tall, magic, if met then knight.name else "Not met yet", if met then knight.about else `Fights in {home.name}`)
	local sign = Icon.draw(panel, Icon.ofElement(magic.id), tall * 0.86, magic.deep:Lerp(magic.main, 0.55), magic.deep, magic.deep:Lerp(magic.main, 0.28))
	sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.44, 0.42)
	local model = Make.box(panel, at(0, tall * 1.02, 0.96, 0), UDim2.fromScale(0.47, 0.5), { AnchorPoint = MIDDLE, Name = "Model" })
	clean:add(Show.model(model, "Knights", id, UDim2.fromScale(1, 1), UDim2.new(), { dark = not met, fade = 0.12 }))
	Page.rarity(panel, knight.rarity, roomy)
	if met then
		local star = if own then own.star else 0
		local number, words = Words.boost(knight.ally.stat, knight.ally.amount * (1 + star * Config.Ally.starShare))
		Page.worth(panel, roomy, star, MOST, number, words, own ~= nil)
	end

	local buttonH = if roomy then 64 else 47
	local box, spot = at(0, w, 0, buttonH), at(0, pad, 0, h + pad - buttonH)
	local text = if roomy then 30 else 22
	local seat = table.find(view.squad, id)
	if not met then
		Button.color(page, "Show me on the map", box, spot, spread.color, function()
			api.open("map", knight.area)
		end, { text = text * 0.85, icon = "map" })
	elseif not own then
		Button.color(page, "Call it with the vessel", box, spot, spread.color, function()
			api.open("library")
		end, { text = text * 0.85, icon = "library" })
	elseif seat and seat <= seats.count then
		Button.color(page, "Send home", box, spot, spread.color, function()
			Link.call(Link.Actions, "equipAlly", seat, "")
		end, { text = text * 0.85, icon = "leave" })
	else
		local there = Content.knight[view.squad[seats.slot] or ""]
		Button.gold(page, if there then `Swap for {there.name}` else "Add to the squad", box, spot, function()
			Link.call(Link.Actions, "equipAlly", seats.slot, id)
		end, { text = if there then text * 0.86 else text, sound = "ui.take" })
	end
end

function Allies.build(spread: any, clean: any, api: any, detail: any?)
	local State = Link.State
	if not State or not State.view then
		return
	end
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local right = spread.right
	local top = Page.tabs(right, Page.teamTabs, "allies", w, spread.color, api.open)
	local seats: Seats = { slot = 1, count = Boosts.allySlots(State.view) }
	-- the first empty place, or the first one
	local function nextSeat()
		seats.count = Boosts.allySlots(State.view)
		for i = 1, seats.count do
			if (State.view.squad[i] or "") == "" then
				seats.slot = i
				return
			end
		end
		seats.slot = math.min(seats.slot, seats.count)
	end
	nextSeat()

	-- somebody who is yours and not in the squad yet is the most useful one to show first
	local function useful(): string
		local best, idle = columns[1][1].id, nil
		for _, list in columns do
			for _, knight in list do
				if State.view.allies[knight.id] then
					best = knight.id
					if not table.find(State.view.squad, knight.id) then
						idle = knight.id
					end
				end
			end
		end
		return idle or best
	end
	local chosen: string = if type(detail) == "string" and Content.knight[detail] then detail else useful()

	local inner, grid, row = Clean.new(), Clean.new(), Clean.new()
	clean:add(function()
		inner:clean()
		grid:clean()
		row:clean()
	end)
	local cards: { [string]: Card.Card } = {}
	local buttonH, gap = if roomy then 64 else 47, if roomy then 14 else 8
	local squadH = if roomy then 150 else 86
	local tall = h - buttonH - squadH - 2 * gap
	local function left(again: boolean)
		inner:clean()
		local page = inner:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Knight" }))
		one(page, spread, inner, api, seats, chosen, tall)
		if again then
			page.Position = at(0, 0, 0, 7)
			Motion.to(page, "normal", { Position = UDim2.new() })
		end
		for id, card in cards do
			card.on(id == chosen)
		end
	end
	local function seatsRow()
		row:clean()
		local page = row:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Squad", ZIndex = 2 }))
		squad(page, row, spread, seats, pad + tall + gap, squadH, function(i)
			seats.slot = i
			local there = State.view.squad[i]
			if there and there ~= "" then
				chosen = there
			end
			seatsRow()
			left(true)
		end)
	end
	local function all()
		grid:clean()
		table.clear(cards)
		local view = State.view
		local page = grid:add(Make.box(right, UDim2.fromScale(1, 1), nil, { Name = "All" }))
		local count, total = 0, 0
		for _, list in columns do
			for _, knight in list do
				total += 1
				count += if view.allies[knight.id] then 1 else 0
			end
		end
		local size = if roomy then 21 else 17
		Page.label(page, `Your knights, {count} of {total}`, pad + 1, top - 2, w, { TextSize = Fit.px(size) })
		local gridY = top + size + (if roomy then 8 else 3)
		local space = if roomy then 8 else 5
		local cw, ch = (w - space * (#columns - 1)) / #columns, (h + pad - gridY - space * 2) / 3
		for column, list in columns do
			for n, knight in list do
				local own = view.allies[knight.id]
				local card = Card.new(page, grid, {
					kind = "Knights", id = knight.id, x = pad + (column - 1) * (cw + space), y = gridY + (n - 1) * (ch + space), w = cw, h = ch,
					magic = magicOf(knight), rarity = knight.rarity, met = known(view, knight.id), veil = own == nil,
					star = if own then own.star else nil, wait = 0.08 + 0.03 * (column + n), still = true,
				}, function()
					if chosen ~= knight.id then
						chosen = knight.id
						left(true)
					end
				end)
				card.use(table.find(view.squad, knight.id) ~= nil)
				cards[knight.id] = card
			end
		end
	end
	all()
	seatsRow()
	left(false)

	clean:add(State.on("*", function(view, old)
		if old.allies ~= nil or old.seen ~= nil then
			all()
		end
		if old.squad ~= nil or old.allies ~= nil or old.owned ~= nil or old.rebirths ~= nil then
			nextSeat()
			seatsRow()
			left(false)
			for id, card in cards do
				card.use(table.find(view.squad, id) ~= nil)
			end
		end
	end))
end

return Allies
