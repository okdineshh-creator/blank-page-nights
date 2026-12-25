--!strict
-- Every grimoire. Spells come from the element unless a book lists its own.
local books = {
	{ id = "matchbook", name = "Matchbook", element = "fire", rarity = "common", starter = true, about = "Small, red and easily lit" },
	{ id = "raindropReader", name = "Raindrop Reader", element = "water", rarity = "common", starter = true, about = "Always a little damp" },
	{ id = "looseLeaf", name = "Loose Leaf", element = "air", rarity = "common", starter = true, about = "No binding could hold it" },
	{ id = "mudbound", name = "Mudbound", element = "earth", rarity = "common", starter = true, about = "Dug up, still growing" },
	{ id = "hearthbook", name = "Hearthbook", element = "fire", rarity = "uncommon", starter = true, about = "A fireplace you can carry" },
	{ id = "tidepoolTales", name = "Tidepool Tales", element = "water", rarity = "uncommon", starter = true, about = "Something moves between the pages" },
	{ id = "windbound", name = "Windbound", element = "air", rarity = "uncommon", starter = true, about = "Turns its own pages" },
	{ id = "rootbound", name = "Rootbound", element = "earth", rarity = "uncommon", starter = true, about = "Water it twice a week" },
	{ id = "bellHymnal", name = "Bell Hymnal", element = "sound", rarity = "rare", area = "chimewick", about = "Shut it softly" },
	{ id = "thousandFolds", name = "Thousand Folds", element = "paper", rarity = "rare", area = "paperwood", about = "It is never the same shape twice" },
	{ id = "moltenLedger", name = "Molten Ledger", element = "glass", rarity = "epic", area = "kilnDeep", about = "The ink is still running" },
	{ id = "tideAtlas", name = "Tide Atlas", element = "water", rarity = "epic", area = "saltstair", about = "Maps of water that has not happened" },
	{ id = "kiteAlmanac", name = "Kite Almanac", element = "storm", rarity = "legendary", area = "kiteReach", about = "Hold the string, not the book" },
	{ id = "frostPsalter", name = "Frost Psalter", element = "frost", rarity = "legendary", area = "mirrorwinter", about = "Breathe on it to read" },
	{ id = "blankBook", name = "The Blank Book", element = "ink", rarity = "mythic", about = "It is waiting for you to finish" },
	-- only ever comes with the Infernal Overlord, see Rules/Forge
	{ id = "cinderbound", name = "Cinderbound", element = "fire", rarity = "mythic", withBeast = "overlord", about = "Everything it burned is still inside" },
	{ id = "blackWindow", name = "Black Window", element = "frost", rarity = "mythic", withBeast = "naberius", about = "Do not lean out of it" },
	{ id = "hollowHive", name = "Hollow Hive", element = "earth", rarity = "mythic", about = "Every word in it has wings" },
}

-- The books of the ten devils. Each one stays out until its devil is open: Content/Ten/<withBeast>.luau, open = true.
local late = {
	{ id = "paperweight", name = "Paperweight", element = "earth", rarity = "mythic", withBeast = "deadweight", about = "The floor gave up first" },
	{ id = "overdue", name = "Overdue", element = "sound", rarity = "mythic", withBeast = "halfpast", about = "Due back yesterday. Every day" },
	{ id = "crossedOut", name = "Crossed Out", element = "air", rarity = "mythic", withBeast = "strikethrough", about = "Everything in it was a mistake" },
	{ id = "flyleaf", name = "Flyleaf", element = "paper", rarity = "mythic", withBeast = "quillflock", about = "Count the pages. Then count the ravens" },
	{ id = "spilledInk", name = "Spilled Ink", element = "ink", rarity = "mythic", withBeast = "bottomwell", about = "There is no last page down there" },
	{ id = "coldRead", name = "Cold Read", element = "frost", rarity = "mythic", withBeast = "rimejaw", about = "It bites whoever reads aloud" },
	{ id = "lightsOut", name = "Lights Out", element = "fire", rarity = "mythic", withBeast = "snuffwick", about = "You can only read it in the dark" },
	{ id = "boxSet", name = "Box Set", element = "glass", rarity = "mythic", withBeast = "blockquote", about = "Opens into another one of itself" },
	{ id = "proofreader", name = "Proofreader", element = "ink", rarity = "mythic", withBeast = "proofglare", about = "It finished reading you first" },
	{ id = "unspoken", name = "Unspoken", element = "sound", rarity = "mythic", withBeast = "lastword", about = "Do not ask it to read aloud" },
}
local devils = script.Parent:FindFirstChild("Ten")
for _, row in late do
	local file = devils and devils:FindFirstChild(row.withBeast)
	if file and (require(file) :: any).open then
		table.insert(books, row :: any)
	end
end
return books
