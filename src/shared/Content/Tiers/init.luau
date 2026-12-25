--!strict
-- The beasts that follow a player home after a boss fight, in four tiers. They never come out of the forge, and no luck,
-- charm or shop item changes their chances: what stands here is what the server rolls (Rules/Tiers).
-- Every beast has a file of its own beside this one. It returns a row like those in Content/Beasts, with these words more:
-- tier    common, uncommon, rare or legendary. Its strength comes from there, not from the damage in the row
-- open    true once its look and its effects are finished. Never close one again after the release: whoever has it loses it
-- rarity  how deep the ultimate goes (Kit/Depth). Without it the same as the tier
-- As long as a tier has nobody open, none of them is in the game: the shares below are a promise to the players.
local hex = Color3.fromHex

export type Tier = { id: string, order: number, name: string, share: number, power: number, rank: string, color: Color3, light: Color3, deep: Color3 }

-- share: percent of all beasts that follow somebody, split evenly inside the tier
-- order: where the tier stands among the ranks of the forge, which go from 1 to 8
-- power: share of your power the beast adds, like the ranks have theirs in Grind.Beast.power
-- rank:  whose loot a star costs
local list: { Tier } = {
	{ id = "common", order = 1.5, name = "Common", share = 60, power = 0.28, rank = "F", color = hex("A9ADB6"), light = hex("E6E9F0"), deep = hex("555A66") },
	{ id = "uncommon", order = 3.5, name = "Uncommon", share = 25, power = 0.4, rank = "D", color = hex("5FCB4B"), light = hex("C4F6B0"), deep = hex("226A1A") },
	{ id = "rare", order = 5.5, name = "Rare", share = 11, power = 0.58, rank = "B", color = hex("A05CFF"), light = hex("DEC6FF"), deep = hex("481D8C") },
	{ id = "legendary", order = 7, name = "Legendary", share = 4, power = 0.8, rank = "S", color = hex("FFB627"), light = hex("FFEAAE"), deep = hex("8A4F00") },
}

local byId: { [string]: Tier } = {}
local open: { [string]: { any } } = {}
for _, tier in list do
	byId[tier.id] = tier
	open[tier.id] = {}
end
for _, file in script:GetChildren() do
	local row = require(file) :: any
	local tier = byId[row.tier]
	row.rank, row.rarity = tier.rank, row.rarity or tier.id
	if row.open then
		table.insert(open[tier.id], row)
	end
end

local beasts, whole = {}, true
for _, tier in list do
	table.sort(open[tier.id], function(a: any, b: any)
		return a.id < b.id
	end)
	whole = whole and #open[tier.id] > 0
	table.move(open[tier.id], 1, #open[tier.id], #beasts + 1, beasts)
end

return {
	list = list,
	byId = byId,
	beasts = if whole then beasts else {}, -- who is in the game, the common ones first
	-- how often one follows you at all, in percent for every boss that falls: in the middle of a level, and the last one
	chance = { mid = 6, captain = 14 } :: { [string]: number },
	-- and seconds until the next one can follow. Strong players run through weak levels in seconds, and without a rest the
	-- bosses there would bring one every minute
	rest = 600,
}
