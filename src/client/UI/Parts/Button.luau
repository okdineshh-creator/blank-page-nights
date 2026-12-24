--!strict
-- Things you can press. Every one answers at once: it sinks, clicks and springs back.
-- One gold button per screen, everything else is ink.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Fit = require(script.Parent.Fit)
local Icon = require(script.Parent.Icon)
local Link = require(script.Parent.Link)
local Make = require(script.Parent.Make)
local Motion = require(script.Parent.Motion)
local Plate = require(script.Parent.Plate)

local C = Theme.Color
local px = Fit.px

local Button = {}

type Options = { [string]: any }

local function isPress(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
end

-- an unseen button of this size. moves = what sinks when pressed (itself when left out)
function Button.bare(parent: Instance?, size: UDim2, position: UDim2?, fn: () -> (), moves: GuiObject?, sound: string?): TextButton
	local b = Make.new("TextButton", parent, { Size = size, Position = position or UDim2.new(), Text = "", AutoButtonColor = false, Name = "Button" })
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
		Link.sound(sound or "ui.tap")
		fn()
	end)
	return b
end

-- turns a button off without hiding it
function Button.enable(b: Instance, on: boolean)
	b:SetAttribute("Off", not on)
	local paint = b:FindFirstChild("Paint")
	if paint and paint:IsA("GuiObject") then
		paint.BackgroundColor3 = if on then C.gold else C.oldPage
		local shine = paint:FindFirstChild("Shine")
		if shine and shine:IsA("GuiObject") then
			shine.Visible = on
		end
	end
	local words = b:FindFirstChild("Words", true)
	if words and words:IsA("TextLabel") then
		words.TextTransparency = if on then 0 else 0.45
	end
end

-- icon and words side by side in the middle of a button
local function face(b: Instance, words: string, size: number, color: Color3, behind: Color3, icon: string?): TextLabel
	local row = Make.box(b, UDim2.fromScale(1, 1), nil, { Name = "Row" })
	Make.list(row, true, size * 0.36, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	if icon then
		Icon.draw(row, icon, size * 0.95, color, behind)
	end
	return Make.word(row, "number", size, words, color, { Name = "Words" })
end

-- the main button of a screen. options: icon, text (size), shine
function Button.gold(parent: Instance?, words: string, size: UDim2, position: UDim2, fn: () -> (), options: Options?): TextButton
	local o: { [string]: any } = options or {}
	local b = Button.bare(parent, size, position, fn, nil, o.sound)
	b.Name = "Gold"
	local paint = Make.box(b, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.gold, Name = "Paint" })
	Make.corner(paint, 4)
	Make.stroke(paint, C.ink, 2)
	-- light from above, drawn as two flat tones like cut foil
	local top = Make.box(paint, UDim2.new(1, 0, 0.46, 0), nil, { BackgroundColor3 = C.goldPale, BackgroundTransparency = 0.45, Name = "Shine" })
	Make.corner(top, 4)
	local gap = px(3)
	local line = Make.box(paint, UDim2.new(1, -2 * gap, 1, -2 * gap), UDim2.fromOffset(gap, gap))
	Make.stroke(line, C.goldDeep, 1, 0.8)
	Plate.gem(paint, UDim2.new(0, gap, 0.5, 0), 8, C.ink)
	Plate.gem(paint, UDim2.new(1, -gap, 0.5, 0), 8, C.ink)
	face(b, words, o.text or 19, C.ink, C.gold, o.icon)
	return b
end

-- a gold button that has to be held. It fills with light and empties again when you let go too early
function Button.hold(parent: Instance?, words: string, size: UDim2, position: UDim2, seconds: number, fn: () -> (), options: Options?): TextButton
	local b = Button.gold(parent, words, size, position, function() end, options)
	b.Name = "Hold"
	local light = Make.box(b:FindFirstChild("Paint") :: Frame, UDim2.fromScale(0, 1), nil, { BackgroundColor3 = C.white, BackgroundTransparency = 0.45, Name = "Light" })
	Make.corner(light, 4)
	local turn = 0
	b.InputBegan:Connect(function(input)
		if b:GetAttribute("Off") or not (isPress(input) or input.KeyCode == Enum.KeyCode.ButtonA or input.KeyCode == Enum.KeyCode.Return) then
			return
		end
		turn += 1
		local mine = turn
		Link.sound("ui.hold")
		Motion.over(light, seconds, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Linear)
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
			Motion.to(light, "quick", { Size = UDim2.fromScale(0, 1) })
		end
	end)
	return b
end

-- options: icon, text (size), color, gems, line, alpha
function Button.ink(parent: Instance?, words: string, size: UDim2, position: UDim2, fn: () -> (), options: Options?): TextButton
	local o: { [string]: any } = options or {}
	local b = Button.bare(parent, size, position, fn, nil, o.sound)
	b.Name = "Ink"
	Plate.ink(b, UDim2.fromScale(1, 1), nil, { inset = 3, gem = 6, gems = o.gems ~= false, alpha = o.alpha or 1, line = o.line, lineAlpha = o.lineAlpha or 0.7 })
	face(b, words, o.text or 16, o.color or C.textOnInk, C.ink, o.icon)
	return b
end

-- a square with a sign. options: on (gold), size of the sign, label for screen readers
function Button.icon(parent: Instance?, icon: string, units: number, position: UDim2, fn: () -> (), options: Options?): TextButton
	local o: { [string]: any } = options or {}
	local b = Button.bare(parent, UDim2.fromOffset(px(units), px(units)), position, fn, nil, o.sound)
	b.Name = o.name or icon
	Plate.ink(b, UDim2.fromScale(1, 1), nil, { inset = 3, gem = 6, alpha = o.alpha or 0.9, lineAlpha = 0.6, color = if o.on then C.gold else nil, line = if o.on then C.goldDeep else nil })
	local sign = Icon.draw(b, icon, units * (o.scale or 0.5), if o.on then C.ink else o.color or C.parchment, if o.on then C.gold else C.ink)
	sign.AnchorPoint = Vector2.new(0.5, 0.5)
	sign.Position = UDim2.fromScale(0.5, 0.5)
	return b
end

return Button
