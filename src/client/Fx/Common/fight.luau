--!strict
-- The big moments of a fight: thrown up, slammed down, the finishing blow, a dash, enemies arriving and leaving.
-- c.to is the place on the ground, c.size how big (1 = a knight), c.color the magic behind it.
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

local function dust(c: Cast): Color3
	return S.paper:Lerp(c.color.main, 0.22)
end

-- Lines that shoot straight up around a place, long at first, then only their tips are left.
local function lift(d: Draw, at: Vector3, t: number, o: { n: number, radius: number, high: number, width: number, color: Color3, color2: Color3, seed: number, time: number })
	local n = if d.low then math.ceil(o.n * 0.6) else o.n
	for i = 1, n do
		local s = o.seed + i * 2.9
		local x = Ease.at(t, 0.06 * rand(s), o.time * (0.7 + 0.3 * rand(s + 1)))
		if x > 0 and x < 1 then
			local a = i / n * TAU + rand(s + 2) * 0.6
			local r = o.radius * (0.55 + 0.6 * rand(s + 3))
			local top = o.high * (0.65 + 0.5 * rand(s + 4))
			local from, to = top * Ease.inQuad(x), top * Ease.outCubic(x)
			d:cone(along(at + Vector3.new(math.cos(a) * r, from, math.sin(a) * r), UP), o.width, to - from, if i % 3 == 0 then o.color2 else o.color, 1)
		end
	end
end

-- ───────────── launch and slam ─────────────
local function launch(d: Draw, t: number, c: Cast)
	local at, size = c.to, c.size or 1
	S.wave(d, flat(at), Ease.at(t, 0, 0.4), 1, 7 * size, 1.5 * size, c.color.light, 1, S.ink)
	S.wave(d, flat(at), Ease.at(t, 0.06, 0.5), 0.5, 4.6 * size, 0.8 * size, c.color.main, 1)
	lift(d, at, t, { n = 11, radius = 2.3 * size, high = 12 * size, width = 0.3 * size, color = c.color.light, color2 = S.white, seed = c.seed, time = 0.42 })
	S.puffs(d, c, at, t, { n = 12, bunch = 3, size = 2.4 * size, spread = 4.8 * size, rise = 1.1, life = 0.55, color = dust(c), seed = c.seed })
	d:sparks(at, t, { n = 8, seed = c.seed, color = STONE_TOP, color2 = STONE, speed = 27 * size, spread = 0.12, gravity = 62, size = 0.62 * size, life = 0.42, kind = "box", mat = "stone" })
end

local function slam(d: Draw, t: number, c: Cast)
	local at, size = c.to, c.size or 1
	local gone = 1 - Ease.at(t, 0.62, 0.95)
	S.cracks(d, at, 7.5 * size, 7, Ease.outQuint(Ease.at(t, 0, 0.12)), S.ink, c.color.main, gone, c.seed, 2)
	S.wave(d, flat(at, 0.2), Ease.at(t, 0, 0.42), 1.5, 10.5 * size, 2.2 * size, c.color.light, 1, S.ink)
	S.wave(d, flat(at, 0.24), Ease.at(t, 0.08, 0.55), 1, 7 * size, 1 * size, S.white, 0.9)
	local n = if d.low then 4 else 7
	for i = 1, n do
		local a = (i + rand(c.seed + i)) / n * TAU
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local up = Ease.outQuint(Ease.at(t, 0, 0.1)) * (1 - Ease.inQuad(Ease.at(t, 0.5, 0.85)))
		S.slab(d, at + dir * (3.1 + 0.8 * rand(c.seed + i * 3)) * size, dir, 1.9 * size, (1.9 + 1.2 * rand(c.seed + i * 5)) * size, up, STONE, STONE_TOP, 1, c.seed + i)
	end
	if t < 0.14 then
		S.flare(d, c, at + UP * 1.4 * size, 8 * size * Ease.outQuint(t / 0.08) * (1 - (t / 0.14) ^ 2), 0, 0.2, at.Y)
	end
	S.puffs(d, c, at, t, { n = 15, bunch = 3, size = 3 * size, spread = 8.5 * size, rise = 2, life = 0.75, color = dust(c), seed = c.seed + 2, up = 0.8 })
	d:sparks(at, t, { n = 9, seed = c.seed, color = STONE_TOP, color2 = STONE:Lerp(c.color.light, 0.35), speed = 24 * size, spread = 0.3, gravity = 58, size = 0.7 * size, life = 0.7, kind = "box", mat = "stone" })
	d:light(at + UP * 2, c.color.light, 16 * size, 2.4 * (1 - Ease.at(t, 0, 0.3)))
end

-- ───────────── the finishing blow ─────────────
-- Runs in slow motion: the first 0.18 of its seconds last about 0.7 real ones. So the cut lands and everything
-- hangs in the air, then time comes back and the colour bursts out over the ground.
local FREE = 0.18

-- One cut across the screen: a soft glow along it, the magic's colour, a white heart, and colour-split copies behind it.
local GLOW = { 0, 1, 1, 0 }
local function slash(d: Draw, c: Cast, at: Vector3, x: number, gap: number, long: number, wide: number, angle: number)
	local eye = S.eye(d, c)
	local back = eye.LookVector
	local way = (eye.RightVector * math.cos(angle) + eye.UpVector * math.sin(angle)) * long * 0.62
	local deep = at + back * 1.2
	d:lick(deep - way, deep - way * 0.33, deep + way * 0.33, deep + way, wide * 5 * x, wide * 5 * x, S.run(c), GLOW, if c.calm then 0.35 else 0.85)
	S.split(d, c, gap, 0.8, function(off, color, alpha)
		S.cut(d, c, at + off + back * 0.6, long * 0.97, wide * 0.8 * x, angle, color, alpha)
	end)
	S.cut(d, c, at, long, wide * 1.3 * x, angle, c.color.main, 1)
	S.cut(d, c, at - back * 0.5, long * 0.9, wide * 0.5 * x, angle, S.white, 1)
end

local function finish(d: Draw, t: number, c: Cast)
	local size = c.size or 1
	local at = S.chest(c.to) + UP * 1.2 * (size - 1)
	local shut = 1 - Ease.inQuad(Ease.at(t, FREE - 0.02, FREE + 0.12))
	if shut > 0.01 then
		local open = Ease.outQuint(Ease.at(t, 0.02, 0.09))
		S.flare(d, c, at + S.eye(d, c).LookVector * 1.6, (4 + 6 * open + 9 * t) * size * shut, 0.2 * size, 0.3 + t * 0.5, c.to.Y)
		S.rush(d, c, at, Ease.at(t, 0, FREE + 0.1), 7 * size, 20 * size, 20, c.color.light, 1, c.seed)
		for i, angle in { 0.62, -0.8 } do
			local x = Ease.outQuint(Ease.at(t, (i - 1) * 0.04, (i - 1) * 0.04 + 0.05))
			if x > 0.01 then
				slash(d, c, at, x * shut, (0.35 + 3 * t) * size, 24 * size * (0.4 + 0.6 * x), 0.75 * size, angle)
			end
		end
		d:light(at, c.color.light, 26 * size, 1.6 * shut)
	end

	-- ink and colour thrown off the enemy: slow while time hangs, then free
	d:sparks(at, 0.05 + t, { n = 16, seed = c.seed, color = c.color.main, color2 = S.ink, speed = 24 * size, spread = 1, gravity = 34, drag = 1.2, size = 0.95 * size, long = 1.7, life = 0.85, mat = "smooth" })
	local late = t - FREE
	if late > 0 then
		S.wave(d, flat(c.to, 0.2), Ease.at(late, 0, 0.5), 2, 21 * size, 3.4 * size, c.color.main, 1, S.ink)
		S.wave(d, flat(c.to, 0.26), Ease.at(late, 0.07, 0.55), 2, 15 * size, 0.7 * size, S.white, 1)
		S.flood(d, c, c.to, late, { n = 9, wide = TAU, from = 3 * size, to = 19 * size, width = 1.6 * size, facing = CFrame.identity })
		S.wave(d, S.facing(d, c, at), Ease.at(late, 0, 0.3), 2, 11 * size, 1.5 * size, c.color.light, 1, c.color.deep)
		S.blot(d, c.to, 4.6 * size * Ease.outQuint(math.min(1, late / 0.14)) * (1 - Ease.inCubic(Ease.at(late, 0.55, 1))), c.color.main, 1, c.seed, 9)
		S.soft(d, c, t, FREE, "embers", at, { n = 36, size = 0.8 * size, colors = { S.white, c.color.light, c.color.main }, wide = Vector3.new(2, 3, 2) * size, speed = { 12 * size, 44 * size }, life = { 0.4, 1.1 }, rise = -8, seed = c.seed })
		S.puffs(d, c, c.to, late, { n = 14, bunch = 3, size = 3 * size, spread = 14 * size, rise = 2.5, life = 0.8, color = dust(c), seed = c.seed + 5, up = 0.6 })
		S.scraps(d, at, late, { n = 14, seed = c.seed, speed = 30 * size, up = 9 * size, size = 1 * size, life = 1.05, color = S.paper, color2 = c.color.light, fall = 5 })
		lift(d, c.to, late, { n = 8, radius = 4 * size, high = 15 * size, width = 0.26 * size, color = c.color.main, color2 = c.color.light, seed = c.seed + 3, time = 0.5 })
	end
end

-- ───────────── dash ─────────────
-- c.root: where it started, facing the way they go. c.from: where they are now.
local function dash(d: Draw, t: number, c: Cast)
	local start = (c.root :: CFrame).Position
	local now = c.from.Position
	local way = Vector3.new(now.X - start.X, 0, now.Z - start.Z)
	S.wave(d, along(start + UP * 2.4, (c.root :: CFrame).LookVector), Ease.at(t, 0, 0.3), 1, 4.4, 0.9, c.color.light, 1, c.color.deep)
	S.puffs(d, c, start, t, { n = 4, size = 2, spread = 2.6, rise = 0.8, life = 0.42, color = dust(c), seed = c.seed })
	if way.Magnitude > 0.5 and t < 0.34 then
		local side = way.Unit:Cross(UP)
		local x = t / 0.34
		for i = 1, if d.low then 3 else 6 do
			local s = c.seed + i * 3.1
			local off = side * (i - 3.5) * 0.52 + UP * (0.7 + 4 * rand(s))
			local tail = way * Ease.smooth(math.clamp(x * 1.5 - 0.4 * rand(s + 1), 0, 1))
			local long = way - tail
			if long.Magnitude > 0.4 then
				d:cone(along(start + way + off, -long), 0.24 * (1 - x * 0.6), long.Magnitude, if i % 2 == 0 then c.color.light else S.white, 1 - x * x)
			end
		end
	end
end

-- ───────────── magic circle under a caster ─────────────
-- Fewer lines than Kit's glyph and a different figure for every magic, so it can be on screen all the time.
-- corners: the figure's points around the circle. deep: every second point lies this far in. spokes: lines from the middle.
-- rings: circles inside the circle, arc is how much of each is drawn.
type Figure = { corners: number?, deep: number?, spokes: number?, rings: number?, arc: number? }
local FIGURE: { [string]: Figure } = {
	fire = { corners = 3 }, water = { rings = 3, arc = 220 }, air = { rings = 2, arc = 150 }, earth = { corners = 4 }, sound = { rings = 3, arc = 360 },
	paper = { corners = 4, spokes = 4 }, glass = { corners = 6 }, storm = { corners = 10, deep = 0.55 }, frost = { spokes = 6 }, ink = { rings = 1, arc = 300 },
}

local function castRing(d: Draw, t: number, c: Cast)
	local size = c.size or 1
	local open = Ease.outQuint(Ease.at(t, 0, 0.18))
	local shut = 1 - Ease.inQuad(Ease.at(t, 0.38, 0.6))
	local r = 4.4 * size * (0.4 + 0.6 * open) * (0.8 + 0.2 * shut)
	local cf = flat((c.root :: CFrame).Position, 0.16) * CFrame.Angles(0, t * 1.4 + c.seed, 0)
	d:ring(cf * CFrame.new(0, -0.02, 0), r * 1.05, 0.52 * size, c.color.deep, shut)
	d:ring(cf, r, 0.24 * size, c.color.light, shut)
	d:ring(cf * CFrame.Angles(0, -t * 3, 0), r * 0.8, 0.12 * size, c.color.main, shut, 300 * open)
	local figure = FIGURE[c.color.id or c.element] or FIGURE.earth
	local function point(i: number, n: number, far: number): Vector3
		local a = i / n * TAU
		return (cf * CFrame.new(math.cos(a) * r * far, 0.02, math.sin(a) * r * far)).Position
	end
	local n, deep = figure.corners or 0, figure.deep or 1
	for i = 1, n do
		local p0, p1 = point(i, n, if i % 2 == 0 then 0.8 else 0.8 * deep), point(i + 1, n, if i % 2 == 0 then 0.8 * deep else 0.8)
		d:beam(p0, p0:Lerp(p1, open), 0.13 * size, c.color.light, shut)
	end
	local spokes = figure.spokes or 0
	for i = 1, spokes do
		d:beam(point(i, spokes, 0.12), point(i, spokes, 0.12 + 0.68 * open), 0.13 * size, c.color.light, shut)
	end
	local rings = figure.rings or 0
	for i = 1, rings do
		d:ring(cf * CFrame.Angles(0, i * TAU / rings + t * 2, 0) * CFrame.new(0, 0.02, -r * 0.34), r * 0.42, 0.13 * size, c.color.light, shut, figure.arc)
	end
end

-- ───────────── enemies arrive and leave ─────────────
-- An ink spot spreads, the enemy climbs out of it, and scraps of paper are pulled in from around.
local function spawn(d: Draw, t: number, c: Cast)
	local size = c.size or 1
	local wide = Ease.outQuint(Ease.at(t, 0, 0.18)) * (1 - Ease.inCubic(Ease.at(t, 0.5, 0.9)))
	S.blot(d, c.to, 2.5 * size * wide, S.ink, 1, c.seed, if c.lite then 4 else 7)
	d:ring(flat(c.to, 0.17), 2.6 * size * wide, 0.2 * size, c.color.main, wide)
	if c.lite then
		return
	end
	lift(d, c.to, t - 0.1, { n = 5, radius = 1.9 * size, high = 7 * size, width = 0.22 * size, color = S.ink, color2 = c.color.main, seed = c.seed, time = 0.5 })
	for i = 1, if d.low then 2 else 5 do
		local s = c.seed + i * 2.3
		local x = Ease.at(t, 0.05 * i, 0.4 + 0.05 * i)
		if x > 0 and x < 1 then
			local a = i / 5 * TAU + x * 2.6
			local r = 5.5 * size * (1 - Ease.smooth(x)) + 0.6
			local w = 0.85 * size * math.min(1, x * 5) * (1 - x * 0.5)
			d:box(CFrame.new(c.to + Vector3.new(math.cos(a) * r, 0.6 + 4 * x * size, math.sin(a) * r)) * CFrame.Angles(s + t * 6, s, t * 5), Vector3.new(w, 0.05, w * 0.7), S.paper, 1, "smooth")
		end
	end
end

-- A beaten knight gets their colour back: a splash of it on the ground and drops that jump up.
local function fall(d: Draw, t: number, c: Cast)
	local size = c.size or 1
	local late = t - 0.1
	S.blot(d, c.to, 3 * size * Ease.outQuint(Ease.at(late, 0, 0.16)) * (1 - Ease.inCubic(Ease.at(t, 0.65, 1.1))), c.color.main, 1, c.seed, if c.lite then 4 else 7)
	S.wave(d, flat(c.to, 0.2), Ease.at(late, 0, 0.4), 1, 6.5 * size, 1 * size, c.color.light, 1, c.color.deep)
	if not c.lite then
		d:sparks(c.to + UP, late, { n = 8, seed = c.seed, color = c.color.main, color2 = c.color.light, speed = 20 * size, spread = 0.3, gravity = 46, size = 0.7 * size, long = 1.6, life = 0.75, mat = "smooth" })
	end
end

-- Burning ground licks at someone who stands on it, in the colour of the magic that burns.
local function singe(d: Draw, t: number, c: Cast)
	local size = c.size or 1
	S.soft(d, c, t, 0, "embers", c.to + UP, { n = 7, size = 0.6 * size, colors = { c.color.light, c.color.main }, wide = Vector3.new(2.6, 1, 2.6) * size, speed = { 2, 8 }, life = { 0.3, 0.7 }, rise = 12, seed = c.seed })
	for i = 1, if d.low then 2 else 5 do
		local x = Ease.at(t, 0.025 * i, 0.25 + 0.025 * i)
		if x > 0 and x < 1 then
			local a = c.seed * 1.7 + i * 2.4
			local at = c.to + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.5 * size
			d:cone(CFrame.new(at), 0.46 * size * Ease.bump(0.2 + 0.8 * x), (1.7 + 1.5 * rand(c.seed + i)) * size * Ease.outCubic(x), if i % 2 == 0 then c.color.light else c.color.main, 1 - x * x)
		end
	end
end

-- The body folds up into paper and is gone.
local function poof(d: Draw, t: number, c: Cast)
	local size = c.size or 1
	local at = c.to + UP * 1.3 * size
	S.puffs(d, c, c.to, t, { n = if c.lite then 3 else 5, size = 3 * size, spread = 2 * size, rise = 1.6, life = 0.5, color = dust(c), seed = c.seed })
	S.scraps(d, at, t, { n = if c.lite then 4 else 9, seed = c.seed, speed = 15 * size, up = 5 * size, size = 0.8 * size, life = 0.85, color = S.paper, color2 = c.color.main, fall = 5 })
end

return {
	launch = { length = 0.6, draw = launch, cues = { { 0, "sound", "launch" } } },
	slam = { length = 0.96, draw = slam, cues = { { 0, "sound", "slam" }, { 0, "shake", 0.3 } } },
	finish = {
		length = 1.4,
		draw = finish,
		cues = { { 0, "sound", "finish" }, { 0, "split", 0.8 }, { 0, "shake", 0.45 }, { FREE, "sound", "finish.burst" }, { FREE, "shake", 0.35 } },
	},
	dash = { length = 0.45, draw = dash, cues = { { 0, "sound", "dash" } } },
	castRing = { length = 0.6, draw = castRing },
	spawn = { length = 0.92, draw = spawn, cues = { { 0, "sound", "spawn" } } },
	singe = { length = 0.42, draw = singe, cues = { { 0, "sound", "hit.burn" } } },
	fall = { length = 1.12, draw = fall, cues = { { 0.1, "sound", "fall" } } },
	poof = { length = 0.86, draw = poof, cues = { { 0, "sound", "poof" } } },
}
