--!strict
-- Strikethrough, the Adult: a swordsman who has bound his own eyes. A red line lies across the blindfold and runs on beside his face like
-- a spear, and whatever that line touches is crossed out. Swords stand round both shoulders like the spokes of two wheels, and in his right
-- hand he carries one as long as he is tall. He never hurries: he strikes, turns his back, and only then it happens.
-- Drawn 6 studs high to the top of its head, the game makes it as tall as a house.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Devil = require(script.Parent.Parent.Devil)
local Ten = require(script.Parent.Parent.Ten)
local Strike = require(script.Parent.Parent.Ten.Strikethrough)
local Ease = Kit.Ease
local cut, bar = Devil.cut, Devil.bar
local MARK = Ten.MARK
local PALE = Color3.fromHex("DADAE3")

-- the swords round one shoulder: { degrees up from the side, length, width, 1 = a short one that stands in front of the others }
local FAN: Strike.Fan = {
	name = "Wing", root = { 0.72, 1.3, 0.95 }, rim = 0.085, up = 84, hub = 1.15,
	blades = {
		{ 80, 4.9, 0.6 }, { 57, 5.6, 0.66 }, { 33, 5.6, 0.66 }, { 8, 5.0, 0.62 }, { -16, 4.2, 0.58 }, { -40, 3.6, 0.54 }, { -64, 3.4, 0.52 },
		{ 69, 2.75, 0.34, 1 }, { 45, 2.7, 0.34, 1 }, { 21, 2.55, 0.32, 1 },
	},
}
local WING = Strike.wing(FAN)
local ARM, SHORT = { "ArmR", "ArmRb", "HandR" }, { "ArmL", "ArmLb", "HandL", "ArmR", "ArmRb", "HandR", "Sword" }

type V = { number }

return function(s: Kit.Builder, tier: number?)
	local _ = tier
	Strike.paint(s)
	s.info.line = "08080B"
	s.info.title = "Crossed Out"
	s.info.height = 8.4 -- its body as large as the others', the points of its swords reach higher

	-- ───── legs: wide black trousers, a plate over the knee, a shield with six corners on the shin, feet wrapped in white over sandals ─────
	s:bone("Hips", "Root", { 0, 2.85, 0 })
	s:mirror(function(side, L)
		local a, b = "Leg" .. L, "Leg" .. L .. "b"
		s:bone(a, "Hips", { side * 0.58, 0, 0 })
		s:box(a, { 1.12, 1.58, 1.16 }, { 0, -0.74, 0 }, "trousers")
		for i = -1, 1 do
			bar(s, a, { i * 0.3, -0.14, -0.585 }, { i * 0.33, -1.3, -0.585 }, 0.03, 0.03, "plate", { d = 3, shadow = false, line = false })
		end
		local f = -0.62
		bar(s, a, { -0.19, -1.4, f }, { 0, -1.1, f }, 0.065, 0.06, "white", MARK)
		bar(s, a, { 0, -1.1, f }, { 0.19, -1.4, f }, 0.065, 0.06, "white", MARK)
		s:bone(b, a, { 0, -1.55, 0 })
		-- the plate over the knee, with a white edge that hangs down at both sides
		s:box(b, { 1.26, 0.42, 1.28 }, { 0, 0, 0 }, "ink")
		local z = -0.66
		Devil.line(s, b, { { -0.63, -0.3, z }, { -0.5, -0.16, z }, { 0.5, -0.16, z }, { 0.63, -0.3, z } }, 0.07, 0.07, 0.06, "white", MARK)
		Devil.line(s, b, { { -0.63, -0.1, z }, { -0.5, 0.2, z }, { 0.5, 0.2, z }, { 0.63, -0.1, z } }, 0.05, 0.05, 0.05, "white", { d = 2, shadow = false, line = false })
		bar(s, b, { side * 0.64, -0.3, z }, { side * 0.64, -0.3, 0.62 }, 0.07, 0.06, "white", { d = 2, shadow = false, line = false }, { 1, 0, 0 })
		s:box(b, { 1.1, 0.86, 1.12 }, { 0, -0.55, 0.02 }, "trousers")
		Strike.shield(s, b, { 0, -0.62, -0.6 }, 0.36, 0.38, 0.075)
		s:box(b, { 0.98, 0.2, 1.24 }, { 0, -1.05, -0.06 }, "wrap")
		s:box(b, { 1.14, 0.13, 1.5 }, { 0, -1.23, -0.1 }, "ink")
	end)
	s:box("Hips", { 2.3, 0.3, 1.24 }, { 0, 0.02, 0 }, "ink")
	-- the belt in three bands, with a knot
	for i, w in { 2.44, 2.5, 2.44 } do
		s:box("Hips", { w, 0.1, 1.24 + (w - 2.34) }, { 0, 0.4 - i * 0.15, 0 }, "wrap", { shadow = false })
	end
	s:box("Hips", { 0.32, 0.36, 0.12 }, { -0.42, 0.1, -0.7 }, "grey", { shadow = false })
	s:box("Hips", { 0.36, 0.05, 0.14 }, { -0.42, 0.1, -0.71 }, "ink", MARK)
	cut(s, "Hips", { -0.52, -0.06, -0.68 }, { -0.36, -0.06, -0.68 }, { -0.6, -0.72, -0.7 }, 0.05, "grey", MARK)

	-- ───── the kimono ─────
	s:bone("Chest", "Hips", { 0, 0.1, 0 })
	s:box("Chest", { 2.34, 1.9, 1.2 }, { 0, 0.95, 0 }, "ink")
	Strike.cloth(s, "Chest", 1, 1, -0.61)
	-- its collar stands up at both sides of the neck like two leaves
	s:mirror(function(side)
		for i, l in { { 0.82, 1.7, -0.36, 1.12, 2.62, -0.3, 0.5 }, { 0.96, 1.7, 0.1, 1.5, 2.44, 0.14, 0.46 } } do
			local a, b = { side * l[1], l[2], l[3] }, { side * l[4], l[5], l[6] }
			Ten.thorn(s, "Chest", a, b, l[7], { "coal" }, { shadow = false, d = i }, 0.2)
			Ten.thorn(s, "Chest", { a[1], a[2], a[3] + 0.03 }, { b[1] + side * 0.02, b[2] + 0.08, b[3] + 0.03 }, l[7] * 1.22, { "grey" }, { shadow = false, line = false, d = i }, 0.12)
		end
	end)

	-- ───── arms: a black sleeve with a white edge, six ribs, a black fist with claws ─────
	s:mirror(function(side, L)
		local a, b, h = "Arm" .. L, "Arm" .. L .. "b", "Hand" .. L
		s:bone(a, "Chest", { side * 1.62, 1.44, -0.05 })
		s:box(a, { 1.04, 1.34, 1.06 }, { 0, -0.3, 0 }, "ink")
		s:box(a, { 1.1, 0.07, 1.12 }, { 0, -0.86, 0 }, "white", { shadow = false })
		Devil.line(s, a, { { -0.53, -0.86, -0.55 }, { -0.4, -0.62, -0.55 }, { 0.4, -0.62, -0.55 }, { 0.53, -0.86, -0.55 } }, 0.05, 0.05, 0.05, "white", { d = 2, shadow = false, line = false })
		s:bone(b, a, { 0, -1.06, 0 })
		Strike.ribs(s, b, 1.06, 1.3, 0.12, -0.86, 6, 0.09)
		s:bone(h, b, { 0, -0.98, 0 })
		s:box(h, { 0.98, 0.62, 0.94 }, { 0, -0.2, 0 }, "ink")
		for i = 0, 3 do
			local x = (i - 1.5) * 0.25
			Ten.thorn(s, h, { x, -0.44, -0.28 }, { x * 1.2, -1.16, -0.46 }, 0.27, { "claw", "tip" })
		end
		s:socket(h, h, { 0, -0.4, -0.2 })
	end)
	Ten.thorn(s, "ArmRb", { 0.1, -0.2, -0.66 }, { -0.3, -0.62, -0.68 }, 0.05, { "red" }, { mat = "neon", shadow = false, line = false, d = 2 }, 0.6)

	-- ───── the greatsword. Drawn upwards from the fist, its edge at -x (Ten.hold) ─────
	s:bone("Sword", "HandR", { 0, -0.34, -0.1 })
	Strike.blade(s, "Sword", { long = 5.7, wide = 0.8, from = 0.5, rim = 0.11, edge = -1 })
	s:cyl("Sword", 0.26, 1.3, { 0, -0.2, 0 }, "ink")
	Ten.thorn(s, "Sword", { 0, -0.82, 0 }, { 0, -1.3, 0 }, 0.36, { "iron" })
	Ten.thorn(s, "Sword", { 0, -0.86, 0 }, { 0, -0.7, 0 }, 0.36, { "iron" }, { d = 2, shadow = false })
	for side = -1, 1, 2 do
		cut(s, "Sword", { 0, 0.72, 0 }, { 0, 0.4, 0 }, { side * 0.9, 0.3, 0 }, 0.26, "wrap", { shadow = false })
	end
	-- two cuts in it that never closed
	for i = 0, 1 do
		local y = 2.9 + i * 0.95
		for front = -1, 1, 2 do
			local z = front * 0.06
			cut(s, "Sword", { 0.42, y - 0.12, z }, { 0.42, y + 0.2, z }, { 0.16, y + 0.12, z }, 0.03, "red", { mat = "neon", shadow = false, line = false, d = if front > 0 then 2 else nil })
			bar(s, "Sword", { 0.2, y + 0.12, z }, { -0.42, y + 0.72, z }, 0.055, 0.03, "red", { mat = "neon", shadow = false, line = false, d = if front > 0 then 2 else nil })
		end
	end
	s:socket("Edge", "Sword", { -0.4, 5.2, 0 })
	s:socket("Point", "Sword", { 0.4, 5.7, 0 })

	-- ───── the head, its long hair, the swords ─────
	s:bone("Neck", "Chest", { 0, 1.84, -0.06 })
	s:bone("Head", "Neck", { 0, 0, 0 })
	Strike.head(Ten.scaled(s, 0.86), true)
	s:bone("Hair", "Neck", { 0.12, 1.2, 0.62 })
	s:bone("Hairb", "Hair", { 0, -1.5, 0.2 })
	s:curve("Hair", { { 0.1, 0.3, -0.1, 0.4 }, { 0.04, -0.4, 0.24, 0.6 }, { 0, -1.6, 0.22, 0.5 } }, 4, "hair", { long = 3 })
	s:curve("Hairb", { { 0, 0.1, 0.02, 0.5 }, { -0.04, -0.9, 0, 0.38 }, { 0.06, -2.0, -0.1, 0.06 } }, 4, "hair", { long = 3 })
	s:sway({ "Hair", "Hairb" }, { stiff = 26, damp = 5, wind = 8, lift = 18 })
	s:mirror(function(side, L)
		Strike.fan(s, "Chest", side, L, FAN)
	end)
	s:socket("Heart", "Chest", { 0, 1.14, -0.9 })

	-- ───── animation ─────
	-- a pose, where its two arms point, its claws, and where the sword points { outward, up, front } with its edge (Ten.aim, Ten.hold)
	type Hold = { r: { V }?, l: { V }?, claws: V?, palm: V?, sword: V?, edge: V? }
	local function hold(base: Ten.Pose, h: Hold): Ten.Pose
		local arms: { [string]: { V } } = {}
		if h.r then
			arms.ArmR = { h.r[1], h.r[2], { 0, 0, 0 } }
		end
		if h.l then
			arms.ArmL = { h.l[1], h.l[2], { 0, 0, 0 } }
		end
		local out = Ten.aim(base, arms)
		if h.claws then
			out = Ten.hold(out, { "ArmL", "ArmLb" }, "HandL", h.claws, h.palm or { 1, 0, 0 }, true)
		end
		if h.sword then
			out = Ten.hold(out, ARM, "Sword", h.sword, h.edge or { 0, -1, 0 })
		end
		return out
	end

	-- the stance: left foot in front, the great sword low at its side, claws raised before its chest
	local stand: Ten.Pose = hold({
		Root = { 0, 0, 0 }, Hips = { -3, -12, 0, y = -0.16 }, Chest = { -7, -8, 0 }, Neck = { 9, 17, 0 },
		LegL = { 27, 0, -6 }, LegLb = { -33, 0, 0 }, LegR = { -15, 0, 8 }, LegRb = { -13, 0, 0 },
		wing = { 1, 0, 4 },
	}, {
		r = { { 0.56, -0.8, 0.16 }, { 0.5, -0.8, 0.32 } }, sword = { 0.84, -0.4, 0.36 }, edge = { -0.2, -0.9, 0 },
		l = { { 0.8, -0.5, 0.3 }, { -0.4, 0.26, 0.88 } }, claws = { -0.16, 0.97, 0.16 }, palm = { -1, 0, 0.16 },
	})
	local function breath(k: number): { any }
		return {
			{ "Hips", "y", 0.045 * k, 2.4, 0 }, { "Chest", "rx", 1.4 * k, 2.4, 0.1 }, { "Neck", "rx", 1 * k, 2.4, 0.3 },
			{ "ArmR", "rx", 2 * k, 2.4, 0.2 }, { "Sword", "rx", 2 * k, 2.4, 0.4 }, { "ArmL", "rx", 2 * k, 2.4, 0.45 }, { "HandL", "rx", 5 * k, 2.4, 0.6 },
		}
	end
	Ten.move(s, "idle", WING, {
		length = 7.2, loop = true, near = SHORT,
		poses = {
			{ 0, stand },
			{ 1.8, Ten.on(stand, { Hips = { -3, -10, 0, y = -0.18 }, Chest = { -8, -4, 0 }, Neck = { 8, 6, 4 } }) },
			-- it looks along its sword, and at them again
			{ 3.6, hold(Ten.on(stand, { Hips = { -3, -14, 1, y = -0.2 }, Chest = { -9, -12, 0 }, Neck = { 6, 32, -5 } }), {
				r = { { 0.6, -0.76, 0.2 }, { 0.6, -0.68, 0.4 } }, sword = { 0.88, -0.32, 0.34 }, edge = { -0.2, -0.9, 0 },
				l = { { 0.74, -0.34, 0.56 }, { -0.74, 0.4, 0.54 } }, claws = { -0.3, 0.92, 0.2 }, palm = { 0.6, 0, 0.6 },
			}) },
			{ 5.4, Ten.on(stand, { Hips = { -3, -11, -1, y = -0.16 }, Chest = { -6, -6, 0 }, Neck = { 12, 10, -3 } }) },
			{ 7.2, stand },
		},
		waves = Ten.beat(breath(1), WING, 1.4, 2.4),
		faces = { { 0, "open" } },
	})

	-- out of the black fire: rolled up over its sword, then the wheels spring open and it stands with claws up
	local shut = hold(Ten.on(stand, { Hips = { -20, 0, 0, y = -1.0 }, Chest = { -34, 0, 0 }, Neck = { -10, 0, 0 }, Leg = { 58, 0, 8 }, Legb = { -80, 0, 0 }, wing = { 0, 0, 0 } }), {
		r = { { 0.2, -0.75, 0.6 }, { -0.75, 0.2, 0.6 } }, sword = { 0.1, 0.96, 0.2 }, edge = { 0, 0, 1 },
		l = { { 0.2, -0.75, 0.6 }, { -0.75, 0.35, 0.55 } }, claws = { -0.5, 0.8, 0.3 }, palm = { 0, 0, 1 },
	})
	local wide = hold(Ten.on(stand, { Hips = { 2, 0, 0, y = -0.05 }, Chest = { 8, 0, 0 }, Neck = { 4, 0, 0 }, Leg = { 6, 0, 10 }, Legb = { -14, 0, 0 }, wing = { 1.04, 6, -6 } }), {
		r = { { 0.86, -0.4, 0.28 }, { 0.7, -0.3, 0.65 } }, sword = { 0.9, 0.28, 0.34 }, edge = { -0.2, -0.9, 0 },
		l = { { 0.86, -0.36, 0.3 }, { 0.42, 0.6, 0.68 } }, claws = { 0, 0.94, 0.3 }, palm = { 1, 0, 0 },
	})
	local rise: Ten.Move = {
		length = 1.5, fade = 0.05, near = SHORT,
		poses = {
			{ 0, Ten.on(shut, { Hips = { -30, 0, 0, y = -1.4 }, Chest = { -46, 0, 0 } }) },
			{ 0.16, Ten.on(wide, { Hips = { -4, 0, 0, y = -0.6 }, Chest = { -4, 0, 0 }, Leg = { 34, 0, 9 }, Legb = { -50, 0, 0 }, wing = { 0.1, 0, 0 } }), "out" },
			{ 0.42, Ten.on(wide, { wing = { 1.02, 10, -8 } }), "back" },
			{ 0.8, Ten.on(stand, { wing = { 1.04, 4, -2 } }), "smooth" },
			{ 1.5, stand, "smooth" },
		},
		faces = { { 0, "open" }, { 0.12, "angry" }, { 0.8, "open" } },
		cues = { { 0.06, "roar" } },
	}
	Ten.move(s, "rise", WING, rise)
	Ten.move(s, "appear", WING, rise)
	Ten.move(s, "fold", WING, {
		length = 0.7, hold = true, near = SHORT,
		poses = {
			{ 0, stand },
			{ 0.22, wide, "out" },
			{ 0.62, Ten.on(shut, { Hips = { -32, 0, 0, y = -1.6 }, Chest = { -50, 0, 0 }, Neck = { -20, 0, 0 } }), "in" },
			{ 0.7, Ten.on(shut, { Hips = { -33, 0, 0, y = -1.7 }, Chest = { -52, 0, 0 }, Neck = { -22, 0, 0 } }) },
		},
	})

	-- the walk: heavy, bent forward, the sword behind its back so that only the pommel shows
	local STEP = 0.62
	local walk: { { any } } = {}
	for i = 0, 4 do
		local left = i % 2 == 0 -- this foot has just landed
		local w = if left then 1 else -1
		local t = i * STEP
		local down = hold({
			Root = { 0, 0, 0 }, Hips = { -6, w * 7, w * 2, y = -0.3 }, Chest = { -13, w * -9, w * 2 }, Neck = { 15, w * 4, w * -3 },
			LegL = { if left then 34 else -20, 0, -5 }, LegLb = { if left then -26 else -20, 0, 0 },
			LegR = { if left then -20 else 34, 0, 5 }, LegRb = { if left then -20 else -26, 0, 0 },
			wing = { 0.98, -4, 8 },
		}, {
			r = { { 0.58, -0.78, -0.08 - w * 0.06 }, { 0.34, -0.82, 0.44 - w * 0.08 } }, sword = { -0.6, -0.42 + w * 0.02, -0.68 }, edge = { 0.3, -0.8, -0.4 },
			l = { { 0.76, -0.5, 0.36 - w * 0.08 }, { -0.12, -0.36 - w * 0.06, 0.9 } }, claws = { -0.34, -0.2, 0.9 }, palm = { 0.9, 0, 0.3 },
		})
		table.insert(walk, { t, down, "in" })
		if i < 4 then
			table.insert(walk, { t + STEP * 0.5, {
				Hips = { -4, 0, w * -1.6, y = 0.08 }, Chest = { -11, 0, w * -1.8 }, Neck = { 13, 0, 0 },
				LegL = { if left then 6 else 52, 0, -5 }, LegLb = { if left then -10 else -74, 0, 0 },
				LegR = { if left then 52 else 6, 0, 5 }, LegRb = { if left then -74 else -10, 0, 0 },
				wing = { 1.02, 4, 4 },
			}, "out" })
		end
	end
	Ten.move(s, "walk", WING, { length = STEP * 4, loop = true, near = SHORT, poses = walk, faces = { { 0, "open" } }, cues = { { 0.02, "step" }, { STEP, "step" }, { STEP * 2, "step" }, { STEP * 3, "step" } } })

	-- the greatsword: up from the ground, over its head and far behind it; it waits there; and down through everything, at 0.5
	local lunge = { LegL = { 40, 0, -8 }, LegLb = { -52, 0, 0 }, LegR = { -32, 0, 10 }, LegRb = { -18, 0, 0 } }
	local back = hold(Ten.on(stand, { Hips = { 2, -30, 0, y = -0.24, z = 0.3 }, Chest = { 4, -34, 0 }, Neck = { 2, 58, 0 }, LegL = { 20, 0, -8 }, LegLb = { -22, 0, 0 }, LegR = { -10, 0, 10 }, LegRb = { -26, 0, 0 }, wing = { 0.96, 0, 10 } }), {
		r = { { 0.5, -0.46, -0.72 }, { 0.3, -0.6, -0.74 } }, sword = { 0.16, -0.5, -0.85 }, edge = { 0, 0.85, -0.5 },
		l = { { 0.62, -0.1, 0.78 }, { 0.34, 0.86, 0.4 } }, claws = { 0.2, 0.95, 0.2 }, palm = { 1, 0, 0 },
	})
	local through = hold(Ten.on(stand, { Hips = { -12, 26, 0, y = -0.7, z = -1.1 }, Chest = { -20, 30, 0 }, Neck = { 22, -44, 4 }, LegL = lunge.LegL, LegLb = lunge.LegLb, LegR = lunge.LegR, LegRb = lunge.LegRb, wing = { 1.05, 6, -8 } }), {
		r = { { -0.34, -0.5, 0.8 }, { -0.66, -0.56, 0.5 } }, sword = { -0.86, -0.42, 0.3 }, edge = { 0, -0.7, -0.7 },
		l = { { 0.86, -0.3, -0.4 }, { 0.7, 0.3, -0.62 } }, claws = { 0.6, 0.5, -0.6 }, palm = { 0, 0, -1 },
	})
	Ten.move(s, "attack", WING, {
		length = 2.2, hit = 0.5, fade = 0.07, near = SHORT,
		poses = {
			{ 0, stand },
			{ 0.07, hold(Ten.on(stand, { Hips = { -2, -6, 0, y = -0.1 }, Chest = { -2, -4, 0 }, Neck = { 6, 12, 0 } }), {
				r = { { 0.42, 0.2, 0.88 }, { 0.2, 0.72, 0.66 } }, sword = { 0.1, 0.8, 0.6 }, edge = { 0, 0.6, -0.8 },
				l = { { 0.72, -0.3, 0.64 }, { -0.3, 0.6, 0.72 } }, claws = { 0, 0.9, 0.4 }, palm = { 1, 0, 0 },
			}), "in" },
			{ 0.13, hold(Ten.on(back, { Hips = { 2, -18, 0, y = -0.06, z = 0.1 }, Chest = { 8, -18, 0 }, Neck = { 0, 34, 0 } }), {
				r = { { 0.4, 0.88, -0.1 }, { 0.2, 0.62, -0.74 } }, sword = { 0.05, 0.1, -0.99 }, edge = { 0, 1, 0 },
				l = { { 0.66, -0.2, 0.72 }, { 0, 0.8, 0.6 } }, claws = { 0.1, 0.95, 0.3 }, palm = { 1, 0, 0 },
			}), "lin" },
			{ 0.21, back, "out" },
			{ 0.37, Ten.on(back, { Hips = { 3, -34, 0, y = -0.34, z = 0.42 }, Chest = { 6, -40, 0 }, Neck = { 0, 66, 0 } }), "smooth" },
			{ 0.45, hold(Ten.on(back, { Hips = { 0, -6, 0, y = -0.14, z = -0.2 }, Chest = { 8, -8, 0 }, Neck = { 2, 12, 0 }, LegL = { 44, 0, -8 }, LegLb = { -50, 0, 0 }, LegR = { -16, 0, 10 } }), {
				r = { { 0.42, 0.9, 0.06 }, { 0.12, 0.96, -0.2 } }, sword = { 0.05, 0.92, -0.38 }, edge = { 0, 0.3, 0.95 },
				l = { { 0.8, -0.2, 0.5 }, { 0.5, 0.5, 0.7 } }, claws = { 0.3, 0.8, 0.5 }, palm = { 1, 0, 0 },
			}), "in" },
			{ 0.5, hold(Ten.on(through, { Hips = { -8, 14, 0, y = -0.44, z = -0.8 }, Chest = { -12, 14, 0 }, Neck = { 14, -20, 2 } }), {
				r = { { 0.1, 0.16, 0.98 }, { -0.1, 0.04, 0.99 } }, sword = { -0.16, 0.16, 0.97 }, edge = { 0, -1, 0.1 },
				l = { { 0.9, -0.2, 0.1 }, { 0.7, 0.4, 0.3 } }, claws = { 0.5, 0.7, 0 }, palm = { 0.3, 0, -1 },
			}), "lin" },
			{ 0.56, through, "lin" },
			{ 0.7, hold(Ten.on(through, { Hips = { -14, 32, 0, y = -0.82, z = -1.25 }, Chest = { -24, 38, 0 }, Neck = { 26, -54, 6 } }), {
				r = { { -0.42, -0.5, 0.75 }, { -0.78, -0.52, 0.3 } }, sword = { -0.9, -0.36, -0.1 }, edge = { 0, -0.6, -0.7 },
				l = { { 0.84, -0.36, -0.4 }, { 0.66, 0.2, -0.7 } }, claws = { 0.6, 0.4, -0.7 }, palm = { 0, 0, -1 },
			}), "out" },
			{ 1.24, hold(Ten.on(through, { Hips = { -13, 30, 0, y = -0.76, z = -1.2 }, Chest = { -22, 36, 0 }, Neck = { 24, -50, 4 } }), {
				r = { { -0.4, -0.52, 0.76 }, { -0.76, -0.54, 0.34 } }, sword = { -0.9, -0.4, 0 }, edge = { 0, -0.6, -0.7 },
				l = { { 0.84, -0.4, -0.36 }, { 0.66, 0.14, -0.7 } }, claws = { 0.6, 0.4, -0.7 }, palm = { 0, 0, -1 },
			}) },
			{ 1.62, Ten.on(stand, { Hips = { -4, -4, 0, y = -0.28, z = -0.3 }, wing = { 1.03, 4, -2 } }), "smooth" },
			{ 2.2, stand, "smooth" },
		},
		faces = { { 0, "open" }, { 0.4, "angry" }, { 1.0, "open" } },
	})

	-- strike out: down on one knee, hand on the sword, and nothing moves but the line; then it stands behind them, its back turned, and puts
	-- the sword away as if there was all the time in the world. PASS is the first blow, the click at the end the second one 1.2 later (Content)
	local PASS = 1.1
	local crouch = hold(Ten.on(stand, { Hips = { -14, -26, 0, y = -1.15 }, Chest = { -24, -20, 0 }, Neck = { 26, 44, 0 }, LegL = { 84, 0, -12 }, LegLb = { -96, 0, 0 }, LegR = { -18, 0, 14 }, LegRb = { -66, 0, 0 }, wing = { 0.98, -4, 6 } }), {
		r = { { -0.16, -0.66, 0.74 }, { -0.9, -0.3, 0.32 } }, sword = { -0.42, -0.06, -0.9 }, edge = { 0.1, 0.95, 0 },
		l = { { 0.6, -0.72, 0.34 }, { -0.66, -0.5, 0.56 } }, claws = { -0.7, -0.1, 0.7 }, palm = { 0.2, -1, 0 },
	})
	local passed = hold(Ten.on(stand, { Hips = { -16, -22, 0, y = -0.95 }, Chest = { -20, -34, 0 }, Neck = { 20, 24, 0 }, LegL = { 72, 0, -10 }, LegLb = { -78, 0, 0 }, LegR = { -38, 0, 12 }, LegRb = { -24, 0, 0 }, wing = { 1.02, 0, 14 } }), {
		r = { { 0.9, 0.06, -0.3 }, { 0.92, 0.3, -0.1 } }, sword = { 0.78, 0.6, -0.12 }, edge = { 0, 0, -1 },
		l = { { 0.6, -0.7, 0.36 }, { -0.5, -0.5, 0.7 } }, claws = { -0.5, -0.4, 0.7 }, palm = { 0.2, -1, 0 },
	})
	local away = hold(Ten.on(passed, { Hips = { -10, -10, 0, y = -0.95 }, Chest = { -18, -12, 0 }, Neck = { 2, 8, 0 }, wing = { 0.96, -4, 4 } }), {
		r = { { 0.3, -0.5, 0.8 }, { -0.8, 0.16, 0.56 } }, sword = { -0.86, 0.34, -0.36 }, edge = { 0, 0.9, 0.3 },
		l = { { 0.56, -0.74, 0.34 }, { -0.6, -0.36, 0.7 } }, claws = { -0.6, -0.2, 0.7 }, palm = { 0.2, -1, 0 },
	})
	local put = hold(Ten.on(passed, { Hips = { -12, -6, 0, y = -1.05 }, Chest = { -24, -6, 0 }, Neck = { -4, 4, 0 }, wing = { 0.94, -4, 6 } }), {
		r = { { -0.1, -0.7, 0.7 }, { -0.9, -0.24, 0.34 } }, sword = { -0.46, -0.1, -0.88 }, edge = { 0.1, 0.95, 0 },
		l = { { 0.6, -0.72, 0.34 }, { -0.7, -0.44, 0.56 } }, claws = { -0.7, -0.1, 0.7 }, palm = { 0.2, -1, 0 },
	})
	Ten.move(s, "special", WING, {
		length = 4.3, hit = PASS, fade = 0.1, near = SHORT,
		poses = {
			{ 0, stand },
			{ 0.14, hold(Ten.on(stand, { Hips = { 0, -16, 0, y = -0.1 }, Chest = { -2, -14, 0 }, Neck = { 4, 26, 0 } }), {
				r = { { 0.74, 0.1, 0.62 }, { 0.36, 0.7, 0.6 } }, sword = { 0.3, 0.92, 0.2 }, edge = { 0, 0, 1 },
				l = { { 0.66, -0.6, 0.44 }, { -0.5, -0.2, 0.8 } }, claws = { -0.5, 0, 0.8 }, palm = { 0.2, -1, 0 },
			}), "out" },
			{ 0.4, crouch, "smooth" },
			{ 0.95, Ten.on(crouch, { Hips = { -16, -30, 0, y = -1.22, z = 0.12 }, Chest = { -28, -24, 0 }, Neck = { 30, 52, 0 } }) },
			{ PASS - 0.06, Ten.on(crouch, { Hips = { -20, -30, 0, y = -1.2, z = -0.1 }, Chest = { -30, -26, 0 }, Neck = { 34, 54, 0 } }), "in" },
			{ PASS, passed, "in" },
			{ PASS + 0.12, Ten.on(passed, { Hips = { -18, -26, 0, y = -1.05 }, Chest = { -22, -40, 0 } }), "out" },
			{ PASS + 0.42, Ten.on(passed, { Neck = { 4, 16, 0 } }) },
			{ PASS + 0.78, away, "smooth" },
			{ PASS + 1.12, Ten.on(put, { Hips = { -11, -7, 0, y = -1.0 }, Neck = { -2, 4, 0 } }), "smooth" },
			-- the click
			{ PASS + 1.2, put, "in" },
			{ PASS + 2.2, Ten.on(put, { Neck = { -6, 6, 3 } }) },
			{ PASS + 2.72, Ten.on(stand, { Neck = { 9, 24, 4 } }), "smooth" },
			{ 4.3, stand, "smooth" },
		},
		faces = { { 0, "open" }, { PASS - 0.1, "angry" }, { PASS + 0.5, "open" }, { PASS + 1.24, "angry" }, { PASS + 2, "open" } },
	})

	-- Final edit, as long as its scene in client/Fx/Ten/strikethrough: a portrait with the sword before its face, the sword into the ground, a ring
	-- of swords out of it, cuts across the whole picture, and one last line through everything
	local portrait = hold(Ten.on(stand, { Hips = { 0, 0, 0, y = -0.05 }, Chest = { -2, 0, 0 }, Neck = { 2, 0, 0 }, LegL = { 10, 0, -6 }, LegLb = { -14, 0, 0 }, LegR = { -6, 0, 6 } }), {
		r = { { 0.52, -0.7, 0.5 }, { -0.18, 0.42, 0.9 } }, sword = { 0.06, 0.99, 0.06 }, edge = { 0.2, 0, 1 },
		l = { { 0.8, -0.56, 0.2 }, { -0.2, -0.1, 0.96 } }, claws = { -0.4, 0.1, 0.9 }, palm = { 0.6, 0.6, 0 },
	})
	local beside = hold(portrait, { l = { { 0.72, -0.44, 0.52 }, { -0.16, 0.9, 0.4 } }, claws = { 0, 0.98, 0.16 }, palm = { 0.7, 0, 0.7 } })
	local raised = hold(Ten.on(stand, { Hips = { 3, 0, 0, y = 0.08 }, Chest = { 10, 0, 0 }, Neck = { 0, 0, 0 }, Leg = { 0, 0, 9 }, Legb = { -8, 0, 0 }, wing = { 1.06, 8, -6 } }), {
		r = { { 0.42, 0.9, 0.12 }, { -0.4, 0.9, 0.2 } }, sword = { -0.02, 0.99, -0.1 }, edge = { 0, 0, 1 },
		l = { { 0.42, 0.9, 0.12 }, { -0.4, 0.88, 0.26 } }, claws = { -0.6, 0.7, 0.3 }, palm = { 0, 0, 1 },
	})
	local rammed = hold(Ten.on(stand, { Hips = { -16, 0, 0, y = -1.0 }, Chest = { -30, 0, 0 }, Neck = { 30, 0, 0 }, Leg = { 62, 0, 14 }, Legb = { -86, 0, 0 }, wing = { 0.9, -8, 0 } }), {
		r = { { 0.24, -0.5, 0.83 }, { -0.5, -0.5, 0.7 } }, sword = { -0.02, -0.84, 0.54 }, edge = { 0, -0.5, -0.8 },
		l = { { 0.24, -0.5, 0.83 }, { -0.5, -0.4, 0.76 } }, claws = { -0.6, -0.5, 0.6 }, palm = { 0, 0, 1 },
	})
	local upright = hold(Ten.on(stand, { Hips = { -2, 0, 0, y = -0.08 }, Chest = { -3, 0, 0 }, Neck = { 4, 0, 0 }, LegL = { 8, 0, -7 }, LegLb = { -12, 0, 0 }, LegR = { -6, 0, 7 } }), {
		r = { { 0.8, -0.56, 0.2 }, { 0.4, 0.3, 0.86 } }, sword = { 0.18, 0.98, 0.08 }, edge = { 0.2, 0, 1 },
		l = { { 0.8, -0.6, 0.1 }, { 0.3, -0.5, 0.8 } }, claws = { 0.1, -0.3, 0.9 }, palm = { 0.9, 0.2, 0 },
	})
	-- one cut after the other: where the sword is before it and after it
	local function swing(turn: number, lean: number, from: V, to: V): (Ten.Pose, Ten.Pose)
		local a = hold(Ten.on(stand, { Hips = { -4, -turn, 0, y = -0.3 }, Chest = { -4, -turn, -lean }, Neck = { 8, turn * 1.6, 0 }, LegL = { 30, 0, -9 }, LegLb = { -40, 0, 0 }, LegR = { -22, 0, 10 }, LegRb = { -20, 0, 0 } }), {
			r = { { 0.7, from[2] * 0.6, 0.4 }, from }, sword = from, edge = { to[1] - from[1], to[2] - from[2], 0.4 },
			l = { { 0.8, -0.4, 0.3 }, { 0.1, 0.1, 0.9 } }, claws = { -0.1, 0.4, 0.9 }, palm = { 0.6, 0.3, 0 },
		})
		local b = hold(Ten.on(stand, { Hips = { -10, turn, 0, y = -0.5, z = -0.5 }, Chest = { -14, turn, lean }, Neck = { 16, -turn * 1.6, 0 }, LegL = { 44, 0, -9 }, LegLb = { -52, 0, 0 }, LegR = { -30, 0, 10 }, LegRb = { -18, 0, 0 } }), {
			r = { { to[1] * 0.4, to[2] * 0.5, 0.8 }, to }, sword = to, edge = { to[1] - from[1], to[2] - from[2], 0.1 },
			l = { { 0.86, -0.3, -0.36 }, { 0.6, 0.3, -0.6 } }, claws = { 0.5, 0.5, -0.6 }, palm = { 0, 0, -1 },
		})
		return a, b
	end
	local a1, b1 = swing(26, 6, { 0.7, 0.66, 0.1 }, { -0.8, -0.5, 0.34 })
	local a2, b2 = swing(-22, -5, { -0.7, 0.5, 0.5 }, { 0.86, -0.34, 0.4 })
	local a3, b3 = swing(30, 8, { 0.8, -0.4, 0.3 }, { -0.66, 0.66, 0.4 })
	local a4, b4 = swing(-26, -6, { -0.84, -0.3, 0.46 }, { 0.8, 0.56, 0.2 })
	local calm = hold(Ten.on(stand, { Hips = { -1, 0, 0, y = -0.05 }, Chest = { -4, 0, 0 }, Neck = { 5, 0, 0 }, LegL = { 6, 0, -7 }, LegLb = { -10, 0, 0 }, LegR = { -6, 0, 7 } }), {
		r = { { 0.7, -0.68, 0.2 }, { 0.3, 0.5, 0.8 } }, sword = { 0.1, 0.99, 0.02 }, edge = { 0.2, 0, 1 },
		l = { { 0.74, -0.66, 0.1 }, { 0.4, -0.8, 0.4 } }, claws = { 0.2, -0.8, 0.5 }, palm = { 0.9, 0.2, 0 },
	})
	local a5, b5 = swing(20, 0, { 0.3, 0.92, 0.1 }, { -0.4, -0.86, 0.36 })
	local a6, b6 = swing(34, 0, { 0.96, 0.06, -0.2 }, { -0.9, -0.02, 0.4 })
	local last = hold(Ten.on(stand, { Hips = { 0, 8, 0, y = -0.04 }, Chest = { -2, 4, 0 }, Neck = { 3, -8, 2 }, LegL = { 8, 0, -7 }, LegLb = { -12, 0, 0 }, LegR = { -6, 0, 7 } }), {
		r = { { 0.7, -0.36, 0.6 }, { -0.2, 0.9, 0.4 } }, sword = { 0.5, -0.4, -0.76 }, edge = { 0, -0.8, 0.4 },
		l = { { 0.76, -0.62, 0.16 }, { -0.5, -0.24, 0.82 } }, claws = { -0.7, -0.1, 0.7 }, palm = { 0.3, 0.9, 0 },
	})
	Ten.move(s, "ultimate", WING, {
		length = 11.2, hit = 6.9, fade = 0.1, near = SHORT,
		poses = {
			{ 0, Ten.on(portrait, { Hips = { 0, -10, 0, y = -0.05 }, Neck = { 2, 14, 0 } }) },
			{ 0.7, portrait, "smooth" },
			{ 1.25, beside, "smooth" },
			{ 1.56, Ten.on(beside, { Neck = { -3, -3, 3 }, Chest = { -5, 0, 0 } }) },
			{ 1.72, raised, "out" },
			{ 1.9, Ten.on(raised, { Hips = { 6, 0, 0, y = 0.14 }, Chest = { 16, 0, 0 } }) },
			{ 2.0, rammed, "in" },
			{ 2.5, Ten.on(rammed, { Hips = { -14, 0, 0, y = -0.9 }, Chest = { -26, 0, 0 } }) },
			{ 3.0, upright, "smooth" },
			{ 3.66, Ten.on(upright, { Neck = { 2, 0, 5 } }) },
			{ 3.86, a1, "smooth" }, { 3.98, b1, "in" }, { 4.14, b1 },
			{ 4.3, a2, "smooth" }, { 4.42, b2, "in" }, { 4.56, b2 },
			{ 4.72, a3, "smooth" }, { 4.84, b3, "in" }, { 4.98, b3 },
			{ 5.1, a4, "smooth" }, { 5.2, b4, "in" }, { 5.36, b4 },
			{ 5.48, a5, "smooth" }, { 5.58, b5, "in" }, { 5.72, b5 },
			{ 6.05, calm, "smooth" },
			{ 6.66, Ten.on(calm, { Neck = { 2, 0, 7 } }) },
			{ 6.8, a5, "out" }, { 6.9, b5, "in" }, { 7.1, b5 },
			{ 7.6, Ten.on(a6, { Hips = { -8, -34, 0, y = -0.7 } }), "smooth" },
			{ 7.9, Ten.on(a6, { Hips = { -10, -40, 0, y = -0.8 }, Chest = { -8, -42, 0 } }) },
			{ 8.0, b6, "in" },
			{ 8.6, b6 },
			{ 9.2, last, "smooth" },
			{ 10.2, Ten.on(last, { Neck = { 0, -4, -3 }, Chest = { -3, 6, 0 } }) },
			{ 11.2, stand, "smooth" },
		},
		waves = { { "Chest", "rx", 1, 1.4, 0 } },
		faces = { { 0, "open" }, { 1.9, "angry" }, { 2.6, "open" }, { 3.9, "angry" }, { 5.8, "open" }, { 6.84, "angry" }, { 7.3, "open" }, { 7.92, "angry" }, { 8.8, "open" } },
	})

	-- when it steps out of the forge or meets a boss: it pulls the sword up before its face, and strikes the air in two
	Ten.move(s, "roar", WING, {
		length = 2.2, near = SHORT,
		poses = {
			{ 0, stand },
			{ 0.4, Ten.on(portrait, { Hips = { -8, 0, 0, y = -0.3 }, Chest = { -16, 0, 0 }, Neck = { 2, 0, 0 }, wing = { 0.8, -6, 0 } }), "smooth" },
			{ 0.62, wide, "out" },
			{ 1.5, Ten.on(wide, { Chest = { 5, 0, 0 }, Neck = { 6, 4, 4 }, wing = { 1.03, 6, -4 } }) },
			{ 2.2, stand, "smooth" },
		},
		faces = { { 0, "open" }, { 0.54, "angry" }, { 1.6, "open" } },
		cues = { { 0.56, "roar" } },
	})
	Ten.move(s, "hurt", WING, {
		length = 0.5, near = SHORT,
		poses = {
			{ 0, stand },
			{ 0.09, Ten.on(stand, { Hips = { 7, 0, 4, y = -0.1, z = 0.2 }, Chest = { 10, 6, 5 }, Neck = { 12, 6, 6 }, wing = { 0.88, 8, 0 } }), "out" },
			{ 0.5, stand, "smooth" },
		},
		faces = { { 0, "hurt" }, { 0.3, "open" } },
	})
	-- it falls as it fights: the sword into the ground, both hands on it, and the wheels shut
	Ten.move(s, "fall", WING, {
		length = 1.6, hold = true, near = SHORT,
		poses = {
			{ 0, stand },
			{ 0.34, Ten.on(rammed, { Hips = { -6, 0, 0, y = -0.6 }, Chest = { -16, 0, 0 }, Neck = { -4, 0, 4 }, Leg = { 40, 0, 10 }, Legb = { -56, 0, 0 }, wing = { 0.8, -8, 0 } }), "in" },
			{ 0.9, Ten.on(rammed, { Hips = { -8, 0, 0, y = -1.45 }, Chest = { -24, 0, 0 }, Neck = { -18, 0, 0 }, Leg = { 92, 0, 10 }, Legb = { -116, 0, 0 }, wing = { 0.4, -10, 0 } }), "smooth" },
			{ 1.6, Ten.on(rammed, { Hips = { -12, 0, 0, y = -1.75 }, Chest = { -34, 0, 0 }, Neck = { -26, 0, 0 }, Leg = { 102, 0, 10 }, Legb = { -126, 0, 0 }, wing = { 0.06, -12, 0 } }), "smooth" },
		},
		faces = { { 0, "hurt" }, { 0.8, "blink" } }, cues = { { 0.1, "growl" } },
	})
	Ten.move(s, "happy", WING, {
		length = 2.4, loop = true, near = SHORT,
		poses = {
			{ 0, Ten.on(upright, { Neck = { 6, 0, 6 } }) },
			{ 1.2, Ten.on(portrait, { Neck = { 4, 0, -6 }, Chest = { 2, 0, 0 } }), "smooth" },
			{ 2.4, Ten.on(upright, { Neck = { 6, 0, 6 } }), "smooth" },
		},
		waves = Ten.beat({}, WING, 3, 1.2),
		faces = { { 0, "happy" }, { 1.2, "open" }, { 1.8, "happy" } },
	})

	-- ───── what is round it (in the size it is drawn in): smoke like the arms of something that stands behind it, and two loose swords ─────
	local function alive(c: any): number
		local now = c.clip("fall")
		return if now then 1 - Ease.at(now, 0.9, 1.4) else 1
	end
	local SMOKE: { { number } } = {
		{ -0.06, -0.52, 0.5, -0.36, 1.18, 0.2, 0.14, 0.09 }, { 0.06, 0.52, 0.46, 0.38, 1.14, 0.2, -0.14, 0.09 }, { -0.02, -0.3, 0.88, -0.1, 1.42, 0.17, 0.16, 0.1 },
		{ 0.1, 0.72, 0.26, 0.68, 0.88, 0.17, -0.14, 0.08 }, { -0.1, -0.72, 0.24, -0.66, 0.86, 0.17, 0.12, 0.08 }, { 0.02, 0.28, 0.84, 0.18, 1.36, 0.16, -0.18, 0.1 },
	}
	s:aura(function(d, t, c)
		local on = c.power * alive(c)
		if on < 0.02 then
			return
		end
		local chest: CFrame = c.bone("Chest")
		local foot = CFrame.new(c.root.Position)
		Ten.mantle(d, foot.Position, t * 0.5, 5.9, 0.92 * on, on, SMOKE)
		Strike.loose(d, foot * CFrame.new(0, 3.1, 0) * CFrame.Angles(0, t * 0.5, 0), t, 3.5, if d.low then 1 else 2, 0.92, on)
		Ten.wisps(d, foot, t, { n = 3, near = 0.8, far = 2.4, low = 5.6, high = 7.8, size = 0.5, seed = 11, period = 2.6, alpha = on })
		d:light((chest * CFrame.new(0, 1.2, -3.2)).Position, PALE, 10, 0.9 * on)
		-- the line on its eyes breathes, and throws a little of its red on the face
		d:light((c.bone("Head") * CFrame.new(0, 0.6, -1.1)).Position, Ten.RED, 3.4, (0.5 + 0.2 * math.sin(t * 3)) * on)
		-- every step cuts the ground: a thin white line under the foot that closes again
		local x = c.clip("walk")
		if x then
			for step = 0, 1 do
				local own = x % STEP + step * STEP
				local go = own / (STEP * 1.7)
				if go < 1 and not (d.low and step > 0) then
					local left = (math.floor(x / STEP) - step) % 2 == 0
					local at = foot * c.root.Rotation * CFrame.new(if left then -0.6 else 0.6, 0.07, -1) * CFrame.Angles(0, if left then 0.5 else -0.4, 0)
					local long = 2.6 * Ease.outQuint(math.min(1, go * 2))
					local a, b = at * Vector3.new(-long, 0, 0), at * Vector3.new(long, 0, 0)
					local w = 0.16 * (1 - go)
					d:beam(a:Lerp(b, 0.12), b:Lerp(a, 0.12), w, Ten.WHITE, (1 - go * go) * on, "neon")
					d:beam(a, b, w * 0.4, Ten.WHITE, (1 - go * go) * on, "neon")
				end
			end
		end
	end)
end
