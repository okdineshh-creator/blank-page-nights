--!strict
-- Strikethrough in a fight. Everything it does is one straight line: a sword that cuts the ground open behind whoever it meets; a red look
-- that goes through everybody, and when it puts the sword away they find out; and Final Edit, where the cuts go through the picture itself.
-- The enemies that stand bent and wait for it are the real ones (X.stop), and every one of them gets a line of its own.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ten = require(ReplicatedStorage.Shared.Looks.Ten)
local Strike = require(ReplicatedStorage.Shared.Looks.Ten.Strikethrough)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Parent.Beasts.Steps)
local X = require(script.Parent.Tenfx)
local Ease = Kit.Ease
local rand, rad, sin, cos = Ease.rand, math.rad, math.sin, math.cos
type D = Kit.Draw

local UP = Vector3.yAxis
local hex = Color3.fromHex
local WHITE, RED, REDS, RIM, INK, SOLID = Ten.WHITE, Ten.RED, Ten.REDS, Ten.RIM, Ten.BLACK, Ten.SOLID
local BLOOD, VEIN = hex("4E0C12"), hex("A81824") -- the shape it leaves behind: dark red glass with brighter edges
local U = 2.5 -- how large it stands there

local Strikethrough: { [string]: any } = {}

local function ground(at: Vector3, lift: number): Vector3
	return at + UP * lift
end
local function seedOf(c: any): number
	return (c.seed or 1) % 40
end

-- ───── between attacks ─────
-- It waits. Then it walks in a straight line to the next of its places behind them, and waits again
local PLACES, WAIT, WALK = { -48, 6, 50, -14 }, 2.4, 2.3
local function pace(t: number, c: any): CFrame
	local round = WAIT + WALK
	local i = math.floor(t / round)
	local x = Ease.smooth(Ease.at(t - i * round, WAIT, round))
	local a, b = Steps.beyond(c, PLACES[i % 4 + 1], 13.5), Steps.beyond(c, PLACES[(i + 1) % 4 + 1], 13.5)
	local at, to = a:Lerp(b, x), c.target()
	local look = X.flat(at, to) + X.flat(a, b) * 0.7 * Ease.bump(x)
	return Steps.facing(at, at + look * 9, c.home)
end
Strikethrough["strikethrough.fight"] = { length = 1e9, clip = "walk", move = pace }

-- ───── lines ─────
-- The ground is cut open from a to b: a black gap with a red thread in it, and what lay over it stands at both sides of it like the pages of
-- a torn book. x: how far the cut has come (0 to 1). up: how high the slabs stand (0 to 1)
local function trench(d: D, a: Vector3, b: Vector3, x: number, up: number, o: { n: number, size: number, seed: number })
	if x <= 0.01 or up <= 0.01 then
		return
	end
	local way = b - a
	local dir = way.Unit
	local side = dir:Cross(UP)
	local tip = a + way * x
	d:box(CFrame.lookAt((a + tip) / 2, tip), Vector3.new(o.size * 0.6 * up, 0.05, way.Magnitude * x), INK[1], 1, "neon")
	d:beam(a + UP * 0.12, tip + UP * 0.12, 0.09 * o.size * up, RED, 1, "neon")
	local n = if d.low then math.ceil(o.n * 0.45) else o.n
	for i = 1, n do
		for s = -1, 1, 2 do
			local r1, r2 = rand(i * 3 + s + o.seed), rand(i * 7 + s * 2 + o.seed)
			local q = (i - 0.5 + (r2 - 0.5) * 0.5) / n
			local own = Ease.back(Ease.at(x, q, q + 0.16)) * up
			if own > 0.05 then
				local size = o.size * (0.65 + 0.6 * r1)
				local p = a + way * q + side * s * size * (0.5 + 0.2 * r2) + UP * size * (0.24 * own - 0.12)
				X.slab(d, CFrame.lookAt(p, p + dir) * CFrame.Angles(0, (r2 - 0.5) * 0.7, s * rad(-(22 + 26 * r1)) * own), size, r2)
			end
		end
	end
end

-- a spindle of light that lies in the air: a white edge, a black body, a red core
local function spindle(d: D, a: Vector3, b: Vector3, w: number, alpha: number)
	if w < 0.05 then
		return
	end
	local near = (d.eye.Position - (a + b) / 2).Unit * w * 0.7
	Strike.cut(d, a, b, w, INK, alpha, RIM, "ink")
	local way = (b - a) * 0.09
	Strike.cut(d, a + way + near, b - way + near, w * 0.4, REDS, alpha)
end

-- ───── Greatsword Slash ─────
local STAY = 1.7 -- seconds after the blow until the ground is whole again

local function slashed(d: D, t: number, c: any)
	local p, h = t / math.max(0.05, c.hit) * 0.5, t - c.hit -- p: the time of its clip "attack"
	local seed = seedOf(c)
	if h < 0.02 then
		c.mark, c.from = c.target(), c.bone("Chest").Position
	end
	local at: Vector3, from: Vector3 = c.mark or c.to, c.from or c.to
	local floor = ground(at, 0.13)

	-- Two strokes, drawn flat before whoever looks: up from the enemy, over its head and far behind it; and the same way back, through him
	local eye = S.eye(d, c)
	local side = if (at - from):Dot(eye.RightVector) >= 0 then 1 else -1
	local wide = Vector3.new(eye.RightVector.X, 0, eye.RightVector.Z).Unit * side
	local mid = at + UP * 7.4 - wide * 7.2 + X.flat(at, from) * 2.4
	if p > 0.03 and p < 0.4 and h < 0 then
		local head, tail = 100 - 206 * Ease.outQuad(Ease.at(p, 0.03, 0.14)), 100 - 190 * Ease.inQuad(Ease.at(p, 0.08, 0.36))
		X.crescent(d, S.facing(d, c, mid), 10.5, tail * side, head * side, 2.6, 0.9 * (1 - Ease.at(p, 0.2, 0.38)))
	end
	if p > 0.42 and h < 0.4 then
		local head = -112 + 246 * Ease.inQuad(Ease.at(p, 0.42, 0.51))
		local tail = -112 + 190 * Ease.at(h, -0.02, 0.34)
		X.crescent(d, S.facing(d, c, mid), 11, tail * side, head * side, 4, 1 - Ease.at(h, 0.16, 0.4) ^ 2)
	end
	if h < 0 then
		return
	end

	local dir = X.flat(from, at)
	X.lines(d, c, h, 0.34, 1)
	X.flood(d, floor, 11, (1 - Ease.at(h, 0, 0.42)) ^ 1.4)
	X.star(d, at + UP * 1.4, 11, h / 0.26, seed, 0.24)
	X.shock(d, floor, Ease.at(h, 0, 0.75), 3, 23, 0.7)
	-- the cut itself stands in the ground, upright, and gets thin
	local thin = 1 - Ease.at(h, 0.06, 0.85)
	if thin > 0 then
		local lean = (UP + wide * 0.16).Unit
		Strike.cut(d, at - lean * 1.5, at + lean * (13 + 3 * h), 2.4 * thin * Ease.outCubic(Ease.at(h, 0, 0.05)), RIM, 1)
	end
	-- and runs on behind him
	local up = 1 - Ease.inCubic(Ease.at(h, STAY - 0.45, STAY))
	trench(d, floor - dir * 2.5, floor + dir * 17, Ease.outCubic(Ease.at(h, 0.01, 0.36)), up, { n = 9, size = 2.5, seed = seed })
	X.rubble(d, at + UP * 0.8, h, { n = 18, size = 1.1, speed = 12, up = 24, seed = seed, life = 1.4, floor = at.Y })
	if h < 0.12 then
		d:emit("dust", floor, Vector3.new(8, 0.4, 8), 2, 1.6, Ten.DUST)
	elseif h < 0.8 then
		d:emit("mist", floor + dir * 8 + UP * 0.6, Vector3.new(9, 0.4, 9), 1.6, 0.7 * (0.8 - h), Ten.DUST)
	end
end

Strikethrough["strikethrough.basic"] = {
	length = function(c: any): number
		return c.hit + STAY
	end,
	move = Steps.behind(24, 74, 12.5, 1.1),
	draw = slashed,
	cues = {
		{ 0.02, "sound", "strikethrough.draw" }, { "hit", "sound", "strikethrough.slash" }, { "hit", "impact", 0.06 }, { "hit", "stop", 0.06 }, { "hit", "shake", 0.7 }, { "hit", "haze", 0.25 },
	},
}

-- ───── Strike Out ─────
-- its clip "special" is through all of them at PASS, and the sword is back in its place with the last blow
local PASS = 1.1
local REST = 1.9 -- seconds after the last blow until nothing is left

local function reach(c: any): number
	return c.attack.radius or 13
end
-- the clip's own time before the first blow, however short this fight makes it
local function before(t: number, c: any): number
	return t / math.max(0.05, c.hit) * PASS
end

-- Where it kneels, and where it stands when it is over: at both sides of them as this player sees them, the line goes through their middle
local function course(c: any): any
	if c.course then
		return c.course
	end
	local to: Vector3, from = c.to, Steps.own(c)
	c.home = c.home or from
	Steps.beyond(c, 0, 1)
	local out: Vector3 = c.out
	local right = Vector3.new(-out.Z, 0, out.X)
	local start = Vector3.new(from.X - to.X, 0, from.Z - to.Z)
	-- it begins where it already is
	local v = right * (if start:Dot(right) < 0 then -1 else 1) * 0.96 + out * 0.27
	local s, e = X.within(c, to + v * 14.5, 5), X.within(c, to - v * 14, 5)
	local zero = math.atan2(start.Z, start.X)
	c.course = {
		s = s, e = e, dir = X.flat(s, e), zero = zero, far = start.Magnitude,
		gap = (math.atan2(v.Z, v.X) - zero + math.pi) % (2 * math.pi) - math.pi,
	}
	return c.course
end

local function dash(t: number, c: any): CFrame?
	if t > S.last(c) + 1.4 then
		return nil
	end
	local way = course(c)
	local to: Vector3 = c.to
	local x = Ease.smooth(Ease.at(before(t, c), 0, 0.46))
	local a, far = way.zero + way.gap * x, Ease.lerp(way.far, 14.5, x)
	local at = Vector3.new(to.X + cos(a) * far, 0, to.Z + sin(a) * far):Lerp(way.s, x)
	local look: Vector3 = X.flat(at, to):Lerp(way.dir, x)
	-- nobody sees it go
	at = at:Lerp(way.e, Ease.smooth(Ease.at(t, c.hit - 0.05, c.hit + 0.02)))
	at = Vector3.new(at.X, c.root.Y, at.Z)
	return Steps.facing(at, at + look * 9, Steps.own(c))
end

-- What it leaves where it knelt: its shape in dark red glass. { bone, wide, high, deep, x, y, z } in its own measure
type Row = { any }
local BODY: { Row } = { { "Chest", 2.34, 1.9, 1.2, 0, 0.95, 0 }, { "Head", 1.5, 1.4, 1.3, 0, 0.62, 0 }, { "Hips", 2.3, 0.5, 1.3, 0, 0.1, 0 } }
for _, L in { "L", "R" } do
	for _, row in {
		{ "Leg" .. L, 1.12, 1.58, 1.16, 0, -0.74, 0 }, { "Leg" .. L .. "b", 1.16, 1.34, 1.24, 0, -0.66, 0 },
		{ "Arm" .. L, 1.04, 1.34, 1.06, 0, -0.3, 0 }, { "Arm" .. L .. "b", 1.2, 1.0, 1.2, 0, -0.4, 0 }, { "Hand" .. L, 0.96, 0.9, 0.9, 0, -0.4, 0 },
	} :: { Row } do
		table.insert(BODY, row)
	end
end
local BLADES = { 4.9, 5.6, 5.6, 5, 4.2, 3.6, 3.4 } -- how long the swords round its shoulders are (the fan in Looks/Beasts/strikethrough)
type Shape = { [string]: CFrame }
local function shape(c: any): Shape
	local out: Shape = {}
	for _, row in BODY do
		out[row[1]] = c.bone(row[1])
	end
	for i in BLADES do
		out["WingL" .. i], out["WingR" .. i] = c.bone("WingL" .. i), c.bone("WingR" .. i)
	end
	return out
end
local function copy(d: D, from: Shape, alpha: number)
	if alpha < 0.03 then
		return
	end
	for _, row in BODY do
		d:box(from[row[1]] * CFrame.new(row[5] * U, row[6] * U, row[7] * U), Vector3.new(row[2], row[3], row[4]) * U, BLOOD, 0.72 * alpha, "neon")
	end
	for i, long in BLADES do
		if d.low and i % 2 == 0 then
			continue
		end
		for _, L in { "L", "R" } do
			local f = from["Wing" .. L .. i]
			d:box(f * CFrame.new(0, (1.15 + long) / 2 * U, 0), Vector3.new(0.5, long - 1.15, 0.06) * U, BLOOD, 0.6 * alpha, "neon")
			if not d.low then
				d:beam(f * Vector3.new(0.26 * U, 1.15 * U, 0), f * Vector3.new(0.26 * U, long * U, 0), 0.07 * U, VEIN, 0.8 * alpha, "neon")
			end
		end
	end
	-- it goes to pieces in lines
	local chest = from.Chest.Position
	for i = 1, if d.low then 4 else 9 do
		local a, b = rand(i * 3), rand(i * 7)
		local p = chest + UP * (a - 0.55) * 4.4 * U + d.eye.RightVector * (b - 0.5) * 5 * U
		local out = d.eye.RightVector * (0.6 + 2.2 * (1 - alpha)) * (0.5 + a) * U
		d:beam(p - out, p + out, 0.1, RED, alpha * (1 - alpha) * 4, "neon")
	end
end

-- everyone it goes through: where he stands and how high he is
type Mark = { at: Vector3, high: number }
local function marked(c: any): { Mark }
	local list = c.marks
	return if list and #list > 0 then list else { { at = c.to, high = 5 } }
end

local function struck(d: D, t: number, c: any)
	local way = course(c)
	local at: Vector3, r, seed = c.to, reach(c), seedOf(c)
	local floor = ground(at, 0.13)
	local p, h, h2 = before(t, c), t - c.hit, t - S.last(c)
	local dir: Vector3 = way.dir
	local most = if d.low then 4 else 9

	if h < 0 then
		-- it looks through them: a red line from its eyes into each of them and on, until it meets the ground
		c.left = shape(c)
		local eyes = (c.bone("Head") * CFrame.new(0, 0.6 * U, -0.72 * U)).Position
		if p > 0.5 then
			X.spark(d, eyes, 3.4 * Ease.bump(Ease.at(p, 0.5, 0.86)), REDS, 1, p * 5)
		end
		for i, one in marked(c) do
			local x = Ease.at(p, 0.54 + 0.02 * i, 0.82 + 0.02 * i)
			if i > most or x <= 0 then
				break
			end
			local heart = one.at + UP * one.high * 0.56
			local to = heart - eyes
			local long, fall = to.Magnitude + 12, to.Unit.Y
			if fall < -0.02 then
				long = math.min(long, (at.Y + 0.15 - eyes.Y) / fall)
			end
			local tip = eyes + to.Unit * long * x
			d:beam(eyes, tip, 0.13, RED, 1, "neon")
			if not d.low then
				d:lick(eyes, eyes:Lerp(tip, 0.33), eyes:Lerp(tip, 0.66), tip, 0.7, 0.4, REDS, SOLID, 0.3, "soft")
			end
			if long * x > to.Magnitude then
				X.spark(d, heart + (eyes - heart).Unit * 1.4, 1.5, REDS, 1, 0.5 + i)
			end
		end
		return
	end

	local a, b = ground(way.s, 3.2), ground(way.e, 3.2)
	if h2 < 0 then
		-- it is already behind them. Nobody has noticed
		X.wait(c)
		X.lines(d, c, h, 0.36, 1.05)
		local x = Ease.at(h, 0, 0.34)
		if x < 1 then
			Strike.cut(d, a - dir * 3, b + dir * 8, 2.6 * (1 - x) ^ 1.5, RIM, 1)
			X.glow(d, at + UP * 3.2, 7, 0.8 * (1 - x))
		end
		if c.left then
			copy(d, c.left, 1 - Ease.at(h, 0.12, 0.62))
		end
		local grow = Ease.outCubic(Ease.at(h, 0, 0.14))
		d:beam(a - dir * 8 * grow, b + dir * 9 * grow, 0.12, RED, 1, "neon")
		for i, one in marked(c) do
			if i > most then
				break
			end
			local heart = one.at + UP * one.high * (0.42 + 0.3 * rand(i * 5 + seed))
			d:beam(heart - dir * 6 * grow, heart + dir * 6 * grow, 0.09, RED, 1, "neon")
		end
		-- the light on the sword while it goes back into its place
		local shine = Ease.bump(Ease.at(h2, -0.42, -0.02))
		if shine > 0 then
			X.spark(d, (c.bone("Sword") * CFrame.new(-0.4 * U, (4.6 - 3.6 * Ease.at(h2, -0.42, -0.02)) * U, 0)).Position, 2.6 * shine, RIM, 1, 0.3)
		end
		return
	end

	-- the click. What the line went through comes apart
	X.lines(d, c, h2, 0.55, 1.25)
	local gone = Ease.inCubic(Ease.at(h2, REST - 0.5, REST))
	for i, one in marked(c) do
		if i > most then
			break
		end
		local heart = one.at + UP * one.high * 0.56
		local x = Ease.at(h2, 0, 0.3)
		if x < 1 then
			spindle(d, heart - dir * 7, heart + dir * 7, 1.7 * (1 - x) ^ 0.7, 1)
		end
		X.star(d, heart, 6, (h2 - 0.02 * i) / 0.28, seed + i, 0.4)
	end
	local body = Ease.outCubic(Ease.at(h2, 0.02, 0.1)) * (1 - Ease.smooth(Ease.at(h2, 0.2, 0.72)))
	spindle(d, a - dir * 9, b + dir * 12, 5.2 * body, 1)
	local thread = 1 - Ease.at(h2, 0.7, 1.15)
	if h2 > 0.5 and thread > 0 then
		d:beam(a - dir * 9, b + dir * 12, 0.16 * thread, RED, 1, "neon")
	end
	X.flood(d, floor, r * 1.3, (1 - Ease.at(h2, 0, 0.6)) ^ 1.4)
	for i = -1, 1 do
		local spot = floor + dir * i * 8.5 + UP * 0.01 * i
		local x = Ease.at(h2, 0.03 * (i + 1), 0.95 + 0.05 * i)
		X.shock(d, spot, x, 4, 13, 0.7)
		if x > 0 and x < 1 and not d.low then
			d:wall(spot, 4 + 9 * Ease.outCubic(x), 1.8 * (1 - x), WHITE, 0.16 * (1 - x), 360, 0.12)
		end
	end
	trench(d, floor - dir * 21, floor + dir * 21, Ease.outCubic(Ease.at(h2, 0.02, 0.36)), 1 - gone, { n = 17, size = 2.6, seed = seed })
	X.rubble(d, at + UP, h2, { n = 26, size = 1.2, speed = r * 1.3, up = 30, seed = seed, life = 1.5, floor = at.Y })
	if h2 < 0.14 then
		d:emit("dust", floor, Vector3.new(r * 1.6, 0.5, r * 1.6), 2.8, 2.2, Ten.DUST)
	elseif h2 < 1.2 then
		d:emit("mist", floor + UP * 0.8, Vector3.new(r * 1.8, 0.6, r * 1.8), 2.4, 0.9 * (1.2 - h2), Ten.DUST)
	end
end

-- they stand as they stood, only their heads sink. A boss is held for a moment
local function held(t: number, c: any, at: CFrame, foe: any): CFrame?
	if foe.kind == "barrier" or Vector3.new(at.X - c.to.X, 0, at.Z - c.to.Z).Magnitude > reach(c) + 2.5 then
		return nil
	end
	local h = t - c.hit
	local seen = c.seen
	if not seen then
		seen = {}
		c.seen, c.marks = seen, {}
	end
	local one = seen[foe]
	if not one then
		one = { at = at.Position, high = foe.rig and foe.rig.height or 5 }
		seen[foe] = one
		table.insert(c.marks, one)
	end
	if h < 0.02 then
		one.at = at.Position
		return nil
	end
	if t >= S.last(c) or foe.boss and h > 0.4 then
		return nil
	end
	local id = (foe.id or 1) % 9
	local sink = if foe.boss then 0 else Ease.outCubic(Ease.at(h, 0.02, 0.2)) + 0.25 * Ease.at(h, 0.2, 1.2)
	return X.stop(c, at, foe) * CFrame.Angles(rad(-(13 + id) * sink), 0, rad((id - 4) * 1.4 * sink))
end

local STRUCK = {
	{ "hit", "sound", "strikethrough.draw", after = -0.34 }, { "hit", "sound", "strikethrough.cut" }, { "hit", "impact", 0.05 }, { "hit", "stop", 0.04 }, { "hit", "shake", 0.45 },
	{ "hit", "still", 1.12, 0.6, after = 0.06 }, { "last", "sound", "hush", after = -0.24 },
	{ "last", "still", 0 }, { "last", "sound", "strikethrough.strike" }, { "last", "impact", 0.08 }, { "last", "stop", 0.08 }, { "last", "shake", 1 }, { "last", "flash", "light", after = 0.08 }, { "last", "haze", 0.45 },
}
local function struckEnd(c: any): number
	return S.last(c) + REST
end
Strikethrough["strikethrough.special"] = { length = struckEnd, move = dash, draw = struck, foes = held, cues = STRUCK }

return Strikethrough
