--!strict
-- Cinder Hound, a Common beast that follows players home after boss fights. See init.luau beside this file.
return {
	open = true,
	id = "cinderhound", name = "Cinder Hound", title = "Leaves scorched paw prints", element = "fire", tier = "common", area = "paperwood",
	about = "You can always see where it has been. Where it is now is harder",
	basic = { id = "cinderhound.basic", name = "Scorch Nip", shape = "bolt", speed = 95, damage = 0.36, cooldown = 0.95 },
	special = { id = "cinderhound.special", name = "Burning Trail", shape = "line", range = 32, radius = 5, damage = 2.3, warn = 0.7, cooldown = 10, clip = "special" },
	ultimate = { id = "cinderhound.ultimate", name = "Dead Heat", shape = "burst", radius = 13, damage = 9, cooldown = 45, clip = "ultimate" },
	wild = { speed = 20, reach = 14, attacks = {
		{ id = "cinderhound.wild1", name = "Scorch Nip", shape = "charge", range = 28, radius = 4, damage = 0.16, warn = 0.9, cooldown = 4, clip = "attack" },
		{ id = "cinderhound.wild2", name = "Burning Trail", shape = "line", range = 28, radius = 5, damage = 0.18, warn = 1.0, cooldown = 7, clip = "special" },
		{ id = "cinderhound.wild3", name = "Dead Heat", shape = "burst", radius = 9, damage = 0.26, warn = 1.4, cooldown = 10, clip = "ultimate" },
	} },
}
