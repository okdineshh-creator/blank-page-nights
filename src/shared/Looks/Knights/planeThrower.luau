--!strict
-- Plane Thrower: a courier who has not slept for days, with a great folded sail of parchment on his back and a dart in his glove.
-- Habit: checks the pocket watch, does not believe it, shakes it, pulls himself together.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)
local Human = require(script.Parent.Parts.human)

local PAPER, RED, TEAL = Color3.fromHex("D8C7A0"), Color3.fromHex("B03A44"), Color3.fromHex("5F8F98")

return function(s: Kit.Builder)
	s:palette({
		skin = "C49A7C", shade = "7C584A", coat = "24424B", coatDeep = "14252C", parch = "B9A984", parchDeep = "857656", wine = "6E1E28", wineDeep = "42131B",
		brass = "96703E", iron = "3A3D42", leather = "3B2A26", leatherDeep = "241A1A", hair = "A08A62", eye = "7DB6AC", glow = "BFE8DE", lens = "2F8078", ink = "17131C",
	})
	s.info.height = 5.8

	s:bone("Hips", "Root", { 0, 2.36, 0 })
	s:bone("Chest", "Hips", { 0, 0.6, 0 })
	s:bone("Neck", "Chest", { 0, 1.0, 0 })
	s:bone("Head", "Neck", { 0, 0.06, -0.05 })

	-- a long flying coat, closed over the chest with brass hooks
	s:ball("Hips", { 0.92, 0.74, 0.76 }, { 0, 0.04, 0 }, "coatDeep")
	s:ball("Chest", { 0.94, 1.0, 0.74 }, { 0, -0.04, 0 }, "coat")
	s:ball("Chest", { 1.2, 1.1, 0.86 }, { 0, 0.48, 0 }, "coat")
	s:cyl("Hips", 0.98, 0.2, { 0, 0.26, 0 }, "leatherDeep")
	s:box("Hips", { 0.26, 0.26, 0.12 }, { 0, 0.26, -0.48 }, "brass", { mat = "metal", rot = { 0, 0, 45 }, d = 2 })
	s:mirror(function(side)
		s:tri("Chest", { side * 0.56, 0.98, -0.2 }, { side * 0.06, 0.72, -0.46 }, { side * 0.04, -0.16, -0.46 }, 0.09, "coatDeep")
		s:tri("Chest", { side * 0.14, 0.98, -0.34 }, { side * 0.52, 0.94, -0.14 }, { side * 0.5, 1.4, -0.04 }, 0.08, "wineDeep")
		-- skirt of the coat, split for running
		s:tri("Hips", { side * 0.12, 0.22, -0.42 }, { side * 0.54, 0.22, -0.06 }, { side * 0.62, -1.34, -0.3 }, 0.08, "coat")
		s:tri("Hips", { side * 0.52, 0.22, -0.1 }, { side * 0.5, 0.22, 0.34 }, { side * 0.74, -1.5, 0.24 }, 0.08, "coatDeep")
		s:tri("Hips", { side * 0.5, 0.22, 0.28 }, { side * 0.02, 0.22, 0.46 }, { side * 0.34, -1.62, 0.6 }, 0.08, "coat", { d = 2 })
	end)
	for i = 0, 2 do
		s:box("Chest", { 0.26, 0.05, 0.08 }, { 0, 0.52 - i * 0.24, -0.47 }, "brass", { mat = "metal", d = if i == 0 then 2 else 3 })
	end
	s:box("Chest", { 0.11, 1.5, 0.08 }, { 0.02, 0.3, -0.44 }, "leather", { rot = { 6, 0, 40 }, d = 2 })

	-- wine red scarf with a long torn end
	s:cyl("Neck", 0.62, 0.28, { 0, -0.02, 0 }, "wine")
	s:ball("Neck", { 0.28, 0.3, 0.28 }, { 0.28, -0.06, 0.2 }, "wine", { d = 2 })
	local scarf = s:chain("Scarf", "Neck", 3, { 0.3, -0.06, 0.3 }, { 0, -0.62, 0 }, { -40, 0, 14 })
	for i, name in scarf do
		if i < 3 then
			s:box(name, { 0.34 - i * 0.03, 0.66, 0.06 }, { 0, -0.3, 0 }, if i == 2 then "wineDeep" else "wine")
		else
			s:tri(name, { -0.14, 0.04, 0 }, { 0.14, 0.04, 0 }, { 0.12, -0.72, 0 }, 0.06, "wine")
			s:tri(name, { -0.14, 0.04, 0 }, { 0.02, 0.04, 0 }, { -0.12, -0.46, 0 }, 0.05, "wine", { d = 2 })
		end
	end
	s:sway(scarf, { stiff = 40, damp = 5, lift = 84, wind = 12 })

	-- the sail on his back: two folded wings on a dark keel, inked with old routes
	s:bone("Wing", "Chest", { 0, 0.42, 0.5 }, { 9, 0, 0 })
	s:tri("Wing", { 0, 2.7, 0.02 }, { 0, -1.2, 0.02 }, { 0, -1.5, 0.66 }, 0.09, "coatDeep")
	s:tube("Wing", { { 0, 2.76, 0 }, { 0, -1.5, 0 } }, 0.09, 0.15, "leatherDeep")
	s:mirror(function(side, L)
		s:bone("Wing" .. L, "Wing", { 0, 0, 0 }, { 0, side * -18, 0 })
		local w = "Wing" .. L
		s:tri(w, { 0, 2.74, 0 }, { 0, -0.9, 0 }, { side * 1.7, -1.5, 0 }, 0.06, "parch")
		s:tri(w, { side * 0.02, 1.7, -0.05 }, { side * 0.02, -0.9, -0.05 }, { side * 0.86, -1.3, -0.04 }, 0.05, "parchDeep")
		-- a trailing edge torn into points
		for i, p in { { 0.02, -0.88, 0.62, -1.1, 0.34, -1.72 }, { 0.6, -1.08, 1.18, -1.3, 0.98, -2.0 }, { 1.16, -1.28, 1.7, -1.5, 1.72, -2.24 } } do
			s:tri(w, { side * p[1], p[2], 0 }, { side * p[3], p[4], 0 }, { side * p[5], p[6], 0.06 }, 0.06, if i == 3 then "wine" else "parch")
		end
		s:tube(w, { { 0, 2.76, 0 }, { side * 1.72, -1.5, 0 } }, 0.08, 0.07, "leather")
		s:cone(w, 0.08, 0.5, { side * 1.7, -1.46, 0 }, "brass", { mat = "metal", rot = { 180, 0, side * 22 } })
		-- lines of ink: a road and three stops
		s:tube(w, { { side * 0.18, 1.3, 0.05 }, { side * 0.42, 0.5, 0.05 }, { side * 0.36, -0.3, 0.05 }, { side * 1.02, -1.0, 0.05 } }, 0.05, 0.05, "wineDeep", { d = 2, shadow = false })
		s:ball(w, { 0.14, 0.14, 0.09 }, { side * 0.42, 0.5, 0.05 }, "wineDeep", { d = 3, shadow = false })
		s:ball(w, { 0.14, 0.14, 0.09 }, { side * 0.36, -0.3, 0.05 }, "wineDeep", { d = 3, shadow = false })
	end)
	s:cyl("Wing", 0.32, 0.2, { 0, 0.1, -0.08 }, "brass", { mat = "metal", rot = { 90, 0, 0 }, d = 2 })

	s:mirror(function(side, L)
		local big = side > 0
		s:bone("Arm" .. L, "Chest", { side * 0.64, 0.74, 0 }, { 4, 0, side * 14 })
		s:ball("Arm" .. L, { 0.54, 0.52, 0.58 }, { side * 0.02, 0.02, 0 }, "coat")
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.04, -0.78, 0 } }, 0.38, 0.32, "coat")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -0.78, 0 }, { if big then 74 else 34, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.6, 0 } }, 0.32, 0.28, "coatDeep")
		if big then
			-- the throwing arm: a falconer's glove in iron and leather up to the elbow
			s:cone("Fore" .. L, 0.34, 0.86, { 0, -0.66, 0 }, "leather", { rot = { 0, 0, 0 } })
			for i = 0, 2 do
				s:tri("Fore" .. L, { side * 0.2, -0.06 - i * 0.22, -0.2 }, { side * 0.2, -0.06 - i * 0.22, 0.2 }, { side * 0.44, 0.16 - i * 0.2, 0 }, 0.08, "iron", { mat = "metal", d = if i == 0 then 1 else 2 })
			end
			s:ball("Arm" .. L, { 0.66, 0.4, 0.7 }, { side * 0.06, 0.12, 0 }, "iron", { mat = "metal" })
			s:tri("Arm" .. L, { side * 0.02, 0.26, -0.3 }, { side * 0.02, 0.26, 0.3 }, { side * 0.62, 0.36, 0 }, 0.1, "iron", { mat = "metal" })
			s:tri("Arm" .. L, { side * 0.1, 0.04, -0.32 }, { side * 0.1, 0.04, 0.32 }, { side * 0.58, -0.18, 0 }, 0.09, "brass", { mat = "metal", d = 2 })
		else
			s:cyl("Fore" .. L, 0.4, 0.2, { 0, -0.5, 0 }, "parchDeep")
		end
		local g = if big then 1.25 else 1
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.76, 0 })
		s:ball("Hand" .. L, { 0.3 * g, 0.36 * g, 0.32 * g }, { 0, 0, 0 }, if big then "leather" else "leatherDeep")
		s:ball("Hand" .. L, { 0.12 * g, 0.24 * g, 0.12 * g }, { side * -0.14 * g, 0.03, -0.09 * g }, if big then "leather" else "leatherDeep", { rot = { 20, 0, side * 30 }, d = 3 })
		-- long legs in tall riding boots
		s:bone("Leg" .. L, "Hips", { side * 0.26, -0.04, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { 0, -1.0, -0.04 } }, 0.48, 0.36, "leatherDeep")
		s:tube("Leg" .. L, { { 0, -0.86, -0.04 }, { 0, -1.94, 0.02 } }, 0.42, 0.31, "leather")
		s:tri("Leg" .. L, { -0.18, -0.72, -0.24 }, { 0.18, -0.72, -0.24 }, { 0, -1.36, -0.18 }, 0.1, "iron", { mat = "metal" })
		s:cyl("Leg" .. L, 0.46, 0.12, { 0, -0.84, -0.03 }, "brass", { mat = "metal", d = 2 })
		s:bone("Foot" .. L, "Leg" .. L, { 0, -2.02, 0 })
		s:ball("Foot" .. L, { 0.3, 0.32, 0.4 }, { 0, -0.04, 0.0 }, "leather")
		s:wedge("Foot" .. L, { 0.3, 0.26, 0.62 }, { 0, -0.15, -0.32 }, "leather")
		s:box("Foot" .. L, { 0.3, 0.07, 0.8 }, { 0, -0.27, -0.2 }, "ink", { d = 2 })
	end)

	-- satchel of sealed letters and the watch he keeps looking at
	s:bone("Bag", "Hips", { -0.52, 0.2, 0.1 }, { 0, 0, -6 })
	s:box("Bag", { 0.32, 0.64, 0.76 }, { -0.12, -0.34, 0 }, "leather")
	s:box("Bag", { 0.36, 0.34, 0.8 }, { -0.14, -0.14, 0 }, "leatherDeep", { d = 2 })
	s:box("Bag", { 0.08, 0.14, 0.14 }, { -0.34, -0.26, 0 }, "brass", { mat = "metal", d = 3 })
	for i, p in { { -0.2, 0.3, -14 }, { 0.02, 0.4, 6 }, { 0.22, 0.26, 18 } } do
		s:cyl("Bag", 0.15, 0.66, { -0.1, p[2] - 0.22, p[1] }, "parch", { rot = { p[3], 0, 0 }, d = if i == 2 then 1 else 2 })
	end
	s:sway({ "Bag" }, { stiff = 70, damp = 6, lift = 24, wind = 2 })
	s:bone("Watch", "HandL", { 0, -0.1, -0.1 }, { -34, 0, 0 })
	s:cyl("Watch", 0.44, 0.1, { 0, -0.26, -0.1 }, "brass", { mat = "metal", rot = { 90, 0, 0 } })
	s:cyl("Watch", 0.34, 0.12, { 0, -0.26, -0.1 }, "lens", { mat = "neon", rot = { 90, 0, 0 } })
	s:box("Watch", { 0.035, 0.15, 0.05 }, { 0, -0.21, -0.18 }, "ink", { d = 2 })
	s:box("Watch", { 0.11, 0.035, 0.05 }, { 0.04, -0.26, -0.18 }, "ink", { d = 2 })
	s:cyl("Watch", 0.04, 0.16, { 0, 0.02, -0.06 }, "brass", { mat = "metal", d = 2 })

	-- head: tired eyes, a flying cap with cheek plates, goggles pushed up
	s:cyl("Neck", 0.32, 0.4, { 0, 0.04, 0 }, "shade", { d = 2 })
	Human.head(s, 0.94, { skin = "skin", shade = "shade", eye = "eye", brow = "hair", jaw = 0.92, tilt = 5, open = 0.92, on = "full", ears = false })
	s:ball("Head", { 0.86, 0.72, 0.94 }, { 0, 0.74, 0.08 }, "leather")
	s:ball("Head", { 0.76, 0.72, 0.5 }, { 0, 0.44, 0.26 }, "leather", { d = 2 })
	s:mirror(function(side)
		s:tri("Head", { side * 0.42, 0.78, -0.24 }, { side * 0.42, 0.74, 0.24 }, { side * 0.36, 0.12, -0.08 }, 0.09, "leather")
		s:cyl("Head", 0.3, 0.2, { side * 0.19, 0.9, -0.36 }, "brass", { mat = "metal", rot = { 66, side * -10, 0 } })
		s:cyl("Head", 0.21, 0.24, { side * 0.19, 0.9, -0.365 }, "lens", { mat = "neon", rot = { 66, side * -10, 0 }, d = 2 })
		-- tufts that escaped from the cap
		s:tri("Head", { side * 0.2, 0.26, 0.38 }, { side * 0.02, 0.26, 0.42 }, { side * 0.2, -0.1, 0.56 }, 0.07, "hair", { shadow = false, line = false, d = 2 })
	end)
	s:tri("Head", { -0.06, 0.8, -0.4 }, { 0.13, 0.8, -0.4 }, { 0.16, 0.56, -0.48 }, 0.05, "hair", { shadow = false, line = false })
	s:tri("Head", { 0.12, 0.8, -0.39 }, { 0.28, 0.78, -0.35 }, { 0.32, 0.6, -0.42 }, 0.05, "hair", { shadow = false, line = false, d = 2 })
	s:cyl("Head", 0.94, 0.1, { 0, 0.84, 0.06 }, "leatherDeep", { rot = { -10, 0, 0 }, d = 2 })
	s:mask("Head", { 0.8, 0.94, 0.5 }, { 0, 0.46, -0.24 }, { glow = "glow", drop = 0 })

	-- the next dart: parchment folded hard round an iron keel
	s:bone("Dart", "HandR", { 0, 0.06, -0.3 }, { 0, 0, 0 })
	s:mirror(function(side)
		s:tri("Dart", { 0, 0, -1.1 }, { 0, 0, 0.66 }, { side * 0.5, 0.12, 0.82 }, 0.05, "parch")
		s:tri("Dart", { side * 0.02, 0.03, -0.3 }, { side * 0.02, 0.03, 0.62 }, { side * 0.26, 0.1, 0.72 }, 0.06, "wine", { d = 2 })
	end)
	s:tri("Dart", { 0, 0, -1.1 }, { 0, 0, 0.66 }, { 0, -0.28, 0.66 }, 0.06, "iron", { mat = "metal" })
	s:cone("Dart", 0.06, 0.34, { 0, 0, -1.0 }, "brass", { mat = "metal", rot = { -90, 0, 0 }, d = 2 })
	s:trail("HandR", { 0, 0.3, 0 }, { 0, -0.7, 0 }, "D8C7A0")
	s:socket("Hand", "Dart", { 0, 0, -0.4 })
	s:socket("Mouth", "Head", { 0, 0.2, -0.56 })
	s:socket("Top", "Head", { 0, 1.5, 0 })

	-- ───── clips ─────
	s:clip("idle", {
		length = 5, loop = true,
		waves = { { "Hips", "y", 0.05, 1.25 }, { "Chest", "rx", 2, 1.25, 0.2 }, { "Wing", "rx", 2, 1.25, 0.3 }, { "FootR", "rx", 7, 0.3125 }, { "Dart", "rz", 5, 2.5 } },
		keys = {
			-- looks at the watch, does not believe it, shakes it, looks again, pulls himself together
			ArmL = { { 0, 0, 0, 0 }, { 1.2, 0, 0, 0 }, { 1.5, 52, 0, 26, e = "back" }, { 2.1, 50, 0, 26 }, { 2.9, 50, 0, 26 }, { 3.3, 0, 0, 0 }, { 5, 0, 0, 0 } },
			ForeL = { { 0, 0, 0, 0 }, { 1.2, 0, 0, 0 }, { 1.5, 62, 0, 0, e = "back" }, { 2.1, 62, 0, 0 }, { 2.18, 84, 0, 0 }, { 2.26, 52, 0, 0 }, { 2.34, 84, 0, 0 }, { 2.42, 52, 0, 0 }, { 2.5, 64, 0, 0 }, { 2.9, 64, 0, 0 }, { 3.3, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.5, 6, -24, 0 }, { 1.0, 6, -24, 0 }, { 1.4, -14, 22, 0, e = "back" }, { 2.1, -14, 22, 0 }, { 2.5, -18, 22, 6 }, { 2.85, -18, 22, 6 }, { 3.0, 18, 0, 0, e = "back" }, { 3.5, 4, 0, 0 }, { 4.4, 0, 0, 0 } },
			Hips = { { 0, 0, 0, 0 }, { 2.85, 0, 0, 0 }, { 3.0, 0, 0, 0, y = 0.34, e = "out" }, { 3.16, 0, 0, 0, y = -0.1, e = "in" }, { 3.4, 0, 0, 0 } },
			ArmR = { { 0, 0, 0, 0 }, { 2.9, 0, 0, 0 }, { 3.05, 30, 0, 30, e = "out" }, { 3.5, 0, 0, 0 }, { 5, 0, 0, 0 } },
		},
		faces = { { 0, "open" }, { 2.9, "hurt" }, { 3.4, "open" } }, cues = { { 1.5, "tick" }, { 1.8, "tick" }, { 2.1, "tick" } },
	})
	-- runs with both arms out like wings, banking left and right
	Moves.walk(s, {
		time = 0.4, stride = 46, bob = 0.16, arms = 0, lean = 16, sway = 5, hold = { "ArmL", "ArmR", "ForeL", "ForeR" },
		waves = {
			{ "ArmL", "rz", -58, 100, 0.25 }, { "ArmR", "rz", 58, 100, 0.25 }, { "ForeL", "rx", -26, 100, 0.25 }, { "ForeR", "rx", -40, 100, 0.25 },
			{ "ArmL", "ry", 0, 1 }, { "Chest", "rz", 15, 1.6 }, { "Head", "rz", -10, 1.6 }, { "Wing", "rx", 3, 0.2 },
		},
	})
	-- the pitcher's wind-up: a leg in the air, the whole back turned, then everything goes up in one throw
	s:clip("attack", {
		length = 2.2, hit = 1,
		keys = {
			Hips = {
				{ 0, 0, 0, 0 }, { 0.2, 12, -74, 0, y = 0.1, z = 0.35, e = "out" }, { 0.32, 16, -86, 0, y = 0.14, z = 0.45 }, { 0.42, -16, 40, 0, y = -0.24, z = -0.7, e = "in" }, { 0.52, -22, 64, 0, y = -0.3, z = -0.8, e = "out" },
				{ 0.78, 0, 6, 0, z = -0.4 }, { 0.98, 0, 0, 0, y = -0.16, z = -0.3 }, { 1.1, 0, 0, 0, y = 0.5, z = -0.2, e = "out" }, { 1.24, 0, 0, 0, y = -0.1, z = -0.1, e = "in" }, { 1.46, 0, 0, 0, y = 0.4, e = "out" }, { 1.6, 0, 0, 0, y = -0.1, e = "in" }, { 1.84, 0, 0, 0 },
			},
			Chest = { { 0, 0, 0, 0 }, { 0.32, 20, -16, 0, e = "out" }, { 0.42, -16, 18, 0, e = "in" }, { 0.52, -28, 26, 0, e = "out" }, { 0.8, 10, 0, 0 }, { 1.7, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.32, 4, 70, 0, e = "out" }, { 0.42, 14, -30, 0, e = "in" }, { 0.56, 26, -40, 0 }, { 0.8, 34, 0, 0 }, { 0.98, -6, 0, 0, e = "in" }, { 1.7, 0, 0, 0 } },
			LegL = { { 0, 0, 0, 0 }, { 0.2, 88, 0, 14, e = "out" }, { 0.32, 98, 0, 18 }, { 0.42, 38, 0, -4, e = "in" }, { 0.6, 40, 0, -4 }, { 0.85, 0, 0, 0 } },
			FootL = { { 0, 0, 0, 0 }, { 0.24, -34, 0, 0 }, { 0.42, -20, 0, 0, e = "in" }, { 0.6, -20, 0, 0 }, { 0.85, 0, 0, 0 } },
			LegR = { { 0, 0, 0, 0 }, { 0.32, -10, 0, 0 }, { 0.42, -34, 0, 6, e = "in" }, { 0.6, -36, 0, 6 }, { 0.85, 0, 0, 0 } },
			FootR = { { 0, 0, 0, 0 }, { 0.42, 34, 0, 0, e = "in" }, { 0.6, 30, 0, 0 }, { 0.85, 0, 0, 0 } },
			ArmR = { { 0, 0, 0, 0 }, { 0.2, -58, 0, 50, e = "out" }, { 0.32, -72, 0, 64 }, { 0.42, 158, 0, 10, e = "in" }, { 0.54, 74, 0, -50, e = "out" }, { 0.8, 20, 0, 0 }, { 0.98, 40, 0, 20 }, { 1.12, 150, 0, 24, e = "out" }, { 1.44, 150, 0, 24 }, { 1.66, 26, 0, -52 }, { 1.84, 30, 0, -52 }, { 2.1, 0, 0, 0 } },
			ForeR = { { 0, 0, 0, 0 }, { 0.32, 10, 0, 0 }, { 0.42, -66, 0, 0, e = "in" }, { 0.54, -40, 0, 0 }, { 0.9, 0, 0, 0 }, { 1.12, -40, 0, 0 }, { 1.44, -40, 0, 0 }, { 1.7, 20, 0, 0 }, { 2.1, 0, 0, 0 } },
			ArmL = { { 0, 0, 0, 0 }, { 0.2, 86, 0, -34, e = "out" }, { 0.32, 98, 0, -40 }, { 0.42, -30, 0, -30, e = "in" }, { 0.56, -40, 0, -40 }, { 0.8, 116, 0, 30 }, { 0.98, 116, 0, 30 }, { 1.12, 150, 0, -24, e = "out" }, { 1.44, 150, 0, -24 }, { 1.8, 0, 0, 0 } },
			ForeL = { { 0, 0, 0, 0 }, { 0.32, -24, 0, 0 }, { 0.42, 40, 0, 0 }, { 0.8, 50, 0, 0 }, { 1.12, -10, 0, 0 }, { 1.8, 0, 0, 0 } },
			Wing = { { 0, 0, 0, 0 }, { 0.32, -8, 0, 0 }, { 0.44, 14, 0, 0, e = "in" }, { 0.6, -6, 0, 0 }, { 0.8, 0, 0, 0 } },
			-- the plane leaves his hand, the next one comes out of the bag
			Dart = { { 0, 0, 0, 0 }, { 0.41, 0, 0, 0 }, { 0.6, 0, 0, 0, z = -15, e = "lin" }, { 0.61, 0, 0, 0, z = -60, e = "hold" }, { 1.72, 0, 0, 0, z = 0.4, e = "hold" }, { 1.9, 0, 0, 0 } },
		},
		faces = { { 0, "open" }, { 0.1, "angry" }, { 0.8, "open" }, { 1.0, "happy" }, { 1.8, "open" } },
		cues = { { 0.1, "whoosh" }, { 0.42, "throw" }, { 1.24, "step" }, { 1.6, "step" } },
	})
	Moves.hits(s, { low = 1.64, fall = "front", hurt = { Wing = { { 0, 0, 0, 0 }, { 0.08, 24, 0, 0, e = "out" }, { 0.2, -8, 0, 0 }, { 0.36, 0, 0, 0 } } }, launch = { Dart = { { 0, 0, 0, 0 }, { 0.3, 140, 0, 0 }, { 1, 0, 0, 0 } } } })
	-- glides in on his own wings and lands on the run
	s:clip("spawn", {
		length = 1.1, fade = 0,
		keys = {
			Root = { { 0, 0, 0, 0, y = 13, z = 13 }, { 0.62, 0, 0, 0, y = 0.4, z = 0.9, e = "in" }, { 0.74, 0, 0, 0, e = "out" } },
			Hips = { { 0, -76, 0, 24 }, { 0.3, -70, 0, -18 }, { 0.56, -30, 0, 0 }, { 0.68, 22, 0, 0, y = -0.3, e = "out" }, { 0.86, -12, 0, 0, y = 0.06 }, { 1.05, 0, 0, 0 } },
			LegL = { { 0, -14, 0, -6 }, { 0.5, -10, 0, -6 }, { 0.66, 44, 0, 0, e = "out" }, { 0.86, -16, 0, 0 }, { 1.05, 0, 0, 0 } },
			LegR = { { 0, -6, 0, 6 }, { 0.5, -16, 0, 6 }, { 0.66, 14, 0, 0, e = "out" }, { 0.86, 20, 0, 0 }, { 1.05, 0, 0, 0 } },
			ArmL = { { 0, 20, 0, -74 }, { 0.6, 30, 0, -84 }, { 0.8, -20, 0, -50 }, { 1.05, 0, 0, 0 } }, ArmR = { { 0, 20, 0, 74 }, { 0.6, 30, 0, 84 }, { 0.8, -20, 0, 50 }, { 1.05, 0, 0, 0 } },
			ForeL = { { 0, -34, 0, 0 }, { 0.7, -30, 0, 0 }, { 1.0, 0, 0, 0 } }, ForeR = { { 0, -60, 0, 0 }, { 0.7, -50, 0, 0 }, { 1.0, 0, 0, 0 } },
			Head = { { 0, 62, 0, 0 }, { 0.5, 34, 0, 0 }, { 0.68, -20, 0, 0, e = "out" }, { 1.05, 0, 0, 0 } },
		},
		faces = { { 0, "happy" }, { 0.6, "hurt" }, { 0.95, "open" } }, cues = { { 0, "whoosh" }, { 0.64, "land" } },
	})
	-- flies one lap on the spot
	s:clip("cheer", {
		length = 1.2, loop = true, waves = { { "Hips", "y", 0.3, 0.3 }, { "LegL", "rx", 40, 0.3 }, { "LegR", "rx", 40, 0.3, 0.5 }, { "Chest", "rz", 14, 1.2 } },
		keys = {
			Hips = { { 0, -10, 0, 0 }, { 0.6, -10, 180, 0, e = "lin" }, { 1.2, -10, 360, 0, e = "lin" } },
			ArmL = { { 0, 10, 0, -68 } }, ArmR = { { 0, 10, 0, 68 } }, ForeL = { { 0, -30, 0, 0 } }, ForeR = { { 0, -60, 0, 0 } }, Head = { { 0, 16, 0, 0 } },
		},
		faces = { { 0, "happy" } }, cues = { { 0.3, "step" }, { 0.6, "step" }, { 0.9, "step" }, { 1.19, "step" } },
	})
	Moves.settle(s)

	-- ───── aura: three finished planes keep circling, each with its thin line of air ─────
	s:aura(function(d, t, c)
		local count = if c.low then 1 else 3
		for i = 1, count do
			local tint = if i == 1 then RED elseif i == 2 then TEAL else PAPER
			local speed = 1.5 + i * 0.25
			local function place(at: number): Vector3
				local a = at * speed + i * 2.1
				return (c.root * CFrame.new(math.cos(a) * (2.1 + i * 0.25), 2.4 + i * 0.75 + math.sin(at * 2.2 + i) * 0.4, math.sin(a) * (2.1 + i * 0.25))).Position
			end
			local nose, tail = place(t), place(t - 0.09)
			local cf = CFrame.lookAt(nose, nose * 2 - tail) * CFrame.Angles(0, 0, 0.5)
			for side = -1, 1, 2 do
				d:box(cf * CFrame.Angles(0, side * 0.24, side * 0.2) * CFrame.new(side * 0.13, 0, 0.1), Vector3.new(0.2, 0.03, 0.72), tint, 0.92 * c.power, "smooth")
			end
			d:path({ tail, place(t - 0.22), place(t - 0.36), place(t - 0.5) }, 0.07, 0.01, tint, 0.6 * c.power, 0)
		end
	end)
end
