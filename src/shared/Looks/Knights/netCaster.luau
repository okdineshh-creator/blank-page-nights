--!strict
-- Net Caster: fishes the dry harbour every night. A lobster trap for a helmet, a lamp for bait, a cape made of everything she ever caught.
-- Habit: claps her hands on the one fish that always gets away, looks into them carefully, and finds nothing.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)
local Human = require(script.Parent.Parts.human)

local GONE = { 0, 0, 0, 0, -60, 0 }

return function(s: Kit.Builder)
	s:palette({
		skin = "B98A6E", shade = "6E4A40", coat = "24424B", coatDeep = "14252C", wader = "5E4A2C", waderDeep = "3A2D1E", hair = "3A1C24", hairLit = "5A2A34", wicker = "6E5234", weave = "42301F",
		net = "9A8B6C", netDeep = "5F5642", wine = "6E1E28", iron = "3A3D42", edge = "666B74", brass = "8F6638", scale = "4B6A70", scaleDeep = "2F474E", boot = "4C2F22", eye = "7FC0A8", glow = "3F9484", water = "4F93AE", ink = "17131C",
	})
	s.info.height = 5.8

	s:bone("Hips", "Root", { 0, 2.3, 0 })
	s:bone("Chest", "Hips", { 0, 0.58, 0 })
	s:bone("Neck", "Chest", { 0, 0.98, 0 })
	s:bone("Head", "Neck", { 0, 0.06, -0.05 })

	-- oiled leather up to the ribs over a teal jacket, belt of iron sinkers
	s:ball("Hips", { 0.96, 0.78, 0.76 }, { 0, 0.02, 0 }, "waderDeep")
	s:ball("Chest", { 0.86, 1.0, 0.66 }, { 0, -0.06, 0 }, "wader")
	s:ball("Chest", { 1.12, 1.02, 0.78 }, { 0, 0.46, 0.02 }, "coat")
	s:mirror(function(side)
		s:tri("Chest", { side * -0.32, 0.5, -0.35 }, { side * 0.32, 0.5, -0.35 }, { side * 0.26, -0.24, -0.42 }, 0.08, "wader", { d = if side > 0 then 1 else 2 })
		s:tri("Chest", { side * 0.42, 1.0, -0.18 }, { side * 0.26, 0.98, -0.28 }, { side * 0.29, 0.4, -0.4 }, 0.08, "waderDeep")
		s:cyl("Chest", 0.13, 0.08, { side * 0.31, 0.46, -0.42 }, "brass", { mat = "metal", rot = { 84, 0, 0 }, d = 2 })
		-- sharp collar
		s:tri("Chest", { side * 0.1, 0.9, -0.32 }, { side * 0.48, 0.96, -0.06 }, { side * 0.5, 1.36, -0.08 }, 0.08, "coatDeep")
		s:tri("Chest", { side * 0.46, 0.94, -0.08 }, { side * 0.16, 0.98, 0.32 }, { side * 0.42, 1.38, 0.16 }, 0.08, "coatDeep")
		-- torn skirt of the jacket
		s:tri("Hips", { side * 0.16, 0.2, -0.42 }, { side * 0.52, 0.2, -0.1 }, { side * 0.5, -0.86, -0.34 }, 0.08, "coat")
		s:tri("Hips", { side * 0.5, 0.2, -0.14 }, { side * 0.48, 0.2, 0.32 }, { side * 0.7, -1.06, 0.2 }, 0.08, "coatDeep")
		s:tri("Hips", { side * 0.48, 0.2, 0.26 }, { side * 0.02, 0.2, 0.42 }, { side * 0.3, -0.9, 0.54 }, 0.08, "coat", { d = 2 })
	end)
	s:cyl("Hips", 1.0, 0.17, { 0, 0.24, 0 }, "boot")
	for i = -2, 2 do
		s:cone("Hips", 0.1, 0.3, { i * 0.19, 0.2, -0.47 + math.abs(i) * 0.06 }, "iron", { mat = "metal", rot = { 180, 0, 0 }, d = if i % 2 == 0 then 1 else 2 })
	end

	s:mirror(function(side, L)
		local big = side > 0
		s:bone("Arm" .. L, "Chest", { side * 0.6, 0.72, 0 }, { 8, 0, side * 14 })
		s:ball("Arm" .. L, { 0.5, 0.5, 0.52 }, { side * 0.02, 0.02, 0 }, "coat")
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.04, -0.74, 0 } }, 0.36, 0.31, "coat")
		if big then
			-- the throwing shoulder wears the shell of a very large lobster
			for i = 0, 3 do
				s:ball("Arm" .. L, { 0.7 - i * 0.07, 0.34, 0.74 - i * 0.07 }, { side * (0.05 + i * 0.04), 0.17 - i * 0.17, 0 }, if i % 2 == 0 then "scale" else "scaleDeep", { mat = "metal", rot = { 0, 0, side * (-14 - i * 8) }, d = if i < 2 then 1 else 2 })
			end
			s:cone("Arm" .. L, 0.1, 0.44, { side * 0.22, 0.24, -0.06 }, "scale", { mat = "metal", rot = { -10, 0, side * -38 } })
			s:cone("Arm" .. L, 0.08, 0.32, { side * 0.32, 0.06, 0.12 }, "scaleDeep", { mat = "metal", rot = { 20, 0, side * -66 }, d = 2 })
		end
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -0.74, 0 }, { if big then 58 else 26, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.6, 0 } }, 0.32, 0.26, "coatDeep")
		s:cone("Fore" .. L, 0.27, 0.62, { 0, -0.62, 0 }, "wader")
		s:cyl("Fore" .. L, 0.5, 0.1, { 0, -0.6, 0 }, "waderDeep", { d = 2 })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.75, 0 })
		s:ball("Hand" .. L, { 0.32, 0.38, 0.34 }, { 0, 0, 0 }, "waderDeep")
		s:ball("Hand" .. L, { 0.12, 0.25, 0.12 }, { side * -0.15, 0.03, -0.09 }, "waderDeep", { rot = { 20, 0, side * 30 }, d = 3 })
		-- long legs in turned down sea boots
		s:bone("Leg" .. L, "Hips", { side * 0.26, -0.04, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { 0, -0.92, -0.04 } }, 0.48, 0.36, "wader")
		s:tube("Leg" .. L, { { 0, -0.84, -0.04 }, { 0, -1.92, 0.02 } }, 0.42, 0.31, "boot")
		s:cone("Leg" .. L, 0.34, 0.4, { 0, -0.66, -0.03 }, "boot", { rot = { 180, 0, 0 } })
		s:cyl("Leg" .. L, 0.68, 0.07, { 0, -0.66, -0.03 }, "waderDeep", { d = 2 })
		s:tri("Leg" .. L, { -0.14, -1.04, -0.22 }, { 0.14, -1.04, -0.22 }, { 0, -1.6, -0.16 }, 0.09, "iron", { mat = "metal", d = 2 })
		s:bone("Foot" .. L, "Leg" .. L, { 0, -1.98, 0 })
		s:ball("Foot" .. L, { 0.33, 0.34, 0.42 }, { 0, -0.04, 0 }, "boot")
		s:wedge("Foot" .. L, { 0.32, 0.3, 0.66 }, { 0, -0.13, -0.32 }, "boot")
		s:box("Foot" .. L, { 0.33, 0.08, 0.88 }, { 0, -0.24, -0.2 }, "ink", { d = 2 })
	end)

	-- head: narrow sea-green eyes under a dark red fringe
	s:cyl("Neck", 0.28, 0.4, { 0, 0.04, 0 }, "shade", { d = 2 })
	Human.head(s, 0.92, { skin = "skin", shade = "shade", eye = "eye", brow = "hair", jaw = 0.84, tilt = 9, open = 1.06, on = "full" })
	s:ball("Head", { 0.86, 0.66, 0.82 }, { 0, 0.68, 0.13 }, "hair")
	s:tri("Head", { -0.4, 0.82, -0.3 }, { 0.04, 0.84, -0.45 }, { -0.3, 0.42, -0.46 }, 0.07, "hair", { line = false, shadow = false })
	s:tri("Head", { -0.06, 0.84, -0.44 }, { 0.36, 0.82, -0.32 }, { 0.12, 0.54, -0.49 }, 0.06, "hairLit", { line = false, shadow = false })
	s:mirror(function(side, L)
		s:tri("Head", { side * 0.4, 0.8, -0.26 }, { side * 0.42, 0.74, 0.1 }, { side * 0.42, 0.02, -0.22 }, 0.08, "hair", { line = false })
		-- braids as thick as mooring ropes, weighed down with sinkers
		s:bone("Braid" .. L, "Head", { side * 0.4, 0.36, 0.2 }, { -8, 0, side * 16 })
		s:tube("Braid" .. L, { { 0, 0.16, 0 }, { side * 0.02, -0.4, 0 }, { 0, -0.78, 0 } }, 0.3, 0.24, "hair")
		for i = 0, 1 do
			s:cyl("Braid" .. L, 0.31, 0.1, { side * 0.02, -0.14 - i * 0.36, 0 }, "hairLit", { rot = { 24, 0, if i == 0 then 14 else -14 }, d = 2 })
		end
		s:bone("Tip" .. L, "Braid" .. L, { 0, -0.7, 0 })
		s:tube("Tip" .. L, { { 0, 0, 0 }, { 0, -0.5, 0 } }, 0.24, 0.17, "hair")
		s:cyl("Tip" .. L, 0.27, 0.14, { 0, -0.36, 0 }, "brass", { mat = "metal" })
		s:cone("Tip" .. L, 0.16, 0.52, { 0, -0.5, 0 }, "iron", { mat = "metal", rot = { 180, 0, 0 } })
		s:sway({ "Braid" .. L, "Tip" .. L }, { stiff = 50, damp = 5, lift = 34, wind = 5 })
	end)
	s:mask("Head", { 0.78, 0.92, 0.49 }, { 0, 0.45, -0.235 }, { glow = "glow", drop = 0 })

	-- the trap: a cage of black wicker with iron hoops and a mouth full of thorns. On top a rod with a light for bait
	s:bone("Hat", "Head", { 0, 0.86, 0.08 }, { 11, 0, -5 })
	s:cyl("Hat", 1.36, 0.12, { 0, -0.04, 0 }, "iron", { mat = "metal" })
	s:cone("Hat", 0.6, 1.36, { 0, 0, 0 }, "weave")
	for i = 0, 8 do
		local a = i * math.pi * 2 / 9 + 0.2
		local x, z = math.sin(a), math.cos(a)
		s:tube("Hat", { { 0.64 * x, -0.02, 0.64 * z }, { 0.44 * x, 0.62, 0.44 * z }, { 0.1 * x, 1.2, 0.1 * z } }, 0.1, 0.07, "wicker", { d = if i % 3 == 0 then 1 else 2 })
		s:cone("Hat", 0.06, 0.34, { 0.65 * x, -0.02, 0.65 * z }, "wicker", { rot = { 104 * z, 0, -104 * x }, d = if i % 3 == 0 then 1 else 2 })
	end
	s:cyl("Hat", 0.98, 0.09, { 0, 0.5, 0 }, "iron", { mat = "metal" })
	s:cyl("Hat", 0.44, 0.1, { 0, 1.1, 0 }, "iron", { mat = "metal" })
	s:mirror(function(side)
		s:tube("Hat", { { side * 0.52, 0, -0.1 }, { side * 0.42, -0.5, -0.22 }, { side * 0.2, -0.82, -0.36 } }, 0.05, 0.05, "waderDeep", { d = 2 })
	end)
	s:bone("Rod", "Hat", { 0.04, 1.06, -0.04 }, { -30, 0, 0 })
	s:curve("Rod", { { 0, 0, 0, 0.13 }, { 0, 0.72, -0.1, 0.11 }, { 0, 1.2, -0.6, 0.09 }, { 0, 1.3, -1.24, 0.06 } }, 6, "ink")
	s:cyl("Rod", 0.19, 0.12, { 0, 0.3, -0.03 }, "brass", { mat = "metal", d = 2 })
	s:bone("Lure", "Rod", { 0, 1.3, -1.24 }, { 20, 0, 0 })
	s:cyl("Lure", 0.03, 0.56, { 0, -0.28, 0 }, "net", { d = 2 })
	s:ball("Lure", { 0.34, 0.4, 0.34 }, { 0, -0.76, 0 }, "glow", { mat = "neon" })
	s:cone("Lure", 0.2, 0.22, { 0, -0.6, 0 }, "iron", { mat = "metal" })
	for i = 0, 2 do
		local a = i * 2.09
		s:tube("Lure", { { 0.18 * math.sin(a), -0.6, 0.18 * math.cos(a) }, { 0.23 * math.sin(a), -0.78, 0.23 * math.cos(a) }, { 0, -1.04, 0 } }, 0.04, 0.04, "iron", { mat = "metal", d = if i == 0 then 1 else 2 })
	end
	s:sway({ "Rod" }, { stiff = 90, damp = 5, lift = 10, wind = 2 })
	s:sway({ "Lure" }, { stiff = 40, damp = 3, lift = 30, wind = 5, hang = 1 })

	-- the net on her back, torn, heavy with what she caught
	s:bone("Cape", "Chest", { 0, 0.86, 0.36 }, { -14, 0, 0 })
	s:tube("Cape", { { -0.6, 0.0, -0.16 }, { 0, 0.12, 0.08 }, { 0.6, 0.0, -0.16 } }, 0.2, 0.2, "netDeep")
	s:bone("Cape2", "Cape", { 0, -1.1, 0.06 }, { -6, 0, 0 })
	s:bone("Cape3", "Cape2", { 0, -1.0, 0 }, { -10, 0, 0 })
	-- dark cloth under the mesh, so it reads as a cape from far away
	s:tri("Cape", { -0.5, 0, 0 }, { 0.5, 0, 0 }, { 0.86, -1.16, 0.06 }, 0.06, "coatDeep")
	s:tri("Cape", { -0.5, 0, 0 }, { 0.86, -1.16, 0.06 }, { -0.86, -1.16, 0.06 }, 0.06, "coatDeep")
	s:tri("Cape2", { -0.84, 0, 0 }, { 0.84, 0, 0 }, { 0.9, -1.0, 0.02 }, 0.06, "coatDeep")
	s:tri("Cape2", { -0.84, 0, 0 }, { 0.2, -0.8, 0.02 }, { -0.96, -1.0, 0.02 }, 0.06, "coatDeep")
	for i = -2, 2 do
		s:tube("Cape", { { i * 0.26, 0, 0.06 }, { i * 0.42, -1.12, 0.12 } }, 0.05, 0.05, "net", { d = if i % 2 == 0 then 1 else 2 })
		s:tube("Cape2", { { i * 0.42, 0, 0.06 }, { i * 0.48, -1.02, 0.06 } }, 0.05, 0.05, "net", { d = if i % 2 == 0 then 1 else 2 })
		s:tri("Cape3", { i * 0.4 - 0.2, 0.04, 0 }, { i * 0.4 + 0.2, 0.04, 0 }, { i * 0.46, -0.5 - 0.22 * ((i + 2) % 2), 0.04 }, 0.05, if i % 2 == 0 then "netDeep" else "coatDeep", { d = if i % 2 == 0 then 1 else 2 })
	end
	s:tube("Cape", { { -0.7, -0.56, 0.04 }, { 0, -0.6, 0.14 }, { 0.7, -0.56, 0.04 } }, 0.05, 0.05, "net", { d = 2 })
	s:tube("Cape2", { { -0.88, -0.06, 0.02 }, { 0, -0.1, 0.12 }, { 0.88, -0.06, 0.02 } }, 0.05, 0.05, "net")
	s:tube("Cape2", { { -0.94, -0.62, 0.02 }, { 0, -0.66, 0.1 }, { 0.94, -0.62, 0.02 } }, 0.05, 0.05, "net", { d = 2 })
	for i = -1, 1 do
		s:cone("Cape3", 0.11, 0.3, { i * 0.8, 0, 0.02 }, "iron", { mat = "metal", rot = { 180, 0, 0 }, d = 2 })
	end
	-- an old boot, a lantern that drowned, the jaw of a big fish
	s:bone("Boot", "Cape", { 0.42, -0.92, 0.3 }, { 0, 90, 30 })
	s:cyl("Boot", 0.34, 0.62, { 0, 0.18, 0 }, "boot")
	s:ball("Boot", { 0.36, 0.32, 0.7 }, { 0, -0.16, -0.18 }, "boot")
	s:cyl("Boot", 0.27, 0.05, { 0, 0.49, 0 }, "ink", { d = 2 })
	s:cyl("Cape", 0.34, 0.42, { -0.36, -0.56, 0.24 }, "netDeep", { rot = { 0, 0, 18 }, d = 2 })
	s:cone("Cape", 0.26, 0.24, { -0.42, -0.36, 0.24 }, "iron", { mat = "metal", rot = { 0, 0, 18 }, d = 2 })
	s:tube("Cape2", { { -0.5, -0.36, 0.16 }, { -0.08, -0.72, 0.24 }, { 0.32, -0.36, 0.16 } }, 0.09, 0.06, "net", { d = 2 })
	for i = -2, 2 do
		s:cone("Cape2", 0.05, 0.22, { -0.09 + i * 0.13, -0.64 + math.abs(i) * 0.12, 0.23 }, "net", { rot = { 0, 0, i * 12 }, d = 3 })
	end
	s:sway({ "Cape", "Cape2", "Cape3" }, { stiff = 54, damp = 6, lift = 34, wind = 4 })

	-- the throwing net, gathered in her fist
	s:bone("Net", "HandR", { 0, -0.06, 0 }, { -66, 0, -14 })
	s:cone("Net", 0.42, 1.24, { 0, -1.24, 0 }, "netDeep", { a = 0.5, shadow = false })
	for i = 0, 5 do
		local a = i * math.pi / 3
		s:tube("Net", { { 0, 0.1, 0 }, { 0.46 * math.sin(a), -1.24, 0.46 * math.cos(a) } }, 0.05, 0.05, "net", { d = if i % 2 == 0 then 1 else 2 })
		s:cone("Net", 0.11, 0.32, { 0.47 * math.sin(a), -1.2, 0.47 * math.cos(a) }, "iron", { mat = "metal", rot = { 180, 0, 0 }, d = if i % 2 == 0 then 1 else 2 })
	end
	s:cyl("Net", 0.66, 0.05, { 0, -0.86, 0 }, "net", { a = 0.9, d = 2 })
	s:cyl("Net", 0.24, 0.12, { 0, 0.08, 0 }, "wine", { d = 2 })
	s:sway({ "Net" }, { stiff = 70, damp = 5, lift = 40, wind = 3 })
	s:trail("Net", { 0, -0.5, 0 }, { 0, -1.4, 0 }, "glow")

	-- the one that always gets away
	s:bone("Fish", "Root", { -1.8, 4.9, -0.6 })
	s:ball("Fish", { 0.2, 0.34, 0.76 }, { 0, 0, 0 }, "water", { mat = "metal" })
	s:cone("Fish", 0.12, 0.4, { 0, 0, -0.26 }, "scale", { mat = "metal", rot = { -90, 0, 0 } })
	s:tri("Fish", { 0, 0.14, -0.1 }, { 0, 0.44, 0.24 }, { 0, 0.1, 0.32 }, 0.05, "glow", { d = 2 })
	s:tri("Fish", { 0, -0.14, 0 }, { 0, -0.34, 0.22 }, { 0, -0.1, 0.24 }, 0.05, "glow", { d = 2 })
	s:ball("Fish", { 0.22, 0.08, 0.08 }, { 0, 0.05, -0.24 }, "ink", { d = 2, shadow = false })
	s:bone("Fin", "Fish", { 0, 0, 0.34 })
	s:tri("Fin", { 0, 0, -0.06 }, { 0, 0.3, 0.4 }, { 0, 0, 0.2 }, 0.06, "glow")
	s:tri("Fin", { 0, 0, -0.06 }, { 0, -0.24, 0.36 }, { 0, 0, 0.2 }, 0.06, "glow", { d = 2 })

	s:socket("Hand", "Net", { 0, -1, 0 })
	s:socket("Mouth", "Head", { 0, 0.2, -0.6 })
	s:socket("Top", "Head", { 0, 2.3, 0 })
	s:socket("Lure", "Lure", { 0, -0.76, 0 })

	-- ───── clips ─────
	local J = Moves.join
	local clap = { ArmR = { 109, 0, -9 }, ForeR = { -50, 0, 0 }, ArmL = { 110, 0, 9 }, ForeL = { -20, 0, 0 }, Net = { -30, 0, 20 } }
	local open = J(clap, { ArmR = { 100, 0, 26 }, ForeR = { -44, 0, 20 }, ArmL = { 100, 0, -26 }, ForeL = { -14, 0, -20 } })
	local peek = { ArmR = { 84, 0, -8 }, ForeR = { -18, 0, -10 }, ArmL = { 86, 0, 7 }, ForeL = { 11, 0, 11 }, Net = { -40, 0, 10 }, Head = { -18, 0, 0 }, Chest = { -6, 0, 0 } }
	-- where the fish is: x, y, z from its place beside the hat, and which way it looks
	local function fish(x: number, y: number, z: number, look: number, roll: number?): any
		return { Fish = { 0, look, roll or 0, x, y, z } }
	end
	s:clip("idle", {
		length = 6.6, loop = true,
		waves = { { "Hips", "y", 0.05, 1.7 }, { "Chest", "rx", 2, 1.7, 0.2 }, { "Head", "rz", 2, 3.4 }, { "Fin", "ry", 34, 0.36 }, { "Fish", "y", 0.14, 1.1 }, { "Lure", "rx", 5, 1.1 } },
		keys = Moves.poses({
			{ 0, {} }, { 0.7, J(fish(0.2, 0.3, -0.4, -50), { Head = { 0, 16, 0 } }) }, { 1.2, J(fish(0.9, -0.5, -1.5, -90), { Head = { 0, 24, 6 } }) },
			-- it stops right in front of her nose
			{ 1.8, J(open, fish(1.8, -0.8, -1.75, -90), { Head = { -2, 0, 0 }, Hips = { -4, 0, 0, 0, -0.1 } }), "out" }, { 2.2, J(open, fish(1.84, -0.8, -1.7, -90), { ArmR = { 100, 0, 34 }, ArmL = { 100, 0, -34 }, Hips = { -2, 0, 0, 0, -0.16, 0.1 } }) },
			{ 2.32, J(clap, fish(1.84, 1.3, -1.3, -90, 30), { Hips = { -8, 0, 0, 0, 0, -0.2 }, Head = { 2, 0, 0 } }), "in" }, { 2.7, J(clap, fish(2.6, 1.8, 0.4, 100), { Hips = { -6, 0, 0, 0, 0, -0.16 } }) },
			{ 3.1, J(peek, fish(1.8, 1.7, 1.2, 180)), "out" }, { 3.5, J(peek, fish(0.8, 1.2, 0.6, 60), { ArmR = { 84, 0, 4 }, ArmL = { 86, 0, -5 } }) }, { 3.9, J(peek, fish(1.1, 0.4, -1.0, -20), { ArmR = { 84, 0, 16 }, ArmL = { 86, 0, -17 }, Head = { -22, 0, 14 } }) },
			-- and taps her on the nose
			{ 4.25, J(fish(1.8, -0.7, -1.9, 180), { ArmR = { 20, 0, 10 }, ArmL = { 20, 0, -10 }, Head = { -4, 0, 0 } }) }, { 4.36, J(fish(1.8, -0.7, -1.05, 180), { ArmR = { 14, 0, 14 }, ArmL = { 14, 0, -14 }, Head = { 0, 0, 0 } }), "in" },
			{ 4.46, J(fish(1.7, -0.4, -2.2, 160), { ArmR = { 30, 0, 40 }, ArmL = { 30, 0, -40 }, Head = { 18, 0, 0 }, Hips = { 6, 0, 0, 0, 0.05, 0.2 } }), "out" }, { 5.0, J(fish(0.6, 0.5, -1.6, 60), { Head = { 4, 22, 0 } }) }, { 5.6, J(fish(-0.3, 0.3, -0.2, 0), { Head = { 0, 24, 0 } }) }, { 6.2, {} },
		}),
		faces = { { 0, "open" }, { 1.9, "happy" }, { 3.2, "open" }, { 3.8, "hurt" }, { 4.1, "open" }, { 4.38, "hurt" }, { 5.0, "angry" }, { 6.0, "open" } }, cues = { { 2.32, "catch" }, { 4.36, "tick" } },
	})
	-- high steps in boots that are far too big, on the heels of the fish
	Moves.walk(s, {
		time = 0.52, stride = 40, bob = 0.16, arms = 22, lean = 10, sway = 6, hold = { "ArmR", "ForeR" },
		waves = { { "ArmR", "rx", 30, 100, 0.25 }, { "ArmR", "rx", 10, 0.52, 0.2 }, { "Fish", "x", 1.8, 100, 0.25 }, { "Fish", "z", -2.4, 100, 0.25 }, { "Fish", "x", 0.7, 1.04 }, { "Fish", "y", 0.3, 0.7 }, { "Fish", "ry", 24, 1.04, 0.2 }, { "Fin", "ry", 40, 0.2 }, { "Rod", "rx", 6, 0.26 } },
	})

	-- turns like a hammer thrower, lets go, and pulls in the catch
	local function spin(turn: number, low: number, flare: number): any
		return { Hips = { -4, turn, 8, 0, -low, 0 }, Chest = { -6, 14, 0 }, Head = { 6, 20, 0 }, ArmR = { 74, 0, 66 }, ForeR = { -46, 0, 0 }, Net = { 66, 0, 14 + flare }, ArmL = { 40, 0, -76 }, LegL = { 24, 0, -14 }, LegR = { 10, 0, 18 }, Fish = { 0, 0, 0, -0.6, 1.2, 0.6 } }
	end
	local load = { Hips = { 12, -58, -8, 0, -0.55, 0.5 }, Chest = { 16, -36, 0 }, Head = { -10, 86, 0 }, ArmR = { 30, 0, 96 }, ForeR = { -50, 0, 0 }, Net = { 66, 0, 40 }, ArmL = { 90, 0, 26 }, LegL = { 50, 0, -16 }, LegR = { -6, 0, 20 }, FootL = { 10, 0, 0 }, Fish = { 0, 0, 0, -0.6, 1.4, 0.8 } }
	local throw = { Hips = { -18, 14, 4, 0, -0.1, -1.0 }, Chest = { -24, 16, 0 }, Head = { 26, -28, 0 }, ArmR = { 128, 0, 20 }, ForeR = { -56, 0, 0 }, Net = { 66, 0, 14 }, ArmL = { -40, 0, -46 }, LegL = { 46, 0, -8 }, LegR = { -46, 0, 8 }, FootR = { 36, 0, 0 }, FootL = { -28, 0, 0 }, Fish = { 0, 0, 0, -0.6, 1.6, 0.8 } }
	local watch = J(throw, { Hips = { -10, 6, 0, 0, -0.1, -0.7 }, Chest = { -10, 6, 0 }, Head = { 14, -12, 0 }, ArmR = { 96, 0, -6 }, ForeR = { -50, 0, 0 }, ArmL = { 90, 0, 14 }, Net = GONE })
	local function haul(back: number): any
		return { Hips = { 12 + back * 10, 0, 0, 0, -0.3 - back * 0.16, 0.2 + back * 0.5 }, Chest = { 8 + back * 8, 0, 0 }, Head = { -10, 0, 0 }, ArmR = { 90 - back * 50, 0, -10 }, ForeR = { -50 + back * 40, 0, 0 }, ArmL = { 90 - back * 40, 0, 14 }, ForeL = { back * 40, 0, 0 }, Net = GONE, LegL = { 44, 0, -14 }, LegR = { 6, 0, 16 }, FootL = { -20, 0, 0 }, Fish = { 0, -40, 0, 0, 0.6, 0 } }
	end
	-- the boot leaves the net on her back and turns up in her hand
	local boot = { Boot = { 0, 0, 0, 2.9, -0.3, 0.1 } }
	local got = J(boot, { ArmR = { 98, 0, -2 }, ForeR = { -50, 0, 0 }, Net = GONE, ArmL = { 10, 0, -20 }, Head = { -4, -12, 0 }, Hips = { 6, 0, 0 } })
	s:clip("attack", {
		length = 2.5, hit = 1.0,
		keys = Moves.poses({
			{ 0, {} }, { 0.14, J(load, { Hips = { 4, -40, 0, 0, -0.3 } }), "out" }, { 0.34, spin(150, 0.1, 40), "in" }, { 0.46, spin(302, 0, 50), "lin" }, { 0.47, spin(-58, 0, 50), "hold" }, { 0.62, load, "out" }, { 0.72, J(load, { Hips = { 16, -70, -10, 0, -0.62, 0.6 } }) },
			{ 0.8, throw, "in" }, { 0.81, J(throw, { Net = GONE }), "hold" }, { 0.98, watch, "out" },
			{ 1.16, haul(0) }, { 1.3, haul(1), "out" }, { 1.42, haul(0.2) }, { 1.56, haul(1.3), "out" }, { 1.57, J(haul(1.3), boot), "hold" },
			{ 1.72, got, "out" }, { 1.98, J(got, { Head = { -4, -12, 16 } }) }, { 2.12, J(got, { ArmR = { 170, 0, 20 }, Boot = { 0, 200, 0, 1.95, 2.57, 0.2 }, Head = { 6, 0, 0 } }), "out" }, { 2.26, { ArmR = { 90, 0, 14 }, Boot = { 0, 360, 0, 0, 0, 0 }, Net = GONE, Head = { 8, 14, 0 } }, "in" }, { 2.27, { ArmR = { 90, 0, 14 }, Head = { 8, 14, 0 } }, "hold" }, { 2.45, {} },
		}),
		faces = { { 0, "open" }, { 0.2, "angry" }, { 0.8, "happy" }, { 1.7, "open" }, { 1.8, "hurt" }, { 2.2, "angry" }, { 2.4, "open" } }, cues = { { 0.2, "whoosh" }, { 0.8, "throw" }, { 1.3, "scrape" }, { 1.56, "knock" }, { 2.26, "knock" } },
	})
	Moves.hits(s, {
		low = 1.7, fall = "front",
		hurt = { Hat = { { 0, 0, 0, 0 }, { 0.1, 14, 0, 0, y = 0.4, e = "out" }, { 0.3, 0, 0, 0, e = "in" } }, Boot = { { 0, 0, 0, 0 }, { 0.12, 40, 0, 0, z = 0.3 }, { 0.36, 0, 0, 0 } }, Fish = { { 0, 0, 0, 0 }, { 0.1, 0, 0, 0, y = 0.8, e = "out" }, { 0.36, 0, 0, 0 } } },
		launch = { Hat = { { 0, 0, 0, 0 }, { 0.3, 20, 120, 0, y = 0.8, e = "out" }, { 0.7, 0, 360, 0 }, { 0.71, 0, 0, 0, e = "hold" } }, Fish = { { 0, 0, 0, 0 }, { 0.3, 0, 140, 0, x = -0.6, y = 1.2 }, { 1, 0, 0, 0 } } },
		-- under her own basket. The fish comes to look
		down = {
			Hat = { { 0, 0, 0, 0 }, { 0.6, 0, 0, 0 }, { 0.95, 0, 0, 0, y = 0.5 }, { 1.1, -6, 0, 0, y = -0.5, e = "in" } },
			Fish = { { 0, 0, 0, 0 }, { 0.6, 0, -60, 0, y = 0.6 }, { 1.2, -20, -120, 0, x = 0.8, y = -2.4, z = -1.8 } },
		},
	})
	-- caught in her own net, hung up by the feet; it lets go
	s:clip("spawn", {
		length = 1.3, fade = 0,
		keys = {
			Root = { { 0, 0, 0, 0, y = 9 }, { 0.4, 0, 0, 0, y = 1.4, e = "in" }, { 0.52, 0, 0, 0, y = 2.2, e = "out" }, { 0.66, 0, 0, 0, y = 1.8 }, { 0.84, 0, 0, 0, y = 0, e = "in" } },
			Hips = { { 0, 180, 200, 0, y = 1 }, { 0.4, 180, 90, 0, y = 1 }, { 0.62, 180, 0, 0, y = 1 }, { 0.84, 366, 0, 0, y = -0.6, e = "in" }, { 0.85, 6, 0, 0, y = -0.6, e = "hold" }, { 1.02, -4, 0, 0, y = 0.12, e = "out" }, { 1.2, 0, 0, 0 } },
			ArmL = { { 0, 170, 0, -30 }, { 0.62, 160, 0, -50 }, { 0.84, 40, 0, -80 }, { 1.2, 0, 0, 0 } }, ArmR = { { 0, 170, 0, 30 }, { 0.62, 160, 0, 50 }, { 0.84, 40, 0, 80 }, { 1.2, 0, 0, 0 } },
			LegL = { { 0, 4, 0, 6 }, { 0.62, 4, 0, 6 }, { 0.84, 60, 0, -14 }, { 1.05, 0, 0, 0 } }, LegR = { { 0, 4, 0, -6 }, { 0.62, 4, 0, -6 }, { 0.84, 50, 0, 14 }, { 1.05, 0, 0, 0 } },
			Head = { { 0, -10, 0, 0 }, { 0.5, 20, 0, 0 }, { 0.84, -20, 0, 0 }, { 1.0, 10, 0, 0, e = "out" }, { 1.2, 0, 0, 0 } },
			Hat = { { 0, 0, 0, 0 }, { 0.84, 0, 0, 0 }, { 1.0, 0, 90, 0, y = 0.8, e = "out" }, { 1.14, 0, 0, 0, e = "in" } },
			Fish = { { 0, 0, 0, 0, y = 5 }, { 0.9, 0, -60, 0, y = 0.4 }, { 1.25, 0, 0, 0 } },
		},
		faces = { { 0, "hurt" }, { 0.9, "open" }, { 1.1, "happy" }, { 1.25, "open" } }, cues = { { 0.4, "whoosh" }, { 0.84, "land" }, { 1.14, "tick" } },
	})
	-- swings the net round and round over the basket, the fish dances along
	s:clip("cheer", {
		length = 1, loop = true,
		keys = {
			Hips = { { 0, -6, 0, 5, y = -0.18 }, { 0.25, 4, 0, 0, y = 0.4, e = "out" }, { 0.5, -6, 0, -5, y = -0.18, e = "in" }, { 0.75, 4, 0, 0, y = 0.4, e = "out" }, { 1, -6, 0, 5, y = -0.18, e = "in" } },
			ArmR = { { 0, 14, 0, 98 } }, ForeR = { { 0, -58, 0, 0 } }, HandR = { { 0, 0, 0, 0 }, { 0.5, 0, 180, 0 }, { 1, 0, 360, 0 } }, Net = { { 0, -28, 0, 14 } },
			ArmL = { { 0, 60, 0, -40 }, { 0.25, 150, 0, -30, e = "out" }, { 0.5, 60, 0, -40 }, { 0.75, 150, 0, -30, e = "out" }, { 1, 60, 0, -40 } },
			LegL = { { 0, 0, 0, -6 }, { 0.25, 56, 0, -14, e = "out" }, { 0.5, 0, 0, -6 }, { 1, 0, 0, -6 } }, LegR = { { 0, 0, 0, 6 }, { 0.5, 0, 0, 6 }, { 0.75, 56, 0, 14, e = "out" }, { 1, 0, 0, 6 } },
			Head = { { 0, 0, 0, -8 }, { 0.25, 12, 0, 0 }, { 0.5, 0, 0, 8 }, { 0.75, 12, 0, 0 }, { 1, 0, 0, -8 } },
			Fish = { { 0, 0, 0, 0 }, { 0.25, 0, -90, 0, x = 1.8, y = 1.4, z = -1.2 }, { 0.5, 0, -180, 0, x = 3.6 }, { 0.75, 0, -270, 0, x = 1.8, y = 1.4, z = 1.4 }, { 1, 0, -360, 0 } },
			Fin = { { 0, 0, 40, 0 }, { 0.12, 0, -40, 0 }, { 0.25, 0, 40, 0 }, { 0.37, 0, -40, 0 }, { 0.5, 0, 40, 0 }, { 0.62, 0, -40, 0 }, { 0.75, 0, 40, 0 }, { 0.87, 0, -40, 0 }, { 1, 0, 40, 0 } },
		},
		faces = { { 0, "happy" } }, cues = { { 0.02, "step" }, { 0.5, "step" } },
	})
	Moves.settle(s)

	-- ───── aura: the bait light sways, bubbles follow the fish, something always drips out of the net ─────
	s:aura(function(d, t, c)
		local p = c.power
		local lure = c.socket("Lure").Position
		d:ball(lure, 0.9 + 0.12 * math.sin(t * 3), Color3.fromHex("4AA393"), 0.18 * p)
		d:light(lure, Color3.fromHex("4AA393"), 8, (0.3 + 0.06 * math.sin(t * 5)) * p)
		local fishAt = c.bone("Fish").Position
		for i = 1, if c.low then 2 else 4 do
			local age = (t * 0.8 + i * 0.25) % 1
			d:ball(fishAt + Vector3.new(math.sin(i * 2.6 + t) * 0.3, 0.2 + 1.3 * age, math.cos(i * 1.9) * 0.3), 0.1 + 0.14 * age, Color3.fromHex("8CC4D6"), 0.8 * (1 - age) * p, "glass")
		end
		local floor = c.root.Position.Y + 0.1
		for i = 1, if c.low then 1 else 3 do
			local age = (t * 0.8 + i / 3) % 1
			local from = (c.bone("Cape3") * CFrame.new((i - 2) * 0.9, -0.2, 0)).Position
			local y = from.Y - 7 * age * age
			if y > floor then
				d:ball(Vector3.new(from.X, y, from.Z), 0.15, Color3.fromHex("8CC4D6"), p)
			else
				d:ring(CFrame.new(from.X, floor, from.Z), 0.15 + 0.7 * age, 0.08, Color3.fromHex("8CC4D6"), (1 - age) * p)
			end
		end
	end)
end
