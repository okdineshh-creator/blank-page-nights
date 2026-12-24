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
-- 0.0 her bubble spreads until the whole fight is under it and the floor is sea
-- 0.6 the water bulges, 0.75 she comes up beside the enemies, as big as a ship, harbor lights on
-- 1.3 she hangs over them for a breath, 2.0 she lands on them and the bubble bursts, then rain and her tail waving goodbye
local BIG = 5.6 -- how many times her normal size
local DOME = 40

local function mapTime(t: number): number -- slow at the top of the leap
	local x = Ease.at(t, 0.62, 2)
	local k = 2 * x - 1
	return 0.5 + 0.5 * math.sign(k) * math.abs(k) ^ 1.45
end
-- middle of her body, on the target's frame: she leaps from right to left
local function path(u: number): Vector3
	local a, b, c2 = Vector3.new(33, -17, 5), Vector3.new(20, 56, 0), Vector3.new(0, 4.5, 0)
	return a * (1 - u) ^ 2 + b * (2 * u * (1 - u)) + c2 * u ^ 2
end
local function body(t: number, c: any): (CFrame, number)
	local f = field(c)
	if t <= 2 then
		local u = mapTime(t)
		local along = path(math.min(1, u + 0.02)) - path(math.min(0.98, u))
		return f * CFrame.lookAt(path(u), path(u) + along), u
	end
	-- she sinks, nose first, until only the tail is left
	local x = Ease.at(t, 2, 3.2)
	local p = path(1) + Vector3.new(-9 * x, -26 * Ease.smooth(Ease.at(x, 0.12, 1)) + 1.5 * Ease.bump(Ease.at(x, 0, 0.25)), 0)
	local tip = -50 + 22 * Ease.at(x, 0, 0.2) - 34 * Ease.at(x, 0.2, 0.8)
	return f * CFrame.new(p) * CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(math.rad(tip), 0, 0), 1
end
local function level(t: number): number -- how high the sea stands over the floor
	return 1.6 * Ease.outQuad(Ease.at(t, 0.1, 0.8)) * (1 - Ease.smooth(Ease.at(t, 2.3, 3.2)))
end

local function wholeSea(d: D, t: number, c: any)
	local f = field(c)
	local mid = f.Position
	local open = Ease.outCubic(Ease.at(t, 0, 0.62))
	local sea = level(t)
	local floor = CFrame.new(mid + UP * (sea + 0.1))
	local drain = 1 - Ease.smooth(Ease.at(t, 2.4, 3.2))
	-- the ball that swallows everything
	if t < 2 then
		local w = 2 * DOME * open * (1 + 0.025 * math.sin(t * 8))
		d:ball(mid + UP * 2, w, LIGHT, 0.55, "field")
		d:ball(mid + UP * 2, w * 0.985, MAIN, 0.1 * (1 - Ease.at(t, 0.35, 0.7)), "smooth")
	else
		local p = t - 2
		local fade = 1 - Ease.at(p, 0, 0.3)
		for i = 1, if d.low then 10 else 26 do
			local a, b = i * 2.399, math.acos(1 - 1.1 * (i - 0.5) / 26)
			local dir = Vector3.new(math.sin(b) * math.cos(a), math.cos(b), math.sin(b) * math.sin(a))
			d:beam(mid + dir * DOME * (0.98 + 0.05 * p), mid + dir * DOME * (1.04 + 0.5 * Ease.outQuad(Ease.at(p, 0, 0.3))), 0.5, FOAM, fade)
		end
	end
	-- the sea itself
	d:disc(floor, DOME * open * 0.98, MAIN, 0.62 * drain)
	d:disc(CFrame.new(mid + UP * (sea * 0.4 + 0.1)), DOME * open * 0.97, DEEP, 0.85 * drain)
	d:ring(floor * CFrame.new(0, 0.05, 0), DOME * open, 1.4, FOAM, drain)
	for i = 1, if d.low then 3 else 6 do
		local k = (t * 0.45 + i / 6) % 1
		d:ring(floor * CFrame.new(math.sin(i * 5) * 9, 0.04 + i * 0.01, math.cos(i * 5) * 9) * CFrame.Angles(0, i, 0), DOME * 0.6 * k * open, 0.35, LIGHT, 0.75 * (1 - k) * drain, 250)
	end
	-- the water bulges where she will come up
	local rise = (f * CFrame.new(33 - 4, 0, 5)).Position + UP * sea
	local bulge = Ease.at(t, 0.35, 0.78)
	if bulge > 0 and t < 1.6 then
		local b = Ease.bump(math.min(1, bulge * 0.62)) * (1 - Ease.at(t, 0.85, 1.3))
		d:ball(rise, Vector3.new(26 * b, 13 * b, 22 * b), MAIN, 0.85, "smooth")
		d:ball(rise + UP * 0.6, Vector3.new(19 * b, 15 * b, 16 * b), LIGHT, 0.7, "smooth")
		Water.splash(d, rise, (t - 0.74) * 0.8, 6.5, c.seed)
		d:sparks(rise, t - 0.74, { n = 46, seed = c.seed, color = LIGHT, color2 = FOAM, speed = 44, spread = 0.3, gravity = 40, size = 1.2, long = 2.1, life = 1.3, mat = "smooth" })
	end
	-- water pouring off her while she is in the air
	if t > 0.8 and t < 2 then
		local cf = body(t, c)
		for i = 1, if d.low then 8 else 22 do
			local s = i * 5.3
			local k = (t * 1.5 + Ease.rand(s)) % 1
			local spot = (cf * CFrame.new((Ease.rand(s + 1) - 0.5) * 9, -3, (Ease.rand(s + 2) - 0.35) * 20)).Position
			local y = math.max(sea, spot.Y - 30 * k * k)
			d:ball(Vector3.new(spot.X, y, spot.Z), Vector3.new(0.6, 2.4 + 2 * k, 0.6) * (1.2 - k * 0.6), if i % 2 == 0 then LIGHT else FOAM, 0.9 * (1 - k ^ 3), "smooth")
		end
		-- her shadow over the enemies
		local s = Ease.at(t, 1.0, 1.95)
		d:disc(CFrame.new(mid + UP * (sea + 0.2)), 6 + 10 * s, Color3.fromHex("071B46"), 0.6 * s)
	end
	-- she lands
	local h = t - 2
	if h >= 0 then
		local x = Ease.outCubic(Ease.at(h, 0, 0.8))
		local fade = 1 - Ease.at(h, 0.35, 1)
		for ring = 1, 3 do
			local r = (8 + (36 - ring * 7) * x)
			local tall = (17 - ring * 3.6) * Ease.bump(0.1 + Ease.at(h, (ring - 1) * 0.06, 0.95) * 0.9)
			d:wall(floor, r, tall, if ring == 1 then LIGHT elseif ring == 2 then MAIN else DEEP, 0.6 * fade, 360, 1.6, "smooth")
			d:ring(floor * CFrame.new(0, 0.1 * ring, 0), r, 2, FOAM, fade)
		end
		-- columns thrown straight up
		for i = 1, if d.low then 5 else 11 do
			local a = i / 11 * 2 * math.pi
			local s = Ease.rand(i * 3.7)
			local up = Ease.bump(Ease.at(h, s * 0.08, 0.75 + s * 0.2))
			local tall = (20 + 16 * s) * up
			local p = (floor * CFrame.new(math.cos(a) * (9 + 5 * s + 6 * x), tall * 0.42, math.sin(a) * (9 + 5 * s + 6 * x))).Position
			d:ball(p, Vector3.new(4.4 * (1 - 0.4 * x), tall, 4.4 * (1 - 0.4 * x)), if i % 2 == 0 then LIGHT else MAIN, 0.85 * up, "smooth")
			d:ball(p + UP * tall * 0.46, 3.4 * up, FOAM, up, "smooth")
		end
		d:ball(mid + UP * 4, 10 + 34 * Ease.outQuad(Ease.at(h, 0, 0.16)), FOAM, 0.85 * (1 - Ease.at(h, 0.03, 0.2)))
		-- the bubble comes down as rain
		for i = 1, if d.low then 20 else 70 do
			local s = i * 2.17
			local start = 0.1 + 0.5 * Ease.rand(s)
			local k = (h - start) / 0.55
			if k > 0 and k < 1 then
				local a, r = Ease.rand(s + 1) * 2 * math.pi, 34 * math.sqrt(Ease.rand(s + 2))
				d:ball(mid + Vector3.new(math.cos(a) * r, 28 * (1 - k * k), math.sin(a) * r), Vector3.new(0.28, 2, 0.28), LIGHT, 0.85)
			end
		end
		Water.fizz(d, mid, h, { n = 26, radius = 24, height = 13, size = 1.6, life = 1.2, seed = c.seed })
		d:light(mid + UP * 8, LIGHT, 60, 3 * (1 - Ease.at(h, 0, 0.5)))
	end
end

Puddle["puddle.ultimate"] = {
	length = 3.2,
	hit = 2,
	draw = wholeSea,
	cues = {
		{ 0, "sound", "puddle.sea" }, { 0.74, "sound", "water.slam" }, { 0.74, "shake", 0.5 }, { 1.05, "sound", "puddle.song" },
		{ "hit", "sound", "puddle.land" }, { "hit", "shake", 1 }, { "hit", "split", 1 }, { "hit", "flash", "FFFFFF" }, { "hit", "burst" },
	},
	scene = {
		beast = function(t: number, c: any): (CFrame?, number)
			if t < 0.6 then
				return nil, BIG
			end
			-- the model's feet are 3.35 under the middle of her body
			local cf = body(t, c)
			return cf * CFrame.new(0, -3.35 * BIG, 0.5 * BIG), BIG
		end,
		camera = function(t: number, c: any): (Vector3, Vector3, number, number)
			local f = field(c)
			local far = (c.to - c.root.Position).Magnitude
			local a = f * CFrame.new(-7, 5, far + 11)
			local b = f * CFrame.new(-13, 3.2, 33)
			local x = Ease.smooth(Ease.at(t, 0.2, 0.75))
			local eye = a.Position:Lerp(b.Position, x) + UP * (12 * Ease.smooth(Ease.at(t, 2.1, 3.2))) + f.LookVector * (-10 * Ease.outQuad(Ease.at(t, 2, 2.5)))
			-- look at the spreading water, then follow her
			local see = body(math.clamp(t, 0.7, 2), c).Position
			local look = (f.Position + UP * 4):Lerp(Vector3.new(see.X, math.max(see.Y, 3), see.Z):Lerp(f.Position + UP * 7, 0.42), Ease.smooth(Ease.at(t, 0.4, 0.95)))
			look = look:Lerp(f.Position + UP * 5, Ease.smooth(Ease.at(t, 2, 2.8)))
			local fov = 64 + 12 * Ease.at(t, 0.5, 1) + 10 * Ease.bump(Ease.at(t, 1.95, 2.4)) - 8 * Ease.at(t, 2.4, 3.2)
			return eye, look, fov, 5 * Ease.bump(Ease.at(t, 0.7, 2))
		end,
		dim = function(t: number): number
			return 0.45 * Ease.at(t, 0, 0.5) * (1 - Ease.at(t, 2, 2.6))
		end,
		tint = function(t: number): (Color3, number) -- the world under water
			return Color3.fromHex("7FD0FF"), 0.5 * Ease.at(t, 0.3, 0.7) * (1 - Ease.at(t, 1.98, 2.2))
		end,
	},
}

return Puddle
