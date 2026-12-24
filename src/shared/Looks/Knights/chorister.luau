--!strict
-- Chorister: a choir knight built like an organ. Pipes climb his back like stairs, his staff is a tuning fork.
-- Habit: taps the fork, listens to it, hums along.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)

local GOLD, PALE = Color3.fromHex("F5C542"), Color3.fromHex("FFF0B3")

return function(s: Kit.Builder)
	s:palette({
		skin = "F2C9A6", robe = "7A2540", robeDeep = "4E162C", linen = "F3E9D2", brass = "E0A33C", brassPale = "FFE08A", brassDeep = "8A5A12",
		hair = "D9702E", ink = "241A28", glow = "FFDD66", eye = "3F8F7A", cheek = "EE9C86",
	})
	s.info.height = 5.6

	s:bone("Hips", "Root", { 0, 1.3, 0 })
	s:bone("Robe", "Hips", { 0, 0.3, 0 })
	s:bone("Hem", "Robe", { 0, -0.5, 0 })
	s:bone("Chest", "Hips", { 0, 0.75, 0 })
	s:bone("Neck", "Chest", { 0, 1.0, 0 })
	s:bone("Head", "Neck", { 0, 0.14, -0.04 })

	-- robe: one long smooth cone, a shorter linen one over it
	s:cone("Hem", 1.36, 3.4, { 0, -1.02, 0 }, "robe")
	s:cyl("Hem", 2.6, 0.05, { 0, -1.08, 0 }, "robeDeep", { d = 2 })
	s:cyl("Hem", 2.74, 0.16, { 0, -0.98, 0 }, "brass", { mat = "metal" })
	s:cone("Robe", 1.2, 2.3, { 0, -0.2, 0 }, "linen")
	s:cyl("Robe", 2.42, 0.1, { 0, -0.17, 0 }, "brassPale", { mat = "metal", d = 2 })
	-- little gold drops along the linen edge
	for i = 0, 7 do
		local a = math.rad(i * 45 + 22)
		s:ball("Robe", { 0.2, 0.32, 0.2 }, { math.sin(a) * 1.18, -0.32, -math.cos(a) * 1.18 }, "brass", { mat = "metal", d = if i == 0 or i == 7 then 1 else 3 })
	end
	-- a long stole with a note on each end
	s:mirror(function(side)
		s:box("Robe", { 0.34, 1.9, 0.08 }, { side * 0.36, 0.72, -0.78 }, "robe", { rot = { 16, 0, side * -4 } })
		s:ball("Robe", { 0.24, 0.18, 0.08 }, { side * 0.36, -0.02, -1.02 }, "glow", { mat = "neon", rot = { 16, 0, 20 }, d = 2 })
	end)
	s:ball("Chest", { 1.5, 1.3, 1.16 }, { 0, 0.3, 0 }, "linen")
	-- pleated ruff
	for i = 0, 11 do
		local a = math.rad(i * 30)
		s:ball("Neck", { 0.4, 0.2, 0.66 }, { math.sin(a) * 0.72, 0.02, -math.cos(a) * 0.72 }, "linen", { rot = { if i % 2 == 0 then 14 else -14, -i * 30, 0 }, d = if i % 2 == 0 then 1 else 2 })
	end

	-- organ pipes on his back, each one taller than the last
	for i = 1, 5 do
		local h = 1.5 + i * 0.52
		local x = (i - 3) * 0.47
		local name = "Pipe" .. i
		s:bone(name, "Chest", { x, 0.1, 0.78 - math.abs(i - 3) * 0.09 }, { -5, 0, (3 - i) * 2.5 })
		s:cyl(name, 0.42, h, { 0, h / 2 - 0.5, 0 }, "brass", { mat = "metal" })
		s:cyl(name, 0.5, 0.12, { 0, h - 0.52, 0 }, "brassPale", { mat = "metal", d = 2 })
		s:cyl(name, 0.32, 0.04, { 0, h - 0.45, 0 }, "ink", { d = 3 })
		s:box(name, { 0.24, 0.12, 0.08 }, { 0, h - 0.95, -0.2 }, "ink", { d = 2 })
		s:wedge(name, { 0.24, 0.2, 0.1 }, { 0, h - 0.8, -0.2 }, "brassPale", { mat = "metal", d = 3 })
	end
	s:box("Chest", { 2.4, 0.26, 0.2 }, { 0, 0.5, 0.92 }, "brassDeep", { mat = "wood", rot = { 0, 0, 8 }, d = 2 })

	-- arms in wide bell sleeves
	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 0.66, 0.62, 0 }, { if side > 0 then 12 else 26, 0, if side > 0 then 34 else -16 })
		s:ball("Arm" .. L, { 0.62, 0.6, 0.62 }, { 0, 0.02, 0 }, "robe")
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.04, -0.66, 0 } }, 0.5, 0.48, "robe")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -0.68, 0 }, { if side > 0 then 50 else 62, if side > 0 then 0 else -24, 0 })
		s:cone("Fore" .. L, 0.52, 1.5, { 0, -0.72, 0 }, "robe")
		s:cyl("Fore" .. L, 1.08, 0.1, { 0, -0.7, 0 }, "brass", { mat = "metal" })
		s:cyl("Fore" .. L, 0.92, 0.04, { 0, -0.76, 0 }, "robeDeep", { d = 2 })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.86, 0 })
		s:ball("Hand" .. L, { 0.42, 0.44, 0.42 }, { 0, 0, 0 }, "skin")
		s:ball("Hand" .. L, { 0.16, 0.28, 0.16 }, { side * -0.18, 0.04, -0.12 }, "skin", { rot = { 20, 0, side * 30 }, d = 3 })
		-- only the shoe tips show under the robe
		s:bone("Leg" .. L, "Hips", { side * 0.42, 0, 0 })
		s:bone("Foot" .. L, "Leg" .. L, { 0, -1.02, 0 })
		s:ball("Foot" .. L, { 0.56, 0.44, 0.96 }, { 0, -0.06, -0.56 }, "ink")
		s:ball("Foot" .. L, { 0.2, 0.2, 0.2 }, { 0, 0.12, -0.92 }, "brassPale", { mat = "metal", d = 2 })
	end)

	-- head: bowl cut with a dead straight fringe
	s:ball("Head", { 1.7, 1.62, 1.56 }, { 0, 0.78, 0 }, "skin")
	s:ball("Head", { 1.98, 1.5, 1.82 }, { 0, 1.08, 0.14 }, "hair")
	s:cyl("Head", 1.92, 0.5, { 0, 0.86, 0.24 }, "hair")
	for i = -2, 2 do
		s:box("Head", { 0.44, 0.5, 0.14 }, { i * 0.36, 1.12, -0.8 + math.abs(i) ^ 1.6 * 0.09 }, "hair", { rot = { -10, i * -17, 0 }, d = if i % 2 == 0 then 1 else 2, shadow = false })
	end
	-- two short loops on top, like the end of a note
	s:bone("Curl", "Head", { 0.1, 1.76, 0.1 }, { 0, 0, -8 })
	s:curve("Curl", { { 0, 0, 0, 0.2 }, { 0.06, 0.34, 0, 0.17 }, { 0.36, 0.42, 0, 0.13 }, { 0.44, 0.2, 0, 0.09 } }, 5, "hair", { d = 2 })
	s:sway({ "Curl" }, { stiff = 90, damp = 6, lift = 40, wind = 6 })
	s:eyes("Head", { 0.36, 0.72, -0.72 }, { 0.32, 0.46 }, "eye", { brow = "hair", tilt = -4, turn = 16, on = "full" })
	s:mask("Head", { 1.6, 1.36, 0.7 }, { 0, 0.68, -0.5 }, { glow = "glow", drop = -0.04 })
	-- the mouth is always a little open; when he sings it is most of his face
	s:ball("Head", { 0.2, 0.24, 0.1 }, { 0, 0.32, -0.73 }, "robeDeep", { face = "open|blink", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.46, 0.62, 0.16 }, { 0, 0.3, -0.7 }, "robeDeep", { face = "angry", shadow = false })
	s:ball("Head", { 0.3, 0.2, 0.12 }, { 0, 0.14, -0.74 }, "cheek", { face = "angry", d = 2, shadow = false })
	s:ball("Head", { 0.26, 0.2, 0.1 }, { 0, 0.3, -0.72 }, "robeDeep", { face = "hurt", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.36, 0.22, 0.1 }, { 0, 0.32, -0.72 }, "robeDeep", { face = "happy", d = 2, shadow = false, on = "full" })
	s:mirror(function(side)
		s:ball("Head", { 0.3, 0.16, 0.08 }, { side * 0.55, 0.42, -0.64 }, "cheek", { rot = { 0, side * -26, 0 }, d = 3, shadow = false, on = "full" })
	end)

	-- the tuning fork
	s:bone("Fork", "HandR", { 0, 0, -0.06 }, { -59.3, 13.2, -44.8 })
	s:cyl("Fork", 0.17, 3.3, { 0, 0.02, 0 }, "brassDeep", { mat = "wood" })
	s:ball("Fork", { 0.34, 0.34, 0.34 }, { 0, -1.68, 0 }, "brass", { mat = "metal" })
	s:ball("Fork", { 0.36, 0.42, 0.36 }, { 0, 1.7, 0 }, "brassPale", { mat = "metal", d = 2 })
	s:bone("Tines", "Fork", { 0, 1.9, 0 })
	s:curve("Tines", { { -0.4, 0.42, 0, 0.24 }, { -0.36, 0.12, 0, 0.26 }, { 0, -0.06, 0, 0.28 }, { 0.36, 0.12, 0, 0.26 }, { 0.4, 0.42, 0, 0.24 } }, 6, "brass", { mat = "metal" })
	s:mirror(function(side)
		s:cyl("Tines", 0.22, 1.5, { side * 0.4, 1.08, 0 }, "brass", { mat = "metal" })
		s:cyl("Tines", 0.27, 0.3, { side * 0.4, 1.78, 0 }, "glow", { mat = "neon" })
	end)
	s:trail("Tines", { 0, -0.2, 0 }, { 0, 1.5, 0 }, "FFF0B3")
	s:socket("Hand", "Tines", { 0, 1.2, 0 })
	s:socket("Mouth", "Head", { 0, 0.3, -0.8 })
	s:socket("Top", "Head", { 0, 1.9, 0 })

	-- ───── animation ─────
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
	Moves.hits(s, { low = 0.75, fall = "back", hurt = { Curl = { { 0, 0, 0, 0 }, { 0.1, 40, 0, 0, e = "out" }, { 0.36, 0, 0, 0 } } } })
	-- rises out of the floor on one long note
	s:clip("spawn", {
		length = 1, fade = 0,
		keys = {
			Hips = { { 0, 0, 300, 0, y = -5.8 }, { 0.6, 0, 0, 0, y = 0.4, e = "out" }, { 0.8, 0, 0, 0, y = -0.06, e = "in" }, { 1, 0, 0, 0 } },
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
				local y = 1.6 + line * 0.34 + 0.34 * math.sin(a * 3 + t * 2.4) + math.sin(t * 0.8) * 0.2
				local p = (c.root * CFrame.new(math.cos(a) * 2.1, y, math.sin(a) * 2.1)).Position
				if last then
					d:beam(last, p, 0.05, if line == 0 then GOLD else PALE, 0.7 * c.power)
				end
				last = p
			end
		end
		-- the notes ride on it
		for i = 1, 3 do
			local a = i * 2.094 + t * 0.9
			local y = 1.78 + 0.34 * math.sin(a * 3 + t * 2.4) + math.sin(t * 0.8) * 0.2
			local at = c.root * CFrame.new(math.cos(a) * 2.1, y, math.sin(a) * 2.1) * CFrame.Angles(0, -a, 0)
			d:ball(at, Vector3.new(0.3, 0.22, 0.22), GOLD, c.power)
			d:box(at * CFrame.new(0.12, 0.3, 0), Vector3.new(0.05, 0.6, 0.05), GOLD, c.power)
		end
		d:light((c.root * CFrame.new(0, 2.4, 0)).Position, GOLD, 9, 0.6 * c.power)
	end)
end
