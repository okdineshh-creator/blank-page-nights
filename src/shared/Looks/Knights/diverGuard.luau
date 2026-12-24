--!strict
-- Diver Guard: a deep sea diver in riveted bronze, still walking where the harbour used to be. The last of the sea is inside his helmet,
-- so he still swims, slowly, everywhere. Habit: his small fish passes in front of his eyes; he knocks on the glass to say hello.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)
local Human = require(script.Parent.Parts.human)

return function(s: Kit.Builder)
	s:palette({
		canvas = "665C49", fold = "443D31", bronze = "8F6638", bronzeDeep = "5A3F24", copper = "6E4230", iron = "3A3D42", edge = "666B74", rubber = "23262E", lead = "474C55",
		water = "17414F", skin = "8FA398", shade = "35504C", hair = "2C4A3C", red = "B84A36", cork = "9A774E", wine = "6E1E28", wineDeep = "42131B", parch = "A8987A", ink = "17131C", eye = "9CD0CC", glow = "4E9DB4", lamp = "FFC469",
	})
	s.info.height = 7.4

	s:bone("Hips", "Root", { 0, 2.55, 0 })
	s:bone("Chest", "Hips", { 0, 0.7, 0 })
	s:bone("Neck", "Chest", { 0, 1.62, 0 })
	s:bone("Head", "Neck", { 0, 0.08, -0.06 })

	-- a canvas suit under plates that were made to hold back a whole sea
	s:ball("Hips", { 1.76, 1.3, 1.5 }, { 0, 0, 0 }, "fold")
	s:ball("Chest", { 1.9, 1.5, 1.6 }, { 0, 0.1, 0 }, "canvas")
	s:ball("Chest", { 2.4, 1.6, 1.8 }, { 0, 0.86, 0.02 }, "canvas")
	for i = 0, 1 do
		s:cyl("Chest", 1.86, 0.1, { 0, -0.1 + i * 0.24, 0 }, "fold", { d = 2 })
	end
	s:mirror(function(side)
		-- breastplate: two halves bolted together in the middle
		s:tri("Chest", { side * 0.03, 1.36, -0.86 }, { side * 1.06, 1.2, -0.5 }, { side * 0.92, 0.42, -0.78 }, 0.16, "bronze", { mat = "metal" })
		s:tri("Chest", { side * 0.03, 1.36, -0.86 }, { side * 0.92, 0.42, -0.78 }, { side * 0.03, 0.02, -1.0 }, 0.16, "bronze", { mat = "metal" })
		s:tri("Chest", { side * 1.06, 1.2, 0.5 }, { side * 0.03, 1.36, 0.86 }, { side * 0.03, 0.1, 0.94 }, 0.14, "bronzeDeep", { mat = "metal" })
		s:tri("Chest", { side * 1.0, 0.44, -0.6 }, { side * 0.03, 0.06, -0.98 }, { side * 0.5, -0.2, -0.84 }, 0.1, "bronzeDeep", { mat = "metal", d = 2 })
		for i = 0, 2 do
			s:ball("Chest", { 0.13, 0.13, 0.1 }, { side * 0.13, 1.12 - i * 0.36, -0.98 - i * 0.03 }, "edge", { mat = "metal", d = if i == 1 then 2 else 3 })
		end
	end)
	-- the collar the helmet is screwed on: wide, thick, with wing bolts
	s:cyl("Chest", 2.2, 0.18, { 0, 1.34, 0 }, "bronzeDeep", { mat = "metal" })
	s:cone("Chest", 1.0, 0.62, { 0, 1.42, 0 }, "bronze", { mat = "metal" })
	s:cyl("Chest", 1.5, 0.2, { 0, 1.62, 0 }, "copper", { mat = "metal" })
	for i = 0, 5 do
		local a = i * math.pi / 3 + 0.52
		s:box("Chest", { 0.1, 0.3, 0.24 }, { 0.92 * math.sin(a), 1.52, 0.92 * math.cos(a) }, "edge", { mat = "metal", rot = { 0, math.deg(a), 0 }, d = 2 })
	end
	-- a dial that says there is plenty of water
	s:cyl("Chest", 0.62, 0.18, { 0.5, 0.66, -0.98 }, "iron", { mat = "metal", rot = { 80, -14, 0 } })
	s:cyl("Chest", 0.48, 0.2, { 0.5, 0.66, -0.99 }, "parch", { rot = { 80, -14, 0 }, d = 2 })
	s:box("Chest", { 0.05, 0.24, 0.04 }, { 0.55, 0.72, -1.1 }, "wine", { rot = { 10, 14, -40 }, d = 2 })
	s:tube("Chest", { { -0.86, 1.3, -0.66 }, { -0.74, 0.56, -1.04 }, { -0.1, 0.3, -1.1 }, { 0.36, 0.42, -1.06 } }, 0.15, 0.15, "rubber", { d = 2 })

	-- belt of lead, a chain, and the flag of a ship that went down with him
	s:cyl("Hips", 1.86, 0.3, { 0, 0.4, 0 }, "rubber")
	for i = -2, 2 do
		s:box("Hips", { 0.4, 0.5, 0.24 }, { i * 0.44, 0.34, -0.92 + math.abs(i) * 0.13 }, "lead", { mat = "metal", rot = { 0, i * -20, 0 }, d = if i % 2 == 0 then 1 else 2 })
	end
	s:tri("Hips", { -0.4, 0.2, -0.92 }, { 0.4, 0.2, -0.92 }, { 0.14, -1.42, -0.9 }, 0.08, "wine")
	s:tri("Hips", { -0.4, 0.2, -0.92 }, { 0.1, 0.0, -0.93 }, { -0.3, -1.06, -0.9 }, 0.08, "wineDeep")
	s:mirror(function(side)
		s:tri("Hips", { side * 0.5, 0.24, -0.78 }, { side * 0.98, 0.24, -0.1 }, { side * 0.92, -0.66, -0.56 }, 0.12, "bronzeDeep", { mat = "metal" })
		s:tri("Hips", { side * 0.98, 0.24, -0.1 }, { side * 0.7, 0.24, 0.72 }, { side * 0.98, -0.62, 0.4 }, 0.12, "bronzeDeep", { mat = "metal" })
	end)
	local flag = s:chain("Flag", "Hips", 2, { 0, 0.3, 0.84 }, { 0, -0.9, 0 }, { -10, 0, 0 })
	s:box(flag[1], { 1.1, 0.96, 0.08 }, { 0, -0.44, 0 }, "wine")
	for i, p in { { -0.55, -0.2, -0.5, -0.84 }, { -0.22, 0.16, 0.06, -0.62 }, { 0.12, 0.55, 0.4, -1.0 } } do
		s:tri(flag[2], { p[1], 0.04, 0 }, { p[2], 0.04, 0 }, { p[3], p[4], 0 }, 0.08, if i == 2 then "wine" else "wineDeep", { d = if i == 2 then 2 else 1 })
	end
	s:sway(flag, { stiff = 46, damp = 5, lift = 40, wind = 5 })

	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 1.3, 1.02, 0 }, { 8, 0, side * 20 })
		s:ball("Arm" .. L, { 1.0, 1.0, 1.04 }, { side * 0.02, -0.02, 0 }, "canvas")
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.1, -1.05, 0 } }, 0.8, 0.74, "canvas")
		s:cyl("Arm" .. L, 0.86, 0.12, { side * 0.06, -0.62, 0 }, "fold", { d = 2 })
		-- shoulder domes, riveted, with a fin of iron
		s:ball("Arm" .. L, { 1.32, 0.84, 1.36 }, { side * 0.1, 0.26, 0 }, "bronze", { mat = "metal", rot = { 0, 0, side * -14 } })
		s:ball("Arm" .. L, { 1.24, 0.6, 1.26 }, { side * 0.2, -0.04, 0 }, "bronzeDeep", { mat = "metal", rot = { 0, 0, side * -20 } })
		s:tri("Arm" .. L, { side * 0.06, 0.62, -0.42 }, { side * 0.06, 0.62, 0.42 }, { side * 0.5, 1.08, 0.2 }, 0.12, "iron", { mat = "metal" })
		s:tri("Arm" .. L, { side * 0.4, 0.46, -0.32 }, { side * 0.4, 0.46, 0.42 }, { side * 0.94, 0.66, 0.2 }, 0.1, "iron", { mat = "metal", d = 2 })
		for i = -1, 1 do
			s:ball("Arm" .. L, { 0.13, 0.13, 0.13 }, { side * 0.62, 0.06, i * 0.42 }, "edge", { mat = "metal", d = 3 })
		end
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.1, -1.08, 0 }, { if side > 0 then 66 else 34, 0, 0 })
		s:ball("Fore" .. L, { 0.8, 0.8, 0.8 }, { 0, 0, 0 }, "fold")
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.9, 0 } }, 0.72, 0.8, "copper", { mat = "metal" })
		s:cyl("Fore" .. L, 0.96, 0.18, { 0, -0.76, 0 }, "bronze", { mat = "metal" })
		s:cyl("Fore" .. L, 0.84, 0.14, { 0, -0.3, 0 }, "bronzeDeep", { mat = "metal", d = 2 })
		s:tri("Fore" .. L, { side * 0.3, -0.1, -0.2 }, { side * 0.3, -0.66, -0.2 }, { side * 0.74, -0.16, 0.08 }, 0.12, "iron", { mat = "metal", d = 2 })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -1.12, 0 })
		s:ball("Hand" .. L, { 0.7, 0.74, 0.7 }, { 0, 0, 0 }, "rubber")
		s:ball("Hand" .. L, { 0.27, 0.52, 0.27 }, { side * -0.33, 0.02, -0.16 }, "rubber", { rot = { 20, 0, side * 34 } })
		s:box("Hand" .. L, { 0.58, 0.2, 0.2 }, { 0, -0.2, -0.3 }, "bronzeDeep", { d = 2 })

		s:bone("Leg" .. L, "Hips", { side * 0.6, -0.3, 0 })
		s:tube("Leg" .. L, { { 0, 0.1, 0 }, { side * 0.04, -1.5, 0 } }, 0.96, 0.8, "canvas")
		s:cyl("Leg" .. L, 0.96, 0.12, { side * 0.01, -0.34, 0 }, "fold", { d = 2 })
		s:tri("Leg" .. L, { side * -0.3, -0.46, -0.42 }, { side * 0.36, -0.46, -0.38 }, { side * 0.03, -0.02, -0.52 }, 0.14, "bronze", { mat = "metal" })
		s:tri("Leg" .. L, { side * -0.3, -0.46, -0.42 }, { side * 0.36, -0.46, -0.38 }, { side * 0.03, -1.26, -0.44 }, 0.14, "bronze", { mat = "metal" })
		s:cone("Leg" .. L, 0.16, 0.34, { side * 0.03, -0.46, -0.44 }, "iron", { mat = "metal", rot = { -90, 0, 0 }, d = 2 })
		-- boots of lead
		s:bone("Foot" .. L, "Leg" .. L, { side * 0.04, -1.72, 0 })
		s:cyl("Foot" .. L, 0.98, 0.56, { 0, 0.14, 0 }, "rubber")
		s:cyl("Foot" .. L, 1.08, 0.14, { 0, 0.36, 0 }, "copper", { mat = "metal", d = 2 })
		s:ball("Foot" .. L, { 1.0, 0.86, 1.5 }, { 0, -0.1, -0.28 }, "rubber")
		s:ball("Foot" .. L, { 1.06, 0.78, 0.94 }, { 0, -0.12, -0.62 }, "copper", { mat = "metal" })
		s:box("Foot" .. L, { 1.04, 0.32, 1.9 }, { 0, -0.36, -0.24 }, "lead", { mat = "metal" })
		s:wedge("Foot" .. L, { 1.04, 0.32, 0.4 }, { 0, -0.36, -1.38 }, "lead", { mat = "metal" })
		s:box("Foot" .. L, { 1.12, 0.14, 0.24 }, { 0, 0.14, -0.42 }, "bronzeDeep", { rot = { 30, 0, 0 }, d = 2 })
	end)

	-- the helmet: a round window with the last of the sea behind it, the lid thrown open like a brow
	s:ball("Head", { 1.9, 1.96, 1.96 }, { 0, 0.92, 0.02 }, "bronze", { mat = "metal" })
	s:cyl("Head", 2.0, 0.16, { 0, 0.92, 0.1 }, "bronzeDeep", { mat = "metal", rot = { 90, 0, 0 } })
	s:cyl("Head", 1.5, 0.4, { 0, 0.9, -0.8 }, "copper", { mat = "metal", rot = { 90, 0, 0 } })
	s:cyl("Head", 1.24, 0.44, { 0, 0.9, -0.82 }, "water", { rot = { 90, 0, 0 } })
	for i = 0, 7 do
		local a = i * math.pi / 4 + 0.39
		s:ball("Head", { 0.14, 0.14, 0.14 }, { 0.69 * math.sin(a), 0.9 + 0.69 * math.cos(a), -1.0 }, "edge", { mat = "metal", d = if i % 2 == 0 then 2 else 3 })
	end
	s:cyl("Head", 1.4, 0.1, { 0, 1.8, -1.12 }, "bronzeDeep", { mat = "metal", rot = { 22, 0, 0 } })
	s:cyl("Head", 1.06, 0.12, { 0, 1.8, -1.13 }, "water", { rot = { 22, 0, 0 }, d = 2 })
	s:box("Head", { 0.36, 0.2, 0.4 }, { 0, 1.66, -0.72 }, "iron", { mat = "metal", rot = { 22, 0, 0 }, d = 2 })
	s:mirror(function(side)
		s:cyl("Head", 0.74, 0.3, { side * 0.86, 0.96, 0.04 }, "copper", { mat = "metal", rot = { 0, 0, 90 } })
		s:cyl("Head", 0.54, 0.34, { side * 0.87, 0.96, 0.04 }, "water", { rot = { 0, 0, 90 }, d = 2 })
		for i = -1, 1 do
			s:box("Head", { 0.08, 0.66, 0.07 }, { side * 1.05, 0.96, 0.04 + i * 0.18 }, "iron", { mat = "metal", d = if i == 0 then 2 else 3 })
		end
	end)
	-- a dorsal fin of iron plates along the top
	for i, p in { { -0.34, 0.5, 0.42 }, { 0.12, 0.74, 0.5 }, { 0.58, 0.56, 0.44 } } do
		s:tri("Head", { 0, 1.72 - math.abs(p[1] - 0.1) * 0.5, p[1] - 0.24 }, { 0, 1.72 - math.abs(p[1] - 0.1) * 0.8, p[1] + 0.24 }, { 0, 1.84 + p[2], p[1] + p[3] }, 0.1, "iron", { mat = "metal", d = if i == 2 then 1 else 2 })
	end
	-- the man inside: pale as a drowned candle, kelp for hair and beard, all of it still floating
	s:ball("Head", { 0.94, 1.12, 0.44 }, { 0, 0.88, -0.88 }, "skin")
	s:ball("Head", { 0.52, 0.4, 0.4 }, { 0, 0.52, -0.94 }, "skin", { d = 2 })
	Human.eyes(s, "Head", { 0.2, 0.98, -1.06 }, { 0.25, 0.13 }, { skin = "skin", shade = "shade", eye = "eye", brow = "hair", tilt = 3, lit = true, on = "full" })
	s:cone("Head", 0.07, 0.34, { 0, 0.72, -1.12 }, "skin", { rot = { 12, 0, 0 }, d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.26, 0.04, 0.06 }, { 0, 0.6, -1.13 }, "ink", { face = "open|blink|happy", d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.24, 0.1, 0.06 }, { 0, 0.59, -1.13 }, "ink", { face = "angry|hurt", d = 2, shadow = false, on = "full" })
	s:mirror(function(side)
		s:tri("Head", { side * 0.08, 0.5, -1.14 }, { side * 0.34, 0.56, -1.06 }, { side * 0.2, 0.26, -1.08 }, 0.05, "hair", { d = 2, shadow = false, on = "full" })
	end)
	s:mask("Head", { 0.9, 1.06, 0.36 }, { 0, 0.88, -0.93 }, { glow = "glow", drop = 0 })
	s:bone("Hair", "Head", { 0, 1.3, -0.98 })
	for i, x in { -0.34, -0.12, 0.1, 0.32 } do
		s:tri("Hair", { x - 0.13, -0.1, 0 }, { x + 0.13, -0.1, 0 }, { x * 1.5, 0.3 - 0.06 * math.abs(i - 2.5), -0.04 }, 0.07, "hair", { shadow = false, d = if i == 2 or i == 3 then 1 else 2 })
	end
	s:ball("Head", { 1.24, 1.24, 0.5 }, { 0, 0.9, -1.0 }, "glow", { mat = "glass", a = 0.2, shadow = false, d = 2 })
	-- his fish
	s:bone("Fish", "Head", { 0.4, 0.5, -1.2 })
	s:ball("Fish", { 0.3, 0.17, 0.1 }, { 0, 0, 0 }, "red", { shadow = false })
	s:tri("Fish", { 0.12, 0, 0 }, { 0.28, 0.11, 0 }, { 0.28, -0.11, 0 }, 0.04, "red", { shadow = false, d = 2 })
	s:ball("Fish", { 0.05, 0.05, 0.05 }, { -0.09, 0.03, -0.04 }, "ink", { shadow = false, d = 3 })

	-- the hose, and the pump boat it belongs to: still afloat on a sea that is gone
	s:bone("Hose", "Head", { 0.1, 1.4, 0.86 }, { 10, 0, 0 })
	s:curve("Hose", { { 0, 0, -0.2, 0.34 }, { 0.05, 0.3, 0.4, 0.33 }, { 0.25, 1.1, 0.66, 0.31 }, { 0.5, 1.8, 0.4, 0.29 } }, 7, "rubber")
	s:bone("Boat", "Hose", { 0.62, 2.05, 0.3 }, { -8, 34, 5 })
	s:ball("Boat", { 0.96, 0.96, 2.5 }, { 0, 0, 0 }, "ink")
	s:ball("Boat", { 1.02, 0.34, 2.56 }, { 0, 0.26, 0 }, "wineDeep")
	s:ball("Boat", { 0.84, 0.28, 2.2 }, { 0, 0.36, 0 }, "cork", { d = 2 })
	s:box("Boat", { 0.5, 0.5, 0.64 }, { 0, 0.66, 0.36 }, "bronzeDeep")
	s:wedge("Boat", { 0.64, 0.2, 0.84 }, { 0, 1.0, 0.36 }, "iron")
	s:ball("Boat", { 0.2, 0.24, 0.2 }, { 0, 0.72, -0.02 }, "lamp", { mat = "neon", shadow = false })
	s:cyl("Boat", 0.07, 1.5, { 0, 1.0, -0.36 }, "cork")
	s:tube("Boat", { { 0, 1.0, -0.56 }, { 0, 2.1, 0.5 } }, 0.06, 0.05, "cork", { d = 2 })
	s:tri("Boat", { 0, 0.92, -0.62 }, { 0, 2.1, 0.5 }, { 0.12, 0.86, 0.9 }, 0.05, "parch")
	s:tri("Boat", { 0.1, 0.9, 0.5 }, { 0.12, 0.96, 0.9 }, { 0.1, 0.5, 1.1 }, 0.05, "parch", { d = 2 })
	s:tri("Boat", { 0, 0.2, -1.1 }, { 0, 0.5, -1.0 }, { 0, 0.62, -1.62 }, 0.07, "bronze", { mat = "metal", d = 2 })
	s:sway({ "Hose", "Boat" }, { stiff = 30, damp = 4, lift = 22, wind = 4 })

	-- a whaler's harpoon with a cork on the point, safety first
	s:bone("Harpoon", "HandR", { 0, 0, -0.1 }, { -73.3, 9.5, -33 })
	s:cyl("Harpoon", 0.19, 5.0, { 0, 0.5, 0 }, "iron", { mat = "metal" })
	for i, y in { -0.5, 0.0, 0.5, 2.3 } do
		s:cyl("Harpoon", if i == 4 then 0.36 else 0.27, if i == 4 then 0.5 else 0.22, { 0, y, 0 }, if i == 4 then "bronze" else "copper", { rot = { 6, 0, 6 }, d = if i == 4 then 1 else 2 })
	end
	s:cone("Harpoon", 0.24, 1.5, { 0, 2.6, 0 }, "edge", { mat = "metal" })
	s:mirror(function(side)
		s:tri("Harpoon", { side * 0.06, 3.3, 0 }, { side * 0.08, 2.86, 0 }, { side * 0.52, 2.5, 0 }, 0.1, "edge", { mat = "metal" })
	end)
	s:cone("Harpoon", 0.16, 0.6, { 0, -1.98, 0 }, "edge", { mat = "metal", rot = { 180, 0, 0 }, d = 2 })
	s:ball("Harpoon", { 0.36, 0.38, 0.36 }, { 0, 4.06, 0 }, "cork")
	s:trail("Harpoon", { 0, 2, 0 }, { 0, 4, 0 }, "glow")

	s:socket("Hand", "Harpoon", { 0, 3.6, 0 })
	s:socket("Mouth", "Head", { 0, 0.6, -1.3 })
	s:socket("Valve", "Head", { 0, 2.3, 0.3 })
	s:socket("Top", "Head", { 0, 2.7, 0 })

	-- ───── clips ─────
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
		low = 1.4, heavy = true, fall = "back",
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
			d:ball(valve + Vector3.new(wob + 0.3 * math.sin(i * 5), age * 5.4, 0.3 * math.cos(i * 4)), 0.2 + 0.34 * age * (1 + 0.3 * (i % 3)), Color3.fromHex("8CC4D6"), 0.75 * (1 - age) * p, "glass")
		end
		local floor = c.root.Position + Vector3.new(0, 0.08, 0)
		for i = 1, if c.low then 2 else 5 do
			local a = t * 0.3 + i * 1.26
			local at2 = CFrame.new(floor + Vector3.new(math.cos(a) * 2, 0, math.sin(a * 1.3) * 2))
			d:ring(at2, 0.9 + 0.4 * math.sin(t * 1.4 + i), 0.13, Color3.fromHex("4E9DB4"), (0.3 + 0.2 * math.sin(t * 2.1 + i * 1.7)) * p)
		end
		d:light(floor + Vector3.new(0, 6, -2), Color3.fromHex("2C7EA6"), 10, 0.16 * p)
	end)
end
