--!strict
-- Falling Stars: an old star clock. With every beat a star drops through its rings, and the beast has to catch it.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Ease = Kit.Ease

local STAR, TAIL, COLD = Color3.fromHex("FFF3C4"), Color3.fromHex("FFC861"), Color3.fromHex("9CC4FF")
local DROP = 0.45 -- seconds a star falls before it is struck, the same as `lead` in Controllers/Yard
local HIGH = 24

return function(s: Kit.Builder)
	s:palette({
		stone = "4E5266", stoneTop = "6E748C", stoneDeep = "333648", brass = "B98A3C", brassTop = "E6BE6C", brassDeep = "7C5A26", night = "232A4A", star = "FFF3C4", cold = "9CC4FF",
	})
	s:cyl("Root", 5, 0.6, { 0, 0.3, 0 }, "stoneDeep", { mat = "stone" })
	s:cyl("Root", 4.2, 0.5, { 0, 0.85, 0 }, "stone", { mat = "stone" })
	s:cyl("Root", 3.7, 0.12, { 0, 1.15, 0 }, "night", { d = 2 })
	for i = 1, 8 do
		local a = i / 8 * 2 * math.pi
		s:box("Root", { 0.18, 0.14, 0.5 }, { math.sin(a) * 1.55, 1.2, math.cos(a) * 1.55 }, "cold", { mat = "neon", rot = { 0, math.deg(a), 0 }, d = 2 })
	end
	-- three claws hold the rings
	for i = 1, 3 do
		local a = math.rad(i * 120 + 60)
		local x, z = math.sin(a), math.cos(a)
		s:curve("Root", { { x * 1.9, 0.9, z * 1.9, 0.8 }, { x * 2.9, 2.2, z * 2.4, 0.66 }, { x * 3.2, 4, z * 2.6, 0.5 }, { x * 2.75, 5.5, z * 2.2, 0.32 } }, 6, "stoneTop", { long = 3.4 })
		s:cone("Root", 0.3, 0.9, { x * 2.72, 5.4, z * 2.18 }, "brassTop", { mat = "metal", rot = { 0, 0, x * 20 }, d = 2 })
	end
	-- rings made of short bars, each turning its own way
	local function ring(name: string, radius: number, n: number, color: string, tilt: { number })
		s:bone(name .. "Tilt", "Root", { 0, 5.4, 0 }, tilt)
		s:bone(name, name .. "Tilt", { 0, 0, 0 })
		local long = 2 * radius * math.tan(math.pi / n) * 1.04
		for i = 1, n do
			local a = i / n * 2 * math.pi
			s:box(name, { long, 0.34, 0.24 }, { math.sin(a) * radius, 0, math.cos(a) * radius }, color, { rot = { 0, math.deg(a), 0 }, mat = "metal" })
			if i % 3 == 0 then
				s:ball(name, { 0.5, 0.5, 0.5 }, { math.sin(a) * radius, 0, math.cos(a) * radius }, "brassTop", { mat = "metal", d = 2 })
			end
		end
	end
	ring("Wide", 3, 16, "brass", { 18, 0, 8 })
	ring("Near", 2.35, 14, "brassTop", { -62, 24, 0 })
	-- the star. Far above and unseen, until it is called
	s:bone("Star", "Root", { 0, 5.4, 0 })
	s:ball("Star", { 1.5, 1.5, 1.5 }, { 0, 0, 0 }, "star", { mat = "neon" })
	for i = 0, 2 do
		s:box("Star", { 0.34, 2.9, 0.34 }, { 0, 0, 0 }, "star", { mat = "neon", rot = { 0, 0, i * 60 }, d = if i == 0 then 1 else 2 })
	end
	s:socket("Hand", "Star")

	-- ───── animation ─────
	local hidden = { 0, 0, 0, 0, y = -40 }
	local turn = { { 0, 0, 0, 0 }, { 12, 0, 360, 0, e = "lin" } }
	s:clip("idle", { length = 12, loop = true, keys = { Wide = turn, Near = { { 0, 0, 0, 0 }, { 12, 0, -720, 0, e = "lin" } }, Star = { hidden } } })
	-- "call" is played when the beast starts its attack, "hit" and "big" when it lands
	s:clip("call", { length = DROP + 0.05, fade = 0, keys = { Star = { { 0, 0, 0, 0, x = 3, y = HIGH, z = 5 }, { DROP, 0, 0, 220, y = 0, e = "in" } } } })
	local bounce = { { 0, 0, 0, 0 }, { 0.08, 0, 0, 0, y = -0.45, e = "out" }, { 0.3, 0, 0, 0, y = 0.2 }, { 0.6, 0, 0, 0 } }
	s:clip("hit", { length = 0.6, fade = 0, keys = { Star = { hidden }, WideTilt = bounce, NearTilt = bounce } })
	s:clip("big", {
		length = 1.6, fade = 0,
		keys = {
			Star = { hidden },
			WideTilt = { { 0, 0, 0, 0 }, { 0.12, 30, 0, 26, y = 0.5, e = "out" }, { 0.8, -14, 200, -10, y = 0.3 }, { 1.6, 0, 360, 0 } },
			NearTilt = { { 0, 0, 0, 0 }, { 0.12, -40, 0, -20, y = 0.5, e = "out" }, { 0.8, 20, -200, 12, y = 0.3 }, { 1.6, 0, -360, 0 } },
		},
	})
	s:clip("appear", { length = 0.9, keys = { WideTilt = { { 0, 90, 0, 0, y = -3 }, { 0.9, 0, 0, 0, e = "back" } }, NearTilt = { { 0, 0, 90, 0, y = -3 }, { 0.9, 0, 0, 0, e = "back" } } } })

	s:aura(function(d, t, c)
		local middle: Vector3 = (c.root * CFrame.new(0, 5.4, 0)).Position
		d:motes(c.root * CFrame.new(0, 1.2, 0), t, { n = 6, radius = 2.4, height = 6, color = COLD, size = 0.15, period = 3.4 })
		local call: number? = c.clip("call")
		if call and call < DROP then
			local star: Vector3 = c.bone("Star").Position
			local from: Vector3 = (c.root * CFrame.new(3, 5.4 + HIGH, 5)).Position
			d:beam(star, star:Lerp(from, 0.42 * Ease.at(call, 0, 0.2)), 0.85, TAIL, 0.75)
			d:beam(star, star:Lerp(from, 0.2), 1.3, STAR, 0.5)
			d:light(star, TAIL, 20, 1.5)
			d:ring(CFrame.new(c.root.Position + Vector3.new(0, 1.35, 0)), 3.4 * (1 - call / DROP) + 0.5, 0.16, COLD, 0.8)
		end
		for name, size in { hit = 1, big = 1.6 } :: { [string]: number } do
			local since: number? = c.clip(name)
			if since then
				d:sparks(middle, since, { n = math.floor(9 * size), seed = 7, color = STAR, color2 = TAIL, speed = 18 * size, gravity = 16, drag = 1.6, size = 0.3 * size, long = 2.8, life = 0.7 * size })
				local x = Ease.at(since, 0, 0.42 * size)
				if x < 1 then
					d:ring(CFrame.new(middle), 1 + 5.5 * size * Ease.outCubic(x), 0.45 * (1 - x), if size > 1 then TAIL else COLD, 1 - x)
					d:ball(middle, 1.7 * size * Ease.pop(x, 0.15), STAR, 0.55 * (1 - x) ^ 2)
				end
				d:light(middle, TAIL, 14 * size, 0.9 * (1 - Ease.at(since, 0, 0.4)))
			end
		end
	end)
end
