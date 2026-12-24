--!strict
-- Infernal Overlord: it burnt the first library, and it wears what was left. Its face is a pen nib, and the slit opens.
-- Habit: drums its claws while it waits, and lets the fire in its chest breathe through an old book.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Ease, Legs, Draw = Kit.Ease, Kit.Legs, Kit.Draw

local WHITE, CORE, FLAME, EMBER, BLOOD = Color3.fromHex("FFF6DC"), Color3.fromHex("FFD98A"), Color3.fromHex("FF9A3C"), Color3.fromHex("F2442A"), Color3.fromHex("8E1626")
local SOOT, INK, PAGE = Color3.fromHex("2A1A22"), Color3.fromHex("160E16"), Color3.fromHex("D8BE9C")

local function aim(x: number, y: number, z: number): { number }
	return { math.deg(math.acos(y / math.sqrt(x * x + y * y + z * z))), math.deg(math.atan2(x, z)), 0 }
end

-- four horns, each one a dip pen that the fire bent: { x, y, z, thickness } for the right side, the last point is the nib's tip.
-- Two stand up like a lyre, two curl forward around the jaw.
local HORNS = {
	{ { 0.42, 0.9, 0.34, 0.92 }, { 1.2, 1.2, 0.6, 0.84 }, { 1.82, 1.9, 0.7, 0.68 }, { 1.72, 2.74, 0.5, 0.52 }, { 1.26, 3.36, 0.16, 0.4 }, { 1.5, 4.5, -0.36, 0 } },
	{ { 0.7, 0.42, 0.42, 0.6 }, { 1.34, 0.26, 0.34, 0.54 }, { 1.74, -0.22, -0.04, 0.44 }, { 1.66, -0.74, -0.52, 0.34 }, { 1.28, -1.2, -1.36, 0 } },
}

return function(s: Kit.Builder)
	s:palette({ lacquer = "221722", char = "3A2330", crimson = "A8202F", gold = "E0AC4C", page = "D8BE9C", glow = "FF5A26", eye = "FFE7A8" })
	s.info.side = 0.32 -- at the player's side it is shown this much smaller
	s.info.wild = 1.9

	s:bone("Body", "Root", { 0, 2.5, 0.5 })
	s:bone("Chest", "Body", { 0, 1.0, -0.5 })
	s:bone("Neck", "Chest", { 0, 0.62, -0.42 })
	s:bone("Head", "Neck", { 0, 0.63, -0.58 })

	-- a heavy front that hangs between two arms, and nothing behind but a train of burning leaves
	s:ball("Chest", { 2.7, 2.1, 2.1 }, { 0, 0, 0 }, "char")
	s:ball("Chest", { 3.5, 1.24, 1.5 }, { 0, 0.52, 0.02 }, "lacquer")
	s:ball("Body", { 2.0, 2.0, 2.2 }, { 0, 0.02, 0.06 }, "char")
	s:curve("Neck", { { 0, -0.3, 0.3, 1.5 }, { 0, 0.3, -0.2, 1.3 }, { 0, 0.62, -0.42, 1.2 } }, 1, "lacquer", { long = 1.3 })

	-- one burnt page: dark, thin, a little crooked, with a live edge. roll turns it around its own length
	local function leaf(bone: string, from: { number }, dir: { number }, long: number, wide: number, color: string, d: number?, roll: number?, bare: boolean?)
		local k = math.sqrt(dir[1] ^ 2 + dir[2] ^ 2 + dir[3] ^ 2)
		local x, y, z = dir[1] / k, dir[2] / k, dir[3] / k
		local rot = aim(x, y, z)
		rot[3] = 0
		local function at(f: number): { number }
			return { from[1] + x * f, from[2] + y * f, from[3] + z * f }
		end
		s:box(bone, { wide, long, 0.09 }, at(long * 0.45), color, { rot = rot, d = d })
		if bare then
			return
		end
		s:box(bone, { wide * 1.03, long * 0.5, 0.05 }, at(long * 0.45 + long * 0.29), "glow", { mat = "neon", rot = { rot[1], rot[2], roll or 0 }, d = math.max(2, d or 1), shadow = false })
	end
	-- the collar and the cape
	s:bone("Cape1", "Chest", { 0, 0.72, 0.42 })
	leaf("Cape1", { 0, 0.12, 0 }, { 0.04, 0.24, 1 }, 2.1, 1.3, "char", 1, 4)
	s:bone("Cape2", "Body", { 0, 0.74, 0.6 })
	leaf("Cape2", { 0, 0, 0 }, { -0.05, -0.1, 1 }, 1.9, 1.24, "lacquer", 2, -5)
	s:mirror(function(side)
		leaf("Cape1", { side * 0.6, 0.02, -0.06 }, { side * 0.62, 0.2, 0.9 }, 1.9, 1.16, "lacquer", 1, side * 6)
		leaf("Cape1", { side * 1.0, -0.14, -0.2 }, { side * 1, 0.02, 0.46 }, 1.5, 1.06, "char", 2, side * -5)
		leaf("Cape2", { side * 0.55, -0.12, -0.05 }, { side * 0.6, -0.24, 0.8 }, 1.75, 1.1, "char", 2, side * 7, true)
	end)
	s:sway({ "Cape1", "Cape2" }, { stiff = 120, damp = 8, lift = 12, wind = 3 })

	-- ───── the chest: a book that will not stop burning ─────
	s:bone("Book", "Chest", { 0, -0.78, -0.86 }, { -8, 0, 0 })
	s:mirror(function(side, L)
		local cover = "Cover" .. L
		s:bone(cover, "Book", { 0, 0, 0 }, { 0, side * 34, 0 })
		s:box(cover, { 1.3, 1.96, 0.16 }, { side * 0.66, 0, 0.04 }, "crimson")
		s:box(cover, { 1.14, 1.74, 0.26 }, { side * 0.58, 0, -0.14 }, "page", { d = 2 })
		s:box(cover, { 1.02, 1.58, 0.06 }, { side * 0.54, 0, -0.29 }, "glow", { mat = "neon", shadow = false })
	end)

	-- ───── the face: one great nib in two halves, and a furnace behind it ─────
	s:ball("Head", { 1.56, 1.6, 1.4 }, { 0, 0.3, 0.42 }, "lacquer")
	s:ball("Head", { 0.98, 1.9, 0.72 }, { 0, -0.04, -0.2 }, "glow", { mat = "neon", shadow = false })
	s:mirror(function(side, L)
		local face = "Face" .. L
		s:bone(face, "Head", { side * 0.3, 0.9, 0.1 })
		local function p(x: number, y: number, z: number): { number }
			return { side * (x - 0.3), y - 0.9, z - 0.1 }
		end
		local a, b, e, f, g = p(0.04, 1.02, -0.36), p(0.7, 0.88, -0.02), p(0.96, 0.16, 0.0), p(0.04, 0.12, -0.92), p(0.04, -1.5, -0.7)
		s:tri(face, a, b, f, 0.16, "gold", { mat = "metal" })
		s:tri(face, b, e, f, 0.16, "gold", { mat = "metal" })
		s:tri(face, e, g, f, 0.16, "gold", { mat = "metal" })
		-- a crimson rim, as if it had been dipped
		s:curve(face, { { b[1], b[2], b[3], 0.17 }, { e[1], e[2], e[3], 0.19 }, { g[1], g[2], g[3], 0.12 } }, 2, "crimson", { d = 2, long = 1.25 })
		-- two pairs of eyes
		local function eye(x: number, y: number, z: number, w: number, d: number?)
			local at = p(x, y, z)
			local function slit(k: number, h: number, lift: number, color: string, tilt: number, seen: string?, o: any?)
				local rot = { 0, -43 * side, tilt * side }
				local extra: { [string]: any } = o or {}
				s:ball(face, { w * k, h, 0.12 }, { at[1] + side * 0.67 * lift, at[2], at[3] - 0.71 * lift }, color, { rot = rot, face = seen, shadow = false, mat = extra.mat, d = extra.d, line = false })
			end
			slit(1.36, w * 0.66, 0, "lacquer", 20, nil, { d = 2 })
			slit(1.05, w * 0.34, 0.05, "eye", 20, "open|happy|angry", { mat = "neon", d = d })
			slit(0.9, w * 0.1, 0.05, "eye", 12, "blink|hurt", { mat = "neon", d = 2 })
		end
		eye(0.54, 0.52, -0.4, 0.5)
		eye(0.5, 0.14, -0.53, 0.36, 2)
	end)
	s.info.blinks = true
		s:ball("Head", { 0.2, 0.3, 0.2 }, { 0, 0.64, -0.7 }, "glow", { mat = "neon", shadow = false, d = 2 })

	-- ───── the horns ─────
	s:mirror(function(side)
		for k, horn in HORNS do
			local shaft = {}
			for i = 1, #horn - 1 do
				local p = horn[i]
				shaft[i] = { side * p[1], p[2], p[3], p[4] }
			end
			s:curve("Head", shaft, if k == 1 then 4 else 3, "lacquer", { long = 1.7 })
			-- a ferrule at the root and one where the nib is set in
			if k == 1 then
				local r0, r1 = horn[1], horn[2]
				s:cyl("Head", r0[4] * 1.14, 0.22, { side * (r0[1] * 0.5 + r1[1] * 0.5), r0[2] * 0.5 + r1[2] * 0.5, r0[3] * 0.5 + r1[3] * 0.5 }, "gold", { mat = "metal", rot = aim(side * (r1[1] - r0[1]), r1[2] - r0[2], r1[3] - r0[3]), d = 2 })
			end
			local e, tip = horn[#horn - 1], horn[#horn]
			local dx, dy, dz = side * (tip[1] - e[1]), tip[2] - e[2], tip[3] - e[3]
			s:cyl("Head", e[4] * 1.36, 0.22, { side * e[1], e[2], e[3] }, "crimson", { rot = aim(dx, dy, dz), d = 2 })
			local w = e[4] * 1.02
			if k == 1 then
				s:tri("Head", { side * (e[1] - w), e[2], e[3] }, { side * (e[1] + w), e[2], e[3] }, { side * tip[1], tip[2], tip[3] }, 0.2, "gold", { mat = "metal" })
			else
				s:tri("Head", { side * e[1], e[2] - w * 0.75, e[3] + w * 0.6 }, { side * e[1], e[2] + w * 0.75, e[3] - w * 0.6 }, { side * tip[1], tip[2], tip[3] }, 0.2, "gold", { mat = "metal" })
			end
		end
	end)
	-- the slit goes on over the skull, and light comes out of it
	s:curve("Head", { { 0, 1.02, -0.1, 0.24 }, { 0, 1.12, 0.4, 0.3 }, { 0, 0.92, 0.9, 0.22 } }, 1, "glow", { mat = "neon", shadow = false, d = 2, long = 1.3 })

	-- ───── arms: it walks on its knuckles ─────
	local arms = {} :: { [string]: any }
	s:mirror(function(side, L)
		local a = "Arm" .. L
		s:bone(a, "Chest", { side * 1.62, 0.5, -0.05 })
		s:ball(a, { 1.3, 1.3, 1.3 }, { side * 0.02, -0.05, 0 }, "char", { d = 2 })
		s:curve(a, { { 0, 0, 0, 1.06 }, { side * 0.42, -0.86, 0.24, 0.96 }, { side * 0.66, -1.62, 0.4, 0.84 } }, 2, "char", { long = 1.75 })
		-- two books it never gave back
		s:bone("Shelf" .. L, a, { side * 0.2, 0.62, 0 }, { 0, side * 14, side * -20 })
		s:box("Shelf" .. L, { 1.62, 0.42, 1.24 }, { 0, 0, 0 }, "crimson")
		s:box("Shelf" .. L, { 1.56, 0.28, 1.2 }, { side * 0.08, 0, 0.0 }, "page", { d = 2 })
		s:box("Shelf" .. L, { 1.3, 0.34, 1.04 }, { side * -0.06, 0.38, 0.06 }, "lacquer", { rot = { 0, side * 17, 0 }, d = 2 })
		s:box("Shelf" .. L, { 1.26, 0.2, 1.02 }, { side * 0.0, 0.38, 0.06 }, "glow", { mat = "neon", rot = { 0, side * 17, 0 }, d = 2, shadow = false })
		local b = a .. "b"
		s:bone(b, a, { side * 0.66, -1.62, 0.4 })
		s:curve(b, { { 0, 0.05, 0, 0.86 }, { side * -0.18, -0.95, -0.62, 1.0 }, { side * -0.36, -1.66, -1.06, 1.16 } }, 2, { "lacquer", "crimson" }, { long = 1.7 })
		local h = "Hand" .. L
		s:bone(h, b, { side * -0.38, -1.72, -1.12 })
		s:cyl(h, 1.12, 0.2, { 0, 0.16, 0.1 }, "gold", { mat = "metal", rot = { -32, 0, 0 }, d = 2 })
		s:ball(h, { 1.04, 0.7, 1.12 }, { 0, -0.22, -0.2 }, "lacquer")
		for i = -1, 1 do
			local x = i * 0.36
			s:tri(h, { x * 1.1 - 0.2, -0.12, -0.5 }, { x * 1.1 + 0.2, -0.12, -0.5 }, { x * 1.7, -0.5, -1.62 }, 0.24, "gold", { mat = "metal", d = if i == 0 then 1 else 2 })
		end
		arms[a] = { low = b, foot = { side * -0.38, -2.06, -1.3 } }
		s:trail(h, { side * -0.4, -0.4, -1.4 }, { side * 0.4, -0.4, -1.4 }, "glow")
		s:socket("Claw" .. L, h, { 0, -0.3, -1.2 })
	end)

	-- ───── the train ─────
	local train = s:chain("Train", "Body", 5, { 0, -0.42, 0.75 }, { 0, -0.36, 0.72 }, { 0, 0, 0 })
	for i, name in train do
		local w = 1.7 - i * 0.24
		s:ball(name, { w, w * 0.9, 1.3 }, { 0, 0, 0.3 }, if i % 2 == 0 then "lacquer" else "char", { d = if i < 4 then 1 else 2 })
		s:mirror(function(side)
			leaf(name, { side * w * 0.24, 0.08, 0.05 }, { side * 0.6, 0.08, 0.9 }, 1.8 - i * 0.14, 1.04 - i * 0.08, if i % 2 == 0 then "char" else "lacquer", if i == 1 then 1 else 2, side * (5 + i * 2), i == 2 or i == 4)
		end)
	end
	s:sway(train, { stiff = 70, damp = 7, lift = 14, wind = 6 })

	s:trail("Head", { -1.5, 3.2, 0.2 }, { 1.5, 3.2, 0.2 }, "crimson")
	s:socket("Mouth", "Head", { 0, -0.35, -1.0 })
	s:socket("Book", "Book", { 0, 0, -0.6 })
	s:socket("Crown", "Head", { 0, 2.6, 0.3 })

	-- ───── animation ─────
	local function clip(name: string, def: { [string]: any }, feet: { [string]: { any } }?)
		s:clip(name, Legs.plant(s, arms, def, feet))
	end
	-- the two halves of the face and the two covers of the book open together: { time, degrees }
	local function split(keys: { [string]: any }, face: { { [any]: any } }, book: { { [any]: any } }): { [string]: any }
		for _, half in { { "FaceL", -1 }, { "FaceR", 1 } } do
			local out = {}
			for k, key in face do
				out[k] = { key[1], key[2] * 0.12, half[2] :: number * -key[2] * 0.5, half[2] :: number * key[2], e = key.e }
			end
			keys[half[1] :: string] = out
		end
		for _, half in { { "CoverL", -1 }, { "CoverR", 1 } } do
			local out = {}
			for k, key in book do
				out[k] = { key[1], 0, half[2] :: number * -key[2], 0, e = key.e }
			end
			keys[half[1] :: string] = out
		end
		return keys
	end

	clip("idle", {
		length = 5.6, loop = true,
		waves = {
			-- breathes slow and deep, and the book in its chest breathes with it
			{ "Body", "y", 0.16, 1.4 }, { "Chest", "rx", 3.4, 1.4, 0.1 }, { "Neck", "rx", 3, 1.4, 0.25 }, { "Head", "ry", 7, 5.6 }, { "Head", "rz", 4, 2.8 }, { "CoverL", "ry", 12, 1.4 }, { "CoverR", "ry", -12, 1.4 },
			{ "Train1", "ry", 12, 2.8 }, { "Train2", "ry", 12, 2.8, -0.12 }, { "Train3", "ry", 14, 2.8, -0.24 }, { "Train4", "ry", 16, 2.8, -0.36 }, { "Train1", "rx", 4, 1.4 }, { "ShelfL", "rz", 3, 1.4, 0.2 }, { "ShelfR", "rz", -3, 1.4, 0.2 }, { "Cape1", "rx", 6, 1.4, 0.3 }, { "Cape2", "rx", 6, 1.4, 0.45 },
		},
		keys = split({
			-- looks down at one hand and drums its claws; then the face opens a crack and lets the heat out
			Body = { { 0, 0, 0, 0 }, { 0.9, 0, 0, 0 }, { 1.2, 0, -7, -4, x = 0.12 }, { 2.3, 0, -7, -4, x = 0.12 }, { 2.7, 0, 0, 0 }, { 3.3, 0, 0, 0 }, { 3.6, 7, 0, 0, y = 0.2, z = 0.16 }, { 3.85, -10, 0, 0, y = -0.2, z = -0.3, e = "in" }, { 4.5, -9, 0, 0, y = -0.2, z = -0.3 }, { 5.0, 0, 0, 0 }, { 5.6, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.9, 0, 0, 0 }, { 1.2, -12, -26, 0 }, { 2.3, -12, -26, 0 }, { 2.6, 4, 16, 0, e = "out" }, { 3.2, 4, 16, 0 }, { 3.6, 20, 0, 0 }, { 3.85, -12, 0, 0, e = "in" }, { 4.05, -12, 12, 0 }, { 4.25, -12, -12, 0 }, { 4.5, -10, 0, 0 }, { 5.0, 0, 0, 0 } },
			HandR = { { 0, 0, 0, 0 }, { 1.25, 0, 0, 0 }, { 1.38, 26, 0, 8, e = "out" }, { 1.48, 0, 0, 0, e = "in" }, { 1.6, 26, 0, 0, e = "out" }, { 1.7, 0, 0, 0, e = "in" }, { 1.82, 26, 0, -8, e = "out" }, { 1.92, 0, 0, 0, e = "in" }, { 2.04, 34, 0, 0, e = "out" }, { 2.16, 0, 0, 0, e = "in" } },
			ArmL = { { 0, 0, 0, 0 } },
		}, { { 0, 0 }, { 3.6, 0 }, { 3.85, 24, e = "out" }, { 4.0, 18 }, { 4.15, 24 }, { 4.45, 20 }, { 4.6, 0, e = "in" } }, { { 0, 0 }, { 3.5, -14 }, { 3.85, 36, e = "out" }, { 4.5, 30 }, { 4.9, 0 } }),
		faces = { { 0, "open" }, { 3.75, "angry" }, { 4.7, "open" } },
		cues = { { 1.48, "tap" }, { 1.7, "tap" }, { 1.92, "tap" }, { 2.16, "tap" }, { 3.85, "growl" } },
	})
	-- one fist, then the other
	clip("walk", {
		length = 1.0, loop = true, faces = { { 0, "open" } },
		waves = { { "Body", "y", 0.16, 0.5, 0.1 }, { "Body", "rz", 5, 1.0, 0.25 }, { "Body", "ry", 7, 1.0 }, { "Neck", "ry", -7, 1.0 }, { "Neck", "rx", 5, 0.5 }, { "Train1", "ry", 14, 1.0 }, { "Train2", "ry", 14, 1.0, -0.12 }, { "Train3", "ry", 14, 1.0, -0.24 }, { "Cape1", "rx", 7, 0.5 }, { "Cape2", "rx", 7, 0.5, 0.2 } },
		cues = { { 0.02, "step" }, { 0.52, "step" } },
	}, { ArmL = Legs.pace(1.0, 0, 0.95, 0.8, 0.52), ArmR = Legs.pace(1.0, 0.5, 0.95, 0.8, 0.52) })
	-- both fists down ahead of it, and the whole body swings through between them
	do
		local function haul(late: number): { any }
			return { { 0, 0, 0, -1.5 }, { 0.42 + late, 0, 0, 1.3 }, { 0.62 + late, 0.3, 1.3, 0.2, e = "out" }, { 0.8, 0.15, 1.1, -1.4 }, { 0.9, 0, 0, -1.5, e = "in" } }
		end
		clip("haul", {
			length = 0.9, loop = true, fade = 0.14, faces = { { 0, "angry" } },
			keys = split({
				Body = { { 0, -16, 0, 0, y = -0.35, z = 0.3 }, { 0.22, 2, 0, 0, y = 0.35 }, { 0.44, 20, 0, 0, y = 0.55, z = -0.3 }, { 0.7, 6, 0, 0, y = 0.35 }, { 0.9, -16, 0, 0, y = -0.35, z = 0.3, e = "in" } },
				Neck = { { 0, 14, 0, 0 }, { 0.44, -12, 0, 0 }, { 0.9, 14, 0, 0 } }, Train1 = { { 0, 18, 0, 0 }, { 0.44, -20, 0, 0 }, { 0.9, 18, 0, 0 } }, Cape1 = { { 0, -22, 0, 0 }, { 0.44, 8, 0, 0 }, { 0.9, -22, 0, 0 } },
			}, { { 0, 6 } }, { { 0, 20 } }),
			cues = { { 0.02, "stomp" } },
		}, { ArmL = haul(0), ArmR = haul(0.03) })
	end

	-- Black Claw: the right hand goes up like a pen, and crosses the enemy out
	clip("attack", {
		length = 1.2, hit = 0.55,
		keys = split({
			Body = { { 0, 0, 0, 0 }, { 0.3, 10, -30, 6, y = 0.3, z = 0.35, e = "out" }, { 0.43, 12, -34, 8, y = 0.4, z = 0.4 }, { 0.55, -16, 30, -8, y = -0.35, z = -0.9, e = "in" }, { 0.66, -17, 38, -9, y = -0.45, z = -0.95 }, { 0.9, -8, 16, 0, y = -0.2, z = -0.4 }, { 1.2, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.43, 8, 28, -6 }, { 0.55, 4, -22, 0, e = "in" }, { 0.7, 0, -26, 8 }, { 1.2, 0, 0, 0 } },
			HandR = { { 0, 0, 0, 0 }, { 0.4, 60, 0, 0 }, { 0.55, -10, 0, 0, e = "in" }, { 0.7, -30, 0, 0 }, { 1.1, 0, 0, 0 } },
			Cape1 = { { 0, 0, 0, 0 }, { 0.43, 10, 0, 0 }, { 0.58, -34, 0, 0, e = "out" }, { 1.1, 0, 0, 0 } }, Train1 = { { 0, 0, 0, 0 }, { 0.43, 10, 22, 0 }, { 0.6, 0, -30, 0 }, { 1.2, 0, 0, 0 } },
		}, { { 0, 0 }, { 0.43, 4 }, { 0.56, 22, e = "out" }, { 0.85, 8 }, { 1.1, 0 } }, { { 0, 0 }, { 0.4, 10 }, { 0.56, 34, e = "out" }, { 1.1, 0 } }),
		faces = { { 0, "angry" }, { 1.0, "open" } },
		cues = { { 0.45, "whoosh" }, { 0.55, "claw" } },
	}, { ArmR = { { 0, 0, 0, 0 }, { 0.1, 0.1, 0.3, 0 }, { 0.3, 0.7, 4.4, 0.5, e = "out" }, { 0.43, 0.8, 5.0, 0.7 }, { 0.5, 0.1, 3.8, -2.0, e = "in" }, { 0.55, -1.5, 1.9, -2.9, e = "lin" }, { 0.64, -3.1, 0.7, -2.0, e = "out" }, { 0.84, -2.7, 0.7, -1.3 }, { 1.0, -0.9, 0.7, -0.5 }, { 1.14, 0, 0, 0, e = "in" } } })

	-- Crown: both fists up, both fists down; then it closes its hands
	do
		local function fist(side: number): { any }
			return { { 0, 0, 0, 0 }, { 0.12, 0, 0.3, 0 }, { 0.5, side * 0.5, 5.2, -0.5, e = "out" }, { 0.68, side * 0.6, 5.5, -0.3 }, { 0.8, side * -0.35, 0, -1.3, e = "in" }, { 1.12, side * -0.35, 0, -1.3 }, { 1.25, side * -1.1, 0, -1.2, e = "in" }, { 1.6, side * -1.0, 0.1, -1.1 }, { 1.8, side * -0.3, 0.5, -0.4 }, { 2.0, 0, 0, 0, e = "in" } }
		end
		clip("special", {
			length = 2.05, hit = 0.8,
			keys = split({
				Body = { { 0, 0, 0, 0 }, { 0.5, 22, 0, 0, y = 0.8, z = 0.4, e = "out" }, { 0.68, 26, 0, 0, y = 0.95, z = 0.5 }, { 0.8, -20, 0, 0, y = -0.75, z = -0.5, e = "in" }, { 1.12, -16, 0, 0, y = -0.6, z = -0.4 }, { 1.25, -24, 0, 0, y = -0.9, z = -0.5, e = "in" }, { 1.6, -20, 0, 0, y = -0.7, z = -0.4 }, { 2.05, 0, 0, 0 } },
				Neck = { { 0, 0, 0, 0 }, { 0.68, 16, 0, 0 }, { 0.8, -6, 0, 0, e = "in" }, { 1.12, 12, 0, 0 }, { 1.25, -8, 0, 0, e = "in" }, { 1.5, 16, 0, 0 }, { 2.05, 0, 0, 0 } },
				Cape1 = { { 0, 0, 0, 0 }, { 0.68, 14, 0, 0 }, { 0.84, -40, 0, 0, e = "out" }, { 1.3, -26, 0, 0 }, { 2, 0, 0, 0 } }, Train1 = { { 0, 0, 0, 0 }, { 0.68, -26, 0, 0 }, { 0.84, 18, 0, 0 }, { 2.05, 0, 0, 0 } },
			}, { { 0, 0 }, { 0.6, 0 }, { 0.82, 20, e = "out" }, { 1.1, 10 }, { 1.27, 30, e = "out" }, { 1.7, 0 } }, { { 0, 0 }, { 0.6, -12 }, { 0.82, 40, e = "out" }, { 1.6, 30 }, { 2, 0 } }),
			faces = { { 0, "angry" }, { 1.8, "open" } },
			cues = { { 0.8, "slam" }, { 1.25, "slam" } },
		}, { ArmL = fist(-1), ArmR = fist(1) })
	end

	-- Burn the Page. The scene lifts it out of the ground; here it finds its hands, breathes in, and roars
	do
		local function hand(side: number, late: number): { any }
			return {
				{ 0, side * 0.6, 3.4, -0.6, free = 1 }, { 0.45 + late, side * 0.9, 4.6, -0.8, free = 1, e = "out" }, { 0.72 + late, side * 0.55, 0, -0.9, free = 0, e = "in" }, { 1.3, side * 0.55, 0, -0.9 }, { 1.72, side * 0.75, 0, -0.5 },
				{ 1.92, side * 0.9, 1.7, 0.1, e = "out" }, { 2.12, side * 0.9, 0, -1.2, e = "in" }, { 2.75, side * 0.9, 0, -1.2 },
			}
		end
		local left, right = hand(-1, 0), hand(1, 0.14)
		for _, k in { { 3.0, -0.9, 0, -1.2 }, { 3.6, -0.9, 0, -1.2 }, { 4.0, -0.3, 0, -0.3 } } do
			table.insert(left, k)
		end
		-- the right hand closes on the mark in the air and brings it down
		for _, k in { { 3.05, 0.5, 5.6, -1.3, e = "out" }, { 3.26, 0.5, 6.0, -1.1 }, { 3.4, -0.4, 0, -2.0, e = "in" }, { 3.8, -0.4, 0, -2.0 }, { 4.1, 0, 0, -0.3 } } do
			table.insert(right, k)
		end
		clip("ultimate", {
			length = 4.3, hit = 2.2, fade = 0,
			waves = { { "Body", "y", 0.05, 0.11 }, { "Head", "rz", 1.4, 0.13 } },
			keys = split({
				Body = {
					{ 0, 14, 0, 0 }, { 0.6, 6, 0, 0, y = 0.4 }, { 0.86, -14, 0, 0, y = -0.6, z = -0.2, e = "in" }, { 1.3, -8, 0, 0, y = -0.3 },
					{ 1.89, -3, 0, 0, y = 0.25, z = 0.1 }, { 2.04, 28, 0, 0, y = 0.9, z = 0.8, e = "out" }, { 2.14, -20, 0, 0, y = -0.5, z = -0.8, e = "in" }, { 2.75, -17, 0, 0, y = -0.35, z = -0.7 },
					{ 3.05, 12, -14, 4, y = 0.5 }, { 3.26, 16, -16, 5, y = 0.65 }, { 3.4, -22, 12, -4, y = -0.7, z = -0.6, e = "in" }, { 3.8, -16, 8, 0, y = -0.5, z = -0.4 }, { 4.3, 0, 0, 0 },
				},
				Neck = { { 0, -26, 0, 0 }, { 0.5, -20, 0, 0 }, { 0.86, 20, 0, 0, e = "out" }, { 1.3, 6, 0, 0 }, { 1.89, -2, 0, 0 }, { 2.04, 30, 0, 0, e = "out" }, { 2.14, 6, 0, 0, e = "in" }, { 2.3, 16, 0, 0 }, { 2.75, 12, 0, 0 }, { 3.26, -4, 14, 0 }, { 3.4, 14, -8, 0, e = "in" }, { 3.9, 4, 0, 0 }, { 4.3, 0, 0, 0 } },
				Head = { { 0, 0, 0, 0 }, { 1.3, 0, 0, 0 }, { 1.89, -5, 0, 0 }, { 2.04, 8, 0, 0, e = "out" }, { 2.14, -4, 0, 0, e = "in" }, { 2.4, 4, 0, 7 }, { 2.6, 4, 0, -7 }, { 2.9, 0, 0, 0 } },
				Cape1 = { { 0, 0, 0, 0 }, { 1.95, 16, 0, 0 }, { 2.18, -56, 0, 0, e = "out" }, { 2.8, -44, 0, 0 }, { 3.26, 0, 0, 0 }, { 3.44, -44, 0, 0, e = "out" }, { 4.3, 0, 0, 0 } }, Cape2 = { { 0, 0, 0, 0 }, { 1.95, 10, 0, 0 }, { 2.2, -40, 0, 0, e = "out" }, { 2.8, -30, 0, 0 }, { 4.3, 0, 0, 0 } },
				Train1 = { { 0, 0, 0, 0 }, { 1.95, -30, 0, 0 }, { 2.16, 22, 0, 0, e = "out" }, { 4.3, 0, 0, 0 } },
				HandR = { { 0, 0, 0, 0 }, { 2.9, 0, 0, 0 }, { 3.05, 50, 0, 0 }, { 3.26, -30, 0, 0 }, { 3.4, 0, 0, 0 } },
			}, { { 0, 0 }, { 1.4, 0 }, { 1.95, 10 }, { 2.12, 46, e = "out" }, { 2.7, 40 }, { 2.95, 6 }, { 3.3, 0 }, { 3.42, 28, e = "out" }, { 3.9, 0 } }, { { 0, -20 }, { 0.9, -20 }, { 1.4, 0 }, { 1.95, -34 }, { 2.14, 50, e = "out" }, { 3.6, 46 }, { 4.3, 0 } }),
			faces = { { 0, "blink" }, { 0.5, "angry" }, { 3.9, "open" } },
			cues = { { 0.72, "stomp" }, { 0.86, "stomp" }, { 1.95, "roar" }, { 3.4, "slam" } },
		}, { ArmL = left, ArmR = right })
	end

	-- a hole burns open, two hands come out of it, and then the rest
	do
		local function hand(side: number, late: number): { any }
			return { { 0, side * 0.3, 1.4, -0.4, free = 1 }, { 0.3 + late, side * 0.7, 4.0, -0.6, free = 1, e = "out" }, { 0.72 + late, side * 0.45, 3.6, -0.7, free = 1 }, { 0.95 + late * 0.5, side * 0.4, 0, -0.7, free = 0, e = "in" }, { 1.5, side * 0.4, 0, -0.7 }, { 1.66 + late, side * 0.2, 0.5, -0.3 }, { 1.84 + late, 0, 0, 0, e = "in" } }
		end
		clip("appear", {
			length = 2.0, fade = 0,
			keys = split({
				Body = { { 0, 0, 0, 0, y = -8.6 }, { 0.3, 0, 0, 0, y = -6.4, e = "out" }, { 0.55, 0, 0, 0, y = -6.0 }, { 0.95, 12, 0, 0, y = 0.5, e = "out" }, { 1.05, 14, 0, 0, y = 0.7 }, { 1.18, -16, 0, 0, y = -0.6, z = -0.3, e = "in" }, { 1.55, -12, 0, 0, y = -0.4, z = -0.2 }, { 2, 0, 0, 0 } },
				Neck = { { 0, -20, 0, 0 }, { 0.95, 16, 0, 0 }, { 1.18, 2, 0, 0, e = "in" }, { 1.35, 10, 12, 0 }, { 1.5, 10, -12, 0 }, { 2, 0, 0, 0 } },
			}, { { 0, 0 }, { 1.05, 0 }, { 1.2, 30, e = "out" }, { 1.5, 24 }, { 1.7, 0, e = "in" } }, { { 0, -30 }, { 1.05, -30 }, { 1.2, 44, e = "out" }, { 1.6, 30 }, { 2, 0 } }),
			faces = { { 0, "angry" }, { 1.75, "open" } },
			cues = { { 0.02, "sizzle" }, { 0.95, "stomp" }, { 1.18, "roar" } },
		}, { ArmL = hand(-1, 0), ArmR = hand(1, 0.1) })
	end
	clip("hurt", {
		length = 0.45, fade = 0.04,
		keys = split({
			Body = { { 0, 0, 0, 0 }, { 0.09, 13, 12, 6, y = 0.12, z = 0.5, e = "out" }, { 0.45, 0, 0, 0 } }, Neck = { { 0, 0, 0, 0 }, { 0.08, 20, 26, 8, e = "out" }, { 0.45, 0, 0, 0 } },
			Cape1 = { { 0, 0, 0, 0 }, { 0.09, -26, 0, 0, e = "out" }, { 0.45, 0, 0, 0 } },
		}, { { 0, 0 }, { 0.07, 14, e = "out" }, { 0.45, 0 } }, { { 0, 0 }, { 0.08, -30, e = "out" }, { 0.45, 0 } }),
		faces = { { 0, "hurt" } },
	})
	-- the arms give way, the book claps shut, and the light in the slit goes out
	do
		local function slide(side: number, late: number): { any }
			return { { 0, 0, 0, 0 }, { 0.5 + late, side * 0.3, 0, -0.3 }, { 0.9 + late, side * 1.2, 0, -1.3, e = "in" }, { 1.6, side * 1.3, 0, -1.4 } }
		end
		clip("fall", {
			length = 1.7, hold = true, fade = 0.06,
			keys = split({
				Body = { { 0, 0, 0, 0 }, { 0.2, 16, 0, 0, y = 0.4, z = 0.4, e = "out" }, { 0.55, 8, 6, 4, y = -0.2 }, { 0.95, -20, 4, 0, y = -1.7, z = -0.3, e = "in" }, { 1.05, -18, 4, 0, y = -1.56, z = -0.3 }, { 1.16, -20, 4, 0, y = -1.7, z = -0.3, e = "in" }, { 1.7, -20, 4, 0, y = -1.72, z = -0.3 } },
				Neck = { { 0, 0, 0, 0 }, { 0.2, 30, 0, 0, e = "out" }, { 0.95, 6, 0, 0, e = "in" }, { 1.3, -22, 10, 6 }, { 1.7, -26, 12, 8 } }, Head = { { 0, 0, 0, 0 }, { 0.9, 0, 0, 0 }, { 1.4, -10, 0, 10 } },
				Cape1 = { { 0, 0, 0, 0 }, { 0.95, -30, 0, 0 }, { 1.3, 14, 0, 0 } }, Cape2 = { { 0, 0, 0, 0 }, { 0.95, -30, 0, 0 }, { 1.4, 12, 0, 0 } }, Train1 = { { 0, 0, 0, 0 }, { 0.95, 24, 0, 0 }, { 1.4, 26, 14, 0 } }, Train2 = { { 0, 0, 0, 0 }, { 1.4, 8, 16, 0 } },
			}, { { 0, 0 }, { 0.2, 26, e = "out" }, { 0.8, 10 }, { 1.0, 0, e = "in" } }, { { 0, 0 }, { 0.2, 30, e = "out" }, { 0.86, 20 }, { 0.98, -38, e = "in" } }),
			faces = { { 0, "hurt" }, { 1.0, "blink" } }, cues = { { 0.95, "thud" } },
		}, { ArmL = slide(-1, 0), ArmR = slide(1, 0.06) })
	end
	-- applauds itself: claps the book in its chest and drums on the floor
	do
		local function drum(late: number): { any }
			local out = { { 0, 0, 0, 0 } }
			for i = 0, 1 do
				table.insert(out, { late + i * 0.5 + 0.12, 0, 1.3, -0.2, e = "out" })
				table.insert(out, { late + i * 0.5 + 0.24, 0, 0, 0, e = "in" })
			end
			table.insert(out, { 1, 0, 0, 0 })
			return out
		end
		local clap = {}
		for i = 0, 3 do
			table.insert(clap, { i * 0.25, 30 })
			table.insert(clap, { i * 0.25 + 0.14, -38, e = "in" })
		end
		table.insert(clap, { 1, 30 })
		clip("happy", {
			length = 1, loop = true,
			waves = { { "Body", "y", 0.2, 0.25 }, { "Body", "rz", 5, 0.5 }, { "Neck", "rz", 10, 0.5, 0.1 }, { "Neck", "rx", 7, 0.25 }, { "Train1", "ry", 20, 0.5 }, { "Train2", "ry", 18, 0.5, -0.12 }, { "Cape1", "rx", 12, 0.25 } },
			keys = split({ Body = { { 0, 8, 0, 0, y = 0.2 } } }, { { 0, 8 } }, clap),
			faces = { { 0, "happy" } },
			cues = { { 0.24, "tap" }, { 0.49, "tap" }, { 0.74, "tap" }, { 0.99, "tap" } },
		}, { ArmL = drum(0), ArmR = drum(0.25) })
	end

	-- ───── aura: the library is still burning ─────
	-- how hot the horns are: a dull red when it rests, white just before it strikes
	local function heat(c: any): number
		local out = 0.18
		local now = c.clip("ultimate")
		if now then
			out = math.max(out, Ease.at(now, 1.05, 1.9) * (1 - 0.75 * Ease.at(now, 2.7, 3.0)), Ease.at(now, 3.05, 3.25) * (1 - Ease.at(now, 3.6, 4.2)))
		end
		now = c.clip("special")
		if now then
			out = math.max(out, Ease.at(now, 0.2, 0.7) * (1 - Ease.at(now, 1.4, 1.95)))
		end
		now = c.clip("attack")
		if now then
			out = math.max(out, 0.6 * Ease.at(now, 0.15, 0.45) * (1 - Ease.at(now, 0.7, 1.1)))
		end
		now = c.clip("fall")
		if now then
			out *= 1 - Ease.at(now, 0.6, 1.1)
		end
		return out
	end
	local function alive(c: any): number
		local now = c.clip("fall")
		return if now then 1 - Ease.at(now, 0.8, 1.2) else 1
	end
	-- the horns: hot nibs, then the heat climbs down to the skull, and at full heat they burn like four torches
	s:aura(function(d, t, c)
		local hot = heat(c)
		if hot <= 0.02 then
			return
		end
		local head: CFrame = c.bone("Head")
		local color = if hot < 0.5 then BLOOD:Lerp(EMBER, hot * 2) else EMBER:Lerp(WHITE, (hot - 0.5) * 2)
		local size = head.UpVector.Magnitude
		for side = -1, 1, 2 do
			for k, horn in HORNS do
				local n = #horn
				local function at(i: number): Vector3
					local p = horn[i]
					return (head * CFrame.new(side * p[1], p[2], p[3])).Position
				end
				local tip, neck = at(n), at(n - 1)
				d:ball(Draw.along(neck:Lerp(tip, 0.44), tip - neck), Vector3.new(horn[n - 1][4] * 1.7, (tip - neck).Magnitude * 1.02, horn[n - 1][4] * 1.2) * (0.72 + 0.34 * hot), color, math.min(1, 0.2 + hot))
				if hot > 0.4 then
					local reach = (hot - 0.4) / 0.6 * (n - 2)
					for i = n - 1, 2, -1 do
						local own = math.clamp(reach - (n - 1 - i), 0, 1)
						if own > 0 and not (d.low and k == 2) then
							d:beam(at(i), at(i):Lerp(at(i - 1), own * 1.04), horn[i][4] * 1.32 * size, WHITE:Lerp(EMBER, (n - 1 - i) / n * (1.3 - hot * 0.6)), 1)
						end
					end
					local flick = Ease.rand(k * 3 + side + math.floor(t * 15))
					local h = (1.1 + 0.8 * flick) * (hot - 0.4) / 0.6 * (if k == 1 then 1.25 else 0.7)
					local up = CFrame.new(tip - Vector3.yAxis * h * 0.3) * CFrame.Angles(0.1 * math.sin(t * 17 + k), 0, 0.14 * math.sin(t * 13 + side))
					d:cone(up, 0.34 * h, h * 0.8, CORE, 1) -- hot at the root, red at the tip
					d:cone(up, 0.27 * h, h * 1.35, CORE:Lerp(EMBER, 0.6), 1)
					d:cone(up, 0.17 * h, h * 1.95, EMBER, 1)
				end
			end
		end
		d:light((head * CFrame.new(0, 2.6, 0.2)).Position, color, 12 + 18 * hot, (0.5 + 3 * hot) * c.power)
	end)
	-- the book: fire that licks out between the covers and up under the chin
	s:aura(function(d, t, c)
		local live = alive(c)
		if live <= 0.02 then
			return
		end
		local book: CFrame = c.bone("Book")
		local n = if d.low then 2 else 4
		for i = 1, n do
			local x = (t * 1.5 + i / n) % 1
			local side = math.sin(i * 2.6 + t * 2.2) * 0.3
			local p = (book * CFrame.new(side, -0.35 + 1.5 * x, -0.62 - 0.12 * math.sin(i + t * 3))).Position
			local w = 0.42 * (1 - x) * live
			d:ball(CFrame.new(p), Vector3.new(w, w * 2.1, w), if x < 0.35 then CORE elseif x < 0.7 then FLAME else EMBER, 0.95 * (1 - x * x))
		end
		d:light((book * CFrame.new(0, 0, -1.2)).Position, FLAME, 11, (1.3 + 0.4 * math.sin(t * 11)) * live * c.power)
	end)
	-- leaves peel off the train, curl, and burn up on the way
	s:aura(function(d, t, c)
		local live = alive(c)
		local n = if d.low then 3 else 7
		for i = 1, n do
			local own = t * 0.42 + i / n
			local x, k = own % 1, math.floor(own)
			local from: Vector3 = (c.bone(if i % 2 == 0 then "Train2" else "Train4") * CFrame.new((Ease.rand(k + i) - 0.5) * 1.6, 0.4, 0.6)).Position
			local p = from + Vector3.new(math.sin(t * 1.7 + i * 2) * 0.6 * x, 3.4 * x, math.cos(t * 1.3 + i) * 0.6 * x)
			local w = 0.42 * (1 - x) ^ 0.6 * c.power * live
			if w > 0.03 then
				local turn = CFrame.new(p) * CFrame.Angles(t * 2.4 + i, t * 1.8 + i * 2, i)
				d:box(turn, Vector3.new(w, 0.04, w * 1.35), PAGE:Lerp(SOOT, math.min(1, x * 1.7)), 1, "smooth")
				d:box(turn * CFrame.new(0, 0, w * 0.7), Vector3.new(w, 0.06, w * 0.3), EMBER:Lerp(CORE, 0.5 + 0.5 * math.sin(t * 9 + i)), 1)
			end
		end
	end)
	-- the ground under it is burnt through: a black patch with a live edge, and smoke that crawls
	s:aura(function(d, t, c)
		local live = alive(c)
		local root: CFrame = c.root
		local floor = root * CFrame.new(0, 0.06, 0.7) * CFrame.Angles(0, t * 0.25, 0)
		d:disc(floor, 2.5, INK, 0.55 * c.power)
		if live > 0.02 then
			for i = 0, if d.low then 2 else 4 do
				d:ring(floor * CFrame.new(0, 0.03, 0) * CFrame.Angles(0, i * 1.32 + 0.3 * math.sin(t + i), 0), 2.4 + 0.12 * math.sin(t * 3 + i * 2), 0.16, EMBER:Lerp(FLAME, 0.5 + 0.5 * math.sin(t * 4 + i)), 0.9 * live * c.power, 46)
			end
		end
		if not d.low then
			local tail: Vector3 = (c.bone("Train5") * CFrame.new(0, 0, 0.9)).Position
			for i = 1, 6 do
				local x = (t * 0.5 + i / 6) % 1
				local a = i * 2.4
				d:ball(Vector3.new(tail.X + math.cos(a) * 1.1 * x, tail.Y * (1 - x) + (root.Position.Y + 0.4) * x + 0.6 * x, tail.Z + math.sin(a) * 0.7 * x + 0.3 * x), 0.5 + 0.8 * x, if i % 2 == 0 then SOOT else INK, 0.5 * (1 - x) * c.power, "smooth")
			end
		end
	end)
end
