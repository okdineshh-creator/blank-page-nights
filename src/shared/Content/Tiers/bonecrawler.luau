--!strict
-- Bone Crawler, an Uncommon beast that follows players home after boss fights. See init.luau beside this file.
return {
	open = false,
	id = "bonecrawler", name = "Bone Crawler", title = "Carries its own wall", element = "earth", tier = "uncommon", area = "kilnDeep",
	about = "Its skull cracked on the first day. Nothing has got through since",
	basic = { id = "bonecrawler.basic", name = "Skull Butt", shape = "bolt", speed = 65, damage = 0.6, cooldown = 1.5 },
	special = { id = "bonecrawler.special", name = "Rib Cage", shape = "burst", radius = 11, damage = 2.6, push = 12, stun = 0.6, heal = 0.15, warn = 0.8, cooldown = 12, clip = "special" },
	ultimate = { id = "bonecrawler.ultimate", name = "The Old Bones", shape = "burst", radius = 16, damage = 16, cooldown = 55, clip = "ultimate" },
	wild = { speed = 13, reach = 16, attacks = {
		{ id = "bonecrawler.wild1", name = "Skull Butt", shape = "charge", range = 28, radius = 5, damage = 0.2, warn = 1.1, cooldown = 5, push = 14, clip = "attack" },
		{ id = "bonecrawler.wild2", name = "Rib Cage", shape = "burst", radius = 10, damage = 0.18, push = 10, warn = 1.2, cooldown = 7, clip = "special" },
		{ id = "bonecrawler.wild3", name = "The Old Bones", shape = "burst", radius = 12, damage = 0.3, warn = 1.7, cooldown = 11, clip = "ultimate" },
	} },
}
