--!strict
-- Area 2. A forest of folded paper: red, gold and teal once restored.
return {
	area = {
		id = "paperwood", order = 2, name = "Paperwood", line = "The trees forgot their folds", element = "paper", open = true,
		base = 340, wild = { "emberhound", "amberhorn" },
		rounds = {
			{ kind = "wave", knights = { snipper = 6 } },
			{ kind = "wave", knights = { snipper = 4, planeThrower = 3 } },
			{ kind = "wave", knights = { snipper = 4, planeThrower = 2, boxKnight = 1 } },
			{ kind = "mid", boss = "edgewise" },
			{ kind = "wave", knights = { snipper = 5, planeThrower = 3 } },
			{ kind = "wave", knights = { snipper = 3, planeThrower = 3, boxKnight = 1 } },
			{ kind = "wave", knights = { snipper = 3, planeThrower = 2, boxKnight = 2 } },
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
			attacks = {
				{ id = "edgewise.cut", name = "Thin Cut", shape = "line", range = 46, radius = 2.5, count = 2, gap = 0.5, damage = 0.16, warn = 1.0, cooldown = 5, clip = "attack1" },
				{ id = "edgewise.turn", name = "Quarter Turn", shape = "sweep", range = 24, angle = 270, time = 0.8, radius = 2.5, damage = 0.18, warn = 1.0, cooldown = 7, clip = "attack2" },
				{ id = "edgewise.cuts", name = "Hundred Cuts", shape = "rain", count = 9, gap = 0.18, range = 24, radius = 4, damage = 0.12, warn = 1.0, cooldown = 9, phase = 2, clip = "attack3" },
			},
		},
		{
			id = "grandmotherCrease", name = "Grandmother Crease", title = "She unfolds", kind = "captain", element = "paper", book = "thousandFolds",
			speed = 9, reach = 18, phases = { 0.66, 0.33 },
			lines = { intro = "Let me stretch, dear.", fall = "Fold me neatly." },
			attacks = {
				{ id = "grandmotherCrease.slam", name = "Long Sleeve", shape = "line", range = 52, radius = 5, damage = 0.24, warn = 1.2, cooldown = 6, clip = "attack1" },
				{ id = "grandmotherCrease.cranes", name = "Crane Flock", shape = "rain", count = 7, gap = 0.22, range = 20, radius = 4.5, damage = 0.13, warn = 1.1, cooldown = 7, clip = "attack2" },
				{ id = "grandmotherCrease.unfold", name = "Unfold", shape = "ring", count = 2, gap = 0.9, range = 50, speed = 28, radius = 3.5, damage = 0.19, warn = 1.2, cooldown = 9, phase = 2, push = 14, clip = "attack3" },
				{ id = "grandmotherCrease.crumple", name = "Crumple", shape = "burst", radius = 15, damage = 0.34, warn = 1.7, cooldown = 10, phase = 3, clip = "attack4" },
			},
		},
	},
}
