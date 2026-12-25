--!strict
-- Kite Almanac: a storm kite with a weather book inside it. The spine and one long yard are its spars.
-- Habit: it keeps pulling at its string, as if somebody small were holding the other end.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Sketch = require(script.Parent.Shared.Sketch)

local VIOLET, LILAC, DEEP, BOLT = Color3.fromHex("9B6BFF"), Color3.fromHex("D9C8FF"), Color3.fromHex("5B3FC4"), Color3.fromHex("FFD84F")
local CORD, CLOUD, SHADE = Color3.fromHex("E9DEC6"), Color3.fromHex("B9ACE0"), Color3.fromHex("6A5B9C")

local INK, LINE, RED = Color3.fromHex("7863E8"), Color3.fromHex("9280D3"), Color3.fromHex("F0566B")
local STEEL, DARK, GLOW = Color3.fromHex("A79CC8"), Color3.fromHex("584AA0"), Color3.fromHex("3C2C82")

-- ───── what the pages show ─────
-- 1: lightning has picked a tower. On the other page a gauntlet holds the kite that brings it down
local function tether(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local drift = math.sin(t * 0.7) * 0.06
	for i = 1, 6 do
		local go = (t * 1.7 + i * 0.37) % 1
		local x, y = -1.05 + i * 0.31 + drift, 0.24 - go * 1.1
		l:line(x, y, x - 0.08, y - 0.24, 0.06, STEEL, k * math.sin(go * math.pi))
	end
	l:line(0.24, -1.02, 0.24, -1.02 + 0.74 * k, 0.4, DARK, 1, 0.012)
	for i = -1, 1 do
		l:box(0.24 + i * 0.15, -0.22, 0.1 * k, 0.14 * k, 0, DARK, 1, 0.014)
	end
	l:oval(0.24, -0.5, 0.09, 0.17, 0, BOLT, k, 0.03, "neon")
	l:line(-0.95 * k, -1.02, 0.95 * k, -1.02, 0.08, LINE, 1, 0.02)
	for i, m in { { -0.5, 0.56, 0.98, 0.46 }, { 0.48, 0.6, 1.06, 0.5 }, { -0.04, 0.78, 1.36, 0.56 } } do
		l:oval(m[1] + drift * i, m[2], m[3] * k, m[4] * k, 0, if i == 3 then INK else DARK, 1, 0.014 + i * 0.003)
	end
	l:trace({ { -0.86, 0.42 }, { -0.4, 0.34 }, { 0.1, 0.44 }, { 0.5, 0.35 }, { 0.88, 0.46 } }, 0.075, VIOLET, k, 1, 0.034, "neon")
	local n = math.floor(t * 0.9)
	local beat = t * 0.9 - n
	if beat < 0.45 then
		Sketch.bolt(l, -0.2 + 0.3 * math.sin(n * 2.1), 0.36, 0.24, -0.16, 4, n, 0.1, BOLT, k * math.min(1, beat * 9), 1 - beat * 2.2)
	end

	local x, y = 0.22 + math.sin(t * 1.3) * 0.14, 0.46 + math.sin(t * 2.1) * 0.1
	local a = math.sin(t * 1.7) * 12 - 12
	local line = { { x - 0.04, y - 0.5 }, { x - 0.24, y - 0.7 }, { -0.12, -0.42 }, { -0.36, -0.56 }, { -0.52, -0.7 } }
	r:trace(line, 0.06, STEEL, k, 1, 0.01)
	local go = (t * 1.1) % 1.5
	r:part(line, go - 0.35, go, 0.08, BOLT, k, 0.03, "neon")
	for i = 1, 3 do
		r:petal(x + 0.1 * i, y - 0.42 - i * 0.12, 0.5 * k, 0.12, -62 + math.sin(t * 5 - i) * 16, if i == 2 then VIOLET else STEEL, 1, 0.012 + i * 0.002)
	end
	r:box(x, y, 0.84 * k, 0.84 * k, 45 + a, INK, 1, 0.022)
	r:box(x, y, 0.66 * k, 0.66 * k, 45 + a, DARK, 1, 0.028)
	local c, s = Sketch.way(90 + a)
	r:line(x - c * 0.56, y - s * 0.56, x + c * 0.56, y + s * 0.56, 0.075, BOLT, k, 0.042, "neon")
	r:line(x + s * 0.56, y - c * 0.56, x - s * 0.56, y + c * 0.56, 0.075, VIOLET, k, 0.042, "neon")
	-- the gauntlet
	r:line(-1.0, -1.06, -0.66, -0.82, 0.32, INK, k, 0.012)
	r:line(-0.8, -0.72, -0.56, -1.02, 0.09, STEEL, k, 0.03)
	r:oval(-0.54, -0.74, 0.36 * k, 0.3 * k, 40, STEEL, 1, 0.024)
	for i = -1, 1 do
		r:line(-0.6 + i * 0.07, -0.62 - i * 0.08, -0.44 + i * 0.07, -0.7 - i * 0.08, 0.035, DARK, k, 0.04)
	end
end
-- 2: the storm seen from above. Below it a row of spears, struck one after the other
local function spears(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	Sketch.whirl(l, 0, 0, 0.96, -t * 70, 3, 0.11, VIOLET, k)
	l:oval(0, 0, 0.3 * k, 0.3 * k, 0, DARK, 1, 0.03)
	l:oval(0, 0, 0.13 * k, 0.13 * k, 0, BOLT, 1, 0.044, "neon")
	for i = 1, 4 do
		local a = i * 90 - t * 60
		local c, n = Sketch.way(a)
		l:petal(c * 0.86, n * 0.86, 0.34, 0.1, a + 78, STEEL, k, 0.024)
	end
	r:line(-0.95 * k, -1.0, 0.95 * k, -1.0, 0.08, LINE)
	local n = math.floor(t * 1.3)
	local f = t * 1.3 - n
	local hit = (n * 2) % 5 - 2
	for i = -2, 2 do
		local x, high = i * 0.37, 0.24 + 0.12 * (i % 2)
		local hot = if i == hit then 1 - f else 0
		r:line(x, -1.0, x + i * 0.03, high * k, 0.07, LINE:Lerp(BOLT, hot), 1, 0.01, if hot > 0.4 then "neon" else nil)
		r:petal(x + i * 0.03, high - 0.05, 0.44 * k, 0.17, 90 - i * 2, STEEL, 1, 0.018)
		r:petal(x + i * 0.02, high - 0.16, 0.4 * k, 0.12, -64 + math.sin(t * 3 + i) * 10, INK, 1, 0.022)
	end
	Sketch.bolt(r, hit * 0.24, 1.12, hit * 0.4, 0.6, 3, n, 0.09, BOLT, k * math.min(1, f * 8), 1 - f)
end

-- what it earns, seen from the page side: corners from level 5, small things that rise from level 10
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	-- a bolt in every corner
	local color = if rank >= 4 then RED else BOLT
	p:line(x, y, x - out * 0.34, y - up * 0.1, 0.17, color, 1, 0.01)
	p:line(x - out * 0.34, y - up * 0.1, x - out * 0.2, y - up * 0.32, 0.15, color, 1, 0.01)
	p:line(x - out * 0.2, y - up * 0.32, x - out * 0.62, y - up * 0.5, 0.13, color, 1, 0.01)
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	local cf = at * CFrame.Angles(0, 0, math.sin(t * 4 + i) * 0.2)
	local bright = if (t * 3 + i * 0.37) % 1 < 0.7 then a else a * 0.3
	d:box(cf * CFrame.new(w * 0.1, w * 0.28, 0) * CFrame.Angles(0, 0, -0.5), Vector3.new(w * 0.24, w * 0.74, 0.05), BOLT, bright)
	d:box(cf * CFrame.new(-w * 0.1, -w * 0.28, 0) * CFrame.Angles(0, 0, -0.5), Vector3.new(w * 0.24, w * 0.74, 0.05), BOLT, bright)
	d:box(cf * CFrame.Angles(0, 0, 0.35), Vector3.new(w * 0.62, w * 0.2, 0.05), BOLT, bright)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local lit = rank >= 2
	local top = rank >= 4
	s:palette({
		sail = if top then "3C2396" else "3A2C7C", sailPale = if top then "8058E8" else "5E4CB0", sailDeep = "1E1745", hem = if lit then "9A6CF0" elseif rank >= 1 then "F2BE45" else "BBA8EE",
		spar = if rank >= 1 then "F2BE45" else "8E5B3C", sparPale = if rank >= 1 then "FFDF8E" else "B47C54", brass = "E9AE3C", cord = "A89E88",
		cloud = "8E82B8", cloudDeep = "51477C", bolt = "FFC93A", moon = "C6BBDD", rose = "EE5D74", lilac = "C6B3F2",
		page = "1A1632", pageEdge = "4A3F7E", pageLine = "5C4F9A", ink = "4E3FA0",
	})
	local b = Binding.new(s, { w = 1.9, thick = 0.5, pw = 1.08, ph = 1.5, py = 0.16, lean = 16, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 8 })
	local spar: any = if rank >= 1 then { mat = "metal" } else { mat = "wood" }
	local cloth: any = { mat = "cloth" }
	local edge: any = if lit then { mat = "neon", shadow = false } else { shadow = false, mat = "cloth" }
	local flash: any = if lit then { mat = "neon", shadow = false } else { mat = "metal", shadow = false }

	b:both(function(p, side)
		-- half a kite: three sails sewn inside each other
		for i, q in { { 1.98, 1.72, -1.82, "sail" }, { 1.36, 1.3, -1.12, "sailPale" }, { 0.98, 1.04, -0.68, "sailDeep" } } do
			local z, th = 0.05 + (i - 1) * 0.045, if i == 1 then 0.1 else 0.05
			p:corner({ 0, 0.45 }, { q[1] :: number, 0.45 }, { 0, q[2] :: number }, z, th, q[4] :: string, cloth)
			p:corner({ 0, 0.45 }, { q[1] :: number, 0.45 }, { 0, q[3] :: number }, z, th, q[4] :: string, cloth)
		end
		p:corner({ 0, 0.45 }, { 1.7, 0.45 }, { 0, 1.5 }, 0.0, 0.06, "sailDeep", cloth)
		p:corner({ 0, 0.45 }, { 1.7, 0.45 }, { 0, -1.5 }, 0.0, 0.06, "sailDeep", cloth)
		-- sewn edge
		p:rod(0.0, 1.74, 1.98, 0.46, 0.1, 0.06, "hem", edge)
		p:rod(1.98, 0.44, 0.0, -1.84, 0.1, 0.06, "hem", edge)
		-- the yard bends in the wind
		p:vine({ { -0.24, 0.45, 0.22, 0.15 }, { 1.0, 0.49, 0.3, 0.14 }, { 2.12, 0.45, 0.16, 0.1 } }, 4, "spar", spar)
		p:dome(2.12, 0.45, 0.24, 0.04, 0.24, "brass", { mat = "metal" })
		p:spike(2.16, 0.45, 2.42, 0.45, 0.15, 0.16, "brass", { mat = "metal", d = 2 })
		for _, x in { 0.42, 1.52 } do
			p:rod(x - 0.05, 0.46, x + 0.05, 0.46, 0.22, 0.24, "cord", { mat = "cloth", d = 2, shadow = false })
		end
		if side == 1 then
			-- a thundercloud, and what it is thinking about
			p:dome(0.36, 0.12, 0.44, 0.16, 0.18, "cloudDeep")
			p:dome(1.02, 0.1, 0.42, 0.16, 0.17, "cloudDeep")
			p:dome(0.7, 0.2, 0.6, 0.17, 0.24, "cloud")
			p:oval(0.24, 0.02, 1.18, 0.02, 0.26, 0.23, 0.16, "cloud")
			p:bar(0.78, -0.02, 0.56, -0.4, 0.14, 0.27, 0.05, "bolt", flash)
			p:bar(0.54, -0.38, 0.8, -0.42, 0.12, 0.27, 0.05, "bolt", flash)
			p:spike(0.77, -0.38, 0.5, -0.98, 0.17, 0.27, "bolt", flash)
		else
			-- the moon and its next three nights
			p:disc(0.62, 0.02, 0.8, 0.18, 0.07, "moon", { mat = "smooth", shadow = false })
			p:disc(0.78, 0.1, 0.66, 0.2, 0.08, "sailDeep", cloth)
			for i, q in { { 0.32, -0.58, 0.2 }, { 0.42, -0.86, 0.16 }, { 0.24, -1.08, 0.12 } } do
				p:disc(q[1], q[2], q[3], 0.17, 0.05, if i == 2 then "lilac" else "bolt", { mat = flash.mat, shadow = false, d = 2 })
			end
			for _, q in { { 0.9, 0.12 }, { 0.32, 1.02 }, { 0.74, 0.8 } } do
				p:disc(q[1], q[2], 0.1, 0.17, 0.05, "bolt", { mat = flash.mat, shadow = false, d = 2 })
			end
		end
		if rank >= 1 then
			-- gold battens
			p:rod(1.02, 0.4, 0.42, -1.28, 0.06, 0.12, "spar", { mat = "metal", d = 2, shadow = false })
			p:rod(1.0, 0.5, 0.62, 1.28, 0.06, 0.12, "spar", { mat = "metal", d = 2, shadow = false })
		end
		if rank >= 3 then
			-- a second pair of sails under the first
			p:corner({ 0.62, -0.78 }, { 1.9, -0.3 }, { 0.98, -1.74 }, -0.04, 0.06, "sailPale", cloth)
			p:corner({ 0.7, -0.84 }, { 1.52, -0.53 }, { 0.93, -1.45 }, 0.01, 0.04, "sailDeep", { mat = "cloth", d = 2 })
			p:rod(1.9, -0.3, 0.98, -1.74, 0.08, 0.0, "hem", edge)
			p:rod(0.62, -0.78, 1.94, -0.28, 0.08, 0.0, "spar", { mat = "metal", d = 2 })
			p:dome(1.94, -0.28, 0.18, -0.1, 0.18, "brass", { mat = "metal", d = 2 })
		end
	end)

	-- spine: the long spar, tied to the yard
	s:box("Spine", { 0.52, 3.5, 0.08 }, { 0, -0.04, 0.02 }, "sail", cloth)
	s:cyl("Spine", 0.22, 3.96, { 0, 0.0, 0.18 }, "spar", spar)
	b.S:tri({ -0.27, 1.7 }, { 0.27, 1.7 }, { 0, 2.24 }, 0.03, 0.12, "brass", { mat = "metal" })
	b.S:tri({ -0.27, -1.8 }, { 0.27, -1.8 }, { 0, -2.12 }, 0.03, 0.12, "brass", { mat = "metal" })
	for i, y in { 0.6, 0.3 } do
		s:cyl("Spine", 0.34, 0.12, { 0, y, 0.18 }, "cord", { mat = "cloth", d = if i == 1 then 1 else 2 })
	end
	s:box("Spine", { 0.13, 0.62, 0.13 }, { 0, 0.45, 0.3 }, "cord", { mat = "cloth", rot = { 0, 0, 45 }, d = 2 })
	s:box("Spine", { 0.13, 0.62, 0.13 }, { 0, 0.45, 0.3 }, "cord", { mat = "cloth", rot = { 0, 0, -45 }, d = 2 })
	s:ball("Spine", { 0.26, 0.26, 0.26 }, { 0, 2.2, 0.06 }, "brass", { mat = "metal" })

	-- tail: knots and bows on a cord
	local long = if rank >= 3 then 13 else 9
	local tail = s:chain("Tail", "Spine", long, { 0, -2.06, 0.05 }, { 0, -0.2, 0 })
	for i, bone in tail do
		s:cyl(bone, 0.05, 0.22, { 0, -0.1, 0 }, "cord", { mat = "cloth", shadow = false, d = if i % 2 == 1 then 1 else 2 })
		if i % 2 == 0 then
			local p = Binding.pen(s, bone, 1)
			local w = 0.4 - i * 0.014
			local color = if i % 6 == 2 then "bolt" elseif i % 6 == 4 then "rose" else "lilac"
			p:oval(0.02, 0, w, 0.07, 0.24, 0, 0.09, color, { mat = "cloth", shadow = false })
			p:oval(-0.02, 0, -w, 0.07, 0.24, 0, 0.09, color, { mat = "cloth", shadow = false })
			s:ball(bone, { 0.13, 0.13, 0.13 }, { 0, 0, 0 }, color, { mat = "cloth", shadow = false, d = 2 })
		end
	end
	s:sway(tail, { stiff = 14, damp = 2, lift = 95, wind = 13 })

	-- the reel at the other end of the string floats about by itself
	s:bone("Reel", "Root", { -1.35, -1.75, 0.95 })
	s:cyl("Reel", 0.3, 0.34, { 0, 0, 0 }, "cord", { mat = "cloth", rot = { 0, 0, 90 } })
	for _, side in { 1, -1 } do
		s:cyl("Reel", 0.44, 0.07, { side * 0.2, 0, 0 }, "sparPale", { mat = spar.mat, rot = { 0, 0, 90 } })
		s:cyl("Reel", 0.1, 0.2, { side * 0.32, 0, 0 }, "spar", { mat = spar.mat, rot = { 0, 0, 90 }, d = 2 })
	end
	s:cyl("Reel", 0.07, 0.22, { 0.24, 0.14, 0 }, "brass", { mat = "metal", rot = { 0, 0, 90 }, d = 2, shadow = false })

	-- ───── animation ─────
	-- spark: x storm, y ring (0 to 1), z clouds. Reel turns with every pull
	local waves: { { any } } = { { "Book", "rz", 5, 3 }, { "Book", "ry", 6, 6, 0.2 }, { "Book", "x", 0.12, 3, 0.25 }, { "CoverF", "ry", 5, 1.5 }, { "CoverB", "ry", -5, 1.5 }, { "Reel", "y", 0.1, 3 }, { "Reel", "rz", 8, 6 } }
	b:film("idle", { length = 6, loop = true, cues = { { 2.15, "kite" }, { 2.5, "kite" } }, waves = b:flutter(5, 0.75, waves) }, Ink.turning(b, 6, {
		{ 0, { pitch = 14, spark = { 0.2, 0, 0 } } }, { 1.5, { pitch = 20, y = 0.34, open = 1.05, Reel = { -60, 0, 0 } }, e = "smooth" }, { 2.1, { pitch = 24, y = 0.46, open = 1.08, Reel = { -90, 0, 0 }, spark = { 0.3, 0, 0 } }, e = "smooth" }, { 2.22, { pitch = 2, y = 0.12, open = 0.9, Reel = { -90, 0, 0, y = 0.16 }, spark = { 0.8, 0, 0.4 } }, e = "in" }, { 2.42, { pitch = 18, y = 0.26, open = 1.05, Reel = { -60, 0, 0, y = 0 } }, e = "out" }, { 2.56, { pitch = 5, y = 0.1, open = 0.92, Reel = { -60, 0, 0, y = 0.1 }, spark = { 0.5, 0, 0.2 } }, e = "in" },
		{ 2.9, { pitch = 15, y = 0.12, open = 1.03, Reel = { -20, 0, 0, y = 0 } }, e = "out" }, { 3.8, { pitch = 14, y = 0, open = 1, Reel = { 0, 0, 0 }, spark = { 0.2, 0, 0 } }, e = "smooth" }, { 6, { pitch = 14, spark = { 0.2, 0, 0 } } },
	}, { { 2.2, 2, 0.55 }, { 5.0, 1, 0.75 } }))
	b:film("rest", { length = 5, loop = true, waves = { { "Book", "rz", 6, 2.5 }, { "Book", "y", 0.1, 2.5, 0.25 }, { "Book", "ry", 8, 5 }, { "Reel", "y", 0.06, 2.5 } } }, {
		{ 0, { open = 0 } }, { 3.0, { open = 0 } }, { 3.12, { open = 0.08, y = 0.24, pitch = -6, Reel = { 0, 0, 0, y = 0.12 } }, e = "out" }, { 3.32, { open = 0, y = -0.06, pitch = 3, Reel = { 0, 0, 0 } }, e = "in" }, { 3.6, { open = 0, y = 0 }, e = "smooth" }, { 5, { open = 0 } },
	})
	-- blown in sideways, tumbling, until the string goes tight
	b:film("appear", { length = 1.35, fade = 0 }, {
		{ 0, { open = 0.2, x = 4.2, y = 2.6, z = 1, roll = -300, yaw = 60, spark = { 1, 0, 1.4 }, Reel = { 0, 0, 0 } } }, { 0.36, { open = 0.4, x = 1.2, y = 1.8, z = 0.4, roll = -120, yaw = 30, spark = { 1, 0, 1.4 }, Reel = { -260, 0, 0 } }, e = "smooth" }, { 0.66, { open = 0.3, x = -0.4, y = 0.7, z = 0, roll = 14, yaw = 0, pitch = 24, spark = { 1.2, 0, 1 }, Reel = { -420, 0, 0 } }, e = "smooth" }, { 0.78, { open = 1.2, x = 0, y = 0.1, roll = -6, pitch = -6, spark = { 2, 0.03, 1.4 }, Reel = { -430, 0, 0, y = 0.2 } }, e = "back" }, { 1.0, { open = 0.96, y = 0.14, roll = 3, pitch = 18, spark = { 1, 0.6, 0.6 }, Reel = { -380, 0, 0, y = 0 } }, e = "smooth" }, { 1.35, { open = 1, y = 0, roll = 0, pitch = 14, spark = { 0.2, 1, 0 }, Reel = { -360, 0, 0 } }, e = "smooth" },
	})
	-- cracks like a whip
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, { open = 1, pitch = 14 } }, { 0.07, { open = 1.1, pitch = 28, y = 0.16, z = 0.14 }, e = "out" }, { 0.15, { open = 0.84, pitch = -14, y = -0.08, z = -0.32, Reel = { 60, 0, 0, y = 0.12 }, spark = { 1.2, 0, 0.6 } }, e = "in" }, { 0.26, { open = 1.08, pitch = 6, z = -0.1, spark = { 0.8, 0, 0.4 } }, e = "out" }, { 0.42, { open = 1, pitch = 14, y = 0, z = 0, Reel = { 0, 0, 0 }, spark = { 0.2, 0, 0 } }, e = "smooth" },
	})
	-- dives nose first and pulls out
	b:film("skill1", { length = 1, hit = 0.42, fade = 0.05 }, {
		{ 0, { open = 1, pitch = 14 } }, { 0.22, { open = 1.12, pitch = 34, y = 0.62, z = 0.24, Reel = { -160, 0, 0 }, spark = { 1, 0, 0.8 } }, e = "out" }, { 0.41, { open = 0.7, pitch = -34, y = 0.02, z = -0.66, Reel = { -200, 0, 0, y = 0.2 }, spark = { 2.2, 0.03, 1.4 } }, e = "in" }, { 0.56, { open = 1.2, pitch = 26, y = 0.3, z = -0.3, Reel = { -120, 0, 0 }, spark = { 1.8, 0.4, 1.2 } }, e = "out" }, { 1, { open = 1, pitch = 14, y = 0, z = 0, Reel = { 0, 0, 0 }, spark = { 0.2, 1, 0 } }, e = "smooth" },
	})
	-- climbs up flat under the clouds and shakes the rain out
	b:film("skill2", { length = 1.45, hit = 0.45, fade = 0.06 }, {
		{ 0, { open = 1, pitch = 14 } }, { 0.36, { open = 1.12, pitch = 58, y = 1.0, roll = 0, Reel = { -300, 0, 0 }, spark = { 1.6, 0, 1.6 } }, e = "out" }, { 0.46, { open = 0.9, pitch = 50, y = 0.84, roll = 10, spark = { 2.2, 0.04, 2 } }, e = "in" }, { 0.62, { open = 1.14, pitch = 58, y = 1.02, roll = 0 }, e = "out" }, { 0.72, { open = 0.9, pitch = 50, y = 0.86, roll = -10, spark = { 2.2, 0.4, 2 } }, e = "in" }, { 0.88, { open = 1.14, pitch = 58, y = 1.02, roll = 0 }, e = "out" }, { 0.98, { open = 0.9, pitch = 50, y = 0.86, roll = 8, spark = { 2, 0.8, 1.8 } }, e = "in" }, { 1.45, { open = 1, pitch = 14, y = 0, roll = 0, Reel = { 0, 0, 0 }, spark = { 0.2, 1, 0 } }, e = "smooth" },
	})
	-- one big loop, then it waits at the top to be struck
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.5 }, {
		{ 0, { open = 1, pitch = 14 } }, { 0.2, { x = 0.5, y = -0.2, roll = -24, spark = { 0.8, 0, 1 } }, e = "smooth" }, { 0.42, { x = 1.3, y = 0.5, roll = -100, spark = { 1.2, 0, 1.4 }, Reel = { -200, 0, 0 } } }, { 0.62, { x = 0.7, y = 1.3, roll = -190, spark = { 1.4, 0, 1.6 } } }, { 0.8, { x = -0.4, y = 1.1, roll = -270, spark = { 1.6, 0, 1.8 }, Reel = { -500, 0, 0 } } }, { 0.98, { x = -0.3, y = 0.4, roll = -345, spark = { 1.8, 0, 2 } } }, { 1.3, { open = 0.94, x = 0, y = 1.0, roll = -360, pitch = 30, spark = { 1.8, 0, 2.4 }, Reel = { -700, 0, 0 } }, e = "out" }, { 1.42, { open = 0.9, y = 1.06, roll = -360, pitch = 32 } },
		{ 1.5, { open = 1.3, y = 0.8, roll = -360, pitch = -12, z = -0.3, spark = { 3.4, 0.03, 3 }, Reel = { -700, 0, 0, y = 0.3 } }, e = "in" }, { 1.56, { open = 1.18, y = 0.84, roll = -354 } }, { 1.62, { open = 1.3, y = 0.8, roll = -366, spark = { 3.4, 0.2, 3 } } }, { 1.7, { open = 1.2, y = 0.84, roll = -358 } }, { 1.8, { open = 1.24, y = 0.8, roll = -360, spark = { 3.2, 0.46, 3 } } }, { 2.12, { open = 1.06, y = 0.34, z = 0, pitch = 8, roll = -360, spark = { 1.6, 0.9, 1.6 }, Reel = { -720, 0, 0 } }, e = "smooth" }, { 2.5, { open = 1, y = 0, pitch = 14, roll = -360, spark = { 0.2, 1, 0 }, Reel = { -720, 0, 0 } }, e = "smooth" },
	})
	-- the string runs out and it finally gets to climb
	b:film("open", { length = 2.5, hold = true, fade = 0.1 }, {
		{ 0, { open = 1, pitch = 14 } }, { 0.26, { open = 0.6, y = -0.5, pitch = 4, spark = { 1, 0, 0.6 } }, e = "in" }, { 0.5, { open = 0.5, y = 0.6, yaw = 150, spark = { 1.4, 0, 1.4 }, Reel = { -600, 0, 0 } } }, { 0.76, { open = 0.7, y = 1.3, yaw = 320, spark = { 1.8, 0, 2 }, Reel = { -1200, 0, 0 } } }, { 0.98, { open = 1.3, y = 1.4, yaw = 360, pitch = -4, spark = { 3, 0.03, 3 }, Reel = { -1440, 0, 0, y = 0.2 } }, e = "back" }, { 1.5, { open = 1.14, y = 1.3, yaw = 360, pitch = 6, roll = 5, spark = { 3, 0.9, 2.6 }, Reel = { -1440, 0, 0 } }, e = "smooth" }, { 2.0, { open = 1.24, y = 1.36, yaw = 360, pitch = 2, roll = -5, spark = { 3.2, 1, 3 } }, e = "smooth" }, { 2.5, { open = 1.2, y = 1.3, yaw = 360, pitch = 3, roll = 0, spark = { 3.2, 1, 3 }, Reel = { -1440, 0, 0 } }, e = "smooth" },
	})
	b:film("close", { length = 0.65, hold = true, fade = 0.05 }, { { 0, { open = 1, pitch = 14 } }, { 0.14, { open = 1.1, y = 0.2, pitch = 20, Reel = { 90, 0, 0 } }, e = "out" }, { 0.4, { open = 0, y = -0.12, pitch = 0, roll = -5, Reel = { 360, 0, 0 } }, e = "in" }, { 0.65, { open = 0, y = 0, roll = 0, Reel = { 360, 0, 0 } }, e = "smooth" } })

	-- ───── aura: string, clouds and lightning ─────
	local function puff(d: any, at: Vector3, w: number, alpha: number, dark: boolean)
		d:ball(at, Vector3.new(w, w * 0.62, w * 0.8), if dark then SHADE else CLOUD, alpha, "smooth")
		d:ball(at + Vector3.new(w * 0.42, -w * 0.06, w * 0.1), Vector3.new(w * 0.7, w * 0.46, w * 0.6), if dark then SHADE else CLOUD, alpha, "smooth")
	end
	s:aura(function(d, t, c)
		local storm, ring, clouds = Binding.drive(c)
		Ink.show(b, d, t, c, { tether, spears }, { rank = rank, corner = corner, sign = sign, hot = storm, shine = GLOW, words = LINE, frame = INK })
		local power = c.power
		local spine = c.bone("Spine")
		local flick = math.floor(t * 16)
		-- the string sags when nobody pulls, and four short cords hold the kite
		local hand = c.bone("Reel").Position
		local knot = (spine * CFrame.new(0, 0.1, 1.1)).Position
		local gap = (knot - hand).Magnitude
		local sag = math.clamp(2.9 - gap, 0, 1.4) * 0.5 + 0.06
		local pts, n = {}, if d.low then 4 else 7
		for i = 0, n do
			local u = i / n
			pts[i + 1] = hand:Lerp(knot, u) - Vector3.new(0, sag * 4 * u * (1 - u), 0)
		end
		d:path(pts, 0.045, 0.045, CORD, power, power, "smooth")
		if not d.low then
			for _, q in { { "CoverF", 1.3 }, { "CoverB", -1.3 } } do
				d:beam(knot, (c.bone(q[1]) * CFrame.new(q[2] :: number, 0.45, 0.3)).Position, 0.03, CORD, 0.9 * power, "smooth")
			end
			d:beam(knot, (spine * CFrame.new(0, 1.2, 0.28)).Position, 0.03, CORD, 0.9 * power, "smooth")
			d:beam(knot, (spine * CFrame.new(0, -1.0, 0.28)).Position, 0.03, CORD, 0.9 * power, "smooth")
		end
		-- weather that follows it around
		local around = if top then 8 else math.min(8, 3 + math.floor(clouds * 1.8))
		if d.low then
			around = math.min(around, 3)
		end
		local wide = if top then 2.6 else 2 + 0.2 * math.min(clouds, 3)
		for i = 1, around do
			local a = t * (0.35 + 0.35 * math.min(storm, 3)) + i * 6.2832 / around
			local at = spine.Position + Vector3.new(math.cos(a) * wide, -1.25 + (if top then 0.35 else 0) + 0.16 * math.sin(t * 1.3 + i * 2), math.sin(a) * wide * 0.72)
			puff(d, at, 0.5 + 0.12 * (i % 3) + 0.1 * math.min(clouds, 3), 0.92 * power, i % 2 == 0)
			if (flick + i * 5) % (if storm > 0.8 then 6 else 34) < 2 then
				d:zap(at, at + Vector3.new(math.sin(i * 9.1 + flick) * 0.5, -0.75, math.cos(i * 4.7 + flick) * 0.4), 0.06, BOLT, power, flick + i, 0.5)
			end
		end
		if storm > 0.7 then
			-- sparks jump along the yard
			local k = math.min(1, storm - 0.7)
			for q = 1, if d.low then 1 else 2 do
				local cover = if q == 1 then "CoverF" else "CoverB"
				local tip = (c.bone(cover) * CFrame.new((if q == 1 then 1 else -1) * 2.2, 0.45, 0.16)).Position
				local up = (flick + q) % 2 == 0
				d:zap(tip, (spine * CFrame.new(0, if up then 2.2 else -1.9, 0)).Position, 0.08, if up then BOLT else VIOLET, k * power, flick * 3 + q, 0.6)
			end
		end
		if storm > 1.7 and ring > 0.01 and ring < 0.7 then
			-- struck from above, forks below
			local crown = (spine * CFrame.new(0, 2.2, 0)).Position
			d:zap(crown + Vector3.new(0.8, 5.5, 0.4), crown, 0.3 * (1 - ring), BOLT, power, flick * 7, 1)
			d:zap(crown + Vector3.new(-0.9, 5.2, -0.3), crown, 0.16 * (1 - ring), LILAC, power, flick * 11, 1.2)
			for i = 1, if d.low then 1 else 3 do
				local a = i * 2.1 + flick
				d:zap(spine.Position - Vector3.new(0, 0.6, 0), spine.Position + Vector3.new(math.cos(a) * 1.7, -2.3, math.sin(a) * 1.4), 0.12, BOLT, (1 - ring) * power, flick * 13 + i, 0.9)
			end
		end
		if top then
			-- three small kites practise behind it
			for i = 1, 3 do
				local a = t * 0.7 + i * 2.094
				local at = spine.Position + Vector3.new(math.cos(a) * 2.7, 1.5 + 0.35 * math.sin(t * 1.4 + i * 2), math.sin(a) * 2)
				local cf = CFrame.new(at) * CFrame.Angles(0.25, 0, math.sin(t * 2 + i) * 0.3)
				local color = if i == 1 then BOLT elseif i == 2 then VIOLET else Color3.fromHex("F0647C")
				d:box(cf * CFrame.Angles(0, 0, math.pi / 4), Vector3.new(0.4, 0.4, 0.04), color, power, "smooth")
				d:post(cf * CFrame.new(0, 0, 0.03), 0.04, 0.6, CORD, power, "smooth")
				local bits = {}
				for q = 0, 4 do
					bits[q + 1] = (cf * CFrame.new(math.sin(t * 5 - q * 0.9 + i) * 0.05 * q, -0.28 - q * 0.17, 0)).Position
				end
				d:path(bits, 0.05, 0.03, color, power, 0.5 * power, "smooth")
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0.2, -0.4), ring, 2.5 + math.min(storm, 3) * 0.3, VIOLET, BOLT)
		Binding.seal(d, spine * CFrame.new(0, 0.2, 1.0), 2.9, t * 0.8, math.clamp((storm - 1.9) / 1.1, 0, 1), DEEP, BOLT, 4)
		Binding.glow(d, c, if storm > 1 and flick % 3 == 0 then BOLT else VIOLET, storm, power)
	end)
end
