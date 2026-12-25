--!strict
-- Things you can press. Every one answers at once: it sinks into its own edge, clicks and springs back.
-- One gold button per screen, the others have a colour of their own, and plain ink is for what cannot be pressed now.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Fit = require(script.Parent.Fit)
local Icon = require(script.Parent.Icon)
local Link = require(script.Parent.Link)
local Make = require(script.Parent.Make)
local Motion = require(script.Parent.Motion)
local Plate = require(script.Parent.Plate)

local C = Theme.Color
local at = Fit.at
local EDGE, LIP = 2.4, 4

local Button = {}

type Options = { [string]: any }
-- main = the face, deep = the lip under it, sign = what is written on it
export type Paint = { main: Color3, deep: Color3, sign: Color3 }

local function isPress(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
end

-- an unseen button of this size, position = its top left corner. moves = what sinks when pressed (itself when left out)
function Button.bare(parent: Instance?, size: UDim2, position: UDim2?, fn: () -> (), moves: GuiObject?, sound: string?): TextButton
	-- held by its middle, so it sinks into the page and not into a corner
	local half = UDim2.new(size.X.Scale / 2, size.X.Offset / 2, size.Y.Scale / 2, size.Y.Offset / 2)
	local b = Make.new("TextButton", parent, { Size = size, Position = (position or UDim2.new()) + half, AnchorPoint = Vector2.new(0.5, 0.5), Text = "", AutoButtonColor = false, Name = "Button" })
	local target = moves or b
	b.InputBegan:Connect(function(input)
		if isPress(input) then
			Motion.press(target, true)
		end
	end)
	b.InputEnded:Connect(function(input)
		if isPress(input) then
			Motion.press(target, false)
		end
	end)
	local last = 0
	b.Activated:Connect(function()
		if b:GetAttribute("Off") or os.clock() - last < 0.12 then
			return
		end
		last = os.clock()
		if sound ~= "" then
			Link.sound(sound or "ui.tap")
		end
		fn()
	end)
	return b
end

-- a paint made from one strong colour
function Button.paint(color: Color3): Paint
	return { main = color, deep = color:Lerp(C.ink, 0.45), sign = Make.over(color) }
end

-- the body of every coloured button: a strong colour on top, a darker lip it sinks into and an ink edge around it.
-- Goes into holder and moves when b is pressed. Returns the face and the lip
function Button.body(b: TextButton, holder: Instance, paint: Paint): (Frame, Frame)
	local edge = Make.box(holder, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink, Name = "Edge" })
	Make.corner(edge, 7)
	local lip = Make.box(edge, at(1, -2 * EDGE, 1, -2 * EDGE), at(0, EDGE, 0, EDGE), { BackgroundColor3 = paint.deep, Name = "Lip" })
	Make.corner(lip, 5)
	local face = Make.box(edge, at(1, -2 * EDGE, 1, -2 * EDGE - LIP), at(0, EDGE, 0, EDGE), { BackgroundColor3 = paint.main, Name = "Paint" })
	Make.corner(face, 5)
	Make.round(Make.box(face, at(1, -10, 0, 2), at(0, 5, 0, 2.4), { BackgroundColor3 = C.white, BackgroundTransparency = 0.45, Name = "Shine" }))
	b.InputBegan:Connect(function(input)
		if isPress(input) and not b:GetAttribute("Off") then
			Motion.to(face, "tap", { Position = at(0, EDGE, 0, EDGE + LIP - 1) })
		end
	end)
	b.InputEnded:Connect(function(input)
		if isPress(input) then
			Motion.to(face, "quick", { Position = at(0, EDGE, 0, EDGE) })
		end
	end)
	return face, lip
end

-- turns a button off without hiding it: its colour fades into the paper
function Button.enable(b: Instance, on: boolean)
	b:SetAttribute("Off", not on)
	local color = b:GetAttribute("Color")
	for _, part in b:GetDescendants() do
		if part.Name == "Paint" and part:IsA("Frame") and typeof(color) == "Color3" then
			part.BackgroundColor3 = if on then color else color:Lerp(C.oldPage, 0.8)
		elseif (part.Name == "Shine" or part.Name == "Sweep" or part.Name == "Foil") and part:IsA("Frame") then
			part.Visible = on
		elseif part.Name == "Words" and part:IsA("TextLabel") then
			part.TextTransparency = if on then 0 else 0.4
		end
	end
end

-- icon and words side by side in the middle of a button
local function label(b: Instance, words: string, size: number, color: Color3, behind: Color3, icon: string?): TextLabel
	local row = Make.box(b, UDim2.fromScale(1, 1), nil, { Name = "Row" })
	Make.list(row, true, size * 0.36, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	if icon then
		Icon.draw(row, icon, size * 0.95, color, behind)
	end
	return Make.word(row, "number", size, words, color, { Name = "Words" })
end

-- a button in a strong colour of its own. options: icon, text (size), sound
function Button.color(parent: Instance?, words: string, size: UDim2, position: UDim2, color: Color3, fn: () -> (), options: Options?): TextButton
	local o: { [string]: any } = options or {}
	local b = Button.bare(parent, size, position, fn, nil, o.sound)
	b.Name = "Color"
	b:SetAttribute("Color", color)
	local paint = Button.paint(color)
	label((Button.body(b, b, paint)), words, o.text or 19, paint.sign, color, o.icon)
	return b
end

-- the main button of a screen. options: icon, text (size), sound
function Button.gold(parent: Instance?, words: string, size: UDim2, position: UDim2, fn: () -> (), options: Options?): TextButton
	local o: { [string]: any } = options or {}
	local b = Button.bare(parent, size, position, fn, nil, o.sound)
	b.Name = "Gold"
	b:SetAttribute("Color", C.gold)
	local face = Button.body(b, b, { main = C.gold, deep = C.goldDeep, sign = C.ink })
	-- light from above, drawn as two flat tones like cut foil
	Make.corner(Make.box(face, UDim2.fromScale(1, 0.46), nil, { BackgroundColor3 = C.goldPale, BackgroundTransparency = 0.45, Name = "Foil" }), 5)
	-- now and then a light runs over it
	if Motion.idle() then
		local sweep = Make.box(face, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.white, Name = "Sweep" })
		Make.corner(sweep, 5)
		local band = Make.fade(sweep, 18, { 0, 0, 0.36, 0, 0.5, 0.75, 0.58, 0, 1, 0 }, { Offset = Vector2.new(-1, 0) })
		Motion.spin(band, 5, { Offset = Vector2.new(6, 0) })
	end
	for side = 0, 1 do
		Plate.gem(face, UDim2.fromScale(side, 0.5), 9, C.ink)
	end
	label(face, words, o.text or 19, C.ink, C.gold, o.icon)
	return b
end

-- two lines on a button that was made without words: what it does, and under it what that costs or brings.
-- Returns both, so they can change later. options: icon (beside the first line), subIcon (beside the second)
function Button.lines(b: TextButton, words: string, sub: string, size: number, options: Options?): (TextLabel, TextLabel)
	local o: { [string]: any } = options or {}
	local face = b:FindFirstChild("Paint", true) :: Frame
	local behind = face.BackgroundColor3
	local color = Make.over(behind)
	local function line(y: number, high: number, icon: string?, text: string, kind: string): TextLabel
		local row = Make.box(face, at(1, 0, 0, high), at(0, 0, 0.5, y), { Name = "Row", ZIndex = 2 })
		Make.list(row, true, high * 0.3, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
		if icon then
			Icon.draw(row, icon, high * 0.86, color, behind)
		end
		return Make.word(row, kind, high, text, color, { Name = "Words" })
	end
	local foil = face:FindFirstChild("Foil") :: Frame?
	if foil then
		foil.Size = UDim2.fromScale(1, 0.53) -- on gold the first line stands on the light half and the second one on the dark half
	end
	-- the second line is smaller, so both stand a little lower to be in the middle together
	return line(size * -0.88, size, o.icon, words, "number"), line(size * 0.12 + 1, size * 0.72, o.subIcon, sub, "label")
end

-- a gold button that has to be held. It fills with light and empties again when you let go too early.
-- options: step(share) hears how far it is, and 0 when it was let go. hum = its sound while it is held, loose = let go
function Button.hold(parent: Instance?, words: string, size: UDim2, position: UDim2, seconds: number, fn: () -> (), options: Options?): TextButton
	local b = Button.gold(parent, words, size, position, function() end, options)
	b.Name = "Hold"
	local o: { [string]: any } = options or {}
	local step: ((number) -> ())?, hum: string = o.step, o.hum or "ui.hold"
	local light = Make.box(b:FindFirstChild("Paint", true), UDim2.fromScale(0, 1), nil, { BackgroundColor3 = C.white, BackgroundTransparency = 0.45, Name = "Light" })
	Make.corner(light, 5)
	local turn = 0
	b.InputBegan:Connect(function(input)
		if b:GetAttribute("Off") or not (isPress(input) or input.KeyCode == Enum.KeyCode.ButtonA or input.KeyCode == Enum.KeyCode.Return) then
			return
		end
		turn += 1
		local mine = turn
		Link.sound(hum)
		Motion.over(light, seconds, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Linear)
		if step then
			local show = step
			Motion.each(b, function(_, t)
				if turn ~= mine or t >= seconds then
					return false
				end
				show(t / seconds)
				return true
			end)
		end
		task.delay(seconds, function()
			if turn == mine and b.Parent then
				turn += 1
				fn()
			end
		end)
	end)
	b.InputEnded:Connect(function(input)
		if isPress(input) or input.UserInputType == Enum.UserInputType.Gamepad1 or input.UserInputType == Enum.UserInputType.Keyboard then
			turn += 1
			Link.hush(hum)
			if o.loose and light.Size.X.Scale > 0.05 and light.Size.X.Scale < 0.99 then
				Link.sound(o.loose)
			end
			Motion.to(light, "quick", { Size = UDim2.fromScale(0, 1) })
			if step then
				step(0)
			end
		end
	end)
	return b
end

-- a dark plate with words: what you already have, or cannot do yet. options: icon, text (size), color, gems, line, alpha
function Button.ink(parent: Instance?, words: string, size: UDim2, position: UDim2, fn: () -> (), options: Options?): TextButton
	local o: { [string]: any } = options or {}
	local b = Button.bare(parent, size, position, fn, nil, o.sound)
	b.Name = "Ink"
	Plate.ink(b, UDim2.fromScale(1, 1), nil, { inset = 3, gem = 6, gems = o.gems ~= false, alpha = o.alpha or 1, line = o.line, lineAlpha = o.lineAlpha or 0.7 })
	label(b, words, o.text or 16, o.color or C.textOnInk, C.ink, o.icon)
	return b
end

return Button
