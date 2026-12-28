--!strict
-- Frostmaul, a Rare beast that follows players home after boss fights. See init.luau beside this file.
-- Each blow has a companion version and a telegraphed wild version.
return {
	open = true,
	id = "frostmaul", name = "Frostmaul", title = "Wears a glacier on each fist", element = "frost", tier = "rare", area = "mirrorwinter",
	about = "The river froze where it knelt to drink. It still carries the ice",
	basic = { id = "frostmaul.basic", name = "Ice Hook", shape = "bolt", speed = 90, damage = 0.75, cooldown = 1.5 },
	special = { id = "frostmaul.special", name = "Rift Chisel", shape = "line", range = 40, radius = 7, damage = 3.5, stun = 0.6, warn = 0.9, cooldown = 13, clip = "special" },
	ultimate = { id = "frostmaul.ultimate", name = "Break the Lake", shape = "burst", radius = 60, damage = 20, cooldown = 60, clip = "ultimate" },
	wild = { speed = 16, reach = 20, attacks = {
		{ id = "frostmaul.wild1", name = "Ice Hook", shape = "charge", range = 36, radius = 5, damage = 0.23, warn = 1.0, cooldown = 5, clip = "attack" },
		{ id = "frostmaul.wild2", name = "Rift Chisel", shape = "line", range = 42, radius = 6, damage = 0.2, warn = 1.1, cooldown = 7, clip = "special" },
		{ id = "frostmaul.wild3", name = "Break the Lake", shape = "burst", radius = 14, damage = 0.34, warn = 1.8, cooldown = 11, clip = "ultimate" },
	} },
}
