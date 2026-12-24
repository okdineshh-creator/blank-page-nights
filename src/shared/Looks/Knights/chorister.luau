--!strict
-- Chorister: a cantor knight in wine red. Organ pipes stand behind him like a cathedral, his glaive is a tuning fork.
-- Habit: taps the fork, listens to it, hums along.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)
local Human = require(script.Parent.Parts.human)

local GOLD, PALE = Color3.fromHex("F5C542"), Color3.fromHex("E6CB84")

return function(s: Kit.Builder)
	s:palette({
		skin = "D9B08F", shade = "9A7263", robe = "64213A", robeDeep = "3A1526", linen = "D8CBB0", brass = "A97C3C", brassPale = "D9B05E", iron = "3C3A49",
		hair = "CDB68C", ink = "1C1721", glow = "FFD15A", eye = "3F9A80",
	})
	s.info.height = 5.8

	s:bone("Hips", "Root", { 0, 2.35, 0 })
	s:bone("Robe", "Hips", { 0, 0.3, 0 })
	s:bone("Hem", "Robe", { 0, -0.5, 0 })
	s:bone("Chest", "Hips", { 0, 0.72, 0 })
	s:bone("Neck", "Chest", { 0, 0.98, 0.02 })
	s:bone("Head", "Neck", { 0, 0.12, -0.04 })

	-- a long robe, darker inside, with a tabard down the front and the back
	s:cone("Hem", 1.18, 4.5, { 0, -1.95, 0 }, "robe")
	s:cyl("Hem", 2.3, 0.06, { 0, -1.96, 0 }, "robeDeep", { d = 2 })
	s:cyl("Hem", 2.38, 0.12, { 0, -1.88, 0 }, "brass", { mat = "metal" })
	for _, back in { 0, 180 } do
		local z = if back == 0 then -1 else 1
		s:box("Robe", { 0.62, 2.3, 0.1 }, { 0, -1.0, z * 0.84 }, "linen", { rot = { z * -13, 0, 0 }, d = if back == 0 then 1 else 2 })
		s:tri("Robe", { -0.31, -2.1, z * 1.1 }, { 0.31, -2.1, z * 1.1 }, { 0, -2.5, z * 1.2 }, 0.1, "linen", { d = if back == 0 then 1 else 2 })
		s:mirror(function(side)
			s:box("Robe", { 0.07, 2.3, 0.13 }, { side * 0.31, -1.0, z * 0.84 }, "brassPale", { rot = { z * -13, 0, 0 }, mat = "metal", d = 2 })
		end)
	end
	-- his sign: a small tuning fork
	s:box("Robe", { 0.07, 0.36, 0.12 }, { 0, -1.42, -0.97 }, "robe", { rot = { 13, 0, 0 }, d = 3, shadow = false })
	s:box("Robe", { 0.34, 0.07, 0.12 }, { 0, -1.24, -0.93 }, "robe", { rot = { 13, 0, 0 }, d = 3, shadow = false })
	s:mirror(function(side)
		s:box("Robe", { 0.07, 0.36, 0.12 }, { side * 0.135, -1.06, -0.89 }, "robe", { rot = { 13, 0, 0 }, d = 3, shadow = false })
	end)

	-- breastplate, belt, short cape with a stiff collar
	s:ball("Chest", { 1.12, 1.5, 0.84 }, { 0, 0.26, 0 }, "iron", { mat = "metal" })
	s:ball("Chest", { 0.92, 0.9, 0.5 }, { 0, 0.42, -0.24 }, "brass", { mat = "metal" })
	s:cyl("Chest", 0.36, 0.1, { 0, 0.42, -0.48 }, "glow", { mat = "neon", rot = { 90, 0, 0 }, d = 2 })
	s:cyl("Chest", 0.24, 0.12, { 0, 0.42, -0.49 }, "brass", { mat = "metal", rot = { 90, 0, 0 }, d = 2 })
	s:cyl("Robe", 0.96, 0.24, { 0, 0.02, 0 }, "ink")
	s:cyl("Robe", 0.3, 0.12, { 0, 0.02, -0.47 }, "brassPale", { mat = "metal", rot = { 90, 0, 0 }, d = 2 })
	s:cone("Chest", 1.02, 1.0, { 0, 0.44, 0.06 }, "robe")
	s:cyl("Chest", 2.06, 0.1, { 0, 0.46, 0.06 }, "brassPale", { mat = "metal", d = 2 })
	s:mirror(function(side)
		s:tri("Neck", { side * 0.1, -0.12, 0.4 }, { side * 0.44, -0.12, -0.24 }, { side * 0.5, 0.52, 0.2 }, 0.1, "robeDeep")
	end)

	-- organ pipes: a tall fan behind his back, the longest in the middle
	for i = 1, 5 do
		local far = math.abs(i - 3)
		local h = 3.7 - far * 0.72
		local name = "Pipe" .. i
		s:bone(name, "Chest", { (i - 3) * 0.34, 0.1, 0.62 + far * 0.04 }, { -4, 0, (3 - i) * 11 })
		s:cyl(name, 0.36, h, { 0, h / 2 - 0.7, 0 }, "brass", { mat = "metal" })
		s:cone(name, 0.2, 0.7, { 0, h - 0.7, 0 }, "iron", { mat = "metal" })
		s:cone(name, 0.18, 0.55, { 0, -0.68, 0 }, "iron", { rot = { 180, 0, 0 }, mat = "metal", d = 2 })
		s:cyl(name, 0.46, 0.14, { 0, h - 0.74, 0 }, "brassPale", { mat = "metal", d = 2 })
		s:box(name, { 0.2, 0.34, 0.1 }, { 0, h - 1.35, -0.16 }, "ink", { d = 2 })
	end
	s:box("Chest", { 1.9, 0.22, 0.2 }, { 0, 0.5, 0.84 }, "iron", { mat = "metal", d = 2 })

	-- arms: tight sleeves, brass bracers, a hanging half sleeve
	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 0.62, 0.6, 0 }, { if side > 0 then 12 else 26, 0, if side > 0 then 34 else -16 })
		s:ball("Arm" .. L, { 0.62, 0.5, 0.7 }, { side * 0.04, 0.06, 0 }, "iron", { mat = "metal" })
		s:cone("Arm" .. L, 0.1, 0.5, { side * 0.2, 0.2, 0 }, "brassPale", { rot = { 0, 0, side * -50 }, mat = "metal", d = 2 })
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.03, -0.78, 0 } }, 0.42, 0.36, "robe")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.03, -0.78, 0 }, { if side > 0 then 50 else 62, if side > 0 then 0 else -24, 0 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.72, 0 } }, 0.36, 0.3, "robeDeep")
		s:cyl("Fore" .. L, 0.42, 0.42, { 0, -0.56, 0 }, "brass", { mat = "metal" })
		s:tri("Fore" .. L, { 0, -0.1, 0.12 }, { 0, -0.74, 0.16 }, { 0, -0.95, 0.95 }, 0.12, "robe")
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.9, 0 })
		s:ball("Hand" .. L, { 0.3, 0.38, 0.34 }, { 0, 0, 0 }, "ink")
		s:ball("Hand" .. L, { 0.12, 0.26, 0.12 }, { side * -0.14, 0.04, -0.12 }, "ink", { rot = { 20, 0, side * 30 }, d = 3 })
		-- iron shoe tips show under the robe
		s:bone("Leg" .. L, "Hips", { side * 0.3, 0, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { 0, -2, 0 } }, 0.4, 0.34, "robeDeep", { d = 2 })
		s:bone("Foot" .. L, "Leg" .. L, { 0, -2.1, 0 })
		s:wedge("Foot" .. L, { 0.4, 0.34, 1.0 }, { 0, -0.08, -0.62 }, "iron", { mat = "metal" })
	end)

	-- head: long pale hair parted in the middle, a brass circlet
	s:cyl("Neck", 0.36, 0.4, { 0, 0.06, 0 }, "shade", { d = 2 })
	Human.head(s, 0.98, { skin = "skin", shade = "shade", eye = "eye", brow = "hair", jaw = 0.88, tilt = 4, open = 1.35, on = "full" })
	s:ball("Head", { 0.86, 0.72, 0.96 }, { 0, 0.74, 0.1 }, "hair")
	s:ball("Head", { 0.8, 1.5, 0.42 }, { 0, 0.08, 0.36 }, "hair")
	s:mirror(function(side)
		s:tube("Head", { { side * 0.06, 1.02, -0.32 }, { side * 0.32, 0.88, -0.34 }, { side * 0.43, 0.45, -0.2 }, { side * 0.44, -0.2, -0.22 }, { side * 0.4, -0.75, -0.42 } }, 0.24, 0.1, "hair")
		s:tube("Head", { { side * 0.36, 0.8, 0.1 }, { side * 0.46, 0.1, 0.1 }, { side * 0.5, -0.6, -0.06 } }, 0.3, 0.1, "hair", { d = 2 })
	end)
	s:cyl("Head", 0.9, 0.09, { 0, 0.8, 0.02 }, "brassPale", { mat = "metal", rot = { -8, 0, 0 }, d = 2 })
	s:cone("Head", 0.09, 0.42, { 0, 0.84, -0.44 }, "brassPale", { mat = "metal", rot = { 8, 0, 0 } })
	s:bone("Curl", "Head", { 0, 0.7, 0.5 }, { 0, 0, 0 })
	s:cone("Curl", 0.24, 1.7, { 0, 0, 0 }, "hair", { rot = { 172, 0, 0 }, d = 2 })
	s:sway({ "Curl" }, { stiff = 60, damp = 6, lift = 40, wind = 6 })
	s:mask("Head", { 0.86, 1.0, 0.5 }, { 0, 0.48, -0.26 }, { glow = "glow", drop = 0 })

	-- the tuning fork, long enough to lean on, its ends ground to points
	s:bone("Fork", "HandR", { 0, 0, -0.06 }, { -59.3, 13.2, -44.8 })
	s:cyl("Fork", 0.14, 4.7, { 0, -0.45, 0 }, "ink")
	s:cone("Fork", 0.14, 0.5, { 0, -2.6, 0 }, "iron", { rot = { 180, 0, 0 }, mat = "metal" })
	s:cyl("Fork", 0.24, 0.5, { 0, 0, 0 }, "robe", { d = 2 })
	s:ball("Fork", { 0.3, 0.42, 0.3 }, { 0, 1.8, 0 }, "brassPale", { mat = "metal" })
	s:bone("Tines", "Fork", { 0, 1.9, 0 })
	s:curve("Tines", { { -0.42, 0.5, 0, 0.2 }, { -0.36, 0.14, 0, 0.24 }, { 0, -0.02, 0, 0.26 }, { 0.36, 0.14, 0, 0.24 }, { 0.42, 0.5, 0, 0.2 } }, 6, "brass", { mat = "metal" })
	s:mirror(function(side)
		s:box("Tines", { 0.14, 1.3, 0.26 }, { side * 0.42, 1.05, 0 }, "brass", { mat = "metal" })
		s:cone("Tines", 0.14, 0.9, { side * 0.42, 1.66, 0 }, "glow")
		s:cone("Tines", 0.1, 0.5, { side * 0.5, 0.55, 0 }, "iron", { rot = { 0, 0, side * -70 }, mat = "metal", d = 2 })
	end)
	s:trail("Tines", { 0, -0.2, 0 }, { 0, 2.2, 0 }, "E6CB84")
	s:socket("Hand", "Tines", { 0, 1.2, 0 })
	s:socket("Mouth", "Head", { 0, 0.25, -0.5 })
	s:socket("Top", "Head", { 0, 1.9, 0 })

	-- ───── clips ─────
	-- the pipes breathe in turn
	local function pump(size: number, time: number): { any }
		local out = {}
		for i = 1, 5 do
			out[i] = { "Pipe" .. i, "y", size, time, i * 0.18 }
		end
		return out
	end
	local breath: { any } = { { "Hips", "y", 0.05, 2.5 }, { "Chest", "rx", 2, 2.5, 0.2 }, { "Robe", "rz", 1, 5 }, { "ArmL", "rz", 2, 2.5, 0.1 } }
	for _, w in pump(0.1, 2.5) do
		table.insert(breath, w)
	end
	s:clip("idle", {
		length = 5, loop = true, waves = breath,
		keys = {
			-- lifts the fork, lets it drop on the floor, tilts his head at the sound, hums
			ArmR = { { 0, 0, 0, 0 }, { 2, 0, 0, 0 }, { 2.3, 16, 0, 0, e = "out" }, { 2.42, -3, 0, 0, e = "in" }, { 2.6, 0, 0, 0 } },
			ForeR = { { 0, 0, 0, 0 }, { 2, 0, 0, 0 }, { 2.3, 8, 0, 0, e = "out" }, { 2.42, 0, 0, 0, e = "in" } },
			Head = { { 0, 0, 0, 0 }, { 2.4, 0, 0, 0 }, { 2.75, 4, -14, -16, e = "back" }, { 3.4, 4, -14, -16 }, { 3.7, 12, 0, 6 }, { 4.0, 12, 0, -6 }, { 4.3, 12, 0, 6 }, { 4.7, 0, 0, 0 } },
			ArmL = { { 0, 0, 0, 0 }, { 3.3, 0, 0, 0 }, { 3.7, 26, 0, -4 }, { 4.0, 18, 0, -12 }, { 4.3, 26, 0, -4 }, { 4.8, 0, 0, 0 } },
			Tines = { { 0, 0, 0, 0 }, { 2.42, 0, 0, 0 }, { 2.46, 0, 0, 5 }, { 2.5, 0, 0, -5 }, { 2.54, 0, 0, 4 }, { 2.58, 0, 0, -4 }, { 2.62, 0, 0, 3 }, { 2.66, 0, 0, -2 }, { 2.72, 0, 0, 0 } },
		},
		faces = { { 0, "open" }, { 3.6, "happy" }, { 4.5, "open" } }, cues = { { 2.42, "tap" } },
	})
	-- tiny quick steps, the robe rocks like a bell, the fork is his walking stick
	Moves.walk(s, {
		time = 0.44, stride = 30, bob = 0.07, arms = 16, lean = 5, sway = 5, hold = { "ArmR", "ForeR", "ForeL" },
		keys = { ArmL = { { 0, 8, 0, -8 }, { 0.22, 26, 0, -8 } } },
		waves = { { "Robe", "rz", 5, 0.44, 0.2 }, { "Hem", "rx", 5, 0.22 }, { "ArmR", "rx", 10, 0.88 }, { "Pipe1", "y", 0.08, 0.44 }, { "Pipe3", "y", 0.08, 0.44, 0.3 }, { "Pipe5", "y", 0.1, 0.44, 0.6 } },
	})
	-- strikes the fork on the floor, draws one huge breath, sings and does not stop
	local shiver = {}
	for i = 0, 12 do
		table.insert(shiver, { 1.32 + i * 0.05, 0, 0, if i % 2 == 0 then 4 else -4, e = "lin" })
	end
	local tines: { any } = { { 0, 0, 0, 0 }, { 1.3, 0, 0, 0 } }
	for _, k in shiver do
		table.insert(tines, k)
	end
	table.insert(tines, { 2.1, 0, 0, 0 })
	local sing: any = {
		Hips = { { 0, 0, 0, 0 }, { 0.2, 0, 0, 0, y = 0.12, e = "out" }, { 0.34, -6, 0, 0, y = -0.2, e = "in" }, { 0.5, 0, 0, 0 }, { 1.12, 14, 0, 0, y = 0.12, z = 0.35, e = "out" }, { 1.3, -16, 0, 0, y = -0.16, z = -0.4, e = "in" }, { 1.9, -13, 0, 0, y = -0.12, z = -0.36 }, { 2.3, 0, 0, 0 } },
		Chest = { { 0, 0, 0, 0 }, { 0.34, -10, 0, 0, e = "in" }, { 1.12, 20, 0, 0, e = "out" }, { 1.3, -14, 0, 0, e = "in" }, { 1.9, -10, 0, 0 }, { 2.3, 0, 0, 0 } },
		Head = { { 0, 0, 0, 0 }, { 0.34, -8, 0, 0 }, { 1.12, 16, 0, 0, e = "out" }, { 1.3, 22, 0, 0, e = "in" }, { 1.9, 20, 0, 0 }, { 2.3, 0, 0, 0 } },
		ArmR = { { 0, 0, 0, 0 }, { 0.2, 34, 0, 0, e = "out" }, { 0.34, -8, 0, 0, e = "in" }, { 0.42, -4, 0, 0 }, { 1.12, 52, 0, 6, e = "out" }, { 1.3, 62, 0, -10, e = "in" }, { 1.9, 60, 0, -10 }, { 2.3, 0, 0, 0 } },
		ForeR = { { 0, 0, 0, 0 }, { 1.12, 26, 0, 0 }, { 1.3, -40, 0, 0, e = "in" }, { 1.9, -38, 0, 0 }, { 2.3, 0, 0, 0 } },
		Fork = { { 0, 0, 0, 0 }, { 1.12, -44, 0, 0 }, { 1.3, -52, 0, 0, e = "in" }, { 1.9, -52, 0, 0 }, { 2.3, 0, 0, 0 } },
		ArmL = { { 0, 0, 0, 0 }, { 0.34, 10, 0, -20 }, { 1.12, -34, 0, -30, e = "out" }, { 1.3, 60, 0, -46, e = "in" }, { 1.9, 66, 0, -40 }, { 2.3, 0, 0, 0 } },
		ForeL = { { 0, 0, 0, 0 }, { 1.12, 0, 0, 0 }, { 1.3, -44, 0, 0, e = "in" }, { 1.9, -40, 0, 0 }, { 2.3, 0, 0, 0 } },
		Tines = tines,
	}
	for i = 1, 5 do
		sing["Pipe" .. i] = { { 0, 0, 0, 0 }, { 0.5 + i * 0.1, 0, 0, 0 }, { 0.66 + i * 0.1, 0, 0, 0, y = 0.42, e = "back" }, { 1.22, 0, 0, 0, y = 0.42 }, { 1.3, 0, 0, 0, y = -0.24, e = "in" }, { 1.4, 0, 0, 0, y = 0.2 }, { 1.9, 0, 0, 0, y = 0.1 }, { 2.2, 0, 0, 0 } }
	end
	s:clip("attack", {
		length = 2.3, hit = 1.3, keys = sing, waves = { { "Curl", "rx", 10, 0.1 } },
		faces = { { 0, "open" }, { 0.5, "blink" }, { 1.24, "angry" }, { 2.0, "open" } }, cues = { { 0.34, "tap" }, { 0.6, "breath" }, { 1.3, "note" } },
	})
	Moves.hits(s, { low = 1.4, fall = "back", hurt = { Curl = { { 0, 0, 0, 0 }, { 0.1, 40, 0, 0, e = "out" }, { 0.36, 0, 0, 0 } } } })
	-- rises out of the floor on one long note
	s:clip("spawn", {
		length = 1, fade = 0,
		keys = {
			Hips = { { 0, 0, 300, 0, y = -7 }, { 0.6, 0, 0, 0, y = 0.4, e = "out" }, { 0.8, 0, 0, 0, y = -0.06, e = "in" }, { 1, 0, 0, 0 } },
			ArmL = { { 0, 150, 0, -10 }, { 0.6, 120, 0, -50, e = "out" }, { 0.95, 0, 0, 0 } }, ArmR = { { 0, 30, 0, 0 }, { 0.6, 30, 0, 20, e = "out" }, { 0.8, -4, 0, 0, e = "in" }, { 0.95, 0, 0, 0 } },
			Head = { { 0, -20, 0, 0 }, { 0.6, 22, 0, 0, e = "out" }, { 1, 0, 0, 0 } },
		},
		faces = { { 0, "angry" }, { 0.85, "open" } }, cues = { { 0.05, "note" }, { 0.8, "tap" } },
	})
	-- conducts himself
	s:clip("cheer", {
		length = 1.6, loop = true, waves = pump(0.24, 0.8),
		keys = {
			ArmL = { { 0, 130, 0, -20 }, { 0.4, 80, 0, -60, e = "in" }, { 0.8, 130, 0, 10 }, { 1.2, 80, 0, -40, e = "in" } },
			ArmR = { { 0, 24, 0, 0 }, { 0.4, 0, 0, 0, e = "in" }, { 0.8, 24, 0, 0 }, { 1.2, 0, 0, 0, e = "in" } },
			Hips = { { 0, 0, 0, 5 }, { 0.4, 0, 0, 0, y = -0.1 }, { 0.8, 0, 0, -5 }, { 1.2, 0, 0, 0, y = -0.1 } },
			Head = { { 0, 14, 0, -8 }, { 0.8, 14, 0, 8 } },
		},
		faces = { { 0, "angry" } }, cues = { { 0.4, "tap" }, { 1.2, "tap" } },
	})
	Moves.settle(s)

	-- ───── aura: his one note, drawn as a line of music that wraps around him ─────
	s:aura(function(d, t, c)
		local n = if d.low then 14 else 26
		for line = 0, 1 do
			local last: Vector3? = nil
			for i = 0, n do
				local a = i / n * 2 * math.pi
				local y = 2.4 + line * 0.34 + 0.34 * math.sin(a * 3 + t * 2.4) + math.sin(t * 0.8) * 0.2
				local p = (c.root * CFrame.new(math.cos(a) * 2.1, y, math.sin(a) * 2.1)).Position
				if last then
					d:beam(last, p, 0.05, if line == 0 then GOLD else PALE, 0.7 * c.power)
				end
				last = p
			end
		end
		-- bright points ride on it
		for i = 1, 3 do
			local a = i * 2.094 + t * 0.9
			local y = 2.58 + 0.34 * math.sin(a * 3 + t * 2.4) + math.sin(t * 0.8) * 0.2
			d:box(c.root * CFrame.new(math.cos(a) * 2.1, y, math.sin(a) * 2.1) * CFrame.Angles(0.8, -a, 0.8), Vector3.new(0.18, 0.18, 0.18), PALE, c.power)
		end
		d:light((c.root * CFrame.new(0, 2.4, 0)).Position, GOLD, 9, 0.2 * c.power)
	end)
end
