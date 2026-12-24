--!strict
-- The beasts that follow you home after a boss wear no rank. They are Common, Uncommon, Rare or Legendary: one to four small
-- stones on a large one, like the points of a die, in the colour of the tier.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Plate = require(script.Parent.Plate)

local C = Theme.Color
local MIDDLE = UDim2.fromScale(0.5, 0.5)
local POINTS = { -- where the small stones lie
	{ { 0.5, 0.5 } }, { { 0.38, 0.5 }, { 0.62, 0.5 } }, { { 0.5, 0.36 }, { 0.36, 0.58 }, { 0.64, 0.58 } },
	{ { 0.5, 0.29 }, { 0.29, 0.5 }, { 0.71, 0.5 }, { 0.5, 0.71 } },
}

local Tier = {}

-- the tier of a beast, nil for one that comes out of the forge
function Tier.of(beast: string): typeof(Content.tiers[1])?
	local row: any = Content.beast[beast]
	return if row then Content.tier[row.tier] else nil
end

-- has one ever followed this player? The first last boss of a level brings one for sure (server/Systems/Tiers)
function Tier.met(view: any): boolean
	for id in view.beasts do
		if Tier.of(id) then
			return true
		end
	end
	return false
end

-- draws its stone into a box. size = from tip to tip. False when there is no such tier
function Tier.stone(box: Frame, id: string, size: number): boolean
	for i, tier in Content.tiers do
		if tier.id ~= id then
			continue
		end
		local best = i == #Content.tiers
		Plate.gem(box, MIDDLE, size, C.ink)
		if best then
			Plate.gem(box, MIDDLE, size * 0.92, C.goldPale)
			Plate.gem(box, MIDDLE, size * 0.84, C.ink)
		end
		Plate.gem(box, MIDDLE, size * (if best then 0.78 else 0.86), tier.color)
		for _, point in POINTS[i] do
			Plate.gem(box, UDim2.fromScale(point[1], point[2]), size * 0.17, C.ink, { ZIndex = 3 })
		end
		return true
	end
	return false
end

return Tier
