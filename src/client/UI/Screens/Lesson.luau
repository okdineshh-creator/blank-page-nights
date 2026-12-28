--!strict
-- The three lessons of the very first fight: attack, dodge, ultimate. The world runs in slow motion and steps
-- back behind a shade, one word in the middle says what to do, and gold drops fall towards the button. The ring around it
-- runs down: when it is empty, the game does it for you. The fight says when: Run.lesson and the event "lesson".
-- After the last blow stands "You won".
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Fit = require(Parts.Fit)
local Keys = require(Parts.Keys)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Plate = require(Parts.Plate)
local Ring = require(Parts.Ring)
local Guide = require(script.Parent.Guide)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)
local CENTER = Enum.TextXAlignment.Center
local SHADE = 0.42 -- how dark the world gets
local REST = 0.5 -- how dark the other buttons get
local BLOW = 0.35 -- seconds the last blow is seen alone before the word comes
local SLOTS = { "basic", "skill1", "skill2", "special", "ultimate", "dodge" }
-- why = a line of its own on phones, with = what follows behind the key: "Press Space to dash out of red"
local STEPS: { [string]: { word: string, why: string, with: string } } = {
	attack = { word = "Attack", why = "Your book aims for you", with = "and hold to keep attacking" },
	dash = { word = "Dodge", why = "Dash out of the red zone", with = "to get out of the red mark" },
	ultimate = { word = "Ultimate", why = "Hit the whole group", with = "to hit the whole group" },
}

local Lesson = {}

type Now = { step: string, slot: string, seconds: number }

local function bars(): number -- how high the black bars are
	return Fit.pick(30, 40, 46)
end

-- black bars above and below, like in a film, and a shade between them. Everything to press lies above it
local function curtain(gui: Instance): Frame
	local box = Make.box(gui, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink, BackgroundTransparency = 1, Name = "Shade" })
	Motion.over(box, 0.22, { BackgroundTransparency = 1 - SHADE })
	for i = 0, 1 do
		local bar = Make.box(box, at(1, 0, 0, bars()), UDim2.fromScale(0, i), { AnchorPoint = Vector2.new(0, 1 - i), BackgroundColor3 = C.ink, Name = "Bar" })
		Make.box(bar, at(1, 0, 0, 2), at(0, 0, 1 - i, if i == 0 then -2 else 0), { BackgroundColor3 = C.gold, BackgroundTransparency = 0.35 })
		Motion.over(bar, 0.34, { AnchorPoint = Vector2.new(0, i) }, Enum.EasingStyle.Quint)
	end
	return box
end

-- what to press, in the words of the device: two lines on phones, one line with a large key everywhere else
local function order(parent: Instance, slot: string, step: { why: string, with: string }, y: number, size: number)
	local key, large = Keys.name(slot), size * 1.25
	if key == "" then
		Page.loud(parent, "label", size, step.why, C.parchment, { Size = at(1, 0, 0, size * 1.2), Position = at(0, 0, 0, y), TextXAlignment = CENTER, ZIndex = 2 })
		Page.loud(parent, "number", large, if slot == "basic" then "Hold the gold ring" else "Tap the gold ring", C.goldPale, { Size = at(1, 0, 0, large * 1.2), Position = at(0, 0, 0, y + size * 1.6), TextXAlignment = CENTER, ZIndex = 2 })
		return
	end
	local row = Make.box(parent, at(1, 0, 0, large * 1.5), at(0, 0, 0, y), { Name = "Order", ZIndex = 2 })
	Make.list(row, true, large * 0.34, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	if key ~= "Click" then
		Make.outline(Make.word(row, "number", large, "Press", C.goldPale, { LayoutOrder = 1 }), C.ink, 2.4)
	end
	local cap = Keys.sign(row, slot, large * 1.4, nil, { LayoutOrder = 2 })
	if cap then
		Motion.sway(Make.new("UIScale", cap, { Name = "Pop" }), 0.32, { Scale = 1.14 })
	end
	Make.outline(Make.word(row, "label", size, step.with, C.parchment, { LayoutOrder = 3 }), C.ink, 2.2)
end

-- the other buttons step back, so that only one of them is bright
local function quiet(box: Instance, gui: Instance, slot: string)
	for _, other in SLOTS do
		local b = Link.spots[other]
		if other ~= slot and b and b.Parent and b.Visible then
			local size = b.AbsoluteSize.X * (if other == "ultimate" then 1.3 else 1.08)
			local disc = Make.box(box, UDim2.fromOffset(size, size), Burst.placeOf(gui, b), { AnchorPoint = MIDDLE, BackgroundColor3 = C.ink, BackgroundTransparency = 1, Name = "Quiet" })
			Make.round(disc)
			Motion.over(disc, 0.2, { BackgroundTransparency = 1 - REST })
			Motion.each(disc, function() -- with keys the row makes room for a new button
				disc.Position = Burst.placeOf(gui, b)
			end)
		end
	end
end

-- the button with its ring, that runs down while the world waits
local function aim(box: Frame, gui: Instance, now: Now, target: GuiObject)
	local size = target.AbsoluteSize.X * (if now.slot == "ultimate" then 1.36 else 1.16) + px(8)
	local holder = Make.box(box, UDim2.fromOffset(size, size), Burst.placeOf(gui, target), { AnchorPoint = MIDDLE, ZIndex = 4, Name = "Aim" })
	local dark, ring = Ring.new(holder, size + px(4), 10, C.ink), Ring.new(holder, size, 6, C.gold)
	dark:set(1)
	ring.frame.ZIndex = 2
	Keys.sign(holder, now.slot, 24, UDim2.fromScale(0.5, 0.5 + target.AbsoluteSize.Y / size / 2), { AnchorPoint = MIDDLE, ZIndex = 3 }) -- the key stays in front of the ring
	Motion.pop(holder, 1.8, "normal")
	Motion.each(holder, function(_, t)
		holder.Position = Burst.placeOf(gui, target)
		local left = 1 - t / math.max(0.1, now.seconds)
		ring:set(left)
		ring:paint(if left < 0.3 then C.danger else C.gold)
		return left > 0
	end)
	Guide.point(box, now.slot, if now.slot == "basic" then "Hold" else "Tap")
end

-- one large word with a diamond on both sides that fly apart
local function title(parent: Instance, size: number, word: string, color: Color3): Frame
	local head = Make.box(parent, at(1, 0, 0, size), at(0.5, 0, 0, size / 2), { AnchorPoint = MIDDLE, ZIndex = 2, Name = "Head" })
	Make.outline(Make.text(head, "title", size, word, color, { TextXAlignment = CENTER, Name = "Word" }), C.ink, 4)
	local wide = size * 0.14 * #word + size * 0.5
	for _, side in { -1, 1 } do
		local gem = Plate.gem(head, at(0.5, side * (wide + 150), 0.56, 0), size * 0.3, C.gold)
		Make.stroke(gem, C.ink, 2.4)
		Motion.over(gem, 0.4, { Position = at(0.5, side * wide, 0.56, 0) }, Enum.EasingStyle.Quint)
	end
	return head
end

local function draw(gui: ScreenGui, now: Now): Frame
	local step = STEPS[now.step] or { word = now.step, why = "", with = "" }
	local box = Make.box(gui, UDim2.fromScale(1, 1), nil, { Name = "Lesson" })
	local target = Link.spots[now.slot]
	quiet(box, gui, now.slot)
	local sequence = { "attack", "dash", "ultimate" }
	local index = table.find(sequence, now.step) or 1
	local h = bars()
	for i, name in sequence do
		local color = if i < index then C.gold elseif i == index then C.white else C.textQuiet
		local x = (i - 2) * h * 3.5
		Plate.gem(box, at(0.5, x - h * 1.4, 0, h / 2), h * 0.22, color)
		Page.loud(box, "label", h * 0.5, STEPS[name].word, color, {
			Size = at(0, h * 2.7, 0, h), Position = at(0.5, x - h * 1.1, 0, 0), TextXAlignment = CENTER, Name = "LessonStep",
		})
	end
	if target and target.Parent then
		aim(box, gui, now, target)
	end
	-- the words stand high, right below the black bar: the enemy they speak of is in the middle of the screen
	local size, small = math.min(Fit.pick(66, 84, 104), Fit.h * 0.16), Fit.pick(21, 24, 30)
	local words = Make.box(box, at(1, 0, 0, size + small * 4), at(0, 0, 0, bars() + Fit.h * 0.02), { ZIndex = 3, Name = "Words" })
	Make.glow(words, at(0, size * 7, 0, size * 2.6), at(0.5, 0, 0, size * 0.8), C.ink, 0.6, { ZIndex = 0, Name = "Dark" })
	Motion.pop(title(words, size, step.word, C.white), 1.9, "quick")
	order(words, now.slot, step, size + 2, small)
	return box
end

-- done: the word turns gold and leaves, and the button sparkles
local function good(gui: ScreenGui, box: Frame, slot: string)
	local target = Link.spots[slot]
	if target and target.Parent then
		local place, size = Burst.placeOf(gui, target), target.AbsoluteSize.X / Fit.unit
		Burst.ring(gui, place, C.goldPale, size, size * 3, 0.5, 5)
		Burst.sparks(gui, place, C.gold, { count = 18, reach = size * 1.5, size = 13, seconds = 0.6 })
	end
	local words = box:FindFirstChild("Words") :: Frame?
	if words then
		words.Parent = gui
		local label = words:FindFirstChild("Word", true)
		if label and label:IsA("TextLabel") then
			label.TextColor3 = C.gold
		end
		Motion.vanish(words, 0.34)
	end
	box:Destroy()
	Link.sound("ui.good")
end

-- the first fight is won: the light of the grimoire breaks out behind the word, over the last blow
local function win(gui: ScreenGui): Frame
	local view = Link.State and Link.State.view
	local book = view and Content.book[view.book]
	local magic = Content.element[if book then book.element else "fire"]
	local size, small, middle = Fit.pick(92, 122, 156), Fit.pick(22, 27, 34), UDim2.fromScale(0.5, 0.42)
	local box = Make.box(gui, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), { AnchorPoint = MIDDLE, Name = "Win" })
	Make.box(box, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = magic.deep:Lerp(C.ink, 0.6), BackgroundTransparency = 0.38, ZIndex = 0, Name = "Shade" })
	Motion.turn(Plate.rays(box, UDim2.fromScale(1.8, 2.6), UDim2.fromScale(-0.4, -0.88), magic.main, 0.42, 9), 40)
	Make.glow(box, at(0, size * 8, 0, size * 3.4), middle, C.ink, 0.75, { Name = "Dark" })
	local words = Make.box(box, at(1, 0, 0, size + small * 1.6), middle, { AnchorPoint = MIDDLE, ZIndex = 3, Name = "Words" })
	Motion.pop(title(words, size, "You won", C.goldPale), 2.6, "quick")
	Page.loud(words, "label", small, "Next, choose your clan", C.white, { Size = at(1, 0, 0, small * 1.2), Position = at(0, 0, 0, size + small * 0.3), TextXAlignment = CENTER, ZIndex = 2 })
	Burst.ring(box, middle, C.white, size, size * 6, 0.6, 2)
	Burst.ring(box, middle, magic.light, size, size * 4, 0.8, 2)
	Burst.sparks(box, middle, C.goldPale, { count = 34, reach = size * 4, size = 17, seconds = 1, z = 2 })
	Link.sound("win.boss")
	return box
end

function Lesson.build(clean: any, _: any): ScreenGui
	local gui = clean:add(Fit.layer("Lesson", Theme.Layer.bossBar + 2))
	local under = clean:add(Fit.layer("LessonShade", Theme.Layer.hud - 1, true))
	local over = clean:add(Fit.layer("LessonWon", Theme.Layer.cutscene + 1, true)) -- the ultimate may still be on the screen
	local Run = Link.Run
	local shown: Frame?, shade: Frame? = nil :: Frame?, nil :: Frame?
	local slot = ""

	local function stop(loud: boolean)
		local box, dark = shown, shade
		shown, shade = nil, nil
		if box then
			Guide.rest("lesson", false)
			if loud then
				good(gui, box, slot)
			else
				box:Destroy()
			end
		end
		if dark then
			for _, bar in dark:GetChildren() do
				Motion.over(bar, 0.25, { BackgroundTransparency = 1 })
			end
			Motion.over(dark, 0.3, { BackgroundTransparency = 1 }).Completed:Once(function()
				dark:Destroy()
			end)
		end
	end
	local function start(now: any)
		stop(false)
		slot = now.slot
		Guide.rest("lesson", true)
		shade = curtain(under)
		shown = draw(gui, now)
		Link.sound("ui.step")
	end
	if not Run then
		return gui
	end
	clean:add(Run.on("lesson", function(e)
		if e and e.step then
			start(e)
		else
			stop(true)
		end
	end))
	clean:add(Run.on("opened", function()
		stop(false)
		task.delay(BLOW, function()
			if Run.area and over.Parent then
				win(over)
			end
		end)
	end))
	for _, event in { "leave", "over" } do
		clean:add(Run.on(event, function()
			stop(false)
			for _, box in over:GetChildren() do
				if box:IsA("GuiObject") then
					Motion.vanish(box, 0.2)
				end
			end
		end))
	end
	-- the window has another size, and the lesson goes on
	Guide.rest("lesson", false)
	if Run.lesson then
		task.defer(start, Run.lesson)
	end
	return gui
end

return Lesson
