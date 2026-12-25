--!strict
-- Paperweight: the book of Deadweight. Broken slabs of black stone, a ram's horns, and a ball on a chain that never lets it rise.
-- Everything falls towards it: rubble, light, the lines on its own pages.
-- Habit: it sinks a little more with every breath, until the chain jerks and it pulls itself up again.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Dark = require(script.Parent.Shared.Dark)
local Ease = Kit.Ease
local rand, lerp, smooth = Ease.rand, Ease.lerp, Ease.smooth
local INK, SLATE, SOFT, LINE, RED = Dark.INK, Dark.SLATE, Dark.SOFT, Dark.LINE, Dark.RED

-- ───── what the pages show ─────
-- the weight itself: black, a white edge, and one crack that glows
local CRACK = { { -0.47, 0.1 }, { -0.24, 0.26 }, { -0.12, 0.0 }, { 0.12, 0.12 }, { 0.2, -0.16 }, { 0.44, -0.14 } }
local BRANCH = { { 0.2, -0.16 }, { 0.06, -0.3 }, { 0.1, -0.46 } }
local function weight(p: Ink.Pen, x: number, y: number, size: number, turn: number, glow: number)
	p:oval(x, y, size * 1.05 + 0.1, size * 1.05 + 0.1, 0, LINE, 1, 0.03, "neon")
	p:oval(x, y, size, size, 0, INK, 1, 0.046)
	local c, n = math.cos(turn) * size, math.sin(turn) * size
	for _, line in { CRACK, BRANCH } do
		local points = {}
		for i, q in line do
			points[i] = { x + q[1] * c - q[2] * n, y + q[1] * n + q[2] * c }
		end
		p:trace(points, 0.075 * (0.6 + glow), RED, 1, 1, 0.08, "neon")
	end
end
local function stone(p: Ink.Pen, x: number, y: number, w: number, turn: number)
	p:box(x, y, w * 1.34, w * 1.2, turn, LINE, 1, 0.024, "neon")
	p:box(x, y, w, w * 0.86, turn, SLATE, 1, 0.04)
end

-- ruled paper, and something far too heavy that rolls across it. The lines bend, the words slide down
local function ruled(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 6.4) % 1
	local at = if x < 0.2 then lerp(-2.6, -1.05, smooth(x / 0.2)) elseif x < 0.44 then -1.05 elseif x < 0.6 then lerp(-1.05, 1.05, smooth((x - 0.44) / 0.16)) elseif x < 0.84 then 1.05 else lerp(1.05, 2.6, smooth((x - 0.84) / 0.16))
	local y = 0.06 + 0.08 * math.sin(t * 1.7)
	local rows, steps = if l.low then 5 else 7, if l.low then 4 else 6
	for i, p in { l, r } do
		local bx = at + (if i == 1 then 1.05 else -1.05)
		for row = 0, rows - 1 do
			local y0 = 1.44 - row * 2.88 / (rows - 1)
			local points = {}
			for j = 0, steps do
				local px = -0.95 + j * 1.9 / steps
				local dx, dy = bx - px, y - y0
				local far = math.max(0.02, math.sqrt(dx * dx + dy * dy))
				local pull = math.min(0.62 / (0.22 + far * far), far * 0.96)
				points[j + 1] = { math.clamp(px + dx / far * pull, -1, 1), y0 + dy / far * pull }
			end
			p:trace(points, 0.07, if row % 2 == 0 then LINE else SOFT, k, 1, 0.01, "smooth")
		end
		if bx > -0.86 and bx < 0.86 then
			weight(p, bx, y, 0.94 * k, -at * 2.6, 0.5 + 0.3 * math.sin(t * 6))
		end
	end
end

-- a pair of scales. On the left a mountain, on the right this book
local function scales(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 5.6) % 1
	-- tip: 1 the mountain is down, -1 the book is down
	local fall = math.clamp((x - 0.3) / 0.07, 0, 1)
	local tip = 1
	if x > 0.37 and x < 0.86 then
		local s = (x - 0.37) * 5.6
		tip = -1 + 0.34 * math.exp(-s * 3.4) * math.abs(math.cos(s * 9))
	elseif x >= 0.86 then
		tip = lerp(-1, 1, smooth((x - 0.86) / 0.14))
	end
	local high = 0.42 * tip
	-- post and foot stand in the gutter
	for i, p in { l, r } do
		local in0 = if i == 1 then 0.97 else -0.97
		local out = if i == 1 then -0.22 else 0.22
		local way = if i == 1 then -high else high
		p:line(in0, 1.3, in0, -1.34, 0.14, LINE, k, 0.012, "smooth")
		p:line(in0, -1.34, in0 + (if i == 1 then -0.5 else 0.5), -1.34, 0.14, LINE, k, 0.012, "smooth")
		p:line(in0, 0.96, out, 0.96 + way, 0.13, LINE, k, 0.02, "neon")
		p:oval(out, 0.96 + way, 0.19, 0.19, 0, LINE, k, 0.03, "neon")
		-- the pan
		local y = way - 0.46
		p:line(out, 0.96 + way, out - 0.6, y, 0.055, SOFT, k, 0.012, "smooth")
		p:line(out, 0.96 + way, out + 0.6, y, 0.055, SOFT, k, 0.012, "smooth")
		p:trace({ { out - 0.72, y }, { out - 0.46, y - 0.2 }, { out + 0.46, y - 0.2 }, { out + 0.72, y } }, 0.12, LINE, k, 1, 0.02, "smooth")
		if i == 1 then
			-- a mountain with snow on it, jumping when it loses
			local hop = if x > 0.37 and x < 0.5 then math.sin((x - 0.37) / 0.13 * math.pi) * 0.3 else 0
			local m = y + 0.02 + hop
			p:trace({ { out - 0.62, m }, { out - 0.34, m + 0.5 }, { out - 0.2, m + 0.34 }, { out + 0.08, m + 0.96 }, { out + 0.32, m + 0.46 }, { out + 0.42, m + 0.54 }, { out + 0.64, m } }, 0.1, LINE, k, 1, 0.03, "smooth")
			p:trace({ { out - 0.08, m + 0.62 }, { out + 0.04, m + 0.48 }, { out + 0.13, m + 0.62 }, { out + 0.22, m + 0.52 } }, 0.07, SOFT, k, 1, 0.03, "smooth")
			if hop > 0 then
				for j = 1, 4 do
					local f = (x - 0.37) / 0.13
					stone(p, out + (j - 2.5) * 0.3 * (1 + f), m + 0.5 + 1.3 * f * (1.1 - f) + 0.1 * j, 0.09, j * 40 + f * 300)
				end
			end
		else
			-- the book falls onto its pan
			local up = (1 - fall * fall) * 1.5
			if x > 0.28 and x < 0.9 then
				local b = y + 0.16 + up
				p:box(out, b, 0.74, 0.46, 0, LINE, k, 0.03, "neon")
				p:box(out, b, 0.62, 0.34, 0, INK, k, 0.046)
				p:line(out - 0.2, b + 0.1, out + 0.02, b - 0.04, 0.065, RED, k, 0.08, "neon")
				p:line(out + 0.02, b - 0.04, out + 0.2, b + 0.07, 0.065, RED, k, 0.08, "neon")
				local hit = (x - 0.37) / 0.09
				if hit > 0 and hit < 1 then
					for side = -1, 1, 2 do
						p:line(out + side * (0.5 + 0.3 * hit), y - 0.3 - 0.1 * hit, out + side * (0.74 + 0.4 * hit), y - 0.36 - 0.14 * hit, 0.06 * (1 - hit), LINE, 1, 0.02, "neon")
					end
				end
			end
		end
	end
end

-- three fingers of a hand, the third one is in the middle: foot, knee, top and tip while it is open, and then while it is shut
local FINGERS = {
	{ { -0.4, -1.15 }, { -1.02, -0.55 }, { -1.0, 0.28 }, { -0.6, 0.9 }, { -0.4, -1.15 }, { -0.9, -0.5 }, { -0.76, 0.28 }, { -0.14, 0.54 } },
	{ { -0.2, -1.1 }, { -0.56, -0.6 }, { -0.6, -0.04 }, { -0.42, 0.46 }, { -0.2, -1.1 }, { -0.5, -0.58 }, { -0.46, -0.02 }, { -0.1, 0.28 } },
	{ { 0, -1.08 }, { 0.02, -0.72 }, { 0, -0.26 }, { -0.02, 0.2 }, { 0, -1.08 }, { 0, -0.7 }, { 0, -0.24 }, { 0, 0.06 } },
}
-- a hole that swallows stones, and the claw that closes round it
local function claw(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 4.6) % 1
	local shut = if x < 0.5 then smooth(x / 0.5) * 0.3 elseif x < 0.57 then lerp(0.3, 1, (x - 0.5) / 0.07) elseif x < 0.76 then 1 else 1 - smooth((x - 0.76) / 0.24)
	local out = math.clamp((x - 0.57) / 0.26, 0, 1)
	-- left: light goes round it and does not come back
	local size = (0.8 + 0.2 * x) * k * (if x > 0.57 and x < 0.8 then math.max(0.16, 1 - 9 * (x - 0.57)) elseif x >= 0.8 then lerp(0.16, 0.8, smooth((x - 0.8) / 0.2)) else 1)
	for ring = 0, 2 do
		local radius = size * (0.74 + ring * 0.34)
		l:arc(0, 0, radius, t * (170 - ring * 45) + ring * 120, t * (170 - ring * 45) + ring * 120 + 270 - ring * 40, if l.low then 6 else 10, 0.15 - ring * 0.04, if ring == 2 then SOFT else LINE, k, 1, 0.012 + ring * 0.004, if ring < 2 then "neon" else "smooth")
	end
	l:oval(0, 0, size * 1.26, size * 1.26, 0, INK, 1, 0.034)
	for i = 1, if l.low then 5 else 8 do
		local f = (t * 0.36 + i * 0.125) % 1
		local far = if out > 0 and out < 1 then 0.2 + 1.5 * Ease.outCubic(out) * (0.6 + 0.4 * rand(i)) else 1.5 * (1 - f * f) + 0.2
		local a = i * 2.4 + f * 5
		if out < 1 then
			stone(l, math.cos(a) * far * 0.78, math.sin(a) * far * 1.05, (0.22 + 0.08 * rand(i * 3)) * (if out > 0 then 1 else 1 - 0.8 * f) * k, math.deg(a) * 2)
		end
	end
	-- right: a hand comes up from the foot of the page. What it holds weighs more than the house you live in
	local cy = 0.18 + 0.05 * math.sin(t * 3) * (1 - shut)
	weight(r, 0, cy, 0.86 * k * (1 - 0.24 * shut), t * 0.7, 0.4 + shut)
	for i, f in FINGERS do
		for way = -1, if i == 3 then -1 else 1, 2 do
			local function joint(n: number): (number, number)
				local open, tight = f[n], f[n + 4]
				return -way * lerp(open[1], tight[1], shut), lerp(open[2], tight[2], shut)
			end
			local x1, y1 = joint(1)
			local x2, y2 = joint(2)
			local x3, y3 = joint(3)
			local x4, y4 = joint(4)
			local up = 0.08 + 0.03 * i
			Dark.limb(r, { { x1, y1 }, { x2, y2 }, { x3, y3 } }, 0.3 - 0.02 * i, k, up, 0.11)
			local a = math.deg(math.atan2(y4 - y3, x4 - x3))
			local long = math.sqrt((x4 - x3) ^ 2 + (y4 - y3) ^ 2)
			r:petal(x3, y3 - 0.04, long * 0.9 * k, 0.24, a, LINE, 1, up + 0.03, "neon")
			r:petal(lerp(x3, x4, 0.4), lerp(y3, y4, 0.4), long * 0.74 * k, 0.13, a, LINE, 1, up + 0.03, "neon")
		end
	end
	Dark.blot(r, 0, -1.28, 1.06, 0.56, 0, 0.2)
	if out > 0 and out < 1 then
		-- it has closed
		local w = Ease.outCubic(out)
		for i = 0, 8 do
			local a = math.rad(i * 40 + 12)
			local from, to = 0.5 + 0.7 * w, 0.74 + 1.0 * w
			r:line(math.cos(a) * from * 0.9, cy + math.sin(a) * from, math.cos(a) * to * 0.9, cy + math.sin(a) * to, 0.15 * (1 - out), if i % 2 == 0 then RED else LINE, 1, 0.15, "neon")
		end
	end
end

-- what it earns, seen from the page side: cracks that eat in from the corners
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	p:trace({ { x + out * 0.04, y - up * 0.5 }, { x - out * 0.1, y - up * 0.34 }, { x - out * 0.04, y - up * 0.18 }, { x - out * 0.24, y - up * 0.04 }, { x - out * 0.5, y + up * 0.03 } }, 0.055, LINE, 1, 1, 0.05, "neon")
	if rank >= 2 then
		p:trace({ { x - out * 0.04, y - up * 0.18 }, { x - out * 0.3, y - up * 0.3 }, { x - out * 0.34, y - up * 0.5 } }, 0.05, RED, 1, 1, 0.06, "neon")
	end
	if rank >= 3 then
		p:trace({ { x - out * 0.24, y - up * 0.04 }, { x - out * 0.44, y - up * 0.2 }, { x - out * 0.66, y - up * 0.18 } }, 0.05, RED, 1, 1, 0.06, "neon")
	end
end
-- a stone with a white edge in the air
local function rock(d: any, cf: CFrame, w: number, a: number, glow: boolean?)
	d:box(cf, Vector3.new(w, w * 0.8, w * 0.9), SLATE, a, "smooth")
	if not d.low then
		d:box(cf * CFrame.Angles(0.5, 0.7, 0.4), Vector3.new(w * 0.86, w * 0.9, w * 0.7), Dark.COAL, a, "smooth")
		d:box(cf, Vector3.new(w * 1.14, w * 0.94, w * 0.1), if glow then RED else LINE, a, "neon")
	end
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	rock(d, at * CFrame.Angles(t * 0.9 + i, t * 1.3 + i * 2, 0.5), w * 0.62, a, i == 2)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local barred, lit, winged, awake = rank >= 1, rank >= 2, rank >= 3, rank >= 4
	s:palette(Dark.tones)
	s:grain({ slate = "slate", coal = "slate", steel = "metal", pale = "slate" })
	local b = Binding.new(s, { w = 1.76, thick = 0.56, pw = 1.36, ph = 2.04, lean = 16, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 5.5 })
	local edge, edge2 = Dark.edge, Dark.edge2
	local two: any = { d = 2, shadow = false }
	local metal: any = { mat = "metal" }

	b:both(function(p, side)
		local F = if side == 1 then "F" else "B"
		-- the glow under the stone, and the stone that broke
		p:plate(0.1, -1.12, 1.6, 1.12, 0.05, 0.05, "red", edge)
		local slabs = {
			{ { 0.0, 1.24 }, { 0.8, 1.36 }, { 0.66, 0.5 }, { 0.0, 0.64 } }, { { 0.86, 1.37 }, { 1.78, 1.14 }, { 1.7, 0.4 }, { 0.72, 0.48 } },
			{ { 0.0, 0.57 }, { 0.66, 0.43 }, { 0.92, -0.32 }, { 0.0, -0.44 } }, { { 0.73, 0.41 }, { 1.72, 0.33 }, { 1.86, -0.46 }, { 0.99, -0.31 } },
			{ { 0.0, -0.51 }, { 0.91, -0.39 }, { 0.72, -1.36 }, { 0.0, -1.22 } }, { { 0.98, -0.38 }, { 1.84, -0.53 }, { 1.62, -1.2 }, { 0.79, -1.37 } },
		}
		for i, q in slabs do
			p:poly(q, 0.13 + 0.03 * (i % 2), 0.16, if i % 2 == 0 then "coal" else "slate")
		end
		-- its outline is white, like everything that belongs to the ten
		for i, q in { { 0.0, 1.25, 0.8, 1.37 }, { 0.8, 1.37, 1.79, 1.15 }, { 1.79, 1.15, 1.71, 0.37 }, { 1.71, 0.37, 1.87, -0.49 }, { 1.87, -0.49, 1.63, -1.21 }, { 1.63, -1.21, 0.75, -1.38 }, { 0.75, -1.38, 0.0, -1.23 } } do
			p:bar(q[1], q[2], q[3], q[4], 0.055, 0.13, 0.09, "edge", edge)
		end
		-- the horn: ridge after ridge, round and back in
		p:vine({ { 0.34, 1.22, 0.16, 0.52 }, { 0.62, 1.82, 0.14, 0.46 }, { 1.24, 2.08, 0.06, 0.38 }, { 1.78, 1.74, -0.02, 0.28 }, { 1.74, 1.24, -0.1, 0.16 } }, 8, { "steel", "coal", "steel", "coal", "steel", "coal", "pale", "edge" }, { long = 1.7 })
		if barred then
			-- iron clamps hold what is left
			for i, y in { 0.86, -0.86 } do
				p:plate(0.5, y - 0.1, 1.86, y + 0.1, 0.27, 0.08, "steel", if i == 1 then metal else { mat = "metal", d = 2 })
				p:dome(0.68, y, 0.13, 0.31, 0.05, "edge", edge2)
				p:dome(1.66, y, 0.13, 0.31, 0.05, "edge", edge2)
			end
		end
		if lit then
			-- pieces of it that never quite came back
			for i, q in { { 2.2, 0.9, 0.44 }, { 2.4, 0.04, 0.54 }, { 2.14, -0.86, 0.4 } } do
				local name = "Bit" .. F .. i
				s:bone(name, p.bone, { side * q[1], q[2], 0.1 })
				local bit, w = Binding.pen(s, name, side), q[3]
				local m = if i == 2 then -1 else 1
				local rough = { { -0.44 * w, 0.24 * w * m }, { 0.1 * w, 0.52 * w * m }, { 0.5 * w, -0.06 * w * m }, { -0.12 * w, -0.5 * w * m } }
				if i ~= 2 then
					table.remove(rough, 2)
				end
				Dark.plate(bit, rough, 0, w * 0.5, if i == 2 then "slate" else "ash", nil, nil, 0.045)
			end
		end
		if winged then
			-- torn wings, folded behind the slabs: three fingers, and skin with a white hem
			local wing = "Wing" .. F
			s:bone(wing, p.bone, { side * 1.1, 0.5, 0.34 })
			local w = Binding.pen(s, wing, side)
			local tips = { { 0.5, 1.9 }, { 1.86, 1.66 }, { 2.56, 0.5 }, { 2.2, -0.86 } }
			for i = 1, 3 do
				local a, c = tips[i], tips[i + 1]
				-- the hem hangs in a bow from finger to finger
				local hem = { a }
				for j = 1, 2 do
					local f = j / 3
					hem[j + 1] = { lerp(a[1], c[1], f) * 0.84, lerp(a[2], c[2], f) * 0.84 }
				end
				hem[4] = c
				for j = 1, 3 do
					w:tri({ 0, 0 }, hem[j], hem[j + 1], 0.02, 0.05, "black", two)
					w:bar(hem[j][1], hem[j][2], hem[j + 1][1], hem[j + 1][2], 0.06, 0.02, 0.08, "edge", edge)
				end
			end
			for i, q in tips do
				w:rod(0, 0, q[1] * 1.03, q[2] * 1.03, 0.14 - 0.012 * i, 0.02, "steel", if i > 2 then two else nil)
			end
			Dark.blade(w, 0.02, 0.06, -0.14, 0.62, 0.22, 0.06, "ash", two)
		end
	end)

	-- ───── spine: a pillar, a crown, and the chain ─────
	s:box("Spine", { 0.6, 2.56, 0.42 }, { 0, 0, 0.14 }, "slate", nil)
	s:box("Spine", { 0.07, 2.3, 0.06 }, { 0, 0, 0.37 }, "red", edge)
	for i, y in { 1.16, 0.4, -0.4, -1.16 } do
		s:box("Spine", { 0.74, 0.16, 0.54 }, { 0, y, 0.14 }, "steel", { mat = "metal", d = if i == 1 or i == 4 then 1 else 2 })
	end
	s:bone("Crown", "Spine", { 0, 1.28, 0.1 })
	local top = Binding.pen(s, "Crown", 1)
	for i, q in if awake then { { 0, 0, 1.14, 0.42 }, { 0.26, 0.24, 0.94, 0.34 }, { -0.26, -0.24, 0.94, 0.34 }, { 0.46, 0.62, 0.62, 0.26 }, { -0.46, -0.62, 0.62, 0.26 } } else { { 0, 0, 0.66, 0.4 }, { 0.24, 0.3, 0.46, 0.28 }, { -0.24, -0.3, 0.46, 0.28 } } do
		Dark.blade(top, q[1] * 0.7, -0.08, q[1] + q[2] * 0.4, q[3], q[4], -0.02 * i, if i % 2 == 0 then "ash" else "slate", nil)
	end
	local chain = s:chain("Chain", "Spine", 4, { 0, -1.3, 0.1 }, { 0, -0.24, 0 })
	for i, bone in chain do
		s:ball(bone, { if i % 2 == 0 then 0.1 else 0.24, 0.34, if i % 2 == 0 then 0.24 else 0.1 }, { 0, -0.12, 0 }, "pale", { mat = "metal" })
		if i == 4 then
			-- the ball. It has cracks as well by now
			s:ball(bone, { 0.84, 0.84, 0.84 }, { 0, -0.6, 0 }, "coal", nil)
			local q = Binding.pen(s, bone, 1)
			q:arc(0, -0.6, 0.43, 0, 360, 12, 0.05, 0, 0.06, "edge", edge)
			for _, way in { -1, 1 } do
				for n, line in { CRACK, BRANCH } do
					local points = {}
					for j, m in line do
						local x, y = m[1] * 0.78, m[2] * 0.78
						points[j] = { x, y - 0.6, way * math.sqrt(math.max(0.01, 0.176 - x * x - y * y)), 0.075 }
					end
					s:curve(bone, points, if n == 1 then 9 else 4, "red", { mat = "neon", shadow = false, line = false, long = 1.5, d = if n == 1 and way < 0 then 1 else 2 })
				end
			end
		end
	end
	s:sway(chain, { stiff = 30, damp = 3, lift = 12, wind = 3 })

	-- ───── animation ─────
	-- a: how far the wings are spread, 0 as built, 1 wide. b: how far the loose pieces fly out
	local own: Dark.Own = {
		stands = { "Crown" },
		act = function(o, a, away)
			for i = 1, 2 do
				local F, side = if i == 1 then "F" else "B", if i == 1 then 1 else -1
				if winged then
					o["Wing" .. F] = { 0, side * 26 * a, side * 16 * a }
				end
				if lit then
					for j, q in { { 0.5, 0.4 }, { 0.7, 0.02 }, { 0.5, -0.4 } } do
						o["Bit" .. F .. j] = { 0, 0, away * 90 * side, x = side * q[1] * away, y = q[2] * away }
					end
				end
			end
		end,
		alive = {},
	}
	local alive = own.alive :: { { any } }
	for i = 1, 2 do
		local F, side = if i == 1 then "F" else "B", if i == 1 then 1 else -1
		if lit then
			for j = 1, 3 do
				table.insert(alive, { `Bit{F}{j}`, "y", 0.09, 3, j * 0.3 + i * 0.4 })
				table.insert(alive, { `Bit{F}{j}`, "rz", 14, 6, j * 0.2 })
			end
		end
		if winged then
			table.insert(alive, { "Wing" .. F, "ry", 7 * side, 3 })
			table.insert(alive, { "Wing" .. F, "rz", 4 * side, 3, 0.15 })
		end
	end
	Dark.films(b, own, {
		-- down, down, down, and up again with a jerk
		idle = {
			flutter = 1.6, waves = { { "Book", "ry", 2, 6, 0.1 } }, cues = { { 3.5, "chain" }, { 3.62, "snap" }, { 4.2, "chain" } }, turns = { { 0.9, 1, 0.8 }, { 2.4, 1, 0.8 }, { 4.7, 1, 0.8 } },
			{ 0, "o1 p11 y0 h0 a0 b0" }, { 1.2, "p12 y-.12 l1.5", "smooth" }, { 1.3, "p12 y-.1" }, { 2.4, "p14 y-.3 l-2", "smooth" }, { 2.5, "p14 y-.27" }, { 3.4, "o.94 p17 y-.52 l3 h.5 a-.3 b-.2", "smooth" },
			{ 3.56, "o1.1 p6 y.16 l-3 h1 a1 b.7", "back" }, { 3.8, "o1 p12 y.02 l2 h.4 a.3 b.2", "smooth" }, { 4.05, "p10 y.07 l-1 h.2" }, { 4.5, "o1 p11 y0 l0 h0 a0 b0", "smooth" }, { 6, "o1 p11 y0 l0 h0 a0 b0" },
		},
		-- shut it lies in the air like something that was dropped and stopped
		rest = { waves = { { "Book", "y", 0.04, 4.5 }, { "Book", "ry", 5, 4.5 } }, { 0, "o0 h0 a-.6 b-.3" }, { 2, "o0 y-.08 l2 h.3 a-.6 b-.3", "smooth" }, { 2.16, "o0 y.05 l-2 h.8 a-.2 b.2", "out" }, { 2.6, "o0 y0 l0 h.2 a-.6 b-.3", "smooth" }, { 4.5, "o0 h0 a-.6 b-.3" } },
		-- it does not appear, it lands. Then the ground lets go of it
		appear = {
			cues = { { 0.26, "slam" } },
			{ 0, "o0 y9 l24 h2 a-1 b0" }, { 0.26, "o0 y-.9 l0 h2.6 a-1 b0", "in" }, { 0.32, "o0 y-.95 l3 h2 r.12 a-1 b1.2" }, { 0.6, "o0 y-.8 l-2 h1.4 r.7 a-.8 b.9" }, { 0.84, "o0 y-.1 l0 h1.6 r1 a-.6 b.3", "smooth" },
			{ 1.02, "o1.26 y.14 p4 h2.4 r0 a1 b.6", "back" }, { 1.35, "o1 y0 p11 h0 a0 b0", "smooth" },
		},
		-- a hammer blow with the whole book
		basic = { { 0, "o1 p11 a0 b0" }, { 0.12, "o1.16 p-16 y.42 z.1 h.6 a.8 b0", "out" }, { 0.24, "o.8 p34 y-.3 z-.3 h1.5 r.05 a-.5 b.5", "in" }, { 0.42, "o1 p11 h0 r1 a0 b0", "smooth" } },
		-- a pebble. It drags half the street behind it
		skill1 = { { 0, "o1 p11 a0 b0" }, { 0.28, "o.72 p24 y-.34 z.4 h1.4 t1 a-.4 b-.4", "out" }, { 0.4, "o1.36 p-14 y.1 z-.4 h2.4 r.06 t1 a1 b1", "in" }, { 0.7, "o1.2 p2 z-.2 h1.6 r.72 t1 a.6 b.5" }, { 1, "o1 p11 h0 r1 a0 b0", "smooth" } },
		-- two slabs of air close over somebody
		skill2 = { { 0, "o1 p11 a0 b0" }, { 0.32, "o1.4 p6 y.46 h1.6 t2 a1 b.8", "out" }, { 0.45, "o.2 p10 y-.3 h2.8 r.34 t2 a-.8 b-.5", "in" }, { 0.8, "o.36 y-.34 l2 h2 r.72 t2 a-.6 b-.3" }, { 1.05, "o1.12 y.06 l0 h.8 r1 a.5 b.3", "back" }, { 1.4, "o1 p11 h0 a0 b0", "smooth" } },
		-- it gets heavier until the air gives way, everything is drawn in, there is one quiet moment, and then it lets go
		burst = {
			{ 0, "o1 p11 a0 b0" }, { 0.3, "o1.1 p16 y-.3 h.8 a-.3 b-.3", "smooth" }, { 0.6, "o.5 p12 y-.62 l3 h1.4 a-.8 b-.6", "in" }, { 0.86, "o.2 p6 y-.8 l-3 h2 a-1 b-.8" }, { 1.1, "o0 p0 y-.9 l2 h2.6 a-1 b-1", "smooth" }, { 1.3, "o0 y-.86 l0 h2.9 a-1 b-1" },
			{ 1.5, "o1.44 y.6 p-12 z-.3 h3.6 r.05 a1.3 b1.4", "back" }, { 1.95, "o1.28 y.42 p-4 h3 r.6 a1 b1" }, { 2.5, "o1 p11 h0 r1 a0 b0", "smooth" },
		},
		open = { { 0, "o1 p11 a0 b0" }, { 0.4, "o.24 y-.84 p10 h1.2 a-1 b-.8", "in" }, { 0.66, "o.3 y-.8 l3 h1.8 a-.9 b-.7" }, { 0.94, "o1.42 y.8 p-8 h3 r.1 a1.3 b1.2", "back" }, { 1.5, "o1.24 y.92 p-2 h2.8 r.8 a1 b.8", "smooth" }, { 2.5, "o1.32 y1 p-4 h3 r1 a1.2 b1", "smooth" } },
		close = { { 0, "o1 p11 a0 b0" }, { 0.2, "o1.14 y.14 p8 a.6 b.2", "out" }, { 0.34, "o0 y-.36 p0 h1.2 r.1 a-.8 b.6", "in" }, { 0.5, "o0 y-.42 l2 h.6 r.7 a-.7 b.2" }, { 0.7, "o0 y0 a-.6 b-.3", "smooth" } },
	})

	-- ───── aura: rubble that goes round, and air that falls straight down ─────
	s:aura(function(d, t, c)
		local heat, ring, throw = Binding.drive(c)
		Ink.show(b, d, t, c, { ruled, scales, claw }, { rank = rank, corner = corner, sign = sign, hot = heat, shine = Dark.SHINE })
		local power = c.power
		local spine = c.bone("Spine")
		local hot = math.min(heat, 3)
		local mid = spine * CFrame.new(0, 0, -0.2)
		-- the rubble. When it is angry it comes in close and fast, when it strikes it flies out
		local n = if d.low then 3 else 5 + rank
		for i = 1, n do
			local own2 = rand(i * 7.3)
			local a = t * (0.5 + 0.16 * own2) * (1 + 0.5 * hot) + i / n * 2 * math.pi
			local r = (2.5 + 0.5 * own2) * (1 - 0.16 * hot) + (if ring > 0.02 and ring < 0.98 and throw < 0.5 then 2.4 * Ease.outCubic(ring) else 0)
			local at = mid * CFrame.new(math.cos(a) * r, math.sin(a) * r * 0.46 + (own2 - 0.5) * 1.4, math.sin(a) * r * 0.62)
			rock(d, at * CFrame.Angles(t * (0.7 + own2) + i, t * 0.9 + i * 2, i), 0.2 + 0.16 * own2, power, i % 4 == 0)
		end
		-- the air under it is heavy: short lines, straight down
		if not d.low then
			for i = 1, 5 do
				local x = (t * (0.9 + 0.5 * hot) + i * 0.2 + rand(i)) % 1
				local at = spine * CFrame.new((rand(i * 3.7) - 0.5) * 3.2, -1.1 - 1.5 * x * x, (rand(i * 5.1) - 0.5) * 0.9)
				d:box(at, Vector3.new(0.035, 0.3 + 0.5 * x, 0.035), Dark.SOFT, math.sin(x * math.pi) * 0.8 * power, "smooth")
			end
		end
		if throw > 0.6 and throw < 1.4 and ring > 0.02 and ring < 0.98 then
			-- the pebble, and what it takes along
			local out = Ease.outQuad(ring)
			local at = spine * CFrame.new(0, 0.1, -0.8 - out * 5.6)
			local w = 0.34 + 0.5 * out
			d:ball(at, w, INK, power, "smooth")
			d:ring(at * CFrame.Angles(math.pi / 2, 0, 0), w * 0.72, 0.09, LINE, power)
			d:ring(at * CFrame.Angles(math.pi / 2 + 0.6, 0, t * 6), w * 1.2, 0.05, LINE, power, 230)
			for i = 1, if d.low then 3 else 7 do
				local f = i / 8
				local a = t * 9 + i * 1.7
				rock(d, spine * CFrame.new(math.cos(a) * 0.55 * f, 0.1 + math.sin(a) * 0.55 * f, -0.8 - out * 5.6 * (1 - f * 0.72)) * CFrame.Angles(a, a * 0.7, 0), 0.26 - 0.02 * i, power)
			end
		elseif throw > 1.6 and throw < 2.4 and ring > 0.02 and ring < 0.98 then
			-- rings fall into a point, then the ceiling meets the floor
			local at = spine * CFrame.new(0, 0.1, -4.2)
			local shut = Ease.inCubic(math.clamp((ring - 0.3) / 0.22, 0, 1))
			local fade = 1 - math.clamp((ring - 0.72) / 0.26, 0, 1)
			for i = 0, 2 do
				local f = (ring * 2.6 + i / 3) % 1
				d:ring(at * CFrame.Angles(math.pi / 2, 0, 0), 2.4 * (1 - f) + 0.2, 0.09 * f + 0.02, LINE, f * fade * power)
			end
			d:ball(at, 0.6 * (1 - 0.5 * shut), INK, fade * power, "smooth")
			for side = -1, 1, 2 do
				local cf = at * CFrame.new(0, side * lerp(1.7, 0.34, shut), 0)
				d:box(cf, Vector3.new(2.7, 0.42, 1.5), SLATE, fade * power, "smooth")
				d:box(cf * CFrame.new(0, side * -0.1, 0), Vector3.new(2.82, 0.07, 1.62), LINE, fade * power, "neon") -- a rim, not a face
			end
		end
		if heat > 1.9 and throw < 0.5 then
			-- the hole over it. Light goes round it and does not come back
			local k = Ease.outCubic(math.clamp((heat - 1.9) / 1.1, 0, 1))
			local at = spine * CFrame.new(0, 2.7, 0.7)
			local flat = at * CFrame.Angles(math.pi / 2, 0, 0)
			d:ball(at, 1.5 * k, INK, power, "smooth")
			d:ring(flat, 0.86 * k, 0.12, LINE, power)
			for i = 1, 3 do
				d:ring(at * CFrame.Angles(math.pi / 2 - 1.1, 0, 0) * CFrame.Angles(0, t * (5 - i) + i * 2, 0), (1.0 + 0.32 * i) * k, 0.1 - 0.02 * i, if i == 2 then RED else LINE, power, 260)
			end
			for i = 1, if d.low then 3 else 8 do
				local f = (t * 0.9 + i / 8) % 1
				local a = i * 2.1 + f * 3
				rock(d, spine * CFrame.new(math.cos(a) * 3.2 * (1 - f), lerp(-0.8, 2.7, f), math.sin(a) * 1.6 * (1 - f)) * CFrame.Angles(a * 2, a, 0), 0.34 * (1 - f) + 0.05, power, i % 3 == 0)
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), if throw > 0.5 then 0 else ring, 2.8 + hot * 0.4, Dark.SOFT, LINE)
		Binding.glow(d, c, LINE, heat * 0.7 + 0.1, power)
	end)
end
