--!strict
-- Tollwing's attacks: Toll, Three Strokes and Midnight, and the three it uses as a wild beast.
-- It never bites. It rings, and what is in front of the bell stops being there.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local G = require(script.Parent.Grimfx)
local Ease, Draw = Kit.Ease, Kit.Draw
type D = Kit.Draw

local hex = Color3.fromHex
local HOT, PALE, GOLD, DEEP, IRON = hex("FFF1D2"), hex("FFD08A"), hex("D8862A"), hex("4E2A10"), hex("3B3531")
local TONE: G.Blow = { hot = HOT, light = PALE, main = GOLD, deep = DEEP }
local UP = Vector3.new(0, 1, 0)

-- ───── the look of a sound ─────
-- a round note that flies: rings one behind the other, the first one hard, with the shape of the blow still in it
local function note(d: D, at: Vector3, dir: Vector3, r: number, alpha: number, t: number)
	local cf = Draw.along(at, dir)
	for k = 0, if d.low then 1 else 3 do
		local back = cf * CFrame.new(0, -0.9 * k * r * 0.5, 0)
		d:ring(back, r * (1 - 0.13 * k), r * (0.34 - 0.07 * k), if k == 0 then HOT elseif k == 1 then PALE else GOLD, alpha * (1 - 0.2 * k))
	end
	for i = 1, if d.low then 4 else 8 do
		local a = i / 8 * 6.283 + t * 5
		d:ball(cf * CFrame.new(math.cos(a) * r * 1.12, -0.3, math.sin(a) * r * 1.12) * CFrame.Angles(0, -a, 0), Vector3.new(0.12 * r, 0.9 * r, 0.12 * r), GOLD, alpha * 0.9)
	end
end

-- a wall of sound over the ground: a hard edge, and thin bars that stand up in it like the strokes of a sound picture
local function wall(d: D, floor: CFrame, h: number, life: number, range: number, angle: number, high: number, seed: number)
	local x = h / life
	if x <= 0 or x >= 1 then
		return
	end
	local r = 2 + (range - 2) * Ease.outQuad(x)
	local fade = 1 - x * x
	S.wave(d, floor, x, 2, range, 1.7, HOT, 1, GOLD, angle)
	S.wave(d, floor * CFrame.new(0, high * 0.55, 0), math.max(0, x - 0.05), 2, range * 0.94, 0.8, PALE, 0.9, DEEP, angle * 0.94)
	local n = math.ceil(angle / (if d.low then 11 else 5.5))
	for i = 1, n do
		local a = math.rad(angle * ((i - 0.5) / n - 0.5))
		local k = 0.35 + 0.65 * math.abs(math.sin(i * 1.7 + seed + h * 22)) 
		local tall = high * k * fade
		d:box(floor * CFrame.Angles(0, a, 0) * CFrame.new(0, tall * 0.5, -r), Vector3.new(0.24, tall, 0.12), if i % 3 == 0 then HOT else GOLD, fade)
	end
end

-- the floor remembers: hair cracks that hum, in rings
local function hum(d: D, floor: CFrame, t: number, r: number, stay: number)
	local on = Ease.outCubic(Ease.at(t, 0, 0.2)) * (1 - Ease.at(t, stay * 0.6, stay))
	if on <= 0.02 then
		return
	end
	S.cracks(d, floor.Position + UP * 0.05, r, if d.low then 6 else 11, math.min(1, t * 7), DEEP, GOLD, on, 4)
	for k = 1, 3 do
		local own = (t * 0.5 + k / 3) % 1
		d:ring(floor * CFrame.new(0, 0.09, 0), r * own, 0.16 * (1 - own) + 0.05, PALE, 0.8 * on * (1 - own))
	end
end

local Tollwing = {}
Tollwing["tollwing.fight"] = { move = G.prowl({ beat = 0.95, near = 7, far = 13, high = 2.6, bank = 34, look = false }), clip = "walk" }

-- ───── Toll ─────
Tollwing["tollwing.basic"] = {
	length = function(c: any): number
		return c.hit + 0.7
	end,
	draw = function(d: D, t: number, c: any)
		local begin = c.hit * 0.42
		local from: Vector3 = c.socket("Rim").Position
		local at = S.chest(c.target())
		local way = at - from
		local dir = if way.Magnitude < 0.2 then c.root.LookVector else way.Unit
		-- the bell swings up: air is pulled in under the rim
		if t < begin then
			S.rush(d, c, from, t / begin, 4, 0.5, 9, GOLD, 0.8, 2)
		elseif t < c.hit then
			local x = (t - begin) / (c.hit - begin)
			note(d, from:Lerp(at, x), dir, 1 + 0.9 * x, math.min(1, x * 6), t)
		end
		local b = t - begin
		if b >= 0 and b < 0.3 then
			for k = 0, 1 do
				local x = Ease.at(b, 0.05 * k, 0.24 + 0.05 * k)
				d:ring(Draw.along(from, dir), 1.3 + 2.8 * Ease.outCubic(x), 0.5 * (1 - x), if k == 0 then HOT else GOLD, 1 - x)
			end
		end
		local h = t - c.hit
		if h >= 0 then
			G.blow(d, c, at, dir, h, 5.4, TONE, c.seed or 1)
			for k = 0, 2 do
				local x = Ease.at(h, 0.05 * k, 0.32 + 0.06 * k)
				d:ring(Draw.along(at + dir * (0.4 + 1.8 * x), dir), 1.6 + 3.2 * Ease.outCubic(x), 0.7 * (1 - x), if k == 0 then HOT else GOLD, 1 - x)
			end
		end
	end,
	cues = { { 0.02, "sound", "tollwing.wings" }, { 0.1, "sound", "tollwing.toll" }, { "hit", "sound", "tollwing.ring" }, { "hit", "shake", 0.2 }, { "hit", "split", 0.2 }, { "hit", "burst" } },
}

-- ───── Three Strokes ─────
local function strokes(d: D, t: number, c: any)
	local n = c.attack.count or 3
	local range, angle = c.attack.range or 18, c.attack.angle or 100
	local from = c.root.Position
	local dir = Steps.toward(c, c.to)
	local floor = Steps.facing(Vector3.new(from.X, S.ground(c, from, 0.12).Y, from.Z), from + dir, c.root)
	if t < c.hit then
		local x = Ease.at(t, 0, c.hit * 0.92)
		local rim: Vector3 = c.socket("Rim").Position
		S.rush(d, c, rim, x, 6, 0.6, 12, GOLD, 0.9 * x, 3)
		d:ring(floor, range * 0.5 * (1 - x) + 1.4, 0.12 + 0.2 * x, GOLD, 0.8 * x)
		d:light(rim, GOLD, 16, 1.8 * x)
	end
	for i = 1, n do
		local h = t - G.lands(c, i)
		if h >= 0 and h < 0.8 then
			local big = if i == n then 1.35 else 0.86 + 0.1 * i
			wall(d, floor * CFrame.Angles(0, math.rad((if i % 2 == 0 then 7 else -7) * (if i == n then 0 else 1)), 0), h, 0.52, range, angle, 4.6 * big, i * 2.3)
			local rim: Vector3 = c.socket("Rim").Position
			for k = 0, 2 do
				local x = Ease.at(h, k * 0.045, 0.3 + k * 0.045)
				d:ring(Draw.along(rim + dir * (0.6 + 3 * x), dir * 1.4 - UP * 0.3), (0.9 + 3.2 * Ease.outQuad(x)) * big, 0.6 * (1 - x) * big, if k == 0 then HOT else GOLD, 1 - x * x)
			end
			S.star(d, c, rim + dir * 0.5, 4.4 * big * (1 - Ease.at(h, 0, 0.14)), HOT, 1, i, 8, 0.1, GOLD)
			d:sparks(floor.Position + dir * range * 0.45 + UP * 0.4, h, { n = if i == n then 16 else 8, seed = i * 5, color = PALE, color2 = GOLD, up = UP + dir * 0.7, speed = 17 * big, spread = 0.8, gravity = 30, size = 0.24, long = 4, life = 0.5 })
			d:light(rim + dir * 4, GOLD, 24 * big, 2.6 * (1 - Ease.at(h, 0, 0.32)))
		end
	end
	hum(d, floor * CFrame.new(0, 0, -range * 0.45), t - S.last(c), range * 0.42, 1)
end
local function strokesEnd(c: any): number
	return S.last(c) + 1
end
Tollwing["tollwing.special"] = { length = strokesEnd, draw = strokes, cues = { { 0.1, "sound", "tollwing.wings" }, { "each", "sound", "tollwing.screech" }, { "each", "shake", 0.24 }, { "last", "split", 0.4 }, { "last", "sound", "tollwing.toll" } } }

-- ───── Midnight ─────
-- 0.00 up, 0.30 over them, 0.52 down on them like the bell that it is, 0.70 the clapper strikes, 1.50 over
local HIT, OVER, DOWN = 0.7, 1.5, 0.52
local BIG = 2.7
local function dive(t: number, c: any): (CFrame, number)
	local from: Vector3 = (c.home or c.root).Position
	local to = Vector3.new(c.to.X, from.Y, c.to.Z)
	local dir = Steps.toward(c, c.to)
	local over = Ease.smooth(Ease.at(t, 0.06, 0.36))
	local at = from:Lerp(to, over) + UP * 17 * Ease.outCubic(Ease.at(t, 0.04, 0.34)) * (1 - Ease.inCubic(Ease.at(t, 0.38, DOWN)))
	local size = 0.7 + (BIG - 0.7) * Ease.smooth(Ease.at(t, 0.1, 0.42))
	size += (0.7 - size) * Ease.smooth(Ease.at(t, 1.18, OVER))
	local back = Ease.smooth(Ease.at(t, 1.16, OVER))
	return Steps.facing(at:Lerp(from, back) + UP * 6 * Ease.bump(back), at + dir * 9, c.root), size
end
local function knell(d: D, c: any, mid: Vector3, h: number, r: number)
	if h < 0 or h > 1.2 then
		return
	end
	local floor = CFrame.new(mid.X, S.ground(c, mid, 0.12).Y, mid.Z)
	-- three rings, each one higher and thinner than the last
	for k = 0, 2 do
		local x = Ease.at(h, 0.09 * k, 0.42 + 0.12 * k)
		if x > 0 and x < 1 then
			S.wave(d, floor * CFrame.new(0, 0.1 + 1.6 * k, 0), x, 2, r * (1.2 - 0.12 * k), 2.6 - 0.6 * k, if k == 0 then HOT else PALE, 1, if k == 0 then GOLD else DEEP)
			d:wall(floor * CFrame.new(0, 0.2, 0), 2 + (r * 1.15 - 2) * Ease.outCubic(x), (1.6 - 0.4 * k) * (1 - x), GOLD, 0.5 * (1 - x))
		end
	end
	local n = if d.low then 16 else 44
	local x = Ease.at(h, 0, 0.62)
	for i = 1, n do
		local a = i / n * 6.283
		local tall = (2 + 11 * math.abs(math.sin(i * 0.857 + h * 26)) ^ 2) * (1 - x) ^ 0.8
		local far = 2.4 + (r * 0.98 - 2.4) * Ease.outCubic(x)
		d:box(floor * CFrame.Angles(0, a, 0) * CFrame.new(0, tall * 0.5, -far), Vector3.new(0.26, tall, 0.16), if i % 4 == 0 then HOT elseif i % 4 == 2 then PALE else GOLD, 1 - x)
	end
	G.blow(d, c, mid + UP * 2.4, UP, h, 7, TONE, 3)
	if h < 0.14 then
		d:emit("roll", floor, Vector3.new(r * 0.6, 0.3, r * 0.6), 1.1, 1.6)
	end
end
Tollwing["tollwing.ultimate"] = {
	hit = HIT,
	length = OVER,
	scene = {
		beast = dive,
		dim = function(t: number): number
			return 0.3 * Ease.at(t, 0, 0.3) * (1 - Ease.at(t, HIT, HIT + 0.2))
		end,
		tint = function(t: number): (Color3, number)
			return GOLD, 0.26 * (1 - Ease.at(t, HIT, HIT + 0.4)) * (if t >= HIT then 1 else 0)
		end,
	},
	draw = function(d: D, t: number, c: any)
		local mid: Vector3 = c.to
		local floor = CFrame.new(mid.X, S.ground(c, mid, 0.1).Y, mid.Z)
		-- the shadow of a bell
		if t < DOWN then
			local x = Ease.at(t, 0.14, DOWN)
			d:disc(floor, 4.4 * Ease.outQuad(x), IRON, 0.7 * x)
			d:ring(floor * CFrame.new(0, 0.04, 0), 9 - 4.4 * x, 0.24, GOLD, x)
		end
		-- lands: stone dust all around the rim
		local l = t - DOWN
		if l >= 0 and l < 0.12 then
			d:emit("dust", floor, Vector3.new(7, 0.3, 7), 1.5, 2.4)
		end
		if l >= 0 and l < 0.7 then
			S.wave(d, floor, Ease.at(l, 0, 0.3), 3, 9, 1.4, PALE, 0.8, DEEP)
			G.rubble(d, floor.Position, l, 9, 0.8, 12, 2, GOLD)
		end
		-- under the bell it gets very bright, and then it strikes
		local wait = Ease.at(t, DOWN, HIT) * (1 - Ease.at(t, HIT, HIT + 0.1))
		if wait > 0 then
			d:disc(floor * CFrame.new(0, 0.05, 0), 4.2, HOT, wait)
			d:light(floor.Position + UP * 2, PALE, 30, 3 * wait)
		end
		knell(d, c, mid, t - HIT, c.attack.radius and math.min(c.attack.radius, 24) or 20)
	end,
	stay = 3,
	after = function(d: D, t: number, c: any)
		hum(d, S.ground(c, c.to, 0.06), t, 11, 3)
	end,
	cues = { { 0.02, "sound", "tollwing.wings" }, { DOWN, "sound", "tollwing.cry" }, { DOWN, "shake", 0.35 }, { "hit", "sound", "tollwing.knell" }, { "hit", "shake", 0.6 }, { "hit", "stop", 0.05 }, { "hit", "split", 0.6 } },
}

-- ───── wild ─────
Tollwing["tollwing.wild1"] = {
	length = function(c: any): number
		return c.hit + 1
	end,
	draw = function(d: D, t: number, c: any)
		for i = 1, #c.hits do
			local h = S.hit(c, i)
			local r = c.attack.radius or 6
			if t < h.t then
				local x = Ease.at(t, 0, h.t)
				local from: Vector3 = c.socket("Rim").Position
				note(d, from:Lerp(S.chest(h.at), x * x), h.at - from, 1 + 1.2 * x, math.min(1, x * 5), t)
			else
				local own = t - h.t
				knell(d, c, h.at, own * 1.3, r)
			end
		end
	end,
	cues = { { 0.1, "sound", "tollwing.toll" }, { "each", "sound", "tollwing.ring" }, { "each", "shake", 0.3 } },
}
Tollwing["tollwing.wild2"] = { length = strokesEnd, draw = strokes, cues = { { 0.1, "sound", "tollwing.wings" }, { "each", "sound", "tollwing.screech" }, { "each", "shake", 0.26 } } }
Tollwing["tollwing.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.3
	end,
	draw = function(d: D, t: number, c: any)
		local at = S.hit(c, 1).at
		local r = c.attack.radius or 9
		if t < c.hit then
			local x = Ease.at(t, 0, c.hit)
			S.rush(d, c, S.chest(c.root.Position), x, r, 1, 16, GOLD, 0.9 * x, 5)
			d:light(c.root.Position + UP * 4, GOLD, 26, 2.2 * x)
			return
		end
		knell(d, c, at, t - c.hit, r)
		hum(d, S.ground(c, at, 0.06), t - c.hit, r * 0.8, 1.2)
	end,
	cues = { { 0.1, "sound", "tollwing.cry" }, { "hit", "sound", "tollwing.knell" }, { "hit", "shake", 0.6 }, { "hit", "split", 0.4 } },
}

return Tollwing
