--!strict
-- Old Kilnjaw: the first furnace of the Deep, still lit. A kiln for a head, black slag and iron over a molten heart,
-- a beard of dripping glass, and a charred blanket round his shoulders. He is always cold.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parent.Knights.Parts.moves)
local Human = require(script.Parent.Parent.Knights.Parts.human)

local EMBER, FIRE, SMOKE = Color3.fromHex("FFC46A"), Color3.fromHex("F0541E"), Color3.fromHex("3E3844")

return function(s: Kit.Builder)
	s:palette({
		slag = "2B2529", slagTop = "3B3438", iron = "41444B", ironEdge = "6E727C", ironDeep = "1F1E23", brick = "5E2C24", brickDeep = "3E1D1B", mortar = "7A4C38",
		glass = "8E3E48", glassPale = "B8705E", hot = "E2501C", glow = "FFB04A", bone = "A3957F", cloak = "46141C", cloakDeep = "2B0E14", ink = "120D10",
	})
	s.info.height, s.info.radius = 15.6, 4.2

	s:bone("Hips", "Root", { 0, 5.2, 0 })
	s:bone("Chest", "Hips", { 0, 1.1, 0 }, { -14, 0, 0 })

	-- the heart is one hot ball; plates of cold slag float on it and leave seams of light
	s:ball("Chest", { 6.2, 5.2, 4.4 }, { 0, 2.3, 0 }, "hot", { mat = "neon" })
	s:mirror(function(side)
		s:ball("Chest", { 3.9, 3.2, 3.0 }, { side * 1.95, 3.5, -1.0 }, "slag", { mat = "stone", rot = { 10, side * -16, side * 8 } })
		s:box("Chest", { 2.3, 1.5, 2.0 }, { side * 1.5, 1.5, -0.9 }, "slagTop", { mat = "stone", rot = { -14, side * -26, side * -16 } })
		s:box("Chest", { 1.7, 1.2, 1.7 }, { side * 1.25, 0.4, -0.8 }, "slag", { mat = "stone", rot = { 10, side * -40, side * 12 } })
		s:ball("Chest", { 2.6, 4.2, 3.8 }, { side * 2.4, 2.1, 0.4 }, "slag", { mat = "stone", rot = { 0, 0, side * 14 } })
		-- a split breastplate with the fire showing in the gap
		s:tri("Chest", { side * 0.34, 4.7, -2.3 }, { side * 3.5, 4.8, -1.7 }, { side * 0.7, 2.5, -2.9 }, 0.36, "iron", { mat = "metal" })
		s:tri("Chest", { side * 3.5, 4.7, -1.7 }, { side * 3.3, 2.7, -1.7 }, { side * 0.9, 2.5, -2.8 }, 0.32, "ironDeep", { mat = "metal" })
		s:tri("Chest", { side * 0.5, 2.3, -2.7 }, { side * 2.9, 2.5, -1.8 }, { side * 1.0, 0.7, -2.4 }, 0.3, "iron", { mat = "metal" })
		s:tri("Chest", { side * 2.6, 2.4, -1.9 }, { side * 2.5, 0.8, -1.3 }, { side * 0.9, 0.3, -2.2 }, 0.28, "ironDeep", { mat = "metal", d = 2 })
		-- the blanket, thrown over the shoulders and burnt at the edge
		s:tri("Chest", { side * 0.6, 5.2, -1.3 }, { side * 4.6, 4.7, -0.7 }, { side * 2.9, 1.9, -2.5 }, 0.24, "cloak")
		s:tri("Chest", { side * 0.4, 5.3, -1.0 }, { side * 4.7, 4.8, -0.6 }, { side * 3.6, 5.0, 2.4 }, 0.24, "cloakDeep")
		s:tri("Chest", { side * 4.6, 4.7, -0.5 }, { side * 3.6, 5.0, 2.3 }, { side * 4.9, 0.9, 1.7 }, 0.24, "cloak")
	end)
	s:ball("Chest", { 6.2, 4.8, 3.4 }, { 0, 3.0, 1.4 }, "slag", { mat = "stone" })
	-- iron hoops keep the old stove from bursting
	s:cyl("Hips", 4.3, 0.7, { 0, 0.5, 0 }, "iron", { mat = "metal" })
	s:cyl("Hips", 3.8, 1.4, { 0, -0.3, 0 }, "slag", { mat = "stone" })
	s:cyl("Hips", 4.1, 0.4, { 0, -0.7, 0 }, "ironEdge", { mat = "metal", d = 2 })
	-- the belly has burst: a jagged seam of heat between two bent plates, held by one crooked bolt
	s:tri("Hips", { -0.42, 1.5, -2.12 }, { 0.5, 1.2, -2.12 }, { -0.1, -0.7, -2.2 }, 0.3, "hot", { mat = "neon", shadow = false })
	s:tri("Hips", { -0.16, 1.1, -2.2 }, { 0.24, 1.0, -2.2 }, { 0.02, -0.1, -2.26 }, 0.3, "glow", { mat = "neon", d = 2, shadow = false })
	s:tri("Hips", { -0.3, 1.5, -2.2 }, { -2.0, 1.1, -1.5 }, { -0.5, -0.9, -2.3 }, 0.36, "ironDeep", { mat = "metal" })
	s:tri("Hips", { 0.36, 1.6, -2.2 }, { 1.9, 0.9, -1.6 }, { 0.2, -0.7, -2.3 }, 0.36, "iron", { mat = "metal" })
	s:box("Hips", { 1.5, 0.3, 0.26 }, { 0.1, 0.5, -2.46 }, "ironEdge", { mat = "metal", rot = { 0, 0, -24 }, d = 2 })
	-- burnt leather in three strips
	for i = -1, 1 do
		local strip = "Strip" .. (i + 2)
		s:bone(strip, "Hips", { i * 1.24, -0.5, -1.94 + math.abs(i) * 0.4 }, { 0, i * -20, 0 })
		s:tri(strip, { -0.76, 0.2, 0 }, { 0.76, 0.2, 0 }, { i * 0.3, -3.6 + math.abs(i) * 0.7, -0.1 }, 0.24, if i == 0 then "cloak" else "brickDeep")
		s:sway({ strip }, { stiff = 60, damp = 5, lift = 40, wind = 3 })
	end
	-- the back of the blanket hangs in torn strips
	local cloak = s:chain("Cloak", "Chest", 3, { 0, 5.1, 2.5 }, { 0, -2.7, 0 }, { -17, 0, 0 })
	for i, name in cloak do
		for _, x in { -2.6, -0.9, 0.9, 2.6 } do
			local wide, drop = 1.06, if i == 3 then 3.9 - math.abs(x) * 0.4 else 3.2
			s:tri(name, { x - wide, 0.2, 0 }, { x + wide, 0.2, 0 }, { x * 1.06 + (i % 2) * 0.3 - 0.15, -drop, 0.1 }, 0.22, if (i + math.floor(x)) % 2 == 0 then "cloak" else "cloakDeep", { d = if i == 2 then 2 else 1 })
		end
	end
	s:sway(cloak, { stiff = 46, damp = 6, lift = 26, wind = 3 })

	-- glass spikes grown out of the hump
	for i, p in {
		{ 0, 4.9, 1.5, 1.0, 6.4, 28, 0 }, { -1.7, 4.7, 1.3, 0.86, 5.0, 24, 20 }, { 1.7, 4.7, 1.3, 0.86, 5.6, 24, -20 }, { -3.0, 4.2, 1.1, 0.7, 3.8, 20, 42 }, { 3.0, 4.2, 1.1, 0.7, 3.4, 20, -42 },
		{ -0.9, 4.2, 2.6, 0.76, 4.0, 58, 12 }, { 1.0, 4.0, 2.6, 0.76, 3.6, 60, -14 },
	} do
		s:cone("Chest", p[4], p[5], { p[1], p[2], p[3] }, if i % 2 == 1 then "glass" else "glassPale", { mat = "glass", a = 0.78, rot = { p[6], 0, p[7] }, d = if i <= 5 then 1 else 2 })
		s:cone("Chest", p[4] * 0.5, p[5] * 0.6, { p[1], p[2], p[3] }, "hot", { mat = "neon", rot = { p[6], 0, p[7] }, d = 2, shadow = false })
	end

	-- head: a domed kiln pushed forward on a short neck, bound in iron like a helm
	s:bone("Neck", "Chest", { 0, 4.1, -1.7 }, { 14, 0, 0 })
	s:cyl("Neck", 2.2, 1.8, { 0, 0.1, 0.4 }, "ironDeep", { mat = "metal", rot = { -30, 0, 0 } })
	s:bone("Head", "Neck", { 0, 0.6, -0.8 })
	s:ball("Head", { 3.6, 3.5, 3.7 }, { 0, 1.5, 0 }, "brick")
	s:cyl("Head", 3.66, 0.2, { 0, 1.2, 0 }, "mortar", { d = 2 })
	s:cyl("Head", 3.4, 0.2, { 0, 2.1, 0 }, "mortar", { d = 2 })
	for i, turn in { -140, 140, 180 } do
		local r = math.rad(turn)
		s:box("Head", { 0.9, 0.6, 0.4 }, { math.sin(r) * 1.66, 1.62 + (i % 2) * 0.5, -math.cos(r) * 1.66 }, "brickDeep", { rot = { 0, -turn, 0 }, d = 2 })
	end
	s:cyl("Head", 3.84, 0.5, { 0, 0.66, 0 }, "iron", { mat = "metal" })
	s:box("Head", { 0.6, 0.3, 3.6 }, { 0, 3.1, -0.1 }, "iron", { mat = "metal", rot = { 4, 0, 0 } })
	-- the mouth of the kiln: fire behind two rows of iron teeth
	s:ball("Head", { 3.0, 1.7, 2.9 }, { 0, 0.24, -0.25 }, "hot", { mat = "neon" })
	s:tri("Head", { -0.34, 2.5, -1.8 }, { 0.34, 2.5, -1.8 }, { 0, 0.7, -2.2 }, 0.34, "ironEdge", { mat = "metal", on = "full" })
	s:mirror(function(side)
		for i = 0, 3 do
			local r = math.rad(9 + i * 21)
			s:cone("Head", 0.24, (if i == 1 then 1.2 else 0.86), { side * math.sin(r) * 1.74, 0.5, -math.cos(r) * 1.74 }, "bone", { rot = { 180, 0, 0 }, d = if i == 3 then 2 else 1 })
		end
		-- cheek plates and a brow like a bent bar
		s:tri("Head", { side * 0.44, 1.16, -1.86 }, { side * 1.9, 1.7, -0.8 }, { side * 1.5, 0.3, -1.24 }, 0.26, "ironDeep", { mat = "metal" })
		s:box("Head", { 1.8, 0.5, 0.6 }, { side * 0.86, 2.2, -1.5 }, "iron", { mat = "metal", rot = { 0, side * -26, side * 17 }, on = "full" })
		s:tri("Head", { side * 0.5, 2.3, -1.6 }, { side * 1.8, 2.7, -0.7 }, { side * 2.2, 3.7, -0.5 }, 0.26, "ironEdge", { mat = "metal" })
		-- two flues where the ears should be
		s:cyl("Head", 0.86, 2.2, { side * 2.1, 2.3, 0.5 }, "ironDeep", { mat = "metal", rot = { 16, 0, side * -40 } })
		s:cyl("Head", 1.04, 0.24, { side * 2.76, 3.08, 0.74 }, "ironEdge", { mat = "metal", rot = { 16, 0, side * -40 }, d = 2 })
		s:cyl("Head", 0.62, 0.3, { side * 2.8, 3.13, 0.76 }, "glow", { mat = "neon", rot = { 16, 0, side * -40 }, d = 2, shadow = false })
	end)
	Human.eyes(s, "Head", { 0.78, 1.7, -1.62 }, { 0.92, 0.4 }, { skin = "brick", shade = "ink", eye = "glow", brow = "ironDeep", tilt = 14, lit = true, on = "full" })
	s:mask("Head", { 3.3, 2.5, 1.7 }, { 0, 1.6, -1.05 }, { glow = "glow", drop = 0 })
	-- chimney crown
	s:bone("Crown", "Head", { 0, 3.0, 0.2 }, { -6, 0, -4 })
	s:cone("Crown", 1.5, 1.7, { 0, -0.2, 0 }, "brickDeep")
	s:cyl("Crown", 1.5, 1.5, { 0, 0.6, 0 }, "brickDeep")
	s:cyl("Crown", 1.96, 0.4, { 0, 1.3, 0 }, "iron", { mat = "metal" })
	s:cyl("Crown", 1.3, 0.46, { 0, 1.34, 0 }, "glow", { mat = "neon", d = 2, shadow = false })
	for i = 0, 5 do
		local r = i / 6 * 2 * math.pi
		s:cone("Crown", 0.22, if i % 2 == 0 then 1.7 else 1.1, { math.sin(r) * 0.86, 1.4, -math.cos(r) * 0.86 }, "ironEdge", { mat = "metal", rot = { math.cos(r) * -10, 0, math.sin(r) * -10 }, d = if i % 2 == 0 then 1 else 2 })
	end

	-- the jaw drops on two bolts; glass drips from it like a beard
	s:bone("Jaw", "Head", { 0, 0.25, 0.5 })
	s:ball("Jaw", { 3.4, 1.5, 3.4 }, { 0, -0.5, -0.76 }, "ironDeep", { mat = "metal" })
	s:cyl("Jaw", 3.62, 0.4, { 0, -0.3, -0.72 }, "iron", { mat = "metal" })
	s:cyl("Jaw", 3.0, 0.44, { 0, -0.26, -0.76 }, "hot", { mat = "neon", shadow = false })
	s:tri("Jaw", { -1.4, -0.3, -2.2 }, { 1.4, -0.3, -2.2 }, { 0, -1.8, -2.5 }, 0.4, "iron", { mat = "metal" })
	s:mirror(function(side)
		s:cyl("Jaw", 1.0, 0.44, { side * 1.9, 0, -0.1 }, "ironEdge", { mat = "metal", rot = { 0, 0, 90 } })
		s:tri("Jaw", { side * 1.2, -0.3, -2.2 }, { side * 1.94, -0.2, -0.6 }, { side * 1.2, -1.5, -1.4 }, 0.34, "iron", { mat = "metal" })
		for i = 0, 2 do
			local r = math.rad(20 + i * 23)
			s:cone("Jaw", 0.26, (if i == 1 then 1.5 else 0.9), { side * math.sin(r) * 1.6, -0.2, -0.76 - math.cos(r) * 1.6 }, "bone", { d = if i == 2 then 2 else 1 })
		end
	end)
	s:bone("Beard", "Jaw", { 0, -1.0, -1.86 })
	s:bone("Beard2", "Beard", { 0, -1.3, 0 })
	for i, x in { -1.1, -0.55, 0, 0.55, 1.1 } do
		local bone, top, long = if i == 3 then "Beard2" else "Beard", if i == 3 then 0.9 else 0.3, 2.7 - math.abs(x) * 1.0
		s:cone(bone, 0.36, long, { x, top, math.abs(x) * 0.34 - 0.2 }, if i % 2 == 0 then "glassPale" else "glass", { mat = "glass", a = 0.82, rot = { 180, 0, 0 } })
		s:ball(bone, { 0.32, 0.5, 0.32 }, { x, top - long + 0.1, math.abs(x) * 0.34 - 0.2 }, "glow", { mat = "neon", d = 2, shadow = false })
	end
	s:sway({ "Beard", "Beard2" }, { stiff = 70, damp = 5, lift = 26, wind = 3 })

	s:mirror(function(side, L)
		-- arms: a slab of slag, a molten joint, a forearm like a chimney
		s:bone("Arm" .. L, "Chest", { side * 4.0, 3.4, -0.4 }, { 20, 0, side * 14 })
		s:ball("Arm" .. L, { 3.1, 2.8, 3.2 }, { side * 0.1, 0, 0 }, "slagTop", { mat = "stone" })
		s:tri("Arm" .. L, { side * -0.6, 1.5, -1.6 }, { side * -0.6, 1.5, 1.6 }, { side * 2.5, 0.9, 0 }, 0.34, "iron", { mat = "metal" })
		s:tri("Arm" .. L, { side * 0.2, 0.6, -1.7 }, { side * 0.2, 0.6, 1.7 }, { side * 2.4, -0.9, 0 }, 0.32, "ironDeep", { mat = "metal" })
		s:cone("Arm" .. L, 0.36, 1.7, { side * 0.9, 1.0, 0 }, "ironEdge", { mat = "metal", rot = { 0, 0, side * -26 } })
		s:cyl("Arm" .. L, 1.5, 2.7, { side * 0.1, -1.8, 0 }, "hot", { mat = "neon" })
		s:ball("Arm" .. L, { 1.9, 2.2, 2.0 }, { side * 0.2, -1.7, -0.2 }, "slag", { mat = "stone" })
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.15, -3.0, 0 }, { if side > 0 then 44 else 74, 0, side * -10 })
		s:cone("Fore" .. L, 1.4, 5.0, { 0, -2.6, 0 }, "brickDeep")
		s:cyl("Fore" .. L, 2.1, 0.44, { 0, -0.6, 0 }, "iron", { mat = "metal" })
		s:cyl("Fore" .. L, 2.7, 0.5, { 0, -2.4, 0 }, "iron", { mat = "metal" })
		s:cyl("Fore" .. L, 2.36, 0.14, { 0, -1.6, 0 }, "hot", { mat = "neon", d = 2, shadow = false })
		s:tri("Fore" .. L, { side * 0.7, -1.9, -0.8 }, { side * 0.7, -1.9, 0.8 }, { side * 1.7, 0.6, 0 }, 0.3, "iron", { mat = "metal" })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -3.0, 0 })

		s:bone("Leg" .. L, "Hips", { side * 1.5, -0.6, 0 })
		s:ball("Leg" .. L, { 2.5, 2.6, 2.6 }, { 0, -0.3, 0 }, "slagTop", { mat = "stone" })
		s:cyl("Leg" .. L, 1.3, 1.9, { 0, -1.9, 0 }, "hot", { mat = "neon" })
		s:tri("Leg" .. L, { -1.1, -0.5, -1.2 }, { 1.1, -0.5, -1.2 }, { 0, -2.7, -1.3 }, 0.32, "iron", { mat = "metal" })
		s:cone("Leg" .. L, 1.5, 3.2, { side * 0.06, -3.5, 0 }, "slag", { mat = "stone" })
		s:cyl("Leg" .. L, 2.4, 0.4, { side * 0.06, -3.1, 0 }, "ironEdge", { mat = "metal", d = 2 })
		s:bone("Foot" .. L, "Leg" .. L, { side * 0.1, -3.8, 0 })
		s:ball("Foot" .. L, { 2.6, 2.0, 2.8 }, { 0, 0.1, 0 }, "ironDeep", { mat = "metal" })
		for toe = -1, 1 do
			s:cone("Foot" .. L, 0.62, 2.3, { toe * 0.8, -0.28, -0.7 }, "iron", { mat = "metal", rot = { -100, toe * -14, 0 } })
		end
		s:box("Foot" .. L, { 2.4, 0.4, 2.6 }, { 0, -0.56, -0.1 }, "ironDeep", { mat = "metal", d = 2 })
	end)

	-- right hand: a fist of slag with glowing knuckles
	s:ball("HandR", { 2.5, 2.4, 2.5 }, { 0, -0.5, 0 }, "slag", { mat = "stone" })
	for i = -1, 1 do
		s:box("HandR", { 0.76, 1.1, 1.0 }, { i * 0.8, -1.3, -0.7 }, "slagTop", { mat = "stone", rot = { 20, 0, 0 } })
		s:cone("HandR", 0.26, 0.8, { i * 0.8, -1.1, -1.1 }, "glow", { mat = "neon", rot = { -76, 0, 0 }, d = 2, shadow = false })
	end
	s:ball("HandR", { 0.86, 1.6, 0.9 }, { -1.2, -0.5, -0.5 }, "slagTop", { mat = "stone", rot = { 20, 0, 24 } })
	-- left hand: glass-maker's tongs, big enough for a cart
	s:ball("HandL", { 2.0, 1.8, 2.0 }, { 0, -0.2, 0 }, "ironDeep", { mat = "metal" })
	for i, name in { "TongA", "TongB" } do
		local v = if i == 1 then 1 else -1
		s:bone(name, "HandL", { 0, -0.7, v * 0.3 }, { v * 8, 0, 0 })
		s:box(name, { 0.6, 2.7, 0.76 }, { 0, -0.95, v * 0.68 }, "iron", { mat = "metal", rot = { v * -35, 0, 0 } })
		s:box(name, { 0.5, 3.0, 0.66 }, { 0, -3.1, v * 0.8 }, "iron", { mat = "metal", rot = { v * 24, 0, 0 } })
		s:box(name, { 0.16, 2.2, 0.72 }, { 0, -3.3, v * 0.72 }, "hot", { mat = "neon", rot = { v * 24, 0, 0 }, d = 2, shadow = false })
		s:cone(name, 0.36, 1.4, { 0, -4.2, v * 0.3 }, "glow", { mat = "neon", rot = { 180 - v * 24, 0, 0 } })
	end
	s:cyl("HandL", 0.9, 2.2, { 0, -0.7, 0 }, "ironEdge", { mat = "metal", rot = { 0, 0, 90 }, d = 2 })

	s:trail("HandR", { 0, 0.6, 0 }, { 0, -1.9, 0 }, "FF9A3C")
	s:trail("TongA", { 0, -1.6, 1.4 }, { 0, -5, 0 }, "FF9A3C")
	s:socket("Hand", "HandR", { 0, -1.2, 0 })
	s:socket("Mouth", "Head", { 0, 0.1, -2.0 })
	s:socket("Top", "Crown", { 0, 2.2, 0 })
	s:socket("Claw", "HandL", { 0, -4.6, 0 })
	s:socket("Heart", "Chest", { 0, 2.2, -2.2 })

	-- ───── clips ─────
	local J = Moves.join
	local function jaw(open: number): any
		return { Jaw = { -open, 0, 0 } }
	end
	local function tongs(open: number): any
		return { TongA = { -open, 0, 0 }, TongB = { open, 0, 0 } }
	end
	-- a pose that trembles: the same pose twice, a little left and a little right
	local function shiver(pose: any, side: number, size: number): any
		local out = table.clone(pose)
		local hips, head = pose.Hips or { 0, 0, 0 }, pose.Head or { 0, 0, 0 }
		out.Hips = { hips[1], hips[2], hips[3] + side * size, (hips[4] or 0) + side * size * 0.05, hips[5] or 0, hips[6] or 0 }
		out.Head = { head[1], head[2] + side * size * 1.6, head[3] - side * size, head[4] or 0, head[5] or 0, head[6] or 0 }
		return out
	end

	-- warms his hands at his own mouth, and is still cold
	local warm = J(jaw(30), tongs(10), { Chest = { -6, 0, 0 }, Head = { -10, 0, 0 }, ArmR = { 72.5, 0, -30 }, ForeR = { -40, 0, 9 }, ArmL = { 68.5, 0, 17 }, ForeL = { -66, 0, 0 } })
	s:clip("idle", {
		length = 6.6, loop = true,
		waves = { { "Hips", "y", 0.12, 2.2 }, { "Chest", "rx", 2.6, 2.2, 0.2 }, { "ArmR", "rx", 3, 2.2, 0.3 }, { "ArmL", "rx", 3, 2.2, 0.4 }, { "Jaw", "rx", -3, 1.1 }, { "Crown", "rz", 1.5, 3.3 } },
		keys = Moves.poses({
			{ 0, {} }, { 1.2, {} }, { 1.9, warm, "back" }, { 2.2, shiver(J(warm, jaw(36)), 1, 2) }, { 2.5, shiver(J(warm, jaw(28)), -1, 2) }, { 2.8, shiver(J(warm, jaw(38)), 1, 2) }, { 3.1, shiver(J(warm, jaw(28)), -1, 2) }, { 3.4, shiver(J(warm, jaw(36)), 1, 2) }, { 3.8, J(warm, jaw(4)) },
			-- one big shiver from the crown to the boots
			{ 4.1, { Head = { 6, 0, 0 } } }, { 4.2, shiver({}, 1, 4) }, { 4.28, shiver({}, -1, 4) }, { 4.36, shiver({}, 1, 4) }, { 4.44, shiver({}, -1, 4) }, { 4.52, shiver({}, 1, 3) }, { 4.6, shiver({}, -1, 2) }, { 4.8, {} }, { 6.6, {} },
		}),
		faces = { { 0, "open" }, { 2.0, "happy" }, { 3.8, "open" }, { 4.15, "hurt" }, { 4.8, "open" } }, cues = { { 1.9, "breath" }, { 4.2, "clank" }, { 4.44, "clank" } },
	})
	Moves.walk(s, {
		time = 1.24, stride = 30, bob = 0.34, arms = 18, lean = 7, sway = 7, cue = "stomp",
		waves = { { "Jaw", "rx", -6, 0.62, 0.2 }, { "Crown", "rz", 3, 1.24, 0.3 }, { "TongA", "rx", -6, 0.62 }, { "TongB", "rx", 6, 0.62 } },
	})

	-- throws his head back, gargles fire, and pours a river out of his mouth
	local rear = J(jaw(8), tongs(6), { Hips = { 12, 0, 0, 0, 0.4, 0.9 }, Chest = { 24, 0, 0 }, Head = { 22, 0, 0 }, ArmR = { -34, 0, 34 }, ForeR = { 10, 0, 0 }, ArmL = { -34, 0, -34 }, ForeL = { -20, 0, 0 }, LegL = { -16, 0, -8 }, LegR = { 14, 0, 8 } })
	local pour = J(jaw(56), tongs(20), { Hips = { -20, 0, 0, 0, -2.1, -0.8 }, Chest = { -26, 0, 0 }, Head = { 28, 0, 0 }, ArmR = { 50.7, 0, -4 }, ForeR = { 24, 0, 0 }, ArmL = { 35.3, 0, 26 }, ForeL = { 30, 0, 0 }, LegL = { 44, 0, -16 }, LegR = { -12, 0, 16 }, FootL = { -20, 0, 0 }, FootR = { 30, 0, 0 } })
	local river: { any } = { { 0, {} }, { 0.3, J(rear, { Hips = { 8, 0, 0, 0, 0.2, 0.5 } }), "out" } }
	for i = 0, 6 do
		table.insert(river, { 0.4 + i * 0.1, shiver(J(rear, jaw(if i % 2 == 0 then 14 else 5)), if i % 2 == 0 then 1 else -1, 1.4) })
	end
	table.insert(river, { 1.07, J(rear, { Hips = { 15, 0, 0, 0, 0.6, 1.2 }, Head = { 28, 0, 0 } }) })
	table.insert(river, { 1.2, pour, "in" })
	for i = 1, 7 do
		table.insert(river, { 1.2 + i * 0.1, shiver(J(pour, jaw(if i % 2 == 0 then 58 else 48)), if i % 2 == 0 then 1 else -1, 1.6) })
	end
	table.insert(river, { 2.02, J(pour, jaw(-4), tongs(0), { Head = { 14, 0, 0 } }), "in" })
	table.insert(river, { 2.3, J(jaw(6), { Hips = { -6, 0, 0, 0, -0.4 }, Chest = { -8, 0, 0 }, Head = { 4, -18, 8 }, ArmR = { 70, 0, -34 }, ForeR = { 6, 0, 10 } }) })
	table.insert(river, { 2.75, {} })
	s:clip("attack1", {
		length = 2.8, hit = 1.2, keys = Moves.poses(river), faces = { { 0, "open" }, { 0.3, "blink" }, { 1.12, "angry" }, { 2.4, "open" } },
		cues = { { 0.3, "breath" }, { 1.2, "crash" }, { 2.02, "clang" } },
	})

	-- opens as wide as a door, then there is no door
	local gape = J(jaw(62), tongs(34), { Hips = { 8, 0, 0, 0, 0.3, 1.4 }, Chest = { 20, 0, 0 }, Head = { 20, 0, 0 }, ArmR = { 26, 0, 58 }, ForeR = { -10, 0, 0 }, ArmL = { 26, 0, -58 }, ForeL = { -30, 0, 0 }, LegL = { 20, 0, -8 }, LegR = { -20, 0, 8 } })
	local snap = J(jaw(-5), tongs(-6), { Hips = { -20, 0, 0, 0, -1, -2.4 }, Chest = { -34, 0, 0 }, Head = { 10, 0, 0, 0, 0, -0.8 }, ArmR = { 54, 0, -34 }, ForeR = { 20, 0, 0 }, ArmL = { 50, 0, 34 }, ForeL = { 0, 0, 0 }, LegL = { 46, 0, -10 }, LegR = { -40, 0, 10 }, FootR = { 40, 0, 0 }, FootL = { -24, 0, 0 } })
	local function hop(pose: any, up: number): any
		return J(pose, { Root = { 0, 0, 0, 0, up }, LegL = { 46, 0, -14 }, LegR = { 30, 0, 14 }, FootL = { 20, 0, 0 }, FootR = { 20, 0, 0 } })
	end
	local crouch = J(gape, jaw(40), { Hips = { -8, 0, 0, 0, -2.3, 0.8 }, Chest = { -8, 0, 0 }, LegL = { 60, 0, -16 }, LegR = { 60, 0, 16 }, FootL = { -34, 0, 0 }, FootR = { -34, 0, 0 } })
	-- and he brings the mouth to you: one jump, one bite
	local chew: { any } = {
		{ 0, {} }, { 0.26, J(gape, jaw(34)), "out" }, { 0.42, shiver(J(gape, jaw(46)), 1, 1.5) }, { 0.58, shiver(J(gape, jaw(54)), -1, 1.5) }, { 0.88, crouch, "in" },
		{ 1.14, hop(gape, 11.5), "out" }, { 1.37, hop(J(gape, { Chest = { -4, 0, 0 } }), 1.6), "in" }, { 1.4, snap, "in" }, { 1.48, J(snap, jaw(12), { Hips = { -14, 0, 0, 0, -0.5, -2.2 } }), "out" }, { 1.56, snap, "in" },
	}
	for i = 1, 5 do
		local side = if i % 2 == 0 then 1 else -1
		table.insert(chew, { 1.58 + i * 0.12, J(snap, { Head = { 10, side * 26, side * 10, 0, 0, -0.8 }, Chest = { -30, side * 10, 0 } }) })
	end
	table.insert(chew, { 2.4, J(jaw(10), { Hips = { 4, 0, 0, 0, 0, 0 }, Head = { 10, 0, 0 } }) })
	table.insert(chew, { 2.75, {} })
	s:clip("attack2", {
		length = 2.8, hit = 1.4, keys = Moves.poses(chew), faces = { { 0, "open" }, { 0.2, "angry" }, { 2.1, "happy" }, { 2.6, "open" } },
		cues = { { 0.3, "breath" }, { 0.9, "whoosh" }, { 1.4, "clang" }, { 1.56, "clank" }, { 1.72, "scrape" }, { 1.96, "scrape" } },
	})

	-- folds up around the fire until it is too much for him
	local hug = J(jaw(2), tongs(0), { Hips = { -8, 0, 0, 0, -1.5, 0.3 }, Chest = { -30, 0, 0 }, Head = { -24, 0, 0 }, ArmR = { 58, 0, -44 }, ForeR = { 30, 0, -10 }, ArmL = { 54, 0, 44 }, ForeL = { 0, 0, 10 }, LegL = { 46, 0, -16 }, LegR = { 46, 0, 16 }, FootL = { -30, 0, 0 }, FootR = { -30, 0, 0 } })
	local bellow = J(jaw(60), tongs(38), { Hips = { 6, 0, 0, 0, 0.5, -0.5 }, Chest = { 20, 0, 0 }, Head = { 2, 0, 0 }, ArmR = { 10, 0, 86 }, ForeR = { -20, 0, 20 }, ArmL = { 10, 0, -86 }, ForeL = { -50, 0, -20 }, LegL = { 22, 0, -20 }, LegR = { -14, 0, 20 }, Crown = { 10, 0, 0, 0, 0.4 } })
	local fire: { any } = { { 0, {} }, { 0.3, hug, "back" } }
	for i = 0, 7 do
		table.insert(fire, { 0.4 + i * 0.1, shiver(hug, if i % 2 == 0 then 1 else -1, 1 + i * 0.35) })
	end
	table.insert(fire, { 1.17, J(hug, { Hips = { -10, 0, 0, 0, -1.8, 0.5 } }) })
	table.insert(fire, { 1.3, bellow, "in" })
	for i = 1, 9 do
		-- the roar swings from right to left
		table.insert(fire, { 1.3 + i * 0.1, shiver(J(bellow, { Head = { 2, -34 + i * 7.5, 0 }, Chest = { 20 - i, -16 + i * 3.6, 0 } }), if i % 2 == 0 then 1 else -1, 2.4), "out" })
	end
	table.insert(fire, { 2.5, J(jaw(16), { Hips = { -4, 0, 0, 0, -0.3 }, Chest = { -6, 0, 0 }, Head = { -8, 0, 0 }, ArmL = { 0, 0, -10 }, ArmR = { 0, 0, 10 } }) })
	table.insert(fire, { 2.95, {} })
	s:clip("attack3", {
		length = 3, hit = 1.3, keys = Moves.poses(fire), faces = { { 0, "blink" }, { 1.24, "angry" }, { 2.5, "open" } },
		cues = { { 0.3, "clank" }, { 0.8, "breath" }, { 1.3, "scream" }, { 2.5, "clang" } },
	})

	-- jumps with both fists over his head and breaks the floor, then beats it left and right, half a second apart
	local high = J(jaw(30), tongs(16), { Hips = { 14, 0, 0, 0, 3.2, 0.4 }, Chest = { 24, 0, 0 }, Head = { 10, 0, 0 }, ArmR = { 131, 0, -4 }, ForeR = { -42, 0, 0 }, ArmL = { 131, 0, 6 }, ForeL = { -72, 0, 0 }, LegL = { 40, 0, -14 }, LegR = { 20, 0, 14 }, FootL = { 24, 0, 0 }, FootR = { 24, 0, 0 } })
	local slam = J(jaw(-4), tongs(-4), { Hips = { -24, 0, 0, 0, -2.3, -0.8 }, Chest = { -32, 0, 0 }, Head = { 22, 0, 0 }, ArmR = { 50.7, 0, -14.7 }, ForeR = { 30.5, 0, 0 }, ArmL = { 35.3, 0, 36.8 }, ForeL = { 45.3, 0, 0 }, LegL = { 66, 0, -20 }, LegR = { 66, 0, 20 }, FootL = { -30, 0, 0 }, FootR = { -30, 0, 0 } })
	local liftR = J(slam, jaw(24), { Hips = { -14, 0, -6, 0, -2, -0.6 }, Chest = { -20, -24, 0 }, ArmR = { 118, 0, 10 }, ForeR = { 10, 0, 0 } })
	local liftL = J(slam, jaw(24), tongs(20), { Hips = { -14, 0, 6, 0, -2, -0.6 }, Chest = { -20, 24, 0 }, ArmL = { 118, 0, -10 }, ForeL = { -20, 0, 0 } })
	local both = J(high, jaw(40), { Hips = { 6, 0, 0, 0, -0.6, 0.2 }, LegL = { 20, 0, -14 }, LegR = { 20, 0, 14 }, FootL = { 0, 0, 0 }, FootR = { 0, 0, 0 } })
	local pound: { any } = {
		{ 0, {} }, { 0.2, J(slam, jaw(6), { Hips = { -8, 0, 0, 0, -2.4, 0.4 }, Chest = { -20, 0, 0 }, ArmR = { -30, 0, 20 }, ForeR = { 0, 0, 0 }, ArmL = { -30, 0, -20 }, ForeL = { 64, 0, 0 } }), "out" },
		{ 0.5, J(high, { Hips = { 18, 0, 0, 0, 4, 0.6 } }), "out" }, { 0.7, J(high, { Hips = { 22, 0, 0, 0, 4.2, 0.7 }, Chest = { 28, 0, 0 } }) }, { 0.85, slam, "in" },
	}
	for i = 1, 5 do
		local at, up = 0.85 + i * 0.5, if i == 5 then both elseif i % 2 == 1 then liftR else liftL
		table.insert(pound, { at - 0.42, J(slam, jaw(20), { Hips = { -22, 0, 0, 0, -1.8, -0.7 } }), "out" })
		table.insert(pound, { at - 0.2, up, "out" })
		table.insert(pound, { at - 0.1, up })
		table.insert(pound, { at, slam, "in" })
	end
	table.insert(pound, { 3.7, shiver(slam, 1, 2) })
	table.insert(pound, { 4.15, {} })
	s:clip("attack4", {
		length = 4.2, hit = 1.15, keys = Moves.poses(pound), faces = { { 0, "angry" }, { 3.6, "blink" }, { 4, "open" } },
		cues = { { 0.4, "breath" }, { 0.85, "crash" }, { 1.35, "crash" }, { 1.85, "clang" }, { 2.35, "crash" }, { 2.85, "clang" }, { 3.35, "crash" } },
	})

	-- the door of the kiln: he folds up around all the heat of the room, lifts it over his head, and tears it open
	local door: { any } = { { 0, {} }, { 0.34, hug, "back" } }
	for i = 0, 11 do
		table.insert(door, { 0.44 + i * 0.1, shiver(J(hug, jaw(i * 0.8), { Hips = { -8 - 0.4 * i, 0, 0, 0, -1.5 - 0.06 * i, 0.3 } }), if i % 2 == 0 then 1 else -1, 0.6 + i * 0.28) })
	end
	table.insert(door, { 1.86, J(both, jaw(12), { Head = { 24, 0, 0 } }), "out" })
	for i = 0, 4 do
		table.insert(door, { 1.96 + i * 0.09, shiver(J(both, jaw(14 + i * 5), { Hips = { 8, 0, 0, 0, -0.5 + 0.1 * i, 0.3 }, Head = { 24, 0, 0 } }), if i % 2 == 0 then 1 else -1, 2.6) })
	end
	table.insert(door, { 2.5, J(bellow, { Hips = { 10, 0, 0, 0, 1, -0.4 } }), "in" })
	for i = 1, 9 do
		table.insert(door, { 2.5 + i * 0.1, shiver(J(bellow, { Hips = { 8, 0, 0, 0, 0.9 - 0.08 * i, -0.4 } }), if i % 2 == 0 then 1 else -1, 2.6) })
	end
	table.insert(door, { 3.75, J(jaw(14), { Hips = { -6, 0, 0, 0, -0.5 }, Chest = { -10, 0, 0 }, Head = { -10, 0, 0 } }) })
	table.insert(door, { 4.15, {} })
	s:clip("attack5", {
		length = 4.2, hit = 2.5, keys = Moves.poses(door), faces = { { 0, "blink" }, { 1.5, "hurt" }, { 2.4, "angry" }, { 3.8, "open" } },
		cues = { { 0.34, "clank" }, { 0.8, "breath" }, { 1.3, "breath" }, { 1.86, "scrape" }, { 2.5, "scream" }, { 3.75, "clang" } },
	})
	-- burnt out: down on both fists, the jaw hangs open, and every breath rattles
	local function pant(k: number): any
		return J(slam, jaw(34 + 16 * k), tongs(6), { Hips = { -20 + 4 * k, 0, 0, 0, -2.5 + 0.4 * k, -0.7 }, Chest = { -34 + 12 * k, 0, 0 }, Head = { -14 + 16 * k, 0, 6 - 10 * k } })
	end
	s:clip("tired", {
		length = 2.5, fade = 0.06,
		keys = Moves.poses({
			{ 0, {} }, { 0.12, J(jaw(30), { Hips = { 8, 0, 0, 0, 0.2, 0.6 }, Chest = { 12, 0, 0 }, ArmR = { 40, 0, 30 }, ArmL = { 40, 0, -30 } }), "out" }, { 0.34, pant(0), "in" }, { 0.46, pant(0.5), "out" }, { 0.56, pant(0.1) },
			{ 0.84, pant(1) }, { 1.12, pant(0) }, { 1.42, pant(1) }, { 1.72, pant(0) }, { 1.9, shiver(pant(0.2), 1, 3) }, { 2.0, shiver(pant(0.3), -1, 3) }, { 2.22, J(jaw(4), { Hips = { 4, 0, 0, 0, -0.4 }, Chest = { 6, 0, 0 }, ArmR = { 20, 0, 24 }, ArmL = { 20, 0, -24 } }), "back" }, { 2.48, {} },
		}),
		faces = { { 0, "hurt" }, { 0.6, "blink" }, { 2.05, "angry" }, { 2.4, "open" } }, cues = { { 0.34, "crash" }, { 0.8, "breath" }, { 1.4, "breath" }, { 2.22, "clang" } },
	})

	-- a cold heap of slag. A spark. Then the whole furnace
	local heap = J(jaw(0), tongs(0), { Hips = { -14, 0, 0, 0, -3.6, 0.6 }, Chest = { -44, 0, 0 }, Head = { -34, 0, 0, 0, -0.4, 0.5 }, ArmR = { 50, 0, -40 }, ForeR = { 50, 0, -10 }, ArmL = { 46, 0, 40 }, ForeL = { 20, 0, 10 }, LegL = { 84, 0, -26 }, LegR = { 84, 0, 26 }, FootL = { -60, 0, 0 }, FootR = { -60, 0, 0 } })
	s:clip("intro", {
		length = 4.2, fade = 0,
		keys = Moves.poses({
			{ 0, heap }, { 0.8, heap }, { 0.88, shiver(heap, 1, 3), "out" }, { 1.0, heap }, { 1.3, heap }, { 1.36, shiver(heap, -1, 4), "out" }, { 1.44, shiver(heap, 1, 4) }, { 1.55, heap },
			{ 1.8, J(heap, jaw(20), { Head = { 10, 0, 0 }, Hips = { -14, 0, 0, 0, -3.3, 0.6 } }), "back" }, { 2.0, J(heap, jaw(16), { Head = { 14, 0, 0 }, Hips = { -14, 0, 0, 0, -3.2, 0.6 } }) }, { 2.5, J(slam, { Hips = { -20, 0, 0, 0, -2.1, 0 } }) }, { 2.62, J(slam, { Hips = { -22, 0, 0, 0, -2.3, 0 } }) },
			{ 2.8, bellow, "in" }, { 2.95, shiver(bellow, 1, 2) }, { 3.05, shiver(bellow, -1, 2) }, { 3.15, shiver(bellow, 1, 2) }, { 3.25, shiver(bellow, -1, 2) }, { 3.35, shiver(bellow, 1, 2) }, { 3.7, J(jaw(-3), { Hips = { -4, 0, 0, 0, -0.3 }, Chest = { -6, 0, 0 } }), "in" }, { 4.15, {} },
		}),
		faces = { { 0, "blink" }, { 1.78, "open" }, { 2.74, "angry" }, { 3.8, "open" } }, cues = { { 0.88, "crack" }, { 1.36, "crack" }, { 1.8, "scrape" }, { 2.5, "stomp" }, { 2.8, "scream" }, { 3.7, "clang" } },
	})
	-- hammers on his own hoops until the seams glow
	local function beat(side: number): any
		local fist = if side > 0 then { ArmR = { 60, 0, -50 }, ForeR = { 20, 0, -20 }, ArmL = { 30, 0, -50 }, ForeL = { 10, 0, 0 } } else { ArmL = { 56, 0, 46 }, ForeL = { 0, 0, 20 }, ArmR = { 30, 0, 50 }, ForeR = { 30, 0, 0 } }
		return J(jaw(10), fist, { Hips = { 0, 0, 0, 0, -0.3 }, Chest = { -4, side * 14, 0 }, Head = { 4, side * -10, 0 } })
	end
	s:clip("roar", {
		length = 2.5,
		keys = Moves.poses({
			{ 0, {} }, { 0.16, J(beat(1), { ArmR = { 40, 0, 40 } }), "out" }, { 0.26, beat(1), "in" }, { 0.4, J(beat(-1), { ArmL = { 40, 0, -40 } }), "out" }, { 0.5, beat(-1), "in" }, { 0.72, J(hug, { Hips = { -4, 0, 0, 0, -0.9, 0.2 } }), "out" }, { 0.84, bellow, "in" },
			{ 0.95, shiver(bellow, 1, 2.6) }, { 1.05, shiver(bellow, -1, 2.6) }, { 1.15, shiver(bellow, 1, 2.6) }, { 1.25, shiver(bellow, -1, 2.6) }, { 1.35, shiver(bellow, 1, 2.6) }, { 1.45, shiver(bellow, -1, 2.6) }, { 1.55, shiver(bellow, 1, 2.6) }, { 1.65, shiver(bellow, -1, 2.6) }, { 2.0, jaw(-3), "in" }, { 2.4, {} },
		}),
		faces = { { 0, "angry" }, { 2.1, "open" } }, cues = { { 0.26, "clang" }, { 0.5, "clang" }, { 0.84, "scream" }, { 2.0, "clank" } },
	})
	-- the jaw comes off its hook; he knocks it back in with his fist
	local hang = J(jaw(44), { Jaw = { -44, 0, 14, 0, -0.5, 0 }, Head = { -6, 10, -8 }, Hips = { 2, 0, 0, 0, -0.1, 0.7 } })
	s:clip("stagger", {
		length = 1.3, fade = 0.03,
		keys = Moves.poses({
			{ 0, {} }, { 0.1, J(jaw(50), tongs(30), { Jaw = { -50, 0, 18, 0, -0.5, 0 }, Hips = { 10, 0, 5, 0, 0.2, 0.9 }, Chest = { 22, 20, 0 }, Head = { 26, 26, 12 }, ArmR = { 40, 0, 50 }, ArmL = { 20, 0, -60 }, LegL = { 22, 0, -8 }, LegR = { -24, 0, 8 } }), "out" }, { 0.36, hang }, { 0.52, J(hang, { Head = { -4, -8, 6 } }) },
			{ 0.68, J(hang, { ArmR = { 20, 0, 40 }, ForeR = { 30, 0, 0 } }) }, { 0.8, J(jaw(-4), { ArmR = { 86, 0, -40 }, ForeR = { 34, 0, 0 }, Head = { 14, 8, 6 }, Hips = { 0, 0, 0, 0, 0, 0.4 } }), "in" }, { 0.95, J(jaw(4), { ArmR = { 50, 0, -10 }, Head = { -4, 0, 0 } }) }, { 1.25, {} },
		}),
		faces = { { 0, "hurt" }, { 0.8, "blink" }, { 1.0, "angry" }, { 1.2, "open" } }, cues = { { 0.06, "clank" }, { 0.8, "clang" } },
	})
	-- goes cold. He holds out a hand for warmth, stops in the middle of it, and the jaw falls off
	local beg = J(jaw(12), tongs(4), { Hips = { -4, 0, 0, 0, -3.2, 0.4 }, Chest = { -16, 0, 0 }, Head = { 12, 0, 0 }, ArmR = { 78, 0, 4 }, ForeR = { -30, 0, 0 }, ArmL = { 26, 0, 8 }, ForeL = { 18, 0, 0 }, LegL = { 70, 0, -20 }, LegR = { -62, 0, 14 }, FootL = { -56, 0, 0 }, FootR = { 60, 0, 0 } })
	local cold = J(beg, { Head = { -20, 0, 10 }, Jaw = { -12, 0, 0, 0, -0.3, 0 }, Chest = { -20, 0, 0 } })
	s:clip("fall", {
		length = 3.8, hold = true,
		keys = Moves.poses({
			{ 0, {} }, { 0.14, J(jaw(40), { Hips = { 8, 0, 0, 0, 0, 0.6 }, Chest = { 18, 0, 0 }, Head = { 20, 0, 0 }, ArmL = { 30, 0, -40 }, ArmR = { 30, 0, 40 } }), "out" }, { 0.5, J(warm, jaw(20)) }, { 0.6, shiver(warm, 1, 4) }, { 0.7, shiver(warm, -1, 4) }, { 0.8, shiver(warm, 1, 4) }, { 0.9, shiver(warm, -1, 3) },
			{ 1.2, J(beg, { ArmR = { 40, 0, 0 } }), "in" }, { 1.32, J(beg, { ArmR = { 44, 0, 0 }, Hips = { -4, 0, 0, 0, -2.9, 0.4 } }), "out" }, { 1.42, J(beg, { ArmR = { 48, 0, 0 } }), "in" },
			-- slower and slower, in small stiff steps
			{ 1.7, J(beg, { ArmR = { 64, 0, 2 } }), "out" }, { 1.9, J(beg, { ArmR = { 64, 0, 2 } }) }, { 2.0, J(beg, { ArmR = { 73, 0, 3 } }), "out" }, { 2.25, J(beg, { ArmR = { 73, 0, 3 } }) }, { 2.32, beg, "out" }, { 2.75, beg }, { 2.8, J(cold, { Head = { 2, 0, 6 } }), "out" }, { 2.95, cold },
			{ 3.2, J(cold, { Jaw = { -30, 10, 20, 0, -4.6, -1.6 } }), "fall" }, { 3.3, J(cold, { Jaw = { -14, 16, 8, 0, -4.1, -2.1 } }), "out" }, { 3.42, J(cold, { Jaw = { -24, 20, 14, 0, -4.7, -2.4 } }), "in" }, { 3.8, J(cold, { Jaw = { -24, 20, 14, 0, -4.7, -2.4 } }) },
		}),
		faces = { { 0, "hurt" }, { 1.4, "open" }, { 2.75, "blink" } },
		cues = { { 0.05, "clank" }, { 0.6, "clank" }, { 0.8, "clank" }, { 1.2, "crash" }, { 1.7, "scrape" }, { 2.0, "scrape" }, { 2.32, "scrape" }, { 2.8, "crack" }, { 3.2, "clang" }, { 3.42, "clank" } },
	})
	Moves.settle(s)

	-- ───── aura: sparks climb off his back, glass drips from the beard and burns small holes in the floor ─────
	s:aura(function(d, t, c)
		local p = c.power
		local back = c.bone("Chest")
		for i = 1, if c.low then 6 else 14 do
			local age = (t * (0.4 + 0.02 * i) + i * 0.137) % 1
			local at = back * CFrame.new(math.sin(i * 2.4) * 4, 3 + (i % 4), 1 + math.cos(i * 1.7) * 2)
			d:ball(at.Position + Vector3.new(math.sin(t * 1.6 + i) * 0.9, age * 7, 0), 0.34 * (1 - age), if i % 3 == 0 then EMBER else FIRE, p * (1 - age * age))
		end
		local top = c.socket("Top").Position
		for i = 1, if c.low then 2 else 5 do
			local age = (t * 0.42 + i * 0.2) % 1
			d:ball(top + Vector3.new(math.sin(i * 2 + t * 0.4) * age, age * 6 - 0.8, age * 1.6), 1 + 2.4 * age, SMOKE:Lerp(FIRE, math.max(0, 0.7 - age * 2.6)), 0.75 * (1 - age) * p, "smooth")
		end
		for i = 1, 3 do
			local age = (t * 0.7 + i / 3) % 1
			local from = (c.bone("Beard") * CFrame.new((i - 2) * 0.8, -2.2, 0)).Position
			local low = c.root.Position.Y + 0.15
			if age < 0.4 then
				local x = age / 0.4
				d:ball(CFrame.new(from.X, from.Y + (low - from.Y) * x * x, from.Z), Vector3.new(0.3, 0.6, 0.3), EMBER, p)
			else
				local x = (age - 0.4) / 0.6
				d:disc(CFrame.new(from.X, low, from.Z), 0.5 + 0.9 * x, FIRE, (1 - x) * p, 360)
			end
		end
		-- the floor cracks where he stands
		for i = 1, if c.low then 4 else 8 do
			local turn = c.root * CFrame.new(0, 0.1, 0) * CFrame.Angles(0, i * 0.785 + 0.3, 0)
			local glow = p * (0.55 + 0.35 * math.sin(t * 2.4 + i * 1.9))
			d:box(turn * CFrame.new(0.25, 0, -3.6) * CFrame.Angles(0, 0.3, 0), Vector3.new(0.22, 0.06, 2.4), FIRE, glow)
			d:box(turn * CFrame.new(-0.05, 0, -5.4) * CFrame.Angles(0, -0.5, 0), Vector3.new(0.14, 0.06, 1.7), EMBER, glow * 0.8)
		end
		d:light(c.socket("Mouth").Position, FIRE, 16, (0.24 + 0.08 * math.sin(t * 7)) * p)
	end)
end
