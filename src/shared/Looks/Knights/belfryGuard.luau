--!strict
-- Belfry Guard: a big, patient knight with a church door for a breastplate and a whole bell tower on a pole.
-- Habit: knocks on the door, waits, and is a little sad that nobody answers.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)

local GOLD, PALE = Color3.fromHex("F5C542"), Color3.fromHex("FFF0B3")

return function(s: Kit.Builder)
	s:palette({
		skin = "F0BE94", wood = "8F5630", woodDeep = "5B3322", iron = "383444", roof = "2F7F86", roofDeep = "1D5560", brass = "E0A33C", brassPale = "FFE08A",
		hair = "B8432A", rope = "F3E9D2", red = "C8324B", glow = "FFDD66", eye = "4F7FB0", cheek = "E58E72",
	})
	s.info.height, s.info.radius = 7, 2.1

	s:bone("Hips", "Root", { 0, 1.9, 0 })
	s:bone("Chest", "Hips", { 0, 0.85, 0 })
	s:bone("Door", "Chest", { 0, 0.05, -1.16 }, { 5, 0, 0 })
	s:bone("Neck", "Chest", { 0, 1.62, -0.12 })
	s:bone("Head", "Neck", { 0, 0.05, -0.12 })

	-- body: a barrel in iron rings, short wooden skirt plates
	s:ball("Chest", { 3.0, 3.1, 2.5 }, { 0, 0.25, 0.05 }, "woodDeep")
	s:cyl("Chest", 2.92, 0.26, { 0, 0.75, 0.05 }, "iron", { mat = "metal" })
	s:cyl("Chest", 2.94, 0.26, { 0, -0.35, 0.05 }, "iron", { mat = "metal", d = 2 })
	s:ball("Hips", { 2.5, 1.5, 2.1 }, { 0, 0.05, 0.04 }, "woodDeep")
	s:cyl("Hips", 2.5, 0.34, { 0, 0.36, 0.04 }, "brass", { mat = "metal" })
	for i, a in { 0, 62, -62, 122, -122, 180 } do
		local r = math.rad(a)
		s:box("Hips", { 1.02, 1.05, 0.2 }, { math.sin(r) * 1.18, -0.26, -math.cos(r) * 1.06 }, if i % 2 == 0 then "roof" else "roofDeep", { rot = { -14, -a, 0 }, d = if i > 3 then 2 else 1 })
	end

	-- the door: arched, planked, with long hinges, a knocker and light in the keyhole
	s:box("Door", { 2.36, 2.0, 0.24 }, { 0, -0.45, 0.06 }, "iron", { mat = "metal" })
	s:cyl("Door", 2.36, 0.24, { 0, 0.55, 0.06 }, "iron", { mat = "metal", rot = { 90, 0, 0 } })
	s:box("Door", { 2.06, 1.86, 0.3 }, { 0, -0.4, 0 }, "wood")
	s:cyl("Door", 2.06, 0.3, { 0, 0.55, 0 }, "wood", { rot = { 90, 0, 0 } })
	for i = -1, 1 do
		s:box("Door", { 0.06, if i == 0 then 2.8 else 2.5, 0.05 }, { i * 0.52, if i == 0 then 0.1 else -0.04, -0.15 }, "woodDeep", { d = 2, shadow = false })
	end
	for _, y in { 0.62, -0.86 } do
		s:box("Door", { 1.5, 0.2, 0.08 }, { 0.3, y, -0.18 }, "iron", { mat = "metal", d = 2 })
		s:ball("Door", { 0.36, 0.36, 0.14 }, { -0.48, y, -0.18 }, "iron", { mat = "metal", d = 2 })
	end
	s:bone("Knocker", "Door", { -0.62, 0.14, -0.24 })
	s:ball("Knocker", { 0.24, 0.24, 0.2 }, { 0, 0, 0 }, "brassPale", { mat = "metal" })
	s:curve("Knocker", { { 0, 0, -0.04, 0.1 }, { -0.22, -0.13, -0.05, 0.1 }, { -0.24, -0.38, -0.05, 0.11 }, { 0, -0.54, -0.05, 0.13 }, { 0.24, -0.38, -0.05, 0.11 }, { 0.22, -0.13, -0.05, 0.1 }, { 0, 0, -0.04, 0.1 } }, 9, "brassPale", { mat = "metal", d = 2 })
	s:ball("Door", { 0.24, 0.26, 0.1 }, { 0.62, -0.02, -0.16 }, "glow", { mat = "neon" })
	s:wedge("Door", { 0.1, 0.34, 0.16 }, { 0.62, -0.24, -0.17 }, "glow", { mat = "neon", d = 2 })

	-- turret roofs on the shoulders, thick arms, iron gloves
	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 1.62, 1.0, 0.05 }, { if side > 0 then 20 else 14, 0, side * if side > 0 then 20 else 18 })
		s:cone("Arm" .. L, 1.0, 1.15, { side * 0.06, 0.12, 0 }, "roof", { rot = { 0, 0, side * -12 } })
		s:cyl("Arm" .. L, 2.06, 0.16, { side * 0.06, 0.08, 0 }, "brass", { mat = "metal", rot = { 0, 0, side * -12 } })
		s:cyl("Arm" .. L, 1.36, 0.08, { side * 0.13, 0.5, 0 }, "roofDeep", { rot = { 0, 0, side * -12 }, d = 2 })
		s:ball("Arm" .. L, { 0.26, 0.26, 0.26 }, { side * 0.32, 1.28, 0 }, "brassPale", { mat = "metal", d = 2 })
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.06, -1.1, 0 } }, 1.0, 0.94, "rope")
		s:cyl("Arm" .. L, 1.02, 0.18, { side * 0.04, -0.62, 0 }, "red", { d = 2 })
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.06, -1.15, 0 }, { if side > 0 then 62 else 26, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.85, 0 } }, 0.9, 1.0, "skin")
		s:cyl("Fore" .. L, 1.06, 0.5, { 0, -0.62, 0 }, "iron", { mat = "metal" })
		s:cyl("Fore" .. L, 1.12, 0.1, { 0, -0.36, 0 }, "brass", { mat = "metal", d = 2 })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -1.12, 0 })
		s:ball("Hand" .. L, { 0.92, 0.86, 0.92 }, { 0, 0, 0 }, "iron", { mat = "metal" })
		s:ball("Hand" .. L, { 0.32, 0.5, 0.32 }, { side * -0.36, 0.06, -0.24 }, "iron", { mat = "metal", rot = { 20, 0, side * 30 }, d = 2 })
		-- legs like pillars
		s:bone("Leg" .. L, "Hips", { side * 0.74, -0.2, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { side * 0.06, -0.85, 0 } }, 1.0, 0.95, "woodDeep")
		s:bone("Foot" .. L, "Leg" .. L, { side * 0.08, -1.18, 0 })
		s:cyl("Foot" .. L, 1.12, 0.62, { 0, 0.06, 0 }, "iron", { mat = "metal" })
		s:cyl("Foot" .. L, 1.24, 0.14, { 0, 0.38, 0 }, "brass", { mat = "metal", d = 2 })
		s:ball("Foot" .. L, { 1.2, 0.8, 1.5 }, { 0, -0.2, -0.26 }, "iron", { mat = "metal" })
		s:box("Foot" .. L, { 1.16, 0.16, 1.6 }, { 0, -0.44, -0.16 }, "woodDeep", { d = 2 })
	end)

	-- head: round, kind, with two braids that are bell ropes
	s:ball("Head", { 1.86, 1.76, 1.7 }, { 0, 0.72, 0 }, "skin")
	s:ball("Head", { 2.04, 1.5, 1.86 }, { 0, 1.08, 0.18 }, "hair")
	s:ball("Head", { 1.7, 1.2, 0.9 }, { 0, 0.62, 0.56 }, "hair", { d = 2 })
	s:mirror(function(side, L)
		-- centre parting
		s:ball("Head", { 1.1, 0.5, 0.4 }, { side * 0.44, 1.36, -0.68 }, "hair", { rot = { -20, side * -20, side * -30 }, shadow = false })
		s:ball("Head", { 0.34, 0.9, 0.5 }, { side * 0.88, 0.84, -0.3 }, "hair", { d = 2, shadow = false })
		s:ball("Head", { 0.36, 0.17, 0.1 }, { side * 0.6, 0.36, -0.7 }, "cheek", { rot = { 0, side * -26, 0 }, d = 2, shadow = false, on = "full" })
		local rope = s:chain("Rope" .. L, "Head", 4, { side * 0.56, 0.5, 0.95 }, { 0, -0.56, 0 }, { -28, 0, side * 10 })
		s:ball(rope[1], { 0.5, 0.74, 0.5 }, { 0, -0.24, 0 }, "hair")
		s:ball(rope[2], { 0.46, 0.7, 0.46 }, { 0, -0.24, 0 }, "hair")
		s:cyl(rope[2], 0.5, 0.12, { 0, -0.52, 0 }, "brass", { mat = "metal", d = 2 })
		-- the striped grip of a bell rope
		s:ball(rope[3], { 0.46, 0.5, 0.46 }, { 0, -0.14, 0 }, "red")
		s:ball(rope[3], { 0.48, 0.4, 0.48 }, { 0, -0.42, 0 }, "rope")
		s:ball(rope[4], { 0.46, 0.4, 0.46 }, { 0, -0.12, 0 }, "red")
		s:ball(rope[4], { 0.34, 0.5, 0.34 }, { 0, -0.42, 0 }, "rope", { d = 2 })
		s:sway(rope, { stiff = 60, damp = 6, lift = 50, wind = 4 })
	end)
	-- iron headband with a small arch in the middle, like a doorway
	s:cyl("Head", 2.02, 0.22, { 0, 1.34, 0.1 }, "iron", { mat = "metal", rot = { -10, 0, 0 } })
	s:cyl("Head", 0.62, 0.16, { 0, 1.5, -0.86 }, "brass", { mat = "metal", rot = { 78, 0, 0 } })
	s:ball("Head", { 0.26, 0.3, 0.12 }, { 0, 1.5, -0.96 }, "glow", { mat = "neon", d = 2 })
	s:eyes("Head", { 0.38, 0.66, -0.79 }, { 0.32, 0.44 }, "eye", { brow = "hair", tilt = -8, turn = 16, on = "full" })
	s:mask("Head", { 1.76, 1.44, 0.76 }, { 0, 0.62, -0.54 }, { glow = "glow", drop = -0.04 })
	s:ball("Head", { 0.2, 0.18, 0.18 }, { 0, 0.44, -0.86 }, "cheek", { d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.36, 0.06, 0.07 }, { 0, 0.2, -0.78 }, "woodDeep", { face = "open|blink", d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.56, 0.2, 0.09 }, { 0, 0.2, -0.77 }, "rope", { face = "angry", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.34, 0.26, 0.1 }, { 0, 0.18, -0.76 }, "woodDeep", { face = "hurt", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.5, 0.28, 0.1 }, { 0, 0.2, -0.76 }, "woodDeep", { face = "happy", d = 2, shadow = false, on = "full" })

	-- the bell tower on its pole
	s:bone("Tower", "HandR", { 0, 0, -0.1 }, { -78.7, 36.6, -55 })
	s:cyl("Tower", 0.34, 4.4, { 0, -0.35, 0 }, "wood", { mat = "wood" })
	s:cyl("Tower", 0.5, 0.4, { 0, -2.38, 0 }, "iron", { mat = "metal", d = 2 })
	s:cyl("Tower", 0.46, 0.16, { 0, 1.4, 0 }, "brass", { mat = "metal", d = 2 })
	s:cone("Tower", 0.85, 0.7, { 0, 2.04, 0 }, "wood", { rot = { 180, 0, 0 } })
	s:cyl("Tower", 2.1, 0.22, { 0, 2.1, 0 }, "wood", { mat = "wood" })
	s:cyl("Tower", 2.24, 0.1, { 0, 2.16, 0 }, "brass", { mat = "metal", d = 2 })
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		s:cyl("Tower", 0.17, 1.2, { math.cos(a) * 0.86, 2.76, math.sin(a) * 0.86 }, "wood", { mat = "wood" })
	end
	s:cone("Tower", 1.42, 1.9, { 0, 3.32, 0 }, "roof")
	s:cyl("Tower", 2.9, 0.14, { 0, 3.32, 0 }, "brass", { mat = "metal" })
	s:cyl("Tower", 2.06, 0.1, { 0, 3.86, 0 }, "roofDeep", { d = 2 })
	s:cyl("Tower", 1.3, 0.1, { 0, 4.36, 0 }, "roofDeep", { d = 2 })
	s:ball("Tower", { 0.36, 0.36, 0.36 }, { 0, 5.2, 0 }, "brassPale", { mat = "metal" })
	s:bone("Clang", "Tower", { 0, 3.2, 0 })
	s:ball("Clang", { 0.94, 1.0, 0.94 }, { 0, -0.4, 0 }, "brass", { mat = "metal" })
	s:cyl("Clang", 1.18, 0.16, { 0, -0.76, 0 }, "brassPale", { mat = "metal" })
	s:ball("Clang", { 0.34, 0.34, 0.34 }, { 0, -0.9, 0 }, "glow", { mat = "neon" })
	s:sway({ "Clang" }, { stiff = 40, damp = 2.5, lift = 38, wind = 5 })
	s:trail("Tower", { 0, 1.8, 0 }, { 0, 5, 0 }, "FFF0B3")
	s:socket("Hand", "Tower", { 0, 4, 0 })
	s:socket("Mouth", "Head", { 0, 0.2, -0.9 })
	s:socket("Top", "Head", { 0, 1.9, 0 })

	-- ───── animation ─────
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
	Moves.hits(s, { low = 1.15, heavy = true, fall = "back", side = -1, hurt = { Door = { { 0, 0, 0, 0 }, { 0.06, 0, 0, 0, z = 0.16, e = "out" }, { 0.2, 0, 0, 0 } } } })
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

	-- ───── aura: warm light leaks out of the keyhole, paper bats of sound circle the tower ─────
	s:aura(function(d, t, c)
		local door = c.bone("Door")
		local key = door * CFrame.new(0.62, -0.06, -0.3)
		local k = c.power * (0.75 + 0.25 * math.sin(t * 2.1))
		d:beam(key.Position, (key * CFrame.new(0.5, -2.5, -2.6)).Position, 0.14, PALE, 0.16 * k)
		d:beam(key.Position, (key * CFrame.new(0.5, -2.5, -2.6)).Position, 0.4, GOLD, 0.08 * k)
		d:light(key.Position, GOLD, 8, 0.6 * k)
		local bell = c.socket("Hand")
		for i = 0, 1 do
			local x = (t * 0.5 + i * 0.5) % 1
			d:ring(bell * CFrame.new(0, -1.3, 0), 1.5 + x * 1.3, 0.1, GOLD, (1 - x) * 0.8 * c.power)
		end
		d:ring(c.root * CFrame.new(0, 0.1, 0), 2.7 + 0.1 * math.sin(t * 2), 0.14, GOLD, 0.5 * c.power)
		for i = 1, if d.low then 2 else 4 do
			local a = i * 1.571 + t * 1.3
			local at = bell * CFrame.new(math.cos(a) * 2.1, math.sin(t * 2 + i) * 0.4 - 0.6, math.sin(a) * 2.1) * CFrame.Angles(0, -a, 0)
			local flap = math.sin(t * 11 + i) * 0.6
			d:box(at * CFrame.Angles(0, 0, flap) * CFrame.new(0.17, 0, 0), Vector3.new(0.34, 0.05, 0.24), PALE, 0.9 * c.power)
			d:box(at * CFrame.Angles(0, 0, -flap) * CFrame.new(-0.17, 0, 0), Vector3.new(0.34, 0.05, 0.24), PALE, 0.9 * c.power)
		end
	end)
end
