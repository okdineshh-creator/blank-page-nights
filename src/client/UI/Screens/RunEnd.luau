--!strict
-- How a run ends. "You fell": the bag is gone, and just as clear what is still yours. "Home safe": what you brought
-- back, with the places that use it. Both leave by themselves when the next run starts.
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
local Keys = require(Parts.Keys)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)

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

-- a sign, a word and a number in one line
local function line(parent: Instance, y: number, size: number, icon: string, color: Color3, words: string, behind: Color3, wait: number)
	local row = Make.box(parent, at(1, 0, 0, size + 6), at(0, 0, 0, y), { Name = "Line" })
	Page.sign(row, icon, size, color, at(0, 3, 0.5, -size / 2))
	Make.text(row, "number", size * 0.86, words, Make.over(behind), { Size = at(1, -size - 16, 1, 0), Position = at(0, size + 14, 0, 0) })
	Motion.arrive(row, wait)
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
	local size = if big then 74 else 56
	-- a torn sign on both sides of the title
	local title = Make.text(box, "title", size, "You fell", C.parchment, { Size = at(1, 0, 0, size), TextXAlignment = CENTER })
	Make.outline(title, C.ink, 3)
	Motion.pop(title, 1.7, "big")
	for _, side in { -1, 1 } do
		local gem = Plate.gem(box, at(0.5, side * (size * 1.72 + 24), 0, size / 2), 30, C.danger)
		Plate.gem(gem, UDim2.fromScale(0.5, 0.5), 20, C.ink, { Rotation = 0 })
	end
	Make.text(box, "label", 20, `{Levels.name(e.level or 1)}, level {e.level or 1}, wave {e.index or 1}`, C.goldPale, { Size = at(1, 0, 0, 22), Position = at(0, 0, 0, size + 2), TextXAlignment = CENTER })

	-- left: what is gone. right: what is not
	local top = size + 34
	local low = h - 62
	local half = (w - 18) / 2
	local function side(x: number, color: Color3, words: string): Frame
		local plate = Plate.panel(box, at(0, half, 0, low - top), at(0, x, 0, top), color:Lerp(C.ink, 0.78), 2.4)
		local tag = Plate.blade(plate, 118, 28, at(0.5, 0, 0, 1), C.ink, { Name = "Tag", ZIndex = 5 }, color)
		Make.text(tag, "number", 20, words, Make.over(color), { TextXAlignment = CENTER, ZIndex = 3 })
		return plate
	end
	local gone, kept = side(0, C.danger, "Lost"), side(half + 18, C.easy, "Still yours")
	local room = low - top
	if #heaps == 0 then
		Make.text(gone, "label", 22, "Your bag was empty", C.parchment, { TextXAlignment = CENTER })
	else
		local high = math.min(room - 66, half / 4)
		local cards = shelf(gone, heaps, half - 28, high, 22 + (room - 66 - high) / 2, 0.35)
		for i, card in cards do
			card.Position += at(0, 14, 0, 0)
			-- the colour leaves them and they fall out of their row
			task.delay(1.15 + 0.09 * i, function()
				if not card.Parent then
					return
				end
				local grey = Make.box(card, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink, BackgroundTransparency = 1, ZIndex = 9, Name = "Grey" })
				Motion.over(grey, 0.3, { BackgroundTransparency = 0.38 })
				Motion.over(card, 0.4, { Rotation = (i % 2 * 2 - 1) * (4 + i), Position = card.Position + at(0, 0, 0, 7) }, Enum.EasingStyle.Bounce)
				if i % 2 == 1 then
					Link.sound("ui.drop")
				end
			end)
		end
		local worth = if view then Forge.worth(view, bag) else 0
		Page.loud(gone, "number", 21, `{pieces(Loot.count(bag))}, worth {Fmt.number(worth)} ink`, C.parchment, { Size = at(1, 0, 0, 24), Position = at(0, 0, 1, -34), TextXAlignment = CENTER, ZIndex = 4 })
	end
	local inside = Make.box(kept, at(1, -44, 1, -30), at(0, 24, 0, 24), { Name = "Kept" })
	local step = math.min(38, (room - 34) / 3)
	local letters = step * 0.72
	line(inside, 0, letters, "power", C.gold, if (e.power or 0) > 0 then `Power, {Fmt.number(e.power)} more than before` else "All your power", C.ink, 0.5)
	line(inside, step, letters, "ink", E.ink.main, if (e.ink or 0) > 0 then `Ink, {Fmt.number(e.ink)} more` else "All your ink", C.ink, 0.62)
	line(inside, step * 2, letters, "beast", E.water.main, "Books, beasts and levels", C.ink, 0.74)

	-- onward. Trying again waits until you stand in the town
	local again = Button.gold(box, "Try again", at(0, 200, 0, 50), at(0.5, 8, 1, -52), function()
		close()
		api.fight(e.level)
	end, { text = 25, sound = "ui.slash" })
	Button.color(box, "Go to town", at(0, 170, 0, 50), at(0.5, -178, 1, -52), TOWN, close, { text = 22 })
	local function ready(): boolean
		return not Run or Run.area == nil
	end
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
	return gui
end

return RunEnd
