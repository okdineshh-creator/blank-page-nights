--!strict
-- Grandmother Crease: a tiny, sweet old lady on top of a coat that is folded like a paper lantern, eight pleats tall.
-- She can fold it flat or let it shoot up to the treetops. A paper crane lives on her shoulder.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parent.Knights.Parts.moves)

local PAPER, RED, TEAL, GOLD = Color3.fromHex("FFF6E2"), Color3.fromHex("D0313E"), Color3.fromHex("2E9A94"), Color3.fromHex("E2B04A")
local PLEATS, SEGMENTS = 8, 5

return function(s: Kit.Builder)
	s:palette({
		skin = "F3C9A6", paper = "FFF6E2", paperDeep = "D8C6A0", red = "D0313E", redDeep = "8E1F36", teal = "2E9A94", tealDeep = "15545C",
		gold = "E2B04A", ink = "2B2140", glow = "FFE2A6", eye = "3C6E6A", cheek = "EE8E7A",
	})
	s.info.height, s.info.radius = 15, 3.4

	s:bone("Hips", "Root", { 0, 1.0, 0 })
	-- small slippers that only show when she walks
	s:mirror(function(side, L)
		s:bone("Foot" .. L, "Hips", { side * 0.8, -0.7, -0.5 })
		s:ball("Foot" .. L, { 0.95, 0.6, 1.5 }, { 0, 0, -0.2 }, "tealDeep")
		s:ball("Foot" .. L, { 0.36, 0.36, 0.36 }, { 0, 0.22, -0.8 }, "gold", { d = 2 })
	end)

	-- the coat: every pleat is its own bone, so it can stretch, bend and fold
	local parent = "Hips"
	local bands = { { "red", "redDeep" }, { "red", "redDeep" }, { "teal", "tealDeep" }, { "red", "redDeep" }, { "red", "redDeep" }, { "teal", "tealDeep" }, { "red", "redDeep" }, { "red", "redDeep" } }
	for i = 1, PLEATS do
		local name = "Pleat" .. i
		s:bone(name, parent, { 0, if i == 1 then 0.1 else 1.15, 0 })
		local r = 3.25 - i * 0.2
		local tall = if i >= 7 then 1.5 else 2.3
		s:cone(name, r, tall, { 0, 0, 0 }, bands[i][1])
		s:cone(name, r, if i == 1 then 1.3 else 2.1, { 0, 0, 0 }, bands[i][2], { rot = { 180, 0, 0 } })
		s:cyl(name, r * 2 + 0.1, 0.13, { 0, 0, 0 }, "gold", { mat = "metal", d = if i % 2 == 1 then 1 else 2 })
		parent = name
	end
	-- cut-paper flowers on the front of the coat
	for i, p in { { 2, -1.1, 0.42 }, { 4, 0.9, 0.42 }, { 5, -0.7, 0.4 }, { 7, 0.5, 0.4 } } do
		local r = 3.25 - p[1] * 0.2
		local at = CFrame.Angles(0, -p[2] * 0.4, 0) * CFrame.new(0, p[3], -r * 0.86)
		s:cyl("Pleat" .. p[1], 0.72, 0.12, { at.X, at.Y, at.Z }, "paper", { rot = { 34, math.deg(-p[2] * 0.4), 0 }, d = 2 })
		s:cyl("Pleat" .. p[1], 0.3, 0.2, { at.X, at.Y, at.Z }, "glow", { mat = "neon", rot = { 34, math.deg(-p[2] * 0.4), 0 }, d = if i % 2 == 0 then 3 else 2, shadow = false })
	end

	-- shoulders and shawl
	s:bone("Chest", parent, { 0, 1.1, 0 })
	s:ball("Chest", { 3.0, 1.9, 2.4 }, { 0, 0.1, 0 }, "red")
	s:cone("Chest", 2.05, 1.9, { 0, -0.05, 0 }, "teal")
	s:cyl("Chest", 4.16, 0.14, { 0, -0.05, 0 }, "gold", { mat = "metal", d = 2 })
	for i = 1, 9 do
		local a = (i / 9 + 0.055) * 2 * math.pi
		s:cone("Chest", 0.42, 0.75, { math.sin(a) * 1.82, -0.08, math.cos(a) * 1.82 }, "paper", { rot = { 180, 0, 0 }, d = if i % 2 == 0 then 2 else 3 })
	end
	s:ball("Chest", { 0.66, 0.66, 0.4 }, { 0, 0.62, -1.18 }, "gold", { mat = "metal" })
	s:ball("Chest", { 0.42, 0.42, 0.4 }, { 0, 0.62, -1.28 }, "glow", { mat = "neon", d = 2, shadow = false })

	-- the head: far too big, far too kind
	s:bone("Head", "Chest", { 0, 1.15, -0.1 })
	s:cyl("Head", 1.0, 0.7, { 0, 0, 0 }, "paper")
	s:ball("Head", { 2.6, 2.4, 2.4 }, { 0, 1.15, 0 }, "skin")
	s:ball("Head", { 2.8, 2.1, 2.3 }, { 0, 1.6, 0.36 }, "paper")
	s:mirror(function(side)
		s:ball("Head", { 1.5, 1.0, 0.9 }, { side * 0.62, 2.12, -0.62 }, "paper", { rot = { -20, side * 18, side * -30 } })
		s:ball("Head", { 0.8, 0.9, 0.8 }, { side * 1.3, 0.86, 0.2 }, "paper")
		s:ball("Head", { 0.42, 0.42, 0.42 }, { side * 1.42, 0.3, 0.1 }, "gold", { mat = "metal", d = 2 })
		-- round spectacles that flash when she means it
		s:cyl("Head", 1.08, 0.1, { side * 0.56, 1.2, -1.14 }, "gold", { mat = "metal", rot = { 90, side * -10, 0 } })
		s:cyl("Head", 0.92, 0.14, { side * 0.56, 1.2, -1.15 }, "paper", { rot = { 90, side * -10, 0 }, d = 2 })
		s:cyl("Head", 0.94, 0.3, { side * 0.56, 1.2, -1.15 }, "glow", { mat = "neon", rot = { 90, side * -10, 0 }, face = "angry", shadow = false, on = "full" })
		s:ball("Head", { 0.52, 0.3, 0.14 }, { side * 0.88, 0.62, -0.98 }, "cheek", { rot = { 0, side * -34, 0 }, d = 2, shadow = false, on = "full" })
	end)
	s:box("Head", { 0.3, 0.08, 0.1 }, { 0, 1.24, -1.24 }, "gold", { mat = "metal", d = 2 })
	s:ball("Head", { 0.4, 0.34, 0.36 }, { 0, 0.86, -1.22 }, "cheek", { d = 2, on = "full" })
	s:eyes("Head", { 0.56, 1.2, -1.24 }, { 0.42, 0.54 }, "eye", { white = "paper", tilt = -4, turn = 8, brow = "paperDeep", on = "full" })
	s:mask("Head", { 2.44, 2.1, 1.1 }, { 0, 1.0, -0.74 }, { glow = "glow", drop = 0.04 })
	s:curve("Head", { { -0.36, 0.5, -1.12, 0.08 }, { 0, 0.36, -1.18, 0.1 }, { 0.36, 0.5, -1.12, 0.08 } }, 3, "redDeep", { face = "open|blink", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.86, 0.46, 0.16 }, { 0, 0.42, -1.1 }, "redDeep", { face = "angry|happy", d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.6, 0.14, 0.1 }, { 0, 0.54, -1.18 }, "paper", { face = "angry|happy", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.42, 0.42, 0.16 }, { 0, 0.4, -1.1 }, "redDeep", { face = "hurt", d = 2, shadow = false, on = "full" })
	-- bun with two folding fans in it
	s:bone("Bun", "Head", { 0, 2.55, 0.3 })
	s:ball("Bun", { 1.7, 1.3, 1.6 }, { 0, 0.42, 0 }, "paper")
	s:cyl("Bun", 1.3, 0.2, { 0, 0, 0 }, "red")
	s:mirror(function(side, L)
		s:bone("Fan" .. L, "Bun", { side * 0.56, 0.5, 0 }, { 0, 0, side * -52 })
		for i = -2, 2 do
			local turn = math.rad(i * 17)
			s:box("Fan" .. L, { 0.36, 1.5, 0.07 }, { math.sin(turn) * 0.8, math.cos(turn) * 0.8, i % 2 * 0.06 }, if i % 2 == 0 then "red" else "gold", { rot = { 0, 0, -i * 17 }, d = if i % 2 == 0 then 1 else 2 })
		end
		s:ball("Fan" .. L, { 0.3, 0.3, 0.3 }, { 0, 0.06, 0 }, "tealDeep", { d = 2 })
	end)
	s:sway({ "Bun" }, { stiff = 90, damp = 6, lift = 14, wind = 1 })

	-- sleeves, folded the same way as the coat
	s:mirror(function(side, L)
		local up = "Chest"
		for i = 1, SEGMENTS do
			local name = "Sleeve" .. L .. i
			s:bone(name, up, if i == 1 then { side * 1.35, 0.3, 0 } else { 0, -0.86, 0 }, if i == 1 then { 6, side * 8, side * 30 } else { if side > 0 then 8 else 12, 0, side * -7 })
			local r = 0.62 + i * 0.05
			if i < SEGMENTS then
				s:cone(name, r, 1.0, { 0, -0.36, 0 }, "red", { d = 1 })
				s:cone(name, r, 1.0, { 0, -0.36, 0 }, "redDeep", { rot = { 180, 0, 0 } })
			else
				-- a wide mouth with a small hand in it
				s:cone(name, 1.24, 2.3, { 0, -1.5, 0 }, "teal")
				s:cyl(name, 2.54, 0.2, { 0, -1.5, 0 }, "gold", { mat = "metal" })
				s:cyl(name, 2.1, 0.24, { 0, -1.5, 0 }, "ink", { d = 2 })
			end
			up = name
		end
		s:bone("Hand" .. L, up, { 0, -1.8, 0 })
		s:ball("Hand" .. L, { 0.82, 0.86, 0.6 }, { 0, 0, 0 }, "skin")
		s:ball("Hand" .. L, { 0.28, 0.6, 0.28 }, { side * -0.36, -0.06, -0.1 }, "skin", { rot = { 0, 0, side * 30 }, d = 2 })
	end)

	-- the crane on her shoulder
	s:bone("Bird", "Chest", { 1.5, 0.9, -0.3 }, { 0, 24, 0 })
	s:tri("Bird", { 0, 0.5, -0.2 }, { 0, 0, 0.5 }, { 0, -0.1, -0.4 }, 0.16, "paper")
	s:tri("Bird", { 0, 0.1, -0.3 }, { 0, 1.0, -0.9 }, { 0, 0.3, -0.1 }, 0.1, "paper", { d = 2 })
	s:cone("Bird", 0.08, 0.36, { 0, 0.98, -0.88 }, "gold", { rot = { -120, 0, 0 }, d = 2 })
	s:tri("Bird", { 0, 0.05, 0.3 }, { 0, 0.8, 1.1 }, { 0, 0.3, 0.1 }, 0.08, "teal", { d = 2 })
	s:mirror(function(side, L)
		s:bone("Wing" .. L, "Bird", { side * 0.06, 0.24, 0 }, { 0, 0, side * 24 })
		s:tri("Wing" .. L, { 0, 0, -0.34 }, { 0, 0, 0.36 }, { side * 1.15, 0.2, 0.1 }, 0.06, if side > 0 then "teal" else "paper")
	end)

	s:trail("HandR", { 0, 1.2, 0 }, { 0, -0.6, 0 }, "gold")
	s:trail("HandL", { 0, 1.2, 0 }, { 0, -0.6, 0 }, "gold")
	s:socket("Hand", "HandR", { 0, -0.4, 0 })
	s:socket("HandL", "HandL", { 0, -0.4, 0 })
	s:socket("Mouth", "Head", { 0, 0.5, -1.4 })
	s:socket("Top", "Head", { 0, 4.4, 0 })
	-- ───── poses ─────
	-- the whole coat at once: lean forward (-) or back, bend to a side, turn, and how much every pleat opens (+) or folds (-)
	local function coat(lean: number, side: number, turn: number, open: number): any
		local pose: any = { Chest = { lean / 9, turn / 9, side / 9, 0, open * 0.5, 0 } }
		for i = 1, PLEATS do
			pose["Pleat" .. i] = { lean / 9, turn / 9, side / 9, 0, if i == 1 then 0 else open, 0 }
		end
		return pose
	end
	-- one sleeve: swing forward, out to the side, bend in every fold, stretch in every fold
	local function sleeve(L: string, swing: number, out: number, bend: number, long: number): any
		local side = if L == "R" then 1 else -1
		local pose: any = { ["Sleeve" .. L .. 1] = { swing, 0, side * out } }
		for i = 2, SEGMENTS do
			pose["Sleeve" .. L .. i] = { bend, 0, 0, 0, -long, 0 }
		end
		return pose
	end
	local function both(swing: number, out: number, bend: number, long: number): any
		return Moves.join(sleeve("L", swing, out, bend, long), sleeve("R", swing, out, bend, long))
	end
	local REST = {}

	-- ───── animation ─────
	local breath: { any } = { { "WingL", "rz", 6, 1.5 }, { "WingR", "rz", -6, 1.5 }, { "Head", "rz", 2.5, 6 }, { "SleeveL1", "rx", 3, 3 }, { "SleeveR1", "rx", 3, 3, 0.3 } }
	for i = 1, PLEATS do
		table.insert(breath, { "Pleat" .. i, "rz", 1.3, 6, -i * 0.05 })
		table.insert(breath, { "Pleat" .. i, "y", 0.05, 3, -i * 0.07 })
	end
	local flaps = { { 0, 0, 0, 0 }, { 2.6, 0, 0, 0 } }
	for i = 0, 5 do
		table.insert(flaps, { 2.7 + i * 0.12, 0, 0, if i % 2 == 0 then -50 else 34 })
	end
	table.insert(flaps, { 3.6, 0, 0, 0 })
	s:clip("idle", {
		length = 6, loop = true, waves = breath,
		keys = Moves.join(
			-- folds something in her lap, then the crane tells her a joke
			Moves.poses({ { 0, REST }, { 0.5, both(20, -12, 12, 0) }, { 0.8, both(24, -18, 14, 0) }, { 1.1, both(18, -10, 12, 0) }, { 1.4, both(24, -18, 14, 0) }, { 1.7, both(18, -10, 12, 0) }, { 2.3, REST }, { 6, REST } }),
			{
				Head = { { 0, 0, 0, 0 }, { 0.5, -14, 0, 0 }, { 1.8, -14, 0, 0 }, { 2.5, 0, -34, -8 }, { 3.6, 0, -34, -12 }, { 3.9, 14, -10, 0, e = "back" }, { 4.1, 4, -10, 0 }, { 4.3, 14, -10, 0 }, { 4.5, 4, -10, 0 }, { 5, 0, 0, 0 }, { 6, 0, 0, 0 } },
				Bird = { { 0, 0, 0, 0 }, { 2.6, 0, 0, 0 }, { 2.9, 0, 40, 0, y = 0.7, e = "out" }, { 3.4, 0, 40, 0, y = 0.5 }, { 3.6, 0, 40, 0, e = "in" }, { 4.8, 0, 0, 0 } },
				WingL = flaps, WingR = Moves.flip(flaps),
			}
		),
		faces = { { 0, "open" }, { 3.8, "happy" }, { 4.9, "open" } }, cues = { { 0.8, "crumple" }, { 1.4, "crumple" } },
	})
	-- glides; the folds run up and down her coat, two slippers hurry below
	local glide: { any } = { { "Head", "rz", -5, 1.1 }, { "Head", "y", 0.1, 0.55 }, { "SleeveL1", "rx", 12, 1.1 }, { "SleeveR1", "rx", 12, 1.1, 0.5 }, { "WingL", "rz", 26, 0.55 }, { "WingR", "rz", -26, 0.55 } }
	for i = 1, PLEATS do
		table.insert(glide, { "Pleat" .. i, "y", 0.17, 0.55, -i * 0.1 })
		table.insert(glide, { "Pleat" .. i, "rz", 1.6, 1.1, -i * 0.06 })
		table.insert(glide, { "Pleat" .. i, "rx", -1.2, 100, 0.25 })
	end
	s:clip("walk", {
		length = 1.1, loop = true, waves = glide,
		keys = { FootL = { { 0, 0, 0, 0, z = -1.1 }, { 0.55, 0, 0, 0, z = 0.9 }, { 0.8, 20, 0, 0, y = 0.4, z = 0 } }, FootR = { { 0, 0, 0, 0, z = 0.9 }, { 0.27, 20, 0, 0, y = 0.4, z = 0 }, { 0.55, 0, 0, 0, z = -1.1 } } },
		cues = { { 0.03, "tap" }, { 0.58, "tap" } },
	})
	-- leans back like a tree in the wind and throws one sleeve the length of the room
	s:clip("attack1", {
		length = 2.7, hit = 1.2,
		keys = Moves.poses({
			{ 0, REST }, { 0.45, Moves.join(coat(44, -8, -30, 0.16), sleeve("R", 150, 44, 4, 0.35), sleeve("L", 40, 10, 6, 0), { Head = { -16, 14, 0 } }), "out" },
			{ 1.07, Moves.join(coat(66, -14, -48, 0.24), sleeve("R", 172, 54, 6, 0.6), sleeve("L", 60, 16, 6, 0), { Head = { -30, 24, 0 } }) },
			{ 1.2, Moves.join(coat(-96, 4, 20, 0.02), sleeve("R", 134, 64, -4, 1.3), sleeve("L", -40, 40, -10, 0.2), { Head = { 58, 0, 0 } }), "in" },
			{ 1.3, Moves.join(coat(-108, 4, 24, 0.02), sleeve("R", 132, 66, -5, 1.6), sleeve("L", -56, 46, -10, 0.2), { Head = { 66, 0, 0 } }), "out" },
			{ 1.66, Moves.join(coat(-96, 4, 20, 0), sleeve("R", 134, 64, -4, 1.0), sleeve("L", -40, 40, -10, 0.1), { Head = { 60, 0, 0 } }) },
			{ 2.05, Moves.join(coat(14, 0, -6, 0.12), sleeve("R", 30, 10, 0, 0), sleeve("L", 0, 10, 0, 0)), "out" }, { 2.35, coat(-5, 0, 0, -0.04) }, { 2.6, REST },
		}),
		faces = { { 0, "open" }, { 1.0, "angry" }, { 1.9, "open" } }, cues = { { 0.1, "crumple" }, { 0.5, "breath" }, { 1.12, "swing" }, { 1.2, "crash" }, { 1.8, "flip" } },
	})
	-- folds, folds, folds, throws both sleeves up, and conducts the flock down
	local function beat(L: string): any
		local other = if L == "L" then "R" else "L"
		return Moves.join(coat(-14, if L == "L" then 12 else -12, 0, 0.06), sleeve(L, 84, 50, -2, 0.3), sleeve(other, 150, 72, 4, 0.1), { Head = { 4, if L == "L" then 16 else -16, 0 } })
	end
	local flock: { any } = {
		{ 0, REST }, { 0.2, Moves.join(coat(-16, 0, 0, -0.1), both(34, -16, 14, 0), { Head = { -14, 0, 0 } }), "out" }, { 0.3, Moves.join(coat(-16, 4, 0, -0.14), both(28, -10, 12, 0), { Head = { -16, 0, 0 } }) },
		{ 0.4, Moves.join(coat(-18, -4, 0, -0.18), both(36, -18, 14, 0), { Head = { -16, 0, 0 } }) }, { 0.5, Moves.join(coat(-18, 4, 0, -0.22), both(28, -10, 12, 0), { Head = { -18, 0, 0 } }) },
		{ 0.68, Moves.join(coat(-26, 0, 0, -0.42), both(10, -10, 14, 0), { Head = { -24, 0, 0 } }), "out" }, { 0.82, Moves.join(coat(24, 0, 0, 0.3), both(166, 60, 0, 0.4), { Head = { 22, 0, 0 } }), "in" }, { 0.96, Moves.join(coat(28, 0, 0, 0.34), both(170, 72, 0, 0.45), { Head = { 26, 0, 0 } }), "out" },
	}
	for i = 0, 6 do
		table.insert(flock, { 1.1 + i * 0.22, beat(if i % 2 == 0 then "R" else "L"), "back" })
	end
	table.insert(flock, { 2.85, REST })
	s:clip("attack2", {
		length = 3, hit = 1.1, keys = Moves.poses(flock), faces = { { 0, "open" }, { 0.75, "happy" }, { 2.6, "open" } },
		cues = { { 0.2, "crumple" }, { 0.35, "crumple" }, { 0.5, "crumple" }, { 0.82, "throw" }, { 1.1, "whoosh" }, { 1.54, "whoosh" }, { 1.98, "whoosh" }, { 2.42, "whoosh" } },
	})
	-- folds herself flat, then springs open. Twice
	local flat = Moves.join(coat(0, 0, 0, -0.9), both(54, -20, 12, 0), { Head = { -16, 0, 0 } })
	local wide = Moves.join(coat(6, 0, 0, 0.5), both(16, 72, -4, 0.5), { Head = { 14, 0, 0 }, FanL = { 0, 0, 26 }, FanR = { 0, 0, -26 } })
	s:clip("attack3", {
		length = 3.3, hit = 1.2,
		keys = Moves.poses({
			{ 0, REST }, { 0.2, coat(0, 0, 0, 0.12), "out" }, { 0.62, Moves.join(flat, coat(0, 0, 0, -0.74)), "in" }, { 1.07, flat }, { 1.2, wide, "in" }, { 1.3, Moves.join(wide, coat(8, 0, 0, 0.62)), "out" },
			{ 1.55, Moves.join(wide, coat(4, 0, 0, 0.3)) }, { 1.97, Moves.join(flat, coat(0, 0, 40, -0.92)), "in" }, { 2.1, Moves.join(wide, coat(8, 0, -20, 0.62)), "in" }, { 2.2, Moves.join(wide, coat(12, 0, -20, 0.78)), "out" }, { 2.5, Moves.join(wide, coat(4, 0, -8, 0.3)) }, { 3.1, REST },
		}),
		faces = { { 0, "blink" }, { 1.15, "happy" }, { 1.6, "blink" }, { 2.05, "angry" }, { 2.8, "open" } }, cues = { { 0.4, "crumple" }, { 1.2, "unfold" }, { 1.75, "crumple" }, { 2.1, "unfold" } },
	})
	-- crumples up like a letter she does not like, gets smaller and smaller, and bursts
	local function crush(open: number, mess: number): any
		local pose = Moves.join(coat(-20, 0, 0, open), both(70, -30, 24, 0), { Head = { -30, mess * 8, mess * 10 } })
		for i = 1, PLEATS do
			local way = if i % 2 == 0 then 1 else -1
			local p = pose["Pleat" .. i]
			pose["Pleat" .. i] = { p[1] + way * 9 * mess, i * 14 * mess, way * 16 * mess, way * 0.2 * mess, p[5], 0 }
		end
		return pose
	end
	s:clip("attack4", {
		length = 3.4, hit = 1.7,
		keys = Moves.poses({
			{ 0, REST }, { 0.24, coat(14, 0, 0, 0.16), "out" }, { 0.5, crush(-0.5, 0.8), "in" }, { 0.62, crush(-0.42, 0.6) }, { 0.86, crush(-0.76, 1.1), "in" }, { 0.96, crush(-0.7, 0.9) }, { 1.16, crush(-0.9, 1.3), "in" },
			{ 1.24, crush(-0.86, 1.2) }, { 1.32, crush(-0.92, 1.35) }, { 1.4, crush(-0.87, 1.2) }, { 1.48, crush(-0.94, 1.4) }, { 1.57, crush(-0.98, 1.5) },
			{ 1.7, Moves.join(coat(20, 0, 0, 0.7), both(150, 60, -6, 0.8), { Head = { 28, 0, 0 }, FanL = { 0, 0, 40 }, FanR = { 0, 0, -40 } }), "in" }, { 1.84, Moves.join(coat(28, 0, 0, 0.92), both(158, 74, -8, 1.0), { Head = { 34, 0, 0 }, FanL = { 0, 0, 46 }, FanR = { 0, 0, -46 } }), "out" },
			{ 2.3, Moves.join(coat(16, 0, 0, 0.5), both(130, 66, -6, 0.5), { Head = { 20, 0, 0 }, FanL = { 0, 0, 30 }, FanR = { 0, 0, -30 } }) }, { 2.75, coat(-8, 0, 0, -0.1) }, { 3.0, coat(3, 0, 0, 0.05) }, { 3.25, REST },
		}),
		faces = { { 0, "open" }, { 0.4, "hurt" }, { 1.62, "angry" }, { 2.6, "happy" }, { 3.2, "open" } },
		cues = { { 0.5, "crumple" }, { 0.86, "crumple" }, { 1.16, "crumple" }, { 1.4, "crumple" }, { 1.7, "burst" } },
	})
	-- a small parcel with a bun on it. Pop, pop, pop, and a good long stretch
	local shut = Moves.join(coat(0, 0, 0, -0.97), both(60, -24, 14, 0), { Head = { -26, 0, 0 } })
	s:clip("intro", {
		length = 3.9, fade = 0,
		keys = Moves.poses({
			{ 0, shut }, { 0.55, shut }, { 0.72, Moves.join(shut, coat(0, 5, 0, -0.62), { Head = { 6, 0, 8 } }), "back" }, { 0.95, Moves.join(shut, coat(0, 4, 0, -0.68), { Head = { 4, 20, 0 } }) }, { 1.12, Moves.join(shut, coat(0, -6, 0, -0.34), { Head = { 6, -20, -8 } }), "back" }, { 1.35, Moves.join(shut, coat(0, -5, 0, -0.4), { Head = { 6, -20, 0 } }) },
			{ 1.56, Moves.join(coat(6, 0, 0, 0.26), both(20, 0, 6, 0)), "back" }, { 1.8, coat(0, 0, 0, 0) }, { 2.3, Moves.join(coat(24, 10, 0, 0.3), both(158, 64, 2, 0.5), { Head = { 26, 0, 8 } }), "out" }, { 2.75, Moves.join(coat(26, -10, 0, 0.36), both(162, 72, 2, 0.6), { Head = { 28, 0, -8 } }) },
			{ 3.0, coat(-10, 0, 0, -0.12), "in" }, { 3.3, Moves.join(sleeve("R", 96, -26, 18, 0), { Head = { -6, 0, 0 } }) }, { 3.55, Moves.join(sleeve("R", 100, -26, 18, 0), { Head = { 6, 0, 0 } }) }, { 3.9, REST },
		}),
		faces = { { 0, "blink" }, { 0.72, "open" }, { 2.1, "blink" }, { 2.35, "hurt" }, { 2.95, "happy" }, { 3.6, "open" } }, cues = { { 0.72, "unfold" }, { 1.12, "unfold" }, { 1.56, "unfold" }, { 2.2, "breath" }, { 3.4, "tick" } },
	})
	-- the spectacles light up and she grows until she blocks out the sky
	s:clip("roar", {
		length = 2.3,
		keys = Moves.poses({
			{ 0, REST }, { 0.3, Moves.join(flat, coat(-20, 0, 0, -0.8)), "in" }, { 0.46, Moves.join(flat, coat(-20, 0, 0, -0.86)) }, { 0.62, Moves.join(coat(16, 0, 0, 0.9), both(160, 72, -4, 0.9), { Head = { 10, 0, 0 }, FanL = { 0, 0, 40 }, FanR = { 0, 0, -40 }, Bird = { 0, 0, 0, 0, 4, 0 } }), "in" },
			{ 0.8, Moves.join(coat(-34, 0, 0, 0.8), both(136, 66, -10, 0.8), { Head = { 10, 0, 0 }, FanL = { 0, 0, 44 }, FanR = { 0, 0, -44 }, Bird = { 0, 0, 0, 0, 3, 0 } }), "back" }, { 1.7, Moves.join(coat(-40, 0, 0, 0.86), both(136, 72, -10, 0.9), { Head = { 14, 0, 0 }, FanL = { 0, 0, 44 }, FanR = { 0, 0, -44 }, Bird = { 0, 0, 0, 0, 2, 0 } }) }, { 2.2, REST },
		}),
		waves = { { "Head", "rz", 4, 0.1 }, { "Pleat3", "rz", 2, 0.12 }, { "Pleat6", "rz", 2, 0.12, 0.5 } },
		faces = { { 0, "open" }, { 0.5, "angry" }, { 2.0, "open" } }, cues = { { 0.2, "crumple" }, { 0.6, "unfold" }, { 0.8, "scream" } },
	})
	-- a spring that was hit: the bend runs up and down until it is used up
	s:clip("stagger", {
		length = 1.1, fade = 0.03,
		keys = Moves.poses({
			{ 0, REST }, { 0.1, Moves.join(coat(70, 12, 0, 0.06), both(80, 50, 10, 0.2), { Head = { 34, 0, 0 } }), "out" }, { 0.32, Moves.join(coat(-54, -10, 0, -0.2), both(30, 10, 14, 0), { Head = { -30, 0, 0 } }) },
			{ 0.52, Moves.join(coat(34, 8, 0, 0.1), both(40, 30, 0, 0), { Head = { 16, 0, 10 } }) }, { 0.7, Moves.join(coat(-18, -6, 0, -0.06), { Head = { -8, 0, -8 } }) }, { 0.86, coat(8, 0, 0, 0.03) }, { 1.05, REST },
		}),
		faces = { { 0, "hurt" }, { 0.8, "open" } }, cues = { { 0.05, "crumple" }, { 0.32, "flip" } },
	})
	-- folds herself away, one pleat after the other, and nods off. The crane keeps watch on her bun
	local neat = Moves.join(both(56, -22, 14, 0), { Head = { -14, 0, 14 } })
	local tidy = Moves.poses({ { 0, REST }, { 0.12, Moves.join(both(60, 40, 0, 0), { Head = { 26, 0, 0 } }), "out" }, { 0.6, both(20, 10, 4, 0) }, { 1.1, both(56, -22, 14, 0) }, { 2.4, both(56, -22, 14, 0) }, { 2.8, neat }, { 3.4, neat } })
	for i = 1, PLEATS do
		local at = 0.8 + i * 0.17
		tidy["Pleat" .. i] = { { 0, 0, 0, 0 }, { 0.12, 6, 0, 1, e = "out" }, { 0.5, -2, 0, 0 }, { at - 0.14, -1, 0, 0 }, { at, 0, 0, 0, y = if i == 1 then 0 else -1.0, e = "in" }, { at + 0.1, 0, 0, 0, y = if i == 1 then 0 else -0.92, e = "out" }, { at + 0.2, 0, 0, 0, y = if i == 1 then 0 else -0.98 } }
	end
	tidy.Bird = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0, y = 1.4, e = "out" }, { 1.6, 0, 60, 0, x = -0.6, y = 4.2, z = 1 }, { 2.6, 0, 0, 0, x = -1.6, y = 4.6, z = 0.2, e = "out" } }
	s:clip("fall", {
		length = 3.4, hold = true, keys = tidy, faces = { { 0, "hurt" }, { 0.5, "open" }, { 2.3, "blink" } },
		cues = { { 0.05, "crumple" }, { 1.14, "flip" }, { 1.31, "flip" }, { 1.48, "flip" }, { 1.65, "flip" }, { 1.82, "flip" }, { 1.99, "flip" }, { 2.16, "land" } },
	})
	Moves.settle(s)

	-- ───── aura: three cranes fly around her, and folded petals turn on the floor ─────
	s:aura(function(d, t, c)
		local p = c.power
		local middle = c.bone("Pleat5")
		for i = 1, if c.low then 1 else 3 do
			local tint = if i == 1 then PAPER elseif i == 2 then TEAL else RED
			local a = t * (0.9 + i * 0.12) + i * 2.1
			local r = 5 + i * 0.5
			local cf = CFrame.new(middle.X, middle.Y + 0.6 + (i - 2) * 2.6 + math.sin(t * 1.2 + i) * 0.7, middle.Z) * CFrame.Angles(0, -a, 0) * CFrame.new(r, 0, 0) * CFrame.Angles(0, 0, -0.3)
			local flap = math.sin(t * 7 + i * 2) * 0.6
			for side = -1, 1, 2 do
				d:box(cf * CFrame.Angles(0, side * 0.3, side * (0.3 + flap)) * CFrame.new(side * 0.75, 0, 0), Vector3.new(1.4, 0.05, 0.6), tint, p, "smooth")
			end
			d:box(cf, Vector3.new(0.2, 0.34, 1), tint, p, "smooth")
			d:box(cf * CFrame.new(0, 0.34, 0.75) * CFrame.Angles(-0.8, 0, 0), Vector3.new(0.12, 0.12, 0.9), tint, p, "smooth")
			d:box(cf * CFrame.new(0, 0.36, -0.75) * CFrame.Angles(0.8, 0, 0), Vector3.new(0.12, 0.12, 0.9), tint, p, "smooth")
		end
		local n = if c.low then 6 else 12
		for i = 1, n do
			local turn = c.root * CFrame.new(0, 0.12, 0) * CFrame.Angles(0, i / n * 2 * math.pi + t * 0.25, 0)
			d:box(turn * CFrame.new(0, 0, -4.4 - 0.2 * math.sin(t * 2 + i)) * CFrame.Angles(0, math.rad(45), 0), Vector3.new(0.7, 0.05, 0.7), if i % 2 == 0 then GOLD else RED, 0.8 * p, "smooth")
		end
		d:ring(c.root * CFrame.new(0, 0.1, 0), 3.8, 0.14, GOLD, 0.7 * p)
	end)
end
