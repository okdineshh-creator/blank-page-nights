--!strict
-- Chimewick: a night city built inside an open book. Dusk, lanterns, gold bells.
return {
	seed = 11,
	-- bits of paper in the air. fall below 0 rises
	weather = { count = 26, colors = { "FFF3D8", "F6E6C8", "FFE08A" }, size = { 0.5, 0.04, 0.36 }, fall = 1.6, drift = 2.5, wind = 0.8, neon = false },
	-- The light once the page is whole, and while it is blank. sun points at the sun, or at the moon when night is true
	full = {
		sun = { -0.6, 0.5, 0.62 }, night = true, brightness = 3, ambient = "6E649C", outdoor = "9D8FCB", shift = "FFB27A", shadow = 0.35,
		air = { density = 0.32, offset = 0.2, color = "B58AC4", decay = "5A3C90", glare = 0, haze = 1.8 },
		bloom = 0.5, tint = "FFF6EE", saturation = 0.12, contrast = 0.06,
	},
	wiped = {
		sun = { -0.6, 0.55, 0.62 }, night = false, brightness = 2, ambient = "8F8A9A", outdoor = "C9C4D2", shift = "000000", shadow = 0.5,
		air = { density = 0.34, offset = 0.1, color = "F3ECDD", decay = "E5DAC4", glare = 0, haze = 2.4 },
		bloom = 0.15, tint = "FFFDF6", saturation = -0.1, contrast = 0.1,
	},
	-- only for tools/world/look.luau
	preview = {
		size = { 1280, 720 },
		full = {
			top = "#1F1A52", mid = "#5A3C90", low = "#F09A86", under = "#3A2A58", sunDir = { -0.62, 0.3, 0.7 }, sun = "#FFB070", sunSize = 0, glow = 0.35,
			stars = 1, cloud = "#C987A8", cover = 0.3, ambient = "#A79BEA", bounce = "#7A5A86", ambientPower = 1.7, light = "#FFC58C", sunPower = 2.3,
			lightDir = { -0.6, 0.5, 0.62 }, fog = { "#A06F9E", 0.00085 }, bloom = 0.5, sat = 1.12, con = 1.04,
		},
		wiped = {
			top = "#E9E1D2", mid = "#F2EBDD", low = "#F8F3E8", under = "#E6DECE", sunDir = { -0.62, 0.3, 0.7 }, sun = "#FFFFFF", sunSize = 0, glow = 0,
			stars = 0, cloud = "#FFFFFF", cover = 0.2, ambient = "#D9D6E8", bounce = "#CFC6BC", ambientPower = 1.35, light = "#FFF6E8", sunPower = 1.15,
			lightDir = { -0.6, 0.55, 0.62 }, fog = { "#F1EADC", 0.0009 }, bloom = 0, sat = 1, con = 1.02,
		},
		cams = {
			{ name = "arrive", p = { 0, 11.5, 95 }, l = { 0, 7, 55 }, f = 70, focus = { 0, 0, 0 } },
			{ name = "hub", p = { 62, 46, 132 }, l = { -6, 8, 44 }, f = 62, focus = { 0, 0, 30 } },
			{ name = "fight", p = { 0, 14, -8 }, l = { 6, 14, -90 }, f = 70, focus = { 0, 0, -100 } },
			{ name = "above", p = { -190, 190, 190 }, l = { 10, 0, -70 }, f = 60, focus = { 0, 0, -60 }, shadow = 330 },
			{ name = "back", p = { 0, 13, 30 }, l = { 0, 24, 110 }, f = 70, focus = { 0, 0, 90 } },
			{ name = "ring4", p = { -30, 14, -128 }, l = { 40, 26, -215 }, f = 70, focus = { 20, 0, -170 } },
		},
	},
}
