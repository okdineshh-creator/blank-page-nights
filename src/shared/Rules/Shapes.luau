--!strict
-- The ground shape of every attack. The server tests hits with these pieces and phones draw the floor
-- warning from the same pieces, so what is drawn is exactly what hurts. Pure sums, no Roblox calls.
local Types = require(script.Parent.Parent.Types)

type Attack = Types.Attack

local Shapes = {}

-- Where an attack points. For flood, tx and tz are the middle of the fight circle and spots are the safe places.
export type Aim = {
	x: number, z: number, face: number, tx: number, tz: number,
	hitAt: number, -- when the first piece lands
	spots: { { number } }?,
	arena: number?, -- radius of the fight circle, for flood
	way: number?, -- ring with an opening: how many degrees beside the target it begins, below 0 on the left
}

-- kind    what it is                                              fields used
-- circle  round spot                                              x z radius
-- cone    slice in front                                          x z face range angle
-- strip   straight bar in front                                   x z face range radius (half width)
-- flood   everywhere in the circle except the spots               x z range spots radius (their size)
-- ring    grows from the middle, hits as it passes                x z range speed radius (thickness), face angle (its opening)
-- arm     long arm that turns                                     x z face range angle radius time
-- dash    the attacker rushes along a strip                       x z face range radius time
export type Piece = {
	kind: string, index: number, at: number, till: number, x: number, z: number, face: number,
	radius: number, range: number, angle: number, speed: number, spots: { { number } }?,
}

Shapes.DashTime = 0.42 -- seconds one charge takes

local rad, sin, cos, sqrt, abs, max, min = math.rad, math.sin, math.cos, math.sqrt, math.abs, math.max, math.min

-- face in degrees, 0 looks toward -z, like everything else in the game
function Shapes.dir(face: number): (number, number)
	local a = rad(face)
	return -sin(a), -cos(a)
end

function Shapes.faceTo(x: number, z: number, tx: number, tz: number): number
	local dx, dz = tx - x, tz - z
	if dx * dx + dz * dz < 1e-6 then
		return 0
	end
	return math.deg(math.atan2(-dx, -dz)) % 360
end

-- difference between two directions, -180 to 180
function Shapes.turn(from: number, to: number): number
	return (to - from + 180) % 360 - 180
end

local function piece(kind: string, index: number, at: number, till: number, aim: Aim, a: Attack): Piece
	return {
		kind = kind, index = index, at = at, till = till, x = aim.x, z = aim.z, face = aim.face,
		radius = a.radius or 0, range = a.range or 0, angle = a.angle or 0, speed = a.speed or 0, spots = nil,
	}
end

-- How many times the attack lands and how far apart.
local function beats(a: Attack): (number, number)
	if a.shape == "zone" or a.shape == "orbit" then
		local gap = a.gap or 0.5
		return max(1, math.floor((a.time or 0) / gap + 0.5)), gap
	elseif a.shape == "star" then
		return a.waves or 1, a.gap or 0
	end
	return a.count or 1, a.gap or 0
end
Shapes.beats = beats

-- Every piece of an attack, in order. Bolt and chain fly at targets and have no ground shape.
function Shapes.pieces(a: Attack, aim: Aim): { Piece }
	local out: { Piece } = {}
	local shape, at = a.shape, aim.hitAt
	if shape == "burst" then
		local n, gap = beats(a)
		for i = 1, n do
			local p = piece("circle", i, at + (i - 1) * gap, at + (i - 1) * gap, aim, a)
			p.x, p.z = aim.tx, aim.tz
			out[i] = p
		end
	elseif shape == "zone" or shape == "orbit" then
		local n, gap = beats(a)
		for i = 1, n do
			local p = piece("circle", i, at + (i - 1) * gap, at + (i - 1) * gap, aim, a)
			if shape == "zone" then
				p.x, p.z = aim.tx, aim.tz
			end
			out[i] = p
		end
	elseif shape == "fan" or shape == "line" then
		local n, gap = beats(a)
		for i = 1, n do
			out[i] = piece(if shape == "fan" then "cone" else "strip", i, at + (i - 1) * gap, at + (i - 1) * gap, aim, a)
		end
	elseif shape == "rain" then
		local gap = a.gap or 0
		for i, spot in aim.spots or { { aim.tx, aim.tz } } do
			local p = piece("circle", i, at + (i - 1) * gap, at + (i - 1) * gap, aim, a)
			p.x, p.z = spot[1], spot[2]
			out[i] = p
		end
	elseif shape == "ring" then
		local n, gap = beats(a)
		for i = 1, n do
			local start = at + (i - 1) * gap
			local p = piece("ring", i, start, start + (a.range or 0) / max(1, a.speed or 1), aim, a)
			local way = aim.way or 0
			p.face = (aim.face + way + (if way < 0 then -1 else 1) * (i - 1) * (a.turn or 0)) % 360 -- the opening moves on with every ring
			out[i] = p
		end
	elseif shape == "star" then
		local n, gap = beats(a)
		local arms = a.count or 6
		for i = 1, n do
			for k = 1, arms do
				local p = piece("strip", #out + 1, at + (i - 1) * gap, at + (i - 1) * gap, aim, a)
				p.face = (aim.face + (k - 1) * 360 / arms + (i - 1) * (a.turn or 0)) % 360
				table.insert(out, p)
			end
		end
	elseif shape == "sweep" then
		out[1] = piece("arm", 1, at, at + (a.time or 0.6), aim, a)
	elseif shape == "charge" then
		local n, gap = beats(a)
		for i = 1, n do
			local start = at + (i - 1) * (Shapes.DashTime + gap)
			local p = piece("dash", i, start, start + Shapes.DashTime, aim, a)
			if i % 2 == 0 then -- every second pass comes back along the same strip
				local dx, dz = Shapes.dir(aim.face)
				p.x, p.z, p.face = aim.x + dx * p.range, aim.z + dz * p.range, (aim.face + 180) % 360
			end
			out[i] = p
		end
	elseif shape == "flood" then
		local p = piece("flood", 1, at, at, aim, a)
		p.x, p.z, p.range, p.spots = aim.tx, aim.tz, aim.arena or 48, aim.spots
		out[1] = p
	end
	return out
end

-- How far through its move a ring, arm or dash is, 0 to 1.
function Shapes.progress(p: Piece, now: number): number
	return if p.till <= p.at then 1 else min(1, max(0, (now - p.at) / (p.till - p.at)))
end

-- Where the arm points at a moment.
function Shapes.armFace(p: Piece, now: number): number
	return p.face - p.angle / 2 + p.angle * Shapes.progress(p, now)
end

-- Where the one who charges is at a moment.
function Shapes.dashAt(p: Piece, now: number): (number, number)
	local dx, dz = Shapes.dir(p.face)
	local go = p.range * Shapes.progress(p, now)
	return p.x + dx * go, p.z + dz * go
end

local function inStrip(x: number, z: number, face: number, range: number, half: number, px: number, pz: number, body: number): boolean
	local dx, dz = Shapes.dir(face)
	local rx, rz = px - x, pz - z
	local along = rx * dx + rz * dz
	return along >= -body and along <= range + body and abs(rx * dz - rz * dx) <= half + body
end

-- Is a body (a circle of size `body`) touched at this moment? For moving pieces ask again every step.
function Shapes.touches(p: Piece, now: number, px: number, pz: number, body: number): boolean
	local kind = p.kind
	local rx, rz = px - p.x, pz - p.z
	local far = sqrt(rx * rx + rz * rz)
	if kind == "circle" then
		return far <= p.radius + body
	elseif kind == "cone" then
		if far > p.range + body then
			return false
		elseif far <= body + 1 then
			return true
		end
		local off = abs(Shapes.turn(p.face, Shapes.faceTo(p.x, p.z, px, pz)))
		return off <= p.angle / 2 + math.deg(math.asin(min(1, body / far)))
	elseif kind == "strip" then
		return inStrip(p.x, p.z, p.face, p.range, p.radius, px, pz, body)
	elseif kind == "flood" then
		if far > p.range + body then
			return false
		end
		for _, spot in p.spots or {} do
			local sx, sz = px - spot[1], pz - spot[2]
			if sqrt(sx * sx + sz * sz) <= p.radius then
				return false
			end
		end
		return true
	elseif kind == "ring" then
		local front = (now - p.at) * p.speed
		if front < 0 or far > front + body or far < front - p.radius - body or far > p.range + body then
			return false
		end
		return p.angle <= 0 or far <= body or abs(Shapes.turn(p.face, Shapes.faceTo(p.x, p.z, px, pz))) > p.angle / 2 - math.deg(math.asin(min(1, body / 2 / far)))
	elseif kind == "arm" then
		return inStrip(p.x, p.z, Shapes.armFace(p, now), p.range, p.radius, px, pz, body)
	elseif kind == "dash" then
		local x, z = Shapes.dashAt(p, now)
		local dx, dz = px - x, pz - z
		return sqrt(dx * dx + dz * dz) <= p.radius + body
	end
	return false
end

-- Places for rain (first one on the target) and for flood (safe places, spread around the circle).
-- rng returns 0 up to 1. x, z, arena = the fight circle.
function Shapes.spots(a: Attack, tx: number, tz: number, x: number, z: number, arena: number, rng: () -> number): { { number } }?
	if a.shape == "rain" then
		local out = {}
		for i = 1, a.count or 1 do
			local sx, sz = tx, tz
			if i > 1 then
				local turn, far = rng() * 2 * math.pi, sqrt(rng()) * (a.range or 10)
				sx, sz = tx + cos(turn) * far, tz + sin(turn) * far
			end
			local rx, rz = sx - x, sz - z
			local far = sqrt(rx * rx + rz * rz)
			if far > arena then
				sx, sz = x + rx / far * arena, z + rz / far * arena
			end
			out[i] = { sx, sz }
		end
		return out
	elseif a.shape == "flood" then
		-- safe circles all around. The first one is never where the player stands, but always so close that they get there on foot
		local n, close = a.count or 1, (a.radius or 0) + 5
		local far, sx, sz = 0, x, z
		for _ = 1, 8 do
			local turn, step = rng() * 2 * math.pi, close + 9 * rng()
			sx, sz = tx + cos(turn) * step, tz + sin(turn) * step
			far = sqrt((sx - x) ^ 2 + (sz - z) ^ 2)
			if far < arena * 0.75 then
				break
			end
		end
		if far >= arena * 0.75 then -- a player at the edge: toward the middle
			local out = max(0.1, sqrt((tx - x) ^ 2 + (tz - z) ^ 2))
			sx, sz = tx + (x - tx) / out * (close + 5), tz + (z - tz) / out * (close + 5)
		end
		local out = { { sx, sz } }
		local start = math.atan2(sz - z, sx - x)
		for i = 2, n do
			local turn, step = start + (i - 1 + (rng() - 0.5) * 0.5) / n * 2 * math.pi, arena * (0.3 + 0.42 * rng())
			out[i] = { x + cos(turn) * step, z + sin(turn) * step }
		end
		return out
	end
	return nil
end

-- How far away a target can be and still be hit. Used to choose an attack.
function Shapes.reach(a: Attack): number
	local shape = a.shape
	if shape == "fan" or shape == "line" or shape == "charge" or shape == "ring" or shape == "sweep" or shape == "star" then
		return (a.range or 10) * 0.92
	elseif shape == "orbit" then
		return a.radius or 10
	end
	return 60
end

-- When everything about the attack is over, seconds after the first hit.
function Shapes.length(a: Attack): number
	local n, gap = beats(a)
	if a.shape == "ring" then
		return (n - 1) * gap + (a.range or 0) / max(1, a.speed or 1)
	elseif a.shape == "sweep" then
		return a.time or 0.6
	elseif a.shape == "charge" then
		return n * Shapes.DashTime + (n - 1) * gap
	end
	return (n - 1) * gap
end

return Shapes
