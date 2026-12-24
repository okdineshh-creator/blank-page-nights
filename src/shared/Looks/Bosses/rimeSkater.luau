--!strict
-- Rime the Skater: the fastest thing on the frozen lake. Hands behind his back, blades with curled tips, hair frozen by his own speed.
-- Habit: lifts one skate, runs a finger along the edge, and flicks the ice away. He is never impressed.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parent.Knights.Parts.moves)
local Human = require(script.Parent.Parent.Knights.Parts.human)
local Ease = Kit.Ease

local ICE, PALE = Color3.fromHex("8FDCFF"), Color3.fromHex("C9F1FF")

return function(s: Kit.Builder)
	s:palette({
		skin = "BFB2BC", shade = "77708A", navy = "27345A", navyDeep = "161C34", silver = "808AA2", silverDeep = "4C566E", ice = "8CC6E2", icePale = "BFE3F2", glow = "BFF0FF",
		wine = "7A2840", wineDeep = "4A1626", fur = "9FA8BC", hair = "8DB8D8", hairDeep = "3A5A92", eye = "4FBCEB", leather = "2A2632", ink = "12111A",
	})
	s.info.height, s.info.radius = 10.6, 2.6

	s:bone("Hips", "Root", { 0, 4.85, 0 })
	s:bone("Chest", "Hips", { 0, 1.1, 0 })
	s:bone("Neck", "Chest", { 0, 1.95, -0.05 })
	s:bone("Head", "Neck", { 0, 0.16, -0.12 })

	-- lean body in a dark racing coat with a sharp breastplate
	s:ball("Hips", { 1.4, 1.15, 1.1 }, { 0, 0, 0 }, "navyDeep")
	s:cyl("Hips", 1.36, 0.24, { 0, 0.42, 0 }, "leather")
	s:tri("Hips", { -0.3, 0.6, -0.66 }, { 0.3, 0.6, -0.66 }, { 0, 0.12, -0.72 }, 0.12, "silver", { mat = "metal" })
	s:ball("Chest", { 1.22, 1.3, 0.98 }, { 0, -0.1, 0 }, "navyDeep")
	s:ball("Chest", { 1.8, 1.8, 1.24 }, { 0, 0.95, 0 }, "navy")
	s:tri("Chest", { -0.78, 1.55, -0.42 }, { 0.78, 1.55, -0.42 }, { 0, -0.2, -0.62 }, 0.18, "silverDeep", { mat = "metal" })
	s:mirror(function(side)
		s:tri("Chest", { 0, 0.42, -0.74 }, { side * 0.98, 1.72, -0.36 }, { side * 0.12, 1.34, -0.68 }, 0.13, "silver", { mat = "metal" })
		for i = 0, 2 do
			s:tri("Chest", { side * 0.06, 0.18 - i * 0.26, -0.62 + i * 0.05 }, { side * 0.6, 0.42 - i * 0.24, -0.34 }, { side * 0.5, 0.2 - i * 0.24, -0.4 }, 0.07, "silver", { mat = "metal", d = if i == 1 then 3 else 2 })
		end
	end)
	s:ball("Chest", { 0.24, 0.34, 0.16 }, { 0, 0.98, -0.78 }, "glow", { mat = "neon" })
	-- fur over the shoulders, and a red scarf that never catches up with him
	s:curve("Chest", { { -1.0, 1.5, -0.3, 0.44 }, { -0.96, 1.66, 0.28, 0.56 }, { 0, 1.82, 0.6, 0.7 }, { 0.96, 1.66, 0.28, 0.56 }, { 1.0, 1.5, -0.3, 0.44 } }, 9, "fur")
	s:cyl("Neck", 0.8, 0.6, { 0, -0.02, 0 }, "navyDeep")
	s:curve("Neck", { { 0.44, 0.12, 0.2, 0.3 }, { 0.3, -0.02, -0.4, 0.34 }, { -0.34, -0.06, -0.38, 0.34 }, { -0.46, 0.1, 0.24, 0.3 }, { 0, 0.16, 0.5, 0.34 } }, 8, "wine")
	for i = 1, 2 do
		local band = s:chain("Scarf" .. i, "Neck", 6, { if i == 1 then -0.3 else 0.12, 0.08, 0.5 }, { 0, -0.86, 0 }, { -4 - i * 10, if i == 1 then -14 else 16, 0 })
		for k, name in band do
			if k < 6 then
				s:box(name, { 0.46 - i * 0.06 + k * 0.02, 0.92, 0.07 }, { 0, -0.43, 0 }, if k % 2 == 0 and i == 2 then "wineDeep" else "wine", { d = if i == 1 then 1 else 2 })
			else
				s:tri(name, { -0.26, 0, 0 }, { 0.26, 0, 0 }, { 0.2, -1.0, 0 }, 0.07, "wineDeep", { d = if i == 1 then 1 else 2 })
			end
		end
		s:sway(band, { stiff = 12, damp = 2.8, lift = 95, wind = 20 })
	end
	-- two coat tails cut like blades
	s:mirror(function(side, L)
		local tail = s:chain("Tail" .. L, "Hips", 3, { side * 0.4, 0.34, 0.48 }, { 0, -1.1, 0 }, { -20, side * 14, 0 })
		s:box(tail[1], { 0.84, 1.16, 0.1 }, { 0, -0.54, 0 }, "navy")
		s:box(tail[2], { 0.72, 1.16, 0.1 }, { side * 0.04, -0.54, 0 }, "navy")
		s:tri(tail[3], { -0.34, 0.03, 0 }, { 0.4, 0.03, 0 }, { side * 0.44, -1.7, 0 }, 0.1, "navyDeep")
		s:box(tail[1], { 0.07, 1.16, 0.13 }, { side * 0.42, -0.54, 0 }, "ice", { mat = "foil", d = 2 })
		s:box(tail[2], { 0.07, 1.16, 0.13 }, { side * 0.4, -0.54, 0 }, "ice", { mat = "foil", d = 2 })
		s:sway(tail, { stiff = 26, damp = 4, lift = 70, wind = 10 })

		s:bone("Arm" .. L, "Chest", { side * 1.04, 1.4, 0 }, { 0, 0, side * 10 })
		s:ball("Arm" .. L, { 0.74, 0.74, 0.74 }, { side * 0.04, 0, 0 }, "navyDeep")
		s:tri("Arm" .. L, { side * 0.06, 0.34, -0.4 }, { side * 0.06, 0.34, 0.44 }, { side * 1.1, 0.78, 0.24 }, 0.14, "silverDeep", { mat = "metal" })
		s:tri("Arm" .. L, { side * 0.2, 0.2, -0.42 }, { side * 0.2, 0.2, 0.42 }, { side * 0.98, 0.2, 0.14 }, 0.12, "silver", { mat = "metal" })
		s:tri("Arm" .. L, { side * 0.24, 0.02, -0.4 }, { side * 0.24, 0.02, 0.4 }, { side * 0.72, -0.56, 0.06 }, 0.12, "silverDeep", { mat = "metal" })
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.04, -1.42, 0 } }, 0.52, 0.42, "navy")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -1.42, 0 }, { 22, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -1.3, 0 } }, 0.42, 0.3, "navyDeep")
		s:cyl("Fore" .. L, 0.5, 0.8, { 0, -0.74, 0 }, "silverDeep", { mat = "metal" })
		-- fins of ice behind the elbows
		s:tri("Fore" .. L, { 0, -0.1, 0.16 }, { 0, -1.16, 0.18 }, { 0, 0.72, 0.86 }, 0.09, "ice", { mat = "ice" })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -1.44, 0 })
		s:ball("Hand" .. L, { 0.3, 0.5, 0.42 }, { 0, -0.02, 0 }, "leather")
		for i = -1, 1 do
			s:cone("Hand" .. L, 0.07, 0.4, { 0, -0.2, i * 0.12 }, "leather", { rot = { 180 - i * 10, 0, 0 }, d = 3 })
		end

		s:bone("Leg" .. L, "Hips", { side * 0.46, -0.1, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { 0, -2.1, 0 } }, 0.8, 0.54, "navyDeep")
		s:tri("Leg" .. L, { side * 0.36, -0.1, -0.3 }, { side * -0.14, -0.3, -0.42 }, { side * 0.12, -1.8, -0.36 }, 0.12, "silverDeep", { mat = "metal" })
		s:bone("Shin" .. L, "Leg" .. L, { 0, -2.1, 0 })
		s:ball("Shin" .. L, { 0.6, 0.6, 0.6 }, { 0, 0, 0 }, "navyDeep", { d = 2 })
		s:tri("Shin" .. L, { -0.26, 0.04, -0.3 }, { 0.26, 0.04, -0.3 }, { 0, 0.62, -0.42 }, 0.12, "silver", { mat = "metal" })
		s:tube("Shin" .. L, { { 0, 0, 0 }, { 0, -1.9, 0 } }, 0.5, 0.36, "leather")
		s:tri("Shin" .. L, { -0.28, 0.02, -0.28 }, { 0.28, 0.02, -0.28 }, { 0, -1.7, -0.26 }, 0.14, "silver", { mat = "metal" })
		s:bone("Foot" .. L, "Shin" .. L, { 0, -2.1, 0 })
		s:cyl("Foot" .. L, 0.52, 0.5, { 0, 0.16, 0.02 }, "silverDeep", { mat = "metal" })
		s:wedge("Foot" .. L, { 0.52, 0.44, 1.24 }, { 0, -0.02, -0.26 }, "leather")
		-- the skate: a long blade of ice that curls up in front of the toes
		s:box("Foot" .. L, { 0.1, 0.34, 2.6 }, { 0, -0.38, 0 }, "ice", { mat = "ice" })
		s:box("Foot" .. L, { 0.06, 0.07, 2.7 }, { 0, -0.52, 0 }, "glow", { mat = "neon" })
		s:curve("Foot" .. L, { { 0, -0.38, -1.2, 0.2 }, { 0, -0.36, -1.72, 0.2 }, { 0, 0.02, -2.02, 0.18 }, { 0, 0.36, -1.76, 0.15 }, { 0, 0.24, -1.44, 0.12 } }, 7, "icePale", { mat = "ice" })
		s:tri("Foot" .. L, { 0, -0.54, 1.24 }, { 0, -0.22, 1.24 }, { 0, -0.36, 2.0 }, 0.09, "ice", { mat = "ice" })
		s:trail("Foot" .. L, { 0, -0.4, -1.6 }, { 0, -0.4, 1.6 }, "8FDCFF")
	end)

	-- head: a thin cold face, hair frozen into a crescent, snow goggles with narrow slits
	Human.head(s, 1.5, { skin = "skin", shade = "shade", eye = "eye", brow = "hairDeep", jaw = 0.82, tilt = 11, open = 0.92 })
	s:ball("Head", { 1.3, 1.14, 1.3 }, { 0, 1.12, 0.18 }, "hairDeep")
	s:cone("Head", 0.44, 2.7, { 0, 1.3, 0.2 }, "hair", { rot = { 74, 0, 0 } })
	s:cone("Head", 0.34, 2.0, { 0, 1.6, -0.08 }, "icePale", { rot = { 60, 0, 0 } })
	s:mirror(function(side)
		s:cone("Head", 0.32, 1.7, { side * 0.26, 1.52, -0.34 }, "hair", { rot = { 72, side * 9, 0 } })
		s:cone("Head", 0.4, 2.5, { side * 0.36, 1.26, 0.14 }, "hair", { rot = { 80, side * 13, 0 } })
		s:cone("Head", 0.36, 2.1, { side * 0.48, 0.98, 0.16 }, "hairDeep", { rot = { 90, side * 20, 0 } })
		s:cone("Head", 0.3, 1.7, { side * 0.3, 0.66, 0.44 }, "hairDeep", { rot = { 104, side * 10, 0 }, d = 2 })
		s:tri("Head", { side * 0.5, 1.18, -0.42 }, { side * 0.64, 1.1, -0.06 }, { side * 0.6, 0.18, -0.4 }, 0.1, "hair", { line = false })
	end)
	s:bone("Visor", "Head", { 0, 0.94, 0.02 }, { 36, 0, 0 })
	s:cyl("Visor", 1.42, 0.17, { 0, 0, 0 }, "leather")
	s:box("Visor", { 0.86, 0.4, 0.16 }, { 0, 0, -0.76 }, "silverDeep")
	s:mirror(function(side)
		s:box("Visor", { 0.5, 0.36, 0.14 }, { side * 0.56, 0, -0.58 }, "silverDeep", { rot = { 0, side * -44, 0 } })
		s:box("Visor", { 0.34, 0.07, 0.04 }, { side * 0.22, 0, -0.85 }, "glow", { mat = "neon", rot = { 0, 0, side * 8 } })
		s:tri("Visor", { side * 0.72, 0.18, -0.4 }, { side * 0.72, -0.18, -0.4 }, { side * 0.86, 0.3, 0.5 }, 0.08, "ice", { mat = "ice" })
	end)
	s:socket("Mouth", "Head", { 0, 0.34, -0.86 })
	s:socket("Hand", "FootR", { 0, -0.4, -1.4 })
	s:socket("Crown", "Head", { 0, 2.2, 0.6 })

	-- ───── clips ─────
	local J = Moves.join
	local stance = {
		Hips = { -16, 0, 0, 0, -0.62, 0.3 }, Chest = { -20, 0, 0 }, Head = { 30, 0, 0 },
		LegL = { 42, 0, -5 }, ShinL = { -56, 0, 0 }, FootL = { 30, 0, 0 }, LegR = { 16, 0, 9 }, ShinR = { -40, 0, 0 }, FootR = { 40, 0, 0 },
		R = { 0.26, 5.1, 1.6 }, L = { -0.26, 5.0, 1.7 },
	}
	local function pose(change: any): any
		return J(stance, change)
	end
	local DOWN, UP = { -46, 0, 0 }, { 0, 0, 0 }
	local wipe = { Hips = { -20, 0, 6, -0.2, -0.7, 0.3 }, Chest = { -30, 12, 0 }, Head = { -2, 10, 0 }, LegR = { 74, 26, 22 }, ShinR = { -108, 0, 0 }, FootR = { 20, 0, 0 }, LegL = { 40, 0, -2 }, L = { -1.5, 4.6, -1.6 } }
	s:clip("idle", {
		length = 8, loop = true,
		waves = { { "Chest", "rx", 1.6, 3.2 }, { "Visor", "rx", 1.4, 4, 0.3 } },
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 1.1, pose({ Hips = { -18, 0, 5, 0.42, -0.72, 0.3 }, Head = { 30, 0, -5 }, LegL = { 42, 0, -13 } }) }, { 2.3, pose({ Hips = { -18, 0, -5, -0.42, -0.72, 0.3 }, Head = { 30, 0, 5 }, LegR = { 18, 0, 17 } }) },
			{ 3.2, pose(J(wipe, { R = { 0.9, 3.9, -2.6 } })) }, { 3.5, pose(J(wipe, { R = { 0.9, 3.9, -2.7 } })) }, { 4.2, pose(J(wipe, { R = { -0.4, 3.9, -1.5 } })) }, { 4.4, pose(J(wipe, { R = { -0.4, 4.0, -1.5 }, Head = { 20, 20, 0 } })) }, { 4.55, pose(J(wipe, { R = { 2.4, 5.8, -1.9 }, Head = { 24, -26, 0 } })), "out" }, { 5, pose(J(wipe, { R = { 2.4, 5.7, -1.8 }, Head = { 24, -26, 0 } })) },
			{ 5.7, pose({}) }, { 6.8, pose({ Hips = { -18, 0, 5, 0.42, -0.72, 0.3 }, Head = { 30, 16, -5 }, LegL = { 42, 0, -13 } }) },
		}),
		faces = { { 0, "open" }, { 1.4, "blink" }, { 1.52, "open" }, { 4.5, "happy" }, { 5.2, "open" }, { 7, "blink" }, { 7.12, "open" } },
		cues = { { 3.6, "skate" }, { 4.55, "glint" } },
	})
	-- long strokes: glide on one blade, push away with the other, hands never leave his back
	local push = { Hips = { -26, 14, -9, -0.5, -1.4, 0.3 }, Chest = { -30, -8, 4 }, Head = { 52, -4, 6 }, LegL = { 62, 0, -4 }, ShinL = { -86, 0, 0 }, FootL = { 50, 0, 0 }, LegR = { -14, -24, 50 }, ShinR = { -14, 0, 0 }, FootR = { 22, 0, -30 } }
	s:clip("walk", {
		length = 1.2, loop = true,
		keys = Moves.act(s, {
			{ 0, pose(push) }, { 0.28, pose(J(push, { Hips = { -26, 4, -3, 0, -1.2, 0.3 }, LegR = { 10, 0, 16 }, ShinR = { -64, 0, 0 } })) },
			{ 0.6, pose(Moves.flip(push)) }, { 0.88, pose(J(Moves.flip(push), { Hips = { -26, -4, 3, 0, -1.2, 0.3 }, LegL = { 10, 0, -16 }, ShinL = { -64, 0, 0 } })) },
		}),
		cues = { { 0.05, "skate" }, { 0.65, "skate" } },
	})
	-- Long Glide: goggles down, one deep crouch, and he is gone. Turns on the spot and comes back
	local coil = { Hips = { -40, 0, 0, 0, -2.1, 1.1 }, Chest = { -34, -24, 0 }, Head = { 66, 22, 0 }, LegL = { 104, 0, -6 }, ShinL = { -122, 0, 0 }, FootL = { 58, 0, 0 }, LegR = { 40, -10, 16 }, ShinR = { -112, 0, 0 }, FootR = { 96, 0, 0 }, L = { -0.5, 3.4, -2.6 }, R = { 2.2, 5.4, 1.6 }, Visor = DOWN }
	local fly = { Hips = { -58, 0, 0, 0, -2.0, -0.6 }, Chest = { -18, 26, 0 }, Head = { 72, -22, 0 }, LegL = { 112, 0, -4 }, ShinL = { -96, 0, 0 }, FootL = { 42, 0, 0 }, LegR = { -20, 0, 14 }, ShinR = { -14, 0, 0 }, FootR = { 40, 0, 0 }, L = { -2.6, 4.2, 0.9 }, R = { 0.6, 3.4, -4.1 }, Visor = DOWN }
	local brake = { Hips = { 0, 78, 24, 0, -1.5, 0.9 }, Chest = { -14, -20, 6 }, Head = { 16, -56, 0 }, LegL = { 30, 0, 24 }, ShinL = { -34, 0, 0 }, FootL = { 10, 0, -14 }, LegR = { 6, 0, 34 }, ShinR = { -12, 0, 0 }, FootR = { 10, 0, -14 }, L = { -2.2, 6.6, 1.6 }, R = { 1.8, 4.4, 0.2 }, Visor = DOWN }
	local function way(p: any, turn: number): any
		return pose(J(p, { Root = { 0, turn, 0 } }))
	end
	s:clip("attack1", {
		length = 3.5, hit = 0.95,
		keys = Moves.act(s, {
			{ 0, pose({ Root = { 0, 0, 0 }, Visor = UP }) }, { 0.2, pose({ Root = { 0, 0, 0 }, Head = { 14, 0, 0 }, Visor = DOWN, R = { 0.7, 8.4, -1.2 } }) }, { 0.6, way(coil, 0) }, { 0.82, way(J(coil, { Hips = { -42, 0, 0, 0, -2.3, 1.5 }, R = { 2.4, 5.6, 1.9 } }), 0) },
			{ 0.95, way(fly, 0), "in" }, { 1.16, way(J(fly, { Hips = { -60, 0, 0, 0, -2.1, -0.9 } }), 0) }, { 1.37, way(fly, 0) }, { 1.5, way(brake, 0), "out" }, { 1.7, way(brake, 20) }, { 1.96, way(coil, 180) }, { 2.04, way(J(coil, { Hips = { -42, 0, 0, 0, -2.3, 1.5 } }), 180) },
			{ 2.17, way(Moves.flip(fly), 180), "in" }, { 2.4, way(J(Moves.flip(fly), { Hips = { -60, 0, 0, 0, -2.1, -0.9 } }), 180) }, { 2.59, way(Moves.flip(fly), 180) }, { 2.72, way(brake, 180), "out" }, { 2.96, way(brake, 200) }, { 3.36, way({ Visor = DOWN }, 360) }, { 3.48, way({ Visor = UP }, 360) }, { 3.49, pose({ Root = { 0, 0, 0 } }), "hold" },
		}),
		faces = { { 0, "angry" }, { 1.5, "happy" }, { 1.8, "angry" }, { 2.8, "happy" }, { 3.3, "open" } },
		cues = { { 0.18, "clank" }, { 0.95, "skate" }, { 1.42, "snow" }, { 2.17, "skate" }, { 2.64, "snow" } },
	})
	-- Snow Spray: a hop, both blades sideways, and everything on the lake comes at you
	local hop = { Root = { 0, 0, 0, 0, 1.7, 0.6 }, Hips = { 6, 84, -20, 0, -0.5 }, Chest = { -10, -30, -6 }, Head = { 10, -60, 0 }, LegL = { 70, 0, -20 }, ShinL = { -100, 0, 0 }, FootL = { 20, 0, 0 }, LegR = { 60, 0, -26 }, ShinR = { -96, 0, 0 }, FootR = { 20, 0, 0 }, L = { -1.9, 8.6, 0.9 }, R = { 2.0, 8.8, 0.6 }, Visor = DOWN }
	local cut = { Root = { 0, 0, 0, 0, 0, -0.6 }, Hips = { 0, 86, 46, 0, -2.5, 1.4 }, Chest = { -8, -16, 14 }, Head = { 8, -72, -20 }, LegL = { 34, 0, 26 }, ShinL = { -30, 0, 0 }, FootL = { 4, 0, -40 }, LegR = { 4, 0, 34 }, ShinR = { -8, 0, 0 }, FootR = { 4, 0, -44 }, L = { -0.7, 0.4, 4.2 }, R = { 1.9, 7.2, 0.6 }, Visor = DOWN }
	s:clip("attack2", {
		length = 2.2, hit = 0.9,
		keys = Moves.act(s, {
			{ 0, pose({ Visor = UP }) }, { 0.16, pose({ Visor = DOWN }) }, { 0.42, pose({ Hips = { -30, 30, 0, 0, -1.9, 1 }, LegL = { 86, 0, -6 }, ShinL = { -110, 0, 0 }, FootL = { 50, 0, 0 }, LegR = { 60, 0, 10 }, ShinR = { -110, 0, 0 }, FootR = { 76, 0, 0 }, L = { -2.2, 5, 1 }, R = { 2.2, 5, 1 }, Visor = DOWN }) },
			{ 0.68, pose(hop), "out" }, { 0.77, pose(J(hop, { Root = { 0, 0, 0, 0, 1.8, 0.6 } })) }, { 0.9, pose(cut), "in" }, { 1, pose(J(cut, { Hips = { 0, 86, 52, 0, -2.7, 1.5 } })), "out" }, { 1.42, pose(cut) }, { 1.8, pose({ Visor = DOWN }) }, { 2.1, pose({ Visor = UP }) },
		}),
		faces = { { 0, "angry" }, { 1.1, "happy" }, { 1.9, "open" } }, cues = { { 0.14, "clank" }, { 0.6, "whoosh" }, { 0.9, "snow" } },
	})
	-- Spin Jump: three jumps, each higher than the one before. The last landing nails both blades into the ice
	local crouch = { Hips = { -30, 0, 0, 0, -2.2, 0.6 }, Chest = { -26, 0, 0 }, Head = { 40, 0, 0 }, LegL = { 98, 0, -14 }, ShinL = { -124, 0, 0 }, FootL = { 56, 0, 0 }, LegR = { 92, 0, 14 }, ShinR = { -124, 0, 0 }, FootR = { 62, 0, 0 }, L = { -2.6, 3.6, 0.7 }, R = { 2.6, 3.6, 0.7 }, Visor = DOWN }
	local tight = { Hips = { 0, 0, 0 }, Chest = { 4, 0, 0 }, Head = { 0, 0, 0 }, LegL = { 4, 0, 5 }, ShinL = { -8, 0, 0 }, FootL = { -34, 0, 0 }, LegR = { 0, 0, -5 }, ShinR = { -4, 0, 0 }, FootR = { -34, 0, 0 }, L = { 0.5, 6.9, -1.0 }, R = { -0.5, 7.2, -1.0 }, Visor = DOWN }
	local land = { Hips = { -30, 0, 0, 0, -1.9, 0 }, Chest = { -14, 0, 0 }, Head = { 36, 0, 0 }, LegL = { 92, 0, -8 }, ShinL = { -100, 0, 0 }, FootL = { 38, 0, 0 }, LegR = { -34, 0, 10 }, ShinR = { -10, 0, 0 }, FootR = { 20, 0, 0 }, L = { -3.1, 5.6, -0.6 }, R = { 3.1, 5.6, -0.6 }, Visor = DOWN }
	local nail = { Hips = { -34, 0, 0, 0, -2.7, 0.4 }, Chest = { -20, 0, 0 }, Head = { 50, 0, 0 }, LegL = { 112, 0, -24 }, ShinL = { -128, 0, 0 }, FootL = { 50, 0, 0 }, LegR = { 30, 0, 26 }, ShinR = { -110, 0, 0 }, FootR = { 60, 0, 0 }, L = { -2.9, 7.2, 1.3 }, R = { 0.5, 0.5, -2.6 }, Visor = DOWN }
	local function turned(p: any, turns: number, y: number): any
		return pose(J(p, { Root = { 0, -360 * turns, 0, 0, y, 0 } }))
	end
	s:clip("attack3", {
		length = 3.5, hit = 1,
		keys = Moves.act(s, {
			{ 0, pose({ Root = { 0, 0, 0 }, Visor = UP }) }, { 0.16, pose({ Root = { 0, 0, 0 }, Visor = DOWN }) }, { 0.46, turned(crouch, -0.12, 0) }, { 0.56, turned(tight, 0.2, 1), "in" }, { 0.76, turned(tight, 1.3, 3.8), "out" }, { 0.9, turned(tight, 2.5, 2.6), "lin" },
			{ 1, turned(land, 3, 0), "lin" }, { 1.1, turned(crouch, 3.05, 0), "out" }, { 1.18, turned(tight, 3.3, 1), "in" }, { 1.36, turned(tight, 4.4, 4.8), "out" }, { 1.5, turned(tight, 5.5, 3.2), "lin" },
			{ 1.6, turned(Moves.flip(land), 6, 0), "lin" }, { 1.7, turned(crouch, 6.05, 0), "out" }, { 1.78, turned(tight, 6.3, 1.2), "in" }, { 1.98, turned(tight, 8, 7), "out" }, { 2.1, turned(tight, 9.4, 4.6), "lin" },
			{ 2.2, turned(nail, 10, 0), "lin" }, { 2.3, turned(J(nail, { Hips = { -38, 0, 0, 0, -2.9, 0.4 } }), 10, 0), "out" }, { 2.8, turned(nail, 10, 0) }, { 3.2, turned({ Visor = DOWN }, 10, 0) }, { 3.48, turned({ Visor = UP }, 10, 0) }, { 3.49, pose({ Root = { 0, 0, 0 } }), "hold" },
		}),
		faces = { { 0, "angry" }, { 2.6, "happy" }, { 3.2, "open" } },
		cues = { { 0.14, "clank" }, { 0.54, "whoosh" }, { 1, "skate" }, { 1.16, "whoosh" }, { 1.6, "skate" }, { 1.76, "whoosh" }, { 2.2, "land" } },
	})
	-- comes in on one long curve, stops sideways in a cloud of snow, and puts his hands back where they belong
	s:clip("intro", {
		length = 3, fade = 0,
		keys = Moves.act(s, {
			{ 0, pose(J(push, { Root = { 0, 66, 0, 19, 0, 9 } })) }, { 0.45, pose(J(Moves.flip(push), { Root = { 0, 84, 14, 6, 0, -4 } })), "lin" }, { 0.85, pose(J(push, { Root = { 0, 128, 20, -5, 0, -3 } })), "lin" }, { 1.2, pose(J(Moves.flip(push), { Root = { 0, 214, 20, -6, 0, 5 } })), "lin" }, { 1.5, pose(J(push, { Root = { 0, 290, 14, 0, 0, 6 } })), "lin" },
			{ 1.74, pose(J(brake, { Root = { 0, 360, 0, 0, 0, 0 } })), "out" }, { 2.1, pose(J(brake, { Root = { 0, 360, 0, 0, 0, 0 }, Visor = UP })) }, { 2.6, pose({ Root = { 0, 360, 0 }, Head = { 20, 0, 12 } }) }, { 2.98, pose({ Root = { 0, 360, 0 } }) }, { 2.99, pose({ Root = { 0, 0, 0 } }), "hold" },
		}),
		faces = { { 0, "open" }, { 2.2, "happy" }, { 2.8, "open" } }, cues = { { 0.02, "skate" }, { 0.85, "skate" }, { 1.62, "snow" } },
	})
	-- second half: spins on one spot until the ice sings, stops dead, and points
	local point = { Hips = { -14, 30, 0, 0, -0.9, 0 }, Chest = { -8, 16, 0 }, Head = { 20, -40, 0 }, LegL = { 40, 0, -14 }, ShinL = { -50, 0, 0 }, FootL = { 24, 0, 0 }, LegR = { -10, 0, 18 }, ShinR = { -20, 0, 0 }, FootR = { 36, 0, 0 }, R = { 1.2, 7.0, -3.3 }, L = { -0.5, 4.9, 1.5 }, Visor = DOWN }
	s:clip("roar", {
		length = 2.5,
		keys = Moves.act(s, {
			{ 0, pose({ Root = { 0, 0, 0 } }) }, { 0.3, turned(J(crouch, { Hips = { -14, 0, 0, 0, -1.3, 0 } }), -0.1, 0) }, { 0.6, turned(J(land, { Hips = { -10, 0, 0, 0, -0.7, 0 } }), 0.8, 0), "in" }, { 1.3, turned(J(tight, { L = { -0.3, 10.4, 0 }, R = { 0.3, 10.6, 0 }, FootL = { 0, 0, 0 }, FootR = { 0, 0, 0 } }), 6, 0), "lin" }, { 1.5, turned(point, 7, 0), "out" },
			{ 2.1, turned(point, 7, 0) }, { 2.48, turned({}, 7, 0) }, { 2.49, pose({ Root = { 0, 0, 0 } }), "hold" },
		}),
		faces = { { 0, "angry" }, { 2.3, "open" } }, cues = { { 0.4, "skate" }, { 0.9, "gust" }, { 1.5, "snow" }, { 1.52, "clank" } },
	})
	-- one skate slides away, both arms go round, and he pretends that nothing happened
	s:clip("stagger", {
		length = 1.4,
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 0.12, pose({ Hips = { 20, 0, -12, 0.3, -1, 0.6 }, Chest = { 18, 0, 0 }, Head = { -20, 0, 10 }, LegL = { 70, 0, -8 }, ShinL = { -10, 0, 0 }, FootL = { 20, 0, 0 }, LegR = { -20, 0, 14 }, ShinR = { -50, 0, 0 }, L = { -2.9, 8.2, 0.5 }, R = { 2.4, 5, 2 } }), "out" },
			{ 0.4, pose({ Hips = { -30, 0, 14, -0.4, -1.4, 0 }, Chest = { -20, 0, 0 }, Head = { 30, 0, -8 }, LegL = { 20, 0, -14 }, LegR = { 74, 0, 12 }, ShinR = { -40, 0, 0 }, FootR = { 10, 0, 0 }, L = { -2.6, 5, -2 }, R = { 2.8, 8.2, 0.4 } }) }, { 0.66, pose({ Hips = { 6, 0, -6, 0.2, -0.9, 0.3 }, Chest = { 6, 0, 0 }, L = { -2.8, 7.4, 0.8 }, R = { 2.7, 5.6, 1 } }) }, { 1.05, pose({ Head = { 24, 34, 0 } }) }, { 1.4, pose({}) },
		}),
		faces = { { 0, "hurt" }, { 0.7, "open" } }, cues = { { 0.05, "skate" }, { 0.36, "skate" } },
	})
	-- both skates go up, he comes down flat on his back and slides away, still turning
	local flat = { Hips = { 86, 0, 0, 0, -4.2, 0.4 }, Chest = { 4, 0, 0 }, Head = { -8, 0, 0 }, L = { -3.2, 0.5, 2.6 }, R = { 3.0, 0.5, 3.4 }, LegL = { -2, 0, -12 }, ShinL = { -6, 0, 0 }, FootL = { -20, 0, 0 }, LegR = { 60, 0, 10 }, ShinR = { -70, 0, 0 }, FootR = { -10, 0, 0 } }
	s:clip("fall", {
		length = 2.6, hold = true,
		keys = Moves.act(s, {
			{ 0, pose({ Root = { 0, 0, 0 } }) }, { 0.16, pose({ Root = { 0, 0, 0 }, Hips = { 24, 0, 0, 0, -0.8, 0.2 }, Chest = { 16, 0, 0 }, Head = { -10, 0, 0 }, LegL = { 60, 0, -8 }, ShinL = { -4, 0, 0 }, LegR = { 34, 0, 8 }, ShinR = { -20, 0, 0 }, L = { -3, 8.4, 0 }, R = { 3, 8.4, 0 } }), "out" },
			{ 0.44, pose(J(flat, { Root = { 0, -12, 0, 0, 2.6, 0.8 }, LegL = { 40, 0, -10 }, LegR = { 60, 0, 14 }, ShinR = { -20, 0, 0 }, L = { -2.6, 6.4, 2 }, R = { 2.6, 6.4, 2 } })), "out" }, { 0.72, pose(J(flat, { Root = { 0, -30, 0, 0, 0, 2 }, LegL = { 30, 0, -12 }, LegR = { 70, 0, 14 } })), "in" }, { 0.86, pose(J(flat, { Root = { 0, -48, 0, 0, 0.5, 3 }, LegL = { 14, 0, -12 } })), "out" }, { 1, pose(J(flat, { Root = { 0, -66, 0, 0, 0, 4 } })), "in" },
			{ 1.7, pose(J(flat, { Root = { 0, -130, 0, 0, 0, 6.4 } })), "out" }, { 1.95, pose(J(flat, { Root = { 0, -134, 0, 0, 0, 6.5 } })) }, { 2.2, pose(J(flat, { Root = { 0, -136, 0, 0, 0, 6.5 }, LegR = { 0, 0, 14 }, ShinR = { -4, 0, 0 }, FootR = { -20, 0, 0 }, Head = { 0, 40, 0 } })), "in" }, { 2.6, pose(J(flat, { Root = { 0, -136, 0, 0, 0, 6.5 }, LegR = { 0, 0, 14 }, ShinR = { -4, 0, 0 }, FootR = { -20, 0, 0 }, Head = { 0, 40, 0 } })) },
		}),
		faces = { { 0, "hurt" }, { 1.2, "blink" }, { 1.5, "open" }, { 2.2, "blink" } }, cues = { { 0.02, "skate" }, { 0.72, "land" }, { 1, "thud" }, { 2.2, "clank" } },
	})
	Moves.settle(s)

	-- ───── aura: two bright cuts follow his blades over the floor, and the air round him is full of frost ─────
	s:aura(function(d, t, c)
		local p = c.power
		c.cuts = c.cuts or { {}, {} }
		for i, name in { "FootL", "FootR" } do
			local at = (c.bone(name) * CFrame.new(0, -0.5, 0)).Position
			local cuts = c.cuts[i]
			if at.Y - c.root.Position.Y < 0.9 then
				table.insert(cuts, 1, Vector3.new(at.X, c.root.Position.Y + 0.09, at.Z))
			end
			if #cuts > (if c.low then 5 else 12) or (at.Y - c.root.Position.Y >= 0.9 and #cuts > 0) then
				table.remove(cuts)
			end
			for k = 1, #cuts - 1 do
				if (cuts[k] - cuts[k + 1]).Magnitude > 0.05 then
					d:beam(cuts[k], cuts[k + 1], 0.16, if i == 1 then PALE else ICE, (1 - k / 12) * p)
				end
			end
		end
		-- arcs that somebody has just skated round him
		for i = 1, if c.low then 1 else 3 do
			local x = (t * 0.45 + i / 3) % 1
			d:ring(c.root * CFrame.new(0, 0.08, 0) * CFrame.Angles(0, i * 2.1 + t * (if i % 2 == 0 then 1.6 else -1.3), 0), 2 + i * 0.42, 0.1, if i == 2 then PALE else ICE, 0.8 * math.sin(math.pi * x) * p, 60 + 150 * x)
		end
		for i = 1, if c.low then 3 else 8 do
			local x = (t * (0.35 + 0.2 * Ease.rand(i)) + Ease.rand(i * 3)) % 1
			local turn = i * 2.4 + t * 0.8
			local out = 1.6 + 1.5 * x
			local size = 0.2 * math.sin(math.pi * x)
			d:box(c.root * CFrame.new(math.cos(turn) * out, 0.6 + 7.5 * Ease.rand(i * 5) + x, math.sin(turn) * out) * CFrame.Angles(t * 2 + i, t, 0), Vector3.new(size, size, 0.04), PALE, 0.85 * p)
		end
		d:light((c.root * CFrame.new(0, 1.2, 0)).Position, ICE, 12, 0.22 * p)
	end)
end
