--!strict
-- Hollow Stag, rank A: hunters shot it on the last night of autumn. The winter moved into it, because it was empty.
-- Habit: it stands without breathing. Every few minutes one breath comes out of the ribs, and the floor turns white.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Grim = require(script.Parent.Shared.Grim)
local Ease = Kit.Ease

local ICE, GLOW, PALE, DEEP = Color3.fromHex("9FE8FF"), Color3.fromHex("6FD0FF"), Color3.fromHex("F2FDFF"), Color3.fromHex("3C7FB8")

return function(s: Kit.Builder)
	s:palette({
		hide = "2F3036", dark = "26272D", fur = "3A3B43", bone = "D9D6CB", old = "A8A498", horn = "C9C2B0", bark = "8D8778", hoof = "3E4048",
		ghost = "3FA9E8", light = "9FE8FF", hot = "F2FDFF", ice = "8FD4F2", void = "07090D", rag = "2A2A33", hem = "4A5364", shaft = "5C4A3C",
	})
	s:grain({ hide = "hide", dark = "hide", fur = "hide", bone = "limestone", old = "limestone", horn = "limestone", bark = "bark", hoof = "slate", rag = "weave", shaft = "bark" })
	s.info.side = 0.7
	local GLOWS: any = { mat = "neon", shadow = false, line = false }
	local GLOWS2: any = { mat = "neon", shadow = false, line = false, d = 2 }

	s:bone("Body", "Root", { 0, 4.05, 0.2 })
	s:bone("Chest", "Body", { 0, 0.1, -1.0 })
	s:bone("Hips", "Body", { 0, 0.0, 1.25 })
	s:bone("Neck", "Chest", { 0, 0.42, -0.62 })
	s:bone("Neck2", "Neck", { 0, 1.02, -0.62 })
	s:bone("Head", "Neck2", { 0, 0.92, -0.46 })
	s:bone("Jaw", "Head", { 0, -0.2, -0.3 })

	-- ───── open ribs, and a light that lives in them ─────
	s:ball("Body", { 0.66, 0.9, 1.5 }, { 0, -0.02, -0.4 }, "ghost", GLOWS)
	s:ball("Body", { 0.38, 0.56, 0.9 }, { 0, 0.02, -0.4 }, "hot", GLOWS2)
	s:curve("Body", { { 0, 0.72, -1.4, 0.56 }, { 0, 0.82, -0.4, 0.5 }, { 0, 0.72, 0.6, 0.52 }, { 0, 0.62, 1.4, 0.6 } }, 5, "dark", { long = 1.4 })
	for i = 0, 5 do
		s:ball("Body", { 0.22, 0.34, 0.24 }, { 0, 1.06 - 0.03 * i, -1.1 + 0.44 * i }, "bone", { d = if i % 2 == 0 then 1 else 2 })
	end
	s:mirror(function(side)
		for i = 0, 4 do
			local z = -1.0 + 0.42 * i
			local w = 0.86 - 0.05 * i
			s:curve("Body", { { side * 0.12, 0.74, z, 0.2 }, { side * w, 0.42, z + 0.04, 0.19 }, { side * (w * 0.98), -0.28, z - 0.08, 0.17 }, { side * 0.34, -0.82 + 0.05 * i, z - 0.2, 0.1 } }, 3, "bone", { long = 1.5, d = if i % 2 == 0 then 1 else 2 })
		end
		-- the arrows are still in it
		local a, b = if side > 0 then { 1.7, 1.5, 0.1 } else { -1.5, 1.0, -0.7 }, if side > 0 then { 0.4, 0.2, -0.3 } else { -0.3, 0.1, -0.5 }
		Grim.thorn(s, "Body", b :: any, a :: any, 0.1, "shaft")
		Grim.blade(s, "Body", { (a :: any)[1] * 1.12, (a :: any)[2] * 1.1, (a :: any)[3] + 0.05 }, { (a :: any)[1] * 0.84, (a :: any)[2] * 0.84, (a :: any)[3] - 0.05 }, 0.32, 0.05, "hem", { d = 2 })
	end)
	-- shoulders and hips: black hide pulled over bone
	s:ball("Chest", { 1.5, 1.9, 1.3 }, { 0, 0.1, -0.1 }, "hide")
	s:ball("Hips", { 1.36, 1.6, 1.6 }, { 0, 0.02, 0.16 }, "hide")
	s:mirror(function(side)
		Grim.thorn(s, "Chest", { side * 0.42, 0.8, 0.1 }, { side * 0.76, -0.5, -0.36 }, 0.52, "bone", nil, 0.4, { side, 0, 0 })
		Grim.thorn(s, "Hips", { side * 0.26, 0.7, -0.3 }, { side * 0.74, -0.1, 0.4 }, 0.46, "bone", nil, 0.4, { side, 0, 0 })
	end)
	-- ───── neck: a mane of frozen hair ─────
	s:curve("Neck", { { 0, -0.36, 0.3, 1.2 }, { 0, 0.4, -0.2, 0.92 }, { 0, 1.02, -0.62, 0.78 } }, 2, "hide", { long = 1.6 })
	s:curve("Neck2", { { 0, 0, 0, 0.74 }, { 0, 0.5, -0.3, 0.62 }, { 0, 0.92, -0.42, 0.54 } }, 2, "dark", { long = 1.6 })
	for i, one in { { "Neck", 0.1, -0.34, 1.2, 0.6 }, { "Neck", 0.5, -0.62, 1.5, 0.52 }, { "Neck2", 0.2, -0.34, 1.35, 0.44 } } do
		local bone, y, z, long, w = one[1] :: string, one[2] :: number, one[3] :: number, one[4] :: number, one[5] :: number
		Grim.thorn(s, bone, { 0, y, z }, { 0, y - long, z - 0.34 }, w, "fur", nil, 0.5, { 0, 0, -1 })
		for _, side in { 1, -1 } do
			Grim.thorn(s, bone, { side * 0.26, y + 0.1, z + 0.1 }, { side * 0.44, y - long * 0.74, z - 0.1 }, w * 0.74, if i == 2 then "ice" else "fur", { d = if i == 2 then 1 else 2 }, 0.5, { side * 0.5, 0, -1 })
		end
	end
	for i = 0, 3 do
		Grim.blade(s, if i < 2 then "Neck" else "Neck2", { 0, 0.3 + 0.44 * (i % 2), 0.24 - 0.3 * (i % 2) }, { 0, 0.86 + 0.5 * (i % 2), 1.0 - 0.26 * (i % 2) }, 0.44, 0.1, "ice", { d = if i % 2 == 0 then 1 else 2 }, { 1, 0, 0 })
	end

	-- ───── the skull ─────
	s:ball("Head", { 0.74, 0.7, 0.9 }, { 0, 0.02, -0.1 }, "bone")
	s:ball("Head", { 0.48, 0.44, 1.4 }, { 0, -0.12, -0.86 }, "bone", { rot = { -14, 0, 0 } })
	s:ball("Head", { 0.3, 0.2, 0.5 }, { 0, -0.24, -1.46 }, "old", { rot = { -14, 0, 0 } })
	s:ball("Head", { 0.18, 0.24, 0.34 }, { 0, -0.18, -1.4 }, "void", { d = 2 })
	s:mirror(function(side)
		s:ball("Head", { 0.24, 0.32, 0.4 }, { side * 0.3, 0.06, -0.38 }, "void", { rot = { 0, side * -14, 0 } })
		s:ball("Head", { 0.12, 0.13, 0.18 }, { side * 0.36, 0.06, -0.42 }, "hot", GLOWS)
		s:ball("Head", { 0.05, 0.05, 0.44 }, { side * 0.44, 0.16, -0.16 }, "light", { mat = "neon", shadow = false, line = false, rot = { 24, side * 10, 0 } })
		Grim.thorn(s, "Head", { side * 0.3, 0.12, 0.1 }, { side * 0.98, 0.16, 0.42 }, 0.24, "fur", { d = 2 }, 0.5, { 0, 1, 0 })
		-- teeth it did not have when it was alive
		for i = 0, 2 do
			Grim.thorn(s, "Head", { side * 0.18, -0.26 - 0.04 * i, -0.66 - 0.28 * i }, { side * 0.2, -0.56 - 0.06 * i, -0.72 - 0.28 * i }, 0.1, "bone", { d = if i == 1 then 2 else 1 })
		end
	end)
	s:ball("Jaw", { 0.32, 0.2, 1.2 }, { 0, -0.16, -0.5 }, "old", { rot = { -12, 0, 0 } })
	Grim.thorn(s, "Jaw", { 0, -0.2, -0.7 }, { 0, -0.86, -0.6 }, 0.22, "ice", { d = 2 })

	-- ───── antlers: two bare trees in January ─────
	s:mirror(function(side, L)
		local crown = "Antler" .. L
		s:bone(crown, "Head", { side * 0.24, 0.32, 0.06 })
		local beam = { { 0, 0, 0, 0.32 }, { side * 0.62, 0.72, 0.42, 0.28 }, { side * 1.32, 1.56, 0.5, 0.25 }, { side * 1.62, 2.56, 0.2, 0.2 }, { side * 1.36, 3.5, -0.24, 0.09 } }
		s:curve(crown, beam, 7, { "bark", "horn", "horn", "horn", "horn", "bone", "bone" }, { long = 1.6 })
		local function twig(a: { number }, b: { number }, c: { number }?, d: number?)
			Grim.thorn(s, crown, { side * a[1], a[2], a[3] }, { side * b[1], b[2], b[3] }, 0.2, "horn", { d = d or 1 })
			if c then
				local m = { side * (a[1] * 0.45 + b[1] * 0.55), a[2] * 0.45 + b[2] * 0.55, a[3] * 0.45 + b[3] * 0.55 }
				Grim.thorn(s, crown, m, { side * c[1], c[2], c[3] }, 0.13, "bone", { d = 2 })
			end
		end
		twig({ 0.4, 0.5, 0.26 }, { 0.72, 1.0, -0.96 }, { 0.3, 1.36, -0.7 })
		twig({ 0.96, 1.12, 0.48 }, { 0.62, 2.36, -0.3 }, { 0.2, 2.1, 0.2 })
		twig({ 1.16, 1.36, 0.5 }, { 2.36, 2.0, 0.5 }, { 2.3, 1.36, 0.86 })
		twig({ 1.5, 2.1, 0.36 }, { 2.4, 3.1, 0.1 }, { 2.7, 2.5, 0.4 })
		twig({ 1.6, 2.66, 0.14 }, { 0.8, 3.56, 0.1 }, nil, 2)
		-- icicles
		for i, p in { { 0.72, 0.8, 0.4, 0.7 }, { 1.72, 1.62, 0.5, 1.0 }, { 2.16, 1.86, 0.5, 0.66 }, { 1.94, 2.52, 0.24, 0.8 } } do
			Grim.thorn(s, crown, { side * p[1], p[2], p[3] }, { side * p[1], p[2] - p[4], p[3] }, 0.15, "ice", { d = if i % 2 == 0 then 1 else 2, mat = "neon", shadow = false, line = false })
		end
		s:socket("Tip" .. L, crown, { side * 1.4, 3.3, -0.2 })
	end)

	-- ───── rags of its own hide ─────
	local rags = {}
	s:mirror(function(side, L)
		for i, one in { { -0.7, 0.62, 1.5, 0.62 }, { 0.1, 0.6, 1.9, 0.8 }, { 0.95, 0.6, 1.4, 0.7 } } do
			local name = `Rag{L}{i}`
			s:bone(name, "Body", { side * 0.42, one[2], one[1] })
			table.insert(rags, name)
			Grim.blade(s, name, { 0, 0.06, 0 }, { side * 0.5, -one[3], 0.24 }, one[4], 0.07, "rag", { d = if i == 2 then 1 else 2 }, { side, 0.3, 0 })
		end
	end)
	s:sway(rags, { stiff = 70, damp = 6, lift = 36, wind = 9 })
	s:bone("Tail", "Hips", { 0, 0.42, 0.92 })
	Grim.thorn(s, "Tail", { 0, 0.1, -0.1 }, { 0, 0.04, 1.3 }, 0.44, "fur", nil, 0.6) -- it stands out behind, a hanging one shows between the legs
	Grim.thorn(s, "Tail", { 0, 0.16, 0.0 }, { 0, 0.34, 1.16 }, 0.22, "ice", { d = 2 }, 0.6)
	s:sway({ "Tail" }, { stiff = 60, damp = 5, lift = 40, wind = 8 })

	-- ───── long legs that hardly touch the floor ─────
	local legs = {} :: { [string]: any }
	s:mirror(function(side, L)
		local f = "LegF" .. L
		s:bone(f, "Chest", { side * 0.5, -0.5, -0.12 })
		s:curve(f, { { 0, 0.4, 0, 0.7 }, { side * 0.06, -0.5, 0.1, 0.5 }, { side * 0.04, -1.5, 0.22, 0.32 } }, 2, "hide", { long = 1.7 })
		s:bone(f .. "b", f, { side * 0.04, -1.52, 0.22 })
		s:ball(f .. "b", { 0.34, 0.4, 0.36 }, { 0, 0, 0 }, "bone")
		s:curve(f .. "b", { { 0, 0, 0, 0.26 }, { 0, -1.0, -0.12, 0.2 }, { 0, -1.86, -0.16, 0.24 } }, 2, "bone", { long = 1.6 })
		Grim.thorn(s, f .. "b", { 0, -1.3, 0.04 }, { 0, -1.9, 0.42 }, 0.24, "fur", { d = 2 })
		s:wedge(f .. "b", { 0.36, 0.34, 0.56 }, { 0, -1.98, -0.26 }, "hoof")
		legs[f] = { low = f .. "b", foot = { 0, -2.13, -0.2 } }
		local h = "LegB" .. L
		s:bone(h, "Hips", { side * 0.46, -0.36, 0.24 })
		s:curve(h, { { 0, 0.42, -0.1, 0.92 }, { side * 0.08, -0.5, -0.2, 0.6 }, { side * 0.05, -1.36, -0.16, 0.36 } }, 2, "hide", { long = 1.7 })
		s:bone(h .. "b", h, { side * 0.05, -1.38, -0.16 })
		s:curve(h .. "b", { { 0, 0.02, 0, 0.36 }, { 0, -0.52, 0.42, 0.28 }, { 0, -1.3, 0.4, 0.2 }, { 0, -2.0, 0.24, 0.24 } }, 3, { "hide", "bone", "bone" }, { long = 1.6 })
		Grim.thorn(s, h .. "b", { 0, -0.44, 0.44 }, { 0, -0.1, 0.94 }, 0.22, "fur", { d = 2 })
		s:wedge(h .. "b", { 0.36, 0.34, 0.56 }, { 0, -2.14, 0.14 }, "hoof")
		legs[h] = { low = h .. "b", foot = { 0, -2.29, 0.2 } }
	end)

	s:socket("Mouth", "Head", { 0, -0.3, -1.5 })
	s:socket("Heart", "Body", { 0, 0, -0.4 })
	s:socket("ClawL", "LegFLb", { 0, -2.0, -0.2 })
	s:socket("ClawR", "LegFRb", { 0, -2.0, -0.2 })
	s:socket("Crown", "Head", { 0, 2.6, 0.2 })
	s:trail("AntlerL", { -1.4, 2.9, 0.0 }, { -1.36, 3.5, -0.24 }, "ghost")
	s:trail("AntlerR", { 1.4, 2.9, 0.0 }, { 1.36, 3.5, -0.24 }, "ghost")

	-- ───── how it moves ─────
	local clip = Grim.hunt(s, legs, { big = 1.5, low = 0, tail = 0, stride = 1.7, tall = 3.6, mane = {}, howl = 40 })
	-- Antler Lance: the head goes down, and it does not run, it is simply there
	clip("attack", {
		length = 1.1, hit = 0.5, fade = 0.05,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.28, 13, 0, 0, y = 0.5, z = 0.9, e = "out" }, { 0.36, 12, 0, 0, y = 0.5, z = 1.0 }, { 0.5, -12, 0, 0, y = -0.5, z = -1.3, e = "in" }, { 0.66, -9, 0, 0, y = -0.35, z = -1.1 }, { 1.1, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.3, 22, 0, 0, e = "out" }, { 0.5, -74, 0, 0, e = "in" }, { 0.62, -58, 0, 0, e = "out" }, { 0.72, -30, 0, 0 }, { 1.1, 0, 0, 0 } },
			Neck2 = { { 0, 0, 0, 0 }, { 0.3, 12, 0, 0 }, { 0.5, -34, 0, 0, e = "in" }, { 0.64, -4, 0, 0, e = "out" }, { 1.1, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.3, -20, 0, 0 }, { 0.5, 8, 0, 0, e = "in" }, { 0.64, 46, 0, 0, e = "back" }, { 0.8, 24, 0, 0 }, { 1.1, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.3, -24, 0, 0 }, { 0.5, 0, 0, 0 }, { 0.62, -28, 0, 0 }, { 1.1, 0, 0, 0 } },
		},
		faces = { { 0, "angry" } }, cues = { { 0.24, "whoosh" }, { 0.5, "antler" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.14, 0, 0, 0 }, { 0.34, 0, 0.7, -0.2, free = 1 }, { 0.5, 0, 0, -1.6, free = 0, e = "in" }, { 0.8, 0, 0, -1.6 }, { 0.95, 0, 0.3, -0.6 }, { 1.08, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0 }, { 0.2, 0, 0, 0 }, { 0.38, 0, 1.0, -0.4, free = 1 }, { 0.54, 0, 0, -1.3, free = 0, e = "in" }, { 0.84, 0, 0, -1.3 }, { 0.98, 0, 0.3, -0.5 }, { 1.1, 0, 0, 0 } },
		LegBL = { { 0, 0, 0, 0 }, { 0.4, 0, 0, 0 }, { 0.56, 0, 0, -0.6 }, { 0.9, 0, 0, -0.6 }, { 1.08, 0, 0, 0 } },
	})
	-- Ghost Herd: it rears, it calls, and everything that ever ran beside it runs again
	local function rear(hit: number, tall: number, stop: number): ({ [string]: any }, { [string]: { any } })
		return {
			Body = { { 0, 0, 0, 0 }, { hit - 0.62, -5, 0, 0, y = -0.5, z = 0.3, e = "out" }, { hit - 0.22, 44, 0, 0, y = tall, z = 1.1, e = "out" }, { hit - 0.1, 46, 0, 0, y = tall + 0.05, z = 1.1 }, { hit, -9, 0, 0, y = -0.5, z = -0.4, e = "in" }, { hit + 0.2, -6, 0, 0, y = -0.35, z = -0.3 }, { stop, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { hit - 0.6, -22, 0, 0 }, { hit - 0.2, 20, 0, 0, e = "out" }, { hit, -40, 0, 0, e = "in" }, { hit + 0.34, 12, 0, 0, e = "back" }, { stop, 0, 0, 0 } },
			Neck2 = { { 0, 0, 0, 0 }, { hit - 0.2, 14, 0, 0 }, { hit, -16, 0, 0, e = "in" }, { hit + 0.36, 12, 0, 0, e = "back" }, { stop, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { hit - 0.2, -30, 0, 0 }, { hit, 10, 0, 0, e = "in" }, { stop, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { hit - 0.4, -4, 0, 0 }, { hit - 0.2, -36, 0, 0, e = "out" }, { hit + 0.1, -30, 0, 0 }, { stop, 0, 0, 0 } },
		}, {
			LegFL = { { 0, 0, 0, 0 }, { hit - 0.56, 0, 0, 0 }, { hit - 0.28, 0, 1.2, -0.8, free = 1, e = "out" }, { hit - 0.1, 0, 1.6, -1.0, free = 1 }, { hit, 0, 0, -0.6, free = 0, e = "in" }, { stop - 0.24, 0, 0, -0.6 }, { stop - 0.12, 0, 0.3, -0.3 }, { stop, 0, 0, 0 } },
			LegFR = { { 0, 0, 0, 0 }, { hit - 0.54, 0, 0, 0 }, { hit - 0.26, 0, 0.9, -0.5, free = 1, e = "out" }, { hit - 0.1, 0, 1.2, -0.7, free = 1 }, { hit + 0.02, 0, 0, -0.6, free = 0, e = "in" }, { stop - 0.2, 0, 0, -0.6 }, { stop - 0.08, 0, 0.3, -0.3 }, { stop, 0, 0, 0 } },
		}
	end
	do
		local keys, feet = rear(0.9, 1.5, 1.9)
		clip("special", { length = 1.9, hit = 0.9, fade = 0.06, keys = keys, faces = { { 0, "angry" } }, cues = { { 0.3, "growl" }, { 0.9, "stomp" } } }, feet)
	end
	-- The Last Winter: it breathes in for a whole season. Then one hoof comes down
	clip("ultimate", {
		length = 3.2, hit = 1.8, fade = 0.05,
		waves = { { "Jaw", "rx", 1.4, 0.13 } },
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.6, 8, 0, 0, y = 0.2, z = 0.3 }, { 1.2, 10, 0, 0, y = 0.3, z = 0.4 }, { 1.56, 34, 0, 0, y = 1.3, z = 1.0, e = "out" }, { 1.7, 37, 0, 0, y = 1.4, z = 1.0 }, { 1.8, -11, 0, 0, y = -0.6, z = -0.5, e = "in" }, { 2.2, -8, 0, 0, y = -0.5, z = -0.4 }, { 2.7, 5, 0, 0, y = 0.1 }, { 3.2, 0, 0, 0 } },
			Neck = { { 0, -44, 0, 0 }, { 0.5, -6, 0, 0, e = "out" }, { 1.2, 2, 0, 0 }, { 1.6, -20, 0, 0 }, { 1.8, -52, 0, 0, e = "in" }, { 2.15, -46, 0, 0 }, { 2.5, 22, 0, 0, e = "out" }, { 3.2, 6, 0, 0 } },
			Neck2 = { { 0, -14, 0, 0 }, { 0.6, 2, 0, 0 }, { 1.2, 4, 0, 0 }, { 1.8, -18, 0, 0, e = "in" }, { 2.5, 12, 0, 0 }, { 3.2, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.6, -16, 0, 0 }, { 1.2, -14, 0, 0 }, { 1.6, -20, 0, 0 }, { 1.8, 14, 0, 0, e = "in" }, { 2.5, 10, 0, 0 }, { 3.2, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.5, -34, 0, 0, e = "out" }, { 1.3, -40, 0, 0 }, { 1.56, -8, 0, 0 }, { 1.8, -4, 0, 0 }, { 2.35, -38, 0, 0, e = "out" }, { 2.9, -20, 0, 0 }, { 3.2, 0, 0, 0 } },
		},
		faces = { { 0, "angry" } }, cues = { { 0.1, "breath" }, { 1.8, "stomp" }, { 2.35, "howl" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 1.3, 0, 0, 0 }, { 1.56, 0, 1.6, -0.9, free = 1, e = "out" }, { 1.7, 0, 1.9, -1.0, free = 1 }, { 1.8, 0, 0, -0.7, free = 0, e = "in" }, { 2.7, 0, 0, -0.7 }, { 2.9, 0, 0.4, -0.3 }, { 3.1, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0 }, { 1.34, 0, 0, 0 }, { 1.6, 0, 0.8, -0.4, free = 1, e = "out" }, { 1.72, 0, 0.9, -0.4, free = 1 }, { 1.84, 0, 0, -0.3, free = 0, e = "in" }, { 2.8, 0, 0, -0.3 }, { 3.1, 0, 0, 0 } },
	})
	-- snow falls on something that is not there. When enough has fallen, it has a shape
	clip("appear", {
		length = 1.9, fade = 0,
		keys = {
			Body = { { 0, 0, 0, 0, y = -5.4 }, { 0.6, 0, 0, 0, y = -2.2, e = "out" }, { 1.1, 4, 0, 0, y = 0.3, e = "smooth" }, { 1.4, 0, 0, 0 }, { 1.9, 0, 0, 0 } },
			Neck = { { 0, -56, 0, 0 }, { 0.7, -56, 0, 0 }, { 1.2, 24, 0, 0, e = "out" }, { 1.9, 0, 0, 0 } }, Neck2 = { { 0, -20, 0, 0 }, { 0.8, -20, 0, 0 }, { 1.25, 12, 0, 0, e = "out" }, { 1.9, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 1.2, 14, 0, 0 }, { 1.3, 10, 0, 13 }, { 1.44, 10, 0, -13 }, { 1.9, 0, 0, 0 } }, Jaw = { { 0, 0, 0, 0 }, { 1.0, 0, 0, 0 }, { 1.24, -34, 0, 0, e = "out" }, { 1.6, -24, 0, 0 }, { 1.9, 0, 0, 0 } },
		},
		faces = { { 0, "blink" }, { 0.9, "angry" } }, cues = { { 0.1, "breath" }, { 1.24, "howl" } },
	}, { LegFL = { { 0, 0, 1.9, 0, free = 1 }, { 0.6, 0, 1.6, 0, free = 1 }, { 1.05, 0, 0, 0, free = 0, e = "in" } }, LegFR = { { 0, 0, 1.9, 0, free = 1 }, { 0.6, 0, 1.6, 0, free = 1 }, { 1.0, 0, 0, 0, free = 0, e = "in" } }, LegBL = { { 0, 0, 1.9, 0, free = 1 }, { 0.6, 0, 1.6, 0, free = 1 }, { 1.0, 0, 0, 0, free = 0, e = "in" } }, LegBR = { { 0, 0, 1.9, 0, free = 1 }, { 0.6, 0, 1.6, 0, free = 1 }, { 1.05, 0, 0, 0, free = 0, e = "in" } } })

	-- ───── aura: snow that rises, and a floor that freezes where it stands ─────
	s:aura(function(d, t, c)
		local low = c.clip("fall")
		local power = c.power * (1 - (if low then Ease.at(low, 0.9, 1.6) else 0))
		if power < 0.03 then
			return
		end
		local rage = math.max(Grim.when(c, "special", 0.2, 0.7, 1.1, 1.8), Grim.when(c, "ultimate", 0.1, 0.6, 2.6, 3.1), Grim.when(c, "attack", 0.1, 0.4, 0.7, 1.0))
		local heart = c.socket("Heart").Position
		-- wisps of ghost light that drift out between the ribs and up into the antlers
		for i = 1, if d.low then 4 else 9 do
			local x = (t * 0.3 + i * 0.113) % 1
			local a = i * 2.4 + t * 0.7
			local r = 0.5 + 1.1 * math.sin(x * math.pi)
			local at = heart + Vector3.new(math.cos(a) * r, -0.3 + 5.2 * x, math.sin(a) * r - 0.6 * x)
			local w = 0.34 * Ease.bump(math.clamp(x, 0.02, 0.98)) * (1 + rage)
			d:ball(CFrame.new(at) * CFrame.Angles(0, a, 0.3), Vector3.new(w * 0.6, w * 2, w * 0.6), if i % 3 == 0 then PALE else GLOW, 0.8 * power)
		end
		-- frost on the floor: branches that grow and melt
		local floor = c.root * CFrame.new(0, 0.06, 0)
		local grow = 0.85 + 0.15 * math.sin(t * 0.8) + 0.5 * rage
		for i = 1, if d.low then 5 else 10 do
			local a = i / 10 * 2 * math.pi + 0.3 * math.sin(i * 3)
			local long = (1.5 + 0.9 * Ease.rand(i * 3.7)) * grow
			local arm = floor * CFrame.Angles(0, a, 0)
			d:box(arm * CFrame.new(0, 0, -0.8 - long / 2), Vector3.new(0.1, 0.03, long), PALE, 0.8 * power)
			if not d.low then
				for _, side in { 1, -1 } do
					d:box(arm * CFrame.new(side * 0.2 * long, 0, -0.8 - long * 0.66) * CFrame.Angles(0, -side * 0.8, 0), Vector3.new(0.07, 0.03, long * 0.4), ICE, 0.7 * power)
				end
			end
		end
		d:motes(c.root * CFrame.new(0, 0.2, 0), t, { n = if d.low then 6 else 14, radius = 3, height = 6.5, color = PALE, size = 0.13, period = 3.4, alpha = 0.9 * power, spin = 0.4 })
		d:light(heart, GLOW, 13 + 8 * rage, (1.1 + 0.25 * math.sin(t * 1.4) + 1.6 * rage) * power)
		if t % 5.2 < 1.2 or rage > 0.4 then
			d:emit("mist", CFrame.new(c.socket("Mouth").Position), Vector3.new(0.4, 0.3, 0.4), 0.5, 0.5 * power)
		end
	end)
	s:aura(function(d, t, c)
		local now = c.clip("appear")
		if now and now < 1.6 then
			d:emit("mist", c.root * CFrame.new(0, 0.6, 0), Vector3.new(4, 0.6, 4), 1, 1.4 * (1 - Ease.at(now, 1, 1.6)))
			d:ring(c.root * CFrame.new(0, 0.1, 0), 0.5 + 5 * Ease.at(now, 0.1, 1.2), 0.3, ICE, 1 - Ease.at(now, 0.6, 1.3))
			d:light(c.root.Position + Vector3.new(0, 2, 0), DEEP, 16, 2 * (1 - Ease.at(now, 1, 1.6)))
		end
	end)
end
