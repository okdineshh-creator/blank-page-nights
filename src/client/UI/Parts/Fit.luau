--!strict
-- How big the screen is and how big things should be on it. Every size in the UI is written in units:
-- one unit is one pixel on a 375 high phone, and grows on tablets and desktops. px() turns units into pixels.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Signal = require(Shared:WaitForChild("Util"):WaitForChild("Signal"))

local Fit = {
	unit = 1, -- pixels in one unit
	w = 812, -- safe area in units
	h = 375,
	kind = "phone", -- phone tablet desktop
	touch = true,
	top = 58, -- height of Roblox's own top bar in units
	left = 170, -- how far its buttons reach from the left, in units
	changed = Signal.new(), -- fires when the screen has a new size; screens build themselves again
}

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
-- two empty layers to measure with: the safe area, and the glass with the parts under a notch
local function ruler(name: string, insets: Enum.ScreenInsets): ScreenGui
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.ScreenInsets = insets
	gui.Parent = playerGui
	return gui
end
local probe = ruler("Probe", Enum.ScreenInsets.DeviceSafeInsets)
local glass = ruler("Glass", Enum.ScreenInsets.None)

local function measure()
	local size = probe.AbsoluteSize
	local w, h = math.max(size.X, 320), math.max(size.Y, 240)
	Fit.touch = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	if Fit.touch then
		-- phones show 354 to 375 units from top to bottom, tablets 720 like a computer
		Fit.unit = math.clamp(math.min(h / 354, w / 660), 0.72, math.max(1.08, h / 720))
	else
		Fit.unit = math.clamp(math.min(h / 720, w / 1000), 0.9, 4) -- never so small that words get hard to read
	end
	Fit.w, Fit.h = w / Fit.unit, h / Fit.unit
	Fit.kind = if Fit.h < 480 then "phone" elseif Fit.w < 1100 then "tablet" else "desktop"
	local bar = GuiService.TopbarInset
	Fit.top = (if bar.Height > 0 then bar.Height else 58) / Fit.unit
	Fit.left = (if bar.Min.X > 0 then bar.Min.X - probe.AbsolutePosition.X else 170) / Fit.unit
end
measure()

local waiting = false
local function later()
	if waiting then
		return
	end
	waiting = true
	task.delay(0.25, function()
		waiting = false
		local unit, w, h = Fit.unit, Fit.w, Fit.h
		measure()
		if math.abs(unit - Fit.unit) > 0.01 or math.abs(w - Fit.w) > 2 or math.abs(h - Fit.h) > 2 then
			Fit.changed:fire()
		end
	end)
end
probe:GetPropertyChangedSignal("AbsoluteSize"):Connect(later)
UserInputService:GetPropertyChangedSignal("MouseEnabled"):Connect(later)

-- how wide something in the middle of the top row can be, between Roblox's buttons and ours
function Fit.room(ours: number): number
	return Fit.w - 2 * (math.max(Fit.left, ours) + 8)
end

-- units to whole pixels
function Fit.px(units: number): number
	local v = units * Fit.unit
	return if v > 0 and v < 1 then 1 else math.round(v)
end

-- a UDim2 with its fixed parts in units
function Fit.at(xScale: number, x: number, yScale: number, y: number): UDim2
	return UDim2.new(xScale, Fit.px(x), yScale, Fit.px(y))
end

-- the whole screen in units, with the unsafe edges: width, height, left, right
function Fit.whole(): (number, number, number, number)
	local size = glass.AbsoluteSize
	local left = probe.AbsolutePosition.X - glass.AbsolutePosition.X
	return size.X / Fit.unit, size.Y / Fit.unit, left / Fit.unit, (size.X - left - probe.AbsoluteSize.X) / Fit.unit
end

-- where a place of the world is on a layer, in pixels from the layer's corner, and how far in front of the camera.
-- The camera counts from the corner of the safe area, a full layer starts further left, under the notch
function Fit.see(layer: ScreenGui, place: Vector3): (Vector2, number)
	local camera = workspace.CurrentCamera
	if not camera then
		return Vector2.zero, -1
	end
	local spot = camera:WorldToViewportPoint(place)
	return Vector2.new(spot.X, spot.Y) + probe.AbsolutePosition - layer.AbsolutePosition, spot.Z
end
-- where a finger is on a layer. Roblox counts fingers from below its own top bar
function Fit.touched(layer: ScreenGui, input: InputObject): Vector2
	return Vector2.new(input.Position.X, input.Position.Y) - layer.AbsolutePosition
end

-- picks a value for this kind of screen
function Fit.pick<T>(phone: T, tablet: T, desktop: T): T
	return if Fit.kind == "phone" then phone elseif Fit.kind == "tablet" then tablet else desktop
end

-- a layer to draw on. full = true reaches under the notch, for backgrounds only
function Fit.layer(name: string, order: number, full: boolean?): ScreenGui
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.DisplayOrder = order
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.ScreenInsets = if full then Enum.ScreenInsets.None else Enum.ScreenInsets.DeviceSafeInsets
	gui.Parent = playerGui
	return gui
end

return Fit
