--!strict
-- Stoker: a lean fire-feeder, burnt black to the elbows, with an iron stove on his back and a shovel full of live coals.
-- Habit: opens the lunch box, smells it, hears the fire, shuts the lunch box again.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)
local Human = require(script.Parent.Parts.human)

local SMOKE, EMBER, FIRE = Color3.fromHex("4E4650"), Color3.fromHex("FFC46A"), Color3.fromHex("F0641E")

return function(s: Kit.Builder)
	s:palette({
		skin = "A87658", shade = "5E3C30", soot = "35282A", linen = "85786A", linenDeep = "5A5048", iron = "3E4147", ironDeep = "25272C", ironEdge = "666B74",
		leather = "4C2F22", leatherDeep = "2B1C19", wine = "6E1E28", wineDeep = "42131B", brass = "8F6638", ash = "A8A29A", glow = "FF9A3C", hot = "E2501C", eye = "F0A040", ink = "17131C",
	})
	s.info.height = 5.8

	s:bone("Hips", "Root", { 0, 2.34, 0 })
	s:bone("Chest", "Hips", { 0, 0.6, 0 })
	s:bone("Neck", "Chest", { 0, 0.98, 0 })
	s:bone("Head", "Neck", { 0, 0.06, -0.05 })

	-- a torn linen shirt under a long apron of thick leather
	s:ball("Hips", { 0.94, 0.72, 0.78 }, { 0, 0.04, 0 }, "leatherDeep")
	s:ball("Chest", { 0.92, 1.0, 0.72 }, { 0, -0.04, 0 }, "linenDeep")
	s:ball("Chest", { 1.2, 1.06, 0.86 }, { 0, 0.46, 0 }, "linen")
	s:tri("Chest", { -0.34, 0.86, -0.36 }, { 0.34, 0.86, -0.36 }, { 0, 0.2, -0.46 }, 0.12, "skin", { d = 2 })
	s:box("Chest", { 0.74, 0.84, 0.12 }, { 0, 0.12, -0.4 }, "leather", { rot = { 5, 0, 0 } })
	s:cyl("Hips", 1.0, 0.22, { 0, 0.26, 0 }, "ironDeep", { mat = "metal" })
	s:mirror(function(side)
		s:tri("Hips", { side * 0.02, 0.24, -0.44 }, { side * 0.52, 0.24, -0.24 }, { side * 0.3, -1.5, -0.5 }, 0.1, "leather")
		s:tri("Hips", { side * 0.52, 0.24, -0.2 }, { side * 0.46, 0.24, 0.32 }, { side * 0.66, -1.05, 0.14 }, 0.08, "leatherDeep", { d = 2 })
		-- straps that carry the stove
		s:box("Chest", { 0.17, 1.3, 0.1 }, { side * 0.36, 0.42, -0.42 }, "leatherDeep", { rot = { 6, 0, side * -5 } })
		s:box("Chest", { 0.22, 0.2, 0.08 }, { side * 0.36, 0.34, -0.48 }, "brass", { mat = "metal", rot = { 6, 0, 0 }, d = 2 })
		s:box("Chest", { 0.16, 0.12, 0.8 }, { side * 0.38, 0.98, 0.1 }, "leatherDeep", { d = 2 })
		s:ball("Hips", { 0.12, 0.12, 0.08 }, { side * 0.24, -0.1, -0.5 }, "brass", { mat = "metal", d = 3 })
	end)
	-- a scarf wound twice, one torn end
	s:cyl("Neck", 0.66, 0.3, { 0, -0.02, 0 }, "wine")
	s:cyl("Neck", 0.76, 0.18, { 0, -0.14, 0 }, "wineDeep", { rot = { 6, 0, 5 } })
	s:tri("Neck", { 0.1, -0.12, -0.42 }, { 0.38, -0.08, -0.36 }, { 0.34, -1.1, -0.5 }, 0.07, "wine")

	-- the stove he carries: iron belly, barred window, vents that glow at the sides, a crooked chimney
	s:bone("Stove", "Chest", { 0, 0.34, 0.8 }, { -4, 0, 0 })
	s:cyl("Stove", 1.14, 1.5, { 0, 0, 0 }, "iron", { mat = "metal" })
	s:cone("Stove", 0.62, 0.62, { 0, 0.74, 0 }, "ironDeep", { mat = "metal" })
	s:cyl("Stove", 1.26, 0.14, { 0, 0.72, 0 }, "ironEdge", { mat = "metal" })
	s:cyl("Stove", 1.26, 0.14, { 0, -0.7, 0 }, "ironEdge", { mat = "metal" })
	s:cyl("Stove", 0.7, 0.14, { 0, 0.04, 0.54 }, "ironDeep", { mat = "metal", rot = { 90, 0, 0 } })
	s:cyl("Stove", 0.52, 0.18, { 0, 0.04, 0.55 }, "glow", { mat = "neon", rot = { 90, 0, 0 } })
	for i = -1, 1 do
		s:box("Stove", { 0.07, 0.6, 0.12 }, { i * 0.17, 0.04, 0.64 }, "ironDeep", { mat = "metal", d = if i == 0 then 1 else 2 })
	end
	s:mirror(function(side)
		for i = 0, 2 do
			s:box("Stove", { 0.08, 0.09, 0.36 }, { side * 0.56, 0.32 - i * 0.24, -0.02 }, "hot", { mat = "neon", rot = { 0, side * 8, 0 }, d = if i == 1 then 1 else 2 })
		end
		s:tri("Stove", { side * 0.3, -0.72, 0.3 }, { side * 0.56, -0.72, -0.1 }, { side * 0.5, -1.2, 0.2 }, 0.1, "iron", { mat = "metal", d = 2 })
	end)
	s:bone("Pipe", "Stove", { 0.24, 0.95, 0.06 })
	s:curve("Pipe", { { -0.06, -0.2, 0, 0.32 }, { 0, 0.6, 0, 0.3 }, { 0.2, 0.96, 0, 0.3 }, { 0.56, 1.24, 0, 0.3 }, { 0.66, 1.95, 0, 0.3 } }, 6, "iron", { mat = "metal" })
	s:cyl("Pipe", 0.44, 0.12, { 0.66, 1.94, 0 }, "ironEdge", { mat = "metal" })
	s:cyl("Pipe", 0.26, 0.14, { 0.66, 1.98, 0 }, "hot", { mat = "neon", d = 2 })
	for i = 0, 2 do
		local a = math.rad(i * 120)
		s:cone("Pipe", 0.06, 0.4, { 0.66 + math.cos(a) * 0.19, 1.96, math.sin(a) * 0.19 }, "ironEdge", { mat = "metal", d = 2 })
	end
	s:sway({ "Pipe" }, { stiff = 110, damp = 6, lift = 14, wind = 1 })

	s:mirror(function(side, L)
		-- bare arms, soot to the elbow, one iron shoulder on the side he turns to the fire
		s:bone("Arm" .. L, "Chest", { side * 0.66, 0.74, 0 }, { 6, 0, side * 15 })
		if side < 0 then
			s:ball("Arm" .. L, { 0.66, 0.54, 0.74 }, { side * 0.04, 0.06, 0 }, "iron", { mat = "metal" })
			for i = 0, 2 do
				s:tri("Arm" .. L, { side * 0.02, 0.24 - i * 0.18, -0.32 }, { side * 0.02, 0.24 - i * 0.18, 0.32 }, { side * (0.66 - i * 0.06), 0.24 - i * 0.26, 0 }, 0.09, if i == 1 then "ironDeep" else "ironEdge", { mat = "metal", d = if i == 2 then 2 else 1 })
			end
		else
			s:ball("Arm" .. L, { 0.5, 0.48, 0.52 }, { 0, 0.02, 0 }, "linen")
			s:cyl("Arm" .. L, 0.44, 0.1, { side * 0.02, -0.28, 0 }, "ironDeep", { mat = "metal", rot = { 0, 0, side * 4 }, d = 2 })
		end
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.04, -0.8, 0 } }, 0.38, 0.3, "skin")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -0.8, 0 }, { if side > 0 then 64 else 20, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0.02, 0 }, { 0, -0.56, 0 } }, 0.32, 0.27, "soot")
		s:box("Fore" .. L, { 0.05, 0.4, 0.05 }, { side * 0.13, -0.22, -0.04 }, "hot", { mat = "neon", rot = { 0, 0, side * 12 }, d = 2, shadow = false })
		s:cone("Fore" .. L, 0.27, 0.5, { 0, -0.62, 0 }, "leather")
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.76, 0 })
		s:ball("Hand" .. L, { 0.34, 0.38, 0.36 }, { 0, 0, 0 }, "leatherDeep")
		s:ball("Hand" .. L, { 0.13, 0.25, 0.13 }, { side * -0.15, 0.04, -0.1 }, "leatherDeep", { rot = { 20, 0, side * 30 }, d = 3 })
		-- legs in heavy boots with iron caps
		s:bone("Leg" .. L, "Hips", { side * 0.27, -0.04, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { side * 0.02, -1.04, -0.03 } }, 0.5, 0.4, "leatherDeep")
		s:tube("Leg" .. L, { { side * 0.02, -0.98, -0.03 }, { side * 0.02, -1.86, 0.02 } }, 0.42, 0.34, "linenDeep")
		s:cyl("Leg" .. L, 0.46, 0.1, { side * 0.02, -1.3, 0 }, "leather", { rot = { 0, 0, 10 }, d = 2 })
		s:tri("Leg" .. L, { side * 0.02 - 0.18, -0.86, -0.24 }, { side * 0.02 + 0.18, -0.86, -0.24 }, { side * 0.02, -1.5, -0.2 }, 0.1, "iron", { mat = "metal" })
		s:bone("Foot" .. L, "Leg" .. L, { side * 0.02, -2.0, 0 })
		s:ball("Foot" .. L, { 0.42, 0.44, 0.48 }, { 0, 0, 0 }, "leather")
		s:wedge("Foot" .. L, { 0.42, 0.32, 0.66 }, { 0, -0.13, -0.32 }, "leather")
		s:ball("Foot" .. L, { 0.43, 0.32, 0.44 }, { 0, -0.14, -0.46 }, "iron", { mat = "metal", d = 2 })
		s:box("Foot" .. L, { 0.44, 0.08, 0.92 }, { 0, -0.27, -0.2 }, "ink", { d = 2 })
	end)

	-- the lunch nobody eats, in a dented iron box
	s:bone("Lunch", "HandL", { 0, -0.14, 0 })
	s:curve("Lunch", { { 0, -0.34, 0.28, 0.06 }, { 0, -0.04, 0, 0.07 }, { 0, -0.34, -0.28, 0.06 } }, 4, "brass", { mat = "metal", d = 2 })
	s:box("Lunch", { 0.4, 0.42, 0.76 }, { 0, -0.54, 0 }, "ironDeep", { mat = "metal" })
	s:cyl("Lunch", 0.4, 0.78, { 0, -0.34, 0 }, "iron", { mat = "metal", rot = { 90, 0, 0 } })
	s:box("Lunch", { 0.44, 0.08, 0.14 }, { 0, -0.42, 0 }, "brass", { mat = "metal", d = 2 })
	s:sway({ "Lunch" }, { stiff = 60, damp = 5, lift = 40, wind = 3 })

	-- head: hollow cheeks, ash in the hair, a leather cap with an iron brow and a small lamp
	s:cyl("Neck", 0.32, 0.4, { 0, 0.06, 0 }, "shade", { d = 2 })
	Human.head(s, 0.94, { skin = "skin", shade = "shade", eye = "eye", brow = "ash", jaw = 0.88, tilt = 8, open = 1.0, on = "full" })
	s:ball("Head", { 0.8, 0.66, 0.6 }, { 0, 0.5, 0.2 }, "ash", { d = 2 })
	s:mirror(function(side)
		-- soot rubbed across the cheek
		s:box("Head", { 0.2, 0.06, 0.05 }, { side * 0.25, 0.33, -0.355 }, "soot", { rot = { 0, side * -40, side * -16 }, d = 2, shadow = false, line = false, on = "full" })
		s:tri("Head", { side * 0.36, 0.78, -0.24 }, { side * 0.42, 0.74, 0.1 }, { side * 0.44, 0.16, -0.12 }, 0.08, "ash")
		s:ball("Head", { 0.26, 0.26, 0.72 }, { side * 0.24, 0.36, 0.5 }, "ash", { rot = { -28, side * -16, 0 }, d = 2 })
	end)
	s:ball("Head", { 0.34, 0.3, 0.9 }, { 0, 0.4, 0.6 }, "ash", { rot = { -20, 0, 0 } })
	s:bone("Cap", "Head", { 0, 0.8, 0.04 }, { -6, 0, 6 })
	s:ball("Cap", { 0.92, 0.62, 1.0 }, { 0, 0.06, 0.04 }, "leather")
	s:cyl("Cap", 0.96, 0.12, { 0, -0.02, 0.03 }, "iron", { mat = "metal" })
	s:tri("Cap", { -0.36, 0.0, -0.4 }, { 0.36, 0.0, -0.4 }, { 0, 0.02, -0.76 }, 0.08, "iron", { mat = "metal" })
	s:box("Cap", { 0.12, 0.12, 0.8 }, { 0, 0.34, 0.08 }, "ironDeep", { mat = "metal", rot = { -4, 0, 0 }, d = 2 })
	s:cyl("Cap", 0.28, 0.2, { 0, 0.2, -0.44 }, "brass", { mat = "metal", rot = { 80, 0, 0 } })
	s:cyl("Cap", 0.17, 0.24, { 0, 0.2, -0.45 }, "glow", { mat = "neon", rot = { 80, 0, 0 }, shadow = false })
	s:mask("Head", { 0.8, 0.94, 0.5 }, { 0, 0.46, -0.24 }, { glow = "glow", drop = 0 })

	-- the shovel, taller than he is, ground sharp and loaded
	s:bone("Shovel", "HandR", { 0, 0, -0.06 }, { -75.2, 13, -36.2 })
	s:cyl("Shovel", 0.15, 3.7, { 0, 0.3, 0 }, "leather", { mat = "wood" })
	s:cyl("Shovel", 0.18, 0.62, { 0, -1.6, 0 }, "iron", { mat = "metal", rot = { 0, 0, 90 }, d = 2 })
	s:cyl("Shovel", 0.26, 0.5, { 0, 2.0, 0 }, "ironEdge", { mat = "metal", d = 2 })
	s:tri("Shovel", { -0.62, 2.3, 0.08 }, { 0.62, 2.3, 0.08 }, { 0, 1.9, 0.04 }, 0.12, "iron", { mat = "metal" })
	s:box("Shovel", { 0.86, 1.1, 0.1 }, { 0, 2.8, 0.1 }, "iron", { mat = "metal" })
	s:mirror(function(side)
		s:box("Shovel", { 0.42, 1.1, 0.1 }, { side * 0.55, 2.8, -0.02 }, "ironDeep", { mat = "metal", rot = { 0, side * 38, 0 } })
	end)
	s:tri("Shovel", { -0.72, 3.33, 0.04 }, { 0.72, 3.33, 0.04 }, { 0, 4.05, 0.04 }, 0.1, "ironEdge", { mat = "metal" })
	s:tri("Shovel", { -0.5, 3.4, 0.0 }, { 0.5, 3.4, 0.0 }, { 0, 3.98, 0.02 }, 0.12, "glow", { mat = "neon" })
	for i, p in { { -0.24, 2.6, -0.12, 0.44 }, { 0.26, 2.74, -0.1, 0.4 }, { 0.0, 3.08, -0.1, 0.42 }, { -0.02, 2.42, -0.12, 0.34 } } do
		s:ball("Shovel", { p[4], p[4] * 0.8, p[4] * 0.8 }, { p[1], p[2], p[3] }, if i == 2 then "ink" else "hot", { mat = if i == 2 then "stone" else "neon", rot = { i * 40, i * 60, 0 }, d = if i == 1 then 1 else 2 })
	end
	s:trail("Shovel", { 0, 1.8, 0 }, { 0, 4.0, 0 }, "FF9A3C")
	s:socket("Hand", "Shovel", { 0, 3, 0 })
	s:socket("Smoke", "Pipe", { 0.66, 2.4, 0 })
	s:socket("Mouth", "Head", { 0, 0.2, -0.56 })
	s:socket("Top", "Head", { 0, 1.6, 0 })

	-- ───── clips ─────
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
		low = 1.67, fall = "spin", side = -1,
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
