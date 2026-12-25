--!strict
-- The Kite Duke: a pale nobleman who never touches the floor. A torn storm kite holds him up by glowing strings.
-- Habit: a string jerks one knee up. He looks at it, pushes it down again, and pretends nothing happened.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parent.Knights.Parts.moves)
local Human = require(script.Parent.Parent.Knights.Parts.human)
local Ease = Kit.Ease

local STORM, PALE, NIGHT = Color3.fromHex("9B6BFF"), Color3.fromHex("CDB8FF"), Color3.fromHex("3A2C66")
-- the ribs of the kite on one side: degrees from straight up, and how long
local RIBS = { { 3, 9.3 }, { 31, 9.6 }, { 59, 8.8 }, { 88, 7.4 } }

local function rib(side: number, turn: number, long: number): { number }
	local r = math.rad(turn)
	return { side * math.sin(r) * long, math.cos(r) * long, -0.014 * long * long }
end

return function(s: Kit.Builder)
	s:palette({
		skin = "C7B2AC", shade = "75616F", coat = "2C2648", coatDeep = "1A162B", silk = "5B4C98", silkDeep = "3A3067", wine = "5A1F33",
		silver = "A3A9BC", gold = "BE8F45", iron = "3E3D4B", hair = "211B30", glow = "C2A6FF", ink = "120E1C",
	})
	s.info.height, s.info.radius = 15, 3
	s.info.lean = false

	s:bone("Hips", "Root", { 0, 7.5, 0 })
	s:bone("Chest", "Hips", { 0, 1.2, 0 })
	s:bone("Neck", "Chest", { 0, 2.35, 0 })
	s:bone("Head", "Neck", { 0, 0.3, -0.12 })

	-- the coat: narrow waist, silk lapels, one storm stone
	s:cyl("Hips", 1.66, 0.9, { 0, 0.15, 0 }, "coatDeep")
	s:cyl("Hips", 1.8, 0.34, { 0, 0.62, 0 }, "wine")
	s:ball("Hips", { 0.62, 0.62, 0.3 }, { 0, 0.62, -0.88 }, "gold", { mat = "metal" })
	s:cone("Chest", 1.06, 3.6, { 0, 1.7, 0 }, "coat", { rot = { 180, 0, 0 } })
	s:cyl("Chest", 1.62, 1.0, { 0, -0.1, 0 }, "coat")
	s:ball("Chest", { 3.3, 1.9, 1.6 }, { 0, 1.5, 0.06 }, "coat")
	s:mirror(function(side)
		s:tri("Chest", { side * 1.6, 1.9, -0.6 }, { side * 1.6, 1.9, 0.7 }, { side * 0.62, -0.5, 0 }, 0.7, "coat")
		s:tri("Chest", { side * 1.42, 2.2, -0.7 }, { side * 0.24, 2.3, -1.06 }, { side * 0.14, -0.62, -0.96 }, 0.2, "silk")
		s:tri("Chest", { side * 1.42, 2.2, -0.7 }, { side * 1.3, 1.0, -0.92 }, { side * 0.14, -0.62, -0.96 }, 0.18, "silkDeep", { d = 2 })
		s:tube("Chest", { { side * 1.34, 0.98, -1.0 }, { side * 0.16, -0.62, -1.06 } }, 0.11, 0.11, "silver", { mat = "metal", d = 2 })
	end)
	for i = 0, 2 do
		s:tri("Chest", { -0.36 + 0.06 * i, 2.2 - i * 0.44, -1.02 - i * 0.05 }, { 0.36 - 0.06 * i, 2.2 - i * 0.44, -1.02 - i * 0.05 }, { 0, 1.3 - i * 0.5, -1.12 - i * 0.04 }, 0.1, "silver", { d = if i == 0 then 1 else 2 })
	end
	s:cyl("Chest", 0.78, 0.16, { 0, 2.04, -1.14 }, "gold", { mat = "metal", rot = { 84, 0, 0 } })
	s:ball("Chest", { 0.46, 0.5, 0.26 }, { 0, 2.04, -1.24 }, "glow", { mat = "neon" })

	-- a high collar cut like a small kite
	local fold: { { number } } = {}
	for i = -2, 2 do
		local r = math.rad(i * 37)
		table.insert(fold, { math.sin(r) * 2.1, 2.1 + math.cos(r) * 2.0, 1.2 - math.abs(i) * 0.34 })
	end
	for i = 1, 4 do
		s:tri("Chest", { 0, 1.8, 0.86 }, fold[i], fold[i + 1], 0.12, if i % 2 == 0 then "coatDeep" else "silkDeep")
	end
	for i = 1, 5 do
		s:tube("Chest", { { 0, 1.8, 0.8 }, fold[i] }, 0.12, 0.07, "gold", { mat = "metal", d = 2 })
	end

	-- the long coat, five torn strips that never hang still
	for i = -2, 2 do
		local r = math.rad(i * 47)
		local strip = s:chain("Coat" .. (i + 3), "Hips", 4, { math.sin(r) * 0.86, 0.42, math.cos(r) * 0.8 }, { 0, -1.62, 0 }, { -10 * math.cos(r), i * 47, i * 3 })
		for k = 1, 3 do
			s:box(strip[k], { 0.92 + k * 0.17, 1.74, 0.11 }, { 0, -0.8, 0 }, if i % 2 == 0 then "coat" else "coatDeep", { d = if i == -1 or i == 1 then 2 else 1 })
			if i == 0 then
				s:box(strip[k], { 0.5 + k * 0.1, 1.74, 0.06 }, { 0, -0.8, -0.08 }, "wine", { d = 2 })
			end
		end
		s:tri(strip[4], { -0.72, 0.08, 0 }, { 0.72, 0.08, 0 }, { i * 0.24, -1.7 + math.abs(i) * 0.3, 0 }, 0.11, if i % 2 == 0 then "coat" else "coatDeep", { d = if i == -1 or i == 1 then 2 else 1 })
		s:sway(strip, { stiff = 16, damp = 3.6, lift = 70, wind = 9 })
	end

	s:mirror(function(side, L)
		-- shoulders: iron cups with blades of silk
		s:bone("Arm" .. L, "Chest", { side * 1.66, 1.8, 0 }, { 0, 0, side * 8 })
		s:ball("Arm" .. L, { 1.34, 1.16, 1.34 }, { side * 0.06, 0.02, 0 }, "iron", { mat = "metal" })
		s:cone("Arm" .. L, 0.7, 1.5, { side * 0.02, 0.1, 0 }, "iron", { mat = "metal", rot = { 0, 0, side * -58 } })
		for i = 0, 2 do
			s:tri("Arm" .. L, { side * -0.1, 0.42 - i * 0.24, -0.62 }, { side * -0.1, 0.42 - i * 0.24, 0.62 }, { side * (1.7 - i * 0.24), 1.16 - i * 0.62, 0.1 }, 0.14, if i % 2 == 0 then "silk" else "silkDeep", { d = if i == 0 then 1 else 2 })
		end
		s:cyl("Arm" .. L, 1.3, 0.14, { side * 0.08, -0.36, 0 }, "gold", { mat = "metal", d = 2 })
		s:tube("Arm" .. L, { { 0, -0.2, 0 }, { side * 0.04, -2.05, 0 } }, 0.72, 0.52, "coat")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -2.05, 0 }, { 22, 0, 0 })
		s:ball("Fore" .. L, { 0.56, 0.56, 0.56 }, { 0, 0, 0 }, "coat", { d = 2 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -1.6, 0 } }, 0.5, 0.42, "coat")
		s:cone("Fore" .. L, 0.52, 1.3, { 0, -1.62, 0 }, "silkDeep")
		s:cyl("Fore" .. L, 1.06, 0.12, { 0, -1.6, 0 }, "silver", { mat = "metal" })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -1.94, 0 })
		s:ball("Hand" .. L, { 0.44, 0.56, 0.38 }, { 0, 0.04, 0 }, "ink")
		for i = -1, 1 do
			s:tube("Hand" .. L, { { i * 0.13, -0.16, 0 }, { i * 0.2, -0.62, -0.12 } }, 0.15, 0.1, "ink", { d = 2 })
		end
		s:tube("Hand" .. L, { { side * -0.2, 0, -0.04 }, { side * -0.4, -0.26, -0.2 } }, 0.15, 0.1, "ink", { d = 2 })

		-- long legs that point at the floor and never reach it
		s:bone("Leg" .. L, "Hips", { side * 0.5, -0.1, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { 0, -2.5, 0 } }, 0.86, 0.58, "coatDeep")
		s:bone("Shin" .. L, "Leg" .. L, { 0, -2.5, 0 })
		s:ball("Shin" .. L, { 0.66, 0.84, 0.6 }, { 0, 0.04, -0.12 }, "silver", { mat = "metal" })
		s:cone("Shin" .. L, 0.2, 0.62, { 0, 0.24, -0.34 }, "gold", { mat = "metal", rot = { -30, 0, 0 }, d = 2 })
		s:tube("Shin" .. L, { { 0, 0, 0 }, { 0, -2.4, 0.04 } }, 0.62, 0.4, "iron", { mat = "metal" })
		s:box("Shin" .. L, { 0.1, 1.8, 0.12 }, { 0, -1.2, -0.27 }, "silver", { mat = "metal", rot = { 3, 0, 0 }, d = 2 })
		s:bone("Foot" .. L, "Shin" .. L, { 0, -2.42, 0.04 })
		s:ball("Foot" .. L, { 0.48, 0.5, 0.56 }, { 0, 0, 0 }, "iron", { mat = "metal" })
		s:cone("Foot" .. L, 0.27, 1.5, { 0, -0.06, -0.1 }, "iron", { mat = "metal", rot = { -96, 0, 0 } })
	end)

	-- head: long, pale and offended, under a crown of lightning rods
	s:cyl("Neck", 0.62, 0.8, { 0, 0.06, 0 }, "shade", { d = 2 })
	Human.head(s, 1.86, { skin = "skin", shade = "shade", eye = "glow", brow = "hair", jaw = 0.84, tilt = 9, open = 0.98, lit = true })
	s:ball("Head", { 1.62, 1.9, 1.3 }, { 0, 1.0, 0.36 }, "hair")
	s:ball("Head", { 1.5, 0.8, 1.5 }, { 0, 1.62, 0.02 }, "hair")
	s:tri("Head", { -0.72, 1.76, -0.5 }, { 0.05, 1.86, -0.72 }, { -0.7, 0.98, -0.64 }, 0.14, "hair")
	s:tri("Head", { 0.72, 1.76, -0.5 }, { -0.05, 1.86, -0.72 }, { 0.7, 0.98, -0.64 }, 0.14, "hair")
	s:mirror(function(side)
		s:tri("Head", { side * 0.56, 1.3, -0.42 }, { side * 0.86, 1.3, 0.1 }, { side * 0.84, -1.2, -0.3 }, 0.14, "hair", { line = false })
		s:tri("Head", { side * 0.5, 1.2, 0.5 }, { side * 0.86, 1.2, 0 }, { side * 0.96, -1.7, 0.36 }, 0.14, "hair", { d = 2, line = false })
	end)
	local mane = s:chain("Mane", "Head", 3, { 0, 0.7, 0.86 }, { 0, -1.1, 0 }, { -8, 0, 0 })
	for i, name in mane do
		s:ball(name, { 1.5 - i * 0.26, 1.5, 0.5 }, { 0, -0.5, 0 }, "hair", { d = if i == 3 then 2 else 1 })
	end
	s:sway(mane, { stiff = 26, damp = 4.4, lift = 60, wind = 7 })
	-- a thin beard in a braid with gold rings
	local beard = s:chain("Beard", "Head", 3, { 0, 0.02, -0.7 }, { 0, -0.5, 0 }, { 8, 0, 0 })
	for i, name in beard do
		s:ball(name, { 0.4 - i * 0.06, 0.62, 0.32 - i * 0.04 }, { 0, -0.22, 0 }, "hair", { d = if i == 1 then 1 else 2 })
		s:cyl(name, 0.36 - i * 0.05, 0.1, { 0, -0.46, 0 }, "gold", { mat = "metal", d = 2 })
	end
	s:sway(beard, { stiff = 40, damp = 5, lift = 40, wind = 3 })
	s:cyl("Head", 1.68, 0.26, { 0, 1.78, 0.02 }, "silver", { mat = "metal", rot = { 4, 0, 0 } })
	s:cyl("Head", 1.76, 0.08, { 0, 1.68, 0.02 }, "gold", { mat = "metal", rot = { 4, 0, 0 }, d = 2 })
	for i = -3, 3 do
		local r = math.rad(i * 36)
		local long = 1.75 - math.abs(i) * 0.32
		local at = { math.sin(r) * 0.78, 1.84, 0.02 - math.cos(r) * 0.78 }
		s:cone("Head", 0.1, long, at, "silver", { mat = "metal", rot = { -9 * math.cos(r), 0, -9 * math.sin(r) }, d = if i % 2 == 0 then 1 else 2 })
		s:ball("Head", { 0.17, 0.17, 0.17 }, { at[1] * (1 + long * 0.2), 1.84 + long, 0.02 + (at[3] - 0.02) * (1 + long * 0.2) }, "glow", { mat = "neon", d = 2 })
	end
	s:mask("Head", { 1.3, 1.8, 0.9 }, { 0, 0.92, -0.36 }, { glow = "glow", drop = 0 })

	-- his sword is a lightning rod with a hilt
	s:bone("Rod", "HandR", { 0, -0.1, 0 })
	s:cyl("Rod", 0.24, 1.3, { 0, 0, 0 }, "wine")
	s:ball("Rod", { 0.38, 0.38, 0.38 }, { 0, -0.76, 0 }, "gold", { mat = "metal" })
	for i, w in { 1.3, 0.98, 0.66 } do
		s:cyl("Rod", w, 0.12, { 0, 0.54 + i * 0.22, 0 }, "gold", { mat = "metal", d = if i == 1 then 1 else 2 })
	end
	s:box("Rod", { 0.36, 5.6, 0.14 }, { 0, 4.0, 0 }, "silver", { mat = "metal" })
	s:cone("Rod", 0.19, 1.5, { 0, 6.76, 0 }, "silver", { mat = "metal" })
	s:box("Rod", { 0.1, 5.4, 0.2 }, { 0, 3.9, 0 }, "glow", { mat = "neon" })
	s:trail("Rod", { 0, 2, 0 }, { 0, 8.2, 0 }, "CDB8FF")

	-- the storm kite: two wings of torn silk on gold ribs, with an eye in the middle
	s:bone("Kite", "Root", { 0, 11.3, 3.7 }, { -13, 0, 0 })
	s:cyl("Kite", 1.9, 0.3, { 0, 0.3, -0.3 }, "gold", { mat = "metal", rot = { 90, 0, 0 } })
	s:ball("Kite", { 1.3, 1.3, 0.5 }, { 0, 0.3, -0.46 }, "ink")
	s:ball("Kite", { 0.4, 1.0, 0.4 }, { 0, 0.3, -0.62 }, "glow", { mat = "neon" })
	s:tri("Kite", { 0, 0, 0.16 }, { -1.5, 8.2, -0.7 }, { 1.5, 8.2, -0.7 }, 0.08, "silkDeep")
	s:mirror(function(side, L)
		local wing = "Kite" .. L
		s:bone(wing, "Kite", { 0, 0, 0 })
		for i, r in RIBS do
			local tip = rib(side, r[1], r[2])
			s:tube(wing, { { 0, 0, 0 }, rib(side, r[1], r[2] * 0.55), tip }, 0.34, 0.14, "gold", { mat = "metal" })
			s:cone(wing, 0.17, 1.0, tip, "silver", { mat = "metal", rot = { 0, 0, -side * r[1] }, d = 2 })
			local after = RIBS[i + 1]
			if after then
				-- a sheet of silk between two ribs, with one deep tear
				local mid = rib(side, (r[1] + after[1]) / 2, (r[2] + after[2]) / 2 * (0.86 - 0.05 * i))
				s:tri(wing, { 0, 0, 0 }, rib(side, r[1], r[2] * 0.96), mid, 0.1, if i % 2 == 0 then "silkDeep" else "silk")
				s:tri(wing, { 0, 0, 0 }, mid, rib(side, after[1], after[2] * 0.96), 0.1, if i % 2 == 0 then "silk" else "silkDeep")
			end
			s:socket("String" .. L .. i, wing, tip)
		end
		-- two long tails with bows
		local tail = s:chain("Tail" .. L, "Kite", 6, { side * 0.5, -0.3, 0.2 }, { 0, -1.7, 0 }, { -30, 0, side * 24 })
		for i, name in tail do
			s:box(name, { 0.2, 1.8, 0.07 }, { 0, -0.84, 0 }, "wine", { d = if i < 4 then 1 else 2 })
			if i > 1 then
				s:tri(name, { 0, -0.1, 0 }, { -0.66, 0.26, 0 }, { -0.66, -0.46, 0 }, 0.09, if i % 2 == 0 then "silk" else "wine", { d = if i % 2 == 0 then 2 else 3 })
				s:tri(name, { 0, -0.1, 0 }, { 0.66, 0.26, 0 }, { 0.66, -0.46, 0 }, 0.09, if i % 2 == 0 then "silk" else "wine", { d = if i % 2 == 0 then 2 else 3 })
			end
		end
		s:sway(tail, { stiff = 9, damp = 2.6, lift = 60, wind = 16 })
	end)

	s:socket("Hand", "Rod", { 0, 8, 0 })
	s:socket("Left", "HandL", { 0, -0.3, 0 })
	s:socket("Mouth", "Head", { 0, 0.4, -0.95 })
	s:socket("Top", "Head", { 0, 3.4, 0 })
	s:socket("Eye", "Kite", { 0, 0.3, -0.8 })

	-- ───── clips ─────
	local J = Moves.join
	local HOLD = { Rod = { -138, 0, 12 } }
	local stance = {
		Hips = { -4, -12, 0 }, Chest = { 6, 0, 0 }, Head = { 0, 12, 0 }, LegL = { 8, 0, -3 }, ShinL = { -14, 0, 0 }, FootL = { -46, 0, 0 }, LegR = { -4, 0, 4 }, ShinR = { -36, 0, 0 }, FootR = { -50, 0, 0 },
		R = { 3.2, 7.6, -1.6 }, L = { -2.7, 10.6, -2.8 },
	}
	local function pose(change: any): any
		return J(stance, change)
	end
	-- how far the wings of the kite are folded back: 0 is wide open, 80 is shut like a book
	local function wings(turn: number, lift: number?): any
		return { KiteL = { 0, turn, -(lift or 0) }, KiteR = { 0, -turn, lift or 0 } }
	end
	-- he swings under the kite in every clip that has time for it
	local function drift(amount: number): { any }
		return {
			{ "Root", "y", 0.4 * amount, 4 }, { "Hips", "rz", 3 * amount, 5.2 }, { "Chest", "rx", 1.4 * amount, 4, 0.2 }, { "Kite", "rz", 3 * amount, 5.2, 0.3 }, { "Kite", "rx", 3 * amount, 4, 0.1 },
			{ "KiteL", "ry", 9 * amount, 2.6 }, { "KiteR", "ry", -9 * amount, 2.6 },
		}
	end
	s:clip("idle", {
		length = 8, loop = true, waves = drift(1),
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 2.4, pose({}) }, { 2.58, pose({ LegR = { 72, 0, 8 }, ShinR = { -88, 0, 0 }, Hips = { 4, -12, -5 } }), "back" }, { 2.95, pose({ LegR = { 68, 0, 8 }, ShinR = { -84, 0, 0 }, Head = { -26, -6, 0 } }) }, { 3.7, pose({ LegR = { 68, 0, 8 }, ShinR = { -84, 0, 0 }, Head = { -28, -8, 0 } }) },
			{ 4.05, pose({ LegR = { 68, 0, 8 }, ShinR = { -84, 0, 0 }, Head = { -28, -8, 0 }, L = { 0.3, 9.4, -3 } }) }, { 4.5, pose({ LegR = { 0, 0, 4 }, Head = { -24, -6, 0 }, L = { 0.2, 7.4, -2 } }) }, { 5.1, pose({ Head = { 10, 12, 0 }, Chest = { 10, 0, 0 } }) }, { 5.8, pose({ Head = { 8, 12, 0 }, Chest = { 10, 0, 0 } }) }, { 6.8, pose({}) },
		}, HOLD),
		faces = { { 0, "open" }, { 4.9, "blink" }, { 5.7, "open" } }, cues = { { 2.5, "creak" } },
	})
	-- he does not walk. The kite pulls him along
	s:clip("walk", {
		length = 1.8, loop = true,
		waves = { { "Root", "y", 0.3, 1.8 }, { "Hips", "rz", 4, 3.6 }, { "KiteL", "ry", 16, 0.9 }, { "KiteR", "ry", -16, 0.9 }, { "Kite", "rx", 4, 1.8 }, { "LegL", "rx", 5, 1.8, 0.2 }, { "LegR", "rx", 6, 1.8, 0.6 } },
		keys = Moves.act(s, { { 0, pose({ Hips = { -20, 0, 0, 0, 0.2, -0.3 }, Chest = { -4, 0, 0 }, Head = { 20, 0, 0 }, LegL = { -8, 0, -3 }, ShinL = { -18, 0, 0 }, LegR = { -20, 0, 4 }, ShinR = { -26, 0, 0 }, Kite = { -14, 0, 0, 0, 0.4, -1.6 }, R = { 3.1, 7.8, 0.6 }, L = { -1.6, 10.6, -3.6 }, hold = { Rod = { -205, 0, 10 } } }) } }, HOLD),
	})

	-- Pull the Strings: three pulls, each with a different part of him, and the lane is stabbed from above each time
	local kick = { LegL = { -30, 0, -6 }, ShinL = { -30, 0, 0 }, LegR = { -46, 0, 8 }, ShinR = { -40, 0, 0 } }
	local pullL = J(pose(kick), { Hips = { -20, 30, 0, 0, -0.7, -1 }, Chest = { -10, 14, 0 }, Head = { 20, -40, 0 }, R = { 0.6, 9.2, -4.9 }, L = { -3.4, 8.2, 0.6 }, hold = { Rod = { -96, 0, 0 } } }, wings(10))
	local pullR = J(pose(kick), { Hips = { -18, -34, 0, 0, -0.7, -1 }, Chest = { -10, -14, 0 }, Head = { 20, 44, 0 }, R = { 3.6, 6.8, 0.2 }, L = { -0.7, 9, -4.6 }, hold = { Rod = { -150, 0, -34 } } }, wings(10))
	local pullBoth = J(pose(kick), { Hips = { -30, 0, 0, 0, -1.2, -1.4 }, Chest = { -16, 0, 0 }, Head = { 34, 0, 0 }, R = { 2.2, 6.2, -3.4 }, L = { -2.2, 6.2, -3.4 }, hold = { Rod = { -120, 0, 0 } } }, wings(-14))
	s:clip("attack1", {
		length = 2.95, hit = 1.1,
		keys = Moves.act(s, {
			{ 0, pose(wings(0)) }, { 0.46, J(pose({ Hips = { 8, -20, 3, 0, 0.4 }, Head = { 12, 12, 0 }, R = { 3.4, 9.4, 0.4 }, L = { -1.7, 13.6, -1.7 } }), wings(30)) }, { 0.95, J(pose({ Hips = { 14, -34, 6, 0, 0.8, 0.5 }, Chest = { 10, -10, 0 }, Head = { 10, 36, 0 }, LegL = { 40, 0, -4 }, ShinL = { -50, 0, 0 }, R = { 3.3, 10, 1.2 }, L = { -1.2, 14.1, -1.1 } }), wings(40)) },
			{ 1.1, pullL, "in" }, { 1.2, J(pullL, { Hips = { -24, 36, 0, 0, -0.9, -1.2 } }), "out" }, { 1.46, J(pose({ Hips = { 12, 30, -6, 0, 0.7, 0.4 }, Chest = { 10, 10, 0 }, Head = { 4, -30, 0 }, LegR = { 40, 0, 4 }, ShinR = { -50, 0, 0 }, R = { 1.5, 14, -0.6 }, L = { -2.8, 10, 0.6 }, hold = { Rod = { 10, 0, 0 } } }), wings(40)), "out" },
			{ 1.6, pullR, "in" }, { 1.7, J(pullR, { Hips = { -22, -40, 0, 0, -0.9, -1.2 } }), "out" }, { 1.96, J(pose({ Hips = { 16, 0, 0, 0, 1.7, 0.6 }, Chest = { 14, 0, 0 }, Head = { 10, 0, 0 }, LegL = { 76, 0, -8 }, ShinL = { -90, 0, 0 }, LegR = { 76, 0, 8 }, ShinR = { -90, 0, 0 }, R = { 1.7, 14.6, -0.8 }, L = { -1.7, 14.6, -0.8 }, hold = { Rod = { 20, 0, 0 } } }), wings(56)), "out" },
			{ 2.1, pullBoth, "in" }, { 2.2, J(pullBoth, { Hips = { -36, 0, 0, 0, -1.5, -1.7 } }), "out" }, { 2.5, J(pullBoth, { Hips = { -26, 0, 0, 0, -1, -1.2 } }) }, { 2.95, pose(wings(0)), "back" },
		}, HOLD),
		faces = { { 0, "angry" }, { 2.55, "open" } }, cues = { { 0.58, "creak" }, { 1.04, "whoosh" }, { 1.54, "whoosh" }, { 2.04, "whoosh" } },
	})

	-- Kite Lightning: the sword goes up into the storm, his other hand says where it comes down
	local tower = { Hips = { 6, 0, 0, 0, 0.7 }, Chest = { 14, 0, 0 }, Head = { 20, 0, 0 }, LegL = { 4, 0, -5 }, ShinL = { -10, 0, 0 }, LegR = { -4, 0, 5 }, ShinR = { -10, 0, 0 }, R = { 1.2, 15, -0.7 }, hold = { Rod = { 4, 0, 0 } } }
	local function point(x: number, y: number, z: number, turn: number): any
		return J(pose(tower), { L = { x, y, z }, Hips = { 6, turn, 0, 0, 0.7 }, Head = { 2, -turn * 0.4, 0 } }, wings(-16))
	end
	s:clip("attack2", {
		length = 4.4, hit = 1.1,
		keys = Moves.act(s, {
			{ 0, pose(wings(0)) }, { 0.44, J(pose({ Hips = { -18, 0, 0, 0, -0.6 }, Chest = { -14, 0, 0 }, Head = { 6, 0, 0 }, LegL = { 50, 0, -4 }, ShinL = { -70, 0, 0 }, LegR = { 40, 0, 4 }, ShinR = { -74, 0, 0 }, R = { 2, 7, -2.4 }, L = { -2, 7.6, -2.4 } }), wings(50)), "out" }, { 0.96, J(pose(tower), { L = { -3.6, 9.2, 0.8 } }, wings(-10)), "in" },
			{ 1.1, point(-3.9, 11.4, -1.4, 0), "back" }, { 1.52, point(-1.2, 11.8, -4.0, 14), "back" }, { 1.94, point(-3.8, 10.8, -2.2, -12), "back" }, { 2.36, point(-0.7, 11, -4.2, 16), "back" }, { 2.78, point(-3.9, 11.8, -1.6, -12), "back" }, { 3.2, point(-1.0, 11.4, -4.1, 14), "back" }, { 3.44, point(-1.6, 13.8, -1.6, 0) },
			{ 3.62, J(pose(kick), { Hips = { -24, 0, 0, 0, -0.6, -0.8 }, Chest = { -10, 0, 0 }, Head = { 26, 0, 0 }, R = { 1.2, 7.2, -4.2 }, L = { -2.6, 7.8, -2.6 }, hold = { Rod = { -104, 0, 0 } } }, wings(12)), "in" }, { 3.9, J(pose(kick), { Hips = { -20, 0, 0, 0, -0.5, -0.7 }, Chest = { -10, 0, 0 }, Head = { 24, 0, 0 }, R = { 1.2, 7.2, -4.1 }, L = { -2.6, 7.8, -2.6 }, hold = { Rod = { -106, 0, 0 } } }, wings(12)) }, { 4.4, pose(wings(0)), "back" },
		}, HOLD),
		faces = { { 0, "angry" }, { 4, "open" } }, cues = { { 0.77, "whoosh" }, { 3.56, "whoosh" } },
	})

	-- Royal Dive: the kite tears him up into the storm, folds itself shut, and both come down as one spear
	local knee = { Hips = { -8, 0, 0, 0, -4.55 }, Chest = { -4, 0, 0 }, Head = { 6, 0, 0 }, LegL = { 82, 0, -7 }, ShinL = { -78, 0, 0 }, FootL = { 4, 0, 0 }, LegR = { 10, 0, 8 }, ShinR = { -88, 0, 0 }, FootR = { -34, 0, 0 } }
	local function spear(high: number): any
		return J(pose({ Root = { 0, 0, 0, 0, high, 0 }, Hips = { -14, 0, 0, 0, 0.4 }, Chest = { -20, 0, 0 }, Head = { -24, 0, 0 }, LegL = { -4, 0, -2 }, ShinL = { -8, 0, 0 }, LegR = { -8, 0, 2 }, ShinR = { -14, 0, 0 }, R = { 0.5, 6.4, -2.9 }, L = { -0.4, 7, -2.9 }, hold = { Rod = { -178, 0, 0 } } }), wings(84), { Kite = { 6, 0, 0, 0, 0.4 } })
	end
	local function planted(deep: number): any
		return J(pose(knee), { Root = { 0, 0, 0 }, Hips = { -22 - 3 * deep, 0, 0, 0, -4.6 - 0.2 * deep, -0.3 }, Chest = { -20 - 4 * deep, 0, 0 }, Head = { 20, 0, 0 }, R = { 0.6, 4 - 0.3 * deep, -3.6 }, L = { -0.4, 4.6 - 0.3 * deep, -3.6 }, hold = { Rod = { -178, 0, 0 } } })
	end
	s:clip("attack3", {
		length = 3.2, hit = 1.45,
		keys = Moves.act(s, {
			{ 0, J(pose(wings(0)), { Root = { 0, 0, 0 }, Kite = { 0, 0, 0 } }) }, { 0.3, J(pose({ Root = { 0, 0, 0 }, Hips = { -24, 0, 0, 0, -1.6 }, Chest = { -14, 0, 0 }, Head = { 40, 0, 0 }, LegL = { 60, 0, -6 }, ShinL = { -86, 0, 0 }, LegR = { 50, 0, 6 }, ShinR = { -86, 0, 0 }, R = { 2.4, 9.4, -1.4 }, L = { -2.2, 9.8, -1.4 } }), wings(44), { Kite = { 6, 0, 0, 0, -1.6 } }), "out" },
			{ 0.56, J(pose({ Root = { 0, 0, 0, 0, 6, 0 }, Hips = { 4, 0, 0, 0, 0.6 }, Chest = { 12, 0, 0 }, Head = { 30, 0, 0 }, LegL = { -10, 0, -4 }, LegR = { -16, 0, 4 }, R = { 2.6, 14.2, -0.6 }, L = { -2.6, 14.4, -0.6 }, hold = { Rod = { -10, 0, 0 } } }), wings(-24), { Kite = { -8, 0, 0, 0, 0.8 } }), "in" },
			{ 0.9, J(spear(14), { Hips = { 10, 0, 0, 0, 0.4 }, Chest = { 14, 0, 0 }, Head = { -30, 0, 0 }, LegL = { 50, 0, -6 }, ShinL = { -80, 0, 0 }, LegR = { 40, 0, 6 }, ShinR = { -80, 0, 0 }, R = { 0.8, 13, -1.6 }, L = { -0.8, 13.4, -1.6 } }, wings(20)), "out" }, { 1.2, J(spear(14.6), wings(80)) },
			{ 1.45, J(planted(1), wings(84), { Kite = { -14, 0, 0, 0, 0, 1 } }), "in" }, { 1.55, J(planted(2), wings(-30), { Kite = { -8, 0, 0, 0, -1, 1.2 } }), "out" }, { 1.8, J(planted(0), wings(-10), { Kite = { -4, 0, 0, 0, -0.4, 1 } }) }, { 2.25, J(planted(0.4), wings(16), { Kite = { 0, 0, 0, 0, -0.8, 0.8 } }) },
			-- the kite opens and picks him up like a doll
			{ 2.62, J(pose(kick), { Root = { 0, 0, 0 }, Hips = { 6, 0, 5, 0, 1.5 }, Head = { -20, 0, 0 }, R = { 2.8, 12.6, -0.6 }, L = { -2.8, 13.2, -0.6 } }, wings(-20), { Kite = { -6, 0, 0, 0, 0.8 } }), "in" }, { 2.9, J(pose({ Root = { 0, 0, 0 }, Hips = { -4, -6, -3, 0, -0.4 } }), wings(12), { Kite = { 0, 0, 0 } }) }, { 3.2, J(pose(wings(0)), { Root = { 0, 0, 0 }, Kite = { 0, 0, 0 } }) },
		}, HOLD),
		faces = { { 0, "angry" }, { 2.5, "open" } }, cues = { { 0.42, "whoosh" }, { 1.18, "whoosh" }, { 1.45, "land" }, { 2.5, "whoosh" } },
	})

	-- Storm Wall: he is flung round on his own strings like a stone on a rope, and the storm hangs from his sword
	local function flung(turn: number, tip: number): any
		return J(pose({ Root = { 0, turn, 0, 0, 0.4 }, Hips = { -58, 0, tip, 0, 0.3, -2.4 }, Chest = { -8, 0, 0 }, Head = { 50, 0, 0 }, LegL = { -10, 0, -8 }, ShinL = { -20, 0, 0 }, LegR = { -22, 0, 8 }, ShinR = { -34, 0, 0 }, R = { 0.7, 8, -7 }, L = { -2.9, 10, -3.4 }, Kite = { -10, 0, -tip, 0, 0.6, -1 }, hold = { Rod = { -94, turn, 0 } } }), wings(-8))
	end
	s:clip("attack4", {
		length = 4.4, hit = 1.3,
		keys = Moves.act(s, {
			{ 0, J(pose(wings(0)), { Root = { 0, 0, 0 }, Kite = { 0, 0, 0 } }) }, { 0.4, J(pose({ Root = { 0, -50, 0, 0, 0.8 }, Hips = { 10, -20, 0 }, Head = { 0, 60, 0 }, R = { 2.8, 12.4, 0.4 }, L = { -1.8, 12.8, -2 }, Kite = { 6, 0, 0 }, hold = { Rod = { 10, 0, 0 } } }), wings(46)), "out" }, { 0.9, J(flung(-150, 0), { Hips = { -10, 0, 0, 0, 1.6 }, Head = { 6, 50, 0 }, R = { 2.4, 13.8, 0.6 }, L = { -2.4, 13.4, -0.4 }, hold = { Rod = { 24, -150, 0 } } }, wings(60)) }, { 1.17, J(flung(-164, -10), { Hips = { 6, 0, 0, 0, 2, 0.6 }, Head = { 6, 40, 0 }, R = { 2.1, 14.4, 1.4 }, L = { -2.4, 13.4, -0.4 }, hold = { Rod = { 40, -164, 0 } } }, wings(66)) },
			{ 1.3, flung(-150, 0), "in" }, { 1.85, flung(-75, 16), "lin" }, { 2.4, flung(0, 18), "lin" }, { 2.95, flung(75, 18), "lin" }, { 3.5, flung(150, 12), "lin" },
			{ 3.8, J(pose({ Root = { 0, 262, 0, 0, 0.8 }, Hips = { -20, 0, -16, 0, 0.2, -0.8 }, Head = { -10, 0, 10 }, R = { 3.6, 9, -0.6 }, L = { -3.4, 12, -0.6 }, Kite = { 0, 0, 8 } }), wings(20)), "out" }, { 4.15, J(pose({ Root = { 0, 350, 0 }, Hips = { -6, -8, 6 }, Kite = { 0, 0, -3 } }), wings(6)) }, { 4.39, J(pose(wings(0)), { Root = { 0, 360, 0 }, Kite = { 0, 0, 0 } }) }, { 4.4, J(pose(wings(0)), { Root = { 0, 0, 0 }, Kite = { 0, 0, 0 } }), "hold" },
		}, HOLD),
		faces = { { 0, "angry" }, { 3.7, "hurt" }, { 4.05, "blink" }, { 4.25, "open" } }, cues = { { 0.5, "creak" }, { 1.24, "whoosh" }, { 1.8, "whoosh" }, { 2.35, "whoosh" }, { 2.9, "whoosh" }, { 3.4, "whoosh" } },
	})

	-- Storm Wheel: he hangs in the middle like the man who turns a carousel, and every pull lets the lightning run
	local function reach(turn: number, high: number): any
		return J(pose({ Root = { 0, turn, 0, 0, 0.6 + high }, Hips = { 10, 0, 0, 0, 0.8 }, Chest = { 16, 0, 0 }, Head = { 16, 0, 0 }, LegL = { 52, 0, -8 }, ShinL = { -84, 0, 0 }, LegR = { 40, 0, 8 }, ShinR = { -84, 0, 0 }, R = { 2.6, 14.4, -0.8 }, L = { -2.6, 14.6, -0.8 }, Kite = { 0, 0, 0, 0, 1.2 }, hold = { Rod = { 8, turn, -14 } } }), wings(40))
	end
	local function haul(turn: number, low: number): any
		return J(pose({ Root = { 0, turn, 0, 0, 0.4 }, Hips = { -26, 0, 0, 0, -1.3 - low, -0.6 }, Chest = { -18, 0, 0 }, Head = { 32, 0, 0 }, LegL = { -18, 0, -14 }, ShinL = { -36, 0, 0 }, LegR = { -24, 0, 14 }, ShinR = { -42, 0, 0 }, R = { 2.6, 6.2 - low, -3 }, L = { -2.6, 6.4 - low, -3 }, Kite = { 0, 0, 0, 0, -0.8 }, hold = { Rod = { -118, turn, -10 } } }), wings(-18))
	end
	local calm = J(pose(wings(0)), { Root = { 0, 0, 0 }, Kite = { 0, 0, 0 } })
	local wheel: { any } = { { 0, calm }, { 0.45, J(calm, { Hips = { -14, 0, 0, 0, -0.9 }, Chest = { -10, 0, 0 }, Head = { 20, 0, 0 }, LegL = { 50, 0, -4 }, ShinL = { -70, 0, 0 } }, wings(56)), "out" }, { 1.05, reach(-20, 0.4), "out" }, { 1.54, reach(-34, 1) } }
	for i = 0, 4 do
		local at, turn = 1.7 + i * 0.65, i * 72
		table.insert(wheel, { at, haul(turn, 0.3), "in" })
		table.insert(wheel, { at + 0.1, haul(turn + 6, 0), "out" })
		if i < 4 then
			table.insert(wheel, { at + 0.4, reach(turn + 40, 0.6), "out" })
			table.insert(wheel, { at + 0.54, reach(turn + 48, 1) })
		end
	end
	table.insert(wheel, { 4.75, haul(300, 0) })
	table.insert(wheel, { 5.29, J(calm, { Root = { 0, 360, 0 } }), "back" })
	table.insert(wheel, { 5.3, calm, "hold" })
	s:clip("attack5", {
		length = 5.3, hit = 1.7, keys = Moves.act(s, wheel, HOLD), faces = { { 0, "angry" }, { 4.8, "blink" }, { 5, "open" } },
		cues = { { 0.6, "creak" }, { 1.64, "whoosh" }, { 2.29, "whoosh" }, { 2.94, "whoosh" }, { 3.59, "whoosh" }, { 4.24, "whoosh" } },
	})
	-- no wind under the kite: it comes down on his back like a wet coat, and he is only a man on his knees
	local function sunk(k: number): any
		return J(pose({ Root = { 0, 0, 0 }, Hips = { -10 - 2 * k, 0, 0, 0, -4.9 + 0.15 * k, 0.3 }, Chest = { -36 + 16 * k, 0, 3 - 6 * k }, Head = { -14 + 26 * k, 0, 5 - 10 * k }, LegL = { 6, 0, -11 }, ShinL = { -92, 0, 0 }, FootL = { -30, 0, 0 }, LegR = { 6, 0, 11 }, ShinR = { -92, 0, 0 }, FootR = { -30, 0, 0 }, R = { 2.4, 1.9 + 0.3 * k, -3.2 }, L = { -2.2, 1.1 + 0.3 * k, -3.6 }, hold = { Rod = { -94, -18, 0 } } }), wings(58 - 12 * k), { Kite = { -34 + 6 * k, 0, 10 - 4 * k, 0, -2.6 + 0.5 * k, 1.6 } })
	end
	s:clip("tired", {
		length = 2.5, fade = 0.06,
		keys = Moves.act(s, {
			{ 0, calm }, { 0.12, J(calm, { Hips = { 12, 0, 6, 0, 0.7 }, Chest = { 14, 0, 0 }, Head = { 20, 0, 0 }, R = { 3.6, 11, -0.6 }, L = { -3.4, 12.4, -0.6 } }, wings(-24)), "out" }, { 0.36, sunk(0), "in" }, { 0.48, sunk(0.5), "out" }, { 0.6, sunk(0.1) },
			{ 0.88, sunk(1) }, { 1.16, sunk(0) }, { 1.46, sunk(1) }, { 1.76, sunk(0) }, { 1.96, sunk(0.4) }, { 2.2, J(calm, { Hips = { 8, -6, 0, 0, 1.1 }, Head = { -10, 6, 0 }, LegL = { 30, 0, -4 }, ShinL = { -50, 0, 0 }, R = { 2.8, 12, -0.8 }, L = { -2.8, 12.8, -0.8 } }, wings(-20)), "in" }, { 2.48, calm },
		}, HOLD),
		faces = { { 0, "hurt" }, { 0.6, "blink" }, { 0.9, "hurt" }, { 2.05, "angry" }, { 2.4, "open" } }, cues = { { 0.34, "land" }, { 0.7, "creak" }, { 1.46, "creak" }, { 2.1, "whoosh" } },
	})

	-- comes down from the storm like an empty coat. Then the strings pull tight and somebody is in it
	local limp = { Chest = { -18, 0, 0 }, Head = { -44, 0, 12 }, LegL = { -4, 0, -3 }, ShinL = { -20, 0, 0 }, LegR = { 4, 0, 3 }, ShinR = { -30, 0, 0 }, R = { 2, 5.4, -0.9 }, L = { -2.2, 5.4, -0.7 }, hold = { Rod = { -170, 0, 0 } } }
	s:clip("intro", {
		length = 4.2, waves = drift(0.6),
		keys = Moves.act(s, {
			{ 0, J(pose(limp), { Root = { 0, 0, 0, 0, 13 }, Hips = { -6, 0, 6 } }, wings(40)) }, { 1.5, J(pose(limp), { Root = { 0, 0, 0 }, Hips = { -6, 0, -5 } }, wings(10)), "out" }, { 1.8, J(pose(limp), { Root = { 0, 0, 0 }, Hips = { -6, 0, 3 } }, wings(16)) },
			{ 1.94, J(pose({ Root = { 0, 0, 0, 0, 0.9 }, Hips = { 6, 0, 0 }, Chest = { 16, 0, 0 }, Head = { 16, 0, 0 }, LegL = { 44, 0, -10 }, ShinL = { -60, 0, 0 }, LegR = { 30, 0, 12 }, ShinR = { -60, 0, 0 }, R = { 4.2, 11, -0.6 }, L = { -4.2, 11, -0.6 }, hold = { Rod = { -60, 0, -50 } } }), wings(-20)), "in" }, { 2.3, J(pose({ Root = { 0, 0, 0 }, R = { 3.6, 9, -1 }, L = { -3.4, 9.6, -1.4 } }), wings(0)) },
			{ 2.7, J(pose({ Root = { 0, 0, 0 }, Hips = { -4, 6, 0 }, Head = { 10, -6, 0 }, L = { -1.5, 11.4, -4.2 } }), wings(0)) }, { 2.95, J(pose({ Root = { 0, 0, 0 }, Hips = { -8, 6, 0 }, Head = { -8, -6, 0 }, L = { -1.6, 8.6, -4.4 } }), wings(14)), "in" }, { 3.6, J(pose({ Root = { 0, 0, 0 }, Hips = { -8, 6, 0 }, Head = { -8, -6, 0 }, L = { -1.6, 8.6, -4.4 } }), wings(0)) }, { 4.2, J(pose({ Root = { 0, 0, 0 } }), wings(0)) },
		}, HOLD),
		faces = { { 0, "blink" }, { 1.92, "angry" }, { 2.6, "open" }, { 2.9, "angry" }, { 3.9, "open" } }, cues = { { 0.2, "whoosh" }, { 1.9, "clank" }, { 1.94, "shake", 0.3 }, { 2.9, "whoosh" } },
	})
	s:clip("roar", {
		length = 2.2,
		keys = Moves.act(s, {
			{ 0, pose(wings(0)) }, { 0.45, J(pose({ Hips = { -30, 0, 0, 0, -0.8 }, Chest = { -24, 0, 0 }, Head = { -20, 0, 0 }, LegL = { 96, 0, -4 }, ShinL = { -110, 0, 0 }, LegR = { 90, 0, 4 }, ShinR = { -110, 0, 0 }, R = { 1.2, 8.4, -2.4 }, L = { -1.2, 8.4, -2.4 } }), wings(64)), "out" },
			{ 0.62, J(pose({ Hips = { 10, 0, 0, 0, 1.4 }, Chest = { 22, 0, 0 }, Head = { 24, 0, 0 }, LegL = { -10, 0, -18 }, LegR = { -14, 0, 18 }, R = { 4.4, 12.6, 0 }, L = { -4.4, 12.6, 0 }, hold = { Rod = { -10, 0, -40 } } }), wings(-26)), "in" }, { 1.6, J(pose({ Hips = { 12, 0, 0, 0, 1.6 }, Chest = { 24, 0, 0 }, Head = { 28, 0, 0 }, LegL = { -12, 0, -20 }, LegR = { -16, 0, 20 }, R = { 4.5, 12.8, 0 }, L = { -4.5, 12.8, 0 }, hold = { Rod = { -10, 0, -44 } } }), wings(-20)) }, { 2.2, pose(wings(0)) },
		}, HOLD),
		faces = { { 0, "angry" }, { 2, "open" } }, cues = { { 0.58, "roar" }, { 0.62, "shake", 0.6 }, { 0.62, "flash", 0.2 } },
	})
	-- half his strings go slack: he hangs by one hand until they catch him again
	s:clip("stagger", {
		length = 1.5, fade = 0.05,
		keys = Moves.act(s, {
			{ 0, pose(wings(0)) }, { 0.1, J(pose({ Hips = { 20, 0, -8, 0, 0, 0.8 }, Chest = { 20, 0, 0 }, Head = { 26, 0, 0 }, LegL = { 50, 0, -10 }, LegR = { 40, 0, 10 }, R = { 4, 10, -0.6 }, L = { -3.6, 12, -0.6 } }), wings(-30)), "out" },
			{ 0.4, J(pose({ Hips = { -8, 0, 26, -0.8, -1.2, 0.4 }, Chest = { -8, 0, 10 }, Head = { -26, 0, -20 }, LegL = { -8, 0, -12 }, LegR = { 10, 0, -6 }, R = { 2.6, 4.8, -0.6 }, L = { -2.2, 13.8, -0.4 }, hold = { Rod = { -176, 0, 0 } } }), wings(20)) }, { 0.75, J(pose({ Hips = { -6, 0, 14, -0.4, -1.1, 0.3 }, Chest = { -6, 0, 6 }, Head = { -24, 0, -14 }, R = { 3, 4.9, -0.6 }, L = { -2.2, 13.8, -0.4 }, hold = { Rod = { -170, 0, 8 } } }), wings(12)) },
			{ 0.92, J(pose({ Hips = { 6, 0, -4, 0, 0.7 }, Head = { 14, 0, 0 }, LegL = { 40, 0, -6 }, LegR = { 30, 0, 8 }, R = { 3.8, 11, -0.6 }, L = { -3, 11.6, -1.4 } }), wings(-14)), "in" }, { 1.5, pose(wings(0)) },
		}, HOLD),
		faces = { { 0, "hurt" }, { 1, "angry" }, { 1.4, "open" } }, cues = { { 0.88, "clank" } },
	})
	-- "My strings..." One after another they let go. The kite comes down last and covers him
	local flat = { Hips = { -88, 6, 0, 0, -6.35, -1.6 }, Chest = { 4, 0, 0 }, Head = { 20, 50, 0 }, LegL = { -4, 0, -8 }, ShinL = { -10, 0, 0 }, FootL = { -30, 0, 0 }, LegR = { -2, 0, 9 }, ShinR = { -14, 0, 0 }, FootR = { -30, 0, 0 }, R = { 2.2, 0.5, -8 }, L = { -2.9, 0.4, -6.6 }, hold = { Rod = { -89, -34, 0 } } }
	s:clip("fall", {
		length = 3.4, hold = true, fade = 0.08,
		keys = Moves.act(s, {
			{ 0, J(pose(wings(0)), { Kite = { 0, 0, 0 } }) }, { 0.14, J(pose({ Hips = { 16, 0, 0, 0, 0, 0.6 }, Chest = { 20, 0, 0 }, Head = { 24, 0, 0 }, LegL = { 40, 0, -8 }, LegR = { 30, 0, 8 }, R = { 4, 10.6, -0.6 }, L = { -4, 10.6, -0.6 } }), wings(-26), { Kite = { 0, 0, 0 } }), "out" },
			{ 0.5, J(pose({ Hips = { 0, 0, 8 }, Head = { -10, -40, 0 }, R = { 2.4, 5.2, -0.8 }, L = { -3, 11.6, -1.4 }, hold = { Rod = { -172, 0, 0 } } }), wings(0), { Kite = { 0, 0, 6 } }), "in" }, { 0.86, J(pose({ Hips = { 0, 0, -4 }, Head = { -14, 36, 0 }, R = { 2.3, 5.2, -0.8 }, L = { -2.3, 5.4, -0.8 }, hold = { Rod = { -172, 0, 0 } } }), wings(0), { Kite = { 0, 0, -6 } }), "in" },
			{ 1.3, J(pose({ Hips = { 4, 0, 0, 0, -0.3 }, Head = { 36, 0, 0 }, R = { 2.3, 5, -0.8 }, L = { -2.3, 5.2, -0.8 }, hold = { Rod = { -172, 0, 0 } } }), wings(20), { Kite = { 6, 0, 0, 0, 0.6 } }) },
			{ 1.68, J(pose({ Hips = { -6, 0, 0, 0, -4.9 }, Chest = { -20, 0, 0 }, Head = { -20, 0, 0 }, LegL = { 4, 0, -9 }, ShinL = { -92, 0, 0 }, FootL = { -30, 0, 0 }, LegR = { 4, 0, 9 }, ShinR = { -92, 0, 0 }, FootR = { -30, 0, 0 }, R = { 2.4, 2, -1.6 }, L = { -2.2, 1.6, -1.6 }, hold = { Rod = { -100, -20, 0 } } }), wings(-20), { Kite = { 20, 0, 14, 2, 6, 5 } }), "in" },
			{ 2.05, J(pose({ Hips = { 2, 0, 0, 0, -4.9 }, Chest = { 0, 0, 0 }, Head = { 20, 0, 0 }, LegL = { -4, 0, -9 }, ShinL = { -90, 0, 0 }, FootL = { -30, 0, 0 }, LegR = { -4, 0, 9 }, ShinR = { -90, 0, 0 }, FootR = { -30, 0, 0 }, R = { 2.4, 2, -1.6 }, L = { -1.8, 5.6, -2.6 }, hold = { Rod = { -96, -30, 0 } } }), wings(10), { Kite = { 10, 0, -16, -3, 5, 4 } }) },
			{ 2.5, J(pose(flat), wings(-10), { Kite = { -20, 0, 14, 3, 1, 1 } }), "in" }, { 2.9, J(pose(flat), wings(6), { Kite = { -50, 0, -10, -2, -5, 2 } }) }, { 3.4, J(pose(flat), wings(-14), { Kite = { -80, 8, 4, 0, -9.4, 3 } }) },
		}, HOLD),
		faces = { { 0, "hurt" }, { 0.5, "open" }, { 1.6, "hurt" }, { 2.6, "blink" } }, cues = { { 0.46, "clank" }, { 0.82, "clank" }, { 1.66, "land" }, { 2.48, "land" }, { 2.48, "shake", 0.6 }, { 3.2, "whoosh" } },
	})
	Moves.settle(s)

	-- ───── aura: the strings, lightning along the ribs, and rain that falls upwards ─────
	s:aura(function(d, t, c)
		local p = c.power
		local lost = c.clip("fall")
		for i, L in { "L", "R" } do
			-- on his last day the right hand is let go first, then the left, then the rest
			if not lost or lost < (if L == "R" then 0.42 else 0.78) then
				d:beam(c.socket("String" .. L .. 3).Position, c.bone("Hand" .. L).Position, 0.09, PALE, 0.9)
			end
			if not lost or lost < 1.3 then
				d:beam(c.socket("String" .. L .. 2).Position, c.bone("Arm" .. L).Position, 0.07, PALE, 0.8)
				d:beam(c.socket("String" .. L .. 4).Position, c.bone("Shin" .. L).Position, 0.07, PALE, 0.8)
			end
			-- a spark runs out along a rib every now and then
			local turn = t * 1.3 + i * 0.5
			local k, x = math.floor(turn) % 4 + 1, turn % 1
			if x < 0.4 and p > 0.3 then
				local tip = c.socket("String" .. L .. k).Position
				d:zap(c.socket("Eye").Position, tip, 0.16, if k % 2 == 0 then PALE else STORM, (1 - x / 0.4) * p, math.floor(t * 18), 0.7)
			end
		end
		local floor = c.root * CFrame.new(0, 0.12, 0)
		d:disc(floor * CFrame.new(0, -0.05, 0), 3.4 + 0.2 * math.sin(t * 1.6), NIGHT, 0.45 * p, 360)
		for i = 0, if c.low then 1 else 2 do
			local x = (t * 0.28 + i / 3) % 1
			d:ring(floor, 6.6 - 5.4 * x, 0.3 * x + 0.04, STORM, 0.8 * math.sin(math.pi * x) * p)
		end
		for i = 1, if c.low then 4 else 11 do
			local x = (t * (0.35 + 0.25 * Ease.rand(i)) + Ease.rand(i * 3)) % 1
			local turn = i * 2.4 + t * 0.3
			local out = 2 + 4 * Ease.rand(i * 7)
			d:box(c.root * CFrame.new(math.cos(turn) * out, 13 * x, math.sin(turn) * out), Vector3.new(0.07, 0.9, 0.07), if i % 3 == 0 then PALE else STORM, math.sin(math.pi * x) * 0.8 * p)
		end
		d:light(c.socket("Eye").Position, STORM, 18, 0.28 * p)
	end)
end
