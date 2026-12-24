--!strict
-- Box Knight: a huge, worried knight who lives in his own parcel. Bubble wrap shoulders, an egg box for a helmet.
-- Habit: hears something, ducks inside, shuts the lid and peeks out again.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)

local PAPER, GOLD = Color3.fromHex("FFF1D0"), Color3.fromHex("FFD27A")

return function(s: Kit.Builder)
	s:palette({
		card = "C98F52", cardDeep = "8F5B2E", paper = "FFF1D0", red = "D8363F", teal = "2F8F88", tealDeep = "1C5C60",
		skin = "F0C09A", bubble = "D8F6F0", ink = "2A2028", glow = "FFD27A", eye = "8A5A2E", cheek = "E8907A",
	})
	s.info.height, s.info.radius = 7, 2

	s:bone("Hips", "Root", { 0, 1.4, 0 })
	s:bone("Chest", "Hips", { 0, 0, 0 })

	-- the parcel: soft corners, panels that bulge a little
	s:box("Chest", { 3.0, 2.9, 0.16 }, { 0, 1.5, -1.17 }, "card", { rot = { 1.5, 0, 0.6 } })
	s:box("Chest", { 3.0, 2.9, 0.16 }, { 0, 1.5, 1.17 }, "card", { rot = { -1.5, 0, 0 } })
	s:box("Chest", { 3.1, 0.16, 2.4 }, { 0, 0.06, 0 }, "cardDeep")
	s:mirror(function(side)
		s:box("Chest", { 0.16, 2.9, 2.3 }, { side * 1.52, 1.5, 0 }, "card", { rot = { 0, 0, side * -1.5 } })
		s:cyl("Chest", 0.34, 3.0, { side * 1.5, 1.5, -1.12 }, "cardDeep", { rot = { 1, 0, side * -1 } })
		s:cyl("Chest", 0.34, 3.0, { side * 1.5, 1.5, 1.12 }, "cardDeep", { rot = { -1, 0, side * -1 }, d = 2 })
	end)
	-- dark inside, so it looks deep when he ducks
	s:box("Chest", { 2.8, 0.1, 2.1 }, { 0, 2.55, 0 }, "ink")
	-- a dented corner with a patch
	s:tri("Chest", { -1.68, 0.05, -1.2 }, { -0.9, 0.0, -1.3 }, { -1.6, 0.85, -1.3 }, 0.12, "cardDeep", { d = 2 })
	s:box("Chest", { 0.95, 0.3, 0.06 }, { -1.05, 0.72, -1.33 }, "paper", { rot = { 0, 0, 40 }, d = 2 })
	-- red string, with a bow on the chest
	s:box("Chest", { 0.17, 2.96, 0.1 }, { 0.42, 1.48, -1.36 }, "red")
	s:box("Chest", { 3.1, 0.17, 0.1 }, { 0, 0.98, -1.36 }, "red", { rot = { 0, 0, 0.6 } })
	s:box("Chest", { 0.1, 0.17, 2.5 }, { 1.64, 0.98, 0 }, "red", { d = 2 })
	s:box("Chest", { 0.1, 0.17, 2.5 }, { -1.64, 0.98, 0 }, "red", { d = 2 })
	s:box("Chest", { 3.1, 0.17, 0.1 }, { 0, 0.98, 1.3 }, "red", { d = 2 })
	s:box("Chest", { 0.17, 2.96, 0.1 }, { 0.42, 1.48, 1.3 }, "red", { d = 2 })
	s:ball("Chest", { 0.36, 0.32, 0.3 }, { 0.42, 0.98, -1.42 }, "red")
	s:mirror(function(side, L)
		s:tri("Chest", { 0.42, 0.98, -1.44 }, { 0.42 + side * 0.62, 1.34, -1.5 }, { 0.42 + side * 0.66, 0.78, -1.5 }, 0.16, "red", { d = 2, shadow = false })
		s:bone("String" .. L, "Chest", { 0.42 + side * 0.08, 0.92, -1.44 }, { 0, 0, side * 20 })
		s:box("String" .. L, { 0.17, 0.8, 0.08 }, { 0, -0.42, 0 }, "red", { d = 2, shadow = false })
	end)
	s:sway({ "StringL", "StringR" }, { stiff = 60, damp = 5, lift = 50, wind = 5 })
	-- this side up
	for i, x in { -1.05, -0.45 } do
		s:tri("Chest", { x - 0.27, 2.06, -1.36 }, { x + 0.27, 2.06, -1.36 }, { x, 2.52, -1.35 }, 0.07, "ink", { d = i, shadow = false })
		s:box("Chest", { 0.2, 0.5, 0.07 }, { x, 1.82, -1.36 }, "ink", { d = i, shadow = false })
	end
	s:box("Chest", { 0.95, 0.09, 0.07 }, { -0.75, 1.48, -1.37 }, "ink", { d = 2, shadow = false })
	-- a stamp that glows softly and a postmark
	s:box("Chest", { 0.62, 0.76, 0.08 }, { 1.05, 2.1, -1.36 }, "paper", { rot = { 0, 0, -8 }, d = 2 })
	s:box("Chest", { 0.44, 0.56, 0.1 }, { 1.05, 2.1, -1.37 }, "glow", { mat = "neon", rot = { 0, 0, -8 }, d = 2, shadow = false })

	-- four flaps: the front one hangs like a bib, the others stand up like a collar
	s:bone("FlapF", "Chest", { 0, 2.98, -1.2 }, { -112, 0, 0 })
	s:box("FlapF", { 2.9, 0.92, 0.1 }, { 0, 0.46, 0 }, "card")
	s:box("FlapF", { 2.7, 0.8, 0.05 }, { 0, 0.44, 0.06 }, "paper", { d = 2 })
	s:bone("FlapB", "Chest", { 0, 3.02, 1.2 }, { 12, 0, 0 })
	s:box("FlapB", { 2.9, 1.2, 0.1 }, { 0, 0.6, 0 }, "card")
	s:box("FlapB", { 2.7, 1.08, 0.05 }, { 0, 0.58, -0.06 }, "paper", { d = 2 })
	s:mirror(function(side, L)
		s:bone("Flap" .. L, "Chest", { side * 1.55, 3.0, 0 }, { 0, 0, side * -(if side > 0 then 48 else 62) })
		s:box("Flap" .. L, { 0.1, 1.35, 2.2 }, { 0, 0.68, 0 }, "card")
		s:box("Flap" .. L, { 0.05, 1.22, 2.05 }, { side * -0.06, 0.66, 0 }, "paper", { d = 2 })
	end)
	-- packing peanuts spill over the edge
	for i, p in { { -1.1, 3.02, -0.95 }, { 1.05, 3.0, -0.9 }, { -0.45, 2.96, -1.12 }, { 0.5, 2.98, -1.08 } } do
		s:ball("Chest", { 0.5, 0.34, 0.36 }, { p[1], p[2], p[3] }, "paper", { rot = { i * 40, i * 70, i * 25 }, d = if i <= 2 then 2 else 3 })
	end

	-- head: egg box helmet, plaster on the cheek, very worried
	s:bone("Head", "Chest", { 0, 3.05, -0.1 })
	s:ball("Head", { 1.72, 1.62, 1.56 }, { 0, 0.72, 0 }, "skin")
	s:cyl("Head", 0.9, 0.8, { 0, -0.2, 0 }, "teal")
	s:cyl("Head", 1.8, 0.3, { 0, 1.12, 0.05 }, "tealDeep", { rot = { -6, 0, 0 } })
	s:ball("Head", { 1.82, 1.2, 1.68 }, { 0, 1.2, 0.06 }, "teal")
	for i, p in { { -0.44, -0.34 }, { 0.44, -0.34 }, { -0.44, 0.42 }, { 0.44, 0.42 }, { 0, 0.04 } } do
		s:cyl("Head", 0.56, 0.52, { p[1], 1.74 + (if i == 5 then 0.14 else 0), p[2] }, "teal", { rot = { p[2] * 30, 0, p[1] * -34 }, d = if i <= 2 then 1 else 2 })
		s:cyl("Head", 0.36, 0.56, { p[1], 1.75 + (if i == 5 then 0.14 else 0), p[2] }, "tealDeep", { rot = { p[2] * 30, 0, p[1] * -34 }, d = 3 })
	end
	s:mirror(function(side)
		s:ball("Head", { 0.3, 0.44, 0.34 }, { side * 0.84, 0.66, 0.02 }, "skin")
		s:ball("Head", { 0.32, 0.15, 0.08 }, { side * 0.56, 0.38, -0.62 }, "cheek", { rot = { 0, side * -26, 0 }, d = 3, shadow = false, on = "full" })
	end)
	s:ball("Head", { 0.42, 0.34, 0.34 }, { 0, 0.52, -0.8 }, "cheek", { d = 2, on = "full" })
	s:box("Head", { 0.46, 0.17, 0.05 }, { 0.62, 0.3, -0.62 }, "paper", { rot = { 0, -40, 30 }, d = 3, shadow = false })
	s:eyes("Head", { 0.37, 0.76, -0.71 }, { 0.34, 0.46 }, "eye", { brow = "cardDeep", tilt = -16, turn = 16, on = "full" })
	s:mask("Head", { 1.6, 1.36, 0.74 }, { 0, 0.66, -0.48 }, { glow = "glow", drop = -0.04 })
	s:ball("Head", { 0.2, 0.13, 0.08 }, { 0.04, 0.2, -0.71 }, "ink", { face = "open|blink", d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.6, 0.2, 0.08 }, { 0, 0.2, -0.71 }, "paper", { face = "angry", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.42, 0.42, 0.12 }, { 0, 0.18, -0.68 }, "ink", { face = "hurt", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.62, 0.36, 0.12 }, { 0, 0.2, -0.68 }, "ink", { face = "happy", d = 2, shadow = false, on = "full" })

	s:mirror(function(side, L)
		-- bubble wrap on the shoulders
		s:bone("Arm" .. L, "Chest", { side * 1.72, 2.3, 0 }, { 6, 0, side * 16 })
		local arm = "Arm" .. L
		s:ball(arm, { 1.34, 1.3, 1.4 }, { side * 0.12, 0.05, 0 }, "teal")
		for i = 1, 6 do
			local ring = if i == 1 then 0 else 1
			local a = i * math.pi * 0.4
			local tilt = ring * 48
			local out = CFrame.Angles(0, a, 0) * CFrame.Angles(math.rad(tilt), 0, 0) * CFrame.new(0, 0.66, 0)
			s:ball(arm, { 0.46, 0.46, 0.46 }, { side * 0.12 + out.X * 1.02, 0.06 + out.Y, out.Z * 1.05 }, "bubble", { mat = "glass", d = if i == 1 then 1 else 2 })
		end
		-- arms are cardboard tubes
		s:cyl(arm, 0.68, 1.0, { side * 0.1, -0.72, 0 }, "card")
		s:bone("Fore" .. L, arm, { side * 0.1, -1.2, 0 }, { 58, 0, side * -16 })
		local fore = "Fore" .. L
		s:ball(fore, { 0.62, 0.62, 0.62 }, { 0, 0, 0 }, "tealDeep")
		s:cyl(fore, 0.8, 0.8, { 0, -0.48, 0 }, "card")
		s:cyl(fore, 0.86, 0.14, { 0, -0.86, 0 }, "paper", { d = 2 })
		s:bone("Hand" .. L, fore, { 0, -1.12, 0 })
		s:ball("Hand" .. L, { 0.8, 0.78, 0.8 }, { 0, 0, 0 }, "red")
		s:ball("Hand" .. L, { 0.3, 0.5, 0.32 }, { side * -0.36, 0.08, -0.14 }, "red", { rot = { 20, 0, side * 34 }, d = 2 })
		-- short tube legs in big boots
		s:bone("Leg" .. L, "Hips", { side * 0.82, 0.05, 0 })
		s:cyl("Leg" .. L, 0.86, 0.9, { 0, -0.36, 0 }, "card")
		s:cyl("Leg" .. L, 0.94, 0.14, { 0, -0.7, 0 }, "paper", { d = 2 })
		s:bone("Foot" .. L, "Leg" .. L, { 0, -0.98, 0 })
		s:ball("Foot" .. L, { 1.0, 0.84, 1.0 }, { 0, 0.04, 0 }, "teal")
		s:ball("Foot" .. L, { 1.06, 0.66, 1.36 }, { 0, -0.1, -0.26 }, "teal")
		s:box("Foot" .. L, { 1.0, 0.14, 1.5 }, { 0, -0.4, -0.18 }, "ink", { d = 2 })
	end)

	-- a roll of tape on one fist, the lid of the parcel on the other
	s:bone("Roll", "ForeR", { 0, -0.62, 0 })
	s:cyl("Roll", 1.5, 0.62, { 0, 0, 0 }, "glow", { rot = { 0, 0, 0 } })
	s:cyl("Roll", 1.06, 0.68, { 0, 0, 0 }, "red")
	s:bone("Loose", "Roll", { 0.72, 0, 0 }, { 0, 0, 0 })
	s:box("Loose", { 0.06, 0.9, 0.56 }, { 0, -0.4, 0 }, "glow", { d = 2 })
	s:sway({ "Loose" }, { stiff = 50, damp = 5, lift = 80, wind = 10 })
	s:bone("Lid", "HandL", { -0.1, -0.1, -0.3 }, { -35, 71.2, -46.7 })
	s:box("Lid", { 2.1, 2.5, 0.14 }, { 0, 0, -0.34 }, "card")
	s:mirror(function(side)
		s:box("Lid", { 0.14, 2.5, 0.44 }, { side * 1.04, 0, -0.16 }, "cardDeep", { d = 2 })
		s:box("Lid", { 2.1, 0.14, 0.44 }, { 0, side * 1.24, -0.16 }, "cardDeep", { d = 2 })
	end)
	s:box("Lid", { 0.3, 2.54, 0.08 }, { 0, 0, -0.42 }, "paper")
	s:tri("Lid", { -0.55, -0.1, -0.46 }, { 0.55, -0.1, -0.46 }, { 0, 0.75, -0.46 }, 0.07, "red", { d = 2 })
	s:box("Lid", { 0.36, 0.7, 0.07 }, { 0, -0.42, -0.46 }, "red", { d = 2 })

	s:trail("HandR", { 0, 0.6, 0 }, { 0, -0.5, 0 }, "glow")
	s:socket("Hand", "HandR", { 0, -0.4, 0 })
	s:socket("Mouth", "Head", { 0, 0.2, -0.9 })
	s:socket("Top", "Head", { 0, 2.2, 0 })
	-- ───── animation ─────
	-- how each flap turns to lie shut
	local SHUT = { F = { 202, 0, 0 }, B = { -100, 0, 0 }, L = { 0, 0, -150 }, R = { 0, 0, 136 } }
	-- flap keys: closed between the two times, with a small bounce when they fly open
	local function flap(name: string, shut: number, open: number): { any }
		local v = SHUT[name]
		return {
			{ 0, 0, 0, 0 }, { shut - 0.12, v[1] * -0.08, 0, v[3] * -0.08, e = "out" }, { shut, v[1], 0, v[3], e = "in" }, { open, v[1], 0, v[3] },
			{ open + 0.09, v[1] * -0.2, 0, v[3] * -0.3, e = "out" }, { open + 0.24, v[1] * 0.08, 0, v[3] * 0.1 }, { open + 0.38, 0, 0, 0 },
		}
	end
	s:clip("idle", {
		length = 6, loop = true,
		waves = { { "Chest", "rx", 1.2, 3 }, { "Hips", "y", 0.05, 1.5 }, { "FlapB", "rx", 3, 3, 0.2 }, { "FlapL", "rz", 3, 3, 0.4 }, { "FlapR", "rz", 3, 3, 0.6 }, { "ArmL", "rx", 2, 3 }, { "ArmR", "rx", 2, 3, 0.3 } },
		keys = {
			-- left, right, a noise: down he goes. One eye over the edge, then up again
			Head = {
				{ 0, 0, 0, 0 }, { 0.6, 0, 32, 0 }, { 1.2, 0, 32, 0 }, { 1.6, 0, -34, 0 }, { 2.2, 0, -34, 0 }, { 2.4, 16, 0, 0, y = 0.2, e = "out" }, { 2.56, 0, 0, 0, y = -2.35, e = "in" },
				{ 3.5, 0, 0, 0, y = -2.35 }, { 3.85, 0, 0, 0, y = -0.72 }, { 4.1, 0, 26, 0, y = -0.72 }, { 4.4, 0, -26, 0, y = -0.72 }, { 4.7, 0, 0, 0, y = -0.72 }, { 5.0, 6, 0, 0, y = 0.14, e = "back" }, { 5.3, 0, 0, 0 },
			},
			FlapF = flap("F", 2.74, 3.55), FlapB = flap("B", 2.68, 3.6), FlapL = flap("L", 2.6, 3.65), FlapR = flap("R", 2.64, 3.7),
			ArmR = { { 0, 0, 0, 0 }, { 2.3, 0, 0, 0 }, { 2.42, 30, 0, 24, e = "out" }, { 2.6, 0, 0, -6, e = "in" }, { 5, 0, 0, 0 } },
			Hips = { { 0, 0, 0, 0 }, { 2.3, 0, 0, 0 }, { 2.42, 0, 0, 0, y = 0.24, e = "out" }, { 2.58, 0, 0, 0, y = -0.3, e = "in" }, { 3.7, 0, 0, 0, y = -0.16 }, { 5.1, 0, 0, 0 } },
		},
		faces = { { 0, "open" }, { 2.3, "hurt" }, { 5.0, "open" } }, cues = { { 2.62, "knock" }, { 2.74, "knock" } },
	})
	-- a parcel that waddles: corner, corner, corner
	Moves.walk(s, {
		time = 0.72, stride = 34, bob = 0.14, arms = 16, lean = 4, sway = 7, hold = { "ArmL", "ForeL" }, cue = "stomp",
		waves = { { "FlapB", "rx", 14, 0.36 }, { "FlapL", "rz", 14, 0.36, 0.2 }, { "FlapR", "rz", 14, 0.36, 0.5 }, { "FlapF", "rx", 10, 0.36, 0.3 }, { "Head", "y", 0.1, 0.36, 0.4 }, { "ArmL", "rx", 6, 0.72 } },
	})
	-- ducks, shuts himself up, rocks back, and goes off like a parcel down a chute
	s:clip("attack", {
		length = 2.8, hit = 1.2,
		keys = {
			Head = { { 0, 0, 0, 0 }, { 0.2, 18, 0, 0, y = 0.24, e = "out" }, { 0.36, -6, 0, 0, y = -2.35, e = "in" }, { 1.76, 0, 0, 0, y = -2.35 }, { 1.9, 14, 0, 0, y = 0.5, e = "out" }, { 2.06, -8, 0, 12, y = -0.1, e = "in" }, { 2.26, 0, 0, -14 }, { 2.44, 0, 0, 12 }, { 2.6, 0, 0, -6 }, { 2.75, 0, 0, 0 } },
			FlapL = flap("L", 0.42, 1.74), FlapR = flap("R", 0.47, 1.76), FlapB = flap("B", 0.52, 1.72), FlapF = flap("F", 0.58, 1.7),
			Hips = {
				{ 0, 0, 0, 0 }, { 0.2, 6, 0, 0, y = 0.4, e = "out" }, { 0.36, 0, 0, 0, y = 0.3 }, { 0.5, 0, 0, 0, y = -1.36, e = "in" }, { 0.6, 0, 0, 0, y = -1.3 }, { 0.92, 13, 0, 0, y = -1.2, z = 1.3, e = "out" }, { 1.07, 17, 0, 0, y = -1.14, z = 1.6 },
				{ 1.2, -13, 0, 0, y = -1.1, z = -0.5, e = "in" }, { 1.34, -6, 0, 4, y = -0.95 }, { 1.48, -9, 0, -4, y = -1.2 }, { 1.6, -8, 0, 2, y = -1.1 }, { 1.7, -34, 0, 0, y = -0.8, z = -0.5, e = "out" }, { 1.88, 6, 0, 0, y = 0.2, e = "in" }, { 2.02, 0, 0, 0, y = -0.12 }, { 2.2, 0, 0, 0 },
			},
			Chest = { { 0, 0, 0, 0 }, { 0.6, 0, 0, 0 }, { 0.72, 0, 0, 2 }, { 0.79, 0, 0, -2 }, { 0.86, 0, 0, 2.5 }, { 0.93, 0, 0, -2.5 }, { 1.0, 0, 0, 3 }, { 1.07, 0, 0, -3 }, { 1.2, 0, 0, 0 }, { 2.1, 0, 10, 0 }, { 2.35, 0, -10, 0 }, { 2.7, 0, 0, 0 } },
			LegL = { { 0, 0, 0, 0 }, { 0.34, 0, 0, 0 }, { 0.5, 0, 0, 0, y = 1.35, e = "in" }, { 1.68, 0, 0, 0, y = 1.35 }, { 1.88, -14, 0, -6, e = "out" }, { 2.2, 0, 0, 0 } },
			LegR = { { 0, 0, 0, 0 }, { 0.34, 0, 0, 0 }, { 0.5, 0, 0, 0, y = 1.35, e = "in" }, { 1.68, 0, 0, 0, y = 1.35 }, { 1.88, 20, 0, 6, e = "out" }, { 2.2, 0, 0, 0 } },
			ArmL = { { 0, 0, 0, 0 }, { 0.2, 34, 0, -40, e = "out" }, { 0.6, 40, 0, 20 }, { 1.07, 34, 0, 20 }, { 1.2, 66, 0, 34, e = "in" }, { 1.6, 64, 0, 34 }, { 1.8, 30, 0, -46, e = "out" }, { 2.4, 10, 0, -8 }, { 2.75, 0, 0, 0 } },
			ForeL = { { 0, 0, 0, 0 }, { 0.6, 10, 0, 0 }, { 1.2, -10, 0, 10, e = "in" }, { 1.6, -10, 0, 10 }, { 1.8, 0, 0, 0 } },
			Lid = { { 0, 0, 0, 0 }, { 0.6, -40.2, 3.2, -30.8 }, { 1.07, -40.2, 3.2, -30.8 }, { 1.2, -29.2, 25.9, -46.4 }, { 1.6, -29.2, 25.9, -46.4 }, { 1.84, 0, 0, 0 } },
			ArmR = { { 0, 0, 0, 0 }, { 0.2, 60, 0, 60, e = "out" }, { 0.6, -20, 0, 10 }, { 1.07, -64, 0, 26 }, { 1.2, -30, 0, 34, e = "in" }, { 1.6, -44, 0, 40 }, { 1.8, 80, 0, 46, e = "out" }, { 2.4, 10, 0, 8 }, { 2.75, 0, 0, 0 } },
			ForeR = { { 0, 0, 0, 0 }, { 0.2, 40, 0, 0 }, { 1.07, -20, 0, 0 }, { 1.2, -40, 0, 0 }, { 1.8, 0, 0, 0 } },
		},
		faces = { { 0, "hurt" }, { 1.86, "hurt" }, { 2.6, "open" } },
		cues = { { 0.05, "breath" }, { 0.42, "knock" }, { 0.5, "stomp" }, { 0.58, "knock" }, { 1.2, "scrape" }, { 1.68, "crash" }, { 1.9, "stomp" } },
	})
	local flutter = function(name: string): { any }
		local v = SHUT[name]
		return { { 0, 0, 0, 0 }, { 0.08, v[1] * 0.2, 0, v[3] * 0.28, e = "out" }, { 0.2, v[1] * -0.1, 0, v[3] * -0.16 }, { 0.36, 0, 0, 0 } }
	end
	Moves.hits(s, {
		low = 1.1, heavy = true, fall = "back",
		hurt = { FlapB = flutter("B"), FlapL = flutter("L"), FlapR = flutter("R"), FlapF = flutter("F"), Head = { { 0, 0, 0, 0 }, { 0.08, 20, 0, 0, y = -0.6, e = "out" }, { 0.36, 0, 0, 0 } } },
		launch = { FlapB = flap("B", 0.2, 0.62), FlapL = flap("L", 0.16, 0.6), FlapR = flap("R", 0.18, 0.64), FlapF = flap("F", 0.24, 0.58), Head = { { 0, 0, 0, 0 }, { 0.1, 0, 0, 0, y = -2.3, e = "in" }, { 0.64, 0, 0, 0, y = -2.3 }, { 0.78, 0, 0, 0, y = 0.3, e = "out" }, { 1, 0, 0, 0 } } },
		-- gives up, closes the parcel and tips over
		down = {
			Head = { { 0, 0, 0, 0 }, { 0.14, 20, 0, 0, y = 0.2, e = "out" }, { 0.3, 0, 0, 0, y = -2.35, e = "in" } },
			FlapB = { { 0, 0, 0, 0 }, { 0.42, -100, 0, 0, e = "in" } }, FlapF = { { 0, 0, 0, 0 }, { 0.36, 0, 0, 0 }, { 0.5, 202, 0, 0, e = "in" } }, FlapL = { { 0, 0, 0, 0 }, { 0.34, 0, 0, -150, e = "in" } }, FlapR = { { 0, 0, 0, 0 }, { 0.38, 0, 0, 136, e = "in" } },
		},
	})
	-- delivered from very high up
	s:clip("spawn", {
		length = 1.3, fade = 0,
		keys = {
			Root = { { 0, 0, 0, 0, y = 24 }, { 0.42, 0, 0, 0, e = "fall" }, { 0.56, 0, 0, 0, y = 1.5, e = "out" }, { 0.7, 0, 0, 0, e = "in" } },
			Hips = { { 0, 24, 40, 14, y = -1.3 }, { 0.42, 0, 0, 0, y = -1.36, e = "in" }, { 0.56, 5, 10, 0, y = -1.3 }, { 0.7, 0, 0, 0, y = -1.36 }, { 0.82, 0, 0, 0, y = -1.36 }, { 0.98, 0, 0, 0, y = 0.24, e = "out" }, { 1.12, 0, 0, 0, y = -0.08, e = "in" }, { 1.25, 0, 0, 0 } },
			LegL = { { 0, 0, 0, 0, y = 1.35 }, { 0.82, 0, 0, 0, y = 1.35 }, { 0.96, 0, 0, 0, e = "out" } }, LegR = { { 0, 0, 0, 0, y = 1.35 }, { 0.82, 0, 0, 0, y = 1.35 }, { 0.96, 0, 0, 0, e = "out" } },
			Head = { { 0, 0, 0, 0, y = -2.35 }, { 0.84, 0, 0, 0, y = -2.35 }, { 1.0, 12, 0, 0, y = 0.4, e = "out" }, { 1.2, 0, 0, 0 } },
			FlapB = { { 0, -100, 0, 0 }, { 0.76, -100, 0, 0 }, { 0.86, 20, 0, 0, e = "out" }, { 1.1, 0, 0, 0 } }, FlapF = { { 0, 202, 0, 0 }, { 0.74, 202, 0, 0 }, { 0.86, -30, 0, 0, e = "out" }, { 1.1, 0, 0, 0 } },
			FlapL = { { 0, 0, 0, -150 }, { 0.78, 0, 0, -150 }, { 0.88, 0, 0, 30, e = "out" }, { 1.1, 0, 0, 0 } }, FlapR = { { 0, 0, 0, 136 }, { 0.8, 0, 0, 136 }, { 0.9, 0, 0, -30, e = "out" }, { 1.1, 0, 0, 0 } },
			ArmL = { { 0, 0, 0, 14 }, { 0.8, 0, 0, 14 }, { 0.98, 70, 0, -60, e = "out" }, { 1.25, 0, 0, 0 } }, ArmR = { { 0, 0, 0, -14 }, { 0.8, 0, 0, -14 }, { 0.98, 70, 0, 60, e = "out" }, { 1.25, 0, 0, 0 } },
		},
		faces = { { 0, "hurt" }, { 1.1, "open" } }, cues = { { 0.42, "crash" }, { 0.7, "knock" }, { 0.98, "stomp" } },
	})
	-- hops up and down in his box, flaps clapping
	s:clip("cheer", {
		length = 0.8, loop = true,
		keys = {
			Hips = { { 0, 0, 0, 0, y = -0.2 }, { 0.2, 0, 0, 4, y = 0.7, e = "out" }, { 0.4, 0, 0, 0, y = -0.2, e = "in" }, { 0.6, 0, 0, -4, y = 0.7, e = "out" }, { 0.8, 0, 0, 0, y = -0.2, e = "in" } },
			Head = { { 0, 0, 0, 0, y = -0.5 }, { 0.22, 12, 0, 6, y = 0.3, e = "out" }, { 0.4, 0, 0, 0, y = -0.5 }, { 0.62, 12, 0, -6, y = 0.3, e = "out" }, { 0.8, 0, 0, 0, y = -0.5 } },
			ArmL = { { 0, 40, 0, -20 }, { 0.2, 120, 0, -34, e = "out" }, { 0.4, 40, 0, -20 }, { 0.6, 120, 0, -34, e = "out" } }, ArmR = { { 0, 40, 0, 20 }, { 0.2, 150, 0, 24, e = "out" }, { 0.4, 40, 0, 20 }, { 0.6, 150, 0, 24, e = "out" } },
			LegL = { { 0, 0, 0, 0 }, { 0.2, 20, 0, -8 }, { 0.4, 0, 0, 0 }, { 0.6, -10, 0, -8 } }, LegR = { { 0, 0, 0, 0 }, { 0.2, -10, 0, 8 }, { 0.4, 0, 0, 0 }, { 0.6, 20, 0, 8 } },
		},
		waves = { { "FlapB", "rx", 30, 0.4 }, { "FlapL", "rz", 26, 0.4 }, { "FlapR", "rz", 26, 0.4, 0.5 }, { "FlapF", "rx", 24, 0.4, 0.25 } },
		faces = { { 0, "happy" } }, cues = { { 0.4, "stomp" }, { 0.79, "stomp" } },
	})
	Moves.settle(s)

	-- ───── aura: packing peanuts bob around him as if there were no floor ─────
	s:aura(function(d, t, c)
		local n = if c.low then 5 else 10
		for i = 1, n do
			local a = i * 2.4 + t * 0.35
			local r = 2.5 + 0.5 * math.sin(i * 1.7)
			local y = 0.6 + (i * 0.71) % 1 * 5 + math.sin(t * 1.4 + i * 1.3) * 0.35
			local cf = c.root * CFrame.new(math.cos(a) * r, y, math.sin(a) * r) * CFrame.Angles(t * 0.8 + i, t * 0.5, i)
			d:ball(cf, Vector3.new(0.4, 0.22, 0.24), PAPER, 0.95 * c.power, "smooth")
			d:ball(cf * CFrame.new(0.12, 0.05, 0), Vector3.new(0.2, 0.26, 0.24), PAPER, 0.95 * c.power, "smooth")
		end
		d:ring(c.root * CFrame.new(0, 0.12, 0) * CFrame.Angles(0, t * 0.4, 0), 2.6, 0.12, GOLD, 0.6 * c.power, 300)
	end)
end
