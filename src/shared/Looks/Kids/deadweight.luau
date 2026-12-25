--!strict
-- Deadweight, the Kid: a small block with ram's horns that are too heavy for it, a crown of spikes, a coat cut open over a red sun,
-- and a grin. Everything round it has forgotten which way is down: stones circle at its waist, black fire stands behind it.
-- Habit: it flicks a pebble into the air, looks up after it, and the pebble comes back as if it weighed as much as a house.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Devil = require(script.Parent.Parent.Devil)
local Ten = require(script.Parent.Parent.Ten)
local Dead = require(script.Parent.Parent.Ten.Deadweight)
local Ease = Kit.Ease
local cut, bar = Devil.cut, Devil.bar
local MARK = Ten.MARK
local UP = Vector3.yAxis

local SIZE = 0.82 -- drawn larger than it is
local HIGH = 2.1 / SIZE -- how far above the ground it floats (Forms.luau)
local DARK, PALE, HOT, RED = Color3.fromHex("0B0B10"), Color3.fromHex("DADAE3"), Color3.fromHex("FFFFFF"), Ten.RED

local WING: Ten.Wing = {
	name = "Wing", root = { 0.42, 1.0, 0.42 }, wrist = { 0.92, 1.5, 0.1 },
	tips = { { 1.46, 0.42 }, { 1.8, -0.84 }, { 1.3, -2.1 }, { 0.42, -2.75 } }, bulge = { 0.24, 0.3, 0.3, 0.16 }, body = { -0.72, -1.95 },
	cut = 0.2, thick = 0.1, edge = 0.1, hooks = { { 0.42, -0.26 }, { 0.3, -0.44 }, { 0.12, -0.5 }, { 0.02, -0.46 } }, fold = { 96, 62, 30, 6 },
}

return function(s: Kit.Builder, tier: number?)
	local _ = tier
	Ten.paint(s)
	s.info.floats = true
	s.info.size = SIZE
	s.info.line = "08080B"
	s.info.change = { shell = "rock", still = true, dark = DARK, glow = PALE, hot = HOT, title = "Everything Falls Towards It" }

	-- ───── legs ─────
	s:bone("Hips", "Root", { 0, 1.36, 0 })
	s:mirror(function(side, L)
		local a = "Leg" .. L
		s:bone(a, "Hips", { side * 0.35, 0, 0 })
		s:box(a, { 0.67, 1.24, 0.72 }, { 0, -0.62, 0 }, "coal")
		s:box(a, { 0.71, 0.14, 0.8 }, { 0, -1.29, -0.02 }, "slate")
		local z = -0.385
		Ten.bolt(s, a, { { side * -0.13, -0.2 }, { side * 0.06, -0.38 }, { side * -0.1, -0.55 }, { side * 0.13, -0.79 } }, 0.085, z)
		Ten.scallop(s, a, { -0.34, -0.86, z + 0.01 }, { 0.34, -0.86, z + 0.01 }, 3, { 0, -0.13, 0 }, 0.055, "white", { d = 1 })
		Ten.scallop(s, a, { side * 0.345, -0.86, -0.36 }, { side * 0.345, -0.86, 0.36 }, 2, { 0, -0.13, 0 }, 0.055, "white", { d = 2 }, { 1, 0, 0 }, 2)
	end)
	s:box("Hips", { 1.42, 0.17, 0.79 }, { 0, 0.07, 0 }, "slate")
	-- the coat hangs behind in long points
	s:mirror(function(side, L)
		local n = "Tail" .. L
		s:bone(n, "Hips", { side * 0.42, 0.12, 0.42 }, { 12, 0, side * 9 })
		cut(s, n, { side * -0.4, 0, 0 }, { side * 0.4, 0, 0 }, { side * 0.2, -1.36, 0.02 }, 0.08, "ink")
		cut(s, n, { side * 0.44, 0, 0.02 }, { side * -0.1, -0.1, 0.02 }, { side * 0.5, -1.12, 0.04 }, 0.07, "ink")
		cut(s, n, { side * 0.3, -0.78, -0.03 }, { side * 0.48, -0.72, -0.03 }, { side * 0.22, -1.42, 0 }, 0.06, "white", { d = 1 })
		cut(s, n, { side * 0.42, -0.66, 0 }, { side * 0.54, -0.6, 0 }, { side * 0.52, -1.18, 0.03 }, 0.06, "white", { d = 2 })
	end)
	s:sway({ "TailL", "TailR" }, { stiff = 30, damp = 5, wind = 6, lift = 24 })

	-- ───── the open coat and the sun ─────
	s:bone("Chest", "Hips", { 0, 0.02, 0 })
	s:box("Chest", { 1.4, 1.36, 0.72 }, { 0, 0.68, 0 }, "ink")
	local z = -0.38
	Ten.zigzag(s, "Chest", 0.12, 1.32, 0.42, 4, z, "skin", "white", 0.055)
	for _, l in { { { 0.36, 0.72 }, { 0.09, 0.62 } }, { { -0.36, 0.72 }, { -0.09, 0.62 } }, { { 0, 0.74 }, { 0, 0.2 } }, { { 0.17, 0.44 }, { -0.17, 0.44 } } } do
		bar(s, "Chest", { l[1][1], l[1][2], z - 0.03 }, { l[2][1], l[2][2], z - 0.03 }, 0.02, 0.02, "fold", { d = 3, shadow = false, line = false })
	end
	Dead.sun(s, "Chest", { 0, 0.95 }, 0.2, z - 0.04, 0.4)
	Ten.star(s, "Hips", { 0, 0.09, -0.44 }, 0.31, "white", 45, nil, 0.62, 0.09, "pale")
	-- the collar stands up at both sides of the neck, with two pale thorns
	s:mirror(function(side)
		cut(s, "Chest", { side * 0.52, 1.34, -0.3 }, { side * 0.52, 1.34, 0.3 }, { side * 1.12, 1.62, 0.1 }, 0.1, "ink")
		bar(s, "Chest", { side * 0.5, 1.37, -0.34 }, { side * 1.36, 1.44, -0.26 }, 0.045, 0.04, "white", MARK)
		Ten.thorn(s, "Chest", { side * 0.84, 1.26, 0.2 }, { side * 1.2, 2.1, 0.06 }, 0.26, { "ash", "pale" })
		Ten.thorn(s, "Chest", { side * 1.02, 1.26, 0.3 }, { side * 1.54, 1.84, 0.2 }, 0.24, { "ash", "pale" }, { d = 2 })
	end)

	-- ───── arms: a torn sleeve, a red crack in the pale skin, a black glove with claws ─────
	s:mirror(function(side, L)
		local a, b, h = "Arm" .. L, "Arm" .. L .. "b", "Hand" .. L
		s:bone(a, "Chest", { side * 1.03, 1.12, 0 })
		s:box(a, { 0.64, 0.44, 0.7 }, { 0, 0.03, 0 }, "ink")
		s:box(a, { 0.58, 0.56, 0.62 }, { 0, -0.42, 0 }, "skin")
		s:box(a, { 0.67, 0.05, 0.73 }, { 0, 0.25, 0 }, "white", { d = 2 })
		local f = -0.36
		for i = 0, 2 do
			local x = (i - 1) * 0.32
			cut(s, a, { x - (if i == 2 then 0.16 else 0), -0.17, f + 0.03 }, { x + (if i == 0 then 0.16 else 0) + (if i == 1 then 0.12 else 0), -0.17, f + 0.03 }, { x, -0.36, f + 0.03 }, 0.05, "ink", MARK)
		end
		Ten.scallop(s, a, { -0.33, -0.34, f }, { 0.33, -0.34, f }, 2, { 0, 0.2, 0 }, 0.055, "white", nil, nil, 3)
		Ten.scallop(s, a, { side * 0.335, -0.34, -0.35 }, { side * 0.335, -0.34, 0.35 }, 2, { 0, 0.2, 0 }, 0.055, "white", { d = 2 }, { 1, 0, 0 }, 2)
		Ten.bolt(s, a, { { side * 0.08, -0.34 }, { side * -0.1, -0.5 }, { side * 0.06, -0.62 }, { side * 0.02, -0.74 } }, 0.065, -0.33)
		s:bone(b, a, { 0, -0.6, 0 })
		s:box(b, { 0.64, 0.6, 0.68 }, { 0, -0.3, 0 }, "ink")
		Ten.scallop(s, b, { -0.33, 0.02, f }, { 0.33, 0.02, f }, 2, { 0, -0.12, 0 }, 0.05, "white", { d = 2 }, nil, 2)
		if side > 0 then
			s:box(b, { 0.76, 0.17, 0.8 }, { 0, -0.16, 0 }, "steel")
		end
		s:bone(h, b, { 0, -0.58, 0 })
		for i = 0, 3 do
			local x = (i - 1.5) * 0.17
			Ten.claw(s, h, { x, 0.02, -0.24 }, { x * 1.15, -0.42, -0.36 }, 0.15, "white")
		end
		Ten.claw(s, h, { side * -0.26, 0.02, 0.05 }, { side * -0.36, -0.32, -0.06 }, 0.14, "white", { d = 2 })
		s:socket(h, h, { 0, -0.2, -0.1 })
	end)

	-- ───── the head ─────
	s:bone("Neck", "Chest", { 0, 1.35, 0 })
	s:bone("Head", "Neck", { 0, 0, 0 })
	Dead.head(s)

	-- ───── wings ─────
	s:mirror(function(side, L)
		Ten.wing(s, "Chest", side, L, WING)
	end)
	s:socket("Heart", "Chest", { 0, 0.95, -0.5 })

	-- ───── animation ─────
	local hang: Ten.Pose = {
		Root = { 0, 0, 0 }, Hips = { 0, 0, 0 }, Chest = { -2, 0, 0 }, Neck = { 2, 0, 0 }, LegL = { -4, 0, -3 }, LegR = { 5, 0, 3 },
		ArmL = { 8, 0, -20 }, ArmLb = { 26, 0, 6 }, HandL = { -8, 0, 0 }, ArmR = { 16, 0, 22 }, ArmRb = { 52, 0, -10 }, HandR = { -14, 0, 0 }, wing = { 1, 0, 6 },
	}
	local function hover(k: number): { any }
		return { { "Hips", "y", 0.09 * k, 2, 0 }, { "Hips", "rx", 2, 4, 0.2 }, { "Chest", "rx", 2, 2, 0.15 }, { "ArmL", "rz", 4, 2, 0.3 }, { "ArmR", "rz", 4, 2, 0.8 }, { "LegL", "rx", 5, 2, 0.35 }, { "LegR", "rx", 5, 2, 0.6 } }
	end

	-- it hangs in the air, turns a little to each side, and its wings beat slowly
	Ten.move(s, "idle", WING, {
		length = 4, loop = true,
		poses = {
			{ 0, hang },
			{ 1.0, { Hips = { 0, 14, 3 }, Neck = { 0, 10, 4 } } },
			{ 2.2, { Hips = { 0, -4, -2 }, Neck = { 4, -6, -5 }, ArmR = { 22, 0, 18 }, ArmRb = { 62, 0, -12 } } },
			{ 3.1, { Hips = { 0, -14, -3 }, Neck = { 0, -10, 2 } } },
			{ 4, hang },
		},
		waves = Ten.beat(hover(1), WING, 9, 2),
		faces = { { 0, "open" }, { 1.5, "blink" }, { 1.62, "open" }, { 3.4, "blink" }, { 3.52, "open" } },
	})

	-- the heavy pebble. PEBBLE below says when it leaves the hand and when it is back
	local thrown = { 0, -26, 20 }
	Ten.move(s, "trick", WING, {
		length = 3.1, fade = 0.12,
		poses = {
			{ 0, hang },
			-- it finds something in its hand
			{ 0.32, Ten.on(hang, { Chest = { -8, 10, 0 }, Neck = { -14, 18, -10 }, ArmR = { 46, -24, 16 }, ArmRb = { 88, 0, -30 }, HandR = { 30, 0, 0 }, wing = { 0.92, -6, 8 } }), "smooth" },
			-- crouches in the air
			{ 0.68, Ten.on(hang, { Hips = { -16, 14, 10, y = -0.3 }, Chest = { -26, 12, 4 }, Neck = { -10, 6, 0 }, LegL = { 34, 0, -4 }, LegR = { 44, 0, 4 }, ArmR = { -14, 0, 26 }, ArmRb = { 100, 0, -20 }, ArmL = { 20, 0, -30 }, wing = { 0.7, -26, 12 } }), "smooth" },
			-- and flicks it up over its left shoulder
			{ 0.84, Ten.on(hang, { Hips = { 12, -10, -8, y = 0.34 }, Chest = { 16, -14, -4 }, Neck = { 30, 24, 0 }, LegL = { -12, 0, -6 }, LegR = { -18, 0, 6 }, ArmR = { 168, 0, 16 }, ArmRb = { 14, 0, 0 }, HandR = { -20, 0, 0 }, ArmL = { -10, 0, -36 }, wing = { 1.06, 34, -4 } }), "out" },
			-- looks up after it
			{ 1.42, Ten.on(hang, { Hips = { 8, 10, -4, y = 0.16 }, Chest = { 8, 8, 0 }, Neck = { 34, 26, 4 }, ArmR = { 96, -10, 30 }, ArmRb = { 74, 0, -10 }, HandR = { 0, 0, 0 }, ArmL = { 10, 0, -34 }, ArmLb = { 40, 0, 0 }, wing = { 1.04, 24, 2 } }), "smooth" },
			{ 1.6, Ten.on(hang, { Hips = { 6, 14, -2, y = 0.02 }, Chest = { -4, 10, 0 }, Neck = { 6, 22, 0 }, ArmR = { 70, -10, 34 }, ArmRb = { 80, 0, 0 }, wing = { 1, 14, 6 } }), "in" },
			-- the pebble lands. It is thrown into the air and laughs with its legs up
			{ 1.74, Ten.on(hang, { Hips = { thrown[1] + 24, thrown[2], thrown[3] * -1, x = 0.7, y = 0.95, z = 0.2 }, Chest = { 10, 0, 4 }, Neck = { 10, 10, 6 }, LegL = { 52, 0, -14 }, LegR = { 76, 0, 12 }, ArmR = { 70, 0, 66 }, ArmRb = { 34, 0, 0 }, ArmL = { 60, 0, -70 }, ArmLb = { 34, 0, 0 }, wing = { 1.04, -14, -10 } }), "out" },
			{ 2.0, Ten.on(hang, { Hips = { 12, 4, -6, x = 0.55, y = 0.86, z = 0.1 }, Chest = { 4, 0, 0 }, Neck = { 12, 6, 4 }, LegL = { 40, 0, -10 }, LegR = { 58, 0, 10 }, ArmR = { 40, 0, 58 }, ArmRb = { 50, 0, 0 }, ArmL = { 40, 0, -60 }, ArmLb = { 50, 0, 0 }, wing = { 1, 10, 4 } }), "smooth" },
			{ 2.4, Ten.on(hang, { Hips = { 0, 6, 0, x = 0.2, y = 0.3 }, Neck = { 0, 4, -4 }, LegL = { 10, 0, -4 }, LegR = { 18, 0, 4 }, ArmR = { 20, 0, 34 }, ArmL = { 14, 0, -32 }, wing = { 1, -6, 6 } }), "smooth" },
			{ 3.1, hang, "smooth" },
		},
		faces = { { 0, "open" }, { 0.2, "blink" }, { 0.32, "open" }, { 1.62, "angry" }, { 1.96, "happy" }, { 2.3, "open" } },
		cues = { { 1.6, "deadweight.pebble" } },
	})

	-- after its master: it leans into the wind, arms swept back, and the wings beat right up over its head
	local fly: Ten.Pose = {
		Hips = { -16, 0, 0 }, Chest = { -8, 0, 0 }, Neck = { 20, 0, 0 }, LegL = { -14, 0, -4 }, LegR = { -22, 0, 4 },
		ArmL = { -26, 0, -26 }, ArmLb = { 18, 0, 0 }, HandL = { -10, 0, 0 }, ArmR = { -30, 0, 28 }, ArmRb = { 22, 0, 0 }, HandR = { -10, 0, 0 }, wing = { 0.96, 62, 6 },
	}
	Ten.move(s, "walk", WING, {
		length = 1.3, loop = true,
		poses = {
			{ 0, fly },
			{ 0.4, Ten.on(fly, { Hips = { -20, 6, 4, y = 0.16 }, wing = { 1.04, -10, -10 }, ArmL = { -20, 0, -20 }, ArmR = { -24, 0, 22 } }), "smooth" },
			{ 0.62, Ten.on(fly, { Hips = { -18, 4, 2, y = 0.2 }, wing = { 0.86, -16, 4 } }) },
			{ 1.3, fly, "smooth" },
		},
		waves = { { "LegL", "rx", 6, 0.65, 0 }, { "LegR", "rx", 6, 0.65, 0.3 }, { "Neck", "rz", 4, 1.3, 0.2 }, { "Hips", "rz", 4, 1.3, 0 } },
		faces = { { 0, "open" } },
	})

	-- pleased: it laughs, kicks and beats its wings
	Ten.move(s, "happy", WING, {
		length = 1.2, loop = true,
		poses = {
			{ 0, Ten.on(hang, { Hips = { 10, 0, 6, y = 0.1 }, Neck = { 14, 0, 6 }, LegL = { 40, 0, -8 }, LegR = { 10, 0, 8 }, Arm = { 40, 0, 62 }, Armb = { 46, 0, 0 }, wing = { 1, 22, 0 } }) },
			{ 0.6, Ten.on(hang, { Hips = { 6, 0, -6, y = 0.3 }, Neck = { 8, 0, -6 }, LegL = { 10, 0, -8 }, LegR = { 40, 0, 8 }, Arm = { 60, 0, 70 }, Armb = { 30, 0, 0 }, wing = { 1, -14, 4 } }), "smooth" },
			{ 1.2, Ten.on(hang, { Hips = { 10, 0, 6, y = 0.1 }, Neck = { 14, 0, 6 }, LegL = { 40, 0, -8 }, LegR = { 10, 0, 8 }, Arm = { 40, 0, 62 }, Armb = { 46, 0, 0 }, wing = { 1, 22, 0 } }), "smooth" },
		},
		faces = { { 0, "happy" }, { 0.6, "angry" } },
	})

	-- a fight begins: it lets its wings sink and opens its claws, and looks at you until the hole shuts over it
	Ten.move(s, "turn", WING, {
		length = 1.1, hold = true,
		poses = {
			{ 0, hang },
			{ 0.26, Ten.on(hang, { Hips = { 6, 0, 0, y = 0.2 }, Chest = { 10, 0, 0 }, Neck = { 6, 0, 0 }, Leg = { -8, 0, 6 }, Arm = { 14, 0, 30 }, Armb = { 40, 0, 0 }, wing = { 1.04, 10, -6 } }), "out" },
			{ 0.56, Ten.on(hang, { Hips = { 2, 0, 0, y = 0.34 }, Chest = { 2, 0, 0 }, Neck = { -4, 0, 0 }, Leg = { -4, 0, 5 }, Arm = { 10, 0, 26 }, Armb = { 28, 0, 0 }, Hand = { -16, 0, 0 }, wing = { 0.98, -4, 30 } }), "smooth" },
			{ 1.1, Ten.on(hang, { Hips = { 0, 0, 0, y = 0.4 }, Chest = { -2, 0, 0 }, Neck = { -6, 0, 0 }, Leg = { -2, 0, 4 }, Arm = { 8, 0, 30 }, Armb = { 24, 0, 0 }, Hand = { -20, 0, 0 }, wing = { 0.94, -6, 36 } }) },
		},
		waves = { { "Chest", "rz", 0.8, 0.09, 0 } },
		faces = { { 0, "open" }, { 0.5, "angry" } },
	})

	-- the fight is over: it tumbles out of the dark, catches itself, and grins
	Ten.move(s, "back", WING, {
		length = 0.7,
		poses = {
			{ 0, Ten.on(hang, { Hips = { 0, 180, 0, y = 0.5 }, Chest = { -30, 0, 0 }, Leg = { 60, 0, 6 }, Arm = { 50, -30, 0 }, Armb = { 100, 0, 0 }, wing = { 0.3, -20, 0 } }) },
			{ 0.26, Ten.on(hang, { Hips = { 10, 360, 0, y = 0.4 }, Chest = { 12, 0, 0 }, Leg = { 10, 0, 16 }, Arm = { 40, 0, 80 }, Armb = { 20, 0, 0 }, wing = { 1.1, 30, 0 } }), "out" },
			{ 0.46, Ten.on(hang, { Hips = { 0, 360, 0, y = -0.12 }, wing = { 1, -10, 6 } }), "smooth" },
			{ 0.7, Ten.on(hang, { Hips = { 0, 360, 0 } }) },
		},
		faces = { { 0, "blink" }, { 0.26, "open" } },
	})

	-- ───── what floats round it ─────
	s:aura(function(d, t, c)
		local on = c.power
		local chest: CFrame = c.bone("Chest")
		local root: CFrame = c.root
		Dead.fire(d, (chest * CFrame.new(0, 0.7, 0)).Position, t, 1, on)
		local foot = CFrame.new(root.Position)
		Ten.wisps(d, foot, t, { n = 4, near = 0.5, far = 1.7, low = 3.7, high = 5.7, size = 0.44, seed = 3, alpha = on })
		Ten.stones(d, foot * CFrame.Angles(0.06, 0, -0.08), t, { n = 8, near = 1.75, far = 2.6, low = 0.9, high = 2.4, size = 0.5, spin = 0.62, seed = 8, rise = on })
		d:light((chest * CFrame.new(0, 0.9, -1.4)).Position, PALE, 7, 0.55 * on)
		if c.clip("walk") then
			-- the wind goes past it in white lines
			local look = root.LookVector
			for i = 1, if d.low then 3 else 7 do
				local own = t * 1.9 + i * 0.381
				local x, k = own % 1, math.floor(own)
				local p = root * Vector3.new((Ease.rand(k * 3 + i) - 0.5) * 6.4, Ease.rand(k * 7 + i) * 5 - 0.4, 0) + look * (4.2 - 8.4 * x)
				local long = look * -(1.0 + Ease.rand(k + i))
				d:lick(p, p + long * 0.33, p + long * 0.66, p + long, 0.07, 0.0, Ten.RIM, Ten.SOLID, math.sin(x * math.pi) * 0.9 * on, "hard")
			end
		end
	end)

	-- the pebble: out of the hand, up, and down again with the weight of a house
	local PEBBLE = { show = 0.28, off = 0.8, top = 1.3, fall = 1.5, hit = 1.6, stop = 3.1 }
	s:aura(function(d, t, c)
		local x = c.clip("trick")
		if not x or x > PEBBLE.stop then
			return
		end
		local on = c.power
		local root: CFrame = c.root
		local hand = (c.bone("HandR") * CFrame.new(0, -0.3, -0.2)).Position
		local ground = root * Vector3.new(-2.7, -HIGH, -2.2)
		local high = root * Vector3.new(-2.5, 4.3, -1.8)
		if x > PEBBLE.show and x < PEBBLE.hit then
			local at, size = hand, 0.2 * Ease.back(Ease.at(x, PEBBLE.show, 0.45))
			if x > PEBBLE.off then
				local y = Ease.outCubic(Ease.at(x, PEBBLE.off, PEBBLE.top))
				at = hand:Lerp(high, y) + UP * 0.5 * math.sin(y * math.pi)
				size = 0.2 + 0.36 * y
				if x > PEBBLE.fall then
					at = high:Lerp(ground, Ease.inQuad(Ease.at(x, PEBBLE.fall, PEBBLE.hit)))
				end
			end
			Ten.stone(d, CFrame.new(at) * CFrame.Angles(t * 3, t * 4, 0), size, RED)
			if x > 0.9 then
				-- something has taken hold of it
				local face = CFrame.lookAt(at, d.eye.Position) * CFrame.Angles(math.rad(90), 0, 0)
				local y = Ease.at(x, 0.9, 1.2)
				local fade = 1 - Ease.at(x, PEBBLE.fall, PEBBLE.hit)
				d:ring(face, 0.62 * Ease.back(y) + 0.05 * math.sin(t * 20), 0.045, RED, 0.9 * fade * on)
				d:ring(face, 0.5 + 0.7 * (1 - y), 0.025, RED, 0.6 * y * fade * on)
				Ten.rays(d, at, 0.75, 0.35, 9, t * 2, (x * 2.4) % 1, 0.05, fade * on)
			end
		end
		if x > PEBBLE.fall - 0.04 and x < PEBBLE.hit + 0.16 then
			local fade = 1 - Ease.at(x, PEBBLE.hit, PEBBLE.hit + 0.16)
			for i = -2, 2 do
				local p = ground + root.RightVector * i * 0.16
				local top = p + UP * (8 - math.abs(i) * 1.1)
				d:lick(top, top:Lerp(p, 0.3), top:Lerp(p, 0.7), p, 0.02, if i == 0 then 0.3 else 0.12, if i % 2 == 0 then Ten.RIM else Ten.REDS, Ten.SOLID, fade * Ease.at(x, PEBBLE.fall - 0.04, PEBBLE.fall + 0.02) * on, "hard")
			end
		end
		if x > PEBBLE.hit then
			Ten.crash(d, ground, x - PEBBLE.hit, { size = 1, seed = 4, stay = PEBBLE.stop - PEBBLE.hit, low = d.low }, on)
			-- there it lies, as if nothing had happened
			Ten.stone(d, CFrame.new(ground + UP * 0.6) * CFrame.Angles(0.4, 0.9, 0.2), 0.6 * (1 - Ease.at(x, 2.7, 3.05)), RED)
		end
	end)
end
