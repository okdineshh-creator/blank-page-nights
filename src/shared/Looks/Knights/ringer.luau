--!strict
-- Ringer: a small bell knight. His coat is a bell, his hat is a bell, and his hand bell is bigger than his head.
-- Habit: he checks whether the bell still rings, then hushes it.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Aura = Kit.Aura

local GOLD, PALE = Color3.fromHex("F5C542"), Color3.fromHex("FFF0B3")

return function(s: Kit.Builder)
	s:palette({
		skin = "F4CFA8", coat = "4B3A8C", coatDeep = "2E2460", lining = "C8324B", brass = "E0A33C", brassPale = "FFE08A",
		brassDeep = "8A5A12", hair = "2B2338", glove = "F3E9D2", boot = "2A2536", eye = "D9912B", glow = "FFDD66", cheek = "EE9C86",
	})

	-- body: low hips, a bell shaped coat, a big round head
	s:bone("Hips", "Root", { 0, 1.35, 0 })
	s:bone("Chest", "Hips", { 0, 0.62, 0 })
	s:bone("Neck", "Chest", { 0, 0.98, 0 })
	s:bone("Head", "Neck", { 0, 0.12, -0.04 })
	s:bone("Hat", "Head", { 0.02, 1.28, 0.1 }, { -6, 0, -7 })
	s:bone("Coat", "Hips", { 0, 0.5, 0 })

	-- coat: a smooth bell with a flared hem, open at the front with a red lining
	s:ball("Coat", { 1.86, 2.3, 1.62 }, { 0, -0.36, 0.03 }, "coat")
	s:cyl("Coat", 2.02, 0.34, { 0, -0.52, 0.03 }, "coat")
	s:cyl("Coat", 2.24, 0.3, { 0, -0.78, 0.03 }, "coat")
	s:cyl("Coat", 2.42, 0.13, { 0, -0.94, 0.03 }, "brass", { mat = "metal" })
	s:cyl("Coat", 2.3, 0.08, { 0, -1.02, 0.03 }, "lining", { d = 2 })
	s:cyl("Coat", 2.08, 0.06, { 0, -0.36, 0.03 }, "brassDeep", { mat = "metal", d = 3 })
	s:box("Coat", { 0.62, 0.98, 0.2 }, { 0, -0.46, -0.96 }, "lining", { rot = { 15, 0, 0 } })
	s:mirror(function(side)
		s:box("Coat", { 0.09, 1.0, 0.24 }, { side * 0.35, -0.46, -0.96 }, "brass", { mat = "metal", rot = { 15, 0, side * 3 }, d = 2 })
	end)
	for i, a in { -52, 52, -112, 112 } do
		local r = math.rad(a)
		s:ball("Coat", { 0.2, 0.24, 0.2 }, { math.sin(r) * 1.14, -0.72, -math.cos(r) * 1.14 + 0.03 }, "brassPale", { mat = "metal", d = if i < 3 then 2 else 3 })
	end

	-- chest with a high collar and crossed straps
	s:ball("Chest", { 1.5, 1.5, 1.12 }, { 0, 0.32, 0 }, "coat")
	s:ball("Chest", { 1.02, 0.96, 0.5 }, { 0, 0.42, -0.4 }, "coatDeep", { d = 2 })
	s:cyl("Chest", 1.62, 0.2, { 0, -0.2, 0 }, "brassDeep", { mat = "metal" })
	s:box("Chest", { 0.46, 0.34, 0.14 }, { 0, -0.2, -0.82 }, "brassPale", { mat = "metal", d = 2 })
	s:ball("Chest", { 0.17, 0.17, 0.12 }, { 0, -0.2, -0.9 }, "glow", { mat = "neon", d = 2 })
	s:box("Chest", { 0.17, 1.3, 0.1 }, { 0.02, 0.36, -0.6 }, "brass", { rot = { 6, 0, 34 }, d = 2 })
	s:cyl("Chest", 1.12, 0.24, { 0, 0.94, 0.02 }, "lining")
	s:mirror(function(side, L)
		s:wedge("Chest", { 0.3, 0.46, 0.34 }, { side * 0.36, 1.0, -0.34 }, "coat", { rot = { 0, side * 24, side * -12 }, d = 2 })
		-- shoulder bells
		s:bone("Arm" .. L, "Chest", { side * 0.8, 0.68, 0 }, { 0, 0, side * 14 })
		s:ball("Arm" .. L, { 0.82, 0.58, 0.82 }, { side * 0.04, 0.1, 0 }, "brass", { mat = "metal" })
		s:cyl("Arm" .. L, 0.92, 0.09, { side * 0.04, -0.08, 0 }, "brassPale", { mat = "metal", d = 2 })
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.06, -0.62, 0 } }, 0.52, 0.46, "coat")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.06, -0.64, 0 }, { 26, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.5, 0 } }, 0.48, 0.5, "coat")
		s:cyl("Fore" .. L, 0.6, 0.18, { 0, -0.46, 0 }, "lining", { d = 2 })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.68, 0 })
		s:ball("Hand" .. L, { 0.46, 0.48, 0.46 }, { 0, 0, 0 }, "glove")
		s:ball("Hand" .. L, { 0.17, 0.3, 0.17 }, { side * -0.2, 0.05, -0.12 }, "glove", { rot = { 20, 0, side * 30 }, d = 3 })
		-- short legs in big boots
		s:bone("Leg" .. L, "Hips", { side * 0.42, 0.1, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { 0, -0.6, 0 } }, 0.5, 0.44, "coatDeep")
		s:bone("Foot" .. L, "Leg" .. L, { 0, -0.86, 0 })
		s:ball("Foot" .. L, { 0.62, 0.62, 0.68 }, { 0, 0, 0 }, "boot")
		s:ball("Foot" .. L, { 0.66, 0.46, 0.86 }, { 0, -0.2, -0.2 }, "boot")
		s:box("Foot" .. L, { 0.6, 0.1, 1.0 }, { 0, -0.42, -0.14 }, "brassDeep", { d = 2 })
		s:cyl("Foot" .. L, 0.66, 0.12, { 0, 0.22, 0 }, "brass", { mat = "metal", d = 2 })
	end)

	-- head: round face, messy fringe, wide eyes
	s:ball("Head", { 1.78, 1.6, 1.62 }, { 0, 0.78, 0 }, "skin")
	s:ball("Head", { 1.92, 1.3, 1.64 }, { 0, 1.08, 0.18 }, "hair")
	s:ball("Head", { 1.72, 1.2, 0.96 }, { 0, 0.62, 0.5 }, "hair", { d = 2 })
	-- fringe: thick locks that cross each other
	for i, f in { { -0.56, 1.2, -0.66, 52, 0.84, 0.44 }, { -0.12, 1.3, -0.78, 30, 0.74, 0.44 }, { 0.36, 1.26, -0.74, -46, 0.9, 0.46 }, { 0.9, 0.84, -0.26, -14, 1.0, 0.36 }, { -0.9, 0.84, -0.26, 14, 1.0, 0.36 } } do
		s:ball("Head", { f[6], f[5], 0.26 }, { f[1], f[2] - 0.04, f[3] }, "hair", { rot = { 10, 0, f[4] }, d = if i > 3 then 2 else 1, shadow = false })
	end
	s:eyes("Head", { 0.36, 0.7, -0.75 }, { 0.32, 0.46 }, "eye", { brow = "hair", tilt = 5, turn = 16, on = "full" })
	s:mask("Head", { 1.66, 1.42, 0.7 }, { 0, 0.7, -0.52 }, { glow = "glow", drop = -0.04 })
	s:mirror(function(side)
		s:ball("Head", { 0.3, 0.14, 0.08 }, { side * 0.56, 0.42, -0.66 }, "cheek", { rot = { 0, side * -26, 0 }, d = 3, shadow = false, on = "full" })
		s:ball("Head", { 0.2, 0.36, 0.28 }, { side * 0.9, 0.68, 0.02 }, "skin", { d = 2 })
	end)
	s:box("Head", { 0.2, 0.05, 0.06 }, { 0.02, 0.32, -0.76 }, "hair", { rot = { 0, 0, 5 }, face = "open|blink", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.26, 0.24, 0.1 }, { 0.02, 0.3, -0.74 }, "lining", { face = "angry|hurt", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.34, 0.2, 0.1 }, { 0.02, 0.32, -0.74 }, "lining", { face = "happy", d = 2, shadow = false, on = "full" })

	-- hat: a little brass bell worn at an angle, with a clapper that swings
	s:ball("Hat", { 1.36, 1.9, 1.36 }, { 0, 0.36, 0 }, "brass", { mat = "metal" })
	s:cyl("Hat", 1.52, 0.26, { 0, 0.22, 0 }, "brass", { mat = "metal" })
	s:cyl("Hat", 1.78, 0.16, { 0, 0.08, 0 }, "brass", { mat = "metal" })
	s:cyl("Hat", 2.0, 0.1, { 0, 0, 0 }, "brassPale", { mat = "metal" })
	s:cyl("Hat", 1.4, 0.16, { 0, 0.5, 0 }, "coat", { d = 2 })
	s:ball("Hat", { 0.32, 0.34, 0.32 }, { 0, 1.36, 0 }, "brassPale", { mat = "metal", d = 2 })
	s:bone("Tassel1", "Hat", { 0.16, 1.3, 0.1 }, { 0, 0, -58 })
	s:bone("Tassel2", "Tassel1", { 0, 0.42, 0 })
	s:tube("Tassel1", { { 0, 0, 0 }, { 0, 0.44, 0 } }, 0.13, 0.11, "lining")
	s:tube("Tassel2", { { 0, 0, 0 }, { 0, 0.36, 0 } }, 0.11, 0.1, "lining")
	s:ball("Tassel2", { 0.26, 0.4, 0.26 }, { 0, 0.52, 0 }, "brassPale")
	s:sway({ "Tassel1", "Tassel2" }, { stiff = 55, damp = 5, lift = 60, wind = 7 })

	-- the hand bell
	s:bone("Bell", "HandR", { 0, -0.05, -0.08 }, { -118, 0, 0 })
	s:cyl("Bell", 0.2, 0.7, { 0, 0.02, 0 }, "boot")
	s:ball("Bell", { 0.3, 0.3, 0.3 }, { 0, -0.36, 0 }, "brassPale", { mat = "metal", d = 2 })
	s:ball("Bell", { 0.34, 0.24, 0.34 }, { 0, 0.42, 0 }, "brassDeep", { mat = "metal" })
	s:ball("Bell", { 1.04, 1.36, 1.04 }, { 0, 0.98, 0 }, "brass", { mat = "metal" })
	s:cyl("Bell", 1.16, 0.3, { 0, 1.14, 0 }, "brass", { mat = "metal" })
	s:cyl("Bell", 1.36, 0.22, { 0, 1.36, 0 }, "brass", { mat = "metal" })
	s:cyl("Bell", 1.56, 0.1, { 0, 1.5, 0 }, "brassPale", { mat = "metal" })
	s:cyl("Bell", 1.3, 0.04, { 0, 1.56, 0 }, "brassDeep", { mat = "metal" })
	s:cyl("Bell", 1.1, 0.08, { 0, 0.88, 0 }, "coat", { d = 2 })
	s:bone("Clapper", "Bell", { 0, 0.9, 0 })
	s:ball("Clapper", { 0.36, 0.36, 0.36 }, { 0, 0.74, 0 }, "glow", { mat = "neon" })
	s:socket("Hand", "Bell", { 0, 1.6, 0 })
	s:socket("Mouth", "Head", { 0, 0.3, -0.8 })

	-- half cape on the left shoulder
	s:chain("Cape", "Chest", 3, { -0.3, 0.78, 0.52 }, { 0, -0.62, 0 }, { 14, 0, 0 })
	for i = 1, 3 do
		local w = 0.86 + i * 0.22
		s:box("Cape" .. i, { w, 0.74, 0.1 }, { -0.1, -0.32, 0 }, "lining", { rot = { 0, 12, -6 } })
		s:box("Cape" .. i, { w * 0.7, 0.74, 0.09 }, { 0.1 + w * 0.5, -0.3, -0.06 }, "lining", { rot = { 0, -16, 5 }, d = 2, shadow = false })
	end
	s:box("Cape3", { 1.56, 0.1, 0.13 }, { -0.1, -0.66, 0 }, "brass", { mat = "metal", rot = { 0, 12, -6 }, d = 2 })
	s:box("Cape3", { 1.1, 0.1, 0.12 }, { 0.86, -0.64, -0.06 }, "brass", { mat = "metal", rot = { 0, -16, 5 }, d = 3 })
	s:sway({ "Cape1", "Cape2", "Cape3" }, { stiff = 60, damp = 8, lift = 55, wind = 5, hang = 4 })

	-- ───── animation ─────
	s:clip("idle", {
		length = 4, loop = true,
		waves = {
			{ "Hips", "y", 0.05, 2 }, { "Chest", "rx", 1.6, 2, 0.2 }, { "Head", "rx", 1.4, 2, 0.35 }, { "ArmL", "rz", 2.5, 2, 0.1 },
			{ "Coat", "rz", 1.2, 4 }, { "Clapper", "rx", 5, 1 },
		},
		keys = {
			-- shakes the bell by his ear, listens, hushes it with the other hand
			ArmR = { { 0, 8, 0, 10 }, { 1.6, 8, 0, 10 }, { 2.0, 98, 0, 26, e = "back" }, { 2.2, 90, 0, 26 }, { 2.35, 104, 0, 26 }, { 2.5, 90, 0, 26 }, { 3.2, 92, 0, 24 }, { 3.6, 8, 0, 10 } },
			ForeR = { { 0, 16, 0, 0 }, { 1.6, 16, 0, 0 }, { 2.0, 44, 0, 0 }, { 3.2, 44, 0, 0 }, { 3.6, 16, 0, 0 } },
			ArmL = { { 0, -6, 0, -4 }, { 2.6, -6, 0, -4 }, { 2.95, 82, -30, 0, e = "out" }, { 3.2, 82, -30, 0 }, { 3.6, -6, 0, -4 } },
			Head = { { 0, 0, 0, 0 }, { 1.7, 0, 0, 0 }, { 2.05, 2, -18, -12, e = "back" }, { 3.1, 2, -18, -12 }, { 3.5, 0, 0, 0 } },
		},
		faces = { { 2.05, "open" }, { 2.95, "happy" }, { 3.4, "open" } },
	})
	s:clip("walk", {
		length = 0.56, loop = true,
		keys = {
			LegL = { { 0, 38, 0, 0 }, { 0.28, -36, 0, 0 } }, LegR = { { 0, -36, 0, 0 }, { 0.28, 38, 0, 0 } },
			FootL = { { 0, -10, 0, 0 }, { 0.14, 6, 0, 0 }, { 0.28, 34, 0, 0 }, { 0.42, 26, 0, 0 } }, FootR = { { 0, 34, 0, 0 }, { 0.14, 26, 0, 0 }, { 0.28, -10, 0, 0 }, { 0.42, 6, 0, 0 } },
			ArmL = { { 0, -34, 0, -10 }, { 0.28, 34, 0, -10 } }, ArmR = { { 0, 34, 0, 12 }, { 0.28, -14, 0, 12 } }, ForeR = { { 0, 30, 0, 0 } }, ForeL = { { 0, 34, 0, 0 } },
		},
		waves = { { "Hips", "y", 0.12, 0.28, 0.1 }, { "Hips", "rz", 5, 0.56 }, { "Chest", "ry", 9, 0.56, 0.25 }, { "Chest", "rx", -5, 100, 0.25 }, { "Head", "rz", -5, 0.56 }, { "Coat", "rz", 5, 0.56, 0.4 }, { "Hat", "rx", 4, 0.28, 0.3 }, { "Clapper", "rx", 24, 0.56 } },
		cues = { { 0.02, "step" }, { 0.3, "step" } },
	})
	-- leaps, spins the bell overhead, slams it down mouth first
	s:clip("attack", {
		length = 1.35, hit = 0.78,
		keys = {
			Hips = { { 0, 0, 0, 0 }, { 0.2, -14, 0, 0, y = -0.34, e = "out" }, { 0.42, 10, 40, 0, y = 1.5, e = "out" }, { 0.62, 14, 200, 0, y = 1.7 }, { 0.78, -26, 360, 0, y = -0.42, z = -0.5, e = "fall" }, { 1.0, -20, 360, 0, y = -0.38, z = -0.5 }, { 1.35, 0, 360, 0, e = "smooth" } },
			Chest = { { 0, 0, 0, 0 }, { 0.2, 16, 0, 0 }, { 0.55, 24, 0, 0 }, { 0.78, -42, 0, 0, e = "in" }, { 1.0, -36, 0, 0 }, { 1.35, 0, 0, 0 } },
			ArmR = { { 0, 8, 0, 10 }, { 0.2, -40, 0, 20 }, { 0.55, 196, 0, 6, e = "out" }, { 0.78, 62, 0, -8, e = "in" }, { 1.0, 58, 0, -8 }, { 1.35, 8, 0, 10 } },
			ArmL = { { 0, -6, 0, -4 }, { 0.2, -36, 0, -20 }, { 0.55, 190, 0, -10, e = "out" }, { 0.78, 62, 0, 16, e = "in" }, { 1.0, 58, 0, 16 }, { 1.35, -6, 0, -4 } },
			ForeR = { { 0, 16, 0, 0 }, { 0.55, 40, 0, 0 }, { 0.78, 0, 0, 0, e = "in" }, { 1.0, 4, 0, 0 }, { 1.35, 16, 0, 0 } },
			Bell = { { 0, 0, 0, 0 }, { 0.55, 70, 0, 0 }, { 0.78, 4, 0, 0, e = "in" }, { 1.0, 4, 0, 0 }, { 1.35, 0, 0, 0 } },
			LegL = { { 0, 0, 0, 0 }, { 0.2, 24, 0, 0 }, { 0.55, 50, 0, -8 }, { 0.78, 40, 0, -12, e = "in" }, { 1.35, 0, 0, 0 } },
			LegR = { { 0, 0, 0, 0 }, { 0.2, 24, 0, 0 }, { 0.55, -28, 0, 8 }, { 0.78, -14, 0, 12, e = "in" }, { 1.35, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.55, -16, 0, 0 }, { 0.78, 26, 0, 0, e = "in" }, { 1.35, 0, 0, 0 } },
		},
		waves = { { "Clapper", "rx", 40, 0.3 } },
		faces = { { 0, "angry" }, { 1.15, "open" } },
		cues = { { 0.42, "whoosh" }, { 0.78, "ring" } },
	})
	s:clip("hurt", {
		length = 0.36, fade = 0.04,
		keys = { Chest = { { 0, 0, 0, 0 }, { 0.08, 26, 12, 0, e = "out" }, { 0.36, 0, 0, 0 } }, Head = { { 0, 0, 0, 0 }, { 0.1, 24, 0, 8, e = "out" }, { 0.36, 0, 0, 0 } }, Hat = { { 0, 0, 0, 0 }, { 0.12, 18, 0, 0, y = 0.3, e = "out" }, { 0.36, 0, 0, 0, e = "fall" } }, ArmL = { { 0, 0, 0, 0 }, { 0.1, 30, 0, -40, e = "out" }, { 0.36, 0, 0, 0 } } },
		faces = { { 0, "hurt" } },
	})
	-- spins, sits down hard, hat drops over his eyes
	s:clip("fall", {
		length = 1.1, hold = true, fade = 0.05,
		keys = {
			Hips = { { 0, 0, 0, 0 }, { 0.3, 20, 160, 0, y = 0.7, z = 0.8, e = "out" }, { 0.55, 34, 330, 0, y = -0.75, z = 1.3, e = "fall" }, { 0.66, 28, 345, 0, y = -0.6, z = 1.3 }, { 0.8, 32, 345, 0, y = -0.78, z = 1.3 } },
			LegL = { { 0, 0, 0, 0 }, { 0.55, 74, 0, -18 } }, LegR = { { 0, 0, 0, 0 }, { 0.55, 74, 0, 18 } },
			ArmL = { { 0, 0, 0, 0 }, { 0.3, 60, 0, -70 }, { 0.6, 10, 0, -30 } }, ArmR = { { 0, 0, 0, 0 }, { 0.3, 60, 0, 70 }, { 0.6, 4, 0, 26 } },
			Head = { { 0, 0, 0, 0 }, { 0.5, 20, 0, 0 }, { 0.75, -26, 0, 10, e = "back" } },
			Hat = { { 0, 0, 0, 0 }, { 0.4, 0, 0, 0, y = 0.9, e = "out" }, { 0.72, -16, 0, 6, y = -0.42, z = -0.16, e = "fall" } },
		},
		faces = { { 0, "hurt" } },
	})
	-- drops out of the air under his own ringing hat
	s:clip("spawn", {
		length = 0.9, fade = 0,
		keys = {
			Hips = { { 0, 0, -200, 0, y = 7 }, { 0.42, 0, 0, 0, y = -0.5, e = "fall" }, { 0.6, 0, 0, 0, y = 0.12, e = "out" }, { 0.8, 0, 0, 0 } },
			ArmL = { { 0, 170, 0, -20 }, { 0.42, 150, 0, -30 }, { 0.75, 0, 0, 0, e = "back" } }, ArmR = { { 0, 170, 0, 20 }, { 0.42, 60, 0, 40 }, { 0.75, 8, 0, 10, e = "back" } },
			Hat = { { 0, 0, 0, 0, y = 0.4 }, { 0.42, 0, 0, 0, y = 0.5 }, { 0.62, 0, 0, 0, y = -0.1, e = "fall" }, { 0.76, 0, 0, 0 } },
			LegL = { { 0, 30, 0, -10 }, { 0.42, 34, 0, -14 }, { 0.75, 0, 0, 0 } }, LegR = { { 0, 30, 0, 10 }, { 0.42, 34, 0, 14 }, { 0.75, 0, 0, 0 } },
		},
		cues = { { 0.42, "ring" } },
	})
	s:clip("cheer", {
		length = 1.2, loop = true,
		keys = {
			Hips = { { 0, 0, 0, 0 }, { 0.16, 0, 0, 0, y = -0.24 }, { 0.42, 0, 0, 0, y = 0.8, e = "out" }, { 0.66, 0, 0, 0, y = -0.16, e = "fall" }, { 0.8, 0, 0, 0 } },
			ArmR = { { 0, 150, 0, 16 }, { 0.3, 176, 0, 30 }, { 0.6, 150, 0, 4 }, { 0.9, 176, 0, 30 } }, ArmL = { { 0, 120, 0, -26 }, { 0.42, 160, 0, -34 }, { 0.8, 120, 0, -26 } },
		},
		waves = { { "Head", "rz", 7, 1.2 }, { "Clapper", "rx", 34, 0.3 } },
		faces = { { 0, "happy" } },
	})

	-- ───── aura: sound you can see ─────
	-- rings of sound swell out from the bell; small notes circle him
	s:aura(function(d, t, c)
		local bell = c.socket("Hand")
		for i = 0, 1 do
			local x = (t * 0.55 + i * 0.5) % 1
			d:ring(c.root * CFrame.new(0, 0.1, 0), 1.2 + x * 1.9, 0.12, GOLD, (1 - x) * 0.8 * c.power)
			d:ring(bell, 0.75 + x * 0.7, 0.07, PALE, (1 - x) * 0.7 * c.power)
		end
	end)
	s:aura(Aura.orbit({
		n = 3, radius = 1.9, y = 2.6, speed = 0.9, bob = 0.5,
		draw = function(d, at, i)
			-- a tiny music note: head, stem, flag
			local tilt = at * CFrame.Angles(0, 0, math.rad(-12))
			d:ball(tilt, Vector3.new(0.24, 0.17, 0.14), GOLD, 0.95)
			d:box(tilt * CFrame.new(0.1, 0.22, 0), Vector3.new(0.045, 0.44, 0.045), GOLD, 0.95)
			d:box(tilt * CFrame.new(0.17, 0.4, 0) * CFrame.Angles(0, 0, math.rad(-35)), Vector3.new(0.18, 0.06, 0.045), GOLD, 0.95)
			if i == 1 and not d.low then
				d:box(tilt * CFrame.new(0.17, 0.29, 0) * CFrame.Angles(0, 0, math.rad(-35)), Vector3.new(0.18, 0.06, 0.045), GOLD, 0.95)
			end
		end,
	}))
	s:aura(Aura.motes({ n = 8, radius = 1.5, height = 4.6, color = PALE, size = 0.12, period = 2.6 }))
	s:aura(Aura.glow({ color = GOLD, range = 9, power = 0.6, bone = "Clapper" }))
end
