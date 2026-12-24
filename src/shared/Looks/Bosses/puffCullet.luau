--!strict
-- Puff Cullet: a glass-blower who holds his breath for a living. The cheeks are glass too, and the fire is in there.
-- They swell out of the head when he breathes in: a small ball always shows, a big one waits inside.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parent.Knights.Parts.moves)

local GLASS, PALE = Color3.fromHex("FF8FC0"), Color3.fromHex("FFE0F0")
local FLAME, HOT, STEAM = Color3.fromHex("FF7A1A"), Color3.fromHex("FFD27A"), Color3.fromHex("F4E4E8")

return function(s: Kit.Builder)
	s:palette({
		skin = "F4A582", skinDeep = "D9785E", glass = "FF8FC0", hot = "FFB347", flame = "FF7A1A", cream = "FFE6C2", apron = "7A3A2A", apronDeep = "4E2230",
		teal = "2F8F9A", coal = "2B2434", brass = "DBA445", glow = "FFD27A", eye = "3E7FB0", lip = "C83E5A",
	})
	s.info.height, s.info.radius = 11, 3

	s:bone("Hips", "Root", { 0, 2.0, 0 })
	s:bone("Chest", "Hips", { 0, 0.7, 0 })

	-- a small body under a big apron
	s:ball("Chest", { 3.1, 3.0, 2.7 }, { 0, 0.65, 0 }, "cream")
	s:cyl("Chest", 2.94, 0.26, { 0, 1.1, 0 }, "teal", { d = 2 })
	s:cyl("Chest", 3.12, 0.26, { 0, 0.5, 0 }, "teal", { d = 2 })
	s:ball("Hips", { 2.9, 1.7, 2.5 }, { 0, -0.05, 0 }, "teal")
	s:cyl("Hips", 2.86, 0.34, { 0, 0.5, 0 }, "apronDeep", { d = 2 })
	s:soft("Chest", { 2.0, 1.7, 0.3 }, { 0, 0.62, -1.26 }, "apron", 0.1, { rot = { 4, 0, 0 } })
	s:bone("Apron", "Hips", { 0, 0.3, -1.3 })
	s:soft("Apron", { 2.5, 1.9, 0.26 }, { 0, -0.8, -0.04 }, "apron", 0.1)
	s:box("Apron", { 1.0, 0.7, 0.14 }, { 0.5, -0.5, -0.2 }, "apronDeep", { d = 2 })
	s:box("Apron", { 0.16, 1.0, 0.12 }, { 0.3, -0.2, -0.28 }, "brass", { mat = "metal", rot = { 0, 0, 8 }, d = 2 })
	s:box("Apron", { 0.16, 1.0, 0.12 }, { 0.66, -0.2, -0.28 }, "brass", { mat = "metal", rot = { 0, 0, -8 }, d = 2 })
	s:sway({ "Apron" }, { stiff = 80, damp = 6, lift = 40, wind = 3 })
	-- knotted neckerchief
	s:bone("Neck", "Chest", { 0, 1.95, 0 })
	s:cyl("Neck", 2.1, 0.5, { 0, 0, 0 }, "lip")
	s:tri("Neck", { -0.9, 0.1, -0.95 }, { 0.9, 0.1, -0.95 }, { 0.1, -1.05, -1.3 }, 0.14, "lip")

	s:mirror(function(side, L)
		s:bone("Leg" .. L, "Hips", { side * 0.82, -0.3, 0 })
		s:ball("Leg" .. L, { 1.5, 1.6, 1.5 }, { 0, -0.2, 0 }, "teal")
		s:cyl("Leg" .. L, 1.0, 0.5, { 0, -0.9, 0 }, "cream", { d = 2 })
		-- wooden clogs with turned-up toes
		s:bone("Foot" .. L, "Leg" .. L, { side * 0.06, -1.2, 0 })
		s:ball("Foot" .. L, { 1.5, 1.0, 1.7 }, { 0, 0, -0.1 }, "brass")
		s:curve("Foot" .. L, { { 0, -0.1, -0.5, 1.2 }, { 0, -0.12, -1.3, 1.0 }, { 0, 0.34, -1.75, 0.5 } }, 3, "brass")
		s:box("Foot" .. L, { 1.24, 0.26, 2.2 }, { 0, -0.42, -0.4 }, "apronDeep", { d = 2 })
		-- arms: long, rolled sleeves, leather gloves
		s:bone("Arm" .. L, "Chest", { side * 1.42, 1.42, 0 }, if side > 0 then { 3.9, -1.7, 53.6 } else { 8, 0, -22 })
		s:ball("Arm" .. L, { 1.3, 1.2, 1.3 }, { 0, 0, 0 }, "cream")
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.06, -1.6, 0 } }, 0.9, 0.74, "skin")
		s:cyl("Arm" .. L, 1.1, 0.4, { 0, -0.62, 0 }, "teal", { d = 2 })
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.06, -1.6, 0 }, if side > 0 then { 78.2, -7.1, -16.9 } else { 40, 0, 10 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -1.1, 0 } }, 0.78, 0.8, "skin")
		s:cone("Fore" .. L, 0.95, 1.3, { 0, -1.45, 0 }, "apron")
		s:bone("Hand" .. L, "Fore" .. L, { 0, -1.7, 0 })
		s:ball("Hand" .. L, { 1.4, 1.5, 1.2 }, { 0, 0, 0 }, "apron")
		s:ball("Hand" .. L, { 0.5, 1.0, 0.54 }, { side * -0.62, 0.1, -0.16 }, "apron", { rot = { 10, 0, side * 30 } })
	end)

	-- a head like a blown jug, handles for ears
	s:bone("Head", "Neck", { 0, 0.15, 0 })
	s:ball("Head", { 5.1, 4.7, 4.6 }, { 0, 2.2, 0 }, "skin")
	s:ball("Head", { 4.2, 2.6, 4.0 }, { 0, 1.35, 0.1 }, "skinDeep", { d = 2 })
	s:mirror(function(side)
		s:curve("Head", { { side * 2.2, 3.3, 0.3, 0.42 }, { side * 3.2, 3.7, 0.3, 0.42 }, { side * 3.5, 2.5, 0.3, 0.42 }, { side * 2.3, 1.7, 0.3, 0.42 } }, 9, "skinDeep")
		-- hair like two flames
		s:cone("Head", 0.8, 2.3, { side * 1.9, 3.3, 0.9 }, "flame", { rot = { 24, 0, side * -48 } })
		s:cone("Head", 0.66, 1.8, { side * 1.5, 2.6, 1.7 }, "flame", { rot = { 60, 0, side * -52 }, d = 2 })
	end)
	-- the valve on top: brass collar, short chimney, lid
	s:bone("Cap", "Head", { 0, 4.35, 0.1 }, { -4, 0, 7 })
	s:cyl("Cap", 2.5, 0.5, { 0, 0, 0 }, "brass", { mat = "metal" })
	s:cyl("Cap", 1.7, 1.5, { 0, 0.8, 0 }, "coal", { mat = "metal" })
	s:cyl("Cap", 1.9, 0.26, { 0, 1.45, 0 }, "brass", { mat = "metal", d = 2 })
	s:cyl("Cap", 1.3, 0.2, { 0, 1.52, 0 }, "hot", { mat = "neon", d = 2, shadow = false })
	s:bone("Lid", "Cap", { 0, 1.62, 0.8 })
	s:cone("Lid", 1.2, 0.7, { 0, 0.1, -0.8 }, "brass", { mat = "metal" })
	s:ball("Lid", { 0.42, 0.42, 0.42 }, { 0, 0.86, -0.8 }, "coal", { d = 2 })

	-- face
	s:eyes("Head", { 0.82, 2.75, -2.1 }, { 0.86, 1.02 }, "eye", { tilt = 4, turn = 14, on = "full" })
	s:mirror(function(side, L)
		s:bone("Brow" .. L, "Head", { side * 0.95, 3.55, -2.0 }, { 0, side * -16, side * -10 })
		s:ball("Brow" .. L, { 1.5, 0.6, 0.6 }, { 0, 0, -0.06 }, "flame", { on = "full" })
		s:cone("Brow" .. L, 0.3, 1.1, { side * 0.5, 0.1, -0.04 }, "flame", { rot = { 0, 0, side * -62 }, on = "full" })
	end)
	s:ball("Head", { 0.86, 0.74, 0.8 }, { 0, 2.0, -2.35 }, "lip", { on = "full" })
	s:mask("Head", { 4.5, 3.9, 2.0 }, { 0, 2.3, -1.36 }, { glow = "glow", drop = -0.1 })
	-- lips that never close
	s:bone("Lips", "Head", { 0, 0.95, -2.05 }, { -6, 0, 0 })
	s:cyl("Lips", 1.0, 0.7, { 0, 0, 0.05 }, "lip", { rot = { 90, 0, 0 } })
	s:cyl("Lips", 0.56, 0.8, { 0, 0, -0.02 }, "coal", { rot = { 90, 0, 0 }, shadow = false })
	-- the cheeks are lamps: a brass ring, a glass bulb, fire inside
	s:mirror(function(side, L)
		s:cyl("Head", 2.2, 0.8, { side * 1.78, 1.5, -1.39 }, "brass", { mat = "metal", rot = { 90, side * -52, 0 } })
		s:bone("Cheek" .. L, "Head", { side * 2.2, 1.5, -1.72 }, { 0, side * -52, 0 })
		s:ball("Cheek" .. L, { 2.4, 2.4, 2.4 }, { 0, 0, 0 }, "glass", { mat = "glass", a = 0.55 })
		s:cone("Cheek" .. L, 0.62, 1.7, { 0, -0.72, 0 }, "hot", { mat = "neon" })
		s:cone("Cheek" .. L, 0.4, 1.0, { 0.3, -0.72, -0.1 }, "flame", { mat = "neon", rot = { 0, 0, -14 }, d = 2, shadow = false })
		s:cone("Cheek" .. L, 0.4, 1.1, { -0.3, -0.72, -0.1 }, "flame", { mat = "neon", rot = { 0, 0, 14 }, d = 2, shadow = false })
		-- the big breath, hidden in the head until he takes it
		s:bone("Puff" .. L, "Head", { side * 0.35, 1.9, 0 })
		s:ball("Puff" .. L, { 3.9, 3.7, 3.7 }, { 0, 0, 0 }, "glass", { mat = "glass", a = 0.6 })
		s:ball("Puff" .. L, { 2.3, 2.7, 2.3 }, { 0, -0.2, 0 }, "flame", { mat = "neon", d = 2 })
	end)

	-- a small bubble he keeps in his mouth
	s:bone("Bubble", "Lips", { 0, 0, 1.4 })
	s:ball("Bubble", { 1.1, 1.1, 1.1 }, { 0, 0, 0 }, "glass", { mat = "glass", a = 0.5 })

	-- blowpipe: longer than he is, with a hot gather on the end
	s:bone("Pipe", "HandR", { 0, -0.1, -0.2 }, { -81.9, -18.1, -40.4 })
	s:cyl("Pipe", 0.36, 8.4, { 0, 1.6, 0 }, "brass", { mat = "metal" })
	s:cyl("Pipe", 0.56, 1.7, { 0, 0, 0 }, "coal", { d = 2 })
	s:cyl("Pipe", 0.6, 0.4, { 0, -2.6, 0 }, "coal", { mat = "metal", d = 2 })
	s:cyl("Pipe", 0.6, 0.5, { 0, 4.3, 0 }, "coal", { mat = "metal", d = 2 })
	s:bone("Gather", "Pipe", { 0, 6.3, 0 })
	s:ball("Gather", { 2.0, 2.2, 2.0 }, { 0, 0.35, 0 }, "glass", { mat = "glass", a = 0.62 })
	s:ball("Gather", { 1.3, 1.5, 1.3 }, { 0, 0.2, 0 }, "hot", { mat = "neon" })

	s:trail("Pipe", { 0, 4.4, 0 }, { 0, 7.4, 0 }, "glass")
	s:socket("Hand", "Gather", { 0, 0.4, 0 })
	s:socket("Mouth", "Lips", { 0, 0, -0.5 })
	s:socket("Top", "Cap", { 0, 2.8, 0 })
	s:socket("CheekL", "CheekL", { -1, 0, 0 })
	s:socket("CheekR", "CheekR", { 1, 0, 0 })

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
		waves = { { "Hips", "y", 0.07, 1.6 }, { "Chest", "rx", 2, 1.6, 0.2 }, { "CheekL", "z", 0.09, 1.6, 0.1 }, { "CheekR", "z", 0.09, 1.6, 0.2 }, { "Cap", "rz", 2, 3.2 }, { "BrowL", "y", 0.05, 3.2 }, { "BrowR", "y", 0.05, 3.2, 0.3 } },
		keys = J(
			Moves.poses({
				{ 0, {} }, { 0.7, {} }, { 1.15, J(cheeks(0.42), { Chest = { 10, 0, 0 }, Head = { 8, 0, 0 } }), "back" }, { 1.3, J(cheeks(0.46), { Chest = { 12, 0, 0 }, Head = { 9, 0, 0 } }) },
				{ 1.6, J(cheeks(-0.7), lips(0.5), { Chest = { -8, 0, 0 }, Head = { 2, 0, 0 } }), "out" }, { 2.2, { Head = { 16, 0, 0 }, BrowL = { 0, 0, 0, 0, 0.35 }, BrowR = { 0, 0, 0, 0, 0.35 } } },
				{ 3.3, { Head = { 26, 0, 6 }, BrowL = { 0, 0, 0, 0, 0.4 }, BrowR = { 0, 0, 0, 0, 0.4 } } }, { 3.9, { Head = { 6, 0, 0 }, BrowL = { 0, 0, -16, 0.2, -0.1 }, BrowR = { 0, 0, 16, -0.2, -0.1 } } },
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
	local play = { Chest = { 6, 24, 0 }, Head = { 10, -22, 0 }, ArmR = { 106.2, 0, 21.3 }, ForeR = { -68.8, 0, 6.4 }, Pipe = { -114.2, -18.5, -15.8, 0.7, -0.51, -0.97 }, ArmL = { 96, 0, 20 }, ForeL = { -20, 0, 20 }, LegL = { 10, 0, -10 }, LegR = { -14, 0, 10 } }
	local function sip(k: number): any
		return J(play, cheeks(k), { Chest = { 14, 24, 0 }, Hips = { 6, 0, 0, 0, 0.12, 0.2 } })
	end
	local function puff(): any
		return J(play, cheeks(-0.6), { Chest = { -8, 22, 0 }, Head = { 20, -22, 0 }, Hips = { -6, 0, 0, 0, -0.1, -0.35 }, BrowL = { 0, 0, 0, 0, 0.3 }, BrowR = { 0, 0, 0, 0, 0.3 } })
	end
	local bubbles: { any } = { { 0, {} }, { 0.26, J(play, cheeks(0.2)), "back" } }
	for _, at in { 0.52, 0.82, 1.12 } do
		table.insert(bubbles, { at - 0.12, sip(0.6), "out" })
		table.insert(bubbles, { at, puff(), "in" })
	end
	-- the last one is the biggest, and he can hardly hold it
	for _, row in { { 1.27, sip(1), "out" }, { 1.4, J(puff(), { Hips = { -12, 0, 0, 0, -0.2, -0.6 } }), "in" }, { 1.5, J(puff(), { Hips = { 8, 0, 0, 0, 0, 0.7 } }), "out" }, { 1.8, sip(0.5) }, { 1.92, puff(), "in" }, { 2.2, sip(0.5) }, { 2.32, puff(), "in" }, { 2.6, J(play, cheeks(0.1)) }, { 3.0, {} } } do
		table.insert(bubbles, row)
	end
	s:clip("attack1", {
		length = 3.1, hit = 1.4, keys = Moves.poses(bubbles), faces = { { 0, "open" }, { 0.3, "blink" }, { 1.18, "angry" }, { 1.5, "happy" }, { 2.8, "open" } },
		cues = { { 0.4, "breath" }, { 0.52, "note" }, { 0.82, "note" }, { 1.12, "note" }, { 1.4, "note" }, { 1.92, "note" }, { 2.32, "note" } },
	})

	-- one breath in, all the way from the toes, and one breath out
	local function fill(k: number, shake: number): any
		return J(cheeks(k), {
			Hips = { 4 + 12 * k, 0, shake * 2, shake * 0.06, 0.5 * k, 0.4 * k }, Chest = { 20 * k, 0, 0 }, Head = { 16 * k, 0, shake * 3 }, ArmR = { -34.9 * k, 0, 33.7 * k }, ForeR = { -39.7 * k, 0, 0 }, Pipe = { -28.9 * k, -2.6 * k, -50.3 * k },
			ArmL = { -63 * k, 0, -68 * k }, LegL = { -14 * k, 0, -8 }, LegR = { -14 * k, 0, 8 }, FootL = { -26 * k, 0, 0 }, FootR = { -26 * k, 0, 0 }, Apron = { -20 * k, 0, 0 }, BrowL = { 0, 0, -10 * k, 0, 0.3 * k }, BrowR = { 0, 0, 10 * k, 0, 0.3 * k },
		})
	end
	local function blow(k: number, back: number, shake: number): any
		return J(cheeks(k), lips(0.75), {
			Hips = { -14, 0, 0, shake * 0.08, -0.3, -0.7 + back }, Chest = { -18, 0, shake * 2 }, Head = { 20, 0, shake * 3 }, ArmR = { -39.9, 0, 0 }, ForeR = { -73, 0, 0 }, Pipe = { -102.7, -16.8, -16.3 }, ArmL = { -46.6, 0, -27 }, ForeL = { -37.7, 0, 0 },
			LegL = { 34, 0, -10 }, LegR = { -34, 0, 12 }, FootR = { 26, 0, 0 }, FootL = { -16, 0, 0 }, Apron = { 50, 0, 0 }, BrowL = { 0, 0, 18, 0.2, -0.24 }, BrowR = { 0, 0, -18, -0.2, -0.24 },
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
			LegL = { 24 * kick, 0, -14 }, LegR = { -24 * kick, 0, 14 }, FootL = { 24, 0, 0 }, FootR = { 24, 0, 0 }, BrowL = { 0, 0, -14 * k, 0, 0.4 * k }, BrowR = { 0, 0, 14 * k, 0, 0.4 * k },
		})
	end
	local clap = J(cheeks(-0.7), lips(0.5), {
		Hips = { -4, 0, 0, 0, 2.7, 0 }, Chest = { -6, 0, 0 }, Head = { 10, 0, 0 }, ArmR = { 78.5, 0, 62.4 }, ForeR = { -47.2, 0, 7.6 }, Pipe = { -9.8, 29.4, -74.7 }, ArmL = { 115.2, 0, -48.1 }, ForeL = { -5.7, 0, 3.3 },
		LegL = { 50, 0, -10 }, LegR = { 50, 0, 10 }, FootL = { -20, 0, 0 }, FootR = { -20, 0, 0 }, Lid = { 110, 0, 0 }, BrowL = { 0, 0, 20, 0.2, -0.2 }, BrowR = { 0, 0, -20, -0.2, -0.2 },
	})
	local tumble = J(cheeks(-0.3), { Chest = { 14, 0, 0 }, Head = { 20, 0, 0 }, ArmR = { 16, 0, 40 }, ForeR = { -60, 0, 0 }, Pipe = { -48, -7, -20 }, ArmL = { 40, 0, -90 }, LegL = { 60, 0, -24 }, LegR = { 30, 0, 24 } })
	local sit = J(cheeks(0.2), { Hips = { 14, 0, 0, 0, -1.25, 0.4 }, Chest = { -10, 0, 0 }, Head = { -8, 0, 0 }, ArmL = { 10, 0, -50 }, ArmR = { 0, 0, 10 }, LegL = { 76, 0, -26 }, LegR = { 76, 0, 26 }, FootL = { 20, 0, -10 }, FootR = { 20, 0, 10 }, Lid = { 30, 0, 0 } })
	s:clip("attack3", {
		length = 2.9, hit = 1.1,
		keys = Moves.poses({
			{ 0, {} }, { 0.16, J(cheeks(-1), { Hips = { -8, 0, 0, 0, -0.6 }, Chest = { -16, 0, 0 }, LegL = { 30, 0, -14 }, LegR = { 30, 0, 14 } }), "out" }, { 0.4, float(0.5, 1), "back" }, { 0.56, float(0.72, -1) }, { 0.72, float(0.88, 1) }, { 0.86, float(1, -1) }, { 0.97, float(1.08, 0.6) },
			{ 1.1, clap, "in" }, { 1.17, J(clap, cheeks(-1), { Hips = { -8, 0, 0, 0, 2.4, 0 } }), "out" },
			-- blown backwards head over heels
			{ 1.42, J(tumble, { Hips = { 170, 0, 20, 0, 3.6, 0.9 } }), "out" }, { 1.8, J(sit, { Hips = { 374, 0, 0, 0, -1.25, 0.4 } }), "in" }, { 1.81, sit, "hold" }, { 1.92, J(sit, { Hips = { 8, 0, 0, 0, -0.75, 0.4 }, Lid = { 80, 0, 0 } }), "out" }, { 2.02, J(sit, { Lid = { 0, 0, 0 } }), "in" },
			{ 2.3, J(sit, { Head = { 14, 0, 8 } }) }, { 2.6, { Hips = { -8, 0, 0, 0, 0.2 }, Chest = { -8, 0, 0 } }, "back" }, { 2.85, {} },
		}),
		faces = { { 0, "blink" }, { 0.5, "hurt" }, { 1.06, "angry" }, { 1.2, "hurt" }, { 1.85, "blink" }, { 2.2, "happy" }, { 2.7, "open" } },
		cues = { { 0.24, "breath" }, { 0.6, "breath" }, { 1.1, "burst" }, { 1.8, "crash" }, { 2.02, "clank" } },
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
			{ 0.6, J(cheeks(1.1), { Hips = { 8, 0, 0, 0, 0.3 }, Chest = { 14, 0, 0 }, Head = { 14, 0, 0 }, Lid = { 118, 0, 0 }, ArmR = { 94.2, 0, 59 }, ForeR = { -81.6, 0, 0 }, Pipe = { -73.3, 4.6, -2.2 }, ArmL = { 120, 0, -50 }, ForeL = { 30, 0, 0 }, LegL = { 0, 0, -12 }, LegR = { 0, 0, 12 }, BrowL = { 0, 0, 24, 0.2, -0.2 }, BrowR = { 0, 0, -24, -0.2, -0.2 } }), "in" },
			{ 1.7, J(cheeks(0.9), { Hips = { 10, 0, 0, 0, 0.2 }, Chest = { 16, 0, 0 }, Head = { 16, 0, 0 }, Lid = { 112, 0, 0 }, ArmR = { 94.2, 0, 59 }, ForeR = { -81.6, 0, 0 }, Pipe = { -73.3, 4.6, -2.2 }, ArmL = { 124, 0, -56 }, ForeL = { 30, 0, 0 }, LegL = { 0, 0, -12 }, LegR = { 0, 0, 12 }, BrowL = { 0, 0, 24, 0.2, -0.2 }, BrowR = { 0, 0, -24, -0.2, -0.2 } }) }, { 1.85, { Lid = { 0, 0, 0 }, Hips = { 0, 0, 0, 0, -0.2 } }, "in" }, { 2.15, {} },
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
	local flat = J(cheeks(-1), { Hips = { 86, 0, 0, 0, -0.75, 1.5 }, Head = { -10, 0, 8 }, ArmL = { 60, 0, -60 }, ArmR = { 0, 0, 10 }, Pipe = { 30, 0, 0 }, LegL = { 10, 0, -14 }, LegR = { 4, 0, 14 }, FootL = { -16, 0, -10 }, FootR = { -16, 0, 10 }, Lid = { 60, 0, 0 } })
	local limp = Moves.poses({
		{ 0, {} }, { 0.12, J(slosh(1), { Hips = { 10, 0, 6, 0, 0, 0.4 }, Head = { 24, 20, 10 } }), "out" }, { 0.42, J(cheeks(1.15), { Hips = { 0, 0, 0, 0, 0.3 }, ArmL = { 100, 0, -20 }, LegL = { 10, 0, -8 }, LegR = { 10, 0, 8 } }) }, { 0.56, J(cheeks(1.2), { Hips = { 4, 0, 3, 0, 0.4 } }) },
		{ 0.8, J(loose, cheeks(0.9), { Hips = { -30, 80, -60, -3.4, 3.6, 0.6 } }), "out" }, { 1.02, J(loose, cheeks(0.6), { Hips = { 60, 200, 40, 2.8, 5.4, 2 } }) }, { 1.24, J(loose, cheeks(0.3), { Hips = { -40, 330, 90, -2, 4.4, 3 } }) }, { 1.44, J(loose, cheeks(0), { Hips = { 40, 440, -30, 1.8, 6.4, 1.6 } }) },
		{ 1.8, J(flat, { Hips = { 86, 360, 0, 0, -0.75, 1.5 } }), "in" }, { 1.81, flat, "hold" }, { 1.9, J(flat, { Hips = { 78, 0, 0, 0, -0.2, 1.5 }, LegL = { 40, 0, -20 }, LegR = { 34, 0, 20 }, Lid = { 100, 0, 0 } }), "out" }, { 2.02, J(flat, { Lid = { 0, 0, 0 } }), "in" }, { 3.4, J(flat, { Lid = { 0, 0, 0 } }) },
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
			d:cone(CFrame.new(at - Vector3.new(0, size * 0.3, 0)), size * 0.2, size * (0.6 + 0.12 * math.sin(t * 13 + i)), if i % 2 == 0 then HOT else FLAME, p)
			d:ball(at + Vector3.new(-0.22, 0.26, -0.22) * size, size * 0.2, PALE, 0.7 * p, "smooth")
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
