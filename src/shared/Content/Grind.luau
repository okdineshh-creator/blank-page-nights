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
	-- Enemies that are no match for a player leave less, or the strongest would carry a hundred full bags an hour out of
	-- level 1: everything up to `easy` times the power a round asks for, then less in step with it, never under `least`.
	easy = 4, least = 0.25,
	-- how good they are: a level's own rank, plus this for stronger enemies
	better = { light = 0, caster = 0.1, heavy = 0.35, mid = 0.6, captain = 1, wild = 1.4 } :: { [string]: number },
	-- each piece may climb one rank with this chance, and again, and again
	climb = { light = 0.18, caster = 0.2, heavy = 0.24, mid = 0.28, captain = 0.32, wild = 0.36 } :: { [string]: number },
	-- the usual rank on a level runs from F on level 1 toward S and never quite gets there
	top = 6.4, -- ranks above F it moves toward
	slow = 0.975, -- each level leaves this much of the way still to go
	bonus = 0.5, -- a full run bonus makes climbing this much more likely
	luck = 0.1, -- and so does your luck, for every 100%
	finds = 0.5, -- the boost for torn pages also brings this share of itself in loot
	step = 0.05, -- each level of More Drops, bought with ink: so much more loot from every enemy
	spread = 5, -- studs the pieces fly apart
	reach = 7, -- walk this close to pick one up
	lie = 90, -- seconds they stay on the ground
	most = 60, -- pieces on the ground at once, the oldest go first
	-- The last boss of a level leaves a Devil Emblem in this many of 100 fights, from level Beast.devilFrom on, and only if it
	-- is a match, see `easy`. The same for everybody: no luck, no skill and no pass moves it.
	devil = 2,
	devilRest = 3600, -- and after one, seconds until any boss can leave this player the next
}

-- Finds. While somebody trains in the grinding place, a piece of loot turns up now and then and goes straight into the
-- chest. How good it is depends on the best level and on the station and on nothing else: no luck and no boost. The
-- stations for Robux find better loot, so their page shows these chances before anybody pays, see Loot.foundOdds.
Grind.Find = {
	every = 60, -- seconds between two finds
	stations = { -- better: ranks above the level's own. climb: the chance for one more rank, and again, and again
		free = { better = 0, climb = 0.18 },
		robux10 = { better = 0.5, climb = 0.26 },
		robux20 = { better = 1, climb = 0.34 },
		robux30 = { better = 1.5, climb = 0.42 },
		premium = { better = 2, climb = 0.5 },
	} :: { [string]: { better: number, climb: number } },
}

-- Selling. A piece is worth this many waves of ink on the level it is from.
Grind.Price = { F = 0.11, E = 0.14, D = 0.18, C = 0.23, B = 0.29, A = 0.37, S = 0.47, SS = 0.6 } :: { [string]: number }
Grind.TrophyPrice = 6 -- times the price of its rank

-- pieces the bag holds at first, what each level bought with ink adds, and what the passes from the shop add
Grind.Bag = { base = 40, step = 5, bigBag = 50, giantBag = 150 }

-- ───────────────────────── beasts ─────────────────────────
Grind.Beast = {
	pieces = 20, -- loot for one beast, the same amount in each of its five emblems
	-- luck of an emblem by its rank, for all five sockets together: five scraps make 100%, five gems 1,350%
	quality = { F = 1, E = 1.45, D = 2.1, C = 3, B = 4.4, A = 6.4, S = 9.3, SS = 13.5 } :: { [string]: number },
	-- chance of each rank with luck 1, in percent. weight x luck ^ pull, then all together are 100% again
	odds = {
		{ rank = "F", chance = 38, pull = -1 },
		{ rank = "E", chance = 31, pull = -0.5 },
		{ rank = "D", chance = 19, pull = 0 },
		{ rank = "C", chance = 8.6, pull = 0.5 },
		{ rank = "B", chance = 2.8, pull = 1 },
		{ rank = "A", chance = 0.55, pull = 1.5 },
		{ rank = "S", chance = 0.046, pull = 2 },
		{ rank = "SS", chance = 0.004, pull = 2.3 },
	},
	-- Devils stand above SS. Their chance in percent, 1 in 10,000, is the same for everybody on every forge. Nothing that is
	-- earned or given away moves it: no emblem, no luck, no charm, no clan, no rebirth, no counter. And nothing ever promises one.
	devilChance = 0.01,
	-- Only Devil Ink does, and that is only sold for Robux: so many times the chance, for so many forges.
	devilInk = { times = 10, forges = 10 },
	-- The one way to a real chance: all five sockets hold Devil Emblems, the luck dial shows at least this much (20 = 2,000%),
	-- and Devil Ink is poured in. All three together make it this many percent, 1 in 10. Without Devil Ink five Devil Emblems
	-- change nothing, and ten forges in a row still promise nothing.
	rite = { chance = 10, luck = 20 },
	-- Devils are locked in the levels below this one. With emblems from there the chance is exactly 0, whatever luck, ink or
	-- Robux anybody has, no boss there leaves a Devil Emblem, and Devil Ink is not sold before the player has got this far.
	devilFrom = 2,
	-- The sure forge (Forge.sure): the luck dial decides the rank, the best one whose number it has reached. 1 = 100%. Up to A,
	-- five emblems of one rank make a beast of that rank, and your own luck lifts it higher. S and SS ask for both: the best
	-- emblems and a lot of luck. Lucky Ink helps by one rank or two. tests/grind says after how many hours each rank comes.
	asks = { F = 0, E = 1.15, D = 1.7, C = 2.2, B = 4, A = 6, S = 25, SS = 75 } :: { [string]: number },
	-- Emblems from the first six lands after the starter have a lower S threshold. SS and Ultra stay put.
	advancedFrom = 2,
	later = { F = 0, E = 1.15, D = 1.7, C = 1.85, B = 2.7, A = 3.9, S = 25, SS = 75 } :: { [string]: number },
	advanced = { F = 0, E = 1.15, D = 1.7, C = 1.85, B = 2.7, A = 3.9, S = 8, SS = 75 } :: { [string]: number },
	born = {} :: { [string]: { [string]: number } }, -- rank -> who comes with it, and how they share its chance. Filled below
	devils = {} :: { [string]: boolean }, -- everyone who counts as a devil. Filled below
	books = Born.books, -- devil -> the grimoire it brings
	devil = { beast = "overlord", rank = "SS", book = "cinderbound" }, -- the devil that samples show, and the loot they all ask for
	-- Ultra Luck: always S or SS. In the sure forge it is S, and SS from this luck on the dial. By chance, SS has `ss` percent and
	-- grows toward `ssMost` with luck
	ultra = { from = 15, ss = 25, ssMost = 42, pull = 0.5 },
	lucky = 2, -- Lucky Ink multiplies luck by this, for one forge
	-- points a forge adds to the Ultra Luck bar. A full bar (100) is one free Ultra Luck. Beasts beyond the usual row, see Heat,
	-- add nothing: the item that keeps the forge hot does not sell free Ultra Luck
	bar = { F = 5, E = 6, D = 7, C = 8, B = 10, A = 12, S = 14, SS = 16 } :: { [string]: number },
	barWild = 4, -- and beating a wild beast adds this
	barExtra = 5, -- so does a beast you already have with every star
	-- share of your power a beast adds. Nobody messes with a devil: fresh from the forge it wins fights that would ask for years of training
	power = { F = 0.25, E = 0.3, D = 0.36, C = 0.43, B = 0.52, A = 0.63, S = 0.8, SS = 1, devil = 25 } :: { [string]: number },
	starPieces = 12, -- a star for a beast costs this many pieces of its rank, times the star it reaches
	most = 10, -- forges at once
}

-- ───────────────────────── the five emblems ─────────────────────────
Grind.Forge = {
	sure = true, -- the same emblems and the same luck always make the same beast. false: every rank by chance, see Beast.odds
	sockets = 5, -- emblems for one beast, in a ring. A trophy is an emblem alone
	lean = 4, -- with all five of one element, beasts of that element come this many times as often on top, within their rank
	trophy = 2, -- a trophy calls so many times as loud
	link = 0.05, -- two neighbours of one element make the beast this much stronger. Five links at most
	work = 0.25, -- and working the forge by hand up to this much
	wait = 300, -- seconds the server waits for that
	level = 0.05, -- emblems only work together with others from their own level, and every level makes the beast this much stronger
}

-- The forge stays hot for so many beasts in a row, then it has to cool down for so many seconds, also while the player is
-- away. A row that was not used up is whole again after the same rest. The very first beast does not count, and grimoires,
-- skills and stars need no heat at all.
-- first: a new player's first rows rest less, so many seconds each. {} = everybody waits the whole time from the start.
-- skip: the item from the Robux shop that keeps it hot for so many hours, math.huge = forever. While it runs, so many of 100
-- forges come out as S and as SS, whatever the emblems are. It never makes a beast worse and never moves a devil.
Grind.Heat = { row = 3, rest = 2400, first = { 300, 900 } :: { number }, skip = { hours = 24, S = 4, SS = 1 } :: { [string]: number } }

-- The very first beast, right after the grimoire and the clan. Everybody has the four plain emblems for it, and it is sure:
-- the beast of your grimoire's element, no roll and no devil. All start with the same rank, so every later forge can only
-- be better.
Grind.First = {
	loot = { scrap = 4 } :: { [string]: number }, -- lies in every new player's chest
	emblems = 4, -- one piece of loot each, the fifth socket is still shut
	rank = "F",
	beast = { fire = "emberhound", water = "drownlight", earth = "cairnhorn", air = "tollwing" } :: { [string]: string },
}

-- ───────────────────────── luck ─────────────────────────
Grind.Luck = {
	step = 0.05, -- each luck level bought with ink
	kills = 100, -- luck from kills = square root of (kills / this) percent
	rebirth = { first = 100, later = 25 }, -- points for the Ultra Luck bar: the first rebirth fills it, each later one a part of it
}

-- What one item from the Robux shop holds
Grind.Bought = {
	luckyInk = { charm = "lucky", n = 10 },
	ultraLuck = { charm = "ultra", n = 1 },
	ultraLuck5 = { charm = "ultra", n = 5 },
	devilInk = { charm = "devil", n = Grind.Beast.devilInk.forges },
} :: { [string]: { charm: string, n: number } }

-- Everybody the forge knows, with their ranks. Until Content/Devils is open, the first animals stand in.
local file = script.Parent:FindFirstChild("Devils")
local new = if file then (require :: any)(file) else nil
local all = if new and new.open then new.list else {
	{ id = "emberhound", rank = "F" }, { id = "smokestack", rank = "E" }, { id = "puddle", rank = "D" },
	{ id = "amberhorn", rank = "C" }, { id = "candlehorn", rank = "B" }, { id = "overlord", rank = Born.DEVIL },
}
Grind.Beast.born = Born.from(all)
for _, one in all do
	Grind.Beast.devils[one.id] = if one.rank == Born.DEVIL then true else nil
end

return Grind
