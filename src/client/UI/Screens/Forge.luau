--!strict
-- The forge. Left page: which loot goes in, and with which luck. Right page: the exact chance of every rank, live,
-- and the buttons that make the beast. Every number comes from Rules/Forge, the same list the server rolls.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Odds = require(Shared:WaitForChild("Rules"):WaitForChild("Odds"))
local Rule = require(Shared:WaitForChild("Rules"):WaitForChild("Forge"))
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
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)
local Words = require(Parts.Words)

local C = Theme.Color
local at = Fit.at
local MIDDLE = Vector2.new(0.5, 0.5)
local CENTER, RIGHT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right

local Forge = {}

type Charm = { id: string?, name: string, sub: string, color: Color3 }
local CHARMS: { Charm } = {
	{ id = nil, name = "No charm", sub = "Your own luck", color = C.goldDeep },
	{ id = "lucky", name = "Lucky Ink", sub = "Luck x2", color = Content.rank.E.color },
	{ id = "ultra", name = "Ultra Luck", sub = "S or SS, sure", color = Content.rank.S.color },
}

-- what goes in stays chosen until you leave the game
local chosen: string?, charm: string? = nil, nil
local wish: string? = nil -- a charm you look at and do not have
local back = false -- the long list is open and leads back here

-- the loot it takes right now: the very first beast costs less
local function pieceOf(recipe: any): (string, number)
	local id, n = next(Rule.needs(Link.State.view, recipe.id))
	return id :: string, n :: number
end

-- the best loot there is enough of, or the most common one
local function best(view: any): string
	local id = "beast.F"
	for _, rank in Content.ranks do
		if Rule.can(view, "beast." .. rank.id) then
			id = "beast." .. rank.id
		end
	end
	return id
end

local function percent(units: number): string
	return string.format("%.3f%%", units / 1000)
end

-- how many of a charm can be used now
local function held(view: any, id: string): number
	return Rule.charms(view, id, view.paidLuck == true)
end

-- lets go of a charm that has run out, and puts in the one you just bought
local function sort(view: any)
	local mine, want = charm, wish
	if mine and held(view, mine) < 1 then
		charm = nil
	end
	if want and held(view, want) > 0 then
		charm, wish = want, nil
	end
end

-- ───────────── left page ─────────────

-- the anvil with five pieces going round it. Returns what sends them in, and calls back when they are gone
local function anvil(panel: Frame, piece: string, size: number, place: UDim2): (() -> ()) -> ()
	local fire = Content.element.fire
	local stand = Make.box(panel, at(0, size, 0, size), place, { AnchorPoint = MIDDLE, Name = "Anvil" })
	local glow = Plate.gem(stand, UDim2.fromScale(0.5, 0.5), size * 0.96, fire.main, { BackgroundTransparency = 0.45 })
	if Motion.idle() then
		Motion.sway(glow, 0.7, { BackgroundTransparency = 0.7 })
	end
	local sign = Icon.draw(stand, "forge", size * 0.74, C.parchment, fire.deep, C.goldPale)
	sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, UDim2.fromScale(0.5, 0.52), 3
	local pieces = {}
	for i = 1, 5 do
		pieces[i] = Piece.sign(stand, piece, size * 0.3, fire.deep)
		pieces[i].AnchorPoint = MIDDLE
	end
	local wide, turn, into = 1, 0, false
	local function place5()
		for i, item in pieces do
			local a = turn + i / 5 * math.pi * 2
			local near = math.sin(a) > 0
			item.Position = UDim2.fromScale(0.5 + math.cos(a) * 0.72 * wide, 0.5 + math.sin(a) * 0.24 * wide - (1 - wide) * 0.12)
			item.ZIndex = if near then 4 else 2
		end
	end
	place5()
	if not Motion.calm() then
		Motion.each(stand, function(dt)
			turn += dt * (if into then 14 else 0.7)
			wide = if into then math.max(0, wide - dt / 0.42) else math.min(1, wide + dt / 0.5)
			place5()
		end)
	end
	return function(done: () -> ())
		if Motion.calm() then
			done()
			return
		end
		into = true
		task.delay(0.42, function()
			if not stand.Parent then
				return
			end
			into = false
			Burst.sparks(stand, UDim2.fromScale(0.5, 0.42), C.goldPale, { count = 14, reach = size * 0.9, size = 8 })
			Burst.ring(stand, UDim2.fromScale(0.5, 0.5), fire.light, size * 0.4, size * 1.7, 0.4, 5)
			Motion.pop(sign, 1.3)
			done()
		end)
	end
end

-- one kind of loot: the piece, its rank and how many you have
local function heap(page: Frame, view: any, recipe: any, x: number, y: number, w: number, h: number, on: boolean, fn: () -> ())
	local id, need = pieceOf(recipe)
	local item, rank, have = Content.lootItem[id], Content.rank[recipe.rank], view.loot[id] or 0
	local enough = have >= need
	local b = Button.bare(page, at(0, w, 0, h), at(0, x, 0, y), fn)
	b.Name = item.name
	local deep = item.color:Lerp(C.ink, if enough then 0.5 else 0.78)
	local panel = Plate.panel(b, UDim2.fromScale(1, 1), UDim2.new(), deep, 2)
	panel.ClipsDescendants = true
	Plate.rays(panel, UDim2.fromScale(1.3, 1.9), UDim2.fromScale(-0.32, -0.45), item.color, if enough then 0.35 else 0.1, 6)
	local edge = panel:FindFirstChildOfClass("UIStroke") :: UIStroke
	if on then
		edge.Color, edge.Thickness = C.gold, math.max(2, 3.2 * Fit.unit)
		b.ZIndex = 3
	end
	local size = h * 0.66
	local sign = Piece.sign(panel, id, size, deep)
	sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, at(0, size * 0.72, 0.46, 0), 2
	local seal = math.clamp(h * 0.42, 17, 30)
	Piece.rank(panel, rank.id, seal, at(0, seal / 2 + 1, 0, seal / 2 + 1), { ZIndex = 4 })
	local text = math.min(h * 0.44, 27)
	Page.loud(panel, "number", text, Fmt.number(have), if enough then C.white else C.parchment, { Size = at(1, -7, 0, text), Position = at(0, 0, 0.42, -text / 2), TextXAlignment = RIGHT, ZIndex = 4 })
	-- how much of one beast is there
	local rail = Make.box(panel, at(1, 0, 0, math.max(4, h * 0.1)), UDim2.fromScale(0, 1), { AnchorPoint = Vector2.new(0, 1), BackgroundColor3 = C.ink, BackgroundTransparency = 0.35, ZIndex = 3 })
	Make.box(rail, UDim2.fromScale(math.clamp(have / need, 0, 1), 1), nil, { BackgroundColor3 = if enough then C.gold else item.color, ZIndex = 3 })
end

local function charmCell(page: Frame, view: any, one: Charm, x: number, y: number, w: number, h: number, roomy: boolean, fn: () -> ())
	local on = (charm or wish) == one.id
	local have = if one.id then held(view, one.id) else 1
	local b = Button.bare(page, at(0, w, 0, h), at(0, x, 0, y), fn)
	b.Name = one.name
	local color = if on then one.color:Lerp(C.ink, 0.25) else one.color:Lerp(C.ink, 0.66)
	local panel = Plate.panel(b, UDim2.fromScale(1, 1), UDim2.new(), color, 2)
	panel.ClipsDescendants = true
	local edge = panel:FindFirstChildOfClass("UIStroke") :: UIStroke
	if on then
		Plate.rays(panel, UDim2.fromScale(1.5, 2.2), UDim2.fromScale(-0.5, -0.6), one.color, 0.55, 6)
		edge.Color, edge.Thickness = C.gold, math.max(2, 3.2 * Fit.unit)
		b.ZIndex = 3
	end
	local size = if roomy then 21 else 16
	Page.loud(panel, "number", size, one.name, C.white, { Size = at(1, 0, 0, size), Position = at(0, 7, 0.5, -size - 1), ZIndex = 3 })
	Page.loud(panel, "label", size * 0.92, one.sub, if on then C.goldPale else C.parchment, { Size = at(1, 0, 0, size), Position = at(0, 7, 0.5, 1), ZIndex = 3 })
	if one.id then
		-- how many you have, on a stone in the corner
		local stone = size * 1.35
		Plate.gem(b, at(1, -stone * 0.42, 0, stone * 0.42), stone, C.ink, { ZIndex = 4 })
		Plate.gem(b, at(1, -stone * 0.42, 0, stone * 0.42), stone * 0.84, if have > 0 then C.gold else C.night, { ZIndex = 4 })
		Make.text(b, "number", size * 0.8, if have > 99 then "99" else tostring(have), if have > 0 then C.ink else C.parchment, { Size = at(0, stone, 0, stone), Position = at(1, -stone * 0.92, 0, -stone * 0.08), TextXAlignment = CENTER, ZIndex = 5 })
	end
end

local function left(page: Frame, spread: any, api: any, change: () -> ()): (() -> ()) -> ()
	local view = Link.State.view
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local gap = if roomy then 9 else 5
	local heapH, charmH, barH = if roomy then 66 else 41, if roomy then 66 else 42, if roomy then 28 else 19
	local tall = h - 2 * heapH - charmH - barH - 4 * gap - (if roomy then 8 else 0)
	local recipe = Content.recipe[chosen :: string]
	local panel = Page.picture(page, roomy, w, tall, Content.element.fire, "Forge a beast", recipe.line)
	local size = if roomy then tall * 0.56 else tall * 0.6
	local send = anvil(panel, (pieceOf(recipe)), size, if roomy then UDim2.fromScale(0.5, 0.37) else at(1, -size * 0.92, 0.42, 0))

	local y = pad + tall + gap
	local cw = (w - 3 * gap) / 4
	for i, rank in Content.ranks do
		local one = Content.recipe["beast." .. rank.id]
		heap(page, view, one, pad + (i - 1) % 4 * (cw + gap), y + (i - 1) // 4 * (heapH + gap), cw, heapH, one.id == chosen, function()
			if chosen ~= one.id then
				chosen = one.id
				change()
			end
		end)
	end
	y += 2 * (heapH + gap)
	local each = (w - 2 * gap) / 3
	for i, one in CHARMS do
		charmCell(page, view, one, pad + (i - 1) * (each + gap), y, each, charmH, roomy, function()
			if (charm or wish) ~= one.id then
				local empty = one.id ~= nil and held(view, one.id :: string) < 1
				charm, wish = if empty then nil else one.id, if empty then one.id else nil
				change()
			end
		end)
	end
	-- every forge fills this a little. Full, it is one Ultra Luck for free
	y += charmH + gap + (if roomy then 5 else 0)
	local text = if roomy then 21 else 16
	local bar = view.ultraBar or 0
	Make.text(page, "label", text, "Free Ultra Luck", Page.quiet, { Size = at(0, w * 0.4, 0, barH), Position = at(0, pad, 0, y) })
	local railX = if roomy then 150 else 106
	local numberW = if roomy then 58 else 42
	local rail = Bar.new(page, w - railX - numberW, if roomy then 17 else 12, at(0, pad + railX, 0, y + barH / 2 - (if roomy then 8 else 6)), { color = Content.rank.S.color, border = 1.8 })
	rail:set(bar / 100, true)
	Make.text(page, "number", text, `{math.floor(bar)}%`, C.textOnPage, { Size = at(0, numberW, 0, barH), Position = at(0, pad + w - numberW, 0, y), TextXAlignment = RIGHT })
	return send
end

-- ───────────── right page: the chances ─────────────

type Row = { units: TextLabel, bar: Frame, words: TextLabel? }

-- a rank with its chance. The colour fills as much of the row as the chance is of 100
local function chanceRow(page: Frame, x: number, y: number, w: number, h: number, rankId: string, roomy: boolean): Row
	local rank = Content.rank[rankId]
	local box = Plate.panel(page, at(0, w, 0, h), at(0, x, 0, y), rank.deep:Lerp(C.ink, 0.25), 1.6)
	box.Name = rank.name
	box.ClipsDescendants = true
	local bar = Make.box(box, UDim2.fromScale(0, 1), nil, { BackgroundColor3 = rank.color, BackgroundTransparency = 0.25, Name = "Share" })
	local size = math.min(h * 0.72, if roomy then 28 else 21)
	local stone = math.min(h * 0.92, if roomy then 40 else 27)
	Piece.rank(box, rankId, stone, at(0, stone * 0.66, 0.5, 0), { ZIndex = 3 })
	local units = Page.loud(box, "number", size, "", C.white, { Size = at(1, -9, 1, 0), TextXAlignment = RIGHT, ZIndex = 4, Name = "Chance" })
	return { units = units, bar = bar }
end

-- the devil on top of the list, with its chance in words too. Where Devil Ink is for sale the whole row leads to it
local function devilRow(page: Frame, y: number, w: number, h: number, roomy: boolean, more: (() -> ())?): Row
	local devil = Content.devil
	local size, place = at(0, w, 0, h), at(0, Page.pad, 0, y)
	local holder: Instance = if more then Button.bare(page, size, place, more, nil, "ui.page") else Make.box(page, size, place)
	holder.Name = devil.name
	local box = Plate.panel(holder, UDim2.fromScale(1, 1), UDim2.new(), devil.deep:Lerp(C.ink, 0.25), 1.6)
	box.ClipsDescendants = true
	local bar = Make.box(box, UDim2.fromScale(0, 1), nil, { BackgroundColor3 = devil.color, BackgroundTransparency = 0.25, Name = "Share" })
	Burst.motes(box, devil.light, 5)
	local big, small = if roomy then 29 else 20, if roomy then 20 else 15
	local stone = h * 0.94
	Plate.rays(box, at(0, 2 * w, 0, 2 * w), at(0, stone * 0.6 - w, 0.5, -w), devil.color, 0.3, 16)
	Piece.rank(box, "devil", stone, at(0, stone * 0.6, 0.5, 0), { ZIndex = 3 })
	Page.loud(box, "title", big * 1.2, "Devil", devil.light, { Size = at(0, w * 0.4, 0, big * 1.2), Position = at(0, stone * 1.2, 0.5, -big * 1.2 + 3), ZIndex = 4 })
	local words = Page.loud(box, "label", small, "", C.parchment, { Size = at(0, w * 0.5, 0, small), Position = at(0, stone * 1.2, 0.5, 4), ZIndex = 4, Name = "Words" })
	local wide = 0
	if more then
		wide = if roomy then 112 else 78
		local plate = Make.box(box, at(0, wide - 9, 0.62, 0), at(1, -wide, 0.19, 0), { BackgroundColor3 = devil.deep, ZIndex = 4, Name = "More" })
		Make.corner(plate, 5)
		Make.stroke(plate, devil.light, 1.6)
		Make.text(plate, "label", small, "Devil Ink", devil.light, { Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, ZIndex = 5 })
	end
	local units = Page.loud(box, "number", big, "", C.white, { Size = at(1, -wide - 10, 1, 0), TextXAlignment = RIGHT, ZIndex = 4, Name = "Chance" })
	return { units = units, bar = bar, words = words }
end


-- where the luck of this forge comes from, in numbers
local function luckWords(view: any): (string, string)
	local own, rank = view.luck or 1, Content.recipe[chosen :: string].rank :: string
	local loot = Content.grind.Beast.quality[rank]
	local all = Rule.strength(own, chosen :: string, charm or wish)
	return `Luck x{string.format("%.2f", all)}`, `You {string.format("%.2f", own)}, loot {loot}` .. (if (charm or wish) == "lucky" then ", ink 2" else "")
end

local function hint(view: any): string
	local ink = view.devil or 0
	if charm or wish then
		local share, odds = Words.devil(ink > 0)
		return `A devil stays at {share}, {odds}`
	elseif ink > 0 then
		return `Devil Ink: {ink} {if ink == 1 then "forge" else "forges"} left`
	elseif (view.forges or 0) == 0 then
		return "Your first beast is rank D or better"
	end
	return "A beast you have grows closer to you"
end

-- the recipe on the anvil and the charm beside it, for the long list of chances
function Forge.now(view: any): (string, string?)
	return chosen or best(view), charm or wish
end

function Forge.build(spread: any, clean: any, api: any)
	local State = Link.State
	if not State or not State.view then
		return
	end
	if not chosen or not Rule.can(State.view, chosen) then
		chosen = best(State.view)
	end
	if not back then
		wish = nil
	end
	back = false
	sort(State.view)
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local top = Page.tabs(spread.right, Page.lootTabs, "forge", w, spread.color, api.open)
	local fuel, table9, press = Clean.new(), Clean.new(), Clean.new()
	clean:add(function()
		fuel:clean()
		table9:clean()
		press:clean()
	end)

	-- the head of the right page: all luck in one number, and the long list
	local big, small = if roomy then 34 else 23, if roomy then 21 else 16
	local headH = if roomy then 60 else 44
	local luckSign = Page.sign(spread.right, "luck", if roomy then 38 else 25, Content.rank.E.color, at(0, pad + (if roomy then 4 else 2), 0, top + (headH - (if roomy then 38 else 25)) / 2))
	luckSign.Name = "Luck"
	local luckX = pad + (if roomy then 56 else 36)
	local luckText = Make.text(spread.right, "number", big, "", C.textOnPage, { Size = at(0, w * 0.6, 0, big), Position = at(0, luckX, 0, top + headH / 2 - big + 2) })
	local fromText = Make.text(spread.right, "label", small, "", Page.quiet, { Size = at(0, w * 0.62, 0, small), Position = at(0, luckX, 0, top + headH / 2 + 3) })
	Page.details(spread.right, roomy, spread.color, top + headH / 2, w, function()
		back = true
		api.open("chances", "forge")
	end)

	local buttonH, hintH = if roomy then 74 else 50, if roomy then 34 else 21
	local listY = top + headH + (if roomy then 8 else 4)
	local listH = h + pad - buttonH - hintH - listY
	local hintText = Make.text(spread.right, "label", small, "", Page.quiet, { Size = at(0, w, 0, hintH), Position = at(0, pad, 0, listY + listH), TextXAlignment = CENTER })

	local rows: { [string]: Row } = {}
	local shape = ""
	local send: (() -> ()) -> () = function(done: () -> ())
		done()
	end
	local busy = false

	local function showChances()
		local view = State.view
		local list = Rule.byRank(Rule.odds(view, chosen :: string, charm or wish))
		local keys = {}
		for i, row in list do
			keys[i] = if row.devil then "devil" else row.rank
		end
		local sold = view.sale ~= nil and view.sale.devilInk ~= nil
		local now = table.concat(keys, " ") .. tostring(sold)
		if now ~= shape then
			-- other ranks can come out: draw the rows again, the devil across the whole page
			shape, rows = now, {}
			table9:clean()
			local page = table9:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Chances" }))
			local gap = if roomy then 7 else 4
			local devil = list[#list].devil == true
			local others = #list - (if devil then 1 else 0)
			local lines = math.ceil(others / 2) + (if devil then 1 else 0)
			local larger = if not devil then 0 elseif roomy then 0.3 else 0.6 -- the row of the devil is as much higher
			local tall = math.min((listH - gap * (lines - 1)) / (lines + larger), if roomy then 66 else 40)
			local y = listY + (listH - (lines + larger) * tall - (lines - 1) * gap) / 2
			if devil then
				rows.devil = devilRow(page, y, w, tall * (1 + larger), roomy, if sold then function()
					api.open("shop", "devilInk")
				end else nil)
				y += tall * (1 + larger) + gap
			end
			for i = 1, others do
				local row = list[others - i + 1]
				local half = (w - gap) / 2
				local alone = i == others and others % 2 == 1
				rows[row.rank] = chanceRow(page, pad + (i - 1) % 2 * (half + gap), y + (i - 1) // 2 * (tall + gap), if alone then w else half, tall, row.rank, roomy)
			end
		end
		for i, row in list do
			local mine = rows[keys[i]]
			Motion.roll(mine.units, row.units, percent, 0.5)
			Motion.to(mine.bar, "big", { Size = UDim2.fromScale(math.max(0.006, row.units / Odds.Total), 1) })
			if mine.words then
				local _, odds = Words.devil((view.devil or 0) > 0)
				mine.words.Text = odds
			end
		end
		local all, from = luckWords(view)
		luckText.Text, fromText.Text = all, from
		hintText.Text = hint(view)
	end

	local function make(times: number)
		local view = State.view
		local ok, why = Rule.can(view, chosen :: string, times, charm, view.paidLuck == true)
		if busy then
			return
		elseif not ok then
			api.toast(why, "plain")
			return
		end
		busy = true
		Link.sound("ui.spark")
		send(function()
			busy = false
			Link.sound("ui.perfect")
			Link.call(Link.Actions, "ask", "Forge", chosen, times, charm or "none")
		end)
	end

	-- a charm you do not have: ink buys one, and the shop sells more where Roblox allows it
	local function buy(page: Frame, y: number, text: number, id: string)
		local view = State.view
		local recipe, item = "charm." .. id, if id == "lucky" then "luckyInk" else "ultraLuck"
		local price, enough = Rule.ink(view, recipe), Rule.can(view, recipe)
		local sold = view.sale ~= nil and view.sale[item] ~= nil
		local half = (w - 8) / 2
		if sold then
			local row = Content.shopItem[item]
			Button.lines(Button.color(page, "", at(0, half, 0, buttonH), at(0, pad, 0, y), spread.color, function()
				api.open("shop", item)
			end), row.name, "In the shop", text)
		end
		local size, spot = at(0, if sold then half else w, 0, buttonH), at(0, if sold then pad + half + 8 else pad, 0, y)
		if enough then
			Button.lines(Button.gold(page, "", size, spot, function()
				Link.call(Link.Actions, "ask", "Forge", recipe, 1, "none")
			end, { sound = if id == "lucky" then "luck.up" else "luck.ultra" }), if sold then "Buy 1" else `Buy 1 {Content.recipe[recipe].name}`, `{Fmt.number(price)} ink`, text, { subIcon = "ink" })
		else
			Button.lines(Button.color(page, "", size, spot, C.ink:Lerp(spread.color, 0.2), function()
				api.toast("Not enough ink", "plain")
			end, { sound = "ui.no" }), if sold then "Buy 1" else `Buy 1 {Content.recipe[recipe].name}`, `{Fmt.number(view.ink)} of {Fmt.number(price)} ink`, text)
		end
	end

	local function showButtons()
		press:clean()
		local view = State.view
		local recipe = Content.recipe[chosen :: string]
		local id, need = pieceOf(recipe)
		local many = Rule.most(view, chosen :: string, charm, view.paidLuck == true)
		local page = press:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Make" }))
		local y, text = h + pad - buttonH, if roomy then 30 else 22
		if wish then
			buy(page, y, text, wish)
			return
		end
		if many < 1 then
			local lack = need - (view.loot[id] or 0)
			Button.lines(Button.gold(page, "", at(0, w, 0, buttonH), at(0, pad, 0, y), function()
				api.fight()
			end, { sound = "ui.slash" }), "Fight for more", `{lack} more {if lack == 1 then "piece" else "pieces"} for a beast`, text)
			return
		end
		local half = (w - 8) / 2
		if many > 1 then
			Button.lines(Button.color(page, "", at(0, half, 0, buttonH), at(0, pad, 0, y), Content.element.fire.main:Lerp(C.ink, 0.12), function()
				make(1)
			end), "Forge 1", `{need} pieces`, text)
		end
		Button.lines(Button.gold(page, "", at(0, if many > 1 then half else w, 0, buttonH), at(0, if many > 1 then pad + half + 8 else pad, 0, y), function()
			make(many)
		end), if many > 1 then `Forge {many}` else "Forge a beast", `{need * many} pieces`, text, { icon = "forge" })
	end

	local function showFuel()
		fuel:clean()
		send = left(fuel:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Fuel" })), spread, api, function()
			showFuel()
			showChances()
			showButtons()
		end)
	end
	showFuel()
	showChances()
	showButtons()
	clean:add(State.on("*", function(_, old)
		local loot = old.loot ~= nil or old.lucky ~= nil or old.ultra ~= nil or old.ultraBar ~= nil or old.devil ~= nil or old.paidLuck ~= nil
		if loot then
			sort(State.view)
			showFuel()
			showButtons()
		elseif wish and old.ink ~= nil then
			showButtons()
		end
		if loot or old.luck ~= nil or old.forges ~= nil or old.devil ~= nil or old.boosts ~= nil or old.sale ~= nil then
			showChances()
		end
	end))
end

return Forge
