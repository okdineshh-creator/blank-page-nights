--!strict
-- The steps a vessel can climb. A forged beast has a rank from F to SS and a devil stands above them all,
-- everything else keeps its rarity. Names and colours come from the shared tables.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared.Content) :: any
local Theme = require(Shared.Theme)

export type Step = {
	id: string, -- F ... SS devil, or common ... mythic
	name: string,
	color: Color3,
	order: number, -- how big the show gets, 1 to 6
}

local Ranks = {}

-- how much of a show each rank deserves, on the same scale as the six rarities
local SIZE: { [string]: number } = { F = 1, E = 1, D = 2, C = 3, B = 4, A = 5, S = 6, SS = 6 }
-- used until the shared list is there
local PLAIN: { { string } } = { { "F", "A39A8C" }, { "E", "C08A5A" }, { "D", "6CC24A" }, { "C", "3E9BFF" }, { "B", "A95CFF" }, { "A", "FF6FA8" }, { "S", "FFB627" }, { "SS", "FF4A3D" } }

Ranks.beast = {} :: { Step }
if Content.ranks then
	for _, rank in Content.ranks do
		table.insert(Ranks.beast, { id = rank.id, name = rank.name or rank.id, color = rank.color, order = SIZE[rank.id] or 3 })
	end
else
	for _, rank in PLAIN do
		table.insert(Ranks.beast, { id = rank[1], name = rank[1], color = Theme.hex(rank[2]), order = SIZE[rank[1]] })
	end
end
Ranks.devil = { id = "devil", name = "Devil", color = if Content.devil then Content.devil.color else Theme.hex("E3122E"), order = 6 } :: Step

Ranks.rarity = {} :: { Step }
for id, rarity in Theme.Rarity :: { [string]: { name: string, color: Color3, order: number } } do
	Ranks.rarity[rarity.order] = { id = id, name = rarity.name, color = rarity.color, order = rarity.order }
end

-- which of the steps has this id, 1 if none
function Ranks.find(steps: { Step }, id: string): number
	for i, step in steps do
		if step.id == id then
			return i
		end
	end
	return 1
end

return Ranks
