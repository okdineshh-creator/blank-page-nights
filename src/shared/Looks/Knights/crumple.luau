--!strict
-- Crumple: a page that somebody threw away, folded itself together again and came back angry. All corners and creases, two
-- burnt holes for eyes and a jaw that snaps like a trap. It skitters on four folded legs and spins at you like a thrown star.
local Kit = require(script.Parent.Parent.Parent.Kit)

return function(s: Kit.Builder)
	s:palette({ page = "F2E9D3", fold = "CDBF9F", ink = "1B1722", glow = "C8412F" })
	s.info.height, s.info.radius = 2.3, 0.9

	s:bone("All", "Root", { 0, 0, 0 })
	s:bone("Body", "All", { 0, 1.1, 0 })
	s:bone("Jaw", "Body", { 0, -0.12, 0.5 })
	s:wedge("Body", { 1.5, 0.95, 1.75 }, { 0, 0.35, 0 }, "page")
	s:wedge("Body", { 1.02, 0.8, 0.9 }, { 0, 0.36, 1.02 }, "fold", { rot = { 0, 180, 0 }, d = 2 })
	s:wedge("Jaw", { 1.3, 0.42, 1.6 }, { 0, -0.24, -0.52 }, "fold", { rot = { 0, 0, 180 } })
	s:box("Body", { 1.1, 0.16, 1.3 }, { 0, -0.13, -0.02 }, "ink", { line = false, shadow = false, d = 2 })
	s:mirror(function(side, L)
		s:cone("Body", 0.1, 0.36, { side * 0.42, -0.02, -0.72 }, "ink", { rot = { 180, 0, 0 }, line = false, shadow = false, d = 2 })
		s:box("Body", { 0.5, 0.07, 0.17 }, { side * 0.36, 0.27, -0.2 }, "glow", { mat = "neon", rot = { -28, side * -44, 0 }, line = false, shadow = false })
		s:cone("Body", 0.24, 1.45, { side * 0.48, 0.34, 0.52 }, "page", { rot = { 30, 0, side * -20 } })
		s:bone("Leg" .. L, "All", { side * 0.6, 0.95, -0.4 })
		s:bone("Back" .. L, "All", { side * 0.6, 0.95, 0.5 })
		for _, name in { "Leg" .. L, "Back" .. L } do
			s:box(name, { 0.13, 1.12, 0.34 }, { side * 0.3, -0.42, 0 }, "fold", { rot = { 0, 0, side * 33 }, shadow = false })
		end
	end)

	s:clip("idle", { length = 1, loop = true, waves = { { "Body", "ry", 9, 1 }, { "Body", "y", 0.05, 0.5 }, { "Jaw", "rx", 12, 0.25 } } })
	s:clip("walk", {
		length = 0.28, loop = true,
		waves = {
			{ "Body", "ry", 11, 0.28 }, { "Body", "y", 0.07, 0.14 }, { "Jaw", "rx", 14, 0.14 }, { "LegL", "rx", 42, 0.28 }, { "LegR", "rx", 42, 0.28, 0.5 },
			{ "BackL", "rx", 42, 0.28, 0.5 }, { "BackR", "rx", 42, 0.28 },
		},
	})
	-- it unfolds out of the ground
	s:clip("spawn", {
		length = 0.5,
		keys = {
			All = { { 0, 0, 0, 0, y = -2.4 }, { 0.2, 0, 0, 0, y = 1.1, e = "out" }, { 0.38, 0, 0, 0, y = 0, e = "in" }, { 0.5, 0, 0, 0 } },
			Body = { { 0, 80, 0, 180 }, { 0.24, -30, 0, 40, e = "out" }, { 0.4, 10, 0, 0, e = "in" }, { 0.5, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.3, -46, 0, 0 }, { 0.5, 0, 0, 0, e = "snap" } },
		},
	})
	-- folds up tight, flies flat and spinning, and snaps shut where it lands
	s:clip("attack", {
		length = 0.9, hit = 0.6,
		keys = {
			All = { { 0, 0, 0, 0 }, { 0.22, 0, -40, 0, y = -0.35, e = "out" }, { 0.42, 0, 420, 0, y = 1.5, z = -0.4 }, { 0.6, 0, 720, 0, y = 0, z = -0.9, e = "in" }, { 0.9, 0, 720, 0, z = -0.9 } },
			Body = { { 0, 0, 0, 0 }, { 0.22, 26, 0, 0, e = "out" }, { 0.42, 4, 0, 14 }, { 0.6, 30, 0, 0, y = -0.35, e = "in" }, { 0.9, 34, 0, 0, y = -0.5 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.44, -58, 0, 0, e = "out" }, { 0.6, 4, 0, 0, e = "snap" } },
			LegL = { { 0, 0, 0, 0 }, { 0.3, 0, 0, -70 }, { 0.6, 0, 0, 0 } }, LegR = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 70 }, { 0.6, 0, 0, 0 } },
			BackL = { { 0, 0, 0, 0 }, { 0.3, 0, 0, -70 }, { 0.6, 0, 0, 0 } }, BackR = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 70 }, { 0.6, 0, 0, 0 } },
		},
	})
	s:clip("hurt", { length = 0.25, keys = { Body = { { 0, 0, 0, 0 }, { 0.06, -20, 24, -24, y = 0.25, e = "snap" }, { 0.25, 0, 0, 0 } } } })
	s:clip("fall", { length = 0.45, hold = true, keys = { All = { { 0, 0, 0, 0 }, { 0.14, 50, 120, 60, y = 1.6, e = "out" }, { 0.45, 160, 300, 150, y = -2.2, e = "in" } } } })
	s:clip("cheer", { length = 0.6, keys = { All = { { 0, 0, 0, 0 }, { 0.25, 0, 180, 0, y = 0.8, e = "out" }, { 0.5, 0, 360, 0, e = "in" } } } })
end
