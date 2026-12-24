--!strict
-- Drownlight, rank B: ships followed a lamp into the deep water, and none came back to say who carried it.
-- Habit: it lets the lamp swing in front of its face. You look at the lamp. That is the idea.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Grim = require(script.Parent.Shared.Grim)
local Ease = Kit.Ease

local DEEP, GLOW, LAMP, PALE = Color3.fromHex("1C6FB8"), Color3.fromHex("4CC3FF"), Color3.fromHex("FFD98A"), Color3.fromHex("CFF1FF")

return function(s: Kit.Builder)
	s:palette({
		skin = "2E3B46", back = "222C35", belly = "46545C", bone = "CFC9B6", tooth = "E6DFC8", old = "8C8878", fin = "2B5568", web = "1F4356",
		glow = "2FA8F0", light = "A6E6FF", lamp = "FFC45E", core = "FFF0C4", iron = "3E3A36", rust = "6E4A34", void = "06090D", throat = "0E3A66",
	})
	s:grain({ skin = "hide", back = "hide", belly = "hide", bone = "limestone", tooth = "limestone", old = "limestone", fin = "weave", web = "weave", iron = "rust", rust = "rust" })
	s.info.side = 0.8
	local GLOWS: any = { mat = "neon", shadow = false, line = false }
	local GLOWS2: any = { mat = "neon", shadow = false, line = false, d = 2 }

	s:bone("Body", "Root", { 0, 4.1, 0.4 })
	s:bone("Head", "Body", { 0, 0.1, -0.7 })
	s:bone("Jaw", "Head", { 0, -0.36, 0.34 })
	s:bone("Hips", "Body", { 0, 0.02, 1.35 })

	-- ───── the skull that is mostly mouth ─────
	s:ball("Head", { 2.8, 1.7, 2.9 }, { 0, 0.42, -0.5 }, "skin")
	s:ball("Head", { 2.3, 1.0, 2.2 }, { 0, 0.94, -0.62 }, "back", { rot = { -10, 0, 0 } })
	s:ball("Head", { 2.2, 1.1, 2.0 }, { 0, -0.12, -0.5 }, "void")
	s:ball("Head", { 1.2, 0.9, 0.5 }, { 0, -0.28, 0.36 }, "throat", GLOWS)
	-- the upper lip, and the teeth that never fit
	local lip = {}
	for i = 0, 6 do
		local a = math.rad(-96 + 32 * i)
		lip[i + 1] = { math.sin(a) * 1.32, -0.12 + 0.12 * math.cos(a), -0.55 - math.cos(a) * 1.42, 0.5 }
	end
	s:curve("Head", lip, 5, "skin", { long = 1.35 })
	for i = -4, 4 do
		local a = math.rad(i * 21)
		local long = 0.75 + 0.75 * Ease.rand(i * 3.7 + 9) + (if math.abs(i) == 2 then 0.55 else 0)
		local x, z = math.sin(a) * 1.26, -0.6 - math.cos(a) * 1.42
		Grim.thorn(s, "Head", { x, -0.02, z }, { x * 1.06, -0.1 - long, z - 0.14 * math.cos(a) }, 0.17, "tooth", { d = if i % 2 == 0 then 1 else 2 })
	end
	s:mirror(function(side)
		-- small blind eyes that see you anyway
		s:ball("Head", { 0.42, 0.42, 0.46 }, { side * 1.12, 0.72, -1.36 }, "void")
		s:ball("Head", { 0.24, 0.24, 0.3 }, { side * 1.2, 0.74, -1.5 }, "light", GLOWS)
		-- spines swept back from the brow
		Grim.thorn(s, "Head", { side * 0.95, 1.0, -1.2 }, { side * 1.5, 1.6, 0.5 }, 0.3, "bone", nil, 0.6)
		Grim.thorn(s, "Head", { side * 1.22, 0.66, -0.7 }, { side * 2.02, 1.0, 0.7 }, 0.28, "bone", nil, 0.6)
		Grim.thorn(s, "Head", { side * 1.3, 0.24, -0.3 }, { side * 2.0, 0.28, 0.9 }, 0.24, "old", { d = 2 }, 0.6)
		-- scars that glow
		s:ball("Head", { 0.1, 0.08, 1.0 }, { side * 1.36, 0.42, -0.6 }, "glow", { mat = "neon", shadow = false, line = false, rot = { 16, side * 8, 0 }, d = 2 })
	end)
	-- ───── the lower jaw: a boat with needles ─────
	s:curve("Jaw", { { -1.2, 0.06, 0.1, 0.62 }, { -1.36, -0.2, -1.0, 0.7 }, { -1.0, -0.36, -2.2, 0.66 }, { 0, -0.36, -2.82, 0.62 }, { 1.0, -0.36, -2.2, 0.66 }, { 1.36, -0.2, -1.0, 0.7 }, { 1.2, 0.06, 0.1, 0.62 } }, 8, "belly", { long = 1.45 })
	s:ball("Jaw", { 2.3, 0.44, 2.6 }, { 0, -0.52, -1.2 }, "back")
	s:ball("Jaw", { 1.9, 0.2, 2.2 }, { 0, -0.3, -1.2 }, "void")
	for i = -4, 4 do
		local a = math.rad(i * 21)
		local long = 0.85 + 0.8 * Ease.rand(i * 5.3 + 4) + (if math.abs(i) == 1 then 0.75 elseif math.abs(i) == 3 then 0.35 else 0)
		local x, z = math.sin(a) * 1.3, -1.12 - math.cos(a) * 1.62
		Grim.thorn(s, "Jaw", { x, -0.26, z }, { x * 1.12, -0.2 + long, z - 0.22 * math.cos(a) }, 0.18, "tooth", { d = if i % 2 == 0 then 2 else 1 })
	end
	local beard = {}
	for i, x in { 0, -0.6, 0.6 } do
		beard[i] = s:bone(`Beard{i}`, "Jaw", { x, -0.6, -2.0 + math.abs(x) * 0.8 })
		Grim.thorn(s, beard[i], { 0, 0.1, 0 }, { x * 0.3, -1.5 + math.abs(x) * 0.6, 0.36 }, 0.14, "fin", { d = 2 })
		s:ball(beard[i], { 0.18, 0.24, 0.18 }, { x * 0.3, -1.5 + math.abs(x) * 0.6, 0.36 }, "glow", GLOWS2)
	end
	s:sway(beard, { stiff = 60, damp = 5, lift = 40, wind = 10 })

	-- ───── the lamp ─────
	s:bone("Rod1", "Head", { 0, 1.28, -0.5 })
	s:curve("Rod1", { { 0, -0.2, 0.2, 0.4 }, { 0, 0.7, -0.1, 0.27 }, { 0, 1.3, -0.62, 0.2 } }, 2, "old", { long = 1.6 })
	s:bone("Rod2", "Rod1", { 0, 1.3, -0.62 })
	s:curve("Rod2", { { 0, 0, 0, 0.2 }, { 0, 0.36, -0.75, 0.16 }, { 0, 0.2, -1.6, 0.12 } }, 2, "old", { long = 1.6 })
	s:bone("Rod3", "Rod2", { 0, 0.2, -1.6 })
	s:box("Rod3", { 0.07, 0.42, 0.18 }, { 0, -0.18, 0 }, "iron")
	s:box("Rod3", { 0.18, 0.42, 0.07 }, { 0, -0.5, 0 }, "iron", { d = 2 })
	s:bone("Lamp", "Rod3", { 0, -0.68, 0 })
	s:stack("Lamp", { { 0.66, 0.1 }, { 0.5, 0.12 }, { 0.26, 0.14 } }, { 0, -0.14, 0 }, "iron")
	s:cyl("Lamp", 0.72, 0.12, { 0, -0.98, 0 }, "iron")
	s:ball("Lamp", { 0.44, 0.66, 0.44 }, { 0, -0.54, 0 }, "lamp", GLOWS)
	s:ball("Lamp", { 0.24, 0.4, 0.5 }, { 0, -0.56, 0 }, "core", GLOWS2)
	for i = 0, 3 do
		local a = i * math.pi / 2 + math.pi / 4
		s:box("Lamp", { 0.07, 0.78, 0.07 }, { math.sin(a) * 0.32, -0.54, math.cos(a) * 0.32 }, "rust", { d = if i % 2 == 0 then 1 else 2 })
	end
	s:sway({ "Rod3", "Lamp" }, { stiff = 46, damp = 3, lift = 34, wind = 9 })

	-- ───── trunk, gills, a sail in rags ─────
	s:ball("Body", { 2.5, 2.4, 2.9 }, { 0, 0.02, 0.2 }, "skin")
	s:ball("Body", { 2.0, 1.4, 2.6 }, { 0, -0.62, 0.1 }, "belly")
	s:mirror(function(side)
		for i = 0, 2 do
			s:ball("Body", { 0.16, 1.3 - 0.16 * i, 0.2 }, { side * (1.2 - 0.04 * i), -0.04, -0.12 + 0.42 * i }, "glow", { mat = "neon", shadow = false, line = false, rot = { -14, 0, side * 5 }, d = if i < 2 then 1 else 2 })
			Grim.blade(s, "Body", { side * (1.16 - 0.04 * i), 0.62, -0.22 + 0.42 * i }, { side * (1.5 - 0.04 * i), -0.7, 0.16 + 0.42 * i }, 0.5, 0.1, "back", { d = if i == 1 then 2 else 1 }, { side, 0, 0.4 })
		end
	end)
	local top = { { 1.12, -0.7, 1.5 }, { 1.2, -0.16, 2.1 }, { 1.18, 0.4, 1.9 }, { 1.06, 0.96, 1.5 }, { 0.9, 1.5, 1.0 } }
	for i, p in top do
		local y, z, long = p[1] :: number, p[2] :: number, p[3] :: number
		Grim.thorn(s, "Body", { 0, y - 0.2, z }, { 0, y + long * 0.86, z + long * 0.6 }, 0.17, "bone", { d = if i % 2 == 0 then 1 else 2 })
		local n = top[i + 1]
		if n then
			local y2, z2, long2 = n[1] :: number, n[2] :: number, n[3] :: number
			local a, b = Vector3.new(0, y + long * 0.8, z + long * 0.56), Vector3.new(0, y2 + long2 * 0.8, z2 + long2 * 0.56)
			local cut = (a + b) * 0.5 * 0.5 + Vector3.new(0, (y + y2) / 2, (z + z2) / 2) * 0.5
			s:tri("Body", { 0, y - 0.1, z }, { a.X, a.Y, a.Z }, { cut.X, cut.Y, cut.Z }, 0.06, "fin")
			s:tri("Body", { 0, y - 0.1, z }, { cut.X, cut.Y, cut.Z }, { 0, y2 - 0.1, z2 }, 0.06, "web")
			s:tri("Body", { 0, y2 - 0.1, z2 }, { cut.X, cut.Y, cut.Z }, { b.X, b.Y, b.Z }, 0.06, "fin", { d = 2 })
		end
	end
	-- fins like torn sails: they fold like wings
	local both = {} :: { Grim.Wings }
	s:mirror(function(side, L)
		both[if side < 0 then 1 else 2] = Grim.wing(s, "Body", side, L, {
			root = { 1.0, -0.36, 0.5 }, sweep = 34, tilt = -24, thick = 0.24, bone = "skin", quill = "old", skin = "fin", web = "web", scallop = 0.66,
			arm = { 104, 0.7 }, fore = { 96, 0.6 }, fingers = { { 70, 2.3 }, { 100, 2.7 }, { 130, 2.2 }, { 160, 1.4 } }, shut = { 150, 160, 168, 172, 176, 180 },
		})
	end)
	-- ───── an eel's tail ─────
	s:ball("Hips", { 1.7, 1.8, 2.0 }, { 0, 0, 0.3 }, "skin")
	local parent, at = "Hips", { 0, 0.02, 1.0 }
	for i = 1, 5 do
		local name = `Tail{i}`
		s:bone(name, parent, at)
		local fat = 1.36 - 0.22 * i
		s:curve(name, { { 0, 0, -0.1, fat }, { 0, 0.02, 1.05, fat * 0.76 } }, 1, if i % 2 == 0 then "back" else "skin", { long = 1.1 })
		s:ball(name, { 0.1, fat * 1.02, 0.14 }, { 0, 0, 0.12 }, "glow", { mat = "neon", shadow = false, line = false, d = 2 })
		local up = 0.95 - 0.1 * i
		s:tri(name, { 0, fat * 0.4, -0.1 }, { 0, fat * 0.4 + up, 0.72 }, { 0, fat * 0.36, 1.0 }, 0.06, if i % 2 == 0 then "fin" else "web")
		if i > 1 then
			s:tri(name, { 0, -fat * 0.4, 0 }, { 0, -fat * 0.4 - up * 0.8, 0.8 }, { 0, -fat * 0.34, 1.0 }, 0.06, "web", { d = 2 })
		end
		parent, at = name, { 0, 0.02, 1.02 }
	end
	s:bone("Fluke", parent, at)
	for i, one in { { 1.9, 1.5 }, { 0.7, 2.1 }, { -0.6, 1.9 }, { -1.7, 1.3 } } do
		Grim.thorn(s, "Fluke", { 0, 0, -0.1 }, { 0, one[1], one[2] }, 0.14, "old", { d = if i % 2 == 0 then 2 else 1 })
	end
	s:tri("Fluke", { 0, 0, 0 }, { 0, 1.8, 1.42 }, { 0, 0.5, 1.1 }, 0.06, "fin")
	s:tri("Fluke", { 0, 0, 0 }, { 0, 0.5, 1.1 }, { 0, 0.66, 2.0 }, 0.06, "web")
	s:tri("Fluke", { 0, 0, 0 }, { 0, -0.56, 1.8 }, { 0, -0.5, 1.0 }, 0.06, "web")
	s:tri("Fluke", { 0, 0, 0 }, { 0, -0.5, 1.0 }, { 0, -1.6, 1.24 }, 0.06, "fin")

	s:socket("Mouth", "Head", { 0, -0.5, -2.1 })
	s:socket("Lamp", "Lamp", { 0, -0.54, 0 })
	s:socket("ClawL", "ForeL", { -0.6, 0, 0 })
	s:socket("ClawR", "ForeR", { 0.6, 0, 0 })
	s:socket("Crown", "Head", { 0, 1.5, 0 })
	s:trail("Fluke", { 0, 1.7, 1.3 }, { 0, -1.5, 1.2 }, "glow")

	-- ───── how it moves: it hangs in the air as if the air were eight hundred fathoms deep ─────
	local function swim(waves: { any }, much: number, period: number): { any }
		table.insert(waves, { "Hips", "ry", much * 0.5, period, 0.04 })
		for i = 1, 5 do
			table.insert(waves, { `Tail{i}`, "ry", much * (0.7 + 0.12 * i), period, -0.1 * i })
		end
		table.insert(waves, { "Fluke", "ry", much * 1.6, period, -0.62 })
		return waves
	end
	local L0 = 6.4
	s:clip("idle", {
		length = L0, loop = true,
		waves = Grim.flap(swim({ { "Body", "y", 0.24, 3.2 }, { "Body", "rz", 3, 6.4 }, { "Body", "rx", 2.4, 3.2, 0.2 }, { "Jaw", "rx", 4, 3.2, 0.3 }, { "Rod1", "ry", 7, 3.2 }, { "Rod1", "rx", 3, 1.6 } }, 9, 3.2), both, 10, 3.2),
		keys = Grim.wings({
			Body = { { 0, 0, 0, 0 }, { 1.7, 0, 9, 0, x = 0.2 }, { 3.2, 0, 0, 0 }, { 4.0, 5, -6, 0, y = -0.2, z = 0.2 }, { 4.75, 3, -4, 0, y = -0.2, z = 0.25 }, { 4.95, -5, -2, 0, z = -0.35, e = "in" }, { L0, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 3.6, 0, 0, 0 }, { 4.7, 12, 0, 0 }, { 4.95, -2, 0, 0, e = "in" }, { L0, 0, 0, 0 } },
			-- opens until you can see all of it, waits, and lets the teeth fall shut
			Jaw = { { 0, -16, 0, 0 }, { 3.6, -16, 0, 0 }, { 4.5, -44, 0, 0, e = "smooth" }, { 4.8, -46, 0, 0 }, { 4.95, -3, 0, 0, e = "in" }, { 5.4, -8, 0, 0 }, { L0, -16, 0, 0 } },
		}, both, { { 0, 0.8 }, { L0, 0.8 } }),
		faces = { { 0, "angry" } }, cues = { { 3.7, "growl" }, { 4.95, "snap" } },
	})
	s:clip("walk", {
		length = 0.9, loop = true,
		waves = Grim.flap(swim({ { "Body", "y", 0.14, 0.9 }, { "Body", "ry", 5, 0.9 }, { "Body", "rz", 5, 0.9, 0.2 }, { "Head", "ry", -4, 0.9 }, { "Jaw", "rx", 3, 0.45 } }, 17, 0.9), both, 16, 0.9),
		keys = Grim.wings({ Body = { { 0, -7, 0, 0 } }, Jaw = { { 0, -22, 0, 0 } }, Head = { { 0, 5, 0, 0 } } }, both, { { 0, 0.6 }, { 0.9, 0.6 } }),
		faces = { { 0, "angry" } }, cues = { { 0.05, "swim" } },
	})
	-- Deep Bite: the lamp goes down, and by then it is too late
	s:clip("attack", {
		length = 1.1, hit = 0.5, fade = 0.05,
		waves = swim({}, 10, 0.5),
		keys = Grim.wings({
			Body = { { 0, 0, 0, 0 }, { 0.3, 15, 0, 0, y = 0.3, z = 0.9, e = "out" }, { 0.38, 13, 0, 0, y = 0.25, z = 0.9 }, { 0.5, -13, 0, 0, y = -0.5, z = -1.4, e = "in" }, { 0.62, -8, 0, 12, y = -0.4, z = -1.2 }, { 0.74, -6, 0, -10, y = -0.3, z = -1.0 }, { 1.1, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.36, 30, 0, 0, e = "out" }, { 0.5, -8, 0, 0, e = "in" }, { 0.62, -4, 14, 0 }, { 0.74, -4, -14, 0 }, { 1.1, 0, 0, 0 } },
			Jaw = { { 0, -16, 0, 0 }, { 0.36, -64, 0, 0, e = "out" }, { 0.43, -66, 0, 0 }, { 0.5, 5, 0, 0, e = "in" }, { 0.8, 2, 0, 0 }, { 1.1, -16, 0, 0 } },
			Rod1 = { { 0, 0, 0, 0 }, { 0.36, -34, 0, 0 }, { 0.5, 46, 0, 0, e = "in" }, { 1.1, 0, 0, 0 } },
		}, both, { { 0, 0.8 }, { 0.32, 1, 10, 24, e = "out" }, { 0.5, 0.1, 0, 20, e = "in" }, { 1.1, 0.8 } }),
		faces = { { 0, "angry" } }, cues = { { 0.24, "growl" }, { 0.5, "bite" } },
	})
	-- Undertow: it turns around itself until the air turns with it, then it breathes in
	s:clip("special", {
		length = 2.0, hit = 1.0, fade = 0.06,
		waves = swim({}, 14, 0.4),
		keys = Grim.wings({
			Body = { { 0, 0, 0, 0 }, { 0.14, 0, -24, 0, e = "out" }, { 0.62, 6, 360, 0, y = 0.8, e = "smooth" }, { 0.9, 16, 360, 0, y = 0.9, z = 0.5 }, { 1.0, -8, 360, 0, y = 0.1, z = -0.6, e = "in" }, { 1.3, -4, 360, 0, y = 0.1, z = -0.4 }, { 2.0, 0, 360, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.7, 20, 0, 0 }, { 0.92, 30, 0, 0 }, { 1.0, -6, 0, 0, e = "in" }, { 2.0, 0, 0, 0 } },
			Jaw = { { 0, -16, 0, 0 }, { 0.55, -30, 0, 0 }, { 0.75, -64, 0, 0, e = "out" }, { 0.92, -68, 0, 0 }, { 1.0, 5, 0, 0, e = "in" }, { 1.4, 0, 0, 0 }, { 2.0, -16, 0, 0 } },
			Rod1 = { { 0, 0, 0, 0 }, { 0.6, 0, 40, 0 }, { 0.92, -20, 0, 0 }, { 1.0, 40, 0, 0, e = "in" }, { 2.0, 0, 0, 0 } },
		}, both, { { 0, 0.8 }, { 0.3, 0.2, e = "out" }, { 0.72, 1, 20, 0, e = "out" }, { 1.0, 0.2, 0, 20, e = "in" }, { 2.0, 0.8 } }),
		faces = { { 0, "angry" } }, cues = { { 0.1, "swim" }, { 0.7, "growl" }, { 1.0, "bite" } },
	})
	-- What the Lamp Was For: it hangs the lamp out, goes under, and comes up with everything it has
	s:clip("ultimate", {
		length = 3.2, hit = 1.8, fade = 0.05,
		waves = swim({ { "Jaw", "rx", 1.4, 0.14 } }, 12, 0.7),
		keys = Grim.wings({
			Body = { { 0, 2, 0, 0 }, { 0.55, 4, 0, 0, y = 0.1, z = -0.4 }, { 1.2, 88, 0, 0 }, { 1.8, 88, 0, 0 }, { 2.05, 84, 40, 0 }, { 2.32, -34, 60, 0, e = "smooth" }, { 2.6, -46, 60, 0 }, { 3.2, -40, 60, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.55, 8, 0, 0 }, { 1.3, 26, 0, 0 }, { 1.68, 28, 0, 0 }, { 1.8, -6, 0, 0, e = "in" }, { 2.2, 0, 0, 0 }, { 3.2, 0, 0, 0 } },
			Jaw = { { 0, -14, 0, 0 }, { 0.5, -30, 0, 0 }, { 1.3, -66, 0, 0 }, { 1.68, -70, 0, 0 }, { 1.8, 6, 0, 0, e = "in" }, { 2.2, 2, 0, 0 }, { 2.4, -30, 0, 0 }, { 3.2, -20, 0, 0 } },
			Rod1 = { { 0, 0, 0, 0 }, { 0.5, -10, 0, 0 }, { 1.3, 60, 0, 0 }, { 3.2, 50, 0, 0 } },
		}, both, { { 0, 0.8 }, { 1.2, 0.05 }, { 1.7, 0.05 }, { 2.0, 1, 20, 0, e = "out" }, { 2.4, 0.6, 30, 0 }, { 3.2, 0.7 } }),
		faces = { { 0, "angry" } }, cues = { { 0.1, "growl" }, { 1.8, "bite" }, { 2.35, "splash" } },
	})
	-- first there is only a lamp, a little above the floor
	s:clip("appear", {
		length = 1.9, fade = 0,
		waves = swim({}, 12, 0.8),
		keys = Grim.wings({
			Body = { { 0, 58, 0, 0, y = -7.4, z = 1.6 }, { 0.5, 58, 0, 0, y = -5.6, z = 1.6, e = "out" }, { 0.8, 56, 0, 0, y = -5.5, z = 1.6 }, { 1.2, 34, 0, 0, y = 1.4, e = "out" }, { 1.5, -6, 0, 0, y = 0.2 }, { 1.9, 0, 0, 0 } },
			Jaw = { { 0, -10, 0, 0 }, { 0.8, -10, 0, 0 }, { 1.15, -58, 0, 0, e = "out" }, { 1.44, 4, 0, 0, e = "in" }, { 1.9, -16, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 1.15, 24, 0, 0 }, { 1.44, -4, 0, 0, e = "in" }, { 1.9, 0, 0, 0 } },
		}, both, { { 0, 0 }, { 0.8, 0 }, { 1.3, 1, 10, 0, e = "out" }, { 1.9, 0.8 } }),
		faces = { { 0, "angry" } }, cues = { { 0.1, "chime" }, { 0.85, "splash" }, { 1.44, "snap" } },
	})
	s:clip("hurt", {
		length = 0.46, fade = 0.04,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.08, 14, 16, 12, y = 0.3, z = 0.7, e = "out" }, { 0.46, 0, 0, 0 } }, Head = { { 0, 0, 0, 0 }, { 0.09, 10, 18, 0, e = "out" }, { 0.46, 0, 0, 0 } },
			Jaw = { { 0, -16, 0, 0 }, { 0.08, -50, 0, 0, e = "out" }, { 0.46, -16, 0, 0 } }, Rod1 = { { 0, 0, 0, 0 }, { 0.1, 24, 20, 0, e = "out" }, { 0.46, 0, 0, 0 } },
		},
		faces = { { 0, "hurt" } },
	})
	-- it rolls over, sinks, and the lamp goes out last
	s:clip("fall", {
		length = 1.8, hold = true, fade = 0.06,
		keys = Grim.wings({
			Body = { { 0, 0, 0, 0 }, { 0.14, 16, 0, 0, y = 0.4, e = "out" }, { 0.6, -14, 14, 60, y = -0.6 }, { 1.1, -8, 22, 118, y = -2.7, e = "in" }, { 1.24, -6, 22, 112, y = -2.5 }, { 1.4, -7, 22, 116, y = -2.7 }, { 1.8, -7, 22, 116, y = -2.7 } },
			Jaw = { { 0, -16, 0, 0 }, { 0.14, -56, 0, 0, e = "out" }, { 1.1, -34, 0, 0 }, { 1.8, -30, 0, 0 } },
			Tail2 = { { 0, 0, 0, 0 }, { 1.2, 0, 34, 0 }, { 1.8, 0, 34, 0 } }, Tail4 = { { 0, 0, 0, 0 }, { 1.2, 0, 30, 0 }, { 1.8, 0, 30, 0 } }, Rod1 = { { 0, 0, 0, 0 }, { 1.2, 30, 0, 0 }, { 1.8, 34, 0, 0 } },
		}, both, { { 0, 0.8 }, { 0.2, 1, 20, 0, e = "out" }, { 1.2, 0.3 }, { 1.8, 0.24 } }),
		faces = { { 0, "hurt" }, { 1.2, "blink" } }, cues = { { 1.1, "thud" } },
	})
	-- swims one slow loop around nothing
	s:clip("happy", {
		length = 2.6, loop = true,
		waves = Grim.flap(swim({ { "Jaw", "rx", 6, 0.65 } }, 15, 0.87), both, 14, 0.87),
		keys = Grim.wings({ Body = { { 0, 0, 0, 0 }, { 0.9, 20, 120, -14, y = 0.9 }, { 1.7, -12, 240, -14, y = 0.7 }, { 2.6, 0, 360, 0, y = 0 } }, Jaw = { { 0, -20, 0, 0 } } }, both, { { 0, 0.9 }, { 2.6, 0.9 } }),
		faces = { { 0, "angry" } }, cues = { { 0.3, "swim" } },
	})

	-- ───── aura: deep water that came along with it ─────
	s:aura(function(d, t, c)
		local low = c.clip("fall")
		local power = c.power * (1 - (if low then Ease.at(low, 1, 1.7) else 0))
		if power < 0.03 then
			return
		end
		local rage = math.max(Grim.when(c, "special", 0.2, 0.7, 1.1, 1.8), Grim.when(c, "attack", 0.1, 0.35, 0.6, 1.0))
		local mid = c.bone("Body").Position
		-- bubbles that rise around it
		for i = 1, if d.low then 5 else 12 do
			local x = (t * 0.26 + i * 0.137) % 1
			local a = i * 2.4 + t * 0.3
			local r = 1.9 + 0.7 * math.sin(i * 1.9)
			local size = (0.12 + 0.2 * Ease.rand(i * 3.3)) * Ease.bump(math.min(1, 0.1 + x))
			d:ball(mid + Vector3.new(math.cos(a) * r, -2.6 + 5.6 * x, math.sin(a) * r), size, if i % 3 == 0 then PALE else GLOW, 0.75 * power)
		end
		-- slow rings under its belly: the surface it swims on
		local floor = c.root * CFrame.new(0, 0.08, 0)
		for i = 0, 1 do
			local x = (t * 0.34 + i / 2) % 1
			d:ring(floor, 1 + 2.8 * x, 0.2 * (1 - x) + 0.03, GLOW, 0.8 * (1 - x) * power)
		end
		d:light(mid + Vector3.new(0, -1.6, 0), DEEP, 11, (0.8 + 0.2 * math.sin(t * 1.3)) * power)
		-- the lamp breathes. When it bites, the lamp goes out
		local lamp = c.socket("Lamp").Position
		local on = (0.82 + 0.12 * math.sin(t * 2.1) + 0.06 * math.sin(t * 17)) * power * (1 - 0.85 * rage)
		for k = 0, 2 do
			d:ball(lamp, 0.8 + 0.7 * k + 0.1 * math.sin(t * 3 + k), LAMP, (0.26 - 0.075 * k) * on)
		end
		d:light(lamp, LAMP, 15, 2.1 * on)
	end)
	s:aura(function(d, t, c)
		local now = c.clip("appear")
		if now and now > 0.7 and now < 1.5 then
			local x = Ease.at(now, 0.75, 1.45)
			for i = 1, if d.low then 6 else 14 do
				local a = i / 14 * 6.283
				local go = Vector3.new(math.cos(a), 0, math.sin(a)) * (1.2 + 3.4 * x)
				d:ball(c.root.Position + go + Vector3.new(0, 0.2 + 13 * x * (1 - x) * (0.7 + 0.5 * Ease.rand(i)), 0), 0.5 * (1 - x) + 0.1, if i % 2 == 0 then PALE else GLOW, 0.9)
			end
			d:ring(c.root * CFrame.new(0, 0.1, 0), 1 + 5 * x, 0.6 * (1 - x), PALE, 1 - x)
		end
	end)
end
