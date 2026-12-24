--!strict
-- Things you win: ink, gold and torn pages that fly to you, a new level, a new rank, and getting back up.
-- c.target() is where the player is right now. c.hits says when each piece arrives.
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
local GOLD, GOLD_PALE, GOLD_DEEP = S.gold, Color3.fromHex("FFE3A0"), Color3.fromHex("8A5A1C")
local INK, INK_LIGHT = Color3.fromHex("4B3A9E"), Color3.fromHex("B7A6FF")
local DUST, DUST_PALE = Color3.fromHex("8E8474"), Color3.fromHex("CFC6B4")
local PAGE, PAGE_EDGE = Color3.fromHex("F3E9D2"), Color3.fromHex("C1343C")

local function flat(at: Vector3, lift: number?): CFrame
	return CFrame.new(at.X, at.Y + (lift or 0.14), at.Z)
end

-- ───────────── things that fly to you ─────────────
type Piece = (d: Draw, c: Cast, at: Vector3, t: number, seed: number, size: number) -> ()

-- Every piece jumps up where the enemy fell, hangs for a moment and then rushes to the player.
local function pickups(d: Draw, t: number, c: Cast, high: number, trail: Color3, piece: Piece)
	local home = S.chest(c.target())
	for i, h in c.hits do
		local s = c.seed + i * 2.7
		local begin = h.t - 0.42 - 0.2 * rand(s)
		local a = (i + rand(s + 1)) / #c.hits * TAU
		local out = 3 + 5 * rand(s + 2)
		local top = (c.to :: Vector3) + Vector3.new(math.cos(a) * out, high * (0.7 + 0.5 * rand(s + 3)), math.sin(a) * out)
		local x = Ease.at(t, begin, h.t)
		local function place(k: number): Vector3
			local bend = top:Lerp(home, 0.3) + UP * 3
			return top * ((1 - k) * (1 - k)) + bend * (2 * k * (1 - k)) + home * (k * k)
		end
		if t < begin then
			local rise = Ease.outCubic(Ease.at(t, 0, 0.32))
			local at = (c.to :: Vector3):Lerp(top, rise) + UP * (1.2 * math.sin(rise * math.pi) + 0.25 * math.sin(t * 6 + s))
			piece(d, c, at, t, s, math.min(1, t * 9))
		elseif x < 1 then
			local k = Ease.inCubic(x)
			local at = place(k)
			local tail = place(math.max(0, k - 0.16))
			if (at - tail).Magnitude > 0.3 then
				d:cone(along(at, tail - at), 0.26, (at - tail).Magnitude, trail, 0.8)
			end
			piece(d, c, at, t, s, 1 - 0.35 * x)
		else
			local late = Ease.at(t, h.t, h.t + 0.2)
			if late < 1 then
				S.wave(d, S.facing(d, c, home), late, 0.4, 1.9, 0.4, trail, 1)
			end
		end
	end
end

local function drop(d: Draw, c: Cast, at: Vector3, t: number, seed: number, size: number)
	local w = 1.75 * size * (1 + 0.08 * math.sin(t * 12 + seed))
	S.drop(d, c, CFrame.new(at), w, w * 1.45, S.ink, INK, nil, 1)
	d:ball(at + (S.eye(d, c).Position - at).Unit * w * 0.5 + Vector3.new(-w * 0.12, w * 0.12, 0), w * 0.26, INK_LIGHT, 1)
end

local function coin(d: Draw, _c: Cast, at: Vector3, t: number, seed: number, size: number)
	local cf = CFrame.new(at) * CFrame.Angles(0, t * 7 + seed, 0) * CFrame.Angles(math.rad(90), 0, 0)
	d:post(cf, 1.7 * size, 0.26, GOLD_DEEP, 1, "smooth")
	d:post(cf, 1.44 * size, 0.32, GOLD, 1, "smooth")
	d:post(cf, 0.75 * size, 0.38, GOLD_PALE, 1, "smooth")
end

local function page(d: Draw, _c: Cast, at: Vector3, t: number, seed: number, size: number)
	local cf = CFrame.new(at) * CFrame.Angles(math.sin(t * 5 + seed) * 0.5, t * 2.6 + seed, math.cos(t * 4 + seed) * 0.4)
	d:box(cf, Vector3.new(2.3, 3.1, 0.14) * size, PAGE, 1, "smooth")
	d:box(cf, Vector3.new(2.6, 3.4, 0.08) * size, PAGE_EDGE, 1, "smooth")
	for i = 1, if d.low then 1 else 3 do
		d:box(cf * CFrame.new(-0.15 * size, (1.3 - i * 0.62) * size, 0), Vector3.new((1.7 - 0.3 * i) * size, 0.17 * size, 0.2 * size), S.ink, 1, "smooth")
	end
end

local function lastArrival(c: Cast): number
	return if #c.hits > 0 then c.hits[#c.hits].t + 0.21 else 0.1
end

-- ───────────── light that climbs around the player ─────────────
local function pillar(d: Draw, at: Vector3, t: number, o: { n: number, radius: number, high: number, width: number, color: Color3, color2: Color3, seed: number, time: number })
	for i = 1, if d.low then math.ceil(o.n * 0.6) else o.n do
		local s = o.seed + i * 1.9
		local x = Ease.at(t, o.time * 0.45 * rand(s), o.time * (0.7 + 0.3 * rand(s + 1)))
		if x > 0 and x < 1 then
			local a = i / o.n * TAU
			local r = o.radius * (0.75 + 0.35 * rand(s + 2))
			local from, to = o.high * Ease.inQuad(x), o.high * Ease.outCubic(x)
			d:cone(along(at + Vector3.new(math.cos(a) * r, from, math.sin(a) * r), UP), o.width, to - from, if i % 3 == 0 then o.color2 else o.color, 1)
		end
	end
end

-- Loose book pages that climb in a spiral around a place.
local function spiral(d: Draw, at: Vector3, t: number, o: { n: number, radius: number, high: number, time: number, size: number, seed: number, trim: Color3 })
	for i = 1, if d.low then math.ceil(o.n * 0.5) else o.n do
		local x = Ease.at(t, 0.35 * o.time * i / o.n, o.time * (0.65 + 0.35 * i / o.n))
		if x > 0 and x < 1 then
			local a = i / o.n * 2 * TAU + x * 7
			local r = o.radius * (0.6 + 0.5 * math.sin(x * math.pi))
			local w = o.size * math.min(1, x * 6) * math.min(1, (1 - x) * 5)
			local cf = CFrame.new(at + Vector3.new(math.cos(a) * r, 0.6 + o.high * x, math.sin(a) * r)) * CFrame.Angles(0, -a, 0) * CFrame.Angles(0.35, 0, 0.3)
			d:box(cf, Vector3.new(0.1, w * 1.3, w), S.paper, 1, "smooth")
			d:box(cf, Vector3.new(0.06, w * 1.42, w * 1.12), o.trim, 1, "smooth")
		end
	end
end

local function levelUp(d: Draw, t: number, c: Cast)
	local at = c.target() :: Vector3
	S.wave(d, flat(at), Ease.at(t, 0, 0.5), 1, 9, 1.8, GOLD, 1, S.ink)
	S.wave(d, flat(at, 0.2), Ease.at(t, 0.12, 0.7), 1, 6, 0.8, S.white, 1)
	local shut = 1 - Ease.at(t, 0.95, 1.35)
	d:ring(flat(at, 0.13) * CFrame.Angles(0, t * 1.6, 0), 3.4, 0.3, GOLD, shut, 360 * Ease.outQuint(Ease.at(t, 0.05, 0.4)))
	S.soft(d, c, t, 0.05, "embers", at + UP, { n = 34, size = 0.55, colors = { S.white, GOLD_PALE, GOLD }, wide = Vector3.new(6, 1, 6), speed = { 2, 9 }, life = { 0.7, 1.5 }, rise = 13, seed = c.seed })
	pillar(d, at, t, { n = 14, radius = 2.7, high = 15, width = 0.24, color = GOLD, color2 = GOLD_PALE, seed = c.seed, time = 1.2 })
	spiral(d, at, t, { n = 8, radius = 3.4, high = 9, time = 1.35, size = 1.2, seed = c.seed, trim = GOLD })
	if t < 0.3 then
		S.star(d, c, S.chest(at) + UP * 3.4, 5 * Ease.pop(t / 0.3, 0.3), GOLD_PALE, 1 - t / 0.3, t, 8, 0.1, GOLD)
	end
end

-- A quill as tall as a knight, nib down.
local function quill(d: Draw, cf: CFrame, alpha: number)
	d:cone(cf * CFrame.new(0, 1.3, 0) * CFrame.Angles(math.pi, 0, 0), 0.28, 1.3, GOLD_DEEP, alpha)
	d:post(cf * CFrame.new(0, 2.6, 0), 0.24, 2.8, S.paper, alpha, "smooth")
	d:ball(cf * CFrame.new(0.15, 5.4, 0), Vector3.new(1.5, 5, 0.3), S.paper, alpha, "smooth")
	d:ball(cf * CFrame.new(0.15, 5.4, 0.06), Vector3.new(1.75, 5.35, 0.24), GOLD, alpha, "smooth")
	d:post(cf * CFrame.new(0.1, 5.2, -0.14), 0.12, 4.6, GOLD_DEEP, alpha, "smooth")
end

-- A great quill runs around the player and draws a ring of ink. When the ring closes it turns to gold and bursts upward.
local CLOSED = 0.85
local function rankUp(d: Draw, t: number, c: Cast)
	local at = c.target() :: Vector3
	local draw = Ease.smooth(Ease.at(t, 0.08, CLOSED))
	local shut = 1 - Ease.inQuad(Ease.at(t, 2, 2.4))
	local r = 6
	local gold = Ease.at(t, CLOSED, CLOSED + 0.12)
	local tint = S.ink:Lerp(GOLD, gold)
	local face = CFrame.Angles(0, c.seed, 0)
	-- the arc grows from its start, so turn it by half of what is drawn
	d:ring(flat(at, 0.16) * face * CFrame.Angles(0, -draw * math.pi, 0), r, 0.75, tint, shut, 360 * draw)
	d:ring(flat(at, 0.14) * face * CFrame.Angles(0, -draw * math.pi, 0), r + 0.3, 0.28, GOLD, shut, 360 * draw)
	if t < CLOSED + 0.2 then
		local a = face * CFrame.Angles(0, -draw * TAU, 0)
		local up = 9 * Ease.inQuad(Ease.at(t, CLOSED, CLOSED + 0.2)) + 6 * (1 - Ease.outCubic(Ease.at(t, 0, 0.12)))
		quill(d, flat(at, up) * a * CFrame.new(0, 0, -r + 0.35) * CFrame.Angles(0.25, 0, -0.5), 1 - Ease.at(t, CLOSED + 0.08, CLOSED + 0.2))
	end
	local late = t - CLOSED
	if late > 0 then
		S.wave(d, flat(at, 0.2), Ease.at(late, 0, 0.6), 4, 19, 3.4, GOLD, 1, S.ink)
		S.wave(d, flat(at, 0.26), Ease.at(late, 0.1, 0.75), 3, 13, 1.3, S.white, 1)
		S.glyph(d, flat(at, 0.18), r * 0.84, GOLD_PALE, shut, t, Ease.outQuint(Ease.at(late, 0, 0.3)), 4)
		S.soft(d, c, t, CLOSED, "embers", at + UP, { n = 70, size = 0.75, colors = { S.white, GOLD_PALE, GOLD }, wide = Vector3.new(11, 1, 11), speed = { 3, 16 }, life = { 0.8, 1.9 }, rise = 16, seed = c.seed })
		S.puffs(d, c, at, late, { n = 14, bunch = 3, size = 3.4, spread = 13, rise = 1.5, life = 0.9, color = Color3.fromHex("D8C79C"), seed = c.seed })
		pillar(d, at, late, { n = 20, radius = 5, high = 26, width = 0.36, color = GOLD, color2 = GOLD_PALE, seed = c.seed, time = 1.3 })
		spiral(d, at, late, { n = 14, radius = 5, high = 14, time = 1.5, size = 1.7, seed = c.seed, trim = c.color.main })
		if late < 0.35 then
			S.split(d, c, 0.5 * (1 - late / 0.35), 1 - late / 0.35, function(off, color, alpha)
				S.star(d, c, S.chest(at) + UP * 4 + off, 11 * Ease.pop(late / 0.35, 0.25), color, alpha, 0, 8, 0.07)
			end)
			S.star(d, c, S.chest(at) + UP * 4, 9 * Ease.pop(late / 0.35, 0.25), GOLD_PALE, 1 - late / 0.35, 0, 8, 0.09, GOLD)
		end
	end
end

-- ───────────── hurt, down, up, healed ─────────────
local function hurt(d: Draw, t: number, c: Cast)
	local at = S.chest(c.target())
	local x = Ease.at(t, 0, 0.3)
	S.star(d, c, at, 4 * Ease.pop(x, 0.2), S.ink, 1 - x, c.seed, 8, 0.12, Color3.fromHex("C1343C"))
	d:sparks(at, t, { n = 7, seed = c.seed, color = S.ink, color2 = Color3.fromHex("C1343C"), speed = 15, spread = 1, gravity = 45, size = 0.5, long = 1.8, life = 0.45, mat = "smooth" })
end

local function down(d: Draw, t: number, c: Cast)
	local at = c.target() :: Vector3
	local wide = Ease.outQuint(Ease.at(t, 0, 0.5)) * (1 - Ease.inCubic(Ease.at(t, 1.2, 1.6)))
	S.blot(d, at, 5 * wide, S.ink, 1, c.seed, 10)
	S.wave(d, flat(at, 0.2), Ease.at(t, 0, 0.5), 1, 8, 1.2, c.color.main, 1, S.ink)
	S.scraps(d, at + UP * 2, t, { n = 10, seed = c.seed, speed = 14, up = 9, size = 1, life = 1.4, color = S.paper, color2 = c.color.main, fall = 4 })
end

local function up(d: Draw, t: number, c: Cast)
	local at = c.target() :: Vector3
	S.wave(d, flat(at), Ease.at(t, 0.1, 0.6), 1, 9, 1.6, c.color.light, 1, S.ink)
	pillar(d, at, t, { n = 12, radius = 2.6, high = 13, width = 0.26, color = c.color.main, color2 = c.color.light, seed = c.seed, time = 0.9 })
	spiral(d, at, t, { n = 9, radius = 3.2, high = 8, time = 1.05, size = 1.3, seed = c.seed, trim = c.color.main })
end

local function heal(d: Draw, t: number, c: Cast)
	local at = c.target() :: Vector3
	S.wave(d, flat(at), Ease.at(t, 0, 0.5), 1, 5, 0.8, GOLD_PALE, 1, GOLD_DEEP)
	for i = 1, if d.low then 3 else 6 do
		local s = c.seed + i * 2.1
		local x = Ease.at(t, 0.05 * i, 0.5 + 0.06 * i)
		if x > 0 and x < 1 then
			local a = i / 6 * TAU + x * 1.5
			local cf = S.facing(d, c, at + Vector3.new(math.cos(a) * 2, 0.8 + 5 * Ease.outQuad(x), math.sin(a) * 2))
			local w = 0.9 * Ease.bump(x) * (0.7 + 0.5 * rand(s))
			d:box(cf, Vector3.new(w, 0.1, w * 0.34), GOLD_PALE, 1)
			d:box(cf, Vector3.new(w * 0.34, 0.1, w), GOLD_PALE, 1)
		end
	end
end

-- A small coloured print under every step of someone who runs.
local function step(d: Draw, t: number, c: Cast)
	local shut = 1 - Ease.inQuad(t / 0.9)
	S.blot(d, c.to, 0.62 * Ease.outQuint(math.min(1, t / 0.1)) * shut, c.color.main, 1, c.seed, 3)
end

-- You land after a jump: dust runs outward over the floor. c.power says how hard, 0 to 1.
local function touch(d: Draw, t: number, c: Cast)
	local x = Ease.at(t, 0, 0.42)
	local wide = 2.2 + 2.6 * c.power
	d:ring(flat(c.to), wide * Ease.outCubic(x), 0.7 * (1 - x), DUST_PALE, 0.7 * (1 - x))
	S.soft(d, c, t, 0, "dust", c.to + UP * 0.2, { n = if c.low then 6 else 14, size = 2 + 1.4 * c.power, colors = { DUST_PALE, DUST }, wide = Vector3.new(1.2, 0.2, 1.2), speed = { 5, 9 + 6 * c.power }, life = { 0.4, 0.74 }, rise = 1.2, see = 0.8, seed = c.seed })
end

return {
	inkDrop = {
		length = lastArrival,
		draw = function(d: Draw, t: number, c: Cast)
			pickups(d, t, c, 6, INK_LIGHT, drop)
		end,
		cues = { { "each", "sound", "ink.get" } },
	},
	coin = {
		length = lastArrival,
		draw = function(d: Draw, t: number, c: Cast)
			pickups(d, t, c, 5, GOLD_PALE, coin)
		end,
		cues = { { "each", "sound", "coin.get" } },
	},
	tornPage = {
		length = lastArrival,
		draw = function(d: Draw, t: number, c: Cast)
			pickups(d, t, c, 8.5, Color3.fromHex("FF9AA8"), page)
		end,
		cues = { { 0, "sound", "page.drop" }, { "each", "sound", "page.get" } },
	},
	levelUp = { length = 1.4, draw = levelUp, cues = { { 0, "sound", "level.up" } } },
	rankUp = { length = 2.45, draw = rankUp, cues = { { 0, "sound", "rank.draw" }, { CLOSED, "sound", "rank.up" }, { CLOSED, "shake", 0.3 } } },
	hurt = { length = 0.62, draw = hurt, cues = { { 0, "sound", "hurt" } } },
	down = { length = 1.62, draw = down, cues = { { 0, "sound", "down" } } },
	up = { length = 1.1, draw = up, cues = { { 0, "sound", "up" } } },
	heal = { length = 0.9, draw = heal, cues = { { 0, "sound", "heal" } } },
	step = { length = 0.9, draw = step },
	touch = { length = 0.75, draw = touch, cues = { { 0, "sound", "me.cape" } } },
}
