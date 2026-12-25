--!strict
-- Halfpast, the Kid: silver hair, a striped waistcoat, a monocle that is a clock, and wings of clock hands in front of a dial. One hand
-- wears a white glove, the other one has come out of time and drifts beside its sleeve in splinters.
-- Habit: gears fall out of the air, it snaps its fingers, and they hang still until it is bored with them.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Devil = require(script.Parent.Parent.Devil)
local Ten = require(script.Parent.Parent.Ten)
local Half = require(script.Parent.Parent.Ten.Halfpast)
local Ease = Kit.Ease
local bar = Devil.bar
local MARK = Ten.MARK

local SIZE = 0.82 -- drawn larger than it is
local HIGH = 2.1 / SIZE -- how far above the ground it floats (Forms.luau)
local PALE = Color3.fromHex("DADAE3")

local FAN: Half.Fan = {
	name = "Wing", root = { 0.16, 1.0, 0.62 }, edge = 0.05, up = 84,
	blades = { { 78, 2.88, 0 }, { 57, 3.56, 0.42 }, { 38, 3.79, 0 }, { 18, 3.45, 0.42 }, { 1, 3.10, 0 }, { -19, 2.53, 0.38 } },
}
local WING = Half.wing(FAN)

return function(s: Kit.Builder, tier: number?)
	local _ = tier
	Half.paint(s)
	s.info.floats = true
	s.info.size = SIZE
	s.info.line = "08080B"
	s.info.change = { shell = "plate", still = true, dark = Color3.fromHex("0B0B10"), glow = Color3.fromHex("DADAE3"), hot = Color3.fromHex("FFFFFF"), title = "It Is Already Too Late" }

	-- ───── legs ─────
	s:bone("Hips", "Root", { 0, 1.36, 0 })
	s:mirror(function(side, L)
		local a = "Leg" .. L
		s:bone(a, "Hips", { side * 0.35, 0, 0 })
		s:box(a, { 0.67, 1.24, 0.72 }, { 0, -0.62, 0 }, "trousers")
		s:box(a, { 0.72, 0.18, 0.82 }, { 0, -1.27, -0.03 }, "ink")
		local z = -0.375
		Devil.line(s, a, { { -0.34, -0.98, z }, { -0.16, -1.08, z }, { 0, -0.98, z }, { 0.16, -1.08, z }, { 0.34, -0.98, z } }, 0.055, 0.055, 0.05, "white", MARK)
		bar(s, a, { side * 0.345, -0.98, -0.36 }, { side * 0.345, -0.98, 0.36 }, 0.05, 0.05, "white", { d = 2, shadow = false, line = false }, { 1, 0, 0 })
	end)
	s:box("Hips", { 1.42, 0.16, 0.79 }, { 0, 0.07, 0 }, "ink")

	-- ───── the coat ─────
	s:bone("Chest", "Hips", { 0, 0.02, 0 })
	s:box("Chest", { 1.4, 1.36, 0.72 }, { 0, 0.68, 0 }, "ink")
	Half.vest(s, "Chest", 0.6, 0.716, -0.37)
	s:bone("Dial", "Chest", { 0, 1.28, 0.95 })
	Half.dial(s, "Dial", 1.56, 15)

	-- ───── arms: a glove with three black studs on the right, on the left only claws and what is left of a hand ─────
	s:mirror(function(side, L)
		local a, b, h = "Arm" .. L, "Arm" .. L .. "b", "Hand" .. L
		s:bone(a, "Chest", { side * 1.03, 1.12, 0 })
		s:box(a, { 0.66, 0.96, 0.72 }, { 0, -0.18, 0 }, "ink")
		s:bone(b, a, { 0, -0.6, 0 })
		s:box(b, { 0.68, 0.3, 0.74 }, { 0, -0.08, 0 }, "ink")
		s:box(b, { 0.74, 0.075, 0.8 }, { 0, -0.2, 0 }, "white")
		s:box(b, { 0.7, 0.14, 0.76 }, { 0, -0.3, 0 }, "ink")
		s:box(b, { 0.76, 0.08, 0.82 }, { 0, -0.41, 0 }, "white")
		s:bone(h, b, { 0, -0.46, 0 })
		if side > 0 then
			s:soft(h, { 0.66, 0.5, 0.66 }, { 0, -0.24, 0 }, "white", 0.06)
			for i = -1, 1 do
				Half.kite(s, h, { i * 0.2, -0.1, -0.35 }, { i * 0.2, -0.32, -0.35 }, 0.15, 0.5, "hair", 0.09, MARK)
				Ten.thorn(s, h, { i * 0.2, -0.44, -0.2 }, { i * 0.23, -0.74, -0.32 }, 0.15, { "steel" }, { d = 2 })
			end
		else
			s:box(h, { 0.6, 0.08, 0.66 }, { 0, -0.03, 0 }, "ink")
			for i = 0, 3 do
				local x = (i - 1.5) * 0.17
				Ten.thorn(s, h, { x, 0.02, -0.24 }, { x * 1.15, -0.34, -0.36 }, 0.15, { "steel" })
			end
		end
		s:socket(h, h, { 0, -0.3, -0.1 })
	end)

	-- ───── the head, the wings ─────
	s:bone("Neck", "Chest", { 0, 1.35, 0 })
	s:bone("Head", "Neck", { 0, 0, 0 })
	Half.head(s)
	s:mirror(function(side, L)
		Half.fan(s, "Chest", side, L, FAN)
	end)
	s:socket("Heart", "Chest", { 0, 0.95, -0.5 })

	-- ───── animation ─────
	local hang: Ten.Pose = {
		Root = { 0, 0, 0 }, Hips = { 0, 0, 0 }, Chest = { -2, 0, 0 }, Neck = { 2, 0, 0 }, LegL = { -4, 0, -3 }, LegR = { 5, 0, 3 },
		ArmL = { 4, 0, -12 }, ArmLb = { 10, 0, 2 }, HandL = { -4, 0, 0 }, ArmR = { 8, 0, 13 }, ArmRb = { 22, 0, -4 }, HandR = { -8, 0, 0 }, wing = { 1, 0, 6 },
	}
	-- leaning back in the air with the glove held up, as if the time lay on it
	local show = Ten.on(hang, { Hips = { 0, -6, 9 }, Chest = { 0, -4, 2 }, Neck = { 2, 4, -5 }, LegL = { 0, 0, -2 }, LegR = { 8, 0, 5 }, ArmR = { 30, 0, 55 }, ArmRb = { 116, 0, 34 }, HandR = { -26, 0, 0 }, ArmL = { 6, 0, -8 } })
	local cross = Ten.on(hang, { Hips = { 0, 16, 0 }, Chest = { -3, 8, 0 }, Neck = { 2, -10, 2 }, LegL = { -6, 0, -4 }, LegR = { 8, 0, 4 }, ArmR = { 34, 0, 10 }, ArmRb = { 74, 0, -52 }, HandR = { 6, 0, 0 }, ArmL = { 0, 0, -12 } })
	local function hover(k: number): { any }
		return { { "Hips", "y", 0.09 * k, 2, 0 }, { "Hips", "rx", 2, 4, 0.2 }, { "Chest", "rx", 2, 2, 0.15 }, { "ArmL", "rz", 3, 2, 0.3 }, { "LegL", "rx", 5, 2, 0.35 }, { "LegR", "rx", 5, 2, 0.6 } }
	end
	Ten.move(s, "idle", WING, {
		length = 4, loop = true,
		poses = {
			{ 0, show },
			{ 1.0, Ten.on(show, { Hips = { 0, -2, 7 }, Neck = { 0, 8, -3 }, HandR = { -10, 0, 0 } }) },
			{ 1.8, Ten.on(hang, { Hips = { 0, 4, 0 } }), "smooth" },
			{ 2.5, cross, "smooth" },
			{ 3.2, Ten.on(cross, { Hips = { 0, 12, 1 }, Neck = { 6, -12, 5 } }) },
			{ 4, show, "smooth" },
		},
		waves = Ten.beat(hover(1), WING, 3, 2),
		faces = { { 0, "open" }, { 1.5, "blink" }, { 1.62, "open" }, { 3.4, "blink" }, { 3.52, "open" } },
	})

	-- the stopped fall. STOP below says when the gears hang still and when they may go on
	local up = Ten.on(hang, { Hips = { 2, -4, 2, y = 0.1 }, Chest = { 2, -6, 0 }, Neck = { 8, 6, -3 }, ArmR = { 44, 0, 50 }, ArmRb = { 112, 0, 28 }, HandR = { -20, 0, 0 } })
	local look = Ten.on(hang, { Hips = { 0, 30, 0, y = 0.06 }, Chest = { -2, 12, 0 }, Neck = { 2, 14, 3 }, ArmR = { 30, 0, 16 }, ArmRb = { 66, 0, -16 }, HandR = { 4, 0, 0 }, ArmL = { -4, 0, -16 } })
	local near = Ten.on(hang, { Hips = { 2, -8, 2, y = 0.04 }, Chest = { 0, -4, 0 }, Neck = { 0, 4, -6 }, ArmR = { 38, 0, 44 }, ArmRb = { 116, 0, 24 }, HandR = { -20, 0, 0 } })
	Ten.move(s, "trick", WING, {
		length = 2.8, fade = 0.12,
		poses = {
			{ 0, hang },
			{ 0.32, up, "smooth" },
			{ 0.7, Ten.on(up, { ArmR = { 54, 0, 54 }, ArmRb = { 118, 0, 30 }, HandR = { -36, 0, 0 }, Neck = { 12, 6, -4 } }) },
			-- it snaps its fingers
			{ 0.8, Ten.on(up, { Hips = { -4, -8, 3, y = -0.06 }, Chest = { -8, -10, 0 }, Neck = { 2, 10, -2 }, ArmR = { 62, 0, 40 }, ArmRb = { 78, 0, 8 }, HandR = { 24, 0, 0 }, wing = { 1.04, 6, -6 } }), "out" },
			{ 1.1, look, "smooth" },
			{ 1.42, Ten.on(look, { Neck = { 4, 20, 5 } }) },
			{ 1.72, near, "smooth" },
			{ 2.05, Ten.on(near, { Neck = { 0, 0, -9 }, HandR = { -30, 0, 0 } }) },
			-- and lets go
			{ 2.16, Ten.on(cross, { Hips = { -2, 4, -2, y = -0.05 }, Neck = { -6, -4, 4 }, ArmR = { 38, 0, 6 }, ArmRb = { 92, 0, -50 } }), "out" },
			{ 2.44, Ten.on(cross, { Hips = { 0, 6, -2 }, Neck = { -4, -6, 5 }, ArmR = { 36, 0, 8 }, ArmRb = { 86, 0, -50 } }) },
			{ 2.8, hang, "smooth" },
		},
		faces = { { 0, "open" }, { 0.8, "angry" }, { 1.0, "open" }, { 2.12, "blink" }, { 2.62, "open" } },
		cues = { { 0.22, "halfpast.tick" }, { 0.5, "halfpast.tock" }, { 0.8, "halfpast.stop" }, { 2.3, "halfpast.stick" } },
	})

	-- after its master: it leans into the way, sleeves behind it, the blades of its wings laid back
	local fly: Ten.Pose = {
		Hips = { -12, 0, 6 }, Chest = { -6, 0, 0 }, Neck = { 14, 0, -3 }, LegL = { -14, 0, -4 }, LegR = { -20, 0, 4 },
		ArmL = { -22, 0, -18 }, ArmLb = { 14, 0, 0 }, HandL = { -8, 0, 0 }, ArmR = { -24, 0, 20 }, ArmRb = { 20, 0, 0 }, HandR = { -8, 0, 0 }, wing = { 0.94, 4, 34 },
	}
	Ten.move(s, "walk", WING, {
		length = 1.2, loop = true,
		poses = {
			{ 0, fly },
			{ 0.6, Ten.on(fly, { Hips = { -15, 4, 2, y = 0.12 }, wing = { 1, -2, 26 } }), "smooth" },
			{ 1.2, fly, "smooth" },
		},
		waves = { { "LegL", "rx", 6, 0.6, 0 }, { "LegR", "rx", 6, 0.6, 0.3 }, { "Neck", "rz", 3, 1.2, 0.2 }, { "ArmL", "rx", 5, 0.6, 0.1 }, { "ArmR", "rx", 5, 0.6, 0.4 } },
		faces = { { 0, "open" } },
	})

	-- pleased: it bows, one arm across its waistcoat
	Ten.move(s, "happy", WING, {
		length = 1.6, loop = true,
		poses = {
			{ 0, Ten.on(cross, { Hips = { 4, 0, 3, y = 0.1 }, Neck = { 8, 0, 4 }, ArmL = { 20, 0, -56 }, ArmLb = { 20, 0, 0 } }) },
			{ 0.7, Ten.on(cross, { Hips = { -26, 0, 0, y = 0 }, Chest = { -16, 0, 0 }, Neck = { 14, 0, -3 }, LegL = { 10, 0, -4 }, LegR = { 28, 0, 4 }, ArmL = { -20, 0, -62 }, ArmLb = { 14, 0, 0 }, wing = { 1.02, 6, 0 } }), "smooth" },
			{ 1.6, Ten.on(cross, { Hips = { 4, 0, 3, y = 0.1 }, Neck = { 8, 0, 4 }, ArmL = { 20, 0, -56 }, ArmLb = { 20, 0, 0 } }), "smooth" },
		},
		faces = { { 0, "happy" }, { 0.4, "blink" }, { 1.1, "happy" } },
	})

	-- a fight begins: it looks at the time, finds that it is late enough, and holds its glove out into the dark
	Ten.move(s, "turn", WING, {
		length = 1.1, hold = true,
		poses = {
			{ 0, hang },
			{ 0.3, Ten.on(show, { Hips = { 2, -8, 6, y = 0.16 }, Neck = { -4, 20, 0 } }), "smooth" },
			{ 0.62, Ten.on(hang, { Hips = { 4, 0, 0, y = 0.3 }, Chest = { 6, 0, 0 }, Neck = { -2, 0, 0 }, Arm = { 40, 0, 46 }, Armb = { 40, 0, 0 }, Hand = { -20, 0, 0 }, wing = { 1.04, 4, -4 } }), "smooth" },
			{ 1.1, Ten.on(hang, { Hips = { 0, 0, 0, y = 0.4 }, Chest = { -2, 0, 0 }, Neck = { -4, 0, 0 }, Arm = { 52, 0, 34 }, Armb = { 60, 0, -14 }, Hand = { -10, 0, 0 }, wing = { 0.5, 0, 20 } }) },
		},
		faces = { { 0, "open" }, { 0.62, "blink" }, { 0.8, "angry" } },
	})

	-- the fight is over: it steps out of the dark, shakes its sleeves straight and smiles
	Ten.move(s, "back", WING, {
		length = 0.7,
		poses = {
			{ 0, Ten.on(cross, { Hips = { -30, 180, 0, y = 0.4 }, Chest = { -24, 0, 0 }, wing = { 0.2, 0, 10 } }) },
			{ 0.28, Ten.on(hang, { Hips = { 8, 360, 0, y = 0.3 }, Chest = { 10, 0, 0 }, Arm = { 20, 0, 62 }, Armb = { 20, 0, 0 }, wing = { 1.08, 6, -6 } }), "out" },
			{ 0.48, Ten.on(hang, { Hips = { 0, 360, 0, y = -0.1 } }), "smooth" },
			{ 0.7, Ten.on(hang, { Hips = { 0, 360, 0 } }) },
		},
		faces = { { 0, "blink" }, { 0.26, "open" } },
	})

	-- ───── what floats round it ─────
	s:aura(function(d, t, c)
		local on = c.power
		local chest: CFrame, head: CFrame, root: CFrame = c.bone("Chest"), c.bone("Head"), c.root
		Half.second(d, c.bone("Dial"), t, 1.56, on)
		Half.monocle(d, head, t, 1, on)
		-- what is left of its other hand
		local hand: CFrame = c.bone("HandL")
		Half.bits(d, hand * CFrame.new(-0.14, -0.86, -0.1), t, { n = 7, near = 0.05, far = 0.42, low = -0.5, high = 0.55, size = 0.24, seed = 5, spin = 0.5, drift = 0.07 }, on)
		local face = CFrame.lookAt((hand * CFrame.new(-0.72, -0.8, -0.1)).Position + Vector3.yAxis * 0.06 * math.sin(t * 1.7), d.eye.Position) * CFrame.Angles(0, 0, math.pi / 4)
		d:box(face * CFrame.new(0, 0, 0.03), Vector3.new(0.25, 0.25, 0.02), Ten.WHITE, on, "neon")
		d:box(face, Vector3.new(0.18, 0.18, 0.03), Ten.BLACK[1], on, "neon")
		local foot = CFrame.new(root.Position)
		Ten.wisps(d, foot, t, { n = 3, near = 0.3, far = 1.1, low = 4.5, high = 5.8, size = 0.4, seed = 3, alpha = on })
		d:light((chest * CFrame.new(0, 0.9, -1.8)).Position, PALE, 8, 0.8 * on)
		if c.clip("walk") then
			-- the seconds it leaves behind: a ring that opens round it, and white lines
			local x = (t / 1.2) % 1
			local at = CFrame.lookAt((chest * CFrame.new(0, 0.5, 0.4)).Position, d.eye.Position) * CFrame.Angles(math.rad(90), 0, 0)
			d:ring(at, 0.8 + 3.4 * Ease.outCubic(x), 0.07 * (1 - x) + 0.015, Ten.WHITE, (1 - x * x) * 0.85 * on)
			local way = root.LookVector
			for i = 1, if d.low then 3 else 7 do
				local own = t * 1.7 + i * 0.381
				local y, k = own % 1, math.floor(own)
				local p = root * Vector3.new((Ease.rand(k * 3 + i) - 0.5) * 6.4, Ease.rand(k * 7 + i) * 5 - 0.4, 0) + way * (4.2 - 8.4 * y)
				local long = way * -(0.8 + Ease.rand(k + i))
				d:lick(p, p + long * 0.33, p + long * 0.66, p + long, 0.07, 0, Ten.RIM, Ten.SOLID, math.sin(y * math.pi) * 0.9 * on, "hard")
			end
		end
	end)

	-- the gears: out of the air, stopped at the height of its eyes, and down on the ground when it lets go
	local STOP = { at = 0.8, go = 2.12, land = 2.32, gone = 2.8 }
	-- { right, up, front, size, how it lies }, seen from it
	local GEARS = {
		{ 4.3, 3.5, 0.6, 0.62, 0.2 }, { 3.2, 3.4, -0.9, 0.5, 0.9 }, { 2.3, 2.4, 1.3, 0.44, 1.5 }, { -0.2, 5.0, -0.9, 0.48, 1.3 }, { -1.3, 4.3, 0.7, 0.5, 1.1 },
		{ -2.4, 3.5, -0.8, 0.46, 0.3 }, { -3.4, 3.3, 0.7, 0.7, 0.05 }, { -4.6, 2.8, -0.3, 0.52, 0.7 }, { 1.1, 0.3, 2.4, 0.62, 0.25 },
	}
	s:aura(function(d, t, c)
		local x = c.clip("trick")
		if not x or x < 0.1 or x > STOP.gone then
			return
		end
		local on = c.power
		local root: CFrame = c.root
		local floor = root * CFrame.new(0, -HIGH + 0.05, 0)
		for i, g in GEARS do
			if d.low and i % 2 == 0 then
				continue
			end
			local rest = Vector3.new(g[1], g[2], -g[3])
			local from = 0.12 + 0.035 * i
			local fall = Ease.inQuad(Ease.at(x, from, STOP.at))
			local high = rest.Y + 6.5 * (1 - fall)
			local drop = Ease.inQuad(Ease.at(x, STOP.go, STOP.land))
			local low = -HIGH + g[4] * 0.95
			high = high + (low - high) * drop
			local after = x - STOP.land
			if after > 0 then
				high += 0.5 * math.max(0, math.sin(math.min(1, after / 0.22) * math.pi)) * (1 - Ease.at(after, 0, 0.22) * 0.5)
			end
			local size = 1.08 * g[4] * math.min(1, (x - from) * 9) * (1 - Ease.at(x, STOP.gone - 0.16, STOP.gone))
			if size < 0.03 then
				continue
			end
			-- it turns while it falls, and stands still with time
			local turn = i * 1.3 + (math.min(x, STOP.at) + math.max(0, math.min(x, STOP.land) - STOP.go)) * 9
			local at = root * CFrame.new(rest.X, high, rest.Z)
			local cf = at * CFrame.Angles(0, i * 0.8, math.rad(90) - g[5]) * CFrame.Angles(0, turn, 0)
			Half.gear(d, cf, size, size * 0.34, if i % 2 == 1 then nil else Color3.fromHex("8B8C98"), if i % 2 == 1 then nil else Color3.fromHex("2A2B33"), on)
			local p = at.Position
			if x < STOP.at or (x > STOP.go and x < STOP.land) then
				-- a trail of light over it
				local long = 2.6 * (if x < STOP.at then math.min(1, fall * 1.6 + 0.2) else drop)
				d:lick(p, p + Vector3.yAxis * long * 0.33, p + Vector3.yAxis * long * 0.66, p + Vector3.yAxis * long, size * 1.2, 0, Ten.RIM, { 0.7, 0.4, 0 }, 0.6 * on, "soft")
			end
			if x > STOP.at then
				local ring = CFrame.lookAt(p, d.eye.Position) * CFrame.Angles(math.rad(90), 0, 0)
				local grow = Ease.back(Ease.at(x, STOP.at, STOP.at + 0.16))
				d:ring(ring, g[4] * 1.55 * grow, 0.045, Ten.WHITE, (1 - Ease.at(x, STOP.go, STOP.go + 0.1)) * on)
			end
			if after > 0 and after < 0.4 then
				local own = after / 0.4
				local spot = root * CFrame.new(rest.X, -HIGH + 0.06, rest.Z)
				d:ring(spot, 0.4 + 1.5 * Ease.outCubic(own), 0.09 * (1 - own) + 0.02, Ten.WHITE, (1 - own) * on)
			end
		end
		-- the moment itself: a ring runs out from its hand, and a clock without time lies under it
		local still = Ease.at(x, STOP.at, STOP.at + 0.22)
		if still > 0 then
			local h = Ease.at(x, STOP.at, STOP.at + 0.5)
			local hand = CFrame.lookAt((c.bone("HandR") :: CFrame).Position, d.eye.Position) * CFrame.Angles(math.rad(90), 0, 0)
			if h < 1 then
				d:ring(hand, 0.3 + 6.4 * Ease.outCubic(h), 0.2 * (1 - h) + 0.03, Ten.WHITE, (1 - h * h) * on)
				d:ring(hand, 0.2 + 5.2 * Ease.outCubic(h), 0.34 * (1 - h) + 0.03, Ten.BLACK[1], (1 - h) * on)
			end
			local lens = x - STOP.at
			if lens < 0.42 then
				local mid = (c.bone("Chest") :: CFrame).Position
				local back = CFrame.lookAt(mid + (mid - d.eye.Position).Unit * 2.6, d.eye.Position) * CFrame.Angles(math.rad(90), 0, 0)
				local wide, hole = 6.2 * Ease.outCubic(Ease.at(lens, 0, 0.09)), 6.2 * Ease.smooth(Ease.at(lens, 0.12, 0.42))
				if wide - hole > 0.05 then
					d:ring(back, wide, wide - hole, Ten.WHITE, on)
				end
			end
			local shut = 1 - Ease.at(x, STOP.go, STOP.go + 0.24)
			Half.clock(d, floor, 3.7 * (0.8 + 0.2 * Ease.back(still)), { open = math.min(1, still + 0.02), hand = 0.18 + 0.6 * (1 - shut), plain = d.low }, shut * on)
			local back = Ease.at(x, STOP.go, STOP.go + 0.45)
			if back > 0 and back < 1 then
				local chestAt = CFrame.lookAt((c.bone("Chest") :: CFrame).Position, d.eye.Position) * CFrame.Angles(math.rad(90), 0, 0)
				d:ring(chestAt, 1 + 4.6 * Ease.outCubic(back), 0.12 * (1 - back) + 0.02, Ten.WHITE, (1 - back * back) * on)
			end
		end
	end)
end
