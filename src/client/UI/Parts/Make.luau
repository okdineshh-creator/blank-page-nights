--!strict
-- Short ways to make screen pieces. Sizes and places passed as UDim2 come from Fit.at, single numbers are units.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Fit = require(script.Parent.Fit)

local Make = {}

type Props = { [string]: any }

local function set(item: any, props: Props?)
	if props then
		for name, value in props do
			if name ~= "Parent" then
				item[name] = value
			end
		end
	end
end

-- any instance. Properties first, then the parent, so nothing redraws twice
function Make.new(class: string, parent: Instance?, props: Props?): any
	local item = Instance.new(class :: any) :: any
	if item:IsA("GuiObject") then
		item.BorderSizePixel = 0
		item.BackgroundTransparency = if props and props.BackgroundColor3 then 0 else 1
	end
	set(item, props)
	item.Parent = parent
	return item
end

-- an invisible box to put things in, or a filled one when it has a colour
function Make.box(parent: Instance?, size: UDim2, position: UDim2?, props: Props?): Frame
	local all: Props = { Size = size, Position = position or UDim2.new() }
	set(all, props)
	return Make.new("Frame", parent, all)
end

-- Roblox draws a line with sharp joints square at the corners, even around a circle. So what is round needs round joints
local function joint(parent: Instance): Enum.LineJoinMode
	local corner = parent:FindFirstChildOfClass("UICorner")
	local bent = corner ~= nil and (corner.CornerRadius.Scale > 0 or corner.CornerRadius.Offset > 1)
	return if bent then Enum.LineJoinMode.Round else Enum.LineJoinMode.Miter
end
local function bend(parent: Instance, radius: UDim): UICorner
	local corner = Make.new("UICorner", parent, { CornerRadius = radius })
	for _, line in parent:GetChildren() do
		if line:IsA("UIStroke") then
			line.LineJoinMode = joint(parent)
		end
	end
	return corner
end
function Make.corner(parent: Instance, units: number): UICorner
	return bend(parent, UDim.new(0, Fit.px(units)))
end
function Make.round(parent: Instance): UICorner
	return bend(parent, UDim.new(0.5, 0))
end
-- smooths the edges of anything turned. Roblox leaves turned frames jagged without it
function Make.smooth(parent: Instance): UICorner
	return Make.new("UICorner", parent, { CornerRadius = UDim.new(0, 1) })
end

-- thickness in units
function Make.stroke(parent: Instance, color: Color3, thickness: number, alpha: number?): UIStroke
	return Make.new("UIStroke", parent, {
		Color = color, Thickness = math.max(1, thickness * Fit.unit), Transparency = 1 - (alpha or 1),
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = joint(parent),
	})
end
-- outline around letters
function Make.outline(label: Instance, color: Color3, thickness: number, alpha: number?): UIStroke
	return Make.new("UIStroke", label, { Color = color, Thickness = math.max(1, thickness * Fit.unit), Transparency = 1 - (alpha or 1) })
end

-- ink or white, whichever is easier to read on this colour
function Make.over(color: Color3): Color3
	return if 0.3 * color.R + 0.59 * color.G + 0.11 * color.B > 0.48 then Theme.Color.ink else Theme.Color.white
end

-- see-through fade. points = { time, alpha, time, alpha, ... } where alpha 1 is solid
function Make.fade(parent: Instance, rotation: number, points: { number }, more: Props?): UIGradient
	local keys = {}
	for i = 1, #points, 2 do
		table.insert(keys, NumberSequenceKeypoint.new(points[i], 1 - points[i + 1]))
	end
	local g = Make.new("UIGradient", parent, { Rotation = rotation, Transparency = NumberSequence.new(keys) })
	if more then
		pcall(set, g, more) -- newer kinds of gradient: skipped where they do not exist yet
	end
	return g
end
function Make.blend(parent: Instance, rotation: number, a: Color3, b: Color3): UIGradient
	return Make.new("UIGradient", parent, { Rotation = rotation, Color = ColorSequence.new(a, b) })
end

-- a soft round light. Shows nothing on clients without round gradients
function Make.glow(parent: Instance, size: UDim2, position: UDim2, color: Color3, alpha: number, props: Props?): Frame
	local f = Make.box(parent, size, position, { BackgroundColor3 = color, AnchorPoint = Vector2.new(0.5, 0.5) })
	set(f, props)
	local ok = pcall(function()
		local g = Instance.new("UIGradient")
		g.Type = Enum.GradientType.Elliptical
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1 - alpha), NumberSequenceKeypoint.new(0.35, 1 - alpha * 0.55),
			NumberSequenceKeypoint.new(0.7, 1 - alpha * 0.14), NumberSequenceKeypoint.new(1, 1),
		})
		g.Parent = f
	end)
	if not ok then
		f.BackgroundTransparency = 1
	end
	return f
end

function Make.list(parent: Instance, across: boolean, gap: number, props: Props?): UIListLayout
	local all: Props = {
		FillDirection = if across then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
		Padding = UDim.new(0, Fit.px(gap)), SortOrder = Enum.SortOrder.LayoutOrder,
	}
	if across then
		all.VerticalAlignment = Enum.VerticalAlignment.Center
	end
	set(all, props)
	return Make.new("UIListLayout", parent, all)
end
function Make.pad(parent: Instance, left: number, top: number, right: number, bottom: number): UIPadding
	return Make.new("UIPadding", parent, {
		PaddingLeft = UDim.new(0, Fit.px(left)), PaddingTop = UDim.new(0, Fit.px(top)),
		PaddingRight = UDim.new(0, Fit.px(right)), PaddingBottom = UDim.new(0, Fit.px(bottom)),
	})
end

-- ───────────── words ─────────────
local KIND: { [string]: { font: Font, weight: Enum.FontWeight } } = {
	title = { font = Theme.Font.title, weight = Enum.FontWeight.SemiBold }, -- names only
	label = { font = Theme.Font.label, weight = Enum.FontWeight.Medium }, -- buttons and labels
	number = { font = Theme.Font.label, weight = Enum.FontWeight.SemiBold },
	body = { font = Theme.Font.body, weight = Enum.FontWeight.Medium }, -- full sentences
}
local fonts: { [string]: Font } = {}
for kind, f in KIND do
	fonts[kind] = Font.new(f.font.Family, f.weight)
end
Make.fonts = fonts

local LEFT = Enum.TextXAlignment.Left
-- size in units. Text sits left and middle unless told otherwise
function Make.text(parent: Instance?, kind: string, size: number, text: string, color: Color3, props: Props?): TextLabel
	local all: Props = {
		FontFace = fonts[kind], TextSize = Fit.px(size), Text = text, TextColor3 = color, TextXAlignment = LEFT, Size = UDim2.fromScale(1, 1),
	}
	set(all, props)
	return Make.new("TextLabel", parent, all)
end
-- as wide as its words
function Make.word(parent: Instance?, kind: string, size: number, text: string, color: Color3, props: Props?): TextLabel
	local all: Props = { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, Fit.px(size)) }
	set(all, props)
	return Make.text(parent, kind, size, text, color, all)
end

return Make
