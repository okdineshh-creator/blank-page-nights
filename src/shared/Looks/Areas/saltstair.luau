--!strict
-- Saltstair Harbor: a bright day by the sea, with teal haze over the water.
return {
	seed = 47,
	light = {
		base = "day", brightness = 2.5, outdoor = "5E7A98", top = "2A220E",
		air = { density = 0.3, haze = 1.7, color = "BFE9E8", decay = "8FD0DA" },
		tone = { saturation = 0.16, tint = "FAFFFB" },
	},
	life = {
		scraps = { count = 16, colors = { "FFFDF4", "F6E6C8", "BFE9E8" }, size = { 0.5, 0.04, 0.36 }, fall = 0.9, drift = 3, wind = 2.6, neon = false },
		seeds = { rate = 4, colors = { "FFFFFF", "D8FBF6" }, size = 0.14, rise = 0.12, wind = 1.6, glow = 0.3 },
		motes = { rate = 3, colors = { "FFF0B8", "BFF3EE" }, size = 0.22, rise = 0.25, wind = 0.3, glow = 0.9 },
	},
	talk = { "The sea holds you up. Mostly salt.", "Ahoy, ink knight!", "Mind the gulls!", "Look up! Nice ships, right?", "Smell that? Fish and freedom." },
	people = {
		-- the arrival deck
		{ job = "sell", at = { 29.6, 62 }, face = { 0, 62 }, coat = "2D7FA6", trim = "FFF6E2", hat = "wide", say = { "Fresh fish! Jumped in by themselves!", "Salt? It is free. Look around." } },
		{ job = "fish", at = { -36.4, 66, -0.3 }, face = { -60, 66 }, coat = "F6D27A", hat = "wide", hatColor = "E4573F", hold = "rod", say = { "They leap over my line. Rude." } },
		{ job = "signal", at = { 17, 40 }, face = { 0, 66 }, coat = "FFF6E2", trim = "E4573F", hat = "cap", hatColor = "2D7FA6", hold = "flags", say = { "That means: go get them!", "That means: lunch." } },
		{ job = "talk", at = { -15, 47 }, face = { -12, 49 }, coat = "2B5C84", trim = "F4B942", hat = "tall", hatColor = "2B5C84", size = 1.1, say = { "I once steered a ship up a chain.", "Biggest wave? This tall. No, taller." } },
		{ job = "talk", at = { -12, 49.4 }, face = { -15, 47 }, coat = "E4573F", hat = "bun" },
		{ route = { { -17, 52 }, { -22, 72 }, { -8, 84 }, { 10, 82 }, { 20, 68 }, { 14, 50 } }, coat = "1E8C86", trim = "F4B942", hat = "cap", hold = "crate", say = { "Heavy! Coming through!", "Where does this one go?" } },
		{ job = "guard", at = { -13, 24 }, face = { 0, 60 }, coat = "2B5C84", trim = "F4B942", hat = "tall", hatColor = "E4573F", size = 1.1, say = { "Turn the wheel, break the wall!", "Planks from forty ships. Good luck." } },
		{ cat = true, at = { 22, 57 }, face = { 27, 62 }, coat = "FFFDF4", trim = "E2A05A" },
		-- home again
		{ from = 25, route = { { 57, -12, 0, 2 }, { 57, -104, 0, 3 } }, coat = "E4573F", hat = "paper", hold = "crate", say = { "The harbour is open again!" } },
		{ from = 25, job = "dance", at = { -57, -8 }, face = { 0, -40 }, coat = "F6D27A", hat = "wide", say = { "My sea! My lovely sea!" } },
		{ from = 25, job = "fish", at = { -26, -8, -0.3 }, face = { -40, 0 }, coat = "2D7FA6", hat = "wide", hatColor = "F4B942", hold = "rod" },
		{ from = 50, route = { { -57, -104, 0, 2 }, { -57, -18, 0, 3 } }, coat = "1E8C86", hat = "tall", hold = "books" },
		{ from = 50, job = "signal", at = { 26, -118 }, face = { 0, -60 }, coat = "FFF6E2", trim = "2D7FA6", hat = "cap", hatColor = "E4573F", hold = "flags" },
		{ from = 75, job = "music", at = { 55, -150 }, face = { 0, -175 }, coat = "8E5478", hat = "wide", hold = "drum" },
		{ from = 75, job = "dance", at = { 57, -155 }, face = { 55, -150 }, coat = "F2A79C", hat = "bun" },
		{ from = 100, route = { { -54, -140 }, { -58, -176 }, { -52, -212 }, { -57, -176 } }, speed = 8, coat = "E4573F", hat = "cap", hold = "kite", size = 0.75 },
		{ from = 100, job = "talk", at = { 56, -206 }, face = { 0, -175 }, coat = "2B5C84", trim = "F4B942", hat = "tall", say = { "The light is turning again. Thank you." } },
	},
	-- only for tools/world/look.luau
	preview = {
		light = "harbor",
		cams = {
			{ name = "arrive", p = { 0, 12, 97 }, l = { 0, 12, 40 }, f = 70, focus = { 0, 0, 20 } },
			{ name = "fight", p = { 0, 14, -8 }, l = { 4, 16, -90 }, f = 70, focus = { 0, 0, -90 } },
			{ name = "last", p = { 0, 15, -112 }, l = { 0, 34, -230 }, f = 74, focus = { 0, 0, -180 } },
			{ name = "above", p = { -170, 150, 150 }, l = { 10, 0, -90 }, f = 60, focus = { 0, 0, -70 }, shadow = 330 },
		},
	},
}
