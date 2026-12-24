--!strict
-- Mirrorwinter: a low rose and gold sun over snow, long blue shadows, and ribbons of cold light high above.
return {
	seed = 73,
	light = {
		base = "evening", brightness = 2.3, ambient = "4C5878", outdoor = "7484AE", top = "5A3420", bottom = "142242",
		air = { density = 0.36, offset = 0.08, haze = 2, glare = 0.35, color = "D8C4C6", decay = "7C8CBC" },
		tone = { contrast = 0.1, saturation = 0.05, tint = "FAF8FF" },
		clouds = { cover = 0.5, density = 0.4, color = "F2CDBB" },
	},
	land = {
		page = { Snow = "D3DEED ground", Ice = "9DBEDA path", Slate = "485468 rock", Glacier = "7FAACB rock" },
		grass = 0.1,
	},
	life = {
		scraps = { count = 34, colors = { "FFFFFF", "E6EEF8", "D2E2F4" }, size = { 0.2, 0.05, 0.2 }, fall = 1.7, drift = 2.2, wind = 2.4, neon = false },
		seeds = { rate = 12, colors = { "FFFFFF", "DCEBFA" }, size = 0.12, rise = -0.4, wind = 1.6, glow = 0.3 },
		motes = { rate = 3, colors = { "9CDCFF", "E4F6FF" }, size = 0.18, rise = 0.3, wind = 0.3, glow = 0.9 },
		mist = "DFE8F6",
	},
	talk = { "Do not touch them. They are warm inside.", "Listen. You can hear the wave.", "One blink, and it was winter.", "My breath freezes before I speak.", "They say he counts them every night." },
	people = {
		{ job = "sit", at = { 38, 88, 1 }, face = { 34, 84 }, wear = "cloak", hat = "hood", coat = "5E2A36", say = { "Sit. The fire is the only thing here that moves.", "I carried bread to this army. I was late." } },
		{ job = "talk", at = { 30, 88 }, face = { 34, 84 }, wear = "cloak", hat = "hood", coat = "3C4658", say = { "The sea climbed the mountain to drown them.", "The warden closed one hand. That was all." } },
		{ job = "guard", at = { -14, 25 }, face = { 0, 62 }, wear = "armour", hat = "helm", coat = "274A5E", hatColor = "274A5E", size = 1.08, say = { "Mind the ice. It minds you." } },
		{ job = "guard", at = { 14, 25 }, face = { 0, 62 }, wear = "armour", hat = "helm", coat = "5E2A36", hatColor = "5E2A36", size = 1.08, say = { "Behind me, four hundred years of silence." } },
		{ route = { { -40, 40, 0, 4 }, { -42, 64 }, { -30, 92, 0, 4 }, { 8, 98 }, { -30, 92 }, { -42, 64 } }, wear = "robe", hat = "hood", coat = "3A3F58", hold = "lantern", speed = 4, say = { "I read them their names, so they do not forget." } },
		{ from = 25, job = "guard", at = { 40, -9 }, face = { 0, -50 }, wear = "armour", hat = "bare", coat = "274A5E", say = { "One of them blinked. I swear it." } },
		{ from = 50, job = "read", at = { -46, -112 }, face = { -20, -100 }, wear = "robe", hat = "tied", coat = "4C4A66", hold = "open", say = { "Page nine: the wave has not moved." } },
		{ from = 75, route = { { 48, -138, 0, 3 }, { 56, -176, 0, 3 }, { 50, -204, 0, 3 }, { 56, -176 } }, wear = "cloak", hat = "hood", coat = "5E2A36", hold = "lantern", say = { "My great-grandfather is the third from the left." } },
		{ from = 100, job = "talk", at = { -30, -220 }, face = { 0, -190 }, wear = "armour", hat = "bare", beard = true, coat = "3C4658", say = { "Something very large sleeps behind that gate." } },
	},
	-- only for tools/world/look.luau
	preview = {
		size = { 1280, 720 },
		light = "winter",
		cams = {
			{ name = "arrive", p = { 0, 11.5, 97 }, l = { 0, 9, 40 }, f = 70, focus = { 0, 0, 20 } },
			{ name = "fight", p = { 0, 14, -8 }, l = { 0, 19, -90 }, f = 70, focus = { 0, 0, -90 } },
			{ name = "side", p = { 76, 13, -40 }, l = { 150, 14, -74 }, f = 70, focus = { 110, 0, -60 } },
			{ name = "last", p = { 0, 14, -126 }, l = { 0, 24, -230 }, f = 70, focus = { 0, 0, -190 } },
			{ name = "above", p = { -90, 330, 210 }, l = { 10, 0, -130 }, f = 60, focus = { 0, 0, -90 }, shadow = 360 },
			{ name = "left", p = { 20, 12, 84 }, l = { -60, 14, 40 }, f = 70, focus = { -30, 0, 60 } },
		},
	},
}
