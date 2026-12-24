--!strict
-- The eight ranks, from worst to best. Loot and beasts share them, so a player learns one ladder.
-- Not to be confused with Config.Ranks, the titles a player gets for rebirths.
local hex = Color3.fromHex

export type Rank = { id: string, order: number, name: string, color: Color3, light: Color3, deep: Color3 }

local list: { Rank } = {
	{ id = "F", order = 1, name = "F", color = hex("A8A294"), light = hex("DAD5C6"), deep = hex("5E594E") },
	{ id = "E", order = 2, name = "E", color = hex("6CC24A"), light = hex("BDF29B"), deep = hex("2F6B1F") },
	{ id = "D", order = 3, name = "D", color = hex("2FB8A6"), light = hex("9FF3E4"), deep = hex("12665C") },
	{ id = "C", order = 4, name = "C", color = hex("3E9BFF"), light = hex("AFD8FF"), deep = hex("164B8C") },
	{ id = "B", order = 5, name = "B", color = hex("8D6BFF"), light = hex("CDBBFF"), deep = hex("43298F") },
	{ id = "A", order = 6, name = "A", color = hex("E05CFF"), light = hex("F6BEFF"), deep = hex("7A1F92") },
	{ id = "S", order = 7, name = "S", color = hex("FFB627"), light = hex("FFE9A8"), deep = hex("9A5B00") },
	{ id = "SS", order = 8, name = "SS", color = hex("FF4F6D"), light = hex("FFC2B0"), deep = hex("8E1030") },
}

local byId: { [string]: Rank } = {}
for _, rank in list do
	byId[rank.id] = rank
end

return {
	list = list,
	byId = byId,
	-- a devil beast is rank SS and wears these colours instead
	devil = { id = "devil", order = 9, name = "Devil", color = hex("FF3B1F"), light = hex("FFD27A"), deep = hex("2A0508") } :: Rank,
}
