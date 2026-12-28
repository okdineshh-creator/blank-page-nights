--!strict
-- The tutorial on screen: one short line at the top, how far you are, a pointer at the button to use, and Skip.
-- The steps themselves and the gold line on the ground come from outside: UI.guide(id, info), UI.guide() to end.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Signal = require(Shared:WaitForChild("Util"):WaitForChild("Signal"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Plate = require(Parts.Plate)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)
local MID = Enum.TextXAlignment.Center

-- text = the line at the top, spot = the button it points at, press = what to do with it, icon = the sign in front
type Step = { text: string, icon: string, spot: string?, press: string?, walk: boolean? }
local STEPS: { [string]: Step } = {
	walk = { text = "Follow gold to Wave 1", icon = "map", walk = true },
	barrier = { text = "Walk to the barrier", icon = "wall", walk = true },
	cross = { text = "Walk through the gap", icon = "wall", walk = true },
	wave = { text = "Beat the wave", icon = "bolt", spot = "basic", press = "Hold" },
	dodge = { text = "Dodge out of the red mark", icon = "dodge", spot = "dodge", press = "Tap" },
	burst = { text = "Use your big spell", icon = "big", spot = "ultimate", press = "Tap" },
	loot = { text = "Walk over the loot", icon = "bag" },
	choice = { text = "Go on, or take your loot home", icon = "wall" },
	home = { text = "Your bag is full. Go home", icon = "leave", spot = "home", press = "Tap" },
	forgeHome = { text = "Go home and forge a beast", icon = "forge", spot = "home", press = "Tap" },
	forge = { text = "Forge your first beast", icon = "forge", walk = true },
	train = { text = "Send your beast to train", icon = "train", walk = true },
	mark = { text = "Strike when the ring closes", icon = "train" },
	done = { text = "You are ready", icon = "check" },
}
local DONE = 2.6 -- seconds the last line stays

local Guide = { changed = Signal.new() } -- fires when the line comes, moves or goes
local HIGH = 66 -- the line with its stones
local LEAST = 330 -- it goes between the buttons at the top when it has this much room there
local OURS = 130 -- our own buttons at the top right during a run

type Now = { id: string, info: any }
local now: Now? = nil
local resting: { [string]: boolean } = {} -- who speaks over the whole screen right now
local redraw: ((fresh: boolean) -> ())? = nil
local low = 0

-- true while something speaks over the whole screen: then the line and the signs of the world step aside
function Guide.quiet(): boolean
	return next(resting) ~= nil
end

-- true while a step is shown, so the goal of the town can wait
function Guide.on(): boolean
	return now ~= nil and now.id ~= "done" and not Guide.quiet()
end

-- how far down the line reaches, 0 without one
function Guide.bottom(): number
	return low
end

-- the line steps aside while who speaks over the whole screen, and comes back after it
function Guide.rest(who: string, on: boolean)
	local before = Guide.quiet()
	resting[who] = if on then true else nil :: any
	if redraw and Guide.quiet() ~= before then
		redraw(before)
	end
end

-- shows a step, or ends the tutorial when id is left out
function Guide.show(id: string?, info: any?)
	if id == nil and (now == nil or now.id == "done") then
		return -- the last line leaves by itself
	end
	local again = now ~= nil and id == now.id
	now = if id then { id = id, info = info or {} } else nil
	if redraw then
		redraw(not again)
	end
end

-- the button a step points at. Home sits in the strip after a wave, or else in the corner
local function targetOf(spot: string): GuiObject?
	local target = Link.spots[spot]
	if spot == "home" and not (target and target.Parent) then
		target = Link.spots.leave
	end
	return if target and target.Parent and target.Visible then target else nil
end

-- ───────────── the pointer ─────────────
-- the name of the key, or nothing on phones
local function keyOf(step: Step): string
	return if step.spot and not Link.thumbs() then Link.call(Link.Input, "label", step.spot) or "" else ""
end
-- what to do with the button, in the words of the device: "Hold", "Hold click", "Press G"
local function order(step: Step): string
	local key = keyOf(step)
	if key == "" then
		return if Link.thumbs() then step.press or "Tap" else "Click"
	elseif key == "Click" then
		return if step.press == "Hold" then "Hold click" else "Click"
	end
	return `{if step.press == "Hold" then "Hold" else "Press"} {key}`
end

-- three drops of gold that fall towards the button, and what to do with it.
-- way = the direction they come from. words are left out where there is no room for them
local function point(gui: Instance, target: GuiObject, way: Vector2, words: string?): Frame
	local box = Make.box(gui, UDim2.fromScale(1, 1), nil, { Name = "Pointer" })
	local tip = Make.box(box, UDim2.new(), nil, { Name = "Tip" }) -- the edge of the button
	local wide, place = 0, UDim2.new()
	local function off(units: number): UDim2
		return UDim2.fromOffset(way.X * px(units), way.Y * px(units))
	end
	-- a button often still grows when its step begins, so the pointer stays at its edge
	local function follow()
		local size = target.AbsoluteSize
		wide = if way.X == 0 then size.Y else math.max(size.X, size.Y)
		place = Burst.placeOf(gui, target)
		tip.Position = place + UDim2.fromOffset(way.X * wide / 2, way.Y * wide / 2)
	end
	follow()
	for i, size in { 25, 17, 11 } do
		local gem = Plate.gem(tip, off(8 + i * 17), size, if i == 1 then C.gold else C.goldPale, { ZIndex = 5 - i, Name = "Drop" })
		Make.stroke(gem, C.ink, 2.4)
		task.delay(0.12 * (3 - i), function()
			if gem.Parent then
				Motion.sway(gem, 0.42, { Position = off(-3 + i * 15) })
			end
		end)
	end
	if words then
		-- the words stay on the screen, whichever corner the button sits in
		local bubble = Make.box(tip, at(0, 20, 0, 36), nil, { BackgroundColor3 = C.pageWhite, AutomaticSize = Enum.AutomaticSize.X, ZIndex = 6, Name = "Words" })
		Make.corner(bubble, 6)
		Make.stroke(bubble, C.ink, 2.6)
		Make.pad(bubble, 13, 0, 13, 0)
		Make.word(bubble, "number", 23, words, C.ink, { Size = UDim2.new(0, 0, 1, 0) })
		local screen, spot = Fit.w * Fit.unit, tip.Position.X.Offset
		local edge = if spot > screen - px(80) then 1 elseif spot < px(80) then 0 else 0.5
		bubble.AnchorPoint = Vector2.new(if way.X < 0 then 1 else edge, 0.5)
		bubble.Position = if way.X < 0 then off(72) else UDim2.fromOffset(if edge == 1 then math.min(screen - px(6) - spot, wide / 2) elseif edge == 0 then px(8) - spot else 0, way.Y * px(75))
		Motion.pop(bubble, 0.5)
	end
	local wait = 0
	Motion.each(box, function(dt)
		if target.Parent then
			follow()
		end
		wait -= dt
		if wait <= 0 then
			wait = 0.85
			Burst.ring(box, place, C.goldPale, wide / Fit.unit, wide / Fit.unit * 1.7, 0.7)
		end
	end)
	return box
end
local function pointAt(gui: Instance, spot: string, target: GuiObject, step: Step): Frame
	if spot == "home" then
		return point(gui, target, Vector2.new(0, 1), nil) -- from below, the line stands above it
	elseif not Link.thumbs() then
		-- a row of buttons: the key stands in the line at the top, the drops fall from above
		return point(gui, target, Vector2.new(0, -1), nil)
	elseif spot == "dodge" then
		return point(gui, target, Vector2.new(-0.62, -0.78), nil) -- through the gap between its neighbours
	elseif spot == "ultimate" then
		return point(gui, target, Vector2.new(-1, 0), order(step)) -- the bag sits above it
	end
	return point(gui, target, Vector2.new(0, -1), order(step))
end

-- the same drops for a lesson, see Screens/Lesson. press = what to do with the button on a phone
function Guide.point(gui: Instance, spot: string, press: string)
	local target = targetOf(spot)
	if target then
		pointAt(gui, spot, target, { text = "", icon = "", spot = spot, press = press })
	end
end

-- how to walk: a ghost of the thumbstick on phones, the four keys on a keyboard
local function steps(gui: Instance): Frame
	local thumbs = Link.thumbs()
	local box = Make.box(gui, at(0, 150, 0, 120), if thumbs then at(0, 96, 1, -92) else at(0, 130, 1, -110), { AnchorPoint = MIDDLE, Name = "Walk" })
	if thumbs then
		local ring = Make.box(box, at(0, 104, 0, 104), UDim2.fromScale(0.5, 0.5), { AnchorPoint = MIDDLE, BackgroundColor3 = C.ink, BackgroundTransparency = 0.55 })
		Make.round(ring)
		Make.new("UIStroke", ring, { Color = C.pageWhite, Thickness = px(3) })
		local nub = Make.box(ring, at(0, 50, 0, 50), UDim2.fromScale(0.5, 0.62), { AnchorPoint = MIDDLE, BackgroundColor3 = C.goldPale })
		Make.round(nub)
		Make.new("UIStroke", nub, { Color = C.ink, Thickness = px(3) })
		Motion.sway(nub, 0.7, { Position = UDim2.fromScale(0.5, 0.2) })
		return box
	end
	for i, key in { "W", "A", "S", "D" } do
		local cell = Make.box(box, at(0, 42, 0, 42), at(0, if i == 1 then 54 else 8 + (i - 2) * 46, 0, if i == 1 then 8 else 54), { BackgroundColor3 = C.pageWhite, Name = key })
		Make.corner(cell, 6)
		Make.stroke(cell, C.ink, 2.6)
		Make.text(cell, "number", 23, key, C.ink, { TextXAlignment = MID })
		if i == 1 then
			Motion.sway(cell, 0.45, { BackgroundColor3 = C.gold })
		end
	end
	return box
end

-- ───────────── the line at the top ─────────────
-- the colour of the button it is about, so the eye finds it
local function colorOf(step: Step): Color3
	local target = if step.spot then targetOf(step.spot) else nil
	local face = if target then target:FindFirstChild("Face", true) else nil
	local paint = if face then face:FindFirstChild("Face") else nil
	return if paint and paint:IsA("GuiObject") then paint.BackgroundColor3 else Content.element.paper.deep
end

local function banner(gui: Instance, step: Step, info: any, top: number, room: number, fresh: boolean, skip: () -> ()): Frame
	local last = step == STEPS.done
	local key = keyOf(step)
	local w = math.min(if last then 260 elseif key ~= "" then 500 else 390, room)
	local color = if last then C.easy else colorOf(step)
	local box = Make.box(gui, at(0, w, 0, 60), at(0.5, 0, 0, top), { AnchorPoint = Vector2.new(0.5, 0), Name = "Line" })
	local blade = Plate.blade(box, w - 40, 46, at(0.5, 0, 0, 25), C.ink, { Name = "Paper" }, if last then C.gold else C.pageWhite)
	Plate.gem(blade, UDim2.fromScale(0, 0.5), 52, C.ink, { ZIndex = 3 })
	Plate.gem(blade, UDim2.fromScale(0, 0.5), 44, color, { ZIndex = 4 })
	local sign = Icon.draw(blade, step.icon, 23, if color == C.gold or color == Content.element.air.main then C.ink else C.white, color)
	sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, UDim2.fromScale(0, 0.5), 5
	local words = Make.text(blade, "number", 24, info.text or step.text, C.ink, { Size = at(1, if last then -40 else -104, 1, 0), Position = at(0, 36, 0, -1), ZIndex = 3 })
	if key ~= "" then
		local cap = Make.box(blade, at(0, 20, 0, 32), at(1, -72, 0.5, 0), { AnchorPoint = Vector2.new(1, 0.5), BackgroundColor3 = color, AutomaticSize = Enum.AutomaticSize.X, ZIndex = 4, Name = "Key" })
		Make.corner(cap, 6)
		Make.stroke(cap, C.ink, 2.4)
		Make.pad(cap, 12, 0, 12, 0)
		Make.word(cap, "number", 21, order(step), sign.BackgroundColor3, { Size = UDim2.new(0, 0, 1, 0), TextColor3 = if color == C.gold or color == Content.element.air.main then C.ink else C.white })
		Motion.sway(Make.new("UIScale", cap), 0.5, { Scale = 1.09 })
	end
	if not last then
		-- the plate is small, what you can hit is not
		local b = Button.bare(blade, at(0, 78, 0, 58), at(1, -64, 0.5, -29), skip, nil, "ui.close")
		b.ZIndex, b.Name = 5, "Skip"
		Plate.ink(b, at(1, -14, 0, 34), at(0, 7, 0.5, -17), { inset = 3, gems = false, alpha = 1, lineAlpha = 0.6 })
		Make.text(b, "number", 19, "Skip", C.textOnInk, { TextXAlignment = MID, ZIndex = 3 })
	end
	-- one diamond for every step
	local of = info.of or 0
	if of > 1 and not last then
		local row = Make.box(box, at(1, 0, 0, 14), at(0, 0, 0, 50), { Name = "Steps", ZIndex = 3 })
		for i = 1, of do
			local x = at(0.5, (i - (of + 1) / 2) * 19, 0.5, 0)
			local color = if i < (info.count or 1) then C.gold elseif i == info.count then C.white else C.textQuiet
			Plate.gem(row, x, 17, C.ink)
			local gem = Plate.gem(row, x, 11, color, { ZIndex = 2 })
			if i == info.count then
				Motion.sway(Make.new("UIScale", gem), 0.5, { Scale = 1.4 })
			end
		end
	end
	if fresh then
		Motion.pop(box, 0.6, "big")
		words.MaxVisibleGraphemes = 0
		Motion.over(words, 0.35, { MaxVisibleGraphemes = 40 }, Enum.EasingStyle.Linear, nil, 0.12)
	end
	return box
end

function Guide.build(clean: any, api: any): ScreenGui
	local gui = clean:add(Fit.layer("Guide", Theme.Layer.menu + 3))
	local Run = Link.Run
	local shown: { Instance } = {}
	local turn = 0

	local function draw(fresh: boolean)
		turn += 1
		local mine = turn
		for _, item in shown do
			item:Destroy()
		end
		table.clear(shown)
		local step = if Guide.quiet() then nil else now
		if not step then
			low = 0
			Guide.changed:fire()
			return
		end
		local kind: Step = STEPS[step.id] or { text = step.info.text or "", icon = "map" }
		local fighting, wall = Run ~= nil and Run.area ~= nil, Run ~= nil and Run.phase == "gate"
		local room, above = Fit.w - 20, 0
		-- in a wave it hangs under the marks, at a wall it takes their place and in the town the place of the goal.
		-- Where the top row is too narrow for it, it sits below
		if fighting and not wall then
			above = 74
		elseif if wall then Fit.room(OURS) < LEAST else Fit.w < 900 then
			above = Fit.top + 5
		else
			above = math.max(4, (Fit.top - 50) / 2)
			room = Fit.room(if wall then OURS else 0)
		end
		low = above + HIGH
		Guide.changed:fire()
		table.insert(shown, banner(gui, kind, step.info, above, room, fresh, function()
			Guide.show()
			Link.call(Link.Actions, "skipGuide")
		end))
		if fresh then
			Link.sound(if step.id == "done" then "ui.good" else "ui.step")
		end
		if step.id == "done" then
			Burst.sparks(gui, at(0.5, 0, 0, above + 24), C.gold, { count = 22, reach = 190, size = 14, seconds = 0.8 })
			task.delay(DONE, function()
				if turn == mine then
					now = nil
					draw(false)
				end
			end)
			return
		end
		if kind.walk and not fighting and not api.isOpen() then -- in a run the player has long been walking
			table.insert(shown, steps(gui))
		end
		local spot = kind.spot
		if spot and not api.isOpen() then
			-- the button may still be on its way in, or give its place to another one: the drops wait until it
			-- stands still, and follow it
			task.spawn(function()
				local before, marked: Vector2?, drops: Frame? = nil :: Vector2?, nil, nil
				while turn == mine do
					task.wait(0.3)
					local target = if turn == mine then targetOf(spot) else nil
					local place = if target then target.AbsolutePosition else nil
					local still = place and before and (place - before).Magnitude < 4
					if target and still and not (marked and drops and ((place :: Vector2) - marked).Magnitude < 14) then
						if drops then
							drops:Destroy()
						end
						drops, marked = pointAt(gui, spot, target, kind), place
						table.insert(shown, drops :: Frame)
					end
					before = place
				end
			end)
		end
	end
	redraw = draw
	clean:add(function()
		turn += 1 -- whatever still waits, stops
	end)
	if Run then
		for _, event in { "enter", "leave", "gate", "round" } do
			clean:add(Run.on(event, function()
				if now then
					draw(false)
				end
			end))
		end
	end
	draw(false)
	return gui
end

-- the book was opened or closed: the pointer hides behind it or comes back
function Guide.again()
	if now and redraw then
		redraw(false)
	end
end

return Guide
