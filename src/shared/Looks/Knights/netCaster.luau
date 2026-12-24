--!strict
-- Net Caster: a fisher girl under an upturned basket. Her net has caught a boot, a teapot and a clock, and never one fish.
-- Habit: a small fish made of water swims past her nose. She grabs it with both hands. She never has it.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)

local GONE = { 0, 0, 0, 0, 0, -60 }

return function(s: Kit.Builder)
	s:palette({
		skin = "F2C29C", wader = "F2B53A", dusk = "4A3A78", hair = "D9496A", wicker = "B9803F", weave = "8A5A2C", net = "F4E6C4",
		cork = "E0A56A", boot = "7A4630", tin = "8FB6C9", dark = "2A2148", eye = "2F8F86", cheek = "F08A78", water = "57C4EE", glow = "8CF5E0",
	})
	s.info.height = 5.7

	s:bone("Hips", "Root", { 0, 1.72, 0 })
	s:bone("Chest", "Hips", { 0, 0.5, 0 })
	s:bone("Neck", "Chest", { 0, 0.94, 0 })
	s:bone("Head", "Neck", { 0, 0.06, -0.04 })

	-- thick jumper, rubber trousers up to the ribs
	s:ball("Chest", { 1.16, 1.4, 0.92 }, { 0, 0.26, 0 }, "dusk")
	s:cyl("Chest", 1.26, 0.72, { 0, -0.06, 0 }, "wader")
	s:cyl("Chest", 1.34, 0.12, { 0, 0.3, 0 }, "cork", { d = 2 })
	s:ball("Hips", { 1.3, 1.0, 1.08 }, { 0, 0.02, 0 }, "wader")
	s:cyl("Neck", 0.84, 0.36, { 0, -0.04, 0 }, "dusk")
	s:mirror(function(side)
		s:box("Chest", { 0.17, 0.86, 0.1 }, { side * 0.34, 0.58, -0.4 }, "wader", { rot = { 24, 0, side * -5 } })
		s:cyl("Chest", 0.24, 0.1, { side * 0.36, 0.28, -0.6 }, "cork", { rot = { 90, 0, 0 }, d = 2 })
	end)

	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 0.62, 0.66, 0 }, { 8, 0, side * 14 })
		s:ball("Arm" .. L, { 0.54, 0.54, 0.54 }, { 0, 0, 0 }, "dusk")
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.04, -0.68, 0 } }, 0.38, 0.4, "dusk")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -0.68, 0 }, { if side > 0 then 58 else 26, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.5, 0 } }, 0.42, 0.3, "dusk")
		s:cyl("Fore" .. L, 0.46, 0.2, { 0, -0.5, 0 }, "wader", { d = 2 })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.74, 0 })
		s:ball("Hand" .. L, { 0.52, 0.52, 0.52 }, { 0, 0, 0 }, "cork")
		s:ball("Hand" .. L, { 0.19, 0.34, 0.19 }, { side * -0.24, 0.04, -0.12 }, "cork", { rot = { 20, 0, side * 30 }, d = 2 })
		s:bone("Leg" .. L, "Hips", { side * 0.38, -0.16, 0 })
		s:tube("Leg" .. L, { { 0, 0.1, 0 }, { side * 0.02, -0.9, 0 } }, 0.66, 0.72, "wader")
		s:cyl("Leg" .. L, 0.84, 0.16, { side * 0.02, -0.72, 0 }, "cork", { d = 2 })
		s:bone("Foot" .. L, "Leg" .. L, { side * 0.03, -1.22, 0 })
		s:ball("Foot" .. L, { 0.72, 0.84, 0.8 }, { 0, 0.08, 0.02 }, "wader")
		s:ball("Foot" .. L, { 0.76, 0.6, 1.26 }, { 0, -0.06, -0.3 }, "wader")
		s:box("Foot" .. L, { 0.6, 0.14, 1.3 }, { 0, -0.27, -0.2 }, "boot", { d = 2 })
	end)

	-- head: freckles, a plaster on the nose, one tooth of her own
	s:ball("Head", { 1.6, 1.5, 1.46 }, { 0, 0.72, 0 }, "skin")
	s:ball("Head", { 1.72, 1.2, 1.3 }, { 0, 0.96, 0.22 }, "hair")
	s:cone("Head", 0.3, 0.7, { -0.34, 1.24, -0.6 }, "hair", { rot = { -16, 0, 206 }, shadow = false })
	s:cone("Head", 0.3, 0.86, { 0.1, 1.3, -0.66 }, "hair", { rot = { -18, 0, 168 }, shadow = false })
	s:cone("Head", 0.28, 0.66, { 0.46, 1.2, -0.54 }, "hair", { rot = { -14, 0, 146 }, shadow = false })
	s:mirror(function(side, L)
		s:ball("Head", { 0.34, 0.46, 0.2 }, { side * 0.8, 0.66, -0.02 }, "skin", { d = 2 })
		s:ball("Head", { 0.3, 0.14, 0.1 }, { side * 0.5, 0.46, -0.58 }, "cheek", { d = 3, shadow = false, on = "full" })
		-- braids with corks, so the head floats
		s:bone("Braid" .. L, "Head", { side * 0.72, 0.5, 0.26 }, { -8, 0, side * 16 })
		s:ball("Braid" .. L, { 0.42, 0.52, 0.42 }, { 0, -0.14, 0 }, "hair")
		s:ball("Braid" .. L, { 0.38, 0.5, 0.38 }, { 0, -0.48, 0 }, "hair")
		s:bone("Tip" .. L, "Braid" .. L, { 0, -0.7, 0 })
		s:ball("Tip" .. L, { 0.34, 0.46, 0.34 }, { 0, -0.12, 0 }, "hair", { d = 2 })
		s:ball("Tip" .. L, { 0.5, 0.42, 0.5 }, { 0, -0.46, 0 }, "cork")
		s:cone("Tip" .. L, 0.17, 0.44, { 0, -0.62, 0 }, "hair", { rot = { 180, 0, 0 }, d = 2 })
		s:sway({ "Braid" .. L, "Tip" .. L }, { stiff = 50, damp = 5, lift = 34, wind = 5 })
	end)
	s:eyes("Head", { 0.33, 0.72, -0.7 }, { 0.32, 0.46 }, "eye", { brow = "hair", tilt = 2, turn = 16, on = "full" })
	s:mask("Head", { 1.48, 1.24, 0.7 }, { 0, 0.62, -0.44 }, { glow = "glow", drop = -0.06 })
	s:ball("Head", { 0.18, 0.16, 0.18 }, { 0, 0.52, -0.76 }, "cheek", { d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.34, 0.12, 0.06 }, { 0, 0.58, -0.79 }, "net", { rot = { -8, 0, 12 }, d = 3, shadow = false, on = "full" })
	s:box("Head", { 0.32, 0.06, 0.06 }, { 0.02, 0.3, -0.7 }, "dark", { rot = { 0, 0, 5 }, face = "open|blink|angry", d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.08, 0.09, 0.06 }, { 0.1, 0.25, -0.71 }, "net", { face = "open|blink|angry", d = 3, shadow = false, on = "full" })
	s:ball("Head", { 0.3, 0.34, 0.1 }, { 0, 0.27, -0.67 }, "dark", { face = "hurt", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.56, 0.36, 0.12 }, { 0, 0.29, -0.66 }, "dark", { face = "happy", d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.12, 0.12, 0.08 }, { 0.1, 0.4, -0.71 }, "net", { face = "happy", d = 3, shadow = false, on = "full" })

	-- the basket: worn upside down, its handle is the chin strap. On top a rod with a light for bait
	s:bone("Hat", "Head", { 0, 1.32, 0.2 }, { 11, 0, -5 })
	s:cyl("Hat", 2.4, 0.2, { 0, 0, 0 }, "wicker")
	s:cyl("Hat", 2.54, 0.13, { 0, -0.05, 0 }, "weave")
	s:cyl("Hat", 1.9, 0.62, { 0, 0.34, 0 }, "wicker")
	for i = 0, 7 do
		local a = i * math.pi / 4 + 0.2
		s:box("Hat", { 0.16, 0.66, 0.07 }, { 0.95 * math.sin(a), 0.34, 0.95 * math.cos(a) }, "weave", { rot = { 0, math.deg(a), 0 }, d = 2 })
	end
	s:cyl("Hat", 1.98, 0.12, { 0, 0.42, 0 }, "weave")
	s:ball("Hat", { 1.9, 0.44, 1.9 }, { 0, 0.64, 0 }, "wicker")
	s:mirror(function(side)
		s:tube("Hat", { { side * 0.98, 0, -0.16 }, { side * 0.86, -0.8, -0.2 }, { side * 0.44, -1.3, -0.18 } }, 0.12, 0.12, "weave", { d = 2 })
	end)
	s:bone("Rod", "Hat", { 0.2, 0.74, -0.1 }, { -30, 0, 0 })
	s:curve("Rod", { { 0, 0, 0, 0.16 }, { 0, 0.72, -0.1, 0.13 }, { 0, 1.2, -0.6, 0.1 }, { 0, 1.3, -1.24, 0.08 } }, 5, "weave")
	s:bone("Lure", "Rod", { 0, 1.3, -1.24 }, { 20, 0, 0 })
	s:cyl("Lure", 0.05, 0.6, { 0, -0.3, 0 }, "net", { d = 2 })
	s:ball("Lure", { 0.42, 0.46, 0.42 }, { 0, -0.76, 0 }, "glow", { mat = "neon" })
	s:cyl("Lure", 0.46, 0.14, { 0, -0.66, 0 }, "hair")
	s:sway({ "Rod" }, { stiff = 90, damp = 5, lift = 10, wind = 2 })
	s:sway({ "Lure" }, { stiff = 40, damp = 3, lift = 30, wind = 5, hang = 1 })

	-- the net on her back, dragging everything she ever caught
	s:bone("Cape", "Chest", { 0, 0.74, 0.44 }, { -14, 0, 0 })
	s:tube("Cape", { { -0.66, 0.02, -0.12 }, { 0, 0.14, 0.1 }, { 0.66, 0.02, -0.12 } }, 0.26, 0.26, "net")
	s:bone("Cape2", "Cape", { 0, -1.1, 0.06 }, { -6, 0, 0 })
	s:bone("Cape3", "Cape2", { 0, -1.0, 0 }, { -10, 0, 0 })
	for i = -2, 2 do
		s:tube("Cape", { { i * 0.3, 0, 0.04 }, { i * 0.42, -1.12, 0.1 } }, 0.08, 0.08, "net", { d = if i % 2 == 0 then 1 else 2 })
		s:tube("Cape2", { { i * 0.42, 0, 0.04 }, { i * 0.5, -1.02, 0.04 } }, 0.08, 0.08, "net", { d = if i % 2 == 0 then 1 else 2 })
	end
	s:tube("Cape", { { -0.78, -0.56, 0.02 }, { 0, -0.6, 0.14 }, { 0.78, -0.56, 0.02 } }, 0.08, 0.08, "net", { d = 2 })
	s:tube("Cape2", { { -0.94, -0.06, 0 }, { 0, -0.1, 0.12 }, { 0.94, -0.06, 0 } }, 0.08, 0.08, "net")
	s:tube("Cape2", { { -1.02, -0.62, 0 }, { 0, -0.66, 0.1 }, { 1.02, -0.62, 0 } }, 0.08, 0.08, "net", { d = 2 })
	s:tube("Cape3", { { -1.08, 0, 0 }, { 0, -0.06, 0.1 }, { 1.08, 0, 0 } }, 0.1, 0.1, "net")
	for i = -1, 1 do
		s:ball("Cape3", { 0.26, 0.26, 0.26 }, { i * 0.94, -0.1, 0.04 }, "tin", { mat = "metal", d = 2 })
	end
	-- an old boot
	s:bone("Boot", "Cape", { 0.42, -0.92, 0.3 }, { 0, 90, 30 })
	s:cyl("Boot", 0.44, 0.7, { 0, 0.2, 0 }, "boot")
	s:ball("Boot", { 0.46, 0.4, 0.82 }, { 0, -0.18, -0.22 }, "boot")
	s:cyl("Boot", 0.36, 0.05, { 0, 0.55, 0 }, "dark", { d = 2 })
	-- a teapot
	s:ball("Cape", { 0.62, 0.54, 0.56 }, { -0.4, -0.52, 0.3 }, "tin", { mat = "metal" })
	s:cone("Cape", 0.12, 0.46, { -0.62, -0.5, 0.36 }, "tin", { mat = "metal", rot = { 0, 0, 58 }, d = 2 })
	s:ball("Cape", { 0.16, 0.16, 0.16 }, { -0.36, -0.22, 0.3 }, "hair", { d = 2 })
	-- a clock that stopped
	s:cyl("Cape2", 0.76, 0.24, { -0.22, -0.5, 0.2 }, "hair", { rot = { 84, 0, 10 } })
	s:cyl("Cape2", 0.6, 0.27, { -0.22, -0.5, 0.21 }, "net", { rot = { 84, 0, 10 }, d = 2 })
	s:box("Cape2", { 0.06, 0.24, 0.06 }, { -0.2, -0.42, 0.36 }, "dark", { d = 3 })
	s:sway({ "Cape", "Cape2", "Cape3" }, { stiff = 54, damp = 6, lift = 34, wind = 4 })

	-- the throwing net, gathered in her fist
	s:bone("Net", "HandR", { 0, -0.06, 0 }, { -66, 0, -14 })
	s:cone("Net", 0.52, 1.3, { 0, -1.24, 0 }, "net", { a = 0.45, shadow = false })
	for i = 0, 5 do
		local a = i * math.pi / 3
		s:tube("Net", { { 0, 0.1, 0 }, { 0.5 * math.sin(a), -1.24, 0.5 * math.cos(a) } }, 0.07, 0.07, "net", { d = if i % 2 == 0 then 1 else 2 })
		s:ball("Net", { 0.24, 0.24, 0.24 }, { 0.52 * math.sin(a), -1.3, 0.52 * math.cos(a) }, "tin", { mat = "metal", d = if i % 2 == 0 then 1 else 2 })
	end
	s:ball("Net", { 0.3, 0.3, 0.3 }, { 0, 0.16, 0 }, "hair", { d = 2 })
	s:sway({ "Net" }, { stiff = 70, damp = 5, lift = 40, wind = 3 })
	s:trail("Net", { 0, -0.5, 0 }, { 0, -1.4, 0 }, "glow")

	-- the one that always gets away
	s:bone("Fish", "Root", { -1.8, 4.6, -0.6 })
	s:ball("Fish", { 0.3, 0.46, 0.76 }, { 0, 0, 0 }, "water", { mat = "glass", a = 0.8 })
	s:tri("Fish", { 0, 0.22, 0 }, { 0, 0.46, 0.3 }, { 0, 0.14, 0.34 }, 0.06, "glow", { d = 2 })
	s:ball("Fish", { 0.34, 0.11, 0.11 }, { 0, 0.08, -0.24 }, "dark", { d = 2, shadow = false })
	s:bone("Fin", "Fish", { 0, 0, 0.34 })
	s:tri("Fin", { 0, 0, -0.06 }, { 0, 0.26, 0.36 }, { 0, -0.26, 0.36 }, 0.07, "glow")

	s:socket("Hand", "Net", { 0, -1, 0 })
	s:socket("Mouth", "Head", { 0, 0.3, -0.8 })
	s:socket("Top", "Head", { 0, 2.4, 0 })
	s:socket("Lure", "Lure", { 0, -0.76, 0 })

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
		low = 1.0, fall = "front",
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
		d:ball(lure, 0.9 + 0.12 * math.sin(t * 3), Color3.fromHex("8CF5E0"), 0.18 * p)
		d:light(lure, Color3.fromHex("8CF5E0"), 8, (0.3 + 0.06 * math.sin(t * 5)) * p)
		local fishAt = c.bone("Fish").Position
		for i = 1, if c.low then 2 else 4 do
			local age = (t * 0.8 + i * 0.25) % 1
			d:ball(fishAt + Vector3.new(math.sin(i * 2.6 + t) * 0.3, 0.2 + 1.3 * age, math.cos(i * 1.9) * 0.3), 0.1 + 0.14 * age, Color3.fromHex("A6E6FF"), 0.8 * (1 - age) * p, "glass")
		end
		local floor = c.root.Position.Y + 0.1
		for i = 1, if c.low then 1 else 3 do
			local age = (t * 0.8 + i / 3) % 1
			local from = (c.bone("Cape3") * CFrame.new((i - 2) * 0.9, -0.2, 0)).Position
			local y = from.Y - 7 * age * age
			if y > floor then
				d:ball(Vector3.new(from.X, y, from.Z), 0.15, Color3.fromHex("A6E6FF"), p)
			else
				d:ring(CFrame.new(from.X, floor, from.Z), 0.15 + 0.7 * age, 0.08, Color3.fromHex("A6E6FF"), (1 - age) * p)
			end
		end
	end)
end
