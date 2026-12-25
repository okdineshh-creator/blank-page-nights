--!strict
-- Puff Cullet: a glass-blower who holds his breath for a living. He wears a furnace bellows for a hump, and his cheeks are glass with the fire still in them.
-- Two glass lungs wait inside the bellows. They swell out beside his neck when he breathes in.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parent.Knights.Parts.moves)
local Human = require(script.Parent.Parent.Knights.Parts.human)

local GLASS, PALE = Color3.fromHex("9A4038"), Color3.fromHex("F0C9B4")
local FLAME, HOT, STEAM = Color3.fromHex("F0641E"), Color3.fromHex("FFC46A"), Color3.fromHex("B9AEB0")

return function(s: Kit.Builder)
	s:palette({
		skin = "B98A74", shade = "4E302A", linen = "7E7062", linenDeep = "4B423C", leather = "4A2D22", leatherDeep = "2A1A18", wine = "6E1E28", wineDeep = "42131B", iron = "3E4147", ironDeep = "25272C", ironEdge = "6C717B",
		brass = "8F6638", hair = "9A3A1C", hairDeep = "6A2418", glass = "9A4A46", hot = "E2501C", glow = "FFB04A", eye = "8FB6BC", ink = "17131C",
	})
	s.info.height, s.info.radius = 11.6, 2.6

	s:bone("Hips", "Root", { 0, 4.75, 0 })
	s:bone("Chest", "Hips", { 0, 0.9, 0 })

	-- a gaunt body in scorched linen and leather
	s:ball("Hips", { 1.9, 1.4, 1.5 }, { 0, 0, 0 }, "leatherDeep")
	s:ball("Chest", { 1.76, 1.9, 1.36 }, { 0, 0.1, 0 }, "linenDeep")
	s:ball("Chest", { 2.8, 2.2, 1.7 }, { 0, 1.3, 0 }, "linen")
	s:cyl("Hips", 1.98, 0.36, { 0, 0.6, 0 }, "ironDeep", { mat = "metal" })
	s:box("Hips", { 0.6, 0.5, 0.2 }, { 0, 0.6, -0.98 }, "brass", { mat = "metal" })
	s:tri("Chest", { -0.98, 2.0, -0.72 }, { 0.98, 2.0, -0.72 }, { 0, -0.5, -0.86 }, 0.2, "leather")
	s:tri("Chest", { -0.5, 2.16, -0.78 }, { 0.5, 2.16, -0.78 }, { 0, 0.9, -0.96 }, 0.14, "linen", { d = 2 })
	s:mirror(function(side)
		s:box("Chest", { 0.3, 2.5, 0.14 }, { side * 0.9, 1.16, -0.82 }, "leatherDeep", { rot = { 6, side * -14, side * -10 } })
		s:box("Chest", { 0.42, 0.36, 0.12 }, { side * 0.86, 0.86, -0.94 }, "brass", { mat = "metal", rot = { 6, side * -14, side * -10 }, d = 2 })
		s:tri("Hips", { side * 0.5, 0.6, -0.8 }, { side * 1.06, 0.6, 0.3 }, { side * 1.2, -2.9, -0.5 }, 0.14, "leather")
		s:tri("Hips", { side * 1.02, 0.6, 0.2 }, { side * 0.3, 0.6, 0.94 }, { side * 1.0, -3.4, 0.94 }, 0.14, "leatherDeep")
		s:tri("Hips", { side * 0.04, 0.6, 0.9 }, { side * 0.6, 0.6, 0.84 }, { side * 0.24, -3.0, 1.16 }, 0.12, "wineDeep", { d = 2 })
	end)
	-- the apron, burnt to points
	s:bone("Apron", "Hips", { 0, 0.5, -0.86 })
	s:tri("Apron", { -0.78, 0, 0 }, { 0.5, 0, 0 }, { -0.36, -3.3, -0.1 }, 0.14, "leather")
	s:tri("Apron", { -0.1, 0, -0.06 }, { 0.8, 0, -0.04 }, { 0.44, -2.7, -0.14 }, 0.14, "leatherDeep")
	s:box("Apron", { 0.1, 1.5, 0.1 }, { 0.46, -0.6, -0.18 }, "ironEdge", { mat = "metal", rot = { 0, 0, 8 }, d = 2 })
	s:box("Apron", { 0.1, 1.5, 0.1 }, { 0.68, -0.6, -0.18 }, "ironEdge", { mat = "metal", rot = { 0, 0, -6 }, d = 2 })
	s:sway({ "Apron" }, { stiff = 80, damp = 6, lift = 40, wind = 3 })

	-- the bellows on his back: folds of leather between two iron plates
	for i = 0, 7 do
		s:cyl("Chest", if i % 2 == 0 then 3.0 else 2.56, 0.42, { 0, 1.1 + i * 0.38, 1.16 + i * 0.1 }, if i % 2 == 0 then "leather" else "leatherDeep", { rot = { 15, 0, 0 } })
	end
	s:cyl("Chest", 3.14, 0.2, { 0, 0.82, 1.1 }, "iron", { mat = "metal", rot = { 15, 0, 0 } })
	s:cyl("Chest", 3.14, 0.22, { 0, 4.08, 1.96 }, "iron", { mat = "metal", rot = { 15, 0, 0 } })
	s:cone("Chest", 1.3, 0.8, { 0, 4.14, 1.98 }, "ironDeep", { mat = "metal", rot = { 15, 0, 0 } })
	s:cyl("Chest", 0.6, 0.5, { 0, 4.86, 2.16 }, "brass", { mat = "metal", rot = { 15, 0, 0 }, d = 2 })
	for i = -2, 2 do
		local a = math.rad(i * 42)
		s:box("Chest", { 0.2, 3.4, 0.16 }, { math.sin(a) * 1.52, 2.45, 1.53 + math.cos(a) * 1.52 }, "ironEdge", { mat = "metal", rot = { 15 * math.cos(a), i * 42, 15 * math.sin(a) }, d = if i % 2 == 0 then 1 else 2 })
	end

	s:mirror(function(side, L)
		-- the big breath, folded away until he takes it
		s:bone("Puff" .. L, "Chest", { side * 0.15, 2.8, 1.5 })
		s:ball("Puff" .. L, { 2.1, 2.1, 2.1 }, { 0, 0, 0 }, "glass", { mat = "glass", a = 0.55 })
		s:ball("Puff" .. L, { 1.0, 0.96, 1.0 }, { 0, -0.36, 0 }, "hot", { mat = "neon" })
		s:cone("Puff" .. L, 0.47, 1.16, { 0, -0.24, 0 }, "hot", { mat = "neon" })
		s:ball("Puff" .. L, { 0.5, 0.62, 0.5 }, { side * 0.1, -0.44, -0.3 }, "glow", { mat = "neon", d = 2, shadow = false })

		s:bone("Leg" .. L, "Hips", { side * 0.56, -0.25, 0 })
		s:tube("Leg" .. L, { { 0, 0.1, 0 }, { side * 0.04, -2.1, -0.06 } }, 0.96, 0.72, "leatherDeep")
		s:tube("Leg" .. L, { { side * 0.04, -2.0, -0.06 }, { side * 0.06, -3.8, 0.04 } }, 0.76, 0.6, "linenDeep")
		s:tri("Leg" .. L, { side * 0.04 - 0.4, -1.5, -0.42 }, { side * 0.04 + 0.4, -1.5, -0.42 }, { side * 0.04, -2.8, -0.42 }, 0.16, "iron", { mat = "metal" })
		for i = 0, 2 do
			s:cyl("Leg" .. L, 0.78 - i * 0.05, 0.12, { side * 0.05, -2.6 - i * 0.42, 0 }, "leather", { rot = { 0, 0, 10 - i * 9 }, d = 2 })
		end
		s:bone("Foot" .. L, "Leg" .. L, { side * 0.06, -4.05, 0 })
		s:ball("Foot" .. L, { 0.82, 0.86, 0.96 }, { 0, 0, 0 }, "leather")
		s:wedge("Foot" .. L, { 0.8, 0.6, 1.2 }, { 0, -0.14, -0.62 }, "leather")
		s:ball("Foot" .. L, { 0.8, 0.5, 0.8 }, { 0, -0.2, -0.92 }, "iron", { mat = "metal", d = 2 })
		s:box("Foot" .. L, { 0.84, 0.14, 1.7 }, { 0, -0.38, -0.36 }, "ink", { d = 2 })

		-- long arms, sleeves burnt off at the elbow, gauntlets that have held hot iron all their life
		s:bone("Arm" .. L, "Chest", { side * 1.58, 1.92, 0 }, if side > 0 then { 3.9, -1.7, 53.6 } else { 8, 0, -22 })
		s:ball("Arm" .. L, { 1.2, 1.06, 1.26 }, { 0, 0.02, 0 }, "ironDeep", { mat = "metal" })
		for i = 0, if side > 0 then 2 else 1 do
			s:tri("Arm" .. L, { side * -0.1, 0.5 - i * 0.34, -0.62 }, { side * -0.1, 0.5 - i * 0.34, 0.62 }, { side * (1.14 - i * 0.12), 0.46 - i * 0.44, 0 }, 0.16, if i == 1 then "iron" else "ironEdge", { mat = "metal" })
		end
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.06, -1.8, 0 } }, 0.78, 0.6, "linen")
		s:tri("Arm" .. L, { side * 0.3, -1.1, -0.3 }, { side * 0.3, -1.1, 0.3 }, { side * 0.5, -2.1, 0.1 }, 0.1, "linenDeep", { d = 2 })
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.06, -1.82, 0 }, if side > 0 then { 78.2, -7.1, -16.9 } else { 40, 0, 10 })
		s:tube("Fore" .. L, { { 0, 0.04, 0 }, { 0, -1.3, 0 } }, 0.6, 0.52, "skin")
		s:cone("Fore" .. L, 0.56, 1.3, { 0, -1.6, 0 }, "leather")
		s:tri("Fore" .. L, { side * 0.16, -0.6, -0.34 }, { side * 0.16, -0.6, 0.34 }, { side * 0.66, 0.1, 0 }, 0.12, "iron", { mat = "metal" })
		s:cyl("Fore" .. L, 0.98, 0.14, { 0, -1.44, 0 }, "ironEdge", { mat = "metal", d = 2 })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -1.92, 0 })
		s:ball("Hand" .. L, { 0.72, 0.84, 0.72 }, { 0, 0, 0 }, "leatherDeep")
		s:ball("Hand" .. L, { 0.28, 0.6, 0.3 }, { side * -0.34, 0.06, -0.14 }, "leatherDeep", { rot = { 10, 0, side * 30 } })
		s:box("Hand" .. L, { 0.56, 0.14, 0.18 }, { 0, -0.22, -0.3 }, "ironEdge", { mat = "metal", d = 2 })
	end)

	-- a scarf that has been singed more than once
	s:bone("Neck", "Chest", { 0, 2.24, -0.16 })
	s:cyl("Neck", 0.7, 0.9, { 0, 0, 0 }, "shade")
	s:cyl("Neck", 1.34, 0.4, { 0, -0.12, 0.02 }, "wine")
	s:cyl("Neck", 1.5, 0.24, { 0, -0.3, 0.02 }, "wineDeep", { rot = { 6, 0, -5 } })
	s:tri("Neck", { -0.62, -0.2, -0.62 }, { -0.06, -0.2, -0.76 }, { -0.5, -2.3, -0.96 }, 0.12, "wine")

	-- head: hollow eyes above an iron muzzle, hair like a blown flame, a boiler valve for a crown
	s:bone("Head", "Neck", { 0, 0.14, -0.12 })
	Human.head(s, 1.55, { skin = "skin", shade = "shade", eye = "eye", brow = "shade", jaw = 0.94, tilt = 8, open = 1.0, on = "full" })
	s:mirror(function(side, L)
		s:bone("Brow" .. L, "Head", { side * 0.32, 1.02, -0.72 }, { 0, side * -18, side * -10 })
		s:tri("Brow" .. L, { side * -0.25, -0.13, -0.02 }, { side * -0.24, 0.03, -0.02 }, { side * 0.46, 0.26, 0.1 }, 0.16, "hair", { on = "full" })
		-- hair: short flames, all blown back
		s:cone("Head", 0.34, 1.5, { side * 0.42, 1.02, 0.16 }, "hair", { rot = { 40, 0, side * -46 } })
		s:cone("Head", 0.3, 1.3, { side * 0.46, 0.8, 0.3 }, "hairDeep", { rot = { 66, 0, side * -50 } })
		s:cone("Head", 0.26, 1.0, { side * 0.4, 0.5, 0.42 }, "hair", { rot = { 96, 0, side * -40 }, d = 2 })
		s:tri("Head", { side * 0.5, 1.3, -0.4 }, { side * 0.62, 1.2, 0.0 }, { side * 0.68, 0.62, -0.28 }, 0.08, "hair", { line = false })
	end)
	s:ball("Head", { 1.3, 1.1, 1.2 }, { 0, 1.02, 0.16 }, "hairDeep")
	s:mask("Head", { 1.3, 1.5, 0.8 }, { 0, 0.78, -0.4 }, { glow = "glow", drop = 0 })
	s:ball("Head", { 1.1, 0.78, 1.0 }, { 0, 0.32, -0.36 }, "iron", { mat = "metal" })
	s:tri("Head", { -0.44, 0.2, -0.66 }, { 0.44, 0.2, -0.66 }, { 0, -0.42, -0.74 }, 0.2, "ironDeep", { mat = "metal" })
	s:cyl("Head", 1.32, 0.14, { 0, 0.42, -0.02 }, "leatherDeep", { rot = { -8, 0, 0 }, d = 2 })
	-- the blow-hole in the muzzle
	s:bone("Lips", "Head", { 0, 0.36, -0.86 }, { -6, 0, 0 })
	s:cyl("Lips", 0.5, 1.2, { 0, 0, 0.42 }, "ironEdge", { mat = "metal", rot = { 90, 0, 0 } })
	s:cyl("Lips", 0.3, 1.24, { 0, 0, 0.41 }, "ink", { rot = { 90, 0, 0 }, shadow = false })
	-- the cheeks are lamps: an iron ring, a glass bulb, fire inside
	s:mirror(function(side, L)
		s:cyl("Head", 0.92, 0.44, { side * 0.5, 0.36, -0.42 }, "ironEdge", { mat = "metal", rot = { 90, side * -52, 0 } })
		s:bone("Cheek" .. L, "Head", { side * 0.74, 0.36, -0.6 }, { 0, side * -52, 0 })
		s:ball("Cheek" .. L, { 1.02, 1.02, 1.02 }, { 0, 0, 0 }, "glass", { mat = "glass", a = 0.5 })
		s:ball("Cheek" .. L, { 0.46, 0.44, 0.46 }, { 0, -0.17, 0 }, "hot", { mat = "neon" })
		s:cone("Cheek" .. L, 0.215, 0.56, { 0, -0.12, 0 }, "hot", { mat = "neon" })
		s:ball("Cheek" .. L, { 0.22, 0.28, 0.22 }, { 0, -0.2, -0.15 }, "glow", { mat = "neon", d = 2, shadow = false })
	end)
	s:bone("Cap", "Head", { 0, 1.42, 0.08 }, { -5, 0, 5 })
	s:cyl("Cap", 1.44, 0.26, { 0, 0, 0 }, "iron", { mat = "metal" })
	s:cyl("Cap", 1.02, 0.9, { 0, 0.44, 0 }, "ironDeep", { mat = "metal" })
	s:cyl("Cap", 1.18, 0.16, { 0, 0.86, 0 }, "ironEdge", { mat = "metal", d = 2 })
	s:cyl("Cap", 0.8, 0.14, { 0, 0.92, 0 }, "hot", { mat = "neon", d = 2, shadow = false })
	for i = 0, 5 do
		local a = math.rad(i * 60 + 30)
		s:cone("Cap", 0.13, 0.86, { math.sin(a) * 0.6, 0.06, -math.cos(a) * 0.6 }, "ironEdge", { mat = "metal", rot = { math.cos(a) * -20, 0, math.sin(a) * -20 }, d = if i % 2 == 0 then 1 else 2 })
	end
	s:bone("Lid", "Cap", { 0, 0.98, 0.5 })
	s:cone("Lid", 0.7, 0.5, { 0, 0.02, -0.5 }, "iron", { mat = "metal" })
	s:cone("Lid", 0.12, 0.5, { 0, 0.4, -0.5 }, "ironEdge", { mat = "metal", d = 2 })

	-- a small bubble he keeps for himself
	s:bone("Bubble", "Lips", { 0, 0, 1.6 })
	s:ball("Bubble", { 0.8, 0.8, 0.8 }, { 0, 0, 0 }, "glass", { mat = "glass", a = 0.5 })

	-- blowpipe: longer than he is, with molten glass caged on the end
	s:bone("Pipe", "HandR", { 0, -0.1, -0.2 }, { -81.9, -18.1, -40.4 })
	s:cyl("Pipe", 0.26, 8.4, { 0, 1.6, 0 }, "iron", { mat = "metal" })
	s:cyl("Pipe", 0.36, 1.5, { 0, 0, 0 }, "wineDeep", { d = 2 })
	s:cone("Pipe", 0.24, 0.6, { 0, -2.6, 0 }, "ironEdge", { mat = "metal", rot = { 180, 0, 0 }, d = 2 })
	s:cyl("Pipe", 0.46, 0.3, { 0, 4.1, 0 }, "brass", { mat = "metal", d = 2 })
	s:cyl("Pipe", 0.34, 1.2, { 0, 5.2, 0 }, "hot", { mat = "neon", d = 2 })
	s:bone("Gather", "Pipe", { 0, 6.3, 0 })
	s:ball("Gather", { 1.4, 2.1, 1.4 }, { 0, 0.4, 0 }, "glass", { mat = "glass", a = 0.6 })
	s:ball("Gather", { 0.86, 1.5, 0.86 }, { 0, 0.3, 0 }, "hot", { mat = "neon" })
	s:cone("Gather", 0.42, 1.2, { 0, 1.2, 0 }, "glass", { mat = "glass", a = 0.8 })
	for i = 0, 3 do
		local a = math.rad(i * 90 + 45)
		s:tube("Gather", { { math.sin(a) * 0.14, -0.9, math.cos(a) * 0.14 }, { math.sin(a) * 0.86, 0.1, math.cos(a) * 0.86 }, { math.sin(a) * 0.7, 1.5, math.cos(a) * 0.7 } }, 0.2, 0.06, "ironDeep", { mat = "metal", d = if i % 2 == 0 then 1 else 2 })
	end

	s:trail("Pipe", { 0, 4.4, 0 }, { 0, 7.8, 0 }, "FF9A3C")
	s:socket("Hand", "Gather", { 0, 0.4, 0 })
	s:socket("Mouth", "Lips", { 0, 0, -0.2 })
	s:socket("Top", "Cap", { 0, 2.0, 0 })
	s:socket("CheekL", "CheekL", { -0.5, 0, 0 })
	s:socket("CheekR", "CheekR", { 0.5, 0, 0 })

	-- ───── clips ─────
	-- how full the cheeks are: -1 sucked in, 0 as always, 1 about to burst
	local function cheeks(full: number): any
		if full < 0 then
			return { CheekL = { 0, 0, 0, 0, 0, -1.1 * full }, CheekR = { 0, 0, 0, 0, 0, -1.1 * full } }
		end
		return {
			CheekL = { 0, 0, 0, 0, 0, -0.3 * full }, CheekR = { 0, 0, 0, 0, 0, -0.3 * full },
			PuffL = { 0, 0, 0, -2.3 * full, -0.2 * full, -0.9 * full }, PuffR = { 0, 0, 0, 2.3 * full, -0.2 * full, -0.9 * full },
		}
	end
	local function lips(out: number): any
		return { Lips = { 0, 0, 0, 0, 0, -out } }
	end
	local J = Moves.join

	s:clip("idle", {
		length = 6.4, loop = true,
		waves = { { "Hips", "y", 0.07, 1.6 }, { "Chest", "rx", 2, 1.6, 0.2 }, { "CheekL", "z", 0.09, 1.6, 0.1 }, { "CheekR", "z", 0.09, 1.6, 0.2 }, { "Cap", "rz", 2, 3.2 }, { "BrowL", "y", 0.03, 3.2 }, { "BrowR", "y", 0.03, 3.2, 0.3 } },
		keys = J(
			Moves.poses({
				{ 0, {} }, { 0.7, {} }, { 1.15, J(cheeks(0.42), { Chest = { 10, 0, 0 }, Head = { 8, 0, 0 } }), "back" }, { 1.3, J(cheeks(0.46), { Chest = { 12, 0, 0 }, Head = { 9, 0, 0 } }) },
				{ 1.6, J(cheeks(-0.7), lips(0.5), { Chest = { -8, 0, 0 }, Head = { 2, 0, 0 } }), "out" }, { 2.2, { Head = { 16, 0, 0 }, BrowL = { 0, 0, 0, 0, 0.14 }, BrowR = { 0, 0, 0, 0, 0.14 } } },
				{ 3.3, { Head = { 26, 0, 6 }, BrowL = { 0, 0, 0, 0, 0.16 }, BrowR = { 0, 0, 0, 0, 0.16 } } }, { 3.9, { Head = { 6, 0, 0 }, BrowL = { 0, 0, -16, 0.08, -0.04 }, BrowR = { 0, 0, 16, -0.08, -0.04 } } },
				{ 4.0, { Head = { 24, 0, 0 }, Chest = { 10, 0, 0 }, Hips = { 0, 0, 0, 0, 0.12, 0.2 } }, "out" }, { 4.25, { Head = { -8, 14, 0 } } }, { 4.45, { Head = { -8, -14, 0 } } }, { 4.65, { Head = { -4, 10, 0 } } }, { 5.2, {} }, { 6.4, {} },
			}),
			-- the small bubble he is so proud of: up, up, round, and down on his nose
			{ Bubble = { { 0, 0, 0, 0 }, { 1.4, 0, 0, 0 }, { 1.75, 0, 0, 0, z = -2.5, e = "out" }, { 2.4, 0, 0, 0, x = 0.7, y = 1.6, z = -3 }, { 3.0, 0, 0, 0, x = -0.6, y = 3.4, z = -3.1 }, { 3.5, 0, 0, 0, x = 0.2, y = 2.9, z = -2.8 }, { 3.98, 0, 0, 0, y = 1.35, z = -2.3 }, { 4.0, 0, 0, 0, e = "hold" } } }
		),
		faces = { { 0, "open" }, { 1.2, "angry" }, { 1.8, "happy" }, { 3.6, "open" }, { 3.98, "hurt" }, { 4.7, "open" } }, cues = { { 1.4, "breath" }, { 4.0, "burst" } },
	})
	-- waddles after his own head
	Moves.walk(s, {
		time = 0.86, stride = 34, bob = 0.24, arms = 22, lean = 5, sway = 9, hold = { "ArmR", "ForeR" }, cue = "stomp",
		keys = { ArmR = { { 0, 16, 0, 0 }, { 0.43, -8, 0, 0 } }, ForeR = { { 0, 14, 0, 0 }, { 0.22, 26, 0, 0 }, { 0.43, -4, 0, 0 } }, Pipe = { { 0, 10, 0, 0 }, { 0.43, -10, 0, 0 } } },
		waves = { { "CheekL", "z", 0.22, 0.43 }, { "CheekR", "z", 0.22, 0.43, 0.12 }, { "Head", "y", 0.12, 0.43, 0.2 }, { "Lid", "rx", 9, 0.43, 0.25 }, { "Cap", "rz", 4, 0.86, 0.3 } },
	})

	-- the pipe goes to the lips and every breath makes a bubble
	local play = { Chest = { 6, 24, 0 }, Head = { 10, -22, 0 }, ArmR = { 106.2, 0, 21.3 }, ForeR = { -68.8, 0, -13.6 }, Pipe = { -104.4, -25.7, -15.8, 0.4, -0.2, 0 }, ArmL = { 96, 0, 20 }, ForeL = { -20, 0, 20 }, LegL = { 10, 0, -10 }, LegR = { -14, 0, 10 } }
	local function sip(k: number): any
		return J(play, cheeks(k), { Chest = { 14, 24, 0 }, Hips = { 6, 0, 0, 0, 0.12, 0.2 } })
	end
	local function puff(): any
		return J(play, cheeks(-0.6), { Chest = { -8, 22, 0 }, Head = { 20, -22, 0 }, Hips = { -6, 0, 0, 0, -0.1, -0.35 }, BrowL = { 0, 0, 0, 0, 0.12 }, BrowR = { 0, 0, 0, 0, 0.12 } })
	end
	-- five of them, half a second apart. The last one is the biggest, and he can hardly hold it
	local bubbles: { any } = { { 0, {} }, { 0.14, sip(0.4), "back" } }
	for i = 0, 3 do
		table.insert(bubbles, { 0.2 + i * 0.5, sip(0.7), "out" })
		table.insert(bubbles, { 0.32 + i * 0.5, puff(), "in" })
		table.insert(bubbles, { 0.46 + i * 0.5, puff() })
	end
	for _, row in { { 2.12, sip(1.05), "out" }, { 2.22, sip(1.1) }, { 2.32, J(puff(), { Hips = { -12, 0, 0, 0, -0.2, -0.6 } }), "in" }, { 2.5, J(puff(), { Hips = { 8, 0, 0, 0, 0, 0.7 } }), "out" }, { 2.8, J(play, cheeks(0.1)) }, { 3.1, {} } } do
		table.insert(bubbles, row)
	end
	s:clip("attack1", {
		length = 3.1, hit = 1.25, keys = Moves.poses(bubbles), faces = { { 0, "open" }, { 0.16, "blink" }, { 0.32, "angry" }, { 2.4, "happy" }, { 2.9, "open" } },
		cues = { { 0.32, "note" }, { 0.82, "note" }, { 1.32, "note" }, { 1.82, "note" }, { 2.32, "note" } },
	})

	-- one breath in, all the way from the toes, and one breath out
	local function fill(k: number, shake: number): any
		return J(cheeks(k), {
			Hips = { 4 + 12 * k, 0, shake * 2, shake * 0.06, 0.5 * k, 0.4 * k }, Chest = { 20 * k, 0, 0 }, Head = { 16 * k, 0, shake * 3 }, ArmR = { -34.9 * k, 0, 33.7 * k }, ForeR = { -39.7 * k, 0, 0 }, Pipe = { -28.9 * k, -2.6 * k, -50.3 * k },
			ArmL = { -63 * k, 0, -68 * k }, LegL = { -14 * k, 0, -8 }, LegR = { -14 * k, 0, 8 }, FootL = { -26 * k, 0, 0 }, FootR = { -26 * k, 0, 0 }, Apron = { -20 * k, 0, 0 }, BrowL = { 0, 0, -10 * k, 0, 0.12 * k }, BrowR = { 0, 0, 10 * k, 0, 0.12 * k },
		})
	end
	local function blow(k: number, back: number, shake: number): any
		return J(cheeks(k), lips(0.75), {
			Hips = { -14, 0, 0, shake * 0.08, -0.3, -0.7 + back }, Chest = { -18, 0, shake * 2 }, Head = { 20, 0, shake * 3 }, ArmR = { -39.9, 0, 0 }, ForeR = { -73, 0, 0 }, Pipe = { -102.7, -16.8, -16.3 }, ArmL = { -46.6, 0, -27 }, ForeL = { -37.7, 0, 0 },
			LegL = { 34, 0, -10 }, LegR = { -34, 0, 12 }, FootR = { 26, 0, 0 }, FootL = { -16, 0, 0 }, Apron = { 50, 0, 0 }, BrowL = { 0, 0, 18, 0.08, -0.096 }, BrowR = { 0, 0, -18, -0.08, -0.096 },
		})
	end
	local breath: { any } = { { 0, {} }, { 0.22, J(cheeks(-1), lips(0.4), { Hips = { -10, 0, 0, 0, -0.35 }, Chest = { -20, 0, 0 }, Head = { -10, 0, 0 }, ArmL = { 30, 0, 10 } }), "out" }, { 0.48, fill(0.45, 0), "back" }, { 0.56, fill(0.4, 1) }, { 0.76, fill(0.75, 0), "back" }, { 0.84, fill(0.7, -1) }, { 0.99, fill(1.02, 0), "back" }, { 1.03, fill(1.05, 1) }, { 1.07, fill(1.1, -1) }, { 1.2, blow(0.95, 0, 0), "in" } }
	for i = 1, 8 do
		table.insert(breath, { 1.2 + i * 0.09, blow(0.95 - i * 0.22, i * 0.12, if i % 2 == 0 then 1 else -1) })
	end
	table.insert(breath, { 2.1, J(cheeks(-1), { Hips = { -16, 0, 0, 0, -0.5, 0.2 }, Chest = { -26, 0, 0 }, Head = { -14, 0, 0 }, ArmL = { 24, 0, 0 }, LegL = { 14, 0, -6 }, LegR = { 14, 0, 6 } }) })
	table.insert(breath, { 2.35, J(cheeks(0.24), { Hips = { 4, 0, 0, 0, 0.1 }, Chest = { 8, 0, 0 }, Head = { 8, 0, 0 } }), "back" })
	table.insert(breath, { 2.7, {} })
	s:clip("attack2", {
		length = 2.7, hit = 1.2, keys = Moves.poses(breath), faces = { { 0, "open" }, { 0.3, "blink" }, { 0.8, "hurt" }, { 1.16, "angry" }, { 2.0, "blink" }, { 2.3, "open" } },
		cues = { { 0.36, "breath" }, { 0.64, "breath" }, { 0.9, "breath" }, { 1.2, "whoosh" }, { 2.3, "breath" } },
	})

	-- finisher: swells until he floats, claps his own cheeks, and comes down like a sack
	local function float(k: number, kick: number): any
		return J(cheeks(1.18 * k), {
			Hips = { 6, 0, kick * 5, 0, 3 * k, 0 }, Chest = { 10 * k, 0, 0 }, Head = { 6, 0, kick * -4 }, ArmR = { 16.2 * k, 0, 51.6 * k }, ForeR = { -91.8 * k, 0, 0 }, Pipe = { -48.4 * k, -7.7 * k, -20.2 * k }, ArmL = { 21.5 * k, 0, -86 * k }, ForeL = { -39.9 * k, 0, 0 },
			LegL = { 24 * kick, 0, -14 }, LegR = { -24 * kick, 0, 14 }, FootL = { 24, 0, 0 }, FootR = { 24, 0, 0 }, BrowL = { 0, 0, -14 * k, 0, 0.16 * k }, BrowR = { 0, 0, 14 * k, 0, 0.16 * k },
		})
	end
	local clap = J(cheeks(-0.7), lips(0.5), {
		Hips = { -4, 0, 0, 0, 2.7, 0 }, Chest = { -6, 0, 0 }, Head = { 10, 0, 0 }, ArmR = { 78.5, 0, 62.4 }, ForeR = { -47.2, 0, 7.6 }, Pipe = { -9.8, 29.4, -74.7 }, ArmL = { 115.2, 0, -48.1 }, ForeL = { -5.7, 0, 3.3 },
		LegL = { 50, 0, -10 }, LegR = { 50, 0, 10 }, FootL = { -20, 0, 0 }, FootR = { -20, 0, 0 }, Lid = { 110, 0, 0 }, BrowL = { 0, 0, 20, 0.08, -0.08 }, BrowR = { 0, 0, -20, -0.08, -0.08 },
	})
	local tumble = J(cheeks(-0.3), { Chest = { 14, 0, 0 }, Head = { 20, 0, 0 }, ArmR = { 16, 0, 40 }, ForeR = { -60, 0, 0 }, Pipe = { -48, -7, -20 }, ArmL = { 40, 0, -90 }, LegL = { 60, 0, -24 }, LegR = { 30, 0, 24 } })
	local sit = J(cheeks(0.2), { Hips = { 14, 0, 0, 0, -4, 0.4 }, Chest = { -10, 0, 0 }, Head = { -8, 0, 0 }, ArmL = { 10, 0, -50 }, ArmR = { 0, 0, 10 }, LegL = { 76, 0, -26 }, LegR = { 76, 0, 26 }, FootL = { 20, 0, -10 }, FootR = { 20, 0, 10 }, Lid = { 30, 0, 0 } })
	-- the clap throws him head over heels, he drops on his seat, and he is so round that he bounces once more
	s:clip("attack3", {
		length = 4.1, hit = 1.2,
		keys = Moves.poses({
			{ 0, {} }, { 0.16, J(cheeks(-1), { Hips = { -8, 0, 0, 0, -0.6 }, Chest = { -16, 0, 0 }, LegL = { 30, 0, -14 }, LegR = { 30, 0, 14 } }), "out" }, { 0.42, float(0.5, 1), "back" }, { 0.6, float(0.72, -1) }, { 0.78, float(0.88, 1) }, { 0.94, float(1, -1) }, { 1.06, float(1.08, 0.6) },
			{ 1.2, clap, "in" }, { 1.27, J(clap, cheeks(-1), { Hips = { -8, 0, 0, 0, 2.4, 0 } }), "out" },
			{ 1.62, J(tumble, { Hips = { 170, 0, 20, 0, 6.4, 0.9 } }), "out" }, { 2.13, J(sit, { Hips = { 374, 0, 0, 0, -4, 0.4 } }), "in" }, { 2.14, sit, "hold" }, { 2.24, J(sit, cheeks(0.7), { Hips = { 8, 0, 0, 0, -4.2, 0.4 }, Lid = { 80, 0, 0 } }), "out" },
			{ 2.62, J(tumble, cheeks(0.5), { Hips = { -14, 0, 8, 0, 3.4, 0.4 }, Lid = { 100, 0, 0 } }), "out" }, { 3.08, J(sit, cheeks(0.3), { Lid = { 40, 0, 0 } }), "in" }, { 3.18, J(sit, cheeks(-0.4), { Hips = { 8, 0, 0, 0, -4.3, 0.4 }, Lid = { 80, 0, 0 } }), "out" }, { 3.3, J(sit, { Lid = { 0, 0, 0 } }), "in" },
			{ 3.5, J(sit, { Head = { 14, 0, 8 } }) }, { 3.8, { Hips = { -8, 0, 0, 0, 0.2 }, Chest = { -8, 0, 0 } }, "back" }, { 4.05, {} },
		}),
		faces = { { 0, "blink" }, { 0.5, "hurt" }, { 1.16, "angry" }, { 1.3, "hurt" }, { 2.2, "blink" }, { 2.4, "hurt" }, { 3.2, "happy" }, { 3.9, "open" } },
		cues = { { 0.24, "breath" }, { 0.6, "breath" }, { 1.2, "burst" }, { 2.13, "crash" }, { 3.08, "crash" }, { 3.3, "clank" } },
	})
	-- breathes in until his feet leave the floor, sails over there like a ball, and bursts. After that he is flat
	local function ball(k: number, turn: number, up: number): any
		return J(float(k, 0), { Hips = { turn, 0, 0, 0, -3 * k, 0 }, Root = { 0, 0, 0, 0, up }, LegL = { 40, 0, -20 }, LegR = { 40, 0, 20 } })
	end
	local empty = J(cheeks(-1), lips(0.3), { Hips = { 24, 0, 0, 0, -2.6, 0.2 }, Chest = { 34, 0, 0 }, Head = { 26, 0, 0 }, ArmL = { 30, 0, -40 }, ArmR = { 10, 0, 16 }, LegL = { 56, 0, -26 }, LegR = { 50, 0, 26 }, FootL = { -30, 0, -10 }, FootR = { -30, 0, 10 }, Lid = { 110, 0, 0 } })
	s:clip("attack4", {
		length = 3.1, hit = 1.4,
		keys = Moves.poses({
			{ 0, {} }, { 0.16, J(cheeks(-1), lips(0.4), { Hips = { -8, 0, 0, 0, -0.7 }, Chest = { -20, 0, 0 }, Head = { -12, 0, 0 }, LegL = { 30, 0, -14 }, LegR = { 30, 0, 14 } }), "out" },
			{ 0.4, float(0.5, 0.6), "back" }, { 0.52, float(0.46, -0.4) }, { 0.72, float(0.9, 0.6), "back" }, { 0.86, J(float(1.1, 0), { Hips = { 10, 0, 0, 0, -3.9, 0 }, LegL = { 50, 0, -20 }, LegR = { 50, 0, 20 } }), "in" },
			{ 1.14, ball(1.3, -190, 11), "out" }, { 1.38, ball(1.42, -352, 0.6), "in" }, { 1.4, J(ball(1.42, 0, 0), { Hips = { 0, 0, 0, 0, -1.6, 0 } }), "hold" },
			{ 1.48, empty, "out" }, { 1.62, J(empty, { Hips = { -6, 0, 0, 0, 0.5, 0 }, Lid = { -30, 0, 0 } }) }, { 1.78, J(empty, { Hips = { 4, 0, 0, 0, -0.2, 0 } }) }, { 2.2, J(empty, { Head = { -10, 0, 8 }, Lid = { -60, 0, 0 } }) },
			{ 2.6, J(cheeks(0.3), { Hips = { -6, 0, 0, 0, 0.1 }, Chest = { -6, 0, 0 } }), "back" }, { 3.05, {} },
		}),
		faces = { { 0, "blink" }, { 0.4, "hurt" }, { 0.86, "angry" }, { 1.42, "hurt" }, { 2.1, "blink" }, { 2.6, "open" } },
		cues = { { 0.2, "breath" }, { 0.5, "breath" }, { 0.86, "whoosh" }, { 1.4, "burst" }, { 1.62, "clank" } },
	})
	-- not a breath left in him: he sits where he is, his cheeks hang, and every try to fill them whistles out again
	local function flop(k: number, nod: number, up: number?): any
		return J(sit, cheeks(k), { Hips = { 10, 0, 0, 0, (up or 0) - 4, 0.4 }, Chest = { 26 - 12 * math.max(0, k), 0, 0 }, Head = { nod, 0, nod * 0.4 }, ArmR = { 10, 0, 6 }, Lid = { if k < 0 then 40 else 0, 0, 0 } })
	end
	s:clip("tired", {
		length = 2.5, fade = 0.06,
		keys = Moves.poses({
			{ 0, {} }, { 0.12, J(cheeks(-0.6), { Hips = { -10, 0, 0, 0, 0.5 }, ArmL = { 60, 0, -60 }, Head = { -10, 0, 0 } }), "out" }, { 0.36, flop(-0.9, 34), "in" }, { 0.46, flop(-0.7, 26, 0.5), "out" }, { 0.58, flop(-0.8, 34), "in" },
			{ 0.86, flop(0.45, 12) }, { 1.12, flop(-0.9, 36) }, { 1.42, flop(0.5, 10) }, { 1.7, flop(-0.9, 36) }, { 1.92, flop(-0.2, 30) }, { 2.2, J(cheeks(0.4), { Hips = { -8, 0, 0, 0, 0.3 }, Chest = { -10, 0, 0 } }), "back" }, { 2.48, {} },
		}),
		waves = { { "CheekL", "z", 0.12, 0.14 }, { "CheekR", "z", 0.12, 0.14, 0.5 } },
		faces = { { 0, "hurt" }, { 0.5, "blink" }, { 0.86, "hurt" }, { 2.1, "angry" }, { 2.4, "open" } }, cues = { { 0.36, "crash" }, { 0.8, "breath" }, { 1.38, "breath" }, { 2.2, "clank" } },
	})

	-- floats down like a paper lantern and lets the air out
	s:clip("intro", {
		length = 3.6, fade = 0,
		keys = J(
			Moves.poses({
				{ 0, float(1, 1) }, { 0.4, float(1, -1) }, { 0.8, float(1.04, 1) }, { 1.2, float(1, -1) }, { 1.55, J(float(1, 0), { Hips = { 0, 0, 0, 0, 0 } }) }, { 1.75, J(cheeks(1.05), { Hips = { 0, 0, 0, 0, -0.3 }, LegL = { 20, 0, -8 }, LegR = { 20, 0, 8 } }), "out" }, { 1.95, J(cheeks(1.05), {}) },
				{ 2.1, J(blow(0.6, 0.6, 0), { Lid = { 110, 0, 0 } }), "in" }, { 2.3, J(blow(-0.4, 0.8, 1), { Lid = { 80, 0, 0 } }) }, { 2.5, J(blow(-1, 0.8, -1), { Lid = { 110, 0, 0 } }) }, { 2.7, { Hips = { 4, 0, 0, 0, 0.1 }, Lid = { 0, 0, 0 }, ArmL = { 100, 0, 20 }, ForeL = { 50, 0, 40 }, Head = { -6, 0, 0 } }, "in" },
				{ 2.85, { ArmL = { 104, 0, 20 }, ForeL = { 50, 0, 10 }, Head = { -4, 8, 0 } } }, { 3.0, { ArmL = { 104, 0, 20 }, ForeL = { 50, 0, 40 }, Head = { -4, -4, 0 } } }, { 3.5, {} },
			}),
			{ Root = { { 0, 0, 40, 0, x = 3, y = 18 }, { 0.55, 0, -30, 0, x = -2.4, y = 11 }, { 1.1, 0, 20, 0, x = 1.4, y = 4.6 }, { 1.6, 0, 0, 0, e = "smooth" } } }
		),
		faces = { { 0, "hurt" }, { 1.75, "blink" }, { 2.05, "angry" }, { 2.6, "happy" }, { 3.4, "open" } }, cues = { { 1.62, "land" }, { 2.1, "scream" }, { 2.7, "clank" } },
	})
	-- the lid flies up, the whistle screams, the cheeks turn into two lamps
	s:clip("roar", {
		length = 2.2,
		keys = Moves.poses({
			{ 0, {} }, { 0.3, J(cheeks(-0.8), { Hips = { -10, 0, 0, 0, -0.6 }, Chest = { -22, 0, 0 }, Head = { -18, 0, 0 }, LegL = { 26, 0, -16 }, LegR = { 26, 0, 16 }, ArmL = { 40, 0, 20 } }), "out" }, { 0.45, J(cheeks(-0.8), { Hips = { -10, 0, 0, 0, -0.66 }, Chest = { -24, 0, 0 }, Head = { -20, 0, 0 }, LegL = { 26, 0, -16 }, LegR = { 26, 0, 16 }, ArmL = { 40, 0, 20 } }) },
			{ 0.6, J(cheeks(1.1), { Hips = { 8, 0, 0, 0, 0.3 }, Chest = { 14, 0, 0 }, Head = { 14, 0, 0 }, Lid = { 118, 0, 0 }, ArmR = { 94.2, 0, 59 }, ForeR = { -81.6, 0, 0 }, Pipe = { -73.3, 4.6, -2.2 }, ArmL = { 120, 0, -50 }, ForeL = { 30, 0, 0 }, LegL = { 0, 0, -12 }, LegR = { 0, 0, 12 }, BrowL = { 0, 0, 24, 0.08, -0.08 }, BrowR = { 0, 0, -24, -0.08, -0.08 } }), "in" },
			{ 1.7, J(cheeks(0.9), { Hips = { 10, 0, 0, 0, 0.2 }, Chest = { 16, 0, 0 }, Head = { 16, 0, 0 }, Lid = { 112, 0, 0 }, ArmR = { 94.2, 0, 59 }, ForeR = { -81.6, 0, 0 }, Pipe = { -73.3, 4.6, -2.2 }, ArmL = { 124, 0, -56 }, ForeL = { 30, 0, 0 }, LegL = { 0, 0, -12 }, LegR = { 0, 0, 12 }, BrowL = { 0, 0, 24, 0.08, -0.08 }, BrowR = { 0, 0, -24, -0.08, -0.08 } }) }, { 1.85, { Lid = { 0, 0, 0 }, Hips = { 0, 0, 0, 0, -0.2 } }, "in" }, { 2.15, {} },
		}),
		waves = { { "Head", "rz", 3, 0.11 }, { "Lid", "rx", 6, 0.09 }, { "CheekL", "z", 0.12, 0.13 }, { "CheekR", "z", 0.12, 0.13, 0.5 } },
		faces = { { 0, "open" }, { 0.3, "blink" }, { 0.55, "angry" }, { 1.9, "open" } }, cues = { { 0.1, "breath" }, { 0.6, "scream" }, { 1.85, "clank" } },
	})
	-- a slap from the left: the cheeks slosh, the eyes follow later
	local function slosh(k: number): any
		return { CheekL = { 0, 0, 0, 0, 0.2 * k, -0.5 * k }, CheekR = { 0, 0, 0, 0, -0.2 * k, 0.5 * k }, PuffL = { 0, 0, 0, -1.6 * math.max(0, k), 0, -0.5 }, PuffR = { 0, 0, 0, 1.6 * math.max(0, -k), 0, -0.5 } }
	end
	s:clip("stagger", {
		length = 1.1, fade = 0.03,
		keys = Moves.poses({
			{ 0, {} }, { 0.1, J(slosh(1), { Hips = { 12, 0, 6, -0.3, 0.1, 0.6 }, Chest = { 20, 24, 0 }, Head = { 26, 30, 14 }, ArmL = { 60, 0, -60 }, ArmR = { 30, 0, 20 }, LegL = { 24, 0, -10 }, LegR = { -20, 0, 14 }, Lid = { 80, 0, 0 } }), "out" }, { 0.3, J(slosh(-0.8), { Hips = { -8, 0, -6, 0.3, 0, 0.3 }, Chest = { -10, -18, 0 }, Head = { -14, -22, -12 }, ArmL = { 20, 0, -40 }, LegR = { 20, 0, 10 }, LegL = { -14, 0, -10 }, Lid = { 0, 0, 0 } }) },
			{ 0.5, J(slosh(0.55), { Hips = { 5, 0, 4 }, Head = { 8, 16, 10 }, ArmL = { 10, 0, -20 }, Lid = { 30, 0, 0 } }) }, { 0.7, J(slosh(-0.35), { Hips = { 0, 0, -2 }, Head = { -4, -10, -8 } }) }, { 0.88, J(slosh(0.15), { Head = { 2, 4, 4 } }) }, { 1.05, {} },
		}),
		faces = { { 0, "hurt" }, { 0.75, "blink" }, { 1.0, "open" } }, cues = { { 0.08, "knock" }, { 0.3, "clank" } },
	})
	-- springs a leak: round the room like a balloon, then flat on his back. One last bubble
	local loose = J(lips(0.7), { ArmL = { 60, 0, -80 }, ArmR = { 40, 0, 30 }, ForeR = { -60, 0, 0 }, LegL = { 40, 0, -20 }, LegR = { -20, 0, 20 }, Head = { 16, 0, 0 }, Lid = { 100, 0, 0 } })
	local flat = J(cheeks(-1), { Hips = { 86, 0, 0, 0, -3.35, 1.5 }, Head = { -10, 0, 8 }, ArmL = { 60, 0, -60 }, ArmR = { 0, 0, 10 }, Pipe = { 30, 0, 0 }, LegL = { 10, 0, -14 }, LegR = { 4, 0, 14 }, FootL = { -16, 0, -10 }, FootR = { -16, 0, 10 }, Lid = { 60, 0, 0 } })
	local limp = Moves.poses({
		{ 0, {} }, { 0.12, J(slosh(1), { Hips = { 10, 0, 6, 0, 0, 0.4 }, Head = { 24, 20, 10 } }), "out" }, { 0.42, J(cheeks(1.15), { Hips = { 0, 0, 0, 0, 0.3 }, ArmL = { 100, 0, -20 }, LegL = { 10, 0, -8 }, LegR = { 10, 0, 8 } }) }, { 0.56, J(cheeks(1.2), { Hips = { 4, 0, 3, 0, 0.4 } }) },
		{ 0.8, J(loose, cheeks(0.9), { Hips = { -30, 80, -60, -3.4, 1.6, 0.6 } }), "out" }, { 1.02, J(loose, cheeks(0.6), { Hips = { 60, 200, 40, 2.8, 3.4, 2 } }) }, { 1.24, J(loose, cheeks(0.3), { Hips = { -40, 330, 90, -2, 2.4, 3 } }) }, { 1.44, J(loose, cheeks(0), { Hips = { 40, 440, -30, 1.8, 4.4, 1.6 } }) },
		{ 1.8, J(flat, { Hips = { 86, 360, 0, 0, -3.35, 1.5 } }), "in" }, { 1.81, flat, "hold" }, { 1.9, J(flat, { Hips = { 78, 0, 0, 0, -2.8, 1.5 }, LegL = { 40, 0, -20 }, LegR = { 34, 0, 20 }, Lid = { 100, 0, 0 } }), "out" }, { 2.02, J(flat, { Lid = { 0, 0, 0 } }), "in" }, { 3.4, J(flat, { Lid = { 0, 0, 0 } }) },
	})
	limp.Bubble = { { 0, 0, 0, 0 }, { 2.3, 0, 0, 0 }, { 2.7, 0, 0, 0, z = -2.4, e = "out" }, { 3.3, 0, 0, 0, y = 0.4, z = -4.4 }, { 3.31, 0, 0, 0, e = "hold" } }
	s:clip("fall", {
		length = 3.4, hold = true, keys = limp, faces = { { 0, "hurt" }, { 1.8, "hurt" }, { 2.2, "blink" } },
		cues = { { 0.3, "breath" }, { 0.6, "scream" }, { 1.8, "crash" }, { 2.02, "clank" }, { 3.31, "burst" } },
	})
	Moves.settle(s)

	-- ───── aura: glass bubbles with a flame in each drift around him, the valve breathes steam ─────
	s:aura(function(d, t, c)
		local p = c.power
		local middle = c.bone("Chest").Position
		for i = 1, if c.low then 2 else 4 do
			local a = t * 0.5 + i * 1.57
			local r = 4.6 + 0.5 * math.sin(t * 0.7 + i * 2)
			local at = Vector3.new(c.root.X, middle.Y, c.root.Z) + Vector3.new(math.cos(a) * r, 0.5 + (i - 2) * 1.3 + math.sin(t * 1.1 + i * 1.8) * 0.8, math.sin(a) * r)
			local size = 1.1 + 0.35 * (i % 3) + 0.08 * math.sin(t * 3 + i)
			d:ball(at, size, GLASS, 0.5 * p, "glass")
			d:ball(at - Vector3.new(0, size * 0.12, 0), size * 0.4, if i % 2 == 0 then HOT else FLAME, p)
			d:cone(CFrame.new(at - Vector3.new(0, size * 0.08, 0)), size * 0.185, size * (0.42 + 0.08 * math.sin(t * 13 + i)), if i % 2 == 0 then HOT else FLAME, p)
			d:ball(at + Vector3.new(-0.3, 0.26, -0.24) * size, size * 0.11, PALE, 0.7 * p, "smooth")
		end
		local valve = c.socket("Top").Position - Vector3.new(0, 0.6, 0)
		for i = 1, if c.low then 2 else 4 do
			local age = (t * 0.6 + i * 0.25) % 1
			d:ball(valve + Vector3.new(math.sin(i * 2.2 + t) * 0.6 * age, age * 2.8, 0.7 * age), 0.4 + 1.2 * age, STEAM, 0.5 * (1 - age) * p, "smooth")
		end
		d:ring(c.root * CFrame.new(0, 0.12, 0) * CFrame.Angles(0, -t * 0.4, 0), 3.7, 0.18, FLAME, 0.7 * p, 280)
		d:light(c.bone("Head").Position + Vector3.new(0, 1, 0), FLAME, 12, (0.2 + 0.05 * math.sin(t * 8)) * p)
	end)
end
