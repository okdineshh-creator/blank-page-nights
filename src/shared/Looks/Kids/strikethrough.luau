--!strict
-- Strikethrough, the Kid: it sits in the air with its legs stretched out, bound eyes, a crooked mouth and seven swords behind every
-- shoulder that are far too many for it. A small sword of its own circles round it and does what it likes.
-- Habit: a block of stone comes down, it lifts one hand, and three lines later there is no block any more.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Devil = require(script.Parent.Parent.Devil)
local Ten = require(script.Parent.Parent.Ten)
local Strike = require(script.Parent.Parent.Ten.Strikethrough)
local Ease = Kit.Ease
local MARK = Ten.MARK

local SIZE = 0.82 -- drawn larger than it is
local HIGH = 2.1 / SIZE -- how far above the ground it floats (Forms.luau)
local PALE = Color3.fromHex("DADAE3")
local TAU = 2 * math.pi

local FAN: Strike.Fan = {
	name = "Wing", root = { 0.68, 1.12, 0.6 }, rim = 0.055, up = 84, hub = 0.6,
	blades = { { 79, 2.35, 0.34 }, { 54, 2.55, 0.35 }, { 29, 2.45, 0.35 }, { 5, 2.1, 0.33 }, { -20, 1.7, 0.31 }, { -46, 1.45, 0.3 } },
}
local WING = Strike.wing(FAN)
local SHORT = { "ArmL", "ArmLb", "HandL", "ArmR", "ArmRb", "HandR" }

return function(s: Kit.Builder, tier: number?)
	local _ = tier
	Strike.paint(s)
	s.info.floats = true
	s.info.size = SIZE
	s.info.line = "08080B"
	s.info.change = { shell = "plate", still = true, dark = Color3.fromHex("0B0B10"), glow = Color3.fromHex("DADAE3"), hot = Color3.fromHex("FFFFFF"), title = "Crossed Out" }

	-- ───── legs: wide trousers with a torn white hem, feet wrapped in white, dark square soles ─────
	s:bone("Hips", "Root", { 0, 1.36, 0 })
	s:mirror(function(side, L)
		local a = "Leg" .. L
		s:bone(a, "Hips", { side * 0.36, 0, 0 })
		s:box(a, { 0.72, 1.12, 0.76 }, { 0, -0.52, 0 }, "trousers")
		s:box(a, { 0.6, 0.2, 0.64 }, { 0, -1.14, 0 }, "wrap", { shadow = false })
		s:box(a, { 0.78, 0.13, 0.84 }, { 0, -1.3, 0 }, "plate")
		-- the thin lighter line on the sole
		for k = -1, 1, 2 do
			s:box(a, { 0.6, 0.02, 0.016 }, { 0, -1.372, k * 0.33 }, "seam", { d = 2, shadow = false, line = false })
			s:box(a, { 0.016, 0.02, 0.66 }, { k * 0.3, -1.372, 0 }, "seam", { d = 2, shadow = false, line = false })
		end
		-- the hem, wavy at its sides
		for k = -1, 1, 2 do
			local z = k * 0.385
			Devil.line(s, a, { { -0.36, -1.08, z }, { -0.12, -1.0, z }, { 0.1, -1.1, z }, { 0.36, -1.02, z } }, 0.06, 0.06, 0.05, "white", if k > 0 then { d = 2, shadow = false, line = false } else MARK)
			local x = k * 0.365
			Devil.line(s, a, { { x, -1.08, -0.38 }, { x, -0.98, -0.1 }, { x, -1.1, 0.14 }, { x, -1.0, 0.38 } }, 0.06, 0.06, 0.05, "white", MARK, { 1, 0, 0 })
		end
	end)
	s:box("Hips", { 1.44, 0.2, 0.8 }, { 0, 0.07, 0 }, "ink")
	-- the knot of its belt
	s:box("Hips", { 0.2, 0.2, 0.1 }, { 0, 0.02, -0.42 }, "white", { shadow = false })
	s:box("Hips", { 0.21, 0.045, 0.1 }, { 0, 0.03, -0.43 }, "ink", MARK)
	Devil.line(s, "Hips", { { 0, -0.08, -0.44 }, { 0.03, -0.2, -0.45 }, { -0.02, -0.34, -0.45 } }, 0.03, 0.02, 0.03, "white", { d = 2, shadow = false, line = false })

	-- ───── the kimono ─────
	s:bone("Chest", "Hips", { 0, 0.02, 0 })
	s:box("Chest", { 1.4, 1.36, 0.72 }, { 0, 0.68, 0 }, "ink")
	Strike.cloth(s, "Chest", 0.6, 0.716, -0.37)

	-- ───── arms: a short sleeve with a white edge, seven ribs, a black stump with claws ─────
	s:mirror(function(side, L)
		local a, b, h = "Arm" .. L, "Arm" .. L .. "b", "Hand" .. L
		s:bone(a, "Chest", { side * 1.02, 1.2, 0 })
		s:box(a, { 0.7, 0.6, 0.76 }, { 0, -0.02, 0 }, "ink")
		s:box(a, { 0.73, 0.04, 0.79 }, { 0, 0.26, 0 }, "seam", { d = 2, shadow = false, line = false })
		s:box(a, { 0.75, 0.05, 0.81 }, { 0, -0.3, 0 }, "white", { shadow = false })
		s:bone(b, a, { 0, -0.34, 0 })
		Strike.ribs(s, b, 0.66, 0.82, 0.04, -0.7, 7, 0.06)
		s:bone(h, b, { 0, -0.7, 0 })
		s:box(h, { 0.7, 0.2, 0.74 }, { 0, -0.08, 0 }, "ink")
		for i = 0, 2 do
			local x = (i - 1) * 0.2
			Ten.thorn(s, h, { x, -0.14, -0.22 }, { x * 1.15, -0.42, -0.34 }, 0.15, { "tip" }, { d = if i == 1 then 1 else 2 })
		end
		s:socket(h, h, { 0, -0.2, -0.1 })
	end)

	-- ───── the head, the swords ─────
	s:bone("Neck", "Chest", { 0, 1.35, 0 })
	s:bone("Head", "Neck", { 0, 0, 0 })
	Strike.head(s, false)
	s:mirror(function(side, L)
		Strike.fan(s, "Chest", side, L, FAN)
	end)
	s:socket("Heart", "Chest", { 0, 0.95, -0.5 })
	-- its sword, on its own way round it whatever the rest of the body does: from behind to its left, across its front, and back
	s:bone("Orbit", "Root", { 0, 2.62, 0 })
	s:bone("Sword", "Orbit", { 0, 0, 1.95 }, { 0, 0, -11 })
	Strike.sword(s, "Sword", 1)
	s:drive(function(pose, turn)
		local t = pose.clock
		turn("Orbit", 3 * math.sin(t * 1.1), -t * 62, 0)
		turn("Sword", 0, t * 24, 5 * math.sin(t * 0.8))
	end)

	-- ───── animation ─────
	-- sitting in the air, both hands on its knees
	local sit: Ten.Pose = {
		Root = { 0, 0, 0 }, Hips = { 0, 0, 0 }, Chest = { -4, 0, 0 }, Neck = { 3, 0, 0 }, LegL = { 80, 0, -33 }, LegR = { 80, 0, 33 },
		ArmL = { 24, 0, -8 }, ArmLb = { 8, 0, 14 }, HandL = { 0, 0, 0 }, ArmR = { 24, 0, 8 }, ArmRb = { 8, 0, -14 }, HandR = { 0, 0, 0 }, wing = { 1, 0, 4 },
	}
	local function hover(k: number): { any }
		return { { "Hips", "y", 0.08 * k, 2.9, 0 }, { "Hips", "rx", 1.6, 2.9, 0.2 }, { "Chest", "rx", 1.4, 2.9, 0.15 }, { "LegL", "rx", 2.5, 2.9, 0.35 }, { "LegR", "rx", 2.5, 2.9, 0.5 }, { "Neck", "rz", 1.6, 5.8, 0.1 } }
	end
	local point = Ten.aim(Ten.on(sit, { Hips = { 0, -6, 4 }, Chest = { -2, -6, 0 }, Neck = { 2, -4, 0 } }), { ArmR = { { 0.86, -0.36, 0.36 }, { 0.92, 0.12, 0.36 }, { 0, 0, 0 } } })
	-- FLARE: when the cut on its chest lights up and runs out over its body
	local FLARE = 0.5
	Ten.move(s, "idle", WING, {
		length = 5.8, loop = true, near = SHORT,
		poses = {
			{ 0, sit },
			{ 0.3, Ten.on(sit, { Neck = { 6, 0, 2 }, Chest = { -6, 0, 0 } }) },
			{ 0.55, point, "out" },
			{ 1.25, Ten.on(point, { Neck = { 2, -8, -3 } }) },
			{ 1.6, sit, "smooth" },
			{ 3.4, Ten.on(sit, { Neck = { 1, 12, 4 }, Chest = { -3, 5, 0 } }) },
			{ 4.6, Ten.on(sit, { Neck = { 8, -6, -2 }, Chest = { -6, -3, 0 } }) },
			{ 5.8, sit },
		},
		waves = Ten.beat(hover(1), WING, 2.2, 2.9),
		faces = { { 0, "open" } },
	})

	-- three cuts, see BLOCK below: it holds the stone up with one finger, draws three lines, and closes its hand
	local up = Ten.aim(Ten.on(sit, { Hips = { 0, -14, 3 }, Chest = { 0, -10, 0 }, Neck = { 2, -12, 2 } }), { ArmR = { { 0.8, 0.2, 0.55 }, { 0.42, 0.86, 0.3 }, { 0, 0, 0 } } })
	local across = Ten.aim(Ten.on(sit, { Hips = { -2, 8, -3 }, Chest = { -8, 10, 0 }, Neck = { 6, -30, 0 } }), { ArmR = { { 0.2, -0.4, 0.9 }, { -0.8, -0.2, 0.55 }, { 0, 0, 0 } } })
	local low = Ten.aim(Ten.on(sit, { Hips = { 0, -10, 3 }, Chest = { -4, -8, 0 }, Neck = { 4, -14, 0 } }), { ArmR = { { 0.8, -0.56, 0.2 }, { 0.8, -0.5, 0.36 }, { 0, 0, 0 } } })
	local closed = Ten.aim(Ten.on(sit, { Hips = { -4, 0, 0 }, Chest = { -10, 2, 0 }, Neck = { 8, -18, 3 } }), { ArmR = { { 0.4, -0.5, 0.78 }, { -0.5, 0.3, 0.8 }, { 0, 0, 0 } } })
	Ten.move(s, "trick", WING, {
		length = 2.8, fade = 0.12, near = SHORT,
		poses = {
			{ 0, sit },
			{ 0.32, point, "smooth" },
			{ 0.46, up, "out" },
			{ 0.55, across, "in" },
			{ 0.66, low, "smooth" },
			{ 0.76, up, "in" },
			{ 0.84, Ten.on(up, { Neck = { 4, -16, 4 } }) },
			{ 0.92, low, "in" },
			{ 1.2, Ten.on(low, { Neck = { 4, -18, 6 } }), "smooth" },
			{ 1.34, closed, "in" },
			{ 1.66, closed },
			{ 2.0, sit, "smooth" },
			{ 2.4, Ten.on(sit, { Neck = { 8, 0, 6 }, Chest = { -3, 0, 0 } }) },
			{ 2.8, sit, "smooth" },
		},
		waves = hover(0.6),
		faces = { { 0, "open" }, { 0.5, "angry" }, { 1.7, "open" } },
		cues = { { 0.22, "strikethrough.draw" }, { 0.55, "strikethrough.cut" }, { 0.75, "strikethrough.slash" }, { 0.9, "strikethrough.cuts" }, { 1.36, "strikethrough.strike" } },
	})

	-- after its master: still sitting, bent into the way, hands in its lap, hair and swords laid back
	local fly: Ten.Pose = Ten.aim(Ten.on(sit, { Hips = { -12, 0, 4 }, Chest = { -8, 0, 0 }, Neck = { 16, 0, -3 }, LegL = { 74, 0, -26 }, LegR = { 80, 0, 29 }, wing = { 0.96, 2, 26 } }), {
		ArmR = { { 0.24, -0.8, 0.55 }, { -0.62, -0.36, 0.7 }, { 0, 0, 0 } }, ArmL = { { 0.24, -0.8, 0.55 }, { -0.62, -0.3, 0.72 }, { 0, 0, 0 } },
	})
	Ten.move(s, "walk", WING, {
		length = 1.4, loop = true,
		poses = {
			{ 0, fly },
			{ 0.7, Ten.on(fly, { Hips = { -14, 3, 1, y = 0.1 }, wing = { 1, -2, 20 } }), "smooth" },
			{ 1.4, fly, "smooth" },
		},
		waves = { { "LegL", "rx", 4, 0.7, 0 }, { "LegR", "rx", 4, 0.7, 0.4 }, { "Neck", "rz", 3, 1.4, 0.2 } },
		faces = { { 0, "open" } },
	})

	-- pleased: it kicks its feet and shows its teeth
	Ten.move(s, "happy", WING, {
		length = 1.6, loop = true, near = SHORT,
		poses = {
			{ 0, Ten.on(up, { Hips = { 4, 0, 5, y = 0.1 }, Neck = { 6, 0, 5 } }) },
			{ 0.8, Ten.on(up, { Hips = { 2, 0, -5, y = 0.2 }, Neck = { 6, 0, -5 }, LegL = { 96, 0, -32 }, LegR = { 66, 0, 32 } }), "smooth" },
			{ 1.6, Ten.on(up, { Hips = { 4, 0, 5, y = 0.1 }, Neck = { 6, 0, 5 } }), "smooth" },
		},
		faces = { { 0, "happy" } },
	})

	-- a fight begins: it stands up for the first time, lays both hands together before its face, and draws them apart
	local stand = Ten.on(sit, { LegL = { 6, 0, -5 }, LegR = { -4, 0, 5 } })
	Ten.move(s, "turn", WING, {
		length = 1.1, hold = true, near = SHORT,
		poses = {
			{ 0, sit },
			{ 0.32, Ten.aim(Ten.on(stand, { Hips = { -4, 0, 0, y = 0.12 }, Chest = { -10, 0, 0 }, Neck = { -8, 0, 0 }, wing = { 0.7, 0, 0 } }), { Arm = { { 0.3, -0.6, 0.74 }, { -0.78, 0.3, 0.55 }, { 0, 0, 0 } } }), "smooth" },
			{ 0.64, Ten.aim(Ten.on(stand, { Hips = { 4, 0, 0, y = 0.3 }, Chest = { 6, 0, 0 }, Neck = { 0, 0, 0 }, wing = { 1.05, 6, -6 } }), { Arm = { { 0.94, 0, 0.3 }, { 0.8, 0.5, 0.3 }, { 0, 0, 0 } } }), "out" },
			{ 1.1, Ten.aim(Ten.on(stand, { Hips = { 0, 0, 0, y = 0.4 }, Chest = { -2, 0, 0 }, Neck = { -4, 0, 0 }, wing = { 0.4, 0, 16 } }), { Arm = { { 0.8, -0.3, 0.5 }, { 0, 0.6, 0.8 }, { 0, 0, 0 } } }) },
		},
		faces = { { 0, "open" }, { 0.6, "angry" } },
	})
	-- the fight is over: it drops out of the dark and is sitting again before anybody saw it stand
	Ten.move(s, "back", WING, {
		length = 0.7, near = SHORT,
		poses = {
			{ 0, Ten.on(stand, { Hips = { -30, 180, 0, y = 0.4 }, Chest = { -24, 0, 0 }, wing = { 0.2, 0, 10 } }) },
			{ 0.28, Ten.aim(Ten.on(stand, { Hips = { 8, 360, 0, y = 0.3 }, Chest = { 8, 0, 0 }, wing = { 1.06, 6, -6 } }), { Arm = { { 0.92, 0.1, 0.3 }, { 0.8, 0.4, 0.4 }, { 0, 0, 0 } } }), "out" },
			{ 0.5, Ten.on(sit, { Hips = { 0, 360, 0, y = -0.1 } }), "smooth" },
			{ 0.7, Ten.on(sit, { Hips = { 0, 360, 0 } }) },
		},
		faces = { { 0, "open" }, { 0.2, "angry" }, { 0.55, "open" } },
	})

	-- ───── what floats round it ─────
	local TOP: { { number } } = { { -7, 2.5, 0.6 }, { 22, 2.7, 0.62 }, { -30, 2.0, 0.5 }, { 46, 2.0, 0.5 } }
	-- the cut on its chest as a long red needle: from its right shoulder down over its left knee
	local function flare(d: any, chest: CFrame, x: number, alpha: number)
		if x < 0 or x > 0.62 then
			return
		end
		local long = 3 * Ease.outQuint(math.min(1, x / 0.12))
		local mid = Vector3.new(0.05, 0.62, -1.15)
		local way = Vector3.new(0.88, 0.47, 0.06)
		local thin = (1 - Ease.at(x, 0.16, 0.62)) * alpha
		Strike.cut(d, chest * (mid + way * long), chest * (mid - way * long * 0.92), 0.17 * (0.3 + 0.7 * thin), Ten.REDS, math.min(1, thin * 1.6))
	end
	s:aura(function(d, t, c)
		local on = c.power
		local chest: CFrame, root: CFrame = c.bone("Chest"), c.root
		local foot = CFrame.new(root.Position)
		-- a few black flames behind the knot of its hair
		local head: CFrame = c.bone("Head")
		local away = head.Position - d.eye.Position
		away = Vector3.new(away.X, 0, away.Z)
		away = if away.Magnitude > 0.1 then away.Unit else Vector3.zAxis
		Ten.shards(d, (head * CFrame.new(0, 0.9, 0)).Position + away * 0.95, away:Cross(Vector3.yAxis), Vector3.yAxis, t, TOP, 1.3, on, 0.045)
		Ten.wisps(d, foot, t, { n = 3, near = 0.3, far = 1.2, low = 4.6, high = 5.9, size = 0.42, seed = 9, alpha = on })
		d:light((chest * CFrame.new(0, 0.9, -1.8)).Position, PALE, 8, 0.8 * on)
		local idle = c.clip("idle")
		if idle then
			flare(d, chest, idle % 5.8 - FLARE, on)
		end
		if c.clip("walk") then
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

	-- The block and the three cuts. It comes out of the sky and stops beside it, as if the raised hand held it
	local BLOCK = { from = 0.12, stop = 0.5, bang = 1.36, land = 1.75, gone = 2.8 }
	local STONE, SIDE, EDGE = Color3.fromHex("23262F"), Color3.fromHex("6D7180"), Color3.fromHex("9599A8")
	local W, H, T = 2.5, 2.9, 0.8 -- how large it is
	-- where it breaks: { x, y, width, height, how it is turned, how far it flies { right, up, front } }
	local PIECES = {
		{ -0.72, 1.05, 0.9, 0.7, 14, -0.7, 0.9, 0.2 }, { 0.55, 0.9, 1.2, 0.9, -8, 0.6, 0.8, 0.5 }, { -0.8, 0.1, 0.8, 1.0, 5, -1.0, 0.2, 0.3 }, { 0.75, -0.1, 0.9, 1.0, -12, 1.0, 0.3, -0.1 },
		{ -0.62, -0.95, 1.1, 0.8, -10, -0.7, -0.1, 0.6 }, { 0.42, -1.0, 1.0, 0.8, 16, 0.5, -0.1, 0.4 }, { 0.0, 0.2, 0.6, 0.6, 40, 0.0, 0.5, 0.9 },
	}
	-- the lines, on the front of the block: { when, angle, half as long as, red }
	local CUTS: { { any } } = { { 0.55, 150, 3.3 }, { 0.75, 35, 3.3 }, { 0.9, 96, 3.1, true } }
	s:aura(function(d, t, c)
		local x = c.clip("trick")
		if not x or x < BLOCK.from or x > BLOCK.gone then
			return
		end
		local on = c.power
		local root: CFrame = c.root
		local mid = root * CFrame.new(3.1, 1.75, -0.5) * CFrame.Angles(0, -0.16, 0)
		if x < BLOCK.bang then
			local fall = Ease.at(x, BLOCK.from, BLOCK.stop)
			local shock = if x > BLOCK.stop then math.sin((x - BLOCK.stop) * 50) * 0.12 * (1 - Ease.at(x, BLOCK.stop, BLOCK.stop + 0.2)) else 0
			local at = mid * CFrame.new(0, 7.5 * (1 - fall * fall) + shock, 0)
			d:box(at, Vector3.new(W, H - 0.44, T), STONE, on, "smooth")
			d:box(at, Vector3.new(W - 0.44, H, T), STONE, on, "smooth")
			for k = -1, 1, 2 do
				d:box(at * CFrame.new(k * W / 2, 0, 0.03), Vector3.new(0.09, H - 0.5, T + 0.04), SIDE, on, "smooth")
				d:box(at * CFrame.new(0, k * H / 2, 0.03), Vector3.new(W - 0.5, 0.09, T + 0.04), if k > 0 then EDGE else SIDE, on, "smooth")
				for j = -1, 1, 2 do
					d:box(at * CFrame.new(k * (W / 2 - 0.12), j * (H / 2 - 0.12), 0.02) * CFrame.Angles(0, 0, k * j * -math.pi / 4), Vector3.new(0.36, 0.1, T + 0.04), SIDE, on, "smooth")
				end
			end
			if fall < 1 then
				local top = at.Position + Vector3.yAxis * H / 2
				d:lick(top, top + Vector3.yAxis, top + Vector3.yAxis * 2, top + Vector3.yAxis * 3.4, W, W * 0.5, Ten.RIM, { 0.5, 0.25, 0 }, 0.5 * on * fall, "soft")
			end
		else
			-- it comes apart along the lines and rains down
			local own = x - BLOCK.bang
			local floor = -HIGH + 0.05
			local left = 1 - Ease.at(x, BLOCK.gone - 0.24, BLOCK.gone)
			for i, p in PIECES do
				if d.low and i > 4 then
					break
				end
				local fly = math.min(own, 1.4)
				local rest = floor + p[4] * 0.34
				local high = 1.75 + p[2] + p[7] * fly * 3 - 13 * fly * fly
				local down = high < rest
				local when = if down then (p[7] * 3 + math.sqrt((p[7] * 3) ^ 2 + 52 * (1.75 + p[2] - rest))) / 26 else own
				local go = math.min(own, when)
				local spot = root * CFrame.new(3.1 + p[1] + p[6] * go * 1.6, math.max(high, rest), -0.5 - p[8] * go * 1.6)
				local roll = go * (3 + i % 3)
				local cf = spot * CFrame.Angles(roll * 0.7 * (if i % 2 == 0 then 1 else -1), i * 0.4, math.rad(p[5]) + roll * 0.4)
				local size = Vector3.new(p[3], p[4], T) * left
				if left > 0.03 then
					d:box(cf, size, if i % 3 == 0 then SIDE else STONE, on, "smooth")
					d:box(cf * CFrame.Angles(0, 0, 0.5), size * 0.86, SIDE, on, "smooth")
				end
				if down and own - when < 0.4 then
					local r = (own - when) / 0.4
					d:ring(root * CFrame.new(3.1 + p[1] + p[6] * when * 1.6, floor + 0.02, -0.5 - p[8] * when * 1.6), 0.4 + 1.5 * Ease.outCubic(r), 0.09 * (1 - r) + 0.02, Ten.WHITE, (1 - r) * on)
				end
			end
		end
		-- the lines: a flash as wide as an arm, then as thin as a hair until the hand closes
		local front = mid * CFrame.new(0, 0, -T / 2 - 0.35)
		for _, l in CUTS do
			local own = x - l[1]
			if own > 0 and x < BLOCK.bang + 0.3 then
				local a = math.rad(l[2])
				local way = front.RightVector * -math.cos(a) + front.UpVector * math.sin(a)
				local wide = 0.62 * (1 - Ease.outCubic(Ease.at(own, 0.02, 0.2))) + 0.07
				local gone = 1 - Ease.at(x, BLOCK.bang + 0.05, BLOCK.bang + 0.3)
				local long = l[3] * Ease.outQuint(math.min(1, own / 0.07))
				Strike.cut(d, front.Position + way * long, front.Position - way * long, wide, if l[4] and own > 0.07 then Ten.REDS else Ten.RIM, gone * on)
			end
		end
		-- and a star where they meet
		local star = x - BLOCK.bang + 0.08
		if star > 0 and star < 0.34 then
			local y = star / 0.34
			local n = if d.low then 7 else 12
			for i = 1, n do
				local a = (i / n + Ease.rand(i) * 0.05) * TAU
				local way = front.RightVector * math.cos(a) + front.UpVector * math.sin(a)
				local long = (1.3 + 2.2 * Ease.rand(i * 3)) * Ease.outQuint(math.min(1, y * 2.5))
				local p = front.Position
				d:lick(p, p + way * long * 0.33, p + way * long * 0.66, p + way * long, 0.55 * (1 - y), 0, if i % 5 == 2 then Ten.REDS elseif i % 4 == 1 then Ten.BLACK else Ten.RIM, Ten.SOLID, (1 - y * y) * on, "hard")
			end
			d:ball(front.Position, 1.3 * (1 - y) + 0.2, Ten.WHITE, (1 - y) * on, "neon")
		end
		-- the cut on its own chest answers
		flare(d, c.bone("Chest"), x - BLOCK.bang, on)
	end)
end
