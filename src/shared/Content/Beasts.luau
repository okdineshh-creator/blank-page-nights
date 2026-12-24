--!strict
-- Every beast. Damage: 1 = one second of the player's normal damage.
-- An ultimate grows with rarity: uncommon 9, rare 18, epic 22, legendary 26, mythic 32. Kit/Depth cuts it into blows and
-- adds the burning ground. Specials land around 3 and never copy each other's shape inside an element.
-- wild = how the same beast fights you before it trusts you (damage there = share of your health).
return {
	{
		id = "emberhound", name = "Ember Hound", title = "Chases its own sparks", element = "fire", rarity = "uncommon", area = "paperwood",
		about = "Every paper tree here has one scorched root",
		basic = { id = "emberhound.basic", name = "Hot Bite", shape = "bolt", speed = 85, damage = 0.45, cooldown = 1.2 },
		special = { id = "emberhound.special", name = "Three Barks", shape = "fan", range = 18, angle = 70, count = 3, gap = 0.28, damage = 0.8, warn = 0.8, cooldown = 11 },
		ultimate = { id = "emberhound.ultimate", name = "Flare Leap", shape = "line", range = 26, radius = 4, damage = 9, cooldown = 45, clip = "ultimate" },
		wild = { speed = 17, reach = 16, attacks = {
			{ id = "emberhound.wild1", name = "Flare Leap", shape = "charge", range = 26, radius = 4, damage = 0.18, warn = 1.0, cooldown = 5, clip = "attack" },
			{ id = "emberhound.wild2", name = "Three Barks", shape = "fan", range = 22, angle = 80, count = 3, gap = 0.35, damage = 0.1, warn = 1.0, cooldown = 7, clip = "special" },
			{ id = "emberhound.wild3", name = "Flare Leap", shape = "burst", radius = 8, damage = 0.28, warn = 1.4, cooldown = 10, clip = "ultimate" },
		} },
	},
	{
		id = "amberhorn", name = "Amberhorn", title = "Seed in the amber", element = "earth", rarity = "rare", area = "paperwood",
		about = "Grass follows wherever it walks",
		basic = { id = "amberhorn.basic", name = "Horn Poke", shape = "bolt", speed = 70, damage = 0.55, cooldown = 1.4 },
		special = { id = "amberhorn.special", name = "Toss", shape = "burst", radius = 7, damage = 3, stun = 1.4, lift = 6, warn = 0.8, cooldown = 12 },
		ultimate = { id = "amberhorn.ultimate", name = "Flower Bed", shape = "burst", radius = 60, damage = 18, cooldown = 55 },
		wild = { speed = 14, reach = 16, attacks = {
			{ id = "amberhorn.wild1", name = "Horn Charge", shape = "charge", range = 34, radius = 5, damage = 0.2, warn = 1.1, cooldown = 5, push = 16, clip = "attack" },
			{ id = "amberhorn.wild2", name = "Root Ring", shape = "ring", count = 2, gap = 0.8, range = 40, speed = 26, radius = 3, damage = 0.17, warn = 1.1, cooldown = 7, clip = "special" },
			{ id = "amberhorn.wild3", name = "Underground", shape = "burst", radius = 13, damage = 0.32, warn = 1.8, cooldown = 11, clip = "ultimate" },
		} },
	},
	{
		id = "smokestack", name = "Smokestack", title = "House fire, small house", element = "fire", rarity = "rare", area = "kilnDeep",
		about = "A crab that rents out its furnace",
		basic = { id = "smokestack.basic", name = "Cinder", shape = "bolt", speed = 60, damage = 0.6, cooldown = 1.5 },
		special = { id = "smokestack.special", name = "Coal Lob", shape = "rain", count = 3, gap = 0.25, range = 9, radius = 6, damage = 1.1, warn = 0.8, cooldown = 12 },
		ultimate = { id = "smokestack.ultimate", name = "Open the Door", shape = "burst", radius = 60, damage = 18, cooldown = 55 },
		wild = { speed = 10, reach = 20, attacks = {
			{ id = "smokestack.wild1", name = "Coal Lob", shape = "rain", count = 5, gap = 0.3, range = 20, radius = 6, damage = 0.16, warn = 1.2, cooldown = 6, clip = "special" },
			{ id = "smokestack.wild2", name = "Claw Clap", shape = "fan", range = 16, angle = 110, damage = 0.22, warn = 1.0, cooldown = 5, clip = "attack" },
			{ id = "smokestack.wild3", name = "Glass River", shape = "line", range = 60, radius = 7, damage = 0.32, warn = 1.7, cooldown = 11, clip = "ultimate" },
		} },
	},
	{
		id = "candlehorn", name = "Candlehorn", title = "Eight small suns", element = "fire", rarity = "epic", area = "kilnDeep",
		about = "It has never once been dark",
		basic = { id = "candlehorn.basic", name = "Wax Drop", shape = "bolt", speed = 75, damage = 0.5, cooldown = 1.2 },
		special = { id = "candlehorn.special", name = "Eight Flames", shape = "bolt", count = 8, gap = 0.08, speed = 55, damage = 0.45, warn = 0.7, cooldown = 12 },
		ultimate = { id = "candlehorn.ultimate", name = "Lights Out", shape = "burst", radius = 60, damage = 22, cooldown = 60 },
		wild = { speed = 16, reach = 26, attacks = {
			{ id = "candlehorn.wild1", name = "Eight Flames", shape = "rain", count = 8, gap = 0.16, range = 26, radius = 4.5, damage = 0.13, warn = 1.0, cooldown = 6, clip = "special" },
			{ id = "candlehorn.wild2", name = "Antler Sweep", shape = "sweep", range = 22, angle = 200, time = 0.8, radius = 3, damage = 0.2, warn = 1.0, cooldown = 5, clip = "attack" },
			{ id = "candlehorn.wild3", name = "Lights Out", shape = "flood", count = 3, radius = 9, damage = 0.36, warn = 2.4, cooldown = 13, clip = "ultimate" },
		} },
	},
	{
		id = "overlord", name = "Infernal Overlord", title = "Burnt the first library", element = "fire", rarity = "mythic", rank = "DEVIL", area = "kilnDeep", fromLoop = 3,
		about = "They crowned it for the fire. The crown broke. The fire did not go out.",
		basic = { id = "overlord.basic", name = "Black Claw", shape = "bolt", speed = 90, damage = 0.95, warn = 0.5, cooldown = 1.3 },
		chain = { -- a devil goes through these one after the other instead of repeating the basic one
			{ id = "overlord.claw", fx = "overlord.basic", name = "Black Claw", shape = "bolt", speed = 90, damage = 0.95, warn = 0.5, cooldown = 1.3 },
			{ id = "overlord.wingstorm", name = "Wings of Ash", shape = "fan", range = 40, angle = 110, damage = 1.25, push = 10, warn = 0.68, cooldown = 2, clip = "wingstorm" },
			{ id = "overlord.furnace", name = "Furnace", shape = "line", range = 46, radius = 6, damage = 1.6, warn = 0.7, cooldown = 2.4, clip = "furnace" },
			{ id = "overlord.crownfall", name = "Falling Crown", shape = "rain", count = 5, gap = 0.14, range = 13, radius = 6, damage = 0.5, warn = 0.86, cooldown = 2.4, clip = "crownfall" },
		},
		special = { id = "overlord.special", name = "Crown of Cinders", shape = "burst", radius = 12, count = 2, gap = 0.7, damage = 2.6, stun = 1.2, warn = 0.8, cooldown = 11 },
		ultimate = { id = "overlord.ultimate", name = "Burn the Page", shape = "burst", radius = 60, damage = 45, cooldown = 75, clip = "ultimate" },
		wild = { speed = 13, reach = 24, attacks = {
			{ id = "overlord.wild1", name = "Crown", shape = "burst", radius = 12, count = 2, gap = 0.8, damage = 0.18, warn = 1.1, cooldown = 6, clip = "special" },
			{ id = "overlord.wild2", name = "Black Claw", shape = "fan", range = 24, angle = 140, damage = 0.22, warn = 0.95, cooldown = 5, clip = "attack" },
			{ id = "overlord.wild3", name = "Burn the Page", shape = "burst", radius = 20, count = 2, gap = 1.4, damage = 0.3, warn = 2.0, cooldown = 13, clip = "ultimate", linger = { radius = 12, time = 8, gap = 0.75, damage = 0.05 } },
		} },
	},
	{
		id = "puddle", name = "Puddle", title = "The sea, carried", element = "water", rarity = "rare", area = "saltstair",
		about = "Swims in the only water it trusts",
		basic = { id = "puddle.basic", name = "Spout", shape = "bolt", speed = 65, damage = 0.55, cooldown = 1.4 },
		special = { id = "puddle.special", name = "Bubble Trap", shape = "burst", radius = 6, damage = 2.6, stun = 2.2, lift = 4.5, warn = 0.8, cooldown = 12 },
		ultimate = { id = "puddle.ultimate", name = "The Whole Sea", shape = "burst", radius = 60, damage = 18, cooldown = 55 },
		wild = { speed = 12, reach = 22, attacks = {
			{ id = "puddle.wild1", name = "Bubble Trap", shape = "rain", count = 4, gap = 0.4, range = 14, radius = 6, damage = 0.15, stun = 0.6, warn = 1.2, cooldown = 6, clip = "special" },
			{ id = "puddle.wild2", name = "Tail Splash", shape = "fan", range = 26, angle = 100, damage = 0.2, push = 16, warn = 1.0, cooldown = 5, clip = "attack" },
			{ id = "puddle.wild3", name = "Breach", shape = "burst", radius = 16, damage = 0.36, warn = 1.9, cooldown = 12, clip = "ultimate" },
		} },
	},
	{
		id = "porthole", name = "Porthole", title = "Eight arms, one helmet", element = "water", rarity = "epic", area = "saltstair",
		about = "Keeps a whole tide behind the glass",
		basic = { id = "porthole.basic", name = "Arm Slap", shape = "bolt", speed = 80, damage = 0.45, cooldown = 1.1 },
		special = { id = "porthole.special", name = "Whirl", shape = "zone", radius = 15, time = 2, gap = 0.5, damage = 0.8, push = -9, warn = 0.8, cooldown = 13 },
		ultimate = { id = "porthole.ultimate", name = "Tipped Helmet", shape = "burst", radius = 60, damage = 22, cooldown = 60 },
		wild = { speed = 11, reach = 24, attacks = {
			{ id = "porthole.wild1", name = "Whirl", shape = "zone", radius = 14, time = 2.4, gap = 0.5, damage = 0.07, push = -8, warn = 1.1, cooldown = 7, clip = "special" },
			{ id = "porthole.wild2", name = "Three Slams", shape = "line", range = 40, radius = 4, count = 3, gap = 0.5, damage = 0.16, warn = 1.0, cooldown = 6, clip = "attack" },
			{ id = "porthole.wild3", name = "High Water", shape = "flood", count = 4, radius = 8, damage = 0.36, warn = 2.4, cooldown = 13, clip = "ultimate" },
		} },
	},
	{
		id = "ribbonray", name = "Ribbonray", title = "Flies on your string", element = "air", rarity = "epic", area = "kiteReach",
		about = "Half kite, half fish, all weather",
		basic = { id = "ribbonray.basic", name = "Air Cut", shape = "bolt", speed = 95, damage = 0.45, cooldown = 1.1 },
		special = { id = "ribbonray.special", name = "Tail Sweep", shape = "ring", range = 24, speed = 60, radius = 4, damage = 2.8, push = 14, warn = 0.8, cooldown = 11 },
		ultimate = { id = "ribbonray.ultimate", name = "Above the Clouds", shape = "burst", radius = 60, damage = 22, cooldown = 60 },
		wild = { speed = 18, reach = 28, attacks = {
			{ id = "ribbonray.wild1", name = "Tail Sweep", shape = "sweep", range = 32, angle = 300, time = 1.1, radius = 3, damage = 0.2, warn = 1.0, cooldown = 6, clip = "special" },
			{ id = "ribbonray.wild2", name = "Low Pass", shape = "charge", range = 50, radius = 5, count = 2, gap = 0.8, damage = 0.18, warn = 0.95, cooldown = 5.5, clip = "attack" },
			{ id = "ribbonray.wild3", name = "Long Dive", shape = "line", range = 60, radius = 9, damage = 0.36, warn = 1.7, cooldown = 11, clip = "ultimate" },
		} },
	},
	{
		id = "stormtrunk", name = "Stormtrunk", title = "Weather with a memory", element = "storm", rarity = "legendary", area = "kiteReach",
		about = "Rains on whoever it misses",
		basic = { id = "stormtrunk.basic", name = "Static", shape = "chain", count = 2, range = 16, damage = 0.45, cooldown = 1.5 },
		special = { id = "stormtrunk.special", name = "Spark Stomp", shape = "chain", count = 7, range = 24, damage = 1.4, stun = 0.8, warn = 0.8, cooldown = 13 },
		ultimate = { id = "stormtrunk.ultimate", name = "Pick Up, Put Down", shape = "burst", radius = 60, damage = 26, cooldown = 70 },
		wild = { speed = 10, reach = 22, attacks = {
			{ id = "stormtrunk.wild1", name = "Spark Stomp", shape = "ring", count = 3, gap = 0.7, range = 44, speed = 30, radius = 3, damage = 0.16, warn = 1.0, cooldown = 6, clip = "special" },
			{ id = "stormtrunk.wild2", name = "Trunk Twister", shape = "zone", radius = 10, time = 2.6, gap = 0.5, damage = 0.08, push = -10, warn = 1.0, cooldown = 7, clip = "attack" },
			{ id = "stormtrunk.wild3", name = "Big Bolt", shape = "rain", count = 10, gap = 0.2, range = 36, radius = 6, damage = 0.18, warn = 1.0, cooldown = 11, clip = "ultimate" },
		} },
	},
	{
		id = "stillwing", name = "Stillwing", title = "Never meets its reflection", element = "frost", rarity = "legendary", area = "mirrorwinter",
		about = "Brings its own lake",
		basic = { id = "stillwing.basic", name = "Cold Feather", shape = "bolt", speed = 85, damage = 0.55, cooldown = 1.2 },
		special = { id = "stillwing.special", name = "Feather Fan", shape = "fan", range = 36, angle = 90, count = 2, gap = 0.7, damage = 1.7, slow = 0.6, warn = 0.7, cooldown = 12 },
		ultimate = { id = "stillwing.ultimate", name = "Black Reflection", shape = "burst", radius = 60, damage = 26, cooldown = 70 },
		wild = { speed = 14, reach = 28, attacks = {
			{ id = "stillwing.wild1", name = "Feather Fan", shape = "fan", range = 44, angle = 90, count = 2, gap = 0.8, damage = 0.17, warn = 1.0, cooldown = 6, clip = "special" },
			{ id = "stillwing.wild2", name = "Skim", shape = "charge", range = 50, radius = 4, damage = 0.2, warn = 0.9, cooldown = 5, clip = "attack" },
			{ id = "stillwing.wild3", name = "Black Reflection", shape = "burst", radius = 17, damage = 0.4, warn = 1.8, cooldown = 12, clip = "ultimate" },
		} },
	},
	{
		id = "droptooth", name = "Droptooth", title = "Hangs from nothing", element = "frost", rarity = "epic", area = "mirrorwinter",
		about = "Sleeps upside down, wakes up worse",
		basic = { id = "droptooth.basic", name = "Ice Tooth", shape = "bolt", speed = 90, damage = 0.45, cooldown = 1.1 },
		special = { id = "droptooth.special", name = "Icicle Row", shape = "line", range = 40, radius = 5, damage = 2.6, stun = 1.2, warn = 0.8, cooldown = 12 },
		ultimate = { id = "droptooth.ultimate", name = "Falling Ceiling", shape = "burst", radius = 60, damage = 22, cooldown = 60 },
		wild = { speed = 15, reach = 26, attacks = {
			{ id = "droptooth.wild1", name = "Icicle Row", shape = "line", range = 50, radius = 4, count = 2, gap = 0.5, damage = 0.18, stun = 0.4, warn = 1.0, cooldown = 5.5, clip = "special" },
			{ id = "droptooth.wild2", name = "Wing Beat", shape = "fan", range = 30, angle = 110, damage = 0.18, push = 14, warn = 0.95, cooldown = 6, clip = "attack" },
			{ id = "droptooth.wild3", name = "Falling Ceiling", shape = "rain", count = 14, gap = 0.12, range = 40, radius = 5, damage = 0.17, warn = 1.1, cooldown = 11, clip = "ultimate" },
		} },
	},
}
