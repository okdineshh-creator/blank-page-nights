--!strict
-- Gloom Bat, an Uncommon beast that follows players home after boss fights. See init.luau beside this file.
return {
	open = false,
	id = "gloombat", name = "Gloom Bat", title = "Only there when it likes", element = "ink", tier = "uncommon", area = "kilnDeep",
	about = "Its wings are torn and the dark shows through. That is how it hides",
	basic = { id = "gloombat.basic", name = "Wing Rake", shape = "bolt", speed = 95, damage = 0.5, cooldown = 1.2 },
	special = { id = "gloombat.special", name = "Blackout", shape = "burst", radius = 11, count = 3, gap = 0.24, damage = 0.95, slow = 0.5, warn = 0.72, cooldown = 11, clip = "special" },
	ultimate = { id = "gloombat.ultimate", name = "Nightfall", shape = "burst", radius = 16, damage = 16, cooldown = 55, clip = "ultimate" },
	wild = { speed = 18, reach = 22, attacks = {
		{ id = "gloombat.wild1", name = "Wing Rake", shape = "charge", range = 32, radius = 4, damage = 0.2, warn = 1.0, cooldown = 5, clip = "attack" },
		{ id = "gloombat.wild2", name = "Blackout", shape = "burst", radius = 9, count = 3, gap = 0.24, damage = 0.1, warn = 1.1, cooldown = 7, clip = "special" },
		{ id = "gloombat.wild3", name = "Nightfall", shape = "burst", radius = 12, damage = 0.3, warn = 1.7, cooldown = 11, clip = "ultimate" },
	} },
}
