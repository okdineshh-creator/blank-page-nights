--!strict
-- Naberius, the Kid: a small black hood with horns that are too big, one sleeve that is too long, and a window where its face
-- should be. It never walks. It sits on the edge of a window that floats flat in the air, with its feet over the stars.
-- Habit: it turns a cube of light over its palm, reaches down into the window, takes out a star, looks at it and closes its hand.
-- Then two very large eyes open in the window under it, and it pats the frame until they close again.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Devil = require(script.Parent.Parent.Devil)
local Ease = Kit.Ease
local bar, cut, block, pane = Devil.bar, Devil.cut, Devil.block, Devil.pane

local WHITE, PALE, NIGHT = Color3.fromHex("EEF4FF"), Color3.fromHex("A9BEEA"), Color3.fromHex("0E1236")
local BLACK = Color3.fromHex("0C0D14")
local RING: { Color3 } = { Color3.fromHex("F2F7FF"), Color3.fromHex("8FB4FF") }
local GLOOM: { Color3 } = { Color3.fromHex("10142E"), Color3.fromHex("080A1A"), Color3.fromHex("05060E") }
local VEIL: { Color3 } = { Color3.fromHex("6E8CFF"), Color3.fromHex("3A46B8"), Color3.fromHex("141A52") }
local SMOKE: { Color3 } = { Color3.fromHex("1A2050"), Color3.fromHex("0C1030"), Color3.fromHex("05060E") }
local FADE, MIDDLE = { 0.85, 0.6, 0 }, { 0, 1, 1, 0 }
local SKY: Devil.Night = { pane = NIGHT, glow = VEIL, frame = PALE, star = WHITE, seed = 21, stars = 14, deep = 1.8, bare = true }

-- how far out, up and back in the horns go, { x, y, z, thickness }
local HORN = { { 0.5, 1.02, 0.1, 0.44 }, { 1.05, 1.06, 0.1, 0.43 }, { 1.5, 1.56, 0.06, 0.36 }, { 1.44, 2.26, -0.04, 0.27 }, { 1.08, 2.76, -0.16, 0.18 }, { 0.74, 3.02, -0.24, 0.08 } }
local UP = Vector3.new(0, 1, 0)
local WIDE, DEEP = 3.3, 2.7 -- the window it sits on

return function(s: Kit.Builder, tier: number?)
	local _ = tier
	s:palette({
		ink = "262936", plate = "3A3F50", cloth = "1D1F2B", edge = "E4EAF4", glow = "AEC0E6", star = "F4F8FF",
		night = "121742", dark = "171923",
	})
	s.info.floats = true
	s.info.line = "DDEBFF"
	s.info.change = { shell = "plate", dark = BLACK, glow = PALE, hot = WHITE, title = "The Other Side of the Window" }
	local neon: any = { mat = "neon", shadow = false, line = false }
	local fine: any = { d = 2 }
	local flat: any = { shadow = false, line = false }
	local mark: any = { d = 2, shadow = false, line = false }

	-- ───── the window it sits on ─────
	s:bone("Sill", "Root", { 0, 0.72, 0.62 }, { -90, 0, 0 }) -- its glass looks up: -z of this bone is the sky
	pane(s, "Sill", { 0, 0, 0 }, WIDE, DEEP, 0.17, "night", "glow", "star", 5, { seed = 3, thick = 0.12, side = 1, line = true })
	for _, corner in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
		s:box("Sill", { 0.34, 0.34, 0.3 }, { corner[1] * (WIDE + 0.17) / 2, corner[2] * (DEEP + 0.17) / 2, 0 }, "dark", { rot = { 0, 0, 45 } })
	end

	-- ───── body: a robe that is too wide, ending in points ─────
	s:bone("Hips", "Root", { 0, 0.98, -0.34 })
	s:mirror(function(side, L)
		local a, b = "Leg" .. L, "Leg" .. L .. "b"
		s:bone(a, "Hips", { side * 0.29, 0.02, -0.04 })
		block(s, a, { 0.52, 0.6, 0.56 }, { 0, -0.24, 0 }, "ink", 0.05)
		s:bone(b, a, { 0, -0.5, 0 })
		block(s, b, { 0.56, 0.52, 0.62 }, { 0, -0.24, -0.02 }, "dark", 0.05)
		s:box(b, { 0.6, 0.08, 0.66 }, { 0, -0.06, -0.02 }, "edge", mark)
		-- the hem of the robe, over the knee
		cut(s, a, { side * -0.24, 0.12, -0.34 }, { side * 0.36, 0.12, -0.34 }, { side * 0.3, -0.62, -0.42 }, 0.1, "cloth")
		bar(s, a, { side * -0.22, 0.1, -0.4 }, { side * 0.28, -0.58, -0.47 }, 0.06, 0.05, "edge", flat)
	end)
	s:box("Hips", { 1.3, 0.34, 0.86 }, { 0, 0.12, 0 }, "cloth")
	-- what hangs behind it, over the glass
	for i = -1, 1 do
		local n = "Tail" .. (i + 2)
		s:bone(n, "Hips", { i * 0.42, 0.2, 0.42 }, { -52, 0, i * 9 })
		cut(s, n, { -0.24, 0, 0 }, { 0.24, 0, 0 }, { i * 0.12, -1.35 + math.abs(i) * 0.22, 0.02 }, 0.1, if i == 0 then "plate" else "cloth")
		bar(s, n, { 0.2 * (if i == 0 then 1 else i), -0.02, 0.07 }, { i * 0.12, -1.25 + math.abs(i) * 0.22, 0.08 }, 0.06, 0.05, "edge", mark, { 0, 0, 1 })
	end
	s:sway({ "Tail1", "Tail2", "Tail3" }, { stiff = 26, damp = 5, wind = 7, lift = 12 })

	s:bone("Chest", "Hips", { 0, 0.18, 0 })
	block(s, "Chest", { 1.22, 1.06, 0.74 }, { 0, 0.52, 0 }, "ink", 0.06)
	s:box("Chest", { 1.34, 0.14, 0.84 }, { 0, 0.04, 0 }, "plate")
	local f = -0.4
	s:mirror(function(side)
		bar(s, "Chest", { side * 0.56, 1.02, f }, { side * 0.1, 0.08, f }, 0.09, 0.05, "edge", flat)
		cut(s, "Chest", { side * 0.2, 1.1, -0.3 }, { side * 0.98, 1.02, 0.1 }, { side * 1.18, 0.5, -0.42 }, 0.12, "cloth") -- a shoulder cape
		cut(s, "Chest", { side * 0.3, 1.16, -0.2 }, { side * 0.98, 0.98, 0.0 }, { side * 1.5, 1.66, 0.12 }, 0.14, "plate") -- one point on each shoulder
		cut(s, "Chest", { side * 0.32, 1.2, -0.27 }, { side * 0.44, 1.12, -0.27 }, { side * 1.52, 1.7, 0.08 }, 0.07, "edge", flat)
	end)
	-- the cube on its chest, seen from a corner
	local hexa = {}
	for i = 0, 6 do
		local a = math.rad(i * 60 + 30)
		hexa[i + 1] = { math.cos(a) * 0.25, 0.56 + math.sin(a) * 0.25, f - 0.03 }
	end
	for i = 1, 6 do
		bar(s, "Chest", hexa[i], hexa[i + 1], 0.06, 0.05, "star", neon)
		if i % 2 == 1 then
			bar(s, "Chest", { 0, 0.56, f - 0.03 }, hexa[i], 0.05, 0.05, "star", neon)
		end
	end

	-- ───── arms: one hand to show, and one sleeve that is much too long ─────
	s:mirror(function(side, L)
		local a, b, h = "Arm" .. L, "Arm" .. L .. "b", "Hand" .. L
		s:bone(a, "Chest", { side * 0.7, 0.86, 0 })
		block(s, a, { 0.46, 0.62, 0.5 }, { side * 0.06, -0.24, 0 }, "ink", 0.05)
		s:bone(b, a, { side * 0.06, -0.52, 0 })
		if side < 0 then
			block(s, b, { 0.44, 0.52, 0.48 }, { 0, -0.24, 0 }, "ink", 0.05)
			s:box(b, { 0.6, 0.16, 0.62 }, { 0, -0.42, 0 }, "plate")
			s:box(b, { 0.63, 0.06, 0.65 }, { 0, -0.5, 0 }, "edge", mark)
			s:bone(h, b, { 0, -0.54, 0 })
			s:box(h, { 0.42, 0.2, 0.4 }, { 0, -0.08, 0 }, "dark")
			for i = -1, 1 do
				s:box(h, { 0.12, 0.3, 0.13 }, { i * 0.15, -0.28, -0.08 }, "dark", if i == 0 then nil else fine)
			end
		else
			block(s, b, { 0.6, 0.6, 0.62 }, { 0, -0.26, 0 }, "cloth", 0.06)
			s:bone(h, b, { 0, -0.52, 0 })
			s:box(h, { 0.72, 0.62, 0.72 }, { 0, -0.26, 0 }, "cloth")
			s:box(h, { 0.76, 0.08, 0.76 }, { 0, -0.12, 0 }, "edge", mark)
		end
		s:socket(h, h, { 0, -0.4, 0 })
	end)
	s:bone("Cuff", "HandR", { 0, -0.5, 0 })
	s:box("Cuff", { 0.86, 0.5, 0.82 }, { 0, -0.2, 0 }, "cloth")
	s:box("Cuff", { 0.92, 0.12, 0.88 }, { 0, -0.44, 0 }, "edge", flat)
	s:box("Cuff", { 0.7, 0.04, 0.66 }, { 0, -0.5, 0 }, "night", { mat = "neon", shadow = false, line = false }) -- there is no hand in it, only night
	s:sway({ "Cuff" }, { stiff = 30, damp = 5, wind = 6, lift = 8 })

	-- ───── the head: larger than the body, a hood and a window ─────
	s:bone("Neck", "Chest", { 0, 1.04, -0.02 })
	s:bone("Head", "Neck", { 0, 0.04, 0 })
	s:box("Head", { 1.44, 1.3, 1.1 }, { 0, 0.68, 0.1 }, "ink")
	s:box("Head", { 1.66, 0.3, 1.38 }, { 0, 1.4, 0.04 }, "cloth")
	s:box("Head", { 1.62, 1.3, 0.24 }, { 0, 0.7, 0.68 }, "cloth")
	s:mirror(function(side)
		s:box("Head", { 0.2, 1.4, 1.3 }, { side * 0.78, 0.7, 0.04 }, "cloth")
		cut(s, "Head", { side * 0.87, 1.54, -0.66 }, { 0, 1.54, -0.66 }, { side * 0.03, 1.94, -1.0 }, 0.18, "cloth")
		cut(s, "Head", { side * 0.87, 1.6, -0.72 }, { side * 0.8, 1.52, -0.74 }, { side * 0.03, 2.0, -1.06 }, 0.08, "edge", flat)
		bar(s, "Head", { side * 0.79, 0.02, -0.64 }, { side * 0.82, 1.54, -0.66 }, 0.08, 0.07, "edge", flat)
		cut(s, "Head", { side * 0.86, 0.12, -0.56 }, { side * 0.86, 0.12, 0.5 }, { side * 0.74, -0.44, -0.36 }, 0.13, "cloth")
	end)
	-- the point of the hood falls back and has a small cube on its end
	s:bone("Tip1", "Head", { 0, 1.46, 0.5 }, { -34, 0, 0 })
	s:bone("Tip2", "Tip1", { 0, 0, 0.74 }, { -26, 0, 0 })
	s:tri("Tip1", { -0.7, 0.05, 0 }, { 0.7, 0.05, 0 }, { 0, 0.12, 1.0 }, 0.3, "cloth")
	s:tri("Tip2", { -0.24, 0.05, 0 }, { 0.24, 0.05, 0 }, { 0, 0.05, 0.8 }, 0.2, "plate")
	s:box("Tip2", { 0.24, 0.24, 0.24 }, { 0, 0.02, 0.9 }, "star", { mat = "neon", rot = { 45, 0, 45 }, shadow = false, line = false })
	s:sway({ "Tip1", "Tip2" }, { stiff = 24, damp = 5, wind = 7, lift = 9 })

	-- there is a second window in the back of the hood. Whoever walks in front of it is looked at as well
	s:bone("Nape", "Head", { 0, 0.74, 0.84 })
	pane(s, "Nape", { 0, 0, 0 }, 0.96, 0.96, 0.07, "night", "glow", "star", 3, { seed = 9, thick = 0.08, side = 1 })
	s:mirror(function(side)
		bar(s, "Head", { side * 0.84, 0.06, 0.6 }, { side * 0.84, 1.5, 0.6 }, 0.08, 0.07, "edge", mark, { 0, 0, 1 })
		cut(s, "Chest", { side * 0.62, 0.96, 0.4 }, { side * 0.44, 0.96, 0.4 }, { 0, 0.02, 0.42 }, 0.05, "edge", flat)
	end)
	s:bone("Face", "Head", { 0, 0.72, -0.5 })
	pane(s, "Face", { 0, 0, 0 }, 1.2, 1.2, 0.08, "night", "glow", "star", 4, { seed = 6, thick = 0.1 })
	s:mirror(function(side)
		local z = -0.12
		local function slit(a: { number }, b: { number }, wide: number, face: string)
			bar(s, "Face", a, b, wide, 0.08, "star", { mat = "neon", face = face, shadow = false, line = false })
		end
		-- narrow, and lower on the inside: it has already decided about you
		cut(s, "Face", { side * 0.08, -0.12, z }, { side * 0.14, 0.12, z }, { side * 0.54, 0.24, z }, 0.08, "star", { mat = "neon", face = "open|happy", shadow = false, line = false })
		cut(s, "Face", { side * 0.08, -0.12, z }, { side * 0.26, -0.16, z }, { side * 0.54, 0.24, z }, 0.08, "star", { mat = "neon", face = "open|happy", shadow = false, line = false })
		s:box("Face", { 0.3, 0.42, 0.08 }, { side * 0.29, 0.02, z }, "star", { mat = "neon", face = "angry", rot = { 0, 0, side * 14 }, shadow = false, line = false })
		slit({ side * 0.12, 0.02, z }, { side * 0.48, 0.02, z }, 0.045, "blink")
		slit({ side * 0.12, 0.1, z }, { side * 0.46, -0.06, z }, 0.08, "hurt")
	end)

	s:mirror(function(side)
		local points = {}
		for i, p in HORN do
			points[i] = { side * p[1], p[2], p[3], p[4] }
		end
		local spots, gap = Devil.spline(points, 6)
		for i, p in spots do
			local rot = Devil.lay({ p.up.X, p.up.Y, p.up.Z }, { 0, 0, -1 })
			local function on(far: number): { number }
				local at = p.at + p.up * far
				return { at.X, at.Y, at.Z }
			end
			if i == #spots then
				local x = p.up:Cross(Vector3.zAxis).Unit * p.d * 0.62
				local a = p.at - p.up * gap * 0.5
				s:tri("Head", { a.X + x.X, a.Y + x.Y, a.Z + x.Z }, { a.X - x.X, a.Y - x.Y, a.Z - x.Z }, on(gap * 0.85), p.d * 0.9, "edge")
			else
				s:box("Head", { p.d, gap * 0.9, p.d }, on(0), "dark", { rot = rot })
				s:box("Head", { p.d * 1.14, 0.06, p.d * 1.14 }, on(gap * 0.5), "edge", { rot = rot, shadow = false, line = false })
			end
		end
	end)
	-- a lamp made of nothing but edges hangs from one horn on a thread
	s:bone("Lamp", "Head", { 1.46, 1.7, -0.1 })
	s:box("Lamp", { 0.03, 0.6, 0.03 }, { 0, -0.3, 0 }, "glow", { mat = "neon", shadow = false, line = false })
	s:sway({ "Lamp" }, { stiff = 16, damp = 3, wind = 9, lift = 6 })
	s:socket("Mouth", "Face", { 0, 0, -0.3 })
	s:socket("Heart", "Chest", { 0, 0.56, -0.5 })

	-- ───── animation ─────
	local function hang(period: number, far: number?): { any }
		local k = far or 1
		return {
			{ "Hips", "y", 0.07 * k, period, 0.04 }, { "Sill", "y", 0.07 * k, period, 0 }, { "Sill", "ry", 2.4 * k, period * 2, 0 }, { "Sill", "rx", 1.6 * k, period, 0.2 },
			{ "Chest", "rx", 2, period, 0.12 }, { "Neck", "rx", -2, period, 0.22 }, { "ArmR", "rz", 3, period, 0.3 },
		}
	end
	local function both(keys: { [string]: any }, name: string, tail: string, rows: { { [any]: any } })
		for _, half in { { "L", -1 }, { "R", 1 } } do
			local side = half[2] :: number
			local out = {}
			for k, r in rows do
				out[k] = { r[1], r[2] or 0, side * (r[3] or 0), side * (r[4] or 0), e = r.e }
			end
			keys[name .. (half[1] :: string) .. tail] = out
		end
	end

	-- 0 to 5: it swings its feet and turns the cube. 5 to 9.4: the star. 9.6 to 13: the eyes under it
	s:clip("idle", {
		length = 14, loop = true, waves = hang(2),
		keys = {
			Hips = { { 0, 0, 0, 0 }, { 5.0, 0, 0, 0 }, { 5.8, -20, -34, 0, e = "smooth" }, { 6.7, -20, -34, 0 }, { 7.3, 0, 0, 0, e = "back" }, { 10.0, 0, 0, 0 }, { 10.5, -12, 28, 0, e = "smooth" }, { 12.6, -12, 28, 0 }, { 13.3, 0, 0, 0, e = "smooth" }, { 14, 0, 0, 0 } },
			Chest = { { 0, 6, 0, 0 }, { 5.0, 6, 0, 0 }, { 5.8, -24, -14, 6, e = "smooth" }, { 6.7, -24, -14, 6 }, { 7.3, 8, 0, 0, e = "back" }, { 9.0, 2, 0, 0 }, { 9.12, -8, 0, 0, e = "out" }, { 9.7, 6, 0, 0 }, { 10.5, -16, 10, 0, e = "smooth" }, { 12.6, -16, 10, 0 }, { 13.3, 6, 0, 0 }, { 14, 6, 0, 0 } },
			Neck = { { 0, -8, 10, 6 }, { 1.8, -8, 10, 6 }, { 2.3, -8, -16, -8, e = "back" }, { 4.4, -8, -16, -8 }, { 5.0, -8, 0, 0 }, { 5.8, -18, -10, 0 }, { 6.7, -18, -10, 0 }, { 7.3, -4, 12, 0, e = "smooth" }, { 8.9, -10, 12, 10 }, { 9.12, 8, 6, 0, e = "out" }, { 9.7, 0, 0, 0 }, { 10.4, -34, 26, 0, e = "smooth" }, { 12.6, -34, 26, 0 }, { 13.3, -8, 10, 6, e = "smooth" }, { 14, -8, 10, 6 } },
			Face = { { 0, 0, 0, 0 }, { 2.6, 0, 0, 0 }, { 2.72, 0, 0, 90, e = "back" }, { 3.05, 0, 0, 90 }, { 3.17, 0, 0, 180, e = "back" }, { 3.5, 0, 0, 180 }, { 3.62, 0, 0, 270, e = "back" }, { 3.95, 0, 0, 270 }, { 4.07, 0, 0, 360, e = "back" }, { 14, 0, 0, 360 } },
			LegL = { { 0, 62, 0, -6 }, { 0.5, 88, 0, -6 }, { 1.0, 62, 0, -6 }, { 1.5, 88, 0, -6 }, { 2.0, 62, 0, -6 }, { 2.5, 88, 0, -6 }, { 3.0, 62, 0, -6 }, { 3.5, 88, 0, -6 }, { 4.0, 62, 0, -6 }, { 4.5, 88, 0, -6 }, { 5.0, 74, 0, -6 }, { 9.8, 74, 0, -6 }, { 10.3, 96, 0, -8 }, { 12.8, 96, 0, -8 }, { 13.4, 88, 0, -6 }, { 14, 62, 0, -6 } },
			LegLb = { { 0, -46, 0, 0 }, { 0.5, -70, 0, 0 }, { 1.0, -46, 0, 0 }, { 1.5, -70, 0, 0 }, { 2.0, -46, 0, 0 }, { 2.5, -70, 0, 0 }, { 3.0, -46, 0, 0 }, { 3.5, -70, 0, 0 }, { 4.0, -46, 0, 0 }, { 4.5, -70, 0, 0 }, { 5.0, -66, 0, 0 }, { 9.8, -66, 0, 0 }, { 10.3, -96, 0, 0 }, { 12.8, -96, 0, 0 }, { 13.4, -70, 0, 0 }, { 14, -46, 0, 0 } },
			LegR = { { 0, 88, 0, 6 }, { 0.5, 62, 0, 6 }, { 1.0, 88, 0, 6 }, { 1.5, 62, 0, 6 }, { 2.0, 88, 0, 6 }, { 2.5, 62, 0, 6 }, { 3.0, 88, 0, 6 }, { 3.5, 62, 0, 6 }, { 4.0, 88, 0, 6 }, { 4.5, 62, 0, 6 }, { 5.0, 74, 0, 6 }, { 9.8, 74, 0, 6 }, { 10.3, 96, 0, 8 }, { 12.8, 96, 0, 8 }, { 13.4, 62, 0, 6 }, { 14, 88, 0, 6 } },
			LegRb = { { 0, -70, 0, 0 }, { 0.5, -46, 0, 0 }, { 1.0, -70, 0, 0 }, { 1.5, -46, 0, 0 }, { 2.0, -70, 0, 0 }, { 2.5, -46, 0, 0 }, { 3.0, -70, 0, 0 }, { 3.5, -46, 0, 0 }, { 4.0, -70, 0, 0 }, { 4.5, -46, 0, 0 }, { 5.0, -66, 0, 0 }, { 9.8, -66, 0, 0 }, { 10.3, -96, 0, 0 }, { 12.8, -96, 0, 0 }, { 13.4, -46, 0, 0 }, { 14, -70, 0, 0 } },
			ArmL = { { 0, 52, 0, -8 }, { 5.0, 52, 0, -8 }, { 5.8, 20, 0, -30 }, { 7.3, 20, 0, -30 }, { 8.0, 52, 0, -8 }, { 9.8, 52, 0, -8 }, { 10.5, 8, 0, -40 }, { 12.8, 8, 0, -40 }, { 13.5, 52, 0, -8, e = "smooth" }, { 14, 52, 0, -8 } },
			ArmLb = { { 0, 46, 0, 0 }, { 5.0, 46, 0, 0 }, { 5.8, 20, 0, 0 }, { 7.3, 20, 0, 0 }, { 8.0, 46, 0, 0 }, { 9.8, 46, 0, 0 }, { 10.5, 10, 0, 0 }, { 12.8, 10, 0, 0 }, { 13.5, 46, 0, 0 }, { 14, 46, 0, 0 } },
			HandL = { { 0, 70, 0, 0 } },
			-- the long sleeve: beside it; down through the glass; up with the star in front of the face; shut
			ArmR = { { 0, 8, 0, 20 }, { 5.0, 8, 0, 20 }, { 5.35, 60, 0, 40, e = "out" }, { 5.8, -18, 0, 34, e = "in" }, { 6.7, -24, 0, 30 }, { 7.3, 84, 0, 4, e = "back" }, { 8.9, 88, 0, 2 }, { 9.12, 76, 0, -4, e = "out" }, { 9.8, 8, 0, 20, e = "smooth" }, { 10.5, 6, 0, 44, e = "smooth" }, { 10.9, -4, 0, 30 }, { 11.2, 8, 0, 44 }, { 11.5, -4, 0, 30 }, { 11.8, 8, 0, 44 }, { 12.1, -4, 0, 30 }, { 12.8, 8, 0, 40 }, { 13.4, 8, 0, 20 }, { 14, 8, 0, 20 } },
			ArmRb = { { 0, 14, 0, 0 }, { 5.0, 14, 0, 0 }, { 5.8, 6, 0, 0 }, { 6.7, 6, 0, 0 }, { 7.3, 40, 0, 0, e = "back" }, { 8.9, 46, 0, 0 }, { 9.12, 60, 0, 0, e = "out" }, { 9.8, 14, 0, 0 }, { 14, 14, 0, 0 } },
			HandR = { { 0, 0, 0, 0 }, { 7.0, 0, 0, 0 }, { 7.3, 30, 0, 0 }, { 9.0, 30, 0, 0 }, { 9.12, 64, 0, 0, e = "out" }, { 9.7, 0, 0, 0 }, { 14, 0, 0, 0 } },
			-- the glass lurches when something looks up through it
			Sill = { { 0, 0, 0, 0 }, { 9.7, 0, 0, 0 }, { 9.9, 7, 0, 5, y = 0.12, e = "back" }, { 10.4, 0, 0, -3 }, { 11.0, 0, 0, 0 }, { 14, 0, 0, 0 } },
		},
		faces = { { 0, "open" }, { 2.2, "blink" }, { 2.35, "open" }, { 7.4, "angry" }, { 9.1, "blink" }, { 9.5, "open" }, { 9.85, "angry" }, { 10.6, "open" }, { 12.9, "blink" }, { 13.05, "open" } },
		cues = { { 2.66, "click" }, { 3.11, "click" }, { 3.56, "click" }, { 4.0, "click" }, { 9.1, "crush" } },
	})

	-- pleased: it spins on the glass, sleeve out
	s:clip("happy", {
		length = 2, loop = true, waves = hang(1, 1.4),
		keys = {
			Hips = { { 0, 0, 0, 0, y = 0.55 }, { 1, 0, 180, 0, y = 0.75 }, { 2, 0, 360, 0, y = 0.55 } }, Chest = { { 0, 6, 0, 4 }, { 1, 6, 0, -4 }, { 2, 6, 0, 4 } },
			Neck = { { 0, 6, 0, -8 }, { 1, 6, 0, 8 }, { 2, 6, 0, -8 } }, Face = { { 0, 0, 0, 0 }, { 0.12, 0, 0, 90, e = "back" }, { 1, 0, 0, 90 }, { 1.12, 0, 0, 180, e = "back" }, { 2, 0, 0, 180 } },
			LegL = { { 0, 30, 0, -6 } }, LegLb = { { 0, -50, 0, 0 } }, LegR = { { 0, 4, 0, 6 } }, LegRb = { { 0, -10, 0, 0 } },
			ArmL = { { 0, 30, 0, -70 } }, ArmLb = { { 0, 16, 0, 0 } }, ArmR = { { 0, 20, 0, 82 } }, ArmRb = { { 0, 8, 0, 0 } }, HandL = { { 0, 40, 0, 0 } }, HandR = { { 0, 0, 0, 0 } },
		},
		faces = { { 0, "happy" } },
	})

	-- after its master: it stands on the glass like on a board, low and sideways, and leans into it
	s:clip("walk", {
		length = 1.2, loop = true,
		waves = { { "Sill", "rz", 6, 1.2, 0 }, { "Sill", "y", 0.06, 0.6, 0 }, { "Hips", "y", 0.05, 0.6, 0.1 }, { "Hips", "rz", -5, 1.2, 0.05 }, { "Chest", "rz", 6, 1.2, 0.15 }, { "ArmR", "rz", 10, 0.6, 0 } },
		keys = {
			Sill = { { 0, 14, 0, 0, y = -0.05, z = 0.1 } },
			Hips = { { 0, -16, -62, 0, y = 0.62, z = 0.7 } }, Chest = { { 0, -18, 24, 0 } }, Neck = { { 0, 16, 36, 0 } },
			LegL = { { 0, 46, 0, -26 } }, LegLb = { { 0, -58, 0, 0 } }, LegR = { { 0, 8, 0, 30 } }, LegRb = { { 0, -34, 0, 0 } },
			ArmL = { { 0, 24, 0, -62 } }, ArmLb = { { 0, 30, 0, 0 } }, HandL = { { 0, 30, 0, 0 } },
			ArmR = { { 0, -34, 0, 58 } }, ArmRb = { { 0, 10, 0, 0 } }, HandR = { { 0, -8, 0, 0 } },
		},
		faces = { { 0, "open" } },
	})

	-- a fight begins: the glass turns upright behind it and stays there like a door. It bows, spreads its arms, and lets itself fall
	-- backwards into it
	local turnto: { [string]: any } = {
		Sill = { { 0, 0, 0, 0 }, { 0.2, -14, 0, 0, y = -0.1, e = "out" }, { 0.48, 90, 0, 0, y = 1.5, z = 0.7, e = "back" }, { 1.1, 90, 0, 0, y = 1.6, z = 0.7 } },
		Hips = { { 0, 0, 0, 0 }, { 0.26, 0, 0, 0, y = 0.7, e = "out" }, { 0.46, -26, 0, 0, y = 0.6 }, { 0.68, -26, 0, 0, y = 0.6 }, { 1.1, 74, 0, 0, y = 1.0, z = 3.0, e = "in" } },
		Chest = { { 0, 6, 0, 0 }, { 0.26, 10, 0, 0 }, { 0.46, -34, 0, 0, e = "out" }, { 0.68, -30, 0, 0 }, { 1.1, 14, 0, 0, e = "in" } },
		Neck = { { 0, -8, 0, 0 }, { 0.26, 0, 0, 0 }, { 0.46, -20, 0, 0 }, { 0.68, 26, 0, 0, e = "out" }, { 1.1, 0, 0, 0 } },
		Face = { { 0, 0, 0, 0 }, { 0.68, 0, 0, 0 }, { 0.78, 0, 0, 90, e = "back" }, { 0.9, 0, 0, 90 }, { 1.0, 0, 0, 180, e = "back" }, { 1.1, 0, 0, 180 } },
	}
	both(turnto, "Leg", "", { { 0, 74, 0, 6 }, { 0.26, 6, 0, 4, e = "out" }, { 0.68, 24, 0, 4 }, { 1.1, 20, 0, 10 } })
	both(turnto, "Leg", "b", { { 0, -66, 0, 0 }, { 0.26, -10, 0, 0 }, { 1.1, -14, 0, 0 } })
	both(turnto, "Arm", "", { { 0, 30, 0, 14 }, { 0.26, 10, 0, 40 }, { 0.46, 40, 0, 78, e = "out" }, { 0.68, 46, 0, 80 }, { 1.1, 70, 0, 96 } })
	both(turnto, "Arm", "b", { { 0, 30, 0, 0 }, { 0.46, 20, 0, 0 }, { 1.1, 4, 0, 0 } })
	s:clip("turn", { length = 1.1, hold = true, keys = turnto, faces = { { 0, "open" }, { 0.5, "blink" }, { 0.68, "angry" } }, cues = { { 0.44, "click" }, { 0.72, "click" }, { 0.94, "click" } } })

	-- the fight is over: it is pushed back out through the glass, which falls flat under it just in time
	local out: { [string]: any } = {
		Sill = { { 0, 90, 0, 0, y = 1.3, z = 0.7 }, { 0.2, 90, 0, 0, y = 1.3, z = 0.7 }, { 0.42, -12, 0, 0, y = -0.1, e = "in" }, { 0.55, 4, 0, 0 }, { 0.7, 0, 0, 0 } },
		Hips = { { 0, 40, 0, 0, y = 1.0, z = 2.2 }, { 0.2, -30, 0, 0, y = 1.3, z = 0.2, e = "out" }, { 0.44, 8, 0, 0, y = -0.05, e = "in" }, { 0.7, 0, 0, 0 } },
		Chest = { { 0, 20, 0, 0 }, { 0.2, -10, 0, 0 }, { 0.44, -22, 0, 0 }, { 0.7, 6, 0, 0, e = "back" } },
		Neck = { { 0, 20, 0, 0 }, { 0.44, -20, 0, 0 }, { 0.52, 0, 18, 6 }, { 0.6, 0, -14, -4 }, { 0.7, -8, 10, 6 } },
	}
	both(out, "Leg", "", { { 0, 10, 0, 20 }, { 0.2, 50, 0, 20 }, { 0.44, 80, 0, 8 }, { 0.7, 74, 0, 6 } })
	both(out, "Leg", "b", { { 0, -20, 0, 0 }, { 0.44, -60, 0, 0 }, { 0.7, -60, 0, 0 } })
	both(out, "Arm", "", { { 0, 60, 0, 80 }, { 0.2, 120, 0, 60 }, { 0.44, 10, 0, 50, e = "in" }, { 0.7, 30, 0, 14 } })
	both(out, "Arm", "b", { { 0, 10, 0, 0 }, { 0.44, 20, 0, 0 }, { 0.7, 30, 0, 0 } })
	s:clip("back", { length = 0.7, keys = out, faces = { { 0, "hurt" }, { 0.44, "blink" }, { 0.6, "open" } }, cues = { { 0.42, "click" } } })

	-- ───── aura ─────
	s:aura(function(d, t, c)
		local on = c.power
		local chest: CFrame = c.bone("Chest")
		local sill: CFrame = c.bone("Sill")
		Devil.gloom(d, chest.Position + UP * 0.4, 5, 5.2, GLOOM, 0.9 * on)
		-- the glass: real depth, whichever side we see it from
		local glass = sill * CFrame.new(0, 0, 0)
		Devil.window(d, glass, WIDE * 0.98, DEEP * 0.98, t, 0.96 * on, SKY)
		local idle = c.clip("idle")
		local x = if idle then idle % 14 else 0
		-- two eyes open down there. They are much larger than it is
		local look = Ease.outCubic(Ease.at(x, 9.75, 10.1)) * (1 - Ease.inCubic(Ease.at(x, 12.5, 12.9)))
		if look > 0.02 then
			local face = if sill:PointToObjectSpace(d.eye.Position).Z < 0 then -1 else 1
			local blink = 1 - Ease.bump(Ease.at(x, 11.2, 11.4))
			for side = -1, 1, 2 do
				local a, b = sill * Vector3.new(side * 0.28, -0.3, face * 0.14), sill * Vector3.new(side * 1.32, 0.34, face * 0.14)
				local bend = sill.UpVector * 0.1
				d:lick(a, a:Lerp(b, 0.33) + bend, a:Lerp(b, 0.66) + bend, b, 1.0 * look * blink, 0.5 * look * blink, VEIL, MIDDLE, 0.8 * on, "soft")
				d:lick(a, a:Lerp(b, 0.33) + bend, a:Lerp(b, 0.66) + bend, b, 0.46 * look * blink, 0.1, { WHITE, WHITE, PALE }, MIDDLE, on, "hard")
			end
			d:light(sill.Position + UP * 1.2, PALE, 9, 1.1 * look * on)
		end
		-- seen from behind, its eyes are in the window at the back. They follow whoever looks
		local nape: CFrame = c.bone("Nape")
		local from = nape:PointToObjectSpace(d.eye.Position)
		if from.Z > 0.5 then
			local far = from.Magnitude
			local gx, gy = math.clamp(from.X / far, -0.6, 0.6) * 0.14, math.clamp(from.Y / far, -0.6, 0.6) * 0.12
			local shut = Ease.bump(Ease.at((t * 0.31) % 1, 0.9, 0.96))
			for side = -1, 1, 2 do
				local cf = nape * CFrame.new(side * 0.21 + gx, gy, 0.1) * CFrame.Angles(0, 0, side * 0.42)
				d:box(cf, Vector3.new(0.3, 0.13 * (1 - 0.8 * shut), 0.05), WHITE, on)
			end
		end
		d:light((chest * CFrame.new(0, 0.6, -1.1)).Position, PALE, 7, 0.7 * on)
		Devil.halo(d, CFrame.new(chest.Position) * CFrame.new(0, -0.1, 0) * CFrame.Angles(0.16, 0, -0.24), 2.6, t * 1.5, 0.19, RING, on)
		Devil.halo(d, CFrame.new(chest.Position) * CFrame.new(0, 0.7, 0) * CFrame.Angles(-0.1, 0, 0.2), 2.0, -t * 1.9 + 2, 0.15, RING, 0.8 * on)
	end)
	s:aura(function(d, t, c)
		local on = c.power
		local sill: CFrame = c.bone("Sill")
		local idle = c.clip("idle")
		local x = if idle then idle % 14 else 0
		-- the cube over its palm
		local show = if idle then 1 - Ease.at(x, 5.0, 5.3) + Ease.at(x, 7.9, 8.2) - Ease.at(x, 9.9, 10.2) + Ease.at(x, 13.4, 13.7) else 0
		if show > 0.02 then
			local beat = math.floor(t * 1.7) + Ease.back(math.clamp((t * 1.7 % 1) / 0.35, 0, 1))
			local at = CFrame.new(c.bone("HandL").Position + Vector3.new(0, 0.62 + 0.05 * math.sin(t * 2.4), -0.1)) * CFrame.Angles(0.6, beat * math.pi / 2, 0.6)
			Devil.wire(d, at, 0.52 * show, 0.045, PALE, on)
			d:box(at * CFrame.Angles(beat, 0, beat), Vector3.new(0.2, 0.2, 0.2) * show, WHITE, 1, "neon")
		end
		-- the star it takes out of the sky, and what is left of it
		if idle and x > 6.1 and x < 10.4 then
			local cuff: CFrame = c.bone("Cuff")
			local at = (cuff * CFrame.new(0, -0.75, 0)).Position
			if x < 9.12 then
				local size = Ease.back(Ease.at(x, 6.1, 6.6)) * (1 + 0.12 * math.sin(t * 9)) * (1 - 0.5 * Ease.at(x, 8.9, 9.12))
				d:ball(at, 0.34 * size, WHITE, on)
				for i = 0, 1 do
					local dir = Vector3.new(math.cos(t * 0.8 + i * math.pi / 2), math.sin(t * 0.8 + i * math.pi / 2), 0)
					d:lick(at - dir * 0.9 * size, at - dir * 0.3 * size, at + dir * 0.3 * size, at + dir * 0.9 * size, 0.18 * size, 0.18 * size, { PALE, WHITE, PALE }, MIDDLE, 0.8 * on, "soft")
				end
				d:light(at, WHITE, 8, 1.2 * size * on)
			else
				local h = x - 9.12
				d:sparks(at, h, { n = 14, seed = 4, color = WHITE, color2 = PALE, speed = 7, spread = 1, gravity = 9, size = 0.1, long = 3, life = 0.9 })
				d:emit("burst", at, 0.3, 0.32, 1 - Ease.at(h, 0, 0.12), VEIL)
				d:light(at, WHITE, 10, 1.6 * (1 - Ease.at(h, 0, 0.3)) * on)
			end
		end
		-- the lamp on its thread
		local lamp: CFrame = c.bone("Lamp")
		local at = CFrame.new((lamp * CFrame.new(0, -0.78, 0)).Position) * CFrame.Angles(0.6, t * 0.9, 0.6)
		Devil.wire(d, at, 0.34, 0.035, PALE, on)
		d:ball(at, 0.13, WHITE, on)
		Devil.cubes(d, CFrame.new(c.root.Position), t, { n = 7, near = 2.1, far = 3.3, low = 0.1, high = 4.2, size = 0.4, dark = BLACK, glow = PALE, seed = 12, spin = 0.2 })
		-- cold smoke runs over the edge of the glass and falls
		local flat = Vector3.new(sill.LookVector.X, 0, sill.LookVector.Z)
		for i = 1, if d.low then 3 else 7 do
			local own = t * (0.4 + 0.06 * (i % 3)) + i / 7
			local y, k = own % 1, math.floor(own)
			local turn = (Ease.rand(k * 3 + i) + i / 7) * 2 * math.pi
			local dir = Vector3.new(math.cos(turn), 0, math.sin(turn))
			local foot = sill * Vector3.new(math.clamp(dir.X * 1.5, -1, 1) * WIDE * 0.5, math.clamp(dir.Z * 1.5, -1, 1) * DEEP * 0.5, 0)
			local low = foot + dir * 0.5 - UP * (0.5 + 1.1 * y)
			d:lick(foot, foot + dir * 0.4, low + UP * 0.3, low, 0.7, 0.2, SMOKE, FADE, Ease.bump(y) * 0.8 * on, "soft")
		end
		if c.clip("walk") then
			-- stars stream out behind the board
			local back = -c.root.LookVector
			for i = -1, 1, 2 do
				local a = sill * Vector3.new(i * WIDE * 0.5, 0, 0) + back * 1.0
				local side = c.root.RightVector * math.sin(t * 6 + i) * 0.2
				d:lick(a, a + back * 1.2 + side, a + back * 2.4 - side, a + back * 3.8 + flat * 0, 0.4, 0.02, VEIL, FADE, 0.8 * on, "soft")
			end
			d:emit("sparkle", CFrame.new(sill.Position + back * 2), Vector3.new(2.4, 0.4, 2), 0.4, 2 * on, RING)
		end
		d:emit("sparkle", CFrame.new(sill.Position + UP * 0.3), Vector3.new(WIDE, 1, DEEP), 0.34, 0.9 * on, RING)
		d:light(sill.Position + UP * 0.8, Color3.fromHex("7FA0FF"), 9, (0.9 + 0.15 * math.sin(t * 2)) * on)
	end)
end
