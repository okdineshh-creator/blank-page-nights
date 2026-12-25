--!strict
-- Thousand Folds: one sheet of paper folded into a book. White outside, red inside, held with a gold seal.
-- Habit: it gets bored of being a book. Every few seconds it is a star, then a crane, then a book again.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Sketch = require(script.Parent.Shared.Sketch)
local Ease = Kit.Ease

local WHITE, RED, GOLD = Color3.fromHex("FFF6E2"), Color3.fromHex("E8415C"), Color3.fromHex("FFCB52")
local PALE, LEAF = Color3.fromHex("EFE5D2"), Color3.fromHex("F0B23C")

local INK, LINE = Color3.fromHex("A4314C"), Color3.fromHex("BF7F64")
local STEEL, GLOW = Color3.fromHex("CBB9A6"), Color3.fromHex("7A1E2C")

-- ───── what the pages show ─────
-- one sheet, eight corners: a square, a dagger, a bird, a star
local FOLDS: { { { number } } } = {
	{ { -0.66, -0.66 }, { 0, -0.66 }, { 0.66, -0.66 }, { 0.66, 0 }, { 0.66, 0.66 }, { 0, 0.66 }, { -0.66, 0.66 }, { -0.66, 0 } },
	{ { -0.13, -0.5 }, { 0, -0.96 }, { 0.13, -0.5 }, { 0.54, -0.42 }, { 0.17, -0.26 }, { 0, 0.98 }, { -0.17, -0.26 }, { -0.54, -0.42 } },
	{ { -0.22, -0.3 }, { 0, -0.86 }, { 0.22, -0.3 }, { 0.96, 0.46 }, { 0.26, 0.16 }, { 0, 0.52 }, { -0.26, 0.16 }, { -0.96, 0.46 } },
	{ { -0.2, -0.2 }, { 0, -0.96 }, { 0.2, -0.2 }, { 0.94, 0 }, { 0.2, 0.2 }, { 0, 0.96 }, { -0.2, 0.2 }, { -0.94, 0 } },
}
-- 1: the sheet folds itself into one thing after another. On the other page a crane, every feather a blade
local function folding(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = t / 1.3
	local n = math.floor(x)
	local f = math.clamp((x - n) * 2.6, 0, 1)
	f = f * f * (3 - 2 * f)
	local a, z = FOLDS[n % 4 + 1], FOLDS[(n + 1) % 4 + 1]
	local fat = 1 - 0.24 * math.sin(f * math.pi)
	local now = {}
	for i = 1, 9 do
		local p, q = a[(i - 1) % 8 + 1], z[(i - 1) % 8 + 1]
		now[i] = { (p[1] + (q[1] - p[1]) * f) * fat, (p[2] + (q[2] - p[2]) * f) * fat }
	end
	for i = 1, 4 do
		l:trace({ now[i], now[i + 4] }, 0.05, LINE, k, 1, 0.006 + i * 0.001)
	end
	l:trace(now, 0.12, INK, k, 1, 0.014)
	l:trace(now, 0.045, if n % 2 == 0 then GOLD else RED, k, 1, 0.034, "neon")
	local run = (t * 0.8) % 1.3
	l:part(now, run - 0.2, run, 0.09, GOLD, k, 0.044, "neon")

	local beat = math.sin(t * 3.4)
	local y = -0.1 + beat * 0.08
	for i = 0, 4 do
		r:petal(-0.04 + i * 0.03, y - 0.1, (1.16 - i * 0.12) * k, 0.17, 158 - i * 13 + beat * (26 - i * 3), if i % 2 == 0 then STEEL else INK, 1, 0.012 + i * 0.003)
		r:petal(0.06 + i * 0.03, y - 0.1, (1.1 - i * 0.12) * k, 0.17, 30 + i * 13 - beat * (26 - i * 3), if i % 2 == 0 then RED else INK, 1, 0.012 + i * 0.003)
	end
	r:petal(0.02, y - 0.5, 0.86 * k, 0.24, 90, STEEL, 1, 0.034)
	r:trace({ { 0.02, y + 0.2 }, { 0.1, y + 0.52 }, { -0.04, y + 0.76 } }, 0.09, STEEL, k, 1, 0.036)
	r:petal(-0.02, y + 0.78, 0.36 * k, 0.1, 204, GOLD, 1, 0.044)
	for i = -1, 1 do
		r:petal(0.02, y - 0.42, 0.56 * k, 0.1, -90 + i * 17 + beat * 5, INK, 1, 0.03)
	end
end
-- 2: a fan of blades opens and shuts, three folded guards stand watch
local function guards(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local open = 0.5 + 0.5 * math.sin(t * 1.7)
	for i = -3, 3 do
		local a = 90 + i * (5 + 19 * open)
		local c, n = Sketch.way(a)
		l:petal(0, -0.72, 1.62 * k, 0.24, a, if i % 2 == 0 then RED else INK, 1, 0.012 + 0.003 * (i + 3))
		l:line(c * 0.3, -0.72 + n * 0.3, c * 1.4 * k, -0.72 + n * 1.4 * k, 0.035, GOLD, 1, 0.044, "neon")
	end
	l:petal(0, -0.7, 0.4 * k, 0.16, -90, STEEL, 1, 0.05)
	l:box(0, -0.72, 0.2 * k, 0.2 * k, 45, STEEL, 1, 0.056)
	r:line(-0.95 * k, -1.0, 0.95 * k, -1.0, 0.08, LINE)
	for i = -1, 1 do
		local breath = math.sin(t * 2 + i * 1.4) * 0.02
		local x, y = i * 0.62, if i == 0 then 0.12 else -0.06
		local color = if i == 0 then RED else INK
		r:petal(x, -1.0, (1.3 + y + breath) * k, 0.62, 90, color, 1, 0.01)
		r:line(x, -0.94, x, 0.02 + y, 0.035, LINE, k, 0.024)
		r:box(x, 0.3 + y + breath, 0.3 * k, 0.3 * k, 45, STEEL, 1, 0.028)
		r:line(x - 0.1, 0.29 + y + breath, x + 0.1, 0.29 + y + breath, 0.05, GOLD, k * (0.7 + 0.3 * math.sin(t * 3 + i)), 0.044, "neon")
		local sx = x + 0.25
		r:line(sx, -1.0, sx, 0.62 + y + breath, 0.05, LINE, k, 0.032)
		r:petal(sx, 0.56 + y + breath, 0.4 * k, 0.14, 90, STEEL, 1, 0.038)
	end
end

-- what it earns, seen from the page side: corners from level 5, small things that rise from level 10
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	-- the corner is folded over
	local color = if rank >= 4 then GOLD else RED
	p:line(x, y - up * 0.56, x - out * 0.56, y, 0.12, INK)
	p:line(x, y - up * 0.3, x - out * 0.3, y, 0.24, color, 1, 0.004)
	p:oval(x - out * 0.03, y - up * 0.03, 0.22, 0.22, 0, color, 1, 0.006)
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	-- paper stars
	local cf = at * CFrame.Angles(0, math.sin(t * 2 + i) * 0.7, t * 0.9 + i)
	local color = if i % 2 == 0 then GOLD else RED
	d:ball(cf, Vector3.new(w * 1.15, w * 0.32, 0.06), color, a)
	d:ball(cf, Vector3.new(w * 0.32, w * 1.15, 0.06), color, a)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local gilded = rank >= 4
	s:palette({
		paper = "CFC4B0", paperShade = "A99C86", crease = "8A7C66", lining = if gilded then "F6B93B" else "CE3650", liningDeep = if gilded then "C98A1E" else "98203A", gold = "E5A733", goldPale = "FFE6A2", seal = "F2B83F", eye = "2A1B22",
		page = "2A1016", pageEdge = "8A4240", pageLine = "93604A", ink = "7E2238",
	})
	local b = Binding.new(s, { w = 1.5, thick = 0.5, pw = 1.34, ph = 1.94, lean = 16, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 4 })

	-- a flap: red on the side that looks at the reader, white on the other. Folded away it shows its red side
	local function flap(bone: string, a: { number }, c: { number }, tip: { number }, detail: number, glow: boolean?)
		s:tri(bone, { a[1], a[2], 0.015 }, { c[1], c[2], 0.015 }, { tip[1], tip[2], 0.015 }, 0.03, "paper", { d = detail })
		s:tri(bone, { a[1], a[2], -0.017 }, { c[1], c[2], -0.017 }, { tip[1], tip[2], -0.017 }, 0.034, "lining", { d = detail, shadow = false })
		if rank >= 1 then
			-- gold along both free edges
			for _, q in { a, c } do
				local dx, dy = tip[1] - q[1], tip[2] - q[2]
				local n = math.sqrt(dx * dx + dy * dy)
				s:box(bone, { n, 0.055, 0.09 }, { (q[1] + tip[1]) / 2, (q[2] + tip[2]) / 2, 0 }, "gold", { rot = { 0, 0, math.deg(math.atan2(dy, dx)) }, shadow = false, d = if glow then 1 else 2 })
			end
		end
	end
	b:both(function(p, side)
		local letter = if side == 1 then "F" else "B"
		p:plate(0.04, -1.06, 1.5, 1.06, 0.06, 0.11, "paper")
		p:plate(0.0, -1.06, 0.12, 1.06, 0.08, 0.13, "lining")
		p:bar(0.12, -1.04, 1.48, 1.04, 0.025, 0.12, 0.012, "crease", { d = 3, shadow = false, line = false })
		p:bar(0.12, 1.04, 1.48, -1.04, 0.025, 0.12, 0.012, "crease", { d = 3, shadow = false, line = false })
		-- three big flaps on the edges and two points on the corners
		s:bone("Up" .. letter, p.bone, { side * 0.8, 1.06, 0.1 })
		flap("Up" .. letter, { -0.7, 0 }, { 0.7, 0 }, { 0, 0.92 }, 1, true)
		s:bone("Down" .. letter, p.bone, { side * 0.8, -1.06, 0.1 })
		flap("Down" .. letter, { -0.7, 0 }, { 0.7, 0 }, { 0, -0.92 }, 1, true)
		for k, up in { 1, -1 } do
			for _, q in { { 0, 0.52 }, { -0.24, 0.24 }, { 0.24, 0.24 } } do
				s:cyl((if k == 1 then "Up" else "Down") .. letter, 0.12, 0.02, { q[1], up * q[2], -0.036 }, if q[1] == 0 then "gold" else "paper", { rot = { 90, 0, 0 }, d = 2, shadow = false, line = false })
			end
		end
		s:bone("Side" .. letter, p.bone, { side * 1.5, 0, 0.1 })
		flap("Side" .. letter, { 0, -1.04 }, { 0, 1.04 }, { side * 1.06, 0 }, 1, true)
		for k, up in { 1, -1 } do
			local bone = (if k == 1 then "High" else "Low") .. letter
			s:bone(bone, p.bone, { side * 1.4, up * 0.96, 0.03 })
			flap(bone, { side * -0.36, up * 0.1 }, { side * 0.1, up * -0.36 }, { side * 0.74, up * 0.74 }, 2)
		end
		-- gold seal where the flaps meet, with a crane pressed into it
		p:disc(0.8, 0, 0.62, 0.24, 0.07, "seal", { mat = "metal" })
		p:disc(0.8, 0, 0.5, 0.265, 0.06, if gilded then "paper" else "liningDeep", { d = 2, shadow = false })
		p:tri({ 0.6, 0.12 }, { 0.8, -0.02 }, { 0.92, 0.18 }, 0.3, 0.03, "goldPale", { mat = "metal", d = 2, shadow = false })
		p:tri({ 0.74, 0.0 }, { 0.92, 0.02 }, { 0.8, -0.18 }, 0.3, 0.03, "goldPale", { mat = "metal", d = 2, shadow = false })
		p:bar(0.88, 0.0, 1.0, 0.14, 0.035, 0.3, 0.03, "goldPale", { mat = "metal", d = 2, shadow = false })
		if rank >= 3 then
			-- long wings behind the book, always spread
			s:bone("Wing" .. letter, p.bone, { side * 0.5, 0.5, 0.0 })
			local w = "Wing" .. letter
			s:tri(w, { 0, 0.34, 0 }, { 0, -0.5, 0 }, { side * 2.2, 1.0, 0.1 }, 0.04, "paper")
			s:tri(w, { 0, -0.2, 0.03 }, { 0, -1.0, 0.03 }, { side * 2.1, 0.12, 0.12 }, 0.04, "paperShade", { d = 2 })
			s:tri(w, { 0, 0.3, -0.03 }, { 0, -0.3, -0.03 }, { side * 1.7, 0.72, 0.05 }, 0.03, "lining", { d = 2, shadow = false })
		end
	end)

	-- spine with the crane's neck folded against it
	s:box("Spine", { 0.52, 2.04, 0.1 }, { 0, 0, 0.05 }, "lining")
	s:box("Spine", { 0.44, 2.04, 0.09 }, { 0, 0, 0.12 }, "paper", { d = 2 })
	s:bone("Neck", "Spine", { 0, 0.98, 0.14 })
	s:tri("Neck", { -0.24, 0, 0.02 }, { 0.24, 0, 0.02 }, { 0, 1.5, 0.02 }, 0.07, "paper")
	s:tri("Neck", { -0.15, 0, -0.035 }, { 0.15, 0, -0.035 }, { 0, 1.2, -0.035 }, 0.03, "lining", { d = 2, shadow = false })
	s:bone("Head", "Neck", { 0, 1.32, 0.02 })
	s:tri("Head", { -0.12, -0.04, 0 }, { 0.12, -0.04, 0 }, { 0, 0.52, 0 }, 0.08, "paper")
	s:tri("Head", { -0.05, 0.24, 0.0 }, { 0.05, 0.24, 0.0 }, { 0, 0.6, 0.0 }, 0.1, "gold", { mat = "metal", d = 2 })
	for _, side in { 1, -1 } do
		s:ball("Head", { 0.04, 0.09, 0.05 }, { side * 0.07, 0.1, -0.02 }, "eye", { d = 2, shadow = false, line = false })
	end

	-- a paper spring for a bookmark
	local spring = s:chain("Spring", "Spine", 7, { 0, -1.02, 0.02 }, { 0, -0.17, 0 })
	for i, bone in spring do
		local turn = if i % 2 == 0 then 44 else -44
		s:box(bone, { 0.34 - i * 0.02, 0.24, 0.035 }, { 0, -0.085, 0 }, if i % 2 == 0 then "paper" else "lining", { rot = { turn, 0, 0 }, shadow = false, d = if i < 5 then 1 else 2 })
	end
	s:sway(spring, { stiff = 40, damp = 3.4, lift = 60, wind = 9 })

	-- ───── animation ─────
	-- spark: x paper magic, y ring (0 to 1), z cranes that fly
	-- how far each flap is out: 0 folded onto the cover, 1 unfolded
	local BOOK = { up = 0, down = 0, side = 0, high = 0, low = 0, neck = 0 }
	local STAR = { up = 1, down = 1, side = 1, high = 1, low = 1, neck = 0 }
	local CRANE = { up = 0, down = 0, side = 1, high = 1, low = 0, neck = 1 }
	local CROWN = { up = 1, down = 0, side = 0.6, high = 1, low = 0, neck = 0 }
	local function fold(o: any, shape: { [string]: number }, beat: number?): any
		for _, letter in { "F", "B" } do
			local side = if letter == "F" then 1 else -1
			o["Up" .. letter] = { (1 - shape.up) * 177 + (beat or 0), 0, 0 }
			o["Down" .. letter] = { (1 - shape.down) * -177 - (beat or 0), 0, 0 }
			o["Side" .. letter] = { 0, side * ((1 - shape.side) * -174 - (beat or 0)), 0 }
			o["High" .. letter] = { 0, 0, (1 - shape.high) * 180 * side, z = (1 - shape.high) * -0.1 }
			o["Low" .. letter] = { 0, 0, (1 - shape.low) * -180 * side, z = (1 - shape.low) * -0.1 }
		end
		o.Neck = { (1 - shape.neck) * 174 - shape.neck * 16, 0, 0 }
		o.Head = { shape.neck * -92, 0, 0 }
		return o
	end
	-- as built every flap lies open; a clip that ends as a book must say so
	local waves: { { any } } = { { "Book", "y", 0.12, 2.5 }, { "Book", "rz", 2.5, 5 }, { "CoverF", "ry", 5, 2.5, 0.1 }, { "CoverB", "ry", -5, 2.5, 0.1 } }
	b:film("idle", { length = 10, loop = true, cues = { { 2.4, "unfold" }, { 6.6, "unfold" }, { 7.25, "flap" }, { 8.05, "flap" } }, waves = b:flutter(3, 1.6, waves) }, Ink.turning(b, 10, {
		{ 0, fold({ pitch = 10 }, BOOK) }, { 2.0, fold({ pitch = 10 }, BOOK) }, { 2.2, fold({ open = 0.86, pitch = 10, y = -0.06 }, BOOK, 8), e = "out" }, { 2.62, fold({ open = 1.1, pitch = 8, y = 0.14, spark = { 0.5, 0, 0 } }, STAR, -8), e = "back" }, { 2.9, fold({ open = 1.04, pitch = 8, spark = { 0.3, 0, 0 } }, STAR) }, { 4.6, fold({ open = 1.04, pitch = 8, roll = 6 }, STAR) }, { 4.9, fold({ open = 0.9, pitch = 10, roll = 0 }, BOOK), e = "smooth" },
		{ 6.2, fold({ open = 1, pitch = 10 }, BOOK) }, { 6.4, fold({ open = 0.86, pitch = 14, y = -0.08 }, BOOK, 6), e = "out" }, { 6.85, fold({ open = 1.16, pitch = 2, y = 0.2, spark = { 0.5, 0, 0 } }, CRANE, -6), e = "back" }, { 7.25, fold({ open = 0.88, pitch = 4, y = 0.34 }, CRANE, 18), e = "smooth" }, { 7.65, fold({ open = 1.16, pitch = 2, y = 0.2 }, CRANE, -14), e = "smooth" }, { 8.05, fold({ open = 0.88, pitch = 4, y = 0.34 }, CRANE, 18), e = "smooth" }, { 8.45, fold({ open = 1.16, pitch = 2, y = 0.2 }, CRANE, -14), e = "smooth" }, { 8.8, fold({ open = 0.94, pitch = 6, y = 0.1 }, CRANE, 6), e = "smooth" }, { 9.15, fold({ open = 1.02, pitch = 10 }, BOOK), e = "smooth" }, { 10, fold({ pitch = 10 }, BOOK) },
	}, { { 0.7, 1, 0.8 }, { 5.2, 1, 0.8 } }))
	b:film("rest", { length = 5, loop = true, waves = { { "Book", "y", 0.09, 2.5 }, { "Book", "ry", 6, 5 } } }, {
		{ 0, fold({ open = 0 }, BOOK) }, { 2.4, fold({ open = 0 }, BOOK) }, { 2.7, fold({ open = 0, y = 0.08, UpF = { 60, 0, 0 } }, BOOK), e = "back" }, { 3.4, fold({ open = 0 }, BOOK, 6), e = "smooth" }, { 5, fold({ open = 0 }, BOOK) },
	})
	-- an open sheet floats down and folds itself
	b:film("appear", { length = 1.35, fade = 0 }, {
		{ 0, fold({ open = 1.2, y = 3.4, x = -0.9, yaw = -160, pitch = 60, roll = -30, spark = { 1, 0, 1 } }, STAR) }, { 0.3, fold({ open = 1.2, y = 1.7, x = 0.6, yaw = -90, pitch = 40, roll = 24, spark = { 1, 0, 1 } }, STAR, -10), e = "smooth" }, { 0.6, fold({ open = 1.14, y = 0.5, x = -0.2, yaw = -14, pitch = 14, roll = -6, spark = { 1, 0, 1 } }, STAR, 8), e = "smooth" },
		{ 0.8, fold({ open = 0.5, y = 0.05, yaw = 0, pitch = 8, spark = { 0.8, 0.1, 0.4 } }, CROWN), e = "in" }, { 0.96, fold({ open = 0.3, y = -0.1, spark = { 1, 0.3, 0.4 } }, BOOK), e = "in" }, { 1.35, fold({ open = 1, pitch = 10, spark = { 0, 1, 0 } }, BOOK), e = "back" },
	})
	-- the long flaps snap out and back
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, fold({ open = 1, pitch = 10 }, BOOK) }, { 0.06, fold({ open = 0.84, pitch = 14, z = 0.1 }, BOOK, 14), e = "out" }, { 0.15, fold({ open = 1.16, pitch = -2, z = -0.2, spark = { 1, 0, 1 } }, { up = 0, down = 0, side = 1.1, high = 0, low = 0, neck = 0 }), e = "in" }, { 0.26, fold({ open = 1.06, pitch = 8, spark = { 0.5, 0, 0.6 } }, { up = 0, down = 0, side = 0.6, high = 0, low = 0, neck = 0 }) }, { 0.42, fold({ open = 1, pitch = 10 }, BOOK), e = "smooth" },
	})
	-- a crane that beats its wings twice
	b:film("skill1", { length = 1.05, hit = 0.42, fade = 0.05 }, {
		{ 0, fold({ open = 1, pitch = 10 }, BOOK) }, { 0.16, fold({ open = 1.3, pitch = 16, y = 0.24, spark = { 0.8, 0, 0.4 } }, CRANE, -20), e = "back" }, { 0.26, fold({ open = 1.36, pitch = 20, y = 0.3, z = 0.2, spark = { 1, 0, 0.6 } }, CRANE, -26) }, { 0.4, fold({ open = 0.5, pitch = -12, y = 0.5, z = -0.4, spark = { 1.9, 0, 2 } }, CRANE, 30), e = "in" }, { 0.6, fold({ open = 1.24, pitch = 0, y = 0.35, spark = { 1.4, 0.4, 1.6 } }, CRANE, -18), e = "smooth" }, { 0.78, fold({ open = 0.8, pitch = 4, y = 0.3, spark = { 0.8, 0.8, 0.8 } }, CRANE, 16), e = "smooth" }, { 1.05, fold({ open = 1, pitch = 10, spark = { 0, 1, 0 } }, BOOK), e = "smooth" },
	})
	-- a star that spins
	b:film("skill2", { length = 1.4, hit = 0.45, fade = 0.06 }, {
		{ 0, fold({ open = 1, pitch = 10 }, BOOK) }, { 0.18, fold({ open = 0.8, roll = 24, spark = { 0.6, 0, 0.4 } }, CROWN), e = "out" }, { 0.45, fold({ open = 1.18, pitch = 0, roll = -190, y = 0.2, spark = { 1.8, 0, 1.6 } }, STAR, -8), e = "in" }, { 1.0, fold({ open = 1.18, pitch = 0, roll = -640, y = 0.3, spark = { 1.8, 0.35, 1.6 } }, STAR, -8), e = "lin" }, { 1.4, fold({ open = 1, pitch = 10, roll = -720, spark = { 0, 1, 0 } }, BOOK), e = "out" },
	})
	-- folds smaller and smaller, then all of it at once
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.46 }, {
		{ 0, fold({ open = 1, pitch = 10 }, BOOK) }, { 0.26, fold({ open = 1.1, y = 0.3, spark = { 0.8, 0, 0.4 } }, STAR), e = "back" }, { 0.5, fold({ open = 0.7, y = 0.36, yaw = 90, spark = { 1, 0, 0.4 } }, CROWN), e = "smooth" }, { 0.72, fold({ open = 0.3, y = 0.4, yaw = 200, spark = { 1.2, 0, 0.4 } }, BOOK, 10), e = "smooth" }, { 0.98, fold({ open = 0, y = 0.3, yaw = 360, spark = { 1.6, 0, 0.4 } }, BOOK), e = "smooth" }, { 1.16, fold({ open = 0, y = -0.3, yaw = 360, roll = 8, spark = { 1.8, 0, 0 } }, BOOK) }, { 1.28, fold({ open = 0, y = -0.36, yaw = 360, roll = -8, spark = { 2, 0, 0 } }, BOOK) },
		{ 1.46, fold({ open = 1.3, y = 0.7, yaw = 360, pitch = -10, spark = { 3.4, 0.04, 3 } }, STAR, -14), e = "back" }, { 1.78, fold({ open = 1.2, y = 0.66, yaw = 360, pitch = -4, spark = { 3.2, 0.45, 3 } }, STAR, 4) }, { 2.12, fold({ open = 1.1, y = 0.3, yaw = 360, pitch = 4, spark = { 1.6, 0.9, 2 } }, STAR), e = "smooth" }, { 2.5, fold({ open = 1, yaw = 360, pitch = 10, spark = { 0, 1, 0 } }, BOOK), e = "smooth" },
	})
	b:film("open", { length = 2.5, hold = true, fade = 0.1 }, {
		{ 0, fold({ open = 1, pitch = 10 }, BOOK) }, { 0.26, fold({ open = 0.2, y = -0.4, spark = { 0.8, 0, 0.4 } }, BOOK), e = "in" }, { 0.6, fold({ open = 1.3, y = 0.8, pitch = -4, spark = { 2, 0.1, 2 } }, CRANE, -24), e = "back" }, { 0.92, fold({ open = 0.8, y = 1.2, pitch = 2, spark = { 2.2, 0.5, 2.4 } }, CRANE, 24), e = "smooth" }, { 1.3, fold({ open = 1.26, y = 1.1, pitch = -2, spark = { 3, 0.8, 3 } }, { up = 1, down = 1, side = 1, high = 1, low = 1, neck = 1 }, -12), e = "back" }, { 1.9, fold({ open = 1.16, y = 1.2, spark = { 3, 1, 3 } }, { up = 1, down = 1, side = 1, high = 1, low = 1, neck = 1 }, 6), e = "smooth" }, { 2.5, fold({ open = 1.22, y = 1.16, spark = { 3.2, 1, 3 } }, { up = 1, down = 1, side = 1, high = 1, low = 1, neck = 1 }, -6), e = "smooth" },
	})
	b:film("close", { length = 0.65, hold = true, fade = 0.05 }, { { 0, fold({ open = 1, pitch = 10 }, BOOK) }, { 0.16, fold({ open = 1.1, y = 0.12 }, CROWN), e = "out" }, { 0.4, fold({ open = 0, y = -0.08 }, BOOK, 14), e = "in" }, { 0.65, fold({ open = 0 }, BOOK), e = "smooth" } })

	-- ───── aura: small cranes, and squares of paper that turn as they fall ─────
	local function crane(d: any, cf: CFrame, size: number, beat: number, body: Color3, wing: Color3, alpha: number)
		-- body, neck and tail are thin diamonds of paper
		d:box(cf * CFrame.Angles(0, math.pi / 4, 0), Vector3.new(size * 0.3, size * 0.1, size * 0.3), body, alpha, "smooth")
		d:box(cf * CFrame.new(0, size * 0.2, -size * 0.32) * CFrame.Angles(math.rad(42), 0, 0), Vector3.new(size * 0.06, size * 0.07, size * 0.52), body, alpha, "smooth")
		d:box(cf * CFrame.new(0, size * 0.16, size * 0.34) * CFrame.Angles(math.rad(-34), 0, 0), Vector3.new(size * 0.05, size * 0.07, size * 0.5), body, alpha, "smooth")
		for _, side in { 1, -1 } do
			d:box(cf * CFrame.Angles(0, side * 0.35, side * beat) * CFrame.new(side * size * 0.42, 0, size * 0.06), Vector3.new(size * 0.84, size * 0.03, size * 0.34), wing, alpha, "smooth")
		end
	end
	s:aura(function(d, t, c)
		local magic, ring, flock = Binding.drive(c)
		Ink.show(b, d, t, c, { folding, guards }, { rank = rank, corner = corner, sign = sign, hot = magic, shine = GLOW, words = LINE, frame = INK })
		local power = c.power
		local spine = c.bone("Spine")
		for i = 1, if d.low then 2 else 5 do
			local x = (t * 0.17 + i * 0.29) % 1
			local a = i * 2.2 + t * 0.3
			local at = spine.Position + Vector3.new(math.cos(a) * 1.9 + math.sin(x * 9 + i) * 0.3, 1.7 - x * 3.4, math.sin(a) * 1.3)
			d:box(CFrame.new(at) * CFrame.Angles(t * 1.6 + i, i, t * 1.1), Vector3.new(0.2, 0.2, 0.015), if i % 2 == 0 then RED else WHITE, Ease.bump(x) * power, "smooth")
		end
		-- cranes circle the book; the more it casts the more there are
		local circle = if gilded then 6 elseif rank >= 2 then 3 else 0
		circle = math.min(if d.low then 3 else 12, circle + math.floor(math.max(0, flock - 0.3) * 3.2))
		for i = 1, circle do
			local a = t * (0.8 + 0.3 * math.min(flock, 2)) + i * 6.283 / circle
			local r = 2.35 + 0.25 * math.sin(i * 2.7 + t) + 0.35 * math.min(flock, 3) * (0.5 + 0.5 * math.sin(i * 5.1))
			local at = spine.Position + Vector3.new(math.cos(a) * r, 0.3 + math.sin(t * 1.5 + i * 2.1) * (0.35 + 0.3 * math.min(flock, 2)), math.sin(a) * r)
			crane(d, CFrame.new(at) * CFrame.Angles(0, math.pi - a, 0) * CFrame.Angles(0, 0, 0.2), 0.55, 0.15 + math.sin(t * 9 + i * 1.3) * 0.6, PALE, if gilded or i % 3 == 0 then LEAF else RED, power)
		end
		if magic > 0.6 then
			-- flat squares of light turn behind the star
			local k = math.min(1, (magic - 0.6) * 0.9)
			for i = 0, if d.low then 0 else 1 do
				local cf = spine * CFrame.new(0, 0, 0.8 + i * 0.1) * CFrame.Angles(0, 0, t * (0.9 - i * 1.9) + i)
				local w = (3.1 + i * 0.7) * (0.6 + 0.4 * k)
				for q = 0, 3 do
					d:box(cf * CFrame.Angles(0, 0, q * math.pi / 2) * CFrame.new(0, w / 2, 0), Vector3.new(w, 0.05, 0.04), if i == 0 then GOLD else RED, 0.85 * k * power)
				end
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), ring, 2.8, WHITE, GOLD)
		Binding.seal(d, spine * CFrame.new(0, 0.1, 1.05), 2.7, t * 0.7, math.clamp((magic - 1.9) / 1.1, 0, 1), RED, GOLD, 4)
		Binding.glow(d, c, GOLD, magic + 0.1, power * 0.9)
	end)
end
