--!strict
-- Squallfin, an Uncommon beast that follows players home after boss fights. See init.luau beside this file.
-- Each blow has a companion version and a telegraphed wild version.
return {
	open = true,
	id = "squallfin", name = "Squallfin", title = "Swims between rain clouds", element = "storm", tier = "uncommon", area = "kilnDeep",
	about = "Each brass ring remembers a storm. Three ring out when it dives",
	basic = { id = "squallfin.basic", name = "Fin Flick", shape = "bolt", speed = 95, damage = 0.5, cooldown = 1.2 },
	special = { id = "squallfin.special", name = "Three Peals", shape = "burst", radius = 11, count = 3, gap = 0.24, damage = 0.95, slow = 0.5, warn = 0.72, cooldown = 11, clip = "special" },
	ultimate = { id = "squallfin.ultimate", name = "Eye of the Gale", shape = "burst", radius = 16, damage = 16, cooldown = 55, clip = "ultimate" },
	wild = { speed = 18, reach = 22, attacks = {
		{ id = "squallfin.wild1", name = "Fin Flick", shape = "charge", range = 32, radius = 4, damage = 0.2, warn = 1.0, cooldown = 5, clip = "attack" },
		{ id = "squallfin.wild2", name = "Three Peals", shape = "burst", radius = 9, count = 3, gap = 0.24, damage = 0.1, warn = 1.1, cooldown = 7, clip = "special" },
		{ id = "squallfin.wild3", name = "Eye of the Gale", shape = "burst", radius = 12, damage = 0.3, warn = 1.7, cooldown = 11, clip = "ultimate" },
	} },
}
