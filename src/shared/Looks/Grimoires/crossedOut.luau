--!strict
-- Crossed Out: the book of Strikethrough. Somebody went through it with a sword instead of a red pen. Both covers have lost a
-- corner, bandages hold the rest, and the greatsword that did it still hangs on its back.
-- Habit: the sword is drawn by the width of a finger and clicks home. For half a second nothing happens. Then the cut shows.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Dark = require(script.Parent.Shared.Dark)
local Ease = Kit.Ease
local rand, lerp, smooth = Ease.rand, Ease.lerp, Ease.smooth
local INK, ASH, SOFT, LINE, RED = Dark.INK, Dark.ASH, Dark.SOFT, Dark.LINE, Dark.RED

-- ───── what the pages show ─────
-- a sword without a guard, its point in the ground at x, y. lean: degrees to the right
local function sword(p: Ink.Pen, x: number, y: number, lean: number, long: number, wide: number, lift: number)
	local a = math.rad(lean)
	local dx, dy = math.sin(a), math.cos(a)
	local function to(u: number, v: number): (number, number)
		return x + dx * u * long + dy * v, y + dy * u * long - dx * v
	end
	local x1, y1 = to(0.66, 0)
	p:line(x, y, x1, y1, wide, LINE, 1, lift, "neon")
	local x0, y0 = to(0.02, 0.035)
	x1, y1 = to(0.64, 0.035)
	p:line(x0, y0, x1, y1, wide - 0.1, INK, 1, lift + 0.014)
	x0, y0 = to(0.66, 0)
	x1, y1 = to(0.94, 0)
	p:line(x0, y0, x1, y1, wide * 0.42, SOFT, 1, lift, "smooth")
	if not p.low then
		for i = 0, 2 do
			local u = 0.7 + i * 0.09
			local ax, ay = to(u, -wide * 0.24)
			local bx, by = to(u + 0.04, wide * 0.24)
			p:line(ax, ay, bx, by, 0.05, LINE, 1, lift + 0.014, "smooth")
		end
	end
	x1, y1 = to(0.96, 0)
	p:oval(x1, y1, wide * 0.6, wide * 0.6, 0, LINE, 1, lift, "neon")
end

-- it writes, it strikes out, and what was struck out falls off the page
local function struck(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local s = (t % 6.4) * k
	local round = math.floor(t / 6.4)
	for n, p in { l, r } do
		local rows = if p.low then 3 else 4
		for i = 0, rows - 1 do
			if n == 2 and i < 2 and not p.low then
				continue
			end
			local y = 1.08 - i * (2.16 / (rows - 1))
			local wrote = math.clamp((s - 0.1 - i * 0.24 - (n - 1) * 0.6) / 0.6, 0, 1)
			local cut = 2.5 + i * 0.2 + (n - 1) * 0.35
			local x, j = -0.95, 0
			while x < 0.8 do
				j += 1
				local long = 0.32 + 0.44 * rand(round * 7 + n * 31 + i * 5.3 + j * 2.1)
				local to = math.min(x + long, 0.95)
				if x < -0.95 + 1.9 * wrote then
					local fall = math.clamp((s - cut - 0.55 - rand(j * 3.7 + i) * 0.4) / 0.9, 0, 1)
					if fall < 1 then
						local d = fall * fall * 2.6
						local w = (to - x)
						p:box((x + to) / 2 + fall * (rand(j + i * 9) - 0.5) * 0.5, y - d, w, 0.17, fall * 150 * (rand(j * 5 + i) - 0.5), LINE, 1, 0.012 + fall * 0.05, "neon")
					end
				end
				x = to + 0.15
			end
			local go = math.clamp((s - cut) / 0.12, 0, 1)
			local gone = math.clamp((s - 5.5) / 0.5, 0, 1)
			if go > 0 and gone < 1 then
				p:line(-1.08, y - 0.07, -1.08 + 2.16 * go, y - 0.07 + 0.14 * go, 0.1 * (1 - gone), RED, 1, 0.07, "neon")
			end
		end
	end
	if not r.low then
		-- one word it is proud of. For a while
		local cut = 3.2
		for j = 0, 2 do
			local k1 = math.clamp((s - 0.7 - j * 0.35) / 0.35, 0, 1)
			local fall = math.clamp((s - cut - 0.6 - j * 0.13) / 0.8, 0, 1)
			if k1 > 0 and fall < 1 then
				r:letter(4 + round * 3 + j * 5, -0.62 + j * 0.62, 0.78 - fall * fall * 3, 0.8, LINE, k1, 1, 0.014, "neon")
			end
		end
		local go = math.clamp((s - cut) / 0.14, 0, 1)
		local gone = math.clamp((s - 5.5) / 0.5, 0, 1)
		if go > 0 and gone < 1 then
			r:line(-1.1, 0.6, -1.1 + 2.2 * go, 0.6 + 0.36 * go, 0.13 * (1 - gone), RED, 1, 0.07, "neon")
			r:line(1.1, 0.5, 1.1 - 2.2 * math.max(0, go * 2 - 1), 0.5 + 0.44 * math.max(0, go * 2 - 1), 0.09 * (1 - gone), RED, 1, 0.075, "neon")
		end
	end
end

-- one stroke across two pages. The moon slides off itself, and then the tower does
local SLOPE = -0.4
local TURN = math.deg(math.atan(SLOPE))
local function halves(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 6) % 1
	local flash = math.clamp((x - 0.2) / 0.035, 0, 1)
	local slide = smooth(math.clamp((x - 0.3) / 0.14, 0, 1)) * (1 - smooth(math.clamp((x - 0.86) / 0.1, 0, 1)))
	local late = smooth(math.clamp((x - 0.36) / 0.14, 0, 1)) * (1 - smooth(math.clamp((x - 0.88) / 0.1, 0, 1)))
	local a = math.rad(TURN)
	local ux, uy = math.cos(a), math.sin(a)
	-- the moon: two halves with a bright rim
	local mx, my, big = 0.02, 0.3, 0.9 * k
	for i, up in { 1, -1 } do
		local go = if i == 1 then slide * 0.42 else 0
		local gap = if i == 1 then slide * 0.08 else 0
		local cx, cy = mx - uy * gap + ux * go, my + ux * gap + uy * go
		local lift = if i == 1 then 0.03 else 0.012
		local n = if l.low then 2 else 4
		for j = 1, n do
			local d = (j - 0.5) / n * big * 0.94
			l:box(cx - uy * d * up, cy + ux * d * up, 2 * math.sqrt(math.max(0.01, (big * 0.95) ^ 2 - d * d)), big * 0.94 / n * 1.05, TURN, ASH, 1, lift)
		end
		l:arc(cx, cy, big, TURN, TURN + 180 * up, if l.low then 5 else 8, 0.12, LINE, 1, 1, lift + 0.016, "neon")
		if slide > 0.03 then
			l:line(cx - ux * big, cy - uy * big, cx + ux * big, cy + uy * big, 0.08, LINE, 1, lift + 0.016, "neon")
		end
	end
	for i, q in { { -0.36, -0.4, 0.26 }, { 0.3, -0.56, 0.17 }, { 0.12, 0.46, 0.24 } } do
		local go = if i == 3 then slide * 0.42 else 0
		l:oval(mx + (q[1] :: number) * k + ux * go, my + (q[2] :: number) * k + uy * go, q[3] :: number, q[3] :: number, 0, Dark.PALE, k, 0.046)
	end
	-- hills
	l:trace({ { -1.1, -1.18 }, { -0.5, -0.92 }, { 0.1, -1.16 }, { 0.6, -0.98 }, { 1.12, -1.2 } }, 0.1, SOFT, k, 1, 0.012, "smooth")
	r:trace({ { -1.12, -1.2 }, { -0.6, -1.3 }, { 0.2, -1.26 }, { 1.0, -1.34 } }, 0.1, SOFT, k, 1, 0.012, "smooth")
	-- the tower
	local function cut(px: number): number
		return -0.28 + SLOPE * px
	end
	local w = 0.42
	local sx, sy = ux * late * 0.36, uy * late * 0.36
	for side = -1, 1, 2 do
		r:line(side * w * 1.12, -1.26, side * w, cut(side * w) - 0.03, 0.1, LINE, k, 0.014, "neon")
		r:line(side * w + sx, cut(side * w) + 0.05 + sy, side * w * 0.94 + sx, 0.66 + sy, 0.1, LINE, k, 0.03, "neon")
		r:line(side * 0.6 + sx, 0.66 + sy, sx, 1.36 + sy, 0.1, LINE, k, 0.03, "neon")
	end
	r:line(-0.6 + sx, 0.66 + sy, 0.6 + sx, 0.66 + sy, 0.1, LINE, k, 0.03, "neon")
	r:box(sx, 0.3 + sy, 0.2, 0.34, 0, LINE, k, 0.03, "neon")
	r:box(0, -0.92, 0.26, 0.5, 0, SOFT, k, 0.014, "smooth")
	if late > 0.02 then
		r:line(-w, cut(-w) - 0.03, w, cut(w) - 0.03, 0.07, LINE, 1, 0.014, "neon")
		r:line(-w + sx, cut(-w) + 0.05 + sy, w + sx, cut(w) + 0.05 + sy, 0.07, LINE, 1, 0.034, "neon")
	end
	-- the stroke itself: there and gone
	if flash > 0 and x < 0.33 then
		local thin = 0.11 * (1 - math.clamp((x - 0.25) / 0.08, 0, 1))
		l:line(-1.12, 0.3 + 1.14 * -SLOPE, lerp(-1.12, 1.2, math.min(1, flash * 2)), 0.3 + 1.14 * -SLOPE + SLOPE * 2.32 * math.min(1, flash * 2), thin, RED, 1, 0.08, "neon")
		if flash > 0.5 then
			local f = flash * 2 - 1
			r:line(-1.2, cut(-1.2), lerp(-1.2, 1.12, f), cut(lerp(-1.2, 1.12, f)), thin, RED, 1, 0.08, "neon")
		end
	end
end

-- a field where swords grow, and one more that comes down
local function field(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	l:trace({ { -1.12, -1.02 }, { -0.4, -0.86 }, { 0.4, -0.94 }, { 1.12, -1.06 } }, 0.1, LINE, k, 1, 0.012, "neon")
	r:trace({ { -1.12, -1.06 }, { -0.4, -1.12 }, { 0.4, -1.06 }, { 1.12, -0.94 } }, 0.1, LINE, k, 1, 0.012, "neon")
	for i, q in { { -0.78, -0.94, -14, 1.35, 0.2 }, { -0.3, -0.86, 9, 1.95, 0.27 }, { 0.3, -0.92, -7, 1.5, 0.22 }, { 0.8, -1.0, 17, 1.75, 0.24 } } do
		if i % 2 == 0 or not l.low then
			sword(l, q[1], q[2], q[3] + 1.2 * math.sin(t * 1.7 + i * 2), q[4] * k, q[5], 0.016 + 0.004 * i)
		end
	end
	-- a bandage in the wind
	local flag = {}
	for i = 0, 4 do
		flag[i + 1] = { -0.02 + i * 0.24, 0.74 + 0.1 * math.sin(t * 4 - i * 1.1) * i / 2 - i * 0.03 }
	end
	l:trace(flag, 0.12, SOFT, k, 1, 0.05, "smooth")
	local x = (t / 4.4) % 1
	local down = math.clamp((x - 0.22) / 0.05, 0, 1)
	local up = math.clamp((x - 0.9) / 0.1, 0, 1)
	local hit = math.clamp((x - 0.27) / 0.22, 0, 1)
	local shake = if x > 0.27 then math.sin((x - 0.27) * 260) * 5 * (1 - hit) ^ 2 else 0
	local y = -1.0 + 2.9 * (1 - down * down) + 3 * up * up
	if y < 1.5 then
		sword(r, 0.02, y, 8 + shake, 2.45 * k, 0.42, 0.03)
	end
	if hit > 0 and hit < 1 then
		for side = -1, 1, 2 do
			for i = 1, if r.low then 2 else 3 do
				local d = side * (0.2 + 0.36 * i * Ease.outCubic(hit))
				r:petal(d, -0.98 + 0.5 * math.sin(hit * math.pi) * (1.1 - i * 0.24), 0.34 * (1 - hit), 0.16, side * (40 + i * 14), LINE, 1, 0.05, "neon")
			end
			r:line(side * 0.1, -1.16, side * (0.2 + 0.7 * Ease.outCubic(hit)), -1.3, 0.09 * (1 - hit * 0.6), RED, 1, 0.05, "neon")
		end
	end
end

-- what it earns, seen from the page side: cuts across the corners, the last one is red
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	for i = 1, math.min(rank + 1, 4) do
		local d = i * 0.115
		local long = 0.46 - math.abs(i - 2) * 0.1
		local cx, cy = x + out * (0.12 - d), y + up * (0.14 - d)
		p:line(cx - out * long * 0.5, cy + up * long * 0.5, cx + out * long * 0.5, cy - up * long * 0.5, 0.06, if i == 4 then RED else LINE, 1, 0.05, "neon")
	end
end
-- a small blade in the air
local function dagger(d: any, cf: CFrame, long: number, a: number, red: boolean?)
	d:box(cf, Vector3.new(long * 0.17, long, 0.05), if red then RED else LINE, a, "neon")
	d:box(cf * CFrame.new(long * 0.022, 0, 0), Vector3.new(long * 0.1, long * 0.92, 0.08), INK, a, "smooth")
	d:box(cf * CFrame.new(0, long * 0.5, 0) * CFrame.Angles(0, 0, math.pi / 4), Vector3.new(long * 0.12, long * 0.12, 0.05), if red then RED else LINE, a, "neon")
	d:post(cf * CFrame.new(0, -long * 0.66, 0), long * 0.09, long * 0.34, SOFT, a, "smooth")
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	dagger(d, at * CFrame.Angles(0, 0.4 * i, 0.5 * math.sin(i * 2.2 + t * 0.7)), w * 0.9, a)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local tied, doubled, fanned, awake = rank >= 1, rank >= 2, rank >= 3, rank >= 4
	s:palette(Dark.tones)
	s:grain({ white = "cloth", pale = "cloth", steel = "metal", ash = "metal", coal = "leather" })
	local b = Binding.new(s, { w = 1.72, thick = 0.5, pw = 1.36, ph = 2.1, lean = 15, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 2.4 })
	local edge, edge2 = Dark.edge, Dark.edge2
	local two: any = { d = 2, shadow = false }
	local flat: any = { shadow = false }

	b:both(function(p, side)
		-- the reader's left cover lost its upper corner, the right one its lower corner
		local u = side
		p:plate(0.03, -1.42, 0.98, 1.42, 0.12, 0.14, "coal")
		p:poly({ { 0.98, -u * 1.42 }, { 1.72, -u * 1.42 }, { 1.72, u * 0.86 }, { 0.98, u * 1.42 } }, 0.12, 0.14, "coal")
		Dark.rim(p, { { 0.03, u * 1.42 }, { 0.98, u * 1.42 }, { 1.72, u * 0.86 }, { 1.72, -u * 1.42 }, { 0.03, -u * 1.42 } }, 0.12, 0.17, { [5] = true }, 0.05)
		local name = if side == 1 then "CutF" else "CutB"
		s:bone(name, p.bone, { side * 1.5, u * 1.27, 0.12 })
		local bit = Binding.pen(s, name, side)
		Dark.plate(bit, { { -0.34, u * 0.22 }, { 0.3, u * 0.22 }, { 0.3, -u * 0.26 } }, 0, 0.14, "coal", nil, nil, 0.05)
		-- three rows that were struck out, by somebody who was angry
		for i, q in { { 0.3, 1.4, 0.62 }, { 0.3, 1.1, 0.24 }, { 0.42, 1.36, -0.14 } } do
			p:bar(q[1], q[3], q[2], q[3], 0.15, 0.2, 0.04, if i == 2 then "ash" else "pale", if i == 1 then flat else two)
		end
		p:bar(0.05, side * 0.1, 1.76, side * 0.72, 0.09, 0.25, 0.05, "red", edge)
		-- bandages. They go all the way round
		local straps = { { 0.16, -u * 0.72, 1.8, -u * 0.5 } }
		if tied then
			table.insert(straps, { 0.16, u * 0.98, 1.44, u * 1.06 })
			table.insert(straps, { 0.1, -u * 1.2, 1.8, -u * 0.94 })
		end
		for i, q in straps do
			p:bar(q[1], q[2], q[3], q[4], if i == 1 then 0.28 else 0.2, 0.12, 0.23, if i == 1 then "white" else "pale", flat)
		end
		if awake then
			p:spike(1.66, -u * 1.1, 2.3, -u * 1.5, 0.3, 0.12, "red", edge, 0.06)
			Dark.blade(p, 1.6, -u * 1.0, 2.3, -u * 1.3, 0.3, 0.12, "black", nil, 0.035)
		end
	end)

	-- ───── spine: wrapped like a hilt ─────
	s:box("Spine", { 0.52, 2.86, 0.3 }, { 0, 0, 0.12 }, "black")
	for i = 0, 5 do
		s:box("Spine", { 0.58, 0.24, 0.35 }, { 0, -1.12 + i * 0.45, 0.12 }, if i % 2 == 0 then "white" else "pale", { rot = { 0, 0, if i % 2 == 0 then 13 else -11 }, shadow = false, d = if i % 2 == 0 then 1 else 2 })
	end
	b:ribbon("Tail", { 0.12, -1.42, 0.14 }, 4, 0.3, 0.2, "white", { stiff = 30, wind = 12 })
	if tied then
		b:ribbon("Tail2", { -0.14, -1.42, 0.2 }, 3, 0.26, 0.15, "pale", { stiff = 34, wind = 16, d = 2 })
	end

	-- ───── the swords on its back ─────
	s:bone("Rack", "Spine", { 0, 0, 0.42 })
	local function great(name: string, turn: number, z: number, from: number, to: number, w: number, fill: string, flip: number)
		s:bone(name, "Rack", { 0, 0, z }, { 0, 0, turn })
		local p = Binding.pen(s, name, 1)
		p:plate(-w, from, w, to - w * 1.7, 0, 0.1, fill)
		p:tri({ -w, to - w * 1.7 }, { w, to - w * 1.7 }, { flip * w, to }, 0, 0.1, fill)
		p:bar(flip * w, from, flip * w, to + 0.03, 0.07, 0, 0.13, "edge", edge)
		p:bar(-flip * w, to - w * 1.7, flip * w, to + 0.03, 0.07, 0, 0.13, "edge", edge)
		p:bar(-flip * w, from, -flip * w, to - w * 1.7, 0.035, 0, 0.12, "edge", edge2)
		p:bar(-w * 1.05, from, w * 1.05, from - 0.1, 0.16, 0, 0.2, "ash")
		p:bar(0, from - 0.1, 0, from - 1.0, w * 0.76, 0, 0.17, "black")
		for i = 0, 3 do
			p:bar(-w * 0.4, from - 0.24 - i * 0.2, w * 0.4, from - 0.34 - i * 0.2, 0.09, 0, 0.21, "white", if i % 2 == 0 then flat else two)
		end
		p:arc(0, from - 1.13, 0.15, 0, 360, 6, 0.08, 0, 0.09, "steel")
		if awake then
			p:bar(-flip * w * 0.35, from + 0.2, -flip * w * 0.35, to - w * 2.4, 0.05, 0, 0.15, "red", edge)
		end
	end
	great("Great", 37, 0, -1.5, 2.95, 0.3, "slate", -1)
	if doubled then
		great("Slim", -41, 0.2, -1.6, 2.7, 0.17, "coal", 1)
	end
	if fanned then
		for side = -1, 1, 2 do
			local name = if side == 1 then "WingL" else "WingR"
			s:bone(name, "Rack", { side * 1.35, 0.1, -0.06 })
			local p = Binding.pen(s, name, side)
			for i, q in { { 34, 1.75, 0.27 }, { 6, 2.05, 0.3 }, { -22, 1.7, 0.26 }, { -48, 1.3, 0.22 } } do
				if i < 4 or awake then
					local a = math.rad(q[1])
					local c, n = math.cos(a), math.sin(a)
					Dark.blade(p, c * 0.42, n * 0.42, c * q[2], n * q[2], q[3], (i % 2) * 0.12, if i % 2 == 0 then "slate" else "coal", nil, 0.04)
				end
			end
		end
	end

	-- ───── animation ─────
	-- a: how far the sword is drawn. b: how far the blades at its sides are spread, in degrees. c: how far the cut has slipped
	local own: Dark.Own = {
		stands = { "Rack" },
		act = function(o, drawn, spread, slip)
			o.Great = { 0, 0, 0, y = -0.42 * drawn }
			o.Slim = { 0, 0, 0, y = -0.3 * drawn }
			o.WingL, o.WingR = { 0, 0, spread }, { 0, 0, -spread }
			o.CutF = { 0, 0, -9 * slip, x = 0.24 * slip, y = 0.1 * slip }
			o.CutB = { 0, 0, -9 * slip, x = -0.24 * slip, y = -0.1 * slip }
		end,
	}
	if fanned then
		own.alive = { { "WingL", "rz", 4, 3, 0.1 }, { "WingR", "rz", -4, 3, 0.1 }, { "WingL", "y", 0.05, 3, 0.4 }, { "WingR", "y", 0.05, 3, 0.4 } }
	end
	Dark.films(b, own, {
		idle = {
			flutter = 1.4, waves = { { "Book", "y", 0.05, 6 }, { "Book", "ry", 2, 6, 0.1 } },
			cues = { { 2.6, "tink" }, { 3.44, "snap" }, { 4.02, "tap" } }, turns = { { 0.7, 1, 0.8 }, { 4.5, 1, 0.8 } },
			{ 0, "o1 p11 a0 b0 c0 h0" }, { 1.3, "o1.03 p11 a0 b3 c0" }, { 2.5, "o1 p11 a0 b0 c0 h0" }, { 3.1, "o1 p10 a1 b-8 c0 h.4", "smooth" }, { 3.36, "o1 p10 a1.05 b-9 c0 h.5" }, { 3.44, "o1 p12 a0 b3 c0 h1.2 r0 t3", "in" },
			{ 3.94, "o1 p11.6 a0 b3 c0 h1 r1 t3" }, { 4.02, "o.93 p15 l-4 a0 b14 c1 h1.4", "out" }, { 4.24, "o1.03 p9 l2 a0 b2 c1.1 h.7" }, { 4.5, "o1 p11 l0 a0 b0 c1 h.2" }, { 5.4, "o1 a0 b0 c0 h0", "smooth" }, { 6, "o1 p11 a0 b0 c0 h0" },
		},
		rest = { waves = { { "Book", "y", 0.05, 4.5 }, { "Book", "ry", 5, 4.5 } }, { 0, "o0 h0 a0 b-20 c0" }, { 2.2, "o0 a0 b-14 c0" }, { 2.7, "o0 a1 b-22 c0 h.4", "smooth" }, { 2.95, "o0 a1 b-22 c0" }, { 3.02, "o0 a0 b-12 c0 h1", "in" }, { 3.4, "o0 a0 b-14 c.6 h.4", "out" }, { 4.5, "o0 h0 a0 b-20 c0", "smooth" } },
		-- a line in the empty air. It opens like a page
		appear = { cues = { { 0.02, "tink" }, { 0.36, "snap" } }, { 0, "o0 y0 h1 r0 t9 a0 b-70 c1.6" }, { 0.36, "o0 y0 h2 r1 t9 a0 b-70 c1.6", "in" }, { 0.5, "o0 h2.4 r0 a0 b-60 c1.6" }, { 0.86, "o1.24 y.08 p4 h2 r.3 a1 b34 c1", "back" }, { 1.35, "o1 y0 p11 h0 r1 a0 b0 c0", "smooth" } },
		-- one stroke
		basic = { { 0, "o1 p11 l0 a0 b0 c0" }, { 0.12, "o1.04 p15 l20 z.1 a1 b-14 c0 r0 t4", "out" }, { 0.24, "o1.06 p2 l-30 z-.25 a0 b24 c1 h1.8 r.5 t4", "in" }, { 0.42, "o1 p11 l0 z0 a0 b0 c0 h0 r1 t4", "smooth" } },
		-- three cuts, one after the other
		skill1 = { { 0, "o1 p11 l0 a0 b0 c0" }, { 0.24, "o1.1 p17 l32 z.25 a1 b-22 c0 h1.2 r0 t1", "out" }, { 0.36, "o1.16 p2 l-34 z-.3 a0 b30 c1 h2.2 r.04 t1", "in" }, { 0.5, "o1.14 p6 l30 z-.3 a.6 b10 c1 h2 r.3 t1", "in" }, { 0.64, "o1.18 p0 l-22 z-.35 a0 b34 c1.3 h2 r.56 t1", "in" }, { 1, "o1 p11 l0 z0 a0 b0 c0 h0 r1 t1", "smooth" } },
		-- somebody's name is written down. Then it is struck out
		skill2 = { { 0, "o1 p11 a0 b0 c0" }, { 0.3, "o1.26 p17 y.2 a1.2 b-26 c0 h1.6 r0 t2", "in" }, { 0.42, "o1.3 p14 y.2 a1.2 b-28 c0 h1.8 r.4 t2" }, { 0.5, "o1.06 p-6 y.1 z-.35 l-10 a0 b40 c1.4 h2.8 r.5 t2", "in" }, { 0.95, "o1.16 p-2 y.1 z-.3 l-8 a0 b34 c1.4 h2 r.8 t2" }, { 1.4, "o1 p11 y0 z0 l0 a0 b0 c0 h0 r1 t2", "smooth" } },
		-- blades fall round it, and one last line goes through everything
		burst = {
			{ 0, "o1 p11 l0 a0 b0 c0" }, { 0.3, "o.8 p18 l12 y-.1 a1 b-30 c0 h.8", "out" }, { 0.75, "o.3 p6 l-60 y.35 a1.3 b-60 c0 h1.7", "in" }, { 1.32, "o0 l-360 y.6 a1.4 b-80 c0 h2.6", "in" },
			{ 1.5, "o1.4 y.6 p-10 l-360 z-.3 a0 b52 c2 h3.6 r.05", "back" }, { 2.0, "o1.34 y.6 p-8 l-360 a0 b46 c2.2 h3.2 r.5" }, { 2.12, "o1.02 y.3 p6 l-364 a0 b10 c1 h1.6 r.8", "in" }, { 2.5, "o1 y0 p11 l-360 a0 b0 c0 h0 r1", "smooth" },
		},
		open = { { 0, "o1 p11 l0 a0 b0 c0" }, { 0.34, "o.2 y-.4 p14 a1 b-40 c0 h1", "in" }, { 0.74, "o.1 y-.36 l8 a1.4 b-60 c0 h2" }, { 0.86, "o1.36 y.9 p-8 l0 a0 b50 c1.8 h3 r.1", "back" }, { 1.5, "o1.24 y1 p-2 a0 b40 c1.6 h2.7 r.8", "smooth" }, { 2.5, "o1.3 y1.08 p-4 a0 b46 c1.8 h2.9 r1", "smooth" } },
		close = { { 0, "o1 p11 a0 b0 c0" }, { 0.16, "o1.1 y.08 a1 b16 c.4", "out" }, { 0.32, "o0 y-.06 p0 a0 b-30 c0 h1", "in" }, { 0.46, "o0 l3 a0 b-12 c0 h.4" }, { 0.7, "o0 l0 a0 b-20 c0", "smooth" } },
	})

	-- ───── aura: blades that circle it, always with the point to the ground ─────
	s:aura(function(d, t, c)
		local heat, ring, throw = Binding.drive(c)
		Ink.show(b, d, t, c, { halves, struck, field }, { rank = rank, corner = corner, sign = sign, hot = heat, shine = Dark.SHINE })
		local power = c.power
		local spine = c.bone("Spine")
		local hot = math.min(heat, 3)
		local n = if d.low then 3 else 4 + math.min(rank, 3)
		for i = 1, n do
			local a = i * math.pi * 2 / n + t * (0.5 + 0.5 * hot)
			local r = 2.75 + 0.24 * math.sin(t * 1.3 + i * 2)
			local y = 0.5 * math.sin(t * 1.1 + i * 2.4) - 0.1
			dagger(d, spine * CFrame.new(math.sin(a) * r, y, 1.15 + math.cos(a) * 0.6) * CFrame.Angles(0, a, math.pi + 0.18 * math.sin(t * 2 + i)), 0.72 + 0.2 * rand(i), power * 0.96, awake and i % 3 == 0)
		end
		-- every now and then the air itself has a cut
		for i = 0, if d.low then 0 else 1 do
			local f = (t / 1.9 + i * 0.53) % 1
			if f < 0.22 then
				local seed = math.floor(t / 1.9 + i * 0.53) * 3 + i
				local cf = spine * CFrame.new((rand(seed) - 0.5) * 4.6, (rand(seed + 1) - 0.5) * 3.2, 0.7) * CFrame.Angles(0, 0, (rand(seed + 2) - 0.5) * 2.6)
				d:box(cf, Vector3.new(1.7 * Ease.outCubic(math.min(1, f / 0.08)), 0.05 * (1 - f / 0.22), 0.04), if i == 0 then LINE else RED, power, "neon")
			end
		end
		if throw > 8 then
			local go = math.clamp(ring, 0, 1)
			d:box(spine * CFrame.new(-0.86, 2.3 - 2.3 * go, 0), Vector3.new(0.09, 4.6 * go, 0.09), LINE, power, "neon")
			d:box(spine * CFrame.new(-0.86, 2.3 - 2.3 * go, 0.02), Vector3.new(0.2, 4.4 * go, 0.05), RED, power * 0.8, "neon")
		elseif throw > 3.6 then
			-- the swing of its own sword
			if ring > 0.02 and ring < 0.98 then
				local out = Ease.outCubic(ring)
				local at = spine * CFrame.new(0, 0, -1.2 - out * 1.6) * CFrame.Angles(math.rad(-68), math.rad(26), 0)
				d:ring(at, 2.5 + out * 0.5, 0.34 * (1 - ring), LINE, power, 150)
				d:ring(at, 2.2 + out * 0.5, 0.1 * (1 - ring), RED, power, 120)
			end
		elseif throw > 2.6 then
			-- the cut you only see afterwards
			if ring > 0.02 and ring < 0.98 then
				local wide = if ring < 0.2 then ring / 0.2 else 1
				d:box(spine * CFrame.new(0, 0.1, -0.9) * CFrame.Angles(0, 0, -0.42), Vector3.new(6 * wide, 0.05 * (1 - ring), 0.05), LINE, power, "neon")
			end
		elseif throw > 1.6 then
			local at = spine * CFrame.new(0, 0.2, -4)
			local wrote = math.clamp(ring / 0.36, 0, 1)
			local cut = math.clamp((ring - 0.44) / 0.08, 0, 1)
			local fall = math.clamp((ring - 0.6) / 0.38, 0, 1)
			for i = 0, 2 do
				local k = math.clamp(wrote * 3 - i, 0, 1)
				if k > 0.05 and fall < 1 then
					local cf = at * CFrame.new(1.25 - i * 1.25, -4 * fall * fall, 0) * CFrame.Angles(0, math.pi, fall * (i - 1) * 1.4)
					Ink.letter(d, cf, 5 + i * 4, 1.6 * (0.6 + 0.4 * k), LINE, power * k, "neon")
				end
			end
			if cut > 0 and fall < 1 then
				d:box(at * CFrame.new(2.6 - 2.6 * cut, 0, -0.1) * CFrame.Angles(0, 0, -0.1), Vector3.new(5.2 * cut, 0.2 * (1 - fall), 0.09), RED, power, "neon")
			end
		elseif throw > 0.6 then
			for i = 0, 2 do
				local f = (ring - i * 0.26) / 0.42
				if f > 0.02 and f < 1 then
					local out = Ease.outQuad(f)
					local at = spine * CFrame.new(0, 0.2, -0.8 - out * 5.4) * CFrame.Angles(0, 0, ({ -0.7, 0.75, 0.05 })[i + 1]) * CFrame.Angles(math.rad(-80), math.pi / 2 * 0, 0)
					d:ring(at, 1.5 + out * 0.8, 0.3 * (1 - f), LINE, power, 130)
					d:ring(at * CFrame.new(0, 0.05, 0), 1.34 + out * 0.8, 0.1 * (1 - f), RED, power, 110)
				end
			end
		end
		if heat > 1.9 and throw < 0.5 then
			-- a ring of greatswords comes down behind it
			local k = math.clamp((heat - 1.9) / 1.1, 0, 1)
			local many = if d.low then 5 else 9
			for i = 0, many - 1 do
				local a = (i / (many - 1) - 0.5) * 2.7
				local mine = math.clamp(k * 1.8 - math.abs(i / (many - 1) - 0.5) * 1.6, 0, 1)
				if mine > 0 then
					local r = 3.7
					local cf = spine * CFrame.new(math.sin(a) * r, 0.2 + math.cos(a) * 1.6 + 4 * (1 - mine) ^ 2, 1.5) * CFrame.Angles(0, 0, math.pi - a * 0.5)
					dagger(d, cf, 2.7, power * mine, i == (many - 1) / 2)
				end
			end
			if heat > 3.05 then
				d:box(spine * CFrame.new(0, 0.1, -0.9) * CFrame.Angles(0, 0, -0.42), Vector3.new(11, 0.13 * (heat - 3) / 0.6, 0.08), RED, power, "neon")
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), if throw > 0.5 then 0 else ring, 2.6 + hot * 0.4, Dark.SOFT, LINE)
		Binding.glow(d, c, LINE, heat * 0.7 + 0.08, power)
	end)
end
