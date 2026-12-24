--!strict
-- Hivecrown, rank SS: a swarm that learned to stand upright. Black shell with a green sheen, eyes made of many small lights,
-- four arms, and four wings of smoked glass with light in their veins. It never walks: it is here, and in the next moment it is there.
-- Habit: its two lower hands rub each other, always. When a fly sits down on its finger, everything about it stops.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Devil = require(script.Parent.Parent.Devil)
local Ease = Kit.Ease
local bar, stroke, cut, block = Devil.bar, Devil.stroke, Devil.cut, Devil.block

local hex = Color3.fromHex
local ACID, LIME, BLACK, SHELL = hex("A2DE34"), hex("E2FF96"), hex("0E1211"), hex("1E3932")
local GLOOM: { Color3 } = { hex("15231C"), hex("0A110E"), hex("050807") }
local SOUP: { Color3 } = { hex("C2F552"), hex("5E9E22"), hex("1A3212") }
local BLUR: { Color3 } = { hex("A6CDB4"), hex("4C7767"), hex("152C26") }
local RING: { Color3 } = { hex("DDF7A0"), hex("7FB22E") }
local RIM, POOL = hex("4C7A1F"), hex("22380F")
local MIDDLE = { 0, 1, 1, 0 }
local SWARM: Devil.Flies = { n = 48, near = 3.0, far = 9, low = -5.5, high = 7.5, size = 0.3, dark = BLACK, glow = ACID, seed = 5, speed = 1.1 }

-- the long horns, { x, y, z, thickness } for the right side: up and out, then far back like feelers
local HORN = { { 0.6, 1.6, 0.1, 0.72 }, { 1.05, 2.7, -0.3, 0.68 }, { 1.85, 4.0, -0.3, 0.58 }, { 2.7, 5.05, 0.5, 0.47 }, { 3.2, 5.45, 1.8, 0.34 }, { 3.3, 5.1, 3.1, 0.16 } }

return function(s: Kit.Builder, tier: number?)
	local _ = tier
	s:palette({
		ink = "1D2322", plate = "24453D", deep = "141918", edge = "D8CDB2", glow = "A2DE34", hot = "E2FF96",
		eye = "0F1810", fuzz = "2B2822", tuft = "5D5442", pane = "3C6358", vein = "77AE30",
	})
	s:grain({ plate = "metal" })
	s.info.side = 0.52
	s.info.wild = 1.05
	s.info.floats = true
	s.info.line = "CDEB9A"
	local neon: any = { mat = "neon", shadow = false, line = false }
	local dim: any = { mat = "neon", shadow = false, line = false, d = 2 }
	local fine: any = { d = 2 }
	local flat: any = { shadow = false, line = false }
	local mark: any = { d = 2, shadow = false, line = false }

	-- ───── legs: they hang, he does not need them ─────
	s:bone("Hips", "Root", { 0, 5.9, 0 })
	block(s, "Hips", { 2.5, 1.1, 1.7 }, { 0, 0.2, 0 }, "ink", 0.1)
	s:mirror(function(side, L)
		-- plates over the hips
		cut(s, "Hips", { side * 0.35, 0.75, -1.0 }, { side * 1.75, 0.75, -0.95 }, { side * 1.0, -2.5, -1.7 }, 0.2, "plate")
		bar(s, "Hips", { side * 0.4, 0.7, -1.12 }, { side * 1.0, -2.4, -1.82 }, 0.13, 0.08, "edge", flat)
		cut(s, "Hips", { side * 1.35, 0.8, -0.9 }, { side * 1.35, 0.8, 0.9 }, { side * 2.4, -1.9, 0.3 }, 0.22, "plate")
		bar(s, "Hips", { side * 1.5, 0.75, -0.86 }, { side * 2.5, -1.8, 0.28 }, 0.12, 0.1, "edge", mark, { side, 0, 0 })
		local a, b, foot = "Leg" .. L, "Leg" .. L .. "b", "Leg" .. L .. "c"
		s:bone(a, "Hips", { side * 0.8, -0.1, 0 })
		block(s, a, { 1.3, 2.5, 1.45 }, { 0, -1.1, 0 }, "ink", 0.1)
		s:bone(b, a, { 0, -2.3, 0 })
		block(s, b, { 1.1, 2.5, 1.2 }, { 0, -1.15, 0 }, "ink", 0.1)
		cut(s, b, { 0, -0.1, 0.5 }, { 0, -0.9, 0.5 }, { side * 0.15, 0.5, 1.9 }, 0.3, "plate")
		cut(s, b, { 0, -1.1, 0.5 }, { 0, -1.7, 0.5 }, { side * 0.1, -0.7, 1.4 }, 0.24, "plate", fine)
		stroke(s, b, { side * 0.2, -0.05, -0.64 }, { side * -0.1, -2.3, -0.64 }, 0.44, "edge", flat)
		s:bone(foot, b, { 0, -2.35, 0 })
		s:box(foot, { 0.85, 0.5, 1.05 }, { 0, -0.15, -0.1 }, "deep")
		for i = -1, 1 do
			cut(s, foot, { i * 0.3 - 0.13, -0.05, -0.5 }, { i * 0.3 - 0.13, -0.42, -0.45 }, { i * 0.55, -1.0, -1.45 }, 0.26, "edge", if i == 0 then nil else fine)
		end
	end)

	-- ───── behind: a body like a lantern, in three rings, light in the joints ─────
	local ring = { { 2.7, 2.3, 1.7, 1.55 }, { 2.35, 2.0, 1.65, 1.5 }, { 1.7, 1.5, 1.5, 1.35 } }
	for i, q in ring do
		local name = "Tail" .. i
		s:bone(name, if i == 1 then "Hips" else "Tail" .. (i - 1), { 0, if i == 1 then 0.45 else 0, if i == 1 then 0.65 else ring[i - 1][4] }, { if i == 1 then 34 else 11, 0, 0 })
		s:soft(name, { q[1], q[2], q[3] }, { 0, 0, q[4] / 2 }, if i == 2 then "plate" else "ink", 0.2)
		s:box(name, { q[1] * 0.86, q[2] * 0.86, 0.3 }, { 0, 0, if i == 1 then 0.02 else -0.04 }, "glow", neon)
		s:mirror(function(side)
			stroke(s, name, { side * q[1] * 0.12, q[2] * 0.515, q[4] * 0.95 }, { side * q[1] * 0.42, q[2] * 0.515, q[4] * 0.12 }, 0.34, "edge", if i == 3 then mark else flat, { 0, 1, 0 })
		end)
	end
	cut(s, "Tail3", { 0, 0.5, 1.3 }, { 0, -0.45, 1.3 }, { 0, -0.5, 3.5 }, 0.5, "deep")
	cut(s, "Tail3", { 0.32, 0.1, 1.3 }, { -0.3, 0.1, 1.3 }, { 0, -0.3, 3.3 }, 0.4, "deep", fine)
	s:sway({ "Tail1", "Tail2", "Tail3" }, { stiff = 40, damp = 7, wind = 2, lift = 5 })

	-- ───── the body: a thin waist, a wide chest under two shields ─────
	s:bone("Waist", "Hips", { 0, 0.7, 0 })
	s:bone("Chest", "Waist", { 0, 1.2, 0 })
	block(s, "Waist", { 1.8, 1.5, 1.35 }, { 0, 0.55, 0 }, "deep", 0.1)
	for i = 0, 1 do
		s:box("Waist", { 2.05 + 0.3 * i, 0.34, 1.55 + 0.1 * i }, { 0, 0.3 + 0.62 * i, 0 }, "plate")
		s:box("Waist", { 2.08 + 0.3 * i, 0.09, 1.58 + 0.1 * i }, { 0, 0.14 + 0.62 * i, 0 }, "edge", mark)
	end
	s:soft("Chest", { 4.2, 2.6, 2.2 }, { 0, 1.25, 0 }, "ink", 0.16)
	local f = -1.16
	s:mirror(function(side)
		s:tri("Chest", { side * 0.1, 2.55, f }, { side * 1.98, 2.35, f }, { side * 0.42, 0.25, f - 0.12 }, 0.24, "plate")
		stroke(s, "Chest", { side * 1.98, 2.3, f - 0.16 }, { side * 0.4, 0.22, f - 0.24 }, 0.26, "edge", flat)
		stroke(s, "Chest", { side * 1.2, 2.62, f - 0.14 }, { side * 0.16, 1.0, f - 0.2 }, 0.24, "edge", flat)
		-- he breathes through slits, and there is light behind them
		for i = 0, 2 do
			bar(s, "Chest", { side * (1.25 + 0.16 * i), 0.36 + 0.42 * i, f - 0.02 }, { side * (1.86 + 0.08 * i), 0.62 + 0.42 * i, f - 0.02 }, 0.15, 0.1, "glow", if i == 1 then neon else dim)
		end
		-- his back: a hump of shell with two stripes
		stroke(s, "Chest", { side * 0.72, 2.45, 1.76 }, { side * 0.2, 0.75, 1.5 }, 0.34, "edge", flat, { 0, 0, 1 })
	end)
	block(s, "Chest", { 2.5, 1.7, 1.1 }, { 0, 1.65, 1.15 }, "plate", 0.16)
	s:box("Chest", { 0.12, 1.5, 0.1 }, { 0, 1.6, 1.74 }, "glow", neon)

	-- ───── a mane of bristles ─────
	s:bone("Mane", "Chest", { 0, 2.45, 0.05 })
	for i = 0, 14 do
		local a = math.rad(-126 + i * 18)
		local out = { math.sin(a), math.cos(a) }
		local near, far, high = 1.05, if i % 2 == 0 then 2.75 else 2.2, if i % 2 == 0 then 1.5 else 2.0
		cut(s, "Mane", { out[1] * near - out[2] * 0.32, 0.05, out[2] * near + out[1] * 0.32 }, { out[1] * near + out[2] * 0.32, 0.05, out[2] * near - out[1] * 0.32 }, { out[1] * far, high - 0.25 * math.cos(a), out[2] * far * 0.92 }, 0.26, if i % 2 == 0 then "fuzz" else "tuft", if i % 2 == 0 then nil else fine)
	end

	-- ───── shoulders and arms: two that strike, two that never keep still ─────
	s:mirror(function(side, L)
		local pad = "Pad" .. L
		s:bone(pad, "Chest", { side * 2.0, 2.3, 0 })
		for i, q in { { 0.85, 2.9, 1.15, 0.5 }, { 0.45, 2.9, 0.0, 0.3 }, { 0.0, 2.35, -1.15, 0.1 } } do
			local tip = { side * q[2], q[3], q[4] }
			local a, b = { side * -0.75, q[1], -1.2 }, { side * -0.65, q[1] + 0.1, 1.2 }
			s:tri(pad, a, b, tip, 0.3, if i == 2 then "deep" else "plate", if i == 3 then fine else nil)
			cut(s, pad, { a[1], a[2] + 0.16, a[3] - 0.05 }, { a[1], a[2] - 0.05, a[3] - 0.05 }, { tip[1], tip[2] + 0.12, tip[3] - 0.03 }, 0.13, "edge", if i == 3 then mark else flat)
		end
		cut(s, pad, { side * 0.5, 0.9, -0.3 }, { side * 0.5, 0.9, 0.5 }, { side * 1.5, 2.9, 0.5 }, 0.34, "fuzz")
		cut(s, pad, { side * -0.1, 1.0, -0.2 }, { side * -0.1, 1.0, 0.5 }, { side * 0.5, 2.7, 0.7 }, 0.3, "fuzz", fine)

		local a, b, h = "Arm" .. L, "Arm" .. L .. "b", "Hand" .. L
		s:bone(a, "Chest", { side * 2.15, 1.95, 0 })
		block(s, a, { 1.15, 2.6, 1.3 }, { side * 0.65, -0.95, 0 }, "ink", 0.1)
		s:bone(b, a, { side * 0.65, -2.15, 0 })
		block(s, b, { 1.35, 2.7, 1.5 }, { 0, -1.2, 0 }, "ink", 0.1)
		cut(s, b, { side * 0.6, -0.3, 0.55 }, { side * 0.6, -1.6, 0.55 }, { side * 1.2, 1.2, 1.7 }, 0.34, "plate")
		cut(s, b, { side * 0.6, -1.5, 0.5 }, { side * 0.6, -2.2, 0.5 }, { side * 1.3, -0.5, 1.2 }, 0.26, "plate", fine)
		stroke(s, b, { side * 0.36, -2.2, -0.8 }, { side * -0.4, -0.1, -0.8 }, 0.4, "edge", flat)
		s:box(b, { 1.45, 0.16, 1.6 }, { 0, -2.36, 0 }, "glow", neon)
		s:bone(h, b, { 0, -2.5, 0 })
		s:box(h, { 1.1, 0.8, 1.25 }, { 0, -0.3, 0 }, "deep")
		local g = "Grip" .. L
		s:bone(g, h, { 0, -0.6, 0 })
		for i = -1, 1 do
			s:box(g, { 0.5, 0.75, 0.36 }, { 0, -0.3, i * 0.44 }, "deep", if i == 0 then nil else fine)
			cut(s, g, { side * 0.24, -0.6, i * 0.44 }, { side * -0.24, -0.6, i * 0.44 }, { side * -0.5, -2.2 + 0.25 * math.abs(i), i * 0.62 }, 0.3, "edge")
		end
		cut(s, h, { side * -0.4, -0.3, -0.7 }, { side * -0.4, -0.75, -0.6 }, { side * -0.75, -1.5, -1.35 }, 0.3, "edge", fine)
		s:socket("Hand" .. L, h, { 0, -1.7, -0.2 })
		-- the lower pair
		local c, e = "Sub" .. L, "Sub" .. L .. "b"
		s:bone(c, "Chest", { side * 1.75, 0.75, -0.5 })
		s:box(c, { 0.66, 1.9, 0.76 }, { side * 0.12, -0.8, 0 }, "ink")
		s:bone(e, c, { side * 0.12, -1.65, 0 })
		s:box(e, { 0.6, 1.9, 0.66 }, { 0, -0.85, 0 }, "ink")
		stroke(s, e, { side * 0.12, -1.5, -0.36 }, { side * -0.1, 0.0, -0.36 }, 0.26, "edge", mark)
		s:box(e, { 0.68, 0.1, 0.74 }, { 0, -1.65, 0 }, "glow", dim)
		for i = -1, 1 do
			cut(s, e, { side * 0.2, -1.75, i * 0.22 }, { side * -0.2, -1.75, i * 0.22 }, { side * -0.3, -2.7 + 0.15 * math.abs(i), i * 0.32 }, 0.2, "edge", if i == 0 then nil else fine)
		end
	end)

	-- ───── the head: low between the shoulders, almost all of it eyes ─────
	s:bone("Neck", "Chest", { 0, 2.5, -0.6 })
	s:bone("Head", "Neck", { 0, 0.1, 0 })
	s:box("Head", { 1.9, 1.6, 1.8 }, { 0, 0.85, -0.1 }, "deep")
	s:box("Head", { 1.5, 0.5, 2.0 }, { 0, 1.72, -0.05 }, "plate", { rot = { -8, 0, 0 } })
	s:tri("Head", { -0.4, 1.72, -1.05 }, { 0.4, 1.72, -1.05 }, { 0, -0.05, -1.5 }, 0.2, "edge")
	s:box("Head", { 0.1, 0.9, 0.12 }, { 0, 1.2, -1.32 }, "deep", { rot = { 14, 0, 0 }, d = 2, shadow = false, line = false })
	local mid, far = { 0.98, 0.98, -0.45 }, { 0.76, 0.84, 0.9 }
	s:mirror(function(side, L)
		s:ball("Head", { far[1] * 2, far[2] * 2, far[3] * 2 }, { side * mid[1], mid[2], mid[3] }, "eye")
		for row = -1, 1 do
			for col = 0, if row == 0 then 3 else 2 do
				local v = math.rad(row * 35 + 3)
				local u = math.rad(col * 33 - (if row == 0 then 28 else 11))
				local x, y, z = math.sin(u) * math.cos(v) * far[1], math.sin(v) * far[2], -math.cos(u) * math.cos(v) * far[3]
				local size = 0.38 - 0.03 * col
				s:ball("Head", { size, size, size }, { side * (mid[1] + x), mid[2] + y, mid[3] + z }, "glow", if (row + col) % 2 == 0 then neon else dim)
			end
		end
		-- angry: the whole eye burns under a heavy brow. Shut: a lid of shell
		s:ball("Head", { far[1] * 2.06, far[2] * 2.06, far[3] * 2.06 }, { side * mid[1], mid[2], mid[3] - 0.02 }, "hot", { mat = "neon", a = 0.42, face = "angry", shadow = false, line = false })
		cut(s, "Head", { side * 0.3, 1.45, -1.3 }, { side * 0.3, 2.0, -1.1 }, { side * 2.15, 2.25, -0.5 }, 0.4, "deep", { face = "angry" })
		s:ball("Head", { far[1] * 2.1, far[2] * 2.1, far[3] * 2.1 }, { side * mid[1], mid[2], mid[3] }, "plate", { face = "blink|hurt", shadow = false })
		bar(s, "Head", { side * 0.6, 0.86, -1.36 }, { side * 1.55, 1.06, -1.1 }, 0.09, 0.1, "glow", { mat = "neon", face = "blink|hurt", shadow = false, line = false })
		-- the jaws open to the side
		local jaw = "Jaw" .. L
		s:bone(jaw, "Head", { side * 0.5, 0.15, -0.9 })
		s:box(jaw, { 0.46, 0.55, 1.1 }, { side * 0.28, -0.1, -0.4 }, "deep", { rot = { 0, side * -20, 0 } })
		cut(s, jaw, { side * 0.75, 0.05, -0.8 }, { side * 0.3, 0.05, -0.85 }, { side * -0.15, -0.35, -2.3 }, 0.42, "edge")
		cut(s, jaw, { side * 0.3, -0.05, -0.75 }, { side * 0.35, -0.05, -1.15 }, { side * -0.3, -0.2, -1.05 }, 0.22, "edge", fine)
		Devil.horn(s, "Head", side, HORN, 7, "deep", "edge", { seam = "glow", odd = 1 })
		-- a crown of spines
		cut(s, "Head", { side * 0.5, 1.8, -0.5 }, { side * 0.5, 1.8, 0.5 }, { side * 0.95, 3.5, 0.9 }, 0.3, "plate")
	end)
	cut(s, "Head", { 0, 1.85, -0.8 }, { 0, 1.85, 0.6 }, { 0, 4.1, 0.8 }, 0.36, "plate")
	bar(s, "Head", { 0, 1.95, -0.86 }, { 0, 3.95, 0.66 }, 0.12, 0.1, "edge", flat)
	s:box("Head", { 0.9, 0.42, 0.3 }, { 0, 0.2, -1.05 }, "hot", { mat = "neon", face = "angry|hurt", shadow = false, line = false })
	s:socket("Mouth", "Head", { 0, 0.1, -2.0 })
	s:socket("Heart", "Chest", { 0, 1.4, -1.6 })
	s:socket("Tail", "Tail3", { 0, -0.2, 3.0 })

	-- ───── four wings: smoked glass, a dark front edge, veins with light in them ─────
	local glass: any = { a = 0.62, shadow = false, line = false }
	s:mirror(function(side, L)
		local function on(p: { number }, from: number?): { number }
			return { side * (p[1] - (from or 0)), p[2], p[3] or 0 }
		end
		local a, b = "Wing" .. L, "Wing" .. L .. "a"
		local p0, p1, p2, p3, p5, p6 = { 0, 0 }, { 3.2, 1.2 }, { 7.0, 1.8 }, { 10.9, 0.7 }, { 6.8, -2.7 }, { 3.0, -2.2 }
		s:bone(a, "Chest", { side * 0.75, 2.1, 1.35 })
		s:bone(b, a, { side * 3.0, 0, 0 })
		s:tri(a, on(p0), on(p1), on(p6), 0.08, "pane", glass)
		s:tri(b, on(p1, 3), on(p2, 3), on(p5, 3), 0.08, "pane", glass)
		s:tri(b, on(p1, 3), on(p5, 3), on(p6, 3), 0.08, "pane", glass)
		s:tri(b, on(p2, 3), on(p3, 3), on(p5, 3), 0.08, "pane", glass)
		bar(s, a, on(p0), on(p1), 0.44, 0.36, "deep")
		bar(s, b, on(p1, 3), on(p2, 3), 0.36, 0.3, "deep")
		cut(s, b, on({ 7.0, 1.98 }, 3), on({ 6.9, 1.62 }, 3), on({ 11.6, 0.55 }, 3), 0.26, "deep")
		bar(s, a, on(p6), on(p0), 0.07, 0.12, "vein", neon)
		bar(s, b, on(p3, 3), on(p5, 3), 0.08, 0.12, "glow", neon)
		bar(s, b, on(p5, 3), on(p6, 3), 0.08, 0.12, "glow", neon)
		bar(s, b, on(p1, 3), on(p5, 3), 0.06, 0.12, "vein", neon)
		bar(s, a, on(p1), on(p6), 0.05, 0.12, "vein", dim)
		bar(s, b, on(p2, 3), on(p5, 3), 0.05, 0.12, "vein", dim)
		bar(s, a, on({ 0.4, 0.75, 0 }), on({ 3.2, 1.55, 0 }), 0.07, 0.12, "vein", neon)
		bar(s, b, on({ 3.2, 1.5, 0 }, 3), on({ 7.0, 2.06, 0 }, 3), 0.07, 0.12, "vein", neon)
		local low = "Low" .. L
		local q0, q1, q2, q3, q4 = { 0, 0 }, { 4.4, 0.85 }, { 8.2, -0.9 }, { 4.7, -2.8 }, { 1.7, -1.7 }
		s:bone(low, "Chest", { side * 0.7, 1.05, 1.3 })
		s:tri(low, on(q0), on(q1), on(q4), 0.08, "pane", glass)
		s:tri(low, on(q1), on(q3), on(q4), 0.08, "pane", glass)
		s:tri(low, on(q1), on(q2), on(q3), 0.08, "pane", glass)
		bar(s, low, on(q0), on(q1), 0.34, 0.28, "deep")
		cut(s, low, on({ 4.4, 1.0 }), on({ 4.3, 0.7 }), on({ 8.6, -1.05 }), 0.22, "deep")
		bar(s, low, on(q2), on(q3), 0.08, 0.12, "glow", neon)
		bar(s, low, on(q3), on(q4), 0.08, 0.12, "glow", neon)
		bar(s, low, on(q4), on(q0), 0.06, 0.12, "vein", neon)
		bar(s, low, on(q1), on(q3), 0.05, 0.12, "vein", dim)
	end)

	-- ───── animation ─────
	-- the wings: { time, open 0 (they lie along his back) to 1 (a cross, more is thrown back), lift, sweep, e = }. The outer half comes later
	local function wings(keys: { [string]: any }, rows: { { [any]: any } }): { [string]: any }
		for _, half in { { "L", -1 }, { "R", 1 } } do
			local L, side = half[1] :: string, half[2] :: number
			local up, tip, low = {}, {}, {}
			for k, r in rows do
				local x: number, lift: number, sweep: number = r[2] or 0, r[3] or 0, r[4] or 0
				local late = if k > 1 and k < #rows then 0.04 else 0
				up[k] = { r[1], 0, -side * (62 - 56 * x + sweep), side * (-62 + 96 * x + lift), e = r.e }
				tip[k] = { r[1] + late, 0, -side * (10 - 14 * x), side * (-16 + 20 * x), e = r.e }
				low[k] = { r[1] + late * 0.6, 0, -side * (46 - 36 * x + sweep), side * (-78 + 62 * x + lift * 0.6), e = r.e }
			end
			keys["Wing" .. L], keys["Wing" .. L .. "a"], keys["Low" .. L] = up, tip, low
		end
		return keys
	end
	local function both(keys: { [string]: any }, name: string, tail: string, rows: { { [any]: any } }): { [string]: any }
		for _, half in { { "L", -1 }, { "R", 1 } } do
			local side = half[2] :: number
			local out = {}
			for k, r in rows do
				out[k] = { r[1], r[2] or 0, side * (r[3] or 0), side * (r[4] or 0), e = r.e }
			end
			keys[name .. (half[1] :: string) .. tail] = out
		end
		return keys
	end
	-- bent forward, claws hanging ready, the lower hands together
	local function stand(keys: { [string]: any }, open: number?): { [string]: any }
		local usual: { [string]: { number } } = {
			ArmL = { 16, 0, -24 }, ArmLb = { 44, 0, 10 }, HandL = { 12, 0, 0 }, GripL = { 22, 0, 0 },
			ArmR = { 16, 0, 24 }, ArmRb = { 44, 0, -10 }, HandR = { 12, 0, 0 }, GripR = { 22, 0, 0 },
			SubL = { 52, 0, 18 }, SubLb = { 56, 0, 34 }, SubR = { 52, 0, -18 }, SubRb = { 56, 0, -34 },
			LegL = { 30, 0, -5 }, LegLb = { -62, 0, 0 }, LegLc = { 34, 0, 0 }, LegR = { 8, 0, 5 }, LegRb = { -38, 0, 0 }, LegRc = { 30, 0, 0 },
		}
		for name, r in usual do
			keys[name] = keys[name] or { { 0, r[1], r[2], r[3] } }
		end
		if not keys.WingL then
			wings(keys, { { 0, open or 0.1 } })
		end
		return keys
	end
	-- he hangs in the air and shakes, because the wings never stop. rub: how much the lower hands move
	local function hum(period: number, buzz: number, rub: number): { any }
		return {
			{ "Hips", "y", 0.24, period }, { "Hips", "x", 0.1, 0.43 }, { "Hips", "y", 0.07, 0.29 }, { "Chest", "rx", 2, period, 0.1 }, { "Neck", "rx", -2, period, 0.2 }, { "Mane", "rx", 3, period, 0.3 },
			{ "WingL", "ry", buzz, 0.083 }, { "WingR", "ry", -buzz, 0.083 }, { "WingLa", "ry", buzz * 0.8, 0.083, 0.3 }, { "WingRa", "ry", -buzz * 0.8, 0.083, 0.3 },
			{ "LowL", "ry", buzz, 0.083, 0.5 }, { "LowR", "ry", -buzz, 0.083, 0.5 }, { "WingL", "rz", -3, period, 0.2 }, { "WingR", "rz", 3, period, 0.2 },
			{ "Tail1", "rx", 4, period, 0.3 }, { "Tail2", "rx", 5, period, 0.42 }, { "Tail3", "rx", 6, period, 0.54 },
			{ "SubLb", "rx", 11 * rub, 0.34 }, { "SubRb", "rx", -11 * rub, 0.34 }, { "SubL", "rx", 4 * rub, 0.34, 0.1 }, { "SubR", "rx", -4 * rub, 0.34, 0.1 },
			{ "JawL", "ry", -4, 0.62 }, { "JawR", "ry", 4, 0.62 }, { "LegL", "rx", 3, period, 0.5 }, { "LegR", "rx", 3, period, 0.6 }, { "ArmL", "rz", -2, period, 0.3 }, { "ArmR", "rz", 2, period, 0.3 },
		}
	end
	-- the head goes from one place to the next with nothing between, like a fly's
	s:clip("idle", {
		length = 9.6, loop = true, waves = hum(2.4, 3, 1),
		keys = stand({
			Hips = { { 0, -10, 0, 0, y = 1.0 } },
			Chest = { { 0, -8, 0, 0 }, { 5.8, -8, 0, 0 }, { 6.0, -2, -8, 0, e = "out" }, { 8.8, -2, -8, 0 }, { 9.1, -8, 0, 0 } },
			Neck = { { 0, 12, 0, 0 }, { 1.2, 12, 0, 0 }, { 1.27, 10, 28, 10, e = "out" }, { 2.3, 10, 28, 10 }, { 2.36, 6, 28, -14, e = "out" }, { 3.2, 6, 28, -14 }, { 3.27, 14, -24, 6, e = "out" }, { 4.5, 14, -24, 6 }, { 4.56, 12, 0, 0, e = "out" }, { 5.9, 12, 0, 0 }, { 5.98, -6, -26, 0, e = "out" }, { 7.2, -6, -26, 0 }, { 7.26, -8, -26, 16, e = "out" }, { 8.7, -8, -26, 16 }, { 8.78, 12, 0, 0, e = "out" }, { 9.6, 12, 0, 0 } },
			ArmR = { { 0, 16, 0, 24 }, { 5.7, 16, 0, 24 }, { 6.0, 62, 10, 8, e = "out" }, { 8.6, 62, 10, 8 }, { 8.72, 70, 10, 6, e = "in" }, { 9.1, 16, 0, 24 } },
			ArmRb = { { 0, 44, 0, -10 }, { 5.7, 44, 0, -10 }, { 6.0, 66, 0, 0, e = "out" }, { 8.7, 66, 0, 0 }, { 9.1, 44, 0, -10 } },
			HandR = { { 0, 12, 0, 0 }, { 5.7, 12, 0, 0 }, { 6.0, 40, 0, 0, e = "out" }, { 8.7, 40, 0, 0 }, { 9.1, 12, 0, 0 } },
			GripR = { { 0, 22, 0, 0 }, { 5.7, 22, 0, 0 }, { 6.0, -12, 0, 0, e = "out" }, { 8.62, -12, 0, 0 }, { 8.7, 74, 0, 0, e = "in" }, { 9.0, 74, 0, 0 }, { 9.3, 22, 0, 0 } },
			WingL = { { 0, 0, 56, 52 }, { 2.3, 0, 56, 52 }, { 2.38, 0, 34, 22, e = "out" }, { 2.52, 0, 56, 52, e = "in" }, { 4.5, 0, 56, 52 }, { 4.58, 0, 34, 22, e = "out" }, { 4.72, 0, 56, 52, e = "in" } },
			WingR = { { 0, 0, -56, -52 }, { 2.3, 0, -56, -52 }, { 2.38, 0, -34, -22, e = "out" }, { 2.52, 0, -56, -52, e = "in" }, { 4.5, 0, -56, -52 }, { 4.58, 0, -34, -22, e = "out" }, { 4.72, 0, -56, -52, e = "in" } },
			WingLa = { { 0, 0, 9, 14 } }, WingRa = { { 0, 0, -9, -14 } }, LowL = { { 0, 0, 42, 72 } }, LowR = { { 0, 0, -42, -72 } },
		}),
		faces = { { 0, "open" }, { 8.7, "blink" }, { 8.86, "open" } },
		cues = { { 1.24, "click" }, { 3.24, "click" }, { 5.96, "click" }, { 8.7, "click" } },
	})

	-- he comes out of the swarm bent double, holding himself with all four arms, and then everything opens at once
	local rise: { [string]: any } = {
		Hips = { { 0, -58, 0, 0, y = -2.2 }, { 0.4, -52, 0, 0, y = -1.8 }, { 0.72, 16, 0, 0, y = 2.2, e = "back" }, { 1.4, -10, 0, 0, y = 1.0 } },
		Chest = { { 0, -44, 0, 0 }, { 0.44, -40, 0, 0 }, { 0.76, 22, 0, 0, e = "back" }, { 1.4, -8, 0, 0 } },
		Neck = { { 0, -34, 0, 0 }, { 0.5, -30, 0, 0 }, { 0.68, 40, 0, 0, e = "out" }, { 1.0, 34, 0, 0 }, { 1.08, 12, 0, 0, e = "out" }, { 1.4, 12, 0, 0 } },
		JawL = { { 0, 0, 0, 0 }, { 0.56, 0, 0, 0 }, { 0.7, 0, 38, 0, e = "back" }, { 1.02, 0, 38, 0 }, { 1.2, 0, 0, 0 } }, JawR = { { 0, 0, 0, 0 }, { 0.56, 0, 0, 0 }, { 0.7, 0, -38, 0, e = "back" }, { 1.02, 0, -38, 0 }, { 1.2, 0, 0, 0 } },
		Tail1 = { { 0, 70, 0, 0 }, { 0.5, 60, 0, 0 }, { 0.8, -20, 0, 0, e = "back" }, { 1.4, 0, 0, 0 } },
	}
	both(rise, "Leg", "", { { 0, 110, 0, 4 }, { 0.44, 100, 0, 4 }, { 0.8, -6, 0, 10, e = "back" }, { 1.4, 19, 0, 5 } })
	both(rise, "Leg", "b", { { 0, -128, 0, 0 }, { 0.44, -118, 0, 0 }, { 0.8, -14, 0, 0 }, { 1.4, -50, 0, 0 } })
	both(rise, "Arm", "", { { 0, 74, 0, -34 }, { 0.44, 70, 0, -34 }, { 0.7, -10, 0, 98, e = "back" }, { 1.0, -8, 0, 88 }, { 1.4, 16, 0, 24 } })
	both(rise, "Arm", "b", { { 0, 116, 0, -20 }, { 0.44, 112, 0, -20 }, { 0.7, 18, 0, 0, e = "back" }, { 1.4, 44, 0, -10 } })
	both(rise, "Grip", "", { { 0, 70, 0, 0 }, { 0.5, 70, 0, 0 }, { 0.66, -22, 0, 0, e = "out" }, { 1.1, -16, 0, 0 }, { 1.4, 22, 0, 0 } })
	both(rise, "Sub", "", { { 0, 66, 0, -22 }, { 0.5, 60, 0, -22 }, { 0.78, 20, 0, 66, e = "back" }, { 1.4, 52, 0, -18 } })
	wings(rise, { { 0, 0 }, { 0.5, 0 }, { 0.72, 1.18, 0, 0, e = "back" }, { 1.08, 0.95 }, { 1.4, 0.1 } })
	stand(rise)
	for _, name in { "rise", "appear" } do
		s:clip(name, { length = 1.4, keys = rise, waves = hum(2.4, 5, 0), faces = { { 0, "blink" }, { 0.6, "angry" }, { 1.3, "open" } }, cues = { { 0.62, "roar" } } })
	end

	-- gone: he pulls everything in and the swarm takes him
	local fold: { [string]: any } = {
		Hips = { { 0, -10, 0, 0, y = 1.0 }, { 0.24, 6, 0, 0, y = 1.7, e = "out" }, { 0.7, -60, 0, 0, y = -1.8, e = "in" } },
		Chest = { { 0, -8, 0, 0 }, { 0.24, 10, 0, 0, e = "out" }, { 0.7, -48, 0, 0, e = "in" } }, Neck = { { 0, 12, 0, 0 }, { 0.24, 20, 0, 0 }, { 0.7, -36, 0, 0, e = "in" } },
		Tail1 = { { 0, 0, 0, 0 }, { 0.24, -16, 0, 0 }, { 0.7, 66, 0, 0, e = "in" } },
	}
	both(fold, "Leg", "", { { 0, 19, 0, 5 }, { 0.7, 108, 0, 4, e = "in" } })
	both(fold, "Leg", "b", { { 0, -50, 0, 0 }, { 0.7, -126, 0, 0, e = "in" } })
	both(fold, "Arm", "", { { 0, 16, 0, 24 }, { 0.24, 4, 0, 62, e = "out" }, { 0.7, 74, 0, -32, e = "in" } })
	both(fold, "Arm", "b", { { 0, 44, 0, -10 }, { 0.24, 30, 0, 0 }, { 0.7, 114, 0, -20, e = "in" } })
	wings(fold, { { 0, 0.1 }, { 0.24, 0.9, 0, 0, e = "out" }, { 0.7, -0.06, 0, 0, e = "in" } })
	s:clip("fold", { length = 0.7, hold = true, keys = stand(fold), waves = hum(2.4, 5, 0), faces = { { 0, "open" }, { 0.3, "blink" } } })

	-- while he looks for the next place: wings half open and never still, claws out, the head always at the enemy
	s:clip("walk", {
		length = 2.4, loop = true, waves = hum(1.2, 13, 1),
		keys = stand({
			Hips = { { 0, -20, 0, 0, y = 1.4 } }, Chest = { { 0, -12, 0, 0 } },
			Neck = { { 0, 24, 0, 0 }, { 0.7, 24, 0, 0 }, { 0.76, 24, 0, 14, e = "out" }, { 1.3, 24, 0, 14 }, { 1.36, 22, 10, -10, e = "out" }, { 1.9, 22, 10, -10 }, { 1.96, 24, 0, 0, e = "out" } },
			ArmL = { { 0, 30, 0, -40 } }, ArmLb = { { 0, 58, 0, 16 } }, ArmR = { { 0, 30, 0, 40 } }, ArmRb = { { 0, 58, 0, -16 } }, GripL = { { 0, 4, 0, 0 } }, GripR = { { 0, 4, 0, 0 } },
			LegL = { { 0, -4, 0, -6 } }, LegLb = { { 0, -46, 0, 0 } }, LegR = { { 0, -22, 0, 6 } }, LegRb = { { 0, -34, 0, 0 } },
		}, 0.52),
		faces = { { 0, "open" } },
	})

	-- ───── his attacks ─────
	-- Here, There: three places in a third of a second, and claws at the end of it
	local zig: { [string]: any } = {
		Hips = { { 0, -20, 0, 0, y = 1.4 }, { 0.12, -44, 0, 22, y = 1.0, e = "out" }, { 0.26, -44, 0, -24, y = 1.0, e = "out" }, { 0.4, -20, 34, 10, y = 1.6, e = "out" }, { 0.5, -44, -30, 0, y = 0.6, e = "in" }, { 0.68, -36, 26, 0, y = 0.6, e = "out" }, { 1.2, -20, 0, 0, y = 1.4 } },
		Chest = { { 0, -12, 0, 0 }, { 0.12, -6, 0, 0 }, { 0.4, 8, 36, 0, e = "out" }, { 0.5, -28, -38, 0, e = "in" }, { 0.68, -24, 36, 0, e = "out" }, { 0.84, -20, 28, 0 }, { 1.2, -12, 0, 0 } },
		Neck = { { 0, 24, 0, 0 }, { 0.12, 42, 0, 0 }, { 0.4, 14, -28, 0 }, { 0.5, 50, 26, 0 }, { 0.68, 44, -24, 0 }, { 1.2, 24, 0, 0 } },
		ArmR = { { 0, 30, 0, 40 }, { 0.12, -34, 0, 34, e = "out" }, { 0.4, 116, 0, 78, e = "out" }, { 0.5, 66, 0, -46, e = "in" }, { 0.62, 40, 0, -54 }, { 0.9, 34, 0, 0 }, { 1.2, 30, 0, 40 } },
		ArmRb = { { 0, 58, 0, -16 }, { 0.12, 20, 0, 0 }, { 0.4, 60, 0, 0 }, { 0.5, 8, 0, 0, e = "in" }, { 1.2, 58, 0, -16 } },
		ArmL = { { 0, 30, 0, -40 }, { 0.12, -34, 0, -34, e = "out" }, { 0.4, 6, 0, -30 }, { 0.54, 112, 0, -80, e = "out" }, { 0.68, 64, 0, 48, e = "in" }, { 0.84, 50, 0, 40 }, { 1.2, 30, 0, -40 } },
		ArmLb = { { 0, 58, 0, 16 }, { 0.12, 20, 0, 0 }, { 0.54, 62, 0, 0 }, { 0.68, 8, 0, 0, e = "in" }, { 1.2, 58, 0, 16 } },
		LegL = { { 0, -4, 0, -6 }, { 0.12, -46, 0, -6, e = "out" }, { 0.5, 20, 0, -14 }, { 1.2, -4, 0, -6 } }, LegR = { { 0, -22, 0, 6 }, { 0.12, -54, 0, 6, e = "out" }, { 0.5, 0, 0, 14 }, { 1.2, -22, 0, 6 } },
	}
	both(zig, "Grip", "", { { 0, 4, 0, 0 }, { 0.36, -26, 0, 0, e = "out" }, { 0.5, 10, 0, 0 }, { 0.8, -10, 0, 0 }, { 1.2, 4, 0, 0 } })
	wings(zig, { { 0, 0.52 }, { 0.1, 0.12, 0, 0, e = "out" }, { 0.36, 0.2 }, { 0.44, 1.1, 0, 0, e = "out" }, { 0.8, 0.9 }, { 1.2, 0.52 } })
	s:clip("attack", { length = 1.2, hit = 0.5, keys = stand(zig), waves = hum(1.2, 8, 0), faces = { { 0, "open" }, { 0.36, "angry" }, { 0.9, "open" } } })

	-- Black Breath: he fills up, and then he empties himself over all of them
	local breath: { [string]: any } = {
		Hips = { { 0, -20, 0, 0, y = 1.4 }, { 0.5, 26, 0, 0, y = 2.6, z = 1.0, e = "out" }, { 0.6, 28, 0, 0, y = 2.7, z = 1.0 }, { 0.7, -40, 0, 0, y = 1.0, z = -1.4, e = "in" }, { 1.3, -36, 0, 0, y = 1.1, z = -1.0 }, { 1.7, -20, 0, 0, y = 1.4 } },
		Chest = { { 0, -12, 0, 0 }, { 0.5, 30, 0, 0, e = "out" }, { 0.7, -28, 0, 0, e = "in" }, { 0.96, -24, -16, 0 }, { 1.24, -24, 16, 0 }, { 1.7, -12, 0, 0 } },
		Neck = { { 0, 24, 0, 0 }, { 0.5, 22, 0, 0 }, { 0.7, 46, 0, 0, e = "in" }, { 1.3, 44, 0, 0 }, { 1.7, 24, 0, 0 } },
		Tail1 = { { 0, 0, 0, 0 }, { 0.5, 40, 0, 0, e = "out" }, { 0.7, -36, 0, 0, e = "in" }, { 1.3, -26, 0, 0 }, { 1.7, 0, 0, 0 } }, Tail2 = { { 0, 0, 0, 0 }, { 0.5, 22, 0, 0 }, { 0.72, -20, 0, 0 }, { 1.7, 0, 0, 0 } },
		JawL = { { 0, 0, 0, 0 }, { 0.6, 0, 0, 0 }, { 0.68, 0, 46, 0, e = "out" }, { 1.3, 0, 44, 0 }, { 1.4, 0, 0, 0, e = "in" } }, JawR = { { 0, 0, 0, 0 }, { 0.6, 0, 0, 0 }, { 0.68, 0, -46, 0, e = "out" }, { 1.3, 0, -44, 0 }, { 1.4, 0, 0, 0, e = "in" } },
	}
	both(breath, "Arm", "", { { 0, 30, 0, 40 }, { 0.5, -30, 0, 74, e = "out" }, { 0.7, 24, 0, 66, e = "in" }, { 1.3, 20, 0, 62 }, { 1.7, 30, 0, 40 } })
	both(breath, "Arm", "b", { { 0, 58, 0, -16 }, { 0.5, 40, 0, 0 }, { 0.7, 20, 0, 0 }, { 1.7, 58, 0, -16 } })
	both(breath, "Sub", "", { { 0, 52, 0, -18 }, { 0.5, 10, 0, 50, e = "out" }, { 0.7, 30, 0, 44 }, { 1.7, 52, 0, -18 } })
	wings(breath, { { 0, 0.52 }, { 0.5, 1.2, 0, 0, e = "out" }, { 0.7, 0.7, -14, -30, e = "in" }, { 1.3, 0.8 }, { 1.7, 0.52 } })
	s:clip("breath", { length = 1.7, hit = 0.66, keys = stand(breath), waves = hum(1.2, 14, 0), faces = { { 0, "open" }, { 0.44, "angry" }, { 1.4, "open" } }, cues = { { 0.6, "roar" } } })

	-- The Egg: all four hands carry it up, and all four throw it down
	local egg: { [string]: any } = {
		Hips = { { 0, -20, 0, 0, y = 1.4 }, { 0.3, -30, 0, 0, y = 0.6 }, { 0.62, 18, 0, 0, y = 5.4, e = "out" }, { 0.76, 24, 0, 0, y = 5.8 }, { 0.9, -58, 0, 0, y = 2.4, e = "in" }, { 1.1, -50, 0, 0, y = 2.2 }, { 1.9, -20, 0, 0, y = 1.4 } },
		Chest = { { 0, -12, 0, 0 }, { 0.3, -26, 0, 0 }, { 0.7, 26, 0, 0, e = "out" }, { 0.9, -36, 0, 0, e = "in" }, { 1.2, -28, 0, 0 }, { 1.9, -12, 0, 0 } },
		Neck = { { 0, 24, 0, 0 }, { 0.3, 30, 0, 0 }, { 0.7, -18, 0, 0 }, { 0.9, 60, 0, 0, e = "in" }, { 1.9, 24, 0, 0 } }, Tail1 = { { 0, 0, 0, 0 }, { 0.7, 34, 0, 0 }, { 0.94, -44, 0, 0, e = "in" }, { 1.9, 0, 0, 0 } },
	}
	both(egg, "Arm", "", { { 0, 30, 0, 40 }, { 0.3, 60, 0, -14 }, { 0.64, 156, 0, -10, e = "out" }, { 0.78, 164, 0, -8 }, { 0.9, 44, 0, 8, e = "in" }, { 1.2, 34, 0, 30 }, { 1.9, 30, 0, 40 } })
	both(egg, "Arm", "b", { { 0, 58, 0, -16 }, { 0.3, 66, 0, 0 }, { 0.64, 30, 0, 0 }, { 0.9, 6, 0, 0, e = "in" }, { 1.9, 58, 0, -16 } })
	both(egg, "Sub", "", { { 0, 52, 0, -18 }, { 0.3, 74, 0, -10 }, { 0.64, 150, 0, -4, e = "out" }, { 0.9, 46, 0, 10, e = "in" }, { 1.9, 52, 0, -18 } })
	both(egg, "Sub", "b", { { 0, 56, 0, -34 }, { 0.64, 20, 0, 0 }, { 0.9, 8, 0, 0 }, { 1.9, 56, 0, -34 } })
	both(egg, "Grip", "", { { 0, 4, 0, 0 }, { 0.3, 34, 0, 0 }, { 0.8, 34, 0, 0 }, { 0.92, -26, 0, 0, e = "out" }, { 1.9, 4, 0, 0 } })
	wings(egg, { { 0, 0.52 }, { 0.3, 0.3 }, { 0.62, 1.1, 0, 0, e = "out" }, { 0.78, 1.3, 16 }, { 0.92, 0.5, -20, 0, e = "in" }, { 1.3, 0.9 }, { 1.9, 0.52 } })
	s:clip("egg", { length = 1.9, hit = 0.9, keys = stand(egg), waves = hum(1.2, 12, 0), faces = { { 0, "open" }, { 0.7, "angry" }, { 1.3, "open" } }, cues = { { 0.8, "growl" } } })

	-- Garden: down on the ground, all four hands in it up to the wrist, and the wings drive it out under everybody
	local garden: { [string]: any } = {
		Hips = { { 0, -20, 0, 0, y = 1.4 }, { 0.24, -8, 0, 0, y = 2.6, e = "out" }, { 0.44, -66, 0, 0, y = -2.0, e = "in" }, { 0.86, -64, 0, 0, y = -2.1 }, { 0.94, -58, 0, 0, y = -1.7, e = "out" }, { 1.4, -62, 0, 0, y = -2.0 }, { 1.8, -20, 0, 0, y = 1.4 } },
		Chest = { { 0, -12, 0, 0 }, { 0.24, 12, 0, 0 }, { 0.44, -24, 0, 0, e = "in" }, { 0.86, -30, 0, 0 }, { 0.94, -18, 0, 0, e = "out" }, { 1.4, -24, 0, 0 }, { 1.8, -12, 0, 0 } },
		Neck = { { 0, 24, 0, 0 }, { 0.44, 58, 0, 0, e = "in" }, { 0.86, 50, 0, 0 }, { 0.94, 74, 0, 0, e = "out" }, { 1.4, 70, 0, 0 }, { 1.8, 24, 0, 0 } },
		Tail1 = { { 0, 0, 0, 0 }, { 0.44, -58, 0, 0, e = "in" }, { 1.4, -62, 0, 0 }, { 1.8, 0, 0, 0 } }, Tail2 = { { 0, 0, 0, 0 }, { 0.5, -26, 0, 0 }, { 1.4, -28, 0, 0 }, { 1.8, 0, 0, 0 } },
	}
	both(garden, "Arm", "", { { 0, 30, 0, 40 }, { 0.24, 130, 0, 40, e = "out" }, { 0.44, 96, 0, 30, e = "in" }, { 1.4, 94, 0, 32 }, { 1.8, 30, 0, 40 } })
	both(garden, "Arm", "b", { { 0, 58, 0, -16 }, { 0.24, 50, 0, 0 }, { 0.44, 2, 0, -18, e = "in" }, { 1.4, 2, 0, -18 }, { 1.8, 58, 0, -16 } })
	both(garden, "Sub", "", { { 0, 52, 0, -18 }, { 0.24, 100, 0, 10 }, { 0.44, 88, 0, 24, e = "in" }, { 1.4, 88, 0, 24 }, { 1.8, 52, 0, -18 } })
	both(garden, "Sub", "b", { { 0, 56, 0, -34 }, { 0.44, 10, 0, -10, e = "in" }, { 1.4, 10, 0, -10 }, { 1.8, 56, 0, -34 } })
	both(garden, "Leg", "", { { 0, -10, 0, 6 }, { 0.44, 96, 0, 26, e = "in" }, { 1.4, 96, 0, 26 }, { 1.8, -10, 0, 6 } })
	both(garden, "Leg", "b", { { 0, -40, 0, 0 }, { 0.44, -112, 0, 0, e = "in" }, { 1.4, -112, 0, 0 }, { 1.8, -40, 0, 0 } })
	wings(garden, { { 0, 0.52 }, { 0.24, 1.1, 0, 0, e = "out" }, { 0.44, 0.7, 10 }, { 0.86, 0.6, 20 }, { 0.94, 1.15, 30, 0, e = "out" }, { 1.4, 0.9, 20 }, { 1.8, 0.52 } })
	s:clip("garden", { length = 1.8, hit = 0.86, keys = stand(garden), waves = hum(1.2, 16, 0), faces = { { 0, "open" }, { 0.4, "blink" }, { 0.84, "angry" }, { 1.5, "open" } } })

	-- Sting: folded into one long point, up, and straight down through them. Twice
	local sting: { [string]: any } = {
		Hips = { { 0, -20, 0, 0, y = 1.4 }, { 0.16, -34, 0, 0, y = 0.4, e = "out" }, { 0.36, 30, 0, 0, y = 1.0, e = "out" }, { 0.48, -110, 0, 0, y = 0.6 }, { 0.62, -150, 0, 0, y = -0.4, e = "in" }, { 0.8, -120, 0, 0, y = 0 }, { 1.02, 34, 0, 0, y = 1.0, e = "out" }, { 1.24, -110, 90, 0, y = 0.6 }, { 1.44, -150, 360, 0, y = -0.4, e = "in" }, { 1.62, -96, 360, 0, y = 0, e = "out" }, { 2.3, -20, 360, 0, y = 1.4 } },
		Chest = { { 0, -12, 0, 0 }, { 0.36, 14, 0, 0 }, { 0.5, 6, 0, 0 }, { 0.62, 0, 0, 0 }, { 1.02, 14, 0, 0 }, { 1.44, 0, 0, 0 }, { 1.7, -20, 0, 0 }, { 2.3, -12, 0, 0 } },
		Neck = { { 0, 24, 0, 0 }, { 0.36, 30, 0, 0 }, { 0.5, 44, 0, 0 }, { 0.62, 20, 0, 0 }, { 1.02, 30, 0, 0 }, { 1.44, 20, 0, 0 }, { 1.66, 60, 0, 0 }, { 2.3, 24, 0, 0 } },
		Tail1 = { { 0, 0, 0, 0 }, { 0.36, -20, 0, 0 }, { 0.5, 46, 0, 0 }, { 0.62, 50, 0, 0 }, { 0.8, -30, 0, 0, e = "back" }, { 1.02, -10, 0, 0 }, { 1.44, 50, 0, 0 }, { 1.62, -40, 0, 0, e = "back" }, { 2.3, 0, 0, 0 } },
	}
	both(sting, "Arm", "", { { 0, 30, 0, 40 }, { 0.36, 20, 0, 50 }, { 0.5, 160, 0, -4, e = "out" }, { 0.62, 176, 0, -8 }, { 0.82, 110, 0, 60, e = "out" }, { 1.02, 20, 0, 50 }, { 1.24, 160, 0, -4 }, { 1.44, 176, 0, -8 }, { 1.62, 90, 0, 80, e = "out" }, { 2.3, 30, 0, 40 } })
	both(sting, "Arm", "b", { { 0, 58, 0, -16 }, { 0.5, 6, 0, 0 }, { 0.62, 0, 0, 0 }, { 0.82, 30, 0, 0 }, { 1.02, 50, 0, 0 }, { 1.24, 6, 0, 0 }, { 1.44, 0, 0, 0 }, { 1.7, 30, 0, 0 }, { 2.3, 58, 0, -16 } })
	both(sting, "Leg", "", { { 0, -10, 0, 6 }, { 0.36, 30, 0, 6 }, { 0.5, -10, 0, 0 }, { 0.62, -14, 0, 0 }, { 0.84, 60, 0, 20, e = "out" }, { 1.24, -10, 0, 0 }, { 1.44, -14, 0, 0 }, { 1.64, 70, 0, 24, e = "out" }, { 2.3, -10, 0, 6 } })
	wings(sting, { { 0, 0.52 }, { 0.2, 1.3, 20, 0, e = "out" }, { 0.36, 0.7 }, { 0.5, -0.05, -8, 14, e = "in" }, { 0.64, -0.05, -8, 14 }, { 0.8, 1.2, 10, 0, e = "out" }, { 1.06, 0.6 }, { 1.24, -0.05, -8, 14 }, { 1.46, -0.05, -8, 14 }, { 1.62, 1.3, 10, 0, e = "out" }, { 2.3, 0.52 } })
	s:clip("special", { length = 2.3, hit = 0.62, keys = stand(sting), waves = hum(1.2, 10, 0), faces = { { 0, "open" }, { 0.3, "angry" }, { 1.9, "open" } }, cues = { { 0.3, "growl" } } })

	-- Only One Fly. 0.00 it sits on his finger. 0.52 he lets it go. 1.25 it has landed, and he leans over all of them and waits.
	-- 1.60 all four arms rise, the wings open one pair after the other. 2.20 down. 2.70 up out of the ground. 3.40 he claps:
	-- the jaws shut. 4.10 he tears the hive open
	local one: { [string]: any } = {
		Hips = { { 0, -6, 0, 0, y = 1.0 }, { 0.5, -6, 0, 0, y = 1.0 }, { 0.9, -14, 0, 0, y = 1.0 }, { 1.3, -34, 0, 0, y = 0.6, z = -1.4, e = "smooth" }, { 1.58, -36, 0, 0, y = 0.5, z = -1.5 }, { 2.04, 14, 0, 0, y = 2.6, z = 0.6, e = "out" }, { 2.2, -44, 0, 0, y = 0, z = -1.4, e = "in" }, { 2.56, -40, 0, 0, y = 0 }, { 2.72, 8, 0, 0, y = 1.8, e = "out" }, { 3.2, 12, 0, 0, y = 2.0 }, { 3.4, -30, 0, 0, y = 0.6, z = -1, e = "in" }, { 3.9, -34, 0, 0, y = 0.4, z = -1 }, { 4.1, 20, 0, 0, y = 2.4, e = "out" }, { 4.6, 16, 0, 0, y = 2.2 } },
		Chest = { { 0, -4, 0, 0 }, { 0.5, -4, 0, 0 }, { 1.3, -26, 0, 0, e = "smooth" }, { 1.58, -28, 0, 0 }, { 2.04, 20, 0, 0, e = "out" }, { 2.2, -34, 0, 0, e = "in" }, { 2.56, -30, 0, 0 }, { 2.72, 14, 0, 0, e = "out" }, { 3.2, 18, 0, 0 }, { 3.4, -26, 0, 0, e = "in" }, { 3.9, -30, 0, 0 }, { 4.1, 26, 0, 0, e = "out" } },
		Neck = { { 0, -4, -12, 0 }, { 0.3, -4, -12, 0 }, { 0.36, -4, -12, 18, e = "out" }, { 0.52, -4, -12, 18 }, { 0.6, 4, 0, 0, e = "out" }, { 1.3, 30, 0, 0 }, { 1.36, 30, 0, 22, e = "out" }, { 1.58, 30, 0, 22 }, { 1.64, 26, 0, -10, e = "out" }, { 2.04, -10, 0, 0 }, { 2.2, 40, 0, 0, e = "in" }, { 2.72, 4, 0, 0 }, { 3.2, -8, 0, 0 }, { 3.4, 36, 0, 0, e = "in" }, { 3.9, 38, 0, 0 }, { 4.1, 14, 0, 0, e = "out" } },
		ArmR = { { 0, 74, 8, 2 }, { 0.44, 74, 8, 2 }, { 0.52, 84, 8, 2, e = "out" }, { 0.9, 70, 8, 6 }, { 1.3, 40, 0, 44, e = "smooth" }, { 1.58, 38, 0, 48 }, { 2.04, 150, 0, 40, e = "out" }, { 2.2, 40, 0, 6, e = "in" }, { 2.56, 40, 0, 10 }, { 2.72, 120, 0, 60, e = "out" }, { 3.2, 84, 0, 104 }, { 3.4, 86, 0, -10, e = "in" }, { 3.9, 86, 0, -8 }, { 4.1, 40, 0, 110, e = "out" } },
		ArmRb = { { 0, 34, 0, 0 }, { 0.44, 34, 0, 0 }, { 0.52, 12, 0, 0, e = "out" }, { 1.3, 50, 0, -10 }, { 2.04, 30, 0, 0 }, { 2.2, 14, 0, 0, e = "in" }, { 2.72, 30, 0, 0 }, { 3.2, 14, 0, 0 }, { 3.4, 10, 0, 0 }, { 4.1, 20, 0, 0 } },
		HandR = { { 0, 52, 0, 0 }, { 0.44, 52, 0, 0 }, { 0.52, 20, 0, 0, e = "out" }, { 1.3, 12, 0, 0 } }, GripR = { { 0, -10, 0, 0 }, { 0.52, -10, 0, 0 }, { 0.7, 20, 0, 0 }, { 1.7, 10, 0, 0 }, { 2.04, -26, 0, 0 }, { 2.2, 20, 0, 0 }, { 2.72, -26, 0, 0 }, { 3.4, 0, 0, 0 }, { 3.6, 40, 0, 0 }, { 4.1, -30, 0, 0, e = "out" } },
		ArmL = { { 0, 6, 0, -14 }, { 0.9, 8, 0, -16 }, { 1.3, 40, 0, -44, e = "smooth" }, { 1.58, 38, 0, -48 }, { 2.04, 150, 0, -40, e = "out" }, { 2.2, 40, 0, -6, e = "in" }, { 2.56, 40, 0, -10 }, { 2.72, 120, 0, -60, e = "out" }, { 3.2, 84, 0, -104 }, { 3.4, 86, 0, 10, e = "in" }, { 3.9, 86, 0, 8 }, { 4.1, 40, 0, -110, e = "out" } },
		ArmLb = { { 0, 30, 0, 0 }, { 1.3, 50, 0, 10 }, { 2.04, 30, 0, 0 }, { 2.2, 14, 0, 0, e = "in" }, { 2.72, 30, 0, 0 }, { 3.2, 14, 0, 0 }, { 3.4, 10, 0, 0 }, { 4.1, 20, 0, 0 } },
		GripL = { { 0, 24, 0, 0 }, { 1.7, 10, 0, 0 }, { 2.04, -26, 0, 0 }, { 2.2, 20, 0, 0 }, { 2.72, -26, 0, 0 }, { 3.4, 0, 0, 0 }, { 3.6, 40, 0, 0 }, { 4.1, -30, 0, 0, e = "out" } },
		JawL = { { 0, 0, 0, 0 }, { 1.7, 0, 0, 0 }, { 2.0, 0, 34, 0 }, { 2.18, 0, 34, 0 }, { 2.24, 0, -6, 0, e = "in" }, { 3.0, 0, 0, 0 }, { 3.2, 0, 46, 0 }, { 3.4, 0, -10, 0, e = "in" }, { 3.96, 0, -8, 0 }, { 4.1, 0, 50, 0, e = "out" } },
		JawR = { { 0, 0, 0, 0 }, { 1.7, 0, 0, 0 }, { 2.0, 0, -34, 0 }, { 2.18, 0, -34, 0 }, { 2.24, 0, 6, 0, e = "in" }, { 3.0, 0, 0, 0 }, { 3.2, 0, -46, 0 }, { 3.4, 0, 10, 0, e = "in" }, { 3.96, 0, 8, 0 }, { 4.1, 0, -50, 0, e = "out" } },
		Tail1 = { { 0, 0, 0, 0 }, { 1.58, 10, 0, 0 }, { 2.04, 30, 0, 0 }, { 2.2, -40, 0, 0, e = "in" }, { 2.8, 0, 0, 0 }, { 4.1, 30, 0, 0 } },
	}
	both(one, "Sub", "", { { 0, 52, 0, -18 }, { 1.3, 52, 0, -18 }, { 1.62, 40, 0, 20 }, { 2.04, 110, 0, 50, e = "out" }, { 2.2, 40, 0, 0, e = "in" }, { 2.72, 90, 0, 50, e = "out" }, { 3.2, 70, 0, 84 }, { 3.4, 74, 0, -14, e = "in" }, { 3.9, 74, 0, -12 }, { 4.1, 40, 0, 96, e = "out" } })
	both(one, "Sub", "b", { { 0, 56, 0, -34 }, { 1.3, 56, 0, -34 }, { 1.62, 40, 0, 0 }, { 2.2, 20, 0, 0 }, { 3.4, 14, 0, 0 } })
	wings(one, { { 0, 0.02 }, { 1.58, 0.02 }, { 1.8, 0.8, 0, 0, e = "back" }, { 2.04, 1.25, 10 }, { 2.2, 0.5, -30, -10, e = "in" }, { 2.5, 0.7 }, { 2.72, 1.1, 0, 0, e = "out" }, { 3.2, 1.2 }, { 3.4, 0.5, 0, -40, e = "in" }, { 3.9, 0.5, 0, -40 }, { 4.1, 1.3, 14, 0, e = "out" }, { 4.6, 1.2 } })
	-- the lower pair of wings waits for the upper one
	for _, half in { { "L", -1 }, { "R", 1 } } do
		local rows = one["Low" .. (half[1] :: string)]
		rows[3][1] = 1.98
	end
	-- the scene of an SS beast is shorter: what comes after the third blow at 3.4 is over sooner
	local quick: { [string]: any } = {}
	for name, list in stand(one) :: { [string]: { any } } do
		local out = {}
		for i, key in list do
			local copy = table.clone(key)
			copy[1] = if key[1] > 3.4 then 3.4 + (key[1] - 3.4) * 0.57 else key[1]
			out[i] = copy
		end
		quick[name] = out
	end
	s:clip("ultimate", { length = 4.2, hit = 2.2, hold = true, keys = quick, waves = hum(2.4, 6, 0.4), faces = { { 0, "blink" }, { 0.3, "open" }, { 1.6, "angry" }, { 2.6, "open" }, { 3.1, "angry" } } })

	s:clip("hurt", {
		length = 0.5, waves = hum(1.2, 10, 0),
		keys = stand({
			Hips = { { 0, 10, 0, 0, y = 0.8, z = 0.7 }, { 0.12, 18, 0, 12, y = 0.6, z = 1.0 }, { 0.5, -20, 0, 0, y = 1.4 } },
			Chest = { { 0, 18, 14, 0 }, { 0.5, -12, 0, 0 } }, Neck = { { 0, 30, -24, 16 }, { 0.08, 0, 20, -14, e = "out" }, { 0.2, 26, -10, 8, e = "out" }, { 0.5, 24, 0, 0 } },
		}, 0.9),
		faces = { { 0, "hurt" }, { 0.4, "open" } },
	})

	-- he falls the way flies do: on his back, legs in the air, one last turn, and then the legs fold
	local down: { [string]: any } = {
		Hips = { { 0, -20, 0, 0, y = 1.4 }, { 0.24, 40, 120, 0, y = 3.4, e = "out" }, { 0.8, 92, 360, 0, y = -4.2, e = "fall" }, { 0.9, 84, 430, 0, y = -3.8, e = "out" }, { 1.0, 90, 470, 0, y = -4.3, e = "in" }, { 1.6, 90, 500, 0, y = -4.4 } },
		Chest = { { 0, -12, 0, 0 }, { 0.8, 8, 0, 0 }, { 1.6, -16, 0, 0 } }, Neck = { { 0, 24, 0, 0 }, { 0.8, 30, 0, 0 }, { 1.6, 6, 14, 0 } },
	}
	both(down, "Arm", "", { { 0, 30, 0, 40 }, { 0.8, 96, 0, 50 }, { 1.2, 90, 0, 40 }, { 1.6, 74, 0, -20, e = "in" } })
	both(down, "Arm", "b", { { 0, 58, 0, -16 }, { 0.8, 20, 0, 0 }, { 1.2, 30, 0, 0 }, { 1.6, 100, 0, 0, e = "in" } })
	both(down, "Leg", "", { { 0, -10, 0, 6 }, { 0.8, 70, 0, 20 }, { 1.2, 64, 0, 16 }, { 1.6, 96, 0, 4, e = "in" } })
	both(down, "Leg", "b", { { 0, -40, 0, 0 }, { 0.8, -30, 0, 0 }, { 1.6, -110, 0, 0, e = "in" } })
	wings(down, { { 0, 0.52 }, { 0.24, 1.2 }, { 0.8, 0.6, 0, -40 }, { 1.6, 0.4, 0, -50 } })
	s:clip("fall", { length = 1.6, hold = true, keys = stand(down), faces = { { 0, "hurt" } }, cues = { { 0.1, "growl" } } })

	-- pleased: he takes a bow with two hands and goes on rubbing the other two
	s:clip("happy", {
		length = 4.8, loop = true, waves = hum(2.0, 8, 1.4),
		keys = stand({
			Hips = { { 0, -10, 0, 0, y = 1.0 }, { 0.9, -26, 0, 0, y = 0.8, e = "smooth" }, { 2.0, -26, 0, 0, y = 0.8 }, { 2.7, 6, 0, 0, y = 2.2, e = "back" }, { 4.0, 4, 0, 0, y = 2.0 }, { 4.8, -10, 0, 0, y = 1.0 } },
			Chest = { { 0, -8, 0, 0 }, { 0.9, -30, 0, 0, e = "smooth" }, { 2.0, -30, 0, 0 }, { 2.7, 10, 0, 0 }, { 4.8, -8, 0, 0 } },
			Neck = { { 0, 12, 0, 0 }, { 0.9, 20, 0, 0 }, { 2.0, 20, 0, 0 }, { 2.06, 20, 0, 24, e = "out" }, { 2.7, 0, 0, 24 }, { 2.76, 0, 0, -22, e = "out" }, { 3.4, 0, 0, -22 }, { 3.46, 0, 0, 12, e = "out" }, { 4.2, 6, 0, 12 }, { 4.26, 12, 0, 0, e = "out" }, { 4.8, 12, 0, 0 } },
			ArmR = { { 0, 16, 0, 24 }, { 0.9, 44, 30, -30, e = "smooth" }, { 2.0, 44, 30, -30 }, { 2.7, 60, 0, 80, e = "back" }, { 4.0, 56, 0, 76 }, { 4.8, 16, 0, 24 } }, ArmRb = { { 0, 44, 0, -10 }, { 0.9, 96, 0, 0 }, { 2.0, 96, 0, 0 }, { 2.7, 50, 0, 0 }, { 4.8, 44, 0, -10 } },
			ArmL = { { 0, 16, 0, -24 }, { 0.9, -26, 0, -56, e = "smooth" }, { 2.0, -26, 0, -56 }, { 2.7, 60, 0, -80, e = "back" }, { 4.0, 56, 0, -76 }, { 4.8, 16, 0, -24 } },
		}, 0.8),
		faces = { { 0, "happy" } },
	})

	-- ───── aura ─────
	-- 0 while he comes in or goes, 1 when he stands
	local function alive(c: any): number
		local up = c.clip("rise") or c.clip("appear")
		if up then
			return Ease.outCubic(Ease.at(up, 0.5, 1.1))
		end
		local gone = c.clip("fold")
		if gone then
			return 1 - Ease.at(gone, 0.05, 0.45)
		end
		local fell = c.clip("fall")
		return if fell then 1 - Ease.at(fell, 0.5, 1.0) else 1
	end
	s:aura(function(d, t, c)
		local live = alive(c) * c.power
		local waist: Vector3 = c.bone("Waist").Position
		local size = if c.big then 1.12 else 1
		if not c.big then
			Devil.gloom(d, waist + Vector3.new(0, 1.2, 0), 16, 17, GLOOM, 0.8 * live)
		end
		-- the wings are too fast to be seen: only where they have been
		for side = -1, 1, 2 do
			local L = if side < 0 then "L" else "R"
			local root: CFrame, half: CFrame, low: CFrame = c.bone("Wing" .. L), c.bone("Wing" .. L .. "a"), c.bone("Low" .. L)
			local k = if c.big then 1 else 0.71
			local tip = half * Vector3.new(side * 7.4 * k, 0.6 * k, 0)
			local mid = half * Vector3.new(side * 2 * k, -0.4 * k, 0)
			local open = math.clamp((root.Position - tip).Magnitude, 0, 12) / 12
			if live > 0.05 then
				d:lick(root.Position, root.Position:Lerp(mid, 0.6), mid:Lerp(tip, 0.5), tip, 1.4 * k, 4.6 * k, BLUR, MIDDLE, 0.3 * live * open, "soft")
				if not d.low then
					local far = low * Vector3.new(side * 7.6 * k, -1 * k, 0)
					d:lick(low.Position, low.Position:Lerp(far, 0.33), low.Position:Lerp(far, 0.66), far, 1.2 * k, 3.8 * k, BLUR, MIDDLE, 0.26 * live, "soft")
				end
			end
		end
		-- the light in his back beats twice, and waits
		local x = t * 0.8 % 1
		local beat = Ease.bump(math.clamp(x / 0.22, 0, 1)) + 0.7 * Ease.bump(math.clamp((x - 0.24) / 0.24, 0, 1))
		d:light(c.bone("Tail2").Position + Vector3.new(0, 0.6, 0), ACID, 15, (0.7 + 0.7 * beat) * live)
		d:light((c.bone("Head") * CFrame.new(0, 0.6, -2.4)).Position, LIME, 9, 0.7 * live)
		-- the ring of light, tilted
		local body = CFrame.new(waist)
		Devil.halo(d, body * CFrame.new(0, -0.8 * size, 0) * CFrame.Angles(0.16, 0, -0.18), 7.2 * size, t * 1.3, 0.42 * size, RING, (if c.big then 0.5 else 0.85) * live)
	end)
	s:aura(function(d, t, c)
		local live = alive(c)
		-- the fly that sits on his finger while he waits
		local idle = c.clip("idle")
		if idle and live > 0.9 and not c.big then
			local x = idle % 9.6
			if x > 5.2 and x < 8.72 then
				local hand: CFrame = c.bone("GripR")
				local seat = (hand * CFrame.new(0, -1.6, 0)).Position + Vector3.new(0, 0.3, 0)
				local come = Ease.outCubic(Ease.at(x, 5.2, 6.1))
				local p = seat + Vector3.new(math.sin(x * 9) * 3, 4 + math.sin(x * 14), math.cos(x * 7) * 3) * (1 - come)
				local cf = CFrame.new(p) * CFrame.Angles(0, 0.6 + 6 * (1 - come), 0)
				d:box(cf, Vector3.new(0.3, 0.26, 0.6), BLACK, 1, "smooth")
				d:box(cf * CFrame.new(0, 0.08, 0.2), Vector3.new(0.26, 0.24, 0.3), LIME, 1)
				d:light(p, LIME, 6, 0.8 * c.power)
			end
		end
		if c.big or live <= 0.02 then
			return
		end
		local waist: Vector3 = c.bone("Waist").Position
		SWARM.rise = live
		Devil.flies(d, CFrame.new(waist), t, SWARM)
		-- broken pieces of comb hang round him
		local ground = CFrame.new(c.root.Position) * CFrame.new(0, 0.1, 0)
		for i = 1, if d.low then 4 else 9 do
			local a, b = Ease.rand(i * 3.3), Ease.rand(i * 5.7)
			local turn = i / 9 * math.pi * 2 + t * 0.16
			local far = 6.2 + 3.4 * b
			local own = Ease.back(math.clamp(live * 1.5 - 0.5 * a, 0, 1))
			local cf = ground * CFrame.new(math.cos(turn) * far, (1.0 + 10 * ((i * 0.618) % 1) + 0.3 * math.sin(t * 1.4 + i)) * own, math.sin(turn) * far) * CFrame.Angles(i + 0.3 * math.sin(t * 0.6 + i), t * 0.5 * (a - 0.5) + i, 0.5)
			local r = (0.34 + 0.6 * b * b) * own
			Devil.comb(d, cf, r, r * 0.8, SHELL, 1, "smooth")
			Devil.comb(d, cf, r * 0.62, r * 0.86, if i % 3 == 0 then ACID else RIM, 1)
		end
		-- the ground under him has burst open like a cell: broken plates stand up round it, and it is full
		local yaw = ground * CFrame.Angles(0, 0.4, 0)
		Devil.comb(d, yaw, 4.3 * live, 0.14, BLACK, 1, "smooth")
		Devil.comb(d, yaw * CFrame.new(0, 0.03, 0), 3.7 * live, 0.14, POOL, 1)
		Devil.comb6(d, yaw * CFrame.new(0, 0.1, 0), 3.75 * live, 0.08, 0.1, ACID, 0.8 * c.power)
		for i = 1, if d.low then 6 else 12 do
			local a, b = Ease.rand(i * 4.1), Ease.rand(i * 6.3)
			local turn = (i + 0.5 * a) / 12 * math.pi * 2
			local out = 4.1 + (if i % 2 == 0 then 1.1 else 0)
			local w = (1.5 + 0.8 * b) * live
			local cf = yaw * CFrame.Angles(0, turn, 0) * CFrame.new(0, 0.12 + 0.34 * live * (if i % 2 == 0 then 0.5 else 1), -out) * CFrame.Angles(math.rad((if i % 2 == 0 then 14 else 34) * live), (a - 0.5) * 0.7, (b - 0.5) * 0.3)
			d:box(cf, Vector3.new(w, 0.36, w * 0.8), SHELL, 1, "slate")
			if i % 2 == 1 then
				d:box(cf * CFrame.new(0, -0.2, 0.1), Vector3.new(w * 0.9, 0.06, w * 0.7), ACID, 0.8 * c.power)
			end
		end
		for i = 1, if d.low then 3 else 6 do
			-- bubbles rise in it and burst
			local a = i * 2.4
			local x = (t * (0.5 + 0.3 * Ease.rand(i)) + Ease.rand(i * 9)) % 1
			local swell = (0.7 + 0.5 * Ease.rand(i * 5)) * Ease.outQuad(math.min(1, x / 0.8)) * (if x > 0.8 then 0 else 1) * live
			if swell > 0.1 then
				local p = yaw * CFrame.new(math.cos(a) * 2.2, 0.1, math.sin(a) * 2.2)
				d:ball(p, swell, RIM, 1, "smooth")
				d:ball(p * CFrame.new(swell * 0.2, swell * 0.34, -swell * 0.2), swell * 0.16, LIME, 1)
			end
		end
		d:emit("mist", ground * CFrame.new(0, 0.9, 0), Vector3.new(12, 0.6, 12), 1.5, 1.1 * live * c.power, SOUP)
		d:light(ground.Position + Vector3.new(0, 1.6, 0), ACID, 20, (0.9 + 0.2 * math.sin(t * 2.6)) * live * c.power)
	end)
end
