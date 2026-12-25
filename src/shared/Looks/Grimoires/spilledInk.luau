--!strict
-- Spilled Ink: the book of Bottomwell. A bottle fell over on it one night and has not run empty since. Open, its covers are one
-- blot, the same on the left as on the right, and under it lies the puddle it came out of. Nobody has found the bottom of that.
-- Habit: the puddle pulls it down, slowly and then quickly. It comes back out with a plop and pretends nothing happened.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Dark = require(script.Parent.Shared.Dark)
local Ease = Kit.Ease
local rand, lerp, smooth = Ease.rand, Ease.lerp, Ease.smooth
local INK, SLATE, ASH, SOFT, PALE, LINE = Dark.INK, Dark.SLATE, Dark.ASH, Dark.SOFT, Dark.PALE, Dark.LINE

-- ───── what the pages show ─────
-- two eyes that look somewhere. open: 0 shut
local function eyes(p: Ink.Pen, x: number, y: number, w: number, open: number, lx: number, ly: number, lift: number)
	if open < 0.06 then
		return
	end
	for side = -1, 1, 2 do
		p:oval(x + side * w * 0.62, y, w, w * 0.78 * open, side * -12, LINE, 1, lift, "neon")
		if open > 0.5 then
			p:oval(x + side * w * 0.62 + lx * w * 0.22, y + ly * w * 0.18, w * 0.4, w * 0.46, 0, INK, 1, lift + 0.014)
		end
	end
end

-- a blot folded in the middle. What do you see? x is measured from the fold: { x, y, wide, high, turn }
local BLOTS = {
	-- a splash
	{ { 0.2, 0.02, 0.86, 1.2, 0 }, { 0.72, 0.52, 0.66, 0.5, 30 }, { 0.76, -0.46, 0.74, 0.46, -24 }, { 1.24, 0.84, 0.36, 0.28, 30 }, { 1.36, 0.06, 0.56, 0.24, 4 }, { 1.3, -0.84, 0.4, 0.3, -30 }, { 0.36, 0.98, 0.32, 0.56, -14 }, { 0.42, -1.04, 0.28, 0.5, 14 }, { 1.78, 0.46, 0.17, 0.17, 0 } },
	-- a moth
	{ { 0.06, 0.0, 0.3, 1.3, 0 }, { 0.64, 0.46, 1.1, 0.6, 24 }, { 1.24, 0.8, 0.9, 0.46, 32 }, { 0.62, -0.26, 0.84, 0.54, -24 }, { 1.14, -0.6, 0.66, 0.36, -44 }, { 1.62, 1.02, 0.34, 0.24, 30 }, { 0.22, 0.86, 0.1, 0.5, -20 }, { 0.42, 1.18, 0.16, 0.16, 0 }, { 1.42, -0.96, 0.18, 0.3, -30 } },
	-- somebody who grins
	{ { 0.42, 0.86, 1.1, 0.5, -12 }, { 1.1, 0.5, 0.42, 0.9, 10 }, { 1.02, -0.36, 0.42, 0.9, -14 }, { 0.44, -0.98, 1.0, 0.32, 20 }, { 0.1, 0.12, 0.28, 0.8, 0 }, { 0.5, -0.16, 0.62, 0.2, 14 }, { 0.44, -0.56, 0.8, 0.13, 26 }, { 1.24, 1.16, 0.2, 0.62, -26 }, { 0.62, 0.3, 0.2, 0.2, 0 } },
	-- two hands, from the inside
	{ { 0.86, -0.5, 0.92, 0.84, 0 }, { 0.42, 0.24, 0.26, 0.98, 10 }, { 0.72, 0.5, 0.25, 1.06, 2 }, { 1.02, 0.46, 0.25, 1.0, -7 }, { 1.32, 0.22, 0.24, 0.84, -18 }, { 0.3, -0.62, 0.62, 0.26, -28 }, { 0.86, -1.06, 0.6, 0.4, 0 }, { 0.8, -1.3, 0.5, 0.24, 0 }, { 1.4, 0.62, 0.1, 0.1, 0 } },
}
local function blots(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local s = t / 2.3
	local n = math.floor(s)
	local f = Ease.back(math.clamp((s % 1) / 0.26, 0, 1))
	local a, b = BLOTS[(n - 1) % #BLOTS + 1], BLOTS[n % #BLOTS + 1]
	for i = 1, #b do
		local p0, p1 = a[i], b[i]
		if not l.low or i <= 7 then
			local x = lerp(p0[1], p1[1], f)
			local y = lerp(p0[2], p1[2], f) + 0.03 * math.sin(t * 2.3 + i)
			local w = math.max(0.05, lerp(p0[3], p1[3], f)) * (1 + 0.05 * math.sin(t * 3 + i * 1.7)) * k
			local h = math.max(0.05, lerp(p0[4], p1[4], f)) * (1 - 0.05 * math.sin(t * 3 + i * 1.7)) * k
			local turn = lerp(p0[5], p1[5], f)
			l:oval(1.12 - x, y, w, h, -turn, PALE, 1, 0.012 + 0.002 * i)
			r:oval(x - 1.12, y, w, h, turn, PALE, 1, 0.012 + 0.002 * i)
		end
	end
	if not l.low then
		-- it is still wet
		for i = 0, 1 do
			local g = (t * 0.45 + i * 0.5) % 1
			for side, p in { l, r } do
				p:oval((if side == 1 then 1 else -1) * (0.45 - i * 0.9), -0.4 - g * g * 0.95, 0.1, 0.12 + 0.16 * g, 0, PALE, 1, 0.012)
			end
		end
	end
end

-- how deep is it? Something down there would like to know as well
local function well(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 7.2) % 1
	local n = if l.low then 7 else 11
	for i = 0, n - 1 do
		local a = i * 360 / n + 4
		l:arc(0, 0.04, 1.02, a, a + 360 / n * 0.8, 1, 0.26, SOFT, k, 1, 0.012, "smooth")
	end
	l:arc(0, 0.04, 0.82, 90, 90 - 360, if l.low then 8 else 12, 0.06, LINE, k, 1, 0.024, "neon")
	-- a drop falls in. It takes a long time
	local fall = math.clamp(x / 0.3, 0, 1)
	if fall < 1 then
		local size = 0.4 * (1 - fall) ^ 1.5 + 0.03
		l:oval(0.1 * (1 - fall), 0.04 + 0.9 * (1 - fall) ^ 1.6, size, size * 1.25, 0, LINE, k, 0.05, "neon")
	end
	for i = 0, 1 do
		local w = math.clamp((x - 0.3 - i * 0.05) / 0.16, 0, 1)
		if w > 0 and w < 1 then
			l:arc(0, 0.04, 0.72 * w, 0, 360, 10, 0.06 * (1 - w) + 0.02, SOFT, 1, 1, 0.02, "smooth")
		end
	end
	local wake = math.clamp((x - 0.44) / 0.04, 0, 1) * (1 - math.clamp((x - 0.95) / 0.03, 0, 1))
	local look = math.sin(t * 1.1)
	eyes(l, 0, 0.0, 0.34, wake, 0.5 * look, 0.8, 0.04)
	if x > 0.58 then
		local more = math.clamp((x - 0.58) / 0.03, 0, 1) * (1 - math.clamp((x - 0.93) / 0.03, 0, 1))
		for i, q in { { -0.38, 0.4, 0.15 }, { 0.42, 0.34, 0.13 }, { -0.3, -0.42, 0.14 }, { 0.36, -0.36, 0.17 }, { 0.02, 0.56, 0.11 } } do
			if not l.low or i < 3 then
				local blink = if (t + i * 0.7) % 2.3 < 0.12 then 0.1 else 1
				eyes(l, q[1], q[2], q[3], more * blink, 0.5 * look, 0.8, 0.04)
			end
		end
	end
	-- the bucket goes down empty
	local down = if x < 0.34 then x / 0.34 elseif x < 0.6 then 1 elseif x < 0.82 then 1 - (x - 0.6) / 0.22 else 0
	local by = 0.42 - 2.1 * smooth(down)
	local tug = if x > 0.48 and x < 0.6 then math.sin(t * 40) * 0.03 else 0
	local spin = down * 700
	r:arc(0, 1.12, 0.22, 0, 360, 8, 0.08, LINE, k, 1, 0.02, "neon")
	for i = 0, 1 do
		local a = math.rad(spin + i * 90)
		r:line(-math.cos(a) * 0.2, 1.12 - math.sin(a) * 0.2, math.cos(a) * 0.2, 1.12 + math.sin(a) * 0.2, 0.05, SOFT, k, 0.02, "smooth")
	end
	r:line(-0.95, 1.12, -0.24, 1.12, 0.1, LINE, k, 0.012, "neon")
	r:line(0.24, 1.12, 0.95, 1.12, 0.1, LINE, k, 0.012, "neon")
	local top = math.max(by + 0.42, -1.4)
	r:line(0.2 + tug, 1.1, 0.02 + tug, top, 0.05, LINE, k, 0.014, "smooth")
	if by > -1.0 then
		r:arc(0, by + 0.1, 0.34, 20, 160, 4, 0.05, LINE, k, 1, 0.014, "neon")
		-- what looks out of it is new
		if x > 0.6 or x < 0.02 then
			local peek = math.clamp((x - 0.7) / 0.05, 0, 1)
			local blink = if t % 1.9 < 0.12 then 0.1 else 1
			r:oval(0, by + 0.16 * peek, 0.56, 0.5 * peek, 0, SLATE, k, 0.018)
			eyes(r, 0, by + 0.2 * peek, 0.19, peek * blink, math.sin(t * 2.2), 0, 0.032)
		end
		r:box(0, by - 0.28, 0.6, 0.5, 0, INK, k, 0.05)
		r:trace({ { -0.38, by }, { -0.28, by - 0.56 }, { 0.28, by - 0.56 }, { 0.38, by } }, 0.09, LINE, k, 1, 0.062, "neon")
		r:line(-0.4, by, 0.4, by, 0.1, LINE, k, 0.062, "neon")
		r:line(-0.33, by - 0.28, 0.33, by - 0.28, 0.06, SOFT, k, 0.062, "smooth")
	end
	r:line(-0.98, -1.3, 0.98, -1.3, 0.07, SOFT, k, 0.012, "smooth")
end

-- the ink on the page rises, and it has teeth
local function rising(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 6.6) % 1
	local full = smooth(math.clamp(x / 0.32, 0, 1)) * (1 - smooth(math.clamp((x - 0.86) / 0.14, 0, 1)))
	local level = -1.36 + 1.12 * full * k
	for n, p in { l, r } do
		local far = (n - 1) * 2.4
		local function top(px: number): number
			return level + (0.09 * math.sin((px + far) * 2.6 + t * 2.4) + 0.05 * math.sin((px + far) * 5 - t * 3.1)) * full
		end
		local cols = if p.low then 3 else 5
		for i = 0, cols - 1 do
			local w = 2.24 / cols
			local px = -1.12 + (i + 0.5) * w
			local h = top(px) + 1.42
			if h > 0.05 then
				p:box(px, -1.42 + h / 2, w * 1.02, h, 0, ASH, 1, 0.024)
			end
		end
		-- three spikes on every page, one after the other. The last ones meet over the fold
		for i = 0, 2 do
			local order = if n == 1 then i else 2 - i
			local s = math.clamp((x - 0.4 - order * 0.06) / 0.05, 0, 1)
			local melt = smooth(math.clamp((x - 0.76) / 0.1, 0, 1))
			local go = Ease.back(s) * (1 - melt)
			if go > 0.03 then
				local way = if n == 1 then 1 else -1
				local px = way * (-0.74 + order * 0.6)
				local tall = (0.8 + order * 0.42) * go
				local lean = way * (6 + order * 7)
				local cy = top(px) + tall * 0.24
				p:petal(px + way * 0.05 * go, cy, tall * 1.6, 0.4, 90 - lean, LINE, 1, 0.006, "neon")
				p:petal(px + way * 0.05 * go, cy - 0.03, tall * 1.42, 0.25, 90 - lean, INK, 1, 0.012)
			end
		end
		local line = {}
		for i = 0, if p.low then 4 else 7 do
			local px = -1.12 + 2.24 * i / (if p.low then 4 else 7)
			line[i + 1] = { px, top(px) }
		end
		p:trace(line, 0.1, LINE, k, 1, 0.075, "neon")
		if full > 0.6 then
			-- it does not swim alone
			local go = math.clamp((full - 0.6) / 0.2, 0, 1)
			local blink = if (t + n) % 2.6 < 0.13 then 0.1 else 1
			local ex = (if n == 1 then -0.3 else 0.3) + 0.5 * math.sin(t * 0.8 + n * 2)
			eyes(p, ex, math.min(-0.78, level - 0.42), 0.24, go * blink, math.cos(t * 0.8 + n * 2), 0.6, 0.044)
		end
	end
end

-- what it earns, seen from the page side: blots in the corners that run down
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	p:oval(x + out * 0.03, y + up * 0.07, 0.42, 0.26, 0, LINE, 1, 0.05, "neon")
	for i = 1, math.min(rank, 2) do
		local long = 0.66 - i * 0.18
		p:petal(x + out * (0.28 - i * 0.17), y - up * long * 0.36, long, 0.09, 90, LINE, 1, 0.05, "neon")
		p:oval(x + out * (0.28 - i * 0.17), y - up * long * 0.82, 0.1, 0.12, 0, LINE, 1, 0.05, "neon")
	end
end
-- a drop with a white rim
local function drop(d: any, at: CFrame, size: number, a: number, white: boolean?)
	d:ball(at, Vector3.new(size * 0.8, size * 1.35, size * 0.2), LINE, a, "neon")
	if not white then
		d:ball(at, Vector3.new(size * 0.56, size * 1.08, size * 0.6), INK, a)
	end
end
-- a spike of ink, from its foot
local function spike(d: any, foot: CFrame, tall: number, wide: number, a: number)
	if tall > 0.05 then
		local at = foot * CFrame.new(0, tall * 0.42, 0)
		d:ball(at, Vector3.new(wide * 1.26, tall * 1.03, wide * 0.24), LINE, a, "neon")
		d:ball(at, Vector3.new(wide, tall, wide), INK, a)
	end
end
local function sign(d: any, at: CFrame, w: number, a: number, _i: number, _t: number)
	drop(d, at, w * 0.6, a)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local seeing, coiled, vast, awake = rank >= 1, rank >= 2, rank >= 3, rank >= 4
	s:palette(Dark.tones)
	s:grain({ steel = "metal", pale = "smooth" })
	local b = Binding.new(s, { w = 1.42, thick = 0.5, pw = 1.36, ph = 2.02, lean = 15, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 3.4 })
	local edge, edge2 = Dark.edge, Dark.edge2
	local flat: any = { shadow = false }
	local two: any = { d = 2, shadow = false }

	-- ───── covers: one blot, folded in the middle ─────
	b:both(function(p, side)
		p:plate(0.03, -1.12, 1.42, 1.12, 0.1, 0.14, "black")
		for i, q in {
			{ 1.38, 0.86, 0.86 }, { 1.6, 0.28, 0.62 }, { 1.42, -0.34, 0.92 }, { 1.44, -0.98, 0.6 }, { 0.92, -1.14, 0.66 }, { 0.42, -1.08, 0.46 }, { 0.98, 1.12, 0.6 }, { 0.42, 1.08, 0.44 },
			{ 1.96, 0.72, 0.2 }, { 2.04, -0.36, 0.26 }, { 1.34, 1.52, 0.18 }, { 1.86, -1.14, 0.17 },
		} do
			if i <= 9 or rank >= 1 then
				Dark.disc(p, q[1], q[2], q[3], 0.1, 0.14, if i % 3 == 0 then "coal" else "black", if i <= 8 then flat else two, 0.045)
			end
		end
		-- what has run down and dried
		for i, q in { { 1.42, -1.0, 1.9, 0.26 }, { 1.0, -1.2, 1.66, 0.2 }, { 0.5, -1.1, 1.48, 0.17 } } do
			Dark.leaf(p, q[1], q[2], q[1] + 0.02, -q[3], q[4], 0.1, "black", if i == 3 then two else nil, 0.04)
		end
		-- the shine on the wet side
		p:oval(0.4, 0.9, 0.98, 0.98, 0.13, 0.19, 0.05, "ash", two)
		p:oval(1.2, 0.5, 1.3, 0.06, 0.1, 0.19, 0.05, "ash", two)
		if seeing then
			local n = if side == 1 then "LookF" else "LookB"
			p:oval(0.52, 0.12, 1.02, 0.02, 0.36, 0.2, 0.1, "edge", edge)
			s:bone(n, p.bone, { side * 0.77, 0.07, 0.25 })
			s:ball(n, { 0.19, 0.24, 0.1 }, { 0, 0, 0 }, "black", { shadow = false })
		end
		if vast then
			-- small eyes in the margin, on the side of the reader
			for i, q in { { 1.6, 0.3, 0.2 }, { 1.52, -0.32, 0.26 }, { 1.5, 0.92, 0.17 } } do
				p:oval(q[1] - q[3] / 2, q[2] + 0.03, q[1] + q[3] / 2, q[2] - 0.03, q[3] * 0.72, 0.02, 0.05, "edge", if i < 3 then edge else edge2)
				p:dome(q[1], q[2], q[3] * 0.4, -0.015, 0.03, "black", flat)
			end
		end
	end)

	-- ───── spine, and the bottle that is to blame ─────
	s:box("Spine", { 0.52, 2.24, 0.34 }, { 0, 0, 0.12 }, "coal")
	for i, y in { -0.7, 0, 0.7 } do
		s:ball("Spine", { 0.62, 0.34, 0.5 }, { 0, y, 0.12 }, "black", if i == 2 then flat else two)
	end
	s:bone("Bottle", "Spine", { 0.34, 1.86, 0.1 }, { 0, 0, 0 })
	s:bone("Glass", "Bottle", { 0, 0, 0 }, { 0, 0, 118 })
	local g = Binding.pen(s, "Glass", 1)
	Dark.plate(g, { { -0.42, -0.4 }, { 0.42, -0.4 }, { 0.42, 0.26 }, { 0.2, 0.42 }, { -0.2, 0.42 }, { -0.42, 0.26 } }, 0, 0.5, "slate", nil, nil, 0.045)
	s:cyl("Glass", 0.34, 0.2, { 0, 0.5, 0 }, "steel")
	s:cyl("Glass", 0.44, 0.08, { 0, 0.62, 0 }, "pale")
	for _, z in { 0.26, -0.26 } do
		g:plate(-0.26, -0.26, 0.26, 0.12, z, 0.02, "pale", flat)
		g:bar(-0.17, -0.02, 0.17, -0.02, 0.05, z, 0.035, "black", two)
		g:bar(-0.17, -0.13, 0.08, -0.13, 0.05, z, 0.035, "black", two)
	end
	-- the ink that runs out of it, over the back of the book
	s:curve("Spine", { { -0.22, 1.56, 0.1, 0.24 }, { -0.36, 1.4, 0.1, 0.27 }, { -0.3, 1.12, 0.12, 0.34 }, { -0.12, 0.98, 0.16, 0.5 } }, 5, "black", { long = 3 })
	Dark.disc(Binding.pen(s, "Spine", 1), -0.1, 1.1, 0.62, 0.12, 0.3, "black", flat, 0.05)
	Dark.disc(Binding.pen(s, "Spine", 1), 0.22, 1.06, 0.4, 0.12, 0.26, "black", flat, 0.045)

	-- ───── the puddle ─────
	s:bone("Pool", "Spine", { 0, -2.06, 0 })
	s:cyl("Pool", 2.5, 0.07, { 0, 0, 0 }, "black", flat)
	s:cyl("Pool", 2.62, 0.035, { 0, 0, 0 }, "edge", edge)
	for i, q in { { 1.2, 0.3, 0.9 }, { -1.16, -0.26, 1.0 }, { 0.5, -0.94, 0.8 }, { -0.5, 0.96, 0.7 } } do
		s:cyl("Pool", q[3], 0.068, { q[1], 0, q[2] }, "black", if i < 3 then flat else two)
		s:cyl("Pool", q[3] + 0.12, 0.034, { q[1], 0, q[2] }, "edge", if i < 3 then edge else edge2)
	end
	local alive: { { any } } = { { "Glass", "rz", 5, 3 }, { "Bottle", "y", 0.05, 3, 0.2 } }
	if seeing then
		for _, n in { "LookF", "LookB" } do
			table.insert(alive, { n, "x", 0.07, 3 })
		end
	end
	-- arms that come out of it: a thick half, and a half that curls. angles: from upright, outwards
	local function arm(name: string, side: number, x: number, z: number, step: number, wide: number, angles: { number })
		local tip = name .. "Tip"
		s:bone(name, "Pool", { side * x, 0, z })
		local p = Binding.pen(s, name, side)
		local px, py = 0, -0.1
		for i, angle in angles do
			if i == 6 then
				s:bone(tip, name, { side * px, py, 0 })
				p, px, py = Binding.pen(s, tip, side), 0, 0
			end
			local dx, dy = math.sin(math.rad(angle)) * step, math.cos(math.rad(angle)) * step
			local w = wide * (1 - (i - 1) / #angles * 0.86)
			local x0, y0, x1, y1 = px - dx * 0.3, py - dy * 0.3, px + dx * 1.3, py + dy * 1.3
			p:oval(x0, y0, x1, y1, w + 0.09, 0, 0.05, "edge", edge)
			p:oval(x0, y0, x1, y1, w, 0, w * 0.8, "black", flat)
			if i > 4 and i < 9 then
				p:dome(px + dx * 0.5 - dy / step * w * 0.2, py + dy * 0.5 + dx / step * w * 0.2, w * 0.42, -w * 0.34, 0.08, "pale", two)
			end
			px, py = px + dx, py + dy
		end
		local phase = if side > 0 then 0 else 0.5
		table.insert(alive, { name, "rz", side * 4, 3, phase + x })
		table.insert(alive, { tip, "rz", side * 13, 3, phase + x + 0.25 })
	end
	if coiled then
		for side = -1, 1, 2 do
			arm(if side == 1 then "ArmL" else "ArmR", side, 1.12, 0.3, 0.42, 0.36, { 82, 68, 52, 34, 16, -2, -30, -66, -108, -152 })
		end
	end
	if vast then
		for side = -1, 1, 2 do
			arm(if side == 1 then "FarL" else "FarR", side, 1.2, 0.7, 0.58, 0.44, { 74, 60, 44, 28, 14, 0, -24, -60, -102, -148 })
		end
	end
	if awake then
		-- a crown of spikes round the puddle
		for i = 0, 8 do
			local a = i * math.pi * 2 / 9 + 0.2
			local x, z = math.sin(a), math.cos(a)
			local tall = 0.62 + 0.3 * rand(i * 3.3)
			s:ball("Pool", { 0.24, tall * 1.5, 0.24 }, { x * 1.24, tall * 0.3, z * 1.0 }, "black", { rot = { z * 20, 0, -x * 20 }, shadow = false })
			s:ball("Pool", { 0.31, tall * 1.56, 0.07 }, { x * 1.24, tall * 0.3, z * 1.0 }, "edge", { rot = { z * 20, 0, -x * 20 }, mat = "neon", shadow = false, line = false })
		end
	end

	-- ───── animation ─────
	-- a: the bottle tips further, in degrees. b: the arms lift, in degrees. c: how far the book has sunk, the puddle stays where it is
	local own: Dark.Own = {
		stands = { "Bottle", "Pool" },
		act = function(o, tip, lift, sunk, open)
			o.Bottle = b:mid(open, { 0, 0, tip })
			o.Pool = b:mid(open, { 0, 0, 0, y = sunk })
			o.ArmL, o.ArmR = { 0, 0, lift * 0.6 }, { 0, 0, -lift * 0.6 }
			o.ArmLTip, o.ArmRTip = { 0, 0, lift }, { 0, 0, -lift }
			o.FarL, o.FarR = { 0, 0, lift * 0.5 }, { 0, 0, -lift * 0.5 }
			o.FarLTip, o.FarRTip = { 0, 0, lift * 0.8 }, { 0, 0, -lift * 0.8 }
		end,
		alive = alive,
	}
	Dark.films(b, own, {
		idle = {
			flutter = 1.4, waves = { { "Book", "rz", 1.2, 3 }, { "Book", "ry", 2, 6, 0.1 } },
			cues = { { 1.0, "drip" }, { 2.72, "drip" }, { 3.3, "splash" }, { 5.2, "drip" } }, turns = { { 0.6, 1, 0.8 }, { 4.6, 1, 0.8 } },
			{ 0, "o1 p11 y0 a0 b0 c0 h0" }, { 1.4, "o1 y.03 a4 b4 c-.03" }, { 2.3, "o.98 p13 y-.26 a-6 b14 c.26 h.3", "smooth" }, { 2.8, "o.88 p16 l3 y-.66 a-16 b34 c.66 h.6", "in" }, { 3.1, "o.84 p16 l-3 y-.72 a-12 b38 c.72 h.6" },
			{ 3.3, "o1.12 p5 l0 y.34 a24 b-26 c-.34 h1 r.04 t3", "out" }, { 3.62, "o.98 p13 y-.1 a-8 b10 c.1 h.6 r.5 t3", "smooth" }, { 3.95, "o1.02 p11 y.05 a5 b-5 c-.05 h.3 r.98 t3", "smooth" }, { 4.3, "o1 y0 a0 b0 c0 h0" }, { 6, "o1 p11 y0 a0 b0 c0 h0" },
		},
		rest = { waves = { { "Book", "rz", 1.5, 4.5 }, { "Book", "ry", 5, 4.5 } }, cues = { { 2.4, "drip" } }, { 0, "o0 y0 h0 a0 b0 c0" }, { 2.0, "o0 y-.2 a-6 b10 c.2", "smooth" }, { 2.6, "o0 y-.3 a-10 b16 c.3" }, { 2.9, "o0 y.12 a10 b-10 c-.12 h.4", "out" }, { 3.3, "o0 y0 a0 b0 c0", "smooth" }, { 4.5, "o0 y0 h0 a0 b0 c0" } },
		-- one drop falls. The puddle opens, and the book comes up
		appear = { cues = { { 0.24, "drip" }, { 0.5, "splash" } }, { 0, "o0 y-2 h1 r0 t9 a-50 b80 c2" }, { 0.26, "o0 y-2 h1 r.4 t9 a-50 b80 c2" }, { 0.6, "o0 y-.6 h2 r1 t9 a40 b30 c.6", "in" }, { 0.84, "o1.24 y.4 p4 h2 r.05 t3 a30 b-30 c-.4", "back" }, { 1.35, "o1 y0 p11 h0 r.98 t3 a0 b0 c0", "smooth" } },
		-- an arm out of the page
		basic = { { 0, "o1 p11 a0 b0 c0" }, { 0.12, "o1.06 p16 l10 z.16 a-10 b16 c0 h1 r0 t4", "out" }, { 0.24, "o1.1 p0 l-14 z-.24 a14 b-26 c0 h1.8 r.4 t4", "in" }, { 0.42, "o1 p11 l0 z0 a0 b0 c0 h0 r1 t4", "smooth" } },
		-- spits
		skill1 = { { 0, "o1 p11 y0 a0 b0 c0" }, { 0.28, "o.74 p22 y-.2 z.3 a-20 b30 c.2 h1.2 r0 t1", "out" }, { 0.4, "o1.36 p-8 y.12 z-.35 a30 b-30 c-.12 h2.3 r.04 t1", "in" }, { 0.72, "o1.1 p6 y0 z-.1 a0 b-10 c0 h1.4 r.6 t1" }, { 1, "o1 p11 z0 a0 b0 c0 h0 r1 t1", "smooth" } },
		-- somewhere else the ground gets teeth
		skill2 = { { 0, "o1 p11 y0 a0 b0 c0" }, { 0.32, "o.9 p22 y-.6 a-20 b36 c.6 h1.6 r.1 t2", "in" }, { 0.46, "o1.36 p-4 y.3 a30 b-40 c-.3 h2.8 r.3 t2", "out" }, { 0.95, "o1.28 p-2 y.24 a10 b-34 c-.24 h2.4 r.7 t2" }, { 1.4, "o1 p11 y0 a0 b0 c0 h0 r1 t2", "smooth" } },
		-- it sinks for good. Then the whole floor is ink, and it has eyes
		burst = {
			{ 0, "o1 p11 y0 a0 b0 c0" }, { 0.3, "o.8 p18 y-.4 a-20 b20 c.4 h.8", "in" }, { 0.75, "o.3 p10 y-1.2 l0 a-60 b50 c1.2 h1.7", "in" }, { 1.32, "o0 p0 y-1.9 l0 a-90 b80 c1.9 h2.7" },
			{ 1.5, "o1.4 y.7 p-10 z-.3 a40 b-46 c-.7 h3.6 r.05", "back" }, { 2.0, "o1.34 y.64 p-8 a10 b-40 c-.64 h3.3 r.5" }, { 2.14, "o1.06 y.1 p6 a-10 b10 c-.1 h1.8 r.8", "in" }, { 2.5, "o1 y0 z0 p11 a0 b0 c0 h0 r1", "smooth" },
		},
		open = { { 0, "o1 p11 y0 a0 b0 c0" }, { 0.34, "o.3 y-1.0 p14 a-40 b40 c1.0 h1", "in" }, { 0.74, "o0 y-1.6 a-70 b70 c1.6 h2" }, { 0.96, "o1.38 y1 p-8 a50 b-44 c-1 h3 r.1", "back" }, { 1.5, "o1.24 y.94 p-2 a0 b-30 c-.94 h2.7 r.8", "smooth" }, { 2.5, "o1.3 y1.08 p-4 a10 b-38 c-1.08 h2.9 r1", "smooth" } },
		close = { { 0, "o1 p11 y0 a0 b0 c0" }, { 0.16, "o1.1 y.1 a10 b-14 c-.1", "out" }, { 0.34, "o0 y-.3 p0 a-20 b24 c.3 h1", "in" }, { 0.5, "o0 l3 y.06 a6 b-6 c-.06 h.4" }, { 0.7, "o0 l0 y0 a0 b0 c0", "smooth" } },
	})

	-- ───── aura: ink that falls upwards ─────
	s:aura(function(d, t, c)
		local heat, ring, throw = Binding.drive(c)
		Ink.show(b, d, t, c, { blots, well, rising }, { rank = rank, corner = corner, sign = sign, hot = heat, shine = Dark.SHINE })
		local power = c.power
		local spine, pool = c.bone("Spine"), c.bone("Pool")
		local hot = math.min(heat, 3)
		local n = if d.low then 4 else 7 + rank
		for i = 1, n do
			local f = (t * (0.24 + 0.1 * rand(i * 2.1)) * (1 + 0.5 * hot) + rand(i * 3.7)) % 1
			local a = i * 2.4
			local r = 0.5 + 1.0 * rand(i * 5.3)
			local at = pool * CFrame.new(math.sin(a) * r * 1.5, 0.1 + f * f * 4.1, 0.2 + math.cos(a) * r * 0.7)
			drop(d, at, (0.2 + 0.12 * rand(i * 7)) * math.min(1, f * 6, (1 - f) * 4), power, awake and i % 3 == 0)
		end
		-- the rings where they leave
		for i = 0, if d.low then 0 else 1 do
			local f = (t * 0.6 + i * 0.5) % 1
			d:ring(pool * CFrame.new(0.4 - i * 0.9, 0.05, 0), 0.15 + 0.7 * f, 0.03, SOFT, power * (1 - f))
		end
		if throw > 8 then
			if ring < 0.42 then
				local f = ring / 0.4
				drop(d, pool * CFrame.new(0, 3.4 * (1 - f * f) + 0.1, 0), 0.5, power)
			else
				local f = (ring - 0.42) / 0.58
				d:ring(pool * CFrame.new(0, 0.06, 0), 0.4 + 2.4 * f, 0.14 * (1 - f) + 0.03, LINE, power * (1 - f * 0.6))
			end
		elseif throw > 3.6 then
			-- the whip: it goes out low and comes across
			if ring > 0.02 and ring < 0.98 then
				local reach = math.sin(math.min(1, ring * 1.5) * math.pi / 2) * (1 - math.clamp((ring - 0.72) / 0.28, 0, 1))
				local side = lerp(-1.6, 1.5, Ease.outCubic(ring))
				local base = spine * CFrame.new(0, 0, -0.4)
				local p0, p1 = base.Position, (base * CFrame.new(-side * 0.9, 1.1, -1.6 * reach)).Position
				local p2, p3 = (base * CFrame.new(side * 0.4, 0.9, -3.6 * reach)).Position, (base * CFrame.new(side, -0.3, -4.9 * reach)).Position
				local last = p0
				local many = if d.low then 6 else 11
				for i = 1, many do
					local u = i / many
					local v = 1 - u
					local q = p0 * (v * v * v) + p1 * (3 * v * v * u) + p2 * (3 * v * u * u) + p3 * (u * u * u)
					local w = 0.46 * (1 - u * 0.8)
					local mid = Kit.Draw.along((last + q) / 2, q - last)
					local long = (q - last).Magnitude
					if long > 0.02 then
						d:box(mid, Vector3.new(w + 0.12, long * 1.1, 0.06), LINE, power, "neon")
						d:post(mid, w, long * 1.12, INK, power)
					end
					last = q
				end
			end
		elseif throw > 2.6 then
			-- plop
			if ring > 0.02 and ring < 0.98 then
				d:ring(pool * CFrame.new(0, 0.06, 0), 0.6 + 1.9 * Ease.outQuad(ring), 0.12 * (1 - ring) + 0.02, LINE, power * (1 - ring))
				local many = if d.low then 5 else 10
				for i = 1, many do
					local a = i * math.pi * 2 / many
					local r = 0.5 + 1.7 * ring
					local y = 3.4 * ring - 4.4 * ring * ring + 0.2
					if y > 0 then
						drop(d, pool * CFrame.new(math.sin(a) * r * 1.2, y * (0.8 + 0.5 * rand(i)), math.cos(a) * r * 0.8), 0.26, power)
					end
				end
			end
		elseif throw > 1.6 then
			-- spikes out of a puddle in front of it, a ring that closes
			local at = spine * CFrame.new(0, -1.7, -4)
			local grow = Ease.outCubic(math.clamp(ring / 0.26, 0, 1))
			local gone = math.clamp((ring - 0.8) / 0.18, 0, 1)
			d:disc(at, 2.3 * grow * (1 - gone), INK, power)
			d:ring(at * CFrame.new(0, 0.02, 0), 2.4 * grow * (1 - gone), 0.1, LINE, power)
			local many = if d.low then 5 else 9
			for i = 1, many do
				local a = i * math.pi * 2 / many
				local go = Ease.back(math.clamp((ring - 0.24 - (i % 3) * 0.04) / 0.12, 0, 1)) * (1 - gone)
				local close = smooth(math.clamp((ring - 0.4) / 0.25, 0, 1))
				local r = lerp(1.7, 1.15, close)
				local lean = lerp(-0.25, 0.52, close)
				spike(d, at * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, r) * CFrame.Angles(-lean, 0, 0) * CFrame.Angles(0, -a, 0), 3.1 * go * (0.8 + 0.3 * rand(i)), 0.44, power)
			end
		elseif throw > 0.6 then
			if ring > 0.02 and ring < 0.98 then
				local f = math.min(1, ring / 0.7)
				local at = spine * CFrame.new(0, 0.2 + 0.5 * math.sin(f * math.pi), -0.8 - f * 4.8)
				if ring < 0.7 then
					d:ball(at, Vector3.new(0.95, 0.95, 0.3), LINE, power, "neon")
					d:ball(at, 0.8 + 0.08 * math.sin(t * 30), INK, power)
					for i = 1, if d.low then 2 else 5 do
						drop(d, at * CFrame.new(0.3 * math.sin(i * 3 + t * 9), 0.2 * math.cos(i * 2.2), 0.45 * i), 0.36 - i * 0.05, power)
					end
				else
					local g = Ease.outCubic((ring - 0.7) / 0.28)
					for i = 1, if d.low then 5 else 10 do
						local a = i * 2.4
						drop(d, at * CFrame.new(math.sin(a) * 1.9 * g, math.cos(a) * 1.7 * g - g * g * 0.6, 0) * CFrame.Angles(0, 0, -a), 0.6 * (1 - g * 0.7), power)
					end
				end
			end
		end
		if heat > 1.9 and throw < 0.5 then
			-- the floor is gone
			local k = Ease.outCubic(math.clamp((heat - 1.9) / 1.1, 0, 1))
			d:disc(pool * CFrame.new(0, -0.05, 0), 4.6 * k, INK, power)
			d:ring(pool * CFrame.new(0, -0.03, 0), 4.7 * k, 0.12, LINE, power)
			for i = 1, if d.low then 3 else 7 do
				local a = i * 2.4 + 0.6
				local r = (1.6 + 0.4 * i) * k
				local at = pool * CFrame.new(math.sin(a) * r, 0.02, math.cos(a) * r * 0.8)
				local blink = if (t * 1.3 + i * 0.37) % 1 < 0.08 then 0.1 else 1
				d:ball(at, Vector3.new(0.78, 0.06, 0.46 * blink), LINE, power * k, "neon")
				d:ball(at * CFrame.new(0.08 * math.sin(t * 2 + i), 0.02, 0), Vector3.new(0.28, 0.08, 0.34 * blink), INK, power * k)
			end
			local many = if d.low then 6 else 11
			for i = 1, many do
				local a = i * math.pi * 2 / many + 0.3
				local close = smooth(math.clamp((heat - 2.9) / 0.7, 0, 1))
				local r = lerp(4.2, 2.7, close) * k
				spike(d, pool * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, r) * CFrame.Angles(-0.32 * close, 0, 0) * CFrame.Angles(0, -a, 0), (2.2 + 1.8 * close) * k * (0.8 + 0.3 * rand(i * 3)), 0.5, power)
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), if throw > 0.5 then 0 else ring, 2.6 + hot * 0.4, Dark.SOFT, LINE)
		Binding.glow(d, c, LINE, heat * 0.7 + 0.08, power)
	end)
end
