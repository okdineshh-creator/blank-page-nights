--!strict
-- Molten Ledger: two church windows of coloured glass, and a small furnace pot on the spine that never cools.
-- Habit: the ink is still running. It creeps along the lead, gathers under the sill and drips.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Sketch = require(script.Parent.Shared.Sketch)
local Ease = Kit.Ease

local PINK, HOT, GOLD, WINE, BLUSH = Color3.fromHex("FF5FA8"), Color3.fromHex("FF8A2B"), Color3.fromHex("FFC04A"), Color3.fromHex("B02A86"), Color3.fromHex("FF9CC8")
local PANES = { PINK, HOT, Color3.fromHex("A85BE0"), GOLD }

local LINE = Color3.fromHex("B36381")
local STEEL, DARK, GLOW = Color3.fromHex("B79AAE"), Color3.fromHex("632E54"), Color3.fromHex("7A2A1C")

-- ───── what the pages show ─────
-- 1: the pot tips, the glass runs over the fold into a mould, and a blade cools in it
local function pour(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 4.6) % 1
	local run = math.clamp(x * 6, 0, 1) * math.clamp((0.66 - x) * 9, 0, 1)
	local level = math.clamp((x - 0.2) / 0.46, 0, 1)
	local cool = math.clamp((x - 0.68) / 0.2, 0, 1)
	local gone = math.clamp((x - 0.93) / 0.07, 0, 1)
	-- the pot on its chain, over the fire
	l:line(-0.3, 1.08, -0.3, 0.74, 0.06, LINE, k)
	l:trace({ { -0.78, 0.7 }, { -0.3, 0.78 }, { 0.18, 0.6 } }, 0.07, LINE, k, 1, 0.01)
	l:trace({ { -0.78, 0.66 }, { -0.66, 0.16 }, { -0.04, 0.1 }, { 0.2, 0.54 } }, 0.15, STEEL, k, 1, 0.026)
	l:oval(-0.3, 0.36, 0.66 * k, 0.4 * k, 0, HOT, 1, 0.012, "neon")
	l:oval(-0.3, 0.44, 0.4 * k, 0.16 * k, 0, GOLD, 1, 0.022, "neon")
	l:flame(-0.32, -0.58, 0.56 * k, t, WINE, HOT, GOLD)
	-- what runs out of it
	if run > 0.02 then
		l:line(0.24, 0.52, 0.3, 0.52 - 1.2 * run, 0.1, HOT, k, 0.034, "neon")
		l:part({ { 0.3, -0.7 }, { 1.04, -0.74 } }, 0, run, 0.1, HOT, k, 0.034, "neon")
		r:part({ { -1.04, -0.74 }, { 0, -0.74 } }, 0, run, 0.1, HOT, k, 0.034, "neon")
	end
	l:line(-0.9 * k, -0.84, 1.04, -0.84, 0.07, LINE, k, 0.01)
	r:line(-1.04, -0.84, 0.9 * k, -0.84, 0.07, LINE, k, 0.01)
	-- the mould
	r:trace({ { -0.2, -0.56 }, { -0.2, 0.52 }, { 0, 1.0 }, { 0.2, 0.52 }, { 0.2, -0.56 } }, 0.07, STEEL, k, 1, 0.024)
	r:line(-0.5 * k, -0.6, 0.5 * k, -0.6, 0.13, STEEL, 1, 0.03)
	r:line(0, -0.66, 0, -1.08, 0.1, LINE, k, 0.02)
	if level > 0.03 then
		r:line(0, -0.52, 0, -0.52 + 1.32 * level, 0.22, HOT:Lerp(PINK, cool), k * (1 - gone), 0.014, "neon")
	end
	for i = 1, 5 do
		local go = (t * 0.9 + i * 0.21) % 1
		r:petal(-0.8 + i * 0.27, -0.4 + go * 1.3, 0.14, 0.05, 90 + math.sin(go * 6 + i) * 30, if i % 2 == 0 then HOT else GOLD, k * math.sin(go * math.pi) * (1 - cool), 0.03, "neon")
	end
end
-- 2: the same round window twice. On one page it is whole, on the other it breaks and mends itself
local function window(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local wave = math.clamp(math.sin(t * 1.4) * 1.6, 0, 1)
	for i = 0, 11 do
		local a = i * 30 + t * 7
		local c, n = Sketch.way(a)
		local lit = 0.5 + 0.5 * math.sin(t * 2.2 - i * 0.524)
		local color = PANES[i % 4 + 1]:Lerp(DARK, 0.5 * (1 - lit))
		l:petal(c * 0.17, n * 0.17, 0.68 * k, 0.18, a, color, 1, 0.012 + 0.002 * (i % 2))
		local far = 0.17 + wave * (0.16 + 0.3 * Ease.rand(i * 3.3))
		r:petal(c * far, n * far, (0.68 - 0.2 * wave) * k, 0.18, a + wave * 150 * (Ease.rand(i * 7.1) - 0.5), color, 1, 0.012 + 0.002 * (i % 2))
	end
	l:arc(0, 0, 0.95, 0, 360, 12, 0.08, STEEL, k, 1, 0.026)
	l:box(0, 0, 0.2 * k, 0.2 * k, 45 + t * 20, GOLD, 1, 0.04, "neon")
	for i = 0, 3 do
		r:arc(0, 0, 0.95 + 0.06 * wave, i * 90 + 8 + wave * 9, i * 90 + 82 + wave * 9, 3, 0.08, STEEL, k, 1, 0.026)
	end
	r:box(0, 0, (0.2 + 0.2 * wave) * k, (0.2 + 0.2 * wave) * k, 45 - t * 20, HOT, 1, 0.04, "neon")
end

-- what it earns, seen from the page side: corners from level 5, small things that rise from level 10
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	-- three panes of glass
	for i = 0, 2 do
		local color = if rank >= 4 and i ~= 1 then GOLD else PANES[(i + (if up > 0 then 0 else 2)) % 4 + 1]
		p:box(x - out * (if i == 2 then 0.32 else 0.04), y - up * (if i == 1 then 0.32 else 0.04), 0.23, 0.23, 45, color)
	end
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	-- splinters that have not cooled yet
	local cf = at * CFrame.Angles(math.sin(t * 2 + i) * 0.5, 0, t * 0.8 + i * 1.9)
	d:ball(cf, Vector3.new(w * 0.36, w * 1.25, 0.06), PANES[i % 4 + 1], a)
	d:ball(cf, Vector3.new(w * 0.12, w * 0.8, 0.09), GOLD, a)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local lit = rank >= 2
	local top = rank >= 4
	s:palette({
		iron = "2A2030", ironPale = "4A3A52", trim = if rank >= 1 then "F2B144" else "7B5F74", trimPale = if rank >= 1 then "FFD98A" else "9C7E92", wood = "5E3828",
		back = "3B1238", rose = if lit then "D8327F" else "D9407F", wine = if lit then "8E2375" else "95306F", flame = if lit then "EA6A20" else "E0723A", honey = if lit then "F0A22E" else "E7AE4C", violet = if lit then "7433B8" else "7C48AE", blush = if lit then "E070A6" else "DE84AC",
		hot = "FF962E", hotPale = "FFD061",
		page = "281126", pageEdge = "7A3A58", pageLine = "8A4A62", ink = if lit then "F07A2A" else "9A2F6A",
	})
	local b = Binding.new(s, { w = 1.72, thick = 0.5, pw = 1.36, ph = 1.62, py = -0.24, lean = 18, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 2 })
	local metal: any = { mat = "metal" }
	local molten: any = { mat = "neon", shadow = false }
	-- from level 10 the light comes through the glass
	local shine: any = if lit then { mat = "neon", shadow = false } else { mat = "smooth" }
	local shine2: any = if lit then { mat = "neon", shadow = false, d = 2 } else { mat = "smooth", shadow = false, d = 2 }

	b:both(function(p, side)
		local c = if side == 1 then { "rose", "flame", "violet", "wine", "honey", "blush" } else { "flame", "rose", "wine", "violet", "blush", "honey" }
		-- panes, coloured all the way through, pointed at the top
		p:plate(0.04, -1.16, 0.83, -0.2, 0.04, 0.13, c[3], shine)
		p:plate(0.81, -1.16, 1.6, -0.2, 0.05, 0.12, c[4], shine)
		p:plate(0.04, -0.2, 0.83, 0.44, 0.05, 0.12, c[1], shine)
		p:plate(0.81, -0.2, 1.6, 0.44, 0.04, 0.13, c[2], shine)
		p:oval(0.08, 0.36, 0.82, 1.56, 0.44, 0.05, 0.12, c[5], shine)
		p:oval(1.56, 0.36, 0.82, 1.56, 0.44, 0.05, 0.12, c[6], shine)
		p:corner({ 0.82, 0.43 }, { 0.26, 0.43 }, { 0.82, 1.34 }, 0.03, 0.16, c[2], shine)
		p:corner({ 0.82, 0.43 }, { 1.38, 0.43 }, { 0.82, 1.34 }, 0.03, 0.16, c[1], shine)
		if rank >= 1 then
			-- round panes in every corner
			for _, q in { { 0.3, -0.88, "honey" }, { 1.34, -0.88, "blush" }, { 0.28, 0.2, "violet" }, { 1.36, 0.2, "honey" }, { 0.82, 0.8, "honey" } } do
				p:disc(q[1] :: number, q[2] :: number, 0.34, 0.19, 0.04, "trim", { mat = "metal", d = 2, shadow = false })
				p:dome(q[1] :: number, q[2] :: number, 0.25, 0.2, 0.08, q[3] :: string, shine2)
			end
		end
		-- lead lines, on both sides
		p:bar(0.82, 0.2, 0.82, 1.6, 0.075, -0.02, 0.23, "iron", { mat = "metal", d = 2 })
		p:bar(0.04, 0.43, 1.6, 0.43, 0.09, -0.02, 0.24, "iron", metal)
		p:bar(0.82, -0.7, 0.82, -1.16, 0.06, -0.02, 0.22, "iron", { mat = "metal", d = 2 })
		for _, q in { { 0.5, -0.54, 0.06, -1.12 }, { 1.14, -0.54, 1.58, -1.12 }, { 0.5, 0.14, 0.06, 0.42 }, { 1.14, 0.14, 1.58, 0.42 }, { 0.82, 0.56, 0.28, 1.06 }, { 0.82, 0.56, 1.36, 1.06 }, { 0.28, 0.44, 0.56, 1.34 }, { 1.36, 0.44, 1.08, 1.34 } } do
			p:bar(q[1], q[2], q[3], q[4], 0.05, -0.01, 0.2, "iron", { mat = "metal", d = 2, shadow = false })
		end
		-- one drop of hot glass
		p:disc(0.82, -0.2, 1.02, 0.18, 0.08, "trim", metal)
		p:disc(0.82, -0.2, 0.88, 0.205, 0.08, "back")
		p:oval(0.82, -0.52, 0.82, -0.04, 0.46, 0.26, 0.14, "hot", molten)
		p:spike(0.82, -0.14, 0.82, 0.2, 0.37, 0.25, "hot", molten)
		p:oval(0.76, -0.47, 0.78, -0.2, 0.18, 0.33, 0.08, "hotPale", { mat = "neon", shadow = false, d = 2 })
		-- iron frame, pointed like a church window
		p:rod(1.6, -1.16, 1.6, 0.42, 0.15, 0.1, "iron", metal)
		p:rod(0.05, -1.16, 0.05, 0.42, 0.13, 0.1, "iron", metal)
		p:vine({ { 0.05, 0.38, 0.1, 0.13 }, { 0.2, 1.06, 0.1, 0.14 }, { 0.82, 1.66, 0.1, 0.12 } }, 3, "iron", metal)
		p:vine({ { 1.6, 0.38, 0.1, 0.15 }, { 1.44, 1.06, 0.1, 0.14 }, { 0.82, 1.66, 0.1, 0.12 } }, 3, "iron", metal)
		p:plate(-0.04, -1.32, 1.76, -1.14, 0.0, 0.24, "iron", metal)
		p:rod(-0.02, -1.15, 1.74, -1.15, 0.09, 0.22, "trim", { mat = "metal", d = 2 })
		-- points on top and on the outer corner
		p:dome(0.82, 1.66, 0.24, 0.0, 0.2, "trim", metal)
		p:spike(0.82, 1.7, 0.82, 2.12, 0.16, 0.1, "trim", metal)
		p:rod(1.72, -1.14, 1.72, 0.5, 0.17, 0.08, "ironPale", metal)
		p:spike(1.72, 0.5, 1.72, 0.98, 0.25, 0.08, "trim", metal)
		p:dome(1.72, 0.5, 0.25, -0.04, 0.24, "trim", { mat = "metal", d = 2 })
		-- what has already run over the sill
		p:oval(0.44, -1.2, 0.44, -1.6, 0.15, 0.12, 0.15, "hot", molten)
		p:oval(1.22, -1.22, 1.22, -1.48, 0.13, 0.12, 0.13, "hot", { mat = "neon", shadow = false, d = 2 })
		p:oval(0.62, -1.24, 0.62, -1.42, 0.11, 0.12, 0.11, "hotPale", { mat = "neon", shadow = false, d = 2 })

		-- a fan of broken glass behind the arch
		local fan = "Fan" .. (if side == 1 then "F" else "B")
		s:bone(fan, p.bone, { side * 0.82, 0.5, -0.03 })
		if rank >= 3 then
			local q = Binding.pen(s, fan, side)
			for i, r in { { 158, 1.36 }, { 128, 1.72 }, { 90, 1.9 }, { 54, 1.76 }, { 24, 1.4 } } do
				local a = math.rad(r[1])
				local n = Vector2.new(math.cos(a), math.sin(a))
				local w = 0.17
				q:tri({ n.X * 0.5 - n.Y * w, n.Y * 0.5 + n.X * w }, { n.X * 0.5 + n.Y * w, n.Y * 0.5 - n.X * w }, { n.X * r[2], n.Y * r[2] }, (i % 2) * -0.05, 0.05, c[i], { mat = if i % 2 == 1 then "neon" else "smooth", a = 0.12, shadow = false, d = if i % 2 == 1 then 1 else 2 })
			end
		end
	end)

	-- spine: an iron cage around a core that still glows
	s:cyl("Spine", 0.28, 2.3, { 0, 0.02, 0.1 }, "hot", molten)
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		s:cyl("Spine", 0.09, 2.4, { math.cos(a) * 0.23, 0.02, 0.1 + math.sin(a) * 0.23 }, "iron", { mat = "metal", d = if i < 2 then 1 else 2 })
	end
	for i, y in { 1.12, 0.42, -0.34, -1.1 } do
		s:cyl("Spine", if i == 1 or i == 4 then 0.62 else 0.56, 0.13, { 0, y, 0.1 }, if i == 1 or i == 4 then "iron" else "trim", { mat = "metal", d = if i == 1 or i == 4 then 1 else 2 })
	end
	b.S:spike(0, -1.16, 0, -1.62, 0.5, 0.1, "iron", metal)

	-- furnace pot
	s:bone("Pot", "Spine", { 0, 1.42, 0.1 })
	s:ball("Pot", { 0.78, 0.62, 0.78 }, { 0, 0.06, 0 }, "iron", metal)
	s:cyl("Pot", 0.78, 0.36, { 0, 0.22, 0 }, "iron", metal)
	s:cyl("Pot", 0.92, 0.12, { 0, 0.43, 0 }, "trim", metal)
	s:cyl("Pot", 0.76, 0.05, { 0, 0.48, 0 }, "hotPale", molten)
	s:cyl("Pot", 0.34, 0.16, { 0, -0.24, 0 }, "ironPale", { mat = "metal", d = 2 })
	for _, side in { 1, -1 } do
		s:curve("Pot", { { side * 0.36, 0.3, 0, 0.09 }, { side * 0.62, 0.26, 0, 0.09 }, { side * 0.4, -0.02, 0, 0.09 } }, 3, "trim", { mat = "metal", d = 2 })
	end
	s:ball("Pot", { 0.18, 0.42, 0.1 }, { 0.16, 0.28, -0.4 }, "hot", molten)
	s:ball("Pot", { 0.13, 0.28, 0.1 }, { -0.12, 0.34, -0.41 }, "hot", { mat = "neon", shadow = false, d = 2 })
	s:ball("Pot", { 0.18, 0.46, 0.1 }, { -0.14, 0.26, 0.4 }, "hot", { mat = "neon", shadow = false, d = 2 })

	-- glassblower's pipe, hung on the back. The bubble at its end is drawn by the aura
	s:bone("Pipe", "Spine", { 0, 0.86, 0.52 })
	s:cyl("Pipe", 0.09, 2.3, { 0, -0.9, 0 }, "ironPale", metal)
	s:cyl("Pipe", 0.15, 0.56, { 0, -0.02, 0 }, "wood", { mat = "wood" })
	s:cyl("Pipe", 0.17, 0.08, { 0, -0.32, 0 }, "trim", { mat = "metal", d = 2 })
	s:cyl("Pipe", 0.15, 0.12, { 0, 0.3, 0 }, "trim", { mat = "metal", d = 2 })

	s:bone("Rose", "Spine", { 0, 0.1, 0.02 }) -- no shape: the wheel window of level 20 turns here

	-- ───── animation ─────
	-- spark: x heat, y ring (0 to 1), z how much glass flies
	local function rose(o: any, turn: number): any
		o.Rose = b:mid(o.open, { 0, 0, turn, e = "lin" })
		return o
	end
	local waves: { { any } } = { { "Book", "y", 0.12, 2.6 }, { "Book", "ry", 4, 5.2 }, { "Book", "rz", 1.6, 2.6, 0.25 }, { "CoverF", "ry", 3.5, 2.6, 0.1 }, { "CoverB", "ry", -3.5, 2.6, 0.1 }, { "Pipe", "rz", 6, 2.6, 0.2 }, { "Pot", "rx", 4, 2.6, 0.4 } }
	b:film("idle", { length = 5.2, loop = true, cues = { { 2.0, "tink" } }, waves = b:flutter(3, 1.7, waves) }, Ink.turning(b, 5.2, {
		{ 0, rose({ pitch = 10, spark = { 0.2, 0, 0 } }, 0) }, { 1.7, { pitch = 10, Pot = { 0, 0, 0 }, spark = { 0.2, 0, 0 } } }, { 2.1, { pitch = 9, roll = 2, Pot = { 0, 0, -20 }, spark = { 0.7, 0, 0.4 } }, e = "back" }, { 2.5, { roll = 1, Pot = { 0, 0, -17 }, spark = { 0.6, 0, 0.4 } } }, { 3.0, { pitch = 10, roll = 0, Pot = { 0, 0, 7 }, spark = { 0.3, 0, 0.2 } }, e = "smooth" }, { 3.4, { Pot = { 0, 0, 0 } }, e = "smooth" }, { 5.2, rose({ pitch = 10, spark = { 0.2, 0, 0 } }, 60) },
	}, { { 0.5, 1, 0.75 }, { 3.6, 1, 0.75 } }))
	b:film("rest", { length = 4, loop = true, waves = { { "Book", "y", 0.09, 2 }, { "Book", "ry", 5, 4 }, { "Pipe", "rz", 5, 2 } } }, {
		{ 0, rose({ open = 0, spark = { 0.1, 0, 0 } }, 0) }, { 2.2, { open = 0, Pot = { 0, 0, 0 } } }, { 2.28, { Pot = { 0, 0, 6 }, spark = { 0.5, 0, 0.2 } } }, { 2.36, { Pot = { 0, 0, -6 } } }, { 2.44, { Pot = { 0, 0, 6 } } }, { 2.52, { Pot = { 0, 0, -5 } } }, { 2.6, { Pot = { 0, 0, 3 } } }, { 2.7, { Pot = { 0, 0, 0 } } }, { 4, rose({ open = 0, spark = { 0.1, 0, 0 } }, 60) },
	})
	-- lands white hot, rings like a dropped glass, and cools open
	b:film("appear", { length = 1.35, fade = 0 }, {
		{ 0, rose({ open = 0, y = 4, roll = 18, spark = { 2.4, 0, 0.6 } }, 0) }, { 0.4, { open = 0, y = -0.3, roll = -3, spark = { 2.6, 0.02, 2.4 } }, e = "in" }, { 0.56, { open = 0.1, y = 0.18, roll = 4, Pot = { 0, 0, 16 }, spark = { 2, 0.4, 2 } }, e = "out" }, { 0.66, { open = 0.04, y = 0, roll = -3, Pot = { 0, 0, -12 } } }, { 0.96, { open = 1.14, pitch = 2, roll = 0, Pot = { 0, 0, 7 }, spark = { 1.4, 0.8, 1 } }, e = "back" }, { 1.35, rose({ open = 1, pitch = 10, Pot = { 0, 0, 0 }, spark = { 0.2, 1, 0 } }, 0), e = "smooth" },
	})
	-- flicks a hot blob off the pot
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, { open = 1, pitch = 10 } }, { 0.07, { open = 0.94, pitch = 19, z = 0.12, Pot = { 26, 0, 0 } }, e = "out" }, { 0.15, { open = 1.08, pitch = -12, z = -0.2, Pot = { -44, 0, 0 }, spark = { 1.2, 0, 1 } }, e = "in" }, { 0.26, { open = 1.02, pitch = 4, Pot = { 14, 0, 0 }, spark = { 0.8, 0, 0.6 } } }, { 0.42, { open = 1, pitch = 10, Pot = { 0, 0, 0 }, spark = { 0.2, 0, 0 } }, e = "smooth" },
	})
	-- a wide sweep, like fanning cards
	b:film("skill1", { length = 1.05, hit = 0.42, fade = 0.05 }, {
		{ 0, { open = 1, pitch = 10 } }, { 0.22, { open = 0.7, pitch = 12, yaw = 44, roll = 9, y = 0.1, FanF = { 0, 0, 14 }, FanB = { 0, 0, -14 }, spark = { 1, 0, 0.4 } }, e = "out" }, { 0.42, { open = 1.24, pitch = -4, yaw = -38, roll = -8, z = -0.3, FanF = { 0, 0, -22 }, FanB = { 0, 0, 22 }, Pot = { 0, 0, 26 }, spark = { 2, 0.03, 2.4 } }, e = "in" }, { 0.62, { open = 1.18, yaw = -30, roll = -5, z = -0.2, Pot = { 0, 0, 10 }, spark = { 1.6, 0.45, 2 } }, e = "out" }, { 1.05, { open = 1, pitch = 10, yaw = 0, roll = 0, FanF = { 0, 0, 0 }, FanB = { 0, 0, 0 }, Pot = { 0, 0, 0 }, spark = { 0.2, 1, 0 } }, e = "smooth" },
	})
	-- climbs, leans over and pours
	b:film("skill2", { length = 1.45, hit = 0.45, fade = 0.06 }, {
		{ 0, { open = 1, pitch = 10 } }, { 0.22, { open = 0.94, pitch = 24, y = 0.5, Pot = { 14, 0, 0 }, spark = { 1, 0, 0.2 } }, e = "out" }, { 0.45, { open = 1.16, pitch = -42, y = 0.62, z = -0.3, Pot = { -52, 0, 0 }, Pipe = { 30, 0, 0 }, spark = { 2.2, 0.04, 1.6 } }, e = "in" }, { 0.72, { open = 1.1, pitch = -36, y = 0.66, z = -0.28, Pot = { -44, 0, 6 }, Pipe = { 24, 0, 0 }, spark = { 2.2, 0.4, 1.6 } }, e = "smooth" }, { 1.0, { open = 1.14, pitch = -40, y = 0.62, Pot = { -50, 0, -6 }, spark = { 1.8, 0.9, 1.4 } }, e = "smooth" }, { 1.45, { open = 1, pitch = 10, Pot = { 0, 0, 0 }, Pipe = { 0, 0, 0 }, spark = { 0.2, 1, 0 } }, e = "smooth" },
	})
	-- shuts, heats up, shakes, and goes to pieces on purpose
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.48 }, {
		{ 0, rose({ open = 1, pitch = 10 }, 0) }, { 0.3, { open = 0.5, y = 0.2, spark = { 1, 0, 0.2 } }, e = "smooth" }, { 0.6, { open = 0, y = 0.4, spark = { 1.6, 0, 0.2 } }, e = "in" }, { 0.76, { open = 0, y = 0.5, roll = 3, spark = { 1.9, 0, 0.3 } } }, { 0.84, { open = 0, roll = -3 } }, { 0.92, { open = 0, roll = 4, y = 0.6 } }, { 1.0, { open = 0.03, roll = -4, spark = { 2.3, 0, 0.4 } } }, { 1.07, { open = 0.02, roll = 5 } }, { 1.14, { open = 0.05, roll = -5, y = 0.7, spark = { 2.7, 0, 0.5 } } }, { 1.22, { open = 0, roll = 0, y = 0.56, spark = { 2.8, 0, 0 } }, e = "smooth" }, { 1.36, { open = 0, y = 0.5, spark = { 1.8, 0, 0 } } },
		{ 1.48, { open = 1.3, pitch = -10, y = 0.86, z = -0.3, FanF = { 0, 0, -26 }, FanB = { 0, 0, 26 }, Pot = { -20, 0, 0 }, spark = { 3.4, 0.03, 3 } }, e = "back" }, { 1.8, { open = 1.2, pitch = -4, y = 0.8, Pot = { 10, 0, 0 }, spark = { 3.2, 0.46, 3 } }, e = "smooth" }, { 2.14, { open = 1.08, pitch = 5, y = 0.4, FanF = { 0, 0, -8 }, FanB = { 0, 0, 8 }, Pot = { 0, 0, 0 }, spark = { 1.6, 0.9, 1.6 } }, e = "smooth" }, { 2.5, rose({ open = 1, pitch = 10, y = 0, z = 0, FanF = { 0, 0, 0 }, FanB = { 0, 0, 0 }, spark = { 0.2, 1, 0 } }, 90), e = "smooth" },
	})
	b:film("open", { length = 2.5, hold = true, fade = 0.1 }, {
		{ 0, rose({ open = 1, pitch = 10 }, 0) }, { 0.28, { open = 0.6, y = -0.4, spark = { 1, 0, 0.3 } }, e = "in" }, { 0.8, { open = 1.24, y = 1.0, pitch = -4, Pot = { -18, 0, 0 }, FanF = { 0, 0, -16 }, FanB = { 0, 0, 16 }, spark = { 2.6, 0.04, 2.4 } }, e = "back" }, { 1.3, { open = 1.14, y = 1.12, pitch = 2, Pot = { 0, 0, 14 }, spark = { 3, 0.8, 1.8 } }, e = "smooth" }, { 1.8, { open = 1.22, y = 1.18, pitch = -1, Pot = { 0, 0, -14 }, spark = { 3.2, 1, 2 } }, e = "smooth" }, { 2.5, rose({ open = 1.2, y = 1.2, pitch = 0, Pot = { 0, 0, 0 }, FanF = { 0, 0, -12 }, FanB = { 0, 0, 12 }, spark = { 3.2, 1, 2 } }, 120), e = "smooth" },
	})
	b:film("close", { length = 0.7, hold = true, fade = 0.05 }, { { 0, rose({ open = 1, pitch = 10 }, 0) }, { 0.4, { open = 0, y = -0.08, Pot = { 0, 0, 12 }, spark = { 0.8, 0, 0.3 } }, e = "in" }, { 0.52, { open = 0.05, y = 0.02, Pot = { 0, 0, -7 } }, e = "out" }, { 0.7, rose({ open = 0, y = 0, Pot = { 0, 0, 0 }, spark = { 0.1, 0, 0 } }, 0), e = "smooth" } })

	-- ───── aura: drips, bubbles and flying glass ─────
	local UP = CFrame.Angles(math.pi / 2, 0, 0)
	s:aura(function(d, t, c)
		local heat, ring, many = Binding.drive(c)
		Ink.show(b, d, t, c, { pour, window }, { rank = rank, corner = corner, sign = sign, hot = heat, shine = GLOW, words = LINE, frame = LINE })
		local power = c.power
		local spine = c.bone("Spine")
		-- drops gather under both sills, stretch, and let go
		for i = 1, if d.low then 2 else 4 + math.floor(math.min(heat, 2)) do
			local x = (t * (0.42 + 0.06 * (i % 3)) + i * 0.37) % 1
			local cover = c.bone(if i % 2 == 0 then "CoverF" else "CoverB")
			local at = (cover * CFrame.new((if i % 2 == 0 then 1 else -1) * (0.3 + 1.2 * Ease.rand(i * 4.3)), -1.36, 0.12)).Position
			if x < 0.55 then
				local g = x / 0.55
				d:ball(at - Vector3.new(0, 0.1 * g, 0), Vector3.new(0.1 + 0.07 * g, 0.1 + 0.3 * g * g, 0.1 + 0.07 * g), HOT, power)
			else
				local f = (x - 0.55) / 0.45
				d:ball(at - Vector3.new(0, 0.2 + 3 * f * f, 0), Vector3.new(0.13, 0.2 + 0.2 * f, 0.13), if f > 0.6 then PINK else HOT, (1 - f * f) * power)
			end
		end
		-- the pipe breathes a bubble in and out
		local mouth = c.bone("Pipe") * CFrame.new(0, -2.1, 0)
		local breath = 0.5 + 0.5 * math.sin(t * 1.7)
		local size = 0.36 + 0.26 * breath + 0.12 * math.min(heat, 2)
		d:ball(mouth * CFrame.new(0, -size * 0.42, 0), Vector3.new(size, size * (1.08 + 0.05 * math.sin(t * 6)), size), PINK, 0.5 * power, "glass")
		d:ball(mouth * CFrame.new(-size * 0.2, -size * 0.24, -size * 0.3), size * 0.18, BLUSH, 0.9 * power)
		-- loose bubbles
		for i = 1, if d.low then 2 else 4 do
			local x = (t * 0.16 + i * 0.27) % 1
			local w = (0.14 + 0.12 * Ease.rand(i * 2.9)) * math.min(1, x * 5)
			local a = i * 2.4 + t * 0.2
			local at = spine.Position + Vector3.new(math.cos(a) * (1.6 + 0.4 * x) + 0.1 * math.sin(t * 3 + i), -0.9 + 3 * x, math.sin(a) * 1.3)
			d:ball(at, Vector3.new(w * (1 + 0.12 * math.sin(t * 5 + i)), w * (1 - 0.12 * math.sin(t * 5 + i)), w), if i % 2 == 0 then PINK else GOLD, Ease.bump(x) * 0.6 * power, "glass")
		end
		if heat > 0.9 then
			-- the pot runs over on both sides
			local pot = (c.bone("Pot") * CFrame.new(0, 0.5, 0)).Position
			local k = math.min(1, (heat - 0.9) * 0.9)
			for q = -1, 1, 2 do
				local pts = {}
				for i = 0, if d.low then 4 else 8 do
					local u = i / (if d.low then 4 else 8) * (0.4 + 0.6 * k)
					pts[i + 1] = pot + spine.RightVector * (q * 1.9 * u) - spine.LookVector * (-0.7 * u) + Vector3.new(math.sin(t * 9 + i) * 0.03, 0.7 * u - 3.3 * u * u, 0)
				end
				d:path(pts, 0.2 * k, 0.05, HOT, power, 0.7 * power)
			end
		end
		if many > 0.6 and ring > 0.01 and ring < 0.99 then
			-- shards fan out
			local out = Ease.outQuad(ring)
			for i = 1, math.min(if d.low then 6 else 16, math.floor(4 + many * 4)) do
				local a = i * 2.4
				local r = 0.7 + out * (1.5 + 1.8 * Ease.rand(i * 7.1))
				local at = spine * CFrame.new(math.cos(a) * r, 0.3 + math.sin(a) * r * 0.85 - 1.2 * ring * ring, -0.5 - out * 0.8)
				d:box(at * CFrame.Angles(t * 3 + i, i * 1.7, a), Vector3.new(0.1 + 0.1 * (i % 3), 0.42 + 0.2 * (i % 2), 0.03), PANES[i % 4 + 1], (1 - ring * ring) * 0.9 * power, "glass")
			end
		end
		local wheel = if top then 1 else math.clamp((heat - 2.4) * 1.4, 0, 1)
		if wheel > 0.02 then
			-- a wheel window with no wall around it
			local mid = c.bone("Rose")
			d:ring(mid * UP, 2.42 * wheel, 0.06, GOLD, 0.9 * power)
			d:ring(mid * UP, 1.96 * wheel, 0.05, WINE, 0.9 * power)
			local n = if d.low then 8 else 16
			for i = 1, n do
				local a = i * 6.2832 / n
				local dir = CFrame.Angles(0, 0, a)
				d:disc(mid * dir * CFrame.new(2.19 * wheel, 0, 0) * UP, 0.19 * wheel, PANES[i % 4 + 1], 0.62 * power)
				if i % 2 == 0 then
					d:box(mid * CFrame.Angles(0, 0, a + 3.1416 / n) * CFrame.new(2.19 * wheel, 0, 0), Vector3.new(0.46 * wheel, 0.05, 0.05), GOLD, 0.8 * power)
				end
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), ring, 2.4 + math.min(heat, 3) * 0.3, PINK, GOLD)
		Binding.seal(d, spine * CFrame.new(0, 0.1, 1.05), 2.75, t * 0.5, math.clamp((heat - 1.9) / 1.1, 0, 1), WINE, GOLD, 6)
		Binding.glow(d, c, if heat > 1 then HOT else PINK, heat, power)
	end)
end
