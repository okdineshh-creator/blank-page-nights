--!strict
-- The surfaces every screen is made of: ink plates with a gold line, parchment pages, manga panels, rays and hatching.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Fit = require(script.Parent.Fit)
local Make = require(script.Parent.Make)

local C = Theme.Color
local px = Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)

local Plate = {}

-- a small diamond, width from tip to tip
function Plate.gem(parent: Instance, position: UDim2, width: number, color: Color3?, props: { [string]: any }?): Frame
	local side = math.max(3, math.round(width * Fit.unit / 1.4142))
	local all: { [string]: any } = { BackgroundColor3 = color or C.gold, AnchorPoint = MIDDLE, Rotation = 45 }
	for name, value in props or {} do
		all[name] = value
	end
	local gem = Make.box(parent, UDim2.fromOffset(side, side), position, all)
	Make.smooth(gem)
	return gem
end

-- a dark plate with a thin gold line inside its edge and a diamond on two opposite corners.
-- options: alpha, inset, gems, line, corner, color. Returns the plate and a box inside the line for the contents
function Plate.ink(parent: Instance?, size: UDim2, position: UDim2?, options: { [string]: any }?): (Frame, Frame)
	local o: { [string]: any } = options or {}
	local color = o.color or C.ink
	local inset = o.inset or 5
	local plate = Make.box(parent, size, position, { BackgroundColor3 = color, BackgroundTransparency = 1 - (o.alpha or 0.94), Name = "Plate" })
	Make.corner(plate, o.corner or 4)
	local gap = px(inset)
	local line = Make.box(plate, UDim2.new(1, -2 * gap, 1, -2 * gap), UDim2.fromOffset(gap, gap), { Name = "Line" })
	Make.stroke(line, o.line or C.gold, 1.2, o.lineAlpha or 0.85)
	if o.gems ~= false then
		local w = o.gem or 8
		for _, at in { UDim2.fromScale(0, 0), UDim2.fromScale(1, 1) } do
			Plate.gem(line, at, w * 1.9, color)
			Plate.gem(line, at, w, o.line or C.gold)
		end
	end
	local inside = Make.box(plate, UDim2.fromScale(1, 1), nil, { Name = "In" })
	return plate, inside
end

-- one page of the book. side = where the fold is: "right" for a left page, "left" for a right page
function Plate.page(parent: Instance, size: UDim2, position: UDim2, side: string?): Frame
	local page = Make.box(parent, size, position, { BackgroundColor3 = C.parchment, Name = "Page" })
	local fold = side == "left"
	-- older and darker towards the outside
	local edge = Make.box(page, UDim2.fromScale(0.5, 1), UDim2.fromScale(if fold then 0.5 else 0, 0), { BackgroundColor3 = C.oldPage })
	Make.fade(edge, if fold then 0 else 180, { 0, 0, 0.6, 0.12, 1, 0.75 })
	if side then
		local shade = Make.box(page, UDim2.new(0, px(46), 1, 0), if fold then UDim2.new() else UDim2.new(1, -px(46), 0, 0), { BackgroundColor3 = C.goldDeep })
		Make.fade(shade, if fold then 0 else 180, { 0, 0.62, 0.18, 0.34, 0.55, 0.1, 1, 0 })
	end
	local gap = px(9)
	local rule = Make.box(page, UDim2.new(1, -2 * gap, 1, -2 * gap), UDim2.fromOffset(gap, gap), { Name = "Rule" })
	Make.stroke(rule, C.goldDeep, 1, 0.45)
	-- Short gilded ends and two ink pinholes on the outer edge, clear of the writing area.
	local x, dir = if fold then 1 else 0, if fold then -1 else 1
	for _, y in { 0, 1 } do
		local inward = if y == 0 then 1 else -1
		Make.box(rule, UDim2.fromOffset(px(28),px(1)), UDim2.new(x,dir*px(14),y,0), {AnchorPoint=MIDDLE,BackgroundColor3=C.goldDeep})
		Make.box(rule, UDim2.fromOffset(px(1),px(24)), UDim2.new(x,0,y,inward*px(12)), {AnchorPoint=MIDDLE,BackgroundColor3=C.goldDeep})
		Plate.gem(rule, UDim2.fromScale(x,y),9,C.goldDeep)
		Plate.gem(rule, UDim2.fromScale(x,y),4,C.goldPale)
		Plate.gem(rule, UDim2.new(x,0,y,inward*px(17)),4,C.goldDeep)
	end
	return page
end

-- a manga panel: flat colour, thick ink border
function Plate.panel(parent: Instance, size: UDim2, position: UDim2, color: Color3, border: number?): Frame
	local panel = Make.box(parent, size, position, { BackgroundColor3 = color, Name = "Panel" })
	Make.stroke(panel, C.ink, border or 2.4)
	return panel
end

-- a blade of ink with a coloured edge and pointed ends, the shape of every bar and big line. position = its middle.
-- fill = what it is made of instead of ink
function Plate.blade(parent: Instance, width: number, height: number, position: UDim2, color: Color3, props: { [string]: any }?, fill: Color3?): Frame
	local all: { [string]: any } = { AnchorPoint = MIDDLE, Name = "Blade" }
	for name, value in props or {} do
		all[name] = value
	end
	local blade = Make.box(parent, UDim2.fromOffset(px(width), px(height)), position, all)
	for i, paint in { color, fill or C.ink } do
		local h = px(height) - (i - 1) * 2 * px(2.2)
		local side = math.round(h / 1.4142)
		Make.smooth(Make.box(blade, UDim2.new(1, 0, 0, h), UDim2.fromScale(0.5, 0.5), { AnchorPoint = MIDDLE, BackgroundColor3 = paint, ZIndex = i }))
		for _, x in { 0, 1 } do
			Make.smooth(Make.box(blade, UDim2.fromOffset(side, side), UDim2.fromScale(x, 0.5), { AnchorPoint = MIDDLE, Rotation = 45, BackgroundColor3 = paint, ZIndex = i }))
		end
	end
	return blade
end

-- repeating stripes from one frame. Left out where the newer gradients are missing
local function repeating(parent: Instance, size: UDim2, position: UDim2, color: Color3, points: { number }, more: { [string]: any }): Frame?
	local f = Make.box(parent, size, position, { BackgroundColor3 = color })
	local keys = {}
	for i = 1, #points, 2 do
		table.insert(keys, NumberSequenceKeypoint.new(points[i], 1 - points[i + 1]))
	end
	local ok = pcall(function()
		local g = Instance.new("UIGradient") :: any
		g.TileMode = Enum.GradientTileMode.Repeat
		for name, value in more do
			g[name] = value
		end
		g.Transparency = NumberSequence.new(keys)
		g.Parent = f
	end)
	if not ok then
		f:Destroy()
		return nil
	end
	return f
end
-- slanted ink lines, for shade. step = units from line to line
function Plate.hatch(parent: Instance, size: UDim2, position: UDim2, color: Color3, alpha: number, step: number, turn: number?, wide: number?): Frame?
	local w = wide or 0.34
	return repeating(parent, size, position, color, { 0, alpha, w, alpha, w + 0.12, 0, 0.92, 0, 1, alpha }, { Rotation = turn or 45, Scale = step / 100 })
end
-- manga focus lines that run to the middle
function Plate.rays(parent: Instance, size: UDim2, position: UDim2, color: Color3, alpha: number, turns: number?): Frame?
	return repeating(parent, size, position, color, {
		0, 0, 0.05, 0, 0.07, alpha, 0.16, alpha, 0.18, 0, 0.3, 0, 0.31, alpha, 0.35, alpha, 0.36, 0, 0.52, 0, 0.54, alpha, 0.68, alpha, 0.7, 0, 0.83, 0, 0.84, alpha, 0.88, alpha, 0.89, 0, 1, 0,
	}, { Type = Enum.GradientType.Conical, Scale = 1 / (turns or 9), Rotation = 12 })
end

-- a small line with a diamond in the middle, to part two groups
function Plate.rule(parent: Instance, position: UDim2, width: number, color: Color3?, alpha: number?): Frame
	local line = Make.box(parent, UDim2.fromOffset(px(width), math.max(1, px(1))), position, { BackgroundColor3 = color or C.goldDeep, BackgroundTransparency = 1 - (alpha or 0.6), Name = "Rule" })
	Plate.gem(line, UDim2.fromScale(0.5, 0.5), 7, color or C.goldDeep)
	return line
end

return Plate
