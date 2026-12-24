--!strict
-- Naberius, the Adult: the landlord of the empty room. He is what stands outside the window at night. A black robe with thin white
-- edges, tall ringed horns, and no face: where it should be is a square window, and in it two narrow eyes among the stars.
-- Behind him hangs the window he came in by, and beside it a row of smaller ones, tilted like dominoes that do not fall.
-- The small one that follows you is another model: Looks/Kids/naberius.
-- Habit: his face turns a quarter, click, like the dial of a safe, until it is the right way up again.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Devil = require(script.Parent.Parent.Devil)
local Ease = Kit.Ease
local bar, stroke, cut, block, pane = Devil.bar, Devil.stroke, Devil.cut, Devil.block, Devil.pane

local WHITE, PALE, NIGHT = Color3.fromHex("EEF4FF"), Color3.fromHex("A9BEEA"), Color3.fromHex("0E1236")
local RING: { Color3 } = { Color3.fromHex("F2F7FF"), Color3.fromHex("8FB4FF") }
local GLOOM: { Color3 } = { Color3.fromHex("10142E"), Color3.fromHex("080A1A"), Color3.fromHex("05060E") }
local SKY: Devil.Night = { pane = NIGHT, glow = { Color3.fromHex("6E8CFF"), Color3.fromHex("5A48C8"), Color3.fromHex("23276E") }, frame = Color3.fromHex("AEC0E6"), star = WHITE, seed = 3, stars = 10, deep = 2.4, bare = true }
local FLOOR: Devil.Night = { pane = NIGHT, glow = SKY.glow, frame = SKY.frame, star = WHITE, seed = 9, stars = 14, deep = 1.6, edge = 0.022 }
local MIDDLE = { 0, 1, 1, 0 }
local TURNED = CFrame.Angles(0, math.pi, 0)
local CUBES: Devil.Rocks = { n = 9, near = 6, far = 10.5, low = 0.8, high = 12.5, size = 1.15, dark = Color3.fromHex("0C0D14"), glow = PALE, seed = 5, spin = 0.1 }

-- the horns, { x, y, z, thickness } for the right side: out, up, and back in over the head
local HORN = { { 0.85, 2.1, 0.15, 0.86 }, { 2.0, 2.35, 0.2, 0.84 }, { 2.85, 3.5, 0.15, 0.72 }, { 2.75, 5.0, 0, 0.54 }, { 2.1, 6.1, -0.2, 0.34 }, { 1.45, 6.7, -0.3, 0.14 } }
-- the row of windows on one side: { x, y, z, size, how far it is tilted }
local ROW = { { 5.0, 4.9, 2.0, 3.1, 14 }, { 7.7, 3.7, 2.3, 2.4, 27 }, { 9.7, 1.9, 2.6, 1.75, 42 } }

return function(s: Kit.Builder, tier: number?)
	local bond = tier or 0
	s:palette({
		ink = "242734", plate = "3A3F50", cloth = "1B1D28", edge = "E4EAF4", glow = "AEC0E6", star = "F4F8FF",
		night = "121742", dark = "171923",
	})
	s:grain({ plate = "metal" })
	s.info.side = 0.71
	s.info.wild = 1.05
	s.info.floats = true
	s.info.line = "DDEBFF"
	local neon: any = { mat = "neon", shadow = false, line = false }
	local fine: any = { d = 2 }
	local flat: any = { shadow = false, line = false }
	local mark: any = { d = 2, shadow = false, line = false }

	-- ───── legs ─────
	s:bone("Hips", "Root", { 0, 5.4, 0 })
	block(s, "Hips", { 3.3, 1.1, 1.9 }, { 0, 0.3, 0 }, "ink", 0.1)
	s:mirror(function(side, L)
		local a, b = "Leg" .. L, "Leg" .. L .. "b"
		s:bone(a, "Hips", { side * 0.9, 0, 0 })
		block(s, a, { 1.64, 2.8, 1.8 }, { 0, -1.25, 0 }, "ink", 0.1)
		s:bone(b, a, { 0, -2.6, 0 })
		block(s, b, { 1.76, 2.8, 1.95 }, { 0, -1.38, 0 }, "ink", 0.1)
		bar(s, b, { side * -0.62, -0.35, -1.0 }, { side * -0.62, -2.55, -1.0 }, 0.13, 0.12, "edge", flat)
		-- the robe: long panels that end in points, white along one side
		s:tri("Hips", { side * 0.72, 0.75, -1.1 }, { side * 2.0, 0.75, -0.95 }, { side * 2.2, -5.0, -1.5 }, 0.16, "cloth")
		bar(s, "Hips", { side * 0.74, 0.7, -1.2 }, { side * 2.18, -4.9, -1.6 }, 0.17, 0.08, "edge", flat)
		s:tri("Hips", { side * 1.75, 0.75, -0.9 }, { side * 1.75, 0.75, 1.0 }, { side * 3.0, -4.6, 0.5 }, 0.16, "plate")
		bar(s, "Hips", { side * 1.86, 0.72, -0.9 }, { side * 3.1, -4.55, 0.48 }, 0.14, 0.12, "edge", mark, { side, 0, 0 })
	end)
	s:box("Hips", { 3.5, 0.4, 2.05 }, { 0, 0.8, 0 }, "plate")
	s:box("Hips", { 3.54, 0.1, 2.09 }, { 0, 0.62, 0 }, "edge", mark)
	-- the veil in front, with a white line that runs down it in waves
	s:bone("Veil1", "Hips", { 0, 0.55, -1.2 })
	s:bone("Veil2", "Veil1", { 0, -1.7, 0 })
	s:bone("Veil3", "Veil2", { 0, -1.7, 0 })
	for i, name in { "Veil1", "Veil2", "Veil3" } do
		local w = 1.36 - 0.12 * i
		s:box(name, { w, 1.78, 0.12 }, { 0, -0.85, 0 }, "cloth")
		s:mirror(function(side)
			s:box(name, { 0.09, 1.76, 0.16 }, { side * w / 2, -0.85, 0 }, "edge", if i == 2 then mark else flat)
		end)
		bar(s, name, { -0.2, -0.02, -0.1 }, { 0.2, -0.9, -0.1 }, 0.13, 0.08, "edge", flat)
		bar(s, name, { 0.2, -0.85, -0.1 }, { -0.2, -1.74, -0.1 }, 0.13, 0.08, "edge", flat)
	end
	s:tri("Veil3", { -0.5, -1.7, 0 }, { 0.5, -1.7, 0 }, { 0, -2.6, 0 }, 0.12, "cloth")
	s:sway({ "Veil1", "Veil2", "Veil3" }, { stiff = 30, damp = 6, wind = 5, lift = 6 })
	-- two tails behind
	s:mirror(function(side, L)
		local names = { "Tail" .. L .. "1", "Tail" .. L .. "2", "Tail" .. L .. "3" }
		s:bone(names[1], "Hips", { side * 0.85, 0.6, 1.0 }, { 8, 0, side * 4 })
		s:bone(names[2], names[1], { 0, -2.1, 0 })
		s:bone(names[3], names[2], { 0, -2.0, 0 })
		s:box(names[1], { 1.6, 2.2, 0.14 }, { 0, -1.05, 0 }, "cloth")
		s:box(names[2], { 1.4, 2.1, 0.14 }, { 0, -1.0, 0 }, "cloth")
		cut(s, names[3], { side * 0.62, 0.05, 0 }, { side * -0.62, 0.05, 0 }, { side * 0.75, -3.2, 0 }, 0.14, "cloth")
		s:box(names[1], { 0.13, 2.2, 0.2 }, { side * 0.8, -1.05, 0 }, "edge", mark)
		s:box(names[2], { 0.13, 2.1, 0.2 }, { side * 0.7, -1.0, 0 }, "edge", mark)
		s:sway(names, { stiff = 24, damp = 5, wind = 6, lift = 8 })
	end)

	-- ───── the body ─────
	s:bone("Waist", "Hips", { 0, 0.8, 0 })
	s:bone("Chest", "Waist", { 0, 1.3, 0 })
	block(s, "Waist", { 2.9, 1.7, 1.7 }, { 0, 0.62, 0 }, "ink", 0.1)
	s:soft("Chest", { 4.3, 2.7, 2.2 }, { 0, 1.3, 0 }, "ink", 0.14)
	local f = -1.14
	s:mirror(function(side)
		-- one long line from the shoulder down to the belt, and curved stripes that follow the ribs
		stroke(s, "Chest", { side * 1.95, 2.75, f }, { side * 1.02, 0.35, f }, 0.3, "edge", flat)
		stroke(s, "Waist", { side * 0.95, 1.55, -0.9 }, { side * 0.12, -0.1, -0.9 }, 0.24, "edge", flat)
		stroke(s, "Chest", { side * 1.35, 0.4, f }, { side * 2.16, 1.0, f }, 0.2, "edge", mark)
	end)
	-- the mark: six sides, and the three lines that make a room of it
	local mid = { 0, 1.42, f - 0.06 }
	local corner = {}
	for i = 1, 6 do
		local a = math.rad(i * 60 + 30)
		corner[i] = { math.cos(a) * 0.86, mid[2] + math.sin(a) * 0.86, mid[3] }
	end
	for i = 1, 6 do
		bar(s, "Chest", corner[i], corner[i % 6 + 1], 0.14, 0.12, "glow", neon)
		if i % 2 == 0 then
			bar(s, "Chest", { mid[1], mid[2], mid[3] }, corner[i], 0.1, 0.1, "glow", neon)
		end
	end
	s:box("Chest", { 1.3, 1.3, 0.1 }, { 0, mid[2], f + 0.02 }, "night", { mat = "neon", shadow = false, line = false })
	s:box("Waist", { 0.62, 0.62, 0.2 }, { 0, -0.12, -0.98 }, "edge", { rot = { 0, 0, 45 }, shadow = false, line = false })
	s:box("Waist", { 0.34, 0.34, 0.24 }, { 0, -0.12, -0.99 }, "night", { rot = { 0, 0, 45 }, mat = "neon", shadow = false, line = false })

	-- ───── arms ─────
	s:mirror(function(side, L)
		local pad = "Pad" .. L
		s:bone(pad, "Chest", { side * 2.15, 2.45, 0 })
		-- four blades over each shoulder, one under the other
		for i, q in { { 0.62, 1.7, 3.6, 0.5 }, { 0.42, 3.3, 2.0, 0.3 }, { 0.12, 3.7, 0.55, 0.1 }, { -0.25, 3.0, -0.75, 0 } } do
			local tip = { side * q[2], q[3], q[4] }
			local a, b = { side * -0.7, q[1], -1.25 }, { side * -0.6, q[1] + 0.1, 1.25 }
			s:tri(pad, a, b, tip, 0.26, if i % 2 == 1 then "plate" else "cloth", if i == 4 then fine else nil)
			cut(s, pad, { a[1], a[2] + 0.12, a[3] - 0.05 }, { a[1], a[2] - 0.06, a[3] - 0.05 }, { tip[1], tip[2] + 0.1, tip[3] - 0.03 }, 0.12, "edge", if i == 4 then mark else flat)
		end
		-- a diamond on a short chain
		s:bone("Gem" .. L, pad, { side * 0.5, 0.1, -1.4 })
		for i = 0, 2 do
			s:box("Gem" .. L, { if i % 2 == 0 then 0.24 else 0.1, 0.3, if i % 2 == 0 then 0.1 else 0.24 }, { 0, -0.16 - i * 0.27, 0 }, "edge", mark)
		end
		s:box("Gem" .. L, { 0.66, 0.66, 0.16 }, { 0, -1.3, 0 }, "edge", { rot = { 0, 0, 45 } })
		s:box("Gem" .. L, { 0.4, 0.4, 0.22 }, { 0, -1.3, 0 }, "night", { rot = { 0, 0, 45 }, mat = "neon", shadow = false, line = false })
		s:sway({ "Gem" .. L }, { stiff = 20, damp = 3, wind = 4 })

		local a, b, h = "Arm" .. L, "Arm" .. L .. "b", "Hand" .. L
		s:bone(a, "Chest", { side * 2.25, 2.05, 0 })
		block(s, a, { 1.5, 2.7, 1.65 }, { side * 0.8, -0.95, 0 }, "ink", 0.1)
		s:bone(b, a, { side * 0.8, -2.2, 0 })
		block(s, b, { 1.6, 2.4, 1.75 }, { 0, -1.05, 0 }, "ink", 0.1)
		s:box(b, { 1.86, 0.5, 2.0 }, { 0, -1.85, 0 }, "edge")
		s:box(b, { 1.92, 0.12, 2.06 }, { 0, -1.85, 0 }, "dark", mark)
		stroke(s, b, { side * 0.3, -1.5, -0.93 }, { side * -0.4, -0.1, -0.93 }, 0.3, "edge", mark)
		-- the sleeve hangs open
		s:tri(b, { side * 0.7, -0.1, 0.85 }, { side * 0.7, -1.6, 0.85 }, { side * 0.95, -2.9, 2.6 }, 0.14, "cloth")
		-- square hands: a palm, four fingers on one joint, a thumb
		s:bone(h, b, { 0, -2.3, 0 })
		block(s, h, { 1.3, 0.85, 1.5 }, { 0, -0.38, 0 }, "ink", 0.08)
		local g = "Grip" .. L
		s:bone(g, h, { 0, -0.78, 0 })
		for i = -1, 1 do
			s:box(g, { 1.05, 1.2 - math.abs(i) * 0.16, 0.42 }, { 0, -0.52 + math.abs(i) * 0.06, i * 0.5 }, "ink", if i == 0 then nil else fine)
		end
		s:box(h, { 0.42, 0.95, 0.42 }, { side * -0.5, -0.75, -0.75 }, "ink", { rot = { 18, 0, side * -14 }, d = 2 })
		s:socket("Hand" .. L, h, { 0, -1.2, -0.3 })
	end)

	-- ───── the head: a hood, and a window where the face should be ─────
	s:bone("Neck", "Chest", { 0, 2.6, -0.1 })
	s:bone("Head", "Neck", { 0, 0.15, 0 })
	s:box("Neck", { 1.4, 0.5, 1.3 }, { 0, 0.05, 0.05 }, "ink")
	s:mirror(function(side)
		-- the high collar stands up behind the jaw
		s:tri("Chest", { side * 0.55, 2.5, -1.15 }, { side * 1.75, 2.6, 0.9 }, { side * 2.45, 5.0, 0.4 }, 0.2, "cloth")
		cut(s, "Chest", { side * 0.5, 2.5, -1.22 }, { side * 0.75, 2.45, -1.2 }, { side * 2.45, 5.05, 0.34 }, 0.16, "edge", flat)
	end)
	s:box("Head", { 2.3, 2.2, 1.7 }, { 0, 1.15, 0.2 }, "ink")
	s:box("Head", { 2.62, 0.5, 2.2 }, { 0, 2.35, 0.1 }, "cloth")
	s:box("Head", { 2.6, 2.2, 0.4 }, { 0, 1.2, 1.1 }, "cloth")
	s:mirror(function(side)
		s:box("Head", { 0.3, 2.35, 2.05 }, { side * 1.24, 1.2, 0.05 }, "cloth")
		cut(s, "Head", { side * 1.38, 2.6, -1.05 }, { side * 0.0, 2.6, -1.05 }, { side * 0.05, 3.15, -1.5 }, 0.3, "cloth")
		bar(s, "Head", { side * 1.26, 0.05, -1.0 }, { side * 1.3, 2.62, -1.05 }, 0.12, 0.12, "edge", mark)
		cut(s, "Head", { side * 1.36, 0.2, -0.9 }, { side * 1.36, 0.2, 0.6 }, { side * 1.26, -0.5, -0.6 }, 0.2, "cloth", fine)
	end)
	s:tri("Head", { -1.1, 2.6, 0.2 }, { 1.1, 2.6, 0.2 }, { 0, 2.9, 2.9 }, 0.4, "cloth")
	s:bone("Face", "Head", { 0, 1.18, -0.78 })
	pane(s, "Face", { 0, 0, 0 }, 1.8, 1.8, 0.11, "night", "glow", "star", 5, { seed = 4, thick = 0.12 })
	s:mirror(function(side)
		local function eye(a: { number }, b: { number }, wide: number, face: string)
			bar(s, "Face", a, b, wide, 0.1, "star", { mat = "neon", face = face, shadow = false, line = false })
		end
		eye({ side * 0.13, -0.02, -0.14 }, { side * 0.78, 0.24, -0.14 }, 0.22, "open")
		cut(s, "Face", { side * 0.12, -0.12, -0.13 }, { side * 0.18, 0.2, -0.13 }, { side * 0.82, 0.38, -0.13 }, 0.1, "star", { mat = "neon", face = "angry", shadow = false, line = false })
		cut(s, "Face", { side * 0.12, -0.12, -0.13 }, { side * 0.3, -0.24, -0.13 }, { side * 0.82, 0.38, -0.13 }, 0.1, "star", { mat = "neon", face = "angry", shadow = false, line = false })
		eye({ side * 0.18, 0.06, -0.13 }, { side * 0.7, 0.06, -0.13 }, 0.05, "blink")
		eye({ side * 0.18, 0.14, -0.13 }, { side * 0.66, -0.02, -0.13 }, 0.1, "happy|hurt")
	end)
	-- the glass can crack
	Devil.line(s, "Face", { { -0.8, 0.5, -0.12 }, { -0.2, 0.28, -0.12 }, { 0.12, 0.44, -0.12 }, { 0.8, 0.1, -0.12 } }, 0.05, 0.04, 0.06, "star", { mat = "neon", face = "hurt", shadow = false, line = false })
	Devil.line(s, "Face", { { -0.2, 0.28, -0.12 }, { -0.36, -0.2, -0.12 }, { -0.1, -0.8, -0.12 } }, 0.05, 0.04, 0.06, "star", { mat = "neon", face = "hurt", shadow = false, line = false })

	-- horns: black, and a white ring between every two segments
	s:mirror(function(side)
		local points = {}
		for i, p in HORN do
			points[i] = { side * p[1], p[2], p[3], p[4] }
		end
		local spots, gap = Devil.spline(points, 7)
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
				s:box("Head", { p.d * 1.12, 0.1, p.d * 1.12 }, on(gap * 0.5), "edge", { rot = rot, shadow = false, line = false, d = if i % 2 == 0 then 2 else 1 })
			end
		end
	end)

	-- ───── the window he came in by, and the row beside it ─────
	s:bone("Gate", "Chest", { 0, 3.7, 2.1 }, { -6, 0, 13 })
	pane(s, "Gate", { 0, 0, 0 }, 7.2, 7.2, 0.2, "night", "glow", "star", 4, { seed = 7, thick = 0.12 })
	s:mirror(function(side, L)
		for i, q in ROW do
			local name = "Win" .. L .. i
			s:bone(name, "Chest", { side * q[1], q[2], q[3] }, { 0, side * -10, side * -q[5] })
			pane(s, name, { 0, 0, 0 }, q[4], q[4], 0.12, "night", "glow", "star", 4 - i, { seed = 11 + i * 3 + side, thick = 0.1, d = if i == 3 then 2 else 1 })
		end
	end)
	s:socket("Mouth", "Face", { 0, 0, -0.4 })
	s:socket("Heart", "Chest", { 0, 1.4, -1.6 })
	s:socket("Gate", "Gate", { 0, 0, -0.3 })

	-- ───── animation ─────
	-- keys for the row on both sides: { time, open 0 (one behind the other at his back) to 1 (more is thrown out), turn, tip like a domino, e = }
	local function panes(keys: { [string]: any }, rows: { { [any]: any } }): { [string]: any }
		for _, side in { -1, 1 } do
			local L = if side < 0 then "L" else "R"
			for i, q in ROW do
				local out = {}
				for k, r in rows do
					local x: number, turn: number, tip: number = r[2] or 1, r[3] or 0, r[4] or 0
					local shut = 1 - math.min(x, 1)
					local more = math.max(x - 1, 0)
					out[k] = {
						r[1] + (if k > 1 and k < #rows then i * 0.035 else 0), tip, 0, side * (q[5] * shut + turn),
						x = side * ((0.5 * i - q[1]) * shut + q[1] * 0.55 * more), y = (3.7 - q[2]) * shut + (2.6 - i * 0.3) * more, z = 0.12 * i * shut, e = r.e,
					}
				end
				keys["Win" .. L .. i] = out
			end
		end
		return keys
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
	local REST = 0.62 -- how far the row stands out while he waits
	-- upright, a cube over the right palm, the left hand open
	local function stand(keys: { [string]: any }, open: number?): { [string]: any }
		local usual: { [string]: { number } } = {
			ArmL = { -8, 0, -15 }, ArmLb = { 20, 0, 5 }, HandL = { 6, 0, 0 }, GripL = { 10, 0, 0 },
			ArmR = { 10, 0, 15 }, ArmRb = { 24, 0, -5 }, HandR = { 6, 0, 0 }, GripR = { 10, 0, 0 },
			LegL = { 4, 0, -3 }, LegLb = { -10, 0, 0 }, LegR = { 12, 0, 3 }, LegRb = { -26, 0, 0 },
		}
		for name, r in usual do
			keys[name] = keys[name] or { { 0, r[1], r[2], r[3] } }
		end
		if not keys.WinL1 then
			panes(keys, { { 0, open or REST } })
		end
		return keys
	end
	-- he floats, and a wave runs through the windows
	local function hang(period: number, amp: number?): { any }
		local far = amp or 1
		local waves: { any } = {
			{ "Hips", "y", 0.26, period }, { "Chest", "rx", 1.4, period, 0.1 }, { "Neck", "rx", -1.2, period, 0.2 }, { "PadL", "rz", 2, period, 0.2 }, { "PadR", "rz", -2, period, 0.2 },
			{ "ArmL", "rz", -2, period, 0.3 }, { "ArmR", "rz", 2, period, 0.3 }, { "LegL", "rx", 3, period, 0.55 }, { "LegR", "rx", 3, period, 0.65 }, { "Gate", "rz", 3, period * 2, 0 }, { "Gate", "y", 0.14, period, 0.3 },
		}
		for _, side in { -1, 1 } do
			local L = if side < 0 then "L" else "R"
			for i = 1, 3 do
				table.insert(waves, { "Win" .. L .. i, "ry", 11 * far, period, -0.13 * i })
				table.insert(waves, { "Win" .. L .. i, "rx", 7 * far, period, -0.13 * i + 0.25 })
				table.insert(waves, { "Win" .. L .. i, "y", 0.22 * far, period, -0.13 * i })
			end
		end
		return waves
	end
	s:clip("idle", {
		length = 9.6, loop = true, waves = hang(3.2),
		keys = stand({
			Hips = { { 0, 2, 0, 0, y = 1.1 } },
			Chest = { { 0, 3, 0, 0 }, { 5.4, 3, 0, 0 }, { 6.2, -5, 0, 0 }, { 8.4, -5, 0, 0 }, { 9.6, 3, 0, 0 } },
			Neck = { { 0, -4, 0, 0 }, { 1.6, -4, 22, 0, e = "smooth" }, { 3.4, -4, 22, 0 }, { 3.9, -4, 0, 0 }, { 5.4, -4, 0, 0 }, { 6.2, -14, -10, 0, e = "smooth" }, { 8.4, -14, -10, 0 }, { 9.6, -4, 0, 0 } },
			-- the dial: four clicks and it is the right way up again
			Face = { { 0, 0, 0, 0 }, { 6.6, 0, 0, 0 }, { 6.72, 0, 0, 90, e = "back" }, { 7.05, 0, 0, 90 }, { 7.17, 0, 0, 180, e = "back" }, { 7.5, 0, 0, 180 }, { 7.62, 0, 0, 270, e = "back" }, { 8.1, 0, 0, 270 }, { 8.22, 0, 0, 360, e = "back" }, { 9.6, 0, 0, 360 } },
			ArmR = { { 0, 52, 0, 12 }, { 5.4, 52, 0, 12 }, { 6.2, 74, 0, 4, e = "smooth" }, { 8.4, 74, 0, 4 }, { 9.6, 52, 0, 12 } },
			ArmRb = { { 0, 52, 0, 0 }, { 5.4, 52, 0, 0 }, { 6.2, 40, 0, 0 }, { 8.4, 40, 0, 0 }, { 9.6, 52, 0, 0 } },
			HandR = { { 0, 70, 0, 0 } }, GripR = { { 0, 16, 0, 0 } },
			ArmL = { { 0, -22, 0, -10 } }, ArmLb = { { 0, 34, 30, 14 } },
		}),
		faces = { { 0, "open" }, { 2.6, "blink" }, { 2.75, "open" }, { 6.6, "angry" }, { 8.3, "open" } },
		cues = { { 6.66, "click" }, { 7.11, "click" }, { 7.56, "click" }, { 8.16, "click" } },
	})

	-- he steps in: bent under the frame, both hands on it, one leg over the sill; then he stands up and the row unfolds, click by click
	local rise: { [string]: any } = {
		Hips = { { 0, -46, 0, 0, y = -1.6, z = 2.4 }, { 0.36, -40, 0, 0, y = -1.0, z = 1.0, e = "out" }, { 0.78, 10, 0, 0, y = 1.9, z = 0, e = "back" }, { 1.4, 2, 0, 0, y = 1.1 } },
		Chest = { { 0, -34, 0, 0 }, { 0.36, -28, 0, 0 }, { 0.78, 16, 0, 0, e = "back" }, { 1.4, 3, 0, 0 } },
		Neck = { { 0, 52, 0, 0 }, { 0.36, 48, 0, 0 }, { 0.62, -30, 0, 0, e = "out" }, { 0.9, 8, 0, 0, e = "back" }, { 1.4, -4, 0, 0 } },
		Face = { { 0, 0, 0, -180 }, { 0.7, 0, 0, -180 }, { 0.8, 0, 0, -90, e = "back" }, { 0.95, 0, 0, -90 }, { 1.05, 0, 0, 0, e = "back" }, { 1.4, 0, 0, 0 } },
		LegL = { { 0, 12, 0, -4 }, { 0.78, -6, 0, -8 }, { 1.4, 4, 0, -3 } }, LegLb = { { 0, -70, 0, 0 }, { 0.78, -8, 0, 0 }, { 1.4, -10, 0, 0 } },
		LegR = { { 0, 96, 0, 4 }, { 0.36, 74, 0, 4 }, { 0.78, 8, 0, 8, e = "back" }, { 1.4, 12, 0, 3 } }, LegRb = { { 0, -96, 0, 0 }, { 0.36, -40, 0, 0 }, { 0.78, -14, 0, 0 }, { 1.4, -26, 0, 0 } },
		Gate = { { 0, 0, 0, -13, y = -2.2 }, { 0.5, 0, 0, -13, y = -2.0 }, { 0.9, 0, 0, 8, y = 0.4, e = "back" }, { 1.4, 0, 0, 0 } },
	}
	both(rise, "Arm", "", { { 0, 96, 0, 62 }, { 0.36, 88, 0, 66 }, { 0.62, 60, 0, 90, e = "out" }, { 0.9, -14, 0, 44, e = "back" }, { 1.4, 0, 0, 15 } })
	both(rise, "Arm", "b", { { 0, 38, 0, 0 }, { 0.36, 30, 0, 0 }, { 0.62, 8, 0, 0 }, { 1.4, 22, 0, -5 } })
	both(rise, "Hand", "", { { 0, -30, 0, 0 }, { 0.5, -30, 0, 0 }, { 0.8, 20, 0, 0 }, { 1.4, 6, 0, 0 } })
	both(rise, "Grip", "", { { 0, 70, 0, 0 }, { 0.44, 70, 0, 0 }, { 0.62, -14, 0, 0, e = "out" }, { 1.4, 10, 0, 0 } })
	panes(rise, { { 0, 0 }, { 0.56, 0 }, { 0.86, 1.25, 0, 0, e = "back" }, { 1.4, REST } })
	s:clip("rise", { length = 1.4, keys = rise, faces = { { 0, "blink" }, { 0.66, "angry" }, { 1.3, "open" } }, cues = { { 0.62, "roar" } } })
	s:clip("appear", { length = 1.4, keys = rise, faces = { { 0, "blink" }, { 0.66, "angry" }, { 1.3, "open" } }, cues = { { 0.62, "roar" } } })

	-- the row closes behind him, he bows, and goes backward through the last one
	local fold: { [string]: any } = {
		Hips = { { 0, 2, 0, 0, y = 1.1 }, { 0.26, -10, 0, 0, y = 1.2, e = "out" }, { 0.7, -40, 0, 0, y = -1.4, z = 3.4, e = "in" } },
		Chest = { { 0, 3, 0, 0 }, { 0.26, -30, 0, 0, e = "out" }, { 0.7, -44, 0, 0, e = "in" } },
		Neck = { { 0, -4, 0, 0 }, { 0.26, -16, 0, 0 }, { 0.7, -40, 0, 0, e = "in" } },
		Gate = { { 0, 0, 0, 0 }, { 0.7, 0, 0, -13, y = -2.6, e = "in" } },
	}
	both(fold, "Leg", "", { { 0, 8, 0, 3 }, { 0.7, 86, 0, 4, e = "in" } })
	both(fold, "Leg", "b", { { 0, -18, 0, 0 }, { 0.7, -112, 0, 0, e = "in" } })
	both(fold, "Arm", "", { { 0, 4, 0, 15 }, { 0.26, 20, 0, 34, e = "out" }, { 0.7, 74, 30, -16, e = "in" } })
	both(fold, "Arm", "b", { { 0, 22, 0, 0 }, { 0.7, 100, 0, 0, e = "in" } })
	panes(fold, { { 0, REST }, { 0.2, 1 }, { 0.7, 0, 0, 0, e = "in" } })
	s:clip("fold", { length = 0.7, hold = true, keys = fold, faces = { { 0, "open" }, { 0.3, "blink" } } })

	-- ───── how he moves and fights ─────
	-- he does not walk: the room moves and he stays upright in it. Hands on his back, the windows tilt behind him like a train
	local glide = stand({
		Hips = { { 0, -11, 0, 0, y = 1.5 } }, Chest = { { 0, -4, 0, 0 } }, Neck = { { 0, 12, 0, 0 } },
		LegL = { { 0, -10, 0, -3 } }, LegLb = { { 0, -14, 0, 0 } }, LegR = { { 0, -4, 0, 3 } }, LegRb = { { 0, -30, 0, 0 } },
		ArmL = { { 0, -34, 0, -12 } }, ArmLb = { { 0, 44, 40, 20 } }, ArmR = { { 0, -34, 0, 12 } }, ArmRb = { { 0, 44, -40, -20 } },
	}, 0.8)
	s:clip("walk", { length = 3.2, loop = true, waves = hang(1.6, 1.6), keys = glide, faces = { { 0, "open" } } })

	-- Long Reach: he punches a hole in the air, and the fist comes out somewhere else
	local reach: { [string]: any } = {
		Hips = { { 0, 0, 0, 0, y = 1.1 }, { 0.32, 6, -16, 0, y = 1.3, e = "out" }, { 0.5, -14, 14, 0, y = 0.7, z = -0.8, e = "in" }, { 0.84, -12, 12, 0, y = 0.8, z = -0.6 }, { 1.2, 0, 0, 0, y = 1.1 } },
		Chest = { { 0, 0, 0, 0 }, { 0.32, 8, -30, 0, e = "out" }, { 0.5, -10, 30, 0, e = "in" }, { 0.84, -8, 26, 0 }, { 1.2, 0, 0, 0 } },
		Neck = { { 0, 0, 0, 0 }, { 0.32, -6, 36, 0 }, { 0.5, 14, -34, 0, e = "in" }, { 0.84, 12, -30, 0 }, { 1.2, 0, 0, 0 } },
		Face = { { 0, 0, 0, 0 }, { 0.18, 0, 0, 0 }, { 0.3, 0, 0, 90, e = "back" }, { 0.86, 0, 0, 90 }, { 1.0, 0, 0, 180, e = "back" }, { 1.2, 0, 0, 180 } },
		ArmR = { { 0, 10, 0, 15 }, { 0.32, -44, 0, 34, e = "back" }, { 0.5, 92, 0, 4, e = "in" }, { 0.84, 90, 0, 5 }, { 1.2, 10, 0, 15 } },
		ArmRb = { { 0, 24, 0, -5 }, { 0.32, 112, 0, 0, e = "out" }, { 0.5, 2, 0, 0, e = "in" }, { 0.84, 4, 0, 0 }, { 1.2, 24, 0, -5 } },
		GripR = { { 0, 10, 0, 0 }, { 0.32, 86, 0, 0 }, { 0.5, 92, 0, 0 }, { 0.84, 92, 0, 0 }, { 1.2, 10, 0, 0 } },
		ArmL = { { 0, -8, 0, -15 }, { 0.32, 64, 0, -8, e = "out" }, { 0.5, -30, 0, -30, e = "in" }, { 0.84, -26, 0, -28 }, { 1.2, -8, 0, -15 } },
	}
	stand(reach)
	panes(reach, { { 0, REST }, { 0.32, 0.5, 0, -18 }, { 0.5, 1.12, 0, 30, e = "in" }, { 0.84, 1, 0, 14 }, { 1.2, REST } })
	s:clip("attack", { length = 1.2, hit = 0.5, keys = reach, faces = { { 0, "open" }, { 0.14, "angry" }, { 1.0, "open" } } })

	-- Dominoes: he sets the first one up and tips it with the back of his hand
	local tipping: { [string]: any } = {
		Hips = { { 0, 0, 0, 0, y = 1.1 }, { 0.34, 4, 18, 0, y = 1.4, e = "out" }, { 0.66, -8, -20, 0, y = 0.9, e = "in" }, { 1.2, -6, -16, 0, y = 1.0 }, { 1.7, 0, 0, 0, y = 1.1 } },
		Chest = { { 0, 0, 0, 0 }, { 0.34, 6, 26, 0, e = "out" }, { 0.66, -6, -30, 0, e = "in" }, { 1.2, -4, -24, 0 }, { 1.7, 0, 0, 0 } },
		Neck = { { 0, 0, 0, 0 }, { 0.34, -4, -30, 0 }, { 0.66, 6, 34, 0 }, { 1.2, -8, 28, 6 }, { 1.7, 0, 0, 0 } },
		ArmR = { { 0, 10, 0, 15 }, { 0.34, 84, 30, -46, e = "back" }, { 0.5, 88, 30, -46 }, { 0.68, 82, -20, 58, e = "in" }, { 1.2, 78, -20, 64 }, { 1.7, 10, 0, 15 } },
		ArmRb = { { 0, 24, 0, -5 }, { 0.34, 84, 0, 0, e = "out" }, { 0.5, 88, 0, 0 }, { 0.68, 6, 0, 0, e = "in" }, { 1.2, 10, 0, 0 }, { 1.7, 24, 0, -5 } },
		HandR = { { 0, 6, 0, 0 }, { 0.5, 30, 0, 0 }, { 0.68, -34, 0, 0, e = "in" }, { 1.7, 6, 0, 0 } },
		ArmL = { { 0, -8, 0, -15 }, { 0.34, -30, 0, -20 }, { 1.2, -30, 0, -20 }, { 1.7, -8, 0, -15 } }, ArmLb = { { 0, 20, 0, 5 }, { 0.34, 44, 40, 20 }, { 1.2, 44, 40, 20 }, { 1.7, 20, 0, 5 } },
	}
	stand(tipping)
	panes(tipping, { { 0, REST }, { 0.34, 1 }, { 0.62, 1.1, 0, -12 }, { 0.86, 1.1, 0, 78, e = "in" }, { 1.2, 1, 0, 70 }, { 1.7, REST } })
	s:clip("dominoes", { length = 1.7, hit = 0.66, keys = tipping, faces = { { 0, "open" }, { 0.3, "angry" }, { 1.4, "open" } } })

	-- One Step: arms up, straight down through a hole in the floor; and out of the sky with both feet
	local step: { [string]: any } = {
		Hips = { { 0, 0, 0, 0, y = 1.1 }, { 0.22, -8, 0, 0, y = 2.2, e = "out" }, { 0.4, 0, 0, 0, y = 0.4, e = "in" }, { 0.9, 0, 0, 0, y = 0 }, { 0.98, -16, 0, 0, y = -1.9, e = "out" }, { 1.35, -12, 0, 0, y = -1.6 }, { 1.9, 0, 0, 0, y = 1.1, e = "smooth" } },
		Chest = { { 0, 0, 0, 0 }, { 0.22, -12, 0, 0, e = "out" }, { 0.4, 6, 0, 0 }, { 0.9, 8, 0, 0 }, { 0.98, -26, 0, 0, e = "out" }, { 1.35, -20, 0, 0 }, { 1.9, 0, 0, 0 } },
		Neck = { { 0, 0, 0, 0 }, { 0.22, -26, 0, 0 }, { 0.4, 0, 0, 0 }, { 0.9, -20, 0, 0 }, { 0.98, 24, 0, 0 }, { 1.35, 30, 0, 0 }, { 1.9, 0, 0, 0 } },
		Face = { { 0, 0, 0, 0 }, { 1.05, 0, 0, 0 }, { 1.15, 0, 0, 90, e = "back" }, { 1.3, 0, 0, 90 }, { 1.4, 0, 0, 180, e = "back" }, { 1.9, 0, 0, 180 } },
	}
	both(step, "Arm", "", { { 0, 2, 0, 15 }, { 0.22, 30, 0, 60, e = "out" }, { 0.4, 172, 0, 10, e = "in" }, { 0.9, 168, 0, 12 }, { 0.98, 30, 0, 84, e = "out" }, { 1.35, 20, 0, 70 }, { 1.9, 2, 0, 15 } })
	both(step, "Arm", "b", { { 0, 22, 0, 0 }, { 0.4, 6, 0, 0 }, { 0.9, 6, 0, 0 }, { 0.98, 30, 0, 0 }, { 1.9, 22, 0, 0 } })
	both(step, "Leg", "", { { 0, 8, 0, 3 }, { 0.22, 30, 0, 6 }, { 0.4, 0, 0, 2 }, { 0.9, 0, 0, 3 }, { 0.98, 74, 0, 16, e = "out" }, { 1.35, 66, 0, 16 }, { 1.9, 8, 0, 3 } })
	both(step, "Leg", "b", { { 0, -18, 0, 0 }, { 0.22, -50, 0, 0 }, { 0.4, 0, 0, 0 }, { 0.9, 0, 0, 0 }, { 0.98, -96, 0, 0, e = "out" }, { 1.35, -88, 0, 0 }, { 1.9, -18, 0, 0 } })
	stand(step)
	panes(step, { { 0, REST }, { 0.22, 0.9 }, { 0.4, 0, 0, 0, e = "in" }, { 0.9, 0 }, { 1.06, 1.3, 0, 0, e = "back" }, { 1.35, 1.1 }, { 1.9, REST } })
	s:clip("step", { length = 1.9, hit = 0.9, keys = step, faces = { { 0, "open" }, { 0.2, "blink" }, { 0.86, "angry" }, { 1.7, "open" } } })

	-- Night Rain: one hand takes hold of the sky and pulls it down
	local pull: { [string]: any } = {
		Hips = { { 0, 0, 0, 0, y = 1.1 }, { 0.5, 8, 0, 0, y = 1.8, e = "smooth" }, { 0.76, 10, 0, 0, y = 1.9 }, { 0.9, -14, 0, 0, y = 0.5, e = "in" }, { 1.4, -12, 0, 0, y = 0.6 }, { 1.8, 0, 0, 0, y = 1.1 } },
		Chest = { { 0, 0, 0, 0 }, { 0.5, 14, 10, 0 }, { 0.76, 16, 12, 0 }, { 0.9, -22, -10, 0, e = "in" }, { 1.4, -18, -8, 0 }, { 1.8, 0, 0, 0 } },
		Neck = { { 0, 0, 0, 0 }, { 0.5, 22, -8, 0 }, { 0.76, 24, -8, 0 }, { 0.9, 14, 8, 0, e = "in" }, { 1.8, 0, 0, 0 } },
		ArmR = { { 0, 10, 0, 15 }, { 0.5, 176, 0, 12, e = "smooth" }, { 0.76, 182, 0, 12 }, { 0.9, 34, 0, 10, e = "in" }, { 1.4, 30, 0, 14 }, { 1.8, 10, 0, 15 } },
		ArmRb = { { 0, 24, 0, -5 }, { 0.5, 8, 0, 0 }, { 0.76, 4, 0, 0 }, { 0.9, 66, 0, 0, e = "in" }, { 1.4, 58, 0, 0 }, { 1.8, 24, 0, -5 } },
		GripR = { { 0, 10, 0, 0 }, { 0.5, -16, 0, 0 }, { 0.68, 88, 0, 0, e = "out" }, { 1.4, 88, 0, 0 }, { 1.8, 10, 0, 0 } },
		ArmL = { { 0, -8, 0, -15 }, { 0.5, 34, 0, -46 }, { 0.9, -28, 0, -40, e = "in" }, { 1.8, -8, 0, -15 } },
	}
	stand(pull)
	panes(pull, { { 0, REST }, { 0.5, 1.3, 0, -20, e = "smooth" }, { 0.76, 1.4, 0, -26 }, { 0.92, 0.9, 0, 40, e = "in" }, { 1.4, 1, 0, 20 }, { 1.8, REST } })
	s:clip("rain", { length = 1.8, hit = 0.86, keys = pull, faces = { { 0, "open" }, { 0.4, "angry" }, { 1.5, "open" } } })

	-- Shut the Box: both hands take the room by its sides and press; then they fly apart
	local press: { [string]: any } = {
		Hips = { { 0, 0, 0, 0, y = 1.1 }, { 0.4, 8, 0, 0, y = 1.7, e = "out" }, { 0.62, -10, 0, 0, y = 0.9, e = "in" }, { 1.3, -16, 0, 0, y = 0.6 }, { 1.44, -20, 0, 0, y = 0.4, e = "in" }, { 1.66, 6, 0, 0, y = 1.5, e = "out" }, { 2.3, 0, 0, 0, y = 1.1 } },
		Chest = { { 0, 0, 0, 0 }, { 0.4, 14, 0, 0, e = "out" }, { 0.62, -12, 0, 0, e = "in" }, { 1.3, -18, 0, 0 }, { 1.44, -26, 0, 0, e = "in" }, { 1.66, 14, 0, 0, e = "out" }, { 2.3, 0, 0, 0 } },
		Neck = { { 0, 0, 0, 0 }, { 0.62, 10, 0, 0 }, { 1.3, 14, 0, 0 }, { 1.44, 20, 0, 0 }, { 1.66, 6, 0, 0 }, { 2.3, 0, 0, 0 } },
		Face = { { 0, 0, 0, 0 }, { 0.6, 0, 0, 0 }, { 0.7, 0, 0, 90, e = "back" }, { 0.95, 0, 0, 90 }, { 1.05, 0, 0, 180, e = "back" }, { 1.3, 0, 0, 180 }, { 1.42, 0, 0, 360, e = "in" }, { 2.3, 0, 0, 360 } },
	}
	both(press, "Arm", "", { { 0, 2, 0, 15 }, { 0.4, 72, 0, 84, e = "back" }, { 0.62, 84, 0, 6, e = "in" }, { 1.3, 84, 0, 0 }, { 1.44, 82, 0, -20, e = "in" }, { 1.66, 60, 0, 86, e = "out" }, { 1.9, 40, 0, 60 }, { 2.3, 2, 0, 15 } })
	both(press, "Arm", "b", { { 0, 22, 0, 0 }, { 0.4, 20, 0, 0 }, { 0.62, 14, 0, 0 }, { 1.3, 18, 0, 0 }, { 1.44, 26, 0, 0 }, { 1.66, 10, 0, 0 }, { 2.3, 22, 0, 0 } })
	both(press, "Hand", "", { { 0, 6, 0, 0 }, { 0.4, -20, 0, 0 }, { 0.62, -14, 0, 0 }, { 1.66, -30, 0, 0 }, { 2.3, 6, 0, 0 } })
	stand(press)
	panes(press, { { 0, REST }, { 0.4, 1.35, 0, 0, e = "back" }, { 0.62, 0.7, 0, 24, e = "in" }, { 1.3, 0.5, 0, 30 }, { 1.44, 0.3, 90, 30, e = "in" }, { 1.68, 1.5, 180, 0, e = "out" }, { 2.3, REST, 180 } })
	s:clip("special", { length = 2.3, hit = 0.62, keys = press, faces = { { 0, "open" }, { 0.2, "angry" }, { 2.0, "open" } } })

	-- The Smallest Room. 0.00 bent under the great window, both hands on its frame. 0.58 he stands, the row goes across the sky.
	-- 1.00 the dial turns. 1.52 he frames us with both hands. 2.20 the walls. 2.70 he turns the room over. 3.20 it lies on his palm.
	-- 4.10 the hand closes
	local room: { [string]: any } = {
		Hips = { { 0, -40, 0, 0, y = -1.4, z = 1.6 }, { 0.34, -34, 0, 0, y = -0.8, z = 0.8 }, { 0.62, 8, 0, 0, y = 1.6, e = "back" }, { 1.0, 0, 0, 0, y = 1.1 }, { 1.52, -4, 0, 0, y = 1.0 }, { 2.06, 6, 0, 0, y = 1.4 }, { 2.2, -16, 0, 0, y = 0.4, e = "in" }, { 2.5, -12, 0, 0, y = 0.6 }, { 2.72, -8, 16, 0, y = 0.8, e = "in" }, { 3.1, -4, 6, 0, y = 1.0 }, { 3.3, 0, 0, 0, y = 1.1 }, { 4.4, 0, 0, 0, y = 1.1 } },
		Chest = { { 0, -30, 0, 0 }, { 0.34, -26, 0, 0 }, { 0.62, 16, 0, 0, e = "back" }, { 1.0, 4, 0, 0 }, { 1.52, -4, 0, 0 }, { 2.06, 12, 0, 0 }, { 2.2, -20, 0, 0, e = "in" }, { 2.5, -14, 0, 0 }, { 2.72, -8, 26, 0, e = "in" }, { 3.1, -6, 10, 0 }, { 3.3, -8, 0, 0 }, { 4.0, -10, 0, 0 }, { 4.1, -16, 0, 0, e = "in" }, { 4.3, 6, 0, 0, e = "out" } },
		Neck = { { 0, 46, 0, 0 }, { 0.34, 40, 0, 0 }, { 0.62, -20, 0, 0, e = "out" }, { 1.0, -8, 0, 0 }, { 1.52, 0, 0, 0 }, { 2.2, 14, 0, 0 }, { 2.72, 8, -18, 0 }, { 3.2, -12, -6, 0 }, { 4.0, -16, -6, 0 }, { 4.1, -6, 0, 0, e = "in" } },
		Face = { { 0, 0, 0, 0 }, { 1.04, 0, 0, 0 }, { 1.14, 0, 0, 90, e = "back" }, { 1.24, 0, 0, 90 }, { 1.34, 0, 0, 180, e = "back" }, { 2.6, 0, 0, 180 }, { 2.76, 0, 0, 270, e = "back" }, { 3.5, 0, 0, 270 }, { 3.6, 0, 0, 360, e = "back" } },
		Gate = { { 0, 6, 0, -13 }, { 0.5, 6, 0, -13 }, { 0.8, 0, 0, 0, e = "back" } },
		-- both hands make a frame, thumb to finger; then they strike down, then turn over what they hold
		ArmL = { { 0, 100, 0, -58 }, { 0.34, 96, 0, -60 }, { 0.62, 40, 0, -96, e = "out" }, { 1.0, 8, 0, -30 }, { 1.4, 86, 0, -30, e = "smooth" }, { 1.56, 92, 0, 6, e = "out" }, { 2.02, 96, 0, 4 }, { 2.2, 40, 0, -14, e = "in" }, { 2.46, 44, 0, -20 }, { 2.72, 120, 0, -8, e = "in" }, { 3.1, 90, 0, -30 }, { 3.4, -26, 0, -12 } },
		ArmLb = { { 0, 34, 0, 0 }, { 0.62, 4, 0, 0 }, { 1.0, 24, 0, 0 }, { 1.56, 30, 0, 24 }, { 2.02, 26, 0, 24 }, { 2.2, 10, 0, 0, e = "in" }, { 2.72, 30, 0, 0 }, { 3.4, 40, 40, 20 } },
		HandL = { { 0, -30, 0, 0 }, { 0.62, 0, 0, 0 }, { 1.56, -40, 0, 0 }, { 2.02, -40, 0, 0 }, { 2.2, 10, 0, 0 } },
		GripL = { { 0, 70, 0, 0 }, { 0.44, 70, 0, 0 }, { 0.62, -14, 0, 0, e = "out" }, { 1.56, 6, 0, 0 }, { 2.72, 40, 0, 0 }, { 3.4, 10, 0, 0 } },
		ArmR = { { 0, 100, 0, 58 }, { 0.34, 96, 0, 60 }, { 0.62, 40, 0, 96, e = "out" }, { 1.0, 8, 0, 30 }, { 1.4, 86, 0, 30, e = "smooth" }, { 1.56, 92, 0, -6, e = "out" }, { 2.02, 96, 0, -4 }, { 2.2, 40, 0, 14, e = "in" }, { 2.46, 44, 0, 20 }, { 2.72, 36, 0, 8, e = "in" }, { 3.1, 60, 0, 10 }, { 3.3, 66, 14, -4, e = "smooth" }, { 4.02, 68, 14, -4 }, { 4.1, 74, 14, -6, e = "in" }, { 4.24, 70, 0, 60, e = "out" } },
		ArmRb = { { 0, 34, 0, 0 }, { 0.62, 4, 0, 0 }, { 1.0, 24, 0, 0 }, { 1.56, 30, 0, -24 }, { 2.02, 26, 0, -24 }, { 2.2, 10, 0, 0, e = "in" }, { 2.72, 30, 0, 0 }, { 3.3, 62, 0, 0, e = "smooth" }, { 4.1, 70, 0, 0 }, { 4.24, 10, 0, 0, e = "out" } },
		HandR = { { 0, -30, 0, 0 }, { 0.62, 0, 0, 0 }, { 1.56, -40, 0, 0 }, { 2.02, -40, 0, 0 }, { 2.2, 10, 0, 0 }, { 2.72, 20, 0, 0 }, { 3.3, 56, 0, 0 }, { 4.1, 50, 0, 0 }, { 4.24, -20, 0, 0, e = "out" } },
		GripR = { { 0, 70, 0, 0 }, { 0.44, 70, 0, 0 }, { 0.62, -14, 0, 0, e = "out" }, { 1.56, 6, 0, 0 }, { 2.72, 40, 0, 0 }, { 3.3, 12, 0, 0 }, { 3.9, 16, 0, 0 }, { 4.09, 112, 0, 0, e = "in" }, { 4.18, 112, 0, 0 }, { 4.26, -10, 0, 0, e = "out" } },
	}
	stand(room)
	panes(room, { { 0, 0 }, { 0.54, 0 }, { 0.94, 1.5, 0, 0, e = "back" }, { 1.5, 1.3 }, { 2.02, 1.4, 0, -20 }, { 2.2, 1, 0, 30, e = "in" }, { 2.72, 1.2, 90, 20, e = "in" }, { 3.3, 1.1, 90 }, { 4.0, 1.1, 90 }, { 4.1, 0.6, 90, 0, e = "in" }, { 4.3, 1.5, 180, 0, e = "out" } })
	s:clip("ultimate", { length = 4.6, hit = 2.2, hold = true, keys = room, faces = { { 0, "blink" }, { 0.7, "open" }, { 1.04, "angry" }, { 3.2, "open" }, { 3.96, "angry" } } })

	-- hit: the glass cracks
	s:clip("hurt", {
		length = 0.5,
		keys = stand({
			Hips = { { 0, 14, 0, 0, y = 0.8, z = 0.7 }, { 0.14, 16, 0, 0, y = 0.7, z = 0.9 }, { 0.5, 0, 0, 0, y = 1.1 } },
			Chest = { { 0, 14, 10, 0 }, { 0.5, 0, 0, 0 } }, Neck = { { 0, 20, -16, 10 }, { 0.16, -10, 8, -6 }, { 0.5, 0, 0, 0 } },
			Face = { { 0, 0, 0, 22 }, { 0.12, 0, 0, -16 }, { 0.26, 0, 0, 8 }, { 0.5, 0, 0, 0 } },
		}, 0.9),
		faces = { { 0, "hurt" }, { 0.4, "open" } },
	})

	-- he falls like a domino: stiff, all at once
	local down: { [string]: any } = {
		Hips = { { 0, 0, 0, 0, y = 0 }, { 0.3, -4, 0, 0, y = 0 }, { 0.9, 88, 0, 0, y = -4.3, z = 1.0, e = "fall" }, { 1.02, 80, 0, 0, y = -3.9, z = 1.0, e = "out" }, { 1.14, 88, 0, 0, y = -4.3, z = 1.0, e = "in" }, { 1.6, 88, 0, 0, y = -4.4, z = 1.0 } },
		Chest = { { 0, 0, 0, 0 } }, Neck = { { 0, 0, 0, 0 }, { 0.3, -14, 0, 0 }, { 0.9, 0, 0, 0 } }, Face = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 45 }, { 1.0, 0, 0, 45 }, { 1.3, 0, 0, 90 } },
		LegL = { { 0, 0, 0, -2 } }, LegLb = { { 0, 0, 0, 0 } }, LegR = { { 0, 0, 0, 2 } }, LegRb = { { 0, 0, 0, 0 } },
		ArmL = { { 0, 0, 0, -8 } }, ArmLb = { { 0, 4, 0, 0 } }, ArmR = { { 0, 0, 0, 8 } }, ArmRb = { { 0, 4, 0, 0 } },
	}
	stand(down)
	panes(down, { { 0, REST }, { 0.3, 0.9 }, { 0.7, 0.4, 0, 80, e = "in" }, { 1.6, 0, 0, 0 } })
	s:clip("fall", { length = 1.6, hold = true, keys = down, faces = { { 0, "hurt" }, { 0.94, "blink" } }, cues = { { 0.1, "growl" } } })

	-- pleased: he bows, one hand on the hexagon, and his face turns all the way round
	s:clip("happy", {
		length = 4.8, loop = true, waves = hang(2.4),
		keys = stand({
			Hips = { { 0, 0, 0, 0, y = 1.1 }, { 1.0, -12, 0, 0, y = 1.0, e = "smooth" }, { 2.2, -12, 0, 0, y = 1.0 }, { 3.0, 4, 0, 0, y = 1.3, e = "smooth" }, { 4.8, 0, 0, 0, y = 1.1 } },
			Chest = { { 0, 0, 0, 0 }, { 1.0, -26, 0, 0, e = "smooth" }, { 2.2, -26, 0, 0 }, { 3.0, 6, 0, 0 }, { 4.8, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 1.0, -14, 0, 0 }, { 2.2, -14, 0, 0 }, { 3.0, -2, 0, 0 }, { 4.8, 0, 0, 0 } },
			Face = { { 0, 0, 0, 0 }, { 3.0, 0, 0, 0 }, { 3.7, 0, 0, 360, e = "back" }, { 4.8, 0, 0, 360 } },
			ArmR = { { 0, 10, 0, 15 }, { 1.0, 52, 40, -20, e = "smooth" }, { 2.2, 52, 40, -20 }, { 3.0, 10, 0, 15 }, { 4.8, 10, 0, 15 } }, ArmRb = { { 0, 24, 0, 0 }, { 1.0, 96, 0, 0, e = "smooth" }, { 2.2, 96, 0, 0 }, { 3.0, 24, 0, 0 }, { 4.8, 24, 0, 0 } },
			ArmL = { { 0, -8, 0, -15 }, { 1.0, -20, 0, -50, e = "smooth" }, { 2.2, -20, 0, -50 }, { 3.0, -8, 0, -15 }, { 4.8, -8, 0, -15 } },
		}, 0.8),
		faces = { { 0, "happy" }, { 3.0, "open" }, { 3.8, "happy" } },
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
		local size = if c.big then 1.12 else 1
		local waist: Vector3 = c.bone("Waist").Position
		if not c.big then
			Devil.gloom(d, waist + Vector3.new(0, 1.5, 0), 17, 18, GLOOM, 0.85 * live)
		end
		-- the stars in the great window and in his face are far away: they move with whoever looks
		if not c.big then
			local gate: CFrame = c.bone("Gate")
			-- there are stars on the side that looks at us, whichever it is
			local back = gate:PointToObjectSpace(d.eye.Position).Z > 0
			Devil.window(d, if back then gate * CFrame.new(0, 0, 0.2) * TURNED else gate, 5.0, 5.0, t, 0.95 * live, SKY)
			if not d.low then
				for i, q in ROW do
					for side = -1, 1, 2 do
						local win: CFrame = c.bone("Win" .. (if side < 0 then "L" else "R") .. i)
						local w = q[4] * 0.71
						local a, b = win * Vector3.new(-0.4 * w * side, -0.36 * w, -0.1), win * Vector3.new(0.4 * w * side, 0.36 * w, -0.1)
						d:lick(a, a:Lerp(b, 0.33) + win.UpVector * w * 0.1, a:Lerp(b, 0.66) - win.UpVector * w * 0.1, b, w * 0.5, w * 0.5, SKY.glow, MIDDLE, (0.6 + 0.2 * math.sin(t * 1.3 + i + side)) * live, "soft")
					end
				end
			end
		end
		local body = CFrame.new(waist)
		live *= if c.big then 0.6 else 1
		Devil.halo(d, body * CFrame.new(0, -0.6 * size, 0) * CFrame.Angles(0.12, 0, -0.2), 7.8 * size, t * 0.8, 0.5 * size, RING, live)
		Devil.halo(d, body * CFrame.new(0, -3.4 * size, 0) * CFrame.Angles(-0.08, 0, 0.12), 6.2 * size, t * 1.1 + 2.4, 0.44 * size, RING, live)
	end)
	s:aura(function(d, t, c)
		-- the cube that turns over his palm while he waits
		local idle = c.clip("idle")
		if idle and alive(c) > 0.9 then
			local hand: CFrame = c.bone("HandR")
			local x = (idle % 9.6) / 9.6
			local beat = math.floor(t * 1.4) + Ease.back(math.clamp((t * 1.4 % 1) / 0.35, 0, 1))
			local at = CFrame.new((hand * CFrame.new(0, -1.1, 0)).Position + Vector3.new(0, 1.0 + 0.1 * math.sin(t * 2), 0)) * CFrame.Angles(0.6, beat * math.pi / 2, 0.6)
			local s2 = 0.9 + 0.35 * Ease.bump(math.clamp((x - 0.62) / 0.3, 0, 1))
			Devil.wire(d, at, s2, 0.055, PALE, c.power)
			d:box(at * CFrame.Angles(beat * 0.8, 0, beat), Vector3.new(0.34, 0.34, 0.34), NIGHT, 1, "neon")
			d:light(at.Position, PALE, 7, 0.7 * c.power)
		end
		local heart: CFrame = c.bone("Chest")
		d:light((heart * CFrame.new(0, 2, -3.4)).Position, PALE, 15, 0.9 * alive(c) * c.power)
	end)
	s:aura(function(d, t, c)
		local live = alive(c)
		if c.big then
			return
		end
		local ground = CFrame.new(c.root.Position) * CFrame.new(0, 0.08, 0)
		Devil.cubes(d, ground, t, { n = CUBES.n, near = CUBES.near, far = CUBES.far, low = CUBES.low, high = CUBES.high, size = CUBES.size, dark = CUBES.dark, glow = CUBES.glow, seed = CUBES.seed, spin = CUBES.spin, rise = live })
		if live <= 0.02 then
			return
		end
		-- the floor under him is a window too, and the tiles round it have come loose
		local look = c.root.LookVector
		local flat = CFrame.lookAt(ground.Position, ground.Position + Vector3.new(look.X, 0, look.Z))
		local hole = flat * CFrame.Angles(0, 0.35, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
		Devil.window(d, hole, 9.4 * live, 9.4 * live, t, c.power, FLOOR)
		for i = 1, if d.low then 5 else 10 do
			local a, b = Ease.rand(i * 3), Ease.rand(i * 5 + 2)
			local turn = (i + 0.4 * a) / 10 * math.pi * 2
			local far = 6.6 + 1.7 * b
			local lift = (0.35 + 1.3 * a + 0.16 * math.sin(t * 1.1 + i)) * live
			local tile = flat * CFrame.new(math.cos(turn) * far, lift, math.sin(turn) * far) * CFrame.Angles((a - 0.5) * 0.7 * live, i, (b - 0.5) * 0.7 * live)
			local w = 1.5 + 0.9 * b
			d:box(tile, Vector3.new(w, 0.34, w), CUBES.dark, 1, "slate")
			d:box(tile * CFrame.new(0, -0.02, 0), Vector3.new(w * 1.04, 0.06, w * 1.04), PALE, 0.9 * c.power, "neon")
		end
		d:emit("sparkle", ground * CFrame.new(0, 2.5, 0), Vector3.new(11, 5, 11), 0.5, 1.2 * live * c.power, RING)
		d:light(ground.Position + Vector3.new(0, 1.4, 0), Color3.fromHex("7FA0FF"), 22, (1.3 + 0.2 * math.sin(t * 2)) * live * c.power)
	end)
	local _ = { bond, WHITE }
end
