--!strict
-- Chain Sal: runs the harbour with one hand. Her hair breaks like a wave, a paper boat rides on it, and she swings real ships for fun.
-- Habit: lets the ship go round like a windmill, stops it with one hand, and checks that the paper boat is still aboard.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parent.Knights.Parts.moves)

local FOAM, SEA = Color3.fromHex("E8FAFF"), Color3.fromHex("6FD6FF")

return function(s: Kit.Builder)
	s:palette({
		skin = "C98760", wool = "1E7480", woolDark = "155260", sail = "F3E3C2", patch = "E8553D", hair = "2159B8", hairDark = "173E86",
		foam = "E8FAFF", iron = "7685A3", brass = "E3AE48", wood = "8B4C2C", boot = "4A2F3A", dark = "221B3A", eye = "1C8FB5", cheek = "E8735A", glow = "FFD97A", water = "6FD6FF",
	})
	s.info.height = 11
	s.info.radius = 3

	s:bone("Hips", "Root", { 0, 3.0, 0 })
	s:bone("Chest", "Hips", { 0, 1.0, 0 })
	s:bone("Neck", "Chest", { 0, 2.35, -0.05 })
	s:bone("Head", "Neck", { 0, 0.15, -0.1 })

	-- a jumper knitted out of ship's rope
	s:ball("Chest", { 4.0, 3.2, 2.7 }, { 0, 0.9, 0 }, "wool")
	s:ball("Chest", { 3.2, 2.2, 2.4 }, { 0, -0.2, 0 }, "wool")
	s:cyl("Chest", 2.2, 0.5, { 0, 2.2, 0 }, "woolDark")
	s:ball("Chest", { 2.4, 0.8, 2.2 }, { 0, 2.4, 0 }, "wool")
	for side = -1, 1, 2 do
		s:tube("Chest", { { side * 0.42, 1.95, -1.0 }, { side * -0.42, 1.4, -1.28 }, { side * 0.42, 0.8, -1.36 }, { side * -0.42, 0.2, -1.3 }, { side * 0.4, -0.4, -1.16 } }, 0.3, 0.3, "sail", { d = 2 })
	end

	-- a skirt cut out of an old sail
	s:cone("Hips", 2.7, 4.9, { 0, -2.0, 0 }, "sail")
	s:cyl("Hips", 5.5, 0.26, { 0, -1.98, 0 }, "patch")
	s:cyl("Hips", 2.7, 0.62, { 0, 0.62, 0 }, "boot")
	for i = 0, 4 do
		local a = i * 1.257 + 0.4
		s:tube("Hips", { { 1.2 * math.sin(a), 0.5, 1.2 * math.cos(a) }, { 2.62 * math.sin(a), -1.9, 2.62 * math.cos(a) } }, 0.17, 0.17, "brass", { d = 2 })
	end
	s:box("Hips", { 1.15, 1.05, 0.2 }, { -1.02, -1.0, -1.9 }, "patch", { rot = { 29, 28, 12 } })
	s:box("Hips", { 0.95, 0.9, 0.2 }, { 1.58, -0.5, 1.04 }, "wool", { rot = { 29, -124, 20 }, d = 2 })
	-- buckle: a small ship's wheel
	s:cyl("Hips", 1.1, 0.22, { 0, 0.62, -1.4 }, "brass", { mat = "metal", rot = { 90, 0, 0 } })
	s:cyl("Hips", 0.72, 0.26, { 0, 0.62, -1.41 }, "boot", { rot = { 90, 0, 0 }, d = 2 })
	for i = 0, 2 do
		s:box("Hips", { 0.14, 1.6, 0.12 }, { 0, 0.62, -1.52 }, "brass", { mat = "metal", rot = { 0, 0, i * 60 }, d = 2 })
	end

	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 1.95, 1.5, 0 }, if side > 0 then { 60, 0, 75 } else { 8, 0, -24 })
		s:ball("Arm" .. L, { 1.9, 1.8, 1.8 }, { side * 0.1, 0, 0 }, "wool")
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.1, -1.5, 0 } }, 1.4, 1.34, "wool")
		s:cyl("Arm" .. L, 1.62, 0.5, { side * 0.1, -1.5, 0 }, "woolDark")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.1, -1.72, 0 }, { if side > 0 then 90 else 34, 0, 0 })
		s:ball("Fore" .. L, { 1.62, 2.2, 1.62 }, { 0, -0.66, 0 }, "skin")
		s:bone("Hand" .. L, "Fore" .. L, { 0, -1.86, 0 })
		s:ball("Hand" .. L, { 1.3, 1.3, 1.2 }, { 0, 0, 0 }, "skin")
		s:ball("Hand" .. L, { 0.5, 0.9, 0.5 }, { side * -0.62, 0.04, -0.24 }, "skin", { rot = { 20, 0, side * 34 } })
		s:box("Hand" .. L, { 1.1, 0.34, 0.4 }, { 0, -0.3, -0.48 }, "sail", { d = 2 })
		s:bone("Leg" .. L, "Hips", { side * 0.95, -0.9, 0 })
		s:cyl("Leg" .. L, 1.3, 1.7, { 0, -0.9, 0 }, "boot")
		s:cyl("Leg" .. L, 1.56, 0.34, { 0, -0.5, 0 }, "brass", { d = 2 })
		s:bone("Foot" .. L, "Leg" .. L, { 0, -1.66, 0 })
		s:ball("Foot" .. L, { 1.5, 1.2, 1.6 }, { 0, 0.02, -0.1 }, "boot")
		s:ball("Foot" .. L, { 1.6, 1.04, 1.7 }, { 0, -0.02, -0.8 }, "boot")
		s:box("Foot" .. L, { 1.4, 0.26, 2.4 }, { 0, -0.31, -0.44 }, "wood", { d = 2 })
	end)
	-- the rest of the chain is wound round her arm
	for i = 0, 3 do
		s:cyl("ForeL", 1.84 - math.abs(i - 1.2) * 0.12, 0.3, { 0, -0.1 - i * 0.42, 0 }, "iron", { mat = "metal", rot = { 14, 0, if i % 2 == 0 then 10 else -8 }, d = if i % 2 == 0 then 1 else 2 })
	end

	-- head: a grin with a gap in it, freckles, anchors in the ears
	s:ball("Head", { 2.7, 2.5, 2.4 }, { 0, 1.2, 0 }, "skin")
	s:ball("Head", { 2.9, 2.0, 2.2 }, { 0, 1.6, 0.42 }, "hair")
	s:mirror(function(side, L)
		s:ball("Head", { 0.42, 0.7, 0.4 }, { side * 1.36, 1.02, 0 }, "skin", { d = 2 })
		s:bone("Ring" .. L, "Head", { side * 1.46, 0.72, 0 })
		s:cyl("Ring" .. L, 0.14, 0.84, { 0, -0.4, 0 }, "brass", { mat = "metal" })
		s:curve("Ring" .. L, { { side * -0.02, -0.5, -0.4, 0.13 }, { 0, -0.86, 0, 0.18 }, { side * 0.02, -0.5, 0.4, 0.13 } }, 4, "brass", { mat = "metal" })
		s:sway({ "Ring" .. L }, { stiff = 40, damp = 3, lift = 40, wind = 3 })
		s:ball("Head", { 0.66, 0.34, 0.2 }, { side * 0.82, 0.68, -0.92 }, "cheek", { rot = { 0, side * -30, 0 }, d = 2, shadow = false, on = "full" })
		for i = -1, 1 do
			s:ball("Head", { 0.1, 0.1, 0.08 }, { side * (0.72 + i * 0.16), 0.92 + 0.05 * (i % 2), -0.98 + math.abs(i) * 0.03 }, "wood", { d = 3, shadow = false, on = "full" })
		end
		s:cone("Head", 0.11, 0.4, { side * 0.96, 1.5, -0.98 }, "dark", { rot = { -20, 0, side * -66 }, d = 2, shadow = false, face = "open|angry|happy", on = "full" })
	end)
	s:eyes("Head", { 0.56, 1.26, -1.12 }, { 0.52, 0.72 }, "eye", { brow = "hairDark", tilt = 5, turn = 17, on = "full" })
	s:mask("Head", { 2.5, 2.1, 1.0 }, { 0, 1.06, -0.76 }, { glow = "water", drop = -0.1 })
	s:ball("Head", { 0.42, 0.34, 0.4 }, { 0, 0.94, -1.24 }, "cheek", { d = 2, shadow = false, on = "full" })
	s:ball("Head", { 1.0, 0.4, 0.16 }, { 0.06, 0.48, -1.1 }, "dark", { rot = { 0, 0, 6 }, face = "open|blink", d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.36, 0.17, 0.1 }, { -0.2, 0.56, -1.17 }, "foam", { rot = { 0, 0, 6 }, face = "open|blink", d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.36, 0.17, 0.1 }, { 0.26, 0.6, -1.17 }, "foam", { rot = { 0, 0, 6 }, face = "open|blink", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 1.4, 0.86, 0.2 }, { 0, 0.44, -1.06 }, "dark", { face = "happy|angry", d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.44, 0.2, 0.12 }, { -0.28, 0.68, -1.15 }, "foam", { face = "happy|angry", d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.44, 0.2, 0.12 }, { 0.28, 0.68, -1.15 }, "foam", { face = "happy|angry", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.8, 0.3, 0.14 }, { 0, 0.2, -1.12 }, "cheek", { face = "happy|angry", d = 3, shadow = false, on = "full" })
	s:ball("Head", { 0.5, 0.6, 0.16 }, { 0, 0.42, -1.08 }, "dark", { face = "hurt", d = 2, shadow = false, on = "full" })

	-- the wave: rises behind her right ear and breaks over the left one
	s:bone("Wave", "Head", { 0.3, 1.9, 0.5 })
	s:curve("Wave", { { 0.7, -1.4, 0.5, 1.5 }, { 0.8, -0.2, 0.5, 2.3 }, { 0.7, 1.0, 0.2, 2.3 }, { 0.3, 1.8, 0, 1.9 } }, 6, { "hairDark", "hair", "hair" })
	s:bone("Crest", "Wave", { 0.3, 1.7, 0 })
	s:curve("Crest", { { 0, 0, 0, 1.9 }, { -0.8, 0.7, -0.1, 1.7 }, { -1.8, 0.66, -0.2, 1.3 }, { -2.5, 0.0, -0.3, 0.9 } }, 6, "hair")
	s:bone("Curl", "Crest", { -2.5, 0.0, -0.3 })
	s:curve("Curl", { { 0.2, 0.2, 0, 0.9 }, { -0.1, -0.5, 0, 0.7 }, { 0.36, -0.86, 0, 0.5 }, { 0.72, -0.56, 0, 0.3 } }, 5, "hair")
	for i, p in { { -0.3, 0.3, 0, 0.8 }, { -0.5, -0.3, -0.1, 0.66 }, { -0.3, -0.86, 0, 0.5 }, { 0.2, -1.14, -0.1, 0.4 }, { 0.3, 0.72, 0, 0.7 } } do
		s:ball("Curl", { p[4], p[4], p[4] }, { p[1], p[2], p[3] }, "foam", { d = if i % 2 == 1 then 1 else 2 })
	end
	for i, p in { { -0.2, 1.3, 0, 0.62 }, { -1.0, 1.44, -0.1, 0.72 }, { -1.8, 1.16, -0.2, 0.7 } } do
		s:ball("Crest", { p[4], p[4] * 0.8, p[4] }, { p[1], p[2], p[3] }, "foam", { d = if i == 2 then 1 else 2 })
	end
	-- lines of lighter water inside it
	s:curve("Wave", { { 1.1, -0.4, -0.56, 0.12 }, { 1.1, 0.5, -0.86, 0.26 }, { 0.76, 1.4, -0.84, 0.14 } }, 4, "water", { d = 2, shadow = false })
	s:curve("Wave", { { 1.62, -0.7, -0.1, 0.1 }, { 1.76, 0.3, -0.24, 0.2 }, { 1.5, 1.2, -0.4, 0.1 } }, 4, "water", { d = 3, shadow = false })
	s:sway({ "Wave", "Crest", "Curl" }, { stiff = 60, damp = 5, lift = 16, wind = 3 })
	s:bone("Paper", "Crest", { -0.5, 1.5, -0.1 }, { 0, 14, 10 })
	for side = -1, 1, 2 do
		s:tri("Paper", { -0.8, 0.42, side * 0.06 }, { 0.8, 0.42, side * 0.06 }, { 0, -0.1, side * 0.22 }, 0.06, "foam", { shadow = false })
	end
	s:tri("Paper", { -0.42, 0.34, 0 }, { 0.42, 0.34, 0 }, { 0, 1.12, 0 }, 0.07, "patch")

	-- the chain, and a whole ship at the end of it. Grip always hangs straight down in the world
	s:bone("Grip", "HandR", { 0, -0.2, 0 }, { -30, 105, 180 })
	for i = 1, 4 do
		local name = "Link" .. i
		s:bone(name, if i == 1 then "Grip" else "Link" .. (i - 1), if i == 1 then { 0, 0, 0 } else { 0, -0.72, 0 })
		s:ball(name, { 0.5, 0.62, 0.22 }, { 0, -0.18, 0 }, "iron", { mat = "metal" })
		s:ball(name, { 0.22, 0.62, 0.5 }, { 0, -0.54, 0 }, "iron", { mat = "metal", d = 2 })
	end
	s:bone("Ship", "Link4", { 0, -0.72, 0 })
	s:cyl("Ship", 0.2, 1.9, { 0, -0.9, 0 }, "wood")
	s:ball("Ship", { 1.7, 1.7, 3.7 }, { 0, -2.1, 0 }, "wood")
	s:ball("Ship", { 1.78, 0.5, 3.8 }, { 0, -1.76, 0 }, "brass")
	s:ball("Ship", { 1.4, 0.44, 3.4 }, { 0, -1.64, 0 }, "sail", { d = 2 })
	s:box("Ship", { 1.2, 0.8, 0.9 }, { 0, -1.46, 1.1 }, "wood")
	s:box("Ship", { 1.4, 0.16, 1.1 }, { 0, -1.02, 1.1 }, "patch", { d = 2 })
	s:cone("Ship", 0.16, 1.2, { 0, -1.6, -1.6 }, "brass", { rot = { -68, 0, 0 } })
	s:tri("Ship", { 0, -0.1, -0.14 }, { 0, -1.36, -0.14 }, { 0.1, -1.36, -1.5 }, 0.07, "sail")
	s:tri("Ship", { 0, -0.24, 0.12 }, { 0, -1.3, 0.12 }, { -0.1, -1.0, 0.8 }, 0.07, "patch")
	s:mirror(function(side)
		for i = -1, 1 do
			s:ball("Ship", { 0.12, 0.3, 0.3 }, { side * (0.84 - math.abs(i) * 0.12), -2.1, i * 0.8 }, "glow", { mat = "neon", d = if i == 0 then 1 else 2, shadow = false })
		end
	end)
	s:trail("Ship", { 0, -0.6, 0 }, { 0, -2.6, 0 }, "water")

	s:socket("Hand", "HandR", { 0, -0.4, 0 })
	s:socket("Left", "HandL", { 0, -0.3, 0 })
	s:socket("Mouth", "Head", { 0, 0.5, -1.3 })
	s:socket("Top", "Head", { 0, 5.4, 0 })
	s:socket("Ship", "Ship", { 0, -2.1, 0 })
	s:socket("Curl", "Curl", { 0, -0.8, 0 })

	-- ───── clips ─────
	local J = Moves.join
	-- which way the chain swings: rx forward, ry around, rz to the right. bend = how far every link lags behind the one before
	local function chain(rx: number, ry: number, rz: number, bx: number?, bz: number?): any
		local bend = { bx or 0, 0, bz or 0 }
		return { Link1 = { rx, ry, rz }, Link2 = bend, Link3 = bend, Link4 = bend, Ship = { (bx or 0) * 1.6, 0, (bz or 0) * 1.6 } }
	end
	local function act(rows: { any }): any
		return Moves.act(s, rows, { Grip = { 0, 0, 0 } })
	end
	-- the small ship is gone while the big one flies
	local GONE = { Link1 = { 0, 0, 0, 0, -60, 0 }, Link2 = {}, Link3 = {}, Link4 = {}, Ship = {} }
	local function hair(lean: number, crest: number, curl: number): any
		return { Wave = { 0, 0, lean }, Crest = { 0, 0, crest }, Curl = { 0, 0, curl } }
	end
	local hip = { L = { -1.95, 3.25, -0.5, -1, 0.2, 0.3 } }

	local stand = J(hip, { Hips = { 0, -6, -3, 0.1 }, Chest = { 2, -6, 5 }, Head = { 0, 8, -3 } })
	local proud = J(hip, { Hips = { 0, -10, -4, 0.2 }, Chest = { 8, -10, 7 }, Head = { 6, 6, -6 }, R = { 3.5, 7.7, -0.9 } }, hair(6, 8, 12))
	local idle: { any } = { { 0, J(stand, chain(0, 0, 0)) }, { 2.5, J(stand, chain(0, 0, 0)) }, { 2.9, J(proud, { R = { 3.2, 7.2, 0.2 } }, chain(-52, 0, 0, -5)), "out" } }
	for i = 1, 8 do
		table.insert(idle, { 2.95 + i * 0.17, J(proud, { R = { 3.5, 7.6 + 0.25 * math.cos(i * 1.57), -0.9 - 0.4 * math.sin(i * 1.57) } }, chain(-52 + i * 90, 0, 0, -6)), "lin" })
	end
	table.insert(idle, { 4.5, J(stand, chain(720, 0, 0, 10), { Hips = { -3, -6, -3, 0.1, -0.25 }, Chest = { -6, -6, 5 } }), "out" })
	table.insert(idle, { 4.75, J(stand, chain(708, 0, 0, -4)) })
	table.insert(idle, { 5.0, J(stand, chain(720, 0, 0)) })
	-- is the paper boat still there?
	table.insert(idle, { 5.5, J(stand, chain(720, 0, 0), hair(-10, -12, -10), { Head = { 26, 16, 10 }, L = { -1.9, 8.3, -1.6 }, Paper = { 0, 30, -14, 0, 0.5, 0 } }), "back" })
	table.insert(idle, { 5.7, J(stand, chain(720, 0, 0), hair(-6, -8, -6), { Head = { 24, 16, 10 }, L = { -1.9, 8.1, -1.6 }, Paper = { 0, -10, 10 } }) })
	table.insert(idle, { 6.3, J(stand, chain(720, 0, 0), hair(-8, -10, -8), { Head = { 26, 16, 10 }, L = { -1.9, 8.3, -1.6 } }) })
	table.insert(idle, { 6.8, J(stand, chain(720, 0, 0)) })
	table.insert(idle, { 7.6, J(stand, chain(720, 0, 0)) })
	s:clip("idle", {
		length = 7.6, loop = true,
		waves = {
			{ "Hips", "y", 0.1, 1.9 }, { "Chest", "rx", 2, 1.9, 0.2 }, { "Head", "rz", 2, 3.8, 0.1 }, { "Link1", "rz", 13, 1.9, 0.1 }, { "Link1", "rx", 6, 3.8 }, { "Link2", "rz", 3, 1.9, 0.98 }, { "Link3", "rz", 3, 1.9, 0.95 }, { "Ship", "rz", 7, 1.9, 0.86 },
			{ "Ship", "ry", 14, 3.8, 0.4 }, { "Wave", "rz", 3.5, 3.8 }, { "Crest", "rz", 6, 3.8, 0.9 }, { "Curl", "rz", 13, 3.8, 0.8 }, { "Paper", "rz", 11, 1.27 },
		},
		keys = act(idle),
		faces = { { 0, "open" }, { 1.4, "blink" }, { 1.52, "open" }, { 2.8, "happy" }, { 5.2, "open" }, { 5.7, "happy" }, { 6.6, "open" } }, cues = { { 3.0, "swoosh" }, { 3.6, "swoosh" }, { 4.5, "clank" } },
	})
	Moves.walk(s, {
		time = 1.06, stride = 30, bob = 0.34, arms = 26, lean = 5, sway = 8, cue = "stomp", hold = { "ArmR", "ForeR" },
		waves = {
			{ "Link1", "rx", 20, 1.06, 0.2 }, { "Link1", "rz", 7, 1.06, 0.4 }, { "Ship", "rx", 12, 1.06, 0.05 }, { "Wave", "rz", 5, 1.06 }, { "Crest", "rz", 7, 1.06, 0.9 }, { "Curl", "rz", 14, 1.06, 0.8 }, { "Paper", "rz", 12, 1.06, 0.6 },
		},
	})

	-- round and round over her head, faster and faster, and then it is a real ship
	local over = { Hips = { 0, 0, 0, 0, 0.1 }, Chest = { 4, 0, 0 }, Head = { 6, 0, 0 }, R = { 0.9, 9.0, -0.5, 1, 0, 0.4 }, L = { -3.2, 6.2, -1.6 }, LegL = { 6, 0, -14 }, LegR = { -6, 0, 14 } }
	local swing: { any } = {
		{ 0, chain(0, 0, 0) }, { 0.24, J({ Hips = { 4, -34, 0, 0.2, -0.5 }, Chest = { -6, -26, 6 }, Head = { 0, 36, 0 }, R = { 3.4, 6.0, 1.4 }, L = { -2.4, 5.4, -2.4 } }, chain(-40, 0, 30, -6), hair(-6, -8, -10)), "out" },
	}
	local spin = { { 0.46, 40 }, { 0.6, 160 }, { 0.72, 285 }, { 0.82, 400 }, { 0.91, 515 }, { 1.0, 630 }, { 1.09, 750 }, { 1.18, 880 } }
	for i, p in spin do
		local a = math.rad(p[2])
		table.insert(swing, {
			p[1], J(over, chain(80 + 28 * math.sin(a), p[2], 0, 0, -9), hair(8 * math.sin(a), 10 * math.sin(a), 16 * math.sin(a)), {
				Hips = { 5 * math.cos(a), -14 + i, 6 * math.sin(a), 0.4 * math.sin(a), 0.1, 0.4 * math.cos(a) }, Chest = { 4 + 6 * math.cos(a), 0, 9 * math.sin(a) }, R = { 2.7 - 0.7 * math.sin(a), 8.5, -1.7 - 0.5 * math.cos(a), 1, 0, 0.4 },
			}), "lin",
		})
	end
	-- the ship drags her round with it from her right to her left, heels in the floor
	local function haul(turn: number, low: number): any
		return J({ Hips = { 16, turn * 0.72, 0, 0, -low, 0.9 }, Chest = { 6, turn * 0.28, 0 }, Head = { -18, turn * 0.1, 0 }, LegL = { 26, 0, -14 }, LegR = { 22, 0, 14 }, FootL = { -40, 0, 0 }, FootR = { -36, 0, 0 } })
	end
	local function both(pose: any, turn: number): any
		local a = math.rad(turn)
		return J(pose, { R = { -2.9 * math.sin(a) + 0.3 * math.cos(a), 5.0, -2.9 * math.cos(a) - 0.3 * math.sin(a) }, L = { -2.4 * math.sin(a) - 0.3 * math.cos(a), 5.1, -2.4 * math.cos(a) + 0.3 * math.sin(a) } })
	end
	table.insert(swing, { 1.37, J(haul(-104, 0.8), { R = { 3.6, 5.6, 1.0 }, L = { 1.6, 5.4, -1.6 }, Chest = { 2, -44, 0 } }, chain(70, 1000 - 24, 0, 0, -9), hair(-10, -14, -18)), "out" })
	table.insert(swing, { 1.44, J(both(haul(-94, 0.8), -92), chain(74, 990, 0, 0, -5)), "in" })
	table.insert(swing, { 1.45, J(both(haul(-94, 0.8), -92), GONE), "lin" })
	for i = 0, 10 do
		local turn = -85 + i * 17
		local dig = if i % 2 == 0 then 0.9 else 0.6
		table.insert(swing, { 1.5 + i * 0.13, J(both(haul(turn, dig), turn), GONE, hair(-14, -20, -26)), if i == 0 then "in" else "lin" })
	end
	table.insert(swing, { 2.92, J({ Hips = { -10, 100, 0, -0.6, -0.4 }, Chest = { -14, 40, -8 }, Head = { 4, -20, 0 }, R = { -2.6, 4.2, -2.4 }, L = { -3.6, 4.0, 0.8 }, LegL = { 20, 0, -14 }, LegR = { -20, 0, 14 } }, GONE, hair(-18, -24, -30)), "out" })
	-- the ship comes home and she stops it with a stamp
	table.insert(swing, { 3.1, J(over, { Hips = { 4, 60, 0, 0, 0.1 }, L = { -3, 5, -1.4 } }, GONE) })
	table.insert(swing, { 3.11, J(over, { Hips = { 4, 60, 0, 0, 0.1 }, L = { -3, 5, -1.4 } }, chain(80, 90, 0, 0, -9)), "lin" })
	table.insert(swing, { 3.3, J(over, { Hips = { -4, 0, 0, 0, 0 } }, chain(70, 250, 0, 0, -8)), "lin" })
	table.insert(swing, { 3.5, J({ Hips = { -8, -10, 0, 0, -0.6 }, Chest = { -10, 0, 0 }, L = { -3.2, 4.6, -1.8 } }, chain(6, 360, 10, 8), hair(6, 10, 14)), "in" })
	table.insert(swing, { 3.66, chain(-10, 360, -8, -3) })
	table.insert(swing, { 3.85, chain(0, 360, 0) })
	table.insert(swing, { 3.86, chain(0, 0, 0), "hold" })
	s:clip("attack1", {
		length = 3.9, hit = 1.5, keys = act(swing), faces = { { 0, "happy" }, { 1.3, "angry" }, { 2.8, "hurt" }, { 3.1, "happy" }, { 3.7, "open" } },
		cues = { { 0.4, "swoosh" }, { 0.72, "swoosh" }, { 0.95, "swoosh" }, { 1.15, "swoosh" }, { 1.5, "crash" }, { 3.5, "stomp" } },
	})

	-- throws the whole ship like a hook, waits for the clang, and pulls with everything she has
	local windup = { Hips = { 16, -24, 0, 0.3, 0, 0.7 }, Chest = { 18, -26, 6 }, Head = { -8, 44, 0 }, R = { 2.6, 8.2, 2.2 }, L = { -2.2, 6.6, -3.4 }, LegL = { 52, 0, -6 }, LegR = { -12, 0, 8 }, FootL = { 14, 0, 0 } }
	local throw = { Hips = { -20, 22, 0, -0.3, -0.55, -1.7 }, Chest = { -26, 24, 0 }, Head = { 30, -36, 0 }, R = { 0.7, 5.2, -5.4 }, L = { -3.4, 4.6, 1.2 }, LegL = { 46, 0, -8 }, LegR = { -44, 0, 8 }, FootR = { -30, 0, 0 } }
	local grab = { Hips = { -10, 14, 0, 0, -0.45, -0.9 }, Chest = { -12, 6, 0 }, Head = { 14, -16, 0 }, R = { 0.6, 4.7, -4.0 }, L = { -0.4, 4.8, -3.2 }, LegL = { 36, 0, -10 }, LegR = { -30, 0, 10 } }
	local yank = { Hips = { 26, -46, 0, 0.6, -0.8, 1.9 }, Chest = { 14, -40, 0 }, Head = { -20, 60, 0 }, R = { 3.4, 4.2, 1.6 }, L = { 1.6, 4.3, -1.2 }, LegL = { 46, 0, -14 }, LegR = { 8, 0, 14 }, FootL = { -50, 0, 0 }, FootR = { -26, 0, 0 } }
	s:clip("attack2", {
		length = 2.4, hit = 1,
		keys = act({
			{ 0, chain(0, 0, 0) }, { 0.2, J(proud, { R = { 3.4, 7.4, 0.6 } }, chain(-70, 0, 0, -6)), "out" }, { 0.32, J(proud, chain(40, 0, 0, -8)), "lin" }, { 0.42, J(proud, chain(170, 0, 0, -8)), "lin" }, { 0.51, J(proud, chain(290, 0, 0, -8)), "lin" },
			{ 0.6, J(windup, { R = { 2.8, 8.4, 0.8 } }, chain(410, 0, 0, -8)), "lin" }, { 0.74, J(windup, chain(560, 0, 0, -8), hair(-10, -14, -16)), "lin" }, { 0.8, J(windup, { Hips = { 20, -28, 0, 0.3, 0, 1 } }, chain(600, 0, 0, -6), hair(-12, -16, -20)) },
			{ 0.9, J(throw, chain(806, 0, 0, 3), hair(14, 18, 24)), "in" }, { 0.91, J(throw, GONE), "lin" }, { 1, J(throw, { Hips = { -22, 24, 0, -0.3, -0.6, -2 } }, GONE), "out" }, { 1.1, J(grab, GONE), "out" }, { 1.17, J(grab, { Hips = { -12, 14, 0, 0, -0.55, -1.1 } }, GONE) },
			{ 1.32, J(yank, GONE, hair(16, 22, 30)), "in" }, { 1.46, J(yank, { Hips = { 30, -50, 0, 0.6, -0.9, 2.2 } }, GONE), "out" }, { 1.5, J(yank, { Hips = { 30, -50, 0, 0.6, -0.9, 2.2 }, R = { 3.6, 5.2, 0.4 } }, GONE) }, { 1.51, J(yank, { R = { 3.6, 5.6, 0.2 } }, chain(80, 0, 0, 0)), "lin" },
			-- it flies past her, goes round once and hangs still
			{ 1.68, J(proud, { R = { 3.5, 7.6, -0.6 }, Hips = { 10, -14, 0, 0.2, 0, 0.9 } }, chain(-90, 0, 0, 6)), "lin" }, { 1.86, J(proud, chain(-250, 0, 0, 6)), "lin" }, { 2.04, J(stand, chain(-378, 0, 0, -6), { Hips = { -5, -6, 0, 0, -0.4 } }), "out" }, { 2.2, chain(-352, 0, 0, 3) }, { 2.38, chain(-360, 0, 0) }, { 2.4, chain(0, 0, 0), "hold" },
		}),
		faces = { { 0, "happy" }, { 0.76, "angry" }, { 1.5, "happy" }, { 2.2, "open" } }, cues = { { 0.3, "swoosh" }, { 0.55, "swoosh" }, { 0.86, "swoosh" }, { 1.0, "clang" }, { 1.3, "clank" }, { 1.7, "swoosh" }, { 2.04, "clank" } },
	})

	-- finisher: throws the chain over the sky and rings a ship like a bell, twice
	local up = { Hips = { 6, -16, 0, 0, 0.1, 0 }, Chest = { 12, -14, 0 }, Head = { 24, 34, -6 }, R = { 2.1, 9.1, -1.5, 1, 0, 0.3 }, L = { 0.4, 7.9, -2.6, -1, -0.4, -0.6 }, LegL = { 6, 0, -8 }, LegR = { -6, 0, 8 } }
	local down = { Hips = { -18, -6, 0, 0, -0.75, -0.5 }, Chest = { -30, -8, 0 }, Head = { 26, 14, 0 }, R = { 1.5, 1.7, -3.0 }, L = { 0.2, 2.6, -3.1 }, LegL = { 42, 0, -22 }, LegR = { 42, 0, 22 }, FootL = { -20, 0, 0 }, FootR = { -20, 0, 0 } }
	local function climb(side: number, low: number): any
		return J(up, { Hips = { 2, -16 + side * 8, side * 4, 0, low }, Chest = { 4, -14 + side * 10, side * 6 } }, if side > 0 then { R = { 2.2, 4.8, -1.8 }, L = { 0.6, 8.0, -2.4, -1, -0.4, -0.6 } } else { R = { 2.1, 8.9, -1.5, 1, 0, 0.3 }, L = { 0.6, 4.9, -2.8 } })
	end
	local fly = { LegL = { 34, 0, -16 }, LegR = { 22, 0, 16 }, FootL = { -20, 0, 0 }, FootR = { -20, 0, 0 } }
	local thud = { Hips = { 6, 0, 0, 0, -1.7, 0.6 }, Chest = { -14, 0, 0 }, Head = { 6, 0, 0 }, R = { 1.5, 1.9, -3.2 }, L = { 0.2, 2.5, -3.2 }, LegL = { 84, 0, -20 }, LegR = { 84, 0, 20 }, FootL = { -14, 0, 0 }, FootR = { -14, 0, 0 } }
	local function air(y: number): any
		return { Root = { 0, 0, 0, 0, y, 0 } }
	end
	s:clip("attack3", {
		length = 4.1, hit = 1.4,
		keys = act({
			{ 0, chain(0, 0, 0) }, { 0.2, J(down, { Hips = { -8, 0, 0, 0, -0.7 }, Chest = { -20, 0, 0 }, R = { 2.8, 6.0, -1.8 }, L = { -0.4, 4.0, -2.8 } }, chain(-40, 0, 0)), "out" }, { 0.38, J(up, air(1.2), chain(174, 0, 0)), "in" }, { 0.39, J(up, air(1.2), GONE), "lin" }, { 0.52, J(up, GONE) },
			-- hauls it up hand over hand
			{ 0.68, J(climb(1, -0.3), GONE), "back" }, { 0.84, J(climb(-1, -0.4), GONE), "back" }, { 1.0, J(climb(1, -0.4), GONE), "back" }, { 1.12, J(up, { Hips = { 2, -16, 0, 0, -0.5 } }, GONE) }, { 1.27, J(up, fly, air(2.6), { Hips = { 12, -16, 0, 0, 0, 0.2 } }, GONE, hair(-8, -14, -20)), "out" },
			{ 1.4, J(down, GONE, hair(14, 24, 34)), "in" }, { 1.5, J(down, { Hips = { -14, -6, 0, 0, -0.45, -0.4 } }, GONE), "out" }, { 1.62, J(climb(1, -0.3), GONE), "back" }, { 1.76, J(climb(-1, -0.4), GONE), "back" }, { 1.9, J(climb(1, -0.5), GONE), "back" }, { 2.0, J(up, { Hips = { 0, -16, 0, 0, -0.6 } }, GONE) },
			{ 2.17, J(up, fly, air(4.8), { Hips = { 18, -16, 0, 0, 0, 0.4 }, Chest = { 20, -14, 0 } }, GONE, hair(-14, -20, -30)), "out" },
			-- lands sitting down
			{ 2.3, J(thud, GONE, hair(18, 30, 44)), "in" }, { 2.4, J(thud, air(0.5), GONE), "out" }, { 2.52, J(thud, GONE), "in" }, { 2.95, J(thud, { Head = { 24, 0, 0 }, Chest = { 0, 0, 0 }, R = { 2.6, 3.4, -1.6 }, L = { -2.6, 3.4, -1.6 } }, GONE) },
			{ 3.2, J(down, { R = { 3, 5, -1 }, L = { -2.4, 3.8, -1.4 }, Head = { 30, 0, 0 } }, GONE) }, { 3.34, J(up, { R = { 3.2, 8.6, -1.0 }, L = { -3, 6, -1 }, Head = { 24, 0, 0 } }, GONE), "out" }, { 3.35, J(up, { R = { 3.2, 8.6, -1.0 }, L = { -3, 6, -1 }, Head = { 24, 0, 0 } }, chain(172, 0, 0)), "lin" },
			{ 3.56, J(stand, { Hips = { -6, -6, 0, 0, -0.6 }, R = { 3.6, 6.4, -1.4 } }, chain(4, 0, 6, 4)), "in" }, { 3.74, J(stand, chain(-8, 0, -6)), "back" }, { 4.05, chain(0, 0, 0) },
		}),
		faces = { { 0, "angry" }, { 2.4, "blink" }, { 2.8, "happy" }, { 3.8, "open" } }, cues = { { 0.36, "swoosh" }, { 0.68, "clank" }, { 0.84, "clank" }, { 1.0, "clank" }, { 1.4, "crash" }, { 1.62, "clank" }, { 1.76, "clank" }, { 1.9, "clank" }, { 2.3, "crash" }, { 3.56, "clank" } },
	})

	-- comes down from the sky standing on her own ship
	local surf = { Hips = { 0, 30, 0, 0, -0.5 }, Chest = { -6, -10, 0 }, Head = { 4, -20, 0 }, R = { 4.0, 6.6, -0.4 }, L = { -4.0, 6.4, -0.4 }, LegL = { 10, 0, -12 }, LegR = { 10, 0, 12 } }
	local function ride(y: number, tilt: number): any
		return { Root = { 0, 0, 0, 0, y, 0 }, put = { Ship = { 0, 0.15, -0.2, tilt, 90, 0 } }, Link1 = { 0, 0, -56 }, Link2 = { 0, 0, -8 }, Link3 = { 0, 0, -8 }, Link4 = { 0, 0, -8 } }
	end
	s:clip("intro", {
		length = 4.2, fade = 0,
		keys = act({
			{ 0, J(surf, ride(44, 0), hair(-10, 20, 30)) }, { 0.7, J(surf, ride(3.0, 0), hair(-10, 20, 30)), "in" }, { 0.8, J(surf, ride(3.0, 0), { Hips = { -6, 30, 0, 0, -1.1 } }, hair(20, 30, 40)), "out" }, { 1.0, J(surf, ride(4.2, 10)), "out" }, { 1.18, J(surf, ride(3.0, 0), { Hips = { -4, 30, 0, 0, -0.9 } }), "in" },
			-- waves, hops off, and gives the ship a turn
			{ 1.4, J(surf, ride(3.0, 0), { L = { -3.4, 8.6, -0.8 }, Head = { 6, -20, 8 } }), "back" }, { 1.56, J(surf, ride(3.0, 0), { L = { -2.4, 8.8, -0.8 }, Head = { 6, -20, 8 } }) }, { 1.72, J(surf, ride(3.0, 0), { L = { -3.4, 8.6, -0.8 }, Head = { 6, -20, 8 } }) }, { 1.9, J(surf, ride(3.0, 0), { Hips = { -6, 20, 0, 0, -1 } }) },
			{ 2.12, J(up, fly, air(3.6), { R = { 3.4, 8.4, -0.4 }, L = { -3, 6.6, -1 }, Head = { 10, 0, 0 } }, chain(-30, 0, 20, -4)), "out" }, { 2.34, J(down, { Root = { 0, 0, 0, 0, 0, 0 }, R = { 3.4, 6.6, -1 }, L = { -2.8, 3, -2.2 } }, chain(-80, 0, 0, -6)), "in" },
			{ 2.52, J(proud, chain(30, 0, 0, -8)), "lin" }, { 2.66, J(proud, chain(150, 0, 0, -8)), "lin" }, { 2.8, J(proud, chain(270, 0, 0, -8)), "lin" }, { 2.94, J(proud, chain(390, 0, 0, -8)), "lin" }, { 3.08, J(proud, chain(510, 0, 0, -8)), "lin" }, { 3.24, J(proud, chain(640, 0, 0, -8)), "lin" },
			{ 3.42, J(stand, { Hips = { -8, -6, 0, 0, -0.7 }, Chest = { -10, 0, 0 } }, chain(726, 0, 0, 10), hair(10, 16, 22)), "out" }, { 3.6, J(proud, chain(712, 0, 0, -3)), "back" }, { 4.0, J(proud, chain(720, 0, 0)) }, { 4.18, chain(720, 0, 0) }, { 4.2, chain(0, 0, 0), "hold" },
		}),
		faces = { { 0, "happy" }, { 1.0, "open" }, { 1.3, "happy" }, { 4.0, "open" } }, cues = { { 0.7, "crash" }, { 1.18, "clank" }, { 2.34, "stomp" }, { 2.6, "swoosh" }, { 2.95, "swoosh" }, { 3.42, "clank" } },
	})
	-- laughs so hard that her hair breaks
	local laugh = J(hip, { Hips = { 10, 0, 0, 0, 0.1, 0.4 }, Chest = { 22, 0, 0 }, Head = { 26, 0, 0 }, R = { 3.7, 7.6, -0.4 }, LegL = { 4, 0, -14 }, LegR = { -4, 0, 14 } })
	local shake: { any } = { { 0, chain(0, 0, 0) }, { 0.2, J(down, { R = { 3.2, 6.6, -1.8 }, L = { -2.4, 3.2, -2.0 } }, chain(-20, 0, 10), hair(-8, -10, -14)), "out" }, { 0.36, J(laugh, chain(20, 0, 30), hair(16, 26, 40)), "in" } }
	for i = 1, 8 do
		local side = if i % 2 == 0 then 1 else -1
		table.insert(shake, { 0.36 + i * 0.13, J(laugh, chain(side * 12, 0, 20 + side * 14, side * 4), hair(12 + side * 6, 20 - side * 8, 30 + side * 14), { Chest = { 22 - 5 * side, 0, side * 2 }, Head = { 26 + 4 * side, 0, side * -4 }, Hips = { 10, 0, 0, 0, if side > 0 then 0.25 else -0.1, 0.4 } }) })
	end
	table.insert(shake, { 1.66, J(down, { R = { 3.4, 7.8, 0.6 }, L = { -3, 4, -2 }, Head = { 10, 0, 0 } }, chain(-120, 0, 0, -6), hair(-10, -16, -20)) })
	-- and drops the ship on the floor in front of her
	table.insert(shake, { 1.82, J(down, { R = { 2.4, 6.0, -3.0 }, L = { -3, 4, 0 } }, chain(8, 0, 0, 4), hair(16, 24, 34)), "in" })
	table.insert(shake, { 1.96, J(down, { R = { 2.6, 6.8, -2.8 }, L = { -3, 4, 0 } }, chain(2, 0, 0)), "out" })
	table.insert(shake, { 2.4, chain(0, 0, 0) })
	s:clip("roar", { length = 2.45, keys = act(shake), faces = { { 0, "blink" }, { 0.32, "happy" }, { 1.5, "angry" }, { 2.2, "open" } }, cues = { { 0.36, "clank" }, { 0.8, "clank" }, { 1.82, "crash" } } })
	-- her own ship hits her on the back of the head
	s:clip("stagger", {
		length = 1.35, fade = 0.03,
		keys = act({
			{ 0, chain(0, 0, 0) }, { 0.1, J({ Hips = { 14, 10, 0, 0, 0, 1 }, Chest = { 22, 14, 0 }, Head = { 20, 10, -8 }, L = { -4, 6.6, -1.6 }, R = { 3.2, 8.4, -0.8 }, LegL = { 26, 0, -8 }, LegR = { -20, 0, 8 } }, chain(60, 0, 30, 6), hair(-16, -24, -30)), "out" },
			{ 0.26, J({ Hips = { 10, 4, 0, 0, -0.1, 1.1 }, Chest = { 14, 0, 0 }, Head = { 10, 0, 0 }, L = { -3.6, 5.6, -2 }, R = { 2.2, 8.8, 0.4 }, LegL = { 22, 0, -8 }, LegR = { -18, 0, 8 } }, chain(-20, 0, 0, -10)), "in" },
			{ 0.38, J({ Hips = { 8, 0, 0, 0, -0.1, 1.1 }, Chest = { 8, 0, 0 }, Head = { 6, 0, 0 }, L = { -3.4, 5.6, -2 }, R = { 1.6, 8.9, 0.8 } }, chain(-58, 0, -24, 14)), "in" },
			{ 0.46, J({ Hips = { -14, 0, 0, 0, -0.5, 0.6 }, Chest = { -20, 0, 0 }, Head = { -30, 0, 0 }, L = { -2.6, 6.8, -2.6 }, R = { 2.4, 8.2, -0.8 } }, chain(-90, 0, -10, 6), hair(20, 34, 46), { Paper = { 0, 90, 30, 0, 1.6, 0 } }), "out" },
			{ 0.7, J({ Hips = { -8, 0, 0, 0, -0.4, 0.4 }, Chest = { -12, 0, 0 }, Head = { -16, 14, 10 }, L = { -1.5, 8.4, -1.4 } }, chain(20, 0, 10), { Paper = { 0, 200, -10, 0, 0.3, 0 } }) }, { 0.88, J({ Head = { -8, -14, -8 }, L = { -1.5, 8.5, -1.3 } }, chain(-10, 0, -6), { Paper = { 0, 360, 0 } }) }, { 1.3, chain(0, 0, 0) }, { 1.31, { Paper = {} }, "hold" },
		}),
		faces = { { 0, "hurt" }, { 0.9, "blink" }, { 1.05, "angry" }, { 1.25, "open" } }, cues = { { 0.05, "clank" }, { 0.46, "clang" } },
	})
	-- the ship is heavier than she is after all. She sits down, the tide goes out of her hair, and she lets go of the chain
	local LINKS = { "Link1", "Link2", "Link3", "Link4" }
	local function heavy(x: number, z: number, lean: number): any
		return { put = { Ship = { x, 1.95, z, 0, 30, lean } }, tie = { links = LINKS, to = { x, 1.95, z } } }
	end
	local lie = heavy(4.6, -3.4, 58)
	local function tug(back: number, side: number): any
		return J({ Hips = { 10 + back, -36, 0, 0.4, -0.5, 0.4 + back * 0.05 }, Chest = { 4, -14, side }, Head = { -6, -10, 0 }, R = { 3.2, 4.2, -2.4 }, L = { 2.2, 4.6, -2.6 }, LegL = { 34, 0, -12 }, LegR = { 20, 0, 12 }, FootL = { -36, 0, 0 }, FootR = { -26, 0, 0 } }, heavy(4.6 - back * 0.03, -3.4 + back * 0.02, 58 - back))
	end
	local sit = { Hips = { 8, 0, 0, 0, -1.75, 0.6 }, Chest = { -6, 0, 0 }, Head = { 4, -14, 0 }, R = { 3.2, 3.4, -2.2 }, L = { -2.4, 1.4, -1.4 }, LegL = { 82, 0, -20 }, LegR = { 82, 0, 20 }, FootL = { -6, 0, -10 }, FootR = { -6, 0, 10 } }
	local loose = J(sit, { Hips = { 12, 0, 0, 0, -1.8, 0.8 }, Chest = { -24, 0, 4 }, Head = { -30, -8, 14 }, R = { 2.6, 0.8, -2.2 }, L = { -2.6, 0.8, -1.6 } })
	local flat = { Wave = { 0, 0, 24, 0, -0.2, 0 }, Crest = { 0, 0, 62 }, Curl = { 0, 0, 40 } }
	local function sail(x: number, y: number, z: number, turn: number, lean: number): any
		return { put = { Ship = { 4.6, 1.95, -3.4, 0, 30, 64 }, Paper = { x, y, z, 0, turn, lean } } }
	end
	local slack = J(chain(64, -100, 0, 9), { hold = { Grip = { 0, 0, 0, 0.7, -0.5, -0.5 } } })
	s:clip("fall", {
		length = 4, hold = true,
		keys = act({
			{ 0, chain(0, 0, 0) }, { 0.14, J({ Hips = { 12, 10, 0, 0, 0, 0.8 }, Chest = { 18, 10, 0 }, Head = { 20, 0, 0 }, L = { -3.8, 6.4, -1.4 } }, chain(40, 0, 40), hair(-14, -20, -26)), "out" }, { 0.44, J(tug(-14, 0), { Hips = { -14, -36, 0, 0.8, -0.6, -0.4 }, R = { 3.8, 3.6, -3 } }), "in" },
			{ 0.62, tug(4, 0), "out" }, { 0.76, tug(-4, 4), "in" }, { 0.92, tug(8, 0), "out" }, { 1.06, tug(-4, -4), "in" }, { 1.3, tug(14, 0), "out" }, { 1.42, tug(6, 0) },
			{ 1.66, J(sit, lie, hair(16, 20, 30)), "in" }, { 1.78, J(sit, { Hips = { 10, 0, 0, 0, -1.3, 0.6 } }, lie), "out" }, { 1.9, J(sit, lie), "in" }, { 2.3, J(sit, { Head = { -8, -20, -6 } }, lie) },
			-- the wave runs out, and the paper boat sails down it
			{ 2.75, J(loose, flat, lie, sail(-3.6, 6.2, -1.4, 60, 40)), "in" }, { 3.05, J(loose, flat, slack, sail(-3.2, 1.0, -4.4, 50, 10)), "in" }, { 3.5, J(loose, flat, slack, sail(-2, 0.42, -6.2, 40, 0)), "out" }, { 4, J(loose, flat, slack, sail(-2, 0.42, -6.2, 40, 0)) },
		}),
		faces = { { 0, "hurt" }, { 0.5, "angry" }, { 1.66, "hurt" }, { 2.0, "open" }, { 2.6, "blink" } },
		cues = { { 0.44, "crash" }, { 0.62, "clank" }, { 0.92, "clank" }, { 1.3, "clank" }, { 1.66, "stomp" }, { 2.75, "clank" }, { 3.05, "clank" } },
	})
	Moves.settle(s)

	-- ───── aura: foam blows off the crest, drops fall from the keel, and small waves run out from under her skirt ─────
	s:aura(function(d, t, c)
		local p, floor = c.power, c.root * CFrame.new(0, 0.12, 0)
		local curl, ship = c.socket("Curl").Position, c.socket("Ship").Position
		for i = 1, if c.low then 4 else 9 do
			local age = (t * 0.55 + i * 0.111) % 1
			local side = math.sin(i * 2.4)
			d:ball(curl + Vector3.new(side * 0.8 * age, 0.6 * math.sin(age * 3.1) - 5.4 * age * age, math.cos(i * 1.7) * age), 0.42 * (1 - age) + 0.08, if i % 3 == 0 then FOAM else SEA, 0.8 * (1 - age * age) * p, "smooth")
		end
		for i = 1, if c.low then 2 else 5 do
			local age = (t * 1.1 + i * 0.2) % 1
			d:ball(CFrame.new(ship + Vector3.new(math.sin(i * 2.1) * 0.6, -0.7 - (ship.Y - 0.8) * age * age, math.cos(i * 2.7) * 1.3)), Vector3.new(0.16, 0.42, 0.16), SEA, 0.85 * p, "smooth")
		end
		for i = 0, 2 do
			local age = (t * 0.32 + i / 3) % 1
			d:ring(floor, 2.4 + 5 * age, 0.5 * (1 - age) + 0.08, SEA, 0.5 * (1 - age) * p, 360)
			-- little crests riding on the ring
			for k = 1, if c.low then 0 else 4 do
				local at = floor * CFrame.Angles(0, k * 1.571 + i * 0.6 + t * 0.3, 0) * CFrame.new(0, 0.1, -2.4 - 5 * age)
				d:ball(at, Vector3.new(1.5, 0.9 * math.sin(age * 3.14), 0.6), SEA, 0.6 * (1 - age) * p, "smooth")
			end
		end
		-- gulls made of foam circle her
		for i = 1, if c.low then 1 else 3 do
			local a = t * 0.9 + i * 2.09
			local at = c.root * CFrame.Angles(0, a, 0) * CFrame.new(0, 8.5 + math.sin(t * 1.3 + i * 2), -5.6)
			local flap = 0.5 * math.sin(t * 7 + i)
			for side = -1, 1, 2 do
				d:ball(at * CFrame.Angles(0, 0, side * (0.3 + flap)) * CFrame.new(side * 0.5, 0, 0), Vector3.new(1.1, 0.12, 0.4), FOAM, 0.75 * p, "smooth")
			end
		end
		d:light(c.root.Position + Vector3.new(0, 3, 0), SEA, 16, 0.2 * p)
	end)
end
