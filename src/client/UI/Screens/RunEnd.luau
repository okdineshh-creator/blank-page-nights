--!strict
-- How a run ends. "You fell": your power beside the power that the wave asked for, and the three ways to get stronger.
-- "Home safe": what you brought back, with the places that use it. Both leave by themselves when the next run starts.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Forge = require(Rules:WaitForChild("Forge"))
local Levels = require(Rules:WaitForChild("Levels"))
local Loot = require(Rules:WaitForChild("Loot"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Keys = require(Parts.Keys)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Might = require(Parts.Might)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)
local Ready = require(Parts.Ready)
local Guide = require(script.Parent.Guide)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local E = Content.element
local MIDDLE, CENTER = Vector2.new(0.5, 0.5), Enum.TextXAlignment.Center
local TOWN = E.air.deep:Lerp(E.air.main, 0.35)
local STAY = 14 -- seconds "Home safe" waits before it leaves

local RunEnd = {}

-- the list from the server: { { id, n } }
local function heapsOf(e: any): ({ Piece.Heap }, { [string]: number })
	local bag: { [string]: number } = {}
	for _, thing in e.things or {} do
		bag[thing.id] = (bag[thing.id] or 0) + (thing.n or 1)
	end
	return Piece.heaps(bag), bag
end

local function pieces(n: number): string
	return if n == 1 then "1 piece" else `{Fmt.number(n)} pieces`
end

-- the pieces next to each other, smaller when there are many. Returns their cards
local function shelf(parent: Instance, heaps: { Piece.Heap }, w: number, h: number, y: number, wait: number): { TextButton }
	local shown = math.min(#heaps, 6)
	local gap = 7
	local each = math.min(h * 0.9, (w - gap * (shown - 1)) / math.max(1, shown))
	local x = (w - each * shown - gap * (shown - 1)) / 2
	local cards = {}
	for i = 1, shown do
		local card = Piece.card(parent, heaps[i].id, heaps[i].n, x + (i - 1) * (each + gap), y, each, h, nil, wait + 0.07 * i)
		table.insert(cards, card.box)
	end
	return cards
end

-- a point on the screen for a page to hang on. The page grows with a big screen
local function spot(gui: ScreenGui, y: number): Frame
	local point = Make.box(gui, UDim2.new(), UDim2.fromScale(0.5, y), { ZIndex = 3, Name = "Spot" })
	Make.new("UIScale", point, { Scale = math.clamp(math.min(Fit.h / 470, Fit.w / 860), 1, 1.36) })
	return point
end

-- ───────────── you fell ─────────────
-- your power beside the power that the wave asked for
local function compare(parent: Instance, y: number, size: number, own: number, asks: number, wave: string)
	local row = Make.box(parent, at(1, 0, 0, size + 24), at(0, 0, 0, y), { Name = "Compare" })
	Make.list(row, true, size * 0.7, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	local word, color = Might.word(own, asks)
	for i, one in { { "Your power", own, C.goldPale }, { `{wave} asks for`, asks, color } } do
		if i == 2 then
			if asks <= 0 then
				return
			end
			local gem = Make.box(row, at(0, 14, 0, 14), nil, { LayoutOrder = 2, Name = "Between" })
			Plate.gem(gem, UDim2.fromScale(0.5, 0.5), 11, C.textQuiet)
		end
		local cell = Make.box(row, at(0, 0, 1, 0), nil, { AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i * 2 - 1, Name = "Cell" })
		Make.list(cell, false, 3, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
		Make.word(cell, "label", 17, one[1] :: string, C.oldPage, { LayoutOrder = 1 })
		local line = Might.row(cell, size, one[2] :: number, one[3] :: Color3, true, { LayoutOrder = 2 })
		if i == 2 then
			Make.outline(Make.word(line, "number", size * 0.62, word, color, { LayoutOrder = 3 }), C.ink, 1.6)
			Motion.beat(line, 1.3)
		end
	end
end

-- what makes you stronger, as a card to press: its place in the order, a sign, a name and one short line
local function way(parent: Instance, n: number, w: number, h: number, icon: string, magic: any, name: string, says: string, fn: () -> ())
	local b = Button.bare(parent, at(0, w, 0, h), at(0, (n - 1) * (w + 12), 0, 0), fn, nil, "ui.page")
	b.Name, b.ClipsDescendants = name, true
	b.BackgroundTransparency, b.BackgroundColor3 = 0, magic.deep
	Make.stroke(b, if n == 1 then C.gold else C.ink, if n == 1 then 3 else 2.6)
	Motion.turn(Plate.rays(b, UDim2.fromScale(1.6, 2.2), UDim2.fromScale(0.02, -0.72), magic.main, 0.4, 6), 60)
	local sign = Icon.draw(b, icon, h * 0.56, magic.light, magic.deep, magic.main)
	sign.AnchorPoint, sign.Position = MIDDLE, at(1, -h * 0.42, 0.42, 0)
	local seal = Plate.gem(b, at(0, 21, 0, 20), 28, C.ink, { ZIndex = 3 })
	Make.text(b, "number", 18, tostring(n), C.goldPale, { Size = at(0, 28, 0, 20), Position = at(0, 7, 0, 10), TextXAlignment = CENTER, ZIndex = 4 })
	seal.Name = "Order"
	local big = if h > 130 then 32 else 27
	Page.loud(b, "title", big, name, C.white, { Size = at(1, -14, 0, big), Position = at(0, 11, 1, -big - 28), ZIndex = 3 })
	Page.loud(b, "label", 18, says, C.parchment, { Size = at(1, -14, 0, 20), Position = at(0, 12, 1, -27), ZIndex = 3 })
	Motion.arrive(b, 0.35 + 0.12 * n)
end

local function fell(gui: ScreenGui, e: any, api: any, close: () -> ())
	local Run = Link.Run
	-- the eyes close
	for i = 0, 1 do
		local lid = Make.box(gui, UDim2.new(1, 0, 0.5, 1), UDim2.fromScale(0, i * 1.5 - 0.5), { BackgroundColor3 = C.ink, BackgroundTransparency = 0.08, Active = true, Name = "Lid" })
		Motion.over(lid, 0.32, { Position = UDim2.fromScale(0, i * 0.5) }, Enum.EasingStyle.Quint)
		Make.box(lid, UDim2.new(1, 0, 0, px(2)), UDim2.new(0, 0, 1 - i, if i == 0 then -px(2) else 0), { BackgroundColor3 = C.danger })
	end
	local heaps, bag = heapsOf(e)
	local view = Link.State and Link.State.view
	local w, h = math.min(Fit.w - 24, 700), math.min(Fit.h - 16, 420)
	local box = Make.box(spot(gui, 0.5), at(0, w, 0, h), nil, { AnchorPoint = MIDDLE, Name = "Fell" })
	local big = h > 360
	local size = if big then 70 else 52
	-- a torn sign on both sides of the title
	local title = Make.text(box, "title", size, "You fell", C.parchment, { Size = at(1, 0, 0, size), TextXAlignment = CENTER })
	Make.outline(title, C.ink, 3)
	Motion.pop(title, 1.7, "big")
	for _, side in { -1, 1 } do
		local gem = Plate.gem(box, at(0.5, side * (size * 1.72 + 24), 0, size / 2), 30, C.danger)
		Plate.gem(gem, UDim2.fromScale(0.5, 0.5), 20, C.ink, { Rotation = 0 })
	end
	local wave = `Wave {e.index or 1}`
	Make.text(box, "label", 19, `{Levels.name(e.level or 1)}, level {e.level or 1}`, C.goldPale, { Size = at(1, 0, 0, 20), Position = at(0, 0, 0, size + 1), TextXAlignment = CENTER })
	compare(box, size + 24, if big then 40 else 32, if view then view.power else 0, e.recommended or 0, wave)

	-- three ways to come back stronger, the best one first. They open as soon as you stand in the town
	local function ready(): boolean
		return not Run or Run.area == nil
	end
	local function go(fn: () -> ()): () -> ()
		return function()
			close()
			task.spawn(function()
				while not ready() do
					task.wait(0.1)
				end
				fn()
			end)
		end
	end
	local top, low = size + (if big then 96 else 84), h - 90
	local ways = Make.box(box, at(1, 0, 0, low - top), at(0, 0, 0, top), { Name = "Ways" })
	local each = (w - 24) / 3
	local n = if view then Loot.count(view.loot) else 0
	-- strong enough for this boss and still beaten: then it was the marks on the ground, and that comes before all training
	local marks = e.boss ~= nil and view ~= nil and view.power >= (e.recommended or 0) * 0.9
	if marks then
		way(ways, 1, each, low - top, "dodge", E.air, "Dodge", "Leave the red marks", go(function()
			api.fight(e.level)
		end))
	end
	way(ways, if marks then 2 else 1, each, low - top, "train", E.earth, "Train", "Gain power on the hill", go(function()
		api.visit("grind")
	end))
	if not marks then
		way(ways, 2, each, low - top, "sell", E.paper, "Sell", if n > 0 then `{pieces(n)} in your chest` else "Loot buys skills", go(function()
			api.open("loot")
		end))
	end
	way(ways, 3, each, low - top, "forge", E.fire, "Forge", if view and Ready.of(view).forge then "Ready for a beast" else "A stronger beast", go(function()
		api.open("forge")
	end))

	-- what is gone, and what is not
	local row = Make.box(box, at(1, 0, 0, 24), at(0, 0, 0, low + 7), { Name = "Lost" })
	Make.list(row, true, 9, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	if #heaps > 0 then
		Make.word(row, "number", 18, "Lost", C.danger, { LayoutOrder = 1 })
		Piece.row(row, heaps, 4, 20, 2)
		local worth = Make.box(row, at(0, 0, 0, 24), nil, { AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 20, Name = "Worth" })
		Make.list(worth, true, 4)
		Icon.draw(worth, "ink", 17, E.ink.glow, C.ink, C.white)
		Make.word(worth, "number", 18, Fmt.number(if view then Forge.worth(view, bag) else 0), C.parchment, { LayoutOrder = 2 })
	end
	Make.word(row, "label", 18, "Your power, books and beasts are safe", C.easy, { LayoutOrder = 30 })

	-- onward. Trying again waits until you stand in the town
	local again = Button.gold(box, "Try again", at(0, 200, 0, 50), at(0.5, 8, 1, -52), function()
		close()
		api.fight(e.level)
	end, { text = 25, sound = "ui.slash" })
	Button.color(box, "Go to town", at(0, 170, 0, 50), at(0.5, -178, 1, -52), TOWN, close, { text = 22 })
	Button.enable(again, ready())
	if not ready() then
		Motion.each(again, function()
			if ready() then
				Button.enable(again, true)
				Motion.beat(again, 1.12)
				return false
			end
			return true
		end)
	end
	Link.sound("ui.close")
end

-- ───────────── home safe ─────────────
local function home(gui: ScreenGui, e: any, api: any, close: () -> ())
	local heaps, bag = heapsOf(e)
	local view = Link.State and Link.State.view
	local n = Loot.count(bag)
	local w, h = math.min(Fit.w - 24, 430), if n > 0 then 268 else 158
	local aside = math.min(0, Fit.w / 2 - w / 2 - 142) -- on a small phone it leaves room for the buttons of the town
	local box = Make.box(spot(gui, 0.54), at(0, w, 0, h), at(0, aside, 0, 0), { AnchorPoint = MIDDLE, Active = true, Name = "Home" })
	local page = Plate.page(box, UDim2.fromScale(1, 1), UDim2.new())
	Make.stroke(page, C.ink, 3)
	local ribbon = Plate.blade(box, 230, 44, at(0.5, 0, 0, 3), C.ink, { ZIndex = 4 }, C.easy)
	Make.text(ribbon, "title", 36, "Home safe", C.white, { TextXAlignment = CENTER, ZIndex = 3, Position = at(0, 0, 0, -2) })
	Burst.sparks(box, at(0.5, 0, 0, 3), C.easy, { count = 18, reach = 210, size = 13, seconds = 0.7 })
	-- what the run brought
	local row = Make.box(box, at(1, 0, 0, 30), at(0, 0, 0, 34), { Name = "Gain" })
	Make.list(row, true, 9, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	for _, gain in { { "power", e.power or 0, C.gold }, { "ink", e.ink or 0, E.ink.main } } do
		if gain[2] :: number > 0 then
			Page.sign(row, gain[1] :: string, 23, gain[3] :: Color3)
			local label = Make.word(row, "number", 26, "+0", C.textOnPage)
			Motion.roll(label, 0, function(v)
				return "+" .. Fmt.number(v)
			end)
			Motion.roll(label, gain[2] :: number, function(v)
				return "+" .. Fmt.number(v)
			end, 0.9)
			Make.box(row, at(0, 8, 0, 4))
		end
	end
	if n > 0 then
		shelf(box, heaps, w - 40, 84, 70, 0.25)
		for _, card in box:GetChildren() do
			if card:IsA("TextButton") then
				card.Position += at(0, 20, 0, 0)
			end
		end
		local worth = if view then Forge.worth(view, bag) else 0
		Make.text(box, "label", 20, `{pieces(n)} in your chest, worth {Fmt.number(worth)} ink`, Page.quiet, { Size = at(1, 0, 0, 24), Position = at(0, 0, 0, 160), TextXAlignment = CENTER })
	end
	local third = (w - 40 - 16) / 3
	local y = h - 64
	if n > 0 then
		Button.color(box, "Sell", at(0, third, 0, 48), at(0, 20, 0, y), E.fire.main, function()
			close()
			api.open("loot")
		end, { text = 22, icon = "sell" })
		Button.gold(box, "Forge", at(0, third, 0, 48), at(0, 28 + third, 0, y), function()
			close()
			api.open("forge")
		end, { text = 23, icon = "forge" })
	end
	Button.color(box, "Close", at(0, third, 0, 48), at(0, if n > 0 then 36 + 2 * third else (w - third) / 2, 0, y), TOWN, close, { text = 22, sound = "ui.close" })
	Motion.pop(box, 0.7, "big")
	Link.sound("ui.good")
	task.delay(STAY, close)
end

function RunEnd.build(clean: any, api: any): ScreenGui
	local gui = clean:add(Fit.layer("RunEnd", Theme.Layer.menu - 3, true))
	local Run = Link.Run
	if not Run then
		return gui
	end
	clean:add(Keys.walk(gui))
	local turn = 0
	local function wipe()
		turn += 1
		gui:ClearAllChildren()
		Guide.rest("end", false)
	end
	clean:add(Run.on("over", function(e: any)
		if e.how ~= "fell" and e.how ~= "home" then
			return
		end
		wipe()
		local mine = turn
		local function close()
			if turn ~= mine then
				return
			end
			turn += 1
			Guide.rest("end", false)
			for _, item in gui:GetChildren() do
				if item:IsA("GuiObject") then
					local up = item.Name == "Lid" and item.Position.Y.Scale < 0.25
					Motion.over(item, 0.24, { Position = item.Position + UDim2.fromScale(0, if up then -1.2 else 1.2) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Once(function()
						item:Destroy()
					end)
				end
			end
		end
		if e.how == "fell" then
			Guide.rest("end", true)
			fell(gui, e, api, close)
		elseif next(e.things or {}) or (e.power or 0) > 0 or (e.ink or 0) > 0 then -- who brings nothing back sees no card
			-- the way home comes first
			task.delay(0.5, function()
				if turn == mine then
					home(gui, e, api, close)
				end
			end)
		end
	end))
	clean:add(Run.on("enter", wipe))
	clean:add(function()
		Guide.rest("end", false)
	end)
	return gui
end

return RunEnd
