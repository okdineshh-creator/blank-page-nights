--!strict
-- Deadweight, the first of the ten devils: gravity. It joins the forge when `open` is true. See the end of Content/Devils.
return {
	open = true,
	id = "deadweight", name = "Deadweight", title = "Everything falls towards it", element = "earth", rarity = "mythic", rank = "DEVIL", area = "kilnDeep", fromLoop = 3,
	about = "It never runs after anyone. Sooner or later they all fall its way.",
	basic = { id = "deadweight.basic", name = "Heavy Claw", shape = "bolt", speed = 90, damage = 0.95, warn = 0.6, force = 3, cooldown = 2.1 },
	special = { id = "deadweight.special", name = "Gravity Crush", shape = "burst", radius = 12, count = 2, gap = 1.1, damage = 2.6, stun = 1.2, warn = 2.1, busy = 4.2, grip = 2.1, cooldown = 11 },
	ultimate = { id = "deadweight.ultimate", name = "Dead Centre", shape = "burst", radius = 60, damage = 45, cooldown = 75, clip = "ultimate" },
	-- its scene is the whole film: the hole opens, the floor is torn up into it, it closes its hand at 8.6
	depth = {
		level = 7, open = 0, hit = 8.6, hold = 13.2, safe = 13.5, blows = { { at = 0, share = 0.6 }, { at = 0.35, share = 0.4 } },
		after = 12, burn = 0.02, radius = 26, camera = true, realm = false,
	},
	wild = { speed = 13, reach = 24, attacks = {
		{ id = "deadweight.wild1", name = "Gravity Crush", shape = "burst", radius = 12, count = 2, gap = 1.1, damage = 0.18, warn = 2.1, cooldown = 6, clip = "special" },
		{ id = "deadweight.wild2", name = "Heavy Claw", shape = "fan", range = 24, angle = 140, damage = 0.22, warn = 0.95, cooldown = 5, clip = "attack" },
		{ id = "deadweight.wild3", name = "Everything Falls", shape = "burst", radius = 20, count = 2, gap = 1.1, damage = 0.3, warn = 2.1, cooldown = 13, clip = "special", linger = { radius = 12, time = 8, gap = 0.75, damage = 0.05 } },
	} },
}
