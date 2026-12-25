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
			rows = {
				{ "glide*2 spray!", "spin glide!", "glide spray!" },
				{ "axel*2 spin!", "glide*4 spray!", "spin+axel glide!", "glide*2 axel spray!" },
			},
			attacks = {
				{ id = "rimeSkater.glide", name = "Long Glide", shape = "charge", range = 46, radius = 4, damage = 0.21, warn = 1.1, cooldown = 0, clip = "attack1" },
				{ id = "rimeSkater.spray", name = "Snow Spray", shape = "fan", range = 32, angle = 86, damage = 0.18, warn = 1.2, cooldown = 0, slow = 0.5, clip = "attack2" },
				{ id = "rimeSkater.spin", name = "Spin Jump", shape = "ring", count = 3, gap = 0.85, range = 46, speed = 30, radius = 3, angle = 82, turn = 46, damage = 0.19, warn = 1.2, cooldown = 0, clip = "attack3" },
				{ id = "rimeSkater.axel", name = "Axel", shape = "burst", leap = true, radius = 9, damage = 0.25, warn = 1.3, cooldown = 0, stun = 0.4, clip = "attack4" },
			},
		},
		{
			id = "ladyFrostpane", name = "Lady Frostpane", title = "Do not lean on her", kind = "captain", element = "frost", book = "frostPsalter",
			speed = 11, reach = 26, phases = { 0.66, 0.33 },
			lines = { intro = "Look. Do not touch.", fall = "Mind the pieces." },
			rows = {
				{ "hall break!", "hall*2 mirror!", "mirror hall!" },
				{ "shards+hall break!", "mirror*2 break!", "hall*2 break!" },
				{ "freeze!", "shards+mirror*2 break!", "hall*2 freeze!", "break mirror*2!" },
			},
			attacks = {
				{ id = "ladyFrostpane.shards", name = "Falling Panes", shape = "burst", hunt = 6, gap = 0.45, radius = 5, damage = 0.1, warn = 1.1, cooldown = 0, clip = "attack1" },
				{ id = "ladyFrostpane.hall", name = "Cold Hall", shape = "line", hunt = 3, gap = 0.5, range = 60, radius = 4, damage = 0.14, warn = 1.1, cooldown = 0, clip = "attack2" },
				{ id = "ladyFrostpane.freeze", name = "Deep Freeze", shape = "flood", count = 3, radius = 9, damage = 0.45, warn = 2.5, cooldown = 0, stun = 0.6, clip = "attack3" },
				{ id = "ladyFrostpane.break", name = "Break Apart", shape = "ring", count = 4, gap = 0.9, range = 56, speed = 31, radius = 3, angle = 80, turn = 42, damage = 0.145, warn = 1.35, cooldown = 0, clip = "attack4" },
				{ id = "ladyFrostpane.mirror", name = "Through the Mirror", shape = "burst", leap = true, radius = 10, damage = 0.22, warn = 1.45, cooldown = 0, stun = 0.4, clip = "attack5" },
			},
		},
	},
}
