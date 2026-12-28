--!strict
-- The top right corner. In the town: your book, what you own, and below it one tap to everything there: fight, forge, grind,
-- sell, enhance, skills, donate. In a run: the bag, go home, auto and the book, and the purse stays away until something
-- lands in it.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Levels = require(Rules:WaitForChild("Levels"))
local Loot = require(Rules:WaitForChild("Loot"))
local Power = require(Rules:WaitForChild("Power"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Keys = require(Parts.Keys)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Plate = require(Parts.Plate)
local Ready = require(Parts.Ready)
local Stamp = require(Parts.Stamp)
local Timers = require(Parts.Timers)
local Places = require(script.Parent.Places)
local Satchel = require(script.Parent.Satchel)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local E = Content.element
local PLAIN = { main = C.parchment, deep = C.oldPage, sign = C.ink }
local GREEN = { main = C.easy, deep = E.earth.deep, sign = C.white }
local RED = { main = C.danger, deep = C.danger:Lerp(C.ink, 0.5), sign = C.white }
local BOOK = { main = E.paper.deep, deep = E.glass.deep, sign = C.pageWhite }
-- what there is to do in the town, three below each other: page ("" = the next fight), word, sign and colours
local TOWN: { { page: string, word: string, icon: string, paint: Stamp.Paint } } = {
	{ page = "", word = "Fight", icon = "burst", paint = { main = E.fire.main, deep = E.fire.deep, sign = C.white } },
	{ page = "forge", word = "Forge", icon = "forge", paint = { main = C.gold, deep = C.goldDeep, sign = C.ink } },
	{ page = "grind", word = "Grind", icon = "train", paint = { main = E.earth.main, deep = E.earth.deep, sign = C.white } },
	{ page = "sell", word = "Sell", icon = "sell", paint = { main = E.sound.main, deep = E.sound.deep, sign = C.ink } },
	{ page = "enhance", word = "Enhance", icon = "up", paint = { main = E.water.main, deep = E.water.deep, sign = C.white } },
	{ page = "power", word = "Skills", icon = "luck", paint = { main = E.storm.main, deep = E.storm.deep, sign = C.white } },
}
local DOWN = 3 -- so many of them below each other
local STAY = 2.8 -- seconds the purse stays after a change in a fight
local ASK = 4 -- seconds a second press on Home counts
local HIGH = 50 -- the buttons in the corner
local function under(): number -- where the space below them starts
	return math.max(4, (Fit.top - HIGH) / 2) + HIGH + 7
end

local Hud = {}

-- ───────────── what you own ─────────────
local function purse(gui: Instance, clean: any): (boolean) -> ()
	local box = Make.box(gui, at(0, 0, 0, 34), nil, { AnchorPoint = Vector2.new(1, 0), AutomaticSize = Enum.AutomaticSize.X, Name = "Purse" })
	Make.corner(box, 7)
	box.BackgroundColor3, box.BackgroundTransparency = C.ink, 0.1
	local list = Make.list(box, true, 14)
	Make.pad(box, 10, 0, 12, 0)
	local function kind(order: number, icon: string, color: Color3): (Frame, TextLabel)
		local row = Make.box(box, at(0, 0, 0, 22), nil, { AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = order })
		Make.list(row, true, 6)
		return Icon.draw(row, icon, 19, color, C.ink, C.white), Make.word(row, "number", 21, "0", C.white, {})
	end
	local inkSign, ink = kind(1, "ink", E.ink.glow)
	local _, torn = kind(2, "page", C.goldPale)
	Link.spots.ink, Link.spots.torn = inkSign, torn

	local hub, turn, lastInk, lastTorn = false, 0, -1, -1
	-- in a fight on a phone it is as high as the bag beside it, one number below the other, so it does not reach the
	-- choice at a wall
	local function shape()
		local small = Fit.kind == "phone" and not hub
		list.FillDirection = if small then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal
		list.Padding = UDim.new(0, px(if small then 1 else 14))
		box.Size = at(0, 0, 0, if small then HIGH else 34)
		for _, label in { ink, torn } do
			label.TextSize = px(if small then 18 else 21)
		end
	end
	local function show(on: boolean, now: boolean?)
		local to = if hub then at(1, -72, 0, (Fit.top - 34) / 2 + 3) else at(1, if on then -71 else 220, 0, under())
		if now then
			box.Position = to
		else
			Motion.to(box, if on then "normal" else "leave", { Position = to })
		end
	end
	local function peek()
		if hub then
			return
		end
		turn += 1
		local mine = turn
		show(true)
		task.delay(STAY, function()
			if turn == mine and not hub and box.Parent then
				show(false)
			end
		end)
	end
	local function update(view: any)
		local first = lastInk < 0
		if view.ink ~= lastInk then
			Motion.roll(ink, view.ink)
			if not first and view.ink > lastInk then
				Motion.beat(inkSign, 1.5)
				peek()
			end
		end
		if view.torn ~= lastTorn then
			torn.Text = Fmt.number(view.torn)
			if not first and view.torn > lastTorn then
				Motion.beat(torn, 1.6)
				peek()
			end
		end
		lastInk, lastTorn = view.ink, view.torn
	end
	local State = Link.State
	if State then
		clean:add(State.on("*", update))
		if State.view then
			update(State.view)
		end
	end
	return function(inHub: boolean)
		local first = turn == 0 and lastInk >= 0 and box.Position == UDim2.new()
		hub = inHub
		shape()
		show(inHub, first)
	end
end

-- ───────────── running boosts ─────────────
local function boosts(gui: Instance, clean: any)
	local row = Make.box(gui, at(0, 200, 0, 30), at(1, -71, 0, under() + 40), { AnchorPoint = Vector2.new(1, 0), Name = "Boosts" })
	Make.list(row, true, 6, { HorizontalAlignment = Enum.HorizontalAlignment.Right })
	local chips: { [string]: { box: Frame, words: TextLabel } } = {}
	for i, kind in { { "power", "power", C.gold }, { "party", "ink", E.ink.main } } do
		local box = Make.box(row, at(0, 0, 0, 28), nil, { BackgroundColor3 = kind[3] :: Color3, AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i, Visible = false, Name = kind[1] :: string })
		Make.corner(box, 6)
		Make.stroke(box, C.ink, 2)
		Make.list(box, true, 5)
		Make.pad(box, 7, 0, 9, 0)
		local color = if i == 1 then C.ink else C.white
		Icon.draw(box, kind[2] :: string, 16, color, kind[3] :: Color3)
		chips[kind[1] :: string] = { box = box, words = Make.word(box, "number", 17, "", color, {}) }
	end
	local wait = 0
	Motion.each(row, function(dt)
		wait -= dt
		if wait > 0 then
			return
		end
		wait = 0.5
		for name, chip in chips do
			local left = Timers.left(name :: any)
			chip.box.Visible = left > 0
			if left > 0 then
				chip.words.Text = "x2  " .. Fmt.time(left)
			end
		end
	end)
	clean:add(row)
end

-- a small golden stone on the corner of a button: there is something new to do
local function markOn(b: TextButton): Frame
	local mark = Plate.gem(b, at(1, -4, 0, 4), 18, C.gold, { ZIndex = 9, Visible = false, Name = "Mark" })
	Make.stroke(mark, C.ink, 2)
	return mark
end

-- ───────────── the town ─────────────
-- one tap to each thing to do. They come in one after the other, and stay away while the tutorial leads the way
local function town(gui: Instance, clean: any, api: any): (boolean) -> ()
	local State = Link.State
	local stamps: { { stamp: any, mark: Frame, rest: UDim2 } } = {}
	for i, one in TOWN do
		local rest = at(1, -64 - (i - 1) // DOWN * 67, 0, under() + (i - 1) % DOWN * (HIGH + 9))
		local stamp = Stamp.square(gui, 58, HIGH, rest, one.icon, one.word, one.paint, function()
			local view = State and State.view
			if one.page == "grind" and Places.grinding() then
				api.visit("square")
			elseif one.page ~= "" then
				api.visit(one.page)
			elseif view and Power.word(view.power, Levels.get(Levels.top(view)).base) == "Hard" then
				api.open("map") -- nobody walks into a level that is too hard by accident: the map says what each one asks for
			else
				api.fight()
			end
		end)
		stamp.button.Name, stamp.button.Visible = "Town" .. one.word, false
		stamps[i] = { stamp = stamp, mark = markOn(stamp.button), rest = stamp.button.Position }
		table.insert(Places.keep, stamp.button)
	end
	local hub, shown, away = false, false, false
	local sway: Tween? = nil
	local function update(view: any)
		-- after the first beast everything is there, even while the tutorial still goes on
		local on = hub and view ~= nil and view.book ~= "" and (view.settings.tutorial ~= "new" or (view.forges or 0) > 0)
		if on and not shown then
			for i, one in stamps do
				one.stamp.button.Position = one.rest + at(0, 90, 0, 0)
				Motion.over(one.stamp.button, 0.3, { Position = one.rest }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.07 * i)
			end
		end
		shown = on
		for _, one in stamps do
			one.stamp.button.Visible = on
		end
		if not on then
			return
		end
		local ready = Ready.of(view)
		stamps[2].mark.Visible = ready.forge == true
		stamps[3].mark.Visible = not view.training and next(view.beasts) ~= nil
		stamps[5].mark.Visible = ready.enhance == true
		stamps[6].mark.Visible = ready.power == true
		-- while you grind, the button says what it brings in a minute. Among the stations it leads back to the town
		local train = stamps[3].stamp
		local label = train.face:FindFirstChildOfClass("TextLabel") :: TextLabel
		label.Text = if away then "Town" elseif view.training then "+" .. Fmt.number(view.training.rate or 0) else "Grind"
		if (view.training ~= nil) ~= (sway ~= nil) then
			if sway then
				sway:Cancel()
				sway = nil
			else
				sway = Motion.sway(train.sign, 0.6, { Rotation = 8 })
			end
		end
	end
	if State then
		clean:add(State.on("*", update))
	end
	local wait = 0
	clean:add(Motion.each(gui, function(dt)
		wait -= dt
		if wait <= 0 then
			wait = 0.5
			if away ~= Places.grinding() and State then
				away = not away
				stamps[3].stamp.paint(TOWN[3].paint, if away then "leave" else nil)
				update(State.view)
			end
		end
	end))
	return function(on: boolean)
		hub = on
		if State then
			update(State.view)
		end
	end
end

-- The way to donate, below the gift of the day. It never asks for a look by itself, and it only is there when Roblox has
-- something to pay with and the first lesson is over.
local function donate(gui: Instance, clean: any, api: any): (boolean) -> ()
	local State, hub = Link.State, false
	local stamp = Stamp.square(gui, 58, HIGH, at(1, -198, 0, under() + HIGH + 9), "health", "Donate", Button.paint(E.glass.main), function()
		api.visit("donate")
	end)
	stamp.button.Name, stamp.button.Visible = "TownDonate", false
	table.insert(Places.keep, stamp.button)
	local function update(view: any)
		stamp.button.Visible = hub and view ~= nil and view.donate ~= nil and view.book ~= "" and view.settings.tutorial ~= "new"
	end
	if State then
		clean:add(State.on("*", update))
	end
	return function(on: boolean)
		hub = on
		update(State and State.view)
	end
end

-- ───────────── the corner ─────────────
local function corner(gui: Instance, clean: any, api: any): (boolean) -> ()
	local row = Make.box(gui, at(0, 260, 0, HIGH), at(1, -6, 0, math.max(4, (Fit.top - HIGH) / 2)), { AnchorPoint = Vector2.new(1, 0), Name = "Buttons" })
	Make.list(row, true, 7, { HorizontalAlignment = Enum.HorizontalAlignment.Right })
	local State, Run, Actions = Link.State, Link.Run, Link.Actions
	local bag = Satchel.build(gui, clean, under(), HIGH, function()
		local view = State and State.view
		local sale = view and view.sale or {}
		if not view or not Satchel.full(view) then
			api.open("loot")
		elseif sale.bigBag or sale.giantBag then
			api.open("shop", if sale.bigBag then "bigBag" else "giantBag")
		else
			api.open("power", "bag")
		end
	end)
	local sure = 0 -- until when a second press counts
	local leave: Stamp.Stamp
	leave = Stamp.square(row, 54, HIGH, UDim2.new(), "leave", "Home", PLAIN, function()
		local view = State and State.view
		-- in the middle of a fight the bag stays behind, so it asks once. A speed run brings it home
		local n = if Run and Run.phase == "fight" and not Run.race and view then Loot.count(view.bag) else 0
		if n > 0 and os.clock() > sure then
			sure = os.clock() + ASK
			leave.paint(RED)
			api.toast(`You lose {n} {if n == 1 then "piece" else "pieces"}. {if Link.thumbs() then "Tap" else "Press"} again to go`, "bad")
			task.delay(ASK, function()
				leave.paint(PLAIN)
			end)
		elseif Actions then
			sure = 0
			Actions.leave()
		end
	end)
	local auto = Stamp.square(row, 54, HIGH, UDim2.new(), "auto", "Auto", PLAIN, function()
		if Actions and Run then
			Actions.setAuto(not Run.auto)
		end
	end)
	local book = Stamp.square(row, 58, HIGH, UDim2.new(), "book", "Book", BOOK, function()
		api.open("home")
	end)
	Keys.sign(book.button, "book", 21, at(0, 5, 0, 9), { AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 9 })
	local mark = markOn(book.button)
	table.insert(Places.keep, book.button)
	Link.spots.book, Link.spots.auto, Link.spots.leave = book.button, auto.button, leave.button

	local on: boolean? = nil
	local sway: Tween? = nil
	local function update()
		local view = State and State.view
		local away = Run ~= nil and Run.area ~= nil and not Link.first
		book.button.Visible = not Link.first
		leave.button.Visible = away
		bag(away)
		auto.button.Visible = away and Ready.auto(view)
		local now = Run ~= nil and Run.auto == true
		if now ~= on then
			on = now
			auto.paint(if now then GREEN else PLAIN)
			if sway then
				sway:Cancel()
			end
			if now then
				sway = Motion.sway(auto.sign, 0.5, { Position = auto.sign.Position + at(0, 5, 0, 0) })
			end
		end
		local ready = false
		for _, yes in Ready.of(view) do
			ready = ready or yes
		end
		if ready and not mark.Visible then
			Motion.beat(book.button, 1.2)
		end
		mark.Visible = ready
	end
	-- the mark asks for a look from time to time
	local wait = 3
	Motion.each(book.button, function(dt)
		wait -= dt
		if wait < 0 then
			wait = 4
			if mark.Visible and gui:IsA("ScreenGui") and gui.Enabled then
				Motion.beat(mark, 1.7)
				Motion.shake(book.face, px(2.5), 0.4)
			end
		end
	end)
	if State then
		clean:add(State.on("*", update))
	end
	if Run then
		clean:add(Run.on("auto", update))
	end
	return update
end

function Hud.build(clean: any, api: any): ScreenGui
	local gui = clean:add(Fit.layer("Hud", Theme.Layer.hud))
	table.clear(Places.keep)
	local own, buttons, todo, give = purse(gui, clean), corner(gui, clean, api), town(gui, clean, api), donate(gui, clean, api)
	boosts(gui, clean)
	local Run = Link.Run
	local function place()
		local hub = not (Run ~= nil and Run.area ~= nil)
		own(hub)
		buttons(hub)
		todo(hub)
		give(hub)
	end
	if Run then
		for _, event in { "enter", "leave" } do
			clean:add(Run.on(event, place))
		end
	end
	place()
	return gui
end

return Hud
