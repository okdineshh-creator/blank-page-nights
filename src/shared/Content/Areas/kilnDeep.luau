--!strict
-- Area 3. Furnaces and rivers of molten glass under black rock.
return {
	area = {
		id = "kilnDeep", order = 3, name = "Kiln Deep", line = "The fires were told to stop", element = "glass", open = true,
		base = 1400, wild = { "smokestack", "candlehorn", "overlord" },
		rounds = {
			{ kind = "wave", knights = { stoker = 6 } },
			{ kind = "wave", knights = { stoker = 4, bottler = 3 } },
			{ kind = "mid", boss = "puffCullet" },
			{ kind = "wave", knights = { stoker = 4, bottler = 2, furnaceGuard = 1 } },
			{ kind = "wave", knights = { stoker = 5, bottler = 3 } },
			{ kind = "mid", boss = "puffCullet" },
			{ kind = "wave", knights = { stoker = 3, bottler = 3, furnaceGuard = 1 } },
			{ kind = "wave", knights = { stoker = 3, bottler = 2, furnaceGuard = 2 } },
			{ kind = "captain", boss = "kilnjaw" },
		},
	},
	knights = {
		{
			id = "stoker", name = "Stoker", role = "light", rarity = "common", about = "Feeds the fire, forgets lunch",
			health = 0.85, speed = 14, reach = 7,
			attack = { id = "stoker.attack", name = "Hot Shovel", shape = "fan", range = 10, angle = 90, damage = 0.11, warn = 0.95, cooldown = 3 },
			ally = { stat = "damage", amount = 0.04, text = "+4% damage" },
		},
		{
			id = "bottler", name = "Bottler", role = "caster", rarity = "uncommon", about = "Every bottle is a bad idea",
			health = 0.7, speed = 11, reach = 34,
			attack = { id = "bottler.attack", name = "Hot Bottle", shape = "zone", radius = 6, time = 2.4, gap = 0.6, damage = 0.05, warn = 1.1, cooldown = 5 },
			ally = { stat = "torn", amount = 0.06, text = "+6% torn pages" },
		},
		{
			id = "furnaceGuard", name = "Furnace Guard", role = "heavy", rarity = "rare", about = "Open the door and see",
			health = 2.1, speed = 8, reach = 18,
			attack = { id = "furnaceGuard.attack", name = "Open Door", shape = "fan", range = 24, angle = 45, damage = 0.20, warn = 1.2, cooldown = 5.5 },
			ally = { stat = "damage", amount = 0.07, text = "+7% damage" },
		},
	},
	bosses = {
		{
			id = "puffCullet", name = "Puff Cullet", title = "All cheeks, no mercy", kind = "mid", element = "glass",
			speed = 8, reach = 22, phases = { 0.5 },
			lines = { intro = "Hold still. Deep breath.", fall = "Out... of... puff." },
			attacks = {
				{ id = "puffCullet.bubbles", name = "Slow Bubbles", shape = "rain", count = 6, gap = 0.4, range = 22, radius = 6.5, damage = 0.16, warn = 1.4, cooldown = 6, clip = "attack1" },
				{ id = "puffCullet.breath", name = "Big Breath", shape = "fan", range = 36, angle = 50, damage = 0.22, warn = 1.2, cooldown = 6, push = 18, clip = "attack2" },
				{ id = "puffCullet.pop", name = "Cheek Pop", shape = "ring", count = 2, gap = 0.7, range = 36, speed = 28, radius = 3, damage = 0.18, warn = 1.1, cooldown = 8, phase = 2, clip = "attack3" },
			},
		},
		{
			id = "kilnjaw", name = "Old Kilnjaw", title = "He never cooled down", kind = "captain", element = "glass", book = "moltenLedger",
			speed = 9, reach = 18, phases = { 0.66, 0.33 },
			lines = { intro = "You'd make fine glass.", fall = "Cold. So cold." },
			attacks = {
				{ id = "kilnjaw.river", name = "Glass River", shape = "line", range = 60, radius = 5, damage = 0.24, warn = 1.2, cooldown = 6, clip = "attack1" },
				{ id = "kilnjaw.bite", name = "Kiln Bite", shape = "burst", radius = 11, damage = 0.30, warn = 1.2, cooldown = 6, clip = "attack2" },
				{ id = "kilnjaw.roar", name = "Furnace Roar", shape = "fan", range = 44, angle = 95, damage = 0.26, warn = 1.3, cooldown = 8, phase = 2, clip = "attack3" },
				{ id = "kilnjaw.shatter", name = "Shatter Floor", shape = "rain", count = 10, gap = 0.2, range = 34, radius = 6, damage = 0.18, warn = 1.1, cooldown = 10, phase = 3, clip = "attack4" },
			},
		},
	},
}
