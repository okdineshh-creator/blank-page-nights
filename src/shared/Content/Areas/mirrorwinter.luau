--!strict
-- Area 6. A frozen lake that holds the aurora. Ships sealed if its look is not finished in time.
return {
	area = {
		id = "mirrorwinter", order = 6, name = "Mirrorwinter", line = "Even the cold went pale", element = "frost", open = true,
		base = 500000, wild = { "stillwing", "droptooth" },
		rounds = {
			{ kind = "wave", knights = { snowFencer = 1, auroraCaster = 1, glacierGuard = 1 } },
			{ kind = "wave", knights = { snowFencer = 2, auroraCaster = 1 } },
			{ kind = "wave", knights = { snowFencer = 2, auroraCaster = 1, glacierGuard = 1 } },
			{ kind = "mid", boss = "rimeSkater" },
			{ kind = "wave", knights = { snowFencer = 2, auroraCaster = 1, glacierGuard = 1 } },
			{ kind = "wave", knights = { snowFencer = 1, auroraCaster = 1, glacierGuard = 2 } },
			{ kind = "wave", knights = { snowFencer = 2, auroraCaster = 1, glacierGuard = 2 } },
			{ kind = "captain", boss = "ladyFrostpane" },
		},
	},
	knights = {
		{
			id = "snowFencer", name = "Snow Fencer", role = "light", rarity = "common", about = "One step, one point",
			health = 0.9, speed = 17, reach = 12,
			attack = { id = "snowFencer.attack", name = "Long Lunge", shape = "line", range = 16, radius = 2, damage = 0.13, warn = 0.85, cooldown = 2.8 },
			ally = { stat = "damage", amount = 0.05, text = "+5% damage" },
		},
		{
			id = "auroraCaster", name = "Aurora Caster", role = "caster", rarity = "uncommon", about = "Paints with cold light",
			health = 0.75, speed = 12, reach = 40,
			attack = { id = "auroraCaster.attack", name = "Cold Light", shape = "rain", count = 4, gap = 0.3, range = 9, radius = 4.5, damage = 0.09, slow = 0.6, warn = 0.95, cooldown = 4.4 },
			ally = { stat = "luck", amount = 0.08, text = "+8% luck on books" },
		},
		{
			id = "glacierGuard", name = "Glacier Guard", role = "heavy", rarity = "rare", about = "Arrives in a thousand years",
			health = 2.4, speed = 8, reach = 12,
			attack = { id = "glacierGuard.attack", name = "Ice Slam", shape = "ring", range = 26, speed = 26, radius = 3.5, damage = 0.22, warn = 1.1, cooldown = 5.5, slow = 0.5 },
			ally = { stat = "damage", amount = 0.09, text = "+9% damage" },
		},
	},
	bosses = {
		{
			id = "rimeSkater", name = "Rime the Skater", title = "Leaves lines behind", kind = "mid", element = "frost",
			speed = 18, reach = 26, phases = { 0.5 },
			lines = { intro = "Try to keep up.", fall = "Slipped." },
			attacks = {
				{ id = "rimeSkater.glide", name = "Long Glide", shape = "charge", range = 46, radius = 3.5, count = 2, gap = 0.8, damage = 0.18, warn = 0.95, cooldown = 5, clip = "attack1" },
				{ id = "rimeSkater.spray", name = "Snow Spray", shape = "fan", range = 28, angle = 90, damage = 0.15, slow = 0.5, warn = 0.9, cooldown = 6, clip = "attack2" },
				{ id = "rimeSkater.spin", name = "Spin Jump", shape = "ring", count = 3, gap = 0.6, range = 42, speed = 32, radius = 3, damage = 0.16, warn = 1.0, cooldown = 9, phase = 2, clip = "attack3" },
			},
		},
		{
			id = "ladyFrostpane", name = "Lady Frostpane", title = "Do not lean on her", kind = "captain", element = "frost", book = "frostPsalter",
			speed = 11, reach = 26, phases = { 0.66, 0.33 },
			lines = { intro = "Look. Do not touch.", fall = "Mind the pieces." },
			attacks = {
				{ id = "ladyFrostpane.shards", name = "Falling Panes", shape = "rain", count = 10, gap = 0.18, range = 32, radius = 5, damage = 0.16, warn = 0.95, cooldown = 6, clip = "attack1" },
				{ id = "ladyFrostpane.hall", name = "Cold Hall", shape = "line", range = 60, radius = 4, count = 3, gap = 0.5, damage = 0.19, warn = 1.0, cooldown = 6, clip = "attack2" },
				{ id = "ladyFrostpane.freeze", name = "Deep Freeze", shape = "flood", count = 3, radius = 8, damage = 0.42, warn = 2.4, cooldown = 13, phase = 2, clip = "attack3" },
				{ id = "ladyFrostpane.break", name = "Break Apart", shape = "ring", count = 4, gap = 0.55, range = 56, speed = 34, radius = 3, damage = 0.20, warn = 1.1, cooldown = 10, phase = 3, clip = "attack4" },
			},
		},
	},
}
