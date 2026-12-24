--!strict
-- Rime: a splinter of the frozen lake that grew legs. A cracked crystal on four needles with one cold eye that turns to
-- wherever you go. It steps like a clock, spins up on one point and shatters into you.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Ease = Kit.Ease

local FROST = Color3.fromHex("CFE6F2")

return function(s: Kit.Builder)
	s:palette({ ice = "A6D8F0", pale = "F1FAFF", deep = "4F92C4", glow = "6FD6F5", slit = "0F1E33" })
	s.info.height, s.info.radius = 2.6, 0.9

	s:bone("All", "Root", { 0, 0, 0 })
	s:bone("Body", "All", { 0, 1.2, 0 })
	s:bone("Eye", "Body", { 0, 0.16, -0.42 })
	s:box("Body", { 0.98, 0.98, 0.98 }, { 0, 0.16, 0 }, "deep", { rot = { 0, 0, 45 }, mat = "ice" })
	s:cone("Body", 0.6, 1.2, { 0, 0.42, 0.06 }, "ice", { rot = { 10, 0, 0 }, mat = "ice" })
	s:cone("Body", 0.58, 0.85, { 0, 0, 0.02 }, "ice", { rot = { 180, 0, 0 }, mat = "ice" })
	s:ball("Eye", { 0.84, 0.6, 0.3 }, { 0, 0, -0.08 }, "slit", { line = false, shadow = false })
	s:ball("Eye", { 0.44, 0.44, 0.2 }, { 0, 0, -0.17 }, "glow", { mat = "neon", line = false, shadow = false })
	s:box("Eye", { 0.09, 0.36, 0.1 }, { 0, 0, -0.25 }, "slit", { line = false, shadow = false })
	s:box("Eye", { 0.98, 0.2, 0.34 }, { 0, 0.26, -0.14 }, "ice", { rot = { -16, 0, 0 }, mat = "ice", line = false, shadow = false, d = 2 })
	s:mirror(function(side, L)
		s:cone("Body", 0.22, 0.95, { side * 0.4, 0.42, 0.2 }, "pale", { rot = { 20, 0, side * -48 }, mat = "ice", d = if side < 0 then 1 else 2 })
		s:bone("Leg" .. L, "All", { side * 0.42, 1.1, -0.38 })
		s:bone("Back" .. L, "All", { side * 0.42, 1.1, 0.42 })
		s:cone("Leg" .. L, 0.17, 1.4, { 0, 0.05, 0 }, "pale", { rot = { 156, 0, side * -26 }, mat = "ice", shadow = false })
		s:cone("Back" .. L, 0.17, 1.4, { 0, 0.05, 0 }, "ice", { rot = { 204, 0, side * -26 }, mat = "ice", shadow = false })
	end)

	s:clip("idle", { length = 2, loop = true, waves = { { "Body", "y", 0.04, 1 }, { "Eye", "ry", 22, 2 }, { "Eye", "rx", 8, 1.3 } } })
	-- hard little steps, two needles at a time
	s:clip("walk", {
		length = 0.36, loop = true,
		keys = {
			Body = { { 0, 0, 8, 3, y = 0 }, { 0.09, 0, 8, 3, y = 0.1, e = "snap" }, { 0.18, 0, -8, -3, y = 0, e = "snap" }, { 0.27, 0, -8, -3, y = 0.1, e = "snap" }, { 0.36, 0, 8, 3, y = 0, e = "snap" } },
			LegL = { { 0, 24, 0, 0 }, { 0.18, -24, 0, 0, e = "snap" }, { 0.36, 24, 0, 0, e = "snap" } }, BackR = { { 0, 24, 0, 0 }, { 0.18, -24, 0, 0, e = "snap" }, { 0.36, 24, 0, 0, e = "snap" } },
			LegR = { { 0, -24, 0, 0 }, { 0.18, 24, 0, 0, e = "snap" }, { 0.36, -24, 0, 0, e = "snap" } }, BackL = { { 0, -24, 0, 0 }, { 0.18, 24, 0, 0, e = "snap" }, { 0.36, -24, 0, 0, e = "snap" } },
		},
	})
	-- grows out of the ground, point first, then the legs break free
	s:clip("spawn", {
		length = 0.55,
		keys = {
			All = { { 0, 0, 0, 0, y = -3 }, { 0.12, 0, 0, 0, y = -1.5, e = "snap" }, { 0.24, 0, 0, 0, y = -0.7, e = "snap" }, { 0.36, 0, 0, 0, y = 0.2, e = "snap" }, { 0.55, 0, 0, 0, e = "in" } },
			LegL = { { 0, 0, 0, -30 }, { 0.36, 0, 0, -30 }, { 0.46, 0, 0, 0, e = "snap" } }, LegR = { { 0, 0, 0, 30 }, { 0.36, 0, 0, 30 }, { 0.46, 0, 0, 0, e = "snap" } },
			BackL = { { 0, 0, 0, -30 }, { 0.36, 0, 0, -30 }, { 0.46, 0, 0, 0, e = "snap" } }, BackR = { { 0, 0, 0, 30 }, { 0.36, 0, 0, 30 }, { 0.46, 0, 0, 0, e = "snap" } },
		},
	})
	-- pulls its legs in, spins on its point like a top and comes down on it
	s:clip("attack", {
		length = 0.9, hit = 0.6,
		keys = {
			All = { { 0, 0, 0, 0 }, { 0.16, 0, 60, 0, y = -0.3, e = "out" }, { 0.44, 0, 900, 0, y = 1.9, z = -0.4, e = "in" }, { 0.6, 0, 1440, 0, y = -0.45, z = -0.95, e = "in" }, { 0.9, 0, 1440, 0, y = -0.6, z = -0.95 } },
			LegL = { { 0, 0, 0, 0 }, { 0.2, 0, 0, -34, e = "snap" }, { 0.44, 60, 0, 40 }, { 0.6, 0, 0, -34, e = "in" } }, LegR = { { 0, 0, 0, 0 }, { 0.2, 0, 0, 34, e = "snap" }, { 0.44, 60, 0, -40 }, { 0.6, 0, 0, 34, e = "in" } },
			BackL = { { 0, 0, 0, 0 }, { 0.2, 0, 0, -34, e = "snap" }, { 0.44, -60, 0, 40 }, { 0.6, 0, 0, -34, e = "in" } }, BackR = { { 0, 0, 0, 0 }, { 0.2, 0, 0, 34, e = "snap" }, { 0.44, -60, 0, -40 }, { 0.6, 0, 0, 34, e = "in" } },
		},
	})
	s:clip("hurt", { length = 0.25, keys = { Body = { { 0, 0, 0, 0 }, { 0.05, 0, 50, 16, y = 0.12, e = "snap" }, { 0.25, 0, 0, 0 } } } })
	s:clip("fall", { length = 0.35, hold = true, keys = { All = { { 0, 0, 0, 0 }, { 0.1, 0, 30, 40, y = 0.4, e = "out" }, { 0.35, 0, 60, 110, y = -2.4, e = "in" } } } })
	s:clip("cheer", { length = 0.6, keys = { All = { { 0, 0, 0, 0 }, { 0.3, 0, 360, 0, y = 0.9, e = "out" }, { 0.5, 0, 720, 0, e = "in" } } } })

	s:aura(function(d, t, c)
		-- cold runs off it and lies on the floor
		d:disc(c.root * CFrame.new(0, 0.06, 0), 1 + 0.07 * math.sin(t * 3), FROST, 0.22)
		local spin = c.clip("attack")
		if spin and spin > 0.16 and spin < 0.62 then
			local x = Ease.at(spin, 0.16, 0.44)
			d:ring(CFrame.new(c.bone("Body").Position), 1.15, 0.16, FROST, 0.8 * x)
		end
	end)
end
