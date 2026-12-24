--!strict
-- How loot looks. Every piece is drawn fresh each frame from balls, boxes and posts, so the same drawing works on the
-- ground, in flight, over the forge and in a small picture on a screen.
--   Loot.draw(d, "gem", CFrame, seconds, size, alpha)    the piece itself, about 1.4 studs high at size 1
--   Loot.simple(d, "gem", CFrame, size, alpha)           the same in two parts, for far away
--   Loot.glow(d, "gem", floor, seconds, alpha, plain)    the mark on the ground: the better the rank, the taller the light
local Shared = script.Parent.Parent
local Content = require(Shared.Content)
local Draw = require(Shared.Kit.Draw)
local Ease = require(Shared.Kit.Ease)

type Draw = Draw.Draw
type Paint = { main: Color3, light: Color3, deep: Color3 }
type Shape = (Draw, CFrame, number, number, Paint, number) -> () -- d, middle, size, seconds, colours, alpha

local V, A, rad = Vector3.new, CFrame.Angles, math.rad
local WHITE = Color3.new(1, 1, 1)
local GOLD, GOLD_LIGHT = Color3.fromHex("E8A93A"), Color3.fromHex("FFE3A0")
local PAPER, INK = Color3.fromHex("F3E8CF"), Color3.fromHex("3B3448")

local function at(cf: CFrame, s: number, x: number, y: number, z: number): CFrame
	return cf * CFrame.new(x * s, y * s, z * s)
end

-- A tapered curve of posts: horns, fangs, tongues. turn = degrees it bends over its whole length.
local function curve(d: Draw, foot: CFrame, s: number, n: number, long: number, wide: number, thin: number, turn: number, from: Color3, to: Color3, alpha: number, mat: string): CFrame
	local here, step = foot, long / n
	for i = 1, n do
		local f = (i - 1) / math.max(1, n - 1)
		here *= A(0, 0, rad(turn / n))
		d:post(at(here, s, 0, step / 2, 0), (wide + (thin - wide) * f) * s, step * 1.18 * s, from:Lerp(to, f), alpha, mat)
		here = at(here, s, 0, step, 0)
	end
	return here
end

-- barbs on both sides of a bent spine, longest in the middle
local function feather(d: Draw, cf: CFrame, s: number, p: Paint, alpha: number, spine: Color3)
	local here = at(cf * A(0, 0, rad(24)), s, 0.12, -0.78, 0)
	for i = 0, 7 do
		here = at(here * A(0, 0, rad(-6)), s, 0, 0.19, 0)
		d:post(here, (0.075 - i * 0.006) * s, 0.22 * s, spine, alpha, "smooth")
		if i >= 1 then
			local f = (i - 1) / 6
			local long = (0.2 + 0.34 * math.sin(math.pi * (0.22 + 0.62 * f))) * s
			local color = p.main:Lerp(p.light, f * f)
			for side = -1, 1, 2 do
				if not (i == 3 and side == 1) and not (d.low and i % 2 == 0) then -- a gap, as real feathers have
					d:ball(here * A(0, 0, rad(-side * (52 - 26 * f))) * CFrame.new(side * long * 0.42, 0.05 * s, 0), V(long, 0.21 * s, 0.07 * s), color, alpha, "smooth")
				end
			end
		end
	end
	d:ball(at(here, s, 0, 0.12, 0), V(0.16 * s, 0.34 * s, 0.07 * s), p.light, alpha, "smooth")
end

-- a cut stone in steps, wide near the top and pointed below: height, width, how light
local CUT = { { 0.4, 0.5, 1 }, { 0.3, 0.72, 0.75 }, { 0.18, 0.92, 0.45 }, { 0.06, 0.78, 0.15 }, { -0.06, 0.6, -0.1 }, { -0.18, 0.42, -0.3 }, { -0.3, 0.22, -0.5 } }
local function gem(d: Draw, cf: CFrame, s: number, t: number, p: Paint, alpha: number)
	for _, step in CUT do
		local color = if step[3] >= 0 then p.main:Lerp(p.light, step[3]) else p.main:Lerp(p.deep, -step[3])
		for i = 0, if d.low then 0 else 1 do
			d:box(at(cf * A(0, rad(i * 45), 0), s, 0, step[1], 0), V(step[2] * s, (0.13 - i * 0.012) * s, step[2] * s), color, alpha, "glass")
		end
	end
	d:box(at(cf, s, 0, 0.47, 0) * A(0, rad(22), 0), V(0.3 * s, 0.03 * s, 0.3 * s), WHITE, alpha)
	for i = 1, 3 do
		local a = t * 1.8 + i * 2.094
		d:box(at(cf, s, math.cos(a) * 0.86, math.sin(t * 2 + i) * 0.16, math.sin(a) * 0.86) * A(t * 2, t * 3, 0), 0.13 * s, p.light, alpha)
	end
end

local SHAPES: { [string]: Shape } = {
	page = function(d, cf, s, _t, p, a)
		local lean = cf * A(rad(-8), 0, rad(9))
		d:box(at(lean, s, 0, -0.12, 0), V(0.92 * s, 0.96 * s, 0.05 * s), PAPER, a, "smooth")
		d:box(at(lean, s, 0.02, 0.47, 0.11) * A(rad(38), 0, 0), V(0.88 * s, 0.36 * s, 0.05 * s), p.light, a, "smooth")
		d:box(at(lean, s, -0.1, -0.06, 0.05) * A(0, 0, rad(-14)), V(0.86 * s, 0.9 * s, 0.04 * s), p.main, a, "smooth")
		for i = 0, 2 do
			d:box(at(lean, s, -0.05 - i * 0.05, 0.16 - i * 0.2, -0.035), V((0.62 - i * 0.12) * s, 0.06 * s, 0.02 * s), INK, a, "smooth")
		end
	end,
	shard = function(d, cf, s, _t, p, a)
		local function crystal(x: number, y: number, tilt: number, long: number, wide: number, color: Color3)
			local up = at(cf, s, x, y, 0) * A(0, 0, rad(tilt)) * A(0, rad(45), 0)
			d:box(up, V(wide * s, long * s, wide * s), color, a, "glass")
			d:box(at(up, s, 0, long / 2, 0) * A(rad(45), 0, rad(35)), wide * 0.72 * s, p.light, a, "glass")
			d:box(at(up, s, 0, -long / 2, 0) * A(rad(45), 0, rad(35)), wide * 0.6 * s, p.deep, a, "glass")
		end
		crystal(0, 0.08, -8, 0.95, 0.36, p.main)
		crystal(0.3, -0.2, -34, 0.55, 0.24, p.main:Lerp(p.light, 0.4))
		crystal(-0.28, -0.24, 30, 0.45, 0.2, p.main:Lerp(p.deep, 0.35))
	end,
	gear = function(d, cf, s, _t, p, a)
		local flat = cf * A(rad(90), 0, 0)
		d:post(flat, 1.02 * s, 0.24 * s, p.main, a, "metal")
		d:post(flat, 0.66 * s, 0.3 * s, p.deep, a, "metal")
		d:post(flat, 0.24 * s, 0.36 * s, p.light, a)
		for i = 1, 8 do
			local bent = if i == 3 then rad(34) else 0
			d:box(cf * A(0, 0, i * math.pi / 4) * CFrame.new(0, 0.58 * s, 0) * A(0, 0, bent), V(0.24 * s, 0.28 * s, 0.22 * s), if i == 3 then p.light else p.main, a, "metal")
		end
	end,
	bone = function(d, cf, s, _t, p, a)
		local lean = cf * A(0, 0, rad(-32))
		local white = PAPER:Lerp(p.light, 0.25)
		d:post(lean, 0.25 * s, 0.95 * s, white, a, "smooth")
		for i = -1, 1, 2 do
			d:ball(at(lean, s, 0.15, i * 0.52, 0), 0.38 * s, white, a, "smooth")
			d:ball(at(lean, s, -0.15, i * 0.52, 0), 0.38 * s, white, a, "smooth")
			d:post(at(lean, s, 0, i * 0.2, 0), 0.31 * s, 0.07 * s, p.main, a)
		end
	end,
	feather = function(d, cf, s, _t, p, a)
		feather(d, cf, s, p, a, p.light)
	end,
	scale = function(d, cf, s, t, p, a)
		d:box(at(cf, s, 0, -0.3, 0) * A(0, 0, rad(45)), V(0.62 * s, 0.62 * s, 0.14 * s), p.deep, a, "metal")
		d:ball(cf, V(1.06 * s, 1.16 * s, 0.22 * s), p.main, a, "metal")
		d:ball(at(cf, s, 0, 0.05, 0), V(0.76 * s, 0.84 * s, 0.28 * s), p.light, a, "metal")
		d:ball(at(cf, s, 0, 0.09, 0), V(0.3 * s, 0.42 * s, 0.34 * s), WHITE:Lerp(p.light, 0.5 + 0.5 * math.sin(t * 4)), a)
	end,
	horn = function(d, cf, s, t, p, a)
		local foot = at(cf, s, 0.34, -0.62, 0) * A(0, 0, rad(-18))
		d:post(at(foot, s, 0, 0.02, 0), 0.62 * s, 0.14 * s, p.deep, a, "metal")
		local tip = curve(d, foot, s, 7, 1.45, 0.52, 0.1, 96, p.main, p.light, a, "smooth")
		d:ball(tip, 0.22 * s, WHITE, a)
		if t * 1.7 % 1 < 0.45 then
			d:zap(tip.Position, at(foot, s, 0, 0.2, 0).Position, 0.05 * s, p.light, a, math.floor(t * 14), 0.3)
		end
	end,
	gem = gem,

	-- the six captains' trophies
	bellTongue = function(d, cf, s, t, _p, a)
		local swing = at(cf, s, 0, 0.55, 0) * A(0, 0, math.sin(t * 3) * 0.28)
		d:post(at(swing, s, 0, -0.42, 0), 0.15 * s, 0.95 * s, GOLD, a, "metal")
		d:post(swing, 0.36 * s, 0.13 * s, GOLD_LIGHT, a, "metal")
		d:ball(at(swing, s, 0, -0.98, 0), 0.56 * s, GOLD, a, "metal")
		d:post(at(swing, s, 0, -0.98, 0), 0.59 * s, 0.09 * s, INK, a, "smooth")
	end,
	paperCrown = function(d, cf, s, _t, p, a)
		for i = 1, 7 do
			local side = cf * A(0, i * 2 * math.pi / 7, 0) * CFrame.new(0, -0.1 * s, -0.52 * s)
			d:box(side, V(0.5 * s, 0.4 * s, 0.05 * s), if i % 2 == 0 then PAPER else p.light, a, "smooth")
			d:box(at(side, s, 0, 0.2, 0) * A(0, 0, rad(45)), V(0.32 * s, 0.32 * s, 0.045 * s), if i % 2 == 0 then PAPER else p.light, a, "smooth")
			d:ball(at(side, s, 0, 0.44, 0), 0.12 * s, p.main, a)
		end
	end,
	glassFang = function(d, cf, s, _t, p, a)
		local foot = at(cf, s, 0.18, 0.62, 0) * A(0, 0, rad(172))
		d:post(foot, 0.62 * s, 0.2 * s, Color3.fromHex("FF9A3D"), a)
		curve(d, foot, s, 6, 1.35, 0.52, 0.07, -46, p.light, p.main, a * 0.9, "glass")
	end,
	anchorRing = function(d, cf, s, _t, p, a)
		for i = 1, 12 do
			local seg = cf * A(0, 0, i * math.pi / 6) * CFrame.new(0, 0.55 * s, 0)
			d:box(seg, V(0.32 * s, 0.17 * s, 0.17 * s), if i % 3 == 0 then p.light else p.main, a, "metal")
		end
		d:post(at(cf, s, 0, 0.06, 0), 0.12 * s, 0.82 * s, GOLD, a, "metal")
		d:box(at(cf, s, 0, 0.3, 0), V(0.3 * s, 0.09 * s, 0.09 * s), GOLD, a, "metal")
		for i = -1, 1, 2 do -- the two arms
			d:box(at(cf, s, i * 0.15, -0.28, 0) * A(0, 0, rad(i * 34)), V(0.4 * s, 0.12 * s, 0.12 * s), GOLD, a, "metal")
			d:box(at(cf, s, i * 0.33, -0.12, 0) * A(0, 0, rad(i * 45)), 0.17 * s, GOLD_LIGHT, a, "metal")
		end
	end,
	dukeFeather = function(d, cf, s, t, p, a)
		feather(d, cf, s * 1.12, p, a, GOLD_LIGHT)
		for i = 0, 1 do
			local a0 = t * 2.4 + i * math.pi
			d:ball(at(cf, s, math.cos(a0) * 0.62, math.sin(t * 3 + i) * 0.4, math.sin(a0) * 0.62), 0.12 * s, WHITE, a)
		end
	end,
	frostTear = function(d, cf, s, t, _p, a)
		local ice, pale = Color3.fromHex("7FD4FF"), Color3.fromHex("E6FAFF")
		d:ball(at(cf, s, 0, -0.2, 0), 0.92 * s, ice, a * 0.9, "glass")
		for i = 1, 6 do
			d:ball(at(cf, s, 0, -0.06 + i * 0.13, 0), (0.88 - i * 0.13) * s, ice:Lerp(pale, i / 6), a * 0.9, "glass")
		end
		d:ball(at(cf, s, -0.16, -0.12, -0.34), V(0.2 * s, 0.3 * s, 0.1 * s), WHITE, a)
		for i = 1, 3 do
			local turn = t + i * 2.094
			d:box(at(cf, s, math.cos(turn) * 0.75, -0.1, math.sin(turn) * 0.75) * A(t, t * 2, 0), 0.12 * s, pale, a)
		end
	end,
	-- the last boss of a level leaves it very rarely: two black horns around a coal that breathes
	devilEmblem = function(d, cf, s, t, p, a)
		local beat = 1 + 0.14 * math.max(0, math.sin(t * 3.4)) ^ 3
		d:ball(at(cf, s, 0, -0.12, 0), 0.66 * s * beat, p.main, a, "smooth")
		d:ball(at(cf, s, 0, -0.12, -0.12), 0.4 * s * beat, p.light, a, "neon")
		for side = -1, 1, 2 do
			local foot = at(cf, s, side * 0.16, -0.62, 0) * A(0, 0, rad(-side * 74))
			curve(d, foot, s, 8, 1.75, 0.42, 0.07, side * 128, p.deep, p.main, a, "smooth")
		end
		for i = 1, 4 do -- sparks that rise from the coal
			local way = (t * 0.6 + i * 0.25) % 1
			d:ball(at(cf, s, math.sin(i * 2.4 + t) * 0.3, -0.2 + way * 1.3, 0), 0.1 * s * (1 - way), p.light, a * (1 - way), "neon")
		end
	end,
}

local Loot = {}

local function paint(id: string): (any, Paint)
	local item = Content.lootItem[id]
	return item, { main = item.color, light = item.light, deep = if item.devil then Content.devil.deep else Content.rank[item.rank].deep }
end

function Loot.draw(d: Draw, id: string, cf: CFrame, t: number, size: number?, alpha: number?)
	local item, p = paint(id)
	local shape = SHAPES[item.plain] or SHAPES[item.shape]
	shape(d, cf, (size or 1) * (if item.trophy then 1.15 else 1), t, p, alpha or 1)
end

function Loot.simple(d: Draw, id: string, cf: CFrame, size: number?, alpha: number?)
	local _, p = paint(id)
	local s = (size or 1) * 0.72
	d:box(cf * A(rad(45), 0, rad(35.3)), s, p.main, alpha or 1, "smooth")
	d:box(cf * A(rad(-45), 0, rad(35.3)), s * 0.8, p.light, alpha or 1, "smooth")
end

-- floor: the spot on the ground. plain: only the ring, for weak phones and for pieces far away.
function Loot.glow(d: Draw, id: string, floor: Vector3, t: number, alpha: number, plain: boolean?)
	local item, p = paint(id)
	local rank: number = Content.rank[item.rank].order
	local wide = 1.15 + rank * 0.1
	d:ring(floor + V(0, 0.09, 0), wide * (1 + 0.05 * math.sin(t * 3)), 0.12 + rank * 0.015, p.main, 0.85 * alpha)
	if plain then
		return
	end
	d:disc(floor + V(0, 0.06, 0), wide * 0.92, p.main, 0.28 * alpha)
	if item.trophy then
		d:ring(floor + V(0, 0.1, 0), wide * 1.3, 0.14, GOLD, 0.9 * alpha)
	end
	-- the light over it: a hand high for F, as tall as a tower for SS. It stands behind the piece and thins out upward.
	local tall = 1.6 + rank * rank * 0.2 + rank * 0.9
	local slim = 0.2 + rank * 0.05
	local breath = 1 + 0.08 * math.sin(t * 2.4)
	d:post(floor + V(0, tall * 0.5, 0), slim * 1.7 * breath, tall, p.main, 0.2 * alpha)
	d:post(floor + V(0, tall * 0.32, 0), slim * 2.8 * breath, tall * 0.64, p.main, 0.13 * alpha)
	if rank >= 3 or item.trophy then
		d:post(floor + V(0, tall * 0.55, 0), slim * 0.62, tall * 0.9, p.light, 0.6 * alpha)
	end
	if rank >= 5 then
		for i = 0, 1 do
			d:ring(CFrame.new(floor + V(0, 0.12, 0)) * A(0, t * 1.6 + i * math.pi, 0), wide * 1.55, 0.14, p.light, 0.8 * alpha, 110)
		end
		d:motes(floor, t, { n = 4 + rank, radius = wide, height = 5, color = p.light, size = 0.26, seed = rank })
	end
	if rank >= 7 then
		local wave = t * 0.8 % 1
		d:ring(floor + V(0, 0.08, 0), wide + Ease.outCubic(wave) * 3.6, 0.2 * (1 - wave) + 0.02, p.light, (1 - wave) * 0.8 * alpha)
		d:light(floor + V(0, 2, 0), p.main, 14, 0.8 * alpha)
	end
end

return Loot
