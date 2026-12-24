--!strict
-- Hivecrown: whatever it does is done by many small mouths. It is never where you just looked, and twice it comes down with its
-- sting first. In the wild it also empties itself over a whole row, throws an egg and sows a garden. What it leaves behind has
-- six sides. The ultimate is Only One Fly.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Devil = require(ReplicatedStorage.Shared.Looks.Devil)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local Ease, Draw = Kit.Ease, Kit.Draw
type D = Kit.Draw

local hex = Color3.fromHex
local LIME, ACID, MOSS, RIM, POOL = hex("E2FF96"), hex("A2DE34"), hex("5E9E22"), hex("4C7A1F"), hex("22380F")
local BLACK, SHELL, PLATE, BONE = hex("0E1211"), hex("1D2824"), hex("2F4A41"), hex("D8CDB2")
local UP = Vector3.new(0, 1, 0)
local HALF, TAU, SIDE = math.pi / 2, 2 * math.pi, math.sqrt(3) / 2

-- colours for soft things, hottest first. These tables never change: painters know them by their address
local ROT: { Color3 } = { hex("E2FF96"), hex("A2DE34"), hex("3F6B1A") }
local BILE: { Color3 } = { hex("B4E644"), hex("5E9E22"), hex("1A3212") }
local MURK: { Color3 } = { hex("6E9A34"), hex("33521C"), hex("0F1A0C") }
local SMOKE: { Color3 } = { hex("1C2A18"), hex("0E1510"), hex("060907") }
local SOOT: { Color3 } = { hex("141A12"), hex("0A0E0A"), hex("050705") }
local HONEY: { Color3 } = { hex("FFE9A0"), hex("E0A63A"), hex("6B4A12") }
local TAIL, MIDDLE, SPIN, FULL = { 1, 0.7, 0.3, 0 }, { 0, 1, 1, 0 }, { 0, 0.95, 0.8, 0 }, { 0.6, 1, 1, 0.5 }

-- when and where blow i of an attack comes. (The game's own list of hits has one line for every enemy that is struck.)
local function blow(c: any, i: number): { t: number, at: Vector3 }
	return { t = c.hit + (i - 1) * (c.attack.gap or 0), at = c.spots and c.spots[i] or c.to }
end

local function flat(v: Vector3, spare: Vector3): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude < 0.1 then spare else f.Unit
end

-- one fly: a black body, and on every third a light. p: where it is, q: where it will be in a moment
local function fly(d: D, p: Vector3, q: Vector3, size: number, lit: boolean)
	local gap = q - p
	local cf = if gap.Magnitude > 1e-3 then CFrame.lookAt(p, q) else CFrame.new(p)
	d:box(cf, Vector3.new(size * 0.62, size * 0.5, size * 1.35), BLACK, 1, "smooth")
	if lit then
		d:box(cf * CFrame.new(0, size * 0.08, size * 0.52), Vector3.new(size * 0.56, size * 0.46, size * 0.6), ACID, 1)
	end
end

-- a soft band through four points it really touches
local function through(d: D, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, w0: number, w1: number, colors: { Color3 }, fade: { number }, alpha: number, look: string)
	d:lick(p0, (p0 * -5 + p1 * 18 - p2 * 9 + p3 * 2) / 6, (p0 * 2 - p1 * 9 + p2 * 18 - p3 * 5) / 6, p3, w0, w1, colors, fade, alpha, look)
end

-- a river of flies along any way. from and to: the part of the way that is full of them
type River = { n: number, seed: number, size: number, w0: number, w1: number, speed: number, from: number?, to: number?, glow: number?, dark: number? }
local function river(d: D, f: (number) -> Vector3, t: number, o: River)
	local from, to = o.from or 0, o.to or 1
	if to - from < 0.02 then
		return
	end
	local function at(x: number): Vector3
		return f(from + (to - from) * x)
	end
	local gap = at(1) - at(0)
	local dir = if gap.Magnitude < 0.1 then UP else gap.Unit
	local right = flat(dir:Cross(UP), Vector3.xAxis)
	local top = right:Cross(dir)
	local w0, w1 = Ease.lerp(o.w0, o.w1, from), Ease.lerp(o.w0, o.w1, to)
	local p0, p1, p2, p3 = at(0), at(1 / 3), at(2 / 3), at(1)
	through(d, p0, p1, p2, p3, w0 * 3.6, w1 * 3.6, SMOKE, FULL, o.dark or 0.9, "dark")
	through(d, p0, p1, p2, p3, w0 * 0.8, w1 * 0.8, BILE, SPIN, o.glow or 0.6, "soft")
	for i = 1, if d.low then math.ceil(o.n / 2) else o.n do
		local a, b = Ease.rand(o.seed + i * 7), Ease.rand(o.seed + i * 13)
		local x = (i / o.n + t * o.speed * (0.8 + 0.4 * a)) % 1
		local turn = i * 2.4 + t * (5 + 4 * b) * (if i % 2 == 0 then 1 else -1)
		local r = Ease.lerp(w0, w1, x) * (0.2 + 0.5 * b)
		local out = right * math.cos(turn) * r + top * math.sin(turn) * r
		local p = at(x) + out
		fly(d, p, at(math.min(1, x + 0.03)) + out, o.size * (0.6 + 0.7 * a), i % 3 == 0)
	end
end

-- flies all round a place, like a ball of them
local function whirl(d: D, at: Vector3, r: number, t: number, n: number, size: number, seed: number, speed: number, tall: number?)
	for i = 1, if d.low then math.ceil(n / 2) else n do
		local a, b, e = Ease.rand(seed + i * 7), Ease.rand(seed + i * 13), Ease.rand(seed + i * 29)
		local high = b * 2 - 1
		local out = math.sqrt(1 - high * high)
		local way = speed * (0.7 + 0.6 * a) * (if i % 4 == 0 then -1 else 1)
		local far = r * (0.72 + 0.34 * e + 0.07 * math.sin(t * 9 * (1 + a) + i))
		local function on(q: number): Vector3
			local turn = i * 2.39996 + q * way
			return at + Vector3.new(math.cos(turn) * out * far, high * far * (tall or 1), math.sin(turn) * out * far)
		end
		fly(d, on(t), on(t + 0.04), size * (0.7 + 0.6 * a), i % 3 == 0)
	end
end

-- what flies when something of his bursts: cells out of the comb, drops, and pieces of black shell
type Bits = { n: number, seed: number, speed: number, up: number, size: number, life: number, fall: number, way: Vector3?, floor: number? }
local function bits(d: D, at: Vector3, h: number, o: Bits)
	if h < 0 then
		return
	end
	for i = 1, if d.low then math.ceil(o.n / 2) else o.n do
		local a, b, e = Ease.rand(o.seed + i * 7), Ease.rand(o.seed + i * 13), Ease.rand(o.seed + i * 29)
		local life = o.life * (0.6 + 0.5 * a)
		if h < life then
			local x = h / life
			local turn = (i + a) / o.n * TAU
			local v = (Vector3.new(math.cos(turn), (e - 0.3) * 0.8, math.sin(turn)) + (o.way or Vector3.zero) * 1.2) * o.speed * (0.5 + 0.6 * b)
			local rise = o.up * (0.6 + 0.6 * e)
			local p = at + v * h * (1 - 0.35 * x) + UP * (rise * h - o.fall * h * h * 0.5)
			local floor = o.floor or -1e9
			p = Vector3.new(p.X, math.max(p.Y, floor + 0.2), p.Z)
			local size = o.size * (0.4 + 0.8 * e) * (1 - x * x * x)
			local cf = CFrame.new(p) * CFrame.Angles(h * 7 * a + i, h * 6 * b, i * 2)
			local kind = i % 5
			if kind == 0 then
				Devil.comb(d, cf, size, size * 0.8, BLACK, 1, "smooth")
				Devil.comb(d, cf, size * 0.62, size * 0.88, ACID, 1)
			elseif kind < 3 then
				local way = v + UP * (rise - o.fall * h)
				d:ball(Draw.along(p, if way.Magnitude < 0.1 then UP else way.Unit), Vector3.new(size * 0.36, size * 0.95, size * 0.36), if kind == 1 then ACID else LIME, 1)
			else
				d:box(cf, Vector3.new(size * 1.3, size * 0.26, size * 0.9), SHELL, 1, "smooth")
				d:box(cf * CFrame.new(0, -size * 0.12, 0), Vector3.new(size * 1.0, size * 0.12, size * 0.66), RIM, 1)
			end
		end
	end
end

-- a shock with six sides that runs outward
local function shock(d: D, cf: CFrame, x: number, r0: number, r1: number, wide: number, alpha: number)
	if x <= 0 or x >= 1 then
		return
	end
	local r = Ease.lerp(r0, r1, Ease.outQuint(x))
	local w = wide * (1 - x) ^ 0.8
	Devil.comb6(d, cf, r, math.max(0.08, w * 0.13), 0.14, ACID, alpha * (1 - x) ^ 0.7)
	Devil.comb6(d, cf * CFrame.new(0, -0.04, 0), math.max(0.2, r - w * 0.6), w, 0.06, MOSS, 0.42 * alpha * (1 - x))
	d:emit("mist", cf * CFrame.new(0, 0.6, 0), Vector3.new(r * 1.5, 0.2, r * 1.5), math.max(1, r1 / 9), 0.8 * alpha * (1 - x), MURK)
end

-- a cell that has opened in the ground: broken plates stand round it, and it is full
local function pool(d: D, cf: CFrame, r: number, on: number, t: number, seed: number, plates: number)
	if on <= 0.03 then
		return
	end
	local wide = r * on
	local small = d.low or r < 5.2
	if small then -- one round plate under the six sides is enough
		d:post(cf, wide * 2.02, 0.16, BLACK, 1, "smooth")
		d:post(cf * CFrame.new(0, 0.05, 0), wide * 1.76, 0.16, POOL, 1)
	else
		Devil.comb(d, cf, wide * 1.14, 0.16, BLACK, 1, "smooth")
		Devil.comb(d, cf * CFrame.new(0, 0.05, 0), wide * 0.94, 0.16, POOL, 1)
	end
	Devil.comb6(d, cf * CFrame.new(0, 0.14, 0), wide * 0.98, 0.08 + r * 0.016, 0.12, ACID, math.min(1, on))
	local n = if d.low then math.ceil(plates / 2) else plates
	for i = 1, n do
		local a, b = Ease.rand(seed + i * 4.1), Ease.rand(seed + i * 6.3)
		local size = r * (0.44 + 0.2 * b) * on
		local own = cf * CFrame.Angles(0, (i + 0.4 * a) / n * TAU, 0) * CFrame.new(0, r * (0.08 + 0.08 * b) * on, -wide * 1.1) * CFrame.Angles(math.rad((24 + 26 * b) * on), (a - 0.5) * 0.7, (b - 0.5) * 0.3)
		d:box(own, Vector3.new(size, r * 0.11, size * 0.8), SHELL, 1, "slate")
	end
	for i = 1, if small then 1 else 3 do
		local x = (t * (0.7 + 0.4 * Ease.rand(seed + i)) + Ease.rand(seed + i * 9)) % 1
		local swell = r * (0.2 + 0.12 * Ease.rand(seed + i * 5)) * Ease.outQuad(math.min(1, x / 0.8)) * (if x > 0.8 then 0 else 1) * on
		if swell > 0.08 then
			local turn = i * 2.4 + seed
			local p = cf * CFrame.new(math.cos(turn) * wide * 0.42, 0.1, math.sin(turn) * wide * 0.42)
			d:ball(p, swell * 2, RIM, 1, "smooth")
			d:ball(p * CFrame.new(swell * 0.4, swell * 0.7, -swell * 0.4), swell * 0.34, LIME, 1)
		end
	end
	d:light(cf.Position + UP * r * 0.5, ACID, math.min(60, r * 3.6), 0.9 * math.min(1, on))
end

-- three claws through the air, as this player sees them. side: 1 from the upper left, -1 from the upper right
local function gash(d: D, at: Vector3, eye: CFrame, h: number, long: number, side: number)
	local fade = 1 - Ease.at(h, 0.09, 0.3)
	if h < 0 or fade <= 0.02 then
		return
	end
	local right, up = eye.RightVector * side, eye.UpVector
	local tip, foot = Ease.outQuint(Ease.at(h, 0, 0.1)), 0.75 * Ease.at(h, 0.08, 0.3)
	for i = -1, 1 do
		local off = (right * 0.5 + up * 0.86) * i * long * 0.16
		local a = at - right * long * 0.6 + up * long * 0.55 + off
		local b = at + right * long * 0.6 - up * long * 0.5 + off
		local bow = (right * 0.45 + up * 0.6) * long * 0.2
		local p, q = a:Lerp(b, foot), a:Lerp(b, tip)
		local wide = long * (if i == 0 then 0.13 else 0.095)
		d:lick(p, p:Lerp(q, 0.33) + bow, p:Lerp(q, 0.66) + bow, q, wide * 1.4, wide * 4, SMOKE, MIDDLE, fade, "dark")
		d:lick(p, p:Lerp(q, 0.33) + bow, p:Lerp(q, 0.66) + bow, q, wide * 0.24, wide, BILE, MIDDLE, fade, "soft")
	end
end

-- acid that is thrown up out of a place
local function geyser(d: D, at: Vector3, tall: number, wide: number, on: number, t: number, seed: number, n: number)
	if on <= 0.03 then
		return
	end
	for i = 1, if d.low then math.ceil(n / 2) else n do
		local a = i * 2.2 + seed
		local foot = at + Vector3.new(math.cos(a), 0, math.sin(a)) * wide * 0.3
		local sway = Vector3.new(math.sin(t * 9 + i + seed), 0, math.cos(t * 8 + i)) * wide * 0.4
		local high = tall * (0.7 + 0.4 * Ease.rand(seed + i)) * on
		d:lick(foot, foot + UP * high * 0.33 + sway * 0.5, foot + UP * high * 0.66 - sway * 0.6, foot + UP * high + sway, wide * (0.55 + 0.3 * Ease.rand(seed + i * 3)) * on, wide * 0.12, if i % 3 == 0 then ROT else BILE, TAIL, math.min(1, on), "soft")
	end
	d:emit("spray", at + UP * 0.6, Vector3.new(wide * 0.7, 0.5, wide * 0.7), math.max(1, tall / 7), 1.4 * on, BILE)
end

local Swarm: { [string]: any } = {}

-- ───── between attacks ─────
-- he hangs in the air, quite still. Then he hangs somewhere else
local PLACES = { -52, 20, 62, -18, 40, -68, 28, -34 }
local function stalk(t: number, c: any): CFrame
	local beat = t / 1.25
	local k, x = math.floor(beat), Ease.outQuint(math.clamp((beat % 1) / 0.26, 0, 1))
	local turn = Ease.lerp(PLACES[(k - 1) % #PLACES + 1], PLACES[k % #PLACES + 1], x)
	return Steps.facing(Steps.beyond(c, turn, 12.5 + 1.6 * math.sin(k * 2.1)), c.target(), c.home)
end
Swarm["hivecrown.fight"] = { length = 1e9, clip = "walk", move = stalk }

-- ───── Here, There ─────
-- three times he is somewhere else before you have turned your head. Where he was, a shape of flies still stands for a moment
local HOPS = { { 0.12, 44, 15 }, { 0.26, -46, 13.5 }, { 0.4, 8, 8.6 } }
local function hops(c: any): { Vector3 }
	if not c.places then
		c.home = c.home or Steps.own(c)
		Steps.beyond(c, 0, 1)
		local out: Vector3 = c.out
		local to: Vector3 = c.to
		local list = { Steps.own(c).Position }
		local side = if (list[1] - to):Dot(out:Cross(UP)) > 0 then 1 else -1
		for i, one in HOPS do
			local dir = CFrame.Angles(0, math.rad(one[2] * side), 0):VectorToWorldSpace(out)
			list[i + 1] = Vector3.new(to.X, c.root.Y, to.Z) + dir * one[3]
		end
		c.places = list
	end
	return c.places
end
local function darts(t: number, c: any): CFrame?
	if t > c.hit + 0.46 then
		return nil
	end
	local list = hops(c)
	local at = list[1]
	for i, one in HOPS do
		if t >= one[1] then
			at = list[i]:Lerp(list[i + 1], Ease.outQuint(Ease.at(t, one[1], one[1] + 0.1)))
		end
	end
	return Steps.facing(at, c.to, Steps.own(c))
end
-- the shape he leaves: head, chest, arms and wings, all of them flies
local GHOST = {}
for i = 1, 20 do
	local a, b = Ease.rand(i * 3.7), Ease.rand(i * 8.3)
	GHOST[i] = if i <= 4 then Vector3.new((a - 0.5) * 1.8, 7.4 + b, -0.6) elseif i <= 11 then Vector3.new((a - 0.5) * 2.4, 3 + 4 * b, 0) else Vector3.new((if i % 2 == 0 then 1 else -1) * (1.4 + 3.6 * a), 3.6 + 4.6 * b * a, 1.2 * b)
end
Swarm["hivecrown.basic"] = {
	length = 1.2,
	move = darts,
	draw = function(d: D, t: number, c: any)
		local list = hops(c)
		local to: Vector3 = c.to
		for i, one in HOPS do
			local h = t - one[1]
			if h > 0 and h < 0.4 then
				local a, b = list[i], list[i + 1]
				local own = Steps.facing(a, to, CFrame.new(a))
				local x = h / 0.4
				local way = (b - a)
				for k, p in GHOST do
					if not d.low or k % 2 == 0 then
						local s = Ease.rand(i * 31 + k * 5)
						local loose = Vector3.new(math.sin(k * 2.4 + t * 9), math.cos(k * 1.7 + t * 7), math.sin(k + t * 8)) * 2.4 * x
						local at = own * p + loose + way * Ease.inQuad(math.clamp(x * 1.3 - 0.5 * s, 0, 1))
						fly(d, at, at + way * 0.1 + loose * 0.2, 0.5 * (1 - x * x) * (0.7 + 0.6 * s), k % 3 == 0)
					end
				end
				local fade = 1 - Ease.at(h, 0.04, 0.22)
				if fade > 0.02 then
					for k = 0, 1 do
						local p, q = a + UP * (2.6 + 3.2 * k), b + UP * (2.6 + 3.2 * k)
						d:lick(p, p:Lerp(q, 0.33) + UP * 0.8, p:Lerp(q, 0.66) + UP * 0.8, q, 1.4, 7.4, SMOKE, MIDDLE, fade, "dark")
						d:lick(p, p:Lerp(q, 0.33) + UP * 0.8, p:Lerp(q, 0.66) + UP * 0.8, q, 0.05, 0.7, BILE, MIDDLE, 0.8 * fade, "soft")
					end
				end
			end
		end
		local chest = S.chest(c.target()) + UP * 0.6
		local eye = S.eye(d, c)
		for i = 0, 1 do
			local h = t - c.hit - 0.18 * i
			if h >= 0 and h < 0.9 then
				local side = if i == 0 then 1 else -1
				gash(d, chest, eye, h, 11 + 2 * i, side)
				if h < 0.08 then
					d:emit("burst", chest, 1.5, 1.4, 1, ROT)
					d:emit("spray", chest, 1.4, 1.5, 2.4, BILE)
				end
				bits(d, chest, h, { n = 13, seed = 5 + 40 * i, speed = 17, up = 12, size = 0.75, life = 0.8, fall = 34, way = eye.RightVector * side * 0.8, floor = to.Y })
				shock(d, CFrame.new(to + UP * 0.16) * CFrame.Angles(0, 0.5 * i, 0), Ease.at(h, 0, 0.36), 1.4, 9 + 3 * i, 1.8, 1)
				d:light(chest, ACID, 24, 1.3 * (1 - Ease.at(h, 0, 0.4)))
			end
		end
		-- where the drops come down, the floor opens a little
		for i = 1, if d.low then 3 else 6 do
			local h = t - c.hit - 0.3 - 0.05 * i
			local on = Ease.back(Ease.at(h, 0, 0.1)) * (1 - Ease.inQuad(Ease.at(h, 0.16, 0.38)))
			if on > 0.03 then
				local a = i * 1.05 + 0.4
				local p = CFrame.new(to + Vector3.new(math.cos(a), 0, math.sin(a)) * (4 + 3.4 * Ease.rand(i * 3)) + UP * 0.14)
				local r = (0.6 + 0.7 * Ease.rand(i * 7)) * on
				Devil.comb(d, p, r * 1.3, 0.1, BLACK, 1, "smooth")
				Devil.comb(d, p * CFrame.new(0, 0.04, 0), r, 0.12, ACID, 1)
			end
		end
	end,
	cues = {
		{ 0.1, "sound", "beelzebub.wings" }, { 0.26, "sound", "beelzebub.buzz" }, { "hit", "sound", "any.slam" }, { "hit", "sound", "beelzebub.burst" }, { "hit", "shake", 0.45 }, { "hit", "split", 0.4 }, { "hit", "stop", 0.05 }, { "hit", "burst" },
		{ 0.68, "sound", "any.slam" }, { 0.68, "shake", 0.5 }, { 0.68, "split", 0.4 }, { 0.68, "burst" },
	},
}

-- ───── Black Breath ─────
-- a river of flies comes out of him and does not stop for anybody
Swarm["hivecrown.breath"] = {
	length = 1.9,
	move = Steps.behind(26, 64, 17, 0.8),
	draw = function(d: D, t: number, c: any)
		local mouth: Vector3 = c.socket("Mouth").Position
		local to: Vector3 = c.to
		if not c.line or t < c.hit * 0.7 then
			local me = (c.root :: CFrame).Position
			c.line = { dir = flat(to - Vector3.new(mouth.X, to.Y, mouth.Z), flat(to - me, Vector3.zAxis)), at = to }
		end
		local dir: Vector3 = c.line.dir
		local start, stop = c.line.at - dir * 6.5, c.line.at + dir * 11
		-- while he fills up, they come from all sides
		local fill = Ease.at(t, 0.06, c.hit - 0.06)
		if fill > 0 and fill < 1 then
			for i = 1, if d.low then 12 else 26 do
				local a, b = Ease.rand(i * 3), Ease.rand(i * 7)
				local x = Ease.inQuad(math.clamp(fill * 1.5 - 0.5 * a, 0, 1))
				if x > 0 and x < 1 then
					local out = Vector3.new(math.cos(i * 2.4 + 3 * x), 0.9 * b - 0.1, math.sin(i * 2.4 + 3 * x)) * 13 * (1 - x)
					fly(d, mouth + out, mouth + out * 0.8, 0.55 * (1 - 0.6 * x), i % 3 == 0)
				end
			end
			d:light(mouth, ACID, 16, 1.2 * fill)
		end
		local h = t - c.hit
		if h < 0 then
			return
		end
		-- where it strikes the ground runs along the line, and comes back
		local run = Ease.smooth(Ease.at(h, 0, 0.5)) * (1 - 0.35 * Ease.smooth(Ease.at(h, 0.5, 0.68)))
		local on = 1 - Ease.at(h, 0.62, 0.76)
		local spot = start:Lerp(stop, run) + UP * 1.2
		if on > 0 then
			local head = Ease.outQuad(Ease.at(h, 0, 0.09))
			local sag = UP * 2.2
			local function way(x: number): Vector3
				return mouth:Lerp(spot, x) + sag * math.sin(x * math.pi) + Vector3.new(math.sin(t * 21 + x * 7), math.cos(t * 17 + x * 6), 0) * 0.4 * x
			end
			river(d, way, t, { n = 84, seed = 3, size = 0.62, w0 = 1.6, w1 = 5.6, speed = 2.6, from = 0.98 * (1 - on), to = head, glow = 0.75, dark = 0.95 })
			d:light(mouth + dir * 2, ACID, 18, 1.2 * on)
			d:light(spot + UP * 2, ACID, 28, 1.4 * on)
			d:emit("burst", spot, Vector3.new(3, 1, 3), 1.6, 0.6 * on, BILE)
			d:emit("spray", spot, Vector3.new(4, 1, 4), 1.8, 1.6 * on, BILE)
			d:emit("soot", spot + UP * 1.5, Vector3.new(6, 2, 6), 2.2, 1.6 * on, SOOT)
			-- and from there it boils over the ground
			whirl(d, spot + UP * 0.6, 4.6, t, 26, 0.6, 9, 9, 0.5)
		end
		-- what it has eaten open
		for i = 1, 6 do
			local x = (i - 0.6) / 5.6
			local mine = 0.5 * math.acos(1 - 2 * math.clamp(x, 0, 1)) / math.pi
			local own = h - mine
			local open = Ease.back(Ease.at(own, 0, 0.16)) * (1 - Ease.inCubic(Ease.at(h, 0.86 + 0.03 * i, 1.12 + 0.03 * i)))
			if open > 0.03 then
				local off = dir:Cross(UP) * (if i % 2 == 0 then 1.5 else -1.5) * Ease.rand(i * 3)
				local p = start:Lerp(stop, x) + off + UP * 0.12
				pool(d, CFrame.new(p) * CFrame.Angles(0, i * 0.7, 0), 2 + 1.3 * Ease.rand(i * 5), open, t, i * 11, 5)
				if own < 0.5 then
					geyser(d, p, 7 + 4 * Ease.rand(i), 2.4, Ease.bump(Ease.at(own, 0, 0.5)), t, i, 2)
					bits(d, p + UP, own, { n = 6, seed = i * 17, speed = 13, up = 17, size = 0.85, life = 0.8, fall = 38, floor = to.Y })
				end
			end
		end
		d:emit("mist", CFrame.lookAt(start:Lerp(stop, 0.5) + UP, stop + UP), Vector3.new(7, 1, 17), 2.2, 1.6 * (1 - Ease.at(h, 0.8, 1.2)), MURK)
	end,
	cues = {
		{ 0.06, "sound", "beelzebub.swarm" }, { "hit", "sound", "beelzebub.roar" }, { "hit", "sound", "beelzebub.rot" }, { "hit", "shake", 0.6 }, { "hit", "split", 0.45 }, { "hit", "haze", 0.3 },
		{ 0.82, "shake", 0.5 }, { 0.98, "sound", "beelzebub.burst" }, { 0.98, "shake", 0.6 }, { 1.14, "shake", 0.6 }, { 1.24, "sound", "beelzebub.burst" },
	},
}

-- ───── The Egg ─────
-- rings of black shell with light in the joints. k: its size
local EGG = { { 0.5, -1.16 }, { 0.84, -0.7 }, { 1, -0.18 }, { 0.94, 0.36 }, { 0.72, 0.84 }, { 0.38, 1.2 } }
local function egg(d: D, cf: CFrame, k: number, glow: number)
	for i, ring in EGG do
		Devil.comb(d, cf * CFrame.new(0, ring[2] * k, 0) * CFrame.Angles(0, i * 0.2, 0), ring[1] * k, 0.44 * k, if i % 2 == 0 then SHELL else PLATE, 1, "smooth")
		if i < #EGG then
			Devil.comb(d, cf * CFrame.new(0, (ring[2] + EGG[i + 1][2]) * 0.5 * k, 0), math.max(ring[1], EGG[i + 1][1]) * 0.95 * k, 0.17 * k, MOSS:Lerp(ACID, 0.5 + 0.5 * glow), 1)
		end
	end
end
local function hatch(d: D, t: number, c: any)
	local to: Vector3 = c.to
	local ground = to + UP * 0.14
	local r = c.attack.radius or 11
	local h = t - c.hit
	local eye = S.eye(d, c)
	-- the mark on the ground
	local warn = Ease.at(t, 0.3, c.hit)
	if warn > 0 and h < 0 then
		local own = CFrame.new(ground) * CFrame.Angles(0, 0.6 * (1 - warn), 0)
		Devil.comb(d, own, r * 0.94, 0.06, hex("0A120A"), 0.5 * warn, "smooth")
		Devil.comb6(d, own * CFrame.new(0, 0.05, 0), r * 0.94, 0.24, 0.1, ACID, warn)
		Devil.comb6(d, own * CFrame.new(0, 0.05, 0), r * Ease.lerp(1.6, 0.94, Ease.inQuad(warn)), 0.14, 0.1, LIME, 0.7 * warn)
	end
	if h < 0 then
		local left, right = c.socket("HandL").Position, c.socket("HandR").Position
		local hold = left:Lerp(right, 0.5) + UP * 0.6
		local throw = Ease.at(t, c.hit - 0.12, c.hit)
		local grow = Ease.outCubic(Ease.at(t, 0.1, c.hit - 0.28))
		local at = hold:Lerp(ground + UP * 1.6, Ease.inQuad(throw))
		local shake = Vector3.new(math.sin(t * 63), math.sin(t * 57), math.sin(t * 71)) * 0.12 * grow
		egg(d, CFrame.new(at + shake) * CFrame.Angles(throw * 5, t * 2, 0.2), 3.3 * grow, throw)
		if grow < 1 then
			whirl(d, at, Ease.lerp(11, 3.4, grow), t, 34, 0.7, 4, 10)
		end
		d:light(at, ACID, 22, 1.2 * grow)
		if throw > 0 then
			d:lick(at + UP * 1.5, at + (hold - at) * 0.33 + UP * 1.5, at + (hold - at) * 0.66 + UP, hold, 2.6, 0.3, BILE, TAIL, 0.9 * throw, "soft")
		end
		return
	end
	-- it breaks, and it was full
	if h < 0.1 then
		d:emit("burst", ground + UP * 2, Vector3.new(4, 3, 4), 2.6, 0.9, BILE)
		d:emit("fireball", ground + UP * 2, 3, 2.4, 0.8, MURK)
		d:emit("dust", ground, Vector3.new(r * 1.5, 0.4, r * 1.5), 2.4, 1.8)
	end
	S.rush(d, c, ground + UP * 2.4, Ease.at(h, 0, 0.3), 2, r * 1.5, 14, ACID, 0.7 * (1 - Ease.at(h, 0.05, 0.3)), 7)
	bits(d, ground + UP * 2, h, { n = 30, seed = 21, speed = 27, up = 17, size = 1.4, life = 1.1, fall = 40, floor = to.Y })
	shock(d, CFrame.new(ground + UP * 0.08), Ease.at(h, 0, 0.44), 3, r * 1.5, 3, 1)
	shock(d, CFrame.new(ground + UP * 0.1) * CFrame.Angles(0, 0.52, 0), Ease.at(h, 0.08, 0.56), 2, r * 1.15, 2, 0.8)
	-- they come out in a ring, stand round everybody like a wall, and go up
	local out = Ease.outCubic(Ease.at(h, 0, 0.26))
	local lift = Ease.inCubic(Ease.at(h, 0.5, 0.95))
	local stay = 1 - Ease.at(h, 0.82, 1)
	if stay > 0.02 then
		local mid = ground + UP * (4 + 16 * lift)
		whirl(d, mid, Ease.lerp(1.5, r * 0.86, out) * (1 - 0.6 * lift), t, 84, 0.72 * stay, 13, 7 + 5 * lift, 0.55 + 0.9 * lift)
		for i = 1, if d.low then 2 else 4 do
			local a = i / 4 * TAU + t * 6
			local far = Ease.lerp(1, r * 0.8, out) * (1 - 0.6 * lift)
			local function on(x: number): Vector3
				local turn = a + x * 1.5
				return mid + Vector3.new(math.cos(turn) * far, -1.4 + 3 * x, math.sin(turn) * far)
			end
			through(d, on(0), on(1 / 3), on(2 / 3), on(1), 6.5, 9, SMOKE, MIDDLE, stay, "dark")
			through(d, on(0), on(1 / 3), on(2 / 3), on(1), 0.5, 1.2, BILE, MIDDLE, 0.7 * stay, "soft")
		end
	end
	local open = Ease.back(Ease.at(h, 0, 0.14)) * (1 - Ease.inCubic(Ease.at(h, 0.78, 1.0)))
	pool(d, CFrame.new(ground), r * 0.42, open, t, 5, 9)
	geyser(d, ground, 12, 4.4, Ease.bump(Ease.at(h, 0, 0.6)), t, 3, 4)
	d:light(ground + UP * 3, ACID, 40, 1.2 * (1 - Ease.at(h, 0, 0.8)))
	local _ = eye
end
Swarm["hivecrown.egg"] = {
	length = 2.0,
	move = Steps.behind(12, 58, 13.5, 0.7),
	draw = hatch,
	cues = {
		{ 0.08, "sound", "beelzebub.swarm" }, { 0.46, "sound", "any.lock" }, { 0.78, "sound", "beelzebub.wings" }, { "hit", "sound", "any.boom" }, { "hit", "sound", "beelzebub.burst" }, { "hit", "sound", "glass.break" },
		{ "hit", "shake", 0.8 }, { "hit", "split", 0.6 }, { "hit", "stop", 0.06 }, { "hit", "haze", 0.3 }, { "hit", "burst" }, { 1.4, "sound", "beelzebub.buzz" },
	},
}

-- ───── Garden ─────
-- blisters swell under them, and one after the other bursts
local function sow(d: D, t: number, c: any)
	for i = 1, c.attack.count or 6 do
		local one = blow(c, i)
		local h = t - one.t
		if h > -0.66 and h < 1.1 then
			local at: Vector3 = one.at
			local swell = Ease.smooth(Ease.at(h, -0.6, -0.02))
			local floor = CFrame.new(at + UP * 0.12) * CFrame.Angles(0, i * 0.8, 0)
			if h < 0 then
				-- the skin of it, tight, with light in the veins
				local r = 3.5 * (0.35 + 0.65 * swell) * (1 + 0.05 * swell * math.sin(t * 40 + i))
				local high = r * (0.3 + 1.0 * swell * swell)
				d:ball(floor * CFrame.new(0, high * 0.34, 0), Vector3.new(r * 1.36, high * 1.2, r * 1.36), RIM:Lerp(ACID, swell * swell), 1)
				d:ball(floor, Vector3.new(r * 2, high * 2, r * 2), hex("30491B"), 0.74, "smooth")
				Devil.comb6(d, floor * CFrame.new(0, 0.06, 0), r * 1.2, 0.16, 0.12, MOSS, swell)
				for k = 0, if d.low then 0 else 1 do
					d:ball(floor * CFrame.Angles(0, k * HALF + i, 0), Vector3.new(r * 2.03, high * 2.03, 0.1 + 0.08 * swell), MOSS, 1)
				end
				-- small ones sit on it, and they are ripe as well
				for k = 1, if d.low then 3 else 7 do
					local a, e = k * 2.4 + i, 0.24 + 0.9 * Ease.rand(k * 3 + i)
					local p = floor * CFrame.new(math.cos(a) * math.cos(e) * r, math.sin(e) * high, math.sin(a) * math.cos(e) * r)
					local w = r * (0.24 + 0.2 * Ease.rand(k * 7 + i)) * swell
					d:ball(p, w, hex("47691F"), 1, "smooth")
					d:ball(p * CFrame.new(math.cos(a) * w * 0.22, w * 0.3, math.sin(a) * w * 0.22), w * 0.52, ACID, 1)
				end
				d:light(at + UP * high, ACID, 14, 1.1 * swell)
			else
				local open = Ease.back(Ease.at(h, 0, 0.12)) * (1 - Ease.inCubic(Ease.at(h, 0.62, 0.86)))
				pool(d, floor, 2.7, open, t, i * 13, 6)
				geyser(d, at, 13, 3, Ease.bump(Ease.at(h, 0, 0.56)), t, i * 3, 3)
				bits(d, at + UP * 1.6, h, { n = 10, seed = i * 9, speed = 15, up = 21, size = 1, life = 0.95, fall = 42, floor = at.Y })
				shock(d, floor * CFrame.new(0, 0.1, 0), Ease.at(h, 0, 0.36), 1.6, 7, 1.7, 0.9)
				if h < 0.08 then
					d:emit("burst", at + UP * 1.6, 1.8, 1.6, 1, ROT)
				end
				-- who lived in it leaves
				local up = Ease.outQuad(Ease.at(h, 0, 0.6))
				if h < 0.6 then
					whirl(d, at + UP * (2 + 9 * up), 1.4 + 2 * up, t, 11, 0.6 * (1 - 0.8 * Ease.at(h, 0.4, 0.6)), i * 5, 11, 1.4)
				end
				d:light(at + UP * 2.5, ACID, 20, 1.3 * (1 - Ease.at(h, 0, 0.6)))
			end
		end
	end
end
Swarm["hivecrown.garden"] = {
	length = function(c: any): number
		return S.last(c) + 1.1
	end,
	move = Steps.behind(14, 58, 15, 0.5),
	draw = function(d: D, t: number, c: any)
		-- four hands are in the ground, and it runs from them to every place
		local from = (c.socket("HandL").Position :: Vector3):Lerp(c.socket("HandR").Position, 0.5)
		local x = Ease.at(t, 0.42, c.hit - 0.2)
		if x > 0 and t < c.hit + 0.5 then
			local fade = 1 - Ease.at(t, c.hit, c.hit + 0.5)
			for i = 1, c.attack.count or 6 do
				local one = blow(c, i)
				local a = Vector3.new(from.X, one.at.Y + 0.24, from.Z)
				local b = a:Lerp(one.at + UP * 0.2, Ease.outQuad(x))
				local side = flat(b - a, Vector3.xAxis):Cross(UP) * (if i % 2 == 0 then 1.8 else -1.8)
				d:lick(a, a:Lerp(b, 0.33) + side, a:Lerp(b, 0.66) - side * 0.6, b, 3.6, 2, SMOKE, FULL, fade, "dark")
				d:lick(a, a:Lerp(b, 0.33) + side, a:Lerp(b, 0.66) - side * 0.6, b, 0.4, 0.2, BILE, FULL, 0.9 * fade, "soft")
			end
			if x < 0.2 then
				d:emit("dust", Vector3.new(from.X, (c.to :: Vector3).Y + 0.4, from.Z), Vector3.new(8, 0.4, 8), 2, 1.6)
			end
		end
		sow(d, t, c)
	end,
	cues = {
		{ 0.44, "sound", "any.stomp" }, { 0.44, "shake", 0.5 }, { 0.5, "sound", "beelzebub.rot" }, { "hit", "shake", 0.5 }, { "hit", "split", 0.35 }, { "each", "sound", "beelzebub.burst" }, { "each", "shake", 0.35 },
	},
}

-- ───── Sting ─────
-- up, and down, sting first. The second time he turns while he comes
local function sting(t: number, c: any): CFrame?
	local own, to: Vector3 = Steps.own(c), c.to
	local one, two = blow(c, 1).t, blow(c, 2).t
	local over = Vector3.new(to.X, c.root.Y, to.Z)
	if t > two + 0.76 then
		return nil
	elseif t > two + 0.46 then
		local x = Ease.outQuint(Ease.at(t, two + 0.46, two + 0.72))
		return Steps.facing(over:Lerp(own.Position, x), over, own)
	end
	if t < one then
		local up = Ease.outCubic(Ease.at(t, 0.06, one - 0.24))
		local down = Ease.inCubic(Ease.at(t, one - 0.24, one))
		local p = own.Position:Lerp(over, Ease.smooth(Ease.at(t, 0.08, one - 0.2)))
		return Steps.facing(p + UP * 19 * up * (1 - down), own.Position + (over - own.Position) * 2, own)
	end
	local up = Ease.outCubic(Ease.at(t, one + 0.14, two - 0.4))
	local down = Ease.inCubic(Ease.at(t, two - 0.24, two))
	return Steps.facing(over + UP * 26 * up * (1 - down), own.Position + (over - own.Position) * 2, own)
end
Swarm["hivecrown.special"] = {
	length = function(c: any): number
		return S.last(c) + 1.4
	end,
	move = sting,
	draw = function(d: D, t: number, c: any)
		local to: Vector3 = c.to
		local ground = Vector3.new(to.X, c.root.Y, to.Z) + UP * 0.14
		local r = c.attack.radius or 12
		local hips: Vector3 = c.bone("Hips").Position
		for i = 1, 2 do
			local one = blow(c, i)
			local h = t - one.t
			-- the way down: a drill of them behind him
			local fall = Ease.at(h, -0.24, 0)
			if fall > 0 and h < 0.12 then
				local fade = 1 - Ease.at(h, 0, 0.12)
				local tall = 17 + 6 * i
				for k = 0, if d.low then 1 else 3 do
					local a = k * HALF + t * (if i == 2 then 26 else 12)
					local function on(x: number): Vector3
						local turn = a + x * 5
						local far = 0.8 + 3.2 * x
						return hips + Vector3.new(math.cos(turn) * far, x * tall * fall, math.sin(turn) * far)
					end
					through(d, on(0), on(1 / 3), on(2 / 3), on(1), 3, 8.5, SMOKE, TAIL, fade, "dark")
					through(d, on(0), on(1 / 3), on(2 / 3), on(1), 0.7, 0.4, BILE, TAIL, fade, "soft")
				end
				for k = 1, if d.low then 14 else 34 do
					local x = (k / 34 + t * 2) % 1
					local turn = k * 2.4 + t * 18
					local far = 1 + 3.8 * x
					local p = hips + Vector3.new(math.cos(turn) * far, x * tall * fall, math.sin(turn) * far)
					fly(d, p, p - UP + Vector3.new(-math.sin(turn), 0, math.cos(turn)), 0.6 * fade, k % 3 == 0)
				end
				d:light(hips, ACID, 26, 1.3 * fade)
			end
			-- the mark
			local warn = Ease.at(h, -0.5, 0)
			if warn > 0 and h < 0 then
				local own = CFrame.new(ground) * CFrame.Angles(0, t * (if i == 2 then 4 else 1.4), 0)
				Devil.comb6(d, own, r * Ease.lerp(1.3, 0.5, Ease.inQuad(warn)), 0.26, 0.1, ACID, warn)
				Devil.comb(d, own * CFrame.new(0, -0.04, 0), r * 0.4 * warn, 0.06, hex("0A120A"), 0.6 * warn, "smooth")
			end
			if h >= 0 and h < 1.4 then
				local big = if i == 2 then 1.35 else 1
				if h < 0.1 then
					d:emit("burst", ground + UP * 1.4, Vector3.new(4, 2, 4) * big, 2.5 * big, 0.8, BILE)
					d:emit("dust", ground, Vector3.new(13, 0.4, 13) * big, 2.6 * big, 2)
				end
				shock(d, CFrame.new(ground + UP * 0.1), Ease.at(h, 0, 0.42), 3, r * 1.4 * big, 3 * big, 1)
				S.rush(d, c, ground + UP * 2, Ease.at(h, 0, 0.28), 2, 15 * big, 13, ACID, 0.7 * (1 - Ease.at(h, 0.04, 0.28)), i * 5)
				bits(d, ground + UP, h, { n = if i == 2 then 30 else 18, seed = i * 23, speed = 24 * big, up = 21 * big, size = 1.15 * big, life = 1.1, fall = 42, floor = to.Y })
				geyser(d, ground, 15 * big, 4 * big, Ease.bump(Ease.at(h, 0.02, 0.62)), t, i * 7, 5)
				d:light(ground + UP * 4, ACID, 40, 1.1 * (1 - Ease.at(h, 0, 0.6)))
				if i == 1 then
					-- the wound
					local open = Ease.back(Ease.at(h, 0, 0.12)) * (1 - Ease.inCubic(Ease.at(h, 0.5, 0.7)))
					pool(d, CFrame.new(ground), 4, open, t, 3, 8)
				else
					-- the second time the whole comb under the ground comes up round him, ring after ring
					for ring = 1, if d.low then 1 else 2 do
						for k = 1, ring * 6 do
							local own = h - 0.07 * ring - 0.012 * (k % 3)
							local x = Ease.at(own, 0, 0.9)
							if x > 0 and x < 1 then
								local s = ring * 20 + k
								local up = Ease.back(Ease.at(own, 0, 0.13)) * (1 - Ease.inCubic(Ease.at(own, 0.6, 0.9)))
								local turn = k / (ring * 6) * TAU + 0.26 * ring
								local far = 5.1 * ring + (if ring == 2 and k % 2 == 0 then -0.6 else 0)
								local high = (4.6 - 1.2 * ring + 2.4 * Ease.rand(s)) * up
								local p = CFrame.new(ground + Vector3.new(math.cos(turn) * far, high * 0.5 - 0.3, math.sin(turn) * far)) * CFrame.Angles((Ease.rand(s + 1) - 0.5) * 0.24, turn, (Ease.rand(s + 2) - 0.5) * 0.24)
								Devil.comb(d, p, 2.5, high + 0.4, if k % 2 == 0 then SHELL else PLATE, 1, "smooth")
								Devil.comb(d, p * CFrame.new(0, high * 0.5 + 0.1, 0), 2.0, 0.4, if ring == 1 then ACID else MOSS, 1)
							end
						end
					end
				end
			end
		end
	end,
	cues = {
		{ 0.04, "sound", "beelzebub.wings" }, { 0.38, "sound", "any.fall" }, { "hit", "sound", "any.stomp" }, { "hit", "sound", "beelzebub.burst" }, { "hit", "shake", 0.8 }, { "hit", "split", 0.5 }, { "hit", "stop", 0.06 }, { "hit", "burst" },
		{ 0.8, "sound", "beelzebub.wings" }, { 1.18, "sound", "any.fall" }, { "last", "sound", "hit.land.big" }, { "last", "sound", "any.boom" }, { "last", "sound", "beelzebub.rot" },
		{ "last", "shake", 1 }, { "last", "split", 0.8 }, { "last", "impact", 0.05 }, { "last", "stop", 0.08 }, { "last", "haze", 0.4 }, { "last", "burst" },
	},
}

-- ───── Only One Fly ─────
-- 0.00 it is dark, and one fly sits on his finger. 0.50 it goes down to them, and we go with it. 1.25 it has landed. He leans over
-- all of them and waits. 1.60 there are two of it. Four. Eight. Row by row, something wakes up in every cell behind him.
-- 2.20 they close, and burst. 2.70 the comb comes up through the ground. 3.40 he claps, and two jaws shut.
-- 4.10 he takes hold of his own hive and tears it open
local BIG, BACK, SINK = 4.1, 29, -8
local FREE, LAND, SPLIT, HIT, GROW, JAWS, TEAR, OVER = 0.5, 1.22, 1.58, 2.2, 2.7, 3.4, 3.8, 4.2
local CELL = 9
local DOWN = -11 -- where the one fly lands, in front of all of them
local LAMPS = { hex("B8801E"), hex("98891E"), hex("6F9226"), hex("437D2A") } -- what shines in the cells, from the lowest row up

local function cellAt(c: any, row: number, col: number, t: number): (CFrame, number)
	local place = c.realm
	local x = col * 14.6
	local side = if col > 0 or (col == 0 and row % 2 == 0) then 1 else -1
	local tear = Ease.outCubic(Ease.at(t, TEAR - 0.04, TEAR + 0.34))
	local loose = Ease.at(t, TEAR + 0.1, OVER)
	local s = row * 7 + col * 3
	local up = 5 + (row - 1) * CELL * 2 * SIDE + (if col % 2 == 0 then 0 else CELL * SIDE)
	local strain = 1.2 * Ease.at(t, JAWS + 0.1, TEAR) * math.sin(t * 90 + s)
	local cf = Kit.Realm.edge(place, 180 + x + side * tear * (17 + 9 * loose) + strain * 0.2, up - 30 * loose * loose * Ease.rand(s), 4.5 + 5 * tear * Ease.rand(s + 2))
	return cf * CFrame.Angles(side * loose * (Ease.rand(s + 4) - 0.3) * 1.6, side * tear * 0.35, loose * (Ease.rand(s + 6) - 0.5) * 2) * CFrame.Angles(HALF, 0, 0), side
end

local function hive(d: D, t: number, c: any)
	local place = c.realm
	if not place then
		return
	end
	local Realm = Kit.Realm
	local mid = place.at.Position
	local f = Steps.stage(c)
	local awake = Ease.at(t, SPLIT, HIT)
	-- the floor is comb as well
	if place.open > 0.05 then
		local spot, reach = Realm.blot(place, place.open)
		d:post(CFrame.new(spot + UP * 0.1), math.max(1, reach * 2 - 5), 0.24, hex("0B110C"), 1, "smooth")
		local yaw = CFrame.new(mid + UP * 0.26) * f.Rotation
		for i, r in { 13, 27, 42 } do
			Devil.comb6(d, yaw, r * place.open, 0.26, 0.06, MOSS, 0.34 + 0.36 * awake)
		end
		for i = 0, 5 do
			d:box(yaw * CFrame.Angles(0, (i + 0.5) * math.pi / 3, 0) * CFrame.new(0, 0, -27.5 * place.open), Vector3.new(0.26, 0.06, 29 * place.open), MOSS, 0.34 + 0.36 * awake)
		end
	end
	-- the wall of cells behind him. Until 1.60 nobody lives in it
	local shade = 1 - Ease.at(t, OVER - 0.18, OVER - 0.05)
	for row = 1, if d.low then 3 else 4 do
		for col = if d.low then -4 else -5, if d.low then 4 else 5 do
			local lit = Ease.back(Ease.at(t, SPLIT + 0.1 * (row - 1) + 0.014 * math.abs(col), SPLIT + 0.1 * (row - 1) + 0.014 * math.abs(col) + 0.09))
			local cf = cellAt(c, row, col, t)
			local on = place.sky * shade
			for _, i in { 0, 1, 5 } do
				d:box(cf * CFrame.Angles(0, i * math.pi / 3, 0) * CFrame.new(0, 0, -CELL * SIDE), Vector3.new(CELL + 1.1, 3.4, 1.7), BLACK, on, "smooth")
			end
			if lit > 0.03 then
				local beat = 0.86 + 0.14 * math.sin(t * 7 + row * 2 + col)
				local lamp, wide = LAMPS[row]:Lerp(BLACK, 0.2 * (1 - beat) + 0.05 * math.abs(col)), CELL * (0.55 + 0.42 * math.min(1, lit))
				if d.low then
					d:post(cf * CFrame.new(0, 1.4, 0), wide * 1.8, 0.4, lamp, on)
				else
					Devil.comb(d, cf * CFrame.new(0, 1.4, 0), wide, 0.4, lamp, on)
					-- something in it opens an eye, and looks at them
					d:ball(cf * CFrame.new(0, 0.6, 0.6), Vector3.new(6.2, 1.4, 6.2 * lit), BLACK, on, "smooth")
					d:ball(cf * CFrame.new(-col * 0.16, -0.1, 1.2 + 0.2 * row), Vector3.new(2.4, 0.8, 2.4 * lit), LIME, on)
				end
			end
		end
	end
	-- what was behind it all the time
	local tear = Ease.outCubic(Ease.at(t, TEAR - 0.04, TEAR + 0.3)) * shade
	if tear > 0.02 then
		local low, high = Realm.edge(place, 180, -6, 2), Realm.edge(place, 180, 78, 2)
		local a, b = low.Position, high.Position
		d:lick(a, a:Lerp(b, 0.33), a:Lerp(b, 0.66), b, 62 * tear, 50 * tear, MURK, FULL, 0.95 * tear, "soft")
		d:lick(a, a:Lerp(b, 0.33), a:Lerp(b, 0.66), b, 34 * tear, 28 * tear, BILE, FULL, 0.95 * tear, "soft")
		d:lick(a, a:Lerp(b, 0.33), a:Lerp(b, 0.66), b, 14 * tear, 12 * tear, HONEY, FULL, 0.9 * tear, "soft")
	end
	for i = 0, 3 do
		d:emit("mist", Realm.edge(place, 180 + (i - 1.5) * 50, 5, 9), Vector3.new(30, 4, 4), 7, (0.5 + 0.9 * awake) * place.sky, MURK)
	end
	d:emit("ash", CFrame.new(mid + UP * 22), Vector3.new(80, 34, 80), 1.6, (1 + 6 * awake) * place.sky, SOOT)
end

-- the one fly, large enough to look at. rub: its front legs
local function visitor(d: D, cf: CFrame, k: number, t: number, flying: boolean)
	local buzz = if flying then math.sin(t * 150) * 0.7 else 0.12 * math.sin(t * 31)
	d:ball(cf * CFrame.new(0, 0, -0.1 * k), Vector3.new(0.62, 0.56, 0.72) * k, hex("5C7568"), 1, "smooth")
	for side = -1, 1, 2 do
		d:ball(cf * CFrame.new(side * 0.12 * k, 0.05 * k, -0.1 * k), Vector3.new(0.1, 0.5, 0.7) * k, BONE, 1, "smooth")
	end
	d:ball(cf * CFrame.new(0, -0.02 * k, 0.56 * k), Vector3.new(0.66, 0.6, 1.04) * k, hex("33443C"), 1, "smooth")
	for i = 0, 2 do
		d:ball(cf * CFrame.new(0, 0.02 * k, (0.3 + 0.26 * i) * k), Vector3.new(0.7 - 0.08 * i, 0.64 - 0.08 * i, 0.1) * k, if i == 1 then ACID else MOSS, 1)
	end
	d:ball(cf * CFrame.new(0, 0.02 * k, -0.62 * k), Vector3.new(0.44, 0.4, 0.34) * k, hex("33443C"), 1, "smooth")
	for side = -1, 1, 2 do
		d:ball(cf * CFrame.new(side * 0.2 * k, 0.1 * k, -0.68 * k), Vector3.new(0.3, 0.34, 0.3) * k, hex("D98A1E"), 1)
		d:ball(cf * CFrame.new(side * 0.25 * k, 0.19 * k, -0.78 * k), Vector3.new(0.1, 0.1, 0.1) * k, hex("FFF0C0"), 1)
		local wing = cf * CFrame.new(side * 0.16 * k, 0.26 * k, -0.06 * k) * CFrame.Angles(0, side * (if flying then -1.2 else -0.36), side * (0.2 + buzz))
		d:box(wing * CFrame.new(side * (if flying then 0.62 else 0.14) * k, 0, (if flying then 0.1 else 0.62) * k), if flying then Vector3.new(1.2, 0.03, 0.44) * k else Vector3.new(0.4, 0.03, 1.2) * k, hex("D6F2DA"), 0.55, "smooth")
		for i = -1, 1 do
			local rub = if i == -1 and not flying then math.sin(t * 38 + side) * 0.16 else 0
			local a = cf * Vector3.new(side * 0.22 * k, -0.14 * k, (i * 0.2 - 0.12) * k)
			local b = cf * Vector3.new(side * (if i == -1 and not flying then 0.1 else 0.62) * k, 0.1 * k, (i * 0.42 - 0.3 + rub) * k)
			local e = cf * Vector3.new(side * (if i == -1 and not flying then 0.02 else 0.78) * k, (if i == -1 and not flying then -0.02 else -0.42) * k, (i * 0.56 - 0.5 + rub) * k)
			d:box(CFrame.lookAt(a:Lerp(b, 0.5), b), Vector3.new(0.07 * k, 0.07 * k, (b - a).Magnitude), PLATE, 1, "smooth")
			d:box(CFrame.lookAt(b:Lerp(e, 0.5), e), Vector3.new(0.05 * k, 0.05 * k, (e - b).Magnitude), PLATE, 1, "smooth")
		end
	end
end

-- the way of the one fly, from his finger to the ground in front of them. x: 0 to 1
local function tip(c: any): Vector3
	local hand: CFrame, grip: CFrame = c.bone("HandR"), c.bone("GripR")
	local k = (grip.Position - hand.Position).Magnitude / 0.6 -- how large he is
	return (grip * CFrame.new(-0.5 * k, -2.2 * k, 0)).Position + UP * 0.7
end
local function flight(c: any, x: number): Vector3
	local f = Steps.stage(c)
	local a: Vector3 = c.tip or tip(c)
	local b = (f * CFrame.new(0, 1.1, DOWN)).Position
	local p, q = a + f:VectorToWorldSpace(Vector3.new(-9, 9, -17)), (f * CFrame.new(17, 7, -24)).Position
	if x < 0 then
		return a + (p - a) * 3 * x -- behind the place where it began
	end
	local y = 1 - x
	return a * (y * y * y) + p * (3 * y * y * x) + q * (3 * y * x * x) + b * (x * x * x)
end

-- one of his two jaws, as long as a house, lying over the ground. base: its joint. side: 1 right, -1 left
local function jaw(d: D, base: CFrame, side: number, k: number)
	local cf = base
	for i = 1, 9 do
		local long, wide, tall = 3.9 * k, (5 - 0.44 * i) * k, (5.6 - 0.5 * i) * k
		cf = cf * CFrame.Angles(0, side * math.rad(8.6), 0)
		local at = cf * CFrame.new(0, 0, -long * 0.5)
		d:box(at, Vector3.new(wide, tall, long * 1.14), if i % 2 == 0 then hex("2B3E37") else hex("3E6355"), 1, "smooth")
		d:box(at * CFrame.new(0, tall * 0.5, 0), Vector3.new(wide * 0.72, 0.4 * k, long * 1.02), BLACK, 1, "smooth")
		d:box(at * CFrame.new(side * wide * 0.1, tall * 0.5 + 0.16 * k, 0), Vector3.new(wide * 0.5, 0.44 * k, long * 0.84), BONE, 1, "smooth")
		d:box(at * CFrame.new(0, 0, long * 0.54), Vector3.new(wide * 1.05, tall * 1.05, 0.22 * k), ACID, 1)
		if i > 2 then
			local tooth = at * CFrame.new(-side * wide * 0.5, 0, 0) * CFrame.Angles(0, side * 0.5, 0)
			d:box(tooth * CFrame.new(-side * 0.7 * k, 0, 0), Vector3.new(1.7, 1.5, 1.7) * k, BONE, 1, "smooth")
			d:box(tooth * CFrame.new(-side * 1.9 * k, 0, 0), Vector3.new(1.5, 0.8, 0.9) * k, BONE, 1, "smooth")
		end
		cf = cf * CFrame.new(0, 0, -long)
	end
	d:box(cf * CFrame.Angles(0, side * 0.3, 0) * CFrame.new(0, 0, -1.4 * k), Vector3.new(0.9, 0.9, 3.4) * k, BONE, 1, "smooth")
end

-- where the comb comes up: { turn in degrees from him, studs out, height }. None stands between us and them
local PILLARS = {}
for ring, one in { { 7, 9.5, 11 }, { 11, 17, 15 }, { 15, 25.5, 20 } } do
	for i = 1, one[1] do
		local turn = i / one[1] * 360 + ring * 13
		turn %= 360
		if turn < (if ring == 1 then 154 else 134) or turn > (if ring == 1 then 206 else 240) then
			table.insert(PILLARS, { turn, one[2] + 1.6 * (Ease.rand(i * 3 + ring) - 0.5), one[3] * (0.6 + 0.6 * Ease.rand(i * 7 + ring)), ring })
		end
	end
end

local function onlyOne(d: D, t: number, c: any)
	local f = Steps.stage(c)
	local mid = f.Position
	local eye = S.eye(d, c)
	-- ── it sits there and washes its hands
	if t < FREE then
		c.tip = tip(c)
		local p: Vector3 = c.tip
		local cf = CFrame.lookAt(p, p + f:VectorToWorldSpace(Vector3.new(-0.9, 0, -0.5)))
		visitor(d, cf, 1.7, t, false)
		d:light(p + UP * 2 + f.LookVector * 3, hex("FFE9C0"), 11, 1.3)
	elseif t < SPLIT then
		-- ── it flies, and we fly behind it
		local x = Ease.smooth(Ease.at(t, FREE, LAND))
		local p, q = flight(c, x), flight(c, math.min(1, x + 0.02))
		local ahead = if (q - p).Magnitude > 0.05 then CFrame.lookAt(p, q) else CFrame.lookAt(p, p + f.LookVector)
		visitor(d, ahead * CFrame.Angles(0, 0, 0.5 * math.sin(t * 19) * (1 - x)), 1.7 + 0.7 * x, t, t < LAND)
		d:light(p + UP * 2, hex("F2FFC8"), 20, 1.2)
		if t < LAND then
			local a, b, e = flight(c, math.max(0, x - 0.3)), flight(c, math.max(0, x - 0.2)), flight(c, math.max(0, x - 0.1))
			d:lick(a, b, e, p, 0.02, 0.36, BILE, MIDDLE, 0.5 * math.min(1, x * 5), "soft")
		else
			local h = t - LAND
			shock(d, CFrame.new(mid + UP * 0.4) * f.Rotation * CFrame.new(0, 0, DOWN), Ease.at(h, 0, 0.34), 0.5, 9, 0.9, 0.9)
		end
	end
	-- ── two. Four. Eight
	local h = t - HIT
	if t >= SPLIT and h < 0 then
		local many = math.min(128, 2 ^ (1 + math.floor((t - SPLIT) / 0.062)))
		local close = Ease.inCubic(Ease.at(t, 2.0, HIT))
		local grow = Ease.outCubic(Ease.at(t, SPLIT, 1.98))
		local first = (f * CFrame.new(0, 1.1, DOWN)).Position
		local heart = first:Lerp(mid + UP * 7, grow)
		local r = Ease.lerp(1.4, 16, grow) * (1 - 0.72 * close)
		whirl(d, heart, r, t, many, Ease.lerp(2.2, 1.35, grow), 31, 7 + 8 * close, 0.6 + 0.3 * close)
		if grow > 0.3 then
			for i = 1, if d.low then 3 else 7 do
				local a = i / 7 * TAU + t * (7 + 6 * close)
				local far = r * (0.75 + 0.3 * Ease.rand(i))
				local low = (Ease.rand(i * 3) - 0.4) * r * 0.9
				local function on(x: number): Vector3
					local turn = a + x * 1.6
					return heart + Vector3.new(math.cos(turn) * far, low + 3 * x, math.sin(turn) * far)
				end
				through(d, on(0), on(1 / 3), on(2 / 3), on(1), 9, 17, SMOKE, MIDDLE, grow, "dark")
				through(d, on(0), on(1 / 3), on(2 / 3), on(1), 0.5, 1.5, BILE, MIDDLE, 0.6 * grow, "soft")
			end
			d:emit("soot", heart, Vector3.new(r * 1.7, r, r * 1.7), 4.5, 4 * grow, SOOT)
		end
		d:light(heart, ACID, 46, 0.5 + 0.6 * close)
	end
	-- ── they close, and they burst
	if h >= 0 and h < 1 then
		local heart = mid + UP * 6
		if h < 0.12 then
			d:emit("burst", heart, Vector3.new(11, 7, 11), 6, 0.9, BILE)
			d:emit("fireball", heart, 8, 5, 0.9, MURK)
			d:emit("spray", heart, Vector3.new(10, 6, 10), 6, 2.4, BILE)
			d:emit("dust", mid, Vector3.new(34, 1, 34), 5, 2.6)
		end
		local yaw = CFrame.new(mid + UP * 0.6) * f.Rotation
		for i = 0, 2 do
			shock(d, yaw * CFrame.new(0, i * 1.6, 0) * CFrame.Angles(0, i * math.pi / 6, 0), Ease.at(h, 0.05 * i, 0.5 + 0.05 * i), 4, 46 - 8 * i, 5 - i, 1)
		end
		S.rush(d, c, heart, Ease.at(h, 0, 0.36), 6, 52, 20, ACID, 0.7 * (1 - Ease.at(h, 0.06, 0.36)), 9)
		bits(d, heart, h, { n = 38, seed = 51, speed = 46, up = 32, size = 2.5, life = 1, fall = 56, floor = mid.Y })
		local out = Ease.outCubic(Ease.at(h, 0, 0.5))
		whirl(d, heart, Ease.lerp(5, 50, out), t, 72, 1.7 * (1 - Ease.at(h, 0.3, 0.55)), 31, 4, 0.7)
		d:light(heart, ACID, 60, 1.2 * (1 - Ease.at(h, 0, 0.6)))
	end
	-- ── the comb comes up through the ground, ring after ring
	local g = t - GROW
	if g > -0.1 and t < TEAR + 0.4 then
		for i, one in PILLARS do
			if not (d.low and i % 2 == 0) then
				local own = g - 0.075 * (one[4] - 1) - 0.05 * Ease.rand(i)
				local a = math.rad(one[1])
				local wide = 2.7 + 1.1 * Ease.rand(i * 5)
				-- the outer ones break first
				local cut = t - (JAWS - 0.02 - 0.1 * math.min(1, math.abs(math.sin(a)) * one[2] / 24))
				local left = if cut > 0 then 0.16 + 0.12 * Ease.rand(i * 23) else 1
				local up = Ease.back(Ease.at(own, 0, 0.15)) * (1 - Ease.inCubic(Ease.at(t, TEAR + 0.02, TEAR + 0.3))) * left
				if up > 0.02 then
					local high = one[3] * up
					local foot = f * CFrame.new(math.sin(a) * one[2], 0, math.cos(a) * one[2])
					if cut > 0 and cut < 0.75 then
						-- what stood on it goes over the others
						local inward = (mid - foot.Position)
						inward = if inward.Magnitude > 0.1 then inward.Unit else UP
						local x = cut / 0.75
						for k = i % 2, 1 do
							local s = i * 3 + k
							local p = foot.Position + UP * (one[3] * (0.42 + 0.36 * k) + (26 + 16 * Ease.rand(s)) * cut - 66 * cut * cut) - inward * (14 + 22 * Ease.rand(s + 5)) * cut
							if p.Y > mid.Y - 2 then
								local own2 = CFrame.new(p) * CFrame.Angles(cut * (4 + 5 * Ease.rand(s + 1)), a + s, cut * (5 * Ease.rand(s + 2) - 2.5))
								Devil.comb(d, own2, wide * (1 - 0.6 * x * x), one[3] * 0.34 * (1 - 0.6 * x * x), if s % 2 == 0 then SHELL else PLATE, 1, "smooth")
								Devil.comb(d, own2 * CFrame.new(0, one[3] * 0.175 * (1 - 0.6 * x * x), 0), wide * 0.7 * (1 - 0.6 * x * x), 0.3, ACID, 1)
							end
						end
					end
					local cf = CFrame.new(foot.Position) * CFrame.Angles((Ease.rand(i * 2) - 0.5) * 0.3, a, (Ease.rand(i * 9) - 0.5) * 0.3)
					Devil.comb(d, cf * CFrame.new(0, high * 0.5, 0), wide, high, if i % 2 == 0 then SHELL else PLATE, 1, "smooth")
					Devil.comb(d, cf * CFrame.new(0, high + 0.1, 0), wide * 0.8, 0.5, if one[4] == 1 then ACID elseif i % 2 == 0 then hex("86B82C") else MOSS, 1)
					if i % 2 == 0 then
						Devil.comb6(d, cf * CFrame.new(0, high * 0.62, 0), wide * 1.02, 0.2, 0.3, ACID, 1)
					end
					if own < 0.6 then
						local p = (cf * CFrame.new(0, high, 0)).Position
						geyser(d, p, 15, 3.6, Ease.bump(Ease.at(own, 0.04, 0.6)), t, i, 2)
						if own < 0.1 then
							d:emit("dust", foot.Position, Vector3.new(wide * 2, 0.6, wide * 2), 3, 1.1)
						end
						if i % 3 == 0 then
							bits(d, p, own, { n = 5, seed = i * 3, speed = 17, up = 26, size = 1.7, life = 0.8, fall = 52, floor = mid.Y })
						end
					end
				end
			end
		end
		geyser(d, mid, 34, 11, Ease.bump(Ease.at(g, 0, 0.6)), t, 5, 6)
		shock(d, CFrame.new(mid + UP * 0.7) * f.Rotation, Ease.at(g, 0, 0.5), 5, 44, 5, 0.9)
		d:light(mid + UP * 9, ACID, 56, 0.4 + 0.7 * (1 - Ease.at(g, 0, 0.5)))
	end
	-- ── the jaws
	local come = Ease.back(Ease.at(t, 2.94, 3.14))
	if come > 0.02 and t < TEAR + 0.3 then
		local shut = Ease.inCubic(Ease.at(t, JAWS - 0.12, JAWS))
		local spring = if t > JAWS then 0.1 * math.exp(-8 * (t - JAWS)) * math.sin((t - JAWS) * 46) else 0
		local open = math.rad(58) * (1 - shut) + spring + math.rad(70) * Ease.inCubic(Ease.at(t, TEAR, TEAR + 0.2))
		local down = -20 * (1 - come) - 26 * Ease.inCubic(Ease.at(t, TEAR + 0.04, TEAR + 0.3))
		for side = -1, 1, 2 do
			local base = f * CFrame.new(side * 29, 8.6 + down, 25) * CFrame.Angles(0, -side * open, 0)
			jaw(d, base, side, 1.34)
			if t < 3.24 then
				d:emit("dust", (f * CFrame.new(side * 28, 0.5, 23)).Position, Vector3.new(9, 0.6, 9), 4, 1.4)
			end
			if shut > 0 and shut < 1 then
				local a = (base * CFrame.new(-side * 20, 0, -34)).Position
				local b = (base * CFrame.Angles(0, -side * 0.7, 0) * CFrame.new(-side * 20, 0, -34)).Position
				d:lick(b, b:Lerp(a, 0.33), b:Lerp(a, 0.66), a, 0.6, 7, BILE, MIDDLE, 0.7, "soft")
			end
		end
		local z = t - JAWS
		if z >= 0 and z < 0.8 then
			local bite = (f * CFrame.new(0, 8, -9)).Position
			local yaw = CFrame.new(mid + UP * 0.7) * f.Rotation
			if z < 0.1 then
				d:emit("burst", bite, Vector3.new(9, 4, 9), 5.5, 0.9, BILE)
				d:emit("spray", bite, Vector3.new(8, 4, 8), 6.5, 2.6, BILE)
			end
			S.rush(d, c, bite, Ease.at(z, 0, 0.32), 4, 46, 18, ACID, 0.7 * (1 - Ease.at(z, 0.05, 0.32)), 29)
			shock(d, yaw, Ease.at(z, 0, 0.44), 5, 40, 5, 1)
			bits(d, bite, z, { n = 34, seed = 87, speed = 36, up = 30, size = 2.1, life = 0.95, fall = 54, floor = mid.Y })
			d:light(bite, ACID, 56, 1.1 * (1 - Ease.at(z, 0, 0.5)))
		end
	end
	-- ── and everything that lived in there comes out
	local e = t - TEAR
	if e >= 0 then
		local gate = (f * CFrame.new(0, 26, 50)).Position
		if e < 0.12 then
			d:emit("burst", (f * CFrame.new(0, 24, 38)).Position, Vector3.new(24, 28, 6), 8, 0.9, BILE)
			d:emit("dust", mid, Vector3.new(44, 1, 44), 5, 3)
		end
		S.rush(d, c, gate, Ease.at(e, 0, 0.5), 8, 74, 22, ACID, 0.6 * (1 - Ease.at(e, 0.16, 0.5)), 43)
		for i = 0, 1 do
			shock(d, CFrame.new(mid + UP * (0.8 + 2 * i)) * f.Rotation * CFrame.Angles(0, i * math.pi / 6, 0), Ease.at(e, 0.05 * i, 0.55), 8, 52 - 8 * i, 6, 1)
		end
		bits(d, (f * CFrame.new(0, 24, 44)).Position, e, { n = 44, seed = 121, speed = 52, up = 26, size = 3.4, life = 1, fall = 50, way = f.LookVector * -0.9, floor = mid.Y })
		-- past us, on both sides
		for i = 1, if d.low then 30 else 90 do
			local a, b, s = Ease.rand(i * 3), Ease.rand(i * 7), Ease.rand(i * 11)
			local x = Ease.at(e, 0.16 * s, 0.34 + 0.36 * s)
			if x > 0 and x < 1 then
				local turn = i * 2.4 + 2.2 * x
				local far = Ease.lerp(5, 26 + 16 * b, x)
				local function on(y: number): Vector3
					return (f * CFrame.new(math.cos(turn) * far, 24 - 9 * y + math.sin(turn) * far * 0.7, 46 - 100 * y)).Position
				end
				fly(d, on(x), on(x + 0.02), 1.5 + 1.2 * a, i % 3 == 0)
			end
		end
		for i = 1, if d.low then 2 else 5 do
			local a = i * 1.257
			local function on(x: number): Vector3
				return (f * CFrame.new(math.cos(a + 1.6 * x) * (4 + 34 * x), 24 - 8 * x + math.sin(a + 1.6 * x) * (4 + 22 * x), 48 - 84 * x)).Position
			end
			local head, foot = Ease.outCubic(Ease.at(e, 0, 0.3)), Ease.at(e, 0.22, 0.6)
			if head > foot + 0.02 then
				local function part(x: number): Vector3
					return on(Ease.lerp(foot, head, x))
				end
				through(d, part(0), part(1 / 3), part(2 / 3), part(1), 12, 28, SMOKE, MIDDLE, 1, "dark")
				through(d, part(0), part(1 / 3), part(2 / 3), part(1), 1.2, 3.4, BILE, MIDDLE, 0.75, "soft")
			end
		end
		d:light(gate + f.LookVector * -14, ACID, 60, 1.1 * (1 - Ease.at(e, 0.2, 0.6)))
		-- he is not there any more. He was never only one
		local apart = Ease.at(t, OVER - 0.3, OVER - 0.06)
		if apart > 0 and apart < 1 then
			local body = (f * CFrame.new(0, 22, BACK)).Position
			whirl(d, body, Ease.lerp(8, 34, apart), t, 60, 2.4 * (1 - apart), 71, 5, 1.6)
		end
	end
	local _ = eye
end

Swarm["hivecrown.ultimate"] = {
	hit = HIT,
	length = OVER,
	blows = { 0, GROW - HIT, JAWS - HIT },
	scene = {
		realm = {
			sky = { "2A3816", "15200F", "0C130C", "060A08" },
			floor = { "0A100B" },
			rim = "A2DE34",
			things = hive,
		},
		beast = function(t: number, c: any): (CFrame, number)
			-- he does not come. He has been there all the time
			local small = Ease.inCubic(Ease.at(t, OVER - 0.28, OVER - 0.1))
			return Steps.stage(c) * CFrame.new(0, SINK + 26 * small, BACK), BIG * (1 - 0.98 * small)
		end,
		camera = function(t: number, c: any): (Vector3, Vector3, number, number?)
			local f = Steps.stage(c)
			local function at(x: number, y: number, z: number): Vector3
				return (f * CFrame.new(x, y, z)).Position
			end
			if t < FREE + 0.13 then
				-- the tip of his finger. What shines behind it are his eyes
				local x = Ease.smooth(Ease.at(t, -0.1, FREE))
				local p: Vector3 = if t < FREE then tip(c) else (c.tip or tip(c))
				local face: Vector3 = c.bone("Head").Position + UP * 3
				local away = p - face
				away = if away.Magnitude > 0.1 then away.Unit else f.LookVector
				local side = flat(away:Cross(UP), f.RightVector)
				return p + away * (8.4 - 1.6 * x) + UP * (0.9 - 0.5 * x) + side * (1.5 - 0.7 * x), p + UP * 0.1 + side * 0.5, 50 - 3 * x, math.rad(-4 + 4 * x)
			elseif t < LAND + 0.04 then
				-- behind it, all the way down
				local x = Ease.smooth(Ease.at(t, FREE, LAND))
				local p = flight(c, x)
				local back = flight(c, x - Ease.lerp(0.08, 0.15, x)) + UP * (1.9 + 1.7 * x)
				return back, p:Lerp(flight(c, math.min(1, x + 0.12)), 0.5) + UP * 0.6 * x, 82 - 10 * x, math.rad(15) * math.sin(x * math.pi)
			elseif t < SPLIT + 0.04 then
				-- on the ground behind it, looking up at him
				local x = Ease.at(t, LAND + 0.04, SPLIT)
				return at(-2.6 + 0.8 * x, 1.7, -20.4 + 0.9 * x), at(0.3, 17.6, 12), 92, math.rad(-3)
			elseif t < GROW - 0.02 then
				-- back, and back: how many there are, and how many eyes
				local x = Ease.outCubic(Ease.at(t, SPLIT + 0.04, 2.1))
				local hit = Ease.outCubic(Ease.at(t, HIT, HIT + 0.4))
				return at(3 - 3 * x, 3 + 7 * x + 2 * hit, -22 - 21 * x - 3 * hit), at(0, 13 + 7 * x, 8), 82 - 4 * x, 0
			elseif t < 3.16 then
				-- from one corner, high: ring after ring
				local x = Ease.outCubic(Ease.at(t, GROW - 0.02, 3.16))
				return at(-31 + 6 * x, 33 - 4 * x, -35 + 3 * x), at(3, 8 + 2 * x, 6), 74, math.rad(-3 + 3 * x)
			elseif t < TEAR - 0.06 then
				-- between the jaws, high enough to see them come round
				local x = Ease.at(t, 3.16, TEAR - 0.06)
				return at(0, 23 - 7 * Ease.smooth(x), -45 + 4 * Ease.smooth(x)), at(0, 10.5 + 5 * Ease.smooth(x), 8), 82 - 6 * x, math.rad(2 * math.sin(x * 3))
			end
			-- far out, and it comes over us
			local x = Ease.outCubic(Ease.at(t, TEAR - 0.06, OVER))
			return at(0, 11 + 5 * x, -44 - 3 * x), at(0, 25 - 6 * x, 24), 80 + 6 * x, 0
		end,
		dim = function(t: number): number
			return 0.3 * Ease.at(t, 0, 0.2) * (1 - Ease.at(t, 1.6, 2.1))
		end,
		tint = function(t: number): (Color3, number)
			return hex("7FA83A"), 0.06 * Ease.at(t, 1.6, 2.1) * (1 - Ease.at(t, TEAR, OVER))
		end,
	},
	draw = onlyOne,
	stay = 10,
	-- a field of cells that does not dry up. The one fly is still there
	after = function(d: D, t: number, c: any, depth: any)
		local f = Steps.stage(c)
		local mid = f.Position
		local long = if depth then depth.after else 10
		local r = if depth then depth.radius else 22
		local on = Ease.back(Ease.at(t, 0.5, 0.9)) * (1 - Ease.inCubic(Ease.at(t, long - 0.7, long)))
		if on <= 0.02 then
			return
		end
		local yaw = CFrame.new(mid + UP * 0.12) * f.Rotation
		pool(d, yaw, r * 0.27, on, t, 3, 12)
		for i = 1, if d.low then 5 else 12 do
			local first = i <= 6
			local a = (if first then i / 6 else (i + 0.5) / 6) * TAU + 0.52
			local far = r * (if first then 0.55 else 0.84) * (1 + 0.06 * (Ease.rand(i) - 0.5))
			local own = Ease.back(Ease.at(t, 0.5 + 0.05 * i, 0.8 + 0.05 * i)) * (1 - Ease.inCubic(Ease.at(t, long - 0.8, long - 0.1)))
			pool(d, yaw * CFrame.new(math.cos(a) * far, 0, math.sin(a) * far) * CFrame.Angles(0, Ease.rand(i * 3), 0), r * (if first then 0.19 else 0.14) * (0.8 + 0.4 * Ease.rand(i * 5)), own, t, i * 7, 5)
			if not first or i % 2 == 0 then
				-- what is left of the comb
				local p = yaw * CFrame.new(math.cos(a + 0.36) * far * 1.02, 0, math.sin(a + 0.36) * far * 1.02) * CFrame.Angles((Ease.rand(i * 11) - 0.5) * 0.7, i, (Ease.rand(i * 13) - 0.5) * 0.7)
				local high = (2 + 4.4 * Ease.rand(i * 17)) * own
				Devil.comb(d, p * CFrame.new(0, high * 0.5 - 0.4, 0), 1.6, high, if i % 2 == 0 then SHELL else PLATE, 1, "smooth")
				Devil.comb(d, p * CFrame.new(0, high - 0.35, 0), 1.2, 0.2, MOSS, 1)
			end
		end
		Devil.flies(d, CFrame.new(mid), t, { n = if d.low then 24 else 40, near = r * 0.2, far = r * 0.95, low = 1.4, high = 9, size = 0.7, dark = BLACK, glow = ACID, seed = 12, speed = 1.2, rise = on })
		local back = Ease.at(t, 1.2, 1.7) * on
		if back > 0.05 then
			-- it sits on the edge of the largest cell and washes its hands
			local p = yaw * CFrame.new(0, 1.5 + 5 * (1 - back), -r * 0.27)
			visitor(d, p * CFrame.Angles(0, 0.7 + math.floor(t * 0.9) * 1.1, 0), 2.2 * back, t, back < 1)
			d:light(p.Position + UP, LIME, 14, 1.0 * back)
		end
		d:emit("mist", CFrame.new(mid + UP * 0.8), Vector3.new(r * 1.7, 0.4, r * 1.7), 3, 1.7 * on, MURK)
		d:light(mid + UP * 3, ACID, r * 1.7, 1.2 * on)
	end,
	cues = {
		{ 0.0, "sound", "library.dark" }, { 0.08, "sound", "beelzebub.kid" }, { 0.5, "sound", "beelzebub.buzz" }, { 1.22, "sound", "any.lock" }, { 1.3, "vignette", 0.55, "0A1206" },
		{ 1.6, "sound", "beelzebub.swarm" }, { 1.6, "sound", "devil.choir" }, { 1.7, "shake", 0.3 }, { 1.86, "sound", "library.eyes" }, { 1.86, "shake", 0.5 }, { 1.98, "sound", "hush" },
		{ "hit", "sound", "library.slam" }, { "hit", "sound", "any.boom.big" }, { "hit", "sound", "beelzebub.burst" }, { "hit", "impact", 0.06 }, { "hit", "stop", 0.08 }, { "hit", "shake", 1 }, { "hit", "split", 0.8 }, { "hit", "haze", 0.4 },
		{ GROW, "sound", "any.dig" }, { GROW, "sound", "beelzebub.rot" }, { GROW, "shake", 0.9 }, { GROW + 0.08, "sound", "hit.land.big" }, { GROW + 0.16, "shake", 0.8 }, { GROW, "split", 0.5 },
		{ 3.0, "sound", "any.heave" }, { 3.02, "shake", 0.5 }, { JAWS, "sound", "library.crush" }, { JAWS, "sound", "any.clang" }, { JAWS, "impact", 0.06 }, { JAWS, "stop", 0.1 }, { JAWS, "shake", 1 }, { JAWS, "split", 0.8 },
		{ JAWS + 0.1, "sound", "any.tighten" }, { TEAR, "sound", "burst.S" }, { TEAR, "sound", "beelzebub.swarm" }, { TEAR, "sound", "beelzebub.roar" },
		{ TEAR, "impact", 0.05 }, { TEAR, "stop", 0.1 }, { TEAR, "shake", 1 }, { TEAR, "split", 1 }, { TEAR, "haze", 0.6 },
	},
}

-- what stays where he sowed. c.to, c.radius, c.time; c.enemy = it hurts players
Swarm["hivecrown.linger"] = {
	length = function(c: any): number
		return (c.time or 8) + 0.4
	end,
	draw = function(d: D, t: number, c: any)
		local r, long = c.radius or 12, c.time or 8
		local on = Ease.back(Ease.at(t, 0, 0.4)) * (1 - Ease.inCubic(Ease.at(t, long - 0.4, long + 0.2)))
		if on > 0.03 then
			local yaw = CFrame.new(c.to + UP * 0.12)
			pool(d, yaw, r * 0.46, on, t, 5, 8)
			for i = 1, 5 do
				local a = i / 5 * TAU
				pool(d, yaw * CFrame.new(math.cos(a) * r * 0.76, 0, math.sin(a) * r * 0.76), r * 0.22, on, t, i * 9, 3)
			end
			Devil.flies(d, CFrame.new(c.to), t, { n = 20, near = r * 0.2, far = r, low = 0.8, high = 5, size = 0.6, dark = BLACK, glow = ACID, seed = 3, speed = 1.2, rise = on })
			d:emit("mist", CFrame.new(c.to + UP * 0.6), Vector3.new(r * 2, 0.3, r * 2), 1.6, 1.2 * on, MURK)
		end
	end,
	cues = { { 0, "sound", "beelzebub.rot" } },
}

-- ───── when you have to fight him ─────
Swarm["hivecrown.wild1"] = { length = 2.4, draw = hatch, cues = { { 0.1, "sound", "beelzebub.swarm" }, { "hit", "sound", "any.boom" }, { "hit", "sound", "beelzebub.burst" }, { "hit", "shake", 0.8 }, { "hit", "split", 0.5 } } }
Swarm["hivecrown.wild2"] = { length = 2.4, draw = Swarm["hivecrown.breath"].draw, cues = { { 0.1, "sound", "beelzebub.swarm" }, { "hit", "sound", "beelzebub.roar" }, { "hit", "sound", "beelzebub.rot" }, { "hit", "shake", 0.7 } } }
Swarm["hivecrown.wild3"] = { length = Swarm["hivecrown.garden"].length, draw = sow, cues = { { 0.1, "sound", "beelzebub.rot" }, { "each", "sound", "beelzebub.burst" }, { "each", "shake", 0.35 } } }

return Swarm
