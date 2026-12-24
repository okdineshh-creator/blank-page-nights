--!strict
-- The Blank Book: plain white, with a broken ring of ink behind it. Every five levels the drawing on it gets further, and the ring closes at twenty.
-- Habit: its quill keeps starting your story, reads it back, and wipes it away. Shut, it taps the cover and waits.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Ease = Kit.Ease

local INK, VIOLET, LILAC, GOLD, PAPER = Color3.fromHex("1A1526"), Color3.fromHex("8E75FF"), Color3.fromHex("C9BBFF"), Color3.fromHex("FFD25E"), Color3.fromHex("F2EEE4")

-- ───── what the pages show ─────
-- somebody drew an ink knight in the margin. The knight has been busy ever since
local function doodle(p: Ink.Pen, k: number, t: number)
	local x = (t / 1.8) % 1
	local cut = math.clamp((x - 0.42) / 0.1, 0, 1) -- the blow falls
	local back = math.clamp((x - 0.76) / 0.2, 0, 1)
	local lunge = 0.2 * (cut - back)
	local a = math.rad(118 - 150 * (cut - back) + math.sin(t * 5) * 6)
	local kx, up = -0.4 + lunge, math.abs(math.sin(t * 6)) * 0.05
	p:line(-0.95, -0.9, 0.95, -0.9, 0.09, LILAC, k)
	p:petal(kx - 0.04, 0.24 + up, 0.95 * k, 0.42, 218 + math.sin(t * 7) * 9 - lunge * 60, VIOLET, 1, 0.006)
	p:line(kx - 0.06, -0.3 + up, kx - 0.22 - lunge, -0.84, 0.17, INK, k, 0.012)
	p:line(kx + 0.06, -0.3 + up, kx + 0.2 + lunge * 0.6, -0.84, 0.17, INK, k, 0.012)
	p:oval(kx, -0.06 + up, 0.44 * k, 0.72 * k, 0, INK, 1, 0.014)
	p:petal(kx - 0.04, 0.66 + up, 0.62 * k, 0.24, 138 + math.sin(t * 8) * 12, VIOLET, 1, 0.012)
	p:oval(kx + 0.02, 0.5 + up, 0.54 * k, 0.52 * k, 0, INK, 1, 0.02)
	p:line(kx + 0.04, 0.5 + up, kx + 0.24, 0.5 + up, 0.1, GOLD, k, 0.045, "neon")
	-- the sword, and the stroke it leaves
	local hx, hy = kx + 0.22, 0.02 + up
	local cx, sy = math.cos(a), math.sin(a)
	if x > 0.42 and x < 0.72 then
		p:arc(hx, hy, 0.82, 110, -28, 5, 0.2, VIOLET, cut, 1 - math.clamp((x - 0.52) / 0.2, 0, 1), 0.018, "neon")
	end
	p:line(hx, hy, hx + cx * 0.95 * k, hy + sy * 0.95 * k, 0.12, INK, 1, 0.026)
	p:line(hx + cx * 0.2 - sy * 0.15, hy + sy * 0.2 + cx * 0.15, hx + cx * 0.2 + sy * 0.15, hy + sy * 0.2 - cx * 0.15, 0.1, GOLD, k, 0.03)
	-- the blot jumps, falls in two, and drips together again
	if x < 0.46 then
		local go = x / 0.46
		local jump = math.sin(go * math.pi * 2) * 0.24
		local bx, by = 0.78 - 0.34 * go, -0.62 + math.max(0, jump)
		local fat = 1 + jump * 0.6
		p:oval(bx, by, 0.52 / fat * k, 0.5 * fat * k, 0, INK, 1, 0.012)
		for i = -1, 1, 2 do
			p:oval(bx - 0.06 + i * 0.09, by + 0.07, 0.1, 0.14, 0, PAPER, k, 0.04)
		end
	else
		local go = (x - 0.46) / 0.54
		for i = -1, 1, 2 do
			local far = math.sin(math.min(go * 1.5, 1) * math.pi) * 0.34
			p:oval(0.56 + 0.22 * go + i * far * 0.6, -0.68 + far * (1.2 + i * 0.3), 0.32 * k, 0.36 * k, i * 40 * go, INK, 1, 0.012)
		end
	end
end

-- what it earns, seen from the page side: corners from level 5, small things that rise from level 10
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	-- blots, dried in gold at level 15
	local color = if rank >= 3 then GOLD elseif rank >= 2 then VIOLET else INK
	p:oval(x - out * 0.06, y - up * 0.06, 0.4, 0.36, 0, color)
	p:oval(x - out * 0.4, y - up * 0.02, 0.22, 0.2, 0, INK)
	p:oval(x - out * 0.02, y - up * 0.38, 0.17, 0.2, 0, INK)
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	-- letters that would rather be read aloud
	local cf = at * CFrame.Angles(0, 0, math.sin(t * 2 + i) * 0.3)
	local color, mat = if i % 2 == 0 then VIOLET else INK, if i % 2 == 0 then nil else "smooth"
	d:box(cf, Vector3.new(w * 0.2, w, 0.05), color, a, mat)
	d:box(cf * CFrame.new(w * 0.24, w * (0.4 - 0.3 * (i % 3)), 0), Vector3.new(w * 0.52, w * 0.18, 0.05), color, a, mat)
	d:box(cf * CFrame.new(-w * 0.16, -w * 0.42 + w * 0.3 * (i % 2), 0), Vector3.new(w * 0.42, w * 0.18, 0.05), color, a, mat)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local inked, trimmed, gilded, done = rank >= 1, rank >= 2, rank >= 3, rank >= 4
	s:palette({
		white = "DDD8CC", whitePale = "E9E5DB", whiteShade = "BEB7AA", pencil = "7F99CC", ink = "1A1526", inkPale = "4A3D73", gold = "E3A22F", goldPale = "FFE08E", violet = "7B5FE8", fill = "2B2162",
		line = if gilded then "F0B43A" elseif inked then "1A1526" else "7F99CC", trim = if gilded then "E3A22F" else "1A1526", nib = if gilded then "F0B43A" elseif inked then "1A1526" else "7F99CC",
		feather = "E4DFD8", featherShade = "B9B1C9",
		page = "DDD6C6", pageEdge = "B8AE98", pageLine = "C3BAA8",
	})
	local b = Binding.new(s, { w = 1.72, thick = 0.5, pw = 1.42, ph = 2.12, lean = 16, leaves = { 0.985, 0.9, -0.9, -0.985 } })
	local flat: any = { shadow = false, line = false }
	local flat2: any = { shadow = false, line = false, d = 2 }
	local wet: any = { mat = "metal" } -- ink that has not dried
	local shiny: any = if gilded then { mat = "metal", shadow = false } else flat

	b:both(function(p, side)
		-- a white board with round corners, and nothing else
		p:plate(0, -1.25, 1.5, 1.25, 0.05, 0.13, "white")
		p:plate(0.1, -1.05, 1.7, 1.05, 0.05, 0.13, "white")
		p:disc(1.5, 1.05, 0.4, 0.05, 0.13, "white")
		p:disc(1.5, -1.05, 0.4, 0.05, 0.13, "white")
		p:rod(0.12, -1.25, 0.12, 1.25, 0.08, 0.17, "whiteShade", { shadow = false })
		local x, y = 0.92, 0.06
		-- guide lines, never rubbed out
		if not done then
			local faint: any = { shadow = false, line = false, d = if inked then 2 else 1 }
			p:bar(x, -1.12, x, 1.18, 0.022, 0.18, 0.012, "pencil", faint)
			p:bar(0.22, y, 1.66, y, 0.022, 0.18, 0.012, "pencil", faint)
			p:bar(0.3, -0.86, 1.56, 1.02, 0.018, 0.18, 0.012, "pencil", flat2)
			p:bar(0.3, 1.0, 1.56, -0.9, 0.018, 0.18, 0.012, "pencil", flat2)
			for i = 0, 3 do
				p:bar(0.36 + i * 0.14, 1.1, 0.36 + i * 0.14, 1.18, 0.018, 0.18, 0.012, "pencil", { shadow = false, line = false, d = 3 })
			end
		end
		if inked then
			-- the frame, drawn by a hand that was in a hurry
			for _, q in { { 0.24, 1.09, 1.64, 1.12 }, { 0.26, -1.1, 1.62, -1.07 }, { 0.31, -1.18, 0.29, 1.17 }, { 1.57, -1.15, 1.59, 1.16 } } do
				p:bar(q[1], q[2], q[3], q[4], 0.05, 0.18, 0.02, "line", { mat = shiny.mat, shadow = false, line = false })
			end
		end
		if done then
			-- filled in at last
			p:plate(0.33, -1.05, 1.55, 1.07, 0.17, 0.02, "fill", { mat = "cloth", shadow = false, line = false })
			for i = 0, 11 do
				local a = math.rad(i * 30 + 15)
				local far = if i % 2 == 0 then 1.02 else 0.86
				p:shard(x + math.cos(a) * 0.6, y + math.sin(a) * 0.6, x + math.cos(a) * math.min(far, 0.6 / math.max(0.01, math.abs(math.cos(a)))), y + math.sin(a) * far, 0.1, 0.19, "goldPale", { mat = "neon", shadow = false, d = 2 })
			end
		end
		-- circle, then the nib of a pen inside it
		local thin = if gilded then 0.1 elseif trimmed then 0.09 elseif inked then 0.055 else 0.03
		p:disc(x, y, 1.16, 0.185, 0.025, "line", shiny)
		p:disc(x, y, 1.16 - thin * 2, 0.195, 0.03, if done then "ink" else "whitePale", flat)
		local function nib(grow: number, z: number, color: string, o: any)
			p:tri({ x - 0.21 * grow, y + 0.06 }, { x + 0.21 * grow, y + 0.06 }, { x, y - 0.46 * (0.4 + 0.6 * grow) }, z, 0.03, color, o)
			p:plate(x - 0.21 * grow, y + 0.05, x + 0.21 * grow, y + 0.24, z, 0.03, color, o)
			p:disc(x, y + 0.24, 0.42 * grow, z, 0.03, color, o)
		end
		nib(1, 0.225, "nib", shiny)
		if not trimmed then
			nib(if inked then 0.7 else 0.82, 0.24, "whitePale", flat) -- only the outline so far
		end
		local slit: any = if trimmed and not gilded then { mat = "neon", shadow = false, line = false } else flat
		local slitColor = if gilded then "ink" elseif trimmed then "violet" else "line"
		p:bar(x, y - 0.36, x, y + 0.1, 0.035, 0.26, 0.02, slitColor, slit)
		p:disc(x, y + 0.14, 0.14, 0.26, 0.02, slitColor, slit)
		if trimmed then
			-- bound along the edge
			p:rod(0.1, 1.25, 1.5, 1.25, 0.12, 0.05, "trim", wet)
			p:rod(0.1, -1.25, 1.5, -1.25, 0.12, 0.05, "trim", wet)
			p:rod(1.7, -1.05, 1.7, 1.05, 0.12, 0.05, "trim", wet)
			p:arc(1.5, 1.05, 0.2, 0, 90, 3, 0.12, 0.05, 0.13, "trim", { mat = "metal", d = 2 })
			p:arc(1.5, -1.05, 0.2, -90, 0, 3, 0.12, 0.05, 0.13, "trim", { mat = "metal", d = 2 })
		end
	end)

	-- spine
	s:cyl("Spine", 0.56, 2.5, { 0, 0, 0.08 }, "white")
	for i, y in { 0.86, 0.3, -0.3, -0.86 } do
		if trimmed then
			s:cyl("Spine", 0.64, 0.12, { 0, y, 0.08 }, "trim", { mat = "metal", d = if i == 1 or i == 4 then 1 else 2 })
		else
			s:cyl("Spine", 0.575, 0.03, { 0, y, 0.08 }, "line", { shadow = false, line = false, d = 2 })
		end
	end
	if trimmed then
		s:cyl("Spine", 0.62, 0.1, { 0, 1.24, 0.08 }, "trim", wet)
		s:cyl("Spine", 0.62, 0.1, { 0, -1.24, 0.08 }, "trim", wet)
	end

	-- the ring: one stroke of a big flat brush. It starts fat and wet, splits into hairs and runs dry before it gets round
	s:bone("Ring", "Spine", { 0, 0, 0.04 })
	local q = Binding.pen(s, "Ring", 1)
	local sweep = ({ 205, 245, 290, 332, 360 })[rank + 1]
	local start = -64
	local R = 2.42
	-- a piece of the stroke, from and to in parts of the whole
	local function stroke(from: number, to: number, r: number, w0: number, w1: number, z: number, th: number, color: string, o: any)
		local n = math.max(1, math.ceil(sweep * (to - from) / 15))
		for i = 1, n do
			local a, c = start + sweep * (from + (to - from) * (i - 1) / n), start + sweep * (from + (to - from) * i / n)
			q:arc(0, 0, r, a, c, 1, w0 + (w1 - w0) * (i - 0.5) / n, z, th, color, o)
		end
	end
	local function at(degrees: number, r: number): (number, number)
		return math.cos(math.rad(degrees)) * r, math.sin(math.rad(degrees)) * r
	end
	if done then
		stroke(0, 1, R, 0.34, 0.34, -0.05, 0.1, "ink", { mat = "metal", d = 2 })
		stroke(0, 1, R, 0.15, 0.15, -0.075, 0.15, "gold", { shadow = false })
		stroke(0, 1, R, 0.035, 0.035, -0.09, 0.18, "goldPale", { mat = "neon", shadow = false, line = false, d = 2 })
	else
		stroke(0, 0.66, R, 0.46, 0.34, -0.05, 0.1, "ink", wet)
		for _, h in { { 0.115, 0.9, 0.11 }, { 0.0, 1, 0.09 }, { -0.105, 0.84, 0.1 } } do
			stroke(0.64, h[2], R + h[1], h[3], 0.03, -0.045, 0.09, "ink", if h[1] == 0 then wet else { mat = "metal", d = 2, shadow = false })
		end
		if gilded then
			stroke(0.03, 0.97, R, 0.09, 0.05, -0.07, 0.14, "gold", { shadow = false, d = 2 })
		else
			-- a violet shine on the wet edge, so the ring shows at night
			stroke(0.01, 0.62, R - 0.215, 0.035, 0.015, -0.06, 0.12, "violet", { mat = "neon", shadow = false, line = false, d = 2 })
		end
		-- where the brush came down
		local px, py = at(start, R)
		q:disc(px, py, 0.5, -0.05, 0.1, "ink", wet)
		for i, m in { { -9, 2.3, 0.2 }, { -14, 2.66, 0.14 }, { 6, 2.8, 0.16 }, { -20, 2.44, 0.1 } } do
			local x, y = at(start + m[1], m[2])
			q:dome(x, y, m[3], -m[3] / 2, m[3], "ink", { mat = "metal", d = if i == 1 then 1 else 2, shadow = false })
		end
	end
	-- it drips, but upward: a wet foot, a thread, a round drop
	for i, m in { { 22, 0.5, 0.17 }, { 49, 0.78, 0.22 }, { 78, 0.4, 0.15 }, { 104, 0.62, 0.19 } } do
		local x, y = at(m[1], R)
		local o: any = { mat = "metal", shadow = false, d = if i == 2 then 1 else 2 }
		local color = if gilded then "gold" else "ink"
		q:oval(x - 0.17, y + 0.14, x + 0.17, y + 0.14, 0.2, -0.06, 0.12, "ink", o)
		q:rod(x, y + 0.1, x, y + m[2], 0.055, 0, color, o)
		q:oval(x, y + m[2] - m[3] * 0.6, x, y + m[2] + m[3] * 0.7, m[3], -m[3] / 2, m[3], color, o)
	end

	-- quill: the point is at the bone, the feather stands above it. Hand carries it, Quill tilts it
	s:bone("Hand", "Book", { 0, 0, 0 })
	s:bone("Quill", "Hand", { 0, 0, 0 })
	s:curve("Quill", { { 0, 0.26, 0, 0.06 }, { 0.02, 0.9, 0, 0.075 }, { 0.12, 1.6, 0, 0.06 }, { 0.34, 2.24, 0, 0.03 } }, 4, "featherShade")
	local f = Binding.pen(s, "Quill", 1)
	f:spike(0, 0.34, 0, 0, 0.13, 0, if inked then "gold" else "ink", wet)
	s:cyl("Quill", 0.12, 0.1, { 0, 0.36, 0 }, if inked then "gold" else "ink", { mat = "metal", d = 2, shadow = false })
	f:oval(0.02, 0.5, 0.16, 1.5, 0.36, -0.025, 0.05, "feather")
	f:oval(0.08, 0.86, 0.38, 1.98, 0.44, -0.03, 0.05, "feather")
	f:oval(0.2, 1.42, 0.56, 2.36, 0.34, -0.035, 0.07, "ink")
	f:oval(0.44, 1.98, 0.64, 2.42, 0.15, -0.04, 0.085, if gilded then "gold" else "violet", { mat = if gilded then "metal" else "neon", d = 2, shadow = false })
	for i, k in { 0.74, 0.98, 1.22 } do
		f:bar(0.03 + i * 0.03, k, 0.25 + i * 0.05, k + 0.2, 0.022, -0.035, 0.07, "featherShade", { d = 2, shadow = false, line = false })
		f:bar(0.02 + i * 0.03, k + 0.06, -0.12 + i * 0.03, k + 0.22, 0.022, -0.035, 0.07, "featherShade", { d = 2, shadow = false, line = false })
	end

	s:bone("Word", "Book", { 0, 0, 0 }) -- no shape: x is how many lines have been written, above 3 they fly away

	-- the pages have faint rules and one crossed-out beginning
	for _, i in { 2, 3 } do
		b:write(i, { { 0.8, 0.12, 0.94 }, { 0.48, 0.12, 0.94 }, { 0.16, 0.12, 0.94 }, { -0.16, 0.12, 0.94 }, { -0.48, 0.12, 0.94 }, { -0.8, 0.12, 0.94 } }, "pageLine", { high = 0.02, d = 3 })
	end

	-- ───── animation ─────
	-- spark: x ink, y ring (0 to 1), z how wide the quill cuts
	local ROWS = { { 0.56, 0.16, 0.9 }, { 0.12, 0.16, 0.9 }, { -0.32, 0.16, 0.62 } }
	local function spotOn(row: number, p: number): { number }
		local r = ROWS[row]
		return b:onPage(-1, r[2] + (r[3] - r[2]) * p, r[1], 0.13)
	end
	local WRITE = { -26, 0, 24 }
	-- quill at a place (as the reader sees it), tilted
	local function pen(o: any, at: { number }, tilt: { number }?, turn: number?): any
		o.Hand = b:free(o.open, at)
		o.Quill = tilt or WRITE
		if turn then
			o.Ring = b:mid(o.open, { 0, 0, turn })
		end
		return o
	end
	local function off(row: number, p: number): { number } -- just above the paper
		local v = spotOn(row, p)
		return { v[1], v[2] + 0.1, v[3] - 0.24 }
	end
	local waves: { { any } } = { { "Book", "y", 0.1, 4 }, { "Book", "ry", 3, 8 }, { "CoverF", "ry", 2, 4, 0.1 }, { "CoverB", "ry", -2, 4, 0.1 }, { "Quill", "rz", 4, 0.27 }, { "Quill", "rx", 3, 0.36 } }
	local function word(n: number): any
		return { 0, 0, 0, x = n, y = 0, z = 0 }
	end
	-- it writes three lines, admires them, and flicks the page over
	b:film("idle", { length = 8, loop = true, cues = { { 0.45, "write" }, { 2.05, "write" }, { 3.65, "write" } }, waves = waves }, Ink.turning(b, 8, {
		{ 0, pen({ pitch = 12, Word = word(0) }, { -0.4, 0.9, -1.1 }, { -8, 0, 12 }, 0) }, { 0.4, pen({ Word = word(0) }, spotOn(1, 0)), e = "smooth" }, { 1.0, pen({ Word = word(0.5) }, spotOn(1, 0.5)) }, { 1.6, pen({ Word = word(1) }, spotOn(1, 1)) }, { 1.8, pen({}, off(1, 0.5)), e = "out" }, { 2.0, pen({ Word = word(1) }, spotOn(2, 0)), e = "in" }, { 2.6, pen({ Word = word(1.5) }, spotOn(2, 0.5)) }, { 3.2, pen({ Word = word(2) }, spotOn(2, 1)) }, { 3.4, pen({}, off(2, 0.5)), e = "out" }, { 3.6, pen({ Word = word(2) }, spotOn(3, 0)), e = "in" }, { 4.3, pen({ Word = word(3) }, spotOn(3, 1)) },
		{ 4.8, pen({ pitch = 9 }, { -1.55, 0.7, -1.25 }, { 6, 0, -14 }), e = "back" }, { 5.4, pen({}, { -1.5, 0.78, -1.25 }, { 10, 0, 20 }), e = "smooth" }, { 5.8, pen({ pitch = 9, Word = word(3) }, { -1.7, 0.6, -1.2 }, { 0, 0, 46 }), e = "smooth" }, { 6.05, pen({ pitch = 14, roll = -3 }, { 0.3, 0.1, -1.0 }, { 0, 0, -38 }), e = "in" }, { 6.79, { Word = { 0, 0, 0, x = 0, y = 0, z = 0, e = "hold" } } }, { 7.2, pen({ pitch = 12, roll = 0 }, { -0.2, 0.8, -1.15 }, { -4, 0, -6 }), e = "smooth" }, { 8, pen({ pitch = 12, Word = word(0) }, { -0.4, 0.9, -1.1 }, { -8, 0, 12 }, 0), e = "smooth" },
	}, { { 6.0, 1, 0.78 } }))
	-- taps, taps, taps, and draws circles in the air
	b:film("rest", { length = 5, loop = true, waves = { { "Book", "y", 0.08, 5 }, { "Book", "ry", 4, 5 }, { "Quill", "rz", 3, 1.25 } } }, {
		{ 0, pen({ open = 0 }, { -0.2, 0.3, -0.95 }, { -18, 0, 20 }, 0) }, { 0.7, pen({ open = 0 }, { 0.1, 0.1, -0.7 }, { -22, 0, 20 }), e = "smooth" }, { 0.8, pen({ open = 0 }, { 0.1, 0.06, -0.5 }, { -30, 0, 20 }), e = "in" }, { 1.0, pen({ open = 0 }, { 0.1, 0.1, -0.7 }, { -18, 0, 20 }), e = "out" }, { 1.1, pen({ open = 0 }, { 0.1, 0.06, -0.5 }, { -30, 0, 20 }), e = "in" }, { 1.3, pen({ open = 0 }, { 0.1, 0.1, -0.7 }, { -18, 0, 20 }), e = "out" }, { 1.4, pen({ open = 0 }, { 0.1, 0.06, -0.5 }, { -30, 0, 20 }), e = "in" }, { 1.8, pen({ open = 0 }, { 0.1, 0.5, -0.9 }, { -10, 0, 16 }), e = "out" },
		{ 2.2, pen({ open = 0 }, { 0.5, 0.2, -0.95 }, { -10, 0, 4 }), e = "smooth" }, { 2.6, pen({ open = 0 }, { 0.1, -0.2, -0.95 }, { -10, 0, 14 }), e = "smooth" }, { 3.0, pen({ open = 0 }, { -0.4, 0.1, -0.95 }, { -10, 0, 26 }), e = "smooth" }, { 3.5, pen({ open = 0 }, { -0.1, 0.5, -0.95 }, { -10, 0, 14 }), e = "smooth" }, { 4.1, pen({ open = 0 }, { 0.1, 0.42, -1 }, { 0, 0, -10 }), e = "smooth" }, { 5, pen({ open = 0 }, { -0.2, 0.3, -0.95 }, { -18, 0, 20 }, 0), e = "smooth" },
	})
	-- the quill drops in first and pulls the book up after it
	b:film("appear", { length = 1.35, fade = 0 }, {
		{ 0, pen({ open = 0, y = -5, pitch = 0, spark = { 0.6, 0, 0 } }, { 0, 9.4, -0.8 }, { 0, 0, 0 }, -200) }, { 0.24, pen({ open = 0, y = -5, spark = { 0.8, 0, 0 } }, { 0, 4.4, -0.8 }, { -10, 0, 0 }, -200), e = "in" }, { 0.36, pen({ open = 0, y = -5, spark = { 1, 0, 0 } }, { 0, 4.6, -0.8 }, { -20, 0, -20 }, -200), e = "out" }, { 0.74, pen({ open = 0, y = 0.4, spark = { 1.8, 0.03, 0 } }, { 0.2, 1.6, -0.9 }, { 10, 0, 30 }, -40), e = "back" }, { 1.0, pen({ open = 1.12, y = 0, pitch = 2, spark = { 1.4, 0.6, 0 } }, { -1.2, 0.8, -1.2 }, { 0, 0, 40 }, 20), e = "back" }, { 1.35, pen({ open = 1, pitch = 12, spark = { 0, 1, 0 } }, { -0.4, 0.9, -1.1 }, { -8, 0, 12 }, 0), e = "smooth" },
	})
	-- one cut, corner to corner
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, pen({ open = 1, pitch = 12 }, { -0.4, 0.9, -1.1 }, { -8, 0, 12 }, 0) }, { 0.07, pen({ open = 1, pitch = 17, roll = 4 }, { -1.5, 1.4, -0.9 }, { 10, 0, 64 }, 8), e = "out" }, { 0.16, pen({ open = 1.06, pitch = 5, roll = -5, z = -0.12, spark = { 1.2, 0.15, 1 } }, { 1.5, -0.7, -1.3 }, { 0, 0, -58 }, -16), e = "in" }, { 0.26, pen({ open = 1.04, pitch = 8, roll = -3, spark = { 1, 0.6, 1 } }, { 1.6, -0.6, -1.2 }, { 0, 0, -50 }, -12) }, { 0.42, pen({ open = 1, pitch = 12, roll = 0, spark = { 0, 1, 0 } }, { -0.4, 0.9, -1.1 }, { -8, 0, 12 }, 0), e = "smooth" },
	})
	-- throws a blot like a spear
	b:film("skill1", { length = 1, hit = 0.42, fade = 0.05 }, {
		{ 0, pen({ open = 1, pitch = 12 }, { -0.4, 0.9, -1.1 }, { -8, 0, 12 }, 0) }, { 0.24, pen({ open = 0.94, pitch = 24, z = 0.2, spark = { 1, 0, 0 } }, { -0.3, 1.5, 0.2 }, { 66, 0, 10 }, 40), e = "out" }, { 0.4, pen({ open = 1.18, pitch = -10, z = -0.3, spark = { 2.2, 0.03, 0 } }, { 0, 0.3, -2.3 }, { 84, 0, 0 }, -70), e = "in" }, { 0.6, pen({ open = 1.12, pitch = -4, z = -0.2, spark = { 1.8, 0.42, 0 } }, { 0, 0.4, -2.0 }, { 74, 0, 6 }, -84), e = "smooth" }, { 1, pen({ open = 1, pitch = 12, spark = { 0, 1, 0 } }, { -0.4, 0.9, -1.1 }, { -8, 0, 12 }, 0), e = "smooth" },
	})
	-- strikes the whole line through
	b:film("skill2", { length = 1.35, hit = 0.45, fade = 0.06 }, {
		{ 0, pen({ open = 1, pitch = 12 }, { -0.4, 0.9, -1.1 }, { -8, 0, 12 }, 0) }, { 0.28, pen({ open = 1, pitch = 14, yaw = 24, spark = { 1, 0, 0 } }, { 2.5, 0.2, -1.2 }, { 0, 0, -70 }, 30), e = "out" }, { 0.36, pen({ open = 1, pitch = 14, yaw = 26, spark = { 1.2, 0, 0 } }, { 2.6, 0.2, -1.2 }, { 0, 0, -74 }, 34) }, { 0.52, pen({ open = 1.14, pitch = 4, yaw = -26, z = -0.2, spark = { 2, 0.03, 2 } }, { -2.5, 0.2, -1.5 }, { 0, 0, 74 }, -120), e = "in" }, { 0.86, pen({ open = 1.08, pitch = 8, yaw = -16, spark = { 1.8, 0.4, 2 } }, { -2.4, 0.3, -1.4 }, { 0, 0, 60 }, -150), e = "smooth" }, { 1.35, pen({ open = 1, pitch = 12, yaw = 0, spark = { 0, 1, 0 } }, { -0.4, 0.9, -1.1 }, { -8, 0, 12 }, -360), e = "smooth" },
	})
	-- writes as fast as it can, looks at it, shuts the book, and starts everything over
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08 }, {
		{ 0, pen({ open = 1, pitch = 12, Word = word(0) }, spotOn(1, 0), nil, 0) }, { 0.16, pen({ Word = word(1), y = 0.1, spark = { 0.6, 0, 0 } }, spotOn(1, 1), nil, 20) }, { 0.2, pen({ Word = word(1) }, spotOn(2, 0), nil, 26) }, { 0.36, pen({ Word = word(2), y = 0.2, spark = { 1, 0, 0 } }, spotOn(2, 1), nil, 50) }, { 0.4, pen({ Word = word(2) }, spotOn(3, 0), nil, 60) }, { 0.54, pen({ open = 1, Word = word(3), y = 0.3, spark = { 1.4, 0, 0 } }, spotOn(3, 1), nil, 90) }, { 0.76, pen({ open = 1.02, pitch = 9, y = 0.4, Word = word(3) }, { -0.5, 1.1, -1.3 }, { 0, 0, -12 }, 110), e = "back" }, { 0.9, pen({ open = 1, Word = word(3), y = 0.42 }, { -0.5, 1.15, -1.3 }, { 0, 0, 16 }, 120), e = "smooth" },
		{ 1.1, pen({ open = 0, y = 0.5, pitch = 0, spark = { 1.8, 0, 0 }, Word = word(0) }, { 0, 1.7, -0.3 }, { 0, 0, 0 }, 180), e = "in" }, { 1.34, pen({ open = 0, y = 0.44, spark = { 1.8, 0, 0 } }, { 0, 1.8, -0.3 }, { 0, 0, 0 }, 180) }, { 1.48, pen({ open = 1.3, y = 0.7, pitch = -8, z = -0.3, spark = { 3.4, 0.03, 0 } }, { 0, 1.9, -1 }, { 0, 0, 180 }, 340), e = "back" }, { 1.84, pen({ open = 1.2, y = 0.66, pitch = -3, z = -0.2, spark = { 3.2, 0.5, 0 } }, { 0, 2.2, -1 }, { 0, 0, 540 }, 460), e = "smooth" }, { 2.14, pen({ open = 1.06, y = 0.3, pitch = 6, spark = { 1.6, 0.9, 0 } }, { -0.4, 1.4, -1.2 }, { 0, 0, 700 }, 600), e = "smooth" }, { 2.5, pen({ open = 1, y = 0, z = 0, pitch = 12, spark = { 0, 1, 0 }, Word = word(0) }, { -0.4, 0.9, -1.1 }, { -8, 0, 732 }, 720), e = "smooth" },
	})
	-- goes once round the ring, then stands over the page, ready for the last word
	b:film("open", { length = 2.5, hold = true, fade = 0.1 }, {
		{ 0, pen({ open = 1, pitch = 12 }, { -0.4, 0.9, -1.1 }, { -8, 0, 12 }, 0) }, { 0.28, pen({ open = 0.7, y = -0.4, pitch = 8, spark = { 1, 0, 0 } }, { 1.2, -1.6, -0.9 }, { 0, 0, 200 }, 30), e = "smooth" }, { 0.5, pen({ open = 1.0, y = 0.4, pitch = 4, spark = { 1.6, 0, 0 } }, { 2.4, 0, -0.7 }, { 0, 0, 270 }, 90) }, { 0.72, pen({ open = 1.24, y = 1.0, pitch = -2, spark = { 2.6, 0.04, 0 } }, { 0, 2.4, -0.7 }, { 0, 0, 360 }, 180) }, { 0.94, pen({ open = 1.16, y = 1.1, pitch = 0, spark = { 2.8, 0.4, 0 } }, { -2.4, 0, -0.7 }, { 0, 0, 450 }, 270) }, { 1.16, pen({ open = 1.14, y = 1.12, spark = { 3, 0.7, 0 } }, { 0, -2.4, -0.7 }, { 0, 0, 540 }, 330) }, { 1.5, pen({ open = 1.16, y = 1.16, pitch = 0, spark = { 3, 0.9, 0 } }, { 0, 1.5, -1.3 }, { 0, 0, 720 }, 360), e = "smooth" }, { 1.8, pen({ open = 1.24, y = 1.2, pitch = -3, spark = { 3.3, 0.96, 0 } }, { 0, 0.7, -1.2 }, { -6, 0, 720 }, 364), e = "in" }, { 2.5, pen({ open = 1.2, y = 1.2, pitch = 0, spark = { 3.2, 1, 0 } }, { 0, 0.86, -1.25 }, { -4, 0, 724 }, 390), e = "smooth" },
	})
	b:film("close", { length = 0.7, hold = true, fade = 0.05 }, { { 0, pen({ open = 1, pitch = 12 }, { -0.4, 0.9, -1.1 }, { -8, 0, 12 }, 0) }, { 0.2, pen({ open = 1.04, pitch = 14 }, { -0.8, 1.5, -1 }, { 0, 0, -20 }, -10), e = "out" }, { 0.44, pen({ open = 0, y = -0.06, pitch = 0 }, { -0.4, 0.9, -0.8 }, { 0, 0, 30 }, 6), e = "in" }, { 0.7, pen({ open = 0, y = 0 }, { -0.2, 0.3, -0.95 }, { -18, 0, 20 }, 0), e = "smooth" } })

	-- ───── aura: handwriting, and ink that falls up ─────
	local UP = CFrame.Angles(math.pi / 2, 0, 0)
	-- the same three lines every time; the wobble is the writing
	local rest = b.long[2] + b.long[3]
	local unit = rest * 0.45
	local LINES: { { { number } } } = {}
	for row, r in ROWS do
		LINES[row] = {}
		for i = 0, 12 do
			local out = (r[2] + (r[3] - r[2]) * i / 12) * (b.long[1] + rest)
			LINES[row][i + 1] = { (out - b.long[1] - rest * 0.53) / unit, (r[1] + (if i % 2 == 0 then 0.09 else -0.06) * (0.35 + 0.9 * Ease.rand(row * 7 + i))) / unit }
		end
	end
	s:aura(function(d, t, c)
		local ink, ring, cut = Binding.drive(c)
		local power = c.power
		local spine, book = c.bone("Spine"), c.bone("Book")
		local tip = c.bone("Quill").Position
		local words = book:PointToObjectSpace(c.bone("Word").Position).X
		-- the knight in the margin, and what has been written so far. The next page is always blank
		local old = true
		Ink.show(b, d, t, c, { function(l: Ink.Pen, r: Ink.Pen, k: number, at: number)
			doodle(l, k, at)
			l:words(1.42, k * 2, 3, INK)
			l:words(-1.36, k * 2 - 1, 8, INK)
			for row, points in if old then LINES else {} do
				local done2 = math.clamp(words - row + 1, 0, 1)
				if done2 > 0.01 then
					r:trace(points, 0.12, INK, done2)
				end
			end
			old = false
		end }, { rank = rank, corner = corner, sign = sign, hot = ink, shine = VIOLET })
		-- ink falls up from the ring
		local round = c.bone("Ring")
		for i = 1, if d.low then 3 else 6 + math.floor(math.min(ink, 3) * 2) do
			local x = (t * (0.3 + 0.14 * math.min(ink, 3)) + i * 0.618) % 1
			local a = math.rad(20 + 140 * Ease.rand(i * 5.7))
			local at = (round * CFrame.new(math.cos(a) * 2.42, math.sin(a) * 2.42, 0)).Position
			local up = 0.2 + x * x * (1.4 + 0.5 * math.min(ink, 3))
			d:ball(at + Vector3.new(0, up, 0), Vector3.new(0.1, 0.14 + 0.24 * x, 0.1), if done then GOLD elseif i % 3 == 0 then VIOLET else INK, math.min(1, x * 8) * (1 - x) * power, if done or i % 3 == 0 then nil else "smooth")
		end
		-- the point of the quill leaves light behind
		d:ball(tip, 0.13 + 0.06 * math.min(ink, 2), if gilded then GOLD else VIOLET, 0.9 * power)
		if cut > 0.02 and ring > 0.01 and ring < 0.98 then
			local fade = (1 - ring) * power
			if cut < 1.5 then
				-- a crescent from corner to corner
				local cf = spine * CFrame.new(0.4, 0.4, -1.3) * CFrame.Angles(0, 0, math.rad(-38)) * UP
				d:ring(cf, 1.9, 0.5 * (1 - ring), INK, fade, 150)
				d:ring(cf, 2.1, 0.09, if gilded then GOLD else VIOLET, fade, 130)
			else
				-- one long stroke, straight through
				local from = (spine * CFrame.new(2.9, 0.2, -1.6)).Position
				local to = (spine * CFrame.new(-2.9 + 5.8 * math.max(0, 0.12 - ring) * 6, 0.3, -1.6)).Position
				d:beam(from, to, 0.5 * (1 - ring), INK, fade, "smooth")
				d:beam(from + Vector3.new(0, 0.3 * (1 - ring), 0), to + Vector3.new(0, 0.3 * (1 - ring), 0), 0.07, if gilded then GOLD else VIOLET, fade)
				d:beam(from - Vector3.new(0, 0.3 * (1 - ring), 0), to - Vector3.new(0, 0.3 * (1 - ring), 0), 0.05, LILAC, fade)
			end
		elseif ink > 1.5 and ring > 0.01 and ring < 0.98 then
			-- a blot goes everywhere
			local out = Ease.outQuad(ring)
			for i = 1, if d.low then 6 else 14 do
				local a = i * 2.4
				local r = out * (1.2 + 1.7 * Ease.rand(i * 3.1))
				local at = spine * CFrame.new(math.cos(a) * r, 0.3 + math.sin(a) * r + 0.9 * ring * ring, -1.2 - out * (0.6 + 0.8 * Ease.rand(i * 9.3)))
				local w = (0.16 + 0.3 * Ease.rand(i * 6.7)) * (1 - ring)
				d:ball(at.Position, Vector3.new(w, w, w), if i % 4 == 0 then VIOLET else INK, power, if i % 4 == 0 then nil else "smooth")
			end
		end
		if ink > 2.6 then
			-- the page itself, as big as a house, and all its sisters
			local k = math.min(1, (ink - 2.6) * 2)
			if ring < 0.6 then
				local grow = Ease.outCubic(math.clamp(ring * 2, 0, 1))
				d:box(spine * CFrame.new(0, 0.2, 1.3), Vector3.new(3 + 3.4 * grow, 3.6 + 4 * grow, 0.04), PAPER, 0.45 * (1 - ring / 0.6) * power)
			end
			for i = 1, if d.low then 3 else 9 do
				local a = t * (0.9 + 0.2 * (i % 3)) + i * 0.698
				local r = 2.5 + 0.4 * math.sin(i * 2.2)
				local at = CFrame.new(spine.Position + Vector3.new(math.cos(a) * r, 0.2 + math.sin(t * 1.4 + i * 1.7) * 1.1, math.sin(a) * r)) * CFrame.Angles(math.sin(t * 2 + i) * 0.4, -a, 0.3 * math.sin(i))
				d:box(at, Vector3.new(0.5, 0.7, 0.02) * k, PAPER, power, "smooth")
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.5), if cut > 0.02 then 0 else ring, 2.6 + math.min(ink, 3) * 0.3, INK, if gilded then GOLD else VIOLET)
		Binding.seal(d, spine * CFrame.new(0, 0, 1.0), 2.75, t * 0.5, math.clamp((ink - 1.9) / 1.1, 0, 1), VIOLET, if gilded then GOLD else LILAC, 5)
		Binding.glow(d, c, if gilded then GOLD else VIOLET, ink, power)
	end)
end
