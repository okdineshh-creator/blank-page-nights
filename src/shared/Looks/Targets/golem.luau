--!strict
-- Stone Golem: an old gatekeeper, half out of the ground. Blows crack it until its heart shows and it bursts,
-- then the stones find their places again.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Ease = Kit.Ease

local HEART, EMBER, DUST = Color3.fromHex("FFD36A"), Color3.fromHex("FF9A3C"), Color3.fromHex("A8A2A8")

return function(s: Kit.Builder)
	s:palette({
		rock = "56545F", rockTop = "767480", rockDeep = "3A3943", slab = "66636F", iron = "2F2D38", moss = "5E6B3C", mossTop = "7E8C4E",
		gold = "C99A3E", heart = "FFE9A8", crack = "FFB648", eye = "FFD36A",
	})
	-- broken ground around the hips
	for i = 1, 9 do
		local a = i / 9 * 2 * math.pi + 0.3
		local r = 3 + (i % 3) * 0.35
		s:ball("Root", { 1.9 + (i % 2) * 0.7, 1.1 + (i % 3) * 0.4, 1.6 }, { math.sin(a) * r, 0.25, math.cos(a) * r * 0.72 }, if i % 3 == 0 then "rockTop" else "rock", { mat = "stone", rot = { i * 23, i * 40, 0 }, d = if i % 3 == 0 then 2 else 1 })
	end
	s:bone("Hips", "Root", { 0, 1, 0 })
	s:soft("Hips", { 4.4, 2.2, 3 }, { 0, 0.3, 0 }, "rockDeep", 0.6, { mat = "stone" })
	s:box("Hips", { 4.7, 0.55, 3.2 }, { 0, 1.2, 0 }, "iron", { mat = "metal", d = 2 })
	s:box("Hips", { 1.2, 0.9, 0.3 }, { 0, 1.2, -1.6 }, "gold", { mat = "metal", d = 2 })

	-- the heart, and the four slabs that hide it
	s:bone("Chest", "Hips", { 0, 1.7, 0.1 })
	s:ball("Chest", { 2.5, 2.8, 2 }, { 0, 1.9, -0.1 }, "crack", { mat = "neon" })
	s:ball("Chest", { 1.5, 1.8, 1.7 }, { 0, 1.9, -0.45 }, "heart", { mat = "neon", d = 2 })
	s:ball("Chest", { 4.6, 4.4, 2.6 }, { 0, 2, 0.6 }, "rockDeep", { mat = "stone" })
	s:mirror(function(side, L)
		s:bone("SlabU" .. L, "Chest", { side * 1.25, 2.75, -0.7 })
		s:soft("SlabU" .. L, { 2.35, 2.05, 1.7 }, { side * 0.05, 0, 0 }, "slab", 0.5, { mat = "stone", rot = { -8, side * -10, side * 5 } })
		s:box("SlabU" .. L, { 1.5, 0.35, 0.3 }, { side * 0.1, 0.72, -0.82 }, "rockTop", { mat = "stone", rot = { -8, side * -10, side * 5 }, d = 2 })
		s:box("SlabU" .. L, { 0.13, 1.5, 0.12 }, { side * 0.15, -0.15, -0.95 }, "crack", { mat = "neon", rot = { -8, side * -10, side * 24 }, d = 2 })
		s:bone("SlabD" .. L, "Chest", { side * 1.1, 0.9, -0.6 })
		s:soft("SlabD" .. L, { 2.1, 1.7, 1.5 }, { 0, 0, 0 }, "rock", 0.45, { mat = "stone", rot = { 9, side * -8, side * -6 } })
		s:box("SlabD" .. L, { 0.12, 1.1, 0.12 }, { side * -0.2, 0.05, -0.82 }, "crack", { mat = "neon", rot = { 9, side * -8, side * -28 }, d = 3 })

		-- shoulders with moss, arms planted like pillars
		s:bone("Arm" .. L, "Chest", { side * 2.9, 3.1, 0 })
		s:ball("Arm" .. L, { 3, 2.7, 2.9 }, { side * 0.35, 0.1, 0 }, "slab", { mat = "stone" })
		s:ball("Arm" .. L, { 2.7, 1.2, 2.5 }, { side * 0.35, 0.95, 0.15 }, "moss", { d = 2 })
		s:ball("Arm" .. L, { 1.5, 0.7, 1.4 }, { side * 0.75, 1.25, -0.4 }, "mossTop", { d = 3 })
		s:ball("Arm" .. L, { 1.7, 2.3, 1.7 }, { side * 0.6, -1.5, -0.2 }, "rockDeep", { mat = "stone" })
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.7, -2.4, -0.4 })
		s:soft("Fore" .. L, { 2.1, 2.7, 2.1 }, { 0, -1, -0.1 }, "rock", 0.5, { mat = "stone" })
		s:box("Fore" .. L, { 2.3, 0.45, 2.3 }, { 0, -0.2, -0.1 }, "iron", { mat = "metal", d = 2 })
		s:box("Fore" .. L, { 2.2, 0.3, 2.2 }, { 0, -1.55, -0.1 }, "gold", { mat = "metal", d = 3 })
		for i = -1, 1 do
			s:ball("Fore" .. L, { 0.75, 0.95, 1.5 }, { i * 0.7, -2.45, -0.75 }, "rockTop", { mat = "stone", d = if i == 0 then 1 else 2 })
		end
	end)

	-- a helm that lost its crest long ago
	s:bone("Head", "Chest", { 0, 4.25, -0.35 })
	s:soft("Head", { 2.1, 1.9, 2 }, { 0, 0.75, 0 }, "slab", 0.45, { mat = "stone" })
	s:box("Head", { 2.3, 0.42, 2.2 }, { 0, 1.35, 0 }, "iron", { mat = "metal", rot = { -5, 0, 0 }, d = 2 })
	s:box("Head", { 1.75, 0.5, 0.35 }, { 0, 0.75, -0.92 }, "rockDeep", { mat = "stone" })
	s:mirror(function(side)
		s:box("Head", { 0.55, 0.22, 0.12 }, { side * 0.45, 0.76, -1.12 }, "eye", { mat = "neon", rot = { 0, 0, side * -10 } })
		s:cone("Head", 0.36, 1.35, { side * 0.95, 1.4, 0.1 }, "rockTop", { mat = "stone", rot = { 0, 0, side * -32 }, d = 2 })
	end)
	s:box("Head", { 0.5, 0.95, 0.5 }, { 0, 0.05, -1.0 }, "iron", { mat = "metal", rot = { 12, 0, 0 }, d = 2 })
	s:ball("Head", { 1.4, 0.5, 1.3 }, { 0.3, 1.72, 0.2 }, "moss", { d = 3 })
	s:socket("Hand", "Chest", { 0, 2, -1.6 })

	-- ───── animation ─────
	s:clip("idle", {
		length = 4, loop = true,
		waves = { { "Chest", "y", 0.08, 4 }, { "Chest", "rx", 1.2, 4, 0.2 }, { "Head", "rx", 2.4, 4, 0.5 }, { "Head", "ry", 5, 8 }, { "ArmL", "rz", 1.4, 4, 0.1 }, { "ArmR", "rz", -1.4, 4, 0.1 } },
	})
	s:clip("hit", {
		length = 0.7,
		keys = {
			Chest = { { 0, 0, 0, 0 }, { 0.06, 11, 3, 0, z = 0.35, e = "out" }, { 0.3, -3, 0, 0 }, { 0.7, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.08, 15, -6, 0, e = "out" }, { 0.32, -5, 2, 0 }, { 0.7, 0, 0, 0 } },
			SlabUL = { { 0, 0, 0, 0 }, { 0.05, 0, 0, 0, x = -0.22, z = -0.12, e = "out" }, { 0.35, 0, 0, 0 } }, SlabUR = { { 0, 0, 0, 0 }, { 0.05, 0, 0, 0, x = 0.22, z = -0.12, e = "out" }, { 0.35, 0, 0, 0 } },
		},
	})
	-- one stone after the other leaves, hangs in the light of the heart, and slams back
	local function leave(x: number, y: number, z: number, late: number, spin: number): { any }
		return {
			{ 0, 0, 0, 0 }, { 0.12, 0, 0, 0 }, { 0.42 + late, spin * 0.7, spin, spin * 0.5, x = x, y = y, z = z, e = "out" },
			{ 1.15 + late, spin * 0.9, spin * 1.25, spin * 0.6, x = x * 1.08, y = y * 1.1, z = z * 1.08 }, { 1.5 + late, 0, 0, 0, e = "in" }, { 2.3, 0, 0, 0 },
		}
	end
	s:clip("big", {
		length = 2.3,
		keys = {
			Chest = { { 0, 0, 0, 0 }, { 0.1, 16, 0, 0, e = "out" }, { 0.5, -6, 0, 0, y = 0.35 }, { 1.5, -4, 0, 0, y = 0.3 }, { 1.85, 5, 0, 0, y = -0.2, e = "in" }, { 2.3, 0, 0, 0 } },
			SlabUL = leave(-2.1, 1.5, -1.5, 0, -70), SlabUR = leave(2.1, 1.7, -1.4, 0.05, 80), SlabDL = leave(-2, -0.2, -1.9, 0.1, 60), SlabDR = leave(1.9, -0.1, -1.8, 0.14, -65),
			Head = leave(0, 2.2, -0.3, 0.08, 25),
			ArmL = { { 0, 0, 0, 0 }, { 0.4, 0, 0, -16, x = -0.7, y = 0.5, e = "out" }, { 1.45, 0, 0, -14, x = -0.6, y = 0.4 }, { 1.72, 0, 0, 0, e = "in" }, { 2.3, 0, 0, 0 } },
			ArmR = { { 0, 0, 0, 0 }, { 0.4, 0, 0, 16, x = 0.7, y = 0.5, e = "out" }, { 1.45, 0, 0, 14, x = 0.6, y = 0.4 }, { 1.76, 0, 0, 0, e = "in" }, { 2.3, 0, 0, 0 } },
		},
	})
	s:clip("appear", { length = 1.1, keys = { Hips = { { 0, 24, 0, 0, y = -9 }, { 0.6, 6, 0, 0, y = 0.4, e = "out" }, { 0.8, -3, 0, 0, y = -0.1 }, { 1.1, 0, 0, 0 } } } })

	-- the light of its heart, chips at every blow, a blast of dust and light when it opens
	s:aura(function(d, t, c)
		local heart: CFrame = c.bone("Chest") * CFrame.new(0, 1.9, -1.2)
		local small: number? = c.clip("hit")
		if small then
			d:sparks(heart, small, { n = 7, seed = 3, color = DUST, speed = 15, gravity = 46, size = 0.42, life = 0.6, kind = "box", mat = "smooth" })
		end
		local big: number? = c.clip("big")
		if big then
			local shine = Ease.at(big, 0.1, 0.4) * (1 - Ease.at(big, 1.45, 1.8))
			d:light(heart, HEART, 26, 2 * shine)
			d:ball(heart, 2.4 + 0.5 * math.sin(t * 22), HEART, 0.55 * shine)
			d:sparks(heart, big - 0.1, { n = 16, seed = 9, color = HEART, color2 = EMBER, speed = 24, gravity = 20, size = 0.34, long = 2.6, life = 0.9, drag = 1.5 })
			d:sparks(heart, big - 0.1, { n = 12, seed = 4, color = DUST, speed = 19, gravity = 44, size = 0.7, life = 1, kind = "box", mat = "smooth" })
			local x = Ease.at(big, 0.1, 0.65)
			if x > 0 and x < 1 then
				d:ring(CFrame.new(c.root.Position + Vector3.new(0, 0.2, 0)), 2 + 8 * Ease.outCubic(x), 0.7 * (1 - x), HEART, 0.9 * (1 - x))
			end
		else
			d:light(heart, EMBER, 9, 0.5 + 0.15 * math.sin(t * 2.6))
		end
	end)
end
