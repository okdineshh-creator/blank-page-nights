--!strict
-- Veilstalker, a Rare beast that follows players home after boss fights. See init.luau beside this file.
return {
	open = false,
	id = "veilstalker", name = "Veilstalker", title = "Stands where the mist ends", element = "ink", tier = "rare", area = "mirrorwinter",
	about = "First you see the antlers. Then you see nothing at all",
	basic = { id = "veilstalker.basic", name = "Out of the Mist", shape = "bolt", speed = 90, damage = 0.75, cooldown = 1.5 },
	special = { id = "veilstalker.special", name = "One Long Step", shape = "line", range = 40, radius = 7, damage = 3.5, stun = 0.6, warn = 0.9, cooldown = 13, clip = "special" },
	ultimate = { id = "veilstalker.ultimate", name = "No Way Back", shape = "burst", radius = 60, damage = 22, cooldown = 60, clip = "ultimate" },
	wild = { speed = 16, reach = 20, attacks = {
		{ id = "veilstalker.wild1", name = "Out of the Mist", shape = "charge", range = 36, radius = 5, damage = 0.23, warn = 1.0, cooldown = 5, clip = "attack" },
		{ id = "veilstalker.wild2", name = "One Long Step", shape = "line", range = 42, radius = 6, damage = 0.2, warn = 1.1, cooldown = 7, clip = "special" },
		{ id = "veilstalker.wild3", name = "No Way Back", shape = "burst", radius = 14, damage = 0.34, warn = 1.8, cooldown = 11, clip = "ultimate" },
	} },
}
