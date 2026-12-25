--!strict
-- What the Lost Chapters add to the fight screen: three notes to pick from after a boss, the ring around the beast button
-- that fills until the beast can grow, the buttons for the open page and the pen, drawing on the ground, the name of a
-- mixed spell where it lands, and a red mark while Red Ink is on.
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = require(Shared:WaitForChild("Rules"):WaitForChild("Chapters"))
local Parts = script.Parent.Parent.Parts
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Plate = require(Parts.Plate)
local Ring = require(Parts.Ring)
local Stamp = require(Parts.Stamp)
local Column = require(script.Parent.Column)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE, TOP = Vector2.new(0.5, 0.5), Vector2.new(0.5, 0)
local CENTER = Enum.TextXAlignment.Center
local E = Content.element
-- every note has the colour of what it makes stronger
local COLOR: { [string]: any } = {
	quill = E.fire, health = E.earth, bolt = E.water, orbit = E.sound, burst = E.storm, beast = E.fire, crown = E.storm, hourglass = E.frost,
	power = E.earth, ink = E.ink, luck = E.air, bag = E.paper,
}
local KEY = Enum.KeyCode.T -- makes the beast grow
local PAGE_KEY, PEN_KEY = Enum.KeyCode.X, Enum.KeyCode.C
local LOW = 100 -- a note that is less high than this has no room for its picture
local DRAW = 6 -- seconds to begin a line before the pen is put away
local FIRST = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3 } -- the keys that pick a note

local Chapters = {}

local function ask(name: string, ...: any)
	Link.call(Link.Actions, "ask", name, ...)
end

-- ───────────── three notes after a boss ─────────────

local function card(parent: Instance, id: string, x: number, w: number, h: number, wait: number, fn: () -> ()): TextButton
	local note = Rules.notes[id]
	local paint = COLOR[note.icon]
	local b = Button.bare(parent, at(0, w, 0, h), at(0, x, 0, 0), fn, nil, "ui.take")
	b.Name = id
	local panel = Plate.panel(b, UDim2.fromScale(1, 1), UDim2.new(), paint.deep)
	panel.ClipsDescendants = true
	if h < LOW then -- a low row that ends above the round buttons: the sign, and the words beside it
		Page.sign(panel, note.icon, 23, paint.main, at(0, 9, 0.5, -11.5)).ZIndex = 3
		Page.loud(panel, "title", 19, note.name, C.white, { Size = at(1, -43, 0, 20), Position = at(0, 40, 0, 2), ZIndex = 3 })
		Page.loud(panel, "label", 14.5, note.text, C.goldPale, { Size = at(1, -43, 0, 16), Position = at(0, 40, 0, 23), ZIndex = 3 })
		Motion.arrive(b, wait)
		return b
	end
	Motion.turn(Plate.rays(panel, UDim2.fromScale(1.5, 1.5), UDim2.fromScale(-0.25, -0.42), paint.main, 0.45, 7), 40)
	local shade = Make.box(panel, UDim2.fromScale(1, 0.62), UDim2.fromScale(0, 0.38), { BackgroundColor3 = C.ink, ZIndex = 2 })
	Make.fade(shade, 90, { 0, 0, 0.45, 0.85, 1, 0.95 })
	local sign = Page.sign(panel, note.icon, h * 0.3, paint.main, at(0.5, -h * 0.15, 0, h * 0.1))
	sign.ZIndex = 3
	Page.loud(panel, "title", h * 0.155, note.name, C.white, { Size = at(1, -8, 0, h * 0.18), Position = at(0, 4, 0, h * 0.5), TextXAlignment = CENTER, ZIndex = 3 })
	Page.loud(panel, "label", h * 0.105, note.text, C.goldPale, {
		Size = at(1, -14, 0, h * 0.26), Position = at(0, 7, 0, h * 0.7), TextXAlignment = CENTER, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, ZIndex = 3,
	})
	Motion.arrive(b, wait)
	return b
end

local function notes(gui: ScreenGui, view: any): Frame
	local offer, til = view.chapters.offer, view.chapters.til
	local low = Fit.h < 560 -- phones and low windows have no room for whole cards
	local w, h, gap = if low then 142 else 190, if low then 44 else 200, if low then 7 else 14
	local under, big = if low then 28 else 42, if low then 26 else 34 -- where the cards begin, how high the words above them are
	local wide = 3 * w + 2 * gap
	local box = Make.box(gui, at(0, wide, 0, h + under), at(0.5, 0, 0, 0), { AnchorPoint = TOP, Name = "Notes" })
	Column.join(box, h + under, Column.wall)
	local head = Make.box(box, at(0, 190, 0, big), at(0.5, 0, 0, 0), { AnchorPoint = TOP })
	Plate.blade(head, 150, big - 2, UDim2.fromScale(0.5, 0.5), C.gold)
	Page.loud(head, "title", big * 0.7, "Pick a note", C.goldPale, { TextXAlignment = CENTER, Position = at(0, -10, 0, 0), ZIndex = 4 })
	local clock = Make.box(head, at(0, big * 0.7, 0, big * 0.7), at(1, -30, 0.5, 0), { AnchorPoint = MIDDLE, ZIndex = 4 })
	local ring = Ring.new(clock, px(big * 0.7), big * 0.12, C.gold)
	local cards = Make.box(box, at(1, 0, 0, h), at(0, 0, 0, under))
	local buttons: { TextButton } = {}
	local picked = false
	local function pick(i: number)
		if picked then
			return
		end
		picked = true
		ask("Note", i)
		for n, b in buttons do
			if n == i then
				Motion.beat(b, 1.12)
			else
				Motion.to(b, "leave", { Position = b.Position + at(0, 0, 0, 260) })
			end
		end
	end
	for i, id in offer do
		buttons[i] = card(cards, id, (i - 1) * (w + gap), w, h, 0.09 * (i - 1), function()
			pick(i)
		end)
	end
	local keys = UserInputService.InputBegan:Connect(function(input, taken)
		local i = FIRST[input.KeyCode]
		if i and not taken then
			pick(i)
		end
	end)
	box.Destroying:Once(function()
		keys:Disconnect()
	end)
	Motion.each(box, function()
		ring:set((til - Workspace:GetServerTimeNow()) / Rules.choose)
	end)
	return box
end

-- ───────────── the beast grows ─────────────

-- The key of a button, for players without a touch screen.
local function keyChip(button: GuiObject, y: number, text: string)
	if Link.thumbs() or text == "" then
		return
	end
	local chip = Make.box(button, at(0, 26, 0, 24), UDim2.fromScale(0.5, y), { AnchorPoint = MIDDLE, BackgroundColor3 = C.pageWhite, ZIndex = 6 })
	Make.corner(chip, 5)
	Make.stroke(chip, C.ink, 2.2)
	Make.text(chip, "number", 18, text, C.ink, { TextXAlignment = CENTER, Size = UDim2.fromScale(1, 1) })
end

-- Lies over the beast button, wherever that is. The ring fills with damage. When it is full, the whole thing is a button.
-- It has the same kind of layer as that button, so that both count their places from the same corner.
local function growth(layer: ScreenGui): (any) -> ()
	local home: GuiObject? = nil
	local box: Frame? = nil
	local ring: any, button: TextButton? = nil, nil
	local function build(spot: GuiObject)
		if box then
			box:Destroy()
		end
		local size = math.round(spot.Size.X.Offset * 1.18)
		local new = Make.box(layer, UDim2.fromOffset(size, size), UDim2.new(), { AnchorPoint = MIDDLE, Name = "Growth" })
		ring = Ring.new(new, size, 5, C.gold)
		local b = Button.bare(new, UDim2.fromScale(1, 1), nil, function()
			ask("Grow")
		end, nil, "unlock.use")
		b.Visible, b.ZIndex = false, 3
		local plate = Make.box(b, UDim2.fromScale(0.86, 0.86), UDim2.fromScale(0.07, 0.07), { BackgroundColor3 = C.gold })
		Make.round(plate)
		Make.stroke(plate, C.ink, 2.6)
		local sign = Icon.draw(plate, "up", size / Fit.unit * 0.38, C.ink, C.gold)
		sign.AnchorPoint, sign.Position = TOP, UDim2.fromScale(0.5, 0.05)
		Make.text(plate, "number", 19, "Grow", C.ink, { TextXAlignment = CENTER, Size = UDim2.fromScale(1, 0.36), Position = UDim2.fromScale(0, 0.52), ZIndex = 2 })
		keyChip(new, 0.92, Link.call(Link.Input, "label", "special") or "") -- the ring runs over the button's own one
		keyChip(b, 0.98, KEY.Name)
		home, box, button = spot, new, b
	end
	return function(view: any)
		local mine = view.chapters
		local spot = Link.spots.beast
		if not spot or not mine or not mine.gauge or not Link.Run.area then
			if box then
				box.Visible = false
			end
			return
		end
		if spot ~= home or not box then
			build(spot)
		end
		local frame, b = box :: Frame, button :: TextButton
		local middle = spot.AbsolutePosition + spot.AbsoluteSize / 2 - layer.AbsolutePosition
		frame.Position = UDim2.fromOffset(middle.X, middle.Y)
		frame.Visible = spot.Visible and not mine.offer -- the cards lie over the buttons
		local giant = if mine.giant then mine.giant - Workspace:GetServerTimeNow() else 0
		local full = mine.gauge >= 1 and giant <= 0
		ring:paint(if giant > 0 then C.danger else C.gold)
		ring:set(if giant > 0 then giant / Rules.colossus.time else mine.gauge)
		if full ~= b.Visible then
			b.Visible = full
			if full then
				Motion.pop(frame, 0.7)
				Link.sound("ui.ready")
			end
		end
	end
end

-- ───────────── the page and the pen ─────────────

type Tool = { button: TextButton, update: (number?) -> boolean }

-- A round button that fills up again. ready = server time. update says whether it can be used now.
local function tool(layer: ScreenGui, icon: string, key: Enum.KeyCode, paint: Stamp.Paint, wait: number, fn: () -> ()): Tool
	local size = Fit.pick(50, 62, 78)
	local s = px(size)
	local b = Button.bare(layer, UDim2.fromOffset(s, s), nil, fn, nil, "unlock.use")
	b.AnchorPoint, b.Name, b.Visible = MIDDLE, icon, false
	local round = Stamp.round(b, s, paint)
	local sign = Icon.draw(round.face, icon, size * 0.5, paint.sign, paint.main)
	sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.5)
	local veil = Make.box(b, UDim2.new(1, -px(6), 1, -px(6)), UDim2.fromScale(0.5, 0.5), { AnchorPoint = MIDDLE, BackgroundColor3 = C.ink, BackgroundTransparency = 0.45, ZIndex = 3 })
	Make.round(veil)
	local ring = Ring.new(b, s, 4, C.white)
	keyChip(b, 1, key.Name)
	local waiting = false
	return { button = b, update = function(ready: number?): boolean
		local left = if ready then ready - Workspace:GetServerTimeNow() else 0
		if waiting and left <= 0 then
			Motion.beat(b, 1.2)
			Link.sound("ui.ready")
		end
		waiting = left > 0
		veil.Visible, ring.frame.Visible = waiting, waiting
		ring:set(1 - left / wait)
		return not waiting
	end }
end

-- While somebody draws, the whole screen is paper: the next touch leaves ink on the ground.
local function canvas(gui: ScreenGui): (GuiObject, (boolean) -> ())
	local sheet = Make.new("TextButton", gui, { Name = "Canvas", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 0 })
	local head = Make.box(sheet, at(0, 250, 0, 38), at(0.5, 0, 0, Fit.pick(84, 116, 126)), { AnchorPoint = TOP })
	Plate.blade(head, 230, 36, UDim2.fromScale(0.5, 0.5), C.gold)
	Page.loud(head, "title", 25, "Draw on the ground", C.goldPale, { TextXAlignment = CENTER, ZIndex = 4 })
	local ink = Make.box(sheet, at(0, 160, 0, 8), at(0.5, 0, 0, Fit.pick(126, 160, 170)), { AnchorPoint = TOP, BackgroundColor3 = C.ink })
	Make.corner(ink, 4)
	local fill = Make.box(ink, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.goldPale })
	Make.corner(fill, 4)
	local finger: any = nil
	local til = 0
	local function show(on: boolean)
		sheet.Visible, finger, til = on, nil, os.clock() + DRAW
		if on then
			Motion.pop(head, 0.6)
		end
	end
	local function done()
		local text: string? = Link.call(Link.Pen, "up")
		show(false)
		if text then
			ask("Pen", text)
		end
	end
	sheet.InputBegan:Connect(function(input)
		if not finger and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
			finger = input
			Link.call(Link.Pen, "down", input.Position.X, input.Position.Y)
			Link.sound("ui.tap")
		end
	end)
	local moved = UserInputService.InputChanged:Connect(function(input)
		if finger and (input == finger or (finger.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
			Link.call(Link.Pen, "to", input.Position.X, input.Position.Y)
		end
	end)
	local ended = UserInputService.InputEnded:Connect(function(input)
		if finger and (input == finger or input.UserInputType == finger.UserInputType) then
			done()
		end
	end)
	sheet.Destroying:Once(function()
		moved:Disconnect()
		ended:Disconnect()
	end)
	Motion.each(sheet, function()
		if sheet.Visible then
			fill.Size = UDim2.fromScale(Link.call(Link.Pen, "ink") or 1, 1)
			if not finger and os.clock() > til then
				show(false)
			end
		end
	end)
	return sheet, show
end

-- Both buttons. On a phone they stand on the arc of the spells, on a computer at the end of the row.
local function tools(gui: ScreenGui, layer: ScreenGui): ((any) -> (), (Enum.KeyCode) -> ())
	local sheet, draw = canvas(gui)
	local function page()
		ask("Page")
	end
	local function pen()
		local again = sheet.Visible
		draw(not again)
		if again then -- a second tap: the pen finds its own way
			ask("Pen", "")
		end
	end
	local paper: Stamp.Paint = { main = C.pageWhite, deep = C.goldDeep, sign = C.ink }
	local dark: Stamp.Paint = { main = C.night, deep = C.ink, sign = C.goldPale }
	local one = tool(layer, "page", PAGE_KEY, paper, Rules.page.wait, page)
	local two = tool(layer, "quill", PEN_KEY, dark, Rules.pen.wait, pen)
	local canPage, canPen = false, false
	local function place(b: TextButton, spot: GuiObject?, x: number, y: number, shown: boolean): boolean
		b.Visible = spot ~= nil and shown and spot.Visible
		if spot then
			local middle = spot.AbsolutePosition + spot.AbsoluteSize / 2 - layer.AbsolutePosition
			b.Position = UDim2.fromOffset(middle.X + px(x), middle.Y + px(y))
		end
		return b.Visible
	end
	local function update(view: any)
		local mine = view.chapters
		local shown = mine ~= nil and Link.Run.area ~= nil and not mine.offer
		local spot = if Link.thumbs() then Link.spots.skill2 else Link.spots.dodge
		local x, y = if Link.thumbs() then -5 else 122, if Link.thumbs() then -64 else 0
		canPage = place(one.button, spot, x, y, shown and mine.page ~= nil) and one.update(mine.page)
		x, y = if Link.thumbs() then -60 else 222, if Link.thumbs() then -28 else 0
		canPen = place(two.button, spot, x, y, shown and mine.pen ~= nil) and two.update(mine.pen)
		if sheet.Visible and not two.button.Visible then
			draw(false)
		end
	end
	return update, function(key: Enum.KeyCode)
		if key == PAGE_KEY and canPage then
			page()
		elseif key == PEN_KEY and canPen then
			pen()
		end
	end
end

-- ───────────── small things ─────────────

-- The name of what two books did together, where it happened.
local function shout(gui: ScreenGui, e: any)
	local root = Link.Run.centre
	if not root then
		return
	end
	local spot, far = Fit.see(gui, Vector3.new(e.x, root.Y + 11, e.z))
	if far <= 0 then
		return
	end
	local book = Content.book[e.book]
	local color = if book then E[book.element].glow else C.goldPale
	local size = Fit.pick(30, 38, 40)
	local label = Page.loud(gui, "title", size, e.mix, color, {
		AnchorPoint = MIDDLE, Size = at(0, 240, 0, size * 1.3), TextXAlignment = CENTER, Name = "Mix",
		Position = UDim2.fromOffset(spot.X, spot.Y),
	})
	Motion.pop(label, 0.4)
	Motion.over(label, 0.9, { Position = label.Position - at(0, 0, 0, 34) })
	Motion.over(label, 0.35, { TextTransparency = 1 }, nil, nil, 0.6)
	local line = label:FindFirstChildOfClass("UIStroke")
	if line then
		Motion.over(line, 0.35, { Transparency = 1 }, nil, nil, 0.6)
	end
	task.delay(1, function()
		label:Destroy()
	end)
end

-- a red stone with the strength of the curse, on the corner of the player's own sign
local function mark(layer: ScreenGui): (any) -> ()
	local box = Make.box(layer, at(0, 26, 0, 26), nil, { AnchorPoint = MIDDLE, Visible = false, Name = "Curse" })
	Plate.gem(box, UDim2.fromScale(0.5, 0.5), 30, C.ink)
	Plate.gem(box, UDim2.fromScale(0.5, 0.5), 25, C.danger:Lerp(C.ink, 0.25), { ZIndex = 2 })
	local number = Page.loud(box, "number", 17, "", C.white, { TextXAlignment = CENTER, ZIndex = 3 })
	return function(view: any)
		local spot = Link.spots.you
		local n = if view.chapters and Rules.open(view, "red") then view.chapters.curse else 0
		box.Visible = n > 0 and spot ~= nil and Link.Run.area ~= nil
		number.Text = tostring(n)
		if spot and box.Visible then
			local corner = spot.AbsolutePosition + spot.AbsoluteSize * 0.2 - layer.AbsolutePosition
			box.Position = UDim2.fromOffset(corner.X, corner.Y)
		end
	end
end

function Chapters.build(clean: any, _: any): ScreenGui
	local gui = clean:add(Fit.layer("Chapters", Theme.Layer.hud + 1, true))
	local State, Run = Link.State, Link.Run
	if not State or not Run then
		return gui
	end
	local above = clean:add(Fit.layer("Growth", Theme.Layer.hud + 2))
	local grow, curse = growth(above), mark(above)
	local hands, press = tools(gui, above)
	local cards: Frame?, shown = nil, 0
	local function offers(view: any)
		local mine = view.chapters
		local til = if mine and mine.offer then mine.til else 0
		if til ~= shown then
			shown = til
			local old = cards
			cards = if til > 0 then notes(gui, view) else nil
			if old then
				Column.leave(old)
				task.delay(0.15, function()
					Motion.vanish(old)
				end)
			end
		end
	end
	local view = State.view
	if view then
		offers(view)
	end
	clean:add(State.on("chapters", offers))
	clean:add(Run.on("strike", function(e: any)
		if e.mix then
			task.delay(math.max(0, (e.hitAt or 0) - Workspace:GetServerTimeNow()), shout, gui, e)
		end
	end))
	clean:add(UserInputService.InputBegan:Connect(function(input, taken)
		local mine = State.view and State.view.chapters
		if input.KeyCode == KEY and not taken and mine and mine.gauge and mine.gauge >= 1 then
			ask("Grow")
		elseif not taken then
			press(input.KeyCode)
		end
	end))
	local wait = 0
	Motion.each(gui, function(dt)
		above.Enabled = gui.Enabled
		wait -= dt
		if wait <= 0 and State.view then
			wait = 0.1
			grow(State.view)
			curse(State.view)
			hands(State.view)
		end
	end)
	return gui
end

return Chapters
