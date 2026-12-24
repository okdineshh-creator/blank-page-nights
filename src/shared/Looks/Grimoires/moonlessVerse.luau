--!strict
-- Moonless Verse: the songs of Lilith. Two black wings are its covers, and they only open after dark.
-- Habit: when somebody reads over your shoulder it lays one wing across the page. Then it looks out from under it.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Ease = Kit.Ease

local BLACK, PLUM, SILVER = Color3.fromHex("0F0D16"), Color3.fromHex("2B2145"), Color3.fromHex("B9B4D6")
local VIOLET, MOON, DEEP = Color3.fromHex("8E75FF"), Color3.fromHex("CFC4FF"), Color3.fromHex("4B36A6")

-- ───── what the pages show ─────
-- a moon with a bite out of it. phase 0 new, 0.5 full, 1 new again
local function moon(p: Ink.Pen, x: number, y: number, size: number, phase: number, k: number, color: Color3, lift: number)
	p:oval(x, y, size * 1.12 * k, size * 1.12 * k, 0, SILVER, 1, lift)
	p:oval(x, y, size * k, size * k, 0, BLACK, 1, lift + 0.01)
	-- the light part is as many stripes as it takes
	local n = if p.low then 4 else 7
	local lit = if phase < 0.5 then phase * 2 else 2 - phase * 2
	for i = 0, n - 1 do
		local yy = ((i + 0.5) / n - 0.5) * size
		local half = math.sqrt(math.max(0, size * size / 4 - yy * yy))
		local w = half * 2 * lit
		if w > 0.03 then
			local side = if phase < 0.5 then 1 else -1
			p:box(x + side * (half - w / 2), y + yy, w * k, size / n * 1.05, 0, color, 1, lift + 0.02, "neon")
		end
	end
end
-- seven moons over black water, and only one of them is awake
local function tide(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local now = (t / 1.5) % 7
	for i = 0, 5 do
		local p, n = if i < 3 then l else r, i % 3
		local x = -0.66 + n * 0.66
		local far = (i - 2.5) / 2.5
		local y = 0.78 - far * far * 0.42
		local near = math.max(0, 1 - math.abs((now - i + 3.5) % 7 - 3.5))
		moon(p, x, y, 0.62 + 0.14 * near, (i + 1) / 7, k, if near > 0.5 then MOON else VIOLET, 0.012)
		-- its light on the water
		if near > 0.02 then
			for j = 0, if p.low then 2 else 5 do
				local w = (0.26 + 0.18 * j) * near * (0.8 + 0.2 * math.sin(t * 4 + j * 1.7))
				p:box(x + math.sin(t * 2.4 + j) * 0.06, -0.36 - j * 0.17, w, 0.085, 0, if j % 2 == 0 then MOON else VIOLET, 1, 0.026, "neon")
			end
		end
	end
	for i, p in { l, r } do
		for j = 0, 3 do
			local y = -0.3 - j * 0.29
			for m = -1, 1 do
				local x = m * 0.66 + math.sin(t * 0.8 + j * 1.4 + i) * 0.16
				p:petal(x - 0.3, y, 0.62 * k, 0.07, math.sin(t * 1.2 + m + j) * 6, if (j + m) % 2 == 0 then DEEP else VIOLET, 1, 0.014, "neon")
			end
		end
	end
end

-- an owl. One eye on every page, as big as the page
local function owl(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 6) % 1
	local lid = if (x > 0.3 and x < 0.33) or (x > 0.36 and x < 0.39) or x > 0.97 then 0.08 else 1
	local look = if x < 0.42 then 0 elseif x < 0.64 then 0.16 elseif x < 0.86 then -0.16 else 0
	local wide = 1 + (if x > 0.64 and x < 0.7 then 0.12 else 0)
	for i, p in { l, r } do
		local side = if i == 1 then 1 else -1 -- towards the beak
		local cx, cy = side * 0.1, 0.12
		-- the feathers of the face stand round it like rays
		local n = if p.low then 8 else 15
		for j = 0, n - 1 do
			local a = j / n * 360 + 6 * math.sin(t * 1.3 + j)
			local ca, sa = math.cos(math.rad(a)), math.sin(math.rad(a))
			local long = (0.34 + 0.1 * math.sin(j * 2.6) + 0.05 * math.sin(t * 3 + j * 0.8)) * k
			p:petal(cx + ca * 0.62, cy + sa * 0.66, long, 0.17, a, if j % 3 == 0 then SILVER elseif j % 3 == 1 then PLUM else DEEP, 1, 0.012)
		end
		p:oval(cx, cy, 1.3 * k, 1.36 * k, 0, BLACK, 1, 0.022)
		p:oval(cx, cy, 1.12 * wide * k, 1.16 * wide * lid * k, 0, VIOLET, 1, 0.034, "neon")
		p:oval(cx, cy, 0.9 * wide * k, 0.94 * wide * lid * k, 0, MOON, 1, 0.046, "neon")
		p:oval(cx + look, cy, 0.52 * k, 0.6 * lid * k, 0, BLACK, 1, 0.06)
		if lid == 1 then
			p:oval(cx + look - 0.12, cy + 0.16, 0.13, 0.13, 0, MOON, 1, 0.075, "neon")
		end
		-- half a beak on each page
		p:petal(side * 1.0, -0.2, 0.62 * k, 0.22, 270 - side * 6, SILVER, 1, 0.03)
		-- brows
		p:petal(side * 0.9, 0.7, 1.7 * k, 0.24, 90 + side * 62, BLACK, 1, 0.07)
	end
end

-- moths and a candle. They all know how it ends
local function moths(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	r:box(0.1, -0.98, 0.34, 0.76 * k, 0, SILVER, 1, 0.014)
	r:oval(0.1, -0.62, 0.42, 0.14, 0, MOON, k, 0.02)
	r:line(-0.5, -1.36, 0.7, -1.36, 0.1, PLUM, 1, 0.012)
	local dim = if math.sin(t * 1.1) > 0.82 then 0.5 else 1
	r:flame(0.1, -0.58, (1.1 + 0.1 * math.sin(t * 9)) * k * dim, t, VIOLET, MOON, MOON)
	for i = 1, if l.low then 4 else 8 do
		local go = (t / 5.2 + i * 0.117) % 1
		-- from the dark corner of the left page, over the gutter, round and round the light
		local x, y: number
		if go < 0.5 then
			local f = go / 0.5
			x = -0.9 + 3.3 * f
			y = -0.9 + 1.6 * f + math.sin(f * 9 + i * 2) * 0.32
		else
			local f = (go - 0.5) / 0.5
			local a = f * 13 + i
			local far = 0.8 * (1 - f) ^ 0.6 + 0.05
			x, y = 2.4 + math.cos(a) * far, -0.1 + math.sin(a) * far * 0.8
		end
		local p, px = l, x
		if x > 1.2 then
			p, px = r, x - 2.3
		end
		if math.abs(px) < 1 then
			local burnt = go > 0.94
			local beat = 0.35 + 0.65 * math.abs(math.sin(t * 13 + i * 2))
			local w = (0.5 + 0.08 * math.sin(i * 4)) * k
			local hue = if burnt then MOON elseif i % 3 == 0 then VIOLET else SILVER
			for side = -1, 1, 2 do
				p:petal(px, y + 0.03, w * beat + 0.06, w * 0.62, 90 - side * 58, hue, 1, 0.034, if hue == SILVER then nil else "neon")
				p:petal(px, y - 0.03, w * beat * 0.7 + 0.05, w * 0.44, 90 - side * 122, if burnt then MOON else DEEP, 1, 0.03, if burnt then "neon" else nil)
			end
			p:oval(px, y, 0.07, 0.24 * k, 0, BLACK, 1, 0.05)
		end
	end
end

-- what it earns, seen from the page side: small feathers in the corners
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	for i = 0, math.min(rank, 3) - 1 do
		local a = 14 + i * 30
		local turn = math.deg(math.atan2(-up * math.sin(math.rad(a)), -out * math.cos(math.rad(a))))
		p:petal(x, y, 0.56 - 0.07 * i, 0.15, turn, if i == 1 then VIOLET else SILVER, 1, 0.05, if i == 1 then "neon" else nil)
	end
end
-- one black feather: a vane, and the quill in it
local function feather(d: any, cf: CFrame, long: number, a: number, light: Color3)
	d:ball(cf, Vector3.new(long * 0.26, long, long * 0.05), BLACK, a, "smooth")
	d:ball(cf * CFrame.new(0, long * 0.02, -long * 0.022), Vector3.new(long * 0.05, long * 0.9, long * 0.04), light, a)
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	feather(d, at * CFrame.Angles(math.sin(t * 1.8 + i) * 0.6, t * 0.7 + i, 0.9 + math.sin(t * 1.4 + i) * 0.5), w * 1.1, a, if i % 2 == 0 then VIOLET else SILVER)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local grown, lit, wide, queen = rank >= 1, rank >= 2, rank >= 3, rank >= 4
	s:palette({
		black = "17141F", down = "221D30", vane = "3D3466", quill = if lit then "9E98C4" else "6E698C", silver = "A6A2C2", tarnish = "615D7C",
		violet = if queen then "A98FFF" elseif lit then "8E75FF" else "6450C4", moon = "A797F0", deep = "3A2C78", plum = "2B2145", dark = "0A0810",
		page = "2A2140", pageEdge = "120E1C", pageLine = "8E75FF",
	})
	s:grain({ black = "smooth", down = "smooth", vane = "smooth", silver = "metal" })
	local b = Binding.new(s, { w = 1.66, thick = 0.5, pw = 1.36, ph = 2.0, lean = 16, leaves = { 0.985, 0.9, -0.9, -0.985 } })
	local glow: any = { mat = "neon", shadow = false, line = false }
	local glow2: any = { mat = "neon", shadow = false, line = false, d = 2 }
	local two: any = { d = 2, shadow = false }
	local soft: any = { mat = "smooth" }
	local metal: any = { mat = "metal" }
	local metal2: any = { mat = "metal", d = 2, shadow = false }

	-- one feather of the body: root, tip, width
	local function plume(p: Binding.Pen, x0: number, y0: number, x1: number, y1: number, width: number, z: number, color: string, tip: boolean, o: any?)
		local dx, dy = x1 - x0, y1 - y0
		local n = width / 2 / math.max(0.01, math.sqrt(dx * dx + dy * dy))
		-- round at the root, a knife at the tip. The hind half of the vane is the wider one
		p:oval(x0 - dx * 0.06, y0 - dy * 0.06, x0 + dx * 0.74, y0 + dy * 0.74, width, z, 0.08, color, o or soft)
		local fx, fy = x0 + dx * 0.36, y0 + dy * 0.36
		p:corner({ fx, fy }, { x0 + dx * 1.1, y0 + dy * 1.1 }, { fx - dy * n, fy + dx * n }, z, 0.06, color, o or soft)
		p:corner({ fx, fy }, { x0 + dx * 1.1, y0 + dy * 1.1 }, { fx + dy * n, fy - dx * n }, z, 0.06, color, o or soft)
		if tip then
			p:bar(x0 + dx * 0.42, y0 + dy * 0.42, x0 + dx * 1.05, y0 + dy * 1.05, 0.032, z, 0.13, "violet", glow)
		else
			p:bar(x0, y0, x0 + dx * 0.98, y0 + dy * 0.98, 0.035, z, 0.12, "quill", two)
		end
	end

	b:both(function(p, side)
		local F = if side == 1 then "F" else "B"
		p:poly({ { 0.02, -1.12 }, { 1.5, -1.12 }, { 1.62, 0 }, { 1.5, 1.12 }, { 0.02, 1.12 } }, 0.02, 0.1, "dark")
		-- the back of the wing: down, row over row
		for row = 0, 3 do
			for i = 0, 3 do
				local x = 0.22 + i * 0.42 + (if row % 2 == 1 then 0.16 else 0)
				local y = 1.16 - row * 0.5
				p:oval(x, y, x + 0.26, y - 0.78, 0.42, 0.15 + 0.014 * (3 - row), 0.12, if (row + i) % 3 == 0 then "vane" elseif (row + i) % 3 == 1 then "down" else "black", if (row + i) % 2 == 0 then soft else { mat = "smooth", d = 2, shadow = false })
			end
		end
		-- the bone of the wing runs along the top and out
		p:vine({ { 0.0, 1.0, 0.16, 0.26 }, { 0.8, 1.36, 0.22, 0.32 }, { 1.66, 1.26, 0.18, 0.24 } }, 3, "black", soft)
		p:vine({ { 0.1, 1.12, 0.3, 0.1 }, { 0.8, 1.44, 0.36, 0.12 }, { 1.6, 1.36, 0.3, 0.08 } }, 2, "silver", metal2)
		p:spike(1.62, 1.28, 2.06, 1.86, 0.2, 0.12, "silver", metal, 0.1)
		-- a sickle moon, and a stone in it that is always looking away
		local x, y = 0.88, 0.1
		p:arc(x, y, 0.5, 40, 320, 7, 0.1, 0.32, 0.08, "silver", metal)
		p:arc(x + 0.13, y, 0.42, 60, 300, 6, 0.08, 0.31, 0.07, "tarnish", metal2)
		p:disc(x + 0.12, y, 0.5, 0.3, 0.06, "deep", glow)
		p:dome(x + 0.12, y, 0.38, 0.33, 0.12, "violet", glow)
		p:oval(x + 0.12, y - 0.16, x + 0.12, y + 0.16, 0.1, 0.45, 0.05, "dark", { shadow = false, line = false })
		if grown then
			for i = -1, 1 do
				p:spike(x + 0.48 + 0.1 * math.abs(i), y + i * 0.34, x + 0.94, y + i * 0.42, 0.13, 0.3, "silver", if i == 0 then metal else metal2, 0.07)
			end
		end

		-- ───── the long feathers. Three fans, one behind the other, and they can close over the page ─────
		for n = 1, 3 do
			local name = `Fan{F}{n}`
			s:bone(name, if n == 1 then p.bone else `Fan{F}{n - 1}`, if n == 1 then { side * 1.56, 0.9, 0.06 } else { side * 0.02, -0.5, 0.03 })
			local q = Binding.pen(s, name, side)
			local long = (if queen then 1.7 elseif wide then 1.5 elseif grown then 1.2 else 1.0) * (1 - 0.1 * (n - 1))
			for i = 0, 1 do
				local a = math.rad((if n == 1 then 34 elseif n == 2 then 2 else -30) - i * 15)
				plume(q, -0.1, -0.12 * i, math.cos(a) * long * (1 - 0.06 * i), -0.12 * i + math.sin(a) * long, 0.4, 0.02 * i, if (n + i) % 2 == 0 then "vane" else "black", lit, if n == 1 or i == 0 then soft else { mat = "smooth", shadow = false })
			end
		end
		if wide then
			-- a second pair of wings under the first
			s:bone("Low" .. F, p.bone, { side * 1.1, -0.92, 0.12 })
			local q = Binding.pen(s, "Low" .. F, side)
			for i = 0, if queen then 3 else 2 do
				local a = math.rad(-26 - i * 21)
				plume(q, 0, 0, math.cos(a) * (1.5 - 0.1 * i), math.sin(a) * (1.5 - 0.1 * i), 0.34, 0.02 * i, if i % 2 == 0 then "down" else "vane", queen, { mat = "smooth", shadow = false, d = if i < 2 then 1 else 2 })
			end
		end
	end)

	-- ───── spine: a slim body in black silk, a high collar of feathers, and the moon that is not there ─────
	s:cyl("Spine", 0.46, 2.3, { 0, 0, 0.12 }, "dark", soft)
	for i, y in { 0.8, 0.27, -0.27, -0.8 } do
		s:cyl("Spine", 0.54, 0.07, { 0, y, 0.12 }, "silver", if i % 2 == 1 then metal else metal2)
		s:ball("Spine", { 0.13, 0.2, 0.08 }, { 0, y - 0.02, 0.41 }, "violet", glow2)
	end
	local collar = Binding.pen(s, "Spine", 1)
	for i = -2, 2 do
		local a = math.rad(90 - i * 23)
		collar:oval(i * 0.08, 1.06, math.cos(a) * 0.9 + i * 0.04, 0.9 + math.sin(a) * 1.02, 0.3, 0.16 + 0.02 * math.abs(i), 0.08, if i % 2 == 0 then "vane" else "black", if math.abs(i) < 2 then soft else two)
	end
	s:bone("Moon", "Spine", { 0, 1.92, 0.0 })
	s:cyl("Moon", 0.86, 0.05, { 0, 0, 0.05 }, "moon", { rot = { 90, 0, 0 }, mat = "neon", shadow = false, line = false })
	s:cyl("Moon", 0.96, 0.05, { 0, 0, 0.09 }, "silver", { rot = { 90, 0, 0 }, mat = "metal" })
	s:bone("Shade", "Moon", { 0.1, 0.05, 0.0 })
	s:cyl("Shade", 0.84, 0.05, { 0, 0, 0 }, "dark", { rot = { 90, 0, 0 }, shadow = false, line = false })
	if queen then
		-- horns of the old moon hold the new one
		for k = -1, 1, 2 do
			local q = Binding.pen(s, "Moon", k)
			q:vine({ { 0.1, -0.62, 0.08, 0.16 }, { 0.66, -0.3, 0.08, 0.17 }, { 0.78, 0.36, 0.06, 0.12 }, { 0.42, 0.92, 0.02, 0.03 } }, 4, "silver", metal)
		end
	end
	-- a tail of three feathers
	for i = -1, 1 do
		local tail = s:chain(`Tail{i + 2}`, "Spine", 2, { i * 0.12, -1.06, 0.14 - 0.03 * math.abs(i) }, { i * 0.1, -0.34, 0 })
		local q = Binding.pen(s, tail[1], 1)
		q:oval(0, 0.1, i * 0.12, -0.5, 0.26, 0, 0.09, "black", soft)
		plume(Binding.pen(s, tail[2], 1), 0, 0, i * 0.34, if i == 0 then -1.0 else -0.8, 0.3, 0, if i == 0 then "vane" else "down", lit)
		s:sway(tail, { stiff = 26, damp = 3.4, wind = 9 })
	end

	-- ───── animation ─────
	-- spark: x heat, y ring (0 to 1), z what is thrown: 1 feathers, 2 the great wings. 9 it falls together out of feathers
	-- f, r: how far each wing is folded over its own page (0 spread, 1 across it). shade: how much of the moon is covered
	local function wing(o: any, f: number, r: number, shade: number, low: number?): any
		for k, F in { "F", "B" } do
			local side = if k == 1 then 1 else -1
			local a = if k == 1 then f else r
			-- it comes round the edge of the page first, and then it lies down on it
			o[`Fan{F}1`] = { 0, side * (if a > 0 then a * 158 else a * 40), side * -26 * math.max(a, 0), x = side * -0.08 * math.max(a, 0), z = -0.4 * math.max(a, 0) }
			o[`Fan{F}2`] = { 0, side * (if a > 0 then a * 5 else a * 14), side * (if a > 0 then a * 8 else a * -16) }
			o[`Fan{F}3`] = { 0, side * (if a > 0 then a * 5 else a * 12), side * (if a > 0 then a * 10 else a * -18) }
			if wide then
				o["Low" .. F] = { 0, side * (low or 0) * 40, side * (low or 0) * -20 }
			end
		end
		o.Moon = b:mid(o.open)
		o.Shade = { 0, 0, 0, x = 0.86 * (1 - shade), y = 0.16 * (1 - shade), z = 0 }
		return o
	end
	local function alive(more: { { any } }, much: number): { { any } }
		for k, F in { "F", "B" } do
			local side = if k == 1 then 1 else -1
			for n = 1, 3 do
				table.insert(more, { `Fan{F}{n}`, "ry", side * much * (1.4 + n), 3, 0.1 - n * 0.13 })
				table.insert(more, { `Fan{F}{n}`, "rz", side * much * (0.8 + 0.7 * n), 3, 0.3 - n * 0.12 })
			end
			if wide then
				table.insert(more, { "Low" .. F, "ry", side * much * 4, 3, 0.55 })
				table.insert(more, { "Low" .. F, "rz", side * much * 3, 1.5, 0.2 })
			end
		end
		return more
	end
	b:film("idle", { length = 6, loop = true, cues = { { 1.5, "rustle" }, { 3.4, "rustle" } }, waves = b:flutter(2.0, 1.5, alive({ { "Book", "y", 0.12, 3 }, { "Book", "ry", 3, 6, 0.1 }, { "Book", "rz", 1.4, 3, 0.3 } }, 1.2)) }, Ink.turning(b, 6, {
		{ 0, wing({ open = 1, pitch = 11, spark = { 0, 0, 0 } }, 0, 0, 0.94) }, { 1.2, wing({ open = 1.02, pitch = 12, spark = { 0, 0, 0 } }, -0.2, -0.2, 0.82), e = "smooth" },
		-- somebody is looking. Not this page
		{ 1.62, wing({ open = 1, pitch = 11, yaw = -6, spark = { 0.2, 0, 0 } }, 1.0, -0.1, 0.9), e = "out" }, { 2.3, wing({ open = 1, pitch = 11, yaw = -7 }, 1.0, -0.1, 0.9) },
		-- is he still there?
		{ 2.6, wing({ open = 1, pitch = 11, yaw = -4 }, 0.72, -0.1, 0.7), e = "smooth" }, { 3.0, wing({ open = 1, pitch = 11, yaw = -4 }, 0.72, -0.1, 0.7) }, { 3.2, wing({ open = 1, pitch = 11, yaw = -8 }, 1.04, -0.1, 0.9), e = "in" }, { 3.5, wing({ open = 1, pitch = 11, yaw = -6 }, 1.0, -0.1, 0.9) },
		{ 4.1, wing({ open = 1.05, pitch = 9, yaw = 0, spark = { 0.3, 0, 0 } }, -0.5, -0.5, 0.6, -0.4), e = "back" }, { 6, wing({ open = 1, pitch = 11, spark = { 0, 0, 0 } }, 0, 0, 0.94), e = "smooth" },
	}, { { 0.3, 1, 0.8 }, { 4.5, 1, 0.8 } }))
	-- shut it is a bird asleep, head under its wing
	b:film("rest", { length = 4.5, loop = true, waves = alive({ { "Book", "y", 0.08, 4.5 }, { "Book", "ry", 7, 4.5 } }, 0.5) }, {
		{ 0, wing({ open = 0, spark = { 0, 0, 0 } }, 0.42, 0.42, 1, 0.5) }, { 2.2, wing({ open = 0, spark = { 0, 0, 0 } }, 0.5, 0.5, 0.9, 0.6), e = "smooth" }, { 2.6, wing({ open = 0, spark = { 0.3, 0, 0 } }, 0.2, 0.34, 0.6, 0.2), e = "out" }, { 3.0, wing({ open = 0, spark = { 0.1, 0, 0 } }, 0.48, 0.46, 0.8, 0.5), e = "smooth" }, { 4.5, wing({ open = 0, spark = { 0, 0, 0 } }, 0.42, 0.42, 1, 0.5), e = "smooth" },
	})
	-- feathers fall upwards out of the ground, and a bird is what they fall into
	b:film("appear", { length = 1.35, fade = 0, waves = alive({}, 2) }, {
		{ 0, wing({ open = 0, y = 4.2, yaw = -160, roll = 20, spark = { 1.4, 0, 9 } }, 0.7, 0.7, 1, 0.8) }, { 0.55, wing({ open = 0, y = 0.7, yaw = -30, roll = -6, spark = { 2, 0.6, 9 } }, -0.4, -0.4, 0.8, -0.4), e = "smooth" }, { 0.78, wing({ open = 0, y = 0.0, yaw = 0, roll = 0, spark = { 2.4, 1, 9 } }, 0.6, 0.6, 0.5, 0.6), e = "smooth" },
		{ 1.02, wing({ open = 1.32, y = 0.18, pitch = 2, spark = { 2.6, 0.1, 0 } }, -1, -1, 0, -1), e = "back" }, { 1.35, wing({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0, 0, 0.94), e = "smooth" },
	})
	-- one beat of the wings
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, wing({ open = 1, pitch = 11 }, 0, 0, 0.94) }, { 0.1, wing({ open = 1.2, pitch = 19, y = 0.1, z = 0.14, spark = { 0.5, 0, 0 } }, -1, -1, 0.7, -0.8), e = "out" }, { 0.18, wing({ open = 0.8, pitch = -4, z = -0.3, spark = { 1.5, 0.05, 0 } }, 0.7, 0.7, 0.4, 0.6), e = "in" }, { 0.28, wing({ open = 1.06, pitch = 6, z = -0.12, spark = { 0.9, 0.4, 0 } }, 0.1, 0.1, 0.7), e = "out" }, { 0.42, wing({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0, 0, 0.94), e = "smooth" },
	})
	-- it turns once round itself, and every feather that lets go is a knife
	b:film("skill1", { length = 1, hit = 0.42, fade = 0.05, waves = alive({}, 2) }, {
		{ 0, wing({ open = 1, pitch = 11 }, 0, 0, 0.94) }, { 0.2, wing({ open = 0.7, pitch = 16, yaw = 40, y = 0.2, z = 0.3, spark = { 1.2, 0, 1 } }, 0.9, 0.9, 0.6, 0.8), e = "out" }, { 0.4, wing({ open = 1.38, pitch = -8, yaw = -20, z = -0.36, spark = { 2.4, 0.06, 1 } }, -1.2, -1.2, 0.1, -1), e = "in" }, { 0.7, wing({ open = 1.3, pitch = -4, yaw = -6, z = -0.3, spark = { 1.8, 0.7, 1 } }, -0.8, -0.8, 0.3, -0.7) }, { 1, wing({ open = 1, pitch = 11, spark = { 0, 1, 1 } }, 0, 0, 0.94), e = "smooth" },
	})
	-- it lifts, and closes its arms around somebody
	b:film("skill2", { length = 1.4, hit = 0.45, fade = 0.06, waves = alive({}, 2) }, {
		{ 0, wing({ open = 1, pitch = 11 }, 0, 0, 0.94) }, { 0.28, wing({ open = 1.36, pitch = 22, y = 0.6, z = 0.3, spark = { 1.4, 0, 2 } }, -1.4, -1.4, 0.3, -1), e = "out" }, { 0.45, wing({ open = 0.62, pitch = -16, y = 0.1, z = -0.5, spark = { 2.6, 0.3, 2 } }, 1.0, 1.0, 0, 1), e = "in" }, { 0.75, wing({ open = 0.7, pitch = -10, y = 0.06, z = -0.42, spark = { 2, 0.6, 2 } }, 0.94, 0.94, 0.2, 0.9) }, { 1.0, wing({ open = 1.16, pitch = 6, spark = { 0.8, 1, 2 } }, -0.7, -0.7, 0.6, -0.6), e = "back" }, { 1.4, wing({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0, 0, 0.94), e = "smooth" },
	})
	-- it goes quite dark, and then the moon it has been hiding comes out
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.5, waves = alive({}, 2.2) }, {
		{ 0, wing({ open = 1, pitch = 11 }, 0, 0, 0.94) }, { 0.22, wing({ open = 1.2, pitch = 14, y = 0.12, spark = { 0.6, 0, 0 } }, -0.9, -0.9, 0.7, -0.8), e = "out" }, { 0.5, wing({ open = 0, y = -0.1, pitch = 0, spark = { 1.2, 0, 0 } }, 0.6, 0.6, 1, 0.8), e = "in" },
		{ 0.8, wing({ open = 0, y = -0.04, yaw = 8, spark = { 1.6, 0, 0 } }, 0.66, 0.66, 1, 0.9), e = "smooth" }, { 0.96, wing({ open = 0.04, y = 0.1, yaw = -8, spark = { 2, 0, 0 } }, 0.3, 0.3, 0.8, 0.4), e = "out" }, { 1.12, wing({ open = 0, y = 0.16, yaw = 6, spark = { 2.3, 0, 0 } }, 0.66, 0.66, 0.7, 0.9), e = "in" },
		{ 1.34, wing({ open = 0, y = 0.4, yaw = 0, z = 0.2, spark = { 2.8, 0, 0 } }, 0.74, 0.74, 0.4, 1), e = "smooth" }, { 1.5, wing({ open = 1.42, y = 0.66, z = -0.3, pitch = -10, spark = { 3.6, 0.05, 0 } }, -1.6, -1.6, -0.1, -1.3), e = "back" }, { 1.95, wing({ open = 1.3, y = 0.6, pitch = -4, spark = { 3.2, 0.6, 0 } }, -1.1, -1.1, 0, -1) }, { 2.5, wing({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0, 0, 0.94), e = "smooth" },
	})
	b:film("open", { length = 2.5, hold = true, fade = 0.1, waves = alive({}, 2) }, {
		{ 0, wing({ open = 1, pitch = 11 }, 0, 0, 0.94) }, { 0.3, wing({ open = 0.14, y = -0.36, pitch = 12, spark = { 0.9, 0, 0 } }, 0.8, 0.8, 1, 0.9), e = "in" }, { 0.64, wing({ open = 0.2, y = -0.3, spark = { 1.8, 0, 0 } }, 0.86, 0.86, 0.7, 1), e = "smooth" },
		{ 0.94, wing({ open = 1.4, y = 1.0, pitch = -8, spark = { 3, 0.1, 0 } }, -1.5, -1.5, 0, -1.2), e = "back" }, { 1.5, wing({ open = 1.26, y = 1.1, pitch = -2, spark = { 2.8, 0.8, 0 } }, -0.8, -0.8, 0, -0.7), e = "smooth" }, { 2.5, wing({ open = 1.34, y = 1.2, pitch = -4, spark = { 3, 1, 0 } }, -1.1, -1.1, 0, -1), e = "smooth" },
	})
	b:film("close", { length = 0.7, hold = true, fade = 0.05 }, {
		{ 0, wing({ open = 1, pitch = 11 }, 0, 0, 0.94) }, { 0.18, wing({ open = 1.18, y = 0.12, pitch = 14 }, -0.8, -0.8, 0.8, -0.6), e = "out" }, { 0.4, wing({ open = 0, y = -0.05, pitch = 0, spark = { 1, 0, 0 } }, 0.7, 0.7, 1, 0.8), e = "in" }, { 0.7, wing({ open = 0 }, 0.42, 0.42, 1, 0.5), e = "smooth" },
	})

	-- ───── aura: feathers that take their time ─────
	s:aura(function(d, t, c)
		local heat, ring, throw = Binding.drive(c)
		Ink.show(b, d, t, c, { owl, tide, moths }, { rank = rank, corner = corner, sign = sign, hot = heat, shine = PLUM })
		local power, open = c.power, Binding.ajar(c)
		local spine = c.bone("Spine")
		local hot = math.min(heat, 3)
		local coming = throw > 8
		for i = 1, if d.low then 4 else 8 + 2 * rank do
			-- they fall like leaves: a swing, a stop, a swing the other way
			local x = (t * (0.11 + 0.05 * hot) + i * 0.131) % 1
			local swing = math.sin(x * 11 + i * 2)
			local a = i * 2.4 + t * (0.1 + 0.5 * hot)
			local r = 1.7 + 0.9 * Ease.rand(i * 3.3) + (if heat > 1.9 and throw < 0.5 and ring > 0.02 and ring < 0.98 then 3.4 * Ease.outCubic(ring) else 0)
			local y = 2.3 - 4.2 * x
			if coming then
				r, y = r * (0.3 + 1.6 * (1 - ring)), -2.6 + 3.4 * ring * (0.6 + 0.4 * Ease.rand(i))
			end
			-- not in front of the pages
			local z = math.sin(a) * r * 0.7
			if z < 0 and not coming then
				z *= 0.2
				r += 0.8
			end
			local at = spine * CFrame.new(math.cos(a) * r + swing * 0.34, y - 0.1 * math.abs(swing), z)
			feather(d, at * CFrame.Angles(0.5 + 0.3 * swing, a, 1.2 * swing + 0.5), 0.5 + 0.22 * Ease.rand(i * 7), math.sin(x * math.pi) ^ 0.4 * power, if i % 3 == 0 then VIOLET else SILVER)
		end
		-- a thin ring of light round the moon, wider the more of it can be seen
		local mooncf = c.bone("Moon")
		local free = math.clamp((c.bone("Shade").Position - mooncf.Position).Magnitude / 0.9, 0, 1)
		d:ring(mooncf * CFrame.Angles(math.pi / 2, 0, 0), 0.62 + 0.1 * free + 0.03 * math.sin(t * 2), 0.05 + 0.05 * free, if free > 0.5 then MOON else VIOLET, (0.5 + 0.5 * free) * power)
		if free > 0.4 then
			Binding.rays(d, mooncf * CFrame.new(0, 0, 0.14), 0.6, 1.3 + free, 9, 0.07, MOON, 0.7 * (free - 0.3) * power, t * 0.4)
		end
		if open < 0.3 and heat > 0.7 then
			for i = 1, if d.low then 2 else 6 do
				local a = i * 1.05 + 0.4
				local long = (0.5 + 0.5 * Ease.rand(i * 4.1 + math.floor(t * 9))) * hot * 0.7
				local mid = spine * CFrame.new(0, math.sin(a) * 0.9, -0.86 + math.cos(a) * 0.86)
				d:beam(mid.Position, (mid * CFrame.new(0, math.sin(a) * long, math.cos(a) * long)).Position, 0.1, if i % 2 == 0 then MOON else VIOLET, power)
			end
		end
		if throw > 0.6 and throw < 1.4 and ring > 0.02 and ring < 0.98 then
			-- knives, points first
			local many = if d.low then 6 else 16
			for i = 0, many - 1 do
				local f = math.clamp(ring * 1.7 - (i % 4) * 0.12, 0, 1)
				if f > 0 and f < 1 then
					local a = i / many * 2 * math.pi
					local far = 0.5 + 1.5 * f
					local at = spine * CFrame.new(math.cos(a) * far, 0.1 + math.sin(a) * far * 0.8, -0.6 - f * 6.2) * CFrame.Angles(-math.pi / 2, 0, 0)
					feather(d, at, 0.9, power, VIOLET)
				end
			end
		elseif throw > 1.6 and throw < 2.4 and ring > 0.01 and ring < 0.98 then
			-- two wings as high as a house close in front of it
			local shut = Ease.inCubic(math.clamp(ring / 0.32, 0, 1))
			local fade = 1 - math.clamp((ring - 0.6) / 0.38, 0, 1)
			for side = -1, 1, 2 do
				local arm = spine * CFrame.new(side * 2.7, 0.4, -1.6) * CFrame.Angles(0, side * (0.7 - 1.75 * shut), 0)
				local n = if d.low then 4 else 7
				for i = 0, n - 1 do
					local f = i / (n - 1)
					local a = math.rad(72 - f * 120)
					local long = 3.4 - 1.0 * f
					local at = arm * CFrame.new(-side * math.cos(a) * long * 0.5, 0.5 + math.sin(a) * long * 0.5, 0.05 * i) * CFrame.Angles(0, 0, side * (math.pi / 2 - a))
					d:ball(at, Vector3.new(0.72, long, 0.1), if i % 2 == 0 then BLACK else PLUM, 0.96 * fade * power, "smooth")
					d:ball(at * CFrame.new(0, 0, -0.07), Vector3.new(0.08, long * 0.94, 0.06), if i % 2 == 0 then VIOLET else SILVER, fade * power)
				end
			end
		end
		if heat > 1.9 and throw < 0.5 then
			-- the moon it took down, and the wings it took it with
			local k = Ease.outCubic(math.clamp((heat - 1.9) / 1.1, 0, 1))
			local back = spine * CFrame.new(0, 1.0, 2.4)
			d:disc(back * CFrame.Angles(math.pi / 2, 0, 0), 2.6 * k, MOON, 0.9 * power)
			d:disc(back * CFrame.new(0, 0, 0.1) * CFrame.Angles(math.pi / 2, 0, 0), 2.86 * k, VIOLET, 0.8 * power)
			for side = -1, 1, 2 do
				local n = if d.low then 4 else 8
				for i = 0, n - 1 do
					local f = i / (n - 1)
					local a = math.rad(76 - f * 118 + 5 * math.sin(t * 3 - f * 2)) * (0.4 + 0.6 * k)
					local long = (4.6 - 1.7 * f) * k
					local at = spine * CFrame.new(side * (0.5 + math.cos(a) * long * 0.5), 0.3 + math.sin(a) * long * 0.5, 1.7 + 0.05 * i) * CFrame.Angles(0, 0, -side * (math.pi / 2 - a))
					d:ball(at, Vector3.new(0.8, long, 0.1), if i % 2 == 0 then BLACK else PLUM, power, "smooth")
					d:ball(at * CFrame.new(0, 0, -0.08), Vector3.new(0.08, long * 0.94, 0.06), if i % 2 == 0 then VIOLET else SILVER, power)
				end
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), if throw > 0.5 then 0 else ring, 2.6 + hot * 0.3, VIOLET, MOON)
		Binding.glow(d, c, VIOLET, heat + 0.2, power * (0.94 + 0.06 * math.sin(t * 2)))
	end)
end
