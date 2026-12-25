--!strict
-- Veilstalker, Rare: a tall, thin hunter. The mist is its veil. It hangs from the antlers over its face, and only two things lift it:
-- its own two fingers, when it wants to look at you once more, and the blow.
-- Habit: it stands so still that you take it for one of the trees. Then the head tips to one side.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Grim = require(script.Parent.Shared.Grim)
local Tier = require(script.Parent.Shared.Tier)
local Ease, Legs = Kit.Ease, Kit.Legs

local hex = Color3.fromHex
local UP = Vector3.new(0, 1, 0)
local MIST: { Color3 } = { hex("54427C"), hex("33274F"), hex("1B142E"), hex("0C0916") }
local WISP: { Color3 } = { hex("6B52A0"), hex("33274F"), hex("151022") }
local FADE = { 0, 0.7, 0.5, 0 }

type Keys = { [string]: { any } }

return function(s: Kit.Builder)
	s:palette({
		hide = "3A3247", dark = "221C2D", bark = "655774", antler = "74677F", tip = "A996C2", claw = "8D7FA3", tooth = "BDB0CB", mane = "1C1726",
		veil = "1C152B", haze = "3A2C5A", eye = "E9DAFF", glow = "9A5BFF", void = "07050B", hoof = "221D2B",
	})
	s:grain({ hide = "hide", dark = "hide", bark = "bark", antler = "bark", tip = "limestone", claw = "slate", tooth = "limestone", veil = "weave", haze = "weave", hoof = "slate", mane = "hide" })
	s.info.side = 0.56
	s.info.line = "9A5BFF"
	local LIGHT: any = { mat = "neon", shadow = false, line = false }
	local LIGHT2: any = { mat = "neon", shadow = false, line = false, d = 2 }

	-- ───── a body like a dead tree: thin, dry, bent forward ─────
	s:bone("Hips", "Root", { 0, 3.95, 0.15 })
	s:ball("Hips", { 0.9, 0.72, 0.78 }, { 0, 0, 0 }, "hide")
	s:bone("Spine", "Hips", { 0, 0.3, 0 })
	s:curve("Spine", { { 0, -0.1, 0, 0.6 }, { 0, 0.55, 0.12, 0.48 }, { 0, 1.2, 0.02, 0.62 } }, 3, "dark", { long = 1.5 })
	for i = 0, 3 do
		Grim.thorn(s, "Spine", { 0, 0.08 + 0.34 * i, 0.16 }, { 0, 0.34 + 0.34 * i, 0.68 }, 0.17, "bark", { d = if i % 2 == 0 then 1 else 2 })
	end
	s:bone("Chest", "Spine", { 0, 1.2, 0 })
	s:ball("Chest", { 1.22, 1.34, 0.94 }, { 0, 0.32, 0.02 }, "hide")
	s:ball("Chest", { 0.86, 1.0, 0.5 }, { 0, 0.26, -0.28 }, "dark")
	s:mirror(function(side)
		Grim.thorn(s, "Hips", { side * 0.16, 0.26, -0.34 }, { side * 0.62, -0.12, 0.26 }, 0.26, "bark", nil, 0.5, { side, 0.4, 0 })
		s:curve("Spine", { { side * 0.32, -0.1, -0.12, 0.22 }, { side * 0.22, 0.6, -0.06, 0.15 }, { side * 0.44, 1.24, -0.08, 0.26 } }, 2, "hide", { long = 1.6, d = 2 })
		-- it breathes through three slits, and what comes out is mist
		for i = 0, 2 do
			s:ball("Chest", { 0.46 - 0.07 * i, 0.055, 0.1 }, { side * (0.34 - 0.03 * i), 0.5 - 0.23 * i, -0.47 + 0.05 * i }, "glow", { mat = "neon", shadow = false, line = false, rot = { 0, side * -18, side * -30 }, d = if i == 1 then 1 else 2 })
		end
		s:ball("Chest", { 0.6, 0.56, 0.58 }, { side * 0.7, 0.62, 0 }, "hide")
	end)
	-- a collar of black shards, like feathers that were never washed
	for i = 1, 9 do
		local a = math.rad(-128 + 32 * (i - 1))
		local x, z = math.sin(a), math.cos(a)
		local long = 1.25 + 0.4 * (i % 2)
		Grim.thorn(s, "Chest", { x * 0.36, 0.7, z * 0.26 }, { x * (0.5 + long * 0.72), 0.86 + 0.34 * z + 0.2 * (i % 2), z * (0.3 + long * 0.62) + 0.1 }, 0.36, if i % 2 == 0 then "mane" else "dark", { d = if i % 2 == 1 then 1 else 2 }, 0.4, { x, 1, z })
	end

	-- ───── neck and head ─────
	s:bone("Neck", "Chest", { 0, 0.86, -0.14 })
	s:curve("Neck", { { 0, -0.22, 0.12, 0.6 }, { 0, 0.42, -0.2, 0.44 }, { 0, 0.88, -0.5, 0.42 } }, 3, "dark", { long = 1.6 })
	for i = 0, 2 do
		Grim.thorn(s, "Neck", { 0, 0.7 - 0.36 * i, -0.36 + 0.16 * i }, { 0, 0.0 - 0.42 * i, -0.62 + 0.12 * i }, 0.26, "mane", { d = if i == 1 then 2 else 1 }, 0.5, { 0, 0, -1 })
	end
	s:bone("Head", "Neck", { 0, 0.88, -0.5 })
	s:ball("Head", { 0.66, 0.68, 0.92 }, { 0, 0.06, -0.04 }, "hide")
	s:ball("Head", { 0.42, 0.4, 1.26 }, { 0, -0.05, -0.78 }, "dark", { rot = { -8, 0, 0 } })
	s:ball("Head", { 0.2, 0.15, 0.32 }, { 0, -0.1, -1.36 }, "void", { d = 2 })
	Grim.blade(s, "Head", { 0, 0.42, 0.16 }, { 0, 0.08, -1.18 }, 0.52, 0.1, "bark", nil, { 0, 1, 0.2 })
	s:mirror(function(side)
		Grim.thorn(s, "Head", { side * 0.08, 0.2, -0.72 }, { side * 0.56, 0.44, 0.2 }, 0.2, "bark", nil, 0.55, { 0, 1, 0 })
		s:ball("Head", { 0.2, 0.22, 0.38 }, { side * 0.27, 0.08, -0.42 }, "void", { rot = { 0, side * -14, 0 } })
		s:ball("Head", { 0.1, 0.12, 0.3 }, { side * 0.345, 0.1, -0.44 }, "eye", { mat = "neon", shadow = false, line = false, rot = { 20, side * -14, 0 }, face = "open|happy|angry" })
		s:ball("Head", { 0.05, 0.05, 0.4 }, { side * 0.4, 0.2, -0.16 }, "glow", { mat = "neon", shadow = false, line = false, rot = { 22, side * -10, 0 } })
		s:ball("Head", { 0.08, 0.04, 0.26 }, { side * 0.345, 0.08, -0.44 }, "glow", { mat = "neon", shadow = false, line = false, rot = { 4, side * -14, 0 }, face = "blink|hurt" })
		Grim.blade(s, "Head", { side * 0.28, 0.2, 0.12 }, { side * 1.02, 0.06, 0.72 }, 0.34, 0.08, "hide", { d = 2 }, { 0, 1, 0 })
		Grim.thorn(s, "Head", { side * 0.26, -0.1, -0.06 }, { side * 0.46, -0.66, 0.24 }, 0.2, "mane", { d = 2 }, 0.5, { side, 0, 0 })
		for i = 0, 4 do
			Grim.thorn(s, "Head", { side * (0.19 - 0.02 * i), -0.18, -0.48 - 0.2 * i }, { side * (0.2 - 0.02 * i), -0.44 - 0.1 * (i % 2), -0.54 - 0.2 * i }, 0.085, "tooth", { d = if i % 2 == 1 then 1 else 2 })
		end
	end)
	s:bone("Jaw", "Head", { 0, -0.18, -0.14 })
	s:ball("Jaw", { 0.34, 0.15, 1.12 }, { 0, -0.08, -0.56 }, "hide", { rot = { -5, 0, 0 } })
	s:ball("Jaw", { 0.2, 0.06, 0.86 }, { 0, 0.0, -0.52 }, "glow", LIGHT2)
	Grim.thorn(s, "Jaw", { 0, -0.12, -0.7 }, { 0, -0.86, -0.42 }, 0.18, "mane", { d = 2 })
	s:mirror(function(side)
		for i = 0, 3 do
			Grim.thorn(s, "Jaw", { side * 0.14, -0.02, -0.42 - 0.2 * i }, { side * 0.15, 0.24 + 0.06 * (i % 2), -0.46 - 0.2 * i }, 0.075, "tooth", { d = if i == 1 then 1 else 2 })
		end
	end)

	-- ───── antlers: wide first, then up, like two hands that hold the mist ─────
	s:mirror(function(side, L)
		local crown = "Antler" .. L
		s:bone(crown, "Head", { side * 0.2, 0.32, 0.08 })
		s:curve(crown, { { 0, 0, 0, 0.3 }, { side * 0.7, 0.5, 0.26, 0.26 }, { side * 1.5, 0.86, 0.3, 0.22 }, { side * 2.16, 1.66, 0.06, 0.17 }, { side * 2.3, 2.8, -0.34, 0.07 } }, 7, { "bark", "antler", "antler", "antler", "antler", "tip", "tip" }, { long = 1.6 })
		local function twig(a: { number }, b: { number }, c: { number }?, d: number?)
			local m = { side * (a[1] * 0.5 + b[1] * 0.5) + side * 0.1, a[2] * 0.5 + b[2] * 0.5, a[3] * 0.5 + b[3] * 0.5 + 0.08 }
			s:curve(crown, { { side * a[1], a[2], a[3], 0.18 }, { m[1], m[2], m[3], 0.14 }, { side * b[1], b[2], b[3], 0.05 } }, 2, { "antler", "tip" }, { long = 1.7, d = d or 1 })
			if c then
				Grim.thorn(s, crown, m, { side * c[1], c[2], c[3] }, 0.11, "tip", { d = 2 })
			end
		end
		twig({ 0.3, 0.26, 0.12 }, { 0.5, 0.74, -1.1 }, { 0.2, 1.0, -0.6 })
		twig({ 0.72, 0.52, 0.26 }, { 0.56, 2.05, -0.16 }, { 0.16, 1.66, 0.1 })
		twig({ 1.18, 0.74, 0.3 }, { 1.16, 2.7, -0.2 }, { 0.8, 2.3, 0.2 })
		twig({ 1.66, 1.0, 0.24 }, { 1.72, 3.05, -0.36 }, { 1.4, 2.5, -0.5 }, 2)
		twig({ 2.0, 1.4, 0.14 }, { 3.0, 2.0, 0.2 }, { 2.9, 1.4, 0.4 })
		s:socket("Tip" .. L, crown, { side * 2.2, 2.4, -0.2 })
		-- shreds of the last wood it walked through
		for i, one in { { 1.42, 0.8, 0.3, 2.5, 0.42 }, { 2.16, 1.6, 0.08, 2.0, 0.34 } } do
			local name = `Shred{L}{i}`
			s:bone(name, crown, { side * one[1], one[2], one[3] })
			Grim.blade(s, name, { 0, 0.05, 0 }, { side * 0.1, -one[4], 0.16 }, one[5], 0.05, if i == 1 then "veil" else "haze", { a = if i == 1 then 0.86 else 0.62 }, { 0.3, 0, -1 })
		end
	end)

	-- ───── the veil. All of it hangs on one bone, so that it can be thrown back in one go ─────
	s:bone("Veil", "Head", { 0, 0.42, -0.02 })
	s:curve("Veil", { { -1.0, 0.16, 0.1, 0.07 }, { -0.56, 0.12, -0.72, 0.06 }, { 0, 0.08, -1.18, 0.06 }, { 0.56, 0.12, -0.72, 0.06 }, { 1.0, 0.16, 0.1, 0.07 } }, 4, "mane", { long = 1.4 })
	local cloth = {}
	for i, one in { { -0.92, 0.0, 2.3, 0.4 }, { -0.68, -0.52, 1.8, 0.34 }, { -0.14, -1.14, 2.5, 0.36 }, { 0.16, -1.12, 1.9, 0.34 }, { 0.7, -0.5, 2.4, 0.34 }, { 0.92, 0.0, 1.9, 0.4 } } do
		local name = `Veil{i}`
		s:bone(name, "Veil", { one[1], 0.12, one[2] })
		table.insert(cloth, name)
		Grim.blade(s, name, { 0, 0.03, 0 }, { one[1] * 0.16, -one[3], 0.14 }, one[4], 0.05, if i % 2 == 0 then "haze" else "veil", { a = if i % 2 == 0 then 0.66 else 0.88 }, { one[1] * 1.2, 0, -1 })
	end
	s:sway(cloth, { stiff = 44, damp = 4.2, lift = 46, wind = 13 })
	s:sway({ "ShredL1", "ShredL2", "ShredR1", "ShredR2" }, { stiff = 34, damp = 3.6, lift = 50, wind = 15 })

	-- ───── a cloak that is half cloth and half fog. It is open in front ─────
	local cloak = {}
	for i = 1, 9 do
		local a = math.rad((i - 5) * 31)
		local x, z = math.sin(a), math.cos(a)
		local name = `Cloak{i}`
		s:bone(name, "Chest", { x * 0.78, 0.62, z * 0.46 + 0.06 })
		table.insert(cloak, name)
		local long = 3.7 + 0.75 * (i % 3) - 0.9 * math.abs(math.sin(a)) ^ 3
		local thin = i % 2 == 0
		Grim.blade(s, name, { 0, 0.12, 0 }, { x * 0.75, -long, z * 0.9 + 0.12 }, if thin then 0.98 else 1.12, 0.06, if thin then "haze" else "veil", { a = if thin then 0.6 else 0.94, d = if thin then 2 else 1 }, { x, 0.24, z })
	end
	s:sway(cloak, { stiff = 34, damp = 4.2, lift = 42, wind = 11 })

	-- ───── arms that reach to its knees, and what they end in ─────
	s:mirror(function(side, L)
		local a, b, h = "Arm" .. L, "Arm" .. L .. "b", "Fing" .. L
		s:bone(a, "Chest", { side * 0.74, 0.6, 0 })
		s:curve(a, { { 0, 0.1, 0, 0.46 }, { side * 0.08, -0.8, 0.09, 0.33 }, { side * 0.1, -1.7, 0.06, 0.26 } }, 3, "hide", { long = 1.6 })
		s:bone(b, a, { side * 0.1, -1.72, 0.06 })
		Grim.thorn(s, b, { 0, 0.12, 0.02 }, { side * 0.06, 0.36, 0.72 }, 0.22, "bark")
		s:curve(b, { { 0, 0.02, 0, 0.29 }, { 0, -0.9, -0.05, 0.24 }, { 0, -1.86, -0.06, 0.17 } }, 3, "dark", { long = 1.6 })
		Grim.thorn(s, b, { side * 0.1, -0.2, 0.04 }, { side * 0.2, -1.6, 0.3 }, 0.18, "bark", { d = 2 }, 0.5, { side, 0, 0 })
		s:bone(h, b, { 0, -1.88, -0.06 })
		s:ball(h, { 0.38, 0.42, 0.24 }, { 0, -0.08, 0 }, "dark")
		for i = 1, 4 do
			local x = (i - 2.5) * 0.12
			local far = if i == 2 or i == 3 then 0.22 else 0
			s:curve(h, { { x, -0.2, 0, 0.13 }, { x * 1.9, -0.72 - far * 0.5, 0.07, 0.11 }, { x * 2.3, -1.1 - far, -0.06, 0.1 } }, 2, "dark", { long = 1.7, d = if i % 2 == 0 then 1 else 2 })
			Grim.thorn(s, h, { x * 2.3, -1.02 - far, -0.04 }, { x * 2.7, -1.86 - far, -0.42 }, 0.13, "claw")
		end
		Grim.thorn(s, h, { side * -0.14, -0.12, -0.04 }, { side * -0.5, -0.86, -0.36 }, 0.13, "claw")
		s:socket("Claw" .. L, h, { 0, -1.5, -0.24 })
	end)

	-- ───── legs that bend the other way ─────
	local legs = {} :: { [string]: any }
	s:mirror(function(side, L)
		local a, b = "Leg" .. L, "Leg" .. L .. "b"
		s:bone(a, "Hips", { side * 0.34, -0.15, 0 })
		s:curve(a, { { 0, 0.14, 0, 0.56 }, { side * 0.06, -0.8, -0.24, 0.43 }, { side * 0.06, -1.62, -0.34, 0.28 } }, 3, "hide", { long = 1.6 })
		s:bone(b, a, { side * 0.06, -1.62, -0.34 })
		Grim.thorn(s, b, { 0, -0.06, 0 }, { 0, 0.34, -0.42 }, 0.24, "bark", { d = 2 })
		s:curve(b, { { 0, 0.02, 0, 0.31 }, { 0, -0.55, 0.36, 0.23 }, { 0, -1.16, 0.52, 0.17 }, { 0, -1.92, 0.24, 0.16 } }, 4, { "hide", "dark", "dark", "dark" }, { long = 1.6 })
		Grim.thorn(s, b, { 0, -1.02, 0.46 }, { 0, -0.62, 1.0 }, 0.16, "bark")
		for _, toe in { -1, 1 } do
			Grim.thorn(s, b, { toe * 0.07, -1.9, 0.24 }, { toe * 0.13, -2.12, -0.36 }, 0.2, "hoof")
		end
		legs[a] = { low = b, foot = { 0, -2.18, 0.1 } }
	end)

	s:socket("Mouth", "Head", { 0, -0.22, -1.3 })
	s:socket("Heart", "Chest", { 0, 0.3, -0.4 })
	s:socket("Crown", "Head", { 0, 2.2, 0 })

	-- ───── how it moves ─────
	-- one arm: { time, forward, outward, bend, turn, f = fingers, e = }
	local function arm(keys: Keys, side: number, rows: { any }): Keys
		local a, b, f = {}, {}, {}
		for j, k in rows do
			local late = if j > 1 and j < #rows then 1 else 0
			a[j] = { k[1], k[2], side * -(k[5] or 0), side * k[3], e = k.e }
			b[j] = { k[1] + 0.03 * late, k[4], 0, 0, e = k.e }
			f[j] = { k[1] + 0.05 * late, k.f or 14, 0, 0, e = k.e }
		end
		local L = if side < 0 then "L" else "R"
		keys["Arm" .. L], keys["Arm" .. L .. "b"], keys["Fing" .. L] = a, b, f
		return keys
	end
	local function arms(keys: Keys, rows: { any }): Keys
		return arm(arm(keys, -1, rows), 1, rows)
	end
	local function clip(name: string, def: { [string]: any }, feet: { [string]: { any } }?)
		s:clip(name, Legs.plant(s, legs, def, feet))
	end
	local function rest(t: number, e: string?): any
		return { t, 12, 9, 26, 0, e = e }
	end

	local I = 7.2
	clip("idle", {
		length = I, loop = true, faces = { { 0, "open" } }, cues = { { 2.3, "breath" }, { 4.9, "mist" } },
		waves = { { "Chest", "rx", 1.6, 3.6 }, { "Hips", "y", 0.04, 3.6, 0.1 }, { "Spine", "rz", 1.6, 7.2 }, { "FingL", "rx", 8, 1.8 }, { "FingR", "rx", 6, 2.4, 0.4 }, { "Jaw", "rx", 1.2, 3.6 } },
		keys = arm(arm({
			Hips = { { 0, -5, 0, 0, y = -0.3 }, { 2.3, -5, 0, 0, y = -0.3 }, { 2.9, -5, -5, 3, x = 0.12, y = -0.34 }, { 4.2, -5, -5, 3, x = 0.12, y = -0.34 }, { 4.9, -5, 4, 0, y = -0.26 }, { 6.3, -5, 4, 0, y = -0.26 }, { I, -5, 0, 0, y = -0.3 } },
			Spine = { { 0, -10, 0, 0 } },
			Chest = { { 0, -16, 0, 0 }, { 2.3, -16, 0, 0 }, { 2.9, -18, -8, 0 }, { 4.1, -18, -8, 0 }, { 4.9, -11, 8, 0 }, { 6.2, -11, 8, 0 }, { I, -16, 0, 0 } },
			Neck = { { 0, 14, 0, 0 }, { 2.2, 14, 0, 0 }, { 2.36, 11, -14, 8, e = "back" }, { 3.9, 11, -17, 8 }, { 4.7, 14, -4, 0 }, { 6.2, 12, -4, 0 }, { I, 14, 0, 0 } },
			Head = { { 0, 9, 0, 0 }, { 2.2, 9, 0, 0 }, { 2.34, 7, -4, -30, e = "back" }, { 3.9, 7, -6, -33 }, { 4.6, 6, -4, 6 }, { 6.2, 4, -4, 8 }, { I, 9, 0, 0 } },
			Jaw = { { 0, -2, 0, 0 }, { 5.0, -2, 0, 0 }, { 5.4, -12, 0, 0 }, { 6.1, -10, 0, 0 }, { 6.4, -2, 0, 0 }, { I, -2, 0, 0 } },
			-- the finger lifts it, it looks, it lets go
			Veil = { { 0, 0, 0, 0 }, { 4.86, 0, 0, 0 }, { 5.3, 46, -10, 0 }, { 6.1, 50, -10, 0 }, { 6.3, 0, 0, 0, e = "in" }, { I, 0, 0, 0 } },
		}, -1, { rest(0), { 2.6, 16, 12, 34, 0, f = 26 }, { 4.2, 16, 12, 34, 0, f = 26 }, rest(5), rest(I) }), 1, {
			rest(0), rest(4.0), { 4.8, 92, 12, 96, 34, f = 30 }, { 5.3, 104, 12, 98, 34, f = 10 }, { 6.1, 104, 12, 98, 34, f = 10 }, { 6.5, 52, 14, 60, 10, f = 20 }, rest(I),
		}),
	})

	-- one step where you would need three
	local W = 1.5
	clip("walk", {
		length = W, loop = true, faces = { { 0, "open" } }, cues = { { 0.02, "step" }, { W / 2, "step" } },
		waves = {
			{ "Hips", "y", 0.1, W / 2, 0.2 }, { "Hips", "rz", 4, W, 0.2 }, { "Hips", "ry", 9, W }, { "Chest", "ry", -14, W, 0.03 }, { "Neck", "ry", 5, W, 0.03 }, { "Head", "rx", 2.4, W / 2, 0.3 },
			{ "ArmL", "rx", 17, W, 0.5 }, { "ArmR", "rx", 17, W, 0 }, { "ArmLb", "rx", 7, W, 0.4 }, { "ArmRb", "rx", 7, W, 0.9 },
		},
		keys = arms({ Hips = { { 0, -7, 0, 0, y = -0.46 } }, Spine = { { 0, -12, 0, 0 } }, Chest = { { 0, -15, 0, 0 } }, Neck = { { 0, 17, 0, 0 } }, Head = { { 0, 12, 0, 0 } }, Jaw = { { 0, -2, 0, 0 } } }, { rest(0) }),
	}, { LegL = Legs.pace(W, 0, 1.4, 0.8, 0.62), LegR = Legs.pace(W, 0.5, 1.4, 0.8, 0.62) })

	-- in a hurry it hardly touches the floor. The arms trail behind it, the fingers open
	local R = 0.76
	clip("run", {
		length = R, loop = true, fade = 0.12, faces = { { 0, "angry" } }, cues = { { 0.02, "mist" } },
		waves = { { "Hips", "y", 0.2, R / 2, 0.2 }, { "Hips", "ry", 10, R }, { "Chest", "ry", -12, R, 0.03 }, { "ArmL", "rx", 9, R, 0.5 }, { "ArmR", "rx", 9, R, 0 }, { "ArmL", "rz", 5, R / 2 }, { "ArmR", "rz", -5, R / 2 }, { "Head", "rx", 2, R / 2 } },
		keys = arms({ Hips = { { 0, -26, 0, 0, y = -0.66 } }, Spine = { { 0, -14, 0, 0 } }, Chest = { { 0, -14, 0, 0 } }, Neck = { { 0, 32, 0, 0 } }, Head = { { 0, 22, 0, 0 } }, Jaw = { { 0, -14, 0, 0 } }, Veil = { { 0, 24, 0, 0 } } }, { { 0, -44, 20, 14, 0, f = -10 } }),
	}, { LegL = Legs.pace(R, 0, 1.6, 1.0, 0.42), LegR = Legs.pace(R, 0.5, 1.6, 1.0, 0.42) })

	-- Out of the Mist: the veil flies up, and by then the claws are already through
	clip("attack", {
		length = 1.1, hit = 0.5, fade = 0.04, faces = { { 0, "angry" } }, cues = { { 0.3, "claw" }, { 0.46, "growl" } },
		keys = arm(arm({
			Hips = { { 0, -5, 0, 0, y = -0.3 }, { 0.26, -2, -32, 0, y = -0.5, z = 0.2 }, { 0.5, -16, 36, 0, y = -0.7, z = -0.6, e = "in" }, { 0.76, -14, 40, 0, y = -0.7, z = -0.6 }, { 1.1, -5, 0, 0, y = -0.3 } },
			Spine = { { 0, -10, 0, 0 }, { 0.26, 2, -14, 0 }, { 0.5, -18, 18, 0, e = "in" }, { 0.76, -16, 20, 0 }, { 1.1, -10, 0, 0 } },
			Chest = { { 0, -16, 0, 0 }, { 0.28, 4, -38, -10 }, { 0.5, -20, 34, 12, e = "in" }, { 0.76, -18, 38, 12 }, { 1.1, -16, 0, 0 } },
			Neck = { { 0, 14, 0, 0 }, { 0.28, 6, 40, 0 }, { 0.5, 26, -36, 0, e = "in" }, { 0.8, 24, -36, 0 }, { 1.1, 14, 0, 0 } },
			Head = { { 0, 9, 0, 0 }, { 0.28, 4, 30, 0 }, { 0.5, 16, -26, 0, e = "in" }, { 0.8, 12, -26, 0 }, { 1.1, 9, 0, 0 } },
			Jaw = { { 0, -2, 0, 0 }, { 0.32, -8, 0, 0 }, { 0.5, -44, 0, 0, e = "out" }, { 0.84, -30, 0, 0 }, { 1.1, -2, 0, 0 } },
			Veil = { { 0, 0, 0, 0 }, { 0.3, -4, 0, 0 }, { 0.44, 118, 0, 0, e = "out" }, { 0.8, 110, 0, 0 }, { 1.0, 0, 0, 0, e = "in" }, { 1.1, 0, 0, 0 } },
		}, 1, { rest(0), { 0.28, 128, 62, 52, 0, f = -14 }, { 0.44, 104, 34, 18, 0, f = 0, e = "in" }, { 0.52, 66, -14, 6, 0, f = 26, e = "lin" }, { 0.6, 26, -40, 10, 0, f = 34 }, { 0.8, 22, -42, 14, 0, f = 30 }, rest(1.1) }),
			-1, { rest(0), { 0.28, 40, 26, 60, 0, f = 20 }, { 0.52, -48, 34, 24, 0, f = 0 }, { 0.8, -46, 34, 24, 0, f = 0 }, rest(1.1) }),
	}, {
		LegL = { { 0, 0, 0, 0 }, { 0.24, -0.1, 0, 0.3 }, { 0.36, -0.1, 0.7, -0.6 }, { 0.48, -0.2, 0, -1.5, e = "in" }, { 0.8, -0.2, 0, -1.5 }, { 0.94, -0.1, 0.4, -0.7 }, { 1.1, 0, 0, 0 } },
		LegR = { { 0, 0, 0, 0 }, { 0.3, 0.1, 0, 0.5 }, { 0.84, 0.1, 0, 0.5 }, { 0.98, 0, 0.2, 0.2 }, { 1.1, 0, 0, 0 } },
	})

	-- One Long Step: it draws itself up until it is only a line. Then it is on the other side, and does not look back
	clip("special", {
		length = 2.3, hit = 0.9, fade = 0.05, faces = { { 0, "angry" } }, cues = { { 0.1, "breath" }, { 0.84, "claw" }, { 1.5, "antlers" } },
		keys = arm(arm({
			Hips = { { 0, -5, 0, 0, y = -0.3 }, { 0.44, 0, 0, 0, y = 0 }, { 0.62, 0, 0, 0, y = 0 }, { 0.8, -6, -24, 0, y = -0.9, z = 0.2 }, { 0.9, -28, 26, 0, y = -1.15, z = -0.3, e = "in" }, { 1.46, -26, 22, 0, y = -1.15, z = -0.3 }, { 1.86, -2, 0, 0, y = -0.1 }, { 2.3, -5, 0, 0, y = -0.3 } },
			Spine = { { 0, -10, 0, 0 }, { 0.44, 2, 0, 0 }, { 0.62, 2, 0, 0 }, { 0.8, -10, -12, 0 }, { 0.9, -18, 14, 0, e = "in" }, { 1.46, -17, 12, 0 }, { 1.86, -2, 0, 0 }, { 2.3, -10, 0, 0 } },
			Chest = { { 0, -16, 0, 0 }, { 0.44, 2, 0, 0 }, { 0.62, 2, 0, 0 }, { 0.8, -14, -22, 0 }, { 0.9, -16, 26, 0, e = "in" }, { 1.46, -15, 24, 0 }, { 1.86, -4, 0, 0 }, { 2.3, -16, 0, 0 } },
			Neck = { { 0, 14, 0, 0 }, { 0.44, 2, 0, 0 }, { 0.62, 2, 0, 0 }, { 0.8, 18, 18, 0 }, { 0.9, 34, -30, 0, e = "in" }, { 1.46, 32, -28, 0 }, { 1.86, 6, 0, 0 }, { 2.3, 14, 0, 0 } },
			Head = { { 0, 9, 0, 0 }, { 0.44, -14, 0, 0 }, { 0.62, -14, 0, 0 }, { 0.8, 8, 10, 0 }, { 0.9, 18, -16, 0, e = "in" }, { 1.46, 14, -14, 0 }, { 1.62, 6, 0, -22, e = "back" }, { 1.9, 6, 0, -22 }, { 2.3, 9, 0, 0 } },
			Jaw = { { 0, -2, 0, 0 }, { 0.8, -10, 0, 0 }, { 0.9, -46, 0, 0, e = "out" }, { 1.3, -20, 0, 0 }, { 1.5, -2, 0, 0 }, { 2.3, -2, 0, 0 } },
			Veil = { { 0, 0, 0, 0 }, { 0.8, -6, 0, 0 }, { 0.9, 122, 0, 0, e = "out" }, { 1.4, 114, 0, 0 }, { 1.6, 0, 0, 0, e = "in" }, { 2.3, 0, 0, 0 } },
		}, 1, { rest(0), { 0.44, 2, 2, 4, 0, f = 0 }, { 0.62, 2, 2, 4, 0, f = 0 }, { 0.8, -50, 44, 40, 0, f = -10 }, { 0.9, 88, 46, 4, 0, f = 8, e = "in" }, { 1.46, 84, 48, 6, 0, f = 8 }, { 1.58, 30, 70, 0, 0, f = -20, e = "out" }, { 1.86, 14, 20, 18, 0, f = 14 }, rest(2.3) }),
			-1, { rest(0), { 0.44, 2, 2, 4, 0, f = 0 }, { 0.62, 2, 2, 4, 0, f = 0 }, { 0.8, 34, 30, 70, 0, f = 10 }, { 0.9, -56, 46, 8, 0, f = 6, e = "in" }, { 1.46, -54, 46, 10, 0, f = 6 }, { 1.86, 14, 14, 18, 0 }, rest(2.3) }),
	}, {
		LegL = { { 0, 0, 0, 0 }, { 0.74, 0, 0, 0 }, { 0.82, -0.1, 0.7, -0.8 }, { 0.9, -0.2, 0, -1.9, e = "in" }, { 1.48, -0.2, 0, -1.9 }, { 1.66, -0.1, 0.5, -0.8 }, { 1.84, 0, 0, 0 }, { 2.3, 0, 0, 0 } },
		LegR = { { 0, 0, 0, 0 }, { 0.74, 0, 0, 0.1 }, { 0.9, 0.1, 0, 1.0 }, { 1.48, 0.1, 0, 1.0 }, { 1.7, 0, 0.2, 0.4 }, { 1.86, 0, 0, 0 }, { 2.3, 0, 0, 0 } },
	})

	-- No Way Back. Between two blinks it does not move, it is only nearer: every pose is there at once, like a picture that changes.
	-- 0.50 the second place, 0.94 the third, 1.18 the veil goes up, 1.60 the blow
	clip("ultimate", {
		length = 2.8, hit = 1.6, fade = 0.01, faces = { { 0, "angry" } }, cues = {},
		waves = { { "FingL", "rx", 5, 0.5 }, { "FingR", "rx", 5, 0.62, 0.3 } },
		keys = arm(arm({
			Hips = { { 0, -3, 0, 0, y = -0.1 }, { 0.48, -3, 0, 0, y = -0.1 }, { 0.5, -10, 0, 4, y = -0.5, e = "lin" }, { 0.92, -11, 0, 4, y = -0.52 }, { 0.94, -24, 0, 0, y = -1.0, e = "lin" }, { 1.3, -26, -10, 0, y = -0.9 }, { 1.5, -14, -34, 0, y = -0.7, z = 0.3 }, { 1.6, -30, 40, 0, y = -1.2, z = -0.6, e = "in" }, { 2.3, -28, 44, 0, y = -1.2, z = -0.6 }, { 2.8, -5, 0, 0, y = -0.3 } },
			Spine = { { 0, -4, 0, 0 }, { 0.48, -4, 0, 0 }, { 0.5, -12, 0, 0, e = "lin" }, { 0.92, -13, 0, 0 }, { 0.94, -26, 0, 0, e = "lin" }, { 1.3, -22, -8, 0 }, { 1.5, -4, -14, 0 }, { 1.6, -22, 20, 0, e = "in" }, { 2.3, -20, 22, 0 }, { 2.8, -10, 0, 0 } },
			Chest = { { 0, -8, 0, 0 }, { 0.48, -8, 0, 0 }, { 0.5, -20, 0, 0, e = "lin" }, { 0.92, -21, 0, 0 }, { 0.94, -30, 0, 0, e = "lin" }, { 1.16, -28, 0, 0 }, { 1.3, -14, -20, 0 }, { 1.5, 6, -36, -8 }, { 1.6, -22, 36, 12, e = "in" }, { 2.3, -20, 40, 12 }, { 2.8, -16, 0, 0 } },
			Neck = { { 0, 6, 0, 0 }, { 0.48, 6, 0, 0 }, { 0.5, 16, 6, 0, e = "lin" }, { 0.92, 16, 6, 0 }, { 0.94, 30, 0, 0, e = "lin" }, { 1.16, 26, 0, 0 }, { 1.24, 40, 0, 0, e = "out" }, { 1.5, 16, 34, 0 }, { 1.6, 34, -36, 0, e = "in" }, { 2.3, 30, -38, 0 }, { 2.8, 14, 0, 0 } },
			Head = { { 0, 4, 0, -12 }, { 0.48, 4, 0, -12 }, { 0.5, 10, 0, 26, e = "lin" }, { 0.92, 10, 0, 28 }, { 0.94, 14, 0, -8, e = "lin" }, { 1.14, 10, 0, -8 }, { 1.24, 34, 0, 0, e = "out" }, { 1.5, 14, 26, 0 }, { 1.6, 20, -24, 0, e = "in" }, { 2.3, 12, -26, -10 }, { 2.8, 9, 0, 0 } },
			Jaw = { { 0, -2, 0, 0 }, { 1.14, -2, 0, 0 }, { 1.24, -50, 0, 0, e = "out" }, { 1.5, -40, 0, 0 }, { 1.6, -48, 0, 0 }, { 2.2, -16, 0, 0 }, { 2.8, -2, 0, 0 } },
			Veil = { { 0, 0, 0, 0 }, { 1.12, 0, 0, 0 }, { 1.24, 128, 0, 0, e = "out" }, { 2.3, 118, 0, 0 }, { 2.56, 0, 0, 0, e = "in" }, { 2.8, 0, 0, 0 } },
		}, 1, {
			{ 0, 4, 5, 8, 0 }, { 0.48, 4, 5, 8, 0 }, { 0.5, 30, 62, 24, 0, f = 0, e = "lin" }, { 0.92, 32, 64, 24, 0, f = 0 }, { 0.94, 70, 26, 40, 0, f = 30, e = "lin" }, { 1.16, 74, 26, 40, 0, f = 30 }, { 1.34, 150, 40, 40, 0, f = -16 }, { 1.52, 156, 50, 46, 0, f = -20 },
			{ 1.6, 70, -8, 6, 0, f = 16, e = "in" }, { 1.68, 20, -46, 8, 0, f = 30, e = "lin" }, { 2.3, 14, -50, 12, 0, f = 24 }, rest(2.8),
		}), -1, {
			{ 0, 4, 5, 8, 0 }, { 0.48, 4, 5, 8, 0 }, { 0.5, 14, 70, 12, 0, f = 0, e = "lin" }, { 0.92, 16, 72, 12, 0, f = 0 }, { 0.94, 86, 40, 14, 0, f = 24, e = "lin" }, { 1.3, 84, 40, 16, 0, f = 24 }, { 1.5, 50, 40, 50, 0, f = 10 }, { 1.6, -54, 44, 12, 0, f = 0, e = "in" }, { 2.3, -50, 46, 14, 0, f = 0 }, rest(2.8),
		}),
	}, {
		LegL = { { 0, 0, 0, 0 }, { 0.92, 0, 0, 0 }, { 0.94, -0.3, 0, -1.0, e = "lin" }, { 1.46, -0.3, 0, -1.0 }, { 1.54, -0.3, 0.5, -1.3 }, { 1.6, -0.3, 0, -1.9, e = "in" }, { 2.34, -0.3, 0, -1.9 }, { 2.56, -0.1, 0.5, -0.8 }, { 2.76, 0, 0, 0 }, { 2.8, 0, 0, 0 } },
		LegR = { { 0, 0, 0, 0 }, { 0.92, 0, 0, 0 }, { 0.94, 0.3, 0, 0.6, e = "lin" }, { 1.5, 0.3, 0, 0.6 }, { 1.6, 0.3, 0, 1.0 }, { 2.34, 0.3, 0, 1.0 }, { 2.6, 0.1, 0.3, 0.4 }, { 2.78, 0, 0, 0 }, { 2.8, 0, 0, 0 } },
	})

	clip("hurt", {
		length = 0.5, fade = 0.04, faces = { { 0, "hurt" } }, cues = { { 0.02, "hoot" } },
		keys = arms({
			Hips = { { 0, -5, 0, 0, y = -0.3 }, { 0.09, 8, 14, 0, y = -0.5, z = 0.4, e = "out" }, { 0.5, -5, 0, 0, y = -0.3 } }, Spine = { { 0, -10, 0, 0 }, { 0.09, 8, 8, 0, e = "out" }, { 0.5, -10, 0, 0 } },
			Chest = { { 0, -16, 0, 0 }, { 0.1, 6, 14, 0, e = "out" }, { 0.5, -16, 0, 0 } }, Neck = { { 0, 14, 0, 0 }, { 0.1, 22, 10, 0, e = "out" }, { 0.5, 14, 0, 0 } }, Head = { { 0, 9, 0, 0 }, { 0.12, 22, 10, -18, e = "out" }, { 0.5, 9, 0, 0 } },
			Jaw = { { 0, -2, 0, 0 }, { 0.1, -34, 0, 0, e = "out" }, { 0.5, -2, 0, 0 } }, Veil = { { 0, 0, 0, 0 }, { 0.1, 60, 14, 0, e = "out" }, { 0.5, 0, 0, 0 } },
		}, { rest(0), { 0.1, 50, 50, 30, 0, f = -14, e = "out" }, rest(0.5) }),
	})
	-- it does not fall over. The knees go, then there is nothing left to hold the cloak up
	clip("fall", {
		length = 2.0, hold = true, fade = 0.06, faces = { { 0, "hurt" }, { 1.3, "blink" } }, cues = { { 0.1, "cry" }, { 0.5, "thud" }, { 1.16, "thud" } },
		keys = arms({
			Hips = { { 0, -5, 0, 0, y = -0.3 }, { 0.14, 10, 0, 0, y = -0.2, z = 0.3, e = "out" }, { 0.5, -4, 0, 0, y = -2.1, e = "in" }, { 0.8, -2, 0, 0, y = -1.95, e = "out" }, { 1.16, -34, 0, 5, y = -2.75, e = "in" }, { 2.0, -36, 0, 5, y = -2.8 } },
			Spine = { { 0, -10, 0, 0 }, { 0.14, 12, 0, 0, e = "out" }, { 0.5, -14, 0, 0, e = "in" }, { 0.8, 0, 0, 0 }, { 1.16, -30, 0, 0, e = "in" }, { 2.0, -33, 0, 0 } },
			Chest = { { 0, -16, 0, 0 }, { 0.14, 12, 0, 0, e = "out" }, { 0.5, -22, 0, 0, e = "in" }, { 0.8, -6, 0, 0, e = "out" }, { 1.16, -28, 0, 0, e = "in" }, { 2.0, -30, 0, 0 } },
			Neck = { { 0, 14, 0, 0 }, { 0.14, 26, 0, 0, e = "out" }, { 0.5, -10, 0, 0, e = "in" }, { 0.8, 16, 0, 0 }, { 1.2, 10, 0, 0, e = "in" }, { 2.0, 6, 0, 0 } }, Head = { { 0, 9, 0, 0 }, { 0.14, 28, 0, 0, e = "out" }, { 0.5, -10, 0, 0, e = "in" }, { 0.8, 10, 0, 14 }, { 1.2, 22, 0, -8, e = "in" }, { 2.0, 18, 0, -10 } },
			Jaw = { { 0, -2, 0, 0 }, { 0.14, -46, 0, 0, e = "out" }, { 0.9, -30, 0, 0 }, { 1.3, -8, 0, 0 } }, Veil = { { 0, 0, 0, 0 }, { 0.14, 80, 0, 0, e = "out" }, { 0.5, 10, 0, 0, e = "in" }, { 1.3, 0, 0, 0 } },
		}, { rest(0), { 0.14, 60, 70, 30, 0, f = -20, e = "out" }, { 0.5, 20, 16, 10, 0, e = "in" }, { 0.84, 30, 20, 20, 0 }, { 1.18, 96, 34, 10, 0, f = 30, e = "in" }, { 2.0, 98, 38, 6, 0, f = 34 } }),
	}, {
		LegL = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0 }, { 0.5, -0.3, 0.1, 1.5, free = 1 }, { 2.0, -0.3, 0.1, 1.5, free = 1 } },
		LegR = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0 }, { 0.5, 0.3, 0.1, 1.5, free = 1 }, { 2.0, 0.3, 0.1, 1.5, free = 1 } },
	})
	-- it has won: the veil goes up, all the way, and the whole wood hears it
	clip("happy", {
		length = 3.0, loop = true, faces = { { 0, "angry" } }, waves = { { "Jaw", "rx", 2.6, 0.12 }, { "Head", "ry", 7, 1.0 }, { "Chest", "rx", 2, 1.5 } }, cues = { { 0.5, "cry" } },
		keys = arms({
			Hips = { { 0, -5, 0, 0, y = -0.3 }, { 0.34, -12, 0, 0, y = -0.85 }, { 0.62, 4, 0, 0, y = -0.08, e = "back" }, { 2.3, 4, 0, 0, y = -0.1 }, { 3.0, -5, 0, 0, y = -0.3 } },
			Spine = { { 0, -10, 0, 0 }, { 0.34, -22, 0, 0 }, { 0.62, 10, 0, 0, e = "back" }, { 2.3, 9, 0, 0 }, { 3.0, -10, 0, 0 } }, Chest = { { 0, -16, 0, 0 }, { 0.34, -28, 0, 0 }, { 0.62, 16, 0, 0, e = "back" }, { 2.3, 14, 0, 0 }, { 3.0, -16, 0, 0 } },
			Neck = { { 0, 14, 0, 0 }, { 0.34, 10, 0, 0 }, { 0.62, 24, 0, 0 }, { 2.3, 22, 0, 0 }, { 3.0, 14, 0, 0 } }, Head = { { 0, 9, 0, 0 }, { 0.34, -8, 0, 0 }, { 0.64, 32, 0, 0, e = "back" }, { 2.3, 28, 0, 0 }, { 3.0, 9, 0, 0 } },
			Jaw = { { 0, -2, 0, 0 }, { 0.4, -4, 0, 0 }, { 0.62, -46, 0, 0, e = "out" }, { 2.1, -42, 0, 0 }, { 2.5, -2, 0, 0 }, { 3.0, -2, 0, 0 } }, Veil = { { 0, 0, 0, 0 }, { 0.4, -4, 0, 0 }, { 0.62, 126, 0, 0, e = "out" }, { 2.3, 118, 0, 0 }, { 2.6, 0, 0, 0, e = "in" }, { 3.0, 0, 0, 0 } },
		}, { rest(0), { 0.34, 40, 10, 80, 0, f = 40 }, { 0.62, 24, 84, 40, 0, f = -18, e = "back" }, { 2.3, 20, 80, 42, 0, f = -14 }, rest(3.0) }),
	})
	-- first you see the antlers
	clip("appear", {
		length = 2.4, faces = { { 0, "blink" }, { 0.9, "angry" }, { 2.1, "open" } }, cues = { { 0.05, "mist" }, { 0.5, "antlers" }, { 1.5, "growl" } },
		keys = arms({
			Hips = { { 0, 0, 0, 0, y = -8.2 }, { 0.5, 0, 0, 0, y = -5.6 }, { 0.9, 0, 0, 0, y = -5.3 }, { 1.5, -4, 0, 0, y = -0.2, e = "out" }, { 1.9, -4, 0, 0, y = -0.24 }, { 2.4, -5, 0, 0, y = -0.3 } },
			Spine = { { 0, 0, 0, 0 }, { 0.9, 0, 0, 0 }, { 1.5, -6, 0, 0 }, { 2.4, -10, 0, 0 } }, Chest = { { 0, 0, 0, 0 }, { 0.9, 0, 0, 0 }, { 1.5, -4, 0, 0 }, { 2.4, -16, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.9, 4, 0, 0 }, { 1.5, 8, 0, 0 }, { 2.4, 14, 0, 0 } }, Head = { { 0, -30, 0, 0 }, { 0.8, -30, 0, 0 }, { 1.0, 6, 0, 0, e = "back" }, { 1.56, 6, 0, 0 }, { 1.7, 6, 0, -26, e = "back" }, { 2.1, 6, 0, -26 }, { 2.4, 9, 0, 0 } },
			Veil = { { 0, 0, 0, 0 }, { 1.0, 0, 0, 0 }, { 1.5, 0, 0, 0 } },
		}, { { 0, 4, 4, 6, 0 }, { 1.1, 4, 4, 6, 0 }, { 1.5, 20, 34, 20, 0, f = -10 }, rest(2.4) }),
	}, {
		LegL = { { 0, 0, 0, 0, free = 1 }, { 1.2, 0, 0, 0, free = 1 }, { 1.46, 0, 0, 0, free = 0 }, { 2.4, 0, 0, 0 } },
		LegR = { { 0, 0, 0, 0, free = 1 }, { 1.2, 0, 0, 0, free = 1 }, { 1.46, 0, 0, 0, free = 0 }, { 2.4, 0, 0, 0 } },
	})

	-- ───── the mist it brings with it ─────
	s:aura(function(d, t, c)
		local gone = c.clip("fall")
		local power = c.power * (1 - (if gone then Ease.at(gone, 1.0, 1.9) else 0))
		if power < 0.03 then
			return
		end
		local when = Grim.when
		local rage = math.max(when(c, "attack", 0.2, 0.42, 0.8, 1.1), when(c, "special", 0.7, 0.88, 1.5, 1.9), when(c, "ultimate", 1.0, 1.2, 2.2, 2.7), when(c, "happy", 0.4, 0.6, 2.2, 2.7))
		local root: CFrame = c.root
		local floor = root.Position
		-- it runs down the cloak and out over the floor
		d:emit("mist", CFrame.new(floor + UP * 0.5), Vector3.new(4.6, 0.7, 4.6), 1.35, (1.2 + 1.4 * rage) * power, MIST)
		d:emit("mist", c.bone("Chest") * CFrame.new(0, -1.7, 1.1), Vector3.new(1.6, 3.2, 0.9), 0.95, (0.8 + 1.4 * rage) * power, MIST)
		-- threads of it fall from the antlers and never reach the ground
		local n = if d.low then 1 else 3
		for k, L in { "L", "R" } do
			local side = if k == 1 then -1 else 1
			local crown: CFrame = c.bone("Antler" .. L)
			for i = 1, n do
				local own = t * 0.42 + i * 0.37 + k * 0.5
				local x, seed = own % 1, math.floor(own) * 3 + i * 5 + k
				local from = (crown * CFrame.new(side * (0.7 + 1.5 * Ease.rand(seed)), 0.7 + 1.1 * Ease.rand(seed + 1), 0.2)).Position
				local drift = Vector3.new(0.5 * math.sin(t * 1.3 + i), 0, 0.5 * math.cos(t * 1.1 + i * 2)) + root.LookVector * -0.6
				local long = 1.6 + 2.2 * x
				d:lick(from, from - UP * long * 0.35 + drift * 0.3, from - UP * long * 0.7 + drift * 0.8, from - UP * long + drift * 1.5, 0.28, 0.08, WISP, FADE, math.sin(x * math.pi) * 0.85 * power, "soft")
			end
		end
		-- and out of the slits in its chest when it strikes
		if rage > 0.05 then
			local chest: CFrame = c.bone("Chest")
			for _, side in { -1, 1 } do
				d:emit("mist", chest * CFrame.new(side * 0.5, 0.3, -0.5), Vector3.new(0.4, 0.6, 0.3), 0.7, 2 * rage * power, MIST)
			end
			d:light(c.socket("Mouth").Position, hex("9A5BFF"), 9, 1.1 * rage * power)
		end
		local now = c.clip("appear")
		if now and now < 2 then
			local on = Ease.at(now, 0, 0.3) * (1 - Ease.at(now, 1.4, 2))
			d:emit("mist", CFrame.new(floor + UP * 0.7), Vector3.new(7.5, 1, 7.5), 2.4, 5 * on, MIST)
			for i = 1, if d.low then 3 else 8 do
				local a = i / 8 * 6.283 + now * 1.6
				local function spot(turn: number, r: number, y: number): Vector3
					return floor + Vector3.new(math.cos(a + turn) * r, y, math.sin(a + turn) * r)
				end
				d:lick(spot(0, 4.4, 0.1), spot(0.5, 3.6, 0.9), spot(1.0, 2.6, 2.4), spot(1.5, 1.7, 4.6 * on), 1.1, 0.2, WISP, FADE, on, "soft")
			end
		end
	end)
	Tier(s, "rare", { wide = 2.4, tall = 7.4 })
end
