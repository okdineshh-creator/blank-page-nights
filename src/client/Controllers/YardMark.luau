--!strict
-- The ring of Power Level Grinding: it closes around your target, and a strike at the moment it meets the stone counts.
-- This file draws the ring and hears the strike. Controllers/Yard says when, Rules/Yard how good it was.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared.Theme)
local Yard = require(Shared.Rules.Yard)

type Shown = {
	gui: BillboardGui, spot: Part, ring: Frame, line: UIStroke, goal: UIStroke, goalScale: UIScale,
	word: TextLabel, wordScale: UIScale, times: TextLabel, hint: TextLabel,
}

local YardMark = {}

local C, F = Theme.Color, Theme.Font
local CORE = 0.4 -- how big the fixed ring is, as a share of all
local CLOSE = 1.25 -- seconds in which the moving one closes
local WORDS = {
	perfect = { text = "Perfect", color = C.goldPale, pop = 1.5 }, good = { text = "Good", color = C.white, pop = 1.2 }, miss = { text = "Missed", color = C.textQuiet, pop = 0.9 },
}
local shown: Shown? = nil
local said = 0 -- os.clock of the last word

local function make(class: string, parent: Instance, props: { [string]: any }): any
	local item: any = Instance.new(class :: any)
	for name, value in props do
		item[name] = value
	end
	item.Parent = parent
	return item
end

local function circle(parent: Instance, share: number, thick: number, color: Color3): (Frame, UIStroke)
	local frame: Frame = make("Frame", parent, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(share, share), BackgroundTransparency = 1, BorderSizePixel = 0,
	})
	make("UICorner", frame, { CornerRadius = UDim.new(0.5, 0) })
	return frame, make("UIStroke", frame, { Color = color, Thickness = thick })
end

local function text(parent: Instance, font: Font, size: number, y: number, color: Color3): TextLabel
	local label: TextLabel = make("TextLabel", parent, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, y), Size = UDim2.new(1, 80, 0, size + 4), BackgroundTransparency = 1, FontFace = font, TextSize = size,
		TextColor3 = color, Text = "", ZIndex = 5,
	})
	make("UIStroke", label, { Color = C.ink, Thickness = 2.5 })
	return label
end

-- Words to the right of the ring, in its upper half. Below are the player's own head and name, and above it the sign of the station.
local function beside(parent: Instance, font: Font, size: number, y: number, color: Color3): TextLabel
	local label = text(parent, font, size, y, color)
	label.AnchorPoint, label.Position, label.Size = Vector2.new(0, 0.5), UDim2.fromScale(0.95, y), UDim2.fromOffset(220, size + 4)
	label.TextXAlignment = Enum.TextXAlignment.Left
	return label
end

-- press(): the player strikes. at = the middle of the target
function YardMark.show(at: Vector3, press: () -> ())
	if shown then
		return
	end
	local spot: Part = make("Part", Workspace, { Name = "GrindRing", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one, CFrame = CFrame.new(at) })
	local gui: BillboardGui = make("BillboardGui", Players.LocalPlayer:WaitForChild("PlayerGui"), {
		Name = "GrindRing", Adornee = spot, AlwaysOnTop = true, Active = true, LightInfluence = 0, MaxDistance = 90, ResetOnSpawn = false,
		Size = UDim2.new(7, 70, 7, 70), ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local fixed, goal = circle(gui, CORE, 3, C.gold)
	local ring, line = circle(gui, 1, 4, C.goldPale)
	local word = text(gui, F.title, 34, 0.16, C.goldPale)
	local times, hint = beside(gui, F.title, 34, 0.42, C.goldPale), beside(gui, F.label, 20, 0.2, C.white)
	shown = {
		gui = gui, spot = spot, ring = ring, line = line, goal = goal, goalScale = make("UIScale", fixed, { Scale = 1 }),
		word = word, wordScale = make("UIScale", word, { Scale = 1 }), times = times, hint = hint,
	}
	local button: TextButton = make("TextButton", gui, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 9, Name = "Strike" })
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			press()
		end
	end)
	-- a click anywhere, F, or the right trigger do the same
	ContextActionService:BindAction("GrindStrike", function(_, state)
		if state == Enum.UserInputState.Begin then
			press()
		end
		return Enum.ContextActionResult.Pass
	end, false, Enum.UserInputType.MouseButton1, Enum.KeyCode.F, Enum.KeyCode.ButtonR2)
end

function YardMark.hide()
	local one = shown
	if one then
		shown = nil
		ContextActionService:UnbindAction("GrindStrike")
		one.gui:Destroy()
		one.spot:Destroy()
	end
end

-- Every picture. left = seconds until the ring meets the stone, times = what the warmth multiplies by, hint = for beginners
function YardMark.move(left: number, times: number, hint: boolean)
	local one = shown
	if not one then
		return
	end
	local x = math.clamp(left / CLOSE, 0, 1)
	local size = CORE + (1 - CORE) * x
	one.ring.Size = UDim2.fromScale(size, size)
	one.line.Color = C.white:Lerp(C.gold, 1 - x)
	one.line.Thickness = 3 + 3 * (1 - x)
	one.line.Transparency = if left > CLOSE then 1 else x * 0.6
	one.times.Text = if times > 1 then string.format("x%.4g", times) else ""
	local pad = UserInputService:GetLastInputType() == Enum.UserInputType.Gamepad1
	local action = if pad then "R2" elseif UserInputService.TouchEnabled then "Tap" else "Press F"
	local hit = left <= Yard.heat.good
	one.hint.Text = if hit then action .. " now!" elseif hint then action .. " as rings meet" else ""
	one.hint.TextColor3 = if hit then C.goldPale else C.white
	one.goal.Color = if hit then C.goldPale else C.gold
	one.goal.Thickness = if hit then 5 else 3
	local since = os.clock() - said
	one.word.TextTransparency = math.clamp((since - 0.45) / 0.25, 0, 1)
	local edge = one.word:FindFirstChildOfClass("UIStroke")
	if edge then
		edge.Transparency = one.word.TextTransparency
	end
end

-- How the strike was: "perfect", "good" or "miss".
function YardMark.say(grade: string)
	local one = shown
	local word = (WORDS :: any)[grade]
	if one and word then
		said = os.clock()
		one.word.Text, one.word.TextColor3 = word.text, word.color
		one.wordScale.Scale, one.goalScale.Scale = word.pop * 0.7, word.pop
		one.goal.Color, one.goal.Thickness = word.color, 7
		TweenService:Create(one.wordScale, Theme.Tween.normal, { Scale = 1 }):Play()
		TweenService:Create(one.goalScale, Theme.Tween.normal, { Scale = 1 }):Play()
		TweenService:Create(one.goal, Theme.Tween.normal, { Thickness = 3, Color = C.gold }):Play()
	end
end

return YardMark
