--!strict
-- Unspoken: the book of Lastword. A black speech bubble that somebody has sewn shut, because it talks. Opened, a fan of struck
-- out pages stands behind it, and above the spine floats a mouth without a face, sewn as well. The needle still hangs there.
-- Habit: it mumbles, small letters leak out, the mouth tears wide open, and the thread pulls tight. Red only inside the mouth.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Letters = require(script.Parent.Parent.Areas.Letters)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Dark = require(script.Parent.Shared.Dark)
local Ease = Kit.Ease
local rand, lerp, smooth = Ease.rand, Ease.lerp, Ease.smooth
local INK, SOFT, PALE, LINE, RED, BLOOD = Dark.INK, Dark.SOFT, Dark.PALE, Dark.LINE, Dark.RED, Dark.BLOOD

-- ───── what the pages show ─────
-- a grin. w: half its width. open: 0 shut, 1 wide. thread(i): 1 the stitch holds, 0 it has snapped, below 0 it is not there
local STITCHES = 7
local function grin(p: Ink.Pen, x: number, y: number, w: number, open: number, t: number, thread: (number) -> number)
	local n = if p.low then 6 else 10
	local up, down = {}, {}
	local function base(u: number): number
		return y + w * 0.46 * u * u
	end
	local function lips(u: number): (number, number)
		local gap = (1 - u * u) * open * w
		return base(u) + gap * 0.34, base(u) - gap * 0.92
	end
	for i = 0, n do
		local u = i / n * 2 - 1
		local a, b = lips(u)
		up[i + 1], down[i + 1] = { x + u * w, a }, { x + u * w, b }
	end
	if open > 0.05 then
		for i = 1, n do
			local u = (i - 0.5) / n * 2 - 1
			local a, b = lips(u)
			p:line(x + u * w, a, x + u * w, b, 2.1 * w / n, BLOOD, 1, 0.018)
		end
		local _, low = lips(0)
		p:oval(x + 0.06 * math.sin(t * 9), low + w * open * 0.22, w * 0.86, w * open * 0.44, 0, RED, 1, 0.03, "neon")
		local teeth = if p.low then 5 else 7
		for i = 1, teeth do
			local u = (i - (teeth + 1) / 2) / teeth * 1.66
			local a, b = lips(u)
			local long = math.min(0.36 * w, (a - b) * 0.42)
			p:petal(x + u * w, a + 0.02, long, 0.2 * w, 270, LINE, 1, 0.044, "neon")
			if i > 1 and i < teeth then
				p:petal(x + (u + 0.12) * w, b - 0.02, long * 0.74, 0.17 * w, 90, LINE, 1, 0.044, "neon")
			end
		end
		p:trace(down, 0.12, LINE, 1, 1, 0.06, "neon")
	end
	p:trace(up, 0.12, LINE, 1, 1, 0.06, "neon")
	for i = 1, STITCHES do
		local state = thread(i)
		if state >= 0 then
			local u = (i - (STITCHES + 1) / 2) * 0.27
			local a, b = lips(u)
			local at = x + u * w
			if state >= 1 then
				p:line(at + 0.05, a + 0.22 * w, at - 0.05, b - 0.22 * w, 0.075, LINE, 1, 0.078, "neon")
			else
				-- loose ends
				local swing = 0.07 * math.sin(t * 7 + i)
				p:line(at, a + 0.03, at + 0.08 + swing, a + 0.26 * w, 0.06, PALE, 1, 0.078, "neon")
				p:line(at, b - 0.03, at + swing, b - 0.28 * w, 0.06, PALE, 1, 0.078, "neon")
			end
		end
	end
end

-- it was told to be quiet. On the right you see how that went
local SLOTS = { { -0.66, 0.78 }, { 0, 0.82 }, { 0.66, 0.76 }, { -0.68, 0 }, { 0.02, 0.04 }, { 0.68, -0.04 }, { -0.64, -0.78 }, { 0.02, -0.74 }, { 0.66, -0.8 } }
local function sewn(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 9.4) % 1
	local open
	if x < 0.32 then
		open = 0.02 + 0.13 * math.abs(math.sin(t * 8)) * math.min(1, x * 5)
	elseif x < 0.72 then
		open = Ease.back(math.clamp((x - 0.32) / 0.05, 0, 1)) * (0.86 + 0.14 * math.sin(t * 15))
	else
		open = 1 - smooth(math.clamp((x - 0.72) / 0.05, 0, 1))
	end
	local sew = math.clamp((x - 0.78) / 0.18, 0, 1)
	local shake = if x > 0.16 and x < 0.32 then 0.03 * math.sin(t * 50) else 0
	grin(l, shake, 0.16, 1.02 * k, open, t, function(i: number): number
		if x < 0.18 + 0.022 * i then
			return 1
		elseif x < 0.78 then
			return 0
		end
		return if sew * (STITCHES + 1) > i then 1 else 0
	end)
	if sew > 0 and sew < 1 then
		-- the needle knows its work
		local u = lerp(-0.98, 0.98, sew)
		local wave = math.sin(sew * (STITCHES + 1) * math.pi * 2)
		local ny = 0.16 + 0.47 * u * u + 0.36 * wave
		l:line(u - 0.3, ny - 0.2 * wave, u + 0.24, ny + 0.16 * wave, 0.09, LINE, 1, 0.1, "neon")
		l:trace({ { u - 0.3, ny - 0.2 * wave }, { u - 0.62, ny + 0.24 }, { u - 0.9, ny - 0.1 } }, 0.045, PALE, 1, 1, 0.09, "neon")
	end
	for i, q in SLOTS do
		if not (r.low and i % 2 == 0) then
			local f = math.clamp((x - 0.35 - 0.03 * i) / 0.11, 0, 1)
			local hush = math.clamp((sew * 10 - i) / 0.8, 0, 1)
			if f > 0 and hush < 1 then
				local e = Ease.outQuad(f)
				local gx, gy = lerp(-1.15, 1.15 + q[1], e), lerp(-0.2, q[2], e) + 0.5 * math.sin(f * math.pi)
				local tall = lerp(0.2, 0.62, e) * (1 - hush)
				if f == 1 then
					gy += 0.03 * math.sin(t * 6 + i * 1.7)
				end
				if gx < 0 then
					l:letter(i, math.min(gx + 1.15, 1.05), gy, tall, LINE, 1, 1, 0.12, "neon")
				else
					r:letter(i, math.max(gx - 1.15, -1.05), gy, tall, LINE, 1, 1, 0.03, "neon")
				end
			end
		end
	end
end

-- many small words, or one
local CRACKS = { { { 0.7, 0.9 }, { 0.82, 1.06 }, { 0.8, 1.2 }, { 1.06, 1.36 } }, { { -0.74, -0.84 }, { -0.9, -0.92 }, { -0.86, -1.1 }, { -1.08, -1.3 } }, { { -0.8, 0.3 }, { -0.94, 0.42 }, { -0.92, 0.6 }, { -1.1, 0.7 } }, { { 0.8, -0.4 }, { 0.92, -0.42 }, { 0.96, -0.62 }, { 1.1, -0.66 } }, { { -0.5, 1.12 }, { -0.6, 1.22 }, { -0.54, 1.38 } }, { { 0.5, -1.1 }, { 0.62, -1.2 }, { 0.56, -1.38 } } }
local function stamp(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	for n, p in { l, r } do
		local turn = t / 5.6 + (n - 1) * 0.5
		local x = turn % 1
		local which = 1 + (math.floor(turn) * 3 + n * 4) % #Letters
		if x < 0.46 then
			local f = x / 0.46
			local many = if p.low then 4 else 7
			for i = 1, many do
				local a = i * 2.4 + t * 1.2 + 5 * f * f
				local d = lerp(0.98, 0.5, f * f) * (if i % 2 == 0 then 0.6 else 1)
				local tall = 0.72 * math.min(1, f * 6, (1 - f) * 12) * k
				p:letter(i, math.cos(a) * d, math.sin(a) * d * 1.16, tall, LINE, 1, 1, 0.024 + i * 0.004, "neon")
			end
		elseif x < 0.9 then
			local down = math.clamp((x - 0.46) / 0.06, 0, 1) ^ 2
			local since = math.max(0, x - 0.52)
			local shake = 0.06 * math.sin(t * 74) * math.max(0, 1 - since * 11)
			if down >= 1 then
				-- the page takes it badly
				local go = Ease.outCubic(math.clamp(since / 0.07, 0, 1))
				for i, q in CRACKS do
					if not (p.low and i > 3) then
						p:trace(q, 0.05, SOFT, go, 1, 0.014, "neon")
					end
				end
				local puff = math.clamp(since / 0.2, 0, 1)
				if puff < 1 then
					p:oval(0, -1.2, 1.2 + 1.2 * Ease.outQuad(puff), 0.2 * (1 - puff), 0, PALE, 1, 0.026, "neon")
				end
			end
			p:letter(which, shake, 0, lerp(3.7, 2.62, down) * k, INK, 1, 1, lerp(0.4, 0.034, down))
			p:letter(which, shake, 0, lerp(3.6, 2.46, down) * k, LINE, 1, 1, lerp(0.42, 0.05, down), "neon")
		else
			local f = (x - 0.9) / 0.1
			for i = 1, if p.low then 4 else 8 do
				local a = i * 2.4
				p:letter(i, math.cos(a) * (0.3 + 0.8 * f), math.sin(a) * (0.3 + 0.9 * f), 0.4 * (1 - f), LINE, 1, 1, 0.03, "neon")
			end
		end
	end
end

-- everything on these pages has been struck out. One word disagrees
local function censored(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local rows = if l.low then 4 else 5
	local total = rows * 2
	local gap = 2.02 / (rows - 1)
	local x = (t / 10.4) % 1
	local u = math.clamp(x / 0.82, 0, 1) * total
	local row = math.min(math.floor(u), total - 1)
	local f = math.clamp((u - row) * 1.06, 0, 1)
	local done = x >= 0.82
	for i = 0, total - 1 do
		local p = if i < rows then l else r
		local y = 1.0 - (i % rows) * gap
		local dir = if i % 2 == 0 then 1 else -1
		local shut = if i == total - 1 then math.clamp((x - 0.82) / 0.02, 0, 1) else math.clamp((u - i - 0.98) / 0.24, 0, 1)
		local lift = math.clamp((x - 0.95 - i * 0.003) / 0.02, 0, 1)
		if shut < 1 then
			p:words(y, k, i * 3 + 2, if i == row then PALE else SOFT)
		elseif lift > 0 then
			p:words(y, lift, i * 3 + 2, SOFT)
		end
		if shut > 0 and lift < 1 then
			-- the pen of somebody strict
			local from = -1.02 * dir
			local to = lerp(from, -from, shut)
			p:line(from, y, to, y, 0.4 * (1 - lift), LINE, 1, 0.03, "neon")
			if math.abs(to - from) > 0.2 and lift < 0.7 then
				p:line(from + 0.05 * dir, y, to - 0.05 * dir, y, 0.29 * (1 - lift), INK, 1, 0.08)
			end
		end
		if i == row and x < 0.95 then
			local px = if done then 0.56 * dir else lerp(-0.84, 0.84, f) * dir
			local hop = if done then 0 else math.abs(math.sin(t * 9))
			local py = y + (if done then -0.2 else 0.12 + 0.12 * hop)
			local kick = if done then 0.5 * math.sin(t * 24) * math.clamp((0.93 - x) / 0.05, 0, 1) else math.sin(t * 18)
			for side = -1, 1, 2 do
				p:line(px + side * 0.1, py, px + side * (0.1 + 0.1 * kick), py - 0.2, 0.07, LINE, 1, 0.026, "neon")
				p:line(px + side * (0.1 + 0.1 * kick), py - 0.2, px + side * (0.1 + 0.1 * kick) + 0.09 * dir, py - 0.2, 0.06, LINE, 1, 0.026, "neon")
			end
			if not done then
				p:line(px - 0.23, py + 0.05, px + 0.23, py + 0.05, 0.25, INK, 1, 0.05)
				p:line(px - 0.2, py + 0.05, px + 0.2, py + 0.05, 0.19, LINE, 1, 0.062, "neon")
				p:oval(px + 0.1 * dir, py + 0.07, 0.08, 0.1, 0, INK, 1, 0.076)
			end
		end
	end
end

-- what it earns, seen from the page side: stitches along the edges, and at last a letter of its own
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	for i = 0, math.min(rank, 3) do
		local at = x + out * (0.2 - i * 0.2)
		p:line(at, y + up * 0.28, at - out * 0.12, y - up * (0.2 - i * 0.05), 0.07, LINE, 1, 0.05 + i * 0.001, "neon")
	end
	if rank >= 4 then
		p:letter(if up > 0 then 2 else 6, x + out * 0.02, y - up * 0.52, 0.34, LINE, 1, 1, 0.056, "neon")
	end
end
local FLIP = CFrame.Angles(0, math.pi, 0)
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	Ink.letter(d, at * CFrame.Angles(0, 0, 0.3 * math.sin(t * 2 + i)), i * 3 + 1, w * 1.25, LINE, a, "neon")
end
-- a word nobody can overlook: black with a white edge, seen from both sides
local function great(d: any, at: CFrame, which: number, tall: number, a: number)
	if tall < 0.1 then
		return
	end
	local s, e = tall / 1.6, 0.07 + 0.05 * tall
	for _, m in Letters[(which - 1) % #Letters + 1] do
		local cf = at * CFrame.new(m[2] * s, m[3] * s, 0)
		local w, h = m[4] * s, (m[5] or m[4]) * s
		if m[1] == "drop" then
			d:ball(cf, Vector3.new(w + e, w + e, 0.05), LINE, a, "neon")
			d:ball(cf, Vector3.new(w, w, 0.24 * s + 0.08), INK, a, "smooth")
		else
			if m[1] == "leaf" then
				cf, w, h = cf * CFrame.Angles(0, 0, math.pi / 4), w * 0.71, w * 0.71
			end
			d:box(cf, Vector3.new(w + e, h + e, 0.05), LINE, a, "neon")
			d:box(cf, Vector3.new(w, h, 0.18 * s + 0.08), INK, a, "smooth")
		end
	end
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local bound, quoted, awake = rank >= 2, rank >= 3, rank >= 4
	s:palette(Dark.tones)
	s:grain({ black = "smooth", coal = "leather", slate = "leather" })
	local b = Binding.new(s, { w = 1.44, thick = 0.5, pw = 1.32, ph = 1.96, lean = 15, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 3.4 })
	local edge, edge2 = Dark.edge, Dark.edge2
	local flat: any = { shadow = false }
	local two: any = { d = 2, shadow = false }
	local glow: any = { mat = "neon", shadow = false, line = false }

	b:both(function(p, side)
		local L = if side == 1 then "F" else "B"
		-- the open book is one speech bubble. Only one half has the tail
		if side == 1 then
			Dark.blade(p, 0.86, -0.9, 1.62, -2.06, 0.74, 0.1, "black", nil, 0.08)
		end
		Dark.plate(p, { { 0.03, -1.26 }, { 0.03, 1.28 }, { 1.3, 1.32 }, { 1.8, 0.78 }, { 1.76, -0.72 }, { 1.24, -1.24 } }, 0.12, 0.14, "black", nil, { [1] = true }, 0.08)
		-- thread round the edge: it is sewn shut, seen from both sides
		for i = 0, 4 do
			local y = 0.82 - i * 0.38
			local out = 1.74 - 0.02 * i
			p:bar(out - 0.3, y - 0.05, out + 0.12, y + 0.05, 0.075, 0.12, 0.34, "white", if i % 2 == 0 then flat else two)
		end
		-- outside: half of a grin that goes over both covers
		local MOUTH = { { 0, -0.34 }, { 0.5, -0.26 }, { 0.98, 0.02 }, { 1.36, 0.48 } }
		if awake then
			p:oval(0.0, -0.36, 1.1, 0.02, 0.46, 0.2, 0.05, "blood", flat)
			p:oval(0.0, -0.44, 0.8, -0.24, 0.2, 0.22, 0.05, "red", glow)
		end
		for i = 1, 3 do
			local a, c = MOUTH[i], MOUTH[i + 1]
			local dy = if awake then 0.18 - 0.05 * i else 0.07
			p:bar(a[1], a[2] + dy + 0.03, c[1], c[2] + dy * (if i == 3 then 0 else 1), 0.07, 0.24, 0.05, "edge", edge)
			p:bar(a[1], a[2] - dy - 0.03, c[1], c[2] - dy * (if i == 3 then 0 else 1), 0.07, 0.24, 0.05, "edge", edge)
		end
		for i, q in { { 0.24, -0.3 }, { 0.62, -0.2 }, { 0.96, 0.02 }, { 1.22, 0.32 } } do
			p:bar(q[1] - 0.05, q[2] + 0.3, q[1] + 0.05, q[2] - 0.3, 0.065, 0.27, 0.05, "white", if i % 2 == 1 then flat else two)
		end
		if bound then
			-- needles that somebody left in it, with their thread
			for i, q in { { 0.9, 0.96, 1.62, 1.98 }, { 0.5, 0.92, 0.86, 2.02 } } do
				p:spike(q[3], q[4], q[1], q[2], 0.09, 0.26, "white", if i == 1 then flat else two, 0.09)
				p:disc(q[3], q[4], 0.2, 0.26, 0.07, "edge", if i == 1 then edge else edge2)
				p:disc(q[3], q[4], 0.1, 0.26, 0.1, "black", if i == 1 then flat else two)
			end
			b:ribbon("Tail" .. L, { side * 1.62, 1.9, 0.26 }, 3, 0.3, 0.05, "white", { bone = p.bone, stiff = 20, wind = 16, d = 3 })
		end
		if quoted then
			-- great marks of speech: here somebody begins, there somebody ends
			local quote = "Quote" .. L
			s:bone(quote, p.bone, { side * 1.98, 1.42, 0.3 })
			local q = Binding.pen(s, quote, side)
			for i = 0, 1 do
				local x = i * 0.66 - 0.06
				local turn = if side == 1 then 1 else -1
				Dark.blade(q, x, 0.02 * turn, x + 0.12, 0.6 * turn, 0.36, i * 0.03, "black", flat, 0.06)
				Dark.disc(q, x, 0, 0.5, i * 0.03, 0.17, "black", flat, 0.06)
			end
		end
	end)

	-- ───── spine, the needle, and the fan of struck out pages behind it ─────
	s:box("Spine", { 0.5, 2.46, 0.34 }, { 0, 0.02, 0.12 }, "coal")
	s:box("Spine", { 0.3, 2.26, 0.36 }, { 0, 0.02, 0.14 }, "slate", two)
	b:ribbon("Thread", { 0.1, -1.2, 0.18 }, 4, 0.32, 0.055, "white", { stiff = 22, wind = 14 })
	local n = Binding.pen(s, "Thread4", 1)
	n:oval(0, -0.3, 0, -0.62, 0.17, 0, 0.07, "edge", edge)
	n:oval(0, -0.37, 0, -0.55, 0.07, 0, 0.1, "black", flat)
	n:spike(0, -0.56, 0, -1.34, 0.12, 0, "white", flat, 0.1)
	s:bone("Fan", "Spine", { 0, -0.1, 0.62 })
	for _, name in { "FanF1", "FanF2", "FanB1", "FanB2" } do
		s:bone(name, "Fan", { 0, 0, 0 })
	end
	local many = 3 + (rank + 1) // 2 + (if awake then 1 else 0)
	for side = -1, 1, 2 do
		for i = 1, many do
			local a = math.rad(lerp(-24, 74, (i - 1) / (many - 1)))
			local cx, cy = side * math.cos(a), math.sin(a)
			local bone = (if side == 1 then "FanF" else "FanB") .. (if i % 2 == 1 then "1" else "2")
			local f = Binding.pen(s, bone, 1)
			local far = (if i % 2 == 1 then 3.16 else 2.9) + (if awake then 0.16 else 0)
			local z = if i % 2 == 1 then 0 else 0.09
			local w = 0.7 - 0.04 * rank
			-- they begin just behind the edge of the covers, so that the enemies see the grin
			local near = math.min(1.84 / math.max(0.01, math.abs(cx)), 1.34 / math.max(0.01, math.abs(cy))) - 0.24
			f:bar(cx * near, cy * near, cx * far, cy * far, w, z, 0.05, "white", flat)
			-- torn off, not cut
			local nx, ny = -cy * w / 2, cx * w / 2
			f:tri({ cx * far + nx, cy * far + ny }, { cx * far - nx, cy * far - ny }, { cx * (far + 0.26) + nx, cy * (far + 0.26) + ny }, z, 0.05, "white", flat)
			for j = 0, 4 do
				local at = near + 0.36 + j * 0.3
				if at + 0.24 < far then
					-- lines of writing, every one of them struck out
					local long = w * (0.5 + 0.34 * rand(i * 5.3 + j * 3.1))
					local off = (w * 0.84 - long) / 2 * (if side == 1 then 1 else -1)
					local mx, my = cx * at - cy * off, cy * at + cx * off
					f:bar(mx + cy * long / 2, my - cx * long / 2, mx - cy * long / 2, my + cx * long / 2, 0.13, z, 0.08, "black", if j % 2 == 1 then flat else two)
				end
			end
		end
	end

	-- ───── the mouth without a face ─────
	s:bone("Grin", "Spine", { 0, 1.9, 0.04 })
	s:bone("Jaw", "Grin", { 0, 0, 0 })
	local g, j = Binding.pen(s, "Grin", 1), Binding.pen(s, "Jaw", 1)
	g:oval(-0.66, -0.2, 0.66, -0.2, 0.62, 0.05, 0.1, "blood", flat)
	j:oval(-0.34, -0.12, 0.34, -0.12, 0.24, 0, 0.2, "red", glow)
	Dark.branch(g, { { -1.2, 0.62 }, { -0.66, 0.2 }, { 0, 0.06 }, { 0.66, 0.2 }, { 1.2, 0.62 } }, 0.32, 0.32, 0, "black", flat, 0.06)
	Dark.branch(j, { { -1.1, 0.42 }, { -0.6, -0.14 }, { 0, -0.32 }, { 0.6, -0.14 }, { 1.1, 0.42 } }, 0.3, 0.3, 0, "black", flat, 0.06)
	for i = -2, 2 do
		local x = i * 0.36
		local y = 0.06 + 0.36 * x * x
		g:spike(x, y - 0.08, x, y - 0.42, 0.24, 0, "white", if i % 2 == 0 then flat else two, 0.3)
		if i < 2 then
			local m = x + 0.18
			local low = -0.32 + 0.42 * m * m
			j:spike(m, low + 0.08, m, low + 0.36, 0.22, 0, "white", if i % 2 == 0 then flat else two, 0.28)
		end
	end
	-- every stitch in two halves, so that it can tear
	for i = -2, 2 do
		local x = i * 0.42
		local y, low = 0.06 + 0.34 * x * x, -0.32 + 0.4 * x * x
		g:bar(x + 0.05, y + 0.32, x, y - 0.2, 0.06, 0, 0.4, "edge", if i % 2 == 0 then edge else edge2)
		j:bar(x, low + 0.2, x - 0.04, low - 0.32, 0.06, 0, 0.38, "edge", if i % 2 == 0 then edge else edge2)
	end

	-- ───── animation ─────
	-- a: the jaw, 0 shut, 1 wide open. b: the fan folds up, degrees. c: every second page goes the other way, degrees
	local own: Dark.Own = {
		stands = { "Fan", "Grin" },
		act = function(o, jaw, fold, ripple, _open)
			o.Jaw = { 0, 0, 0, y = -0.46 * jaw }
			o.FanF1, o.FanF2 = { 0, 0, fold + ripple }, { 0, 0, fold * 0.9 - ripple }
			o.FanB1, o.FanB2 = { 0, 0, -fold - ripple }, { 0, 0, -fold * 0.9 + ripple }
		end,
		alive = { { "Fan", "y", 0.05, 3 }, { "FanF1", "rz", 1.8, 3 }, { "FanF2", "rz", -1.8, 3 }, { "FanB1", "rz", -1.8, 3, 0.2 }, { "FanB2", "rz", 1.8, 3, 0.2 }, { "Grin", "y", 0.05, 3, 0.4 } },
	}
	if quoted then
		table.insert(own.alive :: any, { "QuoteF", "rz", 6, 3 })
		table.insert(own.alive :: any, { "QuoteB", "rz", -6, 3, 0.3 })
	end
	Dark.films(b, own, {
		idle = {
			flutter = 0.8, waves = { { "Book", "y", 0.05, 6 } },
			cues = { { 0.7, "murmur" }, { 1.5, "murmur" }, { 2.62, "snap" }, { 2.74, "talk" }, { 3.86, "tighten" }, { 4.2, "hush" } }, turns = { { 0.2, 1, 0.7 }, { 4.9, 1, 0.8 } },
			{ 0, "o1 p11 q0 a0 b0 c0 h0" }, { 0.7, "o1 a0 b0 c0" }, { 0.86, "o1 a.24 b1 c1" }, { 1.02, "o1 a.04 b0 c0" }, { 1.2, "o1 a.3 b1 c-1" }, { 1.4, "o1 a.05 b0 c0" },
			{ 1.6, "o1 p11 a.28 b2 c2 h0 r0 t5" }, { 2.0, "o1 a.06 b0 c0 h.3 r.3 t5" }, { 2.3, "o.94 p13 a.34 b5 c-3 h.6 r.5 t5" }, { 2.56, "o.9 p14 a.1 b8 c0 h.7 r.6 t5" },
			{ 2.74, "o1.12 p4 z-.08 a1 b-6 c6 h1.2 r.7 t5", "back" }, { 3.3, "o1.1 p5 a.8 b-5 c-5 h1 r.9 t5" }, { 3.76, "o1.08 p6 a1 b-4 c4 h.8 r1 t5" },
			{ 3.9, "o.84 p13 z0 a0 b14 c0 h.2", "in" }, { 4.14, "o.86 p13 a0 b12 c0 h0" }, { 4.5, "o1.02 p11 a0 b-2 c0", "back" }, { 6, "o1 p11 q0 a0 b0 c0 h0" },
		},
		-- sewn shut, it goes on mumbling
		rest = {
			waves = { { "Book", "y", 0.05, 4.5 }, { "Book", "ry", 6, 4.5 } }, cues = { { 1.1, "murmur" }, { 3.1, "murmur" } },
			{ 0, "o0 h0 a0 b34 c0" }, { 1, "o0 a0 b34 c0" }, { 1.16, "o0 a.3 b35 c1" }, { 1.32, "o0 a.04 b34 c0" }, { 1.5, "o0 a.34 b35 c-1" }, { 1.74, "o0 a0 b34 c0" }, { 3, "o0 a0 b34 c0" }, { 3.16, "o0 a.26 b35 c1" }, { 3.4, "o0 a0 b34 c0" }, { 4.5, "o0 h0 a0 b34 c0" },
		},
		appear = { cues = { { 0.1, "murmur" }, { 0.36, "snap" }, { 0.66, "scream" } }, { 0, "o0 y0 h.4 r0 t9 a0 b34 c0" }, { 0.16, "o0 l3 h.8 r.1 t9 a.3 b36 c3" }, { 0.3, "o0 l-3 h1 r.3 t9 a.1 b34 c-3" }, { 0.46, "o0 l4 h1.4 r.6 t9 a.4 b38 c3" }, { 0.64, "o.06 l0 y0 h2 r1 t9 a.1 b40 c0", "in" }, { 0.9, "o1.26 y.14 p2 h1.8 r.3 a1 b-10 c8", "back" }, { 1.1, "o1.1 y.06 p8 h1 r.7 a.8 b-4 c-4" }, { 1.35, "o1 y0 p11 h0 r1 a0 b0 c0", "smooth" } },
		-- one word is enough
		basic = { { 0, "o1 p11 a0 b0 c0" }, { 0.13, "o.86 p17 z.18 a0 b14 c0 h1 r0 t4", "out" }, { 0.24, "o1.16 p-2 z-.34 a1 b-8 c4 h1.8 r.06 t4", "in" }, { 0.42, "o1 p11 z0 a0 b0 c0 h0 r1 t4", "smooth" } },
		-- a short sentence
		skill1 = { { 0, "o1 p11 a0 b0 c0" }, { 0.28, "o.72 p20 y.1 z.26 a0 b24 c0 h1.3 r0 t1", "out" }, { 0.41, "o1.24 p-4 y.08 z-.38 a1 b-10 c6 h2.3 r.05 t1", "in" }, { 0.52, "o1.16 p0 z-.3 a.5 b-6 c-6 h2 r.24 t1" }, { 0.62, "o1.22 p-3 z-.34 a1 b-9 c6 h1.9 r.44 t1" }, { 0.76, "o1.12 p2 z-.2 a.6 b-4 c-3 h1.6 r.68 t1" }, { 1, "o1 p11 y0 z0 a0 b0 c0 h0 r1 t1", "smooth" } },
		-- everything at once
		skill2 = { { 0, "o1 p11 y0 a0 b0 c0" }, { 0.32, "o.68 p22 y.2 a0 b34 c0 h1.5 r0 t2", "out" }, { 0.45, "o1.36 p-8 y.26 z-.3 a1.1 b-16 c10 h2.8 r.05 t2", "in" }, { 0.7, "o1.32 p-6 y.24 z-.26 a1 b-14 c-10 h2.5 r.36 t2" }, { 1.0, "o1.26 p-3 y.16 z-.18 a.9 b-8 c6 h2.1 r.7 t2" }, { 1.4, "o1 p11 y0 z0 a0 b0 c0 h0 r1 t2", "smooth" } },
		-- the last word
		burst = {
			{ 0, "o1 p11 a0 b0 c0" }, { 0.3, "o.8 p16 y-.12 a.3 b20 c4 h.8", "out" }, { 0.6, "o.84 p14 y.06 a.1 b26 c-4 h1.4" }, { 0.9, "o.8 p12 y.26 a.4 b30 c4 h2" }, { 1.32, "o.3 p6 y.5 a0 b40 c0 h2.8", "in" },
			{ 1.5, "o1.44 y.6 p-8 z-.3 a1.2 b-18 c12 h3.6 r.05", "back" }, { 1.9, "o1.38 y.58 p-6 a1.1 b-14 c-10 h3.4 r.42" }, { 2.1, "o1.3 y.4 p-2 a1 b-8 c8 h2.6 r.64" }, { 2.3, "o.86 y.1 p10 a0 b10 c0 h1.2 r.84", "in" }, { 2.5, "o1 y0 z0 p11 a0 b0 c0 h0 r1", "smooth" },
		},
		open = { cues = { { 0.3, "tighten" }, { 0.86, "snap" }, { 0.94, "scream" } }, { 0, "o1 p11 a0 b0 c0" }, { 0.36, "o.3 y-.36 p15 a0 b36 c0 h.8", "in" }, { 0.6, "o.3 y-.36 l4 a.4 b38 c4 h1.3" }, { 0.78, "o.22 y-.32 l-4 a.1 b40 c-4 h1.7" }, { 0.94, "o1.4 y.9 l0 p-8 a1.2 b-18 c12 h3 r.1", "back" }, { 1.5, "o1.3 y1 p-4 a1 b-12 c-10 h2.8 r.6" }, { 2.5, "o1.24 y1 p-2 a.8 b-10 c4 h2.7 r.9" } },
		close = { cues = { { 0.28, "tighten" }, { 0.34, "shut" } }, { 0, "o1 p11 a0 b0 c0" }, { 0.16, "o1.1 y.1 a.7 b-6 c4", "out" }, { 0.3, "o0 y-.06 p0 a0 b36 c0 h1", "in" }, { 0.7, "o0 a0 b34 c0", "smooth" } },
	})

	-- ───── aura: things it was not supposed to say ─────
	s:aura(function(d, t, c)
		local heat, ring, throw = Binding.drive(c)
		Ink.show(b, d, t, c, { sewn, stamp, censored }, { rank = rank, corner = corner, sign = sign, hot = heat, shine = Dark.SHINE })
		local power = c.power
		local spine, mouth = c.bone("Spine"), c.bone("Grin") * CFrame.new(0, -0.1, 0)
		local hot = math.min(heat, 3)
		-- small letters leak out and climb away
		for i = 1, if d.low then 2 else 4 + rank // 2 do
			local life = 2.6 + rand(i * 3.3) * 1.5
			local turn = t / life + rand(i * 7.1)
			local f, seed = turn % 1, math.floor(turn) * 3.7 + i * 11
			local side = if rand(seed) > 0.5 then 1 else -1
			local at = mouth * CFrame.new(side * (0.5 + 1.7 * f + 0.2 * math.sin(f * 6 + seed)), 0.1 + 1.2 * f * (0.5 + rand(seed + 3)), 0.1) * FLIP * CFrame.Angles(0, 0, 0.4 * math.sin(t * 1.6 + i))
			Ink.letter(d, at, 1 + math.floor(rand(seed + 5) * 10), 0.26 + 0.2 * rand(seed + 1), LINE, power * math.sin(f * math.pi), "neon")
		end
		if throw > 8 then
			-- the thread that held it gives way, stitch by stitch
			for i = 0, if d.low then 3 else 5 do
				local go = math.clamp((ring - 0.12 - i * 0.13) / 0.24, 0, 1)
				if go < 1 then
					local at = spine * CFrame.new(0, 0.95 - i * (if d.low then 0.6 else 0.38), -0.9)
					local off, turn = 1.5 * Ease.outQuad(go), 2.4 * go
					for side = -1, 1, 2 do
						local half = at * CFrame.new(side * (0.2 + off), -0.8 * go * go, 0) * CFrame.Angles(0, 0, side * turn)
						d:box(half, Vector3.new(0.42, 0.09, 0.09), LINE, power * (1 - go), "neon")
					end
				end
			end
		elseif throw > 4.6 then
			if ring > 0.02 and ring < 0.98 then
				for i = 0, if d.low then 2 else 6 do
					local f = math.clamp(ring * 1.7 - i * 0.12, 0, 1)
					if f > 0 and f < 1 then
						local a = i * 2.4
						local at = mouth * CFrame.new(math.cos(a) * 1.5 * f, 0.7 * math.sin(a) * f + 0.5 * f, -0.3 - 1.2 * f) * FLIP * CFrame.Angles(0, 0, math.sin(t * 3 + i) * 0.5)
						Ink.letter(d, at, i + 2, 0.3 + 0.34 * f, LINE, power * math.sin(f * math.pi), "neon")
					end
				end
			end
		elseif throw > 3.6 then
			if ring > 0.02 and ring < 0.97 then
				local f = Ease.outQuad(ring)
				local from, to = mouth.Position, spine * Vector3.new(0, 0.3, -6.6)
				local tall = 0.5 + 1.7 * math.min(1, f * 1.8)
				local at = CFrame.new((from:Lerp(to, math.min(1, f * 1.4))) :: Vector3) * spine.Rotation * CFrame.Angles(0, 0, 0.5 * (1 - f))
				great(d, at, 5, tall * (if ring > 0.7 then (1 - ring) / 0.3 else 1), power)
				if f > 0.7 then
					d:ring(CFrame.new(to) * spine.Rotation * CFrame.Angles(math.pi / 2, 0, 0), 0.8 + 3 * (f - 0.7), 0.16 * (1 - ring), LINE, power * (1 - ring) * 3)
				end
			end
		elseif throw > 1.6 then
			if ring > 0.02 and ring < 0.98 then
				-- a circle of letters runs out from it, the air in front of it bends
				local go = Ease.outCubic(math.clamp(ring * 1.25, 0, 1))
				local fade = power * (1 - math.clamp((ring - 0.7) / 0.28, 0, 1))
				local mid = spine * CFrame.new(0, 0.2, -2.6)
				local r = 0.5 + 4 * go
				local letters = if d.low then 7 else 14
				for i = 1, letters do
					local a = i / letters * math.pi * 2 + ring * 1.4
					local lift = 0.5 * math.sin(i * 2.6) * go
					great(d, mid * CFrame.Angles(0, a, 0) * CFrame.new(0, lift, -r), i * 3, 0.5 + 0.9 * math.min(1, go * 1.4) * (1 - 0.5 * ring), fade)
				end
				for i = 0, if d.low then 0 else 2 do
					local f = math.clamp(go * 1.2 - i * 0.16, 0, 1)
					d:ring(mid * CFrame.new(0, (i - 1) * 0.55, 0), 0.4 + 4.4 * f, 0.1 * (1 - f) + 0.02, if i == 1 then LINE else SOFT, fade * (1 - f * 0.6))
				end
			end
		elseif throw > 0.6 then
			if ring < 0.98 then
				-- four letters, one behind the other. They arrive as one word
				local from, to = mouth.Position, spine * Vector3.new(0, 0.2, -8)
				for i = 0, if d.low then 2 else 3 do
					local f = math.clamp((ring - 0.03 - i * 0.12) / 0.42, 0, 1)
					if f > 0 and f < 1 then
						local e = Ease.outQuad(f)
						local bow: number = math.sin(e * math.pi)
						local at = CFrame.new((from:Lerp(to, e)) :: Vector3) * spine.Rotation * CFrame.new(if i % 2 == 0 then 0.5 * bow else -0.5 * bow, 0.6 * bow, 0)
						great(d, at, i * 2 + 1, 0.4 + 1.5 * math.min(1, f * 2.4), power * math.min(1, (1 - f) * 5))
						d:beam(at.Position + spine:VectorToWorldSpace(Vector3.new(0, 0, 1.6 * (1 - f))), at.Position, 0.34 * (1 - f), LINE, power * 0.7, "neon")
					elseif f >= 1 then
						local h = math.clamp((ring - 0.45 - i * 0.12) / 0.2, 0, 1)
						if h < 1 then
							d:ring(CFrame.new(to) * spine.Rotation * CFrame.Angles(math.pi / 2, 0, 0), 0.5 + 1.9 * Ease.outCubic(h), 0.2 * (1 - h), LINE, power * (1 - h))
						end
					end
				end
			end
		end
		if heat > 1.6 and throw < 0.5 then
			-- the sky fills with everything it has kept to itself, and all of that becomes one letter
			local k = math.clamp((heat - 1.6) / 1.2, 0, 1)
			local gather = math.clamp(ring / 0.1, 0, 1) * (if ring < 0.98 then 1 else 0)
			for i = 1, if d.low then 8 else 20 do
				local a = i * 2.4 + t * 0.2
				local r = 2.6 + 0.26 * i
				local open = math.clamp(k * 2.4 - i * 0.07, 0, 1) * (1 - gather)
				if open > 0.02 then
					local at = spine * CFrame.new(math.cos(a) * r, 1 + math.sin(a) * r * 0.74, 1.3 + 0.08 * i) * FLIP * CFrame.Angles(0, 0, 0.3 * math.sin(t * 3 + i))
					Ink.letter(d, at, i, (0.6 + 0.5 * rand(i * 3)) * open, LINE, power, "neon")
				end
			end
			if ring > 0.02 and ring < 0.98 then
				local down = math.clamp((ring - 0.05) / 0.16, 0, 1) ^ 2
				local fade = power * k * (1 - math.clamp((ring - 0.66) / 0.3, 0, 1))
				local at = spine * CFrame.new(0, lerp(6.4, 1.2, down), -4.4)
				great(d, at * CFrame.new(0.1 * math.sin(t * 70) * math.max(0, 1 - ring * 2.4), 0, 0), 9, 5.4, fade)
				if down >= 1 then
					local go = Ease.outCubic(math.clamp((ring - 0.21) / 0.4, 0, 1))
					for i = 0, if d.low then 0 else 2 do
						d:ring(spine * CFrame.new(0, -1.1 + 0.1 * i, -4.4), (1.2 + 5 * go) * (1 - 0.2 * i), 0.3 * (1 - go), LINE, fade * (1 - go * 0.7))
					end
				end
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), if throw > 0.5 then 0 else ring, 2.6 + hot * 0.4, Dark.SOFT, LINE)
		Binding.glow(d, c, LINE, heat * 0.7 + 0.08, power)
	end)
end
