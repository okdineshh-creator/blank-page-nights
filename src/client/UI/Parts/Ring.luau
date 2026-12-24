--!strict
-- A ring that fills clockwise from the top. Only its two halves turn, so it is cheap to move every frame.
local Fit = require(script.Parent.Fit)
local Make = require(script.Parent.Make)

local Ring = {}
Ring.__index = Ring

export type Ring = typeof(setmetatable({} :: { frame: Frame, right: UIGradient, left: UIGradient, strokes: { UIStroke } }, Ring))

-- size is the outer width in pixels, thick in units
function Ring.new(parent: Instance, size: number, thick: number, color: Color3): Ring
	local t = math.max(2, math.round(thick * Fit.unit))
	local frame = Make.box(parent, UDim2.fromOffset(size, size), UDim2.fromScale(0.5, 0.5), { AnchorPoint = Vector2.new(0.5, 0.5), Name = "Ring" })
	local strokes: { UIStroke } = {}
	local function half(rightSide: boolean): UIGradient
		local clip = Make.box(frame, UDim2.fromScale(0.5, 1), UDim2.fromScale(if rightSide then 0.5 else 0, 0), { ClipsDescendants = true })
		local round = Make.box(clip, UDim2.fromOffset(size - 2 * t, size - 2 * t), UDim2.new(if rightSide then -1 else 0, t, 0, t))
		Make.round(round)
		local s = Make.new("UIStroke", round, { Color = color, Thickness = t })
		table.insert(strokes, s)
		return Make.new("UIGradient", s, { Rotation = if rightSide then 0 else 180, Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.499, 0), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 1),
		}) })
	end
	local right, left = half(true), half(false)
	return setmetatable({ frame = frame, right = right, left = left, strokes = strokes }, Ring)
end

function Ring.set(self: Ring, share: number)
	share = math.clamp(share, 0, 1)
	local whole = share > 0.998 -- a full ring has no seam at the top
	self.right.Enabled, self.left.Enabled = not whole, not whole
	self.right.Rotation = math.min(share, 0.5) * 360
	self.left.Rotation = math.max(share, 0.5) * 360
end
function Ring.paint(self: Ring, color: Color3)
	for _, s in self.strokes do
		s.Color = color
	end
end

return Ring
