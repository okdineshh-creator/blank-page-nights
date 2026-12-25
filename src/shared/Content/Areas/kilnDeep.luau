--!strict
-- Area 3. Furnaces and rivers of molten glass under black rock.
return {
	area = {
		id = "kilnDeep", order = 3, name = "Kiln Deep", line = "The fires were told to stop", element = "glass", open = true,
		base = 1400, wild = { "smokestack", "candlehorn" },
		rounds = {
			{ kind = "wave", knights = { stoker = 1, bottler = 1 } },
			{ kind = "wave", knights = { stoker = 1, furnaceGuard = 1 } },
			{ kind = "wave", knights = { stoker = 1, bottler = 1, furnaceGuard = 1 } },
			{ kind = "mid", boss = "puffCullet" },
			{ kind = "wave", knights = { stoker = 2, bottler = 1 } },
			{ kind = "wave", knights = { stoker = 1, bottler = 1, furnaceGuard = 1 } },
			{ kind = "wave", knights = { stoker = 1, bottler = 1, furnaceGuard = 2 } },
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
			rows = {
				{ "bubbles breath!", "pop breath!", "breath*2 pop!" },
				{ "puff*2!", "bubbles+breath pop!", "puff pop!", "bubbles+puff breath!" },
			},
			attacks = {
				{ id = "puffCullet.bubbles", name = "Slow Bubbles", shape = "burst", hunt = 5, gap = 0.5, radius = 6, damage = 0.11, warn = 1.25, cooldown = 0, clip = "attack1" },
				{ id = "puffCullet.breath", name = "Big Breath", shape = "fan", range = 42, angle = 60, damage = 0.2, warn = 1.2, cooldown = 0, push = 18, clip = "attack2" },
				{ id = "puffCullet.pop", name = "Cheek Pop", shape = "ring", count = 3, gap = 0.95, range = 46, speed = 27, radius = 3, angle = 84, turn = 46, damage = 0.14, warn = 1.2, cooldown = 0, clip = "attack3" },
				{ id = "puffCullet.puff", name = "Puffed Up", shape = "burst", leap = true, radius = 10, damage = 0.22, warn = 1.4, cooldown = 0, stun = 0.4, clip = "attack4" },
			},
		},
		{
			id = "kilnjaw", name = "Old Kilnjaw", title = "He never cooled down", kind = "captain", element = "glass", book = "moltenLedger",
			speed = 9, reach = 18, phases = { 0.66, 0.33 },
			lines = { intro = "You'd make fine glass.", fall = "Cold. So cold." },
			rows = {
				{ "river roar!", "bite river!", "river*2 bite!" },
				{ "shatter+river roar!", "bite*2 roar!", "river roar*2!" },
				{ "open!", "shatter+bite*2 roar!", "river*3 bite!", "shatter+roar open!" },
			},
			attacks = {
				{ id = "kilnjaw.river", name = "Glass River", shape = "line", range = 60, radius = 5, damage = 0.22, warn = 1.25, cooldown = 0, clip = "attack1" },
				{ id = "kilnjaw.bite", name = "Kiln Bite", shape = "burst", leap = true, radius = 10, damage = 0.25, warn = 1.4, cooldown = 0, stun = 0.4, clip = "attack2" },
				{ id = "kilnjaw.roar", name = "Furnace Roar", shape = "fan", range = 46, angle = 80, damage = 0.21, warn = 1.35, cooldown = 0, clip = "attack3" },
				{ id = "kilnjaw.shatter", name = "Shatter Floor", shape = "burst", hunt = 6, gap = 0.5, radius = 5.5, damage = 0.1, warn = 1.15, cooldown = 0, clip = "attack4" },
				{ id = "kilnjaw.open", name = "Kiln Open", shape = "flood", count = 3, radius = 9, damage = 0.45, warn = 2.5, cooldown = 0, stun = 0.4, clip = "attack5" },
			},
		},
	},
}
