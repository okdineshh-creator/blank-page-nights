--!strict
-- Saltstair Harbor: a stormy teal evening. Warm low sun on salt and bone, cold light under the water.
return {
	seed = 47,
	light = {
		base = "evening", brightness = 2.5, ambient = "46586A", outdoor = "67849A", top = "563C1A", bottom = "10303A",
		air = { density = 0.35, offset = 0.08, haze = 2.2, glare = 0.4, color = "C2CDC0", decay = "5F8C92" },
		tone = { contrast = 0.12, saturation = 0.04, tint = "F8FFFA" },
		rays = { intensity = 0.13, spread = 0.95 },
		clouds = { cover = 0.68, density = 0.55, color = "D2CCBA" },
	},
	land = {
		page = { Cobblestone = "76807C path", Limestone = "8C948C path", LeafyGrass = "3F5A48 ground", Slate = "505E60 rock", Salt = "CDBDB0 rock", Sand = "6E7E70 path" },
		water = "1E5C68", grass = 1.2,
	},
	-- spray in the wind
	life = {
		scraps = { count = 14, colors = { "E4F1EC", "BFE4E2" }, size = { 0.14, 0.14, 0.14 }, fall = 0.7, drift = 3, wind = 3.4, neon = false },
		motes = { rate = 4, colors = { "8CE8EC", "F4E2B8" }, size = 0.2, rise = 0.3, wind = 0.5, glow = 0.9 },
		mist = "A9C6C4",
	},
	talk = { "The water came in one night.", "Mind the edge. It is deep.", "My house is under there.", "The bones sing when the wind is right.", "Low tide is a fairy tale." },
	people = {
		{ job = "hammer", at = { -25, 47.4 }, face = { -28, 45 }, wear = "smith", hat = "tied", coat = "4A4038", hold = "hammer", size = 1.06, say = { "One more rib and she floats.", "Forty ships went down that night. I build the next." } },
		{ job = "sit", at = { -38, 63 }, face = { -45, 58 }, wear = "cloak", hat = "hood", coat = "3C5058", say = { "A net has more holes than string. It holds anyway.", "I mend what the sea bites." } },
		{ job = "guard", at = { -14, 26 }, face = { 0, 62 }, wear = "armour", hat = "helm", coat = "27525E", hatColor = "3B4A4E", size = 1.08, say = { "The herons watched the sea for a thousand years. It came anyway." } },
		{ job = "guard", at = { 14, 26 }, face = { 0, 62 }, wear = "armour", hat = "helm", coat = "2E3E50", hatColor = "557066", size = 1.08, say = { "What waits behind the gate can breathe down there. You cannot." } },
		{ job = "talk", at = { 27, 66 }, face = { 38, 62 }, wear = "robe", hat = "wide", hatColor = "2F4A52", beard = true, coat = "3A4C58", size = 1.06, say = { "The outer ring counts tides, the inner one counts storms.", "It stopped once. That was the night." } },
		{ route = { { -30, 34, 0, 4 }, { -20, 64, 0, 3 }, { -8, 96, 0, 4 }, { 18, 94, 0, 3 }, { -8, 96 }, { -20, 64 } }, wear = "cloak", hat = "hood", coat = "2C4048", hold = "lantern", speed = 4, say = { "I light the lamps so the drowned streets find us." } },
		{ cat = true, at = { -33, 60 }, face = { -45, 57 }, coat = "5C6468", trim = "D8D2C4" },
		{ from = 25, job = "sweep", at = { 40, -8 }, face = { 30, -20 }, wear = "cloak", hat = "tied", coat = "46565A", hold = "broom", say = { "Salt. Every morning more salt." } },
		{ from = 50, job = "read", at = { -46, -112 }, face = { -20, -100 }, wear = "robe", hat = "hood", coat = "2C4450", hold = "open", say = { "It says: they fired once, and once was enough." } },
		{ from = 75, route = { { 50, -140, 0, 3 }, { 56, -176, 0, 3 }, { 50, -206, 0, 3 }, { 56, -176 } }, wear = "cloak", hat = "hood", coat = "2C4048", hold = "lantern", say = { "We stand on its spine. Walk softly." } },
		{ from = 100, job = "talk", at = { -30, -220 }, face = { 0, -190 }, wear = "armour", hat = "bare", beard = true, coat = "27525E", say = { "Behind that door there is no ground at all. Look up, not down." } },
	},
	-- only for tools/world/look.luau
	preview = {
		size = { 1280, 720 },
		light = "harbor",
		cams = {
			{ name = "arrive", p = { 0, 11.5, 97 }, l = { 0, 14, 40 }, f = 70, focus = { 0, 0, 20 } },
			{ name = "fight", p = { 0, 14, -8 }, l = { 0, 21, -90 }, f = 70, focus = { 0, 0, -90 } },
			{ name = "side", p = { -76, 13, -40 }, l = { -150, 15, -74 }, f = 70, focus = { -110, 0, -60 } },
			{ name = "last", p = { 0, 14, -126 }, l = { 0, 28, -230 }, f = 70, focus = { 0, 0, -190 } },
			{ name = "above", p = { -90, 330, 210 }, l = { 10, 0, -130 }, f = 60, focus = { 0, 0, -90 }, shadow = 360 },
			{ name = "right", p = { 2, 11, 60 }, l = { 41, 10, 80 }, f = 70, focus = { 30, 0, 70 } },
		},
	},
}
