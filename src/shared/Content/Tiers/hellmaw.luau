--!strict
-- Hellmaw Serpent, a Rare beast that follows players home after boss fights. See init.luau beside this file.
return {
	open = false,
	id = "hellmaw", name = "Hellmaw Serpent", title = "Swallows fire whole", element = "fire", tier = "rare", area = "saltstair",
	about = "Its jaw opens wider than the door. What goes in stays warm for a week",
	basic = { id = "hellmaw.basic", name = "Molten Bite", shape = "bolt", speed = 80, damage = 0.65, cooldown = 1.3 },
	special = { id = "hellmaw.special", name = "Swallowed Fire", shape = "burst", radius = 12, count = 4, gap = 0.4, damage = 0.85, warn = 0.8, cooldown = 12, clip = "special" },
	ultimate = { id = "hellmaw.ultimate", name = "The Open Jaw", shape = "burst", radius = 60, damage = 22, cooldown = 60, clip = "ultimate" },
	wild = { speed = 15, reach = 20, attacks = {
		{ id = "hellmaw.wild1", name = "Molten Bite", shape = "charge", range = 32, radius = 5, damage = 0.22, warn = 1.0, cooldown = 5, clip = "attack" },
		{ id = "hellmaw.wild2", name = "Swallowed Fire", shape = "burst", radius = 11, count = 3, gap = 0.45, damage = 0.09, warn = 1.2, cooldown = 8, clip = "special" },
		{ id = "hellmaw.wild3", name = "The Open Jaw", shape = "burst", radius = 14, damage = 0.34, warn = 1.8, cooldown = 11, clip = "ultimate" },
	} },
}
