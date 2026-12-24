--!strict
-- Watch Bell: a tower bell in an iron and timber frame. Every blow makes it swing, every eighth makes it ring.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Ease = Kit.Ease

local GOLD, PALE = Color3.fromHex("E2B04A"), Color3.fromHex("FFE3A0")

return function(s: Kit.Builder)
	s:palette({
		timber = "3E2C25", timberTop = "5E4334", iron = "34323E", ironTop = "56535F", stone = "6B6874", stoneTop = "8A8793",
		bronze = "9A6A2E", bronzeTop = "D29A4C", bronzeDeep = "5C3A1C", gold = "E2B04A", rune = "FFE3A0", rope = "B79B6C", slate = "3F4656", slateTop = "5A6478",
	})
	-- feet and frame
	s:mirror(function(side)
		s:soft("Root", { 2, 1.1, 3.6 }, { side * 3.5, 0.55, 0 }, "stone", 0.3, { mat = "stone" })
		s:box("Root", { 1.7, 0.2, 3.2 }, { side * 3.5, 1.15, 0 }, "stoneTop", { mat = "stone", d = 2 })
		for _, z in { -1, 1 } do
			s:tube("Root", { { side * 3.7, 0.9, z * 1.25 }, { side * 3.05, 9.6, z * 0.35 } }, 0.8, 0.66, "timber", { mat = "wood" })
			s:cyl("Root", 1.02, 0.4, { side * 3.6, 2.2, z * 1.1 }, "iron", { mat = "metal", rot = { z * 6, 0, side * 4 }, d = 2 })
			s:cyl("Root", 0.98, 0.4, { side * 3.2, 7.6, z * 0.52 }, "iron", { mat = "metal", rot = { z * 6, 0, side * 4 }, d = 2 })
		end
		s:box("Root", { 0.42, 0.5, 2.1 }, { side * 3.42, 4.6, 0 }, "timberTop", { mat = "wood", d = 2 })
		s:tube("Root", { { side * 3.15, 7.2, 0 }, { side * 1.7, 9.4, 0 } }, 0.46, 0.4, "timberTop", { mat = "wood" })
		s:soft("Root", { 0.9, 1.3, 1.6 }, { side * 4.35, 9.95, 0 }, "iron", 0.25, { mat = "metal" })
	end)
	s:soft("Root", { 8.2, 1.05, 1.15 }, { 0, 9.95, 0 }, "timber", 0.2, { mat = "wood" })
	s:box("Root", { 7.6, 0.16, 0.9 }, { 0, 10.52, 0 }, "timberTop", { mat = "wood", d = 3 })
	for i = -1, 1 do
		s:box("Root", { 0.34, 1.2, 1.3 }, { i * 2.1, 9.95, 0 }, "ironTop", { mat = "metal", d = 2 })
	end
	-- a small steep roof, so it reads as a tower from afar
	s:mirror(function(side)
		s:box("Root", { 9.4, 0.34, 2.7 }, { 0, 11.55, side * 0.98 }, "slate", { mat = "stone", rot = { side * 48, 0, 0 } })
		s:box("Root", { 9.5, 0.2, 0.5 }, { 0, 10.72, side * 1.9 }, "slateTop", { mat = "stone", rot = { side * 48, 0, 0 }, d = 2 })
	end)
	s:cyl("Root", 0.42, 9.8, { 0, 12.48, 0 }, "gold", { rot = { 0, 0, 90 }, mat = "metal", d = 2 })
	s:cone("Root", 0.32, 1.7, { 0, 12.4, 0 }, "gold", { mat = "metal" })

	-- the bell itself hangs on one bone and swings around its own crown
	s:bone("Bell", "Root", { 0, 9.4, 0 })
	s:cyl("Bell", 0.7, 0.9, { 0, -0.35, 0 }, "iron", { mat = "metal" })
	s:stack("Bell", {
		{ 5.3, 0.34 }, { 4.85, 0.42 }, { 4.35, 0.55 }, { 3.95, 0.7 }, { 3.65, 0.8 }, { 3.35, 0.7 }, { 2.85, 0.45 }, { 2.05, 0.32 }, { 1.1, 0.3 },
	}, { 0, -5.35, 0 }, "bronze", { mat = "metal" })
	s:cyl("Bell", 5.44, 0.18, { 0, -5.22, 0 }, "bronzeTop", { mat = "metal", d = 2 })
	s:cyl("Bell", 4.12, 0.14, { 0, -4.0, 0 }, "bronzeTop", { mat = "metal", d = 2 })
	s:cyl("Bell", 3.5, 0.14, { 0, -2.02, 0 }, "bronzeTop", { mat = "metal", d = 2 })
	s:cyl("Bell", 4.4, 0.1, { 0, -5.38, 0 }, "bronzeDeep")
	for i = 1, 10 do
		local a = i / 10 * 2 * math.pi
		s:box("Bell", { 0.42, 0.5, 0.12 }, { math.sin(a) * 1.94, -3.0, math.cos(a) * 1.94 }, "rune", { mat = "neon", rot = { 0, math.deg(a), if i % 2 == 0 then 45 else 0 }, d = if i % 5 == 0 then 1 else 2 })
	end
	s:bone("Clapper", "Bell", { 0, -2.2, 0 })
	s:cyl("Clapper", 0.24, 3.3, { 0, -1.65, 0 }, "iron", { mat = "metal", d = 2 })
	s:ball("Clapper", { 0.95, 1.05, 0.95 }, { 0, -3.4, 0 }, "ironTop", { mat = "metal" })
	s:socket("Hand", "Bell", { 0, -3.2, -2 })

	-- ───── animation ─────
	s:clip("idle", { length = 4, loop = true, waves = { { "Bell", "rx", 1.4, 4 }, { "Clapper", "rx", 2.6, 4, 0.3 } } })
	s:clip("hit", {
		length = 1.1,
		keys = {
			Bell = { { 0, 0, 0, 0 }, { 0.07, 13, 0, 0, e = "out" }, { 0.34, -7, 0, 1.5 }, { 0.6, 4, 0, -1 }, { 0.86, -2, 0, 0 }, { 1.1, 0, 0, 0 } },
			Clapper = { { 0, 0, 0, 0 }, { 0.14, -16, 0, 0, e = "out" }, { 0.42, 12, 0, 0 }, { 0.7, -6, 0, 0 }, { 1.1, 0, 0, 0 } },
		},
	})
	s:clip("big", {
		length = 2.4,
		keys = {
			Bell = { { 0, 0, 0, 0 }, { 0.1, 34, 0, 0, e = "out" }, { 0.55, -27, 0, 2 }, { 1.0, 19, 0, -2 }, { 1.45, -12, 0, 1 }, { 1.9, 6, 0, 0 }, { 2.4, 0, 0, 0 } },
			Clapper = { { 0, 0, 0, 0 }, { 0.22, -30, 0, 0, e = "out" }, { 0.66, 30, 0, 0 }, { 1.12, -20, 0, 0 }, { 1.6, 12, 0, 0 }, { 2.4, 0, 0, 0 } },
		},
	})
	s:clip("appear", { length = 0.9, keys = { Bell = { { 0, 0, 0, 0, y = 12 }, { 0.4, 0, 0, 0, y = 0, e = "in" }, { 0.5, 6, 0, 0, y = 0.5 }, { 0.62, -4, 0, 0, y = 0 }, { 0.9, 0, 0, 0 } } } })

	-- rings of sound: one thin one for a blow, four wide ones when it rings out
	s:aura(function(d, t, c)
		local mouth: CFrame = c.bone("Bell") * CFrame.new(0, -4.6, 0)
		local small: number? = c.clip("hit")
		if small and small < 0.5 then
			local x = Ease.outCubic(small / 0.5)
			d:ring(mouth, 2.7 + 2.6 * x, 0.16 * (1 - x) + 0.03, PALE, 0.8 * (1 - x))
		end
		local big: number? = c.clip("big")
		if big then
			for i = 0, 3 do
				local x = Ease.at(big, i * 0.16, i * 0.16 + 0.9)
				if x > 0 and x < 1 then
					local out = Ease.outCubic(x)
					d:ring(mouth * CFrame.new(0, -0.6 + i * 0.5, 0), 2.8 + (8 + i) * out, 0.5 * (1 - out) + 0.05, if i % 2 == 0 then GOLD else PALE, 1 - x)
				end
			end
			d:light(mouth, PALE, 26, 1.6 * (1 - Ease.at(big, 0, 1)))
		end
	end)
end
