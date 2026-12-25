--!strict
-- Veilstalker, Rare: its attacks in the fight and its ultimate. It never runs at anybody. The mist closes, and when it opens again the
-- blow is already done: from behind, along the whole yard in one step, and in No Way Back between two blinks of your own eyes.
-- Its hand has four fingers, so everything it does leaves four marks.
-- See archdrake.luau for how a file like this is read, Steps.luau for the ways of walking, Shapes.luau for the shapes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local G = require(script.Parent.Grimfx)
local Ease = Kit.Ease
type D = Kit.Draw

local hex = Color3.fromHex
local PALE, LIGHT, VIOLET, DEEP = hex("E4D4FA"), hex("B48CF5"), hex("8240E0"), hex("3A1B70")
local INK, NIGHT, TREE = hex("0B0813"), hex("171126"), hex("0E0A17")
local UP = Vector3.new(0, 1, 0)
local TAU = 2 * math.pi
local MIST: { Color3 } = { hex("6B56A0"), hex("3D2F60"), hex("1E1633"), hex("0C0916") }
local INKY: { Color3 } = { hex("0C0916"), hex("0F0B1B"), hex("171126"), hex("231A3B") }
local BANK: { Color3 } = { hex("0C0916"), hex("231A3B"), hex("43346A"), hex("5C4A8C") }
local FOG: { Color3 } = { hex("2A2044"), hex("5D4C88"), hex("8373B4"), hex("5D4C88") }
local THREAD: { Color3 } = { hex("8240E0"), hex("3D2F60"), hex("171126") }
local GLOW: { Color3 } = { hex("2A2044"), hex("66548F"), hex("66548F"), hex("2A2044") }
local RISE, HANG, ROUND = { 0.2, 0.95, 0.7, 0 }, { 0.9, 0.7, 0 }, { 0, 0.9, 0.9, 0 }
local BLOW: G.Blow = { hot = PALE, light = LIGHT, main = VIOLET, deep = DEEP, points = 7, sparks = 12 }
local SMALL: G.Blow = { hot = PALE, light = LIGHT, main = VIOLET, deep = DEEP, points = 5, sparks = 6, dust = false }

local Veil: { [string]: any } = {}

-- a piece of mist that stands up out of the floor, in a ring. r: how wide the ring is, lean: 1 it closes over whoever stands inside,
-- lit: there is light behind it
local function bank(d: D, floor: Vector3, t: number, on: number, r: number, high: number, n: number, seed: number, lean: number?, lit: boolean?)
	if on <= 0.02 then
		return
	end
	for i = 1, n do
		local e = Ease.rand(i * 3.1 + seed)
		local a = i / n * TAU + seed + 0.22 * math.sin(t * 1.5 + i * 2)
		local out, side = Vector3.new(math.cos(a), 0, math.sin(a)), Vector3.new(-math.sin(a), 0, math.cos(a))
		local foot = floor + out * r * (0.8 + 0.35 * e)
		local h = high * (0.6 + 0.6 * e) * on
		local over = out * -r * (lean or 0) * on
		local a1, b1, b2, a2 = foot, foot + UP * h * 0.4 + side * r * 0.24, foot + UP * h * 0.76 - side * r * 0.1 + over * 0.4, foot + UP * h + side * r * 0.3 + over
		if lit then
			d:lick(a1, b1, b2, a2, r * 1.1, r * 0.3, FOG, RISE, 0.55 * on, "soft")
		else
			d:lick(a1, b1, b2, a2, r * 1.7, r * 0.3, INKY, RISE, on, "dark")
			if i % 2 == 0 and not d.low then
				d:lick(a1 + side * 0.3, b1 + side * 0.5, b2 + side * 0.3, a2, r * 0.4, r * 0.08, THREAD, RISE, 0.55 * on, "soft")
			end
		end
	end
	d:emit("mist", CFrame.new(floor + UP * high * 0.16), Vector3.new(r * 1.9, high * 0.3, r * 1.9), 0.7 + r * 0.32, 2.2 * on, MIST)
end

-- one mark of one finger, from a to b, through whatever was there. hot: how much it glows. fray: threads of mist fall out of it.
-- hole: 1 it has opened, and behind it is nothing
local function tear(d: D, a: Vector3, b: Vector3, wide: number, hot: number, alpha: number, fray: number?, seed: number?, hole: number?)
	local way = b - a
	local long = way.Magnitude
	if alpha <= 0.02 or wide < 0.02 or long < 0.3 then
		return
	end
	local mid = a:Lerp(b, 0.5)
	local near = (d.eye.Position - mid).Unit
	local cf = CFrame.lookAt(mid, b)
	d:ball(cf, Vector3.new(wide * 2.1, wide * 2.1, long), INK, alpha)
	d:ball(cf + near * wide * 0.8, Vector3.new(wide * 1.2, wide * 1.2, long * 0.95), DEEP:Lerp(VIOLET, 0.35 + 0.65 * hot), alpha)
	local k = hole or 0
	d:ball(cf + near * wide * 1.25, Vector3.new(wide * (0.45 + 0.42 * k), wide * (0.45 + 0.42 * k), long * (0.84 + 0.05 * k)), VIOLET:Lerp(PALE, 0.25 + 0.65 * hot):Lerp(INK, k), alpha)
	if k > 0.3 then
		d:ball(cf + near * wide * 1.7 + UP * wide * 0.36, Vector3.new(wide * 0.12, wide * 0.12, long * 0.74), LIGHT, alpha * k)
	end
	if fray and fray > 0.05 and not d.low then
		for i = 1, 4 do
			local from = a:Lerp(b, 0.14 + 0.18 * i + 0.08 * Ease.rand(i + (seed or 0)))
			local drop = fray * (0.6 + 0.6 * Ease.rand(i * 3 + (seed or 0)))
			d:lick(from, from - UP * drop * 0.4 + way.Unit * drop * 0.1, from - UP * drop * 0.75 + way.Unit * drop * 0.28, from - UP * drop + way.Unit * drop * 0.2, wide * 1.7, wide * 0.3, THREAD, HANG, alpha * 0.9, "dark")
		end
	end
end

-- the whole hand, across them, turned toward the one who looks. lean: degrees
local function rake(d: D, at: Vector3, h: number, long: number, lean: number)
	if h < 0 or h > 0.85 then
		return
	end
	local eye: CFrame = d.eye
	local turn = math.rad(lean)
	local down = eye.UpVector * -math.cos(turn) + eye.RightVector * math.sin(turn)
	local across = eye.RightVector * math.cos(turn) + eye.UpVector * math.sin(turn)
	local mid = at - eye.LookVector * 2.4
	for i = 1, 4 do
		local own = h - 0.016 * (i - 1)
		if own > 0 then
			local off = (i - 2.5) * long * 0.17
			local reach = long * (if i == 1 or i == 4 then 0.8 else 1)
			local go, gone = Ease.outCubic(math.min(1, own / 0.09)), Ease.at(own, 0.3, 0.8)
			local top = mid + across * off * 0.8 - down * reach * 0.5
			local tip = mid + across * off * 1.2 + down * reach * (go - 0.5)
			tear(d, top, tip, long * 0.04 * (1 - gone) * (1 + 0.6 * Ease.at(own, 0.1, 0.3)), 1 - Ease.at(own, 0.06, 0.4), 1 - gone ^ 2, 2.6 * Ease.at(own, 0.1, 0.5), i, Ease.at(own, 0.12, 0.26))
		end
	end
end

-- four furrows in the floor. mid: their middle, they run along its z. on: 0 to 1 how far they have come, hot: how much they glow
local function furrows(d: D, mid: CFrame, long: number, gap: number, on: number, hot: number, alpha: number, wide: number)
	if on <= 0.02 or alpha <= 0.02 then
		return
	end
	for i = 1, 4 do
		local mine = long * (if i == 1 or i == 4 then 0.78 else 1)
		local cf = mid * CFrame.new((i - 2.5) * gap, 0, mine * 0.5 * (1 - on)) * CFrame.Angles(0, (2.5 - i) * 0.03, 0)
		d:ball(cf * CFrame.new(0, 0.03, 0), Vector3.new(wide * 2.3, 0.14, mine * on), INK, alpha)
		d:ball(cf * CFrame.new(0, 0.1, 0), Vector3.new(wide * 0.85, 0.12, mine * on * 0.94), DEEP:Lerp(LIGHT, hot), alpha)
		for k = 1, if d.low then 0 else 4 do
			local far = 0.12 + 0.18 * k + 0.05 * math.sin(i * 2.3 + k)
			if far < on then
				local side = if (i + k) % 2 == 0 then 1 else -1
				local one = cf * CFrame.new(side * wide * 0.8, 0.05, mine * (0.5 * on - far)) * CFrame.Angles(0, side * (0.5 + 0.2 * Ease.rand(i + k * 3)), 0)
				d:ball(one, Vector3.new(wide * 0.5, 0.12, wide * (3.4 + 2 * Ease.rand(i * 3 + k))), INK, alpha)
			end
		end
	end
end

-- ───── between attacks: it keeps to the edge of what you can see ─────
Veil["veilstalker.fight"] = {
	length = 1e9,
	clip = "run",
	move = G.prowl({ beat = 2.9, near = 11, far = 18, wide = 118 }),
}

-- ───── Out of the Mist: it goes down into the floor here, and stands up behind them ─────
local UNDER = CFrame.new(0, -34, 0)
local function rear(c: any): (Vector3, CFrame)
	local home: CFrame = c.home or c.root
	local spot = Steps.beyond(c, 16, 4.6)
	return spot, Steps.facing(spot, c.target(), home)
end
Veil["veilstalker.basic"] = {
	length = function(c: any): number
		return c.hit + 1.05
	end,
	move = function(t: number, c: any): CFrame?
		local home: CFrame = c.home or c.root
		local go = c.hit * 0.56
		if t < c.hit * 0.3 then
			return home * CFrame.new(0, -7 * Ease.inCubic(Ease.at(t, 0.02, c.hit * 0.3)), 0)
		elseif t < go then
			return home * UNDER
		elseif t < c.hit + 0.5 then
			local _, cf = rear(c)
			return cf * CFrame.new(0, -6 * (1 - Ease.outCubic(Ease.at(t, go, c.hit * 0.9))) - 9 * Ease.inCubic(Ease.at(t, c.hit + 0.34, c.hit + 0.5)), 0)
		end
		return if t < c.hit + 0.58 then home * CFrame.new(0, -9, 0) else nil
	end,
	draw = function(d: D, t: number, c: any)
		local home: CFrame = c.home or c.root
		local here = S.ground(c, home.Position, 0).Position
		local spot = rear(c)
		local there: Vector3 = S.ground(c, spot, 0).Position
		local at: Vector3 = S.chest(c.target())
		bank(d, here, t, Steps.span(t, 0, c.hit * 0.24, c.hit * 0.4, c.hit * 0.9), 2.2, 7.5, if d.low then 3 else 7, 1, 0.5)
		-- it runs along the floor, round them
		local run = Ease.at(t, c.hit * 0.24, c.hit * 0.66)
		if run > 0 and run < 1 then
			local way = there - here
			local across = Vector3.new(-way.Z, 0, way.X) * 0.3
			local function on(x: number): Vector3
				local y = math.clamp(x, 0, 1)
				return here:Lerp(there, y) + across * math.sin(y * math.pi) + UP * 0.7
			end
			d:lick(on(run - 0.5), on(run - 0.32), on(run - 0.16), on(run), 0.5, 3.4, BANK, RISE, 1, "dark")
			d:emit("mist", CFrame.new(on(run)), Vector3.new(2.6, 1, 2.6), 1.3, 4, MIST)
		end
		bank(d, there, t, Steps.span(t, c.hit * 0.5, c.hit * 0.82, c.hit + 0.3, c.hit + 0.8), 3, 8, if d.low then 4 else 9, 4, -0.3)
		local h = t - c.hit
		rake(d, at, h, 8.8, 38)
		G.blow(d, c, at, (at - spot).Unit, h, 4, SMALL, 3)
		if h >= 0 and h < 0.9 then
			S.scraps(d, at, h, { n = if d.low then 4 else 10, seed = 5, speed = 13, up = 7, size = 0.6, life = 0.85, color = INK, color2 = BANK[3] })
			d:light(at + UP, VIOLET, 14, 1.1 * (1 - Ease.at(h, 0.1, 0.5)))
		end
	end,
	cues = { { 0.02, "sound", "veilstalker.mist" }, { "hit", "sound", "veilstalker.claw" }, { "hit", "sound", "veilstalker.growl" }, { "hit", "shake", 0.3 }, { "hit", "burst" }, { "last", "split", 0.24 } },
}

-- ───── One Long Step: from one end of the yard to the other, and nobody saw the way between ─────
-- the lane: where it begins on the floor, where it goes, how long it is
local function lane(c: any): (Vector3, Vector3, number)
	local range = c.attack.range or 40
	if not c.laneDir then
		local dir = Steps.toward(c, c.to)
		c.laneFrom, c.laneDir = c.root.Position, dir
	end
	return c.laneFrom, c.laneDir, range
end
local OPEN = 0.4 -- the marks hang in the air for this long. Then they open
local function step(d: D, t: number, c: any)
	local from, dir, long = lane(c)
	local wide = c.attack.radius or 7
	local across = Vector3.new(-dir.Z, 0, dir.X)
	local floor: Vector3 = S.ground(c, from, 0).Position
	local h = t - c.hit
	-- two walls of mist, and nothing between them but the way to it
	local warm = Ease.at(t, 0.04, c.hit * 0.9)
	local apart = Ease.outCubic(Ease.at(h, OPEN, OPEN + 0.5))
	local shut = Ease.inCubic(Ease.at(h, -0.12, 0.02)) - Ease.at(h, 0.1, OPEN)
	local n = if d.low then 3 else 8
	for i = 1, n do
		for side = -1, 1, 2 do
			local e = Ease.rand(i * 3.7 + side)
			local far = (i - 0.5 + 0.4 * (e - 0.5)) / n
			local x = Ease.at(warm, far * 0.5, far * 0.5 + 0.45) * (1 - apart)
			if x > 0.02 then
				local foot = floor + dir * long * far + across * side * wide * (0.95 + 0.25 * e - 0.45 * shut + 0.8 * apart)
				local high = (4.6 + 4 * e) * x
				local lean = across * -side * wide * (0.12 + 0.4 * shut)
				local along = dir * (1.6 * math.sin(t * 1.7 + i * 2))
				d:lick(foot, foot + UP * high * 0.4 + along, foot + UP * high * 0.8 + lean * 0.5 - along * 0.6, foot + UP * high + lean, long / n * 1.15, 1.2, BANK, RISE, 0.95 * x, "dark")
			end
		end
	end
	d:emit("mist", CFrame.lookAt(floor + dir * long * 0.5 + UP * 0.7, floor + dir * long + UP * 0.7), Vector3.new(wide * 1.7, 0.8, long), 1.8, 3 * warm * (1 - apart), MIST)
	if h < 0 then
		return
	end
	-- four lines from end to end
	local go = Ease.outCubic(math.min(1, h / 0.08))
	local open = Ease.outCubic(Ease.at(h, OPEN, OPEN + 0.14))
	local gone = Ease.at(h, OPEN + 0.16, OPEN + 0.62)
	for i = 1, 4 do
		local side, up = (i - 2.5) * wide * 0.3, 5.6 - 1.15 * i
		local a = floor + across * side + UP * (up + 0.8) + dir * 1
		local b = a + dir * (long - 1) * go - UP * 0.8 * go
		tear(d, a, b, (0.13 + 0.62 * open) * (1 - gone), 1 - 0.5 * gone, 1 - gone ^ 2, 3.4 * open, i, open)
	end
	furrows(d, CFrame.lookAt(floor + dir * long * 0.5, floor + dir * long), long, wide * 0.36, go, 0.75 * (1 - Ease.at(h, 0.5, 1.2)), 1 - Ease.at(h, 1, 1.4), 0.34)
	local at: Vector3 = S.chest(c.to)
	G.blow(d, c, at, dir, h, 6, BLOW, 3)
	d:light(at + UP * 2, LIGHT, 26, 1.2 * (1 - Ease.at(h, 0.05, 0.3)) + 1.3 * open * (1 - gone))
	-- and then the air notices
	local b = h - OPEN
	if b >= 0 then
		for i = 1, if d.low then 2 else 4 do
			local spot = floor + dir * long * (0.16 + 0.2 * i) + UP * 3
			G.blow(d, c, spot, UP, b - 0.03 * i, 3.6, SMALL, i + 6)
			S.scraps(d, spot, b - 0.03 * i, { n = if d.low then 4 else 8, seed = i * 3, speed = 15, up = 8, size = 0.7, life = 0.9, color = INK, color2 = BANK[3] })
		end
	end
end
local function stepEnd(c: any): number
	return c.hit + 1.45
end
Veil["veilstalker.special"] = {
	length = stepEnd,
	move = function(t: number, c: any): CFrame?
		local from, dir, long = lane(c)
		local home: CFrame = c.home or c.root
		local h = t - c.hit
		if h < -0.03 then
			local own: CFrame = Steps.own(c)
			local spot = Vector3.new(from.X, home.Y, from.Z) + dir * 3
			local at = own.Position:Lerp(spot, Ease.smooth(Ease.at(t, 0, c.hit * 0.5)))
			return Steps.facing(at, spot + dir * 60, home)
		elseif h < 1.0 then
			local at = Vector3.new(from.X, home.Y, from.Z) + dir * (long - 4 + 4 * Ease.outCubic(Ease.at(h, -0.03, 0.4)))
			return Steps.facing(at, at + dir * 60, home) * CFrame.new(0, -9 * Ease.inCubic(Ease.at(h, 0.82, 1)), 0)
		end
		return if h < 1.08 then home * CFrame.new(0, -9, 0) else nil
	end,
	draw = step,
	cues = {
		{ 0.04, "sound", "veilstalker.mist" }, { 0.4, "sound", "veilstalker.breath" }, { "hit", "sound", "veilstalker.claw" }, { "hit", "shake", 0.5 }, { "hit", "stop", 0.05 }, { "hit", "split", 0.5 },
		{ "last", "sound", "veilstalker.antlers" },
	},
}

-- ───── No Way Back ─────
-- 0.0 a wood, and at the end of the path something stands. You blink: it is nearer. You blink: it is here, and it lifts its veil. You blink:
-- it is gone. 1.6 the blow came from the front and it stands behind you. 2.02 what it cut open falls apart
local HIT, APART, OVER = 1.6, 2.02, 2.8
local BLINK = { 0.49, 0.93, 1.38 }
local GIANT = 3
local TREES = {}
for i = 1, 22 do
	-- two rows along the path first, then the wood round them
	local side = if i % 2 == 0 then 1 else -1
	if i <= 10 then
		local k = math.ceil(i / 2)
		TREES[i] = { side * (12 + 2.4 * Ease.rand(i * 2.7)), 8 + 8.6 * k + 3 * Ease.rand(i), 27 + 9 * Ease.rand(i * 4.1), i }
	else
		local a = (i - 10) / 12 * TAU + 0.3
		local r = 30 + 15 * Ease.rand(i * 5.3)
		TREES[i] = { math.sin(a) * r, math.cos(a) * r, 26 + 12 * Ease.rand(i * 4.1), i }
	end
end
local function tree(d: D, foot: CFrame, high: number, seed: number)
	d:cone(foot, high * 0.062, high, TREE, 1)
	for k = 1, if d.low then 2 else 5 do
		local up = 0.34 + 0.12 * k
		local arm = foot * CFrame.new(0, high * up, 0) * CFrame.Angles(0, k * 2.4 + seed, 0) * CFrame.Angles(0, 0, math.rad(-46 - 12 * Ease.rand(k + seed)))
		local long = high * (0.36 - 0.04 * k)
		d:cone(arm, high * 0.026, long, TREE, 1)
		if k <= 3 and not d.low then
			d:cone(arm * CFrame.new(0, long * 0.5, 0) * CFrame.Angles(0, 0, math.rad(40)), high * 0.016, long * 0.55, TREE, 1)
		end
	end
end
local function wood(d: D, t: number, c: any)
	local place = c.realm
	if not place then
		return
	end
	local Realm = Kit.Realm
	if place.open > 0.05 then
		local spot, reach = Realm.blot(place, place.open)
		d:post(CFrame.new(spot + UP * 0.1), math.max(1, reach * 2 - 5), 0.24, hex("1C1628"), 1, "slate")
	end
	local eye, stage = d.eye.Position, Steps.stage(c)
	-- fog with a light somewhere behind it, low, all the way round
	for i = 0, 3 do
		local a = i * 90
		local function spot(turn: number): Vector3
			return Realm.edge(place, a + turn, 13, 3).Position
		end
		d:lick(spot(-60), spot(-20), spot(20), spot(60), 52, 52, GLOW, ROUND, 0.9 * place.sky, "soft")
	end
	for i, one in TREES do
		if not d.low or i % 2 == 1 or i <= 6 then
			local foot = place.at * CFrame.new(one[1], -0.4, one[2])
			-- once it has struck we look at all of it from the side, and no tree stands in between
			local free = if t > HIT - 0.06 then stage:PointToObjectSpace(foot.Position).X > 5 else (foot.Position - eye).Magnitude > 15
			if free then
				tree(d, foot, one[3] * place.sky, one[4])
			end
		end
	end
	for i = 0, 3 do
		d:emit("mist", Realm.edge(place, i * 90 + 45, 5, 12), Vector3.new(44, 7, 6), 7, 1.1 * place.sky, MIST)
	end
	d:emit("mist", place.at * CFrame.new(0, 1, 22), Vector3.new(20, 1.4, 44), 4, 1.6 * place.sky, MIST)
end

local function body(t: number, c: any): (CFrame, number)
	local f = Steps.stage(c)
	if t < BLINK[1] then
		return f * CFrame.new(0, 0, 41), 2.5
	elseif t < BLINK[2] then
		return f * CFrame.new(1.5, 0, 23), 2.5
	elseif t < BLINK[3] then
		return f * CFrame.new(0, 0, 13.5), GIANT
	elseif t < HIT - 0.05 then
		return f * CFrame.new(0, -90, 13), GIANT
	end
	local x = Ease.outCubic(Ease.at(t, HIT - 0.05, HIT + 0.34))
	return f * CFrame.new(0, 0, 8 - 25 * x), GIANT
end

local function camera(t: number, c: any): (Vector3, Vector3, number, number?)
	local f = Steps.stage(c)
	local function at(x: number, y: number, z: number): Vector3
		return (f * CFrame.new(x, y, z)).Position
	end
	if t < BLINK[1] then
		local x = Ease.at(t, 0, BLINK[1])
		return at(3.4 - 0.6 * x, 3.6, -14 + 2 * x), at(0, 11.5, 40), 50, math.rad(-1.5)
	elseif t < BLINK[2] then
		local x = Ease.at(t, BLINK[1], BLINK[2])
		return at(-6.5 + 0.6 * x, 3.2, -11 + 1.4 * x), at(1, 13, 23), 62, math.rad(5)
	elseif t < BLINK[3] then
		-- right under it
		local x = Ease.outCubic(Ease.at(t, 1.12, 1.3))
		return at(6.4 - 0.8 * x, 2.2, -11.5 + 1.6 * x), at(0, 13.4 + 1.6 * x, 9), 82 - 6 * x, math.rad(-7 + 3 * x)
	elseif t < HIT - 0.05 then
		-- nobody
		local x = Ease.at(t, BLINK[3], HIT)
		return at(-20, 13 + 1.5 * x, -21), at(0, 2.5, 1), 56, math.rad(4)
	end
	local x, y = Ease.outCubic(Ease.at(t, HIT - 0.05, APART)), Ease.smooth(Ease.at(t, APART, OVER))
	return at(-41 - 3 * x - 7 * y, 8.5 + 1.5 * x + 4 * y, -7 - 2 * y), at(0, 10 + 1 * y, -5), 66 + 3 * y, math.rad(-5 + 5 * x)
end

-- your own eyes. shut: 0 open, 1 closed
local function lids(d: D, shut: number)
	if shut <= 0.01 then
		return
	end
	local half = 1.7
	for side = -1, 1, 2 do
		d:box(d.eye * CFrame.new(0, side * half * (2 - shut), -1.5), Vector3.new(9, half * 2, 0.05), Color3.new(0, 0, 0), 1, "smooth")
	end
end

local function noWay(d: D, t: number, c: any)
	local f = Steps.stage(c)
	local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
	local yaw = CFrame.new(mid) * f.Rotation
	local function at(x: number, y: number, z: number): Vector3
		return (yaw * CFrame.new(x, y, z)).Position
	end
	local closed = 0
	for _, when in BLINK do
		closed = math.max(closed, 1 - math.max(0, math.abs(t - when) - 0.02) / 0.05)
	end
	lids(d, Ease.smooth(closed))
	if t < BLINK[3] then
		-- a little light on it from the front, so that it is more than a shape
		local z = if t < BLINK[1] then 41 elseif t < BLINK[2] then 23 else 13.5
		local high = if t < BLINK[2] then 17 else 15
		d:light(at(-7, high, z - 13), LIGHT, 38, if t < BLINK[1] then 1 else 1.6)
		d:light(at(9, 8, z - 9), LIGHT, 28, 1.2)
		bank(d, at(0, 0, z + 4), t, 0.9, 7, 8, if d.low then 3 else 8, 2, 0, true)
		-- it lifts the veil
		local x = Ease.at(t, 1.12, 1.2)
		if x > 0 then
			local mouth: Vector3 = c.socket("Mouth").Position
			d:light(mouth + f.LookVector * 6 - UP * 2, PALE, 30, 1.6 * x)
			for i = 1, if d.low then 3 else 8 do
				local own = (t * 2.6 + i * 0.29) % 1
				local a = i * 2.4
				local out = f.RightVector * math.cos(a) + UP * (0.6 + 0.6 * math.sin(a))
				local from = mouth + f.LookVector * 1.5 + out * 2
				d:lick(from, from + out * 4 * own + f.LookVector * 3 * own, from + out * 8 * own + f.LookVector * 6 * own, from + out * 12 * own + f.LookVector * 8 * own, 1.1, 0.2, THREAD, HANG, x * (1 - own), "dark")
			end
		end
	elseif t < HIT then
		-- the mist closes over them. That is all there is to see
		bank(d, mid, t, 0.8 + 0.2 * Ease.at(t, BLINK[3], HIT), 13 - 4.5 * Ease.at(t, BLINK[3], HIT), 10, if d.low then 7 else 18, 3, 0.4, true)
		d:light(at(-6, 11, -8), LIGHT, 34, 1)
	end
	local h = t - HIT
	if h < -0.03 then
		return
	end
	-- four marks through everything: from high up behind them down to where it stands now
	local go = Ease.outCubic(Ease.at(h, -0.03, 0.09))
	local open = Ease.outCubic(Ease.at(t, APART, APART + 0.16))
	local gone = Ease.at(t, 2.3, 2.68)
	for i = 1, 4 do
		local x = -2.4 + 1.5 * (i - 1)
		local a = at(x, 27.5 - 4.6 * i, 25 - 2 * i)
		local b = a:Lerp(at(x * 0.6, 15.5 - 3.6 * i, -25 + 1.5 * i), go)
		tear(d, a, b, (0.42 + 1.15 * open) * (1 - gone), 1 - 0.35 * Ease.at(h, 0.1, 0.5) + 0.3 * open, 1 - gone ^ 2, 9 * open, i, open)
	end
	furrows(d, yaw * CFrame.new(0, 0.28, 0), 46, 4.2, go, 0.9 - 0.4 * Ease.at(h, 0.3, 1.1), 1, 0.85)
	d:light(at(-13, 15, 5), LIGHT, 46, 1.5 * (1 - gone))
	d:light(at(-15, 12, -19), LIGHT, 38, 1.4)
	d:light(at(-6, 7, -24), VIOLET, 30, 1)
	if h >= 0 then
		G.blow(d, c, mid + UP * 4, -f.LookVector, h, 11, BLOW, 4)
		S.wave(d, CFrame.new(mid + UP * 0.7), Ease.at(h, 0, 0.45), 5, 38, 3.4, LIGHT, 0.9, DEEP)
		G.rubble(d, mid, h, 14, 1.7, 30, 5, VIOLET)
		d:emit("mist", CFrame.new(mid + UP * 5), Vector3.new(16, 8, 34), 4, 5 * (1 - Ease.at(h, 0.05, 0.4)), MIST)
	end
	-- and it falls apart
	local z = t - APART
	if z >= 0 then
		S.wave(d, CFrame.new(mid + UP * 0.9), Ease.at(z, 0, 0.5), 6, 44, 3.6, PALE, 0.8, VIOLET)
		for i = 1, if d.low then 3 else 7 do
			local spot = at(-1, 14 - 1.4 * i + 3 * Ease.rand(i), 22 - 6 * i)
			G.blow(d, c, spot, UP, z - 0.022 * i, 6.5, SMALL, i + 6)
			S.scraps(d, spot, z - 0.022 * i, { n = if d.low then 4 else 9, seed = i * 3, speed = 24, up = 9, size = 1.5, life = 1, color = INK, color2 = BANK[3] })
		end
		G.rubble(d, mid, z, 12, 1.8, 32, 9, VIOLET)
	end
end

Veil["veilstalker.ultimate"] = {
	hit = HIT,
	length = OVER,
	blows = { 0 },
	scene = {
		realm = { sky = { "57477F", "31264F", "1B152E", "0E0B19" }, floor = { "1C1628" }, rim = "8A6CC8", things = wood },
		beast = body,
		camera = camera,
		dim = function(t: number): number
			return math.max(0.42 * Ease.at(t, 0, 0.1) * (1 - Ease.at(t, 0.44, 0.6)), 0.08 * (1 - Ease.at(t, HIT - 0.1, HIT)))
		end,
		tint = function(t: number): (Color3, number)
			return hex("6A4CB0"), 0.06 * (1 - Ease.at(t, 2.3, OVER))
		end,
	},
	draw = noWay,
	stay = 5,
	-- the four marks stay in the floor, and the mist climbs out of them
	after = function(d: D, t: number, c: any, depth: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		local yaw = CFrame.new(mid) * f.Rotation
		local long = if depth then depth.after else 5
		local r = if depth then depth.radius else 16
		local on = Ease.at(t, 0.05, 0.4) * (1 - Ease.at(t, long - 1, long))
		if on <= 0.02 then
			return
		end
		furrows(d, yaw * CFrame.new(0, 0.06, 0), r * 2, r * 0.3, 1, 0.5 + 0.2 * math.sin(t * 2.2), on, 0.6)
		for i = 1, if d.low then 3 else 9 do
			local own = t * 0.5 + i * 0.37
			local x, seed = own % 1, i * 3 + math.floor(own) * 5
			local foot = (yaw * CFrame.new(((i - 1) % 4 - 1.5) * r * 0.3, 0.1, r * (1.5 * Ease.rand(seed) - 0.75))).Position
			local high = 4 + 3 * Ease.rand(seed + 1)
			local drift = f.RightVector * (1.4 * math.sin(t + i))
			d:lick(foot, foot + UP * high * 0.4 * x + drift * 0.3, foot + UP * high * 0.8 * x + drift, foot + UP * high * 1.3 * x + drift * 0.6, 2.4, 0.4, BANK, RISE, math.sin(x * math.pi) * on, "dark")
		end
		d:emit("mist", CFrame.new(mid + UP * 0.6), Vector3.new(r * 1.7, 0.8, r * 1.7), 2.4, 2 * on, MIST)
		d:light(mid + UP * 3, VIOLET, r * 1.6, 0.8 * on)
	end,
	cues = {
		{ 0.0, "sound", "veilstalker.night" }, { 0.04, "vignette", 0.7, "0C0916" }, { 0.1, "sound", "veilstalker.breath" }, { BLINK[1], "sound", "any.dark" }, { BLINK[1] + 0.05, "sound", "veilstalker.step" }, { BLINK[1] + 0.04, "shake", 0.25 },
		{ BLINK[2], "sound", "any.dark" }, { BLINK[2] + 0.05, "sound", "veilstalker.step" }, { BLINK[2] + 0.04, "shake", 0.6 }, { 1.0, "sound", "veilstalker.growl" }, { 1.16, "sound", "veilstalker.cry" }, { 1.18, "shake", 0.7 }, { 1.18, "split", 0.6 },
		{ BLINK[3], "sound", "hush" }, { "hit", "sound", "veilstalker.claw" }, { "hit", "sound", "any.boom.big" }, { "hit", "sound", "hit.land.big" }, { "hit", "impact", 0.07 }, { "hit", "stop", 0.12 }, { "hit", "shake", 1.2 }, { "hit", "split", 0.9 },
		{ APART, "sound", "burst.S" }, { APART, "sound", "veilstalker.antlers" }, { APART, "shake", 0.9 }, { APART, "split", 0.7 }, { APART, "haze", 0.4 }, { 2.3, "sound", "veilstalker.mist" },
	},
}

-- what stays on the floor. c.to, c.radius, c.time
Veil["veilstalker.linger"] = {
	length = function(c: any): number
		return (c.time or 6) + 0.4
	end,
	draw = function(d: D, t: number, c: any)
		local r, long = c.radius or 12, c.time or 6
		local on = Ease.at(t, 0, 0.4) * (1 - Ease.at(t, long - 0.6, long + 0.2))
		local floor: Vector3 = S.ground(c, c.to, 0).Position
		furrows(d, CFrame.new(floor) * CFrame.Angles(0, (c.seed or 0) * 0.7, 0) * CFrame.new(0, 0.06, 0), r * 1.9, r * 0.3, 1, 0.45 + 0.2 * math.sin(t * 2.2), on, 0.5)
		bank(d, floor, t, 0.7 * on, r * 0.8, 4, if d.low then 3 else 7, 3)
	end,
	cues = { { 0, "sound", "veilstalker.mist" } },
}

-- ───── when you have to fight it ─────
-- four thin lines run over the floor toward you. Along them it comes
Veil["veilstalker.wild1"] = {
	length = function(c: any): number
		return c.hit + 1.1
	end,
	draw = function(d: D, t: number, c: any)
		local range, wide = c.attack.range or 36, c.attack.radius or 5
		if t < c.hit * 0.9 then
			c.lane = c.root
		end
		local from: CFrame = c.lane or c.root
		local floor = S.ground(c, (from * CFrame.new(0, 0, -range * 0.5)).Position, 0.05).Position
		local h = t - c.hit
		local on = Ease.at(t, 0.05, c.hit * 0.7)
		furrows(d, CFrame.new(floor) * from.Rotation, range, wide * 0.5, on, if h > 0 then 0.9 * (1 - Ease.at(h, 0.2, 0.9)) else 0.25 + 0.4 * on, 1 - Ease.at(h, 0.6, 1.1), if h > 0 then 0.42 else 0.16)
		d:emit("mist", CFrame.new(floor + UP * 0.6) * from.Rotation, Vector3.new(wide * 1.6, 0.8, range), 1.5, 2.4 * on * (1 - Ease.at(h, 0.2, 0.8)), MIST)
		if h >= 0 then
			local go = Ease.outCubic(math.min(1, h / 0.1))
			local gone = Ease.at(h, 0.3, 0.75)
			for i = 1, 4 do
				local a = (from * CFrame.new((i - 2.5) * wide * 0.4, 0, -1)).Position
				local lift = UP * (floor.Y - a.Y + 6 - 1.2 * i)
				local b = a + from.LookVector * (range - 2) * go
				tear(d, a + lift, b + lift, 0.26 * (1 - gone), 1 - 0.5 * gone, 1 - gone ^ 2, 2.6 * Ease.at(h, 0.1, 0.4), i)
			end
			local last = floor + from.LookVector * range * 0.36 + UP * 3
			G.blow(d, c, last, from.LookVector, h - 0.06, wide * 1.1, BLOW, 5)
		end
	end,
	cues = { { 0.05, "sound", "veilstalker.mist" }, { "hit", "sound", "veilstalker.claw" }, { "hit", "sound", "veilstalker.roar" }, { "hit", "shake", 0.55 }, { "hit", "split", 0.4 } },
}
Veil["veilstalker.wild2"] = {
	length = stepEnd, draw = step,
	cues = { { 0.04, "sound", "veilstalker.mist" }, { 0.4, "sound", "veilstalker.breath" }, { "hit", "sound", "veilstalker.claw" }, { "hit", "shake", 0.6 }, { "hit", "split", 0.5 }, { "last", "sound", "veilstalker.antlers" } },
}
-- a ring of mist that gets smaller. Whoever is still in it when it is as small as the mark on the floor should have gone
Veil["veilstalker.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.5
	end,
	draw = function(d: D, t: number, c: any)
		local at: Vector3 = S.ground(c, S.hit(c, 1).at, 0).Position
		local r = c.attack.radius or 14
		local h = t - c.hit
		local warm = Ease.at(t, 0.05, c.hit)
		local yaw = CFrame.new(at) * c.root.Rotation
		bank(d, at, t, Ease.at(t, 0.05, c.hit * 0.5) * (1 - Ease.at(h, 0, 0.4)), r * (1.5 - 0.5 * warm), 6 + 6 * warm, if d.low then 6 else 14, 3, 0.1 + 0.5 * Ease.inCubic(Ease.at(h, -0.4, 0)))
		if h < 0 then
			d:light(at + UP * 4, VIOLET, r * 1.8, 0.8 * warm)
			return
		end
		local go = Ease.outCubic(math.min(1, h / 0.1))
		local open = Ease.outCubic(Ease.at(h, 0.26, 0.42))
		local gone = Ease.at(h, 0.5, 0.9)
		for i = 1, 4 do
			local side = (i - 2.5) * r * 0.4
			local a = (yaw * CFrame.new(side, 13 - i, r * 0.9)).Position
			local b = a:Lerp((yaw * CFrame.new(side * 0.8, 3.4 - 0.4 * i, -r * 0.9)).Position, go)
			tear(d, a, b, (0.3 + 0.6 * open) * (1 - gone), 1 - 0.4 * gone, 1 - gone ^ 2, 5 * open, i, open)
		end
		furrows(d, yaw * CFrame.new(0, 0.06, 0), r * 1.9, r * 0.4, go, 0.9 * (1 - Ease.at(h, 0.4, 1.3)), 1 - Ease.at(h, 1, 1.5), 0.6)
		G.blow(d, c, at + UP * 4, UP, h, r * 0.55, BLOW, 4)
		S.wave(d, CFrame.new(at + UP * 0.5), Ease.at(h, 0, 0.45), 3, r * 1.25, 2.6, LIGHT, 0.9, DEEP)
		G.rubble(d, at, h, 10, 1.4, 22, 5, VIOLET)
	end,
	cues = { { 0.1, "sound", "veilstalker.night" }, { 1.0, "sound", "veilstalker.cry" }, { "hit", "sound", "veilstalker.claw" }, { "hit", "sound", "any.boom.big" }, { "hit", "shake", 1 }, { "hit", "split", 0.7 }, { "hit", "haze", 0.3 } },
}

return Veil
