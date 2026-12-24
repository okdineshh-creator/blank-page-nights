--!strict
-- Belfry Guard: a tower keeper in dark plate with a church gate for a breastplate and a whole belfry on a pole.
-- Habit: knocks twice on her own gate, like a salute, and listens for an answer.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)
local Human = require(script.Parent.Parts.human)

local GOLD, PALE = Color3.fromHex("F5C542"), Color3.fromHex("E6CB84")

return function(s: Kit.Builder)
	s:palette({
		skin = "D3A283", shade = "946A58", wood = "65402A", woodDeep = "3A251C", iron = "44434F", steel = "7C7F92", slate = "2F5964", slateDeep = "1D3741",
		brass = "A87C3C", brassPale = "D6AE5E", hair = "8E3524", red = "7A2938", glow = "FFD15A", eye = "5F9BD0", ink = "1C1822",
	})
	s.info.height, s.info.radius = 7, 2.1

	s:bone("Hips", "Root", { 0, 2.78, 0 })
	s:bone("Chest", "Hips", { 0, 0.85, 0 })
	s:bone("Door", "Chest", { 0, 0.35, -0.92 }, { 5, 0, 0 })
	s:bone("Neck", "Chest", { 0, 1.42, -0.06 })
	s:bone("Head", "Neck", { 0, 0.05, -0.08 })

	-- cuirass and a skirt of plates, one row over the other
	s:ball("Chest", { 2.5, 2.3, 1.9 }, { 0, 0.4, 0.05 }, "iron", { mat = "metal" })
	s:ball("Chest", { 1.9, 1.5, 1.6 }, { 0, -0.4, 0.05 }, "woodDeep")
	s:ball("Hips", { 1.95, 1.2, 1.6 }, { 0, 0.05, 0.04 }, "woodDeep")
	s:cyl("Hips", 1.98, 0.3, { 0, 0.36, 0.04 }, "brass", { mat = "metal" })
	for row = 1, 2 do
		for i, a in { 28, -28, 84, -84, 144, -144 } do
			local r = math.rad(a)
			local out = 0.86 + row * 0.12
			s:soft("Hips", { 0.98, 0.86, 0.16 }, { math.sin(r) * out, 0.32 - row * 0.52, -math.cos(r) * (out - 0.12) }, if row == 1 then "iron" else "slate", 0.05,
				{ rot = { -13, -a, 0 }, mat = "metal", d = if row == 1 and i > 4 then 2 elseif row == 2 and i > 2 then 2 else 1 })
		end
	end
	s:box("Hips", { 0.7, 1.9, 0.1 }, { 0, -0.95, -1.12 }, "red", { rot = { -3, 0, 0 } })
	s:tri("Hips", { -0.35, -1.88, -1.07 }, { 0.35, -1.88, -1.07 }, { 0, -2.35, -1.04 }, 0.1, "red", { d = 2 })
	s:box("Hips", { 0.08, 1.9, 0.13 }, { 0, -0.95, -1.13 }, "brassPale", { rot = { -3, 0, 0 }, mat = "metal", d = 2 })

	-- the gate: a pointed arch of oak and iron, light behind the keyhole
	s:box("Door", { 1.72, 1.5, 0.22 }, { 0, -0.42, 0.06 }, "iron", { mat = "metal" })
	s:tri("Door", { -0.86, 0.3, 0.06 }, { 0.86, 0.3, 0.06 }, { 0, 1.28, 0.06 }, 0.22, "iron", { mat = "metal" })
	s:box("Door", { 1.46, 1.4, 0.26 }, { 0, -0.38, 0 }, "wood", { mat = "wood" })
	s:tri("Door", { -0.73, 0.3, 0 }, { 0.73, 0.3, 0 }, { 0, 1.1, 0 }, 0.26, "wood")
	s:box("Door", { 0.06, 2.0, 0.08 }, { 0, -0.08, -0.13 }, "ink", { d = 2, shadow = false, line = false })
	for _, y in { 0.18, -0.74 } do
		s:box("Door", { 1.5, 0.17, 0.1 }, { 0, y, -0.12 }, "iron", { mat = "metal", d = if y > 0 then 1 else 2 })
		s:mirror(function(side)
			s:cone("Door", 0.1, 0.16, { side * 0.55, y, -0.15 }, "steel", { mat = "metal", rot = { -90, 0, 0 }, d = 3 })
		end)
	end
	s:bone("Knocker", "Door", { -0.4, -0.12, -0.2 })
	s:ball("Knocker", { 0.2, 0.2, 0.16 }, { 0, 0, 0 }, "brassPale", { mat = "metal" })
	s:curve("Knocker", { { 0, 0, -0.04, 0.09 }, { -0.18, -0.12, -0.05, 0.09 }, { -0.2, -0.32, -0.05, 0.09 }, { 0, -0.44, -0.05, 0.1 }, { 0.2, -0.32, -0.05, 0.09 }, { 0.18, -0.12, -0.05, 0.09 }, { 0, 0, -0.04, 0.09 } }, 8, "brassPale", { mat = "metal", d = 2 })
	s:ball("Door", { 0.18, 0.2, 0.1 }, { 0.42, -0.2, -0.13 }, "glow", { mat = "neon" })
	s:wedge("Door", { 0.09, 0.28, 0.12 }, { 0.42, -0.38, -0.14 }, "glow", { mat = "neon", d = 2 })

	-- a long slate cloak
	s:cyl("Chest", 1.5, 0.3, { 0, 1.2, 0.08 }, "slateDeep", { d = 2 })
	local cloak = s:chain("Cloak", "Chest", 3, { 0, 1.1, 0.86 }, { 0, -1.45, 0 }, { -7, 0, 0 })
	s:sway(cloak, { stiff = 34, damp = 6, lift = 44, wind = 5 })
	s:soft(cloak[1], { 2.1, 1.6, 0.16 }, { 0, -0.7, 0 }, "slate", 0.05)
	s:soft(cloak[2], { 2.35, 1.6, 0.16 }, { 0, -0.7, 0 }, "slate", 0.05)
	s:mirror(function(side)
		s:tri(cloak[3], { side * 1.18, 0.1, 0 }, { side * 0.02, 0.1, 0 }, { side * 0.8, -1.25, 0 }, 0.14, "slate")
		s:box(cloak[2], { 0.12, 1.6, 0.2 }, { side * 1.14, -0.7, 0 }, "brass", { mat = "metal", d = 2 })
	end)

	-- shoulder plates like steep roofs, plate arms, iron gloves
	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 1.38, 1.0, 0.05 }, { if side > 0 then 20 else 14, 0, side * if side > 0 then 20 else 18 })
		s:ball("Arm" .. L, { 1.5, 1.1, 1.6 }, { side * 0.08, 0.12, 0 }, "slate", { mat = "metal" })
		s:cyl("Arm" .. L, 1.62, 0.14, { side * 0.1, 0.0, 0 }, "brass", { mat = "metal", rot = { 0, 0, side * -14 } })
		s:ball("Arm" .. L, { 1.3, 0.9, 1.4 }, { side * 0.16, -0.24, 0 }, "iron", { mat = "metal", d = 2 })
		s:cone("Arm" .. L, 0.34, 1.35, { side * 0.2, 0.5, 0 }, "slateDeep", { rot = { 0, 0, side * -18 } })
		s:ball("Arm" .. L, { 0.2, 0.2, 0.2 }, { side * 0.62, 1.82, 0 }, "brassPale", { mat = "metal", d = 3 })
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.06, -1.15, 0 } }, 0.84, 0.72, "iron", { mat = "metal" })
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.06, -1.2, 0 }, { if side > 0 then 62 else 26, 0, 0 })
		s:ball("Fore" .. L, { 0.86, 0.7, 0.86 }, { 0, 0, 0 }, "steel", { mat = "metal", d = 2 })
		s:tube("Fore" .. L, { { 0, -0.1, 0 }, { 0, -0.95, 0 } }, 0.72, 0.62, "iron", { mat = "metal" })
		s:cyl("Fore" .. L, 0.84, 0.14, { 0, -0.36, 0 }, "brass", { mat = "metal", d = 2 })
		s:cyl("Fore" .. L, 0.8, 0.14, { 0, -0.94, 0 }, "brass", { mat = "metal", d = 2 })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -1.17, 0 })
		s:ball("Hand" .. L, { 0.66, 0.68, 0.7 }, { 0, 0, 0 }, "iron", { mat = "metal" })
		s:ball("Hand" .. L, { 0.24, 0.42, 0.24 }, { side * -0.28, 0.06, -0.2 }, "iron", { mat = "metal", rot = { 20, 0, side * 30 }, d = 2 })
		-- legs in plate
		s:bone("Leg" .. L, "Hips", { side * 0.56, -0.2, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { side * 0.05, -1.0, 0 } }, 0.94, 0.78, "woodDeep")
		s:tube("Leg" .. L, { { side * 0.05, -1.0, 0 }, { side * 0.08, -2.0, 0.05 } }, 0.8, 0.62, "iron", { mat = "metal" })
		s:ball("Leg" .. L, { 0.74, 0.7, 0.56 }, { side * 0.05, -0.98, -0.28 }, "steel", { mat = "metal" })
		s:box("Leg" .. L, { 0.14, 0.9, 0.14 }, { side * 0.07, -1.5, -0.36 }, "brass", { mat = "metal", rot = { -4, 0, 0 }, d = 2 })
		s:bone("Foot" .. L, "Leg" .. L, { side * 0.08, -2.08, 0 })
		s:ball("Foot" .. L, { 0.84, 0.7, 0.9 }, { 0, -0.12, 0.02 }, "iron", { mat = "metal" })
		s:wedge("Foot" .. L, { 0.8, 0.52, 1.0 }, { 0, -0.18, -0.62 }, "iron", { mat = "metal" })
		s:box("Foot" .. L, { 0.86, 0.12, 1.6 }, { 0, -0.43, -0.32 }, "ink", { d = 2 })
	end)

	-- head: a tired, steady face under a helm shaped like a doorway, two red braids
	s:cyl("Neck", 0.56, 0.5, { 0, 0.02, 0 }, "shade", { d = 2 })
	Human.head(s, 1.16, { skin = "skin", shade = "shade", eye = "eye", brow = "hair", jaw = 1.0, tilt = 5, open = 1.3, on = "full", ears = false })
	s:ball("Head", { 1.0, 0.8, 1.06 }, { 0, 0.86, 0.1 }, "hair")
	s:ball("Head", { 0.98, 1.1, 0.6 }, { 0, 0.4, 0.36 }, "hair", { d = 2 })
	s:mirror(function(side, L)
		s:tube("Head", { { side * 0.05, 1.12, -0.4 }, { side * 0.42, 0.96, -0.42 }, { side * 0.52, 0.5, -0.24 } }, 0.28, 0.2, "hair")
		local rope = s:chain("Rope" .. L, "Head", 4, { side * 0.44, 0.3, 0.1 }, { 0, -0.5, 0 }, { 10, 0, side * 8 })
		for i = 1, 4 do
			s:ball(rope[i], { 0.36 - i * 0.03, 0.62, 0.34 - i * 0.03 }, { 0, -0.24, 0 }, "hair", { d = if i == 3 then 2 else 1 })
		end
		s:cyl(rope[4], 0.32, 0.16, { 0, -0.4, 0 }, "brassPale", { mat = "metal", d = 2 })
		s:sway(rope, { stiff = 60, damp = 6, lift = 50, wind = 4 })
		-- cheek plates that meet in a pointed arch over the brow
		s:box("Head", { 0.12, 0.95, 0.56 }, { side * 0.56, 0.72, -0.12 }, "iron", { mat = "metal", rot = { 6, side * 6, 0 } })
		s:box("Head", { 0.64, 0.14, 0.2 }, { side * 0.26, 1.24, -0.5 }, "brass", { mat = "metal", rot = { 0, side * -14, side * -34 } })
	end)
	s:ball("Head", { 1.24, 0.9, 1.34 }, { 0, 1.12, 0.1 }, "iron", { mat = "metal" })
	s:cone("Head", 0.3, 1.1, { 0, 1.42, 0.1 }, "slateDeep")
	s:ball("Head", { 0.18, 0.24, 0.12 }, { 0, 1.32, -0.56 }, "glow", { mat = "neon", d = 2 })
	s:mask("Head", { 1.02, 1.2, 0.6 }, { 0, 0.56, -0.3 }, { glow = "glow", drop = 0 })

	-- the belfry on its pole
	s:bone("Tower", "HandR", { 0, 0, -0.1 }, { -78.7, 36.6, -55 })
	s:cyl("Tower", 0.28, 5.3, { 0, -0.8, 0 }, "woodDeep", { mat = "wood" })
	s:cone("Tower", 0.26, 0.6, { 0, -3.0, 0 }, "iron", { mat = "metal", rot = { 180, 0, 0 } })
	s:cyl("Tower", 0.44, 0.5, { 0, 0, 0 }, "red", { d = 2 })
	s:cone("Tower", 0.8, 0.9, { 0, 2.04, 0 }, "iron", { rot = { 180, 0, 0 }, mat = "metal" })
	s:box("Tower", { 1.75, 0.22, 1.75 }, { 0, 2.1, 0 }, "iron", { mat = "metal" })
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		local x, z = math.cos(a) * 1.02, math.sin(a) * 1.02
		s:box("Tower", { 0.2, 1.3, 0.2 }, { x, 2.8, z }, "iron", { mat = "metal" })
		s:cone("Tower", 0.16, 0.8, { x, 3.5, z }, "slateDeep", { d = if i % 2 == 0 then 1 else 2 })
	end
	s:box("Tower", { 1.9, 0.18, 1.9 }, { 0, 3.42, 0 }, "brass", { mat = "metal" })
	s:cone("Tower", 1.02, 2.5, { 0, 3.5, 0 }, "slate")
	s:cyl("Tower", 1.5, 0.1, { 0, 4.2, 0 }, "slateDeep", { d = 2 })
	s:cyl("Tower", 0.86, 0.1, { 0, 5.0, 0 }, "slateDeep", { d = 2 })
	s:cone("Tower", 0.08, 0.7, { 0, 5.9, 0 }, "brassPale", { mat = "metal" })
	s:bone("Clang", "Tower", { 0, 3.3, 0 })
	s:ball("Clang", { 0.86, 1.0, 0.86 }, { 0, -0.46, 0 }, "brass", { mat = "metal" })
	s:cyl("Clang", 1.08, 0.16, { 0, -0.84, 0 }, "brassPale", { mat = "metal" })
	s:ball("Clang", { 0.32, 0.32, 0.32 }, { 0, -0.98, 0 }, "glow", { mat = "neon" })
	s:sway({ "Clang" }, { stiff = 40, damp = 2.5, lift = 38, wind = 5 })
	s:trail("Tower", { 0, 1.8, 0 }, { 0, 5.6, 0 }, "E6CB84")
	s:socket("Hand", "Tower", { 0, 4, 0 })
	s:socket("Mouth", "Head", { 0, 0.2, -0.6 })
	s:socket("Top", "Head", { 0, 1.9, 0 })

	-- ───── clips ─────
	s:clip("idle", {
		length = 5.6, loop = true,
		waves = { { "Hips", "y", 0.05, 2.8 }, { "Chest", "rx", 1.6, 2.8, 0.2 }, { "ArmR", "rz", 1, 2.8, 0.1 }, { "Hips", "rz", 0.8, 5.6 } },
		keys = {
			-- knock, knock ... nobody
			ArmL = { { 0, 0, 0, 0 }, { 1.7, 0, 0, 0 }, { 2.1, 65, 1, 29, e = "out" }, { 2.22, 53, 3, 41, e = "in" }, { 2.36, 65, 1, 29, e = "out" }, { 2.48, 53, 3, 41, e = "in" }, { 2.64, 63, 1, 31 }, { 3.9, 63, 1, 31 }, { 4.4, 0, 0, 0 } },
			ForeL = { { 0, 0, 0, 0 }, { 1.7, 0, 0, 0 }, { 2.1, -20, 0, 0, e = "out" }, { 2.22, -10, 0, 0, e = "in" }, { 2.36, -20, 0, 0, e = "out" }, { 2.48, -10, 0, 0, e = "in" }, { 3.9, -14, 0, 0 }, { 4.4, 0, 0, 0 } },
			Door = { { 0, 0, 0, 0 }, { 2.22, 0, 0, 0 }, { 2.26, 0, 0, 0, z = 0.07 }, { 2.34, 0, 0, 0 }, { 2.48, 0, 0, 0 }, { 2.52, 0, 0, 0, z = 0.07 }, { 2.6, 0, 0, 0 } },
			Knocker = { { 0, 0, 0, 0 }, { 2.22, 0, 0, 0 }, { 2.28, 26, 0, 0, e = "out" }, { 2.4, 0, 0, 0 }, { 2.48, 0, 0, 0 }, { 2.54, 26, 0, 0, e = "out" }, { 2.7, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 1.8, 0, 0, 0 }, { 2.1, -18, 4, 0 }, { 2.6, -20, 4, 0 }, { 2.95, -16, -20, -14, e = "back" }, { 3.7, -16, -20, -14 }, { 4.1, -20, 0, 0 }, { 4.7, 0, 0, 0 } },
			Chest = { { 0, 0, 0, 0 }, { 3.7, 0, 0, 0 }, { 4.1, -6, 0, 0, y = -0.06 }, { 4.8, 0, 0, 0 } },
		},
		faces = { { 0, "open" }, { 2.2, "happy" }, { 2.9, "open" }, { 3.8, "blink" }, { 4.3, "open" } }, cues = { { 2.22, "knock" }, { 2.48, "knock" } },
	})
	-- heavy steps, the whole tower sways over one shoulder
	Moves.walk(s, {
		time = 0.9, stride = 26, bob = 0.14, arms = 22, lean = 5, sway = 5, hold = { "ArmR", "ForeR" }, cue = "stomp",
		keys = { ArmR = { { 0, 30, 0, 0 }, { 0.45, 24, 0, 0 } }, ForeR = { { 0, 40, 0, 0 } }, Tower = { { 0, -30, 6, -22 }, { 0.45, -24, 6, -18 } } },
	})
	-- heaves the tower over her head, holds it there, brings it down
	s:clip("attack", {
		length = 2.4, hit = 1.4,
		keys = {
			Hips = { { 0, 0, 0, 0 }, { 0.28, -8, 10, 0, y = -0.35, e = "out" }, { 0.75, 10, -14, 0, y = 0.1, z = 0.4, e = "out" }, { 1.0, 14, -10, 0, y = 0.24, z = 0.5 }, { 1.2, 16, -8, 0, y = 0.34, z = 0.5 }, { 1.4, -14, 0, 0, y = -0.62, z = -0.7, e = "in" }, { 1.46, -14, 0, 0, y = -0.66, z = -0.7 }, { 1.56, -11, 0, 0, y = -0.5, z = -0.7, e = "out" }, { 1.8, -12, 0, 0, y = -0.55, z = -0.6 }, { 2.4, 0, 0, 0 } },
			Chest = { { 0, 0, 0, 0 }, { 0.28, -14, 18, 0, e = "out" }, { 0.75, 14, -22, 0, e = "out" }, { 1.2, 22, -26, 0 }, { 1.4, -34, 4, 0, e = "in" }, { 1.8, -30, 4, 0 }, { 2.4, 0, 0, 0 } },
			ArmR = { { 0, 0, 0, 0 }, { 0.28, -6, 0, 4, e = "out" }, { 0.75, 130, 0, -12, e = "out" }, { 1.2, 142, 0, -14 }, { 1.4, 58, 0, -20, e = "in" }, { 1.46, 56, 0, -20 }, { 1.56, 62, 0, -20, e = "out" }, { 1.8, 56, 0, -18 }, { 2.4, 0, 0, 0 } },
			ForeR = { { 0, 0, 0, 0 }, { 0.75, -24, 0, 0 }, { 1.2, -34, 0, 0 }, { 1.4, -46, 0, 0, e = "in" }, { 1.8, -44, 0, 0 }, { 2.4, 0, 0, 0 } },
			Tower = { { 0, 0, 0, 0 }, { 0.75, -44, 26, -58, e = "out" }, { 1.2, -54, 26, -50 }, { 1.4, -42, 0, 6, e = "in" }, { 1.46, -42, 0, 6 }, { 1.56, -38, 0, 5, e = "out" }, { 1.66, -42, 0, 6, e = "in" }, { 1.8, -42, 0, 6 }, { 2.1, -30, 0, 2 }, { 2.4, 0, 0, 0 } },
			ArmL = { { 0, 0, 0, 0 }, { 0.28, -20, 0, -14 }, { 0.75, 84, 0, -20, e = "out" }, { 1.2, 92, 0, -26 }, { 1.4, -46, 0, -30, e = "in" }, { 1.8, -40, 0, -26 }, { 2.4, 0, 0, 0 } },
			ForeL = { { 0, 0, 0, 0 }, { 0.75, -14, 0, 0 }, { 1.4, -10, 0, 0 }, { 2.4, 0, 0, 0 } },
			LegL = { { 0, 0, 0, 0 }, { 0.75, 30, 0, -6, e = "out" }, { 1.2, 36, 0, -6 }, { 1.4, 34, 0, -8, y = 0.4, e = "in" }, { 1.8, 30, 0, -8, y = 0.36 }, { 2.4, 0, 0, 0 } },
			LegR = { { 0, 0, 0, 0 }, { 0.75, -14, 0, 6, e = "out" }, { 1.2, -18, 0, 6 }, { 1.4, -20, 0, 8, y = 0.3, e = "in" }, { 1.8, -18, 0, 8, y = 0.3 }, { 2.4, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.75, -10, 10, 0 }, { 1.2, -14, 12, 0 }, { 1.4, 26, 0, 0, e = "in" }, { 1.8, 22, 0, 0 }, { 2.4, 0, 0, 0 } },
		},
		faces = { { 0, "angry" }, { 2.0, "open" } }, cues = { { 0.3, "heave" }, { 0.8, "clang" }, { 1.4, "crash" } },
	})
	Moves.hits(s, { low = 1.95, heavy = true, fall = "back", side = -1, hurt = { Door = { { 0, 0, 0, 0 }, { 0.06, 0, 0, 0, z = 0.16, e = "out" }, { 0.2, 0, 0, 0 } } } })
	-- the tower lands first, she drops beside it and catches it
	s:clip("spawn", {
		length = 1.1, fade = 0,
		keys = {
			Hips = { { 0, 0, 0, 0, y = 11 }, { 0.5, 0, 0, 0, y = -0.7, e = "fall" }, { 0.72, 0, 0, 0, y = 0.12, e = "out" }, { 0.95, 0, 0, 0 } },
			LegL = { { 0, 20, 0, -8 }, { 0.5, 10, 0, -14, y = 0.55, e = "in" }, { 0.72, 0, 0, 0 } }, LegR = { { 0, -20, 0, 8 }, { 0.5, -10, 0, 14, y = 0.55, e = "in" }, { 0.72, 0, 0, 0 } },
			ArmL = { { 0, 150, 0, -30 }, { 0.5, 120, 0, -40 }, { 0.7, -10, 0, 0, e = "in" }, { 0.95, 0, 0, 0 } },
			Head = { { 0, -14, 0, 0 }, { 0.5, -20, 0, 0 }, { 0.75, 8, 0, 0 }, { 1.0, 0, 0, 0 } },
		},
		faces = { { 0, "angry" }, { 0.8, "open" } }, cues = { { 0.5, "crash" } },
	})
	-- thumps the pole on the floor and beats the door with her fist
	s:clip("cheer", {
		length = 1.0, loop = true,
		keys = {
			ArmR = { { 0, 0, 0, 0 }, { 0.2, 26, 0, 0, e = "out" }, { 0.34, -2, 0, 0, e = "in" }, { 0.7, 26, 0, 0, e = "out" }, { 0.84, -2, 0, 0, e = "in" } },
			ArmL = { { 0, 65, 1, 29 }, { 0.12, 53, 3, 41, e = "in" }, { 0.36, 65, 1, 29 }, { 0.6, 53, 3, 41, e = "in" }, { 0.84, 65, 1, 29 } }, ForeL = { { 0, -20, 0, 0 }, { 0.12, -10, 0, 0, e = "in" }, { 0.36, -20, 0, 0 }, { 0.6, -10, 0, 0, e = "in" } },
			Hips = { { 0, 0, 0, 0 }, { 0.17, 0, 0, 3, y = 0.22, e = "out" }, { 0.34, 0, 0, 0, y = -0.12, e = "in" }, { 0.5, 0, 0, 0 }, { 0.67, 0, 0, -3, y = 0.22, e = "out" }, { 0.84, 0, 0, 0, y = -0.12, e = "in" } },
			Head = { { 0, 6, 0, 6 }, { 0.5, 6, 0, -6 } },
		},
		faces = { { 0, "happy" } }, cues = { { 0.34, "tap" }, { 0.84, "tap" } },
	})
	Moves.settle(s)

	-- ───── aura: warm light leaks out of the keyhole, rings and sparks of sound leave the belfry ─────
	s:aura(function(d, t, c)
		local door = c.bone("Door")
		local key = door * CFrame.new(0.42, -0.2, -0.3)
		local k = c.power * (0.75 + 0.25 * math.sin(t * 2.1))
		d:light(key.Position, GOLD, 8, 0.2 * k)
		local bell = c.socket("Hand")
		for i = 0, 1 do
			local x = (t * 0.5 + i * 0.5) % 1
			d:ring(bell * CFrame.new(0, -1.3, 0), 1.5 + x * 1.3, 0.1, GOLD, (1 - x) * 0.8 * c.power)
		end
		d:ring(c.root * CFrame.new(0, 0.1, 0), 2.7 + 0.1 * math.sin(t * 2), 0.14, GOLD, 0.5 * c.power)
		-- sparks of sound rise from the bell
		for i = 1, if d.low then 3 else 7 do
			local up = (t * 0.45 + i / 7) % 1
			local a = i * 2.4 + t * 0.6
			local at = bell * CFrame.new(math.cos(a) * (0.9 + up), -1.2 + up * 3.2, math.sin(a) * (0.9 + up)) * CFrame.Angles(t + i, i, 0.8)
			d:box(at, Vector3.new(0.1, 0.24, 0.1), PALE, (1 - up) * c.power)
		end
	end)
end
