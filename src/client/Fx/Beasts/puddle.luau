--!strict
-- Puddle's attacks: Spout, Bubble Trap and The Whole Sea, and the three she uses as a wild beast.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local Steps = require(script.Parent.Steps)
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

-- ───── ways to move ─────
-- between attacks: round and round the enemy in bounces (the clip lifts her), now this way, now the other
local function bounce(t: number, c: any): CFrame
	local turn = 118 * math.sin(t * 0.62) + 14 * math.sin(t * 1.7)
	local at = Steps.around(c, turn, 9.5 + 1.8 * math.sin(t * 1.1))
	local ahead = Steps.around(c, turn + 8 * (if math.cos(t * 0.62) < 0 then -1 else 1), 9.5)
	local to = c.target()
	-- she looks where she is going, and half at whoever she is after
	return Steps.facing(at, at + (ahead - at).Unit * 5 + (to - at).Unit * 4, c.home)
end

-- a hop toward the enemy while the clip throws her up, then the jet pushes her back
local function recoil(t: number, c: any, near: number, back: number): CFrame
	local dir, far = Steps.toward(c, c.target())
	local go = math.clamp(far - 7, 0, near) * Ease.outQuad(Ease.at(t, 0, c.hit * 0.8))
	local kick = back * Ease.outCubic(Ease.at(t, c.hit, c.hit + 0.34))
	return Steps.facing(c.root.Position + dir * (go - kick), c.root.Position + dir * 99, c.root)
end

local Puddle = {}
Puddle["puddle.fight"] = { move = bounce, clip = "bounce" }

-- a turning jet, a splash, a few bubbles left behind
Puddle["puddle.basic"] = {
	length = function(c: any): number
		return c.hit + 1
	end,
	move = function(t: number, c: any): CFrame?
		return if t < c.hit + 0.5 then recoil(t, c, 4, 2.6) else nil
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
	move = function(t: number, c: any): CFrame?
		return if t < c.hit + 0.6 then recoil(t, c, 3, 3.4) else nil
	end,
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
-- 0.00 water runs out from the caster and painted paper rolls down around the fight: an evening sea, the sun as big as a
--      hill right behind the enemies. Something enormous slides under the surface
-- 0.62 she breaks through it beside the camera, as big as a ship, harbor lights on, water pouring off her
-- 1.34 seen from the waterline: she hangs in front of the sun for a breath, then the sky is only whale
-- 2.00 she lands on them. A wave rolls out over everything, the sea comes down again as rain, a rainbow stands in it
--      and her tail waves goodbye. Puddles stay behind on the real ground
local Realm = Kit.Realm
local BIG = 7 -- how many times her normal size
local WIDE = 46 -- how far the sea reaches
local OUT = 0.62 -- she breaks the surface
local UNDER = 1.34 -- the camera goes under her
local SEA = 0.24 -- the painted water lies this high
local RAINBOW = { "FF5A4C", "FF9D3C", "FFE04A", "5CD66B", "3FA8FF", "9A6BFF" }
local NIGHTBLUE = Color3.fromHex("0A2050")
local SUN, GLOW, GOLD, CREAM, ROSE, PLUM = Color3.fromHex("FFF0B8"), Color3.fromHex("FFC46B"), Color3.fromHex("FFD98A"), Color3.fromHex("FFEBCB"), Color3.fromHex("FF9E9A"), Color3.fromHex("6B3F8C")

local function mapTime(t: number): number -- slow at the top of the leap, fast on the way down
	local x = Ease.at(t, OUT - 0.04, 2)
	local k = 2 * x - 1
	return 0.5 + 0.5 * math.sign(k) * math.abs(k) ^ (if k < 0 then 1.5 else 1.75)
end
-- middle of her body, on the target's frame: up on the right, across the sun behind the enemies, and down toward the caster
local function path(u: number): Vector3
	local a, b, c2 = Vector3.new(36, -24, 6), Vector3.new(-24, 62, -56), Vector3.new(0, 5, 0)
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
	local p = path(1) + Vector3.new(2 * x, -30 * Ease.smooth(Ease.at(x, 0.1, 1)) + 2 * Ease.bump(Ease.at(x, 0, 0.25)), 5 * x)
	local tip = -50 + 22 * Ease.at(x, 0, 0.2) - 40 * Ease.at(x, 0.2, 0.7)
	return f * CFrame.new(p) * CFrame.Angles(0, math.rad(-157), 0) * CFrame.Angles(math.rad(tip), 0, math.rad(12) * math.sin(t * 9) * Ease.at(x, 0.4, 0.6))
end
-- the shape under the water: from the caster, below the enemies, round to the place she comes up
local function deep(x: number, far: number): Vector3
	local a, b, c2, d2 = Vector3.new(-4, 0, far), Vector3.new(-26, 0, -4), Vector3.new(14, 0, -40), Vector3.new(36, 0, 6)
	local y = 1 - x
	return a * y ^ 3 + b * (3 * x * y ^ 2) + c2 * (3 * x ^ 2 * y) + d2 * x ^ 3
end

-- what the others see, who stay in the real place: a flood over the fight
local function flood(d: D, mid: Vector3, wide: number, t: number, alpha: number)
	local top = CFrame.new(mid + UP * SEA)
	d:post(top * CFrame.new(0, -0.08, 0), wide * 2, 0.16, MAIN, 0.7 * alpha, "smooth")
	d:ring(top, wide, 1.6, FOAM, 0.9 * alpha)
	for i = 1, if d.low then 2 else 5 do
		local k = (t * 0.5 + i / 5) % 1
		d:ring(top * CFrame.new(0, 0.03, 0), wide * k, 0.4, LIGHT, 0.6 * (1 - k) * alpha)
	end
end

-- a folded paper boat, side on
local function boat(d: D, cf: CFrame, w: number, color: Color3)
	d:box(cf * CFrame.new(0, w * 0.16, 0), Vector3.new(w * 0.62, w * 0.2, 0.3), color, 1)
	for side = -1, 1, 2 do
		d:box(cf * CFrame.new(side * w * 0.36, w * 0.21, 0) * CFrame.Angles(0, 0, math.rad(side * 34)), Vector3.new(w * 0.36, w * 0.17, 0.3), color, 1)
	end
	d:box(cf * CFrame.new(0, w * 0.34, 0.14) * CFrame.Angles(0, 0, math.rad(45)), Vector3.new(w * 0.34, w * 0.34, 0.2), color:Lerp(ROSE, 0.35), 1)
end

-- the painted horizon: sun, its road of light on the water, clouds, boats, a harbor light
local function evening(d: D, t: number, c: any)
	local place = c.realm
	local open = Ease.at(place.sky, 0.55, 1)
	if open <= 0 then
		return
	end
	local at: CFrame = place.at
	local rise = Ease.outCubic(open)
	for i, ring in { { 56, SUN, 1, 0 }, { 68, GLOW, 0.3, 0 }, { 80, GLOW, 0.16, 0 } } do
		Realm.round(d, place, 0, -30 + 55 * rise, ring[1] :: number * (1 + 0.012 * math.sin(t * 4 + i)), ring[2] :: Color3, ring[3] :: number * open, ring[4] :: number)
	end
	for i = 1, if d.low then 5 else 11 do -- the road of light
		local far = place.radius - 9 - i * 4.8
		local w = (31 - i * 2.1) * (0.72 + 0.28 * math.sin(t * 6 + i * 2.1)) * rise
		d:box(at * CFrame.new(1.6 * math.sin(t * 3 + i * 1.7), 0.21 + 0.003 * i, -far), Vector3.new(w, 0.04, 1.5), if i % 3 == 0 then SUN else GOLD, 0.9)
	end
	local drift = t * 1.2
	Realm.cloud(d, place, -34 + drift, 30 + 12 * (1 - rise), 26, CREAM, open)
	Realm.cloud(d, place, 38 + drift, 39 + 12 * (1 - rise), 31, ROSE, open)
	if d.low then
		return
	end
	Realm.cloud(d, place, -14 + drift * 0.7, 50 + 12 * (1 - rise), 19, ROSE, open)
	Realm.cloud(d, place, -78 + drift, 22, 30, ROSE, open)
	Realm.cloud(d, place, 84 + drift, 26, 26, CREAM, open)
	Realm.cloud(d, place, 150 + drift, 30, 30, ROSE, open)
	Realm.cloud(d, place, -135 + drift, 34, 30, CREAM, open)
	for i, spot in { { -27, 9 }, { 24, 7 }, { 33, 5 }, { -62, 11 }, { 68, 9 } } do
		boat(d, Realm.edge(place, spot[1] + t * 0.8, -0.3 + 0.3 * math.sin(t * 4 + i * 2), 5) * CFrame.Angles(0, 0, math.rad(4) * math.sin(t * 3.4 + i)), spot[2] * rise, CREAM)
	end
	-- the harbor light stands left of the sun and turns
	local tower = Realm.edge(place, -46, 0, 3.4)
	d:box(tower * CFrame.new(0, 9 * rise, 0), Vector3.new(4.4, 18 * rise, 0.4), PLUM, 1)
	d:box(tower * CFrame.new(0, 9.4 * rise, 0.24), Vector3.new(4.4, 3, 0.4), CREAM, open)
	d:box(tower * CFrame.new(0, 19.4 * rise, 0), Vector3.new(3.2, 3, 0.4), SUN, open)
	d:box(tower * CFrame.new(0, 21.6 * rise, 0) * CFrame.Angles(0, 0, math.rad(45)), Vector3.new(2.8, 2.8, 0.3), PLUM, open)
	-- glints that never sit still
	for i = 1, 16 do
		local s = i * 5.71
		local blink = math.max(0, math.sin(t * 6 + s * 2)) ^ 3
		local a, r = i * 2.1 + 0.7, place.radius * 0.88 * math.sqrt(Ease.rand(s))
		d:ball(at * CFrame.new(math.cos(a) * r, 0.24, math.sin(a) * r), Vector3.new(2.4, 0.06, 0.36) * (0.5 + 0.8 * blink), if i % 2 == 0 then GOLD else FOAM, blink * open)
	end
end

local function wholeSea(d: D, t: number, c: any)
	local f = field(c)
	local mid = f.Position
	local far = (c.to - c.root.Position).Magnitude
	local floor = CFrame.new(mid + UP * SEA)
	-- the flood starts at the caster and swallows the field
	local run = Ease.outQuad(Ease.at(t, 0, 0.58))
	if not c.realm then
		local drain = 1 - Ease.smooth(Ease.at(t, 2.45, 3.15))
		flood(d, (f * CFrame.new(0, 0, far * (1 - run))).Position, 3 + (WIDE - 3) * run, t, drain)
	end
	-- something enormous under them, with two lights on its back
	local glide = Ease.at(t, 0.1, OUT + 0.02)
	if glide > 0 and glide < 1 then
		local at, ahead = deep(glide, far), deep(math.min(1, glide + 0.03), far)
		local turn = CFrame.lookAt(at, if glide < 0.97 then ahead else at + Vector3.new(1, 0, 0.4))
		local cf = f * turn * CFrame.new(0, SEA + 0.06, 0)
		local a = 0.8 * Ease.at(glide, 0, 0.16) * (1 - Ease.at(glide, 0.9, 1))
		d:ball(cf, Vector3.new(13, 0.1, 27), NIGHTBLUE, a, "smooth")
		local sway = math.sin(t * 22) * 0.3
		d:ball(cf * CFrame.new(0, 0, 15) * CFrame.Angles(0, sway, 0) * CFrame.new(0, 0, 4), Vector3.new(5, 0.1, 13), NIGHTBLUE, a, "smooth")
		for side = -1, 1, 2 do
			d:ball(cf * CFrame.new(side * 8, 0, -2) * CFrame.Angles(0, side * (0.9 + sway * 0.5), 0), Vector3.new(4, 0.1, 10), NIGHTBLUE, a, "smooth")
			d:ball(cf * CFrame.new(0, 0, 15) * CFrame.Angles(0, sway, 0) * CFrame.new(side * 3.4, 0, 11) * CFrame.Angles(0, side * -1, 0), Vector3.new(3.4, 0.1, 8), NIGHTBLUE, a, "smooth")
			d:ball(cf * CFrame.new(side * 1.6, 0.1, 3), 1.5, Color3.fromHex("FFE58A"), a)
			d:beam((cf * CFrame.new(side * 6, 0.1, -9)).Position, (cf * CFrame.new(side * 15, 0.1, 13)).Position, 0.3, FOAM, 0.55 * a) -- the wake
		end
	end
	-- she breaks the surface
	local up = t - OUT
	local rise = (f * CFrame.new(34, SEA, 6)).Position
	if up > -0.12 and up < 1.1 then
		local b = Ease.bump(Ease.at(up, -0.12, 0.3))
		d:ball(rise, Vector3.new(30 * b, 13 * b, 27 * b), MAIN, 0.9, "smooth")
		Water.crown(d, CFrame.new(rise), Ease.at(up, -0.04, 0.8), 23, 25, c.seed, 19)
		for ring = 0, 1 do
			local k = Ease.at(up, ring * 0.1, 0.65 + ring * 0.1)
			if k > 0 and k < 1 then
				d:ring(CFrame.new(rise + UP * 0.1), 10 + 26 * Ease.outQuad(k), 2.4 * (1 - k), FOAM, 1 - k)
			end
		end
		d:sparks(rise, up, { n = 44, seed = c.seed, color = LIGHT, color2 = GOLD, speed = 56, spread = 0.34, gravity = 46, size = 1.3, long = 2.3, life = 1.2, mat = "smooth" })
	end
	-- water pours off her while she is in the air
	if t > OUT + 0.08 and t < 2 then
		local cf = body(t, c)
		for i = 1, if d.low then 9 else 26 do
			local s = i * 5.3
			local k = (t * 1.7 + Ease.rand(s)) % 1
			local spot = (cf * CFrame.new((Ease.rand(s + 1) - 0.5) * 15, -3 - 3 * Ease.rand(s + 3), (Ease.rand(s + 2) - 0.3) * 30)).Position
			local y = math.max(mid.Y + SEA, spot.Y - 34 * k * k)
			d:ball(Vector3.new(spot.X, y, spot.Z), Vector3.new(0.7, 2.6 + 3.4 * k, 0.7) * (1.25 - k * 0.6), if i % 4 == 0 then GOLD elseif i % 2 == 0 then FOAM else LIGHT, 0.9 * (1 - k ^ 3), "smooth")
			if y <= mid.Y + SEA + 0.1 and not d.low then
				d:ring(CFrame.new(spot.X, mid.Y + SEA + 0.06, spot.Z), 1.2 + 2 * k, 0.2, FOAM, 0.8 * (1 - k))
			end
		end
		-- her shadow over the enemies
		local s = Ease.at(t, 1.0, 1.95)
		d:ball(CFrame.new(mid + UP * (SEA + 0.08)) * f.Rotation, Vector3.new(14 + 22 * s, 0.1, 10 + 10 * s), NIGHTBLUE, 0.7 * s, "smooth")
		-- the air she pushes down presses rings into the water
		for i = 0, 2 do
			local k = Ease.at(t, 1.62 + i * 0.09, 1.9 + i * 0.05)
			if k > 0 and k < 1 then
				d:ring(CFrame.new(mid + UP * (SEA + 0.16)), 6 + 24 * k, 0.7, FOAM, 1 - k)
			end
		end
	end
	-- she lands
	local h = t - 2
	if h >= 0 then
		local clear = 1 - Ease.at(h, 0.75, 1.1)
		-- and the sun makes a rainbow in it
		local bow = Ease.smooth(Ease.at(h, 0.3, 0.6)) * clear
		if bow > 0 and not d.low then
			local cf = f * CFrame.new(-4, -6, -26) * CFrame.Angles(math.rad(90), 0, 0)
			for i, hue in RAINBOW do
				d:ring(cf, 40 - i * 1.7, 1.7, Color3.fromHex(hue), 0.7 * bow, 180 * Ease.outCubic(Ease.at(h, 0.3, 0.7)))
			end
		end
		-- two crowns, a wide low one and a high one inside it
		Water.crown(d, floor, Ease.at(h, 0, 0.72), 34, 21, c.seed + 3, 21)
		Water.crown(d, floor, Ease.at(h, 0.04, 0.9), 17, 44, c.seed + 8, 11)
		-- the wave that rolls out over everything
		local k = Ease.at(h, 0.06, 0.95)
		if k > 0 and k < 1 then
			Water.swell(d, floor, 9 + (WIDE - 11) * Ease.outQuad(k), 11 * Ease.bump(0.16 + 0.84 * k ^ 0.7) * (1 - 0.45 * k), t, 1 - Ease.at(k, 0.78, 1), 360, 2.2 - 0.9 * k)
		end
		local hit = Ease.outQuad(Ease.at(h, 0, 0.26))
		d:ring(floor * CFrame.new(0, 0.4, 0), 8 + 38 * hit, 0.4 + 9 * (1 - hit), FOAM, 1 - hit ^ 3)
		d:sparks(mid + UP * 3, h, { n = 40, seed = c.seed + 9, color = LIGHT, color2 = GOLD, speed = 62, spread = 0.6, gravity = 50, size = 1.4, long = 2.4, life = 1.15, mat = "smooth" })
		-- the sea comes down again as rain
		for i = 1, if d.low then 14 else 44 do
			local s = i * 2.17
			local start = 0.22 + 0.6 * Ease.rand(s)
			local fall = (h - start) / 0.5
			if fall > 0 and fall < 1 then
				local a, r = Ease.rand(s + 1) * 2 * math.pi, 40 * math.sqrt(Ease.rand(s + 2))
				d:ball(mid + Vector3.new(math.cos(a) * r, 34 * (1 - fall * fall), math.sin(a) * r), Vector3.new(0.26, 2.3, 0.26), if i % 3 == 0 then GOLD elseif i % 3 == 1 then LIGHT else FOAM, 0.9)
			end
		end
		-- the one who called her stands dry inside a bubble while it all rolls past
		local dry = Ease.back(Ease.at(h, 0, 0.2)) * (1 - Ease.at(h, 0.82, 0.9))
		if dry > 0 then
			Water.bubble(d, c.root.Position + UP * 3, 10 * dry)
		end
		Water.fizz(d, mid, h, { n = 10, radius = 26, height = 15, size = 1.8, life = 1.2, seed = c.seed })
		d:light(mid + UP * 10, LIGHT, 60, 3.4 * (1 - Ease.at(h, 0, 0.5)))
	end
end

-- what she leaves on the real ground: puddles that still hold a bit of the evening, and a small rainbow over them
local function puddles(d: D, t: number, c: any, depth: any)
	Kit.After.draw(d, t, c, depth)
	local a = Kit.After.fade(t, depth.after)
	local bow = Ease.smooth(Ease.at(t, 1.1, 1.8)) * a
	if bow > 0.02 and not d.low then
		local cf = field(c) * CFrame.new(0, -1, 0) * CFrame.Angles(math.rad(90), 0, 0)
		for i, hue in RAINBOW do
			d:ring(cf, 10.5 - i * 0.5, 0.5, Color3.fromHex(hue), 0.55 * bow, 180 * Ease.outCubic(Ease.at(t, 1.1, 1.9)))
		end
	end
	-- fish that did not notice the sea is gone
	for i = 1, if d.low then 1 else 3 do
		local x = (t * 0.55 + i * 0.37) % 1
		local s = c.seed + i * 5 + math.floor(t * 0.55 + i * 0.37)
		local ang, r = Ease.rand(s) * 6.28, 9 * Ease.rand(s + 1)
		local dir = CFrame.Angles(0, ang * 3, 0)
		if x < 0.5 and t > 0.8 then
			local k = x / 0.5
			local cf = field(c) * CFrame.new(math.cos(ang) * r, 0.2 + 4 * Ease.bump(k), math.sin(ang) * r) * dir * CFrame.new(0, 0, 2 - 4 * k) * CFrame.Angles(math.rad(50 - 100 * k), 0, 0)
			d:ball(cf, Vector3.new(0.5, 0.8, 1.7), if i == 2 then GOLD else ROSE, a, "smooth")
			d:box(cf * CFrame.new(0, 0, 1) * CFrame.Angles(0, 0.5 * math.sin(t * 30), 0) * CFrame.new(0, 0, 0.2) * CFrame.Angles(math.rad(45), 0, 0), Vector3.new(0.12, 0.6, 0.6), if i == 2 then GOLD else ROSE, a, "smooth")
		end
	end
end

Puddle["puddle.ultimate"] = {
	length = 3.2,
	hit = 2,
	draw = wholeSea,
	after = puddles,
	cues = {
		{ 0, "sound", "puddle.sea" }, { OUT, "sound", "water.slam" }, { OUT, "shake", 0.6 }, { 1.05, "sound", "puddle.song" },
		{ "hit", "sound", "puddle.land" }, { "hit", "shake", 1 }, { "hit", "split", 1 }, { "hit", "flash", "FFFFFF" }, { "hit", "burst" }, { "hit", "vignette", 0.5, "0B4A9E" },
		{ 2.3, "sound", "water.wave" },
	},
	scene = {
		realm = {
			sky = { "FFE9A8", "FFC46B", "FF9470", "E0608C", "8A4A9E", "4A2F86", "34246B" },
			floor = { "1F4E96", "2F6BB8", "6A5AB4", "FFB98A" },
			rim = "F2FCFF",
			things = evening,
		},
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
			if t < OUT then -- behind the caster: the evening comes down behind the enemies, the shadow runs out under everybody
				local x = Ease.outQuad(t / OUT)
				local eye = f * Vector3.new(-9 + 4 * x, 19 - 5 * x, far + 17 - 3 * x)
				local look = f * Vector3.new(2 + 6 * x, 7 + 3 * x, -12)
				return eye, look, 72 - 4 * x, -9 + 13 * x
			elseif t < UNDER then -- at the waterline, she comes up right in front
				local x = Ease.at(t, OUT, UNDER)
				local eye = f * Vector3.new(11 + 2 * x, 3.4 - 1 * x, 25 + 3 * x)
				local look = (f * Vector3.new(33, 8, 4)):Lerp(her, 0.12 + 0.74 * Ease.smooth(Ease.at(x, 0.05, 0.6)))
				return eye, look, 74 - 8 * Ease.smooth(x), 9 - 13 * x
			elseif t < 2 then -- low on the water behind the caster: she hangs in front of the sun and comes down
				local x = Ease.at(t, UNDER, 2)
				local eye = f * Vector3.new(9 - 2 * x, 2, far + 13 - 2 * x)
				local look = (f * Vector3.new(-3, 9, -30)):Lerp(her, 0.34)
				return eye, look, 58 + 10 * Ease.inCubic(x), 5 - 7 * x
			end
			-- wide, from behind the caster, on the way back to the player's own view
			local x = Ease.at(t, 2, 3.2)
			local eye = f * Vector3.new(-12 + 5 * x, 11 + 6 * Ease.bump(x), far + 19 + 5 * Ease.outQuad(Ease.at(x, 0, 0.4)))
			local look = f * Vector3.new(0, 14 - 8 * Ease.smooth(x), 0)
			return eye, look, 80 - 10 * Ease.outQuad(Ease.at(x, 0, 0.5)), 4 * (1 - Ease.at(x, 0, 0.3))
		end,
		dim = function(t: number): number
			return 0.3 * Ease.at(t, 1.5, 1.98) * (1 - Ease.at(t, 2, 2.2))
		end,
		tint = function(t: number): (Color3, number) -- evening light on everybody
			return Color3.fromHex("FFC9A0"), 0.4 * Ease.at(t, 0.1, 0.5) * (1 - Ease.at(t, 2.5, 3))
		end,
	},
}

return Puddle
