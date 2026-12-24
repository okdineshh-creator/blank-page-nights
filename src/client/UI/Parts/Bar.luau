--!strict
-- A bar with pointed ends, like a blade. Used for health, level and progress.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Fit = require(script.Parent.Fit)
local Make = require(script.Parent.Make)
local Motion = require(script.Parent.Motion)

local C = Theme.Color
local ROOT2 = 1.4142
local MIDDLE = Vector2.new(0.5, 0.5)

local Bar = {}
Bar.__index = Bar

export type Bar = typeof(setmetatable({} :: {
	frame: Frame, share: number, room: number, fill: Frame, ghost: Frame?, inner: number, tips: { Frame }, gleam: Frame?,
}, Bar))

local function tip(parent: Instance, x: UDim, size: number, color: Color3, z: number): Frame
	local side = math.max(2, math.round(size / ROOT2))
	local f = Make.box(parent, UDim2.fromOffset(side, side), UDim2.new(x, UDim.new(0.5, 0)), { BackgroundColor3 = color, AnchorPoint = MIDDLE, Rotation = 45, ZIndex = z, Name = "Tip" })
	Make.smooth(f)
	return f
end

-- width and height in units. options: color, light, back, backAlpha, border, ghost
function Bar.new(parent: Instance?, width: number, height: number, position: UDim2, options: { [string]: any }?): Bar
	local o: { [string]: any } = options or {}
	local w, h = Fit.px(width), math.max(4, Fit.px(height))
	local b = math.max(1, math.round((o.border or 2) * Fit.unit))
	local back, color = o.back or C.ink, o.color or C.gold
	local frame = Make.box(parent, UDim2.fromOffset(w, h), position, { Name = "Bar" })
	local half = math.floor(h / 2)
	Make.box(frame, UDim2.new(1, -2 * half, 1, 0), UDim2.fromOffset(half, 0), { BackgroundColor3 = back, Name = "Back" })
	tip(frame, UDim.new(0, half), h, back, 1)
	tip(frame, UDim.new(1, -half), h, back, 1)

	local inner = math.max(2, h - 2 * b)
	local start = half + math.max(0, math.round(b * (ROOT2 - 1)))
	local room = w - 2 * start
	local self: Bar = setmetatable({ frame = frame, share = 1, room = room, inner = inner, tips = {} } :: any, Bar) :: any
	local function layer(paint: Color3, z: number): Frame
		local f = Make.box(frame, UDim2.fromOffset(room, inner), UDim2.new(0, start, 0.5, 0), { BackgroundColor3 = paint, AnchorPoint = Vector2.new(0, 0.5), ZIndex = z, Name = "Fill" })
		table.insert(self.tips, tip(f, UDim.new(0, 0), inner, paint, z))
		table.insert(self.tips, tip(f, UDim.new(1, 0), inner, paint, z))
		return f
	end
	if o.ghost then
		self.ghost = layer(C.pageWhite, 2)
	end
	self.fill = layer(color, 3)
	if inner >= 5 then
		self.gleam = Make.box(self.fill, UDim2.new(1, 0, 0, math.max(1, math.round(inner * 0.24))), UDim2.fromScale(0, 0.16), { BackgroundColor3 = o.light or C.white, BackgroundTransparency = if o.light then 0.15 else 0.6, ZIndex = 4, Name = "Gleam" })
	end
	return self
end

local function size(self: Bar): UDim2
	return UDim2.fromOffset(math.round(self.room * self.share), self.inner)
end
-- share 0 to 1. now = jump there without moving
function Bar.set(self: Bar, share: number, now: boolean?)
	share = math.clamp(if share == share then share else 0, 0, 1)
	local lower = share < self.share
	self.share = share
	self.fill.Visible = share > 0.001
	if now then
		self.fill.Size = size(self)
		if self.ghost then
			self.ghost.Size = size(self)
			self.ghost.Visible = share > 0.001
		end
		return
	end
	Motion.to(self.fill, "quick", { Size = size(self) })
	local ghost = self.ghost
	if ghost then
		ghost.Visible = true
		Motion.over(ghost, 0.45, { Size = size(self) }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, if lower then 0.3 else 0)
	end
end
function Bar.paint(self: Bar, color: Color3, light: Color3?)
	self.fill.BackgroundColor3 = color
	for _, f in self.fill:GetChildren() do
		if f:IsA("Frame") and f.Name == "Tip" then
			f.BackgroundColor3 = color
		end
	end
	if self.gleam and light then
		self.gleam.BackgroundColor3 = light
	end
end
-- a mark at a share of the bar
function Bar.mark(self: Bar, share: number, color: Color3): Frame
	local x = self.fill.Position.X.Offset + math.round(self.room * share)
	return Make.box(self.frame, UDim2.new(0, math.max(1, Fit.px(1.6)), 1, 0), UDim2.fromOffset(x, 0), { BackgroundColor3 = color, AnchorPoint = Vector2.new(0.5, 0), ZIndex = 5, Name = "Mark" })
end

return Bar
