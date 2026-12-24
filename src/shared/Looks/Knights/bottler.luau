--!strict
-- Bottler: a brewer whose own body broke long ago; now he lives above a great flask of molten glass in an iron cage. The cork is his hat.
-- Habit: shakes a bottle, holds it to one ear, regrets it.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)
local Human = require(script.Parent.Parts.human)

local GLASS, BREW, HOT = Color3.fromHex("E8B9A0"), Color3.fromHex("9A2C34"), Color3.fromHex("FFB347")

return function(s: Kit.Builder)
	s:palette({
		skin = "CDAE98", shade = "7E6058", glass = "C98F86", brew = "7A1C34", brewDeep = "451024", plum = "33222F", plumDeep = "1F151E", iron = "3E4147", ironDeep = "25272C",
		brass = "96703E", cork = "7A5638", corkDeep = "513726", linen = "9C8E7C", hair = "2A2028", hot = "E2501C", glow = "FFB347", eye = "B58AD0", ink = "17131C",
	})
	s.info.height = 5.9

	s:bone("Hips", "Root", { 0, 2.1, 0 })
	s:bone("Chest", "Hips", { 0, 0.5, 0 })

	-- the flask: thick glass, dark brew, light rising through it, held by an iron cage
	s:ball("Chest", { 1.66, 1.66, 1.56 }, { 0, 0.26, 0 }, "glass", { mat = "glass", a = 0.4 })
	s:ball("Chest", { 1.5, 1.24, 1.4 }, { 0, 0.14, 0 }, "brew")
	s:ball("Chest", { 1.2, 0.8, 1.44 }, { 0, 0.06, 0 }, "hot", { mat = "neon" })
	s:cyl("Chest", 1.3, 0.05, { 0, 0.56, 0 }, "glow", { mat = "neon", d = 2 })
	for i, p in { { -0.3, 0.34, 0.2 }, { 0.26, 0.42, 0.15 }, { 0.06, 0.24, 0.12 } } do
		s:ball("Chest", { p[3], p[3], p[3] }, { p[1], p[2], -0.68 }, "glow", { mat = "neon", d = 1 + i })
	end
	for i = 0, 6 do
		local a = math.rad(i * 51.4 + 25.7)
		local x, z = math.sin(a), -math.cos(a)
		s:curve("Chest", { { x * 0.34, 1.04, z * 0.34, 0.1 }, { x * 0.84, 0.5, z * 0.8, 0.11 }, { x * 0.82, -0.02, z * 0.78, 0.11 }, { x * 0.34, -0.52, z * 0.32, 0.12 } }, 4, "iron", { mat = "metal", d = if i % 2 == 0 then 1 else 2 })
	end
	s:cyl("Chest", 1.76, 0.12, { 0, 0.24, 0 }, "ironDeep", { mat = "metal" })
	s:cyl("Hips", 0.94, 0.4, { 0, 0.02, 0 }, "ironDeep", { mat = "metal" })
	s:cone("Hips", 0.5, 0.5, { 0, -0.1, 0 }, "iron", { mat = "metal", rot = { 180, 0, 0 } })

	-- a long coat thrown open round the flask
	s:mirror(function(side)
		s:tri("Chest", { side * 0.3, 1.22, 0.1 }, { side * 0.98, 0.98, -0.1 }, { side * 0.82, 0.1, -0.66 }, 0.1, "plum")
		s:tri("Chest", { side * 0.98, 1.0, -0.12 }, { side * 0.9, 0.98, 0.5 }, { side * 1.02, -0.5, 0.1 }, 0.1, "plumDeep")
		s:tri("Chest", { side * 0.9, 0.98, 0.46 }, { side * 0.04, 1.16, 0.66 }, { side * 0.5, -0.5, 0.86 }, 0.1, "plum", { d = 2 })
		s:tri("Hips", { side * 0.94, 0.5, -0.36 }, { side * 0.98, 0.5, 0.3 }, { side * 1.02, -1.5, -0.1 }, 0.09, "plum")
		s:tri("Hips", { side * 0.94, 0.5, 0.26 }, { side * 0.3, 0.5, 0.8 }, { side * 0.86, -1.7, 0.7 }, 0.09, "plumDeep")
		-- a collar of four points behind the jaw
		s:tri("Chest", { side * 0.3, 1.2, -0.44 }, { side * 0.62, 1.2, 0.02 }, { side * 0.8, 1.98, -0.16 }, 0.08, "brewDeep")
		s:tri("Chest", { side * 0.58, 1.2, 0.02 }, { side * 0.06, 1.2, 0.5 }, { side * 0.44, 2.14, 0.5 }, 0.08, "plum")
	end)
	s:tri("Hips", { -0.36, 0.5, 0.82 }, { 0.36, 0.5, 0.82 }, { 0, -1.86, 0.92 }, 0.09, "plum", { d = 2 })

	-- iron neck of the flask
	s:bone("Neck", "Chest", { 0, 1.2, 0 })
	s:cyl("Neck", 0.7, 0.34, { 0, -0.08, 0 }, "glass", { mat = "glass", a = 0.7 })
	s:cyl("Neck", 0.86, 0.12, { 0, 0.08, 0 }, "brass", { mat = "metal" })
	s:cyl("Neck", 0.84, 0.1, { 0, -0.22, 0 }, "iron", { mat = "metal", d = 2 })
	s:bone("Head", "Neck", { 0, 0.24, -0.02 })
	s:cyl("Head", 0.34, 0.5, { 0, -0.08, 0.04 }, "shade")

	-- singed hair blown back, a brass ring round one eye, and the cork
	Human.head(s, 0.94, { skin = "skin", shade = "shade", eye = "eye", brow = "hair", jaw = 0.8, tilt = -3, open = 1.36, on = "full" })
	s:ball("Head", { 0.82, 0.66, 0.84 }, { 0, 0.7, 0.1 }, "hair")
	s:mirror(function(side)
		s:cone("Head", 0.2, 0.9, { side * 0.3, 0.76, 0.1 }, "hair", { rot = { 66, side * -34, 0 } })
		s:cone("Head", 0.18, 0.8, { side * 0.34, 0.5, 0.16 }, "hair", { rot = { 92, side * -30, 0 } })
		s:cone("Head", 0.15, 0.62, { side * 0.16, 0.3, 0.3 }, "hair", { rot = { 116, side * -12, 0 }, d = 2 })
		s:tri("Head", { side * 0.16, 0.98, -0.32 }, { side * 0.4, 0.88, -0.18 }, { side * 0.43, 0.5, -0.25 }, 0.05, "hair", { line = false })
		s:ball("Head", { 0.06, 0.06, 0.06 }, { side * 0.76, 1.1, 0.78 }, "glow", { mat = "neon", d = 3, shadow = false })
	end)
	s:cyl("Head", 0.36, 0.05, { 0.17, 0.48, -0.395 }, "brass", { mat = "metal", rot = { 90, -16, 0 }, on = "full" })
	s:tube("Head", { { 0.3, 0.44, -0.4 }, { 0.44, 0.1, -0.24 } }, 0.03, 0.03, "brass", { mat = "metal", d = 3, shadow = false, on = "full" })
	s:mask("Head", { 0.8, 0.94, 0.5 }, { 0, 0.46, -0.24 }, { glow = "glow", drop = 0 })
	s:bone("Cork", "Head", { 0, 0.94, 0.06 }, { -4, 0, -9 })
	s:cyl("Cork", 0.66, 0.62, { 0, 0.22, 0 }, "corkDeep")
	s:cyl("Cork", 0.94, 0.3, { 0, 0.6, 0 }, "cork")
	s:cyl("Cork", 0.8, 0.1, { 0, 0.78, 0 }, "cork", { d = 2 })
	s:cyl("Cork", 0.98, 0.07, { 0, 0.5, 0 }, "iron", { mat = "metal", d = 2 })
	for i = 0, 3 do
		local a = math.rad(i * 90 + 45)
		s:tube("Cork", { { math.sin(a) * 0.36, 0.0, math.cos(a) * 0.36 }, { math.sin(a) * 0.5, 0.52, math.cos(a) * 0.5 }, { 0, 0.88, 0 } }, 0.05, 0.05, "iron", { mat = "metal", d = if i % 2 == 0 then 1 else 2 })
	end

	s:mirror(function(side, L)
		-- thin sleeves with wide cuffs, black gloves with long fingers
		s:bone("Arm" .. L, "Chest", { side * 0.92, 0.9, -0.04 }, { 10, 0, side * 18 })
		s:ball("Arm" .. L, { 0.44, 0.44, 0.46 }, { 0, 0, 0 }, "plum")
		s:tri("Arm" .. L, { side * -0.12, 0.16, -0.24 }, { side * -0.12, 0.16, 0.24 }, { side * 0.52, 0.34, 0 }, 0.09, "iron", { mat = "metal" })
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.04, -0.8, 0 } }, 0.32, 0.26, "plum")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -0.8, 0 }, { if side > 0 then 96 else 62, 0, side * -8 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.6, 0 } }, 0.26, 0.24, "plumDeep")
		s:cone("Fore" .. L, 0.32, 0.6, { 0, -0.58, 0 }, "brewDeep")
		s:cyl("Fore" .. L, 0.64, 0.06, { 0, -0.58, 0 }, "brass", { mat = "metal", d = 2 })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.86, 0 })
		s:tube("Hand" .. L, { { 0, 0.3, 0 }, { 0, 0, 0 } }, 0.2, 0.24, "ink")
		s:ball("Hand" .. L, { 0.28, 0.34, 0.26 }, { 0, 0, 0 }, "ink")
		s:ball("Hand" .. L, { 0.1, 0.28, 0.1 }, { side * -0.14, -0.02, -0.1 }, "ink", { rot = { 20, 0, side * 30 }, d = 2 })
		-- long thin legs in pointed boots
		s:bone("Leg" .. L, "Hips", { side * 0.3, -0.1, 0 })
		s:tube("Leg" .. L, { { 0, 0.1, 0 }, { 0, -0.9, -0.03 } }, 0.36, 0.28, "ink")
		s:tube("Leg" .. L, { { 0, -0.8, -0.03 }, { 0, -1.64, 0.02 } }, 0.32, 0.24, "plumDeep")
		s:cyl("Leg" .. L, 0.4, 0.1, { 0, -0.8, -0.03 }, "brass", { mat = "metal", d = 2 })
		s:bone("Foot" .. L, "Leg" .. L, { 0, -1.74, 0 })
		s:ball("Foot" .. L, { 0.28, 0.34, 0.38 }, { 0, -0.02, 0 }, "plumDeep")
		s:cone("Foot" .. L, 0.15, 0.76, { 0, -0.12, -0.08 }, "plumDeep", { rot = { -84, 0, 0 } })
		s:box("Foot" .. L, { 0.2, 0.16, 0.16 }, { 0, -0.18, 0.14 }, "ink", { d = 2 })
	end)

	-- a belt of small mistakes
	s:box("Hips", { 1.5, 0.12, 0.1 }, { 0, 0.42, -0.72 }, "plumDeep", { rot = { 0, 0, 7 }, d = 2 })
	for i, x in { -0.62, 0.42, 0.7 } do
		s:cyl("Hips", 0.2, 0.34, { x, 0.22 + x * 0.1, -0.8 + math.abs(x) * 0.1 }, if i == 2 then "glow" else "brew", { mat = if i == 2 then "neon" else "glass", d = if i == 1 then 2 else 3 })
		s:cyl("Hips", 0.11, 0.18, { x, 0.44 + x * 0.1, -0.8 + math.abs(x) * 0.1 }, "cork", { d = 3 })
	end
	-- the hot one
	s:bone("Bottle", "HandR", { 0, -0.1, -0.12 }, { -70.9, -172.7, 143.1 })
	s:ball("Bottle", { 0.78, 0.78, 0.78 }, { 0, 0.5, 0 }, "glass", { mat = "glass", a = 0.5 })
	s:ball("Bottle", { 0.6, 0.5, 0.6 }, { 0, 0.44, 0 }, "hot", { mat = "neon" })
	s:cyl("Bottle", 0.24, 0.5, { 0, 1.02, 0 }, "glass", { mat = "glass" })
	s:cyl("Bottle", 0.32, 0.08, { 0, 0.86, 0 }, "iron", { mat = "metal" })
	s:cyl("Bottle", 0.26, 0.2, { 0, 1.3, 0 }, "corkDeep", { d = 2 })
	for i = 0, 2 do
		local a = math.rad(i * 120)
		s:tube("Bottle", { { math.sin(a) * 0.13, 0.86, math.cos(a) * 0.13 }, { math.sin(a) * 0.4, 0.5, math.cos(a) * 0.4 }, { 0, 0.1, 0 } }, 0.05, 0.05, "iron", { mat = "metal", d = 2 })
	end

	s:trail("Bottle", { 0, 0.2, 0 }, { 0, 1.2, 0 }, "FFB347")
	s:socket("Hand", "Bottle", { 0, 0.6, 0 })
	s:socket("Mouth", "Head", { 0, 0.2, -0.56 })
	s:socket("Top", "Head", { 0, 1.9, 0 })

	-- ───── clips ─────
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
	-- the bottle is out of his hand
	local function gone(pose: any): any
		return Moves.under(s, pose, "Bottle")
	end
	local hide = { Hips = { -8, 0, 0, 0, -0.84, 0.3 }, Chest = { -16, 0, 0 }, Head = { -24, 0, 0, 0, -0.5 }, Cork = { 0, 0, 0, 0, -0.2 }, ArmR = { 164, 0, 40 }, ForeR = { -50, 0, -70 }, ArmL = { 164, 0, -40 }, ForeL = { -16, 0, 70 }, LegL = { 60, 0, -24 }, LegR = { 60, 0, 24 }, FootL = { -50, 0, 0 }, FootR = { -50, 0, 0 } }
	s:clip("attack", {
		length = 2.4, hit = 1.1,
		keys = clip({ { 0, {} }, { 0.1, ear, "out" } }, shake(0.15, 6, 0.05), {
			{ 0.54, Moves.with(far, { Hips = { 6, 0, 0, 0, 0.6 }, Head = { 20, 20, 0 }, LegL = { 30, 0, -20 }, LegR = { 30, 0, 20 } }), "out" }, { 0.7, wind, "in" }, { 0.76, wind }, { 0.83, throw, "in" },
			{ 0.84, gone(throw), "hold" }, { 0.9, gone(throw), "out" }, { 1.04, gone(hide), "out" }, { 1.1, gone(hide) },
			-- the bang lifts him off the floor
			{ 1.2, gone(Moves.with(hide, { Hips = { 8, 0, 0, 0, 0.3, 0.5 }, Cork = { 0, 0, 0, 0, 0.8 } })), "out" }, { 1.36, gone(Moves.with(hide, { Hips = { 0, 0, 0, 0, -0.5, 0.5 } })), "in" },
			{ 1.6, gone(Moves.with(hide, { Head = { 6, 20, 0, 0, 0.1 }, Hips = { 0, 0, 0, 0, -0.2, 0.4 } })) },
			-- it worked!
			{ 1.78, gone({ Hips = { 0, 0, 0, 0, 0.36 }, Head = { 14, 0, 0 }, ArmL = { 150, 0, -30 }, ArmR = { -20, 0, 10 }, ForeR = { -20, 0, 0 }, LegL = { 30, 0, -10 } }), "out" },
			{ 1.79, { Hips = { 0, 0, 0, 0, 0.36 }, Head = { 14, 0, 0 }, ArmL = { 150, 0, -30 }, ArmR = { -20, 0, 10 }, ForeR = { -20, 0, 0 }, Bottle = { 39, -7.1, -20 }, LegL = { 30, 0, -10 } }, "hold" },
			{ 1.96, { ArmL = { 140, 0, -30 }, ArmR = { -20, 0, 10 }, ForeR = { -20, 0, 0 }, Bottle = { 39, -7.1, -20 } }, "in" }, { 2.3, {} },
		}),
		faces = { { 0, "happy" }, { 0.48, "hurt" }, { 0.7, "angry" }, { 0.98, "blink" }, { 1.55, "open" }, { 1.74, "happy" }, { 2.2, "open" } },
		cues = { { 0.15, "tick" }, { 0.25, "tick" }, { 0.35, "tick" }, { 0.83, "throw" }, { 1.36, "tap" }, { 1.96, "tap" } },
	})
	Moves.hits(s, {
		low = 1.25, fall = "back",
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
