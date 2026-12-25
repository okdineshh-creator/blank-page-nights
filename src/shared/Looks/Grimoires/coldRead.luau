--!strict
-- Cold Read: the book of Rimejaw. It lay on a mountain until the winter had grown through every page. The covers are two jaws of
-- black ice with teeth along the edge, there is snow on them that never melts, and it wears the antlers of whoever tried it last.
-- Habit: it shivers, its teeth chatter, it breathes out a small cloud. Then it bites, just to see if somebody was there.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Dark = require(script.Parent.Shared.Dark)
local Ease = Kit.Ease
local rand, lerp, smooth = Ease.rand, Ease.lerp, Ease.smooth
local INK, SLATE, ASH, SOFT, PALE, LINE = Dark.INK, Dark.SLATE, Dark.ASH, Dark.SOFT, Dark.PALE, Dark.LINE

-- ───── what the pages show ─────
-- a row of teeth on a gum. up: 1 the lower jaw, -1 the upper one
local function teeth(p: Ink.Pen, y: number, up: number, k: number)
	local n = if p.low then 3 else 4
	for i = 0, n - 1 do
		local x = -0.78 + 1.56 * i / (n - 1) + (if up > 0 then -0.06 else 0.08)
		local tall = (if i % 2 == 0 then 0.94 else 0.66) * k
		local w = 0.21
		p:petal(x, y + up * tall * 0.24, tall * 0.92, w * 1.5, 90, INK, 1, 0.05)
		p:line(x - w, y, x, y + up * tall, 0.085, LINE, 1, 0.06, "neon")
		p:line(x + w, y, x, y + up * tall, 0.085, LINE, 1, 0.062, "neon")
	end
	p:line(-1.12, y - up * 0.02, 1.12, y - up * 0.02, 0.1, LINE, 1, 0.074, "neon")
	p:box(0, y - up * 0.17, 2.24, 0.22, 0, SLATE, 1, 0.07)
end
local function fir(p: Ink.Pen, x: number, y: number, tall: number, k: number, rows: number?)
	p:line(x, y, x, y + tall * 0.2 * k, 0.1, SOFT, 1, 0.014, "smooth")
	for i = 0, (rows or 3) - 1 do
		local w = tall * (0.36 - i * 0.09)
		local yy = y + tall * (0.18 + i * 0.26)
		for side = -1, 1, 2 do
			p:line(x + side * w, yy, x, yy + tall * 0.3, 0.09, LINE, k, 0.02 + i * 0.004, "neon")
		end
		if i == 0 or not p.low then
			p:line(x - w, yy, x + w, yy, 0.07, LINE, k, 0.02, "smooth")
		end
	end
end

-- breakfast
local function bite(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	for n, p in { l, r } do
		local x = ((t + (n - 1) * -0.9) / 6) % 1
		local shut = if x < 0.3 then smooth(x / 0.3) * 0.24 elseif x < 0.34 then lerp(0.24, 1, ((x - 0.3) / 0.04) ^ 2) elseif x < 0.46 then 1 - 0.05 * math.abs(math.sin((x - 0.34) / 0.12 * math.pi * 3)) else 1 - smooth(math.clamp((x - 0.46) / 0.16, 0, 1))
		local eaten = x > 0.33
		local tremble = if x > 0.14 and x < 0.33 then math.sin(t * 50) * 0.02 else 0
		p:line(-1.0, -0.86, 1.0, -0.86, 0.07, SOFT, k, 0.012, "smooth")
		if n == 1 then
			-- a man of snow
			if not eaten then
				p:oval(tremble, -0.56, 0.66, 0.6, 0, LINE, k, 0.016, "neon")
				p:oval(tremble, -0.1, 0.5, 0.46, 0, LINE, k, 0.02, "neon")
				p:oval(tremble, 0.26, 0.36, 0.34, 0, LINE, k, 0.024, "neon")
				for side = -1, 1, 2 do
					p:line(side * 0.2 + tremble, -0.04, side * 0.56, 0.12 + (if x > 0.14 then 0.24 else 0), 0.05, SOFT, k, 0.02, "smooth")
					p:oval(side * 0.07 + tremble, 0.3, 0.06, if x > 0.14 then 0.1 else 0.06, 0, INK, k, 0.04)
				end
				p:oval(tremble, -0.1, 0.06, 0.06, 0, INK, k, 0.036)
			end
			-- his hat
			local fall = math.clamp((x - 0.62) / 0.1, 0, 1)
			if not eaten or x > 0.6 then
				local hy = if eaten then 0.9 - 1.66 * fall * fall else 0.45 + (if x > 0.14 then math.abs(tremble) * 3 else 0)
				local tilt = if eaten then 14 * math.sin(fall * 9) else 0
				p:box(tremble, hy, 0.5, 0.08, tilt, SOFT, k, 0.034, "smooth")
				p:box(tremble, hy + 0.17, 0.3, 0.28, tilt, SOFT, k, 0.034, "smooth")
				p:box(tremble, hy + 0.09, 0.3, 0.07, tilt, LINE, k, 0.046, "neon")
			end
		else
			fir(p, tremble, -0.86, 1.5, k, if eaten then 1 else 3)
			if eaten then
				for i = -1, 1 do
					p:line(i * 0.2 - 0.1, -0.24, i * 0.2, -0.36 - 0.06 * i * i, 0.06, LINE, k, 0.03, "neon")
				end
			end
		end
		teeth(p, lerp(1.62, 0.42, shut), -1, k)
		teeth(p, lerp(-1.62, -0.5, shut), 1, k)
		local burst = math.clamp((x - 0.335) / 0.14, 0, 1)
		if burst > 0 and burst < 1 then
			for i = 1, if p.low then 4 else 9 do
				local a = i * 2.4
				local d = Ease.outCubic(burst) * (0.7 + 0.6 * rand(i * 3))
				p:box(math.cos(a) * d, math.sin(a) * d * 0.9 - burst * burst * 0.5, 0.15, 0.15, i * 40 + burst * 300, LINE, 1 - burst, 0.1, "neon")
			end
		end
	end
end

-- it snows until nobody is home
local function snowed(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 7.4) % 1
	local deep = smooth(math.clamp((x - 0.1) / 0.62, 0, 1)) * (1 - smooth(math.clamp((x - 0.92) / 0.08, 0, 1)))
	local level = -1.14 + 1.36 * deep
	-- the hut, with somebody in it
	local wind = 0.05 * math.sin(t * 1.4)
	l:line(-0.5, -1.2, -0.5, -0.3, 0.1, LINE, k, 0.014, "neon")
	l:line(0.44, -1.2, 0.44, -0.3, 0.1, LINE, k, 0.014, "neon")
	l:line(-0.76, -0.36, -0.03, 0.34, 0.12, LINE, k, 0.018, "neon")
	l:line(0.7, -0.36, -0.03, 0.34, 0.12, LINE, k, 0.018, "neon")
	l:line(0.3, 0.06, 0.3, 0.46, 0.15, SOFT, k, 0.012, "smooth")
	local lit = level < -0.72 or x > 0.92
	l:box(-0.03, -0.6, 0.34, 0.34, 0, if lit then LINE else SLATE, k, 0.014, if lit then "neon" else "smooth")
	l:line(-0.03, -0.44, -0.03, -0.76, 0.05, INK, k, 0.026)
	l:line(-0.2, -0.6, 0.14, -0.6, 0.05, INK, k, 0.026)
	if deep < 0.96 then
		for i = 0, 2 do
			local f = (t * 0.5 + i / 3) % 1
			l:oval(0.3 + f * 0.5 + wind, 0.56 + f * 0.62, 0.14 + 0.24 * f, 0.12 + 0.2 * f, 0, SOFT, (1 - f) * k, 0.02)
		end
	end
	fir(r, -0.5, -1.2, 1.7, k)
	fir(r, 0.46, -1.2, 1.3, k)
	r:oval(0.5, 0.94, 0.52 * k, 0.52 * k, 0, LINE, 1, 0.012, "neon")
	r:oval(0.62, 1.02, 0.46 * k, 0.46 * k, 0, INK, 1, 0.026)
	for n, p in { l, r } do
		-- the drift
		local cols = if p.low then 3 else 5
		for i = 0, cols - 1 do
			local w = 2.24 / cols
			local px = -1.12 + (i + 0.5) * w
			local h = level + 0.1 * math.sin(px * 2.4 + n * 2) + 1.42
			p:box(px, -1.42 + h / 2, w * 1.03, h, 0, ASH, 1, 0.034)
		end
		local line = {}
		for i = 0, 6 do
			local px = -1.12 + 2.24 * i / 6
			line[i + 1] = { px, level + 0.1 * math.sin(px * 2.4 + n * 2) }
		end
		p:trace(line, 0.12, LINE, k, 1, 0.046, "neon")
		for i = 1, if p.low then 5 else 11 do
			local f = (t * (0.22 + 0.14 * rand(i * 2.7)) + rand(i * 5.1 + n)) % 1
			local fy = 1.4 - f * 2.8
			if fy > level then
				local size = 0.07 + 0.06 * rand(i * 3.9)
				p:box(((rand(i * 1.9 + n * 3) - 0.5) * 2.3 + 0.18 * math.sin(f * 9 + i) + f * 0.4 + 1.1) % 2.2 - 1.1, fy, size, size, 45, LINE, k, 0.06, "neon")
			end
		end
	end
end

-- a flower of frost grows on the left, a wood of ice on the right. One tap and both are splinters
local function frost(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 6.4) % 1
	local grow = math.clamp(x / 0.5, 0, 1)
	local tap = math.clamp((x - 0.72) / 0.28, 0, 1)
	local crack = math.clamp((x - 0.66) / 0.06, 0, 1)
	local turn = t * 6
	for i = 0, 5 do
		local a = math.rad(i * 60 + turn)
		local c, n = math.cos(a), math.sin(a)
		local away = Ease.outCubic(tap) * 0.5
		local drop = tap * tap * 1.2
		local fade = 1 - tap
		local arm = 1.0 * Ease.outCubic(math.clamp(grow * 1.6, 0, 1)) * k
		if arm > 0.05 and fade > 0.03 then
			local ox, oy = c * away, n * away - drop
			l:line(ox + c * 0.12, oy + n * 0.12, ox + c * arm, oy + n * arm, 0.1, LINE, fade, 0.02, "neon")
			for j = 1, if l.low then 1 else 2 do
				local u = j * 0.32 + 0.02
				local side = math.clamp((grow - 0.3 - j * 0.16) / 0.16, 0, 1) * (0.42 - j * 0.09)
				if side > 0.03 then
					for s = -1, 1, 2 do
						local b = a + s * math.rad(56)
						l:line(ox + c * u, oy + n * u, ox + c * u + math.cos(b) * side, oy + n * u + math.sin(b) * side, 0.08, LINE, fade, 0.024, "neon")
					end
				end
			end
		end
	end
	Dark.blot(l, 0, -tap * tap * 1.2, 0.2 * k, 0.2 * k, 0, 0.034, 0.12, 1 - tap)
	for i, q in { { -0.86, 1.1, -8 }, { -0.5, 1.7, 5 }, { -0.08, 2.4, -3 }, { 0.36, 1.86, 8 }, { 0.74, 1.3, -6 }, { 1.0, 0.8, 12 } } do
		if i % 2 == 1 or not r.low then
			local go = Ease.back(math.clamp((grow - 0.12 * (i - 1)) / 0.2, 0, 1))
			local tall = q[2] * go
			if tall > 0.05 then
				local sink = tap * tap * 3 * (0.6 + 0.5 * rand(i))
				local lean = q[3] + tap * 40 * (rand(i * 7) - 0.5)
				Dark.tooth(r, q[1], -1.3 - sink, q[1] + math.sin(math.rad(lean)) * tall, -1.3 + tall * 0.96 - sink, 0.34, 1, 0.014 + 0.004 * i)
			end
		end
	end
	if crack > 0 and tap < 0.5 then
		local pts = { { -1.12, 0.62 }, { -0.62, 0.2 }, { -0.3, 0.42 }, { 0.1, -0.14 }, { 0.46, 0.12 }, { 1.12, -0.4 } }
		l:trace(pts, 0.07 * (1 - tap * 2), PALE, crack, 1, 0.09, "neon")
		r:trace(pts, 0.07 * (1 - tap * 2), PALE, crack, 1, 0.09, "neon")
	end
end

-- what it earns, seen from the page side: frost that grows into the page
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	local n = if rank >= 3 then 4 else rank + 1
	for i = 1, n do
		local a = math.rad(45 + (i - (n + 1) / 2) * 27)
		local long = 0.62 - math.abs(i - (n + 1) / 2) * 0.12
		local dx, dy = -out * math.cos(a), -up * math.sin(a)
		local x0, y0 = x + out * 0.14, y + up * 0.18
		p:line(x0, y0, x0 + dx * long, y0 + dy * long, 0.055, LINE, 1, 0.05, "neon")
		if rank >= 2 then
			p:box(x0 + dx * long, y0 + dy * long, 0.1, 0.1, 45, LINE, 1, 0.054, "neon")
		end
	end
end
-- a splinter of black ice, from its foot. It is drawn as a flat wedge that turns to the camera, with bright edges
local BLACK, WHITE, WHOLE = { INK, INK }, { SOFT, LINE }, { 1, 1 }
local function shard(d: any, foot: CFrame, tall: number, wide: number, a: number, white: boolean?)
	if tall < 0.05 or wide < 0.02 then
		return
	end
	local p0, p1 = foot * Vector3.new(-wide / 2, 0, 0), foot * Vector3.new(wide / 2, 0, 0)
	local mid, tip = foot.Position, foot * Vector3.new(0, tall, 0)
	local rim = 0.035 + wide * 0.07
	d:lick(mid, mid:Lerp(tip, 0.33), mid:Lerp(tip, 0.67), tip, wide, 0.02, if white then WHITE else BLACK, WHOLE, a, "ink")
	d:beam(p0, tip, rim, LINE, a, "neon")
	d:beam(p1, tip, rim, LINE, a, "neon")
	if not d.low then
		d:beam(p0, p1, rim, LINE, a, "neon")
	end
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	shard(d, at * CFrame.new(0, -w * 0.4, 0) * CFrame.Angles(0, t * 0.8 + i, 0.4 * math.sin(i * 2)), w * 0.95, w * 0.3, a)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local grown, bearded, winged, awake = rank >= 1, rank >= 2, rank >= 3, rank >= 4
	s:palette(Dark.tones)
	s:grain({ coal = "ice", black = "ice", slate = "ice", pale = "ice" })
	local b = Binding.new(s, { w = 1.5, thick = 0.5, pw = 1.34, ph = 2.0, lean = 15, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 1.4 })
	local edge = Dark.edge
	local flat: any = { shadow = false }
	local two: any = { d = 2, shadow = false }

	b:both(function(p, side)
		-- a slab that was never square
		local slab = { { 0.03, 1.1 }, { 0.8, 1.2 }, { 1.5, 0.98 }, { 1.6, 0.1 }, { 1.46, -0.92 }, { 0.7, -1.16 }, { 0.03, -1.08 } }
		Dark.plate(p, slab, 0.1, 0.16, "black", nil, { [7] = true }, 0.05)
		-- cracks that froze again
		for i, q in { { 0.14, 0.72, 0.72, 0.4 }, { 0.72, 0.4, 1.36, 0.66 }, { 0.72, 0.4, 0.9, -0.24 }, { 0.9, -0.24, 0.4, -0.72 }, { 0.9, -0.24, 1.4, -0.5 } } do
			p:bar(q[1], q[2], q[3], q[4], 0.05, 0.19, 0.03, if i < 3 then "edge" else "pale", if i < 3 then edge else two)
		end
		-- the slope of a mountain, on the outside
		p:tri({ 0.2, -0.98 }, { 1.36, -0.86 }, { 0.86, 0.2 }, 0.2, 0.06, "slate", flat)
		p:tri({ 0.66, -0.24 }, { 1.04, -0.2 }, { 0.86, 0.2 }, 0.24, 0.05, "white", flat)
		-- snow on the upper edge
		for i, q in { { 0.26, 1.12, 0.62, 0.3 }, { 0.72, 1.2, 0.7, 0.36 }, { 1.18, 1.1, 0.64, 0.3 }, { 1.5, 0.96, 0.36, 0.22 } } do
			s:ball(p.bone, { q[3], q[4], 0.44 }, { side * q[1], q[2], 0.1 }, "white", if i < 4 then flat else two)
		end
		-- icicles
		for i, q in { { 0.32, 0.4 }, { 0.62, 0.72 }, { 0.92, 0.46 }, { 1.2, 0.86 }, { 1.42, 0.4 } } do
			if i % 2 == 0 or bearded then
				local long = q[2] * (if bearded then 1.35 else 1)
				p:spike(q[1], -1.04 + q[1] * 0.08, q[1] + 0.02, -1.08 - long, 0.2, 0.1, if i % 2 == 0 then "white" else "pale", if i % 2 == 0 then flat else two, 0.13)
			end
		end
		-- the outer edge has splinters
		for i, q in { { 1.5, 0.72, 0.42, 26 }, { 1.58, 0.24, 0.5, 6 }, { 1.54, -0.3, 0.44, -10 }, { 1.44, -0.8, 0.4, -30 } } do
			if grown or i % 2 == 0 then
				local a = math.rad(q[4])
				Dark.blade(p, q[1] - 0.05, q[2], q[1] + math.cos(a) * q[3], q[2] + math.sin(a) * q[3], 0.3, 0.1, "coal", if i % 2 == 0 then nil else flat, 0.035)
			end
		end
		-- teeth along the edge. They lean over the page
		local name = if side == 1 then "TeethF" else "TeethB"
		s:bone(name, p.bone, { side * 1.48, 0, 0.02 })
		local count = if grown then 6 else 4
		for i = 0, count - 1 do
			local y = (i / (count - 1) - 0.5) * 1.78
			local w = 1.78 / (count - 1) * 0.42
			local long = if i % 2 == 0 then 0.56 else 0.42
			s:tri(name, { 0, y - w, 0 }, { 0, y + w, 0 }, { -side * long, y, -0.3 - long * 0.42 }, 0.12, "white", flat)
		end
		if winged then
			local wing = if side == 1 then "IceF" else "IceB"
			s:bone(wing, p.bone, { side * 1.4, 0.3, 0.2 })
			local w = Binding.pen(s, wing, side)
			for i, q in { { 58, 1.7, 0.36 }, { 34, 2.1, 0.44 }, { 10, 1.9, 0.4 }, { -14, 1.45, 0.34 } } do
				local a = math.rad(q[1])
				Dark.blade(w, math.cos(a) * 0.3, math.sin(a) * 0.3, math.cos(a) * q[2], math.sin(a) * q[2], q[3], 0.05 * (i % 2), if i % 2 == 0 then "slate" else "black", nil, 0.04)
				if awake then
					local m = q[2] * 0.62
					p.s:box(wing, { q[2] * 0.6, 0.045, 0.03 }, { side * math.cos(a) * m, math.sin(a) * m, 0.05 * (i % 2) - 0.09 }, "edge", { rot = { 0, 0, side * q[1] }, mat = "neon", shadow = false, line = false })
				end
			end
		end
	end)

	-- ───── spine: a frozen column, and the antlers ─────
	s:box("Spine", { 0.52, 2.2, 0.36 }, { 0, 0, 0.12 }, "coal")
	for i, y in { -0.62, 0.06, 0.74 } do
		s:box("Spine", { 0.62, 0.2, 0.44 }, { 0, y, 0.12 }, "slate", { rot = { 0, 0, if i == 2 then -7 else 6 }, d = if i == 2 then 1 else 2 })
		s:box("Spine", { 0.63, 0.035, 0.45 }, { 0, y + 0.1, 0.12 }, "edge", { rot = { 0, 0, if i == 2 then -7 else 6 }, mat = "neon", shadow = false, line = false })
	end
	s:bone("Antlers", "Spine", { 0, 1.12, 0.08 })
	s:ball("Antlers", { 0.7, 0.42, 0.56 }, { 0, 0.02, 0 }, "white")
	for side = -1, 1, 2 do
		local a = Binding.pen(s, "Antlers", side)
		Dark.branch(a, { { 0.12, 0.06 }, { 0.42, 0.42 }, { 0.62, 0.92 }, { 0.6, 1.46 } }, 0.24, 0.12, 0, "coal", nil, 0.04)
		Dark.branch(a, { { 0.46, 0.46 }, { 0.9, 0.62 }, { 1.12, 0.98 } }, 0.16, 0.09, 0, "black", nil, 0.035)
		Dark.blade(a, 0.62, 0.9, 0.26, 1.3, 0.14, 0, "black", nil, 0.03)
		if bearded then
			Dark.branch(a, { { 0.62, 1.0 }, { 1.0, 1.24 }, { 1.1, 1.62 } }, 0.14, 0.08, 0, "coal", nil, 0.03)
			Dark.blade(a, 0.9, 0.62, 1.42, 0.66, 0.13, 0, "coal", nil, 0.03)
		end
		-- and snow on them too
		a:oval(0.42, 0.56, 0.62, 1.02, 0.14, 0, 0.22, "white", two)
		if awake then
			Dark.blade(a, 0.6, 1.42, 0.86, 2.0, 0.15, 0, "white", nil, 0.03)
			Dark.blade(a, 1.1, 0.94, 1.5, 1.3, 0.13, 0, "white", nil, 0.03)
		end
	end

	-- ───── animation ─────
	-- a: the teeth close, in degrees. b: the antlers dip to a side, in degrees. c: the wings of ice spread, in degrees
	local own: Dark.Own = {
		stands = { "Antlers" },
		act = function(o, clench, dip, spread, open)
			o.TeethF, o.TeethB = { 0, clench, 0 }, { 0, -clench, 0 }
			o.Antlers = b:mid(open, { math.abs(dip) * 0.4, 0, dip })
			o.IceF, o.IceB = { 0, 0, spread }, { 0, 0, -spread }
		end,
	}
	if winged then
		own.alive = { { "IceF", "rz", 2, 3 }, { "IceB", "rz", -2, 3 } }
	end
	-- the chatter: seven small bites in a third of a second
	local chatter: { any } = {}
	for i = 0, 8 do
		chatter[i + 1] = { 1.9 + i * 0.06, `o{if i % 2 == 0 then 0.93 else 1.0} p11 l{if i % 2 == 0 then 0.9 else -0.9} a{if i % 2 == 0 then 16 else -4} b{if i % 2 == 0 then 2 else -2} c-6` }
	end
	local quiet: any = {
		flutter = 1.1, waves = { { "Book", "y", 0.05, 6 }, { "Book", "ry", 2, 6, 0.1 } },
		cues = { { 1.96, "tap" }, { 2.08, "tap" }, { 2.2, "tap" }, { 2.32, "tap" }, { 3.98, "snap" } }, turns = { { 0.4, 1, 0.8 }, { 5.0, 1, 0.8 } },
		{ 0, "o1 p11 l0 a0 b0 c0 h0" }, { 1.5, "o1 a0 b4 c3" },
	}
	for _, m in chatter do
		table.insert(quiet, m)
	end
	for _, m in {
		{ 2.5, "o1.04 p10 l0 a-10 b0 c0 h.2 r0 t5" }, { 3.4, "o1.03 p10 a-10 b0 c0 h.2 r.7 t5" }, { 3.7, "o1.14 p7 a-26 b-5 c10 h.4 r.98 t5", "smooth" }, { 3.88, "o1.18 p6 a-30 b-6 c14 h.6" },
		{ 3.98, "o.64 p13 z-.12 a34 b8 c-14 h1.2", "in" }, { 4.14, "o.68 p13 z-.1 a30 b6 c-12 h.8" }, { 4.7, "o1.02 p11 z0 a-4 b0 c3 h.2", "smooth" }, { 6, "o1 p11 l0 z0 a0 b0 c0 h0" },
	} do
		table.insert(quiet, m)
	end
	Dark.films(b, own, {
		idle = quiet,
		rest = { waves = { { "Book", "y", 0.05, 4.5 }, { "Book", "ry", 5, 4.5 } }, { 0, "o0 h0 a20 b0 c-20" }, { 2.0, "o0 a20 b0 c-18" }, { 2.06, "o.05 a14 b2 c-18" }, { 2.12, "o0 a22 b-2 c-18" }, { 2.18, "o.05 a14 b2 c-18" }, { 2.24, "o0 a22 b-2 c-18" }, { 2.3, "o.05 a14 b2 c-18" }, { 2.4, "o0 a20 b0 c-18" }, { 4.5, "o0 h0 a20 b0 c-20" } },
		-- frost closes round nothing, and cracks
		appear = { cues = { { 0.2, "tink" }, { 0.45, "tink" }, { 0.66, "snap" } }, { 0, "o0 y0 h1 r0 t9 a20 b0 c-60" }, { 0.64, "o0 y0 h2 r1 t9 a20 b0 c-60", "in" }, { 0.7, "o0 h2.4 r.05 a20 b0 c-50" }, { 0.92, "o1.26 y.1 p4 h2 r.3 a-24 b0 c16", "back" }, { 1.35, "o1 y0 p11 h0 r1 a0 b0 c0", "smooth" } },
		-- it bites
		basic = { { 0, "o1 p11 a0 b0 c0" }, { 0.13, "o1.34 p2 z.16 a-34 b0 c12 h1 r0 t4", "out" }, { 0.24, "o.24 p10 z-.4 a40 b0 c-20 h1.8 r.4 t4", "in" }, { 0.42, "o1 p11 z0 a0 b0 c0 h0 r1 t4", "smooth" } },
		-- an icicle as long as a man
		skill1 = { { 0, "o1 p11 l0 a0 b0 c0" }, { 0.28, "o1.16 p22 l-12 y.16 z.3 a-16 b-10 c16 h1.3 r0 t1", "out" }, { 0.4, "o1.1 p-8 l10 y0 z-.45 a10 b14 c-20 h2.3 r.04 t1", "in" }, { 0.72, "o1.04 p4 l4 z-.2 a0 b4 c-6 h1.4 r.6 t1" }, { 1, "o1 p11 l0 z0 a0 b0 c0 h0 r1 t1", "smooth" } },
		-- black ice breaks out of the ground, nearer and nearer to somebody
		skill2 = { { 0, "o1 p11 y0 a0 b0 c0" }, { 0.32, "o1.3 p24 y.6 a-30 b0 c24 h1.5 r0 t2", "out" }, { 0.45, "o.7 p-10 y-.3 z-.3 a36 b0 c-26 h2.8 r.08 t2", "in" }, { 0.95, "o1.2 p-2 y.1 z-.2 a-10 b0 c14 h2.2 r.7 t2", "smooth" }, { 1.4, "o1 p11 y0 z0 a0 b0 c0 h0 r1 t2", "smooth" } },
		-- a blizzard, and out of it two jaws
		burst = {
			{ 0, "o1 p11 l0 a0 b0 c0" }, { 0.3, "o.8 p16 l0 y-.1 a16 b0 c-16 h.8", "out" }, { 0.75, "o.2 p8 l-180 y.3 a24 b0 c-40 h1.7", "in" }, { 1.32, "o0 p0 l-540 y.56 a30 b0 c-60 h2.6" },
			{ 1.5, "o1.44 y.6 p-10 l-720 z-.3 a-36 b0 c30 h3.6 r.05", "back" }, { 1.9, "o1.4 y.6 p-8 l-720 a-36 b0 c26 h3.5 r.4" }, { 2.0, "o.3 y.3 p8 l-720 a40 b0 c-20 h3 r.6", "in" }, { 2.2, "o.4 y.2 p8 l-720 a30 b0 c-14 h1.6 r.8" }, { 2.5, "o1 y0 z0 p11 l-720 a0 b0 c0 h0 r1", "smooth" },
		},
		open = { { 0, "o1 p11 l0 a0 b0 c0" }, { 0.34, "o.2 y-.4 p14 a24 b0 c-40 h1", "in" }, { 0.7, "o.1 y-.36 l5 a30 b6 c-60 h2" }, { 0.8, "o.1 y-.36 l-5 a30 b-6 c-60 h2.2" }, { 0.94, "o1.4 y.9 p-8 l0 a-34 b0 c28 h3 r.1", "back" }, { 1.5, "o1.24 y1 p-2 a-14 b0 c18 h2.7 r.8", "smooth" }, { 2.5, "o1.32 y1.08 p-4 a-20 b0 c22 h2.9 r1", "smooth" } },
		close = { { 0, "o1 p11 a0 b0 c0" }, { 0.16, "o1.2 y.1 a-26 b0 c10", "out" }, { 0.28, "o0 y-.06 p0 a34 b0 c-26 h1", "in" }, { 0.36, "o.1 l3 a20 b4 c-20 h.4" }, { 0.44, "o0 l-2 a30 b-2 c-20" }, { 0.7, "o0 l0 a20 b0 c-20", "smooth" } },
	})

	-- ───── aura: its own small weather ─────
	s:aura(function(d, t, c)
		local heat, ring, throw = Binding.drive(c)
		Ink.show(b, d, t, c, { bite, snowed, frost }, { rank = rank, corner = corner, sign = sign, hot = heat, shine = Dark.SHINE })
		local power = c.power
		local spine = c.bone("Spine")
		local hot = math.min(heat, 3)
		for i = 1, if d.low then 4 else 10 + rank do
			local f = (t * (0.2 + 0.1 * rand(i * 2.1)) * (1 + hot) + rand(i * 3.7)) % 1
			local size = 0.07 + 0.05 * rand(i * 4.4)
			local at = spine * CFrame.new((rand(i * 1.7) - 0.5) * 5.4 + 0.4 * math.sin(f * 8 + i) - hot * f * 1.2, 2.3 - 4.5 * f, 0.3 + (rand(i * 6.1) - 0.3) * 1.6)
			d:box(at * CFrame.Angles(t + i, t * 1.3 + i, 0.7), Vector3.new(size, size, size * 0.4), LINE, power * math.min(1, f * 8, (1 - f) * 8), "neon")
		end
		for i = 1, if d.low then 2 else 4 + math.min(rank, 2) do
			local a = t * (0.42 + 0.3 * hot) + i * 6.28 / (if d.low then 2 else 4 + math.min(rank, 2))
			local at = spine * CFrame.new(math.sin(a) * 2.75, -0.2 + 0.6 * math.sin(t * 0.9 + i * 2), 0.9 + math.cos(a) * 0.8)
			shard(d, at * CFrame.Angles(0.2, a, 0.5 * math.sin(i * 2.3)), 0.62 + 0.2 * rand(i), 0.2, power)
		end
		if throw > 8 then
			local many = if d.low then 6 else 12
			for i = 0, many - 1 do
				local a = i * math.pi * 2 / many
				local go = Ease.outCubic(math.clamp(ring * 1.6 - i / many * 0.6, 0, 1))
				local at = spine * CFrame.new(-0.7, 0, 0) * CFrame.Angles(0, 0, a)
				shard(d, at * CFrame.new(0, 2.6 - 1.7 * go, 0) * CFrame.Angles(0, 0, math.pi), 1.2 * go, 0.3, power)
			end
		elseif throw > 4.6 then
			-- a cloud of breath
			for i = 0, if d.low then 1 else 3 do
				local f = math.clamp(ring * 1.3 - i * 0.1, 0, 1)
				if f > 0.02 and f < 1 then
					d:ball(spine * CFrame.new(0.15 * math.sin(i * 2.6), 0.1 + 0.6 * f + i * 0.08, -0.7 - 1.5 * f - i * 0.12), 0.2 + 0.56 * f, Dark.SOFT, 0.34 * power * math.sin(f * math.pi), "smooth")
				end
			end
		elseif throw > 3.6 then
			-- the same bite, a size larger
			if ring < 0.98 then
				local shut = if ring < 0.4 then (ring / 0.4) ^ 2 else 1
				local gone = math.clamp((ring - 0.6) / 0.38, 0, 1)
				local at = spine * CFrame.new(0, 0.1, -2.1)
				for side = -1, 1, 2 do
					for i = -1, 1 do
						local cf = at * CFrame.new(i * 0.6 + side * 0.15, side * (lerp(1.9, 0.75, shut) + gone * 0.5), 0) * CFrame.Angles(0, 0, if side > 0 then math.pi else 0)
						shard(d, cf * CFrame.new(0, -0.2, 0), 1.0, 0.42, power * (1 - gone), true)
					end
				end
			end
		elseif throw > 1.6 then
			local many = if d.low then 4 else 8
			for i = 1, many do
				local u = i / many
				local go = Ease.back(math.clamp((ring - 0.06 - u * 0.34) / 0.1, 0, 1)) * (1 - smooth(math.clamp((ring - 0.82) / 0.16, 0, 1)))
				local at = spine * CFrame.new((if i % 2 == 0 then 0.42 else -0.42) * (1 - u * 0.5), -1.9, -1 - u * 3.8)
				shard(d, at * CFrame.Angles(-0.34, 0.3 * i, (if i % 2 == 0 then -0.3 else 0.3) * (1 - u)), (1.3 + 2.4 * u) * go, 0.4 + 0.3 * u, power)
			end
		elseif throw > 0.6 then
			if ring > 0.02 and ring < 0.98 then
				local f = math.min(1, ring / 0.72)
				local at = spine * CFrame.new(0, 0.2, -0.8 - Ease.outQuad(f) * 5.2)
				if ring < 0.72 then
					shard(d, at * CFrame.Angles(-math.pi / 2, t * 5, 0), 2.7, 0.5, power, true)
					d:ring(at * CFrame.new(0, 0, 0.6) * CFrame.Angles(math.pi / 2, 0, 0), 0.8 + 0.2 * math.sin(t * 30), 0.05, LINE, power * 0.7)
				else
					local g = Ease.outCubic((ring - 0.72) / 0.26)
					for i = 1, if d.low then 5 else 10 do
						local a = i * 2.4
						d:box(at * CFrame.new(math.sin(a) * 1.8 * g, math.cos(a) * 1.7 * g - g * g * 0.8, 0) * CFrame.Angles(a, a * 2, g * 5), Vector3.new(0.34, 0.34, 0.09) * (1 - g * 0.6), LINE, power, "neon")
					end
				end
			end
		end
		if heat > 1.6 and throw < 0.5 then
			local k = math.clamp((heat - 1.6) / 1.2, 0, 1)
			for i = 1, if d.low then 8 else 22 do
				local a = i * 2.4 + t * (5 + 2 * rand(i))
				local r = 1.4 + 2.6 * rand(i * 3.1)
				local at = spine * CFrame.new(math.sin(a) * r, (rand(i * 5.7) - 0.4) * 4.6, math.cos(a) * r)
				d:box(at * CFrame.Angles(0, a + math.pi / 2, 0), Vector3.new(0.56, 0.05, 0.05), LINE, power * k, "neon")
			end
			-- the jaws, larger than a house. They wait until the last moment
			if heat > 2.4 then
				local come = Ease.outCubic(math.clamp((heat - 2.4) / 0.8, 0, 1))
				local shut = if ring > 0.4 and ring < 0.98 then math.clamp((ring - 0.4) / 0.14, 0, 1) ^ 2 else 0
				local at = spine * CFrame.new(0, 0.2, 1.4)
				local many = if d.low then 3 else 5
				for side = -1, 1, 2 do
					for i = 0, many - 1 do
						local u = i / (many - 1) - 0.5
						local y = side * (lerp(7, 4.4, come) - 2.0 * shut - math.abs(u) * 1.6)
						local cf = at * CFrame.new(u * 6.4 + side * 0.5, y, 0) * CFrame.Angles(0, 0, (if side > 0 then math.pi else 0) + side * u * 0.5)
						shard(d, cf, 2.9 - math.abs(u) * 1.2, 0.95, power)
					end
				end
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), if throw > 0.5 then 0 else ring, 2.6 + hot * 0.4, Dark.SOFT, LINE)
		Binding.glow(d, c, LINE, heat * 0.7 + 0.08, power)
	end)
end
