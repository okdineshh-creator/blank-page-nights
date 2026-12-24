--!strict
-- What enemies leave behind. One piece for each rank, each with its own shape, and one trophy for each captain.
-- Pieces go into every forge recipe; trophies only into grimoires. shape: page shard gear bone feather scale horn gem
local Ranks = require(script.Parent.Ranks)

export type Item = {
	id: string, name: string, line: string, rank: string, shape: string, order: number,
	color: Color3, light: Color3,
	trophy: boolean?, boss: string?, -- a captain's trophy and whose it is
}

local list: { any } = {
	{ id = "scrap", name = "Paper Scrap", rank = "F", shape = "page", line = "All that is left of a knight" },
	{ id = "shard", name = "Ink Shard", rank = "E", shape = "shard", line = "Ink that dried too fast" },
	{ id = "gear", name = "Bent Gear", rank = "D", shape = "gear", line = "Still tries to turn" },
	{ id = "bone", name = "Old Bone", rank = "C", shape = "bone", line = "From something that could fly" },
	{ id = "feather", name = "Bright Feather", rank = "B", shape = "feather", line = "Warm, even in snow" },
	{ id = "scale", name = "Deep Scale", rank = "A", shape = "scale", line = "It hums when you hold it" },
	{ id = "horn", name = "Storm Horn", rank = "S", shape = "horn", line = "Thunder lives in the tip" },
	{ id = "gem", name = "Dawn Gem", rank = "SS", shape = "gem", line = "The first light, kept" },
	-- one for each captain
	{ id = "bellTongue", name = "Bell Tongue", rank = "D", shape = "gear", boss = "crackbell", line = "Crackbell rang with it" },
	{ id = "paperCrown", name = "Paper Crown", rank = "C", shape = "page", boss = "grandmotherCrease", line = "Folded from one sheet" },
	{ id = "glassFang", name = "Glass Fang", rank = "B", shape = "shard", boss = "kilnjaw", line = "Kilnjaw has forty more" },
	{ id = "anchorRing", name = "Anchor Ring", rank = "A", shape = "scale", boss = "tidewright", line = "It still pulls down" },
	{ id = "dukeFeather", name = "Duke's Feather", rank = "S", shape = "feather", boss = "kiteDuke", line = "Never touches the ground" },
	{ id = "frostTear", name = "Frost Tear", rank = "SS", shape = "gem", boss = "ladyFrostpane", line = "Cried once, never melted" },
}

for i, item in list do
	local rank = Ranks.byId[item.rank]
	item.order, item.color, item.light = i, rank.color, rank.light
	item.trophy = item.boss ~= nil
end

return list :: { Item }
