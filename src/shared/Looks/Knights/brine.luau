--!strict
-- Brine: a drop out of the deepest part of the sea, with the teeth of what lives down there. One wet teardrop, a torn fin on
-- its back, two side fins and pale eyes that never blink. It rides its own little wave, dives and leaps at you like a pike.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Ease = Kit.Ease

local FOAM, WAKE, SIDES = { Color3.fromHex("2E8FA3"), Color3.fromHex("CFEDEE") }, Color3.fromHex("14414E"), { 0.1, 0.9 }

return function(s: Kit.Builder)
	s:palette({ sea = "17566A", deep = "0C2B3A", belly = "7FC4C6", tooth = "EAF4EF", glow = "C9FBF0", mouth = "071720" })
	s.info.height, s.info.radius = 2.4, 0.9

	s:bone("All", "Root", { 0, 0, 0 })
	s:bone("Body", "All", { 0, 0.95, 0 })
	s:bone("Jaw", "Body", { 0, -0.1, 0.15 })
	s:bone("Tip", "Body", { 0, 0.5, 0.25 })
	s:ball("Body", { 1.5, 1.42, 1.62 }, { 0, 0.1, 0 }, "sea", { mat = "ice" })
	s:cone("Tip", 0.52, 1.15, { 0, -0.12, 0 }, "sea", { rot = { 34, 0, 0 }, mat = "ice" })
	s:ball("Body", { 1.24, 0.62, 0.76 }, { 0, -0.03, -0.54 }, "mouth", { line = false, shadow = false })
	s:ball("Jaw", { 1.26, 0.56, 1.34 }, { 0, -0.26, -0.22 }, "belly")
	for _, x in { -0.32, 0, 0.32 } do
		s:cone("Body", 0.08, 0.5, { x, 0.2, -0.88 + math.abs(x) * 0.36 }, "tooth", { rot = { 170, 0, 0 }, line = false, shadow = false, d = if x == 0 then 2 else 1 })
	end
	s:wedge("Body", { 0.09, 0.95, 1.05 }, { 0, 0.72, 0.5 }, "deep", { rot = { -10, 0, 0 }, shadow = false, d = 2 })
	s:mirror(function(side, L)
		s:ball("Body", { 0.44, 0.15, 0.14 }, { side * 0.42, 0.42, -0.62 }, "glow", { mat = "neon", rot = { 0, side * -28, side * 30 }, line = false, shadow = false })
		s:bone("Fin" .. L, "Body", { side * 0.66, -0.12, 0.1 })
		s:wedge("Fin" .. L, { 0.08, 0.8, 1 }, { side * 0.22, 0, 0.2 }, "deep", { rot = { 0, 0, side * 74 }, shadow = false })
	end)

	s:clip("idle", { length = 1.6, loop = true, waves = { { "Body", "y", 0.1, 0.8 }, { "Tip", "rz", 12, 1.6 }, { "FinL", "rz", 16, 0.8 }, { "FinR", "rz", -16, 0.8 }, { "Jaw", "rx", 5, 1.6 } } })
	-- up and down over its own wave
	s:clip("walk", {
		length = 0.56, loop = true,
		waves = { { "Body", "y", 0.26, 0.56 }, { "Body", "rx", 17, 0.56, 0.25 }, { "Body", "rz", 7, 1.12 }, { "Tip", "rx", 20, 0.56, 0.5 }, { "FinL", "rz", 30, 0.28 }, { "FinR", "rz", -30, 0.28 }, { "Jaw", "rx", 8, 0.56 } },
	})
	-- a fountain that turns into a mouth
	s:clip("spawn", {
		length = 0.55,
		keys = {
			All = { { 0, 0, 0, 0, y = -2.6 }, { 0.2, 0, 0, 0, y = 1.7, e = "out" }, { 0.42, 0, 0, 0, y = 0, e = "in" }, { 0.55, 0, 0, 0 } },
			Body = { { 0, -80, 0, 0 }, { 0.2, -60, 0, 0 }, { 0.42, 24, 0, 0, y = -0.3, e = "in" }, { 0.55, 0, 0, 0, e = "back" } },
			Jaw = { { 0, 0, 0, 0 }, { 0.24, -30, 0, 0 }, { 0.44, 0, 0, 0, e = "snap" } },
		},
	})
	-- goes under, only the fin still cuts through, then the leap
	s:clip("attack", {
		length = 0.9, hit = 0.6,
		keys = {
			All = { { 0, 0, 0, 0 }, { 0.2, 0, 0, 0, y = -1.35, e = "in" }, { 0.3, 0, 0, 0, y = -1.35 }, { 0.46, 0, 0, 0, y = 1.7, z = -0.5, e = "out" }, { 0.6, 0, 0, 0, y = 0, z = -1, e = "in" }, { 0.9, 0, 0, 0, z = -1 } },
			Body = { { 0, 0, 0, 0 }, { 0.2, 34, 0, 0 }, { 0.3, -62, 0, 0 }, { 0.46, -34, 0, 0 }, { 0.6, 44, 0, 0, y = -0.3, e = "in" }, { 0.9, 50, 0, 0, y = -0.6 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0 }, { 0.46, -44, 0, 0, e = "out" }, { 0.6, 0, 0, 0, e = "snap" } },
			Tip = { { 0, 0, 0, 0 }, { 0.3, 30, 0, 0 }, { 0.6, -20, 0, 0 }, { 0.9, 0, 0, 0 } },
		},
	})
	s:clip("hurt", { length = 0.25, keys = { Body = { { 0, 0, 0, 0 }, { 0.06, -26, 16, 12, y = 0.2, e = "snap" }, { 0.25, 0, 0, 0 } } } })
	s:clip("fall", { length = 0.4, hold = true, keys = { All = { { 0, 0, 0, 0 }, { 0.1, 0, 0, 0, y = 0.5, e = "out" }, { 0.4, 0, 90, 0, y = -2.6, e = "in" } }, Body = { { 0, 0, 0, 0 }, { 0.4, -90, 0, 0, e = "in" } } } })
	s:clip("cheer", { length = 0.7, keys = { All = { { 0, 0, 0, 0 }, { 0.25, 0, 0, 0, y = 1.2, e = "out" }, { 0.5, 0, 360, 0, e = "in" } } } })

	s:aura(function(d, t, c)
		local floor: CFrame = c.root * CFrame.new(0, 0.07, 0)
		local under = c.clip("attack")
		d:disc(floor, 0.95 + 0.06 * math.sin(t * 5), WAKE, if under and under < 0.45 then 0.85 else 0.55)
		if not d.low then
			-- a bow wave to both sides, like in front of a boat
			local bow = floor * CFrame.new(0, 0.12, -0.9)
			local wide = 0.5 + 0.12 * math.sin(t * 11) + (if under then 0.5 * Ease.at(under, 0.05, 0.25) else 0)
			for side = -1, 1, 2 do
				local out = floor * CFrame.new(side * (0.95 + wide * 0.4), 0.1, 1)
				d:lick(out.Position, (floor * CFrame.new(side * 1.1, 0.25, 0.2)).Position, (floor * CFrame.new(side * 0.7, 0.3, -0.7)).Position, bow.Position, 0.16, wide, FOAM, SIDES, 0.75, "soft")
			end
		end
	end)
end
