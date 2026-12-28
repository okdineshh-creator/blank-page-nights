--!strict
-- Every number that sets the pace of the game. Change numbers here and nowhere else,
-- then run tools/test.sh: a bot plays the game and checks the milestones.

local Config = {}

Config.Version = "0.18.2"
Config.StoreName = "BlankPageNights_v1"
Config.MaxPlayers = 10 -- target only. Creator Hub enforces the start place's Maximum Visitor Count.

-- Off switches. The server also reads these from a live record, so a broken part can be
-- turned off without publishing again.
Config.Flags = {
	autoFarm = true,
	altar = true,
	vessel = true,
	boards = true,
	codes = true,
	opening = true, -- the start of a new player: a protected practice fight, then the first beast before the first barrier
	joinRuns = false, -- turn on after a test with two real players
	autoRejoin = false, -- idle players on auto-farm would move to a fresh server before Roblox's 20 minutes are over. Off: offline pay does it
	colourSplit = true,
	donate = true, -- the button to give Robux for nothing in return
	blocks = false, -- stone blocks on the walls, until Roblox has repaired its pictures. Off: plain stone
	selfTest = true, -- only ever runs in Studio
}

Config.World = {
	colour = 80, -- saved starting value, also used by progress tracking
	painted = 30, -- percent of scenery in full colour before the first win
}

Config.Power = {
	base = 1000, -- the trained part of a new player's power, and of everybody's right after a rebirth
	rarity = { common = 1, uncommon = 1.2, rare = 1.6, epic = 2.3, legendary = 3.5, mythic = 6 } :: { [string]: number },
	bookLevel = 0.08, -- each level after the first
	bookMilestone = 0.10, -- extra at 5, 10, 15, 20
	beast = { uncommon = 0.3, rare = 0.4, epic = 0.5, legendary = 0.6, mythic = 0.8 } :: { [string]: number },
	healthPerPower = 5,
}

-- Levels are places: 1 to 6 are the six areas, 7 and up the same areas again, stronger. See Rules/Levels.
Config.Level = {
	asks = { 1000, 22000, 110000, 550000, 2.3e6, 8.5e6, 2.5e7 }, -- recommended power of the first wave, level by level
	later = 2, -- after the last of these every level asks for this many times more
	rebirth = 6, -- levels for each rebirth
}


-- The four spells and their ranks, bought with ink in the lobby. Rules/Skills
Config.Skills = {
	start = { basic = 1, skill1 = 0, skill2 = 0, burst = 1 } :: { [string]: number }, -- 0 = has to be learned
	price = { basic = 50, skill1 = 30, skill2 = 240, burst = 120 } :: { [string]: number }, -- ink for the first rank you buy
	growth = 1.6, -- each further rank costs this many times more
	gain = 0.1, -- and makes the spell hit this much harder
	weight = { basic = 0.5, skill1 = 0.15, skill2 = 0.2, burst = 0.15 } :: { [string]: number }, -- share of all book damage
	beast = { special = 0.3, ultimate = 0.3 }, -- share of a beast's damage
}

-- How long an ultimate lasts, when it hits and what it leaves burning is in Kit/Depth.
Config.Cast = {
	ultimateHitBack = 0.25, -- each basic hit takes this many seconds off
	burnGap = 0.75, -- burning ground hurts once every so many seconds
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
}

-- How long a fight lasts when your power equals the recommended power, in seconds.
Config.Fight = {
	wave = 20,
	mid = 30,
	captain = 45,
	wild = 40,
	getUp = 3, -- after falling, before the lobby
	back = 25, -- seconds after a won round until the same enemies return
	breath = 0.2, -- share of health a won round gives back
	burst = 0.35, -- from the last enemy of a round to the burst of the barrier behind it: the last blow, a breath, the burst
	onward = 0.8, -- from the last barrier of a level to the next level
	-- a wave of few enemies: each of them hits as hard as `of` / their number, at most `most` times, and is `size` bigger for
	-- every one that is missing
	few = { of = 5, most = 2.4, size = 0.11 },
	enemyDamage = 0.9, -- scales the attacks of knights and animals
	maxEnemies = 8,
	regen = 0.04, -- share of health back each second when not hit for 4 seconds
	-- health of a round = recommended power x seconds above x this. Found with the test bot.
	efficiency = { wave = 1.1, mid = 1.7, captain = 1.6, wild = 1.6 } :: { [string]: number },
	warmUp = { 0.55, 0.8, 0.85, 1, 0.9, 0.95, 1, 1 }, -- the very first rounds are shorter, before the skills open
	attackers = 3, -- knights that may wind up at the same moment
	dread = { reach = 14, every = 4, time = 0.8 }, -- near a devil smaller enemies step back this often and this long
	animalHealth = 1.8, -- an animal among the knights, a plain knight has 1
	animalDamage = 0.55, -- share of what the attacks of the wild boss do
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
	-- between two attacks nobody waits in place: they circle the player at this share of their speed, and turn round
	-- about this often. A boss prowls.
	circle = { pace = 0.45, boss = 0.3, change = 1.8 },
	hop = 0.4, -- after its own attack a light enemy springs back this long
	rush = { from = 9, pace = 1.9, time = 0.55, every = 3 }, -- from this far beyond its reach it storms in now and then
	-- small ones that pour in from the edge while a wave is fought, see Content/Swarm. From the second wave of the game on.
	-- most = alive at once, by level. phase = how many come when a boss changes its phase
	swarm = { wait = 1.5, every = 4, few = { 3, 4, 5, 6, 7, 8 }, most = { 5, 8, 10, 12, 14, 16 }, phase = 6, dash = 5, dashTime = 0.35, ink = 0.005 },
	strollFar = 13, -- while nobody is in the circle, enemies walk up to this many studs from their post
	strollPace = 0.5, -- at this share of their speed
}

-- Bosses strike in rows of attacks, see Systems/Bosses. The damage of a boss row is the share of health it takes from a player
-- with the recommended power. Lists go by phase, and every boss ends with the last number.
Config.Boss = {
	tempo = { 1, 0.9, 0.8 }, -- how long its marks are seen, compared with what the attack says
	again = 0.72, -- the same attack once more, aimed anew
	least = 0.75, -- but never shorter than this, a thumb needs its time
	between = { 0.4, 0.3, 0.2 }, -- seconds between two attacks of a row
	settle = 0.25, -- after the last one
	rest = { 1.3, 1, 0.7 }, -- before the next row
	open = 2.2, openHits = 1.5, openUltimate = 2.5, -- out of breath for this long after a row with a !, and hits count so many times
	ultimate = { mid = 0.34, captain = 0.25 }, -- but one ultimate never takes more of its health than this at the recommended power
	chase = 1.4, -- it runs after a player out of reach for this long, then does something else
	hurry = 2.2, stalk = 1.5, -- so many times its speed while it runs, and between two rows
	leap = 0.5, -- a jump takes this long
	beside = 35, -- degrees between the player and the nearer edge of the first opening in a ring
	look = 0.25, run = 22, -- it judges where a player runs to by the last moment, and by this many studs a second at most
}

-- The very first fight, right after the choice of a grimoire. It is always won, and three times the world slows down until the
-- player has pressed one button: attack, dash, ultimate. See Systems/Lessons. Health counts in seconds of the player's own magic.
Config.Opening = {
	-- the first two show attack and dash. rest: seconds before they strike, most: after this long the dash waits for the next ones
	first = { knights = { ringer = 2 } :: { [string]: number }, health = 7.8, far = 13 :: number?, attackers = 1, rest = 2.6, most = 12 },
	-- the next ones are for the ultimate, which comes after `rest` seconds of fighting and sweeps them all away
	crowd = { knights = { ringer = 4, belfryGuard = 1 } :: { [string]: number }, health = 26, far = nil :: number?, attackers = 2, rest = 8.5, most = 0 },
	power = 800, -- how hard they hit: each blow costs a new player about a twelfth
	from = 24, -- studs from the middle of the circle where the player stands
	meet = 2.6, breath = 1.35, -- seconds before the first lesson, and between the two groups
	slow = 0.13, patience = 7.5, -- how fast the world runs while it waits for a button, and after how long the game presses it
	notice = 0.7, still = 0.15, close = 3, -- the dash is shown so long before a blow lands this close, and here the blow stands still
	alone = 1, -- after the first spell the grimoire goes on by itself
	charge = 45, -- the ultimate is ready when its lesson comes, not before this
	spare = 0.35, least = 0.35, -- enemies that are still needed keep this share of their health, and so does the player, always
	storm = 3, -- seconds after the ultimate whoever is left falls too
	most = 100, after = 2, -- it never lasts longer than this, and the last blow can be seen for this long
}

-- Recommended power inside a level: three waves, a boss, three waves, the captain. A new player has about 1,700 with the
-- first beast: enough for the first wave and not for the second one. From there on every round has to be earned in the
-- lobby, and a captain stands right before the first wave of the next level.
Config.Steps = {
	first = { 1, 4, 5, 7, 9, 11, 14, 19 }, -- level 1, times its first wave
	rise = { 0, 0.13, 0.26, 0.42, 0.52, 0.64, 0.78, 0.95 }, -- the others: how far on the way to where the next level begins
	wild = 1.15, -- a wild beast asks for this many times what the boss asks for whose place it takes
}

-- The gold line leads to the hill until a player has this many times what the next new round asks for: in level 1, and later
Config.Ready = { first = 1.2, later = 2 }

-- Enemies have a fixed strength: weak players have to grow, strong ones feel that they have grown. Rules/Adapt
Config.Adapt = {
	fall = 0.05, floor = 0.8, -- every fall in the same round takes this much off, down to this share
}

-- The speed run of a player who is far ahead, see Rules/Race
Config.Race = {
	ahead = 4, -- so many times as strong as the next round asks for: from here on nobody waits at a wall
	flight = 0.24, -- a blow needs at most this many seconds to get there
	enter = 0.2, -- enemies and bosses are there this fast
	open = 0.15, -- from the last enemy of a round to the next round: the barrier bursts in that time
	onward = 0.2, -- from the last barrier of a level into the next level
	show = 1.4, -- a boss that you have not beaten yet may show itself for this long
	speed = 84, -- studs a second between two circles, a player walks 20
	wish = 1.5, -- a button pressed while you dash is remembered this long
	outlive = 3, -- an ultimate has its whole scene while the enemies have more health left than so many times your power
	pay = 0.15, -- a round won in the race takes a seventh of the time and pays this share of its power and ink. Loot falls as always
}

Config.Start = { x = 0, z = 42 } -- where a run begins, in front of the first wall

Config.Pay = {
	power = 0.04, -- a won wave gives this share of its recommended power. The rest is earned on the hill
	ink = 7, -- a wave in level 1
	inkEarly = 2.7, inkLater = 1.5, -- times more for every level up to the first rebirth, and for every one after it
	mid = 2, -- a mid boss pays this many waves
	captain = 4,
	wild = 3,
	back = 3, -- after a rebirth power comes so many times as fast until the old power is there again
	born = 0.35, -- and with every rebirth faster still: (1 + rebirths) ^ this
	far = 6, -- above this level a wave gives far / level of that share: the climb never ends, it only takes longer
	deep = 200, -- above this level the climb slows down once more, see Economy.far. A day and a night of farming get here
	last = 450, -- above this level it slows down for good. Who keeps their power through rebirths would be at the end of all numbers in two days
	pace = 0.035, -- waves worth of pay a fighting player wins per second, for gifts and the bond
}

-- Every new wave in one run adds to it. It is lost when the run ends.
Config.Bonus = { step = 0.04, most = 1 }

Config.Book = {
	maxLevel = 1000, -- far beyond what anybody reaches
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
	beastWeights = { uncommon = 60, rare = 60, epic = 30, legendary = 9, mythic = 1 } :: { [string]: number },
	allyWeights = { common = 50, uncommon = 32, rare = 18 } :: { [string]: number },
	burning = 0.5, -- chance it is pulled down into the archive instead of up into the light
	taps = 8, -- taps to fill the ink
	fromCaptain = 1, -- torn pages per captain, area 2 and up
	fromWild = 3,
	fromWildFirst = 6,
	perLevel = 0.1, -- each level after the second gives this much more
	perLevelMost = 4, -- up to this many times as much
}

Config.Beast = { maxStar = 4, speed = 26 }

-- Animals that run with the knights of an area. Its big wild beasts stand in the area's own file.
Config.Animals = {
	chimewick = { "amberhorn" },
	paperwood = { "emberhound", "amberhorn" },
	kilnDeep = { "candlehorn", "emberhound", "smokestack" },
	saltstair = { "puddle" },
	kiteReach = { "amberhorn", "emberhound" },
	mirrorwinter = { "puddle", "candlehorn" },
} :: { [string]: { string } }

-- The bond with your beast. Its star is the stage: 0 none, then marks, half armour, full armour, united. need = points for
-- the next stage: a wave won together gives 1, a boss `boss`, training as many as the waves it is worth.
Config.Bond = {
	names = { "Marked", "Half armour", "Full armour", "United" },
	need = { 60, 450, 1750, 7750 }, -- about 5 minutes, 40 minutes, 3 hours and 13 hours of fighting in all
	boss = 3,
	strength = { [0] = 1, 1.15, 1.35, 1.6, 2 } :: { [number]: number },
}
Config.Ally = { slots = 3, maxStar = 5, starShare = 0.25 } -- each star adds a quarter of the boost

Config.Rebirth = {
	inkPer = 1, -- ink multiplier = 1 + rebirths * inkPer
	damagePer = 1,
	hold = 2, -- seconds to hold the button
	perks = {
		-- at = the rebirth that gives it
		{ id = "climb", at = 1, name = "Auto-climb", text = "Auto-farm picks your best level" },
		{ id = "swift", at = 2, name = "Swift", text = "Enemies return in 10 seconds" },
		{ id = "longSleep", at = 3, name = "Long sleep", text = "Offline pay for 12 hours" },
		{ id = "fourthAlly", at = 4, name = "Fourth ally", text = "One more ally in your squad" },
		{ id = "secondBeast", at = 5, name = "Second beast", text = "Two beasts fight beside you" },
		{ id = "deepSleep", at = 6, name = "Deep sleep", text = "Offline pay is doubled" },
		{ id = "headStart", at = 8, name = "Head start", text = "Start again with three times the power" },
		{ id = "pageHunter", at = 10, name = "Page hunter", text = "Twice as many torn pages" },
		{ id = "quickStudy", at = 15, name = "Quick study", text = "+50% power from every fight" },
		{ id = "oldFriends", at = 20, name = "Old friends", text = "Allies help twice as much" },
		{ id = "calling", at = 30, name = "The calling", text = "Ultimates come back 25% sooner" },
	},
	headStart = 3,
	quickStudy = 0.5,
	calling = 0.25,
	swift = 10, -- seconds until enemies return with the perk Swift
}

-- Your grimoire and beast fight by themselves. Auto-farm also breaks walls, uses the ultimate and goes home.
Config.Auto = {
	slow = 1.25, -- left alone, the first spell comes this many times slower than when you hold the button
	late = 0.6, -- and a skill this many seconds after it is ready
	yours = 1.4, -- after you press a button, that side waits this many seconds for you
	unlockCaptains = 1, -- captains beaten before the auto-farm switch appears
	rejoin = 18 * 60, -- idle seconds before the player is sent into a fresh server, see Systems/Stay
	-- auto-farm takes a round only with this many times its recommended power
	need = { wave = 1.7, mid = 2.1, captain = 2.7, wild = 2.1 } :: { [string]: number }, -- it does not dodge
	care = 1.15, -- after a fall it asks for this many times more
	careMost = 3,
	calm = 0.98, -- and a little less again after every won round
	look = 3.5, -- seconds at a wall, to pick things up
	walk = 5, -- seconds from circle to circle, only used to compare levels
	home = 6, -- seconds you stand still in the lobby before it sets out again
	train = 90, -- and while the next new round is too much for it: so long it trains on the hill first
}

Config.Shop = {
	catchUp = 1.25, -- Catch Up aims at this many times the strength of your best level's first wave
	catchUpLeast = 1.5, -- and is only sold when it makes your power at least this many times bigger
	longest = 4 * 3600, -- seconds one clock can hold
	wait = 20, -- seconds a payment waits for a save that is still loading
}

Config.Offline = { share = 0.25, hours = 8, longHours = 12, minSeconds = 300 }

Config.Friends = { each = 0.10, max = 3 } -- every friend in the same server gives this much more ink, power gained and loot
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

-- Donations, see Rules/Donate. The products are found by their names in Creator Hub: "Donation 50" costs 50 Robux.
Config.Donate = {
	amounts = { 5, 10, 20, 30, 50, 80, 100 }, -- the buttons, in Robux
	least = 5, most = 10000, -- what can be typed
	near = 100, -- so far it looks for another amount if the typed one does not work
	windows = 4, -- up to so many payments for one wish
	pause = 1.5, -- seconds between two of Roblox's payment windows
	look = 300, -- seconds until the game looks for new products again
	full = 0.8, -- whoever paid at least this share of the price is counted with all of it
}

-- The leaderboards. Every server turns its lists at the same moment, on the full five minutes of Roblox's clock.
Config.Boards = {
	every = 300, -- seconds from one list to the next
	early = 25, -- so many seconds before that everybody's scores are written down
	mine = 30, -- how often you hear your own newest score in between
	rows = 50, pages = 5, -- a page is 100 players: we know the place of the best 500
}
Config.Save = { every = 90, lockStale = 240 }

-- Milestones the test bot checks, in minutes of active play. Fails if off by more than the margin.
Config.Milestones = {
	margin = 0.35,
	firstBeast = 1.5,
	wave1 = 2, -- a sure win
	wave2 = 6, -- the first one that asks for the hill
	wave3 = 8,
	firstMid = 11,
	firstCaptain = 21,
	level2 = 21,
	level3 = 33,
	firstRebirth = 62,
}

return Config
