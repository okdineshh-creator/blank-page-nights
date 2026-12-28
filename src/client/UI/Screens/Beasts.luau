--!strict
-- Your beasts. Left page: one beast with its rank, what it adds, the four steps of your bond, how far it is trained, its
-- two big attacks and the loot for the next step. Right page: all of them, your best first, as shadows until you met them.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Bond = require(Rules:WaitForChild("Bond"))
local Gifts = require(Rules:WaitForChild("Gifts"))
local Loot = require(Rules:WaitForChild("Loot"))
local Power = require(Rules:WaitForChild("Power"))
local Rule = require(Rules:WaitForChild("Forge"))
local Tiers = require(Rules:WaitForChild("Tiers"))
local Yard = require(Rules:WaitForChild("Yard"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Bar = require(Parts.Bar)
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Buy = require(Parts.Buy)
local Card = require(Parts.Card)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)
local Secret = require(Parts.Secret)
local Show = require(Parts.Show)
local Tier = require(Parts.Tier)
local Spell = require(Parts.Spell)
local Words = require(Parts.Words)

local C = Theme.Color
local at = Fit.at
local MIDDLE, CENTER, RIGHT = Vector2.new(0.5, 0.5), Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local LEAF = 12 -- beasts on one leaf
local MOST = Config.Beast.maxStar

local Beasts = {}

local function met(view: any, id: string): boolean
	return view.seen[id] == true or (view.wild[id] or 0) > 0 or view.beasts[id] ~= nil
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
		Link.call(Link.Actions, "toast", if have and need then `Win {Fmt.number(need - have)} more waves with {Gifts.beastName(beast.id, own)}` else `You and {Gifts.beastName(beast.id, own)} are one`, "plain")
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
	local cost, there, needs = Rule.starCost(view, id)
	local after = table.clone(own)
	after.star += 1
	local more = Loot.beastShare(id, after) - Loot.beastShare(id, own)
	Buy.button(page, "Enhance", size, spot, Content.rank[Loot.rankOf(id, own)].color:Lerp(C.ink, 0.12), { ok = cost ~= nil, why = "Not enough loot", loot = cost or needs, there = there }, function()
		Link.call(Link.Actions, "ask", "Enhance", id)
	end, { text = text, sound = "forge.star", more = `+{part(more)}` }).Name = "Enhance"
end

-- the left page of a devil you do not have: a shape in the dark and its exact chance
local function secret(page: Frame, spread: any, api: any): Frame
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local buttonH, rowH, gap = if roomy then 70 else 48, if roomy then 96 else 58, if roomy then 14 else 7
	local tall = h - buttonH - rowH - 2 * gap
	local panel = Page.picture(page, roomy, w, tall, Secret.magic, "Devil", "Nobody can say what it looks like")
	Secret.draw(panel, tall * 0.78, UDim2.fromScale(0.5, 0.4))
	local plate = Plate.ink(page, at(0, w, 0, rowH), at(0, pad, 0, pad + tall + gap), { alpha = 1, inset = 3, gem = 6 })
	local share, odds = Words.devil((Link.State.view.devil or 0) > 0)
	local big = rowH * 0.62
	Make.text(plate, "number", big, share, Secret.magic.light, { Size = at(0.42, 0, 1, 0), TextXAlignment = CENTER, Name = "Share" })
	Make.text(plate, "label", if roomy then 26 else 18, `{odds}\nfrom level {Secret.from} on`, C.parchment, { Size = at(0.56, 0, 1, 0), Position = UDim2.fromScale(0.44, 0) })
	Button.gold(page, "Forge beasts", at(0, w, 0, buttonH), at(0, pad, 0, h + pad - buttonH), function()
		api.open("forge")
	end, { text = if roomy then 30 else 22, icon = "forge" })
	return panel
end

-- the left page. Returns the picture, for the light when a star is added
local function one(page: Frame, spread: any, clean: any, api: any, id: string): Frame
	local view = Link.State.view
	if Secret.is(view, id) then
		return secret(page, spread, api)
	end
	local beast, own, known, tier = Content.beast[id], view.beasts[id], met(view, id), Tier.of(id)
	local magic = magicOf(id)
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local buttonH, rowH, trainH = if roomy then 70 else 48, if roomy then 62 else 41, if own then (if roomy then 38 else 24) else 0
	local gap, bondH = if roomy then 14 else 7, if own then (if roomy then 74 else 48) else 0
	local tall = h - buttonH - rowH - bondH - trainH - (if own then 4 else 2) * gap

	local panel = Page.picture(page, roomy, w, tall, magic, if known then Gifts.beastName(id, own) else "Not met yet", if own and own.name then beast.name elseif known then beast.title elseif tier then "It may follow you after a boss" else "The forge can bring it to life")
	local sign = Icon.draw(panel, Icon.ofElement(beast.element), tall * 0.86, magic.deep:Lerp(magic.main, 0.55), magic.deep, magic.deep:Lerp(magic.main, 0.28))
	sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.44, 0.42)
	local model = Make.box(panel, at(0, tall * 1.02, 0.94, 0), UDim2.fromScale(0.46, 0.47), { AnchorPoint = MIDDLE, Name = "Model" })
	clean:add(Show.model(model, "Beasts", id, UDim2.fromScale(1, 1), UDim2.new(), { dark = not known, fade = 0.12 }))

	local text = if roomy then 21 else 16
	if own then
		-- its rank in the corner, with what it adds below
		local stone = if roomy then 66 else 44
		local mark = Piece.rank(panel, Piece.seal(id, own), stone, at(1, -stone * 0.62, 0, stone * 0.62), { ZIndex = 4 })
		Motion.pop(mark, 1.25)
		-- what it is, and how well it was forged
		local devil, left = Loot.isDevil(id), stone * 1.24
		local kind, color = if tier then tier.name elseif devil then "Devil" else nil, if tier then tier.color else Content.devil.color
		if kind then
			local wide = text * (0.5 * #kind + 0.1)
			Page.chip(panel, kind, color, at(1, -left - wide / 2 - text * 0.4, 0, stone * 0.62), text, wide, { ZIndex = 4, Name = "Kind" })
			left += wide + text * 1.2
		end
		if (own.factor or 1) > 1.004 and (roomy or not kind) then
			Page.chip(panel, `Forge x{string.format("%.2f", own.factor)}`, C.gold, at(1, -left - text * 2.9, 0, stone * 0.62), text, text * 5, { ZIndex = 4, Name = "Forged" })
			left += text * 6.2
		end
		-- the level of its emblems makes it stronger, and only emblems from there enhance it
		if (own.level or 1) > 1 and (roomy or not kind) then
			Page.chip(panel, `Level {own.level}`, C.goldPale, at(1, -left - text * 2.2, 0, stone * 0.62), text, text * 3.6, { ZIndex = 4, Name = "Level" })
		end
		Page.worth(panel, roomy, 0, 0, `+{part(Loot.beastShare(id, own))}`, "power", true, stone * 1.18)
	elseif tier then
		-- which kind it is. How likely it is stands below
		local stone = if roomy then 66 else 44
		Piece.rank(panel, tier.id, stone, at(1, -stone * 0.62, 0, stone * 0.62), { ZIndex = 4 })
		Page.loud(panel, "label", text, tier.name, tier.light, { Size = at(0, 130, 0, text), Position = at(1, -138, 0, stone * 1.18), TextXAlignment = RIGHT, ZIndex = 4 })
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
		Make.text(page, "body", if roomy then 23 else 17, if tier then `Boss {Tiers.chance("mid")}%, last boss {Tiers.chance("captain")}%. {if Tier.met(Link.State.view) then "Luck changes nothing here." else "Your first last boss always brings a beast."}` else "Better loot and more luck bring better beasts.", C.textOnPage, { Size = at(0, w, 0, rowH), Position = at(0, pad, 0, y), TextWrapped = true })
	end

	local bottom = h + pad - buttonH
	local words = if roomy then 30 else 22
	if not own and tier then
		Button.ink(page, "Details", at(0, half, 0, buttonH), at(0, pad, 0, bottom), function()
			api.open("chances", "boss")
		end, { text = words * 0.85, icon = "info" }).Name = "Details"
		Button.gold(page, "Fight", at(0, half, 0, buttonH), at(0, pad + half + 8, 0, bottom), api.fight, { text = words, icon = "burst" })
		return panel
	elseif not own then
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

-- all beasts: yours by rank, then the others. The devils you do not have share one place at the end
local function sorted(view: any): { any }
	local list: { any } = {}
	local hidden = false
	for _, beast in Content.beasts :: { any } do
		local dark = Secret.is(view, beast.id)
		if not (dark and hidden) then
			table.insert(list, beast)
		end
		hidden = hidden or dark
	end
	local place: { [string]: number } = {}
	for i, beast in list do
		local own = view.beasts[beast.id]
		local order = if own then Loot.grade(beast.id, own).order else 0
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
	local leaf = 0 -- the leaf that is open, 0 = not chosen yet
	local all: () -> ()
	all = function()
		grid:clean()
		table.clear(cards)
		local view = State.view
		local page = grid:add(Make.box(right, UDim2.fromScale(1, 1), nil, { Name = "All" }))
		local list, count = sorted(view), 0
		for _ in view.beasts do
			count += 1
		end
		local size = if roomy then 21 else 17
		-- more than one page can hold are on leaves, and the first one to open has the beast you look at
		local leaves = math.ceil(#list / LEAF)
		if leaf == 0 then
			leaf = 1
			for i, beast in list do
				if beast.id == chosen then
					leaf = math.ceil(i / LEAF)
				end
			end
		end
		leaf = math.clamp(leaf, 1, leaves)
		local high = if leaves > 1 then 40 else size
		Page.label(page, `Your beasts, {count} of {#list}`, pad + 1, top - 2, w, { TextSize = Fit.px(size), Size = at(0, w * 0.6, 0, high) })
		if leaves > 1 then
			Page.turner(page, `{leaf}/{leaves}`, pad + w * 0.56, top - 2, w * 0.44, high, spread.color, leaf > 1, leaf < leaves, function(way)
				leaf += way
				all()
			end)
		end
		local gridY = top + high + (if roomy then 8 else 3)
		local gap = if roomy then 10 else 7
		local across = if #list > 9 then 4 else 3
		local rows = if leaves > 1 then LEAF // across else math.ceil(#list / across)
		local cw, ch = (w - gap * (across - 1)) / across, (h + pad - gridY - gap * (rows - 1)) / rows
		for n = (leaf - 1) * LEAF + 1, math.min(leaf * LEAF, #list) do
			local beast, i = list[n], n - (leaf - 1) * LEAF
			local own, dark = view.beasts[beast.id], Secret.is(view, beast.id)
			local card = Card.new(page, grid, {
				secret = dark, kind = "Beasts", id = beast.id, x = pad + (i - 1) % across * (cw + gap), y = gridY + (i - 1) // across * (ch + gap), w = cw, h = ch,
				magic = magicOf(beast.id), name = if dark then "Devil" else Gifts.beastName(beast.id, own), met = met(view, beast.id), veil = own == nil and not dark,
				rank = if own then Piece.seal(beast.id, own) else nil, star = if own then own.star else nil, level = if own then own.level else nil, wait = 0.06 + 0.04 * i, still = true,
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
