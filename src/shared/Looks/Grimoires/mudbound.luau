--!strict
-- Mudbound: two slabs of dug up stone with mud, moss and mushrooms still on them, and a fossil set in the front.
-- Habit: the worm that lives in the spine pops up, looks around and ducks when the book moves.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Ease = Kit.Ease

local LIME, PALE, MUD, STONE = Color3.fromHex("B6DE4A"), Color3.fromHex("EEFFB0"), Color3.fromHex("6B4A2C"), Color3.fromHex("9A8C74")

local INK, CAP, BONE, MOSS = Color3.fromHex("4A3220"), Color3.fromHex("E2532F"), Color3.fromHex("FFF0CF"), Color3.fromHex("6E8F2E")
local LINE = Color3.fromHex("8A6538")

-- ───── what the pages show ─────
-- 1: a snail crosses both pages and leaves a shining trail, a small one hurries after it
local function snail(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	for n, p in { l, r } do
		p:line(-0.95, -0.62, -0.95 + 1.9 * k, -0.62, 0.12, MOSS)
		for i = 0, 1 do
			local size = 1 - i * 0.38
			local at = -1.5 + (((t / 9 + i * 0.5) % 1) * 2 - (n - 1)) * 3
			local push = math.sin(t * (5 + i * 4)) * 0.06
			local tail = math.clamp(at - 0.4 * size, -0.95, 0.95)
			if tail > -0.95 then
				p:line(math.max(-0.95, tail - 0.9), -0.52, tail, -0.52, 0.08, LIME, 0.9 * k, 0.006, "neon")
			end
			if at > -0.95 and at < 0.95 then
				local low = -0.55
				p:oval(at, low + 0.13 * size, (1.1 + push * 2) * size, 0.26 * size, 0, INK, k, 0.01)
				p:oval(at + (0.44 + push) * size, low + 0.29 * size, 0.24 * size, 0.44 * size, -14, INK, k, 0.01)
				for j = 0, 1 do
					local x = at + (0.5 + push + j * 0.2) * size
					p:line(at + (0.44 + push + j * 0.12) * size, low + 0.45 * size, x, low + 0.71 * size, 0.06, INK, k, 0.012)
					p:oval(x, low + 0.75 * size, 0.14 * size, 0.14 * size, 0, BONE, k, 0.02)
				end
				p:oval(at - 0.12 * size, low + 0.47 * size, 0.86 * size, 0.8 * size, 0, if i == 0 then CAP else MOSS, k, 0.02)
				p:arc(at - 0.12 * size, low + 0.47 * size, 0.24 * size, 200, 520, 6, 0.1 * size, BONE, k, 1, 0.045)
			end
		end
	end
end
-- 2: mushrooms shoot up one after the other and duck again
local function patch(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	for n, p in { l, r } do
		p:line(-0.95, -0.8, -0.95 + 1.9 * k, -0.8, 0.16, INK)
		for i = 1, 3 do
			local x = (t * 0.36 + i * 0.29 + n * 0.17) % 1
			local grow = math.clamp(x * 6, 0, 1) * math.clamp((0.92 - x) * 9, 0, 1) * k
			local over = grow * (1 + 0.25 * math.sin(math.min(x * 6, 2) * math.pi))
			local px, tall = -0.62 + (i - 1) * 0.62, (if i == 2 then 1.25 else 0.8) * over
			if over > 0.05 then
				p:line(px, -0.78, px, -0.78 + tall, 0.18, BONE, 1, 0.01)
				p:oval(px, -0.72 + tall, 0.72 * over, 0.46 * over, 0, if i == 2 then CAP else MOSS, 1, 0.02)
				p:oval(px - 0.1, -0.68 + tall, 0.15 * over, 0.12 * over, 0, BONE, 1, 0.045)
			end
		end
	end
end
-- 3: something with paws walks up one page and down the other
local function paws(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 3.6) % 1
	for n, p in { l, r } do
		for i = 1, 4 do
			local age = (x * 11 - (n - 1) * 4 - i) / 4
			if age > 0 and age < 1.6 then
				local fade = k * math.min(1, (1.6 - age) * 1.6)
				local up = if n == 1 then i else 5 - i
				local px, py = (if i % 2 == 0 then 0.26 else -0.26) + up * 0.1 - 0.25, -1.15 + up * 0.44
				local size = 1 + 0.4 * math.max(0, 0.2 - age) * 5
				p:oval(px, py, 0.34 * size, 0.28 * size, 0, INK, fade)
				for j = -1, 1 do
					p:oval(px + j * 0.15, py + 0.25 - math.abs(j) * 0.06, 0.12, 0.15, 0, INK, fade)
				end
			end
		end
	end
end

-- what it earns, seen from the page side: corners from level 5, small things that rise from level 10
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	-- a small mushroom grows in every corner
	local cap = if rank >= 4 then Color3.fromHex("FFC83F") else CAP
	local px, py = x - out * 0.14, y - (if up > 0 then 0.36 else 0.04)
	p:line(px, py, px, py + 0.24, 0.15, BONE)
	p:oval(px, py + 0.3, 0.52, 0.34, 0, cap, 1, 0.012)
	p:oval(px - 0.08, py + 0.33, 0.12, 0.1, 0, BONE, 1, 0.04)
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	-- spores
	local size = w * (0.42 + 0.1 * math.sin(t * 6 + i * 2))
	d:ball(at, size, LIME, a)
	d:ball(at * CFrame.new(w * 0.5, -w * 0.4, 0), size * 0.5, PALE, a)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	s:palette({
		stone = "8F8270", stoneLight = "B3A68E", stoneDeep = "5C5146", mud = "6B4328", mudDeep = "472B1B", root = "93653A", rootPale = "C69A5E", moss = "7FA636", mossLight = "B4D653", mossPale = "E9F5B4", bone = "F1E4C0", boneDeep = "C9B083",
		cap = "E8663A", capPale = "FFF0D6", stem = "F4E3C2", worm = "F08F86", wormPale = "FFC0B2", page = "DFCA96", pageEdge = "B7935C", pageLine = "8A6538", ink = "6B4328", lime = "C6E85A",
		copper = if rank >= 4 then "FFC23C" else "C9783C", crystal = "B5DA4C", crystalDeep = "82B234", petal = "FFE27A",
	})
	local b = Binding.new(s, { w = 2.0, thick = 0.66, pw = 1.6, ph = 1.96, lean = 18, leaves = { 0.985, 0.9, -0.9, -0.985 } })

	-- slabs: three rough layers turned a little against each other, so no edge is straight
	b:both(function(p, side)
		local s0 = p.s
		s0:box(p.bone, { 1.9, 2.2, 0.17 }, { side * 0.93, -0.02, 0.09 }, "stoneDeep", { mat = "stone", rot = { 0, 0, side * 3 } })
		s0:box(p.bone, { 1.72, 2.36, 0.17 }, { side * 0.98, 0.02, 0.13 }, "stone", { mat = "stone", rot = { 0, 0, side * -5 } })
		s0:box(p.bone, { 1.86, 1.84, 0.17 }, { side * 0.99, -0.04, 0.17 }, "stoneLight", { mat = "stone", rot = { 0, 0, side * 8 } })
		s0:box(p.bone, { 1.36, 2.0, 0.16 }, { side * 1.0, 0.0, 0.19 }, "stone", { mat = "stone", rot = { 0, 0, side * -9 }, d = 2 })
		-- mud packed along the foot
		for i, m in { { 0.35, -1.12, 0.66, 0.5 }, { 0.92, -1.2, 0.8, 0.56 }, { 1.5, -1.1, 0.7, 0.58 }, { 1.9, -0.78, 0.5, 0.6 }, { 1.24, -0.92, 0.6, 0.4 } } do
			p:oval(m[1] - m[3] / 2, m[2], m[1] + m[3] / 2, m[2] + 0.06, m[4], 0.1, 0.52, if i % 2 == 0 then "mud" else "mudDeep", { mat = "sand", d = if i > 4 or i == 2 then 2 else 1 })
		end
		-- moss over the shoulders
		for i, m in { { 0.42, 1.12, 0.8, 0.34 }, { 1.06, 1.18, 0.76, 0.3 }, { 1.62, 0.98, 0.7, 0.36 }, { 1.9, 0.72, 0.3, 0.3 }, { 0.78, 1.0, 0.5, 0.3 } } do
			p:oval(m[1] - m[3] / 2, m[2], m[1] + m[3] / 2, m[2] - 0.04, m[4], 0.13, 0.44, if i % 2 == 0 then "mossLight" else "moss", { mat = "cloth", d = if i > 2 then 2 else 1 })
		end
		-- grass
		for i, g in { { 0.62, 1.2, 0.52, 1.62 }, { 0.72, 1.2, 0.78, 1.72 }, { 0.82, 1.2, 1.02, 1.56 } } do
			p:oval(g[1], g[2] - 0.08, g[3], g[4], 0.1, 0.1, 0.09, if i == 2 then "mossLight" else "moss", { d = if i == 2 then 1 else 2, shadow = false })
		end
		if side == 1 then
			-- the fossil: a coiled shell, bone pale, each room smaller than the last
			local x, y = 1.02, 0.02
			p:disc(x, y, 1.3, 0.25, 0.08, "stoneDeep", { mat = "stone" })
			-- fat ribs that get smaller as they roll inward
			for i = 0, 12 do
				local a = math.rad(-80 + i * 39)
				local r = 0.6 * 0.89 ^ i
				local c, n = math.cos(a), math.sin(a)
				local lit = rank >= 2 and i % 3 == 0
				p:oval(x + c * r * 0.4, y + n * r * 0.4, x + c * r * 1.04, y + n * r * 1.04, r * 0.8, 0.29 + i * 0.006, 0.26 * 0.93 ^ i, if lit then "lime" elseif rank >= 2 then (if i % 2 == 0 then "mossPale" else "mossLight") elseif i % 2 == 0 then "bone" else "boneDeep", { d = if i < 8 then 1 elseif i < 12 then 2 else 3, shadow = false, line = i < 10, mat = if lit then "neon" else "smooth" })
			end
			p:dome(x, y, 0.2, 0.4, 0.07, if rank >= 2 then "lime" else "bone", { d = 2, shadow = false, mat = if rank >= 2 then "neon" else "smooth" })
		else
			-- a footprint on the back
			p:oval(1.0, -0.5, 1.02, 0.12, 0.5, 0.27, 0.06, "stoneDeep", { mat = "stone", d = 2 })
			for i = -1, 1 do
				p:oval(1.0 + i * 0.16, 0.12, 1.02 + i * 0.36, 0.52, 0.17, 0.27, 0.06, "stoneDeep", { mat = "stone", d = 2 })
			end
		end
		-- mushrooms on the outer corner
		for i, m in { { 1.86, 0.84, 2.02, 1.34, 0.62 }, { 2.02, 0.5, 2.34, 0.8, 0.42 }, { 1.62, 1.1, 1.6, 1.42, 0.32 } } do
			if side == 1 or i < 3 then
				p:rod(m[1], m[2], m[3], m[4], m[5] * 0.27, 0.12, "stem", { d = if i == 1 then 1 else 2 })
				s0:ball(p.bone, { m[5], m[5] * 0.62, m[5] }, { side * m[3], m[4] + 0.04, 0.12 }, "cap", { rot = { 0, 0, side * -14 * i }, d = if i == 1 then 1 else 2 })
				s0:cyl(p.bone, m[5] * 0.9, 0.05, { side * (m[3] - 0.01), m[4] - 0.03, 0.12 }, "capPale", { rot = { 0, 0, side * -14 * i }, d = 3, shadow = false })
				for k = -1, if i == 1 then 1 else -1, 2 do
					s0:ball(p.bone, { m[5] * 0.2, m[5] * 0.12, m[5] * 0.2 }, { side * (m[3] + k * m[5] * 0.25), m[4] + 0.04 + m[5] * (0.27 - math.abs(k) * 0.07), 0.12 + m[5] * 0.16 }, if rank >= 2 then "lime" else "capPale", { d = 3, shadow = false, mat = if rank >= 2 then "neon" else "smooth" })
				end
			end
		end
		if rank >= 1 then
			-- hammered copper straps
			for _, y in { 0.64, -0.66 } do
				p:bar(0.0, y, 1.94, y + 0.03, 0.2, 0.24, 0.1, "copper", { mat = "metal" })
				p:dome(0.36, y, 0.15, 0.29, 0.07, "copper", { mat = "metal", d = 2 })
				p:dome(1.78, y + 0.03, 0.17, 0.29, 0.07, "copper", { mat = "metal", d = 2 })
			end
		end
		if rank >= 2 then
			-- light in the cracks that run out from the fossil
			local crack = if rank >= 4 then "petal" else "lime"
			for i, r in { { 0.44, 0.34, 0.3, 0.42 }, { 0.3, 0.42, 0.36, 0.72 }, { 1.58, -0.36, 1.74, -0.4 }, { 1.74, -0.4, 1.7, -0.72 }, { 1.62, 0.34, 1.82, 0.38 } } do
				p:bar(r[1], r[2], r[3], r[4], 0.045, 0.285, 0.03, crack, { mat = "neon", d = if i < 5 then 2 else 3, shadow = false })
			end
		end
		if rank >= 3 then
			-- crystals push out of the stone
			for i, k in { { 1.9, -0.5, 2.72, -0.86, 0.34 }, { 1.95, -0.08, 2.9, -0.06, 0.28 }, { 1.7, -0.95, 2.3, -1.6, 0.3 } } do
				local dx, dy = k[3] - k[1], k[4] - k[2]
				local n = math.sqrt(dx * dx + dy * dy)
				local tx, ty = k[3] - dx / n * k[5] * 0.5, k[4] - dy / n * k[5] * 0.5
				local color = if i % 2 == 0 then "crystal" else "crystalDeep"
				p:bar(k[1], k[2], tx, ty, k[5], 0.1, k[5] * 0.8, color, { mat = "ice" })
				p:bar(tx - (dx - dy) / n * k[5] * 0.35, ty - (dy + dx) / n * k[5] * 0.35, tx + (dx - dy) / n * k[5] * 0.35, ty + (dy + dx) / n * k[5] * 0.35, k[5] * 0.7, 0.1, k[5] * 0.78, color, { mat = "ice" })
			end
		end
		if rank >= 4 then
			-- flowers open on the moss
			for i, f in { { 1.3, 1.36 } } do
				for k = 1, 5 do
					local a = math.rad(k * 72 + i * 20)
					p:oval(f[1] + math.cos(a) * 0.05, f[2] + math.sin(a) * 0.05, f[1] + math.cos(a) * 0.26, f[2] + math.sin(a) * 0.26, 0.16, 0.34, 0.07, "petal", { d = 2, shadow = false })
				end
				p:dome(f[1], f[2], 0.17, 0.37, 0.05, "capPale", { mat = "neon", d = 2 })
			end
		end
	end)

	-- spine: three roots wound around each other hold the slabs together
	s:box("Spine", { 0.6, 1.9, 0.1 }, { 0, 0, 0.02 }, "mudDeep", { mat = "sand" })
	for i, color in { "root", "mud", "rootPale" } do
		local points = {}
		for k = 0, 6 do
			local a = k * 1.35 + i * 2.094
			local wide = 0.2 + 0.05 * math.abs(k - 3)
			points[k + 1] = { math.cos(a) * wide, -1.24 + k * 0.42, 0.24 + math.sin(a) * 0.17, if i == 3 then 0.15 else 0.27 - 0.02 * math.abs(k - 3) }
		end
		s:curve("Spine", points, 7, color, { mat = "wood", d = if i == 1 then 1 else 2 })
	end
	s:ball("Spine", { 0.62, 0.3, 0.46 }, { 0.04, 1.16, 0.22 }, "moss", { mat = "cloth", d = 2 })

	-- the worm
	local worm = s:chain("Worm", "Spine", 5, { 0, 0.86, -0.02 }, { 0, 0.21, 0 })
	for i, bone in worm do
		s:ball(bone, { 0.27 - i * 0.008, 0.31, 0.27 - i * 0.008 }, { 0, 0.09, 0 }, if i == 3 then "wormPale" else "worm", { shadow = false })
	end
	for _, side in { 1, -1 } do
		s:ball("Worm5", { 0.12, 0.15, 0.08 }, { side * 0.07, 0.15, -0.1 }, "capPale", { d = 2, shadow = false, face = "open" })
		s:ball("Worm5", { 0.07, 0.1, 0.08 }, { side * 0.07, 0.15, -0.125 }, "14121A", { d = 2, shadow = false, face = "open" })
		s:box("Worm5", { 0.1, 0.025, 0.05 }, { side * 0.07, 0.14, -0.125 }, "14121A", { d = 2, shadow = false, face = "blink" })
	end
	s.info.blinks = true

	-- roots hang where a ribbon would
	for k, r in { { -0.14, 3, 14 }, { 0.12, 4, -8 } } do
		local root = s:chain("Root" .. k .. "_", "Spine", r[2], { r[1], -1.16, 0.1 }, { 0, -0.27, 0 }, { 0, 0, r[3] })
		for i, bone in root do
			s:ball(bone, { 0.19 - i * 0.028, 0.36, 0.19 - i * 0.028 }, { 0, -0.13, 0 }, "mud", { shadow = false, d = if k == 2 then 1 else 2 })
		end
		s:sway(root, { stiff = 60, damp = 7, lift = 45, wind = 5 })
	end

	-- ───── animation ─────
	-- spark: x power, y ring (0 to 1), z flying dirt
	local function worms(up: number, bend: number, turn: number): any
		local o = { Worm1 = { 0, turn, bend, y = up } } :: any
		for i = 2, 5 do
			o["Worm" .. i] = { 0, 0, bend }
		end
		return o
	end
	local function mix(o: any, up: number, bend: number, turn: number?): any
		for k, v in worms(up, bend, turn or 0) do
			o[k] = v
		end
		return o
	end
	local function shut(o: any, up: number?, bend: number?): any
		o.open = o.open or 0
		mix(o, up or -1.0, bend or 0, -90)
		o.Worm1.z = -0.9
		return o
	end
	b:film("idle", {
		length = 6, loop = true, cues = { { 0.65, "pop" }, { 5.2, "dig" } }, waves = b:flutter(2, 2, { { "Book", "y", 0.08, 3 }, { "Book", "rz", 1.6, 6 }, { "CoverF", "ry", 2, 3, 0.1 }, { "CoverB", "ry", -2, 3, 0.1 }, { "Worm3", "rz", 5, 1.5 }, { "Worm4", "rz", 6, 1.5, 0.12 }, { "Worm5", "rz", 7, 1.5, 0.24 } }),
	}, Ink.turning(b, 6, {
		{ 0, mix({ pitch = 12 }, -0.95, 0) }, { 0.5, mix({ pitch = 12 }, -0.95, 0) }, { 0.8, mix({ pitch = 12 }, 0.12, 4), e = "back" }, { 1.5, mix({ pitch = 12 }, 0.08, 13, -30) }, { 2.3, mix({ pitch = 12 }, 0.08, 13, -30) }, { 2.8, mix({ pitch = 12 }, 0.1, -13, 34) },
		{ 3.8, mix({ pitch = 12 }, 0.08, -13, 34) }, { 4.3, mix({ pitch = 12 }, 0.12, 0, 0) }, { 5.1, mix({ pitch = 12 }, 0.12, 0, 0) }, { 5.25, mix({ pitch = 14, y = -0.04 }, -0.95, 0), e = "in" }, { 6, mix({ pitch = 12 }, -0.95, 0) },
	}, { { 1.0, 1, 1.0 }, { 3.0, 1, 1.0 }, { 4.9, 1, 1.0 } }))
	b:film("rest", { length = 6, loop = true, waves = { { "Book", "y", 0.06, 3 }, { "Book", "ry", 5, 6 } } }, {
		{ 0, shut({}) }, { 1.6, shut({}) }, { 1.9, shut({}, 0.1, 5), e = "back" }, { 2.8, shut({}, 0.1, 14) }, { 3.5, shut({}, 0.1, -12) }, { 4.2, shut({}, 0.1, 2) }, { 4.36, shut({ y = -0.04 }, -1.0, 0), e = "in" }, { 6, shut({}) },
	})
	-- drops like a boulder, lands, cracks open
	b:film("appear", { length = 1.3, fade = 0 }, {
		{ 0, shut({ y = 4, roll = -70 }) }, { 0.4, shut({ y = -0.8, roll = 0 }), e = "fall" }, { 0.46, shut({ y = -0.85, roll = 6, spark = { 0.6, 0.02, 1.6 } }) }, { 0.58, shut({ y = -0.5, roll = -5, spark = { 0.4, 0.3, 1 } }), e = "out" }, { 0.7, shut({ y = -0.62, roll = 2, spark = { 0.4, 0.6, 0.4 } }), e = "in" },
		{ 0.95, mix({ open = 1.12, y = 0.3, pitch = 0, spark = { 1, 0.9, 0.8 } }, -0.9, 0), e = "back" }, { 1.3, mix({ open = 1, pitch = 12, spark = { 0, 1, 0 } }, -0.95, 0), e = "smooth" },
	})
	-- a short heavy nod
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, mix({ pitch = 12 }, -0.95, 0) }, { 0.07, mix({ pitch = 26, y = 0.18, z = 0.1 }, -0.95, 0), e = "out" }, { 0.15, mix({ pitch = -8, y = -0.14, z = -0.16, spark = { 0.6, 0, 1 } }, -0.6, 0), e = "in" }, { 0.26, mix({ pitch = 16, y = 0.02, spark = { 0.2, 0, 0.4 } }, -0.95, 0), e = "out" }, { 0.42, mix({ pitch = 12 }, -0.95, 0), e = "smooth" },
	})
	-- jumps and stamps the ground
	b:film("skill1", { length = 1.0, hit = 0.42, fade = 0.05 }, {
		{ 0, mix({ open = 1, pitch = 12 }, -0.95, 0) }, { 0.22, mix({ open = 0.86, pitch = 24, y = 0.95 }, -0.95, 0), e = "out" }, { 0.28, mix({ open = 0.86, pitch = 24, y = 1.0 }, -0.95, 0) }, { 0.41, mix({ open = 1.16, pitch = -12, y = -0.75, spark = { 1.4, 0, 2 } }, -0.95, 0), e = "fall" },
		{ 0.54, mix({ open = 1.08, pitch = 4, y = -0.4, spark = { 0.8, 0.3, 0.8 } }, 0.2, 0), e = "out" }, { 1.0, mix({ open = 1, pitch = 12, spark = { 0, 1, 0 } }, -0.95, 0), e = "smooth" },
	})
	-- shakes stones out of itself, three heaves
	b:film("skill2", { length = 1.4, hit = 0.45, fade = 0.06 }, {
		{ 0, mix({ pitch = 12 }, -0.95, 0) }, { 0.18, mix({ pitch = 30, y = -0.35, roll = 8 }, -0.95, 0), e = "out" }, { 0.34, mix({ pitch = -14, y = 0.6, roll = -8, spark = { 1.2, 0, 1.6 } }, -0.95, 0), e = "in" }, { 0.52, mix({ pitch = 28, y = -0.25, roll = -8, spark = { 0.8, 0, 0.4 } }, -0.95, 0) }, { 0.68, mix({ pitch = -14, y = 0.66, roll = 8, spark = { 1.4, 0, 1.8 } }, -0.95, 0), e = "in" },
		{ 0.86, mix({ pitch = 28, y = -0.25, roll = 6, spark = { 0.8, 0, 0.4 } }, -0.95, 0) }, { 1.02, mix({ pitch = -16, y = 0.74, roll = 0, spark = { 1.6, 0.1, 2 } }, -0.95, 0), e = "in" }, { 1.4, mix({ pitch = 12, spark = { 0, 1, 0 } }, -0.95, 0), e = "smooth" },
	})
	-- slams shut into one boulder, climbs, and comes down
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.72 }, {
		{ 0, mix({ open = 1, pitch = 12 }, -0.95, 0) }, { 0.26, shut({ y = -0.3, spark = { 1, 0, 1 } }), e = "in" }, { 0.5, shut({ y = -0.2, roll = -10, spark = { 1.4, 0, 0.4 } }) }, { 1.1, shut({ y = 1.5, roll = 350, spark = { 2, 0, 0.4 } }), e = "out" }, { 1.26, shut({ y = 1.6, roll = 360, spark = { 2.2, 0, 0.4 } }) },
		{ 1.44, shut({ y = -0.95, roll = 360, spark = { 3, 0, 3 } }), e = "fall" }, { 1.56, shut({ y = -0.8, roll = 366, spark = { 3.2, 0.12, 3 } }), e = "out" }, { 1.72, mix({ open = 1.26, y = 0.3, roll = 360, pitch = -14, spark = { 3.4, 0.3, 2.4 } }, 0.2, 0), e = "back" },
		{ 2.1, mix({ open = 1.14, y = 0.3, roll = 360, pitch = 0, spark = { 2, 0.9, 0.6 } }, 0.1, 0) }, { 2.5, mix({ open = 1, roll = 360, pitch = 12, spark = { 0, 1, 0 } }, -0.95, 0), e = "smooth" },
	})
	b:film("open", { length = 2.5, hold = true, fade = 0.1 }, {
		{ 0, mix({ open = 1, pitch = 12 }, -0.95, 0) }, { 0.3, mix({ open = 0.72, y = -0.7, pitch = 22, spark = { 1, 0, 1 } }, -0.95, 0), e = "in" }, { 0.75, mix({ open = 1.24, y = 0.9, pitch = -6, spark = { 2, 0.1, 2.4 }, leaves = { 0.9, 0.7, -0.7, -0.9 } }, 0.1, 0), e = "back" },
		{ 1.4, mix({ open = 1.2, y = 1.0, pitch = 0, roll = 2, spark = { 2.8, 0.8, 1 }, leaves = { 0.86, 0.6, -0.6, -0.86 } }, 0.14, 12) }, { 2.0, mix({ open = 1.23, y = 1.1, pitch = 0, roll = -2, spark = { 3, 1, 1 }, leaves = { 0.9, 0.7, -0.7, -0.9 } }, 0.14, -12) }, { 2.5, mix({ open = 1.2, y = 1.15, pitch = 2, spark = { 3, 1, 1 }, leaves = { 0.86, 0.6, -0.6, -0.86 } }, 0.14, 0) },
	})
	b:film("close", { length = 0.65, hold = true, fade = 0.05 }, {
		{ 0, mix({ open = 1, pitch = 12 }, -0.95, 0) }, { 0.16, mix({ open = 1.1, y = 0.2, pitch = 4 }, -0.95, 0), e = "out" }, { 0.4, shut({ y = -0.2, spark = { 0.2, 0, 1 } }), e = "in" }, { 0.5, shut({ y = 0.05, roll = 4, spark = { 0, 0, 0.5 } }), e = "out" }, { 0.65, shut({}), e = "in" },
	})

	-- ───── aura: crumbs, pebbles and glow worms ─────
	s:aura(function(d, t, c)
		local strong, ring, dirt = Binding.drive(c)
		Ink.show(b, d, t, c, { snail, patch, paws }, { rank = rank, corner = corner, sign = sign, hot = strong, shine = LIME, words = LINE })
		local power = c.power
		local spine = c.bone("Spine")
		-- crumbs keep falling off the foot
		for i = 1, if d.low then 2 else 5 do
			local x = (t * 0.55 + Ease.rand(i * 4.3)) % 1
			local side = if i % 2 == 0 then 1 else -1
			local from = (c.bone(if side == 1 then "CoverF" else "CoverB") * CFrame.new(side * (0.3 + 1.4 * Ease.rand(i * 2.1 + math.floor(t * 0.55 + Ease.rand(i * 4.3)))), -1.3, 0.1)).Position
			local w = 0.07 + 0.09 * Ease.rand(i * 9.1)
			d:ball(CFrame.new(from - Vector3.new(0, 2.6 * x * x, 0)) * CFrame.Angles(t * 3 + i, i, 0), Vector3.new(w, w * 0.8, w), MUD, (1 - x) * power, "smooth")
		end
		-- pebbles drift around it, more with every cover level and while it casts
		local n = math.min(if d.low then 5 else 12, 2 + rank * 2 + math.floor(strong * 3))
		for i = 1, n do
			local a = t * (0.5 + 0.35 * strong) + i * 6.283 / n
			local r = 2.35 + 0.2 * math.sin(i * 3 + t) - math.min(strong, 1) * 0.1
			local w = 0.16 + 0.17 * Ease.rand(i * 3.7) + strong * 0.03
			d:ball(CFrame.new(spine.Position + Vector3.new(math.cos(a) * r, math.sin(t * 1.2 + i * 1.9) * 0.45 - 0.2, math.sin(a) * r)) * CFrame.Angles(t + i, i * 2, t * 0.7), Vector3.new(w * 1.25, w * 0.85, w), if i % 3 == 0 then MUD else STONE, power, "stone")
		end
		d:motes(spine * CFrame.new(0, -1.3, 0), t, { n = 5 + rank * 2, radius = 1.8, height = 3.2, color = LIME, size = 0.12, period = 3.4, alpha = power })
		if dirt > 0.05 then
			d:sparks(spine * CFrame.new(0, -0.6, -0.3), (t * 2) % 1 * 0.6, { n = math.floor(5 + 5 * dirt), seed = math.floor(t * 2), color = MUD, color2 = STONE, speed = 4 + 3 * dirt, spread = 0.7, gravity = 22, size = 0.24, life = 0.6, mat = "smooth", kind = "box" })
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.3), ring, 2.7, LIME, PALE)
		if ring > 0.01 and ring < 0.99 then
			d:ring(CFrame.new(spine.Position - Vector3.new(0, 1.4, 0)), 0.6 + ring * 3, 0.4 * (1 - ring), STONE, 1 - ring)
		end
		Binding.seal(d, spine * CFrame.new(0, 0.1, 0.95), 2.6, t * 0.5, math.clamp((strong - 1.9) / 1.1, 0, 1), LIME, PALE, 4)
		Binding.glow(d, c, LIME, strong, power)
	end)
end
