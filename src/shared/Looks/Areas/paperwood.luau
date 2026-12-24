--!strict
-- Paperwood: a forest folded from red, gold and teal paper, in late morning light.
return {
	seed = 23,
	light = {
		base = "day", brightness = 2.5, top = "30200C", outdoor = "6E688E",
		air = { haze = 1.4, color = "FBE3C8", decay = "E8B890" },
		tone = { saturation = 0.18, tint = "FFF8EA" },
	},
	life = {
		scraps = { count = 26, colors = { "D8432F", "F6BC3E", "2B9C93", "FFF7E6" }, size = { 0.7, 0.05, 0.7 }, fall = 1.2, drift = 3.2, wind = 1.4, neon = false },
		seeds = { rate = 3, colors = { "FFF7E6", "FBD67E" }, size = 0.18, rise = 0.05, wind = 0.8, glow = 0.2 },
		motes = { rate = 3, colors = { "FFB59A", "FFE08A" }, size = 0.24, rise = 0.25, wind = 0.2, glow = 0.9 },
	},
	talk = { "Mind the folds!", "Hello, ink knight!", "Smells like fresh paper.", "It never rains here. Lucky us.", "The big one is only sleeping." },
	people = {
		-- the arrival yard
		{ job = "sell", at = { -29.6, 62.6 }, face = { 0, 66 }, coat = "D8432F", trim = "FFF7E6", hat = "paper", say = { "Paper stars! Three folds, one page.", "Frogs! They jump by themselves!" } },
		{ job = "sit", at = { 28, 66, 1.1 }, face = { 0, 66 }, coat = "2B9C93", trim = "FFF7E6", hat = "bun", hold = "open", say = { "Fold here... or here?", "Page nine. Always page nine." } },
		{ job = "dance", at = { 11, 48 }, face = { 0, 66 }, coat = "F6BC3E", hat = "paper", size = 0.7, hold = "pinwheel", say = { "It spins when you run!" } },
		{ route = { { -14, 46 }, { -20, 74 }, { 0, 88 }, { 20, 74 }, { 14, 46 } }, speed = 8, coat = "FBC3B4", trim = "D8432F", hat = "bun", hold = "pinwheel", size = 0.7, say = { "Wheee!" } },
		{ job = "guard", at = { -13, 24 }, face = { 0, 60 }, coat = "2B9C93", trim = "F6BC3E", hat = "tall", hatColor = "D8432F", size = 1.1, say = { "Fold it open, knight!", "The screen is locked with wax." } },
		{ job = "sweep", at = { 12, 28 }, face = { 6, 26 }, coat = "F47A5C", hat = "wide", hatColor = "FBD67E", hold = "broom", say = { "Leaves, leaves, leaves." } },
		{ cat = true, route = { { 24, 82, 0, 5 }, { 30, 58, 0, 7 }, { 21, 40, 0, 4 } }, speed = 3.5, coat = "FFF7E6", trim = "F6BC3E" },
		{ job = "read", hold = "open", at = { -20, 34 }, face = { -6, 44 }, coat = "8E5478", hat = "wide", hatColor = "2B9C93", say = { "Step one: fold. Step two: hope." } },
		-- home again
		{ from = 25, route = { { 57, -14, 0, 2 }, { 57, -106, 0, 3 } }, coat = "FFF7E6", trim = "D8432F", hat = "paper", hold = "tray", say = { "Rice cakes for everybody!" } },
		{ from = 25, job = "dance", at = { -57, -8 }, face = { 0, -40 }, coat = "D8432F", hat = "bun", say = { "The colours are back!" } },
		{ from = 25, job = "talk", at = { 27, -4 }, face = { 30, -7 }, coat = "2B9C93", hat = "wide" },
		{ from = 25, job = "talk", at = { 30, -7 }, face = { 27, -4 }, coat = "F6BC3E", hat = "cap" },
		{ from = 50, job = "fish", at = { -40, -112.6 }, face = { -40, -120 }, coat = "6B8F47", hat = "wide", hatColor = "FBD67E", hold = "rod", say = { "Paper fish. Very light. Very fast." } },
		{ from = 50, route = { { -57, -104, 0, 2 }, { -57, -18, 0, 3 } }, coat = "4A6DB4", hat = "tall", hold = "books" },
		{ from = 75, job = "music", at = { 58, -146 }, face = { 0, -175 }, coat = "D8432F", trim = "FBD67E", hat = "cap", hold = "drum" },
		{ from = 75, job = "dance", at = { 60, -152 }, face = { 58, -146 }, coat = "FBC3B4", hat = "bun", size = 0.75 },
		{ from = 100, route = { { -56, -140 }, { -62, -176 }, { -52, -214 }, { -60, -176 } }, speed = 8, coat = "F6BC3E", hat = "paper", hold = "kite", size = 0.75 },
		{ from = 100, job = "dance", at = { 56, -200 }, face = { 0, -175 }, coat = "2B9C93", hat = "wide", hatColor = "D8432F" },
	},
	-- only for tools/world/look.luau
	preview = {
		light = "paper",
		cams = {
			{ name = "arrive", p = { 0, 12, 97 }, l = { 0, 12, 40 }, f = 70, focus = { 0, 0, 20 } },
			{ name = "fight", p = { 0, 14, -8 }, l = { 4, 16, -90 }, f = 70, focus = { 0, 0, -90 } },
			{ name = "last", p = { 0, 15, -112 }, l = { 0, 30, -230 }, f = 72, focus = { 0, 0, -180 } },
			{ name = "above", p = { -170, 150, 150 }, l = { 10, 0, -90 }, f = 60, focus = { 0, 0, -70 }, shadow = 330 },
		},
	},
}
