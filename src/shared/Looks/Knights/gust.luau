--!strict
-- Gust: a kite that cut its own string. Torn cloth on a crossed frame, two slit eyes and a ripped mouth with the storm behind
-- it, bamboo hooks for hands and a long tail. It never touches the ground: it hangs in its own wind, climbs and dives nose first.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Ease = Kit.Ease

local TAIL, AIR = { Color3.fromHex("8E2F33"), Color3.fromHex("D9CDB2") }, { Color3.fromHex("8FA9A6"), Color3.fromHex("DCE8E2") }
local SOLID, THIN = { 1, 1 }, { 0.15, 0.8, 0.1 }

return function(s: Kit.Builder)
	s:palette({ red = "8E2F33", cloth = "D9CDB2", dark = "2A2230", wood = "7A5A36", glow = "F0B63C" })
	s.info.height, s.info.radius = 2.9, 0.9

	s:bone("All", "Root", { 0, 0, 0 })
	s:bone("Body", "All", { 0, 1.75, 0 })
	s:bone("Jaw", "Body", { 0, -0.1, -0.1 })
	-- four triangles make the kite: two short ones on top, two long ones below
	s:mirror(function(side)
		local upper, lower = if side < 0 then "red" else "cloth", if side < 0 then "cloth" else "red"
		s:wedge("Body", { 0.09, 0.82, 0.92 }, { side * 0.46, 0.62, 0 }, upper, { rot = { 0, side * -90, 0 } })
		s:wedge("Jaw", { 0.09, 1.3, 0.92 }, { side * 0.46, -0.32, 0.1 }, lower, { rot = { 180, side * 90, 0 } })
		s:box("Body", { 0.46, 0.13, 0.1 }, { side * 0.33, 0.45, -0.1 }, "glow", { mat = "neon", rot = { 0, 0, side * 28 }, line = false, shadow = false })
	end)
	s:box("Body", { 0.08, 2.2, 0.08 }, { 0, 0.05, 0.1 }, "wood", { shadow = false, d = 2 })
	s:box("Body", { 2.1, 0.08, 0.08 }, { 0, 0.2, 0.1 }, "wood", { shadow = false })
	s:box("Body", { 0.98, 0.3, 0.06 }, { 0, 0.02, -0.04 }, "dark", { line = false, shadow = false })
	for _, x in { -0.27, 0.27 } do
		s:cone("Body", 0.09, 0.27, { x, 0.17, -0.09 }, "cloth", { rot = { 180, 0, 0 }, line = false, shadow = false, d = 2 })
	end
	s:mirror(function(side, L)
		s:bone("Hook" .. L, "Body", { side * 1.02, 0.2, 0.05 })
		s:cone("Hook" .. L, 0.12, 0.85, { side * 0.02, 0.05, -0.02 }, "wood", { rot = { -118, side * -16, 0 }, shadow = false })
	end)
	s:socket("Tail", "Jaw", { 0, -0.95, 0.1 })

	s:clip("idle", { length = 1.6, loop = true, waves = { { "Body", "y", 0.16, 1.6 }, { "Body", "rz", 9, 0.8 }, { "Body", "ry", 14, 1.6 }, { "Jaw", "rx", 6, 0.4 } } })
	s:clip("walk", {
		length = 0.6, loop = true,
		waves = { { "Body", "y", 0.18, 0.3 }, { "Body", "rz", 19, 0.6 }, { "Body", "x", 0.16, 0.6, 0.25 }, { "Jaw", "rx", 9, 0.15 }, { "HookL", "rx", 22, 0.3 }, { "HookR", "rx", 22, 0.3, 0.5 } },
		keys = { Body = { { 0, -34, 0, 0 } } },
	})
	-- blown out of the ground, turning like a leaf
	s:clip("spawn", {
		length = 0.5,
		keys = {
			All = { { 0, 0, 0, 0, y = -3.2 }, { 0.26, 0, 0, 0, y = 1.4, e = "out" }, { 0.5, 0, 0, 0, y = 0 } },
			Body = { { 0, 0, -540, 0 }, { 0.34, 0, 0, 0, e = "out" }, { 0.5, 0, 0, 0 } },
		},
	})
	-- climbs steeply, stands in the air for a breath and drops like a hawk
	s:clip("attack", {
		length = 0.9, hit = 0.6,
		keys = {
			All = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0, y = 2.6, z = 0.7, e = "out" }, { 0.44, 0, 0, 0, y = 2.7, z = 0.5 }, { 0.6, 0, 0, 0, y = -0.7, z = -1, e = "in" }, { 0.9, 0, 0, 0, y = -0.9, z = -1 } },
			Body = { { 0, 0, 0, 0 }, { 0.26, 44, 0, 0, e = "out" }, { 0.44, -20, 0, 0 }, { 0.6, -118, 0, 0, e = "in" }, { 0.9, -112, 0, 20 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.42, -24, 0, 0, e = "out" }, { 0.6, 0, 0, 0, e = "snap" } },
			HookL = { { 0, 0, 0, 0 }, { 0.42, 70, 0, 0, e = "out" }, { 0.6, -40, 0, 0, e = "in" }, { 0.9, -30, 0, 0 } }, HookR = { { 0, 0, 0, 0 }, { 0.42, 70, 0, 0, e = "out" }, { 0.6, -40, 0, 0, e = "in" }, { 0.9, -30, 0, 0 } },
		},
	})
	s:clip("hurt", { length = 0.3, keys = { Body = { { 0, 0, 0, 0 }, { 0.08, 38, 60, 30, y = 0.3, e = "snap" }, { 0.3, 0, 0, 0 } } } })
	s:clip("fall", { length = 0.5, hold = true, keys = { All = { { 0, 0, 0, 0 }, { 0.16, 30, 90, 50, y = 0.7, e = "out" }, { 0.5, 80, 320, 100, y = -3, e = "in" } } } })
	s:clip("cheer", { length = 0.7, keys = { All = { { 0, 0, 0, 0 }, { 0.3, 0, 200, 0, y = 1.2, e = "out" }, { 0.65, 0, 360, 0 } } } })

	s:aura(function(d, t, c)
		local from: Vector3 = c.socket("Tail").Position
		local back, side = -c.root.LookVector, c.root.RightVector
		local dive = c.clip("attack")
		local up = if dive and dive > 0.44 and dive < 0.8 then 2.4 else 0
		local swing = side * (0.5 * math.sin(t * 8))
		local tip = from + back * 1.7 + Vector3.new(0, up - 0.35 + 0.2 * math.sin(t * 6), 0) + side * (0.55 * math.sin(t * 8 - 2.4))
		d:lick(tip, tip:Lerp(from, 0.35) - swing, tip:Lerp(from, 0.7) + swing, from, 0.34, 0.2, TAIL, SOLID, 1, "ink")
		if not d.low then
			-- the wind that carries it goes round below
			local spin = t * 7
			local mid = c.root.Position + Vector3.new(0, 0.5, 0)
			for i = 0, 1 do
				local a = spin + i * math.pi
				local r = 0.85
				local p = function(turn: number, high: number): Vector3
					return mid + Vector3.new(math.cos(a + turn) * r, high, math.sin(a + turn) * r)
				end
				d:lick(p(-1.5, -0.1), p(-1, 0), p(-0.5, 0.1), p(0, 0.2), 0.08, 0.3, AIR, THIN, 0.6 * Ease.at(t, 0, 0.3), "soft")
			end
		end
	end)
end
