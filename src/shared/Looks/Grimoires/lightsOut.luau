--!strict
-- Lights Out: the book of Snuffwick. Somebody read it by candlelight until the candle began to read back. The covers are the wings
-- of a moth, the spine is a wax candle with a black flame on it. Only the ember on the wick is red, and it goes for walks.
-- Habit: the flame gutters, goes out, and for a moment it is dark and something looks at you. Then it lights itself again.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Dark = require(script.Parent.Shared.Dark)
local Ease = Kit.Ease
local rand, lerp, smooth = Ease.rand, Ease.lerp, Ease.smooth
local INK, SLATE, ASH, SOFT, PALE, LINE, RED = Dark.INK, Dark.SLATE, Dark.ASH, Dark.SOFT, Dark.PALE, Dark.LINE, Dark.RED

-- ───── what the pages show ─────
-- a black flame with a white edge, standing on x, y
local function flame(p: Ink.Pen, x: number, y: number, tall: number, t: number, seed: number, lift: number)
	if tall < 0.07 then
		return
	end
	local sway = 7 * math.sin(t * 5 + seed * 2.1) + 4 * math.sin(t * 11 + seed)
	local h = tall * (1 + 0.07 * math.sin(t * 13 + seed * 3))
	if not p.low then
		p:petal(x + h * 0.05, y, h * 0.74, h * 0.3, 62 + sway, LINE, 1, lift, "neon")
		p:petal(x + h * 0.05, y, h * 0.62, h * 0.17, 62 + sway, INK, 1, lift + 0.01)
	end
	p:petal(x, y - h * 0.08, h * 1.14, h * 0.5, 92 + sway, LINE, 1, lift + 0.004, "neon")
	p:petal(x, y - h * 0.02, h * 0.92, h * 0.34, 92 + sway, INK, 1, lift + 0.018)
end
-- a moth with a ring on each wing. flap: 1 wings wide, 0 shut
local function moth(p: Ink.Pen, x: number, y: number, size: number, turn: number, flap: number, lift: number)
	local a = math.rad(turn)
	local ux, uy = math.cos(a), math.sin(a)
	local vx, vy = -uy, ux
	local w = size * (0.24 + 0.6 * flap)
	for side = -1, 1, 2 do
		local cx, cy = x + ux * side * w * 0.6 + vx * size * 0.14, y + uy * side * w * 0.6 + vy * size * 0.14
		p:oval(x + ux * side * w * 0.4 - vx * size * 0.26, y + uy * side * w * 0.4 - vy * size * 0.26, w * 0.72, size * 0.44, turn - side * 34, LINE, 1, lift, "neon")
		p:oval(cx, cy, w * 1.16, size * 0.62, turn + side * 26, LINE, 1, lift + 0.004, "neon")
		p:oval(cx, cy, w * 0.96, size * 0.44, turn + side * 26, INK, 1, lift + 0.016)
		p:oval(cx, cy, w * 0.36, size * 0.26, turn, LINE, 1, lift + 0.026, "neon")
	end
	p:line(x - vx * size * 0.34, y - vy * size * 0.34, x + vx * size * 0.42, y + vy * size * 0.42, size * 0.13, PALE, 1, lift + 0.036, "smooth")
end
-- a bell that hangs from x, y and swings
local function bell(p: Ink.Pen, x: number, y: number, size: number, turn: number, lift: number, swing: number?)
	local a = math.rad(turn)
	local c, n = math.cos(a) * size, math.sin(a) * size
	local function at(u: number, v: number): (number, number)
		return x + u * c + v * n, y - v * c + u * n
	end
	local function line(u0: number, v0: number, u1: number, v1: number, w: number, color: Color3, up: number, mat: string?)
		local ax, ay = at(u0, v0)
		local bx, by = at(u1, v1)
		p:line(ax, ay, bx, by, w * size, color, 1, lift + up, mat)
	end
	local kx, ky = at(0.16 * (swing or 0), 1.08)
	p:oval(kx, ky, 0.22 * size, 0.22 * size, 0, LINE, 1, lift, "neon")
	local rx, ry = at(0, -0.04)
	p:oval(rx, ry, 0.22 * size, 0.22 * size, 0, LINE, 1, lift, "neon")
	local dx, dy = at(0, 0.36)
	p:oval(dx, dy, 0.86 * size, 0.76 * size, turn, LINE, 1, lift + 0.006, "neon")
	line(0, 0.36, 0, 0.92, 0.86, LINE, 0.006, "neon")
	p:oval(dx, dy, 0.72 * size, 0.62 * size, turn, INK, 1, lift + 0.02)
	line(0, 0.4, 0, 0.88, 0.72, INK, 0.02)
	line(-0.62, 0.92, 0.62, 0.92, 0.17, LINE, 0.034, "neon")
	line(-0.36, 0.66, 0.36, 0.66, 0.05, LINE, 0.034, "neon")
end

-- it can only be read in the dark
local function candle(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 7.6) % 1
	local dark = math.clamp((x - 0.46) / 0.02, 0, 1) * (1 - math.clamp((x - 0.92) / 0.015, 0, 1))
	local flicker = if x > 0.36 and x < 0.46 then 0.62 + 0.38 * math.sin(t * 40) else 1
	l:line(-0.66, -1.17, 0.66, -1.17, 0.12, SOFT, k, 0.012, "smooth")
	l:box(0, -0.72, 0.52, 0.84, 0, ASH, k, 0.016)
	l:line(-0.27, -1.12, -0.27, -0.34, 0.075, LINE, k, 0.026, "neon")
	l:line(0.27, -1.12, 0.27, -0.34, 0.075, LINE, k, 0.026, "neon")
	l:oval(0, -0.31, 0.62, 0.2, 0, LINE, k, 0.03, "neon")
	l:oval(0, -0.31, 0.46, 0.1, 0, SLATE, k, 0.044)
	for i, q in { { -0.2, 0.34 }, { 0.05, 0.54 }, { 0.21, 0.24 } } do
		if i < 3 or not l.low then
			l:petal(q[1], -0.28, q[2] * (1.1 + 0.2 * math.sin(t * 0.7 + i * 2)), 0.13, 270, LINE, k, 0.05, "neon")
		end
	end
	l:line(0, -0.26, 0.02, -0.04, 0.06, SOFT, k, 0.054, "smooth")
	flame(l, 0.02, -0.12, 1.16 * (1 - dark) * k * flicker, t, 1, 0.056)
	local ember = 0.13 + 0.03 * math.sin(t * 4)
	l:oval(0.02, 0, ember + dark * 0.05, ember + dark * 0.05, 0, RED, k, 0.092, "neon")
	if dark > 0 then
		local up = math.clamp((x - 0.47) / 0.2, 0, 1)
		local line = {}
		for i = 0, 6 do
			local u = i / 6
			line[i + 1] = { 0.02 + 0.2 * u * math.sin(u * 7 - t * 2), 0.1 + 1.15 * u }
		end
		l:trace(line, 0.08, SOFT, up, 0.8, 0.02, "smooth")
	elseif not l.low then
		for i = 0, 8 do
			local a = math.rad(i * 40 + t * 9)
			l:line(0.02 + math.cos(a) * 0.76, 0.34 + math.sin(a) * 0.74, 0.02 + math.cos(a) * 0.92, 0.34 + math.sin(a) * 0.9, 0.05, SOFT, k, 0.012, "neon")
		end
	end
	if dark > 0.5 then
		-- now the words come, and with them whoever wrote them
		local read = math.clamp((x - 0.5) / 0.3, 0, 1)
		for i = 0, if r.low then 3 else 5 do
			local go = math.clamp(read * 6 - i * 0.8, 0, 1)
			if go > 0 then
				r:words(1.08 - i * 0.3, go, 3 + i * 1.7, LINE)
			end
		end
		for i, q in { { -0.68, 0.72, 0.5 }, { 0.62, 1.02, 0.56 }, { 0.68, 0.1, 0.64 } } do
			local open = math.clamp((x - q[3]) / 0.03, 0, 1) * (if (t * 0.7 + i * 0.37) % 1 < 0.07 then 0.1 else 1)
			for side = -1, 1, 2 do
				l:oval(q[1] + side * 0.12, q[2], 0.17, 0.17 * open, 0, LINE, 1, 0.03, "neon")
				l:oval(q[1] + side * 0.12, q[2], 0.07, 0.07 * open, 0, INK, 1, 0.044)
			end
		end
	else
		-- the moth. It has been told
		local u = math.clamp(x / 0.46, 0, 1)
		local gx = lerp(1.9, -1.13, smooth(u)) + 0.34 * math.sin(t * 2.7) * (1 - u * u)
		local gy = lerp(0.5, 0.3, u) + 0.55 * math.sin(t * 1.9 + 1) * (1 - u * u)
		if x < 0.47 then
			local p, px = l, gx + 1.15
			if gx > 0 then
				p, px = r, gx - 1.15
			end
			if math.abs(px) < 0.86 then
				moth(p, px, gy, 0.78 - 0.24 * u, 16 * math.sin(t * 2.3), math.abs(math.sin(t * 11)), 0.1)
			end
		end
	end
end

-- the ember goes for a walk. To an ember, everybody is a candle
local function walk(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 8.4) % 1
	local at = -2.4 + 4.8 * math.clamp(x / 0.7, 0, 1)
	local again = smooth(math.clamp((x - 0.88) / 0.1, 0, 1))
	for n, p in { l, r } do
		local mid = if n == 1 then -1.15 else 1.15
		p:line(-1.12, -1.1, 1.12, -1.1, 0.07, SOFT, k, 0.012, "smooth")
		for i = if p.low then 0 else -1, 1 do
			local fx = i * 0.72
			local since = (at - (mid + fx)) / 4.8 * 0.7 * 8.4
			if x > 0.7 then
				since += (x - 0.7) * 8.4
			end
			local melt = if x > 0.88 then 1 - again else math.clamp((since - 0.25) / 1.5, 0, 1)
			local tall = (1.0 + 0.24 * rand(i * 3 + n * 7)) * k * (1 - melt)
			local fear = if since > -0.9 and since < 0.1 then 0.03 * math.sin(t * 46) else 0
			local top = -1.06 + tall
			if tall > 0.12 then
				p:line(fx + fear, -1.0, fx + fear, top, 0.46, LINE, 1, 0.02, "neon")
				p:line(fx + fear, -1.0, fx + fear, top - 0.02, 0.32, INK, 1, 0.034)
				Dark.blot(p, fx + fear, top + 0.2, 0.3, 0.32, 0, 0.04, 0.12)
			end
			if melt > 0.1 then
				p:oval(fx, -1.08, 0.2 + 0.46 * melt, 0.13, 0, LINE, 1, 0.03, "neon")
			end
			local fire = math.clamp(since / 0.2, 0, 1) * (1 - math.clamp((melt - 0.8) / 0.2, 0, 1))
			if x < 0.88 and fire > 0 then
				flame(p, fx, top + (if tall > 0.12 then 0.26 else 0.06), 0.62 * fire, t, i + n, 0.07)
			end
		end
		local px = at - mid
		if x < 0.72 and math.abs(px) < 1.12 then
			local y = 0.02 + 0.3 * math.sin(at * 4.4) + 0.05 * math.abs(math.sin(t * 9))
			for i = 1, if p.low then 2 else 5 do
				local bx = px - i * 0.12
				if bx > -1.12 then
					local s = 0.12 - i * 0.018
					p:oval(bx, 0.02 + 0.3 * math.sin((at - i * 0.12) * 4.4), s, s, 0, SOFT, 1, 0.1, "neon")
				end
			end
			p:oval(px, y, 0.3, 0.3, 0, LINE, 1, 0.104, "neon")
			p:oval(px, y, 0.19, 0.19, 0, RED, 1, 0.12, "neon")
		end
	end
end

-- a bell rings on the left. On the right somebody looks up
local function tolls(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local swing = math.sin(t * 2.2)
	l:line(-0.8, 1.16, 0.8, 1.16, 0.14, SOFT, k, 0.012, "smooth")
	bell(l, 0, 1.02, 1.5 * k, 25 * swing, 0.03, -swing)
	for side = -1, 1, 2 do
		local f = ((t * 2.2 + side * math.pi / 2) / (math.pi * 2)) % 1
		if f < 0.42 then
			local u = f / 0.42
			l:arc(side * (0.4 + 0.2 * u), -0.5, 0.4 + 0.4 * u, if side > 0 then -44 else 136, if side > 0 then 44 else 224, 5, 0.075 * (1 - u), LINE, 1, 1, 0.02, "neon")
		end
	end
	local x = (t / 6.6) % 1
	r:line(-1.12, -1.1, 1.12, -1.1, 0.07, SOFT, k, 0.012, "smooth")
	local drop = math.clamp((x - 0.3) / 0.05, 0, 1) ^ 2
	local burst = math.clamp((x - 0.72) / 0.16, 0, 1)
	local down = x > 0.3 and burst <= 0
	local size = 1.66
	if x < 0.35 then
		-- he does not know yet. His shadow does
		local look = if x > 0.14 then 0.05 * math.sin(t * 40) else 0
		r:oval(0, -1.08, 0.3 + 1.5 * smooth(math.clamp((x - 0.06) / 0.24, 0, 1)), 0.16, 0, ASH, 1, 0.02)
		r:line(look, -1.02, look, -0.5, 0.42, LINE, k, 0.026, "neon")
		r:line(look, -1.02, look, -0.52, 0.28, INK, k, 0.04)
		Dark.blot(r, look, -0.28, 0.28, 0.3, 0, 0.046, 0.12)
		r:oval(0.36, -0.7, 0.13, 0.13, 0, RED, k, 0.05, "neon")
	end
	if down then
		local ring = if x > 0.36 then math.sin((x - 0.36) * 120) * math.max(0, 1 - ((x - 0.36) * 6 % 1) * 1.6) else 0
		bell(r, 0.03 * ring, lerp(2.7, 0.56, drop), size * k, 3 * ring, 0.06, 0)
		local crack = math.clamp((x - 0.46) / 0.24, 0, 1)
		if crack > 0 then
			r:trace({ { 0.14, 0.24 }, { -0.1, 0.0 }, { 0.16, -0.24 }, { -0.12, -0.5 }, { 0.12, -0.72 }, { -0.04, -1.0 } }, 0.075, PALE, crack, 1, 0.12, "neon")
			r:trace({ { 0.16, -0.24 }, { 0.42, -0.42 }, { 0.36, -0.7 } }, 0.06, PALE, crack * 2 - 1, 1, 0.12, "neon")
		end
	elseif burst > 0 then
		if burst < 1 then
			for i = 1, if r.low then 5 else 11 do
				local a = i * 2.4
				local d = Ease.outCubic(burst) * (0.7 + 0.5 * rand(i * 3))
				local s = 0.26 * (1 - burst) + 0.05
				r:box(math.cos(a) * d, -0.3 + math.sin(a) * d * 0.9 - burst * burst * 0.4, s, s * 1.5, i * 50 + burst * 260, LINE, 1, 0.08, "neon")
			end
		end
		-- the ember does not mind
		local up = math.clamp((x - 0.74) / 0.22, 0, 1)
		r:oval(0.36 + 0.14 * math.sin(up * 9), -0.7 + 1.7 * up, 0.15, 0.15, 0, RED, 1 - math.clamp((up - 0.8) / 0.2, 0, 1), 0.1, "neon")
	end
end

-- what it earns, seen from the page side: wax runs down from above, small flames stand below
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	local n = if rank >= 3 then 4 else rank + 1
	for i = 0, n - 1 do
		local at = x + out * (0.1 - i * 0.2)
		if up > 0 then
			local long = 0.62 - i * 0.12 + (if i % 2 == 1 then -0.16 else 0)
			p:petal(at, y + 0.26, long, 0.17, 270, LINE, 1, 0.05, "neon")
		else
			local tall = 0.58 - i * 0.1
			p:petal(at, y - 0.24, tall, 0.24, 90 + out * 6, LINE, 1, 0.05 + i * 0.001, "neon")
			p:petal(at, y - 0.24, tall * 0.8, 0.12, 90 + out * 6, INK, 1, 0.064)
		end
	end
end
-- small moths
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	local flap = 0.2 + 1.0 * math.abs(math.sin(t * 8 + i * 2.2))
	for side = -1, 1, 2 do
		local wing = at * CFrame.Angles(0, side * flap, 0) * CFrame.new(side * w * 0.38, 0, 0) * CFrame.Angles(0, 0, side * 0.5)
		d:ball(wing, Vector3.new(w * 0.86, w * 0.6, 0.03), LINE, a, "neon")
		d:ball(wing, Vector3.new(w * 0.66, w * 0.42, 0.06), INK, a, "smooth")
	end
end
-- a black flame in the air: thick black drops with a thin white one inside each
local function blaze(d: any, foot: CFrame, tall: number, t: number, seed: number, a: number)
	if tall < 0.08 then
		return
	end
	local w = tall * 0.44
	local s1, s2 = math.sin(t * 6 + seed * 2), math.sin(t * 9 + seed)
	for i, q in { { 0, 0.26, 1, 0.6 }, { 0.07, 0.6, 0.62, 0.56 }, { -0.05, 0.92, 0.3, 0.42 } } do
		if i < 3 or not d.low then
			local at = foot * CFrame.new((q[1] * s1 + 0.04 * i * s2) * tall, q[2] * tall, 0) * CFrame.Angles(0, 0, -0.2 * s1 * (i - 1))
			d:ball(at, Vector3.new(w * q[3] + 0.1, tall * q[4] + 0.1, 0.05), LINE, a, "neon")
			d:ball(at, Vector3.new(w * q[3], tall * q[4], math.max(0.1, w * q[3] * 0.6)), INK, a, "smooth")
		end
	end
end
-- a bell in the air, hanging from `top`
local function toll(d: any, top: CFrame, size: number, a: number)
	d:ball(top * CFrame.new(0, -0.3 * size, 0), Vector3.new(0.78, 0.66, 0.78) * size, INK, a, "smooth")
	d:post(top * CFrame.new(0, -0.52 * size, 0), 0.78 * size, 0.46 * size, INK, a, "smooth")
	d:post(top * CFrame.new(0, -0.8 * size, 0), 0.94 * size, 0.16 * size, INK, a, "smooth")
	d:post(top * CFrame.new(0, -0.94 * size, 0), 1.1 * size, 0.1 * size, INK, a, "smooth")
	d:post(top * CFrame.new(0, -0.87 * size, 0), 1.13 * size, 0.045 * size, LINE, a, "neon")
	d:post(top * CFrame.new(0, -0.44 * size, 0), 0.8 * size, 0.035 * size, LINE, a, "neon")
	d:ball(top * CFrame.new(0, -1.0 * size, 0), Vector3.new(0.2, 0.2, 0.2) * size, PALE, a, "smooth")
	d:ball(top * CFrame.new(0, 0.04 * size, 0), Vector3.new(0.16, 0.16, 0.16) * size, LINE, a, "neon")
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local grown, candles, winged, awake = rank >= 1, rank >= 2, rank >= 3, rank >= 4
	s:palette(Dark.tones)
	s:grain({ black = "smooth", coal = "wood", slate = "smooth" })
	local b = Binding.new(s, { w = 1.42, thick = 0.5, pw = 1.3, ph = 1.96, lean = 15, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 1.6 })
	local edge, edge2 = Dark.edge, Dark.edge2
	local flat: any = { shadow = false }
	local two: any = { d = 2, shadow = false }

	-- a black flame with a white edge, on its own bone so that it can sink into the wax
	local function fire(bone: string, parent: string, at: { number }, size: number)
		s:bone(bone, parent, at)
		local f = Binding.pen(s, bone, 1)
		Dark.blade(f, 0.06 * size, 0.34 * size, -0.12 * size, 1.16 * size, 0.38 * size, 0, "black", flat, 0.04)
		if size > 0.8 then
			Dark.blade(f, -0.12 * size, 0.26 * size, -0.36 * size, 0.74 * size, 0.2 * size, 0, "black", flat, 0.035)
			Dark.blade(f, 0.14 * size, 0.24 * size, 0.3 * size, 0.86 * size, 0.22 * size, 0, "black", flat, 0.035)
		end
		Dark.leaf(f, 0.01 * size, 0.02 * size, 0.03 * size, 0.52 * size, 0.48 * size, 0, "black", flat, 0.045)
	end

	b:both(function(p, side)
		local L = if side == 1 then "F" else "B"
		p:plate(0.03, -1.08, 1.42, 1.08, 0.06, 0.12, "coal")
		-- the wings of a moth. Upper one, lower one
		local upper = { { 0.03, -0.1 }, { 0.03, 0.6 }, { 0.92, 1.5 }, { 1.76, 1.86 }, { 2.18, 1.5 }, { 1.9, 0.36 }, { 1.1, -0.18 } }
		Dark.plate(p, upper, 0.19, 0.1, "black", nil, { [1] = true, [7] = true }, 0.06)
		local lower = { { 0.03, -0.96 }, { 0.03, 0.0 }, { 1.44, 0.0 }, { 1.84, -0.66 }, { 1.36, -1.52 }, { 0.6, -1.44 } }
		Dark.plate(p, lower, 0.13, 0.08, "coal", nil, { [1] = true, [2] = true }, 0.06)
		-- rings that look like eyes, outside
		for i, q in { { 1.3, 0.82, 0.86 }, { 1.12, -0.82, 0.6 } } do
			local z = if i == 1 then 0.25 else 0.19
			p:disc(q[1], q[2], q[3], z, 0.05, "edge", edge)
			p:disc(q[1], q[2], q[3] * 0.76, z + 0.02, 0.05, "black", flat)
			p:disc(q[1], q[2], q[3] * 0.36, z + 0.04, 0.05, if i == 1 then "edge" else "pale", if i == 1 then edge else flat)
		end
		-- and inside, where the wings reach past the pages: the reader is looked at as well
		p:disc(1.74, 1.34, 0.5, 0.13, 0.05, "edge", edge)
		p:disc(1.74, 1.34, 0.37, 0.115, 0.05, "black", flat)
		p:disc(1.74, 1.34, 0.17, 0.1, 0.05, "edge", edge)
		p:disc(1.6, -0.76, 0.27, 0.09, 0.05, "edge", edge2)
		p:disc(1.6, -0.76, 0.15, 0.075, 0.05, "black", two)
		-- veins
		for i, q in { { 0.12, 0.1, 0.96, 1.36 }, { 0.14, 0.02, 1.94, 1.2 }, { 0.12, -0.2, 1.66, -0.5 }, { 0.12, -0.34, 1.0, -1.4 } } do
			p:bar(q[1], q[2], q[3], q[4], 0.05, if i < 3 then 0.245 else 0.18, 0.03, "steel", two)
		end
		-- ribs
		for i = 0, 2 do
			p:bar(0.02, 0.5 - i * 0.42, 0.44 - i * 0.05, 0.62 - i * 0.42, 0.09, 0.27, 0.05, "pale", if i == 1 then flat else two)
		end
		-- a ragged edge
		if grown then
			for i, q in { { 2.0, 0.62, 2.46, 0.34 }, { 1.7, -0.98, 2.14, -1.36 }, { 1.36, -1.42, 1.56, -1.92 } } do
				Dark.blade(p, q[1], q[2], q[3], q[4], 0.34, 0.16, "black", if i == 1 then flat else two, 0.045)
			end
		end
		if candles then
			-- a candle on each shoulder
			local stick = "Stick" .. L
			s:bone(stick, p.bone, { side * 0.98, 1.5, 0.16 })
			s:cyl(stick, 0.3, 0.62, { 0, 0.24, 0 }, "white")
			s:ball(stick, { 0.38, 0.12, 0.38 }, { 0, 0.55, 0 }, "white", two)
			s:ball(stick, { 0.12, 0.36, 0.12 }, { side * 0.12, 0.38, -0.1 }, "white", two)
			s:ball(stick, { 0.11, 0.11, 0.11 }, { 0, 0.66, 0 }, "red", { mat = "neon", shadow = false, line = false })
			fire("Flame" .. L, stick, { 0, 0.6, 0 }, 0.56)
		end
		if winged then
			-- a second, larger pair of wings behind, and long tails
			local wing = "Wing" .. L
			s:bone(wing, p.bone, { side * 1.3, 0.2, 0.34 })
			local w = Binding.pen(s, wing, side)
			Dark.plate(w, { { 0, -0.2 }, { 0.1, 0.9 }, { 0.9, 1.9 }, { 1.66, 2.04 }, { 1.8, 1.1 }, { 0.9, -0.26 } }, 0, 0.09, "black", nil, { [1] = true, [6] = true }, 0.06)
			w:disc(1.26, 1.3, 0.58, 0, 0.13, "edge", edge)
			w:disc(1.26, 1.3, 0.43, 0, 0.16, "black", flat)
			w:disc(1.26, 1.3, 0.2, 0, 0.19, "edge", edge)
			Dark.branch(w, { { 0.0, -1.2 }, { 0.36, -1.76 }, { 0.3, -2.3 }, { 0.56, -2.76 } }, 0.3, 0.14, 0, "black", nil, 0.045)
			if awake then
				-- the edges have caught fire
				for i, q in { { 0.5, 1.36, 0.42, 2.2 }, { 1.12, 1.86, 1.2, 2.74 }, { 1.7, 1.7, 2.14, 2.4 } } do
					Dark.blade(w, q[1], q[2], q[3], q[4], 0.42, 0, "black", if i == 1 then two else flat, 0.045)
				end
			end
		end
	end)

	-- ───── spine: a candle, a wick, a flame, a bell ─────
	s:box("Spine", { 0.52, 2.1, 0.34 }, { 0, -0.04, 0.12 }, "coal")
	s:bone("Candle", "Spine", { 0, 0, 0.1 })
	s:cyl("Candle", 0.6, 0.96, { 0, 1.32, 0 }, "white")
	s:ball("Candle", { 0.74, 0.2, 0.74 }, { 0, 1.78, 0 }, "white")
	s:ball("Candle", { 0.92, 0.34, 0.6 }, { 0, 0.98, 0.0 }, "white")
	for i, q in { { -0.24, 1.42, 0.7, -0.14 }, { 0.2, 1.5, 0.52, -0.2 }, { 0.0, 1.0, 0.74, -0.24 }, { 0.36, 0.94, 0.5, -0.06 }, { -0.38, 0.92, 0.62, -0.04 }, { 0.12, 1.36, 0.8, 0.26 } } do
		s:ball("Candle", { 0.17, q[3], 0.17 }, { q[1], q[2], q[4] }, if i % 2 == 0 then "pale" else "white", if i < 4 then flat else two)
	end
	s:cyl("Candle", 0.07, 0.2, { 0, 1.92, 0 }, "black", { shadow = false })
	s:ball("Candle", { 0.17, 0.17, 0.17 }, { 0, 2.02, 0 }, "red", { mat = "neon", shadow = false, line = false })
	fire("Flame", "Candle", { 0, 1.9, 0 }, 1.02)
	if grown then
		-- feelers
		for side = -1, 1, 2 do
			local a = Binding.pen(s, "Candle", side)
			Dark.branch(a, { { 0.26, 1.34 }, { 0.42, 1.9 }, { 0.74, 2.36 }, { 1.2, 2.6 } }, 0.12, 0.08, 0.04, "black", nil, 0.035)
			for i, q in { { 0.46, 1.98 }, { 0.84, 2.42 } } do
				Dark.leaf(a, q[1], q[2], q[1] + 0.32, q[2] - 0.14, 0.09, 0.04, "black", if i == 1 then flat else two, 0.03)
			end
		end
	end
	local size = if grown then 1.24 else 1
	s:bone("Bell", "Spine", { 0, -1.04, 0.1 })
	s:cyl("Bell", 0.05, 0.34, { 0, -0.14, 0 }, "edge", edge)
	s:ball("Bell", { 0.5 * size, 0.44 * size, 0.5 * size }, { 0, -0.3 - 0.2 * size, 0 }, "steel")
	s:cyl("Bell", 0.5 * size, 0.3 * size, { 0, -0.3 - 0.36 * size, 0 }, "steel")
	s:cyl("Bell", 0.66 * size, 0.1 * size, { 0, -0.3 - 0.52 * size, 0 }, "slate")
	s:cyl("Bell", 0.7 * size, 0.045, { 0, -0.3 - 0.58 * size, 0 }, "edge", edge)
	s:ball("Bell", { 0.15 * size, 0.15 * size, 0.15 * size }, { 0, -0.3 - 0.66 * size, 0 }, "white", flat)

	-- ───── animation ─────
	-- a: how high the flames burn, 0 out, 1 as built. b: the wings lift, in degrees. c: the bell swings, in degrees
	local own: Dark.Own = {
		stands = { "Candle", "Bell" },
		act = function(o, lit, lift, swing, open)
			o.Flame = { 0, 0, 0, y = (lit - 1) * 1.3 }
			o.FlameF, o.FlameB = { 0, 0, 0, y = (lit - 1) * 0.72 }, { 0, 0, 0, y = (lit - 1) * 0.72 }
			o.WingF, o.WingB = { 0, -lift * 0.7, lift }, { 0, lift * 0.7, -lift }
			o.Bell = b:mid(open, { 0, 0, swing })
		end,
		alive = { { "Flame", "rz", 5, 3 }, { "Flame", "ry", 14, 1.5 } },
	}
	if winged then
		table.insert(own.alive :: any, { "WingF", "rz", 4, 3, 0.1 })
		table.insert(own.alive :: any, { "WingB", "rz", -4, 3, 0.1 })
	end
	Dark.films(b, own, {
		idle = {
			flutter = 1.4, waves = { { "Book", "y", 0.07, 3 }, { "Book", "rz", 1.4, 6, 0.1 } },
			cues = { { 0.7, "bell" }, { 2.04, "snuff" }, { 3.42, "match" } }, turns = { { 0.4, 1, 0.8 }, { 4.6, 1, 0.8 } },
			{ 0, "o1 p11 l0 a1 b0 c0 h0" }, { 0.7, "o1.02 a1.05 b5 c12" }, { 1.4, "o1 a.96 b-3 c-10" }, { 1.84, "o1 a.42 b0 c6" }, { 1.9, "o1 a1.05 b0 c5" },
			{ 2.0, "o.98 p11 a.7 b-4 c3" }, { 2.08, "o.88 p14 a0 b-16 c0 h.1 r0 t5", "in" }, { 3.3, "o.86 p15 a0 b-18 c-2 h.1 r.9 t5" }, { 3.4, "o.9 p14 a.1 b-14 c0 h.4" },
			{ 3.52, "o1.18 p6 a1.34 b20 c0 h1.2 r0 t3", "back" }, { 4.2, "o1.02 p11 a.96 b2 c8 h.3 r1 t3", "smooth" }, { 5, "o1 a1.04 b4 c-5" }, { 6, "o1 p11 l0 a1 b0 c0 h0" },
		},
		rest = { waves = { { "Book", "y", 0.05, 4.5 }, { "Book", "ry", 6, 4.5 } }, { 0, "o0 h0 a.6 b-30 c0" }, { 1.4, "o0 a.66 b-28 c5" }, { 2.9, "o0 a.56 b-30 c-5" }, { 4.5, "o0 h0 a.6 b-30 c0" } },
		-- first it is dark. Then one ember
		appear = { cues = { { 0.18, "ember" }, { 0.62, "ignite" }, { 0.7, "flap" } }, { 0, "o0 y0 h.1 r0 t9 a0 b-40 c0" }, { 0.56, "o0 y0 h.3 r.8 t9 a0 b-40 c0" }, { 0.66, "o0 h2.2 r.02 a1.4 b-34 c0", "in" }, { 0.92, "o1.26 y.12 p4 h1.8 r.3 a1.4 b24 c10", "back" }, { 1.35, "o1 y0 p11 h0 r1 a1 b0 c0", "smooth" } },
		-- it blows one flame over to somebody
		basic = { { 0, "o1 p11 a1 b0 c0" }, { 0.13, "o1.24 p16 z.18 a1.4 b18 c0 h1 r0 t4", "out" }, { 0.24, "o.86 p-4 z-.36 a.4 b-20 c0 h1.7 r.06 t4", "in" }, { 0.42, "o1 p11 z0 a1 b0 c0 h0 r1 t4", "smooth" } },
		-- the bell swings once
		skill1 = { { 0, "o1 p11 l0 a1 b0 c0" }, { 0.28, "o1.1 p18 l12 y.14 z.24 a.7 b12 c46 h1.2 r0 t1", "out" }, { 0.41, "o1.06 p-2 l-14 y0 z-.4 a1.2 b-14 c-56 h2.2 r.03 t1", "in" }, { 0.7, "o1.02 p6 l5 z-.2 a1 b4 c30 h1.4 r.55 t1" }, { 1, "o1 p11 l0 z0 a1 b0 c0 h0 r1 t1", "smooth" } },
		-- a whirl of black fire
		skill2 = { { 0, "o1 p11 y0 a1 b0 c0" }, { 0.32, "o.7 p18 y-.1 a.2 b-26 c0 h1.4 r0 t2", "out" }, { 0.45, "o1.34 p-8 y.3 z-.3 a1.6 b30 c0 h2.8 r.05 t2", "in" }, { 1.0, "o1.26 p-4 y.3 z-.2 a1.4 b16 c0 h2.3 r.7 t2", "smooth" }, { 1.4, "o1 p11 y0 z0 a1 b0 c0 h0 r1 t2", "smooth" } },
		-- all light goes out. Then the great bell
		burst = {
			{ 0, "o1 p11 a1 b0 c0" }, { 0.3, "o.9 p16 y-.1 a.1 b-20 c0 h.8", "out" }, { 0.8, "o.3 p12 y.3 a0 b-46 c0 h2" }, { 1.36, "o.12 p8 y.5 a0 b-52 c0 h2.6" },
			{ 1.5, "o1.42 y.6 p-8 z-.3 a1.7 b34 c0 h3.6 r.05", "back" }, { 1.9, "o1.36 y.6 p-6 a1.5 b26 c20 h3.4 r.42" }, { 2.0, "o1.1 y.3 p4 a1 b-10 c-30 h3 r.56", "in" }, { 2.24, "o1.2 y.3 p2 a1.3 b16 c22 h2 r.82" }, { 2.5, "o1 y0 z0 p11 a1 b0 c0 h0 r1", "smooth" },
		},
		open = { cues = { { 0.4, "hush" }, { 0.92, "ignite" } }, { 0, "o1 p11 a1 b0 c0" }, { 0.36, "o.3 y-.36 p15 a0 b-40 c0 h.8", "in" }, { 0.78, "o.2 y-.32 a0 b-46 c0 h1.7" }, { 0.94, "o1.4 y.9 p-8 a1.7 b32 c0 h3 r.1", "back" }, { 1.5, "o1.24 y1 p-2 a1.3 b18 c14 h2.7 r.8", "smooth" }, { 2.5, "o1.32 y1.08 p-4 a1.45 b24 c-10 h2.9 r1", "smooth" } },
		close = { cues = { { 0.3, "snuff" } }, { 0, "o1 p11 a1 b0 c0" }, { 0.16, "o1.16 y.1 a1.2 b14 c0", "out" }, { 0.3, "o0 y-.06 p0 a0 b-34 c0 h1", "in" }, { 0.7, "o0 a.6 b-30 c0", "smooth" } },
	})

	-- ───── aura: black embers, and what looks out of the dark ─────
	s:aura(function(d, t, c)
		local heat, ring, throw = Binding.drive(c)
		Ink.show(b, d, t, c, { candle, walk, tolls }, { rank = rank, corner = corner, sign = sign, hot = heat, shine = Dark.SHINE })
		local power = c.power
		local spine, wax = c.bone("Spine"), c.bone("Candle")
		local hot = math.min(heat, 3)
		local lit = math.clamp(1 + (wax:ToObjectSpace(c.bone("Flame")).Y - 1.9) / 1.3, 0, 1.6)
		local wick = wax * CFrame.new(0, 2.02, 0)
		d:ball(wick, Vector3.one * (0.24 + 0.05 * math.sin(t * 5) + (if lit < 0.2 then 0.06 else 0)), RED, 0.5 * power, "neon")
		for i = 1, if d.low then 4 else 9 + rank do
			local f = (t * (0.24 + 0.14 * rand(i * 2.1)) * (1 + hot * 0.8) + rand(i * 3.7)) % 1
			local size = (0.1 + 0.08 * rand(i * 4.4)) * (1 - f)
			local at = spine * CFrame.new((rand(i * 1.7) - 0.5) * 4.6 + 0.35 * math.sin(f * 7 + i), -1.6 + 4.6 * f, 0.35 + (rand(i * 6.1) - 0.3) * 1.4) * CFrame.Angles(t + i, t * 1.4, i)
			local a = power * math.min(1, f * 6)
			d:box(at, Vector3.new(size * 1.7, size * 1.7, size * 0.5), LINE, a, "neon")
			d:box(at, Vector3.new(size, size, size * 1.9), INK, a, "smooth")
		end
		if lit < 0.35 then
			-- smoke, and eyes
			for i = 0, if d.low then 1 else 3 do
				local f = (t * 0.6 + i * 0.27) % 1
				d:ball(wick * CFrame.new(0.2 * math.sin(f * 6 + i), 0.2 + 1.3 * f, 0), 0.16 + 0.34 * f, SOFT, 0.4 * power * (1 - f), "smooth")
			end
			for i, q in { { 2.7, 1.2 }, { -2.6, 0.5 }, { 2.4, -0.8 }, { -2.3, 1.9 } } do
				if i < 3 or not d.low then
					local open = if (t * 0.9 + i * 0.3) % 1 < 0.1 then 0.1 else 1
					for side = -1, 1, 2 do
						local at = spine * CFrame.new(q[1] + side * 0.2, q[2], 0.9)
						d:ball(at, Vector3.new(0.3, 0.3 * open, 0.05), LINE, power, "neon")
						d:ball(at, Vector3.new(0.13, 0.13 * open, 0.12), INK, power, "smooth")
					end
				end
			end
		end
		if throw > 8 then
			local a = (1 - ring) * power
			d:ball(wick, Vector3.one * (0.3 + 0.3 * math.sin(t * 14)), RED, a, "neon")
			d:ring(wick * CFrame.Angles(math.pi / 2, 0, 0), 0.4 + 1.8 * (1 - ring), 0.06, LINE, a * 0.7)
		elseif throw > 3.6 and throw < 4.6 then
			if ring < 0.97 then
				local go = Ease.outQuad(ring)
				local at = spine * CFrame.new(0, 0.5 + 0.2 * math.sin(go * 5), -0.9 - 4.8 * go)
				blaze(d, at * CFrame.new(0, -0.5, 0), 1.3 * (1 - ring * 0.4), t, 1, power)
				d:ball(at * CFrame.new(0, -0.1, 0), 0.22, RED, power * (1 - ring), "neon")
			end
		elseif throw > 2.6 and throw < 3.6 then
			-- the pop when it lights itself again
			if ring < 0.98 then
				d:ring(wick * CFrame.new(0, 0.4, 0) * CFrame.Angles(math.pi / 2, 0, 0), 0.4 + 2.4 * Ease.outCubic(ring), 0.09 * (1 - ring), LINE, power * (1 - ring))
			end
		elseif throw > 1.6 and throw < 2.6 then
			local fade = 1 - smooth(math.clamp((ring - 0.8) / 0.18, 0, 1))
			local eye = spine * CFrame.new(0, -1.8, -3)
			local many = if d.low then 5 else 10
			for i = 0, many - 1 do
				local u = (i / many + ring * 0.9) % 1
				local a = i * 2.4 + t * 6
				local wide = (0.5 + 1.5 * u) * math.min(1, ring * 6)
				blaze(d, eye * CFrame.new(math.sin(a) * wide, u * 3.4, math.cos(a) * wide), (0.7 + 0.7 * u) * fade * math.min(1, ring * 8), t, i, power)
			end
			for i = 0, if d.low then 0 else 2 do
				d:ring(eye * CFrame.new(0, i * 1.2, 0), 0.8 + i * 0.55, 0.07, LINE, power * fade * 0.8, 250)
			end
		elseif throw > 0.6 and throw < 1.6 then
			if ring < 0.98 then
				-- you hear it with your ribs
				for i = 0, 2 do
					local f = math.clamp(ring * 1.5 - i * 0.2, 0, 1)
					if f > 0.01 and f < 1 then
						local at = spine * CFrame.new(0, -0.1, -0.8 - 5.2 * f) * CFrame.Angles(math.pi / 2, 0, 0)
						d:ring(at, 0.5 + 1.5 * f, 0.2 * (1 - f) + 0.05, LINE, power * (1 - f * f))
						if not d.low then
							d:ring(at * CFrame.new(0, 0.12, 0), 0.4 + 1.4 * f, 0.3 * (1 - f) + 0.05, INK, power * (1 - f * f))
						end
					end
				end
				toll(d, spine * CFrame.new(0, 1.3, -1.6) * CFrame.Angles(0, 0, 0.7 * math.cos(ring * 9) * (1 - ring)), 1.5 * math.min(1, (1 - ring) * 4), power * math.min(1, (1 - ring) * 3))
			end
		end
		if heat > 1.9 and throw < 0.5 then
			local k = math.clamp((heat - 1.9) / 1, 0, 1)
			-- a wall of black fire behind the book, the ember walks along it
			local many = if d.low then 5 else 11
			for i = 0, many - 1 do
				local a = (i / (many - 1) - 0.5) * 3.6
				blaze(d, spine * CFrame.new(math.sin(a) * 3.4, -2.2 + 0.5 * math.sin(i * 2.7), 0.6 + math.cos(a) * 1.4), (1.7 + 0.7 * math.sin(i * 1.9 + t * 3)) * k, t, i, power)
			end
			local w = math.sin(t * 2.4)
			local at = spine * CFrame.new(w * 3, 0.4 + 0.5 * math.sin(t * 5), 1.2)
			d:ball(at, 0.46, LINE, power * k * 0.6, "neon")
			d:ball(at, 0.3, RED, power * k, "neon")
			-- and over all of it, the bell
			if heat > 2.7 and ring > 0.36 and ring < 0.86 then
				local drop = math.clamp((ring - 0.36) / 0.16, 0, 1) ^ 2
				toll(d, spine * CFrame.new(0, lerp(8, 4.4, drop), 1.8), 4.6, power * math.min(1, (0.86 - ring) * 12))
			end
			if heat > 1 and ring > 0.54 and ring < 0.98 then
				local g = Ease.outCubic((ring - 0.54) / 0.44)
				for i = 1, if d.low then 6 else 12 do
					local a = i * 2.4
					d:box(spine * CFrame.new(math.sin(a) * (1 + 3 * g), 0.6 + math.cos(a) * (1 + 2.4 * g) - g * g, 1.4) * CFrame.Angles(a, a * 2, g * 6), Vector3.new(0.5, 0.6, 0.08) * (1 - g * 0.7), LINE, power * (1 - g), "neon")
				end
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), if throw > 0.5 then 0 else ring, 2.6 + hot * 0.4, Dark.SOFT, LINE)
		Binding.glow(d, c, LINE, heat * 0.6 + 0.05 + 0.1 * math.min(lit, 1), power)
	end)
end
