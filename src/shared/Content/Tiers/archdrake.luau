--!strict
-- Crimson Archfiend Drake, a Legendary beast that follows players home after boss fights. See init.luau beside this file.
return {
	open = false,
	id = "archdrake", name = "Crimson Archfiend Drake", title = "Crowned in its own fire", element = "fire", tier = "legendary", area = "mirrorwinter",
	about = "It burned the sky once and kept the colour",
	basic = { id = "archdrake.basic", name = "Crimson Breath", shape = "bolt", speed = 90, damage = 0.8, cooldown = 1.4 },
	special = { id = "archdrake.special", name = "Burning Dive", shape = "rain", count = 6, gap = 0.14, range = 26, radius = 6, damage = 0.75, warn = 0.9, cooldown = 13, clip = "special" },
	ultimate = { id = "archdrake.ultimate", name = "The Red Sky", shape = "burst", radius = 60, damage = 28, cooldown = 70, clip = "ultimate" },
	wild = { speed = 17, reach = 26, attacks = {
		{ id = "archdrake.wild1", name = "Crimson Breath", shape = "fan", range = 30, angle = 70, damage = 0.24, warn = 1.1, cooldown = 5, clip = "attack" },
		{ id = "archdrake.wild2", name = "Burning Dive", shape = "rain", count = 8, gap = 0.14, range = 34, radius = 6, damage = 0.18, warn = 1.1, cooldown = 8, clip = "special" },
		{ id = "archdrake.wild3", name = "The Red Sky", shape = "burst", radius = 17, damage = 0.37, warn = 2.0, cooldown = 12, clip = "ultimate" },
	} },
}
