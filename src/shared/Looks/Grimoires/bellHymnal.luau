--!strict
-- Bell Hymnal: opened wide, both covers together are one bell, with a clapper hanging from the spine.
-- Habit: it swings on a yoke nobody holds, and rings a little at the end of every swing.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Ease = Kit.Ease

local GOLD, LIGHT, DEEP, ROSE = Color3.fromHex("FFC83F"), Color3.fromHex("FFF0B3"), Color3.fromHex("C97F12"), Color3.fromHex("FF7E8A")
local BRASS = Color3.fromHex("E9A62F")

local INK, LINE = Color3.fromHex("5A2F55"), Color3.fromHex("9B7F55")

-- ───── what the pages show ─────
-- 1: a tune. The lines wave and the notes hop along them, one after the other
local function tune(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	for n, p in { l, r } do
		local function wave(x: number): number
			return math.sin((x + (n - 1) * 2.1) * 1.9 - t * 2.6) * 0.17
		end
		for i = 0, 2 do
			local points = {}
			for j = 0, 4 do
				local x = -0.95 + j * 0.475
				points[j + 1] = { x, -0.62 + i * 0.46 + wave(x) }
			end
			p:trace(points, 0.08, LINE, k)
		end
		for i = 1, 3 do
			local x = -0.66 + (i - 1) * 0.62
			local hop = math.max(0, math.sin(t * 4.49 - (i + (n - 1) * 3) * 1.047))
			local y = -0.62 + ((i * 2 + n) % 3) * 0.46 + wave(x) + hop * 0.3
			local big = (1 + hop * 0.3) * k
			local color = if hop > 0.5 then GOLD:Lerp(ROSE, 0.45) else INK
			p:oval(x, y, 0.38 * big, 0.29 * big, 24, color, 1, 0.02)
			p:line(x + 0.14 * big, y + 0.04, x + 0.14 * big, y + 0.62 * big, 0.1, color, 1, 0.02)
			p:line(x + 0.14 * big, y + 0.62 * big, x + 0.36 * big, y + 0.42 * big, 0.12, color, 1, 0.02)
		end
	end
end
-- 2: a bell swings on one page, a small bird sings along on the other
local function sing(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local turn = math.sin(t * 2.244) * 30
	local cos, sin = math.cos(math.rad(turn)), math.sin(math.rad(turn))
	local function at(x: number, y: number): (number, number)
		return x * cos - y * sin, 0.8 + x * sin + y * cos
	end
	l:line(-0.6, 0.88, 0.6, 0.88, 0.16, INK, k)
	local cx, cy = at(-sin * 0.5, -1.36)
	l:oval(cx, cy, 0.26, 0.26, 0, ROSE, k)
	local x, y = at(0, -0.62)
	l:oval(x, y, 0.78 * k, 1.08 * k, turn, BRASS, 1, 0.012)
	x, y = at(0, -0.94)
	l:box(x, y, 0.98 * k, 0.5 * k, turn, BRASS, 1, 0.016)
	x, y = at(0, -1.16)
	l:box(x, y, 1.18 * k, 0.17 * k, turn, INK, 1, 0.022)
	x, y = at(0, -0.72)
	l:box(x, y, 0.8 * k, 0.12 * k, turn, INK, 1, 0.022)
	-- it rings at the end of every swing
	for side = -1, 1, 2 do
		local loud = math.clamp(side * sin * 3 - 0.5, 0, 1)
		if loud > 0.05 then
			local a = if side > 0 then 0 else 180
			l:arc(side * 0.5, -0.1, 0.26 + 0.1 * loud, a - 40, a + 40, 2, 0.1, ROSE, k, loud)
		end
	end
	local beat = math.abs(math.sin(t * 4.49))
	local up = beat * 0.09
	r:line(-0.9, -0.68, 0.9, -0.62, 0.12, LINE, k)
	r:line(0.0, -0.3, -0.04, -0.64, 0.08, INK, k)
	r:line(0.18, -0.3, 0.18, -0.64, 0.08, INK, k)
	r:petal(0.38, -0.12 + up, 0.62 * k, 0.24, -24 + beat * 14, INK, 1, 0.01)
	r:oval(0.12, -0.06 + up, 0.82 * k, 0.68 * k, -14, ROSE, 1, 0.014)
	r:oval(-0.22, 0.3 + up, 0.52 * k, 0.5 * k, 0, ROSE, 1, 0.018)
	r:petal(0.34, 0.06 + up, 0.5 * k, 0.28, 200 + beat * 26, GOLD, 1, 0.03)
	r:oval(-0.28, 0.36 + up, 0.12, 0.14, 0, INK, k, 0.034)
	r:petal(-0.42, 0.3 + up, 0.3 * k, 0.12, 176 - beat * 24, INK, 1, 0.02)
	r:petal(-0.42, 0.26 + up, 0.24 * k, 0.1, 186 + beat * 26, INK, 1, 0.02)
	for i = 1, 2 do
		local go = (t * 0.55 + i * 0.5) % 1
		local a = math.sin(go * math.pi) * k
		local nx, ny = -0.6 + math.sin(go * 6 + i) * 0.14, 0.42 + go * 0.62
		r:oval(nx, ny, 0.22, 0.17, 20, INK, a)
		r:line(nx + 0.08, ny, nx + 0.08, ny + 0.32, 0.08, INK, a)
	end
end

-- what it earns, seen from the page side: corners from level 5, small things that rise from level 10
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	local color = if rank >= 4 then GOLD else BRASS
	p:petal(x, y, 0.6, 0.18, if out > 0 then 180 else 0, color)
	p:petal(x, y, 0.6, 0.18, -90 * up, color)
	p:oval(x - out * 0.08, y - up * 0.08, 0.24, 0.24, 0, ROSE, 1, 0.03)
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	-- little bells
	local cf = at * CFrame.Angles(0, 0, math.sin(t * 7 + i * 2) * 0.4)
	d:ball(cf, Vector3.new(w * 0.66, w * 0.9, w * 0.5), GOLD, a, "smooth")
	d:box(cf * CFrame.new(0, -w * 0.34, 0), Vector3.new(w * 0.94, w * 0.18, w * 0.5), DEEP, a, "smooth")
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local bright = rank >= 2
	local top = rank >= 4
	s:palette({
		bell = if top then "E8A828" else "D39A45", bellPale = if top then "F5C24E" else "E6B560", bellDeep = if top then "BF7C1C" else "966430", lip = if rank >= 1 then "ECB037" else "A8712F", band = if bright then "F5A93A" elseif rank >= 1 then "FFD468" else "E8C07A", dark = "2B1A2E",
		wood = "7A3F4F", woodPale = "9C5566", iron = "3A3144", rope = "F3E2C0", red = "C23A55", pipe = if rank >= 1 then "EEC66A" else "E6C68A",
		page = "DFD0A9", pageEdge = "C2A974", pageLine = "9B7F55", note = if bright then "F09A28" else "5A2F55", ink = "5A2F55",
	})
	local b = Binding.new(s, { w = 1.9, thick = 0.54, pw = 1.36, ph = 1.68, py = -0.12, lean = 18, leaves = { 0.985, 0.9, -0.9, -0.985 } })
	local metal: any = { mat = "metal" }

	b:both(function(p, side)
		-- half a bell: round shoulder, straight waist, wide mouth
		p:oval(-0.24, 0.5, 1.5, 0.5, 2.24, 0.1, 0.46, "bell", metal)
		p:plate(0.0, -1.0, 1.4, 0.62, 0.09, 0.2, "bell", metal)
		p:corner({ 1.38, -1.0 }, { 1.86, -1.0 }, { 1.38, -0.12 }, 0.09, 0.2, "bell", metal)
		p:oval(0.02, -0.3, 1.52, -0.3, 1.5, 0.1, 0.44, "bell", { mat = "metal", d = 2, shadow = false })
		p:rod(0.0, -1.13, 1.92, -1.13, 0.38, 0.06, "lip", metal)
		p:dome(1.93, -1.13, 0.42, 0.06, 0.21, "lip", metal)
		-- raised bands
		local glow: any = if bright then { mat = "neon", shadow = false } else { mat = "metal", shadow = false }
		p:plate(0.0, 0.56, 1.47, 0.64, 0.19, 0.32, "band", glow)
		p:plate(0.0, -0.78, 1.72, -0.71, 0.11, 0.3, "band", glow)
		p:plate(0.0, -0.9, 1.8, -0.86, 0.1, 0.28, "band", { mat = glow.mat, shadow = false, d = 2 })
		if side == 1 then
			-- five organ pipes
			for i = -2, 2 do
				local x, h = 0.84 + i * 0.21, 1.02 - math.abs(i) * 0.2
				p:rod(x, -0.62, x, -0.62 + h, 0.18, 0.37, "pipe", { mat = "metal", shadow = false })
				p:spike(x, -0.6, x, -0.72, 0.17, 0.37, "pipe", { mat = "metal", d = 3, shadow = false })
				p:plate(x - 0.05, -0.42, x + 0.05, -0.33, 0.45, 0.03, "dark", { d = 2, shadow = false, line = false })
			end
		else
			-- a line of a song
			for i = 0, 3 do
				p:bar(0.36, -0.26 + i * 0.15, 1.28, -0.2 + i * 0.15, 0.03, 0.335, 0.03, "bellDeep", { d = 2, shadow = false, line = false })
			end
			for _, q in { { 0.56, -0.12 }, { 0.82, 0.04 }, { 1.08, -0.04 } } do
				p:oval(q[1] - 0.09, q[2] - 0.03, q[1] + 0.09, q[2] + 0.03, 0.13, 0.35, 0.07, "band", { d = 2, shadow = false, mat = glow.mat })
				p:plate(q[1] + 0.05, q[2], q[1] + 0.09, q[2] + 0.34, 0.35, 0.04, "band", { d = 2, shadow = false, mat = glow.mat })
			end
		end
		-- rivets along the shoulder
		p:around(0.62, 0.5, 0.9, 20, 78, 3, function(x, y)
			p:dome(x, y, 0.13, 0.2, 0.09, "band", { mat = glow.mat, d = 2, shadow = false })
		end)
		if rank >= 3 then
			-- real pipes rise over the shoulder
			for i, q in { { 0.42, 1.36, 1.2 }, { 0.7, 1.28, 0.94 }, { 0.98, 1.1, 0.74 }, { 1.24, 0.82, 0.58 } } do
				p:rod(q[1], q[2], q[1] + 0.03 * i, q[2] + q[3], 0.24, 0.02, "pipe", { mat = "metal", d = if i % 2 == 1 then 1 else 2 })
				p:rod(q[1] + 0.03 * i - 0.003, q[2] + q[3] - 0.03, q[1] + 0.03 * i + 0.003, q[2] + q[3] + 0.06, 0.3, 0.02, "lip", { mat = "metal", d = 2, shadow = false })
			end
		end
	end)

	-- spine: a slim bell of its own, so the mouth runs all the way round
	s:cyl("Spine", 1.0, 0.36, { 0, -1.13, 0.04 }, "lip", metal)
	s:cyl("Spine", 0.74, 0.46, { 0, -0.78, 0.08 }, "bellDeep", metal)
	s:cyl("Spine", 0.58, 1.5, { 0, 0.14, 0.1 }, "bellDeep", metal)
	s:ball("Spine", { 0.94, 0.96, 0.74 }, { 0, 1.12, 0.1 }, "bell", metal)
	s:cyl("Spine", 0.68, 0.1, { 0, 0.6, 0.1 }, "band", { mat = if bright then "neon" else "metal", d = 2, shadow = false })

	-- yoke and crown
	s:bone("Yoke", "Spine", { 0, 1.52, 0.1 })
	s:curve("Yoke", { { -0.32, -0.04, 0, 0.17 }, { -0.27, 0.34, 0, 0.17 }, { 0.27, 0.34, 0, 0.17 }, { 0.32, -0.04, 0, 0.17 } }, 6, "lip", metal)
	s:box("Yoke", { 1.56, 0.28, 0.34 }, { 0, 0.58, 0 }, "wood", { mat = "wood" })
	s:box("Yoke", { 1.2, 0.12, 0.26 }, { 0, 0.77, 0 }, "woodPale", { mat = "wood", d = 2 })
	for _, side in { 1, -1 } do
		s:box("Yoke", { 0.13, 0.36, 0.42 }, { side * 0.42, 0.57, 0 }, "iron", { mat = "metal", d = 2 })
		s:ball("Yoke", { 0.3, 0.36, 0.36 }, { side * 0.84, 0.58, 0 }, "lip", metal)
	end

	-- clapper
	s:bone("Clap", "Spine", { 0, 0.98, 0.62 })
	s:ball("Clap", { 0.2, 0.2, 0.3 }, { 0, 0, -0.08 }, "iron", { mat = "metal", d = 2 })
	s:cyl("Clap", 0.1, 2.2, { 0, -1.1, 0 }, "iron", metal)
	s:ball("Clap", { 0.5, 0.54, 0.5 }, { 0, -2.34, 0 }, "lip", metal)
	s:cyl("Clap", 0.2, 0.2, { 0, -2.66, 0 }, "iron", { mat = "metal", d = 2 })

	-- bell rope with a woolly grip
	local rope = s:chain("Rope", "Spine", 6, { 0.3, -1.24, 0.0 }, { 0, -0.24, 0 })
	for i, bone in rope do
		local fat = i >= 3 and i <= 5
		s:cyl(bone, if fat then 0.2 else 0.08, 0.27, { 0, -0.12, 0 }, if i == 3 or i == 5 then "red" else "rope", { mat = "cloth", shadow = false })
	end
	s:sway(rope, { stiff = 34, damp = 3.6, lift = 55, wind = 7 })

	-- ───── animation ─────
	-- spark: x volume, y ring (0 to 1), z how many notes
	-- swing: the whole bell turns about its yoke. clap: where the clapper is
	local function swing(o: any, turn: number, clap: number?): any
		local a, open = math.rad(turn), o.open or 1
		o.roll = turn
		o.x = (o.x or 0) + 1.35 * math.sin(a)
		o.y = (o.y or 0) + 1.35 * (1 - math.cos(a))
		o.Clap = b:mid(open, { 0, 0, clap or 0, z = -0.62 * (1 - math.min(open, 1)) })
		o.Yoke = b:mid(open, { 0, 0, -turn * 0.35 })
		return o
	end
	local HOLD = function(y: number): any
		return { 0, 0, 0, x = 0, y = y, z = 0, e = "hold" }
	end
	-- one swing there and back. The loop is two of them, so there is time to turn the page
	local beat: { any } = {
		{ 0, swing({ pitch = 9, spark = { 0.3, 0, 0 } }, 9, -15) }, { 0.7, swing({ pitch = 10, spark = { 0.1, 0.72, 0 } }, 0, 7), e = "lin" }, { 1.0, swing({ pitch = 10, spark = { 0, 1, 0 } }, -6.4, 13), e = "lin" }, { 1.4, swing({ pitch = 9, Spark = HOLD(0) }, -9, 15), e = "out" },
		{ 2.1, swing({ pitch = 10, spark = { 0.1, 0.72, 0 } }, 0, -7), e = "lin" }, { 2.4, swing({ pitch = 10, spark = { 0, 1, 0 } }, 6.4, -13), e = "lin" }, { 2.8, swing({ pitch = 9, Spark = HOLD(0) }, 9, -15), e = "out" },
	}
	local tune2 = table.clone(beat)
	for i = 2, #beat do
		table.insert(tune2, { beat[i][1] + 2.8, beat[i][2], e = beat[i].e } :: any)
	end
	b:film("idle", { length = 5.6, loop = true, cues = { { 2.8, "chimes" } }, waves = b:flutter(3, 1.4, { { "CoverF", "ry", 3, 1.4 }, { "CoverB", "ry", -3, 1.4 } }) }, Ink.turning(b, 5.6, tune2, { { 0.9, 1, 0.75 }, { 3.9, 1, 0.75 } }))
	b:film("rest", { length = 2.8, loop = true, waves = { { "Book", "ry", 4, 2.8 } } }, {
		{ 0, swing({ open = 0 }, 5, -9) }, { 1.4, swing({ open = 0 }, -5, 9), e = "smooth" }, { 2.8, swing({ open = 0 }, 5, -9), e = "smooth" },
	})
	-- swings in on a rope that is not there, and rings itself open
	b:film("appear", { length = 1.35, fade = 0 }, {
		{ 0, swing({ open = 0, y = 3.4, x = -1.6 }, -52, -20) }, { 0.42, swing({ open = 0, y = 0, x = 0 }, 26, -34), e = "in" }, { 0.5, swing({ open = 0, spark = { 0.8, 0.02, 0.6 } }, 28, 22), e = "in" }, { 0.8, swing({ open = 1.1, y = 0.2, pitch = 0, spark = { 1.6, 0.4, 1.4 } }, -14, 16), e = "back" }, { 1.08, swing({ open = 1.04, pitch = 8, spark = { 0.8, 0.8, 0.6 } }, 9, -14), e = "smooth" }, { 1.35, swing({ open = 1, pitch = 9, spark = { 0, 1, 0 } }, 0, 0), e = "smooth" },
	})
	-- one knock
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, swing({ open = 1, pitch = 10 }, 0, 0) }, { 0.07, swing({ open = 1.06, pitch = 13, z = 0.08 }, -9, 20), e = "out" }, { 0.14, swing({ open = 0.92, pitch = 4, z = -0.14, spark = { 1, 0.02, 0.6 } }, 7, -24), e = "in" }, { 0.28, swing({ open = 1.02, pitch = 11, spark = { 0.5, 0.5, 0.3 } }, -3, 10), e = "out" }, { 0.42, swing({ open = 1, pitch = 10, spark = { 0, 1, 0 } }, 0, 0), e = "smooth" },
	})
	-- one toll
	b:film("skill1", { length = 1.05, hit = 0.42, fade = 0.05 }, {
		{ 0, swing({ open = 1, pitch = 10 }, 0, 0) }, { 0.24, swing({ open = 1.04, pitch = 14, y = 0.1 }, -34, 24), e = "out" }, { 0.4, swing({ open = 1.16, pitch = -4, z = -0.3, spark = { 2, 0.02, 2 } }, 30, -34), e = "in" }, { 0.46, swing({ open = 1.1, pitch = -2, z = -0.26, spark = { 2, 0.12, 2 } }, 26, -20) }, { 0.5, swing({ open = 1.15, pitch = -4, z = -0.26, spark = { 1.9, 0.2, 1.8 } }, 29, -24) }, { 0.76, swing({ open = 1.02, pitch = 8, spark = { 1, 0.7, 0.8 } }, -11, 18), e = "smooth" }, { 1.05, swing({ open = 1, pitch = 10, spark = { 0, 1, 0 } }, 0, 0), e = "smooth" },
	})
	-- three bright strokes, left right left
	b:film("skill2", { length = 1.35, hit = 0.45, fade = 0.06 }, {
		{ 0, swing({ open = 1, pitch = 10 }, 0, 0) }, { 0.18, swing({ open = 1.04, y = 0.14, spark = { 0.6, 0, 0.4 } }, 12, 20), e = "out" }, { 0.3, swing({ open = 0.96, y = 0.2, spark = { 1.3, 0, 1.2 } }, -14, -30), e = "in" }, { 0.52, swing({ open = 1.04, y = 0.26, spark = { 1, 0.8, 1.2 } }, -4, -8), e = "out" }, { 0.6, swing({ open = 0.96, y = 0.28, Spark = { 0, 0, 0, x = 1.5, y = 0, z = 1.4, e = "hold" } }, 14, 30), e = "in" },
		{ 0.82, swing({ open = 1.04, y = 0.32, spark = { 1.2, 0.8, 1.4 } }, 4, 8), e = "out" }, { 0.9, swing({ open = 0.94, y = 0.34, Spark = { 0, 0, 0, x = 1.8, y = 0, z = 1.6, e = "hold" } }, -16, -34), e = "in" }, { 1.35, swing({ open = 1, pitch = 10, spark = { 0, 1, 0 } }, 0, 0), e = "smooth" },
	})
	-- swings all the way up, stops, and comes down on everyone
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.48 }, {
		{ 0, swing({ open = 1, pitch = 10 }, 0, 0) }, { 0.34, swing({ open = 1.04, y = 0.2, spark = { 0.6, 0, 0.4 } }, 24, -18), e = "smooth" }, { 0.76, swing({ open = 1.04, y = 0.4, spark = { 1, 0, 0.6 } }, -44, 22), e = "smooth" }, { 1.2, swing({ open = 1.06, y = 0.6, spark = { 1.6, 0, 0.6 } }, 78, -20), e = "smooth" }, { 1.3, swing({ open = 1.06, y = 0.62, spark = { 1.8, 0, 0.6 } }, 80, -14) },
		{ 1.48, swing({ open = 1.26, y = 0.1, z = -0.4, pitch = -8, spark = { 3.4, 0.02, 3 } }, -26, 40), e = "in" }, { 1.54, swing({ open = 1.16, y = 0.12, z = -0.36, pitch = -4, spark = { 3.4, 0.08, 3 } }, -20, 28) }, { 1.6, swing({ open = 1.25, y = 0.12, z = -0.36, pitch = -8, spark = { 3.3, 0.14, 2.8 } }, -25, 32) }, { 1.66, swing({ open = 1.17, y = 0.12, z = -0.34, pitch = -5, spark = { 3.2, 0.2, 2.6 } }, -21, 26) }, { 1.74, swing({ open = 1.22, y = 0.14, z = -0.3, pitch = -6, spark = { 3, 0.3, 2.4 } }, -22, 26) },
		{ 2.1, swing({ open = 1.06, y = 0.1, pitch = 6, spark = { 1.6, 0.8, 1 } }, 13, -20), e = "smooth" }, { 2.5, swing({ open = 1, pitch = 10, spark = { 0, 1, 0 } }, 0, 0), e = "smooth" },
	})
	b:film("open", { length = 2.5, hold = true, fade = 0.1 }, {
		{ 0, swing({ open = 1, pitch = 10 }, 0, 0) }, { 0.3, swing({ open = 0.7, y = -0.4, pitch = 12, spark = { 0.6, 0, 0.4 } }, -16, 18), e = "in" }, { 0.76, swing({ open = 1.24, y = 1.0, pitch = -2, spark = { 2.6, 0.02, 2.4 } }, 20, -34), e = "back" }, { 1.3, swing({ open = 1.14, y = 1.1, pitch = 2, spark = { 2.6, 0.9, 1.4 } }, -4, 8), e = "smooth" }, { 1.5, swing({ open = 1.24, y = 1.15, pitch = -2, Spark = { 0, 0, 0, x = 3.1, y = 0.02, z = 2.4, e = "hold" } }, -18, 32), e = "in" }, { 2.2, swing({ open = 1.16, y = 1.2, pitch = 1, spark = { 3, 0.96, 1.4 } }, 6, -10), e = "smooth" }, { 2.5, swing({ open = 1.18, y = 1.2, pitch = 0, spark = { 3.2, 1, 1.4 } }, 10, -16), e = "smooth" },
	})
	-- softly
	b:film("close", { length = 0.75, hold = true, fade = 0.05 }, { { 0, swing({ open = 1, pitch = 10 }, 0, 0) }, { 0.4, swing({ open = 0.14, pitch = 2 }, 3, -4), e = "smooth" }, { 0.75, swing({ open = 0 }, 0, 0), e = "smooth" } })

	-- ───── aura: rings of sound and notes that float off ─────
	local function note(d: any, at: Vector3, size: number, lean: number, color: Color3, alpha: number, flag: boolean)
		local cf = CFrame.new(at) * CFrame.Angles(0, 0, lean)
		d:ball(cf * CFrame.Angles(0, 0, 0.35), Vector3.new(size * 0.62, size * 0.42, size * 0.3), color, alpha)
		d:post(cf * CFrame.new(size * 0.26, size * 0.55, 0), size * 0.1, size * 1.1, color, alpha)
		if flag then
			d:box(cf * CFrame.new(size * 0.44, size * 0.98, 0) * CFrame.Angles(0, 0, -0.6), Vector3.new(size * 0.42, size * 0.13, size * 0.08), color, alpha)
		end
	end
	s:aura(function(d, t, c)
		local loud, ring, many = Binding.drive(c)
		Ink.show(b, d, t, c, { tune, sing }, { rank = rank, corner = corner, sign = sign, hot = loud, shine = GOLD, words = LINE })
		local power, open = c.power, Binding.ajar(c)
		local spine = c.bone("Spine")
		-- the mouth of the bell rings outward, flat like water
		if ring > 0.01 and ring < 0.99 then
			local out = Ease.outQuad(ring)
			local mouth = spine * CFrame.new(0, -1.2, -0.2)
			local strength = (1 - ring) * power * (0.55 + 0.45 * math.min(1, loud))
			for i = 0, if d.low then 1 else 2 do
				local r = (1.2 + out * (1.1 + math.min(loud, 3) * 0.7)) * (1 - i * 0.16)
				d:ring(mouth, r, (0.13 - i * 0.03) * (1.3 - ring), if i == 1 then LIGHT else GOLD, strength)
			end
			if loud > 0.8 then
				Binding.wave(d, spine * CFrame.new(0, 0.1, -0.4), ring, 2.4 + math.min(loud, 3) * 0.4, GOLD, LIGHT)
			end
		end
		-- notes
		local n = math.min(if d.low then 4 else 12, (if bright then 4 else 3) + math.floor(many * 3))
		for i = 1, n do
			local x = (t * (0.24 + 0.1 * math.min(many, 2)) + i * 0.618) % 1
			local side = if i % 2 == 0 then 1 else -1
			local far = 0.9 + 0.8 * open + 0.9 * Ease.rand(i * 3.7)
			local at = (spine * CFrame.new(side * (far + 0.5 * x), -0.5 + x * 2.9, -0.8 - 0.5 * open)).Position + Vector3.new(math.sin(t * 2.2 + i * 1.9) * 0.16, 0, 0)
			note(d, at, 0.34 + 0.08 * (i % 3), math.sin(t * 2.6 + i) * 0.3, if i % 4 == 0 then ROSE elseif i % 2 == 0 then BRASS else GOLD, Ease.bump(x) * power, i % 3 ~= 0)
		end
		if top or loud > 2.3 then
			-- eight small bells circle and swing
			local k = if top then 1 else math.clamp((loud - 2.3) * 2, 0, 1)
			for i = 1, if d.low then 4 else 8 do
				local a = t * 0.6 + i * 0.7854
				local at = CFrame.new(spine.Position + Vector3.new(math.cos(a) * 2.6, 0.5 + math.sin(t * 1.6 + i * 1.2) * 0.2, math.sin(a) * 2.6)) * CFrame.Angles(math.sin(t * 5 + i) * 0.35, -a, 0)
				d:cone(at * CFrame.new(0, -0.18, 0), 0.19 * k, 0.4 * k, BRASS, power, "metal")
				d:ball(at * CFrame.new(0, 0.06, 0), 0.22 * k, BRASS, power, "metal")
				d:ball(at * CFrame.new(math.sin(t * 5 + i + 0.6) * 0.05, -0.24, 0), 0.1 * k, LIGHT, power)
			end
		end
		Binding.seal(d, spine * CFrame.new(0, 0.2, 1.0), 2.8, t * 0.6, math.clamp((loud - 1.9) / 1.1, 0, 1), DEEP, LIGHT, 8)
		Binding.glow(d, c, GOLD, loud + 0.2, power)
	end)
end
