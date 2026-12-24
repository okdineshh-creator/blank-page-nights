--!strict
-- Raindrop Reader: two drops of deep glass with water for pages. It is never quite dry.
-- Habit: drops gather on its rim and fall, and every few seconds it shakes itself like a wet dog.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ease = Kit.Ease

local BLUE, LIGHT, WHITE = Color3.fromHex("1FA2FF"), Color3.fromHex("8FDCFF"), Color3.fromHex("EAFBFF")
local X, Y, R = 1.06, -0.3, 1.02 -- the round part of a cover

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	s:palette({
		skin = "174B8F", deep = "0D2C5E", rim = if rank >= 4 then "FFD98A" else "BFD6EA", rimDeep = "7C9DC0", gem = "2E9BF0", gemLight = "7CD0FF", shine = "F4FDFF",
		page = "C9E4F4", pageEdge = "8DB9DA", pageLine = "4A86B8", film = "7CC4EC", ink = "2B6FB5", cloth = "F2554A", cloth2 = "FBE9D0", stick = "7A4A32", cloud = "F3F8FF", cloudLow = "AFC6E4",
	})
	local b = Binding.new(s, { w = 2.1, thick = 0.44, pw = 1.8, ph = 1.8, lean = 20, leaves = { 0.5, 0.16, -0.18, -0.52 }, plain = true })

	-- a drop: round below, pointed above. grow makes the outline larger
	local function drop(p: Binding.Pen, r: number, tip: number, z: number, th: number, color: string, o: any?)
		p:disc(X, Y, r * 2, z, th, color, o)
		local up = tip - Y
		local sin = r / up
		local cos = math.sqrt(1 - sin * sin)
		p:tri({ X, tip }, { X - r * cos, Y + r * sin }, { X + r * cos, Y + r * sin }, z, th, color, o)
	end
	b:both(function(p, side)
		local metal = { mat = "metal" }
		drop(p, R + 0.07, 1.74, 0.05, 0.1, "rim", metal)
		drop(p, R - 0.02, 1.56, 0.1, 0.14, "skin")
		p:plate(-0.02, -1.0, 0.4, 0.42, 0.08, 0.15, "skin")
		p:dome(X, 1.74, 0.2, 0.05, 0.1, "rim", metal)
		-- a great bead of water set in the cover
		p:disc(X, Y, 1.44, 0.17, 0.06, "rimDeep", { mat = "metal", d = 2 })
		p:dome(X, Y, 1.34, 0.17, if side == 1 then 0.3 else 0.2, "gem", { mat = "ice" })
		p:oval(X - 0.43, Y + 0.02, X + 0.04, 1.3, 0.56, 0.17, 0.34, "gem", { mat = "ice" })
		p:oval(X + 0.43, Y + 0.02, X - 0.04, 1.3, 0.56, 0.17, 0.34, "gem", { mat = "ice" })
		p:oval(X - 0.38, Y + 0.02, X - 0.14, Y + 0.4, 0.17, 0.34, 0.16, "shine", { mat = "neon", d = 2, shadow = false })
		p:dome(X - 0.4, Y - 0.17, 0.12, 0.36, 0.05, "shine", { mat = "neon", d = 3, shadow = false })
		p:arc(X, Y, 0.5, -68, 4, 3, 0.08, 0.36, 0.05, "gemLight", { mat = "neon", d = 2, shadow = false })
		-- rivets like small drops along the lower rim
		p:around(X, Y, R - 0.12, -160, -20, 5, function(x, y, _, i)
			p:dome(x, y, 0.13, 0.17, 0.06, "rim", { mat = "metal", d = if i % 2 == 0 then 3 else 2 })
		end)
		if rank >= 1 then
			-- silver splash curling around the foot of each drop
			p:tongue(X + 0.5, -1.2, X + 1.3, -0.62, 0.3, 0.1, 0.18, "rim", metal, -0.2)
			p:tongue(X - 0.02, -1.3, X + 0.56, -1.56, 0.26, 0.1, 0.16, "rim", metal, -0.18)
			p:tongue(X - 0.5, -1.22, X - 0.62, -1.62, 0.22, 0.1, 0.15, "rim", { mat = "metal", d = 2 }, 0.12)
		end
		if rank >= 2 then
			-- the bead lights up from inside, with rings spreading through it
			local z = if side == 1 then 0.44 else 0.34
			p:disc(X, Y, 0.62, z, 0.05, "gemLight", { mat = "neon", d = 2, shadow = false })
			p:dome(X, Y, 0.51, z, 0.05, "gem", { mat = "ice", d = 2, shadow = false })
			p:arc(X, Y, 0.86, 28, 152, 5, 0.06, 0.18, 0.05, "gemLight", { mat = "neon", d = 2, shadow = false })
		end
		if rank >= 4 then
			-- a crown of splash along the shoulder
			p:tongue(X + 0.74, 0.5, X + 1.24, 1.3, 0.28, 0.08, 0.16, "gemLight", { mat = "ice" }, 0.2)
			p:tongue(X + 0.94, 0.05, X + 1.62, 0.52, 0.26, 0.08, 0.15, "gemLight", { mat = "ice" }, 0.2)
			p:dome(X + 1.3, 1.46, 0.17, 0.08, 0.085, "shine", { mat = "neon", d = 2 })
			p:dome(X + 1.76, 0.6, 0.14, 0.08, 0.07, "shine", { mat = "neon", d = 2 })
		end
	end)

	-- spine: a glass tube with a level of water in it
	s:cyl("Spine", 0.42, 1.5, { 0, -0.3, 0.1 }, "deep")
	s:ball("Spine", { 0.44, 0.36, 0.44 }, { 0, 0.46, 0.1 }, "rim", { mat = "metal" })
	s:ball("Spine", { 0.44, 0.36, 0.44 }, { 0, -1.06, 0.1 }, "rim", { mat = "metal" })
	s:cyl("Spine", 0.5, 0.09, { 0, 0.14, 0.1 }, "rim", { mat = "metal", d = 2 })
	s:cyl("Spine", 0.5, 0.09, { 0, -0.74, 0.1 }, "rim", { mat = "metal", d = 2 })

	-- pages: still water held in the shape of a drop
	for _, side in { 1, -1 } do
		local p = if side == 1 then b.F else b.B
		drop(p, 0.86, 1.18, -0.1, 0.2, "pageEdge")
		drop(p, 0.8, 1.06, -0.21, 0.05, "page")
		p:dome(X, Y, 1.5, -0.2, 0.09, "page")
	end
	-- drawings: ripples with a boat on one page, falling rain on the other
	local function bend(p: Binding.Pen, x: number, y: number, r: number, from: number, to: number, n: number, color: string, neon: boolean?)
		p:arc(x, y, r, from, to, n, 0.045, -0.3, 0.03, color, { d = 2, shadow = false, line = false, mat = if neon then "neon" else "smooth" })
	end
	bend(b.F, X, Y - 0.12, 0.2, 205, 335, 3, "ink")
	bend(b.F, X, Y - 0.12, 0.36, 210, 330, 3, "ink")
	bend(b.F, X, Y - 0.12, 0.52, 218, 322, 4, "gem", true)
	b.F:tri({ X - 0.22, Y - 0.02 }, { X + 0.22, Y - 0.02 }, { X, Y - 0.16 }, -0.3, 0.04, "cloth", { d = 2, shadow = false })
	b.F:tri({ X, Y + 0.03 }, { X, Y + 0.44 }, { X + 0.26, Y + 0.03 }, -0.3, 0.04, "ink", { d = 2, shadow = false })
	for i, r in { { -0.32, 0.34 }, { -0.08, 0.5 }, { 0.2, 0.36 }, { -0.2, 0.02 }, { 0.08, 0.12 }, { 0.32, 0.0 } } do
		b.B:oval(X + r[1], Y + r[2], X + r[1] + 0.03, Y + r[2] + 0.22, 0.08, -0.3, 0.05, if i % 3 == 0 then "gem" else "ink", { d = if i > 5 then 3 else 2, shadow = false, line = false, mat = if i % 3 == 0 then "neon" else "smooth" })
	end
	-- loose pages are films of water
	for i = 1, 4 do
		local p = Binding.pen(s, "Leaf" .. i, 1)
		local o = { mat = "glass", a = 0.7, d = if i < 3 then 1 else i - 1, shadow = false, line = false }
		drop(p, 0.8, 1.1, 0, 0.03, "film", o)
		if i == 2 then
			p:arc(X, Y, 0.8, -80, 50, 5, 0.04, 0, 0.05, "gemLight", { mat = "neon", d = 3, shadow = false, line = false })
		end
	end

	-- bookmark: a ribbon with a glass drop at the end
	b:ribbon("Ribbon", { 0.04, -1.2, 0.1 }, 3, 0.3, 0.17, "cloth", { d = 1 })
	s:ball("Ribbon3", { 0.22, 0.28, 0.22 }, { 0, -0.52, 0 }, "gemLight", { mat = "neon", d = 2 })

	-- level 15: a paper umbrella that keeps the rain in, not out
	s:bone("Brolly", "Spine", { 0, 1.0, 0.05 })
	s:bone("Canopy", "Brolly", { 0, 1.0, 0 })
	if rank >= 3 then
		s:cyl("Brolly", 0.09, 1.5, { 0, 0.4, 0 }, "stick")
		for i, slice in { { 2.3, 0.07 }, { 2.06, 0.09 }, { 1.74, 0.1 }, { 1.36, 0.1 }, { 0.92, 0.1 }, { 0.46, 0.1 } } do
			s:cyl("Canopy", slice[1], slice[2], { 0, 0.0 + (i - 1) * 0.085, 0 }, if i % 2 == 1 then "cloth" else "cloth2")
		end
		s:ball("Canopy", { 0.16, 0.3, 0.16 }, { 0, 0.62, 0 }, "rim", { mat = "metal" })
		for i = 1, 8 do
			local a = i / 8 * 2 * math.pi
			s:ball("Canopy", { 0.13, 0.17, 0.13 }, { math.cos(a) * 1.13, -0.03, math.sin(a) * 1.13 }, if rank >= 4 then "gemLight" else "rim", { mat = if rank >= 4 then "neon" else "metal", d = 2 })
		end
	elseif rank >= 2 then
		-- level 10: a small rain cloud follows it
		for i, puff in { { 0, 0, 0, 0.86 }, { -0.5, -0.08, 0.05, 0.62 }, { 0.52, -0.06, -0.04, 0.66 }, { -0.22, 0.2, 0.08, 0.6 }, { 0.26, 0.18, -0.06, 0.56 } } do
			s:ball("Canopy", { puff[4], puff[4] * 0.74, puff[4] * 0.8 }, { puff[1], puff[2] - 0.1, puff[3] }, if i == 1 then "cloudLow" else "cloud", { shadow = false })
		end
	end

	-- ───── animation ─────
	-- spark: x how hard it rains, y ring of water (0 to 1), z spray
	local function shut(o: any): any
		o.open = o.open or 0
		o.Brolly = { 0, 0, 0, z = -1.05 * (1 - o.open) }
		return o
	end
	b:film("idle", {
		length = 5, loop = true,
		waves = b:flutter(4, 1.6, {
			{ "Book", "y", 0.13, 2.5 }, { "Book", "ry", 4, 5 }, { "CoverF", "ry", 4, 2.5, 0.12 }, { "CoverB", "ry", -4, 2.5, 0.12 }, { "Canopy", "ry", 18, 5 }, { "Canopy", "y", 0.04, 2.5, 0.3 }, { "Brolly", "rz", 3, 2.5, 0.2 },
		}),
	}, {
		{ 0, { pitch = 12 } }, { 3.2, { pitch = 12 } }, { 3.36, { pitch = 16, y = -0.1 } }, { 3.46, { pitch = 12, roll = 13, y = 0.04, spark = { 0, 0, 1 } } }, { 3.56, { pitch = 12, roll = -13, y = 0.05, spark = { 0, 0, 1 } } },
		{ 3.66, { pitch = 12, roll = 11, y = 0.05, spark = { 0, 0, 0.9 } } }, { 3.76, { pitch = 12, roll = -8, spark = { 0, 0, 0.6 } } }, { 3.86, { pitch = 12, roll = 4, spark = { 0, 0, 0.2 } } }, { 4.1, { pitch = 12 }, e = "smooth" }, { 5, { pitch = 12 } },
	})
	b:film("rest", {
		length = 5, loop = true, waves = { { "Book", "y", 0.09, 2.5 }, { "Book", "ry", 9, 5 }, { "CoverF", "ry", -2.5, 2.5 }, { "Canopy", "ry", 18, 5 } },
	}, { { 0, shut({ open = 0.03, roll = 4 }) }, { 2.5, shut({ open = 0.03, roll = -4 }) }, { 5, shut({ open = 0.03, roll = 4 }) } })
	-- falls like a drop, squashes, splashes and opens
	b:film("appear", { length = 1.2, fade = 0 }, {
		{ 0, shut({ open = 0, y = 4 }) }, { 0.36, shut({ open = 0, y = -0.75 }), e = "fall" }, { 0.44, shut({ open = 0.12, y = -0.95, pitch = 24, spark = { 0.6, 0, 1.6 } }), e = "out" },
		{ 0.7, { open = 1.2, y = 0.85, pitch = -10, spark = { 1, 0.2, 1 }, leaves = { 0.9, 0.5, -0.5, -0.9 }, curl = 0 }, e = "out" }, { 0.96, { open = 0.93, y = -0.12, pitch = 16, spark = { 0.3, 0.8, 0 } } }, { 1.2, { open = 1, pitch = 12, spark = { 0, 1, 0 } }, e = "smooth" },
	})
	-- swells and spits out one drop
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, { open = 1, pitch = 12 } }, { 0.06, { open = 0.82, pitch = 17, z = 0.1, y = -0.05 }, e = "out" }, { 0.13, { open = 1.16, pitch = 3, z = -0.24, y = 0.05, spark = { 0, 0, 1 } }, e = "in" },
		{ 0.25, { open = 0.95, pitch = 15, z = 0.06, spark = { 0, 0, 0.4 } }, e = "out" }, { 0.42, { open = 1, pitch = 12 }, e = "smooth" },
	})
	-- leans back like a jug, then pours a long wave
	b:film("skill1", { length = 1.0, hit = 0.42, fade = 0.05 }, {
		{ 0, { open = 1, pitch = 12 } }, { 0.2, { open = 0.8, pitch = 46, y = 0.34, z = 0.35 }, e = "out" }, { 0.28, { open = 0.78, pitch = 50, y = 0.38, z = 0.38 } },
		{ 0.4, { open = 1.2, pitch = -52, y = 0.1, z = -0.4, spark = { 1, 0, 2 }, leaves = { 0.95, 0.6, -0.6, -0.95 } }, e = "in" }, { 0.62, { open = 1.16, pitch = -44, y = 0.05, z = -0.34, spark = { 0.6, 0.6, 1 }, leaves = { 0.9, 0.55, -0.55, -0.9 } } }, { 1.0, { open = 1, pitch = 12, spark = { 0, 1, 0 } }, e = "smooth" },
	})
	-- lies flat and spins like water going down a drain
	b:film("skill2", { length = 1.35, hit = 0.45, fade = 0.06 }, {
		{ 0, { open = 1, pitch = 12 } }, { 0.18, { open = 0.9, pitch = 30, yaw = 40, y = 0.2 }, e = "out" }, { 0.45, { open = 1.2, pitch = 74, yaw = -160, y = -0.2, spark = { 0.6, 0, 1.2 }, leaves = { 0.4, 0.1, -0.1, -0.4 }, curl = 26 }, e = "in" },
		{ 0.95, { open = 1.2, pitch = 74, yaw = -640, y = -0.12, spark = { 0.6, 0.5, 1.2 }, leaves = { 0.4, 0.1, -0.1, -0.4 }, curl = 26 }, e = "lin" }, { 1.35, { open = 1, pitch = 12, yaw = -720, spark = { 0, 1, 0 } }, e = "out" },
	})
	-- drinks itself full, trembles, and lets the whole flood out
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08 }, {
		{ 0, { open = 1, pitch = 12 } }, { 0.35, shut({ open = 0.02, y = -0.2 }), e = "in" }, { 0.8, shut({ open = 0.05, y = 0.7, roll = 6, spark = { 1.6, 0, 0 } }), e = "out" }, { 0.9, shut({ open = 0.09, y = 0.72, roll = -7, spark = { 1.8, 0, 0 } }) }, { 1.0, shut({ open = 0.06, y = 0.74, roll = 8, spark = { 2, 0, 0.3 } }) },
		{ 1.1, shut({ open = 0.12, y = 0.74, roll = -9, spark = { 2, 0, 0.5 } }) }, { 1.2, shut({ open = 0.08, y = 0.7, roll = 6, spark = { 2, 0, 0.6 } }) }, { 1.42, { open = 1.3, y = 1.0, pitch = -16, spark = { 3, 0, 2.4 }, leaves = { 1, 0.8, -0.8, -1 } }, e = "back" },
		{ 1.7, { open = 1.26, y = 0.95, pitch = -10, spark = { 3, 0.3, 2 }, leaves = { 1, 0.75, -0.75, -1 } } }, { 2.1, { open = 1.12, y = 0.4, pitch = 6, spark = { 1.5, 0.9, 0.6 } } }, { 2.5, { open = 1, pitch = 12, spark = { 0, 1, 0 } }, e = "smooth" },
	})
	b:film("open", { length = 2.5, hold = true, fade = 0.1 }, {
		{ 0, { open = 1, pitch = 12 } }, { 0.34, { open = 0.6, y = -0.5, pitch = 26 }, e = "out" }, { 0.7, { open = 1.28, y = 1.05, pitch = -8, spark = { 2, 0.1, 1.6 }, leaves = { 1, 0.8, -0.8, -1 } }, e = "back" },
		{ 1.3, { open = 1.24, y = 1.15, pitch = 0, roll = 3, spark = { 2.6, 0.9, 0.9 }, leaves = { 0.95, 0.7, -0.7, -0.95 } } }, { 1.9, { open = 1.27, y = 1.25, pitch = 0, roll = -3, spark = { 2.8, 1, 0.9 }, leaves = { 1, 0.78, -0.78, -1 } } }, { 2.5, { open = 1.25, y = 1.3, pitch = 2, spark = { 3, 1, 0.9 }, leaves = { 0.95, 0.72, -0.72, -0.95 } } },
	})
	b:film("close", { length = 0.65, hold = true, fade = 0.05 }, {
		{ 0, { open = 1, pitch = 12 } }, { 0.12, { open = 1.12, y = 0.16, pitch = 4 }, e = "out" }, { 0.4, shut({ open = 0, y = -0.16, roll = -8, spark = { 0, 0, 0.6 } }), e = "in" }, { 0.65, shut({ open = 0.03, roll = 4 }), e = "back" },
	})

	-- ───── aura: gathering and falling drops ─────
	s:aura(function(d, t, c)
		local rain, ring, spray = Binding.drive(c)
		local power = c.power
		local n = if d.low then 2 else 4
		-- along the rim a drop grows, hangs, falls and makes a ring in the air below
		for i = 1, n do
			local side = if i % 2 == 0 then 1 else -1
			local bone = c.bone(if side == 1 then "CoverF" else "CoverB")
			local x = (t / 2.3 + Ease.rand(i * 3.1)) % 1
			local a = math.rad(-125 + 70 * Ease.rand(i * 7.7 + math.floor(t / 2.3 + Ease.rand(i * 3.1))))
			local from = (bone * CFrame.new(side * (X + math.cos(a) * (R + 0.06)), Y + math.sin(a) * (R + 0.06), 0.05)).Position
			local grow = math.min(1, x / 0.45)
			local fall = math.max(0, x - 0.5) * 2.3
			local drop0 = 7 * fall * fall
			if drop0 < 1.9 then
				local w = 0.15 * grow
				d:ball(CFrame.new(from - Vector3.new(0, 0.07 * grow + drop0, 0)), Vector3.new(w, w * (1.25 + fall), w), LIGHT, 0.95 * power)
			else
				local k = math.min(1, (fall - math.sqrt(1.9 / 7)) * 2.2)
				d:ring(CFrame.new(from - Vector3.new(0, 1.95, 0)), 0.1 + k * 0.5, 0.05, WHITE, (1 - k) * 0.9 * power)
			end
		end
		-- rain under the cloud or the umbrella, and everywhere when it casts
		local hard = math.max(rain, if rank >= 2 then 0.45 else 0)
		if hard > 0.05 then
			local top = c.bone("Canopy")
			local drops = math.floor((if d.low then 5 else 12) * math.min(hard, 2.4))
			local wide = if rain > 0.5 then 1.9 else 0.85
			for i = 1, drops do
				local x = (t * 1.5 + Ease.rand(i * 5.3)) % 1
				local a, r = Ease.rand(i * 1.9) * 6.283, math.sqrt(Ease.rand(i * 2.7)) * wide
				local at = top.Position + Vector3.new(math.cos(a) * r, (if rain > 0.5 then 1.2 else -0.3) - x * (if rain > 0.5 then 4.4 else 1.7), math.sin(a) * r)
				d:ball(CFrame.new(at), Vector3.new(0.05, 0.3, 0.05), LIGHT, 0.85 * power * math.min(1, (1 - x) * 4))
			end
		end
		if spray > 0.05 then
			local at = c.socket("Mouth")
			d:sparks(at, (t * 2.4) % 1 * 0.6, { n = math.floor(6 + 7 * spray), seed = math.floor(t * 2.4), color = LIGHT, color2 = WHITE, speed = 5 + 3 * spray, spread = 0.95, up = at.LookVector * 0.6 + Vector3.new(0, 1, 0), gravity = 16, size = 0.17, life = 0.6, long = 1.7 })
		end
		local spine = c.bone("Spine")
		Binding.wave(d, spine * CFrame.new(0, -0.2, -0.3), ring, 2.7, BLUE, LIGHT)
		Binding.seal(d, spine * CFrame.new(0, 0, 0.8), 2.6, t, math.clamp((rain - 1.6) / 1.2, 0, 1), BLUE, LIGHT, 6)
		-- a thin ring of water always circles below it
		local pool = CFrame.new(spine.Position - Vector3.new(0, 2.05, 0))
		for i = 0, 1 do
			local x = (t * 0.4 + i * 0.5) % 1
			d:ring(pool, 0.35 + x * 0.85, 0.07 * (1 - x) + 0.02, BLUE, (1 - x) * 0.75 * power)
		end
		d:light(spine * CFrame.new(0, 0, -0.8), LIGHT, 7, (0.3 + math.min(rain, 3) * 0.4) * power)
	end)
end
