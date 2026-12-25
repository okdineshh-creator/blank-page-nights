--!strict
-- Tidepool Tales: a scallop with pages inside, and something with four arms that lives in the gutter.
-- Habit: it looks out, looks around, and ducks the moment anyone looks back. Shut, it peeks through the crack.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Sketch = require(script.Parent.Shared.Sketch)

local WATER, PALE, DEEP, PINK = Color3.fromHex("1FA2FF"), Color3.fromHex("A6E6FF"), Color3.fromHex("1466C4"), Color3.fromHex("FF9A5C")
-- the four arms: name, side, first turn, then how each joint bends
local ARMS = {
	{ "ArmA", 1, -52, { 16, 10, -34, -46, -40 } }, { "ArmB", -1, -52, { 16, 10, -34, -46, -40 } }, { "ArmC", 1, -122, { -14, -8, 36, 46, 40 } }, { "ArmD", -1, -122, { -14, -8, 36, 46, 40 } },
} :: { { any } }

-- length of each rib from the middle one outward
local LONG = { 2.08, 2.03, 1.88, 1.64 }

local INK, LINE, GLOW = Color3.fromHex("1F6A86"), Color3.fromHex("2F8A98"), Color3.fromHex("0F4A5C")

-- ───── what the pages show ─────
-- 1: fins cut through the water, and something larger follows below
local function hunters(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	for n, p in { l, r } do
		Sketch.wave(p, 0.12, t * 2 + n * 1.3, k, WATER, 0.05, 0.1, "neon")
	end
	for i = 1, 3 do
		local go = (t * 0.2 + i * 0.36) % 1
		local p, x = Sketch.over(l, r, 1.04 - go * 1.08)
		if math.abs(x) < 0.72 then
			local y = 0.12 + math.sin(t * 3 + i) * 0.04
			local size = (if i == 2 then 1.15 else 0.85) * k
			p:petal(x + 0.1, y - 0.02, 0.66 * size, 0.36 * size, 66, INK, 1, 0.006)
			p:line(x - 0.18 * size, y, x + 0.24 * size, y + 0.56 * size, 0.1, PALE, 1, 0.02)
			p:line(x + 0.24 * size, y + 0.56 * size, x + 0.22 * size, y, 0.08, LINE, 1, 0.018)
			p:line(x + 0.32, y - 0.12, x + 0.66, y - 0.15, 0.05, PALE, 0.7 * k)
		end
	end
	-- the long one under them
	local lead = (t * 0.13) % 1
	for i = 0, 8 do
		local p, x = Sketch.over(l, r, 1.12 - lead * 1.5 + i * 0.042)
		if math.abs(x) < 0.94 then
			local y = -0.62 + math.sin(t * 1.6 - i * 0.6) * 0.1
			local w = 0.42 - math.abs(i - 2) * 0.05
			p:oval(x, y, 0.3 * k, w * k, 0, INK, 1, 0.004 + i * 0.001)
			if i == 1 then
				p:oval(x, y + 0.04, 0.13, 0.09, -14, PINK, k, 0.03, "neon")
			elseif i > 2 and i % 2 == 1 then
				p:petal(x, y + w * 0.36, 0.2 * k, 0.1, 70, LINE, 1, 0.012)
			end
		end
	end
end
-- 2: a sea serpent. Its back comes out of the water again and again, all the way to the other page
local function serpent(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local function arch(p: Ink.Pen, x: number, i: number)
		local high = (0.5 + 0.2 * math.sin(t * 1.7 - i * 1.15)) * k
		local points = {}
		for j = 0, 5 do
			local a = math.pi * j / 5
			points[j + 1] = { x - math.cos(a) * 0.38, -0.62 + math.sin(a) * high * 1.3 }
		end
		p:trace(points, 0.27, INK, 1, 1, 0.006)
		p:trace(points, 0.07, WATER, 1, 1, 0.03, "neon")
		for j = 1, 3 do
			local a = 45 * j
			local c, n = Sketch.way(180 - a)
			p:petal(x + c * 0.44, -0.62 + n * (high * 1.3 + 0.08), 0.24 * k, 0.12, 180 - a, LINE, 1, 0.01)
		end
	end
	arch(l, 0.52, 1)
	arch(r, -0.42, 2)
	arch(r, 0.5, 3)
	-- neck and head
	local sway = math.sin(t * 1.7) * 0.08
	local hx, hy = -0.46 + sway, 0.52 + math.sin(t * 1.7 + 0.8) * 0.06
	l:trace({ { -0.16, -0.62 }, { -0.1, -0.1 }, { -0.22 + sway * 0.5, 0.34 }, { hx + 0.06, hy } }, 0.27, INK, k, 1, 0.006)
	l:trace({ { -0.02, -0.62 }, { 0.04, -0.08 }, { -0.1 + sway * 0.5, 0.42 }, { hx + 0.14, hy + 0.12 } }, 0.06, WATER, k, 1, 0.03, "neon")
	local jaw = 14 + 10 * math.sin(t * 2.3)
	l:petal(hx + 0.12, hy + 0.04, 0.66 * k, 0.26, 176, INK, 1, 0.02)
	l:petal(hx + 0.1, hy - 0.04, 0.5 * k, 0.16, 182 + jaw, LINE, 1, 0.016)
	l:petal(hx + 0.1, hy + 0.08, 0.46 * k, 0.12, 40, PALE, 1, 0.03)
	l:petal(hx + 0.12, hy + 0.02, 0.36 * k, 0.11, 8, PALE, 1, 0.03)
	l:oval(hx - 0.06, hy + 0.08, 0.12, 0.08, 14, PINK, k, 0.05, "neon")
	for n, p in { l, r } do
		Sketch.wave(p, -0.66, t * 2.2 + n * 1.7, k, WATER, 0.06, 0.12, "neon")
		Sketch.wave(p, -0.9, t * 2.2 + n * 1.7 + 1.5, k, LINE, 0.06, 0.13)
	end
end

-- what it earns, seen from the page side: corners from level 5, small things that rise from level 10
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	-- a wave that breaks
	local color = if rank >= 4 then Color3.fromHex("FFC04A") else WATER
	p:petal(x + out * 0.04, y, 0.7, 0.22, if out > 0 then 180 else 0, color)
	p:petal(x + out * 0.04, y, 0.62, 0.22, -90 * up, color)
	p:petal(x - out * 0.06, y - up * 0.06, 0.46, 0.15, math.deg(math.atan2(-up, -out)), PALE, 1, 0.014)
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	-- bubbles
	local size = w * (0.8 + 0.08 * math.sin(t * 5 + i))
	d:ball(at, size, PALE, a * 0.5, "smooth")
	d:ball(at * CFrame.new(-w * 0.16, w * 0.18, w * 0.3), size * 0.26, Color3.new(1, 1, 1), a)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local lit = rank >= 2
	local joints = if lit then 6 else 5
	s:palette({
		rib = "27505E", ribPale = "35697A", shine = "7FD8D0", tip = if rank >= 4 then "E8B048" else "3FA8A4", shellDeep = "143440", ear = "1F4656", deep = "0A1E30", pearl = "CFEAE6", gold = "D9A23C", goldPale = "F2D08A", gilt = if rank >= 4 then "FFC04A" elseif rank >= 1 then "E0A84A" else "7FB8BC",
		star = "8E2E34", starDeep = "5E1C26", barnacle = "6E8088", skin = "26357A", skinPale = "4A66B8", sucker = if lit then "8FE6FF" else "6FA4DC", eye = if lit then "FFC23C" else "FF9A2E", pupil = "0A0C1E", coral = "B02E48", coralPale = "E0586C",
		page = "0F2E38", pageEdge = "2C6470", pageLine = "3A96A0", ink = "1F6FA8", foam = "E2F8FF", leafA = "1F5E48", leafB = "154636",
	})
	local b = Binding.new(s, { w = 2.0, thick = 0.6, pw = 1.48, ph = 1.7, lean = 20, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 5 })

	b:both(function(p, side)
		p:disc(0.98, 0, 2.2, 0.07, 0.14, "shellDeep")
		-- seven fat ribs fan out from the hinge and make the wavy edge; bands of colour run across them
		for i = -3, 3 do
			local k = math.abs(i)
			local deg = i * 19
			local a, long = math.rad(deg), LONG[k + 1]
			local c, n = math.cos(a), math.sin(a)
			local color = if i % 2 == 0 then "rib" else "ribPale"
			p:oval(c * 0.12, n * 0.12, c * (long - 0.02), n * (long - 0.02), 0.6, 0.12, 0.44, color)
			p:dome(c * (long - 0.29), n * (long - 0.29), 0.62, 0.1, 0.21, color, { d = if k % 2 == 1 then 1 else 2 })
			for j, r in { long - 0.3, long - 0.74 } do
				local wide = if j == 1 then 0.27 else 0.22
				p:oval(c * r - n * wide, n * r + c * wide, c * r + n * wide, n * r - c * wide, if j == 1 then 0.17 else 0.11, 0.21 + j * 0.035, 0.24, if j == 1 then "tip" else "shine", { d = j + 1, shadow = false, line = false })
			end
			if rank >= 1 and i < 3 then
				local m = math.rad(deg + 9.5)
				local r = math.min(long, LONG[math.abs(i + 1) + 1]) - 0.1
				p:dome(math.cos(m) * r, math.sin(m) * r, 0.2, 0.2, 0.12, "pearl", { d = 2, shadow = false })
			end
		end
		-- the two ears of the hinge
		for _, up in { 1, -1 } do
			p:tri({ -0.04, up * 1.24 }, { 0.8, up * 1.06 }, { -0.04, up * 0.1 }, 0.1, 0.2, "ear")
			p:bar(0.0, up * 1.2, 0.76, up * 1.03, 0.08, 0.2, 0.06, if rank >= 1 then "gold" else "shine", { d = 2, shadow = false, mat = if rank >= 1 then "metal" else "smooth" })
		end
		-- pearl clasp where the ribs meet
		p:disc(0.4, 0, 0.74, 0.27, 0.14, if rank >= 1 then "gold" else "shellDeep", { mat = if rank >= 1 then "metal" else "smooth" })
		p:dome(0.4, 0, 0.54, 0.33, 0.24, if lit then "sucker" else "pearl", { mat = if lit then "neon" else "smooth" })
		p:dome(0.31, 0.11, 0.13, 0.52, 0.04, "foam", { mat = "neon", d = 2, shadow = false })
		if side == -1 then
			-- a starfish holds on to the back
			for i = 0, 4 do
				local a = math.rad(i * 72 + 34)
				p:oval(1.3, -0.24, 1.3 + math.cos(a) * 0.52, -0.24 + math.sin(a) * 0.52, 0.25, 0.38, 0.17, "star", { d = 2, shadow = false })
			end
			p:dome(1.3, -0.24, 0.3, 0.38, 0.16, "starDeep", { d = 2 })
		else
			for _, m in { { 1.36, 0.5, 0.26 }, { 1.56, 0.36, 0.19 }, { 1.3, -0.62, 0.22 } } do
				p:disc(m[1], m[2], m[3], 0.36, 0.18, "barnacle", { d = 2 })
				p:disc(m[1], m[2], m[3] * 0.5, 0.45, 0.02, "deep", { d = 3, shadow = false, line = false })
			end
		end
		if rank >= 3 then
			-- coral grows from the hinge
			for _, up in { 1, -1 } do
				local k = if up == 1 then 1 else 0.7
				p:vine({ { 0.34, up * 1.02, 0.06, 0.22 * k }, { 0.62, up * (1.0 + 0.5 * k), 0.08, 0.18 * k }, { 0.66, up * (1.0 + 0.98 * k), 0.06, 0.11 * k } }, 3, "coral")
				p:vine({ { 0.6, up * (1.0 + 0.44 * k), 0.08, 0.15 * k }, { 0.94, up * (1.0 + 0.62 * k), 0.1, 0.12 * k }, { 1.06, up * (1.0 + 0.92 * k), 0.08, 0.09 * k } }, 2, "coral", { d = 2 })
				p:oval(0.62, up * (1.0 + 0.6 * k), 0.36, up * (1.0 + 0.96 * k), 0.12 * k, 0.08, 0.12, "coralPale", { d = 2 })
				p:oval(0.92, up * (1.0 + 0.58 * k), 1.3, up * (1.0 + 0.66 * k), 0.11 * k, 0.1, 0.11, "coralPale", { d = 2 })
			end
		end
	end)

	-- hinge
	s:box("Spine", { 0.6, 1.6, 0.12 }, { 0, 0, 0.04 }, "deep")
	for i = -1, 1 do
		s:ball("Spine", { 0.66, 0.86, 0.46 }, { 0, i * 0.68, 0.16 }, if i == 0 then "rib" else "ear")
	end
	for _, up in { 1, -1 } do
		s:cyl("Spine", 0.5, 0.12, { 0, up * 0.34, 0.16 }, if rank >= 1 then "gold" else "shellDeep", { mat = if rank >= 1 then "metal" else "smooth", d = 2 })
	end

	-- the thing in the gutter. Its bone rests where it hides
	s:bone("Den", "Spine", { 0, 0.02, -0.16 })
	s:ball("Den", { 0.74, 1.06, 0.62 }, { 0, 0.36, 0.02 }, "skin")
	s:ball("Den", { 0.66, 0.5, 0.56 }, { 0, -0.12, -0.02 }, "skin", { d = 2 })
	-- a ridge down the middle of the head, and spikes at its sides
	for i = 0, 2 do
		s:ball("Den", { 0.13, 0.32, 0.16 }, { 0, 0.42 + i * 0.2, -0.3 + i * i * 0.05 }, "skinPale", { d = 2, shadow = false, rot = { 24 - i * 8, 0, 0 } })
	end
	for _, side in { 1, -1 } do
		s:ball("Den", { 0.15, 0.56, 0.15 }, { side * 0.38, 0.72, 0.04 }, "skinPale", { rot = { 0, 0, side * -34 }, shadow = false })
		s:ball("Den", { 0.36, 0.17, 0.16 }, { side * 0.19, 0.2, -0.28 }, "eye", { face = "open", shadow = false, mat = "neon", rot = { 0, 0, side * 24 } })
		s:ball("Den", { 0.06, 0.19, 0.12 }, { side * 0.18, 0.195, -0.325 }, "pupil", { face = "open", shadow = false, line = false })
		s:ball("Den", { 0.48, 0.18, 0.28 }, { side * 0.21, 0.33, -0.2 }, "skin", { rot = { 0, 0, side * 24 }, shadow = false })
		s:box("Den", { 0.32, 0.05, 0.12 }, { side * 0.19, 0.2, -0.3 }, "pupil", { face = "blink", shadow = false, line = false, rot = { 0, 0, side * 24 } })
	end
	s.info.blinks = true
	if rank >= 4 then
		-- crown of pearls
		s:cyl("Den", 0.56, 0.12, { 0, 0.76, 0 }, "gold", { mat = "metal" })
		for i = 0, 4 do
			local a = math.rad(i * 72 - 90)
			s:ball("Den", { 0.17, 0.36, 0.17 }, { math.cos(a) * 0.26, 0.92, math.sin(a) * 0.26 }, "gold", { mat = "metal" })
			s:ball("Den", { 0.13, 0.13, 0.13 }, { math.cos(a) * 0.27, 1.08, math.sin(a) * 0.27 }, "pearl", { d = 2, shadow = false })
		end
	end
	for _, arm in ARMS do
		local name, side = arm[1] :: string, arm[2] :: number
		for j = 1, joints do
			local bone = name .. j
			if j == 1 then
				s:bone(bone, "Den", { side * 0.24, if arm[3] > -90 then 0 else -0.2, -0.2 }, { -34, 0, side * arm[3] })
			else
				s:bone(bone, name .. (j - 1), { 0, 0.29, 0 }, { 0, 0, side * arm[4][j - 1] })
			end
			local w = 0.33 - j * 0.035
			s:ball(bone, { w, 0.4, w }, { 0, 0.15, 0 }, if j >= joints - 1 then "skinPale" else "skin", { shadow = false, d = if j < 4 then 1 else 2 })
			if j > 1 and j < 6 then
				s:ball(bone, { w * 0.55, w * 0.55, 0.07 }, { 0, 0.16, -w * 0.46 }, "sucker", { shadow = false, line = false, d = if j % 2 == 0 then 2 else 3, mat = if lit then "neon" else "smooth" })
			end
		end
	end

	-- seaweed bookmark
	local weed = s:chain("Weed", "Spine", 5, { 0.05, -1.0, 0.05 }, { 0, -0.27, 0 })
	for i, bone in weed do
		s:ball(bone, { 0.24 - i * 0.02, 0.4, 0.07 }, { if i % 2 == 0 then 0.05 else -0.05, -0.14, 0 }, if i % 2 == 0 then "leafA" else "leafB", { shadow = false })
	end
	s:sway(weed, { stiff = 30, damp = 3.4, lift = 55, wind = 10 })

	-- ───── animation ─────
	-- spark: x water, y ring (0 to 1), z spray
	-- out: how far it has come out. look: where to. lift: arms up or down. curl: tighter tips
	local function it(o: any, out: number, look: number?, lift: number?, curl: number?): any
		o.Den = { 0, look or 0, (look or 0) * -0.2, y = out * 0.1, z = -out * 0.58 }
		local tight = curl or (1 - math.min(out, 1)) * 24
		for _, arm in ARMS do
			local side, up = arm[2] :: number, arm[3] > -90
			o[arm[1] .. 1] = { 0, 0, side * (lift or 0) * (if up then 1 else 0.6) }
			for j = 2, joints do
				o[arm[1] .. j] = { 0, 0, side * tight * (if up then -1 else 1) * (if j > 3 then 1 else 0.4) }
			end
		end
		return o
	end
	-- shut: everything folds toward the opening
	local function shut(o: any, out: number?): any
		o.open = o.open or 0
		o.Den = { 0, 0, 0, z = -0.55 - (out or 0) }
		for k, arm in ARMS do
			o[arm[1] .. 1] = { 0, 0, -(arm[2] :: number) * arm[3] * (if arm[3] > -90 then 1 else 0.98) }
			for j = 2, joints do
				o[arm[1] .. j] = { if k % 2 == 0 then -30 else -24, 0, -(arm[2] :: number) * arm[4][j - 1] }
			end
		end
		return o
	end
	local waves: { { any } } = { { "Book", "y", 0.12, 3 }, { "Book", "rz", 2.5, 6 }, { "CoverF", "ry", 5, 3, 0.1 }, { "CoverB", "ry", -5, 3, 0.1 } }
	local sway: { { any } } = { { "Book", "y", 0.08, 3 }, { "Book", "ry", 5, 6 } }
	for k, arm in ARMS do
		for j = 2, joints do
			table.insert(waves, { arm[1] .. j, "rz", 5 + j * 1.6, 3, k * 0.21 - j * 0.11 })
		end
		table.insert(waves, { arm[1] .. 2, "rx", 9, 2, k * 0.27 })
		table.insert(sway, { arm[1] .. 4, "rx", 12, 1.5, k * 0.2 })
	end
	b:film("idle", { length = 6, loop = true, cues = { { 1.0, "bubbles" }, { 5.08, "splash" } }, waves = b:flutter(3, 2, waves) }, Ink.turning(b, 6, {
		{ 0, it({ pitch = 10 }, 0) }, { 0.7, it({ pitch = 10 }, 0) }, { 1.2, it({ pitch = 10 }, 1, 0, 6), e = "back" }, { 1.9, it({ pitch = 10 }, 1.05, 30, 4) }, { 2.8, it({ pitch = 10 }, 1.05, 30, 4) }, { 3.3, it({ pitch = 10 }, 1.05, -30, 8) },
		{ 4.2, it({ pitch = 10 }, 1.05, -30, 8) }, { 4.6, it({ pitch = 10 }, 1.15, 0, 12) }, { 5.0, it({ pitch = 10 }, 1.15, 0, 12) }, { 5.16, it({ pitch = 12, y = -0.03 }, -0.05, 0, -10, 34), e = "in" }, { 6, it({ pitch = 10 }, 0) },
	}, { { 0.15, 1, 0.8 }, { 5.0, 1, 0.8 } }))
	b:film("rest", { length = 6, loop = true, waves = sway }, {
		{ 0, shut({}) }, { 1.6, shut({}) }, { 2.1, shut({ open = 0.2, spark = { 0.3, 0, 0 } }, 0.7) }, { 3.5, shut({ open = 0.2, spark = { 0.3, 0, 0 } }, 0.78) }, { 3.64, shut({ open = 0, y = -0.05, spark = { 0.2, 0, 1 } }, 0), e = "in" }, { 3.8, shut({ open = 0.03, y = 0.03 }), e = "out" }, { 4, shut({}), e = "in" }, { 6, shut({}) },
	})
	-- shoots out of a splash and claps open
	b:film("appear", { length = 1.25, fade = 0 }, {
		{ 0, shut({ y = -2.6, roll = 200, spark = { 0.6, 0, 3 } }) }, { 0.46, shut({ y = 0.75, roll = 20, spark = { 0.6, 0, 2 } }), e = "out" }, { 0.62, shut({ y = 0.4, roll = 0, spark = { 0.4, 0, 0.4 } }), e = "in" }, { 0.8, it({ open = 1.2, y = 0.1, pitch = 0, spark = { 1.4, 0.2, 2 } }, 0.1), e = "back" }, { 1.02, it({ open = 0.96, pitch = 10, spark = { 0.6, 0.6, 0.4 } }, 1, 0, 14), e = "back" }, { 1.25, it({ open = 1, pitch = 10, spark = { 0, 1, 0 } }, 0), e = "smooth" },
	})
	-- one clap of the shell
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, it({ open = 1, pitch = 10 }, 0) }, { 0.06, it({ open = 1.2, pitch = 14, z = 0.1 }, 0.2), e = "out" }, { 0.15, it({ open = 0.36, pitch = 0, z = -0.24, spark = { 0.9, 0, 1.6 } }, 0), e = "in" }, { 0.27, it({ open = 1.1, pitch = 9, spark = { 0.4, 0, 0.5 } }, 0.5, 0, 14), e = "out" }, { 0.42, it({ open = 1, pitch = 10 }, 0), e = "smooth" },
	})
	-- four arms go up and come down together
	b:film("skill1", { length = 0.95, hit = 0.42, fade = 0.05 }, {
		{ 0, it({ open = 1, pitch = 10 }, 0) }, { 0.26, it({ open = 1.16, pitch = 26, y = 0.4, z = 0.3, spark = { 0.8, 0, 0 } }, 1.3, 0, 56, -8), e = "out" }, { 0.4, it({ open = 1.1, pitch = -18, y = -0.3, z = -0.4, spark = { 2, 0, 2.6 } }, 1.5, 0, -64, 10), e = "in" }, { 0.62, it({ open = 1.06, pitch = -8, y = -0.1, spark = { 1.4, 0.45, 0.8 } }, 1.2, 0, -30, 4) }, { 0.95, it({ open = 1, pitch = 10, spark = { 0, 1, 0 } }, 0), e = "smooth" },
	})
	-- lies on its back and spins like a drain
	b:film("skill2", { length = 1.4, hit = 0.45, fade = 0.06 }, {
		{ 0, it({ open = 1, pitch = 10 }, 0) }, { 0.2, it({ open = 0.8, pitch = 46, yaw = 30, y = 0.1, spark = { 0.6, 0, 0 } }, 0.2), e = "out" }, { 0.45, it({ open = 1.16, pitch = 72, yaw = -220, y = -0.1, spark = { 2, 0, 1.6 } }, 0.9, 0, -14, -22), e = "in" }, { 1.0, it({ open = 1.16, pitch = 72, yaw = -640, y = 0.05, spark = { 2, 0.4, 1.6 } }, 0.9, 0, -14, -22), e = "lin" }, { 1.4, it({ open = 1, pitch = 10, yaw = -720, spark = { 0, 1, 0 } }, 0), e = "out" },
	})
	-- shuts, swells, and lets the tide out
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.44 }, {
		{ 0, it({ open = 1, pitch = 10 }, 0) }, { 0.22, shut({ y = -0.2, spark = { 0.6, 0, 1.4 } }), e = "in" }, { 0.5, shut({ open = 0.1, y = -0.1, roll = 5, spark = { 1, 0, 0.6 } }, 0.2) }, { 0.62, shut({ y = -0.1, roll = -5, spark = { 1.2, 0, 1 } }), e = "in" }, { 0.86, shut({ open = 0.16, y = 0.1, roll = 6, spark = { 1.6, 0, 0.8 } }, 0.3) }, { 0.98, shut({ y = 0.1, roll = -6, spark = { 1.8, 0, 1.4 } }), e = "in" },
		{ 1.24, shut({ y = -0.5, roll = 0, spark = { 2.2, 0, 0.4 } }) }, { 1.44, it({ open = 1.34, y = 0.7, pitch = -8, spark = { 3.4, 0, 3 } }, 2.1, 0, 44, -14), e = "back" }, { 1.72, it({ open = 1.24, y = 0.6, pitch = -14, spark = { 3.2, 0.3, 2 } }, 2.2, 0, -40, 4), e = "in" }, { 2.0, it({ open = 1.2, y = 0.45, pitch = 0, spark = { 2, 0.8, 0.6 } }, 1.4, 0, 0, 6) }, { 2.5, it({ open = 1, pitch = 10, spark = { 0, 1, 0 } }, 0), e = "smooth" },
	})
	b:film("open", { length = 2.5, hold = true, fade = 0.1 }, {
		{ 0, it({ open = 1, pitch = 10 }, 0) }, { 0.28, it({ open = 0.3, y = -0.5, pitch = 16, spark = { 0.8, 0, 1 } }, 0), e = "in" }, { 0.75, it({ open = 1.3, y = 0.9, pitch = -6, spark = { 2.2, 0.1, 3 } }, 2.0, 0, 40, -12), e = "back" }, { 1.3, it({ open = 1.2, y = 1.0, pitch = 0, spark = { 2.8, 0.9, 1 } }, 2.1, -16, 16, 2) }, { 1.9, it({ open = 1.26, y = 1.1, pitch = -2, spark = { 3.1, 1, 1 } }, 2.2, 16, 34, -8) }, { 2.5, it({ open = 1.22, y = 1.15, pitch = 0, spark = { 3.2, 1, 1 } }, 2.2, 0, 26, -4) },
	})
	b:film("close", { length = 0.65, hold = true, fade = 0.05 }, { { 0, it({ open = 1, pitch = 10 }, 0) }, { 0.14, it({ open = 1.12, y = 0.12 }, -0.1, 0, -10, 40), e = "out" }, { 0.38, shut({ y = -0.12, spark = { 0.2, 0, 1.6 } }), e = "in" }, { 0.5, shut({ open = 0.06, y = 0.06 }), e = "out" }, { 0.65, shut({}), e = "in" } })

	-- ───── aura: bubbles, spray and little lights that swim ─────
	s:aura(function(d, t, c)
		local tide, ring, spray = Binding.drive(c)
		Ink.show(b, d, t, c, { hunters, serpent }, { rank = rank, corner = corner, sign = sign, hot = tide, shine = GLOW, words = LINE, frame = INK })
		local power, open = c.power, Binding.ajar(c)
		local spine = c.bone("Spine")
		local n = if d.low then 4 else 8 + rank
		for i = 1, n do
			local x = (t * (0.3 + 0.1 * (i % 3)) + i * 0.37) % 1
			local w = 0.1 + 0.05 * (i % 4)
			local side = math.sin(i * 7.3)
			local at = (spine * CFrame.new(side * (0.3 + 0.9 * open), -0.6, -0.5 - 0.3 * open)).Position + Vector3.new(math.sin(t * 2 + i * 2) * 0.12, x * 2.6, 0)
			local a = math.min(1, x * 6) * (if x > 0.94 then 0 else 1) * power
			d:ball(at, w, PALE, 0.42 * a, "glass")
			d:ball(at + Vector3.new(-w * 0.2, w * 0.24, -w * 0.3), w * 0.32, PALE, a)
		end
		-- water runs round the open shell while it casts
		local flow = math.clamp(tide - 0.5, 0, 1.6)
		if flow > 0.05 then
			local flat = spine * CFrame.new(0, 0, -0.35) * CFrame.Angles(math.rad(90), 0, 0)
			for i = 1, if d.low then 2 else 4 do
				local cf = flat * CFrame.Angles(math.sin(t * 2 + i) * 0.14, -t * (4.4 - i * 0.4) + i * 1.571, math.cos(t * 1.7 + i) * 0.14)
				local r, a = 1.7 + flow * 0.6 + 0.16 * i, power * math.min(1, flow * 1.4)
				d:ring(cf, r, 0.1 + 0.03 * flow, if i % 2 == 0 then PALE else WATER, 0.85 * a, 64)
				d:ring(cf * CFrame.Angles(0, 0.34, 0), r, 0.06, PALE, 0.7 * a, 120)
			end
		end
		if spray > 0.05 then
			d:sparks(spine * CFrame.new(0, 0.2, -0.5), (t * 2) % 1 * 0.6, { n = math.floor(6 + 6 * spray), seed = math.floor(t * 2), color = WATER, color2 = PALE, speed = 4 + 2.6 * spray, spread = 0.8, gravity = 18, size = 0.22, life = 0.6, mat = "glass", kind = "ball" })
		end
		if rank >= 4 or tide > 2 then
			-- eels of light circle it
			for i = 1, if d.low then 2 else 4 do
				local a = t * 0.9 + i * 1.571
				local r = 2.5 + 0.15 * math.sin(t * 2 + i)
				local points = {}
				for j = 0, 6 do
					local at = a - (6 - j) * 0.075
					points[j + 1] = spine.Position + Vector3.new(math.cos(at) * r, math.sin(t * 1.4 + i * 2) * 0.5 + math.sin(t * 7 - j * 1.1 + i) * 0.09, math.sin(at) * r)
				end
				d:path(points, 0.03, 0.12, if i % 2 == 0 then WATER else PALE, 0.1, 0.95 * power)
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), ring, 2.8, WATER, PALE)
		Binding.seal(d, spine * CFrame.new(0, 0.1, 0.95), 2.7, t * 0.7, math.clamp((tide - 1.9) / 1.1, 0, 1), DEEP, PALE, 8)
		Binding.glow(d, c, WATER, tide + 0.4, power)
	end)
end
