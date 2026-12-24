--!strict
-- Area 1. A small bell village at dusk. Its square is the hub.
return {
	area = {
		id = "chimewick", order = 1, name = "Chimewick", line = "Every bell went quiet", element = "sound", open = true,
		base = 100, wild = {},
		rounds = {
			{ kind = "wave", knights = { ringer = 5 } },
			{ kind = "wave", knights = { ringer = 5, chorister = 2 } },
			{ kind = "wave", knights = { ringer = 4, chorister = 2, belfryGuard = 1 } },
			{ kind = "mid", boss = "dob" },
			{ kind = "wave", knights = { ringer = 5, chorister = 3 } },
			{ kind = "wave", knights = { ringer = 3, chorister = 3, belfryGuard = 1 } },
			{ kind = "wave", knights = { ringer = 3, chorister = 3, belfryGuard = 2 } },
			{ kind = "captain", boss = "crackbell" },
		},
	},
	knights = {
		{
			id = "ringer", name = "Ringer", role = "light", rarity = "common", about = "Rings first, asks later",
			health = 0.8, speed = 13, reach = 6,
			attack = { id = "ringer.attack", name = "Hand Bell", shape = "burst", radius = 5, damage = 0.09, warn = 1.2, cooldown = 3.2 },
			ally = { stat = "damage", amount = 0.03, text = "+3% damage" },
		},
		{
			id = "chorister", name = "Chorister", role = "caster", rarity = "uncommon", about = "Holds one note for an hour",
			health = 0.7, speed = 10, reach = 32,
			attack = { id = "chorister.attack", name = "High Note", shape = "line", range = 36, radius = 2.5, damage = 0.11, warn = 1.3, cooldown = 4.2 },
			ally = { stat = "ultimate", amount = 0.05, text = "Ultimate 5% sooner" },
		},
		{
			id = "belfryGuard", name = "Belfry Guard", role = "heavy", rarity = "rare", about = "Wears the door, carries the roof",
			health = 2, speed = 8, reach = 8,
			attack = { id = "belfryGuard.attack", name = "Bell Slam", shape = "ring", range = 13, radius = 3, speed = 26, damage = 0.17, warn = 1.4, cooldown = 5.5, push = 10 },
			ally = { stat = "health", amount = 0.12, text = "+12% health" },
		},
	},
	bosses = {
		{
			id = "dob", name = "Dob the Drum", title = "He is the band", kind = "mid", element = "sound",
			speed = 9, reach = 14, phases = { 0.5 },
			lines = { intro = "Too quiet in here!", fall = "Good... beat..." },
			attacks = {
				{ id = "dob.rings", name = "Boom Boom Boom", shape = "ring", count = 3, gap = 0.85, range = 42, speed = 24, radius = 3, damage = 0.14, warn = 1.2, cooldown = 7, clip = "attack1" },
				{ id = "dob.bounce", name = "Belly Bounce", shape = "charge", range = 34, radius = 6, damage = 0.22, warn = 1.3, cooldown = 6, push = 16, clip = "attack2" },
				{ id = "dob.sticks", name = "Stick Rain", shape = "rain", count = 6, gap = 0.28, range = 22, radius = 5, damage = 0.14, warn = 1.2, cooldown = 9, phase = 2, clip = "attack3" },
			},
		},
		{
			id = "crackbell", name = "Crackbell", title = "Wears the bell he broke", kind = "captain", element = "sound", book = "bellHymnal",
			speed = 8, reach = 16, phases = { 0.66, 0.33 },
			lines = { intro = "Hear how it cracked.", fall = "At last... silence." },
			attacks = {
				{ id = "crackbell.drop", name = "Bell Drop", shape = "burst", radius = 12, damage = 0.30, warn = 1.6, cooldown = 7, stun = 0.4, clip = "attack1" },
				{ id = "crackbell.toll", name = "Long Toll", shape = "ring", count = 2, gap = 1.1, range = 50, speed = 26, radius = 3.5, damage = 0.18, warn = 1.3, cooldown = 8, clip = "attack2" },
				{ id = "crackbell.note", name = "Broken Note", shape = "fan", range = 40, angle = 70, damage = 0.24, warn = 1.3, cooldown = 6, phase = 2, clip = "attack3" },
				{ id = "crackbell.swing", name = "Rope Swing", shape = "sweep", range = 34, angle = 200, time = 1.1, radius = 4, damage = 0.26, warn = 1.4, cooldown = 10, phase = 3, clip = "attack4" },
			},
		},
	},
}
