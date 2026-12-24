--!strict
-- Paperwood: a forest folded from red, gold and teal paper, in late morning light.
return {
	seed = 23,
	light = {
		base = "day", brightness = 3.1, top = "4C3414", outdoor = "9A94C0",
		air = { haze = 1.4, color = "FBE3C8", decay = "E8B890" },
		tone = { saturation = 0.18, tint = "FFF8EA" },
	},
	life = {
		scraps = { count = 26, colors = { "D8432F", "F6BC3E", "2B9C93", "FFF7E6" }, size = { 0.7, 0.05, 0.7 }, fall = 1.2, drift = 3.2, wind = 1.4, neon = false },
		seeds = { rate = 3, colors = { "FFF7E6", "FBD67E" }, size = 0.18, rise = 0.05, wind = 0.8, glow = 0.2 },
		motes = { rate = 3, colors = { "FFB59A", "FFE08A" }, size = 0.24, rise = 0.25, wind = 0.2, glow = 0.9 },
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
