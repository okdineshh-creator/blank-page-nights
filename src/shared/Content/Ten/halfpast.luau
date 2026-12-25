--!strict
-- Halfpast, the second of the ten devils: time. It joins the forge when `open` is true. See the end of Content/Devils.
return {
	open = true,
	id = "halfpast", name = "Halfpast", title = "It is already too late", element = "sound", rarity = "mythic", rank = "DEVIL", area = "kilnDeep", fromLoop = 3,
	about = "It has all the time in the world. It took it from the others.",
	-- one hand through one enemy, and the clock in the wound bursts 0.7 seconds later
	basic = { id = "halfpast.basic", name = "Clock Hand", shape = "bolt", speed = 90, count = 2, gap = 0.7, same = true, damage = 0.5, warn = 0.5, force = 3, stun = 0.8, cooldown = 2.4 },
	-- they stand still from the clap at 1.1 until everything it did to them happens at 2.8
	special = { id = "halfpast.special", name = "Six Arm Freeze", shape = "burst", radius = 13, damage = 5.2, warn = 2.8, busy = 4.4, grip = 2.8, cooldown = 11 },
	ultimate = { id = "halfpast.ultimate", name = "The Long Minute", shape = "burst", radius = 60, damage = 45, cooldown = 75, clip = "ultimate" },
	-- its scene is the whole film: time stops at 3.7, goes on at 7.6, and the great dial breaks at 9.0
	depth = {
		level = 7, open = 0, hit = 7.6, hold = 11.2, safe = 11.5, blows = { { at = 0, share = 0.6 }, { at = 1.4, share = 0.4 } },
		after = 12, burn = 0.02, radius = 26, camera = true, realm = false,
	},
	wild = { speed = 14, reach = 24, attacks = {
		{ id = "halfpast.wild1", name = "Six Arm Freeze", shape = "burst", radius = 13, damage = 0.3, warn = 2.8, cooldown = 6, clip = "special" },
		{ id = "halfpast.wild2", name = "Clock Hand", shape = "line", range = 26, radius = 3, damage = 0.22, warn = 1.0, cooldown = 5, clip = "attack" },
		{ id = "halfpast.wild3", name = "The Last Minute", shape = "burst", radius = 20, damage = 0.45, warn = 3.2, cooldown = 13, clip = "special", linger = { radius = 12, time = 8, gap = 1, damage = 0.06 } },
	} },
}
