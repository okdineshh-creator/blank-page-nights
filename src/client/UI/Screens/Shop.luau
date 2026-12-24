--!strict
-- The shop. Right page: everything for sale in two groups. Left page: exactly what the chosen thing does, its live
-- price and one button. Nothing blinks or runs out, and things that are not for sale are never shown.
local MarketplaceService = game:GetService("MarketplaceService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Power = require(Shared:WaitForChild("Rules"):WaitForChild("Power"))
local Rules = require(Shared:WaitForChild("Rules"):WaitForChild("Shop"))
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
local Words = require(Parts.Words)

local C = Theme.Color
local at = Fit.at
local CENTER = Enum.TextXAlignment.Center
local MIDDLE = Vector2.new(0.5, 0.5)
local ROBUX = utf8.char(0xE002) -- Roblox draws its own sign for this letter

local Shop = {}

-- the sign of each thing and the magic whose colours it wears
local LOOK: { [string]: { icon: string, magic: string } } = {
	doubleInk = { icon = "ink", magic = "ink" }, doubleXp = { icon = "xp", magic = "storm" }, secondBeast = { icon = "beast", magic = "earth" },
	extraAlly = { icon = "allies", magic = "air" }, vip = { icon = "crown", magic = "sound" }, everything = { icon = "gift", magic = "glass" },
	starter = { icon = "gift", magic = "earth" }, power30 = { icon = "power", magic = "fire" }, levels10 = { icon = "up", magic = "frost" },
	levels30 = { icon = "up", magic = "water" }, catchUp = { icon = "map", magic = "air" }, party = { icon = "xp", magic = "sound" },
	bigBag = { icon = "bag", magic = "earth" }, giantBag = { icon = "bag", magic = "fire" }, magnet = { icon = "reach", magic = "glass" }, doubleLoot = { icon = "chest", magic = "water" },
	devilInk = { icon = "devil", magic = "fire" }, luckyInk = { icon = "luck", magic = "earth" }, ultraLuck = { icon = "luck", magic = "sound" }, ultraLuck5 = { icon = "luck", magic = "ink" },
}
local function look(item: any): (string, any)
	local l = LOOK[item.id]
	return if l then l.icon else item.icon, Content.element[if l then l.magic else "ink"]
end

local function owned(view: any, item: any): boolean
	return item.kind == "pass" and view.owned ~= nil and view.owned[item.id] == true
end

-- what this player can buy now or already has, in order. The server leaves out everything without a product id
local function onSale(view: any, group: string?): { any }
	local out: { any } = {}
	for _, item in Content.shop do
		local mine = owned(view, item)
		if (mine or (view.sale and view.sale[item.id])) and (group == nil or (item.kind == "pass") == (group == "pass")) then
			table.insert(out, item)
		end
	end
	return out
end

-- ───────────── live prices ─────────────
local KEEP = 300 -- seconds a price is trusted
local prices: { [string]: { robux: number, at: number } } = {}
-- calls fn with our own price at once, then with the one Roblox reports for this player
local function price(item: any, fn: (number) -> ())
	local known = prices[item.id]
	fn(if known then known.robux else item.price)
	if item.productId == 0 or (known and os.clock() - known.at < KEEP) then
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
		end
	end)
end

-- ───────────── left page: one thing ─────────────
-- exactly what this player gets
local function facts(view: any, item: any): { { icon: string, word: string } }
	local out = {}
	if item.kind == "pass" then
		table.insert(out, { icon = "crown", word = "Keep it forever" })
	else
		-- exactly what a power pack does to your own number
		local before, after = math.floor(Power.steady(view) + 0.5), Rules.power(view, item)
		if after > before then
			table.insert(out, { icon = "power", word = `Power {Fmt.number(before)} to {Fmt.number(after)}` })
		end
		if item.seconds then
			table.insert(out, { icon = "hourglass", word = `{item.seconds // 60} minutes` })
		end
	end
	-- luck never hides how rare a devil stays
	if item.id == "devilInk" then
		local ink = Content.grind.Beast.devilInk
		table.insert(out, { icon = "devil", word = `Devil {(Words.devil(false))} to {(Words.devil(true))}` })
		table.insert(out, { icon = "forge", word = `{ink.forges} forges` })
	elseif item.group == "luck" then
		local share, odds = Words.devil((view.devil or 0) > 0)
		table.insert(out, { icon = "devil", word = `A devil stays at {share}, {odds}` })
	end
	if item.group == "server" then
		table.insert(out, { icon = "allies", word = "Everybody here" })
	end
	return out
end

local function one(page: Frame, spread: any, clean: any, item: any)
	local view = Link.State.view
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local icon, magic = look(item)
	local buttonH, factsH = if roomy then 66 else 48, if roomy then 34 else 24
	local gapTop, gapEnd, letters = if roomy then 18 else 9, if roomy then 22 else 9, if roomy then 23 else 17
	-- a long text takes room from the picture
	local lines = math.ceil(#item.detail * letters * 0.46 / w) + 1
	local tall = math.floor(math.clamp(h - buttonH - factsH - gapTop - gapEnd - lines * letters * 1.21, h * 0.27, h * (if roomy then 0.47 else 0.43)))
	local panel = Page.picture(page, roomy, w, tall, magic, item.name, item.line)
	-- the sign sits in a cut stone that turns to the light
	local gem = tall * 0.78
	local stone = Make.box(panel, at(0, gem, 0, gem), at(0.755, 0, 0.48, 0), { AnchorPoint = MIDDLE, Name = "Stone" })
	Plate.gem(stone, UDim2.fromScale(0.5, 0.5), gem, C.ink)
	Plate.gem(stone, UDim2.fromScale(0.5, 0.5), gem * 0.92, C.gold)
	Plate.gem(stone, UDim2.fromScale(0.5, 0.5), gem * 0.84, C.ink)
	local heart = Plate.gem(stone, UDim2.fromScale(0.5, 0.5), gem * 0.77, magic.main)
	Make.blend(heart, 45, C.white, C.white:Lerp(magic.deep, 0.75))
	local sign = Icon.draw(stone, icon, gem * 0.4, C.white, magic.main, magic.light)
	sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.5)
	Motion.pop(stone, 0.8)
	Motion.sway(stone, 1.9, { Position = at(0.755, 0, 0.48, -4) })

	-- exactly what it does
	local y = pad + tall + gapTop
	local textH = h + pad - buttonH - gapEnd - factsH - y
	Make.text(page, "body", letters, item.detail, C.textOnPage, { Size = at(0, w, 0, textH), Position = at(0, pad, 0, y), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
	local small = if roomy then 21 else 16
	local row = Make.box(page, at(0, w, 0, factsH), at(0, pad, 0, y + textH), { Name = "Facts" })
	Make.list(row, true, 5)
	for i, fact in facts(view, item) do
		if i > 1 then
			Make.box(row, at(0, 7, 0, 1))
		end
		Icon.draw(row, fact.icon, small * 1.05, C.goldDeep, C.parchment)
		Make.word(row, "label", small, fact.word, Page.quiet)
	end

	-- a clock that is running, with the time it still has
	local clock = if item.times and item.seconds then Rules.clock(item) else ""
	if clock ~= "" and Timers.left(clock) > 0 then
		local wide, x = w * 0.42, pad + w * 0.58
		local bar = Bar.new(page, wide, if roomy then 14 else 10, at(0, x, 0, y + textH + factsH * 0.62), { color = magic.main, light = magic.light, border = 1.4 })
		local left = Make.text(page, "number", small, "", C.textOnPage, { Size = at(0, wide, 0, small + 2), Position = at(0, x, 0, y + textH + factsH * 0.62 - small - 2), TextXAlignment = CENTER })
		clean:add(Motion.each(bar.frame, function()
			local seconds = Timers.left(clock)
			left.Text = if seconds > 0 then `{Fmt.time(seconds)} left` else "Finished"
			bar:set(seconds / item.seconds, true)
		end))
	end

	local size, spot = at(0, w, 0, buttonH), at(0, pad, 0, h + pad - buttonH)
	if owned(view, item) then
		Button.ink(page, "Yours", size, spot, function() end, { text = if roomy then 28 else 21, icon = "check", color = C.gold }).Active = false
		return
	end
	local b = Button.gold(page, "Buy", size, spot, function()
		Link.call(Link.Actions, "buy", item.id)
	end, { text = if roomy then 34 else 25 })
	local words = b:FindFirstChild("Words", true) :: TextLabel
	local apart: TextLabel? = nil
	price(item, function(robux)
		if not words.Parent then
			return
		end
		words.Text = `Buy for {ROBUX} {Fmt.number(robux)}`
		-- a pack says what its missing parts cost one by one, as long as Roblox shows this player our own prices
		if apart then
			apart:Destroy()
			apart = nil
		end
		if item.gives and robux == item.price then
			apart = Make.text(page, "label", small, `One by one {ROBUX} {Fmt.number(Rules.separate(view, item))}`, Page.quiet, { Size = at(0, w, 0, factsH), Position = at(0, pad, 0, y + textH), TextXAlignment = Enum.TextXAlignment.Right })
		end
	end)
end

-- ───────────── right page: everything ─────────────
type Tag = { edge: UIStroke, box: TextButton }
local function tag(page: Frame, item: any, x: number, y: number, w: number, h: number, fn: () -> ()): Tag
	local icon, magic = look(item)
	local b = Button.bare(page, at(0, w, 0, h), at(0, x, 0, y), fn, nil, "ui.page")
	b.Name = item.name
	local panel = Plate.panel(b, UDim2.fromScale(1, 1), UDim2.new(), magic.deep, 2)
	panel.ClipsDescendants = true
	Plate.rays(panel, UDim2.fromScale(1.2, 2), UDim2.fromScale(-0.38, -0.5), magic.main, 0.4, 6)
	local shade = Make.box(panel, UDim2.fromScale(0.75, 1), UDim2.fromScale(0.25, 0), { BackgroundColor3 = C.ink })
	Make.fade(shade, 0, { 0, 0, 0.35, 0.66, 1, 0.82 })
	local gem = math.min(h * 0.86, w * 0.36)
	local spot = at(0, gem / 2 + h * 0.07, 0.5, 0)
	Plate.gem(b, spot, gem, C.ink)
	Plate.gem(b, spot, gem * 0.88, C.gold)
	Plate.gem(b, spot, gem * 0.78, magic.main)
	local sign = Icon.draw(b, icon, gem * 0.38, C.white, magic.main, magic.light)
	sign.AnchorPoint, sign.Position = MIDDLE, spot
	local size = math.clamp(h * 0.28, 17, 25)
	local left = gem + h * 0.14 + 3
	Page.loud(b, "number", size, item.name, C.white, { Size = at(1, -left - 3, 0, h * 0.62), Position = at(0, left, 0, h * 0.05), TextWrapped = true, LineHeight = 0.86 })
	local mine = owned(Link.State.view, item)
	local note = Page.loud(b, "label", size, "", if mine then C.gold else C.goldPale, { Size = at(1, -left - 3, 0, size), Position = at(0, left, 1, -size - h * 0.08) })
	if mine then
		note.Text = "Yours"
		local done = Plate.gem(b, at(1, -4, 0, 4), 17, C.gold, { ZIndex = 4 })
		Make.stroke(done, C.ink, 1.8)
	else
		price(item, function(robux)
			if note.Parent then
				note.Text = `{ROBUX} {Fmt.number(robux)}`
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

	-- the thing that was asked for, or the first one that is not theirs yet
	local function first(wanted: any?): any
		local all = onSale(State.view)
		for _, item in all do
			if item.id == wanted then
				return item
			end
		end
		for _, item in all do
			if not owned(State.view, item) then
				return item
			end
		end
		return all[1]
	end
	local chosen = first(detail)
	if not chosen then
		return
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
		if #onSale(State.view, "pass") > 0 and #onSale(State.view, "boost") > 0 then
			top = Page.tabs(page, { { id = "pass", word = "Forever" }, { id = "boost", word = "Boosts" } }, group, w, spread.color, function(id)
				group = id
				right()
			end)
		end
		local items = onSale(State.view, group)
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

	-- something was bought, a clock started, or an item is no longer useful to this player
	clean:add(State.on("*", function(view, old)
		if old.owned == nil and old.sale == nil and old.timers == nil and old.level == nil then
			return
		end
		local new = owned(view, chosen) and old.owned ~= nil and not old.owned[chosen.id]
		if old.sale ~= nil then
			chosen = first(chosen.id) or chosen
		end
		left(false)
		if old.owned ~= nil or old.sale ~= nil then
			right()
		end
		if new then
			Link.sound("ui.take")
			local stone = spread.left:FindFirstChild("Stone", true)
			if stone then
				Motion.beat(stone, 1.35)
			end
		end
	end))
end

return Shop
