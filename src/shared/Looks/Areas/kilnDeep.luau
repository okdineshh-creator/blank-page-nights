--!strict
-- Kiln Deep: a red dusk inside a burning mountain. Cold violet shadows, and warm light from below, where the lava is.
return {
	seed = 31,
	light = {
		base = "evening", brightness = 2.1, ambient = "6A5C72", outdoor = "8C7A90", top = "5A3014", bottom = "5A240E",
		air = { density = 0.4, offset = 0.05, haze = 2.4, glare = 0.5, color = "A06C62", decay = "6A2E30" },
		tone = { contrast = 0.12, saturation = 0.05, tint = "FFF4EC" },
		rays = { intensity = 0.12, spread = 1 },
		clouds = { cover = 0.7, density = 0.6, color = "8C5E5C" },
	},
	land = {
		page = { Basalt = "4C484E rock", Slate = "6B666C rock", Ground = "7C6C62 path", CrackedLava = "6A3A24 water" },
		grass = 0,
	},
	-- embers rise
	life = {
		scraps = { count = 24, colors = { "FF8A2E", "FFC74E", "F2542A" }, size = { 0.16, 0.16, 0.16 }, fall = -2.2, drift = 1.8, wind = 0.5, neon = true },
		motes = { rate = 6, colors = { "FFC74E", "FF6A2E" }, size = 0.22, rise = 0.8, wind = 0.15, glow = 1 },
		mist = "7E5A54",
	},
	talk = { "Do not step where it glows.", "It beats faster at night.", "My grandfather hung those chains.", "Glass remembers every hand.", "If it opens its eyes, run." },
	people = {
		{ job = "hammer", at = { -24, 47 }, face = { -28, 45 }, wear = "smith", hat = "bare", beard = true, coat = "4A2E24", hold = "hammer", size = 1.1, say = { "Iron listens, if you hit it often enough.", "One more blade. Always one more." } },
		{ job = "blow", at = { -33, 58 }, face = { -20, 60 }, wear = "smith", hat = "tied", coat = "5A3A2C", hold = "pipe", say = { "Slowly. Glass hates a hurry.", "The big shards fell here in the war. We only sweep." } },
		{ job = "guard", at = { -14, 26 }, face = { 0, 62 }, wear = "armour", hat = "helm", coat = "6A2A1E", hatColor = "3A2C2A", size = 1.08, say = { "The drakes only spit fire. The things behind them bite." } },
		{ job = "guard", at = { 14, 26 }, face = { 0, 62 }, wear = "armour", hat = "helm", coat = "3E3634", hatColor = "6A2A1E", size = 1.08, say = { "Stay on the stone and you stay a knight." } },
		{ job = "talk", at = { 27, 66 }, face = { 34, 74 }, wear = "smith", hat = "bare", beard = true, coat = "3E3230", size = 1.06, say = { "The lava turns the wheel, the wheel lifts the hammer.", "It has not stopped for four hundred years." } },
		{ route = { { -30, 34, 0, 4 }, { -20, 64, 0, 3 }, { -8, 96, 0, 4 }, { 18, 94, 0, 3 }, { -8, 96 }, { -20, 64 } }, wear = "cloak", hat = "hood", coat = "3A3038", hold = "lantern", speed = 4, say = { "I count its heartbeats. Somebody has to." } },
		{ cat = true, at = { -21, 52 }, face = { -28, 45 }, coat = "2A2624", trim = "C9703A" },
		{ from = 25, job = "hammer", at = { 38, -7 }, face = { 41, -4 }, wear = "smith", hat = "tied", coat = "4A2E24", hold = "hammer" },
		{ from = 50, job = "read", at = { -46, -112 }, face = { -20, -100 }, wear = "robe", hat = "hood", coat = "4A2A2A", hold = "open", say = { "It says: never wake him." } },
		{ from = 75, route = { { 50, -140, 0, 3 }, { 56, -176, 0, 3 }, { 50, -206, 0, 3 }, { 56, -176 } }, wear = "cloak", hat = "hood", coat = "3A3038", hold = "lantern", say = { "He is only iron. He is only iron." } },
		{ from = 100, job = "talk", at = { -30, -220 }, face = { 0, -190 }, wear = "armour", hat = "bare", beard = true, coat = "6A2A1E", say = { "Behind that door is the sea. Breathe while you can." } },
	},
	-- only for tools/world/look.luau
	preview = {
		size = { 1280, 720 },
		light = "kiln",
		cams = {
			{ name = "arrive", p = { 0, 11.5, 97 }, l = { 0, 14, 40 }, f = 70, focus = { 0, 0, 20 } },
			{ name = "fight", p = { 0, 14, -8 }, l = { 0, 21, -90 }, f = 70, focus = { 0, 0, -90 } },
			{ name = "side", p = { 76, 13, -40 }, l = { 150, 15, -74 }, f = 70, focus = { 110, 0, -60 } },
			{ name = "last", p = { 0, 14, -126 }, l = { 0, 28, -230 }, f = 70, focus = { 0, 0, -190 } },
			{ name = "above", p = { -90, 330, 210 }, l = { 10, 0, -130 }, f = 60, focus = { 0, 0, -90 }, shadow = 360 },
			{ name = "right", p = { 2, 11, 60 }, l = { 41, 10, 80 }, f = 70, focus = { 30, 0, 70 } },
		},
	},
}
