--!strict
-- Box Set: the book of Blockquote. It opens into another one of itself, and that one does too. The covers are tiles in rows that
-- can be pushed from one side to the other, there are frames standing behind it that frame nothing, and none of it is ever quite here.
-- Habit: it pushes its rows about, one click each, as if it were looking for something behind them. Then all snap back.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Dark = require(script.Parent.Shared.Dark)
local Ease = Kit.Ease
local rand, lerp, smooth = Ease.rand, Ease.lerp, Ease.smooth
local INK, SLATE, SOFT, PALE, LINE = Dark.INK, Dark.SLATE, Dark.SOFT, Dark.PALE, Dark.LINE

-- ───── what the pages show ─────
local function square(p: Ink.Pen, x: number, y: number, size: number, turn: number, width: number, color: Color3, alpha: number?, lift: number?)
	local a = math.rad(turn)
	local c, s = math.cos(a) * size / 2, math.sin(a) * size / 2
	local pts = { { x + c - s, y + s + c }, { x - c - s, y - s + c }, { x - c + s, y - s - c }, { x + c + s, y + s - c } }
	for i = 1, 4 do
		local q, w = pts[i], pts[i % 4 + 1]
		p:line(q[1], q[2], w[1], w[2], width, color, alpha, lift, "neon")
	end
end

-- six squares in a staircase fold themselves up into a box. On the other page the box is opened, and there is one in it, and so on
local STEP = { "side", "up", "side", "up", "side" }
local function boxes(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 7.4) % 1
	local shut = smooth(math.clamp((x - 0.16) / 0.3, 0, 1)) * (1 - smooth(math.clamp((x - 0.82) / 0.14, 0, 1)))
	local f = math.rad(90) * shut
	local c, s = math.cos(f), math.sin(f)
	local o, u, v = Vector3.zero, Vector3.xAxis, Vector3.yAxis
	local faces = { { o, u, v } }
	for i = 1, 5 do
		local n = u:Cross(v)
		if STEP[i] == "side" then
			o, u = o + u, u * c + n * s
		else
			o, v = o + v, v * c + n * s
		end
		faces[i + 1] = { o, u, v }
	end
	local mid = Vector3.zero
	for _, q in faces do
		mid += (q[1] + (q[2] + q[3]) / 2) / 6
	end
	local look = CFrame.Angles(math.rad(-26 * shut), math.rad(34 * shut) + shut * t * 0.5, 0) * CFrame.Angles(0, 0, math.rad(-38 * (1 - shut)))
	local size = lerp(0.5, 0.98, shut) * k
	local function flat(q: Vector3): (number, number)
		local w = look * (q - mid)
		return w.X * size, w.Y * size - 0.04
	end
	for i, q in faces do
		local a, b, d = q[1], q[1] + q[2], q[1] + q[3]
		local e = b + q[3]
		local ax, ay = flat(a)
		local bx, by = flat(b)
		local dx, dy = flat(d)
		local ex, ey = flat(e)
		-- the shared edge belongs to the square before
		if i == 1 or STEP[i - 1] == "up" then
			l:line(ax, ay, dx, dy, 0.09, LINE, 1, 0.02, "neon")
		end
		if i == 1 or STEP[i - 1] == "side" then
			l:line(ax, ay, bx, by, 0.09, LINE, 1, 0.02, "neon")
		end
		l:line(bx, by, ex, ey, 0.09, LINE, 1, 0.02, "neon")
		l:line(dx, dy, ex, ey, 0.09, LINE, 1, 0.02, "neon")
	end
	if x > 0.44 and x < 0.52 and not l.low then
		local g = (x - 0.44) / 0.08
		square(l, 0, -0.04, 1.3 + 0.9 * g, 0, 0.07 * (1 - g), PALE, 1, 0.014)
	end
	-- the way in
	local many = if r.low then 4 else 6
	local go = t * 0.5
	for i = 0, many - 1 do
		local at = (i + go) % many
		local big = 0.09 * 2 ^ (at * (5 / many) * 0.98)
		if big < 2.5 then
			square(r, 0, -0.02, big * k, 45 - at * 15, math.min(0.1, 0.03 + big * 0.05), LINE, math.min(1, at * 3), 0.02 + at * 0.001)
		end
	end
	r:box(0, -0.02, 0.1, 0.1, go * 60, LINE, 1, 0.05, "neon")
end

-- nine tiles, eight of them there. They push each other round until the picture is right again
local ROUND = { { -1, 0 }, { 0, 1 }, { 1, 0 }, { 0, -1 } }
local OTHER = { { 0, 1 }, { -1, 0 }, { 0, -1 }, { 1, 0 } }
local function puzzle(p: Ink.Pen, k: number, t: number, moves: { { number } })
	local beat = 0.42
	local x = t % (beat * 12 + 1.7)
	local done = math.min(math.floor(x / beat), 12)
	local on = if done < 12 then Ease.outCubic(math.clamp((x / beat - done) * 1.7, 0, 1)) else 0
	local at: { { number } } = {}
	for i = 0, 7 do
		at[i + 1] = { i % 3 - 1, 1 - i // 3 }
	end
	local ex, ey = 1, -1
	for m = 1, math.min(done + 1, 12) do
		local go = moves[(m - 1) % 4 + 1]
		local nx, ny = ex + go[1], ey + go[2]
		local f = if m <= done then 1 else on
		for _, q in at do
			if math.abs(q[1] - nx) < 0.01 and math.abs(q[2] - ny) < 0.01 then
				q[1], q[2] = lerp(nx, ex, f), lerp(ny, ey, f)
				break
			end
		end
		ex, ey = nx, ny
	end
	local whole = if x > beat * 12 then math.max(0, 1 - (x - beat * 12) / 0.7) else 0
	for i, q in at do
		local hx, hy = (i - 1) % 3 - 1, 1 - (i - 1) // 3
		local cx, cy = q[1] * 0.68 * k, q[2] * 0.68 * k
		p:box(cx, cy, 0.62, 0.62, 0, SLATE:Lerp(SOFT, whole), 1, 0.02)
		local color, w = LINE, 0.1
		if hx == 0 and hy == 0 then
			p:box(cx, cy, 0.3, 0.3, 0, color, 1, 0.034, "neon")
		else
			local far, near = 0.2, 0.22
			if hx ~= 0 then
				p:line(cx + hx * far, cy - (if hy < 0 then far else 0.31), cx + hx * far, cy + (if hy > 0 then far else 0.31), w, color, 1, 0.034, "neon")
				if hy == 0 and not p.low then
					p:line(cx - hx * near, cy - 0.31, cx - hx * near, cy + 0.31, w * 0.7, SOFT, 1, 0.032, "smooth")
				end
			end
			if hy ~= 0 then
				p:line(cx - (if hx < 0 then far else 0.31), cy + hy * far, cx + (if hx > 0 then far else 0.31), cy + hy * far, w, color, 1, 0.034, "neon")
				if hx == 0 and not p.low then
					p:line(cx - 0.31, cy - hy * near, cx + 0.31, cy - hy * near, w * 0.7, SOFT, 1, 0.032, "smooth")
				end
			end
		end
	end
end
local function tiles(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	puzzle(l, k, t, ROUND)
	puzzle(r, k, t + 3.3, OTHER)
end

-- somebody fell into a frame. It leads to the other page, and that one leads back
local function falling(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local function frame(p: Ink.Pen, x: number, y: number, open: number)
		local w = 0.62 * open * k
		local pts = { { x - w, y - 0.12 }, { x + w * 0.66, y - 0.12 }, { x + w, y + 0.12 }, { x - w * 0.66, y + 0.12 } }
		for i = 1, 4 do
			local a, b = pts[i], pts[i % 4 + 1]
			p:line(a[1], a[2], b[1], b[2], 0.085, LINE, 1, 0.05, "neon")
		end
	end
	local x = (t / 2.6) % 2
	for n, p in { l, r } do
		local pull = 0.5 + 0.5 * math.sin(t * 2 + n * 2)
		frame(p, 0, 1.12, 0.9 + 0.12 * pull)
		frame(p, 0, -1.08, 0.9 + 0.12 * (1 - pull))
		local function drop(offset: number, seed: number, who: boolean)
			local u = x + offset
			local mine = math.floor(u) % 2 + 1
			local f = u % 1
			if mine ~= n then
				return
			end
			local y = 1.12 - 2.2 * (0.55 * f + 0.45 * f * f)
			local size = math.min(1, f * 7, (1 - f) * 7)
			local turn = t * (70 + 40 * seed) + seed * 50
			if who then
				local wave = math.sin(t * 13)
				local a = math.rad(14 * math.sin(t * 3))
				local ux, uy = math.sin(a), math.cos(a)
				local function limb(x0: number, y0: number, x1: number, y1: number)
					local s = 0.92 * size
					p:line((x0 * uy + y0 * ux) * s, y + (y0 * uy - x0 * ux) * s, (x1 * uy + y1 * ux) * s, y + (y1 * uy - x1 * ux) * s, 0.1 * size, LINE, 1, 0.07, "neon")
				end
				limb(0, -0.16, 0, 0.2)
				limb(0, 0.16, -0.26, 0.42 + 0.08 * wave)
				limb(0, 0.16, 0.26, 0.42 - 0.08 * wave)
				limb(0, -0.16, -0.17, -0.42 - 0.07 * wave)
				limb(0, -0.16, 0.17, -0.42 + 0.07 * wave)
				p:oval(0.36 * ux * size, y + 0.36 * uy * size, 0.23 * size, 0.23 * size, 0, LINE, 1, 0.074, "neon")
			elseif size > 0.1 then
				local sx = (seed - 0.5) * 0.86
				p:box(sx, y, 0.27 * size, 0.27 * size, turn, LINE, 1, 0.03, "neon")
				p:box(sx, y, 0.15 * size, 0.15 * size, turn, INK, 1, 0.044)
			end
		end
		drop(0, 0, true)
		drop(0.72, 0.04, false)
		drop(1.2, 0.98, false)
		if not p.low then
			drop(1.62, 0.2, false)
			for i = 0, 3 do
				local f = (t * 0.9 + i * 0.27 + n * 0.4) % 1
				local sx = -0.94 + i * 0.63
				p:line(sx, -0.9 + f * 1.8, sx, -0.72 + f * 1.8, 0.045, SOFT, 0.8, 0.014, "smooth")
			end
		end
	end
end

-- what it earns, seen from the page side: right angles, one inside the other
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	local n = math.min(rank, 3)
	for i = 0, n - 1 do
		local cx, cy = x + out * (0.2 - i * 0.17), y + up * (0.24 - i * 0.17)
		local long = 0.62 - i * 0.1
		p:line(cx, cy, cx - out * long, cy, 0.07, LINE, 1, 0.05, "neon")
		p:line(cx, cy, cx, cy - up * long, 0.07, LINE, 1, 0.05, "neon")
	end
	if rank >= 4 then
		p:box(x - out * 0.36, y - up * 0.32, 0.17, 0.17, 0, LINE, 1, 0.052, "neon")
	end
end
-- a black cube with white edges, wherever it is looked at from: a white one with three black ones through it
local function cube(d: any, at: CFrame, s: number, a: number)
	if s < 0.04 then
		return
	end
	local e = math.min(0.045, s * 0.12)
	d:box(at, Vector3.new(s, s, s), LINE, a, "neon")
	d:box(at, Vector3.new(s + 0.02, s - e * 2, s - e * 2), INK, a, "smooth")
	d:box(at, Vector3.new(s - e * 2, s + 0.02, s - e * 2), INK, a, "smooth")
	d:box(at, Vector3.new(s - e * 2, s - e * 2, s + 0.02), INK, a, "smooth")
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	cube(d, at * CFrame.Angles(t * 0.9 + i, t * 0.7 + i * 2, 0), w * 0.56, a)
end
-- an empty square standing in the air
local function frame(d: any, at: CFrame, size: number, width: number, a: number)
	if a > 0.02 and size > 0.05 then
		for i = 0, 3 do
			d:box(at * CFrame.Angles(0, 0, i * math.pi / 2) * CFrame.new(0, size / 2, 0), Vector3.new(size + width, width, width * 0.7), LINE, a, "neon")
		end
	end
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local grown, winged, awake = rank >= 1, rank >= 3, rank >= 4
	s:palette(Dark.tones)
	s:grain({ black = "smooth", coal = "metal", slate = "metal" })
	local b = Binding.new(s, { w = 1.5, thick = 0.5, pw = 1.34, ph = 2.0, lean = 15, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 3.3 })
	local edge = Dark.edge
	local flat: any = { shadow = false }

	-- a cube for good, white along its edges
	local function block(bone: string, at: { number }, size: number, turn: { number }?, far: boolean?)
		local e = 0.05
		local o: any = { shadow = false, rot = turn, d = if far then 2 else 1 }
		local w: any = { shadow = false, rot = turn, mat = "neon", line = false, d = if far then 2 else 1 }
		s:box(bone, { size, size, size }, at, "edge", w)
		s:box(bone, { size + 0.02, size - e * 2, size - e * 2 }, at, "black", o)
		s:box(bone, { size - e * 2, size + 0.02, size - e * 2 }, at, "black", o)
		s:box(bone, { size - e * 2, size - e * 2, size + 0.02 }, at, "black", o)
	end

	b:both(function(p, side)
		local L = if side == 1 then "F" else "B"
		p:plate(0.03, -1.1, 1.44, 1.1, 0.05, 0.1, "coal")
		-- three rows of three tiles. Every row has its own bone, so that it can be pushed
		for row = 1, 3 do
			local bone = "Row" .. L .. row
			s:bone(bone, p.bone, { 0, (2 - row) * 0.78, 0.14 })
			local q = Binding.pen(s, bone, side)
			for i = 0, 2 do
				local x0, x1 = 0.06 + i * 0.52, 0.54 + i * 0.52
				q:plate(x0 - 0.015, -0.375, x1 + 0.015, 0.375, 0, 0.09, "edge", edge)
				q:plate(x0 + 0.03, -0.33, x1 - 0.03, 0.33, 0.01, 0.14, if (row + i) % 2 == 0 then "black" else "slate")
				if (row + i) % 2 == 0 then
					local mx = (x0 + x1) / 2
					local big = if row == 2 and i == 1 then 0.36 else 0.26
					q:plate(mx - big / 2, -big / 2, mx + big / 2, big / 2, 0.07, 0.05, "edge", edge)
					q:plate(mx - big / 2 + 0.05, -big / 2 + 0.05, mx + big / 2 - 0.05, big / 2 - 0.05, 0.085, 0.05, "black", flat)
					if row == 2 and i == 1 then
						q:plate(mx - 0.06, -0.06, mx + 0.06, 0.06, 0.1, 0.05, "edge", edge)
					end
				end
			end
		end
		if winged then
			-- wings of cubes
			local wing = "Cubes" .. L
			s:bone(wing, p.bone, { side * 1.6, 0.3, 0.3 })
			for i, q in { { 0.42, 0.5, 0.52, 12 }, { 0.98, 0.98, 0.44, -18 }, { 1.36, 1.62, 0.36, 26 }, { 1.0, 0.06, 0.34, 34 }, { 1.62, 0.6, 0.28, -10 }, { 0.62, -0.62, 0.38, -26 }, { 1.24, -0.5, 0.24, 15 } } do
				block(wing, { side * q[1], q[2], 0.08 * (i % 3) }, q[3], { q[4], q[4] * 1.4, q[4] * side }, i == 5 or i == 7)
			end
		end
	end)

	-- ───── spine: three blocks, and a cube on its point ─────
	for i = -1, 1 do
		s:box("Spine", { 0.54, 0.7, 0.38 }, { 0, i * 0.74, 0.12 }, if i == 0 then "slate" else "black")
		s:box("Spine", { 0.58, 0.05, 0.42 }, { 0, i * 0.74 + 0.36, 0.12 }, "edge", edge)
	end
	s:box("Spine", { 0.58, 0.05, 0.42 }, { 0, -1.12, 0.12 }, "edge", edge)
	s:bone("Cube", "Spine", { 0, 1.86, 0.1 })
	block("Cube", { 0, 0, 0 }, 0.62, { 35.26, 0, 45 })
	-- frames that frame nothing. They stand behind the book and lean the wrong way
	local frames = { { "Frame1", 2.75, 0.62, 18 } }
	if grown then
		table.insert(frames, { "Frame2", 3.35, 0.78, -14 } :: any)
	end
	if winged then
		table.insert(frames, { "Frame3", 4.3, 0.94, 31 } :: any)
	end
	for i, q in frames do
		local name, size, z, turn = q[1] :: string, q[2] :: number, q[3] :: number, q[4] :: number
		s:bone(name .. "Hold", "Spine", { 0, 0.16, z })
		s:bone(name, name .. "Hold", { 0, 0, 0 }, { 0, 0, turn })
		for j = 0, 3 do
			local a = math.rad(j * 90)
			s:box(name, { size + 0.08, 0.08, 0.06 }, { math.sin(a) * size / 2, math.cos(a) * size / 2, 0 }, "edge", { mat = "neon", shadow = false, line = false, rot = { 0, 0, j * 90 } })
			if awake and i > 1 then
				-- every corner holds a cube
				local ca = math.rad(j * 90 + 45)
				block(name, { math.sin(ca) * size * 0.707, math.cos(ca) * size * 0.707, 0 }, 0.26, nil, i == 3)
			end
		end
	end

	-- ───── animation ─────
	-- a, b, c: how far the upper, the middle and the lower row are pushed to the reader's left, in tiles
	local own: Dark.Own = {
		stands = { "Cube", "Frame1Hold", "Frame2Hold", "Frame3Hold" },
		act = function(o, high, mid, low)
			for row, push in { high, mid, low } do
				o["RowF" .. row] = { 0, 0, 0, x = push * 0.52 }
				o["RowB" .. row] = { 0, 0, 0, x = push * 0.52 }
			end
		end,
		alive = { { "Cube", "ry", 60, 6 }, { "Cube", "y", 0.07, 3 }, { "Frame1", "rz", 9, 6 } },
	}
	if grown then
		table.insert(own.alive :: any, { "Frame2", "rz", -11, 6, 0.2 })
	end
	if winged then
		table.insert(own.alive :: any, { "Frame3", "rz", 8, 6, 0.5 })
		table.insert(own.alive :: any, { "CubesF", "y", 0.09, 3, 0.1 })
		table.insert(own.alive :: any, { "CubesB", "y", 0.09, 3, 0.6 })
	end
	Dark.films(b, own, {
		idle = {
			flutter = 0.9, waves = { { "Book", "y", 0.05, 6 }, { "Book", "ry", 2, 6, 0.1 } },
			cues = { { 1.1, "click" }, { 1.7, "click" }, { 2.3, "click" }, { 2.9, "click" }, { 4.1, "lock" } }, turns = { { 0.3, 1, 0.7 }, { 4.7, 1, 0.8 } },
			{ 0, "o1 p11 l0 a0 b0 c0 h0" }, { 1.02, "o1 a0 b0 c0" }, { 1.14, "o1 l1.4 a.6 b0 c0", "back" }, { 1.62, "o1 l1 a.6 b0 c0" }, { 1.74, "o1 l-1 a.6 b-.6 c0", "back" }, { 2.22, "o1 l0 a.6 b-.6 c0" },
			{ 2.34, "o1 l1.2 a.6 b-.6 c.6", "back" }, { 2.82, "o1 l0 a.6 b-.6 c.6" }, { 2.94, "o1 l-1.6 a-.6 b-.6 c.6", "back" }, { 3.9, "o1.05 p9 l0 a-.62 b-.62 c.62 h.4 r0 t5" },
			{ 4.1, "o.97 p12 l0 a0 b0 c0 h1 r.1 t5", "in" }, { 4.24, "o1.02 p11 a.05 b-.05 c.05 h.6 r.4 t5" }, { 4.7, "o1 p11 a0 b0 c0 h.1 r1 t5" }, { 6, "o1 p11 l0 a0 b0 c0 h0" },
		},
		rest = { waves = { { "Book", "y", 0.05, 4.5 }, { "Book", "ry", 6, 4.5 } }, { 0, "o0 h0 a0 b0 c0" }, { 1.9, "o0 a0 b0 c0" }, { 2.02, "o0 a.3 b0 c0", "back" }, { 3.1, "o0 a.3 b0 c0" }, { 3.2, "o0 a0 b0 c0", "in" }, { 4.5, "o0 h0 a0 b0 c0" } },
		-- a flat square unfolds, and unfolds, and is a book
		appear = { cues = { { 0.2, "click" }, { 0.42, "click" }, { 0.66, "lock" } }, { 0, "o0 y0 h1 r0 t9 a1.6 b-1.6 c1.6" }, { 0.64, "o0 y0 h2.2 r1 t9 a.8 b-.8 c.8", "in" }, { 0.92, "o1.24 y.1 p4 h1.8 r.3 a-.3 b.3 c-.3", "back" }, { 1.35, "o1 y0 p11 h0 r1 a0 b0 c0", "smooth" } },
		-- a cube, thrown
		basic = { { 0, "o1 p11 a0 b0 c0" }, { 0.13, "o.86 p16 z.18 a.5 b0 c-.5 h1 r0 t4", "out" }, { 0.24, "o1.2 p-6 z-.34 a-.3 b0 c.3 h1.7 r.06 t4", "in" }, { 0.42, "o1 p11 z0 a0 b0 c0 h0 r1 t4", "smooth" } },
		-- a door here, a fist over there
		skill1 = { { 0, "o1 p11 l0 a0 b0 c0" }, { 0.28, "o1.18 p18 l0 y.12 z.24 a.7 b-.7 c.7 h1.3 r0 t1", "out" }, { 0.41, "o1.02 p-2 l0 y0 z-.36 a-.4 b.4 c-.4 h2.3 r.05 t1", "in" }, { 0.72, "o1.04 p6 z-.16 a.1 b-.1 c.1 h1.4 r.6 t1" }, { 1, "o1 p11 l0 z0 a0 b0 c0 h0 r1 t1", "smooth" } },
		-- the place itself is cut in two, and the halves slide
		skill2 = { { 0, "o1 p11 y0 a0 b0 c0" }, { 0.32, "o1.32 p20 y.3 a.8 b.8 c.8 h1.5 r0 t2", "out" }, { 0.45, "o.8 p-6 y0 z-.34 a-.8 b0 c.8 h2.8 r.06 t2", "in" }, { 1.0, "o1.16 p0 y.1 z-.2 a-.6 b0 c.6 h2.2 r.7 t2", "smooth" }, { 1.4, "o1 p11 y0 z0 a0 b0 c0 h0 r1 t2", "smooth" } },
		-- frame it, cut it in tiles, press it into one small box
		burst = {
			{ 0, "o1 p11 a0 b0 c0" }, { 0.3, "o1.16 p16 y-.1 a.4 b-.4 c.4 h.8", "out" }, { 0.7, "o1.2 p10 y.2 a-.7 b.7 c-.7 h1.6" }, { 1.0, "o1 p6 y.4 a.7 b-.7 c.7 h2.2" }, { 1.36, "o.06 p2 y.56 a0 b0 c0 h2.7", "in" },
			{ 1.5, "o1.44 y.6 p-8 z-.3 a.5 b-.5 c.5 h3.6 r.05", "back" }, { 1.9, "o1.36 y.6 p-6 a-.4 b.4 c-.4 h3.4 r.42" }, { 2.02, "o.6 y.4 p4 a0 b0 c0 h3 r.58", "in" }, { 2.22, "o1.2 y.3 p2 a.3 b-.3 c.3 h2 r.82", "back" }, { 2.5, "o1 y0 z0 p11 a0 b0 c0 h0 r1", "smooth" },
		},
		open = { { 0, "o1 p11 a0 b0 c0" }, { 0.36, "o.3 y-.4 p14 a.8 b-.8 c.8 h1", "in" }, { 0.78, "o0 y-.36 a0 b0 c0 h2" }, { 0.94, "o1.4 y.9 p-8 a.6 b-.6 c.6 h3 r.1", "back" }, { 1.5, "o1.24 y1 p-2 a-.3 b.3 c-.3 h2.7 r.8", "smooth" }, { 2.5, "o1.32 y1.08 p-4 a.3 b-.3 c.3 h2.9 r1", "smooth" } },
		close = { cues = { { 0.3, "lock" } }, { 0, "o1 p11 a0 b0 c0" }, { 0.16, "o1.14 y.1 a.3 b-.3 c.3", "out" }, { 0.3, "o0 y-.06 p0 a0 b0 c0 h1", "in" }, { 0.7, "o0", "smooth" } },
	})

	-- ───── aura: cubes that keep their distance ─────
	s:aura(function(d, t, c)
		local heat, ring, throw = Binding.drive(c)
		Ink.show(b, d, t, c, { falling, boxes, tiles }, { rank = rank, corner = corner, sign = sign, hot = heat, shine = Dark.SHINE })
		local power = c.power
		local spine = c.bone("Spine")
		local hot = math.min(heat, 3)
		local n = if d.low then 3 else 5 + math.min(rank, 3)
		for i = 1, n do
			local a = t * (0.34 + 0.2 * hot) + i * 6.28 / n
			local at = spine * CFrame.new(math.sin(a) * (2.6 + 0.3 * (i % 2)), 0.3 + 1.5 * math.sin(i * 2.4 + t * 0.5), 0.95 + math.cos(a) * 0.7)
			-- now and then one of them is somewhere else at once
			local gone = (t * 0.31 + i * 0.29) % 1
			local size = (0.2 + 0.16 * rand(i * 3)) * (if gone < 0.06 then gone / 0.06 else 1)
			if gone > 0.5 then
				at = at * CFrame.new(0, 0.9 * (if i % 2 == 0 then 1 else -1), 0)
			end
			cube(d, at * CFrame.Angles(t * 0.8 + i, t * 0.6 + i * 2, 0), size, power)
		end
		if throw > 8 then
			for i = 0, 3 do
				local f = math.clamp(ring * 1.7 - i * 0.2, 0, 1)
				frame(d, spine * CFrame.new(-0.7, 0, 0.1 * i) * CFrame.Angles(0, 0, (1 - f) * 2 + i * 0.3), (0.3 + 2.6 * f) * (1 - i * 0.16), 0.07, power * math.min(1, f * 4) * (1 - math.max(0, ring - 0.86) * 7))
			end
		elseif throw > 4.6 then
			if ring < 0.98 then
				frame(d, spine * CFrame.new(0, 0, 0.7) * CFrame.Angles(0, 0, 0.4 * ring), 2.6 + 1.6 * Ease.outCubic(ring), 0.09 * (1 - ring), power * (1 - ring))
			end
		elseif throw > 3.6 then
			if ring < 0.97 then
				local go = Ease.outQuad(ring)
				local at = spine * CFrame.new(0, 0.2, -0.9 - 5 * go)
				cube(d, at * CFrame.Angles(t * 11, t * 7, 0), 0.92 * (1 - ring * 0.3), power)
				for i = 1, if d.low then 1 else 3 do
					frame(d, at * CFrame.new(0, 0, i * 0.55) * CFrame.Angles(0, 0, t * 5 + i * 0.5), 0.9 - i * 0.18, 0.05, power * (1 - ring) * (1 - i * 0.2))
				end
			end
		elseif throw > 1.6 then
			if ring < 0.98 then
				local grow = Ease.back(math.clamp(ring * 7, 0, 1))
				local cut = smooth(math.clamp((ring - 0.24) / 0.2, 0, 1))
				local fade = 1 - math.clamp((ring - 0.78) / 0.2, 0, 1)
				local at = spine * CFrame.new(0, 0.4, -3.2) * CFrame.Angles(0, 0, 0.12)
				-- one frame. Then its two halves do not belong together any more
				for side = -1, 1, 2 do
					local half = at * CFrame.new(side * 0.5 * cut, side * 0.62 * cut, 0)
					local long = 3.8 * grow
					for i, q in { { side * long / 4, long / 2, long / 2, 0 }, { side * long / 2, 0, 0, long }, { side * long / 4, -long / 2, long / 2, 0 } } do
						d:box(half * CFrame.new(q[1], q[2], 0), Vector3.new(math.max(q[3], 0.1), math.max(q[4], 0.1), 0.07), LINE, power * fade, "neon")
					end
					if not d.low then
						for i = 1, 2 do
							d:box(half * CFrame.new(side * long / 4, (i - 1.5) * long / 3, 0), Vector3.new(long / 2, 0.05, 0.05), SOFT, power * fade, "smooth")
						end
					end
				end
				if cut > 0 then
					d:box(at, Vector3.new(0.16 * (1 - cut) + 0.03, 6.4 * cut, 0.08), PALE, power * fade, "neon")
				end
			end
		elseif throw > 0.6 then
			if ring < 0.98 then
				local show = math.min(1, ring * 9, (1 - ring) * 5)
				local here, there = spine * CFrame.new(0, 0.1, -0.9), spine * CFrame.new(0.9, 1.9, -3.4) * CFrame.Angles(-0.7, -0.24, 0)
				frame(d, here * CFrame.Angles(0, 0, t * 2), 1.4 * show, 0.09, power)
				frame(d, there * CFrame.Angles(0, 0, -t * 2), 2.3 * show, 0.11, power)
				d:box(there * CFrame.new(0, 0, 0.05), Vector3.new(2, 2, 0.04) * show, INK, power * 0.9, "smooth")
				-- the fist, made of blocks, comes out of the far one
				local out = Ease.back(math.clamp((ring - 0.06) / 0.3, 0, 1)) * (1 - smooth(math.clamp((ring - 0.7) / 0.2, 0, 1)))
				local fist = there * CFrame.new(0, 0, -2.5 * out + 0.4)
				if out > 0.05 then
					cube(d, fist, 1.05, power)
					d:box(fist * CFrame.new(0, 0, 1.2), Vector3.new(0.66, 0.66, 1.5 * out), INK, power, "smooth")
					if not d.low then
						for i = 0, 3 do
							cube(d, fist * CFrame.new(-0.42 + i * 0.28, 0.12, -0.56), 0.27, power)
						end
						cube(d, fist * CFrame.new(-0.6, -0.24, -0.2), 0.3, power)
					end
				end
			end
		end
		if heat > 1.6 and throw < 0.5 then
			local k = math.clamp((heat - 1.6) / 1.2, 0, 1)
			-- a great frame closes in from outside, cut into nine
			local press = if ring > 0.4 and ring < 0.98 then smooth(math.clamp((ring - 0.4) / 0.18, 0, 1)) else 0
			local size = lerp(lerp(7.4, 5.2, k), 0.8, press)
			local at = spine * CFrame.new(0, 0.3 + press * 1.6, 1.5) * CFrame.Angles(0, 0, 0.3 * math.sin(t * 0.7) + press * 2.6)
			local fade = power * k * (if ring > 0.62 and ring < 0.98 then math.max(0, 1 - (ring - 0.62) * 6) else 1)
			frame(d, at, size, 0.12, fade)
			for i = -1, 1, 2 do
				d:box(at * CFrame.new(i * size / 6, 0, 0), Vector3.new(0.05, size, 0.05), SOFT, fade, "neon")
				d:box(at * CFrame.new(0, i * size / 6, 0), Vector3.new(size, 0.05, 0.05), SOFT, fade, "neon")
			end
			local many = if d.low then 5 else 10
			for i = 1, many do
				local a = i * 2.4 + t * (1.6 + rand(i))
				local r = (2.1 + 1.6 * rand(i * 3.1)) * (1 - press * 0.7)
				local out = if ring > 0.6 and ring < 0.98 then Ease.outCubic((ring - 0.6) / 0.38) * 3 else 0
				cube(d, spine * CFrame.new(math.sin(a) * (r + out), (rand(i * 5.7) - 0.4) * 4.4, 0.6 + math.cos(a) * r * 0.5) * CFrame.Angles(a, a * 1.3, 0), (0.3 + 0.26 * rand(i * 2.3)) * (if out > 0 then math.max(0.01, 1 - out / 3.2) else 1), power * k)
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), if throw > 0.5 then 0 else ring, 2.6 + hot * 0.4, Dark.SOFT, LINE)
		Binding.glow(d, c, LINE, heat * 0.7 + 0.08, power)
	end)
end
