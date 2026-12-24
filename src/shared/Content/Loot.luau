--!strict
-- What enemies leave behind. One piece for each rank, each with its own shape, one trophy for each captain, and the
-- Devil Emblem. In the forge they are the emblems: the rank makes luck, the element calls beasts of the same element
-- (Rules/Mix). Between them they call every beast there is. shape: page shard gear bone feather scale horn gem
-- Every piece belongs to the level it was dropped on: "gem" is one from level 1, "gem.7" one from level 7. These rows are
-- the ones from level 1, Content.lootItem knows them all. Only the Devil Emblem is the same on every level.
local Ranks = require(script.Parent.Ranks)

export type Item = {
	id: string, name: string, line: string, rank: string, element: string, shape: string, order: number,
	color: Color3, light: Color3,
	level: number, plain: string, -- the level it is from, and its id without that level
	trophy: boolean?, boss: string?, -- a captain's trophy and whose it is. One is an emblem by itself
	devil: boolean?, -- the Devil Emblem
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
	-- very rarely from the last boss of any level. What five of them do: Grind.Beast.rite
	{ id = "devilEmblem", name = "Devil Emblem", rank = "SS", element = "ink", shape = "horn", devil = true, line = "It is warm, and it knows your name" },
}

for i, item in list do
	local rank = Ranks.byId[item.rank]
	item.order, item.level, item.plain = i, 1, item.id
	item.color, item.light = rank.color, rank.light
	if item.devil then
		item.color, item.light = Ranks.devil.color, Ranks.devil.light
	end
	item.trophy = item.boss ~= nil or item.devil == true
end

return list :: { Item }
