--!strict
-- Puddle's attacks: Spout, Bubble Trap and The Whole Sea, and the three she uses as a wild beast.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local Ease, Draw, Water = Kit.Ease, Kit.Draw, Kit.Water
type D = Kit.Draw

local MAIN, LIGHT, DEEP, FOAM = Water.Main, Water.Light, Water.Deep, Water.Foam
local UP = Vector3.new(0, 1, 0)

-- caster frame: on the ground at the target, facing away from the caster
local function field(c: any): CFrame
	local from, to = c.root.Position, c.to
	local flat = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	if flat.Magnitude < 1 then
		return CFrame.new(to) * (c.root - c.root.Position)
	end
	return CFrame.lookAt(to, to + flat)
end

-- an enemy hanging in a bubble. t from the moment it is caught
local function trap(d: D, ground: Vector3, t: number, hold: number, height: number, width: number, seed: number, plain: boolean?)
	if t < 0 then
		return
	end
	if t < hold then
		local grow = Ease.back(Ease.at(t, 0, 0.28))
		local w = width * grow * (1 + 0.05 * math.sin(t * 9) * math.exp(-t * 1.5) + 0.02 * math.sin(t * 5))
		local at = ground + Vector3.new(0, width * 0.42 + Ease.lift(t, hold, height), 0)
		local a, b = 0.05 * math.sin(t * 7), 0.05 * math.sin(t * 7 + 2)
		d:ball(at, Vector3.new(w * (1 + a), w * (1 - a), w * (1 + b)), LIGHT, 0.8, "field")
		d:ball(at, w * 0.97, MAIN, 0.2, "smooth")
		-- glints that always face up and out
		for i = 0, 1 do
			local cf = CFrame.new(at) * CFrame.Angles(0, i * math.pi + 0.6, 0) * CFrame.Angles(math.rad(40), 0, 0) * CFrame.new(0, 0, -w * 0.485)
			d:ball(cf, Vector3.new(w * 0.2, w * 0.08, 0.05), FOAM, 0.95)
			d:ball(cf * CFrame.new(w * 0.16, -w * 0.03, 0), Vector3.new(w * 0.06, w * 0.05, 0.05), FOAM, 0.95)
		end
		-- two currents turning around it, and the wet ring it rose from
		for i = 0, 1 do
			local cf = CFrame.new(at) * CFrame.Angles(math.rad(24), t * (2.6 - i * 5.2), math.rad(18 - i * 40))
			d:ring(cf, w * 0.56, w * 0.05, if i == 0 then FOAM else LIGHT, 0.9 * grow, 130)
		end
		d:ring(CFrame.new(ground + UP * 0.12), width * 0.42 + 0.15 * math.sin(t * 6), 0.18, FOAM, 0.8)
		d:disc(CFrame.new(ground + UP * 0.1), width * 0.42, MAIN, 0.35)
		if not plain then
			Water.fizz(d, ground, t % 1.2, { n = 7, radius = width * 0.4, height = height + width * 0.6, size = 0.55, seed = seed + math.floor(t / 1.2) })
		end
		d:light(at, LIGHT, width * 2.4, 1)
	else
		-- it pops: a thin ring of shards, water falls, the enemy lands in a splash
		local p = t - hold
		local at = ground + Vector3.new(0, width * 0.42, 0)
		local x = Ease.outCubic(Ease.at(p, 0, 0.25))
		local fade = 1 - Ease.at(p, 0.05, 0.3)
		for i = 1, if d.low then 6 else 12 do
			local a = i / 12 * 2 * math.pi
			local dir = Vector3.new(math.cos(a), 0.6 * math.sin(i * 2.6), math.sin(a)).Unit
			d:beam(at + dir * width * (0.5 + 0.1 * x), at + dir * width * (0.56 + 0.34 * x), 0.16, FOAM, fade)
		end
		d:sparks(at, p, { n = 22, seed = seed, color = LIGHT, color2 = FOAM, speed = 9, gravity = 36, size = 0.32, long = 1.8, life = 0.7, mat = "smooth" })
		if not plain then
			Water.splash(d, ground, p, width * 0.24, seed)
		end
	end
end

local Puddle = {}

-- a turning jet, a splash, a few bubbles left behind
Puddle["puddle.basic"] = {
	length = function(c: any): number
		return c.hit + 1
	end,
	draw = function(d: D, t: number, c: any)
		local from, to = c.from.Position, c.target() + Vector3.new(0, 2.2, 0)
		if t < c.hit then
			local x = t / c.hit
			local mid = (from + to) / 2 + UP * (2 + (to - from).Magnitude * 0.05)
			local function at(u: number): Vector3
				return from:Lerp(mid, u):Lerp(mid:Lerp(to, u), u)
			end
			local p, before = at(x), at(math.max(0, x - 0.04))
			local dir = if x < 0.02 then to - from else p - before
			Water.drill(d, p, dir, t, 1.5 * math.min(1, 0.5 + x * 4), math.min((p - from).Magnitude, 7))
			d:sparks(from, t, { n = 9, seed = c.seed, color = LIGHT, color2 = FOAM, speed = 16, up = to - from, spread = 0.12, gravity = 26, size = 0.3, life = 0.35, long = 1.6, mat = "smooth" })
			d:ring(Draw.along(from, to - from), 0.5 + 5 * Ease.outQuad(Ease.at(t, 0, 0.22)), 0.2, FOAM, 1 - Ease.at(t, 0.02, 0.22))
			d:light(p, LIGHT, 11, 1.1)
		else
			local h = t - c.hit
			Water.splash(d, c.target(), h, 1.8, c.seed)
			Water.fizz(d, c.target(), h, { n = 6, radius = 1.6, height = 4, size = 0.6, life = 0.9, seed = c.seed })
			d:light(c.target() + UP * 2, LIGHT, 12, 1.6 * (1 - Ease.at(h, 0, 0.3)))
		end
	end,
	cues = { { 0, "sound", "water.cast" }, { "hit", "sound", "water.splash" }, { "hit", "shake", 0.12 }, { "hit", "burst" } },
}

-- one round breath floats over, swallows the strongest enemy and carries it up
local function bubbleTrap(d: D, t: number, c: any)
	local stun, lift = c.attack.stun or 2.2, c.attack.lift or 4.5
	local width = c.attack.radius * 1.15
	local ground = c.target()
	if t < c.hit then
		local from = c.from.Position
		local x = t / c.hit
		local w = width * (0.16 + 0.5 * Ease.outQuad(x))
		local p = from:Lerp(ground + UP * width * 0.42, Ease.smooth(x)) + UP * (Ease.bump(x) * 5)
		local wob = 0.09 * math.sin(t * 16)
		d:ball(p, Vector3.new(w * (1 + wob), w * (1 - wob), w), LIGHT, 0.85, "field")
		d:ball(p, w * 0.95, MAIN, 0.25, "smooth")
		d:ball(p + Vector3.new(w * 0.18, w * 0.26, w * 0.2), w * 0.16, FOAM, 1)
		for i = 1, if d.low then 4 else 9 do
			local back = x - i * 0.05
			if back > 0 then
				local q = from:Lerp(ground + UP * width * 0.42, Ease.smooth(back)) + UP * (Ease.bump(back) * 5)
				Water.bubble(d, q + Vector3.new(math.sin(i * 4 + t * 6), math.cos(i * 5 + t * 5), math.sin(i * 7)) * 0.6, 0.9 - i * 0.07, 1 - i / 10)
			end
		end
		d:ring(CFrame.new(ground + UP * 0.12) * CFrame.Angles(0, t * 4, 0), width * 0.5, 0.2, FOAM, 0.9 * x, 260)
		d:light(p, LIGHT, 12, 1)
	else
		local h = t - c.hit
		if h < 0.7 then
			Water.splash(d, ground, h, width * 0.26, c.seed)
		end
		trap(d, ground, h, stun, lift, width, c.seed)
	end
end
local function trapLength(c: any): number
	return c.hit + (c.attack.stun or 2.2) + 0.8
end
Puddle["puddle.special"] = {
	length = trapLength,
	draw = bubbleTrap,
	cues = { { 0, "sound", "puddle.breath" }, { "hit", "sound", "puddle.bubble" }, { "hit", "shake", 0.25 }, { "hit", "burst" } },
}

-- wild: bubbles drop from the sky, each one keeps whoever it lands on
Puddle["puddle.wild1"] = {
	length = function(c: any): number
		return c.hits[#c.hits].t + 1.5
	end,
	draw = function(d: D, t: number, c: any)
		local r = c.attack.radius
		for i, hit in c.hits do
			local h = t - hit.t
			local start = hit.t - 1.1
			if h < 0 and t > start then
				local x = Ease.inQuad((t - start) / 1.1)
				local wob = 0.06 * math.sin(t * 13 + i)
				local w = r * 1.5
				local p = hit.at + UP * (w * 0.4 + 34 * (1 - x))
				d:ball(p, Vector3.new(w * (1 - wob), w * (1 + wob + 0.12 * x), w), LIGHT, 0.8, "field")
				d:ball(p, w * 0.95, MAIN, 0.26, "smooth")
				d:ball(p + Vector3.new(w * 0.2, w * 0.28, w * 0.2), w * 0.14, FOAM, 1)
				for k = 1, 3 do
					Water.bubble(d, p + UP * (w * 0.4 + k * 1.6) + Vector3.new(math.sin(k * 3 + t * 5), 0, math.cos(k * 4 + t * 5)) * 0.9, 0.9 - k * 0.2, 0.9)
				end
			elseif h >= 0 then
				trap(d, hit.at, h, 0.5, 1.2, r * 1.3, c.seed + i, true)
				Water.splash(d, hit.at, h, r * 0.42, c.seed + i)
			end
		end
	end,
	cues = { { 0, "sound", "puddle.breath" }, { "hit", "sound", "water.splash" }, { "hit", "shake", 0.25 } },
}

-- wild: her tail throws a wall of water across the front
Puddle["puddle.wild2"] = {
	length = function(c: any): number
		return c.hit + 1.1
	end,
	draw = function(d: D, t: number, c: any)
		local range, angle = c.attack.range, c.attack.angle
		local h = t - c.hit
		if h < 0 then
			-- water runs back toward her before it goes out
			local x = Ease.at(t, c.hit * 0.35, c.hit)
			for i = 1, 3 do
				local r = range * (1 - ((x * 1.6 + i / 3) % 1)) * 0.8 + 3
				d:ring(c.root * CFrame.new(0, 0.1 + i * 0.02, 0), r, 0.3, LIGHT, 0.7 * x, angle)
			end
			return
		end
		local x = Ease.outQuad(Ease.at(h, 0, 0.5))
		local r = 4 + (range - 4) * x
		local fade = 1 - Ease.at(h, 0.4, 0.85)
		local n = if d.low then 5 else 9
		for i = 1, n do
			local a = math.rad(-angle / 2 + (i - 0.5) * angle / n)
			local cf = c.root * CFrame.Angles(0, -a, 0) * CFrame.new(0, 0, -r)
			Water.wave(d, cf, math.rad(angle / n) * r * 1.15, (2 + 4.6 * Ease.bump(0.15 + x * 0.7)) * (0.4 + 0.6 * fade), t + i, fade)
		end
		d:ring(c.root * CFrame.new(0, 0.12, 0), r, 1.4, FOAM, 0.8 * fade, angle)
		d:sparks(c.root.Position + UP * 2, h, { n = 40, seed = c.seed, color = LIGHT, color2 = FOAM, speed = 30, up = c.root.LookVector + UP * 0.5, spread = 0.35, gravity = 34, size = 0.5, long = 1.8, life = 0.9, mat = "smooth" })
	end,
	cues = { { "hit", "sound", "water.wave" }, { "hit", "shake", 0.4 } },
}

-- wild: she dives, the ground bulges, she lands in the middle
Puddle["puddle.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.3
	end,
	draw = function(d: D, t: number, c: any)
		local r = c.attack.radius
		local at: Vector3 = c.to
		local floor = CFrame.new(at + UP * 0.1)
		local h = t - c.hit
		if h < 0 then
			local x = t / c.hit
			d:disc(floor, r * Ease.outQuad(x), DEEP, 0.45)
			for i = 1, 4 do
				local k = (t * 1.3 + i / 4) % 1
				d:ring(floor * CFrame.new(0, 0.02 * i, 0), r * Ease.outQuad(x) * k, 0.25, LIGHT, 0.8 * (1 - k))
			end
			-- her shadow gets bigger as she comes down
			d:disc(floor * CFrame.new(0, 0.1, 0), r * 0.55 * Ease.at(x, 0.5, 1), Color3.fromHex("0A1B3D"), 0.6 * Ease.at(x, 0.5, 1))
			Water.fizz(d, at, t % 1.1, { n = 14, radius = r * 0.8, height = 6, size = 0.9, seed = math.floor(t / 1.1) + 2 })
			return
		end
		local x = Ease.outCubic(Ease.at(h, 0, 0.7))
		local fade = 1 - Ease.at(h, 0.35, 0.9)
		for ring = 1, 2 do
			local rr = r * (0.35 + 0.7 * x) * (if ring == 1 then 1 else 0.62)
			d:wall(floor, rr, (7 - ring * 1.5) * Ease.bump(0.12 + Ease.at(h, 0, 0.9) * 0.88), if ring == 1 then MAIN else LIGHT, 0.55 * fade, 360, 1, "smooth")
			d:ring(floor * CFrame.new(0, 0.05, 0), rr, 1, FOAM, fade)
		end
		Water.splash(d, at, h * 0.75, r * 0.4, c.seed)
		d:sparks(at + UP, h, { n = 60, seed = c.seed + 4, color = LIGHT, color2 = FOAM, speed = 30, spread = 0.5, gravity = 40, size = 0.7, long = 2, life = 1.1, mat = "smooth" })
	end,
	cues = { { 0, "sound", "puddle.dive" }, { "hit", "sound", "water.slam" }, { "hit", "shake", 0.7 }, { "hit", "burst" } },
}

-- ───── The Whole Sea ─────
-- 0.00 a flood runs out from the caster and covers the whole fight. Seen from above: something enormous slides through it
-- 0.62 she breaks the surface right beside the camera, as big as a ship, harbor lights on, water pouring off her
-- 1.30 seen from under her: she hangs over the enemies for a breath, then the sky is only whale
-- 2.00 she lands on them. Two breaking waves roll out, rain falls, a small rainbow stands in it and her tail waves goodbye
local BIG = 7 -- how many times her normal size
local WIDE = 46 -- how far the sea reaches
local OUT = 0.62 -- she breaks the surface
local UNDER = 1.3 -- the camera goes under her
local RAINBOW = { "FF5A4C", "FF9D3C", "FFE04A", "5CD66B", "3FA8FF", "9A6BFF" }

local function mapTime(t: number): number -- slow at the top of the leap, fast on the way down
	local x = Ease.at(t, OUT - 0.04, 2)
	local k = 2 * x - 1
	return 0.5 + 0.5 * math.sign(k) * math.abs(k) ^ (if k < 0 then 1.5 else 1.75)
end
-- middle of her body, on the target's frame: she leaps from right to left
local function path(u: number): Vector3
	local a, b, c2 = Vector3.new(38, -24, 8), Vector3.new(24, 84, 2), Vector3.new(0, 5, 0)
	return a * (1 - u) ^ 2 + b * (2 * u * (1 - u)) + c2 * u ^ 2
end
local function body(t: number, c: any): CFrame
	local f = field(c)
	if t <= 2 then
		local u = mapTime(t)
		local along = path(math.min(1, u + 0.02)) - path(math.min(0.98, u))
		return f * CFrame.lookAt(path(u), path(u) + along) * CFrame.Angles(0, 0, math.rad(-26 * Ease.bump(Ease.at(t, OUT, 1.9))))
	end
	-- she sinks, nose first, until only the tail is left. It waves
	local x = Ease.at(t, 2, 3.2)
	local p = path(1) + Vector3.new(-10 * x, -30 * Ease.smooth(Ease.at(x, 0.1, 1)) + 2 * Ease.bump(Ease.at(x, 0, 0.25)), 0)
	local tip = -50 + 22 * Ease.at(x, 0, 0.2) - 40 * Ease.at(x, 0.2, 0.7)
	return f * CFrame.new(p) * CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(math.rad(tip), 0, math.rad(12) * math.sin(t * 9) * Ease.at(x, 0.4, 0.6))
end
local function level(t: number): number -- how high the sea stands over the floor
	return 1.7 * Ease.outQuad(Ease.at(t, 0.05, 0.6)) * (1 - Ease.smooth(Ease.at(t, 2.35, 3.15)))
end
-- the shape under the water: from the caster, below the enemies, round to the place she comes up
local function deep(x: number, far: number): Vector3
	local a, b, c2, d2 = Vector3.new(-4, 0, far), Vector3.new(-26, 0, -4), Vector3.new(14, 0, -40), Vector3.new(38, 0, 6)
	local y = 1 - x
	return a * y ^ 3 + b * (3 * x * y ^ 2) + c2 * (3 * x ^ 2 * y) + d2 * x ^ 3
end

-- The surface: dark water, light patches that never sit still, foam lines and glints of sun
local function surface(d: D, mid: Vector3, y: number, wide: number, t: number, alpha: number)
	local top = CFrame.new(mid.X, mid.Y + y, mid.Z)
	d:post(top * CFrame.new(0, -0.6, 0), wide * 2, 1, DEEP, 0.96 * alpha, "smooth")
	d:post(top * CFrame.new(0, -0.05, 0), wide * 1.99, 0.24, MAIN, 0.62 * alpha, "smooth")
	for i = 1, if d.low then 5 else 12 do
		local s = i * 3.17
		local a, r = i * 2.399, wide * 0.9 * math.sqrt((i - 0.5) / 12)
		local spot = top * CFrame.new(math.cos(a) * r + 1.6 * math.sin(t * 1.7 + s), 0.1 + i * 0.002, math.sin(a) * r + 1.6 * math.cos(t * 1.4 + s))
		local w = wide * (0.1 + 0.07 * Ease.rand(s)) * (0.85 + 0.15 * math.sin(t * 5 + s))
		d:ring(spot * CFrame.Angles(0, s + t * 0.8, 0), w, 0.3 + 0.2 * Ease.rand(s + 1), if i % 3 == 0 then FOAM else LIGHT, 0.6 * alpha, 70 + 60 * Ease.rand(s + 2))
	end
	if not d.low then
		for i = 1, 18 do
			local s = i * 5.71
			local blink = math.max(0, math.sin(t * 6 + s * 2)) ^ 3
			local a, r = i * 2.1 + 0.7, wide * 0.9 * math.sqrt(Ease.rand(s))
			d:ball(top * CFrame.new(math.cos(a) * r, 0.16, math.sin(a) * r), Vector3.new(1.7, 0.08, 0.34) * (0.5 + 0.8 * blink), FOAM, blink * alpha)
		end
	end
end

local function wholeSea(d: D, t: number, c: any)
	local f = field(c)
	local mid = f.Position
	local far = (c.to - c.root.Position).Magnitude
	local sea = level(t)
	local floor = CFrame.new(mid + UP * (sea + 0.12))
	local drain = 1 - Ease.smooth(Ease.at(t, 2.45, 3.15))
	-- the flood starts at the caster and swallows the field
	local run = Ease.outQuad(Ease.at(t, 0, 0.58))
	local from = (f * CFrame.new(0, 0, far * (1 - run))).Position
	local wide = 3 + (WIDE - 3) * run
	surface(d, from, sea, wide, t, drain)
	if t < 0.75 then
		Water.swell(d, CFrame.new(from) * f.Rotation, wide, 4.6 * Ease.bump(0.15 + 0.85 * Ease.at(t, 0, 0.72)), t, 1 - Ease.at(t, 0.55, 0.75), 360)
	else
		d:ring(CFrame.new(mid + UP * (sea + 0.05)), wide, 1.6, FOAM, 0.9 * drain)
	end
	-- something enormous under them, with two lights on its back
	local glide = Ease.at(t, 0.1, OUT + 0.02)
	if glide > 0 and glide < 1 then
		local at, ahead = deep(glide, far), deep(math.min(1, glide + 0.03), far)
		local turn = CFrame.lookAt(at, if glide < 0.97 then ahead else at + Vector3.new(1, 0, 0.4))
		local cf = f * turn * CFrame.new(0, sea + 0.2, 0)
		local dark = Color3.fromHex("052049")
		local a = 0.8 * Ease.at(glide, 0, 0.16) * (1 - Ease.at(glide, 0.9, 1))
		d:ball(cf, Vector3.new(13, 0.12, 27), dark, a, "smooth")
		local sway = math.sin(t * 22) * 0.3
		d:ball(cf * CFrame.new(0, 0, 15) * CFrame.Angles(0, sway, 0) * CFrame.new(0, 0, 4), Vector3.new(5, 0.12, 13), dark, a, "smooth")
		for side = -1, 1, 2 do
			d:ball(cf * CFrame.new(side * 8, 0, -2) * CFrame.Angles(0, side * (0.9 + sway * 0.5), 0), Vector3.new(4, 0.12, 10), dark, a, "smooth")
			d:ball(cf * CFrame.new(0, 0, 15) * CFrame.Angles(0, sway, 0) * CFrame.new(side * 3.4, 0, 11) * CFrame.Angles(0, side * -1, 0), Vector3.new(3.4, 0.12, 8), dark, a, "smooth")
			d:ball(cf * CFrame.new(side * 1.6, 0.1, 3), 1.5, Color3.fromHex("FFE58A"), a)
			d:beam((cf * CFrame.new(side * 6, 0.1, -9)).Position, (cf * CFrame.new(side * 15, 0.1, 13)).Position, 0.3, FOAM, 0.55 * a) -- the wake
		end
	end
	-- she breaks the surface
	local up = t - OUT
	local rise = (f * CFrame.new(38 - 2, sea, 8)).Position
	if up > -0.12 and up < 1.1 then
		local b = Ease.bump(Ease.at(up, -0.12, 0.34))
		d:ball(rise, Vector3.new(30 * b, 15 * b, 27 * b), MAIN, 0.9, "smooth")
		d:ball(rise + UP * 0.8, Vector3.new(22 * b, 17 * b, 20 * b), LIGHT, 0.75, "smooth")
		Water.splash(d, rise, up * 0.82, 9.5, c.seed)
		for ring = 0, 1 do
			local k = Ease.at(up, ring * 0.1, 0.65 + ring * 0.1)
			if k > 0 and k < 1 then
				d:ring(CFrame.new(rise + UP * 0.2), 10 + 26 * Ease.outQuad(k), 2.4 * (1 - k), FOAM, 1 - k)
			end
		end
		d:sparks(rise, up, { n = 60, seed = c.seed, color = LIGHT, color2 = FOAM, speed = 56, spread = 0.34, gravity = 46, size = 1.3, long = 2.3, life = 1.2, mat = "smooth" })
	end
	-- water pours off her while she is in the air
	if t > OUT + 0.08 and t < 2 then
		local cf = body(t, c)
		for i = 1, if d.low then 10 else 34 do
			local s = i * 5.3
			local k = (t * 1.7 + Ease.rand(s)) % 1
			local spot = (cf * CFrame.new((Ease.rand(s + 1) - 0.5) * 15, -3 - 3 * Ease.rand(s + 3), (Ease.rand(s + 2) - 0.3) * 30)).Position
			local y = math.max(sea, spot.Y - 34 * k * k)
			d:ball(Vector3.new(spot.X, y, spot.Z), Vector3.new(0.7, 2.6 + 3.4 * k, 0.7) * (1.25 - k * 0.6), if i % 3 == 0 then FOAM elseif i % 3 == 1 then LIGHT else MAIN, 0.9 * (1 - k ^ 3), "smooth")
			if y <= sea + 0.1 and not d.low then
				d:ring(CFrame.new(spot.X, mid.Y + sea + 0.2, spot.Z), 1.2 + 2 * k, 0.2, FOAM, 0.8 * (1 - k))
			end
		end
		-- her shadow over the enemies
		local s = Ease.at(t, 1.0, 1.95)
		d:ball(CFrame.new(mid + UP * (sea + 0.24)) * f.Rotation, Vector3.new(14 + 22 * s, 0.12, 10 + 10 * s), Color3.fromHex("052049"), 0.75 * s, "smooth")
		-- the air she pushes down presses rings into the water
		for i = 0, 2 do
			local k = Ease.at(t, 1.62 + i * 0.09, 1.9 + i * 0.05)
			if k > 0 and k < 1 then
				d:ring(CFrame.new(mid + UP * (sea + 0.3)), 6 + 24 * k, 0.7, FOAM, 1 - k)
			end
		end
	end
	-- she lands
	local h = t - 2
	if h >= 0 then
		local clear = 1 - Ease.at(h, 0.75, 1.1)
		-- and the sun makes a rainbow in it
		local bow = Ease.smooth(Ease.at(h, 0.36, 0.72)) * clear
		if bow > 0 and not d.low then
			local cf = f * CFrame.new(-4, -6, -26) * CFrame.Angles(math.rad(90), 0, 0)
			for i, hue in RAINBOW do
				d:ring(cf, 40 - i * 1.7, 1.7, Color3.fromHex(hue), 0.62 * bow, 180 * Ease.outCubic(Ease.at(h, 0.36, 0.8)))
			end
		end
		Water.splash(d, mid + UP * sea, h * 0.72, 13, c.seed)
		-- two waves roll out over everything
		for ring = 0, 1 do
			local k = Ease.at(h, 0.02 + ring * 0.16, 0.92 + ring * 0.14)
			if k > 0 and k < 1 then
				Water.swell(d, floor, 6 + (WIDE - 8 - ring * 10) * Ease.outQuad(k), (12.5 - ring * 5) * Ease.bump(0.16 + 0.84 * k ^ 0.7) * (1 - 0.45 * k), t, 1 - Ease.at(k, 0.78, 1), 360)
			end
		end
		-- columns thrown straight up, each with a head of foam
		for i = 1, if d.low then 5 else 13 do
			local a = i / 13 * 2 * math.pi
			local s = Ease.rand(i * 3.7)
			local rise2 = Ease.at(h, s * 0.08, 0.62 + s * 0.2)
			local tall = (24 + 22 * s) * Ease.bump(rise2)
			local r = 8 + 6 * s + 9 * Ease.outQuad(rise2)
			local p = floor * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -r) * CFrame.Angles(math.rad(-9 - 12 * rise2), 0, 0)
			local w = 5.2 * (1 - 0.6 * rise2)
			d:ball(p * CFrame.new(0, tall * 0.4, 0), Vector3.new(w, tall, w), if i % 3 == 0 then MAIN else LIGHT, 0.92 * (1 - rise2 ^ 4), "smooth")
			d:ball(p * CFrame.new(0, tall * 0.84, 0), w * 0.9, FOAM, 1 - rise2 ^ 4, "smooth")
			d:ball(p * CFrame.new(w * 0.4, tall * 0.7, w * 0.3), w * 0.55, FOAM, 1 - rise2 ^ 4, "smooth")
		end
		d:ball(mid + UP * 5, 12 + 44 * Ease.outQuad(Ease.at(h, 0, 0.14)), FOAM, 0.95 * (1 - Ease.at(h, 0.03, 0.18)))
		d:sparks(mid + UP * 3, h, { n = 54, seed = c.seed + 9, color = LIGHT, color2 = FOAM, speed = 62, spread = 0.6, gravity = 50, size = 1.4, long = 2.4, life = 1.15, mat = "smooth" })
		-- the sea comes down again as rain
		for i = 1, if d.low then 18 else 60 do
			local s = i * 2.17
			local start = 0.22 + 0.6 * Ease.rand(s)
			local k = (h - start) / 0.5
			if k > 0 and k < 1 then
				local a, r = Ease.rand(s + 1) * 2 * math.pi, 40 * math.sqrt(Ease.rand(s + 2))
				d:ball(mid + Vector3.new(math.cos(a) * r, 34 * (1 - k * k), math.sin(a) * r), Vector3.new(0.26, 2.3, 0.26), if i % 2 == 0 then LIGHT else FOAM, 0.9)
			end
		end
		-- the one who called her stands dry inside a bubble while it all rolls past
		local dry = Ease.back(Ease.at(h, 0, 0.2)) * (1 - Ease.at(h, 0.82, 0.9))
		if dry > 0 then
			Water.bubble(d, c.root.Position + UP * 3, 10 * dry)
		end
		Water.fizz(d, mid, h, { n = 12, radius = 26, height = 15, size = 1.8, life = 1.2, seed = c.seed })
		d:light(mid + UP * 10, LIGHT, 60, 3.4 * (1 - Ease.at(h, 0, 0.5)))
	end
end

Puddle["puddle.ultimate"] = {
	length = 3.2,
	hit = 2,
	draw = wholeSea,
	cues = {
		{ 0, "sound", "puddle.sea" }, { OUT, "sound", "water.slam" }, { OUT, "shake", 0.6 }, { 1.05, "sound", "puddle.song" },
		{ "hit", "sound", "puddle.land" }, { "hit", "shake", 1 }, { "hit", "split", 1 }, { "hit", "flash", "FFFFFF" }, { "hit", "burst" },
	},
	scene = {
		beast = function(t: number, c: any): (CFrame?, number)
			if t < OUT - 0.04 then
				return nil, BIG
			end
			-- the model's feet are 3.35 under the middle of her body
			return body(t, c) * CFrame.new(0, -3.35 * BIG, 0.5 * BIG), BIG
		end,
		camera = function(t: number, c: any): (Vector3, Vector3, number, number)
			local f = field(c)
			local far = (c.to - c.root.Position).Magnitude
			local her = body(math.clamp(t, OUT, 2), c).Position
			if t < OUT then -- high above the flood
				local x = Ease.outQuad(t / OUT)
				local eye = f * Vector3.new(10 - 8 * x, 42 + 6 * x, far * 0.5 - 6 * x)
				local look = f * Vector3.new(4 * x, 0, far * 0.3 * (1 - x) - 5 * x)
				return eye, look, 66, -10 + 16 * x
			elseif t < UNDER then -- at the waterline, she comes up right in front
				local x = Ease.at(t, OUT, UNDER)
				local eye = f * Vector3.new(9 - 3 * x, 4.6 - 1.2 * x, 27 + 2 * x)
				local look = (f * Vector3.new(37, 7, 7)):Lerp(her, 0.12 + 0.8 * Ease.smooth(Ease.at(x, 0.05, 0.6)))
				return eye, look, 70 + 8 * Ease.bump(Ease.at(x, 0, 0.35)), 8 - 12 * x
			elseif t < 2 then -- from the ground, under her
				local x = Ease.at(t, UNDER, 2)
				local eye = f * Vector3.new(-12 + 2 * x, 3.2, 19 - 1.5 * x)
				local look = (f * Vector3.new(0, 5, -4)):Lerp(her, 0.64)
				return eye, look, 60 + 10 * Ease.inCubic(x), -7 + 10 * x
			end
			-- wide, from behind the caster, on the way back to the player's own view
			local x = Ease.at(t, 2, 3.2)
			local eye = f * Vector3.new(-12 + 5 * x, 11 + 6 * Ease.bump(x), far + 19 + 5 * Ease.outQuad(Ease.at(x, 0, 0.4)))
			local look = f * Vector3.new(0, 14 - 8 * Ease.smooth(x), 0)
			return eye, look, 80 - 10 * Ease.outQuad(Ease.at(x, 0, 0.5)), 4 * (1 - Ease.at(x, 0, 0.3))
		end,
		dim = function(t: number): number
			if t < UNDER then
				return 0.34 * Ease.at(t, 0, 0.4)
			end
			return if t < 2 then 0.34 + 0.4 * Ease.at(t, 1.5, 1.98) else 0.2 * (1 - Ease.at(t, 2, 2.3))
		end,
		tint = function(t: number): (Color3, number) -- the world under water
			return Color3.fromHex("8AD4FF"), 0.45 * Ease.at(t, 0.1, 0.5) * (1 - Ease.at(t, 1.98, 2.2))
		end,
	},
}

return Puddle
