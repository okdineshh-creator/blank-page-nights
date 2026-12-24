--!strict
-- Edgewise: a duelist cut out of paper. Held together by brass pins, dressed in folded tabs, and two-faced:
-- the front smiles in teal, the back grins in red. Seen from the side he is only a line.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parent.Knights.Parts.moves)

local Ease = Kit.Ease
local PAPER, RED, TEAL = Color3.fromHex("FFF6E2"), Color3.fromHex("D0313E"), Color3.fromHex("2E9A94")

return function(s: Kit.Builder)
	s:palette({
		skin = "F8DEC0", paper = "FFF6E2", red = "D0313E", redDeep = "8E1F36", teal = "2E9A94", tealDeep = "15545C",
		gold = "E2B04A", ink = "2B2140", hair = "7A2A30", glow = "FFE2A6", eye = "1F7F86", cheek = "EE8E7A",
	})
	s.info.height, s.info.radius = 11, 2.4

	-- a brass pin through a joint
	local function pin(bone: string, at: { number }, width: number)
		s:cyl(bone, width, 0.42, at, "gold", { mat = "metal", rot = { 90, 0, 0 }, d = 2 })
	end
	-- one sheet with a different colour on each side
	local function sheet(bone: string, a: { number }, b: { number }, c: { number }, front: string, back: string, opts: any?)
		s:tri(bone, { a[1], a[2], -0.06 }, { b[1], b[2], -0.06 }, { c[1], c[2], -0.06 }, 0.1, front, opts)
		s:tri(bone, { a[1], a[2], 0.06 }, { b[1], b[2], 0.06 }, { c[1], c[2], 0.06 }, 0.1, back, { d = 2 })
	end

	s:bone("Hips", "Root", { 0, 4.8, 0 })
	s:bone("Chest", "Hips", { 0, 0.4, 0 })
	s:bone("Neck", "Chest", { 0, 2.95, 0 })
	s:bone("Head", "Neck", { 0, 0.25, 0 })

	-- coat: wide shoulders, a waist like a needle, a skirt that flares again
	sheet("Chest", { -1.5, 2.95 }, { 1.5, 2.95 }, { 0, -0.75 }, "teal", "red")
	sheet("Hips", { 0, 1.35 }, { -1.35, -1.0 }, { 1.35, -1.0 }, "tealDeep", "redDeep")
	s:tri("Chest", { -0.72, 2.96, -0.13 }, { 0.72, 2.96, -0.13 }, { 0, 0.7, -0.13 }, 0.06, "paper")
	s:mirror(function(side)
		s:tri("Chest", { side * 1.5, 2.96, -0.16 }, { side * 0.5, 2.96, -0.16 }, { side * 0.12, 0.75, -0.16 }, 0.06, "tealDeep", { d = 2 })
		s:tri("Chest", { side * 1.36, 2.6, 0.13 }, { side * 0.2, 2.8, 0.13 }, { side * 0.12, 0.9, 0.13 }, 0.06, "redDeep", { d = 2 })
		-- the white tabs that hold paper clothes on a paper doll
		s:box("Chest", { 0.52, 0.5, 0.07 }, { side * 0.95, 3.1, -0.05 }, "paper", { rot = { -34, 0, side * 5 }, d = 2 })
		s:box("Hips", { 0.34, 0.46, 0.07 }, { side * 0.76, 0.45, -0.1 }, "paper", { rot = { 0, side * 34, side * -28 }, d = 2 })
		-- cut-out diamonds let the light through
		s:box("Hips", { 0.3, 0.3, 0.28 }, { side * 0.55, -0.42, 0 }, "glow", { mat = "neon", rot = { 0, 0, 45 }, d = 2, shadow = false })
	end)
	for i = 1, 3 do
		s:cyl("Chest", 0.2, 0.3, { 0, 2.0 - i * 0.62, -0.1 }, "gold", { mat = "metal", rot = { 90, 0, 0 }, d = if i == 1 then 2 else 3 })
	end
	s:box("Hips", { 1.02, 0.32, 0.34 }, { 0, 0.55, 0 }, "gold", { mat = "metal" })
	s:box("Hips", { 0.46, 0.5, 0.4 }, { 0, 0.55, 0 }, "ink", { rot = { 0, 0, 45 }, d = 2 })
	-- cravat: three folds of paper
	s:tri("Neck", { -0.5, 0.05, -0.2 }, { 0.5, 0.05, -0.2 }, { 0.08, -0.95, -0.24 }, 0.08, "paper")
	s:tri("Neck", { -0.34, 0.0, -0.28 }, { 0.38, -0.05, -0.28 }, { -0.12, -0.6, -0.32 }, 0.07, "glow", { d = 2 })
	s:box("Neck", { 0.52, 0.7, 0.16 }, { 0, 0.05, 0 }, "skin")
	-- collar standing up behind the jaw
	s:mirror(function(side)
		sheet("Neck", { side * 0.2, -0.1 }, { side * 1.15, 0.95 }, { side * 1.0, -0.1 }, "teal", "red")
	end)

	-- coat tails, two long blades of paper that lag behind
	s:mirror(function(side, L)
		local tails = s:chain("Tail" .. L, "Hips", 3, { side * 0.72, -0.8, 0.14 }, { side * 0.12, -1.15, 0 }, { 0, 0, side * 7 })
		s:box(tails[1], { 1.2, 1.6, 0.1 }, { side * 0.1, -0.42, -0.06 }, "teal", { rot = { 0, 0, side * 6 } })
		s:box(tails[1], { 1.2, 1.6, 0.1 }, { side * 0.1, -0.42, 0.06 }, "red", { rot = { 0, 0, side * 6 }, d = 2 })
		sheet(tails[2], { side * -0.45, 0 }, { side * 0.65, 0 }, { side * 0.55, -1.2 }, "teal", "red")
		sheet(tails[3], { side * -0.2, 0.5 }, { side * 0.46, 0.0 }, { side * 0.3, -1.3 }, "tealDeep", "redDeep")
		s:sway(tails, { stiff = 60, damp = 5, lift = 60, wind = 5 })
	end)

	s:mirror(function(side, L)
		-- leaf shaped shoulders over a brass pin
		s:bone("Arm" .. L, "Chest", { side * 1.42, 2.62, 0 }, { 0, 0, side * 14 })
		local arm = "Arm" .. L
		s:tri(arm, { side * -0.5, 0.35, -0.14 }, { side * 0.95, 0.72, -0.14 }, { side * 0.2, -0.75, -0.14 }, 0.1, "gold", { mat = "metal" })
		s:tri(arm, { side * -0.4, 0.3, 0.14 }, { side * 0.85, 0.62, 0.14 }, { side * 0.2, -0.7, 0.14 }, 0.1, "redDeep", { d = 2 })
		s:box(arm, { 0.6, 1.9, 0.1 }, { side * 0.06, -0.92, -0.04 }, "teal")
		s:box(arm, { 0.6, 1.9, 0.1 }, { side * 0.06, -0.92, 0.05 }, "red", { d = 2 })
		pin(arm, { side * 0.06, 0.02, 0 }, 0.34)
		s:bone("Fore" .. L, arm, { side * 0.06, -1.86, 0 }, { 34, 0, side * -8 })
		local fore = "Fore" .. L
		s:box(fore, { 0.46, 1.5, 0.14 }, { 0, -0.72, 0 }, "paper")
		s:tri(fore, { side * -0.62, -0.7, 0 }, { side * 0.62, -0.7, 0 }, { 0, -1.75, 0 }, 0.18, "gold", { mat = "metal" })
		pin(fore, { 0, 0, 0 }, 0.36)
		s:bone("Hand" .. L, fore, { 0, -1.72, 0 })
		s:ball("Hand" .. L, { 0.62, 0.66, 0.3 }, { 0, 0, 0 }, "ink")
		s:ball("Hand" .. L, { 0.24, 0.52, 0.24 }, { side * -0.26, -0.06, -0.06 }, "ink", { rot = { 0, 0, side * 24 }, d = 2 })

		-- legs like a jointed puppet, boots drawn from the side
		s:bone("Leg" .. L, "Hips", { side * 0.46, -0.35, 0 }, { 0, 0, side * 3 })
		s:box("Leg" .. L, { 0.7, 2.15, 0.16 }, { 0, -1.0, 0 }, "ink")
		pin("Leg" .. L, { 0, 0, 0 }, 0.36)
		s:bone("Shin" .. L, "Leg" .. L, { 0, -2.05, 0 }, { 0, 0, side * -3 })
		s:tri("Shin" .. L, { side * -0.62, 0.42, 0 }, { side * 0.62, 0.42, 0 }, { side * -0.02, -2.0, 0 }, 0.22, "tealDeep")
		s:box("Shin" .. L, { 1.3, 0.24, 0.28 }, { 0, 0.38, 0 }, "gold", { mat = "metal", rot = { 0, 0, side * 6 }, d = 2 })
		pin("Shin" .. L, { 0, 0, 0 }, 0.34)
		s:bone("Foot" .. L, "Shin" .. L, { 0, -1.95, 0 })
		s:tri("Foot" .. L, { side * -0.36, 0.4, 0 }, { side * -0.36, -0.42, 0 }, { side * 1.35, -0.42, 0 }, 0.24, "ink")
		s:box("Foot" .. L, { 0.7, 0.5, 0.2 }, { 0, 0.12, 0 }, "tealDeep", { d = 2 })
	end)

	-- half a cape on one shoulder, cut into a lattice
	local cape = s:chain("Cape", "Chest", 4, { -1.5, 2.8, 0.24 }, { -0.12, -1.18, 0 }, { -8, 0, -12 })
	for i, name in cape do
		local w = 0.85 + i * 0.12
		for edge = -1, 1, 2 do
			s:box(name, { 0.18, 1.24, 0.08 }, { edge * w * 0.72, -0.58, 0 }, "gold", { rot = { 0, 0, edge * 4 } })
			s:box(name, { 0.15, 1.6, 0.07 }, { 0, -0.6, 0 }, if edge > 0 then "teal" else "red", { rot = { 0, 0, edge * (42 + i * 2) }, d = 2 })
		end
		if i == 4 then
			s:tri(name, { -w * 0.8, -1.1, 0 }, { w * 0.8, -1.1, 0 }, { 0, -2.0, 0 }, 0.08, "gold")
		end
	end
	s:sway(cape, { stiff = 48, damp = 5, lift = 70, wind = 7 })

	-- the front face: a charming one
	s:cyl("Head", 2.02, 0.16, { 0, 0.92, -0.05 }, "skin", { rot = { 90, 0, 0 } })
	s:tri("Head", { -0.72, 0.36, -0.05 }, { 0.72, 0.36, -0.05 }, { 0, -0.42, -0.05 }, 0.16, "skin")
	s:eyes("Head", { 0.42, 0.98, -0.18 }, { 0.36, 0.52 }, "eye", { brow = "hair", tilt = 8, turn = 0, on = "full" })
	s:mask("Head", { 1.9, 1.9, 0.24 }, { 0, 0.86, -0.1 }, { glow = "glow", drop = 0.02 })
	s:mirror(function(side)
		s:ball("Head", { 0.36, 0.17, 0.06 }, { side * 0.68, 0.62, -0.16 }, "cheek", { d = 3, shadow = false, on = "full" })
		-- moustache and hair, all of it cut with small scissors
		s:cone("Head", 0.09, 0.8, { side * 0.04, 0.46, -0.18 }, "hair", { rot = { 0, 0, side * -70 }, d = 2, on = "full" })
		s:tri("Head", { side * 0.7, 1.7, -0.12 }, { side * 1.2, 1.3, -0.12 }, { side * 0.86, 0.1, -0.12 }, 0.14, "hair")
	end)
	s:cone("Head", 0.14, 0.56, { 0, 0.0, -0.17 }, "hair", { rot = { 180, 0, 0 }, d = 2 })
	s:tri("Head", { -0.7, 1.78, -0.16 }, { 0.5, 1.8, -0.16 }, { -0.62, 1.16, -0.2 }, 0.08, "hair")
	s:tri("Head", { 0.1, 1.8, -0.16 }, { 0.9, 1.7, -0.16 }, { 0.62, 1.24, -0.2 }, 0.08, "hair", { d = 2 })
	s:box("Head", { 0.42, 0.08, 0.06 }, { 0.04, 0.28, -0.16 }, "redDeep", { rot = { 0, 0, 8 }, face = "open|blink|hurt", d = 2, shadow = false, on = "full" })
	s:tri("Head", { -0.36, 0.36, -0.17 }, { 0.36, 0.36, -0.17 }, { 0.04, 0.02, -0.17 }, 0.06, "redDeep", { face = "angry|happy", d = 2, shadow = false, on = "full" })

	-- the back face: not charming at all
	s:cyl("Head", 2.0, 0.12, { 0, 0.92, 0.1 }, "redDeep", { rot = { 90, 0, 0 } })
	s:tri("Head", { -0.7, 0.36, 0.1 }, { 0.7, 0.36, 0.1 }, { 0, -0.4, 0.1 }, 0.12, "redDeep", { d = 2 })
	s:mirror(function(side)
		s:tri("Head", { side * 0.14, 0.96, 0.2 }, { side * 0.72, 1.36, 0.2 }, { side * 0.66, 0.98, 0.2 }, 0.08, "glow", { mat = "neon", shadow = false })
	end)
	for i = -2, 2 do
		s:cone("Head", 0.15, 0.42 - math.abs(i) * 0.08, { i * 0.27, 0.56 + math.abs(i) * 0.08, 0.17 }, "paper", { rot = { 180, 0, 0 }, d = 2, shadow = false })
	end

	-- hat: one side pinned up, the other pulled down over the eye
	s:bone("Hat", "Head", { 0, 1.62, 0 }, { 0, 0, -7 })
	s:tri("Hat", { -2.25, 0.62, 0 }, { 0.3, -0.22, 0 }, { 0.2, 0.42, 0 }, 0.3, "teal")
	s:tri("Hat", { 1.95, -0.2, 0 }, { -0.5, -0.1, 0 }, { -0.3, 0.42, 0 }, 0.3, "teal")
	s:tri("Hat", { -0.95, 0.2, 0 }, { 0.86, 0.2, 0 }, { -0.68, 1.35, 0 }, 0.26, "tealDeep")
	s:tri("Hat", { 0.86, 0.2, 0 }, { -0.68, 1.35, 0 }, { 0.72, 1.12, 0 }, 0.26, "tealDeep")
	s:box("Hat", { 1.74, 0.27, 0.34 }, { -0.02, 0.36, 0 }, "gold", { mat = "metal" })
	pin("Hat", { -0.6, 0.42, 0 }, 0.44)
	local feather = s:chain("Feather", "Hat", 4, { -0.62, 0.5, 0.2 }, { 0, 0.78, 0 }, { 0, 0, 62 })
	for i, name in feather do
		local w = ({ 0.42, 0.6, 0.5, 0.36 })[i]
		s:tri(name, { 0, -0.12, 0 }, { -w, 0.55, 0 }, { 0, 0.95, 0 }, 0.12, "red")
		s:tri(name, { 0, -0.12, 0 }, { w * 0.7, 0.7, 0 }, { 0, 0.95, 0 }, 0.12, "paper", { d = 2 })
	end
	s:sway(feather, { stiff = 60, damp = 5, lift = 50, wind = 8, hang = 14 })

	-- a letter opener as long as he is tall, sealed with red wax
	s:bone("Blade", "HandR", { 0, -0.1, -0.1 }, { 3, -15, -157.3 })
	s:tri("Blade", { -0.24, 0.7, 0 }, { 0.24, 0.7, 0 }, { 0.04, 6.3, 0 }, 0.12, "paper", { mat = "metal" })
	s:tri("Blade", { 0.06, 0.8, 0 }, { 0.25, 0.8, 0 }, { 0.05, 6.2, 0 }, 0.17, "glow", { mat = "neon", shadow = false })
	s:cyl("Blade", 1.0, 0.24, { 0, 0.52, 0 }, "gold", { mat = "metal" })
	s:cyl("Blade", 0.62, 0.32, { 0, 0.54, 0 }, "teal", { d = 2 })
	s:cyl("Blade", 0.24, 1.1, { 0, -0.1, 0 }, "ink")
	s:ball("Blade", { 0.42, 0.42, 0.42 }, { 0, -0.75, 0 }, "gold", { mat = "metal", d = 2 })

	s:trail("Blade", { 0, 1.2, 0 }, { 0, 6.3, 0 }, "FFFFFF")
	s:socket("Hand", "Blade", { 0, 6.1, 0 })
	s:socket("Mouth", "Head", { 0, 0.3, -0.4 })
	s:socket("Top", "Head", { 0, 3.2, 0 })
	-- ───── poses. He fences side-on, so nearly all of it happens in the plane of the paper ─────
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
	-- salutes, turns to a line, and is suddenly in eight places. The ninth cut comes from above
	local SALUTE = { ArmR = { 70, 0, -20 }, ForeR = { 60, 0, -20 }, Blade = { -23.9, 0.1, -0.7 }, ArmL = { 0, 0, 20 }, ForeL = { 0, 0, 60 }, Head = { -8, 0, 0 }, Chest = { 3, 0, 0 } }
	local rows: { any } = { { 0, REST }, { 0.26, SALUTE, "out" }, { 0.62, SALUTE }, { 0.87, Moves.with(THIN, { Hips = { 0, 90, 0, 0, 0.3, 0 } }), "in" }, { 0.96, Moves.with(THIN, { Hips = { 0, 90, 0, 0, 0.4, 0 } }) } }
	local places = { { -3.4, 0, -3 }, { 3.2, 1.6, -4 }, { -1, 3.2, -1 }, { 4.2, 0, 0 }, { -4.4, 1.2, -1 }, { 0.6, 0, -5 }, { 2.6, 3.4, -2 }, { -2.6, 0.4, -4 } }
	local cuts = { LUNGE, UPPER, SLASH, UPPER, LUNGE, SLASH, UPPER, SLASH }
	for i, p in places do
		local pose, at = cuts[i], 1 + (i - 1) * 0.18
		local side = if i % 2 == 0 then 1 else -1
		local function put(extra: number, lean: number): any
			return Moves.with(pose, { Hips = { 0, 80 + side * 24 + extra, 0, p[1], pose.Hips[5] + p[2], p[3] - 1.4 * lean }, Chest = { 0, 0, pose.Chest[3] * lean } })
		end
		table.insert(rows, { at - 0.03, put(0, 0.2), "hold" })
		table.insert(rows, { at + (if i == 8 then 0.03 else 0.1), put(side * 14, 1.3), "out" })
	end
	for _, row in {
		{ 2.3, Moves.with(OVER, { Hips = { 0, 80, 0, 0, 6.2, 1.4 } }), "hold" }, { 2.34, Moves.with(OVER, { Hips = { 0, 80, 0, 0, 6.6, 1.4 } }) }, { 2.44, SLASH, "in" }, { 2.52, Moves.with(SLASH, { Chest = { 0, 0, -36 }, Hips = { 0, 80, 0, 0, -2.3, -3 } }), "out" },
		{ 2.95, SLASH }, { 3.3, SALUTE, "back" }, { 3.5, SALUTE }, { 3.8, REST },
	} do
		table.insert(rows, row)
	end
	s:clip("attack3", {
		length = 3.8, hit = 1, keys = Moves.poses(rows), faces = { { 0, "open" }, { 0.6, "blink" }, { 0.9, "angry" }, { 3.2, "happy" }, { 3.7, "open" } },
		cues = { { 0.26, "tap" }, { 0.8, "flip" }, { 1.0, "cut" }, { 1.18, "cut" }, { 1.36, "cut" }, { 1.54, "cut" }, { 1.72, "cut" }, { 1.9, "cut" }, { 2.08, "cut" }, { 2.26, "cut" }, { 2.44, "crash" } },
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
