--!strict
-- Deckhand: has waited on the pier for so long that his beard reached his knees and a gull moved in on his hat.
-- Habit: leans out as far as he can to look for the ship, and sighs. The gull always looks the other way.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)

-- The rope: out 0 = a coil in the hand, 1 = straight. turn = angle to the forearm, lag = how far the end trails behind.
local function rope(out: number, turn: number, lag: number): any
	local pose: any = { Rope1 = { 134 * out + turn, 0, lag }, Hook = { -126 * out, 0, lag } }
	for i = 2, 5 do
		pose["Rope" .. i] = { -72 * out, 0, lag }
	end
	return pose
end

local WATER, FOAM = Color3.fromHex("1FA2FF"), Color3.fromHex("A6E6FF")

return function(s: Kit.Builder)
	s:palette({
		skin = "DDA07A", navy = "24416E", cream = "F8EDD6", coral = "F2643C", foam = "E2F5F0", shade = "9CCBCB", rope = "C79A5E",
		iron = "4A5672", brass = "E3AE48", dark = "1B2440", eye = "1F7F9C", cheek = "EE8468", glow = "7FE3FF",
	})
	s.info.height = 5.6

	s:bone("Hips", "Root", { 0, 1.56, 0 })
	s:bone("Chest", "Hips", { 0, 0.5, 0 })
	s:bone("Neck", "Chest", { 0, 0.92, 0 })
	s:bone("Head", "Neck", { 0, 0.08, -0.04 })

	-- sailor shirt with the big square collar
	s:ball("Chest", { 1.24, 1.5, 0.98 }, { 0, 0.22, 0 }, "cream")
	s:ball("Hips", { 1.2, 0.9, 1.0 }, { 0, 0.02, 0 }, "navy")
	s:box("Chest", { 1.36, 0.94, 0.1 }, { 0, 0.46, 0.5 }, "navy", { rot = { 8, 0, 0 } })
	s:box("Chest", { 1.1, 0.08, 0.12 }, { 0, 0.12, 0.47 }, "cream", { rot = { 8, 0, 0 }, d = 3 })
	s:cyl("Neck", 0.9, 0.26, { 0, 0, 0 }, "navy")

	-- the ring he sleeps in, in case the tide comes back
	s:bone("Ring", "Hips", { 0, 0.4, 0 }, { 7, 0, -6 })
	for i = 0, 9 do
		local turn = i * 36
		s:cyl("Ring", 0.56, 0.7, { 1.0 * math.sin(math.rad(turn)), 0, 0.96 * math.cos(math.rad(turn)) }, if i % 2 == 0 then "coral" else "cream", { rot = { 0, turn, 90 } })
	end
	s:sway({ "Ring" }, { stiff = 120, damp = 7, lift = 6, wind = 0 })

	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 0.66, 0.62, 0 }, { 6, 0, side * 18 })
		s:ball("Arm" .. L, { 0.58, 0.56, 0.58 }, { 0, 0.02, 0 }, "cream")
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.04, -0.64, 0 } }, 0.42, 0.44, "cream")
		s:cyl("Arm" .. L, 0.54, 0.16, { side * 0.03, -0.58, 0 }, "navy", { d = 2 })
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -0.64, 0 }, { if side > 0 then 74 else 24, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.52, 0 } }, 0.32, 0.36, "skin")
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.66, 0 })
		s:ball("Hand" .. L, { 0.46, 0.5, 0.48 }, { 0, 0, 0 }, "skin")
		s:ball("Hand" .. L, { 0.17, 0.32, 0.17 }, { side * -0.22, 0.02, -0.1 }, "skin", { rot = { 20, 0, side * 30 }, d = 2 })
		-- trousers wide enough for two
		s:bone("Leg" .. L, "Hips", { side * 0.36, -0.08, 0 })
		s:cone("Leg" .. L, 0.62, 2.0, { side * 0.03, -1.18, 0 }, "navy")
		s:cyl("Leg" .. L, 1.24, 0.12, { side * 0.03, -1.14, 0 }, "cream", { d = 2 })
		s:bone("Foot" .. L, "Leg" .. L, { side * 0.03, -1.2, 0 })
		s:ball("Foot" .. L, { 0.62, 0.4, 1.04 }, { 0, -0.1, -0.24 }, "skin")
		for i = -1, 1 do
			s:ball("Foot" .. L, { 0.2, 0.2, 0.24 }, { i * 0.18, -0.12, -0.74 + math.abs(i) * 0.05 }, "skin", { d = 3 })
		end
	end)
	-- one stroke for every week on the pier
	for i = 0, 3 do
		s:box("ForeL", { 0.05, 0.2, 0.05 }, { -0.12 + i * 0.08, -0.3, -0.18 }, "navy", { d = 3 })
	end

	s:ball("Head", { 1.62, 1.5, 1.48 }, { 0, 0.74, 0 }, "skin")
	s:ball("Head", { 1.36, 0.8, 0.5 }, { 0, 0.4, 0.56 }, "foam", { d = 2 })
	s:mirror(function(side)
		s:ball("Head", { 0.36, 0.5, 0.2 }, { side * 0.84, 0.74, 0.02 }, "skin")
		s:ball("Head", { 0.6, 1.02, 0.86 }, { side * 0.6, 0.38, -0.12 }, "foam")
		s:cone("Head", 0.3, 0.76, { side * 0.56, 0.86, 0.44 }, "foam", { rot = { 24, 0, side * -128 }, d = 2 })
		s:ball("Head", { 0.6, 0.22, 0.24 }, { side * 0.36, 1.16, -0.7 }, "foam", { rot = { 0, side * -20, side * -10 }, face = "open|blink|happy|hurt", shadow = false })
		s:ball("Head", { 0.6, 0.24, 0.24 }, { side * 0.36, 1.06, -0.74 }, "foam", { rot = { 0, side * -20, side * 20 }, face = "angry", shadow = false })
		s:ball("Head", { 0.26, 0.16, 0.1 }, { side * 0.56, 0.6, -0.62 }, "cheek", { d = 3, shadow = false, on = "full" })
	end)
	s:eyes("Head", { 0.34, 0.8, -0.72 }, { 0.3, 0.4 }, "eye", { tilt = -3, turn = 16, on = "full" })
	s:mask("Head", { 1.5, 1.2, 0.7 }, { 0, 0.66, -0.46 }, { glow = "glow", drop = -0.06 })
	s:ball("Head", { 0.38, 0.36, 0.38 }, { 0, 0.62, -0.84 }, "coral", { d = 2, shadow = false })

	-- the beard, with a wave in it
	s:bone("Beard", "Head", { 0, 0.42, -0.44 })
	s:ball("Beard", { 1.44, 0.8, 0.8 }, { 0, -0.12, -0.08 }, "foam")
	s:bone("Beard2", "Beard", { 0, -0.36, -0.16 }, { 10, 0, 0 })
	s:ball("Beard2", { 1.3, 1.06, 0.7 }, { 0, -0.3, 0 }, "foam")
	s:bone("Beard3", "Beard2", { 0, -0.7, 0 }, { -8, 0, 0 })
	s:ball("Beard3", { 1.04, 1.0, 0.58 }, { 0, -0.28, 0 }, "foam")
	s:cyl("Beard3", 0.98, 0.17, { 0, 0.04, 0 }, "coral", { d = 2 })
	s:bone("Beard4", "Beard3", { 0, -0.62, 0 })
	s:curve("Beard4", { { 0, 0.1, 0, 0.74 }, { -0.02, -0.3, 0, 0.6 }, { 0.12, -0.62, -0.02, 0.42 }, { 0.44, -0.72, -0.04, 0.26 }, { 0.62, -0.5, -0.05, 0.12 } }, 5, "foam")
	s:sway({ "Beard2", "Beard3", "Beard4" }, { stiff = 46, damp = 5, lift = 26, wind = 6 })
	s:ball("Beard", { 0.34, 0.1, 0.1 }, { 0, 0.12, -0.46 }, "dark", { face = "open|blink|angry", d = 3, shadow = false, on = "full" })
	s:ball("Beard", { 0.34, 0.4, 0.12 }, { 0, 0.04, -0.45 }, "dark", { face = "hurt", d = 2, shadow = false, on = "full" })
	s:ball("Beard", { 0.64, 0.36, 0.12 }, { 0, 0.06, -0.44 }, "dark", { face = "happy", d = 2, shadow = false, on = "full" })

	-- hat, ticket, nest, gull
	s:bone("Hat", "Head", { 0, 1.32, 0.06 }, { -6, 0, 8 })
	s:cyl("Hat", 1.66, 0.36, { 0, 0, 0 }, "cream")
	s:cyl("Hat", 1.72, 0.16, { 0, -0.12, 0 }, "navy")
	s:ball("Hat", { 1.74, 0.52, 1.74 }, { 0, 0.22, 0 }, "cream")
	s:box("Hat", { 0.4, 0.56, 0.06 }, { -0.5, 0.12, -0.74 }, "coral", { rot = { 10, 34, 14 }, d = 2 })
	for i = 0, 5 do
		local turn = i * 60
		s:cyl("Hat", 0.2, 0.78, { 0.5 * math.sin(math.rad(turn)), 0.48 + 0.05 * (i % 2), 0.5 * math.cos(math.rad(turn)) }, "rope", { rot = { 0, turn + 8, 90 + (if i % 2 == 0 then 16 else -14) }, d = if i % 2 == 0 then 1 else 2 })
	end
	s:bone("Gull", "Hat", { 0, 0.54, 0 }, { 0, -26, -8 })
	s:ball("Gull", { 0.6, 0.56, 0.86 }, { 0, 0.24, 0.04 }, "foam", { rot = { 14, 0, 0 } })
	s:cone("Gull", 0.2, 0.5, { 0, 0.2, 0.36 }, "iron", { rot = { 80, 0, 0 }, d = 2 })
	s:mirror(function(side, L)
		s:bone("Wing" .. L, "Gull", { side * 0.24, 0.38, -0.06 }, { 8, side * 6, side * 6 })
		s:ball("Wing" .. L, { 0.14, 0.42, 0.8 }, { side * 0.06, -0.08, 0.2 }, "shade")
	end)
	s:bone("Beak", "Gull", { 0, 0.44, -0.28 })
	s:ball("Beak", { 0.42, 0.42, 0.44 }, { 0, 0.16, -0.04 }, "foam")
	s:cone("Beak", 0.12, 0.4, { 0, 0.12, -0.22 }, "brass", { rot = { -96, 0, 0 } })
	s:mirror(function(side)
		s:ball("Beak", { 0.07, 0.12, 0.12 }, { side * 0.18, 0.2, -0.12 }, "dark", { d = 2, shadow = false })
	end)

	-- a coil of rope in the hand, a cargo hook at the end of it
	for i = 1, 5 do
		local name = "Rope" .. i
		s:bone(name, if i == 1 then "HandR" else "Rope" .. (i - 1), if i == 1 then { 0, 0, 0 } else { 0, -0.9, 0 }, { if i == 1 then -134 else 72, 0, 0 })
		s:cyl(name, 0.19, 0.98, { 0, -0.45, 0 }, "rope")
	end
	s:bone("Hook", "Rope5", { 0, -0.9, 0 }, { 126, 0, 0 })
	s:cyl("Hook", 0.4, 0.16, { 0, -0.08, 0 }, "brass", { mat = "metal", rot = { 90, 0, 0 } })
	s:cyl("Hook", 0.44, 0.26, { 0, -0.36, 0 }, "brass", { mat = "metal", d = 2 })
	s:curve("Hook", { { 0, -0.3, 0, 0.26 }, { 0, -0.9, 0.12, 0.28 }, { 0, -1.42, -0.1, 0.32 }, { 0, -1.5, -0.62, 0.3 }, { 0, -1.12, -0.92, 0.2 } }, 6, "iron", { mat = "metal" })
	s:cone("Hook", 0.13, 0.5, { 0, -1.16, -0.9 }, "glow", { mat = "neon", rot = { 8, 0, 0 } })
	s:trail("Hook", { 0, -0.5, 0 }, { 0, -1.6, -0.5 }, "glow")
	s:socket("Hand", "Hook", { 0, -1.2, -0.4 })
	s:socket("Mouth", "Head", { 0, 0.4, -1.0 })
	s:socket("Top", "Head", { 0, 2.6, 0 })
	s:socket("Drip", "Beard4", { 0.3, -0.7, 0 })

	local J = Moves.join
	-- a flap is one stroke of both wings
	local function wings(up: number): any
		return { WingL = { 0, 0, -up }, WingR = { 0, 0, up } }
	end

	-- there! No. There? No.
	local look = { ArmL = { 124, 0, 30 }, ForeL = { 66, 0, 34 }, HandL = { 0, 0, 30 }, LegR = { -34, 0, 18 }, FootR = { -20, 0, 0 }, LegL = { 0, 0, 10 } }
	s:clip("idle", {
		length = 6.4, loop = true,
		waves = { { "Hips", "y", 0.05, 1.6 }, { "Hips", "rz", 1.6, 3.2 }, { "Chest", "rx", 2, 1.6, 0.2 }, { "Hook", "rz", 4, 1.6, 0.3 }, { "Ring", "rz", 2, 1.6, 0.4 } },
		keys = Moves.poses({
			{ 0, {} }, { 0.9, {} },
			{ 1.3, J(look, { Hips = { -8, 10, 12, -0.1 }, Chest = { -8, 0, 8 }, Head = { 6, 34, -8 }, Beak = { 0, -50, 0 } }), "back" }, { 2.0, J(look, { Hips = { -12, 10, 16, -0.14 }, Chest = { -10, 0, 10 }, Head = { 8, 40, -10 }, Beak = { 0, -56, 0 } }) },
			{ 2.4, J(look, { Hips = { -10, -10, 12, -0.12 }, Chest = { -8, 0, 8 }, Head = { 6, -34, -6 }, Beak = { 0, 50, 0 } }) }, { 3.1, J(look, { Hips = { -14, -10, 17, -0.16 }, Chest = { -10, 0, 10 }, Head = { 8, -40, -8 }, Beak = { 0, 56, 0 } }) },
			{ 3.4, { Hips = { 4, 0, 0 }, Chest = { 12, 0, 0 }, Head = { 12, 0, 0 }, Beard = { -10, 0, 0 } }, "out" },
			-- one long sigh
			{ 3.9, { Hips = { -4, 0, 0, 0, -0.14 }, Chest = { -18, 0, 0 }, Head = { -18, 0, 0 }, Beard = { 24, 0, 0 }, ArmL = { 14, 0, 4 } } }, { 4.7, { Hips = { -4, 0, 0, 0, -0.16 }, Chest = { -20, 0, 0 }, Head = { -20, 0, 0 }, Beard = { 4, 0, 0 }, ArmL = { 16, 0, 4 } } },
			{ 4.82, { Hips = { -4, 0, 0, 0, -0.16 }, Chest = { -20, 0, 0 }, Head = { -26, 0, 0 }, Beak = { -70, 0, 0, 0, 0, -0.1 }, Gull = { -16, 0, 0 } }, "in" }, { 4.94, { Chest = { -16, 0, 0 }, Head = { -14, 0, 0 } }, "out" },
			{ 5.06, { Chest = { -14, 0, 0 }, Head = { -22, 0, 0 }, Beak = { -70, 0, 0, 0, 0, -0.1 }, Gull = { -16, 0, 0 } }, "in" }, { 5.3, { Head = { 16, 0, 0 } }, "back" }, { 5.7, { Head = { 16, 0, 0 } } }, { 6.1, {} },
		}),
		faces = { { 0, "open" }, { 3.4, "blink" }, { 4.0, "hurt" }, { 4.6, "blink" }, { 5.2, "open" } }, cues = { { 3.9, "breath" }, { 4.82, "tick" }, { 5.06, "tick" } },
	})
	-- walks as if the street were rolling
	Moves.walk(s, {
		time = 0.5, stride = 40, bob = 0.12, arms = 34, lean = 8, sway = 13, hold = { "ArmR", "ForeR" },
		waves = { { "Hips", "x", 0.12, 0.5, 0.05 }, { "ArmR", "rx", 10, 0.5, 0.25 }, { "ArmR", "rz", 10, 100, 0.25 }, { "Hook", "rx", 12, 0.5, 0.4 }, { "Ring", "rz", 6, 0.5, 0.3 }, { "Gull", "rz", 13, 0.5 }, { "Beard", "rx", 6, 0.25 }, { "WingL", "rz", -10, 0.25 }, { "WingR", "rz", 10, 0.25 } },
	})

	-- whirls the hook round over his head while the gull skips over the rope, then lets it take him along
	local up = { ArmR = { 150, 0, -6 }, ForeR = { -64, 0, 0 }, ArmL = { 20, 0, -50 }, LegL = { 24, 0, -14 }, LegR = { -10, 0, 14 } }
	local function whirl(turn: number, hop: number): any
		return J(up, rope(1, -100, 5), wings(hop * 70), { HandR = { 0, turn, 0 }, Hips = { 4, 0, math.sin(math.rad(turn)) * 5, 0, -0.2, 0.1 }, Head = { 4, 0, -math.sin(math.rad(turn)) * 8 }, Gull = { 0, 0, 0, 0, hop, 0 } })
	end
	local load = J(rope(1, -14, 13), wings(80), { Hips = { -6, -74, -6, 0, -0.42, 0.3 }, Chest = { -6, -44, 0 }, Head = { 6, 84, 0 }, ArmR = { 60, 0, 66 }, ForeR = { -60, 0, 0 }, ArmL = { 74, 0, 20 }, LegL = { 40, 0, -18 }, LegR = { -14, 0, 18 }, Gull = { 0, 30, 0, 0, 1.5, 0 } })
	local cut = J(rope(1, 0, 9), wings(60), { Hips = { -10, -34, 6, 0, -0.38, -0.5 }, Chest = { -10, -32, 0 }, Head = { 10, 40, 0 }, ArmR = { 74, 0, 4 }, ForeR = { -66, 0, 0 }, ArmL = { -30, 0, -60 }, LegL = { 42, 0, -10 }, LegR = { -40, 0, 10 }, FootR = { 34, 0, 0 }, Gull = { 0, 0, 0, 0, 1.7, 0.2 } })
	local through = J(rope(1, 0, 12), wings(-20), { Hips = { -8, 50, -10, 0, -0.3, -0.7 }, Chest = { -10, 34, 0 }, Head = { 10, -30, 0 }, ArmR = { 76, 0, -8 }, ForeR = { -66, 0, 0 }, ArmL = { -20, 0, -80 }, LegL = { 14, 0, -10 }, LegR = { -20, 0, 22 }, Gull = { 0, 0, 0, 0, 1.2, 0.2 } })
	-- the hook is heavier than he is
	local drag = J(rope(1, 0, 16), wings(80), { Hips = { -14, 116, -18, -0.7, 0.3, -1.1 }, Chest = { -14, 40, 0 }, Head = { 20, -20, 10 }, ArmR = { 88, 0, -14 }, ForeR = { -66, 0, 0 }, ArmL = { 60, 0, -100 }, LegL = { -30, 0, -10 }, LegR = { -56, 0, 26 }, Gull = { 0, 40, 0, 0, 1.9, 0.6 } })
	local hopOn = J(rope(0.7, 0, 0), wings(-10), { Hips = { 10, 70, 14, -0.5, 0.1, -0.9 }, Chest = { 12, 16, 0 }, Head = { -8, -20, -10 }, ArmR = { 60, 0, 30 }, ForeR = { -30, 0, 0 }, ArmL = { 90, 0, -70 }, LegL = { 10, 0, -6 }, LegR = { 50, 0, 24 }, Gull = { 0, 20, 0, 0, 1.0, 0.3 } })
	s:clip("attack", {
		length = 2.2, hit = 0.9,
		keys = Moves.poses({
			{ 0, {} }, { 0.16, J(up, rope(0.5, -60, 0), { Hips = { -8, 0, 0, 0, -0.3 } }), "out" }, { 0.26, whirl(-90, 0.1), "in" }, { 0.36, whirl(-225, 1.1), "lin" }, { 0.45, whirl(-360, 0.1), "lin" }, { 0.54, whirl(-520, 1.1), "lin" }, { 0.62, whirl(-660, 0.2), "lin" },
			{ 0.63, whirl(60, 0.2), "hold" }, { 0.77, load, "out" }, { 0.9, cut, "in" }, { 1.25, through, "lin" }, { 1.42, drag, "out" }, { 1.62, hopOn }, { 1.8, J(wings(60), { Hips = { 2, 20, -4, 0, -0.16 }, Gull = { 0, 0, 0, 0, 0.6 }, ArmL = { 20, 0, -30 }, Hook = { 30, 0, 0 } }) }, { 1.95, J({ Hook = { -14, 0, 0 }, Gull = { 0, 0, 0, 0, -0.06 } }) }, { 2.15, {} },
		}),
		faces = { { 0, "open" }, { 0.2, "happy" }, { 0.7, "angry" }, { 1.3, "hurt" }, { 1.9, "open" } }, cues = { { 0.26, "whoosh" }, { 0.45, "whoosh" }, { 0.88, "whirl" }, { 1.62, "step" }, { 1.8, "clank" } },
	})
	Moves.hits(s, {
		low = 1.0, fall = "back",
		hurt = { Beard = { { 0, 0, 0, 0 }, { 0.08, 40, 0, 0, e = "out" }, { 0.36, 0, 0, 0 } }, Gull = { { 0, 0, 0, 0 }, { 0.1, 0, 0, 0, y = 0.7, e = "out" }, { 0.3, 0, 0, 0, e = "in" } }, WingL = { { 0, 0, 0, 0 }, { 0.1, 0, 0, -90, e = "out" }, { 0.3, 0, 0, 0 } }, WingR = { { 0, 0, 0, 0 }, { 0.1, 0, 0, 90, e = "out" }, { 0.3, 0, 0, 0 } } },
		-- the gull steps off, waits, steps back on
		launch = { Gull = { { 0, 0, 0, 0 }, { 0.12, 0, 0, 0, y = 1.6, e = "out" }, { 0.9, 0, 0, 0, y = 1.8 }, { 1, 0, 0, 0 } }, WingL = { { 0, 0, 0, 0 }, { 0.1, 0, 0, -100 }, { 0.3, 0, 0, 10 }, { 0.5, 0, 0, -100 }, { 0.7, 0, 0, 10 }, { 0.9, 0, 0, -100 }, { 1, 0, 0, 0 } }, WingR = { { 0, 0, 0, 0 }, { 0.1, 0, 0, 100 }, { 0.3, 0, 0, -10 }, { 0.5, 0, 0, 100 }, { 0.7, 0, 0, -10 }, { 0.9, 0, 0, 100 }, { 1, 0, 0, 0 } }, Beard = { { 0, 0, 0, 0 }, { 0.2, 50, 0, 0 }, { 1, 0, 0, 0 } } },
		-- the gull finds out that a belly is a nest too
		down = {
			Gull = { { 0, 0, 0, 0 }, { 0.4, 0, 0, 0 }, { 0.7, -40, 0, 0, y = 1.4, z = -1.6, e = "out" }, { 1.1, -84, 0, 0, y = -1.9, z = -1.8, e = "in" } },
			WingL = { { 0, 0, 0, 0 }, { 0.6, 0, 0, -100, e = "out" }, { 0.8, 0, 0, 10 }, { 0.95, 0, 0, -90 }, { 1.12, 0, 0, 0 } }, WingR = { { 0, 0, 0, 0 }, { 0.6, 0, 0, 100, e = "out" }, { 0.8, 0, 0, -10 }, { 0.95, 0, 0, 90 }, { 1.12, 0, 0, 0 } },
			Hat = { { 0, 0, 0, 0 }, { 0.95, 0, 0, 0 }, { 1.1, -8, 0, 0, y = -0.2, z = -0.2 } },
		},
	})
	-- pops up like a cork, the gull is late
	local bob: { any } = { { 0, 0, 0, 0, y = -6.8 }, { 0.12, 0, 0, 0, y = -3 }, { 0.36, 0, 0, 0, y = 2.2, e = "out" }, { 0.58, 0, 0, 0, y = -1.1, e = "in" }, { 0.76, 0, 0, 0, y = 0.7, e = "out" }, { 0.92, 0, 0, 0, y = 0, e = "in" } }
	s:clip("spawn", {
		length = 1.3, fade = 0,
		keys = {
			Root = bob, Hips = { { 0, 0, -540, 14 }, { 0.36, 0, -180, -10 }, { 0.58, 0, -60, 8 }, { 0.92, 0, 0, 0 } },
			Ring = { { 0, 0, 0, 0 }, { 0.36, 0, 0, 0, y = -0.3 }, { 0.58, 0, 0, 0, y = 0.5 }, { 0.92, 0, 0, 0 } },
			ArmL = { { 0, 170, 0, -20 }, { 0.36, 60, 0, -100, e = "out" }, { 0.92, 10, 0, -30 }, { 1.15, 0, 0, 0 } }, ArmR = { { 0, 90, 0, 20 }, { 0.36, 30, 0, 80, e = "out" }, { 0.92, 0, 0, 10 }, { 1.15, 0, 0, 0 } },
			LegL = { { 0, 0, 0, 0 }, { 0.36, 40, 0, -20 }, { 0.92, 0, 0, 0 } }, LegR = { { 0, 0, 0, 0 }, { 0.36, -30, 0, 20 }, { 0.92, 0, 0, 0 } },
			Head = { { 0, 20, 0, 0 }, { 0.6, -10, 0, 0 }, { 1.12, 0, 0, 0 }, { 1.18, -16, 0, 0, e = "out" }, { 1.3, 0, 0, 0 } },
			Gull = { { 0, 0, 200, 0, x = 3, y = 6, z = 2 }, { 0.7, 0, 90, 0, x = 1.6, y = 3.4, z = 1 }, { 1.12, 0, 0, 0, e = "in" } },
			WingL = { { 0, 0, 0, -90 }, { 0.2, 0, 0, 20 }, { 0.4, 0, 0, -90 }, { 0.6, 0, 0, 20 }, { 0.8, 0, 0, -90 }, { 1, 0, 0, 20 }, { 1.12, 0, 0, -90 }, { 1.25, 0, 0, 0 } },
			WingR = { { 0, 0, 0, 90 }, { 0.2, 0, 0, -20 }, { 0.4, 0, 0, 90 }, { 0.6, 0, 0, -20 }, { 0.8, 0, 0, 90 }, { 1, 0, 0, -20 }, { 1.12, 0, 0, 90 }, { 1.25, 0, 0, 0 } },
		},
		faces = { { 0, "blink" }, { 0.36, "happy" }, { 1.12, "blink" }, { 1.25, "open" } }, cues = { { 0.12, "whoosh" }, { 0.58, "land" }, { 1.12, "tick" } },
	})
	-- his ship! (it is not his ship)
	s:clip("cheer", {
		length = 0.9, loop = true,
		keys = {
			Hips = { { 0, -8, 0, 0, y = -0.24 }, { 0.2, 4, 0, 5, y = 0.8, e = "out" }, { 0.42, -8, 0, 0, y = -0.24, e = "in" }, { 0.65, 4, 0, -5, y = 0.8, e = "out" }, { 0.9, -8, 0, 0, y = -0.24, e = "in" } },
			ArmL = { { 0, 150, 0, -40 }, { 0.22, 160, 0, 20 }, { 0.45, 150, 0, -40 }, { 0.68, 160, 0, 20 }, { 0.9, 150, 0, -40 } }, ForeL = { { 0, 0, 0, 0 } },
			ArmR = { { 0, 90, 0, 30 }, { 0.22, 120, 0, -10 }, { 0.45, 90, 0, 30 }, { 0.68, 120, 0, -10 }, { 0.9, 90, 0, 30 } }, ForeR = { { 0, -30, 0, 0 } },
			LegL = { { 0, 24, 0, -8 }, { 0.2, -30, 0, -16, e = "out" }, { 0.45, 24, 0, -8, e = "in" }, { 0.65, 30, 0, -16, e = "out" }, { 0.9, 24, 0, -8, e = "in" } }, LegR = { { 0, 24, 0, 8 }, { 0.2, 30, 0, 16, e = "out" }, { 0.45, 24, 0, 8, e = "in" }, { 0.65, -30, 0, 16, e = "out" }, { 0.9, 24, 0, 8, e = "in" } },
			Head = { { 0, -10, 0, 0 }, { 0.2, 18, 0, 8 }, { 0.45, -10, 0, 0 }, { 0.65, 18, 0, -8 }, { 0.9, -10, 0, 0 } },
			Ring = { { 0, 0, 0, 0, y = 0.3 }, { 0.2, 0, 0, 0, y = -0.2 }, { 0.45, 0, 0, 0, y = 0.3 }, { 0.65, 0, 0, 0, y = -0.2 }, { 0.9, 0, 0, 0, y = 0.3 } },
			Gull = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0, y = 0.9, e = "out" }, { 0.45, 0, 0, 0, e = "in" }, { 0.75, 0, 0, 0, y = 0.9, e = "out" }, { 0.9, 0, 0, 0, e = "in" } },
			WingL = { { 0, 0, 0, 0 }, { 0.12, 0, 0, -100 }, { 0.24, 0, 0, 20 }, { 0.36, 0, 0, -100 }, { 0.45, 0, 0, 0 }, { 0.57, 0, 0, -100 }, { 0.69, 0, 0, 20 }, { 0.81, 0, 0, -100 }, { 0.9, 0, 0, 0 } },
			WingR = { { 0, 0, 0, 0 }, { 0.12, 0, 0, 100 }, { 0.24, 0, 0, -20 }, { 0.36, 0, 0, 100 }, { 0.45, 0, 0, 0 }, { 0.57, 0, 0, 100 }, { 0.69, 0, 0, -20 }, { 0.81, 0, 0, 100 }, { 0.9, 0, 0, 0 } },
		},
		faces = { { 0, "happy" } }, cues = { { 0.02, "jump" }, { 0.45, "jump" } },
	})
	Moves.settle(s)

	-- ───── aura: he brought his own puddle, and the beard has never dried ─────
	s:aura(function(d, t, c)
		local p = c.power
		local floor = CFrame.new(c.root.Position + Vector3.new(0, 0.08, 0))
		d:disc(floor, 1.75 + 0.08 * math.sin(t * 2), WATER, 0.34 * p, 360)
		for i = 1, if c.low then 1 else 3 do
			local age = (t * 0.5 + i / 3) % 1
			d:ring(floor * CFrame.new(0, 0.03, 0), 0.7 + 1.5 * age, 0.14 * (1 - age), FOAM, (1 - age) * p)
		end
		local drip = c.socket("Drip").Position
		for i = 1, if c.low then 1 else 2 do
			local age = (t * 0.9 + i * 0.5) % 1
			local y = math.max(floor.Y, drip.Y - 5 * age * age)
			if y > floor.Y then
				d:ball(CFrame.new(drip.X, y, drip.Z), Vector3.new(0.16, 0.28, 0.16), FOAM, p)
			else
				d:ring(CFrame.new(drip.X, floor.Y + 0.05, drip.Z), 0.2 + 0.9 * (age - 0.5), 0.1, FOAM, (1 - age) * 1.6 * p)
			end
		end
	end)
end
