--!strict
-- Power level, drawn the same way everywhere: the burning stone in gold and the number beside it. Where it is a power that
-- something asks for, its colour and a word say how that stands beside your own.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Power = require(Shared:WaitForChild("Rules"):WaitForChild("Power"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Fit = require(script.Parent.Fit)
local Icon = require(script.Parent.Icon)
local Make = require(script.Parent.Make)
local Page = require(script.Parent.Page)

local C = Theme.Color
local COLORS = { Easy = C.easy, Fair = C.fair, Hard = C.hard }

local Might = {}

-- "Easy", "Fair" or "Hard" for you, and its colour
function Might.word(own: number, need: number): (string, Color3)
	local word = Power.word(own, need)
	return word, (COLORS :: any)[word] or C.fair
end

-- size = the height of the number, in units. edge = a dark line around it, for everything that stands in front of the world.
-- props go to the row, which is as wide as it has to be. Returns the row, the number and the stone
function Might.row(parent: Instance, size: number, power: number, color: Color3, edge: boolean?, props: { [string]: any }?): (Frame, TextLabel, Frame)
	local row = Make.box(parent, Fit.at(0, 0, 0, size * 1.14), nil, { AutomaticSize = Enum.AutomaticSize.X, Name = "Power" })
	for name, value in props or {} do
		(row :: any)[name] = value
	end
	Make.list(row, true, size * 0.12)
	local stone = Icon.draw(row, "power", size * 1.14, C.gold, C.ink)
	stone.LayoutOrder = 1
	local number = Make.word(row, "number", size, Fmt.number(power), color, { LayoutOrder = 2, Name = "Number" })
	if edge then
		Make.outline(number, C.ink, math.clamp(size * 0.07, 1.6, 5))
	end
	return row, number, stone
end

-- the same for the pages of the book, with a small word over the number and the stone as high as both. Returns the number
function Might.named(parent: Instance, word: string, size: number, power: number, color: Color3, x: number, y: number): TextLabel
	local stone = size + 13
	local box = Make.box(parent, Fit.at(0, stone, 0, stone), Fit.at(0, x, 0, y), { Name = "Power" })
	Icon.draw(box, "power", stone, C.gold, C.ink)
	Make.text(box, "label", 16, word, Page.quiet, { Size = Fit.at(0, 120, 0, 17), Position = Fit.at(0, stone + 4, 0, 0) })
	return Make.word(box, "number", size, Fmt.number(power), color, { Position = Fit.at(0, stone + 3, 0, 14), Name = "Number" })
end

return Might
