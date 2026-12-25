--!strict
-- Crimson Archfiend Drake, Legendary. It swallowed a sunset once, whole, and nobody has seen that evening since.
-- Half devil, half dragon: it stands upright in black plates with golden edges, and where its wings end the skin goes on as fire.
-- Its crown is alive. Nine horns lie back along its neck, black at the root, still glowing at the point; when it is angry they stand
-- up and spread, and fire stands between them.
-- Habit: it breathes in very slowly, and for that long every flame on it leans towards its mouth.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Devil = require(script.Parent.Parent.Devil)
local Grim = require(script.Parent.Shared.Grim)
local Tier = require(script.Parent.Shared.Tier)
local Ease, Legs, Blaze = Kit.Ease, Kit.Legs, Kit.Blaze
local cut, bar, block, lay = Devil.cut, Devil.bar, Devil.block, Devil.lay

local FLAME, HOT, DEEP = Color3.fromHex("FF7A2E"), Color3.fromHex("FFC27A"), Color3.fromHex("B3121C")
local UP = Vector3.new(0, 1, 0)
-- its own fire: crimson with a golden heart, darker than a torch
local TONE: any = {
	edge = { Color3.fromHex("9A0F18"), Color3.fromHex("5C0812"), Color3.fromHex("22060C"), Color3.fromHex("0E0508") },
	body = { Color3.fromHex("FFB04C"), Color3.fromHex("F0481C"), Color3.fromHex("A30E18"), Color3.fromHex("30040A") },
	heart = { Color3.fromHex("FFE9BC"), Color3.fromHex("FFB65A"), Color3.fromHex("F4541E") },
	glow = Color3.fromHex("FF5A26"),
	vein = { Color3.fromHex("3E060A"), Color3.fromHex("B3121C"), Color3.fromHex("FF7A2E"), Color3.fromHex("FFE0A8") },
}

local NECK = { { 0, 2.35, -0.55 }, { 0, 0.95, -0.42 }, { 0, 0.85, -0.62 } }
-- angle from upright, length, thickness: the middle horn and four on each side
local CROWN = { { 0, 3.7, 0.52 }, { 21, 3.3, 0.48 }, { 43, 2.75, 0.44 }, { 67, 2.05, 0.38 }, { 94, 1.4, 0.32 } }
local FINGERS = { { 34, 9.0 }, { 63, 10.8 }, { 92, 10.2 }, { 122, 8.6 }, { 152, 6.6 } }
local SCALLOP = 0.72

return function(s: Kit.Builder)
	s:palette({
		hide = "6C1520", dark = "350E16", belly = "4E1019", plate = "26161B", steel = "3C2329", edge = "C68F3B", claw = "B99C70",
		horn = "2B161B", iron = "8E2A1E", glow = "FF6E2C", hot = "FFC98A", skin = "4A0E18", web = "741622", void = "120709",
	})
	s:grain({ hide = "hide", dark = "hide", belly = "hide", plate = "metal", steel = "metal", edge = "metal", claw = "limestone", horn = "slate" })
	s.info.side = 0.6
	s.info.line = "FF6E2C"
	local neon: any = { mat = "neon", shadow = false, line = false }
	local neon2: any = { mat = "neon", shadow = false, line = false, d = 2 }
	local neon3: any = { mat = "neon", shadow = false, line = false, d = 3 }
	local flat: any = { shadow = false, line = false }
	local two: any = { d = 2 }

	local function list(p: Vector3): { number }
		return { p.X, p.Y, p.Z }
	end
	-- a limb from a to b: a block with its edges cut off, lying along the way between them
	local function limb(bone: string, a: Vector3, b: Vector3, wide: number, deep: number, color: string, d: number?)
		local way = b - a
		local rot = lay(list(way), { 0, 0, -1 })
		local long, mid = way.Magnitude * 1.08, list((a + b) / 2)
		s:box(bone, { wide, long, deep - 0.26 }, mid, color, { rot = rot, d = d })
		s:box(bone, { wide - 0.26, long - 0.08, deep }, mid, color, { rot = rot, d = math.max(d or 1, 2) })
	end
	-- a black plate with a golden edge along its lower side
	local function plate(bone: string, a: { number }, b: { number }, tip: { number }, thick: number, d: number?, color: string?)
		s:tri(bone, a, b, tip, thick, color or "plate", { d = d })
		local p, q, r = Vector3.new(a[1], a[2], a[3]), Vector3.new(b[1], b[2], b[3]), Vector3.new(tip[1], tip[2], tip[3])
		local out = (q - p):Cross(r - p).Unit
		local mid = (p + q + r) / 3
		out = if out:Dot(Vector3.new(mid.X, 0, mid.Z - 0.2)) < 0 then -out else out
		local lift = out * (thick * 0.5 + 0.03)
		local o: any = { shadow = false, line = false, d = d }
		bar(s, bone, list(p + lift), list(r + lift), 0.13, 0.08, "edge", o, list(out))
		bar(s, bone, list(q + lift), list(r + lift), 0.13, 0.08, "edge", o, list(out))
	end

	-- ───── legs that spring ─────
	s:bone("Hips", "Root", { 0, 5.0, 0.5 })
	block(s, "Hips", { 3.3, 1.7, 2.3 }, { 0, 0.1, 0 }, "dark", 0.16)
	s:box("Hips", { 3.5, 0.42, 2.5 }, { 0, 0.78, 0 }, "plate")
	s:box("Hips", { 3.56, 0.1, 2.56 }, { 0, 0.55, 0 }, "edge", flat)
	plate("Hips", { -0.72, 0.66, -1.24 }, { 0.72, 0.66, -1.24 }, { 0, -1.7, -1.5 }, 0.22)
	s:box("Hips", { 0.13, 0.82, 0.08 }, { 0, 0.02, -1.5 }, "glow", { mat = "neon", d = 2 })
	local legs = {} :: { [string]: any }
	s:mirror(function(side, L)
		local a, b = "Leg" .. L, "Leg" .. L .. "b"
		s:bone(a, "Hips", { side * 1.3, -0.1, 0 })
		local knee = Vector3.new(side * 0.4, -1.95, -0.95)
		limb(a, Vector3.new(side * 0.12, 0.35, 0.1), knee, 1.75, 2.0, "hide")
		plate(a, { side * 1.02, 0.5, -0.9 }, { side * 1.02, 0.4, 0.9 }, { side * 1.42, -2.0, -0.7 }, 0.24)
		s:bone(b, a, list(knee))
		local hock, foot = Vector3.new(0, -1.25, 1.35), Vector3.new(0, -2.75, 0.75)
		limb(b, Vector3.new(0, 0.1, -0.1), hock, 1.35, 1.5, "hide")
		limb(b, hock, foot, 0.95, 1.05, "dark")
		-- the knee: a plate and a spike
		s:tri(b, { side * -0.7, 0.35, -0.78 }, { side * 0.7, 0.35, -0.78 }, { 0, -1.0, -0.55 }, 0.26, "plate")
		cut(s, b, { -0.24, 0.1, -0.86 }, { 0.24, 0.1, -0.86 }, { 0, 1.25, -1.5 }, 0.36, "horn")
		cut(s, b, { -0.2, -1.2, 1.7 }, { 0.2, -1.2, 1.7 }, { 0, -0.5, 2.9 }, 0.4, "horn", two)
		bar(s, b, { side * 0.5, -1.4, 0.72 }, { side * 0.5, -2.6, 0.3 }, 0.14, 0.08, "glow", neon3, { side, 0, 0 })
		block(s, b, { 1.35, 0.5, 1.7 }, { 0, -2.78, 0.35 }, "plate", 0.14)
		for i = -1, 1 do
			cut(s, b, { i * 0.44 - 0.2, -2.68, -0.35 }, { i * 0.44 + 0.2, -2.68, -0.35 }, { i * 0.62, -2.95, -1.55 }, 0.42, "claw", if i == 0 then nil else two)
		end
		cut(s, b, { -0.17, -2.8, 1.1 }, { 0.17, -2.8, 1.1 }, { 0, -2.95, 1.95 }, 0.32, "claw", two)
		legs[a] = { low = b, foot = { 0, -2.95, 0.3 } }
	end)

	-- ───── a furnace in armour ─────
	s:bone("Waist", "Hips", { 0, 0.9, -0.15 })
	s:bone("Chest", "Waist", { 0, 1.4, -0.25 })
	s:soft("Waist", { 2.9, 1.9, 2.0 }, { 0, 0.55, 0 }, "belly", 0.12)
	s:soft("Chest", { 4.5, 2.9, 2.9 }, { 0, 1.25, 0 }, "hide", 0.16)
	-- bands down its front, fire in every gap
	for i = 0, 2 do
		local y = 1.25 - i * 0.62
		s:box("Waist", { 2.25 - 0.18 * i, 0.5, 0.3 }, { 0, y, -1.06 + 0.03 * i }, "plate", { rot = { -9, 0, 0 }, d = if i == 2 then 2 else 1 })
		s:box("Waist", { 1.7 - 0.2 * i, 0.09, 0.2 }, { 0, y - 0.31, -1.05 }, "glow", if i == 0 then neon else neon2)
	end
	s:box("Chest", { 1.5, 0.12, 0.2 }, { 0, 0.02, -1.42 }, "glow", neon)
	s:mirror(function(side)
		-- two great plates that meet over its heart and leave a crack for the light
		plate("Chest", { side * 0.34, 2.62, -1.34 }, { side * 2.25, 2.2, -1.22 }, { side * 0.24, 0.3, -1.76 }, 0.32)
		s:tri("Chest", { side * 0.4, 0.95, -1.6 }, { side * 2.12, 1.75, -1.34 }, { side * 1.5, 0.05, -1.42 }, 0.24, "steel")
		plate("Chest", { side * 1.6, 2.7, 1.3 }, { side * 0.2, 2.75, 1.42 }, { side * 0.75, 0.0, 1.62 }, 0.26, 2)
		Grim.thorn(s, "Chest", { side * 2.0, 0.6, -0.6 }, { side * 2.75, 0.0, 0.7 }, 0.5, "steel", two, 0.5, { side, 0, 0 })
	end)
	s:tri("Chest", { -0.3, 2.5, -1.3 }, { 0.3, 2.5, -1.3 }, { 0, 0.3, -1.72 }, 0.26, "glow", neon)
	s:tri("Chest", { -0.13, 2.3, -1.4 }, { 0.13, 2.3, -1.4 }, { 0, 0.9, -1.7 }, 0.26, "hot", neon2)
	-- plates that stand up along its back
	for i = 0, 2 do
		local bone, y = if i < 2 then "Chest" else "Waist", if i < 2 then 2.2 - 1.15 * i else 1.0
		Grim.blade(s, bone, { 0, y, 1.25 }, { 0, y + 1.25, 2.75 - 0.2 * i }, 1.05, 0.22, "plate", { d = if i == 1 then 2 else 1 }, { 1, 0, 0 })
	end

	-- ───── arms ─────
	s:mirror(function(side, L)
		local pad = "Pad" .. L
		s:bone(pad, "Chest", { side * 2.15, 2.3, 0 })
		s:box(pad, { 2.3, 1.15, 2.7 }, { side * 0.5, 0.2, 0 }, "plate", { rot = { 0, 0, side * -20 } })
		s:box(pad, { 2.44, 0.14, 2.84 }, { side * 0.36, -0.36, 0 }, "edge", { rot = { 0, 0, side * -20 }, shadow = false, line = false })
		s:box(pad, { 1.5, 0.8, 2.2 }, { side * 0.2, 0.85, 0 }, "steel", { rot = { 0, 0, side * -26 } })
		s:box(pad, { 1.6, 0.1, 2.3 }, { side * 0.06, 0.48, 0 }, "edge", { rot = { 0, 0, side * -26 }, shadow = false, line = false, d = 2 })
		for i, q in { { 0.9, -0.75, 2.5, 1.5, -1.1 }, { 0.75, 0.15, 2.9, 2.35, 0.5 }, { 0.55, 0.95, 2.2, 1.7, 2.0 } } do
			local from, to = Vector3.new(side * q[1], 0.55, q[2]), Vector3.new(side * q[3], q[4], q[5])
			local mid = from:Lerp(to, 0.55)
			limb(pad, from, mid, 0.62, 0.62, "horn", if i == 3 then 2 else 1)
			s:tri(pad, list(mid + Vector3.new(0, 0.24, 0.05)), list(mid - Vector3.new(0, 0.24, 0.05)), list(to), 0.4, "iron", { d = if i == 3 then 2 else 1 })
		end
		local a, b, h = "Arm" .. L, "Arm" .. L .. "b", "Hand" .. L
		s:bone(a, "Chest", { side * 2.35, 1.95, -0.1 })
		block(s, a, { 1.55, 2.5, 1.7 }, { side * 0.75, -0.95, 0 }, "hide", 0.12)
		s:bone(b, a, { side * 0.75, -2.15, 0 })
		block(s, b, { 1.65, 2.3, 1.85 }, { 0, -1.05, 0 }, "dark", 0.12)
		-- a guard on the forearm that runs out into a fin
		plate(b, { side * 0.9, 0.35, -0.75 }, { side * 0.9, 0.2, 0.85 }, { side * 1.1, -2.2, 0 }, 0.24)
		s:tri(b, { side * 0.75, -0.2, 0.5 }, { side * 0.75, -1.7, 0.7 }, { side * 1.55, 0.95, 1.9 }, 0.2, "steel", two)
		for i = 0, 1 do
			bar(s, b, { side * -0.5, -0.6 - 0.6 * i, -0.96 }, { side * 0.55, -0.95 - 0.6 * i, -0.96 }, 0.14, 0.08, "glow", if i == 0 then neon2 else neon3)
		end
		s:bone(h, b, { 0, -2.2, 0 })
		block(s, h, { 1.5, 0.9, 1.6 }, { 0, -0.34, 0 }, "plate", 0.1)
		for i = -1, 1 do
			cut(s, h, { i * 0.48 - 0.22, -0.65, -0.35 }, { i * 0.48 + 0.22, -0.65, -0.35 }, { i * 0.6, -1.95, -0.85 }, 0.36, "claw", if i == 0 then nil else two)
		end
		cut(s, h, { side * -0.72, -0.2, -0.7 }, { side * -0.72, -0.62, -0.4 }, { side * -0.9, -1.3, -1.15 }, 0.3, "claw", two)
		s:socket("Claw" .. L, h, { 0, -1.3, -0.5 })
		s:trail(h, { 0, -0.7, -0.4 }, { 0, -2.0, -0.85 }, "glow")
	end)

	-- ───── neck ─────
	do
		local thick = { 2.15, 1.85, 1.6 }
		for i, at in NECK do
			s:bone(`Neck{i}`, if i == 1 then "Chest" else `Neck{i - 1}`, at)
			local to = NECK[i + 1] or { 0, 0.45, -0.7 }
			local way = Vector3.new(0, to[2], to[3])
			local front = Vector3.new(0, to[3], -to[2]).Unit
			local name, w = `Neck{i}`, thick[i]
			local foot = if i == 1 then Vector3.new(0, -0.55, 0.1) else -way * 0.12
			limb(name, foot, way * 1.06, w, w * 0.95, if i == 2 then "dark" else "hide")
			-- throat: black bands, light between them
			local mid = way * 0.42 + front * w * 0.5
			local rot = lay(list(way), list(front))
			s:box(name, { w * 0.78, way.Magnitude * 0.62, 0.24 }, list(mid), "plate", { rot = rot })
			s:box(name, { w * 0.56, 0.1, 0.2 }, list(way * 0.92 + front * w * 0.5), "glow", { rot = rot, mat = "neon", shadow = false, line = false })
			-- fins down the back
			local back = way * 0.45 - front * w * 0.4
			Grim.blade(s, name, list(back), list(back - front * (1.35 - 0.2 * i) + way.Unit * 0.7), 0.95, 0.18, "plate", { d = if i == 2 then 2 else 1 }, { 1, 0, 0 })
			s:mirror(function(side)
				s:tri(name, { side * w * 0.52, way.Y * 0.95, way.Z * 0.95 - w * 0.2 }, { side * w * 0.5, way.Y * 0.95 + 0.1, way.Z * 0.95 + w * 0.42 }, { side * (w * 0.5 + 0.34), way.Y * 0.05 - 0.2, way.Z * 0.05 + 0.3 }, 0.18, "steel", { d = i })
			end)
		end
	end

	-- ───── the head ─────
	s:bone("Head", "Neck3", { 0, 0.45, -0.7 })
	s:bone("Jaw", "Head", { 0, -0.1, -0.2 })
	s:soft("Head", { 1.75, 1.3, 1.7 }, { 0, 0.4, 0.1 }, "hide", 0.12)
	s:soft("Head", { 1.2, 0.74, 2.0 }, { 0, 0.22, -1.45 }, "hide", 0.1, { rot = { -5, 0, 0 } })
	-- one black plate from brow to nose
	plate("Head", { -0.98, 1.1, -0.1 }, { 0.98, 1.1, -0.1 }, { 0, 0.5, -2.55 }, 0.34)
	Grim.thorn(s, "Head", { 0, 0.55, -2.1 }, { 0, 1.15, -2.75 }, 0.36, "horn", nil)
	s:mirror(function(side)
		-- brow and cheek: everything points back
		Grim.blade(s, "Head", { side * 0.72, 0.86, -1.1 }, { side * 1.35, 1.5, 0.95 }, 0.66, 0.26, "steel", nil, { side * 0.5, 1, 0 })
		s:tri("Head", { side * 0.84, 0.55, -0.7 }, { side * 0.86, -0.25, -0.4 }, { side * 1.75, -0.15, 1.35 }, 0.24, "plate")
		Grim.thorn(s, "Head", { side * 0.7, -0.15, -0.3 }, { side * 1.35, -0.85, 0.9 }, 0.36, "horn", two, 0.6, { side, 0, 0 })
		-- eyes: two slits you can see from any side
		s:box("Head", { 0.34, 0.36, 0.8 }, { side * 0.72, 0.54, -0.92 }, "void", { rot = { 0, side * -20, side * -16 }, shadow = false, line = false })
		local rot = { 6, side * -20, side * -16 }
		s:box("Head", { 0.36, 0.17, 0.62 }, { side * 0.75, 0.55, -0.95 }, "hot", { rot = rot, mat = "neon", face = "open|happy", shadow = false, line = false })
		s:box("Head", { 0.38, 0.24, 0.7 }, { side * 0.76, 0.56, -0.97 }, "hot", { rot = rot, mat = "neon", face = "angry", shadow = false, line = false })
		s:box("Head", { 0.36, 0.06, 0.6 }, { side * 0.75, 0.5, -0.95 }, "glow", { rot = rot, mat = "neon", face = "blink|hurt", shadow = false, line = false })
		s:box("Head", { 0.12, 0.12, 0.2 }, { side * 0.36, 0.42, -2.42 }, "glow", neon2)
		-- teeth
		cut(s, "Head", { side * 0.42, -0.06, -2.2 }, { side * 0.42, -0.06, -1.86 }, { side * 0.44, -0.78, -2.18 }, 0.2, "claw")
		for i = 0, 2 do
			cut(s, "Head", { side * 0.5, -0.08, -1.75 + 0.42 * i }, { side * 0.5, -0.08, -1.45 + 0.42 * i }, { side * 0.52, -0.46, -1.68 + 0.42 * i }, 0.15, "claw", { d = if i == 1 then 2 else 1 })
		end
	end)
	-- the lower jaw, and what burns behind it
	s:box("Jaw", { 1.05, 0.34, 2.15 }, { 0, -0.24, -0.98 }, "dark")
	s:box("Jaw", { 0.7, 0.1, 1.7 }, { 0, -0.05, -0.9 }, "glow", neon)
	s:tri("Jaw", { -0.5, -0.38, -1.2 }, { 0.5, -0.38, -1.2 }, { 0, -1.0, -2.1 }, 0.24, "plate")
	s:mirror(function(side)
		cut(s, "Jaw", { side * 0.4, -0.12, -2.0 }, { side * 0.4, -0.12, -1.7 }, { side * 0.42, 0.42, -2.02 }, 0.18, "claw")
		cut(s, "Jaw", { side * 0.44, -0.12, -1.25 }, { side * 0.44, -0.12, -0.98 }, { side * 0.46, 0.26, -1.2 }, 0.15, "claw", two)
		s:tri("Jaw", { side * 0.5, -0.1, -0.7 }, { side * 0.5, -0.4, -0.2 }, { side * 1.0, -0.75, 0.75 }, 0.2, "steel", two)
	end)

	-- ───── the crown: iron that has just come out of the fire ─────
	s:bone("CrownM", "Head", { 0, 0.9, 0.55 })
	s:mirror(function(side, L)
		s:bone("Crown" .. L, "Head", { side * 0.3, 0.72, 0.5 })
	end)
	local function prong(bone: string, side: number, row: { number }, home: Vector3, d: number)
		local a, long, w = math.rad(row[1]), row[2], row[3]
		local back = math.rad(27)
		local way = Vector3.new(side * math.sin(a), math.cos(a) * math.cos(back), math.cos(a) * math.sin(back) + 0.42 * math.sin(a)).Unit
		local bend = Vector3.new(0, 0.34, -0.2)
		local p = Vector3.new(side * math.sin(a) * 0.72, 0.62 + math.cos(a) * 0.4, 0.45) - home
		local q = p + way * long * 0.44
		local way2 = (way + bend * 0.6).Unit
		local r = q + way2 * long * 0.32
		local tip = r + (way + bend * 1.3).Unit * long * 0.34
		local r1, r2 = lay(list(way), { 0, 0, -1 }, 0), lay(list(way2), { 0, 0, -1 }, 0)
		s:box(bone, { w, long * 0.48, w * 0.9 }, list((p + q) / 2), "horn", { rot = r1, d = d })
		s:box(bone, { w * 0.76, long * 0.36, w * 0.7 }, list((q + r) / 2), "iron", { rot = r2, d = d })
		local x = way2:Cross(Vector3.zAxis).Unit * w * 0.3
		s:tri(bone, list(r - way2 * 0.05 + x), list(r - way2 * 0.05 - x), list(tip), w * 0.5, "glow", { mat = "neon", shadow = false, line = false, d = d })
		s:box(bone, { w * 1.24, w * 0.34, w * 1.14 }, list(p + way * long * 0.09), "edge", { rot = r1, d = math.max(2, d) })
		s:box(bone, { w * 0.92, 0.07, w * 0.86 }, list(q), "glow", { rot = r1, mat = "neon", shadow = false, line = false, d = 3 })
	end
	prong("CrownM", 1, CROWN[1], Vector3.new(0, 0.9, 0.55), 1)
	s:mirror(function(side, L)
		for i = 2, 5 do
			prong("Crown" .. L, side, CROWN[i], Vector3.new(side * 0.3, 0.72, 0.5), if i == 5 then 2 else 1)
		end
	end)
	s:socket("Crown", "CrownM", { 0, 1.6, 0.6 })

	-- ───── wings ─────
	local both = {} :: { Grim.Wings }
	s:mirror(function(side, L)
		local wing = Grim.wing(s, "Chest", side, L, {
			root = { 1.15, 1.95, 1.25 }, sweep = 20, tilt = 6, thick = 0.62, bone = "dark", quill = "plate", skin = "skin", web = "web", scallop = SCALLOP,
			arm = { 46, 4.3 }, fore = { 18, 5.6 }, fingers = FINGERS, shut = { 126, 6, 196, 190, 184, 178, 172 }, hem = { 0.5, -3.4, 0.9 },
		})
		both[if side < 0 then 1 else 2] = wing
		local wrist = Vector3.new(side * math.sin(math.rad(18)), math.cos(math.rad(18)), 0) * 5.6
		s:box(wing.fore, { 1.15, 1.15, 0.95 }, { wrist.X, wrist.Y, 0 }, "plate", { rot = { 0, 0, side * 27 } })
		cut(s, wing.fore, { wrist.X - 0.3, wrist.Y - 0.2, -0.1 }, { wrist.X + 0.3, wrist.Y - 0.2, -0.1 }, { wrist.X - side * 0.35, wrist.Y + 1.7, -0.9 }, 0.5, "horn")
		cut(s, wing.fore, { wrist.X - 0.1, wrist.Y + 0.7, -0.42 }, { wrist.X + 0.1, wrist.Y + 0.7, -0.42 }, { wrist.X - side * 0.36, wrist.Y + 1.75, -0.94 }, 0.52, "glow", neon2)
		-- the skin glows where it is about to burn: a line along its end, a band before it, and veins
		local function dir(angle: number): Vector3
			return Vector3.new(side * math.sin(math.rad(angle)), math.cos(math.rad(angle)), 0)
		end
		for i, f in FINGERS do
			local nextOne = FINGERS[i + 1]
			if not nextOne then
				continue
			end
			local name = wing.fingers[i]
			local tip, other = dir(f[1]) * f[2] * 0.97, dir(nextOne[1]) * nextOne[2] * 0.97
			local mid = dir((f[1] + nextOne[1]) / 2) * (f[2] + nextOne[2]) / 2 * SCALLOP
			local z = Vector3.new(0, 0, 0.05)
			bar(s, name, list(tip + z), list(mid + z), 0.2, 0.13, "glow", neon)
			bar(s, name, list(mid + z), list(other + z), 0.2, 0.13, "glow", neon)
			s:tri(name, list(tip + z), list(mid + z), list(mid * 0.72 + tip * 0.06 + z), 0.09, "iron", { d = 2, shadow = false, line = false })
			s:tri(name, list(mid + z), list(other + z), list(mid * 0.72 + other * 0.06 + z), 0.09, "iron", { d = 2, shadow = false, line = false })
			bar(s, name, list(mid * 0.98 + z), list(mid * 0.42 + z), 0.09, 0.12, "glow", neon3)
		end
	end)

	-- ───── a tail with a burning blade ─────
	local tail = s:chain("Tail", "Hips", 7, { 0, 0.15, 1.05 }, { 0, -0.3, 1.32 })
	for i, name in tail do
		local th = 1.62 - 0.17 * i
		limb(name, Vector3.new(0, 0.06, -0.2), Vector3.new(0, -0.3, 1.32), th, th * 0.92, if i % 2 == 0 then "dark" else "hide")
		if i < 7 then
			Grim.blade(s, name, { 0, th * 0.4, 0.2 }, { 0, th * 0.42 + 0.85 - 0.06 * i, 1.35 }, 0.62, 0.16, "plate", { d = if i % 2 == 1 then 1 else 2 }, { 1, 0, 0 })
		end
	end
	local last = tail[7]
	s:mirror(function(side)
		s:tri(last, { 0, -0.2, 0.9 }, { side * 1.35, -0.32, 1.9 }, { 0, -0.75, 4.3 }, 0.24, "plate")
		bar(s, last, { side * 1.35, -0.32, 1.9 }, { 0, -0.75, 4.35 }, 0.16, 0.12, "glow", neon)
		s:tri(last, { side * 1.3, -0.32, 1.85 }, { side * 0.2, -0.2, 1.2 }, { side * 1.75, -0.1, 0.75 }, 0.2, "steel", two)
	end)
	s:socket("Blade", last, { 0, -0.6, 3.4 })
	s:trail(last, { 0, -0.3, 1.4 }, { 0, -0.75, 4.3 }, "glow")

	s:socket("Mouth", "Head", { 0, -0.15, -2.3 })
	s:socket("Heart", "Chest", { 0, 1.2, -1.7 })

	-- ───── how it moves ─────
	type Keys = { [string]: any }
	-- the neck draws back like a spring (more) or strikes (less), the head stays level by itself: { time, bend, look, e = }
	local function neck(keys: Keys, rows: { any }): Keys
		for i, share in { 0.66, 0.44, -0.3 } do
			local out = {}
			for j, k in rows do
				out[j] = { k[1] + 0.014 * (i - 1), k[2] * share, (k[3] or 0) * 0.33, 0, e = k.e }
			end
			keys[`Neck{i}`] = out
		end
		return keys
	end
	-- the crown: { time, open 0 to 1, e = }. The horns follow each other from the middle outwards
	local function crown(keys: Keys, rows: { any }): Keys
		local m, l, r = {}, {}, {}
		for j, k in rows do
			local late = if j > 1 and j < #rows then 0.05 else 0
			m[j] = { k[1], -29 * k[2], 0, 0, e = k.e }
			l[j] = { k[1] + late, -27 * k[2], 0, 12 * k[2], e = k.e }
			r[j] = { k[1] + late, -27 * k[2], 0, -12 * k[2], e = k.e }
		end
		keys.CrownM, keys.CrownL, keys.CrownR = m, l, r
		return keys
	end
	-- one arm: { time, forward, outward, bend, turn, e = }
	local function arm(keys: Keys, side: number, rows: { any }): Keys
		local a, b = {}, {}
		for j, k in rows do
			a[j] = { k[1], k[2], side * -(k[5] or 0), side * k[3], e = k.e }
			b[j] = { k[1] + (if j > 1 and j < #rows then 0.02 else 0), k[4], 0, 0, e = k.e }
		end
		local L = if side < 0 then "L" else "R"
		keys["Arm" .. L], keys["Arm" .. L .. "b"] = a, b
		return keys
	end
	local function arms(keys: Keys, rows: { any }): Keys
		return arm(arm(keys, -1, rows), 1, rows)
	end
	local function wings(keys: Keys, rows: { any }): Keys
		return Grim.wings(keys, both, rows)
	end
	local function swish(waves: { any }, much: number, period: number): { any }
		for i = 1, 7 do
			table.insert(waves, { `Tail{i}`, "ry", much * (0.5 + 0.12 * i), period, -0.1 * i })
			table.insert(waves, { `Tail{i}`, "rx", much * 0.3, period * 0.5, -0.08 * i })
		end
		return waves
	end
	local function clip(name: string, def: { [string]: any }, feet: { [string]: { any } }?)
		s:clip(name, Legs.plant(s, legs, def, feet))
	end
	local HANG: { any } = { 0, 6, 14, 26, 8 } -- how an arm hangs when it does nothing
	local function hang(t: number, e: string?): any
		return { t, HANG[2], HANG[3], HANG[4], HANG[5], e = e }
	end
	local REST = { 0.42, 10, 34 } -- the wings: open, lift, back
	local function rest(t: number, e: string?): any
		return { t, REST[1], REST[2], REST[3], e = e }
	end

	-- it waits. A slow breath in, all fire leans to its mouth; then the crown opens and it lets the breath go
	local L = 7.2
	clip("idle", {
		length = L, loop = true, faces = { { 0, "open" }, { 1.5, "blink" }, { 1.64, "open" }, { 4.9, "angry" }, { 6.2, "open" } },
		waves = swish({ { "Hips", "y", 0.07, 3.6 }, { "Chest", "rx", 1.6, 3.6, 0.1 }, { "WingL", "rz", -2.2, 3.6, 0.15 }, { "WingR", "rz", 2.2, 3.6, 0.15 }, { "HandL", "rx", 5, 3.6, 0.3 }, { "HandR", "rx", 5, 3.6, 0.2 } }, 5, 7.2),
		keys = crown(wings(arms(neck({
			Hips = { { 0, 0, 0, 0, y = -0.15 }, { 1.4, 0, 4, 1.5, x = -0.2, y = -0.2 }, { 3.0, 0, -4, -1.5, x = 0.2, y = -0.2 }, { 4.6, 0, 0, 0, y = 0.05 }, { 5.1, -2, 0, 0, y = -0.3, e = "out" }, { L, 0, 0, 0, y = -0.15 } },
			Waist = { { 0, -5, 0, 0 }, { 4.6, 5, 0, 0 }, { 5.1, -10, 0, 0, e = "out" }, { 6.2, -8, 0, 0 }, { L, -5, 0, 0 } },
			Chest = { { 0, -3, 0, 0 }, { 3.6, -3, 0, 0 }, { 4.6, 7, 0, 0 }, { 5.1, -6, 0, 0, e = "out" }, { L, -3, 0, 0 } },
			Head = { { 0, 4, 0, 0 }, { 1.0, 2, 14, -4 }, { 1.9, 2, 16, -4 }, { 2.6, 2, -16, 4 }, { 3.6, 2, -14, 4 }, { 4.5, -12, 0, 0 }, { 5.08, 14, 0, 0, e = "out" }, { 6.0, 12, 0, 0 }, { L, 4, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 3.6, 0, 0, 0 }, { 4.5, -7, 0, 0 }, { 5.05, -38, 0, 0, e = "out" }, { 5.9, -30, 0, 0 }, { 6.4, 0, 0, 0 }, { L, 0, 0, 0 } },
			-- the tail lies round to one side, never between the legs
			Tail1 = { { 0, -8, 30, 0 } }, Tail2 = { { 0, -4, 20, 0 } }, Tail3 = { { 0, 2, 14, 0 } }, Tail4 = { { 0, 4, 12, 0 } }, Tail5 = { { 0, 4, 10, 0 } }, Tail6 = { { 0, 4, 8, 0 } },
		}, { { 0, 0, 0 }, { 1.0, -4, 34 }, { 1.9, -4, 38 }, { 2.6, -2, -36 }, { 3.6, -2, -34 }, { 4.6, 26, 0 }, { 5.1, -16, 0, e = "out" }, { 6.0, -12, 0 }, { L, 0, 0 } }),
			{ hang(0), hang(3.6), { 4.6, -8, 20, 40, 4 }, { 5.1, 14, 34, 52, 16, e = "out" }, { 6.0, 12, 30, 48, 14 }, hang(L) }),
			{ rest(0), rest(3.6), { 4.6, 0.34, 2, 44 }, { 5.12, 0.78, 26, 20, e = "out" }, { 6.0, 0.72, 22, 24 }, rest(L) }),
			{ { 0, 0 }, { 3.8, 0 }, { 4.6, 0.12 }, { 5.08, 1, e = "back" }, { 6.0, 0.94 }, { 6.8, 0 }, { L, 0 } }),
		cues = { { 5.0, "growl" } },
	})

	-- heavy, on two legs, the shoulders roll, the head does not move
	local W = 1.16
	clip("walk", {
		length = W, loop = true, faces = { { 0, "open" } },
		waves = swish({
			{ "Hips", "y", 0.16, W / 2, 0.2 }, { "Hips", "rz", 3.4, W, 0.2 }, { "Hips", "ry", 6, W }, { "Chest", "ry", -9, W, 0.02 }, { "Chest", "rz", -3, W, 0.25 }, { "Neck2", "ry", 4, W, 0.02 }, { "Head", "rx", 2, W / 2, 0.3 },
			{ "ArmL", "rx", 17, W, 0.5 }, { "ArmR", "rx", 17, W, 0 }, { "WingL", "rz", -4, W / 2, 0.1 }, { "WingR", "rz", 4, W / 2, 0.1 },
		}, 7, W * 2),
		keys = crown(wings(arms(neck({ Hips = { { 0, -4, 0, 0, y = -0.3 } }, Waist = { { 0, -9, 0, 0 } }, Head = { { 0, 6, 0, 0 } }, Tail1 = { { 0, -20, 0, 0 } }, Tail2 = { { 0, -10, 0, 0 } }, Tail4 = { { 0, 9, 0, 0 } }, Tail5 = { { 0, 9, 0, 0 } } }, { { 0, -8, 0 } }), { hang(0) }), { { 0, 0.36, 8, 40 } }), { { 0, 0.15 } }),
		cues = { { 0.02, "stomp" }, { W / 2, "stomp" } },
	}, { LegL = Legs.pace(W, 0, 1.7, 0.9, 0.58), LegR = Legs.pace(W, 0.5, 1.7, 0.9, 0.58) })

	-- it does not run either. It leans on its wings and the ground stays behind
	local R = 0.98
	local TUCK: { [string]: { any } } = { LegL = { { 0, -0.1, 1.5, 3.2, free = 1 } }, LegR = { { 0, 0.1, 1.2, 3.5, free = 1 } } }
	clip("run", {
		length = R, loop = true, faces = { { 0, "angry" } }, cues = { { 0.1, "flap" } },
		waves = Grim.flap(swish({ { "Hips", "y", 0.55, R, 0.22 }, { "Hips", "rx", 3, R, 0.1 } }, 5, R * 2), both, 38, R),
		keys = crown(wings(arms(neck({
			Hips = { { 0, -46, 0, 0, y = 2.4 } }, Waist = { { 0, -6, 0, 0 } }, Head = { { 0, 12, 0, 0 } }, Tail1 = { { 0, 26, 0, 0 } }, Tail2 = { { 0, 10, 0, 0 } },
		}, { { 0, 44, 0 } }), { { 0, -36, 16, 44, 10 } }), { { 0, 1, 10, 4 } }), { { 0, 0 } }),
	}, TUCK)

	-- Crimson Breath: the neck goes back, the chest fills, the crown opens. Then the evening comes out of its mouth
	clip("attack", {
		length = 1.2, hit = 0.5, fade = 0.05, faces = { { 0, "angry" } }, cues = { { 0.14, "growl" }, { 0.5, "breath" } }, waves = { { "Jaw", "rx", 1.6, 0.09 } },
		keys = crown(wings(arms(neck({
			Hips = { { 0, 0, 0, 0, y = -0.15 }, { 0.3, 3, 0, 0, y = 0.15, z = 0.8, e = "out" }, { 0.38, 4, 0, 0, y = 0.15, z = 0.85 }, { 0.5, -7, 0, 0, y = -0.8, z = -0.9, e = "in" }, { 0.86, -5, 0, 0, y = -0.6, z = -0.7 }, { 1.2, 0, 0, 0, y = -0.15 } },
			Waist = { { 0, -5, 0, 0 }, { 0.32, 14, 0, 0, e = "out" }, { 0.5, -20, 0, 0, e = "in" }, { 0.88, -16, 0, 0 }, { 1.2, -5, 0, 0 } },
			Chest = { { 0, -3, 0, 0 }, { 0.34, 14, 0, 0, e = "out" }, { 0.5, -10, 0, 0, e = "in" }, { 1.2, -3, 0, 0 } },
			Head = { { 0, 4, 0, 0 }, { 0.32, -58, 0, 0, e = "out" }, { 0.5, 58, 0, 0, e = "in" }, { 0.9, 50, 0, 0 }, { 1.2, 4, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.38, -5, 0, 0 }, { 0.5, -46, 0, 0, e = "out" }, { 0.9, -42, 0, 0 }, { 1.05, -2, 0, 0, e = "in" }, { 1.2, 0, 0, 0 } },
		}, { { 0, 0, 0 }, { 0.32, 56, 0, e = "out" }, { 0.4, 58, 0 }, { 0.5, -62, 0, e = "in" }, { 0.9, -52, 0 }, { 1.2, 0, 0 } }),
			{ hang(0), { 0.32, -34, 34, 62, 10, e = "out" }, { 0.5, 10, 46, 30, 20, e = "in" }, { 0.9, 8, 40, 34, 18 }, hang(1.2) }),
			{ rest(0), { 0.32, 0.96, 34, 20, e = "out" }, { 0.5, 0.9, 0, 6, e = "in" }, { 0.9, 0.84, 4, 12 }, rest(1.2) }),
			{ { 0, 0 }, { 0.16, 0.1 }, { 0.4, 1, e = "back" }, { 0.9, 0.9 }, { 1.2, 0 } }),
	}, { LegR = { { 0, 0, 0, 0 }, { 0.1, 0, 0, 0 }, { 0.3, 0, 0.9, -0.2, free = 1 }, { 0.48, 0, 0, -1.5, free = 0, e = "in" }, { 0.9, 0, 0, -1.5 }, { 1.05, 0, 0.5, -0.7 }, { 1.18, 0, 0, 0 } } })

	-- Shed Flame: it claps its wings together in front, and the fire flies on without them
	clip("special", {
		length = 2.1, hit = 0.92, fade = 0.06, faces = { { 0, "angry" } }, cues = { { 0.2, "roar" }, { 0.56, "flap" }, { 1.6, "stomp" } }, waves = { { "Jaw", "rx", 1.8, 0.11 } },
		keys = crown(wings(arms(neck({
			Hips = { { 0, 0, 0, 0, y = -0.15 }, { 0.14, 0, 0, 0, y = -0.9, e = "out" }, { 0.4, 4, 0, 0, y = 0.35, z = 0.6, e = "out" }, { 0.5, 5, 0, 0, y = 0.4, z = 0.65 }, { 0.64, -8, 0, 0, y = -1.1, z = -0.5, e = "in" }, { 1.35, -6, 0, 0, y = -0.9, z = -0.4 }, { 2.1, 0, 0, 0, y = -0.15 } },
			Waist = { { 0, -5, 0, 0 }, { 0.14, -12, 0, 0 }, { 0.42, 18, 0, 0, e = "out" }, { 0.64, -26, 0, 0, e = "in" }, { 1.35, -22, 0, 0 }, { 2.1, -5, 0, 0 } },
			Chest = { { 0, -3, 0, 0 }, { 0.42, 16, 0, 0, e = "out" }, { 0.64, -14, 0, 0, e = "in" }, { 1.35, -10, 0, 0 }, { 2.1, -3, 0, 0 } },
			Head = { { 0, 4, 0, 0 }, { 0.38, -40, 0, 0, e = "out" }, { 0.64, 46, 0, 0, e = "in" }, { 1.35, 40, 0, 0 }, { 2.1, 4, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.2, -4, 0, 0 }, { 0.36, -42, 0, 0, e = "out" }, { 0.56, -30, 0, 0 }, { 0.7, -10, 0, 0 }, { 1.4, -12, 0, 0 }, { 2.1, 0, 0, 0 } },
		}, { { 0, 0, 0 }, { 0.14, -18, 0 }, { 0.41, 34, 0, e = "out" }, { 0.64, -30, 0, e = "in" }, { 1.35, -26, 0 }, { 2.1, 0, 0 } }),
			{ hang(0), { 0.14, 14, 10, 40, 10 }, { 0.41, -40, 48, 50, 0, e = "out" }, { 0.64, 34, 30, 40, 30, e = "in" }, { 1.35, 28, 28, 42, 28 }, hang(2.1) }),
			{ rest(0), { 0.14, 0.3, -6, 46 }, { 0.4, 1.08, 40, 34, e = "out" }, { 0.52, 1.08, 42, 38 }, { 0.64, 0.9, -16, -66, e = "in" }, { 0.84, 0.86, -18, -62 }, { 1.4, 0.82, -8, -30 }, rest(2.1) }),
			{ { 0, 0 }, { 0.2, 0.1 }, { 0.38, 1, e = "back" }, { 1.4, 0.8 }, { 2.1, 0 } }),
	})

	-- The Red Sky: it calls, goes up through the clouds and shuts its wings round itself. It comes down crown first
	clip("ultimate", {
		length = 3.7, hit = 2.0, fade = 0.05, faces = { { 0, "angry" } }, cues = { { 0.36, "roar" }, { 0.8, "flap" }, { 1.05, "flap" }, { 2.5, "roar" }, { 3.1, "stomp" } },
		waves = swish({ { "Jaw", "rx", 1.4, 0.1 } }, 4, 2.1),
		keys = crown(wings(arms(neck({
			Hips = {
				{ 0, 0, 0, 0, y = -1.0 }, { 0.16, 0, 0, 0, y = -1.2 }, { 0.42, 3, 0, 0, y = 0.2, e = "out" }, { 0.64, 3, 0, 0, y = 0.2 }, { 0.76, -6, 0, 0, y = -1.7 }, { 0.96, -4, 0, 0, y = 1.6, e = "out" }, { 1.26, -14, 0, 0, y = 1.0 },
				{ 1.98, -18, 0, 0, y = 0.4 }, { 2.3, -18, 0, 0, y = -1.0 }, { 2.52, 5, 0, 0, y = 0.3, e = "out" }, { 2.74, 3, 0, 0, y = 0.1 }, { 2.94, -10, 0, 0, y = -1.9 }, { 3.02, -10, 0, 0, y = -1.95 }, { 3.14, 6, 0, 0, y = 0.3, e = "out" }, { 3.7, 0, 0, 0, y = -0.1 },
			},
			Waist = { { 0, -20, 0, 0 }, { 0.42, 16, 0, 0, e = "out" }, { 0.64, 16, 0, 0 }, { 0.76, -20, 0, 0 }, { 0.96, 8, 0, 0, e = "out" }, { 1.26, -26, 0, 0 }, { 2.3, -28, 0, 0 }, { 2.52, 14, 0, 0, e = "out" }, { 2.74, 10, 0, 0 }, { 2.96, -28, 0, 0 }, { 3.14, 14, 0, 0, e = "out" }, { 3.7, 0, 0, 0 } },
			Chest = { { 0, -10, 0, 0 }, { 0.42, 14, 0, 0, e = "out" }, { 0.76, -8, 0, 0 }, { 0.96, 8, 0, 0 }, { 1.26, -18, 0, 0 }, { 2.3, -20, 0, 0 }, { 2.52, 16, 0, 0, e = "out" }, { 2.96, -18, 0, 0 }, { 3.14, 14, 0, 0, e = "out" }, { 3.7, 0, 0, 0 } },
			Head = { { 0, 24, 0, 0 }, { 0.42, -36, 0, 0, e = "out" }, { 0.62, -34, 0, 0 }, { 0.8, 20, 0, 0 }, { 0.96, 0, 0, 0 }, { 1.26, -8, 0, 0 }, { 2.3, -8, 0, 0 }, { 2.52, -36, 0, 0, e = "out" }, { 2.76, -30, 0, 0 }, { 2.96, 50, 0, 0 }, { 3.14, -42, 0, 0, e = "out" }, { 3.5, -34, 0, 0 }, { 3.7, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.24, -4, 0, 0 }, { 0.42, -48, 0, 0, e = "out" }, { 0.66, -40, 0, 0 }, { 0.8, -8, 0, 0 }, { 2.3, 0, 0, 0 }, { 2.5, -48, 0, 0, e = "out" }, { 2.76, -40, 0, 0 }, { 2.94, -12, 0, 0 }, { 3.12, -46, 0, 0, e = "out" }, { 3.45, -34, 0, 0 }, { 3.7, -6, 0, 0 } },
			Tail1 = { { 0, 0, 0, 0 }, { 0.76, 10, 0, 0 }, { 0.96, -18, 0, 0 }, { 1.26, -40, 0, 0 }, { 2.3, -40, 0, 0 }, { 2.52, 10, 0, 0, e = "out" }, { 3.7, 0, 0, 0 } }, Tail2 = { { 0, 0, 0, 0 }, { 0.96, -10, 0, 0 }, { 1.26, -34, 0, 0 }, { 2.3, -34, 0, 0 }, { 2.52, 4, 0, 0, e = "out" }, { 3.7, 0, 0, 0 } },
			Tail3 = { { 0, 0, 0, 0 }, { 0.96, 0, 0, 0 }, { 1.26, -34, 0, 0 }, { 2.3, -34, 0, 0 }, { 2.52, 0, 0, 0, e = "out" }, { 3.7, 0, 0, 0 } },
		}, { { 0, -26, 0 }, { 0.42, 46, 0, e = "out" }, { 0.64, 44, 0 }, { 0.78, -12, 0 }, { 0.96, 14, 0 }, { 1.26, -44, 0 }, { 2.3, -46, 0 }, { 2.52, 34, 0, e = "out" }, { 2.76, 28, 0 }, { 2.96, -30, 0 }, { 3.14, 40, 0, e = "out" }, { 3.7, 6, 0 } }),
			{ { 0, 24, 8, 60, 20 }, { 0.42, -26, 58, 44, 0, e = "out" }, { 0.66, -24, 56, 46, 0 }, { 0.78, 10, 20, 50, 10 }, { 0.98, -30, 40, 40, 0 }, { 1.26, 70, -4, 96, 40 }, { 2.3, 72, -4, 98, 40 }, { 2.52, -20, 76, 30, 0, e = "out" }, { 2.74, -16, 70, 34, 0 }, { 2.96, 50, 22, 10, 20 }, { 3.02, 52, 22, 8, 20 }, { 3.14, 118, 34, 62, 10, e = "out" }, { 3.45, 112, 34, 66, 10 }, { 3.7, 20, 20, 40, 8 } }),
			{ { 0, 0.16, -8, 44 }, { 0.42, 1.06, 30, 6, e = "out" }, { 0.64, 1.06, 34, 10 }, { 0.8, 1.04, 48, 14 }, { 0.98, 1, -36, -6, e = "in" }, { 1.24, 0.5, -10, -84 }, { 2.3, 0.44, -14, -92 }, { 2.52, 1.08, 18, 16, e = "out" }, { 2.74, 1.06, 24, 18 }, { 2.98, 0.94, -10, 30 }, { 3.14, 1.08, 40, 8, e = "out" }, { 3.45, 1.04, 36, 10 }, { 3.7, 0.7, 20, 24 } }),
			{ { 0, 0 }, { 0.26, 0.05 }, { 0.44, 1, e = "back" }, { 0.8, 1 }, { 1.26, 0.7 }, { 2.3, 0.7 }, { 2.5, 1.12, e = "back" }, { 3.4, 1.08 }, { 3.7, 0.5 } }),
	}, {
		LegL = { { 0, 0, 0, 0 }, { 0.84, 0, 0, 0 }, { 0.98, 0, 1.6, 1.2, free = 1 }, { 1.26, 0, 3.0, 0.2, free = 1 }, { 2.3, 0, 2.6, 0, free = 1 }, { 2.46, -0.7, 0, 0.1, free = 0, e = "in" }, { 3.7, -0.7, 0, 0.1 } },
		LegR = { { 0, 0, 0, 0 }, { 0.84, 0, 0, 0 }, { 0.98, 0, 1.2, 1.6, free = 1 }, { 1.26, 0, 2.8, 0.4, free = 1 }, { 2.3, 0, 2.4, 0.2, free = 1 }, { 2.46, 0.7, 0, -0.5, free = 0, e = "in" }, { 3.7, 0.7, 0, -0.5 } },
	})

	clip("hurt", {
		length = 0.6, fade = 0.04, faces = { { 0, "hurt" } },
		keys = crown(wings(arms(neck({
			Hips = { { 0, 0, 0, 0, y = -0.15 }, { 0.09, 5, 8, 4, y = -0.5, z = 0.6, e = "out" }, { 0.6, 0, 0, 0, y = -0.15 } }, Chest = { { 0, -3, 0, 0 }, { 0.09, 16, 14, 6, e = "out" }, { 0.6, -3, 0, 0 } },
			Head = { { 0, 4, 0, 0 }, { 0.1, -14, -24, 12, e = "out" }, { 0.6, 4, 0, 0 } }, Jaw = { { 0, 0, 0, 0 }, { 0.1, -34, 0, 0, e = "out" }, { 0.6, 0, 0, 0 } },
		}, { { 0, 0, 0 }, { 0.1, 30, -20, e = "out" }, { 0.6, 0, 0 } }), { hang(0), { 0.1, -20, 40, 50, 0, e = "out" }, hang(0.6) }), { rest(0), { 0.1, 0.7, 22, 20, e = "out" }, rest(0.6) }), { { 0, 0 }, { 0.1, 0.4 }, { 0.6, 0 } }),
	})

	-- the fire goes out first. Then the knees, then the crown
	clip("fall", {
		length = 2.0, hold = true, fade = 0.06, faces = { { 0, "hurt" }, { 1.5, "blink" } }, cues = { { 0.62, "stomp" }, { 1.36, "stomp" } },
		keys = crown(wings(arms(neck({
			Hips = { { 0, 0, 0, 0, y = -0.15 }, { 0.2, 8, 0, 0, y = 0.1, z = 0.5, e = "out" }, { 0.62, -8, 0, 0, y = -2.5, e = "in" }, { 1.0, -10, 0, 4, y = -2.4 }, { 1.36, -34, 0, 10, y = -3.0, z = -0.4, e = "in" }, { 2.0, -34, 0, 11, y = -3.05, z = -0.4 } },
			Waist = { { 0, -5, 0, 0 }, { 0.2, 12, 0, 0, e = "out" }, { 0.66, -18, 0, 0, e = "in" }, { 1.36, -34, 0, 0, e = "in" }, { 2.0, -35, 0, 0 } }, Chest = { { 0, -3, 0, 0 }, { 0.2, 14, 0, 0, e = "out" }, { 0.7, -10, 0, 0 }, { 2.0, -12, 0, 0 } },
			Head = { { 0, 4, 0, 0 }, { 0.22, -24, 0, 0, e = "out" }, { 0.8, 16, 0, 0 }, { 1.4, 56, 0, 18, e = "in" }, { 2.0, 56, 0, 20 } }, Jaw = { { 0, 0, 0, 0 }, { 0.22, -44, 0, 0, e = "out" }, { 0.9, -18, 0, 0 }, { 2.0, -8, 0, 0 } },
		}, { { 0, 0, 0 }, { 0.22, 40, 0, e = "out" }, { 0.8, -10, 10 }, { 1.38, -54, 20, e = "in" }, { 2.0, -56, 20 } }),
			{ hang(0), { 0.2, -30, 50, 40, 0, e = "out" }, { 0.62, 40, 18, 30, 10, e = "in" }, { 1.0, 46, 18, 26, 10 }, { 1.36, 70, 40, 60, 0, e = "in" }, { 2.0, 72, 42, 60, 0 } }),
			{ rest(0), { 0.22, 1, 38, 10, e = "out" }, { 0.66, 0.7, -10, 24, e = "in" }, { 1.38, 0.82, -34, 40, e = "in" }, { 2.0, 0.8, -36, 42 } }),
			{ { 0, 0 }, { 0.22, 1 }, { 0.7, 0.4 }, { 1.4, -0.2 }, { 2.0, -0.2 } }),
	}, { LegL = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0 }, { 0.6, -0.4, 0, 1.0 }, { 2.0, -0.4, 0, 1.1 } }, LegR = { { 0, 0, 0, 0 }, { 0.6, 0.3, 0, -0.5 }, { 2.0, 0.3, 0, -0.5 } } })

	-- it has won: everything it has is open, and it tells the sky
	local V = 3.0
	clip("happy", {
		length = V, loop = true, faces = { { 0, "angry" } }, cues = { { 0.42, "roar" }, { 2.2, "flap" } },
		waves = swish({ { "Jaw", "rx", 2.2, 0.12 }, { "Hips", "y", 0.05, 1.5 }, { "WingL", "rz", -3, 0.75 }, { "WingR", "rz", 3, 0.75 } }, 6, 3.0),
		keys = crown(wings(arms(neck({
			Hips = { { 0, 0, 0, 0, y = -0.5 }, { 0.44, 4, 0, 0, y = 0.25, e = "out" }, { 1.9, 4, 0, 0, y = 0.2 }, { V, 0, 0, 0, y = -0.5 } }, Waist = { { 0, -10, 0, 0 }, { 0.44, 14, 0, 0, e = "out" }, { 1.9, 12, 0, 0 }, { V, -10, 0, 0 } }, Chest = { { 0, -6, 0, 0 }, { 0.44, 16, 0, 0, e = "out" }, { 1.9, 14, 0, 0 }, { V, -6, 0, 0 } },
			Head = { { 0, 10, 0, 0 }, { 0.44, -36, 0, 0, e = "out" }, { 1.0, -34, 14, 0 }, { 1.6, -34, -14, 0 }, { 1.95, -32, 0, 0 }, { V, 10, 0, 0 } }, Jaw = { { 0, 0, 0, 0 }, { 0.26, -5, 0, 0 }, { 0.44, -48, 0, 0, e = "out" }, { 1.9, -42, 0, 0 }, { 2.3, 0, 0, 0 }, { V, 0, 0, 0 } },
		}, { { 0, -14, 0 }, { 0.44, 44, 0, e = "out" }, { 1.9, 40, 0 }, { V, -14, 0 } }),
			{ { 0, 14, 12, 60, 16 }, { 0.44, -22, 66, 56, 0, e = "out" }, { 1.9, -20, 62, 58, 0 }, { V, 14, 12, 60, 16 } }),
			{ { 0, 0.3, -4, 44 }, { 0.46, 1.08, 30, 4, e = "out" }, { 1.9, 1.05, 34, 8 }, { 2.3, 0.9, -8, 10 }, { V, 0.3, -4, 44 } }),
			{ { 0, 0 }, { 0.26, 0.05 }, { 0.46, 1.1, e = "back" }, { 1.95, 1 }, { 2.5, 0 }, { V, 0 } }),
	})

	-- something falls out of the sky, wrapped in its own wings. It lands on one knee and one fist
	clip("appear", {
		length = 2.3, fade = 0, faces = { { 0, "angry" } }, cues = { { 0.05, "growl" }, { 0.62, "stomp" }, { 1.42, "roar" }, { 1.44, "flap" } },
		keys = crown(wings(arm(arm(neck({
			Hips = { { 0, -20, 0, 0, y = 22 }, { 0.62, -14, 0, 0, y = -2.0, e = "in" }, { 0.74, -10, 0, 0, y = -2.3 }, { 1.05, -10, 0, 0, y = -2.1 }, { 1.4, 4, 0, 0, y = 0.2, e = "out" }, { 1.8, 3, 0, 0, y = 0.1 }, { 2.3, 0, 0, 0, y = -0.15 } },
			Waist = { { 0, -30, 0, 0 }, { 0.74, -34, 0, 0 }, { 1.05, -32, 0, 0 }, { 1.42, 14, 0, 0, e = "out" }, { 2.3, -5, 0, 0 } }, Chest = { { 0, -20, 0, 0 }, { 1.05, -20, 0, 0 }, { 1.42, 14, 0, 0, e = "out" }, { 2.3, -3, 0, 0 } },
			Head = { { 0, -10, 0, 0 }, { 0.8, -8, 0, 0 }, { 1.1, 44, 0, 0 }, { 1.42, -34, 0, 0, e = "out" }, { 1.8, -28, 0, 0 }, { 2.3, 4, 0, 0 } }, Jaw = { { 0, 0, 0, 0 }, { 1.24, -4, 0, 0 }, { 1.42, -48, 0, 0, e = "out" }, { 1.84, -40, 0, 0 }, { 2.3, 0, 0, 0 } },
		}, { { 0, -50, 0 }, { 0.8, -56, 0 }, { 1.1, -10, 0 }, { 1.42, 40, 0, e = "out" }, { 1.8, 34, 0 }, { 2.3, 0, 0 } }),
			-1, { { 0, 60, 0, 90, 30 }, { 1.05, 20, 30, 80, 10 }, { 1.42, -24, 60, 50, 0, e = "out" }, { 1.8, -20, 56, 50, 0 }, hang(2.3) }),
			1, { { 0, 60, 0, 90, 30 }, { 0.5, 20, 26, 30, 0 }, { 0.64, 44, 10, 6, 0, e = "in" }, { 1.05, 44, 10, 6, 0 }, { 1.42, -24, 60, 50, 0, e = "out" }, { 1.8, -20, 56, 50, 0 }, hang(2.3) }),
			{ { 0, 0.3, -20, -80 }, { 0.64, 0.4, -10, -60 }, { 0.8, 0.42, -14, -56 }, { 1.12, 0.4, -10, -50 }, { 1.44, 1.08, 30, 2, e = "out" }, { 1.84, 1, 26, 8 }, rest(2.3) }),
			{ { 0, 0 }, { 1.2, 0 }, { 1.44, 1.1, e = "back" }, { 1.86, 1 }, { 2.3, 0 } }),
	}, { LegL = { { 0, 0, 2.4, 0.4, free = 1 }, { 0.5, 0, 0.9, 0, free = 1 }, { 0.62, -0.2, 0, -0.9, free = 0, e = "in" }, { 1.3, -0.2, 0, -0.9 }, { 1.5, 0, 0, 0 } }, LegR = { { 0, 0, 2.2, 0.8, free = 1 }, { 0.5, 0, 0.9, 0.6, free = 1 }, { 0.64, 0.2, 0, 1.2, free = 0, e = "in" }, { 1.3, 0.2, 0, 1.2 }, { 1.52, 0, 0, 0 } } })

	-- ───── aura ─────
	-- where a wing burns: finger, how far out along it, how big
	local BURNS = { { 2, 0.98, 1.3 }, { 3, 0.96, 1.25 }, { 1, 0.98, 1.0 }, { 4, 0.96, 1.1 }, { 2, 0.74, 1.05 }, { 1, 0.76, 0.9 }, { 5, 0.95, 0.8 }, { 3, 0.72, 0.95 } }
	s:aura(function(d, t, c)
		local gone = c.clip("fall")
		local power = c.power * (1 - (if gone then Ease.at(gone, 0.1, 0.8) else 0))
		if power < 0.03 then
			return
		end
		local when = Grim.when
		local rage = math.max(when(c, "attack", 0.15, 0.45, 0.85, 1.2), when(c, "special", 0.15, 0.4, 1.5, 2.0), when(c, "ultimate", 0.2, 0.45, 3.2, 3.7), when(c, "happy", 0.3, 0.5, 1.9, 2.5), when(c, "appear", 1.3, 1.5, 1.9, 2.3), when(c, "idle", 4.8, 5.1, 6.0, 6.8) * 0.7)
		-- the fire on its wings. After Shed Flame there is none for a moment
		local shed = c.clip("special")
		local burn = (1 + 0.55 * rage) * (if shed then 1 - Ease.at(shed, 0.58, 0.67) * (1 - Ease.at(shed, 1.35, 1.8)) else 1)
		local breath = if c.clip("idle") then Ease.at(c.clip("idle"), 3.6, 4.5) * (1 - Ease.at(c.clip("idle"), 4.7, 5.0)) else 0
		local mouth: Vector3 = c.socket("Mouth").Position
		local many = if d.low then 2 elseif rage > 0.2 then 8 else 6
		for k, L in { "L", "R" } do
			local side = if k == 1 then -1 else 1
			for i = 1, many do
				local one = BURNS[i]
				local f = FINGERS[one[1]]
				local bone: CFrame = c.bone(`Fin{L}{one[1]}`)
				local turn = math.rad(f[1] + (if one[2] < 1 then 15 else 0))
				local out = bone:VectorToWorldSpace(Vector3.new(side * math.sin(turn), math.cos(turn), 0))
				local foot = bone.Position + out * f[2] * one[2] * 0.95
				local own = t * (1.3 + 0.22 * i) + i * 0.37 + k * 0.5
				local way = out * 0.55 + UP * 0.9 + (mouth - foot).Unit * 1.3 * breath
				Blaze.tongue(d, foot, way, 4.4 * one[3] * burn * power * (0.8 + 0.35 * Ease.rand(math.floor(own) + i * 3)), own % 1, t, i * 3 + k + math.floor(own) * 2, TONE, d.low or i > 4)
			end
			-- and the skin itself burns, all along its end
			local out = (c.bone(`Fin{L}2`) :: CFrame) * CFrame.Angles(0, 0, side * -math.rad(76))
			d:emit("blaze", out * CFrame.new(0, 7.6, 0.1), Vector3.new(8.5, 3.4, 0.4), 0.85, 0.75 * burn * power, TONE.body)
			d:emit("embers", out * CFrame.new(0, 7, 0), Vector3.new(8, 5, 1), 0.9, 0.7 * burn * power)
		end
		-- fire between the horns
		local head: CFrame = c.bone("CrownM")
		local flames = if d.low then 1 elseif rage > 0.2 then 5 else 2
		for i = 1, flames do
			local x = if flames == 1 then 0 else (i - (flames + 1) / 2) / (flames - 1) * 2
			local own = t * 1.7 + i * 0.41
			local foot = (head * CFrame.new(x * 1.1, (0.5 - 0.25 * math.abs(x)), 0.3)).Position
			Blaze.tongue(d, foot, head.UpVector * 0.8 + head.RightVector * x * 0.5 + UP * 0.5, (0.9 + 2.2 * rage) * power, own % 1, t, i * 5 + math.floor(own) * 3, TONE, true)
		end
		-- its breath shows at the teeth, its heart through the plates
		if rage > 0.05 and not d.low then
			d:emit("embers", CFrame.new(mouth), Vector3.new(0.8, 0.5, 0.8), 0.8, rage * power)
		end
		local beat = 0.5 + 0.5 * math.sin(t * 1.75)
		d:light(c.socket("Heart").Position, FLAME, 14 + 6 * rage, (0.7 + 0.35 * beat + 0.6 * rage) * power)
		d:light((c.bone("Chest") * CFrame.new(0, 3, 3)).Position, DEEP, 22, (0.8 + 0.6 * rage) * burn * power)
		-- the blade at the end of the tail
		local blade: CFrame = c.socket("Blade")
		local own = t * 1.6
		Blaze.tongue(d, blade.Position, UP * 0.7 - blade.LookVector * 0.6, 1.5 * power, own % 1, t, 40 + math.floor(own), TONE, true)
		if not d.low then
			d:motes(c.root * CFrame.new(0, 2, 0), t, { n = 6 + math.floor(6 * rage), radius = 5, height = 11, color = HOT, size = 0.13, period = 2.6, alpha = 0.9 * power, spin = 0.25 })
		end
	end)
	-- it comes down like something that was thrown
	s:aura(function(d, t, c)
		local now = c.clip("appear")
		if now and now < 1.7 then
			local down = 1 - Ease.at(now, 0.5, 0.7)
			if down > 0 then
				local at: Vector3 = c.bone("Chest").Position
				d:lick(at, at + UP * 5, at + UP * 11, at + UP * 19 * down, 5, 0.6, TONE.body, { 0.9, 0.7, 0.35, 0 }, 0.9 * down, "soft")
			end
			local ring = Ease.at(now, 0.62, 1.3)
			if ring > 0 and ring < 1 then
				Blaze.front(d, c.root.Position, t, 1 + 9 * Ease.outCubic(ring), 2.2 * (1 - ring), 1 - ring, TONE)
				Blaze.veins(d, c.root.Position, 6 + 2, Ease.outCubic(ring), { arms = if d.low then 4 else 6, steps = 3, seed = 5, alpha = 1 - Ease.at(now, 1.2, 1.7), heat = 1, t = t, tone = TONE, bare = true })
			end
		end
	end)
	Tier(s, "legendary", { wide = 3.0, tall = 7.4 })
end
