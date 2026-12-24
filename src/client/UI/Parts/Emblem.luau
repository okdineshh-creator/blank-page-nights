--!strict
-- An emblem: a piece of loot as a glowing seal, the way the forge takes it. Its colour is its magic, the stone at its foot
-- is its rank, and what captains leave behind has points all around.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Fit = require(script.Parent.Fit)
local Icon = require(script.Parent.Icon)
local Make = require(script.Parent.Make)
local Motion = require(script.Parent.Motion)
local Piece = require(script.Parent.Piece)

local C = Theme.Color
local MIDDLE, CENTRE = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)

local Emblem = {}

-- the magic in a piece of loot, with its colours
function Emblem.magic(id: string): any
	return Content.element[(Content.lootItem[id] :: any).element or "ink"]
end

local function disc(parent: Instance, share: number, color: Color3): Frame
	local d = Make.box(parent, UDim2.fromScale(share, share), CENTRE, { AnchorPoint = MIDDLE, BackgroundColor3 = color })
	Make.round(d)
	return d
end

-- size = units across, position = its middle. live = its light breathes
function Emblem.draw(parent: Instance, id: string, size: number, position: UDim2, props: { [string]: any }?, live: boolean?): Frame
	local item, magic = Content.lootItem[id], Emblem.magic(id)
	local all: { [string]: any } = { AnchorPoint = MIDDLE, Name = "Emblem" }
	for name, value in props or {} do
		all[name] = value
	end
	local box = Make.box(parent, Fit.at(0, size, 0, size), position, all)
	local glow = Make.glow(box, UDim2.fromScale(2, 2), CENTRE, magic.glow, 0.7, { Name = "Glow" })
	if live and Motion.idle() then
		Motion.sway(glow, 1.1 + size % 7 * 0.1, { BackgroundTransparency = 0.45 })
	end
	if item.trophy then
		for turn = 0, 1 do
			Make.smooth(Make.box(box, UDim2.fromScale(0.84, 0.84), CENTRE, { AnchorPoint = MIDDLE, Rotation = 45 * turn, BackgroundColor3 = C.goldPale }))
		end
	end
	disc(box, 1, C.ink)
	disc(box, 0.94, if item.trophy then C.goldPale else C.gold)
	disc(box, 0.83, C.ink)
	disc(box, 0.77, magic.deep:Lerp(C.ink, 0.15))
	Make.glow(box, UDim2.fromScale(0.86, 0.86), CENTRE, magic.main, 1)
	local sign = Icon.draw(box, "loot" .. item.shape, size * 0.5, magic.light:Lerp(C.white, 0.35), magic.deep, magic.main)
	sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.47)
	Piece.rank(box, item.rank, size * 0.42, UDim2.fromScale(0.5, 0.93))
	return box
end

return Emblem
