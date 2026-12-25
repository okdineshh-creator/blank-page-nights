--!strict
-- Grandmother Crease: the oldest lady of Paperwood, on top of a robe folded like a letter, eight pleats tall, written on from hem to throat.
-- She can fold it flat or let it shoot up to the treetops. A paper crane lives on her shoulder.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parent.Knights.Parts.moves)
local Human = require(script.Parent.Parent.Knights.Parts.human)

local PAPER, RED, TEAL, GOLD = Color3.fromHex("D8C7A0"), Color3.fromHex("9A2C3A"), Color3.fromHex("4E8088"), Color3.fromHex("C08A40")
local PLEATS, SEGMENTS = 8, 5
-- how wide every pleat is: a broad hem, a narrow waist, shoulders again
local RIM = { 3.7, 3.25, 2.85, 2.45, 2.1, 1.85, 1.75, 1.9 }

return function(s: Kit.Builder)
	s:palette({
		skin = "CDB49C", shade = "7C6256", hair = "BDB6AE", hairDeep = "8A8482", parch = "B9A984", parchDeep = "857656", wine = "5E1A26", wineDeep = "340F18",
		night = "21424B", nightDeep = "112329", gold = "9C7A3C", ink = "17131C", glow = "FFDC98", eye = "7FB4AC", red = "A8323E",
	})
	s.info.height, s.info.radius = 15, 3.4

	s:bone("Hips", "Root", { 0, 1.0, 0 })
	-- pointed shoes that only show when she walks
	s:mirror(function(side, L)
		s:bone("Foot" .. L, "Hips", { side * 0.8, -0.7, -0.5 })
		s:ball("Foot" .. L, { 0.84, 0.56, 1.3 }, { 0, 0, -0.1 }, "nightDeep")
		s:cone("Foot" .. L, 0.26, 0.9, { 0, -0.04, -0.6 }, "nightDeep", { rot = { -74, 0, 0 } })
	end)

	-- the robe: every pleat is its own bone, so it can stretch, bend and fold. A long letter runs down the front
	local parent = "Hips"
	for i = 1, PLEATS do
		local name, r = "Pleat" .. i, RIM[i]
		s:bone(name, parent, { 0, if i == 1 then 0.1 else 1.15, 0 })
		local dark = i % 3 == 0
		s:cone(name, r, if i >= 7 then 1.6 else 2.3, { 0, 0, 0 }, if dark then "night" else "wine")
		s:cone(name, r, if i == 1 then 1.3 else 2.1, { 0, 0, 0 }, if dark then "nightDeep" else "wineDeep", { rot = { 180, 0, 0 } })
		s:cyl(name, r * 2 + 0.08, 0.09, { 0, 0, 0 }, "gold", { mat = "metal", d = if i % 2 == 1 then 1 else 2 })
		-- two leaves of the letter: one on the upper fold, one on the lower
		for k = -1, 1, 2 do
			local rise, back = 0.58, 0.26 * r
			local tilt = math.deg(math.atan2(back, rise)) * k
			local long = math.sqrt(rise * rise + back * back)
			local wide = 0.5 + r * 0.26
			local at = CFrame.new(0, k * rise / 2, -r + back / 2) * CFrame.Angles(math.rad(tilt), 0, 0)
			local face = at * CFrame.new(0, 0, -0.07)
			s:box(name, { wide, long, 0.1 }, { face.X, face.Y, face.Z }, if k > 0 then "parch" else "parchDeep", { rot = { tilt, 0, 0 } })
			for line = 0, 1 do
				local ink = at * CFrame.new(0.05 * (i % 3 - 1), (line - 0.5) * long * 0.44, -0.13)
				s:box(name, { wide * (0.72 - 0.16 * ((i + line) % 3)), 0.07, 0.05 }, { ink.X, ink.Y, ink.Z }, "ink", { rot = { tilt, 0, 0 }, d = if line == 0 then 2 else 3, shadow = false })
			end
		end
		-- gold weights hold the big folds down
		if i == 2 or i == 4 then
			for n = 1, 7 do
				local a = n / 8 * 2 * math.pi
				s:cone(name, 0.13, 0.5, { -math.sin(a) * r * 0.99, 0, -math.cos(a) * r * 0.99 }, "gold", { mat = "metal", rot = { 180, 0, 0 }, d = 2 })
			end
		end
		parent = name
	end

	-- shoulders under a mantle cut into long points
	s:bone("Chest", parent, { 0, 1.1, 0 })
	s:ball("Chest", { 2.5, 2.0, 1.9 }, { 0, 0.1, 0 }, "wineDeep")
	s:cone("Chest", 1.66, 1.9, { 0, 0.0, 0 }, "nightDeep")
	for i = 1, 10 do
		local a = (i - 0.5) / 10 * 2 * math.pi
		local function on(turn: number, r: number, y: number): { number }
			return { math.sin(a + turn) * r, y, -math.cos(a + turn) * r }
		end
		s:tri("Chest", on(-0.36, 1.24, 0.74), on(0.36, 1.24, 0.74), on(0, 2.5, -0.96), 0.1, if i % 2 == 0 then "night" else "wine")
		if i % 2 == 1 then
			s:cone("Chest", 0.1, 0.5, on(0, 2.44, -0.86), "gold", { mat = "metal", rot = { 180, 0, 0 }, d = 2 })
		end
	end
	s:box("Chest", { 0.62, 0.62, 0.2 }, { 0, 0.5, -1.36 }, "gold", { mat = "metal", rot = { 20, 0, 45 } })
	s:box("Chest", { 0.32, 0.32, 0.26 }, { 0, 0.5, -1.4 }, "glow", { mat = "neon", rot = { 20, 0, 45 }, d = 2, shadow = false })
	-- a stiff collar in four blades
	s:mirror(function(side)
		s:tri("Chest", { side * 0.16, 1.0, -0.6 }, { side * 0.7, 1.0, -0.2 }, { side * 0.92, 2.0, -0.3 }, 0.08, "parch")
		s:tri("Chest", { side * 0.66, 1.0, -0.16 }, { side * 0.5, 1.0, 0.56 }, { side * 1.1, 2.3, 0.36 }, 0.08, "parchDeep")
	end)

	-- the head: narrow, deeply lined, white hair wound into a tower
	s:bone("Head", "Chest", { 0, 1.42, -0.12 })
	s:cyl("Head", 0.62, 1.1, { 0, -0.12, 0.08 }, "shade")
	Human.head(s, 1.94, { skin = "skin", shade = "shade", eye = "eye", brow = "hair", jaw = 0.8, tilt = 9, open = 0.86, on = "full" })
	s:ball("Head", { 1.72, 1.5, 1.7 }, { 0, 1.42, 0.34 }, "hair")
	s:mirror(function(side)
		-- hair drawn back hard from the forehead, one strand along the cheek
		s:ball("Head", { 0.98, 0.7, 1.7 }, { side * 0.36, 1.74, -0.06 }, "hair", { rot = { -16, side * 10, side * -20 } })
		s:ball("Head", { 0.5, 0.9, 1.5 }, { side * 0.68, 1.24, 0.1 }, "hairDeep", { rot = { -20, side * 6, 0 }, d = 2 })
		s:tri("Head", { side * 0.66, 1.3, -0.52 }, { side * 0.8, 1.2, -0.2 }, { side * 0.74, 0.0, -0.44 }, 0.07, "hair")
		-- the lines of a long life
		s:tube("Head", { { side * 0.22, 0.7, -0.87 }, { side * 0.36, 0.5, -0.8 }, { side * 0.34, 0.32, -0.74 } }, 0.035, 0.03, "shade", { d = 2, shadow = false, line = false, on = "full" })
		s:tube("Head", { { side * 0.5, 0.86, -0.78 }, { side * 0.62, 0.66, -0.62 } }, 0.035, 0.03, "shade", { d = 3, shadow = false, line = false, on = "full" })
		-- her eyes light up when she means it
		s:ball("Head", { 0.46, 0.24, 0.1 }, { side * 0.35, 0.98, -0.94 }, "glow", { mat = "neon", rot = { 0, side * -18, side * 9 }, face = "angry", shadow = false, on = "full" })
		s:cone("Head", 0.08, 0.5, { side * 0.8, 0.72, 0.06 }, "gold", { mat = "metal", rot = { 180, 0, 0 }, d = 2 })
	end)
	s:mask("Head", { 1.66, 1.95, 1.04 }, { 0, 0.95, -0.5 }, { glow = "glow", drop = 0 })
	-- the tower of hair, held by a gold band and pins, with two great folding fans like horns
	s:bone("Bun", "Head", { 0, 1.98, 0.4 })
	s:ball("Bun", { 1.4, 0.9, 1.4 }, { 0, 0.2, 0 }, "hair")
	s:ball("Bun", { 1.12, 0.8, 1.12 }, { 0, 0.7, 0.04 }, "hairDeep")
	s:ball("Bun", { 0.8, 0.9, 0.8 }, { 0, 1.2, 0.08 }, "hair")
	s:cyl("Bun", 1.2, 0.14, { 0, 0.46, 0.02 }, "gold", { mat = "metal" })
	for i, p in { { 40, 0.7 }, { -40, 0.7 }, { 0, 1.0 } } do
		s:cone("Bun", 0.05, 1.9, { math.sin(math.rad(p[1])) * -0.6, p[2] - 0.5, 0.3 }, "gold", { mat = "metal", rot = { 0, 0, -p[1] }, d = 2 + i % 2 })
	end
	s:mirror(function(side, L)
		s:bone("Fan" .. L, "Bun", { side * 0.5, 0.5, 0 }, { 0, 0, side * -52 })
		for i = -3, 3 do
			local a, b = math.rad(i * 13 - 6.4), math.rad(i * 13 + 6.4)
			local long = 2.2 + side * i * 0.14
			local z = i % 2 * 0.07
			s:tri("Fan" .. L, { 0, 0, z }, { math.sin(a) * long, math.cos(a) * long, z }, { math.sin(b) * long, math.cos(b) * long, z }, 0.05, if i % 2 == 0 then "wine" else "parchDeep", { d = if i % 2 == 0 then 1 else 2 })
			s:cone("Fan" .. L, 0.07, 0.42, { math.sin(math.rad(i * 13)) * long * 0.97, math.cos(math.rad(i * 13)) * long * 0.97, 0 }, "gold", { mat = "metal", rot = { 0, 0, -i * 13 }, d = if i % 2 == 0 then 1 else 2 })
		end
		s:ball("Fan" .. L, { 0.34, 0.34, 0.34 }, { 0, 0.06, 0 }, "gold", { mat = "metal" })
	end)
	s:sway({ "Bun" }, { stiff = 90, damp = 6, lift = 14, wind = 1 })

	-- sleeves, folded the same way as the robe
	s:mirror(function(side, L)
		local up = "Chest"
		for i = 1, SEGMENTS do
			local name = "Sleeve" .. L .. i
			s:bone(name, up, if i == 1 then { side * 1.35, 0.3, 0 } else { 0, -0.86, 0 }, if i == 1 then { 6, side * 8, side * 30 } else { if side > 0 then 8 else 12, 0, side * -7 })
			local r = 0.5 + i * 0.05
			if i < SEGMENTS then
				s:cone(name, r, 1.0, { 0, -0.36, 0 }, if i % 2 == 0 then "night" else "wine", { d = 1 })
				s:cone(name, r, 1.0, { 0, -0.36, 0 }, if i % 2 == 0 then "nightDeep" else "wineDeep", { rot = { 180, 0, 0 } })
				s:cyl(name, r * 2 + 0.05, 0.06, { 0, -0.36, 0 }, "gold", { mat = "metal", d = 2 })
			else
				-- a wide mouth, cut into points, with a thin old hand in it
				s:cone(name, 1.04, 2.2, { 0, -1.4, 0 }, "wine")
				s:cyl(name, 2.12, 0.12, { 0, -1.4, 0 }, "gold", { mat = "metal" })
				s:cyl(name, 1.8, 0.16, { 0, -1.42, 0 }, "ink", { d = 2 })
				for n = 0, 4 do
					local a = n / 5 * 2 * math.pi
					local function on(turn: number, wide: number, y: number): { number }
						return { math.sin(a + turn) * wide, y, math.cos(a + turn) * wide }
					end
					s:tri(name, on(-0.5, 1.02, -1.4), on(0.5, 1.02, -1.4), on(0, 1.16, -1.92), 0.07, "wineDeep", { d = if n % 2 == 0 then 1 else 2 })
				end
			end
			up = name
		end
		s:bone("Hand" .. L, up, { 0, -1.8, 0 })
		s:ball("Hand" .. L, { 0.52, 0.66, 0.36 }, { 0, 0, 0 }, "skin")
		for n = -1, 1 do
			s:tube("Hand" .. L, { { n * 0.15, -0.2, 0 }, { n * 0.22, -0.6, -0.06 }, { n * 0.22, -0.92, -0.2 } }, 0.15, 0.07, "skin", { d = if n == 0 then 1 else 2 })
		end
		s:tube("Hand" .. L, { { side * -0.2, 0.04, -0.1 }, { side * -0.4, -0.36, -0.24 } }, 0.17, 0.08, "skin", { d = 2 })
	end)

	-- the crane on her shoulder, folded so sharp that it cuts
	s:bone("Bird", "Chest", { 1.5, 0.9, -0.3 }, { 0, 24, 0 })
	s:tri("Bird", { 0, 0.62, -0.2 }, { 0, 0, 0.6 }, { 0, -0.1, -0.46 }, 0.18, "parch")
	s:tri("Bird", { 0, 0.1, -0.36 }, { 0, 1.3, -1.0 }, { 0, 0.34, -0.1 }, 0.1, "parch")
	s:cone("Bird", 0.08, 0.5, { 0, 1.28, -0.98 }, "gold", { mat = "metal", rot = { -120, 0, 0 } })
	s:tri("Bird", { 0, 0.05, 0.36 }, { 0, 1.05, 1.4 }, { 0, 0.34, 0.1 }, 0.08, "red")
	s:mirror(function(side, L)
		s:bone("Wing" .. L, "Bird", { side * 0.06, 0.24, 0 }, { 0, 0, side * 24 })
		s:tri("Wing" .. L, { 0, 0, -0.4 }, { 0, 0, 0.44 }, { side * 1.5, 0.24, 0.16 }, 0.06, "parch")
		s:tri("Wing" .. L, { side * 0.8, 0.13, -0.08 }, { side * 0.8, 0.13, 0.3 }, { side * 1.56, 0.25, 0.18 }, 0.08, "red", { d = 2 })
	end)

	s:trail("HandR", { 0, 1.2, 0 }, { 0, -0.9, 0 }, "C08A40")
	s:trail("HandL", { 0, 1.2, 0 }, { 0, -0.9, 0 }, "C08A40")
	s:socket("Hand", "HandR", { 0, -0.4, 0 })
	s:socket("HandL", "HandL", { 0, -0.4, 0 })
	s:socket("Mouth", "Head", { 0, 0.42, -1.1 })
	s:socket("Top", "Head", { 0, 4.4, 0 })

	-- ───── clips ─────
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
	for i = 0, 5 do
		table.insert(flock, { 1.15 + i * 0.5, beat(if i % 2 == 0 then "R" else "L"), "back" })
		table.insert(flock, { 1.42 + i * 0.5, Moves.join(coat(20, 0, 0, 0.28), both(150, 66, 2, 0.35), { Head = { 20, 0, 0 } }), "out" })
	end
	table.insert(flock, { 4.3, REST })
	s:clip("attack2", {
		length = 4.4, hit = 1.15, keys = Moves.poses(flock), faces = { { 0, "open" }, { 0.75, "happy" }, { 4, "open" } },
		cues = { { 0.2, "crumple" }, { 0.35, "crumple" }, { 0.5, "crumple" }, { 0.82, "throw" }, { 1.15, "whoosh" }, { 1.65, "whoosh" }, { 2.15, "whoosh" }, { 2.65, "whoosh" }, { 3.15, "whoosh" }, { 3.65, "whoosh" } },
	})
	-- folds herself flat, then springs open. Three times, each time wider
	local flat = Moves.join(coat(0, 0, 0, -0.9), both(54, -20, 12, 0), { Head = { -16, 0, 0 } })
	local wide = Moves.join(coat(6, 0, 0, 0.5), both(16, 72, -4, 0.5), { Head = { 14, 0, 0 }, FanL = { 0, 0, 26 }, FanR = { 0, 0, -26 } })
	local springs: { any } = { { 0, REST }, { 0.2, coat(0, 0, 0, 0.12), "out" }, { 0.66, Moves.join(flat, coat(0, 0, 0, -0.74)), "in" }, { 1.17, flat } }
	for i = 0, 2 do
		local at, turn = 1.3 + i * 1.05, if i % 2 == 0 then 0 else 40
		table.insert(springs, { at, Moves.join(wide, coat(6, 0, -turn / 2, 0.5 + 0.1 * i)), "in" })
		table.insert(springs, { at + 0.1, Moves.join(wide, coat(9, 0, -turn / 2, 0.62 + 0.14 * i)), "out" })
		if i < 2 then
			table.insert(springs, { at + 0.42, Moves.join(wide, coat(4, 0, 0, 0.3)) })
			table.insert(springs, { at + 0.76, Moves.join(flat, coat(0, 0, 40 - turn, -0.9)), "in" })
			table.insert(springs, { at + 0.93, Moves.join(flat, coat(0, 0, 40 - turn, -0.94)) })
		end
	end
	for _, row in { { 3.9, Moves.join(wide, coat(4, 0, 0, 0.3)) }, { 4.5, REST } } do
		table.insert(springs, row)
	end
	s:clip("attack3", {
		length = 4.6, hit = 1.3, keys = Moves.poses(springs), faces = { { 0, "blink" }, { 1.25, "happy" }, { 1.8, "blink" }, { 2.3, "angry" }, { 4.2, "open" } },
		cues = { { 0.45, "crumple" }, { 1.3, "unfold" }, { 2, "crumple" }, { 2.35, "unfold" }, { 3.05, "crumple" }, { 3.4, "unfold" } },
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
	local function hop(pose: any, y: number, turn: number?): any
		return Moves.join(pose, { Root = { turn or 0, 0, 0, 0, y, 0 } })
	end
	s:clip("attack4", {
		length = 3.4, hit = 1.7,
		keys = Moves.poses({
			{ 0, REST }, { 0.24, coat(14, 0, 0, 0.16), "out" }, { 0.5, crush(-0.5, 0.8), "in" }, { 0.62, crush(-0.42, 0.6) }, { 0.86, crush(-0.76, 1.1), "in" }, { 0.96, crush(-0.7, 0.9) }, { 1.1, crush(-0.9, 1.3), "in" },
			{ 1.2, hop(crush(-0.98, 1.5), 0) }, { 1.48, hop(crush(-0.86, 1.2), 13, -200), "out" }, { 1.66, hop(crush(-0.98, 1.5), 1.2, -360), "in" }, { 1.67, crush(-0.98, 1.5), "hold" },
			{ 1.73, Moves.join(coat(20, 0, 0, 0.7), both(150, 60, -6, 0.8), { Head = { 28, 0, 0 }, FanL = { 0, 0, 40 }, FanR = { 0, 0, -40 } }), "in" }, { 1.86, Moves.join(coat(28, 0, 0, 0.92), both(158, 74, -8, 1.0), { Head = { 34, 0, 0 }, FanL = { 0, 0, 46 }, FanR = { 0, 0, -46 } }), "out" },
			{ 2.3, Moves.join(coat(16, 0, 0, 0.5), both(130, 66, -6, 0.5), { Head = { 20, 0, 0 }, FanL = { 0, 0, 30 }, FanR = { 0, 0, -30 } }) }, { 2.75, coat(-8, 0, 0, -0.1) }, { 3.0, coat(3, 0, 0, 0.05) }, { 3.25, REST },
		}),
		faces = { { 0, "open" }, { 0.4, "hurt" }, { 1.62, "angry" }, { 2.6, "happy" }, { 3.2, "open" } },
		cues = { { 0.5, "crumple" }, { 0.86, "crumple" }, { 1.1, "crumple" }, { 1.22, "whoosh" }, { 1.7, "burst" } },
	})
	-- takes hold of the floor behind her, pulls it up over her head and slams it down. Three times
	local folds: { any } = { { 0, REST } }
	for i = 0, 2 do
		local at, side = 2.1 + i * 1.7, if i % 2 == 0 then 6 else -6
		for _, row in {
			{ at - 1.35, Moves.join(coat(34, side, 0, -0.3), both(-46, 34, -6, 0.5), { Head = { -10, side * 2, 0 } }), "out" }, { at - 0.9, Moves.join(coat(58, side, 0, 0.1), both(-20, 58, -4, 0.9), { Head = { -18, 0, 0 } }) },
			{ at - 0.4, Moves.join(coat(36, 0, 0, 0.62), both(166, 52, 4, 1.1), { Head = { 20, 0, 0 }, FanL = { 0, 0, 30 }, FanR = { 0, 0, -30 } }), "out" }, { at - 0.16, Moves.join(coat(44, 0, 0, 0.7), both(174, 48, 6, 1.2), { Head = { 26, 0, 0 }, FanL = { 0, 0, 34 }, FanR = { 0, 0, -34 } }) },
			{ at, Moves.join(coat(-92, 0, 0, 0.1), both(70, 22, -8, 1.2), { Head = { 44, 0, 0 } }), "in" }, { at + 0.12, Moves.join(coat(-104, 0, 0, 0.06), both(66, 24, -8, 1.4), { Head = { 52, 0, 0 } }), "out" },
			{ at + 0.3, Moves.join(coat(-88, 0, 0, 0.06), both(64, 24, -8, 1.1), { Head = { 44, 0, 0 } }) },
		} do
			table.insert(folds, row)
		end
	end
	table.insert(folds, { 6.4, REST })
	s:clip("attack5", {
		length = 6.5, hit = 2.1, keys = Moves.poses(folds), faces = { { 0, "open" }, { 0.7, "angry" }, { 6, "open" } },
		cues = { { 0.75, "crumple" }, { 1.2, "breath" }, { 1.7, "unfold" }, { 2.1, "crash" }, { 3.4, "unfold" }, { 3.8, "crash" }, { 5.1, "unfold" }, { 5.5, "crash" } },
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
	-- out of breath: every fold lets go at once, she sinks into her own coat and fans herself with both sleeves
	local function slump(side: number, open: number, fan: number): any
		return Moves.join(coat(-30, side, 0, open), sleeve("L", 40 + fan, 26, 10, 0.2), sleeve("R", 40 - fan, 26, 10, 0.2), { Head = { -26 + fan * 0.3, side, side * 1.2 }, FanL = { 0, 0, -26 }, FanR = { 0, 0, 26 }, Bird = { 0, 0, 0, 0, 1.2, 0 } })
	end
	s:clip("tired", {
		length = 2.5, fade = 0.06,
		keys = Moves.poses({
			{ 0, REST }, { 0.12, Moves.join(coat(24, 0, 0, 0.5), both(120, 60, 0, 0.6), { Head = { 20, 0, 0 } }), "out" }, { 0.36, slump(0, -0.86, 0), "in" }, { 0.5, slump(6, -0.66, 12), "out" }, { 0.8, slump(12, -0.78, -12) }, { 1.1, slump(4, -0.68, 12) },
			{ 1.4, slump(-8, -0.8, -12) }, { 1.7, slump(-12, -0.7, 12) }, { 1.98, slump(0, -0.88, 0) }, { 2.2, Moves.join(coat(10, 0, 0, 0.3), both(20, 30, 0, 0.2)), "back" }, { 2.5, REST },
		}),
		waves = { { "WingL", "rz", 30, 0.24 }, { "WingR", "rz", -30, 0.24 } },
		faces = { { 0, "hurt" }, { 2, "angry" }, { 2.4, "open" } }, cues = { { 0.3, "crumple" }, { 0.8, "breath" }, { 1.4, "breath" }, { 2.1, "unfold" } },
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
