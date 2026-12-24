--!strict
-- Giant's Foot: somebody enormous stands here and has not noticed. Every sixth blow, it does.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Ease = Kit.Ease

local DUST, MIST, SHOCK = Color3.fromHex("B9AC98"), Color3.fromHex("C9D2E4"), Color3.fromHex("FFD98A")

return function(s: Kit.Builder)
	s:palette({
		steel = "5C6374", steelTop = "8C95A8", steelDeep = "3A3F4E", gold = "C99A3E", goldTop = "EBC46E", leather = "4A342B", cloth = "7A2B33", clothDeep = "541D26", mail = "2D303B",
	})
	-- the foot lies across, heel left, toes right
	s:bone("Foot", "Root", { -1.6, 0, 0 })
	s:soft("Foot", { 8.6, 0.8, 4.4 }, { 1.7, 0.42, 0 }, "leather", 0.35, { mat = "cloth" })
	s:ball("Foot", { 4.6, 3.6, 4.5 }, { -0.7, 1.9, 0 }, "steelDeep", { mat = "metal" }) -- heel
	-- four plates over the instep, each a little lower
	for i, plate in { { 0.7, 2.75, 3.5, 4.35, 20 }, { 2.05, 2.15, 3.1, 4.3, 27 }, { 3.35, 1.65, 2.7, 4.15, 31 }, { 4.6, 1.2, 2.2, 3.85, 34 } } do
		s:ball("Foot", { 2.7, plate[3], plate[4] }, { plate[1], plate[2] - 0.35, 0 }, if i % 2 == 0 then "steel" else "steelTop", { mat = "metal", rot = { 0, 0, -plate[5] } })
		s:ball("Foot", { 0.7, plate[3] * 0.98, plate[4] * 1.03 }, { plate[1] + 0.95, plate[2] - 0.72, 0 }, "gold", { rot = { 0, 0, -plate[5] }, mat = "metal", d = 2 })
	end
	s:ball("Foot", { 2.5, 1.7, 3.3 }, { 5.35, 0.85, 0 }, "steelTop", { mat = "metal" }) -- toe cap
	s:cone("Foot", 0.6, 1.9, { 6, 0.95, 0 }, "gold", { rot = { 0, 0, -78 }, mat = "metal" })
	for i = -1, 1 do
		s:ball("Foot", { 0.42, 0.42, 0.42 }, { 4.85, 1.75, i * 0.95 }, "goldTop", { mat = "metal", d = 3 })
	end
	-- ankle in chain mail, then the leg goes up until it is lost in the mist
	s:cyl("Foot", 4, 1.4, { -0.8, 3.5, 0 }, "mail", { mat = "metal" })
	s:cyl("Foot", 4.3, 0.36, { -0.8, 4.2, 0 }, "gold", { mat = "metal" })
	s:stack("Foot", { { 4.5, 1.1 }, { 4.7, 1.3 }, { 5, 1.5 }, { 5.2, 1.6 }, { 5, 1.7 }, { 4.7, 1.6 } }, { -0.8, 4.3, 0 }, "steel", { mat = "metal" })
	s:soft("Foot", { 1.5, 7.4, 1.2 }, { -0.8, 8.4, -2.35 }, "steelTop", 0.4, { mat = "metal" })
	s:box("Foot", { 0.42, 6.4, 0.3 }, { -0.8, 8.4, -3 }, "gold", { mat = "metal", d = 2 })
	for i, y in { 5.8, 8.6, 11.4 } do
		s:cyl("Foot", 5.36, 0.42, { -0.8, y, 0 }, "leather", { mat = "cloth", d = if i == 2 then 1 else 2 })
		s:box("Foot", { 0.9, 0.8, 0.3 }, { 1.0, y, -2.35 }, "goldTop", { mat = "metal", rot = { 0, -40, 0 }, d = 2 })
	end
	-- a torn war skirt hangs down from far above
	for i = 1, 5 do
		local x = -4.1 + i * 1.12
		local strip = s:chain("Cloth" .. i, "Foot", 2, { x, 13.2, -2.5 + math.abs(i - 3) * 0.45 }, { 0, -1.6, 0 })
		s:box(strip[1], { 1.02, 1.8, 0.16 }, { 0, -0.8, 0 }, if i % 2 == 0 then "clothDeep" else "cloth", { mat = "cloth", d = if i % 2 == 0 then 2 else 1 })
		s:box(strip[2], { 0.8, 1.5 + (i % 3) * 0.5, 0.14 }, { 0, -0.7, 0 }, if i % 2 == 0 then "clothDeep" else "cloth", { mat = "cloth", d = if i % 2 == 0 then 2 else 1 })
		s:sway(strip, { stiff = 50, damp = 6, lift = 40, wind = 6 })
	end
	s:socket("Hand", "Foot", { 1.6, 5, -2.4 })

	-- ───── animation ─────
	s:clip("idle", { length = 5, loop = true, waves = { { "Foot", "y", 0.05, 5 }, { "Foot", "rz", 0.35, 5 } } })
	s:clip("hit", { length = 0.7, keys = { Foot = { { 0, 0, 0, 0 }, { 0.06, 2.4, 1.6, 0, z = 0.28, e = "out" }, { 0.3, -1, -0.6, 0 }, { 0.7, 0, 0, 0 } } } })
	-- it lifts the foot, thinks about it, and puts it down
	s:clip("big", {
		length = 2.2,
		keys = { Foot = { { 0, 0, 0, 0 }, { 0.08, 3, 2, 0, z = 0.4, e = "out" }, { 0.55, 0, 0, -9, y = 4.6, e = "out" }, { 0.95, 0, 0, -12, y = 5.1 }, { 1.16, 0, 0, 0, y = 0, e = "in" }, { 1.24, 0, 0, 0, y = 0.35 }, { 1.4, 0, 0, 0 }, { 2.2, 0, 0, 0 } } },
		cues = { { 1.16, "sound", "hit.land.big" } },
	})
	s:clip("appear", { length = 0.9, keys = { Foot = { { 0, 0, 0, 0, y = 18 }, { 0.5, 0, 0, 0, y = 0, e = "in" }, { 0.6, 0, 0, 0, y = 0.4 }, { 0.75, 0, 0, 0 } } }, cues = { { 0.5, "sound", "hit.land.big" } } })

	s:aura(function(d, t, c)
		-- mist around the knee: slow clouds that never leave
		for i = 1, 7 do
			local a = i / 7 * 2 * math.pi + t * 0.14
			local at = c.root * CFrame.new(-2.4 + math.cos(a) * 2.7, 14 + math.sin(t * 0.7 + i) * 0.35, math.sin(a) * 2.3)
			d:ball(at, Vector3.new(4, 2 + (i % 3) * 0.4, 3.6), MIST, 0.5, "smooth")
		end
		local small: number? = c.clip("hit")
		if small then
			d:sparks(c.socket("Hand"), small, { n = 8, seed = 3, color = SHOCK, speed = 17, gravity = 30, size = 0.24, long = 3, life = 0.5 })
		end
		local big: number? = c.clip("big")
		if big and big > 1.16 then
			local since = big - 1.16
			local floor = CFrame.new(c.root.Position + Vector3.new(0, 0.2, 0))
			for i = 0, 1 do
				local x = Ease.at(since, i * 0.12, i * 0.12 + 0.7)
				if x > 0 and x < 1 then
					d:ring(floor, 4 + 9 * Ease.outCubic(x), 0.9 * (1 - x) + 0.05, if i == 0 then SHOCK else DUST, 1 - x)
				end
			end
			d:sparks(floor, since, { n = 16, seed = 8, color = DUST, speed = 19, gravity = 34, size = 0.8, life = 0.9, kind = "box", mat = "smooth", from = 4 })
		end
	end)
end
