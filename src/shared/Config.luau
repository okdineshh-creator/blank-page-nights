--!strict
-- Every number that sets the pace of the game. Change numbers here and nowhere else,
-- then run tools/test.sh: a bot plays the game and checks the milestones.

local Config = {}

Config.Version = "0.1.0"
Config.StoreName = "BlankPageNights_v1"
Config.MaxPlayers = 20 -- also set in Studio: Game Settings > Places > Max players

-- Off switches. The server also reads these from a live record, so a broken part can be
-- turned off without publishing again.
Config.Flags = {
	autoFarm = true,
	altar = true,
	vessel = true,
	boards = true,
	codes = true,
	joinRuns = false, -- turn on after a test with two real players
	autoRejoin = false, -- see docs/DECISIONS.md, not settled
	colourSplit = true,
	selfTest = true, -- only ever runs in Studio
}

Config.Power = {
	base = 100,
	perLevel = 1.07,
	rarity = { common = 1, uncommon = 1.2, rare = 1.6, epic = 2.3, legendary = 3.5, mythic = 6 } :: { [string]: number },
	bookLevel = 0.08, -- each level after the first
	bookMilestone = 0.10, -- extra at 5, 10, 15, 20
	beast = { rare = 0.4, epic = 0.5, legendary = 0.6, mythic = 0.8 } :: { [string]: number },
	beastStar = 0.2, -- each star adds this share of the beast's part
	healthPerPower = 5,
}

-- Levels are places now: 1 to 6 are the six areas, 7 and up the same areas again, stronger. See Rules/Levels.
-- The lines from max on belong to the old character levels and go away with them.
Config.Level = {
	base = 100, early = 2.7, later = 1.5, rebirth = 6,
	max = 200,
	xpFirst = 14,
	xpGrowth = 1.09,
	-- every rebirth asks for more XP: (1 + rebirths / ease) ^ climb. Steep at first and gentle later, so somebody
	-- who farms for two weeks still gets a few a day. tests/weeks shows how far that goes
	rebirthEase = 4,
	rebirthClimb = 3.1,
}

Config.Skill = { skill1 = 3, skill2 = 10 } -- level that unlocks each

-- The four spells and their ranks, bought with ink in the lobby. Rules/Skills
Config.Skills = {
	start = { basic = 1, skill1 = 0, skill2 = 0, burst = 1 } :: { [string]: number }, -- 0 = has to be learned
	price = { basic = 50, skill1 = 30, skill2 = 240, burst = 120 } :: { [string]: number }, -- ink for the first rank you buy
	growth = 1.6, -- each further rank costs this many times more
	gain = 0.1, -- and makes the spell hit this much harder
	weight = { basic = 0.5, skill1 = 0.15, skill2 = 0.2, burst = 0.15 } :: { [string]: number }, -- share of all book damage
	beast = { special = 0.3, ultimate = 0.3 }, -- share of a beast's damage
}

Config.Cast = {
	ultimate = 60,
	ultimateHitBack = 0.25, -- each basic hit takes this many seconds off
	safeAfterUltimate = 4.5, -- seconds the caster cannot be hurt after calling a beast
	dodge = 2,
	dodgeSafe = 0.35,
	reach = 70, -- farthest target
	mercy = 0.15, -- forgiveness for lag when an enemy attack lands
	early = 0.1, -- share of a wait that may be missing, because messages take time to arrive
	earlyLeast = 0.12, -- and at least these seconds. It never adds up, the next wait starts from the full one
	lead = 0.08, -- a bolt leaves the book this long after the press
	windup = 0.25, -- every other spell lands this long after the press
	beast = 0.55, -- a beast's own attack lands this long after it starts, near or far
	between = 0.3, -- shortest time between two skills
	-- three basic spells in a row: two quick ones, then a heavy one that also touches whoever stands close
	combo = { 0.75, 0.75, 1.3 }, -- share of the spell's damage
	comboWait = { 0.32, 0.32, 0.62 }, -- seconds until the next press
	comboGap = 1.1, -- wait longer than this and the count starts again
	splash = 7,
	splashShare = 0.4,
	-- a dodge this shortly before the hit is a perfect one: the next attack is stronger
	perfect = 0.25,
	perfectTime = 2.5,
	perfectBoost = 1.5,
	-- seconds after the press until an ultimate lands: a beast, a book's burst, the short one auto uses
	ultimateHit = 2.8,
	burstHit = 1.15,
	shortHit = 0.35,
	-- seconds the enemies in the run hold still for it
	ultimateHold = 4,
	burstHold = 1.9,
	shortHold = 0.6,
}

-- How long a fight lasts when your power equals the recommended power, in seconds.
Config.Fight = {
	barrier = 12,
	wave = 20,
	mid = 30,
	captain = 45,
	wild = 40,
	gap = 2, -- between rounds
	getUp = 3, -- after falling
	lesson = 9, -- a longer rest for a new player who can buy the first book level
	enemyDamage = 0.55, -- scales every enemy attack
	maxEnemies = 8,
	regen = 0.04, -- share of health back each second when not hit for 4 seconds
	-- health of a round = recommended power x seconds above x this. Found with the test bot.
	efficiency = { barrier = 1, wave = 1.4, mid = 1.7, captain = 1.6, wild = 1.6 } :: { [string]: number },
	warmUp = { 0.45, 0.55, 0.7, 0.75, 0.85 }, -- the very first rounds are shorter, before the skills open
	comfort = 0.5, -- a lost round still pays this share of what was beaten in it
	attackers = 3, -- knights that may wind up at the same moment
	edge = 6, -- studs outside the circle that still count as inside
	playerBody = 1.2, -- size of a player when an attack lands
	grace = 0.25, -- no second hit this soon after one
	bossStun = 0.3, -- bosses shake off stuns
	stagger = 1.1, -- an ultimate knocks a boss off balance this long
	roar = 2.1, -- a boss stops this long when it changes phase: it staggers, then roars
	settle = 0.6, -- after a boss attack
	-- a boss attacks once in its first phase, twice in a row in its second and three times in its third, then rests
	chain = 3,
	chainGap = 0.3,
	bossRest = 1.1,
	chainRest = 0.7, -- longer rest for each extra attack in the row
	liftEvery = 3, -- heavy hits throw knights into the air, each knight at most this often
	strollFar = 13, -- while nobody is in the circle, enemies walk up to this many studs from their post
	strollPace = 0.5, -- at this share of their speed
}

-- Recommended power inside an area = base x step. Later loops keep climbing.
Config.Steps = {
	first = 0.8, -- the easiest round of a level
	short = { 0.8, 0.9, 1.0, 1.1, 1.25, 1.6 }, -- six rounds
	long = { 1.0, 1.1, 1.25, 1.4, 1.6, 1.8, 2.0, 2.2, 2.5 }, -- nine rounds
	wild = 1.15, -- wild beast = captain's step times this
	loopHealth = 1.05, -- per round after the first pass
	loopPay = 1.035,
}

Config.Pay = {
	xp = 10, -- a wave in the first area
	ink = 10,
	xpPower = 0.7, -- a stronger area pays more: (its base / the first base) ^ this
	inkPower = 1,
	mid = 2.5, -- a mid boss pays this many waves
	captain = 6,
	wild = 5,
	barrier = 2,
	stepPower = 0.8,
	countShare = 0.25, -- a wave counts for the board if recommended >= this share of your power
}

Config.Book = {
	maxLevel = 50,
	price = 40,
	priceGrowth = 1.8,
	feed = { common = 1, uncommon = 2, rare = 5, epic = 12, legendary = 40, mythic = 100 } :: { [string]: number }, -- a double feeds the bar
	feedNeed = 10, -- times the current level
	feedSteep = 20, -- from this level on the bar also grows by feedGrowth each level
	feedGrowth = 1.25,
	lookLevels = { 5, 10, 15, 20 },
}

Config.Altar = {
	waves = 8, -- a roll costs this many waves of ink in your best area
	odds = { -- adds up to 100
		{ rarity = "common", chance = 40 },
		{ rarity = "uncommon", chance = 30 },
		{ rarity = "rare", chance = 20 },
		{ rarity = "epic", chance = 8 },
		{ rarity = "legendary", chance = 1.7 },
		{ rarity = "mythic", chance = 0.3 },
	},
	sure = { epic = 30, legendary = 100, mythic = 500 } :: { [string]: number }, -- guaranteed by this many rolls
	captainBook = 0.04, -- chance per captain fall
	captainBookSure = 30,
}

Config.Starter = { uncommon = 0.25, elements = { "fire", "water", "air", "earth" } }

-- The Endless Library
Config.Vessel = {
	pages = 20, -- torn pages to fill one vessel
	firstIsBeast = true,
	beastChance = 0.12,
	beastSure = 10, -- a beast at the latest by this many vessels
	beastWeights = { rare = 60, epic = 30, legendary = 9, mythic = 1 } :: { [string]: number },
	allyWeights = { common = 50, uncommon = 32, rare = 18 } :: { [string]: number },
	burning = 0.5, -- chance it is pulled down into the archive instead of up into the light
	taps = 8, -- taps to fill the ink
	fromCaptain = 1, -- torn pages per captain, area 2 and up
	fromWild = 3,
	fromWildFirst = 6,
	perArea = 0.25, -- each area after the second gives this much more
	perLoop = 0.1, -- and so does each loop
}

Config.Beast = { maxStar = 5, speed = 26 }
Config.Ally = { slots = 3, maxStar = 5, starShare = 0.25 } -- each star adds a quarter of the boost

Config.Rebirth = {
	inkPer = 1, -- ink multiplier = 1 + rebirths * inkPer
	damagePer = 1,
	hold = 2, -- seconds to hold the button
	perks = {
		-- at = the rebirth that gives it
		{ id = "climb", at = 1, name = "Auto-climb", text = "Auto moves you to the best area" },
		{ id = "swift", at = 2, name = "No waiting", text = "The next wave starts at once" },
		{ id = "longSleep", at = 3, name = "Long sleep", text = "Offline pay for 12 hours" },
		{ id = "fourthAlly", at = 4, name = "Fourth ally", text = "One more ally in your squad" },
		{ id = "secondBeast", at = 5, name = "Second beast", text = "Two beasts fight beside you" },
		{ id = "deepSleep", at = 6, name = "Deep sleep", text = "Offline pay is doubled" },
		{ id = "headStart", at = 8, name = "Head start", text = "Start again at level 10" },
		{ id = "pageHunter", at = 10, name = "Page hunter", text = "Twice as many torn pages" },
		{ id = "quickStudy", at = 15, name = "Quick study", text = "+50% XP" },
		{ id = "oldFriends", at = 20, name = "Old friends", text = "Allies help twice as much" },
		{ id = "calling", at = 30, name = "The calling", text = "Ultimates come back 25% sooner" },
	},
	headStart = 10,
	quickStudy = 0.5,
	calling = 0.25,
}

Config.Auto = {
	unlockCaptains = 1, -- captains beaten before the switch appears
	comfort = 1.5, -- it goes to the area where power is at least this many times the first wave's
	-- and takes a round only with this many times its recommended power. Otherwise it starts its best loop again
	need = { barrier = 0, wave = 0.85, mid = 1.05, captain = 1.25, wild = 1.15 } :: { [string]: number },
	losses = 2, -- after this many losses in a row it asks for more
	care = 1.15, -- by this factor
}

Config.Shop = {
	catchUp = 1.25, -- Catch Up aims at this many times the strength of your best area's first wave
	catchUpLeast = 5, -- and is only sold when it gives at least this many levels
	longest = 4 * 3600, -- seconds one clock can hold
	wait = 20, -- seconds a payment waits for a save that is still loading
}

Config.Offline = { share = 0.25, hours = 8, longHours = 12, minSeconds = 300 }

Config.Friends = { ink = 0.10, max = 3 }
Config.Collection = { ink = 0.01 } -- per thing seen

Config.Ranks = {
	{ name = "Rookie", rebirths = 0 },
	{ name = "Squire", rebirths = 1 },
	{ name = "Knight", rebirths = 3 },
	{ name = "High Knight", rebirths = 6 },
	{ name = "Star Knight", rebirths = 10 },
	{ name = "Crown Knight", rebirths = 20 },
	{ name = "Dawn Knight", rebirths = 30 },
	{ name = "Night Sovereign", rebirths = 45 },
	{ name = "Living Legend", rebirths = 60 },
	{ name = "Endless", rebirths = 80 },
}
Config.TopRank = "First Quill" -- the ten strongest players

Config.Boards = { writeEvery = 180, readEvery = 120, rows = 50 }
Config.Save = { every = 90, lockStale = 240 }

-- Milestones the test bot checks, in minutes of active play. Fails if off by more than the margin.
Config.Milestones = {
	margin = 0.35,
	firstMid = 2.2,
	firstCaptain = 4.2,
	area2 = 6,
	area3 = 14,
	firstRebirth = 32,
	firstBeast = 45,
}

return Config
