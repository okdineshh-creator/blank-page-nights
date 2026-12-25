--!strict
-- Deadweight, the Adult. Gravity belongs to it: rubble circles round it, the ground sinks under its steps, and what it points at gets
-- heavier or loses all its weight. Arms like anvils with five claws each, shoulder horns, a coat cut open over a red sun, a grin.
-- It never hurries. The right claw is always half raised, as if something hung from it.
-- Drawn 6 studs high to the top of its head, the game makes it as tall as a house.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Devil = require(script.Parent.Parent.Devil)
local Ten = require(script.Parent.Parent.Ten)
local Dead = require(script.Parent.Parent.Ten.Deadweight)
local Ease = Kit.Ease
local cut, bar = Devil.cut, Devil.bar
local MARK = Ten.MARK
local PALE = Color3.fromHex("DADAE3")

local WING: Ten.Wing = {
	name = "Wing", root = { 0.6, 1.5, 0.62 }, wrist = { 1.58, 2.43, 0.35 },
	tips = { { 3.02, 0.46 }, { 3.22, -1.94 }, { 2.19, -4.08 }, { 0.42, -4.98 } }, bulge = { 0.42, 0.46, 0.4, 0.26 }, body = { -1.3, -3.9 },
	cut = 0.17, thick = 0.19, edge = 0.15, hooks = { { 0.63, -0.49 }, { 0.45, -0.74 }, { 0.03, -0.82 }, { -0.05, -0.83 } }, thumb = { 0.42, 0.95, -0.05 }, fold = { 96, 62, 30, 6 },
}

return function(s: Kit.Builder, tier: number?)
	local _ = tier
	Ten.paint(s, { plate = "1B1A1F", frame = "50525D", rim = "92939F" })
	s.info.line = "08080B"
	s.info.title = "Everything Falls Towards It"
	s.info.side = 1.77 -- beside the player it is 14 studs high, in a fight 21

	-- ───── legs: black blocks, a slate cuff at the knee, a shin plate cut like a coffin ─────
	s:bone("Hips", "Root", { 0, 2.85, 0 })
	s:mirror(function(side, L)
		local a, b = "Leg" .. L, "Leg" .. L .. "b"
		s:bone(a, "Hips", { side * 0.58, 0, 0 })
		s:box(a, { 1.1, 1.58, 1.14 }, { 0, -0.76, 0 }, "coal")
		local f = -0.6
		Ten.bolt(s, a, { { side * 0.24, -0.2 }, { side * -0.02, -0.56 }, { side * 0.2, -0.8 }, { side * -0.14, -1.2 } }, 0.12, f, nil, 0.03)
		bar(s, a, { -0.3, -1.44, f }, { 0, -1.2, f }, 0.07, 0.05, "rim", MARK)
		bar(s, a, { 0, -1.2, f }, { 0.3, -1.44, f }, 0.07, 0.05, "rim", MARK)
		s:bone(b, a, { 0, -1.55, 0 })
		s:box(b, { 1.42, 0.2, 1.42 }, { 0, -0.02, 0 }, "frame")
		s:box(b, { 1.12, 1.1, 1.16 }, { 0, -0.62, 0.02 }, "coal")
		s:box(b, { 1.3, 0.16, 1.5 }, { 0, -1.22, -0.06 }, "slate")
		local z = -0.66
		local plate = { { -0.44, -0.12 }, { 0.44, -0.12 }, { 0.6, -0.5 }, { 0.46, -1.16 }, { -0.46, -1.16 }, { -0.6, -0.5 } }
		s:box(b, { 1.0, 1.02, 0.14 }, { 0, -0.63, -0.6 }, "coal", MARK)
		for i, p in plate do
			local q = plate[i % #plate + 1]
			bar(s, b, { p[1], p[2], z }, { q[1], q[2], z }, 0.09, 0.1, "rim", MARK)
		end
		Ten.bolt(s, b, { { side * -0.14, -0.2 }, { side * 0.12, -0.5 }, { side * -0.1, -0.76 }, { side * 0.12, -1.08 } }, 0.11, z - 0.02, nil, 0.03)
	end)
	s:box("Hips", { 2.3, 0.26, 1.3 }, { 0, 0.02, 0 }, "slate")
	Ten.star(s, "Hips", { -0.04, -0.08, -0.72 }, 0.5, "white", 45, nil, 0.64, 0.14, "pale")
	Ten.star(s, "Hips", { -0.04, -0.08, -0.82 }, 0.2, "red", 0, Ten.NEON, 0.34, 0.03)
	-- a chain of three rings
	s:bone("Chain", "Hips", { -0.84, -0.06, -0.7 })
	for i = 0, 2 do
		Ten.link(s, "Chain", 0.27, { if i == 1 then 0.03 else -0.03, -0.12 - i * 0.24, 0 }, "rim", "ink")
	end
	-- the coat: long black points with white ends, two at each side, and a thin tail
	s:mirror(function(side, L)
		local n = "Tail" .. L
		s:bone(n, "Hips", { side * 0.72, 0.16, 0.5 }, { 10, 0, side * 10 })
		cut(s, n, { side * -0.7, 0, 0.08 }, { side * 0.46, 0, 0.08 }, { side * -0.14, -2.3, 0.1 }, 0.12, "ink")
		cut(s, n, { side * 0.66, 0, 0 }, { side * -0.2, -0.1, 0 }, { side * 0.62, -2.5, 0.06 }, 0.12, "ink")
		cut(s, n, { side * 0.62, 0, -0.3 }, { side * 0.62, 0, 0.1 }, { side * 0.74, -1.9, -0.1 }, 0.1, "ink")
		cut(s, n, { side * -0.36, -1.5, 0.05 }, { side * 0.1, -1.36, 0.05 }, { side * -0.13, -2.42, 0.08 }, 0.1, "white")
		cut(s, n, { side * 0.66, -1.5, -0.03 }, { side * 0.3, -1.3, -0.03 }, { side * 0.62, -2.62, 0.04 }, 0.1, "white")
	end)
	s:sway({ "TailL", "TailR" }, { stiff = 26, damp = 5, wind = 7, lift = 18 })
	s:sway({ "Chain" }, { stiff = 30, damp = 3, wind = 2, lift = 0 })
	local rope = s:chain("Rope", "Hips", 5, { 0.2, -0.2, 0.6 }, { 0.12, -0.3, 0.44 }, { 0, 0, 0 })
	for i, n in rope do
		local w = 0.26 - i * 0.032
		bar(s, n, { 0, 0, 0 }, { 0.12, -0.3, 0.44 }, w, w, "slate", { d = if i > 3 then 2 else 1 })
	end
	Ten.thorn(s, rope[#rope], { 0.1, -0.26, 0.4 }, { 0.3, -0.5, 1.1 }, 0.3, { "ash", "pale" })
	s:sway(rope, { stiff = 16, damp = 4, wind = 8, lift = 30 })

	-- ───── the open coat over the red sun ─────
	s:bone("Chest", "Hips", { 0, 0.1, 0 })
	s:box("Chest", { 2.34, 1.9, 1.2 }, { 0, 0.95, 0 }, "ink")
	local z = -0.62
	Ten.zigzag(s, "Chest", 0.06, 1.88, 0.92, 6, z, "skin", "white", 0.07)
	for _, l in { { { 0.7, 0.92 }, { 0.18, 0.76 } }, { { -0.7, 0.92 }, { -0.18, 0.76 } }, { { 0, 0.9 }, { 0, 0.16 } }, { { 0.28, 0.42 }, { -0.28, 0.42 } } } do
		bar(s, "Chest", { l[1][1], l[1][2], z - 0.03 }, { l[2][1], l[2][2], z - 0.03 }, 0.028, 0.02, "fold", { d = 3, shadow = false, line = false })
	end
	Dead.sun(s, "Chest", { 0, 1.14 }, 0.36, z - 0.05, 0.74)
	-- the collar: a white line over the shoulders, black thorns behind the neck
	s:mirror(function(side)
		bar(s, "Chest", { side * 0.5, 1.93, -0.5 }, { side * 1.22, 1.9, -0.44 }, 0.07, 0.07, "white", MARK)
		s:box("Chest", { 0.5, 0.16, 1.1 }, { side * 0.94, 1.9, 0.04 }, "ink")
		for i, p in { { 0.66, 1.7, 0.3, 1.5, 2.62, 0.2, 0.42 }, { 0.8, 1.7, 0.34, 1.96, 2.16, 0.24, 0.36 }, { 0.5, 1.8, 0.4, 1.0, 2.9, 0.5, 0.4 } } do
			Ten.thorn(s, "Chest", { side * p[1], p[2], p[3] }, { side * p[4], p[5], p[6] }, p[7], { "ink", "steel" }, if i > 1 then { d = 2 } else nil)
		end
	end)

	-- ───── arms ─────
	s:mirror(function(side, L)
		local a, b, h = "Arm" .. L, "Arm" .. L .. "b", "Hand" .. L
		s:bone(a, "Chest", { side * 1.66, 1.5, 0 })
		s:box(a, { 1.02, 0.92, 1.06 }, { side * 0.04, 0.0, 0 }, "plate")
		s:box(a, { 0.86, 0.86, 0.9 }, { side * 0.04, -0.72, 0 }, "skin")
		local f = -0.56
		-- the sleeve is torn off in black teeth with a pale edge
		for i = 0, 2 do
			local x = side * 0.04 + (i - 1) * 0.34
			Ten.thorn(s, a, { x, -0.38, f + 0.07 }, { x + side * 0.03, -0.8, f + 0.03 }, 0.36, { "plate" }, MARK, 0.4)
		end
		Ten.scallop(s, a, { side * 0.04 - 0.5, -0.46, f }, { side * 0.04 + 0.5, -0.46, f }, 3, { 0, -0.34, 0 }, 0.07, "rim", nil, nil, 3)
		Ten.scallop(s, a, { side * 0.56, -0.46, 0.5 }, { side * 0.56, -0.46, -0.5 }, 2, { 0, -0.34, 0 }, 0.06, "rim", { d = 2 }, { 1, 0, 0 }, 2)
		Ten.bolt(s, a, { { side * 0.12, 0.36 }, { side * -0.06, 0.1 }, { side * 0.14, -0.06 }, { side * -0.02, -0.4 } }, 0.12, f, nil, 0.03)
		-- three horns stand out of the shoulder
		for _, p in { { 0.06, 0.34, 0.12, 0.84, 2.3, 0.05, 0.64 }, { 0.36, 0.26, -0.12, 1.36, 1.62, -0.26, 0.56 }, { 0.42, 0.3, 0.36, 1.6, 1.12, 0.46, 0.5 } } do
			local foot, tip = Vector3.new(side * p[1], p[2], p[3]), Vector3.new(side * p[4], p[5], p[6])
			local knee = foot:Lerp(tip, 0.42) + Vector3.new(side * 0.17, -0.09, 0)
			Ten.thorn(s, a, { foot.X, foot.Y, foot.Z }, { knee.X + (knee.X - foot.X) * 0.7, knee.Y + (knee.Y - foot.Y) * 0.7, knee.Z }, p[7], { "steel" })
			local low = foot:Lerp(knee, 0.62)
			Ten.thorn(s, a, { low.X, low.Y, low.Z }, { tip.X, tip.Y, tip.Z }, p[7] * 0.76, { "steel", "pale" })
		end
		s:bone(b, a, { side * 0.06, -1.06, 0 })
		s:box(b, { 1.3, 1.24, 1.32 }, { 0, -0.62, 0 }, "plate")
		local g = -0.69
		Ten.scallop(s, b, { -0.64, -0.02, g }, { 0.64, -0.02, g }, 3, { 0, 0.34, 0 }, 0.08, "white", nil, nil, 3)
		Ten.scallop(s, b, { side * 0.67, -0.02, 0.62 }, { side * 0.67, -0.02, -0.62 }, 3, { 0, 0.26, 0 }, 0.07, "white", { d = 2 }, { 1, 0, 0 }, 2)
		s:box(b, { 1.14, 0.3, 1.16 }, { 0, 0.02, 0 }, "skin")
		Ten.bolt(s, b, { { side * -0.3, 0.0 }, { side * 0.02, -0.3 }, { side * -0.2, -0.52 }, { side * 0.26, -0.94 } }, 0.13, g, nil, 0.03)
		-- the slate frame round the wrist, the black palm in it
		s:box(b, { 1.52, 0.26, 1.54 }, { 0, -1.16, 0 }, "frame")
		s:box(b, { 1.6, 0.1, 1.62 }, { 0, -1.28, 0 }, "steel", { d = 2 })
		s:bone(h, b, { 0, -1.3, 0 })
		s:box(h, { 1.24, 0.08, 1.26 }, { 0, -0.03, 0 }, "ink")
		for i = 0, 3 do
			local x = (i - 1.5) * 0.34
			Ten.thorn(s, h, { x, 0.02, -0.44 }, { x * 1.24, -0.9, -0.74 }, 0.36, { "ash", "white" })
		end
		Ten.thorn(s, h, { side * -0.5, 0.02, 0.3 }, { side * -0.8, -0.72, 0.06 }, 0.36, { "ash", "white" })
		if side > 0 then
			Ten.link(s, b, 0.26, { 0.72, -0.5, -0.72 }, "rim", "ink", { d = 2 })
		end
		s:socket(h, h, { 0, -0.5, -0.4 })
	end)

	-- ───── the head, the wings ─────
	s:bone("Neck", "Chest", { 0, 1.84, -0.06 })
	s:bone("Head", "Neck", { 0, 0, 0 })
	Dead.head(Ten.scaled(s, 0.86))
	s:mirror(function(side, L)
		Ten.wing(s, "Chest", side, L, WING)
	end)
	s:socket("Heart", "Chest", { 0, 1.14, -0.9 })

	-- ───── animation ─────
	-- the stance: right claw half raised with its palm to the front, the left one hangs ready, wings open
	local stand: Ten.Pose = {
		Root = { 0, 0, 0 }, Hips = { 0, -4, 0, y = -0.05 }, Chest = { -4, -4, 0 }, Neck = { 2, 6, 0 },
		LegL = { 7, 0, -4 }, LegLb = { -9, 0, 0 }, LegR = { -3, 0, 4 }, LegRb = { -7, 0, 0 },
		ArmL = { 12, 0, -20 }, ArmLb = { 22, 0, 2 }, HandL = { -14, 0, 0 }, ArmR = { 34, 0, 26 }, ArmRb = { 112, 0, -8 }, HandR = { 14, 0, 0 },
		wing = { 1, 0, 4 },
	}
	local breath = { { "Hips", "y", 0.05, 2.2, 0 }, { "Chest", "rx", 1.6, 2.2, 0.1 }, { "Neck", "rx", 1.2, 2.2, 0.3 }, { "ArmL", "rz", 2.4, 2.2, 0.2 }, { "ArmR", "rz", 2.4, 2.2, 0.45 }, { "ArmRb", "rx", 4, 2.2, 0.55 }, { "HandR", "rx", 7, 2.2, 0.7 }, { "HandL", "rx", 6, 2.2, 0.35 } }
	Ten.move(s, "idle", WING, {
		length = 6.6, loop = true,
		poses = {
			{ 0, stand },
			{ 1.9, { Neck = { 0, 16, 5 }, Chest = { -4, 2, 0 }, Hips = { 0, -2, 0, y = -0.05 } } },
			{ 3.4, { Neck = { 2, 10, 2 }, Chest = { -6, -2, 0 }, Hips = { 0, -4, 1, y = -0.08 } } },
			{ 4.9, { Neck = { 4, -14, -5 }, Chest = { -4, -8, 0 }, Hips = { 0, -6, 0, y = -0.05 } } },
			{ 6.6, stand },
		},
		waves = Ten.beat(breath, WING, 4, 2.2),
		faces = { { 0, "open" }, { 2.6, "blink" }, { 2.74, "open" }, { 5.4, "blink" }, { 5.54, "open" } },
	})

	-- out of the black fire: bent over with its mouth open, then up, wings wide, and the claw rises into the stance
	local bent = Ten.on(stand, { Hips = { -22, 0, 0, y = -0.9 }, Chest = { -34, 0, 0 }, Neck = { 26, 0, 0 }, Leg = { 58, 0, 12 }, Legb = { -76, 0, 0 }, Arm = { 40, 0, 42 }, Armb = { 40, 0, 0 }, Hand = { -20, 0, 0 }, wing = { 0.34, -20, -20 } })
	local rise: Ten.Move = {
		length = 1.5, fade = 0.05,
		poses = {
			{ 0, Ten.on(bent, { Hips = { -30, 0, 0, y = -1.3 }, Chest = { -46, 0, 0 }, Neck = { -10, 0, 0 }, Arm = { 60, -30, 10 }, Armb = { 100, 0, 0 }, wing = { 0.12, -34, -34 } }) },
			{ 0.2, bent, "out" },
			{ 0.42, Ten.on(bent, { Hips = { -16, 0, 0, y = -0.7 }, Chest = { -26, 0, 0 }, Neck = { 24, 0, 0 }, wing = { 0.5, -6, -10 } }) },
			{ 0.64, Ten.on(stand, { Hips = { 6, 0, 0, y = 0.06 }, Chest = { 16, 0, 0 }, Neck = { 12, 0, 0 }, Leg = { 0, 0, 14 }, Legb = { -10, 0, 0 }, Arm = { 20, 0, 66 }, Armb = { 40, 0, 0 }, Hand = { -30, 0, 0 }, wing = { 1.1, 20, -14 } }), "out" },
			{ 0.86, Ten.on(stand, { Hips = { 2, 0, 0, y = -0.24 }, Chest = { 2, 0, 0 }, ArmR = { 60, 0, 40 }, ArmRb = { 128, 0, 0 }, wing = { 1.02, -8, 6 } }), "smooth" },
			{ 1.5, stand, "smooth" },
		},
		faces = { { 0, "angry" }, { 0.92, "open" } },
		cues = { { 0.06, "roar" } },
	}
	Ten.move(s, "rise", WING, rise)
	Ten.move(s, "appear", WING, rise)
	-- back into the small one: everything is pulled into its chest
	Ten.move(s, "fold", WING, {
		length = 0.7, hold = true,
		poses = {
			{ 0, stand },
			{ 0.2, Ten.on(stand, { Hips = { 6, 0, 0, y = 0.1 }, Chest = { 14, 0, 0 }, Neck = { 14, 0, 0 }, Arm = { 10, 0, 60 }, wing = { 1.08, 14, -8 } }), "out" },
			{ 0.62, Ten.on(bent, { Hips = { -34, 0, 0, y = -1.5 }, Chest = { -52, 0, 0 }, Neck = { -20, 0, 0 }, Arm = { 70, -34, 4 }, Armb = { 110, 0, 0 }, wing = { 0.05, -40, -40 } }), "in" },
			{ 0.7, Ten.on(bent, { Hips = { -34, 0, 0, y = -1.6 }, Chest = { -54, 0, 0 }, Neck = { -22, 0, 0 }, Arm = { 72, -36, 2 }, Armb = { 112, 0, 0 }, wing = { 0.02, -42, -42 } }) },
		},
		faces = { { 0, "open" }, { 0.3, "blink" } },
	})

	-- the walk: four slow steps. Every one lands with its whole weight
	local STEP = 0.65
	local walk: { { any } } = {}
	for i = 0, 4 do
		local left = i % 2 == 0 -- this foot has just landed
		local w = if left then 1 else -1
		local t = i * STEP
		local down: Ten.Pose = {
			Root = { 0, 0, 0 }, Hips = { -3, w * 9, w * 2, y = -0.24 }, Chest = { -9, w * -15, w * 2.5 }, Neck = { 8, w * 8, w * -3 },
			LegL = { if left then 26 else -24, 0, -5 }, LegLb = { if left then -10 else -14, 0, 0 },
			LegR = { if left then -24 else 26, 0, 5 }, LegRb = { if left then -14 else -10, 0, 0 },
			ArmL = { if left then -20 else 44, 0, -20 }, ArmLb = { if left then 24 else 56, 0, 0 }, HandL = { -10, 0, 0 },
			ArmR = { if left then 44 else -20, 0, 20 }, ArmRb = { if left then 56 else 24, 0, 0 }, HandR = { -10, 0, 0 },
			wing = { 0.96, -6, 8 },
		}
		table.insert(walk, { t, down, "in" })
		if i < 4 then
			local pass: Ten.Pose = {
				Hips = { -2, 0, w * -2, y = 0.12 }, Chest = { -5, 0, w * -2 }, Neck = { 5, 0, 0 },
				LegL = { if left then -2 else 34, 0, -5 }, LegLb = { if left then -4 else -52, 0, 0 },
				LegR = { if left then 34 else -2, 0, 5 }, LegRb = { if left then -52 else -4, 0, 0 },
				wing = { 1.02, 8, 2 },
			}
			table.insert(walk, { t + STEP * 0.52, pass, "out" })
		end
	end
	Ten.move(s, "walk", WING, { length = STEP * 4, loop = true, poses = walk, faces = { { 0, "open" } }, cues = { { 0.02, "step" }, { STEP, "step" }, { STEP * 2, "step" }, { STEP * 3, "step" } } })

	-- the heavy claw: up over the head, a step forward, and down until the claw stands in the ground
	Ten.move(s, "attack", WING, {
		length = 2.1, hit = 0.6, fade = 0.08,
		poses = {
			{ 0, stand },
			{ 0.26, Ten.on(stand, { Hips = { 8, -20, -4, y = 0.02, z = 0.2 }, Chest = { 18, -26, -6 }, Neck = { 0, 34, 0 }, LegL = { 26, 0, -8 }, LegLb = { -24, 0, 0 }, LegR = { -14, 0, 8 }, ArmR = { 168, 0, 16 }, ArmRb = { 46, 0, 0 }, HandR = { -36, 0, 0 }, ArmL = { 74, 0, -10 }, ArmLb = { 30, 0, 0 }, HandL = { 40, 0, 0 }, wing = { 1.08, 22, -10 } }), "out" },
			{ 0.46, Ten.on(stand, { Hips = { 12, -24, -5, y = 0.12, z = 0 }, Chest = { 22, -30, -8 }, Neck = { -4, 40, 0 }, LegL = { 40, 0, -8 }, LegLb = { -30, 0, 0 }, LegR = { -20, 0, 8 }, ArmR = { 182, 0, 14 }, ArmRb = { 58, 0, 0 }, HandR = { -44, 0, 0 }, ArmL = { 66, 0, -14 }, ArmLb = { 34, 0, 0 }, HandL = { 34, 0, 0 }, wing = { 1.1, 30, -14 } }) },
			{ 0.6, Ten.on(stand, { Hips = { -26, 16, 4, y = -0.95, z = -0.9 }, Chest = { -44, 26, 8 }, Neck = { 34, -20, 0 }, LegL = { 70, 0, -10 }, LegLb = { -66, 0, 0 }, LegR = { 0, 0, 10 }, LegRb = { -64, 0, 0 }, ArmR = { 62, 0, -6 }, ArmRb = { 12, 0, 0 }, HandR = { 20, 0, 0 }, ArmL = { -34, 0, -40 }, ArmLb = { 30, 0, 0 }, HandL = { 0, 0, 0 }, wing = { 0.92, -30, 16 } }), "in" },
			{ 0.68, Ten.on(stand, { Hips = { -30, 18, 5, y = -1.12, z = -1.0 }, Chest = { -50, 30, 10 }, Neck = { 40, -24, 0 }, LegL = { 76, 0, -10 }, LegLb = { -72, 0, 0 }, LegR = { 2, 0, 10 }, LegRb = { -72, 0, 0 }, ArmR = { 58, 0, -10 }, ArmRb = { 6, 0, 0 }, HandR = { 28, 0, 0 }, ArmL = { -40, 0, -44 }, ArmLb = { 34, 0, 0 }, wing = { 0.94, -20, 10 } }), "out" },
			{ 1.24, Ten.on(stand, { Hips = { -28, 16, 4, y = -1.05, z = -0.96 }, Chest = { -46, 28, 8 }, Neck = { 42, -20, -4 }, LegL = { 74, 0, -10 }, LegLb = { -70, 0, 0 }, LegR = { 0, 0, 10 }, LegRb = { -68, 0, 0 }, ArmR = { 58, 0, -8 }, ArmRb = { 8, 0, 0 }, HandR = { 26, 0, 0 }, ArmL = { -34, 0, -38 }, ArmLb = { 32, 0, 0 }, wing = { 0.98, 6, 8 } }) },
			{ 2.1, stand, "smooth" },
		},
		waves = { { "Chest", "rz", 0.8, 0.105, 0 } },
		faces = { { 0, "open" }, { 0.34, "angry" }, { 1.3, "open" } },
	})

	-- the gravity crush: both claws take hold of something nobody can see, lift it, and pull it down. Then once more
	local hold = Ten.on(stand, { Hips = { 4, 0, 0, y = -0.1 }, Chest = { 10, 0, 0 }, Neck = { 10, 0, 0 }, Leg = { 8, 0, 15 }, Legb = { -16, 0, 0 }, Arm = { 84, 0, 30 }, Armb = { 84, 0, -16 }, Hand = { 26, 0, 0 }, wing = { 1.08, 20, -8 } })
	local pressed = Ten.on(stand, { Hips = { -30, 0, 0, y = -1.0 }, Chest = { -42, 0, 0 }, Neck = { 46, 0, 0 }, Leg = { 66, 0, 16 }, Legb = { -86, 0, 0 }, Arm = { 46, 0, 22 }, Armb = { 14, 0, 0 }, Hand = { 24, 0, 0 }, wing = { 0.94, -34, 12 } })
	Ten.move(s, "special", WING, {
		length = 4.6, hit = 2.1, fade = 0.12,
		poses = {
			{ 0, stand },
			{ 0.44, Ten.on(stand, { Hips = { 0, 0, 0, y = -0.24 }, Chest = { -14, 0, 0 }, Neck = { 12, 0, 0 }, Leg = { 14, 0, 14 }, Legb = { -26, 0, 0 }, Arm = { 48, 0, 40 }, Armb = { 40, 0, 0 }, Hand = { -40, 0, 0 }, wing = { 0.96, -14, 10 } }), "smooth" },
			{ 1.1, hold, "smooth" },
			{ 1.76, Ten.on(hold, { Hips = { 8, 0, 0, y = 0.06 }, Chest = { 16, 0, 0 }, Neck = { 6, 0, 0 }, Arm = { 116, 0, 26 }, Armb = { 74, 0, -18 }, Hand = { 40, 0, 0 }, wing = { 1.1, 32, -14 } }), "smooth" },
			{ 1.94, Ten.on(hold, { Hips = { 10, 0, 0, y = 0.12 }, Chest = { 20, 0, 0 }, Neck = { 2, 0, 0 }, Arm = { 130, 0, 26 }, Armb = { 70, 0, -20 }, Hand = { 46, 0, 0 }, wing = { 1.12, 38, -16 } }) },
			{ 2.1, pressed, "in" },
			{ 2.2, Ten.on(pressed, { Hips = { -32, 0, 0, y = -1.12 }, Chest = { -46, 0, 0 }, wing = { 0.96, -24, 8 } }), "out" },
			{ 2.62, Ten.on(pressed, { Hips = { -28, 0, 0, y = -0.95 }, Chest = { -38, 0, 0 }, wing = { 0.98, -4, 4 } }) },
			{ 3.02, Ten.on(hold, { Hips = { 6, 0, 0, y = 0.0 }, Chest = { 12, 0, 0 }, Neck = { 8, 0, 0 }, Arm = { 122, 0, 28 }, Armb = { 66, 0, -18 }, Hand = { 40, 0, 0 }, wing = { 1.1, 34, -12 } }), "out" },
			{ 3.2, pressed, "in" },
			{ 3.32, Ten.on(pressed, { Hips = { -34, 0, 0, y = -1.2 }, Chest = { -48, 0, 0 }, wing = { 0.96, -28, 10 } }), "out" },
			{ 3.86, Ten.on(pressed, { Hips = { -28, 0, 0, y = -1.0 }, Chest = { -38, 0, 0 }, wing = { 1, 4, 4 } }) },
			{ 4.6, stand, "smooth" },
		},
		waves = { { "HandL", "rx", 7, 0.23, 0 }, { "HandR", "rx", 7, 0.23, 0.1 } },
		faces = { { 0, "open" }, { 1.0, "angry" }, { 3.9, "open" } },
	})

	-- Dead Centre, as long as its scene: both claws round the hole at its chest, up over its head with it, one claw closes, and then it
	-- laughs in what is left. The times are those of the scene in client/Fx/Ten/deadweight
	local cup = Ten.on(stand, { Hips = { 0, 0, 0, y = -0.08 }, Chest = { 2, 0, 0 }, Neck = { 4, 0, 0 }, Arm = { 58, 0, 26 }, Armb = { 100, 0, -4 }, Hand = { 14, 0, 0 }, wing = { 1.06, 10, -2 } })
	local round = Ten.on(stand, { Hips = { 0, 0, 0, y = -0.1 }, Chest = { 4, 0, 0 }, Neck = { 2, 0, 0 }, Leg = { 6, 0, 13 }, Legb = { -14, 0, 0 }, Arm = { 62, 0, 42 }, Armb = { 58, 0, -46 }, Hand = { 16, 0, 0 }, wing = { 1.08, 14, -4 } })
	local above = Ten.on(stand, { Hips = { 2, 0, 0, y = -0.12 }, Chest = { 12, 0, 0 }, Neck = { 12, 0, 0 }, Leg = { 6, 0, 15 }, Legb = { -14, 0, 0 }, Arm = { 142, 0, 46 }, Armb = { 40, 0, -26 }, Hand = { 24, 0, 0 }, wing = { 0.86, 12, -8 } })
	local fist = Ten.on(stand, { Hips = { 0, 0, 0, y = -0.06 }, Chest = { -2, 10, 0 }, Neck = { 0, -6, 4 }, ArmR = { 66, 0, 46 }, ArmRb = { 112, 0, -4 }, HandR = { -8, 0, 0 }, ArmL = { 26, 0, -44 }, ArmLb = { 40, 0, 0 }, HandL = { -10, 0, 0 }, wing = { 1.04, 4, 2 } })
	local gather = Ten.on(bent, { Hips = { -14, 0, 0, y = -0.6 }, Chest = { -24, 0, 0 }, Neck = { 12, 0, 0 }, Leg = { 42, 0, 12 }, Legb = { -58, 0, 0 }, Arm = { 58, -26, 6 }, Armb = { 104, 0, 0 }, Hand = { 20, 0, 0 }, wing = { 0.16, -40, -14 } })
	local free = Ten.on(stand, { Hips = { 6, 0, 0, y = 0.04 }, Chest = { 20, 0, 0 }, Neck = { 20, 0, 0 }, Leg = { 0, 0, 16 }, Legb = { -12, 0, 0 }, Arm = { 14, 0, 82 }, Armb = { 20, 0, 0 }, Hand = { -34, 0, 0 }, wing = { 0.2, -36, -12 } })
	local dead: { { any } } = {
		{ 0, Ten.on(cup, { ArmR = { 70, 0, 52 }, ArmRb = { 64, 0, 0 }, HandR = { -20, 0, 0 }, ArmL = { 20, 0, -40 }, ArmLb = { 34, 0, 0 }, HandL = { -10, 0, 0 }, Neck = { 8, -4, -4 } }) },
		{ 0.4, cup, "smooth" },
		{ 0.76, Ten.on(cup, { Neck = { 0, 4, 4 }, Chest = { -2, 0, 0 } }) },
		{ 1.14, round, "smooth" },
		{ 1.8, Ten.on(round, { Arm = { 66, 0, 46 }, Chest = { 7, 0, 0 }, Neck = { 0, 4, 3 } }) },
		{ 2.34, Ten.on(round, { Arm = { 74, 0, 50 }, Chest = { 10, 0, 0 }, Neck = { 2, 0, 0 } }) },
		{ 2.62, above, "out" },
		{ 3.2, Ten.on(above, { Hips = { 0, 0, 0, y = -0.36 }, Chest = { 6, 0, 0 }, Neck = { 6, 0, 0 }, Leg = { 16, 0, 16 }, Legb = { -34, 0, 0 }, Arm = { 132, 0, 50 } }), "smooth" },
		{ 4.4, Ten.on(above, { Hips = { 4, 0, 0, y = 0 }, Chest = { 15, 0, 0 }, Neck = { 14, 0, 0 }, Arm = { 150, 0, 44 } }), "smooth" },
		{ 5.8, Ten.on(above, { Hips = { 2, 0, 0, y = -0.2 }, Chest = { 10, 0, 0 }, Neck = { 10, 0, 0 }, Arm = { 142, 0, 48 }, wing = { 0.9, 18, -8 } }), "smooth" },
		{ 7.06, Ten.on(above, { Hips = { 4, 0, 0, y = 0 }, Chest = { 15, 0, 0 }, Arm = { 150, 0, 44 } }), "smooth" },
		{ 7.34, fist, "out" },
		{ 7.58, Ten.on(fist, { Neck = { -2, -8, 6 } }) },
		-- the claw shuts, and with it everything
		{ 7.66, Ten.on(fist, { Chest = { -8, 14, 0 }, Neck = { 2, -10, 7 }, ArmR = { 68, 0, 40 }, ArmRb = { 118, 0, -6 }, HandR = { -42, 0, 0 } }), "out" },
		{ 8.06, Ten.on(fist, { Chest = { -7, 13, 0 }, Neck = { 0, -10, 9 }, ArmR = { 67, 0, 41 }, ArmRb = { 117, 0, -6 }, HandR = { -40, 0, 0 } }) },
		{ 8.3, Ten.on(stand, { Chest = { -8, 0, 0 }, Neck = { 4, 0, 0 }, Arm = { 40, 0, 40 }, Armb = { 58, 0, -10 }, Hand = { 10, 0, 0 }, wing = { 0.9, 0, 0 } }), "smooth" },
		{ 8.54, gather, "in" },
		{ 8.66, free, "out" },
		{ 9.7, Ten.on(free, { Chest = { 16, 0, 0 }, Neck = { 14, 0, 0 }, Arm = { 14, 0, 66 }, Armb = { 26, 0, 0 } }) },
		{ 10.15, Ten.on(free, { Chest = { 14, 0, 0 }, Neck = { 12, 0, 0 }, Arm = { 14, 0, 56 }, Armb = { 32, 0, 0 }, wing = { 1.12, 24, -12 } }), "out" },
	}
	-- the laugh: head and shoulders shake
	local laugh = Ten.on(stand, { Hips = { 4, 0, 0, y = -0.04 }, Chest = { 8, 0, 0 }, Neck = { 12, 0, 0 }, Arm = { 16, 0, 42 }, Armb = { 44, 0, 0 }, Hand = { -16, 0, 0 }, wing = { 1.06, 12, -6 } })
	for i = 0, 10 do
		local up = i % 2 == 0
		table.insert(dead, { 10.5 + i * 0.165, Ten.on(laugh, { Hips = { 4, 0, 0, y = if up then 0.02 else -0.07 }, Chest = { if up then 14 else 5, 0, if i % 4 < 2 then 2 else -2 }, Neck = { if up then 20 else 8, 3, if i % 4 < 2 then 4 else -3 }, Arm = { 16, 0, if up then 46 else 40 } }), "smooth" })
	end
	table.insert(dead, { 12.7, stand, "smooth" })
	table.insert(dead, { 13.4, stand })
	Ten.move(s, "ultimate", WING, {
		length = 13.4, hit = 8.6, fade = 0.1, poses = dead,
		waves = { { "HandL", "rx", 5, 0.21, 0 }, { "HandR", "rx", 3, 0.23, 0.1 }, { "Chest", "rz", 0.5, 0.12, 0 } },
		faces = { { 0, "angry" }, { 0.36, "open" }, { 2.4, "angry" }, { 7.1, "open" }, { 8.5, "blink" }, { 8.62, "angry" }, { 12.35, "open" } },
	})

	-- the roar when it steps out of the forge or meets a boss
	Ten.move(s, "roar", WING, {
		length = 2.2,
		poses = {
			{ 0, stand },
			{ 0.4, Ten.on(stand, { Hips = { -10, 0, 0, y = -0.4 }, Chest = { -24, 0, 0 }, Neck = { -4, 0, 0 }, Leg = { 26, 0, 12 }, Legb = { -44, 0, 0 }, Arm = { 40, -14, 14 }, Armb = { 80, 0, 0 }, wing = { 0.6, -20, -8 } }), "smooth" },
			{ 0.68, Ten.on(stand, { Hips = { 6, 0, 0, y = 0.04 }, Chest = { 20, 0, 0 }, Neck = { 22, 0, 0 }, Leg = { 0, 0, 15 }, Legb = { -12, 0, 0 }, Arm = { 14, 0, 72 }, Armb = { 40, 0, 0 }, Hand = { -34, 0, 0 }, wing = { 1.12, 26, -12 } }), "out" },
			{ 1.5, Ten.on(stand, { Hips = { 4, 0, 0, y = 0 }, Chest = { 15, 0, 0 }, Neck = { 18, 0, 0 }, Leg = { 0, 0, 15 }, Legb = { -12, 0, 0 }, Arm = { 14, 0, 66 }, Armb = { 44, 0, 0 }, Hand = { -30, 0, 0 }, wing = { 1.08, 16, -8 } }) },
			{ 2.2, stand, "smooth" },
		},
		waves = { { "Neck", "rx", 1.6, 0.11, 0 }, { "Chest", "rx", 0.9, 0.13, 0 } },
		faces = { { 0, "open" }, { 0.3, "blink" }, { 0.56, "angry" }, { 1.7, "open" } },
		cues = { { 0.56, "roar" } },
	})
	Ten.move(s, "hurt", WING, {
		length = 0.5,
		poses = {
			{ 0, stand },
			{ 0.09, Ten.on(stand, { Hips = { 8, 10, 4, y = -0.1, z = 0.2 }, Chest = { 16, 16, 6 }, Neck = { 14, -10, 6 }, ArmR = { 50, 0, 44 }, ArmL = { 20, 0, -40 }, wing = { 0.9, 16, 0 } }), "out" },
			{ 0.5, stand, "smooth" },
		},
		faces = { { 0, "blink" }, { 0.2, "angry" } },
	})
	-- even it can become too heavy: it kneels, the claws break through the ground, and it is drawn into itself
	Ten.move(s, "fall", WING, {
		length = 1.6, hold = true,
		poses = {
			{ 0, stand },
			{ 0.3, Ten.on(stand, { Hips = { 10, 0, 6, y = -0.2 }, Chest = { 18, 0, 6 }, Neck = { 24, 0, 6 }, Arm = { 20, 0, 60 }, wing = { 1, 20, 0 } }), "out" },
			{ 0.76, Ten.on(bent, { Hips = { -20, 0, 0, y = -1.5 }, Leg = { 92, 0, 12 }, Legb = { -112, 0, 0 }, Arm = { 58, 0, 20 }, Armb = { 10, 0, 0 }, wing = { 0.8, -30, 10 } }), "in" },
			{ 1.6, Ten.on(bent, { Hips = { -30, 0, 0, y = -1.9 }, Chest = { -50, 0, 0 }, Neck = { -24, 0, 0 }, Leg = { 104, 0, 12 }, Legb = { -122, 0, 0 }, Arm = { 62, 0, 16 }, Armb = { 14, 0, 0 }, wing = { 0.3, -46, 20 } }), "smooth" },
		},
		faces = { { 0, "blink" } }, cues = { { 0.1, "growl" } },
	})
	Ten.move(s, "happy", WING, {
		length = 2.4, loop = true,
		poses = {
			{ 0, Ten.on(stand, { Chest = { 10, 0, 0 }, Neck = { 16, 0, 5 }, Arm = { 26, 0, 46 }, Armb = { 76, 0, 0 }, Hand = { 10, 0, 0 } }) },
			{ 1.2, Ten.on(stand, { Chest = { 14, 0, 0 }, Neck = { 20, 0, -5 }, Arm = { 30, 0, 52 }, Armb = { 84, 0, 0 }, Hand = { 0, 0, 0 } }) },
			{ 2.4, Ten.on(stand, { Chest = { 10, 0, 0 }, Neck = { 16, 0, 5 }, Arm = { 26, 0, 46 }, Armb = { 76, 0, 0 }, Hand = { 10, 0, 0 } }) },
		},
		waves = Ten.beat({ { "Chest", "rx", 2.4, 0.3, 0 }, { "Neck", "rx", 2, 0.3, 0.1 } }, WING, 6, 1.2),
		faces = { { 0, "angry" }, { 1.0, "happy" }, { 1.7, "angry" } },
	})

	-- ───── what floats round it (in the size it is drawn in) ─────
	local function alive(c: any): number
		local now = c.clip("fall")
		return if now then 1 - Ease.at(now, 0.9, 1.4) else 1
	end
	-- how far its fire has grown: small in peace, a wall behind it while it strikes
	local RAGE: { { any } } = { { "attack", 0, 0.2, 1.5, 2.1 }, { "special", 0, 0.3, 3.9, 4.6 }, { "ultimate", 0, 0.4, 8.42, 8.6 }, { "ultimate", 9.75, 10.3, 12.4, 13.3, 0.62 }, { "roar", 0.4, 0.62, 1.5, 2.2 } }
	local function rage(c: any): number
		local most = 0
		for _, row in RAGE do
			local x = c.clip(row[1])
			if x then
				most = math.max(most, Ease.smooth(Ease.at(x, row[2], row[3])) * (1 - Ease.smooth(Ease.at(x, row[4], row[5]))) * (row[6] or 1))
			end
		end
		return most
	end
	s:aura(function(d, t, c)
		local on = c.power * alive(c)
		if on < 0.02 then
			return
		end
		local chest: CFrame = c.bone("Chest")
		local foot = CFrame.new(c.root.Position)
		Dead.fire(d, (chest * CFrame.new(0, 1.0, 0)).Position, t, 1.12, on)
		Ten.wisps(d, foot, t, { n = 5, near = 1.2, far = 3.4, low = 5.4, high = 8.6, size = 0.62, seed = 5, period = 2.6, alpha = on })
		local fury = rage(c)
		Ten.mantle(d, foot.Position, t, 5.6, fury, on * math.min(1, fury * 2))
		local waist = foot * CFrame.Angles(0.05, 0, -0.07)
		-- in the close shots of Dead Centre no stone passes between it and the camera
		local film = c.clip("ultimate")
		-- nor between it and whoever just called it
		local cry = c.clip("roar")
		local front = if film and (film < 2.5 or film > 7 and film < 8.1) then 0 elseif cry then Ease.at(cry, 1.8, 2.2) else nil
		Ten.stones(d, waist, t, { n = 11, near = 4.0, far = 6.0, low = 0.7, high = 3.2, size = 0.7, spin = 0.42, seed = 21, rise = on, front = front })
		Ten.stones(d, waist, -t, { n = 8, near = 3.4, far = 5.6, low = 0.5, high = 5.2, size = 0.3, spin = 0.6, seed = 40, rise = on, front = front })
		d:light((chest * CFrame.new(0, 1.4, -2.6)).Position, PALE, 9, 0.5 * on)
		-- every step sends a ring over the ground
		local x = c.clip("walk")
		if x then
			for i = 0, 3 do
				local own = (x - i * STEP) % (STEP * 4)
				if own < 0.6 then
					local side = if i % 2 == 0 then -1 else 1
					local at = c.root * Vector3.new(side * 0.6, 0.04, -0.9)
					local y = own / 0.6
					d:ring(at, 0.6 + 2.6 * Ease.outCubic(y), 0.1 * (1 - y) + 0.02, Ten.WHITE, (1 - y) * 0.9 * on)
					if own < 0.1 then
						d:emit("dust", at, Vector3.new(1.4, 0.2, 1.4), 0.5, 0.5 * on, Ten.DUST)
					end
				end
			end
		end
	end)
end
