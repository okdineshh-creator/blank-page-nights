--!strict
-- Strikethrough, the third of the ten devils: the sword. It joins the forge when `open` is true. See the end of Content/Devils.
return {
	open = false,
	unfinished = true, -- its ultimate and its wild attacks have no effect yet, see docs/TEN.md. Take this line away with them
	id = "strikethrough", name = "Strikethrough", title = "Crossed out", element = "air", rarity = "mythic", rank = "DEVIL", area = "kilnDeep", fromLoop = 3,
	about = "It bound its own eyes, so that nobody would stand a chance by hiding.",
	basic = { id = "strikethrough.basic", name = "Greatsword Slash", shape = "bolt", speed = 90, damage = 0.95, warn = 0.5, force = 3, cooldown = 2.1 },
	-- it is through all of them at 1.1; they feel it when the sword is back in its sheath, at 2.3
	special = { id = "strikethrough.special", name = "Strike Out", shape = "burst", radius = 13, count = 2, gap = 1.2, damage = 2.6, warn = 1.1, busy = 4.3, grip = 2.3, cooldown = 11 },
	ultimate = { id = "strikethrough.ultimate", name = "Final Edit", shape = "burst", radius = 60, damage = 45, cooldown = 75, clip = "ultimate" },
	-- its scene is the whole film: the sword goes into the ground at 2.0 and wakes the others, the cuts fall together at 6.9, the last
	-- line goes through everything at 8.0
	depth = {
		level = 7, open = 0, hit = 6.9, hold = 11.2, safe = 11.5, blows = { { at = 0, share = 0.4 }, { at = 1.1, share = 0.6 } },
		after = 12, burn = 0.02, radius = 26, camera = true, realm = false,
	},
	wild = { speed = 14, reach = 24, attacks = {
		{ id = "strikethrough.wild1", name = "Strike Out", shape = "line", range = 30, radius = 3.4, damage = 0.3, warn = 1.4, cooldown = 6, clip = "special" },
		{ id = "strikethrough.wild2", name = "Greatsword Slash", shape = "fan", range = 24, angle = 140, damage = 0.22, warn = 0.95, cooldown = 5, clip = "attack" },
		{ id = "strikethrough.wild3", name = "Final Edit", shape = "burst", radius = 20, damage = 0.45, warn = 2.3, cooldown = 13, clip = "special", linger = { radius = 12, time = 8, gap = 1, damage = 0.06 } },
	} },
}
