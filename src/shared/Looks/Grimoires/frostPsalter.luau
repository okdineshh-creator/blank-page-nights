--!strict
-- Frost Psalter: opened, the whole book is one six-armed snow crystal. Two arms grow from the spine, two from each cover.
-- Habit: it breathes out a little fog, and only then can you read what is written in the frost.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Ease = Kit.Ease

local ICE, SNOW, BLUE, RUNE = Color3.fromHex("9FE8FF"), Color3.fromHex("E8F6FC"), Color3.fromHex("3C7FB8"), Color3.fromHex("6FD8FF")
local TEAL, DUSK = Color3.fromHex("63E6C8"), Color3.fromHex("9A86F5")

local INK, DEEP, LINE = Color3.fromHex("2B5C9A"), Color3.fromHex("2F8FD0"), Color3.fromHex("8BA7BE")

-- ───── what the pages show ─────
-- 1: a snowflake grows arm by arm, somebody skates an eight
local EIGHT: { { number } } = {}
for i = 0, 12 do
	local a = i / 12 * math.pi * 2
	EIGHT[i + 1] = { math.sin(a) * 0.72, -0.3 + math.sin(a * 2) * 0.4 }
end
local function skate(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 4.2) % 1
	local size = math.min(1, k * 1.2)
	for i = 0, 5 do
		local grown = math.clamp(x * 9 - i, 0, 1) * math.clamp((1 - x) * 9, 0, 1) * size
		if grown > 0.03 then
			local a = math.rad(i * 60 + 30 + t * 9)
			local cx, sy = math.cos(a), math.sin(a)
			l:line(0, 0, cx * 0.92 * grown, sy * 0.92 * grown, 0.15, if i % 2 == 0 then INK else DEEP)
			for side = -1, 1, 2 do
				local b2 = a + side * 0.9
				l:line(cx * 0.52 * grown, sy * 0.52 * grown, (cx * 0.52 + math.cos(b2) * 0.32) * grown, (sy * 0.52 + math.sin(b2) * 0.32) * grown, 0.12, DEEP, 1, 0.01)
			end
		end
	end
	l:oval(0, 0, 0.26 * k, 0.26 * k, 0, INK, 1, 0.03)
	-- the skater
	local go = (t / 3.4) % 1
	r:trace(EIGHT, 0.05, LINE, k)
	r:part(EIGHT, go - 0.3, go, 0.12, DEEP, k)
	local a = go * math.pi * 2
	local px, py = math.sin(a) * 0.72, -0.3 + math.sin(a * 2) * 0.4
	local way = if math.cos(a) >= 0 then 1 else -1
	local lean = way * 0.12
	local swing = math.sin(t * 5) * 0.08
	r:line(px, py + 0.04, px + lean, py + 0.42, 0.13, INK, k, 0.02)
	r:line(px + lean, py + 0.42, px - way * 0.42, py + 0.3 + swing, 0.12, INK, k, 0.02)
	r:line(px + lean, py + 0.42, px + lean * 2, py + 0.8, 0.22, INK, k, 0.024)
	r:line(px + lean * 2 - 0.36, py + 0.74 + swing, px + lean * 2 + 0.36, py + 0.74 - swing, 0.11, INK, k, 0.028)
	r:petal(px + lean * 2, py + 0.84, 0.52 * k, 0.15, (if way > 0 then 170 else 10) + swing * 200, Color3.fromHex("F0566B"), 1, 0.034)
	r:oval(px + lean * 2.4, py + 1.0, 0.32 * k, 0.32 * k, 0, INK, 1, 0.03)
end
-- 2: the page fogs over, and somebody writes in it with a finger
local RUNES: { { { number } } } = {
	{ { 0, -1, 0, 1 }, { 0, 0.9, 0.8, 0.3 }, { 0, 0.1, 0.8, -0.5 } },
	{ { -0.6, -1, -0.6, 1 }, { 0.6, -1, 0.6, 1 }, { -0.6, 0.4, 0.6, -0.4 } },
	{ { 0, -1, 0, 1 }, { 0, 1, -0.7, 0.3 }, { 0, 1, 0.7, 0.3 } },
	{ { -0.6, -0.9, 0, 0 }, { 0.6, -0.9, 0, 0 }, { 0, 0, 0, 1 }, { -0.7, 0.4, 0.7, 0.4 } },
}
local function runes(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	for n, p in { l, r } do
		p:oval(math.sin(t * 0.7 + n) * 0.2, 0, 1.9 * k, 1.8 * k, 0, SNOW, 0.55, 0.004)
		for i = 0, 5 do
			local x, y = -0.6 + (i % 3) * 0.6, 0.46 - math.floor(i / 3) * 0.95
			-- one after the other: written, shining, gone
			local at = (t / 4.4 - (i + (n - 1) * 6) / 15) % 1
			local shown = math.clamp(at * 9, 0, 1) * math.clamp((0.86 - at) * 7, 0, 1) * k
			if shown > 0.03 then
				local fresh = math.clamp(1 - at * 5, 0, 1)
				for _, m in RUNES[(i + n) % 4 + 1] do
					local x0, y0 = x + m[1] * 0.24, y + m[2] * 0.34
					p:line(x0, y0, x0 + (m[3] - m[1]) * 0.24 * shown, y0 + (m[4] - m[2]) * 0.34 * shown, 0.12, INK:Lerp(RUNE, fresh), shown, 0.02, if fresh > 0.4 then "neon" else nil)
				end
			end
		end
	end
end

-- what it earns, seen from the page side: corners from level 5, small things that rise from level 10
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	-- ice grows in from the edge
	local color = if rank >= 4 then TEAL else DEEP
	p:line(x, y, x - out * 0.6, y, 0.13, color)
	p:line(x, y, x, y - up * 0.6, 0.13, color)
	p:line(x, y, x - out * 0.42, y - up * 0.42, 0.13, INK, 1, 0.01)
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	local cf = at * CFrame.Angles(0.2, math.sin(t + i) * 0.5, t * 0.7 + i)
	for k = 0, 2 do
		d:box(cf * CFrame.Angles(0, 0, k * 1.0472), Vector3.new(w * 1.1, w * 0.16, 0.04), if k == 0 then SNOW else ICE, a)
	end
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local lit = rank >= 2
	local top = rank >= 4
	s:palette({
		night = if top then "2C2F86" else "234A85", nightPale = if top then "4A4FB8" else "3A6CB0", ice = "93D3EE", icePale = "C9E9F5", iceDeep = "5AA3D2", core = if lit then "7FDBFF" else "A6DBF0",
		silver = if rank >= 1 then "AFC6DA" else "8FA9C2", silverDeep = if rank >= 1 then "8AA3BC" else "6E8AA8", amber = "F5A03C", amberPale = "FFD27A",
		teal = if top then "5CDCC2" else "7CC3E6", dusk = if top then "8F7CF0" else "5AA3D2",
		page = "BCD0DA", pageEdge = "94AFC2", pageLine = "8BA7BE", ink = "2B5C9A",
	})
	local b = Binding.new(s, { w = 1.62, thick = 0.5, pw = 1.26, ph = 1.6, lean = 16, leaves = { 0.985, 0.9, -0.9, -0.985 } })
	local ice: any = { mat = "ice" }
	local silver: any = { mat = "metal" }
	local core: any = if lit then { mat = "neon", shadow = false } else { mat = "ice", shadow = false }
	local core2: any = { mat = core.mat, shadow = false, d = 2 }

	-- one arm of the crystal, growing from its bone
	local function arm(bone: string, side: number, degrees: number, long: number)
		local q = Binding.pen(s, bone, side)
		local a = math.rad(degrees)
		local x, y = math.cos(a), math.sin(a)
		q:spike(-x * 0.62, -y * 0.62, x * long, y * long, 0.3, 0, "ice", ice)
		q:spike(-x * 0.1, -y * 0.1, x * long * 0.8, y * long * 0.8, 0.11, 0.1, "core", core2)
		for i, f in { 0.26, 0.56 } do
			for _, turn in { 60, -60 } do
				local n = math.rad(degrees + turn)
				local reach = long * (0.46 - 0.16 * i)
				q:shard(x * long * f, y * long * f, x * long * f + math.cos(n) * reach, y * long * f + math.sin(n) * reach, (0.17 - 0.03 * i) * math.sign(turn), 0, if i == 1 then "icePale" else "ice", { mat = "ice", d = if i == 1 then 1 else 2, shadow = i == 1 })
			end
		end
	end

	b:both(function(p, side)
		local letter = if side == 1 then "F" else "B"
		-- half a hexagon of dark leather
		p:plate(0, -0.88, 1.52, 0.88, 0.05, 0.12, "night", { mat = "cloth" })
		p:corner({ 0, 0.87 }, { 1.52, 0.87 }, { 0, 1.75 }, 0.05, 0.12, "night", { mat = "cloth" })
		p:corner({ 0, -0.87 }, { 1.52, -0.87 }, { 0, -1.75 }, 0.05, 0.12, "night", { mat = "cloth" })
		-- frozen panels, seen from both sides
		p:corner({ 0.1, 0.95 }, { 1.14, 0.95 }, { 0.1, 1.55 }, 0.03, 0.17, "teal", ice)
		p:corner({ 0.1, -0.95 }, { 1.14, -0.95 }, { 0.1, -1.55 }, 0.03, 0.17, "dusk", ice)
		p:plate(1.36, -0.76, 1.45, 0.76, 0.03, 0.17, "ice", ice)
		p:plate(0.1, -0.78, 1.3, 0.78, 0.14, 0.06, "nightPale", { mat = "cloth", shadow = false })
		-- silver edge with a knot at every corner
		p:rod(0.0, 1.76, 1.54, 0.87, 0.13, 0.05, "silver", silver)
		p:rod(1.54, 0.88, 1.54, -0.88, 0.13, 0.05, "silver", silver)
		p:rod(1.54, -0.87, 0.0, -1.76, 0.13, 0.05, "silver", silver)
		-- a round window with frost on it
		p:disc(0.72, 0, 1.08, 0.18, 0.09, "silver", silver)
		p:disc(0.72, 0, 0.92, 0.21, 0.09, "icePale", { mat = "ice", shadow = false })
		for i = 0, 2 do
			local a = math.rad(30 + i * 60)
			p:bar(0.72 - math.cos(a) * 0.38, -math.sin(a) * 0.38, 0.72 + math.cos(a) * 0.38, math.sin(a) * 0.38, 0.07, 0.29, 0.03, "ink", if lit then { mat = "neon", shadow = false, line = false } else { shadow = false, line = false })
			for _, k in { 1, -1 } do
				local cx, cy = 0.72 + k * math.cos(a) * 0.24, k * math.sin(a) * 0.24
				p:bar(cx - math.sin(a) * 0.09, cy + math.cos(a) * 0.09, cx + math.sin(a) * 0.09, cy - math.cos(a) * 0.09, 0.05, 0.29, 0.03, "ink", { mat = if lit then "neon" else "smooth", shadow = false, line = false, d = 2 })
			end
		end
		-- veins run from the window to the corners
		for _, q in { { 0.98, 0.48, 1.46, 0.8 }, { 0.98, -0.48, 1.46, -0.8 }, { 0.46, 0.5, 0.06, 0.86 }, { 0.46, -0.5, 0.06, -0.86 } } do
			p:bar(q[1], q[2], q[3], q[4], 0.06, 0.2, 0.04, "core", core2)
		end
		if rank >= 1 then
			-- silver lace
			for i = 1, 4 do
				local f = i / 5
				p:dome(1.54 * f, 1.76 - 0.89 * f, 0.2, 0.06, 0.1, "silver", { mat = "metal", d = 2, shadow = false })
				p:dome(1.54 * f, -1.76 + 0.89 * f, 0.2, 0.06, 0.1, "silver", { mat = "metal", d = 2, shadow = false })
			end
			p:arc(0.72, 0, 0.62, 20, 160, 5, 0.05, 0.19, 0.05, "silver", { mat = "metal", d = 2, shadow = false })
			p:arc(0.72, 0, 0.62, 200, 340, 5, 0.05, 0.19, 0.05, "silver", { mat = "metal", d = 2, shadow = false })
		end
		-- two arms slide out of the corners
		for k, up in { 1, -1 } do
			local bone = (if k == 1 then "High" else "Low") .. letter
			s:bone(bone, p.bone, { side * 1.5, up * 0.87, 0.1 })
			arm(bone, side, up * 30, 1.1)
			p:dome(1.5, up * 0.87, 0.34, 0.08, 0.2, "silver", silver)
		end
		if rank >= 3 then
			-- six smaller arms between the first six
			for _, q in { { 0.78, 1.32, 60, 0.74 }, { 0.78, -1.32, -60, 0.74 }, { 1.56, 0, 0, 0.6 } } do
				if q[3] ~= 0 or side == -1 then
					local a = math.rad(q[3])
					local x, y = math.cos(a), math.sin(a)
					p:spike(q[1], q[2], q[1] + x * q[4], q[2] + y * q[4], 0.2, 0.1, "icePale", ice)
					for _, turn in { 60, -60 } do
						local n = math.rad(q[3] + turn)
						p:shard(q[1] + x * q[4] * 0.36, q[2] + y * q[4] * 0.36, q[1] + x * q[4] * 0.36 + math.cos(n) * 0.26, q[2] + y * q[4] * 0.36 + math.sin(n) * 0.26, 0.11 * math.sign(turn), 0.1, "ice", { mat = "ice", d = 2, shadow = false })
					end
				end
			end
		end
	end)

	-- spine: silver ribs, and the crystal's upright arms
	s:cyl("Spine", 0.54, 3.3, { 0, 0, 0.12 }, "night", { mat = "cloth" })
	for i, y in { 1.56, 0.62, -0.62, -1.56 } do
		s:cyl("Spine", 0.66, 0.16, { 0, y, 0.12 }, "silver", { mat = "metal", d = if i == 1 or i == 4 then 1 else 2 })
	end
	b.S:spike(0, 0.0, 0, 0.56, 0.2, 0.3, "core", core)
	b.S:spike(0, 0.0, 0, -0.56, 0.2, 0.3, "core", core)
	s:bone("Up", "Spine", { 0, 1.62, 0.12 })
	arm("Up", 1, 90, 1.2)
	s:bone("Down", "Spine", { 0, -1.62, 0.12 })
	arm("Down", 1, -90, 1.2)

	-- a warm stone on the clasp keeps the book from freezing shut
	s:bone("Clasp", "CoverF", { 1.56, 0, 0.06 })
	s:box("Clasp", { 0.52, 0.3, 0.08 }, { 0.22, 0, 0 }, "silver", { mat = "metal" })
	s:cyl("Clasp", 0.42, 0.12, { 0.46, 0, 0 }, "silverDeep", { mat = "metal", rot = { 90, 0, 0 } })
	s:ball("Clasp", { 0.28, 0.28, 0.24 }, { 0.46, 0, 0.02 }, "amber", { mat = "neon", shadow = false })

	-- a ribbon with frost on its end
	b:ribbon("Ribbon", { 0.12, -1.2, -0.22 }, 5, 0.26, 0.17, "nightPale", { stiff = 60, damp = 8, lift = 30, wind = 3 })
	s:bone("Halo", "Spine", { 0, 0, 0.02 }) -- no shape: the great crystal of level 20 hangs here

	-- ───── animation ─────
	-- spark: x cold, y ring (0 to 1), z breath
	local C, S = math.cos(math.rad(30)), 0.5
	-- arms: 0 as built, above 0 further out, -1 pulled in. six: turn in sixths, so the crystal always looks the same
	local function crystal(o: any, arms: number?): any
		local e = (arms or 0) * 0.8
		o.Up, o.Down = { 0, 0, 0, x = 0, y = e, z = 0 }, { 0, 0, 0, x = 0, y = -e, z = 0 }
		for _, side in { 1, -1 } do
			local letter = if side == 1 then "F" else "B"
			o["High" .. letter] = { 0, 0, 0, x = side * C * e, y = S * e, z = 0 }
			o["Low" .. letter] = { 0, 0, 0, x = side * C * e, y = -S * e, z = 0 }
		end
		o.Clasp = { 0, 90 * (1 - math.clamp(o.open or 1, 0, 1)), 0 }
		o.Halo = b:mid(o.open, { 0, 0, o.six and o.six * -60 or 0 })
		o.roll = if o.six then o.six * 60 else o.roll or 0
		o.six = nil
		return o
	end
	local slow: { { any } } = { { "Book", "y", 0.07, 6 }, { "Book", "ry", 4, 6, 0.2 }, { "CoverF", "ry", 1.2, 3 }, { "CoverB", "ry", -1.2, 3 } }
	b:film("idle", { length = 6, loop = true, cues = { { 2.0, "ice" } }, waves = slow }, Ink.turning(b, 6, {
		{ 0, crystal({ open = 1, pitch = 10 }, 0) }, { 1.6, crystal({ open = 0.92, pitch = 12, y = 0.1, spark = { 0.1, 0, 0 } }, -0.12), e = "smooth" }, { 2.0, crystal({ open = 0.92, pitch = 12, y = 0.1, spark = { 0.1, 0, 0 } }, -0.12) }, { 2.9, crystal({ open = 1.06, pitch = 7, y = -0.02, spark = { 0.4, 0, 1 } }, 0.16), e = "smooth" }, { 4.4, crystal({ open = 1.03, pitch = 9, y = 0, spark = { 0.3, 0, 0.8 } }, 0.08), e = "smooth" }, { 6, crystal({ open = 1, pitch = 10, spark = { 0, 0, 0 } }, 0), e = "smooth" },
	}, { { 0.5, 1, 0.9 }, { 4.7, 1, 0.9 } }))
	-- cold even in its sleep: now and then it shivers
	b:film("rest", { length = 5, loop = true, waves = { { "Book", "y", 0.06, 5 }, { "Book", "ry", 5, 5 } } }, {
		{ 0, crystal({ open = 0 }, 0) }, { 2.6, crystal({ open = 0 }, 0) }, { 2.7, crystal({ open = 0, roll = 2 }, -0.1) }, { 2.77, crystal({ open = 0, roll = -2 }, -0.1) }, { 2.84, crystal({ open = 0, roll = 2 }, -0.1) }, { 2.91, crystal({ open = 0, roll = -2 }, -0.1) }, { 2.98, crystal({ open = 0, roll = 1.6 }, -0.1) }, { 3.05, crystal({ open = 0, roll = -1.6, spark = { 0.3, 0, 0.6 } }, -0.1) }, { 3.2, crystal({ open = 0, roll = 0, spark = { 0.2, 0, 0.6 } }, 0.05), e = "smooth" }, { 5, crystal({ open = 0, spark = { 0, 0, 0 } }, 0), e = "smooth" },
	})
	-- a flake that comes down turning, stops dead, and grows its arms
	b:film("appear", { length = 1.35, fade = 0 }, {
		{ 0, crystal({ open = 0, y = 3.2, yaw = -540, spark = { 0.6, 0, 0 } }, -1.3) }, { 0.62, crystal({ open = 0, y = 0, yaw = 0, spark = { 1, 0, 0 } }, -1.3), e = "out" }, { 0.7, crystal({ open = 0, y = 0, spark = { 1.4, 0, 0 } }, -1.3) }, { 0.86, crystal({ open = 0.2, y = 0.06, spark = { 1.8, 0.03, 0.8 } }, 0.4), e = "back" }, { 1.06, crystal({ open = 1.08, pitch = 6, spark = { 1, 0.6, 1 } }, 0.2), e = "back" }, { 1.35, crystal({ open = 1, pitch = 10, spark = { 0, 1, 0 } }, 0), e = "smooth" },
	})
	-- every arm stabs outward at once
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, crystal({ open = 1, pitch = 10 }, 0) }, { 0.07, crystal({ open = 0.9, pitch = 14, z = 0.1 }, -0.5), e = "out" }, { 0.14, crystal({ open = 1.1, pitch = -2, z = -0.24, spark = { 1.2, 0, 0.6 } }, 0.7), e = "in" }, { 0.24, crystal({ open = 1.08, pitch = 0, z = -0.22, spark = { 1, 0, 0.5 } }, 0.62) }, { 0.42, crystal({ open = 1, pitch = 10, spark = { 0, 0, 0 } }, 0), e = "smooth" },
	})
	-- one sixth of a turn, and the floor freezes
	b:film("skill1", { length = 1, hit = 0.42, fade = 0.05 }, {
		{ 0, crystal({ open = 1, pitch = 10, six = 0 }, 0) }, { 0.24, crystal({ open = 0.7, pitch = 16, y = 0.36, six = -0.3, spark = { 1, 0, 0.3 } }, -0.7), e = "out" }, { 0.4, crystal({ open = 1.22, pitch = -8, y = -0.12, z = -0.2, six = 1, spark = { 2.1, 0.03, 1.4 } }, 0.8), e = "in" }, { 0.62, crystal({ open = 1.18, pitch = -6, y = -0.1, z = -0.2, six = 1, spark = { 1.8, 0.42, 1.2 } }, 0.7) }, { 1, crystal({ open = 1, pitch = 10, y = 0, z = 0, six = 0, spark = { 0, 1, 0 } }, 0), e = "smooth" },
	})
	-- lies on its back and fires the hail up, three times
	b:film("skill2", { length = 1.45, hit = 0.45, fade = 0.06 }, {
		{ 0, crystal({ open = 1, pitch = 10 }, 0) }, { 0.3, crystal({ open = 0.86, pitch = 66, y = 0.1, spark = { 1.2, 0, 0.4 } }, -0.8), e = "out" }, { 0.42, crystal({ open = 1.18, pitch = 70, y = 0.62, spark = { 2, 0.03, 1.4 } }, 0.7), e = "in" }, { 0.62, crystal({ open = 0.9, pitch = 68, y = 0.3, spark = { 1.6, 0.4, 1 } }, -0.6), e = "smooth" }, { 0.72, crystal({ open = 1.18, pitch = 70, y = 0.66, spark = { 2, 0.5, 1.4 } }, 0.7), e = "in" }, { 0.92, crystal({ open = 0.9, pitch = 68, y = 0.34, spark = { 1.6, 0.8, 1 } }, -0.6), e = "smooth" }, { 1.02, crystal({ open = 1.18, pitch = 70, y = 0.7, spark = { 2, 0.9, 1.4 } }, 0.7), e = "in" }, { 1.45, crystal({ open = 1, pitch = 10, y = 0, spark = { 0, 1, 0 } }, 0), e = "smooth" },
	})
	-- turns like a lock, holds its breath, then everything goes white
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08 }, {
		{ 0, crystal({ open = 1, pitch = 10, six = 0 }, 0) }, { 0.3, crystal({ open = 0.4, y = 0.36, pitch = 6, six = 0, spark = { 0.8, 0, 0 } }, -0.5), e = "smooth" }, { 0.48, crystal({ open = 0.36, y = 0.4, pitch = 4, six = 1, spark = { 1, 0, 0 } }, -0.5), e = "back" }, { 0.62, crystal({ open = 0.3, y = 0.44, pitch = 4, six = 2, spark = { 1.2, 0, 0 } }, -0.6), e = "back" }, { 0.76, crystal({ open = 0.24, y = 0.48, pitch = 3, six = 3, spark = { 1.4, 0, 0 } }, -0.7), e = "back" }, { 0.88, crystal({ open = 0.18, y = 0.52, pitch = 2, six = 4, spark = { 1.6, 0, 0 } }, -0.8), e = "back" }, { 1.0, crystal({ open = 0.1, y = 0.56, pitch = 1, six = 5, spark = { 1.7, 0, 0 } }, -0.9), e = "back" }, { 1.12, crystal({ open = 0, y = 0.6, pitch = 0, six = 6, spark = { 1.8, 0, 0 } }, -1), e = "back" }, { 1.36, crystal({ open = 0, y = 0.6, six = 6, spark = { 1.8, 0, 0 } }, -1) },
		{ 1.48, crystal({ open = 1.3, y = 0.7, pitch = -8, z = -0.3, six = 6, spark = { 3.4, 0.03, 3 } }, 0.9), e = "back" }, { 1.84, crystal({ open = 1.2, y = 0.66, pitch = -4, z = -0.2, six = 6, spark = { 3.2, 0.5, 2.6 } }, 0.7), e = "smooth" }, { 2.14, crystal({ open = 1.06, y = 0.3, pitch = 5, six = 6, spark = { 1.6, 0.9, 1.4 } }, 0.3), e = "smooth" }, { 2.5, crystal({ open = 1, pitch = 10, six = 6, spark = { 0, 1, 0 } }, 0), e = "smooth" },
	})
	b:film("open", { length = 2.5, hold = true, fade = 0.1 }, {
		{ 0, crystal({ open = 1, pitch = 10, six = 0 }, 0) }, { 0.28, crystal({ open = 0.6, y = -0.4, pitch = 8, six = 0, spark = { 0.8, 0, 0 } }, -0.8), e = "in" }, { 0.74, crystal({ open = 1.2, y = 1.0, pitch = 0, six = 0, spark = { 2.4, 0.03, 1.6 } }, 0.8), e = "back" }, { 0.96, crystal({ open = 1.14, y = 1.06, pitch = 1, six = 0, spark = { 2.6, 0.4, 1.2 } }, 0.5), e = "smooth" }, { 1.14, crystal({ open = 1.14, y = 1.08, pitch = 1, six = 2, spark = { 2.7, 0.6, 1.2 } }, 0.5), e = "back" }, { 1.26, crystal({ open = 1.14, y = 1.08, pitch = 1, six = 2 }, 0.5) }, { 1.44, crystal({ open = 1.14, y = 1.1, pitch = 1, six = 4, spark = { 2.9, 0.8, 1.4 } }, 0.5), e = "back" }, { 1.56, crystal({ open = 1.14, y = 1.1, pitch = 1, six = 4 }, 0.5) }, { 1.76, crystal({ open = 1.24, y = 1.16, pitch = -2, six = 6, spark = { 3.2, 0.95, 2.6 } }, 0.85), e = "back" }, { 2.5, crystal({ open = 1.2, y = 1.16, pitch = 0, six = 6, spark = { 3.2, 1, 2 } }, 0.7), e = "smooth" },
	})
	b:film("close", { length = 0.7, hold = true, fade = 0.05 }, { { 0, crystal({ open = 1, pitch = 10 }, 0) }, { 0.36, crystal({ open = 0, y = -0.06 }, -0.5), e = "in" }, { 0.52, crystal({ open = 0, y = 0.02 }, 0.12), e = "back" }, { 0.7, crystal({ open = 0 }, 0), e = "smooth" } })

	-- ───── aura: fog and slow snow ─────
	local UP = CFrame.Angles(math.pi / 2, 0, 0)
	local function flake(d: any, cf: CFrame, w: number, color: Color3, alpha: number)
		for i = 0, 2 do
			d:box(cf * CFrame.Angles(0, 0, i * 1.0472), Vector3.new(w, w * 0.12, w * 0.06), color, alpha, "smooth")
		end
	end
	s:aura(function(d, t, c)
		local cold, ring, breath = Binding.drive(c)
		Ink.show(b, d, t, c, { skate, runes }, { rank = rank, corner = corner, sign = sign, hot = cold, shine = ICE, words = LINE })
		local power = c.power
		local spine = c.bone("Spine")
		-- breath rolls out of the gutter, or through the seam when shut
		local fog = math.min(1, breath)
		if fog > 0.03 then
			for i = 1, if d.low then 3 else 7 do
				local x = (t * 0.34 + i * 0.143) % 1
				local side = if i % 2 == 0 then 1 else -1
				local at = spine * CFrame.new(side * (0.2 + x * (0.9 + 0.5 * (i % 3))), -0.5 + 0.3 * (i % 4) + 0.3 * x, -0.7 - 0.7 * x)
				local w = 0.4 + x * 0.9
				d:ball(at, Vector3.new(w, w * 0.6, w * 0.7), SNOW, Ease.bump(x) * 0.13 * fog * power, "smooth")
			end
		end
		-- snow that falls upward when the book is angry
		for i = 1, if d.low then 2 else 5 + math.floor(math.min(cold, 3)) do
			local x = (t * (0.13 + 0.12 * math.min(cold, 3)) + i * 0.31) % 1
			local a = i * 2.4 + t * 0.25
			local r = 1.7 + 0.9 * Ease.rand(i * 3.3)
			local y = if cold > 1.5 then -1.6 + 3.8 * x else 2.2 - 3.8 * x
			local cf = CFrame.new(spine.Position + Vector3.new(math.cos(a) * r, y, math.sin(a) * r * 0.8)) * CFrame.Angles(t * 0.9 + i, t * 0.7, t + i)
			flake(d, cf, 0.2 + 0.12 * (i % 3), if i % 2 == 0 then SNOW else ICE, Ease.bump(x) * power)
		end
		if ring > 0.01 and ring < 0.99 then
			-- a ring of ice needles
			local out = Ease.outQuad(ring)
			local n = if d.low then 6 else 12
			for i = 1, n do
				local a = i * 6.2832 / n + 0.26
				local r = 1.5 + out * (1 + 0.35 * math.min(cold, 3))
				local cf = spine * CFrame.Angles(0, 0, a - math.pi / 2) * CFrame.new(0, r, -0.3)
				d:cone(cf, 0.12 * (1.2 - ring), (0.5 + 0.2 * (i % 2)) * (1.2 - ring), if i % 2 == 0 then ICE else SNOW, (1 - ring) * power)
			end
			Binding.wave(d, spine * CFrame.new(0, 0, -0.4), ring, 2.4 + math.min(cold, 3) * 0.3, ICE, SNOW)
		end
		local great = if top then 1 else math.clamp((cold - 2.2) * 1.2, 0, 1)
		if great > 0.02 then
			-- the great crystal behind the small one
			local mid = c.bone("Halo") * CFrame.Angles(0, 0, math.floor(t * 0.5) * 1.0472 + Ease.smooth(math.clamp((t * 0.5) % 1 * 5, 0, 1)) * 1.0472)
			for i = 0, 5 do
				local cf = mid * CFrame.Angles(0, 0, i * 1.0472 + 0.5236)
				d:box(cf * CFrame.new(0, 2.75 * great, 0), Vector3.new(0.09, 1.1 * great, 0.05), ICE, 0.85 * power)
				if not d.low then
					for _, side in { 1, -1 } do
						d:box(cf * CFrame.new(side * 0.2, 2.88 * great, 0) * CFrame.Angles(0, 0, side * -1.0472), Vector3.new(0.07, 0.48 * great, 0.05), ICE, 0.8 * power)
					end
				end
			end
			d:ring(mid * UP, 2.4 * great, 0.05, SNOW, 0.7 * power)
			-- curtains of cold light above it
			local n = if d.low then 8 else 15
			for i = 1, n do
				local u = (i - 0.5) / n * 2 - 1
				local at = spine.Position + Vector3.new(u * 3.2, 2.1 + 0.3 * math.sin(u * 3 + t * 0.8) - 0.4 * u * u, 0.6 * math.sin(u * 4 - t * 0.5))
				local tall = (0.8 + 0.5 * math.sin(i * 1.3 + t * 1.1) + 0.5 * Ease.rand(i * 3.7)) * great
				d:beam(at, at + Vector3.new(0.1 * math.sin(u * 5 + t), math.max(0.2, tall), 0), 0.22, TEAL:Lerp(DUSK, 0.5 + 0.5 * math.sin(u * 2.6 + t * 0.35)), 0.36 * (1 - u * u * 0.8) * power)
			end
		end
		Binding.seal(d, spine * CFrame.new(0, 0, 1.05), 2.7, t * 0.3, math.clamp((cold - 1.9) / 1.1, 0, 1), BLUE, ICE, 6)
		Binding.glow(d, c, ICE, cold + breath * 0.3, power * 0.9)
	end)
end
