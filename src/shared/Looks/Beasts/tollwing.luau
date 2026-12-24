--!strict
-- Tollwing, rank E: when the bell towers fell, something was asleep in the biggest bell. It never took the bell off. The bell is its ribs now,
-- and the clapper is its tail.
-- Habit: it wraps itself in its wings, waits until everything is quiet, and strikes the hour.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Grim = require(script.Parent.Shared.Grim)
local Ease = Kit.Ease

local GOLD, PALE = Color3.fromHex("F5C542"), Color3.fromHex("FFF0B3")

return function(s: Kit.Builder)
	s:palette({ hide = "2A262D", iron = "3B3531", worn = "5E5040", brass = "9A7432", bone = "D8CBB0", old = "A08F70", skin = "4A3941", web = "372B33", glow = "F0AE2E", hot = "FFE08A", void = "0B090B" })
	s:grain({ hide = "hide", iron = "steel", worn = "rust", brass = "metal", bone = "limestone", old = "limestone", skin = "leather", web = "leather" })
	s.info.side = 0.7

	s:bone("Body", "Root", { 0, 4.1, 0 })
	s:bone("Bell", "Body", { 0, 0.2, 0 })
	s:bone("Neck", "Body", { 0, 0.3, -0.08 })
	s:bone("Head", "Neck", { 0, 0.5, -0.24 })
	s:bone("Jaw", "Head", { 0, -0.18, -0.16 })

	-- ───── the bell: black iron, cracked from the rim up, with teeth where the rim broke ─────
	s:stack("Bell", { { 2.6, 0.2 }, { 2.32, 0.2 }, { 2.06, 0.3 }, { 1.9, 0.42 }, { 1.78, 0.5 }, { 1.58, 0.34 }, { 1.26, 0.2 }, { 0.84, 0.16 } }, { 0, -2.32, 0 }, "iron")
	s:cyl("Bell", 2.0, 0.1, { 0, -1.24, 0 }, "brass", { d = 2 })
	s:cyl("Bell", 2.68, 0.1, { 0, -2.12, 0 }, "brass")
	s:ball("Bell", { 2.1, 0.5, 2.1 }, { 0, -2.06, 0 }, "glow", { mat = "neon", shadow = false, line = false })
	for i = 0, 8 do
		local a = i / 9 * 2 * math.pi + 0.2
		local x, z = math.sin(a), math.cos(a)
		local long = if i % 3 == 0 then 0.74 elseif i % 3 == 1 then 0.46 else 0.58
		Grim.thorn(s, "Bell", { x * 1.17, -2.2, z * 1.17 }, { x * 1.02, -2.24 - long, z * 1.02 }, 0.3, "old", { d = if i % 3 == 2 then 2 else 1 }, 0.6, { x, 0, z })
	end
	-- the crack, and the note that never stopped behind it
	local CRACK = { { 0.3, -2.3, -1.3 }, { -0.08, -1.92, -1.12 }, { 0.26, -1.5, -0.98 }, { -0.1, -1.02, -0.92 }, { 0.12, -0.62, -0.84 } }
	for i = 1, #CRACK - 1 do
		local a, b = CRACK[i], CRACK[i + 1]
		local at = { (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, (a[3] + b[3]) / 2 }
		local way = Vector3.new(b[1] - a[1], b[2] - a[2], b[3] - a[3])
		s:box("Bell", { 0.26 - 0.045 * i, way.Magnitude * 1.12, 0.08 }, at, "hot", { mat = "neon", shadow = false, line = false, rot = Grim.lay(way, Vector3.new(0, 0, -1)) })
	end
	Grim.thorn(s, "Bell", { 0.2, -1.5, -0.98 }, { 0.62, -1.24, -0.72 }, 0.12, "hot", { mat = "neon", shadow = false, line = false, d = 2 })
	Grim.thorn(s, "Bell", { -0.06, -1.9, -1.14 }, { -0.66, -1.7, -0.86 }, 0.12, "hot", { mat = "neon", shadow = false, line = false, d = 2 })
	-- its own ribs hold the bell from behind
	s:mirror(function(side)
		for i, y in { -0.42, -0.94 } do
			local r = 0.84 + 0.12 * i
			s:curve("Bell", { { side * 0.12, y + 0.3, r * 0.94, 0.26 }, { side * r * 0.95, y + 0.08, r * 0.42, 0.24 }, { side * r * 1.0, y - 0.12, -r * 0.4, 0.2 }, { side * r * 0.42, y - 0.34, -r * 1.04, 0.09 } }, 3, "bone", { long = 1.6, d = if i == 1 then 1 else 2 })
		end
	end)
	-- the clapper
	local clap = s:chain("Clap", "Bell", 4, { 0, -1.9, 0 }, { 0, -0.36, 0 })
	for i = 1, 3 do
		s:ball(clap[i], { if i % 2 == 0 then 0.12 else 0.3, 0.46, if i % 2 == 0 then 0.3 else 0.12 }, { 0, -0.16, 0 }, "worn", { d = if i == 1 then 2 else 1 })
	end
	s:ball(clap[4], { 0.62, 0.66, 0.62 }, { 0, -0.24, 0 }, "worn")
	for i = 0, 4 do
		local a = i / 5 * 2 * math.pi
		Grim.thorn(s, clap[4], { math.sin(a) * 0.2, -0.26, math.cos(a) * 0.2 }, { math.sin(a) * 0.56, -0.42, math.cos(a) * 0.56 }, 0.2, "bone", { d = if i % 2 == 0 then 1 else 2 })
	end
	s:sway(clap, { stiff = 26, damp = 2.2, lift = 34, wind = 6, hang = 1 })

	-- ───── ruff and neck ─────
	s:ball("Neck", { 0.86, 0.9, 0.86 }, { 0, 0.14, -0.02 }, "hide")
	for i = 0, 6 do
		local a = (i / 6 - 0.5) * 4.4 + math.pi
		local x, z = -math.sin(a), -math.cos(a)
		Grim.thorn(s, "Neck", { x * 0.3, 0.18, z * 0.3 }, { x * 0.98, -0.16 + 0.1 * (i % 2), z * 0.98 }, 0.42, "hide", { d = if i % 2 == 0 then 1 else 2 }, 0.55, { x * 0.3, 1, z * 0.3 })
	end

	-- ───── head: no eyes worth speaking of. All ears, and the teeth are for the rest ─────
	s:ball("Head", { 0.8, 0.74, 0.86 }, { 0, 0.08, 0.02 }, "hide")
	s:ball("Head", { 0.56, 0.42, 0.72 }, { 0, -0.02, -0.4 }, "bone")
	s:ball("Head", { 0.66, 0.28, 0.5 }, { 0, 0.24, -0.26 }, "bone")
	-- the leaf on its nose
	Grim.blade(s, "Head", { 0, 0.02, -0.74 }, { 0, 0.76, -0.56 }, 0.36, 0.08, "bone", nil, { 0, 0, -1 })
	s:mirror(function(side)
		s:ball("Head", { 0.12, 0.1, 0.12 }, { side * 0.1, 0.02, -0.76 }, "void", { d = 2 })
		s:ball("Head", { 0.26, 0.09, 0.14 }, { side * 0.25, 0.12, -0.54 }, "hot", { mat = "neon", shadow = false, line = false, rot = { 0, side * -24, side * 24 } })
		Grim.thorn(s, "Head", { side * 0.12, 0.2, -0.56 }, { side * 0.56, 0.46, -0.16 }, 0.2, "bone", nil, 0.6)
		Grim.thorn(s, "Head", { side * 0.18, -0.12, -0.66 }, { side * 0.2, -0.72, -0.6 }, 0.15, "bone")
		Grim.thorn(s, "Head", { side * 0.27, -0.12, -0.44 }, { side * 0.3, -0.42, -0.42 }, 0.12, "bone", { d = 2 })
	end)
	s:ball("Jaw", { 0.44, 0.18, 0.66 }, { 0, -0.1, -0.24 }, "old")
	s:ball("Jaw", { 0.32, 0.12, 0.5 }, { 0, -0.0, -0.22 }, "glow", { mat = "neon", shadow = false, line = false, d = 2 })
	s:mirror(function(side, L)
		Grim.thorn(s, "Jaw", { side * 0.12, -0.06, -0.46 }, { side * 0.14, 0.26, -0.5 }, 0.11, "bone", { d = 2 })
		-- ears as tall as its body. They glow when they catch a sound
		local ear = "Ear" .. L
		s:bone(ear, "Head", { side * 0.28, 0.32, 0.06 }, { 0, 0, 0 })
		s:tri(ear, { side * -0.16, -0.06, -0.06 }, { side * 0.4, 0.02, 0.1 }, { side * 0.86, 1.9, 0.3 }, 0.1, "hide")
		s:tri(ear, { side * -0.04, 0.06, -0.08 }, { side * 0.3, 0.1, 0.02 }, { side * 0.74, 1.5, 0.2 }, 0.08, "skin", { line = false })
		Grim.thorn(s, ear, { side * 0.12, 0.16, -0.1 }, { side * 0.62, 1.26, 0.12 }, 0.1, "glow", { mat = "neon", shadow = false, line = false })
		Grim.thorn(s, ear, { side * -0.14, -0.04, -0.08 }, { side * 0.3, 0.9, 0.04 }, 0.14, "bone", { d = 2 })
	end)
	s:sway({ "EarL" }, { stiff = 150, damp = 9, lift = 10, wind = 2 })
	s:sway({ "EarR" }, { stiff = 150, damp = 9, lift = 10, wind = 2 })

	-- ───── wings ─────
	local both = {}
	s:mirror(function(side, L)
		both[if side < 0 then 1 else 2] = Grim.wing(s, "Body", side, L, {
			root = { 0.5, 0.06, 0.22 }, sweep = 16, tilt = 6, thick = 0.3, bone = "hide", quill = "old", skin = "skin", web = "web", claw = "bone", scallop = 0.72,
			arm = { 62, 1.7 }, fore = { 36, 2.1 }, fingers = { { 48, 3.6 }, { 84, 4.3 }, { 118, 3.9 }, { 152, 3.0 } },
			shut = { 118, 12, 190, 184, 178, 172 }, hem = { 0.34, -1.7, 0.4 },
		})
	end)

	s:trail("ForeL", { 0, 0, 0 }, { 0, 1.4, 0 }, "glow")
	s:trail("ForeR", { 0, 0, 0 }, { 0, 1.4, 0 }, "glow")
	s:socket("Mouth", "Head", { 0, -0.1, -0.9 })
	s:socket("ClawL", "ForeL", { -1.2, 1.9, -0.4 })
	s:socket("ClawR", "ForeR", { 1.2, 1.9, -0.4 })
	s:socket("Crown", "Head", { 0, 1.4, 0.2 })
	s:socket("Rim", "Bell", { 0, -2.3, 0 })
	s:socket("Clapper", "Clap4", { 0, -0.3, 0 })

	-- ───── animation ─────
	local L = 7.2
	s:clip("idle", {
		length = L, loop = true,
		waves = Grim.flap({ { "Body", "y", 0.16, 1.2, 0.2 }, { "Body", "rx", 2, 2.4 }, { "Bell", "rx", 6, 2.4, 0.25 }, { "Bell", "rz", 3, 3.6 }, { "Head", "rx", 2, 1.2 } }, both, 15, 1.2),
		keys = Grim.wings({
			-- wraps itself in the dark, listens, and strikes the hour
			Body = { { 0, 0, 0, 0 }, { 3.3, 0, 0, 0 }, { 3.8, 0, 0, 0, y = -0.5, e = "smooth" }, { 5.1, 0, 0, 0, y = -0.6 }, { 5.35, 0, 0, 0, y = -0.75, e = "out" }, { 5.6, 0, 0, 0, y = 0.5, e = "out" }, { 6.6, 0, 0, 0 }, { L, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.9, 0, 0, 0 }, { 1.05, -6, 38, 0, e = "back" }, { 1.9, -6, 40, 0 }, { 2.08, -6, -36, 0, e = "back" }, { 3.0, -6, -38, 0 }, { 3.7, -26, 0, 0 }, { 5.3, -28, 0, 0 }, { 5.55, 16, 0, 0, e = "out" }, { 6.3, 12, 0, 0 }, { L, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 1.05, 0, 0, 16, e = "back" }, { 1.9, 0, 0, 16 }, { 2.08, 0, 0, -16, e = "back" }, { 3.0, 0, 0, -16 }, { 3.7, -6, 0, 0 }, { 5.55, 6, 0, 0 }, { L, 0, 0, 0 } },
			Jaw = { { 0, -5, 0, 0 }, { 5.3, -2, 0, 0 }, { 5.56, -46, 0, 0, e = "out" }, { 6.2, -40, 0, 0 }, { 6.45, -4, 0, 0, e = "in" }, { L, -5, 0, 0 } },
			Bell = { { 0, 0, 0, 0 }, { 5.2, 0, 0, 0 }, { 5.36, 20, 0, 0, e = "out" }, { 5.6, -34, 0, 0, e = "in" }, { 6.0, 18, 0, 0 }, { 6.4, -8, 0, 0 }, { 6.8, 0, 0, 0 }, { L, 0, 0, 0 } },
			EarL = { { 0, 0, 0, 0 }, { 0.8, 0, 0, 0 }, { 0.92, 0, 30, -6, e = "out" }, { 2.0, 0, 0, 0 }, { 3.7, 16, 0, -8 }, { 5.3, 16, 0, -8 }, { 5.6, 0, 0, 0 }, { L, 0, 0, 0 } },
			EarR = { { 0, 0, 0, 0 }, { 1.98, 0, 0, 0 }, { 2.08, 0, -30, 6, e = "out" }, { 3.1, 0, 0, 0 }, { 3.7, 16, 0, 8 }, { 5.3, 16, 0, 8 }, { 5.6, 0, 0, 0 }, { L, 0, 0, 0 } },
		}, both, { { 0, 0.9, 0, 6 }, { 3.2, 0.9, 0, 6 }, { 3.85, 0, 0, -26 }, { 5.3, 0, 0, -28 }, { 5.6, 1.06, 22, 4, e = "back" }, { 6.4, 0.95, 4, 6 }, { L, 0.9, 0, 6 } }),
		faces = { { 0, "angry" } }, cues = { { 5.58, "toll" } },
	})
	s:clip("walk", {
		length = 0.62, loop = true,
		waves = Grim.flap({ { "Body", "y", 0.26, 0.62, 0.22 }, { "Bell", "rx", 9, 0.62, 0.3 }, { "Head", "rx", 4, 0.62, 0.1 } }, both, 30, 0.62),
		keys = Grim.wings({ Body = { { 0, -24, 0, 0 } }, Bell = { { 0, -14, 0, 0 } }, Neck = { { 0, 14, 0, 0 } }, Head = { { 0, 8, 0, 0 } }, Jaw = { { 0, -12, 0, 0 } } }, both, { { 0, 0.95, 4, 10 } }),
		faces = { { 0, "angry" } }, cues = { { 0.1, "flap" } },
	})
	-- Toll: draws back, throws the bell forward, and the note leaves it
	s:clip("attack", {
		length = 1.1, hit = 0.5,
		keys = Grim.wings({
			Body = { { 0, 0, 0, 0 }, { 0.3, 18, 0, 0, y = 0.4, z = 0.8, e = "out" }, { 0.38, 18, 0, 0, y = 0.45, z = 0.85 }, { 0.5, -26, 0, 0, y = -0.1, z = -1.0, e = "in" }, { 0.6, -24, 0, 0, z = -1.05 }, { 0.85, 8, 0, 0, y = 0.1, z = -0.3 }, { 1.1, 0, 0, 0 } },
			Bell = { { 0, 0, 0, 0 }, { 0.32, 34, 0, 0, e = "out" }, { 0.52, -52, 0, 0, e = "in" }, { 0.75, 26, 0, 0 }, { 0.95, -10, 0, 0 }, { 1.1, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.3, 14, 0, 0 }, { 0.5, 12, 0, 0, e = "in" }, { 1.1, 0, 0, 0 } },
			Jaw = { { 0, -5, 0, 0 }, { 0.38, -10, 0, 0 }, { 0.5, -52, 0, 0, e = "out" }, { 0.72, -44, 0, 0 }, { 0.86, -5, 0, 0, e = "in" }, { 1.1, -5, 0, 0 } },
		}, both, { { 0, 0.9, 0, 6 }, { 0.32, 1.05, 34, 26, e = "out" }, { 0.5, 0.85, -26, -34, e = "in" }, { 0.66, 0.85, -22, -26 }, { 1.1, 0.9, 0, 6 } }),
		faces = { { 0, "angry" } }, cues = { { 0.5, "toll" } },
	})
	-- Three Strokes: folds up, and every stroke throws the wings open
	do
		local AT = { 0.8, 1.14, 1.5 }
		local body, bell, neck, jaw, wing = { { 0, 0, 0, 0 } } :: { any }, { { 0, 0, 0, 0 } } :: { any }, { { 0, 0, 0, 0 } } :: { any }, { { 0, -5, 0, 0 } } :: { any }, { { 0, 0.9, 0, 6 } } :: { any }
		table.insert(body, { 0.5, -6, 0, 0, y = 0.7, e = "out" })
		table.insert(wing, { 0.5, 0.1, 6, -26, e = "out" })
		for i, t in AT do
			local k, way = 0.8 + 0.2 * i, if i % 2 == 0 then -1 else 1
			table.insert(body, { t - 0.1, 4, 0, way * 7, y = 0.85 })
			table.insert(body, { t, -10 * k, 0, way * -9, y = 0.3, e = "in" })
			table.insert(bell, { t - 0.1, 10, 0, way * 34 * k, e = "out" })
			table.insert(bell, { t + 0.02, -10, 0, way * -46 * k, e = "in" })
			table.insert(neck, { t - 0.1, -14, 0, 0 })
			table.insert(neck, { t, 20 * k, 0, 0, e = "out" })
			table.insert(jaw, { t - 0.06, -5, 0, 0 })
			table.insert(jaw, { t, -52, 0, 0, e = "out" })
			table.insert(wing, { t - 0.1, 0.3, 10, -20 })
			table.insert(wing, { t + 0.02, 1.08, 20 * k, 8, e = "out" })
		end
		table.insert(body, { 2.1, 0, 0, 0 })
		table.insert(bell, { 1.8, 0, 0, -16 })
		table.insert(bell, { 2.1, 0, 0, 0 })
		table.insert(neck, { 2.1, 0, 0, 0 })
		table.insert(jaw, { 1.85, -46, 0, 0 })
		table.insert(jaw, { 2.0, -5, 0, 0, e = "in" })
		table.insert(wing, { 2.1, 0.9, 0, 6 })
		s:clip("special", {
			length = 2.1, hit = 0.8, keys = Grim.wings({ Body = body, Bell = bell, Neck = neck, Jaw = jaw }, both, wing),
			faces = { { 0, "angry" } }, cues = { { 0.8, "toll" }, { 1.14, "toll" }, { 1.5, "toll" } },
		})
	end
	-- Midnight: up, wings shut, and down on them like the bell that it is. Then the clapper strikes
	s:clip("ultimate", Grim.pace({
		length = 1.7, hit = 0.9, fade = 0.05,
		keys = Grim.wings({
			Body = { { 0, 0, 0, 0 }, { 0.12, 0, 0, 0, y = -0.7, e = "out" }, { 0.36, 6, 0, 0, y = 1.6, e = "out" }, { 0.56, 0, 180, 0, y = 2.0 }, { 0.72, 0, 360, 0, y = -0.6, e = "in" }, { 0.78, 0, 360, 0, y = -0.95 }, { 0.9, 0, 360, 0, y = -0.7 }, { 1.2, 0, 360, 0, y = -0.6 }, { 1.7, 0, 360, 0 } },
			Bell = { { 0, 0, 0, 0 }, { 0.72, 0, 0, 0 }, { 0.82, 0, 0, 16, e = "out" }, { 0.9, 0, 0, -20, e = "in" }, { 1.05, 0, 0, 14 }, { 1.2, 0, 0, -8 }, { 1.4, 0, 0, 0 }, { 1.7, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.3, 24, 0, 0 }, { 0.6, -30, 0, 0 }, { 0.86, -34, 0, 0 }, { 0.96, 36, 0, 0, e = "out" }, { 1.35, 30, 0, 0 }, { 1.7, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.6, -14, 0, 0 }, { 0.96, 10, 0, 0, e = "out" }, { 1.7, 0, 0, 0 } },
			Jaw = { { 0, -5, 0, 0 }, { 0.34, -40, 0, 0, e = "out" }, { 0.6, 0, 0, 0 }, { 0.88, 0, 0, 0 }, { 0.96, -58, 0, 0, e = "out" }, { 1.35, -48, 0, 0 }, { 1.55, -5, 0, 0 }, { 1.7, -5, 0, 0 } },
		}, both, { { 0, 0.9, 0, 6 }, { 0.12, 1, 40, 6, e = "out" }, { 0.32, 0.9, -24, 0, e = "in" }, { 0.5, 0, 0, -28 }, { 0.86, 0, 0, -30 }, { 0.98, 1.1, 30, 8, e = "out" }, { 1.3, 1.02, 14, 8 }, { 1.7, 0.9, 0, 6 } }),
		faces = { { 0, "angry" } }, cues = { { 0.14, "flap" }, { 0.76, "land" }, { 0.9, "toll" } },
	}, 7 / 9))
	-- a bell falls out of the sky. Then it opens its wings
	s:clip("appear", {
		length = 1.7, fade = 0,
		keys = Grim.wings({
			Body = { { 0, 0, 0, 0, y = 16 }, { 0.3, 0, 0, 0, y = -1.15, e = "in" }, { 0.38, 0, 0, 5, y = -0.95 }, { 0.48, 0, 0, 0, y = -1.12 }, { 0.98, 0, 0, 0, y = -1.12 }, { 1.24, 8, 0, 0, y = 0.7, e = "out" }, { 1.7, 0, 0, 0 } },
			Bell = { { 0, 0, 0, 0 }, { 1.0, 0, 0, 0 }, { 1.2, 0, 0, 20 }, { 1.4, 0, 0, -14 }, { 1.7, 0, 0, 0 } },
			Neck = { { 0, -34, 0, 0, y = -0.6 }, { 0.7, -34, 0, 0, y = -0.6 }, { 0.86, 0, 0, 0, y = 0, e = "back" }, { 1.2, 26, 0, 0, e = "out" }, { 1.7, 0, 0, 0 } },
			Head = { { 0, -10, 0, 0 }, { 0.86, 0, 34, 0, e = "back" }, { 1.0, 0, 0, 0 }, { 1.2, 8, 0, 0 }, { 1.7, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 1.06, 0, 0, 0 }, { 1.2, -56, 0, 0, e = "out" }, { 1.5, -44, 0, 0 }, { 1.64, -5, 0, 0 }, { 1.7, -5, 0, 0 } },
		}, both, { { 0, 0, 0, -28 }, { 1.0, 0, 0, -28 }, { 1.22, 1.1, 32, 8, e = "out" }, { 1.7, 0.9, 0, 6 } }),
		faces = { { 0, "angry" } }, cues = { { 0.3, "land" }, { 1.2, "toll" } },
	})
	s:clip("hurt", {
		length = 0.46, fade = 0.04,
		keys = Grim.wings({
			Body = { { 0, 0, 0, 0 }, { 0.08, 22, 10, 10, y = -0.2, z = 0.8, e = "out" }, { 0.46, 0, 0, 0 } }, Bell = { { 0, 0, 0, 0 }, { 0.1, -30, 0, 14, e = "out" }, { 0.46, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.08, 20, 20, 0, e = "out" }, { 0.46, 0, 0, 0 } }, Jaw = { { 0, -5, 0, 0 }, { 0.08, -46, 0, 0, e = "out" }, { 0.46, -5, 0, 0 } },
		}, both, { { 0, 0.9, 0, 6 }, { 0.08, 0.6, 26, -24, e = "out" }, { 0.46, 0.9, 0, 6 } }),
		faces = { { 0, "hurt" } }, cues = { { 0.05, "clang" } },
	})
	s:clip("fall", {
		length = 1.6, hold = true, fade = 0.06,
		keys = Grim.wings({
			Body = { { 0, 0, 0, 0 }, { 0.14, 16, 0, 0, y = 0.4, e = "out" }, { 0.52, 0, 0, 12, y = -1.2, e = "in" }, { 0.66, 0, 0, 22, y = -0.8, e = "out" }, { 0.92, 0, 14, 74, y = -2.4, x = 0.4, e = "in" }, { 1.04, 0, 16, 66, y = -2.3, x = 0.5 }, { 1.16, 0, 18, 76, y = -2.42, x = 0.6, e = "in" }, { 1.6, 0, 18, 76, y = -2.42, x = 0.6 } },
			Neck = { { 0, 0, 0, 0 }, { 0.14, 26, 0, 0 }, { 0.92, -20, 0, -20, e = "in" }, { 1.6, -24, 0, -26 } }, Jaw = { { 0, -5, 0, 0 }, { 0.14, -50, 0, 0, e = "out" }, { 1.2, -14, 0, 0 } },
		}, both, { { 0, 0.9, 0, 6 }, { 0.14, 1.05, 34, 10, e = "out" }, { 0.55, 0.5, 40, 0, e = "in" }, { 1.0, 0.25, 6, 30 }, { 1.6, 0.2, 0, 34 } }),
		faces = { { 0, "hurt" }, { 1.1, "blink" } }, cues = { { 0.52, "clang" }, { 0.92, "clang" } },
	})
	s:clip("happy", {
		length = 1.6, loop = true,
		waves = Grim.flap({ { "Body", "y", 0.2, 0.8 } }, both, 22, 0.8),
		keys = Grim.wings({ Neck = { { 0, 22, 0, 0 } }, Jaw = { { 0, -40, 0, 0 }, { 0.8, -52, 0, 0 }, { 1.6, -40, 0, 0 } }, Bell = { { 0, 0, 0, -34 }, { 0.8, 0, 0, 34 }, { 1.6, 0, 0, -34 } } }, both, { { 0, 1.05, 14, 0 } }),
		faces = { { 0, "angry" } }, cues = { { 0.4, "toll" }, { 1.2, "toll" } },
	})

	-- ───── aura: the note that never stopped ─────
	-- when the clapper strikes in each clip
	local STROKES: { [string]: { number } } = { idle = { 5.58 }, attack = { 0.5 }, special = { 0.8, 1.14, 1.5 }, ultimate = { 0.9 }, appear = { 1.2 }, happy = { 0.4, 1.2 } }
	s:aura(function(d, t, c)
		local low = c.clip("fall")
		local power = c.power * (1 - (if low then Ease.at(low, 0.5, 1.2) else 0))
		local bell = c.bone("Bell")
		local ring = 0
		for name, list in STROKES do
			local now = c.clip(name)
			if now then
				for _, when in list do
					local x = (now - when) / 0.8
					if x > 0 and x < 1 then
						ring = math.max(ring, 1 - x)
						-- the sound leaves the rim in rings
						for k = 0, if d.low then 1 else 2 do
							local own = math.clamp(x * 1.3 - 0.14 * k, 0, 1)
							if own > 0 and own < 1 then
								d:ring(bell * CFrame.new(0, -2.2 - 0.9 * own, 0), 1.5 + 3.8 * Ease.outCubic(own), 0.26 * (1 - own), if k == 0 then PALE else GOLD, (1 - own) * power)
							end
						end
					end
				end
			end
		end
		-- a low hum all the time: two thin rings that breathe around the rim
		for k = 0, 1 do
			local x = (t * 0.42 + k * 0.5) % 1
			d:ring(bell * CFrame.new(0, -2.36 - 0.3 * x, 0), 1.24 + 0.75 * x, 0.07, GOLD, 0.7 * (1 - x) * math.min(1, x * 5) * power)
		end
		d:motes(bell * CFrame.new(0, -2.2, 0), t, { n = 7, radius = 1.3, height = 1.7, color = GOLD, size = 0.1, period = 2.6, alpha = 0.8 * power })
		d:light((bell * CFrame.new(0, -2.2, 0)).Position, GOLD, 9 + 6 * ring, (0.8 + 1.4 * ring) * power)
	end)
	-- dust where it lands
	s:aura(function(d, t, c)
		local now = c.clip("appear")
		if now and now > 0.29 and now < 0.95 then
			local x = (now - 0.29) / 0.66
			d:emit("dust", c.root * CFrame.new(0, 0.3, 0), Vector3.new(2.6, 0.2, 2.6), 0.7, 1.6 * (1 - x))
			d:ring(c.root * CFrame.new(0, 0.12, 0), 1.4 + 4.6 * Ease.outCubic(x), 0.5 * (1 - x), PALE, 0.8 * (1 - x))
		end
	end)
end
