--!strict
-- Tide Atlas: maps of water that has not happened. Two great curling waves for covers, a brass telescope for a spine.
-- Open, a small living sea runs out over its pages, with an island, a ship and a moon that pulls the water around.
-- Habit: the tide goes out, a new island shows, and it turns the page as if it had just drawn it.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Ease, Water = Kit.Ease, Kit.Water

local MAIN, LIGHT, DEEP, FOAM = Water.Main, Water.Light, Water.Deep, Water.Foam
local MOON, GOLD, SAIL, NIGHT = Color3.fromHex("FFCF70"), Color3.fromHex("F2A62E"), Color3.fromHex("FFF3DC"), Color3.fromHex("10305E")
local ISLE, SAND, WOOD, FLAG = Color3.fromHex("5BBF7A"), Color3.fromHex("F1D28C"), Color3.fromHex("8A5230"), Color3.fromHex("E8483F")
local WARM = Color3.fromHex("F6C06A")
local INK, SHOAL, PALM, DUNE, LINE = Color3.fromHex("173F73"), Color3.fromHex("3E9BD6"), Color3.fromHex("2F8557"), Color3.fromHex("B97F38"), Color3.fromHex("9A7643")

-- ───── what the pages show ─────
-- a row of waves running along a page
local function swell(p: Ink.Pen, y: number, t: number, high: number, width: number, color: Color3, k: number, lift: number?)
	local points = {}
	for i = 0, 5 do
		local x = -0.98 + i * 0.392
		points[i + 1] = { x, y + math.sin(x * 4.6 - t * 2.2) * high * (1 + 1.4 * p.hot) }
	end
	p:trace(points, width, color, k, 1, lift or 0.02)
end
-- water standing on a page from one height to another
local function pool(p: Ink.Pen, low: number, high: number, color: Color3, alpha: number, lift: number?)
	local from = p.long[1]
	for i = 2, 3 do
		p:box(p.side * (p.mid - from - p.long[i] / 2) / p.unit, (low + high) / 2, p.long[i] / p.unit, high - low, 0, color, alpha, lift or 0.004)
		from += p.long[i]
	end
end
-- 1: the way to an island nobody has found yet, and what lives at the edge of the map. It ducks when a ship comes
local function chart(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	l:oval(-0.1, 0.36, 1.5 * k, 0.86 * k, 0, SHOAL, 0.85, 0.002)
	l:oval(-0.1, 0.36, 1.12 * k, 0.56 * k, 0, DUNE, 1, 0.014)
	l:oval(-0.16, 0.44, 0.7 * k, 0.32 * k, 0, PALM, 1, 0.026)
	local wind = math.sin(t * 1.7) * 6
	l:line(-0.1, 0.42, 0.04, 0.96 * k, 0.12, WOOD, k, 0.04)
	for i, a in { 196, 148, 34, -16 } do
		l:petal(0.04, 0.98, 0.5 * k, 0.19, a + wind * (if i % 2 == 0 then 1 else 0.6), PALM, 1, 0.05)
	end
	-- the ship draws the dotted way behind it
	local s = (t / 7) % 1
	local function way(x: number): (Ink.Pen, number, number)
		local gx = -0.78 + x * 3.7
		return if gx < 1.05 then l else r, if gx < 1.05 then gx else gx - 2.1, -0.62 + 0.13 * math.sin(gx * 2.3)
	end
	local fade = math.clamp((1 - s) * 9, 0, 1) * k
	for i = 0, 7 do
		if i / 8 < s - 0.05 then
			local p, x, y = way(i / 8)
			p:box(x, y, 0.23, 0.11, 14 * math.cos((i / 8 * 3.7 - 0.78) * 2.3), FLAG, fade, 0.02)
		end
	end
	local p, x, y = way(s)
	if x > -0.86 and x < 0.86 then
		local rock = math.sin(t * 2.6) * 9
		p:petal(x - 0.02, y + 0.08, 0.6, 0.36, 90 + rock, FLAG, fade, 0.05)
		p:petal(x + 0.18, y + 0.08, 0.38, 0.22, 90 + rock, SAIL, fade, 0.056)
		p:oval(x, y, 0.66, 0.25, rock, INK, fade, 0.07)
	end
	-- the one at the edge of the map
	local up = (1 - 0.85 * Ease.bump(math.clamp((s - 0.5) / 0.42, 0, 1))) * k
	for i = 0, 2 do
		local x2, high = -0.14 + i * 0.46, (0.72 - i * 0.13 + 0.16 * math.sin(t * 1.8 - i * 1.2)) * up
		r:oval(x2, 0, 0.6 - i * 0.09, high, 0, INK, k, 0.01)
		r:petal(x2, high * 0.42, 0.24, 0.14, 62, FLAG, k * up, 0.004)
	end
	local nod = 0.07 * math.sin(t * 1.8 + 1.2)
	r:line(-0.66, 0.02, -0.6, 0.06 + (0.62 + nod) * up, 0.24, INK, k, 0.012)
	r:petal(-0.54, 0.1 + (0.62 + nod) * up, 0.36, 0.16, 58, FLAG, k * up, 0.01)
	r:oval(-0.7, 0.08 + (0.66 + nod) * up, 0.56, 0.3, -12, INK, k, 0.02)
	r:oval(-0.68, 0.12 + (0.68 + nod) * up, 0.13, 0.13, 0, GOLD, k * up, 0.05)
	pool(r, -0.42, 0, SHOAL, k, 0.05)
	swell(r, 0, t, 0.06, 0.18, SHOAL, k, 0.06)
end
-- 2: the tide table. The moon goes over, the sea climbs after it, and a lighthouse looks round for the ship
local function tides(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 8) % 1
	l:arc(0, 0.06, 0.84, 180, 0, 6, 0.06, LINE, k, 1, 0.004)
	for i = 0, 4 do
		local a = math.rad(166 - i * 38)
		local px, py = math.cos(a) * 0.84, 0.06 + math.sin(a) * 0.84
		l:oval(px, py, 0.24 * k, 0.24 * k, 0, INK, 1, 0.012)
		l:oval(px + (i - 2) * 0.055, py, 0.17 * k, 0.17 * k, 0, SAIL, 1, 0.022)
	end
	local a = math.pi * (1 - x)
	l:oval(math.cos(a) * 0.84, 0.06 + math.sin(a) * 0.84, 0.42 * k, 0.42 * k, 0, GOLD, 1, 0.05)
	local level = -0.86 + 0.7 * (0.5 - 0.5 * math.cos(x * 2 * math.pi)) * k
	pool(l, -1.36, level, SHOAL, 0.85 * k)
	swell(l, level, t, 0.05, 0.15, INK, k)
	l:line(0.66, -1.2, 0.66, 0.02, 0.1, FLAG, k, 0.03)
	for i = 0, 3 do
		l:line(0.5, -1.0 + i * 0.3, 0.66, -1.0 + i * 0.3, 0.08, FLAG, k, 0.03)
	end
	-- the lighthouse
	local look = math.cos(t * 1.1)
	for i, side in { 1, -1 } do
		local reach = look * side
		r:petal(0.06, 0.66, (0.35 + 0.6 * math.abs(look)) * k, 0.4, if side == 1 then 6 else 174, GOLD, if reach > 0 then 0.75 else 0.2, 0.002 * i, "neon")
	end
	r:oval(0.06, -0.66, 1.3 * k, 0.56, 0, NIGHT, 1, 0.01)
	r:line(0.06, -0.52, 0.06, -0.52 + 0.98 * k, 0.4, INK, 1, 0.02)
	for i = 0, 1 do
		r:line(-0.12, -0.26 + i * 0.42, 0.24, -0.26 + i * 0.42, 0.17, FLAG, k, 0.034)
	end
	r:line(-0.2, 0.48, 0.32, 0.48, 0.1, INK, k, 0.036)
	r:oval(0.06, 0.64, 0.26, 0.26, 0, GOLD, k, 0.03, "neon")
	r:petal(0.06, 0.78, 0.3 * k, 0.4, 90, FLAG, 1, 0.034)
	for i = 0, 3 do
		local w = 0.13 * (0.7 + 0.3 * math.sin(t * 3 + i * 2)) * k
		r:box(-0.74 + i * 0.5, 1.02 - 0.24 * (i % 2), w, w, 45, INK, 1, 0.01)
	end
	pool(r, -1.36, -0.84, SHOAL, 0.85 * k)
	swell(r, -0.82, t + 1, 0.06, 0.16, INK, k, 0.04)
end

-- what it earns, seen from the page side: corners from level 5, small things that rise from level 10
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	-- a quarter of a compass
	local turn = math.deg(math.atan2(-up, -out))
	p:arc(x + out * 0.06, y + up * 0.06, 0.56, turn - 45, turn + 45, 3, 0.11, if rank >= 4 then GOLD else INK)
	p:petal(x + out * 0.06, y + up * 0.06, 0.5, 0.2, turn, FLAG, 1, 0.01)
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	-- paper boats
	local cf = at * CFrame.Angles(0, 0, math.sin(t * 2.4 + i * 2) * 0.24)
	d:box(cf * CFrame.new(0, w * 0.2, -0.02) * CFrame.Angles(0, 0, math.rad(45)), Vector3.new(w * 0.6, w * 0.6, 0.03), SAIL, a, "smooth")
	d:ball(cf, Vector3.new(w * 1.25, w * 0.44, 0.1), if i % 2 == 0 then FLAG else GOLD, a, "smooth")
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	s:palette({
		skin = "12478F", mid = "1E6FD0", bright = "49A7F5", deep = "0A2653", foam = if rank >= 4 then "F6BE4A" else "DDF1FA", brass = if rank >= 4 then "FFCF5C" else "E2A93E", brassPale = "FFE7A6", brassDeep = "8C5A16",
		glow = "7FE0FF", page = "E2C68B", pageEdge = "BC9A5E", pageLine = "8C6A38", red = "D8432F", rope = "C99A5B", glass = "BFE9FF", moon = "FFF3C9",
	})
	local b = Binding.new(s, { w = 2.0, thick = 0.5, pw = 1.72, ph = 2.24, py = -0.18, lean = 20, leaves = { 0.985, 0.9, -0.9, -0.985 } })

	-- ───── covers: a wave that rises from the spine and curls over ─────
	-- the curl, as places along its middle: x, y, how wide
	local curl = { { 0.72, 0.98, 0.86 }, { 0.7, 1.24, 0.78 }, { 0.78, 1.5, 0.7 }, { 0.95, 1.7, 0.62 }, { 1.18, 1.82, 0.56 }, { 1.42, 1.82, 0.5 }, { 1.64, 1.72, 0.46 }, { 1.8, 1.54, 0.42 }, { 1.87, 1.32, 0.37 }, { 1.84, 1.12, 0.31 }, { 1.74, 0.96, 0.24 } }
	b:both(function(p, side)
		local front = side == 1
		local brass, foam, fine = { mat = "metal" }, { shadow = false }, { d = 2, shadow = false }
		p:plate(-0.02, -1.44, 1.0, 1.1, 0.09, 0.18, "skin")
		p:poly({ { 0.98, -1.44 }, { 1.9, -1.44 }, { 1.36, -0.24 }, { 0.98, 0.92 } }, 0.09, 0.17, "skin")
		for i, c in curl do
			local color = if i <= 3 then "skin" elseif i <= 6 then "mid" else "bright"
			p:disc(c[1], c[2], c[3], 0.09 + i * 0.002, 0.17, color, { d = if i % 2 == 1 then 1 else 2 })
		end
		-- foam: along the crest, thick at the lip
		for i, f in { { 1.24, 2.08, 0.27 }, { 1.52, 2.06, 0.38 }, { 1.78, 1.88, 0.36 }, { 2.0, 1.66, 0.46 }, { 2.03, 1.36, 0.36 }, { 1.95, 1.1, 0.36 }, { 1.76, 0.86, 0.24 } } do
			p:dome(f[1], f[2], f[3], 0.09, 0.12 + 0.02 * (i % 2), "foam", if i % 2 == 0 or i == 5 then foam else fine)
		end
		-- a bright line up the face of the wave
		p:bar(1.9, -1.4, 1.36, -0.22, 0.12, 0.11, 0.2, "foam", foam)
		p:bar(1.37, -0.26, 1.02, 0.86, 0.11, 0.11, 0.2, "foam", foam)
		p:bar(0, -1.46, 1.96, -1.46, 0.12, 0.11, 0.22, "brass", brass)
		-- small waves pressed into the leather
		for i = 0, 2 do
			p:oval(0.22 + i * 0.5, -1.22, 0.78 + i * 0.5, -1.1, 0.32, 0.17, 0.14, if i % 2 == 0 then "bright" else "mid", fine)
		end
		if front then
			-- a compass that points at the nearest water nobody has seen yet
			p:disc(0.8, 0.02, 1.16, 0.2, 0.12, "brass", brass)
			p:disc(0.8, 0.02, 0.96, 0.25, 0.06, "deep")
			p:around(0.8, 0.02, 0.53, 0, 270, 4, function(x, y)
				p:dome(x, y, 0.15, 0.26, 0.05, "brassPale", { mat = "metal", d = 2 })
			end)
			s:bone("Needle", "CoverF", { 0.8, 0.02, 0.31 })
			s:ball("Needle", { 0.17, 0.46, 0.06 }, { 0, 0.2, 0 }, "red", { shadow = false })
			s:ball("Needle", { 0.17, 0.46, 0.06 }, { 0, -0.2, 0 }, "foam", { shadow = false })
			s:ball("Needle", { 0.15, 0.15, 0.12 }, { 0, 0, 0.02 }, "brassPale", { mat = "metal", d = 2 })
		else
			-- the back carries the moon the tides belong to
			p:disc(0.8, 0.02, 1.02, 0.2, 0.1, "brass", brass)
			p:disc(0.8, 0.02, 0.86, 0.24, 0.06, "deep", { d = 2 })
			p:dome(0.8, 0.02, 0.66, 0.24, 0.1, "moon", { mat = "neon", shadow = false })
			p:dome(0.96, 0.1, 0.6, 0.24, 0.13, "deep", { shadow = false })
		end
		if rank >= 1 then
			-- level 5: a brass rail and lamp on the crest, like a ship's
			p:rod(0.2, 1.24, 0.38, 1.86, 0.08, 0.16, "brass", brass)
			p:rod(0.38, 1.86, 0.92, 2.22, 0.08, 0.16, "brass", brass)
			p:dome(0.95, 2.24, 0.2, 0.16, 0.1, "glow", { mat = "neon", shadow = false })
		end
		if rank >= 3 then
			-- level 15: a second, taller crest behind the first
			for i, c in { { 0.4, 1.3, 0.62 }, { 0.44, 1.62, 0.54 }, { 0.58, 1.94, 0.48 }, { 0.82, 2.18, 0.42 }, { 1.12, 2.3, 0.36 }, { 1.4, 2.26, 0.28 } } do
				p:disc(c[1], c[2], c[3], -0.03, 0.1, if i < 4 then "bright" else "glow", { mat = "ice", d = if i % 2 == 0 then 1 else 2 })
			end
			p:dome(1.56, 2.16, 0.22, -0.02, 0.09, "foam", foam)
		end
	end)

	-- ───── spine: a telescope ─────
	s:cyl("Spine", 0.46, 1.5, { 0, -0.72, 0.1 }, "deep")
	s:cyl("Spine", 0.4, 0.9, { 0, 0.36, 0.1 }, "brass", { mat = "metal" })
	s:cyl("Spine", 0.33, 0.8, { 0, 1.1, 0.1 }, "brassPale", { mat = "metal" })
	s:cyl("Spine", 0.54, 0.12, { 0, -0.02, 0.1 }, "brass", { mat = "metal", d = 2 })
	s:cyl("Spine", 0.47, 0.1, { 0, 0.8, 0.1 }, "brass", { mat = "metal", d = 2 })
	s:cyl("Spine", 0.5, 0.16, { 0, 1.52, 0.1 }, "brass", { mat = "metal" })
	s:ball("Spine", { 0.36, 0.2, 0.36 }, { 0, 1.6, 0.1 }, "glow", { mat = "neon", shadow = false, d = 2 })
	s:cyl("Spine", 0.6, 0.14, { 0, -1.44, 0.1 }, "brass", { mat = "metal" })
	s:cyl("Spine", 0.54, 0.24, { 0, -0.62, 0.1 }, "rope", { d = 2 })
	s:socket("Glass", "Spine", { 0, 1.7, 0.1 })

	-- bookmark: a rope with a sounding weight, the last thing to arrive
	local rope = s:chain("Rope", "Spine", 3, { 0, -1.5, 0.1 }, { 0, -0.32, 0 })
	for i, bone in rope do
		s:cyl(bone, 0.1, 0.36, { 0, -0.16, 0 }, "rope", { d = if i == 2 then 1 else 2 })
		if i == 3 then
			s:ball(bone, { 0.26, 0.56, 0.26 }, { 0, -0.6, 0 }, "brass", { mat = "metal" })
			s:ball(bone, { 0.36, 0.28, 0.36 }, { 0, -0.76, 0 }, "brass", { mat = "metal" })
		end
	end
	s:sway(rope, { stiff = 40, damp = 5, lift = 60, wind = 6 })

	-- ───── animation ─────
	-- spark: x how high the tide stands over the pages, y ring of water (0 to 1), z how wild it is
	local TIDE = 1
	local function shut(o: any): any
		o.open = o.open or 0
		o.spark = o.spark or { 0, 0, 0 }
		return o
	end
	local function calm(o: any?): any
		local p = o or {}
		p.pitch = p.pitch or 13
		p.spark = p.spark or { TIDE, 0, 0 }
		return p
	end
	-- low water, a page turns by itself, the tide comes back
	b:film("idle", {
		length = 10, loop = true, cues = { { 4.7, "wave" }, { 9.3, "wave" } },
		waves = b:flutter(3, 2, {
			{ "Book", "y", 0.15, 3.3 }, { "Book", "ry", 4, 5 }, { "Book", "rz", 2, 3.3, 0.2 }, { "CoverF", "ry", 3.5, 3.3, 0.1 }, { "CoverB", "ry", -3.5, 3.3, 0.1 }, { "Needle", "rz", 24, 1.6 }, { "Needle", "rz", 9, 0.4 },
		}),
	}, Ink.turning(b, 10, {
		{ 0, calm() }, { 3.2, calm() }, { 3.9, calm({ spark = { 0.1, 0, 0 } }) }, { 4.6, calm({ spark = { 0.1, 0, 0 } }), e = "in" }, { 5.0, calm({ spark = { 0.6, 0.3, 0.6 } }), e = "out" }, { 5.5, calm({ spark = { TIDE, 1, 0.2 } }), e = "smooth" }, { 5.52, calm(), e = "hold" },
		{ 8.1, calm() }, { 8.7, calm({ spark = { 0.1, 0, 0 } }) }, { 9.2, calm({ spark = { 0.1, 0, 0 } }), e = "in" }, { 9.5, calm({ spark = { 0.6, 0.3, 0.6 } }), e = "out" }, { 9.96, calm({ spark = { TIDE, 1, 0.2 } }), e = "smooth" }, { 9.98, calm(), e = "hold" }, { 10, calm() },
	}, { { 3.8, 1, 0.95 }, { 8.6, 1, 0.95 } }))
	b:film("rest", {
		length = 6, loop = true, waves = { { "Book", "y", 0.1, 3 }, { "Book", "ry", 10, 6 }, { "CoverF", "ry", -2, 3 }, { "Needle", "rz", 40, 3 }, { "Needle", "rz", 14, 0.5 } },
	}, { { 0, shut({ open = 0.03, roll = 3 }) }, { 3, shut({ open = 0.03, roll = -3 }) }, { 6, shut({ open = 0.03, roll = 3 }) } })
	-- surfaces like something breathing out: up through a ring of water, one turn, open
	b:film("appear", { length = 1.4, fade = 0 }, {
		{ 0, shut({ y = -3.4, yaw = -200, roll = 14 }) }, { 0.42, shut({ y = 1.0, yaw = -40, roll = -8, spark = { 0, 0.2, 2 } }), e = "out" }, { 0.62, shut({ open = 0.06, y = 0.9, yaw = 0, spark = { 0, 0.6, 1.4 } }) },
		{ 0.88, { open = 1.18, y = 0.35, pitch = -8, spark = { 1.7, 0.1, 1.4 }, leaves = { 0.95, 0.6, -0.6, -0.95 } }, e = "back" }, { 1.12, { open = 0.96, y = -0.08, pitch = 18, spark = { 1.2, 0.7, 0.4 } } }, { 1.4, calm({ open = 1, spark = { TIDE, 1, 0 } }), e = "smooth" },
	})
	-- a short surge: the covers clap in and the water jumps off the page
	b:film("basic", { length = 0.42, hit = 0.24, fade = 0.03 }, {
		{ 0, calm({ open = 1 }) }, { 0.07, { open = 0.78, pitch = 20, z = 0.14, spark = { 1.35, 0, 0.3 } }, e = "out" }, { 0.13, { open = 1.12, pitch = 0, z = -0.3, spark = { 0.5, 0, 1.2 } }, e = "in" },
		{ 0.26, { open = 0.97, pitch = 15, z = 0.05, spark = { 0.8, 0.5, 0.4 } }, e = "out" }, { 0.42, calm({ open = 1, spark = { TIDE, 1, 0 } }), e = "smooth" },
	})
	-- Long Wave: draws the sea back, holds it, then tips the whole tide over the edge
	b:film("skill1", { length = 1.05, hit = 0.42, fade = 0.05 }, {
		{ 0, calm({ open = 1 }) }, { 0.2, { open = 0.7, pitch = 40, y = 0.5, z = 0.5, spark = { 2, 0, 0.6 } }, e = "out" }, { 0.29, { open = 0.68, pitch = 44, y = 0.56, z = 0.55, spark = { 2.2, 0, 0.9 } } },
		{ 0.41, { open = 1.22, pitch = -46, y = 0.12, z = -0.6, spark = { 0.3, 0, 2.6 }, leaves = { 1, 0.7, -0.7, -1 } }, e = "in" }, { 0.64, { open = 1.18, pitch = -38, y = 0.05, z = -0.5, spark = { 0.2, 0.5, 1.4 }, leaves = { 0.95, 0.6, -0.6, -0.95 } } }, { 1.05, calm({ open = 1, spark = { TIDE, 1, 0 } }), e = "smooth" },
	})
	-- Whirlpool: rolls on its side and winds the pages round and round like a wheel
	b:film("skill2", { length = 1.4, hit = 0.45, fade = 0.06 }, {
		{ 0, calm({ open = 1 }) }, { 0.2, { open = 0.86, pitch = 24, roll = -34, y = 0.3, spark = { 1.4, 0, 0.6 } }, e = "out" }, { 0.45, { open = 1.24, pitch = -14, roll = 150, y = 0.1, spark = { 1.6, 0, 1.8 }, leaves = { 0.9, 0.3, -0.3, -0.9 }, curl = 30 }, e = "in" },
		{ 1.0, { open = 1.2, pitch = -14, roll = 640, y = 0.12, spark = { 1.6, 0.6, 1.6 }, leaves = { 0.9, 0.3, -0.3, -0.9 }, curl = 30 }, e = "lin" }, { 1.4, calm({ open = 1, roll = 720, spark = { TIDE, 1, 0 } }), e = "out" },
	})
	-- High Water: the sea goes silent and very low, the book rises shut, then opens on everything at once
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.4 }, {
		{ 0, calm({ open = 1 }) }, { 0.4, { open = 0.9, pitch = 20, y = -0.3, spark = { 0.02, 0, 0 } }, e = "smooth" }, { 0.62, shut({ open = 0.02, y = 0.2, roll = 4 }), e = "in" }, { 1.2, shut({ open = 0.02, y = 1.5, yaw = 360, roll = 0, spark = { 0, 0, 0.8 } }), e = "smooth" },
		{ 1.4, { open = 1.3, y = 1.7, yaw = 360, pitch = -14, spark = { 3, 0, 2.6 }, leaves = { 1, 0.8, -0.8, -1 } }, e = "back" }, { 1.7, { open = 1.28, y = 1.6, yaw = 360, pitch = -20, spark = { 3.2, 0.2, 2.6 }, leaves = { 1, 0.78, -0.78, -1 } } },
		{ 2.1, { open = 1.1, y = 0.5, yaw = 360, pitch = 4, spark = { 1.8, 0.9, 0.8 } } }, { 2.5, calm({ open = 1, yaw = 360, spark = { TIDE, 1, 0 } }), e = "smooth" },
	})
	-- the ultimate: tide out, then the pages blow open and something big moves under the water
	b:film("open", { length = 2.5, hold = true, fade = 0.08 }, {
		{ 0, calm({ open = 1 }) }, { 0.26, { open = 0.5, y = -0.4, pitch = 28, spark = { 0.1, 0, 0 } }, e = "out" }, { 0.56, { open = 1.3, y = 0.9, pitch = -6, spark = { 2.4, 0.05, 2 }, leaves = { 1, 0.85, -0.85, -1 } }, e = "back" },
		{ 1.2, { open = 1.26, y = 1.05, pitch = 0, roll = 3, spark = { 2.8, 0.8, 1.4 }, leaves = { 0.96, 0.74, -0.74, -0.96 } } }, { 1.8, { open = 1.29, y = 1.15, pitch = 0, roll = -3, spark = { 3, 1, 1.4 }, leaves = { 1, 0.82, -0.82, -1 } } }, { 2.5, { open = 1.27, y = 1.2, pitch = 2, spark = { 3, 1, 1.2 }, leaves = { 0.96, 0.76, -0.76, -0.96 } } },
	})
	b:film("close", { length = 0.7, hold = true, fade = 0.05 }, {
		{ 0, calm({ open = 1 }) }, { 0.2, { open = 1.08, y = 0.12, pitch = 6, spark = { 0.05, 0, 0 } }, e = "out" }, { 0.46, shut({ open = 0, y = -0.16, roll = -8, spark = { 0, 0.3, 0.8 } }), e = "in" }, { 0.7, shut({ open = 0.03, roll = 3, spark = { 0, 1, 0 } }), e = "back" },
	})

	-- ───── aura: the small sea ─────
	s:aura(function(d, t, c)
		local tide, ring, wild = Binding.drive(c)
		Ink.show(b, d, t, c, { chart, tides }, { rank = rank, corner = corner, sign = sign, hot = math.clamp((tide - TIDE) * 0.8, 0, 1), shine = WARM, words = LINE })
		local power = c.power
		local spine: CFrame = c.bone("Spine")
		local mouth: CFrame = c.socket("Mouth")
		-- the sea lies level, whatever the book does. It runs out under the pages, so they stay free to read
		local flat = Vector3.new(mouth.LookVector.X, 0, mouth.LookVector.Z)
		local ahead = if flat.Magnitude > 0.2 then flat.Unit else Vector3.new(0, 0, -1)
		local wide = 1.3 * math.min(1.4, 0.25 + tide * 0.75)
		local here = CFrame.lookAt(mouth.Position, mouth.Position + ahead) * CFrame.new(0, -1.12 + 0.14 * math.min(tide, 2.4), -0.3)
		-- the moon goes round the whole book and pulls the water after it
		local moonAt = t * 0.9
		local sky = spine * CFrame.new(0, 0, -0.25)
		local moonOut = 2.56
		local moon = sky * CFrame.new(math.cos(moonAt) * moonOut, math.sin(moonAt) * moonOut, 0)
		local on = math.clamp(tide * 1.4, 0, 1) * power
		if on > 0.04 then
			local bulge = (sky:VectorToWorldSpace(Vector3.new(math.cos(moonAt), 0, 0))):Dot(here.RightVector) * 0.1
			d:ball(here * CFrame.new(0, -0.12, 0) * CFrame.Angles(0, 0, bulge * 0.6), Vector3.new(wide * 2, 0.5, wide * 1.5), DEEP, 0.75 * on, "smooth")
			d:ball(here * CFrame.new(bulge, 0, 0) * CFrame.Angles(0, 0, bulge), Vector3.new(wide * 1.94, 0.26, wide * 1.44), MAIN, 0.85 * on, "smooth")
			-- small waves run toward the reader and fall off the edge
			local rows = if d.low then 2 else 3
			for i = 1, rows do
				local x = (t * 0.45 + i / rows) % 1
				local z = 0.62 * wide - x * 1.28 * wide
				local w = wide * 1.7 * math.sqrt(math.max(0.05, 1 - (z / (0.76 * wide)) ^ 2))
				local h = (0.1 + 0.05 * wild) * Ease.bump(0.15 + 0.7 * x)
				d:ball(here * CFrame.new(0, 0.1 + h * 0.4, z), Vector3.new(w, h * 1.8, 0.17), LIGHT, 0.9 * on, "smooth")
				d:ball(here * CFrame.new(0, 0.13 + h * 0.9, z - 0.04), Vector3.new(w * 0.86, 0.06, 0.09), FOAM, on, "smooth")
			end
			-- water pouring over the front edge
			local falls = if d.low then 3 else 6
			for i = 1, falls do
				local a = math.rad(-62 + 124 * (i - 0.5) / falls)
				local x = (t * 1.25 + Ease.rand(i * 4.1)) % 1
				local edge = here * CFrame.new(math.sin(a) * wide * 0.96, -0.04, -math.cos(a) * wide * 0.72)
				d:ball(edge * CFrame.new(0, -1.35 * x * x, -0.12 * x), Vector3.new(0.15, 0.3 + 0.55 * x, 0.1), if i % 2 == 0 then FOAM else LIGHT, on * (1 - x) * 0.95, "smooth")
			end
			-- the island and its lighthouse stand in low water, the ship sails around it
			local dry = math.clamp(1.25 - tide * 0.28, 0.35, 1.2)
			local isle = here * CFrame.new(-0.44 * wide, 0.02, -0.1)
			d:ball(isle, Vector3.new(0.66, 0.22 + 0.2 * dry, 0.5), SAND, on, "smooth")
			d:ball(isle * CFrame.new(0, 0.1 + 0.06 * dry, 0), Vector3.new(0.46, 0.24 * dry, 0.36), ISLE, on, "smooth")
			if not d.low then
				d:post(isle * CFrame.new(0.05, 0.3, 0), 0.1, 0.3, SAIL, on, "smooth")
				d:ball(isle * CFrame.new(0.05, 0.48, 0), 0.13, GOLD, on)
			end
			local sail = t * -0.7
			local ship = here * CFrame.new(math.cos(sail) * wide * 0.7, 0.17 + 0.04 * math.sin(t * 3), math.sin(sail) * wide * 0.44 - 0.1) * CFrame.Angles(0, -sail, math.sin(t * 2.6) * 0.14)
			d:ball(ship, Vector3.new(0.18, 0.17, 0.46), WOOD, on, "smooth")
			d:box(ship * CFrame.new(0, 0.24, 0) * CFrame.Angles(math.rad(6), 0, 0), Vector3.new(0.04, 0.32, 0.28), SAIL, on, "smooth")
			d:box(ship * CFrame.new(0, 0.44, 0.05), Vector3.new(0.04, 0.08, 0.14), FLAG, on, "smooth")
		end
		local moonOn = math.clamp(tide * 2, 0.2, 1) * power
		d:ball(moon, 0.42 + (if rank >= 2 then 0.12 else 0), MOON, moonOn)
		d:ball(moon * CFrame.new(0.07, 0.03, -0.14), 0.3 + (if rank >= 2 then 0.09 else 0), NIGHT, moonOn, "smooth")
		d:ball(moon, 0.64 + (if rank >= 2 then 0.18 else 0), MOON, 0.25 * moonOn, "field")
		if rank >= 2 and not d.low then
			-- level 10: the five faces of the moon stand over the book, and light up as it passes
			for i = -2, 2 do
				local a = math.rad(90 + i * 15)
				local near = math.clamp(math.cos(moonAt - a) * 12 - 11, 0, 1)
				local at = sky * CFrame.new(math.cos(a) * moonOut, math.sin(a) * moonOut, 0.12)
				d:ball(at, Vector3.new(0.4, 0.4, 0.1), NIGHT, 0.95 * power, "smooth")
				d:ball(at * CFrame.new(-i * 0.07, 0, -0.05), Vector3.new(if i == 0 then 0.3 else 0.22, 0.3, 0.06) * (1 + 0.3 * near), GOLD:Lerp(MOON, near), power)
			end
		end
		if rank >= 4 then
			-- level 20: golden stars that only turn up at high water
			for i = 1, if d.low then 3 else 5 do
				local a = i / 5 * 2 * math.pi - t * 0.35
				local w = 0.26 + 0.06 * math.sin(t * 4 + i * 2)
				local at = spine * CFrame.new(math.cos(a) * 2.9, math.sin(a) * 2.75, 0.4)
				for j = 0, if d.low then 0 else 1 do
					d:ball(at * CFrame.Angles(0, 0, j * math.pi / 2 + t * 0.6), Vector3.new(w * 1.7, w * 0.42, 0.08), GOLD, 0.95 * power)
				end
			end
		end
		-- spray, rings and the seal when it casts
		if wild > 0.1 then
			local seed = math.floor(t * 2.6)
			d:sparks(here.Position, (t * 2.6 - seed) * 0.55, { n = math.floor(5 + 7 * wild), seed = seed, color = LIGHT, color2 = FOAM, speed = 4 + 3.4 * wild, spread = 0.5, up = ahead * 0.5 + Vector3.new(0, 1, 0), gravity = 18, size = 0.2, life = 0.6, long = 1.8, mat = "smooth" })
		end
		Binding.wave(d, spine * CFrame.new(0, -0.1, -0.3), ring, 3, MAIN, LIGHT)
		Binding.seal(d, spine * CFrame.new(0, 0.1, 0.9), 2.9, t, math.clamp((tide - 1.7) / 1.1, 0, 1), MAIN, LIGHT, 5)
		-- beads of water rise around it from the ring below
		local under = CFrame.new(spine.Position - Vector3.new(0, 2.7, 0))
		d:ring(under * CFrame.Angles(0, t, 0), 1.05, 0.05, LIGHT, 0.8 * power, 250)
		d:ring(under * CFrame.Angles(0, -t * 1.3, 0), 0.75, 0.04, MAIN, 0.8 * power, 200)
		d:motes(under, t, { n = if d.low then 3 else 6, radius = 1.5, height = 4, color = LIGHT, size = 0.15, period = 2.6, spin = 0.5, alpha = 0.9 * power })
		Binding.glow(d, c, LIGHT, tide, power)
	end)
end
