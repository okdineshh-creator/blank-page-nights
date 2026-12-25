--!strict
-- Deadweight in a fight. Everything it does is weight: one claw that is too heavy for the floor, a hole that lifts whoever stands
-- near it and drops them, and Dead Centre, where the whole place falls into the hole over its head.
-- The enemies you see being lifted and pressed down are the real ones, see `foes` in Fx/init.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ten = require(ReplicatedStorage.Shared.Looks.Ten)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Parent.Beasts.Steps)
local X = require(script.Parent.Tenfx)
local Ease = Kit.Ease
local rad, sin, cos = math.rad, math.sin, math.cos
type D = Kit.Draw

local UP = Vector3.yAxis
local WHITE, RED, REDS, RIM = Ten.WHITE, Ten.RED, Ten.REDS, Ten.RIM

local Deadweight: { [string]: any } = {}

-- when and where blow i of an attack comes
local function blow(c: any, i: number): (number, Vector3)
	return c.hit + (i - 1) * (c.attack.gap or 0), c.spots and c.spots[i] or c.to
end

-- a place on the ground, a little above it
local function ground(at: Vector3, lift: number): Vector3
	return at + UP * lift
end

-- ───── between attacks ─────
-- it never hurries: a slow walk round the back of the enemies, always turned to them
local function stalk(t: number, c: any): CFrame
	local function turn(x: number): number
		return 30 * sin(x * 0.34) + 14 * sin(x * 0.13 + 1)
	end
	local far = 13 + 1.6 * sin(t * 0.4)
	local to = c.target()
	local at, soon = Steps.beyond(c, turn(t), far), Steps.beyond(c, turn(t + 0.5), far)
	local look = (soon - at) * 0.1 + Vector3.new(to.X - at.X, 0, to.Z - at.Z).Unit
	return Steps.facing(at, at + look * 9, c.home)
end
Deadweight["deadweight.fight"] = { length = 1e9, clip = "walk", move = stalk }

-- ───── Heavy Claw ─────
-- h: seconds since the claw came down on `at`. side: 1 when the stroke goes over to the right of the picture, -1 to the left
local function clawed(d: D, c: any, at: Vector3, h: number, size: number, stay: number)
	local floor, seed = ground(at, 0.12), (c.seed or 1) % 40
	-- the stroke: over its head and down into the ground
	local eye = S.eye(d, c)
	local from: Vector3 = c.hand or at
	local side = if (at - from):Dot(eye.RightVector) >= 0 then 1 else -1
	if h > -0.2 and h < 0.34 then
		local mid = at + UP * 7.6 * size + X.flat(at, from) * 2.6 * size
		local head = -64 + 224 * Ease.inQuad(Ease.at(h, -0.2, 0.02))
		local tail = -64 + 176 * Ease.at(h, -0.06, 0.26)
		X.crescent(d, S.facing(d, c, mid), 8.4 * size, tail * side, head * side, 2.5 * size, 1 - Ease.at(h, 0.12, 0.34) ^ 2)
	end
	if h < 0 then
		return
	end
	X.flood(d, floor, 12 * size, (1 - Ease.at(h, 0, 0.42)) ^ 1.4)
	X.star(d, at + UP * 0.8, 9 * size, h / 0.24, seed, 0.22)
	X.shock(d, floor, Ease.at(h, 0, 0.75), 3 * size, 26 * size, 0.7 * size)
	local red = Ease.at(h, 0.05, 1.05)
	if red > 0 and red < 1 then
		X.jag(d, floor + UP * 0.05, (3 + 9.5 * Ease.outCubic(red)) * size, 15, 0.34 * (1 - red) + 0.08, RED, 1 - red * red, seed)
	end
	-- the floor breaks round the claw, and stays broken for a moment
	local rise = Ease.back(Ease.at(h, 0, 0.14)) * (1 - Ease.inCubic(Ease.at(h, stay - 0.45, stay)))
	X.crater(d, floor, rise, { r = 3.5 * size, size = 2.7 * size, rows = 1, seed = seed, lean = 40 })
	Ten.roots(d, floor, 13 * size, 10, Ease.outCubic(Ease.at(h, 0.02, 0.34)), 0.24 * size, 1 - Ease.at(h, stay - 0.5, stay), seed)
	X.rubble(d, at + UP * 0.8, h, { n = 20, size = 1.25 * size, speed = 13 * size, up = 23 * size, seed = seed, life = math.min(1.5, stay), floor = at.Y })
	if h < 0.12 then
		d:emit("dust", floor, Vector3.new(8, 0.4, 8) * size, 2 * size, 1.6, Ten.DUST)
	elseif h < 0.7 then
		d:emit("mist", floor + UP * 0.6, Vector3.new(9, 0.4, 9) * size, 1.6 * size, 0.7 * (0.7 - h), Ten.DUST)
	end
end

local CLAW = 1.7 -- how long the broken floor stays
Deadweight["deadweight.basic"] = {
	length = function(c: any): number
		return c.hit + CLAW
	end,
	move = Steps.behind(24, 78, 10.5, 1.2),
	draw = function(d: D, t: number, c: any)
		local h = t - c.hit
		if h < 0.02 then
			c.hand = c.bone("Chest").Position
			c.mark = c.target()
		end
		local at: Vector3 = c.mark or c.to
		-- it has already chosen the place
		local soon = Ease.at(t, 0, c.hit * 0.3) * (1 - Ease.at(h, -0.08, 0.04))
		if soon > 0 then
			local floor = ground(at, 0.14)
			d:ring(floor, 3.4 - 1.2 * Ease.at(t, 0, c.hit), 0.16, WHITE, soon)
			X.spark(d, at + UP * 0.8, 1.5 * soon, REDS, soon, t * 3)
		end
		clawed(d, c, at, h, 1, CLAW)
		X.lines(d, c, h, 0.32, 0.9)
	end,
	cues = {
		{ "hit", "sound", "deadweight.claw" }, { "hit", "impact", 0.06 }, { "hit", "stop", 0.05 }, { "hit", "shake", 0.7 }, { "hit", "haze", 0.25 },
	},
}

-- ───── Gravity Crush ─────
local HANG = 14.6 -- where the hole hangs
local function reach(c: any): number
	return c.attack.radius or 12
end

-- `whole` seconds before the first blow, however short this fight makes them
local function before(t: number, c: any): number
	return t / math.max(0.05, c.hit) * 2.1
end

local function crushEnd(c: any): number
	return S.last(c) + 1.75
end

local function crush(d: D, t: number, c: any)
	local first, at = blow(c, 1)
	local last = S.last(c)
	local r, seed = reach(c), (c.seed or 1) % 40
	local floor = ground(at, 0.12)
	local p = before(t, c)
	local h, h2 = t - first, t - last
	local over = crushEnd(c)

	if h < 0 then
		-- a ring round everyone who is about to weigh nothing
		local draw = Ease.outCubic(Ease.at(p, 0.05, 0.4))
		d:ring(floor + UP * 0.03, r * (0.7 + 0.3 * draw), 0.42, WHITE, draw)
		d:ring(floor + UP * 0.02, r * (0.7 + 0.3 * draw), 1.5, WHITE, 0.16 * draw)
		d:ring(floor + UP * 0.05, r * 0.93 * draw, 0.24, RED, Ease.at(p, 0.4, 0.8))
		X.lift(d, floor, r * 0.95, t, { n = 26, size = 1.35, high = 8.5, up = Ease.at(p, 0.3, 1.7), seed = seed })
		X.drift(d, floor, r * 0.95, t, { n = 18, high = 11, w = 0.2, seed = seed, alpha = Ease.at(p, 0.35, 0.8) })
		-- the hole opens over them and draws in all light
		local grow = Ease.back(Ease.at(p, 0.95, 1.6))
		local drop = Ease.inCubic(Ease.at(p, 1.86, 2.1))
		local hole = at + UP * (HANG - (HANG - 2.6) * drop)
		local pull = Ease.at(p, 0.25, 0.6)
		X.pull(d, hole, t, { n = 30, near = 0.4 + 3 * math.max(0, grow), far = 19, w = 0.4, speed = 1.2 + 0.5 * p, seed = seed, alpha = pull, red = 0.1 })
		if p < 1.2 then
			X.spark(d, hole, 2.2 * Ease.bump(Ease.at(p, 0.7, 1.2)), REDS, 1, t * 4)
		end
		if grow > 0 then
			X.orb(d, c, hole, 3.1 * grow * (1 + 0.03 * sin(t * 34)), { turn = t * 5, lean = 0.5 + t * 0.6, glow = 1.6, halo = 1.42 })
		end
		-- and everybody who hangs there loses a thread of light to it
		if grow > 0 and not d.low then
			for i, one in c.hits or {} do
				if i > 8 then
					break
				end
				local a = one.at + UP * 8
				local x = (t * 1.7 + i * 0.37) % 1
				local s, e = a:Lerp(hole, x * 0.7), a:Lerp(hole, math.min(1, x * 0.7 + 0.28))
				d:lick(s, s:Lerp(e, 0.33), s:Lerp(e, 0.66), e, 0.34, 0.05, RIM, Ten.SOLID, grow * Ease.bump(x), "hard")
			end
		end
		return
	end

	-- down. All of it at once, and then again, harder
	local again = h2 >= 0
	local g = if again then h2 else h
	local size = if again then 1 else 0.72
	X.flood(d, floor, r * (if again then 1.5 else 1.15), (1 - Ease.at(g, 0, if again then 0.6 else 0.42)) ^ 1.3)
	X.press(d, floor, r, 19, h, last - first + 0.05, seed)
	X.press(d, floor, r, 23, h2, 0.95, seed + 9)
	X.star(d, at + UP * 1.4, 21 * size, g / (if again then 0.36 else 0.22), seed + (if again then 4 else 0), 0.24)
	X.shock(d, floor, Ease.at(g, 0, 0.8), r * 0.7, r * (if again then 3.6 else 2.6), 0.9)
	X.shock(d, floor + UP * 0.04, Ease.at(g, 0.05, 0.95), r * 0.5, r * (if again then 1.9 else 1.4), 0.5, RED)
	X.lines(d, c, g, if again then 0.5 else 0.36, size + 0.25)
	-- the ground sinks in the middle and stands up round it
	local gone = Ease.inCubic(Ease.at(t, over - 0.5, over))
	local rise = 0.66 * Ease.back(Ease.at(h, 0, 0.13)) + (if again then 0.44 * Ease.back(Ease.at(h2, 0, 0.14)) else 0)
	X.crater(d, floor, rise * (1 - gone), { r = r * 0.92, size = 4.1, rows = if again then 2 else 1, seed = seed, lean = 38 })
	X.embers(d, floor, r * 0.8, Ease.outCubic(Ease.at(h, 0.02, 0.4)), 1 - gone, seed)
	Ten.roots(d, floor + UP * 0.04, r * 1.75, 12, Ease.outCubic(Ease.at(h2, 0.02, 0.4)), 0.26, 1 - gone, seed + 7)
	-- everyone who was hit left a hole of their own
	for i, one in c.hits or {} do
		if i > (if d.low then 3 else 9) then
			break
		end
		local own = t - one.t
		if own > 0 and own < 0.7 then
			d:ring(ground(one.at, 0.3), 1.4 + 4 * Ease.outCubic(own / 0.7), 0.5 * (1 - own / 0.7) + 0.05, WHITE, (1 - own / 0.7) * 0.9)
			X.rubble(d, one.at + UP * 0.6, own, { n = 5, size = 0.8, speed = 9, up = 17, seed = seed + i * 5, life = 0.7, floor = at.Y })
		end
	end
	X.rubble(d, at + UP, h, { n = 18, size = 1.5, speed = r * 1.2, up = 22, seed = seed, life = 1.05, floor = at.Y })
	X.rubble(d, at + UP, h2, { n = 30, size = 1.8, speed = r * 1.7, up = 34, seed = seed + 3, life = 1.6, floor = at.Y })
	if g < 0.14 then
		d:emit("dust", floor, Vector3.new(r * 1.6, 0.5, r * 1.6), 2.8, 2.4 * size, Ten.DUST)
	elseif again and h2 < 1.2 then
		d:emit("mist", floor + UP * 0.8, Vector3.new(r * 1.8, 0.6, r * 1.8), 2.4, 0.9 * (1.2 - h2), Ten.DUST)
	end
	if not d.low then
		d:light(at + UP * 4, WHITE, r * 3, 2.2 * (1 - Ease.at(g, 0, 0.6)) + 0.4 * (1 - gone))
	end
end

-- what it does to them: up they go, their heads towards the hole, then flat on the floor under a weight that does not end
local function held(t: number, c: any, at: CFrame, foe: any): CFrame?
	if foe.kind == "barrier" then
		return nil
	end
	local first, mid = blow(c, 1)
	local last = S.last(c)
	local gap = Vector3.new(at.X - mid.X, 0, at.Z - mid.Z).Magnitude
	if gap > reach(c) + 2.5 or t > last + 0.1 then
		return nil
	end
	local id = (foe.id or 1) % 17
	local much = if foe.boss then 0.3 else 1
	local p = before(t, c)
	local up = Ease.smooth(Ease.at(p, 0.45 + 0.02 * id, 1.35 + 0.02 * id))
	local hole = mid + UP * HANG
	local high = (4.6 + 0.14 * id) * much
	local h = t - first
	if h < 0 then
		-- the hole falls, and takes them down with it
		up *= 1 - Ease.inCubic(Ease.at(p, 1.9, 2.1))
		return X.hang(at, (high + 0.35 * sin(t * 2.4 + id)) * up, hole, 0.2 * up * much, 26 * up * much, 7 * sin(t * 1.9 + id * 2) * up)
	end
	local lie = Ease.at(h, 0, 0.06)
	if foe.boss then
		return at * CFrame.Angles(rad(-9 * lie * (1 - Ease.at(t, last - 0.2, last + 0.1))), 0, 0)
	end
	-- on the back, shaken by what lies on it
	local shake = 0.1 * sin(t * 50 + id) * (1 - Ease.at(h, 0, 0.9))
	return at * CFrame.new(shake, 0.75 * lie, 0) * CFrame.Angles(rad(84 * lie), 0.4 * sin(id * 3) * lie, 0)
end

local CRUSH = {
	{ 0.02, "sound", "deadweight.pull" }, { 0.5, "haze", 0.15 },
	{ "hit", "sound", "deadweight.crush" }, { "hit", "impact", 0.07 }, { "hit", "stop", 0.07 }, { "hit", "shake", 0.85 }, 
	{ "last", "sound", "deadweight.crush.big" }, { "last", "impact", 0.07 }, { "last", "stop", 0.09 }, { "last", "shake", 1 }, { "last", "flash", "light" }, { "last", "haze", 0.5 },
}
Deadweight["deadweight.special"] = { length = crushEnd, move = Steps.behind(16, 62, 17.5, 1.1), draw = crush, foes = held, cues = CRUSH }

-- ───── Dead Centre ─────
-- Times of the scene, in seconds: each is a cut of the camera or a blow
local HANDS, OVER, SWALLOW, FACE, SHUT, FAR, HIT, STAND, DONE = 0.78, 2.38, 4.7, 7.1, 7.62, 8.08, 8.6, 10.42, 13.2
local U = 2.65 -- how large it stands there

-- where it stands: among them, on the side of its player, and never on top of him
local function base(c: any): CFrame
	local f = Steps.stage(c)
	if not c.back then
		local far = Vector3.new(c.root.Position.X - c.to.X, 0, c.root.Position.Z - c.to.Z).Magnitude
		c.back = if far < 17 then math.clamp(far + 6.5, 13, 22) else math.min(far - 7, 16)
	end
	return f * CFrame.new(0, 0, c.back)
end

-- the hole through the whole scene: where it is and how large
local function hole(t: number, c: any): (Vector3, number)
	local f = base(c)
	if t < OVER then
		-- it lights up on its chest and hangs between both claws, heavier and heavier
		local heart = f:PointToObjectSpace(c.bone("Chest") * Vector3.new(0, 1.14 * U, -0.9 * U))
		local mid = Vector3.new(0.22, 4.1 - 0.95 * Ease.smooth(Ease.at(t, 1.2, 2.2)) + 0.04 * sin(t * 7), -1.8 - 0.7 * Ease.at(t, 1.4, 2.1)) * U
		local r = (0.04 + 0.14 * Ease.at(t, 0.05, 0.5) + 0.22 * Ease.smooth(Ease.at(t, 0.8, 1.3)) + 0.4 * Ease.smooth(Ease.at(t, 1.3, 2.2))) * U
		return f * heart:Lerp(mid, Ease.smooth(Ease.at(t, 0.74, 1.14))), r
	end
	local rise = Ease.outCubic(Ease.at(t, OVER, OVER + 0.5))
	local r = (0.62 + 0.4 * Ease.at(t, 2.5, 3.2) + 1.05 * Ease.smooth(Ease.at(t, 3.1, 4.3)) + 0.35 * Ease.at(t, 4.4, 7)) * U
	if t > FAR then
		r *= (1 - 0.55 * Ease.smooth(Ease.at(t, FAR + 0.06, FAR + 0.32))) * (1 - Ease.inCubic(Ease.at(t, FAR + 0.28, HIT - 0.12)))
	end
	return f.Position + UP * ((6.3 + 1.3 * rise) * U + r * 1.05), r
end

-- how large the ball is that comes out of it. h: seconds after the blow
local function ball(h: number): number
	return (3.6 * Ease.outCubic(Ease.at(h, 0, 0.13)) + 1.5 * Ease.outCubic(Ease.at(h, 0.1, 0.8)) - 2.7 * Ease.smooth(Ease.at(h, 0.75, 1.5)) - 2.4 * Ease.inCubic(Ease.at(h, 1.4, 1.84))) * U
end

-- The camera. Places are seen from its feet, in heights of a player's head: x to its right, y up, z in front of it
local function shot(t: number, c: any): (Vector3, Vector3, number, number)
	local f = base(c)
	local function at(x: number, y: number, z: number): Vector3
		return (f * CFrame.new(x * U, y * U, -z * U)).Position
	end
	local function see(eye: Vector3, look: Vector3, fov: number, roll: number?): (Vector3, Vector3, number, number)
		return X.within(c, eye), look, fov, rad(roll or 0)
	end
	if t < HANDS then
		-- right in front of it, low: both claws come up, and something lights at its chest
		local x = Ease.smooth(Ease.at(t, 0, 0.6))
		return see(at(0.6 - 0.5 * x, 2.7 + 0.5 * x, 8.2 - 1.5 * x), at(0.05, 4.2, 0), 52, -1 - 3 * x)
	elseif t < OVER then
		-- the hole between its claws
		local x = Ease.smooth(Ease.at(t, HANDS, 2.2))
		local out = Ease.inCubic(Ease.at(t, 2.16, OVER))
		return see(at(-0.8 + 1.0 * x, 3.6 - 0.2 * x, 9.2 - 1.6 * x + 4 * out), at(-0.2 + 0.2 * x, 3.9, 0), 52, 2 - 3 * x)
	elseif t < SWALLOW then
		-- on the ground, behind the enemies: it holds the hole over its head
		local x = Ease.smooth(Ease.at(t, OVER, SWALLOW))
		return see(at(1.5 - 2.0 * x, 0.8 + 0.2 * x, 13.6 - 2.2 * x), at(0, 4.6 + 1.9 * x, 0), 72, 1.5 - 1.5 * x)
	elseif t < FACE then
		-- from higher up, going round: the floor and everyone on it fall in
		local x = Ease.at(t, SWALLOW, FACE)
		local turn = rad(10 + 40 * x)
		local far = 15.6 - 1.2 * x
		return see(at(-sin(turn) * far, 4.4 + 1.2 * x, cos(turn) * far), at(0, 6.0, 0), 68, -2)
	elseif t < FAR then
		-- its face, and the claw that shuts
		local x = Ease.outCubic(Ease.at(t, FACE, 7.5))
		local slow = Ease.at(t, 7.5, FAR)
		local head = f:PointToObjectSpace((c.bone("Head") * CFrame.new(0, 0.55 * U, 0)).Position) / U
		return see(at(head.X + 0.3 - 0.2 * slow, head.Y - 0.6, 7.6 - 2.3 * x - 0.6 * slow), at(head.X + 0.36 - 0.1 * slow, head.Y - 0.28 * (1 - 0.3 * slow), 0), 44, 1 + 4 * slow)
	elseif t < STAND then
		-- far in front: it gets small, it is gone, and it comes back as large as a house
		local x = Ease.outCubic(Ease.at(t, FAR, 8.45))
		local out = Ease.smooth(Ease.at(t, HIT, STAND))
		return see(at(0, 1.4 + 0.7 * out, 14 + 1.5 * x + 1.5 * out), at(0, 5.9 - 0.3 * out, 0), 76, 0)
	end
	-- it stands in what is left, and laughs
	local x = Ease.smooth(Ease.at(t, STAND, DONE))
	return see(at(0.6 - 0.6 * x, 2.6 + 0.4 * x, 11.6 - 1.6 * x), at(0, 3.7, 0), 52, 0)
end

local function centre(d: D, t: number, c: any)
	local f = base(c)
	local floor = f.Position + UP * 0.14
	local seed = (c.seed or 1) % 40
	local h = t - HIT
	local chest = f.Position + UP * 4 * U
	-- light on it from the front, and the world behind it goes dark until everything bursts
	d:light((f * CFrame.new(-2.2 * U, 5 * U, -5.5 * U)).Position, WHITE, 16 * U, (if t > OVER and t < FACE then 5 else 8) * Ease.at(t, 0, 0.3) * (1 - Ease.at(t, DONE - 0.4, DONE)))
	local dark = 0.86 * Ease.smooth(Ease.at(t, 0.15, 1.1))
	if h > 0 then
		dark = 0.62 * (1 - Ease.smooth(Ease.at(t, 10.4, 12.6)))
	end
	X.veil(d, c, chest, 5 * U, dark)
	if h < 0 then
		local at, r = hole(t, c)
		local far = Ease.at(t, OVER, OVER + 0.05)
		if t < OVER then
			-- between its claws: all light bends round it
			local on = Ease.at(t, HANDS, 1.2)
			X.pull(d, at, t, { n = 26, near = r * 1.05, far = 4.6 * U, w = 0.06 * U, speed = 1.5, seed = seed, alpha = on, red = 0.14, bend = 1.1 })
			X.disc(d, CFrame.new(at) * f.Rotation * CFrame.Angles(rad(16), 0, rad(6)), r * 1.05, t, { n = 34, seed = seed, alpha = on, far = 3.4, w = 0.075 })
			X.lift(d, floor, 6 * U, t, { n = 22, size = 0.44 * U, high = 5 * U, up = Ease.at(t, 0, 1.8), seed = seed, clear = at, wide = 1.7 * U })
		end
		-- the ground under it breaks open in red
		Ten.roots(d, floor + UP * 0.05, 11 * U, 13, Ease.outCubic(Ease.at(t, OVER - 0.3, 4.4)), 0.12 * U, 1, seed)
		if far > 0 then
			Ten.roots(d, floor + UP * 0.04, 7 * U, 9, Ease.outCubic(Ease.at(t, OVER, 4.9)), 0.08 * U, 1, seed + 20)
			-- up it goes, and a wave of light runs from its feet
			local wave = Ease.at(t, 2.7, 3.5)
			if wave > 0 and wave < 1 then
				X.crown(d, floor, (1.6 + 7.4 * Ease.outCubic(wave)) * U, 2.4 * U * (1 - 0.6 * wave), (1 - wave) ^ 0.8, seed, t)
				X.flood(d, floor, 7 * U, 0.8 * Ease.bump(math.min(1, wave * 1.3)))
				d:emit("mist", floor + UP, Vector3.new(16, 0.6, 16), 2.4, 1.3 * (1 - wave), Ten.DUST)
			end
			local on = Ease.at(t, OVER, OVER + 0.4) * (if t > FAR then 1 - Ease.at(t, FAR + 0.34, HIT - 0.1) else 1)
			-- it lies like the brim of a hat, a little higher in front and to its right
			local lean = CFrame.new(at) * f.Rotation * CFrame.Angles(rad(9), 0, rad(17))
			X.disc(d, lean, r * 1.12, t, { n = 92, seed = seed + 5, alpha = on, far = 3.0, w = 0.065 })
			X.spiral(d, at, r, t, { n = 24, far = 8.5 * U, seed = seed, alpha = on, w = 0.09 * U })
			X.torn(d, f.Position, 12.5 * U, at, r, t, { n = 58, size = 1.35 * U, up = 3.0, gone = FACE - 0.1, seed = seed })
			X.lift(d, floor, 11 * U, t, { n = 30, size = 0.36 * U, high = 6 * U, up = Ease.at(t, 2.9, 5.4), seed = seed + 9, to = at, near = 1.0 * Ease.inCubic(Ease.at(t, 4.8, FACE)) })
			X.drift(d, floor, 11 * U, t, { n = 16, high = 5 * U, w = 0.07 * U, seed = seed, alpha = 0.8 * on * (1 - Ease.at(t, FACE - 0.5, FACE)) })
		end
		if t < HIT - 0.12 then
			X.orb(d, c, at, r, { turn = t * 4, lean = 0.5 + 0.2 * t, ring = 0, halo = 1.5, glow = 1.5, rim = 0.85, twin = far > 0 or r > 0.4 * U })
		end
		-- the last light: one point, and a line through the whole picture
		local point = Ease.at(t, HIT - 0.24, HIT - 0.14)
		if point > 0 then
			local side = d.eye.RightVector * 34 * U * Ease.outCubic(point)
			at -= d.eye.LookVector * 1.5 * U
			X.glow(d, at, 2.6 * U * (1.1 - 0.3 * point), 1)
			d:ball(at, Vector3.new(1, 1, 1) * 0.9 * U, WHITE, 1)
			d:lick(at - side, at - side * 0.3, at + side * 0.3, at + side, 0.2 * U, 0.2 * U, RIM, Ten.ENDS, 1, "hard")
			d:light(at, WHITE, 40, 2)
		end
		return
	end

	-- and out it all comes again
	local r = ball(h)
	local at = f.Position + UP * (6.6 + 0.4 * Ease.at(h, 0, 0.3) - 0.9 * Ease.at(h, 0.8, 1.6)) * U
	X.lines(d, c, h, 0.62, 1.3)
	local shell = Ease.at(h, 0.04, 1.1)
	if shell > 0 and shell < 1 then
		local own = (4.4 + 5.6 * Ease.outCubic(shell)) * U
		d:ball(at, Vector3.new(own, own, own) * 2, WHITE, 0.2 * (1 - shell), "field")
		d:ring(S.facing(d, c, at), own * 1.02, 0.09 * U, WHITE, 0.8 * (1 - shell))
	end
	if r > 0.1 then
		local on = 1 - Ease.at(h, 1.55, 1.84)
		X.glow(d, at + d.eye.LookVector * r, r * 4, on)
		X.orb(d, c, at, r, { ring = 0, halo = 0, glow = 2, rim = 0.62 })
		local face = S.facing(d, c, at)
		-- the edge of a ball lies further out the closer one stands
		local gap = (d.eye.Position - at).Magnitude
		local edge = r * gap / math.sqrt(math.max(1, gap * gap - r * r))
		local red = Ease.at(h, 0.1, 0.3) * on
		d:ring(face * CFrame.new(0, -0.03 * r, 0), edge * 1.31, edge * 0.15, RED, 0.62 * red)
		d:ring(face * CFrame.new(0, -0.02 * r, 0), edge * 1.36, edge * 0.05, REDS[2], 0.95 * red)
		Ten.rays(d, at, r * 1.12, 2.4 * U, 16, seed, h * 1.7, 0.13 * U, 1 - Ease.at(h, 1.2, 1.8))
		Ten.rays(d, at, r * 1.12, 2.0 * U, 7, seed + 3, h * 1.7 + 0.3, 0.13 * U, 1 - Ease.at(h, 1.2, 1.8), REDS)
	end
	-- the wave over the ground, white with a wavy edge, then red
	local wave = Ease.at(h, 0.03, 1.15)
	if wave < 1 then
		X.crown(d, floor, (2.4 + 12 * Ease.outCubic(wave)) * U, (3.7 - 2.2 * wave) * U, (1 - wave) ^ 0.7, seed, t)
		X.flood(d, floor, (4 + 9 * Ease.outCubic(wave)) * U, (1 - wave) ^ 1.6)
	end
	X.shock(d, floor + UP * 0.1, Ease.at(h, 0.5, 1.95), 3.5 * U, 15 * U, 0.8 * U, RED)
	X.shock(d, floor + UP * 0.08, Ease.at(h, 0.6, 2.0), 2.4 * U, 11 * U, 0.2 * U)
	-- everything that fell in is thrown out
	X.hurl(d, at, h - 0.12, { n = 40, size = 1.5 * U, speed = 10.5 * U, up = 8 * U, seed = seed, life = 2.1, fall = 13 * U, floor = f.Position.Y })
	X.rubble(d, at, h - 0.1, { n = 34, size = 0.55 * U, speed = 11 * U, up = 9 * U, seed = seed + 11, life = 2.0, fall = 13 * U, floor = f.Position.Y })
	if h < 0.3 then
		d:emit("dust", floor + UP, Vector3.new(26, 2, 26), 4.4, 3, Ten.DUST)
	elseif h < 3.6 then
		d:emit("mist", floor + UP * 1.6, Vector3.new(40, 1.4, 40), 4, 1.1 * (1 - Ease.at(h, 1.6, 3.6)), Ten.DUST)
	end
end

-- What it does to them: they lean, lose the ground, go round the hole and fall in. When it bursts, it throws them back to where they were.
-- A boss is too heavy: it hangs there and shakes
local function swallowed(t: number, c: any, at: CFrame, foe: any): CFrame?
	if foe.kind == "barrier" or t < OVER or t > DONE then
		return nil
	end
	local id = (foe.id or 1) % 23
	local a, b = Ease.rand(id * 3 + 1), Ease.rand(id * 7 + 2)
	local f = base(c)
	local own: Vector3 = at.Position
	local axis = Vector3.new(f.X, own.Y, f.Z)
	local far = own - axis
	if far.Magnitude > 48 then
		return nil
	end
	local heavy = foe.boss or (foe.rig and (foe.rig.height or 0) > 9)
	local lean = Ease.smooth(Ease.at(t, 2.9 + 0.4 * a, 3.9 + 0.4 * a))
	-- For the one whose scene it is, nobody stands between the camera and the one it looks at: whoever does floats a little aside
	local clear = if c.mine == false then 0 else 1 - Ease.smooth(Ease.at(t, 12.5, DONE))
	local eye = shot(t, c)
	local function aside(p: Vector3): Vector3
		local way = Vector3.new(f.X - eye.X, 0, f.Z - eye.Z)
		local long = way.Magnitude
		way = way.Unit
		local off = Vector3.new(p.X - eye.X, 0, p.Z - eye.Z)
		local along = off:Dot(way)
		if along > long - 1 or along < -6 then
			return p
		end
		local right = Vector3.new(-way.Z, 0, way.X)
		local wide = off:Dot(right)
		local want = 3.4 + 2.1 * U * math.max(0, along) / long
		local most = want * 1.8
		if math.abs(wide) >= most then
			return p
		end
		return p + right * ((if wide < 0 then -1 else 1) * (want + math.abs(wide) * (most - want) / most) - wide) * clear
	end
	if heavy then
		if t > HIT + 0.8 then
			return nil
		end
		local up = 5.5 * lean * (1 - Ease.inCubic(Ease.at(t, HIT, HIT + 0.24)))
		local back = lean * (1 - Ease.at(t, HIT + 0.1, HIT + 0.7))
		return X.hang(at, up + 0.4 * sin(t * 2.2) * back, axis, 0.1 * back, -14 * back, (4 * sin(t * 3.1) + 1.4 * sin(t * 37)) * back)
	end
	if t < HIT then
		if t > FACE then
			return at - UP * 300 -- it is in there
		end
		local top = hole(t, c)
		local up = Ease.smooth(Ease.at(t, 3.4 + 0.5 * a, 5.2 + 0.4 * a)) * (5 + 3 * b)
		local go = Ease.inCubic(Ease.at(t, 4.9 + 0.5 * b, 6.5 + 0.5 * a))
		local turn = CFrame.Angles(0, 2.4 * Ease.inQuad(Ease.at(t, 4.4, 7)), 0)
		local spot = aside(axis + turn:VectorToWorldSpace(far) * (1 - go) + UP * (up * (1 - go) + (top.Y - own.Y - 2.4) * go))
		local roll = CFrame.Angles(rad(-32) * lean + go * (4 + 3 * a), go * 3 * b, rad(18 * sin(t * 1.7 + id)) * lean)
		return CFrame.new(spot) * turn * roll * at.Rotation
	end
	local x = Ease.at(t, HIT + 0.14, HIT + 0.95 + 0.35 * a)
	if x >= 1 then
		return if clear > 0 then CFrame.new(aside(own)) * at.Rotation else nil
	end
	local from = f.Position + UP * 5.4 * U
	local p = from:Lerp(aside(own), Ease.outQuad(x)) + UP * 9 * sin(math.pi * x) * (0.6 + 0.7 * b)
	return CFrame.new(p) * CFrame.Angles((1 - x) * (7 + 4 * a), (1 - x) * 3, (1 - x) * 5 * b) * at.Rotation
end

Deadweight["deadweight.ultimate"] = {
	hit = HIT,
	length = DONE,
	blows = { 0, 0.35 },
	scene = {
		beast = function(_: number, c: any): (CFrame, number)
			return base(c), U
		end,
		camera = shot,
		dim = function(t: number): number
			return 0.4 * Ease.at(t, 0, 0.5) * (1 - 0.6 * Ease.at(t, HIT, HIT + 0.3)) * (1 - Ease.at(t, 12, DONE))
		end,
	},
	draw = centre,
	foes = swallowed,
	stay = 12,
	-- the floor never came back in one piece: slabs all over it, red light in the cracks, and small stones that still do not fall down
	after = function(d: D, t: number, c: any, depth: any)
		local f = base(c)
		local floor = f.Position + UP * 0.12
		local long = if depth then depth.after else 12
		local r = if depth then depth.radius else 26
		local seed = (c.seed or 1) % 40
		local gone = Ease.inCubic(Ease.at(t, long - 0.9, long))
		X.field(d, floor, 1.7 * U, r, Ease.outCubic(Ease.at(t, 0.7, 1.5)) * (1 - gone), { n = 84, size = 1.7 * U, seed = seed })
		local beat = 0.75 + 0.25 * sin(t * 3)
		Ten.roots(d, floor + UP * 0.06, r, 11, Ease.outCubic(Ease.at(t, 0.3, 1.1)), 0.11 * U, (1 - gone) * beat, seed)
		X.lift(d, floor, r * 0.9, t, { n = 20, size = 0.34 * U, high = 4 * U, up = Ease.at(t, 1.6, 4) * (1 - gone), seed = seed + 4 })
		X.drift(d, floor, r * 0.9, t, { n = 10, high = 3.4 * U, w = 0.05 * U, seed = seed, alpha = 0.6 * Ease.at(t, 2, 4) * (1 - gone), speed = 0.4 })
		d:light(floor + UP * 4, RED, r, 0.5 * (1 - gone) * beat)
	end,
	cues = {
		{ 0.02, "sound", "deadweight.growl" }, { 0.02, "sound", "deadweight.orb" }, { 0.3, "vignette", 0.5, "000000" }, { HANDS, "shake", 0.25 },
		{ OVER, "sound", "deadweight.tear" }, { 2.74, "shake", 0.6 }, { 2.74, "haze", 0.3 }, { 3.3, "sound", "deadweight.hole" }, { 3.6, "shake", 0.4 }, { 4.4, "shake", 0.35 }, { 5.6, "shake", 0.3 },
		{ SHUT, "sound", "deadweight.shut" }, { SHUT, "impact", 0.07 }, { SHUT, "stop", 0.1 }, { SHUT, "shake", 0.5 },
		{ HIT - 0.22, "sound", "hush" }, { "hit", "sound", "deadweight.burst" }, { "hit", "impact", 0.1 }, { "hit", "stop", 0.1 }, { "hit", "shake", 1 },
		{ HIT + 0.09, "flash", "light" }, { HIT + 0.35, "shake", 0.8 }, { HIT + 0.35, "haze", 0.6 }, { 10.6, "sound", "deadweight.laugh" }, { 11.9, "sound", "deadweight.rubble" },
	},
}

-- ───── as a wild one, and what it leaves ─────
Deadweight["deadweight.wild1"] = { length = crushEnd, draw = crush, cues = CRUSH }
Deadweight["deadweight.wild3"] = { length = crushEnd, draw = crush, cues = CRUSH }

-- one claw over everything in front of it
Deadweight["deadweight.wild2"] = {
	length = function(c: any): number
		return c.hit + 1.5
	end,
	draw = function(d: D, t: number, c: any)
		local h = t - c.hit
		if h < 0.02 then
			c.hand = c.bone("Chest").Position
		end
		local from: Vector3 = c.root.Position
		local at = from + X.flat(from, c.to, c.root.LookVector) * (c.attack.range or 24) * 0.46
		clawed(d, c, Vector3.new(at.X, c.to.Y, at.Z), h, 1.35, 1.5)
	end,
	cues = { { "hit", "sound", "deadweight.claw" }, { "hit", "impact", 0.05 }, { "hit", "stop", 0.05 }, { "hit", "shake", 0.7 }, { "hit", "haze", 0.3 } },
}

-- ground on which everything still weighs too much: red cracks, a ring that shrinks again and again, stones that have forgotten to fall
Deadweight["deadweight.linger"] = {
	length = function(c: any): number
		return (c.time or 8) + 0.4
	end,
	draw = function(d: D, t: number, c: any)
		local r, long = c.radius or 12, c.time or 8
		local on = Ease.outCubic(Ease.at(t, 0, 0.5)) * (1 - Ease.at(t, long - 0.5, long + 0.3))
		local floor, seed = ground(c.to, 0.14), (c.seed or 1) % 40
		Ten.roots(d, floor, r, 11, on, 0.3, on * (0.75 + 0.25 * sin(t * 4)), seed)
		d:ring(floor, r, 0.3, WHITE, 0.8 * on)
		local x = t / 0.75 % 1
		d:ring(floor + UP * 0.02, r * (1 - 0.9 * Ease.inQuad(x)), 0.5, RED, on * Ease.bump(x))
		X.lift(d, floor, r * 0.9, t, { n = 14, size = 0.9, high = 4, up = on, seed = seed })
		X.drift(d, floor, r * 0.9, t, { n = 10, high = 7, w = 0.14, seed = seed, alpha = 0.7 * on, speed = 0.5 })
	end,
	cues = { { 0, "ground", 8 } },
}

return Deadweight
