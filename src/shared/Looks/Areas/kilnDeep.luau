--!strict
-- Kiln Deep: black rock and molten glass under a violet evening sky. Most of the light comes from the ground.
return {
	seed = 31,
	light = {
		base = "sunset", brightness = 1.9, ambient = "523A60", outdoor = "6A5080", top = "4E2610", bottom = "5C2814",
		air = { density = 0.35, haze = 2.2, glare = 0.3, color = "B0708A", decay = "FF7E42" },
		tone = { saturation = 0.18, tint = "FFF0E6" },
		bloom = { intensity = 0.34, size = 22, threshold = 1.8 },
		clouds = { cover = 0.55, density = 0.4, color = "C98CA0" },
	},
	-- embers rise
	life = {
		scraps = { count = 20, colors = { "FF8A2E", "FFC74E", "F2542A" }, size = { 0.16, 0.16, 0.16 }, fall = -2.2, drift = 1.6, wind = 0.4, neon = true },
		motes = { rate = 6, colors = { "FFC74E", "FF6A2E" }, size = 0.22, rise = 0.6, wind = 0.1, glow = 1 },
	},
	talk = { "Warm enough for you?", "Do not touch the orange bits.", "Stay cool, knight!", "Glass remembers every hand.", "My street! And it is hot again!" },
	people = {
		-- the arrival yard
		{ job = "hammer", at = { -23.6, 47.5 }, face = { -26, 46 }, coat = "8A4A3A", trim = "FFC74E", hat = "cap", hatColor = "3B3348", hold = "hammer", size = 1.1, say = { "Hot, hot, hot!", "One more hit." } },
		{ job = "blow", at = { -16, 70 }, face = { -4, 62 }, coat = "C98A5A", trim = "3B3348", hat = "hood", hatColor = "3B3348", hold = "pipe", say = { "Slowly... slowly...", "This one is a bird. I think." } },
		{ job = "sell", at = { 31.6, 59.8 }, face = { 0, 62 }, coat = "6B4C8A", trim = "FFC74E", hat = "bun", say = { "Glass eggs! Still warm!", "You drop it, you buy it." } },
		{ job = "guard", at = { 13, 24 }, face = { 0, 60 }, coat = "3B3348", trim = "FF8A2E", hat = "tall", hatColor = "FF8A2E", size = 1.12, say = { "Behind this rock: more hot rock.", "Break it and run!" } },
		{ route = { { -16, 40 }, { -20, 66 }, { -8, 84 }, { 12, 84 }, { 21, 66 }, { 14, 40 } }, coat = "D9775A", trim = "FFF3D6", hat = "wide", hold = "tray", say = { "Toast! Made on a rock!" } },
		{ job = "sit", at = { 14, 82, -0.6 }, face = { 0, 62 }, coat = "4A6DB4", hat = "bun", size = 0.72, say = { "I am not allowed closer." } },
		{ cat = true, at = { -21, 52 }, face = { -26, 46 }, coat = "3B3348", trim = "FF8A2E" },
		-- home again
		{ from = 25, job = "hammer", at = { 29.4, -5.6 }, face = { 31, -3 }, coat = "8A4A3A", hat = "cap", hold = "hammer" },
		{ from = 25, job = "blow", at = { -29.4, -8 }, face = { -20, -20 }, coat = "C98A5A", hat = "hood", hatColor = "6B4C8A", hold = "pipe" },
		{ from = 50, job = "hammer", at = { 61, -121 }, face = { 64, -122 }, coat = "6B4C8A", hat = "wide", hold = "hammer" },
		{ from = 50, job = "talk", at = { -30, -119 }, face = { -33, -121 }, coat = "D9775A", hat = "bun" },
		{ from = 50, job = "talk", at = { -33, -121 }, face = { -30, -119 }, coat = "3F8E88", hat = "tall" },
		{ from = 75, route = { { -52, -146, 0, 1 }, { -56, -170 }, { -53, -200, 0, 2 }, { -56, -170 } }, coat = "FFF3D6", trim = "FF8A2E", hat = "cap", hold = "books" },
		{ from = 100, job = "dance", at = { 53, -196 }, face = { 0, -175 }, coat = "FF8A2E", trim = "3B3348", hat = "bun" },
		{ from = 100, job = "music", at = { 54, -204 }, face = { 0, -175 }, coat = "6B4C8A", hat = "cap", hold = "drum" },
	},
	-- only for tools/world/look.luau
	preview = {
		light = "kiln",
		cams = {
			{ name = "arrive", p = { 0, 12, 97 }, l = { 0, 12, 40 }, f = 70, focus = { 0, 0, 20 } },
			{ name = "fight", p = { 0, 14, -8 }, l = { 4, 16, -90 }, f = 70, focus = { 0, 0, -90 } },
			{ name = "last", p = { 0, 15, -112 }, l = { 0, 30, -230 }, f = 72, focus = { 0, 0, -180 } },
			{ name = "above", p = { -170, 150, 150 }, l = { 10, 0, -90 }, f = 60, focus = { 0, 0, -70 }, shadow = 330 },
		},
	},
}
