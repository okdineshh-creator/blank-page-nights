--!strict
-- Cinder: a live coal that jumped out of the furnace. A black, broken lump with fire in its cracks, a molten mouth and a crest
-- of flames. It does not walk: it pops from the floor like a coal in a grate, and glows brighter before it goes off.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Ease = Kit.Ease

local BODY, HEART = { Color3.fromHex("7A1C0C"), Color3.fromHex("E8571C"), Color3.fromHex("FFB13A") }, { Color3.fromHex("FFB13A"), Color3.fromHex("FFE9B0") }
local UPWARD, GLOW = { 1, 0.9, 0 }, Color3.fromHex("F0641E")

return function(s: Kit.Builder)
	s:palette({ coal = "1D1719", rock = "332624", fire = "F0641E", hot = "FFC25A" })
	s.info.height, s.info.radius = 2.2, 0.9

	s:bone("All", "Root", { 0, 0, 0 })
	s:bone("Body", "All", { 0, 0.95, 0 })
	s:bone("Jaw", "Body", { 0, -0.16, 0.2 })
	s:ball("Body", { 1.5, 1.05, 1.4 }, { 0, 0.42, 0.04 }, "coal", { mat = "stone" })
	s:box("Body", { 0.98, 0.98, 0.98 }, { 0.12, 0.46, 0.22 }, "rock", { rot = { 38, 24, 44 }, mat = "stone" })
	s:ball("Body", { 0.96, 0.56, 1.24 }, { 0, 0, -0.06 }, "fire", { mat = "neon", line = false, shadow = false })
	s:ball("Jaw", { 1.42, 0.52, 1.36 }, { 0, -0.32, -0.2 }, "coal", { rot = { 6, 0, 0 }, mat = "stone" })
	s:mirror(function(side, L)
		s:box("Body", { 0.4, 0.13, 0.12 }, { side * 0.32, 0.44, -0.6 }, "hot", { mat = "neon", rot = { 0, side * -20, side * 28 }, line = false, shadow = false })
		s:cone("Jaw", 0.13, 0.5, { side * 0.17, -0.22, -0.72 }, "coal", { line = false, shadow = false, d = 2 })
		s:cone("Body", 0.26, 0.95, { side * 0.44, 0.6, 0.12 }, "rock", { rot = { 24, 0, side * -38 }, mat = "stone" })
		s:bone("Leg" .. L, "All", { side * 0.4, 0.55, 0 })
		s:box("Leg" .. L, { 0.44, 0.6, 0.6 }, { 0, -0.24, -0.06 }, "rock", { rot = { 0, side * 14, 0 }, mat = "stone", shadow = false })
	end)
	s:box("Body", { 0.08, 0.7, 0.08 }, { -0.06, 0.72, -0.5 }, "fire", { mat = "neon", rot = { 38, 0, -16 }, line = false, shadow = false, d = 2 })

	s:clip("idle", { length = 1.4, loop = true, waves = { { "Body", "y", 0.05, 0.7 }, { "Body", "rz", 4, 1.4 }, { "Jaw", "rx", 7, 0.7 } } })
	-- pop, pop, pop
	s:clip("walk", {
		length = 0.42, loop = true,
		keys = {
			All = { { 0, 0, 0, 0 }, { 0.17, 0, 0, 0, y = 0.95, e = "out" }, { 0.33, 0, 0, 0, e = "in" }, { 0.42, 0, 0, 0 } },
			Body = { { 0, 14, 0, 0, y = -0.2 }, { 0.12, -14, 0, 7, e = "out" }, { 0.3, 10, 0, -5 }, { 0.36, 18, 0, 0, y = -0.26, e = "in" }, { 0.42, 14, 0, 0, y = -0.2 } },
			Jaw = { { 0, 4, 0, 0 }, { 0.17, -24, 0, 0 }, { 0.34, 6, 0, 0, e = "in" }, { 0.42, 4, 0, 0 } },
			LegL = { { 0, 0, 0, 0 }, { 0.17, 40, 0, 0 }, { 0.33, -10, 0, 0 }, { 0.42, 0, 0, 0 } }, LegR = { { 0, 0, 0, 0 }, { 0.17, 28, 0, 0 }, { 0.33, -16, 0, 0 }, { 0.42, 0, 0, 0 } },
		},
	})
	-- spat out of the ground, end over end
	s:clip("spawn", {
		length = 0.55,
		keys = {
			All = { { 0, 0, 0, 0, y = -2.4 }, { 0.22, 0, 0, 0, y = 2.3, e = "out" }, { 0.44, 0, 0, 0, y = 0, e = "in" }, { 0.55, 0, 0, 0 } },
			Body = { { 0, 0, 0, 0 }, { 0.22, -200, 0, 0 }, { 0.43, -360, 0, 0 }, { 0.47, -345, 0, 0, y = -0.3, e = "in" }, { 0.55, -360, 0, 0, e = "back" } },
		},
	})
	-- swells in short jerks, rolls through the air and goes off
	s:clip("attack", {
		length = 0.9, hit = 0.6,
		keys = {
			All = { { 0, 0, 0, 0 }, { 0.26, 0, 0, 0 }, { 0.44, 0, 0, 0, y = 2.2, z = -0.5, e = "out" }, { 0.6, 0, 0, 0, y = 0, z = -0.9, e = "in" }, { 0.9, 0, 0, 0, z = -0.9 } },
			Body = {
				{ 0, 0, 0, 0 }, { 0.07, 8, 0, 9, y = -0.14, e = "snap" }, { 0.14, 8, 0, -9, y = -0.22, e = "snap" }, { 0.21, 12, 0, 9, y = -0.32, e = "snap" }, { 0.27, 16, 0, 0, y = -0.4 },
				{ 0.44, 190, 0, 0, e = "out" }, { 0.6, 372, 0, 0, y = -0.3, e = "in" }, { 0.9, 372, 0, 0, y = -0.45 },
			},
			Jaw = { { 0, 0, 0, 0 }, { 0.26, 8, 0, 0 }, { 0.46, -46, 0, 0, e = "out" }, { 0.6, 4, 0, 0, e = "snap" } },
		},
	})
	s:clip("hurt", { length = 0.25, keys = { Body = { { 0, 0, 0, 0 }, { 0.06, 22, 0, -20, y = 0.14, e = "snap" }, { 0.25, 0, 0, 0 } } } })
	s:clip("fall", { length = 0.4, hold = true, keys = { All = { { 0, 0, 0, 0 }, { 0.12, 30, 0, -30, y = 0.9, e = "out" }, { 0.4, 110, 0, -80, y = -2.2, e = "in" } } } })
	s:clip("cheer", { length = 0.6, keys = { All = { { 0, 0, 0, 0 }, { 0.2, 0, 0, 12, y = 1.1, e = "out" }, { 0.45, 0, 0, 0, e = "in" } } } })

	s:aura(function(d, t, c)
		local head: Vector3 = (c.bone("Body") * CFrame.new(0, 0.62, 0.15)).Position
		local rage = c.clip("attack")
		local hot = if rage and rage < 0.6 then Ease.at(rage, 0, 0.5) else 0
		for i = 1, if d.low then 1 else 2 do
			local sway = Vector3.new(math.sin(t * 9 + i * 2.6), 0, math.cos(t * 7.3 + i)) * 0.22
			local tall = (1.15 - 0.3 * i + 0.16 * math.sin(t * 13 + i * 4)) * (1 + hot * 0.9)
			local foot = head + c.root.RightVector * ((i - 1.5) * 0.3)
			d:lick(foot, foot + Vector3.new(0, tall * 0.35, 0) - sway, foot + Vector3.new(0, tall * 0.7, 0) + sway, foot + Vector3.new(0, tall, 0) + sway * 1.8, 0.95, 0.12, BODY, UPWARD, 0.95, "soft")
		end
		if hot > 0 then
			d:lick(head - Vector3.new(0, 0.7, 0), head, head, head + Vector3.new(0, 0.9 + hot, 0), 1 + hot, 0.3, HEART, UPWARD, hot, "soft")
			d:light(head, GLOW, 7, hot * 0.6)
		end
	end)
end
