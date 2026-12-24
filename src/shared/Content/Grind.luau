--!strict
-- Every number behind loot, the bag, selling, forging and luck. Change them here and nowhere else,
-- then run tests/loot and tests/grind: they check that chances add up and that the pace still fits.
local Born = require(script.Parent.Born)
local Grind = {}

-- ───────────────────────── loot ─────────────────────────
Grind.Drop = {
	-- pieces an enemy leaves. 0.7 = seven times in ten one piece
	pieces = { light = 0.7, caster = 0.9, heavy = 2, mid = 5, captain = 9, wild = 9 } :: { [string]: number },
	sure = 8, -- a new player's first enemies always leave something
	-- how good they are: a level's own rank, plus this for stronger enemies
	better = { light = 0, caster = 0.1, heavy = 0.35, mid = 0.6, captain = 1, wild = 1.4 } :: { [string]: number },
	-- each piece may climb one rank with this chance, and again, and again
	climb = { light = 0.18, caster = 0.2, heavy = 0.24, mid = 0.28, captain = 0.32, wild = 0.36 } :: { [string]: number },
	-- the usual rank on a level runs from F on level 1 toward S and never quite gets there
	top = 6.4, -- ranks above F it moves toward
	slow = 0.9, -- each level leaves this much of the way still to go
	bonus = 0.5, -- a full run bonus makes climbing this much more likely
	luck = 0.1, -- and so does your luck, for every 100%
	finds = 0.5, -- the boost for torn pages also brings this share of itself in loot
	spread = 5, -- studs the pieces fly apart
	reach = 7, -- walk this close to pick one up
	lie = 90, -- seconds they stay on the ground
	most = 60, -- pieces on the ground at once, the oldest go first
}

-- Selling. A piece is worth this many waves of ink on your best level, so old loot never turns worthless.
Grind.Price = { F = 0.11, E = 0.14, D = 0.18, C = 0.23, B = 0.29, A = 0.37, S = 0.47, SS = 0.6 } :: { [string]: number }
Grind.TrophyPrice = 6 -- times the price of its rank

-- pieces the bag holds at first, what each level bought with ink adds, and what the passes from the shop add
Grind.Bag = { base = 40, step = 5, bigBag = 50, giantBag = 150 }

-- ───────────────────────── beasts ─────────────────────────
Grind.Beast = {
	pieces = 20, -- loot for one beast
	firstPieces = 10, -- and for a player's very first one, so it comes within the first few minutes
	-- better loot counts as more luck
	quality = { F = 1, E = 1.25, D = 1.55, C = 1.9, B = 2.4, A = 3, S = 3.8, SS = 5 } :: { [string]: number },
	-- chance of each rank with luck 1, in percent. weight x luck ^ pull, then all together are 100% again
	odds = {
		{ rank = "F", chance = 30, pull = 0 },
		{ rank = "E", chance = 30, pull = 0 },
		{ rank = "D", chance = 22, pull = 0.3 },
		{ rank = "C", chance = 12, pull = 0.6 },
		{ rank = "B", chance = 4.5, pull = 1 },
		{ rank = "A", chance = 1.3, pull = 1.15 },
		{ rank = "S", chance = 0.17, pull = 1.3 },
		{ rank = "SS", chance = 0.02, pull = 1.4 },
		{ rank = "devil", chance = 0.01, pull = 1.4 },
	},
	-- which beasts can be born with a rank, and how the chance is shared. Once Content/Devils is open, Content/Born fills it
	born = {
		F = { emberhound = 1 },
		E = { emberhound = 2, amberhorn = 1, smokestack = 1, puddle = 1 },
		D = { amberhorn = 1, smokestack = 1, puddle = 1 },
		C = { amberhorn = 1, smokestack = 1, puddle = 1 },
		B = { candlehorn = 1, porthole = 1, ribbonray = 1, droptooth = 1 },
		A = { candlehorn = 1, porthole = 1, ribbonray = 1, droptooth = 1 },
		S = { stormtrunk = 1, stillwing = 1 },
		SS = { stormtrunk = 1, stillwing = 1 },
		devil = { overlord = 1 },
	} :: { [string]: { [string]: number } },
	great = Born.great, -- great devil -> the grimoire it brings
	devil = { beast = "overlord", rank = "SS", book = "cinderbound" }, -- the great devil that samples show, and the rank they all have
	-- Ultra Luck: always S or SS. The chance of a great devil starts at 5% and grows toward 10% with luck
	ultra = { devil = 5, devilMost = 10, ss = 20, ssMost = 32, pull = 0.5 },
	ultraSure = 15, -- a great devil comes with this many Ultra Lucks at the latest
	lucky = 2, -- Lucky Ink multiplies luck by this, for one forge
	-- points a forge adds to the Ultra Luck bar. A full bar (100) is one free Ultra Luck
	bar = { F = 0.5, E = 0.7, D = 0.9, C = 1.2, B = 1.5, A = 1.8, S = 2.1, SS = 2.5 } :: { [string]: number },
	barWild = 4, -- and beating a wild beast adds this
	barExtra = 1, -- so does a beast you already have with every star
	-- share of your power a beast adds
	power = { F = 0.25, E = 0.3, D = 0.36, C = 0.43, B = 0.52, A = 0.63, S = 0.8, SS = 1, devil = 1.35 } :: { [string]: number },
	starPieces = 12, -- a star for a beast costs this many pieces of its rank, times the star it reaches
	most = 10, -- forges at once
}

-- ───────────────────────── luck ─────────────────────────
Grind.Luck = {
	step = 0.05, -- each luck level bought with ink
	kills = 100, -- luck from kills = square root of (kills / this) percent
	rebirth = 1, -- Ultra Luck that every rebirth brings
}

-- ───────────────────────── endless levels ─────────────────────────
-- Paid with loot: five levels with pieces of each rank, 6 8 10 12 14 of them. After the last rank 7% more every time.
-- Better pieces count as well, so nobody has to go back to level 1 for scraps.
Grind.Levels = { each = 5, first = 6, more = 2, growth = 1.07 }

-- What one item from the Robux shop holds
Grind.Bought = { luckyInk = 10, ultraLuck = 1, ultraLuck5 = 5 } :: { [string]: number }

local file = script.Parent:FindFirstChild("Devils")
local devils = if file then (require :: any)(file) else nil
if devils and devils.open then
	Grind.Beast.born = Born.from(devils.list)
end

return Grind
