--!strict
-- Shapes that only the ten share, in black, white and red: the hole in the world, comic lines across the picture, a great white
-- star, black fire that stands up round a place, broken ground. Every one of them says only what is there in this one frame.
-- What they wear and what floats round them is in Looks/Ten, this is what they do to others.
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ten = require(ReplicatedStorage.Shared.Looks.Ten)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Parent.Beasts.Steps)
local Ease = Kit.Ease
local rand, rad = Ease.rand, math.rad
local sin, cos = math.sin, math.cos
type D = Kit.Draw

local T = {}
local UP = Vector3.yAxis
local TAU = 2 * math.pi
local hex = Color3.fromHex
local WHITE, PURE, RED, PINK = Ten.WHITE, hex("FFFFFF"), Ten.RED, hex("FF6E7E")
local HOLE, GREY = hex("030304"), hex("B9BAC6")
local RIM, REDS, SOLID = Ten.RIM, Ten.REDS, Ten.SOLID
local THIN = { 0, 1, 1, 0 }
local GLOW, MIST = { 0, 0.6, 0.9, 0.6, 0 }, { 1, 0.6, 0.22, 0 }
local NIGHT = hex("050507")
T.UP, T.TAU = UP, TAU
T.SLATE, T.SLATE2, T.DARK = hex("5E5D61"), hex("757478"), hex("2C2C2F")

-- the way along the ground from a to b
function T.flat(a: Vector3, b: Vector3, spare: Vector3?): Vector3
	local v = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	return if v.Magnitude < 0.1 then spare or Vector3.zAxis else v.Unit
end

function T.round(turn: number): Vector3
	return Vector3.new(cos(turn), 0, sin(turn))
end

-- ───── comic lines ─────
-- White wedges that point from the edge of the picture to its middle, for whoever the moment belongs to. t: seconds since the
-- blow, long: how long they stay. mid: where on the picture they point, -1 to 1. ink: black ones, for a world that has turned white
function T.lines(d: D, c: any, t: number, long: number, power: number?, mid: Vector2?, ink: boolean?)
	if t < 0 or t >= long or c.mine == false or c.calm then
		return
	end
	local camera = Workspace.CurrentCamera
	local eye = d.eye
	local far = 4
	local high = far * math.tan(rad((if camera then camera.FieldOfView else 60) / 2))
	local size = if camera then camera.ViewportSize else Vector2.new(16, 9)
	local wide = high * math.max(0.4, size.X / math.max(1, size.Y))
	local at = mid or Vector2.zero
	local seed = math.floor(t * 24) * 7.3
	local fade = (1 - Ease.at(t, long * 0.4, long)) * (power or 1)
	local n = if d.low then 12 else 26
	local out = math.sqrt(wide * wide + high * high) * 1.15
	for i = 1, n do
		local a = (i + rand(i * 3 + seed) * 0.9) / n * TAU
		local dir = Vector3.new(cos(a), sin(a), 0)
		-- where this line leaves the picture
		local edge = math.min(wide / math.max(0.01, math.abs(dir.X)), high / math.max(0.01, math.abs(dir.Y)))
		local tip = edge * (0.5 + 0.34 * rand(i * 5 + seed)) + (1 - fade) * edge * 0.3
		local p, q = dir * math.min(out, edge * 1.12), dir * tip
		local shift = Vector3.new(at.X * wide, at.Y * high, 0)
		local from = eye * (p + Vector3.new(0, 0, -far))
		local to = eye * (q + shift * 0.8 + Vector3.new(0, 0, -far))
		d:lick(from, from:Lerp(to, 0.33), from:Lerp(to, 0.66), to, high * (0.028 + 0.055 * rand(i * 7 + seed)), 0, if ink then Ten.BLACK else RIM, SOLID, math.min(1, fade * 1.4), if ink then "ink" else "hard")
	end
end

-- ───── light and dark ─────
-- soft light round a place, without an edge
function T.glow(d: D, at: Vector3, r: number, alpha: number)
	local x, y = d.eye.RightVector * r, d.eye.UpVector * r
	d:lick(at - x, at - x * 0.34, at + x * 0.34, at + x, r * 1.3, r * 1.3, RIM, GLOW, alpha, "soft")
	if not d.low then
		d:lick(at - y, at - y * 0.34, at + y * 0.34, at + y, r * 1.3, r * 1.3, RIM, GLOW, alpha * 0.6, "soft")
	end
end

-- The light goes out of the world behind a place, for the one who looks through a scene's camera: black veils across the whole
-- picture, one behind the other, so that no edge is seen where they stand on the ground. behind: how far behind the place.
-- color: another one than black, for those who are black themselves
function T.veil(d: D, c: any, at: Vector3, behind: number, alpha: number, color: Color3?)
	if alpha < 0.02 or c.mine == false then
		return
	end
	local eye: CFrame = d.eye
	local look = eye.LookVector
	local deep = (at - eye.Position):Dot(look)
	for i = 1, if d.low then 1 else 3 do
		local spot = eye.Position + look * (deep + behind * (0.7 + 0.55 * i))
		local each = if d.low then alpha else 1 - (1 - alpha) ^ (1 / 3)
		d:box(CFrame.lookAt(spot, spot - look, eye.UpVector), Vector3.new(560, 340, 0.1), color or NIGHT, each)
	end
end

-- The world turns white for a moment, like the negative of a photograph: a white circle opens behind a place until it fills the
-- picture (x), and the night comes back through it the same way (y). Whoever stands in front of it stays as dark as he is.
-- behind: how far behind the place. floor: the height of the ground, which turns white with it
function T.lens(d: D, c: any, at: Vector3, behind: number, x: number, y: number, floor: number?, alpha: number?)
	if x <= 0 or y >= 1 then
		return
	end
	local a = (alpha or 1) * (if c.calm then 0.4 else 1)
	local eye: CFrame = d.eye
	local way = at - eye.Position
	local deep = math.max(2, way.Magnitude)
	way = way.Unit
	local camera = Workspace.CurrentCamera
	local size = if camera then camera.ViewportSize else Vector2.new(16, 9)
	-- how far it is from the middle of the picture to a corner of it, one stud away
	local wide = math.tan(rad((if camera then camera.FieldOfView else 60) / 2)) * math.sqrt(1 + (size.X / math.max(1, size.Y)) ^ 2) * 1.25
	local function round(far: number): CFrame
		local spot = eye.Position + way * far
		return CFrame.lookAt(spot, eye.Position) * CFrame.Angles(rad(90), 0, 0)
	end
	if c.mine ~= false then
		local far = deep + behind
		local out, hole = wide * far * x, wide * far * y
		d:ring(round(far), out, out - hole, WHITE, a)
	end
	if floor then
		local r = 70 * x
		d:ring(Vector3.new(at.X, floor, at.Z), r, r * (1 - y), WHITE, 0.72 * a)
	end
	-- the edge of the glass, in front of everything
	for _, k in { x, y } do
		if k > 0 and k < 1 then
			local near = if c.mine == false then deep else 4
			d:ring(round(near), (if c.mine == false then 20 else wide * near) * k, near * 0.012, PURE, 1)
		end
	end
end

-- The ground of a scene, dark and smooth, for the one who looks through its camera
function T.floor(d: D, c: any, at: Vector3, r: number, color: Color3, alpha: number)
	if alpha > 0.02 and c.mine ~= false then
		d:disc(at, r, color, alpha)
	end
end

-- 0 for something that hides a place from who looks at it, 1 for something that does not. r: how large the place is
function T.open(d: D, p: Vector3, at: Vector3, r: number): number
	local eye = d.eye.Position
	local way = at - eye
	local long = way.Magnitude
	way = way.Unit
	local along = (p - eye):Dot(way)
	if along > long then
		return 1
	end
	local off = (p - eye - way * along).Magnitude
	return math.clamp((off - r * math.max(0, along) / long) / 2, 0, 1)
end

-- ───── the hole ─────
-- A ball of nothing with a white rim, a veil round it and a red ring that circles it. r: how large. turn: how far the ring has come
export type Orb = { alpha: number?, halo: number?, ring: number?, turn: number?, lean: number?, glow: number?, arc: number?, rim: number?, twin: boolean?, plain: boolean? } -- plain: its ring is white, for those who have no red
function T.orb(d: D, c: any, at: Vector3, r: number, o: Orb)
	local alpha = o.alpha or 1
	if r < 0.05 or alpha < 0.02 then
		return
	end
	local face = S.facing(d, c, at)
	-- the edge of a ball lies a little further out the closer somebody stands
	local gap = math.max(r * 1.2, (d.eye.Position - at).Magnitude)
	local edge = r * gap / math.sqrt(gap * gap - r * r)
	d:ball(at, Vector3.new(r, r, r) * 2, HOLE, alpha, "neon")
	local lid = face * CFrame.new(0, r * 0.05, 0)
	local rim = o.rim or 1
	d:ring(lid, edge * 1.1, edge * 0.115 * rim, PURE, alpha)
	d:ring(lid * CFrame.new(0, -0.01, 0), edge * 1.16, edge * 0.1 * rim, WHITE, 0.4 * alpha)
	if not d.low then
		-- the light that bends round it reaches a little way in
		local front = face * CFrame.new(0, r * 1.0, 0)
		local k = (gap - r) / gap
		local n = if r > 5 then 11 else 8
		for i = 1, n do
			d:ring(front * CFrame.new(0, 0.01 * i, 0), edge * k * 1.02, edge * k * (0.05 + 0.6 * (i / n) ^ 1.35), GREY, 1.05 / n * (1.1 - i / n) * alpha)
		end
	end
	if o.twin then
		-- a great one bends the light twice, and the last of it is red
		local back = face * CFrame.new(0, -r * 0.1, 0)
		d:ring(back, edge * 1.29, edge * 0.075 * rim, PURE, alpha)
		d:ring(back * CFrame.new(0, -0.02, 0), edge * 1.29, edge * 0.24, WHITE, 0.22 * alpha)
		d:ring(back, edge * 1.4, edge * 0.028, RED, 0.95 * alpha)
	end
	local halo = o.halo or 1.5
	if halo > 1.05 then
		T.glow(d, face.Position - (d.eye.Position - at).Unit * r * 0.6, edge * (halo + 2), 0.8 * alpha)
		if not o.twin then
			d:disc(face * CFrame.new(0, -r * 0.4, 0), edge * halo, WHITE, 0.16 * alpha)
			d:ring(face * CFrame.new(0, -r * 0.38, 0), edge * halo, edge * 0.03, WHITE, 0.7 * alpha)
		end
	end
	local ring = o.ring or 1.7
	if ring > 0 then
		local own = face * CFrame.Angles(0, o.lean or 0.6, 0) * CFrame.Angles(rad(38), 0, 0) * CFrame.Angles(0, o.turn or 0, 0)
		d:ring(own, r * ring, r * 0.075, if o.plain then PURE else RED, alpha, o.arc or 285)
		d:ring(own * CFrame.new(0, -0.01, 0), r * ring * 1.02, r * 0.14, if o.plain then WHITE else PINK, 0.3 * alpha, o.arc or 285)
	end
	d:light(at, WHITE, r * 6, (o.glow or 0.8) * alpha)
end

-- White dashes that are drawn into a place on bent ways, from all sides. pull: 0 nothing, 1 as many as there are
function T.pull(d: D, at: Vector3, t: number, o: { n: number, near: number, far: number, w: number, speed: number?, seed: number?, alpha: number?, red: number?, bend: number? })
	local x, y = d.eye.RightVector, d.eye.UpVector
	local seed, speed = o.seed or 1, o.speed or 1.6
	for i = 1, if d.low then math.ceil(o.n / 2) else o.n do
		local own = t * speed * (0.75 + 0.5 * rand(i * 3 + seed)) + rand(i * 7 + seed)
		local k, p = math.floor(own), own % 1
		local a = (i + rand(k * 5 + i + seed) * 0.8) / o.n * TAU
		local go = p * p
		local function on(q: number): Vector3
			local r = o.far + (o.near - o.far) * math.clamp(q, 0, 1)
			local turn = a + (o.bend or 0.5) * math.clamp(q, 0, 1) ^ 2
			return at + (x * cos(turn) + y * sin(turn)) * r
		end
		local long = 0.12 + 0.3 * p
		local a0, b0 = on(go - long * 0.4), on(go + long * 0.3)
		local red = o.red ~= nil and rand(i * 11 + seed) < o.red
		d:lick(a0, a0:Lerp(b0, 0.33), a0:Lerp(b0, 0.66), b0, o.w * 0.3, o.w * (1 - 0.6 * p), if red then REDS else RIM, THIN, (o.alpha or 1) * Ease.bump(math.min(1, p * 1.02)), "hard")
	end
end

-- ───── white light ─────
-- the star of a great blow: long points up and to the sides, short ones between, gone in a fifth of a second. x from 0 to 1
function T.star(d: D, at: Vector3, r: number, x: number, seed: number, low: number?)
	if x < 0 or x >= 1 then
		return
	end
	local right, up = d.eye.RightVector, d.eye.UpVector
	local out = Ease.outQuint(math.min(1, x * 2.6))
	local n = if d.low then 7 else 13
	for i = 1, n do
		local a = (i + rand(i * 3 + seed) * 0.6) / n * TAU
		local y = sin(a)
		if y < -0.25 then -- the ground is in the way
			y, a = y * (low or 0.35), a
		end
		local dir = (right * cos(a) + up * y).Unit
		local long = r * (0.45 + 0.75 * rand(i * 7 + seed)) * out * (if math.abs(cos(a)) < 0.24 then 1.35 else 1)
		local tip = at + dir * long
		d:lick(at, at:Lerp(tip, 0.33), at:Lerp(tip, 0.66), tip, r * 0.34 * (1 - x) * (0.6 + 0.6 * rand(i * 5 + seed)), 0, RIM, SOLID, 1 - x * x * x, "hard")
	end
	d:ball(at, Vector3.new(1.0, 0.8, 1.0) * r * (0.5 + 0.35 * x), PURE, (1 - x) * 0.9)
	d:light(at, PURE, r * 4, 2.6 * (1 - x))
end

-- a ring that runs over the ground: thin and white with a veil behind it, or red without one
function T.shock(d: D, at: Vector3, x: number, r0: number, r1: number, w: number, color: Color3?, alpha: number?)
	if x <= 0 or x >= 1 then
		return
	end
	local a = (alpha or 1) * (1 - x * x)
	local r = r0 + (r1 - r0) * Ease.outCubic(x)
	local paint = color or WHITE
	d:ring(at + UP * 0.02, r, math.max(0.08, w * (1 - 0.7 * x)), paint, a)
	if not color then
		d:ring(at, r, math.max(0.2, w * 5 * (1 - x * 0.6)), paint, a * 0.22)
	end
end

-- the floor lit up white under a blow, and a glow that stands on it
function T.flood(d: D, at: Vector3, r: number, alpha: number)
	local right = d.eye.RightVector * r * 1.15
	local a, b = at - right + UP * r * 0.1, at + right + UP * r * 0.1
	d:lick(a, a:Lerp(b, 0.33), a:Lerp(b, 0.66), b, r * 0.7, r * 0.7, RIM, THIN, 0.85 * alpha, "soft")
	d:disc(at + UP * 0.03, r, WHITE, 0.34 * alpha)
	d:disc(at + UP * 0.05, r * 0.72, WHITE, 0.4 * alpha)
	d:disc(at + UP * 0.07, r * 0.42, PURE, 0.6 * alpha)
end

-- ───── black fire ─────
-- One big drop of black fire with a white edge: a bulb with a broad foot, a waist, and a tip that leans over. Always turned to who looks
function T.tear(d: D, foot: Vector3, high: number, wide: number, lean: number, alpha: number)
	if high < 0.15 or alpha < 0.02 then
		return
	end
	local right = d.eye.RightVector
	right = Vector3.new(right.X, 0, right.Z)
	right = (if right.Magnitude < 0.05 then Vector3.xAxis else right.Unit) * lean * high
	local rim = math.clamp(wide * 0.06, 0.05, 0.24)
	local eye = d.eye.Position
	local near = (foot + UP * high * 0.4 - eye).Unit * 0.08
	local p0, p1, p2, p3, p4 = foot, foot + UP * high * 0.06, foot + UP * high * 0.19 - right * 0.02, foot + UP * high * 0.44 - right * 0.07, foot + UP * high + right * 0.13
	local w0, w1, w2, w3 = wide * 0.4, wide * 0.8, wide, wide * 0.74
	local b1, b2 = p3 + UP * high * 0.2 - right * 0.03, p3 + UP * high * 0.38 + right * 0.03
	-- the white edge is a little larger and lies well behind it, on the same spot of the picture: otherwise it is drawn over the pieces above it
	local r2, far = rim * 2, 1.04
	local lap = UP * high * 0.03
	local function edge(a: Vector3, c1: Vector3, c2: Vector3, b: Vector3, wa: number, wb: number)
		d:lick(eye + (a - eye) * far, eye + (c1 - eye) * far, eye + (c2 - eye) * far, eye + (b - eye) * far, wa * far, wb * far, RIM, SOLID, alpha, "hard")
	end
	edge(p0 - UP * rim, p0:Lerp(p1, 0.33), p0:Lerp(p1, 0.66), p1, w0 + r2, w1 + r2)
	edge(p1, p1:Lerp(p2, 0.33), p1:Lerp(p2, 0.66), p2, w1 + r2, w2 + r2)
	edge(p2, p2:Lerp(p3, 0.33), p2:Lerp(p3, 0.66), p3, w2 + r2, w3 + r2)
	edge(p3, b1, b2, p4 + UP * rim * 2.4 + right * 0.02, w3 + r2, rim * 0.6)
	-- the black pieces overlap, so that no line shows where they meet
	d:lick(p0, p0:Lerp(p1, 0.33), p0:Lerp(p1, 0.66), p1 + lap, w0, w1 + (w2 - w1) * 0.2, Ten.BLACK, SOLID, alpha, "ink")
	d:lick(p1 - near, p1:Lerp(p2, 0.33) - near, p1:Lerp(p2, 0.66) - near, p2 - near, w1, w2, Ten.BLACK, SOLID, alpha, "ink")
	d:lick(p2 - lap - near * 2, p2:Lerp(p3, 0.33) - near * 2, p2:Lerp(p3, 0.66) - near * 2, p3 - near * 2, w2 * 0.96, w3, Ten.BLACK, SOLID, alpha, "ink")
	d:lick(p3 - lap - near * 3, b1 - near * 3, b2 - near * 3, p4 - near * 3, w3, 0, Ten.BLACK, SOLID, alpha, "ink")
end

-- a fence of it round a place. x: how high it stands, 0 to 1
function T.fence(d: D, at: Vector3, r: number, n: number, high: number, wide: number, x: number, t: number, seed: number, alpha: number?)
	if x <= 0.02 then
		return
	end
	local count = if d.low then math.ceil(n * 0.6) else n
	for i = 1, count do
		local a = (i + rand(i * 3 + seed) * 0.5) / count * TAU
		local own = 0.62 + 0.38 * rand(i * 7 + seed)
		local beat = 1 + 0.07 * sin(t * 11 + i * 2.3)
		local foot = at + T.round(a) * r * (0.86 + 0.24 * rand(i * 5 + seed)) + UP * high * 0.02
		T.tear(d, foot, high * own * x * beat, wide * own * (0.45 + 0.55 * x), (if i % 2 == 0 then 1 else -1) * (0.8 + 0.5 * sin(t * 6 + i)), alpha or 1)
	end
end

-- ───── the ground ─────
-- Slabs of the floor stand up in rings round a place, their feet to the middle. rise 0 to 1. r: the inner ring
export type Rim = { r: number, size: number, rows: number, seed: number, lean: number?, light: Color3?, dark: Color3? }
function T.crater(d: D, at: Vector3, rise: number, o: Rim)
	if rise <= 0.02 then
		return
	end
	local a1, b1 = o.dark or T.SLATE, o.light or T.SLATE2
	for row = 1, if d.low then 1 else o.rows do
		local r = o.r + o.size * 1.05 * (row - 1)
		local n = math.floor(TAU * r / (o.size * 1.12))
		for i = 1, n do
			local s = i * 3.7 + row * 17 + o.seed
			local a, b, e = rand(s), rand(s + 0.4), rand(s + 0.8)
			local own = math.clamp(rise * 1.4 - 0.2 * e - 0.1 * (row - 1), 0, 1.15)
			if own > 0.02 then
				local dir = T.round((i + (row % 2) * 0.5 + a * 0.35) / n * TAU)
				local foot = at + dir * r * (0.97 + 0.08 * b)
				local w = o.size * (0.85 + 0.45 * a)
				local tilt = (o.lean or 34) * (1.15 - 0.5 * (row - 1) / math.max(1, o.rows)) * (0.7 + 0.6 * b) * own
				-- the edge that points to the middle goes down, the outer one comes up
				local cf = CFrame.lookAt(foot, foot + dir) * CFrame.new(0, o.size * (0.2 * own - 0.4 * (1 - own)), 0) * CFrame.Angles(rad(tilt), (e - 0.5) * 0.7, (b - 0.5) * 0.36)
				local thick = o.size * (0.26 + 0.14 * e)
				d:box(cf, Vector3.new(w, thick, o.size * (1.0 + 0.3 * e)), if (i + row) % 2 == 0 then a1 else b1, 1, "slate")
				d:box(cf * CFrame.new(w * 0.16, thick * 0.1, -o.size * 0.1) * CFrame.Angles(0, 0.72, 0), Vector3.new(w * 0.72, thick * 1.02, o.size * 0.76), if (i + row) % 2 == 0 then b1 else a1, 1, "slate")
			end
		end
	end
end

-- what lies in the middle of it: flat broken tiles that sank, red light in every gap
function T.embers(d: D, at: Vector3, r: number, open: number, alpha: number, seed: number)
	if open <= 0.02 or alpha <= 0.02 then
		return
	end
	local n = if d.low then 7 else 15
	for i = 1, n do
		local a, b = rand(i * 3 + seed), rand(i * 7 + seed)
		local far = r * math.sqrt((i - 0.5) / n) * 0.95
		local p = at + T.round(i * 2.39996 + seed) * far
		local w = r * (0.24 + 0.2 * a)
		d:box(CFrame.new(p + UP * (0.05 + 0.12 * b)) * CFrame.Angles((a - 0.5) * 0.3, i + a, (b - 0.5) * 0.3), Vector3.new(w, 0.22, w * (0.5 + 0.4 * b)), if i % 3 == 0 then T.SLATE2 else T.DARK, 1, "slate")
	end
	Ten.roots(d, at + UP * 0.16, r * 1.25, if d.low then 5 else 11, open, r * 0.035, alpha, seed + 3)
end

-- broken stones that rise from the ground inside a circle and hang there. up: 0 to 1, fall: seconds since they were let go
function T.lift(d: D, at: Vector3, r: number, t: number, o: { n: number, size: number, high: number, up: number, seed: number, to: Vector3?, near: number?, clear: Vector3?, wide: number? })
	for i = 1, if d.low then math.ceil(o.n / 2) else o.n do
		local a, b, e = rand(i * 3 + o.seed), rand(i * 7 + o.seed), rand(i * 13 + o.seed)
		local x = Ease.smooth(math.clamp(o.up * 1.7 - 0.7 * e, 0, 1))
		if x > 0.01 then
			local foot = at + T.round(i * 2.39996 + o.seed) * r * math.sqrt(a)
			local p = foot + UP * (o.high * (0.25 + 0.75 * b) * x + 0.3 * sin(t * 2 + i))
			if o.to then
				p = p:Lerp(o.to, (o.near or 0.3) * x * x * (0.5 + 0.5 * e))
			end
			local size = o.size * (0.35 + 0.8 * e) * math.min(1, x * 6)
			if o.clear then
				size *= T.open(d, p, o.clear, o.wide or 3)
				if size < 0.05 then
					continue
				end
			end
			Ten.stone(d, CFrame.new(p) * CFrame.Angles(t * (0.6 + a) + i, t * (0.9 - 1.2 * b), i), size, if i % 4 == 0 then RED else nil)
		end
	end
end

-- rubble that is thrown out and comes down again
function T.rubble(d: D, at: Vector3, h: number, o: { n: number, size: number, speed: number, up: number, seed: number, life: number, fall: number?, floor: number? })
	if h < 0 or h > o.life then
		return
	end
	local fall = o.fall or 46
	for i = 1, if d.low then math.ceil(o.n * 0.45) else o.n do
		local a, b, e = rand(i * 3 + o.seed), rand(i * 7 + o.seed), rand(i * 13 + o.seed)
		local dir = T.round((i + a) / o.n * TAU)
		local v = o.speed * (0.4 + 0.8 * b)
		local up = o.up * (0.45 + 0.75 * e)
		local p = at + dir * v * h * (1 - 0.22 * h / o.life) + UP * (up * h - fall * h * h / 2)
		local floor = (o.floor or at.Y) + o.size * 0.3
		if p.Y < floor then
			p = Vector3.new(p.X, floor, p.Z)
		end
		local size = o.size * (0.3 + 0.85 * a) * (1 - Ease.at(h, o.life * 0.7, o.life) ^ 2)
		if size > 0.04 then
			local spin = if p.Y > floor then h else (up + math.sqrt(up * up + 2 * fall * (at.Y - floor + 0.01))) / fall
			Ten.stone(d, CFrame.new(p) * CFrame.Angles(spin * 7 * a + i, spin * 6 * b, i), size, if i % 5 == 0 then RED else nil)
		end
	end
end

-- ───── strokes and light ─────
-- A stroke on a circle that faces whoever looks, thin at both ends, red along its outside. a0, a1: where its tail and its head are, in
-- degrees from the top of the picture, positive to the right. face: a frame from S.facing
function T.crescent(d: D, face: CFrame, r: number, a0: number, a1: number, w: number, alpha: number)
	if math.abs(a1 - a0) < 4 or alpha < 0.02 then
		return
	end
	local n = if d.low then 3 else 5
	local function on(a: number, far: number, lift: number): Vector3
		local q = rad(a)
		return (face * CFrame.new(sin(q) * far, lift, -cos(q) * far)).Position
	end
	local function along(a: number): Vector3
		local q = rad(a)
		return (face:VectorToWorldSpace(Vector3.new(cos(q), 0, sin(q))))
	end
	local function wide(q: number): number
		return sin(math.pi * q ^ 1.35) ^ 0.7
	end
	for i = 1, n do
		local q0, q1 = (i - 1) / n, i / n
		local b0, b1 = a0 + (a1 - a0) * q0, a0 + (a1 - a0) * q1
		local pull = 4 / 3 * math.tan(rad(b1 - b0) / 4)
		local w0, w1 = w * wide(q0), w * wide(q1)
		-- red behind it, further out
		local far = r + w * 0.2
		local p, q = on(b0, far, -0.12), on(b1, far, -0.12)
		d:lick(p, p + along(b0) * pull * far, q - along(b1) * pull * far, q, w0 * 1.12, w1 * 1.12, REDS, SOLID, alpha, "hard")
		local e, f = on(b0, r, 0), on(b1, r, 0)
		d:lick(e, e + along(b0) * pull * r, f - along(b1) * pull * r, f, w0, w1, RIM, SOLID, alpha, "hard")
	end
end

-- a ring on the ground with teeth, like a crack that ran round in a circle
function T.jag(d: D, at: Vector3, r: number, teeth: number, w: number, color: Color3, alpha: number, seed: number)
	if r < 0.2 or alpha < 0.02 then
		return
	end
	local n = if d.low then math.ceil(teeth * 0.6) else teeth
	local last: Vector3? = nil
	for i = 0, n * 2 do
		local k = i % (n * 2)
		local far = r * (if k % 2 == 0 then 1 else 1.03 + 0.09 * rand(k + seed))
		local p = at + T.round((k + (rand(k * 3 + seed) - 0.5) * 0.6) / (n * 2) * TAU) * far
		if last then
			d:beam(last, p, w, color, alpha, "neon")
		end
		last = p
	end
end

-- Weight that presses down on a round place: rings of light one above the other that come down, a thin veil, white and red streaks
-- that fall. h: seconds since it began, long: how long it goes on
function T.press(d: D, at: Vector3, r: number, high: number, h: number, long: number, seed: number)
	if h < 0 or h >= long then
		return
	end
	local on = math.min(1, h / 0.06) * (1 - Ease.at(h, long * 0.55, long))
	local n = if d.low then 3 else 5
	for i = 1, n do
		local x = (i / n - h * 1.5) % 1
		local y = high * x * x + 0.3
		d:ring(CFrame.new(at + UP * y), r * (1 + 0.02 * i), 0.34 - 0.16 * x, WHITE, on * (1 - 0.72 * x))
	end
	if not d.low then
		d:wall(at, r, high * 0.7, WHITE, 0.035 * on)
	end
	for i = 1, if d.low then 12 else 30 do
		local own = h * (2.6 + 1.6 * rand(i * 5 + seed)) + rand(i * 3 + seed)
		local k, x = math.floor(own), own % 1
		local p = at + T.round(rand(i * 7 + k * 3 + seed) * TAU) * r * 0.98 * math.sqrt(rand(i * 11 + k + seed))
		local long2 = high * (0.16 + 0.2 * rand(i * 13 + seed))
		local y = high * 1.15 * (1 - x)
		local a, b = p + UP * (y + long2), p + UP * math.max(0.1, y)
		d:lick(a, a:Lerp(b, 0.33), a:Lerp(b, 0.66), b, 0.04, r * 0.034 * (0.6 + 0.8 * rand(i + seed)), if i % 5 == 0 then REDS else RIM, SOLID, on * math.min(1, x * 5), "hard")
	end
end

-- thin streaks that leave the ground and go straight up, where nothing weighs anything any more
function T.drift(d: D, at: Vector3, r: number, t: number, o: { n: number, high: number, w: number, seed: number, alpha: number, speed: number? })
	for i = 1, if d.low then math.ceil(o.n / 2) else o.n do
		local own = t * (o.speed or 0.8) * (0.7 + 0.6 * rand(i * 5 + o.seed)) + rand(i * 3 + o.seed)
		local k, x = math.floor(own), own % 1
		local p = at + T.round(rand(i * 7 + k * 3 + o.seed) * TAU) * r * math.sqrt(rand(i * 11 + k + o.seed)) + UP * o.high * x
		local q = p + UP * o.high * 0.24 * (0.5 + 0.8 * rand(i * 13 + o.seed))
		d:lick(p, p:Lerp(q, 0.33), p:Lerp(q, 0.66), q, o.w, 0.02, RIM, SOLID, o.alpha * Ease.bump(x), "hard")
	end
end

-- a small star with four points that faces whoever looks
function T.spark(d: D, at: Vector3, r: number, color: { Color3 }, alpha: number, turn: number?)
	local x, y = d.eye.RightVector, d.eye.UpVector
	for i = 0, 3 do
		local a = i * math.pi / 2 + (turn or 0)
		local tip = at + (x * cos(a) + y * sin(a)) * r
		d:lick(at, at:Lerp(tip, 0.33), at:Lerp(tip, 0.66), tip, r * 0.3, 0, color, SOLID, alpha, "hard")
	end
end

-- ───── great scenes ─────
-- a stroke of light along any way through the air. way(0 to 1) says where it runs, q0 and q1 which piece of it is seen
function T.along(d: D, way: (number) -> Vector3, q0: number, q1: number, w0: number, w1: number, colors: { Color3 }, fade: { number }, alpha: number, look: string?)
	local step = (q1 - q0) * 0.06
	local a, b = way(q0), way(q1)
	local bend1, bend2 = a + (way(q0 + step) - a) / 0.18, b + (way(q1 - step) - b) / 0.18
	d:lick(a, bend1, bend2, b, w0, w1, colors, fade, alpha, look or "hard")
end

-- Everything that falls into a hole goes round it first: a flat disc of white and red strokes, faster the closer they are.
-- frame: the middle of the hole, the disc lies in its xz plane. r: the hole
function T.disc(d: D, frame: CFrame, r: number, t: number, o: { n: number, seed: number, alpha: number, far: number?, red: number?, w: number? })
	for i = 1, if d.low then math.ceil(o.n * 0.4) else o.n do
		local a, b, e = rand(i * 3 + o.seed), rand(i * 7 + o.seed), rand(i * 13 + o.seed)
		local k = 1.42 + ((o.far or 3.1) - 1.42) * a
		local turn = i * 2.39996 + t * 9 / k ^ 1.5
		local arc = rad(18 + 40 * b)
		local lift = (e - 0.5) * 0.12 * r
		T.along(d, function(q: number): Vector3
			local at = turn + arc * q
			return (frame * CFrame.new(cos(at) * r * k, lift, sin(at) * r * k)).Position
		end, 0, 1, 0.02, r * (o.w or 0.055) * (0.5 + e), if b < (o.red or 0.3) then REDS else RIM, THIN, o.alpha * (0.55 + 0.45 * e))
	end
end

-- long threads of light that come in from far away on a spiral
function T.spiral(d: D, at: Vector3, r: number, t: number, o: { n: number, far: number, seed: number, alpha: number, w: number, speed: number? })
	for i = 1, if d.low then math.ceil(o.n * 0.4) else o.n do
		local own = t * (o.speed or 0.55) * (0.7 + 0.6 * rand(i * 5 + o.seed)) + rand(i * 3 + o.seed)
		local k, x = math.floor(own), own % 1
		local turn = rand(i * 7 + k * 3 + o.seed) * TAU
		local plane = CFrame.new(at) * CFrame.Angles((rand(i + k * 5 + o.seed) - 0.5) * 1.5, 0, (rand(i * 11 + k + o.seed) - 0.5) * 1.5)
		T.along(d, function(q: number): Vector3
			local far = o.far + (r * 1.2 - o.far) * math.clamp(q, 0, 1) ^ 0.8
			local a = turn + 3.4 * q * q
			return (plane * CFrame.new(cos(a) * far, 0, sin(a) * far)).Position
		end, x * 0.86, math.min(1, x * 0.86 + 0.16), 0.03, o.w, RIM, THIN, o.alpha * Ease.bump(x))
	end
end

-- a broken piece of the floor. Nothing comes so close that it covers the whole picture
function T.slab(d: D, cf: CFrame, size: number, a: number)
	size *= math.clamp(((cf.Position - d.eye.Position).Magnitude - 4 - size) / 7, 0, 1)
	if size < 0.12 then
		return
	end
	local one, two = if a > 0.5 then T.SLATE else T.SLATE2, if a > 0.5 then T.SLATE2 else T.SLATE
	d:box(cf, Vector3.new(size, size * 0.24, size * 0.72), one, 1, "concrete")
	d:box(cf * CFrame.new(size * 0.06, size * 0.012, 0) * CFrame.Angles(0, 0.9, 0), Vector3.new(size * 0.82, size * 0.24, size * 0.66), two, 1, "concrete")
end

-- The floor is torn up and falls into a hole over it. up: when it breaks, gone: when the last piece is in the hole, both on the same clock as t
function T.torn(d: D, at: Vector3, r: number, hole: Vector3, hr: number, t: number, o: { n: number, size: number, up: number, gone: number, seed: number })
	for i = 1, if d.low then math.ceil(o.n * 0.4) else o.n do
		local a, b, e = rand(i * 3 + o.seed), rand(i * 7 + o.seed), rand(i * 13 + o.seed)
		local far = r * (0.24 + 0.76 * math.sqrt(a))
		local loose = o.up + 1.0 * a + 0.4 * b -- the closest go first
		local last = o.gone - 1.2 * (1 - a) * (0.4 + 0.6 * b)
		local x = Ease.at(t, loose, last)
		if x > 0 and x < 1 then
			local fall = x ^ (2.2 + e)
			local turn = i * 2.39996 + o.seed + 1.9 * fall + 0.25 * x
			local out = T.round(turn) * (far + (hr * 0.4 - far) * fall)
			local y = (0.5 + (3 + 8 * b) * Ease.smooth(math.min(1, x * 1.6))) * (1 - fall) + (hole.Y - at.Y) * fall
			local size = o.size * (0.4 + 0.9 * e) * math.min(1, x * 14) * (1 - 0.75 * Ease.at(fall, 0.86, 1))
			local cf = CFrame.new(at + out + UP * y) * CFrame.Angles(t * (0.3 + 0.7 * a) * x + (a - 0.5), t * 0.5 * b + i, (b - 0.5) + x * 2 * e)
			T.slab(d, cf, size, b)
		end
	end
end

-- pieces of the floor that lie about afterwards. rise: 0 to 1
function T.field(d: D, at: Vector3, near: number, far: number, rise: number, o: { n: number, size: number, seed: number })
	if rise <= 0.02 then
		return
	end
	for i = 1, if d.low then math.ceil(o.n * 0.4) else o.n do
		local a, b, e = rand(i * 3 + o.seed), rand(i * 7 + o.seed), rand(i * 13 + o.seed)
		local own = math.clamp(rise * 1.3 - 0.3 * e, 0, 1)
		if own > 0.02 then
			local size = o.size * (0.45 + 0.85 * a)
			local p = at + T.round(i * 2.39996 + o.seed) * (near + (far - near) * math.sqrt((i - 0.5) / o.n)) + UP * size * (0.16 * own - 0.4 * (1 - own))
			T.slab(d, CFrame.new(p) * CFrame.Angles((a - 0.5) * 0.9, i + b, (e - 0.5) * 0.9), size, b)
		end
	end
end

-- pieces of the floor that fly out of a place and fall
function T.hurl(d: D, at: Vector3, h: number, o: { n: number, size: number, speed: number, up: number, seed: number, life: number, fall: number, floor: number })
	if h <= 0 or h >= o.life then
		return
	end
	for i = 1, if d.low then math.ceil(o.n * 0.4) else o.n do
		local a, b, e = rand(i * 3 + o.seed), rand(i * 7 + o.seed), rand(i * 13 + o.seed)
		local p = at + T.round((i + a) / o.n * TAU) * o.speed * (0.35 + 0.8 * b) * h + UP * (o.up * (0.3 + 0.9 * e) * h - o.fall * h * h / 2)
		local size = o.size * (0.4 + 0.8 * a)
		if p.Y > o.floor - size * 0.5 then
			T.slab(d, CFrame.new(p) * CFrame.Angles(h * 3 * a + i, h * 2.4 * b, h * 2 * e), size * math.min(1, h * 9), b)
		end
	end
end

-- A wave of light that runs out over the ground: fog that stands up behind a bright line, and the line is not quite round
function T.crown(d: D, at: Vector3, r: number, high: number, alpha: number, seed: number, t: number)
	if alpha < 0.02 or high < 0.05 then
		return
	end
	local function edge(a: number): number
		return r * (1 + 0.035 * sin(3 * a + seed) + 0.03 * sin(8 * a + seed * 2 + t))
	end
	local n = if d.low then 9 else 22
	local wide = TAU * r / n * 2.1
	for i = 1, n do
		local a = i / n * TAU
		local out = T.round(a)
		local tall = high * (0.75 + 0.25 * sin(i * 1.9 + seed + t * 4) + 0.35 * rand(i + seed))
		local foot = at + out * edge(a) - UP * 0.3
		d:lick(foot, foot + UP * tall * 0.35 + out * tall * 0.06, foot + UP * tall * 0.7 + out * tall * 0.16, foot + UP * tall + out * tall * 0.3, wide, wide * 0.9, RIM, MIST, alpha * 0.85, "soft")
	end
	local m = if d.low then 8 else 16
	local w = 0.25 + r * 0.022
	for i = 1, m do
		local function way(q: number): Vector3
			local a = (i - 1 + q) / m * TAU
			return at + T.round(a) * edge(a) + UP * w * 0.4
		end
		T.along(d, way, -0.02, 1.02, w, w, RIM, SOLID, alpha, "hard")
	end
	d:ring(at + UP * 0.04, r, r * 0.3, WHITE, alpha * 0.26)
end

-- White chips of something flat that burst out of a place and stay in the air: they fly fast, slow down and sink. h: seconds since
-- then. flat: they begin in the disc of this frame (its y looks out of it), r wide, otherwise at one point
export type Chips = { n: number, size: number, speed: number, seed: number, life: number, flat: CFrame?, r: number?, sink: number?, up: number?, color: Color3?, thin: number? }
function T.chips(d: D, at: Vector3, h: number, o: Chips)
	if h < 0 or h >= o.life then
		return
	end
	local go = 1 - math.exp(-5 * h)
	for i = 1, if d.low then math.ceil(o.n * 0.4) else o.n do
		local a, b, e = rand(i * 3 + o.seed), rand(i * 7 + o.seed), rand(i * 13 + o.seed)
		local turn = (i + a) / o.n * TAU
		local from, dir = at, (T.round(turn) * (0.5 + 0.8 * b) + UP * ((o.up or 0.5) * (1.6 * e - 0.4))).Unit
		if o.flat then
			local out = o.flat:VectorToWorldSpace(T.round(turn))
			from = at + out * (o.r or 1) * math.sqrt(b)
			dir = (out + o.flat.UpVector * (e - 0.5) * 1.6).Unit
		end
		local p = from + dir * o.speed * (0.35 + 0.75 * e) * go * 0.4 - UP * (o.sink or 2) * h * h
		local size = o.size * (0.4 + 0.9 * a) * (1 - Ease.at(h, o.life * 0.6, o.life) ^ 2)
		if size > 0.03 then
			local spin = go * 5 + h
			d:box(CFrame.new(p) * CFrame.Angles(spin * a + i, spin * b + i * 2, spin * e), Vector3.new(size, size * (0.6 + 0.7 * b), size * (o.thin or 0.1)), o.color or PURE, 1, "neon")
		end
	end
end

-- ───── the scene of an ultimate ─────
-- where a devil stands in it: among the enemies, on the side of its player, and never on top of him. It looks at them
function T.base(c: any): CFrame
	local f = Steps.stage(c)
	if not c.back then
		local far = Vector3.new(c.root.Position.X - c.to.X, 0, c.root.Position.Z - c.to.Z).Magnitude
		c.back = if far < 17 then math.clamp(far + 6.5, 13, 22) else math.min(far - 7, 16)
	end
	return f * CFrame.new(0, 0, c.back)
end

-- Its camera, seen from the feet of the devil: x to its right (the left of the picture), y up, z in front of it. u: one of its own
-- measures in studs. Returns a place, and a view: where the eye is, where it looks, how wide, how tilted in degrees
function T.film(c: any, f: CFrame, u: number): ((number, number, number) -> Vector3, (Vector3, Vector3, number, number?) -> (Vector3, Vector3, number, number))
	return function(x: number, y: number, z: number): Vector3
		return (f * CFrame.new(x * u, y * u, -z * u)).Position
	end, function(eye: Vector3, look: Vector3, fov: number, roll: number?): (Vector3, Vector3, number, number)
		return T.within(c, eye), look, fov, rad(roll or 0)
	end
end

-- the circle that is fought in: its middle, and nobody's camera leaves it
function T.within(c: any, eye: Vector3, edge: number?): Vector3
	local mid: Vector3? = c.centre
	if not mid then
		return eye
	end
	local flat = Vector3.new(eye.X - mid.X, 0, eye.Z - mid.Z)
	local far = (c.arena or 48) - (edge or 2)
	if flat.Magnitude <= far then
		return eye
	end
	flat = flat.Unit * far
	return Vector3.new(mid.X + flat.X, eye.Y, mid.Z + flat.Z)
end

-- For the one whose scene it is, nobody stands between the camera and the one it looks at. at: where an enemy stands; eye: the camera;
-- whom: the feet of the devil; u: one of its own measures in studs. Whoever is in the way stands a little aside, by `clear` (0 to 1)
function T.aside(c: any, at: CFrame, eye: Vector3, whom: Vector3, u: number, clear: number?): CFrame
	local way = Vector3.new(whom.X - eye.X, 0, whom.Z - eye.Z)
	local long = way.Magnitude
	if c.mine == false or long < 1 then
		return at
	end
	way = way.Unit
	local off = Vector3.new(at.X - eye.X, 0, at.Z - eye.Z)
	local along = off:Dot(way)
	if along > long - 1 or along < -6 then
		return at
	end
	local right = Vector3.new(-way.Z, 0, way.X)
	local wide = off:Dot(right)
	local want = 3.4 + 2.1 * u * math.max(0, along) / long
	local most = want * 1.8
	if math.abs(wide) >= most then
		return at
	end
	return at + right * ((if wide < 0 then -1 else 1) * (want + math.abs(wide) * (most - want) / most) - wide) * (clear or 1)
end

-- ───── things that hold an enemy ─────
-- Time stands still for this enemy: what you see of it stays where it was, in the middle of its step, even if the blow that holds it
-- has already killed it. Call it for as long as that lasts, and T.wait for those that the fight has let go of
function T.stop(c: any, at: CFrame, foe: any): CFrame
	local list = c.stopped
	if not list then
		list = {}
		c.stopped = list
	end
	local one = list[foe]
	if not one then
		one = { at = at, rig = foe.rig }
		list[foe] = one
	end
	if one.rig and one.rig.freeze then
		one.rig:freeze(0.07)
	end
	return one.at
end
function T.wait(c: any)
	for _, one in c.stopped or {} do
		if one.rig and one.rig.freeze then
			one.rig:freeze(0.07)
		end
	end
end

-- where a lifted enemy hangs: `up` studs over its place, drawn `near` (0 to 1) towards a point, its head leaning to it
function T.hang(at: CFrame, up: number, to: Vector3, near: number, lean: number, wobble: number): CFrame
	local p = at.Position
	local flat = Vector3.new(to.X, p.Y, to.Z)
	local spot = p:Lerp(flat, near) + UP * up
	local way = flat - p
	local axis = if way.Magnitude < 0.2 then at.LookVector else way.Unit
	-- turn the body about the axis that lays its head towards the point
	local turn = CFrame.fromAxisAngle(UP:Cross(axis), rad(lean))
	return CFrame.new(spot) * turn * CFrame.Angles(0, 0, rad(wobble)) * at.Rotation
end

return T
