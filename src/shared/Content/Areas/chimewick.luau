--!strict
-- Area 1. A small bell village at dusk. Its square is the hub.
return {
	area = {
		id = "chimewick", order = 1, name = "Chimewick", line = "Every bell went quiet", element = "sound", open = true,
		base = 100, wild = {},
		rounds = {
			{ kind = "wave", knights = { ringer = 2 } },
			{ kind = "wave", knights = { ringer = 1, chorister = 1 } },
			{ kind = "wave", knights = { ringer = 1, belfryGuard = 1 } },
			{ kind = "mid", boss = "dob" },
			{ kind = "wave", knights = { ringer = 1, chorister = 1 } },
			{ kind = "wave", knights = { chorister = 1, belfryGuard = 1 } },
			{ kind = "wave", knights = { belfryGuard = 2 } },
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
			rows = {
				{ "rings bounce!", "bounce*2 rings!", "bounce*3!" },
				{ "sticks+rings bounce!", "solo!", "bounce*3 rings!", "sticks+bounce*2 solo!" },
			},
			attacks = {
				{ id = "dob.rings", name = "Boom Boom Boom", shape = "ring", count = 3, gap = 1, range = 46, speed = 26, radius = 3, angle = 84, turn = 50, damage = 0.17, warn = 1.2, cooldown = 0, clip = "attack1" },
				{ id = "dob.bounce", name = "Belly Bounce", shape = "charge", range = 34, radius = 6, damage = 0.2, warn = 1.25, cooldown = 0, push = 12, clip = "attack2" },
				{ id = "dob.sticks", name = "Stick Rain", shape = "burst", hunt = 5, gap = 0.55, radius = 5.5, damage = 0.11, warn = 1.15, cooldown = 0, clip = "attack3" },
				{ id = "dob.solo", name = "Drum Solo", shape = "flood", count = 3, radius = 9, damage = 0.42, warn = 2.4, cooldown = 0, stun = 0.4, clip = "attack4" },
			},
		},
		{
			id = "crackbell", name = "Crackbell", title = "Wears the bell he broke", kind = "captain", element = "sound", book = "bellHymnal",
			speed = 9, reach = 16, phases = { 0.66, 0.33 },
			lines = { intro = "Hear how it cracked.", fall = "At last... silence." },
			rows = {
				{ "drop toll!", "note*2 drop!", "toll note*2!" },
				{ "bells+note*2 drop!", "swing note*2 toll!", "drop*2 toll!" },
				{ "last!", "bells+drop*2 toll!", "swing note*3!", "bells+toll drop!" },
			},
			attacks = {
				{ id = "crackbell.drop", name = "Bell Drop", shape = "burst", leap = true, radius = 10, damage = 0.24, warn = 1.35, cooldown = 0, stun = 0.4, clip = "attack1" },
				{ id = "crackbell.toll", name = "Long Toll", shape = "ring", count = 3, gap = 1.1, range = 50, speed = 27, radius = 3.5, angle = 80, turn = 52, damage = 0.17, warn = 1.3, cooldown = 0, clip = "attack2" },
				{ id = "crackbell.note", name = "Broken Note", shape = "fan", range = 44, angle = 50, damage = 0.2, warn = 1.2, cooldown = 0, clip = "attack3" },
				{ id = "crackbell.swing", name = "Rope Swing", shape = "sweep", range = 36, angle = 220, time = 1.1, radius = 4, damage = 0.22, warn = 1.35, cooldown = 0, clip = "attack4" },
				{ id = "crackbell.bells", name = "Little Bells", shape = "burst", hunt = 6, gap = 0.55, radius = 5, damage = 0.1, warn = 1.1, cooldown = 0, clip = "attack5" },
				{ id = "crackbell.last", name = "The Last Toll", shape = "flood", count = 3, radius = 9, damage = 0.45, warn = 2.4, cooldown = 0, stun = 0.4, clip = "attack6" },
			},
		},
	},
}
