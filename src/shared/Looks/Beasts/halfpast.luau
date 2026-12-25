--!strict
-- Halfpast, the Adult: a gentleman with six arms, a striped waistcoat, a monocle that is a clock and wings of clock hands in front of a
-- great dial. Time does what its hands say: the uppermost right one is always half raised, as if it held the next second back.
-- It never raises its voice. Gears turn beside it, white splinters hang round it, and under its feet lies a ring of light.
-- Drawn 6 studs high to the top of its head, the game makes it as tall as a house.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Devil = require(script.Parent.Parent.Devil)
local Ten = require(script.Parent.Parent.Ten)
local Half = require(script.Parent.Parent.Ten.Halfpast)
local Ease = Kit.Ease
local cut, bar = Devil.cut, Devil.bar
local MARK = Ten.MARK
local PALE = Color3.fromHex("DADAE3")

local FAN: Half.Fan = {
	name = "Wing", root = { 0.25, 1.35, 1.0 }, edge = 0.085, up = 82,
	blades = { { 74, 3.75, 0 }, { 51, 4.45, 1.7 }, { 31, 4.6, 0 }, { 9, 4.45, 1.55 }, { -9, 3.95, 0 }, { -30, 3.3, 1.3 } },
}
local WING = Half.wing(FAN)
local DIAL = 2.9 -- how large the dial behind it is

return function(s: Kit.Builder, tier: number?)
	local _ = tier
	Half.paint(s)
	s.info.line = "08080B"
	s.info.title = "It Is Already Too Late"

	-- ───── legs: striped trousers with a white peak over the knee, a slate plate on the shin ─────
	s:bone("Hips", "Root", { 0, 2.85, 0 })
	s:mirror(function(side, L)
		local a, b = "Leg" .. L, "Leg" .. L .. "b"
		s:bone(a, "Hips", { side * 0.58, 0, 0 })
		s:box(a, { 1.1, 1.58, 1.14 }, { 0, -0.76, 0 }, "trousers")
		local f = -0.6
		cut(s, a, { 0, -1.36, f }, { 0.28, -1.36, f }, { 0, -1.02, f }, 0.04, "vest", MARK)
		cut(s, a, { 0, -1.36, f }, { -0.28, -1.36, f }, { 0, -1.02, f }, 0.04, "vest", MARK)
		bar(s, a, { -0.32, -1.38, f - 0.02 }, { 0, -0.98, f - 0.02 }, 0.075, 0.06, "white", MARK)
		bar(s, a, { 0, -0.98, f - 0.02 }, { 0.32, -1.38, f - 0.02 }, 0.075, 0.06, "white", MARK)
		s:bone(b, a, { 0, -1.55, 0 })
		s:box(b, { 1.16, 0.14, 1.2 }, { 0, -0.03, 0 }, "ink")
		s:box(b, { 1.12, 1.0, 1.16 }, { 0, -0.56, 0.02 }, "trousers")
		s:box(b, { 1.2, 0.3, 1.46 }, { 0, -1.15, -0.08 }, "ink")
		local z = -0.6
		local plate = { { -0.46, -0.16 }, { 0.46, -0.16 }, { 0.4, -0.72 }, { 0, -0.92 }, { -0.4, -0.72 } }
		s:box(b, { 0.84, 0.56, 0.06 }, { 0, -0.44, z }, "vest", MARK)
		cut(s, b, { 0, -0.72, z }, { 0.4, -0.72, z }, { 0, -0.9, z }, 0.06, "vest", MARK)
		cut(s, b, { 0, -0.72, z }, { -0.4, -0.72, z }, { 0, -0.9, z }, 0.06, "vest", MARK)
		for i, p in plate do
			local q = plate[i % #plate + 1]
			bar(s, b, { p[1], p[2], z - 0.03 }, { q[1], q[2], z - 0.03 }, 0.075, 0.07, "white", MARK)
		end
		-- the white seam over the shoe
		Devil.line(s, b, { { -0.6, -0.84, z - 0.02 }, { -0.34, -1.02, z - 0.02 }, { 0.34, -1.02, z - 0.02 }, { 0.6, -0.84, z - 0.02 } }, 0.075, 0.075, 0.07, "white", MARK)
		bar(s, b, { side * 0.6, -0.84, z }, { side * 0.6, -0.84, 0.6 }, 0.07, 0.06, "white", { d = 2, shadow = false, line = false }, { 1, 0, 0 })
	end)
	s:box("Hips", { 2.3, 0.24, 1.24 }, { 0, 0.02, 0 }, "ink")
	-- the coat: two long tails behind, black with a grey seam
	s:mirror(function(side, L)
		local n = "Tail" .. L
		s:bone(n, "Hips", { side * 0.74, 0.2, 0.52 }, { 10, 0, side * 10 })
		cut(s, n, { side * -0.6, 0, 0.06 }, { side * 0.5, 0, 0.06 }, { side * -0.06, -2.1, 0.1 }, 0.12, "ink")
		cut(s, n, { side * 0.7, 0, 0 }, { side * -0.3, 0, 0 }, { side * 0.6, -2.4, 0.06 }, 0.12, "ink")
		cut(s, n, { side * 0.66, 0, -0.34 }, { side * 0.66, 0, 0.1 }, { side * 0.74, -1.9, -0.1 }, 0.1, "ink")
		bar(s, n, { side * 0.72, 0, 0 }, { side * 0.61, -2.42, 0.06 }, 0.07, 0.14, "rim", MARK)
		bar(s, n, { side * 0.61, -2.42, 0.06 }, { side * 0.16, -1.1, 0.03 }, 0.07, 0.13, "rim", { d = 2, shadow = false, line = false })
	end)
	s:sway({ "TailL", "TailR" }, { stiff = 26, damp = 5, wind = 7, lift = 18 })

	-- ───── the coat and the dial ─────
	s:bone("Chest", "Hips", { 0, 0.1, 0 })
	s:box("Chest", { 2.34, 1.9, 1.2 }, { 0, 0.95, 0 }, "ink")
	Half.vest(s, "Chest", 1, 1, -0.61)
	bar(s, "Chest", { -1.17, 1.92, -0.56 }, { 1.17, 1.92, -0.56 }, 0.05, 0.05, "white", MARK)
	s:bone("Dial", "Chest", { 0, 1.18, 1.35 })
	Half.dial(s, "Dial", DIAL, 18)

	-- ───── six arms: the uppermost right one has the claws, the uppermost left one carries a small dial ─────
	s:mirror(function(side, L)
		Half.arm(s, side, "Arm" .. L, "Arm" .. L .. "b", "Hand" .. L, "Chest", { side * 1.6, 1.46, -0.05 }, 1, if side > 0 then "claw" else "glove")
		Half.arm(s, side, "Mid" .. L, "Mid" .. L .. "b", "Mid" .. L .. "h", "Chest", { side * 1.4, 0.95, 0.2 }, 0.72, "glove", { 1.2, 1.2 })
		Half.arm(s, side, "Low" .. L, "Low" .. L .. "b", "Low" .. L .. "h", "Chest", { side * 1.3, 0.5, 0.42 }, 0.72, "talon", { 1.2, 1.2 })
		-- clock hands stand out of its cuffs
		Half.pin(s, "Arm" .. L .. "b", { side * 0.6, -0.9, -0.2 }, { side * 0.86, 1.2, -0.3 }, 0.26)
		Half.pin(s, "Mid" .. L .. "h", { side * 0.16, -0.36, -0.36 }, { side * 0.74, 0.46, -0.46 }, 0.2)
	end)
	Ten.disc(s, "ArmLb", 1.04, { 0, 0.02, -0.6 }, "frame", { shadow = false }, 0.12)
	Ten.disc(s, "ArmLb", 0.84, { 0, 0.02, -0.64 }, "white", MARK, 0.12)
	for i = 0, 5 do
		local a = math.rad(i * 60)
		local x, y = math.cos(a), math.sin(a)
		bar(s, "ArmLb", { x * 0.31, 0.02 + y * 0.31, -0.705 }, { x * 0.39, 0.02 + y * 0.39, -0.705 }, 0.04, 0.02, "ink", { d = 2, shadow = false, line = false })
	end
	bar(s, "ArmLb", { 0, 0.02, -0.71 }, { 0.1, 0.24, -0.71 }, 0.05, 0.02, "ink", MARK)

	-- ───── the head, the wings ─────
	s:bone("Neck", "Chest", { 0, 1.84, -0.06 })
	s:bone("Head", "Neck", { 0, 0, 0 })
	Half.head(Ten.scaled(s, 0.86))
	s:mirror(function(side, L)
		Half.fan(s, "Chest", side, L, FAN)
	end)
	s:socket("Heart", "Chest", { 0, 1.14, -0.9 })

	-- ───── animation ─────
	local stand: Ten.Pose = {
		Root = { 0, 0, 0 }, Hips = { 0, -4, 0, y = -0.05 }, Chest = { -2, -4, 0 }, Neck = { 2, 6, 0 },
		LegL = { 6, 0, -4 }, LegLb = { -8, 0, 0 }, LegR = { -3, 0, 4 }, LegRb = { -6, 0, 0 },
		ArmR = { 30, 0, 32 }, ArmRb = { 108, 0, -6 }, HandR = { -14, 0, 0 },
		ArmL = { 12, 0, -62 }, ArmLb = { 46, 0, 34 }, HandL = { 0, 0, 0 },
		MidR = { 10, 0, 26 }, MidRb = { 52, 0, -24 }, MidRh = { 0, 0, 0 },
		MidL = { 14, 0, -52 }, MidLb = { 26, 0, 88 }, MidLh = { 0, 0, 0 },
		LowR = { -14, 0, 46 }, LowRb = { 20, 0, -30 }, LowRh = { 0, 0, 0 },
		LowL = { 6, 0, -58 }, LowLb = { 20, 0, 34 }, LowLh = { 0, 0, 0 },
		wing = { 1, 0, 4 },
	}
	-- six arms at once, each by where it points (see Ten.aim): thrown up on both sides, and all hands in one clap before its chest
	local RAISE = { Arm = { { 0.9, 0.05, 0.25 }, { -0.12, 0.95, 0.25 }, { -16, 0, 0 } }, Mid = { { 0.95, -0.2, 0.2 }, { 0.3, 0.85, 0.35 }, { 0, 0, 0 } }, Low = { { 0.85, -0.5, 0.1 }, { 0.75, 0.4, 0.5 }, { 0, 0, 0 } } }
	local CLAP = { Arm = { { 0, -0.12, 0.98 }, { -0.88, 0.24, 0.4 }, { 8, 0, 0 } }, Mid = { { 0.02, -0.3, 0.95 }, { -0.92, 0.1, 0.36 }, { 0, 0, 0 } }, Low = { { 0.05, -0.4, 0.9 }, { -0.92, 0.06, 0.36 }, { 0, 0, 0 } } }
	-- and all of them behind it, for the way through time that nobody else sees
	local TRAIL = { Arm = { { 0.55, -0.62, -0.55 }, { 0.3, -0.5, -0.8 }, { -14, 0, 0 } }, Mid = { { 0.62, -0.55, -0.5 }, { 0.4, -0.35, -0.85 }, { 0, 0, 0 } }, Low = { { 0.6, -0.7, -0.35 }, { 0.4, -0.5, -0.75 }, { 0, 0, 0 } } }

	-- its hands never rest all at once: every one goes on counting for itself
	local function count(k: number): { any }
		return {
			{ "Hips", "y", 0.04 * k, 2.4, 0 }, { "Chest", "rx", 1.2 * k, 2.4, 0.1 }, { "Neck", "rx", 1 * k, 2.4, 0.3 },
			{ "ArmRb", "rx", 4 * k, 2.4, 0.15 }, { "HandR", "rx", 7 * k, 2.4, 0.35 }, { "ArmL", "rz", 3 * k, 2.4, 0.5 }, { "ArmLb", "rx", 5 * k, 2.4, 0.65 },
			{ "MidL", "rx", 6 * k, 3.6, 0.1 }, { "MidLb", "rz", 7 * k, 3.6, 0.3 }, { "MidR", "rx", 6 * k, 3.6, 0.55 }, { "MidRb", "rx", 7 * k, 3.6, 0.75 },
			{ "LowL", "rz", 4 * k, 2.4, 0.8 }, { "LowR", "rz", 4 * k, 2.4, 0.25 }, { "LowLh", "rx", 9 * k, 3.6, 0.5 }, { "LowRh", "rx", 9 * k, 3.6, 0 },
		}
	end
	Ten.move(s, "idle", WING, {
		length = 7.2, loop = true,
		poses = {
			{ 0, stand },
			{ 1.7, Ten.on(stand, { Hips = { 0, -2, 0, y = -0.05 }, Chest = { -2, 2, 0 }, Neck = { 0, 14, 4 }, ArmR = { 36, 0, 26 }, ArmRb = { 116, 0, -8 } }) },
			{ 3.5, Ten.on(stand, { Hips = { 0, -5, 1, y = -0.07 }, Chest = { -4, -8, 0 }, Neck = { 6, -2, -3 }, ArmR = { 44, 0, 24 }, ArmRb = { 100, 0, -10 }, HandR = { -24, 0, 0 }, ArmL = { 20, 0, -52 } }) },
			{ 5.4, Ten.on(stand, { Hips = { 0, -4, -1, y = -0.05 }, Chest = { -2, -10, 0 }, Neck = { 2, -14, -5 }, ArmR = { 26, 0, 36 }, MidL = { 24, 0, -44 } }) },
			{ 7.2, stand },
		},
		waves = Ten.beat(count(1), WING, 1.6, 2.4),
		faces = { { 0, "open" }, { 2.5, "blink" }, { 2.62, "open" }, { 5.9, "blink" }, { 6.02, "open" } },
	})

	-- out of the black fire: folded up like a watch, then six arms at once, and it lowers them one after the other
	local shut = Ten.aim(Ten.on(stand, { Hips = { -20, 0, 0, y = -0.9 }, Chest = { -34, 0, 0 }, Neck = { -10, 0, 0 }, Leg = { 56, 0, 8 }, Legb = { -78, 0, 0 }, wing = { 0, 0, 0 } }),
		{ Arm = { { 0.1, -0.7, 0.7 }, { -0.75, 0.5, 0.4 }, { 0, 0, 0 } }, Mid = { { 0.2, -0.75, 0.6 }, { -0.8, 0.2, 0.5 }, { 0, 0, 0 } }, Low = { { 0.25, -0.85, 0.45 }, { -0.7, -0.1, 0.7 }, { 0, 0, 0 } } })
	local high = Ten.aim(Ten.on(stand, { Hips = { 2, 0, 0, y = 0 }, Chest = { 8, 0, 0 }, Neck = { 6, 0, 0 }, Leg = { 0, 0, 8 }, Legb = { -8, 0, 0 }, wing = { 1.04, 8, -4 } }), RAISE)
	local rise: Ten.Move = {
		length = 1.5, fade = 0.05,
		poses = {
			{ 0, Ten.on(shut, { Hips = { -30, 0, 0, y = -1.3 }, Chest = { -46, 0, 0 } }) },
			{ 0.16, Ten.on(high, { Hips = { -4, 0, 0, y = -0.5 }, Chest = { -4, 0, 0 }, Leg = { 30, 0, 9 }, Legb = { -44, 0, 0 }, wing = { 0.1, 0, 0 } }), "out" },
			{ 0.4, Ten.on(high, { wing = { 0.7, 10, -8 } }), "out" },
			{ 0.72, Ten.on(stand, { ArmL = { 24, 0, -70 }, ArmLb = { 80, 0, 20 }, MidL = { 30, 0, -66 }, wing = { 1.08, 8, -4 } }), "smooth" },
			{ 1.5, stand, "smooth" },
		},
		faces = { { 0, "blink" }, { 0.14, "open" } },
		cues = { { 0.06, "roar" } },
	}
	Ten.move(s, "rise", WING, rise)
	Ten.move(s, "appear", WING, rise)
	-- back into the small one: arms and blades close over it
	Ten.move(s, "fold", WING, {
		length = 0.7, hold = true,
		poses = {
			{ 0, stand },
			{ 0.22, Ten.on(high, { wing = { 1.06, 10, -6 } }), "out" },
			{ 0.62, Ten.on(shut, { Hips = { -32, 0, 0, y = -1.5 }, Chest = { -50, 0, 0 }, Neck = { -20, 0, 0 } }), "in" },
			{ 0.7, Ten.on(shut, { Hips = { -33, 0, 0, y = -1.6 }, Chest = { -52, 0, 0 }, Neck = { -22, 0, 0 } }) },
		},
		faces = { { 0, "open" }, { 0.3, "blink" } },
	})

	-- the walk: as steady as a pendulum. The raised hand stays where it is, whatever the feet do
	local STEP = 0.6
	local walk: { { any } } = {}
	for i = 0, 4 do
		local left = i % 2 == 0 -- this foot has just landed
		local w = if left then 1 else -1
		local t = i * STEP
		local way = if left then { { 0.75, -0.6, -0.15 }, { 0.35, -0.45, 0.8 }, { 0, 0, 0 } } else { { 0.7, -0.45, 0.5 }, { 0.3, 0.45, 0.85 }, { -8, 0, 0 } }
		local down = Ten.aim(Ten.on(stand, {
			Hips = { -2, w * 7, w * 1.6, y = -0.2 }, Chest = { -5, w * -10, w * 2 }, Neck = { 5, w * 5, w * -2.5 },
			LegL = { if left then 25 else -23, 0, -4 }, LegLb = { if left then -9 else -14, 0, 0 },
			LegR = { if left then -23 else 25, 0, 4 }, LegRb = { if left then -14 else -9, 0, 0 },
			ArmR = { 32, 0, 32 - w * 3 }, ArmRb = { 108 + w * 5, 0, -6 }, MidR = { if left then 26 else 0, 0, 28 }, MidL = { if left then 0 else 30, 0, -50 }, LowR = { if left then 2 else -20, 0, 44 }, LowL = { if left then -8 else 18, 0, -54 },
			wing = { 0.97, -4, 6 },
		}), { ArmL = way })
		table.insert(walk, { t, down, "in" })
		if i < 4 then
			table.insert(walk, { t + STEP * 0.52, {
				Hips = { -1, 0, w * -1.4, y = 0.1 }, Chest = { -3, 0, w * -1.6 }, Neck = { 3, 0, 0 },
				LegL = { if left then -2 else 32, 0, -4 }, LegLb = { if left then -4 else -50, 0, 0 },
				LegR = { if left then 32 else -2, 0, 4 }, LegRb = { if left then -50 else -4, 0, 0 },
				wing = { 1.02, 5, 2 },
			}, "out" })
		end
	end
	Ten.move(s, "walk", WING, { length = STEP * 4, loop = true, poses = walk, faces = { { 0, "open" } }, cues = { { 0.02, "step" }, { STEP, "step" }, { STEP * 2, "step" }, { STEP * 3, "step" } } })

	-- the clock hand: it takes it out of the dial at its left elbow, runs it through them, and lets the time in there burst. Two blows, the
	-- first at 0.5, the second 0.7 later (Content/Ten/halfpast)
	local turned = Ten.on(stand, { LegL = { 14, 0, -6 }, LegLb = { -20, 0, 0 }, LegR = { -10, 0, 6 }, LegRb = { -14, 0, 0 } })
	local wait = Ten.aim(Ten.on(turned, { Hips = { 0, -10, 0, y = -0.1 }, Chest = { 2, -12, 0 }, Neck = { 4, 18, 0 }, wing = { 0.05, 0, 0 } }), { ArmR = { { 0.72, -0.35, 0.35 }, { -0.05, 0.96, 0.25 }, { -14, 0, 0 } } })
	Ten.move(s, "attack", WING, {
		length = 2.3, hit = 0.5, fade = 0.08,
		poses = {
			{ 0, stand },
			{ 0.17, Ten.aim(Ten.on(turned, { Hips = { -6, 0, 0, y = -0.26 }, Chest = { -14, 8, 0 }, Neck = { -2, -4, 0 }, wing = { 0, 0, 0 } }),
				{ ArmL = { { 0.3, -0.6, 0.74 }, { -0.6, 0.6, 0.5 }, { 0, 0, 0 } }, ArmR = { { 0.1, -0.55, 0.83 }, { -0.88, 0.1, 0.45 }, { 0, 0, 0 } }, Mid = { { 0.7, -0.6, 0.35 }, { -0.1, 0.1, 0.98 }, { 0, 0, 0 } }, Low = { { 0.75, -0.65, 0 }, { 0.1, -0.2, 0.95 }, { 0, 0, 0 } } }), "out" },
			{ 0.38, Ten.aim(Ten.on(turned, { Hips = { -2, -18, 0, y = -0.3, z = 0.35 }, Chest = { -4, -30, 0 }, Neck = { 0, 40, 0 }, LegL = { 30, 0, -6 }, LegLb = { -28, 0, 0 }, LegR = { -16, 0, 8 }, wing = { 0, -4, 0 } }),
				{ ArmL = { { 0.5, -0.45, 0.7 }, { 0.05, 0.35, 0.93 }, { 0, 0, 0 } }, ArmR = { { 0.62, -0.32, -0.7 }, { -0.1, 0.12, 0.98 }, { 0, 0, 0 } }, Mid = { { 0.8, -0.5, 0.2 }, { 0.1, 0.2, 0.95 }, { 0, 0, 0 } }, Low = { { 0.8, -0.6, -0.1 }, { 0.3, -0.1, 0.9 }, { 0, 0, 0 } } }) },
			{ 0.5, Ten.aim(Ten.on(turned, { Hips = { -8, 18, 0, y = -0.5, z = -0.8 }, Chest = { -10, 32, 0 }, Neck = { 10, -40, 0 }, LegL = { 6, 0, -8 }, LegLb = { -44, 0, 0 }, LegR = { 44, 0, 6 }, LegRb = { -46, 0, 0 }, wing = { 1.06, 4, -8 } }),
				{ ArmL = { { 0.82, -0.2, -0.5 }, { 0.6, 0.35, -0.7 }, { 0, 0, 0 } }, ArmR = { { 0.1, -0.02, 0.99 }, { -0.04, 0.02, 1 }, { 0, 0, 0 } }, Mid = { { 0.92, -0.2, 0.1 }, { 0.7, 0.55, 0.4 }, { 0, 0, 0 } }, Low = { { 0.85, -0.5, -0.1 }, { 0.8, 0.1, 0.5 }, { 0, 0, 0 } } }), "in" },
			{ 0.6, Ten.aim(Ten.on(turned, { Hips = { -9, 20, 0, y = -0.58, z = -0.95 }, Chest = { -12, 36, 0 }, Neck = { 12, -44, 0 }, LegL = { 4, 0, -8 }, LegLb = { -48, 0, 0 }, LegR = { 48, 0, 6 }, LegRb = { -50, 0, 0 }, wing = { 1.08, 8, -10 } }),
				{ ArmL = { { 0.82, -0.2, -0.5 }, { 0.6, 0.35, -0.7 }, { 0, 0, 0 } }, ArmR = { { 0.1, -0.02, 0.99 }, { -0.04, 0.02, 1 }, { 0, 0, 0 } }, Mid = { { 0.92, -0.2, 0.1 }, { 0.7, 0.55, 0.4 }, { 0, 0, 0 } }, Low = { { 0.85, -0.5, -0.1 }, { 0.8, 0.1, 0.5 }, { 0, 0, 0 } } }), "out" },
			-- it draws the hand out again and looks at what stands still there
			{ 0.92, Ten.aim(wait, { ArmR = { { 0.72, 0.1, -0.6 }, { -0.25, 0.7, 0.66 }, { 0, 0, 0 } } }), "smooth" },
			{ 1.1, wait, "smooth" },
			-- a snap of its fingers
			{ 1.2, Ten.aim(Ten.on(wait, { Hips = { -2, -6, 0, y = -0.22 }, Chest = { -7, -2, 0 }, Neck = { 6, 8, 3 } }), { ArmR = { { 0.62, -0.35, 0.6 }, { -0.1, 0.72, 0.68 }, { 34, 0, 0 } } }), "in" },
			{ 1.32, Ten.on(wait, { Hips = { 0, -6, 0, y = -0.12 }, Chest = { 0, -4, 0 }, Neck = { 2, 10, 4 }, wing = { 0.3, 0, 0 } }), "out" },
			{ 1.72, Ten.on(stand, { wing = { 1.05, 5, -4 } }), "smooth" },
			{ 2.3, stand, "smooth" },
		},
		waves = { { "MidL", "rx", 4, 0.46, 0 }, { "MidR", "rx", 4, 0.46, 0.3 } },
		faces = { { 0, "open" }, { 0.34, "angry" }, { 0.8, "open" }, { 1.02, "blink" }, { 1.24, "angry" }, { 1.5, "open" } },
	})

	-- six arms stop the time: they rise, they clap, and while nothing moves it walks through them. FREEZE and WALK are the times of the
	-- same things in client/Fx/Ten/halfpast. With its back to them it lets go, and everything happens at once
	local clap = Ten.aim(Ten.on(stand, { Hips = { -3, 0, 0, y = -0.26 }, Chest = { -8, 0, 0 }, Neck = { 6, 0, 0 }, Leg = { 14, 0, 9 }, Legb = { -26, 0, 0 }, wing = { 1, -4, 4 } }), CLAP)
	local pass = Ten.aim(Ten.on(stand, { Hips = { -13, 0, 0, y = 0.1 }, Chest = { -8, 0, 0 }, Neck = { 14, 0, 0 }, LegL = { -8, 0, -3 }, LegLb = { -14, 0, 0 }, LegR = { 10, 0, 3 }, LegRb = { -24, 0, 0 }, wing = { 0.34, -4, 26 } }), TRAIL)
	local done = Ten.on(stand, { Hips = { 0, -4, 0, y = 0 }, Chest = { 4, -2, 0 }, Neck = { -5, 4, 6 }, ArmR = { 24, 0, 48 }, ArmRb = { 118, 0, 18 } })
	Ten.move(s, "special", WING, {
		length = 4.5, hit = 2.8, fade = 0.12,
		poses = {
			{ 0, stand },
			{ 0.3, Ten.aim(Ten.on(stand, { Hips = { -2, 0, 0, y = -0.18 }, Chest = { -6, 0, 0 }, Neck = { 6, 0, 0 }, wing = { 0.96, -6, 4 } }), { Arm = { { 0.8, -0.55, 0.2 }, { 0.4, 0.2, 0.9 }, { 0, 0, 0 } }, Mid = { { 0.85, -0.5, 0.1 }, { 0.6, 0.1, 0.8 }, { 0, 0, 0 } }, Low = { { 0.8, -0.6, 0 }, { 0.6, -0.1, 0.75 }, { 0, 0, 0 } } }), "smooth" },
			{ 0.9, high, "smooth" },
			{ 1.0, Ten.on(high, { Hips = { 5, 0, 0, y = 0.08 }, Chest = { 14, 0, 0 }, Neck = { 4, 0, 0 }, wing = { 1.08, 14, -8 } }) },
			{ 1.1, clap, "in" },
			{ 1.54, Ten.on(clap, { Hips = { -2, 0, 0, y = -0.2 }, Neck = { 4, 0, 2 } }) },
			{ 1.72, pass, "smooth" },
			{ 2.2, Ten.on(pass, { LegL = { 10, 0, -3 }, LegLb = { -24, 0, 0 }, LegR = { -8, 0, 3 }, LegRb = { -14, 0, 0 } }) },
			{ 2.42, done, "smooth" },
			{ 2.7, Ten.on(done, { Neck = { -6, 4, 8 }, HandR = { -26, 0, 0 } }) },
			{ 2.8, Ten.on(done, { Hips = { 0, -4, 0, y = -0.08 }, Chest = { 0, 0, 0 }, Neck = { -2, 2, 6 }, ArmR = { 34, 0, 44 }, ArmRb = { 96, 0, 10 }, HandR = { 34, 0, 0 } }), "in" },
			{ 3.02, Ten.on(done, { Neck = { 0, 6, 5 } }), "out" },
			{ 3.7, Ten.on(done, { Neck = { 4, 10, 4 }, wing = { 1.04, 4, -2 } }) },
			{ 4.5, stand, "smooth" },
		},
		faces = { { 0, "open" }, { 0.96, "angry" }, { 1.6, "open" }, { 2.3, "blink" }, { 3.1, "open" }, { 3.3, "happy" }, { 3.9, "open" } },
	})

	-- The long minute, as long as its scene in client/Fx/Ten/halfpast: a small clock over its hand, crushed; the great one; the clap; a walk
	-- through the second that does not end; a look, eyes closed; and time goes on
	local palm = Ten.aim(stand, { ArmR = { { 0.72, -0.6, 0.32 }, { 0.12, 0.9, 0.42 }, { -24, 0, 0 } } })
	local fist = Ten.aim(stand, { ArmR = { { 0.7, -0.6, 0.38 }, { 0.02, 0.92, 0.38 }, { 30, 0, 0 } } })
	local face = Ten.aim(Ten.on(stand, { Hips = { 0, 0, 0, y = -0.02 }, Chest = { 0, 0, 0 }, Neck = { 0, 0, 0 } }), { ArmR = { { 0.9, -0.2, 0.36 }, { -0.1, 0.5, 0.86 }, { 6, 0, 0 } }, ArmL = { { 0.86, -0.42, 0.1 }, { 0.5, 0.5, 0.7 }, { 0, 0, 0 } } })
	local gather = Ten.aim(Ten.on(stand, { Hips = { -10, 0, 0, y = -0.5 }, Chest = { -18, 0, 0 }, Neck = { 6, 0, 0 }, Leg = { 32, 0, 10 }, Legb = { -48, 0, 0 }, wing = { 0.5, -10, 0 } }), CLAP)
	Ten.move(s, "ultimate", WING, {
		length = 11.4, hit = 7.6, fade = 0.1,
		poses = {
			{ 0, palm },
			{ 0.5, Ten.on(palm, { Chest = { -1, -8, 0 }, Neck = { 0, 14, 3 } }) },
			{ 1.3, Ten.on(palm, { Chest = { -4, -4, 0 }, Neck = { 4, 10, -4 } }) },
			{ 1.42, Ten.on(palm, { Chest = { 0, -6, 0 }, Neck = { 6, 12, -5 }, HandR = { -34, 0, 0 } }) },
			-- the small clock breaks in its hand
			{ 1.5, Ten.on(fist, { Hips = { -2, 0, 2, y = -0.1 }, Chest = { -8, 4, 0 }, Neck = { 0, 8, -8 }, wing = { 1.05, 6, -4 } }), "in" },
			{ 1.7, Ten.on(fist, { Chest = { -4, 0, 0 }, Neck = { 2, 4, -4 } }), "out" },
			{ 2.2, stand, "smooth" },
			{ 2.9, Ten.on(stand, { Neck = { 6, 0, 0 } }) },
			{ 3.5, high, "smooth" },
			{ 3.6, Ten.on(high, { Hips = { 5, 0, 0, y = 0.08 }, Chest = { 14, 0, 0 }, wing = { 1.08, 14, -8 } }) },
			{ 3.7, clap, "in" },
			{ 4.36, clap },
			-- from place to place, and nobody sees it
			{ 4.46, pass, "smooth" },
			{ 4.6, Ten.on(stand, { Hips = { -4, 14, 4, y = -0.1 }, Chest = { -8, 10, 4 }, Neck = { 0, -14, 6 }, wing = { 0.8, 0, 8 } }), "out" },
			{ 4.78, pass, "smooth" },
			{ 5.1, Ten.on(pass, { Hips = { -15, 0, 4, y = 0.12 } }) },
			{ 5.24, Ten.on(stand, { Hips = { 0, -20, 0, y = 0 }, Chest = { 0, -12, 0 }, Neck = { 4, 24, 0 } }), "out" },
			{ 5.42, pass, "smooth" },
			{ 5.56, Ten.on(stand, { Hips = { -6, 0, -3, y = -0.1 }, Chest = { -14, 0, 0 }, Neck = { -4, 0, 0 }, wing = { 0.9, 0, 6 } }), "out" },
			{ 5.86, Ten.on(stand, { Hips = { -6, 4, -3, y = -0.1 }, Chest = { -16, 4, 0 }, Neck = { -6, 0, 0 }, wing = { 0.94, 0, 6 } }) },
			{ 5.96, pass, "smooth" },
			{ 6.08, Ten.on(stand, { Hips = { 0, 20, 0, y = 0 }, Chest = { 0, 10, 0 }, Neck = { 2, -22, -4 }, wing = { 0.7, 0, 0 } }), "out" },
			{ 6.44, Ten.on(stand, { Hips = { 0, 16, 0, y = 0 }, Chest = { 0, 8, 0 }, Neck = { 2, -18, -6 }, wing = { 0.74, 0, 0 } }) },
			{ 6.6, face, "smooth" },
			{ 7.0, Ten.on(face, { Neck = { 0, 4, 0 }, Chest = { -1, 2, 0 } }) },
			{ 7.3, Ten.on(face, { Neck = { -2, 2, 6 }, Chest = { 2, 0, 0 } }) },
			{ 7.52, Ten.aim(Ten.on(face, { Neck = { -3, 0, 13 }, Chest = { 3, -2, 1 } }), { ArmR = { { 0.88, -0.24, 0.4 }, { -0.12, 0.62, 0.78 }, { -36, 0, 0 } } }) },
			-- time goes on
			{ 7.6, Ten.aim(Ten.on(face, { Neck = { 2, 0, 8 }, Chest = { -4, 0, 0 }, Hips = { 0, 0, 0, y = -0.12 } }), { ArmR = { { 0.8, -0.3, 0.52 }, { -0.1, 0.5, 0.86 }, { 40, 0, 0 } } }), "in" },
			{ 8.0, Ten.on(stand, { Neck = { 2, 4, 3 } }), "smooth" },
			{ 8.72, Ten.on(high, { Neck = { 10, 0, 0 } }), "smooth" },
			{ 8.9, gather, "in" },
			{ 9.12, Ten.on(gather, { Hips = { -12, 0, 0, y = -0.6 }, Chest = { -22, 0, 0 } }) },
			{ 9.55, Ten.on(gather, { Hips = { -8, 0, 0, y = -0.4 }, Chest = { -14, 0, 0 }, wing = { 0.9, 0, 0 } }) },
			{ 9.9, palm, "smooth" },
			{ 10.3, Ten.on(palm, { Neck = { 2, 14, -3 }, Chest = { -2, -6, 0 } }) },
			-- and one clock more that nobody needs
			{ 10.5, Ten.on(fist, { Neck = { 0, 6, -7 }, Chest = { -5, 0, 0 } }), "in" },
			{ 10.8, Ten.on(stand, { Neck = { 2, 8, -4 } }), "smooth" },
			{ 11.4, stand },
		},
		waves = { { "MidL", "rx", 4, 1.2, 0 }, { "MidR", "rx", 4, 1.2, 0.4 }, { "LowL", "rz", 3, 1.6, 0.2 }, { "LowR", "rz", 3, 1.6, 0.7 } },
		faces = { { 0, "open" }, { 1.48, "angry" }, { 1.72, "open" }, { 3.66, "angry" }, { 4.4, "open" }, { 7.06, "blink" }, { 7.62, "open" }, { 8.86, "angry" }, { 9.7, "open" }, { 10.42, "blink" }, { 10.72, "open" } },
	})

	-- when it steps out of the forge or meets a boss: a bow, and then all of it opens at once
	Ten.move(s, "roar", WING, {
		length = 2.2,
		poses = {
			{ 0, stand },
			{ 0.4, Ten.on(shut, { Hips = { -14, 0, 0, y = -0.3 }, Chest = { -30, 0, 0 }, Neck = { -6, 0, 0 }, Leg = { 24, 0, 6 }, Legb = { -30, 0, 0 } }), "smooth" },
			{ 0.62, Ten.on(high, { Hips = { 5, 0, 0, y = 0.06 }, Chest = { 14, 0, 0 }, Neck = { 12, 0, 0 }, wing = { 1.1, 12, -8 } }), "out" },
			{ 1.5, Ten.on(high, { Chest = { 10, 0, 0 }, Neck = { 8, 4, 4 }, wing = { 1.05, 8, -4 } }) },
			{ 2.2, stand, "smooth" },
		},
		waves = { { "HandR", "rx", 6, 0.2, 0 }, { "HandL", "rx", 6, 0.2, 0.1 } },
		faces = { { 0, "open" }, { 0.26, "blink" }, { 0.54, "angry" }, { 1.6, "open" } },
		cues = { { 0.56, "roar" } },
	})
	Ten.move(s, "hurt", WING, {
		length = 0.5,
		poses = {
			{ 0, stand },
			{ 0.09, Ten.on(stand, { Hips = { 7, 10, 4, y = -0.1, z = 0.2 }, Chest = { 12, 14, 5 }, Neck = { 10, -10, 6 }, ArmR = { 50, 0, 40 }, ArmL = { 24, 0, -48 }, wing = { 0.86, 8, 0 } }), "out" },
			{ 0.5, stand, "smooth" },
		},
		faces = { { 0, "blink" }, { 0.2, "open" } },
	})
	-- its own time runs out: it looks for the clock at its elbow, kneels, and the blades close over it one by one
	Ten.move(s, "fall", WING, {
		length = 1.6, hold = true,
		poses = {
			{ 0, stand },
			{ 0.34, Ten.aim(Ten.on(stand, { Hips = { 4, 0, 4, y = -0.1 }, Chest = { -8, -10, 0 }, Neck = { -14, -14, 0 }, wing = { 0.9, -6, 0 } }), { ArmL = { { 0.4, -0.6, 0.7 }, { -0.7, 0.45, 0.5 }, { 0, 0, 0 } } }), "out" },
			{ 0.86, Ten.on(shut, { Hips = { -10, 0, 0, y = -1.4 }, Chest = { -20, 0, 0 }, Neck = { -20, 0, 0 }, Leg = { 90, 0, 8 }, Legb = { -112, 0, 0 }, wing = { 0.5, -10, 0 } }), "in" },
			{ 1.6, Ten.on(shut, { Hips = { -26, 0, 0, y = -1.9 }, Chest = { -44, 0, 0 }, Neck = { -26, 0, 0 }, Leg = { 104, 0, 8 }, Legb = { -124, 0, 0 } }), "smooth" },
		},
		faces = { { 0, "blink" }, { 0.3, "open" }, { 0.8, "blink" } }, cues = { { 0.1, "growl" } },
	})
	Ten.move(s, "happy", WING, {
		length = 2.4, loop = true,
		poses = {
			{ 0, Ten.on(palm, { Neck = { 6, 6, 5 }, Chest = { 2, -4, 0 } }) },
			{ 0.9, Ten.aim(Ten.on(stand, { Hips = { -16, 0, 0, y = -0.1 }, Chest = { -14, 0, 0 }, Neck = { 12, 0, -4 }, Leg = { 14, 0, 4 } }), { ArmR = { { 0.2, -0.75, 0.6 }, { -0.9, 0.05, 0.4 }, { 0, 0, 0 } }, ArmL = { { 0.92, -0.3, -0.15 }, { 0.85, -0.1, -0.4 }, { 0, 0, 0 } } }), "smooth" },
			{ 1.5, Ten.aim(Ten.on(stand, { Hips = { -14, 0, 0, y = -0.1 }, Chest = { -12, 0, 0 }, Neck = { 10, 0, -6 }, Leg = { 12, 0, 4 } }), { ArmR = { { 0.2, -0.75, 0.6 }, { -0.9, 0.05, 0.4 }, { 0, 0, 0 } }, ArmL = { { 0.92, -0.3, -0.15 }, { 0.85, -0.1, -0.4 }, { 0, 0, 0 } } }) },
			{ 2.4, Ten.on(palm, { Neck = { 6, 6, 5 }, Chest = { 2, -4, 0 } }), "smooth" },
		},
		waves = Ten.beat({}, WING, 4, 1.2),
		faces = { { 0, "happy" }, { 0.7, "blink" }, { 1.6, "happy" } },
	})

	-- ───── the broken clock round it (in the size it is drawn in) ─────
	local function alive(c: any): number
		local now = c.clip("fall")
		return if now then 1 - Ease.at(now, 0.9, 1.4) else 1
	end
	-- the wheels that fell out of it and still turn at its edge: { right, up, before the dial, how large, teeth against each other }
	local WHEELS = { { -2.8, -1.72, -0.2, 0.66, 1 }, { 2.88, -1.6, -0.1, 0.42, -1 }, { 1.33, 2.9, 0.1, 0.38, 1 } }
	s:aura(function(d, t, c)
		local on = c.power * alive(c)
		if on < 0.02 then
			return
		end
		local chest: CFrame, dial: CFrame = c.bone("Chest"), c.bone("Dial")
		local foot = CFrame.new(c.root.Position)
		-- in the scene of The long minute time stands still for a while, and so does it
		local film = c.clip("ultimate")
		local now = if film and film > 3.7 and film < 7.6 then 0.4 else t
		Half.second(d, dial, now, DIAL, on)
		Half.monocle(d, c.bone("Head"), now, 0.86, on)
		local turn = Half.tick(now, 1) * math.pi / 6
		for i, w in WHEELS do
			if d.low and i > 1 then
				break
			end
			Half.gear(d, dial * CFrame.new(w[1], w[2], w[3]) * CFrame.Angles(math.rad(90), 0, 0) * CFrame.Angles(0, turn * w[5] * (0.62 / w[4]) + i, 0), w[4] * (0.4 + 0.6 * on), 0.2, nil, nil, on)
		end
		Ten.wisps(d, foot, t, { n = 3, near = 0.8, far = 2.6, low = 5.6, high = 8, size = 0.5, seed = 7, period = 2.8, alpha = on })
		-- two rings of light on the ground, the inner one with the hours of the day
		local ground = foot * CFrame.new(0, 0.05, 0)
		d:ring(ground, 2.2, 0.07, Ten.WHITE, 0.85 * on)
		d:ring(ground, 4.2, 0.035, Ten.WHITE, 0.45 * on)
		d:light((chest * CFrame.new(0, 1.2, -3.2)).Position, PALE, 10, 0.9 * on)
		-- every step moves the time on: a ring with its minutes opens under the foot
		local x = c.clip("walk")
		if x then
			for back = 0, 1 do
				local own = x % STEP + back * STEP
				local go = own / (STEP * 1.8)
				if go < 1 and not (d.low and back > 0) then
					local r, a = 0.9 + 4.4 * Ease.outCubic(go), (1 - go * go) * on
					local left = (math.floor(x / STEP) - back) % 2 == 0
					local at = foot * c.root.Rotation * CFrame.new(if left then -0.6 else 0.6, 0.07, -1)
					d:ring(at, r, 0.1 * (1 - go) + 0.02, Ten.WHITE, a)
					d:ring(at, r * 0.84, 0.03, Ten.WHITE, a * 0.7)
					if not d.low then
						for i = 1, 12 do
							local turned2 = at * CFrame.Angles(0, i * math.pi / 6, 0)
							d:beam(turned2 * Vector3.new(0, 0, -r * 0.86), turned2 * Vector3.new(0, 0, -r * 0.97), 0.05, Ten.WHITE, a * 0.8, "neon")
						end
					end
				end
			end
		end
	end)
end
