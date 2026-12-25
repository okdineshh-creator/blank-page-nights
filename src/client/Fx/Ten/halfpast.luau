--!strict
-- Halfpast in a fight. Everything it does is time: a clock hand through one enemy, in whom a clock begins to run and bursts; six hands
-- that stop the second for everyone while it walks through them; and The Long Minute, which it spends as it likes.
-- The enemies that stand still are the real ones: what you see of them is held in the middle of their step (X.stop), the fight goes on.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ten = require(ReplicatedStorage.Shared.Looks.Ten)
local Half = require(ReplicatedStorage.Shared.Looks.Ten.Halfpast)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Parent.Beasts.Steps)
local X = require(script.Parent.Tenfx)
local Ease = Kit.Ease
local rad, sin, cos = math.rad, math.sin, math.cos
type D = Kit.Draw

local UP = Vector3.yAxis
local TAU = 2 * math.pi
local hex = Color3.fromHex
local WHITE, RED, REDS, RIM = Ten.WHITE, Ten.RED, Ten.REDS, Ten.RIM
local GLASS, SEAM = hex("2C2E37"), hex("9A9CAA") -- a copy of it: black glass with grey edges
local PALE, PALE1, PALE2 = hex("E4E5EC"), hex("BFC1CC"), hex("9496A3") -- hands as large as trees: they take no light, or the evening would paint them
local U = 2.65 -- how large it stands there

local Halfpast: { [string]: any } = {}

local function ground(at: Vector3, lift: number): Vector3
	return at + UP * lift
end

-- ───── between attacks ─────
-- it swings behind them from one side to the other like a pendulum, and at both ends it lets them wait
local function swing(t: number, c: any): CFrame
	local function turn(x: number): number
		return 44 * math.clamp(1.35 * sin(x * 0.42), -1, 1)
	end
	local to = c.target()
	local at, soon = Steps.beyond(c, turn(t), 13.5), Steps.beyond(c, turn(t + 0.5), 13.5)
	local look = (soon - at) * 0.1 + Vector3.new(to.X - at.X, 0, to.Z - at.Z).Unit
	return Steps.facing(at, at + look * 9, c.home)
end
Halfpast["halfpast.fight"] = { length = 1e9, clip = "walk", move = swing }

-- ───── things made of time ─────
-- the way of an hour on a dial that lies there: twelve is where the frame looks, a in degrees from it as the hand goes
local function towards(f: CFrame, a: number): Vector3
	local way: Vector3 = f:VectorToWorldSpace(Vector3.new(sin(rad(a)), 0, -cos(rad(a))))
	return way
end

-- A clock hand as large as a tree, solid and pale: a is its broad end, b its point. flat: the way its flat side looks
local function great(d: D, a: Vector3, b: Vector3, w: number, flat: Vector3, alpha: number?)
	local long = (b - a).Magnitude
	if long < 0.4 then
		return
	end
	local f = CFrame.lookAt(a, b, flat)
	d:box(f * CFrame.new(0, 0, -long * 0.37), Vector3.new(w, w * 0.62, long * 0.74), PALE1, alpha)
	if not d.low then
		d:box(f * CFrame.new(w * 0.36, 0, -long * 0.37), Vector3.new(w * 0.32, w * 0.66, long * 0.735), PALE2, alpha)
	end
	d:box(f * CFrame.new(0, w * 0.02, -long * 0.77) * CFrame.Angles(0, rad(45), 0), Vector3.new(w * 1.9, w * 0.56, w * 1.9), PALE, alpha)
	d:box(f * CFrame.new(0, 0, -long * 0.9), Vector3.new(w * 0.5, w * 0.46, long * 0.2), PALE1, alpha)
end

-- The black glass it leaves standing where it was. { bone, wide, high, deep, x, y, z } in its own measure
type Row = { any }
local BODY: { Row } = { { "Chest", 2.34, 1.9, 1.2, 0, 0.95, 0 }, { "Head", 1.5, 1.36, 1.4, 0, 0.64, 0 }, { "Hips", 2.3, 0.3, 1.24, 0, 0.02, 0 } }
local CUFFS: { Row } = { { "Chest", 1.3, 0.09, 1.26, 0, 1.86, 0 }, { "Chest", 0.09, 1.7, 0.1, -0.7, 0.9, -0.6 }, { "Chest", 0.09, 1.7, 0.1, 0.7, 0.9, -0.6 } }
local BONES: { string } = { "Chest", "Head", "Hips", "Dial" }
for _, L in { "L", "R" } do
	for _, row in {
		{ "Leg" .. L, 1.1, 1.55, 1.14, 0, -0.76, 0 }, { "Leg" .. L .. "b", 1.16, 1.3, 1.24, 0, -0.66, 0 },
		{ "Arm" .. L, 1.0, 1.4, 1.02, 0, -0.4, 0 }, { "Arm" .. L .. "b", 1.1, 1.0, 1.12, 0, -0.5, 0 }, { "Hand" .. L, 0.96, 0.74, 0.9, 0, -0.36, 0 },
		{ "Mid" .. L, 0.72, 1.1, 0.74, 0, -0.34, 0 }, { "Mid" .. L .. "b", 0.8, 0.86, 0.8, 0, -0.44, 0 }, { "Mid" .. L .. "h", 0.7, 0.55, 0.66, 0, -0.26, 0 },
		{ "Low" .. L, 0.72, 1.1, 0.74, 0, -0.34, 0 }, { "Low" .. L .. "b", 0.8, 0.86, 0.8, 0, -0.44, 0 },
	} :: { Row } do
		table.insert(BODY, row)
		table.insert(BONES, row[1])
	end
	table.insert(CUFFS, { "Arm" .. L .. "b", 1.2, 0.12, 1.22, 0, -0.68, 0 })
	table.insert(CUFFS, { "Leg" .. L .. "b", 1.24, 0.08, 1.3, 0, -0.9, 0 })
	table.insert(CUFFS, { "Mid" .. L .. "b", 0.88, 0.1, 0.88, 0, -0.58, 0 })
end
-- its blades: how long and how wide each one is, 0 = a needle (the fan in Looks/Beasts/halfpast)
local BLADES = { { 3.75, 0 }, { 4.45, 1.7 }, { 4.6, 0 }, { 4.45, 1.55 }, { 3.95, 0 }, { 3.3, 1.3 } }
for i = 1, #BLADES do
	table.insert(BONES, "WingL" .. i)
	table.insert(BONES, "WingR" .. i)
end

type Shape = { [string]: CFrame }
local function shape(c: any): Shape
	local out: Shape = {}
	for _, name in BONES do
		out[name] = c.bone(name)
	end
	return out
end

local INK, SOLID = Ten.BLACK, Ten.SOLID
local function copy(d: D, from: Shape, alpha: number)
	if alpha < 0.03 then
		return
	end
	for i, row in BODY do
		if d.low and i > 9 then
			break
		end
		d:box(from[row[1]] * CFrame.new(row[5] * U, row[6] * U, row[7] * U), Vector3.new(row[2], row[3], row[4]) * U, GLASS, 0.9 * alpha, "neon")
	end
	if not d.low then
		for _, row in CUFFS do
			d:box(from[row[1]] * CFrame.new(row[5] * U, row[6] * U, row[7] * U), Vector3.new(row[2], row[3], row[4]) * U, SEAM, 0.9 * alpha, "neon")
		end
	end
	for i, blade in BLADES do
		for _, L in { "L", "R" } do
			local f = from["Wing" .. L .. i]
			local long, wide = blade[1] * U, blade[2] * U
			local a, m, b = f * Vector3.new(0, long * 0.22, 0), f * Vector3.new(0, long * 0.56, 0), f * Vector3.new(0, long, 0)
			if wide > 0 then
				d:lick(a, a:Lerp(m, 0.33), a:Lerp(m, 0.66), m, wide * 0.3, wide, INK, SOLID, 0.86 * alpha, "ink")
				d:lick(m, m:Lerp(b, 0.33), m:Lerp(b, 0.66), b, wide, 0, INK, SOLID, 0.86 * alpha, "ink")
			end
			if wide > 0 or not d.low then
				d:beam(a, a:Lerp(b, 0.93), 0.085 * U, SEAM, alpha, "neon")
			end
		end
	end
	d:ring(from.Dial * CFrame.Angles(rad(90), 0, 0), 3.08 * U, 0.4 * U, GLASS, 0.86 * alpha)
	d:ring(from.Dial * CFrame.Angles(rad(90), 0, 0) * CFrame.new(0, 0.03, 0), 2.7 * U, 0.07 * U, SEAM, alpha)
end

-- and what becomes of it when time goes on: splinters of black glass
local function shattered(d: D, from: Shape, h: number, seed: number, much: number)
	local chest = from.Chest.Position
	X.chips(d, chest, h, { n = math.ceil(30 * much), size = 0.62 * U, speed = 15 * U, seed = seed, life = 0.95, up = 0.8, sink = 9, color = GLASS, thin = 0.16 })
	X.chips(d, chest + UP * U, h, { n = math.ceil(14 * much), size = 0.34 * U, speed = 17 * U, seed = seed + 5, life = 0.8, up = 1, sink = 9, color = SEAM, thin = 0.3 })
end

-- ───── Clock Hand ─────
local THRUST = 0.5 -- when the hand goes through them, in its clip "attack"
local HAND = 1.5 -- seconds after the last blow until nothing is left

-- a clock that stands upright in `at`, seen by somebody who looks from `eye`, a little turned towards `way`
local function upright(at: Vector3, eye: Vector3, way: Vector3): CFrame
	local out = X.flat(at, eye) - way * 0.8
	out = Vector3.new(out.X, 0, out.Z)
	out = if out.Magnitude < 0.1 then X.flat(at, eye) else out.Unit
	return CFrame.fromMatrix(at, out:Cross(-UP), out, -UP)
end

local function pierced(d: D, t: number, c: any)
	local p, h, h2 = t / math.max(0.05, c.hit) * THRUST, t - c.hit, t - S.last(c)
	local seed = (c.seed or 1) % 40
	if h < 0.02 then
		c.mark = c.target()
	end
	local at: Vector3 = c.mark or c.to
	local heart = at + UP * 3
	local glove: CFrame = c.bone("HandR")
	local fist = (glove * CFrame.new(0, -0.5 * U, -0.2 * U)).Position
	local way = (heart - fist).Unit

	-- it comes out of the small dial at its left elbow, and is as long as it is high when it reaches its right hand
	local little = (c.bone("ArmLb") * CFrame.new(0, 0.02 * U, -0.74 * U)).Position
	if p > 0.03 and p < 0.24 then
		X.spark(d, little, 3.2 * Ease.bump(Ease.at(p, 0.03, 0.24)), RIM, 1, p * 9)
	end
	local out = Ease.outCubic(Ease.at(p, 0.1, 0.36))
	local gone = Ease.at(h, 0.36, 0.52)
	if out > 0 and gone < 1 then
		local a, b = little, little:Lerp(fist, Ease.at(p, 0.08, 0.2) * 1.2)
		if p >= 0.2 then
			-- drawn back first, then through them and four studs further, then out again
			local through = (heart - fist).Magnitude + 5
			local go = Ease.inCubic(Ease.at(p, 0.38, THRUST)) * (1 - Ease.smooth(Ease.at(h, 0.1, 0.4)))
			b = fist + way * (5 + (through - 5) * go) * (0.4 + 0.6 * out)
			a = fist - way * (9 - 5.5 * go) * out
		end
		Half.hand(d, a, b, 2.5, 1 - gone)
	end
	-- white dashes and rings along it
	if h > -0.1 and h < 0.34 then
		local side = way:Cross(UP).Unit
		local x = Ease.at(h, -0.1, 0.3)
		for i = 1, if d.low then 3 else 7 do
			local turn = i * 2.4 + seed
			local off = (side * cos(turn) + side:Cross(way) * sin(turn)) * (0.9 + 0.5 * (i % 3))
			local s = fist:Lerp(heart, 0.1 + 0.5 * x + 0.07 * (i % 4)) + off
			local e = s + way * (5 + i % 3 * 2) * (1 - x * 0.5)
			d:lick(s, s:Lerp(e, 0.33), s:Lerp(e, 0.66), e, 0.04, 0.3 * (1 - x), RIM, SOLID, 1 - x * x, "hard")
		end
	end
	if h >= 0 and h < 0.42 then
		local x = Ease.outCubic(h / 0.42)
		local f = CFrame.lookAt(heart, heart + way) * CFrame.Angles(rad(-90), 0, 0)
		for i = 0, if d.low then 0 else 2 do
			d:ring(f * CFrame.new(0, -3.4 * i, 0), (1.3 + (2.6 - 0.5 * i) * x), 0.42 * (1 - x) + 0.03, WHITE, 1 - x)
		end
		X.star(d, heart, 6.5, h / 0.2, seed, 0.6)
	end
	X.lines(d, c, h, 0.26, 0.8)
	if h < 0 then
		return
	end

	-- a clock stands in the wound, and whoever has it stands still until its hand is round
	local eye = d.eye.Position
	local face = upright(at + UP * 4.6, eye, way)
	local floor = ground(at, 0.12)
	local whole = math.max(0.05, S.last(c) - c.hit)
	if h2 < 0 then
		X.wait(c)
		local x = h / whole
		local open = Ease.at(h, 0, 0.14)
		local r = 5 * (0.5 + 0.5 * Ease.back(open))
		d:disc(face * CFrame.new(0, -0.1, 0), r * 0.94, GLASS, 0.5 * open)
		Half.clock(d, face, r, { open = open, hand = Half.tick(x * 10, 10), wide = 2.3 }, 1)
		d:ring(floor, 4.6 * Ease.outCubic(Ease.at(h, 0, 0.2)), 0.16, WHITE, 0.9)
		if x > 0.86 then
			X.spark(d, face.Position, 4 * Ease.at(x, 0.86, 1), REDS, 1, 0.4)
		end
		return
	end
	-- and then it goes to pieces, and they fly
	X.lines(d, c, h2, 0.36, 1.05)
	X.star(d, at + UP * 1.6, 11, h2 / 0.26, seed + 3, 0.24)
	X.flood(d, floor, 11, (1 - Ease.at(h2, 0, 0.44)) ^ 1.4)
	X.shock(d, floor, Ease.at(h2, 0, 0.8), 3, 24, 0.8)
	X.shock(d, floor + UP * 0.05, Ease.at(h2, 0.05, 0.95), 2, 13, 0.5, RED)
	local stay = 1 - Ease.at(h2, HAND - 0.45, HAND)
	Ten.roots(d, floor, 12, 10, Ease.outCubic(Ease.at(h2, 0.01, 0.3)), 0.3, stay, seed, GLASS)
	X.chips(d, face.Position, h2, { n = 40, size = 1.05, speed = 30, seed = seed, life = 1.25, flat = face, r = 5, sink = 1.6 })
	X.rubble(d, at + UP * 0.8, h2, { n = 14, size = 1.05, speed = 12, up = 24, seed = seed, life = 1.3, floor = at.Y })
	if h2 < 0.12 then
		d:emit("dust", floor, Vector3.new(8, 0.4, 8), 2, 1.5, Ten.DUST)
	end
end

-- the one it has pierced, and whoever stands so close that the clock stands in him too
local function pinned(t: number, c: any, at: CFrame, foe: any): CFrame?
	if foe.kind == "barrier" or foe.boss then
		return nil
	end
	local h, h2 = t - c.hit, t - S.last(c)
	local mark: Vector3 = c.mark or c.to
	if h < -0.03 or h2 >= 0 or Vector3.new(at.X - mark.X, 0, at.Z - mark.Z).Magnitude > 3.2 then
		return nil
	end
	return X.stop(c, at, foe) * CFrame.new(0, 0.7 * Ease.outCubic(Ease.at(h, 0, 0.12)), 0)
end

Halfpast["halfpast.basic"] = {
	length = function(c: any): number
		return S.last(c) + HAND
	end,
	move = Steps.behind(22, 72, 13, 0.9),
	draw = pierced,
	foes = pinned,
	cues = {
		{ 0.04, "sound", "halfpast.hand" }, { "hit", "sound", "halfpast.stick" }, { "hit", "impact", 0.05 }, { "hit", "stop", 0.05 }, { "hit", "shake", 0.45 },
		{ "hit", "sound", "halfpast.tick", after = 0.18 }, { "last", "sound", "halfpast.break" }, { "last", "impact", 0.07 }, { "last", "stop", 0.07 }, { "last", "shake", 0.75 }, { "last", "haze", 0.25 },
	},
}

-- ───── Six Arm Time Freeze ─────
-- The times of its clip "special": the clap, when it sets out, when it stands behind them, and when it lets go
local CLAP, GO, THERE, FREE = 1.1, 1.54, 2.42, 2.8
local REST = 1.85 -- seconds after the blow until nothing is left

local function reach(c: any): number
	return c.attack.radius or 12
end
-- the clip's own time, however short this fight makes it
local function before(t: number, c: any): number
	return t / math.max(0.05, c.hit) * FREE
end

-- Its way: round to the far side of them, where it claps; through the middle of them while nothing moves; and it stands beside them with
-- its back to them, its face to the one who looks
local function wander(t: number, c: any): CFrame?
	if t > c.hit + 1.35 then
		return nil
	end
	local to: Vector3, from = c.to, Steps.own(c)
	local way = c.way
	if not way then
		c.home = c.home or from
		Steps.beyond(c, 0, 1)
		local out: Vector3 = c.out
		local right = Vector3.new(-out.Z, 0, out.X)
		-- to the left of the picture, unless the wall is there
		local side = -1
		local centre: Vector3? = c.centre
		if centre then
			local a, b = to - right * 13 - centre, to + right * 13 - centre
			if Vector3.new(a.X, 0, a.Z).Magnitude > (c.arena or 48) - 5 and Vector3.new(b.X, 0, b.Z).Magnitude < Vector3.new(a.X, 0, a.Z).Magnitude then
				side = 1
			end
		end
		local start = Vector3.new(from.X - to.X, 0, from.Z - to.Z)
		local zero = math.atan2(out.Z, out.X)
		way = {
			out = out, last = to + right * 12.4 * side - out * 3.4, zero = zero, far = start.Magnitude,
			gap = (math.atan2(start.Z, start.X) - zero + math.pi) % TAU - math.pi, goal = rad(12) * side,
		}
		c.way = way
	end
	local p = math.min(before(t, c), FREE)
	local x = Ease.smooth(Ease.at(p, 0, 0.74))
	local a, far = way.zero + Ease.lerp(way.gap, way.goal, x), Ease.lerp(way.far, 13.5, x)
	local at = Vector3.new(to.X + cos(a) * far, c.root.Y, to.Z + sin(a) * far)
	local look: Vector3 = to
	if p > GO then
		local go = Ease.smooth(Ease.at(p, GO, THERE - 0.1))
		local a0, mid = at, to - way.out * 1.5
		local function on(q: number): Vector3
			return a0:Lerp(mid, q):Lerp(mid:Lerp(way.last, q), q)
		end
		at = on(go)
		local ahead = X.flat(at, on(math.min(1, go + 0.05)), X.flat(mid, way.last))
		look = at + ahead:Lerp(-way.out, Ease.smooth(Ease.at(p, THERE - 0.36, THERE))) * 9
		at = Vector3.new(at.X, c.root.Y, at.Z)
	end
	return Steps.facing(at, look, from)
end

local function freeze(d: D, t: number, c: any)
	local at: Vector3, r, seed = c.to, reach(c), (c.seed or 1) % 40
	local floor = ground(at, 0.14)
	local p, h = before(t, c), t - c.hit
	local big = r * 1.5 -- the dial on the ground
	local mine = c.move ~= false and not c.enemy
	local north = CFrame.new(floor) * (if c.way then CFrame.lookAt(Vector3.zero, -c.way.out) else CFrame.identity) -- twelve lies in front of who looks

	if h < 0 then
		local shut = Ease.at(p, CLAP, CLAP + 0.14)
		-- three rings run together under them, faster and faster
		if p < CLAP then
			local x = Ease.at(p, 0.1, CLAP)
			for i = 1, 3 do
				local own = (x * (1 + 2 * x) + i / 3) % 1
				d:ring(floor + UP * 0.01 * i, big * (1 - 0.72 * own), 0.1 + 0.3 * own, WHITE, Ease.bump(own) * Ease.at(p, 0.1, 0.4))
			end
			return
		end
		X.wait(c)
		local hands = (c.bone("HandL").Position + c.bone("HandR").Position) / 2
		local now = p - CLAP
		-- the clap: the world turns white from there, and dark again through a second circle
		X.lens(d, c, hands, 11, Ease.inQuad(Ease.at(now, 0.02, 0.16)), Ease.inQuad(Ease.at(now, 0.3, 0.46)), at.Y + 0.1)
		X.star(d, hands, 8, now / 0.2, seed, 0.8)
		X.lines(d, c, now, 0.42, 1.1, nil, now > 0.12)
		-- the great dial, written in one stroke, with three hands that do not move
		Half.clock(d, north, big, { open = shut, hand = 0.13, long = 0.94, wide = 0.8 }, 1)
		local lie = Ease.back(Ease.at(now, 0.04, 0.24))
		great(d, floor + UP * 0.3, floor + UP * 0.3 + towards(north, -56) * big * 0.78 * lie, 1.5, UP)
		great(d, floor + UP * 0.34, floor + UP * 0.34 + towards(north, 104) * big * 0.52 * lie, 1.8, UP)
		-- splinters fly up and stay where they are
		local fly = Ease.outCubic(Ease.at(now, 0, 0.3))
		Half.bits(d, CFrame.new(at), 0.4 + 0.02 * t, { n = 44, near = 2 * fly, far = r * 1.5 * fly, low = 0.6, high = 1 + 13 * fly, size = 0.5, seed = seed }, 1)
		-- its own shape stays behind when it goes
		if mine then
			if p < GO or not c.left then
				c.left = shape(c)
			end
			if p >= GO then
				copy(d, c.left, Ease.at(p, GO, GO + 0.08))
				-- the light of its blades is slower than it is
				local chest = c.bone("Chest").Position
				local trail = c.trail or {}
				c.trail = trail
				table.insert(trail, chest)
				if #trail > 9 then
					table.remove(trail, 1)
				end
				if #trail > 3 and p < THERE and not d.low then
					local tail, head = trail[1], trail[#trail]
					local m1, m2 = trail[math.ceil(#trail * 0.36)], trail[math.ceil(#trail * 0.7)]
					for i = -2, 2 do
						local off = UP * (i * 1.5 + 0.6)
						d:lick(tail + off * 1.3, m1 + off * 1.2, m2 + off * 1.1, head + off, 0, 0.34, RIM, SOLID, 0.8, "hard")
					end
				end
			end
		end
		return
	end

	-- Time goes on, and everything it has done to them happens at once
	local gone = Ease.inCubic(Ease.at(h, REST - 0.5, REST))
	X.lines(d, c, h, 0.5, 1.2)
	X.flood(d, floor, r * 1.4, (1 - Ease.at(h, 0, 0.55)) ^ 1.3)
	X.star(d, at + UP * 1.6, 20, h / 0.32, seed, 0.24)
	X.shock(d, floor, Ease.at(h, 0, 0.9), r * 0.6, r * 3.2, 1)
	X.shock(d, floor + UP * 0.04, Ease.at(h, 0.06, 1), r * 0.4, r * 1.6, 0.5, RED)
	Half.clock(d, north, big * (1 + 0.1 * Ease.outCubic(Ease.at(h, 0, 0.4))), { hand = 0.13 + 2 * Ease.outCubic(Ease.at(h, 0, 0.5)), long = 0.94, plain = true }, (1 - Ease.at(h, 0.1, 0.6)))
	Ten.roots(d, floor + UP * 0.03, r * 1.3, 12, Ease.outCubic(Ease.at(h, 0.02, 0.36)), 0.28, 1 - gone, seed)
	X.chips(d, at + UP * 3, h, { n = 46, size = 1.25, speed = 62, seed = seed, life = 1.5, up = 0.9, sink = 3 })
	if c.left then
		shattered(d, c.left, h, seed, 1)
	end
	-- each of them was struck three times on its way
	for i, one in c.hits or {} do
		if i > (if d.low then 3 else 9) then
			break
		end
		local own = t - one.t
		if own > 0 and own < 0.3 then
			local x = own / 0.3
			local mid = one.at + UP * 3
			for k = 1, 3 do
				local a = i * 1.3 + k * 1.1 + seed
				local dir = d.eye.RightVector * cos(a) + d.eye.UpVector * sin(a)
				local s, e = mid - dir * 7 * Ease.outCubic(x), mid + dir * 7 * Ease.outCubic(x)
				d:lick(s, s:Lerp(e, 0.33), s:Lerp(e, 0.66), e, 0.9 * (1 - x), 0.9 * (1 - x), RIM, Ten.ENDS, 1 - x * x, "hard")
			end
		end
		if own > 0 and own < 0.7 then
			d:ring(ground(one.at, 0.3), 1.4 + 4.4 * Ease.outCubic(own / 0.7), 0.5 * (1 - own / 0.7) + 0.05, WHITE, (1 - own / 0.7) * 0.9)
		end
	end
	X.rubble(d, at + UP, h, { n = 26, size = 1.35, speed = r * 1.4, up = 30, seed = seed, life = 1.5, floor = at.Y })
	X.field(d, floor - UP * 0.14, 1, r * 0.9, Ease.outCubic(Ease.at(h, 0.03, 0.25)) * (1 - gone), { n = 26, size = 2.2, seed = seed })
	if h < 0.14 then
		d:emit("dust", floor, Vector3.new(r * 1.6, 0.5, r * 1.6), 2.8, 2.2, Ten.DUST)
	elseif h < 1.3 then
		d:emit("mist", floor + UP * 0.8, Vector3.new(r * 1.8, 0.6, r * 1.8), 2.4, 0.9 * (1.3 - h), Ten.DUST)
	end
end

-- nobody finishes the step he has begun. A boss is only slowed down: it stands for as long as the fight holds it
local function frozen(t: number, c: any, at: CFrame, foe: any): CFrame?
	if foe.kind == "barrier" then
		return nil
	end
	local p = before(t, c)
	if p < CLAP or p >= FREE or foe.boss and p > CLAP + 0.4 then
		return nil
	end
	if Vector3.new(at.X - c.to.X, 0, at.Z - c.to.Z).Magnitude > reach(c) + 2.5 then
		return nil
	end
	return X.stop(c, at, foe)
end

-- everything before the blow is counted back from it, so that a fight in a hurry keeps the order
local HELD = CLAP - FREE
local FREEZE = {
	{ 0.05, "sound", "halfpast.tick" }, { "hit", "sound", "halfpast.freeze", after = HELD }, { "hit", "impact", 0.07, after = HELD }, { "hit", "shake", 0.55, after = HELD },
	{ "hit", "still", -HELD - 0.12, after = HELD + 0.12 }, { "hit", "sound", "hush", after = -0.24 },
	{ "hit", "still", 0 }, { "hit", "sound", "halfpast.strike" }, { "hit", "impact", 0.09 }, { "hit", "stop", 0.08 }, { "hit", "shake", 1 }, { "hit", "flash", "light", after = 0.08 }, { "hit", "haze", 0.5 },
}
local function freezeEnd(c: any): number
	return c.hit + REST
end
Halfpast["halfpast.special"] = { length = freezeEnd, move = wander, draw = freeze, foes = frozen, cues = FREEZE }

-- ───── The Long Minute ─────
-- Times of the scene, in seconds: each is a cut of the camera, a stop or a blow. Its clip "ultimate" knows the same ones
local CRUSH, WIDE, STOP, WALK, FACE, HIT, RAIN, LAST, CALM, POP, DONE = 1.5, 1.68, 3.7, 4.4, 6.6, 7.6, 8.05, 9.0, 9.75, 10.5, 11.2
local DIAL = 13 -- how large the dial on the ground is, in its own measure

-- The places it is at while nobody else moves: { when it leaves, when it arrives, place on the ground, where it looks }. It looks for
-- enemies: one to its right, one to its left, one in front, and stands close behind them; without enemies it takes the usual places
type Stop = { go: number, on: number, at: Vector3, look: Vector3 }
local function places(c: any): { Stop }
	if c.places then
		return c.places
	end
	local f = X.base(c)
	-- where they stand, seen from it: x to its right, z in front of it, in its own measure
	local seen: { Vector3 } = {}
	for _, one in c.stopped or {} do
		local p = f:PointToObjectSpace(one.at.Position) / U
		p = Vector3.new(p.X, 0, -p.Z)
		if p.Z > -1 and p.Z < 7 and math.abs(p.X) < 7.5 then
			table.insert(seen, p)
		end
	end
	local function best(score: (Vector3) -> number, spare: Vector3): Vector3
		local out, most = spare, -math.huge
		for _, p in seen do
			local own = score(p)
			if own > most then
				out, most = p, own
			end
		end
		return out
	end
	local right = best(function(p) return p.X end, Vector3.new(3.4, 0, 1.6))
	local left = best(function(p) return -p.X end, Vector3.new(-3.6, 0, 1.4))
	local near = best(function(p) return p.Z - 0.3 * math.abs(p.X + 2) end, Vector3.new(-2.4, 0, 3.4))
	local function beside(p: Vector3, x0: number, x1: number, z0: number, z1: number, back: number): Vector3
		return Vector3.new(math.clamp(p.X, x0, x1), 0, math.clamp(p.Z - back, z0, z1))
	end
	local a = beside(right, 2.6, 4.6, 0.2, 2.4, 2)
	local b = beside(left, -4.8, -2.8, -0.6, 1.6, 2)
	local e = beside(near, -3.4, -1.6, 2.2, 4, -2)
	local g = beside(right, 1.4, 3, 1, 2.6, 1.6)
	c.places = {
		{ go = WALK + 0.04, on = WALK + 0.2, at = a, look = right }, { go = 4.72, on = 4.86, at = Vector3.new(-0.9, 0, -1.6), look = Vector3.new(0, 0, 5) },
		{ go = 5.1, on = 5.24, at = b, look = left }, { go = 5.42, on = 5.56, at = e, look = e + Vector3.new(0.4, 0, -4) },
		{ go = 5.92, on = 6.08, at = g, look = Vector3.new(0, 0, 9) }, { go = 6.46, on = FACE, at = Vector3.zero, look = Vector3.new(0, 0, 9) },
	} :: { Stop }
	return c.places
end

-- where it is, in the world
local function self(t: number, c: any): CFrame
	local f = X.base(c)
	if t < WALK or t > FACE then
		return f
	end
	local at: Vector3, look: Vector3 = Vector3.zero, Vector3.new(0, 0, 9)
	for _, stop in places(c) do
		if t < stop.go then
			break
		end
		local x = Ease.smooth(Ease.at(t, stop.go, stop.on))
		at = at:Lerp(stop.at, x) :: Vector3
		look = look:Lerp(stop.look, Ease.at(t, stop.on - 0.06, stop.on)) :: Vector3
	end
	local spot = (f * CFrame.new(at.X * U, 0, -at.Z * U)).Position
	return Steps.facing(spot, (f * CFrame.new(look.X * U, 0, -look.Z * U)).Position, f)
end

-- The camera. Places are seen from its feet, in heights of its own: x to its right (left in the picture), y up, z in front of it
local function shot(t: number, c: any): (Vector3, Vector3, number, number)
	local f = X.base(c)
	local at, see = X.film(c, f, U)
	if t < WIDE then
		-- close and low: a small clock over its hand
		local x = Ease.smooth(Ease.at(t, 0, CRUSH))
		local jolt = Ease.bump(Ease.at(t, CRUSH, WIDE))
		return see(at(1.1 - 0.3 * x, 3.1 + 1.1 * x, 9.8 - 2.6 * x - 0.5 * jolt), at(0.8, 4.5 + 0.6 * x, 0), 50, -3 + 3 * x)
	elseif t < STOP then
		-- far away on the ground, behind them: a dial under their feet, another one in the sky
		local x = Ease.smooth(Ease.at(t, WIDE, 3.4))
		return see(at(0.6 - 0.6 * x, 1.7 + 2.9 * x, 16.8 - 0.8 * x), at(0, 4.6 - 0.6 * x, 0), 74, 0)
	elseif t < FACE then
		-- nothing moves but it, and the camera, slowly
		local x = Ease.smooth(Ease.at(t, STOP, 5.0))
		local turn = rad(-14 * Ease.smooth(Ease.at(t, 4.5, FACE)))
		local far = 16 - 3.4 * x
		return see(at(-sin(turn) * far, 4.6 - 0.3 * x, cos(turn) * far), at(-0.3 * x, 3.9, 0.6 * x), 74 - 8 * x, 0)
	elseif t < HIT then
		-- it looks at you, and shuts its eyes
		local x = Ease.smooth(Ease.at(t, FACE, HIT))
		local head = f:PointToObjectSpace((c.bone("Head") * CFrame.new(0, 0.55 * U, 0)).Position) / U
		return see(at(0.45 - 0.5 * x, 5.1 - 0.35 * x, 7.6 - 1.6 * x), at(0.3 - 0.1 * x, 4.75 + 0.1 * (head.Y - 5.4), 0), 46, 5 * x)
	elseif t < CALM then
		-- from above: everything it has done happens now
		local x = Ease.at(t, HIT, LAST)
		local out = Ease.outCubic(Ease.at(t, LAST, LAST + 0.5))
		return see(at(0.8 - 0.8 * x, 9.6 - 0.4 * x + 0.8 * out, 15.6 + 0.5 * out), at(0, 2.4, 0.6), 76, 0)
	end
	-- and then nothing: between two of the hands that stick in the ground
	local x = Ease.smooth(Ease.at(t, CALM, DONE))
	local turn, far = rad(16 - 3 * x), 9.4 - 1.1 * x
	return see(at(sin(turn) * far, 2.5 + 0.4 * x, cos(turn) * far), at(-0.1, 4.0 + 0.1 * x, 0), 66, 0)
end

-- the twelve hands that stick in the ground: which hour comes when. The one in front of it first
local HOURS = { 12, 4, 3, 2, 5, 9, 8, 10, 6, 7, 1, 11 }
local function stuck(i: number): number
	return RAIN + 0.066 * (i - 1)
end
local function hour(f: CFrame, i: number, r: number): Vector3
	return f.Position + towards(f, HOURS[i] * 30) * r * U
end
local function standing(d: D, f: CFrame, i: number, x: number, alpha: number?, much: number?)
	local foot = hour(f, i, 7.6)
	local out = X.flat(f.Position, foot)
	local lean = out * (0.5 + 0.7 * Ease.rand(i * 3)) + X.round(i * 2.1) * 0.5
	local long = (6.6 + 1.2 * Ease.rand(i * 5)) * U * (much or 1)
	local dir = (UP * 5 + lean).Unit
	local point = foot - dir * 0.4 * U + dir * (26 * U) * (1 - x)
	great(d, point + dir * long, point, 0.52 * U, out, alpha)
end

-- the wheels round the place: { degrees from behind it, how far, how high, how large }. None stands before the camera
local GEARS = { { 25, 13.4, 3.8, 2.3 }, { -28, 13, 4.4, 1.9 }, { 52, 13, 4.2, 2.7 }, { -56, 12.6, 4.8, 2.5 }, { 3, 14.6, 5.8, 2.1 }, { 82, 12.4, 5.2, 2.6 }, { -86, 12.6, 5.4, 2.8 } }
local ROOM, STONE = hex("4C4D58"), hex("1B1C22") -- the grey of the air and the ground of the scene, so that something black stands out

local function minute(d: D, t: number, c: any)
	local f = X.base(c)
	local floor = f.Position + UP * 0.14
	local seed = (c.seed or 1) % 40
	local h, h2 = t - HIT, t - LAST
	local chest = f.Position + UP * 4 * U
	local own = self(t, c)

	-- light on it from the front, the world behind it goes dark
	d:light((own * CFrame.new(-2.4 * U, 5.2 * U, -5.5 * U)).Position, WHITE, 16 * U, 6.5 * Ease.at(t, 0, 0.3) * (1 - Ease.at(t, DONE - 0.4, DONE)))
	local dark = Ease.smooth(Ease.at(t, 0.1, 0.7)) * (1 - Ease.smooth(Ease.at(t, 10.4, DONE)))
	X.veil(d, c, chest, 13 * U, 0.93 * dark, ROOM)
	X.floor(d, c, floor - UP * 0.06, 64, STONE, 0.86 * dark)

	-- ── a small clock over its hand, twice ──
	local first = Ease.at(t, 0.06, 0.4)
	local glove: CFrame = c.bone("HandR")
	local palm = (glove * CFrame.new(0, -0.6 * U, 0)).Position
	local late = Ease.at(t, 9.85, 10.15)
	if t < CRUSH and first > 0 or t > CALM and late > 0 and t < POP then
		local open = if t < CRUSH then first else late
		local spot = palm + UP * 0.95 * U - (d.eye.Position - palm).Unit * 0.35 * U
		local face = CFrame.lookAt(spot, d.eye.Position) * CFrame.Angles(rad(90), 0, 0) -- its y looks at the camera, and its -z up
		face = face * CFrame.Angles(0, math.pi, 0)
		Half.clock(d, face, 0.95 * U * Ease.back(open), { open = open, hand = Half.tick(t * 5, 12), wide = 1.2 }, 1)
	end
	for _, when in { CRUSH, POP } do
		local x = t - when
		if x >= 0 and x < 1 then
			local great1 = when == CRUSH
			X.star(d, palm + UP * 0.8 * U, (if great1 then 3.6 else 1.5) * U, x / 0.24, seed, 1)
			X.chips(d, palm + UP * 0.8 * U, x, { n = if great1 then 34 else 22, size = 0.2 * U, speed = 6 * U, seed = seed, life = 1, up = 1, sink = 2.4 })
			if great1 then
				X.lines(d, c, x, 0.3, 1, Vector2.new(-0.5, 0.1))
			end
		end
	end
	if t < WIDE then
		return
	end

	-- ── the great clock: one in the ground, one in the sky, wheels all round ──
	local stands = t >= STOP and h < 0
	local clockTime = if stands then STOP else t
	local write = Ease.at(t, 1.8, 2.9)
	local fade = 1 - Ease.at(h2, 0, 0.12)
	-- the red hand stops on twelve, right in front of it
	local sweep = 0.38 + 0.62 * Ease.smooth(Ease.at(clockTime, 2, STOP)) + 0.9 * Ease.outCubic(Ease.at(h, 0.06, 1.2))
	local north = CFrame.new(floor) * f.Rotation
	if fade > 0 then
		Half.clock(d, north, DIAL * U, { open = write, hand = sweep, long = 0.98, wide = 0.75 }, fade)
		d:beam(floor + UP * 0.06, floor + UP * 0.06 + towards(f, sweep * 360) * DIAL * U * 0.98, 0.2 * U, RED, Ease.at(t, 2, 2.4) * fade, "neon")
		-- the hand that counts the hours: pale, and as long as two men
		local slow = -78 + 34 * Ease.at(clockTime, 2.4, STOP)
		local grow = Ease.back(Ease.at(t, 2.5, 2.9))
		if grow > 0 then
			great(d, floor + UP * 0.4, floor + UP * 0.4 + towards(f, slow) * 5.4 * U * grow, 0.62 * U, UP, fade)
		end
		local sky = CFrame.new(f.Position + UP * 14.5 * U) * f.Rotation * CFrame.Angles(math.pi, 0, 0)
		Half.clock(d, sky, 11 * U, { open = Ease.at(t, 2.0, 2.8), hand = -sweep, wide = 0.7, plain = d.low }, 0.75 * fade * (1 - Ease.at(h, 0, 0.3)))
	end
	for i, g in GEARS do
		if d.low and i > 4 or h2 > 0.04 then
			break
		end
		local up = Ease.back(Ease.at(t, 2.1 + 0.09 * i, 2.8 + 0.09 * i))
		if up > 0.01 then
			local a = rad(g[1])
			local y = g[3] * up - g[4] * 1.3 * (1 - up)
			local spot = f * CFrame.new(sin(a) * g[2] * U, y * U, cos(a) * g[2] * U)
			-- each looks at the middle, a little up, and they turn against each other
			local turn = (clockTime * 0.9 + (if h > 0 then 6 * Ease.outCubic(Ease.at(h, 0, 1.2)) else 0)) * (if i % 2 == 0 then 1 else -1)
			local face = CFrame.lookAt(spot.Position, f.Position + UP * 4 * U) * CFrame.Angles(rad(90), 0, 0) * CFrame.Angles(0, turn, 0)
			Half.wheel(d, face, g[4] * U, 0.9 * U)
		end
	end

	-- ── stop ──
	if t >= STOP and h < 0 then
		X.wait(c)
		local now = t - STOP
		local hands = (c.bone("HandL").Position + c.bone("HandR").Position) / 2
		if now < 0.9 then
			X.star(d, hands, 3 * U, now / 0.18, seed, 0.8)
			X.lens(d, c, f.Position + UP * 3.6 * U, 15 * U, Ease.inQuad(Ease.at(now, 0.04, 0.2)), Ease.inQuad(Ease.at(now, 0.44, 0.62)), f.Position.Y + 0.1)
			X.lines(d, c, now, 0.5, 1.2, nil, true)
		end
		local fly = Ease.outCubic(Ease.at(now, 0, 0.4))
		Half.bits(d, CFrame.new(f.Position), 0.4 + 0.02 * t, { n = 70, near = 2 * U * fly, far = 11 * U * fly, low = 1, high = 1 + 9 * U * fly, size = 0.2 * U, seed = seed }, 1)
	end
	-- its copies: one wherever it has stood
	local list = c.copies
	if t >= STOP and t < LAST then
		if not list then
			list = {}
			c.copies = list
		end
		if h < 0 then
			for i, stop in places(c) do
				if i > (if d.low then 2 else 5) then
					break
				end
				if t < stop.go and (i == 1 or t >= places(c)[i - 1].on) and (i > 1 or t > STOP + 0.2) then
					list[i] = shape(c) -- it is still here
				elseif list[i] and t >= stop.go then
					-- none of them stands in the way of the last picture, where it looks at you
					copy(d, list[i], Ease.at(t, stop.go, stop.go + 0.06) * (1 - Ease.at(t, FACE - 0.06, FACE)))
				end
			end
		else
			for i, from in list do
				shattered(d, from, h, seed + i * 3, if d.low then 0.5 else 0.8)
			end
		end
	end
	if h < 0 then
		return
	end

	-- ── time goes on: whatever it has done to each of them happens now ──
	X.lines(d, c, h, 0.55, 1.25)
	X.flood(d, floor, 10 * U, (1 - Ease.at(h, 0, 0.5)) ^ 1.4)
	X.shock(d, floor, Ease.at(h, 0, 1), 3 * U, 14 * U, 0.4 * U)
	for i, one in c.stopped and c.marks or {} do
		if i > (if d.low then 4 else 9) then
			break
		end
		local after = h - 0.03 * (i % 4)
		X.star(d, one + UP * 2, 3.2 * U, after / 0.34, seed + i, 0.4)
		local x = Ease.at(after, 0, 1.15)
		if x > 0 and x < 1 then
			local r = (0.8 + 3.6 * Ease.outCubic(x)) * U
			d:ring(ground(one, 0.2 + 0.01 * i), r, 0.16 * U * (1 - x) + 0.05, WHITE, 1 - x * x)
			d:ring(ground(one, 0.19 + 0.01 * i), r, r * 0.4, WHITE, 0.26 * (1 - x))
		end
		if after < 1.4 then
			X.rubble(d, one + UP, after, { n = 7, size = 0.42 * U, speed = 5 * U, up = 10 * U, seed = seed + i * 7, life = 1.4, floor = f.Position.Y })
		end
	end
	-- red cracks run out of the middle
	local rest = 1 - Ease.at(t, DONE - 0.3, DONE)
	Ten.roots(d, floor + UP * 0.05, 8.4 * U, 13, Ease.outCubic(Ease.at(h, 0.05, 0.9)), 0.13 * U, rest, seed)
	Ten.roots(d, floor + UP * 0.04, 6 * U, 11, Ease.outCubic(Ease.at(h, 0.2, 1.1)), 0.09 * U, rest, seed + 20)
	X.field(d, f.Position, 0.8 * U, (if h2 > 0 then 10 else 6) * U, Ease.outCubic(Ease.at(h, 0.05, 0.4)), { n = if h2 > 0 then 60 else 34, size = 1.05 * U, seed = seed })

	-- ── twelve hands fall out of the sky, one for every hour ──
	for i = 1, #HOURS do
		local x = Ease.at(t, stuck(i) - 0.16, stuck(i))
		if x > 0 then
			standing(d, f, i, Ease.inQuad(x))
			local since = t - stuck(i)
			local foot = hour(f, i, 7.6)
			if since >= 0 and since < 0.6 then
				if since < 0.2 then
					X.star(d, foot + UP * 0.3 * U, 1.7 * U, since / 0.2, seed + i, 0.3)
				end
				local k = since / 0.6
				d:ring(ground(foot, 0.24), (0.4 + 2.6 * Ease.outCubic(k)) * U, 0.12 * U * (1 - k) + 0.04, WHITE, 1 - k * k)
			end
		end
	end

	-- ── the last blow: a pillar of light out of the sky, and the clock breaks ──
	local fall = Ease.at(t, LAST - 0.07, LAST)
	if fall > 0 and h2 < 0.75 then
		local thin = 1 - Ease.inQuad(Ease.at(h2, 0.16, 0.75))
		local high = 60 * U
		local wide = (0.6 + 2.8 * Ease.outCubic(Ease.at(h2, 0, 0.12))) * thin * U
		local bottom = high * (1 - fall)
		d:post(CFrame.new(f.Position + UP * (bottom + high / 2)), wide, high, Color3.new(1, 1, 1), 1)
		d:post(CFrame.new(f.Position + UP * (bottom + high / 2)), wide * 1.5, high, WHITE, 0.3 * thin)
		d:post(CFrame.new(f.Position + UP * (bottom + high / 2)), wide * 2.2, high, WHITE, 0.14 * thin)
		X.glow(d, chest - d.eye.LookVector * 2 * U, 6 * U, thin)
	end
	if h2 >= 0 then
		X.lines(d, c, h2, 0.5, 1.3)
		X.star(d, chest, 9 * U, h2 / 0.34, seed + 2, 0.5)
		local wave = Ease.at(h2, 0.03, 1)
		if wave < 1 then
			X.crown(d, floor, (3 + 13 * Ease.outCubic(wave)) * U, (3.4 - 2.2 * wave) * U, (1 - wave) ^ 0.7, seed, t)
		end
		X.shock(d, floor + UP * 0.1, Ease.at(h2, 0.14, 1.3), 2.6 * U, 12 * U, 0.7 * U, RED)
		X.flood(d, floor, 11 * U, (1 - Ease.at(h2, 0, 0.7)) ^ 1.5)
		-- the numbers, the ring and the ground fly
		X.chips(d, floor + UP, h2, { n = 80, size = 0.5 * U, speed = 26 * U, seed = seed, life = 2.1, flat = CFrame.new(floor + UP * U), r = DIAL * U * 0.8, sink = 3 })
		X.hurl(d, f.Position + UP * U, h2, { n = 44, size = 1.2 * U, speed = 10 * U, up = 8 * U, seed = seed, life = 1.7, fall = 13 * U, floor = f.Position.Y })
		if h2 < 0.3 then
			d:emit("dust", floor + UP, Vector3.new(26, 2, 26), 4, 2.6, Ten.DUST)
		elseif h2 < 1.9 then
			d:emit("mist", floor + UP * 1.4, Vector3.new(34, 1.2, 34), 3.4, 0.9 * (1.9 - h2), Ten.DUST)
		end
		-- what is left of it hangs in the air for a while
		Half.bits(d, CFrame.new(f.Position), t, { n = 44, near = 2 * U, far = 10 * U, low = 1, high = 7 * U, size = 0.17 * U, seed = seed + 3, spin = 0.03, drift = 0.4 }, Ease.at(h2, 0.5, 1) * rest)
	end
end

-- What it does to them. They run at it until the second stops, in the middle of a step; they stand; and with the blow the fight has them back
local function caught(t: number, c: any, at: CFrame, foe: any): CFrame?
	if foe.kind == "barrier" then
		return nil
	end
	local f = X.base(c)
	-- close to it, and at the end, nobody stands before the camera
	local close = t < WIDE or t > CALM
	if close then
		return X.aside(c, at, shot(t, c), f.Position, U)
	elseif t > HIT + 0.6 then
		return nil
	end
	local far = Vector3.new(f.X - at.X, 0, f.Z - at.Z)
	if far.Magnitude > 46 then
		return nil
	end
	local rig = foe.rig
	local heavy = foe.boss or (rig and (rig.height or 0) > 9)
	local ran = c.ran
	if not ran then
		ran = {}
		c.ran, c.marks = ran, {}
	end
	if t >= HIT then
		if ran[foe] == "walk" then -- back in the hands of the fight
			ran[foe] = "done"
			if rig and rig.play then
				rig:play("idle")
			end
		end
		return nil
	end
	if heavy then
		if t < STOP then
			return nil
		end
		local still = X.stop(c, at, foe)
		return if t > FACE then X.aside(c, still, shot(t, c), f.Position, U) else still
	end
	if not ran[foe] then
		ran[foe] = "walk"
		if rig and rig.play then
			rig:play("walk")
		end
	end
	-- nobody comes nearer than an arm of it, or walks through it
	local id = (foe.id or 1) % 11
	local way = math.max(0, math.min(9, far.Magnitude - 7.5)) * (0.7 + 0.3 * Ease.rand(id))
	local go = Ease.at(t, WIDE, STOP)
	local to = if far.Magnitude < 0.5 then at.LookVector else far.Unit
	local spot = at.Position + to * way * go
	local placed = CFrame.lookAt(spot, spot + to)
	if t < STOP then
		return placed
	end
	if not (c.stopped and c.stopped[foe]) then
		table.insert(c.marks, at.Position)
	end
	local still = X.stop(c, placed, foe)
	return if t > FACE then X.aside(c, still, shot(t, c), f.Position, U) else still
end

Halfpast["halfpast.ultimate"] = {
	hit = HIT,
	length = DONE,
	blows = { 0, LAST - HIT },
	scene = {
		beast = function(t: number, c: any): (CFrame, number)
			return self(t, c), U
		end,
		camera = shot,
		cut = true, -- the last shot looks at it from the front
		dim = function(t: number): number
			return 0.25 * Ease.at(t, 0, 0.5) * (1 - Ease.at(t, 10.3, DONE))
		end,
	},
	draw = minute,
	foes = caught,
	stay = 12,
	-- the clock is broken for good: its hands stand in the ground, one after the other goes out, and splinters hang in the air
	after = function(d: D, t: number, c: any, depth: any)
		local f = X.base(c)
		local floor = f.Position + UP * 0.12
		local long = if depth then depth.after else 12
		local r = if depth then depth.radius else 26
		local seed = (c.seed or 1) % 40
		local since = t - (DONE - HIT) -- the scene draws all of this itself while it is on
		if since < 0 and c.mine ~= false then
			return
		end
		local gone = Ease.inCubic(Ease.at(t, long - 0.9, long))
		local on = Ease.at(t, 1.5, 1.9)
		X.field(d, f.Position, 0.8 * U, r, on * (1 - gone), { n = 60, size = 1.05 * U, seed = seed })
		Ten.roots(d, floor + UP * 0.06, r * 0.86, 13, on, 0.13 * U, (1 - gone) * (0.75 + 0.25 * sin(t * 3)), seed)
		for i = 1, #HOURS do
			local x = Ease.at(t, long - 5 + i * 0.36, long - 4.5 + i * 0.36)
			if x < 1 and t > 0.45 + 0.066 * i then
				standing(d, f, i, 1, 1 - x, 1 - 0.2 * x)
			end
		end
		Half.bits(d, CFrame.new(f.Position), t, { n = 26, near = 2 * U, far = r * 0.8, low = 1, high = 5 * U, size = 0.17 * U, seed = seed + 3, spin = 0.03, drift = 0.4 }, on * (1 - gone))
		d:light(floor + UP * 4, RED, r, 0.4 * (1 - gone))
	end,
	cues = {
		{ 0.02, "sound", "halfpast.growl" }, { 0.1, "sound", "halfpast.tock" }, { 0.1, "still", DONE - 0.2, 0.55 }, { 0.3, "vignette", 0.5, "000000" }, { 0.5, "sound", "halfpast.tick" }, { 1.0, "sound", "halfpast.tock" },
		{ CRUSH, "sound", "halfpast.break" }, { CRUSH, "impact", 0.05 }, { CRUSH, "stop", 0.06 }, { CRUSH, "shake", 0.5 },
		{ 1.85, "sound", "halfpast.dial" }, { 2.2, "shake", 0.3 }, { 2.4, "sound", "halfpast.tick" }, { 2.8, "sound", "halfpast.tock" }, { 3.1, "sound", "halfpast.tick" }, { 3.35, "sound", "halfpast.tock" }, { 3.55, "sound", "halfpast.tick" },
		{ STOP, "sound", "halfpast.freeze" }, { STOP + 0.02, "sound", "time.stop" }, { STOP, "impact", 0.09 }, { STOP, "stop", 0.08 }, { STOP, "shake", 0.8 },
		{ 4.46, "sound", "halfpast.hand" }, { 5.12, "sound", "halfpast.hand" }, { 5.95, "sound", "halfpast.hand" }, { 7.05, "sound", "halfpast.tick" },
		{ HIT - 0.05, "sound", "time.go" }, { "hit", "sound", "halfpast.strike" }, { "hit", "impact", 0.1 }, { "hit", "stop", 0.1 }, { "hit", "shake", 1 }, { HIT + 0.09, "flash", "light" }, { HIT + 0.1, "haze", 0.5 },
		{ RAIN, "sound", "halfpast.stick" }, { RAIN, "shake", 0.4 }, { RAIN + 0.2, "sound", "halfpast.stick" }, { RAIN + 0.2, "shake", 0.3 }, { RAIN + 0.4, "sound", "halfpast.stick" }, { RAIN + 0.4, "shake", 0.3 }, { RAIN + 0.6, "sound", "halfpast.stick" }, { RAIN + 0.6, "shake", 0.35 },
		{ LAST - 0.22, "sound", "hush" }, { LAST, "sound", "halfpast.break" }, { LAST, "sound", "halfpast.strike" }, { LAST, "impact", 0.11 }, { LAST, "stop", 0.1 }, { LAST, "shake", 1 }, { LAST + 0.1, "flash", "light" }, { LAST + 0.35, "haze", 0.6 },
		{ POP, "sound", "halfpast.stick" }, { POP + 0.15, "sound", "halfpast.tick" },
	},
}

-- ───── as a wild one, and what it leaves ─────
Halfpast["halfpast.wild1"] = { length = freezeEnd, draw = freeze, cues = FREEZE }
Halfpast["halfpast.wild3"] = { length = freezeEnd, draw = freeze, cues = FREEZE }

-- one hand along the ground, through everyone in its line
Halfpast["halfpast.wild2"] = {
	length = function(c: any): number
		return c.hit + 1.1
	end,
	draw = function(d: D, t: number, c: any)
		local p, h = t / math.max(0.05, c.hit) * THRUST, t - c.hit
		local from: Vector3 = c.root.Position
		local way = X.flat(from, c.to, c.root.LookVector)
		local long = c.attack.range or 26
		local fist = (c.bone("HandR") * CFrame.new(0, -0.5 * U, -0.2 * U)).Position
		local far = Vector3.new(from.X, c.to.Y + 1.6, from.Z) + way * long
		local out, gone = Ease.outCubic(Ease.at(p, 0.1, 0.36)), Ease.at(h, 0.4, 0.6)
		if out > 0 and gone < 1 then
			local go = Ease.inCubic(Ease.at(p, 0.38, THRUST))
			local dir = (far - fist).Unit
			Half.hand(d, fist - dir * 6 * out, fist + dir * (4 + ((far - fist).Magnitude - 4) * go) * out, 2.6, 1 - gone)
		end
		if h >= 0 then
			for i = 0, 4 do
				local x = Ease.at(h, 0.04 * i, 0.04 * i + 0.6)
				if x > 0 and x < 1 then
					local at = from + way * long * (0.24 + 0.17 * i)
					d:ring(Vector3.new(at.X, c.to.Y + 0.2, at.Z), 1 + 3.4 * Ease.outCubic(x), 0.4 * (1 - x) + 0.05, WHITE, 1 - x * x)
				end
			end
			X.star(d, far, 7, h / 0.22, (c.seed or 1) % 40, 0.4)
			X.chips(d, far, h, { n = 22, size = 0.9, speed = 28, seed = (c.seed or 1) % 40, life = 1, sink = 4 })
		end
	end,
	cues = { { "hit", "sound", "halfpast.tock", after = -0.7 }, { "hit", "sound", "halfpast.tick", after = -0.35 }, { "hit", "sound", "halfpast.stick" }, { "hit", "impact", 0.05 }, { "hit", "stop", 0.05 }, { "hit", "shake", 0.6 }, { "hit", "haze", 0.25 } },
}

-- Ground on which the time has stopped: a dial whose hand jumps once a second and hurts with every jump
Halfpast["halfpast.linger"] = {
	length = function(c: any): number
		return (c.time or 8) + 0.4
	end,
	draw = function(d: D, t: number, c: any)
		local r, long = c.radius or 12, c.time or 8
		local on = Ease.outCubic(Ease.at(t, 0, 0.5)) * (1 - Ease.at(t, long - 0.5, long + 0.3))
		local floor, seed = ground(c.to, 0.14), (c.seed or 1) % 40
		Half.clock(d, CFrame.new(floor), r, { open = Ease.at(t, 0, 0.4), hand = Half.tick(t, 12), wide = 0.9, long = 0.94 }, on)
		local x = t % 1
		d:ring(floor + UP * 0.03, r * (0.2 + 0.78 * Ease.outCubic(x)), 0.5 * (1 - x) + 0.05, RED, on * (1 - x))
		Half.bits(d, CFrame.new(c.to), t, { n = 16, near = 2, far = r * 0.9, low = 0.6, high = 5, size = 0.4, seed = seed, drift = 0.3 }, on)
	end,
	cues = { { 0, "ground", 8 } },
}

return Halfpast
