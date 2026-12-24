--!strict
-- Broken Quill: a pen of the Unwriter, driven into the ground. It still writes, and what it writes hits back.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Ease = Kit.Ease

local INK, VIOLET, PALE = Color3.fromHex("1B1530"), Color3.fromHex("8C5CFF"), Color3.fromHex("DCC8FF")

return function(s: Kit.Builder)
	s:palette({
		ink = "1B1530", inkTop = "332755", nib = "8A8FA4", nibTop = "C6CBDC", nibDeep = "4A4D60", gold = "D2A046", shaft = "E9DFCB", shaftDeep = "B9AB91",
		plume = "2B2147", plumeTop = "4B3A7E", plumeTip = "8C5CFF", rune = "B48CFF", stone = "4A4756",
	})
	-- split ground and a pool of ink
	s:cyl("Root", 5.6, 0.16, { 0, 0.1, 0 }, "ink", { mat = "metal" })
	s:cyl("Root", 4.4, 0.1, { 0.4, 0.2, -0.2 }, "inkTop", { mat = "metal", d = 2 })
	for i = 1, 8 do
		local a = i / 8 * 2 * math.pi + 0.2
		s:cone("Root", 0.55 + (i % 3) * 0.16, 1.5 + (i % 4) * 0.5, { math.sin(a) * 2.5, 0, math.cos(a) * 2 }, "stone", { mat = "stone", rot = { math.cos(a) * 34, 0, math.sin(a) * -34 }, d = if i % 2 == 0 then 1 else 2 })
	end
	s:bone("Pen", "Root", { 0, 0.2, 0 }, { 9, 0, -11 })
	-- the nib
	s:cone("Pen", 1.05, 3.6, { 0, 3.7, 0 }, "nib", { rot = { 180, 0, 0 }, mat = "metal" })
	s:box("Pen", { 0.14, 2.3, 0.2 }, { 0, 2.6, -0.62 }, "ink", { rot = { -14, 0, 0 }, d = 2 })
	s:ball("Pen", { 0.46, 0.46, 0.3 }, { 0, 3.5, -0.92 }, "ink", { d = 2 })
	s:stack("Pen", { { 2.2, 0.5 }, { 1.9, 0.5 }, { 2.1, 0.35 } }, { 0, 3.6, 0 }, "gold", { mat = "metal" })
	-- the shaft bends as it climbs, and has snapped near the top
	s:bone("Plume", "Pen", { 0, 5, 0 })
	s:curve("Plume", { { 0, -0.2, 0, 1.05 }, { 0.1, 2.4, 0.1, 0.92 }, { 0.5, 5, 0.3, 0.74 }, { 1.2, 7.4, 0.6, 0.5 } }, 8, { "shaft", "shaft", "shaftDeep" }, { long = 3.4 })
	s:bone("Tip", "Plume", { 1.2, 7.4, 0.6 }, { 0, 0, -46 })
	s:curve("Tip", { { 0, 0, 0, 0.44 }, { 0.2, 1.2, 0, 0.32 }, { 0.6, 2.2, 0, 0.18 } }, 4, "shaftDeep", { long = 3.4 })
	-- barbs: long dark petals that grow from the shaft on both sides
	s:mirror(function(side)
		for i = 1, 7 do
			local y = 0.9 + i * 0.92
			local wide = 2.4 - math.abs(i - 3) * 0.24
			local x = 0.06 * i * i * 0.4
			s:ball("Plume", { wide, 0.42, 1.25 }, { x + side * wide * 0.44, y + 0.62, 0.12 }, if i % 2 == 0 then "plumeTop" else "plume", { rot = { 0, 0, side * 38 }, d = if i % 2 == 0 then 2 else 1 })
			s:ball("Plume", { wide * 0.34, 0.24, 0.7 }, { x + side * wide * 0.82, y + 1.0, 0.06 }, "plumeTip", { rot = { 0, 0, side * 40 }, mat = "neon", d = if i % 2 == 0 then 3 else 2 })
		end
		s:ball("Tip", { 1.5, 0.34, 0.9 }, { side * 0.62, 0.9, 0 }, "plume", { rot = { 0, 0, side * 40 } })
	end)
	s:sway({ "Tip" }, { stiff = 60, damp = 5, lift = 40, wind = 7 })
	-- letters that circle it
	s:bone("Words", "Root", { 0, 4.6, 0 })
	for i = 1, 9 do
		local a = i / 9 * 2 * math.pi
		s:box("Words", { 0.5, 0.62 - (i % 3) * 0.14, 0.08 }, { math.sin(a) * 3.1, (i % 3) * 0.55, math.cos(a) * 2.8 }, "rune", { mat = "neon", rot = { 0, math.deg(a), (i % 4) * 45 }, d = if i % 3 == 0 then 1 else 2 })
	end
	s:socket("Hand", "Pen", { 0, 4.5, -1.1 })

	-- ───── animation ─────
	s:clip("idle", { length = 9, loop = true, keys = { Words = { { 0, 0, 0, 0 }, { 9, 0, 360, 0, e = "lin" } } }, waves = { { "Pen", "rz", 1, 4.5 }, { "Plume", "rx", 1.6, 3 }, { "Words", "y", 0.25, 3 } } })
	s:clip("hit", {
		length = 0.8,
		keys = {
			Pen = { { 0, 0, 0, 0 }, { 0.06, 8, 0, 2, e = "out" }, { 0.26, -4, 0, -1 }, { 0.5, 2, 0, 0 }, { 0.8, 0, 0, 0 } },
			Plume = { { 0, 0, 0, 0 }, { 0.12, 10, 0, 3, e = "out" }, { 0.36, -7, 0, -2 }, { 0.8, 0, 0, 0 } },
		},
	})
	s:clip("big", {
		length = 2,
		keys = {
			Pen = { { 0, 0, 0, 0 }, { 0.08, 20, 0, 6, e = "out" }, { 0.4, -8, 0, -3 }, { 0.55, -6, 0, 0, y = 1.6 }, { 0.8, 0, 0, 0, y = 0, e = "in" }, { 1.1, 3, 0, 0 }, { 2, 0, 0, 0 } },
			Plume = { { 0, 0, 0, 0 }, { 0.16, 20, 0, 8, e = "out" }, { 0.5, -12, 0, -4 }, { 0.9, 8, 0, 0 }, { 2, 0, 0, 0 } },
			Words = { { 0, 0, 0, 0 }, { 0.3, 0, 120, 0, y = 1.4, e = "out" }, { 2, 0, 360, 0 } },
		},
	})
	s:clip("appear", { length = 0.9, keys = { Pen = { { 0, 0, 0, 0, y = 20 }, { 0.42, 0, 0, 0, y = -0.3, e = "in" }, { 0.55, 6, 0, 0 }, { 0.9, 0, 0, 0 } } }, cues = { { 0.42, "land", 7 } } })

	s:aura(function(d, t, c)
		local foot: Vector3 = c.root.Position + Vector3.new(0, 0.3, 0)
		d:light(foot + Vector3.new(0, 3, 0), VIOLET, 12, 0.6 + 0.2 * math.sin(t * 2))
		d:motes(c.root * CFrame.new(0, 0.3, 0), t, { n = 7, radius = 2.6, height = 7, color = VIOLET, size = 0.17, period = 3 })
		for name, size in { hit = 1, big = 1.9 } :: { [string]: number } do
			local since: number? = c.clip(name)
			if since then
				local at: CFrame = c.socket("Hand")
				d:sparks(at, since, { n = math.floor(9 * size), seed = 5, color = INK, speed = 17 * size, gravity = 36, size = 0.36 * size, long = 2.2, life = 0.7 * size, mat = "smooth" })
				d:sparks(at, since, { n = math.floor(5 * size), seed = 8, color = PALE, color2 = VIOLET, speed = 14 * size, gravity = 8, drag = 2, size = 0.22 * size, life = 0.7 * size })
				if size > 1 then
					local x = Ease.at(since, 0.06, 0.8)
					d:glyph(CFrame.new(foot), 5.5 * Ease.outCubic(x), VIOLET, 0.9 * (1 - Ease.at(since, 0.9, 1.6)), t, x, 5)
				end
			end
		end
	end)
end
