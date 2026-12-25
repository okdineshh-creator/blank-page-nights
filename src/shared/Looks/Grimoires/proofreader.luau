--!strict
-- Proofreader: the book of Proofglare. It finished reading you first. Opened, its two covers are one enormous eye with lashes, and
-- behind it a fan of smaller ones stands on stalks, all of them looking the same way. The third eye on the spine is mostly shut.
-- Habit: it looks left, looks right, looks at you. The third one opens a little. Then all of it blinks. Only the irises are red.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Dark = require(script.Parent.Shared.Dark)
local Ease = Kit.Ease
local rand, lerp, smooth = Ease.rand, Ease.lerp, Ease.smooth
local INK, SOFT, PALE, LINE, RED, BLOOD = Dark.INK, Dark.SOFT, Dark.PALE, Dark.LINE, Dark.RED, Dark.BLOOD

-- ───── what the pages show ─────
-- an eye. w: half its width. open: 0 shut, 1 as usual. lx, ly: where it looks, -1 to 1. wide: the pupil, 1 a slit
local function eye(p: Ink.Pen, x: number, y: number, w: number, open: number, lx: number, ly: number, lift: number, pupil: number?, lashes: number?)
	local h = w * 0.6 * open
	local n = if p.low then 4 else 6
	local line = 0.05 + w * 0.05
	local up, down = {}, {}
	for i = 0, n do
		local u = i / n * 2 - 1
		local v = 1 - math.abs(u) ^ 1.7
		up[i + 1] = { x + u * w, y + h * v - (1 - open) * w * 0.16 * v }
		down[i + 1] = { x + u * w, y - (h + (1 - open) * w * 0.16) * v }
	end
	if open > 0.12 then
		p:oval(x, y, w * 1.6, h * 1.62, 0, PALE, 1, lift, "smooth")
		local d = w * 0.68
		local ix, iy = x + lx * w * 0.42, y + ly * h * 0.34
		p:oval(ix, iy, d, math.min(d, h * 1.72), 0, RED, 1, lift + 0.014, "neon")
		p:oval(ix, iy, d * 0.24 * (pupil or 1), math.min(d * 0.86, h * 1.5), 0, INK, 1, lift + 0.028)
		if not p.low then
			p:oval(ix + d * 0.2, iy + math.min(d, h * 1.6) * 0.24, d * 0.16, math.min(d * 0.16, h * 0.4), 0, LINE, 1, lift + 0.04, "neon")
		end
		p:trace(down, line * 0.8, LINE, 1, 1, lift + 0.03, "neon")
	else
		up = down
	end
	p:trace(up, line * 1.3, LINE, 1, 1, lift + 0.034, "neon")
	local many = if p.low then 0 else lashes or 5
	for i = 1, many do
		local u = (i - (many + 1) / 2) / (many + 1) * 1.9
		local v = 1 - math.abs(u) ^ 1.7
		local dir = if open > 0.12 then 1 else -1
		local ay = if dir > 0 then y + h * v else y - w * 0.16 * v
		p:line(x + u * w, ay, x + u * w * 1.26, ay + dir * w * 0.26, line * 0.9, LINE, 1, lift + 0.03, "neon")
	end
end
-- the small ones
local function wink(p: Ink.Pen, x: number, y: number, w: number, open: number, lx: number, ly: number)
	if open < 0.1 then
		p:line(x - w, y, x + w, y, 0.05, SOFT, 1, 0.02, "smooth")
		return
	end
	p:oval(x, y, w * 2, w * 1.06 * open, 0, LINE, 1, 0.02, "neon")
	local d = w * 0.84
	p:oval(x + lx * w * 0.46, y + ly * w * 0.12, d, math.min(d, w * 0.98 * open), 0, RED, 1, 0.034, "neon")
	p:oval(x + lx * w * 0.46, y + ly * w * 0.12, d * 0.3, math.min(d * 0.8, w * 0.8 * open), 0, INK, 1, 0.048)
end
local function man(p: Ink.Pen, x: number, y: number, run: number, face: number, fear: number)
	local s = math.sin(run)
	local function limb(x0: number, y0: number, x1: number, y1: number)
		p:line(x + x0 * face, y + y0, x + x1 * face, y + y1, 0.085, LINE, 1, 0.07, "neon")
	end
	limb(0.02, 0.24, 0, 0.44)
	limb(0.02, 0.24, 0.16 * s, 0.02)
	limb(0.02, 0.24, -0.16 * s, 0.02)
	if not p.low then
		limb(0, 0.42, -0.15 * s, 0.26 + 0.3 * fear)
		limb(0, 0.42, 0.15 * s, 0.26 + 0.3 * fear)
	end
	p:oval(x + 0.02 * face, y + 0.56, 0.2, 0.2, 0, LINE, 1, 0.074, "neon")
end

-- somebody would like to get to the other page. He may only move while it looks away
local function caught(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 8.6) % 1
	local STOPS = { { 0, -2.0, 0 }, { 0.12, -1.2, 1 }, { 0.22, -1.2, 0 }, { 0.38, 0.5, 1 }, { 0.48, 0.5, 0 }, { 0.6, 1.62, 1 }, { 0.74, 1.62, 2 }, { 1, 1.62, 0 } }
	local at, seen, moving = -2.0, 0, false
	for i = 1, #STOPS - 1 do
		local a, b = STOPS[i], STOPS[i + 1]
		if x >= a[1] and x < b[1] then
			at = lerp(a[2], b[2], (x - a[1]) / (b[1] - a[1]))
			seen, moving = a[3], a[2] ~= b[2]
		end
	end
	local gone = x > 0.7
	for n, p in { l, r } do
		local mid = if n == 1 then -1.15 else 1.15
		p:line(-1.12, -1.12, 1.12, -1.12, 0.06, SOFT, k, 0.012, "smooth")
		local lx, ly, open, pupil = 0, 0, 1, 1
		if seen == 0 then
			lx, ly = (if at < 0 then 0.8 else -0.8) * (if x < 0.12 then -1 else 1) + 0.1 * math.sin(t * 2), 0.7
			open = 0.86
		elseif not gone then
			lx, ly = math.clamp((at - mid) / 1.5, -1, 1), -0.9
			open = if x > 0.6 then 1.24 else 1
			pupil = if x > 0.6 then 0.7 else 1
		else
			-- he is not there any more. Nobody has seen anything
			local since = (x - 0.7) / 0.3
			open = if since < 0.12 then 0 elseif since < 0.6 then 0.62 else 0.86
			lx, pupil = 0, 2
		end
		eye(p, 0, 0.24, 0.98 * k, open, lx, ly, 0.02, pupil)
		local px = at - mid
		if math.abs(px) < 1.06 then
			if not gone then
				man(p, px + (if seen > 0 and x > 0.6 then 0.03 * math.sin(t * 46) else 0), -1.08, if moving then t * 13 else 1.2, 1, if x > 0.6 then 1 else 0)
			else
				local f = math.clamp((x - 0.7) / 0.16, 0, 1)
				for i = 0, if f < 1 then 5 else -1 do
					local a = i * 1.05
					p:oval(px + math.cos(a) * 0.42 * f, -0.8 + math.sin(a) * 0.4 * f, 0.13 * (1 - f), 0.13 * (1 - f), 0, LINE, 1, 0.07, "neon")
				end
			end
		end
	end
end

-- it reads. What it has read is gone. On the right you see how it looks from close by
local function dashes(p: Ink.Pen, y: number, seed: number, from: number, upto: number)
	local x, i = -0.92, 0
	while x < 0.86 do
		i += 1
		local to = math.min(x + 0.22 + 0.36 * rand(seed * 12.9 + i * 7.2), 0.92)
		local a, b = math.max(x, from), math.min(to, upto)
		if b - a > 0.05 then
			p:line(a, y, b, y, 0.105, LINE, 1, 0.016, "neon")
		end
		x = to + 0.15
	end
end
local function proof(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local rows = if l.low then 4 else 6
	local x = (t / 9) % 1
	local u = math.clamp(x / 0.78, 0, 1) * rows
	local row = math.min(math.floor(u), rows - 1)
	local f = math.clamp((u - row) * 1.18, 0, 1)
	-- small jumps, as eyes do
	local jump = math.floor(f * 6) / 6 + smooth(math.clamp((f * 6 % 1) * 3 - 2, 0, 1)) / 6
	local at = lerp(-0.96, 0.96, jump)
	local gap = 2.2 / rows
	local back = math.clamp((x - 0.86) / 0.12, 0, 1)
	for i = 0, rows - 1 do
		local y = 1.02 - i * gap
		if x > 0.86 then
			dashes(l, y, i + 2, -1, lerp(-1, 1, math.clamp(back * 1.6 - i * 0.1, 0, 1)))
		elseif i > row or (i == row and x < 0.78) then
			dashes(l, y, i + 2, if i == row then at + 0.2 else -1, 1)
		end
	end
	if x < 0.8 then
		eye(l, at * 0.82, 1.02 - row * gap, 0.4 * k, 1, 0.5, 0, 0.05, 1, 3)
	end
	local lx = if x < 0.78 then lerp(-0.4, 0.4, jump) else 0
	local open = if x > 0.8 and x < 0.83 then 0.1 else 1
	local ix = lx * 0.62
	r:oval(0, 0, 2.2, 1.9 * open, 0, PALE, 1, 0.012, "smooth")
	r:oval(ix, 0, 1.72, 1.72 * open, 0, BLOOD, 1, 0.026)
	if open > 0.5 then
		r:arc(ix, 0, 0.78, 0, 360, if r.low then 10 else 16, 0.11, RED, 1, 1, 0.04, "neon")
		for i = 0, if r.low then 5 else 11 do
			local a = math.rad(i * (if r.low then 60 else 30) + 8)
			r:line(ix + math.cos(a) * 0.44, math.sin(a) * 0.5, ix + math.cos(a) * 0.68, math.sin(a) * 0.68, 0.06, RED, 1, 0.038, "neon")
		end
		r:oval(ix, 0, 0.56, 1.24, 0, INK, 1, 0.05)
		-- the words, on their way in
		if x < 0.78 then
			for i = 0, if r.low then 1 else 3 do
				local y = 0.42 - i * 0.28
				local go = (t * 1.3 + i * 0.37) % 1
				local w = 0.24 * math.sin(go * math.pi)
				if w > 0.05 then
					r:line(ix + 0.18 - 0.36 * go - w / 2, y, ix + 0.18 - 0.36 * go + w / 2, y, 0.075, LINE, 1, 0.062, "neon")
				end
			end
		else
			r:oval(ix + 0.05, 0.3, 0.2, 0.2, 0, LINE, 1, 0.062, "neon")
		end
	end
	local lid = 1.02 * open
	for side = -1, 1, 2 do
		local pts = {}
		for i = 0, 6 do
			local v = i / 3 - 1
			pts[i + 1] = { v * 1.14, side * lid * (1 - math.abs(v) ^ 2.2) }
		end
		r:trace(pts, 0.12, LINE, 1, 1, 0.07, "neon")
	end
end

-- a light wanders through the dark. It is not alone there
local SPOTS = { { -0.7, 0.86, 0.3 }, { 0.36, 0.66, 0.42 }, { -0.44, 0.1, 0.38 }, { 0.72, -0.08, 0.26 }, { 0.08, -0.52, 0.34 }, { -0.76, -0.74, 0.24 }, { 0.66, -0.88, 0.3 }, { 0.84, 1.1, 0.2 } }
local function crowd(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 7.6) % 1
	local gx, gy = 1.9 * math.sin(t * 0.9), 0.86 * math.sin(t * 1.7 + 0.6)
	local stare = x > 0.78 and x < 0.95
	for n, p in { l, r } do
		local mid = if n == 1 then -1.15 else 1.15
		for i, q in SPOTS do
			if i <= (if p.low then 5 else 8) then
				local sx = if n == 1 then q[1] else -q[1]
				local open = math.clamp((x - 0.03 - rand(i * 3 + n * 5) * 0.4) / 0.03, 0, 1)
				if x > 0.72 and x < 0.78 or x > 0.95 then
					open = 0
				elseif not stare and (t * 0.6 + i * 0.27 + n * 0.4) % 1 < 0.05 then
					open = 0
				end
				local dx, dy = gx - mid - sx, gy - q[2]
				local d = math.max(0.7, math.sqrt(dx * dx + dy * dy))
				wink(p, sx, q[2], q[3] * k * (if stare then 1.22 else 1), open, if stare then 0 else dx / d, if stare then 0 else dy / d)
			end
		end
		local px = gx - mid
		if math.abs(px) < 1.05 and x < 0.74 then
			p:oval(px, gy, 0.3, 0.3, 0, SOFT, 0.5, 0.07, "neon")
			p:oval(px, gy, 0.15, 0.15, 0, LINE, 1, 0.08, "neon")
		end
	end
end

-- what it earns, seen from the page side: lashes, and at last an eye in every corner
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	local n = math.min(rank, 3) + 1
	local px, py = x + out * 0.22, y + up * 0.24
	for i = 0, n - 1 do
		local a = math.rad(if n == 1 then 45 else 8 + 74 * i / (n - 1))
		local c, s = math.cos(a), math.sin(a)
		p:line(px - out * c * 0.2, py - up * s * 0.2, px - out * c * 0.52, py - up * s * 0.52, 0.065, LINE, 1, 0.05, "neon")
	end
	if rank >= 4 then
		p:oval(px - out * 0.1, py - up * 0.1, 0.26, 0.26, 0, LINE, 1, 0.056, "neon")
		p:oval(px - out * 0.12, py - up * 0.12, 0.15, 0.15, 0, RED, 1, 0.07, "neon")
	end
end
-- an eye in the air. It can be seen from both sides, and it sees both
local function gaze(d: any, at: CFrame, w: number, open: number, lx: number, ly: number, a: number)
	if w * open < 0.03 then
		return
	end
	local h = w * 0.54 * open
	d:ball(at, Vector3.new(w + 0.1 + w * 0.1, h + 0.1 + w * 0.06, 0.03), INK, a, "smooth")
	d:ball(at, Vector3.new(w, h, 0.07), LINE, a, "neon")
	local i = w * 0.42
	local eyeAt = at * CFrame.new(lx * w * 0.2, ly * h * 0.18, 0)
	d:ball(eyeAt, Vector3.new(i, math.min(i, h * 0.96), 0.12), RED, a, "neon")
	d:ball(eyeAt, Vector3.new(i * 0.3, math.min(i * 0.84, h * 0.84), 0.17), INK, a, "smooth")
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	gaze(d, at, w * 1.05, if (t * 0.5 + i * 0.31) % 1 < 0.08 then 0.12 else 1, math.sin(t * 0.8 + i), 0, a)
end
-- two lids as wide as the book, with lashes. open: 0 they meet
local function lids(d: any, at: CFrame, wide: number, high: number, open: number, a: number)
	local p0, p1 = at * Vector3.new(-wide, 0, 0), at * Vector3.new(wide, 0, 0)
	for side = -1, 1, 2 do
		local y = high * open * side * 1.33 - (1 - open) * high * 0.18
		local b0, b1 = at * Vector3.new(-wide * 0.5, y, 0), at * Vector3.new(wide * 0.5, y, 0)
		d:lick(p0, b0, b1, p1, 0.3, 0.3, { INK, INK }, { 1, 1 }, a, "ink")
		d:lick(p0, b0, b1, p1, 0.09, 0.09, { LINE, LINE }, { 1, 1 }, a, "hard")
		if side > 0 or open < 0.1 then
			for i = 1, if d.low then 3 else 7 do
				local u = i / (if d.low then 4 else 8) * 2 - 1
				local v = 0.75 * (1 - u * u)
				local foot = at * Vector3.new(u * wide * 0.95, y * v, 0)
				d:beam(foot, foot + at:VectorToWorldSpace(Vector3.new(u * 0.7, 0.8 * (if open < 0.1 then -1 else 1), 0)), 0.1, LINE, a, "neon")
			end
		end
	end
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local grown, bound, robed, awake = rank >= 1, rank >= 2, rank >= 3, rank >= 4
	s:palette(Dark.tones)
	s:grain({ black = "smooth", coal = "cloth", slate = "cloth" })
	local b = Binding.new(s, { w = 1.44, thick = 0.5, pw = 1.32, ph = 1.96, lean = 15, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 4.4 })
	local edge, edge2 = Dark.edge, Dark.edge2
	local flat: any = { shadow = false }
	local two: any = { d = 2, shadow = false }
	local glow: any = { mat = "neon", shadow = false, line = false }

	b:both(function(p, side)
		local L = if side == 1 then "F" else "B"
		-- the open book is one eye. Each cover is half of it
		Dark.plate(p, { { 0.03, -1.32 }, { 0.03, 1.36 }, { 0.92, 1.28 }, { 1.72, 0.86 }, { 2.52, 0.06 }, { 1.74, -0.76 }, { 0.92, -1.2 } }, 0.12, 0.14, "black", nil, { [1] = true }, 0.08)
		p:bar(0.96, 1.08, 1.62, 0.72, 0.05, 0.05, 0.03, "pale", two)
		p:bar(1.62, 0.72, 2.2, 0.1, 0.05, 0.05, 0.03, "pale", two)
		p:bar(2.2, 0.1, 1.62, -0.58, 0.05, 0.05, 0.03, "pale", two)
		-- lashes on two bones, so that it can blink
		local high, low = "Lid" .. L, "Low" .. L
		s:bone(high, p.bone, { 0, 0, 0.2 })
		s:bone(low, p.bone, { 0, 0, 0.2 })
		local h, w = Binding.pen(s, high, side), Binding.pen(s, low, side)
		for i, q in { { 0.36, 1.2, 0.42, 2.0 }, { 0.86, 1.14, 1.14, 1.98 }, { 1.3, 0.96, 1.84, 1.72 }, { 1.72, 0.7, 2.46, 1.28 }, { 2.1, 0.34, 2.94, 0.66 } } do
			h:spike(q[1], q[2], q[3], q[4], 0.2, 0, "white", if i % 2 == 0 then flat else nil, 0.1)
		end
		for i, q in { { 0.62, -1.14, 0.76, -1.74 }, { 1.14, -0.98, 1.5, -1.56 }, { 1.66, -0.68, 2.14, -1.12 } } do
			w:spike(q[1], q[2], q[3], q[4], 0.16, 0, "pale", if i == 2 then flat else two, 0.08)
		end
		-- outside: an open one with rays, and a shut one below it
		p:oval(0.36, 0.2, 1.72, 0.2, 0.84, 0.22, 0.05, "edge", edge)
		p:oval(0.42, 0.2, 1.66, 0.2, 0.7, 0.24, 0.07, "pale", flat)
		p:disc(1.04, 0.2, 0.56, 0.28, 0.06, "red", glow)
		p:oval(1.04, -0.04, 1.04, 0.44, 0.15, 0.31, 0.08, "black", flat)
		for i = 0, 5 do
			local a = math.rad(i * 60 + 30)
			p:bar(1.04 + math.cos(a) * 0.72, 0.2 + math.sin(a) * 0.56, 1.04 + math.cos(a) * 0.92, 0.2 + math.sin(a) * 0.74, 0.06, 0.2, 0.04, "edge", edge2)
		end
		if bound then
			-- ribbons that do not mark a page
			b:ribbon("Tie" .. L, { side * 1.1, -1.12, 0.2 }, 4, 0.34, 0.26, "white", { bone = p.bone, stiff = 26, wind = 14 })
		end
		if robed then
			-- the hem of its robe, with an eye on it
			local hem = "Hem" .. L
			s:bone(hem, p.bone, { side * 1.2, -0.9, 0.34 })
			local q = Binding.pen(s, hem, side)
			Dark.plate(q, { { -0.5, 0.1 }, { 0.52, 0.24 }, { 1.1, -0.86 }, { 0.74, -1.9 }, { 0.12, -1.5 } }, 0, 0.1, "black", nil, { [1] = true, [5] = true }, 0.07)
			q:oval(0.3, -1.06, 0.84, -1.06, 0.3, 0, 0.16, "edge", edge)
			q:disc(0.57, -1.06, 0.22, 0, 0.2, "red", glow)
			q:oval(0.57, -1.15, 0.57, -0.97, 0.07, 0, 0.24, "black", flat)
			for i = -1, 1 do
				q:bar(0.57 + i * 0.16, -0.88, 0.57 + i * 0.22, -0.74, 0.05, 0, 0.12, "edge", edge2)
			end
		end
	end)

	-- ───── spine, and the fan of eyes that stands behind it ─────
	s:box("Spine", { 0.5, 2.5, 0.34 }, { 0, 0.02, 0.12 }, "coal")
	s:box("Spine", { 0.3, 2.3, 0.36 }, { 0, 0.02, 0.14 }, "slate", two)
	s:bone("Fan", "Spine", { 0, 0.2, 0.66 })
	s:bone("Look", "Fan", { 0, 0, 0 })
	local outer = if robed then { 76, 53, 30, 7, -17 } elseif grown then { 68, 40, 12 } else { 58, 22 }
	local function stalk(side: number, deg: number, far: number, size: number, small: boolean)
		local a = math.rad(deg)
		local x, y = side * math.cos(a) * 3.0 * far, 0.1 + math.sin(a) * 2.5 * far
		local tilt = side * (deg - 40) * 0.24
		local z = if small then -0.1 else 0
		local fan, look = Binding.pen(s, "Fan", 1), Binding.pen(s, "Look", 1)
		if not small then
			fan:rod(x * 0.34, y * 0.4, x * 0.9, y * 0.9, 0.09, z + 0.06, "slate", two)
		end
		local c, n = math.cos(math.rad(tilt)) * size / 2, math.sin(math.rad(tilt)) * size / 2
		fan:oval(x - c * 1.34, y - n * 1.34, x + c * 1.34, y + n * 1.34, size * 0.98, z, 0.06, "edge", edge)
		fan:oval(x - c * 1.2, y - n * 1.2, x + c * 1.2, y + n * 1.2, size * 0.82, z, 0.12, "black", flat)
		fan:oval(x - c, y - n, x + c, y + n, size * 0.5, z, 0.18, "white", flat)
		look:disc(x, y, size * 0.4, z, 0.21, "red", glow)
		if not small then
			look:oval(x, y - size * 0.17, x, y + size * 0.17, size * 0.13, z, 0.25, "black", flat)
		end
	end
	for side = -1, 1, 2 do
		for i, deg in outer do
			stalk(side, deg, 1, 0.8 - 0.04 * i, false)
		end
		if awake then
			stalk(side, 64, 1.2, 0.5, true)
			stalk(side, 41, 1.22, 0.46, true)
			stalk(side, 18, 1.2, 0.42, true)
		end
	end
	-- the third eye stands upright and keeps to itself
	s:bone("Third", "Spine", { 0, 1.86, 0.06 })
	s:ball("Third", { 0.86, 1.42, 0.1 }, { 0, 0, 0 }, "edge", edge)
	s:ball("Third", { 0.72, 1.26, 0.18 }, { 0, 0, 0 }, "black")
	s:ball("Third", { 0.5, 1.02, 0.24 }, { 0, 0, 0 }, "pale", flat)
	s:ball("Third", { 0.38, 0.52, 0.29 }, { 0, 0, 0 }, "red", glow)
	s:ball("Third", { 0.11, 0.44, 0.34 }, { 0, 0, 0 }, "black", flat)
	for side = -1, 1, 2 do
		local lid = if side == 1 then "ShutL" else "ShutR"
		s:bone(lid, "Third", { side * 0.13, 0, 0 })
		s:ball(lid, { 0.32, 1.12, 0.38 }, { 0, 0, 0 }, "slate", flat)
		s:ball(lid, { 0.05, 0.96, 0.42 }, { -side * 0.12, 0, 0 }, "edge", edge)
		for i = -1, 1 do
			Binding.pen(s, "Third", side):bar(0.46 - 0.05 * math.abs(i), i * 0.42, 0.72 - 0.04 * math.abs(i), i * 0.6, 0.06, 0, 0.06, "edge", if i == 0 then edge else edge2)
		end
	end

	-- ───── animation ─────
	-- a: which way the small ones look, 1 to the reader's left. b: the lids, 0 open, 1 shut. c: the third eye, 0 shut, 1 open
	local own: Dark.Own = {
		stands = { "Fan", "Third" },
		act = function(o, look, shut, third, _open)
			o.Look = { 0, 0, 0, x = look * 0.085, y = -0.03 * math.abs(look) }
			o.LidF, o.LidB = { 0, 0, 0, y = -shut * 0.72 }, { 0, 0, 0, y = -shut * 0.72 }
			o.LowF, o.LowB = { 0, 0, 0, y = shut * 0.44 }, { 0, 0, 0, y = shut * 0.44 }
			o.ShutL, o.ShutR = { 0, 0, 0, x = third * 0.27 }, { 0, 0, 0, x = -third * 0.27 }
		end,
		alive = { { "Fan", "rz", 2.4, 6 }, { "Fan", "y", 0.05, 3 } },
	}
	if robed then
		table.insert(own.alive :: any, { "HemF", "rz", 5, 3 })
		table.insert(own.alive :: any, { "HemB", "rz", -5, 3, 0.3 })
	end
	Dark.films(b, own, {
		idle = {
			flutter = 0.8, waves = { { "Book", "y", 0.05, 6 } },
			cues = { { 0.62, "tick" }, { 1.5, "tick" }, { 2.4, "tick" }, { 2.9, "open" }, { 3.9, "shut" }, { 4.1, "open" } }, turns = { { 0.2, 1, 0.7 }, { 4.8, 1, 0.8 } },
			{ 0, "o1 p11 q0 a0 b0 c0 h0" }, { 0.6, "o1 q0 a0 b0 c0" }, { 0.72, "o1 q-5 a1 b0 c0", "back" }, { 1.46, "o1 q-5 a1 b.1 c0" }, { 1.58, "o1 q5 a-1 b0 c0", "back" }, { 2.36, "o1 q5 a-1 b.1 c0" },
			{ 2.48, "o1 q0 a0 b-.1 c0", "back" }, { 2.84, "o1.02 p8 a0 b-.1 c.1 h.4" }, { 3.1, "o1.08 p5 a0 b-.2 c1 h1 r0 t5", "back" }, { 3.84, "o1.08 p5 a0 b-.2 c1 h.9 r.9 t5" },
			{ 3.94, "o.9 p12 a0 b1 c0 h.2", "in" }, { 4.04, "o.9 p12 a0 b1 c0 h.1" }, { 4.2, "o1.02 p11 a0 b-.06 c0 h0 r1", "back" }, { 6, "o1 p11 q0 a0 b0 c0 h0" },
		},
		-- even shut, one of them looks
		rest = { waves = { { "Book", "y", 0.05, 4.5 }, { "Book", "ry", 6, 4.5 } }, { 0, "o0 h0 a0 b1 c.3" }, { 1, "o0 a1 b1 c.3" }, { 1.9, "o0 a1 b1 c.3" }, { 2.1, "o0 a-1 b1 c.36" }, { 3.4, "o0 a-1 b1 c.36" }, { 3.6, "o0 a0 b1 c0" }, { 4.5, "o0 h0 a0 b1 c.3" } },
		appear = { cues = { { 0.24, "open" }, { 0.66, "open" } }, { 0, "o0 y0 h.4 r0 t9 a0 b1 c0" }, { 0.3, "o0 y0 h1 r.4 t9 a0 b1 c1", "back" }, { 0.64, "o0 y0 h2 r1 t9 a0 b1 c1" }, { 0.92, "o1.26 y.12 p4 h1.8 r.3 a0 b-.4 c1", "back" }, { 1.35, "o1 y0 p11 h0 r1 a0 b0 c0", "smooth" } },
		-- one look is enough
		basic = { { 0, "o1 p11 a0 b0 c0" }, { 0.14, "o.8 p15 z.14 a0 b.6 c.4 h1 r0 t4", "out" }, { 0.24, "o1.14 p0 z-.3 a0 b-.3 c1 h1.8 r.06 t4", "in" }, { 0.42, "o1 p11 z0 a0 b0 c0 h0 r1 t4", "smooth" } },
		-- the stare
		skill1 = { { 0, "o1 p11 a0 b0 c0" }, { 0.3, "o.62 p18 y.1 z.22 a0 b.9 c0 h1.3 r0 t1", "out" }, { 0.41, "o1.26 p-3 y.1 z-.34 a0 b-.4 c1 h2.3 r.05 t1", "in" }, { 0.76, "o1.2 p-1 z-.24 a0 b-.3 c1 h1.7 r.66 t1" }, { 1, "o1 p11 y0 z0 a0 b0 c0 h0 r1 t1", "smooth" } },
		-- ribbons that tie, with eyes along them
		skill2 = { { 0, "o1 p11 y0 a0 b0 c0" }, { 0.34, "o1.3 p20 y.26 a1 b0 c.4 h1.5 r0 t2", "out" }, { 0.45, "o.74 p-6 y0 z-.3 a-1 b.3 c1 h2.7 r.05 t2", "in" }, { 1.0, "o.86 p2 y0 z-.16 a0 b.1 c1 h2.2 r.7 t2", "smooth" }, { 1.4, "o1 p11 y0 z0 a0 b0 c0 h0 r1 t2", "smooth" } },
		-- every eye. Then the whole sky blinks
		burst = {
			{ 0, "o1 p11 a0 b0 c0" }, { 0.3, "o.86 p16 y-.1 a1 b.5 c0 h.8", "out" }, { 0.7, "o1 p10 y.2 a-1 b0 c.6 h1.6" }, { 1.1, "o1.1 p6 y.4 a0 b-.2 c1 h2.4" }, { 1.36, "o.1 p2 y.5 a0 b1 c1 h2.8", "in" },
			{ 1.5, "o1.44 y.6 p-8 z-.3 a0 b-.5 c1 h3.6 r.05", "back" }, { 1.9, "o1.36 y.6 p-6 a0 b-.4 c1 h3.4 r.42" }, { 2.04, "o.3 y.4 p4 a0 b1 c0 h3 r.58", "in" }, { 2.2, "o1.2 y.3 p2 a0 b-.4 c1 h2 r.8", "back" }, { 2.5, "o1 y0 z0 p11 a0 b0 c0 h0 r1", "smooth" },
		},
		open = { cues = { { 0.4, "shut" }, { 0.94, "open" } }, { 0, "o1 p11 a0 b0 c0" }, { 0.36, "o.3 y-.36 p15 a0 b1 c0 h.8", "in" }, { 0.78, "o.2 y-.32 a0 b1 c0 h1.7" }, { 0.94, "o1.4 y.9 p-8 a0 b-.5 c1 h3 r.1", "back" }, { 1.5, "o1.24 y1 p-2 a-1 b-.2 c1 h2.7 r.8", "smooth" }, { 2.5, "o1.32 y1.08 p-4 a0 b-.3 c1 h2.9 r1", "smooth" } },
		close = { cues = { { 0.3, "shut" } }, { 0, "o1 p11 a0 b0 c0" }, { 0.16, "o1.1 y.1 a0 b-.2 c0", "out" }, { 0.3, "o0 y-.06 p0 a0 b1 c0 h1", "in" }, { 0.7, "o0 a0 b1 c.3", "smooth" } },
	})

	-- ───── aura: it is polite. It only looks ─────
	s:aura(function(d, t, c)
		local heat, ring, throw = Binding.drive(c)
		Ink.show(b, d, t, c, { caught, crowd, proof }, { rank = rank, corner = corner, sign = sign, hot = heat, shine = Dark.SHINE })
		local power = c.power
		local spine = c.bone("Spine")
		local hot = math.min(heat, 3)
		-- eyes that open in the air, look about and are gone
		for i = 1, if d.low then 2 else 4 + rank // 2 do
			local life = 3 + rand(i * 3.3) * 1.6
			local turn = t / life + rand(i * 7.1)
			local f, seed = turn % 1, math.floor(turn) * 3.7 + i * 11
			local open = smooth(math.clamp(f * 9, 0, 1)) * smooth(math.clamp((1 - f) * 9, 0, 1))
			if f > 0.5 and f < 0.54 then
				open = 0.1
			end
			local a = rand(seed) * math.pi * 1.3 - 0.45
			local far = 3.4 + 0.9 * rand(seed + 2)
			gaze(d, spine * CFrame.new(math.cos(a) * far, 0.3 + math.sin(a) * (far - 0.4), 1 + rand(seed + 5)), 0.34 + 0.34 * rand(seed + 1), open, math.sin(t * 1.3 + i * 2), 0, power)
		end
		if throw > 8 then
			local go = Ease.outCubic(math.clamp((ring - 0.2) / 0.6, 0, 1))
			lids(d, spine * CFrame.new(0, 0.1, 0.8), 2.4 * math.min(1, ring * 5), 2, go, power * (1 - math.clamp((ring - 0.85) / 0.15, 0, 1)))
		elseif throw > 4.6 then
			if ring < 0.98 then
				local at = spine * CFrame.new(0, 1.86, 0.2) * CFrame.Angles(math.pi / 2, 0, 0)
				for i = 0, 2 do
					local f = (ring * 1.6 + i / 3) % 1
					d:ring(at, 0.6 + 2.2 * f, 0.07 * (1 - f), LINE, power * (1 - f) * math.min(1, (1 - ring) * 4))
				end
			end
		elseif throw > 3.6 then
			if ring < 0.97 then
				local go = Ease.outQuad(ring)
				local from, to = spine * Vector3.new(0, 1.86, -0.2), spine * Vector3.new(0, 0.3, -6.4)
				local tip = from:Lerp(to, math.min(1, go * 1.6))
				local w = 0.24 * (1 - ring)
				d:beam(from, tip, w, LINE, power, "neon")
				d:beam(from, tip, w * 0.4, INK, power, "smooth")
				gaze(d, spine * CFrame.new(0, 0.3, -6.2), 1.1, math.sin(math.min(1, go * 1.2) * math.pi), 0, 0, power)
			end
		elseif throw > 1.6 then
			if ring < 0.98 then
				local pull = Ease.outCubic(math.clamp(ring * 2.2, 0, 1))
				local fade = power * (1 - math.clamp((ring - 0.8) / 0.18, 0, 1))
				local r = lerp(3, 1.05, pull)
				for i = 1, if d.low then 2 else 4 do
					local at = spine * CFrame.new(0, 0.5 + (i - 2.5) * 0.62, -3.4) * CFrame.Angles(0.36 * math.sin(i * 2.2), t * 2.4 * (if i % 2 == 0 then 1 else -1) + i, 0.42 * math.cos(i * 1.7))
					d:ring(at, r, 0.05, LINE, fade)
					d:ring(at * CFrame.new(0, 0.3, 0), r, 0.05, LINE, fade)
					for j = 0, if d.low then 1 else 3 do
						local a = j * math.pi / 2
						gaze(d, at * CFrame.new(math.sin(a) * r, 0.15, math.cos(a) * r) * CFrame.Angles(0, a, 0), 0.5, if ring < 0.36 then 1 - pull * 0.4 else 1, 0, 0, fade)
					end
				end
				d:post(spine * CFrame.new(0, 0.5, -3.4), 1.7 * pull, 2.9, INK, fade * 0.35, "smooth")
			end
		elseif throw > 0.6 then
			if ring < 0.98 then
				local show = smooth(math.clamp(ring * 8, 0, 1)) * smooth(math.clamp((1 - ring) * 6, 0, 1))
				local at = spine * CFrame.new(0, 0.5, -1.6)
				local on = math.clamp((ring - 0.08) / 0.14, 0, 1) * show
				local from, to = at.Position, spine * Vector3.new(0, 0.1, -8)
				local tip = from:Lerp(to, on)
				-- being looked at has a weight
				d:beam(from, tip, 1.0 * show, INK, power * 0.9, "smooth")
				for i = 0, if d.low then 2 else 5 do
					local a = i * math.pi * 2 / (if d.low then 3 else 6) + t * 5
					local o = at:VectorToWorldSpace(Vector3.new(math.cos(a), math.sin(a), 0)) * 0.56 * show
					d:beam(from + o, tip + o, 0.09, LINE, power, "neon")
				end
				gaze(d, at, 3 * show, show, 0, 0, power)
				lids(d, at * CFrame.new(0, 0, -0.1), 1.9 * show, 1.0, show, power)
			end
		end
		if heat > 1.6 and throw < 0.5 then
			local k = math.clamp((heat - 1.6) / 1.2, 0, 1)
			local shut = if ring > 0.36 and ring < 0.98 then math.sin(math.clamp((ring - 0.36) / 0.36, 0, 1) * math.pi) else 0
			for i = 1, if d.low then 6 else 13 do
				local a = i * 2.4
				local r = 2.4 + 0.34 * i
				local open = math.clamp(k * 2.2 - i * 0.09, 0, 1) * (1 - math.min(1, shut * 1.4))
				gaze(d, spine * CFrame.new(math.cos(a) * r, 0.8 + math.sin(a) * r * 0.72, 1.4 + 0.1 * i), 0.6 + 0.5 * rand(i * 3), open, -math.cos(a), -math.sin(a), power)
			end
			if ring > 0.02 and ring < 0.98 then
				lids(d, spine * CFrame.new(0, 0.4, 2.4), 6.4, 4, 1 - math.min(1, shut * 1.2), power * k * math.min(1, (1 - ring) * 6))
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), if throw > 0.5 then 0 else ring, 2.6 + hot * 0.4, Dark.SOFT, LINE)
		Binding.glow(d, c, LINE, heat * 0.7 + 0.08, power)
	end)
end
