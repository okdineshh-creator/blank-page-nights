--!strict
-- Rivetclaw, a Common beast that follows players home after boss fights. See init.luau beside this file.
-- Each blow has a companion version and a telegraphed wild version.
return {
	open = true,
	id = "rivetclaw", name = "Rivetclaw", title = "Keeps a kettle under its shell", element = "earth", tier = "common", area = "paperwood",
	about = "Count the whistles. On the third one, pull your fingers back",
	basic = { id = "rivetclaw.basic", name = "Pinch", shape = "bolt", speed = 95, damage = 0.36, cooldown = 0.95 },
	special = { id = "rivetclaw.special", name = "Shear Line", shape = "line", range = 32, radius = 5, damage = 2.3, warn = 0.7, cooldown = 10, clip = "special" },
	ultimate = { id = "rivetclaw.ultimate", name = "Boiler Jump", shape = "burst", radius = 13, damage = 9, cooldown = 45, clip = "ultimate" },
	wild = { speed = 20, reach = 14, attacks = {
		{ id = "rivetclaw.wild1", name = "Pinch", shape = "charge", range = 28, radius = 4, damage = 0.16, warn = 0.9, cooldown = 4, clip = "attack" },
		{ id = "rivetclaw.wild2", name = "Shear Line", shape = "line", range = 28, radius = 5, damage = 0.18, warn = 1.0, cooldown = 7, clip = "special" },
		{ id = "rivetclaw.wild3", name = "Boiler Jump", shape = "burst", radius = 9, damage = 0.26, warn = 1.4, cooldown = 10, clip = "ultimate" },
	} },
}
