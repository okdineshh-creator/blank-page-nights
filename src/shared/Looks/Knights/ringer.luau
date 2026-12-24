--!strict
-- Ringer: a young bell knight, quick on his feet. His helm is an iron bell, and so is the weapon on his short pole.
-- Habit: he checks whether the bell still rings, then hushes it.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)
local Human = require(script.Parent.Parts.human)
local Aura = Kit.Aura

local GOLD, PALE = Color3.fromHex("F5C542"), Color3.fromHex("E6CB84")

return function(s: Kit.Builder)
	s:palette({
		skin = "D8A680", shade = "93624D", coat = "383461", coatDeep = "221F3B", wine = "7E2A3A", bronze = "946B3A", bronzePale = "D2A85C",
		bronzeDeep = "553C22", iron = "42414F", leather = "4B3427", hair = "5A3826", boot = "2B2631", eye = "D9912B", glow = "FFD15A", ink = "17131C",
	})
	s.info.height, s.info.radius = 5.8, 1.6

	s:bone("Hips", "Root", { 0, 2.15, 0 })
	s:bone("Chest", "Hips", { 0, 0.66, 0 })
	s:bone("Neck", "Chest", { 0, 1.0, 0 })
	s:bone("Head", "Neck", { 0, 0.1, -0.04 })
	s:bone("Hat", "Head", { 0, 0.74, 0.05 }, { -3, 0, -3 })
	s:bone("Coat", "Hips", { 0, 0.5, 0 })

	-- riding coat: a tight waist, long tails that open like a bell, bare legs in front
	s:ball("Hips", { 1.06, 0.8, 0.86 }, { 0, 0.06, 0 }, "coatDeep")
	s:cone("Coat", 0.98, 1.5, { 0, -0.62, 0.02 }, "coat")
	s:cyl("Coat", 2.02, 0.12, { 0, -0.62, 0.02 }, "bronze", { mat = "metal" })
	s:cyl("Coat", 1.62, 0.07, { 0, -0.34, 0.02 }, "bronzeDeep", { mat = "metal", d = 3 })
	for i, a in { 180, 130, -130, 82, -82 } do
		local r = math.rad(a)
		local x, z = math.sin(r), -math.cos(r)
		local long = if i == 1 then 1.5 elseif i < 4 then 1.36 else 1.08
		s:box("Coat", { 0.92, long, 0.1 }, { x * (0.86 + long * 0.1), -0.5 - long * 0.48, z * (0.86 + long * 0.1) }, if i == 1 then "wine" else "coat", { rot = { 12, -a, 0 }, d = if i == 1 then 2 else 1 })
		s:box("Coat", { 0.95, 0.09, 0.14 }, { x * (0.86 + long * 0.2), -0.5 - long * 0.95, z * (0.86 + long * 0.2) }, "bronze", { rot = { 12, -a, 0 }, mat = "metal", d = if i < 4 then 2 else 3 })
	end
	s:box("Coat", { 0.5, 1.5, 0.08 }, { 0, -1.05, -0.88 }, "wine", { rot = { 6, 0, 0 } })
	s:tri("Coat", { -0.25, -1.79, -0.96 }, { 0.25, -1.79, -0.96 }, { 0, -2.15, -1.0 }, 0.08, "wine", { d = 2 })
	-- a small gold bell stitched on the front cloth
	s:cone("Coat", 0.17, 0.34, { 0, -1.12, -0.95 }, "bronzePale", { d = 2, shadow = false })
	s:box("Coat", { 0.42, 0.07, 0.06 }, { 0, -1.14, -0.97 }, "bronzePale", { rot = { 6, 0, 0 }, d = 2, shadow = false })

	-- breastplate over a dark jerkin, belt with a round buckle
	s:ball("Chest", { 1.3, 1.36, 0.94 }, { 0, 0.4, 0 }, "coat")
	s:ball("Chest", { 1.16, 1.16, 0.8 }, { 0, 0.48, -0.16 }, "bronze", { mat = "metal" })
	s:box("Chest", { 0.07, 0.94, 0.1 }, { 0, 0.42, -0.55 }, "bronzePale", { rot = { 2, 0, 0 }, mat = "metal", d = 2 })
	s:cyl("Chest", 1.24, 0.22, { 0, -0.2, 0 }, "leather")
	s:ball("Chest", { 0.32, 0.32, 0.16 }, { 0, -0.2, -0.62 }, "bronzePale", { mat = "metal", d = 2 })
	s:box("Chest", { 0.16, 1.5, 0.09 }, { 0.02, 0.36, -0.56 }, "leather", { rot = { 3, 0, 38 }, d = 2 })
	-- wine scarf and a stiff collar
	s:cyl("Chest", 0.94, 0.26, { 0, 0.96, 0 }, "wine")
	s:ball("Chest", { 0.4, 0.26, 0.3 }, { -0.26, 0.9, -0.36 }, "wine", { d = 2 })
	s:mirror(function(side)
		s:tri("Chest", { side * 0.12, 0.92, 0.46 }, { side * 0.56, 0.86, 0.1 }, { side * 0.62, 1.42, 0.34 }, 0.09, "coatDeep", { d = 2 })
	end)

	s:mirror(function(side, L)
		-- shoulder bells
		s:bone("Arm" .. L, "Chest", { side * 0.72, 0.74, 0 }, { 0, 0, side * 14 })
		s:ball("Arm" .. L, { 0.8, 0.78, 0.84 }, { side * 0.05, 0.08, 0 }, "iron", { mat = "metal" })
		s:cyl("Arm" .. L, 0.94, 0.1, { side * 0.06, -0.06, 0 }, "bronzePale", { mat = "metal", rot = { 0, 0, side * -10 } })
		s:cone("Arm" .. L, 0.1, 0.34, { side * 0.2, 0.38, 0 }, "bronzePale", { mat = "metal", rot = { 0, 0, side * -26 }, d = 2 })
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.05, -0.8, 0 } }, 0.44, 0.38, "coat")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.05, -0.8, 0 }, { 26, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0.02, 0 }, { 0, -0.62, 0 } }, 0.36, 0.34, "coatDeep")
		s:cyl("Fore" .. L, 0.44, 0.42, { 0, -0.38, 0 }, "bronze", { mat = "metal" })
		s:cyl("Fore" .. L, 0.52, 0.08, { 0, -0.16, 0 }, "bronzePale", { mat = "metal", d = 2 })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.78, 0 })
		s:ball("Hand" .. L, { 0.34, 0.38, 0.36 }, { 0, 0, 0 }, "leather")
		s:ball("Hand" .. L, { 0.13, 0.24, 0.13 }, { side * -0.15, 0.04, -0.1 }, "leather", { rot = { 20, 0, side * 30 }, d = 3 })
		-- long legs, knee plates, riding boots
		s:bone("Leg" .. L, "Hips", { side * 0.3, 0.02, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { 0, -0.96, 0 } }, 0.5, 0.38, "coatDeep")
		s:tube("Leg" .. L, { { 0, -0.92, 0 }, { 0, -1.8, 0.03 } }, 0.42, 0.34, "boot")
		s:ball("Leg" .. L, { 0.42, 0.46, 0.32 }, { 0, -0.96, -0.12 }, "bronze", { mat = "metal" })
		s:box("Leg" .. L, { 0.2, 0.62, 0.1 }, { 0, -1.38, -0.18 }, "bronze", { mat = "metal", rot = { -3, 0, 0 }, d = 2 })
		s:bone("Foot" .. L, "Leg" .. L, { 0, -1.86, 0 })
		s:ball("Foot" .. L, { 0.42, 0.44, 0.46 }, { 0, -0.02, 0.02 }, "boot")
		s:wedge("Foot" .. L, { 0.4, 0.3, 0.56 }, { 0, -0.13, -0.34 }, "boot")
		s:box("Foot" .. L, { 0.42, 0.07, 0.9 }, { 0, -0.28, -0.18 }, "bronzeDeep", { d = 2 })
	end)

	-- head: sharp young face, dark hair that sticks out under the helm
	s:cyl("Neck", 0.38, 0.4, { 0, 0.02, 0 }, "shade", { d = 2 })
	Human.head(s, 0.96, { skin = "skin", shade = "shade", eye = "eye", brow = "hair", jaw = 0.88, tilt = 9, open = 1.12, on = "full" })
	s:ball("Head", { 0.84, 0.62, 0.9 }, { 0, 0.7, 0.1 }, "hair")
	s:ball("Head", { 0.76, 0.66, 0.44 }, { 0, 0.42, 0.28 }, "hair", { d = 2 })
	for _, x in { -0.24, 0.02, 0.26 } do
		s:tri("Head", { x - 0.16, 0.4, 0.44 }, { x + 0.16, 0.4, 0.44 }, { x * 1.2, -0.02, 0.6 }, 0.1, "hair", { d = 2, shadow = false, line = false })
	end
	s:mask("Head", { 0.84, 0.98, 0.5 }, { 0, 0.46, -0.24 }, { glow = "glow", drop = 0 })

	-- iron bell helm: a high crown with the loop it once hung from, a bronze lip, plates over the cheeks
	s:ball("Hat", { 0.98, 1.46, 1.06 }, { 0, 0.14, 0 }, "iron", { mat = "metal" })
	s:cyl("Hat", 1.1, 0.2, { 0, 0.06, 0 }, "iron", { mat = "metal" })
	s:cyl("Hat", 1.24, 0.1, { 0, -0.05, 0 }, "bronze", { mat = "metal" })
	s:cyl("Hat", 1.03, 0.07, { 0, 0.4, 0 }, "bronze", { mat = "metal", d = 2 })
	s:tri("Hat", { -0.12, 0.04, -0.6 }, { 0.12, 0.04, -0.6 }, { 0, 0.62, -0.44 }, 0.08, "bronzePale", { mat = "metal" })
	s:curve("Hat", { { -0.15, 0.8, 0, 0.09 }, { -0.16, 1.02, 0, 0.09 }, { 0, 1.14, 0, 0.09 }, { 0.16, 1.02, 0, 0.09 }, { 0.15, 0.8, 0, 0.09 } }, 5, "bronzePale", { mat = "metal", d = 2 })
	s:mirror(function(side)
		s:box("Head", { 0.07, 0.52, 0.36 }, { side * 0.45, 0.46, 0.0 }, "iron", { mat = "metal", rot = { 8, side * 8, side * 4 } })
		s:tri("Head", { side * 0.44, 0.24, 0.16 }, { side * 0.44, 0.24, -0.18 }, { side * 0.4, -0.02, -0.16 }, 0.07, "iron", { mat = "metal" })
	end)
	s:bone("Tassel1", "Hat", { 0, 0.94, 0.06 }, { 0, 0, -58 })
	s:bone("Tassel2", "Tassel1", { 0, 0.52, 0 })
	s:ball("Tassel1", { 0.24, 0.8, 0.22 }, { 0, 0.32, 0 }, "wine")
	s:ball("Tassel2", { 0.3, 1.05, 0.24 }, { 0, 0.3, 0 }, "wine")
	s:sway({ "Tassel1", "Tassel2" }, { stiff = 55, damp = 5, lift = 60, wind = 7 })

	-- the war bell: leather grip, iron collar, a heavy bronze mouth
	s:bone("Bell", "HandR", { 0, -0.05, -0.08 }, { -118, 0, 0 })
	s:cyl("Bell", 0.17, 1.5, { 0, 0.22, 0 }, "leather")
	s:cone("Bell", 0.12, 0.36, { 0, -0.5, 0 }, "iron", { mat = "metal", rot = { 180, 0, 0 } })
	s:cyl("Bell", 0.26, 0.12, { 0, -0.5, 0 }, "bronzePale", { mat = "metal", d = 2 })
	s:cyl("Bell", 0.3, 0.3, { 0, 0.94, 0 }, "iron", { mat = "metal" })
	s:ball("Bell", { 0.96, 1.14, 0.96 }, { 0, 1.42, 0 }, "bronze", { mat = "metal" })
	s:cyl("Bell", 1.02, 0.3, { 0, 1.5, 0 }, "bronze", { mat = "metal" })
	s:cyl("Bell", 1.18, 0.22, { 0, 1.72, 0 }, "bronze", { mat = "metal" })
	s:cyl("Bell", 1.42, 0.12, { 0, 1.88, 0 }, "bronzePale", { mat = "metal" })
	s:cyl("Bell", 1.18, 0.05, { 0, 1.94, 0 }, "ink")
	s:cyl("Bell", 1.06, 0.07, { 0, 1.34, 0 }, "bronzeDeep", { d = 2, mat = "metal" })
	for i = 1, 4 do
		local a = math.rad(i * 90 + 45)
		s:cone("Bell", 0.09, 0.3, { math.cos(a) * 0.62, 1.82, math.sin(a) * 0.62 }, "iron", { mat = "metal", rot = { 0, -i * 90 - 45, -78 }, d = 2 })
	end
	s:bone("Clapper", "Bell", { 0, 1.3, 0 })
	s:ball("Clapper", { 0.34, 0.34, 0.34 }, { 0, 0.72, 0 }, "glow", { mat = "neon" })
	s:trail("Bell", { 0, 0.9, 0 }, { 0, 2.0, 0 }, "E6CB84")
	s:socket("Hand", "Bell", { 0, 2.0, 0 })
	s:socket("Mouth", "Head", { 0, 0.22, -0.5 })

	-- torn half cape on the left shoulder
	s:chain("Cape", "Chest", 3, { -0.3, 0.86, 0.44 }, { 0, -0.76, 0 }, { 14, 0, 0 })
	for i = 1, 3 do
		local w = 0.8 + i * 0.12
		s:soft("Cape" .. i, { w, 0.88, 0.1 }, { -0.12, -0.36, 0 }, "wine", 0.04, { rot = { 0, 10, -5 } })
		s:box("Cape" .. i, { 0.07, 0.88, 0.13 }, { -0.12 - w * 0.48, -0.36, 0.02 }, "bronze", { rot = { 0, 10, -5 }, mat = "metal", d = 2 })
	end
	for i, x in { -0.42, -0.04, 0.3 } do
		s:tri("Cape3", { x - 0.2, -0.74, 0 }, { x + 0.2, -0.74, 0 }, { x + 0.05, -1.1 - (i % 2) * 0.22, 0.04 }, 0.09, "wine", { d = if i == 2 then 2 else 1 })
	end
	s:sway({ "Cape1", "Cape2", "Cape3" }, { stiff = 60, damp = 8, lift = 55, wind = 5, hang = 4 })

	-- ───── clips ─────
	s:clip("idle", {
		length = 4, loop = true,
		waves = {
			{ "Hips", "y", 0.05, 2 }, { "Chest", "rx", 1.6, 2, 0.2 }, { "Head", "rx", 1.4, 2, 0.35 }, { "ArmL", "rz", 2.5, 2, 0.1 },
			{ "Coat", "rz", 1.2, 4 }, { "Clapper", "rx", 5, 1 },
		},
		keys = {
			-- shakes the bell by his ear, listens, hushes it with the other hand
			ArmR = { { 0, 8, 0, 10 }, { 1.6, 8, 0, 10 }, { 2.0, 98, 0, -16, e = "back" }, { 2.2, 90, 0, -16 }, { 2.35, 104, 0, -16 }, { 2.5, 90, 0, -16 }, { 3.2, 92, 0, -14 }, { 3.6, 8, 0, 10 } },
			ForeR = { { 0, 16, 0, 0 }, { 1.6, 16, 0, 0 }, { 2.0, 44, 0, 0 }, { 3.2, 44, 0, 0 }, { 3.6, 16, 0, 0 } },
			ArmL = { { 0, -6, 0, -4 }, { 2.6, -6, 0, -4 }, { 2.95, 128, -34, 0, e = "out" }, { 3.2, 128, -34, 0 }, { 3.6, -6, 0, -4 } },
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
	Moves.launch(s, { low = 1.35 })
	-- spins, sits down hard, hat drops over his eyes
	s:clip("fall", {
		length = 1.1, hold = true, fade = 0.05,
		keys = {
			Hips = { { 0, 0, 0, 0 }, { 0.3, 20, 160, 0, y = 0.7, z = 0.8, e = "out" }, { 0.55, 34, 330, 0, y = -1.6, z = 1.3, e = "fall" }, { 0.66, 28, 345, 0, y = -1.42, z = 1.3 }, { 0.8, 32, 345, 0, y = -1.62, z = 1.3 } },
			LegL = { { 0, 0, 0, 0 }, { 0.55, 74, 0, -18 } }, LegR = { { 0, 0, 0, 0 }, { 0.55, 74, 0, 18 } },
			ArmL = { { 0, 0, 0, 0 }, { 0.3, 60, 0, -70 }, { 0.6, 10, 0, -30 } }, ArmR = { { 0, 0, 0, 0 }, { 0.3, 60, 0, 70 }, { 0.6, 4, 0, 26 } },
			Head = { { 0, 0, 0, 0 }, { 0.5, 20, 0, 0 }, { 0.75, -26, 0, 10, e = "back" } },
			Hat = { { 0, 0, 0, 0 }, { 0.4, 0, 0, 0, y = 0.9, e = "out" }, { 0.72, -16, 0, 6, y = -0.2, z = -0.08, e = "fall" } },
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
	-- rings of sound swell out from the bell; sparks of it circle him
	s:aura(function(d, t, c)
		local bell = c.socket("Hand")
		for i = 0, 1 do
			local x = (t * 0.55 + i * 0.5) % 1
			d:ring(c.root * CFrame.new(0, 0.1, 0), 1.2 + x * 1.9, 0.12, GOLD, (1 - x) * 0.8 * c.power)
			d:ring(bell, 0.75 + x * 0.7, 0.07, PALE, (1 - x) * 0.7 * c.power)
		end
	end)
	s:aura(Aura.orbit({
		n = 3, radius = 1.8, y = 3, speed = 0.9, bob = 0.5,
		draw = function(d, at, i)
			-- a sharp spark of sound
			d:box(at * CFrame.Angles(0, i, math.rad(45)), Vector3.new(0.2, 0.2, 0.06), GOLD, 0.95)
			d:box(at * CFrame.Angles(0, i, 0), Vector3.new(0.05, 0.62, 0.05), PALE, 0.8)
		end,
	}))
	s:aura(Aura.motes({ n = 8, radius = 1.5, height = 4.6, color = PALE, size = 0.12, period = 2.6 }))
	s:aura(Aura.glow({ color = GOLD, range = 9, power = 0.25, bone = "Clapper" }))
end
