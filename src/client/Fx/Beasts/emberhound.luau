--!strict
-- Ember Hound's attacks: Hot Bite, Three Barks and Flare Leap, and the three it uses as a wild beast.
-- It fights like a dog with a ball: never stops running, darts in, snaps, and is gone again.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local Ease, Draw = Kit.Ease, Kit.Draw
type D = Kit.Draw

local hex = Color3.fromHex
local HOT, GLOW, FIRE, EMBER, DEEP = hex("FFEFC0"), hex("FFB23E"), hex("FF7A1A"), hex("F2602A"), hex("8A2E24")
local CHAR, ASH, SMOKE = hex("2E2129"), hex("CFC2BC"), hex("6A5860")
local UP = Vector3.new(0, 1, 0)

-- ───── pieces ─────
-- one burning paw print. x = 0 just stepped, 1 gone
local function print4(d: D, at: CFrame, size: number, x: number)
	if x <= 0 or x >= 1 then
		return
	end
	local hot = HOT:Lerp(EMBER, math.min(1, x * 2.4))
	local k = (1 - x) ^ 0.7
	d:ball(at * CFrame.new(0, 0.05, 0.16 * size), Vector3.new(0.62, 0.08, 0.52) * size * k, hot, 1)
	if not d.low then
		for i = -1, 1 do
			d:ball(at * CFrame.new(i * 0.3 * size, 0.05, (-0.26 + 0.08 * math.abs(i)) * size), Vector3.new(0.22, 0.08, 0.28) * size * k, hot, 1)
		end
	end
end

-- prints and low sparks left along a run. walk(when) = where it was
local function wake(d: D, t: number, from: number, to: number, n: number, size: number, walk: (number) -> CFrame)
	local count = if d.low then math.ceil(n * 0.5) else n
	for i = 1, count do
		local when = from + (to - from) * i / count
		local own = t - when
		if own > 0 and own < 0.7 then
			local side = if i % 2 == 0 then 0.5 else -0.5
			local at = walk(when)
			print4(d, CFrame.new(at.X, at.Y, at.Z) * at.Rotation * CFrame.new(side * size, 0.04, 0), size * 1.2, own / 0.7)
			if i % 2 == 0 then
				d:sparks(at.Position + UP * 0.2, own, { n = 3, seed = i, color = HOT, color2 = EMBER, up = UP - at.LookVector * 0.9, speed = 9, spread = 0.3, gravity = 26, size = 0.15, long = 3, life = 0.42 })
			end
		end
	end
end

-- a burst of flame where it lands: tongues that lean the way it was going
local function flareUp(d: D, c: any, at: Vector3, dir: Vector3, h: number, size: number, n: number, seed: number)
	if h < 0 or h > 0.95 then
		return
	end
	local count = if d.low then math.ceil(n * 0.5) else n
	for i = 1, count do
		local a = i / count * 2 * math.pi + seed
		local out = Vector3.new(math.cos(a), 0, math.sin(a))
		local ahead = 0.62 + 0.38 * out:Dot(dir)
		S.flame(d, c, at + out * size * 0.34 + dir * size * 0.1, size * 0.36, size * (0.55 + 0.75 * ahead) * (0.85 + 0.3 * Ease.rand(seed + i)), Ease.at(h, 0.012 * i, 0.42 + 0.22 * ahead), h, i + seed, out * 0.35 + dir * 0.3)
	end
	d:ball(at + UP * size * 0.2, size * (0.5 + 0.7 * Ease.outQuad(Ease.at(h, 0, 0.1))), HOT, 1 - Ease.at(h, 0.03, 0.13))
	S.wave(d, CFrame.new(at + UP * 0.16), Ease.at(h, 0, 0.32), size * 0.3, size * 1.3, size * 0.24, GLOW, 1, EMBER)
	d:sparks(at + UP * 0.6, h, { n = math.floor(6 + size), seed = seed, color = HOT, color2 = EMBER, up = UP + dir * 0.5, speed = 14 + size * 1.6, spread = 0.42, gravity = 34, size = 0.2, long = 4, life = 0.6 })
	d:light(at + UP * 2, FIRE, size * 4, 2.6 * (1 - Ease.at(h, 0, 0.45)))
end

-- the mark it leaves: one huge scorched paw print that glows, cools and is gone
local function scorch(d: D, at: CFrame, t: number, size: number, life: number)
	if t <= 0 or t >= life then
		return
	end
	local x = t / life
	local open = Ease.outQuint(math.min(1, t / 0.14))
	local fade = 1 - Ease.at(x, 0.45, 1)
	local hot = (1 - Ease.at(t, 0.2, life * 0.6)) * fade
	local function pad(x0: number, z0: number, r: number, turn: number)
		local spot = at * CFrame.new(x0 * size, 0.07, z0 * size) * CFrame.Angles(0, turn, 0)
		d:disc(spot, r * size * open * 1.14, EMBER, 0.95 * hot)
		d:disc(spot * CFrame.new(0, 0.03, 0), r * size * open, CHAR, 0.82 * fade)
		if hot > 0.05 then
			d:disc(spot * CFrame.new(0, 0.06, 0), r * size * 0.55 * hot, GLOW, 0.95 * hot)
		end
	end
	pad(0, 0.26, 0.5, 0)
	pad(-0.62, -0.2, 0.22, 0.4)
	pad(-0.23, -0.52, 0.24, 0.1)
	pad(0.23, -0.52, 0.24, -0.1)
	pad(0.62, -0.2, 0.22, -0.4)
	-- a few last sparks and a thread of smoke
	d:motes(at * CFrame.new(0, 0.3, 0), t, { n = 7, radius = size * 0.7, height = size * 1.1, color = GLOW, size = 0.2, period = 1.3, alpha = fade })
	if not d.low then
		for i = 1, 5 do
			local own = (t * 0.55 + i / 5) % 1
			d:ball(at.Position + Vector3.new(math.sin(i * 2.4) * size * 0.3 + 0.4 * own, 0.3 + 3.2 * own, math.cos(i * 2.4) * size * 0.3), 0.3 + 0.8 * own, SMOKE, 0.34 * (1 - own) * fade * Ease.at(t, 0.15, 0.5), "smooth")
		end
	end
end

-- ───── ways to move ─────
-- never stands still: tears around the enemy in tight bends, now close, now wide
local BEAT = 0.7
local function post(i: number, c: any): Vector3
	local side = if i % 2 == 0 then 1 else -1
	return Steps.around(c, side * (24 + 62 * Ease.rand(i * 2.9)), if i % 3 == 0 then 5.6 else 9 + 4 * Ease.rand(i * 7.3))
end
local function course(t: number, c: any): Vector3
	local k = math.floor(t / BEAT)
	local x = t / BEAT - k
	local a, b, e, f = post(k - 1, c), post(k, c), post(k + 1, c), post(k + 2, c)
	return b + ((e - a) * x + (a * 2 - b * 5 + e * 4 - f) * x ^ 2 + (b * 3 - a - e * 3 + f) * x ^ 3) / 2
end
local function tear(t: number, c: any): CFrame
	local here, soon, later = course(t, c), course(t + 0.06, c), course(t + 0.2, c)
	local go = soon - here
	local cf = Steps.facing(here, here + (if go.Magnitude < 0.05 then later - here else go.Unit * 9), c.home)
	local bend = cf:PointToObjectSpace(later).X
	return cf * CFrame.Angles(0, 0, math.rad(math.clamp(-bend * 9, -26, 26)))
end

-- darts in on a bent line and is on the enemy the moment the teeth close
local REACH = 3.4
local function dart(t: number, c: any): CFrame
	local to = c.target()
	local dir, far = Steps.toward(c, to)
	local x = Ease.at(t, 0.02, c.hit)
	local go = 0.35 * x + 0.65 * x * x
	local side = if (c.seed or 0) % 2 < 1 then 1 else -1
	local across = Vector3.new(-dir.Z, 0, dir.X) * side
	local base = Vector3.new(to.X, c.root.Y, to.Z)
	local at = base - dir * (far + (REACH - far) * go) + across * math.sin(x * math.pi) * math.clamp(far * 0.3, 0.6, 5)
	return Steps.facing(at, to, c.root)
end

local Emberhound = {}
Emberhound["emberhound.fight"] = { move = tear, clip = "run" }

-- ───── Hot Bite ─────
Emberhound["emberhound.basic"] = {
	length = function(c: any): number
		return c.hit + 0.7
	end,
	move = function(t: number, c: any): CFrame?
		return if t < c.hit + 0.4 then dart(math.min(t, c.hit), c) else nil
	end,
	draw = function(d: D, t: number, c: any)
		wake(d, t, 0.03, c.hit * 0.82, 9, 0.9, function(when: number): CFrame
			return dart(when, c)
		end)
		local cf = dart(c.hit, c)
		local dir = cf.LookVector
		local at = S.chest(c.target())
		local h = t - c.hit
		-- a mouth of fire closes on the enemy: teeth above, teeth below
		local shut = Ease.inCubic(Ease.at(t, c.hit - 0.12, c.hit + 0.01))
		if shut > 0 and h < 0.2 then
			local gone = Ease.at(h, 0.05, 0.2)
			for _, up in { 1, -1 } do
				for i = -2, 2 do
					local long = 2.5 - 0.35 * math.abs(i)
					local from = at + cf.RightVector * i * 0.72 - dir * (0.9 - 0.24 * i * i) + UP * up * (long * 0.44 + 2.5 * (1 - shut))
					S.drop(d, c, Draw.along(from, UP * -up), 0.78 * (1 - gone), long * (1 - gone * 0.6), EMBER, GLOW, HOT, 1)
				end
			end
		end
		if h >= 0 then
			local x = Ease.at(h, 0, 0.17)
			S.star(d, c, at, 5.4 * Ease.outQuint(math.min(1, x * 2)), HOT, 1 - x, 0.4, 7, 0.1, EMBER)
			-- shakes its head, and embers fly left and right
			for k, when in { 0.06, 0.15, 0.24 } do
				d:sparks(at, h - when, { n = 8, seed = k * 5 + (c.seed or 0), color = HOT, color2 = EMBER, up = cf.RightVector * (if k % 2 == 0 then -1 else 1) + UP * 0.5, speed = 20, spread = 0.2, gravity = 40, size = 0.22, long = 4, life = 0.5 })
			end
			for i = 1, 3 do
				S.flame(d, c, at + cf.RightVector * (i - 2) * 0.8 - UP * 0.9, 1.1, 2.6 - 0.5 * math.abs(i - 2), Ease.at(h, 0.04 * i, 0.55), h, i, dir * 0.4)
			end
			S.wave(d, S.ground(c, c.target(), 0.14), Ease.at(h, 0, 0.26), 0.8, 5, 0.9, GLOW, 1, DEEP)
			d:light(at, GLOW, 14, 2.4 * (1 - Ease.at(h, 0, 0.3)))
		end
	end,
	cues = { { 0.05, "sound", "emberhound.run" }, { "hit", "sound", "emberhound.bite" }, { "hit", "shake", 0.18 }, { "hit", "burst" } },
}

-- ───── Three Barks ─────
-- every bark rolls a low wall of fire over the ground, and the last one is the biggest
local function bark(d: D, c: any, h: number, i: number, last: boolean, range: number, angle: number)
	if h < 0 or h > 0.8 then
		return
	end
	local size = if last then 1.3 else 0.82 + 0.1 * i
	local mouth = c.socket("Mouth").Position
	local dir = Steps.toward(c, c.to)
	-- the sound itself: rings that leave the mouth
	for k = 0, if last then 3 else 2 do
		local x = Ease.at(h, k * 0.035, 0.26 + k * 0.035)
		if x > 0 and x < 1 then
			local p = mouth + dir * (0.6 + 6.5 * size * Ease.outCubic(x))
			d:ring(Draw.along(p, dir), (0.5 + 2.6 * Ease.outQuad(x)) * size, 0.5 * (1 - x) * size, if k == 0 then HOT else GLOW, 1 - x * x)
		end
	end
	S.star(d, c, mouth + dir * 0.6, 3.4 * size * (1 - Ease.at(h, 0, 0.13)), HOT, 1, i, 7, 0.12)
	-- the fire it blows over the ground
	local x = Ease.at(h, 0, 0.44)
	local floor = Steps.facing(c.root.Position, c.root.Position + dir, c.root) * CFrame.new(0, 0.15, 0)
	S.wave(d, floor, Ease.at(h, 0, 0.4), 2.4, range, 2 * size, HOT, 1, EMBER, angle)
	if last then
		S.wave(d, floor * CFrame.new(0, 1.1, 0), Ease.at(h, 0.04, 0.46), 2, range * 0.92, 1.4, GLOW, 1, FIRE, angle * 0.9)
	end
	local n = if d.low then (if last then 5 else 3) elseif last then 9 else 5
	for k = 1, n do
		local a = math.rad(angle * ((k - 0.5) / n - 0.5))
		local out = (floor * CFrame.Angles(0, a, 0)).LookVector
		local r = 2.6 + (range - 3.4) * Ease.outQuad(x)
		S.flame(d, c, floor.Position + out * r, 1.5 * size, (2.5 + 1.1 * Ease.rand(k + i)) * size, Ease.at(h, 0.01, if last then 0.68 else 0.5), h, k + i * 3, out * 0.9)
	end
	d:sparks(mouth, h, { n = if last then 18 else 8, seed = i * 7, color = HOT, color2 = EMBER, up = dir + UP * 0.25, speed = 30 * size, spread = 0.3, gravity = 28, size = 0.24, long = 4, life = 0.5 })
	d:light(mouth + dir * 5, GLOW, 22 * size, 2.4 * (1 - Ease.at(h, 0, 0.3)))
end

local function barks(d: D, t: number, c: any)
	local n = c.attack.count or 3
	-- takes a breath: sparks are pulled into its mouth
	if t < c.hit then
		local x = Ease.at(t, c.hit * 0.3, c.hit * 0.95)
		local mouth = c.socket("Mouth").Position
		S.rush(d, c, mouth, x, 4.5, 0.4, 9, GLOW, 0.9 * x, 3)
		d:ball(mouth, 0.9 * x, HOT, 0.8 * x)
		d:light(mouth, GLOW, 10, 1.6 * x)
	end
	for i = 1, n do
		bark(d, c, t - S.hit(c, i).t, i, i == n, c.attack.range or 18, c.attack.angle or 70)
	end
end
local function barksEnd(c: any): number
	return S.last(c) + 0.85
end
Emberhound["emberhound.special"] = {
	length = barksEnd,
	-- stands its ground, and is kicked back a little by every bark
	move = function(t: number, c: any): CFrame?
		local last = S.last(c)
		if t > last + 0.3 then
			return nil
		end
		local dir, far = Steps.toward(c, c.to)
		local near = math.clamp(far - 9, 0, 12) * Ease.smooth(Ease.at(t, 0, c.hit * 0.6))
		local back = 0
		for i = 1, c.attack.count or 3 do
			back += 0.8 * Ease.outQuint(Ease.at(t, S.hit(c, i).t, S.hit(c, i).t + 0.14))
		end
		return Steps.facing(c.root.Position + dir * (near - back), c.root.Position + dir * 99, c.root)
	end,
	draw = barks,
	cues = { { "each", "sound", "emberhound.bark" }, { "each", "shake", 0.2 }, { "last", "split", 0.3 }, { "last", "shake", 0.4 }, { "last", "stop", 0.05 }, { "last", "burst" } },
}

-- ───── Flare Leap ─────
-- a second and a half in all: crouch, flare, one leap down the line, one slam. The player keeps the camera
-- the clock starts after the book: 0.00 crouch, 0.27 off the ground, 0.65 lands, 1.35 over
local BIG = 1.75
local UP_AT, HIT = 0.27, 0.65
local function line(c: any): (Vector3, Vector3, Vector3)
	-- from where it stands at the player's side
	local from: Vector3 = (c.home or c.root).Position
	local flat = Vector3.new(c.to.X - from.X, 0, c.to.Z - from.Z)
	local dir = if flat.Magnitude < 0.5 then c.root.LookVector else flat.Unit
	return from, from + dir * math.clamp(flat.Magnitude, 9, 34), dir
end
local function leap(t: number, c: any): (CFrame, number)
	local from, to, dir = line(c)
	local x = Ease.at(t, UP_AT, HIT)
	local at = from:Lerp(to, 0.4 * x + 0.6 * x * x) + UP * (19 * x * (1 - x) * (1 + 0.35 * (1 - x)))
	-- short of the landing point, so that the paws and not the belly come down on it
	at -= dir * 1.6 * x
	-- it swells on the way, not beside the player, so it never stands in front of the camera
	local size = 0.55 + 0.35 * Ease.outQuint(Ease.at(t, 0, 0.2)) + (BIG - 0.9) * Ease.outQuad(Ease.at(t, UP_AT, HIT - 0.08))
	size += (0.55 - size) * Ease.smooth(Ease.at(t, 1.05, 1.35))
	return Steps.facing(at, at + dir * 9, c.root), size
end

Emberhound["emberhound.ultimate"] = {
	hit = HIT,
	length = 1.35,
	scene = {
		beast = leap,
		tint = function(t: number): (Color3, number)
			return FIRE, 0.22 * (1 - Ease.at(t, HIT, HIT + 0.4)) * (if t >= HIT then 1 else 0)
		end,
	},
	draw = function(d: D, t: number, c: any)
		local from, to, dir = line(c)
		local ground = UP * 0.05
		-- crouched: heat runs out under it and sparks jump off the fur
		if t < UP_AT + 0.25 then
			local x = Ease.at(t, 0.02, 0.24)
			local gone = Ease.at(t, UP_AT, UP_AT + 0.25)
			d:disc(CFrame.new(from + ground * 2), 3.4 * Ease.outCubic(x), EMBER, 0.5 * (1 - gone))
			d:disc(CFrame.new(from + ground * 3), 2.2 * Ease.outCubic(x), GLOW, 0.75 * (1 - gone))
			S.wave(d, CFrame.new(from + ground * 4), Ease.at(t, 0.03, 0.27), 1, 5, 0.8, HOT, 1, EMBER)
			d:motes(CFrame.new(from), t + 1, { n = 12, radius = 2.4, height = 4, color = HOT, size = 0.24, period = 0.5, alpha = x * (1 - gone) })
			d:light(from + UP * 3, FIRE, 22, 2.2 * x * (1 - gone))
		end
		-- in the air: a thin tail of smoke, and a tongue of fire that cannot keep up
		local n = if d.low then 6 else 12
		for i = 1, n do
			local when = UP_AT + (HIT - UP_AT) * (i / n)
			local own = t - when
			if own > 0 and own < 0.75 then
				local p = leap(when, c).Position + UP * 3
				local puff = own / 0.75
				d:ball(p + UP * puff * 0.9 + Vector3.new(math.sin(i * 1.9), 0, math.cos(i * 2.3)) * 0.4 * puff, (0.9 + 1.5 * Ease.outQuad(puff)) * (0.7 + 0.5 * Ease.rand(i)), if i % 3 == 0 then ASH else SMOKE, 0.55 * (1 - puff), "smooth")
				if own < 0.2 then
					local w = 2.4 * (1 - own / 0.2)
					d:ball(p, w, if own < 0.05 then HOT elseif own < 0.12 then GLOW else EMBER, 1)
				end
			end
		end
		-- the line it hits: a low run of flame from where it jumped to where it lands
		local h = t - HIT
		for i = 1, if d.low then 5 else 10 do
			local k = i / 10
			local p = from:Lerp(to, k)
			local lit = Ease.at(t, UP_AT + (HIT - UP_AT) * k - 0.02, HIT + 0.24 + 0.2 * k)
			S.flame(d, c, p + Vector3.new(-dir.Z, 0, dir.X) * (if i % 2 == 0 then 0.8 else -0.8), 1.5, 2 + 1.4 * k, lit, t, i, dir * 0.6)
		end
		if h >= 0 then
			flareUp(d, c, to, dir, h, 6.4, 9, 1)
			for i = 1, if d.low then 2 else 4 do
				local a = i * 1.7
				S.puffs(d, c, to + Vector3.new(math.cos(a), 0, math.sin(a)) * 3, h - 0.04, { n = 2, size = 1.8, spread = 2.4, rise = 1.4, life = 0.6, color = ASH, rim = SMOKE, seed = i, alpha = 0.7 })
			end
		end
	end,
	stay = 3,
	-- a paw print burnt into the ground
	after = function(d: D, t: number, c: any)
		local _, to, dir = line(c)
		scorch(d, Steps.facing(to, to + dir, c.root), t, 5, 2.8)
	end,
	cues = { { 0.02, "sound", "emberhound.flare" }, { 0.27, "sound", "emberhound.leap" }, { "hit", "sound", "fire.burst" }, { "hit", "shake", 0.32 }, { "hit", "stop", 0.05 } },
}

-- ───── wild ─────
-- the server runs it down the line; the ground keeps the fire
Emberhound["emberhound.wild1"] = {
	length = function(c: any): number
		return c.hit + 1.1
	end,
	draw = function(d: D, t: number, c: any)
		local dir = Steps.toward(c, c.to)
		local range = c.attack.range or 26
		local from = c.root.Position
		if t < c.hit then
			local x = Ease.at(t, c.hit * 0.2, c.hit)
			d:motes(CFrame.new(from), t, { n = 14, radius = 4, height = 7, color = HOT, size = 0.34, period = 0.55, alpha = x })
			d:light(from + UP * 4, FIRE, 20, 2 * x)
			return
		end
		local h = t - c.hit
		local n = if d.low then 7 else 15
		for i = 1, n do
			local k = i / n
			local lit = Ease.at(h, 0.4 * k, 0.4 * k + 0.55)
			local side = Vector3.new(-dir.Z, 0, dir.X) * (if i % 2 == 0 then 1.4 else -1.4)
			S.flame(d, c, from + dir * range * k + side, 2.3, 4.6 + 1.6 * Ease.rand(i), lit, h, i, dir * 0.9)
		end
		local x = Ease.outQuad(Ease.at(h, 0, 0.42))
		if h < 0.6 then
			d:sparks(from + dir * range * x + UP, h % 0.2, { n = 10, seed = math.floor(h / 0.2), color = HOT, color2 = EMBER, up = UP - dir * 0.6, speed = 20, spread = 0.4, gravity = 34, size = 0.3, long = 4, life = 0.3 })
			d:light(from + dir * range * x + UP * 3, GLOW, 24, 2.4 * (1 - h / 0.6))
		end
		flareUp(d, c, from + dir * range, dir, h - 0.4, 6, 7, 2)
	end,
	cues = { { 0.1, "sound", "emberhound.growl" }, { "hit", "sound", "emberhound.leap" }, { "hit", "shake", 0.35 } },
}
Emberhound["emberhound.wild2"] = { length = barksEnd, draw = barks, cues = { { "each", "sound", "emberhound.bark" }, { "each", "shake", 0.28 } } }
Emberhound["emberhound.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.2
	end,
	draw = function(d: D, t: number, c: any)
		local at = S.hit(c, 1).at
		local r = c.attack.radius or 8
		local dir = Steps.toward(c, at)
		if t < c.hit then
			local x = Ease.at(t, c.hit * 0.1, c.hit * 0.9)
			d:motes(CFrame.new(c.root.Position), t, { n = 18, radius = 5, height = 9, color = HOT, size = 0.36, period = 0.5, alpha = x })
			d:light(c.root.Position + UP * 4, FIRE, 26, 2.4 * x)
			return
		end
		local h = t - c.hit
		flareUp(d, c, at, dir, h, r, 12, 3)
		scorch(d, Steps.facing(at, at + dir, c.root), h, r * 0.62, 1.2)
	end,
	cues = { { 0.1, "sound", "emberhound.flare" }, { "hit", "sound", "fire.burst" }, { "hit", "shake", 0.55 }, { "hit", "split", 0.25 } },
}

return Emberhound
