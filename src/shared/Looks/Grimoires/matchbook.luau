--!strict
-- Matchbook: a red card book with a comb of matches standing in its spine. One is always lit.
-- Habit: the flame hops from match to match, and the book jumps when it does.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)

local FIRE, LIGHT, HOT = Color3.fromHex("FF7A1A"), Color3.fromHex("FFC04A"), Color3.fromHex("FFF0B8")
local RED, COAL = Color3.fromHex("B3271C"), Color3.fromHex("3A2520")
local WOOD, BROWN = Color3.fromHex("C98F4C"), Color3.fromHex("A9834F")
local FAN = { 46, 23, 0, -23, -46, 66, -66 }

-- ───── what the pages show ─────
-- 1: a match is struck again and again, and lights the fire on the other page
local function strike(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 2.2) % 1
	local go = math.clamp(x / 0.22, 0, 1) ^ 2 -- the stroke
	local lit = math.clamp((x - 0.2) * 8, 0, 1) * math.clamp((1 - x) * 5, 0, 1) * k
	l:line(-0.95, -0.95, -0.95 + 1.9 * k, -0.95, 0.3, COAL)
	local hx, hy = -0.6 + go * 1.05, -0.66 + math.max(0, x - 0.22) * 0.35
	if k > 0.4 then
		l:line(hx, hy, hx - 0.62, hy + 1.45, 0.17, WOOD, 1, 0.02)
		l:oval(hx, hy, 0.34, 0.42, 20, RED, 1, 0.034)
		if lit > 0.05 then
			l:flame(hx, hy - 0.05, 1.35 * lit, t, FIRE, LIGHT, HOT)
		end
	end
	local fire = k * (0.75 + 0.45 * lit)
	r:line(-0.7 * k, -0.82, 0.7 * k, -1.1, 0.24, WOOD)
	r:line(-0.7 * k, -1.1, 0.7 * k, -0.82, 0.24, COAL, 1, 0.02)
	r:flame(0, -0.85, 1.9 * fire, t + 3, FIRE, LIGHT, HOT)
end
-- 2: a sun that turns, and sparks that dance to it
local function sun(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local beat = 1 + 0.08 * math.sin(t * 5)
	for i = 1, 8 do
		local a = t * 0.9 + i * math.pi / 4
		local long = (if i % 2 == 0 then 0.98 else 0.8) * beat * k
		if long > 0.6 then
			l:line(math.cos(a) * 0.6, math.sin(a) * 0.6, math.cos(a) * long, math.sin(a) * long, 0.2, if i % 2 == 0 then RED else FIRE)
		end
	end
	l:oval(0, 0, 0.95 * k * beat, 0.95 * k * beat, 0, FIRE, 1, 0.012)
	l:oval(0, 0, 0.6 * k, 0.6 * k, 0, LIGHT, 1, 0.03, "neon")
	for i = 1, 6 do
		local x = (t * 0.42 + i / 6) % 1
		local a = i * 2.4 + t * 1.3
		local size = 0.34 * math.sin(x * math.pi) * k
		r:oval(math.cos(a) * (0.2 + x * 0.55), -0.8 + x * 1.9, size, size * 1.5, a * 40, if i % 2 == 0 then FIRE else RED, 1, 0.01)
	end
	r:flame(0, -1.1, 0.8 * k, t, FIRE, LIGHT, HOT)
end
-- 3: a rocket climbs the left page and bursts on the right
local function rocket(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	-- it never lands: sparks rush down past it
	for i = 1, 5 do
		local go = (t * 1.1 + i * 0.2) % 1
		local x = -0.84 + ((i * 0.618) % 1) * 1.68
		l:line(x, 1 - go * 1.8, x, 0.74 - go * 1.8, 0.1, FIRE, k * math.sin(go * math.pi))
	end
	local x, y = math.sin(t * 2.3) * 0.1, 0.06 + math.sin(t * 3.1) * 0.09
	local beat = 1 + 0.18 * math.sin(t * 23)
	l:petal(x, y - 0.34, 0.8 * beat * k, 0.42, -90 + math.sin(t * 9) * 6, FIRE, 1, 0.006, "neon")
	l:petal(x, y - 0.34, 0.5 * beat * k, 0.24, -90, LIGHT, 1, 0.012, "neon")
	l:petal(x - 0.1, y - 0.06, 0.56 * k, 0.24, 236, COAL, 1, 0.008)
	l:petal(x + 0.1, y - 0.06, 0.56 * k, 0.24, -56, COAL, 1, 0.008)
	l:box(x, y, 0.42 * k, 0.8 * k, 0, RED, 1, 0.018)
	l:petal(x, y + 0.16, 0.74 * k, 0.46, 90, COAL, 1, 0.024)
	l:oval(x, y - 0.04, 0.24 * k, 0.24 * k, 0, LIGHT, 1, 0.034)
	-- two bursts take turns
	for j = 0, 1 do
		local go = (t / 1.5 + j * 0.5) % 1
		local out = 1 - (1 - go) ^ 3
		local cx, cy = if j == 0 then -0.26 else 0.3, if j == 0 then 0.36 else -0.34
		for i = 1, 8 do
			local a = i * math.pi / 4 + 0.3 + j
			local near, far = 0.08 + out * 0.36, 0.14 + out * (if i % 2 == 0 then 0.66 else 0.54)
			r:line(cx + math.cos(a) * near, cy + math.sin(a) * near, cx + math.cos(a) * far, cy + math.sin(a) * far, 0.17 * (1.25 - go), if (i + j) % 2 == 0 then FIRE else RED, k * math.min(1, (1 - go) * 3), 0.01 * j)
		end
	end
end

-- what it earns, seen from the page side: corners from level 5, small things that rise from level 10
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	local color = if rank >= 4 then LIGHT else FIRE
	p:petal(x, y, 0.66, 0.26, if out > 0 then 180 else 0, color)
	p:petal(x, y, 0.66, 0.26, -90 * up, color)
	p:oval(x - out * 0.08, y - up * 0.08, 0.24, 0.24, 0, HOT, 1, 0.03, "neon")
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
		card = "CF3220", cardDeep = "84201A", cream = "F6DFB2", striker = "35262C", grit = "7A5A50", brass = if rank >= 4 then "FFC23C" else "DE9A38", brassPale = "FFE39A",
		wood = "F0D09A", tip = "A3231B", page = "F2DDB4", pageEdge = "E0C08C", pageLine = "A9834F", ember = "FF7A1A", flame = "FFB63E", hot = "FFF0B8", fuse = "D9B98A",
	})
	local b = Binding.new(s, { w = 1.72, thick = 0.52, pw = 1.5, ph = 1.92, py = -0.06, lean = 20 })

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
		s:ball(m, { 0.27, 0.36, 0.27 }, { 0, long + 0.06, 0 }, "tip")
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
		Ink.show(b, d, t, c, { strike, sun, rocket }, { rank = rank, corner = corner, sign = sign, hot = all, shine = LIGHT, words = BROWN })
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
