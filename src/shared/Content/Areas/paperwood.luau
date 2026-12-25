--!strict
-- Area 2. A forest of folded paper: red, gold and teal once restored.
return {
	area = {
		id = "paperwood", order = 2, name = "Paperwood", line = "The trees forgot their folds", element = "paper", open = true,
		base = 340, wild = { "emberhound", "amberhorn" },
		rounds = {
			{ kind = "wave", knights = { snipper = 2 } },
			{ kind = "wave", knights = { snipper = 1, planeThrower = 1 } },
			{ kind = "wave", knights = { planeThrower = 1, boxKnight = 1 } },
			{ kind = "mid", boss = "edgewise" },
			{ kind = "wave", knights = { snipper = 1, boxKnight = 1 } },
			{ kind = "wave", knights = { snipper = 1, planeThrower = 1, boxKnight = 1 } },
			{ kind = "wave", knights = { planeThrower = 1, boxKnight = 2 } },
			{ kind = "captain", boss = "grandmotherCrease" },
		},
	},
	knights = {
		{
			id = "snipper", name = "Snipper", role = "light", rarity = "common", about = "Runs with scissors. Is scissors",
			health = 0.8, speed = 15, reach = 7,
			attack = { id = "snipper.attack", name = "Snip", shape = "fan", range = 9, angle = 80, damage = 0.10, warn = 1.0, cooldown = 2.8 },
			ally = { stat = "speed", amount = 0.03, text = "3% shorter waits" },
		},
		{
			id = "planeThrower", name = "Plane Thrower", role = "caster", rarity = "uncommon", about = "Never misses a deadline",
			health = 0.7, speed = 11, reach = 34,
			attack = { id = "planeThrower.attack", name = "Paper Planes", shape = "rain", count = 3, gap = 0.35, range = 7, radius = 4, damage = 0.08, warn = 1.0, cooldown = 4.4 },
			ally = { stat = "gain", amount = 0.06, text = "+6% power gain" },
		},
		{
			id = "boxKnight", name = "Box Knight", role = "heavy", rarity = "rare", about = "Fragile. This side up",
			health = 2, speed = 9, reach = 20,
			attack = { id = "boxKnight.attack", name = "Box Charge", shape = "charge", range = 24, radius = 4, damage = 0.18, warn = 1.2, cooldown = 5.5, push = 12 },
			ally = { stat = "ink", amount = 0.10, text = "+10% ink" },
		},
	},
	bosses = {
		{
			id = "edgewise", name = "Edgewise", title = "Thin as a promise", kind = "mid", element = "paper",
			speed = 14, reach = 18, phases = { 0.5 },
			lines = { intro = "Blink. I turned.", fall = "Torn, then." },
			rows = {
				{ "cut turn!", "cut*2 turn!", "turn cut*2!" },
				{ "star!", "cuts+cut turn!", "cut*3 star!", "cuts+turn cut!" },
			},
			attacks = {
				{ id = "edgewise.cut", name = "Thin Cut", shape = "line", hunt = 2, gap = 0.5, range = 46, radius = 3, damage = 0.19, warn = 1.1, cooldown = 0, clip = "attack1" },
				{ id = "edgewise.turn", name = "Quarter Turn", shape = "sweep", range = 26, angle = 270, time = 0.8, radius = 3, damage = 0.18, warn = 1.15, cooldown = 0, clip = "attack2" },
				{ id = "edgewise.cuts", name = "Hundred Cuts", shape = "burst", hunt = 7, gap = 0.4, radius = 5, damage = 0.13, warn = 1.1, cooldown = 0, clip = "attack3" },
				{ id = "edgewise.star", name = "Paper Star", shape = "star", count = 6, waves = 3, gap = 0.8, range = 52, radius = 2.6, turn = 30, damage = 0.2, warn = 1.4, cooldown = 0, clip = "attack4" },
			},
		},
		{
			id = "grandmotherCrease", name = "Grandmother Crease", title = "She unfolds", kind = "captain", element = "paper", book = "thousandFolds",
			speed = 9, reach = 18, phases = { 0.66, 0.33 },
			lines = { intro = "Let me stretch, dear.", fall = "Fold me neatly." },
			rows = {
				{ "slam crumple!", "slam*2 crumple!", "crumple slam!" },
				{ "cranes+slam unfold!", "unfold crumple!", "slam*2 unfold!" },
				{ "fold!", "cranes+crumple*2 unfold!", "slam*2 fold!", "cranes+unfold crumple!" },
			},
			attacks = {
				{ id = "grandmotherCrease.slam", name = "Long Sleeve", shape = "line", range = 52, radius = 5, damage = 0.22, warn = 1.25, cooldown = 0, clip = "attack1" },
				{ id = "grandmotherCrease.cranes", name = "Crane Flock", shape = "burst", hunt = 6, gap = 0.5, radius = 5, damage = 0.1, warn = 1.15, cooldown = 0, clip = "attack2" },
				{ id = "grandmotherCrease.unfold", name = "Unfold", shape = "ring", count = 3, gap = 1.05, range = 50, speed = 28, radius = 3.5, angle = 80, turn = 45, damage = 0.17, warn = 1.3, cooldown = 0, clip = "attack3" },
				{ id = "grandmotherCrease.crumple", name = "Crumple", shape = "burst", leap = true, radius = 10, damage = 0.25, warn = 1.45, cooldown = 0, stun = 0.4, clip = "attack4" },
				{ id = "grandmotherCrease.fold", name = "Fold in Half", shape = "fan", hunt = 3, gap = 1.7, range = 54, angle = 180, damage = 0.26, warn = 2.1, cooldown = 0, clip = "attack5" },
			},
		},
	},
}
