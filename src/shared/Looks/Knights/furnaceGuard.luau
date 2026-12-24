--!strict
-- Furnace Guard: a big, sleepy stove-keeper with a furnace for a belly. The moustache curls when it gets hot.
-- Habit: dozes off standing, the door rattles, he pats it until it is quiet.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)

local SMOKE, HOT, LIGHT = Color3.fromHex("6A6078"), Color3.fromHex("FF7A1A"), Color3.fromHex("FFD27A")

return function(s: Kit.Builder)
	s:palette({
		skin = "E9AE86", iron = "4B445E", ironDeep = "2B2536", brick = "B0503E", mitt = "E2437F", cream = "FFE6C2", brass = "DBA445", ash = "CFC8D6",
		glow = "FF9A3C", hot = "FF5A2A", eye = "8A4A2A", cheek = "EE7A66",
	})
	s.info.height, s.info.radius = 7, 2

	s:bone("Hips", "Root", { 0, 1.7, 0 })
	s:bone("Chest", "Hips", { 0, 0.4, 0 })

	-- a pot-bellied stove
	s:ball("Chest", { 3.5, 3.3, 3.0 }, { 0, 1.0, 0 }, "iron", { mat = "metal" })
	s:cyl("Chest", 2.9, 0.34, { 0, -0.42, 0 }, "brass", { mat = "metal" })
	s:cyl("Chest", 2.5, 0.4, { 0, 2.42, 0 }, "brass", { mat = "metal" })
	s:cyl("Hips", 2.3, 0.5, { 0, -0.06, 0 }, "ironDeep", { mat = "metal" })
	for i = -1, 1 do
		s:box("Chest", { 0.12, 2.2, 0.2 }, { i * 0.8, 1.0, 1.46 - math.abs(i) * 0.16 }, "ironDeep", { rot = { 0, i * 30, 0 }, d = 2 })
	end
	-- the fire inside, and the arched door in front of it
	s:cyl("Chest", 2.1, 0.5, { 0, 0.95, -1.36 }, "ironDeep", { rot = { 90, 0, 0 } })
	s:cyl("Chest", 1.8, 0.56, { 0, 0.95, -1.38 }, "hot", { mat = "neon", rot = { 90, 0, 0 } })
	s:cyl("Chest", 1.0, 0.62, { 0, 0.8, -1.38 }, "glow", { mat = "neon", rot = { 90, 0, 0 }, d = 2, shadow = false })
	s:bone("Door", "Chest", { -1.06, 0.95, -1.7 })
	s:cyl("Door", 2.24, 0.2, { 1.06, 0, 0 }, "iron", { mat = "metal", rot = { 90, 0, 0 } })
	s:cyl("Door", 1.9, 0.26, { 1.06, 0, 0 }, "ironDeep", { mat = "metal", rot = { 90, 0, 0 }, d = 2 })
	for i = -1, 1 do
		s:box("Door", { 0.2, 0.95 - math.abs(i) * 0.24, 0.3 }, { 1.06 + i * 0.44, 0.1, 0 }, "glow", { mat = "neon", d = if i == 0 then 1 else 2, shadow = false })
	end
	s:cyl("Door", 0.3, 0.6, { 1.86, 0, -0.24 }, "brass", { mat = "metal", rot = { 90, 0, 0 } })
	s:ball("Door", { 0.42, 0.42, 0.42 }, { 1.86, 0, -0.56 }, "brass", { mat = "metal" })
	s:cyl("Door", 0.3, 0.5, { 0, 0.5, 0 }, "brass", { mat = "metal", d = 2 })
	s:cyl("Door", 0.3, 0.5, { 0, -0.5, 0 }, "brass", { mat = "metal", d = 2 })

	-- two crooked chimneys on the shoulders
	s:mirror(function(side, L)
		s:bone("Stack" .. L, "Chest", { side * 1.16, 2.1, 0.42 }, { 10, 0, side * -20 })
		s:cyl("Stack" .. L, 0.92, 1.5, { 0, 0.5, 0 }, "brick")
		s:cyl("Stack" .. L, 1.12, 0.26, { 0, 1.22, 0 }, "ironDeep", { mat = "metal" })
		s:cyl("Stack" .. L, 0.76, 0.3, { 0, 1.24, 0 }, "hot", { mat = "neon", d = 2, shadow = false })
		s:cyl("Stack" .. L, 0.98, 0.1, { 0, 0.5, 0 }, "cream", { d = 3 })
	end)
	s:sway({ "StackL", "StackR" }, { stiff = 130, damp = 7, lift = 8, wind = 1 })

	-- head: a kettle for a helmet, a moustache that has seen many winters
	s:bone("Head", "Chest", { 0, 2.55, -0.2 })
	s:cyl("Head", 1.24, 0.5, { 0, 0, 0 }, "mitt")
	s:ball("Head", { 1.8, 1.66, 1.64 }, { 0, 0.72, 0 }, "skin")
	s:bone("Kettle", "Head", { 0, 1.1, 0.06 }, { -5, 0, 0 })
	s:ball("Kettle", { 2.0, 1.4, 1.86 }, { 0, 0.14, 0.02 }, "brass", { mat = "metal" })
	s:cyl("Kettle", 1.98, 0.24, { 0, 0, 0 }, "ironDeep", { mat = "metal" })
	s:ball("Kettle", { 0.4, 0.4, 0.4 }, { 0, 1.0, 0 }, "ironDeep", { mat = "metal" })
	s:curve("Kettle", { { 0.7, 0.2, 0, 0.46 }, { 1.3, 0.44, 0, 0.34 }, { 1.6, 0.94, 0, 0.26 } }, 4, "brass", { mat = "metal" })
	s:curve("Kettle", { { -0.7, 0.5, 0, 0.17 }, { -1.26, 0.66, 0, 0.17 }, { -1.2, 0.0, 0, 0.17 }, { -0.8, -0.06, 0, 0.17 } }, 4, "ironDeep", { mat = "metal", d = 2 })
	s:mirror(function(side)
		s:ball("Head", { 0.34, 0.5, 0.38 }, { side * 0.88, 0.6, 0.06 }, "skin", { d = 2 })
		s:curve("Head", { { side * 0.06, 0.4, -0.86, 0.38 }, { side * 0.5, 0.32, -0.84, 0.4 }, { side * 0.98, 0.44, -0.6, 0.28 }, { side * 1.18, 0.86, -0.56, 0.17 } }, 5, "ash", { on = "full" })
		s:ball("Head", { 0.34, 0.18, 0.1 }, { side * 0.6, 0.62, -0.68 }, "cheek", { rot = { 0, side * -30, 0 }, d = 3, shadow = false, on = "full" })
	end)
	s:ball("Head", { 0.46, 0.4, 0.4 }, { 0, 0.62, -0.88 }, "cheek", { on = "full", d = 2 })
	s:eyes("Head", { 0.38, 0.86, -0.76 }, { 0.34, 0.34 }, "eye", { brow = "ash", tilt = -10, turn = 16, on = "full" })
	s:mask("Head", { 1.68, 1.4, 0.76 }, { 0, 0.66, -0.5 }, { glow = "glow", drop = -0.04 })
	s:ball("Head", { 0.36, 0.3, 0.12 }, { 0, 0.14, -0.78 }, "ironDeep", { face = "hurt|happy|angry", d = 2, shadow = false, on = "full" })

	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 1.74, 1.86, -0.1 }, { 8, 0, side * 18 })
		s:ball("Arm" .. L, { 1.2, 1.16, 1.2 }, { 0, 0, 0 }, "ironDeep", { mat = "metal" })
		s:cyl("Arm" .. L, 0.78, 1.0, { side * 0.06, -0.66, 0 }, "cream")
		s:cyl("Arm" .. L, 0.84, 0.2, { side * 0.06, -0.6, 0 }, "brick", { d = 2 })
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.06, -1.14, 0 }, { 48, 0, side * -20 })
		-- quilted oven mitts
		s:cone("Fore" .. L, 0.78, 1.5, { 0, -0.8, 0 }, "mitt")
		s:cyl("Fore" .. L, 1.5, 0.16, { 0, -0.2, 0 }, "cream", { d = 2 })
		s:cyl("Fore" .. L, 1.06, 0.7, { 0, -0.52, 0 }, "mitt")
		s:bone("Hand" .. L, "Fore" .. L, { 0, -1.18, 0 })
		s:ball("Hand" .. L, { 1.14, 1.24, 0.94 }, { 0, 0, 0 }, "mitt")
		s:ball("Hand" .. L, { 0.44, 0.8, 0.46 }, { side * -0.56, 0.12, -0.1 }, "mitt", { rot = { 10, 0, side * 34 } })
		-- lion feet, as every good stove has
		s:bone("Leg" .. L, "Hips", { side * 0.82, -0.2, 0 })
		s:cyl("Leg" .. L, 1.0, 0.9, { 0, -0.36, 0 }, "brick")
		s:cyl("Leg" .. L, 1.06, 0.1, { 0, -0.36, 0 }, "cream", { d = 3 })
		s:bone("Foot" .. L, "Leg" .. L, { 0, -1.08, 0 })
		s:ball("Foot" .. L, { 1.2, 0.86, 1.3 }, { 0, 0.02, -0.1 }, "brass", { mat = "metal" })
		for toe = -1, 1 do
			s:ball("Foot" .. L, { 0.44, 0.46, 0.6 }, { toe * 0.36, -0.18, -0.66 + math.abs(toe) * 0.08 }, "brass", { mat = "metal", d = 2 })
		end
	end)

	-- a poker as long as a door is high
	s:bone("Poker", "HandR", { 0, -0.1, -0.3 }, { 5.1, -106.6, 46.4 })
	s:cyl("Poker", 0.26, 5.0, { 0, 0.6, 0 }, "ironDeep", { mat = "metal" })
	s:cyl("Poker", 0.4, 0.9, { 0, -1.6, 0 }, "brick", { d = 2 })
	s:ball("Poker", { 0.5, 0.5, 0.5 }, { 0, -2.1, 0 }, "brass", { mat = "metal", d = 2 })
	s:curve("Poker", { { 0, 2.6, 0, 0.3 }, { 0, 3.3, 0, 0.3 }, { 0.4, 3.62, 0, 0.26 }, { 0.8, 3.2, 0, 0.18 } }, 4, "hot", { mat = "neon" })
	s:cone("Poker", 0.17, 0.8, { 0, 3.3, 0 }, "glow", { mat = "neon", d = 2 })

	s:trail("Poker", { 0, 1.8, 0 }, { 0, 3.9, 0 }, "glow")
	s:socket("Hand", "Chest", { 0, 0.95, -2.0 })
	s:socket("Mouth", "Head", { 0, 0.2, -0.9 })
	s:socket("Top", "Head", { 0, 2.6, 0 })
	s:socket("StackL", "StackL", { 0, 1.5, 0 })
	s:socket("StackR", "StackR", { 0, 1.5, 0 })
	s:socket("Spout", "Kettle", { 1.66, 1.1, 0 })

	-- the door rattles: small quick swings around one angle
	local function rattle(from: number, times: number, size: number): { any }
		local keys = {}
		for i = 0, times do
			table.insert(keys, { from + i * 0.06, 0, if i % 2 == 0 then size * (0.4 + 0.6 * i / times) else 0, 0 })
		end
		return keys
	end
	local function join(...: { any }): { any }
		local out = {}
		for _, list in { ... } do
			table.move(list, 1, #list, #out + 1, out)
		end
		return out
	end

	s:clip("idle", {
		length = 6.4, loop = true,
		waves = { { "Hips", "y", 0.05, 3.2 }, { "Chest", "rx", 2.4, 3.2, 0.2 }, { "Kettle", "rz", 2, 3.2, 0.4 }, { "ArmL", "rz", 2, 3.2 } },
		keys = {
			-- falls asleep on his feet, the fire knocks, he pats it quiet
			Head = { { 0, 0, 0, 0 }, { 0.6, -8, 0, 4 }, { 1.2, -20, 0, 8 }, { 1.4, -14, 0, 8 }, { 2.3, -34, 0, 10 }, { 2.7, -34, 0, 10 }, { 2.82, 16, 0, -4, e = "out" }, { 3.1, 4, 24, 0 }, { 3.4, 4, -24, 0 }, { 3.8, -22, 0, 0, e = "back" }, { 5.2, -20, 0, 6 }, { 5.9, 0, 0, 0 } },
			Chest = { { 0, 0, 0, 0 }, { 2.3, -8, 0, 3 }, { 2.7, -8, 0, 3 }, { 2.82, 10, 0, 0, e = "out" }, { 3.2, 0, 0, 0 }, { 5.9, 0, 0, 0 } },
			Hips = { { 0, 0, 0, 0 }, { 2.3, -3, 0, 2 }, { 2.72, -3, 0, 2 }, { 2.84, 0, 0, 0, y = 0.24, e = "out" }, { 2.98, 0, 0, 0, y = -0.08, e = "in" }, { 3.2, 0, 0, 0 } },
			Door = join({ { 0, 0, 0, 0 }, { 2.35, 0, 0, 0 } }, rattle(2.4, 9, 14), { { 3.1, 0, 0, 0 } }, rattle(3.3, 6, 8), { { 3.8, 0, 0, 0 } }),
			ArmL = { { 0, 0, 0, 0 }, { 3.5, 0, 0, 0 }, { 3.85, 34, 0, 8, e = "back" }, { 5.0, 34, 0, 8 }, { 5.5, 0, 0, 0 } },
			ForeL = { { 0, 0, 0, 0 }, { 3.5, 0, 0, 0 }, { 3.85, 24, 0, 26 }, { 4.0, 38, 0, 20 }, { 4.15, 24, 0, 26 }, { 4.3, 38, 0, 20 }, { 4.45, 24, 0, 26 }, { 4.6, 38, 0, 20 }, { 5.0, 38, 0, 20 }, { 5.5, 0, 0, 0 } },
		},
		faces = { { 0, "open" }, { 0.7, "blink" }, { 2.76, "hurt" }, { 3.4, "open" }, { 3.9, "happy" }, { 5.4, "open" } },
		cues = { { 2.4, "clank" }, { 2.64, "clank" }, { 4.0, "tap" }, { 4.3, "tap" }, { 4.6, "tap" } },
	})
	-- a walking stove: the poker is his stick
	Moves.walk(s, {
		time = 0.78, stride = 30, bob = 0.18, arms = 20, lean = 4, sway = 7, hold = { "ArmR", "ForeR" }, cue = "stomp",
		keys = { ArmR = { { 0, 24, 0, 4 }, { 0.39, 2, 0, 4 } }, ForeR = { { 0, 18, 0, 0 }, { 0.2, 34, 0, 0 }, { 0.39, 0, 0, 0 } }, Poker = { { 0, 16, 0, 0 }, { 0.39, -8, 0, 0 } } },
		waves = { { "Door", "ry", 4, 0.39 }, { "Kettle", "rz", 4, 0.78, 0.3 }, { "StackL", "rx", 4, 0.39 }, { "StackR", "rx", 4, 0.39, 0.2 } },
	})
	-- holds the door shut with both mitts until he cannot, then lets the fire out
	local push = {
		Hips = { -12, 0, 0, 0, -0.6, 0.2 }, Chest = { -16, 0, 0 }, Head = { -10, 0, 0 }, ArmR = { 30, 0, -6 }, ForeR = { 30, 0, -24 }, ArmL = { 30, 0, 6 }, ForeL = { 30, 0, 24 }, Poker = { -8.5, -2.2, 28.3 },
		LegL = { 26, 0, -14 }, LegR = { 26, 0, 14 }, FootL = { -14, 0, 0 }, FootR = { -14, 0, 0 }, StackL = { 10, 0, 6 }, StackR = { 10, 0, -6 },
	}
	local wide = {
		Hips = { 8, 0, 0, 0, 0.1, 0.5 }, Chest = { 22, 0, 0 }, Head = { 10, 0, 0 }, ArmR = { 30, 0, 80 }, ForeR = { -10, 0, 20 }, ArmL = { 30, 0, -80 }, ForeL = { -10, 0, -20 }, Poker = { -11.6, -26.9, 134 }, Door = { 0, 158, 0 },
		LegL = { 14, 0, -18 }, LegR = { -26, 0, 18 }, FootR = { 20, 0, 0 }, StackL = { -26, 0, -20 }, StackR = { -26, 0, 20 }, Kettle = { 14, 0, 0, 0, 0.3 },
	}
	local function strain(side: number, deep: number): any
		return Moves.with(push, { Hips = { -12, 0, side * 2.4, side * 0.09, -0.6 - deep, 0.2 + deep }, Head = { -10 + side * 4, 0, side * 5 }, Door = { 0, if side > 0 then 9 else 2, 0 } })
	end
	local blast = {}
	for i = 0, 6 do
		-- the fire pushes him backwards, step by step
		local v = if i % 2 == 0 then 1 else -1
		table.insert(blast, { 1.3 + i * 0.07, Moves.with(wide, { Hips = { 10 + v * 2, 0, v * 1.5, 0, 0.05, 0.6 + i * 0.12 }, Door = { 0, 166 + v * 8, 0 }, Head = { 12 + v * 4, 0, v * 4 }, Chest = { 20 + v * 3, 0, 0 } }), "out" })
	end
	local rows = {
		{ 0, {} }, { 0.26, push, "back" }, { 0.36, strain(1, 0) }, { 0.45, strain(-1, 0) }, { 0.54, strain(1, 0.05) }, { 0.62, strain(-1, 0.08) }, { 0.7, strain(1, 0.1) }, { 0.77, strain(-1, 0.14) }, { 0.84, strain(1, 0.18) },
		{ 0.9, strain(-1, 0.22) }, { 0.96, strain(1, 0.26) }, { 1.02, strain(-1, 0.3) }, { 1.07, strain(1, 0.32) }, { 1.2, wide, "in" },
	}
	table.move(blast, 1, #blast, #rows + 1, rows)
	for _, row in {
		{ 1.92, { Hips = { 0, 34, 0, 0, -0.2, 1.1 }, Chest = { -8, 26, 0 }, Head = { 0, -40, 0 }, ArmL = { 60, 0, -60 }, ArmR = { -20, 0, 40 }, Poker = { -31.8, 16.4, -53.6 }, Door = { 0, 130, 0 }, LegL = { 20, 0, -10 }, LegR = { -20, 0, 10 } } },
		{ 2.06, { Hips = { 0, -30, 0, 0, -0.2, 0.7 }, Chest = { -8, -22, 0 }, Head = { 0, 40, 0 }, ArmL = { 50, 0, 26 }, ForeL = { 10, 0, 30 }, ArmR = { -30, 0, 40 }, Poker = { -55.7, 12, -22.4 }, Door = { 0, -3, 0 }, LegL = { 16, 0, -6 }, LegR = { -16, 0, 6 } }, "in" },
		{ 2.16, { Hips = { 0, -22, 0, 0, -0.1, 0.6 }, Chest = { -4, -16, 0 }, Head = { 0, 30, 0 }, ArmL = { 44, 0, 20 }, ForeL = { 14, 0, 26 }, ArmR = { -10, 0, 30 }, Poker = { -30, 6, -10 }, Door = { 0, 4, 0 } } },
		{ 2.6, {} },
	} do
		table.insert(rows, row)
	end
	s:clip("attack", {
		length = 2.6, hit = 1.2, keys = Moves.poses(rows),
		faces = { { 0, "open" }, { 0.2, "angry" }, { 0.8, "hurt" }, { 1.18, "angry" }, { 2.1, "happy" }, { 2.5, "open" } },
		cues = { { 0.26, "clank" }, { 0.54, "clank" }, { 0.84, "clank" }, { 1.02, "clank" }, { 1.2, "crash" }, { 2.06, "clang" } },
	})
	Moves.hits(s, {
		low = 0.8, heavy = true, fall = "back",
		hurt = { Door = { { 0, 0, 0, 0 }, { 0.08, 0, 50, 0, e = "out" }, { 0.24, 0, -2, 0, e = "in" }, { 0.36, 0, 0, 0 } }, Kettle = { { 0, 0, 0, 0 }, { 0.1, 10, 0, 0, y = 0.35, e = "out" }, { 0.26, 0, 0, 0, e = "in" } } },
		launch = { Door = { { 0, 0, 0, 0 }, { 0.16, 0, 110, 0, e = "out" }, { 0.55, 0, 140, 0 }, { 0.62, 0, 90, 0 }, { 0.84, 0, 0, 0, e = "in" } }, Kettle = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0, y = 0.9, e = "out" }, { 0.6, 0, 0, 0, e = "in" } } },
		-- sits down, the door falls open, the fire is out
		down = {
			Root = { { 0, 0, 0, 0 } },
			Hips = { { 0, 0, 0, 0 }, { 0.16, 10, 0, 0, z = 0.2, e = "out" }, { 0.38, 2, 0, 6 }, { 0.68, 12, 0, 0, y = -0.95, z = 0.6, e = "fall" }, { 0.77, 10, 0, 0, y = -0.7, z = 0.6, e = "out" }, { 0.87, 12, 0, 0, y = -0.95, z = 0.6, e = "in" } },
			LegL = { { 0, 0, 0, 0 }, { 0.38, 20, 0, -8 }, { 0.68, 82, 0, -22 } }, LegR = { { 0, 0, 0, 0 }, { 0.38, -8, 0, 8 }, { 0.68, 82, 0, 22 } },
			Chest = { { 0, 0, 0, 0 }, { 0.16, 14, 0, 0 }, { 0.7, -4, 0, 0 }, { 0.87, 8, 0, 0 }, { 1.15, -8, 0, 5 } },
			Head = { { 0, 0, 0, 0 }, { 0.16, 24, 0, 0, e = "out" }, { 0.7, 10, 0, 0 }, { 1.0, -20, 0, 10 }, { 1.1, -28, 0, 12 }, { 1.2, -26, 0, 12 } },
			ArmL = { { 0, 0, 0, 0 }, { 0.3, 50, 0, -60, e = "out" }, { 0.72, 6, 0, -10, e = "in" } }, ArmR = { { 0, 0, 0, 0 }, { 0.3, 50, 0, 60, e = "out" }, { 0.72, 0, 0, 14, e = "in" } }, ForeL = { { 0, 0, 0, 0 }, { 0.72, -30, 0, 0 } }, ForeR = { { 0, 0, 0, 0 }, { 0.72, -30, 0, 0 } },
			Poker = { { 0, 0, 0, 0 }, { 0.72, 0, 0, 0 }, { 1.0, 60, 0, 0, e = "in" } },
			Door = { { 0, 0, 0, 0 }, { 0.6, 0, 0, 0 }, { 0.8, 0, 120, 0, e = "out" }, { 1.0, 0, 96, 0 }, { 1.2, 0, 104, 0 } },
			Kettle = { { 0, 0, 0, 0 }, { 0.66, 0, 0, 0 }, { 0.8, 0, 0, 0, y = 0.7, e = "out" }, { 0.96, -14, 0, 0, z = -0.16, e = "in" } },
		},
	})
	-- comes down like a kitchen from the third floor
	s:clip("spawn", {
		length = 1.4, fade = 0,
		keys = {
			Root = { { 0, 0, 0, 0, y = 22 }, { 0.4, 0, 0, 0, e = "fall" } },
			Hips = { { 0, 14, 0, 0 }, { 0.4, 0, 0, 0 }, { 0.48, -8, 0, 0, y = -0.75, e = "out" }, { 0.7, 0, 0, 0, y = 0.1 }, { 0.9, 0, 0, 0 } },
			Chest = { { 0, 10, 0, 0 }, { 0.48, -14, 0, 0, e = "out" }, { 0.75, 12, 0, 0 }, { 1.0, -4, 0, 0 }, { 1.2, 0, 0, 0 } },
			LegL = { { 0, 30, 0, -10 }, { 0.4, 0, 0, -8 }, { 0.48, 40, 0, -20, e = "out" }, { 0.8, 0, 0, 0 } }, LegR = { { 0, 20, 0, 10 }, { 0.4, 0, 0, 8 }, { 0.48, 40, 0, 20, e = "out" }, { 0.8, 0, 0, 0 } },
			ArmL = { { 0, 40, 0, -90 }, { 0.42, 60, 0, -70 }, { 0.5, 20, 0, -30, e = "out" }, { 0.95, 50, 0, -50 }, { 1.06, 40, 0, 24, e = "in" }, { 1.35, 0, 0, 0 } }, ForeL = { { 0, 0, 0, 0 }, { 1.06, 20, 0, 26 }, { 1.35, 0, 0, 0 } },
			ArmR = { { 0, 40, 0, 90 }, { 0.42, 60, 0, 70 }, { 0.5, 20, 0, 30, e = "out" }, { 0.8, 0, 0, 0 } },
			Door = { { 0, 0, 0, 0 }, { 0.4, 0, 0, 0 }, { 0.5, 0, 150, 0, e = "out" }, { 0.95, 0, 130, 0 }, { 1.06, 0, 0, 0, e = "in" }, { 1.12, 0, 10, 0 }, { 1.18, 0, 0, 0 } },
			Kettle = { { 0, 0, 0, 0 }, { 0.4, 0, 0, 0 }, { 0.6, 0, 40, 0, y = 1.4, e = "out" }, { 0.8, 0, 0, 0, e = "in" } },
			Head = { { 0, -10, 0, 0 }, { 0.48, -20, 0, 0, e = "out" }, { 0.8, 10, 0, 0 }, { 1.06, -14, 0, 0 }, { 1.3, 0, 0, 0 } },
		},
		faces = { { 0, "blink" }, { 0.44, "hurt" }, { 1.06, "happy" }, { 1.35, "open" } }, cues = { { 0.42, "crash" }, { 0.8, "clank" }, { 1.06, "clang" } },
	})
	-- laughs with the oven door
	s:clip("cheer", {
		length = 0.8, loop = true,
		keys = {
			Door = { { 0, 0, 0, 0 }, { 0.14, 0, 80, 0, e = "out" }, { 0.36, 0, 0, 0, e = "in" }, { 0.52, 0, 80, 0, e = "out" }, { 0.76, 0, 0, 0, e = "in" }, { 0.8, 0, 0, 0 } },
			Chest = { { 0, -6, 0, 0 }, { 0.14, 14, 0, 0, e = "out" }, { 0.36, -6, 0, 0 }, { 0.52, 14, 0, 0, e = "out" }, { 0.8, -6, 0, 0 } },
			Hips = { { 0, 0, 0, -7 }, { 0.2, 0, 0, 0, y = 0.2, e = "out" }, { 0.4, 0, 0, 7, e = "in" }, { 0.6, 0, 0, 0, y = 0.2, e = "out" }, { 0.8, 0, 0, -7, e = "in" } },
			ArmL = { { 0, 30, 0, -64 } }, ForeL = { { 0, 50, 0, -30 }, { 0.4, 70, 0, -30 }, { 0.8, 50, 0, -30 } }, ArmR = { { 0, 30, 0, 64 } }, ForeR = { { 0, 60, 0, 30 }, { 0.4, 40, 0, 30 }, { 0.8, 60, 0, 30 } },
			LegL = { { 0, 0, 0, 0 }, { 0.2, 26, 0, -8 }, { 0.4, 0, 0, 0 } }, LegR = { { 0, 0, 0, 0 }, { 0.4, 0, 0, 0 }, { 0.6, 26, 0, 8 }, { 0.8, 0, 0, 0 } },
			Head = { { 0, 0, 0, 6 }, { 0.2, 16, 0, 0 }, { 0.4, 0, 0, -6 }, { 0.6, 16, 0, 0 }, { 0.8, 0, 0, 6 } }, Kettle = { { 0, 0, 0, 0 }, { 0.2, 0, 0, 6, y = 0.2 }, { 0.4, 0, 0, 0 }, { 0.6, 0, 0, -6, y = 0.2 }, { 0.8, 0, 0, 0 } },
		},
		faces = { { 0, "happy" } }, cues = { { 0.02, "stomp" }, { 0.36, "clank" }, { 0.42, "stomp" }, { 0.76, "clank" } },
	})
	Moves.settle(s)

	-- ───── aura: both chimneys puff in turn, the kettle whistles, the door glows ─────
	s:aura(function(d, t, c)
		local n = if c.low then 2 else 4
		for _, name in { "StackL", "StackR" } do
			local top = c.socket(name).Position
			local late = if name == "StackL" then 0 else 0.5
			for i = 1, n do
				local age = (t * 0.55 + i / n + late / n) % 1
				d:ball(top + Vector3.new(math.sin(i * 2 + t * 0.6) * 0.5 * age, age * 3.6, age * 0.8), 0.6 + 1.3 * age, SMOKE:Lerp(HOT, math.max(0, 0.6 - age * 2.4)), 0.8 * (1 - age) * c.power, "smooth")
			end
			for i = 1, n do
				local age = (t * 0.9 + i * 0.29 + late) % 1
				d:ball(top + Vector3.new(math.sin(i * 5 + t) * age, age * 2.6, math.cos(i * 7 + t) * age), 0.18 * (1 - age), LIGHT, c.power)
			end
		end
		local spout = c.socket("Spout").Position
		for i = 1, 2 do
			local age = (t * 1.3 + i * 0.5) % 1
			d:ball(spout + Vector3.new(age * 1.1, age * 0.9, 0), 0.2 + age * 0.6, Color3.new(1, 1, 1), 0.4 * (1 - age) * c.power, "smooth")
		end
		d:light(c.socket("Hand").Position, HOT, 11, (0.3 + 0.1 * math.sin(t * 7) * math.sin(t * 3)) * c.power)
	end)
end
