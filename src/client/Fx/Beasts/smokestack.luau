--!strict
-- Smokestack's attacks: Cinder, Coal Lob and Open the Door, and the three it uses as a wild beast.
-- It fights like a crab: dead still, then a sudden dash sideways, then one punch that goes off like a lighter.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local Ease, Draw = Kit.Ease, Kit.Draw
type D = Kit.Draw

local hex = Color3.fromHex
local HOT, GLOW, FIRE, EMBER, DEEP = hex("FFE3A0"), hex("FFB23E"), hex("FF7A1A"), hex("F2522E"), hex("7A2F33")
local COAL, SOOT, HAZE = hex("2E2A38"), hex("4A3C46"), hex("8A6A6E")
local GLASS, GLASS_PALE, GLASS_DEEP = hex("8FE0D0"), hex("E6FFF8"), hex("2F8C86")
local UP = Vector3.new(0, 1, 0)

-- ───── pieces ─────
-- dark smoke with a burnt edge
local function smoke(d: D, c: any, at: Vector3, t: number, n: number, size: number, spread: number, life: number, seed: number)
	S.puffs(d, c, at, t, { n = n, size = size, spread = spread, rise = size * 0.9, life = life, color = SOOT, rim = COAL, seed = seed, alpha = 0.9 })
end

-- where something hot landed: a glowing pool that cools from the edge inward
local function pool(d: D, at: Vector3, t: number, radius: number, life: number, seed: number)
	if t <= 0 or t >= life then
		return
	end
	local x = t / life
	local r = radius * Ease.outQuint(math.min(1, t / 0.16))
	local floor = CFrame.new(at + UP * 0.09) * CFrame.Angles(0, seed, 0)
	d:disc(floor, r, COAL, 0.85 * (1 - x ^ 4))
	d:disc(floor * CFrame.new(0, 0.03, 0), r * 0.86 * (1 - x), EMBER, 1)
	d:disc(floor * CFrame.new(0, 0.06, 0), r * 0.62 * (1 - x) ^ 1.4, GLOW, 1)
	S.cracks(d, at + UP * 0.05, r * 1.5, 5, Ease.outQuint(math.min(1, t / 0.2)), COAL, EMBER:Lerp(GLOW, 1 - x), 1 - x, seed, 2)
end

-- one burning coal: a dark lump, light in its seams, fire behind it
local function coal(d: D, t: number, fly: (number) -> Vector3, x: number, size: number, seed: number)
	local at = fly(x)
	local back = fly(math.max(0, x - 0.05))
	local turn = CFrame.new(at) * CFrame.Angles(t * 9 + seed, t * 7, seed)
	d:ball(at, size * 1.16, GLOW, 1)
	d:box(turn, Vector3.new(1.02, 0.9, 0.96) * size, COAL, 1, "smooth")
	d:box(turn * CFrame.Angles(0.7, 0.6, 0.2), Vector3.new(0.92, 0.96, 0.9) * size, COAL, 1, "smooth")
	local n = if d.low then 3 else 7
	for i = 1, n do
		local own = x - i * 0.045
		if own > 0 then
			local p = fly(own)
			local w = size * (1.25 - i / n * 0.95)
			d:ball(p + UP * i * 0.07, w, if i < 3 then HOT elseif i < 5 then GLOW else EMBER, 1 - i / n * 0.6)
		end
	end
	d:light(at + (at - back), GLOW, 12, 1.6)
end

-- a coal goes off: a crown of flames, broken bits, one hot ring
local function blast(d: D, c: any, at: Vector3, h: number, size: number, seed: number, flames: number)
	if h <= 0 or h > 1.2 then
		return
	end
	pool(d, at, h, size * 0.72, 1.2, seed)
	S.wave(d, CFrame.new(at + UP * 0.16), Ease.at(h, 0, 0.34), size * 0.3, size * 1.25, size * 0.3, HOT, 1, EMBER)
	d:ball(at + UP * size * 0.24, size * (0.5 + 0.9 * Ease.outQuad(Ease.at(h, 0, 0.1))), HOT, 1 - Ease.at(h, 0.03, 0.14))
	local n = if d.low then math.ceil(flames * 0.5) else flames
	for i = 1, n do
		local a = i / n * 2 * math.pi + seed
		local out = Vector3.new(math.cos(a), 0, math.sin(a))
		S.flame(d, c, at + out * size * 0.34, size * 0.34, size * (0.8 + 0.4 * Ease.rand(seed + i)), Ease.at(h, 0.015 * i, 0.5 + 0.02 * i), h, i + seed, out * 0.3)
	end
	d:sparks(at + UP, h, { n = math.floor(4 + size), seed = seed, color = COAL, color2 = DEEP, speed = 14 + size, spread = 0.36, gravity = 58, size = size * 0.1, life = 0.7, kind = "box", mat = "smooth" })
	d:sparks(at + UP, h, { n = math.floor(6 + size * 1.4), seed = seed + 3, color = HOT, color2 = EMBER, speed = 18 + size * 1.4, spread = 0.46, gravity = 34, size = 0.24, long = 4, life = 0.6 })
	d:light(at + UP * 3, GLOW, size * 4, 3 * (1 - Ease.at(h, 0, 0.45)))
end

-- glass that has just been hit. at = middle, half = how far it reaches along x and z of cf
local function shards(d: D, c: any, cf: CFrame, h: number, half: Vector3, n: number, seed: number, push: number)
	if h < 0 or h > 1.5 then
		return
	end
	local count = if d.low then math.ceil(n * 0.4) else n
	for i = 1, count do
		local s = seed + i * 3.17
		local r1, r2, r3 = Ease.rand(s), Ease.rand(s + 1), Ease.rand(s + 2)
		local own = h / (0.85 + 0.6 * r3)
		if own < 1 then
			local a, r = r1 * 2 * math.pi, math.sqrt(r2)
			local from = Vector3.new(math.cos(a) * r * half.X, half.Y * (0.3 + 0.7 * r3) * (1 - r * 0.6), math.sin(a) * r * half.Z)
			local out = Vector3.new(from.X / half.X, 0.5 + 1.1 * r3, from.Z / half.Z)
			local p = from + out * push * h - Vector3.new(0, 26 * h * h, 0)
			if p.Y > -0.2 then
				local big = (0.9 + 2.3 * r2 * r2) * (1 - own ^ 3) * math.min(half.X, 9) / 8
				local turn = cf * CFrame.new(p) * CFrame.Angles(s + h * (3 + 5 * r1), s * 2 + h * 4 * r2, s + h * 6 * r3)
				local clear = S.clear(d, c, turn.Position, if i % 3 == 0 then 24 else 12)
				if i % 3 == 0 then
					-- a small one that catches the light
					d:box(turn, Vector3.new(big * 0.5, big * 0.9, 0.1), GLASS_PALE, 0.95 * clear, "neon")
				else
					d:box(turn, Vector3.new(big, big * 1.7, 0.12 + big * 0.05), if i % 3 == 1 then GLASS else GLASS_DEEP, 0.72 * clear, "glass")
				end
				if i % 4 == 0 then
					d:ball((cf * CFrame.new(p)).Position, big * 0.34, HOT, 1 - own)
				end
			end
		end
	end
end

-- molten glass, then cold. cool 0 = just out of the furnace, 1 = clear
local function molten(d: D, at: CFrame, size: Vector3, cool: number, k: number)
	local skin = if cool < 0.5 then FIRE:Lerp(EMBER, cool * 1.4) else GLASS_DEEP:Lerp(GLASS, math.min(1, (cool - 0.5) * 2.4))
	if cool < 0.5 then
		d:ball(at * CFrame.new(0, -0.05, 0), size, skin, 1)
		d:ball(at * CFrame.new(size.X * 0.06 * math.sin(k), size.Y * 0.16, size.Z * 0.05), size * 0.8, GLOW:Lerp(FIRE, cool * 1.8), 1)
	else
		d:ball(at, size, skin, 0.42, "glass")
		d:ball(at * CFrame.new(0, -size.Y * 0.1, 0), size * 0.66, EMBER, 0.8 * (1 - cool) * 2)
	end
end

-- ───── ways to move ─────
-- stands still, then is suddenly somewhere else. The walk is sideways, so while it dashes its feet point along the arc
local BEAT = 1.2
local function spot(i: number): (number, number)
	return (if i % 2 == 0 then 1 else -1) * (22 + 52 * Ease.rand(i * 3.7)), 9 + 3.4 * Ease.rand(i * 5.1)
end
local function scuttle(t: number, c: any): CFrame
	local k = math.floor(t / BEAT)
	local x = t - k * BEAT
	local a0, r0 = spot(k - 1)
	local a1, r1 = spot(k)
	local go = Ease.smooth(Ease.at(x, 0, 0.36))
	local turn = Steps.span(x, 0, 0.1, 0.32, 0.46)
	local to = c.target()
	return Steps.facing(Steps.around(c, a0 + (a1 - a0) * go, r0 + (r1 - r0) * go), to, c.home) * CFrame.Angles(0, math.rad(-82 * turn), 0)
end

-- a curve around the enemy that ends within reach of the big claw
local REACH = 4.4
local function dash(t: number, c: any): CFrame
	local to = c.target()
	local dir, far = Steps.toward(c, to)
	local x = Ease.smooth(Ease.at(t, c.hit * 0.06, c.hit * 0.7))
	local away = Ease.outCubic(Ease.at(t, c.hit + 0.12, c.hit + 0.4))
	local side = if (c.seed or 0) % 2 < 1 then 1 else -1
	local swing = math.rad(side * (58 * x + 16 * away) * math.clamp(far / 10, 0.4, 1))
	local r = far + (REACH - far) * x + 3.4 * away
	local at = to - CFrame.Angles(0, swing, 0):VectorToWorldSpace(dir) * r
	return Steps.facing(Vector3.new(at.X, c.root.Y, at.Z), to, c.root)
end

local Smokestack = {}
Smokestack["smokestack.fight"] = { move = scuttle }

-- ───── Cinder ─────
Smokestack["smokestack.basic"] = {
	length = function(c: any): number
		return c.hit + 0.75
	end,
	move = function(t: number, c: any): CFrame?
		return if t < c.hit + 0.42 then dash(t, c) else nil
	end,
	draw = function(d: D, t: number, c: any)
		local to = c.target()
		-- iron feet on stone: a line of sparks along the curve
		local n = if d.low then 5 else 11
		for i = 1, n do
			local when = c.hit * (0.08 + 0.62 * i / n)
			local own = t - when
			if own > 0 and own < 0.4 then
				local cf = dash(when, c)
				local at = (cf * CFrame.new(if i % 2 == 0 then 2.3 else -2.3, 0.15, 0)).Position
				d:sparks(at, own, { n = 4, seed = i, color = HOT, color2 = FIRE, up = UP - cf.RightVector * (if (c.seed or 0) % 2 < 1 then 1 else -1), speed = 13, spread = 0.2, gravity = 40, size = 0.16, long = 4, life = 0.32 })
				d:ball(at, Vector3.new(1.5, 0.16, 1.5) * (1 - own / 0.4), FIRE, 0.9)
			end
		end
		local h = t - c.hit
		local cf = dash(c.hit, c)
		local punch = -cf.LookVector * -1
		-- the claw comes round, red hot
		local swing = Ease.at(t, c.hit - 0.09, c.hit + 0.13)
		if swing > 0 and swing < 1 then
			local arc = cf * CFrame.new(0, 2.3, -0.4) * CFrame.Angles(0, math.rad(Ease.lerp(-64, 34, Ease.outCubic(swing))), math.rad(-14))
			S.blade(d, arc, 6, 34 + 100 * Ease.bump(swing), 2, HOT, 1 - swing ^ 3, EMBER, 4)
		end
		if h >= 0 then
			-- snap: a spark, and everything in front of the claw catches fire
			local at = S.chest(to) - cf.LookVector * 1.2
			local x = Ease.at(h, 0, 0.18)
			S.split(d, c, 0.6 * (1 - x), 0.8 * (1 - x), function(off, color, alpha)
				S.star(d, c, at + off, 6 * Ease.outQuint(math.min(1, x * 2)), color, alpha, 0.5, 6, 0.09)
			end)
			d:ball(at, 1.4 + 3.4 * Ease.outQuad(x), HOT, 1 - x)
			for i = 1, if d.low then 3 else 6 do
				local side = (i - 3.5) * 0.26
				local dir = (cf * CFrame.Angles(0, -side, 0)).LookVector
				local far = 2 + 5.4 * Ease.outCubic(Ease.at(h, 0, 0.26)) * (0.7 + 0.3 * Ease.rand(i + c.seed))
				local w = 1.9 * (1 - Ease.at(h, 0.12, 0.42)) * (1 - math.abs(side) * 0.5)
				if w > 0.05 then
					S.drop(d, c, Draw.along(at + dir * far * 0.55 + UP * 0.5 * h, dir + UP * 0.12), w, far * 0.8, EMBER, GLOW, HOT, 1)
				end
			end
			d:sparks(at, h, { n = 16, seed = c.seed, color = HOT, color2 = EMBER, up = punch + UP * 0.35, speed = 30, spread = 0.2, gravity = 38, size = 0.26, long = 4, life = 0.55 })
			S.wave(d, S.ground(c, to, 0.14), Ease.at(h, 0, 0.32), 1, 7.5, 1.3, GLOW, 1, DEEP)
			smoke(d, c, at + cf.LookVector * 2, h - 0.06, 5, 1.7, 2.6, 0.6, c.seed)
			d:light(at, GLOW, 18, 3 * (1 - Ease.at(h, 0, 0.3)))
		end
	end,
	cues = { { 0.05, "sound", "smokestack.scuttle" }, { "hit", "sound", "smokestack.snap" }, { "hit", "shake", 0.24 }, { "hit", "split", 0.25 }, { "hit", "burst" } },
}

-- ───── Coal Lob ─────
-- every coal leaves the chimney this long before it lands
local AIR = 0.6
local function lob(d: D, t: number, c: any, air: number, flames: number)
	local n = c.attack.count or 3
	for i = 1, n do
		local hit = S.hit(c, i)
		local go = hit.t - air
		local since = t - go
		local mouth = c.socket("Chimney").Position
		-- the chimney kicks: a hot flash and a fat ring of smoke
		if since > 0 and since < 0.5 then
			local x = since / 0.5
			S.star(d, c, mouth + UP * 0.6, 2.6 * (1 - Ease.at(since, 0, 0.14)), HOT, 1, i, 6, 0.12)
			d:ring(CFrame.new(mouth + UP * (0.5 + 3.4 * Ease.outQuad(x))), 0.8 + 1.7 * x, 0.8 * (1 - x), HAZE, 1 - x * x)
			smoke(d, c, mouth, since, 4, 1.4, 1.5, 0.5, i)
		end
		if since > 0 and t < hit.t then
			local a = c.lobFrom and c.lobFrom[i] or mouth
			if not c.lobFrom then
				c.lobFrom = {}
			end
			c.lobFrom[i] = a
			local high = 9 + 2 * Ease.rand(i)
			local function fly(x: number): Vector3
				return a:Lerp(hit.at + UP * 0.6, x) + UP * (4 * high * x * (1 - x))
			end
			coal(d, t, fly, since / air, 1.9, i)
			-- its shadow comes first
			d:disc(CFrame.new(hit.at + UP * 0.08), (c.attack.radius or 6) * 0.45 * (since / air), COAL, 0.35)
		end
		blast(d, c, hit.at, t - hit.t, (c.attack.radius or 6) * (if i == n then 1.18 else 0.95), i + (c.seed or 0), if i == n then flames + 2 else flames)
	end
end

Smokestack["smokestack.special"] = {
	length = function(c: any): number
		return S.last(c) + 1.15
	end,
	-- digs its feet in; every cough pushes it back
	move = function(t: number, c: any): CFrame?
		local last = S.last(c)
		if t > last + 0.2 then
			return nil
		end
		local dir = Steps.toward(c, c.to)
		local back = 0
		for i = 1, c.attack.count or 3 do
			back += 0.9 * Ease.outQuint(Ease.at(t, S.hit(c, i).t - AIR, S.hit(c, i).t - AIR + 0.2))
		end
		return Steps.facing(c.root.Position - dir * back, c.root.Position + dir * 99, c.root)
	end,
	draw = function(d: D, t: number, c: any)
		lob(d, t, c, AIR, 3)
	end,
	cues = { { 0.2, "sound", "smokestack.cough" }, { 0.45, "sound", "smokestack.cough" }, { 0.7, "sound", "smokestack.cough" }, { "hit", "sound", "fire.burst" }, { "hit", "shake", 0.3 }, { "hit", "split", 0.3 }, { "last", "stop", 0.07 }, { "last", "impact", 0.05 }, { "last", "shake", 0.45 } },
}

-- ───── wild ─────
Smokestack["smokestack.wild1"] = {
	length = function(c: any): number
		return S.last(c) + 1.15
	end,
	draw = function(d: D, t: number, c: any)
		lob(d, t, c, 0.8, 3)
	end,
	cues = { { 0.4, "sound", "smokestack.cough" }, { "hit", "sound", "fire.burst" }, { "hit", "shake", 0.35 } },
}

-- claps, and a half circle of fire runs away from the clap
Smokestack["smokestack.wild2"] = {
	length = function(c: any): number
		return c.hit + 0.9
	end,
	draw = function(d: D, t: number, c: any)
		local range, angle = c.attack.range or 16, c.attack.angle or 110
		local claw = c.socket("Claw").Position
		if t < c.hit then
			-- the claw heats up
			local x = Ease.at(t, c.hit * 0.15, c.hit)
			d:ball(claw, 1.6 * x, GLOW, 0.6 * x)
			d:motes(CFrame.new(claw - UP), t, { n = 12, radius = 2.4, height = 3, color = HOT, size = 0.3, period = 0.6, alpha = x })
			d:light(claw, GLOW, 14, 2 * x)
			return
		end
		local h = t - c.hit
		local root = c.root * CFrame.new(0, 0.16, 0)
		local x = Ease.at(h, 0, 0.42)
		S.star(d, c, claw, 7 * (1 - Ease.at(h, 0, 0.16)), HOT, 1, 0.4, 8, 0.08)
		for ring = 0, 2 do
			S.wave(d, root * CFrame.new(0, 0.5 + ring * 0.9, 0), Ease.at(h, ring * 0.05, 0.44 + ring * 0.05), 3, range, 2.6 - ring * 0.6, if ring == 0 then HOT else GLOW, 1, EMBER, angle)
		end
		local n = if d.low then 6 else 13
		for i = 1, n do
			local a = math.rad(angle * ((i - 0.5) / n - 0.5))
			local dir = (c.root * CFrame.Angles(0, a, 0)).LookVector
			local r = 3 + (range - 3) * Ease.outCubic(x)
			S.flame(d, c, c.root.Position + dir * r, 1.7, 3.4 + 1.4 * Ease.rand(i), Ease.at(h, 0.02, 0.62), t, i, dir * 0.6)
		end
		d:sparks(claw, h, { n = 26, seed = 4, color = HOT, color2 = EMBER, up = c.root.LookVector + UP * 0.3, speed = 34, spread = 0.34, gravity = 30, size = 0.3, long = 4, life = 0.6 })
		d:light(c.root.Position + c.root.LookVector * 8 + UP * 3, GLOW, 34, 3 * (1 - x))
	end,
	cues = { { "hit", "sound", "smokestack.snap" }, { "hit", "shake", 0.4 }, { "hit", "split", 0.3 } },
}

-- the door opens for a second: a river of glass down one line, then it cracks from end to end
Smokestack["smokestack.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.4
	end,
	draw = function(d: D, t: number, c: any)
		local dir = Steps.toward(c, c.to)
		local range, wide = c.attack.range or 60, (c.attack.radius or 7)
		local door = c.root.Position + dir * 3.4
		local go = Ease.at(t, c.hit * 0.52, c.hit * 0.9)
		local cool = Ease.at(t, c.hit * 0.78, c.hit * 0.98)
		local n = if d.low then 7 else 12
		if go > 0 and t < c.hit + 0.04 then
			for i = 1, n do
				local x = (i - 0.5) / n
				local own = Ease.outCubic(Ease.at(go, x * 0.8, x * 0.8 + 0.2))
				if own > 0.02 then
					local w = wide * (1.5 + 0.3 * math.sin(i * 2.3)) * own
					molten(d, CFrame.new(door + dir * (range * x) + UP * 0.3) * CFrame.Angles(0, i, 0), Vector3.new(w, 3.4 * own, w), cool, i)
				end
			end
			local head = door + dir * range * go
			d:light(head + UP * 2, GLOW, 26, 2.4 * (1 - cool))
			smoke(d, c, head, (t * 4) % 1 * 0.5, 4, 2.4, 3, 0.5, math.floor(t * 4))
		end
		local h = t - c.hit
		if h >= 0 then
			for i = 1, if d.low then 3 else 6 do
				local x = (i - 0.5) / 6
				local at = door + dir * range * x
				shards(d, c, Steps.facing(at, at + dir, c.root), h - x * 0.16, Vector3.new(wide, 3, range / 12), 11, i * 9, 15)
			end
			S.wave(d, CFrame.new(door + dir * range * 0.3 + UP * 0.3), Ease.at(h, 0, 0.5), 2, 26, 4, GLASS_PALE, 1, GLASS_DEEP)
		end
	end,
	cues = { { 0.85, "sound", "smokestack.door" }, { 0.85, "shake", 0.3 }, { "hit", "sound", "glass.shatter" }, { "hit", "shake", 0.6 }, { "hit", "split", 0.4 }, { "hit", "burst" } },
}

-- ───── Open the Door ─────
-- 0.0 it comes skidding in from the side, 0.62 knock, 0.78 knock, a breath
-- 1.0 the door flies open: a river of molten glass rolls over everyone and turns clear
-- 1.7 silence. Nobody can move. 2.0 one small tap with the claw
local BIG = 3.9
local START = 20

local function openTheDoor(d: D, t: number, c: any)
	local f = Steps.stage(c)
	local mid = f.Position
	-- the skid
	if t < 0.9 then
		for i = 1, if d.low then 5 else 12 do
			local when = 0.03 + 0.035 * i
			local own = t - when
			if own > 0 and own < 0.5 then
				local x = 36 * (1 - Ease.outCubic(Ease.at(when, 0, 0.44)))
				local at = (f * CFrame.new(x - 7, 0.2, START - 4 + (i % 3) * 3)).Position
				d:sparks(at, own, { n = 6, seed = i, color = HOT, color2 = FIRE, up = -f.RightVector + UP * 0.7, speed = 30, spread = 0.16, gravity = 46, size = 0.5, long = 5, life = 0.45 })
				d:ball(CFrame.new(at) * f.Rotation, Vector3.new(6, 0.2, 1) * (1 - own / 0.5), GLOW, 1)
			end
		end
		S.puffs(d, c, (f * CFrame.new(-9, 0, START + 2)).Position, t - 0.34, { n = 7, size = 3.4, spread = 9, rise = 2, life = 0.5, color = HAZE, rim = SOOT, seed = 3, alpha = 0.8 })
	end
	local door = c.socket("Door")
	local out = -f.LookVector * -1
	-- light in the cracks, brighter with every knock
	local leak = Ease.at(t, 0.6, 0.66) * 0.35 + Ease.at(t, 0.76, 0.98) * 0.65
	if t > 0.6 and t < 1.02 then
		for i = -2, 2 do
			local dir = (door * CFrame.Angles(0.14 * (i % 2), i * 0.24, 0)).LookVector
			d:ball(Draw.along(door.Position + dir * 5 * leak, dir), Vector3.new(0.7, 14 * leak, 0.7), HOT, 0.55 * leak)
		end
		for k, when in { 0.62, 0.78 } do
			local x = Ease.at(t, when, when + 0.22)
			S.wave(d, S.facing(d, c, c.socket("Claw").Position), x, 0.6, 5, 0.9, HOT, 1, EMBER)
		end
		d:light(door.Position + out * 4, GLOW, 34, 2.5 * leak)
	end
	-- open: a blast of light, then the river
	local pour = t - 1
	if pour > 0 and t < 2.04 then
		local x = Ease.at(pour, 0, 0.34)
		if x < 1 then
			S.split(d, c, 2.4 * (1 - x), 0.7 * (1 - x), function(off, color, alpha)
				S.star(d, c, door.Position + out * 2 + off, 30 * Ease.outQuint(math.min(1, x * 2)), color, alpha, 0.1, 10, 0.05)
			end)
			for i = 1, if d.low then 5 else 10 do
				local a = i / 10 * 2 * math.pi
				local dir = (CFrame.lookAt(Vector3.zero, out - UP * 0.35) * CFrame.new(math.cos(a) * 0.42, math.sin(a) * 0.42, -1)).Position.Unit
				d:ball(Draw.along(door.Position + dir * 17 * x, dir), Vector3.new(1.6, 34 * x, 1.6), if i % 2 == 0 then HOT else GLOW, 0.7 * (1 - x))
			end
		end
		local cool = Ease.at(t, 1.5, 1.86)
		local reach = Ease.outQuad(Ease.at(pour, 0.04, 0.6))
		-- from the door down to the ground
		local lip, foot = door.Position + out * 1.5, (f * CFrame.new(0, 2, START - 15)).Position
		for i = 0, if d.low then 4 else 7 do
			local k = i / 7
			local own = Ease.outCubic(Ease.at(pour, k * 0.16, k * 0.16 + 0.12))
			if own > 0.02 then
				local p = lip:Lerp(foot, k) + UP * (4 * 2.2 * k * (1 - k)) - UP * 3 * k * k
				local w = (5.4 + 4 * k) * own
				molten(d, CFrame.new(p) * f.Rotation, Vector3.new(w, w * 0.86, w * 1.1), cool, i)
			end
		end
		-- over the field: one long swell, and lobes that push ahead of it
		if reach > 0.02 then
			local w = 19 * reach
			molten(d, f * CFrame.new(0, 0.4, 7 - 9 * reach), Vector3.new(w * 2.1, 13 * reach, w * 2), cool, 1)
			local n = if d.low then 6 else 13
			for i = 1, n do
				local a = (i / n - 0.5) * 2 * math.pi * 0.94
				local wob = 1 + 0.1 * math.sin(t * 9 * (1 - cool) + i * 2)
				local at = f * CFrame.new(0, 0.2, 7 - 9 * reach) * CFrame.Angles(0, -a, 0) * CFrame.new(0, 0, -w * 0.94 * wob)
				molten(d, at, Vector3.new(9.5, 6.4, 9.5) * reach * (0.8 + 0.4 * Ease.rand(i)), cool, i)
			end
			-- shine on the cold glass, and bubbles that got stuck
			if cool > 0.5 then
				local clear = (cool - 0.5) * 2
				for i = 1, 4 do
					local at = f * CFrame.new(-9 + i * 1.5, 6.1 - i * 0.55, -2 + i * 2.4) * CFrame.Angles(0.5, 0.5, 0.5)
					d:ball(at, Vector3.new(5.5 - i, 0.24, 0.8), S.white, 0.9 * clear)
				end
				for i = 1, if d.low then 6 else 16 do
					local a, r = i * 2.4, 15 * math.sqrt(i / 16)
					d:ball((f * CFrame.new(math.cos(a) * r, 1.4 + 3 * Ease.rand(i), math.sin(a) * r - 2)).Position, 0.4 + 0.6 * Ease.rand(i + 4), GLASS_PALE, 0.7 * clear, "glass")
				end
				d:motes(f, t, { n = 22, radius = 18, height = 13, color = GLASS_PALE, size = 0.4, period = 2.6, alpha = clear })
			end
			d:light(mid + UP * 9, GLOW, 60, 3.4 * (1 - cool))
			d:light(mid + UP * 9, GLASS_PALE, 46, 1.5 * cool)
		end
		-- sparks jump off the front of it
		if pour > 0.1 and cool <= 0 then
			d:sparks(f * CFrame.new(0, 3, 4 - 20 * reach), pour - 0.1, { n = 24, seed = 8, color = HOT, color2 = FIRE, speed = 30, spread = 0.5, gravity = 44, size = 0.6, long = 3, life = 0.55, from = 8 })
		end
	end
	-- tap
	local h = t - 2
	if h < 0 then
		return
	end
	local tip = (f * CFrame.new(3.4, 6, START - 14)).Position
	local crack = Ease.at(h, 0, 0.05)
	if h < 0.1 then
		-- for one moment it is only cracked
		for i = 1, if d.low then 7 else 16 do
			local a = i / 16 * 2 * math.pi
			local last = tip
			for k = 1, 3 do
				local nxt = tip + f:VectorToWorldSpace(Vector3.new(math.cos(a + math.sin(i * k * 2.1) * 0.4), 0.05 * math.sin(i + k), math.sin(a + math.sin(i * k * 2.1) * 0.4)) * 7.5 * k * crack)
				d:beam(last, nxt - UP * k * k * 0.35, 0.42 - 0.09 * k, S.white, 1)
				last = nxt - UP * k * k * 0.35
			end
		end
	end
	local x = Ease.at(h, 0.03, 0.34)
	S.split(d, c, 3 * (1 - x), 0.8 * (1 - x), function(off, color, alpha)
		S.star(d, c, tip + off, 44 * Ease.outQuint(math.min(1, x * 1.8)), color, alpha, 0.35, 8, 0.045)
	end)
	shards(d, c, f * CFrame.new(0, 0, -2), h - 0.04, Vector3.new(19, 9, 18), 112, 3, 21)
	d:ball(mid + UP * 5, 6 + 40 * Ease.outQuad(Ease.at(h, 0.03, 0.16)), GLASS_PALE, 0.85 * (1 - Ease.at(h, 0.05, 0.2)) * Ease.at(h, 0.02, 0.04))
	for ring = 0, 1 do
		S.wave(d, CFrame.new(mid + UP * (0.4 + ring)), Ease.at(h, 0.03 + ring * 0.1, 0.6 + ring * 0.16), 8, 56, 6.5 - ring * 3, if ring == 0 then GLASS_PALE else HOT, 1, if ring == 0 then GLASS_DEEP else EMBER)
	end
	-- glitter comes down for a long time
	for i = 1, if d.low then 14 else 44 do
		local s = i * 4.1
		local life = Ease.at(h, 0.12 + 0.3 * Ease.rand(s), 1.2)
		if life > 0 and life < 1 then
			local a, r = Ease.rand(s + 1) * 2 * math.pi, 26 * math.sqrt(Ease.rand(s + 2))
			local y = 17 * Ease.rand(s + 3) * (1 - life * 0.8)
			local blink = 0.35 + 0.65 * math.abs(math.sin(t * 14 + s))
			d:box(CFrame.new(mid + Vector3.new(math.cos(a) * r, y + 0.4, math.sin(a) * r)) * CFrame.Angles(t * 5 + s, t * 4, s), Vector3.new(0.5, 0.8, 0.08) * blink, GLASS_PALE, 1 - life ^ 3, "neon")
		end
	end
	-- and the owner shuts the door
	local slam = t - 2.44
	S.wave(d, S.facing(d, c, door.Position), Ease.at(slam, 0, 0.24), 2, 9, 1.4, GLOW, 1, EMBER)
	d:light(mid + UP * 12, GLASS_PALE, 60, 3 * (1 - Ease.at(h, 0, 0.6)) + 0.6)
end

Smokestack["smokestack.ultimate"] = {
	length = 3.2,
	hit = 2,
	draw = openTheDoor,
	cues = {
		{ 0, "sound", "smokestack.skid" }, { 0.1, "shake", 0.4 }, { 0.62, "sound", "smokestack.knock" }, { 0.78, "sound", "smokestack.knock" }, { 1, "sound", "smokestack.door" }, { 1, "shake", 0.9 }, { 1, "split", 0.6 }, { 1.5, "sound", "glass.cool" },
		{ "hit", "sound", "smokestack.tap" }, { "hit", "impact", 0.06 }, { "hit", "stop", 0.12 }, { "hit", "sound", "glass.shatter" }, { "hit", "shake", 1 }, { "hit", "split", 1 }, { "hit", "flash", "E6FFF8" }, { "hit", "burst" }, { 2.44, "sound", "smokestack.knock" },
	},
	scene = {
		beast = function(t: number, c: any): (CFrame?, number)
			local x = 36 * (1 - Ease.outCubic(Ease.at(t, 0, 0.44)))
			return Steps.stage(c) * CFrame.new(x, 0, START), BIG
		end,
		camera = function(t: number, c: any): (Vector3, Vector3, number, number)
			local f = Steps.stage(c)
			if t < 1 then
				-- it skids into the picture and stops with its face right in front of us; then the camera climbs to the door
				local up = Ease.smooth(Ease.at(t, 0.44, 0.74))
				local push = Ease.smooth(Ease.at(t, 0.74, 1))
				local eye = (f * Vector3.new(-14, 3.2, START - 25)):Lerp(f * Vector3.new(-8, 11 + 1.5 * push, START - 24 + 4 * push), up)
				local look = (f * Vector3.new(2 + 16 * (1 - Ease.outCubic(Ease.at(t, 0, 0.44))), 7, START - 4)):Lerp(f * Vector3.new(0, 11 + push, START - 4), up)
				return eye, look, 66 - 10 * up - 6 * push, -8 * (1 - up)
			elseif t < 1.66 then
				-- from the side, low: the river comes down over everyone and rolls toward the camera
				local x = Ease.smooth(Ease.at(t, 1, 1.66))
				return f * Vector3.new(-29, 6 + 5 * x, -15 - 3 * x), f * Vector3.new(0, 7 - 2 * x, 8 - 5 * x), 60, 4
			elseif t < 2.02 then
				-- quiet: the claw above the glass
				local x = Ease.smooth(Ease.at(t, 1.66, 2))
				return f * Vector3.new(-18 + 3 * x, 11 - x, -14 + 3 * x), f * Vector3.new(1, 9.5 - x, START - 9), 56 - 6 * x, -4
			end
			local out = Ease.outCubic(Ease.at(t, 2.02, 2.4))
			local drift = Ease.at(t, 2.02, 3.2)
			return (f * Vector3.new(-15, 10, -11)):Lerp(f * Vector3.new(18 - 7 * drift, 9 + 3 * drift, -30), out), (f * Vector3.new(2, 7.5, START - 10)):Lerp(f * Vector3.new(0, 9, 6), out), 50 + 18 * out, -4 + 8 * out
		end,
		dim = function(t: number): number
			return 0.5 * Steps.span(t, 0.5, 0.95, 1, 1.05) + 0.45 * Steps.span(t, 1.05, 1.3, 1.5, 1.8) + 0.3 * Steps.span(t, 1.66, 1.8, 2, 2.04)
		end,
	},
}

return Smokestack
