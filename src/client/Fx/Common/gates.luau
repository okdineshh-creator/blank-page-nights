--!strict
-- Barriers that crack and burst, bosses dropping in, and bosses that have had enough.
-- Barriers: c.root stands at the foot of the wall and faces the player, c.wide and c.tall are its size.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local S = require(script.Parent.Shapes)

type Draw = S.Draw
type Cast = S.Cast

local Ease = Kit.Ease
local along = Kit.Draw.along
local rand = Ease.rand
local UP = S.UP
local TAU = 2 * math.pi
local STONE, STONE_TOP = Color3.fromHex("57514C"), Color3.fromHex("8E8576") -- the paving of the places

local function flat(at: Vector3, lift: number?): CFrame
	return CFrame.new(at.X, at.Y + (lift or 0.14), at.Z)
end

-- One splinter of the wall: a thin blade of glowing glass, its point at the front (-z). It is white hot when it breaks off
-- and cools down to the colour of the area. The player stands in the rain of splinters, so one that comes too close to the
-- camera shrinks away before it can cover the view.
local function splinter(d: Draw, cf: CFrame, long: number, width: number, color: Color3, hot: Color3, alpha: number)
	long *= math.clamp(((d.eye.Position - cf.Position).Magnitude - 6) / 13, 0, 1)
	if long < 0.08 then
		return
	end
	local middle = cf * CFrame.new(0, 0, long * 0.6)
	d:disc(middle, long, color, alpha, width)
	if not d.low then
		d:disc(middle * CFrame.new(0, 0.05, 0) * CFrame.Angles(0, math.rad(width * 0.22), 0), long * 0.84, hot, alpha, width * 0.3)
	end
end

-- ───────────── a crack ─────────────
local function crack(d: Draw, t: number, c: Cast)
	local root = c.root :: CFrame
	local at = root * CFrame.new(0, 7, -0.6)
	local plane = at * CFrame.Angles(math.rad(-90), 0, 0)
	local open = Ease.outQuint(Ease.at(t, 0, 0.12))
	local gone = 1 - Ease.at(t, 0.45, 0.8)
	local n = if d.low then 5 else 8
	for i = 1, n do
		local a = (i + rand(c.seed + i) * 0.6) / n * TAU
		local far = (7 + 8 * rand(c.seed + i * 2)) * open
		local tip = (at * CFrame.new(math.cos(a) * far, math.sin(a) * far * 0.8, 0)).Position
		d:zap(at.Position, tip, 0.42, c.color.light, gone, c.seed + i, 0.16)
	end
	S.wave(d, plane, Ease.at(t, 0, 0.35), 1, 12, 0.7, c.color.light, 1)
	S.wave(d, plane, Ease.at(t, 0, 0.42), 1, 11, 4, c.color.main, 0.3)
	S.flare(d, c, at.Position, 8 * (1 - Ease.at(t, 0, 0.18)), 0.4, c.seed, root.Position.Y)
	for i = 1, if d.low then 4 else 10 do
		local s = c.seed + i * 3.3
		local a = rand(s) * TAU
		local go = Ease.outCubic(math.min(1, t / 0.8))
		local w = (1.6 + 2.2 * rand(s + 1)) * (1 - Ease.at(t, 0.5, 0.85))
		if w > 0.05 then
			local cf = at * CFrame.new(math.cos(a) * (2 + 7 * go), math.sin(a) * (2 + 5 * go) - 16 * t * t, -(2 + 9 * rand(s + 2)) * go) * CFrame.Angles(t * 7 * rand(s + 3), t * 8, s)
			splinter(d, cf, w, 19, c.color.main:Lerp(S.white, 0.7 * (1 - go)), c.color.light, 0.9)
		end
	end
end

-- ───────────── the whole wall bursts ─────────────
-- The world moves the big pieces of the wall away. This is the rest: splinters that hang for a moment and rain down
-- on the player's side, the flash, and the area's colour pouring out.
local function burst(d: Draw, t: number, c: Cast)
	local root = c.root :: CFrame
	local wide, tall = c.wide or 60, c.tall or 34
	local go = Ease.outCubic(Ease.at(t, 0.1, 1.5))
	local cols, rows = if d.low then 5 else 9, if d.low then 2 else 4
	for i = 1, cols do
		for k = 1, rows do
			local s = c.seed + i * 7.1 + k * 3.7
			local own = Ease.at(t, 1.1 + 0.5 * rand(s), 1.7 + 0.5 * rand(s))
			if own < 1 then
				local x = ((i - rand(s + 7)) / cols - 0.5) * wide
				local y = (k - rand(s + 8)) / rows * tall
				local push = 1 - math.min(1, Vector3.new(x, y - 8, 0).Magnitude / (wide * 0.6))
				local out = (6 + 30 * push + 12 * rand(s + 1)) * go
				local fall = 26 * math.max(0, t - 0.12) ^ 2
				local shake = if t < 0.1 then (rand(s + t * 90) - 0.5) * 0.7 else 0
				local high = math.max(0.4, y + (4 + 9 * push) * go - fall)
				local long = (2.4 + 4.6 * rand(s + 3) ^ 2) * (1 - own ^ 3)
				local spin = math.max(0, t - 0.1)
				local cf = root * CFrame.new(x * (1 + 0.35 * go) + shake, high, -out) * CFrame.Angles(math.rad(90) + spin * (5 * rand(s + 4) - 1), (rand(s + 6) - 0.5) * (5 + 5 * spin), spin * (4 * rand(s + 5) - 2))
				local heat = 1 - Ease.at(t, 0.08, 0.7)
				splinter(d, cf, long, 14 + 6 * rand(s + 2), c.color.main:Lerp(S.white, 0.75 * heat * heat), c.color.light, 0.5 + 0.4 * heat)
			end
		end
	end

	local heart = (root * CFrame.new(0, 9, -1)).Position
	local open = Ease.outQuint(Ease.at(t, 0, 0.08)) * (1 - Ease.inQuad(Ease.at(t, 0.12, 0.42)))
	S.flare(d, c, heart, 26 * open, 0.5 + 2.4 * t, 0.2, root.Position.Y)

	-- light breaks out between the pieces
	local colors = S.run(c)
	local rays, strong = if d.low then 6 else 13, if c.calm then 0.45 else 1
	for i = 1, rays do
		local s = c.seed + i * 4.7
		local a = (i + rand(s) * 0.7) / rays * TAU
		local dir = root:VectorToWorldSpace(Vector3.new(math.cos(a), math.sin(a) * 0.7 + 0.12, -0.35 - 0.9 * rand(s + 1)).Unit)
		local x = Ease.at(t, 0.05 * rand(s + 4), 0.42 + 0.34 * rand(s + 2))
		if x > 0 and x < 1 then
			local far = (16 + 26 * rand(s + 3)) * Ease.outQuint(x)
			local near = 1 + far * 0.75 * x * x
			local from, to = heart + dir * near, heart + dir * (near + far * (1 - x * 0.5))
			d:lick(from, from:Lerp(to, 0.33), from:Lerp(to, 0.66), to, 1 + 1.6 * rand(s + 5), 0.15, colors, S.RAY, strong * (1 - x * x))
		end
	end
	S.rush(d, c, heart, Ease.at(t, 0, 0.5), 9, 38, 26, c.color.light, 1, c.seed)
	local plane = CFrame.new(heart) * root.Rotation * CFrame.Angles(math.rad(-90), 0, 0)
	S.wave(d, plane, Ease.at(t, 0.03, 0.55), 3, 37, 2, c.color.light, 1, c.color.deep)
	S.wave(d, plane * CFrame.new(0, -0.1, 0), Ease.at(t, 0.03, 0.68), 2, 34, 7, c.color.main, 0.2)

	-- the colour of the area runs out over the floor toward the player
	local foot = root.Position
	S.wave(d, flat(foot, 0.26), Ease.at(t, 0.08, 1.05), 4, 60, 1.5, c.color.light, 1)
	S.wave(d, flat(foot, 0.2), Ease.at(t, 0.08, 1.15), 3, 57, 7, c.color.main, 0.16)
	S.flood(d, c, foot, t, { n = 9, wide = 2.6, from = 8, to = 52, width = 3.6, facing = root })
	S.scraps(d, heart, t - 0.08, { n = 26, seed = c.seed, speed = 60, up = 20, size = 1.6, life = 1.9, color = S.paper, color2 = c.color.light, fall = 7 })
	S.puffs(d, c, foot, t - 0.1, { n = 11, bunch = 3, size = 5.4, spread = 26, rise = 4, life = 1, alpha = 0.55, color = S.paper:Lerp(c.color.main, 0.25), seed = c.seed }) -- thin: the player stands in it
	S.soft(d, c, t, 0.02, "embers", heart, { n = 60, size = 0.8, colors = { S.white, c.color.light, c.color.main }, wide = Vector3.new(wide * 0.5, 12, 3), speed = { 8, 34 }, life = { 0.7, 1.9 }, rise = -3, seed = c.seed })
	d:light(heart, c.color.light, 60, 3 * open)
end

-- ───────────── a boss drops in ─────────────
-- c.hit: seconds until it lands. A shadow gathers on the floor, then the ground breaks.
local function enter(d: Draw, t: number, c: Cast)
	local size, land = c.size or 2, c.hit or 0.5
	local at = c.to :: Vector3
	local early = Ease.at(t, 0, land)
	if early < 1 then
		local r = 5.2 * size * (1.5 - 0.5 * early)
		d:disc(flat(at, 0.1), r * early, S.ink, 0.75 * early)
		d:ring(flat(at, 0.16), r, 0.45 * size, c.color.main, early)
		for i = 1, if d.low then 5 else 10 do
			local a = (i + rand(c.seed + i)) / 10 * TAU
			local dir = Vector3.new(math.cos(a), 0, math.sin(a))
			local far = 16 * size * (1 - Ease.inQuad(early)) + 3 * size
			d:cone(along(at + dir * (far + 3 * size) + UP * 0.3, -dir), 0.26 * size, 4 * size * Ease.bump(early), c.color.light, 1)
		end
		d:cone(along(at + UP * 34 * size * (1 - early) + UP * 7 * size, UP), 1.7 * size * early, 26 * size * early, c.color.main, 0.85)
		return
	end
	local late = t - land
	local gone = 1 - Ease.at(late, 1, 1.5)
	S.cracks(d, at, 15 * size, 9, Ease.outQuint(Ease.at(late, 0, 0.16)), S.ink, c.color.main, gone, c.seed, 4, 0.45)
	S.wave(d, flat(at, 0.3), Ease.at(late, 0, 0.6), 3 * size, 27 * size, 0.7 * size, S.white, 1)
	S.wave(d, flat(at, 0.2), Ease.at(late, 0, 0.7), 2 * size, 26 * size, 2 * size, c.color.main, 0.1)
	S.wave(d, flat(at, 0.26), Ease.at(late, 0.14, 0.95), 2 * size, 17 * size, 0.5 * size, c.color.light, 1)
	S.flood(d, c, at, late, { n = 11, wide = TAU, from = 5 * size, to = 25 * size, width = 1.9 * size, facing = CFrame.identity })
	local n = if d.low then 6 else 9
	for i = 1, n do
		local a = (i + rand(c.seed + i)) / n * TAU
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local up = Ease.outQuint(Ease.at(late, 0.01 * i, 0.12 + 0.01 * i)) * (1 - Ease.inQuad(Ease.at(late, 0.9, 1.4)))
		S.slab(d, at + dir * (5.4 + 1.6 * rand(c.seed + i * 3)) * size, dir, 2.6 * size, (3 + 2.4 * rand(c.seed + i * 5)) * size, up, STONE, STONE_TOP, 1, c.seed + i)
	end
	local flash = 1 - Ease.at(late, 0, 0.26)
	if flash > 0 then
		S.flare(d, c, at + UP * 3 * size, 13 * size * flash, 0.5 * size * flash, 0.15, at.Y)
	end
	S.puffs(d, c, at, late, { n = 15, bunch = 3, size = 4.1 * size, spread = 15 * size, rise = 4, life = 1.15, color = S.paper:Lerp(c.color.main, 0.22), seed = c.seed, up = 1.5 })
	S.soft(d, c, t, t - late, "embers", at + UP * 2, { n = 50, size = 0.9 * size, colors = { S.white, c.color.light, c.color.main }, wide = Vector3.new(9, 2, 9) * size, speed = { 10 * size, 38 * size }, life = { 0.7, 1.8 }, rise = 5, seed = c.seed })
	d:sparks(at, late, { n = 16, seed = c.seed, color = STONE_TOP, color2 = STONE:Lerp(c.color.main, 0.35), speed = 36 * size, spread = 0.24, gravity = 60, size = 1 * size, life = 1.1, kind = "box", mat = "stone" })
	d:light(at + UP * 4, c.color.light, 40 * size, 3.4 * flash)
end

-- ───────────── a boss has had enough ─────────────
-- One blow too many: the ground under it breaks, it staggers, and everything around leans towards it. c.hit: seconds until it roars.
local function broken(d: Draw, t: number, c: Cast)
	local size, roar = c.size or 2, c.hit or 1
	local at = c.to :: Vector3
	local gone = 1 - Ease.at(t, roar - 0.04, roar + 0.12)
	S.cracks(d, at, 11 * size, 8, Ease.outQuint(Ease.at(t, 0, 0.14)), S.ink, c.color.light, gone, c.seed, 4, 0.42)
	S.wave(d, flat(at, 0.3), Ease.at(t, 0, 0.42), 2 * size, 14 * size, 0.6 * size, S.white, 1)
	d:sparks(at + UP * 4 * size, t, { n = 14, seed = c.seed, color = c.color.light, color2 = c.color.main, speed = 40 * size, spread = 0.8, gravity = 70, size = 0.7 * size, life = 0.6, kind = "box" })

	-- it draws breath, and takes the light with it
	local breath = Ease.inQuad(Ease.at(t, 0.3, roar)) * gone
	if breath <= 0 then
		return
	end
	d:disc(flat(at, 0.1), 8.5 * size * breath, S.ink, 0.6 * breath)
	for k = 0, 2 do
		local x = Ease.at(t, 0.3 + 0.17 * k, 0.72 + 0.14 * k)
		if x > 0 and x < 1 then
			d:ring(flat(at, 0.16 + 0.02 * k), (20 - 15 * Ease.inQuad(x)) * size, 0.34 * size, c.color.main, Ease.bump(x))
		end
	end
	for i = 1, if d.low then 7 else 18 do
		local s = c.seed + i * 3.3
		local x = (t * (1.3 + 0.7 * rand(s)) + rand(s + 1)) % 1
		local a = (i + rand(s + 2)) / 18 * TAU
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local far = (5 + 19 * (1 - x * x)) * size
		d:cone(along(at + dir * far + UP * (1 + 8 * rand(s + 3)) * size, -dir), 0.13 * size, (2 + 3 * x) * size, c.color.light, 0.9 * breath * Ease.bump(x))
	end
	d:light(at + UP * 5 * size, c.color.main, 26 * size, 1.6 * breath)
end

-- The roar: the air goes out in rings, the floor in tongues of its colour, and what lay loose flies away from it.
local function rage(d: Draw, t: number, c: Cast)
	local size = c.size or 2
	local at = c.to :: Vector3
	local chest = at + UP * 5.5 * size
	local gone = 1 - Ease.at(t, 1.05, 1.6)
	S.cracks(d, at, 19 * size, 12, Ease.outQuint(Ease.at(t, 0, 0.2)), S.ink, c.color.main, gone, c.seed + 5, 5, 0.34)
	for k = 0, if d.low then 1 else 3 do
		local x = Ease.at(t, 0.16 * k, 0.16 * k + 0.6)
		S.wave(d, flat(at, 0.3 + 0.03 * k), x, 3 * size, (31 - 3 * k) * size, (0.95 - 0.17 * k) * size, if k == 0 then S.white else c.color.light, 1)
		if x > 0 and x < 1 then -- the same roar in the air
			d:ring(S.facing(d, c, chest), (3 + 15 * Ease.outQuint(x)) * size, 0.3 * size * (1 - x), c.color.light, 0.7 * (1 - x))
		end
	end
	S.wave(d, flat(at, 0.2), Ease.at(t, 0, 0.8), 2 * size, 29 * size, 3 * size, c.color.main, 0.14)
	S.flood(d, c, at, t, { n = 13, wide = TAU, from = 5 * size, to = 28 * size, width = 2 * size, facing = CFrame.identity })
	S.rush(d, c, chest, Ease.at(t, 0, 0.42), 6 * size, 30 * size, 28, c.color.light, 0.9, c.seed)
	local flash = 1 - Ease.at(t, 0, 0.24)
	if flash > 0 then
		S.flare(d, c, chest, 12 * size * flash, 0.5 * size * flash, 0.2, at.Y)
	end
	S.puffs(d, c, at, t, { n = 16, bunch = 3, size = 4.4 * size, spread = 19 * size, rise = 4, life = 1.2, color = S.paper:Lerp(c.color.main, 0.25), seed = c.seed, up = 1.4 })
	S.soft(d, c, t, 0, "embers", at + UP * 2 * size, { n = 60, size = 0.9 * size, colors = { S.white, c.color.light, c.color.main }, wide = Vector3.new(8, 3, 8) * size, speed = { 12 * size, 44 * size }, life = { 0.7, 1.9 }, rise = 9, seed = c.seed })
	d:sparks(at, t, { n = 18, seed = c.seed + 3, color = STONE_TOP, color2 = STONE:Lerp(c.color.main, 0.35), speed = 44 * size, spread = 0.3, gravity = 62, size = 0.9 * size, life = 1.1, kind = "box", mat = "stone" })
	d:light(chest, c.color.light, 42 * size, 3.2 * flash + 0.6 * gone)
end

return {
	bossBreak = {
		length = function(c: Cast): number
			return (c.hit or 1) + 0.12
		end,
		draw = broken,
		cues = { { 0, "sound", "boss.break" }, { 0, "shake", 0.55 }, { 0, "split", 0.6 } },
	},
	bossRage = {
		length = 1.75,
		draw = rage,
		cues = { { 0, "sound", "boss.rage" }, { 0, "shake", 1 }, { 0, "split", 0.9 }, { 0.03, "flash", "light" }, { 0.32, "shake", 0.55 } },
	},
	barrierCrack = { length = 0.86, draw = crack, cues = { { 0, "sound", "barrier.crack" }, { 0, "shake", 0.3 } } },
	barrierBreak = {
		length = 2.25,
		draw = burst,
		cues = { { 0, "sound", "barrier.break" }, { 0.05, "sound", "earth.crack" }, { 0.6, "sound", "any.slam" }, { 1.1, "sound", "earth.thud" }, { 0, "split", 1 }, { 0.02, "flash", "light" }, { 0, "shake", 0.8 } },
	},
	bossEnter = {
		length = function(c: Cast): number
			return (c.hit or 0.5) + 1.55
		end,
		draw = enter,
		cues = { { 0, "sound", "boss.fall" }, { "hit", "sound", "boss.land" }, { "hit", "shake", 0.7 }, { "hit", "split", 0.6 } },
	},
}
