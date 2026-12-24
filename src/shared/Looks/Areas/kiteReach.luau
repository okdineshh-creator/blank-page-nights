--!strict
-- Kite Reach: cold storm light with one gold break in the clouds. The wind blows everything one way, and fast.
return {
	seed = 59,
	light = {
		base = "day", clock = 15.6, latitude = 52, from = { -0.7, 0.52, 0.49 }, dark = true, brightness = 2.4, ambient = "454C68", outdoor = "6C7AA0", top = "4A3618", bottom = "10182E",
		air = { density = 0.38, offset = 0.08, haze = 2.3, glare = 0.35, color = "B7C0D2", decay = "5F6E94" },
		tone = { contrast = 0.12, saturation = 0.02, tint = "F6F8FF" },
		rays = { intensity = 0.13, spread = 0.9 },
		clouds = { cover = 0.8, density = 0.75, color = "9AA6C0" },
	},
	land = {
		page = { Grass = "56654A leaf", Basalt = "5B606A rock", Ground = "655D50 ground", Slate = "7A7F88 path" },
		grass = 1.5,
	},
	life = {
		scraps = { count = 18, colors = { "D9D5C6", "B9BCC4", "9C94B4" }, size = { 0.46, 0.04, 0.34 }, fall = 0.4, drift = 3.4, wind = 8, neon = false },
		seeds = { rate = 8, colors = { "DDE3EE", "B9C4D8" }, size = 0.14, rise = 0.2, wind = 4, glow = 0.2 },
		motes = { rate = 3, colors = { "A79BFF", "D6CFFF" }, size = 0.2, rise = 0.5, wind = 0.8, glow = 0.9 },
		mist = "CBD5E6",
	},
	talk = { "Hold on to something.", "Look up. It still hangs there.", "The chain hums before the thunder.", "Wind from the west. Always.", "One day the anchor will let go." },
	people = {
		-- the last riders on the terrace
		{ job = "guard", at = { -14, 26 }, face = { 0, 62 }, wear = "armour", hat = "helm", coat = "22345A", hatColor = "4A2A5E", size = 1.08, say = { "Beyond the wings, only the storm.", "Do not stand near the masts." } },
		{ job = "guard", at = { 14, 26 }, face = { 0, 62 }, wear = "armour", hat = "helm", coat = "4A2A5E", hatColor = "22345A", size = 1.08, say = { "I have counted ten thousand bolts." } },
		{ job = "talk", at = { 28, 74 }, face = { 35, 82 }, wear = "cloak", hat = "hood", coat = "2F3E55", say = { "This kite carried six knights once.", "It pulls harder every year." } },
		{ job = "sit", at = { -20, 90, 0.6 }, face = { 0, 60 }, wear = "cloak", hat = "bare", coat = "57506B", hold = "open", say = { "Our warden built a castle so high that no army could reach it.", "Then an army learned to fly." } },
		{ route = { { -38, 40, 0, 3 }, { -40, 70 }, { -14, 96, 0, 3 }, { 20, 96 }, { 42, 64, 0, 3 }, { 36, 36 }, { 0, 34 } }, wear = "cloak", hat = "hood", coat = "3A3F4A", hold = "lantern", speed = 4.6, say = { "Keep to the stones. The edge is not kind." } },
		{ job = "signal", at = { 40, 46 }, face = { 90, 0 }, wear = "robe", hat = "tied", coat = "6B6554", hold = "flags", say = { "Nobody signals back. I still try." } },
		-- when the colour returns
		{ from = 25, job = "guard", at = { 38, -8 }, face = { 0, -50 }, wear = "armour", hat = "bare", coat = "22345A", say = { "The first ring holds." } },
		{ from = 50, route = { { -52, -110, 0, 3 }, { -40, -118 }, { -30, -116, 0, 3 } }, wear = "cloak", hat = "hood", coat = "57506B", hold = "books", say = { "These stones name every rider who fell." } },
		{ from = 75, job = "read", at = { 52, -140 }, face = { 30, -160 }, wear = "robe", hat = "bare", beard = true, coat = "4A2A5E", hold = "open", say = { "The writing is not a warning. It is an apology." } },
		{ from = 100, job = "talk", at = { -30, -222 }, face = { 0, -190 }, wear = "armour", hat = "bare", coat = "2F3E55", say = { "It is cold behind that gate. Take care." } },
	},
	-- only for tools/world/look.luau
	preview = {
		size = { 1280, 720 },
		light = "storm",
		cams = {
			{ name = "arrive", p = { 0, 11.5, 97 }, l = { 0, 14, 40 }, f = 70, focus = { 0, 0, 20 } },
			{ name = "fight", p = { 0, 14, -8 }, l = { 0, 19, -90 }, f = 70, focus = { 0, 0, -90 } },
			{ name = "side", p = { 76, 13, -40 }, l = { 150, 14, -74 }, f = 70, focus = { 110, 0, -60 } },
			{ name = "last", p = { 0, 14, -126 }, l = { 0, 24, -230 }, f = 70, focus = { 0, 0, -190 } },
			{ name = "above", p = { -230, 170, 190 }, l = { 10, 20, -120 }, f = 60, focus = { 0, 0, -90 }, shadow = 360 },
			{ name = "left", p = { 20, 12, 84 }, l = { -60, 16, 40 }, f = 70, focus = { -30, 0, 60 } },
		},
	},
}
