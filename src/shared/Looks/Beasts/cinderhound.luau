--!strict
-- Cinder Hound, common: a sighthound split out of one burnt log. It is so thin that the wind goes through it, and it has no fire left
-- except in its paws. Its mane and its tail are smoke.
-- Habit: it lifts one paw and points at what it has seen, then shakes the ash off, from the nose to the tail.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Grim = require(script.Parent.Shared.Grim)
local Spot = require(script.Parent.Shared.Spot)
local Tier = require(script.Parent.Shared.Tier)
local Ease, Blaze, Legs = Kit.Ease, Kit.Blaze, Kit.Legs

local hex = Color3.fromHex
local EMBER, SCORCH = hex("FF7A22"), hex("141114")
local SMOKE, SMOKE_FADE = { hex("2E2B30"), hex("4B474D"), hex("6A656B") }, { 0.9, 1, 0.7, 0 }
local GLOW: any = { mat = "neon", shadow = false, line = false }
local PAWS: { { any } } = { { "LegFLb", -1.9, -0.24 }, { "LegFRb", -1.9, -0.24 }, { "LegBLb", -2.2, 0.42 }, { "LegBRb", -2.2, 0.42 } }

return function(s: Kit.Builder)
	s:palette({ coal = "35333B", split = "47444C", ash = "938D88", pale = "BDB4A8", glow = "F2621C", hot = "FFC466", void = "121014" })
	s:grain({ coal = "basalt", split = "basalt", ash = "limestone", pale = "limestone" })
	s.info.side = 0.7

	s:bone("Body", "Root", { 0, 3.55, 0.1 })
	s:bone("Chest", "Body", { 0, 0, -0.95 })
	s:bone("Hips", "Body", { 0, 0.1, 1.05 })
	s:bone("Neck", "Chest", { 0, 0.5, -0.55 })
	s:bone("Head", "Neck", { 0, 1.3, -0.6 })
	s:bone("Jaw", "Head", { 0, -0.12, -0.2 })

	-- a thin line of fire where the log has split
	local function seam(bone: string, size: { number }, at: { number }, rot: { number }?, d: number?)
		s:box(bone, size, at, "glow", { mat = "neon", shadow = false, line = false, rot = rot, d = d })
	end

	-- ───── chest: deep as a keel, three split pieces that do not touch ─────
	s:soft("Chest", { 1.12, 1.0, 1.7 }, { 0, 0.24, -0.02 }, "coal", 0.2)
	s:soft("Chest", { 0.84, 0.74, 1.4 }, { 0, -0.6, -0.16 }, "split", 0.24, { rot = { 7, 0, 0 } })
	s:box("Chest", { 0.42, 0.56, 0.96 }, { 0, -1.04, -0.34 }, "coal", { rot = { 20, 0, 0 } })
	seam("Chest", { 0.86, 0.1, 1.36 }, { 0, -0.25, -0.08 })
	seam("Chest", { 0.44, 0.08, 0.9 }, { 0, -0.88, -0.24 }, { 12, 0, 0 }, 2)
	s:mirror(function(side)
		-- shoulder blade and the light edges of the split wood over the ribs
		s:box("Chest", { 0.26, 1.34, 0.72 }, { side * 0.6, 0.2, -0.22 }, "split", { rot = { 24, 0, side * 7 } })
		Grim.blade(s, "Chest", { side * 0.75, 0.94, 0.02 }, { side * 0.74, -0.52, -0.66 }, 0.2, 0.08, "ash", nil, { side, 0, 0 })
		for i = 0, 2 do
			Grim.blade(s, "Chest", { side * (0.6 - 0.05 * i), 0.34 - 0.36 * i, 0.72 - 0.12 * i }, { side * (0.44 - 0.04 * i), -0.02 - 0.42 * i, -0.02 - 0.1 * i }, 0.17, 0.08, "ash", { d = if i == 1 then 1 else 2 }, { side, 0, 0 })
		end
	end)
	-- ───── waist: almost nothing ─────
	s:soft("Body", { 0.62, 0.66, 1.5 }, { 0, 0.28, 0.16 }, "split", 0.14)
	seam("Body", { 0.5, 0.07, 1.2 }, { 0, -0.06, 0.16 })
	for i = 0, 3 do
		Grim.blade(s, if i < 2 then "Chest" else "Body", { 0, 0.62, (if i < 2 then 0.0 else -0.75) + 0.6 * i - 0.2 }, { 0, 1.06 - 0.07 * i, (if i < 2 then 0.0 else -0.75) + 0.6 * i + 0.32 }, 0.34, 0.12, if i % 2 == 0 then "coal" else "ash", { d = if i % 2 == 0 then 1 else 2 }, { 1, 0, 0 })
	end
	-- ───── hips ─────
	s:soft("Hips", { 0.92, 0.96, 1.05 }, { 0, 0.1, 0.02 }, "coal", 0.2)
	seam("Hips", { 0.96, 0.08, 0.8 }, { 0, 0.02, 0.04 }, { -14, 0, 0 })

	-- ───── neck: two pieces, long and proud ─────
	s:box("Neck", { 0.62, 0.86, 0.76 }, { 0, 0.26, -0.12 }, "coal", { rot = { -24, 0, 0 } })
	s:box("Neck", { 0.48, 0.82, 0.58 }, { 0, 0.94, -0.42 }, "split", { rot = { -26, 0, 0 } })
	seam("Neck", { 0.46, 0.1, 0.54 }, { 0, 0.6, -0.27 }, { -24, 0, 0 })
	s:mirror(function(side)
		Grim.blade(s, "Neck", { side * 0.33, 0.5, 0.06 }, { side * 0.27, -0.42, 0.14 }, 0.22, 0.08, "ash", { d = 2 }, { side, 0, 0 })
	end)

	-- ───── head: a splinter with two eyes ─────
	s:soft("Head", { 0.56, 0.5, 0.78 }, { 0, 0.12, 0.02 }, "coal", 0.12)
	s:wedge("Head", { 0.4, 0.34, 1.3 }, { 0, 0.1, -0.98 }, "split")
	s:box("Head", { 0.42, 0.1, 1.26 }, { 0, -0.1, -0.96 }, "coal")
	s:box("Head", { 0.2, 0.15, 0.16 }, { 0, -0.02, -1.62 }, "void")
	s:mirror(function(side, L)
		Grim.blade(s, "Head", { side * 0.16, 0.24, -0.86 }, { side * 0.36, 0.42, 0.14 }, 0.16, 0.1, "ash", nil, { side * 0.5, 1, 0 })
		s:box("Head", { 0.08, 0.1, 0.34 }, { side * 0.26, 0.16, -0.38 }, "hot", { mat = "neon", shadow = false, line = false, rot = { -14, side * 12, 0 } })
		for i = 0, 2 do
			Grim.blade(s, "Head", { side * (0.13 + 0.03 * i), -0.13, -1.5 + 0.34 * i }, { side * (0.14 + 0.03 * i), -0.42 + 0.06 * i, -1.46 + 0.34 * i }, 0.12, 0.06, "pale", { d = if i == 0 then 1 else 2 }, { side, 0, 0 })
		end
		-- horns in three pieces that lie flat along the skull, a spark between them
		local from = Vector3.new(side * 0.2, 0.36, 0.12)
		for i, to in { Vector3.new(side * 0.32, 0.56, 0.62), Vector3.new(side * 0.4, 0.58, 1.12), Vector3.new(side * 0.4, 0.78, 1.56) } do
			local way = to - from
			local mid = from + way * 0.46
			s:box("Head", { 0.25 - 0.05 * i, way.Magnitude * 0.84, 0.25 - 0.05 * i }, { mid.X, mid.Y, mid.Z }, if i == 3 then "ash" else "split", { rot = Grim.lay(way) })
			if i > 1 then
				s:box("Head", { 0.15, 0.15, 0.15 }, { from.X, from.Y, from.Z }, "glow", GLOW)
			end
			from = to
		end
		-- ears: two long shards laid back
		s:bone("Ear" .. L, "Head", { side * 0.27, 0.2, 0.18 })
		s:tri("Ear" .. L, { 0, 0.16, -0.12 }, { 0, -0.22, 0.02 }, { side * 0.34, -0.02, 0.98 }, 0.09, "coal")
		s:sway({ "Ear" .. L }, { stiff = 120, damp = 8, lift = 16, wind = 4 })
	end)
	s:box("Jaw", { 0.32, 0.12, 1.12 }, { 0, -0.12, -0.68 }, "coal")
	s:box("Jaw", { 0.22, 0.06, 0.86 }, { 0, -0.03, -0.6 }, "glow", { mat = "neon", shadow = false, line = false, d = 2 })
	s:mirror(function(side)
		Grim.blade(s, "Jaw", { side * 0.12, -0.08, -1.12 }, { side * 0.13, 0.2, -1.16 }, 0.1, 0.06, "pale", { d = 2 }, { side, 0, 0 })
	end)

	-- ───── tail: two splinters, the rest is smoke ─────
	local tail = s:chain("Tail", "Hips", 4, { 0, 0.34, 0.46 }, { 0, 0.04, 0.52 })
	for i = 1, 3 do
		local w = 0.27 - 0.06 * i
		s:box(tail[i], { w, w, 0.5 }, { 0, 0, 0.24 }, if i == 3 then "glow" else "split", { mat = if i == 3 then "neon" else nil })
	end
	s:sway(tail, { stiff = 70, damp = 5, lift = 20, wind = 6 })

	-- ───── legs: stilts with burning feet ─────
	local legs = {} :: { [string]: any }
	local function paw(bone: string, at: { number })
		s:soft(bone, { 0.42, 0.3, 0.66 }, at, "coal", 0.08)
		s:box(bone, { 0.46, 0.09, 0.62 }, { at[1], at[2] - 0.07, at[3] }, "glow", GLOW)
		for k = -1, 1, 2 do
			Grim.blade(s, bone, { 0.11 * k, at[2] + 0.02, at[3] - 0.28 }, { 0.14 * k, at[2] - 0.12, at[3] - 0.6 }, 0.13, 0.08, "ash", { d = 2 }, { 0, 1, 0 })
		end
	end
	s:mirror(function(side, L)
		local f = "LegF" .. L
		s:bone(f, "Chest", { side * 0.46, -0.34, -0.12 })
		s:box(f, { 0.36, 1.36, 0.56 }, { 0, -0.56, 0.1 }, "coal", { rot = { -12, 0, 0 } })
		s:bone(f .. "b", f, { 0, -1.2, 0.25 })
		s:box(f .. "b", { 0.23, 1.74, 0.27 }, { 0, -0.92, -0.08 }, "split", { rot = { 6, 0, 0 } })
		seam(f .. "b", { 0.17, 0.1, 0.2 }, { 0, -0.02, 0.02 }, nil, 2)
		Grim.blade(s, f, { side * 0.02, -0.98, 0.3 }, { side * 0.02, -0.66, 0.66 }, 0.2, 0.1, "ash", { d = 2 }, { 1, 0, 0 })
		paw(f .. "b", { 0, -1.82, -0.3 })
		legs[f] = { low = f .. "b", foot = { 0, -1.99, -0.24 } }
		local b = "LegB" .. L
		s:bone(b, "Hips", { side * 0.42, -0.16, 0.12 })
		s:box(b, { 0.36, 1.5, 0.86 }, { side * 0.03, -0.52, -0.1 }, "coal", { rot = { 20, 0, 0 } })
		Grim.blade(s, b, { side * 0.23, 0.2, 0.2 }, { side * 0.22, -1.06, -0.34 }, 0.2, 0.08, "ash", { d = 2 }, { side, 0, 0 })
		s:bone(b .. "b", b, { 0, -1.24, -0.45 })
		s:box(b .. "b", { 0.24, 1.14, 0.32 }, { 0, -0.4, 0.35 }, "split", { rot = { -41, 0, 0 } })
		s:box(b .. "b", { 0.2, 1.3, 0.24 }, { 0, -1.44, 0.6 }, "coal", { rot = { 13, 0, 0 } })
		seam(b .. "b", { 0.15, 0.13, 0.18 }, { 0, -0.84, 0.74 }, nil, 2)
		paw(b .. "b", { 0, -2.12, 0.36 })
		legs[b] = { low = b .. "b", foot = { 0, -2.29, 0.42 } }
	end)

	s:trail("Head", { 0, 0.02, -1.5 }, { 0, -0.12, -1.5 }, "glow")
	s:socket("Mouth", "Head", { 0, -0.1, -1.6 })
	s:socket("ClawL", "LegFLb", { 0, -1.8, -0.5 })
	s:socket("ClawR", "LegFRb", { 0, -1.8, -0.5 })
	s:socket("Tail", "Tail4", { 0, 0, 0 })
	s:socket("Crown", "Head", { 0, 0.9, 0.3 })

	-- ───── animation: a dog that lives on speed ─────
	local function clip(name: string, def: { [string]: any }, feet: { [string]: { any } }?)
		s:clip(name, Legs.plant(s, legs, def, feet))
	end
	local function wag(waves: { any }, much: number, period: number): { any }
		for i = 1, 4 do
			table.insert(waves, { `Tail{i}`, "ry", much, period, -0.12 * i })
			table.insert(waves, { `Tail{i}`, "rx", much * 0.4, period * 2, -0.1 * i })
		end
		return waves
	end
	-- it points at what it has seen, one paw in the air. Then it shakes the ash off
	local L = 5.8
	local function shake(from: number, much: number): { any }
		local out = { { 0, 0, 0, 0 }, { from, 0, 0, 0 } } :: { any }
		for i = 1, 7 do
			table.insert(out, { from + 0.085 * i, 0, 0, (if i % 2 == 0 then -1 else 1) * much * (1 - 0.07 * i), e = "lin" })
		end
		table.insert(out, { from + 0.72, 0, 0, 0 })
		table.insert(out, { L, 0, 0, 0 })
		return out
	end
	clip("idle", {
		length = L, loop = true,
		waves = wag({ { "Body", "y", 0.035, 0.97 }, { "Chest", "rx", 1.6, 0.97, 0.1 }, { "Jaw", "rx", 3, 0.4833 } }, 9, 2.9),
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.5, 2, 0, -2, x = 0.12, z = 0.1 }, { 2.9, 2, 0, -2, x = 0.12, z = 0.1 }, { 3.3, -3, 0, 0, y = -0.2 }, { 4.3, -3, 0, 0, y = -0.2 }, { 4.8, 3, 0, 0, y = 0.08 }, { L, 0, 0, 0 } },
			Neck = { { 0, 4, 0, 0 }, { 0.45, -26, 0, 0, e = "out" }, { 1.5, -28, 0, 0 }, { 1.62, -24, 16, 0, e = "back" }, { 2.7, -26, 18, 0 }, { 3.2, -8, 0, 0 }, { 3.5, -14, 0, 0 }, { 4.2, -12, 0, 0 }, { 4.6, 14, 0, 0, e = "back" }, { 5.4, 12, 0, 0 }, { L, 4, 0, 0 } },
			Head = shake(3.36, 26),
			Chest = shake(3.44, 13),
			Hips = shake(3.54, 15),
			Jaw = { { 0, -10, 0, 0 }, { 0.5, 0, 0, 0 }, { 2.9, 0, 0, 0 }, { 4.6, -12, 0, 0 }, { L, -10, 0, 0 } },
			EarL = { { 0, 0, 0, 0 }, { 0.4, 34, 0, 0, e = "back" }, { 2.8, 34, 0, 0 }, { 3.2, 0, 0, 0 }, { L, 0, 0, 0 } },
			EarR = { { 0, 0, 0, 0 }, { 0.46, 34, 0, 0, e = "back" }, { 2.8, 34, 0, 0 }, { 3.2, 0, 0, 0 }, { L, 0, 0, 0 } },
		},
		faces = { { 0, "angry" } }, cues = { { 0.5, "sniff" }, { 3.4, "shake" } },
	}, { LegFR = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0 }, { 0.56, 0, 1.05, 0.05, e = "out" }, { 2.7, 0, 1.1, 0.05 }, { 2.95, 0, 0, 0, e = "in" }, { L, 0, 0, 0 } } })

	-- a light trot on the tips of its toes, the head does not move at all
	local W = 0.54
	local function trot(phase: number): { any }
		return Legs.pace(W, phase, 1.15, 0.85, 0.46)
	end
	clip("walk", {
		length = W, loop = true,
		waves = wag({ { "Body", "y", 0.13, W / 2, 0.1 }, { "Body", "rx", 2, W / 2 }, { "Chest", "rz", 3, W }, { "Hips", "rz", -4, W }, { "Neck", "rx", 3, W / 2, 0.3 }, { "Head", "rx", -3, W / 2, 0.3 } }, 12, W),
		keys = { Neck = { { 0, -10, 0, 0 } }, Head = { { 0, 6, 0, 0 } }, Jaw = { { 0, -8, 0, 0 } } },
		faces = { { 0, "angry" } }, cues = { { 0.02, "step" }, { W / 2, "step" } },
	}, { LegFL = trot(0), LegBR = trot(0.04), LegFR = trot(0.5), LegBL = trot(0.54) })

	-- the gallop of a sighthound: twice in every stride it does not touch the ground at all
	local R = 0.34
	local function leap(late: number, back: number, far: number): { any }
		local out = {}
		for i = 0, 12 do
			local a = ((i / 12 + late) % 1) * 2 * math.pi
			table.insert(out, { i / 12 * R, 0, 0.75 + 0.55 * math.sin(a), back - far * math.cos(a), free = 1, e = "lin" })
		end
		return out
	end
	clip("run", {
		length = R, loop = true, fade = 0.08,
		waves = wag({ { "Body", "rx", 13, R }, { "Body", "y", 0.42, R, 0.2 }, { "Chest", "rx", 15, R, 0.1 }, { "Hips", "rx", -26, R, 0.1 }, { "Neck", "rx", 9, R, 0.55 }, { "Head", "rx", -7, R, 0.5 } }, 8, R),
		keys = { Neck = { { 0, -46, 0, 0 } }, Head = { { 0, 34, 0, 0 } }, Jaw = { { 0, -14, 0, 0 } }, Body = { { 0, 0, 0, 0, y = -0.25 } }, Tail1 = { { 0, 14, 0, 0 } }, EarL = { { 0, -12, 0, 0 } }, EarR = { { 0, -12, 0, 0 } } },
		faces = { { 0, "angry" } }, cues = { { 0.05, "step" }, { R * 0.55, "step" } },
	}, { LegFL = leap(0, -0.2, 1.7), LegFR = leap(0.12, -0.2, 1.7), LegBL = leap(0.5, 0.2, 1.8), LegBR = leap(0.58, 0.2, 1.8) })

	-- Scorch Nip: in, three snaps from three sides, and out again before anybody turns round
	do
		local AT = { 0.4, 0.55, 0.7 }
		local neck, head, jaw = { { 0, 4, 0, 0 }, { 0.2, 26, 0, 0, e = "out" } } :: { any }, { { 0, 0, 0, 0 }, { 0.2, 8, 0, 0 } } :: { any }, { { 0, -10, 0, 0 }, { 0.24, -12, 0, 0 } } :: { any }
		for i, t in AT do
			local way = if i == 2 then -1 else 1
			table.insert(neck, { t - 0.07, -20, way * 34, 0, e = "out" })
			table.insert(neck, { t, -58, way * -12, 0, e = "in" })
			table.insert(head, { t - 0.07, 30, way * 16, way * 20 })
			table.insert(head, { t, 34, way * -20, way * -16, e = "in" })
			table.insert(jaw, { t - 0.05, -52, 0, 0, e = "out" })
			table.insert(jaw, { t, 0, 0, 0, e = "in" })
		end
		table.insert(neck, { 1.0, 4, 0, 0 })
		table.insert(head, { 1.0, 0, 0, 0 })
		table.insert(jaw, { 1.0, -10, 0, 0 })
		clip("attack", {
			length = 1.0, hit = 0.4,
			keys = {
				Body = { { 0, 0, 0, 0 }, { 0.18, -6, 0, 0, y = -0.7, z = 0.8, e = "out" }, { 0.32, 6, 0, 0, y = 0.1, z = -0.6, e = "in" }, { 0.4, -9, 8, 0, y = -0.35, z = -1.3 }, { 0.55, -9, -10, 0, y = -0.35, z = -1.45, x = 0.25 }, { 0.7, -11, 9, 0, y = -0.4, z = -1.6, x = -0.1 }, { 0.82, 14, 0, 0, y = 0.5, z = -0.7, e = "out" }, { 1.0, 0, 0, 0 } },
				Neck = neck, Head = head, Jaw = jaw,
				Hips = { { 0, 0, 0, 0 }, { 0.18, 16, 0, 0 }, { 0.34, -22, 0, 0, e = "out" }, { 0.7, -8, 0, 0 }, { 1.0, 0, 0, 0 } },
			},
			faces = { { 0, "angry" } }, cues = { { 0.4, "snap" }, { 0.55, "snap" }, { 0.7, "snap" } },
		}, {
			LegFL = { { 0, 0, 0, 0 }, { 0.2, 0, 0, 0 }, { 0.3, 0, 0.6, -1.0, free = 0.6 }, { 0.4, 0, 0, -1.6, free = 0, e = "in" }, { 0.74, 0, 0, -1.6 }, { 0.86, 0, 0.5, -0.6 }, { 0.96, 0, 0, 0 } },
			LegFR = { { 0, 0, 0, 0 }, { 0.2, 0, 0, 0 }, { 0.32, 0, 0.7, -0.7, free = 0.6 }, { 0.42, 0, 0, -1.2, free = 0, e = "in" }, { 0.72, 0, 0, -1.2 }, { 0.84, 0, 0.5, -0.4 }, { 0.96, 0, 0, 0 } },
			LegBL = { { 0, 0, 0, 0 }, { 0.26, 0, 0, 0 }, { 0.36, 0, 0.4, 0.2 }, { 0.46, 0, 0, -0.9, e = "in" }, { 0.76, 0, 0, -0.9 }, { 0.88, 0, 0.4, -0.3 }, { 0.98, 0, 0, 0 } },
			LegBR = { { 0, 0, 0, 0 }, { 0.28, 0, 0, 0 }, { 0.4, 0, 0.4, 0.1 }, { 0.5, 0, 0, -0.7, e = "in" }, { 0.78, 0, 0, -0.7 }, { 0.9, 0, 0.4, -0.2 }, { 0.98, 0, 0, 0 } },
		})
	end

	-- a gallop written out by hand, for clips that begin and end standing. from, to: seconds it runs, n strides
	local function bound(from: number, to: number, n: number, phase: number, far: number, stop: number): { any }
		local out = { { 0, 0, 0, 0 }, { from - 0.02, 0, 0, 0 } } :: { any }
		for i = 1, n * 6 - 1 do
			local a = (i / 6 + phase) * 2 * math.pi
			table.insert(out, { from + (to - from) * i / (n * 6), 0, 0.7 + 0.5 * math.sin(a), -far * math.cos(a), free = 1, e = "lin" })
		end
		table.insert(out, { to, 0, 0, 0, free = 0, e = "in" })
		table.insert(out, { stop, 0, 0, 0 })
		return out
	end
	-- Burning Trail: scrapes the floor twice until it catches fire, and is gone. It comes back along the same line
	clip("special", {
		length = 1.7, hit = 0.7,
		waves = { { "Body", "y", 0.05, 0.17 } },
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.3, -9, 0, 0, y = -0.8, z = 0.5, e = "out" }, { 0.62, -10, 0, 0, y = -0.95, z = 0.7 }, { 0.7, 9, 0, 0, y = 0.2, z = -0.5, e = "in" }, { 0.85, -9, 0, 0, y = 0 }, { 1.0, 9, 0, 0, y = 0.3 }, { 1.15, -9, 0, 0 }, { 1.3, 8, 0, 0, y = 0.2 }, { 1.48, -7, 0, 0, y = -0.5, z = 0.3 }, { 1.7, 0, 0, 0 } },
			Neck = { { 0, 4, 0, 0 }, { 0.3, -40, 0, 0 }, { 0.62, -46, 0, 0 }, { 0.72, -30, 0, 0 }, { 1.3, -44, 0, 0 }, { 1.5, 14, 0, 0, e = "back" }, { 1.7, 4, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.3, 30, 0, 0 }, { 1.3, 34, 0, 0 }, { 1.5, 0, 0, 0 }, { 1.7, 0, 0, 0 } },
			Hips = { { 0, 0, 0, 0 }, { 0.4, 14, 0, 0 }, { 0.72, -26, 0, 0, e = "out" }, { 0.87, 18, 0, 0 }, { 1.02, -24, 0, 0 }, { 1.17, 18, 0, 0 }, { 1.32, -20, 0, 0 }, { 1.5, 8, 0, 0 }, { 1.7, 0, 0, 0 } },
			Jaw = { { 0, -10, 0, 0 }, { 0.5, 0, 0, 0 }, { 0.7, -30, 0, 0 }, { 1.4, -24, 0, 0 }, { 1.7, -10, 0, 0 } },
		},
		faces = { { 0, "angry" } }, cues = { { 0.24, "scrape" }, { 0.46, "scrape" }, { 0.7, "whoosh" } },
	}, {
		LegFR = { { 0, 0, 0, 0 }, { 0.12, 0, 0.5, -0.7, e = "out" }, { 0.26, 0, 0, 0.6, e = "in" }, { 0.36, 0, 0.5, -0.7, e = "out" }, { 0.5, 0, 0, 0.6, e = "in" }, { 0.66, 0, 0, 0 }, { 0.78, 0, 0.7, -1.4, free = 1 }, { 0.92, 0, 0.6, 1.2, free = 1 }, { 1.06, 0, 0.7, -1.4, free = 1 }, { 1.2, 0, 0.6, 1.2, free = 1 }, { 1.4, 0, 0, -0.6, free = 0, e = "in" }, { 1.7, 0, 0, 0 } },
		LegFL = bound(0.7, 1.42, 2, 0.9, 1.5, 1.7),
		LegBL = bound(0.7, 1.46, 2, 0.45, 1.6, 1.7),
		LegBR = bound(0.7, 1.46, 2, 0.55, 1.6, 1.7),
	})

	-- Dead Heat: rounds and rounds, leaning in, then one jump into the middle and all four paws at once
	clip("ultimate", {
		length = 1.6, hit = 0.8, fade = 0.05,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.08, -8, 0, 0, y = -0.6, e = "out" }, { 0.2, 10, 0, -24, y = -0.2 }, { 0.32, -10, 0, -30, y = 0.1 }, { 0.44, 10, 0, -30, y = -0.2 }, { 0.54, 0, 0, -16, y = 0.4 }, { 0.68, 22, 0, 0, y = 1.4, e = "out" }, { 0.8, -14, 0, 0, y = -1.1, e = "in" }, { 0.9, -16, 0, 0, y = -1.2 }, { 1.2, -4, 0, 0, y = -0.5 }, { 1.6, 0, 0, 0 } },
			Hips = { { 0, 0, 0, 0 }, { 0.2, -24, 0, 0 }, { 0.32, 16, 0, 0 }, { 0.44, -24, 0, 0 }, { 0.66, -18, 0, 0 }, { 0.8, 26, 0, 0, e = "in" }, { 1.2, 6, 0, 0 }, { 1.6, 0, 0, 0 } },
			Neck = { { 0, 4, 0, 0 }, { 0.2, -40, 0, 0 }, { 0.5, -38, 0, 0 }, { 0.68, 12, 0, 0 }, { 0.8, -44, 0, 0, e = "in" }, { 1.02, 30, 0, 0, e = "back" }, { 1.35, 26, 0, 0 }, { 1.6, 4, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.2, 30, 0, 0 }, { 0.68, 10, 0, 0 }, { 0.8, 30, 0, 0 }, { 1.02, 14, 0, 0 }, { 1.6, 0, 0, 0 } },
			Jaw = { { 0, -10, 0, 0 }, { 0.68, -30, 0, 0 }, { 0.8, 0, 0, 0, e = "in" }, { 1.0, -50, 0, 0, e = "out" }, { 1.34, -44, 0, 0 }, { 1.46, 0, 0, 0, e = "in" }, { 1.6, -10, 0, 0 } },
		},
		faces = { { 0, "angry" } }, cues = { { 0.1, "whoosh" }, { 0.8, "slam" }, { 1.02, "bark" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.1, 0, 0, 0 }, { 0.2, 0, 0.6, -1.5, free = 1 }, { 0.32, 0, 0.8, 1.2, free = 1 }, { 0.44, 0, 0.6, -1.5, free = 1 }, { 0.66, 0, 1.0, -0.6, free = 1 }, { 0.8, -0.4, 0, -0.9, free = 0, e = "in" }, { 1.25, -0.4, 0, -0.9 }, { 1.4, 0, 0.3, -0.3 }, { 1.5, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0 }, { 0.1, 0, 0, 0 }, { 0.23, 0, 0.6, -1.5, free = 1 }, { 0.35, 0, 0.8, 1.2, free = 1 }, { 0.47, 0, 0.6, -1.5, free = 1 }, { 0.66, 0, 1.0, -0.6, free = 1 }, { 0.8, 0.4, 0, -0.9, free = 0, e = "in" }, { 1.3, 0.4, 0, -0.9 }, { 1.44, 0, 0.3, -0.3 }, { 1.54, 0, 0, 0 } },
		LegBL = { { 0, 0, 0, 0 }, { 0.12, 0, 0, 0 }, { 0.2, 0, 0.6, 1.5, free = 1 }, { 0.32, 0, 0.8, -1.2, free = 1 }, { 0.44, 0, 0.6, 1.5, free = 1 }, { 0.66, 0, 1.1, -0.4, free = 1 }, { 0.8, -0.3, 0, 0.5, free = 0, e = "in" }, { 1.3, -0.3, 0, 0.5 }, { 1.46, 0, 0, 0 } },
		LegBR = { { 0, 0, 0, 0 }, { 0.12, 0, 0, 0 }, { 0.22, 0, 0.6, 1.5, free = 1 }, { 0.34, 0, 0.8, -1.2, free = 1 }, { 0.46, 0, 0.6, 1.5, free = 1 }, { 0.66, 0, 1.1, -0.4, free = 1 }, { 0.8, 0.3, 0, 0.5, free = 0, e = "in" }, { 1.35, 0.3, 0, 0.5 }, { 1.5, 0, 0, 0 } },
	})

	-- a heap of coal on the floor opens two eyes, gets up and shakes itself
	clip("appear", {
		length = 1.6, fade = 0,
		keys = {
			Body = { { 0, 0, 0, 0, y = -2.75 }, { 0.36, 0, 0, 0, y = -2.7 }, { 0.62, -12, 0, 4, y = -1.7, e = "out" }, { 0.84, 4, 0, 0, y = 0.2, e = "out" }, { 1.0, 0, 0, 0 }, { 1.6, 0, 0, 0 } },
			Neck = { { 0, -76, 40, 0 }, { 0.34, -70, 40, 0 }, { 0.6, -30, 0, 0, e = "out" }, { 0.86, 24, 0, 0, e = "back" }, { 1.6, 4, 0, 0 } },
			Head = { { 0, 20, 20, 0 }, { 0.6, 10, 0, 0 }, { 0.92, 0, 0, 0 }, { 1.0, 0, 0, 26, e = "lin" }, { 1.08, 0, 0, -24, e = "lin" }, { 1.16, 0, 0, 20, e = "lin" }, { 1.24, 0, 0, -14, e = "lin" }, { 1.34, 0, 0, 0 }, { 1.6, 0, 0, 0 } },
			Hips = { { 0, 20, 0, 0 }, { 0.8, 0, 0, 0 }, { 1.06, 0, 0, 16, e = "lin" }, { 1.14, 0, 0, -16, e = "lin" }, { 1.22, 0, 0, 12, e = "lin" }, { 1.3, 0, 0, -8, e = "lin" }, { 1.4, 0, 0, 0 }, { 1.6, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.76, 0, 0, 0 }, { 0.86, -46, 0, 0, e = "out" }, { 0.98, 0, 0, 0, e = "in" }, { 1.6, -10, 0, 0 } },
		},
		faces = { { 0, "angry" } }, cues = { { 0.5, "step" }, { 0.86, "bark" }, { 1.0, "shake" } },
	})

	-- a hit goes right through something this thin: it is thrown round and hops away on three legs
	clip("hurt", {
		length = 0.44, fade = 0.03,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.07, 10, -26, 14, y = 0.2, z = 0.7, e = "out" }, { 0.2, 4, -16, 6, y = -0.3, z = 0.6 }, { 0.44, 0, 0, 0 } },
			Neck = { { 0, 4, 0, 0 }, { 0.07, 6, -44, 0, e = "out" }, { 0.44, 4, 0, 0 } }, Head = { { 0, 0, 0, 0 }, { 0.09, 6, -26, -30, e = "out" }, { 0.44, 0, 0, 0 } },
			Jaw = { { 0, -10, 0, 0 }, { 0.07, -50, 0, 0, e = "out" }, { 0.3, -20, 0, 0 }, { 0.44, -10, 0, 0 } }, EarL = { { 0, 0, 0, 0 }, { 0.08, -34, 0, 0 }, { 0.44, 0, 0, 0 } }, EarR = { { 0, 0, 0, 0 }, { 0.08, -34, 0, 0 }, { 0.44, 0, 0, 0 } },
		},
		faces = { { 0, "hurt" } },
	}, { LegFL = { { 0, 0, 0, 0 }, { 0.08, 0, 1.0, 0.2, e = "out" }, { 0.3, 0, 0.8, 0.2 }, { 0.44, 0, 0, 0 } } })

	-- the log falls apart into the pieces it was split into
	s:clip("fall", {
		length = 1.5, hold = true, fade = 0.05,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.14, 6, 0, 0, y = 0.25, e = "out" }, { 0.5, 0, 0, 10, y = -2.9, e = "in" }, { 0.6, 0, 0, 14, y = -2.7, e = "out" }, { 0.72, 0, 0, 12, y = -2.95, e = "in" }, { 1.5, 0, 0, 12, y = -2.95 } },
			Chest = { { 0, 0, 0, 0 }, { 0.46, 6, 0, 0 }, { 0.62, -10, 20, 40, x = -0.4, z = -0.5, y = 0.35, e = "out" }, { 0.82, 0, 26, 74, x = -0.7, z = -0.7, y = 0.1, e = "in" }, { 1.5, 0, 26, 74, x = -0.7, z = -0.7, y = 0.1 } },
			Hips = { { 0, 0, 0, 0 }, { 0.48, 0, 0, 0 }, { 0.66, 14, -16, -30, x = 0.4, z = 0.5, y = 0.3, e = "out" }, { 0.86, 0, -24, -80, x = 0.7, z = 0.7, y = 0, e = "in" }, { 1.5, 0, -24, -80, x = 0.7, z = 0.7, y = 0 } },
			Neck = { { 0, 4, 0, 0 }, { 0.14, 26, 0, 0, e = "out" }, { 0.5, -30, 0, 0, e = "in" }, { 0.8, -64, 0, 0 }, { 1.5, -66, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.5, 14, 0, 0 }, { 0.62, 30, 20, 0, z = -0.5, y = 0.5, e = "out" }, { 0.84, 60, 40, 30, z = -1.0, y = 0.2, e = "in" }, { 1.0, 74, 60, 50, z = -1.2, y = 0.1 }, { 1.5, 74, 60, 50, z = -1.2, y = 0.1 } },
			Jaw = { { 0, -10, 0, 0 }, { 0.14, -40, 0, 0, e = "out" }, { 1.0, -14, 0, 0 }, { 1.5, -14, 0, 0 } },
			LegFL = { { 0, 0, 0, 0 }, { 0.5, 40, 0, -30, e = "in" }, { 0.8, 78, 0, -40 }, { 1.5, 80, 0, -40 } }, LegFR = { { 0, 0, 0, 0 }, { 0.5, 56, 0, 24, e = "in" }, { 0.8, 88, 0, 40 }, { 1.5, 90, 0, 40 } },
			LegBL = { { 0, 0, 0, 0 }, { 0.5, 50, 0, -20, e = "in" }, { 0.8, 74, 0, -36 }, { 1.5, 76, 0, -36 } }, LegBR = { { 0, 0, 0, 0 }, { 0.5, 60, 0, 24, e = "in" }, { 0.8, 84, 0, 30 }, { 1.5, 84, 0, 30 } },
		},
		faces = { { 0, "hurt" }, { 0.9, "blink" } }, cues = { { 0.5, "thud" }, { 0.82, "thud" } },
	})

	-- it has won: chest to the floor, hips in the air, then it turns once around itself in one jump
	clip("happy", {
		length = 1.9, loop = true,
		waves = wag({}, 26, 0.38),
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.24, -17, 0, 0, y = -0.95, z = 0.4, e = "out" }, { 0.4, -15, 10, 0, y = -0.85, z = 0.4 }, { 0.56, -17, -10, 0, y = -0.95, z = 0.4 }, { 0.72, -18, 0, 0, y = -1.1, z = 0.5 }, { 0.94, 14, 150, 0, y = 1.5, e = "out" }, { 1.16, -8, 360, 0, y = -0.5, e = "in" }, { 1.36, 4, 360, 0, y = 0.1 }, { 1.9, 0, 360, 0 } },
			Neck = { { 0, 4, 0, 0 }, { 0.24, 26, 0, 0 }, { 0.7, 30, 0, 0 }, { 0.94, -10, 0, 0 }, { 1.16, -20, 0, 0 }, { 1.4, 30, 0, 0, e = "back" }, { 1.7, 28, 0, 0 }, { 1.9, 4, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.4, 0, 0, 16 }, { 0.56, 0, 0, -16 }, { 0.72, 0, 0, 0 }, { 1.4, 10, 0, 0 }, { 1.9, 0, 0, 0 } },
			Hips = { { 0, 0, 0, 0 }, { 0.24, -18, 0, 0 }, { 0.72, -10, 0, 0 }, { 0.94, -20, 0, 0 }, { 1.16, 14, 0, 0 }, { 1.9, 0, 0, 0 } },
			Jaw = { { 0, -10, 0, 0 }, { 0.24, -24, 0, 0 }, { 0.7, -20, 0, 0 }, { 1.38, -48, 0, 0, e = "out" }, { 1.5, -10, 0, 0, e = "in" }, { 1.6, -44, 0, 0, e = "out" }, { 1.74, -10, 0, 0, e = "in" }, { 1.9, -10, 0, 0 } },
		},
		faces = { { 0, "angry" } }, cues = { { 0.74, "whoosh" }, { 1.16, "land" }, { 1.38, "bark" }, { 1.6, "bark" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.2, 0, 0, -0.9 }, { 0.74, 0, 0, -0.9 }, { 0.9, 0, 0.8, 0.3, free = 1 }, { 1.08, 0, 0.7, -0.3, free = 1 }, { 1.18, 0, 0, 0, free = 0, e = "in" }, { 1.9, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0 }, { 0.2, 0, 0, -0.9 }, { 0.74, 0, 0, -0.9 }, { 0.9, 0, 0.8, 0.3, free = 1 }, { 1.08, 0, 0.7, -0.3, free = 1 }, { 1.18, 0, 0, 0, free = 0, e = "in" }, { 1.9, 0, 0, 0 } },
		LegBL = { { 0, 0, 0, 0 }, { 0.78, 0, 0, 0 }, { 0.92, 0, 0.9, 0.5, free = 1 }, { 1.08, 0, 0.7, 0, free = 1 }, { 1.18, 0, 0, 0, free = 0, e = "in" }, { 1.9, 0, 0, 0 } },
		LegBR = { { 0, 0, 0, 0 }, { 0.78, 0, 0, 0 }, { 0.92, 0, 0.9, 0.5, free = 1 }, { 1.08, 0, 0.7, 0, free = 1 }, { 1.18, 0, 0, 0, free = 0, e = "in" }, { 1.9, 0, 0, 0 } },
	})

	-- ───── aura: smoke where other dogs have fur ─────
	s:aura(function(d, t, c)
		local gone = c.clip("fall")
		local on = c.power * (1 - (if gone then Ease.at(gone, 0.4, 1.0) else 0))
		local fast = if c.clip("run") or c.clip("attack") or c.clip("ultimate") then 1 else 0
		-- the mane and the tail
		local n = if d.low then 3 else 8
		local back, up: Vector3 = c.root.LookVector * -1, Vector3.new(0, 1, 0)
		for i = 1, n do
			local last = i >= n - 1
			local neck = i <= n * 0.5
			local root = c.bone(if last then "Tail3" elseif neck then "Neck" else "Chest")
			local from: Vector3 = (root * (if last then CFrame.new(0, 0, 0.3) elseif neck then CFrame.new(0, 1.2 - 0.36 * i, 0.14) else CFrame.new(0, 0.66, -0.3 + 0.44 * (i - n * 0.5)))).Position
			local long = (if last then 3.4 - 0.9 * (n - i) else 1.7 + 0.3 * math.sin(i * 2)) * (1 + 0.6 * fast)
			local rise = (if fast == 1 then 0.12 else 0.62) + (if last then 0.14 * (n - i) else 0)
			local sway = c.root.RightVector * math.sin(t * 2.6 + i * 1.3) * 0.32
			local thick = if last then 0.8 else 1.15
			d:lick(from, from + (back * 0.4 + up * rise) * long * 0.4, from + (back * 0.8 + up * rise * 1.2) * long * 0.75 + sway, from + (back + up * rise * 1.5) * long + sway * 2.2, thick, thick * 0.5, SMOKE, SMOKE_FADE, on, "dark")
		end
		d:emit("soot", c.bone("Neck") * CFrame.new(0, 0.5, 0.2), Vector3.new(0.3, 0.9, 0.3), 0.26, 0.9 * on)
		d:emit("soot", c.bone("Tail3") * CFrame.new(0, 0, 0.4), Vector3.new(0.15, 0.15, 0.15), 0.2, 0.7 * on)
		-- the only fire it has
		for i, p in PAWS do
			local at: Vector3 = (c.bone(p[1]) * CFrame.new(0, p[2], p[3])).Position
			if not (d.low and i % 2 == 0) then
				local own = t * 2.2 + i * 0.27
				Blaze.tongue(d, at + Vector3.new(0, 0.1, 0), Vector3.new(0, 1, 0) + c.root.LookVector * (-0.4 - 0.8 * fast), (1.05 + 0.6 * fast) * on, own % 1, t, i + math.floor(own), Blaze.fireTone, true)
			end
		end
		d:light(c.root.Position + Vector3.new(0, 0.7, 0), EMBER, 7, (0.7 + 0.5 * fast) * on)
		d:emit("embers", c.root * CFrame.new(0, 0.4, 0), Vector3.new(1.4, 0.2, 2.6), 0.35, (0.35 + 0.8 * fast) * on)
	end)
	-- every step leaves a burnt print that glows and goes out
	s:aura(function(d, t, c)
		local prints = c.prints or { at = 0, down = {} }
		c.prints = prints
		local floor = c.root.Position.Y + 0.05
		for i, p in PAWS do
			local foot: Vector3 = (c.bone(p[1]) * CFrame.new(0, p[2], p[3])).Position
			local down = foot.Y - floor < 0.3
			if down and not prints.down[i] then
				prints.at = prints.at % (if d.low then 4 else 10) + 1
				prints[prints.at] = {
					time = t,
					position = Spot.keep(d, Vector3.new(foot.X, floor, foot.Z)),
					rotation = c.root.Rotation,
				}
			end
			prints.down[i] = down
		end
		for i = 1, if d.low then 4 else 10 do
			local one = prints[i]
			local old = if one then t - one.time else 9
			if old >= 0 and old < 2.6 then
				local fade = 1 - Ease.at(old, 1.4, 2.6)
				local cf = CFrame.new(Spot.draw(d, one.position)) * one.rotation
				d:ball(cf, Vector3.new(0.72, 0.03, 0.92), SCORCH, 0.75 * fade * c.power, "sand")
				if old < 1.1 then
					d:ball(cf * CFrame.new(0, 0.02, 0), Vector3.new(0.36, 0.03, 0.5), EMBER, 0.8 * (1 - old / 1.1) * c.power)
				end
			end
		end
	end)
	Tier(s, "common", { wide = 2.0, tall = 4.2 })
end
