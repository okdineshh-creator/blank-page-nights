--!strict
-- Edgewise: a duelist cut out of one sheet of black and red paper with gold on every edge, and two-faced:
-- the front smiles coldly, the back is a snarling mask. Seen from the side he is only a line.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parent.Knights.Parts.moves)
local Human = require(script.Parent.Parent.Knights.Parts.human)

local Ease = Kit.Ease
local PAPER, RED, TEAL = Color3.fromHex("E6D6B0"), Color3.fromHex("A8323E"), Color3.fromHex("3F848C")

return function(s: Kit.Builder)
	s:palette({
		skin = "D8C2A4", shade = "7D6450", fold = "B79C7E", parch = "C2B088", red = "7C2230", redDeep = "4A131C", mask = "8E2A36", teal = "2A4C55", tealDeep = "152A30",
		gold = "A8803F", steel = "9AA2B2", ink = "17131C", hair = "2B1D26", glow = "FFDC98", eye = "D9A441",
	})
	s.info.height, s.info.radius = 11, 2.4

	-- one sheet with a different colour on each side
	local function sheet(bone: string, a: { number }, b: { number }, c: { number }, front: string, back: string, opts: any?)
		s:tri(bone, { a[1], a[2], -0.06 }, { b[1], b[2], -0.06 }, { c[1], c[2], -0.06 }, 0.1, front, opts)
		s:tri(bone, { a[1], a[2], 0.06 }, { b[1], b[2], 0.06 }, { c[1], c[2], 0.06 }, 0.1, back, { d = 2 })
	end
	-- gold leaf along a cut
	local function edge(bone: string, a: { number }, b: { number }, wide: number, detail: number?)
		s:tube(bone, { { a[1], a[2], 0 }, { b[1], b[2], 0 } }, wide, wide * 0.6, "gold", { mat = "metal", d = detail or 1 })
	end

	s:bone("Hips", "Root", { 0, 4.8, 0 })
	s:bone("Chest", "Hips", { 0, 0.4, 0 })
	s:bone("Neck", "Chest", { 0, 2.95, 0 })
	s:bone("Head", "Neck", { 0, 0.3, 0 })

	-- coat: shoulders like blades, a waist like a needle, a skirt that flares again
	sheet("Chest", { -1.42, 2.9 }, { 1.42, 2.9 }, { 0, -0.7 }, "teal", "red")
	sheet("Hips", { 0, 1.3 }, { -1.1, -0.9 }, { 1.1, -0.9 }, "tealDeep", "redDeep")
	s:tri("Chest", { -0.42, 2.94, -0.13 }, { 0.42, 2.94, -0.13 }, { 0, 0.5, -0.13 }, 0.06, "parch")
	s:mirror(function(side)
		s:tri("Chest", { side * 1.36, 2.92, -0.17 }, { side * 0.36, 2.94, -0.17 }, { side * 0.06, 0.3, -0.17 }, 0.06, "tealDeep")
		edge("Chest", { side * 0.38, 2.94 }, { side * 0.05, 0.2 }, 0.32)
		s:tri("Chest", { side * 1.3, 2.7, 0.13 }, { side * 0.16, 2.8, 0.13 }, { side * 0.1, 0.8, 0.13 }, 0.06, "redDeep", { d = 2 })
		-- collar in two points that frame the jaw
		sheet("Neck", { side * 0.18, -0.1 }, { side * 1.12, 1.2 }, { side * 0.9, -0.16 }, "tealDeep", "redDeep")
		edge("Neck", { side * 0.2, -0.06 }, { side * 1.12, 1.2 }, 0.13)
		-- the hem is cut like the teeth of a saw
		for i, p in { { 0.0, 0.56, -1.7 }, { 0.5, 1.1, -2.0 } } do
			sheet("Hips", { side * p[1], -0.88 }, { side * p[2], -0.88 }, { side * (p[2] - 0.02), p[3] }, if i == 1 then "teal" else "tealDeep", if i == 1 then "red" else "redDeep")
		end
		-- cut-out diamonds let the light through
		s:box("Chest", { 0.16, 0.16, 0.36 }, { side * 0.74, 2.0, 0 }, "glow", { mat = "neon", rot = { 0, 0, 45 }, d = 2, shadow = false })
	end)
	for i = 1, 3 do
		s:cyl("Chest", 0.15, 0.3, { 0, 2.1 - i * 0.52, -0.1 }, "gold", { mat = "metal", rot = { 90, 0, 0 }, d = if i == 1 then 2 else 3 })
	end
	s:box("Hips", { 0.84, 0.24, 0.32 }, { 0, 0.55, 0 }, "ink")
	s:box("Hips", { 0.36, 0.36, 0.4 }, { 0, 0.55, 0 }, "gold", { mat = "metal", rot = { 0, 0, 45 } })
	-- cravat: two folds with a wax seal
	s:tri("Neck", { -0.36, 0.05, -0.2 }, { 0.36, 0.05, -0.2 }, { 0.06, -0.9, -0.24 }, 0.08, "parch")
	s:cyl("Neck", 0.24, 0.1, { 0.02, -0.14, -0.28 }, "mask", { rot = { 90, 0, 0 }, d = 2 })
	s:box("Neck", { 0.42, 0.7, 0.16 }, { 0, 0.1, 0 }, "fold")

	-- coat tails, two long blades of paper that lag behind
	s:mirror(function(side, L)
		local tails = s:chain("Tail" .. L, "Hips", 3, { side * 0.72, -0.8, 0.14 }, { side * 0.12, -1.15, 0 }, { 0, 0, side * 7 })
		sheet(tails[1], { side * -0.5, 0.3 }, { side * 0.5, 0.1 }, { side * 0.62, -1.2 }, "teal", "red")
		sheet(tails[1], { side * -0.5, 0.3 }, { side * 0.62, -1.2 }, { side * -0.42, -1.2 }, "teal", "red")
		sheet(tails[2], { side * -0.54, 0 }, { side * 0.52, 0 }, { side * 0.6, -1.5 }, "teal", "red")
		sheet(tails[3], { side * -0.3, 0.5 }, { side * 0.46, 0.0 }, { side * 0.42, -1.5 }, "tealDeep", "redDeep")
		s:box(tails[2], { 0.18, 0.18, 0.26 }, { side * 0.16, -0.36, 0 }, "glow", { mat = "neon", rot = { 0, 0, 45 }, d = 2, shadow = false })
		edge(tails[1], { side * 0.5, 0.1 }, { side * 0.62, -1.2 }, 0.12, 2)
		edge(tails[2], { side * 0.5, 0 }, { side * 0.6, -1.5 }, 0.12, 2)
		s:sway(tails, { stiff = 60, damp = 5, lift = 60, wind = 5 })
	end)

	s:mirror(function(side, L)
		-- three leaves of gold paper over the shoulder, each sharper than the last
		s:bone("Arm" .. L, "Chest", { side * 1.42, 2.62, 0 }, { 0, 0, side * 14 })
		local arm = "Arm" .. L
		sheet(arm, { side * -0.46, 0.3 }, { side * 1.4, 0.92 }, { side * 0.3, -0.36 }, "tealDeep", "redDeep")
		s:tri(arm, { side * -0.3, 0.02, -0.15 }, { side * 1.14, 0.3, -0.15 }, { side * 0.3, -0.66, -0.15 }, 0.08, "teal")
		s:tri(arm, { side * -0.1, -0.26, -0.2 }, { side * 0.86, -0.24, -0.2 }, { side * 0.24, -0.96, -0.2 }, 0.08, "tealDeep", { d = 2 })
		edge(arm, { side * -0.46, 0.32 }, { side * 1.42, 0.94 }, 0.16)
		edge(arm, { side * 1.36, 0.88 }, { side * 0.3, -0.38 }, 0.12, 2)
		s:box(arm, { 0.42, 1.8, 0.12 }, { side * 0.06, -0.98, -0.04 }, "teal")
		s:box(arm, { 0.42, 1.8, 0.1 }, { side * 0.06, -0.98, 0.06 }, "red", { d = 2 })
		s:bone("Fore" .. L, arm, { side * 0.06, -1.86, 0 }, { 34, 0, side * -8 })
		local fore = "Fore" .. L
		s:cyl(fore, 0.32, 0.36, { 0, 0, 0 }, "gold", { mat = "metal", rot = { 90, 0, 0 }, d = 2 })
		s:box(fore, { 0.36, 1.5, 0.16 }, { 0, -0.76, 0 }, "ink")
		-- a gauntlet folded out of gold card
		s:tri(fore, { side * -0.5, -0.5, 0 }, { side * 0.5, -0.5, 0 }, { 0, -1.72, 0 }, 0.24, "tealDeep")
		s:tri(fore, { side * 0.1, -0.56, 0 }, { side * 0.5, -0.5, 0 }, { side * 0.86, -0.02, 0 }, 0.16, "gold", { mat = "metal" })
		s:bone("Hand" .. L, fore, { 0, -1.72, 0 })
		s:ball("Hand" .. L, { 0.44, 0.52, 0.28 }, { 0, 0, 0 }, "ink")
		s:ball("Hand" .. L, { 0.18, 0.42, 0.2 }, { side * -0.2, -0.06, -0.06 }, "ink", { rot = { 0, 0, side * 24 }, d = 2 })

		-- long legs, boots with a turned cuff and a heel
		s:bone("Leg" .. L, "Hips", { side * 0.46, -0.35, 0 }, { 0, 0, side * 3 })
		s:tri("Leg" .. L, { side * -0.34, 0.1, 0 }, { side * 0.4, 0.1, 0 }, { side * 0.04, -2.6, 0 }, 0.2, "ink")
		s:box("Leg" .. L, { 0.34, 1.6, 0.16 }, { 0, -1.3, 0 }, "ink")
		s:bone("Shin" .. L, "Leg" .. L, { 0, -2.05, 0 }, { 0, 0, side * -3 })
		s:tri("Shin" .. L, { side * -0.42, 0.36, 0 }, { side * 0.5, 0.5, 0 }, { 0, -2.05, 0 }, 0.24, "tealDeep")
		s:box("Shin" .. L, { 0.24, 1.7, 0.2 }, { 0, -1.1, 0 }, "tealDeep")
		s:tri("Shin" .. L, { side * -0.5, 0.34, 0 }, { side * 0.6, 0.52, 0 }, { side * 0.06, -0.26, 0 }, 0.3, "red")
		edge("Shin" .. L, { side * -0.5, 0.36 }, { side * 0.62, 0.54 }, 0.13)
		s:bone("Foot" .. L, "Shin" .. L, { 0, -1.95, 0 })
		s:tri("Foot" .. L, { side * -0.24, 0.36, 0 }, { side * -0.3, -0.42, 0 }, { side * 1.3, -0.42, 0 }, 0.28, "ink")
		s:box("Foot" .. L, { 0.36, 0.56, 0.24 }, { side * -0.06, 0.06, 0 }, "ink")
		s:tri("Foot" .. L, { side * -0.2, 0.2, 0 }, { side * -0.2, -0.02, 0 }, { side * -0.86, 0.2, 0 }, 0.12, "gold", { mat = "metal", d = 2 })
	end)

	-- half a cape on one shoulder, cut into a lattice
	local cape = s:chain("Cape", "Chest", 4, { -1.5, 2.8, 0.24 }, { -0.12, -1.18, 0 }, { -8, 0, -12 })
	for i, name in cape do
		local w = 0.74 + i * 0.12
		for side = -1, 1, 2 do
			s:box(name, { 0.1, 1.24, 0.07 }, { side * w * 0.72, -0.58, 0 }, "gold", { mat = "metal", rot = { 0, 0, side * 4 } })
			s:box(name, { 0.17, 1.54, 0.06 }, { 0, -0.6, 0 }, if side > 0 then "red" else "redDeep", { rot = { 0, 0, side * (40 + i * 2) }, d = if i % 2 == 0 then 2 else 1 })
		end
		if i == 4 then
			s:tri(name, { -w * 0.8, -1.1, 0 }, { w * 0.8, -1.1, 0 }, { -0.1, -2.3, 0 }, 0.07, "redDeep")
			s:box(name, { 0.18, 0.18, 0.12 }, { -0.06, -1.44, 0 }, "glow", { mat = "neon", rot = { 0, 0, 45 }, d = 2, shadow = false })
		end
	end
	s:sway(cape, { stiff = 48, damp = 5, lift = 70, wind = 7 })

	-- the front face: planes of folded paper, a crease mended with gold leaf, a cold smile
	s:cyl("Head", 1.36, 0.16, { 0, 0.84, -0.03 }, "skin", { rot = { 90, 0, 0 } })
	s:tri("Head", { -0.64, 0.7, -0.05 }, { 0.64, 0.7, -0.05 }, { 0, -0.3, -0.05 }, 0.18, "skin")
	s:mirror(function(side)
		s:tri("Head", { side * 0.66, 0.86, -0.1 }, { side * 0.34, 0.5, -0.12 }, { side * 0.06, -0.24, -0.1 }, 0.1, if side > 0 then "fold" else "skin", { line = false })
	end)
	-- the nose is one fold, lit on one side
	s:tri("Head", { -0.03, 0.74, -0.15 }, { 0.03, 0.74, -0.15 }, { -0.13, 0.36, -0.3 }, 0.05, "skin", { line = false, on = "full" })
	s:tri("Head", { 0.03, 0.74, -0.15 }, { 0.13, 0.34, -0.16 }, { -0.1, 0.36, -0.28 }, 0.05, "shade", { line = false, on = "full" })
	Human.eyes(s, "Head", { 0.3, 0.72, -0.16 }, { 0.36, 0.17 }, { skin = "skin", shade = "shade", eye = "eye", brow = "hair", tilt = 13, on = "full" })
	s:tri("Head", { -0.18, 0.17, -0.19 }, { 0.28, 0.25, -0.19 }, { 0.03, 0.1, -0.19 }, 0.05, "ink", { face = "open|blink|hurt", d = 2, shadow = false, on = "full" })
	s:tri("Head", { -0.22, 0.2, -0.2 }, { 0.26, 0.24, -0.2 }, { 0.04, 0.02, -0.19 }, 0.05, "ink", { face = "angry|happy", d = 2, shadow = false, on = "full" })
	s:tube("Head", { { 0.44, 1.3, -0.16 }, { 0.3, 0.96, -0.2 }, { 0.4, 0.5, -0.17 }, { 0.2, 0.0, -0.17 } }, 0.05, 0.035, "gold", { mat = "metal", shadow = false, on = "full" })
	s:tube("Head", { { 0.36, 0.62, -0.17 }, { 0.58, 0.4, -0.15 } }, 0.04, 0.03, "gold", { mat = "metal", d = 2, shadow = false, on = "full" })
	s:mask("Head", { 1.3, 1.5, 0.24 }, { 0, 0.6, -0.1 }, { glow = "glow", drop = 0.02 })
	-- hair in long cut strands, one over the eye
	s:tri("Head", { -0.42, 1.44, -0.14 }, { -0.76, 1.1, -0.12 }, { -0.84, -0.36, -0.1 }, 0.14, "hair")
	s:tri("Head", { 0.42, 1.44, -0.14 }, { 0.74, 1.1, -0.12 }, { 0.74, -0.06, -0.1 }, 0.14, "hair")
	s:tri("Head", { -0.5, 1.44, -0.18 }, { -0.08, 1.46, -0.18 }, { -0.46, 0.62, -0.26 }, 0.06, "hair")
	s:tri("Head", { 0.06, 1.46, -0.18 }, { 0.56, 1.42, -0.18 }, { 0.6, 0.96, -0.24 }, 0.06, "hair", { d = 2 })

	-- the back face: a red mask with slits for eyes and far too many teeth
	s:cyl("Head", 1.4, 0.12, { 0, 0.84, 0.1 }, "mask", { rot = { 90, 0, 0 } })
	s:tri("Head", { -0.66, 0.7, 0.1 }, { 0.66, 0.7, 0.1 }, { 0, -0.34, 0.1 }, 0.14, "mask", { d = 2 })
	s:mirror(function(side)
		s:tri("Head", { side * 0.08, 0.72, 0.2 }, { side * 0.56, 1.06, 0.2 }, { side * 0.5, 0.78, 0.2 }, 0.08, "glow", { mat = "neon", shadow = false })
		s:tri("Head", { side * 0.04, 0.86, 0.2 }, { side * 0.66, 1.3, 0.2 }, { side * 0.6, 1.06, 0.2 }, 0.1, "redDeep")
		s:tri("Head", { side * 0.1, 0.5, 0.2 }, { side * 0.62, 0.68, 0.2 }, { side * 0.16, 0.3, 0.2 }, 0.08, "redDeep", { d = 2 })
	end)
	for i = -3, 3 do
		s:cone("Head", 0.075, 0.3 - math.abs(i) * 0.04, { i * 0.14, 0.32 + math.abs(i) * 0.05, 0.19 }, "parch", { rot = { 180, 0, 0 }, d = if i % 2 == 0 then 2 else 3, shadow = false })
	end

	-- hat: one side pinned up, the other pulled down over the eye
	s:bone("Hat", "Head", { 0, 1.3, 0 }, { 0, 0, -7 })
	s:tri("Hat", { -2.0, 0.7, 0 }, { 0.3, -0.12, 0 }, { 0.2, 0.32, 0 }, 0.34, "tealDeep")
	s:tri("Hat", { 1.76, -0.26, 0 }, { -0.5, -0.04, 0 }, { -0.3, 0.34, 0 }, 0.34, "tealDeep")
	s:tri("Hat", { -0.76, 0.18, 0 }, { 0.7, 0.18, 0 }, { -0.56, 1.1, 0 }, 0.28, "teal")
	s:tri("Hat", { 0.7, 0.18, 0 }, { -0.56, 1.1, 0 }, { 0.5, 0.94, 0 }, 0.28, "teal")
	s:box("Hat", { 1.44, 0.2, 0.36 }, { -0.02, 0.3, 0 }, "red")
	s:tube("Hat", { { -2.0, 0.7, 0 }, { 0.3, -0.12, 0 }, { 1.76, -0.26, 0 } }, 0.1, 0.1, "gold", { mat = "metal" })
	s:box("Hat", { 0.34, 0.34, 0.46 }, { -0.56, 0.36, 0 }, "gold", { mat = "metal", rot = { 0, 0, 45 }, d = 2 })
	local feather = s:chain("Feather", "Hat", 4, { -0.62, 0.44, 0.2 }, { 0, 0.78, 0 }, { 0, 0, 62 })
	for i, name in feather do
		local w = ({ 0.3, 0.44, 0.38, 0.26 })[i]
		s:tri(name, { 0, -0.12, 0 }, { -w, 0.55, 0 }, { 0, 1.05, 0 }, 0.1, "red")
		s:tri(name, { 0, -0.12, 0 }, { w * 0.7, 0.7, 0 }, { 0, 1.05, 0 }, 0.1, "redDeep", { d = 2 })
	end
	s:sway(feather, { stiff = 60, damp = 5, lift = 50, wind = 8, hang = 14 })

	-- a letter opener as long as he is tall, with a wax seal for a guard
	s:bone("Blade", "HandR", { 0, -0.1, -0.1 }, { 3, -15, -157.3 })
	s:tri("Blade", { -0.2, 0.7, 0 }, { 0.2, 0.7, 0 }, { 0.04, 6.4, 0 }, 0.12, "steel", { mat = "metal" })
	s:tri("Blade", { 0.08, 0.9, 0 }, { 0.21, 0.9, 0 }, { 0.05, 6.3, 0 }, 0.16, "glow", { mat = "neon", shadow = false })
	s:tri("Blade", { -0.72, 0.86, 0 }, { 0.72, 0.86, 0 }, { 0, 0.34, 0 }, 0.18, "gold", { mat = "metal" })
	s:cyl("Blade", 0.44, 0.3, { 0, 0.62, 0 }, "mask", { rot = { 90, 0, 0 } })
	s:cyl("Blade", 0.18, 1.0, { 0, -0.1, 0 }, "ink")
	s:box("Blade", { 0.26, 0.26, 0.2 }, { 0, -0.7, 0 }, "gold", { mat = "metal", rot = { 0, 0, 45 }, d = 2 })

	s:trail("Blade", { 0, 1.2, 0 }, { 0, 6.3, 0 }, "FFDC98")
	s:socket("Hand", "Blade", { 0, 6.1, 0 })
	s:socket("Mouth", "Head", { 0, 0.2, -0.4 })
	s:socket("Top", "Head", { 0, 2.8, 0 })

	-- ───── clips ─────
	-- he fences side-on, so nearly all of it happens in the plane of the paper
	local REST = {}
	local COCK = {
		Hips = { 0, 80, 0, 0, -0.7, 1.7 }, Chest = { 0, 0, 14 }, Head = { 0, -70, -10 }, ArmR = { 0, 0, 30 }, ForeR = { -34, 0, 118 }, Blade = { 7.7, -9.9, -104.2 },
		ArmL = { 0, 0, -92 }, ForeL = { -34, 0, -20 }, LegR = { 0, 0, 24 }, ShinR = { 0, 0, -38 }, FootR = { 0, 0, 14 }, LegL = { 0, 0, -22 }, ShinL = { 0, 0, 18 },
	}
	local LUNGE = {
		Hips = { 0, 80, 0, 0, -1.6, -2.8 }, Chest = { 0, 0, -14 }, Head = { 0, -70, 12 }, ArmR = { 0, 0, 88 }, ForeR = { -34, 0, 8 }, Blade = { -6.2, 1.4, -26.1 },
		ArmL = { 0, 0, -66 }, ForeL = { -34, 0, 0 }, LegR = { 0, 0, 68 }, ShinR = { 0, 0, -64 }, FootR = { 0, 0, -4 }, LegL = { 0, 0, -56 }, ShinL = { 0, 0, -4 }, FootL = { 0, 0, 52 },
	}
	local OVER = {
		Hips = { 0, 80, 0, 0, 0.4, 0.6 }, Chest = { 0, 0, 20 }, Head = { 0, -70, -14 }, ArmR = { 0, 0, 158 }, ForeR = { -34, 0, 34 }, Blade = { 9.7, -0.2, -1.9 },
		ArmL = { 0, 0, -40 }, ForeL = { -34, 0, -30 }, LegR = { 0, 0, 46 }, ShinR = { 0, 0, -70 }, LegL = { 0, 0, -10 },
	}
	local SLASH = {
		Hips = { 0, 80, 0, 0, -1.9, -2.6 }, Chest = { 0, 0, -26 }, Head = { 0, -70, 20 }, ArmR = { 0, 0, 44 }, ForeR = { -34, 0, 0 }, Blade = { -11.2, -0.3, 2.8 },
		ArmL = { 0, 0, -110 }, ForeL = { -34, 0, 0 }, LegR = { 0, 0, 74 }, ShinR = { 0, 0, -78 }, FootR = { 0, 0, 4 }, LegL = { 0, 0, -58 }, ShinL = { 0, 0, -8 }, FootL = { 0, 0, 58 },
	}
	local UPPER = {
		Hips = { 0, 70, 0, 0, -0.2, -1.2 }, Chest = { 0, 0, 14 }, Head = { 0, -60, -8 }, ArmR = { 0, 0, 140 }, ForeR = { -34, 0, 10 }, Blade = { -1.9, 0.5, -29.2 },
		ArmL = { 0, 0, -30 }, ForeL = { -34, 0, 0 }, LegR = { 0, 0, 34 }, ShinR = { 0, 0, -30 }, LegL = { 0, 0, -30 }, FootL = { 0, 0, 24 },
	}
	-- only a line: arms down, blade up
	local THIN = { Hips = { 0, 90, 0 }, Head = { 0, 0, 0 }, ArmR = { 0, 0, -10 }, ForeR = { -34, 0, 0 }, Blade = { 0, 0, -150 }, ArmL = { 0, 0, 8 }, ForeL = { -34, 0, 0 } }

	-- ───── animation ─────
	s:clip("idle", {
		length = 5, loop = true,
		waves = { { "Hips", "y", 0.07, 2.5 }, { "Chest", "rz", 1.6, 2.5, 0.2 }, { "ArmL", "rz", 3, 2.5, 0.4 }, { "Blade", "rz", 4, 2.5 }, { "Chest", "ry", 6, 5 } },
		keys = {
			-- blink, and he has turned. The other one has a look round. Blink
			Hips = { { 0, 0, 0, 0 }, { 2.5, 0, 0, 0 }, { 2.62, 0, 92, 0, e = "in" }, { 2.74, 0, 180, 0, e = "out" }, { 3.75, 0, 180, 0 }, { 3.87, 0, 270, 0, e = "in" }, { 4.0, 0, 360, 0, e = "back" }, { 4.01, 0, 0, 0, e = "hold" }, { 5, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.5, 0, 0, -6 }, { 1.4, 0, 0, -6 }, { 1.8, 0, 0, 5 }, { 2.5, 0, 0, 0 }, { 2.9, 0, 0, 18, e = "back" }, { 3.2, 0, 0, -18, e = "back" }, { 3.6, 0, 0, 0 }, { 5, 0, 0, 0 } },
			ArmL = { { 0, 0, 0, 0 }, { 1.4, 0, 0, 0 }, { 1.8, 0, 0, -40 }, { 2.4, 0, 0, 0 }, { 5, 0, 0, 0 } }, ForeL = { { 0, 0, 0, 0 }, { 1.4, 0, 0, 0 }, { 1.8, 0, 0, -88 }, { 2.4, 0, 0, 0 }, { 5, 0, 0, 0 } },
			Hat = { { 0, 0, 0, 0 }, { 1.8, 0, 0, 0 }, { 1.95, 0, 0, 12, e = "out" }, { 2.2, 0, 0, 0 }, { 5, 0, 0, 0 } },
		},
		faces = { { 0, "open" }, { 1.8, "happy" }, { 2.5, "open" } }, cues = { { 2.62, "flip" }, { 3.87, "flip" } },
	})
	-- a jointed puppet: every step turns him from one side to the other
	s:clip("walk", {
		length = 0.92, loop = true,
		keys = {
			LegL = { { 0, 34, 0, 0 }, { 0.46, -30, 0, 0 } }, LegR = { { 0, -30, 0, 0 }, { 0.46, 34, 0, 0 } },
			ShinL = { { 0, -6, 0, 0 }, { 0.46, -14, 0, 0 }, { 0.7, -58, 0, 0 } }, ShinR = { { 0, -14, 0, 0 }, { 0.23, -58, 0, 0 }, { 0.46, -6, 0, 0 } },
			ArmL = { { 0, -26, 0, -8 }, { 0.46, 34, 0, -8 } }, ArmR = { { 0, 18, 0, 10 }, { 0.46, -14, 0, 10 } },
		},
		waves = { { "Hips", "ry", 40, 0.92 }, { "Hips", "y", 0.2, 0.46, 0.2 }, { "Head", "ry", -36, 0.92 }, { "Chest", "rx", -9, 100, 0.25 }, { "Chest", "rz", 4, 0.92, 0.25 } },
		cues = { { 0.02, "step" }, { 0.48, "step" } },
	})
	-- a pirouette, a thrust, another pirouette, and the cut from above
	local thrust = Moves.poses({
		{ 0, REST }, { 0.36, Moves.with(COCK, { Hips = { 0, -280, 0, 0, -0.5, 1.2 } }), "out" }, { 0.87, Moves.with(COCK, { Hips = { 0, -280, 0, 0, -0.9, 2.1 } }) },
		{ 1.0, Moves.with(LUNGE, { Hips = { 0, -280, 0, 0, -1.6, -2.8 } }), "in" }, { 1.08, Moves.with(LUNGE, { Hips = { 0, -280, 0, 0, -1.8, -3.3 }, Chest = { 0, 0, -20 } }), "out" },
		{ 1.36, Moves.with(OVER, { Hips = { 0, 80, 0, 0, 1.0, 0.2 } }), "out" }, { 1.5, SLASH, "in" }, { 1.58, Moves.with(SLASH, { Chest = { 0, 0, -32 }, Hips = { 0, 80, 0, 0, -2.1, -2.9 } }), "out" }, { 1.78, SLASH }, { 2.2, REST }, { 2.4, REST },
	})
	s:clip("attack1", {
		length = 2.4, hit = 1, keys = thrust, faces = { { 0, "open" }, { 0.8, "angry" }, { 2.0, "open" } },
		cues = { { 0.05, "flip" }, { 0.2, "flip" }, { 0.95, "swing" }, { 1.0, "cut" }, { 1.2, "flip" }, { 1.45, "swing" }, { 1.5, "cut" } },
	})
	-- lies back like a drawn bow, then becomes one long blade and turns three quarters of a page
	local function wing(turn: number, y: number): any
		return {
			Hips = { 0, turn, 0, 0, y, 0 }, Chest = { 0, 0, -4 }, ArmR = { 0, 0, 74 }, ForeR = { -34, 0, 8 }, Blade = { 3.2, -0.6, -22 }, ArmL = { 0, 0, -78 }, ForeL = { -34, 0, -8 },
			LegR = { 0, 0, -4 }, LegL = { 0, 0, -44 }, ShinL = { 0, 0, 84 }, FootL = { 0, 0, -20 },
		}
	end
	local coil = { Hips = { 0, -112, 0, 0, -1.3, 0.4 }, Chest = { 8, -16, 6 }, Head = { 0, 70, 0 }, ArmR = { -20, 0, 60 }, ForeR = { -20, 0, 20 }, Blade = { 4, 0, -30 }, ArmL = { 60, 0, 30 }, ForeL = { 30, 0, 30 }, LegL = { 0, 0, -36 }, ShinL = { 0, 0, 52 }, LegR = { 0, 0, 30 }, ShinR = { 0, 0, -50 }, FootR = { 0, 0, 20 } }
	local page = Moves.poses({
		{ 0, REST }, { 0.34, coil, "out" }, { 0.87, Moves.with(coil, { Hips = { 0, -132, 0, 0, -1.7, 0.6 } }) }, { 1.0, wing(-45, 0.1), "in" }, { 1.8, wing(225, 0.7), "lin" },
		{ 2.02, wing(376, 0), "out" }, { 2.14, wing(360, 0) }, { 2.15, wing(0, 0), "hold" }, { 2.6, REST }, { 2.8, REST },
	})
	s:clip("attack2", {
		length = 2.8, hit = 1, keys = page, faces = { { 0, "angry" }, { 2.1, "happy" }, { 2.6, "open" } },
		cues = { { 0.1, "flip" }, { 0.95, "whoosh" }, { 1.0, "swing" }, { 1.4, "swing" }, { 1.8, "flip" } },
	})
	-- salutes, turns to a line, and is suddenly in six places, one after the other. The seventh cut comes from above
	local SALUTE = { ArmR = { 70, 0, -20 }, ForeR = { 60, 0, -20 }, Blade = { -23.9, 0.1, -0.7 }, ArmL = { 0, 0, 20 }, ForeL = { 0, 0, 60 }, Head = { -8, 0, 0 }, Chest = { 3, 0, 0 } }
	local rows: { any } = { { 0, REST }, { 0.26, SALUTE, "out" }, { 0.62, SALUTE }, { 0.87, Moves.with(THIN, { Hips = { 0, 90, 0, 0, 0.3, 0 } }), "in" }, { 0.96, Moves.with(THIN, { Hips = { 0, 90, 0, 0, 0.4, 0 } }) } }
	local places = { { -3.4, 0, -3 }, { 3.2, 1.6, -4 }, { -1, 3.2, -1 }, { 4.2, 0, 0 }, { -4.4, 1.2, -1 }, { 0.6, 0, -5 } }
	local cuts = { LUNGE, UPPER, SLASH, UPPER, LUNGE, SLASH }
	local BEAT = 0.4 -- seconds between two cuts, as in Content/Areas
	for i, p in places do
		local pose, at = cuts[i], 1 + (i - 1) * BEAT
		local side = if i % 2 == 0 then 1 else -1
		local function put(extra: number, lean: number): any
			return Moves.with(pose, { Hips = { 0, 80 + side * 24 + extra, 0, p[1], pose.Hips[5] + p[2], p[3] - 1.4 * lean }, Chest = { 0, 0, pose.Chest[3] * lean } })
		end
		table.insert(rows, { at - 0.03, put(0, 0.2), "hold" })
		table.insert(rows, { at + 0.08, put(side * 14, 1.3), "out" })
		if i < #places then -- only a line is left of him until the next cut
			table.insert(rows, { at + 0.2, put(side * 16, 1.4) })
			table.insert(rows, { at + 0.27, Moves.with(THIN, { Hips = { 0, 90, 0, p[1], 0.4, p[3] } }), "in" })
		end
	end
	local top = 1 + #places * BEAT
	for _, row in {
		{ top - 0.16, Moves.with(OVER, { Hips = { 0, 80, 0, 0, 6.2, 1.4 } }), "hold" }, { top - 0.1, Moves.with(OVER, { Hips = { 0, 80, 0, 0, 6.6, 1.4 } }) }, { top, SLASH, "in" }, { top + 0.08, Moves.with(SLASH, { Chest = { 0, 0, -36 }, Hips = { 0, 80, 0, 0, -2.3, -3 } }), "out" },
		{ top + 0.5, SLASH }, { top + 0.8, SALUTE, "back" }, { top + 1, SALUTE }, { top + 1.3, REST },
	} do
		table.insert(rows, row)
	end
	s:clip("attack3", {
		length = top + 1.3, hit = 1, keys = Moves.poses(rows), faces = { { 0, "open" }, { 0.6, "blink" }, { 0.9, "angry" }, { top + 0.7, "happy" }, { top + 1.2, "open" } },
		cues = { { 0.26, "tap" }, { 0.8, "flip" }, { 1.24, "flip" }, { 2.04, "flip" }, { 2.84, "flip" }, { top, "crash" } },
	})
	-- spins three times on one foot with the blade out, each time all the way round and faster than the eye
	local star: { any } = { { 0, REST }, { 0.42, coil, "out" }, { 1.22, Moves.with(coil, { Hips = { 0, -146, 0, 0, -1.7, 0.6 } }) } }
	for k = 0, 2 do
		local at, turn = 1.4 + k * 0.8, 360 * k
		table.insert(star, { at, wing(turn + 226, 0.2 + k * 0.3), "in" })
		table.insert(star, { at + 0.13, wing(turn + 262, 0.3 + k * 0.4), "out" })
		if k < 2 then
			table.insert(star, { at + 0.45, Moves.with(coil, { Hips = { 0, turn + 248, 0, 0, -1.5, 0.5 } }) })
			table.insert(star, { at + 0.63, Moves.with(coil, { Hips = { 0, turn + 214, 0, 0, -1.8, 0.6 } }) })
		end
	end
	for _, row in { { 3.5, Moves.with(wing(1080, 0.4), { Head = { 0, -20, 0 } }), "out" }, { 3.51, Moves.with(wing(0, 0.4), { Head = { 0, -20, 0 } }), "hold" }, { 3.8, SALUTE, "back" }, { 4, SALUTE }, { 4.3, REST } } do
		table.insert(star, row)
	end
	s:clip("attack4", {
		length = 4.3, hit = 1.4, keys = Moves.poses(star), faces = { { 0, "angry" }, { 3.6, "happy" }, { 4.2, "open" } },
		cues = { { 0.1, "flip" }, { 0.42, "breath" }, { 1.36, "whoosh" }, { 2.16, "whoosh" }, { 2.96, "whoosh" }, { 3.6, "tap" } },
	})
	-- a line comes down from the sky. It turns, and is the wrong one. It turns again, and bows
	local BOW = { Chest = { -34, 0, 0 }, Head = { -16, 0, 0 }, ArmR = { 0, 0, 70 }, ForeR = { -34, 0, 20 }, Blade = { 9.3, -1.6, -18.9 }, ArmL = { 60, 0, 40 }, ForeL = { 40, 0, 50 }, LegL = { 26, 0, 0 }, LegR = { -10, 0, 0 } }
	local GRIM = { Hips = { 0, 180, 0 }, Head = { 0, 0, 14 }, ArmR = { 0, 0, 54 }, ForeR = { -34, 0, 30 }, ArmL = { 0, 0, -54 }, ForeL = { -34, 0, -70 } }
	s:clip("intro", {
		length = 3.4, fade = 0,
		keys = Moves.poses({
			{ 0, Moves.with(THIN, { Hips = { 0, 90, 0, 0, 20, 0 } }) }, { 0.36, THIN, "in" }, { 0.44, Moves.with(THIN, { Hips = { 0, 90, 5, 0, 0.2, 0 } }) }, { 0.54, Moves.with(THIN, { Hips = { 0, 90, -4, 0, 0, 0 } }) }, { 0.64, THIN }, { 1.0, THIN },
			{ 1.14, GRIM, "back" }, { 1.4, Moves.with(GRIM, { Head = { 0, 0, -16 } }) }, { 1.7, Moves.with(GRIM, { Head = { 0, 0, 10 }, Hips = { 0, 180, 0, 0, 0, 0.8 } }) },
			{ 1.84, { Hips = { 0, 270, 0 } }, "in" }, { 1.98, { Hips = { 0, 360, 0 }, ArmR = { 0, 0, 60 }, ArmL = { 0, 0, -60 } }, "out" }, { 1.99, { ArmR = { 0, 0, 60 }, ArmL = { 0, 0, -60 } }, "hold" }, { 2.4, BOW, "out" }, { 2.9, BOW }, { 3.3, REST }, { 3.4, REST },
		}),
		faces = { { 0, "open" }, { 2.0, "happy" }, { 3.1, "open" } }, cues = { { 0.36, "cut" }, { 1.02, "flip" }, { 1.76, "flip" }, { 1.9, "flip" }, { 2.4, "whoosh" } },
	})
	-- the pleasant one is out of patience: he spins like a coin and lands on the other side
	s:clip("roar", {
		length = 2.2,
		keys = Moves.poses({
			{ 0, REST }, { 0.16, { Hips = { 0, -40, 0, 0, -0.9, 0 }, ArmR = { 0, 0, -10 }, ArmL = { 0, 0, 10 } }, "out" }, { 0.62, { Hips = { 0, 900, 0, 0, 1.4, 0 }, ArmR = { 0, 0, 20 }, ArmL = { 0, 0, -20 } }, "smooth" },
			{ 0.74, Moves.with(GRIM, { Hips = { 0, 900, 0, 0, -0.5, 1.4 }, Chest = { 12, 0, 0 }, Head = { 14, 0, 0 } }), "in" }, { 0.9, Moves.with(GRIM, { Hips = { 0, 900, 0, 0, 0, 1.2 }, ArmR = { 0, 0, 80 }, ArmL = { 0, 0, -80 }, Chest = { 16, 0, 0 }, Head = { 18, 0, 0 } }), "out" },
			{ 1.6, Moves.with(GRIM, { Hips = { 0, 900, 0, 0, 0, 1.2 }, ArmR = { 0, 0, 84 }, ArmL = { 0, 0, -84 }, Chest = { 16, 0, 0 }, Head = { 18, 0, 0 } }) }, { 1.8, { Hips = { 0, 1080, 0 } }, "back" }, { 1.81, REST, "hold" }, { 2.2, REST },
		}),
		waves = { { "Head", "rz", 5, 0.09 } }, cues = { { 0.2, "flip" }, { 0.32, "flip" }, { 0.44, "flip" }, { 0.56, "flip" }, { 0.76, "scream" }, { 1.7, "flip" } },
	})
	-- folds at the waist like a card that was hit, and springs back
	s:clip("stagger", {
		length = 1.1, fade = 0.03,
		keys = Moves.poses({
			{ 0, REST }, { 0.09, { Hips = { 10, 0, 0, 0, -0.2, 1.0 }, Chest = { 74, 0, 10 }, Head = { 40, 0, 0 }, ArmL = { 70, 0, -60 }, ArmR = { 70, 0, 60 }, LegL = { 24, 0, 0 }, LegR = { -14, 0, 0 } }, "out" },
			{ 0.32, { Hips = { 4, 0, 0, 0, -0.5, 1.4 }, Chest = { -58, 0, -8 }, Head = { -40, 0, 0 }, ArmL = { 40, 0, -20 }, ArmR = { 40, 0, 20 }, LegL = { 10, 0, 0 }, LegR = { -30, 0, 0 }, ShinR = { -20, 0, 0 } }, "in" },
			{ 0.5, { Hips = { 0, 0, 0, 0, 0, 1.0 }, Chest = { 34, 0, 0 }, Head = { 16, 0, 0 } } }, { 0.66, { Chest = { -20, 0, 0 }, Head = { -10, 0, 0 }, Hips = { 0, 0, 0, 0, 0, 0.6 } } }, { 0.8, { Chest = { 12, 0, 0 } } }, { 0.92, { Chest = { -6, 0, 0 } } }, { 1.1, REST },
		}),
		faces = { { 0, "hurt" }, { 0.9, "angry" } }, cues = { { 0.05, "crumple" }, { 0.32, "flip" } },
	})
	-- out of breath: he hangs over his own waist like a sheet on a line, and the hat goes round
	local HUNG = {
		Hips = { 0, 0, 0, 0, -1.2, 0.6 }, Chest = { -104, 0, 0 }, Head = { -34, 0, 0 }, ArmL = { 96, 0, 6 }, ArmR = { 96, 0, -6 }, ForeL = { 6, 0, 0 }, ForeR = { 6, 0, 0 }, Blade = { -70, 0, 0 },
		LegL = { 34, 0, -4 }, ShinL = { -62, 0, 0 }, LegR = { 30, 0, 4 }, ShinR = { -56, 0, 0 },
	}
	local function hang(sway: number, sink: number): any
		return Moves.with(HUNG, { Chest = { -104 - sink * 6, 0, sway }, Head = { -34 + sink * 10, 0, sway * 1.6 }, ArmL = { 96, 0, 6 + sway * 1.4 }, ArmR = { 96, 0, -6 + sway * 1.4 }, Hips = { 0, 0, 0, 0, -1.2 - 0.25 * sink, 0.6 } })
	end
	s:clip("tired", {
		length = 2.5, fade = 0.06,
		keys = Moves.poses({
			{ 0, REST }, { 0.12, { Chest = { 20, 0, 0 }, Head = { 18, 0, 0 }, ArmL = { 0, 0, -60 }, ArmR = { 0, 0, 60 } }, "out" }, { 0.34, hang(0, 1.4), "in" }, { 0.48, hang(4, -0.4), "out" },
			{ 0.8, hang(9, 1) }, { 1.12, hang(0, 0) }, { 1.44, hang(-9, 1) }, { 1.76, hang(0, 0) }, { 2, hang(5, 1.2) }, { 2.2, { Chest = { 24, 0, 0 }, Head = { 20, 0, 0 }, ArmL = { 0, 0, -50 }, ArmR = { 0, 0, 50 }, Hips = { 0, 0, 0, 0, 0.5, 0 } }, "back" }, { 2.5, REST },
		}),
		faces = { { 0, "hurt" }, { 2.1, "angry" } }, cues = { { 0.3, "crumple" }, { 0.8, "breath" }, { 1.44, "breath" }, { 2.1, "flip" } },
	})
	-- a cut runs across him. The top half slides off and floats down, the bottom half folds up
	s:clip("fall", {
		length = 3, hold = true,
		keys = {
			Chest = {
				{ 0, 0, 0, 0 }, { 0.12, 0, 0, 7, e = "out" }, { 0.5, 0, 0, 7 }, { 0.8, 0, 0, 13, x = -1.1, y = -0.5, e = "in" }, { 1.1, 14, 0, 24, x = -3.0, y = -1.2, z = 0.4 }, { 1.45, 46, 0, -16, x = -1.2, y = -2.4, z = 1.2 },
				{ 1.7, 60, 0, 18, x = -2.8, y = -3.2, z = 0.8 }, { 2.05, 76, 0, -10, x = -1.4, y = 0.5, z = 1.4 }, { 2.35, 88, 0, 4, x = -2.0, y = -0.35, z = 1.2 },
			},
			Hips = { { 0, 0, 0, 0 }, { 0.12, 0, 0, -3, e = "out" }, { 0.5, 0, 0, 0 }, { 1.7, 0, 0, 0 }, { 2.05, 0, 0, 0, y = -4.5 }, { 2.35, 0, 0, 0, y = -4.55 } },
			Head = { { 0, 0, 0, 0 }, { 0.3, -16, 0, 0 }, { 0.6, -16, 0, 0 }, { 0.8, 10, 0, 16 }, { 2.4, 0, 0, 10 } },
			ArmR = { { 0, 0, 0, 0 }, { 0.3, 30, 0, -30 }, { 0.8, 10, 0, 40 }, { 1.45, 0, 0, 100 }, { 2.3, 0, 0, 66 } }, ArmL = { { 0, 0, 0, 0 }, { 0.8, 0, 0, -40 }, { 1.45, 0, 0, -110 }, { 2.3, 0, 0, -70 } },
			Blade = { { 0, 0, 0, 0 }, { 0.6, 0, 0, 0 }, { 0.9, 0, 0, -60, y = -3, e = "in" }, { 1.1, 40, 0, -120, y = -9 }, { 1.2, 60, 0, -150, y = -11 } },
			LegL = { { 0, 0, 0, 0 }, { 1.4, 0, 0, 0 }, { 1.7, 26, 0, 0 }, { 2.05, 84, 0, -6 } }, ShinL = { { 0, 0, 0, 0 }, { 1.4, 0, 0, 0 }, { 1.7, -52, 0, 0 }, { 2.05, -166, 0, 0 } },
			LegR = { { 0, 0, 0, 0 }, { 1.4, 0, 0, 0 }, { 1.7, 24, 0, 0 }, { 2.05, 82, 0, 6 } }, ShinR = { { 0, 0, 0, 0 }, { 1.4, 0, 0, 0 }, { 1.7, -50, 0, 0 }, { 2.05, -164, 0, 0 } },
			Hat = { { 0, 0, 0, 0 }, { 0.8, 0, 0, 0 }, { 1.2, 0, 0, 40, x = 1.4, y = 1.6, e = "out" }, { 2.4, 0, 0, 10, x = 0.8, y = 1.4 } },
		},
		faces = { { 0, "hurt" }, { 0.5, "open" }, { 0.9, "hurt" }, { 2.3, "blink" } }, cues = { { 0.02, "cut" }, { 0.55, "crumple" }, { 1.9, "flip" }, { 2.3, "land" } },
	})
	Moves.settle(s)

	-- ───── aura: the air itself gets small cuts that open and close, and scraps snow down ─────
	s:aura(function(d, t, c)
		local p = c.power
		for i = 1, if c.low then 2 else 4 do
			local clock = t / 1.7 + i * 0.27
			local x, n = clock % 1, math.floor(clock) * 3.7 + i * 11
			local a = Ease.rand(n) * 2 * math.pi
			local cf = c.root * CFrame.Angles(0, a, 0) * CFrame.new(0, 2 + Ease.rand(n + 1) * 8, -2.8 - Ease.rand(n + 2) * 1.4) * CFrame.Angles(0, 0, (Ease.rand(n + 3) - 0.5) * 2.4)
			local grow = Ease.outCubic(math.min(1, x / 0.12)) * (1 - Ease.at(x, 0.5, 0.62))
			if grow > 0 then
				local gap = 0.34 * Ease.bump(math.clamp((x - 0.1) / 0.5, 0, 1))
				d:box(cf, Vector3.new(3.1 * grow, gap, 0.04), if i % 2 == 0 then RED else TEAL, 0.9 * p, "smooth")
				d:box(cf * CFrame.new(0, gap / 2, 0), Vector3.new(3.4 * grow, 0.07, 0.06), PAPER, p)
				d:box(cf * CFrame.new(0, -gap / 2, 0), Vector3.new(3.4 * grow, 0.07, 0.06), PAPER, p)
			end
		end
		for i = 1, if c.low then 5 else 11 do
			local x = (t * (0.13 + 0.05 * Ease.rand(i)) + Ease.rand(i * 3.3)) % 1
			local a = i * 2.4 + math.sin(t * 0.6 + i) * 0.5
			local r = 2.4 + 1.6 * Ease.rand(i * 5.1)
			local cf = c.root * CFrame.new(math.cos(a) * r + math.sin(t * 2 + i) * 0.4, 11 * (1 - x), math.sin(a) * r) * CFrame.Angles(math.sin(t * 2.4 + i) * 0.9, t + i, math.cos(t * 2 + i))
			d:box(cf, Vector3.new(0.42, 0.04, 0.3), if i % 3 == 0 then RED elseif i % 3 == 1 then PAPER else TEAL, Ease.bump(x) * p, "smooth")
		end
	end)
end
