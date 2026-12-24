--!strict
-- The golden mark of the training yard: it lights up on the target, a ring closes around it, and a tap in time pays
-- extra. Controllers/Yard says when and where, the server decides what a tap is worth.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared.Theme)

type Shown = { id: number, gui: BillboardGui, spot: Part, core: Frame, scale: UIScale, ring: Frame, line: UIStroke, done: boolean }

local YardMark = {}

local C = Theme.Color
local SIZE = 104 -- pixels, the ring at its widest. The part to tap is all of it
local CORE = 0.4 -- share of that
local shown: Shown? = nil

local function make(class: string, parent: Instance, props: { [string]: any }): any
	local item: any = Instance.new(class :: any)
	for name, value in props do
		item[name] = value
	end
	item.Parent = parent
	return item
end

local function disc(parent: Instance, share: number, color: Color3?, turn: number?): Frame
	return make("Frame", parent, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(share, share), Rotation = turn or 0, BorderSizePixel = 0,
		BackgroundColor3 = color or C.gold, BackgroundTransparency = if color then 0 else 1,
	})
end

-- streak: how many marks in a row were hit, 0 to 3. tap() is called once.
function YardMark.show(id: number, seconds: number, at: Vector3, streak: number, tap: () -> ())
	YardMark.hide()
	local spot: Part = make("Part", Workspace, { Name = "GoldenMark", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one, CFrame = CFrame.new(at) })
	local gui: BillboardGui = make("BillboardGui", Players.LocalPlayer:WaitForChild("PlayerGui"), {
		Name = "GoldenMark", Adornee = spot, AlwaysOnTop = true, Active = true, LightInfluence = 0, MaxDistance = 140, ResetOnSpawn = false,
		Size = UDim2.fromOffset(SIZE, SIZE), ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local ring = disc(gui, 0.96)
	make("UICorner", ring, { CornerRadius = UDim.new(0.5, 0) })
	local line: UIStroke = make("UIStroke", ring, { Color = C.goldPale, Thickness = 3, Transparency = 0.1 })
	local core = disc(gui, CORE, C.ink, 45)
	make("UICorner", core, { CornerRadius = UDim.new(0.14, 0) })
	make("UIStroke", core, { Color = C.gold, Thickness = 3 })
	local heart = disc(core, 0.52, C.goldPale)
	make("UICorner", heart, { CornerRadius = UDim.new(0.14, 0) })
	local scale: UIScale = make("UIScale", core, { Scale = 0.2 })
	for i = 1, 3 do -- one light for each mark hit in a row
		local pip = disc(gui, 0.08, if i <= streak then C.gold else C.ink, 45)
		pip.Position = UDim2.fromScale(0.5 + (i - 2) * 0.15, 0.93)
		make("UIStroke", pip, { Color = C.gold, Thickness = 1.5 })
	end
	local one: Shown = { id = id, gui = gui, spot = spot, core = core, scale = scale, ring = ring, line = line, done = false }
	shown = one
	TweenService:Create(scale, Theme.Tween.normal, { Scale = 1 }):Play()
	TweenService:Create(ring, TweenInfo.new(math.max(seconds, 0.1), Enum.EasingStyle.Linear), { Size = UDim2.fromScale(CORE * 1.42, CORE * 1.42) }):Play()
	local button: TextButton = make("TextButton", gui, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 9, Name = "Tap" })
	button.Activated:Connect(function()
		if not one.done then
			tap()
			YardMark.hide(true)
		end
	end)
end

-- hit: it bursts instead of fading.
function YardMark.hide(hit: boolean?)
	local one = shown
	if not one or one.done then
		return
	end
	one.done, shown = true, nil
	TweenService:Create(one.scale, if hit then Theme.Tween.quick else Theme.Tween.leave, { Scale = if hit then 1.8 else 0 }):Play()
	TweenService:Create(one.line, Theme.Tween.quick, { Transparency = 1 }):Play()
	if hit then
		TweenService:Create(one.ring, Theme.Tween.quick, { Size = UDim2.fromScale(1.3, 1.3) }):Play()
		for _, frame in { one.core, one.core:FindFirstChildOfClass("Frame") :: Frame } do
			TweenService:Create(frame, Theme.Tween.quick, { BackgroundTransparency = 1 }):Play()
		end
	end
	task.delay(0.22, function()
		one.gui:Destroy()
		one.spot:Destroy()
	end)
end

function YardMark.id(): number?
	return if shown then shown.id else nil
end

return YardMark
