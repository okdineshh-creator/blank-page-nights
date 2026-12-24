--!strict
-- The shop. Right page: everything for sale in two groups. Left page: exactly what the chosen thing does, its live
-- price and one button. Nothing blinks or runs out, and things that are not for sale are never shown.
local MarketplaceService = game:GetService("MarketplaceService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Bar = require(Parts.Bar)
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Plate = require(Parts.Plate)
local Timers = require(Parts.Timers)

local C = Theme.Color
local at = Fit.at
local CENTER = Enum.TextXAlignment.Center
local MIDDLE = Vector2.new(0.5, 0.5)
local ROBUX = utf8.char(0xE002) -- Roblox draws its own sign for this letter

local Shop = {}

-- each thing gets the colours of one kind of magic
local LOOK = { ink = "ink", xp = "storm", power = "fire", allies = "water", beast = "earth", crown = "sound", up = "frost", map = "air", gift = "glass", hourglass = "paper" }
local function magicOf(item: any): any
	return Content.element[LOOK[item.icon] or "ink"]
end

-- what is for sale, in order. Things without a product id are left out
local function onSale(group: string?): { any }
	local out: { any } = {}
	for _, item in ((Content :: any).shop or {}) :: { any } do
		if (item.productId or 0) ~= 0 and (group == nil or (item.kind == "pass") == (group == "pass")) then
			table.insert(out, item)
		end
	end
	table.sort(out, function(a: any, b: any): boolean
		return a.order < b.order
	end)
	return out
end

local function owned(view: any, item: any): boolean
	return item.kind == "pass" and view.owned ~= nil and view.owned[item.id] == true
end
-- false when this player cannot buy it now, for example because of a limit
local function buyable(view: any, item: any): boolean
	return view.sale == nil or view.sale[item.id] ~= false and (view.sale[item.id] == true or next(view.sale) == nil)
end

-- ───────────── live prices ─────────────
local KEEP = 300 -- seconds a price is trusted
local prices: { [string]: { robux: number, at: number } } = {}
-- calls fn with the price for this player, or with nothing when Roblox does not answer
local function price(item: any, fn: (number?) -> ())
	local known = prices[item.id]
	if known and os.clock() - known.at < KEEP then
		fn(known.robux)
		return
	end
	task.spawn(function()
		local ok, info = pcall(function(): any
			return MarketplaceService:GetProductInfoAsync(item.productId, if item.kind == "pass" then Enum.InfoType.GamePass else Enum.InfoType.Product)
		end)
		local robux = if ok and type(info) == "table" then info.PriceInRobux else nil
		if type(robux) == "number" then
			prices[item.id] = { robux = robux, at = os.clock() }
			fn(robux)
		else
			fn(nil)
		end
	end)
end

-- ───────────── left page: one thing ─────────────
-- the short facts under the words: how long it lasts and who gets it
local function facts(item: any): { { icon: string, word: string } }
	local out = {}
	if item.kind == "pass" then
		table.insert(out, { icon = "crown", word = "Keep it forever" })
	elseif item.seconds then
		table.insert(out, { icon = "hourglass", word = if item.seconds % 3600 == 0 then (if item.seconds == 3600 then "1 hour" else `{item.seconds // 3600} hours`) else `{item.seconds // 60} minutes` })
	else
		table.insert(out, { icon = "power", word = "Works at once" })
	end
	if item.group == "server" then
		table.insert(out, { icon = "allies", word = "Everyone in this server" })
	end
	return out
end

local function one(page: Frame, spread: any, clean: any, item: any)
	local view = Link.State.view
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local magic = magicOf(item)
	local tall = math.floor(h * (if roomy then 0.47 else 0.43))
	local mine = owned(view, item)

	local panel = Plate.panel(page, at(0, w, 0, tall), at(0, pad, 0, pad), magic.deep)
	panel.ClipsDescendants = true
	Plate.rays(panel, UDim2.fromScale(1.5, 1.7), UDim2.fromScale(0, -0.37), magic.main, 0.36, 7)
	-- the sign sits in a cut stone that turns to the light
	local gem = tall * 0.78
	local stone = Make.box(panel, at(0, gem, 0, gem), at(0.755, 0, 0.48, 0), { AnchorPoint = MIDDLE, Name = "Stone" })
	Plate.gem(stone, UDim2.fromScale(0.5, 0.5), gem, C.ink)
	Plate.gem(stone, UDim2.fromScale(0.5, 0.5), gem * 0.92, C.gold)
	Plate.gem(stone, UDim2.fromScale(0.5, 0.5), gem * 0.84, C.ink)
	local heart = Plate.gem(stone, UDim2.fromScale(0.5, 0.5), gem * 0.77, magic.main)
	Make.blend(heart, 45, C.white, C.white:Lerp(magic.deep, 0.75))
	local sign = Icon.draw(stone, item.icon, gem * 0.4, C.white, magic.main, magic.light)
	sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.5)
	Motion.pop(stone, 0.8)
	Motion.sway(stone, 1.9, { Position = at(0.755, 0, 0.48, -4) })
	local shade = Make.box(panel, UDim2.fromScale(1, 0.55), UDim2.fromScale(0, 0.45), { BackgroundColor3 = C.ink, ZIndex = 2 })
	Make.fade(shade, 90, { 0, 0, 1, 0.8 })
	local letters = if roomy then 54 else 35
	Page.loud(panel, "title", letters, item.name, C.white, { Size = at(1, -20, 0, letters), Position = at(0, 11, 1, -letters - (if roomy then 31 else 23)), ZIndex = 3 })
	Page.loud(panel, "label", if roomy then 21 else 16, item.line, C.goldPale, { Size = at(1, -20, 0, 24), Position = at(0, 12, 1, if roomy then -33 else -26), ZIndex = 3 })

	-- exactly what it does
	local buttonH = if roomy then 66 else 48
	local y = pad + tall + (if roomy then 18 else 9)
	local factsH = if roomy then 34 else 24
	local textH = h + pad - buttonH - (if roomy then 22 else 9) - factsH - y
	Make.text(page, "body", if roomy then 23 else 17, item.detail, C.textOnPage, { Size = at(0, w, 0, textH), Position = at(0, pad, 0, y), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
	local row = Make.box(page, at(0, w, 0, factsH), at(0, pad, 0, y + textH), { Name = "Facts" })
	Make.list(row, true, 6)
	for i, fact in facts(item) do
		if i > 1 then
			Make.box(row, at(0, 6, 0, 1))
		end
		local size = if roomy then 21 else 16
		Icon.draw(row, fact.icon, size * 1.05, C.goldDeep, C.parchment)
		Make.word(row, "label", size, fact.word, C.goldDeep)
	end

	local size, spot = at(0, w, 0, buttonH), at(0, pad, 0, h + pad - buttonH)
	local running = item.seconds ~= nil and Timers.left(item.id) > 0
	if running then
		-- how long the one you bought still lasts, over the button
		local bar = Bar.new(page, w * 0.42, if roomy then 14 else 10, at(0, pad + w * 0.58, 0, y + textH + factsH * 0.62), { color = magic.main, light = magic.light, border = 1.4 })
		local left = Make.text(page, "number", if roomy then 20 else 15, "", C.textOnPage, { Size = at(0, w * 0.42, 0, 18), Position = at(0, pad + w * 0.58, 0, y + textH + factsH * 0.62 - 18), TextXAlignment = CENTER })
		clean:add(Motion.each(bar.frame, function()
			local seconds = Timers.left(item.id)
			left.Text = if seconds > 0 then `{Fmt.time(seconds)} left` else "Finished"
			bar:set(seconds / item.seconds, true)
		end))
	end
	if mine then
		local b = Button.ink(page, "Yours", size, spot, function() end, { text = if roomy then 28 else 21, icon = "check", color = C.gold })
		b.Active = false
	elseif not buyable(view, item) then
		Button.enable(Button.ink(page, "Not for sale right now", size, spot, function() end, { text = if roomy then 26 else 19 }), false)
	else
		local b = Button.gold(page, "Buy", size, spot, function()
			Link.call(Link.Actions, "buy", item.id)
		end, { text = if roomy then 34 else 25 })
		local words = b:FindFirstChild("Words", true) :: TextLabel
		price(item, function(robux)
			if words.Parent then
				words.Text = if robux then `Buy for {ROBUX} {Fmt.number(robux)}` else "See the price"
			end
		end)
	end
end

-- ───────────── right page: everything ─────────────
type Tag = { edge: UIStroke, box: TextButton }
local function tag(page: Frame, item: any, x: number, y: number, w: number, h: number, fn: () -> ()): Tag
	local view = Link.State.view
	local magic = magicOf(item)
	local b = Button.bare(page, at(0, w, 0, h), at(0, x, 0, y), fn, nil, "ui.page")
	b.Name = item.name
	local panel = Plate.panel(b, UDim2.fromScale(1, 1), UDim2.new(), magic.deep, 2)
	panel.ClipsDescendants = true
	Plate.rays(panel, UDim2.fromScale(1.2, 2), UDim2.fromScale(-0.38, -0.5), magic.main, 0.3, 6)
	local shade = Make.box(panel, UDim2.fromScale(0.75, 1), UDim2.fromScale(0.25, 0), { BackgroundColor3 = C.ink })
	Make.fade(shade, 0, { 0, 0, 0.35, 0.66, 1, 0.82 })
	local gem = math.min(h * 0.86, w * 0.36)
	local spot = at(0, gem / 2 + h * 0.07, 0.5, 0)
	Plate.gem(b, spot, gem, C.ink)
	Plate.gem(b, spot, gem * 0.88, C.gold)
	Plate.gem(b, spot, gem * 0.78, magic.main)
	local sign = Icon.draw(b, item.icon, gem * 0.38, C.white, magic.main, magic.light)
	sign.AnchorPoint, sign.Position = MIDDLE, spot
	local size = math.clamp(h * 0.27, 15, 25)
	local left = gem + h * 0.14 + 3
	Page.loud(b, "number", size, item.name, C.white, { Size = at(1, -left - 3, 0, h * 0.62), Position = at(0, left, 0, h * 0.05), TextWrapped = true, LineHeight = 0.86 })
	local mine = owned(view, item)
	local note = Page.loud(b, "label", size, "", if mine then C.gold else C.goldPale, { Size = at(1, -left - 3, 0, size), Position = at(0, left, 1, -size - h * 0.08) })
	if mine then
		note.Text = "Yours"
		local done = Plate.gem(b, at(1, -4, 0, 4), 17, C.gold, { ZIndex = 4 })
		Make.stroke(done, C.ink, 1.8)
	else
		price(item, function(robux)
			if note.Parent then
				note.Text = if robux then `{ROBUX} {Fmt.number(robux)}` else ""
			end
		end)
	end
	return { edge = panel:FindFirstChildOfClass("UIStroke") :: UIStroke, box = b }
end

function Shop.build(spread: any, clean: any, _: any, detail: any?)
	local State = Link.State
	if not State or not State.view then
		return
	end
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local everything = onSale()
	if #everything == 0 then
		Page.title(spread.left, "The shop", pad, pad + (if spread.clear > 0 then 44 else 0), if roomy then 60 else 40, w)
		Make.text(spread.left, "body", if roomy then 24 else 18, "Nothing is for sale yet. Everything on the other pages can be earned by playing.", C.textOnPage, { Size = at(0, w, 0, 90), Position = at(0, pad, 0, pad + (if roomy then 80 else 96)), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
		local sign = Icon.draw(spread.right, "crown", w * 0.4, C.oldPage, C.parchment)
		sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.5)
		return
	end

	local chosen = everything[1]
	for _, item in everything do
		if item.id == detail or (detail == nil and owned(State.view, chosen) and not owned(State.view, item)) then
			chosen = item
			break
		end
	end
	local inner, grid = Clean.new(), Clean.new()
	clean:add(function()
		inner:clean()
		grid:clean()
	end)
	local tags: { [string]: Tag } = {}
	local function mark()
		for id, t in tags do
			local on = id == chosen.id
			t.edge.Color = if on then C.gold else C.ink
			t.edge.Thickness = math.max(1, (if on then 3.4 else 2) * Fit.unit)
			t.box.ZIndex = if on then 3 else 1
		end
	end
	local function left(again: boolean)
		inner:clean()
		local page = inner:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Item" }))
		one(page, spread, inner, chosen)
		if again then
			page.Position = at(0, 0, 0, 7)
			Motion.to(page, "normal", { Position = UDim2.new() })
		end
	end
	local group = if chosen.kind == "pass" then "pass" else "boost"
	local function right()
		grid:clean()
		table.clear(tags)
		local page = grid:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Items" }))
		local top = pad
		if #onSale("pass") > 0 and #onSale("boost") > 0 then
			top = Page.tabs(page, { { id = "pass", word = "Forever" }, { id = "boost", word = "Boosts" } }, group, w, function(id)
				group = id
				right()
			end)
		end
		local items = onSale(group)
		local gap = if roomy then 12 else 7
		local rows = math.max(if roomy then 4 else 3, math.ceil(#items / 2))
		local cw, ch = (w - gap) / 2, math.min((h + pad - top - gap * (rows - 1)) / rows, if roomy then 124 else 78)
		for i, item in items do
			local x, y = pad + (i - 1) % 2 * (cw + gap), top + (i - 1) // 2 * (ch + gap)
			tags[item.id] = tag(page, item, x, y, cw, ch, function()
				if chosen ~= item then
					chosen = item
					mark()
					left(true)
				end
			end)
		end
		mark()
	end
	left(false)
	right()

	-- a pass that has just been bought, or a boost that has just started
	clean:add(State.on("owned", function(view, old)
		local new = owned(view, chosen) and not (old and old[chosen.id])
		left(false)
		right()
		if new then
			Link.sound("ui.take")
			local stone = spread.left:FindFirstChild("Stone", true)
			if stone then
				Motion.beat(stone, 1.35)
			end
		end
	end))
	clean:add(State.on("timers", function()
		left(false)
	end))
	clean:add(State.on("sale", function()
		left(false)
	end))
end

return Shop
