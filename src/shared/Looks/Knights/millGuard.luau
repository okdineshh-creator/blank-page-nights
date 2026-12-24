--!strict
-- Mill Guard: a giant dressed as the tower of a windmill, white stone below and slate above, with the whole sail wheel on his shoulder.
-- Habit: a gust takes the wheel and turns him round; he turns himself back as if nothing happened.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)
local Human = require(script.Parent.Parts.human)

local AIR, PALE = Color3.fromHex("8FB4F0"), Color3.fromHex("DCEBFF")

return function(s: Kit.Builder)
	s:palette({
		skin = "C99A78", shade = "805644", stone = "A9A7B0", stoneDeep = "77758A", slate = "3C4E78", slateDeep = "242F4B", linen = "B8AC94", linenDeep = "857A68",
		wood = "5E3D2C", woodDeep = "37241C", gold = "C99A4A", iron = "44434F", leather = "4B3427", hair = "A89B85", eye = "6C9CC8", glow = "BFE4FF", ink = "17131C",
	})
	s.info.height, s.info.radius = 7.2, 2.2

	s:bone("Hips", "Root", { 0, 2.8, 0 })
	s:bone("Chest", "Hips", { 0, 0.9, 0 })
	s:bone("Neck", "Chest", { 0, 1.5, -0.06 })
	s:bone("Head", "Neck", { 0, 0.08, -0.08 })

	-- the tower: courses of white stone, a slate edge, lit window slits
	s:ball("Hips", { 1.9, 1.3, 1.6 }, { 0, 0.1, 0 }, "slateDeep")
	s:cone("Hips", 1.62, 4.4, { 0, -1.62, 0 }, "stone", { mat = "stone" })
	for i, y in { -1.56, -0.96, -0.36 } do
		s:cyl("Hips", 3.3 - i * 0.44 + 0.44, 0.12, { 0, y, 0 }, if i == 1 then "gold" else "stoneDeep", { mat = if i == 1 then "metal" else "stone", d = if i == 3 then 2 else 1 })
	end
	for i, a in { 34, -34, 100, -100, 180 } do
		local r = math.rad(a)
		s:box("Hips", { 0.2, 0.52, 0.12 }, { math.sin(r) * 1.36, -1.2, -math.cos(r) * 1.36 }, "glow", { mat = "neon", rot = { 0, -a, 0 }, d = if i > 2 then 2 else 1 })
		s:tri("Hips", { math.sin(r) * 1.3 - math.cos(r) * 0.2, -0.9, -math.cos(r) * 1.3 - math.sin(r) * 0.2 }, { math.sin(r) * 1.3 + math.cos(r) * 0.2, -0.9, -math.cos(r) * 1.3 + math.sin(r) * 0.2 }, { math.sin(r) * 1.2, -0.6, -math.cos(r) * 1.2 }, 0.14, "stoneDeep", { d = if i > 2 then 3 else 2 })
	end
	-- leather apron with a gold hem
	s:box("Hips", { 0.96, 1.9, 0.12 }, { 0, -0.62, -1.24 }, "leather", { rot = { 20, 0, 0 } })
	s:box("Hips", { 1.0, 0.12, 0.16 }, { 0, -1.5, -1.57 }, "gold", { rot = { 20, 0, 0 }, mat = "metal", d = 2 })
	s:cyl("Hips", 2.06, 0.3, { 0, 0.5, 0 }, "leather")
	s:ball("Hips", { 0.5, 0.5, 0.24 }, { 0, 0.5, -1.0 }, "gold", { mat = "metal" })

	-- slate cuirass over a miller's shirt
	s:ball("Chest", { 2.3, 2.1, 1.7 }, { 0, 0.42, 0.04 }, "linen")
	s:ball("Chest", { 2.06, 1.7, 1.42 }, { 0, 0.54, -0.18 }, "slate", { mat = "metal" })
	s:box("Chest", { 0.16, 1.5, 0.14 }, { 0, 0.5, -0.88 }, "gold", { mat = "metal", rot = { 3, 0, 0 } })
	s:mirror(function(side)
		s:box("Chest", { 0.86, 0.12, 0.12 }, { side * 0.44, 0.9, -0.82 }, "gold", { mat = "metal", rot = { 4, side * -20, side * 20 }, d = 2 })
		s:box("Chest", { 0.74, 0.12, 0.12 }, { side * 0.4, 0.3, -0.84 }, "gold", { mat = "metal", rot = { 0, side * -20, side * 20 }, d = 2 })
	end)
	s:cyl("Chest", 1.2, 0.34, { 0, 1.42, 0 }, "linenDeep")

	s:mirror(function(side, L)
		-- shoulders like two small turret roofs
		s:bone("Arm" .. L, "Chest", { side * 1.28, 1.0, 0 }, { 0, 0, side * 14 })
		s:ball("Arm" .. L, { 1.0, 0.9, 1.1 }, { 0, -0.06, 0 }, "linen")
		s:cone("Arm" .. L, 0.92, 0.72, { side * 0.06, -0.02, 0 }, "slate", { rot = { 0, 0, side * -16 } })
		s:cyl("Arm" .. L, 1.86, 0.08, { side * 0.06, -0.03, 0 }, "gold", { mat = "metal", rot = { 0, 0, side * -16 } })
		s:cone("Arm" .. L, 0.62, 0.66, { side * 0.14, 0.28, 0 }, "slateDeep", { rot = { 0, 0, side * -16 } })
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.06, -1.18, 0 } }, 0.76, 0.62, "linen")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.06, -1.18, 0 }, { 24, 0, 0 })
		s:ball("Fore" .. L, { 0.72, 0.5, 0.74 }, { 0, 0.02, 0 }, "linenDeep", { d = 2 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.94, 0 } }, 0.58, 0.5, "skin")
		s:cyl("Fore" .. L, 0.74, 0.6, { 0, -0.6, 0 }, "slate", { mat = "metal" })
		s:cyl("Fore" .. L, 0.82, 0.1, { 0, -0.32, 0 }, "gold", { mat = "metal", d = 2 })
		s:cyl("Fore" .. L, 0.8, 0.1, { 0, -0.88, 0 }, "gold", { mat = "metal", d = 2 })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -1.14, 0 })
		s:ball("Hand" .. L, { 0.58, 0.62, 0.62 }, { 0, 0, 0 }, "leather")
		s:ball("Hand" .. L, { 0.22, 0.4, 0.22 }, { side * -0.26, 0.04, -0.16 }, "leather", { rot = { 20, 0, side * 30 }, d = 2 })
		s:bone("Leg" .. L, "Hips", { side * 0.6, -0.1, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { 0, -2.0, 0 } }, 0.9, 0.7, "slateDeep")
		s:cyl("Leg" .. L, 0.92, 0.24, { 0, -1.86, 0 }, "gold", { mat = "metal", d = 2 })
		s:bone("Foot" .. L, "Leg" .. L, { 0, -2.26, 0 })
		s:ball("Foot" .. L, { 0.86, 0.8, 0.92 }, { 0, 0, 0 }, "iron", { mat = "metal" })
		s:wedge("Foot" .. L, { 0.84, 0.54, 1.0 }, { 0, -0.15, -0.6 }, "iron", { mat = "metal" })
		s:box("Foot" .. L, { 0.88, 0.1, 1.56 }, { 0, -0.41, -0.32 }, "ink", { d = 2 })
	end)

	-- head: heavy brow, short beard white with flour, a helm like the cap of a mill
	s:cyl("Neck", 0.66, 0.5, { 0, 0, 0 }, "shade", { d = 2 })
	Human.head(s, 1.16, { skin = "skin", shade = "shade", eye = "eye", brow = "hair", jaw = 1.2, tilt = 6, open = 1.1, on = "full", ears = false })
	for i, f in { { 0, -0.2, -0.4 }, { -0.26, -0.1, -0.32 }, { 0.26, -0.1, -0.32 } } do
		s:cone("Head", 0.2, 0.46, { f[1] * 0.9, 0.2, f[3] }, "hair", { rot = { 176, 0, f[1] * -16 }, d = if i == 1 then 1 else 2 })
	end
	s:mirror(function(side)
		s:tube("Head", { { side * 0.5, 0.7, -0.12 }, { side * 0.44, 0.26, -0.2 }, { side * 0.22, 0.1, -0.42 } }, 0.2, 0.24, "hair")
		s:tube("Head", { { side * 0.03, 0.36, -0.55 }, { side * 0.28, 0.24, -0.5 }, { side * 0.4, 0.04, -0.4 } }, 0.15, 0.07, "hair", { d = 2 })
		s:box("Head", { 0.12, 0.62, 0.5 }, { side * 0.56, 0.62, 0.06 }, "slate", { mat = "metal", rot = { 6, side * 6, 0 } })
	end)
	s:ball("Head", { 1.0, 1.0, 0.7 }, { 0, 0.5, 0.26 }, "hair", { d = 2 })
	s:ball("Head", { 1.26, 1.24, 1.4 }, { 0, 0.98, 0.08 }, "slate", { mat = "metal" })
	s:cyl("Head", 1.36, 0.14, { 0, 0.86, 0.06 }, "gold", { mat = "metal", rot = { 4, 0, 0 } })
	s:cone("Head", 0.36, 0.84, { 0, 1.42, 0.1 }, "slateDeep")
	s:tri("Head", { -0.2, 0.94, -0.62 }, { 0.2, 0.94, -0.62 }, { 0, 1.5, -0.5 }, 0.1, "gold", { mat = "metal" })
	-- the little fan at the back of the cap that real mills have
	s:bone("Fan", "Head", { 0, 1.1, 0.86 })
	s:cyl("Fan", 0.16, 0.24, { 0, 0, -0.06 }, "woodDeep", { rot = { 90, 0, 0 }, d = 2 })
	for i = 0, 4 do
		local r = math.rad(i * 72)
		s:tri("Fan", { 0, 0, 0 }, { math.sin(r - 0.3) * 0.52, math.cos(r - 0.3) * 0.52, 0.05 }, { math.sin(r + 0.3) * 0.52, math.cos(r + 0.3) * 0.52, -0.05 }, 0.05, "linen", { d = if i < 3 then 1 else 2 })
	end
	s:mask("Head", { 1.0, 1.16, 0.6 }, { 0, 0.56, -0.3 }, { glow = "glow", drop = 0 })

	-- the mill wheel on its axle: five lattice sails with canvas
	s:bone("Mill", "HandR", { 0, 0, 0 })
	s:cyl("Mill", 0.32, 5.2, { 0, 1.5, 0 }, "wood", { mat = "wood" })
	s:cyl("Mill", 0.44, 0.7, { 0, 0, 0 }, "leather", { d = 2 })
	s:cone("Mill", 0.24, 0.6, { 0, -1.04, 0 }, "iron", { mat = "metal", rot = { 180, 0, 0 } })
	s:cyl("Mill", 0.46, 0.24, { 0, 3.3, 0 }, "gold", { mat = "metal", d = 2 })
	s:bone("Wheel", "Mill", { 0, 3.9, 0 })
	s:cyl("Wheel", 0.9, 0.44, { 0, 0, 0 }, "iron", { mat = "metal" })
	s:cone("Wheel", 0.34, 0.86, { 0, 0.18, 0 }, "gold", { mat = "metal" })
	for i = 0, 4 do
		local a = i * 72
		local r = math.rad(a)
		local x, z = math.sin(r), math.cos(r)
		-- along the sail, and across it
		local function at(out: number, across: number, up: number): { number }
			return { x * out + z * across, up, z * out - x * across }
		end
		s:box("Wheel", { 0.17, 0.17, 3 }, at(1.6, 0, 0), "woodDeep", { rot = { 0, a, 0 } })
		s:box("Wheel", { 0.88, 0.05, 2.1 }, at(1.98, 0.36, 0.04), if i % 2 == 0 then "linen" else "slate", { rot = { 0, a, 10 } })
		s:box("Wheel", { 0.08, 0.09, 2.2 }, at(1.98, 0.8, -0.03), "wood", { rot = { 0, a, 10 }, d = 2 })
		for k = 0, 2 do
			s:box("Wheel", { 0.94, 0.1, 0.07 }, at(1.0 + k * 0.98, 0.36, 0.05), "wood", { rot = { 0, a, 10 }, d = if k == 2 then 1 else 2 })
		end
		s:cone("Wheel", 0.1, 0.42, at(3.05, 0, 0), "gold", { mat = "metal", rot = { 90, a, 0 }, d = 2 })
	end
	s:trail("Wheel", { 0, 0, 1.2 }, { 0, 0, 3.4 }, "BFE4FF")
	s:socket("Hand", "Wheel", { 0, 0.6, 0 })
	s:socket("Mouth", "Head", { 0, 0.24, -0.6 })

	-- ───── clips ─────
	local J = Moves.join
	-- the axle lies on the shoulder, the wheel turns behind his head
	local HOLD = { Mill = { 72, 0, 16 } }
	local stance = { R = { 1.06, 4.62, -1.42 }, L = { -1.36, 2.6, -0.5 } }
	local function pose(change: any): any
		return J(stance, change)
	end
	local function turning(length: number, turns: number, list: { any }?): any
		return { Wheel = list or { { 0, 0, 0, 0, e = "lin" }, { length, 0, 360 * turns, 0, e = "lin" } }, Fan = { { 0, 0, 0, 0, e = "lin" }, { length, 0, 0, 360 * turns * 2, e = "lin" } } }
	end
	s:clip("idle", {
		length = 6.4, loop = true,
		waves = { { "Hips", "y", 0.05, 3.2 }, { "Chest", "rx", 1.4, 3.2, 0.2 }, { "ArmL", "rz", 2, 3.2, 0.1 } },
		keys = J(Moves.act(s, {
			{ 0, pose({}) }, { 1.5, pose({}) }, { 1.9, pose({ Head = { 14, 26, 0 } }) }, { 2.3, pose({ Hips = { 4, -14, 0 }, Head = { 8, 30, 0 }, Chest = { 4, -8, 0 } }), "in" },
			-- the wheel has other plans
			{ 2.75, pose({ Root = { 0, -96, 0 }, Hips = { -6, -20, 6, 0, -0.12 }, Chest = { -6, -14, 0 }, Head = { 6, 60, 0 }, LegL = { 20, 0, -8 }, LegR = { -20, 0, 8 }, L = { -1.9, 3.8, -0.9 } }), "out" }, { 3.3, pose({ Root = { 0, -100, 0 }, Head = { -4, 10, 0 } }), "back" }, { 3.9, pose({ Root = { 0, -100, 0 }, Head = { -10, 0, 0 } }) },
			{ 4.2, pose({ Root = { 0, -70, 0 }, LegR = { 24, 0, 0 }, Hips = { 0, 0, -4 } }) }, { 4.45, pose({ Root = { 0, -48, 0 } }) }, { 4.7, pose({ Root = { 0, -22, 0 }, LegL = { 24, 0, 0 }, Hips = { 0, 0, 4 } }) }, { 5, pose({}) }, { 5.4, pose({ Head = { 8, 0, 0 } }) }, { 5.9, pose({}) },
		}, HOLD), turning(6.4, 2, { { 0, 0, 0, 0, e = "lin" }, { 1.8, 0, 90, 0, e = "lin" }, { 2.8, 0, 500, 0, e = "in" }, { 3.6, 0, 640, 0, e = "out" }, { 6.4, 0, 720, 0, e = "lin" } })),
		faces = { { 0, "open" }, { 2.4, "hurt" }, { 3.2, "blink" }, { 4, "open" } }, cues = { { 2.4, "whoosh" }, { 4.2, "step" }, { 4.7, "step" } },
	})
	Moves.walk(s, {
		time = 0.96, stride = 24, bob = 0.12, arms = 22, lean = 6, sway = 5,
		keys = J(Moves.act(s, { { 0, { R = { 1.06, 4.62, -1.42 } } } }, HOLD), turning(0.96, 1)),
	})

	-- swings the axle upright, spins the wheel over his head and turns with it like the mill he is
	local lift = { Hips = { 4, -50, 0, 0, -0.2 }, Chest = { 4, -20, 0 }, Head = { 0, 66, 0 }, LegL = { 14, 0, -12 }, LegR = { -14, 0, 12 }, R = { 1.3, 3.2, -0.9 }, L = { 0.1, 4.2, -1.44 }, hold = { Mill = { 10, 0, -34 } } }
	local function whirl(turn: number, tip: number): any
		return { Root = { 0, turn, 0 }, Hips = { -4, 0, tip, 0, -0.34 }, Chest = { -4, 0, -tip }, Head = { 10, 0, 0 }, LegL = { 10, 0, -20 }, LegR = { 10, 0, 20 }, R = { 0.42, 3.42, -1.36 }, L = { -0.36, 4.7, -1.36 }, hold = { Mill = { 0, 0, tip } } }
	end
	local slam = { Hips = { -24, 0, 0, 0, -0.72, -0.2 }, Chest = { -20, 0, 0 }, Head = { 34, 0, 0 }, LegL = { 34, 0, -16 }, LegR = { -6, 0, 18 }, R = { 0.5, 2.3, -2 }, L = { -0.36, 3.4, -2.3 }, hold = { Mill = { -14, 0, 0 } } }
	s:clip("attack", {
		length = 3.4, hit = 1,
		keys = J(Moves.act(s, {
			{ 0, pose({}) }, { 0.3, pose({ Hips = { 10, -30, 0, 0, -0.24 }, Chest = { 8, -16, 0 }, Head = { 0, 40, 0 }, R = { 1.3, 3.7, -1.2 }, hold = { Mill = { 60, 0, -10 } } }), "out" }, { 0.62, lift, "back" }, { 0.87, J(lift, { Hips = { 8, -70, 0, 0, -0.4 }, Head = { 0, 84, 0 } }) },
			{ 1, whirl(20, 0), "in" }, { 1.3, whirl(130, 5), "lin" }, { 1.6, whirl(250, -5), "lin" }, { 1.9, whirl(370, 5), "lin" }, { 2.2, whirl(490, -5), "lin" }, { 2.5, whirl(610, 5), "lin" }, { 2.76, whirl(720, 0), "out" }, { 2.77, whirl(0, 0), "hold" },
			{ 2.94, slam, "in" }, { 3.1, J(slam, { Hips = { -20, 0, 0, 0, -0.64, -0.2 } }) }, { 3.4, pose({}), "back" },
		}, HOLD), turning(3.4, 9, { { 0, 0, 0, 0, e = "lin" }, { 0.6, 0, 90, 0 }, { 1, 0, 540, 0, e = "in" }, { 2.8, 0, 3420, 0, e = "lin" }, { 3.1, 0, 3580, 0, e = "out" }, { 3.4, 0, 3600, 0 } })),
		faces = { { 0, "angry" }, { 3.2, "open" } }, cues = { { 0.56, "whoosh" }, { 1.3, "whoosh" }, { 1.9, "whoosh" }, { 2.5, "whoosh" }, { 2.92, "land" } },
	})
	Moves.hits(s, {
		low = 1.95, heavy = true, fall = "front", grip = Moves.grip(s, stance, HOLD),
		hurt = { Wheel = { { 0, 0, 0, 0 }, { 0.36, 0, 72, 0, e = "out" } } },
		launch = { Wheel = { { 0, 0, 0, 0 }, { 1, 0, 720, 0, e = "out" } } },
		-- the wheel rolls over his head and spins out
		down = { Wheel = { { 0, 0, 0, 0 }, { 0.6, 0, 200, 0 }, { 1.2, 0, 432, 0, e = "out" } }, Mill = { { 0, 0, 0, 0 }, { 0.5, 0, 0, 0 }, { 0.95, 76, 0, 0, e = "in" } } },
	})
	-- comes down slowly under his own turning sails, then lands with all his weight
	s:clip("spawn", {
		length = 1.6, fade = 0,
		keys = J(Moves.act(s, {
			{ 0, J(whirl(-300, 0), { Root = { 0, -300, 0, 0, 13 }, LegL = { 20, 0, -8 }, LegR = { 6, 0, 8 } }) }, { 0.7, J(whirl(-60, 0), { Root = { 0, -60, 0, 0, 3.4 }, LegL = { 20, 0, -8 }, LegR = { 6, 0, 8 } }), "out" }, { 0.88, J(slam, { Root = { 0, 0, 0 } }), "in" }, { 1.1, J(slam, { Hips = { -20, 0, 0, 0, -0.6, -0.2 } }) }, { 1.55, pose({}), "back" },
		}, HOLD), turning(1.6, 3, { { 0, 0, 0, 0, e = "lin" }, { 0.88, 0, 900, 0, e = "lin" }, { 1.6, 0, 1080, 0, e = "out" } })),
		faces = { { 0, "angry" }, { 1.2, "open" } }, cues = { { 0.1, "whoosh" }, { 0.5, "whoosh" }, { 0.88, "land" } },
	})
	-- lifts the wheel over his head with one arm and lets it fly round
	s:clip("cheer", {
		length = 1.2, loop = true,
		keys = J(Moves.act(s, {
			{ 0, pose({ Hips = { 0, 0, 5, 0, -0.1 }, R = { 1.1, 5.6, -0.7 }, L = { -1.9, 4.2, -0.9 }, hold = { Mill = { 6, 0, 0 } } }) }, { 0.3, pose({ Hips = { 0, 0, 0, 0, -0.34 }, R = { 1.1, 5.1, -0.8 }, L = { -1.9, 3.8, -0.9 }, hold = { Mill = { 0, 0, 6 } } }) },
			{ 0.6, pose({ Hips = { 0, 0, -5, 0, -0.1 }, R = { 1.1, 5.6, -0.7 }, L = { -1.9, 4.2, -0.9 }, hold = { Mill = { -6, 0, 0 } } }) }, { 0.9, pose({ Hips = { 0, 0, 0, 0, -0.34 }, R = { 1.1, 5.1, -0.8 }, L = { -1.9, 3.8, -0.9 }, hold = { Mill = { 0, 0, -6 } } }) },
		}, HOLD), turning(1.2, 2)),
		faces = { { 0, "happy" } }, cues = { { 0.05, "whoosh" }, { 0.65, "whoosh" } },
	})
	Moves.settle(s)

	-- ───── aura: the wheel stirs the air behind him ─────
	s:aura(function(d, t, c)
		local p = c.power
		local wheel = c.bone("Wheel")
		for i = 0, if c.low then 0 else 2 do
			d:ring(wheel * CFrame.new(0, 0.1, 0) * CFrame.Angles(0, math.rad(i * 120), 0), 3.3, 0.09, if i == 0 then PALE else AIR, 0.75 * p, 74)
		end
		for i = 1, if c.low then 3 else 6 do
			local x = (t * 0.55 + i / 6) % 1
			local turn = i * 1.05 + x * 3
			-- flour and dust go round his boots
			d:ball(c.root * CFrame.new(math.cos(turn) * (2 + 0.5 * x), 0.2 + 2.6 * x, math.sin(turn) * (2 + 0.5 * x)), 0.16 * (1 - x) + 0.02, PALE, 0.8 * (1 - x) * p)
		end
		for i = 0, 1 do
			local x = (t * 0.4 + i * 0.5) % 1
			d:ring(c.root * CFrame.new(0, 0.12, 0) * CFrame.Angles(0, t * 1.8 + i * 3, 0), 1.9 + 0.8 * x, 0.14 * (1 - x) + 0.02, AIR, (1 - x) * 0.8 * p, 220)
		end
		d:light(wheel.Position, AIR, 10, 0.2 * p)
	end)
end
