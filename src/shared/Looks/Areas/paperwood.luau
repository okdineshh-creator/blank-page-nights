--!strict
-- Paperwood: late sun through the leaves of a very old forest. Green haze, gold shafts of light, and pages that fall like
-- leaves.
return {
	seed = 23,
	light = {
		base = "evening", brightness = 2.5, ambient = "4A584A", outdoor = "6C7E68", top = "4E3A14", bottom = "122418",
		air = { density = 0.4, offset = 0.06, haze = 2.3, glare = 0.4, color = "C9CFA4", decay = "66805E" },
		tone = { contrast = 0.1, saturation = 0.05, tint = "FFFBEE" },
		rays = { intensity = 0.16, spread = 1 },
		clouds = { cover = 0.45, density = 0.45, color = "E6DDB6" },
	},
	land = {
		page = { Grass = "4C5F35 leaf", LeafyGrass = "6E6A33 leaf", Ground = "5A4A38 path", Mud = "3A342C ground", Limestone = "8E8469 rock" },
		water = "101A1E", grass = 1.5,
	},
	life = {
		scraps = { count = 26, colors = { "D9CCA8", "C9A24A", "9A5E28", "E6DCC0" }, size = { 0.62, 0.05, 0.8 }, fall = 1.2, drift = 3, wind = 1.2, neon = false },
		seeds = { rate = 6, colors = { "F2E2A0", "CDE8B4" }, size = 0.15, rise = 0.15, wind = 0.6, glow = 0.7 },
		motes = { rate = 3, colors = { "7EF0B0", "F6E8A0" }, size = 0.2, rise = 0.4, wind = 0.3, glow = 0.9 },
		mist = "C6D0AE",
	},
	talk = { "Do not read aloud here.", "It knocked again last night.", "Every tree was a book once. Or the other way round.", "Walk softly. The owls count.", "The ink in the lake is still wet." },
	people = {
		{ job = "read", at = { 33, 71 }, face = { 10, 60 }, wear = "robe", hat = "bare", beard = true, coat = "3E4A38", hold = "open", say = { "Every beast that ever lived is written in that book.", "One night it opened by itself." } },
		{ job = "sit", at = { 28, 80, 0.4 }, face = { 33, 72 }, wear = "cloak", hat = "hood", coat = "5A3426", say = { "Eight nails. It took eight nails." } },
		{ job = "guard", at = { -14, 26 }, face = { 0, 62 }, wear = "armour", hat = "helm", coat = "2B4A3A", hatColor = "2B4A3A", size = 1.08, say = { "Beyond the owls the paths move.", "Keep your grimoire shut until you mean it." } },
		{ job = "guard", at = { 14, 26 }, face = { 0, 62 }, wear = "armour", hat = "helm", coat = "5A3426", hatColor = "2B4A3A", size = 1.08, say = { "They blink. When you look away." } },
		{ route = { { -32, 38, 0, 4 }, { -24, 66, 0, 3 }, { -8, 96, 0, 4 }, { 18, 92, 0, 3 }, { -8, 96 }, { -24, 66 } }, wear = "cloak", hat = "hood", coat = "46503C", hold = "lantern", speed = 4, say = { "One candle for every name we lost." } },
		{ cat = true, route = { { 26, 60, 0, 6 }, { 8, 44, 0, 5 }, { 20, 34, 0, 7 } }, speed = 3.4, coat = "2A2724", trim = "C9B98A" },
		{ from = 25, job = "guard", at = { 40, -9 }, face = { 0, -50 }, wear = "armour", hat = "bare", coat = "2B4A3A", say = { "The rings are older than the trees." } },
		{ from = 50, job = "read", at = { -46, -112 }, face = { -20, -100 }, wear = "robe", hat = "tied", coat = "4A4432", hold = "open", say = { "This page has teeth marks." } },
		{ from = 75, route = { { 50, -140, 0, 3 }, { 56, -176, 0, 3 }, { 50, -206, 0, 3 }, { 56, -176 } }, wear = "cloak", hat = "hood", coat = "5A3426", hold = "lantern", say = { "When the cover moves, I stop breathing." } },
		{ from = 100, job = "talk", at = { -30, -220 }, face = { 0, -190 }, wear = "armour", hat = "bare", beard = true, coat = "46503C", say = { "Next comes the fire. Fill your flask." } },
	},
	-- only for tools/world/look.luau
	preview = {
		size = { 1280, 720 },
		light = "wood",
		cams = {
			{ name = "arrive", p = { 0, 11.5, 97 }, l = { 0, 13, 40 }, f = 70, focus = { 0, 0, 20 } },
			{ name = "fight", p = { 0, 14, -8 }, l = { 0, 21, -90 }, f = 70, focus = { 0, 0, -90 } },
			{ name = "side", p = { 76, 13, -40 }, l = { 150, 15, -74 }, f = 70, focus = { 110, 0, -60 } },
			{ name = "last", p = { 0, 14, -126 }, l = { 0, 28, -230 }, f = 70, focus = { 0, 0, -190 } },
			{ name = "above", p = { -90, 330, 210 }, l = { 10, 0, -130 }, f = 60, focus = { 0, 0, -90 }, shadow = 360 },
			{ name = "right", p = { 4, 11, 62 }, l = { 41, 9, 79 }, f = 70, focus = { 30, 0, 70 } },
		},
	},
}
