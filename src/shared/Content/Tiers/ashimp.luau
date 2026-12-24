--!strict
-- Ash Imp, a Common beast that follows players home after boss fights. See init.luau beside this file.
return {
	open = false,
	id = "ashimp", name = "Ash Imp", title = "Sneezes sparks", element = "fire", tier = "common", area = "paperwood",
	about = "Small, scrappy and never sorry. It bites the hand that feeds it, then asks for more",
	basic = { id = "ashimp.basic", name = "Quick Scratch", shape = "bolt", speed = 85, damage = 0.34, cooldown = 0.9 },
	special = { id = "ashimp.special", name = "Spark Handful", shape = "fan", range = 24, angle = 90, count = 3, gap = 0.22, damage = 0.75, warn = 0.7, cooldown = 10 },
	ultimate = { id = "ashimp.ultimate", name = "Small Bonfire", shape = "burst", radius = 13, damage = 9, cooldown = 45, clip = "ultimate" },
	wild = { speed = 18, reach = 12, attacks = {
		{ id = "ashimp.wild1", name = "Quick Scratch", shape = "charge", range = 22, radius = 4, damage = 0.16, warn = 0.9, cooldown = 4, clip = "attack" },
		{ id = "ashimp.wild2", name = "Spark Handful", shape = "fan", range = 20, angle = 90, count = 3, gap = 0.3, damage = 0.09, warn = 1.0, cooldown = 7, clip = "special" },
		{ id = "ashimp.wild3", name = "Small Bonfire", shape = "burst", radius = 8, damage = 0.26, warn = 1.4, cooldown = 10, clip = "ultimate" },
	} },
}
