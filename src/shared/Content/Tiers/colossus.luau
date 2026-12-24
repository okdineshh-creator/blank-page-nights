--!strict
-- Infernal Colossus, a Legendary beast that follows players home after boss fights. See init.luau beside this file.
return {
	open = false,
	id = "colossus", name = "Infernal Colossus", title = "The chains were never enough", element = "earth", tier = "legendary", area = "kilnDeep",
	about = "Every step shakes the ground. Nobody has seen it run yet",
	basic = { id = "colossus.basic", name = "Iron Fist", shape = "bolt", speed = 70, damage = 0.85, cooldown = 1.6 },
	special = { id = "colossus.special", name = "Chain Quake", shape = "burst", radius = 14, count = 2, gap = 0.6, damage = 2, stun = 0.8, warn = 1.0, cooldown = 13, clip = "special" },
	ultimate = { id = "colossus.ultimate", name = "The Mountain Roars", shape = "burst", radius = 60, damage = 28, cooldown = 70, clip = "ultimate" },
	wild = { speed = 12, reach = 20, attacks = {
		{ id = "colossus.wild1", name = "Iron Fist", shape = "burst", radius = 8, range = 24, damage = 0.24, warn = 1.1, cooldown = 5, clip = "attack" },
		{ id = "colossus.wild2", name = "Chain Quake", shape = "burst", radius = 14, count = 2, gap = 0.7, damage = 0.13, warn = 1.2, cooldown = 8, clip = "special" },
		{ id = "colossus.wild3", name = "The Mountain Roars", shape = "burst", radius = 17, damage = 0.37, warn = 2.0, cooldown = 12, clip = "ultimate" },
	} },
}
