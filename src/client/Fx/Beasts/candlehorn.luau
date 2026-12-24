--!strict
-- Candlehorn's attacks: Wax Drop, Eight Flames and Lights Out, and the three it uses as a wild beast.
-- It fights like a dancer: long slow leaps that hang in the air, then it comes down hard with both front hooves.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local Ease, Draw = Kit.Ease, Kit.Draw
type D = Kit.Draw

local hex = Color3.fromHex
local CORE, GOLD, FLAME, ROSE, WINE = hex("FFF6D2"), hex("FFD070"), hex("FF8A3A"), hex("E94A68"), hex("4A1636")
local AMBER = hex("FFB64F")
local WAX, WAX_DEEP, WISP = hex("FBEBCB"), hex("D8B98E"), hex("7D6880")
local UP = Vector3.new(0, 1, 0)
local WICKS = { "WickL1", "WickL2", "WickL3", "WickL4", "WickR4", "WickR3", "WickR2", "WickR1" }

-- ───── pieces ─────
-- a candle flame, however big: one calm drop with a rose edge. x is its life from 0 to 1
local function tongue(d: D, c: any, at: Vector3, width: number, height: number, x: number, t: number, seed: number, lean: Vector3?, rich: boolean?)
	if x <= 0 or x >= 1 then
		return
	end
	local grow = Ease.outQuint(math.min(1, x * 3.4)) * (1 - Ease.at(x, 0.62, 1) ^ 2)
	local beat = 1 + 0.06 * math.sin(t * 15 + seed * 2) + 0.05 * math.sin(t * 23 + seed)
	local dir = UP + Vector3.new(math.sin(t * 8 + seed * 4), 0, math.cos(t * 7 + seed)) * 0.07 + (lean or Vector3.zero)
	local w = width * grow
	local cf = Draw.along(at + UP * w * 0.45, dir)
	if rich then
		-- as tall as a house: deeper colours, or it burns out to plain white
		S.drop(d, c, cf, w, height * grow * beat, ROSE, FLAME, AMBER, 1)
	else
		S.drop(d, c, cf, w, height * grow * beat, ROSE, GOLD, CORE, 1)
	end
end

-- wax thrown up from one point that goes hard in the air. Every tip becomes a small candle
local function crown(d: D, at: Vector3, h: number, size: number, n: number, seed: number, life: number)
	if h < 0 or h > life then
		return
	end
	local gone = Ease.at(h, life * 0.7, life)
	local out = Ease.outQuint(math.min(1, h / 0.14)) * (1 - gone ^ 3)
	d:ball(at + UP * 0.05, Vector3.new(size * 1.5, size * 0.14, size * 1.5) * out, WAX, 1, "smooth")
	d:ball(at + UP * 0.04, Vector3.new(size * 1.66, size * 0.1, size * 1.66) * out, WAX_DEEP, 1, "smooth")
	local count = if d.low then math.ceil(n * 0.6) else n
	for i = 1, count do
		local a = (i + 0.5 * Ease.rand(seed + i)) / count * 2 * math.pi
		local tall = size * (0.62 + 0.5 * Ease.rand(seed + i * 3)) * out
		local far = size * (0.5 + 0.2 * Ease.rand(seed + i * 5)) * (0.4 + 0.6 * out)
		local foot = at + Vector3.new(math.cos(a) * far, 0, math.sin(a) * far)
		local dir = (UP + Vector3.new(math.cos(a), 0, math.sin(a)) * 0.52).Unit
		local w = size * 0.17
		if tall > 0.1 then
			d:ball(Draw.along(foot + dir * tall * 0.42, dir), Vector3.new(w, tall * 1.1, w), WAX, 1, "smooth")
			local tip = foot + dir * tall * 0.94
			d:ball(tip, w * 1.35, WAX, 1, "smooth")
			local lit = Ease.pop(math.max(0, h - 0.1 - 0.012 * i), 0.25) * 0.5 + Ease.at(h, 0.1 + 0.012 * i, 0.16 + 0.012 * i)
			if lit > 0.05 and gone < 1 then
				d:ball(tip + UP * w * (0.9 + 0.8 * lit), Vector3.new(w * 0.9, w * 2.7 * lit, w * 0.9) * (1 - gone), GOLD, 1)
			end
		end
	end
end

-- one flame on its way: it leaves the candle, sweeps wide, and dives
local function loose(d: D, c: any, a: Vector3, b1: Vector3, b2: Vector3, z: Vector3, x: number, size: number)
	local function fly(k: number): Vector3
		local m = 1 - k
		return a * m ^ 3 + b1 * (3 * m * m * k) + b2 * (3 * m * k * k) + z * k ^ 3
	end
	local at, back = fly(x), fly(math.max(0, x - 0.03))
	local dir = if (at - back).Magnitude > 0.01 then (back - at).Unit else UP
	S.drop(d, c, Draw.along(at, dir), size, size * 3.2, ROSE, GOLD, CORE, 1)
	local n = if d.low then 3 else 8
	for i = 1, n do
		local k = x - i * 0.032
		if k > 0 then
			local p, q = fly(k), fly(math.max(0, k - 0.032))
			d:ball(Draw.along((p + q) * 0.5, if (p - q).Magnitude > 0.01 then p - q else UP), Vector3.new(size * 0.7 * (1 - i / n), (p - q).Magnitude * 1.5 + 0.1, size * 0.7 * (1 - i / n)), if i < 4 then GOLD else ROSE, 1 - i / n * 0.7)
		end
	end
	d:light(at, GOLD, 9, 1.4)
end

local function starts(c: any, i: number): Vector3
	c.left = c.left or {}
	c.left[i] = c.left[i] or c.bone(WICKS[(i - 1) % 8 + 1]).Position
	return c.left[i]
end

-- ───── ways to move ─────
-- one long leap after another. It is in the air most of the time
local BEAT = 1.5
local function spot(i: number): (number, number)
	return (if i % 2 == 0 then 1 else -1) * (26 + 50 * Ease.rand(i * 2.9 + 1)), 10 + 3.5 * Ease.rand(i * 4.3)
end
local function leap(t: number, c: any): CFrame
	local k = math.floor(t / BEAT)
	local x = Ease.at(t - k * BEAT, 0.1, 1.24)
	local a0, r0 = spot(k - 1)
	local a1, r1 = spot(k)
	local go = Ease.smooth(x)
	local at = Steps.around(c, a0 + (a1 - a0) * go, r0 + (r1 - r0) * go - 3 * math.sin(math.pi * x))
	local high = 5.4 * math.sin(math.pi * x) ^ 0.8
	return Steps.facing(at, c.target(), c.home) * CFrame.new(0, high, 0) * CFrame.Angles(math.rad(16 * math.cos(math.pi * x) * math.min(1, 6 * x * (1 - x))), 0, 0)
end

-- up, hang, and straight down on the enemy. Then one light hop back
local REACH = 3.3
local function stomp(t: number, c: any): CFrame
	local to = c.target()
	local dir, far = Steps.toward(c, to)
	local x = t / c.hit
	local over = Ease.smooth(Ease.at(x, 0.1, 0.86))
	local high = 7 * Ease.outQuad(Ease.at(x, 0.1, 0.62)) * (1 - Ease.at(x, 0.74, 1) ^ 2)
	local back = Ease.smooth(Ease.at(t, c.hit + 0.2, c.hit + 0.62))
	local r = far + (REACH - far) * over + 6 * back
	local at = Vector3.new(to.X, c.root.Y, to.Z) - dir * r
	return Steps.facing(at, to, c.root) * CFrame.new(0, high + 2.6 * math.sin(math.pi * back), 0)
end

local Candlehorn = {}
Candlehorn["candlehorn.fight"] = { move = leap }

-- ───── Wax Drop ─────
Candlehorn["candlehorn.basic"] = {
	length = function(c: any): number
		return c.hit + 1
	end,
	move = function(t: number, c: any): CFrame?
		return if t < c.hit + 0.62 then stomp(t, c) else nil
	end,
	draw = function(d: D, t: number, c: any)
		local x = t / c.hit
		-- eight threads of light hang in the air behind the crown
		local fall = Ease.at(x, 0.66, 0.92) * (1 - Ease.at(t, c.hit, c.hit + 0.14))
		if fall > 0 then
			for i, name in WICKS do
				if not d.low or i % 2 == 0 then
					local at = c.bone(name).Position
					d:ball(at + UP * 2.4 * fall, Vector3.new(0.3, 5.4 * fall, 0.3), if i % 2 == 0 then GOLD else ROSE, 0.9)
				end
			end
		end
		-- where it is going to land
		if t < c.hit and x > 0.3 then
			local at = S.ground(c, c.target(), 0.1)
			d:ring(at, 4.6 - 2.4 * Ease.at(x, 0.3, 1), 0.22, GOLD, 0.8 * Ease.at(x, 0.3, 0.5))
		end
		local h = t - c.hit
		if h < 0 then
			return
		end
		local cf = stomp(c.hit, c)
		local at = (cf * CFrame.new(0, 0, -2.1)).Position
		local flash = Ease.at(h, 0, 0.17)
		S.split(d, c, 0.7 * (1 - flash), 0.8 * (1 - flash), function(off, color, alpha)
			S.star(d, c, at + UP * 1.6 + off, 6.4 * Ease.outQuint(math.min(1, flash * 2)), color, alpha, 0.2, 8, 0.07)
		end)
		crown(d, at, h, 3.4, 10, c.seed, 0.95)
		tongue(d, c, at, 2.5, 9.5, Ease.at(h, 0.02, 0.74), t, c.seed)
		S.wave(d, CFrame.new(at + UP * 0.14), Ease.at(h, 0, 0.36), 1.5, 9, 1.6, GOLD, 1, ROSE)
		d:sparks(at + UP, h, { n = 14, seed = c.seed, color = CORE, color2 = FLAME, speed = 20, spread = 0.3, gravity = 26, size = 0.24, long = 4, life = 0.7 })
		d:sparks(at + UP * 0.5, h, { n = 8, seed = c.seed + 3, color = WAX, color2 = WAX_DEEP, speed = 13, spread = 0.5, gravity = 44, size = 0.46, life = 0.6, mat = "smooth" })
		d:light(at + UP * 3, GOLD, 20, 3 * (1 - Ease.at(h, 0, 0.7)))
	end,
	cues = { { 0.05, "sound", "candlehorn.leap" }, { "hit", "sound", "candlehorn.stomp" }, { "hit", "shake", 0.28 }, { "hit", "split", 0.25 }, { "hit", "burst" } },
}

-- ───── Eight Flames ─────
local AIR = 0.46
local function eight(d: D, t: number, c: any, air: number, high: number, size: number)
	local n = c.attack.count or 8
	local right = c.root.RightVector
	for i = 1, n do
		local hit = S.hit(c, i)
		local since = t - (hit.t - air)
		if since >= 0 and t < hit.t then
			local a = starts(c, i)
			local side = if i % 2 == 0 then 1 else -1
			local wide = 5 + 5 * Ease.rand(i * 1.7)
			loose(d, c, a, a + right * side * wide + UP * (3 + high), hit.at + right * side * wide * 0.6 + UP * (4 + high), hit.at + UP * 1.8, Ease.at(since, 0, air) ^ 1.25, size)
			-- it leaves with a small pop
			d:ball(a, 1.5 * (1 - Ease.at(since, 0, 0.12)), CORE, 1)
		end
		local h = t - hit.t
		if h >= 0 and h < 0.95 then
			local big = if i == n then 1.5 else 1
			S.star(d, c, hit.at + UP * 1.8, 3.4 * big * (1 - Ease.at(h, 0, 0.16)), CORE, 1, i, 6, 0.1)
			tongue(d, c, hit.at, 1.5 * big, 5 * big, Ease.at(h, 0, 0.6), t, i)
			S.wave(d, CFrame.new(hit.at + UP * 0.14), Ease.at(h, 0, 0.3), 0.8, 4.4 * big, 0.8, GOLD, 1, ROSE)
			if i == n then
				crown(d, hit.at, h, 3.6, 9, 5, 0.95)
				S.wave(d, CFrame.new(hit.at + UP * 0.2), Ease.at(h, 0.04, 0.5), 2, 12, 1.4, ROSE, 1, WINE)
			else
				d:sparks(hit.at + UP * 1.6, h, { n = 4, seed = i, color = GOLD, color2 = ROSE, speed = 15, spread = 0.4, gravity = 28, size = 0.22, long = 3, life = 0.45 })
			end
		end
	end
end

Candlehorn["candlehorn.special"] = {
	length = function(c: any): number
		return S.last(c) + 1
	end,
	-- bows, rises off the ground and stays there while its flames let go
	move = function(t: number, c: any): CFrame?
		local last = S.last(c)
		if t > last + 0.24 then
			return nil
		end
		local up = Ease.outQuad(Ease.at(t, c.hit - 0.32, c.hit)) * (1 - Ease.at(t, last - 0.04, last + 0.2) ^ 2)
		local dir, far = Steps.toward(c, c.to)
		local turn = math.rad((if (c.seed or 0) % 2 < 1 then 1 else -1) * 34 * Ease.smooth(Ease.at(t, c.hit - 0.32, last)))
		local at = Vector3.new(c.to.X, c.root.Y, c.to.Z) - CFrame.Angles(0, turn, 0):VectorToWorldSpace(dir) * far
		return Steps.facing(at, c.to, c.root) * CFrame.new(0, 4.2 * up + 0.25 * up * math.sin(t * 6), 0)
	end,
	draw = function(d: D, t: number, c: any)
		-- the light it stands on
		local up = Steps.span(t, c.hit - 0.34, c.hit - 0.1, S.last(c), S.last(c) + 0.2)
		if up > 0 then
			local at = CFrame.new(c.bone("Root").Position + UP * 0.1)
			for i = 1, 8 do
				d:ball(at * CFrame.Angles(0, i / 8 * 2 * math.pi + t * 1.4, 0) * CFrame.new(0, 0, -2.3), Vector3.new(0.34, 0.12, 2.2) * up, GOLD, 0.8 * up)
			end
			d:ring(at, 1.5 * up, 0.16, CORE, up)
		end
		eight(d, t, c, AIR, 0, 0.95)
	end,
	cues = { { 0.36, "sound", "candlehorn.rise" }, { "hit", "sound", "fire.dart" }, { "hit", "shake", 0.15 }, { "last", "sound", "fire.burst" }, { "last", "stop", 0.07 }, { "last", "impact", 0.05 }, { "last", "shake", 0.45 }, { "last", "split", 0.35 } },
}

-- ───── wild ─────
Candlehorn["candlehorn.wild1"] = {
	length = function(c: any): number
		return S.last(c) + 1
	end,
	draw = function(d: D, t: number, c: any)
		eight(d, t, c, 0.75, 11, 1.3)
		for i = 1, c.attack.count or 8 do
			local hit = S.hit(c, i)
			crown(d, hit.at, t - hit.t, 2.8, 5, i, 0.7)
		end
	end,
	cues = { { 0.3, "sound", "candlehorn.rise" }, { "hit", "sound", "fire.burst" }, { "hit", "shake", 0.25 } },
}

-- turns once with its head low: eight long threads of fire go round with it
Candlehorn["candlehorn.wild2"] = {
	length = function(c: any): number
		return c.hit + (c.attack.time or 0.8) + 0.5
	end,
	draw = function(d: D, t: number, c: any)
		local range, time = c.attack.range or 22, c.attack.time or 0.8
		if t < c.hit then
			for i, name in WICKS do
				local x = Ease.at(t, 0.1 + i * 0.04, c.hit)
				d:ball(c.bone(name).Position + UP * 0.8 * x, Vector3.new(0.5, 1.8, 0.5) * x, GOLD, 0.9)
			end
			return
		end
		local h = t - c.hit
		local rows, tail = if d.low then 4 else 7, if d.low then 3 else 8
		for k = 0, tail do
			local when = h - k * 0.028
			if when >= 0 and when <= time then
				local arm = S.arm(c, c.hit + when)
				for i = 1, rows do
					local r = 4 + (range - 4) * i / rows
					local fade = 1 - k / (tail + 1)
					local at = (arm * CFrame.new(0, 1.1 + 0.4 * math.sin(i * 2 + when * 20), -r)).Position
					if k == 0 then
						tongue(d, c, at - UP, 1.5, 3.6, 0.4, t, i)
					else
						d:ball(CFrame.new(at) * arm.Rotation, Vector3.new(r * 0.075 + 0.5, 0.75 * fade, 0.75 * fade), if k < 3 then GOLD elseif k < 6 then FLAME else ROSE, fade)
					end
				end
			end
		end
		-- a burnt line stays where it went
		local done = math.min(h / time, 1)
		d:ring(c.root * CFrame.new(0, 0.1, 0) * CFrame.Angles(0, 0, 0), range, 0.5, ROSE, 0.8 * (1 - Ease.at(h, time, time + 0.4)), (c.attack.angle or 200) * done)
		d:light((S.arm(c, math.min(t, c.hit + time)) * CFrame.new(0, 3, -range * 0.6)).Position, GOLD, 26, 2.4 * (1 - Ease.at(h, time, time + 0.3)))
	end,
	cues = { { "hit", "sound", "fire.sweep" }, { "hit", "shake", 0.35 }, { "hit", "split", 0.25 } },
}

-- one tall candle: rises out of the floor, burns, goes out
local function pillar(d: D, c: any, at: Vector3, width: number, height: number, up: number, lit: number, t: number, seed: number, lean: Vector3?)
	if up <= 0.01 then
		return
	end
	local tall = height * up
	d:post(CFrame.new(at + UP * tall * 0.5), width, tall, WAX, 1, "smooth")
	d:post(CFrame.new(at + UP * tall), width * 1.16, width * 0.2, WAX, 1, "smooth")
	for i = 1, if d.low then 1 else 4 do
		local a = seed + i * 1.7
		local long = height * (0.2 + 0.25 * Ease.rand(seed + i)) * up
		d:ball(at + Vector3.new(math.cos(a) * width * 0.5, tall - long * 0.45, math.sin(a) * width * 0.5), Vector3.new(width * 0.3, long, width * 0.3), WAX, 1, "smooth")
	end
	d:ball(at + UP * 0.2, Vector3.new(width * 1.9, 0.6, width * 1.7), WAX_DEEP, up, "smooth")
	if lit > 0.02 then
		tongue(d, c, at + UP * tall, width * 0.95, height * 0.62, 0.45 * math.min(1, lit) + 0.02, t, seed, lean)
		d:light(at + UP * (tall + 2), GOLD, 20, 1.6 * lit)
	end
end

-- the floor burns, except where a candle still stands
Candlehorn["candlehorn.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.3
	end,
	draw = function(d: D, t: number, c: any)
		local safe = c.attack.radius or 9
		local h = t - c.hit
		for i, at in c.spots do
			local up = Ease.outQuint(Ease.at(t, 0.3 + i * 0.14, 0.75 + i * 0.14)) * (1 - Ease.at(h, 0.7, 1.2) ^ 2)
			pillar(d, c, at, 1.6, 6.5, up, Ease.at(t, 0.7 + i * 0.14, 0.9 + i * 0.14) * (1 - Ease.at(h, 0.6, 0.75)), t, i)
			local glow = Ease.at(t, 0.7 + i * 0.14, 1.1 + i * 0.14) * (1 - Ease.at(h, 0.5, 0.9))
			d:disc(CFrame.new(at + UP * 0.12), safe * glow, GOLD, 0.24 * glow)
			d:ring(CFrame.new(at + UP * 0.16), safe * glow, 0.4, CORE, glow)
		end
		if h < 0 or h > 1.1 then
			return
		end
		local n = if d.low then 12 else 34
		for i = 1, n do
			local a, r = i * 2.4, 6 + 38 * math.sqrt(i / n)
			local at = c.root.Position + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
			local open = true
			for _, s in c.spots do
				open = open and (Vector3.new(s.X, at.Y, s.Z) - at).Magnitude > safe
			end
			if open then
				tongue(d, c, at, 2.8, 8 + 4 * Ease.rand(i), Ease.at(h, r * 0.005, 0.7 + r * 0.007), t, i)
			end
		end
		S.wave(d, c.root * CFrame.new(0, 0.2, 0), Ease.at(h, 0, 0.7), 4, 50, 5, GOLD, 1, ROSE)
	end,
	cues = { { 0.7, "sound", "candlehorn.light" }, { "hit", "sound", "fire.roar" }, { "hit", "shake", 0.7 }, { "hit", "split", 0.4 } },
}

-- ───── Lights Out ─────
-- 0.0 the world goes dark; it walks out of the black with eight flames on its head
-- 0.5 it puts them out, one by one. 1.1 it bows and lays the last flame on the floor
-- 1.2 the flame runs in a circle and wakes eight tall candles. 1.65 they all lean in
-- 1.9 every light goes out. 2.0 it stamps
local BIG = 4
local START = 23
local ROUND = 17
local TALL = { 11, 14, 10, 13, 15, 10, 13, 11 }

local function lightsOut(d: D, t: number, c: any)
	local f = Steps.stage(c)
	local mid = f.Position
	local seed = f * Vector3.new(0, 0, ROUND)
	-- the last flame comes down from the antler to the floor
	local down = Ease.at(t, 1.04, 1.18)
	if t > 1.02 and down < 1 then
		local from = c.bone("WickL4").Position
		loose(d, c, from, from + UP * 2, seed + UP * 7, seed, down, 2)
	end
	local out = Ease.at(t, 1.9, 1.93)
	local run = Ease.at(t, 1.18, 1.6)
	if run > 0 and out < 1 then
		-- it runs both ways round
		local n = if d.low then 10 else 26
		for i = 0, n do
			local x = i / n
			local own = Ease.at(run, x * 0.9, x * 0.9 + 0.1)
			if own > 0 then
				for _, side in { -1, 1 } do
					local a = math.pi * 0.5 + side * x * math.pi
					local at = f * Vector3.new(math.cos(a) * ROUND, 0, math.sin(a) * ROUND)
					local head = Ease.bump(Ease.at(run, x * 0.9, x * 0.9 + 0.2))
					d:ball(at + UP * (0.5 + head * 0.7), Vector3.new(1.5, 1.2 + 3.4 * head + 0.5 * math.sin(t * 20 + i), 1.5), if i % 2 == 0 then GOLD else FLAME, 1 - out)
				end
			end
		end
	end
	if t > 1.08 and t < 2.32 then
		local gather = Ease.smooth(Ease.at(t, 1.6, 1.88))
		local top = mid + UP * 12
		for i = 1, 8 do
			local a = math.pi * 0.5 + (i - 0.5) / 8 * 2 * math.pi
			local off = math.abs(((i - 0.5) / 8 + 0.5) % 1 - 0.5) * 2
			local at = f * Vector3.new(math.cos(a) * ROUND, 0, math.sin(a) * ROUND)
			local up = Ease.outQuint(Ease.at(t, 1.08 + 0.02 * i, 1.42 + 0.02 * i)) * (1 - Ease.at(t, 2.02, 2.3) ^ 2)
			local lit = Ease.at(run, off * 0.9, off * 0.9 + 0.1) * (1 - out)
			local inward = Vector3.new(mid.X - at.X, 0, mid.Z - at.Z).Unit
			pillar(d, c, at, 2.6, TALL[i], up, lit, t, i, inward * 1.1 * gather)
			-- and the fire goes to the middle
			if gather > 0 and out < 1 then
				local from = at + UP * (TALL[i] + 3)
				for k = 1, if d.low then 3 else 6 do
					local x = (k / 6 + t * 2.6) % 1 * gather
					local p = from:Lerp(top, x) + UP * 5 * math.sin(math.pi * x)
					d:ball(Draw.along(p, top - from), Vector3.new(1.3, 4.4, 1.3) * (0.4 + 0.6 * x), if k % 2 == 0 then GOLD else ROSE, 1 - out)
				end
			end
		end
		if gather > 0 and out < 1 then
			local r = 7.5 * gather * (1 + 0.08 * math.sin(t * 40)) * (1 - out)
			S.glob(d, c, top, r, ROSE, GOLD, CORE, 1)
			d:light(top, GOLD, 50, 3 * gather * (1 - out))
		end
	end
	-- nothing. Only smoke
	local h = t - 2
	if h < 0 then
		return
	end
	local grow = Ease.at(h, 0, 0.72)
	local flash = Ease.at(h, 0, 0.3)
	S.split(d, c, 3 * (1 - flash), 0.8 * (1 - flash), function(off, color, alpha)
		S.star(d, c, mid + UP * 9 + off, 46 * Ease.outQuint(math.min(1, flash * 1.8)), color, alpha, 0.15, 10, 0.045)
	end)
	-- one flame as tall as a tower, and eight that dance around it
	tongue(d, c, mid, 21, 46, grow, t, 1, nil, true)
	for i = 1, if d.low then 4 else 8 do
		local a = i / 8 * 2 * math.pi + h * 2.4
		local r = 11 + 3 * grow
		tongue(d, c, f * Vector3.new(math.cos(a) * r, 0, math.sin(a) * r), 6.5, 17 + 7 * Ease.rand(i), Ease.at(h, 0.012 * i, 0.66 + 0.02 * i), t, i + 3, Vector3.new(-math.sin(a), 0, math.cos(a)) * 0.35, true)
	end
	-- threads of light climb round the tower
	for strand = 0, if d.low then 0 else 2 do
		for k = 1, 9 do
			local x = k / 9
			local a = strand * 2.094 + x * 5 + h * 11
			local r = (13 - 8 * x) * (0.4 + 0.6 * Ease.outQuad(math.min(1, h * 4)))
			local y = x * 40 * Ease.outQuad(Ease.at(h, 0, 0.3))
			local alpha = 1 - Ease.at(h, 0.36, 0.62)
			if alpha > 0.03 then
				d:ball(Draw.along(f * Vector3.new(math.cos(a) * r, y, math.sin(a) * r), f:VectorToWorldSpace(Vector3.new(-math.sin(a), 0.7, math.cos(a)))), Vector3.new(0.9, 6.5, 0.9) * (1.1 - x * 0.6), if strand == 0 then CORE else GOLD, alpha)
			end
		end
	end
	crown(d, mid, h, 10, 11, 4, 0.8)
	for ring = 0, 1 do
		S.wave(d, CFrame.new(mid + UP * (0.4 + ring)), Ease.at(h, ring * 0.09, 0.6 + ring * 0.14), 8, 58, 6.5 - ring * 3, if ring == 0 then GOLD else ROSE, 1, if ring == 0 then ROSE else WINE)
	end
	d:sparks(mid + UP * 4, h, { n = 40, seed = 6, color = CORE, color2 = FLAME, speed = 58, spread = 0.36, gravity = 30, size = 0.7, long = 4, life = 1.1 })
	d:light(mid + UP * 14, GOLD, 80, 4.5 * (1 - Ease.at(h, 0.1, 0.8)))
	-- it goes back to being a candle flame, and then goes out
	local small = Ease.at(h, 0.62, 0.95)
	if small > 0 and small < 1 then
		tongue(d, c, mid + UP * 0.6, 1.8, 5, 0.3 + 0.7 * small, t, 2)
	end
	S.puffs(d, c, mid + UP * 3, h - 0.86, { n = 5, size = 3, spread = 2, rise = 8, life = 0.34, color = WISP, rim = WINE, seed = 2, alpha = 0.8 })
end

Candlehorn["candlehorn.ultimate"] = {
	length = 3.2,
	hit = 2,
	draw = lightsOut,
	cues = {
		{ 0, "sound", "candlehorn.dark" }, { 0.2, "sound", "candlehorn.step" }, { 0.42, "sound", "candlehorn.step" }, { 0.56, "sound", "candlehorn.snuff" }, { 1.18, "sound", "candlehorn.light" }, { 1.6, "sound", "fire.gather" }, { 1.9, "sound", "candlehorn.snuff" },
		{ "hit", "sound", "fire.roar" }, { "hit", "impact", 0.07 }, { "hit", "stop", 0.12 }, { "hit", "shake", 1 }, { "hit", "split", 1 }, { "hit", "flash", "FFF6D2" }, { "hit", "burst" },
	},
	scene = {
		beast = function(_t: number, c: any): (CFrame?, number)
			return Steps.stage(c) * CFrame.new(0, 0, START), BIG
		end,
		camera = function(t: number, c: any): (Vector3, Vector3, number, number)
			local f = Steps.stage(c)
			if t < 1.02 then
				-- it comes out of the dark at us, then we climb to the crown as the lights go out
				local x = Ease.smooth(Ease.at(t, 0, 0.5))
				local y = Ease.smooth(Ease.at(t, 0.48, 0.98))
				return (f * Vector3.new(-9, 5, -4 + 3 * x)):Lerp(f * Vector3.new(-6, 17, 1), y), (f * Vector3.new(0, 14 + x, START - 4)):Lerp(f * Vector3.new(0, 20, START - 5), y), 58 - 10 * x + 4 * y, 6 - 6 * y
			elseif t < 1.2 then
				-- down with the last flame
				local x = Ease.smooth(Ease.at(t, 1.02, 1.18))
				return f * Vector3.new(-13, 9 - 3 * x, 0), (f * Vector3.new(0, 12, START - 7)):Lerp(f * Vector3.new(0, 2, ROUND - 2), x), 56, 4
			elseif t < 1.62 then
				-- from high up, turning with the fire
				local x = Ease.at(t, 1.2, 1.62)
				local a = math.rad(-118 + 34 * x)
				return f * Vector3.new(math.cos(a) * 25, 31 - 7 * x, math.sin(a) * 25), f * Vector3.new(0, 3 + 2 * x, 3), 66, -6 + 8 * x
			elseif t < 2 then
				-- low, between the enemies, looking up at it
				local x = Ease.smooth(Ease.at(t, 1.62, 1.9))
				return f * Vector3.new(1.5 - 3 * x, 3.2, -26 + 2 * x), f * Vector3.new(0, 11 + x, 6), 68 - 4 * x, 5
			end
			-- from behind it: the stag black against the tower. When the fire is gone it looks back at us
			local out = Ease.outQuint(Ease.at(t, 2, 2.5))
			local drift = Ease.smooth(Ease.at(t, 2.3, 3.2))
			return (f * Vector3.new(-14, 4, 39)):Lerp(f * Vector3.new(-17 + 2 * drift, 6 + 4 * drift, 45 - 3 * drift), out), (f * Vector3.new(0, 15, 6)):Lerp(f * Vector3.new(-1 + 2 * drift, 14.5, 10 + 6 * drift), out), 74 - 14 * drift, 6 - 6 * out
		end,
		dim = function(t: number): number
			local dark = 0.8 + 0.16 * Steps.span(t, 1.88, 1.91, 1.98, 2)
			return dark * (1 - Ease.at(t, 1.98, 2.02)) + 0.45 * Steps.span(t, 2.45, 2.75, 3, 3.2)
		end,
	},
}

return Candlehorn
