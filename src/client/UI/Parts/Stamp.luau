--!strict
-- Coloured buttons for the fight screen, thick like a cut stamp: a strong colour on top, a darker lip it sinks into,
-- and an ink edge that keeps it readable in front of any part of the world.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Burst = require(script.Parent.Burst)
local Button = require(script.Parent.Button)
local Fit = require(script.Parent.Fit)
local Icon = require(script.Parent.Icon)
local Make = require(script.Parent.Make)
local Motion = require(script.Parent.Motion)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)
local EDGE, LIP = 2.4, 4

local Stamp = {}

-- main = the face, deep = the lip under it, sign = what is drawn on it
export type Paint = { main: Color3, deep: Color3, sign: Color3 }
export type Stamp = { button: TextButton, face: Frame, paint: (Paint, string?) -> (), sign: Frame }

local function isPress(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
end

-- a square one with a sign and a word below it
function Stamp.square(parent: Instance, w: number, h: number, position: UDim2, icon: string, word: string, paint: Paint, fn: () -> ()): Stamp
	local holder = Make.box(nil, UDim2.fromScale(1, 1))
	local b = Button.bare(parent, at(0, w, 0, h), position, fn, holder)
	b.Name = word
	holder.Parent = b
	local edge = Make.box(holder, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink, Name = "Edge" })
	Make.corner(edge, 7)
	local lip = Make.box(edge, at(1, -2 * EDGE, 1, -2 * EDGE), at(0, EDGE, 0, EDGE), { Name = "Lip", BackgroundColor3 = paint.deep })
	Make.corner(lip, 5)
	local face = Make.box(edge, at(1, -2 * EDGE, 1, -2 * EDGE - LIP), at(0, EDGE, 0, EDGE), { Name = "Face", BackgroundColor3 = paint.main })
	Make.corner(face, 5)
	local shine = Make.box(face, at(1, -10, 0, 2), at(0, 5, 0, 2.4), { BackgroundColor3 = C.white, BackgroundTransparency = 0.45, Name = "Shine" })
	Make.round(shine)
	local label = Make.text(face, "number", 16, word, paint.sign, { Size = at(1, 0, 0, 17), Position = at(0, 0, 1, -19), TextXAlignment = Enum.TextXAlignment.Center })
	local self: any = { button = b, face = face }
	function self.paint(p: Paint, name: string?)
		lip.BackgroundColor3, face.BackgroundColor3, label.TextColor3 = p.deep, p.main, p.sign
		if self.sign then
			self.sign:Destroy()
		end
		local sign = Icon.draw(face, name or icon, h * 0.42, p.sign, p.main)
		sign.AnchorPoint, sign.Position = Vector2.new(0.5, 0), at(0.5, 0, 0, 5)
		self.sign = sign
	end
	self.paint(paint)
	b.InputBegan:Connect(function(input)
		if isPress(input) then
			Motion.to(face, "tap", { Position = at(0, EDGE, 0, EDGE + LIP - 1) })
			Burst.sparks(b, UDim2.fromScale(0.5, 0.5), face.BackgroundColor3, { count = 7, reach = 44, z = 0 })
		end
	end)
	b.InputEnded:Connect(function(input)
		if isPress(input) then
			Motion.to(face, "quick", { Position = at(0, EDGE, 0, EDGE) })
		end
	end)
	return self
end

export type Round = { base: Frame, lip: Frame, face: Frame, light: UIStroke }

-- a round one, s pixels wide, for the fight buttons. Only the look: the caller makes it a button
function Stamp.round(parent: Instance, s: number, paint: Paint): Round
	local function circle(size: number, y: number, color: Color3, name: string): Frame
		local c = Make.box(parent, UDim2.fromOffset(size, size), UDim2.new(0.5, 0, 0.5, y), { AnchorPoint = MIDDLE, BackgroundColor3 = color, Name = name })
		Make.round(c)
		return c
	end
	local edge, lipWide = px(3.2), px(5)
	local base = circle(s, 0, C.ink, "Base")
	local lip = circle(s - 2 * edge, 0, paint.deep, "Lip")
	local face = circle(s - 2 * edge - lipWide, -math.floor(lipWide / 2), paint.main, "Face")
	-- a bright edge on the upper left, like light on wet ink
	local shine = Make.box(face, UDim2.new(1, -px(9), 1, -px(9)), UDim2.fromScale(0.5, 0.5), { AnchorPoint = MIDDLE, Name = "Shine" })
	Make.round(shine)
	local light = Make.new("UIStroke", shine, { Color = C.white, Thickness = math.max(1, px(2.4)), Transparency = 0.35 })
	Make.new("UIGradient", light, { Rotation = 52, Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.24, 0.1), NumberSequenceKeypoint.new(0.36, 1), NumberSequenceKeypoint.new(1, 1),
	}) })
	return { base = base, lip = lip, face = face, light = light }
end

function Stamp.press(round: Round, down: boolean)
	local rest = -math.floor(px(5) / 2)
	Motion.to(round.face, if down then "tap" else "quick", { Position = UDim2.new(0.5, 0, 0.5, if down then 0 else rest) })
end

return Stamp
