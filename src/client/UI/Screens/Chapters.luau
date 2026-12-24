--!strict
-- What the Lost Chapters add to the fight screen: three notes to pick from after a boss, the ring around the beast button
-- that fills until the beast can grow, the name of a mixed spell where it lands, and a red mark while Red Ink is on.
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
	local w, h, gap = Fit.pick(158, 190, 190), Fit.pick(150, 200, 200), 14
	local wide = 3 * w + 2 * gap
	local box = Make.box(gui, at(0, wide, 0, h + 42), at(0.5, 0, 0, Fit.pick(88, 120, 130)), { AnchorPoint = TOP, Name = "Notes" })
	local head = Make.box(box, at(0, 190, 0, 34), at(0.5, 0, 0, 0), { AnchorPoint = TOP })
	Plate.blade(head, 150, 32, UDim2.fromScale(0.5, 0.5), C.gold)
	Page.loud(head, "title", 24, "Pick a note", C.goldPale, { TextXAlignment = CENTER, Position = at(0, -10, 0, 0), ZIndex = 4 })
	local clock = Make.box(head, at(0, 24, 0, 24), at(1, -30, 0.5, 0), { AnchorPoint = MIDDLE, ZIndex = 4 })
	local ring = Ring.new(clock, px(24), 4, C.gold)
	local cards = Make.box(box, at(1, 0, 0, h), at(0, 0, 0, 42))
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
				Motion.over(b, 0.35, { Position = b.Position - at(0, 0, 0, 30) }, Enum.EasingStyle.Back, Enum.EasingDirection.In, 0.18)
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
		if not Link.thumbs() then
			local chip = Make.box(b, at(0, 26, 0, 24), UDim2.fromScale(0.5, 0.98), { AnchorPoint = MIDDLE, BackgroundColor3 = C.pageWhite, ZIndex = 4 })
			Make.corner(chip, 5)
			Make.stroke(chip, C.ink, 2.2)
			Make.text(chip, "number", 18, KEY.Name, C.ink, { TextXAlignment = CENTER, Size = UDim2.fromScale(1, 1) })
		end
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

-- ───────────── small things ─────────────

-- The name of what two books did together, where it happened.
local function shout(gui: ScreenGui, e: any)
	local camera = Workspace.CurrentCamera
	local root = Link.Run.centre
	if not camera or not root then
		return
	end
	local spot, seen = camera:WorldToViewportPoint(Vector3.new(e.x, root.Y + 11, e.z))
	if not seen then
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

-- a red stone with the strength of the curse, right of the marks under the wave's name
local function mark(gui: ScreenGui): (any) -> ()
	local box = Make.box(gui, at(0, 26, 0, 26), at(0.5, 128, 0, 40), { Visible = false, Name = "Curse" })
	Plate.gem(box, UDim2.fromScale(0.5, 0.5), 30, C.ink)
	Plate.gem(box, UDim2.fromScale(0.5, 0.5), 25, C.danger:Lerp(C.ink, 0.25), { ZIndex = 2 })
	local number = Page.loud(box, "number", 17, "", C.white, { TextXAlignment = CENTER, ZIndex = 3 })
	return function(view: any)
		local n = if view.chapters and Rules.open(view, "red") then view.chapters.curse else 0
		box.Visible = n > 0 and Link.Run.area ~= nil
		number.Text = tostring(n)
	end
end

function Chapters.build(clean: any, _: any): ScreenGui
	local gui = clean:add(Fit.layer("Chapters", Theme.Layer.hud + 1, true))
	local State, Run = Link.State, Link.Run
	if not State or not Run then
		return gui
	end
	local above = clean:add(Fit.layer("Growth", Theme.Layer.hud + 2))
	local grow, curse = growth(above), mark(gui)
	local cards: Frame?, shown = nil, 0
	local function offers(view: any)
		local mine = view.chapters
		local til = if mine and mine.offer then mine.til else 0
		if til ~= shown then
			shown = til
			local old = cards
			cards = if til > 0 then notes(gui, view) else nil
			if old then
				task.delay(0.6, old.Destroy, old)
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
		end
	end)
	return gui
end

return Chapters
