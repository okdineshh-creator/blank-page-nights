--!strict
-- Stoker: a skinny, sooty fire-feeder with a small stove on the back and a shovel full of live coals.
-- Habit: opens the lunch box, smells it, hears the fire, shuts the lunch box again.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)

local SMOKE, EMBER, FIRE = Color3.fromHex("6A6078"), Color3.fromHex("FFD27A"), Color3.fromHex("FF7A1A")

return function(s: Kit.Builder)
	s:palette({
		skin = "D99870", soot = "8C5A48", cream = "FFE6C2", coal = "2B2434", iron = "5A5270", leather = "8A4A30", scarf = "E2437F",
		brass = "DBA445", ash = "D8D2DC", glow = "FF9A3C", hot = "FF5A2A", eye = "5A3A7A", cheek = "E0705A",
	})
	s.info.height = 5.6

	s:bone("Hips", "Root", { 0, 1.62, 0 })
	s:bone("Chest", "Hips", { 0, 0.55, 0 })
	s:bone("Neck", "Chest", { 0, 0.95, 0 })
	s:bone("Head", "Neck", { 0, 0.08, -0.04 })

	-- striped shirt, braces, trousers three sizes too big
	s:ball("Chest", { 1.3, 1.5, 1.0 }, { 0, 0.22, 0 }, "cream")
	s:cyl("Chest", 1.28, 0.17, { 0, 0.42, 0 }, "scarf", { d = 2 })
	s:cyl("Chest", 1.32, 0.17, { 0, 0.08, 0 }, "scarf", { d = 2 })
	s:cyl("Hips", 1.34, 0.5, { 0, 0.14, 0 }, "coal")
	s:ball("Hips", { 1.34, 0.9, 1.14 }, { 0, -0.12, 0 }, "coal")
	s:mirror(function(side)
		s:box("Chest", { 0.18, 1.36, 0.1 }, { side * 0.36, 0.2, -0.5 }, "leather", { rot = { 6, 0, side * -4 } })
		s:cyl("Hips", 0.24, 0.1, { side * 0.36, 0.26, -0.66 }, "brass", { mat = "metal", rot = { 90, 0, 0 }, d = 2 })
	end)
	-- a scarf against the heat
	s:cyl("Neck", 0.94, 0.34, { 0, -0.02, 0 }, "scarf")
	s:tri("Neck", { -0.5, -0.04, -0.46 }, { 0.5, -0.04, -0.46 }, { 0.06, -0.66, -0.6 }, 0.1, "scarf", { d = 2 })

	-- the stove he carries: belly, window, bent chimney
	s:bone("Stove", "Chest", { 0, 0.3, 0.92 }, { -4, 0, 0 })
	s:cyl("Stove", 1.36, 1.4, { 0, 0, 0 }, "iron", { mat = "metal" })
	s:ball("Stove", { 1.4, 0.7, 1.4 }, { 0, 0.72, 0 }, "iron", { mat = "metal" })
	s:cyl("Stove", 1.5, 0.16, { 0, 0.62, 0 }, "brass", { mat = "metal", d = 2 })
	s:cyl("Stove", 1.5, 0.16, { 0, -0.62, 0 }, "brass", { mat = "metal", d = 2 })
	s:cyl("Stove", 0.72, 0.12, { 0, 0.02, 0.66 }, "brass", { mat = "metal", rot = { 90, 0, 0 } })
	s:cyl("Stove", 0.54, 0.16, { 0, 0.02, 0.67 }, "glow", { mat = "neon", rot = { 90, 0, 0 } })
	s:box("Stove", { 0.6, 0.07, 0.2 }, { 0, 0.02, 0.68 }, "coal", { d = 2 })
	s:bone("Pipe", "Stove", { 0.24, 0.95, 0.06 })
	s:curve("Pipe", { { 0, -0.2, 0, 0.4 }, { 0, 0.7, 0, 0.36 }, { 0.12, 1.15, 0, 0.36 }, { 0.56, 1.4, 0, 0.36 }, { 0.66, 1.95, 0, 0.36 } }, 6, "iron", { mat = "metal" })
	s:cyl("Pipe", 0.54, 0.16, { 0.66, 1.98, 0 }, "brass", { mat = "metal" })
	s:cone("Pipe", 0.44, 0.34, { 0.66, 2.24, 0 }, "coal")
	s:sway({ "Pipe" }, { stiff = 110, damp = 6, lift = 14, wind = 1 })

	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 0.68, 0.62, 0 }, { 6, 0, side * 16 })
		s:ball("Arm" .. L, { 0.58, 0.56, 0.58 }, { 0, 0.02, 0 }, "cream")
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.04, -0.66, 0 } }, 0.4, 0.34, "skin")
		s:cyl("Arm" .. L, 0.5, 0.18, { 0, -0.24, 0 }, "scarf", { d = 2 })
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -0.66, 0 }, { if side > 0 then 64 else 20, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.46, 0 } }, 0.34, 0.36, "skin")
		s:cone("Fore" .. L, 0.42, 0.66, { 0, -0.62, 0 }, "leather")
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.76, 0 })
		s:ball("Hand" .. L, { 0.56, 0.54, 0.56 }, { 0, 0, 0 }, "leather")
		s:ball("Hand" .. L, { 0.2, 0.34, 0.2 }, { side * -0.25, 0.06, -0.12 }, "leather", { rot = { 20, 0, side * 30 }, d = 2 })
		s:bone("Leg" .. L, "Hips", { side * 0.38, -0.14, 0 })
		s:ball("Leg" .. L, { 0.8, 0.96, 0.84 }, { side * 0.02, -0.3, 0 }, "coal")
		s:cyl("Leg" .. L, 0.6, 0.18, { side * 0.02, -0.76, 0 }, "leather", { d = 2 })
		s:bone("Foot" .. L, "Leg" .. L, { side * 0.03, -1.16, 0 })
		s:ball("Foot" .. L, { 0.7, 0.66, 0.72 }, { 0, 0.06, 0 }, "leather")
		s:ball("Foot" .. L, { 0.8, 0.56, 1.1 }, { 0, -0.06, -0.26 }, "leather")
		s:cyl("Foot" .. L, 0.64, 0.26, { 0, -0.06, -0.62 }, "iron", { mat = "metal", rot = { 78, 0, 0 }, d = 2 })
		s:box("Foot" .. L, { 0.74, 0.14, 1.2 }, { 0, -0.27, -0.18 }, "coal", { d = 2 })
	end)

	-- the lunch nobody eats
	s:bone("Lunch", "HandL", { 0, -0.16, 0 })
	s:curve("Lunch", { { 0, -0.42, 0.36, 0.09 }, { 0, -0.06, 0, 0.1 }, { 0, -0.42, -0.36, 0.09 } }, 4, "brass", { mat = "metal", d = 2 })
	s:box("Lunch", { 0.56, 0.56, 1.0 }, { 0, -0.7, 0 }, "ash", { mat = "metal" })
	s:cyl("Lunch", 0.56, 1.02, { 0, -0.44, 0 }, "scarf", { rot = { 90, 0, 0 } })
	s:sway({ "Lunch" }, { stiff = 60, damp = 5, lift = 40, wind = 3 })

	-- head: white ash hair, soot everywhere but around the eyes, cap with a small lamp
	s:ball("Head", { 1.64, 1.54, 1.5 }, { 0, 0.72, 0 }, "skin")
	s:ball("Head", { 1.5, 0.74, 1.4 }, { 0, 0.34, -0.03 }, "soot", { on = "full", d = 2 })
	s:mirror(function(side)
		s:ball("Head", { 0.42, 0.52, 0.2 }, { side * 0.84, 0.7, 0 }, "skin")
		s:ball("Head", { 0.62, 0.56, 0.3 }, { side * 0.34, 0.74, -0.58 }, "cream", { rot = { 0, side * -14, 0 }, d = 2, shadow = false, on = "full" })
		s:cone("Head", 0.34, 0.86, { side * 0.6, 0.98, 0.14 }, "ash", { rot = { 0, 0, side * -118 } })
		s:cone("Head", 0.32, 0.8, { side * 0.44, 0.62, 0.5 }, "ash", { rot = { 40, 0, side * -140 }, d = 2 })
	end)
	s:cone("Head", 0.28, 0.6, { -0.28, 1.16, -0.62 }, "ash", { rot = { -20, 0, 196 }, shadow = false })
	s:cone("Head", 0.28, 0.72, { 0.16, 1.2, -0.66 }, "ash", { rot = { -20, 0, 156 }, shadow = false })
	s:bone("Cap", "Head", { 0, 1.24, 0.06 }, { -6, 0, 9 })
	s:ball("Cap", { 1.9, 0.86, 1.84 }, { 0.06, 0.12, 0.08 }, "coal")
	s:ball("Cap", { 1.5, 0.2, 1.1 }, { 0, -0.06, -0.76 }, "coal")
	s:cyl("Cap", 1.72, 0.2, { 0, -0.1, 0.02 }, "scarf", { d = 2 })
	s:cyl("Cap", 0.46, 0.26, { 0, 0.2, -0.82 }, "brass", { mat = "metal", rot = { 80, 0, 0 } })
	s:cyl("Cap", 0.32, 0.32, { 0, 0.2, -0.84 }, "glow", { mat = "neon", rot = { 80, 0, 0 }, shadow = false })
	s:eyes("Head", { 0.34, 0.72, -0.72 }, { 0.3, 0.42 }, "eye", { brow = "ash", tilt = 4, turn = 16, on = "full" })
	s:mask("Head", { 1.52, 1.28, 0.7 }, { 0, 0.62, -0.46 }, { glow = "glow", drop = -0.06 })
	s:ball("Head", { 0.26, 0.22, 0.24 }, { 0, 0.54, -0.78 }, "cheek", { d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.46, 0.16, 0.07 }, { 0.06, 0.3, -0.72 }, "cream", { rot = { 0, 0, 6 }, face = "open|blink", d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.09, 0.14, 0.09 }, { 0.1, 0.3, -0.73 }, "coal", { face = "open|blink|angry", d = 3, shadow = false, on = "full" })
	s:box("Head", { 0.6, 0.2, 0.08 }, { 0, 0.29, -0.71 }, "cream", { face = "angry", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.34, 0.34, 0.1 }, { 0, 0.27, -0.7 }, "coal", { face = "hurt", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.58, 0.32, 0.12 }, { 0, 0.29, -0.69 }, "coal", { face = "happy", d = 2, shadow = false, on = "full" })

	-- the shovel, taller than he is, loaded
	s:bone("Shovel", "HandR", { 0, 0, -0.06 }, { -75.2, 13, -36.2 })
	s:cyl("Shovel", 0.2, 3.7, { 0, 0.3, 0 }, "leather")
	s:cyl("Shovel", 0.24, 0.72, { 0, -1.6, 0 }, "iron", { mat = "metal", rot = { 0, 0, 90 }, d = 2 })
	s:cyl("Shovel", 0.32, 0.44, { 0, 2.0, 0 }, "brass", { mat = "metal", d = 2 })
	s:box("Shovel", { 1.0, 1.3, 0.12 }, { 0, 2.75, 0.1 }, "iron", { mat = "metal" })
	s:mirror(function(side)
		s:box("Shovel", { 0.5, 1.3, 0.12 }, { side * 0.66, 2.75, -0.04 }, "iron", { mat = "metal", rot = { 0, side * 38, 0 } })
	end)
	s:tri("Shovel", { -0.86, 3.38, 0.06 }, { 0.86, 3.38, 0.06 }, { 0, 3.95, 0.02 }, 0.12, "glow", { mat = "neon" })
	for i, p in { { -0.28, 2.6, -0.16, 0.6 }, { 0.3, 2.72, -0.14, 0.54 }, { 0.02, 3.06, -0.12, 0.5 } } do
		s:ball("Shovel", { p[4], p[4] * 0.9, p[4] * 0.9 }, { p[1], p[2], p[3] }, if i == 2 then "coal" else "hot", { mat = if i == 2 then "stone" else "neon", d = if i == 1 then 1 else 2 })
	end
	s:trail("Shovel", { 0, 1.8, 0 }, { 0, 3.9, 0 }, "glow")
	s:socket("Hand", "Shovel", { 0, 3, 0 })
	s:socket("Smoke", "Pipe", { 0.66, 2.4, 0 })
	s:socket("Mouth", "Head", { 0, 0.3, -0.8 })
	s:socket("Top", "Head", { 0, 2.0, 0 })

	s:clip("idle", {
		length = 6, loop = true,
		waves = { { "Hips", "y", 0.05, 1.5 }, { "Chest", "rx", 2, 1.5, 0.2 }, { "Stove", "rx", 1.6, 0.5 }, { "Pipe", "rz", 3, 1 }, { "Shovel", "rz", 2, 3 } },
		keys = {
			-- lunch at last: up to the nose, one deep sniff, then the stove kicks him in the back
			ArmL = { { 0, 0, 0, 0 }, { 1, 0, 0, 0 }, { 1.4, 62, 0, 22, e = "back" }, { 2.6, 64, 0, 22 }, { 2.72, 40, 0, -20, e = "out" }, { 3.3, 0, 0, -8 }, { 4.6, 0, 0, 0 } },
			ForeL = { { 0, 0, 0, 0 }, { 1, 0, 0, 0 }, { 1.4, 62, 0, 0, e = "back" }, { 2.6, 60, 0, 0 }, { 2.72, 40, 0, 0 }, { 3.3, 0, 0, 0 } },
			Lunch = { { 0, 0, 0, 0 }, { 1, 0, 0, 0 }, { 1.4, -124, 0, 0 }, { 1.9, -118, 0, 0 }, { 2.1, -128, 0, 0 }, { 2.6, -124, 0, 0 }, { 2.72, -70, 0, 0 }, { 3.3, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 1, 0, 0, 0 }, { 1.4, -18, 12, 0 }, { 1.7, -22, 12, 0 }, { 2.1, 6, 12, 0, e = "out" }, { 2.6, -8, 12, 0 }, { 2.72, 20, 0, 0, e = "out" }, { 3.05, 0, -68, 0, e = "back" }, { 3.9, 4, -68, 0 }, { 4.3, -20, 0, 0 }, { 5.2, -14, 0, 0 }, { 5.8, 0, 0, 0 } },
			Hips = { { 0, 0, 0, 0 }, { 2.6, 0, 0, 0 }, { 2.7, -10, 0, 0, y = 0.2, z = -0.3, e = "out" }, { 2.95, 0, 0, 0, y = -0.06 }, { 3.2, 0, -16, 0 }, { 3.9, 0, -16, 0 }, { 4.3, 0, 0, 0 } },
			Chest = { { 0, 0, 0, 0 }, { 2.1, 6, 0, 0 }, { 2.6, 0, 0, 0 }, { 3.2, 0, -22, 0 }, { 3.9, 0, -22, 0 }, { 4.3, -10, 0, 0 }, { 5.2, -8, 0, 0 }, { 5.8, 0, 0, 0 } },
			Stove = { { 0, 0, 0, 0 }, { 2.5, 0, 0, 0 }, { 2.6, -14, 0, 0, y = 0.24, e = "out" }, { 2.74, 6, 0, 0 }, { 2.86, -5, 0, 5 }, { 3.0, 0, 0, 0 } },
		},
		faces = { { 0, "open" }, { 1.5, "happy" }, { 2.62, "hurt" }, { 3.1, "angry" }, { 4.3, "blink" }, { 5.0, "open" } }, cues = { { 1.4, "tick" }, { 2.6, "knock" } },
	})
	-- bent under the stove, shovel on the shoulder
	Moves.walk(s, {
		time = 0.44, stride = 42, bob = 0.14, arms = 24, lean = 15, sway = 6, hold = { "ArmR", "ForeR" },
		waves = {
			{ "ArmR", "rx", 34, 100, 0.25 }, { "ArmR", "rz", 8, 100, 0.25 }, { "ForeR", "rx", 44, 100, 0.25 }, { "Shovel", "rx", -18.7, 100, 0.25 }, { "Shovel", "rz", -5.3, 100, 0.25 },
			{ "ArmR", "rx", 4, 0.22 }, { "Stove", "rz", 5, 0.44 }, { "Pipe", "rz", 7, 0.44, 0.3 },
		},
	})
	-- digs into his own stove behind his back, whips it all round, and cannot stop
	local dig = { Hips = { 10, -40, 0, 0, -0.15, 0.2 }, Chest = { 14, -20, 0 }, Head = { 6, -40, 0 }, ArmR = { 40, 0, 50 }, ForeR = { 30, 0, 0 }, Shovel = { 20.1, -23.3, -98.6 }, ArmL = { 50, 0, -30 }, LegL = { 14, 0, -8 }, LegR = { -14, 0, 8 }, Stove = { -8, 0, 0 } }
	local wind = { Hips = { 4, -74, 0, 0, -0.35, 0.35 }, Chest = { 8, -34, 0 }, Head = { -6, 94, 0 }, ArmR = { -24, 0, 46 }, ForeR = { -30, 0, 0 }, Shovel = { -58.1, 66.5, -99.5 }, ArmL = { 76, 0, 10 }, LegL = { 28, 0, -16 }, LegR = { -20, 0, 16 }, FootR = { 14, 0, 0 } }
	local hit = { Hips = { -10, 34, 0, 0, -0.4, -0.9 }, Chest = { -16, 30, 0 }, Head = { 14, -44, 0 }, ArmR = { 72, 0, 8 }, ForeR = { -44, 0, 0 }, Shovel = { -41.5, 34.2, -78.1 }, ArmL = { -40, 0, -60 }, LegL = { 44, 0, -8 }, LegR = { -44, 0, 8 }, FootR = { 36, 0, 0 }, FootL = { -30, 0, 0 } }
	local over = { Hips = { -6, 120, 0, 0, -0.1, -0.9 }, Chest = { -8, 46, 0 }, Head = { 8, -30, 0 }, ArmR = { 74, 0, -10 }, ForeR = { -44, 0, 0 }, Shovel = { -33.6, 26.5, -75.8 }, ArmL = { -30, 0, -80 }, LegL = { 10, 0, -10 }, LegR = { 30, 0, 24 } }
	local round = { Hips = { 10, 300, 0, 0, 0.35, -0.6 }, Chest = { 10, 20, 0 }, Head = { 14, 0, 12 }, ArmR = { 74, 0, 6 }, ForeR = { -44, 0, 0 }, Shovel = { -33.6, 26.5, -75.8 }, ArmL = { 30, 0, -96 }, LegL = { -10, 0, -6 }, LegR = { 60, 0, 30 } }
	local tip = { Hips = { -14, 360, 16, 0, 0, -0.4 }, Chest = { -20, 0, 10 }, Head = { 20, 0, -10 }, ArmR = { 60, 0, 60 }, ArmL = { 40, 0, -90 }, LegL = { 10, 0, -4 }, LegR = { -40, 0, 14 } }
	local tipBack = Moves.with(tip, { Hips = { -14, 0, 16, 0, 0, -0.4 } })
	local reel = { Hips = { 16, 0, -14, 0, 0.06, 0.2 }, Chest = { 18, 0, -8 }, Head = { 6, 0, 10 }, ArmR = { 20, 0, 50 }, ArmL = { 120, 0, -60 }, LegL = { 44, 0, -10 }, LegR = { -10, 0, 6 } }
	local swing = Moves.poses({
		{ 0, {} }, { 0.24, dig, "out" }, { 0.4, dig }, { 0.72, wind, "out" }, { 0.82, wind }, { 0.95, hit, "in" }, { 1.06, over, "out" }, { 1.3, round, "lin" }, { 1.5, tip, "out" },
		{ 1.51, tipBack, "hold" }, { 1.74, reel }, { 1.94, { Hips = { -6, 0, 5 } } }, { 2.1, {} },
	})
	s:clip("attack", { length = 2.2, hit = 0.95, keys = swing, faces = { { 0, "open" }, { 0.2, "happy" }, { 0.6, "angry" }, { 1.2, "hurt" }, { 1.95, "open" } }, cues = { { 0.24, "scrape" }, { 0.85, "whoosh" }, { 1.5, "step" }, { 1.76, "step" } } })
	Moves.hits(s, {
		low = 0.95, fall = "spin", side = -1,
		hurt = { Lunch = { { 0, 0, 0, 0 }, { 0.1, -60, 0, 0, e = "out" }, { 0.36, 0, 0, 0 } }, Cap = { { 0, 0, 0, 0 }, { 0.1, 8, 0, 0, y = 0.4, e = "out" }, { 0.26, 0, 0, 0, e = "in" } } },
		launch = { Cap = { { 0, 0, 0, 0 }, { 0.3, 40, 60, 0, y = 0.9, e = "out" }, { 0.7, 0, 0, 0 } }, Shovel = { { 0, 0, 0, 0 }, { 0.3, 60, 0, -40 }, { 1, 0, 0, 0 } } },
		-- the last thing he does is save his lunch
		down = { ArmL = { { 0, 0, 0, 0 }, { 0.28, 120, 0, -40 }, { 0.7, 150, 0, -10 }, { 1.0, 146, 0, -10 } }, Lunch = { { 0, 0, 0, 0 }, { 0.7, -130, 0, 0 } }, Cap = { { 0, 0, 0, 0 }, { 0.6, 0, 0, 0, y = 0.6, e = "out" }, { 0.8, -24, 0, 0, z = -0.2, e = "in" } } },
	})
	-- digs himself out of the floor
	s:clip("spawn", {
		length = 1.2, fade = 0,
		keys = {
			Root = { { 0, 0, 0, 0, y = -6.6 }, { 0.12, 0, 0, 0, y = -3.2, e = "out" }, { 0.22, 0, 0, 0, y = -4 }, { 0.48, 0, 0, 0, y = 2.4, e = "out" }, { 0.72, 0, 0, 0, e = "in" } },
			Hips = { { 0, 0, 0, 0 }, { 0.24, 0, 0, 0 }, { 0.72, 0, 360, 0 }, { 0.73, 0, 0, 0, e = "hold" }, { 0.8, -10, 0, 0, y = -0.5, e = "out" }, { 1.0, 4, 0, 0, y = 0.08 }, { 1.15, 0, 0, 0 } },
			ArmR = { { 0, 144, 0, 0 }, { 0.6, 144, 0, 20 }, { 0.8, 30, 0, 40, e = "out" }, { 1.15, 0, 0, 0 } }, ForeR = { { 0, -44, 0, 0 }, { 0.6, -44, 0, 0 }, { 1.0, 0, 0, 0 } },
			Shovel = { { 0, -71.3, 85.5, -104.4 }, { 0.6, -71.3, 85.5, -104.4 }, { 1.0, 0, 0, 0 } },
			ArmL = { { 0, 10, 0, 0 }, { 0.4, 30, 0, -90, e = "out" }, { 0.8, 20, 0, -50 }, { 1.15, 0, 0, 0 } },
			LegL = { { 0, 0, 0, 0 }, { 0.48, 60, 0, -14 }, { 0.72, 10, 0, -10 }, { 0.8, 44, 0, -14 }, { 1.05, 0, 0, 0 } }, LegR = { { 0, 0, 0, 0 }, { 0.48, 20, 0, 14 }, { 0.72, 0, 0, 10 }, { 0.8, 34, 0, 14 }, { 1.05, 0, 0, 0 } },
			Head = { { 0, 30, 0, 0 }, { 0.5, 20, 0, 0 }, { 0.8, -16, 0, 0, e = "out" }, { 1.1, 0, 0, 0 } },
			Cap = { { 0, 0, 0, 0 }, { 0.6, 0, 0, 0 }, { 0.84, 0, 40, 0, y = 0.7, e = "out" }, { 1.02, 0, 0, 0, e = "in" } },
		},
		faces = { { 0, "angry" }, { 0.8, "happy" }, { 1.1, "open" } }, cues = { { 0, "scrape" }, { 0.24, "crash" }, { 0.72, "land" }, { 1.02, "tick" } },
	})
	-- stamps the beat with the shovel, lunch box over his head
	s:clip("cheer", {
		length = 1, loop = true,
		keys = {
			Hips = { { 0, 0, 0, -6, y = -0.16 }, { 0.25, 0, 0, 0, y = 0.4, e = "out" }, { 0.5, 0, 0, 6, y = -0.16, e = "in" }, { 0.75, 0, 0, 0, y = 0.4, e = "out" }, { 1, 0, 0, -6, y = -0.16, e = "in" } },
			ArmR = { { 0, -6, 0, 4 }, { 0.25, 30, 0, 10, e = "out" }, { 0.5, -6, 0, 4, e = "in" }, { 0.75, 30, 0, 10, e = "out" }, { 1, -6, 0, 4, e = "in" } },
			ForeR = { { 0, 0, 0, 0 }, { 0.25, 36, 0, 0, e = "out" }, { 0.5, 0, 0, 0, e = "in" }, { 0.75, 36, 0, 0, e = "out" }, { 1, 0, 0, 0, e = "in" } },
			Shovel = { { 0, 6, 0, 0 }, { 0.25, -56, 0, 0, e = "out" }, { 0.5, 6, 0, 0, e = "in" }, { 0.75, -56, 0, 0, e = "out" }, { 1, 6, 0, 0, e = "in" } },
			ArmL = { { 0, 146, 0, -46 } }, ForeL = { { 0, 6, 0, 0 } }, Lunch = { { 0, -172, 0, -30 }, { 0.5, -172, 0, 30 }, { 1, -172, 0, -30 } },
			LegL = { { 0, 0, 0, -4 }, { 0.25, 50, 0, -6, e = "out" }, { 0.5, 0, 0, -4 }, { 0.75, -14, 0, -4 }, { 1, 0, 0, -4 } }, LegR = { { 0, 0, 0, 4 }, { 0.25, -14, 0, 4 }, { 0.5, 0, 0, 4 }, { 0.75, 50, 0, 6, e = "out" }, { 1, 0, 0, 4 } },
			Head = { { 0, 0, 0, 8 }, { 0.25, 12, 0, 0 }, { 0.5, 0, 0, -8 }, { 0.75, 12, 0, 0 }, { 1, 0, 0, 8 } },
		},
		faces = { { 0, "happy" } }, cues = { { 0.02, "stomp" }, { 0.5, "stomp" } },
	})
	Moves.settle(s)

	-- ───── aura: the chimney never stops, and sparks fall out of it ─────
	s:aura(function(d, t, c)
		local top = c.socket("Smoke").Position
		local n = if c.low then 2 else 5
		for i = 1, n do
			local age = (t * 0.7 + i / n) % 1
			local drift = Vector3.new(math.sin(t * 0.7 + i * 2) * 0.5, age * 3.2, 0.5 * age + math.cos(i * 3) * 0.3) * (0.4 + age)
			d:ball(top + drift, 0.4 + age * 1.1, SMOKE:Lerp(FIRE, math.max(0, 0.5 - age * 2)), 0.75 * (1 - age) * c.power, "smooth")
		end
		for i = 1, n do
			local age = (t * 1.1 + i * 0.37) % 1
			local a = i * 2.4 + math.floor(t * 1.1 + i * 0.37)
			d:ball(top + Vector3.new(math.cos(a) * age * 1.6, age * 1.4 - age * age * 4.6, math.sin(a) * age * 1.6), 0.15 * (1 - age * 0.7), EMBER, c.power * (1 - age * age))
		end
		d:light((c.bone("Stove") * CFrame.new(0, 0, 1)).Position, FIRE, 7, (0.2 + 0.05 * math.sin(t * 9)) * c.power)
	end)
end
