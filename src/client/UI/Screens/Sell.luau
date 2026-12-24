--!strict
-- The chest. Left page: what you brought home, one level after the other, because emblems only work with others from their
-- own level. Right page: the piece you tapped and what it sells for, a rank that sells itself, and the button for all of it.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Forge = require(Rules:WaitForChild("Forge"))
local Loot = require(Rules:WaitForChild("Loot"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)

local C = Theme.Color
local at = Fit.at
local MIDDLE = Vector2.new(0.5, 0.5)
local CENTER, RIGHT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local COLUMNS, ROWS = 5, 3 -- 14 kinds of loot fit without turning a page
local SURE = 3 -- seconds the second tap may take

local Sell = {}

-- the chest without what the big button leaves alone. level = only from there
local function plain(view: any, level: number?): { [string]: number }
	local out: { [string]: number } = {}
	for id in if level then Loot.only(view.loot, level) else view.loot do
		local n = Forge.spare(view, id)
		if n > 0 and not Content.lootItem[id].trophy then
			out[id] = n
		end
	end
	return out
end

local function empty(page: Frame, w: number, h: number, roomy: boolean, api: any)
	local size = if roomy then 150 else 92
	local sign = Icon.draw(page, "chest", size, C.goldDeep, C.parchment, C.oldPage)
	sign.AnchorPoint, sign.Position = MIDDLE, at(0, Page.pad + w / 2, 0, Page.pad + h * 0.36)
	Motion.sway(sign, 1.3, { Rotation = 3, Position = sign.Position - at(0, 0, 0, 5) })
	Make.text(page, "number", if roomy then 28 else 21, "Beat enemies and pick up what falls", C.textOnPage, { Size = at(0, w, 0, 30), Position = at(0, Page.pad, 0, Page.pad + h * 0.58), TextXAlignment = CENTER })
	Button.gold(page, "Fight", at(0, 150, 0, if roomy then 60 else 48), at(0, Page.pad + w / 2 - 75, 0, Page.pad + h * 0.7), function()
		api.fight()
	end, { text = if roomy then 30 else 24, sound = "ui.slash" })
end

-- all cards of one level. Returns what marks one of them, and the cards
local function chest(page: Frame, spread: any, view: any, level: number, turn: (number) -> (), onTap: (string) -> ()): { [string]: Piece.Card }
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local levels = Loot.levels(view.loot)
	local head = if roomy then 58 elseif #levels > 1 then 47 else 36
	local x = math.max(pad, if spread.clear > 0 then spread.clear + 8 else 0)
	local size = if roomy then 44 else 29
	local narrow = w + pad - x < 170 -- a small phone
	if #levels > 1 then
		local here = table.find(levels, level) or 1
		local from, high = if roomy then pad + w - 270 else x, if roomy then 48 else 40
		if roomy then
			Page.title(page, "Your chest", x, pad - 3, size, w)
		end
		Page.turner(page, if narrow then tostring(level) else `Level {level}`, from, pad - 4, pad + w - from, high, spread.color, here > 1, here < #levels, function(way)
			turn(levels[here + way])
		end)
	else
		Page.title(page, if narrow then "Chest" else "Your chest", x, pad - 3, size, w)
		Make.text(page, "number", if roomy then 25 else 18, Fmt.number(Loot.count(view.loot)) .. (if narrow then "" else " pieces"), Page.quiet, { Size = at(0, w, 0, size), Position = at(0, pad, 0, pad - 3), TextXAlignment = RIGHT })
	end
	local gap = if roomy then 10 else 6
	local cw, ch = (w - gap * (COLUMNS - 1)) / COLUMNS, (h - head - gap * (ROWS - 1)) / ROWS
	local cards: { [string]: Piece.Card } = {}
	local heaps = Piece.heaps(Loot.only(view.loot, level))
	for i = 1, COLUMNS * ROWS do
		local cx, cy = pad + (i - 1) % COLUMNS * (cw + gap), pad + head + (i - 1) // COLUMNS * (ch + gap)
		local heap = heaps[i]
		if heap then
			cards[heap.id] = Piece.card(page, heap.id, heap.n, cx, cy, cw, ch, function()
				onTap(heap.id)
			end, 0.025 * i)
		else
			-- an empty place in the chest
			local hole = Make.box(page, at(0, cw, 0, ch), at(0, cx, 0, cy), { BackgroundColor3 = C.oldPage, BackgroundTransparency = 0.35, Name = "Empty" })
			Make.stroke(hole, C.goldDeep, 1.4, 0.5)
			Plate.gem(hole, UDim2.fromScale(0.5, 0.5), 9, C.goldDeep, { BackgroundTransparency = 0.5 })
		end
	end
	return cards
end

-- the piece you tapped
local function detail(page: Frame, spread: any, view: any, api: any, id: string, top: number, free: number)
	local pad, roomy = Page.pad, spread.roomy
	local w = spread.w - 2 * pad
	local item, n = Content.lootItem[id], view.loot[id] or 0
	local rank = Content.rank[item.rank]
	local high = if roomy then math.clamp(free - 72, 116, 176) else 92 -- 72 is the row of buttons below it
	local wide = high * 0.86
	local card = Piece.card(page, id, nil, pad, top, wide, high)
	Motion.pop(card.box, 0.86)
	local x, room = pad + wide + (if roomy then 18 else 12), w - wide - (if roomy then 18 else 12)
	local big, small = if roomy then 40 else 26, if roomy then 23 else 17
	Make.text(page, "title", big, item.name, C.textOnPage, { Size = at(0, room, 0, big), Position = at(0, x, 0, top - 2) })
	Make.text(page, "label", small, item.line, Page.quiet, { Size = at(0, room, 0, small + 2), Position = at(0, x, 0, top + big + 2), TextTruncate = Enum.TextTruncate.AtEnd })
	local rare = if item.devil then "Rank SS, for the forge" elseif item.trophy then "Trophy, for grimoires" else nil
	Make.text(page, "label", small, rare or `Rank {rank.name}, you have {Fmt.number(n)}`, C.textOnPage, { Size = at(0, room, 0, small + 2), Position = at(0, x, 0, top + big + small + 7) })
	local row = Make.box(page, at(0, room, 0, big), at(0, x, 0, top + high - big * 0.86), { Name = "Price" })
	Make.list(row, true, 6)
	Page.sign(row, "ink", big * 0.72, Content.element.ink.main)
	Make.box(row, at(0, 1, 0, 1))
	Make.word(row, "number", big * 0.92, Fmt.number(Forge.price(view, id)), C.textOnPage)
	Make.word(row, "label", small, "each", Page.quiet)

	local y, buttonH = top + high + (if roomy then 14 else 8), if roomy then 58 else 42
	local half = (w - 8) / 2
	local text = if roomy then 26 else 20
	local spare = Forge.spare(view, id)
	if spare == 0 then
		-- the emblems for the very first beast are not for sale
		Button.gold(page, "Forge your first beast", at(0, w, 0, buttonH), at(0, pad, 0, y), function()
			api.open("forge")
		end, { text = text, icon = "forge" })
		return
	end
	local function sell(many: number)
		Link.call(Link.Actions, "ask", "SellLoot", id, many)
		Link.sound("ui.pay")
	end
	Button.color(page, "Sell 1", at(0, half, 0, buttonH), at(0, pad, 0, y), C.ink:Lerp(Content.element.ink.main, 0.45), function()
		sell(1)
	end, { text = text })
	Button.color(page, `Sell {Fmt.number(spare)}`, at(0, half, 0, buttonH), at(0, pad + half + 8, 0, y), Content.element.ink.main, function()
		sell(Forge.spare(Link.State.view, id))
	end, { text = text })
end

-- the rank that sells itself when a bag comes home
local function auto(page: Frame, spread: any, view: any, y: number, high: number)
	local pad, roomy = Page.pad, spread.roomy
	local w = spread.w - 2 * pad
	local small = if roomy then 21 else 16
	local now = view.autoSell or "off"
	Make.text(page, "label", small, if now == "off" then "Sell weak loot by itself" else `Sells {now} and below by itself`, Page.quiet, { Size = at(0, w, 0, small + 1), Position = at(0, pad, 0, y) })
	local each = w / 8
	local limit = Content.rank[now]
	local row = y + small + 2
	for i, id in { "off", "F", "E", "D", "C", "B", "A", "S" } do
		local rank = Content.rank[id]
		local b = Button.bare(page, at(0, each, 0, high - small - 2), at(0, pad + (i - 1) * each, 0, row), function()
			Link.call(Link.Actions, "ask", "AutoSell", id)
		end)
		b.Name = "Auto" .. id
		local size = math.min(each - 4, high - small - 6)
		if rank then
			local on = limit ~= nil and rank.order <= limit.order
			local stone = Piece.rank(b, id, size, UDim2.fromScale(0.5, 0.5))
			if not on then
				Plate.gem(stone, UDim2.fromScale(0.5, 0.5), size, C.parchment, { BackgroundTransparency = 0.4, ZIndex = 4 })
			end
		else
			local on = now == "off"
			Plate.gem(b, UDim2.fromScale(0.5, 0.5), size, C.ink)
			Plate.gem(b, UDim2.fromScale(0.5, 0.5), size * 0.84, if on then C.danger else C.oldPage)
			Make.text(b, "number", size * 0.36, "Off", if on then C.white else Page.quiet, { TextXAlignment = CENTER, ZIndex = 3 })
		end
	end
end

-- a button that sells many at once. It asks a second time, on the button itself
local function clear(parent: Frame, size: UDim2, spot: UDim2, words: string, line: string, text: number, paint: Color3?, list: { [string]: number }, icon: string?, fn: () -> ())
	local armed = 0
	local first: TextLabel
	local b: TextButton
	local function tap()
		if os.clock() - armed > SURE then
			armed = os.clock()
			first.Text = "Tap again to sell"
			Motion.beat(b, 1.04)
			task.delay(SURE, function()
				if first.Parent and os.clock() - armed >= SURE then
					first.Text = words
				end
			end)
			return
		end
		armed = 0
		fn()
		Link.sound("ui.pay")
		Burst.sparks(b, UDim2.fromScale(0.5, 0.5), C.goldPale, { count = 20, reach = 170, size = 13 })
	end
	b = if paint then Button.color(parent, "", size, spot, paint, tap) else Button.gold(parent, "", size, spot, tap)
	first = Button.lines(b, words, line, text, { icon = icon })
	if next(list) == nil then
		Button.enable(b, false)
	end
end

-- the whole chest, and beside it only the level that lies open when there are several
local function all(page: Frame, spread: any, view: any, level: number)
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local high = if roomy then 72 else 50
	local y = h + pad - high
	local rest = plain(view)
	local function everything()
		Link.call(Link.Actions, "ask", "SellAll")
	end
	if #Loot.levels(view.loot) < 2 then
		clear(page, at(0, w, 0, high), at(0, pad, 0, y), "Sell everything", `{Fmt.number(Forge.worth(view, rest))} ink, trophies stay`, if roomy then 30 else 21, nil, rest, "sell", everything)
		return
	end
	local half, text = (w - 8) / 2, if roomy then 27 else 19
	local here = plain(view, level)
	clear(page, at(0, half, 0, high), at(0, pad, 0, y), `Sell level {level}`, `{Fmt.number(Forge.worth(view, here))} ink`, text, Content.element.ink.main, here, nil, function()
		for id in here do
			Link.call(Link.Actions, "ask", "SellLoot", id, Forge.spare(Link.State.view, id))
		end
	end)
	clear(page, at(0, half, 0, high), at(0, pad + half + 8, 0, y), "Sell everything", `{Fmt.number(Forge.worth(view, rest))} ink`, text, nil, rest, nil, everything)
end

function Sell.build(spread: any, clean: any, api: any, wanted: any?)
	local State = Link.State
	if not State or not State.view then
		return
	end
	local inner = Clean.new()
	clean:add(function()
		inner:clean()
	end)
	local pad = Page.pad
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local top = Page.tabs(spread.right, Page.lootTabs, "loot", w, spread.color, api.open)
	local chosen: string? = if type(wanted) == "string" then wanted else nil
	local level = 0 -- the one that lies open, the newest to begin with

	local draw: () -> ()
	draw = function()
		inner:clean()
		local view = State.view
		local left = inner:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Chest" }))
		local right = inner:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Sell" }))
		if next(view.loot or {}) == nil then
			empty(left, w, h, spread.roomy, api)
			auto(right, spread, view, top + 8, if spread.roomy then 74 else 54)
			return
		end
		local levels = Loot.levels(view.loot)
		local item = Content.lootItem[chosen or ""]
		if item and not item.devil and view.loot[chosen] then
			level = item.level
		elseif not table.find(levels, level) then
			level = levels[#levels] or 1
		end
		if not item or not view.loot[chosen] then
			local heaps = Piece.heaps(Loot.only(view.loot, level))
			chosen = heaps[#heaps].id -- the one you have least use for
		end
		local autoH = if spread.roomy then 74 else 50
		local autoY = h + pad - (if spread.roomy then 72 + 18 else 50 + 7) - autoH
		local cards: { [string]: Piece.Card } = {}
		local side: Frame? = nil
		local function choose(id: string)
			chosen = id
			for other, card in cards do
				card.on(other == id)
			end
			if side then
				side:Destroy()
			end
			local new = Make.box(right, UDim2.fromScale(1, 1), nil, { Name = "Piece" })
			side = new
			local y = top + (if spread.roomy then 8 else 2)
			detail(new, spread, view, api, id, y, autoY - 16 - y)
		end
		cards = chest(left, spread, view, level, function(to)
			chosen, level = nil, to
			draw()
		end, choose)
		choose(chosen :: string)
		auto(right, spread, view, autoY, autoH)
		all(right, spread, view, level)
	end
	draw()
	clean:add(State.on("*", function(_, old)
		if old.loot ~= nil or old.autoSell ~= nil then
			draw()
		end
	end))
end

return Sell
