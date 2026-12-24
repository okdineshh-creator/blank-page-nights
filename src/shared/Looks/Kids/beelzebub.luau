--!strict
-- Beelzebub, the Kid: a small black prince with a ruff of bristles, eyes that take up most of its head, and a lantern for a behind.
-- Its eyes go all the way round. Whoever walks behind it is looked at as well.
-- Habit: it rubs its hands, darts to one side, and is back before you have turned your head. Now and then a fly sits down on its
-- finger and is told something. Then all the others make a crown over its head, until it claps.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Devil = require(script.Parent.Parent.Devil)
local Ease = Kit.Ease
local bar, stroke, cut, block = Devil.bar, Devil.stroke, Devil.cut, Devil.block

local hex = Color3.fromHex
local ACID, LIME, BLACK, RIM = hex("A2DE34"), hex("E2FF96"), hex("0E1211"), hex("4C7A1F")
local GLOOM: { Color3 } = { hex("15231C"), hex("0A110E"), hex("050807") }
local BLUR: { Color3 } = { hex("A6CDB4"), hex("4C7767"), hex("152C26") }
local RING: { Color3 } = { hex("DDF7A0"), hex("7FB22E") }
local SOUP: { Color3 } = { hex("C2F552"), hex("5E9E22"), hex("1A3212") }
local MIDDLE = { 0, 1, 1, 0 }
local UP = Vector3.new(0, 1, 0)

local HORN = { { 0.24, 0.92, -0.05, 0.27 }, { 0.46, 1.42, -0.16, 0.24 }, { 0.82, 1.86, -0.02, 0.18 }, { 1.12, 2.02, 0.42, 0.1 } }
-- the crown they make: five points and the band under them, { turn, high }
local CROWN = {}
for i = 1, 26 do
	local a = i / 26 * 5
	local x = a % 1
	CROWN[i] = { i / 26 * math.pi * 2, 0.52 * (1 - math.abs(x - 0.5) * 2) }
end

return function(s: Kit.Builder, tier: number?)
	local _ = tier
	s:palette({
		ink = "2B3533", plate = "3A6A5A", deep = "1A211F", edge = "E2D8BD", glow = "A2DE34", hot = "E2FF96",
		eye = "0F1810", fuzz = "D8CDB2", tuft = "7D7258", pane = "4A7A6C", vein = "7DB92E",
	})
	s.info.floats = true
	s.info.line = "CDEB9A"
	s.info.change = { shell = "swarm", dark = BLACK, glow = ACID, hot = LIME, title = "Lord of Everything with Wings" }
	local neon: any = { mat = "neon", shadow = false, line = false }
	local dim: any = { mat = "neon", shadow = false, line = false, d = 2 }
	local fine: any = { d = 2 }
	local flat: any = { shadow = false, line = false }

	-- ───── body ─────
	s:bone("Hips", "Root", { 0, 1.32, 0 })
	block(s, "Hips", { 0.76, 0.36, 0.6 }, { 0, 0.06, 0 }, "ink", 0.05)
	s:mirror(function(side, L)
		local a, b = "Leg" .. L, "Leg" .. L .. "b"
		s:bone(a, "Hips", { side * 0.26, -0.04, -0.04 })
		s:box(a, { 0.32, 0.56, 0.36 }, { 0, -0.2, 0 }, "ink")
		s:bone(b, a, { 0, -0.46, 0 })
		s:box(b, { 0.26, 0.46, 0.3 }, { 0, -0.2, 0 }, "deep")
		stroke(s, b, { side * 0.04, 0.02, -0.17 }, { 0, -0.42, -0.17 }, 0.13, "edge", flat, nil, 0.05)
		for i = -1, 1, 2 do
			cut(s, b, { i * 0.09 - 0.05, -0.4, -0.08 }, { i * 0.09 + 0.05, -0.4, -0.08 }, { i * 0.15, -0.68, -0.32 }, 0.09, "edge", if i > 0 then nil else fine)
		end
	end)
	-- the lantern behind it
	local ring = { { 1.02, 0.92, 0.66, 0.56 }, { 0.86, 0.78, 0.62, 0.54 } }
	for i, q in ring do
		local name = "Tail" .. i
		s:bone(name, if i == 1 then "Hips" else "Tail1", { 0, if i == 1 then 0.1 else 0, if i == 1 then 0.2 else 0.56 }, { if i == 1 then 40 else 14, 0, 0 })
		s:soft(name, { q[1], q[2], q[3] }, { 0, 0, q[4] / 2 }, if i == 1 then "ink" else "plate", 0.08)
		s:box(name, { q[1] * 0.9, q[2] * 0.9, 0.16 }, { 0, 0, -0.02 }, "glow", neon)
		s:mirror(function(side)
			stroke(s, name, { side * q[1] * 0.12, q[2] * 0.52, q[4] * 0.92 }, { side * q[1] * 0.4, q[2] * 0.52, q[4] * 0.14 }, 0.15, "edge", flat, { 0, 1, 0 }, 0.05)
		end)
	end
	s:box("Tail2", { 0.5, 0.46, 0.2 }, { 0, 0, 0.6 }, "glow", neon)
	cut(s, "Tail2", { 0, 0.16, 0.62 }, { 0, -0.18, 0.62 }, { 0, -0.12, 1.2 }, 0.2, "deep")
	s:sway({ "Tail1", "Tail2" }, { stiff = 36, damp = 6, wind = 3, lift = 8 })

	s:bone("Chest", "Hips", { 0, 0.2, 0 })
	s:soft("Chest", { 1.06, 0.86, 0.74 }, { 0, 0.42, 0 }, "plate", 0.07)
	block(s, "Chest", { 0.66, 0.6, 0.3 }, { 0, 0.5, 0.36 }, "ink", 0.05)
	s:box("Chest", { 0.07, 0.54, 0.05 }, { 0, 0.5, 0.53 }, "glow", neon)
	s:box("Chest", { 0.44, 0.7, 0.06 }, { 0, 0.4, -0.38 }, "deep")
	s:mirror(function(side)
		stroke(s, "Chest", { side * 0.46, 0.84, -0.4 }, { side * 0.05, 0.04, -0.4 }, 0.15, "edge", flat, nil, 0.06)
	end)
	-- its heart is a cell with a light in it
	for i = 1, 6 do
		local a, b = math.rad(i * 60 + 30), math.rad(i * 60 + 90)
		bar(s, "Chest", { math.cos(a) * 0.15, 0.62 + math.sin(a) * 0.15, -0.43 }, { math.cos(b) * 0.15, 0.62 + math.sin(b) * 0.15, -0.43 }, 0.05, 0.05, "glow", neon)
	end
	-- the ruff
	s:bone("Mane", "Chest", { 0, 0.82, 0 })
	for i = 0, 15 do
		local a = math.rad(i * 22.5)
		local x, z = math.sin(a), math.cos(a)
		local long = i % 2 == 0
		cut(s, "Mane", { x * 0.36 - z * 0.13, 0, z * 0.36 + x * 0.13 }, { x * 0.36 + z * 0.13, 0, z * 0.36 - x * 0.13 }, { x * (if long then 1.3 else 1.0), if long then 0.2 else 0.46, z * (if long then 1.16 else 0.9) }, 0.13, if long then "fuzz" else "tuft", if long then nil else fine)
	end

	-- ───── arms: two to point with, two to rub ─────
	s:mirror(function(side, L)
		local a, b, h = "Arm" .. L, "Arm" .. L .. "b", "Hand" .. L
		s:bone(a, "Chest", { side * 0.56, 0.66, 0 })
		s:box(a, { 0.32, 0.56, 0.36 }, { side * 0.06, -0.2, 0 }, "ink")
		s:bone(b, a, { side * 0.06, -0.46, 0 })
		s:box(b, { 0.36, 0.54, 0.4 }, { 0, -0.22, 0 }, "ink")
		s:box(b, { 0.4, 0.06, 0.44 }, { 0, -0.44, 0 }, "glow", neon)
		stroke(s, b, { side * 0.08, -0.4, -0.22 }, { side * -0.08, 0.0, -0.22 }, 0.12, "edge", flat, nil, 0.05)
		cut(s, b, { side * 0.16, -0.04, 0.16 }, { side * 0.16, -0.3, 0.16 }, { side * 0.3, 0.24, 0.42 }, 0.1, "plate", fine)
		s:bone(h, b, { 0, -0.5, 0 })
		s:box(h, { 0.32, 0.18, 0.34 }, { 0, -0.06, 0 }, "deep")
		for i = -1, 1 do
			cut(s, h, { i * 0.11 - 0.045, -0.13, -0.06 }, { i * 0.11 + 0.045, -0.13, -0.06 }, { i * 0.15, -0.44, -0.14 }, 0.09, "edge", if i == 0 then nil else fine)
		end
		s:socket(h, h, { 0, -0.42, -0.1 })
		local c, e = "Sub" .. L, "Sub" .. L .. "b"
		s:bone(c, "Chest", { side * 0.4, 0.26, -0.24 })
		s:box(c, { 0.18, 0.42, 0.2 }, { 0, -0.17, 0 }, "deep")
		s:bone(e, c, { 0, -0.36, 0 })
		s:box(e, { 0.17, 0.4, 0.18 }, { 0, -0.17, 0 }, "ink")
		cut(s, e, { side * 0.07, -0.36, 0 }, { side * -0.07, -0.36, 0 }, { side * -0.08, -0.6, 0 }, 0.1, "edge")
	end)

	-- ───── the head ─────
	s:bone("Neck", "Chest", { 0, 0.84, -0.04 })
	s:bone("Head", "Neck", { 0, 0.04, 0 })
	s:box("Head", { 0.98, 0.86, 0.9 }, { 0, 0.48, 0 }, "deep")
	s:box("Head", { 0.72, 0.24, 1.0 }, { 0, 0.94, 0 }, "plate")
	s:tri("Head", { -0.13, 0.98, -0.5 }, { 0.13, 0.98, -0.5 }, { 0, 0.16, -0.66 }, 0.12, "edge")
	cut(s, "Head", { 0, 1.0, -0.36 }, { 0, 1.0, 0.3 }, { 0, 1.86, 0.34 }, 0.17, "plate")
	bar(s, "Head", { 0, 1.02, -0.4 }, { 0, 1.8, 0.28 }, 0.06, 0.05, "edge", flat)
	local mid, far = { 0.52, 0.52, -0.02 }, { 0.48, 0.52, 0.6 }
	s:mirror(function(side, L)
		local at = { side * mid[1], mid[2], mid[3] }
		s:ball("Head", { far[1] * 2.16, far[2] * 2.16, far[3] * 1.7 }, { side * (mid[1] - 0.06), mid[2], mid[3] + 0.16 }, "deep")
		s:ball("Head", { far[1] * 2, far[2] * 2, far[3] * 2 }, at, "vein", { mat = "neon", shadow = false })
		s:ball("Head", { far[1] * 1.5, far[2] * 1.5, far[3] * 1.62 }, { side * (mid[1] + 0.05), mid[2] + 0.03, mid[3] - 0.17 }, "glow", neon)
		-- the net over it: thin slices through the ball, three ways
		for way = 0, 2 do
			for step = -1, 1, 2 do
				local a, off = math.rad(way * 60 + 30), step * 0.17
				local wide = math.sqrt(1 - (off / far[1]) ^ 2) * 2.035
				s:ball("Head", { far[1] * wide, 0.06, far[3] * wide }, { at[1] - math.sin(a) * off, at[2] + math.cos(a) * off, at[3] }, "eye", { rot = { 0, 0, way * 60 + 30 }, shadow = false, line = false, d = if step > 0 then 1 else 2 })
			end
		end
		s:ball("Head", { far[1] * 2.08, far[2] * 2.08, far[3] * 2.08 }, { side * mid[1], mid[2], mid[3] }, "hot", { mat = "neon", a = 0.42, face = "angry", shadow = false, line = false })
		cut(s, "Head", { side * 0.16, 0.8, -0.62 }, { side * 0.16, 1.08, -0.5 }, { side * 1.08, 1.16, -0.24 }, 0.2, "deep", { face = "angry" })
		s:ball("Head", { far[1] * 2.1, far[2] * 2.1, far[3] * 2.1 }, { side * mid[1], mid[2], mid[3] }, "plate", { face = "blink|hurt", shadow = false })
		bar(s, "Head", { side * 0.3, 0.46, -0.6 }, { side * 0.84, 0.54, -0.46 }, 0.05, 0.06, "glow", { mat = "neon", face = "blink|hurt", shadow = false, line = false })
		local jaw = "Jaw" .. L
		s:bone(jaw, "Head", { side * 0.2, 0.08, -0.44 })
		cut(s, jaw, { side * 0.2, 0.08, 0 }, { side * -0.02, 0.08, -0.02 }, { side * -0.08, -0.08, -0.62 }, 0.17, "edge")
		Devil.horn(s, "Head", side, HORN, 5, "deep", "edge", { seam = "glow", odd = 1 })
		cut(s, "Head", { side * 0.26, 0.98, -0.14 }, { side * 0.26, 0.98, 0.26 }, { side * 0.46, 1.56, 0.36 }, 0.14, "plate")
	end)
	s:socket("Mouth", "Head", { 0, 0.1, -0.8 })
	s:socket("Heart", "Chest", { 0, 0.44, -0.5 })

	-- ───── wings ─────
	local glass: any = { a = 0.62, shadow = false, line = false }
	s:mirror(function(side, L)
		local function on(x: number, y: number): { number }
			return { side * x, y, 0 }
		end
		local a, low = "Wing" .. L, "Low" .. L
		s:bone(a, "Chest", { side * 0.22, 0.7, 0.5 })
		s:tri(a, on(0, 0), on(1.0, 0.34), on(0.8, -0.5), 0.05, "pane", glass)
		s:tri(a, on(1.0, 0.34), on(2.3, 0.3), on(1.6, -0.52), 0.05, "pane", glass)
		s:tri(a, on(1.0, 0.34), on(1.6, -0.52), on(0.8, -0.5), 0.05, "pane", glass)
		bar(s, a, on(0, 0), on(1.0, 0.36), 0.15, 0.12, "deep")
		cut(s, a, on(0.98, 0.42), on(0.98, 0.28), on(2.45, 0.27), 0.1, "deep")
		bar(s, a, on(2.3, 0.28), on(1.6, -0.52), 0.05, 0.07, "glow", neon)
		bar(s, a, on(1.6, -0.52), on(0.8, -0.5), 0.05, 0.07, "glow", neon)
		bar(s, a, on(0.8, -0.5), on(0, 0), 0.045, 0.07, "vein", neon)
		bar(s, a, on(1.0, 0.34), on(1.6, -0.52), 0.035, 0.07, "vein", dim)
		bar(s, a, on(1.0, 0.34), on(0.8, -0.5), 0.035, 0.07, "vein", dim)
		s:bone(low, "Chest", { side * 0.2, 0.38, 0.5 })
		s:tri(low, on(0, 0), on(0.95, 0.16), on(0.6, -0.42), 0.05, "pane", glass)
		s:tri(low, on(0.95, 0.16), on(1.7, -0.22), on(0.6, -0.42), 0.05, "pane", glass)
		bar(s, low, on(0, 0), on(0.95, 0.17), 0.12, 0.1, "deep")
		cut(s, low, on(0.93, 0.22), on(0.93, 0.1), on(1.8, -0.24), 0.09, "deep")
		bar(s, low, on(1.7, -0.22), on(0.6, -0.42), 0.05, 0.07, "glow", neon)
		bar(s, low, on(0.6, -0.42), on(0, 0), 0.04, 0.07, "vein", neon)
	end)

	-- ───── animation ─────
	-- { time, open 0 (they lie along its back) to 1 (a cross), lift, sweep }
	local function wings(keys: { [string]: any }, rows: { { [any]: any } }): { [string]: any }
		for _, half in { { "L", -1 }, { "R", 1 } } do
			local L, side = half[1] :: string, half[2] :: number
			local up, low = {}, {}
			for k, r in rows do
				local x: number, lift: number, sweep: number = r[2] or 0, r[3] or 0, r[4] or 0
				up[k] = { r[1], 0, -side * (62 - 54 * x + sweep), side * (-56 + 86 * x + lift), e = r.e }
				low[k] = { r[1], 0, -side * (48 - 36 * x + sweep), side * (-72 + 54 * x + lift * 0.6), e = r.e }
			end
			keys["Wing" .. L], keys["Low" .. L] = up, low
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
	local function stand(keys: { [string]: any }, open: number?): { [string]: any }
		local usual: { [string]: { number } } = {
			ArmL = { 18, 0, -26 }, ArmLb = { 54, 0, 10 }, HandL = { 10, 0, 0 }, ArmR = { 18, 0, 26 }, ArmRb = { 54, 0, -10 }, HandR = { 10, 0, 0 },
			SubL = { 58, 0, 20 }, SubLb = { 40, 0, 36 }, SubR = { 58, 0, -20 }, SubRb = { 40, 0, -36 },
			LegL = { 40, 0, -8 }, LegLb = { -70, 0, 0 }, LegR = { 24, 0, 8 }, LegRb = { -52, 0, 0 },
		}
		for name, r in usual do
			keys[name] = keys[name] or { { 0, r[1], r[2], r[3] } }
		end
		if not keys.WingL then
			wings(keys, { { 0, open or 0.72 } })
		end
		return keys
	end
	local function hum(period: number, buzz: number, rub: number): { any }
		return {
			{ "Hips", "y", 0.09, period }, { "Hips", "x", 0.04, 0.37 }, { "Hips", "y", 0.03, 0.23 }, { "Chest", "rx", 2, period, 0.1 }, { "Neck", "rx", -3, period, 0.2 }, { "Mane", "rx", 4, period, 0.3 },
			{ "WingL", "ry", buzz, 0.083 }, { "WingR", "ry", -buzz, 0.083 }, { "LowL", "ry", buzz, 0.083, 0.5 }, { "LowR", "ry", -buzz, 0.083, 0.5 }, { "WingL", "rz", -4, period, 0.2 }, { "WingR", "rz", 4, period, 0.2 },
			{ "Tail1", "rx", 6, period, 0.3 }, { "Tail2", "rx", 8, period, 0.42 },
			{ "SubLb", "rx", 16 * rub, 0.3 }, { "SubRb", "rx", -16 * rub, 0.3 }, { "SubL", "rx", 5 * rub, 0.3, 0.1 }, { "SubR", "rx", -5 * rub, 0.3, 0.1 },
			{ "JawL", "ry", -7, 0.5 }, { "JawR", "ry", 7, 0.5 }, { "LegL", "rx", 5, period, 0.5 }, { "LegR", "rx", 5, period, 0.6 },
		}
	end
	-- 0 to 4: it rubs its hands and darts about. 4 to 7: a fly on its finger. 7 to 10.4: the crown. 11: a somersault, out of joy
	s:clip("idle", {
		length = 13, loop = true, waves = hum(1.7, 15, 1),
		keys = stand({
			Hips = {
				{ 0, -8, 0, 0 }, { 1.4, -8, 0, 0 }, { 1.5, -26, 0, -26, x = 0.75, y = 0.22, e = "out" }, { 1.62, -6, 0, 6, x = 0.8, y = 0.2, e = "out" }, { 2.5, -6, 0, 0, x = 0.8, y = 0.2 }, { 2.6, -26, 0, 30, x = -0.6, y = -0.12, e = "out" }, { 2.72, -6, 0, -6, x = -0.62, y = -0.1, e = "out" }, { 3.5, -6, 0, 0, x = -0.62, y = -0.1 }, { 3.6, -8, 0, 0, e = "out" },
				{ 7.0, -8, 0, 0 }, { 7.3, 6, 0, 0, y = 0.24, e = "back" }, { 10.3, 6, 0, 0, y = 0.24 }, { 10.7, -10, 0, 0 }, { 11.2, -20, 0, 0, y = -0.2 }, { 11.7, 180, 0, 0, y = 0.7, e = "in" }, { 12.1, 352, 0, 0, y = 0.1, e = "out" }, { 13, 352, 0, 0 },
			},
			Chest = { { 0, -6, 0, 0 }, { 4.2, -6, 0, 0 }, { 4.5, -2, -10, 0 }, { 6.9, -2, -10, 0 }, { 7.3, 14, 0, 0, e = "back" }, { 10.3, 14, 0, 0 }, { 10.5, -16, 0, 0, e = "in" }, { 10.9, -6, 0, 0 }, { 13, -6, 0, 0 } },
			Neck = {
				{ 0, 8, 0, 0 }, { 0.7, 8, 0, 0 }, { 0.75, 8, 24, 10, e = "out" }, { 1.4, 8, 24, 10 }, { 1.62, 8, -30, 0, e = "out" }, { 2.1, 8, -30, 0 }, { 2.15, 8, -30, -18, e = "out" }, { 2.72, 8, 30, 0, e = "out" }, { 3.5, 8, 30, 0 }, { 3.62, 8, 0, 0, e = "out" },
				{ 4.2, 8, 0, 0 }, { 4.26, 2, -22, 0, e = "out" }, { 5.0, 2, -22, 0 }, { 5.05, 0, -22, 20, e = "out" }, { 5.7, 0, -22, 20 }, { 5.75, -8, -22, -8, e = "out" }, { 6.9, -8, -22, -8 }, { 7.05, 16, 0, 0, e = "out" }, { 10.3, 14, 0, 0 }, { 10.5, -6, 0, 0, e = "in" }, { 10.9, 8, 0, 0 }, { 13, 8, 0, 0 },
			},
			-- the finger, then a hand on each hip, then the clap
			ArmR = { { 0, 18, 0, 26 }, { 4.1, 18, 0, 26 }, { 4.35, 84, 12, 4, e = "out" }, { 6.8, 84, 12, 4 }, { 6.95, 130, 0, 20, e = "out" }, { 7.35, 6, 0, 62, e = "back" }, { 10.2, 6, 0, 62 }, { 10.46, 86, 0, -16, e = "in" }, { 10.8, 80, 0, -8 }, { 11.1, 18, 0, 26 }, { 11.7, 30, 0, 90 }, { 12.3, 18, 0, 26 }, { 13, 18, 0, 26 } },
			ArmRb = { { 0, 54, 0, -10 }, { 4.1, 54, 0, -10 }, { 4.35, 50, 0, 0, e = "out" }, { 6.8, 50, 0, 0 }, { 6.95, 10, 0, 0, e = "out" }, { 7.35, 40, 0, -110, e = "back" }, { 10.2, 40, 0, -110 }, { 10.46, 20, 0, -10, e = "in" }, { 11.1, 54, 0, -10 }, { 13, 54, 0, -10 } },
			ArmL = { { 0, 18, 0, -26 }, { 7.0, 18, 0, -26 }, { 7.35, 6, 0, -62, e = "back" }, { 10.2, 6, 0, -62 }, { 10.46, 86, 0, 16, e = "in" }, { 10.8, 80, 0, 8 }, { 11.1, 18, 0, -26 }, { 11.7, 30, 0, -90 }, { 12.3, 18, 0, -26 }, { 13, 18, 0, -26 } },
			ArmLb = { { 0, 54, 0, 10 }, { 7.0, 54, 0, 10 }, { 7.35, 40, 0, 110, e = "back" }, { 10.2, 40, 0, 110 }, { 10.46, 20, 0, 10, e = "in" }, { 11.1, 54, 0, 10 }, { 13, 54, 0, 10 } },
			HandR = { { 0, 10, 0, 0 }, { 4.1, 10, 0, 0 }, { 4.35, 44, 0, 0 }, { 6.8, 44, 0, 0 }, { 6.95, -20, 0, 0 }, { 7.4, 10, 0, 0 }, { 13, 10, 0, 0 } },
			WingL = { { 0, 0, 23, -6 }, { 4.2, 0, 23, -6 }, { 4.3, 0, 60, 48, e = "out" }, { 6.8, 0, 60, 48 }, { 6.95, 0, 8, -30, e = "out" }, { 10.3, 0, 12, -26 }, { 10.7, 0, 23, -6 }, { 13, 0, 23, -6 } },
			WingR = { { 0, 0, -23, 6 }, { 4.2, 0, -23, 6 }, { 4.3, 0, -60, -48, e = "out" }, { 6.8, 0, -60, -48 }, { 6.95, 0, -8, 30, e = "out" }, { 10.3, 0, -12, 26 }, { 10.7, 0, -23, 6 }, { 13, 0, -23, 6 } },
			LowL = { { 0, 0, 22, 33 } }, LowR = { { 0, 0, -22, -33 } },
		}),
		faces = { { 0, "open" }, { 3.62, "blink" }, { 3.74, "open" }, { 7.1, "angry" }, { 10.3, "blink" }, { 10.7, "open" }, { 11.2, "happy" }, { 12.4, "open" } },
		cues = { { 0.72, "click" }, { 2.12, "click" }, { 5.02, "click" }, { 5.72, "click" }, { 10.46, "click" } },
	})

	s:clip("happy", {
		length = 1.6, loop = true, waves = hum(0.8, 16, 2),
		keys = stand({
			Hips = { { 0, -8, 0, 12, x = 0.3, y = 0.2 }, { 0.4, -8, 90, -12, x = -0.3, y = 0.4 }, { 0.8, -8, 180, 12, x = 0.3, y = 0.2 }, { 1.2, -8, 270, -12, x = -0.3, y = 0.4 }, { 1.6, -8, 360, 12, x = 0.3, y = 0.2 } },
			Chest = { { 0, 4, 0, 0 } }, Neck = { { 0, 10, 0, -14 }, { 0.8, 10, 0, 14 }, { 1.6, 10, 0, -14 } },
			ArmL = { { 0, 60, 0, -120 } }, ArmR = { { 0, 60, 0, 120 } }, ArmLb = { { 0, 30, 0, 0 } }, ArmRb = { { 0, 30, 0, 0 } },
		}, 1),
		faces = { { 0, "happy" } },
	})

	-- after its master: flat in the air like a dart, claws first, and from side to side as if it had lost the way
	s:clip("walk", {
		length = 1.2, loop = true, waves = hum(0.6, 20, 0),
		keys = stand({
			Hips = { { 0, -58, 0, 8, x = 0.16, y = 0.24 }, { 0.5, -58, 0, 8, x = 0.18, y = 0.3 }, { 0.58, -58, 0, -10, x = -0.18, y = 0.18, e = "out" }, { 1.1, -58, 0, -10, x = -0.2, y = 0.24 }, { 1.18, -58, 0, 8, x = 0.14, y = 0.24, e = "out" }, { 1.2, -58, 0, 8, x = 0.16, y = 0.24 } },
			Chest = { { 0, -6, 0, 0 } }, Neck = { { 0, 56, 0, 0 } },
			ArmL = { { 0, 128, 0, -22 } }, ArmLb = { { 0, 20, 0, 0 } }, ArmR = { { 0, 128, 0, 22 } }, ArmRb = { { 0, 20, 0, 0 } },
			LegL = { { 0, -10, 0, -6 } }, LegLb = { { 0, -24, 0, 0 } }, LegR = { { 0, -16, 0, 6 } }, LegRb = { { 0, -16, 0, 0 } },
			Tail1 = { { 0, -26, 0, 0 } },
		}, 0.86),
		faces = { { 0, "open" } },
	})

	-- a fight begins: it claps twice. They come from everywhere, it folds itself into a ball, and they close over it
	local turnto: { [string]: any } = {
		Hips = { { 0, -8, 0, 0 }, { 0.16, 10, 0, 0, y = 0.4, e = "out" }, { 0.5, 6, 0, 0, y = 0.5 }, { 0.8, -40, 0, 0, y = 0.6, e = "in" }, { 1.1, -56, 0, 0, y = 0.7 } },
		Chest = { { 0, -6, 0, 0 }, { 0.16, 12, 0, 0, e = "out" }, { 0.5, 14, 0, 0 }, { 0.8, -40, 0, 0, e = "in" }, { 1.1, -46, 0, 0 } },
		Neck = { { 0, 8, 0, 0 }, { 0.16, 10, 0, 0 }, { 0.5, 22, 0, 0 }, { 0.8, -34, 0, 0, e = "in" }, { 1.1, -40, 0, 0 } },
		Tail1 = { { 0, 0, 0, 0 }, { 0.5, -20, 0, 0 }, { 0.84, 70, 0, 0, e = "in" }, { 1.1, 76, 0, 0 } },
	}
	both(turnto, "Arm", "", { { 0, 18, 0, 26 }, { 0.1, 96, 0, 50, e = "out" }, { 0.18, 92, 0, -14, e = "in" }, { 0.3, 96, 0, 56, e = "out" }, { 0.38, 92, 0, -14, e = "in" }, { 0.56, 30, 0, 110, e = "back" }, { 0.84, 70, 0, -40, e = "in" }, { 1.1, 74, 0, -44 } })
	both(turnto, "Arm", "b", { { 0, 54, 0, -10 }, { 0.18, 20, 0, 0 }, { 0.56, 16, 0, 0 }, { 0.84, 110, 0, -20, e = "in" }, { 1.1, 114, 0, -20 } })
	both(turnto, "Leg", "", { { 0, 32, 0, 8 }, { 0.56, -6, 0, 14 }, { 0.84, 108, 0, 4, e = "in" }, { 1.1, 112, 0, 2 } })
	both(turnto, "Leg", "b", { { 0, -60, 0, 0 }, { 0.56, -20, 0, 0 }, { 0.84, -120, 0, 0, e = "in" }, { 1.1, -124, 0, 0 } })
	wings(turnto, { { 0, 0.72 }, { 0.16, 1.1, 0, 0, e = "out" }, { 0.56, 1.2 }, { 0.84, -0.1, -10, 20, e = "in" }, { 1.1, -0.1, -10, 24 } })
	s:clip("turn", { length = 1.1, hold = true, keys = stand(turnto), waves = hum(1.7, 12, 0), faces = { { 0, "open" }, { 0.4, "angry" }, { 0.86, "blink" } }, cues = { { 0.18, "click" }, { 0.38, "click" } } })

	-- the fight is over: it drops out of the swarm on its back, catches itself just above the floor and shakes its wings dry
	local out: { [string]: any } = {
		Hips = { { 0, 60, 0, 0, y = 1.6 }, { 0.22, 110, 0, 0, y = -0.5, e = "in" }, { 0.36, 20, 0, 0, y = 0.3, e = "out" }, { 0.7, -8, 0, 0, e = "back" } },
		Chest = { { 0, 20, 0, 0 }, { 0.22, 14, 0, 0 }, { 0.36, -20, 0, 0 }, { 0.7, -6, 0, 0 } },
		Neck = { { 0, 20, 0, 0 }, { 0.36, 24, 0, 0 }, { 0.44, 8, 30, 0, e = "out" }, { 0.54, 8, -26, 0, e = "out" }, { 0.64, 8, 12, 0, e = "out" }, { 0.7, 8, 0, 0 } },
		Tail1 = { { 0, 40, 0, 0 }, { 0.36, -30, 0, 0 }, { 0.7, 0, 0, 0 } },
	}
	both(out, "Arm", "", { { 0, 90, 0, 60 }, { 0.22, 110, 0, 80 }, { 0.4, 20, 0, 70, e = "out" }, { 0.7, 18, 0, 26 } })
	both(out, "Leg", "", { { 0, 60, 0, 20 }, { 0.36, 80, 0, 20 }, { 0.7, 32, 0, 8 } })
	wings(out, { { 0, 0.3 }, { 0.22, 0.4 }, { 0.36, 1.3, 0, 0, e = "out" }, { 0.44, 0.6 }, { 0.52, 1.2 }, { 0.6, 0.6 }, { 0.7, 0.72 } })
	s:clip("back", { length = 0.7, keys = stand(out), waves = hum(1.7, 14, 0), faces = { { 0, "hurt" }, { 0.34, "blink" }, { 0.5, "open" } }, cues = { { 0.44, "click" } } })

	-- ───── aura ─────
	s:aura(function(d, t, c)
		local on = c.power
		local chest: CFrame, head: CFrame = c.bone("Chest"), c.bone("Head")
		Devil.gloom(d, chest.Position + UP * 0.3, 4.8, 5.0, GLOOM, 0.55 * on)
		for side = -1, 1, 2 do
			local L = if side < 0 then "L" else "R"
			local wing: CFrame, low: CFrame = c.bone("Wing" .. L), c.bone("Low" .. L)
			local a, b = wing.Position, wing * Vector3.new(side * 2.2, 0.1, 0)
			d:lick(a, a:Lerp(b, 0.33), a:Lerp(b, 0.66), b, 0.5, 1.3, BLUR, MIDDLE, 0.34 * on, "soft")
			if not d.low then
				local q = low * Vector3.new(side * 1.6, -0.1, 0)
				d:lick(low.Position, low.Position:Lerp(q, 0.33), low.Position:Lerp(q, 0.66), q, 0.4, 0.9, BLUR, MIDDLE, 0.3 * on, "soft")
			end
		end
		-- the lantern beats twice, and waits
		local x = t * 0.9 % 1
		local beat = Ease.bump(math.clamp(x / 0.22, 0, 1)) + 0.7 * Ease.bump(math.clamp((x - 0.24) / 0.24, 0, 1))
		d:light((c.bone("Tail2") * CFrame.new(0, 0, 0.5)).Position, ACID, 8, (0.8 + 0.8 * beat) * on)
		d:light((head * CFrame.new(0, 0.5, -1.2)).Position, LIME, 6, 0.7 * on)
		-- the dark spot in each eye always points at whoever is looking
		local idle, turn, back = c.clip("idle"), c.clip("turn"), c.clip("back")
		local now = if idle then idle % 13 else 0
		local shut = (idle and (now > 3.6 and now < 3.76 or now > 10.28 and now < 10.72)) or (turn and turn > 0.84) or (back and back < 0.5)
		for side = -1, 1, 2 do
			if not shut then
				local eye = head * CFrame.new(side * 0.52, 0.52, -0.02)
				local look = eye:PointToObjectSpace(d.eye.Position).Unit
				look = Vector3.new(side * math.max(0.12, side * look.X), look.Y * 0.8, look.Z).Unit
				local r = 1 / math.sqrt((look.X / 0.48) ^ 2 + (look.Y / 0.52) ^ 2 + (look.Z / 0.6) ^ 2)
				local size = 0.4 + 0.03 * math.sin(t * 9) * math.max(0, math.sin(t * 0.7))
				d:ball(eye * (look * (r - 0.12)), size, BLACK, 1, "smooth")
				d:ball(eye * (look * (r + 0.05) + Vector3.new(-0.05, 0.08, 0)), 0.1, LIME, on)
			end
		end
		Devil.halo(d, CFrame.new(chest.Position) * CFrame.new(0, 0.1, 0) * CFrame.Angles(0.18, 0, -0.26), 2.5, t * 2.1, 0.17, RING, 0.9 * on)
		Devil.halo(d, CFrame.new(chest.Position) * CFrame.new(0, -0.5, 0) * CFrame.Angles(-0.14, 0, 0.16), 1.9, -t * 2.6 + 1, 0.13, RING, 0.7 * on)
		-- a drop falls off the lantern now and then, and the floor does not like it
		local tail: CFrame = c.bone("Tail2")
		local k, y = math.floor(t * 0.7), t * 0.7 % 1
		local drop = (tail * CFrame.new(0, -0.1, 1.1)).Position
		local floor = c.root.Position.Y + 0.05
		local fall = drop.Y - 8 * math.max(0, y - 0.3) ^ 2 * 2
		if y > 0.1 and fall > floor then
			d:ball(Vector3.new(drop.X, fall, drop.Z), 0.13 * Ease.at(y, 0.1, 0.3), LIME, on)
		elseif fall <= floor then
			local size = 0.24 + 0.1 * Ease.rand(k)
			Devil.comb(d, CFrame.new(drop.X, floor, drop.Z), size * (1 - y * y), 0.05, ACID, on)
		end
	end)
	s:aura(function(d, t, c)
		local on = c.power
		local head: CFrame, chest: CFrame = c.bone("Head"), c.bone("Chest")
		local idle = c.clip("idle")
		local x = if idle then idle % 13 else 0
		-- the fly it talks to
		if idle and x > 3.7 and x < 7.6 then
			local hand: CFrame = c.bone("HandR")
			local seat = (hand * CFrame.new(0, -0.42, -0.14)).Position + UP * 0.1
			local come, go = Ease.outCubic(Ease.at(x, 3.7, 4.5)), Ease.inQuad(Ease.at(x, 6.92, 7.5))
			local p = seat + Vector3.new(math.sin(x * 11) * 1.6, 1.4 + 0.4 * math.sin(x * 17), math.cos(x * 9) * 1.6) * (1 - come) + (UP * 3 + Vector3.new(math.sin(x * 20), 0, math.cos(x * 20)) * 0.5) * go
			local cf = CFrame.new(p) * CFrame.Angles(0, 0.6 + 6 * (1 - come), 0)
			d:box(cf, Vector3.new(0.12, 0.11, 0.24), BLACK, 1, "smooth")
			d:box(cf * CFrame.new(0, 0.04, 0.09), Vector3.new(0.11, 0.1, 0.13), LIME, 1)
			d:light(p, LIME, 4, 0.9 * on)
		end
		-- the others: a crown for as long as it wants one
		local crown = Ease.smooth(Ease.at(x, 7.1, 7.7)) * (1 - Ease.outQuint(Ease.at(x, 10.44, 10.9)))
		if not idle then
			crown = 0
		end
		local top = head * CFrame.new(0, 2.0, 0.1) * CFrame.Angles(0, t * 0.8, 0)
		local body = CFrame.new(chest.Position)
		local n = if d.low then 13 else 26
		for i = 1, n do
			local a, b, e = Ease.rand(i * 7.1), Ease.rand(i * 13.3), Ease.rand(i * 29.7)
			local function loose(q: number): Vector3
				local w = (1.2 + 1.6 * a) * (if i % 3 == 0 then -1 else 1)
				local turn = q * w + i * 2.4 + 0.6 * math.sin(q * (2 + 2 * b) + i)
				local far = 1.3 + 1.5 * (0.5 + 0.5 * math.sin(q * (0.7 + a) + i * 1.7))
				local high = -1.1 + 3.2 * (0.5 + 0.5 * math.sin(q * (0.5 + 0.8 * e) + i * 2.9)) + 0.12 * math.sin(q * (8 + 5 * b) + i)
				return body * Vector3.new(math.cos(turn) * far, high, math.sin(turn) * far)
			end
			local p = loose(t)
			local q = loose(t + 0.03)
			local lit = i % 3 == 0
			if crown > 0.01 then
				local slot = CROWN[(i - 1) * (26 // n) + 1]
				local own = math.clamp(crown * 1.5 - 0.5 * a, 0, 1)
				local spot = top * Vector3.new(math.cos(slot[1]) * 0.86, slot[2] + 0.02 * math.sin(t * 20 + i), math.sin(slot[1]) * 0.86)
				local ahead = top * Vector3.new(math.cos(slot[1] + 0.1) * 0.86, slot[2], math.sin(slot[1] + 0.1) * 0.86)
				p = p:Lerp(spot, own)
				q = q:Lerp(ahead, own)
				lit = lit or own > 0.9
			end
			local cf = if (q - p).Magnitude > 1e-4 then CFrame.lookAt(p, q) else CFrame.new(p)
			local size = 0.1 + 0.07 * e
			d:box(cf, Vector3.new(size * 0.62, size * 0.52, size * 1.4), BLACK, 1, "smooth")
			if lit then
				d:box(cf * CFrame.new(0, size * 0.1, size * 0.5), Vector3.new(size * 0.56, size * 0.46, size * 0.6), ACID, on)
			end
		end
		if crown > 0.02 then
			d:light(top.Position, ACID, 6, 0.8 * crown * on)
			d:emit("sparkle", top * CFrame.new(0, 0.2, 0), Vector3.new(1.6, 0.6, 1.6), 0.3, 1.4 * crown, RING)
		end
		local clap = x - 10.46
		if idle and clap > 0 and clap < 0.4 then
			d:sparks(top.Position, clap, { n = 12, seed = 7, color = LIME, color2 = ACID, speed = 7, spread = 1, gravity = 6, size = 0.08, long = 3, life = 0.4 })
		end
		-- small broken cells drift with it
		for i = 1, if d.low then 2 else 5 do
			local a, b = Ease.rand(i * 3.3), Ease.rand(i * 5.7)
			local turn = i / 5 * math.pi * 2 + t * 0.3
			local cf = CFrame.new(c.root.Position) * CFrame.new(math.cos(turn) * (2 + b), 0.5 + 3 * ((i * 0.618) % 1) + 0.1 * math.sin(t * 1.6 + i), math.sin(turn) * (2 + b)) * CFrame.Angles(i + 0.4 * math.sin(t + i), t * (a - 0.5), 0.5)
			local r = 0.14 + 0.16 * b
			Devil.comb(d, cf, r, r * 0.8, BLACK, 1, "smooth")
			Devil.comb(d, cf, r * 0.62, r * 0.88, if i % 2 == 0 then ACID else RIM, 1)
		end
		d:emit("mist", chest * CFrame.new(0, -0.8, 0.3), Vector3.new(1.4, 0.4, 1.4), 0.4, 0.8 * on, SOUP)
	end)
end
