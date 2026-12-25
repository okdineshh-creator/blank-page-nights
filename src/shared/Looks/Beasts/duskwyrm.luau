--!strict
-- Duskwyrm, rank SS: it wrote the first evening. It has been angry about every morning since.
-- Habit: it carries the night between its horns. When it looks at you, the stars on its wings go out one after another.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Grim = require(script.Parent.Shared.Grim)
local Ease, Legs = Kit.Ease, Kit.Legs

local VIOLET, PALE, GOLD, LIGHT, NIGHT = Color3.fromHex("8E75FF"), Color3.fromHex("D9CCFF"), Color3.fromHex("FFC24A"), Color3.fromHex("FFF0C0"), Color3.fromHex("120D26")
local UP = Vector3.new(0, 1, 0)

return function(s: Kit.Builder)
	s:palette({
		hide = "2B2838", dark = "211F2C", scale = "3A3450", belly = "463A66", rim = "FFB52E", bone = "DDD6C6", old = "AFA796", claw = "E6DFCF", void = "08060F",
		night = "2C2358", web = "3C2F78", violet = "8E75FF", pale = "D9CCFF", gold = "FFB52E", light = "FFF0C0", arm = "4B4460",
	})
	s:grain({ hide = "hide", dark = "hide", scale = "slate", belly = "slate", bone = "limestone", old = "limestone", claw = "limestone", arm = "hide" })
	s.info.side = 0.5
	local N: any = { mat = "neon", shadow = false, line = false }
	local N2: any = { mat = "neon", shadow = false, line = false, d = 2 }
	local N3: any = { mat = "neon", shadow = false, line = false, d = 3 }

	s:bone("Body", "Root", { 0, 4.6, 0.4 })
	s:bone("Chest", "Body", { 0, 0.3, -1.6 })
	s:bone("Hips", "Body", { 0, -0.1, 1.9 })
	local NECK = { { 0, 0.8, -1.0 }, { 0, 1.0, -0.72 }, { 0, 1.18, -0.3 }, { 0, 1.1, -0.44 }, { 0, 0.72, -0.96 } }
	for i, at in NECK do
		s:bone(`Neck{i}`, if i == 1 then "Chest" else `Neck{i - 1}`, at)
	end
	s:bone("Head", "Neck5", { 0, 0.3, -0.98 })
	s:bone("Jaw", "Head", { 0, -0.3, -0.36 })

	-- a plate of armour with a thin gold edge, its flat side out
	local function plate(bone: string, a: { number }, b: { number }, wide: number, color: string, out: { number }, d: number, gold: boolean?)
		Grim.blade(s, bone, a, b, wide, 0.24, color, { d = d }, out)
		if gold then
			local n = Vector3.new(out[1], out[2], out[3]).Unit * -0.07
			local long = Vector3.new(b[1] - a[1], b[2] - a[2], b[3] - a[3]) * 0.07
			Grim.blade(s, bone, { a[1] + n.X, a[2] + n.Y, a[3] + n.Z }, { b[1] + n.X + long.X, b[2] + n.Y + long.Y, b[3] + n.Z + long.Z }, wide * 1.12, 0.1, "rim", { mat = "neon", shadow = false, line = false, d = d }, out)
		end
	end

	-- ───── a body like a long black sentence ─────
	s:ball("Chest", { 3.1, 3.1, 3.2 }, { 0, 0, 0.1 }, "hide")
	s:ball("Body", { 2.0, 2.2, 3.4 }, { 0, 0.02, 0.2 }, "dark")
	s:ball("Hips", { 2.6, 2.5, 2.8 }, { 0, 0.06, 0.1 }, "hide")
	for i = 0, 2 do
		plate("Chest", { 0, -0.1 + 0.62 * i, -1.5 - 0.06 * i }, { 0, -1.8 + 0.62 * i, -0.86 - 0.42 * i }, 2.5 - 0.2 * i, if i == 1 then "arm" else "belly", { 0, -0.42 + 0.12 * i, -1 }, if i == 1 then 2 else 1, i == 2)
	end
	for i = 0, 3 do
		s:box("Body", { 1.3, 0.24, 0.86 }, { 0, -1.02 + 0.05 * i, -0.9 + 0.74 * i }, "belly", { rot = { 9, 0, 0 }, d = if i % 2 == 0 then 2 else 3 })
	end
	for i = 0, 2 do
		local tall = 1.5 - 0.16 * i
		Grim.blade(s, "Body", { 0, 0.8 - 0.06 * i, -0.8 + 1.15 * i }, { 0, 0.8 + tall - 0.06 * i, 0.3 + 1.15 * i }, 0.9, 0.14, if i == 1 then "bone" else "scale", { d = if i == 1 then 1 else 2 }, { 1, 0, 0 })
	end
	s:mirror(function(side)
		-- ribs show through, and its own handwriting behind them
		for i = 0, 2 do
			Grim.thorn(s, "Body", { side * 0.66, 0.86, -0.7 + 0.8 * i }, { side * 0.98, -0.66, -0.96 + 0.8 * i }, 0.34, "scale", { d = if i == 1 then 1 else 2 }, 0.5, { side, 0, 0 })
		end
		-- shoulder and hip in black armour, one gold letter on each
		plate("Chest", { side * 1.1, 1.45, -1.2 }, { side * 2.24, -0.5, 1.3 }, 2.2, "scale", { side, 0.42, -0.12 }, 1, true)
		plate("Chest", { side * 1.3, 0.5, -1.5 }, { side * 1.9, -1.35, 0.1 }, 1.5, "arm", { side, 0.2, -0.5 }, 1)
		plate("Hips", { side * 0.96, 1.2, -1.1 }, { side * 2.1, -0.5, 1.5 }, 2.0, "scale", { side, 0.45, 0 }, 1, true)
		Grim.letter(s, "Chest", CFrame.lookAt(Vector3.new(side * 1.56, 0.84, -0.42), Vector3.new(side * 9.6, 4.2, -1.4)), 3, 0.92, "gold", N)
		Grim.letter(s, "Hips", CFrame.lookAt(Vector3.new(side * 1.44, 0.66, -0.3), Vector3.new(side * 9.5, 4.3, -0.3)), 6, 0.8, "gold", N2)
		Grim.thorn(s, "Chest", { side * 0.8, 1.0, -0.6 }, { side * 1.7, 1.7, 0.6 }, 0.6, "bone", { d = 2 }, 0.6)
	end)
	-- ───── neck ─────
	do
		local thick = { 1.62, 1.36, 1.16, 1.02, 0.92 }
		for i = 1, 5 do
			local to = if i < 5 then NECK[i + 1] else { 0, 0.3, -0.98 }
			local name = `Neck{i}`
			local back = if i == 1 then { 0, -0.5, 0.5 } else { 0, 0, 0 }
			s:curve(name, { { back[1], back[2], back[3], thick[i] * 1.12 }, { 0, to[2] * 0.5, to[3] * 0.5, thick[i] }, { 0, to[2], to[3], thick[i] * 0.88 } }, 2, if i % 2 == 0 then "dark" else "hide", { long = 1.7 })
			-- the throat: plates that slide over each other, the lower edge out
			local way = Vector3.new(0, to[2], to[3])
			local front = Vector3.new(0, to[3], -to[2]).Unit
			for k = 0, 1 do
				local top = way * (0.62 + 0.5 * k) + front * thick[i] * 0.4
				local low = way * (-0.22 + 0.5 * k) + front * thick[i] * 0.66
				Grim.blade(s, name, { 0, top.Y, top.Z }, { 0, low.Y, low.Z }, thick[i] * 1.16, 0.16, if k == 0 then "belly" else "arm", { d = if k == 0 then 1 else 2 }, { 0, front.Y, front.Z })
			end
			-- quills down its back
			local long = 1.7 - 0.18 * i
			Grim.blade(s, name, { 0, to[2] * 0.4 + 0.1, to[3] * 0.4 + thick[i] * 0.3 }, { 0, to[2] * 0.4 + long * 0.7, to[3] * 0.4 + long }, 0.52, 0.12, "bone", { d = if i % 2 == 1 then 1 else 2 }, { 1, 0, 0 })
			s:mirror(function(side)
				-- side plates that point back and down, one over the next
				local r = thick[i] * 0.52
				Grim.blade(s, name, { side * r * 0.86, to[2] * 0.95, to[3] * 0.7 + r * 0.1 }, { side * (r + 0.2), to[2] * 0.1 - 0.3, to[3] * 0.1 + r + 0.3 }, thick[i] * 0.84, 0.14, if i % 2 == 0 then "scale" else "arm", { d = if i < 4 then 1 else 2 }, { side, 0.1, 0.2 })
			end)
		end
	end

	-- ───── the mask: a skull older than the animal behind it ─────
	s:ball("Head", { 1.2, 0.98, 1.3 }, { 0, 0.14, 0.1 }, "dark")
	s:ball("Head", { 1.16, 0.7, 1.3 }, { 0, 0.3, -0.24 }, "bone")
	s:ball("Head", { 0.82, 0.56, 1.7 }, { 0, 0.1, -1.1 }, "bone", { rot = { -9, 0, 0 } })
	Grim.thorn(s, "Head", { 0, 0.36, -0.5 }, { 0, 0.1, -2.16 }, 0.44, "old", nil, 0.6, { 0, 1, 0 })
	Grim.thorn(s, "Head", { 0, 0.0, -1.7 }, { 0, -0.62, -2.12 }, 0.36, "bone", nil, 0.7, { 1, 0, 0 })
	s:mirror(function(side)
		s:ball("Head", { 0.42, 0.34, 0.6 }, { side * 0.42, 0.22, -0.68 }, "void", { rot = { 0, side * -16, side * -14 } })
		s:ball("Head", { 0.16, 0.13, 0.36 }, { side * 0.52, 0.22, -0.72 }, "gold", { mat = "neon", shadow = false, line = false, rot = { 0, side * -18, 0 } })
		s:ball("Head", { 0.12, 0.12, 0.3 }, { side * 0.24, 0.2, -1.72 }, "void", { d = 3 })
		-- brow, cheek, and a row of spines that lie back
		Grim.thorn(s, "Head", { side * 0.26, 0.5, -0.9 }, { side * 0.9, 0.74, 0.3 }, 0.34, "bone", nil, 0.6, { 0, 1, 0 })
		Grim.thorn(s, "Head", { side * 0.5, -0.06, -0.2 }, { side * 1.24, -0.12, 1.0 }, 0.4, "bone", nil, 0.5, { 0, 1, 0 })
		Grim.thorn(s, "Head", { side * 0.46, -0.26, 0 }, { side * 0.96, -0.66, 0.9 }, 0.3, "old", { d = 2 }, 0.5, { 0, 1, 0 })
		for i = 0, 3 do
			Grim.thorn(s, "Head", { side * (0.36 - 0.04 * i), -0.1, -0.8 - 0.3 * i }, { side * (0.38 - 0.04 * i), -0.56 + 0.08 * (i % 2), -0.88 - 0.3 * i }, 0.16, "claw", { d = if i % 2 == 0 then 1 else 3 })
		end
		-- horns that bend towards each other, as if to hold something
		s:curve("Head", { { side * 0.42, 0.46, 0.2, 0.46 }, { side * 1.24, 0.94, 0.86, 0.42 }, { side * 1.78, 2.0, 1.24, 0.36 }, { side * 1.62, 3.2, 1.1, 0.27 }, { side * 0.96, 4.1, 0.74, 0.18 }, { side * 0.3, 4.5, 0.44, 0.06 } }, 6, { "old", "old", "bone", "bone", "bone", "claw" }, { long = 1.6 })
		Grim.thorn(s, "Head", { side * 1.66, 1.7, 1.16 }, { side * 2.5, 2.0, 1.7 }, 0.26, "old", { d = 2 })
		Grim.thorn(s, "Head", { side * 1.7, 2.8, 1.16 }, { side * 2.3, 3.6, 1.5 }, 0.22, "bone", { d = 2 })
	end)
	s:bone("Moon", "Head", { 0, 2.44, 1.06 })
	s:cyl("Moon", 2.5, 0.1, { 0, 0, 0.12 }, "gold", { rot = { 90, 0, 0 }, mat = "neon", shadow = false, line = false })
	s:ball("Moon", { 2.1, 2.1, 1.2 }, { 0, 0, 0 }, "void", { line = false })
	s:socket("Moon", "Moon", { 0, 0, 0 })
	-- lower jaw
	s:ball("Jaw", { 0.6, 0.32, 1.7 }, { 0, -0.12, -0.7 }, "old", { rot = { -6, 0, 0 } })
	Grim.thorn(s, "Jaw", { 0, -0.2, -0.9 }, { 0, -0.8, -1.5 }, 0.34, "old", { d = 2 }, 0.6, { 1, 0, 0 })
	s:ball("Jaw", { 0.4, 0.14, 1.1 }, { 0, 0.02, -0.56 }, "violet", N2)
	s:mirror(function(side)
		Grim.thorn(s, "Jaw", { side * 0.2, -0.06, -1.34 }, { side * 0.24, 0.42, -1.46 }, 0.16, "claw")
		Grim.thorn(s, "Jaw", { side * 0.24, -0.06, -0.86 }, { side * 0.28, 0.32, -0.94 }, 0.14, "claw", { d = 2 })
		Grim.thorn(s, "Jaw", { side * 0.24, -0.14, 0 }, { side * 0.6, -0.7, 0.5 }, 0.26, "scale", { d = 3 })
	end)

	-- ───── a tail that ends in a pen ─────
	local tail = s:chain("Tail", "Hips", 8, { 0, 0.1, 1.2 }, { 0, -0.24, 1.42 })
	for i, name in tail do
		local th = 1.5 - 0.155 * i
		s:curve(name, { { 0, 0, -0.2, th * 1.1 }, { 0, -0.12, 0.7, th }, { 0, -0.24, 1.42, th * 0.88 } }, if i < 4 then 2 else 1, if i % 2 == 0 then "dark" else "hide", { long = 1.7 })
		if i < 8 then
			Grim.blade(s, name, { 0, th * 0.3, 0.1 }, { 0, th * 0.4 + 0.8 - 0.05 * i, 1.3 }, 0.44, 0.1, if i % 2 == 1 then "bone" else "scale", { d = if i % 2 == 1 then 1 else 2 }, { 1, 0, 0 })
		end
	end
	local nib = tail[8]
	Grim.blade(s, nib, { 0, -0.24, 1.1 }, { 0, -0.5, 5.0 }, 1.9, 0.26, "bone", nil, { 0, 1, 0 })
	Grim.blade(s, nib, { 0, 0.0, 1.9 }, { 0, -0.34, 4.8 }, 0.14, 0.1, "gold", N, { 0, 1, 0 })
	s:ball(nib, { 0.42, 0.2, 0.42 }, { 0, -0.12, 2.3 }, "void", { d = 2 })
	s:mirror(function(side)
		Grim.thorn(s, nib, { side * 0.3, -0.24, 1.3 }, { side * 1.3, -0.1, 0.2 }, 0.4, "old", { d = 2 }, 0.5, { 0, 1, 0 })
	end)
	s:socket("Nib", nib, { 0, -0.5, 4.8 })
	s:trail(nib, { -0.5, -0.3, 2.6 }, { 0, -0.5, 4.9 }, "violet")

	-- ───── wings: a sheet of night each ─────
	local both = {} :: { Grim.Wings }
	s:mirror(function(side, L)
		both[if side < 0 then 1 else 2] = Grim.wing(s, "Chest", side, L, {
			root = { 0.8, 0.9, 0.6 }, sweep = 20, tilt = 8, thick = 0.5, bone = "arm", quill = "old", skin = "night", web = "web", claw = "claw", scallop = 0.74,
			arm = { 50, 3.2 }, fore = { 22, 4.1 }, fingers = { { 38, 6.6 }, { 70, 7.9 }, { 100, 7.6 }, { 130, 6.6 }, { 160, 5.2 } },
			shut = { 128, 6, 196, 190, 184, 178, 172 }, hem = { 0.4, -2.6, 1.0 },
		})
		-- stars
		local fore = both[if side < 0 then 1 else 2].fore
		local wrist = Vector3.new(side * math.sin(math.rad(22)), math.cos(math.rad(22)), 0) * 4.1
		for i, one in { { 1, 54, 4.6, 0.26 }, { 2, 84, 5.0, 0.34 }, { 2, 78, 2.8, 0.2 }, { 3, 112, 4.4, 0.24 }, { 4, 146, 3.4, 0.3 } } do
			local a = math.rad(one[2])
			s:ball(`Fin{L}{one[1]}`, { one[4], one[4], 0.16 }, { side * math.sin(a) * one[3], math.cos(a) * one[3], 0.02 }, if i % 2 == 0 then "light" else "gold", if i % 2 == 0 then N2 else N)
		end
		Grim.letter(s, fore, CFrame.new(wrist.X * 0.5, wrist.Y * 0.5, -0.26), 5, 1.0, "violet", N3)
	end)

	-- ───── legs ─────
	local legs = {} :: { [string]: any }
	local function claws(bone: string, at: Vector3, size: number)
		for i = -1, 1 do
			Grim.thorn(s, bone, { at.X + i * 0.32 * size, at.Y + 0.24 * size, at.Z }, { at.X + i * 0.52 * size, at.Y - 0.02, at.Z - 1.1 * size }, 0.34 * size, "claw", { d = if i == 0 then 1 else 2 })
		end
		Grim.thorn(s, bone, { at.X, at.Y + 0.3 * size, at.Z + 0.3 }, { at.X, at.Y, at.Z + 0.9 * size }, 0.26 * size, "claw", { d = 3 })
	end
	s:mirror(function(side, L)
		local f = "LegF" .. L
		s:bone(f, "Chest", { side * 1.5, -0.4, 0 })
		s:curve(f, { { side * -0.1, 0.6, 0, 1.6 }, { side * 0.26, -0.7, 0.26, 1.16 }, { side * 0.3, -1.9, 0.4, 0.74 } }, 2, "hide", { long = 1.7 })
		plate(f, { side * 0.72, 0.1, -0.1 }, { side * 0.78, -2.0, 0.7 }, 1.24, "arm", { side, 0.1, -0.2 }, 1)
		Grim.thorn(s, f, { side * 0.3, -1.5, 0.5 }, { side * 0.56, -0.9, 2.0 }, 0.44, "bone", { d = 1 })
		s:bone(f .. "b", f, { side * 0.3, -1.9, 0.4 })
		s:curve(f .. "b", { { 0, 0, 0, 0.8 }, { 0, -1.2, -0.2, 0.6 }, { 0, -2.3, -0.42, 0.62 } }, 2, "scale", { long = 1.6 })
		plate(f .. "b", { 0, 0.1, -0.42 }, { 0, -1.9, -0.66 }, 0.74, "bone", { 0, 0.1, -1 }, 2)
		claws(f .. "b", Vector3.new(0, -2.5, -0.5), 1.25)
		legs[f] = { low = f .. "b", foot = { 0, -2.52, -0.5 } }
		local h = "LegB" .. L
		s:bone(h, "Hips", { side * 1.26, -0.1, 0.2 })
		s:curve(h, { { side * -0.1, 0.5, 0.1, 1.8 }, { side * 0.24, -0.6, -0.36, 1.4 }, { side * 0.28, -1.5, -0.7, 0.86 } }, 2, "hide", { long = 1.7 })
		plate(h, { side * 0.78, 0.3, 0.3 }, { side * 0.8, -1.6, -0.9 }, 1.3, "arm", { side, 0.1, 0 }, 1)
		s:bone(h .. "b", h, { side * 0.28, -1.5, -0.7 })
		s:curve(h .. "b", { { 0, 0.04, 0, 0.86 }, { 0, -0.8, 0.86, 0.6 }, { 0, -1.7, 0.8, 0.5 }, { 0, -2.5, 0.5, 0.6 } }, 3, "scale", { long = 1.6 })
		claws(h .. "b", Vector3.new(0, -2.74, 0.4), 1.3)
		legs[h] = { low = h .. "b", foot = { 0, -2.76, 0.4 } }
	end)

	s:socket("Mouth", "Head", { 0, -0.3, -1.9 })
	s:socket("ClawL", "LegFLb", { 0, -2.4, -0.8 })
	s:socket("ClawR", "LegFRb", { 0, -2.4, -0.8 })
	s:socket("Crown", "Moon", { 0, 1.4, 0 })
	s:socket("Heart", "Chest", { 0, 0, -0.8 })

	-- ───── how it moves ─────
	local function serpent(waves: { any }, neck: number, tailMuch: number, period: number): { any }
		for i = 1, 5 do
			table.insert(waves, { `Neck{i}`, "ry", neck * (0.6 + 0.14 * i), period, -0.08 * i })
			table.insert(waves, { `Neck{i}`, "rx", neck * 0.5, period * 0.5, -0.1 * i })
		end
		for i = 1, 8 do
			table.insert(waves, { `Tail{i}`, "ry", tailMuch * (0.5 + 0.1 * i), period, -0.09 * i })
			table.insert(waves, { `Tail{i}`, "rx", tailMuch * 0.26, period * 0.7, -0.07 * i })
		end
		return waves
	end
	-- one row for the neck: { time, bend back, look } spread over five bones
	local function neck(keys: { [string]: any }, list: { any }): { [string]: any }
		for i = 1, 5 do
			local out = {}
			for j, k in list do
				-- the first two bones carry the bend, the last two put the head level again
				local share = if i <= 2 then 0.62 elseif i == 3 then 0.2 else -0.4
				out[j] = { k[1] + 0.012 * (i - 1), k[2] * share, (k[3] or 0) * 0.2, 0, e = k.e }
			end
			keys[`Neck{i}`] = out
		end
		return keys
	end
	local TUCK: { [string]: { any } } = {
		LegFL = { { 0, -0.1, 1.7, 1.1, free = 1 } }, LegFR = { { 0, 0.1, 1.7, 1.1, free = 1 } },
		LegBL = { { 0, -0.1, 1.3, 2.0, free = 1 } }, LegBR = { { 0, 0.1, 1.3, 2.0, free = 1 } },
	}
	local function clip(name: string, def: { [string]: any }, feet: { [string]: { any } }?)
		s:clip(name, Legs.plant(s, legs, def, feet))
	end
	clip("idle", {
		length = 9, loop = true, faces = { { 0, "open" }, { 3.1, "blink" }, { 3.24, "open" } },
		waves = serpent({ { "Body", "y", 0.09, 4.5 }, { "Chest", "rx", 1.2, 4.5, 0.1 }, { "Moon", "y", 0.12, 3 }, { "WingL", "rz", -2.4, 4.5, 0.1 }, { "WingR", "rz", 2.4, 4.5, 0.1 } }, 2.4, 4.4, 9),
		keys = Grim.wings(neck({
			Body = { { 0, 0, 0, 0 }, { 6.0, -2, 0, 0, y = -0.2 }, { 6.5, 4, 0, 0, y = 0.2, e = "out" }, { 7.6, 3, 0, 0, y = 0.1 }, { 9, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 1.0, 2, 24, 0 }, { 2.4, 2, 26, 0 }, { 3.2, 0, -20, 0 }, { 4.8, 0, -22, 0 }, { 5.8, -8, 0, 0 }, { 6.5, 12, 0, 0, e = "out" }, { 7.6, 10, 0, 0 }, { 9, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 6.1, 0, 0, 0 }, { 6.5, -30, 0, 0, e = "out" }, { 7.5, -24, 0, 0 }, { 8.1, 0, 0, 0 }, { 9, 0, 0, 0 } },
			-- the tail lies round to one side, its nib beside the hind foot, never hanging between the legs
			Tail1 = { { 0, -10, 26, 0 } }, Tail2 = { { 0, -4, 18, 0 } }, Tail3 = { { 0, 2, 14, 0 } }, Tail4 = { { 0, 4, 12, 0 } }, Tail5 = { { 0, 4, 10, 0 } }, Tail6 = { { 0, 2, 8, 0 } },
		}, { { 0, 0, 0 }, { 1.0, -4, 60 }, { 2.4, -4, 64 }, { 3.4, -6, -54 }, { 4.8, -6, -58 }, { 5.9, -16, 0 }, { 6.5, 22, 0, e = "out" }, { 7.6, 18, 0 }, { 9, 0, 0 } }),
			both, { { 0, 0.5, 14, 40 }, { 5.9, 0.42, 6, 44 }, { 6.5, 0.98, 30, 12, e = "out" }, { 7.6, 0.94, 26, 14 }, { 8.5, 0.5, 14, 40 }, { 9, 0.5, 14, 40 } }),
		cues = { { 6.4, "growl" } },
	})
	local W = 1.5
	clip("walk", {
		length = W, loop = true, faces = { { 0, "open" } },
		waves = serpent({ { "Body", "y", 0.14, W / 2, 0.1 }, { "Body", "rz", 2.6, W, 0.25 }, { "Chest", "ry", 5, W }, { "Hips", "ry", -5, W }, { "WingL", "rz", -4, W, 0.1 }, { "WingR", "rz", 4, W, 0.6 }, { "Moon", "y", 0.08, W } }, 3.4, 7, W * 2),
		keys = Grim.wings(neck({ Body = { { 0, 0, 0, 0, y = -0.2 } }, Tail1 = { { 0, -16, 0, 0 } }, Tail2 = { { 0, -8, 0, 0 } }, Tail4 = { { 0, 8, 0, 0 } }, Tail5 = { { 0, 8, 0, 0 } } }, { { 0, -14, 0 } }), both, { { 0, 0.42, 16, 44 } }),
		cues = { { 0.02, "stomp" }, { 0.77, "stomp" } },
	}, { LegFL = Legs.pace(W, 0, 1.5, 0.8, 0.6), LegBR = Legs.pace(W, 0.1, 1.5, 0.7, 0.6), LegFR = Legs.pace(W, 0.5, 1.5, 0.8, 0.6), LegBL = Legs.pace(W, 0.6, 1.5, 0.7, 0.6) })
	-- it does not run. It lifts off the page
	local R = 1.05
	clip("run", {
		length = R, loop = true, faces = { { 0, "angry" } }, cues = { { 0.12, "flap" } },
		waves = Grim.flap(serpent({ { "Body", "y", 0.5, R, 0.22 }, { "Body", "rx", 2.4, R, 0.1 } }, 3, 6, R * 2), both, 36, R),
		keys = Grim.wings(neck({ Body = { { 0, -9, 0, 0, y = 3.4 } }, Head = { { 0, 6, 0, 0 } }, Tail1 = { { 0, 8, 0, 0 } }, Tail2 = { { 0, 6, 0, 0 } } }, { { 0, -34, 0 } }), both, { { 0, 0.98, 8, 6 } }),
	}, TUCK)
	-- Dusk Breath: the neck goes back like a pen being dipped
	clip("attack", {
		length = 1.25, hit = 0.55, fade = 0.05, faces = { { 0, "angry" } }, cues = { { 0.2, "growl" }, { 0.55, "breath" } },
		waves = { { "Jaw", "rx", 1.6, 0.09 } },
		keys = Grim.wings(neck({
			Body = { { 0, 0, 0, 0 }, { 0.34, 9, 0, 0, y = 0.4, z = 0.9, e = "out" }, { 0.42, 10, 0, 0, y = 0.4, z = 0.95 }, { 0.55, -9, 0, 0, y = -0.4, z = -0.9, e = "in" }, { 0.9, -7, 0, 0, y = -0.3, z = -0.7 }, { 1.25, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.36, -22, 0, 0, e = "out" }, { 0.55, 14, 0, 0, e = "in" }, { 0.92, 12, 0, 0 }, { 1.25, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.44, -8, 0, 0 }, { 0.55, -46, 0, 0, e = "out" }, { 0.95, -40, 0, 0 }, { 1.1, -2, 0, 0, e = "in" }, { 1.25, 0, 0, 0 } },
		}, { { 0, 0, 0 }, { 0.34, 52, 0, e = "out" }, { 0.42, 55, 0 }, { 0.55, -74, 0, e = "in" }, { 0.92, -62, 0 }, { 1.25, 0, 0 } }),
			both, { { 0, 0.5, 14, 40 }, { 0.34, 0.95, 40, 24, e = "out" }, { 0.55, 0.86, -6, -14, e = "in" }, { 0.92, 0.8, 0, 0 }, { 1.25, 0.5, 14, 40 } }),
	}, { LegFR = { { 0, 0, 0, 0 }, { 0.12, 0, 0, 0 }, { 0.32, 0, 0.9, 0, free = 1 }, { 0.53, 0, 0, -1.4, free = 0, e = "in" }, { 0.95, 0, 0, -1.4 }, { 1.1, 0, 0.5, -0.6 }, { 1.23, 0, 0, 0 } } })
	-- Falling Night: it stands up and calls the stars by name. They come
	clip("special", {
		length = 2.1, hit = 0.9, fade = 0.06, faces = { { 0, "angry" } }, cues = { { 0.3, "roar" }, { 1.5, "stomp" } },
		waves = { { "Jaw", "rx", 2, 0.11 } },
		keys = Grim.wings(neck({
			Body = { { 0, 0, 0, 0 }, { 0.22, -6, 0, 0, y = -0.7, e = "out" }, { 0.62, 38, 0, 0, y = 1.5, z = 0.9, e = "out" }, { 1.25, 36, 0, 0, y = 1.4, z = 0.9 }, { 1.5, -9, 0, 0, y = -0.6, z = -0.3, e = "in" }, { 1.8, -5, 0, 0, y = -0.3 }, { 2.1, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.62, 20, 0, 0, e = "out" }, { 1.25, 22, 0, 0 }, { 1.5, -4, 0, 0, e = "in" }, { 2.1, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.36, -6, 0, 0 }, { 0.6, -46, 0, 0, e = "out" }, { 1.25, -40, 0, 0 }, { 1.5, -10, 0, 0 }, { 2.1, 0, 0, 0 } },
			Tail1 = { { 0, 0, 0, 0 }, { 0.62, -26, 0, 0, e = "out" }, { 1.25, -26, 0, 0 }, { 1.5, 6, 0, 0, e = "in" }, { 2.1, 0, 0, 0 } },
		}, { { 0, 0, 0 }, { 0.22, -24, 0 }, { 0.62, 18, 0, e = "out" }, { 1.25, 22, 0 }, { 1.5, -34, 0, e = "in" }, { 2.1, 0, 0 } }),
			both, { { 0, 0.5, 14, 40 }, { 0.22, 0.2, -4, 46 }, { 0.62, 1.05, 30, -4, e = "out" }, { 1.25, 1.02, 36, 2 }, { 1.5, 0.9, -22, -20, e = "in" }, { 2.1, 0.5, 14, 40 } }),
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.26, 0, 0, 0 }, { 0.6, 0, 1.6, -0.6, free = 1, e = "out" }, { 1.26, 0, 1.9, -0.7, free = 1 }, { 1.5, 0, 0, -0.6, free = 0, e = "in" }, { 1.8, 0, 0, -0.6 }, { 2.0, 0, 0.3, -0.2 }, { 2.1, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0 }, { 0.26, 0, 0, 0 }, { 0.64, 0, 1.1, -0.2, free = 1, e = "out" }, { 1.26, 0, 1.4, -0.3, free = 1 }, { 1.5, 0, 0, -0.6, free = 0, e = "in" }, { 1.84, 0, 0, -0.6 }, { 2.02, 0, 0.3, -0.2 }, { 2.1, 0, 0, 0 } },
	})
	-- The First Night: it opens its wings in front of the sun, takes it, and gives them what is left
	clip("ultimate", {
		length = 4.2, hit = 2.2, fade = 0.05, faces = { { 0, "angry" } }, cues = { { 0.5, "roar" }, { 1.15, "flap" }, { 1.75, "flap" }, { 2.2, "breath" }, { 3.05, "flap" }, { 3.4, "roar" } },
		waves = serpent({ { "Jaw", "rx", 1.4, 0.1 } }, 2, 5, 2.1),
		keys = Grim.wings(neck({
			Body = { { 0, -8, 0, 0, y = -1.0 }, { 0.6, 6, 0, 0, y = 0.2, e = "smooth" }, { 0.86, -6, 0, 0, y = -1.3 }, { 1.12, 26, 0, 0, y = 1.6, e = "out" }, { 1.5, 8, 0, 0, y = 0.4 }, { 1.8, 12, 0, 0, y = 0.9 }, { 2.06, 26, 0, 0, y = 1.2, e = "out" }, { 2.2, -26, 0, 0, y = -0.6, e = "in" }, { 2.8, -20, 0, 0, y = 0 }, { 3.08, 26, 0, 0, y = 1.4, e = "out" }, { 3.26, 28, 0, 0, y = 1.5 }, { 3.4, -20, 0, 0, y = -0.8, e = "in" }, { 4.2, -6, 0, 0 } },
			Head = { { 0, -14, 0, 0 }, { 0.6, 14, 0, 0, e = "out" }, { 1.5, 0, 0, 0 }, { 2.06, -16, 0, 0 }, { 2.2, 4, 0, 0, e = "in" }, { 2.8, 4, 0, 0 }, { 3.2, 24, 0, 0 }, { 3.4, 0, 0, 0, e = "in" }, { 4.2, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.42, -4, 0, 0 }, { 0.62, -44, 0, 0, e = "out" }, { 1.0, -30, 0, 0 }, { 1.2, -4, 0, 0 }, { 2.08, -8, 0, 0 }, { 2.2, -50, 0, 0, e = "out" }, { 2.82, -46, 0, 0 }, { 3.0, -8, 0, 0 }, { 3.2, -44, 0, 0, e = "out" }, { 3.5, -40, 0, 0 }, { 4.2, -8, 0, 0 } },
			Tail1 = { { 0, 0, 0, 0 }, { 1.12, -18, 0, 0 }, { 2.2, 22, 0, 0, e = "in" }, { 2.8, 18, 0, 0 }, { 3.2, -20, 0, 0 }, { 3.4, 20, 0, 0, e = "in" }, { 4.2, 0, 0, 0 } },
		}, { { 0, -40, 0 }, { 0.6, 18, 0, e = "out" }, { 0.9, 6, 0 }, { 1.5, -26, 0 }, { 2.06, 44, 0, e = "out" }, { 2.2, -40, 0, e = "in" }, { 2.8, -34, 0 }, { 3.2, 30, 0, e = "out" }, { 3.4, -40, 0, e = "in" }, { 4.2, -30, 0 } }),
			both, { { 0, 0.12, -8, 44 }, { 0.62, 1.04, 24, 0, e = "smooth" }, { 0.88, 1.06, 46, 6 }, { 1.14, 1, -34, -10, e = "in" }, { 1.44, 1, 38, 8 }, { 1.74, 1, -28, -8 }, { 2.05, 1.06, 44, 18, e = "out" }, { 2.2, 1, 4, -16, e = "in" }, { 2.8, 0.98, 8, -10 }, { 3.08, 1.06, 50, 20, e = "out" }, { 3.24, 1.06, 52, 22 }, { 3.4, 1, -24, -24, e = "in" }, { 4.2, 0.95, 6, 0 } }),
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.98, 0, 0, 0 }, { 1.2, 0, 1.4, 0.8, free = 1 }, { 4.2, 0, 1.6, 1.0, free = 1 } }, LegFR = { { 0, 0, 0, 0 }, { 1.0, 0, 0, 0 }, { 1.22, 0, 1.2, 0.6, free = 1 }, { 4.2, 0, 1.4, 0.8, free = 1 } },
		LegBL = { { 0, 0, 0, 0 }, { 1.02, 0, 0, 0 }, { 1.26, 0, 0.8, 1.6, free = 1 }, { 4.2, 0, 1.0, 1.9, free = 1 } }, LegBR = { { 0, 0, 0, 0 }, { 1.04, 0, 0, 0 }, { 1.28, 0, 0.6, 1.4, free = 1 }, { 4.2, 0, 0.9, 1.7, free = 1 } },
	})
	clip("hurt", {
		length = 0.7, fade = 0.04, faces = { { 0, "hurt" } },
		keys = Grim.wings(neck({ Body = { { 0, 0, 0, 0 }, { 0.1, 8, 6, 5, y = -0.3, z = 0.6, e = "out" }, { 0.7, 0, 0, 0 } }, Head = { { 0, 0, 0, 0 }, { 0.12, 20, -26, 14, e = "out" }, { 0.7, 0, 0, 0 } }, Jaw = { { 0, 0, 0, 0 }, { 0.12, -34, 0, 0, e = "out" }, { 0.7, 0, 0, 0 } } }, { { 0, 0, 0 }, { 0.12, 34, -40, e = "out" }, { 0.7, 0, 0 } }), both, { { 0, 0.5, 14, 40 }, { 0.12, 0.7, 34, 30, e = "out" }, { 0.7, 0.5, 14, 40 } }),
	})
	-- the wings come down first, then the neck, then the light between the horns
	clip("fall", {
		length = 2.0, hold = true, faces = { { 0, "hurt" }, { 1.4, "blink" } }, cues = { { 0.6, "stomp" }, { 1.35, "stomp" } },
		keys = Grim.wings(neck({
			Body = { { 0, 0, 0, 0 }, { 0.24, 12, 0, 0, y = 0.3, z = 0.5, e = "out" }, { 0.66, -6, 0, 7, y = -2.6, e = "in" }, { 2.0, -4, 0, 9, y = -2.8 } },
			Head = { { 0, 0, 0, 0 }, { 0.3, 24, 0, 0 }, { 0.9, 14, 0, 0 }, { 1.36, 16, 0, 16, e = "in" }, { 2.0, 16, 0, 16 } }, Jaw = { { 0, 0, 0, 0 }, { 0.26, -42, 0, 0, e = "out" }, { 1.0, -20, 0, 0 }, { 2.0, -8, 0, 0 } },
		}, { { 0, 0, 0 }, { 0.3, 40, 0, e = "out" }, { 0.9, 6, 20 }, { 1.36, -96, 30, e = "in" }, { 2.0, -98, 30 } }),
			both, { { 0, 0.5, 14, 40 }, { 0.26, 1, 40, 10, e = "out" }, { 0.72, 0.8, -38, 10, e = "in" }, { 2.0, 0.74, -42, 14 } }),
	}, { LegFL = { { 0, 0, 0, 0 }, { 0.66, -0.9, 0, -1.2 }, { 2.0, -0.9, 0, -1.2 } }, LegFR = { { 0, 0, 0, 0 }, { 0.66, 0.9, 0, -0.8 }, { 2.0, 0.9, 0, -0.8 } } })
	-- it lowers its head and lets you see the dark between its horns. Almost nobody has
	clip("happy", {
		length = 2.0, faces = { { 0, "happy" } },
		keys = Grim.wings(neck({ Body = { { 0, 0, 0, 0 }, { 0.6, -6, 0, 0, y = -0.7, e = "smooth" }, { 1.4, -6, 0, 0, y = -0.7 }, { 2.0, 0, 0, 0 } }, Head = { { 0, 0, 0, 0 }, { 0.6, -18, 0, 0, e = "smooth" }, { 1.0, -18, 0, 8 }, { 1.4, -18, 0, -6 }, { 2.0, 0, 0, 0 } } }, { { 0, 0, 0 }, { 0.6, -60, 0, e = "smooth" }, { 1.4, -60, 0 }, { 2.0, 0, 0 } }), both, { { 0, 0.5, 14, 40 }, { 0.6, 0.8, 4, 20 }, { 1.4, 0.8, 4, 20 }, { 2.0, 0.5, 14, 40 } }),
	})
	-- a blot on the floor. Two horns. Then it is evening
	clip("appear", {
		length = 2.2, fade = 0, faces = { { 0, "angry" } }, cues = { { 0.1, "growl" }, { 1.3, "roar" }, { 1.34, "flap" } },
		keys = Grim.wings(neck({
			Body = { { 0, 30, 0, 0, y = -14 }, { 0.5, 30, 0, 0, y = -9.6, e = "out" }, { 1.05, 14, 0, 0, y = 0.7, e = "smooth" }, { 1.24, -4, 0, 0, y = -0.7 }, { 1.4, 6, 0, 0, y = 0.2, e = "out" }, { 2.2, 0, 0, 0 } },
			Head = { { 0, 20, 0, 0 }, { 1.05, -10, 0, 0 }, { 1.4, 18, 0, 0, e = "out" }, { 1.85, 14, 0, 0 }, { 2.2, 0, 0, 0 } }, Jaw = { { 0, 0, 0, 0 }, { 1.22, -4, 0, 0 }, { 1.4, -46, 0, 0, e = "out" }, { 1.85, -38, 0, 0 }, { 2.2, 0, 0, 0 } },
		}, { { 0, 20, 0 }, { 1.05, -40, 0 }, { 1.4, 24, 0, e = "out" }, { 1.85, 18, 0 }, { 2.2, 0, 0 } }),
			both, { { 0, 0, -10, 46 }, { 1.2, 0, -10, 46 }, { 1.42, 1.06, 28, 0, e = "out" }, { 1.8, 0.98, 24, 8 }, { 2.2, 0.5, 14, 40 } }),
	}, {
		LegFL = { { 0, 0, 2.2, 0.8, free = 1 }, { 0.9, 0, 1.4, 0, free = 1 }, { 1.2, 0, 0, 0, free = 0, e = "in" } }, LegFR = { { 0, 0, 2.2, 0.8, free = 1 }, { 0.9, 0, 1.4, 0, free = 1 }, { 1.24, 0, 0, 0, free = 0, e = "in" } },
		LegBL = { { 0, 0, 1.4, 1, free = 1 }, { 0.8, 0, 1.0, 0, free = 1 }, { 1.1, 0, 0, 0, free = 0, e = "in" } }, LegBR = { { 0, 0, 1.4, 1, free = 1 }, { 0.8, 0, 1.0, 0, free = 1 }, { 1.12, 0, 0, 0, free = 0, e = "in" } },
	})

	-- ───── aura: a piece of night comes along wherever it goes ─────
	s:aura(function(d, t, c)
		local low = c.clip("fall")
		local power = c.power * (1 - (if low then Ease.at(low, 1.2, 1.9) else 0))
		if power < 0.03 then
			return
		end
		local rage = math.max(Grim.when(c, "special", 0.2, 0.7, 1.4, 2.0), Grim.when(c, "ultimate", 0.2, 0.7, 3.6, 4.1), Grim.when(c, "attack", 0.1, 0.45, 0.9, 1.2), Grim.when(c, "idle", 6.2, 6.6, 7.4, 8.0) * 0.6)
		-- the crown: a ring of gold round something that is not there
		local moon = c.socket("Moon")
		local breath = 0.5 + 0.5 * math.sin(t * 2.1)
		d:ring(moon * CFrame.new(0, 0, -0.1) * CFrame.Angles(math.pi / 2, 0, 0), 1.24 + 0.05 * breath, 0.16 + 0.1 * rage, GOLD, 0.95 * power)
		for i = 1, if d.low then 5 else 12 do
			local a = i / 12 * 2 * math.pi + t * 0.22
			local long = (0.36 + 0.4 * Ease.rand(i * 1.7) + 0.24 * math.sin(t * 3.1 + i * 2.1)) * (1 + 1.4 * rage)
			local out = moon * CFrame.Angles(0, 0, a)
			d:ball(out * CFrame.new(0, 1.3 + long * 0.5, 0.1), Vector3.new(0.13, long * 1.3, 0.1), if i % 3 == 0 then LIGHT else GOLD, 0.95 * power)
		end
		d:light(moon.Position, GOLD, 15 + 9 * rage, (1.0 + 0.3 * breath + 1.4 * rage) * power)
		-- night on the floor, with its own stars
		local floor = c.root * CFrame.new(0, 0.07, 0.6)
		local lands = if c.clip("ultimate") or c.clip("run") then 0 else 1
		for i = 1, (if d.low then 3 else 6) * lands do
			local a = i / 6 * 6.283 + 0.12 * math.sin(t * 0.7 + i)
			local r = 2.5 + 0.4 * math.sin(t * 0.9 + i * 1.7)
			d:disc(floor * CFrame.new(math.cos(a) * r, 0.004 * i, math.sin(a) * r * 1.4), 2.5 + 0.3 * math.sin(t + i), NIGHT, 0.74 * power)
		end
		for i = 1, (if d.low then 5 else 12) * lands do
			local a, r = i * 2.4, 4.6 * math.sqrt(i / 12)
			local shine = 0.5 + 0.5 * math.sin(t * 2.3 + i * 1.9)
			d:ball(floor * CFrame.new(math.cos(a) * r, 0.05, math.sin(a) * r * 1.35), Vector3.new(0.16, 0.05, 0.16) * (0.7 + 0.7 * shine), if i % 3 == 0 then PALE else GOLD, (0.4 + 0.6 * shine) * power)
		end
		-- ink that runs off it and never reaches the ground
		for i = 1, if d.low then 3 else 8 do
			local x = (t * 0.7 + i * 0.137) % 1
			local from = if i % 2 == 0 then c.bone(`Tail{1 + i % 6}`).Position else (c.bone(if i % 4 == 1 then "FinL3" else "FinR3") * CFrame.new(0, 2.4, 0)).Position
			d:ball(CFrame.new(from - UP * (0.6 + 2.6 * x * x)), Vector3.new(0.2, 0.7, 0.2) * (1 - 0.5 * x), if i % 3 == 0 then VIOLET else NIGHT, power * (1 - Ease.at(x, 0.7, 1)))
		end
		d:motes(c.root * CFrame.new(0, 0.4, 0), t, { n = if d.low then 6 else 16, radius = 5.4, height = 8, color = GOLD, size = 0.16, period = 3.2, alpha = 0.95 * power, spin = 0.3 })
		d:light(c.socket("Heart").Position, VIOLET, 18, (0.9 + 0.8 * rage) * power)
		if not d.low and (t % 1.2 < 0.6 or rage > 0.3) then
			d:emit("mist", c.bone("Tail3"), Vector3.new(1.4, 0.8, 4), 0.8, 0.5 * power, { NIGHT, Color3.fromHex("2C2358"), Color3.fromHex("4A3A8C") })
		end
	end)
	s:aura(function(d, t, c)
		local now = c.clip("appear")
		if now and now < 1.9 then
			local on = Ease.outCubic(Ease.at(now, 0, 0.5)) * (1 - Ease.at(now, 1.3, 1.9))
			for i = 1, if d.low then 5 else 11 do
				local a = i * 2.4
				d:disc(c.root * CFrame.new(math.cos(a) * 3.4 * on, 0.1 + 0.004 * i, math.sin(a) * 3.8 * on), (2.6 + 1.3 * Ease.rand(i * 3)) * on, NIGHT, on)
			end
			d:ring(c.root * CFrame.new(0, 0.14, 0), 1 + 9 * Ease.at(now, 1.28, 1.8), 0.7, GOLD, Ease.at(now, 1.26, 1.3) * (1 - Ease.at(now, 1.45, 1.85)))
			d:light(c.root.Position + UP * 3, VIOLET, 26, 2.2 * on)
		end
	end)
end
