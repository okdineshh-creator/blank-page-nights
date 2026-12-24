--!strict
-- Infernal Overlord, the Kid: what it was before the crown. It wears the crown anyway, far too big, hung over one horn, and one
-- iron gauntlet of the grown one. Sits in the air as if there were a throne.
-- Habit: chin on its fist, bored; then it stands up, lights a fire in the gauntlet, crushes it, and pushes the crown back up.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Devil = require(script.Parent.Parent.Devil)
local Ease, Blaze = Kit.Ease, Kit.Blaze
local bar, stroke, vee, cut, block, wings = Devil.bar, Devil.stroke, Devil.vee, Devil.cut, Devil.block, Devil.wings

local FLAME, EMBER, STONE = Color3.fromHex("FF8A3C"), Color3.fromHex("FF3A22"), Color3.fromHex("2A242B")
local RING: { Color3 } = { Color3.fromHex("FF8A60"), Color3.fromHex("FF3A20") }
local GLOOM: { Color3 } = { Color3.fromHex("2A0A10"), Color3.fromHex("12060C"), Color3.fromHex("08050A") }
local FADE = { 0.75, 0.6, 0 }
local MANTLE: { Color3 } = { Color3.fromHex("FF5A2C"), Color3.fromHex("B01E22"), Color3.fromHex("2A0A10") }

local HORN = { { 0.46, 0.92, 0.04, 0.46 }, { 0.92, 0.98, 0.04, 0.44 }, { 1.24, 1.4, -0.02, 0.35 }, { 1.12, 1.92, -0.16, 0.22 }, { 0.84, 2.24, -0.34, 0.1 } }
local HIGH: Devil.Wing = {
	name = "Wing", root = { 0.3, 0.85, 0.38 }, arm = { 0.6, 0.62, 0.3 }, fore = { 0.55, 0.8, 0.04 }, open = { -8, -12, 14 },
	fingers = { { 12, 76, 2.15, 50 }, { 4, 48, 1.9, 58 }, { -3, 20, 1.5, 66 } }, web = 28, bay = 0.72,
	bone = "soot", skin = "skin", fold = "fold", rim = "glow", thick = 0.16, edge = 0.05,
}
local LOW: Devil.Wing = {
	name = "Low", root = { 0.3, 0.2, 0.36 }, arm = { 0.6, 0.16, 0.24 }, fore = { 0.45, 0.2, 0.04 }, open = { -10, -14, 12 },
	fingers = { { 14, 62, 1.6, 40 }, { 5, 32, 1.35, 52 } }, web = 30, bay = 0.7,
	bone = "soot", skin = "skin", fold = "fold", rim = "glow", thick = 0.13, edge = 0.045,
}

return function(s: Kit.Builder, tier: number?)
	local _ = tier
	s:palette({
		soot = "2C2530", iron = "5E505C", bone = "E2D5C8", skin = "1F171F", fold = "3A262F",
		hair = "A81A2C", root = "6C0F20", light = "CF3B38", glow = "FF4326", hot = "FFE0A0", dark = "120D13", ash = "DCCDC2", gold = "B8904E",
	})
	s:grain({ iron = "metal", gold = "metal" })
	s.info.floats = true
	s.info.line = "FF4326"
	s.info.change = { shell = "rock", dark = STONE, glow = EMBER, hot = Color3.fromHex("FFE0A0"), title = "The Burnt Crown" }
	local neon: any = { mat = "neon", shadow = false, line = false }
	local fine: any = { d = 2 }
	local flat: any = { shadow = false, line = false }
	local mark: any = { d = 2, shadow = false, line = false }

	-- ───── legs and body ─────
	s:bone("Hips", "Root", { 0, 0.95, 0 })
	s:mirror(function(side, L)
		local a, b = "Leg" .. L, "Leg" .. L .. "b"
		s:bone(a, "Hips", { side * 0.31, 0.05, 0 })
		block(s, a, { 0.57, 0.55, 0.62 }, { 0, -0.22, 0 }, "soot", 0.05)
		s:bone(b, a, { 0, -0.48, 0 })
		block(s, b, { 0.59, 0.52, 0.64 }, { 0, -0.25, 0 }, "soot", 0.05)
		vee(s, a, { 0, -0.36, -0.32 }, 0.27, 0.2, 0.13, "bone", flat, nil, 0.05)
		vee(s, b, { 0, -0.32, -0.33 }, 0.27, 0.2, 0.13, "bone", flat, nil, 0.05)
		vee(s, b, { 0, -0.34, 0.33 }, 0.27, 0.2, 0.12, "bone", mark, nil, 0.05)
	end)
	s:bone("Chest", "Hips", { 0, 0.05, 0 })
	block(s, "Chest", { 1.22, 1.12, 0.66 }, { 0, 0.55, 0 }, "soot", 0.06)
	s:box("Chest", { 1.26, 0.13, 0.7 }, { 0, 0.07, 0 }, "iron")
	s:box("Chest", { 0.24, 0.17, 0.08 }, { 0, 0.07, -0.36 }, "gold")
	local f = -0.345
	s:mirror(function(side)
		local drop = if side < 0 then 0 else -0.05
		cut(s, "Chest", { side * 0.07, 0.72 + drop, f }, { side * 0.08, 0.84 + drop, f }, { side * 0.5, 0.84 + drop, f }, 0.05, "bone", flat)
		stroke(s, "Chest", { side * 0.4, 0.84 + drop, f }, { side * 0.5, 1.09 + drop, f }, 0.15, "bone", flat, nil, 0.05)
		stroke(s, "Chest", { side * 0.22, 0.82 + drop, f }, { side * 0.26, 1.04 + drop, f }, 0.13, "bone", flat, nil, 0.05)
		stroke(s, "Chest", { side * 0.12, 0.52, f }, { side * 0.56, 0.66, f }, 0.1, "bone", flat, nil, 0.05)
	end)
	vee(s, "Chest", { 0, 0.26, f }, 0.42, 0.18, 0.1, "bone", flat, nil, 0.05)
	Devil.line(s, "Chest", { { 0.04, 1.06, f }, { -0.05, 0.86, f }, { 0.06, 0.64, f }, { -0.03, 0.4, f } }, 0.07, 0.05, 0.06, "glow", neon)
	-- the same broken crown on its back, for whoever walks in front of it
	s:mirror(function(side)
		cut(s, "Chest", { side * 0.07, 0.3, -f }, { side * 0.08, 0.42, -f }, { side * 0.5, 0.42, -f }, 0.05, "bone", mark)
		stroke(s, "Chest", { side * 0.4, 0.42, -f }, { side * 0.5, 0.72, -f }, 0.15, "bone", mark, { 0, 0, 1 }, 0.05)
	end)

	-- ───── arms: one sleeve, one gauntlet of the grown one ─────
	s:mirror(function(side, L)
		local a, b, h = "Arm" .. L, "Arm" .. L .. "b", "Hand" .. L
		s:bone(a, "Chest", { side * 0.63, 0.98, 0 })
		block(s, a, { 0.52, 0.62, 0.58 }, { side * 0.27, -0.2, 0 }, "soot", 0.05)
		s:bone(b, a, { side * 0.27, -0.5, 0 })
		s:bone(h, b, { 0, -0.42, 0 })
		if side < 0 then
			block(s, b, { 0.53, 0.42, 0.59 }, { 0, -0.16, 0 }, "soot", 0.05)
			cut(s, b, { -0.27, -0.36, -0.3 }, { 0.27, -0.36, -0.3 }, { -0.2, -0.56, -0.31 }, 0.05, "soot", mark)
			s:box(h, { 0.5, 0.26, 0.56 }, { 0, -0.09, 0 }, "ash")
			vee(s, a, { side * 0.28, -0.42, -0.31 }, 0.23, 0.18, 0.1, "bone", mark, nil, 0.05)
		else
			-- the gauntlet is as big as its head
			block(s, b, { 0.74, 0.56, 0.8 }, { 0, -0.12, 0 }, "iron", 0.08)
			s:tri(b, { 0.36, 0.14, -0.38 }, { 0.36, 0.14, 0.38 }, { 0.86, 0.52, 0.05 }, 0.1, "iron")
			cut(s, b, { 0.36, 0.16, -0.4 }, { 0.36, 0.16, -0.28 }, { 0.86, 0.54, 0.03 }, 0.12, "bone", flat)
			vee(s, b, { 0, -0.24, -0.41 }, 0.34, 0.26, 0.13, "bone", flat, nil, 0.05)
			block(s, h, { 0.72, 0.36, 0.76 }, { 0, -0.14, 0 }, "iron", 0.07)
			for i = -1, 1 do
				cut(s, h, { i * 0.23 - 0.12, -0.28, -0.2 }, { i * 0.23 + 0.12, -0.28, -0.2 }, { i * 0.27, -0.78, -0.36 }, 0.18, "dark", if i == 0 then nil else fine)
			end
		end
		s:socket("Hand" .. L, h, { 0, -0.5, -0.15 })
	end)

	-- ───── the head, half of all of it ─────
	s:bone("Neck", "Chest", { 0, 1.1, 0 })
	s:bone("Head", "Neck", { 0, 0.02, 0 })
	s:soft("Head", { 1.3, 1.16, 1.14 }, { 0, 0.57, 0 }, "ash", 0.08)
	local z = -0.585
	s:mirror(function(side)
		s:tri("Head", { side * 0.05, 0.72, z }, { side * 0.09, 0.46, z }, { side * 0.63, 0.94, z + 0.01 }, 0.04, "dark", flat)
		s:tri("Head", { side * 0.09, 0.46, z }, { side * 0.63, 0.94, z + 0.01 }, { side * 0.62, 0.42, z + 0.01 }, 0.04, "dark", flat)
		cut(s, "Head", { side * 0.62, 0.44, z }, { side * 0.42, 0.44, z }, { side * 0.6, 0.12, z }, 0.04, "dark", flat)
		-- narrow eyes under heavy brows: it looks at you as if you were already ash
		local rot = { 0, 0, side * 21 }
		s:box("Head", { 0.36, 0.15, 0.05 }, { side * 0.35, 0.6, z - 0.02 }, "glow", { rot = rot, mat = "neon", face = "open|happy", shadow = false, line = false })
		s:box("Head", { 0.42, 0.24, 0.05 }, { side * 0.36, 0.61, z - 0.02 }, "glow", { rot = rot, mat = "neon", face = "angry", shadow = false, line = false })
		s:box("Head", { 0.07, 0.15, 0.05 }, { side * 0.29, 0.58, z - 0.04 }, "hot", { rot = rot, mat = "neon", face = "open|happy|angry", shadow = false, line = false })
		s:box("Head", { 0.36, 0.04, 0.05 }, { side * 0.35, 0.57, z - 0.02 }, "glow", { rot = rot, mat = "neon", face = "blink|hurt", shadow = false, line = false })
		cut(s, "Head", { side * 0.05, 0.62, z - 0.05 }, { side * 0.04, 0.77, z - 0.05 }, { side * 0.66, 0.95, z - 0.03 }, 0.08, "dark", flat)
		cut(s, "Head", { side * 0.62, 0.62, 0.02 }, { side * 0.62, 0.32, 0 }, { side * 1.1, 0.72, 0.28 }, 0.1, "ash")
	end)
	Devil.line(s, "Head", { { 0.12, 1.06, z - 0.01 }, { 0.22, 0.82, z - 0.03 }, { 0.36, 0.42, z - 0.01 }, { 0.28, 0.22, z - 0.01 } }, 0.05, 0.035, 0.05, "glow", { mat = "neon", shadow = false, line = false, d = 2 })
	-- a thin cold mouth, one fang over the lip. It opens only for something it means to burn
	bar(s, "Head", { -0.2, 0.15, z }, { 0.02, 0.2, z }, 0.045, 0.05, "dark", { face = "open|blink", shadow = false, line = false })
	bar(s, "Head", { 0.01, 0.2, z }, { 0.22, 0.14, z }, 0.045, 0.05, "dark", { face = "open|blink", shadow = false, line = false })
	cut(s, "Head", { 0.08, 0.2, z - 0.02 }, { 0.16, 0.18, z - 0.02 }, { 0.12, 0.07, z - 0.02 }, 0.04, "bone", { face = "open|blink", shadow = false, line = false })
	s:box("Head", { 0.62, 0.24, 0.04 }, { 0, 0.18, z }, "dark", { face = "happy|angry|hurt", shadow = false, line = false })
	s:box("Head", { 0.5, 0.07, 0.05 }, { 0, 0.17, z - 0.01 }, "glow", { mat = "neon", face = "happy|angry|hurt", shadow = false, line = false })
	for i = -2, 2 do
		cut(s, "Head", { i * 0.12 - 0.065, 0.31, z - 0.03 }, { i * 0.12 + 0.065, 0.31, z - 0.03 }, { i * 0.12, 0.17, z - 0.035 }, 0.04, "bone", { face = "happy|angry|hurt", shadow = false, line = false })
		cut(s, "Head", { i * 0.12 + 0.11, 0.05, z - 0.03 }, { i * 0.12 - 0.01, 0.05, z - 0.03 }, { i * 0.12 + 0.05, 0.16, z - 0.035 }, 0.04, "bone", { face = "happy|angry|hurt", d = 2, shadow = false, line = false })
	end

	-- wild hair, cut like paper
	s:box("Head", { 1.38, 0.4, 1.2 }, { 0, 1.06, 0.06 }, "hair")
	s:box("Head", { 1.36, 0.8, 0.24 }, { 0, 0.72, 0.56 }, "root")
	s:tri("Head", { -0.5, 1.2, -0.2 }, { 0.3, 1.24, -0.25 }, { -0.35, 1.72, 0.6 }, 0.22, "light")
	s:tri("Head", { -0.15, 1.2, -0.2 }, { 0.62, 1.18, -0.1 }, { 0.5, 1.6, 0.78 }, 0.22, "hair", fine)
	cut(s, "Head", { -0.3, 1.26, z - 0.04 }, { 0.12, 1.28, z - 0.04 }, { -0.12, 0.72, z - 0.18 }, 0.12, "light")
	s:mirror(function(side)
		cut(s, "Head", { side * 0.02, 1.26, z - 0.02 }, { side * 0.5, 1.26, z - 0.02 }, { side * 0.36, 0.84, z - 0.15 }, 0.12, "hair")
		cut(s, "Head", { side * 0.7, 1.24, z + 0.08 }, { side * 0.34, 1.26, z }, { side * 0.8, 0.2, z - 0.06 }, 0.13, "light")
		s:tri("Head", { side * 0.64, 1.2, -0.44 }, { side * 0.68, 1.18, 0.2 }, { side * 0.98, -0.32, -0.42 }, 0.17, "hair")
		cut(s, "Head", { side * 0.66, 0.95, 0.5 }, { side * 0.68, 1.1, -0.1 }, { side * 1.3, -0.12, 0.42 }, 0.17, "root")
	end)
	s:bone("Mane", "Head", { 0, 0.8, 0.6 })
	s:bone("Mane2", "Mane", { 0, -0.85, 0.16 })
	s:sway({ "Mane", "Mane2" }, { stiff = 30, damp = 6, wind = 6, lift = 6 })
	for i = -2, 2 do
		local w, way = math.abs(i), if i < 0 then -1 else 1
		cut(s, "Mane", { i * 0.3 - way * 0.24, 0.34, 0.03 }, { i * 0.3 + way * 0.24, 0.34, 0.03 }, { i * 0.56, -1.1 + w * 0.14, 0.3 - w * 0.05 }, 0.16, if w == 1 then "light" elseif w == 0 then "hair" else "root")
	end
	for i = -1, 1 do
		local way = if i < 0 then -1 else 1
		cut(s, "Mane2", { i * 0.36 - way * 0.24, 0.4, 0 }, { i * 0.36 + way * 0.24, 0.4, 0 }, { i * 0.6, -0.72 + math.abs(i) * 0.12, 0.12 }, 0.14, if i == 0 then "light" else "hair", if i == 0 then nil else fine)
	end

	s:mirror(function(side)
		Devil.horn(s, "Head", side, HORN, 6, "soot", "glow", { seam = "glow", tipMat = "neon" })
	end)
	-- the crown, hung over the left horn
	s:bone("Crown", "Head", { -0.98, 1.42, 0.0 }, { -8, 0, 34 })
	for i = 1, 6 do
		local turn = math.rad((i - 1) * 60 + 15)
		local at, rot = { math.sin(turn) * 0.42, 0, -math.cos(turn) * 0.42 }, { 0, -math.deg(turn), 0 }
		s:box("Crown", { 0.5, 0.16, 0.08 }, at, "gold", { rot = rot })
		if i ~= 3 then
			local c, sn = math.cos(turn), math.sin(turn)
			local function p(x: number, y: number): { number }
				return { sn * 0.42 + c * x, y, -c * 0.42 + sn * x }
			end
			s:tri("Crown", p(-0.2, 0.07), p(0.2, 0.07), p(0, if i % 2 == 0 then 0.42 else 0.56), 0.07, "gold", if i % 2 == 0 then fine else nil)
		end
		if i % 2 == 0 then
			s:ball("Crown", { 0.11, 0.12, 0.1 }, { at[1] * 1.12, 0.02, at[3] * 1.12 }, "glow", neon)
		end
	end

	-- a tail with a blade
	local tail = s:chain("Tail", "Hips", 5, { 0, 0.12, 0.32 }, { 0, -0.05, 0.3 }, { -30, 0, 0 })
	for i, name in tail do
		s:box(name, { 0.17 - i * 0.02, 0.17 - i * 0.02, 0.32 }, { 0, -0.02, 0.14 }, "soot")
	end
	s:sway(tail, { stiff = 22, damp = 5, wind = 8, lift = 10 })
	local last = tail[#tail]
	s:mirror(function(side)
		cut(s, last, { 0, 0, 0.3 }, { side * 0.2, 0, 0.3 }, { 0, 0.02, 0.86 }, 0.07, "glow", neon)
	end)

	-- ───── wings ─────
	s:mirror(function(side, L)
		Devil.wing(s, "Chest", side, L, HIGH)
		Devil.wing(s, "Chest", side, L, LOW)
	end)
	s:socket("Heart", "Chest", { 0, 0.6, -0.5 })
	s:socket("Mouth", "Head", { 0, 0.2, -0.7 })

	-- ───── animation ─────
	local function stand(keys: { [string]: any }, open: number?): { [string]: any }
		if not keys.WingL then
			wings(keys, HIGH, { { 0, open or 1 } })
		end
		if not keys.LowL then
			wings(keys, LOW, { { 0, open or 1 } })
		end
		return keys
	end
	local function hang(period: number, amp: number): { any }
		local waves: { any } = {
			{ "Hips", "y", 0.05, period }, { "Chest", "rx", 2, period, 0.1 }, { "Neck", "rx", -2, period, 0.2 }, { "Crown", "rz", 4, period, 0.35 },
			{ "ArmL", "rz", -3, period, 0.3 }, { "ArmR", "rz", 3, period, 0.3 }, { "LegL", "rx", 4, period, 0.55 }, { "LegR", "rx", 4, period, 0.7 }, { "Tail1", "ry", 14, period * 1.5, 0 }, { "Tail3", "ry", 16, period * 1.5, -0.2 },
		}
		Devil.beat(waves, HIGH, amp, period, 0)
		Devil.beat(waves, LOW, amp * 0.8, period, 0.3)
		return waves
	end
	-- on its throne: legs crossed, chin on the fist, the gauntlet over the arm rest
	local SIT = { leg = { 82, -72 }, over = { 96, -58 } }
	s:clip("idle", {
		length = 12.8, loop = true, waves = hang(1.6, 9),
		keys = stand({
			Hips = { { 0, 12, 0, 0, y = 0.2 }, { 5.4, 12, 0, 0, y = 0.2 }, { 5.9, 0, 0, 0, y = 0.3, e = "back" }, { 11.4, 0, 0, 0, y = 0.25 }, { 12.0, 12, 0, 0, y = 0.2, e = "smooth" }, { 12.8, 12, 0, 0, y = 0.2 } },
			Chest = { { 0, -6, 0, -4 }, { 5.4, -6, 0, -4 }, { 5.9, 4, 0, 0 }, { 7.0, 0, -8, 0 }, { 8.4, 0, -8, 0 }, { 8.6, -6, -12, 0, e = "out" }, { 9.4, 0, 0, 0 }, { 11.4, 0, 0, 0 }, { 12.0, -6, 0, -4 }, { 12.8, -6, 0, -4 } },
			Neck = { { 0, -2, 8, 10 }, { 2.4, -2, 8, 10 }, { 2.9, -2, -24, 6, e = "smooth" }, { 4.2, -2, -24, 6 }, { 5.4, -2, 8, 10 }, { 5.9, 6, 0, 0 }, { 6.8, -10, -14, 0, e = "smooth" }, { 8.4, -10, -14, -4 }, { 8.7, 4, -6, 0 }, { 9.6, 0, 18, 12, e = "smooth" }, { 10.3, 0, 18, 12 }, { 10.6, 2, -4, -6, e = "back" }, { 11.4, 0, 0, 0 }, { 12.0, -2, 8, 10 }, { 12.8, -2, 8, 10 } },
			Crown = { { 0, 0, 0, 0 }, { 8.6, 0, 0, 0 }, { 9.0, 0, 0, 16, e = "in" }, { 10.3, 0, 0, 16 }, { 10.5, 0, 0, -8, e = "out" }, { 10.9, 0, 0, 0 }, { 12.8, 0, 0, 0 } },
			LegL = { { 0, SIT.leg[1], 0, -4 }, { 5.4, SIT.leg[1], 0, -4 }, { 5.9, 4, 0, -4, e = "back" }, { 11.4, 6, 0, -4 }, { 12.0, SIT.leg[1], 0, -4, e = "smooth" }, { 12.8, SIT.leg[1], 0, -4 } },
			LegLb = { { 0, SIT.leg[2], 0, 0 }, { 5.4, SIT.leg[2], 0, 0 }, { 5.9, -12, 0, 0 }, { 11.4, -14, 0, 0 }, { 12.0, SIT.leg[2], 0, 0, e = "smooth" }, { 12.8, SIT.leg[2], 0, 0 } },
			LegR = { { 0, SIT.over[1], 26, 0 }, { 5.4, SIT.over[1], 26, 0 }, { 5.9, 14, 0, 4, e = "back" }, { 11.4, 12, 0, 4 }, { 12.0, SIT.over[1], 26, 0, e = "smooth" }, { 12.8, SIT.over[1], 26, 0 } },
			LegRb = { { 0, SIT.over[2], 0, 0 }, { 5.4, SIT.over[2], 0, 0 }, { 5.9, -36, 0, 0 }, { 11.4, -34, 0, 0 }, { 12.0, SIT.over[2], 0, 0, e = "smooth" }, { 12.8, SIT.over[2], 0, 0 } },
			ArmL = { { 0, 48, 0, 6 }, { 5.4, 48, 0, 6 }, { 5.9, 4, 0, -16, e = "back" }, { 9.6, 4, 0, -16 }, { 10.0, 150, 0, -24, e = "smooth" }, { 10.3, 146, 0, -24 }, { 10.5, 164, 0, -20, e = "out" }, { 11.4, 4, 0, -16 }, { 12.0, 48, 0, 6, e = "smooth" }, { 12.8, 48, 0, 6 } },
			ArmLb = { { 0, 104, 0, 0 }, { 5.4, 104, 0, 0 }, { 5.9, 16, 0, 0 }, { 9.6, 16, 0, 0 }, { 10.0, 30, 0, 0 }, { 11.4, 16, 0, 0 }, { 12.0, 104, 0, 0, e = "smooth" }, { 12.8, 104, 0, 0 } },
			ArmR = { { 0, 34, 0, 26 }, { 5.4, 34, 0, 26 }, { 5.9, 6, 0, 18 }, { 6.8, 62, 14, 10, e = "smooth" }, { 8.4, 62, 14, 10 }, { 8.6, 74, 14, 6, e = "out" }, { 9.4, 6, 0, 18, e = "smooth" }, { 11.4, 6, 0, 18 }, { 12.0, 34, 0, 26, e = "smooth" }, { 12.8, 34, 0, 26 } },
			ArmRb = { { 0, 36, 0, 0 }, { 5.4, 36, 0, 0 }, { 5.9, 18, 0, 0 }, { 6.8, 34, 0, 0 }, { 8.4, 34, 0, 0 }, { 9.4, 18, 0, 0 }, { 11.4, 18, 0, 0 }, { 12.0, 36, 0, 0 }, { 12.8, 36, 0, 0 } },
			HandR = { { 0, 20, 0, 0 }, { 1.0, 20, 0, 0 }, { 1.15, 44, 0, 0, e = "out" }, { 1.35, 14, 0, 0 }, { 1.5, 44, 0, 0, e = "out" }, { 1.7, 20, 0, 0 }, { 5.4, 20, 0, 0 }, { 6.8, 118, 0, 0, e = "smooth" }, { 8.4, 118, 0, 0 }, { 8.55, 60, 0, 0, e = "out" }, { 9.4, 0, 0, 0 }, { 11.4, 0, 0, 0 }, { 12.0, 20, 0, 0 }, { 12.8, 20, 0, 0 } },
		}, 0.95),
		faces = { { 0, "open" }, { 6.7, "happy" }, { 8.45, "angry" }, { 9.2, "open" } },
		cues = { { 6.7, "burn" }, { 8.55, "grip" } },
	})

	-- pleased with itself: a fire in the gauntlet, thrown up and caught
	s:clip("happy", {
		length = 1.6, loop = true, waves = hang(1.6, 12),
		keys = stand({
			Hips = { { 0, -4, -10, 0, y = 0.3 } },
			Chest = { { 0, 0, -12, 0 }, { 0.4, 5, -12, 2 }, { 0.8, 0, -12, 0 }, { 1.2, 5, -12, -2 }, { 1.6, 0, -12, 0 } },
			Neck = { { 0, 2, 14, -6 }, { 0.8, -6, 14, 4 }, { 1.6, 2, 14, -6 } },
			LegL = { { 0, 2, 0, -8 } }, LegLb = { { 0, -14, 0, 0 } }, LegR = { { 0, 34, 0, 4 } }, LegRb = { { 0, -62, 0, 0 } },
			ArmL = { { 0, -14, 0, -34 } }, ArmLb = { { 0, 30, 0, 0 } },
			ArmR = { { 0, 66, 10, 26 }, { 0.8, 74, 10, 24 }, { 1.6, 66, 10, 26 } }, ArmRb = { { 0, 34, 0, 0 } }, HandR = { { 0, 76, 0, 0 } },
		}, 1.05),
		faces = { { 0, "happy" } },
	})

	local function both(keys: { [string]: any }, name: string, tail: string, rows: { { [any]: any } })
		for _, half in { { "L", -1 }, { "R", 1 } } do
			local side = half[2] :: number
			local out = {}
			for k, r in rows do
				out[k] = { r[1], r[2] or 0, side * (r[3] or 0), side * (r[4] or 0), e = r.e }
			end
			keys[name .. (half[1] :: string) .. tail] = out
		end
	end

	-- after its master: stretched out flat like something thrown, the gauntlet first, wings beating hard
	local fly: { [string]: any } = {
		Hips = { { 0, -58, 0, -8, y = 0.35 }, { 0.4, -58, 0, 8, y = 0.35 }, { 0.8, -58, 0, -8, y = 0.35 } },
		Neck = { { 0, 46, 0, 0 } }, Chest = { { 0, 6, 0, 0 } },
		LegL = { { 0, -8, 0, -4 }, { 0.4, 6, 0, -4 }, { 0.8, -8, 0, -4 } }, LegLb = { { 0, -22, 0, 0 } },
		LegR = { { 0, 6, 0, 4 }, { 0.4, -8, 0, 4 }, { 0.8, 6, 0, 4 } }, LegRb = { { 0, -34, 0, 0 } },
		ArmL = { { 0, -34, 0, -14 } }, ArmLb = { { 0, 8, 0, 0 } },
		ArmR = { { 0, 152, 0, 6 } }, ArmRb = { { 0, 8, 0, 0 } }, HandR = { { 0, 24, 0, 0 } },
	}
	wings(fly, HIGH, { { 0, 0.9, 24, 18 }, { 0.2, 1.05, -26, -6, e = "in" }, { 0.4, 0.9, 24, 18, e = "out" }, { 0.6, 1.05, -26, -6, e = "in" }, { 0.8, 0.9, 24, 18, e = "out" } })
	wings(fly, LOW, { { 0, 0.95, -14, 6 }, { 0.2, 0.9, 16, 14 }, { 0.4, 0.95, -14, 6 }, { 0.6, 0.9, 16, 14 }, { 0.8, 0.95, -14, 6 } })
	s:clip("walk", { length = 0.8, loop = true, keys = fly, waves = { { "Tail1", "ry", 18, 0.8, 0 }, { "Tail3", "ry", 24, 0.8, -0.2 }, { "Crown", "rz", 6, 0.4, 0 } }, faces = { { 0, "open" } }, cues = { { 0.2, "flap" }, { 0.6, "flap" } } })

	-- a fight begins: it grins, then its own fire catches it. The crown flies up, it curls round the crack in its chest and spins
	local turnto: { [string]: any } = {
		Hips = { { 0, 0, 0, 0, y = 0.2 }, { 0.16, 10, 0, 0, y = 0.55, e = "back" }, { 0.4, -20, 0, 0, y = 0.1, e = "in" }, { 1.0, -34, 900, 0, y = 0.7, e = "in" }, { 1.1, -34, 1080, 0, y = 0.75, e = "lin" } },
		Chest = { { 0, 0, 0, 0 }, { 0.16, 16, 0, 0, e = "back" }, { 0.4, -26, 0, 0, e = "in" }, { 1.1, -36, 0, 0 } },
		Neck = { { 0, 0, 0, 0 }, { 0.16, 12, 0, 0, e = "out" }, { 0.4, -30, 0, 0, e = "in" }, { 1.1, -44, 0, 0 } },
		Crown = { { 0, 0, 0, 0 }, { 0.2, 0, 0, -20, y = 0.2 }, { 0.5, 0, 200, -34, x = 0.98, y = 1.0, e = "out" }, { 1.1, 0, 900, -34, x = 0.98, y = 0.75, e = "lin" } },
	}
	both(turnto, "Leg", "", { { 0, 8, 0, 4 }, { 0.16, -10, 0, 12, e = "out" }, { 0.45, 104, 0, 6, e = "in" }, { 1.1, 112, 0, 2 } })
	both(turnto, "Leg", "b", { { 0, -18, 0, 0 }, { 0.16, -30, 0, 0 }, { 0.45, -112, 0, 0, e = "in" }, { 1.1, -122, 0, 0 } })
	both(turnto, "Arm", "", { { 0, 6, 0, 16 }, { 0.16, -30, 0, 64, e = "back" }, { 0.45, 66, 34, -10, e = "in" }, { 1.1, 74, 40, -16 } })
	both(turnto, "Arm", "b", { { 0, 16, 0, 0 }, { 0.16, 30, 0, 0 }, { 0.45, 84, 0, 0, e = "in" }, { 1.1, 96, 0, 0 } })
	wings(turnto, HIGH, { { 0, 0.95, 0, 0 }, { 0.16, 1.2, 20, 12, e = "back" }, { 0.45, 0, -14, -70, e = "in" }, { 1.1, 0, -16, -78 } })
	wings(turnto, LOW, { { 0, 0.95, 0, 0 }, { 0.16, 1.2, 14, 12, e = "back" }, { 0.45, 0, -10, -64, e = "in" }, { 1.1, 0, -10, -70 } })
	s:clip("turn", { length = 1.1, hold = true, keys = turnto, faces = { { 0, "happy" }, { 0.2, "angry" }, { 0.8, "blink" } } })

	-- the fight is over: it tumbles out of the last smoke, catches itself and shakes the soot off
	local out: { [string]: any } = {
		Hips = { { 0, -330, 0, 40, y = 0.6 }, { 0.36, 12, 0, 0, y = 0.0, e = "out" }, { 0.52, -4, 0, 0, y = 0.3 }, { 0.7, 0, 0, 0, y = 0.2 } },
		Chest = { { 0, -30, 0, 0 }, { 0.36, 8, 0, 0, e = "out" }, { 0.7, 0, 0, 0 } },
		Neck = { { 0, -40, 0, 0 }, { 0.36, 6, 0, 0, e = "out" }, { 0.44, 0, 20, 8 }, { 0.52, 0, -20, -8 }, { 0.6, 0, 12, 4 }, { 0.7, 0, 0, 0 } },
		Crown = { { 0, 0, 0, -34, y = 0.8 }, { 0.36, 0, 0, -20, y = 0.9 }, { 0.52, 0, 0, 14, e = "in" }, { 0.6, 0, 0, -4 }, { 0.7, 0, 0, 0 } },
	}
	both(out, "Leg", "", { { 0, 100, 0, 4 }, { 0.36, -8, 0, 14, e = "back" }, { 0.7, 8, 0, 4 } })
	both(out, "Leg", "b", { { 0, -112, 0, 0 }, { 0.36, -20, 0, 0, e = "out" }, { 0.7, -18, 0, 0 } })
	both(out, "Arm", "", { { 0, 66, 30, -10 }, { 0.36, -6, 0, 70, e = "back" }, { 0.7, 6, 0, 16 } })
	both(out, "Arm", "b", { { 0, 90, 0, 0 }, { 0.36, 24, 0, 0, e = "out" }, { 0.7, 16, 0, 0 } })
	wings(out, HIGH, { { 0, 0, -14, -60 }, { 0.36, 1.2, 14, 6, e = "back" }, { 0.7, 0.95, 0, 0 } })
	wings(out, LOW, { { 0, 0, -10, -60 }, { 0.36, 1.2, 10, 6, e = "back" }, { 0.7, 0.95, 0, 0 } })
	s:clip("back", { length = 0.7, keys = out, faces = { { 0, "hurt" }, { 0.36, "blink" }, { 0.6, "open" } } })

	-- ───── aura ─────
	local ROCKS: Devil.Rocks = { n = 9, near = 1.9, far = 3.1, low = 0, high = 4.2, size = 0.42, dark = STONE, glow = EMBER, seed = 9, spin = 0.2 }
	s:aura(function(d, t, c)
		local on = c.power
		local chest: CFrame = c.bone("Chest")
		d:light((chest * CFrame.new(0, 0.6, -1)).Position, FLAME, 7, (0.9 + 0.2 * math.sin(t * 11)) * on)
		local mid = CFrame.new(chest.Position)
		Devil.gloom(d, chest.Position + Vector3.new(0, 0.5, 0), 4.6, 4.8, GLOOM, 0.9 * on)
		Devil.halo(d, mid * CFrame.new(0, 0.1, 0) * CFrame.Angles(0.14, 0, 0.24), 2.45, -t * 1.9, 0.2, RING, on)
		Devil.halo(d, mid * CFrame.new(0, -0.85, 0) * CFrame.Angles(-0.1, 0, -0.16), 1.95, -t * 2.3 + 2.4, 0.18, RING, on)
		Devil.rocks(d, CFrame.new(c.root.Position), t, ROCKS)
		-- a mantle of dark fire stands up behind it, taller than it is
		local back = chest.LookVector * -0.55
		for i = 1, if d.low then 3 else 7 do
			local own = t * (0.75 + 0.1 * (i % 3)) + i / 7
			local x, k = own % 1, math.floor(own)
			local side = (Ease.rand(k * 3 + i) - 0.5) * 2.2
			local foot = (chest * CFrame.new(side, -0.7 + 0.5 * Ease.rand(k + i * 5), 0)).Position + back
			local top = foot + Vector3.new(0, 2.2 + 1.6 * Ease.rand(k * 7 + i), 0) + chest.RightVector * side * 0.35 + back * 0.6
			local sway = chest.RightVector * math.sin(t * 5 + i * 2) * 0.35
			local rise = Vector3.new(0, x * 1.5, 0)
			d:lick(foot + rise, foot:Lerp(top, 0.33) + rise + sway, foot:Lerp(top, 0.66) + rise - sway, top + rise, 0.85 * (1 - x * 0.5), 0.05, MANTLE, FADE, Ease.bump(x) * on, if i % 3 == 0 then "dark" else "soft")
		end
		-- fire under it instead of a floor, and smoke that falls away
		Blaze.fire(d, (c.bone("Hips") * CFrame.new(0, -0.55, 0.05)).Position, t, { wide = 1.05, high = 1.7, seed = 4, on = on, tongues = if d.low then 3 else 6, smoke = 0.35, embers = 1, tone = Blaze.hellTone, body = 0.6, light = 0 })
		-- the fire it plays with
		local now = c.clip("idle")
		local proud = c.clip("happy") ~= nil
		if proud or now and now % 12.8 > 6.6 and now % 12.8 < 9 then
			local x = if proud then 7.6 else now % 12.8
			local grow = Ease.outCubic(math.clamp((x - 6.6) / 0.5, 0, 1)) * (1 - math.clamp((x - 8.45) / 0.1, 0, 1))
			local hand: CFrame = c.bone("HandR") * CFrame.new(0, -0.62, 0)
			Blaze.fire(d, hand.Position, t, { wide = 0.4, high = 1.1, seed = 8, on = grow * on, tongues = 4, smoke = 0.2, embers = 0.5, tone = Blaze.hellTone, body = 0.6, light = 0.3 })
			if x > 8.45 then
				d:emit("burst", hand, Vector3.new(0.3, 0.3, 0.3), 0.35, if x < 8.6 then 1.4 else 0)
			end
		end
	end)
	local _x = { FLAME }
end
