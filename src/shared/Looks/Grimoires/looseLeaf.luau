--!strict
-- Loose Leaf: a book whose thread snapped. Rings of wind hold the covers near each other and the pages do as they like.
-- Habit: one page slips out, takes a walk around the book and slides back in.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Sketch = require(script.Parent.Shared.Sketch)
local Ease = Kit.Ease

local MINT, LIGHT, TEAL, PAPER = Color3.fromHex("7FE3C4"), Color3.fromHex("DFFFF3"), Color3.fromHex("2FA08F"), Color3.fromHex("9CC4B8")
-- loose sheets tucked into each cover: roll, x, y
local TUCK = { { 17, 1.02, 0.08 }, { -13, 1.08, -0.1 }, { 38, 0.98, -0.02 }, { -34, 1.12, 0.1 }, { 58, 1.05, 0.05 } }

local WHITE = Color3.fromHex("BFE8DA")
local INK, LINE, GLOW = Color3.fromHex("173C3A"), Color3.fromHex("3E7A72"), Color3.fromHex("1F5C54")

-- ───── what the pages show ─────
-- 1: three cuts of wind, and the stone pillar they go through
local function cuts(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 2.2) % 1
	for i = 0, 2 do
		local go = math.clamp(x * 3.4 - i * 0.24, 0, 1.6)
		local points = {}
		for j = 0, 6 do
			local u = j / 6
			points[j + 1] = { -0.88 + u * 1.7, -0.78 + i * 0.44 + u * 0.62 + math.sin(u * math.pi) * 0.3 }
		end
		if go < 1.55 then
			l:part(points, go - 0.6, go, if i == 1 then 0.17 else 0.11, MINT, k, 0.02, "neon")
		end
		l:trace(points, 0.045, TEAL, k * math.min(1, go), 0.8, 0.004)
	end
	-- the pillar: the upper half slides off along the cut, then stands whole again
	local gone = math.clamp((x - 0.32) / 0.3, 0, 1)
	local back = math.clamp((1 - x) * 8, 0, 1)
	local slip = gone * gone * 0.34
	r:line(-0.6 * k, -0.98, 0.6 * k, -0.98, 0.15, LINE)
	r:box(0, -0.62, 0.52 * k, 0.66, 0, LINE, 1, 0.006)
	r:box(0, -0.22, 0.52 * k, 0.24, 0, LINE, 1, 0.006)
	r:box(0.02 + slip, 0.34 - slip * 0.5, 0.52 * k, 0.72, -slip * 26, TEAL, back, 0.012)
	r:box(0.02 + slip * 1.1, 0.76 - slip * 0.56, 0.76 * k, 0.15, -slip * 26, TEAL, back, 0.016)
	local flash = math.clamp(1 - math.abs(x - 0.34) * 9, 0, 1)
	if flash > 0.02 then
		r:line(-0.9, -0.22, 0.9, 0.12, 0.05 + 0.1 * flash, MINT, flash * k, 0.05, "neon")
	end
	for i = 1, 4 do
		local go = math.clamp((x - 0.34) * 2.2, 0, 1)
		r:box(-0.2 + i * 0.12 + go * (i - 2) * 0.3, -0.06 - go * go * 0.8, 0.09, 0.09, go * 200 * i, LIGHT, k * (1 - go) * math.min(1, go * 20), 0.03)
	end
end
-- 2: feathers of iron come down, rocking from side to side
local function feathers(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	for n, p in { l, r } do
		for i = 1, 3 do
			local x = (t * 0.26 + i / 3 + n * 0.17) % 1
			local rock = math.sin(x * 11 + i * 2 + n)
			local seen = k * math.min(1, x * 6) * math.min(1, (1 - x) * 6)
			local at, y = -0.52 + ((i * 0.618 + n * 0.3) % 1) * 1.04 + rock * 0.16, 1.0 - x * 2.0
			local a = 90 + rock * 46
			local c, m = Sketch.way(a)
			p:petal(at - c * 0.42, y - m * 0.42, 0.84, 0.28, a, if (i + n) % 2 == 0 then TEAL else LINE, seen, 0.008)
			p:line(at - c * 0.56, y - m * 0.56, at + c * 0.34, y + m * 0.34, 0.05, MINT, seen, 0.034, "neon")
			for j = -1, 1 do
				p:line(at + c * j * 0.18, y + m * j * 0.18, at + c * (j * 0.18 + 0.1) - m * 0.13, y + m * (j * 0.18 + 0.1) + c * 0.13, 0.035, LIGHT, seen * 0.8, 0.034)
			end
		end
	end
end
-- 3: a hawk stoops across both pages
local function hawk(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	for i = 0, 1 do
		local go = (t / 2.8 + i * 0.5) % 1
		local p, x = Sketch.over(l, r, -0.04 + go * 1.08)
		local y = 0.72 - math.sin(go * math.pi) * 1.2 + i * 0.12
		if math.abs(x) < 0.8 then
			local beat = math.sin(t * 8 + i * 2)
			local turn = -math.cos(go * math.pi) * 38
			local c, n = Sketch.way(turn)
			for _, side in { 1, -1 } do
				-- arm, hand and three long feathers of each wing
				local a = turn + 180 - side * (74 - beat * 16)
				local ca, na = Sketch.way(a)
				local hx, hy = x + ca * 0.36, y + na * 0.36
				p:line(x + c * 0.08, y + n * 0.08, hx, hy, 0.16, TEAL, k, 0.014)
				for j = 0, 2 do
					p:petal(hx, hy, 0.5 - j * 0.07, 0.13, a + side * (6 + j * 20), if j == 0 then MINT else TEAL, k, 0.012 - j * 0.002)
				end
			end
			p:petal(x - c * 0.3, y - n * 0.3, 0.72, 0.22, turn, LIGHT, k, 0.03)
			p:petal(x - c * 0.12, y - n * 0.12, 0.42, 0.24, turn + 180, TEAL, k, 0.02)
			p:oval(x + c * 0.3, y + n * 0.3, 0.07, 0.07, 0, INK, k, 0.056)
		end
		-- the air it leaves behind
		for j = 1, 4 do
			local q, qx = Sketch.over(l, r, -0.04 + math.max(0, go - j * 0.045) * 1.08)
			local u = math.max(0, go - j * 0.045)
			if math.abs(qx) < 0.85 then
				q:line(qx - 0.1, 0.72 - math.sin(u * math.pi) * 1.2 + i * 0.12, qx + 0.04, 0.72 - math.sin((u + 0.012) * math.pi) * 1.2 + i * 0.12, 0.05, MINT, k * (1 - j * 0.2), 0.004, "neon")
			end
		end
	end
end

-- what it earns, seen from the page side: corners from level 5, small things that rise from level 10
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	-- a dog-ear with a paper clip
	local color = if rank >= 4 then Color3.fromHex("FFC94D") else TEAL
	p:line(x, y - up * 0.5, x - out * 0.5, y, 0.17, color)
	p:line(x, y, x - out * 0.36, y, 0.13, color)
	p:line(x, y, x, y - up * 0.36, 0.13, color)
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	-- scraps of paper on their way out
	local cf = at * CFrame.Angles(math.sin(t * 3 + i) * 0.7, math.cos(t * 2.3 + i * 2) * 0.8, i + t * 0.8)
	d:box(cf, Vector3.new(w * 0.8, w * 1.05, 0.02), if i % 3 == 0 then MINT else WHITE, a, "smooth")
	d:box(cf * CFrame.new(0, 0, 0.012), Vector3.new(w * 0.5, w * 0.12, 0.02), INK, a, "smooth")
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local tucked = if rank >= 3 then 5 else 3
	s:palette({
		board = "1F4F4B", boardDeep = "0E2B2C", fold = "4A9488", mint = "5FE0BE", pale = "BFEFE0", kraft = "7A6A50", brass = if rank >= 4 then "F0B040" else "B98A44", brassPale = "F2D08A", gilt = if rank >= 4 then "FFC04A" elseif rank >= 1 then "E0A84A" else "86BCAE",
		page = "1A2E2E", pageEdge = "4A7068", pageLine = "4FA898", sheet = "2E504C", sheet2 = "3E645C", thread = "C23A34", ink = "2F6E66",
	})
	local b = Binding.new(s, { w = 1.86, thick = 0.4, pw = 1.52, ph = 1.98, lean = 16, leaves = { 0.985, 0.9, -0.88, -0.94, -0.985 }, detail = { 1, 1, 2, 2, 3 }, moment = 3 })

	-- covers: worn board with one corner folded down
	b:both(function(p, side)
		p:plate(0.13, -1.22, 1.36, 1.22, 0.07, 0.12, "board")
		p:plate(1.3, -1.02, 1.86, 0.66, 0.07, 0.12, "board")
		p:tri({ 1.33, 1.22 }, { 1.33, 0.64 }, { 1.86, 0.64 }, 0.07, 0.12, "board")
		p:disc(1.6, -0.97, 0.51, 0.07, 0.12, "board")
		p:plate(1.3, -1.22, 1.62, -0.95, 0.07, 0.12, "board")
		p:tri({ 1.32, 1.2 }, { 1.38, 0.68 }, { 1.84, 0.62 }, 0.16, 0.07, "fold")
		-- pale worn edges and holes where the thread used to run
		p:plate(0.1, -1.25, 0.32, 1.25, 0.09, 0.13, "boardDeep")
		for i = -2, 2 do
			p:disc(0.21, i * 0.48, 0.15, 0.16, 0.03, "pale", { d = 2, shadow = false })
			p:disc(0.21, i * 0.48, 0.09, 0.175, 0.03, "boardDeep", { d = 2, shadow = false })
		end
		p:bar(0.46, -1.08, 1.5, -1.08, 0.04, 0.14, 0.03, "mint", { d = 3, shadow = false })
		p:bar(0.46, 1.08, 1.24, 1.08, 0.04, 0.14, 0.03, "mint", { d = 3, shadow = false })
		p:bar(1.72, -0.86, 1.72, 0.52, 0.04, 0.14, 0.03, "mint", { d = 3, shadow = false })
		-- a gust that runs over the cover and rolls up at its end
		local x, y = 0.98, 0.02
		local glow = if rank >= 2 then "neon" else "smooth"
		p:disc(x, y, 1.2, 0.14, 0.05, "boardDeep")
		-- each gust is a ring with a tail, open where the tail meets it
		local function gust(cx: number, cy: number, r: number, tail: number, up: number, color: string)
			p:disc(cx, cy, r * 2, 0.17, 0.09, color, { mat = glow })
			p:disc(cx - r * 0.08, cy - up * r * 0.06, r * 1.24, 0.18, 0.09, "boardDeep", { shadow = false, line = false })
			p:plate(cx - r * 1.1, cy + up * r * 0.08, cx - r * 0.1, cy + up * r * 0.52, 0.182, 0.09, "boardDeep", { shadow = false, line = false })
			p:oval(tail, cy + up * r * 0.6, cx + r * 0.5, cy + up * r * 0.84, r * 0.36, 0.175, 0.1, color, { mat = glow, shadow = false })
			p:dome(cx - r * 0.42, cy - up * r * 0.12, r * 0.42, 0.21, 0.05, color, { mat = glow, d = 2, shadow = false })
		end
		if side == 1 then
			gust(1.14, 0.2, 0.32, 0.44, -1, if rank >= 2 then "mint" else "pale")
			gust(1.02, -0.38, 0.2, 0.56, 1, "mint")
		else
			gust(1.08, 0.04, 0.32, 0.42, -1, "mint")
		end
		if rank >= 1 then
			-- two brass paper clips do their best
			for k, at in { { 0.62, 1.22, 90 }, { 1.86, -0.3, 0 } } do
				local up = at[3] == 90
				local function clip(a: number, c: number, e: number, f: number, r: number)
					if up then
						p:rod(at[1] + c, at[2] + a, at[1] + f, at[2] + e, 0.06, r, "brass", { mat = "metal", d = 2 })
					else
						p:rod(at[1] + a, at[2] + c, at[1] + e, at[2] + f, 0.06, r, "brass", { mat = "metal", d = 2 })
					end
				end
				clip(-0.5, -0.13, 0.13, -0.13, 0.18)
				clip(-0.34, 0.0, 0.1, 0.0, 0.18)
				clip(-0.5, 0.13, 0.13, 0.13, 0.18)
				clip(0.13, -0.15, 0.13, 0.15, 0.18)
				assert(k > 0)
			end
		end
		if rank >= 4 then
			p:disc(x, y, 1.32, 0.13, 0.05, "brass", { mat = "metal" })
		end
	end)

	-- loose sheets tucked in every which way. They give the book its ragged outline
	for _, side in { 1, -1 } do
		for i = 1, tucked do
			local t = TUCK[i]
			local name = "Sheet" .. (if side == 1 then "F" else "B") .. i
			s:bone(name, b:cover(side), { side * t[2], t[3], -0.02 - i * 0.022 }, { 0, side * (3 + i * 1.5), side * t[1] })
			local detail = if i == 1 or i == 4 then 1 else 2
			s:box(name, { 1.5, 2.16, 0.028 }, nil, if i % 2 == 1 then "sheet" else "sheet2", { d = detail, shadow = false })
			local p = Binding.pen(s, name, 1)
			p:bar(-0.55, -0.92, 0.3, -0.92, 0.04, 0.02, 0.02, if rank >= 2 then "mint" else "pageLine", { d = 3, shadow = false, line = false, mat = if rank >= 2 then "neon" else "smooth" })
			if rank >= 4 then
				p:plate(-0.75, 1.03, 0.75, 1.09, 0, 0.04, "brass", { mat = "metal", d = 2, shadow = false })
			end
		end
	end

	-- the page that wanders off
	s:bone("Stray", "Book", { -0.5, 0.86, 0.02 }, { 0, 0, -9 })
	s:box("Stray", { 1.1, 1.56, 0.03 }, nil, "sheet", { shadow = false })
	local stray = Binding.pen(s, "Stray", 1)
	for i = 0, 3 do
		stray:bar(-0.38, 0.5 - i * 0.2, 0.36 - (i % 2) * 0.2, 0.5 - i * 0.2, 0.045, 0, 0.045, if i == 0 then "mint" else "pageLine", { d = 3, shadow = false, line = false })
	end
	stray:disc(0.05, -0.42, 0.34, 0, 0.044, "mint", { d = 2, shadow = false, line = false, mat = if rank >= 2 then "neon" else "smooth" })

	-- the snapped binding thread
	local thread = s:chain("Thread", "Spine", 6, { 0, -1.0, 0.06 }, { 0, -0.24, 0 })
	for i, bone in thread do
		s:cyl(bone, if i < 6 then 0.07 else 0.05, 0.27, { 0, -0.12, 0 }, "thread", { shadow = false })
	end
	s:sway(thread, { stiff = 26, damp = 3.4, lift = 75, wind = 16 })
	local top = s:chain("Snap", "Spine", 3, { 0, 1.06, 0.06 }, { 0, 0.2, 0 }, { 0, 0, -20 })
	for _, bone in top do
		s:cyl(bone, 0.06, 0.23, { 0, 0.1, 0 }, "thread", { shadow = false, d = 2 })
	end
	s:sway(top, { stiff = 30, damp = 3.4, lift = 60, wind = 20 })

	-- ───── animation ─────
	-- spark: x wind, y ring (0 to 1), z how far the rings of wind open
	-- away: how far every sheet floats out of its cover. turn: how much it turns on the way
	local function mix(o: any, away: number, turn: number, stray0: any?): any
		for _, side in { 1, -1 } do
			for i = 1, tucked do
				local r = math.rad(TUCK[i][1] * side)
				local out = away * (0.7 + 0.14 * i)
				local up = away * (if i % 2 == 0 then -0.5 else 0.6)
				local x, y = side * out, up
				o["Sheet" .. (if side == 1 then "F" else "B") .. i] = { turn * 0.4 * (if i % 2 == 0 then 1 else -1), 0, side * turn, x = x * math.cos(r) + y * math.sin(r), y = -x * math.sin(r) + y * math.cos(r), z = -away * 0.24 * i }
			end
		end
		if stray0 then
			o.Stray = stray0
		end
		return o
	end
	local IN = { 0, 90, 0, z = -0.45 } -- the stray page while the book is shut
	local waves = {
		{ "Book", "y", 0.14, 3 }, { "Book", "rz", 3, 6, 0.2 }, { "Book", "ry", 5, 6 }, { "CoverF", "ry", 5, 3, 0.1 }, { "CoverB", "ry", -5, 3, 0.18 }, { "CoverF", "y", 0.05, 2, 0.3 }, { "CoverB", "y", 0.05, 2, 0.75 },
	}
	for i = 1, tucked do
		table.insert(waves, { "SheetF" .. i, "rz", 4, 2 + i * 0.4, i * 0.2 })
		table.insert(waves, { "SheetB" .. i, "rz", 4, 2.2 + i * 0.4, i * 0.27 + 0.4 })
		table.insert(waves, { "SheetF" .. i, "x", 0.04, 1.5 + i * 0.5, i * 0.3 })
	end
	b:film("idle", { length = 6, loop = true, cues = { { 1.7, "flutter" }, { 5.1, "rustle" } }, waves = b:flutter(7, 1.5, waves) }, Ink.turning(b, 6, {
		{ 0, { pitch = 10, Stray = { 0, 0, 0 } } }, { 1.6, { pitch = 10, Stray = { 0, 0, 0 } } }, { 2.1, { pitch = 10, Stray = { -20, 30, -10, x = 0.9, y = 0.9, z = 0.2 } }, e = "smooth" },
		{ 2.8, { pitch = 10, Stray = { -10, 100, 14, x = 3.1, y = 0.1, z = -0.2 } } }, { 3.5, { pitch = 10, Stray = { 10, 190, -8, x = 1.0, y = -1.9, z = 0.9 } } }, { 4.2, { pitch = 10, Stray = { -14, 280, 10, x = -1.7, y = -0.9, z = 0.4 } } },
		{ 4.8, { pitch = 10, Stray = { 6, 340, -4, x = -1.0, y = 0.5, z = 0.3 } } }, { 5.2, { pitch = 10, Stray = { 0, 360, 0 } }, e = "back" }, { 6, { pitch = 10, Stray = { 0, 360, 0 } } },
	}, { { 0.9, 1, 0.6 }, { 2.7, 3, 0.6 }, { 5.0, 1, 0.6 } }))
	local still: { { any } } = { { "Book", "y", 0.12, 3 }, { "Book", "rz", 4, 6 }, { "CoverF", "ry", -4, 1.5 }, { "CoverB", "ry", 3, 2 } }
	b:film("rest", { length = 6, loop = true, waves = still }, { { 0, mix({ open = 0.05 }, 0.02, 0, IN) }, { 2, mix({ open = 0.05 }, 0.02, 0, IN) }, { 2.4, mix({ open = 0.16, y = 0.1 }, 0.16, 8, IN), e = "out" }, { 3.1, mix({ open = 0.05 }, 0.02, 0, IN), e = "smooth" }, { 6, mix({ open = 0.05 }, 0.02, 0, IN) } })
	-- pages blow in from everywhere and pile up into a book
	b:film("appear", { length = 1.35, fade = 0 }, {
		{ 0, mix({ open = 1.3, y = 1.2, yaw = -200, pitch = 30, spark = { 1.6, 0, 0 } }, 3.4, 170, { 60, 200, 80, x = -3, y = 2.6, z = -1 }) }, { 0.5, mix({ open = 1.2, y = 0.4, yaw = -40, pitch = 4, spark = { 1.4, 0, 0.4 } }, 1.2, 60, { 20, 90, 30, x = 1.6, y = 0.8, z = -1 }), e = "out" },
		{ 0.78, mix({ open = 0.5, yaw = 0, y = -0.12, spark = { 0.6, 0, 1 } }, -0.1, -8, { 0, 20, 0 }), e = "in" }, { 0.98, mix({ open = 1.12, y = 0.18, pitch = 4, spark = { 0.8, 0.4, 0.4 } }, 0.24, 10, { 0, 0, 0 }), e = "back" }, { 1.35, mix({ open = 1, pitch = 10, spark = { 0, 1, 0 } }, 0, 0, { 0, 0, 0 }), e = "smooth" },
	})
	-- deals one page like a card
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, { pitch = 10, Stray = { 0, 0, 0 } } }, { 0.06, { pitch = 14, yaw = 16, Stray = { 0, 40, 20, x = 0.3, z = 0.2 } }, e = "out" }, { 0.15, { pitch = 4, yaw = -14, z = -0.12, spark = { 0.9, 0, 0 }, Stray = { -70, 0, 160, x = -0.2, y = 0.1, z = -2.1 } }, e = "in" },
		{ 0.16, { pitch = 4, yaw = -14, z = -0.12, Stray = { 0, 0, 360, y = -0.2, z = 0.3 } }, e = "hold" }, { 0.42, { pitch = 10, Stray = { 0, 0, 360 } }, e = "smooth" },
	})
	-- flaps once like a great fan
	b:film("skill1", { length = 0.95, hit = 0.42, fade = 0.05 }, {
		{ 0, mix({ open = 1, pitch = 10 }, 0, 0) }, { 0.2, mix({ open = 1.36, pitch = 22, z = 0.4, y = 0.16 }, 0.24, 14), e = "out" }, { 0.28, mix({ open = 1.38, pitch = 24, z = 0.44, y = 0.18 }, 0.26, 16) },
		{ 0.4, mix({ open = 0.52, yaw = -43, x = -0.45, pitch = -16, z = -0.5, spark = { 2, 0, 0.6 } }, 0.5, 40), e = "in" }, { 0.6, mix({ open = 1.14, pitch = -4, z = -0.2, spark = { 1.2, 0.5, 0.3 } }, 0.3, 14), e = "out" }, { 0.95, mix({ open = 1, pitch = 10, spark = { 0, 1, 0 } }, 0, 0), e = "smooth" },
	})
	-- spins, and the pages circle it in a column
	b:film("skill2", { length = 1.4, hit = 0.45, fade = 0.06 }, {
		{ 0, mix({ open = 1, pitch = 10 }, 0, 0, { 0, 0, 0 }) }, { 0.18, mix({ open = 0.8, yaw = 50, pitch = 10, y = -0.2 }, -0.05, -10, { 0, 30, 0 }), e = "out" }, { 0.45, mix({ open = 1.1, yaw = -200, pitch = 0, y = 0.4, spark = { 1.8, 0, 1 } }, 1.35, 90, { 0, 90, 0, x = 1.6, y = 1.2, z = -0.4 }), e = "in" },
		{ 1.0, mix({ open = 1.1, yaw = -780, pitch = 0, y = 0.55, spark = { 1.8, 0.4, 1 } }, 1.5, 130, { 0, 90, 0, x = 1.8, y = 1.5, z = -0.4 }), e = "lin" }, { 1.4, mix({ open = 1, yaw = -1080, pitch = 10, spark = { 0, 1, 0 } }, 0, 0, { 0, 0, 0 }), e = "out" },
	})
	-- falls apart completely, holds its breath, then every page lets go at once
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.44 }, {
		{ 0, mix({ open = 1, pitch = 10 }, 0, 0, { 0, 0, 0 }) }, { 0.4, mix({ open = 1.2, y = 0.6, pitch = 0, spark = { 1, 0, 0.6 } }, 1.5, 60, { 10, 120, 0, x = 1.8, y = 1.2, z = 0 }), e = "out" }, { 0.95, mix({ open = 1.24, y = 0.8, yaw = -360, spark = { 1.6, 0, 1 } }, 1.9, 150, { 10, 300, 40, x = -1.8, y = 1.5, z = 0 }) },
		{ 1.2, mix({ open = 0.2, y = 0.5, yaw = -360, spark = { 0.8, 0, 1.4 } }, -0.12, 0, { 0, 400, 0 }), e = "in" }, { 1.3, mix({ open = 0.16, y = 0.5, yaw = -360, spark = { 0.8, 0, 1.4 } }, -0.12, 0, { 0, 400, 0 }) },
		{ 1.44, mix({ open = 1.32, y = 0.9, yaw = -360, pitch = -14, spark = { 3.4, 0, 0.4 } }, 2.2, 170, { -30, 360, 200, y = 0.6, z = -3 }), e = "back" }, { 1.75, mix({ open = 1.26, y = 0.8, yaw = -360, pitch = -8, spark = { 3.2, 0.35, 0.4 } }, 2.5, 230, { -30, 360, 260, y = 0.8, z = -3.4 }) },
		{ 2.5, mix({ open = 1, yaw = -360, pitch = 10, spark = { 0, 1, 0 } }, 0, 360, { 0, 360, 360 }), e = "smooth" },
	})
	-- ultimate: the sheets stand around it as a wheel
	b:film("open", { length = 2.5, hold = true, fade = 0.1 }, {
		{ 0, mix({ open = 1, pitch = 10 }, 0, 0, { 0, 0, 0 }) }, { 0.3, mix({ open = 0.6, y = -0.4, pitch = 18 }, -0.05, -10, { 0, 30, 0 }), e = "out" }, { 0.7, mix({ open = 1.24, y = 1.0, pitch = -4, roll = 0, spark = { 2, 0.1, 1 } }, 1.3, 60, { 0, 0, 90, y = 1.9, z = 0.5 }), e = "back" },
		{ 1.5, mix({ open = 1.2, y = 1.15, spark = { 2.8, 0.9, 0.8 } }, 1.5, 110, { 0, 0, 180, y = 2.1, z = 0.5 }) }, { 2.5, mix({ open = 1.24, y = 1.3, spark = { 3, 1, 0.8 } }, 1.6, 150, { 0, 0, 270, y = 2.2, z = 0.5 }) },
	})
	b:film("close", { length = 0.7, hold = true, fade = 0.05 }, {
		{ 0, mix({ open = 1, pitch = 10 }, 0, 0, { 0, 0, 0 }) }, { 0.14, mix({ open = 1.14, y = 0.16 }, 0.3, 14, { 0, 30, 0, z = -0.3 }), e = "out" }, { 0.44, mix({ open = 0, y = -0.1 }, -0.06, 0, IN), e = "in" }, { 0.7, mix({ open = 0.05 }, 0.02, 0, IN), e = "back" },
	})

	-- ───── aura: the wind that binds it ─────
	s:aura(function(d, t, c)
		local wind, ring, tight = Binding.drive(c)
		Ink.show(b, d, t, c, { cuts, feathers, hawk }, { rank = rank, corner = corner, sign = sign, hot = wind, shine = GLOW, words = LINE, frame = LINE })
		local power = c.power
		local spine = c.bone("Spine")
		local bright = if rank >= 2 then LIGHT else MINT
		for i = -2, 2 do
			local cf = spine * CFrame.new(0, i * 0.48 + math.sin(t * 2.2 + i) * 0.03, 0.02) * CFrame.Angles(math.sin(t * 1.7 + i * 1.3) * 0.12, t * (3.4 + wind) + i * 1.1, math.cos(t * 1.4 + i) * 0.12)
			d:ring(cf, 0.36 + 0.025 * math.sin(t * 3 + i * 2) + math.max(0, wind - 0.5) * 0.12 - tight * 0.06, 0.065, bright, 0.95 * power, 285)
			d:ring(cf * CFrame.Angles(0, 2.4, 0), 0.43 + math.max(0, wind - 0.5) * 0.16, 0.03, MINT, 0.6 * power, 170)
		end
		-- streaks of wind going round the whole book
		local n = (if d.low then 2 else 3) + math.floor(math.min(wind, 3) * 2)
		for i = 1, n do
			local a = t * (1.3 + 0.5 * wind) + i * 6.283 / n
			local r = 1.95 + 0.25 * math.sin(i * 4.1 + t) + wind * 0.2
			local points = {}
			for k = 0, 5 do
				local at = a - (5 - k) * 0.13
				points[k + 1] = spine.Position + Vector3.new(math.cos(at) * r, math.sin(at * 1.7 + i) * 0.7 + (i - n / 2) * 0.35, math.sin(at) * r)
			end
			d:path(points, 0.012, 0.055, bright, 0, 0.75 * power)
		end
		if rank >= 4 or wind > 1.5 then
			-- small pages riding the wind
			for i = 1, if d.low then 4 else 9 do
				local a = t * 1.1 + i * 0.698
				local at = spine.Position + Vector3.new(math.cos(a) * 2.5, math.sin(t * 1.6 + i * 2) * 0.5 + 0.2, math.sin(a) * 2.5)
				d:box(CFrame.new(at) * CFrame.Angles(t * 2 + i, -a, math.sin(t * 3 + i) * 0.5), Vector3.new(0.3, 0.42, 0.02), PAPER, power, "smooth")
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.3), ring, 2.8, MINT, LIGHT)
		Binding.seal(d, spine * CFrame.new(0, 0.1, 0.9), 2.6, t * 1.4, math.clamp((wind - 1.9) / 1.1, 0, 1), TEAL, LIGHT, 5)
		if not d.low then
			local x = (t * 0.7) % 1
			d:ball(spine * CFrame.new(math.sin(t * 2) * 1.4, -1 + x * 2.6, -0.6), 0.09, LIGHT, Ease.bump(x) * power)
		end
		Binding.glow(d, c, MINT, wind, power)
	end)
end
