--!strict
-- Bottler: a nervous brewer who fell into the wrong bottle and stayed. The cork is a hat now.
-- Habit: shakes a bottle, holds it to one ear, regrets it.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)

local GLASS, BREW, HOT = Color3.fromHex("FFE0F0"), Color3.fromHex("FF5FA8"), Color3.fromHex("FFB347")

return function(s: Kit.Builder)
	s:palette({
		skin = "EFC09A", glass = "FFD3EA", brew = "E23F8E", brewDeep = "8A1D6B", straw = "D9A85A", strawDeep = "9A6A34", glove = "5B2A78",
		coal = "2B2434", cork = "C08A56", cream = "FFE6C2", glow = "FFB347", eye = "7A3FA0", cheek = "EE7F8E",
	})
	s.info.height = 5.6

	s:bone("Hips", "Root", { 0, 1.2, 0 })
	s:bone("Chest", "Hips", { 0, 0.5, 0 })

	-- the bottle: straw basket below, brew inside, glass around it
	s:ball("Chest", { 2.34, 2.2, 2.2 }, { 0, 0.44, 0 }, "glass", { mat = "glass", a = 0.42 })
	s:ball("Chest", { 2.14, 1.62, 2.0 }, { 0, 0.26, 0 }, "brew")
	s:cyl("Chest", 1.96, 0.1, { 0, 0.8, 0 }, "glow", { mat = "neon", d = 2 })
	s:ball("Chest", { 0.3, 0.3, 0.3 }, { -0.5, 1.0, -0.5 }, "glass", { d = 2 })
	s:ball("Chest", { 0.2, 0.2, 0.2 }, { 0.42, 1.06, -0.62 }, "glass", { d = 3 })
	for i = 0, 3 do
		s:cyl("Hips", 1.42 + math.sin((i + 0.6) / 4.4 * math.pi) * 0.86, 0.24, { 0, -0.14 + i * 0.24, 0 }, if i % 2 == 0 then "straw" else "strawDeep", { d = if i % 2 == 0 then 1 else 2 })
	end
	s:mirror(function(side)
		s:curve("Chest", { { side * 1.02, 0.1, 0, 0.17 }, { side * 1.34, 0.8, 0, 0.17 }, { side * 0.72, 1.4, 0, 0.17 } }, 4, "straw", { d = 2 })
	end)
	-- a label with a warning nobody read
	s:box("Chest", { 1.1, 0.74, 0.08 }, { 0, 0.42, -1.12 }, "cream", { rot = { 2, 0, -5 } })
	s:box("Chest", { 0.8, 0.1, 0.1 }, { 0, 0.42, -1.14 }, "brewDeep", { rot = { 2, 0, 40 }, d = 2, shadow = false })
	s:box("Chest", { 0.8, 0.1, 0.1 }, { 0, 0.42, -1.14 }, "brewDeep", { rot = { 2, 0, -50 }, d = 2, shadow = false })
	-- neck and lip of the bottle
	s:bone("Neck", "Chest", { 0, 1.5, 0 })
	s:cyl("Neck", 1.16, 0.42, { 0, -0.04, 0 }, "glass", { mat = "glass", a = 0.6 })
	s:cyl("Neck", 1.34, 0.18, { 0, 0.16, 0 }, "glass", { mat = "glass" })
	s:cyl("Neck", 1.26, 0.2, { 0, -0.22, 0 }, "straw", { d = 2 })
	s:bone("Head", "Neck", { 0, 0.16, 0 })

	-- singed hair, one brass lens, and the cork
	s:ball("Head", { 1.56, 1.46, 1.44 }, { 0, 0.7, 0 }, "skin")
	s:ball("Head", { 1.62, 1.1, 1.3 }, { 0, 0.94, 0.2 }, "coal")
	s:mirror(function(side)
		s:ball("Head", { 0.26, 0.38, 0.3 }, { side * 0.78, 0.66, 0.02 }, "skin")
		s:cone("Head", 0.32, 0.95, { side * 0.56, 0.86, 0.22 }, "coal", { rot = { 16, 0, side * -78 } })
		s:cone("Head", 0.3, 0.85, { side * 0.5, 0.5, 0.36 }, "coal", { rot = { 24, 0, side * -106 }, d = 2 })
		s:ball("Head", { 0.07, 0.07, 0.07 }, { side * 1.48, 1.08, 0.5 }, "glow", { mat = "neon", d = 3, shadow = false })
		s:ball("Head", { 0.27, 0.13, 0.08 }, { side * 0.5, 0.4, -0.6 }, "cheek", { rot = { 0, side * -26, 0 }, d = 3, shadow = false, on = "full" })
	end)
	s:bone("Cork", "Head", { 0, 1.36, 0.04 }, { -4, 0, -8 })
	s:cyl("Cork", 1.0, 0.8, { 0, 0.26, 0 }, "cork")
	s:cyl("Cork", 1.36, 0.42, { 0, 0.72, 0 }, "cork")
	s:ball("Cork", { 1.36, 0.34, 1.36 }, { 0, 0.92, 0 }, "cork", { d = 2 })
	for i = 0, 1 do
		s:curve("Cork", { { -0.72, 0.5, 0, 0.07 }, { 0, 1.18, 0, 0.07 }, { 0.72, 0.5, 0, 0.07 } }, 4, "straw", { mat = "metal", d = 2 + i })
	end
	s:cyl("Head", 0.66, 0.12, { 0.34, 0.74, -0.72 }, "straw", { mat = "metal", rot = { 90, -16, 0 }, on = "full" })
	s:eyes("Head", { 0.33, 0.74, -0.76 }, { 0.32, 0.4 }, "eye", { brow = "coal", tilt = -14, turn = 14, on = "full" })
	s:mask("Head", { 1.44, 1.22, 0.7 }, { 0, 0.62, -0.44 }, { glow = "glow", drop = -0.04 })
	s:ball("Head", { 0.2, 0.3, 0.3 }, { 0, 0.54, -0.76 }, "skin", { d = 2, on = "full" })
	s:box("Head", { 0.62, 0.2, 0.08 }, { 0, 0.28, -0.68 }, "cream", { face = "open|blink|angry", d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.62, 0.05, 0.1 }, { 0, 0.28, -0.69 }, "coal", { face = "open|blink|angry", d = 3, shadow = false, on = "full" })
	s:ball("Head", { 0.42, 0.42, 0.1 }, { 0, 0.24, -0.67 }, "coal", { face = "hurt", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.6, 0.34, 0.1 }, { 0, 0.26, -0.67 }, "coal", { face = "happy", d = 2, shadow = false, on = "full" })

	s:mirror(function(side, L)
		-- thin arms through the straw, long rubber gloves
		s:bone("Arm" .. L, "Chest", { side * 1.02, 0.86, -0.1 }, { 10, 0, side * 22 })
		s:ball("Arm" .. L, { 0.5, 0.5, 0.5 }, { 0, 0, 0 }, "cream")
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.04, -0.66, 0 } }, 0.32, 0.3, "cream")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -0.66, 0 }, { if side > 0 then 96 else 62, 0, side * -8 })
		s:cone("Fore" .. L, 0.42, 0.8, { 0, -0.2, 0 }, "glove", { rot = { 180, 0, 0 } })
		s:cyl("Fore" .. L, 0.4, 0.6, { 0, -0.46, 0 }, "glove")
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.86, 0 })
		s:ball("Hand" .. L, { 0.48, 0.5, 0.48 }, { 0, 0, 0 }, "glove")
		s:ball("Hand" .. L, { 0.17, 0.34, 0.17 }, { side * -0.22, 0.02, -0.12 }, "glove", { rot = { 20, 0, side * 30 }, d = 2 })
		-- legs like two stirring rods, curled shoes
		s:bone("Leg" .. L, "Hips", { side * 0.42, -0.12, 0 })
		s:tube("Leg" .. L, { { 0, 0.1, 0 }, { side * 0.03, -0.72, 0 } }, 0.36, 0.32, "coal")
		s:bone("Foot" .. L, "Leg" .. L, { side * 0.03, -0.84, 0 })
		s:ball("Foot" .. L, { 0.5, 0.46, 0.56 }, { 0, 0.02, 0 }, "brewDeep")
		s:curve("Foot" .. L, { { 0, -0.06, 0, 0.42 }, { 0, -0.08, -0.5, 0.36 }, { 0, 0.02, -0.78, 0.22 }, { 0, 0.22, -0.8, 0.14 } }, 3, "brewDeep")
		s:box("Foot" .. L, { 0.42, 0.1, 0.76 }, { 0, -0.24, -0.1 }, "coal", { d = 2 })
	end)

	-- a belt of small mistakes
	for i, x in { -0.72, 0.62, 0.98 } do
		s:cyl("Hips", 0.32, 0.4, { x, 0.72, -0.96 + math.abs(x) * 0.34 }, if i == 2 then "glow" else "glove", { mat = "glass", d = if i == 1 then 2 else 3 })
		s:cyl("Hips", 0.16, 0.3, { x, 1.0, -0.96 + math.abs(x) * 0.34 }, "cork", { d = 3 })
	end
	-- the hot one
	s:bone("Bottle", "HandR", { 0, -0.1, -0.12 }, { -70.9, -172.7, 143.1 })
	s:ball("Bottle", { 0.92, 0.92, 0.92 }, { 0, 0.56, 0 }, "glass", { mat = "glass", a = 0.5 })
	s:ball("Bottle", { 0.72, 0.62, 0.72 }, { 0, 0.48, 0 }, "glow", { mat = "neon" })
	s:cyl("Bottle", 0.3, 0.5, { 0, 1.16, 0 }, "glass", { mat = "glass" })
	s:cyl("Bottle", 0.34, 0.24, { 0, 1.46, 0 }, "cork", { d = 2 })

	s:trail("Bottle", { 0, 0.2, 0 }, { 0, 1.2, 0 }, "glow")
	s:socket("Hand", "Bottle", { 0, 0.6, 0 })
	s:socket("Mouth", "Head", { 0, 0.26, -0.8 })
	s:socket("Top", "Head", { 0, 2.5, 0 })

	local ear = { ArmR = { 112, 0, 24 }, ForeR = { -14, 0, 22 }, Bottle = { -57.9, 60.6, -93.1 } }
	local far = { ArmR = { 70, 0, 30 }, ForeR = { -80, 0, 0 }, Bottle = { -13.7, 0.8, -6.3 }, ArmL = { 60, 0, -70 }, ForeL = { 40, 0, 0 } }
	-- a shake is the forearm jumping back and forth
	local function shake(from: number, times: number, step: number): { any }
		local keys = {}
		for i = 0, times do
			table.insert(keys, { from + i * step, Moves.with(ear, { ForeR = { if i % 2 == 0 then -40 else 14, 0, 22 }, Head = { 0, 0, if i % 2 == 0 then -8 else -14 } }) })
		end
		return keys
	end
	local function clip(first: { any }, shakes: { any }, rest: { any }): any
		local rows = table.clone(first)
		table.move(shakes, 1, #shakes, #rows + 1, rows)
		table.move(rest, 1, #rest, #rows + 1, rows)
		return Moves.poses(rows)
	end

	s:clip("idle", {
		length = 5.6, loop = true,
		waves = { { "Hips", "y", 0.05, 1.4 }, { "Hips", "rz", 2, 2.8 }, { "Cork", "rz", 4, 1.4, 0.3 }, { "ArmL", "rx", 5, 1.4 } },
		-- shake, listen, regret
		keys = clip({ { 0, {} }, { 0.8, {} } }, shake(1.05, 8, 0.08), {
			{ 1.85, Moves.with(ear, { Head = { 0, 0, -16 } }), "out" }, { 2.5, Moves.with(ear, { Head = { 0, 0, -18 } }) },
			{ 2.62, Moves.with(far, { Hips = { 8, 0, 0, 0, 0.5, 0.2 }, Head = { 14, 40, 6 }, LegL = { 40, 0, -12 }, LegR = { 20, 0, 12 } }), "out" },
			{ 2.78, Moves.with(far, { Hips = { 0, 14, 0, 0, -0.1, 0.2 }, Head = { 10, 56, 6 }, Chest = { 0, 14, 0 } }), "in" },
			{ 3.7, Moves.with(far, { Hips = { 0, 14, 0, 0, 0, 0.2 }, Head = { 10, 56, 6 }, Chest = { 0, 14, 0 } }) }, { 4.1, Moves.with(far, { Head = { -6, -20, 0 } }), "back" }, { 4.5, Moves.with(far, { Head = { -6, -20, 0 } }) }, { 5.1, {} }, { 5.6, {} },
		}),
		faces = { { 0, "open" }, { 1.0, "happy" }, { 2.55, "hurt" }, { 3.9, "open" } }, cues = { { 1.05, "tick" }, { 1.21, "tick" }, { 1.37, "tick" }, { 1.53, "tick" }, { 2.78, "tap" } },
	})
	-- tiny fast steps; nobody bumps into him, nobody wants to
	Moves.walk(s, {
		time = 0.34, stride = 38, bob = 0.12, arms = 0, lean = 2, sway = 9, hold = { "ArmR", "ForeR", "ArmL", "ForeL" }, cue = "tap",
		waves = {
			{ "ArmR", "rx", 70, 100, 0.25 }, { "ArmR", "rz", 30, 100, 0.25 }, { "ForeR", "rx", -80, 100, 0.25 }, { "Bottle", "rx", -13.7, 100, 0.25 }, { "Bottle", "rz", -6.3, 100, 0.25 }, { "ArmR", "ry", 5, 0.17 },
			{ "ArmL", "rx", 50, 100, 0.25 }, { "ArmL", "rz", -60, 100, 0.25 }, { "ArmL", "rx", 9, 0.17 }, { "Cork", "rz", 7, 0.34, 0.3 }, { "Cork", "y", 0.05, 0.17 },
		},
	})
	-- shakes it far too long, panics, throws, and hides under his own hat
	local wind = { Hips = { 14, -50, 0, 0, -0.1, 0.4 }, Chest = { 20, -26, 0 }, Head = { 0, 66, 0 }, ArmR = { 176, 0, 20 }, ForeR = { -40, 0, 0 }, Bottle = { -2.1, 4.5, -131.1 }, ArmL = { 100, 0, -20 }, ForeL = { -30, 0, 0 }, LegL = { 86, 0, 0 }, LegR = { -8, 0, 8 } }
	local throw = { Hips = { -16, 34, 0, 0, -0.16, -0.7 }, Chest = { -26, 24, 0 }, Head = { 24, -40, 0 }, ArmR = { 110, 0, 0 }, ForeR = { -84, 0, 0 }, Bottle = { -29.7, 18.1, -62.1 }, ArmL = { -40, 0, -40 }, LegL = { 40, 0, 0 }, LegR = { -40, 0, 8 }, FootR = { 30, 0, 0 } }
	local gone = { -29.7, 18.1, -62.1, 0, 0, -60 }
	local hide = { Hips = { -8, 0, 0, 0, -0.62, 0.3 }, Chest = { -16, 0, 0 }, Head = { -24, 0, 0, 0, -0.5 }, Cork = { 0, 0, 0, 0, -0.2 }, ArmR = { 164, 0, 40 }, ForeR = { -50, 0, -70 }, ArmL = { 164, 0, -40 }, ForeL = { -16, 0, 70 }, LegL = { 60, 0, -24 }, LegR = { 60, 0, 24 }, FootL = { -50, 0, 0 }, FootR = { -50, 0, 0 }, Bottle = gone }
	s:clip("attack", {
		length = 2.4, hit = 1.1,
		keys = clip({ { 0, {} }, { 0.1, ear, "out" } }, shake(0.15, 6, 0.05), {
			{ 0.54, Moves.with(far, { Hips = { 6, 0, 0, 0, 0.6 }, Head = { 20, 20, 0 }, LegL = { 30, 0, -20 }, LegR = { 30, 0, 20 } }), "out" }, { 0.7, wind, "in" }, { 0.76, wind }, { 0.83, throw, "in" },
			{ 0.84, Moves.with(throw, { Bottle = gone }), "hold" }, { 0.9, Moves.with(throw, { Bottle = gone }), "out" }, { 1.04, hide, "out" }, { 1.1, hide },
			-- the bang lifts him off the floor
			{ 1.2, Moves.with(hide, { Hips = { 8, 0, 0, 0, 0.3, 0.5 }, Cork = { 0, 0, 0, 0, 0.8 } }), "out" }, { 1.36, Moves.with(hide, { Hips = { 0, 0, 0, 0, -0.5, 0.5 } }), "in" },
			{ 1.6, Moves.with(hide, { Head = { 6, 20, 0, 0, 0.1 }, Hips = { 0, 0, 0, 0, -0.2, 0.4 } }) },
			-- it worked!
			{ 1.78, { Hips = { 0, 0, 0, 0, 0.36 }, Head = { 14, 0, 0 }, ArmL = { 150, 0, -30 }, ArmR = { -20, 0, 10 }, ForeR = { -20, 0, 0 }, Bottle = gone, LegL = { 30, 0, -10 } }, "out" },
			{ 1.79, { Hips = { 0, 0, 0, 0, 0.36 }, Head = { 14, 0, 0 }, ArmL = { 150, 0, -30 }, ArmR = { -20, 0, 10 }, ForeR = { -20, 0, 0 }, Bottle = { 39, -7.1, -20 }, LegL = { 30, 0, -10 } }, "hold" },
			{ 1.96, { ArmL = { 140, 0, -30 }, ArmR = { -20, 0, 10 }, ForeR = { -20, 0, 0 }, Bottle = { 39, -7.1, -20 } }, "in" }, { 2.3, {} },
		}),
		faces = { { 0, "happy" }, { 0.48, "hurt" }, { 0.7, "angry" }, { 0.98, "blink" }, { 1.55, "open" }, { 1.74, "happy" }, { 2.2, "open" } },
		cues = { { 0.15, "tick" }, { 0.25, "tick" }, { 0.35, "tick" }, { 0.83, "throw" }, { 1.36, "tap" }, { 1.96, "tap" } },
	})
	Moves.hits(s, {
		low = 0.35, fall = "back",
		hurt = { Cork = { { 0, 0, 0, 0 }, { 0.1, 10, 0, 0, y = 0.9, e = "out" }, { 0.26, 0, 0, 0, e = "in" } } },
		launch = { Cork = { { 0, 0, 0, 0 }, { 0.3, 30, 200, 0, y = 1.4, e = "out" }, { 0.7, 0, 360, 0, e = "in" }, { 0.71, 0, 0, 0, e = "hold" } } },
		-- tips over like a bottle and rolls
		down = {
			Root = { { 0, 0, 0, 0 }, { 0.16, 0, 0, 12, e = "out" }, { 0.36, 0, 0, -14 }, { 0.7, 0, 0, -88, y = 1.24, x = 0.8, e = "fall" }, { 0.78, 0, 0, -82, y = 1.36, x = 0.8, e = "out" }, { 0.86, 0, 0, -88, y = 1.24, x = 0.8, e = "in" }, { 1.06, 0, 0, -88, y = 1.24, x = 0.8, z = 1.1, e = "out" }, { 1.2, 0, 0, -88, y = 1.24, x = 0.8, z = 0.9 } },
			Hips = { { 0, 0, 0, 0 }, { 0.86, 0, 0, 0 }, { 1.06, 0, 70, 0, e = "out" }, { 1.2, 0, 58, 0 } },
			ArmL = { { 0, 0, 0, 0 }, { 0.36, 80, 0, -80, e = "out" }, { 0.8, 20, 0, -30 } }, ArmR = { { 0, 0, 0, 0 }, { 0.36, 80, 0, 60, e = "out" }, { 0.8, 60, 0, 10 } },
			LegL = { { 0, 0, 0, 0 }, { 0.6, 40, 0, -16 }, { 0.9, -16, 0, -8 } }, LegR = { { 0, 0, 0, 0 }, { 0.6, -30, 0, 16 }, { 0.9, 20, 0, 8 } },
			Cork = { { 0, 0, 0, 0 }, { 0.74, 0, 0, 0 }, { 0.95, 0, 0, 40, y = 1.3, e = "out" }, { 1.2, 0, 0, 70, y = 1.7 } },
			Head = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 16 }, { 0.8, 0, 0, -12 }, { 1.2, 0, 0, 6 } },
		},
	})
	-- a corked bottle drops in, wobbles, and pops
	s:clip("spawn", {
		length = 1.4, fade = 0,
		keys = {
			Root = { { 0, 0, 0, 16, y = 15 }, { 0.36, 0, 0, 0, e = "fall" }, { 0.48, 0, 0, -8, y = 0.7, e = "out" }, { 0.6, 0, 0, 0, e = "in" } },
			Hips = { { 0, 0, 0, 0, y = -0.3 }, { 0.6, 0, 0, 0, y = -0.3 }, { 0.66, 0, 0, 7, y = -0.3 }, { 0.72, 0, 0, -7, y = -0.3 }, { 0.78, 0, 0, 8, y = -0.3 }, { 0.84, 0, 0, -8, y = -0.4 }, { 0.94, 0, 0, 0, y = 0.7, e = "out" }, { 1.1, 0, 0, 0, y = -0.14, e = "in" }, { 1.25, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0, y = -1.7 }, { 0.84, 0, 0, 0, y = -1.75 }, { 0.92, 10, 0, 0, y = 0.4, e = "out" }, { 1.1, -6, 0, 0, y = -0.06 }, { 1.3, 0, 0, 0 } },
			Cork = { { 0, 0, 0, 0, y = 0.5 }, { 0.84, 0, 0, 0, y = 0.55 }, { 1.0, 20, 180, 0, y = 2.8, e = "out" }, { 1.18, 0, 360, 0, e = "in" }, { 1.19, 0, 0, 0, e = "hold" } },
			ArmL = { { 0, 10, 0, 20 }, { 0.84, 10, 0, 20 }, { 0.94, 130, 0, -60, e = "out" }, { 1.3, 0, 0, 0 } }, ArmR = { { 0, -10, 0, -20 }, { 0.84, -10, 0, -20 }, { 0.94, 60, 0, 60, e = "out" }, { 1.3, 0, 0, 0 } },
			LegL = { { 0, 0, 0, 0, y = 0.7 }, { 0.84, 0, 0, 0, y = 0.7 }, { 0.94, -10, 0, -14, e = "out" }, { 1.1, 0, 0, 0 } }, LegR = { { 0, 0, 0, 0, y = 0.7 }, { 0.84, 0, 0, 0, y = 0.7 }, { 0.94, 20, 0, 14, e = "out" }, { 1.1, 0, 0, 0 } },
		},
		faces = { { 0, "blink" }, { 0.86, "hurt" }, { 1.1, "happy" }, { 1.35, "open" } }, cues = { { 0.36, "clank" }, { 0.6, "tick" }, { 0.86, "burst" }, { 1.1, "tap" } },
	})
	-- pops his own cork to the beat
	s:clip("cheer", {
		length = 0.7, loop = true,
		keys = {
			Hips = { { 0, 0, 0, 0, y = -0.3 }, { 0.2, 0, 0, 0, y = 0.45, e = "out" }, { 0.4, 0, 0, 0, y = -0.1, e = "in" }, { 0.7, 0, 0, 0, y = -0.3 } },
			Cork = { { 0, 0, 0, 0 }, { 0.12, 0, 0, 0 }, { 0.36, 0, 180, 14, y = 1.5, e = "out" }, { 0.62, 0, 360, 0, e = "in" }, { 0.7, 0, 360, 0 } },
			Head = { { 0, 0, 0, 0, y = -0.26 }, { 0.22, 10, 0, 0, y = 0.2, e = "out" }, { 0.45, 14, 0, 0 }, { 0.62, 0, 0, 0, y = -0.1 }, { 0.7, 0, 0, 0, y = -0.26 } },
			ArmL = { { 0, 90, 0, -30 }, { 0.2, 150, 0, -34, e = "out" }, { 0.7, 90, 0, -30 } }, ArmR = { { 0, 60, 0, 20 }, { 0.2, 96, 0, 30, e = "out" }, { 0.7, 60, 0, 20 } }, ForeR = { { 0, -60, 0, 0 } }, Bottle = { { 0, -10, 0, -6 } },
			LegL = { { 0, 24, 0, -14 }, { 0.2, -6, 0, -10, e = "out" }, { 0.4, 0, 0, -6 }, { 0.7, 24, 0, -14 } }, LegR = { { 0, 24, 0, 14 }, { 0.2, -6, 0, 10, e = "out" }, { 0.4, 0, 0, 6 }, { 0.7, 24, 0, 14 } },
			FootL = { { 0, -24, 0, 0 }, { 0.2, 20, 0, 0, e = "out" }, { 0.4, 0, 0, 0 }, { 0.7, -24, 0, 0 } }, FootR = { { 0, -24, 0, 0 }, { 0.2, 20, 0, 0, e = "out" }, { 0.4, 0, 0, 0 }, { 0.7, -24, 0, 0 } },
		},
		faces = { { 0, "happy" } }, cues = { { 0.12, "burst" }, { 0.4, "tap" }, { 0.64, "tick" } },
	})
	Moves.settle(s)

	-- ───── aura: bubbles climb out of the bottle neck and pop over his hat ─────
	s:aura(function(d, t, c)
		local neck = c.bone("Neck")
		local n = if c.low then 3 else 7
		for i = 1, n do
			local age = (t * 0.42 + i / n) % 1
			local a = i * 2.4 + t * 0.5
			local r = 0.75 + age * 1.3
			local at = neck.Position + Vector3.new(math.cos(a) * r, 0.2 + age * 3.8, math.sin(a) * r)
			local size = 0.2 + 0.4 * age
			if age < 0.94 then
				d:ball(at, size, if i % 3 == 0 then HOT else BREW, 0.75 * c.power, "glass")
				d:ball(at + Vector3.new(-0.2, 0.24, -0.2) * size, size * 0.26, GLASS, c.power)
			else
				d:ring(CFrame.new(at), size * 0.5 + (age - 0.94) * 9, 0.08, GLASS, (1 - age) * 14 * c.power)
			end
		end
		d:light((c.bone("Bottle") * CFrame.new(0, 0.5, 0)).Position, HOT, 6, (0.22 + 0.06 * math.sin(t * 11)) * c.power)
	end)
end
