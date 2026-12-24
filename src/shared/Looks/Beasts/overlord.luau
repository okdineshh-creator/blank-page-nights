--!strict
-- Infernal Overlord, the Adult. It burnt the first library and was crowned for it; the crown broke, the fire did not go out.
-- A black block of a body with pale marks cut into it, a furnace showing through its chest, hair like old blood, four wings, and the
-- pieces of the crown that still circle its head. The small one that follows you is another model: Looks/Kids/overlord.
-- Habit: hangs in the air without a sound, then one piece of the crown drops, and it catches it without looking.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Devil = require(script.Parent.Parent.Devil)
local Ease, Legs, Blaze = Kit.Ease, Kit.Legs, Kit.Blaze
local bar, stroke, vee, cut, block, wings = Devil.bar, Devil.stroke, Devil.vee, Devil.cut, Devil.block, Devil.wings

local CORE, FLAME, EMBER, STONE = Color3.fromHex("FFE2A8"), Color3.fromHex("FF8A3C"), Color3.fromHex("FF3A22"), Color3.fromHex("2A242B")
local RING: { Color3 } = { Color3.fromHex("FF8A60"), Color3.fromHex("FF3A20") }
local GLOOM: { Color3 } = { Color3.fromHex("2A0A10"), Color3.fromHex("12060C"), Color3.fromHex("08050A") }
local SHAFT: { Color3 } = { Color3.fromHex("FFB070"), Color3.fromHex("FF4A2C"), Color3.fromHex("8E1626") }

-- the horns, { x, y, z, thickness } for the right side
local HORN = { { 0.95, 1.75, 0.1, 1.05 }, { 2.05, 1.85, 0.15, 0.98 }, { 2.9, 2.75, 0, 0.82 }, { 2.75, 4.0, -0.4, 0.6 }, { 2.0, 5.0, -0.95, 0.3 } }

local HIGH: Devil.Wing = {
	name = "Wing", root = { 1.1, 2.1, 1.35 }, arm = { 2.1, 3.4, 0.9 }, fore = { 2.0, 3.9, 0.1 }, open = { -8, -12, 14 },
	fingers = { { 12, 78, 11.4, 50 }, { 5, 52, 10.2, 58 }, { -2, 27, 8.4, 66 } }, web = 27, bay = 0.72,
	bone = "soot", skin = "skin", fold = "fold", rim = "glow", thick = 0.62, edge = 0.22,
}
local LOW: Devil.Wing = {
	name = "Low", root = { 1.0, -0.2, 1.3 }, arm = { 2.6, 0.7, 0.8 }, fore = { 2.5, 0.2, 0.1 }, open = { -8, -12, 10 },
	fingers = { { 14, 66, 9.6, 40 }, { 6, 38, 8.2, 52 } }, web = 28, bay = 0.7,
	bone = "soot", skin = "skin", fold = "fold", rim = "glow", thick = 0.5, edge = 0.18,
}

return function(s: Kit.Builder, tier: number?)
	local bond = tier or 0
	s:palette({
		soot = "2C2530", iron = "5E505C", bone = "E2D5C8", skin = "1F171F", fold = "3A262F",
		hair = "A81A2C", root = "6C0F20", light = "CF3B38", glow = "FF4326", hot = "FFE0A0", dark = "120D13", ash = "CDBDB2", gold = "B8904E",
	})
	s:grain({ iron = "metal", gold = "metal" })
	s.info.side = 0.78
	s.info.wild = 1.1
	s.info.floats = true
	s.info.line = "FF4326"
	local neon: any = { mat = "neon", shadow = false, line = false }
	local fine: any = { d = 2 }
	local flat: any = { shadow = false, line = false }
	local mark: any = { d = 2, shadow = false, line = false }

	-- ───── legs ─────
	s:bone("Hips", "Root", { 0, 5.3, 0 })
	block(s, "Hips", { 4.0, 1.1, 2.15 }, { 0, 0.3, 0 }, "soot", 0.12)
	local legs = {} :: { [string]: any }
	s:mirror(function(side, L)
		local a, b = "Leg" .. L, "Leg" .. L .. "b"
		s:bone(a, "Hips", { side * 1.06, 0, 0 })
		block(s, a, { 1.96, 2.7, 2.1 }, { 0, -1.2, 0 }, "soot", 0.12)
		s:bone(b, a, { 0, -2.5, 0 })
		block(s, b, { 2.12, 2.8, 2.3 }, { 0, -1.38, 0 }, "soot", 0.12)
		legs[a] = { low = b, foot = { 0, -2.8, 0 } }
		vee(s, a, { 0, -1.75, -1.09 }, 0.98, 0.75, 0.42, "bone", flat)
		stroke(s, a, { side * 0.55, 0.05, -1.1 }, { side * 0.2, -0.75, -1.1 }, 0.34, "bone", mark)
		vee(s, b, { 0, -1.35, -1.19 }, 1.06, 0.95, 0.46, "bone", flat)
		vee(s, b, { 0, -2.35, -1.19 }, 0.9, 0.8, 0.36, "bone", mark)
		-- a plate over the knee with a spike, and shards of darker skin at the side
		s:tri(b, { -0.95, 0.25, -1.24 }, { 0.95, 0.25, -1.24 }, { 0, -0.75, -1.34 }, 0.22, "iron")
		s:tri(b, { -0.3, 0.2, -1.2 }, { 0.3, 0.2, -1.2 }, { 0, 1.15, -1.75 }, 0.3, "iron", fine)
		stroke(s, b, { side * 1.08, -2.7, 0.2 }, { side * 1.08, -0.9, -0.3 }, 1.0, "fold", mark, { side, 0, 0 })
		vee(s, b, { 0, -1.9, 1.17 }, 0.95, 0.8, 0.4, "bone", mark)
		-- long blades hang from the belt
		s:tri("Hips", { side * 0.25, 0.75, -1.18 }, { side * 1.5, 0.75, -1.16 }, { side * 1.15, -2.0, -1.45 }, 0.16, "iron")
		bar(s, "Hips", { side * 0.27, 0.72, -1.29 }, { side * 1.13, -1.98, -1.56 }, 0.1, 0.06, "bone", mark)
		s:tri("Hips", { side * 2.06, 0.7, -0.95 }, { side * 2.06, 0.7, 0.85 }, { side * 2.5, -2.3, 0.1 }, 0.16, "iron", fine)
	end)
	s:box("Hips", { 4.16, 0.42, 2.3 }, { 0, 0.78, 0 }, "iron")
	for i = -1, 1 do
		cut(s, "Hips", { i * 0.3 - 0.16, 0.62, -1.24 }, { i * 0.3 + 0.16, 0.62, -1.24 }, { i * 0.42, 1.25 - math.abs(i) * 0.15, -1.3 }, 0.16, "gold", if i == 0 then nil else fine)
	end
	s:box("Hips", { 1.0, 0.24, 0.2 }, { 0, 0.62, -1.2 }, "gold")

	-- ───── the body ─────
	s:bone("Waist", "Hips", { 0, 0.8, 0 })
	s:bone("Chest", "Waist", { 0, 1.3, 0 })
	s:soft("Waist", { 3.8, 1.7, 2.0 }, { 0, 0.62, 0 }, "soot", 0.1)
	s:soft("Chest", { 4.7, 2.75, 2.4 }, { 0, 1.3, 0 }, "soot", 0.14)
	for i = 0, 2 do
		vee(s, "Waist", { 0, 0.62 - i * 0.55, -1.04 }, 1.5 - i * 0.25, 0.62, 0.3, "bone", if i < 2 then flat else mark)
	end
	local f = -1.24 -- the front of the chest
	s:mirror(function(side)
		-- the broken crown, cut into its chest: two halves that no longer meet
		local drop = if side < 0 then 0 else -0.16
		cut(s, "Chest", { side * 0.26, 1.24 + drop, f }, { side * 0.3, 1.64 + drop, f }, { side * 1.78, 1.62 + drop, f }, 0.12, "bone", flat)
		stroke(s, "Chest", { side * 1.42, 1.66 + drop, f }, { side * 1.78, 2.72 + drop, f }, 0.5, "bone", flat)
		stroke(s, "Chest", { side * 0.82, 1.55 + drop, f }, { side * 0.95, 2.4 + drop, f }, 0.42, "bone", flat)
		-- claw strokes round the ribs
		stroke(s, "Chest", { side * 0.4, 0.62, f }, { side * 2.2, 1.2, f }, 0.3, "bone", flat)
		stroke(s, "Chest", { side * 0.42, 0.12, f }, { side * 2.1, 0.55, f }, 0.28, "bone", mark)
	end)
	stroke(s, "Chest", { -0.2, 1.75, f }, { -0.42, 2.3, f }, 0.34, "bone", mark)
	stroke(s, "Chest", { 0.16, 2.2, f }, { 0.42, 2.95, f }, 0.3, "bone", mark)
	-- the furnace behind the crack
	Devil.line(s, "Chest", { { 0.1, 2.0, f }, { -0.14, 1.5, f }, { 0.17, 0.98, f }, { -0.1, 0.42, f }, { 0.1, -0.1, f } }, 0.2, 0.17, 0.16, "glow", neon)
	Devil.line(s, "Chest", { { -0.14, 1.5, f - 0.05 }, { 0.17, 0.98, f - 0.05 }, { -0.1, 0.42, f - 0.05 } }, 0.08, 0.08, 0.16, "hot", neon)
	Devil.line(s, "Waist", { { 0.1, 1.3, -1.05 }, { -0.08, 0.92, -1.05 }, { 0, 0.55, -1.05 } }, 0.14, 0.07, 0.16, "glow", { mat = "neon", shadow = false, line = false, d = 2 })

	-- ───── arms ─────
	s:mirror(function(side, L)
		local pad = "Pad" .. L
		s:bone(pad, "Chest", { side * 2.3, 2.45, 0 })
		-- blades over the shoulder, each with a pale edge
		for i, q in { { 0.62, 2.3, 2.7, 0.35 }, { 0.3, 3.4, 0.75, 0.0 }, { -0.25, 2.7, -0.75, -0.1 } } do
			local tip = { side * q[2], q[3], q[4] }
			local a, b = { side * -0.6, q[1], -1.36 }, { side * -0.5, q[1] + 0.12, 1.3 }
			s:tri(pad, a, b, tip, 0.3, "iron", if i == 3 then fine else nil)
			cut(s, pad, { a[1], a[2] + 0.2, a[3] - 0.05 }, { a[1], a[2] - 0.12, a[3] - 0.05 }, { tip[1], tip[2] + 0.12, tip[3] - 0.03 }, 0.14, "bone", if i == 3 then mark else flat)
		end
		local a, b, h = "Arm" .. L, "Arm" .. L .. "b", "Hand" .. L
		s:bone(a, "Chest", { side * 2.42, 2.05, 0 })
		block(s, a, { 1.76, 2.7, 1.95 }, { side * 0.92, -0.95, 0 }, "soot", 0.12)
		vee(s, a, { side * 1.0, -1.65, -1.01 }, 0.78, 0.62, 0.32, "bone", mark)
		s:bone(b, a, { side * 0.92, -2.2, 0 })
		block(s, b, { 1.92, 2.5, 2.1 }, { 0, -1.12, 0 }, "soot", 0.12)
		vee(s, b, { 0, -1.0, -1.09 }, 0.95, 0.75, 0.36, "bone", flat)
		vee(s, b, { 0, -1.75, -1.09 }, 0.95, 0.75, 0.32, "bone", mark)
		stroke(s, b, { side * 0.98, -2.2, 0 }, { side * 0.98, -0.2, -0.4 }, 0.9, "fold", mark, { side, 0, 0 })
		s:tri(b, { side * 0.98, -0.5, -0.3 }, { side * 0.98, -2.0, 0.2 }, { side * 1.75, 0.75, 0.95 }, 0.16, "iron", fine)
		s:bone(h, b, { 0, -2.35, 0 })
		block(s, h, { 1.66, 0.95, 1.8 }, { 0, -0.36, 0 }, "iron", 0.1)
		for i = -1, 1 do
			cut(s, h, { i * 0.52 - side * 0.24, -0.7, -0.35 }, { i * 0.52 + side * 0.26, -0.7, -0.35 }, { i * 0.6 - side * 0.1, -2.0, -0.75 }, 0.36, "dark", if i == 0 then nil else fine)
		end
		cut(s, h, { side * -0.8, -0.2, -0.8 }, { side * -0.8, -0.65, -0.45 }, { side * -0.95, -1.35, -1.2 }, 0.3, "dark", fine)
		s:trail(h, { side * -0.5, -0.4, -0.3 }, { side * 0.5, -2.0, -0.6 }, "glow")
		s:socket("Claw" .. L, h, { 0, -1.3, -0.5 })
	end)

	-- ───── the head ─────
	s:bone("Neck", "Chest", { 0, 2.6, -0.1 })
	s:bone("Head", "Neck", { 0, 0.15, 0 })
	s:box("Neck", { 1.5, 0.5, 1.4 }, { 0, 0.05, 0.05 }, "soot")
	s:soft("Head", { 2.3, 2.15, 2.15 }, { 0, 1.1, 0 }, "ash", 0.16)
	local z = -1.1
	s:mirror(function(side)
		-- a black burn across the eyes, torn at its lower edge, and the eyes in it
		s:tri("Head", { side * 0.06, 1.42, z }, { side * 0.12, 0.98, z }, { side * 1.14, 1.82, z + 0.02 }, 0.07, "dark", flat)
		s:tri("Head", { side * 0.12, 0.98, z }, { side * 1.14, 1.82, z + 0.02 }, { side * 1.12, 0.84, z + 0.02 }, 0.07, "dark", flat)
		cut(s, "Head", { side * 0.5, 0.98, z }, { side * 0.78, 0.94, z }, { side * 0.6, 0.42, z }, 0.07, "dark", flat)
		cut(s, "Head", { side * 1.12, 0.94, z }, { side * 0.8, 0.94, z }, { side * 1.1, 0.12, z }, 0.07, "dark", flat)
		local rot = { 0, 0, side * 24 }
		s:box("Head", { 0.66, 0.24, 0.08 }, { side * 0.6, 1.2, z - 0.04 }, "glow", { rot = rot, mat = "neon", face = "open|happy", shadow = false, line = false })
		s:box("Head", { 0.74, 0.34, 0.08 }, { side * 0.6, 1.2, z - 0.04 }, "glow", { rot = rot, mat = "neon", face = "angry", shadow = false, line = false })
		s:box("Head", { 0.17, 0.2, 0.08 }, { side * 0.5, 1.16, z - 0.08 }, "hot", { rot = rot, mat = "neon", face = "open|angry|happy", shadow = false, line = false })
		s:box("Head", { 0.66, 0.06, 0.08 }, { side * 0.6, 1.16, z - 0.04 }, "glow", { rot = rot, mat = "neon", face = "blink|hurt", shadow = false, line = false })
		-- pointed ears
		cut(s, "Head", { side * 1.08, 1.3, 0.1 }, { side * 1.08, 0.7, 0.05 }, { side * 2.1, 1.5, 0.6 }, 0.18, "ash", fine)
	end)
	-- a crack from the brow through one eye down to the jaw, fire behind it
	Devil.line(s, "Head", { { 0.28, 2.0, z - 0.02 }, { 0.44, 1.5, z - 0.05 }, { 0.62, 0.8, z - 0.02 }, { 0.5, 0.42, z - 0.02 }, { 0.66, 0.08, z - 0.02 } }, 0.09, 0.05, 0.07, "glow", { mat = "neon", shadow = false, line = false, d = 2 })
	-- a mouth like a torn page: closed it is one crooked line, open it is full of teeth and fire
	for i, q in { { -0.62, 0.3, -0.2, 0.42 }, { -0.2, 0.42, 0.1, 0.34 }, { 0.1, 0.34, 0.56, 0.24 } } do
		bar(s, "Head", { q[1], q[2], z }, { q[3], q[4], z }, 0.09, 0.07, "dark", { face = "open|blink|happy", shadow = false, line = false, d = if i == 2 then 1 else 1 })
	end
	s:box("Head", { 1.36, 0.6, 0.06 }, { 0, 0.4, z }, "dark", { face = "angry|hurt", shadow = false, line = false })
	s:box("Head", { 1.1, 0.2, 0.08 }, { 0, 0.4, z - 0.01 }, "glow", { mat = "neon", face = "angry|hurt", shadow = false, line = false })
	for i = -2, 2 do
		cut(s, "Head", { i * 0.26 - 0.14, 0.71, z - 0.05 }, { i * 0.26 + 0.14, 0.71, z - 0.05 }, { i * 0.26, 0.38, z - 0.06 }, 0.06, "bone", { face = "angry|hurt", shadow = false, line = false })
		cut(s, "Head", { i * 0.26 + 0.24, 0.09, z - 0.05 }, { i * 0.26 - 0.02, 0.09, z - 0.05 }, { i * 0.26 + 0.12, 0.36, z - 0.06 }, 0.06, "bone", { face = "angry|hurt", d = 2, shadow = false, line = false })
	end

	-- hair: cut like paper, parted over the brow, long down its back
	s:box("Head", { 2.44, 0.7, 2.2 }, { 0, 1.98, 0.12 }, "hair")
	s:box("Head", { 2.4, 1.7, 0.5 }, { 0, 1.2, 1.02 }, "root")
	s:tri("Head", { -1.0, 2.2, -0.3 }, { 0.5, 2.25, -0.4 }, { -0.5, 3.0, 1.5 }, 0.4, "light")
	s:tri("Head", { -0.2, 2.2, -0.4 }, { 1.15, 2.2, -0.2 }, { 0.85, 2.85, 1.6 }, 0.4, "hair", fine)
	cut(s, "Head", { -0.34, 2.36, z - 0.1 }, { 0.22, 2.4, z - 0.1 }, { -0.1, 1.42, z - 0.34 }, 0.2, "light")
	s:mirror(function(side)
		cut(s, "Head", { side * 0.02, 2.42, z - 0.04 }, { side * 0.85, 2.4, z - 0.02 }, { side * 0.62, 1.42, z - 0.3 }, 0.22, "hair")
		cut(s, "Head", { side * 1.26, 2.36, z + 0.2 }, { side * 0.55, 2.42, z + 0.02 }, { side * 1.5, 0.2, z - 0.14 }, 0.24, "light")
		s:tri("Head", { side * 1.16, 2.3, -0.95 }, { side * 1.24, 2.25, 0.25 }, { side * 1.75, -2.1, -1.15 }, 0.34, "hair")
		cut(s, "Head", { side * 1.2, 1.2, -0.6 }, { side * 1.3, 1.2, 0.4 }, { side * 2.1, -1.2, -0.5 }, 0.3, "light", fine)
		cut(s, "Head", { side * 1.18, 2.2, 1.2 }, { side * 1.2, 2.1, -0.2 }, { side * 2.5, -1.0, 0.9 }, 0.3, "root")
	end)
	s:bone("Mane", "Head", { 0, 1.0, 1.2 })
	s:bone("Mane2", "Mane", { 0, -2.6, 0.35 })
	s:bone("Mane3", "Mane2", { 0, -2.4, 0.1 })
	s:sway({ "Mane", "Mane2", "Mane3" }, { stiff = 26, damp = 6, wind = 5, lift = 4 })
	for i = -2, 2 do
		local w, way = math.abs(i), if i < 0 then -1 else 1
		cut(s, "Mane", { i * 0.6 - way * 0.6, 0.95, 0.1 - w * 0.05 }, { i * 0.6 + way * 0.6, 0.95, 0.1 - w * 0.05 }, { i * 1.25, -3.5 + w * 0.4, 0.55 - w * 0.12 }, 0.3, if w == 1 then "light" elseif w == 0 then "hair" else "root", if w == 1 then fine else nil)
		cut(s, "Mane2", { i * 0.85 - way * 0.65, 0.95, 0.05 - w * 0.08 }, { i * 0.85 + way * 0.65, 0.95, 0.05 - w * 0.08 }, { i * 1.6, -3.1 + w * 0.5, 0.25 }, 0.28, if w == 2 then "light" elseif w == 0 then "root" else "hair", if w == 1 then fine else nil)
	end
	for i = -1, 1 do
		cut(s, "Mane3", { i * 1.0 - 0.6, 0.9, 0 }, { i * 1.0 + 0.6, 0.9, 0 }, { i * 1.5, -2.5 + math.abs(i) * 0.5, 0.2 }, 0.26, if i == 0 then "light" else "root", if i == 0 then nil else fine)
	end

	-- horns
	s:mirror(function(side)
		Devil.horn(s, "Head", side, HORN, 7, "soot", "glow", { seam = "glow", tipMat = "neon" })
	end)

	-- what is left of the crown: five pieces of old gold that hang over its head, hot where they broke
	s:bone("Crown", "Head", { 0, 3.35, 0.1 }, { -8, 0, 5 })
	for i = 1, 6 do
		if i ~= 2 then
			local shard = "Shard" .. i
			local turn = (i - 1) * 60
			s:bone(shard, "Crown", { math.sin(math.rad(turn)) * 1.28, 0, -math.cos(math.rad(turn)) * 1.28 }, { -14, -turn, (i % 3 - 1) * 8 })
			local tall = if i % 2 == 1 then 1.55 else 1.1
			s:box(shard, { 1.16, 0.36, 0.18 }, { 0, 0, 0 }, "gold")
			s:tri(shard, { -0.5, 0.15, 0 }, { 0.5, 0.15, 0 }, { 0.04, tall, 0 }, 0.16, "gold")
			s:box(shard, { 0.08, 0.42, 0.24 }, { 0.6, 0, 0 }, "glow", { mat = "neon", shadow = false, line = false, d = 2 })
			s:ball(shard, { 0.26, 0.3, 0.16 }, { 0, 0.42, -0.08 }, "glow", { mat = "neon", shadow = false, line = false, d = if i % 2 == 1 then 1 else 2 })
		end
	end

	-- ───── wings ─────
	s:mirror(function(side, L)
		Devil.wing(s, "Chest", side, L, HIGH)
		Devil.wing(s, "Chest", side, L, LOW)
	end)
	s:trail("WingL1", { 0, -7.5, 0 }, { 0, -8.8, 0 }, "glow")
	s:trail("WingR1", { 0, -7.5, 0 }, { 0, -8.8, 0 }, "glow")
	s:socket("Mouth", "Head", { 0, 0.45, -1.5 })
	s:socket("Heart", "Chest", { 0, 1.0, -1.7 })
	s:socket("Crown", "Crown", { 0, 0.6, 0 })

	-- ───── animation ─────
	local ARM, ARMB, HAND = { 8, 0, 16 }, { 22, 0, -6 }, { 8, 0, 0 }
	-- beside the player the wings stay half closed, so they do not cover the enemies; every attack throws them open
	local REST, BACK = 0.42, 19
	-- arms hang away from the body, one knee a little up; wings as wide as `open`
	local function stand(keys: { [string]: any }, open: number?): { [string]: any }
		for _, side in { -1, 1 } do
			local L = if side < 0 then "L" else "R"
			for name, r in { [`Arm{L}`] = ARM, [`Arm{L}b`] = ARMB, [`Hand{L}`] = HAND } :: { [string]: any } do
				if not keys[name] then
					keys[name] = { { 0, r[1], side * r[2], side * r[3] } }
				end
			end
		end
		keys.LegL = keys.LegL or { { 0, 6, 0, -5 } }
		keys.LegR = keys.LegR or { { 0, 16, 0, 5 } }
		keys.LegLb = keys.LegLb or { { 0, -14, 0, 0 } }
		keys.LegRb = keys.LegRb or { { 0, -34, 0, 0 } }
		if not keys.WingL then
			wings(keys, HIGH, { { 0, open or REST, 0, if open then 0 else BACK } })
		end
		if not keys.LowL then
			wings(keys, LOW, { { 0, open or REST, 0, if open then 0 else BACK } })
		end
		return keys
	end
	-- it hangs in the air and breathes; the crown goes round
	local function hang(period: number, amp: number?): { any }
		local waves: { any } = {
			{ "Hips", "y", 0.28, period }, { "Chest", "rx", 1.8, period, 0.1 }, { "Neck", "rx", -1.4, period, 0.2 }, { "PadL", "rz", 2.2, period, 0.2 }, { "PadR", "rz", -2.2, period, 0.2 },
			{ "ArmL", "rz", -2.4, period, 0.3 }, { "ArmR", "rz", 2.4, period, 0.3 }, { "HandL", "rx", 6, period, 0.4 }, { "HandR", "rx", 6, period, 0.46 },
			{ "LegL", "rx", 3, period, 0.55 }, { "LegR", "rx", 3, period, 0.65 }, { "LegLb", "rx", 4, period, 0.6 }, { "LegRb", "rx", 4, period, 0.7 },
		}
		Devil.beat(waves, HIGH, amp or 5, period, 0)
		Devil.beat(waves, LOW, (amp or 5) * 0.8, period, 0.3)
		return waves
	end
	local idle = hang(3.2)
	for i = 1, 6 do
		if i ~= 2 then
			table.insert(idle, { "Shard" .. i, "y", 0.16, 3.2, i / 6 })
		end
	end
	s:clip("idle", {
		length = 9.6, loop = true, waves = idle,
		keys = stand({
			Hips = { { 0, 0, 0, 0, y = 1.3 } },
			Crown = { { 0, 0, 0, 0 }, { 9.6, 0, 360, 0, e = "lin" } },
			Neck = { { 0, 0, 0, 0 }, { 2.0, 0, 0, 0 }, { 2.7, 3, 26, 0, e = "smooth" }, { 4.0, 3, 26, 0 }, { 4.8, 3, -22, 4, e = "smooth" }, { 6.2, 3, -22, 4 }, { 7.0, 0, 0, 0, e = "smooth" }, { 9.6, 0, 0, 0 } },
		}),
		faces = { { 0, "open" }, { 7.2, "angry" }, { 8.6, "open" } },
		cues = { { 7.2, "growl" } },
	})

	-- both sides alike: rows of { time, rx, ry, rz } for the right side, the left one is turned round
	local function both(keys: { [string]: any }, name: string, tail: string, rows: { { [any]: any } })
		for _, half in { { "L", -1 }, { "R", 1 } } do
			local side = half[2] :: number
			local out = {}
			for k, r in rows do
				out[k] = { r[1], r[2] or 0, side * (r[3] or 0), side * (r[4] or 0), x = side * (r.x or 0), y = r.y, z = r.z, e = r.e }
			end
			keys[name .. (half[1] :: string) .. tail] = out
		end
	end

	-- it breaks out of the shell: folded up small, thrown open, and then it leans over whoever is there and roars
	local rise: { [string]: any } = {
		Hips = { { 0, -34, 0, 0, y = -1.6 }, { 0.36, -40, 0, 0, y = -2.0, e = "smooth" }, { 0.56, 12, 0, 0, y = 3.0, e = "out" }, { 0.74, 8, 0, 0, y = 2.9 }, { 0.92, -10, 0, 0, y = 2.3, e = "smooth" }, { 1.12, -8, 0, 0, y = 2.1 }, { 1.4, 0, 0, 0, y = 1.3, e = "smooth" } },
		Waist = { { 0, -22, 0, 0 }, { 0.36, -28, 0, 0 }, { 0.56, 10, 0, 0, e = "out" }, { 0.74, 8, 0, 0 }, { 0.92, -8, 0, 0, e = "smooth" }, { 1.4, 0, 0, 0, e = "smooth" } },
		Chest = { { 0, -24, 0, 0 }, { 0.36, -30, 0, 0 }, { 0.58, 18, 0, 0, e = "back" }, { 0.74, 16, 0, 0 }, { 0.92, -14, 0, 0, e = "smooth" }, { 1.12, -12, 0, 0 }, { 1.4, 0, 0, 0, e = "smooth" } },
		Neck = { { 0, -36, 0, 0 }, { 0.36, -40, 0, 0 }, { 0.58, 24, 0, 0, e = "out" }, { 0.72, 20, 0, 0 }, { 0.92, 16, 6, 0, e = "smooth" }, { 0.99, 12, -6, 0 }, { 1.06, 16, 5, 0 }, { 1.14, 12, 0, 0 }, { 1.4, 0, 0, 0, e = "smooth" } },
		Crown = { { 0, 0, 0, 0, y = -0.5 }, { 0.56, 0, 90, 0, y = 1.0, e = "out" }, { 1.4, 0, 360, 0 } },
	}
	both(rise, "Leg", "", { { 0, 92, 0, 10 }, { 0.36, 98, 0, 8 }, { 0.58, -6, 0, 12, e = "back" }, { 1.0, 4, 0, 12 }, { 1.4, 10, 0, 5 } })
	both(rise, "Leg", "b", { { 0, -118, 0, 0 }, { 0.36, -124, 0, 0 }, { 0.6, -24, 0, 0, e = "out" }, { 1.0, -34, 0, 0 }, { 1.4, -22, 0, 0 } })
	both(rise, "Arm", "", { { 0, 62, 24, -14 }, { 0.36, 70, 30, -18 }, { 0.58, -18, 0, 58, e = "back" }, { 1.0, -10, 0, 50 }, { 1.4, 8, 0, 16 } })
	both(rise, "Arm", "b", { { 0, 96, 0, 0 }, { 0.36, 104, 0, 0 }, { 0.6, 40, 0, 0, e = "out" }, { 1.0, 48, 0, 0 }, { 1.4, 22, 0, -6 } })
	both(rise, "Hand", "", { { 0, 30, 0, 0 }, { 0.6, -18, 0, 0, e = "out" }, { 1.4, 8, 0, 0 } })
	wings(rise, HIGH, { { 0, 0, -16, -64 }, { 0.36, 0, -20, -72 }, { 0.6, 1.16, 10, 6, e = "out" }, { 1.0, 1.08, 6, 2 }, { 1.4, REST, 0, BACK } })
	wings(rise, LOW, { { 0, 0, -10, -58 }, { 0.36, 0, -12, -66 }, { 0.64, 1.16, 8, 6, e = "out" }, { 1.0, 1.08, 4, 2 }, { 1.4, REST, 0, BACK } })
	s:clip("rise", { length = 1.4, keys = rise, faces = { { 0, "blink" }, { 0.42, "angry" }, { 1.3, "open" } }, cues = { { 0.55, "roar" } } })
	s:clip("appear", { length = 1.4, keys = rise, faces = { { 0, "blink" }, { 0.42, "angry" }, { 1.3, "open" } }, cues = { { 0.55, "roar" } } })
	-- and wraps itself up again when the fight is over
	local fold: { [string]: any } = {
		Hips = { { 0, 0, 0, 0, y = 1.3 }, { 0.2, 6, 0, 0, y = 1.7 }, { 0.7, -38, 0, 0, y = -1.8, e = "in" } },
		Waist = { { 0, 0, 0, 0 }, { 0.7, -28, 0, 0, e = "in" } }, Chest = { { 0, 0, 0, 0 }, { 0.2, 6, 0, 0 }, { 0.7, -30, 0, 0, e = "in" } }, Neck = { { 0, 0, 0, 0 }, { 0.7, -40, 0, 0, e = "in" } },
		Crown = { { 0, 0, 0, 0 }, { 0.7, 0, 180, 0, y = -0.5 } },
	}
	both(fold, "Leg", "", { { 0, 10, 0, 5 }, { 0.7, 96, 0, 8, e = "in" } })
	both(fold, "Leg", "b", { { 0, -22, 0, 0 }, { 0.7, -122, 0, 0, e = "in" } })
	both(fold, "Arm", "", { { 0, 8, 0, 16 }, { 0.2, 0, 0, 34 }, { 0.7, 70, 30, -18, e = "in" } })
	both(fold, "Arm", "b", { { 0, 22, 0, -6 }, { 0.7, 104, 0, 0, e = "in" } })
	wings(fold, HIGH, { { 0, REST, 0, BACK }, { 0.2, 1.05, 6, 6 }, { 0.7, 0, -20, -72, e = "in" } })
	wings(fold, LOW, { { 0, REST, 0, BACK }, { 0.2, 1.05, 6, 6 }, { 0.7, 0, -12, -66, e = "in" } })
	s:clip("fold", { length = 0.7, hold = true, keys = fold, faces = { { 0, "open" }, { 0.3, "blink" } } })

	-- ───── how it moves and fights ─────
	-- it never walks: leans into the air, legs trailing, and every beat of the wings carries it ten steps
	local fly: { any } = {
		{ "Hips", "y", 0.4, 1.2, 0.2 }, { "Chest", "rx", 3, 1.2, 0.1 }, { "Neck", "rx", -2.4, 1.2, 0.2 }, { "ArmL", "rx", 5, 1.2, 0.4 }, { "ArmR", "rx", 5, 1.2, 0.46 },
		{ "LegL", "rx", 5, 1.2, 0.5 }, { "LegR", "rx", 5, 1.2, 0.7 }, { "LegLb", "rx", 7, 1.2, 0.6 }, { "LegRb", "rx", 7, 1.2, 0.8 },
	}
	Devil.beat(fly, HIGH, 20, 1.2, 0)
	Devil.beat(fly, LOW, 14, 1.2, 0.2)
	local glide = stand({
		Hips = { { 0, -17, 0, 0, y = 1.7 } }, Chest = { { 0, -5, 0, 0 } }, Neck = { { 0, 21, 0, 0 } }, Crown = { { 0, 0, 0, 0 }, { 4.8, 0, 360, 0, e = "lin" } },
		LegL = { { 0, -14, 0, -6 } }, LegLb = { { 0, -26, 0, 0 } }, LegR = { { 0, -2, 0, 6 } }, LegRb = { { 0, -52, 0, 0 } },
	})
	both(glide, "Arm", "", { { 0, -24, 0, 24 } })
	both(glide, "Arm", "b", { { 0, 30, 0, -6 } })
	s:clip("walk", { length = 4.8, loop = true, waves = fly, keys = glide, faces = { { 0, "open" } } })

	-- Black Claw: folds its wings behind it, is suddenly there, and the whole body turns the hand through
	local claw: { [string]: any } = {
		Hips = { { 0, 0, 0, 0, y = 1.3 }, { 0.37, 8, -34, 0, y = 2.0, z = 1.1, e = "smooth" }, { 0.5, -20, 40, 0, y = 0.9, z = -1.8, e = "in" }, { 0.66, -16, 52, 4, y = 0.8, z = -1.6, e = "out" }, { 0.86, -10, 40, 2, y = 1.0, z = -1.0 }, { 1.2, 0, 0, 0, y = 1.3, e = "smooth" } },
		Waist = { { 0, 0, 0, 0 }, { 0.37, 4, -14, 0 }, { 0.5, -8, 16, 0, e = "in" }, { 0.86, -6, 16, 0 }, { 1.2, 0, 0, 0 } },
		Chest = { { 0, 0, 0, 0 }, { 0.37, 8, -28, -6 }, { 0.5, -10, 34, 8, e = "in" }, { 0.66, -8, 40, 8 }, { 0.86, -6, 30, 4 }, { 1.2, 0, 0, 0 } },
		Neck = { { 0, 0, 0, 0 }, { 0.37, -6, 56, 0 }, { 0.5, 16, -62, 0, e = "in" }, { 0.86, 12, -58, 0 }, { 1.2, 0, 0, 0 } },
		ArmR = { { 0, 8, 0, 16 }, { 0.2, -30, 0, 70 }, { 0.37, -46, -20, 104, e = "smooth" }, { 0.5, 78, 20, 40, e = "in" }, { 0.64, 74, 40, -44, e = "out" }, { 0.86, 56, 30, -40 }, { 1.2, 8, 0, 16, e = "smooth" } },
		ArmRb = { { 0, 22, 0, -6 }, { 0.37, 74, 0, 0 }, { 0.5, 10, 0, 0, e = "in" }, { 0.66, 44, 0, 0 }, { 1.2, 22, 0, -6 } },
		HandR = { { 0, 8, 0, 0 }, { 0.37, -34, 0, 0 }, { 0.5, 20, 0, 0, e = "in" }, { 0.66, 40, 0, 0 }, { 1.2, 8, 0, 0 } },
		ArmL = { { 0, 8, 0, -16 }, { 0.37, 74, 20, 10 }, { 0.5, -20, 0, -50, e = "in" }, { 0.86, -26, 0, -46 }, { 1.2, 8, 0, -16 } },
		ArmLb = { { 0, 22, 0, 6 }, { 0.37, 24, 0, 0 }, { 0.5, 58, 0, 0 }, { 1.2, 22, 0, 6 } },
		LegL = { { 0, 6, 0, -5 }, { 0.37, 30, 0, -8 }, { 0.5, -30, 0, -14, e = "in" }, { 0.86, -22, 0, -12 }, { 1.2, 6, 0, -5 } }, LegLb = { { 0, -14, 0, 0 }, { 0.37, -60, 0, 0 }, { 0.5, -26, 0, 0 }, { 1.2, -14, 0, 0 } },
		LegR = { { 0, 16, 0, 5 }, { 0.37, 4, 0, 8 }, { 0.5, 48, 0, 10, e = "in" }, { 0.86, 40, 0, 10 }, { 1.2, 16, 0, 5 } }, LegRb = { { 0, -34, 0, 0 }, { 0.37, -20, 0, 0 }, { 0.5, -58, 0, 0 }, { 1.2, -34, 0, 0 } },
		Crown = { { 0, 0, 0, 0 }, { 0.5, 0, 200, 0, e = "in" }, { 1.2, 0, 360, 0, e = "out" } },
	}
	wings(claw, HIGH, { { 0, REST, 0, BACK }, { 0.37, 0.3, 14, 34 }, { 0.54, 1.12, -8, -20, e = "out" }, { 0.86, 1.0, 0, -8 }, { 1.2, REST, 0, BACK } })
	wings(claw, LOW, { { 0, REST, 0, BACK }, { 0.37, 0.3, 8, 34 }, { 0.56, 1.12, -6, -16, e = "out" }, { 0.86, 1.0, 0, -6 }, { 1.2, REST, 0, BACK } })
	s:clip("attack", { length = 1.2, hit = 0.5, keys = claw, faces = { { 0, "open" }, { 0.12, "angry" }, { 0.95, "open" } } })

	-- Furnace: digs both hands into the crack in its chest and tears it wide open
	local tear: { [string]: any } = {
		Hips = { { 0, 0, 0, 0, y = 1.3 }, { 0.42, -8, 0, 0, y = 1.6, e = "smooth" }, { 0.57, -12, 0, 0, y = 1.5 }, { 0.7, 14, 0, 0, y = 2.3, z = 0.8, e = "back" }, { 1.4, 10, 0, 0, y = 2.2, z = 1.5 }, { 1.9, 0, 0, 0, y = 1.3, e = "smooth" } },
		Waist = { { 0, 0, 0, 0 }, { 0.57, -14, 0, 0 }, { 0.7, 12, 0, 0, e = "back" }, { 1.4, 10, 0, 0 }, { 1.9, 0, 0, 0 } },
		Chest = { { 0, 0, 0, 0 }, { 0.42, -16, 0, 0 }, { 0.57, -24, 0, 0 }, { 0.7, 20, 0, 0, e = "back" }, { 0.82, 15, 0, 0 }, { 0.92, 19, 0, 0 }, { 1.02, 15, 0, 0 }, { 1.12, 19, 0, 0 }, { 1.22, 15, 0, 0 }, { 1.4, 17, 0, 0 }, { 1.9, 0, 0, 0 } },
		Neck = { { 0, 0, 0, 0 }, { 0.42, -18, 0, 0 }, { 0.57, -26, 0, 0 }, { 0.7, -20, 0, 0, e = "out" }, { 0.86, -34, 5, 0 }, { 1.0, -34, -5, 0 }, { 1.14, -34, 5, 0 }, { 1.4, -30, 0, 0 }, { 1.9, 0, 0, 0 } },
		Crown = { { 0, 0, 0, 0 }, { 0.57, 0, 60, 0, y = -0.3 }, { 0.74, 0, 160, 0, y = 1.6, e = "out" }, { 1.4, 0, 300, 0, y = 1.2 }, { 1.9, 0, 360, 0 } },
	}
	both(tear, "Arm", "", { { 0, 8, 0, 16 }, { 0.34, 58, 0, -8, e = "smooth" }, { 0.57, 52, 0, -16 }, { 0.72, -4, 0, 88, e = "back" }, { 1.4, -10, 0, 80 }, { 1.9, 8, 0, 16, e = "smooth" } })
	both(tear, "Arm", "b", { { 0, 22, 0, -6 }, { 0.34, 92, 0, -36, e = "smooth" }, { 0.57, 98, 0, -42 }, { 0.72, 34, 0, 0, e = "back" }, { 1.4, 42, 0, 0 }, { 1.9, 22, 0, -6 } })
	both(tear, "Hand", "", { { 0, 8, 0, 0 }, { 0.34, 40, 0, 0 }, { 0.72, -36, 0, 0, e = "out" }, { 1.4, -28, 0, 0 }, { 1.9, 8, 0, 0 } })
	both(tear, "Leg", "", { { 0, 10, 0, 5 }, { 0.57, 40, 0, 6 }, { 0.74, -10, 0, 14, e = "out" }, { 1.4, -6, 0, 14 }, { 1.9, 10, 0, 5 } })
	both(tear, "Leg", "b", { { 0, -22, 0, 0 }, { 0.57, -70, 0, 0 }, { 0.74, -20, 0, 0, e = "out" }, { 1.4, -28, 0, 0 }, { 1.9, -22, 0, 0 } })
	wings(tear, HIGH, { { 0, REST, 0, BACK }, { 0.57, 0.5, -4, -34 }, { 0.74, 1.16, 12, 10, e = "out" }, { 1.4, 1.1, 10, 14 }, { 1.9, REST, 0, BACK } })
	wings(tear, LOW, { { 0, REST, 0, BACK }, { 0.57, 0.5, -4, -30 }, { 0.76, 1.16, 8, 10, e = "out" }, { 1.4, 1.1, 6, 14 }, { 1.9, REST, 0, BACK } })
	s:clip("furnace", { length = 1.9, hit = 0.7, keys = tear, faces = { { 0, "open" }, { 0.3, "angry" }, { 1.6, "open" } } })

	-- Falling Crown: reaches up, the pieces of the crown leave its head for the sky, and the hand comes down
	local call: { [string]: any } = {
		Hips = { { 0, 0, 0, 0, y = 1.3 }, { 0.5, 8, -10, 0, y = 2.4, e = "smooth" }, { 0.72, 10, -12, 0, y = 2.6 }, { 0.86, -20, 8, 0, y = 0.7, z = -0.8, e = "in" }, { 1.15, -16, 8, 0, y = 0.8, z = -0.6 }, { 1.7, 0, 0, 0, y = 1.3, e = "smooth" } },
		Waist = { { 0, 0, 0, 0 }, { 0.72, 8, 0, 0 }, { 0.86, -12, 0, 0, e = "in" }, { 1.15, -10, 0, 0 }, { 1.7, 0, 0, 0 } },
		Chest = { { 0, 0, 0, 0 }, { 0.72, 12, -12, 10 }, { 0.86, -18, 14, -6, e = "in" }, { 1.15, -14, 12, -4 }, { 1.7, 0, 0, 0 } },
		Neck = { { 0, 0, 0, 0 }, { 0.4, 22, 8, 0 }, { 0.72, 26, 10, 0 }, { 0.86, 12, -12, 0, e = "in" }, { 1.15, 14, -10, 0 }, { 1.7, 0, 0, 0 } },
		ArmR = { { 0, 8, 0, 16 }, { 0.36, 150, 0, 24, e = "smooth" }, { 0.72, 166, 0, 20 }, { 0.86, 42, 0, 6, e = "in" }, { 1.15, 34, 0, 8 }, { 1.7, 8, 0, 16, e = "smooth" } },
		ArmRb = { { 0, 22, 0, -6 }, { 0.36, 34, 0, 0 }, { 0.72, 12, 0, 0 }, { 0.86, 8, 0, 0 }, { 1.7, 22, 0, -6 } },
		HandR = { { 0, 8, 0, 0 }, { 0.36, -50, 0, 0 }, { 0.6, -56, 0, 0 }, { 0.72, 40, 0, 0, e = "smooth" }, { 1.15, 50, 0, 0 }, { 1.7, 8, 0, 0 } },
		ArmL = { { 0, 8, 0, -16 }, { 0.72, -30, 0, -38 }, { 0.86, -34, 0, -66, e = "in" }, { 1.15, -30, 0, -58 }, { 1.7, 8, 0, -16 } },
		ArmLb = { { 0, 22, 0, 6 }, { 0.72, 40, 0, 0 }, { 0.86, 60, 0, 0 }, { 1.7, 22, 0, 6 } },
		LegL = { { 0, 6, 0, -5 }, { 0.72, -12, 0, -6 }, { 0.86, 44, 0, -10, e = "in" }, { 1.15, 40, 0, -10 }, { 1.7, 6, 0, -5 } }, LegLb = { { 0, -14, 0, 0 }, { 0.72, -30, 0, 0 }, { 0.86, -76, 0, 0 }, { 1.7, -14, 0, 0 } },
		LegR = { { 0, 16, 0, 5 }, { 0.72, 0, 0, 8 }, { 0.86, -16, 0, 12, e = "in" }, { 1.7, 16, 0, 5 } }, LegRb = { { 0, -34, 0, 0 }, { 0.72, -20, 0, 0 }, { 0.86, -40, 0, 0 }, { 1.7, -34, 0, 0 } },
		Crown = { { 0, 0, 0, 0 }, { 0.3, 0, 180, 0, y = 1.0, e = "in" }, { 0.62, 0, 900, 0, y = 34, e = "in" }, { 1.2, 0, 900, 0, y = 34 }, { 1.66, 0, 1440, 0, e = "out" }, { 1.7, 0, 1440, 0 } },
	}
	wings(call, HIGH, { { 0, REST, 0, BACK }, { 0.72, 1.1, 20, 14 }, { 0.88, 1.0, -22, -18, e = "out" }, { 1.15, 0.95, -14, -12 }, { 1.7, REST, 0, BACK } })
	wings(call, LOW, { { 0, REST, 0, BACK }, { 0.72, 1.1, 14, 12 }, { 0.9, 1.0, -16, -16, e = "out" }, { 1.15, 0.95, -10, -10 }, { 1.7, REST, 0, BACK } })
	s:clip("crownfall", { length = 1.7, hit = 0.86, keys = call, faces = { { 0, "open" }, { 0.3, "angry" }, { 1.4, "open" } } })

	-- Wings of Ash: up on one beat, wrapped in its own arms, and then all four wings come forward at once
	local storm: { [string]: any } = {
		Hips = { { 0, 0, 0, 0, y = 1.3 }, { 0.3, -10, 0, 0, y = 0.6, e = "smooth" }, { 0.54, 8, 0, 0, y = 4.2, z = 0.6, e = "out" }, { 0.68, 24, 0, 0, y = 4.0, z = 1.8, e = "in" }, { 1.0, 18, 0, 0, y = 3.4, z = 2.0 }, { 1.6, 0, 0, 0, y = 1.3, e = "smooth" } },
		Waist = { { 0, 0, 0, 0 }, { 0.54, -10, 0, 0 }, { 0.68, 8, 0, 0, e = "in" }, { 1.0, 6, 0, 0 }, { 1.6, 0, 0, 0 } },
		Chest = { { 0, 0, 0, 0 }, { 0.54, -20, 0, 0 }, { 0.68, 14, 0, 0, e = "in" }, { 1.0, 10, 0, 0 }, { 1.6, 0, 0, 0 } },
		Neck = { { 0, 0, 0, 0 }, { 0.54, 6, 0, 0 }, { 0.68, -32, 0, 0, e = "in" }, { 1.0, -26, 0, 0 }, { 1.6, 0, 0, 0 } },
		Crown = { { 0, 0, 0, 0 }, { 0.68, 0, 120, 0, y = 0.8 }, { 1.6, 0, 360, 0 } },
	}
	both(storm, "Arm", "", { { 0, 8, 0, 16 }, { 0.3, 66, 0, -20, e = "smooth" }, { 0.54, 72, 0, -30 }, { 0.7, 20, 0, 84, e = "back" }, { 1.0, 16, 0, 74 }, { 1.6, 8, 0, 16 } })
	both(storm, "Arm", "b", { { 0, 22, 0, -6 }, { 0.3, 96, 0, -34, e = "smooth" }, { 0.54, 104, 0, -40 }, { 0.7, 16, 0, 0, e = "back" }, { 1.0, 24, 0, 0 }, { 1.6, 22, 0, -6 } })
	both(storm, "Hand", "", { { 0, 8, 0, 0 }, { 0.54, 30, 0, 0 }, { 0.7, -40, 0, 0, e = "out" }, { 1.6, 8, 0, 0 } })
	both(storm, "Leg", "", { { 0, 10, 0, 5 }, { 0.3, 34, 0, 6 }, { 0.54, 60, 0, 6 }, { 0.7, 6, 0, 16, e = "out" }, { 1.0, 4, 0, 14 }, { 1.6, 10, 0, 5 } })
	both(storm, "Leg", "b", { { 0, -22, 0, 0 }, { 0.3, -60, 0, 0 }, { 0.54, -104, 0, 0 }, { 0.7, -30, 0, 0, e = "out" }, { 1.6, -22, 0, 0 } })
	wings(storm, HIGH, { { 0, REST, 0, BACK }, { 0.3, 1.05, 26, 20, e = "smooth" }, { 0.44, 1.0, -20, 0, e = "in" }, { 0.56, 1.16, 30, 44, e = "out" }, { 0.7, 1.16, -16, -58, e = "in" }, { 1.0, 1.0, -14, -46 }, { 1.6, REST, 0, BACK } })
	wings(storm, LOW, { { 0, REST, 0, BACK }, { 0.3, 1.05, 18, 18, e = "smooth" }, { 0.44, 1.0, -14, 0, e = "in" }, { 0.58, 1.16, 20, 40, e = "out" }, { 0.72, 1.16, -12, -52, e = "in" }, { 1.0, 1.0, -10, -40 }, { 1.6, REST, 0, BACK } })
	s:clip("wingstorm", { length = 1.6, hit = 0.68, keys = storm, faces = { { 0, "open" }, { 0.4, "angry" }, { 1.3, "open" } } })

	-- Crown of Cinders: both fists over its head; they come down (the crown stabs up), then it pulls the crown shut with its bare hands
	local shut: { [string]: any } = {
		Hips = { { 0, 0, 0, 0, y = 1.3 }, { 0.47, 12, 0, 0, y = 3.4, e = "out" }, { 0.6, -26, 0, 0, y = 0.2, z = -0.8, e = "in" }, { 0.78, -20, 0, 0, y = 0.4, z = -0.8 }, { 1.14, 6, 0, 0, y = 2.4, e = "smooth" }, { 1.3, -14, 0, 0, y = 1.4, e = "in" }, { 1.6, -10, 0, 0, y = 1.4 }, { 2.1, 0, 0, 0, y = 1.3, e = "smooth" } },
		Waist = { { 0, 0, 0, 0 }, { 0.47, 10, 0, 0 }, { 0.6, -16, 0, 0, e = "in" }, { 0.78, -14, 0, 0 }, { 1.14, 6, 0, 0 }, { 1.3, -8, 0, 0, e = "in" }, { 2.1, 0, 0, 0 } },
		Chest = { { 0, 0, 0, 0 }, { 0.47, 16, 0, 0 }, { 0.6, -24, 0, 0, e = "in" }, { 0.78, -20, 0, 0 }, { 1.14, 14, 0, 0 }, { 1.3, -14, 0, 0, e = "in" }, { 1.6, -10, 0, 0 }, { 2.1, 0, 0, 0 } },
		Neck = { { 0, 0, 0, 0 }, { 0.47, 8, 0, 0 }, { 0.6, 30, 0, 0, e = "in" }, { 1.14, -6, 0, 0 }, { 1.3, 16, 0, 0, e = "in" }, { 2.1, 0, 0, 0 } },
		Crown = { { 0, 0, 0, 0 }, { 0.6, 0, 240, 0, y = 0.4, e = "in" }, { 1.14, 0, 300, 0, y = 2.2 }, { 1.3, 0, 360, 0, y = 0, e = "in" }, { 2.1, 0, 360, 0 } },
	}
	both(shut, "Arm", "", { { 0, 8, 0, 16 }, { 0.36, 150, 0, 10, e = "smooth" }, { 0.47, 172, 0, -4 }, { 0.6, 40, 0, -6, e = "in" }, { 0.78, 34, 0, -4 }, { 1.0, 40, 0, 78, e = "smooth" }, { 1.14, 40, 0, 90 }, { 1.3, 74, 0, -26, e = "in" }, { 1.6, 70, 0, -20 }, { 2.1, 8, 0, 16, e = "smooth" } })
	both(shut, "Arm", "b", { { 0, 22, 0, -6 }, { 0.36, 40, 0, 0 }, { 0.47, 30, 0, 0 }, { 0.6, 6, 0, 0, e = "in" }, { 1.0, 30, 0, 0 }, { 1.14, 24, 0, 0 }, { 1.3, 40, 0, -20, e = "in" }, { 1.6, 44, 0, -18 }, { 2.1, 22, 0, -6 } })
	both(shut, "Hand", "", { { 0, 8, 0, 0 }, { 0.47, 20, 0, 0 }, { 0.6, 0, 0, 0 }, { 1.14, -50, 0, 0 }, { 1.3, 50, 0, 0, e = "in" }, { 2.1, 8, 0, 0 } })
	both(shut, "Leg", "", { { 0, 10, 0, 5 }, { 0.47, 44, 0, 8 }, { 0.6, 30, 0, 14, e = "in" }, { 0.78, 34, 0, 14 }, { 1.14, 0, 0, 10 }, { 2.1, 10, 0, 5 } })
	both(shut, "Leg", "b", { { 0, -22, 0, 0 }, { 0.47, -90, 0, 0 }, { 0.6, -72, 0, 0 }, { 1.14, -30, 0, 0 }, { 2.1, -22, 0, 0 } })
	wings(shut, HIGH, { { 0, REST, 0, BACK }, { 0.47, 1.12, 26, 12 }, { 0.62, 0.9, -24, -16, e = "in" }, { 1.14, 1.14, 14, 18 }, { 1.32, 1.0, -8, -34, e = "in" }, { 2.1, REST, 0, BACK } })
	wings(shut, LOW, { { 0, REST, 0, BACK }, { 0.47, 1.12, 18, 12 }, { 0.64, 0.9, -18, -16, e = "in" }, { 1.14, 1.14, 10, 18 }, { 1.34, 1.0, -6, -30, e = "in" }, { 2.1, REST, 0, BACK } })
	s:clip("special", { length = 2.1, hit = 0.6, keys = shut, faces = { { 0, "open" }, { 0.2, "angry" }, { 1.8, "open" } } })

	-- Burn the Page. The clock is that of the effect: 0.6 the wings open, 1.0 the horns turn white, 1.5 the roar, 2.2 both fists,
	-- 2.7 the wall of fire, 3.4 the crown comes down, 4.1 it closes, 4.3 the giant is gone
	local burn: { [string]: any } = {
		Hips = { { 0, -10, 0, 0 }, { 0.56, -16, 0, 0 }, { 0.72, 8, 0, 0, e = "back" }, { 1.0, -8, 0, 0, e = "smooth" }, { 1.4, -14, 0, 0, y = -1.2 }, { 1.54, 12, 0, 0, y = 1.6, e = "out" }, { 1.95, 14, 0, 0, y = 2.6 }, { 2.07, 16, 0, 0, y = 3.0 }, { 2.2, -26, 0, 0, y = -1.4, e = "in" }, { 2.5, -22, 0, 0, y = -1.0 }, { 2.72, 6, 0, 0, y = 1.4, e = "back" }, { 3.24, 10, -8, 0, y = 2.2, e = "smooth" }, { 3.4, -18, 6, 0, y = -0.6, e = "in" }, { 3.7, -14, 4, 0, y = -0.4 }, { 3.96, 8, 0, 0, y = 1.4, e = "smooth" }, { 4.1, -20, 0, 0, y = -0.8, e = "in" }, { 4.6, -18, 0, 0, y = -0.6 } },
		Waist = { { 0, -10, 0, 0 }, { 0.56, -12, 0, 0 }, { 0.72, 8, 0, 0, e = "back" }, { 1.0, -4, 0, 0 }, { 1.4, -8, 0, 0 }, { 1.54, 10, 0, 0, e = "out" }, { 2.07, 12, 0, 0 }, { 2.2, -14, 0, 0, e = "in" }, { 2.72, 4, 0, 0 }, { 3.24, 8, 0, 0 }, { 3.4, -10, 0, 0, e = "in" }, { 3.96, 6, 0, 0 }, { 4.1, -12, 0, 0, e = "in" }, { 4.6, -10, 0, 0 } },
		Chest = { { 0, -22, 0, 0 }, { 0.56, -26, 0, 0 }, { 0.72, 14, 0, 0, e = "back" }, { 1.0, -8, 0, 0 }, { 1.4, -16, 0, 0 }, { 1.54, 20, 0, 0, e = "out" }, { 1.95, 16, 0, 0 }, { 2.07, 18, 0, 0 }, { 2.2, -20, 0, 0, e = "in" }, { 2.5, -16, 0, 0 }, { 2.72, 12, 0, 0, e = "back" }, { 3.24, 14, -10, 8 }, { 3.4, -16, 12, -6, e = "in" }, { 3.96, 14, 0, 0 }, { 4.1, -18, 0, 0, e = "in" }, { 4.6, -16, 0, 0 } },
		Neck = { { 0, -34, 0, 0 }, { 0.6, -30, 0, 0 }, { 0.8, 6, 0, 0, e = "smooth" }, { 1.0, 4, 0, 0 }, { 1.4, -10, 0, 0 }, { 1.54, 30, 0, 0, e = "out" }, { 1.64, 26, 8, 0 }, { 1.74, 30, -8, 0 }, { 1.84, 26, 6, 0 }, { 1.95, 28, 0, 0 }, { 2.07, 6, 0, 0 }, { 2.2, 26, 0, 0, e = "in" }, { 2.72, -8, 0, 0 }, { 3.24, 24, 10, 0 }, { 3.4, 16, -10, 0, e = "in" }, { 3.96, 2, 0, 0 }, { 4.1, 20, 0, 0, e = "in" }, { 4.6, 18, 0, 0 } },
		Crown = { { 0, 0, 0, 0, y = 0.4 }, { 1.0, 0, 120, 0, y = 0.6 }, { 1.54, 0, 360, 0, y = 2.2, e = "in" }, { 2.2, 0, 600, 0, y = 1.4 }, { 2.76, 0, 760, 0, y = 1.2 }, { 3.1, 0, 1500, 0, y = 26, e = "in" }, { 4.6, 0, 1500, 0, y = 26 } },
		ArmR = { { 0, 60, 20, -14 }, { 0.56, 66, 24, -18 }, { 0.74, -8, 0, 62, e = "back" }, { 1.0, 4, 0, 40 }, { 1.4, 26, 0, 22 }, { 1.56, -20, 0, 86, e = "back" }, { 1.95, -14, 0, 80 }, { 2.07, 168, 0, 6, e = "smooth" }, { 2.2, 40, 0, -4, e = "in" }, { 2.5, 36, 0, 0 }, { 2.74, 10, 0, 92, e = "back" }, { 3.0, 140, 0, 30, e = "smooth" }, { 3.26, 170, 0, 18 }, { 3.4, 44, 0, 4, e = "in" }, { 3.7, 38, 0, 8 }, { 3.96, 40, 0, 92, e = "smooth" }, { 4.1, 78, 0, -26, e = "in" }, { 4.6, 74, 0, -22 } },
		ArmL = { { 0, 60, -20, 14 }, { 0.56, 66, -24, 18 }, { 0.74, -8, 0, -62, e = "back" }, { 1.0, 4, 0, -40 }, { 1.4, 26, 0, -22 }, { 1.56, -20, 0, -86, e = "back" }, { 1.95, -14, 0, -80 }, { 2.07, 168, 0, -6, e = "smooth" }, { 2.2, 40, 0, 4, e = "in" }, { 2.5, 36, 0, 0 }, { 2.74, 10, 0, -92, e = "back" }, { 3.26, -20, 0, -46, e = "smooth" }, { 3.4, -30, 0, -70, e = "in" }, { 3.7, -26, 0, -64 }, { 3.96, 40, 0, -92, e = "smooth" }, { 4.1, 78, 0, 26, e = "in" }, { 4.6, 74, 0, 22 } },
	}
	both(burn, "Arm", "b", { { 0, 100, 0, 0 }, { 0.56, 104, 0, 0 }, { 0.76, 36, 0, 0, e = "out" }, { 1.4, 70, 0, 0 }, { 1.56, 30, 0, 0, e = "out" }, { 2.07, 34, 0, 0 }, { 2.2, 6, 0, 0, e = "in" }, { 2.74, 20, 0, 0 }, { 3.26, 14, 0, 0 }, { 3.4, 10, 0, 0 }, { 3.96, 26, 0, 0 }, { 4.1, 40, 0, -16, e = "in" }, { 4.6, 42, 0, -14 } })
	both(burn, "Hand", "", { { 0, 20, 0, 0 }, { 0.76, -40, 0, 0, e = "out" }, { 1.4, 30, 0, 0 }, { 1.56, -44, 0, 0, e = "out" }, { 2.07, 24, 0, 0 }, { 2.72, -40, 0, 0 }, { 3.4, 20, 0, 0 }, { 3.96, -46, 0, 0 }, { 4.1, 50, 0, 0, e = "in" }, { 4.6, 50, 0, 0 } })
	both(burn, "Leg", "", { { 0, 40, 0, 8 }, { 0.72, 8, 0, 8 }, { 1.4, 30, 0, 8 }, { 1.56, -4, 0, 12, e = "out" }, { 2.2, 34, 0, 14, e = "in" }, { 2.72, 4, 0, 12 }, { 3.4, 26, 0, 12 }, { 4.6, 20, 0, 10 } })
	both(burn, "Leg", "b", { { 0, -80, 0, 0 }, { 0.72, -20, 0, 0 }, { 1.4, -60, 0, 0 }, { 1.56, -20, 0, 0, e = "out" }, { 2.2, -70, 0, 0, e = "in" }, { 2.72, -26, 0, 0 }, { 3.4, -56, 0, 0 }, { 4.6, -46, 0, 0 } })
	wings(burn, HIGH, { { 0, 0.05, -12, -76 }, { 0.54, 0.05, -16, -80 }, { 0.76, 1.12, 22, 4, e = "out" }, { 1.0, 1.0, 14, 0 }, { 1.4, 0.8, 4, -14 }, { 1.58, 1.16, 30, 8, e = "out" }, { 2.07, 1.12, 34, 12 }, { 2.24, 1.0, 4, -16, e = "in" }, { 2.74, 1.14, 24, 8, e = "out" }, { 3.26, 1.1, 32, 10 }, { 3.42, 1.0, 8, -10, e = "in" }, { 3.96, 1.12, 28, 10 }, { 4.12, 1.0, 6, -22, e = "in" }, { 4.6, 1.0, 8, -18 } })
	wings(burn, LOW, { { 0, 0.05, -8, -70 }, { 0.56, 0.05, -10, -74 }, { 0.8, 1.12, 12, 4, e = "out" }, { 1.0, 1.0, 8, 0 }, { 1.4, 0.8, 0, -12 }, { 1.6, 1.16, 16, 8, e = "out" }, { 2.07, 1.12, 18, 12 }, { 2.26, 1.0, 0, -14, e = "in" }, { 2.76, 1.14, 14, 8, e = "out" }, { 3.26, 1.1, 18, 10 }, { 3.44, 1.0, 4, -10, e = "in" }, { 3.96, 1.12, 16, 10 }, { 4.14, 1.0, 2, -20, e = "in" }, { 4.6, 1.0, 4, -16 } })
	s:clip("ultimate", { length = 4.6, hit = 2.2, hold = true, keys = burn, faces = { { 0, "blink" }, { 0.7, "open" }, { 1.46, "angry" } } })

	-- a blow makes it look down at the spot, no more
	s:clip("hurt", {
		length = 0.5,
		keys = {
			Hips = { { 0, 0, 0, 0, y = 1.3 }, { 0.07, 9, 8, 0, y = 1.4, z = 0.5, e = "out" }, { 0.5, 0, 0, 0, y = 1.3, e = "smooth" } },
			Chest = { { 0, 0, 0, 0 }, { 0.07, 10, 12, 0, e = "out" }, { 0.5, 0, 0, 0 } }, Neck = { { 0, 0, 0, 0 }, { 0.1, -22, -10, 6, e = "out" }, { 0.3, -18, -8, 4 }, { 0.5, 0, 0, 0 } },
		},
		faces = { { 0, "hurt" }, { 0.24, "angry" }, { 0.46, "open" } },
	})
	-- the fire goes out: down on one knee, wings over it like a burnt tent, and the crown falls piece by piece
	local down: { [string]: any } = {
		Hips = { { 0, 0, 0, 0, y = 1.3 }, { 0.25, 14, 0, 0, y = 1.9, z = 0.8, e = "out" }, { 0.8, -14, 0, 0, y = -2.5, e = "in" }, { 1.0, -10, 0, 0, y = -2.35 }, { 1.6, -16, 0, 0, y = -2.5, e = "smooth" } },
		Waist = { { 0, 0, 0, 0 }, { 0.25, 10, 0, 0 }, { 0.8, -16, 0, 0, e = "in" }, { 1.6, -22, 0, 0 } }, Chest = { { 0, 0, 0, 0 }, { 0.25, 14, 0, 0 }, { 0.8, -14, 0, 0, e = "in" }, { 1.6, -22, 0, 0 } }, Neck = { { 0, 0, 0, 0 }, { 0.25, 24, 0, 0 }, { 0.8, -10, 0, 0, e = "in" }, { 1.6, -36, 0, 8 } },
		LegL = { { 0, 6, 0, -5 }, { 0.8, 82, 0, -8, e = "in" }, { 1.6, 88, 0, -8 } }, LegLb = { { 0, -14, 0, 0 }, { 0.8, -72, 0, 0, e = "in" }, { 1.6, -74, 0, 0 } },
		LegR = { { 0, 16, 0, 5 }, { 0.8, 4, 0, 8, e = "in" }, { 1.6, 6, 0, 8 } }, LegRb = { { 0, -34, 0, 0 }, { 0.8, -82, 0, 0, e = "in" }, { 1.6, -80, 0, 0 } },
		ArmL = { { 0, 8, 0, -16 }, { 0.25, 30, 0, -70 }, { 0.8, 40, 0, -10, e = "in" }, { 1.6, 34, 0, -8 } }, ArmLb = { { 0, 22, 0, 6 }, { 0.8, 50, 0, 0 }, { 1.6, 40, 0, 0 } },
		ArmR = { { 0, 8, 0, 16 }, { 0.25, 30, 0, 70 }, { 0.8, 26, 0, 12, e = "in" }, { 1.6, 30, 0, 8 } }, ArmRb = { { 0, 22, 0, -6 }, { 0.8, 12, 0, 0 }, { 1.6, 18, 0, 0 } },
		Crown = { { 0, 0, 0, 0 }, { 0.6, 0, 40, 0, y = 0.4 }, { 1.2, 30, 70, 20, y = -1.6, z = -1.4, e = "in" }, { 1.6, 34, 74, 24, y = -1.7, z = -1.5 } },
	}
	wings(down, HIGH, { { 0, REST, 0, BACK }, { 0.25, 1.12, 20, 10, e = "out" }, { 0.9, 0.4, -34, -20, e = "in" }, { 1.6, 0.28, -40, -26 } })
	wings(down, LOW, { { 0, REST, 0, BACK }, { 0.25, 1.12, 12, 10, e = "out" }, { 0.9, 0.3, -20, -14, e = "in" }, { 1.6, 0.2, -24, -18 } })
	s:clip("fall", { length = 1.6, hold = true, keys = down, faces = { { 0, "hurt" }, { 0.9, "blink" } }, cues = { { 0.1, "growl" } } })
	-- when a fight is won: arms crossed, chin up, one slow beat of the wings
	local proud: { [string]: any } = {
		Hips = { { 0, 0, 0, 0, y = 1.5 } }, Chest = { { 0, 8, 0, 0 } }, Neck = { { 0, 6, 0, 0 }, { 1.2, 10, 10, 4, e = "smooth" }, { 2.4, 6, 0, 0, e = "smooth" }, { 3.6, 10, -10, -4, e = "smooth" }, { 4.8, 6, 0, 0, e = "smooth" } },
		Crown = { { 0, 0, 0, 0 }, { 4.8, 0, 360, 0, e = "lin" } },
	}
	both(proud, "Arm", "", { { 0, 52, 0, -12 } })
	both(proud, "Arm", "b", { { 0, 84, 0, -64 } })
	local slow = hang(2.4, 8)
	s:clip("happy", { length = 4.8, loop = true, waves = slow, keys = stand(proud, 1), faces = { { 0, "happy" }, { 2.4, "open" }, { 3.4, "happy" } } })

	-- ───── aura ─────
	local function alive(c: any): number
		local now = c.clip("fall")
		return if now then 1 - Ease.at(now, 0.8, 1.2) else 1
	end
	local ROCKS: Devil.Rocks = { n = 13, near = 6.5, far = 12, low = 0.8, high = 12, size = 1.35, dark = STONE, glow = EMBER, seed = 3 }
	local SLABS: Devil.Slabs = { dark = STONE, glow = EMBER, hot = CORE, seed = 5 }
	-- the furnace licks out of the chest, both fists burn, the broken crown burns
	s:aura(function(d, t, c)
		local live = alive(c)
		if live <= 0.02 then
			return
		end
		local chest: CFrame = c.bone("Chest")
		d:light((chest * CFrame.new(0, 1, -3)).Position, FLAME, 14, (1 + 0.25 * math.sin(t * 11)) * live * c.power)
		for i = 1, if d.low then 1 else 2 do
			local own = t * 1.15 + i / 2
			local x, k = own % 1, math.floor(own)
			local from = (chest * CFrame.new((Ease.rand(k + i * 3) - 0.5) * 0.3, 0.5 + 1.2 * Ease.rand(k * 2 + i), -1.35)).Position
			Blaze.tongue(d, from, chest.UpVector + chest.LookVector * 0.5, (1.0 + 0.6 * Ease.rand(k + i)) * live, x, t, i * 3.1, Blaze.hellTone, i % 2 == 0)
		end
		for side = -1, 1, 2 do
			local hand: CFrame = c.bone(if side < 0 then "HandL" else "HandR")
			Blaze.fire(d, (hand * CFrame.new(0, -0.8, 0)).Position, t + side, { wide = 1.3, high = 2.6, seed = 20 + side, on = live, tongues = if d.low then 2 else 4, smoke = 0.5, embers = 0.5, tone = Blaze.hellTone, body = 0.7, light = 0.3 })
		end
	end)
	-- the air goes dark behind it; rings of light run round it
	s:aura(function(d, t, c)
		local live = alive(c) * c.power
		local size = if c.big then 1.12 else 1
		local waist: Vector3 = c.bone("Waist").Position
		Devil.gloom(d, waist + Vector3.new(0, 1.5 * size, 0), 18 * size, 19 * size, GLOOM, 0.9 * live)
		local body = CFrame.new(waist)
		Devil.halo(d, body * CFrame.new(0, -0.4 * size, 0) * CFrame.Angles(0.08, 0, 0.17), 8.6 * size, -t * 1.5, 0.75 * size, RING, live)
		Devil.halo(d, body * CFrame.new(0, -3.2 * size, 0) * CFrame.Angles(-0.05, 0, -0.1), 6.8 * size, -t * 1.9 + 2.4, 0.65 * size, RING, live)
		if not d.low then
			Devil.halo(d, body * CFrame.new(0, -5.4 * size, 0) * CFrame.Angles(0.03, 0, 0.04), 10.2 * size, -t * 1.2 + 4.2, 0.65 * size, RING, live * 0.9)
		end
	end)
	-- the ground breaks open under it and glows from below
	s:aura(function(d, t, c)
		local live = alive(c)
		local ground = CFrame.new(c.root.Position) * CFrame.new(0, 0.06, 0)
		Devil.rocks(d, ground, t, ROCKS)
		Devil.slabs(d, ground, t, 7.6, live * c.power, SLABS)
		if live > 0.02 then
			local on = live * c.power
			Blaze.veins(d, ground.Position + Vector3.new(0, 0.03, 0), 10.5, 1.7, { bare = true, arms = 7, steps = 4, seed = 6, wide = 0.022, heat = (0.42 + 0.1 * math.sin(t * 1.3)) * live, alpha = c.power, t = t, tone = Blaze.hellTone })
			-- flames stand at its sides and behind it, never in front
			for i = 1, if d.low then 2 else (if bond >= 2 then 6 else 4) do
				local own = t * (0.9 + 0.2 * Ease.rand(i)) + i * 0.37
				local x, k = own % 1, math.floor(own)
				local turn = math.rad((if i % 2 == 0 then 1 else -1) * (62 + 100 * Ease.rand(k * 3 + i)))
				local out = c.root:VectorToWorldSpace(Vector3.new(math.sin(turn), 0, -math.cos(turn)))
				Blaze.tongue(d, ground.Position + out * (6.6 + 2.4 * Ease.rand(k + i * 5)), Vector3.yAxis, (2.4 + 1.8 * Ease.rand(k * 7 + i)) * on, x, t, i * 2.3, Blaze.hellTone, i % 2 == 0)
			end
			Devil.shafts(d, ground.Position, t, 7.2, 6.5, 9, SHAFT, 0.55 * on, 3)
			d:light(ground.Position + Vector3.new(0, 1.6, 0), EMBER, 26, (2.2 + 0.4 * math.sin(t * 7)) * on)
			d:emit("embers", ground * CFrame.new(0, 0.6, 0), Vector3.new(10, 0.6, 10), 1.1, 1.3 * live)
			d:emit("soot", ground * CFrame.new(0, 0.8, 0), Vector3.new(9, 0.6, 9), 1.1, 0.5 * live)
		end
	end)
	local _ = { Legs } :: { any }
end
