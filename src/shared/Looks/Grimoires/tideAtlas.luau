--!strict
-- Tide Atlas: maps of water that has not happened. Two great curling waves for covers, a brass telescope for a spine.
-- Open, a small living sea runs out over its pages, with an island, a ship and a moon that pulls the water around.
-- Habit: the tide goes out, a new island shows, and it turns the page as if it had just drawn it.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ease, Water = Kit.Ease, Kit.Water

local MAIN, LIGHT, DEEP, FOAM = Water.Main, Water.Light, Water.Deep, Water.Foam
local MOON, BRASS, SAIL = Color3.fromHex("FFF3C9"), Color3.fromHex("E2B04A"), Color3.fromHex("FFF9EA")
local ISLE, SAND, WOOD, FLAG = Color3.fromHex("5BBF7A"), Color3.fromHex("F1D28C"), Color3.fromHex("8A5230"), Color3.fromHex("E8483F")

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	s:palette({
		skin = "12478F", mid = "1E6FD0", bright = "49A7F5", deep = "0A2653", foam = "F2FBFF", brass = if rank >= 4 then "FFCF5C" else "E2A93E", brassPale = "FFE7A6", brassDeep = "8C5A16",
		glow = "7FE0FF", page = "F6E7C4", pageEdge = "D8BE8B", pageLine = "A98650", ink = "1D4E89", inkSoft = "6FA6CF", isle = "7FAE6B", sand = "E6C27A", red = "D8432F", rope = "C99A5B", glass = "BFE9FF", moon = "FFF3C9",
	})
	local b = Binding.new(s, { w = 2.0, thick = 0.5, pw = 1.72, ph = 2.24, py = -0.18, lean = 20, leaves = { 0.86, 0.66, -0.66, -0.86 } })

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

	-- ───── the maps ─────
	-- on the two top pages, so they turn with the page
	local flat = function(o: any?): any
		local t = o or {}
		t.shadow, t.line = false, false
		return t
	end
	-- left: an island with its shallows and a dotted way to it
	s:ball("Leaf2c", { 0.74, 0.66, 0.03 }, { 0.38, 0.46, -0.018 }, "inkSoft", flat())
	s:ball("Leaf2c", { 0.54, 0.46, 0.03 }, { 0.39, 0.48, -0.026 }, "sand", flat())
	s:ball("Leaf2c", { 0.34, 0.26, 0.03 }, { 0.4, 0.51, -0.034 }, "isle", flat({ d = 2 }))
	s:ball("Leaf2c", { 0.36, 0.22, 0.03 }, { 0.52, -0.42, -0.018 }, "sand", flat({ d = 2 }))
	s:ball("Leaf2c", { 0.2, 0.11, 0.03 }, { 0.53, -0.41, -0.026 }, "isle", flat({ d = 3 }))
	for i, w in { { "Leaf2b", 0.24, -0.62 }, { "Leaf2b", 0.42, -0.36 }, { "Leaf2b", 0.58, -0.08 }, { "Leaf2c", 0.1, 0.16 } } do
		s:box(w[1] :: string, { 0.06, 0.17, 0.02 }, { w[2] :: number, w[3] :: number, -0.02 }, "red", flat({ rot = { 0, 0, -32 }, d = if i % 2 == 0 then 3 else 2 }))
	end
	for _, turn in { 45, -45 } do
		s:box("Leaf2b", { 0.07, 0.27, 0.02 }, { 0.12, -0.84, -0.02 }, "red", flat({ rot = { 0, 0, turn }, d = 2 }))
	end
	-- right: currents, and a great tail where the map ends
	for i = 0, 2 do
		s:ball("Leaf3b", { 0.5, 0.09, 0.03 }, { 0.36, 0.74 - i * 0.24, 0.016 }, if i == 1 then "inkSoft" else "ink", flat({ d = 2, rot = { 0, 0, 7 } }))
	end
	s:ball("Leaf3c", { 0.17, 0.62, 0.03 }, { 0.34, -0.5, 0.018 }, "ink", flat())
	s:ball("Leaf3c", { 0.5, 0.21, 0.03 }, { 0.15, -0.14, 0.02 }, "ink", flat({ rot = { 0, 0, -36 } }))
	s:ball("Leaf3c", { 0.5, 0.21, 0.03 }, { 0.53, -0.14, 0.02 }, "ink", flat({ rot = { 0, 0, 36 } }))
	s:box("Leaf3c", { 0.72, 0.06, 0.02 }, { 0.36, -0.8, 0.02 }, "inkSoft", flat({ d = 2 }))
	-- under the turning page: a star for steering
	for i = 0, 3 do
		local a = math.rad(i * 45)
		b:petal(-1, 0.55 - math.cos(a) * 0.2, 0.3 - math.sin(a) * 0.34, 0.55 + math.cos(a) * 0.2, 0.3 + math.sin(a) * 0.34, if i % 2 == 0 then 0.12 else 0.07, if i % 2 == 0 then "ink" else "inkSoft", { d = 2, up = 0.012 + i * 0.003 })
	end

	-- bookmark: a rope with a sounding weight, the last thing to arrive
	local rope = s:chain("Rope", "Spine", 3, { 0, -1.5, 0.1 }, { 0, -0.32, 0 })
	for i, bone in rope do
		s:cyl(bone, 0.1, 0.36, { 0, -0.16, 0 }, "rope", { d = if i == 2 then 1 else 2 })
		if i == 3 then
			s:cone(bone, 0.17, 0.42, { 0, -0.78, 0 }, "brass", { mat = "metal" })
			s:ball(bone, { 0.34, 0.24, 0.34 }, { 0, -0.8, 0 }, "brass", { mat = "metal" })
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
		length = 6, loop = true,
		waves = b:flutter(3, 1.9, {
			{ "Book", "y", 0.15, 3 }, { "Book", "ry", 4, 6 }, { "Book", "rz", 2, 3, 0.2 }, { "CoverF", "ry", 3.5, 3, 0.1 }, { "CoverB", "ry", -3.5, 3, 0.1 }, { "Needle", "rz", 24, 1.5 }, { "Needle", "rz", 9, 0.4 },
		}),
	}, {
		{ 0, calm() }, { 2.9, calm() }, { 3.6, calm({ spark = { 0.12, 0, 0 } }) }, { 3.75, calm({ spark = { 0.08, 0, 0 } }) },
		{ 4.35, calm({ spark = { 0.1, 0, 0 }, leaves = { 0.86, 0.66, 0.12, -0.8 }, curl = -14 }), e = "in" }, { 4.8, calm({ spark = { 0.6, 0.3, 0.6 }, leaves = { 0.86, 0.66, -0.4, -0.84 } }), e = "out" }, { 5.3, calm({ spark = { TIDE, 0.95, 0.2 } }), e = "smooth" }, { 6, calm() },
	})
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
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08 }, {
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
		local power = c.power
		local spine: CFrame = c.bone("Spine")
		local mouth: CFrame = c.socket("Mouth")
		-- the sea lies level, whatever the book does, and runs out in front of the pages
		local flat = Vector3.new(mouth.LookVector.X, 0, mouth.LookVector.Z)
		local ahead = if flat.Magnitude > 0.2 then flat.Unit else Vector3.new(0, 0, -1)
		local wide = 1.25 * math.min(1.35, 0.25 + tide * 0.75)
		local here = CFrame.lookAt(mouth.Position, mouth.Position + ahead) * CFrame.new(0, -0.42 + 0.12 * math.min(tide, 2), -0.62)
		local moonAt = t * 0.9
		local moonOut = 1.95 + 0.25 * math.min(tide, 2)
		local moon = here * CFrame.new(math.cos(moonAt) * moonOut, 0.95 + 0.25 * math.sin(moonAt * 2), math.sin(moonAt) * moonOut * 0.7)
		local on = math.clamp(tide * 1.4, 0, 1) * power
		if on > 0.04 then
			local bulge = math.cos(moonAt) * 0.1
			d:ball(here * CFrame.new(0, -0.12, 0) * CFrame.Angles(0, 0, bulge * 0.6), Vector3.new(wide * 2, 0.5, wide * 1.5), DEEP, 0.75 * on, "smooth")
			d:ball(here * CFrame.new(bulge, 0, 0) * CFrame.Angles(0, 0, bulge), Vector3.new(wide * 1.94, 0.26, wide * 1.44), MAIN, 0.85 * on, "smooth")
			-- small waves run toward the reader and fall off the edge
			local rows = if d.low then 2 else 4
			for i = 1, rows do
				local x = (t * 0.45 + i / rows) % 1
				local z = 0.62 * wide - x * 1.28 * wide
				local w = wide * 1.7 * math.sqrt(math.max(0.05, 1 - (z / (0.76 * wide)) ^ 2))
				local h = (0.1 + 0.05 * wild) * Ease.bump(0.15 + 0.7 * x)
				d:ball(here * CFrame.new(0, 0.1 + h * 0.4, z), Vector3.new(w, h * 1.8, 0.17), LIGHT, 0.9 * on, "smooth")
				d:ball(here * CFrame.new(0, 0.13 + h * 0.9, z - 0.04), Vector3.new(w * 0.86, 0.06, 0.09), FOAM, on, "smooth")
			end
			-- water pouring over the front edge
			local falls = if d.low then 4 else 9
			for i = 1, falls do
				local a = math.rad(-62 + 124 * (i - 0.5) / falls)
				local x = (t * 1.25 + Ease.rand(i * 4.1)) % 1
				local edge = here * CFrame.new(math.sin(a) * wide * 0.96, -0.04, -math.cos(a) * wide * 0.72)
				d:ball(edge * CFrame.new(0, -1.35 * x * x, -0.12 * x), Vector3.new(0.15, 0.3 + 0.55 * x, 0.1), if i % 2 == 0 then FOAM else LIGHT, on * (1 - x) * 0.95, "smooth")
			end
			-- the island and its lighthouse stand in low water, the ship sails around it
			local dry = math.clamp(1.25 - tide * 0.28, 0.35, 1.2)
			local isle = here * CFrame.new(-0.3 * wide, 0.02, 0.12)
			d:ball(isle, Vector3.new(0.72, 0.22 + 0.2 * dry, 0.58), SAND, on, "smooth")
			d:ball(isle * CFrame.new(0, 0.1 + 0.06 * dry, 0), Vector3.new(0.5, 0.26 * dry, 0.4), ISLE, on, "smooth")
			if not d.low then
				d:post(isle * CFrame.new(0.05, 0.36, 0), 0.1, 0.34, SAIL, on, "smooth")
				d:ball(isle * CFrame.new(0.05, 0.57, 0), 0.13, MOON, on)
			end
			local sail = t * -0.7
			local ship = here * CFrame.new(math.cos(sail) * wide * 0.66, 0.19 + 0.04 * math.sin(t * 3), math.sin(sail) * wide * 0.44) * CFrame.Angles(0, -sail, math.sin(t * 2.6) * 0.14)
			d:ball(ship, Vector3.new(0.16, 0.15, 0.42), WOOD, on, "smooth")
			d:box(ship * CFrame.new(0, 0.22, 0) * CFrame.Angles(math.rad(6), 0, 0), Vector3.new(0.03, 0.3, 0.26), SAIL, on, "smooth")
			d:box(ship * CFrame.new(0, 0.41, 0.05), Vector3.new(0.03, 0.07, 0.13), FLAG, on, "smooth")
		end
		-- the moon, with a pale path of light under it
		local moonOn = math.clamp(tide * 2, 0.2, 1) * power
		d:ball(moon, 0.42 + (if rank >= 2 then 0.14 else 0), MOON, moonOn)
		d:ball(moon, 0.62 + (if rank >= 2 then 0.2 else 0), MOON, 0.22 * moonOn, "field")
		if rank >= 2 then
			-- level 10: the moon leaves its whole path behind
			d:ring(here * CFrame.new(0, 0.95, 0) * CFrame.Angles(math.rad(8), -moonAt - math.rad(70), 0), moonOut * 0.96, 0.05, MOON, 0.6 * moonOn, 140)
		end
		if rank >= 4 then
			-- level 20: seven stars that only turn up at high water
			for i = 1, if d.low then 3 else 7 do
				local a = i / 7 * 2 * math.pi - t * 0.5
				local at = spine * CFrame.new(math.cos(a) * 2.7, 0.2 + math.sin(a) * 2.2, 0.5)
				d:box(at * CFrame.Angles(0, 0, math.rad(45) + t), 0.15 + 0.05 * math.sin(t * 4 + i * 2), if i % 2 == 0 then BRASS else FOAM, 0.95 * power)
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
		local pool = CFrame.new(spine.Position - Vector3.new(0, 2.7, 0))
		d:ring(pool * CFrame.Angles(0, t, 0), 1.05, 0.05, LIGHT, 0.8 * power, 250)
		d:ring(pool * CFrame.Angles(0, -t * 1.3, 0), 0.75, 0.04, MAIN, 0.8 * power, 200)
		d:motes(pool, t, { n = if d.low then 4 else 9, radius = 1.5, height = 4, color = LIGHT, size = 0.15, period = 2.6, spin = 0.5, alpha = 0.9 * power })
		d:light(here * CFrame.new(0, -0.7, -0.6), LIGHT, 7, (0.1 + math.max(0, math.min(tide, 3) - 1) * 0.35) * power)
	end)
end
