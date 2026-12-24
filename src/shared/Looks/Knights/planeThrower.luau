--!strict
-- Plane Thrower: an overworked courier who wears a giant paper plane and throws small ones.
-- Habit: checks the pocket watch, panics a little, straightens his goggles.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)

local PAPER, RED, TEAL = Color3.fromHex("FFF1D0"), Color3.fromHex("D8363F"), Color3.fromHex("3FB8AE")

return function(s: Kit.Builder)
	s:palette({
		skin = "EBB98F", paper = "FFF6E0", paperDeep = "DCC290", teal = "1F6F78", tealDeep = "123F4A", red = "D8363F", gold = "E2B04A",
		leather = "7A4A2E", hair = "C99A4A", ink = "231C2C", glow = "9FF3E6", eye = "2F8F86", cheek = "E58E72",
	})
	s.info.height = 5.6

	s:bone("Hips", "Root", { 0, 1.62, 0 })
	s:bone("Chest", "Hips", { 0, 0.6, 0 })
	s:bone("Neck", "Chest", { 0, 0.92, 0 })
	s:bone("Head", "Neck", { 0, 0.1, -0.04 })

	-- short flying jacket, big collar, belt
	s:ball("Chest", { 1.42, 1.5, 1.1 }, { 0, 0.22, 0 }, "teal")
	s:cyl("Chest", 1.36, 0.3, { 0, -0.28, 0 }, "tealDeep")
	s:box("Chest", { 0.12, 1.0, 0.1 }, { 0, 0.16, -0.54 }, "gold", { mat = "metal", rot = { 4, 0, 0 }, d = 2 })
	s:mirror(function(side)
		s:tri("Chest", { side * 0.08, 0.5, -0.54 }, { side * 0.62, 0.86, -0.36 }, { side * 0.5, 0.36, -0.5 }, 0.12, "paper")
	end)
	s:ball("Hips", { 1.18, 0.8, 0.98 }, { 0, 0.04, 0 }, "paperDeep")
	s:cyl("Hips", 1.24, 0.17, { 0, 0.28, 0 }, "leather", { d = 2 })
	-- red scarf with two long ends
	s:cyl("Neck", 0.98, 0.32, { 0, 0, 0 }, "red")
	s:ball("Neck", { 0.36, 0.4, 0.34 }, { 0.42, -0.02, 0.28 }, "red", { d = 2 })
	local scarf = s:chain("Scarf", "Neck", 3, { 0.42, -0.04, 0.4 }, { 0, -0.62, 0 }, { -50, 0, 16 })
	for i, name in scarf do
		s:box(name, { 0.4 - i * 0.03, 0.66, 0.08 }, { 0, -0.3, 0 }, if i == 2 then "paper" else "red", { d = if i == 3 then 2 else 1 })
	end
	s:sway(scarf, { stiff = 46, damp = 5, lift = 80, wind = 12 })

	-- the plane on his back: two folded wings on a keel
	s:bone("Wing", "Chest", { 0, 0.42, 0.62 }, { 9, 0, 0 })
	s:tri("Wing", { 0, 2.85, 0.02 }, { 0, -1.05, 0.02 }, { 0, -1.15, 0.78 }, 0.09, "paperDeep")
	s:mirror(function(side, L)
		s:bone("Wing" .. L, "Wing", { 0, 0, 0 }, { 0, side * -16, 0 })
		local w = "Wing" .. L
		s:tri(w, { 0, 2.9, 0 }, { 0, -1.0, 0 }, { side * 2.05, -1.35, 0 }, 0.07, "paper")
		s:tri(w, { side * 2.05, -1.35, 0 }, { side * 1.42, -0.05, 0 }, { side * 1.24, -1.21, 0 }, 0.11, "red")
		s:tri(w, { side * 0.1, 2.5, 0 }, { side * 0.08, -0.9, 0 }, { side * 0.72, -1.1, 0 }, 0.1, "paperDeep", { d = 2 })
	end)
	s:cyl("Wing", 0.34, 0.24, { 0, -0.1, -0.1 }, "gold", { mat = "metal", rot = { 90, 0, 0 }, d = 2 })

	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 0.72, 0.6, 0 }, { 4, 0, side * 18 })
		s:ball("Arm" .. L, { 0.66, 0.62, 0.66 }, { 0, 0.02, 0 }, "teal")
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.04, -0.62, 0 } }, 0.48, 0.42, "teal")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -0.64, 0 }, { if side > 0 then 74 else 34, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.5, 0 } }, 0.42, 0.44, "teal")
		-- the throwing glove is far too big
		local g = if side > 0 then 1.5 else 1
		s:cyl("Fore" .. L, 0.56 * g, 0.26, { 0, -0.48, 0 }, if side > 0 then "leather" else "paper")
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.62 - 0.14 * g, 0 })
		s:ball("Hand" .. L, { 0.44 * g, 0.46 * g, 0.44 * g }, { 0, 0, 0 }, if side > 0 then "leather" else "ink")
		s:ball("Hand" .. L, { 0.17 * g, 0.3 * g, 0.17 * g }, { side * -0.2 * g, 0.04, -0.1 * g }, if side > 0 then "leather" else "ink", { rot = { 20, 0, side * 30 }, d = 2 })
		-- baggy trousers tucked in boots
		s:bone("Leg" .. L, "Hips", { side * 0.34, -0.12, 0 })
		s:ball("Leg" .. L, { 0.72, 0.86, 0.72 }, { side * 0.03, -0.3, 0 }, "paperDeep")
		s:tube("Leg" .. L, { { side * 0.02, -0.6, 0 }, { side * 0.03, -1.0, 0 } }, 0.44, 0.42, "leather")
		s:bone("Foot" .. L, "Leg" .. L, { side * 0.03, -1.2, 0 })
		s:cyl("Foot" .. L, 0.58, 0.16, { 0, 0.3, 0 }, "red", { d = 2 })
		s:ball("Foot" .. L, { 0.56, 0.5, 0.6 }, { 0, -0.02, 0 }, "leather")
		s:ball("Foot" .. L, { 0.58, 0.4, 0.86 }, { 0, -0.1, -0.2 }, "leather")
		s:box("Foot" .. L, { 0.54, 0.1, 0.96 }, { 0, -0.25, -0.14 }, "ink", { d = 2 })
	end)

	-- satchel full of planes and the watch he keeps looking at
	s:box("Chest", { 0.13, 1.7, 0.08 }, { 0.02, 0.18, -0.52 }, "leather", { rot = { 6, 0, 42 }, d = 2 })
	s:bone("Bag", "Hips", { -0.72, 0.2, 0.12 }, { 0, 0, -6 })
	s:box("Bag", { 0.42, 0.72, 0.9 }, { -0.12, -0.32, 0 }, "leather")
	s:box("Bag", { 0.48, 0.36, 0.96 }, { -0.12, -0.08, 0 }, "gold", { d = 2 })
	s:tri("Bag", { -0.1, 0.62, -0.1 }, { -0.1, 0, -0.36 }, { -0.1, 0, 0.1 }, 0.06, "paper", { d = 2 })
	s:tri("Bag", { 0, 0.5, 0.24 }, { 0, 0, 0.04 }, { 0, 0, 0.4 }, 0.06, "paper", { d = 2 })
	s:sway({ "Bag" }, { stiff = 70, damp = 6, lift = 24, wind = 2 })
	s:bone("Watch", "HandL", { 0, -0.1, -0.1 }, { -34, 0, 0 })
	s:cyl("Watch", 0.56, 0.14, { 0, -0.3, -0.12 }, "gold", { mat = "metal", rot = { 90, 0, 0 } })
	s:cyl("Watch", 0.44, 0.17, { 0, -0.3, -0.12 }, "glow", { mat = "neon", rot = { 90, 0, 0 } })
	s:box("Watch", { 0.05, 0.2, 0.05 }, { 0, -0.24, -0.23 }, "ink", { d = 2 })
	s:box("Watch", { 0.15, 0.05, 0.05 }, { 0.05, -0.3, -0.23 }, "ink", { d = 2 })
	s:cyl("Watch", 0.05, 0.2, { 0, 0.02, -0.08 }, "gold", { mat = "metal", d = 2 })

	-- head: flying cap, goggles, tufts of hair, a pencil behind the ear
	s:ball("Head", { 1.66, 1.56, 1.52 }, { 0, 0.74, 0 }, "skin")
	s:ball("Head", { 1.8, 1.34, 1.66 }, { 0, 1.06, 0.12 }, "leather")
	s:ball("Head", { 1.6, 1.1, 0.8 }, { 0, 0.66, 0.48 }, "leather", { d = 2 })
	s:mirror(function(side)
		s:ball("Head", { 0.34, 0.9, 0.62 }, { side * 0.8, 0.62, 0.08 }, "leather")
		s:cyl("Head", 0.2, 0.1, { side * 0.98, 0.5, 0.08 }, "gold", { mat = "metal", rot = { 0, 0, 90 }, d = 3 })
		-- goggles
		s:cyl("Head", 0.66, 0.24, { side * 0.36, 1.26, -0.66 }, "gold", { mat = "metal", rot = { 66, side * -10, 0 } })
		s:cyl("Head", 0.5, 0.3, { side * 0.36, 1.26, -0.67 }, "glow", { mat = "neon", rot = { 66, side * -10, 0 } })
		s:ball("Head", { 0.28, 0.14, 0.08 }, { side * 0.54, 0.4, -0.62 }, "cheek", { rot = { 0, side * -26, 0 }, d = 3, shadow = false, on = "full" })
	end)
	s:cyl("Head", 1.78, 0.18, { 0, 1.2, 0.1 }, "ink", { rot = { -14, 0, 0 }, d = 2 })
	s:cone("Head", 0.24, 0.62, { -0.2, 1.0, -0.72 }, "hair", { rot = { -16, 0, 200 }, shadow = false, d = 2 })
	s:cone("Head", 0.24, 0.7, { 0.12, 1.04, -0.74 }, "hair", { rot = { -16, 0, 160 }, shadow = false })
	s:cone("Head", 0.2, 0.5, { 0.46, 1.0, -0.62 }, "hair", { rot = { -16, 0, 140 }, shadow = false, d = 2 })
	s:cyl("Head", 0.11, 1.1, { 0.92, 0.82, -0.14 }, "gold", { rot = { 72, 0, 0 }, d = 2 })
	s:cone("Head", 0.055, 0.16, { 0.92, 0.65, -0.66 }, "ink", { rot = { -108, 0, 0 }, d = 3 })
	s:eyes("Head", { 0.35, 0.7, -0.69 }, { 0.32, 0.44 }, "eye", { brow = "hair", tilt = -8, turn = 16, on = "full" })
	s:mask("Head", { 1.54, 1.28, 0.7 }, { 0, 0.66, -0.47 }, { glow = "glow", drop = -0.06 })
	s:box("Head", { 0.3, 0.06, 0.07 }, { 0, 0.3, -0.7 }, "ink", { rot = { 0, 0, -5 }, face = "open|blink", d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.5, 0.18, 0.08 }, { 0, 0.3, -0.69 }, "paper", { face = "angry", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.3, 0.3, 0.1 }, { 0, 0.28, -0.69 }, "ink", { face = "hurt", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.44, 0.24, 0.1 }, { 0, 0.3, -0.69 }, "ink", { face = "happy", d = 2, shadow = false, on = "full" })

	-- the next plane, ready in his hand
	s:bone("Dart", "HandR", { 0, 0.06, -0.3 }, { 0, 0, 0 })
	s:mirror(function(side)
		s:tri("Dart", { 0, 0, -0.95 }, { 0, 0, 0.7 }, { side * 0.55, 0.12, 0.74 }, 0.05, "paper")
	end)
	s:tri("Dart", { 0, 0, -0.95 }, { 0, 0, 0.7 }, { 0, -0.3, 0.7 }, 0.06, "red")
	s:trail("HandR", { 0, 0.3, 0 }, { 0, -0.7, 0 }, "paper")
	s:socket("Hand", "Dart", { 0, 0, -0.4 })
	s:socket("Mouth", "Head", { 0, 0.3, -0.8 })
	s:socket("Top", "Head", { 0, 1.8, 0 })
	-- ───── animation ─────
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
	-- runs like a child being an aeroplane, banking left and right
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
	Moves.hits(s, { low = 0.9, fall = "front", hurt = { Wing = { { 0, 0, 0, 0 }, { 0.08, 24, 0, 0, e = "out" }, { 0.2, -8, 0, 0 }, { 0.36, 0, 0, 0 } } }, launch = { Dart = { { 0, 0, 0, 0 }, { 0.3, 140, 0, 0 }, { 1, 0, 0, 0 } } } })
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
				d:box(cf * CFrame.Angles(0, side * 0.24, side * 0.2) * CFrame.new(side * 0.13, 0, 0.1), Vector3.new(0.24, 0.03, 0.72), tint, 0.95 * c.power, "smooth")
			end
			d:path({ tail, place(t - 0.22), place(t - 0.36), place(t - 0.5) }, 0.07, 0.01, tint, 0.6 * c.power, 0)
		end
	end)
end
