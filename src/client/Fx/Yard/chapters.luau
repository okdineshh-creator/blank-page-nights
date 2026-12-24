--!strict
-- How the Lost Chapters look: a chapter opening, two books mixing their magic, a beast growing into a giant and its blows.
-- Every element brings its own matter, so each pair of books looks different when it mixes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local DrawModule = require(ReplicatedStorage.Shared.Kit.Draw)
local S = require(script.Parent.Parent.Common.Shapes)

local Ease = Kit.Ease
local rand, along = Ease.rand, DrawModule.along
local UP = S.UP
local TAU = 2 * math.pi
type Draw = DrawModule.Draw
type Matter = (d: Draw, c: S.Cast, at: Vector3, size: number, x: number, t: number, seed: number) -> ()

local GOLD, PALE, DEEP = S.gold, Color3.fromHex("FFE3A0"), Color3.fromHex("9A6A1E")
local LEATHER, STONE, DUST = Color3.fromHex("2B2436"), Color3.fromHex("4A434F"), Color3.fromHex("8D8494")
local RED, DARK = Color3.fromHex("C3202F"), Color3.fromHex("3D0A14")

local function around(a: number, r: number, y: number?): Vector3
	return Vector3.new(math.cos(a) * r, y or 0, math.sin(a) * r)
end

local function flat(at: Vector3, lift: number?): CFrame
	return CFrame.new(at + Vector3.new(0, lift or 0.12, 0))
end

-- ───────────── what each element is made of ─────────────
-- One clump of it at a place. x is its life from 0 to 1.

local MATTER: { [string]: Matter } = {
	fire = function(d, c, at, size, x, t, seed)
		S.flame(d, c, at, size * 0.9, size * 2.4, x, t, seed, nil, true)
	end,
	water = function(d, c, at, size, x, _t, seed)
		local up = at + Vector3.new(0, size * 3.4 * Ease.bump(x), 0)
		S.drop(d, c, along(up, UP * (0.5 - x) + around(seed, 0.3)), size * (1 - x * 0.5), size * 1.7, c.color.deep, c.color.main, c.color.light, 1)
	end,
	air = function(d, c, at, size, x, t, seed)
		local cf = CFrame.new(at + Vector3.new(0, size * (0.6 + 2.6 * x), 0)) * CFrame.Angles(0.2 * math.sin(seed), t * 14 + seed, 0)
		S.blade(d, cf, size * (0.8 + x), 150, size * 0.5 * (1 - x), c.color.light, 1 - x * x, c.color.main, 2)
	end,
	earth = function(d, c, at, size, x, t, seed)
		local up = at + Vector3.new(0, size * 3 * Ease.bump(x), 0)
		S.rock(d, CFrame.new(up) * CFrame.Angles(t * 5 + seed, seed, t * 3), size * (1 - x * x * 0.7), c.color.deep, c.color.main)
	end,
	sound = function(d, c, at, size, x, _t, seed)
		S.note(d, c, at + Vector3.new(0, size * (1 + 3 * Ease.outCubic(x)), 0), size * (1 - x * 0.4), c.color.main, c.color.deep, 1 - x * x, math.sin(seed + x * 9) * 0.4, seed % 2 > 1)
	end,
	paper = function(d, c, at, size, x, t, seed)
		local cf = CFrame.new(at + Vector3.new(0, size * (0.6 + 3 * x), 0)) * CFrame.Angles(t * 6 + seed, seed, t * 4)
		d:box(cf, Vector3.new(size * 1.1, size * 1.5, 0.1) * (1 - x * 0.5), S.paper, 1, "smooth")
		d:box(cf, Vector3.new(size * 1.3, size * 1.7, 0.06) * (1 - x * 0.5), c.color.main, 1, "smooth")
	end,
	glass = function(d, c, at, size, x, t, seed)
		local cf = CFrame.new(at + Vector3.new(0, size * 2.6 * Ease.bump(x), 0)) * CFrame.Angles(t * 4 + seed, seed, t * 3)
		S.gem(d, c, cf, size * (1 - x * 0.6), size * 1.4, c.color.deep, c.color.main, c.color.light, 1)
	end,
	storm = function(d, c, at, size, x, t, seed)
		if x < 0.75 then
			d:zap(at + Vector3.new(0, size * 5, 0) + around(seed, size), at, size * 0.3 * (1 - x), c.color.light, 1, math.floor(t * 18) + seed)
		end
	end,
	frost = function(d, c, at, size, x, _t, seed)
		local high = size * 2.6 * Ease.outQuint(math.min(1, x * 3)) * (1 - Ease.at(x, 0.7, 1))
		S.spike(d, c, at, size * 0.9, high, 0.35, around(seed, 1), c.color.deep, c.color.main, c.color.light, 1)
	end,
	ink = function(d, c, at, size, x, _t, _seed)
		S.glob(d, c, at + Vector3.new(0, size * 2.8 * Ease.bump(x), 0), size * (1 - x * 0.6), S.ink, c.color.main, c.color.light, 1)
	end,
}

-- The same cast in the colours of another element.
local function inColour(c: S.Cast, color: any): S.Cast
	return setmetatable({ color = color }, { __index = c }) :: any
end

-- ───────────── Twin Books ─────────────

-- Both books throw at once. The two shots circle each other, meet above the enemies and burst into both elements.
local function comet(d: Draw, c: S.Cast, t: number, from: Vector3, side: number)
	local meet = S.chest(c.to) + UP * 3
	local mid = from:Lerp(meet, 0.5) + c.root.RightVector * side * 9 + UP * 5
	local function fly(at: number): (Vector3, number)
		local x = at / c.hit
		local k = Ease.inQuad(math.clamp(x, 0, 1))
		return from * ((1 - k) * (1 - k)) + mid * (2 * k * (1 - k)) + meet * (k * k), x
	end
	S.streak(d, fly, t, 0.26, 6, 1.5, c.color.main, 1)
	S.glob(d, c, (fly(t)), 1.9, c.color.deep, c.color.main, S.white, 1)
end

-- A band that climbs and winds. Two of them, half a turn apart, are both elements wrapped around each other.
local function helix(d: Draw, at: Vector3, r: number, late: number, color: any, turn: number)
	local top, foot = Ease.outCubic(Ease.at(late, 0.02, 0.4)), Ease.inQuad(Ease.at(late, 0.35, 0.95))
	local n = if d.low then 9 else 18
	local last: Vector3? = nil
	for i = 0, n do
		local f = foot + (top - foot) * i / n
		local p = at + around(turn + f * 9 - late * 7, r * (1.1 - 0.75 * f), 0.4 + 17 * f)
		if last and top > foot then
			d:beam(last, p, 0.25 + 0.75 * Ease.bump(i / n), if i % 6 == 0 then color.light else color.main, 1)
		end
		last = p
	end
end

local function mix(d: Draw, t: number, c: S.Cast)
	local one: S.Cast = c.one or inColour(c, c.color)
	local two: S.Cast = c.two or inColour(c, c.second)
	c.one, c.two = one, two
	if t < c.hit then
		comet(d, one, t, c.other().Position, -1)
		comet(d, two, t, c.from.Position, 1)
		return
	end
	local late, r, at = t - c.hit, c.radius :: number, c.to :: Vector3
	local flash = Ease.at(late, 0, 0.22)
	S.split(d, c, 1.1 * (1 - flash), 0.7 * (1 - flash), function(off, color, alpha)
		S.star(d, c, S.chest(at) + off + UP * 2, r * 0.9 * Ease.outQuint(flash), color, alpha, 0.3, 8, 0.07)
	end)
	S.star(d, c, S.chest(at) + UP * 2, r * 0.75 * Ease.outQuint(flash), S.white, 1 - flash, 0.3, 8, 0.1, one.color.main)
	S.wave(d, flat(at), Ease.at(late, 0, 0.55), 2, r * 1.15, 2.2, one.color.main, 1, one.color.deep)
	S.wave(d, flat(at, 0.18), Ease.at(late, 0.1, 0.65), 1, r * 0.8, 1.6, two.color.main, 1, two.color.deep)
	-- the two halves of the ground turn into each other
	local shut = 1 - Ease.at(late, 0.6, 1.05)
	local turn = late * 5
	d:ring(flat(at, 0.15) * CFrame.Angles(0, turn, 0), r * 0.62, 0.8 * shut, one.color.glow, shut, 165)
	d:ring(flat(at, 0.15) * CFrame.Angles(0, turn + math.pi, 0), r * 0.62, 0.8 * shut, two.color.glow, shut, 165)
	helix(d, at, r * 0.34, late, one.color, 0)
	helix(d, at, r * 0.34, late, two.color, math.pi)
	local inner, outer = if d.low then 3 else 4, if d.low then 4 else 6
	for i = 1, inner do
		local s = c.seed + i * 1.7
		MATTER[one.color.id](d, one, at + around(i / inner * TAU + late * 3, r * (0.12 + 0.24 * late)), 1.9, Ease.at(late, 0.03 * i, 0.75 + 0.05 * i), late, s)
	end
	for i = 1, outer do
		local s = c.seed + i * 2.9
		MATTER[two.color.id](d, two, at + around(i / outer * TAU - late * 1.6, r * (0.55 + 0.2 * late)), 1.6, Ease.at(late, 0.05 + 0.03 * i, 0.85 + 0.05 * i), late, s)
	end
	d:sparks(at + UP * 2, late, { n = 12, seed = c.seed, color = one.color.light, color2 = two.color.light, speed = 34, spread = 0.7, gravity = 48, size = 0.7, life = 0.9 })
	d:light(at + UP * 5, one.color.glow:Lerp(two.color.glow, 0.5), r * 2, 1.1 * shut)
end

-- ───────────── Colossus ─────────────

-- Bits of ground thrown up around a place.
local function debris(d: Draw, c: S.Cast, at: Vector3, t: number, speed: number, n: number)
	d:sparks(at + UP * 0.5, t, { n = n, seed = c.seed, color = STONE, color2 = DUST, speed = speed, spread = 0.75, gravity = 60, size = 0.9, life = 0.8, kind = "box", mat = "smooth" })
end

-- Three steps, each one bigger, each one shakes the ground.
local GROW = { 0, 0.3, 0.6 }
local function grow(d: Draw, t: number, c: S.Cast)
	local at, col = c.target() :: Vector3, c.color
	for i, start in GROW do
		local late = t - start
		S.wave(d, flat(at, 0.1 + 0.03 * i), Ease.at(late, 0, 0.55), 1, 5 + 5 * i, 1 + 0.5 * i, if i == 3 then col.glow else GOLD, 1, S.ink)
		debris(d, c, at, late, 16 + 8 * i, 7)
	end
	local fade = 1 - Ease.at(t, 1.1, 1.6)
	S.cracks(d, at, 12, 7, Ease.outQuad(Ease.at(t, 0, 0.7)), S.ink, col.glow, fade, c.seed)
	for i = 1, if d.low then 6 else 11 do
		local x = Ease.at(t, 0.5 * rand(c.seed + i), 0.9 + 0.5 * rand(c.seed + i * 2))
		if x > 0 and x < 1 then
			local p = at + around(i * 2.4, 3 + 5 * rand(c.seed + i * 3))
			d:cone(along(p + UP * 22 * Ease.inQuad(x), UP), 0.3, 22 * (Ease.outCubic(x) - Ease.inQuad(x)), if i % 3 == 0 then PALE else col.light, 1)
		end
	end
	local burst = Ease.at(t, 0.6, 0.85)
	if burst > 0 and burst < 1 then
		S.star(d, c, at + UP * 9, 20 * Ease.outQuint(burst), S.white, 1 - burst, 0.2, 8, 0.08, col.main)
	end
	d:light(at + UP * 6, col.glow, 40, 2 * fade * Ease.at(t, 0, 0.6))
end

-- A giant's paw comes down: the shadow first, then the ground gives way.
local function stomp(d: Draw, t: number, c: S.Cast)
	local at, r, col = c.to :: Vector3, c.radius :: number, c.color
	if t < c.hit then
		local x = t / c.hit
		d:disc(flat(at, 0.08), r * 0.55 * Ease.inQuad(x), S.ink, 0.55 * x)
		d:ring(flat(at, 0.1), r * (1.25 - 0.3 * x), 0.5, col.glow, x)
		return
	end
	local late = t - c.hit
	local fade = 1 - Ease.at(late, 0.7, 1.2)
	S.cracks(d, at, r * 0.95, 8, Ease.outQuint(Ease.at(late, 0, 0.16)), S.ink, col.glow, fade, c.seed)
	S.wave(d, flat(at), Ease.at(late, 0, 0.5), 3, r * 1.2, 2.8, DUST, 1, S.ink)
	S.wave(d, flat(at, 0.2), Ease.at(late, 0.05, 0.6), 2, r * 0.9, 1.4, col.main, 1, col.deep)
	local n = if d.low then 5 else 8
	for i = 1, n do
		local s = c.seed + i * 3.1
		local dir = around(i / n * TAU + rand(s) * 0.5, 1)
		local up = Ease.back(Ease.at(late, 0, 0.14)) * (1 - Ease.inCubic(Ease.at(late, 0.55, 0.95)))
		S.slab(d, at + dir * r * (0.42 + 0.16 * rand(s + 1)), dir, r * 0.3, 2.4 + 2 * rand(s + 2), up, STONE, if i % 2 == 0 then col.main else DUST, 1, s)
	end
	for i = 1, if d.low then 2 else 4 do
		MATTER[col.id](d, c, at + around(i * 1.6 + c.seed, r * 0.7), 2, Ease.at(late, 0.04 * i, 0.8), late, c.seed + i)
	end
	debris(d, c, at, late, 48, 18)
end

local function shrink(d: Draw, t: number, c: S.Cast)
	local at = c.target() :: Vector3
	S.wave(d, flat(at), Ease.at(t, 0, 0.5), 9, 2, 1.2, c.color.main, 1, S.ink)
	S.scraps(d, at + UP * 5, t, { n = if d.low then 6 else 12, seed = c.seed, speed = 16, up = 10, size = 1, life = 1, color = S.paper, color2 = c.color.main })
end

-- ───────────── Red Ink ─────────────

local function curse(d: Draw, t: number, c: S.Cast)
	local at = c.target() :: Vector3
	local fade = 1 - Ease.at(t, 0.7, 1.2)
	S.blot(d, at, 6.5 * Ease.outQuint(Ease.at(t, 0, 0.3)) * (0.4 + 0.6 * fade), DARK, 1, c.seed, 7)
	S.blot(d, at + UP * 0.04, 4.6 * Ease.outQuint(Ease.at(t, 0.05, 0.35)) * (0.4 + 0.6 * fade), RED, 1, c.seed + 3, 6)
	for i = 1, if d.low then 6 else 11 do
		local x = Ease.at(t, 0.03 * i, 0.7 + 0.04 * i)
		if x > 0 and x < 1 then
			local p = at + around(i * 2.4, 2.4 + 1.6 * x, 9 * Ease.bump(x))
			S.drop(d, c, along(p, UP * (0.5 - x) + around(i * 2.4, 0.2)), 0.8 * (1 - x * 0.5), 1.5, DARK, RED, nil, 1)
		end
	end
end

-- ───────────── a chapter opens ─────────────

-- The strokes of a Roman number, each { x, y, width, height, lean in degrees }, for a letter one unit wide and two high.
local STROKES: { [string]: { { number } } } = {
	I = { { 0, 0, 0.3, 2, 0 }, { 0, 1, 0.8, 0.16, 0 }, { 0, -1, 0.8, 0.16, 0 } },
	V = { { -0.32, 0, 0.3, 2.05, 17 }, { 0.32, 0, 0.18, 2.05, -17 }, { 0, 1, 1.5, 0.16, 0 } },
	X = { { 0, 0, 0.32, 2.2, 32 }, { 0, 0, 0.18, 2.2, -32 }, { 0, 1, 1.5, 0.16, 0 }, { 0, -1, 1.5, 0.16, 0 } },
}
local PAGE = Color3.fromHex("A79A7E") -- glows by itself, so it is a good deal darker than paper

-- Written on a page: cf is the middle of the page, its front toward the reader.
local function numeral(d: Draw, cf: CFrame, word: string, size: number, alpha: number)
	local n = #word
	for i = 1, n do
		local middle = cf * CFrame.new((i - (n + 1) / 2) * size * 1.25, 0, 0)
		for _, s in STROKES[string.sub(word, i, i)] or {} do
			d:box(middle * CFrame.new(s[1] * size, s[2] * size, 0) * CFrame.Angles(0, 0, math.rad(s[5])), Vector3.new(s[3] * size, s[4] * size, 0.12), DEEP, alpha, "smooth")
		end
	end
end

-- A book as tall as a house rises before the player, opens at the new chapter, and lets its pages go.
local function open(d: Draw, t: number, c: S.Cast)
	local floor = c.to :: Vector3
	local root: CFrame = c.root
	local rise = Ease.outQuint(Ease.at(t, 0.1, 0.75))
	local swing = Ease.back(Ease.at(t, 0.55, 1.1))
	local gone = Ease.at(t, 3, 3.5)
	local size = 1 - Ease.inCubic(gone)
	S.blot(d, floor, 10 * Ease.outQuint(Ease.at(t, 0, 0.5)) * size, S.ink, 1, c.seed, 9)
	d:ring(flat(floor, 0.2) * CFrame.Angles(0, t * 0.6, 0), 9 * size, 0.35, GOLD, 1 - gone, 360 * Ease.outQuint(Ease.at(t, 0.1, 0.7)))
	S.wave(d, flat(floor), Ease.at(t, 0.55, 1.2), 3, 26, 2.2, GOLD, 1, S.ink)
	local spine = root * CFrame.new(0, -14 + 24.5 * rise + 0.3 * math.sin(t * 2), -19) * CFrame.Angles(math.rad(6), 0, 0)
	local wide, tall = 9.5 * size, 14 * size
	local shine = Ease.at(t, 0.55, 0.8) * (1 - gone)
	if shine > 0 then
		local heart = (spine * CFrame.new(0, 0, -2)).Position
		S.star(d, c, heart, 21 * Ease.outQuint(Ease.at(t, 0.55, 1)) * size, PALE, 0.55 * shine, t * 0.25, 16, 0.045)
		d:light((spine * CFrame.new(0, 0, 5)).Position, PALE, 50, 0.9 * shine)
	end
	for side = -1, 1, 2 do
		local half = spine * CFrame.Angles(0, side * math.rad(88 - 72 * swing), 0) * CFrame.new(side * wide / 2, 0, 0)
		d:box(half * CFrame.new(0, 0, -0.5), Vector3.new(wide * 1.08, tall * 1.07, 0.7), LEATHER, 1, "smooth")
		d:box(half * CFrame.new(0, 0, 0.1), Vector3.new(wide * 0.97, tall * 0.96, 0.7), DEEP, 1, "smooth")
		d:box(half * CFrame.new(-side * wide * 0.02, 0, 0.3), Vector3.new(wide * 0.93, tall * 0.92, 0.6), PAGE, 1)
		for up = -1, 1, 2 do -- metal corners
			d:box(half * CFrame.new(side * wide * 0.5, up * tall * 0.49, -0.4), Vector3.new(wide * 0.18, wide * 0.18, 1), GOLD, 1, "metal")
		end
	end
	local page = spine * CFrame.new(0, 0, 0.7)
	local write = Ease.at(t, 1, 1.5) * (1 - gone)
	if write > 0 then
		local right = page * CFrame.Angles(0, math.rad(16), 0) * CFrame.new(wide * 0.5, 0, 0.1)
		numeral(d, right, c.word or "I", 1.9 * (0.8 + 0.2 * Ease.back(write)) * size, write)
		local left = page * CFrame.Angles(0, math.rad(-16), 0) * CFrame.new(-wide * 0.5, 0, 0.1) * CFrame.Angles(math.rad(90), 0, 0)
		d:glyph(left, wide * 0.34, DEEP, write, t * 0.7, write, 5)
	end
	for i = 1, if d.low then 8 else 16 do
		local x = Ease.at(t, 0.8 + 0.08 * i, 2.2 + 0.08 * i)
		if x > 0 and x < 1 then
			local a = i * 0.9 + x * 6
			local start = (spine * CFrame.new(0, 0, 2)).Position
			local p = start:Lerp(root.Position + around(a, 9 - 4 * x, 1 + 17 * x), Ease.outQuad(math.min(1, x * 2.4)))
			local w = 1.5 * math.min(1, x * 6) * math.min(1, (1 - x) * 5)
			local cf = CFrame.new(p) * CFrame.Angles(t * 3 + i, a, math.sin(t * 5 + i) * 0.6)
			d:box(cf, Vector3.new(w, w * 1.35, 0.08), PAGE, 1)
			d:box(cf, Vector3.new(w * 1.14, w * 1.5, 0.05), GOLD, 1, "smooth")
		end
	end
end

-- A picked note: its page folds into the book.
local function note(d: Draw, t: number, c: S.Cast)
	local at = S.chest(c.target())
	local x = Ease.at(t, 0, 0.5)
	for i = 1, 5 do
		local a = i / 5 * TAU + x * 5
		local cf = CFrame.new(at + around(a, 6 * (1 - x), 2 * (1 - x))) * CFrame.Angles(t * 8, a, 0)
		d:box(cf, Vector3.new(1.1, 1.5, 0.08) * (1 - x * 0.6), S.paper, if x < 1 then 1 else 0, "smooth")
	end
	local flash = Ease.at(t, 0.45, 0.8)
	if flash > 0 and flash < 1 then
		S.star(d, c, at, 5 * Ease.outQuint(flash), PALE, 1 - flash, 0.3, 8, 0.1, GOLD)
		S.wave(d, flat(c.target()), flash, 1, 7, 1, GOLD, 1, S.ink)
	end
end

local function afterHit(seconds: number): (S.Cast) -> number
	return function(c: S.Cast): number
		return c.hit + seconds
	end
end

return {
	["chapter.open"] = { length = 3.5, draw = open, cues = { { 0, "sound", "unlock.big" }, { 0.55, "shake", 0.5 }, { 0.6, "flash", PALE } } },
	["chapter.mix"] = { length = afterHit(1.15), draw = mix, cues = { { "hit", "shake", 0.35 }, { "hit", "split", 0.35 } } },
	["chapter.grow"] = { length = 1.6, draw = grow, cues = { { 0, "sound", "unlock.use" }, { 0, "shake", 0.25 }, { 0.3, "shake", 0.4 }, { 0.6, "shake", 0.8 }, { 0.6, "flash", "light" } } },
	["chapter.stomp"] = { length = afterHit(1.25), draw = stomp, cues = { { "hit", "sound", "hit.land.big" }, { "hit", "shake", 0.6 } } },
	["chapter.shrink"] = { length = 1, draw = shrink },
	["chapter.curse"] = { length = 1.25, draw = curse, cues = { { 0, "sound", "any.dark" } } },
	["chapter.note"] = { length = 0.85, draw = note, cues = { { 0, "sound", "page.drop" }, { 0.45, "sound", "unlock.use" } } },
}
