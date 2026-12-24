--!strict
-- The top of the screen. In the middle of the town: the next goal, one tap to go there. Top right: leave, auto and
-- your book, and what you own. In a fight the purse stays away until something lands in it.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Plate = require(Parts.Plate)
local Ready = require(Parts.Ready)
local Stamp = require(Parts.Stamp)
local Timers = require(Parts.Timers)
local Guide = require(script.Parent.Guide)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)
local E = Content.element
local PLAIN = { main = C.parchment, deep = C.oldPage, sign = C.ink }
local GREEN = { main = C.easy, deep = E.earth.deep, sign = C.white }
local BOOK = { main = E.paper.deep, deep = E.glass.deep, sign = C.pageWhite }
local STAY = 2.8 -- seconds the purse stays after a change in a fight
local HIGH = 50 -- the buttons in the corner

local Hud = {}

-- ───────────── the next goal ─────────────
local function goalRibbon(gui: Instance, clean: any, api: any): (boolean) -> ()
	local most = Fit.w - 2 * math.max(Fit.left + 14, 240)
	local w = math.clamp(most, 220, 340)
	local home = at(0.5, 0, 0, math.max(6, (Fit.top - 42) / 2) + 21)
	local ribbon = Button.bare(gui, at(0, w, 0, 48), home, function()
		api.go()
	end)
	ribbon.AnchorPoint, ribbon.Name = MIDDLE, "Goal"
	local blade = Plate.blade(ribbon, w - 40, 42, UDim2.fromScale(0.5, 0.5), C.ink, { Name = "Edge" })
	for _, f in blade:GetChildren() do
		if f:IsA("Frame") and f.ZIndex == 2 then
			f.BackgroundColor3 = C.gold
		end
	end
	local words = Make.text(blade, "number", 21, "", C.ink, { Size = at(1, -26, 1, -6), TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3 })
	local arrow = Icon.draw(blade, "right", 18, C.ink, C.gold)
	arrow.AnchorPoint, arrow.Position, arrow.ZIndex = MIDDLE, at(1, -4, 0.5, 0), 3
	Motion.sway(arrow, 0.55, { Position = at(1, 3, 0.5, 0) })
	-- how far along you are
	local track = Make.box(blade, at(1, -26, 0, 4), at(0, 0, 1, -9), { BackgroundColor3 = C.goldDeep, BackgroundTransparency = 0.35, ZIndex = 3, Name = "Track" })
	Make.round(track)
	local fill = Make.box(track, UDim2.fromScale(0, 1), nil, { BackgroundColor3 = C.danger, Name = "Fill" })
	Make.round(fill)
	Link.spots.goal = ribbon

	local shown, last = false, ""
	ribbon.Visible = false
	local function update(view: any)
		if view.goal.text ~= last then
			local first = last == ""
			last = view.goal.text
			words.Text = last
			if not first then
				Motion.beat(ribbon, 1.12)
			end
		end
		local share = math.clamp(view.goal.share, 0, 1)
		track.Visible = share > 0 and share < 1
		Motion.to(fill, "big", { Size = UDim2.fromScale(share, 1) })
	end
	local State = Link.State
	if State then
		clean:add(State.on("*", update))
		if State.view then
			update(State.view)
		end
	end
	return function(on: boolean)
		if on == shown then
			return
		end
		shown = on
		ribbon.Visible = true
		if on then
			ribbon.Position = home - at(0, 0, 0, 80)
		end
		Motion.to(ribbon, if on then "normal" else "leave", { Position = if on then home else home - at(0, 0, 0, 90) }).Completed:Once(function()
			ribbon.Visible = shown
		end)
	end
end

-- ───────────── what you own ─────────────
local function purse(gui: Instance, clean: any): (boolean) -> ()
	local box = Make.box(gui, at(0, 0, 0, 34), nil, { AnchorPoint = Vector2.new(1, 0), AutomaticSize = Enum.AutomaticSize.X, Name = "Purse" })
	Make.corner(box, 7)
	box.BackgroundColor3, box.BackgroundTransparency = C.ink, 0.1
	Make.list(box, true, 6)
	Make.pad(box, 10, 0, 12, 0)
	local inkSign = Icon.draw(box, "ink", 20, E.ink.glow, C.ink, C.white)
	local ink = Make.word(box, "number", 21, "0", C.white, {})
	Make.box(box, at(0, 6, 0, 4))
	Icon.draw(box, "page", 19, C.goldPale, C.ink)
	local torn = Make.word(box, "number", 21, "0", C.white, {})
	Link.spots.ink, Link.spots.torn = inkSign, torn

	local hub, turn, lastInk, lastTorn = false, 0, -1, -1
	local function show(on: boolean, now: boolean?)
		local to = if hub then at(1, -72, 0, (Fit.top - 34) / 2 + 3) else at(1, if on then -6 else 220, 0, Fit.top + 4)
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
		show(inHub, first)
	end
end

-- ───────────── running boosts ─────────────
local function boosts(gui: Instance, clean: any)
	local row = Make.box(gui, at(0, 200, 0, 30), at(1, -6, 0, Fit.top + 44), { AnchorPoint = Vector2.new(1, 0), Name = "Boosts" })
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

-- ───────────── the corner ─────────────
local function corner(gui: Instance, clean: any, api: any): (boolean) -> ()
	local row = Make.box(gui, at(0, 260, 0, HIGH), at(1, -6, 0, math.max(4, (Fit.top - HIGH) / 2)), { AnchorPoint = Vector2.new(1, 0), Name = "Buttons" })
	Make.list(row, true, 7, { HorizontalAlignment = Enum.HorizontalAlignment.Right })
	local State, Run, Actions = Link.State, Link.Run, Link.Actions
	local leave = Stamp.square(row, 54, HIGH, UDim2.new(), "leave", "Leave", PLAIN, function()
		if Actions then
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
	local mark = Plate.gem(book.button, at(1, -4, 0, 4), 18, C.gold, { ZIndex = 9 })
	Make.stroke(mark, C.ink, 2)
	Link.spots.book, Link.spots.auto, Link.spots.leave = book.button, auto.button, leave.button

	local on: boolean? = nil
	local sway: Tween? = nil
	local function update()
		local view = State and State.view
		leave.button.Visible = Run ~= nil and Run.area ~= nil
		auto.button.Visible = Run ~= nil and Run.area ~= nil and Ready.auto(view)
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
	local goal, own, buttons = goalRibbon(gui, clean, api), purse(gui, clean), corner(gui, clean, api)
	boosts(gui, clean)
	local Run = Link.Run
	local function place()
		local hub = not (Run ~= nil and Run.area ~= nil)
		goal(hub and not Guide.on())
		own(hub)
		buttons(hub)
	end
	if Run then
		for _, event in { "enter", "leave" } do
			clean:add(Run.on(event, place))
		end
	end
	Link.changed = place
	place()
	return gui
end

return Hud
