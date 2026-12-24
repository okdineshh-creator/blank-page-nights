--!strict
-- Everything the forge can make, in the order the screens show it.
--   beast  five emblems of one rank. The only recipe with chances, see Rules/Mix, where the five may also differ
--   book   a grimoire, always works
--   power  a skill with endless levels, paid with ink
--   charm  Lucky Ink and Ultra Luck for ink, one at a time. Each one costs a little more than the last
local Grind = require(script.Parent.Grind)
local Loot = require(script.Parent.Loot)

export type Recipe = {
	id: string, kind: string, name: string, line: string, order: number,
	rank: string?, -- beast: the loot it takes
	needs: { [string]: number }?, -- beast and book: always the same
	book: string?, -- book: what comes out
	stat: string?, -- power: what grows
	times: number?, -- each level multiplies by this
	adds: number?, -- or adds this much
	price: number?, growth: number?, -- ink for the first level, and how much more each next one costs
	waves: number?, -- the price of the first level in waves of ink on your best level instead
	charm: string?, -- charm: "lucky" or "ultra"
	most: number?, -- the last level, when there is one
	unit: string?, -- how the screens write the number: "x" 1.3 times, "%" more, "n" plain
}

local list: { Recipe } = {}

local function add(recipe: any)
	recipe.order = #list + 1
	table.insert(list, recipe)
end

local LINES = {
	F = "Mostly small beasts", E = "A little luckier", D = "Better loot, better chances", C = "Good beasts start to show",
	B = "B and A come more often", A = "Now and then an S", S = "The strong ones hear it", SS = "The best loot there is",
}
for _, item in Loot do
	if not item.trophy then
		add({
			id = "beast." .. item.rank, kind = "beast", rank = item.rank, name = `{item.name} forge`, line = (LINES :: any)[item.rank],
			needs = { [item.id] = Grind.Beast.pieces },
		})
	end
end

-- Grimoires. A captain's book asks for that captain's trophy, so everybody knows whom to beat. A captain comes back
-- every 25 seconds, so a trophy takes about a minute.
local BOOKS: { { book: string, needs: { [string]: number }, line: string } } = {
	{ book = "matchbook", needs = { scrap = 15 }, line = "Fire" },
	{ book = "raindropReader", needs = { scrap = 15 }, line = "Water" },
	{ book = "looseLeaf", needs = { scrap = 15 }, line = "Air" },
	{ book = "mudbound", needs = { scrap = 15 }, line = "Earth" },
	{ book = "hearthbook", needs = { scrap = 20, shard = 20 }, line = "Fire" },
	{ book = "tidepoolTales", needs = { scrap = 20, shard = 20 }, line = "Water" },
	{ book = "windbound", needs = { scrap = 20, shard = 20 }, line = "Air" },
	{ book = "rootbound", needs = { scrap = 20, shard = 20 }, line = "Earth" },
	{ book = "bellHymnal", needs = { bellTongue = 8, shard = 30 }, line = "Beat Crackbell for his trophy" },
	{ book = "thousandFolds", needs = { paperCrown = 10, gear = 30 }, line = "Beat Grandmother Crease for her trophy" },
	{ book = "moltenLedger", needs = { glassFang = 20, bone = 40 }, line = "Beat Old Kilnjaw for his trophy" },
	{ book = "tideAtlas", needs = { anchorRing = 25, feather = 40 }, line = "Beat The Tidewright for his trophy" },
	{ book = "kiteAlmanac", needs = { dukeFeather = 40, scale = 50 }, line = "Beat The Kite Duke for his trophy" },
	{ book = "frostPsalter", needs = { frostTear = 50, horn = 50 }, line = "Beat Lady Frostpane for her trophy" },
	{
		book = "blankBook", line = "25 trophies from every captain",
		needs = { bellTongue = 25, paperCrown = 25, glassFang = 25, anchorRing = 25, dukeFeather = 25, frostTear = 25, gem = 50 },
	},
}
for _, row in BOOKS do
	add({ id = "book." .. row.book, kind = "book", book = row.book, name = "", line = row.line, needs = row.needs })
end

-- the four big ones at the skill stall, then the rest
add({ id = "power.bag", kind = "power", stat = "bag", name = "Bigger Bag", line = "Carry more loot home", adds = Grind.Bag.step, price = 40, growth = 1.7, unit = "n" })
add({ id = "power.luck", kind = "power", stat = "luck", name = "Luck", line = "Better beasts from the forge", adds = Grind.Luck.step, price = 60, growth = 1.6, unit = "%" })
add({ id = "power.strength", kind = "power", stat = "strength", name = "Strength", line = "You and your beast hit harder", times = 1.1, waves = 2, growth = 1.18, unit = "x" })
add({ id = "power.drops", kind = "power", stat = "loot", name = "More Drops", line = "Every enemy leaves more loot", adds = Grind.Drop.step, price = 50, growth = 1.6, unit = "%" })
add({ id = "power.life", kind = "power", stat = "life", name = "Life", line = "More health", times = 1.1, waves = 2, growth = 1.18, unit = "x" })
add({ id = "power.ink", kind = "power", stat = "ink", name = "Rich Ink", line = "More ink from every fight", times = 1.08, waves = 2, growth = 1.18, unit = "x" })
add({ id = "power.gain", kind = "power", stat = "gain", name = "Quick Mind", line = "More power from fights and training", times = 1.08, waves = 2, growth = 1.18, unit = "x" })
add({ id = "power.reach", kind = "power", stat = "reach", name = "Long Arms", line = "Pick up loot from farther away", adds = 1, price = 50, growth = 1.7, most = 25, unit = "n" })

add({ id = "charm.lucky", kind = "charm", charm = "lucky", name = "Lucky Ink", line = "Twice the luck for one beast", waves = 20, growth = 1.03 })
add({ id = "charm.ultra", kind = "charm", charm = "ultra", name = "Ultra Luck", line = "One beast of rank S or SS, for sure", waves = 400, growth = 1.15 })

return list
