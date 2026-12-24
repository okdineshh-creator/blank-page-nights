--!strict
-- Your beasts. Left page: one beast with its rank, what it adds, the four steps of your bond, how far it is trained, its
-- two big attacks and the loot for the next step. Right page: all of them, your best first, as shadows until you met them.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Bond = require(Rules:WaitForChild("Bond"))
local Loot = require(Rules:WaitForChild("Loot"))
local Power = require(Rules:WaitForChild("Power"))
local Rule = require(Rules:WaitForChild("Forge"))
local Yard = require(Rules:WaitForChild("Yard"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Bar = require(Parts.Bar)
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Card = require(Parts.Card)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)
local Show = require(Parts.Show)
local Spell = require(Parts.Spell)

local C = Theme.Color
local at = Fit.at
local MIDDLE, CENTER, RIGHT = Vector2.new(0.5, 0.5), Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local MOST = Config.Beast.maxStar

local Beasts = {}

local function met(view: any, id: string): boolean
	return view.seen[id] == true or (view.wild[id] or 0) > 0 or view.beasts[id] ~= nil
end

-- the stone it wears: its rank, or the eye of the devil
local function seal(id: string, own: any): string
	return if Loot.isDevil(id) then "devil" else own.rank
end

-- the colours of its magic. The devil has its own
local function magicOf(id: string): any
	if Loot.isDevil(id) then
		local devil = Content.devil
		return { id = Content.beast[id].element, main = devil.color, light = devil.light, deep = devil.deep }
	end
	return Content.element[Content.beast[id].element]
end

-- the ranks it can be born with, the best first
local function born(id: string): { string }
	local list = {}
	for i = #Content.ranks, 1, -1 do
		if (Content.grind.Beast.born[Content.ranks[i].id] or {})[id] then
			table.insert(list, Content.ranks[i].id)
		end
	end
	return if Loot.isDevil(id) then { "devil" } else list
end

-- The bond with it: a road with four steps, filled as far as you came together. A tap says how to go on
local function bond(page: Frame, roomy: boolean, y: number, w: number, h: number, beast: any, own: any, magic: any)
	local b = Button.bare(page, at(0, w, 0, h), at(0, Page.pad, 0, y), function()
		local have, need = Bond.progress(own)
		Link.call(Link.Actions, "toast", if have and need then `Win {Fmt.number(need - have)} more waves with {beast.name}` else `You and {beast.name} are one`, "plain")
	end, nil, "ui.page")
	b.Name = "Bond"
	local panel = Plate.panel(b, UDim2.fromScale(1, 1), UDim2.new(), magic.deep:Lerp(C.ink, 0.45), 1.8)
	panel.ClipsDescendants = true
	Plate.rays(panel, at(0, w * 2, 0, w * 2), at(0, -w, 0.5, -w), magic.main, 0.16, 16)
	local gem, text, rail = if roomy then 36 else 24, if roomy then 18 else 14, if roomy then 9 else 6
	local column, line = w / MOST, h * 0.42
	local have, need = Bond.progress(own)
	for i = 1, MOST do
		local middle = (i - 0.5) * column
		local from = if i == 1 then 8 else middle - column + gem * 0.62
		local share = if i <= own.star then 1 elseif i == own.star + 1 and have and need then have / need else 0
		local long = middle - gem * 0.62 - from
		Bar.new(panel, long, rail, at(0, from, 0, line - rail / 2), { color = magic.main, light = magic.light, border = 1.4 }):set(share, true)
		if share > 0 and share < 1 then
			Page.loud(panel, "number", text, `{math.floor(share * 100)}%`, C.goldPale, { Size = at(0, long, 0, text), Position = at(0, from, 0, line - rail / 2 - text - 1), TextXAlignment = CENTER, ZIndex = 5 })
		end
		-- the stone of the step
		local reached = i <= own.star
		local spot = at(0, middle, 0, line)
		Plate.gem(panel, spot, gem * 1.12, if reached then C.gold else C.ink, { ZIndex = 4 })
		local stone = Plate.gem(panel, spot, gem, if reached then magic.main else C.night, { ZIndex = 4 })
		local sign = Icon.draw(panel, Page.bondSigns[i], gem * 0.5, if reached then Make.over(magic.main) else C.oldPage, stone.BackgroundColor3)
		sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, spot, 5
		Page.loud(panel, "label", text, Bond.name(i) or "", if reached then C.white elseif i == own.star + 1 then C.goldPale else C.oldPage, { Size = at(0, column, 0, text), Position = at(0, middle - column / 2, 1, -text - (if roomy then 5 else 3)), TextXAlignment = CENTER, ZIndex = 5 })
	end
end

-- a share of power with one digit behind the point, "56.9%"
local function part(share: number): string
	return Fmt.percent(math.floor(share * 1000 + 0.5) / 1000)
end

-- how far it is trained, as a button that leads to the training yard
local function trained(page: Frame, roomy: boolean, y: number, w: number, h: number, own: any, color: Color3, fn: () -> ())
	local b = Button.bare(page, at(0, w, 0, h), at(0, Page.pad, 0, y), fn, nil, "ui.page")
	b.Name = "Trained"
	local size = if roomy then 21 else 16
	local level, into, need = Yard.beastLevel(own)
	Page.sign(b, "train", h * 0.82, color, at(0, h * 0.09, 0, h * 0.09))
	local left, nameW, endW = h * 1.24, if roomy then 142 else 98, if roomy then 66 else 48
	Make.text(b, "label", size, `Trained level {level}`, C.textOnPage, { Size = at(0, nameW, 1, 0), Position = at(0, left, 0, 0) })
	local rail = if roomy then 14 else 9
	Bar.new(b, w - left - nameW - endW, rail, at(0, left + nameW, 0.5, -rail / 2), { color = color, border = 1.6 }):set(into / need, true)
	Make.text(b, "number", size, `x{string.format("%.2f", Yard.beastTimes(own))}`, C.textOnPage, { Size = at(0, endW, 1, 0), Position = at(1, -endW, 0, 0), TextXAlignment = RIGHT })
end

-- the button for the next step of the bond, with the loot it takes and what it brings
local function enhance(page: Frame, roomy: boolean, size: UDim2, spot: UDim2, id: string, own: any, text: number)
	local view = Link.State.view
	local needs = Rule.starNeeds(view, id) or {}
	local cost, there = Loot.cover(view.loot, needs)
	local color = Content.rank[own.rank].color
	local b = Button.color(page, "", size, spot, if cost then color:Lerp(C.ink, 0.12) else C.ink:Lerp(color, 0.26), function()
		if Loot.cover(Link.State.view.loot, needs) then
			Link.call(Link.Actions, "ask", "Enhance", id)
		else
			Link.call(Link.Actions, "toast", "Not enough loot", "plain")
		end
	end, { sound = if cost then "forge.star" else "ui.no" })
	b.Name = "Enhance"
	local face = b:FindFirstChild("Paint", true) :: Frame
	local ink = Make.over(face.BackgroundColor3)
	Make.text(face, "number", text, "Raise the bond", ink, { Size = at(1, 0, 0, text), Position = at(0, 0, 0.5, -text), TextXAlignment = CENTER, ZIndex = 2 })
	local small = text * 0.76
	local row = Make.box(face, at(1, 0, 0, small), at(0, 0, 0.5, 2), { ZIndex = 2 })
	Make.list(row, true, small * 0.36, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	for i, heap in Piece.heaps(cost or needs) do
		if i <= 2 then
			local back = Content.lootItem[heap.id].color:Lerp(C.ink, 0.6)
			local gem = Make.box(row, at(0, small, 0, small), nil, { LayoutOrder = i * 2 })
			Plate.gem(gem, UDim2.fromScale(0.5, 0.5), small * 1.24, back)
			local sign = Piece.sign(gem, heap.id, small * 0.68, back)
			sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, UDim2.fromScale(0.5, 0.5), 3
			Make.word(row, "number", small, if cost then Fmt.number(heap.n) else `{Fmt.number(there[heap.id])}/{Fmt.number(heap.n)}`, ink, { LayoutOrder = i * 2 + 1 })
		end
	end
	local more = Loot.beastShare(id, { rank = own.rank, star = own.star + 1, factor = own.factor }) - Loot.beastShare(id, own)
	Make.word(row, "label", small, `{if roomy then "for " else ""}+{part(more)}`, ink, { LayoutOrder = 9 })
end

-- the left page. Returns the picture, for the light when a star is added
local function one(page: Frame, spread: any, clean: any, api: any, id: string): Frame
	local view = Link.State.view
	local beast, own, known = Content.beast[id], view.beasts[id], met(view, id)
	local magic = magicOf(id)
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local buttonH, rowH, trainH = if roomy then 70 else 48, if roomy then 62 else 41, if own then (if roomy then 38 else 24) else 0
	local gap, bondH = if roomy then 14 else 7, if own then (if roomy then 74 else 48) else 0
	local tall = h - buttonH - rowH - bondH - trainH - (if own then 4 else 2) * gap

	local panel = Page.picture(page, roomy, w, tall, magic, if known then beast.name else "Not met yet", if known then beast.title else "The forge can bring it to life")
	local sign = Icon.draw(panel, Icon.ofElement(beast.element), tall * 0.86, magic.deep:Lerp(magic.main, 0.55), magic.deep, magic.deep:Lerp(magic.main, 0.28))
	sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.44, 0.42)
	local model = Make.box(panel, at(0, tall * 1.02, 0.94, 0), UDim2.fromScale(0.46, 0.47), { AnchorPoint = MIDDLE, Name = "Model" })
	clean:add(Show.model(model, "Beasts", id, UDim2.fromScale(1, 1), UDim2.new(), { dark = not known, fade = 0.12 }))

	local text = if roomy then 21 else 16
	if own then
		-- its rank in the corner, with what it adds below
		local stone = if roomy then 66 else 44
		local mark = Piece.rank(panel, seal(id, own), stone, at(1, -stone * 0.62, 0, stone * 0.62), { ZIndex = 4 })
		Motion.pop(mark, 1.25)
		-- what it is, and how well it was forged
		local devil, left = Loot.isDevil(id), stone * 1.24
		if devil then
			Page.chip(panel, "Devil", Content.devil.color, at(1, -left - text * 1.7, 0, stone * 0.62), text, text * 2.6, { ZIndex = 4 })
			left += text * 3.8
		end
		if (own.factor or 1) > 1.004 and (roomy or not devil) then
			Page.chip(panel, `Forge x{string.format("%.2f", own.factor)}`, C.gold, at(1, -left - text * 2.9, 0, stone * 0.62), text, text * 5, { ZIndex = 4, Name = "Forged" })
		end
		Page.worth(panel, roomy, 0, 0, `+{part(Loot.beastShare(id, own))}`, "power", true, stone * 1.18)
	else
		-- the ranks it can be born with
		local stone = if roomy then 40 else 27
		local ranks = born(id)
		for i, rank in ranks do
			Piece.rank(panel, rank, stone, at(1, -stone * (0.72 + (#ranks - i) * 0.98), 0, stone * 0.74), { ZIndex = 4 })
		end
		if #ranks > 0 then
			Page.loud(panel, "label", text, if #ranks > 1 then "Can be born as" else "Always born as", C.parchment, { Size = at(0, 130, 0, text), Position = at(1, -138, 0, stone * 1.42), TextXAlignment = RIGHT, ZIndex = 4 })
		end
	end

	local y = pad + tall + gap
	if own then
		bond(page, roomy, y, w, bondH, beast, own, magic)
		y += bondH + gap
		trained(page, roomy, y, w, trainH, own, magic.main:Lerp(C.ink, 0.1), function()
			api.open("train")
		end)
		y += trainH + gap
	end
	local half = (w - 8) / 2
	if known then
		Spell.cell(page, roomy, "special", beast.special, magic, pad, y, half, rowH)
		Spell.cell(page, roomy, "ultimate", beast.ultimate, magic, pad + half + 8, y, half, rowH)
	else
		Make.text(page, "body", if roomy then 23 else 17, "Better loot and more luck bring better beasts.", C.textOnPage, { Size = at(0, w, 0, rowH), Position = at(0, pad, 0, y), TextWrapped = true })
	end

	local bottom = h + pad - buttonH
	local words = if roomy then 30 else 22
	if not own then
		Button.gold(page, "Forge beasts", at(0, w, 0, buttonH), at(0, pad, 0, bottom), function()
			api.open("forge")
		end, { text = words, icon = "forge" })
		return panel
	end
	local full = own.star >= MOST
	local size, spot = at(0, if full then w else half, 0, buttonH), at(0, if full then pad else pad + half + 8, 0, bottom)
	if not full then
		enhance(page, roomy, at(0, half, 0, buttonH), at(0, pad, 0, bottom), id, own, words)
	end
	if view.beast == id then
		Button.ink(page, "At your side", size, spot, function() end, { text = words * 0.85, icon = "check", color = C.gold }).Active = false
	else
		Button.gold(page, if Power.secondBeast(view) == id then "Put it first" else "Take it along", size, spot, function()
			Link.call(Link.Actions, "equipBeast", id)
		end, { text = words * (if full then 1 else 0.9), sound = "ui.take" })
	end
	return panel
end

-- all beasts: yours by rank, then the others
local function sorted(view: any): { any }
	local list: { any } = table.clone(Content.beasts) :: any
	local place: { [string]: number } = {}
	for i, beast in list do
		local own = view.beasts[beast.id]
		local order = if not own then 0 elseif Loot.isDevil(beast.id) then 9 else Content.rank[own.rank].order
		place[beast.id] = order * 1000 + (if own then own.star * 100 else 0) - i
	end
	table.sort(list, function(a: any, b: any)
		return place[a.id] > place[b.id]
	end)
	return list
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

	-- the one you asked for, the one you use, or your best
	local chosen: string = if type(detail) == "string" and Content.beast[detail] then detail else State.view.beast
	if not Content.beast[chosen] then
		chosen = sorted(State.view)[1].id
	end

	local inner, grid = Clean.new(), Clean.new()
	clean:add(function()
		inner:clean()
		grid:clean()
	end)
	local cards: { [string]: Card.Card } = {}
	local function left(again: boolean, star: boolean?)
		inner:clean()
		local page = inner:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Beast" }))
		local panel = one(page, spread, inner, api, chosen)
		if star then
			local color = magicOf(chosen).light
			Burst.sparks(panel, UDim2.fromScale(0.46, 0.45), color, { count = 18, reach = 130, size = 9, z = 5 })
			Burst.ring(panel, UDim2.fromScale(0.46, 0.45), C.goldPale, 40, 230, 0.5, 5)
		elseif again then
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
		local list, count = sorted(view), 0
		for _ in view.beasts do
			count += 1
		end
		local size = if roomy then 21 else 17
		Page.label(page, `Your beasts, {count} of {#list}`, pad + 1, top - 2, w, { TextSize = Fit.px(size) })
		local gridY = top + size + (if roomy then 8 else 3)
		local gap = if roomy then 10 else 7
		local across = if #list > 9 then 4 else 3
		local rows = math.ceil(#list / across)
		local cw, ch = (w - gap * (across - 1)) / across, (h + pad - gridY - gap * (rows - 1)) / rows
		for i, beast in list do
			local own = view.beasts[beast.id]
			local card = Card.new(page, grid, {
				kind = "Beasts", id = beast.id, x = pad + (i - 1) % across * (cw + gap), y = gridY + (i - 1) // across * (ch + gap), w = cw, h = ch,
				magic = magicOf(beast.id), name = beast.name, met = met(view, beast.id), veil = own == nil,
				rank = if own then seal(beast.id, own) else nil, star = if own then own.star else nil, wait = 0.06 + 0.04 * i, still = true,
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

	clean:add(State.on("*", function(view: any, old: any)
		if old.beasts ~= nil or old.wild ~= nil or old.seen ~= nil then
			local before, now = old.beasts and old.beasts[chosen], view.beasts[chosen]
			all()
			left(false, before ~= nil and now ~= nil and now.star > before.star)
		elseif old.beast ~= nil then
			for id, card in cards do
				card.use(id == view.beast)
				if id == view.beast then
					card.beat()
				end
			end
			left(false)
		elseif old.loot ~= nil then
			left(false)
		end
	end))
end

return Beasts
