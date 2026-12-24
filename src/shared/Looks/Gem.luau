--!strict
-- The hearts of the grinding place: a great cut stone that floats between claws over its dais. A beast's blow makes it ring
-- and shed splinters of light. One builder for all four; the files in Targets give each its colours, size and rings.
local Kit = require(script.Parent.Parent.Kit)
local Ease = Kit.Ease

export type Heart = {
	light: string, main: string, deep: string, -- three shades of the stone
	metal: string, metalTop: string, -- claws, rings and rim
	glow: string, -- splinters and light
	mat: string?, -- of the stone, metal without it
	size: number, -- 1 is about ten studs high
	rings: number, crown: boolean?, -- rings that turn around it, and blades that stand around the dais
}

local SIDES = 6
local MIDDLE = 6.3 -- how high the stone floats

local function facets(s: Kit.Builder, z: number, mat: string)
	local wide, up, down, band = 2.05 * z, 2.5 * z, 3.1 * z, 0.4 * z
	local shades = { "light", "main", "deep" }
	local function corner(i: number, y: number): { number }
		local a = i / SIDES * 2 * math.pi
		return { math.sin(a) * wide, y, math.cos(a) * wide }
	end
	for i = 1, SIDES do
		-- neighbours never share a shade, so every edge of the stone can be seen
		s:tri("Heart", corner(i, band), corner(i + 1, band), { 0, band + up, 0 }, 0.16, shades[i % 2 + 1], { mat = mat })
		s:tri("Heart", corner(i, -band), corner(i + 1, -band), { 0, -band - down, 0 }, 0.16, shades[i % 2 + 2], { mat = mat })
		local a = (i + 0.5) / SIDES * 2 * math.pi
		local far = wide * math.cos(math.pi / SIDES)
		s:box("Heart", { wide * 1.02, band * 2.1, 0.2 }, { math.sin(a) * far, 0, math.cos(a) * far }, shades[(i + 1) % 2 + 1], { mat = mat, rot = { 0, math.deg(a), 0 } })
	end
	s:ball("Heart", { wide * 1.3, up * 1.3, wide * 1.3 }, { 0, 0, 0 }, "main", { mat = mat }) -- fills it, so no light shines through the edges
end

return function(s: Kit.Builder, o: Heart)
	local z = o.size
	local glow, light = Color3.fromHex(o.glow), Color3.fromHex(o.light)
	s:palette({
		light = o.light, main = o.main, deep = o.deep, metal = o.metal, metalTop = o.metalTop, glow = o.glow, stone = "4A4854", stoneTop = "6C6976", stoneDeep = "33313C",
	})
	s:cyl("Root", 7 * z, 0.7, { 0, 0.35, 0 }, "stoneDeep", { mat = "stone" })
	s:cyl("Root", 6.2 * z, 0.5, { 0, 0.95, 0 }, "metal", { mat = "metal" })
	s:cyl("Root", 5.5 * z, 0.5, { 0, 1.1, 0 }, "stone", { mat = "stone" })
	s:cyl("Root", 2.6 * z, 0.3, { 0, 1.4, 0 }, "metalTop", { mat = "metal", d = 2 })
	-- four claws reach for the stone and never touch it
	for i = 1, 4 do
		local a = math.rad(i * 90 + 45)
		local x, y = math.sin(a), math.cos(a)
		s:tube("Root", { { x * 2.5 * z, 1.1, y * 2.5 * z }, { x * 3.15 * z, 2.6 * z, y * 3.15 * z }, { x * 2.5 * z, 4.3 * z, y * 2.5 * z } }, 0.62 * z, 0.3 * z, "metal", { mat = "metal" })
		s:box("Root", { 0.34 * z, 0.34 * z, 0.34 * z }, { x * 2.46 * z, 4.42 * z, y * 2.46 * z }, "glow", { mat = "neon", rot = { 45, math.deg(a), 45 } })
		s:soft("Root", { 1.1 * z, 0.8, 1.1 * z }, { x * 2.6 * z, 1.4, y * 2.6 * z }, "metalTop", 0.2, { mat = "metal", rot = { 0, math.deg(a), 0 }, d = 2 })
	end
	if o.crown then
		for i = 1, 8 do
			local a = i / 8 * 2 * math.pi
			s:box("Root", { 0.5 * z, (if i % 2 == 0 then 2.3 else 1.5) * z, 0.16 }, { math.sin(a) * 3.3 * z, 1.6 * z, math.cos(a) * 3.3 * z }, if i % 2 == 0 then "metalTop" else "metal", { mat = "metal", rot = { 14, math.deg(a), 0 } })
		end
	end
	s:bone("Float", "Root", { 0, MIDDLE * z, 0 })
	s:bone("Heart", "Float", { 0, 0, 0 })
	facets(s, z, o.mat or "metal")
	-- rings of short bars, each with its own tilt
	for r = 1, o.rings do
		local name = "Ring" .. r
		local radius, n = (2.75 + r * 0.5) * z, 16
		s:bone(name .. "Tilt", "Float", { 0, 0, 0 }, { if r == 1 then 16 else -52, 0, if r == 1 then 9 else 24 })
		s:bone(name, name .. "Tilt", { 0, 0, 0 })
		local long = 2 * radius * math.tan(math.pi / n) * 1.04
		for i = 1, n do
			local a = i / n * 2 * math.pi
			s:box(name, { long, 0.3 * z, 0.2 * z }, { math.sin(a) * radius, 0, math.cos(a) * radius }, if i % 4 == 0 then "metalTop" else "metal", { rot = { 0, math.deg(a), 0 }, mat = "metal", d = if r == 1 then 1 else 2 })
		end
	end
	-- splinters that circle it
	s:bone("Orbit", "Float", { 0, 0, 0 })
	for i = 1, 5 do
		local a, far = i / 5 * 2 * math.pi, (2.9 + (i % 2) * 0.5) * z
		s:box("Orbit", { 0.42 * z, 0.42 * z, 0.42 * z }, { math.sin(a) * far, ((i * 7) % 5 - 2) * 0.7 * z, math.cos(a) * far }, if i % 2 == 0 then "light" else "main", { mat = o.mat or "metal", rot = { 45, i * 40, 35 }, d = 2 })
	end
	s:socket("Hand", "Heart")

	-- ───── animation ─────
	-- a clip may only move what is there: hearts have no ring, one or two
	local function keys(all: { [string]: any }): { [string]: any }
		for r = o.rings + 1, 2 do
			all["Ring" .. r], all["Ring" .. r .. "Tilt"] = nil, nil
		end
		return all
	end
	local spin = { { 0, 0, 0, 0 }, { 14, 0, 360, 0, e = "lin" } }
	s:clip("idle", {
		length = 14, loop = true,
		keys = keys({ Heart = spin, Orbit = { { 0, 0, 0, 0 }, { 14, 0, -720, 0, e = "lin" } }, Ring1 = spin, Ring2 = { { 0, 0, 0, 0 }, { 14, 0, -360, 0, e = "lin" } } }),
		waves = { { "Float", "y", 0.28 * z, 3.5 } },
	})
	local rock = { { 0, 0, 0, 0 }, { 0.07, 9, 0, -6, z = 0.5, e = "out" }, { 0.26, -5, 0, 4, z = -0.2 }, { 0.6, 0, 0, 0 } }
	s:clip("hit", { length = 0.6, fade = 0, keys = keys({ Float = rock, Ring1Tilt = { { 0, 0, 0, 0 }, { 0.1, 10, 0, 8, e = "out" }, { 0.6, 0, 0, 0 } } }) })
	s:clip("big", {
		length = 1.5, fade = 0,
		keys = keys({
			Float = { { 0, 0, 0, 0 }, { 0.1, 20, 0, -12, y = 0.9 * z, z = 1.1, e = "out" }, { 0.5, -9, 0, 7, y = 1.3 * z }, { 1.1, 3, 0, 0, y = 0.3 }, { 1.5, 0, 0, 0 } },
			Heart = { { 0, 0, 0, 0 }, { 1.5, 0, 720, 0, e = "out" } },
			Orbit = { { 0, 0, 0, 0 }, { 1.5, 0, 900, 0, e = "out" } },
			Ring1Tilt = { { 0, 0, 0, 0 }, { 0.12, 36, 0, 22, e = "out" }, { 0.8, -16, 160, -8 }, { 1.5, 0, 360, 0 } },
			Ring2Tilt = { { 0, 0, 0, 0 }, { 0.12, -40, 0, -20, e = "out" }, { 0.8, 18, -160, 10 }, { 1.5, 0, -360, 0 } },
		}),
	})
	s:clip("appear", { length = 1, keys = keys({ Float = { { 0, 0, 180, 0, y = -5 * z }, { 1, 0, 0, 0, e = "back" } }, Ring1Tilt = { { 0, 90, 0, 0 }, { 1, 0, 0, 0, e = "back" } } }) })

	s:aura(function(d, t, c)
		local middle: Vector3 = c.bone("Float").Position
		d:motes(c.root * CFrame.new(0, 1.6, 0), t, { n = 6 + 3 * o.rings, radius = 2.6 * z, height = 7 * z, color = glow, size = 0.16 * z, period = 3 })
		for name, size in { hit = 1, big = 1.7 } :: { [string]: number } do
			local since: number? = c.clip(name)
			if since then
				local much = size * z
				d:sparks(middle, since, { n = math.floor(9 * size), seed = 11, color = light, color2 = glow, speed = 18 * much, gravity = 20, drag = 1.5, size = 0.32 * much, long = 2.6, life = 0.7 * size })
				local x = Ease.at(since, 0, 0.42 * size)
				if x < 1 then
					d:ring(CFrame.new(middle), 1 + 5 * much * Ease.outCubic(x), 0.4 * (1 - x), glow, 1 - x)
				end
				d:light(middle, glow, 14 * much, 0.8 * (1 - Ease.at(since, 0, 0.4)))
			end
		end
	end)
end
