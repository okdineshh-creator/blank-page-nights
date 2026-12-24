--!strict
-- Diver Guard: a deep sea diver on dry land. The last of the sea is inside his helmet, so he still swims, slowly, everywhere.
-- Habit: his small fish passes in front of his eyes; he knocks on the glass to say hello. The pump boat floats behind him.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)



return function(s: Kit.Builder)
	s:palette({
		brass = "DDA044", copper = "A9643A", canvas = "EFDDB6", fold = "D3B988", rubber = "3C4668", lead = "5C6884", water = "3FA9E0",
		skin = "F0BC94", hair = "57A07C", red = "E4523E", cork = "D9A066", dark = "20264A", eye = "2F6FA8", foam = "E4FAFF", glow = "7FE3FF", cheek = "F08A78",
	})
	s.info.height = 7.1

	s:bone("Hips", "Root", { 0, 2.05, 0 })
	s:bone("Chest", "Hips", { 0, 0.7, 0 })
	s:bone("Neck", "Chest", { 0, 1.85, 0 })
	s:bone("Head", "Neck", { 0, 0.1, -0.05 })

	-- a suit with too much air in it
	s:ball("Chest", { 2.9, 2.6, 2.4 }, { 0, 0.72, 0 }, "canvas")
	s:ball("Hips", { 2.56, 1.8, 2.2 }, { 0, -0.02, 0 }, "canvas")
	s:cyl("Hips", 2.62, 0.34, { 0, 0.42, 0 }, "rubber")
	for i = -1, 1 do
		s:box("Hips", { 0.56, 0.6, 0.3 }, { i * 0.74, 0.34, -1.24 + math.abs(i) * 0.2 }, "lead", { rot = { 0, i * -28, 0 }, d = if i == 0 then 1 else 2 })
	end
	s:cyl("Chest", 2.9, 0.18, { 0, 1.42, 0 }, "copper", { mat = "metal" })
	s:cyl("Chest", 2.56, 0.5, { 0, 1.66, 0 }, "brass", { mat = "metal" })
	for i = 0, 5 do
		local a = i * math.pi / 3 + 0.52
		s:ball("Chest", { 0.24, 0.22, 0.24 }, { 1.32 * math.sin(a), 1.54, 1.32 * math.cos(a) }, "brass", { mat = "metal", d = 2 })
	end
	-- a dial that says there is plenty of water
	s:cyl("Chest", 0.86, 0.2, { 0.52, 0.72, -1.2 }, "brass", { mat = "metal", rot = { 84, 0, 0 } })
	s:cyl("Chest", 0.68, 0.23, { 0.52, 0.72, -1.21 }, "foam", { rot = { 84, 0, 0 }, d = 2 })
	s:box("Chest", { 0.07, 0.34, 0.05 }, { 0.6, 0.8, -1.33 }, "red", { rot = { 6, 0, -40 }, d = 2 })
	s:tube("Chest", { { -1.0, 1.4, -0.9 }, { -0.6, 0.6, -1.28 }, { 0.1, 0.66, -1.32 } }, 0.2, 0.2, "rubber", { d = 2 })

	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 1.42, 1.1, 0 }, { 8, 0, side * 20 })
		s:ball("Arm" .. L, { 1.3, 1.26, 1.3 }, { side * 0.05, 0, 0 }, "canvas")
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.1, -1.05, 0 } }, 1.02, 0.98, "canvas")
		s:cyl("Arm" .. L, 1.1, 0.2, { side * 0.05, -0.5, 0 }, "rubber", { d = 2 })
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.1, -1.08, 0 }, { if side > 0 then 66 else 34, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.72, 0 } }, 0.98, 0.9, "canvas")
		s:cyl("Fore" .. L, 1.06, 0.26, { 0, -0.72, 0 }, "brass", { mat = "metal" })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -1.12, 0 })
		s:ball("Hand" .. L, { 0.94, 0.94, 0.9 }, { 0, 0, 0 }, "rubber")
		s:ball("Hand" .. L, { 0.36, 0.64, 0.36 }, { side * -0.44, 0.02, -0.2 }, "rubber", { rot = { 20, 0, side * 34 } })
		s:bone("Leg" .. L, "Hips", { side * 0.72, -0.36, 0 })
		s:tube("Leg" .. L, { { 0, 0.1, 0 }, { side * 0.04, -1.0, 0 } }, 1.24, 1.2, "canvas")
		s:cyl("Leg" .. L, 1.3, 0.2, { side * 0.02, -0.44, 0 }, "rubber", { d = 2 })
		-- boots of lead
		s:bone("Foot" .. L, "Leg" .. L, { side * 0.04, -1.24, 0 })
		s:cyl("Foot" .. L, 1.34, 0.62, { 0, 0.2, 0 }, "rubber")
		s:ball("Foot" .. L, { 1.4, 1.0, 1.9 }, { 0, 0.02, -0.4 }, "rubber")
		s:ball("Foot" .. L, { 1.46, 0.96, 1.2 }, { 0, 0, -0.84 }, "copper", { mat = "metal" })
		s:box("Foot" .. L, { 1.36, 0.36, 2.36 }, { 0, -0.28, -0.32 }, "lead")
		s:box("Foot" .. L, { 1.5, 0.2, 0.3 }, { 0, 0.34, -0.42 }, "brass", { mat = "metal", rot = { 24, 0, 0 }, d = 2 })
	end)
	-- a patch from an earlier shark
	s:box("LegL", { 0.6, 0.56, 0.1 }, { -0.08, -0.16, -0.6 }, "red", { rot = { 4, 0, 9 }, d = 2 })

	-- the helmet: a window with the last of the sea behind it
	s:ball("Head", { 2.76, 2.7, 2.7 }, { 0, 1.1, 0 }, "brass", { mat = "metal" })
	s:cyl("Head", 2.82, 0.2, { 0, 1.1, 0.1 }, "copper", { mat = "metal", rot = { 90, 0, 0 }, d = 2 })
	s:cyl("Head", 2.2, 0.5, { 0, 1.08, -1.02 }, "copper", { mat = "metal", rot = { 90, 0, 0 } })
	s:cyl("Head", 1.86, 0.54, { 0, 1.08, -1.04 }, "water", { rot = { 90, 0, 0 } })
	for i = 0, 5 do
		local a = i * math.pi / 3 + 0.52
		s:ball("Head", { 0.22, 0.22, 0.2 }, { 1.0 * math.sin(a), 1.08 + 1.0 * math.cos(a), -1.28 }, "brass", { mat = "metal", d = 3 })
	end
	s:ball("Head", { 1.5, 1.44, 0.6 }, { 0, 1.0, -1.18 }, "skin")
	s:mirror(function(side)
		s:cyl("Head", 0.96, 0.3, { side * 1.24, 1.16, 0 }, "copper", { mat = "metal", rot = { 0, 0, 90 } })
		s:cyl("Head", 0.7, 0.34, { side * 1.25, 1.16, 0 }, "water", { rot = { 0, 0, 90 }, d = 2 })
		s:box("Head", { 0.1, 0.8, 0.1 }, { side * 1.42, 1.16, -0.12 }, "brass", { mat = "metal", d = 3 })
		s:box("Head", { 0.1, 0.8, 0.1 }, { side * 1.42, 1.16, 0.12 }, "brass", { mat = "metal", d = 3 })
		s:ball("Head", { 0.3, 0.16, 0.1 }, { side * 0.5, 0.74, -1.42 }, "cheek", { d = 3, shadow = false, on = "full" })
	end)
	s:cyl("Head", 0.62, 0.4, { 0, 2.5, 0.1 }, "copper", { mat = "metal" })
	s:ball("Head", { 0.44, 0.4, 0.44 }, { 0, 2.76, 0.1 }, "red")
	-- hair that still floats
	s:bone("Hair", "Head", { 0, 1.6, -1.3 })
	for i, x in { -0.42, -0.14, 0.16, 0.44 } do
		s:cone("Hair", 0.2, 0.62 - 0.1 * math.abs(i - 2.5), { x, -0.1, 0 }, "hair", { rot = { -12, 0, x * -40 }, shadow = false, d = if i == 2 or i == 3 then 1 else 2 })
	end
	s:eyes("Head", { 0.34, 1.06, -1.46 }, { 0.32, 0.46 }, "eye", { brow = "hair", tilt = -4, turn = 6, on = "full" })
	s:mask("Head", { 1.44, 1.4, 0.4 }, { 0, 1.0, -1.32 }, { glow = "glow", drop = 0.06 })
	s:ball("Head", { 0.3, 0.1, 0.08 }, { 0, 0.62, -1.46 }, "dark", { face = "open|blink", d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.36, 0.08, 0.06 }, { 0, 0.62, -1.46 }, "dark", { face = "angry", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.28, 0.34, 0.1 }, { 0, 0.6, -1.45 }, "dark", { face = "hurt", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.5, 0.32, 0.1 }, { 0, 0.62, -1.45 }, "dark", { face = "happy", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 1.86, 1.86, 0.74 }, { 0, 1.08, -1.2 }, "glow", { mat = "glass", a = 0.22, shadow = false, d = 2 })
	-- his fish
	s:bone("Fish", "Head", { 0.52, 0.5, -1.62 })
	s:ball("Fish", { 0.4, 0.24, 0.14 }, { 0, 0, 0 }, "red", { shadow = false })
	s:tri("Fish", { 0.16, 0, 0 }, { 0.36, 0.14, 0 }, { 0.36, -0.14, 0 }, 0.05, "red", { shadow = false, d = 2 })
	s:ball("Fish", { 0.07, 0.07, 0.07 }, { -0.12, 0.04, -0.06 }, "dark", { shadow = false, d = 3 })

	-- the hose, and the pump boat it belongs to
	s:bone("Hose", "Head", { 0.1, 1.7, 1.16 }, { 10, 0, 0 })
	s:curve("Hose", { { 0, 0, -0.2, 0.42 }, { 0.05, 0.3, 0.4, 0.4 }, { 0.25, 1.1, 0.66, 0.38 }, { 0.5, 1.7, 0.4, 0.36 } }, 7, "rubber")
	s:bone("Boat", "Hose", { 0.62, 2.05, 0.3 }, { -8, 34, 5 })
	s:ball("Boat", { 1.2, 1.05, 2.5 }, { 0, 0.02, 0 }, "red")
	s:ball("Boat", { 1.26, 0.42, 2.56 }, { 0, 0.3, 0 }, "foam")
	s:ball("Boat", { 1.0, 0.36, 2.2 }, { 0, 0.4, 0 }, "copper", { d = 2 })
	s:box("Boat", { 0.6, 0.56, 0.7 }, { 0, 0.74, 0.3 }, "foam")
	s:box("Boat", { 0.76, 0.14, 0.88 }, { 0, 1.06, 0.3 }, "red")
	s:cyl("Boat", 0.3, 0.18, { 0.32, 0.78, 0.2 }, "water", { rot = { 0, 0, 90 }, d = 3 })
	s:cyl("Boat", 0.08, 1.2, { 0, 0.96, -0.56 }, "cork", { d = 2 })
	s:tri("Boat", { 0, 1.52, -0.54 }, { 0, 1.1, -0.54 }, { 0.62, 1.3, -0.3 }, 0.05, "glow", { d = 2 })
	s:sway({ "Hose", "Boat" }, { stiff = 30, damp = 4, lift = 22, wind = 4 })

	-- a harpoon with a cork on the point, safety first
	s:bone("Harpoon", "HandR", { 0, 0, -0.1 }, { -73.3, 9.5, -33 })
	s:cyl("Harpoon", 0.24, 5.0, { 0, 0.5, 0 }, "copper")
	s:cyl("Harpoon", 0.36, 0.4, { 0, 2.7, 0 }, "brass", { mat = "metal" })
	s:cone("Harpoon", 0.34, 1.2, { 0, 2.9, 0 }, "lead", { mat = "metal" })
	s:mirror(function(side)
		s:cone("Harpoon", 0.14, 0.6, { side * 0.1, 3.2, 0 }, "lead", { mat = "metal", rot = { 0, 0, side * -140 }, d = 2 })
	end)
	s:ball("Harpoon", { 0.5, 0.46, 0.5 }, { 0, 4.06, 0 }, "cork")
	s:trail("Harpoon", { 0, 2, 0 }, { 0, 4, 0 }, "glow")

	s:socket("Hand", "Harpoon", { 0, 3.6, 0 })
	s:socket("Mouth", "Head", { 0, 0.6, -1.7 })
	s:socket("Valve", "Head", { 0, 3.0, 0.1 })
	s:socket("Top", "Head", { 0, 3.4, 0 })

	local J = Moves.join
	-- a frog's stroke: gather (1), then stretched and gliding (0)
	local function swim(gather: number): any
		return {
			ArmL = { 150 - 100 * gather, 0, -20 - 70 * gather }, ForeL = { -30 + 50 * gather, 0, 0 },
			LegL = { 10 + 60 * gather, 0, -6 - 44 * gather }, LegR = { 10 + 60 * gather, 0, 6 + 44 * gather }, FootL = { -30 * gather, 0, 0 }, FootR = { -30 * gather, 0, 0 },
			Chest = { 10 - 14 * gather, 0, 0 }, Head = { 6 - 10 * gather, 0, 0 },
		}
	end
	local up = { ArmR = { 118, 0, 16 }, ForeR = { -46, 0, 0 }, Harpoon = { -62, 0, 6 } }
	-- he drifts a little even when he stands
	local drift: { any } = { { "Hips", "y", 0.14, 3.5 }, { "Chest", "rx", 2, 3.5, 0.2 }, { "ArmL", "rz", -9, 3.5, 0.15 }, { "ArmL", "rx", 8, 7 }, { "ForeL", "rx", 10, 3.5, 0.35 }, { "Hair", "rz", 9, 1.75 }, { "Hair", "rx", 6, 3.5 }, { "Boat", "rz", 7, 2.33 }, { "Boat", "y", 0.16, 3.5, 0.3 }, { "Fish", "y", 0.07, 1.75 }, { "Harpoon", "rz", 2, 3.5 } }
	local knock = { ArmL = { 62, 0, -128 }, ForeL = { 62, 0, 0 } }
	s:clip("idle", {
		length = 7, loop = true, waves = drift,
		keys = Moves.poses({
			{ 0, {} }, { 1, {} }, { 1.7, { Fish = { 0, 0, 0, -0.5, 0.62 }, Head = { 0, 10, 0 } } }, { 2.3, { Fish = { 0, 0, 0, -1.05, 0.6 }, Head = { 0, 26, 4 } } }, { 2.36, { Fish = { 0, 180, 0, -1.05, 0.6 }, Head = { 0, 26, 4 } }, "hold" },
			{ 2.9, J(knock, { Fish = { 0, 180, 0, -0.9, 0.4 }, Head = { 0, 14, 8 } }) }, { 3.02, J(knock, { ForeL = { 88, 0, 0 }, Fish = { 0, 180, 0, -0.9, 0.44 }, Head = { 0, 14, 5 } }), "in" }, { 3.16, J(knock, { Fish = { 0, 180, 0, -0.84, 0.36 }, Head = { 0, 14, 8 } }), "out" }, { 3.28, J(knock, { ForeL = { 88, 0, 0 }, Fish = { 0, 180, 0, -0.84, 0.4 }, Head = { 0, 14, 5 } }), "in" },
			{ 3.5, J(knock, { Fish = { 0, 180, 0, -0.3, 0.2 } }), "out" }, { 4.2, { ArmL = { 70, 0, -30 }, ForeL = { 60, 0, 0 }, HandL = { 0, 0, 0 }, Fish = { 0, 180, 0, 0, 0 } } }, { 4.26, { ArmL = { 70, 0, -30 }, ForeL = { 60, 0, 0 } }, "hold" }, { 4.9, { ArmL = { 60, 0, -30 }, ForeL = { 50, 0, 0 } } }, { 6, {} },
		}),
		faces = { { 0, "open" }, { 1.9, "happy" }, { 3.0, "open" }, { 3.6, "happy" }, { 5, "open" }, { 6, "blink" }, { 6.2, "open" } }, cues = { { 3.02, "tick" }, { 3.28, "tick" } },
	})
	-- long slow bounds along a sea floor that is not there
	Moves.walk(s, {
		time = 1.16, stride = 40, bob = 0.42, arms = 20, lean = 12, sway = 5, hold = { "ArmR", "ForeR", "ArmL", "ForeL" }, cue = "stomp",
		keys = { ArmL = { { 0, 100, 0, -20 }, { 0.36, 60, 0, -92 }, { 0.58, 30, 0, -40 }, { 0.8, 90, 0, -10 }, { 1.16, 100, 0, -20 } }, ForeL = { { 0, 0, 0, 0 }, { 0.58, 40, 0, 0 }, { 1.16, 0, 0, 0 } } },
		waves = { { "ArmR", "rx", 14, 1.16, 0.2 }, { "Harpoon", "rx", -14, 1.16, 0.2 }, { "Boat", "z", 0.5, 100, 0.25 }, { "Boat", "rx", 9, 0.58 }, { "Hair", "rx", 26, 100, 0.25 }, { "Hair", "rz", 10, 0.58 } },
	})

	-- swims up, looks down, remembers what his boots are made of
	local squat = { Hips = { -6, 0, 0, 0, -0.62, 0.2 }, Chest = { -16, 0, 0 }, Head = { 12, 0, 0 }, ArmL = { -30, 0, -40 }, ArmR = { -10, 0, 20 }, LegL = { 40, 0, -20 }, LegR = { 40, 0, 20 }, FootL = { -36, 0, 0 }, FootR = { -36, 0, 0 } }
	local function at(height: number, pose: any): any
		return J(pose, { Root = { 0, 0, 0, 0, height } })
	end
	local oh = { Hips = { -20, 0, 0 }, Chest = { -10, 0, 0 }, Head = { -30, 0, 0 }, ArmL = { 70, 0, -96 }, ForeL = { -20, 0, 0 }, ArmR = { 70, 0, 70 }, ForeR = { -40, 0, 0 }, Harpoon = { -20, 0, -40 }, LegL = { -4, 0, -34 }, LegR = { -4, 0, 34 } }
	local land = { Hips = { -8, 0, 0, 0, -0.78, 0 }, Chest = { -20, 0, 0 }, Head = { 18, 0, 0 }, ArmL = { 20, 0, -84 }, ForeL = { 20, 0, 0 }, ArmR = { 48, 0, 24 }, ForeR = { -20, 0, 0 }, Harpoon = { 12, 0, -14 }, LegL = { 58, 0, -40 }, LegR = { 58, 0, 40 }, FootL = { -50, 0, 34 }, FootR = { -50, 0, -34 }, Boat = { 0, 0, 0, 0, 1.4, 0 } }
	-- the boots stay where they are; he has to pull them out one after the other
	local function pull(side: number): any
		return J(land, { Hips = { 0, side * 14, side * -9, side * -0.3, -0.36, 0 }, Chest = { 4, side * 16, 0 }, Head = { -14, side * -14, 0 }, Boat = { 0, 0, side * 14 }, LegL = if side < 0 then { 84, 0, -14 } else { 30, 0, -24 }, LegR = if side > 0 then { 84, 0, 14 } else { 30, 0, 24 }, FootL = if side < 0 then { 20, 0, 0 } else { -28, 0, 20 }, FootR = if side > 0 then { 20, 0, 0 } else { -28, 0, -20 } })
	end
	s:clip("attack", {
		length = 2.8, hit = 1.1,
		keys = Moves.poses({
			{ 0, {} }, { 0.14, squat, "out" }, { 0.32, at(1.3, J(swim(0), up)), "out" }, { 0.46, at(1.9, J(swim(1), up)) }, { 0.6, at(3.4, J(swim(0), up)), "out" }, { 0.72, at(3.8, J(swim(1), up)) },
			{ 0.84, at(4.9, oh), "out" }, { 0.97, at(5.1, J(oh, { Head = { -36, 0, 0 }, ArmL = { 80, 0, -112 }, ArmR = { 80, 0, 86 }, Hips = { -14, 0, 0 } })) },
			{ 1.1, land, "in" }, { 1.17, J(land, { Hips = { -8, 0, 0, 0, -0.5, 0 }, Boat = { 0, 0, 0, 0, -1.0, 0 } }), "out" }, { 1.26, J(land, { Boat = { 0, 0, 0, 0, -0.6, 0 } }), "in" }, { 1.5, J(land, { Boat = { 0, 0, 0, 0, 0.4, 0 }, Head = { -10, 0, 0 } }) }, { 1.62, J(land, { Head = { -22, 0, 0 } }) },
			{ 1.8, J(pull(1), { LegR = { 40, 0, 26 }, FootR = { -30, 0, -20 } }) }, { 1.96, pull(1), "back" }, { 2.1, J(land, { Hips = { -4, 0, 0, 0, -0.4 }, LegR = { 20, 0, 10 }, FootR = { -16, 0, 0 } }), "in" }, { 2.26, J(pull(-1), { LegL = { 40, 0, -26 }, FootL = { -30, 0, 20 }, LegR = { 0, 0, 6 }, FootR = { 0, 0, 0 } }) }, { 2.4, J(pull(-1), { LegR = { 0, 0, 6 }, FootR = { 0, 0, 0 } }), "back" }, { 2.72, {} },
		}),
		faces = { { 0, "open" }, { 0.3, "happy" }, { 0.84, "open" }, { 0.92, "hurt" }, { 1.5, "open" }, { 1.8, "angry" }, { 2.5, "open" } }, cues = { { 0.18, "whoosh" }, { 1.1, "crash" }, { 1.96, "knock" }, { 2.1, "stomp" }, { 2.4, "knock" }, { 2.7, "stomp" } },
	})
	Moves.hits(s, {
		low = 0.9, heavy = true, fall = "back",
		hurt = { Fish = { { 0, 0, 0, 0 }, { 0.08, 0, 0, 30, x = -1, y = 0.8, e = "out" }, { 0.36, 0, 0, 0 } }, Boat = { { 0, 0, 0, 0 }, { 0.12, 20, 0, 14, y = 0.3, e = "out" }, { 0.36, 0, 0, 0 } } },
		launch = { Hose = { { 0, 0, 0, 0 }, { 0.3, -30, 0, 0 }, { 0.6, -50, 0, 0 }, { 1, 0, 0, 0 } }, Fish = { { 0, 0, 0, 0 }, { 0.2, 0, 0, 180, x = -0.8, y = 0.9 }, { 0.5, 0, 0, 360, x = 0, y = 1 }, { 0.51, 0, 0, 0, x = 0, y = 1, e = "hold" }, { 1, 0, 0, 0 } } },
		-- falls the way things fall under water: slowly, and he waves to his fish
		down = {
			Root = { { 0, 0, 0, 0 }, { 0.24, -6, 0, 0, y = 0.5, e = "out" }, { 0.6, 40, 0, 0, y = 1.5 }, { 1.04, 88, 0, 0, y = 1.25, e = "in" }, { 1.12, 86, 0, 0, y = 1.34, e = "out" }, { 1.2, 88, 0, 0, y = 1.25 } },
			Hose = { { 0, 0, 0, 0 }, { 0.6, -30, 0, 0 }, { 1.1, -74, 0, 0 } }, Boat = { { 0, 0, 0, 0 }, { 0.7, 0, 0, 20 }, { 1.15, 0, 0, 0 } },
			Harpoon = { { 0, 0, 0, 0 }, { 0.8, 0, 0, 0 }, { 1.05, 0, 0, -60 } },
			Hair = { { 0, 0, 0, 0 }, { 1.0, 0, 0, 0 }, { 1.2, 0, 0, 0, y = -0.1 } },
		},
	})
	-- comes down from the surface, swimming
	s:clip("spawn", {
		length = 1.5, fade = 0,
		keys = Moves.poses({
			{ 0, at(12, J(swim(0), up)) }, { 0.2, at(9, J(swim(1), up)), "lin" }, { 0.45, at(6, J(swim(0), up)), "lin" }, { 0.65, at(3.8, J(swim(1), up)), "lin" }, { 0.9, at(1.4, J(up, { LegL = { 20, 0, -10 }, LegR = { -10, 0, 10 }, ArmL = { 60, 0, -90 } })), "lin" },
			{ 1.05, J(squat, { ArmL = { 40, 0, -70 }, Boat = { 0, 0, 0, 0, 1 } }), "in" }, { 1.2, { Hips = { 2, 0, 0, 0, 0.1 }, Boat = { 0, 0, 0, 0, -0.4 }, ArmL = { 20, 0, -30 } }, "out" }, { 1.45, {} },
		}),
		faces = { { 0, "happy" }, { 1.05, "blink" }, { 1.25, "open" } }, cues = { { 0.1, "whoosh" }, { 1.05, "stomp" }, { 1.2, "breath" } },
	})
	-- swims a lap of honour on the spot
	s:clip("cheer", {
		length = 1.6, loop = true,
		waves = { { "Hips", "ry", 24, 1.6 }, { "Boat", "rz", 10, 0.8 }, { "Hair", "rz", 12, 0.8 }, { "Head", "rz", 8, 1.6 }, { "Harpoon", "rx", 14, 0.8 } },
		keys = Moves.poses({
			{ 0, at(1.0, J(swim(1), up)) }, { 0.4, at(2.3, J(swim(0), up)), "out" }, { 0.8, at(1.0, J(swim(1), up)) }, { 1.2, at(2.3, J(swim(0), up)), "out" }, { 1.6, at(1.0, J(swim(1), up)) },
		}),
		faces = { { 0, "happy" } }, cues = { { 0.05, "whoosh" }, { 0.85, "whoosh" } },
	})
	Moves.settle(s)

	-- ───── aura: bubbles from the valve, and light that ripples on the floor as if there were water above him ─────
	s:aura(function(d, t, c)
		local p = c.power
		local valve = c.socket("Valve").Position
		local n = if c.low then 3 else 8
		for i = 1, n do
			local age = (t * 0.42 + i / n) % 1
			local wob = math.sin(t * 3 + i * 2) * 0.3
			d:ball(valve + Vector3.new(wob + 0.3 * math.sin(i * 5), age * 5.4, 0.3 * math.cos(i * 4)), 0.2 + 0.34 * age * (1 + 0.3 * (i % 3)), Color3.fromHex("A6E6FF"), 0.75 * (1 - age) * p, "glass")
		end
		local floor = c.root.Position + Vector3.new(0, 0.08, 0)
		for i = 1, if c.low then 2 else 5 do
			local a = t * 0.3 + i * 1.26
			local at2 = CFrame.new(floor + Vector3.new(math.cos(a) * 2, 0, math.sin(a * 1.3) * 2))
			d:ring(at2, 0.9 + 0.4 * math.sin(t * 1.4 + i), 0.13, Color3.fromHex("7FE3FF"), (0.3 + 0.2 * math.sin(t * 2.1 + i * 1.7)) * p)
		end
		d:light(floor + Vector3.new(0, 6, -2), Color3.fromHex("49B8E8"), 10, 0.16 * p)
	end)
end
