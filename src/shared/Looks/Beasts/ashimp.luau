--!strict
-- Ash Imp, common: what was left in the tray when a box of matches had burnt down, and it woke up angry. A crust of grey ash over
-- embers, burnt matches for spines, one whole horn and one broken one, and a tail that is a match it can strike.
-- Habit: it scratches its head with far too much force, breathes in the ash that flies up, and sneezes sparks.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Grim = require(script.Parent.Shared.Grim)
local Stick = require(script.Parent.Shared.Stick)
local Tier = require(script.Parent.Shared.Tier)
local Ease, Blaze, Legs = Kit.Ease, Kit.Blaze, Kit.Legs

local hex = Color3.fromHex
local EMBER, SPARK, ASH, ASH_DARK = hex("FF7A22"), hex("FFD08A"), hex("6A645E"), hex("3A3734")
local PUFF, PUFF_FADE = { hex("5A5550"), hex("8C857D"), hex("B0A89E") }, { 0.9, 0.8, 0.5, 0 }
local GLOW: any = { mat = "neon", shadow = false, line = false }

return function(s: Kit.Builder)
	s:palette({ crust = "7D766E", coal = "4A4547", ash = "A79F94", pale = "C2B8A7", wood = "AD8A5E", char = "312C2E", match = "BC3A2C", glow = "F2621C", hot = "FFC466", void = "121014" })
	s:grain({ crust = "limestone", coal = "basalt", ash = "limestone", wood = "bark", char = "basalt" })
	s.info.side = 0.72

	s:bone("Hips", "Root", { 0, 1.76, 0.5 })
	s:bone("Chest", "Hips", { 0, 0.42, -0.12 })
	s:bone("Head", "Chest", { 0, 1.0, -0.62 })
	s:bone("Jaw", "Head", { 0, -0.14, -0.22 })

	local function seam(bone: string, size: { number }, at: { number }, rot: { number }?, d: number?)
		s:box(bone, size, at, "glow", { mat = "neon", shadow = false, line = false, rot = rot, d = d })
	end
	local function stick(bone: string, a: { number }, b: { number }, thick: number, colour: string, o: any?)
		Stick(s, bone, a, b, thick, colour, o)
	end
	-- a burnt match: wood below, a glowing line, and the bent black rest
	local function match(bone: string, a: { number }, b: { number }, thick: number, d: number?)
		local function on(x: number, up: number): { number }
			return { a[1] + (b[1] - a[1]) * x, a[2] + (b[2] - a[2]) * x + up, a[3] + (b[3] - a[3]) * x }
		end
		stick(bone, a, on(0.52, 0), thick, "wood", { d = d })
		stick(bone, on(0.48, 0), on(0.55, 0), thick * 1.12, "glow", { mat = "neon", shadow = false, line = false, d = 2 })
		stick(bone, on(0.53, 0), on(0.8, 0.02), thick * 0.9, "char", { d = 2 })
		stick(bone, on(if d == nil then 0.7 else 0.78, 0.02), on(1, 0.2), thick * 0.7, "char", { d = d })
	end

	-- ───── body: hunched, a crust that has cracked over the fire ─────
	s:soft("Hips", { 1.0, 0.7, 0.84 }, { 0, 0, 0 }, "coal", 0.18)
	s:soft("Chest", { 1.02, 0.7, 0.82 }, { 0, 0.03, -0.1 }, "coal", 0.18)
	seam("Chest", { 1.0, 0.09, 0.86 }, { 0, 0.26, -0.16 }, { -18, 0, 0 })
	s:soft("Chest", { 1.5, 1.0, 1.1 }, { 0, 0.62, -0.18 }, "crust", 0.22, { rot = { -22, 0, 0 } })
	s:box("Chest", { 0.62, 0.5, 0.6 }, { 0, 0.98, -0.5 }, "coal", { rot = { -40, 0, 0 } })
	seam("Chest", { 0.07, 0.56, 0.08 }, { 0.16, 0.66, -0.76 }, { -22, 0, 26 }, 2)
	seam("Chest", { 0.06, 0.36, 0.08 }, { -0.12, 0.52, -0.76 }, { -22, 0, -38 }, 2)
	s:mirror(function(side)
		for i = 0, 2 do
			Grim.blade(s, "Chest", { side * 0.16, 0.82 - 0.22 * i, -0.84 + 0.07 * i }, { side * 0.74, 0.96 - 0.26 * i, -0.36 + 0.05 * i }, 0.2, 0.1, "ash", { d = 2 }, { side * 0.4, 0, -1 })
		end
		s:soft("Chest", { 0.62, 0.36, 0.74 }, { side * 0.72, 1.02, -0.1 }, "ash", 0.12, { rot = { -14, 0, side * -24 } })
	end)
	match("Chest", { 0.02, 1.0, 0.16 }, { 0.14, 2.06, 1.02 }, 0.2)
	match("Chest", { -0.4, 0.9, 0.2 }, { -0.84, 1.78, 1.0 }, 0.18)
	match("Chest", { 0.42, 0.84, 0.24 }, { 0.98, 1.52, 1.06 }, 0.18)
	match("Chest", { -0.06, 0.48, 0.34 }, { -0.2, 1.0, 1.36 }, 0.18)
	match("Hips", { 0.16, 0.22, 0.3 }, { 0.4, 0.66, 1.08 }, 0.15, 2)

	-- ───── head: as wide as its shoulders, brow like a lid ─────
	s:soft("Head", { 1.54, 0.86, 1.16 }, { 0, 0.4, -0.04 }, "crust", 0.24)
	s:soft("Head", { 1.06, 0.4, 0.62 }, { 0, 0.06, -0.62 }, "crust", 0.12)
	s:box("Head", { 1.12, 0.36, 0.2 }, { 0, 0.32, -0.62 }, "void")
	s:box("Head", { 0.3, 0.3, 0.3 }, { 0, 0.26, -0.82 }, "coal", { rot = { 20, 0, 0 } })
	Grim.thorn(s, "Head", { 0, 0.28, -0.9 }, { 0, 0.74, -0.92 }, 0.2, "char")
	s:mirror(function(side, L)
		Grim.blade(s, "Head", { side * 0.04, 0.5, -0.8 }, { side * 1.04, 0.98, -0.36 }, 0.36, 0.2, "ash", nil, { 0, 0.5, -1 })
		s:box("Head", { 0.4, 0.2, 0.08 }, { side * 0.36, 0.3, -0.75 }, "glow", { mat = "neon", shadow = false, line = false, rot = { 0, side * -12, side * 24 } })
		s:box("Head", { 0.09, 0.17, 0.05 }, { side * 0.31, 0.29, -0.8 }, "hot", { mat = "neon", shadow = false, line = false, rot = { 0, side * -12, side * 24 } })
		Grim.blade(s, "Head", { side * 0.52, 0.12, -0.5 }, { side * 1.18, 0.1, 0.02 }, 0.42, 0.14, "coal", { d = 2 }, { side * 0.6, 0, -1 })
		for i, x in { 0.13, 0.31, 0.47 } do
			Grim.thorn(s, "Head", { side * x, -0.06, -0.88 + 0.05 * i }, { side * (x + 0.02), -0.34 - 0.06 * (i % 2), -0.92 + 0.05 * i }, 0.14, "pale", { d = if i == 2 then 2 else 1 })
		end
		-- ears, burnt through at the edge
		local ear = "Ear" .. L
		s:bone(ear, "Head", { side * 0.7, 0.44, 0.12 })
		Grim.blade(s, ear, { 0, 0.02, 0 }, { side * 1.2, 0.5, 0.42 }, 0.5, 0.1, "crust", nil, { 0, 0.2, -1 })
		Grim.blade(s, ear, { side * 0.02, -0.02, -0.07 }, { side * 0.86, 0.34, 0.22 }, 0.28, 0.07, "coal", { d = 2 }, { 0, 0.2, -1 })
		Grim.blade(s, ear, { side * 0.06, -0.16, 0.02 }, { side * 0.72, -0.12, 0.34 }, 0.26, 0.08, "coal", { d = 2 }, { 0, 0.2, -1 })
	end)
	s:box("Jaw", { 0.98, 0.2, 0.76 }, { 0, -0.12, -0.36 }, "coal", { rot = { 5, 0, 0 } })
	seam("Jaw", { 0.7, 0.05, 0.5 }, { 0, 0.0, -0.32 }, nil, 2)
	Grim.blade(s, "Jaw", { 0, -0.14, -0.66 }, { 0, -0.5, -0.84 }, 0.34, 0.16, "ash", nil, { 0, 0, -1 })
	s:mirror(function(side)
		Grim.thorn(s, "Jaw", { side * 0.38, -0.06, -0.66 }, { side * 0.46, 0.42, -0.8 }, 0.18, "pale")
		Grim.thorn(s, "Jaw", { side * 0.16, -0.06, -0.72 }, { side * 0.17, 0.2, -0.78 }, 0.12, "pale", { d = 2 })
	end)
	-- the whole horn in four pieces, the broken one in two, with fire in the break
	local whole = { { 0.42, 0.72, -0.14 }, { 0.72, 1.1, -0.06 }, { 0.94, 1.5, 0.1 }, { 0.98, 1.92, 0.36 }, { 0.82, 2.26, 0.7 } }
	for i = 1, 4 do
		stick("Head", whole[i], whole[i + 1], 0.46 - 0.09 * i, if i % 2 == 1 then "char" else "coal")
	end
	stick("Head", { -0.42, 0.72, -0.14 }, { -0.74, 1.08, -0.06 }, 0.38, "char")
	stick("Head", { -0.72, 1.06, -0.06 }, { -0.9, 1.3, 0.04 }, 0.29, "coal")
	stick("Head", { -0.88, 1.28, 0.03 }, { -0.92, 1.34, 0.05 }, 0.24, "hot", GLOW)
	Grim.thorn(s, "Head", { -0.98, 1.24, 0.0 }, { -1.08, 1.6, 0.06 }, 0.14, "coal", { d = 2 })

	-- ───── arms: too long, and most of them is hand ─────
	s:mirror(function(side, L)
		local arm, fore, hand = "Arm" .. L, "Fore" .. L, "Hand" .. L
		s:bone(arm, "Chest", { side * 0.82, 0.84, -0.16 })
		s:box(arm, { 0.36, 1.04, 0.4 }, { side * 0.07, -0.46, 0.02 }, "coal", { rot = { 0, 0, side * 7 } })
		s:bone(fore, arm, { side * 0.13, -0.94, 0.04 })
		s:soft(fore, { 0.52, 0.94, 0.56 }, { 0, -0.46, -0.03 }, "crust", 0.16)
		Grim.thorn(s, fore, { 0, -0.02, 0.2 }, { side * 0.06, 0.24, 0.66 }, 0.2, "char", { d = 2 })
		Grim.blade(s, fore, { side * 0.29, -0.04, -0.02 }, { side * 0.27, -0.94, -0.04 }, 0.36, 0.09, "ash", nil, { side, 0, 0 })
		seam(fore, { 0.42, 0.08, 0.46 }, { 0, -0.95, -0.03 })
		s:bone(hand, fore, { 0, -0.98, -0.04 })
		s:box(hand, { 0.56, 0.32, 0.52 }, { 0, -0.14, -0.04 }, "coal")
		for i = -1, 1 do
			stick(hand, { i * 0.19, -0.22, -0.16 }, { i * 0.25, -0.5, -0.34 }, 0.16, "coal", { d = 2 })
			Grim.thorn(s, hand, { i * 0.25, -0.46, -0.34 }, { i * 0.28, -0.98, -0.3 }, 0.17, "pale", nil, 0.6, { 1, 0, 0 })
		end
		Grim.thorn(s, hand, { -side * 0.24, -0.1, -0.16 }, { -side * 0.36, -0.44, -0.46 }, 0.17, "pale", { d = 2 })
	end)

	-- ───── legs: short, bent, always about to jump ─────
	local legs = {}
	s:mirror(function(side, L)
		local leg, shin = "Leg" .. L, "Shin" .. L
		s:bone(leg, "Hips", { side * 0.42, -0.08, 0.02 })
		s:box(leg, { 0.46, 0.88, 0.56 }, { side * 0.04, -0.32, -0.14 }, "coal", { rot = { 27, 0, 0 } })
		s:bone(shin, leg, { side * 0.06, -0.68, -0.34 })
		s:box(shin, { 0.3, 0.84, 0.32 }, { 0, -0.3, 0.17 }, "crust", { rot = { -30, 0, 0 } })
		Grim.blade(s, shin, { 0, 0.14, -0.18 }, { 0, -0.42, 0.06 }, 0.3, 0.1, "ash", { d = 2 }, { 0, 0.3, -1 })
		s:box(shin, { 0.4, 0.2, 0.7 }, { 0, -0.84, 0.06 }, "coal")
		for i = -1, 1 do
			Grim.thorn(s, shin, { i * 0.14, -0.84, -0.24 }, { i * 0.19, -0.93, -0.62 }, 0.16, "pale", { d = if i == 0 then 1 else 2 })
		end
		legs[leg] = { low = shin, foot = { 0, -0.94, 0.02 } }
	end)

	-- ───── the tail: a match ─────
	s:chain("Tail", "Hips", 5, { 0, 0.1, 0.36 }, { 0, 0, 0.52 })
	for i, colour in { "coal", "crust", "wood", "wood", "wood" } do
		s:box(`Tail{i}`, { 0.3 - 0.02 * i, 0.3 - 0.02 * i, 0.56 }, { 0, 0, 0.26 }, colour)
	end
	s:soft("Tail5", { 0.44, 0.44, 0.52 }, { 0, 0, 0.68 }, "match", 0.12)
	seam("Tail5", { 0.3, 0.3, 0.05 }, { 0, 0, 0.42 }, nil, 2)

	s:trail("HandL", { -0.3, -0.9, -0.3 }, { 0.3, -0.9, -0.3 }, "glow")
	s:trail("HandR", { -0.3, -0.9, -0.3 }, { 0.3, -0.9, -0.3 }, "glow")
	s:socket("Mouth", "Head", { 0, -0.06, -1.0 })
	s:socket("ClawL", "HandL", { 0, -0.9, -0.3 })
	s:socket("ClawR", "HandR", { 0, -0.9, -0.3 })
	s:socket("Tail", "Tail5", { 0, 0, 0.8 })
	s:socket("Crown", "Head", { 0, 1.4, 0.1 })

	-- ───── animation: it never does anything slowly ─────
	local function clip(name: string, def: { [string]: any }, feet: { [string]: { any } }?)
		-- it always looks up at whoever is there
		for _, k in def.keys.Head do
			k[2] += 16
		end
		s:clip(name, Legs.plant(s, legs, def, feet))
	end
	-- list: { t, up, side }: how far every piece of the tail is bent upward and sideways
	local function tail(keys: { [string]: any }, list: { any }): { [string]: any }
		for i = 1, 5 do
			local out = {}
			for _, k in list do
				table.insert(out, { k[1], -k[2], k[3] or 0, 0, e = k.e })
			end
			keys[`Tail{i}`] = out
		end
		return keys
	end
	local function flick(waves: { any }, much: number, period: number): { any }
		for i = 1, 5 do
			table.insert(waves, { `Tail{i}`, "ry", much, period, -0.09 * i })
		end
		table.insert(waves, { "EarL", "rz", 5, period * 0.5 })
		table.insert(waves, { "EarR", "rz", -5, period * 0.5, 0.2 })
		return waves
	end
	-- quick strokes back and forth between two times
	local function rub(out: { any }, from: number, to: number, every: number, a: { number }, b: { number }): { any }
		local n = math.floor((to - from) / every)
		for i = 0, n do
			local at = if i % 2 == 0 then a else b
			table.insert(out, { from + i * every, at[1], at[2], at[3], e = "lin" })
		end
		return out
	end

	local L = 4.8
	local ear = rub({ { 0, 8, 0, 8 }, { 1.7, 8, 0, 8 } }, 2.0, 2.9, 0.07, { 128, 0, 34 }, { 146, 0, 22 })
	table.insert(ear, { 3.3, 30, 0, 20 })
	table.insert(ear, { 3.62, -34, 0, 40, e = "snap" })
	table.insert(ear, { 4.2, 8, 0, 8 })
	table.insert(ear, { L, 8, 0, 8 })
	clip("idle", {
		length = L, loop = true,
		waves = flick({ { "Chest", "rx", 2.6, 1.2 }, { "Hips", "y", 0.04, 1.2, 0.1 }, { "Jaw", "rx", 4, 0.6 } }, 9, 1.6),
		keys = tail({
			Hips = { { 0, 0, 0, 0 }, { 0.5, 0, 8, 0, y = -0.06 }, { 1.2, 0, -8, 0, y = -0.06 }, { 1.9, 0, 0, 0 }, { 3.3, 6, 0, 0, y = 0.1 }, { 3.5, 10, 0, 0, y = 0.14 }, { 3.62, -16, 0, 0, y = -0.24, z = 0.16, e = "snap" }, { 4.2, 0, 0, 0 }, { L, 0, 0, 0 } },
			Chest = { { 0, 0, 0, 0 }, { 1.7, 0, 0, 0 }, { 2.0, -8, 0, -14 }, { 2.9, -8, 0, -14 }, { 3.5, 22, 0, 0 }, { 3.62, -26, 0, 0, e = "snap" }, { 3.9, -22, 0, 0 }, { 4.4, 0, 0, 0 }, { L, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.12, 4, 34, 10, e = "snap" }, { 0.8, 2, 38, 12 }, { 0.92, 6, -30, -8, e = "snap" }, { 1.6, 4, -34, -10 }, { 2.0, -6, 10, -26 }, { 2.9, -6, 10, -26 }, { 3.5, 30, 0, 0 }, { 3.62, -24, 0, 0, e = "snap" }, { 3.9, -20, 0, 6 }, { 4.4, 0, 0, 0 }, { L, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 3.2, -4, 0, 0 }, { 3.5, -26, 0, 0 }, { 3.62, -44, 0, 0, e = "snap" }, { 3.9, -4, 0, 0 }, { L, 0, 0, 0 } },
			ArmL = { { 0, 8, 0, -8 }, { 1.7, 8, 0, -8 }, { 2.4, 16, 0, -12 }, { 3.5, 24, 0, -26 }, { 3.62, -34, 0, -40, e = "snap" }, { 4.2, 8, 0, -8 }, { L, 8, 0, -8 } },
			ArmR = ear,
			ForeL = { { 0, 24, 0, 0 }, { L, 24, 0, 0 } },
			ForeR = { { 0, 24, 0, 0 }, { 1.7, 24, 0, 0 }, { 2.0, 104, 0, 0 }, { 2.9, 104, 0, 0 }, { 3.3, 40, 0, 0 }, { L, 24, 0, 0 } },
		}, { { 0, 20 }, { 1.7, 26 }, { 3.5, 34 }, { 3.62, 4, e = "snap" }, { 4.3, 24 }, { L, 20 } }),
		faces = { { 0, "calm" }, { 3.4, "strain" }, { 3.62, "blink" }, { 3.9, "calm" } },
	})
	clip("walk", {
		length = 0.8, loop = true,
		waves = flick({ { "Hips", "y", 0.07, 0.4 }, { "Hips", "rz", 7, 0.8 }, { "Chest", "ry", 12, 0.8 }, { "Head", "ry", -12, 0.8 }, { "ArmL", "rx", 30, 0.8 }, { "ArmR", "rx", -30, 0.8 } }, 12, 0.8),
		keys = tail({
			Chest = { { 0, -10, 0, 0 }, { 0.8, -10, 0, 0 } }, Head = { { 0, 12, 0, 0 }, { 0.8, 12, 0, 0 } },
			ArmL = { { 0, 14, 0, -12 }, { 0.8, 14, 0, -12 } }, ArmR = { { 0, 14, 0, 12 }, { 0.8, 14, 0, 12 } },
			ForeL = { { 0, 30, 0, 0 }, { 0.8, 30, 0, 0 } }, ForeR = { { 0, 30, 0, 0 }, { 0.8, 30, 0, 0 } },
		}, { { 0, 18 }, { 0.8, 18 } }),
	}, { LegL = Legs.pace(0.8, 0, 0.62, 0.34, 0.55), LegR = Legs.pace(0.8, 0.5, 0.62, 0.34, 0.55) })
	-- it runs on its hands as much as on its feet: both hands, both feet, both hands
	clip("run", {
		length = 0.46, loop = true,
		waves = flick({}, 10, 0.46),
		keys = tail({
			Hips = { { 0, -24, 0, 0, y = 0.2, z = 0 }, { 0.12, -34, 0, 0, y = 0.46 }, { 0.3, -14, 0, 0, y = 0.02 }, { 0.46, -24, 0, 0, y = 0.2 } },
			Chest = { { 0, -22, 0, 0 }, { 0.12, -8, 0, 0 }, { 0.3, -34, 0, 0 }, { 0.46, -22, 0, 0 } },
			Head = { { 0, 40, 0, 0 }, { 0.12, 34, 0, 0 }, { 0.3, 46, 0, 0 }, { 0.46, 40, 0, 0 } },
			Jaw = { { 0, -16, 0, 0 }, { 0.3, -26, 0, 0 }, { 0.46, -16, 0, 0 } },
			ArmL = { { 0, 40, 0, -10 }, { 0.12, 112, 0, -8, e = "out" }, { 0.3, 10, 0, -14 }, { 0.46, 40, 0, -10 } },
			ArmR = { { 0, 34, 0, 10 }, { 0.15, 116, 0, 8, e = "out" }, { 0.33, 6, 0, 14 }, { 0.46, 34, 0, 10 } },
			ForeL = { { 0, 46, 0, 0 }, { 0.12, 14, 0, 0 }, { 0.3, 34, 0, 0 }, { 0.46, 46, 0, 0 } },
			ForeR = { { 0, 46, 0, 0 }, { 0.15, 14, 0, 0 }, { 0.33, 34, 0, 0 }, { 0.46, 46, 0, 0 } },
		}, { { 0, 8 }, { 0.12, 16 }, { 0.3, 0 }, { 0.46, 8 } }),
		cues = { { 0.3, "step" } },
	}, { LegL = Legs.pace(0.46, 0.45, 1.5, 0.7, 0.36), LegR = Legs.pace(0.46, 0.55, 1.5, 0.7, 0.36) })
	-- right, left, and then with both hands at once
	clip("attack", {
		length = 1.0, hit = 0.3, fade = 0.05,
		keys = tail({
			Hips = { { 0, 0, 0, 0 }, { 0.18, 6, -24, 0, y = -0.24 }, { 0.3, -12, 34, 0, y = 0.1, e = "snap" }, { 0.44, -12, -34, 0, y = 0.1, e = "snap" }, { 0.54, 12, 0, 0, y = 0.7, e = "out" }, { 0.6, -26, 0, 0, y = -0.2, e = "snap" }, { 0.78, -18, 0, 0, y = -0.2 }, { 1.0, 0, 0, 0 } },
			Chest = { { 0, 0, 0, 0 }, { 0.18, 14, -20, 0 }, { 0.3, -20, 26, 0, e = "snap" }, { 0.44, -20, -26, 0, e = "snap" }, { 0.54, 26, 0, 0, e = "out" }, { 0.6, -34, 0, 0, e = "snap" }, { 0.78, -30, 0, 0 }, { 1.0, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.18, -8, 20, 0 }, { 0.3, 20, -34, 8, e = "snap" }, { 0.44, 20, 34, -8, e = "snap" }, { 0.54, 4, 0, 0 }, { 0.6, 34, 0, 0, e = "snap" }, { 1.0, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.18, -40, 0, 0 }, { 0.44, -34, 0, 0 }, { 0.6, -46, 0, 0 }, { 0.8, -10, 0, 0 }, { 1.0, 0, 0, 0 } },
			ArmR = { { 0, 8, 0, 8 }, { 0.18, 150, 0, 62, e = "out" }, { 0.3, 62, 40, -8, e = "snap" }, { 0.42, 60, 44, -6 }, { 0.54, 172, 0, 34, e = "out" }, { 0.6, 58, 0, 6, e = "snap" }, { 0.78, 50, 0, 8 }, { 1.0, 8, 0, 8 } },
			ArmL = { { 0, 8, 0, -8 }, { 0.18, -30, 0, -26 }, { 0.32, 152, 0, -62, e = "out" }, { 0.44, 62, -40, 8, e = "snap" }, { 0.54, 172, 0, -34, e = "out" }, { 0.6, 58, 0, -6, e = "snap" }, { 0.78, 50, 0, -8 }, { 1.0, 8, 0, -8 } },
			ForeR = { { 0, 24, 0, 0 }, { 0.18, 74, 0, 0 }, { 0.3, 12, 0, 0, e = "snap" }, { 0.54, 70, 0, 0 }, { 0.6, 8, 0, 0, e = "snap" }, { 1.0, 24, 0, 0 } },
			ForeL = { { 0, 24, 0, 0 }, { 0.32, 74, 0, 0 }, { 0.44, 12, 0, 0, e = "snap" }, { 0.54, 70, 0, 0 }, { 0.6, 8, 0, 0, e = "snap" }, { 1.0, 24, 0, 0 } },
		}, { { 0, 20 }, { 0.18, 8, -10 }, { 0.3, 22, 12, e = "snap" }, { 0.44, 22, -12, e = "snap" }, { 0.54, 2 }, { 0.6, 34, e = "snap" }, { 1.0, 20 } }),
		faces = { { 0, "strain" }, { 0.3, "attack" }, { 0.8, "calm" } }, cues = { { 0.12, "chatter" }, { 0.3, "scratch" }, { 0.44, "scratch" }, { 0.6, "slash" } },
	})
	-- it strikes its tail along the floor, and then whips it over its own head three times
	local function whip(a: number, b: number): { any }
		return { { 0, 20 }, { 0.22, -9, 14, e = "out" }, { 0.44, -9, -16, e = "snap" }, { 0.62, 22, 0, e = "out" }, { 0.7, b, 0, e = "snap" }, { 0.8, a }, { 0.92, b, 5, e = "snap" }, { 1.02, a }, { 1.14, b, -5, e = "snap" }, { 1.3, b - 4 }, { 1.6, 20 } }
	end
	clip("special", {
		length = 1.6, hit = 0.7, fade = 0.06,
		keys = tail({
			Hips = { { 0, 0, 0, 0 }, { 0.22, 8, -26, 0, y = -0.2 }, { 0.44, 8, 26, 0, y = -0.2, e = "snap" }, { 0.62, 14, 0, 0, y = 0.1 }, { 0.7, -26, 0, 0, y = -0.16, e = "snap" }, { 0.8, -10, 0, 0, y = 0.06 }, { 0.92, -28, 0, 0, y = -0.18, e = "snap" }, { 1.02, -10, 0, 0, y = 0.06 }, { 1.14, -34, 0, 0, y = -0.24, e = "snap" }, { 1.3, -28, 0, 0, y = -0.2 }, { 1.6, 0, 0, 0 } },
			Chest = { { 0, 0, 0, 0 }, { 0.44, 4, 16, 0 }, { 0.62, 16, 0, 0 }, { 0.7, -34, 0, 0, e = "snap" }, { 1.3, -34, 0, 0 }, { 1.6, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.22, 0, 40, 0 }, { 0.44, 0, -46, 0 }, { 0.62, 0, 0, 0 }, { 0.7, 44, 0, 0, e = "snap" }, { 1.3, 48, 0, 0 }, { 1.6, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.5, -10, 0, 0 }, { 0.7, -46, 0, 0, e = "snap" }, { 1.3, -40, 0, 0 }, { 1.6, 0, 0, 0 } },
			ArmL = { { 0, 8, 0, -8 }, { 0.44, 30, 0, -40 }, { 0.7, 64, 0, -30, e = "snap" }, { 1.3, 62, 0, -30 }, { 1.6, 8, 0, -8 } },
			ArmR = { { 0, 8, 0, 8 }, { 0.44, 30, 0, 40 }, { 0.7, 64, 0, 30, e = "snap" }, { 1.3, 62, 0, 30 }, { 1.6, 8, 0, 8 } },
			ForeL = { { 0, 24, 0, 0 }, { 0.7, 10, 0, 0 }, { 1.6, 24, 0, 0 } }, ForeR = { { 0, 24, 0, 0 }, { 0.7, 10, 0, 0 }, { 1.6, 24, 0, 0 } },
		}, whip(20, 45)),
		faces = { { 0, "strain" }, { 0.7, "attack" }, { 1.4, "calm" } }, cues = { { 0.36, "match" }, { 0.5, "ignite" } },
	})
	-- one turn in the air, and the match comes down first
	clip("ultimate", {
		length = 1.6, hit = 0.8, fade = 0.06,
		keys = tail({
			Hips = { { 0, 0, 0, 0 }, { 0.2, 10, 0, 0, y = -0.4 }, { 0.46, -30, 0, 0, y = 2.2, e = "out" }, { 0.66, -110, 0, 0, y = 3.4 }, { 0.8, -196, 0, 0, y = 2.2, e = "in" }, { 0.96, -206, 0, 0, y = 2.3 }, { 1.2, -330, 0, 0, y = 0.8 }, { 1.3, -360, 0, 0, y = -0.3, e = "out" }, { 1.5, -360, 0, 0, y = 0 }, { 1.6, -360, 0, 0 } },
			Chest = { { 0, 0, 0, 0 }, { 0.2, -14, 0, 0 }, { 0.46, 20, 0, 0 }, { 0.66, -30, 0, 0 }, { 0.8, -44, 0, 0 }, { 0.96, -44, 0, 0 }, { 1.3, -30, 0, 0 }, { 1.6, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.46, 24, 0, 0 }, { 0.8, -30, 0, 0 }, { 1.3, 34, 0, 0 }, { 1.6, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.3, -40, 0, 0 }, { 1.2, -40, 0, 0 }, { 1.6, 0, 0, 0 } },
			ArmL = { { 0, 8, 0, -8 }, { 0.2, -40, 0, -20 }, { 0.46, 160, 0, -30, e = "out" }, { 0.8, 60, 0, -60 }, { 1.3, 60, 0, -30 }, { 1.6, 8, 0, -8 } },
			ArmR = { { 0, 8, 0, 8 }, { 0.2, -40, 0, 20 }, { 0.46, 160, 0, 30, e = "out" }, { 0.8, 60, 0, 60 }, { 1.3, 60, 0, 30 }, { 1.6, 8, 0, 8 } },
			ForeL = { { 0, 24, 0, 0 }, { 1.6, 24, 0, 0 } }, ForeR = { { 0, 24, 0, 0 }, { 1.6, 24, 0, 0 } },
			LegL = { { 0, 0, 0, 0 }, { 0.46, -20, 0, 0 }, { 0.7, 50, 0, 0 }, { 1.1, 40, 0, 0 }, { 1.3, 0, 0, 0 } },
			LegR = { { 0, 0, 0, 0 }, { 0.46, -30, 0, 0 }, { 0.7, 60, 0, 0 }, { 1.1, 50, 0, 0 }, { 1.3, 0, 0, 0 } },
		}, { { 0, 20 }, { 0.2, 36 }, { 0.46, -4, e = "out" }, { 0.66, 6 }, { 0.8, 12, e = "snap" }, { 0.96, 10 }, { 1.3, 26 }, { 1.6, 20 } }),
		faces = { { 0, "strain" }, { 0.4, "attack" }, { 1.4, "calm" } }, cues = { { 0.1, "laugh" }, { 0.3, "ignite" } },
	}, { LegL = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0 }, { 0.32, 0, 0, 0, free = 1 }, { 1.26, 0, 0, 0, free = 1 }, { 1.3, 0, 0, 0 }, { 1.6, 0, 0, 0 } }, LegR = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0 }, { 0.32, 0, 0, 0, free = 1 }, { 1.26, 0, 0, 0, free = 1 }, { 1.3, 0, 0, 0 }, { 1.6, 0, 0, 0 } } })
	-- one hand comes out of a heap of ash, then all the rest at once
	clip("appear", {
		length = 1.4, fade = 0,
		keys = tail({
			Hips = { { 0, 0, 0, 0, y = -5.2 }, { 0.2, 0, 0, 0, y = -5.2 }, { 0.36, 0, -30, 0, y = -2.9, e = "back" }, { 0.62, 0, -30, 0, y = -3.0 }, { 0.8, 10, 10, 0, y = 1.4, e = "out" }, { 1.0, -10, 0, 0, y = -0.3, e = "in" }, { 1.2, 0, 0, 0 }, { 1.4, 0, 0, 0 } },
			Chest = { { 0, 0, 0, 0 }, { 0.62, -20, 0, 0 }, { 0.8, 26, 0, 0, e = "out" }, { 1.0, -26, 0, 0 }, { 1.4, 0, 0, 0 } },
			Head = { { 0, -30, 0, 0 }, { 0.62, -30, 0, 0 }, { 0.8, -24, 0, 0 }, { 1.0, 16, 0, 0 }, { 1.1, 20, 26, 20, e = "snap" }, { 1.17, 20, -26, -20, e = "snap" }, { 1.24, 10, 20, 14, e = "snap" }, { 1.4, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.7, -40, 0, 0 }, { 1.0, -20, 0, 0 }, { 1.4, 0, 0, 0 } },
			ArmR = { { 0, 172, 0, 0 }, { 0.36, 176, 0, 6 }, { 0.5, 170, 0, -8 }, { 0.62, 176, 0, 10 }, { 0.8, 150, 0, 60, e = "out" }, { 1.0, 40, 0, 20 }, { 1.4, 8, 0, 8 } },
			ArmL = { { 0, 0, 0, -8 }, { 0.62, 0, 0, -8 }, { 0.8, 150, 0, -60, e = "out" }, { 1.0, 40, 0, -20 }, { 1.4, 8, 0, -8 } },
			ForeR = { { 0, 0, 0, 0 }, { 0.62, 0, 0, 0 }, { 1.4, 24, 0, 0 } }, ForeL = { { 0, 24, 0, 0 }, { 1.4, 24, 0, 0 } },
		}, { { 0, 10 }, { 0.8, 0 }, { 1.0, 34, e = "snap" }, { 1.4, 20 } }),
		cues = { { 0.34, "scrape" }, { 0.72, "dart" }, { 0.8, "cry" }, { 1.0, "land" }, { 1.12, "sneeze" } },
	}, { LegL = { { 0, 0, 0, 0, free = 1 }, { 0.96, 0, 0, 0, free = 1 }, { 1.0, 0, 0, 0 }, { 1.4, 0, 0, 0 } }, LegR = { { 0, 0, 0, 0, free = 1 }, { 0.96, 0, 0, 0, free = 1 }, { 1.0, 0, 0, 0 }, { 1.4, 0, 0, 0 } } })
	-- a hit turns it once around itself. It holds its head and is furious
	clip("hurt", {
		length = 0.7, fade = 0.03,
		keys = tail({
			Hips = { { 0, 0, 0, 0 }, { 0.08, 16, 40, 12, y = 0.5, z = 0.4, e = "out" }, { 0.26, 6, 300, -8, y = 0.2, z = 0.5 }, { 0.36, -6, 360, 0, y = -0.3, z = 0.4 }, { 0.52, 0, 360, 0, z = 0.1 }, { 0.7, 0, 360, 0 } },
			Chest = { { 0, 0, 0, 0 }, { 0.08, 26, 0, 10, e = "out" }, { 0.36, -30, 0, 0 }, { 0.7, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.08, 26, 20, 20, e = "out" }, { 0.36, -20, 0, 0 }, { 0.5, 14, 0, 0, e = "back" }, { 0.7, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.08, -44, 0, 0 }, { 0.36, -4, 0, 0 }, { 0.5, -30, 0, 0 }, { 0.7, 0, 0, 0 } },
			ArmL = { { 0, 8, 0, -8 }, { 0.08, 40, 0, -100, e = "out" }, { 0.36, 120, 0, -20 }, { 0.7, 8, 0, -8 } },
			ArmR = { { 0, 8, 0, 8 }, { 0.08, 40, 0, 100, e = "out" }, { 0.36, 120, 0, 20 }, { 0.7, 8, 0, 8 } },
			ForeL = { { 0, 24, 0, 0 }, { 0.36, 100, 0, 0 }, { 0.7, 24, 0, 0 } }, ForeR = { { 0, 24, 0, 0 }, { 0.36, 100, 0, 0 }, { 0.7, 24, 0, 0 } },
		}, { { 0, 20 }, { 0.08, -6, e = "out" }, { 0.36, 30 }, { 0.7, 20 } }),
		faces = { { 0, "hurt" }, { 0.45, "strain" } }, cues = { { 0.02, "crack" }, { 0.44, "growl" } },
	}, { LegL = { { 0, 0, 0, 0, free = 1 }, { 0.34, 0, 0, 0, free = 1 }, { 0.36, 0, 0, 0.4 }, { 0.52, 0, 0, 0.1 }, { 0.7, 0, 0, 0 } }, LegR = { { 0, 0, 0, 0, free = 1 }, { 0.34, 0, 0, 0, free = 1 }, { 0.36, 0, 0, 0.4 }, { 0.52, 0, 0, 0.1 }, { 0.7, 0, 0, 0 } } })
	-- it looks at its hands, which are crumbling, and then it is a heap again
	clip("fall", {
		length = 1.7, hold = true, fade = 0.05,
		keys = tail({
			Hips = { { 0, 0, 0, 0 }, { 0.12, 14, 0, 0, z = 0.3, e = "out" }, { 0.4, 0, 0, 0, z = 0.3 }, { 0.8, -6, 0, 4, y = -0.5, z = 0.3 }, { 1.3, -20, 0, 8, y = -4.6, z = 0.2, e = "in" }, { 1.7, -20, 0, 8, y = -5.6 } },
			Chest = { { 0, 0, 0, 0 }, { 0.12, 24, 0, 0, e = "out" }, { 0.4, -6, 0, 0 }, { 0.8, -20, 0, 0 }, { 1.3, 10, 0, 0 }, { 1.7, 10, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.12, 30, 0, 0, e = "out" }, { 0.4, -30, 0, 0 }, { 0.8, -26, 0, 0 }, { 1.0, 40, 0, 0, e = "out" }, { 1.7, 44, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.12, -40, 0, 0 }, { 0.4, -10, 0, 0 }, { 1.0, -44, 0, 0 }, { 1.7, -30, 0, 0 } },
			ArmL = { { 0, 8, 0, -8 }, { 0.12, 60, 0, -80, e = "out" }, { 0.4, 62, 0, 0 }, { 0.8, 60, 0, -4 }, { 1.0, 160, 0, -30, e = "out" }, { 1.7, 170, 0, -14 } },
			ArmR = { { 0, 8, 0, 8 }, { 0.12, 60, 0, 80, e = "out" }, { 0.4, 62, 0, 0 }, { 0.8, 60, 0, 4 }, { 1.0, 160, 0, 30, e = "out" }, { 1.7, 170, 0, 14 } },
			ForeL = { { 0, 24, 0, 0 }, { 0.4, 66, 0, 0 }, { 0.8, 66, 0, 0 }, { 1.0, 10, 0, 0 }, { 1.7, 0, 0, 0 } }, ForeR = { { 0, 24, 0, 0 }, { 0.4, 66, 0, 0 }, { 0.8, 66, 0, 0 }, { 1.0, 10, 0, 0 }, { 1.7, 0, 0, 0 } },
		}, { { 0, 20 }, { 0.12, 0, e = "out" }, { 0.8, -4 }, { 1.7, 0 } }),
		faces = { { 0, "hurt" }, { 1.2, "blink" } }, cues = { { 0.1, "cry" }, { 0.85, "crumble" } },
	}, { LegL = { { 0, 0, 0, 0 }, { 0.12, 0, 0, 0.3 }, { 0.8, 0, 0, 0.3 }, { 0.9, 0, 0, 0.3, free = 1 }, { 1.7, 0, 0, 0.3, free = 1 } }, LegR = { { 0, 0, 0, 0 }, { 0.12, 0, 0, 0.3 }, { 0.8, 0, 0, 0.3 }, { 0.9, 0, 0, 0.3, free = 1 }, { 1.7, 0, 0, 0.3, free = 1 } } })
	-- it has won: from one foot to the other with its fists in the air, and its match burns like a torch
	clip("happy", {
		length = 1.44, loop = true,
		waves = { { "Jaw", "rx", 14, 0.24 }, { "Tail3", "ry", 10, 0.36 }, { "Tail4", "ry", 14, 0.36, -0.06 }, { "Tail5", "ry", 16, 0.36, -0.12 }, { "EarL", "rz", 10, 0.36 }, { "EarR", "rz", -10, 0.36 } },
		keys = tail({
			Hips = { { 0, 0, 0, 12, x = 0.2 }, { 0.18, 4, 10, 0, y = 0.7, e = "out" }, { 0.36, 0, 16, -12, x = -0.2, e = "in" }, { 0.54, 4, -10, 0, y = 0.7, e = "out" }, { 0.72, 0, -16, 12, x = 0.2, e = "in" }, { 0.94, -10, 60, 0, y = 1.3, e = "out" }, { 1.2, 0, 360, 0, y = 0.0, e = "in" }, { 1.3, 0, 360, 0, y = -0.24 }, { 1.44, 0, 360, 12, x = 0.2 } },
			Chest = { { 0, 6, 0, -14 }, { 0.36, 6, 0, 14 }, { 0.72, 6, 0, -14 }, { 0.94, 20, 0, 0 }, { 1.3, -16, 0, 0 }, { 1.44, 6, 0, -14 } },
			Head = { { 0, -16, 0, 16 }, { 0.36, -16, 0, -16 }, { 0.72, -16, 0, 16 }, { 0.94, -26, 0, 0 }, { 1.3, 4, 0, 0 }, { 1.44, -16, 0, 16 } },
			ArmR = { { 0, 170, 0, 30 }, { 0.18, 120, 0, 40 }, { 0.36, 174, 0, 10, e = "snap" }, { 0.54, 120, 0, 40 }, { 0.72, 170, 0, 30, e = "snap" }, { 0.94, 90, 0, 90 }, { 1.2, 90, 0, 90 }, { 1.3, 40, 0, 40 }, { 1.44, 170, 0, 30, e = "back" } },
			ArmL = { { 0, 174, 0, -10 }, { 0.18, 120, 0, -40 }, { 0.36, 170, 0, -30, e = "snap" }, { 0.54, 120, 0, -40 }, { 0.72, 174, 0, -10, e = "snap" }, { 0.94, 90, 0, -90 }, { 1.2, 90, 0, -90 }, { 1.3, 40, 0, -40 }, { 1.44, 174, 0, -10, e = "back" } },
			ForeR = { { 0, 20, 0, 0 }, { 0.18, 70, 0, 0 }, { 0.36, 10, 0, 0 }, { 0.54, 70, 0, 0 }, { 0.72, 20, 0, 0 }, { 1.44, 20, 0, 0 } },
			ForeL = { { 0, 10, 0, 0 }, { 0.18, 70, 0, 0 }, { 0.36, 20, 0, 0 }, { 0.54, 70, 0, 0 }, { 0.72, 10, 0, 0 }, { 1.44, 10, 0, 0 } },
		}, { { 0, 24 }, { 1.44, 24 } }),
		faces = { { 0, "happy" } }, cues = { { 0.1, "laugh" }, { 0.94, "flare" } },
	}, {
		LegL = { { 0, 0.05, 0.5, -0.3 }, { 0.18, 0, 0.7, 0 }, { 0.36, 0, 0, 0 }, { 0.44, 0, 0, 0 }, { 0.54, 0, 0.7, 0 }, { 0.72, 0.05, 0.5, -0.3 }, { 0.8, 0, 0, 0, free = 1 }, { 1.18, 0, 0, 0, free = 1 }, { 1.2, 0, 0, 0 }, { 1.32, 0, 0, 0 }, { 1.44, 0.05, 0.5, -0.3 } },
		LegR = { { 0, 0, 0, 0 }, { 0.08, 0, 0, 0 }, { 0.18, 0, 0.7, 0 }, { 0.36, -0.05, 0.5, -0.3 }, { 0.54, 0, 0.7, 0 }, { 0.72, 0, 0, 0 }, { 0.8, 0, 0, 0, free = 1 }, { 1.18, 0, 0, 0, free = 1 }, { 1.2, 0, 0, 0 }, { 1.44, 0, 0, 0 } },
	})

	-- ───── ash, sparks and the match ─────
	-- the heap it comes from and goes back to: lumps of ash, the last ones on top. on: how large it is
	local function heap(d: Kit.Draw, at: Vector3, on: number)
		if on <= 0.02 then
			return
		end
		d:ball(CFrame.new(at), Vector3.new(3.4, 0.5, 3.1) * on, ASH_DARK, 1, "sand")
		local lumps = if d.low then 6 else 12
		for i = 1, lumps do
			local a, far = i * 2.4, math.sqrt((lumps - i) / lumps)
			local size = 0.66 + 0.44 * Ease.rand(i * 5)
			local spot = at + Vector3.new(math.cos(a) * 1.25 * far, (0.86 - 0.7 * far) * on, math.sin(a) * 1.15 * far)
			d:box(CFrame.new(spot) * CFrame.Angles(i, a, i * 0.7), Vector3.new(size, size * 0.7, size * 0.86) * on, if i % 3 == 0 then ASH else ASH_DARK, 1, "sand")
		end
		for i = 1, if d.low then 3 else 9 do
			local a = i * 2.4
			local far = 0.5 + 1.0 * Ease.rand(i * 3)
			local spot = CFrame.new(at + Vector3.new(math.cos(a) * far, (0.86 - 0.44 * far) * on, math.sin(a) * far)) * CFrame.Angles(i, a, 0.6)
			if i % 3 == 0 then
				d:box(spot, Vector3.new(0.1, 0.8 * on, 0.1), hex("312C2E"), 1, "basalt")
			else
				d:box(spot, Vector3.new(0.26, 0.12, 0.2) * on, if i % 3 == 1 then ASH else EMBER, 1, if i % 3 == 1 then "sand" else nil)
			end
		end
	end
	s:aura(function(d, t, c)
		local fall, appear = c.clip("fall"), c.clip("appear")
		local gone = if fall then Ease.at(fall, 0.8, 1.35) else 0
		local on = c.power * (1 - gone) * (if appear then Ease.at(appear, 0.6, 0.9) else 1)
		local floor: Vector3 = c.root.Position
		if fall then
			heap(d, floor, Ease.outCubic(Ease.at(fall, 0.7, 1.3)))
			d:light(floor + Vector3.new(0, 0.8, 0), EMBER, 6, 1.2 * Ease.at(fall, 0.7, 1.2) * (1 - Ease.at(fall, 1.3, 2.6)))
			if fall > 0.8 then
				d:emit("ash", CFrame.new(floor + Vector3.new(0, 0.8, 0)), Vector3.new(1.2, 0.6, 1.2), 0.4, 1 - Ease.at(fall, 1.3, 2.4))
			end
		elseif appear then
			heap(d, floor, Ease.outCubic(Ease.at(appear, 0, 0.2)) * (1 - Ease.at(appear, 0.72, 1.0)))
			if appear > 0.7 and appear < 1.3 then
				d:sparks(floor + Vector3.new(0, 1, 0), appear - 0.7, { n = 14, seed = 4, color = SPARK, color2 = EMBER, up = Vector3.new(0, 1, 0), speed = 17, spread = 0.5, gravity = 34, size = 0.12, long = 0.5, life = 0.6 })
				d:emit("ash", CFrame.new(floor + Vector3.new(0, 1, 0)), Vector3.new(1.4, 0.8, 1.4), 0.7, 1.4)
			end
		end
		-- the match on its tail: it smokes, and when it means it, it burns
		local tip: Vector3 = (c.bone("Tail5") * CFrame.new(0, 0, 0.8)).Position
		local special, ultimate = c.clip("special"), c.clip("ultimate")
		local lit = (if special then Ease.at(special, 0.34, 0.46) * (1 - Ease.at(special, 1.36, 1.55)) else 0)
			+ (if ultimate then Ease.at(ultimate, 0.16, 0.3) * (1 - Ease.at(ultimate, 0.8, 0.9)) else 0)
			+ (if c.clip("happy") then 0.9 else 0)
		if lit > 0.02 then
			for i = 0, if d.low then 0 else 2 do
				local own = t * 3 + i * 0.33
				Blaze.tongue(d, tip - Vector3.new(0, 0.2, 0), Vector3.new(0, 1, 0), (1.9 - 0.3 * i) * lit, own % 1, t, i + math.floor(own), Blaze.fireTone, true)
			end
			d:light(tip, EMBER, 11, 1.6 * lit * on)
			d:emit("embers", CFrame.new(tip), Vector3.new(0.4, 0.4, 0.4), 0.4, lit)
		elseif not d.low then
			local wave = Vector3.new(math.sin(t * 1.9), 0, math.cos(t * 1.4)) * 0.22
			local up = Vector3.new(0, 1, 0)
			d:lick(tip, tip + up * 0.5 + wave, tip + up * 1.1 - wave, tip + up * 1.7 + wave * 2, 0.12, 0.5, PUFF, PUFF_FADE, 0.75 * on, "dark")
		end
		-- the ash comes off when it moves, most of all when it scratches itself, and then it sneezes
		d:emit("ash", c.bone("Chest") * CFrame.new(0, 0.6, 0), Vector3.new(1.1, 0.7, 0.8), 0.22, 0.6 * on)
		d:emit("embers", c.bone("Chest") * CFrame.new(0, 0.7, 0.4), Vector3.new(0.9, 0.5, 0.5), 0.25, 0.4 * on)
		local idle = c.clip("idle")
		if idle then
			local now = t % L
			if now > 2.0 and now < 2.95 then
				d:emit("ash", c.bone("HandR") * CFrame.new(0, -0.8, -0.3), Vector3.new(0.4, 0.3, 0.4), 0.4, 1.6 * on)
			end
			local h = now - 3.62
			if h >= 0 and h < 0.7 then
				local mouth: CFrame = c.socket("Mouth")
				local way = c.root.LookVector
				d:sparks(mouth.Position, h, { n = if d.low then 6 else 16, seed = 7, color = SPARK, color2 = EMBER, up = way, speed = 9, spread = 0.2, gravity = 12, size = 0.11, long = 0.4, life = 0.7 })
				for i = 1, if d.low then 1 else 3 do
					local to = mouth.Position + way * (0.6 + 3.4 * Ease.outCubic(math.min(1, h / 0.4)) * (0.6 + 0.2 * i)) + Vector3.new(0, 0.3 * i - 0.6 + h, 0)
					d:lick(mouth.Position, mouth.Position:Lerp(to, 0.4), mouth.Position:Lerp(to, 0.7), to, 0.2, 0.9, PUFF, PUFF_FADE, (1 - h / 0.7) * on, "soft")
				end
			end
		end
	end)
	Tier(s, "common", { wide = 1.8, tall = 4 })
end
