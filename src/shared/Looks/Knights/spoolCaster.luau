--!strict
-- Spool Caster: a stern weaver of storm wire, dressed like a bobbin. She threads lightning through a needle taller than she is.
-- Habit: plucks the wire to hear if a storm is near, gets stung, and winds the kite in a little.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)
local Human = require(script.Parent.Parts.human)
local Ease = Kit.Ease

local VIOLET, PALE = Color3.fromHex("9B6BFF"), Color3.fromHex("B4A6CE")

return function(s: Kit.Builder)
	s:palette({
		skin = "C79874", shade = "7C523E", coat = "453B70", coatDeep = "292346", wood = "5E3D2C", woodDeep = "37241C", copper = "A9623A", silver = "A9AFC0",
		gold = "C99A4A", hair = "2B2940", pale = "B9B4CC", eye = "8E6BE0", glow = "C9B4FF", sail = "5D4E9E", ink = "17131C",
	})
	s.info.height, s.info.radius = 5.8, 1.6

	s:bone("Hips", "Root", { 0, 2.35, 0 })
	s:bone("Chest", "Hips", { 0, 0.62, 0 })
	s:bone("Neck", "Chest", { 0, 1.04, 0 })
	s:bone("Head", "Neck", { 0, 0.1, -0.04 })

	-- skirt: the lower wheel of the bobbin
	s:ball("Hips", { 0.9, 0.8, 0.76 }, { 0, 0.1, 0 }, "coatDeep")
	s:cone("Hips", 1.1, 2.7, { 0, -1.62, 0 }, "coat")
	s:cyl("Hips", 2.36, 0.12, { 0, -1.66, 0 }, "wood", { mat = "wood" })
	s:cyl("Hips", 2.46, 0.05, { 0, -1.62, 0 }, "gold", { mat = "metal" })
	s:cyl("Hips", 1.72, 0.06, { 0, -0.94, 0 }, "gold", { mat = "metal", d = 2 })
	for i = 1, 6 do
		local r = math.rad(i * 60 + 30)
		local x, z = math.sin(r), -math.cos(r)
		s:tri("Hips", { x * 1.02 - z * 0.2, -1.56, z * 1.02 + x * 0.2 }, { x * 1.02 + z * 0.2, -1.56, z * 1.02 - x * 0.2 }, { x * 0.5, -0.3, z * 0.5 }, 0.07, "coatDeep", { d = if i % 2 == 0 then 1 else 2 })
	end

	-- waist: storm wire wound round and round
	s:cyl("Chest", 0.78, 1.1, { 0, 0.14, 0 }, "coatDeep")
	for i, w in { 1.04, 0.95, 0.88, 0.86, 0.9, 0.98 } do
		local shine = i == 2 or i == 5
		s:cyl("Chest", w, 0.11, { 0, -0.36 + i * 0.145, 0 }, if shine then "glow" elseif i % 2 == 0 then "silver" else "copper", { mat = if shine then "neon" else "metal", rot = { if i % 2 == 0 then 3 else -3, 0, 2 }, d = if i % 3 == 0 then 2 else 1 })
	end
	s:ball("Chest", { 1.06, 0.8, 0.78 }, { 0, 0.74, 0 }, "coat")
	-- the upper wheel: a wide flat collar
	s:cyl("Chest", 1.78, 0.1, { 0, 1.04, 0.04 }, "wood", { mat = "wood", rot = { 7, 0, 0 } })
	s:cyl("Chest", 1.88, 0.045, { 0, 1.07, 0.04 }, "gold", { mat = "metal", rot = { 7, 0, 0 } })
	s:cyl("Chest", 0.62, 0.2, { 0, 1.12, 0 }, "coatDeep")
	for i = 1, 8 do
		local r = math.rad(i * 45 + 22)
		s:cyl("Chest", 0.09, 0.16, { math.sin(r) * 0.76, 1.11 + math.cos(r) * 0.09, 0.04 - math.cos(r) * 0.76 }, "gold", { mat = "metal", rot = { 7, 0, 0 }, d = if i % 2 == 0 then 2 else 3 })
	end

	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 0.6, 0.76, 0 }, { 0, 0, side * 14 })
		s:ball("Arm" .. L, { 0.52, 0.62, 0.56 }, { side * 0.04, -0.06, 0 }, "coat")
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.04, -0.8, 0 } }, 0.32, 0.26, "coatDeep")
		s:cyl("Arm" .. L, 0.44, 0.08, { side * 0.03, -0.42, 0 }, "gold", { mat = "metal", d = 2 })
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -0.8, 0 }, { 22, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.62, 0 } }, 0.26, 0.24, "pale")
		for i = 1, 4 do
			s:cyl("Fore" .. L, 0.32, 0.055, { 0, -0.12 - i * 0.11, 0 }, if i == 2 then "glow" else "copper", { mat = if i == 2 then "neon" else "metal", rot = { 6, 0, 0 }, d = if i < 3 then 2 else 3 })
		end
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.76, 0 })
		s:ball("Hand" .. L, { 0.24, 0.34, 0.28 }, { 0, 0, 0 }, "pale")
		s:ball("Hand" .. L, { 0.1, 0.24, 0.1 }, { side * -0.11, 0.0, -0.08 }, "pale", { rot = { 24, 0, side * 26 }, d = 3 })
		s:bone("Leg" .. L, "Hips", { side * 0.24, 0, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { 0, -2.0, 0 } }, 0.42, 0.24, "coatDeep")
		s:bone("Foot" .. L, "Leg" .. L, { 0, -2.06, 0 })
		s:ball("Foot" .. L, { 0.28, 0.4, 0.34 }, { 0, 0, 0.02 }, "woodDeep")
		s:wedge("Foot" .. L, { 0.26, 0.22, 0.58 }, { 0, -0.17, -0.28 }, "woodDeep")
		s:cone("Foot" .. L, 0.08, 0.26, { 0, -0.03, 0.12 }, "gold", { mat = "metal", rot = { 180, 0, 0 }, d = 2 })
	end)

	-- head: long calm face, hair wound up like thread and held by two pins
	s:cyl("Neck", 0.3, 0.46, { 0, 0.02, 0 }, "shade", { d = 2 })
	Human.head(s, 0.96, { skin = "skin", shade = "shade", eye = "eye", brow = "hair", jaw = 0.82, tilt = 7, open = 1.05, on = "full" })
	s:ball("Head", { 0.86, 0.64, 0.98 }, { 0, 0.76, 0.12 }, "hair")
	s:ball("Head", { 0.8, 0.6, 0.5 }, { 0, 0.46, 0.28 }, "hair", { d = 2 })
	s:mirror(function(side)
		s:tube("Head", { { side * 0.04, 0.94, -0.36 }, { side * 0.36, 0.78, -0.3 }, { side * 0.43, 0.42, -0.06 } }, 0.2, 0.12, "hair")
		s:tri("Head", { side * 0.3, 0.62, -0.34 }, { side * 0.46, 0.62, -0.18 }, { side * 0.4, 0.12, -0.32 }, 0.06, "hair", { d = 2, shadow = false, line = false })
		s:cyl("Head", 0.11, 0.2, { side * 0.43, 0.2, 0.02 }, "gold", { mat = "metal", d = 2 })
		s:tube("Head", { { side * -0.3, 1.0, 0.34 }, { side * 0.52, 1.86, 0.42 } }, 0.06, 0.05, "silver", { mat = "metal" })
		s:ball("Head", { 0.15, 0.15, 0.15 }, { side * 0.54, 1.88, 0.42 }, "glow", { mat = "neon", d = 2 })
	end)
	for i, w in { 0.62, 0.74, 0.66, 0.46 } do
		s:ball("Head", { w, 0.3, w }, { 0, 1.02 + i * 0.17, 0.3 }, "hair", { rot = { 0, 0, if i % 2 == 0 then 6 else -6 }, d = if i == 3 then 2 else 1 })
	end
	s:tri("Head", { -0.1, 1.04, -0.37 }, { 0.1, 1.04, -0.37 }, { 0, 0.72, -0.46 }, 0.06, "gold", { mat = "metal", d = 2 })
	s:mask("Head", { 0.8, 0.96, 0.5 }, { 0, 0.47, -0.24 }, { glow = "glow", drop = 0 })

	-- the needle: as tall as a door, thread runs through its eye
	s:bone("Needle", "HandR", { 0, 0, 0 })
	s:tube("Needle", { { 0, -2.7, 0 }, { 0, 2.5, 0 } }, 0.12, 0.2, "silver", { mat = "metal" })
	s:cone("Needle", 0.06, 0.42, { 0, -2.6, 0 }, "silver", { mat = "metal", rot = { 180, 0, 0 } })
	s:cyl("Needle", 0.26, 0.5, { 0, 0, 0 }, "copper", { d = 2 })
	s:curve("Needle", { { 0, 2.4, 0, 0.16 }, { -0.3, 2.84, 0, 0.15 }, { -0.24, 3.4, 0, 0.13 }, { 0, 3.72, 0, 0.12 }, { 0.24, 3.4, 0, 0.13 }, { 0.3, 2.84, 0, 0.15 }, { 0, 2.4, 0, 0.16 } }, 8, "silver", { mat = "metal" })
	s:cone("Needle", 0.09, 0.62, { 0, 3.68, 0 }, "gold", { mat = "metal" })
	s:trail("Needle", { 0, 2.2, 0 }, { 0, 4.2, 0 }, "C9B4FF")
	s:socket("Hand", "Needle", { 0, 3.05, 0 })
	s:socket("Mouth", "Head", { 0, 0.2, -0.5 })

	-- a small storm kite that always flies above her
	s:bone("Kite", "Root", { -0.9, 8, 1.9 }, { 34, 0, 8 })
	s:tri("Kite", { 0, 1.15, 0 }, { 0.92, 0.25, 0 }, { 0, 0.25, 0 }, 0.05, "sail")
	s:tri("Kite", { 0, 1.15, 0 }, { -0.92, 0.25, 0 }, { 0, 0.25, 0 }, 0.05, "coat")
	s:tri("Kite", { 0, -1.35, 0 }, { 0.92, 0.25, 0 }, { 0, 0.25, 0 }, 0.05, "coat")
	s:tri("Kite", { 0, -1.35, 0 }, { -0.92, 0.25, 0 }, { 0, 0.25, 0 }, 0.05, "sail")
	s:tube("Kite", { { 0, 1.2, -0.05 }, { 0, -1.4, -0.05 } }, 0.08, 0.06, "gold")
	s:tube("Kite", { { -0.96, 0.25, -0.05 }, { 0.96, 0.25, -0.05 } }, 0.08, 0.06, "gold")
	s:ball("Kite", { 0.22, 0.22, 0.16 }, { 0, 0.25, -0.08 }, "glow", { mat = "neon" })
	local tail = s:chain("Tail", "Kite", 4, { 0, -1.35, 0 }, { 0, -0.46, 0 }, { 0, 0, 0 })
	for i = 1, 4 do
		s:box(tail[i], { 0.05, 0.48, 0.04 }, { 0, -0.22, 0 }, "gold", { d = 2 })
		s:tri(tail[i], { -0.24, -0.34, 0 }, { 0.24, -0.34, 0 }, { 0, -0.04, 0 }, 0.05, if i % 2 == 0 then "sail" else "coat", { d = if i % 2 == 0 then 1 else 2 })
	end
	s:sway(tail, { stiff = 18, damp = 2.6, lift = 60, wind = 18 })

	-- ───── clips ─────
	local J = Moves.join
	local HOLD = { Needle = { 0, 0, 0 } }
	local stance = { R = { 1.02, 2.98, -0.42 }, L = { -0.62, 2.62, -0.62 }, Hips = { 0, -8, 0 }, Head = { 0, 8, 0 } }
	local function pose(change: any): any
		return J(stance, change)
	end
	s:clip("idle", {
		length = 6, loop = true,
		waves = { { "Hips", "y", 0.035, 2 }, { "Chest", "rx", 1.4, 2, 0.2 }, { "Kite", "x", 0.3, 3 }, { "Kite", "y", 0.22, 2, 0.3 }, { "Kite", "rz", 9, 3, 0.2 } },
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 0.9, pose({}) }, { 1.3, pose({ Head = { 26, 0, -6 }, L = { -0.3, 3.7, -1 } }) }, { 1.7, pose({ Head = { 20, -16, -6 }, L = { 0.34, 4.3, -0.62 } }), "smooth" }, { 1.95, pose({ Head = { 20, -16, -6 }, L = { 0.36, 4.32, -0.62 } }) },
			-- the wire answers
			{ 2.05, pose({ Head = { 26, 8, 8 }, Chest = { 8, 0, 0 }, L = { -0.7, 3.9, -1.1 } }), "out" }, { 2.17, pose({ Head = { 10, 18, 0 }, L = { -1.1, 3.5, -0.9 } }) }, { 2.29, pose({ Head = { 6, 18, 0 }, L = { -0.8, 3.4, -1.1 } }) }, { 2.41, pose({ Head = { 4, 18, 0 }, L = { -1.1, 3.4, -0.9 } }) }, { 2.75, pose({ Head = { -6, 14, 0 }, L = { -0.4, 3.3, -1 } }) },
			{ 3.2, pose({ Head = { 22, 0, 0 }, L = { 0.62, 3.3, -0.86 } }) }, { 3.7, pose({ Head = { 24, 0, 0 }, L = { 0.9, 3.5, -0.8 }, hold = { Needle = { 0, 300, 0 } }, Kite = { 0, 0, 0, 0, -0.8, 0 } }), "lin" }, { 4.3, pose({ Head = { 24, 0, 0 }, L = { 0.62, 3.3, -0.86 }, hold = { Needle = { 0, 720, 0 } }, Kite = { 0, 0, 0, 0, -1.5, 0 } }), "lin" },
			{ 4.31, pose({ Head = { 24, 0, 0 }, L = { 0.62, 3.3, -0.86 }, Kite = { 0, 0, 0, 0, -1.5, 0 } }), "hold" }, { 5, pose({ Head = { 10, 0, 0 }, Kite = { 0, 0, 0, 0, 0.3, 0 } }), "back" }, { 5.6, pose({}) },
		}, HOLD),
		faces = { { 0, "open" }, { 2.04, "hurt" }, { 2.7, "blink" }, { 3.1, "open" } }, cues = { { 2.03, "zap" } },
	})
	-- small quick steps; the skirt seems to float
	Moves.walk(s, {
		time = 0.5, stride = 21, bob = 0.05, arms = 14, lean = 5, sway = 2.5,
		keys = Moves.act(s, { { 0, { R = { 0.96, 3.14, -0.66 }, L = { -0.5, 2.9, -0.74 }, Hips = { -4, 0, 0 }, Kite = { 14, 0, 0, 0, 0, 1 } } } }, { Needle = { -8, 0, 0 } }),
		waves = { { "Kite", "rz", 10, 1 }, { "Kite", "y", 0.16, 0.5 } },
	})

	-- turns like a bobbin under full wind, lightning winds itself on, then she throws the needle's point forward
	local grab = { Hips = { 0, 0, 0, 0, -0.12 }, Chest = { 0, 0, 0 }, Head = { 20, 0, 0 }, R = { 0.72, 3.3, -0.62 }, L = { 0.36, 4.4, -0.5 }, Kite = { 0, 0, 0, 0, 1.3, -1 } }
	local function spin(turn: number, tight: number): any
		return J(grab, { Root = { 0, turn, 0 }, Hips = { 0, 0, 0, 0, -0.12 + tight * 0.2 }, R = { 0.6 - 0.14 * tight, 3.4 + 0.3 * tight, -0.6 }, L = { -0.4 + 0.6 * tight, 3.7 + 0.5 * tight, -0.62 }, Kite = { 0, 0, 0, 0, 1.3, -1 } })
	end
	local load = { Hips = { 8, -56, 0, 0, -0.42, 0.36 }, Chest = { 4, -30, 0 }, Head = { -6, 80, 0 }, LegL = { 30, 0, -10 }, LegR = { -18, 0, 14 }, R = { 1.2, 3.9, 1.0 }, L = { -0.44, 3.7, -1.36 }, hold = { Needle = { -92, 0, 0 } }, Kite = { 0, 0, 0, 0, 1.9, -1 } }
	local thrust = { Hips = { -14, 30, 0, 0, -0.5, -0.9 }, Chest = { -8, 26, 0 }, Head = { 14, -50, 0 }, LegL = { 40, 0, -8 }, LegR = { -34, 0, 10 }, FootR = { 26, 0, 0 }, R = { 0.42, 3.5, -2.36 }, L = { -1.3, 3.1, 0.3 }, hold = { Needle = { -90, 0, 0 } }, Kite = { 40, 0, 0, 0, 0.2, -3.4 } }
	s:clip("attack", {
		length = 1.95, hit = 0.95,
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 0.14, grab, "out" }, { 0.24, spin(-40, 0), "out" }, { 0.42, spin(400, 0.7), "in" }, { 0.64, spin(1080, 1), "lin" }, { 0.65, spin(0, 1), "hold" },
			{ 0.82, load, "out" }, { 0.95, thrust, "in" }, { 1.02, J(thrust, { Hips = { -18, 34, 0, 0, -0.56, -1.05 }, R = { 0.36, 3.4, -2.5 } }), "out" }, { 1.3, J(thrust, { Hips = { -14, 32, 0, 0, -0.5, -0.95 } }) },
			-- one sharp tug and the wire is hers again
			{ 1.5, J(thrust, { Hips = { 8, -10, 0, 0, -0.2, 0 }, Chest = { 6, -10, 0 }, Head = { 0, 16, 0 }, LegL = { 10, 0, -6 }, LegR = { -8, 0, 6 }, R = { 1, 3.8, -0.5 }, L = { -0.8, 2.9, -0.7 }, hold = { Needle = { -36, 0, 0 } }, Kite = { 0, 0, 0, 0, 0.8, 0 } }), "back" }, { 1.9, pose({}) },
		}, HOLD),
		faces = { { 0, "angry" }, { 1.55, "open" } }, cues = { { 0.3, "whoosh" }, { 0.5, "whoosh" }, { 0.95, "zap" } },
	})
	Moves.hits(s, {
		low = 1.45, fall = "spin", grip = Moves.grip(s, stance, HOLD),
		hurt = { Kite = { { 0, 0, 0, 0 }, { 0.1, 0, 0, 30, y = 0.8, e = "out" }, { 0.36, 0, 0, 0 } } },
		launch = { Kite = { { 0, 0, 0, 0 }, { 0.2, 40, 0, 60, y = 1.6, e = "out" }, { 0.6, -20, 0, -40, y = -0.6 }, { 1, 0, 0, 0 } } },
		-- the needle drops, the kite follows it down in circles
		down = {
			Needle = { { 0, 0, 0, 0 }, { 0.3, 40, 0, -20 }, { 0.6, -70, 0, 40, e = "in" } },
			Kite = { { 0, 0, 0, 0 }, { 0.4, 30, 90, 20, y = -1.4, x = 0.6 }, { 0.8, 50, 230, -20, y = -4.6, x = -0.4, z = 0.8 }, { 1.12, 56, 300, 0, y = -7.7, z = 1.4, e = "in" } },
		},
	})
	-- comes down under her own kite
	s:clip("spawn", {
		length = 1.3, fade = 0,
		keys = Moves.act(s, {
			{ 0, J(grab, { Root = { 0, 300, 0, 0, 14 }, LegL = { 10, 0, -4 }, LegR = { -8, 0, 4 } }) }, { 0.7, J(grab, { Root = { 0, 40, 0, 0, 2.2 }, LegL = { 14, 0, -4 }, LegR = { -10, 0, 4 } }), "out" }, { 0.9, J(grab, { Hips = { -8, 0, 0, 0, -0.45 }, LegL = { 14, 0, -6 }, LegR = { 14, 0, 6 }, Head = { -10, 0, 0 } }), "in" }, { 1.25, pose({}), "back" },
		}, HOLD),
		faces = { { 0, "blink" }, { 0.95, "open" } }, cues = { { 0.1, "whoosh" }, { 0.9, "land" } },
	})
	-- twirls the needle over her head, the kite flies a loop
	s:clip("cheer", {
		length = 1.6, loop = true,
		keys = Moves.act(s, {
			{ 0, pose({ R = { 0.5, 4.7, -0.5 }, L = { -1.2, 3.2, -0.3 }, Head = { 14, 0, 0 }, hold = { Needle = { 0, 0, 90 } } }) }, { 0.4, pose({ R = { 0.5, 4.8, -0.5 }, L = { -1.3, 3.5, -0.3 }, Hips = { 0, 20, 4 }, Head = { 14, 0, 6 }, hold = { Needle = { 0, 180, 90 } }, Kite = { 0, 0, 90, 1.6, 1.2, 0 } }), "lin" },
			{ 0.8, pose({ R = { 0.5, 4.7, -0.5 }, L = { -1.2, 3.2, -0.3 }, Head = { 14, 0, 0 }, hold = { Needle = { 0, 360, 90 } }, Kite = { 0, 0, 180, 0, 2.2, 0 } }), "lin" }, { 1.2, pose({ R = { 0.5, 4.8, -0.5 }, L = { -1.3, 3.5, -0.3 }, Hips = { 0, -20, -4 }, Head = { 14, 0, -6 }, hold = { Needle = { 0, 540, 90 } }, Kite = { 0, 0, 270, -1.6, 1.2, 0 } }), "lin" },
			{ 1.6, pose({ R = { 0.5, 4.7, -0.5 }, L = { -1.2, 3.2, -0.3 }, Head = { 14, 0, 0 }, hold = { Needle = { 0, 720, 90 } }, Kite = { 0, 0, 360, 0, 0, 0 } }), "lin" },
		}, HOLD),
		faces = { { 0, "happy" } }, cues = { { 0.02, "whoosh" }, { 0.8, "whoosh" } },
	})
	Moves.settle(s)

	-- ───── aura: one live wire, from the kite through the needle to her waist ─────
	s:aura(function(d, t, c)
		local p = c.power
		local kite, eye, waist = (c.bone("Kite") * CFrame.new(0, 0.25, 0)).Position, c.socket("Hand").Position, (c.bone("Chest") * CFrame.new(0.1, 0.2, -0.48)).Position
		local sag = kite:Lerp(eye, 0.5) - Vector3.new(0, 0.5, 0)
		d:beam(kite, sag, 0.05, PALE, 0.8 * p)
		d:beam(sag, eye, 0.05, PALE, 0.8 * p)
		d:beam(eye, waist, 0.04, PALE, 0.6 * p)
		-- a spark runs down it now and then
		local x = (t * 0.8) % 1.6
		if x < 1 then
			local at = if x < 0.4 then kite:Lerp(sag, x / 0.4) elseif x < 0.7 then sag:Lerp(eye, (x - 0.4) / 0.3) else eye:Lerp(waist, (x - 0.7) / 0.3)
			d:ball(at, 0.2, PALE, p)
			if not c.low then
				d:zap(at, at + Vector3.new(Ease.rand(math.floor(t * 18)) - 0.5, Ease.rand(math.floor(t * 18) + 5) - 0.7, 0.2) * 1.1, 0.06, VIOLET, 0.9 * p, math.floor(t * 18), 0.4)
			end
		end
		for i = 0, if c.low then 0 else 1 do
			local turn = CFrame.Angles(math.rad(8), t * (2.2 + i) + i * 3, 0)
			d:ring(c.bone("Chest") * CFrame.new(0, 0.1 + i * 0.26, 0) * turn, 0.82 + 0.12 * i, 0.05, if i == 0 then VIOLET else PALE, 0.7 * p, 200)
		end
		d:ring(c.root * CFrame.new(0, 0.1, 0), 1.7 + 0.08 * math.sin(t * 3), 0.09, VIOLET, 0.5 * p)
		d:light(waist, VIOLET, 9, 0.22 * p)
	end)
end
