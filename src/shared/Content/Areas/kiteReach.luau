--!strict
-- Area 5. Sky cliffs, windmills and giant kites. Nobody can fall off.
return {
	area = {
		id = "kiteReach", order = 5, name = "Kite Reach", line = "Someone cut every string", element = "storm", open = true,
		base = 60000, wild = { "ribbonray", "stormtrunk" },
		rounds = {
			{ kind = "wave", knights = { windRunner = 2, spoolCaster = 1 } },
			{ kind = "wave", knights = { windRunner = 1, spoolCaster = 1, millGuard = 1 } },
			{ kind = "wave", knights = { windRunner = 2, millGuard = 1 } },
			{ kind = "mid", boss = "weathervaneRook" },
			{ kind = "wave", knights = { windRunner = 2, spoolCaster = 1, millGuard = 1 } },
			{ kind = "wave", knights = { windRunner = 1, spoolCaster = 2, millGuard = 1 } },
			{ kind = "wave", knights = { windRunner = 1, spoolCaster = 1, millGuard = 2 } },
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
			rows = {
				{ "point gust!", "spin point!", "gust*2 spin!" },
				{ "rose!", "point+gust spin!", "spin rose!", "gust*2 rose!" },
			},
			attacks = {
				{ id = "weathervaneRook.point", name = "He Points", shape = "line", hunt = 3, gap = 0.55, range = 60, radius = 4, damage = 0.18, warn = 1.15, cooldown = 0, clip = "attack1" },
				{ id = "weathervaneRook.gust", name = "Hard Gust", shape = "fan", range = 44, angle = 66, damage = 0.2, warn = 1.2, cooldown = 0, push = 26, clip = "attack2" },
				{ id = "weathervaneRook.spin", name = "Full Spin", shape = "sweep", range = 42, angle = 360, time = 1.6, radius = 3.5, damage = 0.2, warn = 1.35, cooldown = 0, clip = "attack3" },
				{ id = "weathervaneRook.rose", name = "Wind Rose", shape = "star", count = 4, waves = 4, gap = 0.75, range = 56, radius = 4, turn = 45, damage = 0.22, warn = 1.4, cooldown = 0, clip = "attack4" },
			},
		},
		{
			id = "kiteDuke", name = "The Kite Duke", title = "Hangs from the storm", kind = "captain", element = "storm", book = "kiteAlmanac",
			speed = 12, reach = 26, phases = { 0.66, 0.33 },
			lines = { intro = "Bow. Or be flown.", fall = "My strings..." },
			rows = {
				{ "strings dive!", "wall strings!", "dive strings!" },
				{ "bolts+strings dive!", "wall dive*2!", "bolts+wall strings!" },
				{ "wheel!", "bolts+dive*2 wall!", "strings*2 wheel!", "bolts+wall dive!" },
			},
			attacks = {
				{ id = "kiteDuke.strings", name = "Pull the Strings", shape = "line", hunt = 3, gap = 0.5, range = 60, radius = 3.5, damage = 0.14, warn = 1.1, cooldown = 0, clip = "attack1" },
				{ id = "kiteDuke.bolts", name = "Kite Lightning", shape = "burst", hunt = 7, gap = 0.42, radius = 5, damage = 0.1, warn = 1.1, cooldown = 0, clip = "attack2" },
				{ id = "kiteDuke.dive", name = "Royal Dive", shape = "burst", leap = true, radius = 10, damage = 0.25, warn = 1.45, cooldown = 0, stun = 0.4, clip = "attack3" },
				{ id = "kiteDuke.wall", name = "Storm Wall", shape = "sweep", range = 60, angle = 300, time = 2.2, radius = 4, damage = 0.22, warn = 1.4, cooldown = 0, clip = "attack4" },
				{ id = "kiteDuke.wheel", name = "Storm Wheel", shape = "star", count = 5, waves = 5, gap = 0.65, range = 58, radius = 3, turn = 22, damage = 0.16, warn = 1.7, cooldown = 0, clip = "attack5" },
			},
		},
	},
}
