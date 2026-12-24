--!strict
-- Area 5. Sky cliffs, windmills and giant kites. Nobody can fall off.
return {
	area = {
		id = "kiteReach", order = 5, name = "Kite Reach", line = "Someone cut every string", element = "storm", open = true,
		base = 60000, wild = { "ribbonray", "stormtrunk" },
		rounds = {
			{ kind = "wave", knights = { windRunner = 6 } },
			{ kind = "wave", knights = { windRunner = 4, spoolCaster = 3 } },
			{ kind = "mid", boss = "weathervaneRook" },
			{ kind = "wave", knights = { windRunner = 4, spoolCaster = 2, millGuard = 1 } },
			{ kind = "wave", knights = { windRunner = 5, spoolCaster = 3 } },
			{ kind = "mid", boss = "weathervaneRook" },
			{ kind = "wave", knights = { windRunner = 3, spoolCaster = 3, millGuard = 1 } },
			{ kind = "wave", knights = { windRunner = 3, spoolCaster = 2, millGuard = 2 } },
			{ kind = "captain", boss = "kiteDuke" },
		},
	},
	knights = {
		{
			id = "windRunner", name = "Wind Runner", role = "light", rarity = "common", about = "Late for a fall",
			health = 0.85, speed = 18, reach = 16,
			attack = { id = "windRunner.attack", name = "Rush", shape = "charge", range = 18, radius = 3, damage = 0.12, warn = 0.85, cooldown = 3.2 },
			ally = { stat = "speed", amount = 0.05, text = "5% shorter waits" },
		},
		{
			id = "spoolCaster", name = "Spool Caster", role = "caster", rarity = "uncommon", about = "All strings attached",
			health = 0.75, speed = 12, reach = 40,
			attack = { id = "spoolCaster.attack", name = "Live Wire", shape = "line", range = 44, radius = 2.5, damage = 0.13, warn = 0.95, cooldown = 4 },
			ally = { stat = "damage", amount = 0.06, text = "+6% damage" },
		},
		{
			id = "millGuard", name = "Mill Guard", role = "heavy", rarity = "rare", about = "Stand back, he turns",
			health = 2.2, speed = 9, reach = 12,
			attack = { id = "millGuard.attack", name = "Mill Arms", shape = "orbit", radius = 11, time = 1.8, gap = 0.6, damage = 0.09, warn = 1.0, cooldown = 6, push = 8 },
			ally = { stat = "gain", amount = 0.15, text = "+15% power gain" },
		},
	},
	bosses = {
		{
			id = "weathervaneRook", name = "Weathervane Rook", title = "Points at trouble", kind = "mid", element = "air",
			speed = 13, reach = 24, phases = { 0.5 },
			lines = { intro = "Wind's from... there.", fall = "Wrong way round." },
			attacks = {
				{ id = "weathervaneRook.point", name = "He Points", shape = "line", range = 60, radius = 4, count = 2, gap = 0.6, damage = 0.18, warn = 1.0, cooldown = 5, clip = "attack1" },
				{ id = "weathervaneRook.gust", name = "Hard Gust", shape = "fan", range = 40, angle = 70, damage = 0.18, push = 26, warn = 1.0, cooldown = 6, clip = "attack2" },
				{ id = "weathervaneRook.spin", name = "Full Spin", shape = "sweep", range = 40, angle = 360, time = 1.6, radius = 3.5, damage = 0.22, warn = 1.1, cooldown = 9, phase = 2, clip = "attack3" },
			},
		},
		{
			id = "kiteDuke", name = "The Kite Duke", title = "Hangs from the storm", kind = "captain", element = "storm", book = "kiteAlmanac",
			speed = 12, reach = 26, phases = { 0.66, 0.33 },
			lines = { intro = "Bow. Or be flown.", fall = "My strings..." },
			attacks = {
				{ id = "kiteDuke.strings", name = "Pull the Strings", shape = "line", range = 60, radius = 3, count = 3, gap = 0.45, damage = 0.17, warn = 0.95, cooldown = 5.5, clip = "attack1" },
				{ id = "kiteDuke.bolts", name = "Kite Lightning", shape = "rain", count = 9, gap = 0.2, range = 34, radius = 5, damage = 0.17, warn = 1.0, cooldown = 7, clip = "attack2" },
				{ id = "kiteDuke.dive", name = "Royal Dive", shape = "burst", radius = 15, damage = 0.36, warn = 1.5, cooldown = 9, phase = 2, clip = "attack3" },
				{ id = "kiteDuke.wall", name = "Storm Wall", shape = "sweep", range = 60, angle = 300, time = 2.2, radius = 4, damage = 0.28, warn = 1.3, cooldown = 12, phase = 3, clip = "attack4" },
			},
		},
	},
}
