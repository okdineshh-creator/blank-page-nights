--!strict
-- What enemies leave behind. One piece for each rank, each with its own shape, and one trophy for each captain.
-- In the forge they are the emblems: the rank makes luck, the element calls beasts of the same element (Rules/Mix).
-- Between them they call every beast there is. shape: page shard gear bone feather scale horn gem
local Ranks = require(script.Parent.Ranks)

export type Item = {
	id: string, name: string, line: string, rank: string, element: string, shape: string, order: number,
	color: Color3, light: Color3,
	trophy: boolean?, boss: string?, -- a captain's trophy and whose it is
}

local list: { any } = {
	{ id = "scrap", name = "Paper Scrap", rank = "F", element = "paper", shape = "page", line = "All that is left of a knight" },
	{ id = "shard", name = "Ink Shard", rank = "E", element = "ink", shape = "shard", line = "Ink that dried too fast" },
	{ id = "gear", name = "Bent Gear", rank = "D", element = "earth", shape = "gear", line = "Still tries to turn" },
	{ id = "bone", name = "Old Bone", rank = "C", element = "frost", shape = "bone", line = "From something that could fly" },
	{ id = "feather", name = "Bright Feather", rank = "B", element = "fire", shape = "feather", line = "Warm, even in snow" },
	{ id = "scale", name = "Deep Scale", rank = "A", element = "water", shape = "scale", line = "It hums when you hold it" },
	{ id = "horn", name = "Storm Horn", rank = "S", element = "storm", shape = "horn", line = "Thunder lives in the tip" },
	{ id = "gem", name = "Dawn Gem", rank = "SS", element = "glass", shape = "gem", line = "The first light, kept" },
	-- one for each captain
	{ id = "bellTongue", name = "Bell Tongue", rank = "D", element = "sound", shape = "gear", boss = "crackbell", line = "Crackbell rang with it" },
	{ id = "paperCrown", name = "Paper Crown", rank = "C", element = "paper", shape = "page", boss = "grandmotherCrease", line = "Folded from one sheet" },
	{ id = "glassFang", name = "Glass Fang", rank = "B", element = "glass", shape = "shard", boss = "kilnjaw", line = "Kilnjaw has forty more" },
	{ id = "anchorRing", name = "Anchor Ring", rank = "A", element = "water", shape = "scale", boss = "tidewright", line = "It still pulls down" },
	{ id = "dukeFeather", name = "Duke's Feather", rank = "S", element = "storm", shape = "feather", boss = "kiteDuke", line = "Never touches the ground" },
	{ id = "frostTear", name = "Frost Tear", rank = "SS", element = "frost", shape = "gem", boss = "ladyFrostpane", line = "Cried once, never melted" },
}

for i, item in list do
	local rank = Ranks.byId[item.rank]
	item.order, item.color, item.light = i, rank.color, rank.light
	item.trophy = item.boss ~= nil
end

return list :: { Item }
