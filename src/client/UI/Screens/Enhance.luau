--!strict
-- Enhance. Left page: the beast at your side, right page: your grimoire. Each one large, with what it is worth now, what
-- the next step makes of it, and one button with the price. A tap on the picture leads to all the others.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Loot = require(Rules:WaitForChild("Loot"))
local Power = require(Rules:WaitForChild("Power"))
local Rule = require(Rules:WaitForChild("Forge"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Buy = require(Parts.Buy)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)
local Show = require(Parts.Show)

local C = Theme.Color
local at = Fit.at
local MIDDLE, CENTRE = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)

local Enhance = {}

-- one of the two: what is seen, its number before and after, and the price of the step. price nil = it is complete
type One = {
	kind: string, id: string, magic: any, name: string, line: string, tier: number?, page: string,
	from: string, to: string, price: Buy.Price?, ask: () -> (),
}

local function percent(share: number): string
	return "+" .. Fmt.percent(math.floor(share * 1000 + 0.5) / 1000)
end

local function beastOf(view: any): One?
	local id = view.beast
	local own = view.beasts[id]
	if not own then
		return nil
	end
	local beast, devil = Content.beast[id], Loot.isDevil(id)
	local cost, there, needs = Rule.starCost(view, id)
	local after = table.clone(own)
	after.star += 1
	return {
		kind = "Beasts", id = id, name = beast.name, line = if (own.level or 1) > 1 then `Your beast, level {own.level}` else "Your beast", page = "beasts",
		magic = if devil then { main = Content.devil.color, light = Content.devil.light, deep = Content.devil.deep } else Content.element[beast.element],
		from = percent(Loot.beastShare(id, own)), to = if needs then percent(Loot.beastShare(id, after)) else "",
		price = if needs then { ok = cost ~= nil, why = "Not enough loot", loot = cost or needs, there = there } else nil,
		ask = function()
			Link.call(Link.Actions, "ask", "Enhance", id)
		end,
	}
end

local function bookOf(view: any): One
	local book, level = Content.book[view.book], view.bookLevel
	local full = level >= Config.Book.maxLevel
	return {
		kind = "Grimoires", id = book.id, name = book.name, line = `Your grimoire, level {level}`, page = "book", tier = Show.tier(level), magic = Content.element[book.element],
		from = string.format("x%.2f", Power.bookLevel(level)), to = if full then "" else string.format("x%.2f", Power.bookLevel(level + 1)),
		price = if full then nil else { ok = view.ink >= view.bookPrice, why = "Not enough ink", ink = view.bookPrice },
		ask = function()
			Link.call(Link.Actions, "upgradeBook")
		end,
	}
end

-- draws one of them from top downwards. Returns what lights it up when the step is done
local function draw(page: Frame, spread: any, clean: any, api: any, one: One, top: number, mark: ((Frame) -> ())?): () -> ()
	local pad, roomy = Page.pad, spread.roomy
	local w, bottom = spread.w - 2 * pad, spread.h - pad
	local buttonH, rowH, gap = if roomy then 76 else 50, if roomy then 84 else 52, if roomy then 12 else 7
	local tall = bottom - top - buttonH - rowH - 2 * gap
	local panel = Page.picture(page, roomy, w, tall, one.magic, one.name, one.line)
	panel.Position = at(0, pad, 0, top)
	local model = Make.box(panel, at(0, tall * 1.1, 1.02, 0), UDim2.fromScale(0.5, 0.46), { AnchorPoint = MIDDLE, Name = "Model" })
	clean:add(Show.model(model, one.kind, one.id, UDim2.fromScale(1, 1), UDim2.new(), { tier = one.tier }))
	if one.kind == "Grimoires" and Motion.idle() then
		Motion.sway(model, 1.7, { Position = UDim2.new(0.5, 0, 0.46, -5) })
	end
	if mark then
		mark(panel)
	end
	local all = Button.bare(panel, UDim2.fromScale(1, 1), UDim2.new(), function()
		api.open(one.page)
	end, nil, "ui.page")
	all.Name, all.ZIndex = "All", 6

	-- the two numbers
	local plate = Plate.ink(page, at(0, w, 0, rowH), at(0, pad, 0, top + tall + gap), { alpha = 1, inset = 3, gem = 6, color = one.magic.deep:Lerp(C.ink, 0.55) })
	local line = Make.box(plate, UDim2.fromScale(1, 1), nil, { Name = "Numbers" })
	local huge = rowH * 0.74
	Make.list(line, true, huge * 0.34, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	Make.word(line, "number", huge * (if one.to == "" then 1 else 0.86), one.from, C.white, { LayoutOrder = 1 })
	if one.to ~= "" then
		Icon.draw(line, "right", huge * 0.6, C.gold, C.ink).LayoutOrder = 2
		Make.word(line, "number", huge, one.to, C.gold, { LayoutOrder = 3 })
	end

	local size, spot, text = at(0, w, 0, buttonH), at(0, pad, 0, bottom - buttonH), if roomy then 36 else 26
	if one.price then
		Buy.button(page, "Enhance", size, spot, one.magic.main, one.price, one.ask, { text = text, wide = true, sound = "forge.star" }).Name = "Enhance" .. one.kind
	else
		Button.ink(page, "Complete", size, spot, function() end, { text = text * 0.9, icon = "check", color = C.gold }).Active = false
	end
	return function()
		Burst.sparks(panel, CENTRE, one.magic.light, { count = 24, reach = tall * 0.9, size = 13 })
		Burst.ring(panel, CENTRE, C.goldPale, tall * 0.4, tall * 1.7, 0.45, 6)
		Motion.pop(model, 1.25)
		Motion.beat(line, 1.2)
	end
end

function Enhance.build(spread: any, clean: any, api: any)
	local State = Link.State
	if not State or not State.view or State.view.book == "" then
		return
	end
	local inner = Clean.new()
	clean:add(function()
		inner:clean()
	end)
	local pad, roomy = Page.pad, spread.roomy
	local w = spread.w - 2 * pad
	local top = Page.tabs(spread.right, Page.lootTabs, "enhance", w, spread.color, api.open)

	local function both(): (() -> (), () -> ())
		inner:clean()
		local view = State.view
		local left, right = inner:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Beast" })), inner:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Book" }))
		local mine = beastOf(view)
		local head = pad + (if roomy then 58 else 34)
		Page.title(left, "Enhance", if spread.clear > 0 then spread.clear + 8 else pad, pad - 3, if roomy then 44 else 30, w)
		local first: () -> () = function() end
		if mine then
			local own = view.beasts[mine.id]
			first = draw(left, spread, inner, api, mine, head, function(panel)
				local stone = if roomy then 62 else 42
				Piece.rank(panel, if Loot.isDevil(mine.id) then "devil" else own.rank, stone, at(1, -stone * 0.62, 0, stone * 0.62), { ZIndex = 4 })
				Page.stars(panel, own.star, Config.Beast.maxStar, at(0, if roomy then 14 else 9, 0, if roomy then 22 else 15), if roomy then 22 else 15)
			end)
		else
			local free = spread.h - pad - head
			local sign = Icon.draw(left, "beast", free * 0.45, C.goldDeep, C.parchment, C.oldPage)
			sign.AnchorPoint, sign.Position = MIDDLE, at(0, pad + w / 2, 0, head + free * 0.34)
			Button.gold(left, "Forge a beast", at(0, w * 0.7, 0, if roomy then 72 else 52), at(0, pad + w * 0.15, 0, head + free * 0.68), function()
				api.open("forge")
			end, { text = if roomy then 32 else 23, icon = "forge" })
		end
		return first, draw(right, spread, inner, api, bookOf(view), top)
	end
	both()
	clean:add(State.on("*", function(view: any, old: any)
		if old.beasts == nil and old.beast == nil and old.loot == nil and old.ink == nil and old.bookLevel == nil and old.book == nil then
			return
		end
		local beast, book = both()
		local was, now = old.beasts and old.beasts[view.beast], view.beasts[view.beast]
		if was and now and now.star > was.star then
			beast()
		end
		if old.bookLevel ~= nil and view.bookLevel > old.bookLevel then
			book()
			Link.sound("ui.level")
		end
	end))
end

return Enhance
