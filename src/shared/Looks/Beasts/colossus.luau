--!strict
-- Infernal Colossus, Legendary. They chained a mountain because it walked. The chains were never enough.
-- It is not one stone but many: slabs that hang round a molten core and never quite touch, so its light comes out of the gaps.
-- Iron holds what is left of its prison: a torn band over the chest, a burst lock at the belt, shackles with chains that still swing.
-- On its back there is a small crater, and when it roars the crater answers.
-- Habit: it lifts one wrist, looks at the shackle, pulls at it once and lets it drop. Pebbles jump when it sets a foot down.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Devil = require(script.Parent.Parent.Devil)
local Tier = require(script.Parent.Shared.Tier)
local Grim = require(script.Parent.Shared.Grim)
local Ease, Blaze, Legs = Kit.Ease, Kit.Blaze, Kit.Legs
local cut, bar, block = Devil.cut, Devil.bar, Devil.block

local hex = Color3.fromHex
local UP = Vector3.new(0, 1, 0)
-- slow, heavy fire: more yellow than the Drake's, and it ends in grey ash
local TONE: any = {
	edge = { hex("8C3A10"), hex("4C2010"), hex("241613"), hex("100B0A") },
	body = { hex("FFD070"), hex("FF8E22"), hex("C24A10"), hex("38140A") },
	heart = { hex("FFF2CC"), hex("FFD070"), hex("FF8E22") },
	pour = { hex("FFD070"), hex("FF8E22"), hex("DC5A10"), hex("84280C"), hex("241613") },
	core = { hex("FFE2A0"), hex("FFAA40"), hex("EA6414"), hex("74240C"), hex("180E0C") },
	rise = { hex("FF8E22"), hex("DC5A10"), hex("8C3A10"), hex("4C2010") },
	shine = { hex("FFD88A"), hex("FFAA40"), hex("F4701C"), hex("C24A10") },
	glow = hex("FF8E22"),
	vein = { hex("40180A"), hex("CC4C10"), hex("FF9A32"), hex("FFE8B0") },
}
local STONE, ASHEN = hex("5A4C45"), hex("84776C")

type Keys = { [string]: { any } }

return function(s: Kit.Builder)
	s:palette({
		rock = "4F433D", dark = "2C2422", crust = "786A5F", iron = "55535B", rust = "83502F", edge = "8D8A94", horn = "231C1C", tooth = "9C8B74",
		glow = "FF8E22", hot = "FFDC98", ember = "CC4C10", void = "140D0C",
	})
	s:grain({ rock = "basalt", dark = "slate", crust = "rock", iron = "metal", rust = "metal", edge = "metal", horn = "slate", tooth = "limestone" })
	s.info.side = 0.6
	s.info.line = "FF8E22"
	local neon: any = { mat = "neon", shadow = false, line = false }
	local neon2: any = { mat = "neon", shadow = false, line = false, d = 2 }
	local two: any = { d = 2 }
	local three: any = { d = 3 }

	-- lava that breaks out along a crooked line
	local function crack(bone: string, points: { { number } }, wide: number, face: { number }, o: any?)
		for i = 1, #points - 1 do
			local thin = i == #points - 1
			bar(s, bone, points[i], points[i + 1], if thin then wide * 0.55 else wide, 0.09, if thin then "ember" elseif i % 2 == 0 then "hot" else "glow", o or neon, face)
		end
	end
	local function rivet(bone: string, at: { number }, o: any?)
		s:ball(bone, { 0.2, 0.2, 0.2 }, at, "edge", o or two)
	end
	-- a chain hangs from here. The last link is still hot where it tore
	local chains: { string } = {}
	local function chain(name: string, parent: string, n: number, at: { number }, size: number)
		local names = s:chain(name, parent, n, at, { 0, -0.62 * size, 0 })
		for i, bone in names do
			local last = i == #names
			local flat = i % 2 == 0
			s:box(bone, { (if flat then 0.16 else 0.46) * size, 0.2 * size, (if flat then 0.46 else 0.16) * size }, { 0, -0.05 * size, 0 }, "iron", if i % 2 == 0 then two else nil)
			for _, k in { -1, 1 } do
				local x = 0.17 * k * size
				s:box(bone, { 0.14 * size, 0.66 * size, 0.16 * size }, { if flat then 0 else x, -0.34 * size, if flat then x else 0 }, if last then "ember" else "iron", if last then neon else nil)
			end
			if last then
				cut(s, bone, { -0.2 * size, -0.62 * size, 0 }, { 0.2 * size, -0.62 * size, 0 }, { 0.12 * size, -1.02 * size, 0 }, 0.16 * size, "hot", neon)
			end
			table.insert(chains, bone)
		end
	end

	-- ───── hips and legs: two short pillars ─────
	s:bone("Hips", "Root", { 0, 2.95, 0.35 })
	block(s, "Hips", { 2.7, 1.25, 1.95 }, { 0, 0.05, 0 }, "dark", 0.3)
	s:box("Hips", { 2.95, 0.46, 2.2 }, { 0, 0.52, 0 }, "iron", { rot = { 0, 0, 3 } })
	for i = -2, 2 do
		rivet("Hips", { i * 0.6, 0.54 + i * 0.03, -1.12 })
	end
	-- torn plates that hang from the belt, and the lock that did not hold
	cut(s, "Hips", { 0.35, 0.35, -1.12 }, { 1.35, 0.4, -1.06 }, { 0.95, -1.35, -1.32 }, 0.16, "rust")
	cut(s, "Hips", { -1.4, 0.3, -1.04 }, { -0.75, 0.32, -1.1 }, { -1.2, -1.0, -1.28 }, 0.16, "iron")
	cut(s, "Hips", { -0.8, 0.35, 1.1 }, { 0.8, 0.35, 1.1 }, { 0.1, -1.4, 1.35 }, 0.18, "rust", two)
	s:box("Hips", { 0.82, 0.72, 0.36 }, { -0.12, -0.28, -1.34 }, "rust", { rot = { -8, 0, 11 } })
	s:box("Hips", { 0.13, 0.34, 0.06 }, { -0.1, -0.32, -1.55 }, "hot", { rot = { -8, 0, 11 }, mat = "neon", shadow = false, line = false })
	s:curve("Hips", { { -0.36, 0.06, -1.36, 0.16 }, { -0.42, 0.42, -1.4, 0.16 }, { -0.1, 0.6, -1.42, 0.16 }, { 0.2, 0.52, -1.42, 0.1 } }, 4, "edge", two)
	local legs = {} :: { [string]: any }
	s:mirror(function(side, L)
		local a, b = "Leg" .. L, "Leg" .. L .. "b"
		s:bone(a, "Hips", { side * 0.98, -0.3, 0 })
		s:ball(a, { 1.05, 0.7, 1.05 }, { side * 0.05, -0.1, 0 }, "ember", neon)
		block(s, a, { 1.45, 1.05, 1.55 }, { side * 0.12, -0.62, -0.02 }, "rock", 0.24, { rot = { 0, side * -8, side * 3 } })
		cut(s, a, { side * 0.86, 0.05, -0.75 }, { side * 0.86, 0.0, 0.75 }, { side * 1.25, -1.15, -0.2 }, 0.26, "crust")
		s:bone(b, a, { side * 0.16, -1.28, -0.08 })
		s:ball(b, { 0.95, 0.6, 0.95 }, { 0, 0.02, 0 }, "glow", neon)
		block(s, b, { 1.75, 0.95, 1.8 }, { 0, -0.62, 0 }, "rock", 0.3, { rot = { 0, side * -10, 0 } })
		cut(s, b, { -0.6, -0.05, -0.95 }, { 0.6, -0.05, -0.95 }, { 0, -0.98, -1.08 }, 0.3, "crust")
		block(s, b, { 1.95, 0.42, 2.25 }, { 0, -1.16, -0.2 }, "dark", 0.3)
		for i = -1, 1 do
			block(s, b, { 0.54, 0.44, 0.66 }, { i * 0.6, -1.14, -1.42 + 0.12 * math.abs(i) }, "crust", 0.12, if i == 0 then nil else two)
		end
		crack(b, { { side * 0.94, -0.3, -0.5 }, { side * 0.96, -0.62, -0.1 }, { side * 0.96, -0.48, 0.3 }, { side * 0.94, -0.9, 0.62 } }, 0.12, { side, 0, 0 }, neon2)
		legs[a] = { low = b, foot = { 0, -1.37, 0 } }
	end)

	-- ───── the belly: three slabs and what is behind them ─────
	s:bone("Waist", "Hips", { 0, 0.85, 0 })
	s:ball("Waist", { 2.0, 2.0, 1.55 }, { 0, 0.42, 0 }, "glow", neon)
	block(s, "Waist", { 2.45, 0.46, 1.85 }, { 0.06, 0.12, 0.02 }, "rock", 0.24, { rot = { 0, 6, 3 } })
	block(s, "Waist", { 2.75, 0.44, 2.0 }, { -0.05, 0.68, 0.05 }, "dark", 0.26, { rot = { 0, -7, -3 } })
	for i = -1, 1 do
		cut(s, "Waist", { i * 0.72 - 0.34, 0.36, -0.98 }, { i * 0.72 + 0.34, 0.36, -0.98 }, { i * 0.6, -0.2, -1.12 }, 0.24, "crust", if i == 0 then nil else two)
	end

	-- ───── the chest: a furnace with its door torn open ─────
	s:bone("Chest", "Waist", { 0, 1.15, -0.05 })
	s:ball("Chest", { 2.9, 2.3, 2.0 }, { 0, 0.72, 0.05 }, "glow", neon)
	s:ball("Chest", { 1.0, 1.7, 0.8 }, { 0, 0.66, -0.85 }, "hot", neon)
	block(s, "Chest", { 4.1, 2.2, 1.9 }, { 0, 0.95, 0.95 }, "rock", 0.5)
	block(s, "Chest", { 3.0, 1.1, 1.3 }, { 0, 1.75, 1.75 }, "dark", 0.4, { rot = { 24, 0, 0 } })
	s:mirror(function(side)
		block(s, "Chest", { 1.7, 1.55, 1.25 }, { side * 1.25, 0.72, -0.62 }, "rock", 0.34, { rot = { 6, side * 16, side * -7 } })
		block(s, "Chest", { 1.35, 0.7, 1.05 }, { side * 1.02, -0.22, -0.6 }, "dark", 0.24, { rot = { -6, side * 12, side * 8 } })
		-- the slab on top breaks off in teeth toward the gap
		cut(s, "Chest", { side * 0.55, 1.42, -1.22 }, { side * 0.5, 0.95, -1.28 }, { side * 0.08, 1.02, -1.32 }, 0.3, "crust")
		cut(s, "Chest", { side * 0.62, 0.75, -1.26 }, { side * 0.58, 0.3, -1.26 }, { side * 0.16, 0.42, -1.36 }, 0.3, "rock")
		cut(s, "Chest", { side * 0.6, 0.12, -1.18 }, { side * 0.55, -0.35, -1.12 }, { side * 0.05, -0.2, -1.26 }, 0.28, "crust")
		block(s, "Chest", { 1.6, 0.5, 1.2 }, { side * 1.1, 1.62, -0.5 }, "crust", 0.2, { rot = { 14, side * 8, side * -10 } })
		crack("Chest", { { side * 2.0, 1.2, -1.02 }, { side * 1.55, 0.95, -1.22 }, { side * 1.7, 0.6, -1.2 }, { side * 1.25, 0.32, -1.26 } }, 0.13, { side * 0.3, 0, -1 }, neon2)
		cut(s, "Chest", { side * 1.95, 0.4, 0.2 }, { side * 1.95, 0.4, 1.6 }, { side * 1.5, -1.0, 0.8 }, 0.4, "crust", two)
	end)
	-- one iron band over the shoulder, torn in the middle
	bar(s, "Chest", { -2.05, 1.72, -0.78 }, { -0.62, 0.72, -1.56 }, 0.52, 0.16, "iron", nil, { 0, 0.2, -1 })
	bar(s, "Chest", { 0.58, -0.06, -1.5 }, { 1.95, -0.62, -0.72 }, 0.52, 0.16, "iron", nil, { 0.2, 0, -1 })
	cut(s, "Chest", { -0.72, 1.02, -1.56 }, { -0.88, 0.56, -1.56 }, { -0.12, 0.36, -1.78 }, 0.16, "rust")
	cut(s, "Chest", { 0.66, 0.2, -1.5 }, { 0.5, -0.24, -1.5 }, { 0.06, 0.22, -1.8 }, 0.16, "rust")
	for i = 0, 2 do
		rivet("Chest", { -1.85 + 0.42 * i, 1.6 - 0.3 * i, -1.0 - 0.24 * i })
		rivet("Chest", { 0.82 + 0.4 * i, -0.15 - 0.17 * i, -1.5 + 0.22 * i })
	end
	-- the crater on its back
	s:cyl("Chest", 1.5, 0.3, { 0, 2.42, 1.75 }, "glow", { mat = "neon", shadow = false, line = false, rot = { 24, 0, 0 } })
	for i = 1, 8 do
		local a = (i - 0.5) / 8 * 2 * math.pi
		local out = Vector3.new(math.sin(a), 0, math.cos(a))
		local side = Vector3.new(math.cos(a), 0, -math.sin(a))
		local tilt = CFrame.new(0, 2.2, 1.75) * CFrame.Angles(math.rad(24), 0, 0)
		local function p(v: Vector3): { number }
			local w = tilt * v
			return { w.X, w.Y, w.Z }
		end
		local high = 0.62 + 0.34 * Ease.rand(i * 3.1)
		cut(s, "Chest", p(out * 1.25 - side * 0.52 - UP * 0.35), p(out * 1.25 + side * 0.52 - UP * 0.35), p(out * 0.78 + UP * high), 0.46, if i % 3 == 0 then "crust" else "rock", if i % 2 == 0 then two else nil)
	end
	s:socket("Crater", "Chest", { 0, 2.7, 1.6 })
	s:socket("Heart", "Chest", { 0, 0.7, -1.5 })

	-- ───── the head: low between the shoulders ─────
	s:bone("Neck", "Chest", { 0, 1.35, -0.95 })
	s:ball("Neck", { 1.1, 0.9, 1.0 }, { 0, 0.1, 0 }, "ember", neon)
	s:bone("Head", "Neck", { 0, 0.42, -0.42 })
	block(s, "Head", { 1.5, 0.95, 1.45 }, { 0, 0.42, -0.2 }, "rock", 0.28)
	block(s, "Head", { 1.2, 0.42, 1.2 }, { 0, 0.98, -0.1 }, "crust", 0.24, { rot = { -6, 0, 0 } })
	block(s, "Head", { 0.62, 0.62, 0.42 }, { 0, 0.16, -1.02 }, "dark", 0.14, { rot = { -8, 0, 0 } })
	cut(s, "Head", { -0.3, 0.98, -0.82 }, { 0.3, 0.98, -0.82 }, { 0, 0.22, -1.32 }, 0.28, "crust")
	s:mirror(function(side)
		-- a brow like a lintel, and under it a slit
		cut(s, "Head", { side * 0.95, 0.98, -0.6 }, { side * 0.95, 0.62, -0.62 }, { side * 0.06, 0.52, -1.16 }, 0.42, "crust")
		local function eye(high: number, color: string, face: string)
			cut(s, "Head", { side * 0.76, 0.36, -0.88 }, { side * 0.76, 0.36 + high, -0.88 }, { side * 0.2, 0.34, -1.06 }, 0.2, color, { mat = "neon", face = face, shadow = false, line = false })
		end
		eye(0.24, "hot", "open|happy")
		eye(0.36, "hot", "angry")
		eye(0.08, "ember", "blink|hurt")
		cut(s, "Head", { side * 0.78, 0.2, -0.72 }, { side * 0.74, -0.24, -0.6 }, { side * 0.34, -0.02, -1.12 }, 0.3, "rock")
		-- the muzzle they put on it, broken at the hinge
		bar(s, "Head", { side * 0.8, 0.34, 0.2 }, { side * 0.86, -0.42, -0.5 }, 0.3, 0.14, "iron", nil, { side, 0, 0 })
		cut(s, "Head", { side * 0.82, -0.2, -0.62 }, { side * 0.84, -0.5, -0.34 }, { side * 0.66, -0.46, -1.2 }, 0.12, "rust", two)
		rivet("Head", { side * 0.92, 0.02, -0.14 })
		for i = 0, 2 do
			cut(s, "Head", { side * (0.18 + 0.22 * i) - 0.1, -0.1, -1.1 + 0.12 * i }, { side * (0.18 + 0.22 * i) + 0.1, -0.1, -1.1 + 0.12 * i }, { side * (0.18 + 0.22 * i), -0.42 - 0.08 * (i % 2), -1.12 + 0.12 * i }, 0.2, "tooth", if i == 1 then two else nil)
		end
		-- horns like the posts of a gate. The left one is broken off and still glows inside
		local broken = side < 0
		local way: { { number } } = if broken
			then { { side * 0.62, 0.9, 0.05, 0.78 }, { side * 1.3, 1.35, 0.3, 0.7 }, { side * 1.68, 2.05, 0.3, 0.6 } }
			else { { side * 0.62, 0.9, 0.05, 0.78 }, { side * 1.32, 1.35, 0.3, 0.68 }, { side * 1.75, 2.2, 0.28, 0.52 }, { side * 1.62, 3.15, 0.0, 0.32 }, { side * 1.18, 3.95, -0.45, 0.05 } }
		s:curve("Head", way, if broken then 5 else 9, "horn")
		if broken then
			s:ball("Head", { 0.42, 0.24, 0.42 }, { side * 1.72, 2.16, 0.3 }, "hot", neon)
			for i = 0, 3 do
				local a = i * 1.57 + 0.4
				local x, z = side * 1.7 + 0.2 * math.sin(a), 0.3 + 0.2 * math.cos(a)
				cut(s, "Head", { x - 0.14, 1.98, z }, { x + 0.14, 1.98, z }, { x + 0.05 * math.sin(a), 2.42 + 0.14 * (i % 2), z + 0.05 }, 0.16, "horn", two)
			end
		end
		s:cyl("Head", 0.98, 0.34, { side * 1.36, 1.44, 0.3 }, "iron", { rot = { 0, 0, side * -48 } })
		s:curve("Head", { { side * 0.72, 0.4, 0.4, 0.5 }, { side * 1.3, 0.3, 0.6, 0.36 }, { side * 1.75, 0.55, 0.4, 0.06 } }, 4, "horn", two)
	end)
	s:bone("Jaw", "Head", { 0, -0.02, -0.05 })
	block(s, "Jaw", { 1.3, 0.42, 1.25 }, { 0, -0.36, -0.5 }, "rock", 0.24)
	block(s, "Jaw", { 0.86, 0.4, 0.4 }, { 0, -0.42, -1.12 }, "crust", 0.16)
	s:box("Jaw", { 0.95, 0.08, 1.0 }, { 0, -0.13, -0.5 }, "hot", neon)
	for i = -2, 2 do
		if i ~= 0 then
			cut(s, "Jaw", { i * 0.24 - 0.11, -0.16, -1.1 + 0.05 * math.abs(i) }, { i * 0.24 + 0.11, -0.16, -1.1 + 0.05 * math.abs(i) }, { i * 0.25, 0.16 + 0.12 * (math.abs(i) - 1), -1.14 + 0.05 * math.abs(i) }, 0.2, "tooth", if math.abs(i) == 1 then two else nil)
		end
	end
	cut(s, "Jaw", { -0.4, -0.55, -0.95 }, { 0.4, -0.55, -0.95 }, { 0, -1.05, -1.2 }, 0.3, "dark")
	s:socket("Mouth", "Head", { 0, -0.1, -1.2 })
	s:socket("Crown", "Head", { 0, 1.4, 0 })
	chain("Link", "Head", 3, { 1.62, 1.22, 0.32 }, 0.62)

	-- ───── the arms: longer than its legs, and the fists larger than its head ─────
	s:mirror(function(side, L)
		local a, b, h = "Arm" .. L, "Arm" .. L .. "b", "Fist" .. L
		s:bone(a, "Chest", { side * 2.35, 1.3, 0.15 })
		s:ball(a, { 1.5, 1.4, 1.5 }, { side * 0.2, -0.1, 0 }, "glow", neon)
		block(s, a, { 2.0, 1.35, 2.25 }, { side * 0.4, 0.42, 0 }, "rock", 0.42, { rot = { 0, 0, side * -14 } })
		cut(s, a, { side * 0.2, 1.05, -0.85 }, { side * 0.2, 1.05, 0.85 }, { side * 1.75, 0.75, 0 }, 0.5, "crust")
		cut(s, a, { side * -0.1, 0.95, -0.4 }, { side * 0.75, 0.85, -0.4 }, { side * 0.5, 1.95, 0.2 }, 0.6, "horn")
		cut(s, a, { side * 0.35, 0.8, 0.45 }, { side * 1.05, 0.65, 0.45 }, { side * 1.05, 1.55, 0.95 }, 0.5, "horn", two)
		cut(s, a, { side * 1.38, 0.35, -0.95 }, { side * 1.38, 0.35, 0.95 }, { side * 1.6, -0.95, 0 }, 0.3, "rock")
		block(s, a, { 1.3, 1.15, 1.35 }, { side * 0.3, -1.15, 0 }, "dark", 0.26, { rot = { 0, side * 8, side * 5 } })
		crack(a, { { side * 0.7, -0.7, -0.66 }, { side * 0.35, -0.95, -0.7 }, { side * 0.55, -1.3, -0.7 }, { side * 0.2, -1.6, -0.68 } }, 0.12, { 0, 0, -1 }, neon2)
		s:bone(b, a, { side * 0.38, -1.95, 0 })
		s:ball(b, { 1.05, 0.95, 1.05 }, { 0, 0.02, 0 }, "glow", neon)
		block(s, b, { 1.75, 1.6, 1.85 }, { side * 0.05, -1.05, 0 }, "rock", 0.36, { rot = { 0, side * -7, side * -3 } })
		cut(s, b, { side * 0.9, -0.2, -0.72 }, { side * 0.9, -0.2, 0.72 }, { side * 1.28, -1.75, 0 }, 0.34, "crust")
		cut(s, b, { -0.55, -0.15, -0.96 }, { 0.55, -0.15, -0.96 }, { side * 0.1, -1.5, -1.08 }, 0.26, "crust")
		cut(s, b, { side * 0.55, 0.15, 0.55 }, { side * 0.55, -0.6, 0.8 }, { side * 0.9, 0.75, 1.35 }, 0.42, "horn", two)
		crack(b, { { side * -0.88, -0.4, -0.5 }, { side * -0.9, -0.8, -0.1 }, { side * -0.9, -0.7, 0.3 }, { side * -0.88, -1.3, 0.6 } }, 0.12, { -side, 0, 0 }, neon2)
		-- the shackle
		block(s, b, { 1.95, 0.56, 2.05 }, { side * 0.05, -1.92, 0 }, "iron", 0.4)
		for i = -1, 1 do
			rivet(b, { side * 0.05 + i * 0.55, -1.92, -1.05 }, if i == 0 then nil else two)
		end
		s:box(b, { 0.42, 0.72, 0.5 }, { side * 1.08, -1.94, 0 }, "rust")
		chain("Chain" .. L, b, 5, { side * 1.2, -2.05, 0 }, 1)
		s:bone(h, b, { side * 0.05, -2.2, 0 })
		s:ball(h, { 1.2, 0.5, 1.2 }, { 0, 0.02, 0 }, "ember", neon)
		block(s, h, { 1.85, 1.05, 1.85 }, { 0, -0.55, 0 }, "dark", 0.34)
		for i = 0, 3 do
			block(s, h, { 0.44, 0.62, 0.52 }, { (i - 1.5) * 0.47, -0.78 + 0.05 * math.abs(i - 1.5), -0.94 }, "crust", 0.12, if i % 2 == 0 then nil else two)
		end
		for i = -1, 1 do
			s:box(h, { 0.07, 0.5, 0.1 }, { i * 0.47, -0.62, -0.98 }, "glow", neon2)
		end
		block(s, h, { 0.5, 0.85, 0.6 }, { side * -0.98, -0.62, -0.35 }, "rock", 0.14, { rot = { 0, 0, side * 14 } })
		s:socket("Claw" .. L, h, { 0, -1.05, -0.4 })
	end)
	s:socket("Blade", "FistR", { 0, -1.1, 0 })
	s:sway(chains, { stiff = 46, damp = 3.4, lift = 34, wind = 5 })

	-- ───── how it moves ─────
	-- one arm: { time, forward, outward, bend, turn, e = }
	local function arm(keys: Keys, side: number, rows: { any }): Keys
		local a, b, f = {}, {}, {}
		for j, k in rows do
			a[j] = { k[1], k[2], side * -(k[5] or 0), side * k[3], e = k.e }
			b[j] = { k[1] + (if j > 1 and j < #rows then 0.03 else 0), k[4], 0, 0, e = k.e }
			f[j] = { k[1] + (if j > 1 and j < #rows then 0.05 else 0), k.f or 0, 0, 0, e = k.e }
		end
		local L = if side < 0 then "L" else "R"
		keys["Arm" .. L], keys["Arm" .. L .. "b"], keys["Fist" .. L] = a, b, f
		return keys
	end
	local function arms(keys: Keys, rows: { any }): Keys
		return arm(arm(keys, -1, rows), 1, rows)
	end
	local function clip(name: string, def: { [string]: any }, feet: { [string]: { any } }?)
		s:clip(name, Legs.plant(s, legs, def, feet))
	end
	local function hang(t: number, e: string?): any
		return { t, 6, 12, 24, 4, e = e }
	end

	-- it stands and breathes like bellows. Then it looks at the shackle and pulls at it
	local I = 7.2
	clip("idle", {
		length = I, loop = true,
		faces = { { 0, "open" }, { 2.4, "blink" }, { 2.56, "open" }, { 4.5, "angry" }, { 5.7, "open" } },
		waves = { { "Chest", "rx", 1.6, I / 3 }, { "Waist", "rx", -1, I / 3, 0.1 }, { "Hips", "y", 0.05, I / 3, 0.3 }, { "ArmR", "rz", 1.8, I / 3, 0.15 }, { "Neck", "rx", -1.4, I / 3, 0.2 } },
		keys = arm(arm({
			Hips = { { 0, -4, 0, 0, y = -0.22 }, { 3.6, -4, 5, -1, y = -0.22 }, { 4.5, -4, 8, -2, y = -0.28 }, { 6.2, -4, 0, 0, y = -0.22 }, { I, -4, 0, 0, y = -0.22 } },
			Chest = { { 0, -8, 0, 0 }, { 1.4, -8, -7, 0 }, { 2.8, -8, 6, 0 }, { 3.7, -10, 14, -3 }, { 4.62, -12, 16, -4 }, { 4.8, -5, 7, -1, e = "out" }, { 5.1, -8, 12, -3 }, { 6.2, -8, 0, 0 }, { I, -8, 0, 0 } },
			Neck = { { 0, 4, 0, 0 }, { 1.4, 4, -12, 0 }, { 2.8, 4, 12, 0 }, { 3.8, -4, 16, 0 }, { 5.2, -4, 16, 0 }, { 6.2, 4, 0, 0 }, { I, 4, 0, 0 } },
			Head = { { 0, 6, 0, 0 }, { 1.4, 6, -14, 3 }, { 2.8, 6, 14, -3 }, { 3.8, -14, 20, 6 }, { 5.2, -14, 20, 6 }, { 6.2, 6, 0, 0 }, { I, 6, 0, 0 } },
			Jaw = { { 0, -3, 0, 0 }, { 4.6, -4, 0, 0 }, { 4.8, -18, 0, 0, e = "out" }, { 5.3, -5, 0, 0 }, { I, -3, 0, 0 } },
		}, -1, { hang(0), hang(2.9), { 3.8, 44, 6, 74, 22 }, { 4.6, 47, 4, 78, 26 }, { 4.8, 30, 34, 62, 0, e = "out" }, { 5.15, 42, 10, 74, 18 }, { 5.6, 34, 10, 60, 14 }, { 5.95, 2, 13, 16, 4, e = "in" }, { 6.3, 9, 12, 28, 4 }, { I, 6, 12, 24, 4 } }), 1, { hang(0), { 3.8, 2, 16, 30, 4 }, { 5.2, 2, 16, 30, 4 }, hang(I) }),
		cues = { { 4.8, "chain" }, { 5.95, "chains" } },
	})

	-- every step is a decision
	local W = 1.7
	clip("walk", {
		length = W, loop = true, faces = { { 0, "open" } },
		waves = {
			{ "Hips", "y", 0.13, W / 2, 0.2 }, { "Hips", "rz", 5, W, 0.2 }, { "Hips", "ry", 7, W }, { "Chest", "ry", -14, W, 0.03 }, { "Chest", "rz", -4, W, 0.25 }, { "Neck", "ry", 7, W, 0.03 }, { "Head", "rx", 2.6, W / 2, 0.3 },
			{ "ArmL", "rx", 26, W, 0.5 }, { "ArmR", "rx", 26, W, 0 }, { "ArmLb", "rx", 8, W, 0.42 }, { "ArmRb", "rx", 8, W, 0.92 },
		},
		keys = arms({ Hips = { { 0, -8, 0, 0, y = -0.24 } }, Chest = { { 0, -12, 0, 0 } }, Neck = { { 0, 8, 0, 0 } }, Head = { { 0, 8, 0, 0 } }, Jaw = { { 0, -4, 0, 0 } } }, { hang(0) }),
		cues = { { 0.02, "step" }, { W / 2, "step" } },
	}, { LegL = Legs.pace(W, 0, 1.25, 0.62, 0.62), LegR = Legs.pace(W, 0.5, 1.25, 0.62, 0.62) })

	-- in a hurry it goes on its fists
	local R = 0.96
	local function gallop(late: number): { any }
		return { { 0, 62, 12, 8, 0 }, { 0.2 + late, 34, 13, 4, 0, e = "lin" }, { 0.44 + late, -12, 14, 14, 0, e = "lin" }, { 0.7, 34, 18, 62, 0 }, { R, 62, 12, 8, 0 } }
	end
	clip("run", {
		length = R, loop = true, faces = { { 0, "angry" } },
		waves = { { "Hips", "y", 0.34, R, 0.42 }, { "Hips", "rx", 7, R, 0.2 }, { "Chest", "rx", -6, R, 0.1 }, { "Head", "rx", 5, R, 0.55 }, { "Jaw", "rx", 3, R / 2 }, { "Chest", "rz", 2.4, R } },
		keys = arm(arm({ Hips = { { 0, -34, 0, 0, y = 0.02 } }, Waist = { { 0, -8, 0, 0 } }, Chest = { { 0, -8, 0, 0 } }, Neck = { { 0, 18, 0, 0 } }, Head = { { 0, 26, 0, 0 } }, Jaw = { { 0, -9, 0, 0 } } }, -1, gallop(0)), 1, gallop(0.08)),
		cues = { { 0.06, "step" }, { 0.56, "step" } },
	}, {
		LegL = { { 0, -0.1, 0, 0.9 }, { 0.22, -0.1, 0.5, 0.3 }, { 0.44, -0.1, 0.5, -1.0 }, { 0.56, -0.1, 0, -1.1 }, { R, -0.1, 0, 0.9, e = "lin" } },
		LegR = { { 0, 0.1, 0, 0.7 }, { 0.26, 0.1, 0.5, 0.3 }, { 0.48, 0.1, 0.5, -1.0 }, { 0.6, 0.1, 0, -1.1 }, { R, 0.1, 0, 0.7, e = "lin" } },
	})

	-- the whole body turns once and the chain goes with it
	clip("attack", {
		length = 1.2, hit = 0.5, fade = 0.05, faces = { { 0, "angry" } }, cues = { { 0.1, "growl" }, { 0.34, "chain" } },
		keys = arm(arm({
			Hips = { { 0, -4, 0, 0, y = -0.22 }, { 0.26, -2, -26, 0, y = -0.5, z = 0.25 }, { 0.5, -10, 24, 0, y = -0.4, z = -0.5, e = "in" }, { 0.75, -9, 28, 0, y = -0.4, z = -0.5 }, { 1.2, -4, 0, 0, y = -0.22 } },
			Chest = { { 0, -8, 0, 0 }, { 0.28, 2, -42, 6 }, { 0.5, -20, 38, -8, e = "in" }, { 0.75, -18, 42, -8 }, { 1.2, -8, 0, 0 } },
			Neck = { { 0, 4, 0, 0 }, { 0.28, 4, 32, 0 }, { 0.5, 10, -30, 0, e = "in" }, { 0.8, 8, -32, 0 }, { 1.2, 4, 0, 0 } },
			Head = { { 0, 6, 0, 0 }, { 0.28, 4, 26, 0 }, { 0.5, 14, -20, 0, e = "in" }, { 1.2, 6, 0, 0 } },
			Jaw = { { 0, -3, 0, 0 }, { 0.3, -8, 0, 0 }, { 0.5, -32, 0, 0, e = "out" }, { 0.85, -20, 0, 0 }, { 1.2, -3, 0, 0 } },
		}, 1, { hang(0), { 0.28, -34, 62, 46, 0 }, { 0.42, 40, 84, 24, 0, e = "in" }, { 0.52, 96, 20, 4, 0, e = "lin" }, { 0.78, 92, 6, 8, 0 }, { 1.2, 6, 12, 24, 4 } }), -1, { hang(0), { 0.28, 40, 22, 60, 0 }, { 0.52, -32, 26, 40, 0 }, { 0.8, -30, 26, 40, 0 }, { 1.2, 6, 12, 24, 4 } }),
	}, { LegL = { { 0, 0, 0, 0 }, { 0.26, -0.2, 0, 0.3 }, { 0.36, -0.2, 0.5, -0.4 }, { 0.48, -0.3, 0, -1.1, e = "in" }, { 0.85, -0.3, 0, -1.1 }, { 1.0, -0.1, 0.3, -0.5 }, { 1.2, 0, 0, 0 } } })

	-- the roar comes first, and what comes after it is worse
	clip("special", {
		length = 2.6, hit = 1.0, fade = 0.06, faces = { { 0, "angry" } }, waves = { { "Jaw", "rx", 1.4, 0.1 } }, cues = { { 0.12, "roar" }, { 0.66, "chains" } },
		keys = arm(arm({
			Hips = { { 0, -4, 0, 0, y = -0.22 }, { 0.2, -2, 0, 0, y = -0.6 }, { 0.44, 4, 0, 0, y = -0.1 }, { 0.62, 4, 0, 0, y = -0.1 }, { 0.84, 6, -8, 0, y = 0.0 }, { 1.0, -22, 8, 0, y = -0.8, z = -0.3, e = "in" }, { 1.2, -20, 8, 0, y = -0.76, z = -0.3 }, { 1.44, 6, 10, 0, y = 0.0 }, { 1.6, -24, -8, 0, y = -0.85, z = -0.3, e = "in" }, { 2.0, -20, -6, 0, y = -0.7, z = -0.2 }, { 2.6, -4, 0, 0, y = -0.22 } },
			Chest = { { 0, -8, 0, 0 }, { 0.2, -16, 0, 0 }, { 0.44, 20, 0, 0, e = "back" }, { 0.62, 18, 0, 0 }, { 0.84, 16, -14, 0 }, { 1.0, -26, 20, 0, e = "in" }, { 1.2, -24, 18, 0 }, { 1.44, 16, 14, 0 }, { 1.6, -28, -20, 0, e = "in" }, { 2.0, -24, -14, 0 }, { 2.6, -8, 0, 0 } },
			Neck = { { 0, 4, 0, 0 }, { 0.2, -6, 0, 0 }, { 0.44, 16, 0, 0 }, { 0.62, 16, 0, 0 }, { 1.0, 16, -10, 0 }, { 1.6, 18, 10, 0 }, { 2.6, 4, 0, 0 } },
			Head = { { 0, 6, 0, 0 }, { 0.2, -10, 0, 0 }, { 0.44, 22, 0, 0 }, { 0.62, 20, 0, 0 }, { 0.84, 0, 0, 0 }, { 1.0, 20, -6, 0 }, { 1.6, 22, 6, 0 }, { 2.6, 6, 0, 0 } },
			Jaw = { { 0, -3, 0, 0 }, { 0.2, -2, 0, 0 }, { 0.42, -42, 0, 0, e = "out" }, { 0.66, -40, 0, 0 }, { 0.86, -12, 0, 0 }, { 1.02, -32, 0, 0, e = "out" }, { 1.4, -14, 0, 0 }, { 1.62, -36, 0, 0, e = "out" }, { 2.6, -3, 0, 0 } },
		}, 1, { hang(0), { 0.2, 24, 16, 60, 0 }, { 0.44, -20, 58, 44, 0, e = "back" }, { 0.62, -16, 58, 44, 0 }, { 0.84, 168, 14, 34, 0 }, { 1.0, 78, 6, 6, 0, e = "in" }, { 1.24, 76, 6, 8, 0 }, { 1.5, 20, 30, 50, 0 }, { 2.1, 20, 26, 40, 0 }, { 2.6, 6, 12, 24, 4 } }), -1, { hang(0), { 0.2, 24, 16, 60, 0 }, { 0.44, -20, 58, 44, 0, e = "back" }, { 0.62, -16, 58, 44, 0 }, { 1.0, -10, 40, 50, 0 }, { 1.2, 60, 30, 60, 0 }, { 1.44, 170, 14, 34, 0 }, { 1.6, 80, 6, 6, 0, e = "in" }, { 2.05, 74, 6, 10, 0 }, { 2.6, 6, 12, 24, 4 } }),
	}, { LegL = { { 0, 0, 0, 0 }, { 0.2, 0, 0, 0 }, { 0.44, -0.4, 0, -0.2 }, { 2.1, -0.4, 0, -0.2 }, { 2.6, 0, 0, 0 } }, LegR = { { 0, 0, 0, 0 }, { 0.2, 0, 0, 0 }, { 0.44, 0.4, 0, -0.2 }, { 2.1, 0.4, 0, -0.2 }, { 2.6, 0, 0, 0 } } })

	-- The Mountain Roars. Up to 0.5 it is a hill. It gets up against the chains, 2.0 the right fist, 2.5 the left, 3.1 both
	clip("ultimate", {
		length = 3.9, hit = 2.0, fade = 0.05, faces = { { 0, "blink" }, { 0.34, "angry" } }, waves = { { "Jaw", "rx", 1.5, 0.11 } }, cues = { { 0.55, "growl" } },
		keys = arm(arm({
			Hips = {
				{ 0, -26, 0, 0, y = -1.1 }, { 0.5, -26, 0, 0, y = -1.1 }, { 1.0, -6, 6, 0, y = -0.3 }, { 1.3, 5, -4, 0, y = 0.0 }, { 1.78, 8, -8, 0, y = 0.05 }, { 2.0, -24, 8, 0, y = -0.7, z = -0.4, e = "in" }, { 2.14, -22, 8, 0, y = -0.66, z = -0.4 },
				{ 2.34, 6, 10, 0, y = 0.0 }, { 2.5, -25, -8, 0, y = -0.75, z = -0.4, e = "in" }, { 2.64, -22, -6, 0, y = -0.7, z = -0.4 }, { 2.94, 12, 0, 0, y = 0.1 }, { 3.1, -28, 0, 0, y = -0.95, z = -0.5, e = "in" }, { 3.3, -16, 0, 0, y = -0.6 }, { 3.6, -4, 0, 0, y = -0.3 }, { 3.9, -4, 0, 0, y = -0.22 },
			},
			Chest = {
				{ 0, -44, 0, 0 }, { 0.36, -44, 0, 0 }, { 0.62, -30, 0, 0 }, { 0.8, -34, 12, 0 }, { 0.96, -10, -10, 0, e = "out" }, { 1.3, 18, 0, 0 }, { 1.78, 20, -18, 0 }, { 2.0, -26, 20, 0, e = "in" }, { 2.14, -24, 18, 0 }, { 2.34, 16, 16, 0 }, { 2.5, -28, -20, 0, e = "in" }, { 2.64, -24, -16, 0 },
				{ 2.94, 24, 0, 0 }, { 3.1, -32, 0, 0, e = "in" }, { 3.3, 6, 0, 0 }, { 3.45, 22, 0, 0, e = "back" }, { 3.7, 18, 0, 0 }, { 3.9, -8, 0, 0 },
			},
			Neck = { { 0, -24, 0, 0 }, { 0.3, -24, 0, 0 }, { 0.6, 18, 0, 0 }, { 1.3, 10, 0, 0 }, { 1.78, 2, 0, 0 }, { 2.0, 20, 0, 0, e = "in" }, { 2.9, 6, 0, 0 }, { 3.1, 20, 0, 0, e = "in" }, { 3.45, 14, 0, 0 }, { 3.9, 4, 0, 0 } },
			Head = { { 0, -26, 0, 0 }, { 0.3, -26, 0, 0 }, { 0.6, 32, 0, 0 }, { 1.0, 16, 8, 0 }, { 1.3, 18, 0, 0 }, { 1.78, -8, 0, 0 }, { 2.0, 24, 0, 0, e = "in" }, { 2.34, 4, 0, 0 }, { 2.5, 24, 0, 0, e = "in" }, { 2.94, -6, 0, 0 }, { 3.1, 26, 0, 0, e = "in" }, { 3.45, 24, 0, 0 }, { 3.9, 6, 0, 0 } },
			Jaw = { { 0, -2, 0, 0 }, { 0.5, -4, 0, 0 }, { 0.96, -26, 0, 0, e = "out" }, { 1.1, -10, 0, 0 }, { 1.34, -40, 0, 0, e = "out" }, { 1.7, -14, 0, 0 }, { 2.0, -34, 0, 0, e = "out" }, { 2.3, -12, 0, 0 }, { 2.5, -36, 0, 0, e = "out" }, { 2.9, -12, 0, 0 }, { 3.12, -46, 0, 0, e = "out" }, { 3.65, -42, 0, 0 }, { 3.9, -3, 0, 0 } },
		}, 1, {
			{ 0, 58, 26, 30, -10 }, { 0.5, 58, 26, 30, -10 }, { 0.78, 52, 20, 34, 0 }, { 0.96, 20, 44, 84, 0, e = "out" }, { 1.3, 30, 60, 90, 0 }, { 1.78, 172, 12, 36, 0 }, { 2.0, 82, 4, 6, 0, e = "in" }, { 2.16, 80, 4, 8, 0 }, { 2.4, 30, 34, 60, 0 }, { 2.64, 60, 24, 60, 0 },
			{ 2.94, 170, 10, 40, 0 }, { 3.1, 84, 8, 4, 0, e = "in" }, { 3.24, 80, 10, 8, 0 }, { 3.5, -10, 62, 60, 0 }, { 3.7, -8, 60, 58, 0 }, { 3.9, 6, 12, 24, 4 },
		}), -1, {
			{ 0, 58, 26, 30, -10 }, { 0.62, 58, 26, 30, -10 }, { 0.92, 52, 20, 34, 0 }, { 1.12, 20, 44, 84, 0, e = "out" }, { 1.3, 30, 60, 90, 0 }, { 2.0, 0, 44, 60, 0 }, { 2.14, 70, 30, 60, 0 }, { 2.34, 172, 12, 36, 0 }, { 2.5, 84, 4, 6, 0, e = "in" }, { 2.66, 80, 4, 8, 0 },
			{ 2.94, 170, 10, 40, 0 }, { 3.1, 84, 8, 4, 0, e = "in" }, { 3.24, 80, 10, 8, 0 }, { 3.5, -10, 62, 60, 0 }, { 3.7, -8, 60, 58, 0 }, { 3.9, 6, 12, 24, 4 },
		}),
	}, { LegL = { { 0, -0.4, 0, -0.3 }, { 3.5, -0.4, 0, -0.3 }, { 3.9, 0, 0, 0 } }, LegR = { { 0, 0.4, 0, -0.3 }, { 3.5, 0.4, 0, -0.3 }, { 3.9, 0, 0, 0 } } })

	clip("hurt", {
		length = 0.55, fade = 0.04, faces = { { 0, "hurt" } }, cues = { { 0, "growl" } },
		keys = arms({
			Hips = { { 0, -4, 0, 0, y = -0.22 }, { 0.1, 6, 6, 3, y = -0.4, z = 0.25, e = "out" }, { 0.55, -4, 0, 0, y = -0.22 } }, Chest = { { 0, -8, 0, 0 }, { 0.1, 12, 14, 5, e = "out" }, { 0.55, -8, 0, 0 } },
			Neck = { { 0, 4, 0, 0 }, { 0.1, -10, 14, 0, e = "out" }, { 0.55, 4, 0, 0 } }, Head = { { 0, 6, 0, 0 }, { 0.1, -12, 16, 8, e = "out" }, { 0.55, 6, 0, 0 } }, Jaw = { { 0, -3, 0, 0 }, { 0.1, -22, 0, 0, e = "out" }, { 0.55, -3, 0, 0 } },
		}, { hang(0), { 0.12, -14, 34, 40, 0, e = "out" }, hang(0.55) }),
	})
	-- it goes down on its knees, then on its fists, and then it is a hill again
	clip("fall", {
		length = 2.0, hold = true, fade = 0.06, faces = { { 0, "hurt" }, { 1.3, "blink" } }, cues = { { 0.05, "growl" }, { 0.5, "stones" }, { 1.0, "grind" } },
		keys = arms({
			Hips = { { 0, -4, 0, 0, y = -0.22 }, { 0.28, 8, 0, 4, y = -0.3, z = 0.3 }, { 0.62, -14, 0, 2, y = -1.25, e = "in" }, { 1.05, -32, 0, 0, y = -1.3, z = -0.2, e = "in" }, { 1.3, -30, 0, 0, y = -1.28, z = -0.2 }, { 2.0, -30, 0, 0, y = -1.36, z = -0.2 } },
			Waist = { { 0, 0, 0, 0 }, { 1.05, -10, 0, 0 }, { 2.0, -14, 0, 0 } }, Chest = { { 0, -8, 0, 0 }, { 0.28, 14, 0, -4 }, { 0.62, -10, 0, 0 }, { 1.05, -40, 0, 0, e = "in" }, { 1.25, -36, 0, 0 }, { 2.0, -44, 0, 0 } },
			Neck = { { 0, 4, 0, 0 }, { 0.3, 14, 0, 0 }, { 1.05, -6, 0, 0 }, { 2.0, -24, 0, 0 } }, Head = { { 0, 6, 0, 0 }, { 0.3, 18, 0, 0 }, { 1.05, -10, 0, 0 }, { 2.0, -28, 8, 0 } }, Jaw = { { 0, -3, 0, 0 }, { 0.2, -30, 0, 0 }, { 1.2, -10, 0, 0 }, { 2.0, -2, 0, 0 } },
		}, { hang(0), { 0.3, -20, 46, 40, 0 }, { 0.62, 30, 24, 30, 0 }, { 1.05, 62, 20, 12, 0, e = "in" }, { 2.0, 60, 26, 30, -10 } }),
	}, { LegL = { { 0, 0, 0, 0 }, { 0.62, -0.3, 0, 0.5 }, { 2.0, -0.3, 0, 0.6 } }, LegR = { { 0, 0, 0, 0 }, { 0.62, 0.3, 0, 0.5 }, { 2.0, 0.3, 0, 0.6 } } })
	-- two blows on its own chest like on an anvil, then both arms go up and the chains fly
	clip("happy", {
		length = 2.9, fade = 0.1, faces = { { 0, "angry" }, { 1.0, "happy" } }, waves = { { "Jaw", "rx", 1.4, 0.11 } }, cues = { { 0.34, "fist" }, { 0.74, "fist" }, { 1.2, "roar" }, { 1.24, "chains" }, { 2.3, "step" } },
		keys = arm(arm({
			Hips = { { 0, -4, 0, 0, y = -0.22 }, { 0.34, 0, -8, 0, y = -0.3 }, { 0.74, 0, 8, 0, y = -0.3 }, { 1.0, -8, 0, 0, y = -0.6 }, { 1.25, 6, 0, 0, y = 0.0, e = "back" }, { 2.1, 6, 0, 0, y = 0.0 }, { 2.36, -6, 0, 0, y = -0.45, e = "in" }, { 2.9, -4, 0, 0, y = -0.22 } },
			Chest = { { 0, -8, 0, 0 }, { 0.18, 6, 16, 0 }, { 0.34, 8, -8, 0, e = "in" }, { 0.56, 6, -16, 0 }, { 0.74, 8, 8, 0, e = "in" }, { 1.0, -16, 0, 0 }, { 1.25, 22, 0, 0, e = "back" }, { 2.1, 20, 0, 0 }, { 2.36, -14, 0, 0, e = "in" }, { 2.9, -8, 0, 0 } },
			Neck = { { 0, 4, 0, 0 }, { 1.0, -8, 0, 0 }, { 1.25, 14, 0, 0 }, { 2.1, 14, 0, 0 }, { 2.9, 4, 0, 0 } }, Head = { { 0, 6, 0, 0 }, { 0.34, -6, 0, 0 }, { 1.0, -14, 0, 0 }, { 1.25, 24, 0, 0 }, { 2.1, 22, 0, 0 }, { 2.9, 6, 0, 0 } },
			Jaw = { { 0, -3, 0, 0 }, { 1.0, -4, 0, 0 }, { 1.24, -44, 0, 0, e = "out" }, { 2.05, -40, 0, 0 }, { 2.3, -4, 0, 0 }, { 2.9, -3, 0, 0 } },
		}, 1, { hang(0), { 0.16, 30, 48, 70, 0 }, { 0.34, 46, 2, 104, 44, e = "in" }, { 0.56, 26, 44, 60, 0 }, { 0.74, 24, 40, 50, 0 }, { 1.0, 30, 20, 50, 0 }, { 1.25, 164, 26, 24, 0, e = "back" }, { 2.1, 160, 28, 26, 0 }, { 2.36, 20, 18, 20, 0, e = "in" }, hang(2.9) }), -1, { hang(0), { 0.34, 24, 40, 50, 0 }, { 0.56, 30, 48, 70, 0 }, { 0.74, 46, 2, 104, 44, e = "in" }, { 1.0, 30, 20, 50, 0 }, { 1.25, 164, 26, 24, 0, e = "back" }, { 2.1, 160, 28, 26, 0 }, { 2.36, 20, 18, 20, 0, e = "in" }, hang(2.9) }),
	})
	-- a fist comes out of the ground, then another one, and they pull the rest up
	clip("appear", {
		length = 2.4, faces = { { 0, "angry" }, { 1.9, "open" } }, cues = { { 0.1, "rumble" }, { 0.42, "fist" }, { 0.66, "fist" }, { 0.9, "grind" }, { 1.5, "roar" } },
		keys = arm(arm({
			Hips = { { 0, 0, 0, 0, y = -9.2 }, { 0.3, 0, 0, 0, y = -6.6 }, { 0.8, -20, 0, 0, y = -6.0 }, { 1.4, -26, 0, 0, y = -0.7, e = "out" }, { 1.62, 4, 0, 0, y = -0.1 }, { 2.0, 2, 0, 0, y = -0.2 }, { 2.4, -4, 0, 0, y = -0.22 } },
			Chest = { { 0, 0, 0, 0 }, { 0.8, -18, 0, 0 }, { 1.4, -26, 0, 0 }, { 1.64, 18, 0, 0, e = "back" }, { 2.0, 14, 0, 0 }, { 2.4, -8, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 1.4, 14, 0, 0 }, { 1.64, 12, 0, 0 }, { 2.4, 4, 0, 0 } }, Head = { { 0, 10, 0, 0 }, { 1.4, 16, 0, 0 }, { 1.64, 20, 0, 0 }, { 2.4, 6, 0, 0 } }, Jaw = { { 0, -3, 0, 0 }, { 1.45, -6, 0, 0 }, { 1.62, -42, 0, 0, e = "out" }, { 2.0, -34, 0, 0 }, { 2.4, -3, 0, 0 } },
		}, 1, { { 0, 178, 6, 4, 0 }, { 0.3, 178, 6, 4, 0 }, { 0.44, 120, 10, 30, 0, e = "in" }, { 0.8, 116, 14, 40, 0 }, { 1.4, 30, 26, 24, 0 }, { 1.64, -16, 56, 50, 0 }, { 2.0, -10, 50, 46, 0 }, { 2.4, 6, 12, 24, 4 } }), -1, { { 0, 178, 6, 4, 0 }, { 0.52, 178, 6, 4, 0 }, { 0.68, 120, 10, 30, 0, e = "in" }, { 0.8, 116, 14, 40, 0 }, { 1.4, 30, 26, 24, 0 }, { 1.64, -16, 56, 50, 0 }, { 2.0, -10, 50, 46, 0 }, { 2.4, 6, 12, 24, 4 } }),
	}, {
		LegL = { { 0, -0.1, 0, 0.2, free = 1 }, { 1.3, -0.1, 0.4, 0.2, free = 1 }, { 1.42, 0, 0, 0, free = 0 }, { 2.4, 0, 0, 0 } },
		LegR = { { 0, 0.1, 0, 0.2, free = 1 }, { 1.3, 0.1, 0.4, 0.2, free = 1 }, { 1.42, 0, 0, 0, free = 0 }, { 2.4, 0, 0, 0 } },
	})

	-- ───── what is round it ─────
	s:aura(function(d, t, c)
		local gone = c.clip("fall")
		local power = c.power * (1 - (if gone then Ease.at(gone, 0.4, 1.6) else 0))
		if power < 0.03 then
			return
		end
		local when = Grim.when
		-- after a roar it burns brighter, and it stays like that until the blow is done
		local rage = math.max(when(c, "attack", 0.2, 0.45, 0.8, 1.2), when(c, "special", 0.3, 0.46, 1.9, 2.5), when(c, "ultimate", 0.9, 1.3, 3.6, 3.9), when(c, "happy", 1.1, 1.3, 2.1, 2.7), when(c, "appear", 1.45, 1.65, 1.9, 2.4))
		local crater: CFrame = c.socket("Crater")
		local n = if d.low then 1 elseif rage > 0.2 then 6 else 3
		for i = 1, n do
			local own = t * (1.1 + 0.17 * i) + i * 0.41
			local a = i * 2.4
			local foot = (crater * CFrame.new(0.42 * math.sin(a), -0.2, 0.42 * math.cos(a))).Position
			Blaze.tongue(d, foot, UP + Vector3.new(0.3 * math.sin(a), 0, 0.3 * math.cos(a)), (1.5 + 3.6 * rage) * power, own % 1, t, i * 5 + math.floor(own) * 3, TONE, d.low or i > 3)
		end
		d:emit("soot", crater * CFrame.new(0, 0.6, 0), Vector3.new(0.9, 0.4, 0.9), 0.9 + 0.8 * rage, (0.55 + 0.9 * rage) * power)
		d:emit("embers", crater, Vector3.new(1.2, 0.6, 1.2), 0.8, (0.6 + 1.6 * rage) * power)
		-- the furnace door
		local heart: Vector3 = c.socket("Heart").Position
		for i = 1, if d.low then 1 elseif rage > 0.2 then 4 else 2 do
			local own = t * 1.5 + i * 0.37
			local front = (c.bone("Chest") :: CFrame).LookVector
			Blaze.tongue(d, heart - UP * 0.3 - front * 0.25, UP * 1.2 + front * 0.35, (0.9 + 1.5 * rage) * power, own % 1, t, i * 7 + math.floor(own) * 2, TONE, true)
		end
		d:light(heart, TONE.glow, 11 + 8 * rage, (0.7 + 0.7 * rage) * power)
		-- it leaks
		for i = 1, if d.low then 1 else 3 do
			local own = t * 0.7 + i * 0.37
			local x = own % 1
			local from = (c.bone(if i % 2 == 0 then "ArmLb" else "ArmRb") :: CFrame).Position
			if i == 3 then
				from = heart - UP * 0.8
			end
			local floor = c.root.Position.Y
			local y = from.Y - 0.5 - 14 * x * x
			if y > floor then
				d:ball(Vector3.new(from.X, y, from.Z), Vector3.new(0.17, 0.3, 0.17), TONE.shine[1], 1)
			end
		end
		-- the ground jumps when a foot comes down
		local W2 = 0.85
		local step = if c.clip("walk") then c.clip("walk") % W2 elseif c.clip("run") then (c.clip("run") + 0.42) % 0.48 else nil
		if step and not d.low then
			local x = step / 0.42
			if x < 1 then
				local root: CFrame = c.root
				for i = 1, 8 do
					local a = i * 2.4 + math.floor(t / W2) * 1.3
					local r = 2.6 + 2.4 * Ease.rand(i * 3.7)
					local high = (0.5 + 0.8 * Ease.rand(i)) * 4 * x * (1 - x)
					local size = 0.18 + 0.2 * Ease.rand(i * 1.9)
					d:box(CFrame.new(root.Position + Vector3.new(r * math.cos(a), high + size * 0.4, r * math.sin(a))) * CFrame.Angles(x * 5 + i, i, x * 3), Vector3.one * size, if i % 3 == 0 then ASHEN else STONE, 1, "slate")
				end
				d:emit("dust", CFrame.new(root.Position + UP * 0.2), Vector3.new(5, 0.3, 5), 1, 1.2 * (1 - x))
			end
		end
		-- where it comes out of the ground, and where it lies down again
		local now = c.clip("appear")
		if now and now < 2 then
			local open = Ease.outCubic(Ease.at(now, 0.05, 0.7)) * (1 - Ease.at(now, 1.5, 2))
			Blaze.veins(d, c.root.Position + UP * 0.06, 6.5, 1.3 * open, { arms = if d.low then 4 else 7, steps = 3, seed = 6, heat = 1, t = t, tone = TONE, bare = d.low })
			d:emit("dust", CFrame.new(c.root.Position + UP * 0.3), Vector3.new(6, 0.5, 6), 1.6, 3 * open)
			for i = 1, if d.low then 3 else 9 do
				local a = i / 9 * 6.283
				local up = Ease.outCubic(Ease.at(now, 0.24 + 0.02 * i, 0.5 + 0.02 * i)) * (1 - Ease.at(now, 1.5, 2))
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				local cf = CFrame.lookAt(c.root.Position + out * (3.1 + 0.5 * (i % 2)), c.root.Position) * CFrame.Angles(math.rad(-34 * up), 0, 0)
				d:box(cf * CFrame.new(0, 1.1 * up - 0.9, 0), Vector3.new(1.7, 1.9, 0.5), STONE, 1, "basalt")
			end
		end
	end)
	Tier(s, "legendary", { wide = 3.6, tall = 7.6 })
end
