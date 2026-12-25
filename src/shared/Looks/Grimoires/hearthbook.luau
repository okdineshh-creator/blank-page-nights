--!strict
-- Hearthbook: a fireplace that shuts. Brick walls for covers, a chimney for a spine and a log fire where the pages meet.
-- Habit: it breathes like bellows. Every squeeze of the covers makes the fire jump and the chimney puff.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Sketch = require(script.Parent.Shared.Sketch)

local FIRE, HEART, RED, SMOKE, SOOT = Color3.fromHex("FF7A1A"), Color3.fromHex("FFD27A"), Color3.fromHex("D8431C"), Color3.fromHex("B9A9B4"), Color3.fromHex("5E505E")

local WOOD, INK, MUG = Color3.fromHex("A8683C"), Color3.fromHex("6A3426"), Color3.fromHex("C24A22")
local LINE, IRON, STEEL, GLOOM, GLOW = Color3.fromHex("8A4426"), Color3.fromHex("6E5450"), Color3.fromHex("A89CA0"), Color3.fromHex("160A0A"), Color3.fromHex("7A2410")

-- ───── what the pages show ─────
-- 1: the hammer falls, and the blade on the other page glows again
local function smith(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 1.5) % 1
	local up = if x < 0.6 then 1 - (1 - x / 0.6) ^ 2 elseif x < 0.7 then 1 - ((x - 0.6) / 0.1) ^ 2 else 0.14 * math.sin((x - 0.7) / 0.3 * math.pi)
	local heat = if x > 0.7 then 1 else 1 - x * 0.9
	-- the anvil with a bar of hot iron on it
	l:line(-0.86 * k, -0.42, 0.56 * k, -0.42, 0.27, IRON, 1, 0.006)
	l:box(-0.12, -0.7, 0.46 * k, 0.4, 0, IRON, 1, 0.004)
	l:line(-0.62 * k, -0.95, 0.4 * k, -0.95, 0.2, IRON, 1, 0.006)
	l:line(-0.7 * k, -0.23, 0.46 * k, -0.23, 0.11, if heat > 0.8 then HEART else FIRE, 1, 0.03, "neon")
	-- the hammer swings about a hand that is not on the page
	local a = 180 - up * 62
	local c, n = Sketch.way(a)
	local hx, hy = 0.95 + c * 1.02, 0.02 + n * 1.02
	l:line(0.92, 0.02, hx, hy, 0.1, WOOD, k, 0.034)
	l:box(hx, hy, 0.32, 0.48, a, STEEL, k, 0.046)
	if x > 0.7 then
		local go = (x - 0.7) / 0.3
		for i = 1, 8 do
			local ca, na = Sketch.way(12 + i * 17)
			local far = go * (0.75 + 0.35 * ((i * 0.618) % 1))
			local px, py = -0.08 + ca * far, -0.16 + na * far - go * go * 0.36
			if math.abs(px) < 0.9 then
				l:line(px, py, px + ca * 0.18, py + (na - go) * 0.18, 0.06, if i % 2 == 0 then HEART else FIRE, 1 - go * go, 0.054, "neon")
			end
		end
	end
	Sketch.sword(r, 0, -0.46, 1.5, 90, STEEL:Lerp(RED, heat * 0.85), IRON, FIRE:Lerp(HEART, heat), k)
	for i = 0, 3 do
		-- heat rises beside it
		local go = (t * 0.55 + i / 4) % 1
		local side = if i % 2 == 0 then 1 else -1
		local y = -0.5 + go * 1.3
		r:trace({ { side * 0.44, y - 0.2 }, { side * 0.52, y - 0.06 }, { side * 0.42, y + 0.08 }, { side * 0.5, y + 0.22 } }, 0.06, RED, k, math.sin(go * math.pi) * (0.4 + 0.6 * heat))
	end
end
-- 2: something in the furnace opens its eye
local function furnace(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	l:arc(0, 0, 0.8, 0, 180, 6, 0.16, IRON, k)
	for _, side in { 1, -1 } do
		l:line(side * 0.8, 0, side * 0.8, -0.96 * k, 0.16, IRON)
	end
	l:line(-0.96 * k, -1.02, 0.96 * k, -1.02, 0.16, IRON, 1, 0.02)
	for i = -1, 1 do
		l:flame(i * 0.42, -0.94, (1.4 - math.abs(i) * 0.5) * k * (1 + 0.1 * math.sin(t * 6 + i * 2)), t + i * 2, RED, FIRE, HEART)
	end
	for i = 0, 6 do
		-- fire stands round it
		local a = 20 + i * 23.3
		local c, n = Sketch.way(a)
		r:petal(c * 0.72, 0.1 + n * 0.4, (0.44 + 0.14 * math.sin(t * 8 + i * 2.2)) * k, 0.2, 90 + (a - 90) * 0.4, if i % 2 == 0 then RED else FIRE, 1, 0.004)
	end
	Sketch.eye(r, 0, -0.12, 0.84, t, k, FIRE, HEART, GLOOM)
	for i = -1, 1 do
		r:line(i * 0.5 - 0.16, -0.74 - math.abs(i) * -0.08, i * 0.5 + 0.16, -0.78 - math.abs(i) * -0.08, 0.08, RED, k)
	end
end

-- what it earns, seen from the page side: corners from level 5, small things that rise from level 10
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	-- bricks
	local color = if rank >= 4 then Color3.fromHex("FFC04A") else MUG
	p:box(x - out * 0.16, y, 0.4, 0.19, 0, color)
	p:box(x - out * 0.52, y, 0.24, 0.19, 0, INK)
	p:box(x - out * 0.03, y - up * 0.24, 0.19, 0.22, 0, INK)
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	-- sparks off the anvil
	local cf = at * CFrame.Angles(0, 0, math.sin(t * 5 + i) * 0.5)
	d:ball(cf, Vector3.new(w * 0.4, w * 1.05, w * 0.3), if i % 2 == 0 then FIRE else RED, a)
	d:ball(cf * CFrame.new(0, -w * 0.16, w * 0.1), Vector3.new(w * 0.2, w * 0.56, w * 0.3), HEART, a)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local gold = rank >= 4
	s:palette({
		brick = "4C3532", brickPale = "644740", brickDark = "372522", mortar = if rank >= 2 then "E2501A" else "8E3212", stone = if gold then "D9A23C" else "6E645F", stoneDeep = if gold then "A8741E" else "4A423F", gilt = if gold then "FFC04A" elseif rank >= 1 then "E0A048" else "A87E62",
		soot = "140A0C", lining = "3A1A16", wood = "33241F", woodPale = "56403A", log = "2E1C16", logEnd = "D9A566", iron = "2F2832", brass = if gold then "F0B040" else "B9803A", brassPale = "F2C878", pot = "3E3436",
		page = "28130F", pageEdge = "6E3F20", pageLine = "A84E26", ink = "8E3526", flame = "FF7A1A", ember = "FF9A3A", sock = "D8343A", wool = "D8C4A8", lamp = "FFB85A",
	})
	local b = Binding.new(s, { w = 1.96, thick = 0.56, pw = 1.56, ph = 1.84, py = -0.06, lean = 18, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 3 })

	b:both(function(p, side)
		p:plate(0.04, -1.16, 1.9, 1.02, 0.07, 0.14, "mortar", if rank >= 2 then { mat = "neon" } else nil)
		p:plate(0.02, -1.17, 1.92, 1.03, -0.01, 0.04, "lining")
		-- the hole the fire looks out of, and the ring of stones around it
		local x, y = 0.98, -0.02
		p:disc(x, y, 0.98, 0.15, 0.05, "soot")
		p:plate(x - 0.49, -1.14, x + 0.49, y, 0.15, 0.05, "soot")
		for i = 0, 6 do
			local a, half = math.rad(12.9 + i * 25.7), math.rad(9.6)
			local r = if i == 3 then 0.63 else 0.58
			p:bar(x + math.cos(a - half) * r, y + math.sin(a - half) * r, x + math.cos(a + half) * r, y + math.sin(a + half) * r, if i == 3 then 0.32 else 0.21, 0.19, if i == 3 then 0.2 else 0.15, if i == 3 and rank >= 1 then "brass" elseif i % 2 == 0 then "stone" else "stoneDeep", { shadow = false, mat = if i == 3 and rank >= 1 then "metal" else "smooth" })
		end
		-- brick walls, long and short by turns
		for r = 0, 5 do
			local by = -0.97 + r * 0.355
			local long = r % 2 == 0
			local color = if r % 3 == 0 then "brick" elseif r % 3 == 1 then "brickPale" else "brickDark"
			local other = if r % 3 == 0 then "brickPale" elseif r % 3 == 1 then "brickDark" else "brick"
			if r < 5 then
				p:plate(0.06, by - 0.155, if long then 0.46 else 0.36, by + 0.155, 0.14, 0.13, color)
				p:plate(if long then 1.6 else 1.5, by - 0.155, 1.92, by + 0.155, 0.14, 0.13, other)
			else
				p:plate(0.06, by - 0.155, 0.62, by + 0.155, 0.14, 0.13, color, { d = 2 })
				p:plate(0.66, by - 0.155, 1.28, by + 0.155, 0.14, 0.13, other, { d = 2 })
				p:plate(1.32, by - 0.155, 1.92, by + 0.155, 0.14, 0.13, color, { d = 2 })
			end
		end
		-- mantel, hearth stone, and the wall leaning in toward the chimney
		p:plate(0.0, 0.94, 1.98, 1.04, 0.17, 0.28, "woodPale")
		p:plate(-0.02, 1.02, 2.1, 1.16, 0.2, 0.44, "wood", { mat = "wood" })
		p:plate(0.0, -1.36, 2.1, -1.14, 0.2, 0.46, "stone")
		p:plate(0.1, -1.46, 1.96, -1.34, 0.17, 0.34, "stoneDeep")
		p:tri({ 0.3, 1.14 }, { 1.44, 1.14 }, { 0.3, 1.78 }, 0.12, 0.2, "brickDark")
		p:plate(0.0, 1.14, 0.32, 1.78, 0.12, 0.2, "brickDark")
		p:plate(0.36, 1.2, 0.86, 1.36, 0.16, 0.18, "brick", { d = 2 })
		p:plate(0.36, 1.4, 0.62, 1.54, 0.16, 0.18, "brickPale", { d = 2 })
		-- logs and embers in the hole
		p:rod(0.62, -1.0, 1.32, -0.9, 0.16, 0.24, "log", { mat = "wood", d = 2 })
		p:rod(0.66, -0.86, 1.34, -1.02, 0.16, 0.3, "log", { mat = "wood", d = 2 })
		p:oval(0.62, -0.92, 1.34, -0.92, 0.17, 0.2, 0.1, "ember", { mat = "neon", shadow = false })
		if rank >= 1 then
			-- brass rail in front of the fire and along the mantel
			p:plate(-0.03, 1.13, 2.13, 1.19, 0.2, 0.48, "brass", { mat = "metal" })
			p:rod(0.3, -0.92, 1.68, -0.92, 0.07, 0.44, "brass", { mat = "metal" })
			for i = 0, 2 do
				p:rod(0.32 + i * 0.67, -1.14, 0.32 + i * 0.67, -0.92, 0.06, 0.44, "brass", { mat = "metal", d = 2 })
				p:dome(0.32 + i * 0.67, -0.88, 0.14, 0.44, 0.07, "brass", { mat = "metal", d = 2 })
			end
		end
		if rank >= 3 then
			-- candles on the mantel
			for i, c in { { 1.42, 0.3 }, { 1.68, 0.46 }, { 1.92, 0.24 } } do
				p:rod(c[1], 1.18, c[1], 1.18 + c[2], 0.15, 0.2, "wool", { d = if i == 2 then 1 else 2 })
			end
		end
		if gold then
			-- lanterns on the outer walls
			local name = if side == 1 then "LampF" else "LampB"
			p:rod(1.9, 0.66, 2.34, 0.72, 0.07, 0.14, "iron", { mat = "metal" })
			s:bone(name, p.bone, { side * 2.3, 0.7, 0.14 })
			s:sway({ name }, { stiff = 40, damp = 3, lift = 40, wind = 7 })
			s:cyl(name, 0.05, 0.2, { 0, -0.1, 0 }, "brass", { mat = "metal", d = 2 })
			s:ball(name, { 0.38, 0.24, 0.38 }, { 0, -0.24, 0 }, "brass", { mat = "metal" })
			s:cyl(name, 0.26, 0.34, { 0, -0.42, 0 }, "lamp", { mat = "neon", shadow = false })
			s:cyl(name, 0.34, 0.08, { 0, -0.62, 0 }, "brass", { mat = "metal" })
		end
	end)

	-- chimney
	s:box("Spine", { 0.62, 3.0, 0.5 }, { 0, 0.22, 0.22 }, "mortar", if rank >= 2 then { mat = "neon" } else nil)
	for i = 0, 7 do
		local w = if i % 2 == 0 then 0.74 else 0.68
		s:box("Spine", { w, 0.335, if i % 2 == 0 then 0.6 else 0.64 }, { 0, -1.1 + i * 0.375, 0.22 }, if i % 3 == 0 then "brickPale" elseif i % 3 == 1 then "brick" else "brickDark", { d = if i % 2 == 0 then 1 else 2 })
	end
	s:box("Spine", { 0.98, 0.14, 0.86 }, { 0, 1.8, 0.22 }, "stone")
	s:box("Spine", { 0.82, 0.12, 0.72 }, { 0, 1.92, 0.22 }, "stoneDeep")
	s:cyl("Spine", 0.4, 0.38, { 0, 2.16, 0.22 }, "pot")
	s:cyl("Spine", 0.5, 0.1, { 0, 2.36, 0.22 }, "pot")
	s:cyl("Spine", 0.34, 0.03, { 0, 2.41, 0.22 }, "soot", { d = 2, shadow = false })
	if rank >= 3 then
		-- a crown of iron points and brass balls around the chimney pot
		for i = 0, 5 do
			local a = math.rad(i * 60 + 30)
			local x, z = math.cos(a), math.sin(a)
			s:ball("Spine", { 0.16, 0.62, 0.16 }, { x * 0.46, 2.18, 0.22 + z * 0.42 }, "brass", { mat = "metal", rot = { z * 16, 0, -x * 16 } })
			s:ball("Spine", { 0.13, 0.13, 0.13 }, { x * 0.55, 2.5, 0.22 + z * 0.51 }, "ember", { mat = "neon", d = 2, shadow = false })
		end
	end

	-- the log fire between the pages
	s:bone("Grate", "Spine", { 0, -0.8, -0.42 })
	s:cyl("Grate", 0.19, 0.74, { -0.03, 0, -0.05 }, "log", { mat = "wood", rot = { 0, 24, 82 } })
	s:cyl("Grate", 0.19, 0.74, { 0.03, 0.09, -0.12 }, "log", { mat = "wood", rot = { 0, -28, 100 } })
	s:ball("Grate", { 0.56, 0.2, 0.34 }, { 0, 0.05, -0.08 }, "ember", { mat = "neon", shadow = false })
	s:cyl("Grate", 0.06, 0.9, { 0, -0.12, -0.24 }, "iron", { mat = "metal", rot = { 0, 0, 90 }, d = 2 })

	-- a small lantern on a chain
	local sock = s:chain("Sock", "CoverF", 2, { 1.78, 1.04, 0.46 }, { 0, -0.34, 0 })
	s:cyl(sock[1], 0.06, 0.36, { 0, -0.18, 0 }, "iron", { mat = "metal", shadow = false })
	s:ball(sock[2], { 0.34, 0.2, 0.34 }, { 0, -0.02, 0 }, "iron", { mat = "metal" })
	s:cyl(sock[2], 0.22, 0.28, { 0, -0.18, 0 }, "lamp", { mat = "neon", shadow = false })
	s:cyl(sock[2], 0.3, 0.07, { 0, -0.35, 0 }, "iron", { mat = "metal", d = 2 })
	s:sway(sock, { stiff = 38, damp = 3.2, lift = 60, wind = 9 })

	-- chain with a poker; from level 10 a kettle hangs on it
	local chain = s:chain("Chain", "Spine", 4, { 0, -1.3, 0.1 }, { 0, -0.21, 0 })
	for i, bone in chain do
		s:ball(bone, { if i % 2 == 0 then 0.15 else 0.07, 0.25, if i % 2 == 0 then 0.07 else 0.15 }, { 0, -0.1, 0 }, "iron", { mat = "metal", shadow = false })
	end
	if rank >= 2 then
		s:ball("Chain4", { 0.6, 0.5, 0.6 }, { 0, -0.5, 0 }, "iron", { mat = "metal" })
		s:cyl("Chain4", 0.36, 0.08, { 0, -0.27, 0 }, "brass", { mat = "metal", d = 2 })
		s:tube("Chain4", { { 0.24, -0.55, 0 }, { 0.44, -0.42, 0 }, { 0.5, -0.28, 0 } }, 0.13, 0.1, "iron", { mat = "metal", d = 2 })
	else
		s:cyl("Chain4", 0.07, 0.42, { 0, -0.36, 0 }, "iron", { mat = "metal" })
		s:ball("Chain4", { 0.11, 0.3, 0.11 }, { 0, -0.62, 0 }, "iron", { mat = "metal" })
		s:ball("Chain4", { 0.2, 0.09, 0.09 }, { 0.1, -0.47, 0 }, "iron", { mat = "metal", rot = { 0, 0, 25 }, d = 2 })
	end
	s:sway(chain, { stiff = 44, damp = 4.4, lift = 44, wind = 6 })

	-- ───── animation ─────
	-- spark: x heat, y ring (0 to 1), z breath: smoke from the chimney and fire leaning out
	b:film("idle", { length = 4, loop = true, cues = { { 1.6, "puff" } }, waves = b:flutter(2.5, 1.6, { { "Book", "y", 0.08, 4 }, { "Book", "rz", 1.4, 4, 0.2 }, { "Book", "ry", 3, 4, 0.1 } }) }, Ink.turning(b, 4, {
		{ 0, { open = 1, pitch = 10, spark = { 0, 0, 0 } } }, { 1.3, { open = 1.09, pitch = 12.5, y = 0.05, spark = { 0, 0, 0 } }, e = "smooth" }, { 1.62, { open = 0.88, pitch = 8, y = -0.03, spark = { 0.8, 0, 0.6 } }, e = "in" },
		{ 1.95, { open = 0.98, pitch = 10, spark = { 0.5, 0, 0.3 } }, e = "out" }, { 2.6, { open = 1, pitch = 10, spark = { 0.1, 0, 0 } }, e = "smooth" }, { 4, { open = 1, pitch = 10, spark = { 0, 0, 0 } } },
	}, { { 0.4, 1, 0.8 }, { 2.4, 1, 0.8 } }))
	b:film("rest", { length = 4, loop = true, waves = { { "Book", "y", 0.07, 4 }, { "Book", "ry", 5, 4 } } }, {
		{ 0, { open = 0 } }, { 1.2, { open = 0.06, spark = { 0, 0, 0 } }, e = "smooth" }, { 1.5, { open = 0, y = -0.03, spark = { 0.6, 0, 0.6 } }, e = "in" }, { 2.4, { open = 0, spark = { 0, 0, 0 } } }, { 4, { open = 0 } },
	})
	-- comes up out of its own smoke, then the doors fly open
	b:film("appear", { length = 1.25, fade = 0 }, {
		{ 0, { open = 0, y = -2.4, yaw = -300, spark = { 0, 0, 2 } } }, { 0.46, { open = 0, y = 0.36, yaw = 14, spark = { 0.4, 0, 2 } }, e = "out" }, { 0.6, { open = 0, y = 0.1, yaw = 0, roll = -4, spark = { 0.6, 0, 0.6 } }, e = "in" }, { 0.68, { open = 0, y = 0.12, roll = 3, spark = { 1, 0, 0.6 } } },
		{ 0.88, { open = 1.18, y = 0.1, pitch = 2, spark = { 2, 0.2, 1 } }, e = "back" }, { 1.25, { open = 1, pitch = 10, spark = { 0, 1, 0 } }, e = "smooth" },
	})
	-- one squeeze of the bellows
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, { open = 1, pitch = 10 } }, { 0.06, { open = 1.16, pitch = 15, z = 0.12 }, e = "out" }, { 0.15, { open = 0.66, pitch = 0, z = -0.22, spark = { 1.3, 0, 1.4 } }, e = "in" }, { 0.27, { open = 1.04, pitch = 9, spark = { 0.6, 0, 0.4 } }, e = "out" }, { 0.42, { open = 1, pitch = 10 }, e = "smooth" },
	})
	-- a deep breath in, everything out
	b:film("skill1", { length = 0.95, hit = 0.42, fade = 0.05 }, {
		{ 0, { open = 1, pitch = 10 } }, { 0.28, { open = 1.38, pitch = 24, y = 0.2, z = 0.42, spark = { 0.1, 0, 0 } }, e = "out" }, { 0.4, { open = 0.5, pitch = -10, z = -0.5, spark = { 2.2, 0, 2.6 } }, e = "in" }, { 0.62, { open = 0.8, pitch = -6, z = -0.4, spark = { 1.9, 0.4, 2 } } }, { 0.95, { open = 1, pitch = 10, spark = { 0, 1, 0 } }, e = "smooth" },
	})
	-- rolls over like a burning wheel
	b:film("skill2", { length = 1.4, hit = 0.45, fade = 0.06 }, {
		{ 0, { open = 1, pitch = 10 } }, { 0.18, { open = 1.1, pitch = 6, roll = 28, spark = { 0.6, 0, 0 } }, e = "out" }, { 0.45, { open = 1.2, pitch = 0, roll = -210, y = 0.3, spark = { 1.8, 0, 1 } }, e = "in" }, { 1.0, { open = 1.2, pitch = 0, roll = -640, y = 0.35, spark = { 1.8, 0.3, 1 } }, e = "lin" }, { 1.4, { open = 1, pitch = 10, roll = -720, spark = { 0, 1, 0 } }, e = "out" },
	})
	-- shuts its doors and blows up through the chimney, then through the front
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.5 }, {
		{ 0, { open = 1, pitch = 10 } }, { 0.24, { open = 0, y = -0.2, spark = { 0.6, 0, 1 } }, e = "in" }, { 0.44, { open = 0.03, y = -0.2, roll = 4, spark = { 1, 0, 0.6 } } }, { 0.56, { open = 0, y = -0.16, roll = -5, spark = { 1.2, 0, 0.6 } } }, { 0.68, { open = 0.04, y = -0.12, roll = 6, spark = { 1.4, 0, 0.6 } } }, { 0.8, { open = 0, y = -0.1, roll = -6, spark = { 1.6, 0, 1 } } },
		{ 0.92, { open = 0, y = -0.5, roll = 0, spark = { 2.6, 0, 3 } }, e = "in" }, { 1.24, { open = 0, y = 0.4, spark = { 2.6, 0, 3 } }, e = "out" }, { 1.36, { open = 0, y = 0.45, z = 0.2, spark = { 2, 0, 1 } } }, { 1.5, { open = 1.32, y = 0.5, z = -0.3, pitch = -10, spark = { 3.4, 0.05, 2.6 } }, e = "back" }, { 1.95, { open = 1.24, y = 0.45, pitch = -4, spark = { 3, 0.6, 1.4 } } }, { 2.5, { open = 1, pitch = 10, spark = { 0, 1, 0 } }, e = "smooth" },
	})
	b:film("open", { length = 2.5, hold = true, fade = 0.1 }, {
		{ 0, { open = 1, pitch = 10 } }, { 0.3, { open = 0.4, y = -0.5, pitch = 14, spark = { 0.6, 0, 0.4 } }, e = "in" }, { 0.72, { open = 1.3, y = 0.9, pitch = -6, spark = { 2.2, 0.1, 2.4 } }, e = "back" }, { 1.2, { open = 1.14, y = 0.95, pitch = 0, spark = { 2.6, 0.7, 0.8 } } }, { 1.5, { open = 1.3, y = 1.05, pitch = -4, spark = { 3.2, 0.95, 1.8 } }, e = "back" }, { 2.0, { open = 1.18, y = 1.1, pitch = 0, spark = { 2.8, 1, 0.8 } } }, { 2.5, { open = 1.26, y = 1.15, pitch = -2, spark = { 3.2, 1, 1 } } },
	})
	b:film("close", { length = 0.65, hold = true, fade = 0.05 }, { { 0, { open = 1, pitch = 10 } }, { 0.15, { open = 1.12, y = 0.12, pitch = 12 }, e = "out" }, { 0.4, { open = 0, y = -0.1, spark = { 0.3, 0, 2.4 } }, e = "in" }, { 0.5, { open = 0.05, y = 0.04, spark = { 0, 0, 1 } }, e = "out" }, { 0.65, { open = 0 }, e = "in" } })

	-- ───── aura: fire in three places and smoke above ─────
	s:aura(function(d, t, c)
		local heat, ring, breath = Binding.drive(c)
		Ink.show(b, d, t, c, { smith, furnace }, { rank = rank, corner = corner, sign = sign, hot = heat, shine = GLOW, words = LINE, frame = INK })
		local power, open = c.power, Binding.ajar(c)
		local spine, grate = c.bone("Spine"), c.bone("Grate")
		local main, light = if gold then Color3.fromHex("FFA11A") else FIRE, if gold then Color3.fromHex("FFF0B8") else HEART
		local size = 1 + rank * 0.06
		-- fire between the pages; the breath makes it lean out at the reader
		if open > 0.25 then
			local lean = grate.LookVector * math.min(breath, 2.6)
			local base = grate.Position + grate.LookVector * 0.1
			Binding.flame(d, base + lean * 0.16, (0.95 + 0.42 * math.min(heat, 3)) * size, t, 1, main, light, power * open)
			if not d.low then
				Binding.flame(d, base + grate.RightVector * 0.24 + lean * 0.1, (0.6 + 0.3 * math.min(heat, 3)) * size, t, 4, main, light, power * open)
				Binding.flame(d, base - grate.RightVector * 0.24 + lean * 0.1, (0.54 + 0.32 * math.min(heat, 3)) * size, t, 7, main, light, power * open)
			end
			if breath > 1.2 then
				for i = 1, if d.low then 3 else 7 do
					local x = (t * 2.6 + i * 0.143) % 1
					local at = base + grate.UpVector * 0.5 + lean * (x * 0.9) + Vector3.new(math.sin(i * 5 + t * 9), math.cos(i * 3 + t * 8), 0) * 0.32 * x
					d:ball(at, 0.5 * (1 - x) + 0.14, if i % 2 == 0 then main else light, (1 - x) * 0.8 * power)
				end
			end
		end
		-- fire in both walls. Whoever reads the open pages cannot see it
		local reading = open > 0.6 and Ink.seen(c.bone("Book"), d, c)
		for _, side in { 1, -1 } do
			local cf = c.bone(if side == 1 then "CoverF" else "CoverB") * CFrame.new(side * 0.98, -0.96, 0.26)
			if not reading then
				Binding.flame(d, cf.Position, (0.74 + 0.16 * math.min(heat, 2)) * size, t, 2 + side, main, light, power)
			end
			if not d.low and not reading then
				Binding.flame(d, (cf * CFrame.new(side * 0.22, 0, 0)).Position, (0.44 + 0.14 * math.min(heat, 2)) * size, t, 9 + side, main, light, power)
			end
			if rank >= 3 then
				for i, q in { { 1.42, 1.5 }, { 1.68, 1.66 }, { 1.92, 1.44 } } do
					if i == 2 or not d.low then
						local tip = (c.bone(if side == 1 then "CoverF" else "CoverB") * CFrame.new(side * q[1], q[2], 0.2)).Position
						d:ball(tip + Vector3.new(0, 0.08, 0), Vector3.new(0.1, 0.24 + 0.04 * math.sin(t * 13 + i), 0.1), light, power)
					end
				end
			end
		end
		-- smoke, and fire when it is angry
		local pot = spine * CFrame.new(0, 2.42, 0.22)
		local puffs = if d.low then 2 else 5
		for i = 1, puffs do
			local x = (t * 0.42 + i / puffs) % 1
			local w = 0.2 + x * (0.42 + 0.12 * math.min(breath, 2))
			d:ball(pot.Position + Vector3.new(math.sin(t * 0.9 + i * 2) * 0.24 * x, x * (1.2 + 0.4 * math.min(breath, 2)), math.cos(t * 0.7 + i) * 0.16 * x), Vector3.new(w * 1.15, w, w), if i % 2 == 0 then SMOKE else SOOT, (1 - x) * 0.8 * power, "smooth")
		end
		if heat > 1.7 then
			local up = pot.UpVector
			for i = 1, if d.low then 4 else 9 do
				local x = (t * 2.2 + i / 9) % 1
				d:ball(pot.Position + up * (x * 2.1) + Vector3.new(math.sin(i * 4 + t * 10), 0, math.cos(i * 7 + t * 9)) * 0.3 * x, 0.36 + 0.34 * x, if i % 3 == 0 then light else main, (1 - x) * math.min(1, heat - 1.6) * power)
			end
		end
		d:motes(spine * CFrame.new(0, -0.6, 0), t, { n = 5 + rank, radius = 1.7, height = 3, color = main, size = 0.1, period = 2.1, alpha = power })
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), ring, 2.8, main, light)
		Binding.seal(d, spine * CFrame.new(0, 0.2, 0.95), 2.7, t * 0.8, math.clamp((heat - 1.9) / 1.1, 0, 1), RED, light, 6)
		if heat > 2.4 and not d.low then
			for _, side in { 1, -1 } do
				Binding.flame(d, (spine * CFrame.new(side * 2.0, -1.0, 1.0)).Position, 2.4, t, 12 + side, main, light, power * math.min(1, heat - 2.4) * 0.9)
			end
		end
		Binding.glow(d, c, main, heat + 0.4, power * (0.9 + 0.1 * math.sin(t * 13)))
	end)
end
