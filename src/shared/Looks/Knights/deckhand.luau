--!strict
-- Deckhand: an old sailor who has waited on the pier for so long that barnacles grew on his boots and a gull moved in on his hat.
-- Habit: leans out as far as he can to look for the ship, and sighs. The gull always looks the other way.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)
local Human = require(script.Parent.Parts.human)

-- The rope: out 0 = a coil in the hand, 1 = straight. turn = angle to the forearm, lag = how far the end trails behind.
local function rope(out: number, turn: number, lag: number): any
	local pose: any = { Rope1 = { 134 * out + turn, 0, lag }, Hook = { -126 * out, 0, lag } }
	for i = 2, 5 do
		pose["Rope" .. i] = { -72 * out, 0, lag }
	end
	return pose
end

local WATER, FOAM = Color3.fromHex("2C7EA6"), Color3.fromHex("8CC4D6")

return function(s: Kit.Builder)
	s:palette({
		skin = "A47A60", shade = "5E4034", fold = "85604C", coat = "232D47", coatDeep = "141A2B", wine = "6E1E28", linen = "85786A", linenDeep = "4A423E", salt = "9AA6A8", saltDeep = "626E76",
		rope = "8A7350", ropeDeep = "5E4C34", cork = "86643F", corkDeep = "5A4029", iron = "3A3D42", edge = "666B74", brass = "8F6638", leather = "3B2A26", leatherDeep = "241A1A",
		kelp = "2C4436", eye = "8FBFCC", glow = "4E9DB4", ink = "17131C", parch = "B9A984", wing = "4B545E",
	})
	s.info.height = 5.8

	s:bone("Hips", "Root", { 0, 2.3, 0 })
	s:bone("Chest", "Hips", { 0, 0.58, 0 })
	s:bone("Neck", "Chest", { 0, 0.98, -0.04 })
	s:bone("Head", "Neck", { 0, 0.05, -0.09 })

	-- a striped shirt under a tarred storm coat with a double cape
	s:ball("Hips", { 0.94, 0.74, 0.78 }, { 0, 0.02, 0 }, "coatDeep")
	s:ball("Chest", { 1.0, 1.24, 0.72 }, { 0, 0.26, -0.03 }, "linen")
	s:ball("Chest", { 1.22, 1.14, 0.8 }, { 0, 0.42, 0.1 }, "coat")
	for i = 0, 2 do
		s:box("Chest", { 0.42 - i * 0.05, 0.07, 0.1 }, { 0, 0.6 - i * 0.19, -0.37 }, "coatDeep", { d = if i == 1 then 1 else 2, shadow = false })
	end
	s:mirror(function(side)
		s:tri("Chest", { side * 0.6, 0.94, -0.14 }, { side * 0.14, 0.92, -0.36 }, { side * 0.16, -0.12, -0.44 }, 0.1, "coat")
		s:tri("Chest", { side * 0.6, 0.94, -0.14 }, { side * 0.52, -0.1, -0.2 }, { side * 0.16, -0.12, -0.44 }, 0.09, "coat")
		-- turned up collar
		s:tri("Chest", { side * 0.12, 0.88, -0.36 }, { side * 0.46, 0.96, -0.1 }, { side * 0.44, 1.38, -0.06 }, 0.08, "wine")
		s:tri("Chest", { side * 0.46, 0.94, -0.1 }, { side * 0.2, 0.98, 0.34 }, { side * 0.42, 1.42, 0.12 }, 0.08, "coatDeep")
		-- cape, upper layer
		s:tri("Chest", { side * 0.14, 1.0, -0.36 }, { side * 0.88, 0.7, -0.12 }, { side * 0.5, 0.26, -0.52 }, 0.09, "coatDeep")
		s:tri("Chest", { side * 0.14, 1.04, 0.3 }, { side * 0.88, 0.7, -0.12 }, { side * 0.74, 0.12, 0.5 }, 0.09, "coatDeep")
		s:tri("Chest", { 0, 1.04, 0.36 }, { side * 0.74, 0.12, 0.5 }, { side * 0.06, -0.16, 0.62 }, 0.09, "coatDeep")
		-- and the longer one under it
		s:tri("Chest", { side * 0.7, 0.4, 0.4 }, { side * 0.04, 0.3, 0.52 }, { side * 0.42, -0.5, 0.68 }, 0.08, "coat", { d = 2 })
		s:box("Chest", { 0.12, 0.12, 0.08 }, { side * 0.17, 0.9, -0.42 }, "brass", { mat = "metal", rot = { 0, 0, 45 }, d = 2 })
	end)

	-- a life belt of cork blocks, in case the tide comes back
	s:bone("Ring", "Hips", { 0, 0.4, 0 }, { 7, 0, -6 })
	for i = 0, 8 do
		local a = math.rad(i * 40 + 20)
		s:box("Ring", { 0.4, 0.56, 0.18 }, { 0.62 * math.sin(a), 0, 0.58 * math.cos(a) }, if i % 3 == 1 then "wine" elseif i % 2 == 0 then "cork" else "corkDeep", { rot = { 0, i * 40 + 20, 0 } })
	end
	s:cyl("Ring", 1.46, 0.07, { 0, 0.15, 0 }, "ropeDeep")
	s:cyl("Ring", 1.46, 0.07, { 0, -0.16, 0 }, "ropeDeep")
	s:cyl("Ring", 0.3, 0.12, { 0, 0, -0.7 }, "iron", { mat = "metal", rot = { 90, 0, 0 }, d = 2 })
	s:sway({ "Ring" }, { stiff = 120, damp = 7, lift = 6, wind = 0 })

	s:mirror(function(side, L)
		local big = side > 0
		s:bone("Arm" .. L, "Chest", { side * 0.64, 0.72, 0 }, { 6, 0, side * 18 })
		s:ball("Arm" .. L, { 0.56, 0.54, 0.58 }, { side * 0.02, 0.02, 0 }, "coat")
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.04, -0.72, 0 } }, 0.4, 0.38, "coat")
		s:cyl("Arm" .. L, 0.46, 0.18, { side * 0.04, -0.62, 0 }, "linen", { d = 2 })
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -0.72, 0 }, { if big then 74 else 24, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.6, 0 } }, 0.28, 0.27, "skin")
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.72, 0 })
		s:ball("Hand" .. L, { 0.34, 0.4, 0.36 }, { 0, 0, 0 }, if big then "leather" else "skin")
		s:ball("Hand" .. L, { 0.13, 0.26, 0.13 }, { side * -0.16, 0.02, -0.09 }, if big then "leather" else "skin", { rot = { 20, 0, side * 30 }, d = 3 })
		-- tall sea boots, older than the pier
		s:bone("Leg" .. L, "Hips", { side * 0.27, -0.04, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { 0, -0.9, -0.03 } }, 0.48, 0.38, "coatDeep")
		s:tube("Leg" .. L, { { 0, -0.86, -0.03 }, { 0, -1.92, 0.02 } }, 0.46, 0.34, "leather")
		s:cyl("Leg" .. L, 0.58, 0.22, { 0, -0.84, -0.03 }, "leatherDeep", { rot = { -8, 0, side * 4 } })
		s:tri("Leg" .. L, { side * -0.1, 0.18, -0.42 }, { side * 0.32, 0.18, -0.2 }, { side * 0.3, -1.12, -0.34 }, 0.08, "coat")
		s:tri("Leg" .. L, { side * -0.1, 0.18, -0.42 }, { side * 0.3, -1.12, -0.34 }, { side * -0.02, -0.86, -0.42 }, 0.07, "coat", { d = 2 })
		s:bone("Foot" .. L, "Leg" .. L, { 0, -1.98, 0 })
		s:ball("Foot" .. L, { 0.38, 0.36, 0.46 }, { 0, -0.04, 0 }, "leather")
		s:ball("Foot" .. L, { 0.4, 0.32, 0.72 }, { 0, -0.13, -0.28 }, "leather")
		s:box("Foot" .. L, { 0.38, 0.08, 0.92 }, { 0, -0.24, -0.16 }, "leatherDeep", { d = 2 })
		-- coat tails, heavy with salt
		local tail = s:chain("Tail" .. L, "Hips", 2, { side * 0.3, 0.22, 0.34 }, { 0, -0.86, 0 }, { -9, side * 14, side * 5 })
		s:box(tail[1], { 0.62, 0.92, 0.08 }, { 0, -0.42, 0 }, "coat")
		s:tri(tail[2], { -0.31, 0.04, 0 }, { 0.31, 0.04, 0 }, { side * 0.3, -0.92, 0 }, 0.08, "coatDeep")
		s:tri(tail[2], { -0.31, 0.04, 0 }, { side * -0.04, 0.04, 0 }, { side * -0.2, -0.62, 0 }, 0.08, "coat")
		s:sway(tail, { stiff = 60, damp = 6, lift = 46, wind = 5 })
	end)

	-- rope burnt into the throwing arm, an iron cuff, one stroke on the other arm for every week on the pier
	for i = 0, 2 do
		s:cyl("ForeR", 0.36, 0.1, { 0, -0.12 - i * 0.13, 0 }, if i == 1 then "ropeDeep" else "rope", { rot = { 6 - i * 6, 0, 8 }, d = if i == 1 then 1 else 2 })
	end
	s:cyl("ForeR", 0.4, 0.16, { 0, -0.52, 0 }, "iron", { mat = "metal" })
	s:cone("ForeR", 0.09, 0.3, { 0.18, -0.52, 0 }, "edge", { mat = "metal", rot = { 0, 0, -90 }, d = 2 })
	for i = 0, 3 do
		s:box("ForeL", { 0.03, 0.18, 0.04 }, { -0.09 + i * 0.06, -0.32, -0.13 }, "ink", { rot = { 0, 0, if i == 3 then 24 else 0 }, d = 3, shadow = false })
	end
	-- barnacles
	for i, p in { { "ArmR", 0.12, 0.24, -0.1, 0.13 }, { "ArmR", 0.24, 0.14, 0.14, 0.1 }, { "LegL", -0.18, -1.36, -0.12, 0.11 }, { "LegL", 0.04, -1.6, -0.18, 0.09 }, { "LegR", 0.18, -1.52, -0.08, 0.12 }, { "LegR", -0.04, -1.26, -0.2, 0.08 } } :: { { any } } do
		local x, z = p[2], p[4]
		s:cone(p[1], p[5], p[5] * 1.5, { x, p[3], z }, "saltDeep", { rot = if p[1] == "ArmR" then { 0, 0, -30 } else { 76, math.deg(math.atan2(x, z)), 0 }, d = if i % 2 == 1 then 2 else 3 })
	end
	-- kelp on the belt
	for i, p in { { -0.44, 0.02, -0.44, -0.62 }, { 0.5, 0.0, -0.36, -0.46 }, { 0.62, 0, 0.16, -0.7 } } do
		s:tri("Ring", { p[1] - 0.07, p[2], p[3] }, { p[1] + 0.07, p[2], p[3] - 0.02 }, { p[1] + 0.05 * i, p[4], p[3] - 0.08 }, 0.05, "kelp", { d = if i == 1 then 1 else 2, shadow = false })
	end

	-- a gaunt old face
	s:cyl("Neck", 0.32, 0.4, { 0, 0.02, -0.02 }, "shade", { d = 2 })
	Human.head(s, 0.94, { skin = "skin", shade = "shade", eye = "eye", brow = "salt", jaw = 0.86, tilt = 4, open = 0.88, on = "full" })
	s:mirror(function(side)
		s:ball("Head", { 0.07, 0.24, 0.1 }, { side * 0.28, 0.32, -0.33 }, "fold", { rot = { 0, side * -40, side * 14 }, d = 2, shadow = false, line = false, on = "full" })
		-- whiskers from the ears down, moustache over the mouth
		s:tri("Head", { side * 0.4, 0.5, 0.0 }, { side * 0.35, 0.26, -0.24 }, { side * 0.4, -0.16, -0.14 }, 0.1, "salt", { line = false })
		s:tri("Head", { side * 0.02, 0.3, -0.49 }, { side * 0.03, 0.2, -0.48 }, { side * 0.36, -0.06, -0.36 }, 0.08, "salt", { line = false, shadow = false })
		-- wet strands under the hat
		s:tri("Head", { side * 0.42, 0.76, 0.04 }, { side * 0.36, 0.7, 0.34 }, { side * 0.52, -0.1, 0.2 }, 0.07, "saltDeep", { line = false })
		s:tri("Head", { side * 0.36, 0.72, 0.28 }, { side * 0.04, 0.7, 0.44 }, { side * 0.24, -0.26, 0.4 }, 0.07, "salt", { line = false, d = 2 })
	end)
	s:mask("Head", { 0.8, 0.94, 0.5 }, { 0, 0.46, -0.24 }, { glow = "glow", drop = 0 })

	-- the beard: long salt-grey locks tied with tarred rope, down to his thighs
	s:bone("Beard", "Head", { 0, 0.16, -0.32 })
	s:tri("Beard", { -0.3, 0.05, 0.06 }, { 0.3, 0.05, 0.06 }, { 0.02, -0.72, -0.14 }, 0.17, "salt", { line = false })
	s:mirror(function(side)
		s:tri("Beard", { side * 0.33, 0.16, 0.14 }, { side * 0.08, -0.04, -0.08 }, { side * 0.25, -0.62, 0.0 }, 0.13, if side < 0 then "salt" else "saltDeep", { line = false })
	end)
	s:bone("Beard2", "Beard", { 0, -0.3, -0.12 }, { 10, 0, 0 })
	s:tri("Beard2", { -0.23, 0.2, 0.02 }, { 0.23, 0.2, 0.02 }, { 0.04, -0.98, -0.04 }, 0.15, "salt", { line = false })
	s:mirror(function(side)
		s:tri("Beard2", { side * 0.28, 0.14, 0.06 }, { side * 0.07, 0.1, -0.07 }, { side * 0.21, -0.84, -0.02 }, 0.1, if side > 0 then "salt" else "saltDeep", { line = false })
	end)
	s:bone("Beard3", "Beard2", { 0, -0.62, 0 }, { -8, 0, 0 })
	s:cyl("Beard3", 0.36, 0.13, { 0, 0.04, 0 }, "ropeDeep")
	s:tri("Beard3", { -0.17, 0.02, 0 }, { 0.17, 0.02, 0 }, { -0.03, -0.92, 0 }, 0.13, "salt", { line = false })
	s:tri("Beard3", { -0.2, 0, -0.04 }, { 0.02, 0, -0.08 }, { -0.18, -0.68, -0.04 }, 0.08, "saltDeep", { line = false, d = 2 })
	s:bone("Beard4", "Beard3", { 0, -0.54, 0 })
	s:cyl("Beard4", 0.23, 0.11, { 0, 0.02, 0 }, "wine", { d = 2 })
	s:tri("Beard4", { -0.12, 0, 0 }, { 0.12, 0, 0 }, { 0.16, -0.7, 0 }, 0.1, "salt", { line = false })
	s:tri("Beard4", { -0.13, 0, 0.02 }, { 0.05, 0, 0.02 }, { -0.14, -0.46, 0 }, 0.08, "saltDeep", { line = false, d = 2 })
	s:sway({ "Beard2", "Beard3", "Beard4" }, { stiff = 46, damp = 5, lift = 26, wind = 6 })

	-- a tarred storm hat with a nest of driftwood, his ticket, and the gull
	s:bone("Hat", "Head", { 0, 0.86, 0.04 }, { -6, 0, 8 })
	s:cyl("Hat", 0.94, 0.3, { 0, 0.04, 0.02 }, "coatDeep")
	s:ball("Hat", { 0.94, 0.4, 0.94 }, { 0, 0.18, 0.02 }, "coatDeep")
	s:cyl("Hat", 1.5, 0.07, { 0, -0.05, 0.06 }, "coat", { rot = { -7, 0, 0 } })
	s:cyl("Hat", 0.98, 0.1, { 0, 0.03, 0.02 }, "ropeDeep", { d = 2 })
	s:mirror(function(side)
		s:tri("Hat", { side * 0.68, -0.06, 0.24 }, { side * 0.02, -0.12, 0.78 }, { side * 0.42, -0.66, 0.6 }, 0.07, "coat")
		s:tri("Hat", { side * 0.02, -0.12, 0.78 }, { side * 0.42, -0.66, 0.6 }, { side * 0.02, -0.74, 0.72 }, 0.07, "coatDeep", { d = 2 })
	end)
	s:box("Hat", { 0.28, 0.42, 0.04 }, { -0.34, 0.16, -0.38 }, "parch", { rot = { 8, 40, 12 }, d = 2 })
	for i = 0, 1 do
		s:box("Hat", { 0.17, 0.03, 0.05 }, { -0.35, 0.22 - i * 0.1, -0.395 }, "ink", { rot = { 8, 40, 12 }, d = 3, shadow = false })
	end
	for i = 0, 6 do
		local turn = i * 51
		s:cyl("Hat", 0.12, 0.72, { 0.36 * math.sin(math.rad(turn)), 0.4 + 0.05 * (i % 2), 0.02 + 0.36 * math.cos(math.rad(turn)) }, if i % 3 == 0 then "ropeDeep" else "leather", { rot = { 0, turn + 8, 90 + (if i % 2 == 0 then 18 else -15) }, d = if i % 2 == 0 then 1 else 2 })
	end
	s:bone("Gull", "Hat", { 0, 0.44, 0.02 }, { 0, -26, -8 })
	s:ball("Gull", { 0.44, 0.42, 0.86 }, { 0, 0.22, 0.04 }, "salt", { rot = { 16, 0, 0 } })
	s:tri("Gull", { -0.14, 0.16, 0.3 }, { 0.14, 0.16, 0.3 }, { 0, 0.08, 0.86 }, 0.07, "wing", { d = 2 })
	s:mirror(function(side, L)
		s:bone("Wing" .. L, "Gull", { side * 0.2, 0.38, -0.06 }, { 8, side * 6, side * 6 })
		s:tri("Wing" .. L, { side * 0.03, 0.03, -0.18 }, { side * 0.05, -0.4, 0.1 }, { side * 0.02, -0.12, 0.92 }, 0.07, "wing")
		s:tri("Wing" .. L, { side * 0.05, 0.02, -0.14 }, { side * 0.07, -0.24, 0.04 }, { side * 0.05, -0.04, 0.5 }, 0.06, "saltDeep", { d = 2 })
	end)
	s:bone("Beak", "Gull", { 0, 0.38, -0.28 })
	s:ball("Beak", { 0.3, 0.32, 0.36 }, { 0, 0.14, -0.04 }, "salt")
	s:cone("Beak", 0.08, 0.34, { 0, 0.11, -0.18 }, "brass", { rot = { -98, 0, 0 } })
	s:cone("Beak", 0.045, 0.14, { 0, 0.08, -0.42 }, "ink", { rot = { -120, 0, 0 }, d = 3, shadow = false })
	s:mirror(function(side)
		s:ball("Beak", { 0.05, 0.08, 0.1 }, { side * 0.135, 0.17, -0.1 }, "ink", { d = 2, shadow = false })
		s:box("Beak", { 0.04, 0.03, 0.16 }, { side * 0.14, 0.225, -0.1 }, "wing", { rot = { 16, 0, 0 }, d = 3, shadow = false })
	end)

	-- a coil of rope in the hand, a cargo hook at the end of it
	for i = 1, 5 do
		local name = "Rope" .. i
		s:bone(name, if i == 1 then "HandR" else "Rope" .. (i - 1), if i == 1 then { 0, 0, 0 } else { 0, -0.9, 0 }, { if i == 1 then -134 else 72, 0, 0 })
		s:cyl(name, 0.14, 0.98, { 0, -0.45, 0 }, if i % 2 == 0 then "ropeDeep" else "rope")
	end
	s:bone("Hook", "Rope5", { 0, -0.9, 0 }, { 126, 0, 0 })
	s:cyl("Hook", 0.34, 0.14, { 0, -0.08, 0 }, "edge", { mat = "metal", rot = { 90, 0, 0 } })
	s:cyl("Hook", 0.36, 0.28, { 0, -0.36, 0 }, "iron", { mat = "metal", d = 2 })
	s:curve("Hook", { { 0, -0.3, 0, 0.24 }, { 0, -0.94, 0.16, 0.28 }, { 0, -1.5, -0.1, 0.34 }, { 0, -1.56, -0.68, 0.3 }, { 0, -1.14, -0.98, 0.18 } }, 6, "iron", { mat = "metal" })
	s:tri("Hook", { 0, -0.7, 0.24 }, { 0, -1.2, 0.2 }, { 0, -1.0, 0.72 }, 0.12, "edge", { mat = "metal" })
	s:cone("Hook", 0.13, 0.62, { 0, -1.16, -0.94 }, "glow", { mat = "neon", rot = { 8, 0, 0 } })
	s:tri("Hook", { 0, -1.3, -0.82 }, { 0, -1.02, -0.8 }, { 0, -1.02, -0.5 }, 0.09, "edge", { mat = "metal", d = 2 })
	s:trail("Hook", { 0, -0.5, 0 }, { 0, -1.6, -0.5 }, "glow")
	s:socket("Hand", "Hook", { 0, -1.2, -0.4 })
	s:socket("Mouth", "Head", { 0, 0.2, -0.6 })
	s:socket("Top", "Head", { 0, 2.3, 0 })
	s:socket("Drip", "Beard4", { 0.14, -0.66, 0 })

	-- ───── clips ─────
	local J = Moves.join
	-- a flap is one stroke of both wings
	local function wings(up: number): any
		return { WingL = { 0, 0, -up }, WingR = { 0, 0, up } }
	end

	-- there! No. There? No.
	local look = { ArmL = { 124, 0, 30 }, ForeL = { 66, 0, 34 }, HandL = { 0, 0, 30 }, LegR = { -34, 0, 18 }, FootR = { -20, 0, 0 }, LegL = { 0, 0, 10 } }
	s:clip("idle", {
		length = 6.4, loop = true,
		waves = { { "Hips", "y", 0.05, 1.6 }, { "Hips", "rz", 1.6, 3.2 }, { "Chest", "rx", 2, 1.6, 0.2 }, { "Hook", "rz", 4, 1.6, 0.3 }, { "Ring", "rz", 2, 1.6, 0.4 } },
		keys = Moves.poses({
			{ 0, {} }, { 0.9, {} },
			{ 1.3, J(look, { Hips = { -8, 10, 12, -0.1 }, Chest = { -8, 0, 8 }, Head = { 6, 34, -8 }, Beak = { 0, -50, 0 } }), "back" }, { 2.0, J(look, { Hips = { -12, 10, 16, -0.14 }, Chest = { -10, 0, 10 }, Head = { 8, 40, -10 }, Beak = { 0, -56, 0 } }) },
			{ 2.4, J(look, { Hips = { -10, -10, 12, -0.12 }, Chest = { -8, 0, 8 }, Head = { 6, -34, -6 }, Beak = { 0, 50, 0 } }) }, { 3.1, J(look, { Hips = { -14, -10, 17, -0.16 }, Chest = { -10, 0, 10 }, Head = { 8, -40, -8 }, Beak = { 0, 56, 0 } }) },
			{ 3.4, { Hips = { 4, 0, 0 }, Chest = { 12, 0, 0 }, Head = { 12, 0, 0 }, Beard = { -10, 0, 0 } }, "out" },
			-- one long sigh
			{ 3.9, { Hips = { -4, 0, 0, 0, -0.14 }, Chest = { -18, 0, 0 }, Head = { -18, 0, 0 }, Beard = { 24, 0, 0 }, ArmL = { 14, 0, 4 } } }, { 4.7, { Hips = { -4, 0, 0, 0, -0.16 }, Chest = { -20, 0, 0 }, Head = { -20, 0, 0 }, Beard = { 4, 0, 0 }, ArmL = { 16, 0, 4 } } },
			{ 4.82, { Hips = { -4, 0, 0, 0, -0.16 }, Chest = { -20, 0, 0 }, Head = { -26, 0, 0 }, Beak = { -70, 0, 0, 0, 0, -0.1 }, Gull = { -16, 0, 0 } }, "in" }, { 4.94, { Chest = { -16, 0, 0 }, Head = { -14, 0, 0 } }, "out" },
			{ 5.06, { Chest = { -14, 0, 0 }, Head = { -22, 0, 0 }, Beak = { -70, 0, 0, 0, 0, -0.1 }, Gull = { -16, 0, 0 } }, "in" }, { 5.3, { Head = { 16, 0, 0 } }, "back" }, { 5.7, { Head = { 16, 0, 0 } } }, { 6.1, {} },
		}),
		faces = { { 0, "open" }, { 3.4, "blink" }, { 4.0, "hurt" }, { 4.6, "blink" }, { 5.2, "open" } }, cues = { { 3.9, "breath" }, { 4.82, "tick" }, { 5.06, "tick" } },
	})
	-- walks as if the street were rolling
	Moves.walk(s, {
		time = 0.5, stride = 40, bob = 0.12, arms = 34, lean = 8, sway = 13, hold = { "ArmR", "ForeR" },
		waves = { { "Hips", "x", 0.12, 0.5, 0.05 }, { "ArmR", "rx", 10, 0.5, 0.25 }, { "ArmR", "rz", 10, 100, 0.25 }, { "Hook", "rx", 12, 0.5, 0.4 }, { "Ring", "rz", 6, 0.5, 0.3 }, { "Gull", "rz", 13, 0.5 }, { "Beard", "rx", 6, 0.25 }, { "WingL", "rz", -10, 0.25 }, { "WingR", "rz", 10, 0.25 } },
	})

	-- whirls the hook round over his head while the gull skips over the rope, then lets it take him along
	local up = { ArmR = { 150, 0, -6 }, ForeR = { -64, 0, 0 }, ArmL = { 20, 0, -50 }, LegL = { 24, 0, -14 }, LegR = { -10, 0, 14 } }
	local function whirl(turn: number, hop: number): any
		return J(up, rope(1, -100, 5), wings(hop * 70), { HandR = { 0, turn, 0 }, Hips = { 4, 0, math.sin(math.rad(turn)) * 5, 0, -0.2, 0.1 }, Head = { 4, 0, -math.sin(math.rad(turn)) * 8 }, Gull = { 0, 0, 0, 0, hop, 0 } })
	end
	local load = J(rope(1, -14, 13), wings(80), { Hips = { -6, -74, -6, 0, -0.42, 0.3 }, Chest = { -6, -44, 0 }, Head = { 6, 84, 0 }, ArmR = { 60, 0, 66 }, ForeR = { -60, 0, 0 }, ArmL = { 74, 0, 20 }, LegL = { 40, 0, -18 }, LegR = { -14, 0, 18 }, Gull = { 0, 30, 0, 0, 1.5, 0 } })
	local cut = J(rope(1, 0, 9), wings(60), { Hips = { -10, -34, 6, 0, -0.38, -0.5 }, Chest = { -10, -32, 0 }, Head = { 10, 40, 0 }, ArmR = { 74, 0, 4 }, ForeR = { -66, 0, 0 }, ArmL = { -30, 0, -60 }, LegL = { 42, 0, -10 }, LegR = { -40, 0, 10 }, FootR = { 34, 0, 0 }, Gull = { 0, 0, 0, 0, 1.7, 0.2 } })
	local through = J(rope(1, 0, 12), wings(-20), { Hips = { -8, 50, -10, 0, -0.3, -0.7 }, Chest = { -10, 34, 0 }, Head = { 10, -30, 0 }, ArmR = { 76, 0, -8 }, ForeR = { -66, 0, 0 }, ArmL = { -20, 0, -80 }, LegL = { 14, 0, -10 }, LegR = { -20, 0, 22 }, Gull = { 0, 0, 0, 0, 1.2, 0.2 } })
	-- the hook is heavier than he is
	local drag = J(rope(1, 0, 16), wings(80), { Hips = { -14, 116, -18, -0.7, 0.3, -1.1 }, Chest = { -14, 40, 0 }, Head = { 20, -20, 10 }, ArmR = { 88, 0, -14 }, ForeR = { -66, 0, 0 }, ArmL = { 60, 0, -100 }, LegL = { -30, 0, -10 }, LegR = { -56, 0, 26 }, Gull = { 0, 40, 0, 0, 1.9, 0.6 } })
	local hopOn = J(rope(0.7, 0, 0), wings(-10), { Hips = { 10, 70, 14, -0.5, 0.1, -0.9 }, Chest = { 12, 16, 0 }, Head = { -8, -20, -10 }, ArmR = { 60, 0, 30 }, ForeR = { -30, 0, 0 }, ArmL = { 90, 0, -70 }, LegL = { 10, 0, -6 }, LegR = { 50, 0, 24 }, Gull = { 0, 20, 0, 0, 1.0, 0.3 } })
	s:clip("attack", {
		length = 2.2, hit = 0.9,
		keys = Moves.poses({
			{ 0, {} }, { 0.16, J(up, rope(0.5, -60, 0), { Hips = { -8, 0, 0, 0, -0.3 } }), "out" }, { 0.26, whirl(-90, 0.1), "in" }, { 0.36, whirl(-225, 1.1), "lin" }, { 0.45, whirl(-360, 0.1), "lin" }, { 0.54, whirl(-520, 1.1), "lin" }, { 0.62, whirl(-660, 0.2), "lin" },
			{ 0.63, whirl(60, 0.2), "hold" }, { 0.77, load, "out" }, { 0.9, cut, "in" }, { 1.25, through, "lin" }, { 1.42, drag, "out" }, { 1.62, hopOn }, { 1.8, J(wings(60), { Hips = { 2, 20, -4, 0, -0.16 }, Gull = { 0, 0, 0, 0, 0.6 }, ArmL = { 20, 0, -30 }, Hook = { 30, 0, 0 } }) }, { 1.95, J({ Hook = { -14, 0, 0 }, Gull = { 0, 0, 0, 0, -0.06 } }) }, { 2.15, {} },
		}),
		faces = { { 0, "open" }, { 0.2, "happy" }, { 0.7, "angry" }, { 1.3, "hurt" }, { 1.9, "open" } }, cues = { { 0.26, "whoosh" }, { 0.45, "whoosh" }, { 0.88, "whirl" }, { 1.62, "step" }, { 1.8, "clank" } },
	})
	Moves.hits(s, {
		low = 1.72, fall = "back",
		hurt = { Beard = { { 0, 0, 0, 0 }, { 0.08, 40, 0, 0, e = "out" }, { 0.36, 0, 0, 0 } }, Gull = { { 0, 0, 0, 0 }, { 0.1, 0, 0, 0, y = 0.7, e = "out" }, { 0.3, 0, 0, 0, e = "in" } }, WingL = { { 0, 0, 0, 0 }, { 0.1, 0, 0, -90, e = "out" }, { 0.3, 0, 0, 0 } }, WingR = { { 0, 0, 0, 0 }, { 0.1, 0, 0, 90, e = "out" }, { 0.3, 0, 0, 0 } } },
		-- the gull steps off, waits, steps back on
		launch = { Gull = { { 0, 0, 0, 0 }, { 0.12, 0, 0, 0, y = 1.6, e = "out" }, { 0.9, 0, 0, 0, y = 1.8 }, { 1, 0, 0, 0 } }, WingL = { { 0, 0, 0, 0 }, { 0.1, 0, 0, -100 }, { 0.3, 0, 0, 10 }, { 0.5, 0, 0, -100 }, { 0.7, 0, 0, 10 }, { 0.9, 0, 0, -100 }, { 1, 0, 0, 0 } }, WingR = { { 0, 0, 0, 0 }, { 0.1, 0, 0, 100 }, { 0.3, 0, 0, -10 }, { 0.5, 0, 0, 100 }, { 0.7, 0, 0, -10 }, { 0.9, 0, 0, 100 }, { 1, 0, 0, 0 } }, Beard = { { 0, 0, 0, 0 }, { 0.2, 50, 0, 0 }, { 1, 0, 0, 0 } } },
		-- the gull finds out that a belly is a nest too
		down = {
			Gull = { { 0, 0, 0, 0 }, { 0.4, 0, 0, 0 }, { 0.7, -40, 0, 0, y = 1.4, z = -1.6, e = "out" }, { 1.1, -84, 0, 0, y = -1.9, z = -1.8, e = "in" } },
			WingL = { { 0, 0, 0, 0 }, { 0.6, 0, 0, -100, e = "out" }, { 0.8, 0, 0, 10 }, { 0.95, 0, 0, -90 }, { 1.12, 0, 0, 0 } }, WingR = { { 0, 0, 0, 0 }, { 0.6, 0, 0, 100, e = "out" }, { 0.8, 0, 0, -10 }, { 0.95, 0, 0, 90 }, { 1.12, 0, 0, 0 } },
			Hat = { { 0, 0, 0, 0 }, { 0.95, 0, 0, 0 }, { 1.1, -8, 0, 0, y = -0.2, z = -0.2 } },
		},
	})
	-- pops up like a cork, the gull is late
	local bob: { any } = { { 0, 0, 0, 0, y = -7.8 }, { 0.12, 0, 0, 0, y = -3 }, { 0.36, 0, 0, 0, y = 2.2, e = "out" }, { 0.58, 0, 0, 0, y = -1.1, e = "in" }, { 0.76, 0, 0, 0, y = 0.7, e = "out" }, { 0.92, 0, 0, 0, y = 0, e = "in" } }
	s:clip("spawn", {
		length = 1.3, fade = 0,
		keys = {
			Root = bob, Hips = { { 0, 0, -540, 14 }, { 0.36, 0, -180, -10 }, { 0.58, 0, -60, 8 }, { 0.92, 0, 0, 0 } },
			Ring = { { 0, 0, 0, 0 }, { 0.36, 0, 0, 0, y = -0.3 }, { 0.58, 0, 0, 0, y = 0.5 }, { 0.92, 0, 0, 0 } },
			ArmL = { { 0, 170, 0, -20 }, { 0.36, 60, 0, -100, e = "out" }, { 0.92, 10, 0, -30 }, { 1.15, 0, 0, 0 } }, ArmR = { { 0, 90, 0, 20 }, { 0.36, 30, 0, 80, e = "out" }, { 0.92, 0, 0, 10 }, { 1.15, 0, 0, 0 } },
			LegL = { { 0, 0, 0, 0 }, { 0.36, 40, 0, -20 }, { 0.92, 0, 0, 0 } }, LegR = { { 0, 0, 0, 0 }, { 0.36, -30, 0, 20 }, { 0.92, 0, 0, 0 } },
			Head = { { 0, 20, 0, 0 }, { 0.6, -10, 0, 0 }, { 1.12, 0, 0, 0 }, { 1.18, -16, 0, 0, e = "out" }, { 1.3, 0, 0, 0 } },
			Gull = { { 0, 0, 200, 0, x = 3, y = 6, z = 2 }, { 0.7, 0, 90, 0, x = 1.6, y = 3.4, z = 1 }, { 1.12, 0, 0, 0, e = "in" } },
			WingL = { { 0, 0, 0, -90 }, { 0.2, 0, 0, 20 }, { 0.4, 0, 0, -90 }, { 0.6, 0, 0, 20 }, { 0.8, 0, 0, -90 }, { 1, 0, 0, 20 }, { 1.12, 0, 0, -90 }, { 1.25, 0, 0, 0 } },
			WingR = { { 0, 0, 0, 90 }, { 0.2, 0, 0, -20 }, { 0.4, 0, 0, 90 }, { 0.6, 0, 0, -20 }, { 0.8, 0, 0, 90 }, { 1, 0, 0, -20 }, { 1.12, 0, 0, 90 }, { 1.25, 0, 0, 0 } },
		},
		faces = { { 0, "blink" }, { 0.36, "happy" }, { 1.12, "blink" }, { 1.25, "open" } }, cues = { { 0.12, "whoosh" }, { 0.58, "land" }, { 1.12, "tick" } },
	})
	-- his ship! (it is not his ship)
	s:clip("cheer", {
		length = 0.9, loop = true,
		keys = {
			Hips = { { 0, -8, 0, 0, y = -0.24 }, { 0.2, 4, 0, 5, y = 0.8, e = "out" }, { 0.42, -8, 0, 0, y = -0.24, e = "in" }, { 0.65, 4, 0, -5, y = 0.8, e = "out" }, { 0.9, -8, 0, 0, y = -0.24, e = "in" } },
			ArmL = { { 0, 150, 0, -40 }, { 0.22, 160, 0, 20 }, { 0.45, 150, 0, -40 }, { 0.68, 160, 0, 20 }, { 0.9, 150, 0, -40 } }, ForeL = { { 0, 0, 0, 0 } },
			ArmR = { { 0, 90, 0, 30 }, { 0.22, 120, 0, -10 }, { 0.45, 90, 0, 30 }, { 0.68, 120, 0, -10 }, { 0.9, 90, 0, 30 } }, ForeR = { { 0, -30, 0, 0 } },
			LegL = { { 0, 24, 0, -8 }, { 0.2, -30, 0, -16, e = "out" }, { 0.45, 24, 0, -8, e = "in" }, { 0.65, 30, 0, -16, e = "out" }, { 0.9, 24, 0, -8, e = "in" } }, LegR = { { 0, 24, 0, 8 }, { 0.2, 30, 0, 16, e = "out" }, { 0.45, 24, 0, 8, e = "in" }, { 0.65, -30, 0, 16, e = "out" }, { 0.9, 24, 0, 8, e = "in" } },
			Head = { { 0, -10, 0, 0 }, { 0.2, 18, 0, 8 }, { 0.45, -10, 0, 0 }, { 0.65, 18, 0, -8 }, { 0.9, -10, 0, 0 } },
			Ring = { { 0, 0, 0, 0, y = 0.3 }, { 0.2, 0, 0, 0, y = -0.2 }, { 0.45, 0, 0, 0, y = 0.3 }, { 0.65, 0, 0, 0, y = -0.2 }, { 0.9, 0, 0, 0, y = 0.3 } },
			Gull = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0, y = 0.9, e = "out" }, { 0.45, 0, 0, 0, e = "in" }, { 0.75, 0, 0, 0, y = 0.9, e = "out" }, { 0.9, 0, 0, 0, e = "in" } },
			WingL = { { 0, 0, 0, 0 }, { 0.12, 0, 0, -100 }, { 0.24, 0, 0, 20 }, { 0.36, 0, 0, -100 }, { 0.45, 0, 0, 0 }, { 0.57, 0, 0, -100 }, { 0.69, 0, 0, 20 }, { 0.81, 0, 0, -100 }, { 0.9, 0, 0, 0 } },
			WingR = { { 0, 0, 0, 0 }, { 0.12, 0, 0, 100 }, { 0.24, 0, 0, -20 }, { 0.36, 0, 0, 100 }, { 0.45, 0, 0, 0 }, { 0.57, 0, 0, 100 }, { 0.69, 0, 0, -20 }, { 0.81, 0, 0, 100 }, { 0.9, 0, 0, 0 } },
		},
		faces = { { 0, "happy" } }, cues = { { 0.02, "jump" }, { 0.45, "jump" } },
	})
	Moves.settle(s)

	-- ───── aura: he brought his own puddle, and the beard has never dried ─────
	s:aura(function(d, t, c)
		local p = c.power
		local floor = CFrame.new(c.root.Position + Vector3.new(0, 0.08, 0))
		d:disc(floor, 1.75 + 0.08 * math.sin(t * 2), WATER, 0.34 * p, 360)
		for i = 1, if c.low then 1 else 3 do
			local age = (t * 0.5 + i / 3) % 1
			d:ring(floor * CFrame.new(0, 0.03, 0), 0.7 + 1.5 * age, 0.14 * (1 - age), FOAM, (1 - age) * p)
		end
		local drip = c.socket("Drip").Position
		for i = 1, if c.low then 1 else 2 do
			local age = (t * 0.9 + i * 0.5) % 1
			local y = math.max(floor.Y, drip.Y - 5 * age * age)
			if y > floor.Y then
				d:ball(CFrame.new(drip.X, y, drip.Z), Vector3.new(0.16, 0.28, 0.16), FOAM, p)
			else
				d:ring(CFrame.new(drip.X, floor.Y + 0.05, drip.Z), 0.2 + 0.9 * (age - 0.5), 0.1, FOAM, (1 - age) * 1.6 * p)
			end
		end
	end)
end
