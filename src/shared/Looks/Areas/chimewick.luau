--!strict
-- Chimewick: a half-timbered town built inside an open book. The square stands in clear daylight. The streets behind the
-- barrier start as a white page and warm up to a golden evening as the waves are cleared.
return {
	seed = 11,
	square = { base = "day" },
	light = { base = "sunset" },
	-- what drifts in the air: src/shared/Looks/Areas/Air.luau
	life = {
		scraps = { count = 18, colors = { "FFF6E2", "F6E6C8", "FFE08A" }, size = { 0.5, 0.04, 0.36 }, fall = 1.4, drift = 2.5, wind = 1.6, neon = false },
		seeds = { rate = 6, colors = { "FFFFFF", "FFF3C8" }, size = 0.16, rise = 0.05, wind = 0.9, glow = 0.2 },
		motes = { rate = 3, colors = { "FFE9A0", "FFC861" }, size = 0.22, rise = 0.25, wind = 0.2, glow = 0.9 },
	},
	-- only for tools/world/look.luau
	preview = {
		size = { 1280, 720 },
		light = "day",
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
