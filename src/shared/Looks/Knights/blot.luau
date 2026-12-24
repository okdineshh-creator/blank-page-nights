--!strict
-- Blot: a lump of angry ink on two legs, all teeth and two burning eyes, with a corner of its page still stuck to its back.
-- It runs bent forward, swells, jumps and bursts. Made of few parts, because it comes by the dozen.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Ease = Kit.Ease

local GLOW, INK = Color3.fromHex("FF5A2E"), Color3.fromHex("15131C")

return function(s: Kit.Builder)
	s:palette({ ink = "17141F", deep = "2B2638", tooth = "F3ECDD", glow = "FF5A2E", page = "E6DAC0" })
	s.info.height, s.info.radius = 2.4, 0.9

	s:bone("All", "Root", { 0, 0, 0 })
	s:bone("Body", "All", { 0, 1.15, 0 })
	s:bone("Jaw", "Body", { 0, -0.2, 0.1 })
	s:ball("Body", { 1.55, 1.3, 1.45 }, { 0, 0.08, 0 }, "ink")
	s:ball("Jaw", { 1.24, 0.5, 1.2 }, { 0, -0.2, -0.18 }, "deep")
	for _, x in { -0.34, 0, 0.34 } do
		s:cone("Body", 0.1, 0.32, { x, -0.14, -0.62 + math.abs(x) * 0.3 }, "tooth", { rot = { 180, 0, 0 }, line = false, shadow = false, d = if x == 0 then 2 else 1 })
	end
	s:mirror(function(side, L)
		s:ball("Body", { 0.4, 0.17, 0.16 }, { side * 0.32, 0.24, -0.62 }, "glow", { mat = "neon", rot = { 0, side * -18, side * 26 }, line = false, shadow = false })
		s:cone("Body", 0.2, 0.75, { side * 0.44, 0.5, 0.06 }, "ink", { rot = { 14, 0, side * -24 } })
		s:bone("Leg" .. L, "All", { side * 0.38, 0.72, 0.04 })
		s:ball("Leg" .. L, { 0.34, 0.74, 0.38 }, { 0, -0.3, 0 }, "ink", { shadow = false })
		s:ball("Leg" .. L, { 0.42, 0.2, 0.66 }, { 0, -0.62, -0.14 }, "deep", { shadow = false, d = 2 })
	end)
	s:ball("Body", { 0.6, 0.5, 0.8 }, { 0, -0.06, 0.72 }, "ink", { d = 2, shadow = false })
	s:box("Body", { 0.72, 0.86, 0.05 }, { 0.16, 0.46, 0.62 }, "page", { rot = { -28, 8, 14 }, d = 2, shadow = false, line = false })

	s:clip("idle", { length = 1.2, loop = true, waves = { { "Body", "y", 0.07, 0.6 }, { "Body", "rz", 6, 1.2 }, { "Jaw", "rx", 9, 0.6 } } })
	s:clip("walk", {
		length = 0.36, loop = true,
		waves = { { "Body", "y", 0.16, 0.18 }, { "Body", "rz", 9, 0.36 }, { "LegL", "rx", 58, 0.36 }, { "LegR", "rx", 58, 0.36, 0.5 }, { "Jaw", "rx", 14, 0.18 } },
		keys = { Body = { { 0, -16, 0, 0, z = -0.12 } } },
	})
	-- up out of a puddle of its own
	s:clip("spawn", {
		length = 0.5,
		keys = {
			All = { { 0, 0, 0, 0, y = -2.6 }, { 0.22, 0, 160, 0, y = 1.5, e = "out" }, { 0.4, 0, 360, 0, y = 0, e = "in" }, { 0.5, 0, 360, 0 } },
			Body = { { 0, 30, 0, 0 }, { 0.22, -20, 0, 0, e = "out" }, { 0.42, 6, 0, 0, y = -0.24, e = "in" }, { 0.5, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.2, -34, 0, 0 }, { 0.5, 0, 0, 0 } },
		},
	})
	-- it crouches, swells, jumps with its mouth wide open and bursts where it lands
	s:clip("attack", {
		length = 0.9, hit = 0.6,
		keys = {
			All = { { 0, 0, 0, 0 }, { 0.2, 0, 0, 0 }, { 0.42, 0, 0, 0, y = 1.9, z = -0.5, e = "out" }, { 0.6, 0, 0, 0, y = 0, z = -0.9, e = "in" }, { 0.9, 0, 0, 0, z = -0.9 } },
			Body = { { 0, 0, 0, 0 }, { 0.2, 18, 0, 0, y = -0.42, e = "out" }, { 0.42, -38, 0, 0, e = "out" }, { 0.6, 24, 0, 0, y = -0.5, e = "in" }, { 0.9, 24, 0, 0, y = -0.6 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.2, 6, 0, 0 }, { 0.4, -52, 0, 0, e = "out" }, { 0.6, 0, 0, 0, e = "snap" } },
			LegL = { { 0, 0, 0, 0 }, { 0.2, 20, 0, 0 }, { 0.42, 62, 0, 0 }, { 0.6, 0, 0, 0 } }, LegR = { { 0, 0, 0, 0 }, { 0.2, 20, 0, 0 }, { 0.42, 62, 0, 0 }, { 0.6, 0, 0, 0 } },
		},
	})
	s:clip("hurt", { length = 0.25, keys = { Body = { { 0, 0, 0, 0 }, { 0.06, 24, 0, 18, y = 0.2, e = "snap" }, { 0.25, 0, 0, 0 } } } })
	s:clip("fall", { length = 0.4, hold = true, keys = { All = { { 0, 0, 0, 0 }, { 0.12, -60, 0, 40, y = 1.2, e = "out" }, { 0.34, -140, 0, 90, y = -2.2, e = "in" } } } })
	s:clip("cheer", { length = 0.6, keys = { All = { { 0, 0, 0, 0 }, { 0.2, -14, 0, 0, y = 0.7, e = "out" }, { 0.45, 0, 0, 0, e = "in" } } } })

	s:aura(function(d, _, c)
		local at: CFrame = c.root * CFrame.new(0, 0.06, 0)
		local swell = c.clip("attack")
		if swell and swell < 0.6 then
			local x = Ease.at(swell, 0.05, 0.6)
			d:ball(c.bone("Body").Position, 1.6 + x * 1.1, GLOW, 0.12 + 0.4 * x)
		elseif not d.low then
			d:disc(at, 0.62, INK, 0.45)
		end
	end)
end
