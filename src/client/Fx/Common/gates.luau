--!strict
-- Barriers that crack and burst, and bosses dropping in.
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
local GLASS, EDGE = Color3.fromHex("2A2440"), Color3.fromHex("8E7FC4")
local STONE, STONE_TOP = Color3.fromHex("5E5470"), Color3.fromHex("A79BB8")

local function flat(at: Vector3, lift: number?): CFrame
	return CFrame.new(at.X, at.Y + (lift or 0.14), at.Z)
end

-- One broken piece of the wall: dark glass with a lit edge. The player stands in the rain of pieces, so one that comes too
-- close to the camera shrinks away before it can cover the view.
local function pane(d: Draw, cf: CFrame, width: number, height: number, light: Color3, alpha: number)
	local room = math.clamp(((d.eye.Position - cf.Position).Magnitude - 6) / 13, 0, 1)
	width, height = width * room, height * room
	if width < 0.05 then
		return
	end
	d:box(cf, Vector3.new(width, height, 0.34), GLASS, alpha, "smooth")
	d:box(cf, Vector3.new(width + 0.34, height + 0.34, 0.2), light, alpha)
	if not d.low then
		d:box(cf * CFrame.new(width * 0.16, height * 0.12, -0.17) * CFrame.Angles(0, 0, 0.5), Vector3.new(width * 0.16, height * 0.6, 0.05), EDGE, alpha, "smooth")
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
	S.wave(d, plane, Ease.at(t, 0, 0.35), 1, 11, 2, c.color.light, 1, S.ink)
	S.star(d, c, at.Position, 7 * (1 - Ease.at(t, 0, 0.18)), S.white, 1, c.seed, 8, 0.1, c.color.main)
	for i = 1, if d.low then 4 else 10 do
		local s = c.seed + i * 3.3
		local a = rand(s) * TAU
		local go = Ease.outCubic(math.min(1, t / 0.8))
		local w = (0.8 + 1.1 * rand(s + 1)) * (1 - Ease.at(t, 0.5, 0.85))
		if w > 0.05 then
			local cf = at * CFrame.new(math.cos(a) * (2 + 7 * go), math.sin(a) * (2 + 5 * go) - 16 * t * t, -(2 + 9 * rand(s + 2)) * go) * CFrame.Angles(t * 7 * rand(s + 3), t * 8, s)
			pane(d, cf, w, w * 1.3, c.color.main, 1)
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
				local w, h = (1.4 + 2.2 * rand(s + 2)) * (1 - own), (1.8 + 2.8 * rand(s + 3)) * (1 - own)
				local spin = math.max(0, t - 0.1)
				pane(d, root * CFrame.new(x * (1 + 0.35 * go) + shake, high, -out) * CFrame.Angles(spin * (5 * rand(s + 4) - 1), spin * (4 * rand(s + 5) - 2), (rand(s + 6) - 0.5) * (0.4 + 5 * spin)), w, h, c.color.main, 1)
			end
		end
	end

	local heart = (root * CFrame.new(0, 9, -1)).Position
	local open = Ease.outQuint(Ease.at(t, 0, 0.08)) * (1 - Ease.inQuad(Ease.at(t, 0.12, 0.42)))
	S.split(d, c, 0.6 + 2.2 * t, open, function(off, color, alpha)
		S.star(d, c, heart + off, 24 * open, color, alpha, 0.2, 8, 0.06)
	end)
	S.star(d, c, heart, 20 * open, S.white, 1, 0.2, 8, 0.07, c.color.main)
	S.rush(d, c, heart, Ease.at(t, 0, 0.5), 9, 34, 22, c.color.light, 1, c.seed)
	local plane = CFrame.new(heart) * root.Rotation * CFrame.Angles(math.rad(-90), 0, 0)
	S.wave(d, plane, Ease.at(t, 0.05, 0.6), 3, 32, 5, c.color.light, 1, S.ink)
	S.wave(d, plane * CFrame.new(0, 0.3, 0), Ease.at(t, 0.14, 0.75), 2, 24, 2, S.white, 1)

	-- colour runs out over the floor toward the player
	local foot = root.Position
	S.wave(d, flat(foot, 0.2) * root.Rotation, Ease.at(t, 0.1, 1.2), 4, 62, 8, c.color.main, 1, S.ink, 170)
	S.wave(d, flat(foot, 0.26) * root.Rotation, Ease.at(t, 0.2, 1.35), 3, 48, 3, c.color.light, 1, nil, 170)
	S.scraps(d, heart, t - 0.08, { n = 26, seed = c.seed, speed = 60, up = 20, size = 1.6, life = 1.9, color = S.paper, color2 = c.color.light, fall = 7 })
	S.puffs(d, c, foot, t - 0.1, { n = 11, bunch = 3, size = 5.4, spread = 26, rise = 4, life = 1, alpha = 0.55, color = S.paper:Lerp(c.color.main, 0.25), seed = c.seed }) -- thin: the player stands in it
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
	S.cracks(d, at, 15 * size, 8, Ease.outQuint(Ease.at(late, 0, 0.16)), S.ink, c.color.main, gone, c.seed, 2)
	S.wave(d, flat(at, 0.2), Ease.at(late, 0, 0.65), 3 * size, 27 * size, 4.4 * size, c.color.main, 1, S.ink)
	S.wave(d, flat(at, 0.26), Ease.at(late, 0.1, 0.8), 2 * size, 19 * size, 1.8 * size, S.white, 1)
	S.wave(d, flat(at, 0.3), Ease.at(late, 0.24, 1), 2 * size, 14 * size, 1.4 * size, c.color.light, 1)
	local n = if d.low then 6 else 9
	for i = 1, n do
		local a = (i + rand(c.seed + i)) / n * TAU
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local up = Ease.outQuint(Ease.at(late, 0.01 * i, 0.12 + 0.01 * i)) * (1 - Ease.inQuad(Ease.at(late, 0.9, 1.4)))
		S.slab(d, at + dir * (5.4 + 1.6 * rand(c.seed + i * 3)) * size, dir, 2.6 * size, (3 + 2.4 * rand(c.seed + i * 5)) * size, up, STONE, STONE_TOP, 1, c.seed + i)
	end
	local flash = 1 - Ease.at(late, 0, 0.26)
	if flash > 0 then
		S.split(d, c, 0.5 * size * flash, flash, function(off, color, alpha)
			S.star(d, c, at + UP * 3 * size + off, 13 * size * flash, color, alpha, 0.15, 8, 0.06)
		end)
		S.star(d, c, at + UP * 3 * size, 11 * size * flash, S.white, 1, 0.15, 8, 0.08, c.color.main)
	end
	S.puffs(d, c, at, late, { n = 15, bunch = 3, size = 4.1 * size, spread = 15 * size, rise = 4, life = 1.15, color = S.paper:Lerp(c.color.main, 0.22), seed = c.seed, up = 1.5 })
	S.soft(d, c, t, t - late, "embers", at + UP * 2, { n = 50, size = 0.9 * size, colors = { S.white, c.color.light, c.color.main }, wide = Vector3.new(9, 2, 9) * size, speed = { 10 * size, 38 * size }, life = { 0.7, 1.8 }, rise = 5, seed = c.seed })
	d:sparks(at, late, { n = 16, seed = c.seed, color = STONE_TOP, color2 = c.color.main, speed = 36 * size, spread = 0.24, gravity = 60, size = 1 * size, life = 1.1, kind = "box", mat = "smooth" })
	d:light(at + UP * 4, c.color.light, 40 * size, 3.4 * flash)
end

return {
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
