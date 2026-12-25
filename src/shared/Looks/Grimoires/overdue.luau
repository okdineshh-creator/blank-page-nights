--!strict
-- Overdue: the book of Halfpast. Open, its two covers are one clock face, with a second hand that runs round the rim, a gentleman's
-- pinstripes and a pendulum. It should have been given back long ago. How long, it no longer remembers.
-- Habit: the hand stops, the pendulum stops in the middle of its swing, everything waits. Then the lost second is made up for.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Dark = require(script.Parent.Shared.Dark)
local Ease = Kit.Ease
local rand, smooth = Ease.rand, Ease.smooth
local INK, SLATE, SOFT, LINE, RED = Dark.INK, Dark.SLATE, Dark.SOFT, Dark.LINE, Dark.RED

-- a place on a dial: degrees from twelve o'clock, turning like a clock
local function on(degrees: number, r: number): (number, number)
	local a = math.rad(degrees)
	return math.sin(a) * r, math.cos(a) * r
end
-- a hand that jumps from second to second, and swings a little past it
local function tick(t: number): number
	local s = t % 1
	return math.floor(t) + (if s < 0.2 then Ease.back(s / 0.2) else 1)
end

-- ───── what the pages show ─────
-- a hand of a clock: narrow neck, wide blade, sharp point
local function hand(p: Ink.Pen, x: number, y: number, degrees: number, long: number, width: number, lift: number, color: Color3?)
	local ax, ay = on(degrees, 1)
	if color then
		p:line(x - ax * long * 0.24, y - ay * long * 0.24, x + ax * long, y + ay * long, width, color, 1, lift, "neon")
		p:oval(x - ax * long * 0.24, y - ay * long * 0.24, width * 2.6, width * 2.6, 0, color, 1, lift, "neon")
		return
	end
	p:line(x, y, x + ax * long * 0.6, y + ay * long * 0.6, width * 0.5, LINE, 1, lift, "neon")
	p:petal(x + ax * long * 0.4, y + ay * long * 0.4, long * 0.62, width * 1.5, 90 - degrees, LINE, 1, lift, "neon")
	p:petal(x + ax * long * 0.5, y + ay * long * 0.5, long * 0.34, width * 0.62, 90 - degrees, INK, 1, lift + 0.016)
end
local function face(p: Ink.Pen, x: number, y: number, r: number, k: number, hour: number, minute: number, second: number?)
	p:arc(x, y, r, 90, 90 - 360, if p.low then 9 else 14, 0.1, LINE, k, 1, 0.012, "neon")
	for i = 0, 11 do
		if i % 3 == 0 or not p.low then
			local x0, y0 = on(i * 30, r * 0.88)
			local x1, y1 = on(i * 30, r * (if i % 3 == 0 then 0.7 else 0.79))
			p:line(x + x0, y + y0, x + x1, y + y1, if i % 3 == 0 then 0.1 else 0.06, if i % 3 == 0 then LINE else SOFT, k, 0.014, "smooth")
		end
	end
	hand(p, x, y, hour, r * 0.5 * k, 0.15, 0.03)
	hand(p, x, y, minute, r * 0.78 * k, 0.12, 0.05)
	if second then
		hand(p, x, y, second, r * 0.86 * k, 0.05, 0.075, RED)
	end
	p:oval(x, y, 0.17, 0.17, 0, LINE, k, 0.09, "neon")
end

-- the hours run, and beside them the sand falls up
local function hours(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local sec = tick(t)
	face(l, 0, 0.08, 0.98, k, t * 21, t * 252, sec * 30)
	-- the glass turns over when it has filled itself
	local x = (t / 7) % 1
	local turn = smooth(math.clamp((x - 0.86) / 0.12, 0, 1)) * 180
	local a = math.rad(turn)
	local c, n = math.cos(a), math.sin(a)
	local function at(px: number, py: number): (number, number)
		return (px * c - py * n) * k, (px * n + py * c) * k + 0.06
	end
	local function bar(x0: number, y0: number, x1: number, y1: number, w: number, color: Color3, lift: number, mat: string)
		local ax, ay = at(x0, y0)
		local bx, by = at(x1, y1)
		r:line(ax, ay, bx, by, w, color, 1, lift, mat)
	end
	for side = -1, 1, 2 do
		bar(-0.8, side * 1.2, 0.8, side * 1.2, 0.17, LINE, 0.02, "neon")
		bar(side * 0.62, side * 1.12, side * 0.62, side * 0.82, 0.075, LINE, 0.014, "smooth")
		bar(-side * 0.62, side * 1.12, -side * 0.62, side * 0.82, 0.075, LINE, 0.014, "smooth")
		bar(0.62, side * 0.82, 0.07, side * 0.06, 0.075, LINE, 0.014, "smooth")
		bar(-0.62, side * 0.82, -0.07, side * 0.06, 0.075, LINE, 0.014, "smooth")
	end
	-- sand: rows, because rows are cheap and look like sand from where you stand
	local full = math.clamp(x / 0.84, 0, 1)
	for row = 0, 4 do
		local y = 0.2 + row * 0.19
		local w = 0.14 + 0.98 * math.clamp(y / 0.82, 0, 1)
		if 1 - row / 5 <= full + 0.001 or row == 4 and full > 0.02 then
			local ax, ay = at(0, y)
			r:box(ax, ay, w * k, 0.13, turn, SOFT, 1, 0.012)
		end
		if row / 5 >= full then
			local ax, ay = at(0, -(0.98 - row * 0.19))
			r:box(ax, ay, (0.14 + 0.98 * math.clamp((0.98 - row * 0.19) / 0.82, 0, 1)) * k, 0.13, turn, SOFT, 1, 0.012)
		end
	end
	if turn == 0 then
		for i = 0, if r.low then 2 else 5 do
			local f = (t * 1.1 + i / 6) % 1
			r:oval((rand(i * 3.1) - 0.5) * 0.1, -0.7 + 1.4 * f + 0.06, 0.08, 0.13, 0, LINE, k, 0.03, "neon")
		end
	end
end

-- a cup falls off the shelf. Just above the floor it changes its mind, and beside it a flower takes its petals back
local function cup(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 6.2) % 1
	-- when: how much time has passed on the page. It runs, stands still, and runs back
	local when = if x < 0.14 then 0 elseif x < 0.36 then ((x - 0.14) / 0.22) elseif x < 0.62 then 1 elseif x < 0.86 then 1 - smooth((x - 0.62) / 0.24) else 0
	local still = x >= 0.36 and x < 0.62
	local shiver = if still then math.sin(t * 46) * 0.012 else 0
	l:line(-1.0, 0.56, 0.16, 0.56, 0.15, LINE, k, 0.012, "neon")
	l:line(-0.62, 0.5, -0.9, 0.1, 0.07, SOFT, k, 0.012, "smooth")
	l:line(-0.95, -1.34, 0.95, -1.34, 0.09, SOFT, k, 0.012, "smooth")
	local cx = -0.32 + 0.56 * math.min(1, when * 2.2) + shiver
	local cy = 0.98 - 1.62 * when * when
	local turn = -when * 118
	local a = math.rad(turn)
	local c, n = math.cos(a), math.sin(a)
	local function at(px: number, py: number): (number, number)
		return cx + px * c - py * n, cy + px * n + py * c
	end
	local body = {}
	for i, q in { { -0.42, 0.36 }, { -0.31, -0.3 }, { 0.31, -0.3 }, { 0.42, 0.36 }, { -0.42, 0.36 } } do
		local ax, ay = at(q[1], q[2])
		body[i] = { ax, ay }
	end
	for i = 0, 2 do
		local ax, ay = at(0, -0.2 + i * 0.2)
		l:box(ax, ay, 0.62 + i * 0.08, 0.2, turn, SLATE, k, 0.02)
	end
	l:trace(body, 0.1, LINE, k, 1, 0.05, "neon")
	local hx, hy = at(0.44, 0.05)
	l:arc(hx, hy, 0.19, turn - 100, turn + 100, 4, 0.09, LINE, k, 1, 0.05, "neon")
	local rx0, ry0 = at(-0.2, 0.06)
	local rx1, ry1 = at(0.2, 0.06)
	l:line(rx0, ry0, rx1, ry1, 0.07, RED, k, 0.045, "neon")
	-- tea, on its way out
	for i = 1, 5 do
		local go = math.clamp(when * 1.5 - 0.3 - i * 0.05, 0, 1)
		if go > 0 then
			l:oval(cx - 0.2 + 0.2 * i * go + shiver, cy + 0.2 + (0.34 + 0.2 * rand(i * 5)) * go * 1.5, 0.15, 0.22, i * 30, SOFT, k, 0.04, "smooth")
		end
	end
	if still then
		-- somebody holds the second still
		local f = math.min(1, (x - 0.36) / 0.05)
		l:arc(cx, cy, 0.72 * f, 90, 90 - 360, if l.low then 8 else 12, 0.06, LINE, 1, 0.9, 0.02, "neon")
		for i = 0, 11 do
			if i % 3 == 0 or not l.low then
				local x0, y0 = on(i * 30, 0.78 * f)
				local x1, y1 = on(i * 30, 0.9 * f)
				l:line(cx + x0, cy + y0, cx + x1, cy + y1, 0.05, if i == 0 then RED else SOFT, 1, 0.02, if i == 0 then "neon" else "smooth")
			end
		end
	end
	-- the flower
	local bow = 0.12 * math.sin(when * 1.6)
	r:trace({ { 0, -1.36 }, { 0.06 + bow * 0.5, -0.7 }, { bow, -0.1 }, { bow * 2.4, 0.42 } }, 0.11, LINE, k, 1, 0.012, "smooth")
	r:petal(0.06 + bow * 0.5, -0.72, 0.72, 0.26, 24, SOFT, k, 0.014, "smooth")
	r:petal(0.03, -0.94, 0.6, 0.24, 158, SOFT, k, 0.014, "smooth")
	local fx, fy = bow * 2.4, 0.48
	for i = 0, 8 do
		local go = math.clamp(when * 2.2 - rand(i * 2.7) * 1.1, 0, 1)
		local d = i * 40 + 10
		local dx, dy = on(d, 0.12)
		if go < 0.02 then
			r:petal(fx + dx * 1.2, fy + dy * 1.2, 0.62 * k, 0.26, 90 - d, LINE, 1, 0.02 + 0.004 * (i % 2), "neon")
		else
			local fall = go * go
			r:petal(fx + dx * 3 + 0.3 * math.sin(go * 5 + i) + shiver, fy + dy * 3 - 1.55 * fall, 0.5, 0.22, 90 - d + go * 260 + shiver * 60, LINE, 1, 0.03, "neon")
		end
	end
	Dark.blot(r, fx, fy, 0.32, 0.32, 0, 0.04, 0.1)
end

-- two wheels, and something red between their teeth
local function wheel(p: Ink.Pen, x: number, y: number, r: number, teeth: number, turn: number, k: number)
	for i = 0, teeth - 1 do
		local a = turn + i * 360 / teeth
		local x0, y0 = on(a, r * 0.98)
		local x1, y1 = on(a, r * 1.2)
		p:line(x + x0, y + y0, x + x1, y + y1, r * 0.3, LINE, k, 0.012, "neon")
	end
	p:arc(x, y, r, 90, 90 - 360, if p.low then 8 else 12, 0.13, LINE, k, 1, 0.014, "neon")
	for i = 0, 2 do
		local x0, y0 = on(turn + i * 120, r * 0.9)
		p:line(x, y, x + x0, y + y0, 0.1, SOFT, k, 0.01, "smooth")
	end
	Dark.blot(p, x, y, r * 0.42, r * 0.42, 0, 0.02)
end
local function wheels(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 6.6) % 1
	-- it runs, it jams, it strains, it breaks through
	local go = if x < 0.4 then x * 1.5 elseif x < 0.74 then 0.6 + 0.012 * math.sin(t * 38) * ((x - 0.4) / 0.34) else 0.6 + 0.9 * Ease.outCubic((x - 0.74) / 0.26)
	local turn = go * 240 + math.floor(t / 6.6) * 1.5 * 240
	wheel(l, 0.06, 0.24, 0.78, 10, turn, k)
	wheel(l, -0.52, -0.98, 0.36, 6, -turn * 1.7 + 14, k)
	wheel(r, -0.02, -0.28, 0.82, 10, -turn, k)
	wheel(r, 0.42, 0.98, 0.38, 6, turn * 1.7, k)
	if x > 0.38 then
		-- a second hand, stuck
		local snap = math.clamp((x - 0.74) / 0.16, 0, 1)
		local cx, cy = 0.5, 0.42
		for half = -1, 1, 2 do
			local ox, oy = half * (0.3 + 0.8 * snap), half * (0.2 + 0.3 * snap) - 1.4 * snap * snap
			if snap < 1 then
				r:line(cx + ox - 0.26, cy + oy - 0.2, cx + ox + 0.26, cy + oy + 0.2, 0.09, RED, 1, 0.09, "neon")
			end
		end
	end
end

-- what it earns, seen from the page side: quarter dials in the corners
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	local from = if out < 0 then (if up > 0 then 270 else 0) else (if up > 0 then 180 else 90)
	local cx, cy = x + out * 0.06, y + up * 0.1
	p:arc(cx, cy, 0.42, from, from + 90, 4, 0.06, LINE, 1, 1, 0.05, "neon")
	if rank >= 2 then
		p:arc(cx, cy, 0.24, from, from + 90, 3, 0.045, SOFT, 1, 1, 0.05, "smooth")
	end
	if rank >= 3 then
		local a = math.rad(from + 45)
		p:line(cx, cy, cx + math.cos(a) * 0.36, cy + math.sin(a) * 0.36, 0.055, RED, 1, 0.06, "neon")
	end
end
-- a small wheel in the air: three bars are six teeth
local function cog(d: any, cf: CFrame, r: number, turn: number, a: number)
	local flat = cf * CFrame.Angles(0, 0, turn)
	for i = 0, if d.low then 1 else 2 do
		d:box(flat * CFrame.Angles(0, 0, i * math.pi / 3), Vector3.new(r * 2.5, r * 0.5, r * 0.36), LINE, a, "neon")
		d:box(flat * CFrame.Angles(0, 0, i * math.pi / 3), Vector3.new(r * 2.2, r * 0.36, r * 0.46), SLATE, a, "smooth")
	end
	d:post(flat * CFrame.Angles(math.pi / 2, 0, 0), r * 1.7, r * 0.5, INK, a, "smooth")
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	cog(d, at * CFrame.Angles(0.4, 0.5 * i, 0), w * 0.36, tick(t + i * 0.2) * 1.05, a)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local ringed, geared, fanned, awake = rank >= 1, rank >= 2, rank >= 3, rank >= 4
	s:palette(Dark.tones)
	s:grain({ slate = "cloth", steel = "metal", pale = "metal", ash = "metal" })
	local b = Binding.new(s, { w = 1.47, thick = 0.5, pw = 1.34, ph = 2.0, lean = 15, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 0.6 })
	local edge, edge2 = Dark.edge, Dark.edge2
	local two: any = { d = 2, shadow = false }
	local metal: any = { mat = "metal" }
	local metal2: any = { mat = "metal", d = 2, shadow = false }
	local R = 1.98

	b:both(function(p, side)
		-- half a dial
		local n = 7
		for i = 1, n do
			local x0, y0 = on((i - 1) * 180 / n, R)
			local x1, y1 = on(i * 180 / n, R)
			p:tri({ 0, 0 }, { x0, y0 }, { x1, y1 }, 0.1, 0.15, if i % 2 == 0 then "coal" else "black")
			p:bar(x0, y0, x1, y1, 0.06, 0.1, 0.17, "edge", edge)
		end
		for i = 1, 5 do
			local x0, y0 = on(i * 30, R * 0.96)
			local x1, y1 = on(i * 30, R * (if i == 3 then 0.8 else 0.85))
			p:bar(x0, y0, x1, y1, if i == 3 then 0.12 else 0.07, 0.1, 0.21, if i == 3 then "edge" else "pale", if i == 3 then edge else nil)
		end
		-- the front of a waistcoat: pinstripes, a lapel, buttons
		p:plate(0.08, -1.06, 1.42, 1.06, 0.2, 0.06, "slate")
		for i = 1, 4 do
			p:bar(0.16 + i * 0.26, -1.02, 0.16 + i * 0.26, 1.02, 0.02, 0.235, 0.02, "steel", { mat = "smooth", shadow = false, d = if i % 2 == 0 then 1 else 2 })
		end
		p:tri({ 0.1, 1.04 }, { 0.98, 1.04 }, { 0.1, -0.2 }, 0.26, 0.05, "black")
		p:bar(0.98, 1.04, 0.1, -0.22, 0.05, 0.27, 0.06, "edge", edge)
		p:tri({ 0.84, 0.86 }, { 1.12, 0.62 }, { 0.62, 0.52 }, 0.27, 0.05, "black", two)
		if side == 1 then
			-- the brooch
			Dark.disc(p, 0.34, 0.5, 0.36, 0.33, 0.09, "steel", metal)
			p:dome(0.34, 0.5, 0.22, 0.37, 0.09, "red", edge)
		end
		for i, y in { -0.4, -0.72 } do
			p:dome(0.26, y, 0.13, 0.24, 0.05, "edge", if i == 1 then edge else edge2)
		end
		if ringed then
			-- the minutes
			for i = 1, 12 do
				if i % 2 == 1 then
					local x0, y0 = on(i * 14.4 - 3.6, R * 1.05)
					p:dome(x0, y0, 0.09, 0.1, 0.05, "edge", if i % 4 == 1 then edge else edge2)
				end
			end
		end
		if geared then
			for i, q in { { 1.72, -1.34, 0.42 }, { 1.86, 1.16, 0.32 } } do
				local name = "Cog" .. (if side == 1 then "F" else "B") .. i
				s:bone(name, p.bone, { side * q[1], q[2], 0.26 })
				local w = Binding.pen(s, name, 1)
				for j = 0, 2 do
					local x0, y0 = on(j * 60, q[3] * 1.24)
					w:bar(-x0, -y0, x0, y0, q[3] * 0.46, 0, 0.08, "edge", edge)
					w:bar(-x0 * 0.94, -y0 * 0.94, x0 * 0.94, y0 * 0.94, q[3] * 0.34, 0, 0.14, "ash", metal2)
				end
				w:disc(0, 0, q[3] * 1.8, 0, 0.17, "steel", metal)
				w:disc(0, 0, q[3] * 0.6, 0, 0.22, "edge", edge)
			end
		end
	end)

	-- ───── spine: a watch case with its crown, the hands, the pendulum ─────
	s:box("Spine", { 0.52, 2.3, 0.36 }, { 0, 0, 0.12 }, "ash", metal)
	s:box("Spine", { 0.56, R * 1.72, 0.12 }, { 0, 0, 0.14 }, "coal")
	for up = -1, 1, 2 do
		s:box("Spine", { 0.5, 0.08, 0.18 }, { 0, up * R * 0.862, 0.14 }, "edge", edge)
	end
	s:box("Spine", { 0.05, 2.1, 0.05 }, { 0, 0, 0.31 }, "edge", edge)
	s:bone("Crown", "Spine", { 0, R - 0.1, 0.06 })
	s:cyl("Crown", 0.34, 0.3, { 0, 0.14, 0 }, "steel", metal)
	for i = -1, 1 do
		s:box("Crown", { 0.045, 0.28, 0.4 }, { i * 0.11, 0.14, 0 }, "edge", if i == 0 then edge else edge2)
	end
	Binding.pen(s, "Crown", 1):arc(0, 0.6, 0.3, -70, 250, 8, 0.08, 0, 0.08, "pale", metal)
	-- hands: they stand behind the covers, only their points reach over the rim
	s:bone("Hands", "Spine", { 0, 0, 0.4 })
	s:bone("Second", "Hands", { 0, 0, 0.06 })
	local h = Binding.pen(s, "Hands", 1)
	Dark.disc(h, 0, 0, 0.36, 0, 0.12, "steel", metal)
	local red = Binding.pen(s, "Second", 1)
	red:bar(0, -0.7, 0, R + 0.36, 0.075, 0, 0.07, "red", edge)
	red:spike(0, R + 0.22, 0, R + 0.62, 0.24, 0, "red", edge, 0.07)
	red:disc(0, -0.8, 0.26, 0, 0.07, "red", edge)
	s:bone("Minute", "Hands", { 0, 0, 0 })
	s:bone("Hour", "Hands", { 0, 0, -0.02 })
	for name, q in { Minute = { R + 0.3, 0.3 }, Hour = { R - 0.5, 0.4 } } :: { [string]: { number } } do
		local w = Binding.pen(s, name, 1)
		w:bar(0, -0.3, 0, q[1] * 0.6, 0.12, 0, 0.08, "edge", edge)
		Dark.blade(w, 0, q[1] * 0.55, 0, q[1], q[2], 0, "coal", nil, 0.04)
	end
	if fanned then
		-- all the hands it has ever stopped
		s:bone("Fan", "Spine", { 0, 0, 0.5 })
		local w = Binding.pen(s, "Fan", 1)
		for i = 0, if awake then 9 else 7 do
			local n = if awake then 10 else 8
			local a = i * 360 / n + 18
			local far = if i % 2 == 0 then R + 1.0 else R + 0.66
			local x0, y0 = on(a, 1.5)
			local x1, y1 = on(a, far)
			Dark.blade(w, x0, y0, x1, y1, if i % 2 == 0 then 0.34 else 0.26, 0, if i % 2 == 0 then "slate" else "coal", nil, 0.035)
		end
	end
	s:bone("Pend", "Spine", { 0, -R + 0.1, 0.06 })
	s:box("Pend", { 0.07, 1.0, 0.07 }, { 0, -0.5, 0 }, "pale", metal)
	local pend = Binding.pen(s, "Pend", 1)
	Dark.disc(pend, 0, -1.16, 0.56, 0, 0.13, "coal", nil, 0.06)
	for _, z in { 0.07, -0.07 } do
		pend:disc(0, -1.16, 0.2, z, 0.05, "red", edge)
	end

	-- ───── animation ─────
	-- a: degrees of the second hand. b: degrees of the pendulum. c: how far the fan has turned
	local own: Dark.Own = {
		stands = { "Crown", "Hands", "Pend" },
		act = function(o, second, swing, fan, open)
			o.Second = { 0, 0, -second }
			o.Pend = b:mid(open, { 0, 0, swing })
			if fanned then
				o.Fan = b:mid(open, { 0, 0, -fan })
			end
		end,
		alive = { { "Minute", "rz", -60, 6 }, { "Hour", "rz", 40, 6, 0.3 } },
	}
	if geared then
		for i = 1, 2 do
			for j, F in { "F", "B" } do
				table.insert(own.alive :: any, { `Cog{F}{i}`, "rz", if (i + j) % 2 == 0 then 70 else -70, 3 })
			end
		end
	end
	-- tick, tock, tick, and nothing. Then three ticks at once
	local quiet: any = { { 0, "o1 p11 a0 b18 c0 h0" } }
	local cues: { any } = {}
	for i, q in { { 0.5, 30, -18 }, { 1.0, 60, 18 }, { 1.5, 90, -18 }, { 2.0, 120, 18 }, { 2.5, 150, -18 } } do
		table.insert(quiet, { q[1] - 0.1, `o1 a{q[2] - 30} b{-q[3] * -0.7} c{(i - 1) * 6}` })
		table.insert(quiet, { q[1], `o1 a{q[2]} b{q[3]} c{i * 6}`, "back" })
		table.insert(cues, { q[1], "tap" })
	end
	for _, m in {
		{ 2.72, "o1.02 p11 y.02 a150 b2 c30 h.2" }, { 3.7, "o1.02 p11 y.02 a150 b2.2 c30 h.3" }, { 3.78, "o.9 p15 y-.05 a210 b18 c42 h.9", "in" }, { 3.9, "o1.08 p8 y.05 a240 b-18 c48 h.7", "out" }, { 4.05, "o1 p11 y0 a270 b18 c54 h.3" },
		{ 4.4, "o1 a270 b14 c54 h0" }, { 4.5, "o1 a300 b-18 c60", "back" }, { 4.9, "o1 a300 b-14 c60" }, { 5.0, "o1 a330 b18 c66", "back" }, { 5.9, "o1 a330 b18 c66" }, { 6, "o1 p11 a360 b18 c72 h0", "back" },
	} do
		table.insert(quiet, m)
	end
	for _, q in { { 3.78, "tap" }, { 3.9, "tap" }, { 4.05, "snap" }, { 4.5, "tap" }, { 5.0, "tap" } } do
		table.insert(cues, q)
	end
	quiet.waves = { { "Book", "y", 0.05, 6 }, { "Book", "ry", 2, 6, 0.1 } }
	quiet.cues, quiet.turns = cues, { { 0.1, 1, 0.8 }, { 1.7, 1, 0.8 }, { 4.6, 1, 0.8 } }
	Dark.films(b, own, {
		idle = quiet,
		rest = { waves = { { "Book", "y", 0.05, 4.5 }, { "Book", "ry", 5, 4.5 } }, { 0, "o0 h0 a0 b16 c0" }, { 1.1, "o0 a0 b-16 c0", "smooth" }, { 1.2, "o0 a30 b-15 c9", "back" }, { 2.2, "o0 a30 b16 c9", "smooth" }, { 2.3, "o0 a60 b15 c18 h.4", "back" }, { 3.4, "o0 a60 b-16 c18", "smooth" }, { 3.5, "o0 a90 b-15 c27", "back" }, { 4.4, "o0 a90 b15 c27", "smooth" }, { 4.5, "o0 h0 a360 b16 c36" } },
		-- the hand runs once round an empty place, and where it has been there is a book
		appear = { cues = { { 0.1, "tap" }, { 0.25, "tap" }, { 0.4, "tap" }, { 0.55, "tap" }, { 0.7, "snap" } }, { 0, "o0 y.4 l-360 h1 r0 t9 a-720 b0 c-180" }, { 0.7, "o0 y0 l0 h2 r1 t9 a0 b0 c0", "in" }, { 0.8, "o0 l0 h2 r0 a30 b30 c9" }, { 1.02, "o1.24 y.08 p4 h2 r.2 a60 b-30 c30", "back" }, { 1.35, "o1 y0 p11 h0 r1 a0 b18 c0", "smooth" } },
		-- one tick, and somebody is a second older
		basic = { { 0, "o1 p11 l0 a0 b0 c0" }, { 0.1, "o1.14 p14 l10 a-30 b-20 c-9", "out" }, { 0.22, "o.8 p2 l-22 z-.2 h1.3 r.05 a60 b26 c18", "in" }, { 0.42, "o1 p11 l0 h0 r1 a0 b0 c0", "smooth" } },
		-- throws one of its hands
		skill1 = { { 0, "o1 p11 a0 b0 c0" }, { 0.28, "o1.2 p20 l26 z.3 h1.3 t1 a-120 b-26 c-30", "out" }, { 0.4, "o1.3 p-10 l-26 z-.4 h2.3 r.05 t1 a180 b30 c40", "in" }, { 0.72, "o1.16 p2 l-10 z-.2 h1.4 r.7 t1 a260 b-12 c50" }, { 1, "o1 p11 l0 h0 r1 a360 b0 c0", "smooth" } },
		-- draws a dial round somebody, and stops it
		skill2 = { { 0, "o1 p11 a0 b0 c0" }, { 0.3, "o1.3 p18 y.3 h1.5 t2 a-360 b-20 c-40", "in" }, { 0.45, "o1.36 p-6 y.2 z-.3 h2.8 r.3 t2 a0 b0 c0", "out" }, { 0.95, "o1.34 p-6 y.2 z-.3 h2.6 r.62 t2 a4 b0 c0" }, { 1.05, "o.9 p6 y0 h1.6 r.84 t2 a90 b24 c40", "in" }, { 1.4, "o1 p11 h0 r1 a360 b0 c0", "smooth" } },
		-- a whole day in one second, midnight strikes, and time stands still for everybody else
		burst = {
			{ 0, "o1 p11 l0 a0 b0 c0" }, { 0.3, "o.9 p8 l20 y.1 h.8 a-60 b-26 c-20", "out" }, { 0.7, "o.5 p4 l-180 y.3 h1.6 a360 b40 c120", "in" }, { 1.1, "o.2 p0 l-540 y.5 h2.5 a1440 b-50 c360" }, { 1.32, "o0 l-720 y.56 h2.9 a2160 b0 c540", "out" },
			{ 1.5, "o1.4 y.6 p-10 l-720 z-.3 h3.6 r.05 a2160 b0 c540", "back" }, { 2.0, "o1.36 y.6 p-8 l-720 h3.4 r.5 a2162 b0 c540" }, { 2.12, "o1.1 y.4 p2 l-720 h2 r.8 a2250 b26 c600", "in" }, { 2.5, "o1 y0 p11 l-720 h0 r1 a2520 b0 c720", "smooth" },
		},
		open = { { 0, "o1 p11 a0 b0 c0" }, { 0.34, "o.3 y-.4 p10 h1 a-180 b-26 c-60", "in" }, { 0.7, "o.2 y-.3 l-6 h1.9 a540 b30 c180" }, { 0.94, "o1.4 y.9 p-8 l0 h3 r.1 a720 b0 c360", "back" }, { 1.5, "o1.24 y1 p-2 h2.8 r.8 a780 b12 c400", "smooth" }, { 2.5, "o1.32 y1.08 p-4 h3 r1 a840 b-12 c440", "smooth" } },
		close = { { 0, "o1 p11 a0 b0 c0" }, { 0.16, "o1.12 y.08 a30 b-20 c10", "out" }, { 0.34, "o0 y-.06 p0 h1 a90 b30 c30", "in" }, { 0.5, "o0 l3 h.5 a90 b-14 c30" }, { 0.7, "o0 l0 a0 b0 c0", "smooth" } },
	})

	-- ───── aura: a broken clock. Its pieces go round in jumps, all at once ─────
	s:aura(function(d, t, c)
		local heat, ring, throw = Binding.drive(c)
		Ink.show(b, d, t, c, { hours, cup, wheels }, { rank = rank, corner = corner, sign = sign, hot = heat, shine = Dark.SHINE })
		local power = c.power
		local spine = c.bone("Spine")
		local hot = math.min(heat, 3)
		local now = tick(t * (1 + math.floor(hot)))
		local n = if d.low then 4 else 6 + rank
		for i = 1, n do
			local a = math.rad(i * 360 / n + now * 30 * (if i % 2 == 0 then 1 else -0.5))
			local r = 2.75 + 0.3 * rand(i * 3.3) + (if ring > 0.02 and ring < 0.98 and throw < 0.5 then 1.8 * Ease.outCubic(ring) else 0)
			local at = spine * CFrame.new(math.sin(a) * r, math.cos(a) * r * 0.86, 0.3 + 0.5 * math.sin(i * 2.4))
			if i % 3 == 0 then
				cog(d, at, 0.15 + 0.05 * rand(i), now * 1.05, power)
			elseif i % 3 == 1 then
				-- a mark of the dial that fell off
				d:box(at * CFrame.Angles(0, 0, -a), Vector3.new(0.07, 0.34, 0.07), LINE, power, "neon")
			else
				d:box(at * CFrame.Angles(0.3, 0.2, -a + 0.6), Vector3.new(0.3, 0.2, 0.05), SLATE, power, "smooth")
				d:box(at * CFrame.Angles(0.3, 0.2, -a + 0.6), Vector3.new(0.35, 0.25, 0.025), LINE, power, "neon")
			end
		end
		if throw > 8 then
			-- the hand draws the rim it will live in
			local go = math.clamp(ring, 0, 1)
			local many = if d.low then 10 else 20
			for i = 0, many - 1 do
				if i / many < go then
					local x0, y0 = on(i * 360 / many, 2.0)
					local at = spine * CFrame.new(x0 - 0.7, y0, 0) * CFrame.Angles(0, 0, -math.rad(i * 360 / many))
					d:box(at, Vector3.new(0.62, 0.07, 0.07), LINE, power, "neon")
				end
			end
		elseif throw > 0.6 and throw < 1.4 and ring > 0.02 and ring < 0.98 then
			local out = Ease.outQuad(ring)
			local at = spine * CFrame.new(0, 0.1, -0.8 - out * 5.8) * CFrame.Angles(0, 0, -t * 26)
			d:box(at, Vector3.new(0.12, 2.0, 0.09), LINE, power, "neon")
			d:box(at * CFrame.new(0, 0.86, 0) * CFrame.Angles(0, 0, math.pi / 4), Vector3.new(0.36, 0.36, 0.08), LINE, power, "neon")
			d:ball(at * CFrame.new(0, -0.9, 0), 0.3, RED, power)
			d:ring(at * CFrame.Angles(math.pi / 2, 0, 0), 1.06, 0.06, Dark.SOFT, 0.8 * power, 220)
		elseif throw > 1.6 and throw < 2.4 and ring > 0.02 and ring < 0.98 then
			local at = spine * CFrame.new(0, 0.1, -4)
			local grow = Ease.outCubic(math.clamp((ring - 0.02) / 0.28, 0, 1))
			local shatter = math.clamp((ring - 0.64) / 0.34, 0, 1)
			local fade = (1 - shatter) * power
			d:ring(at * CFrame.Angles(math.pi / 2, 0, 0), 1.9 * grow * (1 + 0.4 * shatter), 0.1, LINE, fade)
			for i = 0, 11 do
				if i % 3 == 0 or not d.low then
					local x0, y0 = on(i * 30, 1.6 * grow * (1 + 0.8 * shatter))
					d:box(at * CFrame.new(x0, y0, 0) * CFrame.Angles(0, 0, -math.rad(i * 30) + shatter * i), Vector3.new(if i % 3 == 0 then 0.13 else 0.07, 0.34, 0.08), LINE, fade, "neon")
				end
			end
			-- the hands race and then they don't
			local far = (1 - math.clamp((ring - 0.05) / 0.25, 0, 1)) ^ 2 * 14
			for i, q in { { 1.35, 0.13, 1, LINE }, { 0.95, 0.17, 0.4, LINE }, { 1.6, 0.06, 2.3, RED } } do
				local cf = at * CFrame.Angles(0, 0, -(far * (q[3] :: number) + i * 2))
				d:box(cf * CFrame.new(0, (q[1] :: number) * grow / 2, -0.04 * i), Vector3.new(q[2] :: number, (q[1] :: number) * grow, 0.07), q[4] :: Color3, fade, "neon")
			end
		end
		if heat > 1.9 and throw < 0.5 then
			-- midnight: a dial as large as a house behind it, and all twelve hands fall towards the middle
			local k = Ease.outCubic(math.clamp((heat - 1.9) / 1.1, 0, 1))
			local at = spine * CFrame.new(0, 0.2, 1.5)
			d:ring(at * CFrame.Angles(math.pi / 2, 0, 0), 4.2 * k, 0.13, LINE, power)
			d:ring(at * CFrame.Angles(math.pi / 2, 0, 0), 3.7 * k, 0.05, Dark.SOFT, power)
			for i = 0, 11 do
				if i % 2 == 0 or not d.low then
					local a = i * 30
					local drop = 3.95 - 0.5 * k * (0.5 + 0.5 * math.sin(t * 9 + i))
					local x0, y0 = on(a, drop * k)
					local cf = at * CFrame.new(x0, y0, 0) * CFrame.Angles(0, 0, -math.rad(a))
					d:box(cf, Vector3.new(0.09, 0.86, 0.07), if i == 0 then RED else LINE, power, "neon")
					d:box(cf * CFrame.new(0, -0.36, 0) * CFrame.Angles(0, 0, math.pi / 4), Vector3.new(0.26, 0.26, 0.06), if i == 0 then RED else LINE, power, "neon")
				end
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), if throw > 0.5 then 0 else ring, 2.6 + hot * 0.4, Dark.SOFT, LINE)
		Binding.glow(d, c, LINE, heat * 0.7 + 0.1, power)
	end)
end
