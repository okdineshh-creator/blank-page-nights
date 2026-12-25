--!strict
-- Matchbook: a red card book with a comb of matches standing in its spine. One is always lit.
-- Habit: the flame hops from match to match, and the book jumps when it does.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Sketch = require(script.Parent.Shared.Sketch)

local FIRE, LIGHT, HOT = Color3.fromHex("FF7A1A"), Color3.fromHex("FFC04A"), Color3.fromHex("FFF0B8")
local RED, COAL = Color3.fromHex("C2341C"), Color3.fromHex("6E3C2C")
local WOOD, BROWN = Color3.fromHex("C08A5C"), Color3.fromHex("8A4A2A")
local STEEL, BRASS, GLOOM, GLOW = Color3.fromHex("958C94"), Color3.fromHex("C08A3C"), Color3.fromHex("140B0D"), Color3.fromHex("8A3412")
local FAN = { 46, 23, 0, -23, -46, 66, -66 }

-- ───── what the pages show ─────
-- 1: a match is struck, and the sword on the other page takes its fire
local function strike(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 2.6) % 1
	local go = math.clamp(x / 0.18, 0, 1) ^ 2 -- the stroke
	local lit = math.clamp((x - 0.16) * 8, 0, 1) * math.clamp((1 - x) * 5, 0, 1) * k
	l:line(-0.95, -0.98, -0.95 + 1.9 * k, -0.98, 0.17, COAL)
	for i = 0, 5 do
		l:line(-0.8 + i * 0.3, -1.02, -0.72 + i * 0.3, -0.92, 0.06, FIRE, k * (0.3 + 0.7 * lit), 0.02)
	end
	if k > 0.4 then
		local hx, hy = -0.62 + go * 1.0, -0.72 + math.max(0, x - 0.18) * 0.3
		l:line(hx, hy, hx - 0.46, hy + 1.3, 0.12, WOOD, 1, 0.02)
		l:oval(hx, hy, 0.26, 0.34, 20, RED, 1, 0.034)
		if x < 0.2 then
			for i = 1, 4 do
				l:line(hx - 0.12 * i, hy - 0.1, hx - 0.12 - 0.15 * i, hy + 0.06 * i, 0.05, LIGHT, go, 0.03, "neon")
			end
		end
		if lit > 0.05 then
			l:flame(hx, hy - 0.05, 1.25 * lit, t, RED, FIRE, LIGHT)
		end
	end
	-- fire climbs the blade from its point to its guard
	r:line(-0.62 * k, -0.98, 0.62 * k, -0.98, 0.17, COAL)
	for i = 0, 5 do
		local up = math.clamp(lit * 1.7 - i * 0.13, 0, 1)
		local side = if i % 2 == 0 then 1 else -1
		local size = up * (0.76 - i * 0.07) * (1 + 0.14 * math.sin(t * 11 + i * 2))
		if size > 0.05 then
			r:petal(side * 0.03, -0.92 + i * 0.25, size, 0.3 * up, 90 - side * (32 + 7 * math.sin(t * 7 + i)), if i % 3 == 0 then RED else FIRE, 1, 0.004)
		end
	end
	Sketch.sword(r, 0, 0.56, 1.5, -90, STEEL, BRASS, if lit > 0.3 then LIGHT else FIRE, k)
end
-- 2: a black sun burns, and sparks turn round a sign that writes itself
local function eclipse(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	for i = 1, 10 do
		local a = t * 26 + i * 36
		local c, n = Sketch.way(a)
		local long = (if i % 2 == 0 then 0.52 else 0.32) * (1 + 0.16 * math.sin(t * 5 + i * 1.7)) * k
		l:petal(c * 0.46, n * 0.46, long, 0.2, a, if i % 2 == 0 then FIRE else RED, 1, 0.006)
	end
	l:oval(0, 0, 1.12 * k, 1.12 * k, 0, FIRE, 1, 0.014, "neon")
	l:oval(0, 0, 0.96 * k, 0.96 * k, 0, GLOOM, 1, 0.036)
	local x = (t / 2.4) % 1
	r:letter(math.floor(t / 2.4) * 3 + 2, 0, 0, 1.2, LIGHT, math.min(1, x * 2.4) * k, math.clamp((1 - x) * 5, 0, 1), 0.024, "neon")
	for i = 1, 7 do
		local u = (t * 0.32 + i / 7) % 1
		local a = u * 5.2 + i * 0.9
		local size = 0.22 * math.sin(u * math.pi) * k
		r:oval(math.cos(a) * 0.76, -0.98 + u * 1.9, size * 0.7, size * 1.5, math.sin(a) * 30, if i % 2 == 0 then FIRE else RED, 1, 0.012)
	end
end
-- 3: burning arrows fly over both pages and come down on a wall
local function volley(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	Sketch.wall(r, 0.06, -1.02, 1.6, 3, COAL, k)
	for i = -1, 1 do
		r:box(0.06 + i * 0.52, -0.1, 0.3 * k, 0.24, 0, COAL, 1, 0.006)
	end
	r:flame(-0.3, -0.06, 0.62 * k, t, RED, FIRE, LIGHT)
	r:flame(0.42, -0.02, 0.86 * k, t + 2, RED, FIRE, LIGHT)
	for i = 1, 5 do
		local go = (t * 0.5 + i * 0.2) % 1
		local p, x = Sketch.over(l, r, 0.02 + go * 0.8 + ((i * 0.618) % 1) * 0.14)
		local y = 1.02 - go * go * 1.05 - ((i * 0.382) % 1) * 0.44
		if math.abs(x) < 0.86 then
			local a = -8 - go * 46
			local c, n = Sketch.way(a)
			local seen = k * math.min(1, (1 - go) * 8)
			p:petal(x, y, 0.8, 0.22, a + 180, RED, seen, 0.01)
			p:petal(x - c * 0.08, y - n * 0.08, 0.5, 0.12, a + 180, FIRE, seen, 0.024, "neon")
			p:line(x - c * 0.34, y - n * 0.34, x, y, 0.06, WOOD, seen, 0.036)
			p:box(x, y, 0.14, 0.14, a + 45, LIGHT, seen, 0.044, "neon")
		end
	end
end

-- what it earns, seen from the page side: corners from level 5, small things that rise from level 10
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	local color = if rank >= 4 then LIGHT else FIRE
	p:petal(x, y, 0.66, 0.26, if out > 0 then 180 else 0, color)
	p:petal(x, y, 0.66, 0.26, -90 * up, color)
	p:oval(x - out * 0.08, y - up * 0.08, 0.2, 0.2, 0, LIGHT, 1, 0.03)
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	-- embers
	local cf = at * CFrame.Angles(0, 0, math.sin(t * 5 + i) * 0.3)
	d:ball(cf, Vector3.new(w * 0.62, w, w * 0.4), FIRE, a)
	d:ball(cf * CFrame.new(0, -w * 0.12, w * 0.1), Vector3.new(w * 0.34, w * 0.56, w * 0.4), LIGHT, a)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local matches = if rank >= 2 then 7 else 5
	s:palette({
		card = "4A1A18", cardDeep = "220E10", cream = if rank >= 1 then "E0A048" else "A8683A", striker = "151015", grit = "7A5A50", brass = if rank >= 4 then "F0AE3C" else "B9803A", brassPale = "F2C878", gilt = if rank >= 4 then "FFC04A" elseif rank >= 1 then "E0A048" else "C07A46",
		wood = "4A3832", tip = "E8431A", page = "2A1712", pageEdge = "6E4022", pageLine = "A85A2C", ember = "FF7A1A", flame = "FFA63E", hot = "FFE2A0", fuse = "6A5140",
	})
	local b = Binding.new(s, { w = 1.72, thick = 0.52, pw = 1.5, ph = 1.92, py = -0.06, lean = 20, moment = 1 })

	-- cover: folded card with round corners, a pale cut edge and a rolled top
	local function slab(p: Binding.Pen, w: number, low: number, high: number, r: number, z: number, th: number, color: string, o: any?)
		p:plate(0, low, w - r, high, z, th, color, o)
		p:plate(w - r - 0.01, low + r, w, high - r, z, th, color, o)
		p:disc(w - r, low + r, r * 2, z, th, color, o)
		p:disc(w - r, high - r, r * 2, z, th, color, o)
	end
	b:both(function(p, side)
		slab(p, 1.8, -1.17, 1.06, 0.34, 0.05, 0.1, if rank >= 1 then "brass" else "cream", if rank >= 1 then { mat = "metal", d = 2 } else { d = 2 })
		slab(p, 1.7, -1.09, 1.02, 0.28, 0.1, 0.13, "card")
		p:rod(0.02, 1.06, 1.46, 1.06, 0.3, 0.04, "card")
		p:dome(1.46, 1.06, 0.3, 0.04, 0.15, "card")
		-- a drawn frame
		for _, l in { { 0.14, 0.84, 1.42, 0.84 }, { 1.58, 0.7, 1.58, -0.84 }, { 0.14, -1.0, 1.44, -1.0 } } do
			p:rod(l[1], l[2], l[3], l[4], 0.045, 0.165, if rank >= 1 then "brassPale" else "cream", { d = 3, shadow = false, mat = if rank >= 1 then "metal" else "smooth" })
		end
		-- striker strip
		local low = if side == 1 then -0.92 else -0.96
		p:plate(0.14, low, 1.5, low + 0.3, 0.17, 0.05, "striker")
		for i = 1, 5 do
			p:dome(0.2 + i * 0.22, low + 0.09 + (i % 2) * 0.12, 0.07, 0.2, 0.02, "grit", { d = 3, shadow = false })
		end
		if rank >= 1 then
			p:rod(0.12, low - 0.03, 1.54, low - 0.03, 0.07, 0.18, "brass", { mat = "metal", d = 2 })
			p:rod(0.12, low + 0.33, 1.54, low + 0.33, 0.07, 0.18, "brass", { mat = "metal", d = 2 })
			p:disc(1.42, -0.81, 0.62, 0.12, 0.14, "brass", { mat = "metal", d = 2 })
			p:dome(1.42, -0.81, 0.26, 0.19, 0.09, "brassPale", { mat = "metal", d = 2 })
			p:dome(1.5, 1.06, 0.38, 0.04, 0.19, "brass", { mat = "metal" })
		end
		-- sun and flame
		local x, y = 0.86, 0.17
		if side == 1 then
			p:around(x, y, 0.62, 18, 342, 10, function(px, py, a)
				local r = math.rad(a)
				p:oval(px - math.cos(r) * 0.06, py - math.sin(r) * 0.06, px + math.cos(r) * 0.17, py + math.sin(r) * 0.17, 0.12, 0.17, 0.06, if rank >= 2 then "flame" else "cream", if rank >= 2 then { mat = "neon", d = 2 } else { d = 2 })
			end)
			p:disc(x, y, 1.1, 0.17, 0.06, "cream")
			p:disc(x, y, 0.96, 0.19, 0.06, "cardDeep")
			p:oval(x, y - 0.37, x, y + 0.17, 0.5, 0.22, 0.14, "ember", if rank >= 2 then { mat = "neon" } else nil)
			p:oval(x + 0.05, y - 0.05, x - 0.03, y + 0.43, 0.25, 0.22, 0.12, "ember", if rank >= 2 then { mat = "neon" } else nil)
			p:oval(x - 0.15, y - 0.2, x - 0.2, y + 0.16, 0.17, 0.22, 0.1, "ember", { d = 2 })
			p:oval(x, y - 0.33, x + 0.01, y + 0.03, 0.27, 0.27, 0.12, "hot", { mat = "neon" })
		else
			p:disc(x, y + 0.05, 0.8, 0.17, 0.05, "cardDeep", { d = 2 })
			p:oval(x, y - 0.2, x, y + 0.2, 0.34, 0.2, 0.1, "cream", { d = 2 })
			p:oval(x, y, x - 0.03, y + 0.38, 0.17, 0.2, 0.09, "cream", { d = 2 })
		end
		-- level 10: heat shows through the edges. level 15: a crest of brass flames. level 20: burning ones
		if rank >= 2 then
			p:plate(1.71, -0.62, 1.76, 0.5, 0.1, 0.07, "ember", { mat = "neon", d = 2 })
		end
		if rank >= 3 then
			local hot = rank >= 4
			local metal, heart = { mat = "metal" }, { mat = "neon", d = 2 }
			p:tongue(1.4, 0.94, 2.02, 1.86, 0.4, 0.08, 0.16, "brass", metal, 0.16)
			p:tongue(1.55, 0.5, 2.36, 1.1, 0.34, 0.07, 0.14, "brass", metal, 0.16)
			p:tongue(1.02, 1.04, 1.36, 2.0, 0.34, 0.07, 0.14, "brass", metal, 0.14)
			p:tongue(1.5, 1.06, 1.9, 1.62, 0.17, 0.15, 0.1, if hot then "hot" else "ember", heart, 0.16)
			p:tongue(1.68, 0.6, 2.16, 0.94, 0.14, 0.14, 0.1, if hot then "hot" else "ember", heart, 0.16)
			p:tongue(1.07, 1.16, 1.28, 1.74, 0.14, 0.14, 0.1, if hot then "hot" else "ember", heart, 0.14)
		end
	end)

	-- spine: one rolled fold, held by a staple
	s:cyl("Spine", 0.56, 2.12, { 0, -0.05, 0.1 }, "card")
	s:cyl("Spine", 0.6, 0.12, { 0, 0.72, 0.1 }, if rank >= 1 then "brass" else "cardDeep", { mat = if rank >= 1 then "metal" else "smooth", d = 2 })
	s:cyl("Spine", 0.6, 0.12, { 0, -0.98, 0.1 }, if rank >= 1 then "brass" else "cardDeep", { mat = if rank >= 1 then "metal" else "smooth", d = 2 })
	s:cyl("Spine", 0.07, 0.5, { 0, -0.6, 0.39 }, "brassPale", { mat = "metal", rot = { 0, 0, 90 }, d = 2 })

	-- the comb of matches
	s:bone("Comb", "Spine", { 0, 0.62, -0.06 })
	for i = 1, matches do
		local m = "M" .. i
		s:bone(m, "Comb", { 0, 0, if i % 2 == 0 then 0.04 else -0.02 }, { 0, 0, FAN[i] })
		local long = if i == 3 then 1.22 elseif i > 5 then 0.96 else 1.1
		s:cyl(m, 0.12, long, { 0, long / 2, 0 }, "wood", { d = if i > 5 then 2 else 1 })
		s:ball(m, { 0.24, 0.38, 0.24 }, { 0, long + 0.06, 0 }, "tip", { mat = "neon" })
	end

	-- the bookmark is a fuse
	local fuse = s:chain("Fuse", "Spine", 4, { 0.08, -1.06, 0.06 }, { 0, -0.27, 0 })
	for _, bone in fuse do
		s:cyl(bone, 0.09, 0.3, { 0, -0.14, 0 }, "fuse", { shadow = false })
		s:cyl(bone, 0.105, 0.05, { 0, -0.14, 0 }, "tip", { shadow = false, d = 3 })
	end
	s:sway(fuse, { stiff = 40, damp = 5, lift = 60, wind = 9 })

	-- ───── animation ─────
	-- spark: x fire on every match, y ring of heat (0 to 1), z sparks
	local function shut(o: any): any
		o.open = o.open or 0
		o.Comb = { 0, -90, 0, z = -0.86, y = o.up or 0 }
		for i = 1, matches do
			local place = (i - 3) * 0.27
			if i > 5 then
				place = if i == 6 then -0.81 else 0.81
			end
			local a = math.rad(FAN[i])
			o["M" .. i] = { 0, 0, -FAN[i], x = -place * math.cos(a), y = place * math.sin(a) }
		end
		return o
	end
	-- the matches as a fan (1 as built, 3.2 a full wheel), turned by spin
	local function fan(k: number, spin: number, out: number?): any
		local o = { Comb = { 0, 0, spin } } :: any
		for i = 1, matches do
			o["M" .. i] = { 0, 0, FAN[i] * (k - 1), y = out or 0 }
		end
		return o
	end
	local function mix(o: any, more: any): any
		for k, v in more do
			o[k] = v
		end
		return o
	end

	-- the flame hops to the next match and the book jumps with it: Ink.z counts the matches
	local function hop(at: number): (any, any, any)
		return { at - 0.12, { pitch = 7, y = -0.07 } }, { at, { pitch = 13, y = 0.16 }, e = "out" }, { at + 0.24, { pitch = 10 }, e = "smooth" }
	end
	local h1, h2, h3 = hop(1.5)
	local g1, g2, g3 = hop(4.5)
	local j1, j2, j3 = hop(7.5)
	b:film("idle", {
		length = 9, loop = true, cues = { { 1.6, "match" }, { 4.5, "hop" } },
		waves = b:flutter(2.2, 1.3, {
			{ "Book", "y", 0.1, 3 }, { "Book", "rz", 2.6, 4.5, 0.1 }, { "CoverF", "ry", 3, 3, 0.1 }, { "CoverB", "ry", -3, 3, 0.1 }, { "Comb", "rz", 4, 1.5 },
			{ "M1", "rz", 2, 0.8 }, { "M5", "rz", 2, 0.8, 0.4 }, { "M3", "rx", 3, 1 },
		}),
	}, Ink.turning(b, 9, { { 0, { pitch = 10 } }, h1, h2, h3, g1, g2, g3, j1, j2, j3, { 9, { pitch = 10 } } }, { { 2.1, 1 }, { 5.0, 2 }, { 8.0, 1, 0.75 } }))

	b:film("rest", {
		length = 4, loop = true, waves = { { "Book", "y", 0.07, 2 }, { "Book", "ry", 7, 4 } },
	}, {
		{ 0, shut({ roll = -5 }) }, { 2.5, shut({ roll = -5 }) }, { 2.58, shut({ roll = 4, y = -0.05 }) }, { 2.7, shut({ roll = -11, y = 0.24, up = 0.1 }), e = "out" },
		{ 2.82, shut({ roll = 3, y = 0.02 }) }, { 2.92, shut({ roll = -8 }) }, { 3.1, shut({ roll = -5 }), e = "smooth" }, { 4, shut({ roll = -5 }) },
	})
	-- tumbles in, strikes itself on the air like a match, and opens in a puff of fire
	b:film("appear", { length = 1.25, fade = 0 }, {
		{ 0, shut({ y = 3.4, roll = 300, yaw = 40 }) }, { 0.34, shut({ x = 0.7, y = 0.5, roll = 38 }), e = "in" }, { 0.44, shut({ x = 0.86, y = 0.56, roll = 44 }) },
		{ 0.56, shut({ x = -0.85, y = -0.35, roll = -26, spark = { 0, 0, 1 } }), e = "in" }, { 0.66, shut({ x = -0.8, y = -0.32, roll = -22, spark = { 0.5, 0, 0.6 } }) },
		{ 0.84, mix({ open = 1.16, y = 0.3, pitch = -8, spark = { 1.7, 0.1, 0 } }, fan(1.35, 0)), e = "back" }, { 1.0, mix({ open = 0.94, y = -0.06, pitch = 12, spark = { 1, 0.9, 0 } }, fan(0.92, 0)) },
		{ 1.25, mix({ open = 1, pitch = 10, spark = { 0, 1, 0 } }, fan(1, 0)), e = "smooth" },
	})
	-- flicks one match forward
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, { pitch = 10 } }, { 0.05, { pitch = 20, z = 0.12, M3 = { 24, 0, 0 } }, e = "out" }, { 0.12, { pitch = -9, z = -0.2, M3 = { -56, 0, 0, y = 0.2 }, spark = { 0.9, 0, 1 } }, e = "in" },
		{ 0.24, { pitch = 13, z = 0.05, M3 = { 12, 0, 0 }, spark = { 0.4, 0, 0.4 } }, e = "out" }, { 0.42, { pitch = 10 }, e = "smooth" },
	})
	-- claps nearly shut and slaps open: every match flares
	b:film("skill1", { length = 0.9, hit = 0.42, fade = 0.05 }, {
		{ 0, { open = 1, pitch = 10 } }, { 0.16, mix({ open = 0.34, yaw = -56, x = -0.5, pitch = 16, y = -0.12 }, fan(0.4, 0)), e = "out" }, { 0.24, mix({ open = 0.3, yaw = -60, x = -0.55, pitch = 18, y = -0.14 }, fan(0.35, 0)) },
		{ 0.33, mix({ open = 1.24, pitch = -14, y = 0.14, z = -0.2, spark = { 1.9, 0, 0.6 } }, fan(1.5, 0)), e = "in" }, { 0.5, mix({ open = 1.1, pitch = 4, spark = { 1.5, 0.6, 0.2 } }, fan(1.3, 0)), e = "out" },
		{ 0.9, mix({ open = 1, pitch = 10, spark = { 0, 1, 0 } }, fan(1, 0)), e = "smooth" },
	})
	-- the comb opens into a burning wheel and the book turns with it
	b:film("skill2", { length = 1.3, hit = 0.45, fade = 0.06 }, {
		{ 0, { open = 1, pitch = 10 } }, { 0.2, mix({ open = 0.86, roll = 24, pitch = 14, y = -0.1 }, fan(0.7, 30)), e = "out" },
		{ 0.45, mix({ open = 1.18, roll = -110, pitch = 0, y = 0.3, spark = { 1.4, 0, 0.6 } }, fan(3.1, -200, 0.1)), e = "in" }, { 0.9, mix({ open = 1.18, roll = -310, y = 0.3, spark = { 1.4, 0.5, 0.6 } }, fan(3.1, -620, 0.1)), e = "lin" },
		{ 1.12, mix({ open = 1.02, roll = -366, pitch = 13, y = -0.06, spark = { 0.6, 1, 0 } }, fan(1.1, -724)), e = "out" }, { 1.3, mix({ open = 1, roll = -360, pitch = 10, spark = { 0, 1, 0 } }, fan(1, -720)), e = "smooth" },
	})
	-- snaps shut, shivers, strikes, and goes up like a bonfire
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.36 }, {
		{ 0, { open = 1, pitch = 10 } }, { 0.22, shut({ y = -0.3, roll = 0 }), e = "in" }, { 0.34, shut({ y = -0.24, roll = 7 }) }, { 0.44, shut({ y = -0.26, roll = -7, spark = { 0.2, 0, 0.3 } }) }, { 0.54, shut({ y = -0.2, roll = 8, spark = { 0.3, 0, 0.3 } }) },
		{ 0.64, shut({ y = -0.2, roll = -9, spark = { 0.4, 0, 0.4 } }) }, { 0.9, shut({ x = 1.1, y = 0.9, roll = 52, up = 0.3, spark = { 0.6, 0, 0 } }), e = "out" }, { 1.06, shut({ x = 1.2, y = 1.0, roll = 58, up = 0.34, spark = { 0.6, 0, 0 } }) },
		{ 1.2, shut({ x = -1.2, y = -0.5, roll = -32, up = 0.2, spark = { 1, 0, 1.6 } }), e = "in" }, { 1.36, mix({ open = 1.22, y = 0.8, pitch = -20, spark = { 3.4, 0, 1 } }, fan(1.6, 0, 0.12)), e = "back" },
		{ 1.7, mix({ open = 1.2, y = 1.0, pitch = -14, spark = { 3.8, 0.25, 0.8 } }, fan(2.2, 0, 0.12)) }, { 2.1, mix({ open = 1.12, y = 0.7, pitch = 0, spark = { 2.4, 0.9, 0.2 } }, fan(1.6, 0)) }, { 2.5, mix({ open = 1, pitch = 10, spark = { 0, 1, 0 } }, fan(1, 0)), e = "smooth" },
	})
	-- the ultimate: rises, every match stands up and burns, the pages stay wide for the beast
	b:film("open", { length = 2.5, hold = true, fade = 0.1 }, {
		{ 0, { open = 1, pitch = 10 } }, { 0.3, mix({ open = 0.7, y = -0.4, pitch = 18 }, fan(0.5, 0)), e = "out" }, { 0.62, mix({ open = 1.26, y = 1.0, pitch = -6, yaw = -360, spark = { 2, 0.1, 1 }, leaves = { 0.95, 0.8, -0.8, -0.95 } }, fan(1.5, 0, 0.1)), e = "back" },
		{ 1.2, mix({ open = 1.22, y = 1.15, pitch = 0, yaw = -360, spark = { 2.6, 0.8, 0.6 }, leaves = { 0.9, 0.7, -0.7, -0.9 } }, fan(2.2, 0, 0.12)) }, { 2.5, mix({ open = 1.24, y = 1.3, pitch = 2, yaw = -360, spark = { 3, 1, 0.8 }, leaves = { 0.95, 0.75, -0.75, -0.95 } }, fan(2.4, 0, 0.14)), e = "smooth" },
	})
	b:film("close", { length = 0.6, hold = true, fade = 0.05 }, {
		{ 0, { open = 1, pitch = 10 } }, { 0.1, mix({ open = 1.1, y = 0.12, pitch = 4 }, fan(1.15, 0)), e = "out" }, { 0.38, shut({ roll = 6, y = -0.1 }), e = "in" }, { 0.6, shut({ roll = -5 }), e = "back" },
	})

	-- ───── aura: living fire on the matches ─────
	s:aura(function(d, t, c)
		local all, heat, bits = Binding.drive(c)
		local power = c.power
		Ink.show(b, d, t, c, { strike, eclipse, volley }, { rank = rank, corner = corner, sign = sign, hot = all, shine = GLOW, words = BROWN, frame = COAL })
		local turn = t / 2.6
		local now, x = math.floor(turn) % 5 + 1, turn % 1
		for i = 1, matches do
			local m = c.bone("M" .. i)
			local long = if i == 3 then 1.22 elseif i > 5 then 0.96 else 1.1
			local top = (m * CFrame.new(0, long + 0.05, 0)).Position
			local own = 0
			if rank >= 4 then
				own = 0.62
			elseif rank >= 2 and i >= 2 and i <= 4 then
				own = 0.56
			end
			if i == now then
				own = math.max(own, 0.62 * math.min(1, x * 8, (1 - x) * 10))
			end
			local tall = math.max(own, math.min(all, 1) * 0.6) * (1 + math.max(0, all - 1) * 0.75)
			Binding.flame(d, top, tall, t, i, FIRE, LIGHT, power)
		end
		-- the fuse spits
		local tip = c.bone("Fuse4") * CFrame.new(0, -0.3, 0)
		d:ball(tip, 0.16 + 0.05 * math.sin(t * 31), HOT, power)
		d:sparks(tip, (t * 1.9) % 1 * 0.5, { n = 4, seed = math.floor(t * 1.9), color = LIGHT, color2 = FIRE, speed = 2.4, gravity = 6, size = 0.08, life = 0.4 })
		if bits > 0.05 then
			local at = c.socket("Mouth")
			d:sparks(at, (t * 3) % 1 * 0.5, { n = 9, seed = math.floor(t * 3), color = LIGHT, color2 = FIRE, speed = 9 * bits, spread = 0.8, up = at.LookVector + Vector3.new(0, 0.5, 0), gravity = 14, size = 0.16, life = 0.45, long = 2.4 })
		end
		local spine = c.bone("Spine")
		Binding.wave(d, spine * CFrame.new(0, 0, -0.3), heat, 2.6, FIRE, LIGHT)
		Binding.seal(d, spine * CFrame.new(0, 0.2, 0.7), 2.5, t, math.clamp((all - 1.9) / 1.2, 0, 1), FIRE, LIGHT, 3)
		d:light(c.bone("Comb") * CFrame.new(0, 1.3, 0), FIRE, 9, (0.7 + math.min(all, 3) * 0.5) * power * (0.9 + 0.1 * math.sin(t * 13)))
	end)
	if rank >= 1 then
		s:aura(Kit.Aura.motes({ n = 5 + rank * 2, radius = 1.5, height = 3, color = LIGHT, size = 0.09 + rank * 0.01, period = 2.2 }))
	end
end
