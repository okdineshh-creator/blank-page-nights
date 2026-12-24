--!strict
-- Four spells per kind of magic: basic, skill1, skill2, and burst (the ultimate when you have no beast).
-- Damage: 1 = one second of normal damage. Basic about 0.32 every 0.45 s, skill1 about 1, skill2 about 1.6, burst 12.
return {
	fire = {
		basic = { id = "fire.basic", name = "Ember", shape = "bolt", speed = 90, damage = 0.32, cooldown = 0.45 },
		skill1 = { id = "fire.skill1", name = "Flare", shape = "burst", radius = 9, damage = 1.0, cooldown = 6 },
		skill2 = { id = "fire.skill2", name = "Fire Wheel", shape = "orbit", radius = 14, time = 2.4, gap = 0.4, damage = 0.28, cooldown = 10 },
		burst = { id = "fire.burst", name = "Wildfire", shape = "burst", radius = 45, damage = 12, cooldown = 60 },
	},
	water = {
		basic = { id = "water.basic", name = "Droplet", shape = "bolt", speed = 85, damage = 0.32, cooldown = 0.45 },
		skill1 = { id = "water.skill1", name = "Long Wave", shape = "line", range = 44, radius = 7, damage = 1.0, push = 8, cooldown = 6 },
		skill2 = { id = "water.skill2", name = "Whirlpool", shape = "zone", radius = 13, time = 2.4, gap = 0.4, damage = 0.28, push = -5, cooldown = 10 },
		burst = { id = "water.burst", name = "High Water", shape = "burst", radius = 45, damage = 12, cooldown = 60 },
	},
	air = {
		basic = { id = "air.basic", name = "Cutter", shape = "bolt", speed = 110, damage = 0.32, cooldown = 0.45 },
		skill1 = { id = "air.skill1", name = "Gust", shape = "fan", range = 32, angle = 80, damage = 1.0, push = 12, cooldown = 6 },
		skill2 = { id = "air.skill2", name = "Twister", shape = "sweep", range = 36, angle = 360, time = 1.2, radius = 5, damage = 1.6, cooldown = 10 },
		burst = { id = "air.burst", name = "Big Gale", shape = "burst", radius = 45, damage = 12, cooldown = 60 },
	},
	earth = {
		basic = { id = "earth.basic", name = "Pebble", shape = "bolt", speed = 80, damage = 0.32, cooldown = 0.45 },
		skill1 = { id = "earth.skill1", name = "Stone Teeth", shape = "line", range = 40, radius = 5, damage = 1.0, stun = 0.5, cooldown = 6 },
		skill2 = { id = "earth.skill2", name = "Boulder Rain", shape = "rain", count = 6, gap = 0.15, range = 14, radius = 7, damage = 0.45, cooldown = 10 },
		burst = { id = "earth.burst", name = "Landslide", shape = "burst", radius = 45, damage = 12, cooldown = 60 },
	},
	sound = {
		basic = { id = "sound.basic", name = "Note", shape = "bolt", speed = 100, damage = 0.32, cooldown = 0.45 },
		skill1 = { id = "sound.skill1", name = "Echo", shape = "ring", range = 28, speed = 60, radius = 4, damage = 1.0, cooldown = 6 },
		skill2 = { id = "sound.skill2", name = "Chorus", shape = "chain", count = 7, range = 22, damage = 1.3, cooldown = 10 },
		burst = { id = "sound.burst", name = "Great Bell", shape = "burst", radius = 45, damage = 12, cooldown = 60 },
	},
	paper = {
		basic = { id = "paper.basic", name = "Paper Dart", shape = "bolt", speed = 105, damage = 0.32, cooldown = 0.45 },
		skill1 = { id = "paper.skill1", name = "Crane Flock", shape = "bolt", count = 6, gap = 0.07, speed = 60, damage = 0.4, cooldown = 6 },
		skill2 = { id = "paper.skill2", name = "Paper Storm", shape = "orbit", radius = 15, time = 2.4, gap = 0.3, damage = 0.22, cooldown = 10 },
		burst = { id = "paper.burst", name = "Thousand Cranes", shape = "burst", radius = 45, damage = 12, cooldown = 60 },
	},
	glass = {
		basic = { id = "glass.basic", name = "Shard", shape = "bolt", speed = 100, damage = 0.32, cooldown = 0.45 },
		skill1 = { id = "glass.skill1", name = "Glass Fan", shape = "fan", range = 30, angle = 70, damage = 1.1, cooldown = 6 },
		skill2 = { id = "glass.skill2", name = "Molten Pool", shape = "zone", radius = 12, time = 3, gap = 0.5, damage = 0.3, slow = 0.6, cooldown = 10 },
		burst = { id = "glass.burst", name = "Shatterfall", shape = "burst", radius = 45, damage = 12, cooldown = 60 },
	},
	storm = {
		basic = { id = "storm.basic", name = "Spark", shape = "bolt", speed = 130, damage = 0.32, cooldown = 0.45 },
		skill1 = { id = "storm.skill1", name = "Fork", shape = "chain", count = 5, range = 20, damage = 0.9, cooldown = 6 },
		skill2 = { id = "storm.skill2", name = "Thunder Rain", shape = "rain", count = 8, gap = 0.12, range = 18, radius = 6, damage = 0.42, cooldown = 10 },
		burst = { id = "storm.burst", name = "Kite Storm", shape = "burst", radius = 45, damage = 12, cooldown = 60 },
	},
	frost = {
		basic = { id = "frost.basic", name = "Icicle", shape = "bolt", speed = 100, damage = 0.32, cooldown = 0.45 },
		skill1 = { id = "frost.skill1", name = "Cold Ring", shape = "ring", range = 26, speed = 50, radius = 4, damage = 1.0, slow = 0.5, cooldown = 6 },
		skill2 = { id = "frost.skill2", name = "Hail", shape = "rain", count = 10, gap = 0.1, range = 18, radius = 5, damage = 0.36, slow = 0.7, cooldown = 10 },
		burst = { id = "frost.burst", name = "White Out", shape = "burst", radius = 45, damage = 12, cooldown = 60 },
	},
	ink = {
		basic = { id = "ink.basic", name = "Inkdrop", shape = "bolt", speed = 95, damage = 0.32, cooldown = 0.45 },
		skill1 = { id = "ink.skill1", name = "Blot", shape = "burst", radius = 11, damage = 1.1, slow = 0.5, cooldown = 6 },
		skill2 = { id = "ink.skill2", name = "Strike Through", shape = "sweep", range = 40, angle = 180, time = 0.7, radius = 5, damage = 1.8, cooldown = 10 },
		burst = { id = "ink.burst", name = "Blank Page", shape = "burst", radius = 45, damage = 14, cooldown = 60 },
	},
}
