--!strict
-- Infernal Overlord's attacks: Black Claw, Furnace, Falling Crown, Wings of Ash, Crown of Cinders and Burn the Page,
-- the three it uses as a wild beast, and the ground it leaves burning.
-- It fights like something that has all the time in the world: hangs in the air, is suddenly somewhere else, and strikes once.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local Ease, Draw, Blaze = Kit.Ease, Kit.Draw, Kit.Blaze
type D = Kit.Draw

local hex = Color3.fromHex
local WHITE, HOT, GLOW, FIRE, EMBER, BLOOD = hex("FFF0CC"), hex("FFD084"), hex("FF9A3A"), hex("FF6A1E"), hex("F0341C"), hex("8E1226")
local INK, SOOT, IRON, GOLD = hex("100A10"), hex("241820"), hex("4A3A44"), hex("B8904E")
local UP = Vector3.new(0, 1, 0)

local HELL = Blaze.hellTone

-- ───── pieces ─────
local ROUND, STREAK = { 0, 1, 0 }, { 0, 0.9, 1, 0 }
local JET, SPIN = { 1, 1, 0.9, 0.35 }, { 0, 0.95, 0.8, 0 }
local SEAM = { hex("C41A14"), hex("FF7A2E"), hex("FFB04E"), hex("C41A14") }
local DEEP, HAZE = { hex("E8321A"), hex("F04A1E"), hex("E8321A") }, { hex("7A0E12"), hex("A81A14"), hex("7A0E12") }

local function flat(v: Vector3, spare: Vector3): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude < 0.05 then spare else f.Unit
end

-- heat that runs outward over the floor: a thin burning edge, and dark red behind it
local function pulse(d: D, at: CFrame, x: number, r0: number, r1: number, width: number, alpha: number)
	if x <= 0 or x >= 1 then
		return
	end
	local r = r0 + (r1 - r0) * Ease.outCubic(x)
	local a = alpha * (1 - x * x)
	local w = width * (1 - x) ^ 0.7
	d:ring(at, r, math.max(0.12, w * 0.26), HELL.vein[3]:Lerp(HELL.vein[2], x), a)
	d:ring(at * CFrame.new(0, -0.03, 0), math.max(0.3, r - w * 0.6), w, HELL.vein[1], 0.4 * a)
	d:emit("roll", at * CFrame.new(0, 0.6, 0), Vector3.new(r * 1.3, 0.2, r * 1.3), math.max(1, r1 / 9), 0.7 * a)
end

-- one point of the crown: a horn of broken black rock that burns in its seams. up: how far it is out of the ground, 0 to 1.
-- lean > 0 outward along dir. hot: 0 dark, 1 white
local function thorn(d: D, c: any, at: Vector3, dir: Vector3, up: number, width: number, height: number, lean: number, hot: number, alpha: number, still: boolean?)
	if up <= 0.02 or alpha <= 0.02 then
		return
	end
	local n = if d.low then 4 else 6
	local h = height * up
	local side = UP:Cross(dir)
	side = if side.Magnitude < 0.1 then Vector3.xAxis else side.Unit
	local p = at - UP * h * 0.05
	for i = 1, n do
		local x = (i - 1) / (n - 1)
		local long = h * (0.262 - 0.038 * i) * (6 / n)
		local w = width * (0.98 - 0.82 * x ^ 0.9)
		-- it leans out at its foot and curls in at the tip
		local to = (UP + dir * (lean + 0.2 - 0.85 * x * x) + side * 0.09 * math.sin(i * 2.3 + at.X)).Unit
		local cf = Draw.along(p, to) * CFrame.Angles(0, i * 0.42 + at.Z, 0)
		local tone = if i % 2 == 0 then IRON else SOOT
		d:box(cf * CFrame.new(0, long * 0.5, 0), Vector3.new(w, long * 0.98, w * 0.88), tone, alpha, "slate")
		if i < n then
			-- the seam: light looks out between two pieces, a thin line and no more
			local above = width * (0.98 - 0.82 * (i / (n - 1)) ^ 0.9)
			d:box(cf * CFrame.new(0, long, 0) * CFrame.Angles(0, 0.36, 0), Vector3.new(above * 0.97, h * 0.024, above * 0.86), HELL.vein[2]:Lerp(HELL.vein[3], math.clamp(hot * 1.25 - 0.4 * x, 0, 1)), alpha)
		end
		if i == 1 and not d.low then
			-- splinters round the foot
			d:box(cf * CFrame.new(w * 0.46, long * 0.42, w * 0.14) * CFrame.Angles(0.1, 0.5, -0.24), Vector3.new(w * 0.42, long * 1.1, w * 0.42), IRON, alpha, "slate")
			d:box(cf * CFrame.new(-w * 0.44, long * 0.3, -w * 0.2) * CFrame.Angles(-0.16, 0.9, 0.3), Vector3.new(w * 0.36, long * 0.9, w * 0.4), SOOT, alpha, "slate")
		end
		p += to * long
	end
	if not d.low and not still then
		d:ball(at + UP * 0.1, Vector3.new(width * 1.24, 0.3, width * 1.24), HELL.vein[2]:Lerp(HELL.vein[3], hot), 0.8 * alpha)
	end
end

-- a piece of the crown that falls out of the sky, point first. cf: its tip, up is the way back along it
local function shard(d: D, cf: CFrame, size: number, hot: number, alpha: number)
	if alpha <= 0.02 then
		return
	end
	local glow = HELL.vein[2]:Lerp(HELL.vein[3], 0.3 + 0.7 * hot)
	local y = 0
	for i = 1, 4 do
		local long, w = size * (0.34 + 0.09 * i), size * (0.06 + 0.2 * i)
		local own = cf * CFrame.new(0, y + long * 0.5, 0) * CFrame.Angles(0.05 * math.sin(i * 2), i * 0.6, 0.06 * math.cos(i * 3))
		d:box(own, Vector3.new(w, long, w * 0.9), if i % 2 == 0 then IRON else SOOT, alpha, "slate")
		y += long
		d:box(cf * CFrame.new(0, y, 0) * CFrame.Angles(0, i * 0.6 + 0.3, 0), Vector3.new(w * 0.84, size * 0.05, w * 0.8), glow, alpha)
	end
end

-- the burning trail of a claw: part of a circle in front of cf that thins out behind the hand. angle: how long it is
local TRAIL = { 0, 0.5, 1, 0.9 }
local function streak(d: D, cf: CFrame, radius: number, angle: number, width: number, alpha: number)
	local function p(x: number): Vector3
		local a = math.rad(angle * (x - 0.5))
		return (cf * CFrame.new(-math.sin(a) * radius, 0, -math.cos(a) * radius)).Position
	end
	local a, m1, m2, b = p(0), p(0.36), p(0.68), p(1)
	d:lick(b, m2 * 1.0, m1, a, width * 0.2, width * 2.4, HELL.body, TRAIL, 0.8 * alpha, "soft")
	d:lick(b, m2, m1, a, width * 0.06, width * 0.8, HELL.heart, TRAIL, alpha, "soft")
end

-- a stream of hellfire from a to b. on: 0 to 1
local SPIT: { Color3 } = { hex("FFE2AE"), hex("FFA84C"), hex("F0641E") }
local function jet(d: D, a: Vector3, b: Vector3, wide: number, t: number, on: number)
	local way = b - a
	local long = way.Magnitude
	if on <= 0.02 or long < 1 then
		return
	end
	local dir = way.Unit
	local side = dir:Cross(d.eye.LookVector)
	side = if side.Magnitude < 0.05 then d.eye.RightVector else side.Unit
	local w = wide * on * (1 + 0.05 * math.sin(t * 47))
	local bend = side * w * 0.22 * math.sin(t * 13)
	local p1, p2 = a:Lerp(b, 0.33) + bend, a:Lerp(b, 0.66) - bend
	d:lick(a, p1, p2, b, w * 1.3, w * 4.2, HELL.edge, JET, 0.9, "dark")
	d:lick(a, p1, p2, b, w * 1.0, w * 3.2, HELL.body, JET, 1, "soft")
	d:lick(a, p1, p2, b, w * 0.7, w * 1.5, HELL.heart, JET, 0.9, "soft")
	local core = a:Lerp(b, 0.62) -- the hottest part is short and pointed, never a bar
	d:lick(a, a:Lerp(core, 0.33) + bend * 0.4, a:Lerp(core, 0.66) - bend * 0.3, core, w * 0.42, 0.05, SPIT, JET, 0.9, "hard")
	-- fire races along it in a spiral
	for i = 1, if d.low then 5 else 13 do
		local own = t * (2.4 + Ease.rand(i)) + Ease.rand(i * 3)
		local x, turn = own % 1, i * 2.4 + t * 9
		local out = side * math.cos(turn) + dir:Cross(side) * math.sin(turn)
		local from = a:Lerp(b, x * 0.86) + out * w * (0.3 + 0.7 * x)
		local to = from + dir * long * 0.2 + out * w * 0.3
		d:lick(from, from:Lerp(to, 0.3) + out * w * 0.2, from:Lerp(to, 0.7) + out * w * 0.3, to, w * 0.5, w * 0.2, if i % 3 == 0 then HELL.edge else HELL.body, SPIN, on * Ease.bump(math.clamp(0.1 + x * 0.85, 0, 1)), if i % 3 == 0 then "dark" else "soft")
	end
	if not d.low then
		for i = 0, 2 do
			local x = (t * 2.6 + i / 3) % 1
			d:ring(Draw.along(a:Lerp(b, x), dir), w * (0.6 + 0.9 * x), 0.7 * (1 - x), HELL.vein[4], 0.5 * on * (1 - x))
		end
	end
	local mid = CFrame.lookAt(a:Lerp(b, 0.56), b)
	d:emit("blaze", mid, Vector3.new(w * 0.7, w * 0.7, long * 0.8), w / 2.6, 2.4 * on, HELL.pour)
	d:emit("embers", mid, Vector3.new(w * 2, w * 1.4, long), 1.4, 2.4 * on)
	d:light(a:Lerp(b, 0.5), HELL.glow, wide * 7, 1.4 * on)
end

-- the mark it leaves in the air: a broken crown, written with a burning pen. Every stroke is thick at the foot and sharp at the tip.
-- { from x, y, bend, to x, y, width }
local MARK = {
	{ -0.16, 0.0, -0.06, -1.24, 0.2, 0.2 }, { 0.18, 0.14, 0.06, 1.3, 0.36, 0.2 }, -- the band, broken in the middle
	{ -1.1, 0.2, -0.08, -1.42, 1.5, 0.3 }, { -1.02, 0.24, 0.1, -0.72, 1.0, 0.2 }, { -0.6, 0.16, -0.06, -0.62, 2.0, 0.34 }, { -0.3, 0.1, 0.05, -0.12, 0.98, 0.18 },
	{ 1.16, 0.36, 0.08, 1.56, 1.66, 0.3 }, { 1.06, 0.38, -0.1, 0.78, 1.14, 0.2 }, { 0.6, 0.28, 0.06, 0.66, 2.24, 0.34 }, { 0.34, 0.22, -0.05, 0.2, 1.1, 0.18 },
	{ -1.0, -0.12, -0.3, -0.1, -1.7, 0.26 }, { 1.04, 0.0, 0.3, 0.1, -1.7, 0.26 }, -- two horns under it that meet in a point
	{ -0.52, -0.2, -0.12, -0.16, -0.94, 0.16 }, { 0.56, -0.1, 0.12, 0.16, -0.94, 0.16 },
}
local PEN: { number } = { 1, 1, 0.9, 0.1 }
local GHOST, BRAND = { hex("FFA65C"), hex("E4561E"), hex("8E1A14") }, { hex("A01A14"), hex("6A0F1A"), hex("2E0812") }
-- write = how much of it is written, 0 to 1
local function mark(d: D, cf: CFrame, size: number, write: number, alpha: number)
	if alpha < 0.02 or write <= 0 then
		return
	end
	local n = #MARK
	for i, m in MARK do
		local start = (i - 1) / n * 0.7
		local x = Ease.outQuad(Ease.at(write, start, start + 0.3))
		if x > 0 then
			local a, b = Vector3.new(m[1], m[2], 0) * size, Vector3.new(m[4], m[5], 0) * size
			local bow = Vector3.new(m[3], 0, 0) * size
			local tip = a:Lerp(b, x)
			local p1, p2 = a:Lerp(tip, 0.33) + bow * x, a:Lerp(tip, 0.7) + bow * x
			local A, B, C, D2 = cf:PointToWorldSpace(a), cf:PointToWorldSpace(p1), cf:PointToWorldSpace(p2), cf:PointToWorldSpace(tip)
			local w = m[6] * size
			d:lick(A, B, C, D2, w * 2.8, w * 1.1, BRAND, PEN, 0.55 * alpha, "soft")
			d:lick(A, B, C, D2, w * 0.9, w * 0.3, GHOST, PEN, 0.6 * alpha, "soft")
			if i % 3 == 0 and not d.low then
				d:emit("embers", CFrame.new(B:Lerp(C, 0.5)), size * 0.7, 0.8, 1.6 * alpha)
			end
			if x < 1 then
				d:ball(D2, size * 0.09, WHITE, alpha) -- the point that writes
			end
		end
	end
end

-- ───── ways to move ─────
-- where it really stands when an attack begins. c.root is the player, and a giant on top of him hides everything
local function own(c: any): CFrame
	return c.start or c.root
end

-- between attacks it hangs behind the enemies, from one flank round their back to the other, and comes closer and goes away again
local function flank(t: number): number
	return 78 * math.sin(t * 0.34 + 0.6)
end
local function stalk(t: number, c: any): CFrame
	local far = 11.5 + 2.2 * math.sin(t * 0.7)
	local to = c.target()
	local at = Steps.beyond(c, flank(t), far)
	local soon = Steps.beyond(c, flank(t + 0.5), far)
	local look = (soon - at) * 0.12 + Vector3.new(to.X - at.X, 0, to.Z - at.Z).Unit
	return Steps.facing(at, at + look * 9, c.home)
end

-- it is not seen to move: a black tear in the air, and it is in front of the enemy
local REACH = 7.5
local function glide(t: number, c: any): CFrame
	local to = c.target()
	local dir, far = Steps.toward({ root = own(c) }, to)
	local x = Ease.at(t, c.hit * 0.3, c.hit * 0.92)
	local go = x * x * (3 - 2 * x)
	local base = Vector3.new(to.X, c.root.Y, to.Z)
	return Steps.facing(base - dir * (far + (math.min(REACH, far) - far) * go), to, c.root)
end

-- on a bow round the enemies to a place at their back, on the side where it already is: least and most are degrees from straight
-- behind them, near how far away. From there everything it does is seen from the player's side
local function behind(least: number, most: number, near: number, span: number): (number, any) -> CFrame?
	return function(t: number, c: any): CFrame?
		if t > S.last(c) + span then
			return nil
		end
		local to: Vector3, from = c.to, own(c)
		local way = c.way
		if not way then
			c.home = c.home or from
			Steps.beyond(c, 0, 1)
			local back: Vector3 = c.out
			local side = Vector3.new(from.X - to.X, 0, from.Z - to.Z)
			local zero = math.atan2(back.Z, back.X)
			local gap = (math.atan2(side.Z, side.X) - zero + math.pi) % (2 * math.pi) - math.pi
			local goal = (if gap < 0 then -1 else 1) * math.clamp(math.abs(gap), math.rad(least), math.rad(most))
			way = { zero = zero, gap = gap, goal = goal, far = side.Magnitude, near = math.clamp(side.Magnitude, near, near + 5) }
			c.way = way
		end
		local x = Ease.smooth(Ease.at(t, 0, c.hit * 0.66))
		local a = way.zero + Ease.lerp(way.gap, way.goal, x)
		local far = Ease.lerp(way.far, way.near, x)
		local at = Vector3.new(to.X + math.cos(a) * far, c.root.Y, to.Z + math.sin(a) * far)
		return Steps.facing(at, to, from)
	end
end

local Overlord = {}

Overlord["overlord.fight"] = { length = 1e9, clip = "walk", move = stalk }

-- ───── Black Claw ─────
-- three gashes in the air: burning edges, black inside, thin at both ends
local HALF: { number } = { 1, 0.95, 0.6, 0 }
local TEAR, EDGE, VOID = { hex("E8321C"), hex("B01A16"), hex("5A0C14") }, { hex("FFC27A"), hex("FF7A2E"), hex("D8301A") }, { hex("0A0508"), hex("0A0508"), hex("0A0508") }
local function gashes(d: D, c: any, at: Vector3, h: number, size: number, tilt: number)
	if h < 0 or h > 0.6 then
		return
	end
	local grow = Ease.outQuint(Ease.at(h, 0, 0.09))
	local gone = Ease.at(h, 0.16, 0.6)
	local eye = S.eye(d, c)
	local right, up = eye.RightVector, eye.UpVector
	local along = (up * math.cos(tilt) + right * math.sin(tilt)).Unit
	local across = (right * math.cos(tilt) - up * math.sin(tilt)).Unit
	for i = -1, 1 do
		local mid = at + across * i * size * 0.36 + along * (if i == 0 then size * 0.12 else 0)
		local long = size * (1.12 - 0.2 * math.abs(i)) * grow
		local w = size * 0.3 * (1 - gone * 0.85)
		for way = -1, 1, 2 do
			local tip = mid + along * way * long - across * size * 0.2
			local a, b = mid:Lerp(tip, 0.36) + across * size * 0.05, mid:Lerp(tip, 0.72) + across * size * 0.03
			if not d.low then
				d:lick(mid, a, b, tip, w * 3, w * 0.6, TEAR, HALF, 0.9 * (1 - gone), "soft")
			end
			d:lick(mid, a, b, tip, w * 0.86, 0.02, EDGE, HALF, 1 - gone * gone, "hard")
			local near = (eye.Position - at).Unit * 0.3
			d:lick(mid + near, a + near, b + near, tip + near, w * 0.42, 0.02, VOID, HALF, 1 - gone * gone, "hard")
		end
	end
end

Overlord["overlord.basic"] = {
	length = function(c: any): number
		return c.hit + 1
	end,
	move = function(t: number, c: any): CFrame?
		return if t < c.hit + 0.5 then glide(math.min(t, c.hit), c) else nil
	end,
	draw = function(d: D, t: number, c: any)
		-- where it passed, the air is torn and the floor burns
		local n = if d.low then 5 else 10
		for i = 1, n do
			local when = c.hit * (0.34 + 0.56 * i / n)
			local own = t - when
			if own > 0 and own < 0.8 then
				local at = glide(when, c)
				local w = 1 - own / 0.8
				d:box(at * CFrame.new(0, 0.06, 0), Vector3.new(3.2 * w, 0.06, 3.2), INK, 0.9 * w, "smooth")
				d:box(at * CFrame.new(0, 0.1, 0), Vector3.new(1.1 * w, 0.06, 3.2), FIRE:Lerp(BLOOD, own / 0.8), w)
				if i % 2 == 0 then
					Blaze.tongue(d, (at * CFrame.new(if i % 4 == 0 then 1.3 else -1.3, 0, 0)).Position, UP, 4, 0.1 + own / 0.86, t, i, HELL)
				end
				if own < 0.34 and not d.low then
					-- what is left of it: its own dark shape, thin as smoke
					local body = at.Position + UP * 6
					d:lick(body - UP * 6, body - UP * 2, body + UP * 2, body + UP * 6, 3.4 * w, 5.4 * w, HELL.edge, SPIN, 0.5 * (1 - own / 0.34), "dark")
				end
			end
		end
		local cf = glide(c.hit, c)
		local at = S.chest(c.target()) + UP * 0.6
		local h = t - c.hit
		-- the sweep of the hand
		local swing = Ease.at(t, c.hit - 0.09, c.hit + 0.16)
		if swing > 0 and swing < 1 then
			for i = 0, 2 do
				local arc = cf * CFrame.new(0.6, 6.2 - i * 1.1, -1) * CFrame.Angles(0, math.rad(Ease.lerp(-80, 56, Ease.outCubic(swing))), math.rad(26))
				streak(d, arc, 8.4 + i * 0.6, 50 + 90 * Ease.bump(swing), if i == 1 then 1.5 else 1, 1 - swing ^ 3)
			end
		end
		if h >= 0 then
			gashes(d, c, at, h, 8, 0.72)
			if h < 0.1 then
				d:emit("burst", at, 1.4, 1.1, 1, HELL.heart)
			end
			Blaze.blast(d, at, h, 9, HELL)
			S.scraps(d, at, h, { n = 11, seed = 3 + (c.seed or 0), speed = 22, up = 8, size = 1, life = 0.85, color = SOOT, color2 = EMBER, fall = 9 })
			d:sparks(at, h, { n = 16, seed = c.seed, color = HOT, color2 = EMBER, up = cf.LookVector - cf.RightVector * 0.8 + UP * 0.5, speed = 38, spread = 0.26, gravity = 34, size = 0.34, long = 4, life = 0.6 })
			pulse(d, S.ground(c, c.target(), 0.14), Ease.at(h, 0, 0.34), 1.5, 11, 1.8, 1)
			d:light(at, FIRE, 24, 1.3 * (1 - Ease.at(h, 0, 0.35)))
		end
	end,
	cues = { { 0.1, "sound", "overlord.glide" }, { "hit", "sound", "overlord.claw" }, { "hit", "shake", 0.34 }, { "hit", "split", 0.35 }, { "hit", "burst" } },
}

-- ───── Furnace ─────
-- it tears its own chest open, and what comes out burns a line through everything in front of it
local POUR = 0.8
Overlord["overlord.furnace"] = {
	length = function(c: any): number
		return c.hit + 2.2
	end,
	move = behind(42, 72, 17, POUR + 0.35),
	draw = function(d: D, t: number, c: any)
		local heart: Vector3 = c.socket("Heart").Position
		local dir = flat(c.to - heart, c.root.LookVector)
		local range = math.min(c.attack.range or 44, (Vector3.new(c.to.X, heart.Y, c.to.Z) - heart).Magnitude + 17)
		local floor = S.ground(c, c.to, 0.12).Position.Y
		local start = Vector3.new(heart.X, floor, heart.Z)
		local line = CFrame.lookAt(start, start + dir)
		local h = t - c.hit
		if h < 0 then
			local x = Ease.at(t, c.hit * 0.15, c.hit)
			S.rush(d, c, heart, (t * 1.6) % 1, 16, 1, 14, GLOW, 0.9 * x, 3)
			for i = 1, 3 do
				local own = (t * 1.4 + i / 3) % 1
				d:ring(Draw.along(heart + dir * (0.4 + 3 * (1 - own)), dir), 7 * (1 - own) + 0.4, 0.4 * own, HELL.vein[3], 0.7 * own * x)
			end
			Blaze.fire(d, heart, t, { wide = 1.6, high = 4.4 * x, seed = 4, on = x, tongues = 5, up = dir * 0.7 + UP, smoke = 0, embers = 1, tone = HELL, light = 0 })
			d:light(heart, HELL.glow, 26, 1.6 * x)
			-- the floor cracks along the line it is going to burn
			for i = 1, 6 do
				local own = Ease.at(x, 0.1 * i, 0.4 + 0.1 * i)
				d:box(line * CFrame.new(0.7 * (i % 2 - 0.5), 0, -range * (i - 0.5) / 6) * CFrame.Angles(0, 0.13 * (if i % 2 == 0 then 1 else -1), 0), Vector3.new(0.34 * own, 0.08, range / 6 * 1.04 * own), HELL.vein[2]:Lerp(HELL.vein[3], x * x), own)
			end
			return
		end
		local tip = start + dir * range + UP * 1.6
		if h < POUR + 0.2 then
			local open = Ease.outQuint(Ease.at(h, 0, 0.14))
			local on = 1 - Ease.at(h, POUR - 0.16, POUR + 0.2)
			jet(d, heart, heart:Lerp(tip, open), 5.4, t, on)
			S.star(d, c, heart + dir * 0.6, 3.6 * on * (0.9 + 0.1 * math.sin(t * 60)), HOT, 0.8 * on, t * 3, 7, 0.07)
			if open > 0.9 then
				Blaze.fire(d, tip - UP * 1.4, t, { wide = 8, high = 13, seed = 12, on = on, tongues = 6, tone = HELL, smoke = 1, embers = 2, light = 1 })
			end
		end
		-- the floor on both sides boils up and goes on burning
		local n = if d.low then 6 else 14
		for i = 1, n do
			local x = (i - 0.5) / n
			local own = h - 0.14 * x
			local fade = 1 - Ease.at(h, 1.4 + 0.4 * x, 2.1)
			if own > 0 and fade > 0 then
				local spot = line * CFrame.new(0, 0, -range * x)
				d:box(spot, Vector3.new(6 * Ease.outQuint(math.min(1, own * 6)) * (0.8 + 0.4 * Ease.rand(i)), 0.1, range / n * 1.1), INK, 0.94 * fade, "basalt")
				d:box(spot * CFrame.new(0.5 * (i % 2 - 0.5), 0.05, 0) * CFrame.Angles(0, 0.16 * (if i % 2 == 0 then 1 else -1), 0), Vector3.new((0.7 - 0.4 * Ease.at(h, 0.6, 2)) * fade, 0.1, range / n * 1.05), HELL.vein[3]:Lerp(HELL.vein[2], Ease.at(h, 0.3, 1.7)), fade)
				local lick = (t * 1.6 + Ease.rand(i * 3)) % 1
				Blaze.tongue(d, (spot * CFrame.new(if i % 2 == 0 then 2.6 else -2.6, 0, 0)).Position, UP + line.RightVector * (if i % 2 == 0 then 0.35 else -0.35), (6.5 - 3.4 * Ease.at(h, 0.5, 1.6)) * fade * (0.7 + 0.5 * Ease.rand(i * 7)), lick, t, i, HELL, i % 3 == 0)
			end
		end
		if h < 0.5 then
			S.scraps(d, S.chest(c.to), h, { n = 14, seed = 8, speed = 30, up = 14, size = 1.2, life = 1, color = SOOT, color2 = EMBER, fall = 14 })
			Blaze.blast(d, S.chest(c.to), h, 15, HELL)
			pulse(d, CFrame.new(Vector3.new(c.to.X, floor + 0.1, c.to.Z)), Ease.at(h, 0, 0.4), 2, 15, 2.4, 1)
		end
	end,
	cues = { { 0.1, "sound", "overlord.breath" }, { "hit", "sound", "overlord.burn" }, { "hit", "sound", "overlord.blast" }, { "hit", "shake", 0.6 }, { "hit", "haze", 0.4 }, { "hit", "split", 0.4 } },
}

-- ───── Falling Crown ─────
-- the pieces of its crown come back out of the sky, one after the other, each as big as a house
Overlord["overlord.crownfall"] = {
	length = function(c: any): number
		return S.last(c) + 1.7
	end,
	move = behind(0, 60, 17, 0.5),
	draw = function(d: D, t: number, c: any)
		local spots = c.spots or { c.to }
		local gap, r = c.attack.gap or 0.14, (c.attack.radius or 6)
		-- they leave: five sparks go up from its head
		local crown: Vector3 = c.socket("Crown").Position
		local go = Ease.at(t, c.hit * 0.34, c.hit * 0.74)
		if go > 0 and go < 1 then
			for i = 1, 5 do
				local a = i / 5 * 2 * math.pi + t * 9
				local foot = Vector3.new(crown.X + math.cos(a) * 1.6, crown.Y - 4 + 30 * go * go, crown.Z + math.sin(a) * 1.6)
				d:lick(foot, foot + UP * 2, foot + UP * 5, foot + UP * 8, 0.2, 1.2, HELL.body, SPIN, 1 - go, "soft")
			end
		end
		for i = 1, #spots do
			local at: Vector3 = S.ground(c, spots[i], 0.1).Position
			local own = t - (c.hit + (i - 1) * gap)
			local s = r * (0.62 + 0.12 * (i % 3))
			local lean = CFrame.Angles(0.24 * (Ease.rand(i * 3) - 0.5), Ease.rand(i) * 6, 0.5 * (Ease.rand(i * 7) - 0.5))
			if own < 0 then
				local x = Ease.at(own, -0.62, 0)
				if x > 0 then
					d:ring(CFrame.new(at + UP * 0.06), r * (1.7 - 0.7 * x), 0.4 + 0.4 * x, HELL.vein[3], x)
					d:disc(at + UP * 0.03, r * x, HELL.vein[2], 0.45 * x)
				end
				local fall = Ease.at(own, -0.3, 0)
				if fall > 0 then
					local cf = CFrame.new(at) * lean
					local p = cf * CFrame.new(0, 64 * (1 - fall), 0)
					shard(d, p, s, 0.8, 1)
					local tail = (p * CFrame.new(0, s * 1.8, 0)).Position
					local up = cf.UpVector
					d:lick(tail, tail + up * 8, tail + up * 16, tail + up * 26, s * 1.7, 0.4, HELL.body, JET, 1, "soft")
					d:lick(tail, tail + up * 6, tail + up * 10, tail + up * 15, s * 0.9, 0.2, HELL.heart, JET, 1, "soft")
					d:light(p.Position, HELL.glow, 26, 2)
				end
			else
				local gone = Ease.at(own, 1.0, 1.5)
				if gone < 1 then
					shard(d, CFrame.new(at - UP * (s * 0.5 + 2 * s * gone * gone)) * lean, s, 0.7 * (1 - Ease.at(own, 0, 0.8)), 1)
				end
				Blaze.veins(d, at + UP * 0.08, r * 1.25, 1.5 * Ease.outCubic(Ease.at(own, 0, 0.16)), { arms = 5, steps = 3, seed = i, wide = 0.04, heat = 1 - 0.7 * Ease.at(own, 0, 0.8), alpha = 1 - Ease.at(own, 0.9, 1.4), t = t, tone = HELL, bare = true })
				if own < 0.6 then
					Blaze.column(d, at, t, Ease.at(own, 0, 0.6), r * 0.24, r * 2.6, i * 3, false, HELL)
					pulse(d, CFrame.new(at + UP * 0.14), Ease.at(own, 0, 0.34), r * 0.3, r * 1.7, 1.8, 1)
					S.scraps(d, at + UP, own, { n = 6, seed = i * 5, speed = 22, up = 13, size = 1, life = 0.6, color = SOOT, color2 = INK, fall = 34 })
				end
				Blaze.blast(d, at + UP * 0.5, own, r * 1.7, HELL)
			end
		end
	end,
	cues = { { 0.12, "sound", "overlord.breath" }, { "hit", "sound", "overlord.slam" }, { "hit", "shake", 0.5 }, { "last", "sound", "overlord.hand" }, { "last", "shake", 0.55 }, { "last", "split", 0.4 } },
}

-- ───── Wings of Ash ─────
-- all four wings come forward at once, and the wind they make is on fire
local storm = behind(26, 66, 15, 0.55)
Overlord["overlord.wingstorm"] = {
	length = function(c: any): number
		return c.hit + 1.5
	end,
	move = storm,
	draw = function(d: D, t: number, c: any)
		local here = (storm(c.hit, c) or c.root).Position
		local range, angle = math.min(c.attack.range or 40, (here - Vector3.new(c.to.X, here.Y, c.to.Z)).Magnitude + 15), c.attack.angle or 110
		local floor = S.ground(c, here, 0.14).Position
		local dir = flat(c.to - floor, c.root.LookVector)
		local root = CFrame.lookAt(floor, floor + dir)
		local h = t - c.hit
		if h < 0 then
			-- the air is pulled in under the wings
			local x = Ease.at(t, c.hit * 0.3, c.hit)
			for i = 1, if d.low then 5 else 10 do
				local own = (t * 1.5 + Ease.rand(i)) % 1
				local turn = math.rad(-80 + 160 * Ease.rand(i * 3))
				local way = (root * CFrame.Angles(0, turn, 0)).LookVector
				local from = floor + way * (24 - 18 * own) + UP * (1 + 9 * Ease.rand(i * 7))
				d:lick(from, from - way * 3, from - way * 6 + UP, from - way * 9 + UP * 2, 0.9, 0.2, HELL.edge, SPIN, 0.7 * x * Ease.bump(own), "dark")
			end
			d:emit("embers", root * CFrame.new(0, 3, -10), Vector3.new(24, 4, 20), 1.2, 2 * x)
			d:light(c.socket("Heart").Position, HELL.glow, 26, 1.2 * x)
			return
		end
		local x = Ease.outQuad(Ease.at(h, 0, 0.62))
		local fade = 1 - Ease.at(h, 0.4, 0.85)
		local r = 5 + (range - 5) * x
		-- the wall of fire
		if fade > 0 then
			local n = if d.low then 8 else 17
			for row = 0, if d.low then 0 else 1 do
				for i = 1, n do
					local s = i * 1.7 + row * 31
					local turn = math.rad(angle * ((i - 0.5) / n - 0.5) + 3 * math.sin(t * 9 + i))
					local way = (root * CFrame.Angles(0, turn, 0)).LookVector
					local own = (t * 2.8 + Ease.rand(s)) % 1
					Blaze.tongue(d, floor + way * math.max(2, r - row * 5), UP * 0.8 + way * 0.8, (10 - 3 * row) * (0.7 + 0.5 * Ease.rand(s + 2)) * fade, 0.14 + own * 0.76, t, s, HELL, i % 2 == 0)
				end
			end
			for i = 0, 5 do
				local turn = math.rad(angle * ((i + 0.5) / 6 - 0.5))
				local cf = root * CFrame.Angles(0, turn, 0) * CFrame.new(0, 2, -r)
				d:emit("blaze", cf, Vector3.new(r * math.rad(angle) / 6, 1.4, 3), 2.6, 1.6 * fade, HELL.pour)
				if i % 2 == 0 then
					d:emit("roll", cf * CFrame.new(0, -1, 3), Vector3.new(r * 0.4, 0.6, 3), 2.4, 0.3 * fade)
				end
			end
			d:light((root * CFrame.new(0, 5, -r * 0.8)).Position, HELL.glow, 34, 1.3 * fade)
		end
		-- four strokes in the air, one for each wing: long bands of fire that bend round the front
		if h < 0.5 then
			for i = 0, 3 do
				local flip = if i % 2 == 0 then 1 else -1
				local own = Ease.at(h, 0.03 * i, 0.4 + 0.03 * i)
				if own > 0 and own < 1 then
					local far = 7 + 24 * Ease.outQuad(own)
					local high = 3 + 5 * math.floor(i / 2)
					local function p(deg: number, y: number): Vector3
						return (root * CFrame.Angles(0, math.rad(flip * deg), 0) * CFrame.new(0, y, -far)).Position
					end
					local a, b, m, e = p(62, high + 6), p(26, high + 1.5), p(-6, high), p(-34, high + 2.5)
					local w = 5.4 * Ease.bump(0.12 + 0.88 * own)
					d:lick(a, b, m, e, w * 0.5, w * 1.2, HELL.edge, SPIN, 0.9 * (1 - own), "dark")
					d:lick(a, b, m, e, w * 0.3, w * 0.8, HELL.body, SPIN, 1 - own * own, "soft")
					d:lick(a, b, m, e, w * 0.05, w * 0.16, EDGE, SPIN, 1 - own * own, "hard")
				end
			end
			S.scraps(d, floor + dir * 6 + UP * 4, h, { n = 14, seed = 5, speed = 34, up = 10, size = 1.3, life = 1, color = SOOT, color2 = EMBER, fall = 8 })
		end
		-- what it passed glows for a while
		for i = 1, 3 do
			local far = range * (0.26 + 0.3 * (i - 1))
			local own = h - 0.1 * i
			if own > 0 then
				local left = 1 - Ease.at(own, 0.2, 1.2)
				d:ring(root * CFrame.new(0, 0.02 * i, 0), far, 1.6 * left, INK, 0.9 * left, angle, "smooth")
				d:ring(root * CFrame.new(0, 0.06 + 0.02 * i, 0), far, 0.4 * left, HELL.vein[3]:Lerp(HELL.vein[2], Ease.at(own, 0, 0.7)), left, angle)
			end
		end
		d:emit("ash", root * CFrame.new(0, 6, -range * 0.4), Vector3.new(range, 6, range * 0.7), 1.6, 3 * (1 - Ease.at(h, 0.6, 1.4)))
	end,
	cues = { { 0.1, "sound", "overlord.wings" }, { "hit", "sound", "overlord.wave" }, { "hit", "shake", 0.6 }, { "hit", "haze", 0.3 }, { "hit", "split", 0.3 } },
}

-- ───── Crown of Cinders ─────
-- six points of black iron stab up around the enemy and make a crown; then it pulls the crown shut
local function crown(d: D, t: number, c: any)
	local at: Vector3 = S.hit(c, 1).at
	local r = c.attack.radius or 11
	local one, two = S.hit(c, 1).t, S.last(c)
	-- the ground knows it first
	if t < one then
		local x = Ease.at(t, one * 0.25, one)
		Blaze.veins(d, at + UP * 0.14, r * 0.95, 1.4 * Ease.outCubic(x), { arms = 9, seed = 5, wide = 0.022, heat = 0.1 + 0.5 * x, t = t, tone = HELL })
		d:ring(CFrame.new(at + UP * 0.2), r * (1.3 - 0.3 * x), 0.24 * x, HELL.vein[3], x)
		for i = 1, 6 do
			local a = i / 6 * 2 * math.pi + 0.3
			d:ball(at + Vector3.new(math.cos(a), 0.02, math.sin(a)) * r * 0.66, Vector3.new(1.5, 0.3, 1.5) * x, HELL.vein[2]:Lerp(HELL.vein[3], x), x)
		end
		d:light(at + UP * 2, EMBER, r * 2, 1.2 * x)
		return
	end
	local h, z = t - one, t - two
	local up = Ease.outQuint(Ease.at(h, 0, 0.13))
	local shut = Ease.inCubic(Ease.at(t, two - 0.13, two))
	local gone = Ease.at(z, 0.2, 0.55)
	-- we look in between two of its points
	local look = S.eye(d, c).Position - at
	local first = math.atan2(look.Z, look.X) + math.pi / 6
	for i = 1, 6 do
		local a = i / 6 * 2 * math.pi + first
		local out = Vector3.new(math.cos(a), 0, math.sin(a))
		thorn(d, c, at + out * r * (0.72 - 0.1 * shut), out, up * (1 - gone), r * 0.36, r * (1.15 + 0.25 * (i % 2)), 0.4 - 0.95 * shut, math.max(0.8 * (1 - Ease.at(h, 0, 0.4)), shut), 1 - gone * gone)
	end
	if h < 0.6 then
		pulse(d, CFrame.new(at + UP * 0.18), Ease.at(h, 0, 0.36), r * 0.4, r * 1.4, 2.4, 1)
		d:sparks(at + UP, h, { n = 22, seed = 2, color = HOT, color2 = EMBER, speed = 30, spread = 0.5, gravity = 40, size = 0.34, long = 4, life = 0.6 })
		Blaze.blast(d, at + UP * 0.4, h, r, HELL)
		S.scraps(d, at + UP, h, { n = 10, seed = 4, speed = 26, up = 15, size = 1.1, life = 0.8, color = SOOT, color2 = INK, fall = 40 })
	end
	if z >= 0 then
		Blaze.column(d, at, t, Ease.at(z, 0, 0.9), r * 0.36, r * 3, 3, true, HELL)
		Blaze.blast(d, at + UP * r * 0.3, z, r * 1.6, HELL)
		if z < 0.12 then
			d:emit("burst", at + UP * r * 0.6, r * 0.3, r * 0.16, 1, HELL.heart)
		end
		pulse(d, CFrame.new(at + UP * 0.2), Ease.at(z, 0, 0.42), r * 0.3, r * 1.8, 3, 1)
		S.scraps(d, at + UP * 2, z, { n = 14, seed = 9, speed = 28, up = 15, size = 1.3, life = 1.1, color = SOOT, color2 = EMBER, fall = 9 })
		-- the mark stays over the place for a moment
		if z > 0.12 and z < 1.3 then
			local x = (z - 0.12) / 1.18
			local eye = S.eye(d, c).Position
			local spot = at + UP * r * (1.25 + 0.3 * x)
			mark(d, CFrame.lookAt(spot, Vector3.new(eye.X, spot.Y, eye.Z)), r * (0.3 + 0.06 * x), Ease.at(x, 0, 0.2), (1 - x) ^ 0.8)
		end
	end
end
local function crownEnd(c: any): number
	return S.last(c) + 1.4
end
Overlord["overlord.special"] = {
	length = crownEnd,
	move = behind(0, 52, 17, 0.4),
	draw = function(d: D, t: number, c: any)
		crown(d, t, c)
		-- the fists
		local x = Ease.at(t, S.hit(c, 1).t, S.hit(c, 1).t + 0.34)
		for _, hand in { "ClawL", "ClawR" } do
			pulse(d, S.ground(c, c.socket(hand).Position, 0.14), x, 1, 7, 1.4, 1)
		end
	end,
	cues = { { 0.1, "sound", "overlord.breath" }, { "hit", "sound", "overlord.crown" }, { "hit", "shake", 0.5 }, { "last", "sound", "overlord.slam" }, { "last", "stop", 0.07 }, { "last", "impact", 0.05 }, { "last", "split", 0.5 }, { "last", "shake", 0.7 } },
}

-- ───── Burn the Page ─────
-- the clock of the scene:
-- 0.00 a hole burns through the page of the world, and something wrapped in black wings rises out of it, horns and crown first
-- 0.58 the four wings open and fill the sky. Dark red cracks run out under everyone
-- 1.00 its face: the horns turn white, every spark on the field goes into the crack in its chest. 1.52 it roars
-- 2.20 both fists: the pillar. 2.70 the wall of fire
-- 3.00 the crown leaves its head; 3.40 it lands around everyone, as big as a town. 4.10 it closes, and nothing is left but fire
local BIG = 4.1
local BACK = 28
local HIT, SHOCK, LAST, SHUT, OVER = 2.2, 2.7, 3.4, 4.1, 4.8
local LEAVE, GONE = 4.14, 4.5 -- the player gets the camera back at 4.8, and must not find a giant in front of it
local PIT = 22
local SINK = -9 -- it does not climb out all the way
local RIM = 25 -- how far from the middle the great crown stands

-- the great crown: six places on a circle, and the one towards us is empty. fall: 0 in the sky, 1 on the ground
local POINTS = { { 180, 1.22 }, { 60, 0.82 }, { 240, 1.02 }, { 120, 0.94 }, { 300, 0.9 } }
local function greatCrown(d: D, c: any, f: CFrame, fall: number, shut: number, hot: number, sink: number, alpha: number)
	local rim = RIM * (1 - 0.42 * shut)
	for i, one in POINTS do
		local x = math.clamp(fall * 1.25 - 0.05 * i, 0, 1)
		if x > 0 then
			local turn = math.rad(one[1])
			local out = f:VectorToWorldSpace(Vector3.new(math.sin(turn), 0, -math.cos(turn)))
			local high = 78 * (1 - x) - 26 * sink
			local at = f.Position + out * rim + UP * (0.2 + high)
			thorn(d, c, at + UP * 3.4, out, 1, 13, 27 * one[2], 0.16 - 0.75 * shut, hot, alpha, true)
			-- the band under it
			local side = Vector3.new(-out.Z, 0, out.X)
			local cf = CFrame.lookAt(at + UP * 2.2, at + UP * 2.2 - out)
			for k = -1, 1 do
				local leg = CFrame.lookAt(cf.Position + side * k * 7.4 - out * math.abs(k) * 1.1, cf.Position + side * k * 7.4 - out * math.abs(k) * 1.1 - (out + side * k * 0.3).Unit)
				d:box(leg, Vector3.new(7.8, 5, 1.8), GOLD:Lerp(INK, 0.55), alpha, "steel")
				d:box(leg * CFrame.new(0, 2.6, 0), Vector3.new(7.8, 0.4, 2.0), HELL.vein[2]:Lerp(HELL.vein[3], hot), alpha)
			end
			d:ball(cf * CFrame.new(0, 0.4, -0.8), Vector3.new(2, 3.2, 1.5), HELL.vein[2]:Lerp(HELL.vein[3], hot), alpha)
			if x < 1 then
				local tail = at + UP * 8
				d:lick(tail, tail + UP * 14, tail + UP * 26, tail + UP * 44, 17, 3, HELL.body, JET, 1, "soft")
				if not d.low then
					d:lick(tail, tail + UP * 10, tail + UP * 18, tail + UP * 28, 8, 1.4, HELL.heart, JET, 1, "soft")
				end
			end
		end
	end
end

local function burnThePage(d: D, t: number, c: any)
	local f = Steps.stage(c)
	local mid = f.Position
	local base = (f * CFrame.new(0, 0, BACK)).Position
	-- ── the hole it climbs out of, hangs over, and falls back into at the end
	do
		local open = Ease.outCubic(Ease.at(t, 0, 0.42))
		local calm = 1 - 0.5 * Ease.at(t, 0.8, 1.2) + 0.5 * Ease.at(t, LEAVE - 0.1, LEAVE + 0.1)
		local on = open * (1 - Ease.at(t, GONE - 0.05, GONE + 0.2))
		local r = PIT * on
		if on > 0.02 then
			-- broken slabs lean outward round a pit of light
			local n = if d.low then 7 else 13
			d:post(CFrame.new(base + UP * 0.3), r * 2.1, 0.1, HELL.vein[2], 1)
			d:post(CFrame.new(base + UP * 0.36), r * 1.5, 0.1, HELL.vein[3], 1)
			d:post(CFrame.new(base + UP * 0.42), r * 0.8, 0.1, HELL.vein[4], 1)
			for i = 1, n do
				local s = i * 2.3
				local a = (i + 0.5 * Ease.rand(s)) / n * 2 * math.pi
				local out = f:VectorToWorldSpace(Vector3.new(math.cos(a), 0, math.sin(a)))
				local cf = CFrame.lookAt(base + out * r * (1.02 + 0.12 * Ease.rand(s + 1)) + UP * 0.8, base + UP * 0.8) * CFrame.Angles(math.rad(18 + 26 * Ease.rand(s + 2)), (Ease.rand(s + 3) - 0.5) * 0.6, 0)
				d:box(cf, Vector3.new(r * 0.46, 1.9, r * (0.34 + 0.2 * Ease.rand(s + 4))), hex("241B20"), 1, "rock")
			end
			for i = 1, if d.low then 4 else 7 do
				-- behind it the fire stands high, in front it is low, so we always see who hangs there
				local a = i / 7 * 2 * math.pi + 0.3
				local out = f:VectorToWorldSpace(Vector3.new(math.cos(a), 0, math.sin(a)))
				local back = 0.5 + 0.5 * math.sin(a)
				Blaze.fire(d, base + out * r * 0.86, t, { wide = r * 0.5, high = (6 + 15 * back) * calm, seed = i, on = on, tongues = 2, smoke = 0, embers = if i % 2 == 0 then 1 else 0, tone = HELL, light = 0 })
			end
			d:light(base + UP * 7, HELL.glow, 60, 1.8 * on * calm)
			d:emit("soot", CFrame.new((f * CFrame.new(0, 14, BACK + 14)).Position), Vector3.new(r * 2, 2, 4), 6, 0.9 * on)
		end
		if t < 1.2 then
			S.scraps(d, base + UP * 2, t - 0.1, { n = 14, seed = 21, speed = 60, up = 58, size = 2.6, life = 1.3, color = SOOT, color2 = EMBER, fall = 20 })
		end
	end
	-- ── the wings open: the wind of it goes over the field
	local gust = Ease.at(t, 0.6, 1.02)
	if gust > 0 and gust < 1 then
		for i = 0, 2 do
			local own = Ease.at(gust, 0.14 * i, 0.72 + 0.14 * i)
			if own > 0 and own < 1 then
				d:ring(CFrame.new(base + UP * (3 + 7 * i)), 10 + 40 * Ease.outQuad(own), 3 * (1 - own), HELL.vein[if i == 1 then 4 else 3], 0.6 * (1 - own))
			end
		end
		d:emit("roll", CFrame.new(base + UP), Vector3.new(50, 1, 50), 5, 1.2 * (1 - gust))
	end
	-- ── the whole field is marked: cracks creep out from the middle, dark red, brighter and brighter
	local spread = Ease.at(t, 0.6, 1.3)
	if spread > 0 and t < SHOCK + 0.7 then
		local heat = 0.24 + 0.76 * Ease.at(t, 1.0, HIT) ^ 1.4
		Blaze.veins(d, mid + UP * 0.3, 46, 1.6 * Ease.outQuad(spread), { arms = 9, seed = 2, wide = 0.021 + 0.007 * heat, heat = heat, alpha = 1 - Ease.at(t, SHOCK + 0.25, SHOCK + 0.7), t = t * (1 + heat), tone = HELL, fire = if t > 1.1 and t < HIT then 0.5 + heat else nil })
		if t < HIT then
			for i = 0, 3 do -- this far it reaches
				d:ring(CFrame.new(mid + UP * 0.42) * CFrame.Angles(0, i * math.pi / 2 + t * 0.5, 0), 40 * Ease.outQuad(spread), 0.5 + 0.7 * heat, HELL.vein[if heat > 0.7 then 3 else 2], 0.8 * spread, 68)
			end
			d:light(mid + UP * 5, HELL.glow, 56, 1.6 * heat * spread)
		end
	end
	-- ── breathes in: every spark on the field goes into the crack in its chest
	local heart: Vector3 = c.socket("Heart").Position
	local mouth: Vector3 = c.socket("Mouth").Position
	local inhale = Ease.at(t, 0.92, 1.46)
	if inhale > 0 and t < 1.48 then
		S.rush(d, c, heart, inhale, 40, 3, 20, GLOW, 0.9 * inhale, 6)
		S.rush(d, c, heart, (inhale * 1.7) % 1, 30, 2, 14, WHITE, 0.7 * inhale, 14)
		d:light(heart, HELL.glow, 40, 2 * inhale)
	end
	-- its horns are white from here on: a soft light along each of them
	local white = Ease.at(t, 0.95, 1.4) * (1 - Ease.at(t, GONE - 0.1, GONE))
	if white > 0 then
		local head: CFrame = c.bone("Head")
		for side = -1, 1, 2 do
			local function p(x: number, y: number, z: number): Vector3
				return head.Position + head:VectorToWorldSpace(Vector3.new(side * x, y, z)) * BIG
			end
			d:lick(p(1.6, 1.8, -0.1), p(3.2, 2.2, -0.1), p(3.1, 4.0, -0.5), p(1.9, 5.2, -1.0), 2.6 * BIG * 0.5, 1.4 * BIG * 0.5, HELL.heart, ROUND, 0.8 * white * (0.85 + 0.15 * math.sin(t * 40)), "soft")
		end
	end
	-- ── the roar: fire out of its mouth and out of its chest
	local roar = t - 1.52
	if roar > 0 and roar < 0.66 then
		local x = Ease.at(roar, 0, 0.1) * (1 - Ease.at(roar, 0.46, 0.66))
		local ahead = f:VectorToWorldSpace(Vector3.new(0, 0.5, -1)).Unit
		Blaze.fire(d, mouth, t, { wide = 2.6, high = 15, seed = 40, on = x, tongues = 6, up = ahead, tone = HELL, smoke = 0.4, embers = 2, light = 2 })
		Blaze.fire(d, heart, t, { wide = 4, high = 12, seed = 44, on = x, tongues = 5, up = ahead + UP * 0.6, tone = HELL, smoke = 0, embers = 2, light = 1 })
		for i = 0, 3 do
			local own = Ease.at(roar, i * 0.07, 0.3 + i * 0.07)
			if own > 0 and own < 1 then
				d:ring(Draw.along(mouth + ahead * 34 * Ease.outQuad(own), ahead), 5 + 24 * Ease.outQuad(own), 1.5 * (1 - own), HELL.vein[4], 0.5 * (1 - own))
			end
		end
	end
	-- ── the pillar
	local h = t - HIT
	if h > 0 then
		Blaze.column(d, mid, t, Ease.at(h, 0, 1.16), 11, 86, 1, true, HELL)
		Blaze.blast(d, mid + UP, h, 34, HELL)
		pulse(d, CFrame.new(mid + UP * 0.5), Ease.at(h, 0, 0.4), 6, 40, 4, 0.9)
		if h < 1.2 then
			S.scraps(d, mid + UP * 2, h, { n = 12, seed = 31, speed = 62, up = 62, size = 3, life = 1.15, color = SOOT, color2 = INK, fall = 60 })
			for i = 1, 4 do
				local a = i / 4 * 2 * math.pi + 0.5
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				Blaze.fire(d, mid + out * (9 + 5 * Ease.outQuad(Ease.at(h, 0, 0.5))), t, { wide = 7, high = 24, seed = 60 + i, on = Ease.outQuint(Ease.at(h, 0, 0.12)) * (1 - Ease.at(h, 0.6, 1.1)), tongues = 2, up = UP + out * 0.6, tone = HELL, smoke = 0, embers = 0, light = 0 })
			end
		end
	end
	-- ── the shockwave: a wall of fire that runs over the whole field, and over us
	local s = Ease.at(t, SHOCK, SHOCK + 0.72)
	if s > 0 and s < 1 then
		local r = 10 + 46 * Ease.outQuad(s)
		Blaze.front(d, mid + UP * 0.3, t, r, 17 * (1 - s) ^ 0.5, 1, HELL)
		pulse(d, CFrame.new(mid + UP * 0.5), s, 10, 56, 3.4, 0.9)
	end
	-- ── the crown comes down around everyone
	if t > LAST - 0.34 and t < SHUT + 0.4 then
		local fall = Ease.at(t, LAST - 0.34, LAST + 0.02) ^ 1.6
		local shut = Ease.inCubic(Ease.at(t, SHUT - 0.2, SHUT)) * 0.9 + 0.1 * Ease.at(t, SHUT - 0.5, SHUT - 0.2)
		greatCrown(d, c, f, fall, shut, math.max(0.7 * (1 - Ease.at(t, LAST, LAST + 0.5)), Ease.at(t, SHUT - 0.4, SHUT)), Ease.inQuad(Ease.at(t, SHUT + 0.1, SHUT + 0.4)), 1)
		local k = t - LAST
		if k > 0 and t < SHUT + 0.1 then
			pulse(d, CFrame.new(mid + UP * 0.6), Ease.at(k, 0, 0.5), RIM * 0.7, 56, 5, 0.9)
			for _, one in POINTS do
				local turn = math.rad(one[1])
				local out = f:VectorToWorldSpace(Vector3.new(math.sin(turn), 0, -math.cos(turn)))
				Blaze.blast(d, mid + out * RIM + UP, k, 20, HELL)
				S.scraps(d, mid + out * RIM + UP * 2, k, { n = 4, seed = one[1], speed = 34, up = 36, size = 2.6, life = 0.7, color = SOOT, color2 = INK, fall = 60 })
			end
			-- inside it the floor turns to embers
			local glow = Ease.at(k, 0.05, 0.7)
			d:disc(mid + UP * 0.5, RIM * 0.92, HELL.vein[2], 0.5 * glow)
			d:emit("blaze", CFrame.new(mid + UP), Vector3.new(RIM * 1.3, 0.4, RIM * 1.3), 2.4, 2 * glow, HELL.pour)
			d:light(mid + UP * 8, HELL.glow, 56, 1.4 * glow)
		end
	end
	-- ── it closes
	local z = t - SHUT
	if z > 0 then
		Blaze.column(d, mid, t, Ease.at(z, 0, 0.98), 15, 92, 9, true, HELL)
		for i = 1, 5 do
			local a = i / 5 * 2 * math.pi + 0.52
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			Blaze.column(d, mid + out * 24, t + i, Ease.at(z, 0.03 * i, 0.6 + 0.03 * i), 4.4, 80, i * 3, false, HELL)
		end
		Blaze.blast(d, mid + UP * 2, z, 44, HELL)
		pulse(d, CFrame.new(mid + UP * 0.6), Ease.at(z, 0, 0.6), 8, 56, 6, 0.9)
		S.scraps(d, mid + UP * 5, z, { n = 16, seed = 12, speed = 74, up = 50, size = 3.4, life = 0.95, color = SOOT, color2 = INK, fall = 50 })
		if not c.calm and z < 0.12 then
			local eye = d.eye
			local way = eye.RightVector
			local spot = mid + UP * 14
			local w = 90 * Ease.outQuad(z / 0.12)
			d:lick(spot - way * w, spot - way * w * 0.3, spot + way * w * 0.3, spot + way * w, w * 1.6, w * 1.6, HELL.body, ROUND, 0.6 * (1 - z / 0.12), "soft")
		end
	end
end

-- ───── its own world: the first library, still burning ─────
-- a hole is burnt through the sky behind it. At its sides stand the books of the library, tall as towers, on fire; behind it they have fallen
local BOOKS = { { 104, 16, 46, -6 }, { 256, 16, 48, 7 }, { 84, 15, 38, 8 }, { 277, 15, 40, -6 }, { 152, 15, 15, 9 }, { 207, 15, 17, -8 }, { 62, 15, 52, -5 }, { 299, 16, 50, 5 }, { 40, 17, 42, 5 }, { 0, 15, 34, -7 }, { -38, 17, 46, 4 } }
-- from the edge of the hole to its middle: how wide, its colour, and its colour when the horns are white
local HOLE = {
	{ 1.0, hex("240A0B"), hex("300E0D") }, { 0.965, hex("9A2A14"), hex("C8481E") }, { 0.945, hex("86230F"), hex("AE3A18") }, { 0.9, hex("701C10"), hex("942E16") },
	{ 0.84, hex("661810"), hex("862814") }, { 0.76, hex("6C1B10"), hex("8E2C15") }, { 0.66, hex("7A2112"), hex("A03618") }, { 0.55, hex("8A2914"), hex("B5441C") },
	{ 0.44, hex("9A3317"), hex("CA5622") }, { 0.33, hex("AC401A"), hex("DC6C2B") }, { 0.21, hex("BC4E1F"), hex("EA8638") },
}
local function world(d: D, t: number, c: any)
	local place = c.realm
	if not place then
		return
	end
	local Realm = Kit.Realm
	local mid = place.at.Position
	-- the floor is burnt stone, and the fire is still under it
	if place.open > 0.05 then
		local spot, reach = Realm.blot(place, place.open)
		d:post(CFrame.new(spot + UP * 0.1), math.max(1, reach * 2 - 5), 0.24, hex("5A1A12"), 1, "lava")
	end
	local open = Ease.outCubic(Ease.at(t, 0.05, 0.7)) * (1 + 0.12 * Ease.at(t, 0.7, OVER)) * place.sky
	local size = 31 * open
	if size > 0.3 then
		-- it always looks at us. The page is black at the edge of the hole, then it glows, and inside it is all fire
		local spot = Realm.edge(place, 180, 36, 8).Position
		local plane = CFrame.lookAt(spot, d.eye.Position)
		local stand = CFrame.Angles(math.rad(90), 0, 0)
		local heat = Ease.at(t, 0.9, 1.5)
		local side = plane.RightVector
		for k, one in { { 2.3, HAZE, 0.85 }, { 1.7, DEEP, 0.6 } } do
			local r = size * (one[1] :: number) * (1 + 0.02 * math.sin(t * 7 + k))
			local at = plane.Position - plane.LookVector * (3 - 0.6 * k)
			d:lick(at - side * r, at - side * r * 0.3, at + side * r * 0.3, at + side * r, r * 2, r * 2, one[2] :: { Color3 }, ROUND, one[3] :: number, "soft")
		end
		for k, one in HOLE do
			local r = size * (one[1] :: number) * (1 + 0.012 * math.sin(t * (5 + k) + k * 2))
			d:post(plane * CFrame.new(size * 0.02 * math.sin(k * 2.4), -size * 0.026 * (k - 1), -0.2 * k) * stand, r * 2, 0.2, (one[2] :: Color3):Lerp(one[3] :: Color3, heat), 1, "neon")
		end
		-- the edge of the page curls and burns
		local n = if d.low then 6 else 13
		for i = 1, n do
			local own = t * (0.9 + 0.4 * Ease.rand(i)) + Ease.rand(i * 3)
			local a = (i + 0.7 * Ease.rand(i + math.floor(own))) / n * 2 * math.pi
			local dir = Vector3.new(math.cos(a), math.sin(a), 0)
			local foot = plane * CFrame.new(dir * size * 0.95 + Vector3.new(0, 0, -3))
			Blaze.tongue(d, foot.Position, plane:VectorToWorldSpace(dir + Vector3.new(0, 0.55, 0)), size * (0.4 + 0.4 * Ease.rand(i * 1.9)) * (0.8 + 0.4 * heat), own % 1, t, i, HELL, i % 3 ~= 0)
			if i % 2 == 1 then
				-- fire crawls round the rim, so that it never shows a clean line
				local at = plane * CFrame.new(Vector3.new(math.cos(i / n * 2 * math.pi), math.sin(i / n * 2 * math.pi), 0) * size * 0.95 + Vector3.new(0, 0, -3.4))
				d:emit("blaze", at, Vector3.new(size * 0.4, size * 0.3, 1), size / 7, 1.1 * open, HELL.body)
			end
		end
	end
	-- smoke climbs along the whole horizon
	for i = 0, 3 do
		local a = 180 + (i - 1.5) * 48
		d:emit("soot", Realm.edge(place, a, 10, 7), Vector3.new(34, 6, 3), 8, 0.9 * place.sky)
	end
	d:emit("embers", CFrame.new(mid + UP * 4), Vector3.new(80, 6, 80), 3, 5 * place.sky)
	d:emit("ash", CFrame.new(mid + UP * 30), Vector3.new(80, 20, 80), 3, 4 * place.sky)
	for i, one in BOOKS do
		if not (d.low and i > 6) then
			local wide, high = one[2], one[3] * place.sky
			local cf = Realm.edge(place, one[1], high * 0.5 - 2, 6 + 2 * (i % 2)) * CFrame.Angles(0, 0, math.rad(one[4]))
			d:box(cf, Vector3.new(wide, high, 5), hex("181015"), 1, "slate")
			for k = -1, 1, 2 do
				d:box(cf * CFrame.new(0, high * (0.3 * k + 0.06), -2.6), Vector3.new(wide * 1.03, high * 0.03, 0.5), hex("5A3A22"), 1, "steel")
			end
			if not d.low and i < 9 then
				-- the fire has cracked its spine open
				local spine = cf * CFrame.new(0, high * 0.06, -2.7)
				for k = -1, 1, 2 do
					local a = (spine * CFrame.new(wide * 0.3 * k, high * (0.26 + 0.1 * k), 0)).Position
					local b2 = (spine * CFrame.new(wide * -0.18 * k, high * (-0.24 + 0.08 * k), 0)).Position
					local bend = spine.RightVector * wide * 0.4 * k
					d:lick(a, a:Lerp(b2, 0.3) - bend, a:Lerp(b2, 0.7) + bend, b2, 0.5, 1.5, SEAM, STREAK, 0.75 + 0.25 * math.sin(t * 5 + i + k), "soft")
				end
			end
			Blaze.fire(d, (cf * CFrame.new(0, high * 0.48, -1)).Position, t, { wide = wide * 0.7, high = 13 * place.sky, seed = i * 2, tongues = if i < 7 then 2 else 0, smoke = 0, embers = 0, tone = HELL, light = 0 })
		end
	end
end

Overlord["overlord.ultimate"] = {
	hit = HIT,
	length = OVER,
	blows = { 0, SHOCK - HIT, LAST - HIT, SHUT - HIT },
	scene = {
		realm = {
			sky = { "C8501E", "B43E1A", "8E2A17", "4A1611" },
			floor = { "140C0E" },
			rim = "FF7A2E",
			things = world,
		},
		beast = function(t: number, c: any): (CFrame, number)
			local rise = Ease.outCubic(Ease.at(t, 0.04, 0.66))
			local tremble = if t < 0.6 then 0.5 * math.sin(t * 61) * (1 - rise) else 0
			local drop = Ease.inCubic(Ease.at(t, LEAVE, GONE))
			return Steps.stage(c) * CFrame.new(tremble, SINK - 78 * (1 - rise) - 86 * drop, BACK), BIG
		end,
		camera = function(t: number, c: any): (Vector3, Vector3, number, number?)
			local f = Steps.stage(c)
			local function at(x: number, y: number, z: number): Vector3
				return (f * CFrame.new(x, y, z)).Position
			end
			if t < 1.0 then
				-- from the ground, between the enemies: something black and wrapped up keeps getting taller. Then it opens its wings,
				-- and we have to fall back to see all of it
				local x = Ease.smooth(Ease.at(t, 0, 0.5))
				local out = Ease.outCubic(Ease.at(t, 0.42, 0.95))
				return at(9 - 5 * x - 4 * out, 2.4 + 0.6 * x, -14 + 2 * x - 30 * out), at(0, 6 + 34 * Ease.outQuad(Ease.at(t, 0.02, 0.5)) - 8 * out, BACK), 72 + 6 * out, math.rad(-3 * x + 3 * out)
			elseif t < 1.5 then
				-- its face, while the horns turn white
				local x = Ease.at(t, 1.0, 1.5)
				local head = (c.bone("Head") * CFrame.new(0, 1.2, -0.4)).Position
				return head + f:VectorToWorldSpace(Vector3.new(17 - 11 * Ease.smooth(x), -8 + 3 * x, -31 + 5 * x)), head + UP * (2 - 2 * x), 60 - 6 * x, math.rad(5 - 4 * x)
			elseif t < 2.06 then
				-- it roars, wings from one end of the sky to the other, and the enemies are ants between us
				local x = Ease.outCubic(Ease.at(t, 1.5, 2.06))
				return at(-9 - 3 * x, 3 + 1.6 * x, -31 - 9 * x), at(0, 29 + 2 * x, 28), 78, math.rad(-1.5)
			elseif t < SHOCK - 0.02 then
				-- from the side: how big it is, and how much bigger the pillar
				local x = Ease.outQuad(Ease.at(t, 2.06, SHOCK))
				return at(45 + 2 * x, 8 + 2 * x, -20 + 2 * x), at(0, 26 + 3 * x, 14), 80, math.rad(-2)
			elseif t < LAST - 0.3 then
				-- in front, low: the wall of fire goes over us, and behind it the crown leaves its head
				local x = Ease.at(t, SHOCK, LAST - 0.3)
				return at(-14 - 3 * x, 5 + 3 * x, -44 - 3 * x), at(0, 27 + 4 * x, 16), 78, math.rad(2)
			elseif t < SHUT - 0.02 then
				-- in front of the gap: five points as tall as towers, everyone between them, and it looks down over them
				local x = Ease.outCubic(Ease.at(t, LAST - 0.3, SHUT))
				return at(9 - 6 * x, 27 - 6 * x, -51 + 2 * x), at(0, 19 - 3 * x, 6), 80, math.rad(3 - 3 * x)
			end
			-- and out, over the burning field
			local x = Ease.outCubic(Ease.at(t, SHUT - 0.02, OVER))
			return at(-14 - 8 * x, 12 + 14 * x, -47 + 2 * x), at(0, 26 - 12 * x, 7), 78, 0
		end,
		dim = function(t: number): number
			return 0.2 * Ease.at(t, 0, 0.3) * (1 - Ease.at(t, 4.2, OVER))
		end,
		tint = function(t: number): (Color3, number)
			return hex("C01830"), 0.08 * Ease.at(t, 0.8, 1.9) * (1 - Ease.at(t, 4.1, OVER))
		end,
	},
	draw = burnThePage,
	stay = 12,
	-- a crater of broken stone, ground that burns, the ruins of the great crown cooling down round it, and the ghost of the mark
	after = function(d: D, t: number, c: any, depth: any)
		local f = Steps.stage(c)
		local mid = f.Position
		local long = if depth then depth.after else 12
		local r = if depth then depth.radius else 26
		Blaze.crater(d, mid, t - 0.04, 11, long, 0.7, HELL)
		local last = SHUT - HIT
		local on = Ease.outCubic(Ease.at(t, 0.5, 1)) * (1 - Ease.at(t, long - 0.7, long))
		Blaze.field(d, mid, t, r, on, HELL, 1 - 0.7 * Ease.at(t, 2.6, 4.4))
		local since = t - last
		if since > 0.3 then
			-- what is left of the crown leans out of the ground
			local up = Ease.outQuint(Ease.at(since, 0.3, 0.6)) * (1 - Ease.inQuad(Ease.at(t, long - 1.3, long - 0.2)))
			for i, one in POINTS do
				local turn = math.rad(one[1])
				local out = f:VectorToWorldSpace(Vector3.new(math.sin(turn), 0, -math.cos(turn)))
				thorn(d, c, mid + out * r * 0.8, out, up, 5.4, 12.5 * one[2], 0.3 + 0.24 * Ease.rand(i * 3), 0.5 * (1 - Ease.at(since, 0.4, 2.4)), 1, true)
			end
		end
		if since > 0.35 and since < 4 then
			local x = (since - 0.35) / 3.65
			local flick = 0.86 + 0.14 * math.sin(t * 31)
			local eye = S.eye(d, c).Position
			local spot = mid + UP * (15 + 5 * x)
			mark(d, CFrame.lookAt(spot, Vector3.new(eye.X, spot.Y, eye.Z)), 3.8 + 1.0 * x, Ease.at(x, 0, 0.16), 0.85 * (1 - x) ^ 0.7 * flick)
			d:emit("embers", CFrame.new(spot), Vector3.new(14, 16, 14), 1.4, 2 * (1 - x))
		end
	end,
	cues = {
		{ 0.02, "sound", "overlord.burn" }, { 0.1, "shake", 0.25 }, { 0.3, "sound", "overlord.rumble" }, { 0.6, "sound", "overlord.wings" }, { 0.62, "shake", 0.6 }, { 0.62, "haze", 0.3 },
		{ 0.8, "vignette", 0.5, "4A060C" }, { 0.98, "sound", "overlord.breath" }, { 1.5, "sound", "overlord.roar" }, { 1.5, "shake", 0.8 }, { 1.52, "split", 1 }, { 1.52, "haze", 0.6 },
		{ HIT - 0.22, "sound", "hush" }, { "hit", "sound", "overlord.boom" }, { "hit", "impact", 0.07 }, { "hit", "stop", 0.09 }, { "hit", "shake", 1 }, { "hit", "split", 0.7 }, { "hit", "haze", 0.6 },
		{ SHOCK, "sound", "overlord.wave" }, { SHOCK, "shake", 0.6 }, { LAST - 0.36, "sound", "overlord.write" },
		{ LAST, "sound", "overlord.hand" }, { LAST, "sound", "overlord.slam" }, { LAST, "stop", 0.06 }, { LAST, "shake", 1 }, { LAST, "split", 0.6 },
		{ SHUT, "sound", "overlord.blast" }, { SHUT, "sound", "overlord.boom" }, { SHUT, "impact", 0.07 }, { SHUT, "stop", 0.1 }, { SHUT, "shake", 1 }, { SHUT, "split", 1 }, { SHUT, "haze", 0.6 },
	},
}

-- the ground that keeps burning after it. c.to, c.radius, c.time; c.enemy = it hurts players
Overlord["overlord.linger"] = {
	length = function(c: any): number
		return (c.time or 8) + 0.4
	end,
	draw = function(d: D, t: number, c: any)
		local r, long = c.radius or 14, c.time or 8
		local on = Ease.outCubic(Ease.at(t, 0, 0.5)) * (1 - Ease.at(t, long - 0.5, long + 0.3))
		Blaze.field(d, c.to, t, r, on, HELL, 0.5)
	end,
	cues = { { 0, "sound", "fire.crackle" } },
}

-- ───── wild ─────
Overlord["overlord.wild1"] = { length = crownEnd, draw = crown, cues = { { 0.1, "sound", "overlord.breath" }, { "hit", "sound", "overlord.crown" }, { "hit", "shake", 0.5 }, { "last", "sound", "overlord.slam" }, { "last", "shake", 0.6 } } }

-- one stroke over everything in front of it, and the stroke stays written in fire for a moment
Overlord["overlord.wild2"] = {
	length = function(c: any): number
		return c.hit + 1
	end,
	draw = function(d: D, t: number, c: any)
		local range, angle = c.attack.range or 24, c.attack.angle or 140
		local claw = c.socket("ClawR").Position
		if t < c.hit then
			local x = Ease.at(t, c.hit * 0.2, c.hit)
			d:motes(CFrame.new(claw - UP * 2), t, { n = 14, radius = 4, height = 6, color = HOT, size = 0.5, period = 0.5, alpha = x })
			d:ball(claw, 3.2 * x, GLOW, 0.5 * x)
			d:light(claw, FIRE, 24, 2.4 * x)
			return
		end
		local h = t - c.hit
		local root = c.root * CFrame.new(0, 0.2, 0)
		local swing = Ease.outCubic(Ease.at(h, 0, 0.2))
		local gone = Ease.at(h, 0.45, 0.95)
		for i = 0, 2 do
			local r = range * (0.5 + 0.22 * i)
			local a = angle * swing
			local turn = CFrame.Angles(0, math.rad(-angle / 2 + a / 2), 0)
			d:ring(root * turn, r, 2.6 * (1 - gone), INK, 0.95 * (1 - gone), a, "smooth")
			d:ring(root * turn * CFrame.new(0, 0.08, 0), r, 1.1 * (1 - gone), HOT:Lerp(EMBER, Ease.at(h, 0.1, 0.5)), 1 - gone, a)
			for k = 1, if d.low then 2 else 4 do
				local own = (k - 0.5) / 4
				local dir = (root * CFrame.Angles(0, math.rad(-angle / 2 + angle * own), 0)).LookVector
				Blaze.tongue(d, root.Position + dir * r, UP, 6.4 + i, Ease.at(h, 0.2 * own, 0.6 + 0.2 * own), t, k + i * 4, HELL)
			end
		end
		if swing < 1 then
			for i = 0, 2 do
				streak(d, root * CFrame.new(0, 5 - i * 1.2, 0) * CFrame.Angles(0, math.rad(Ease.lerp(-angle / 2, angle / 2, swing)), 0.2), range * 0.66 + i, 76, 2.4, 1 - swing ^ 3)
			end
		end
		S.scraps(d, root.Position + c.root.LookVector * range * 0.5 + UP * 2, h, { n = 14, seed = 7, speed = 26, up = 9, size = 1.2, life = 0.95, color = SOOT, color2 = EMBER, fall = 7 })
		d:light(root.Position + c.root.LookVector * range * 0.5 + UP * 3, FIRE, 40, 3 * (1 - Ease.at(h, 0, 0.5)))
	end,
	cues = { { 0.1, "sound", "overlord.breath" }, { "hit", "sound", "overlord.claw" }, { "hit", "shake", 0.6 }, { "hit", "split", 0.4 } },
}

Overlord["overlord.wild3"] = {
	length = function(c: any): number
		return S.last(c) + 1.3
	end,
	draw = function(d: D, t: number, c: any)
		local at: Vector3 = S.hit(c, 1).at
		local r = c.attack.radius or 20
		local one, two = S.hit(c, 1).t, S.last(c)
		local mouth = c.socket("Mouth").Position
		local x = Ease.at(t, one * 0.15, one * 0.95)
		if t < two + 0.5 then
			Blaze.veins(d, at + UP * 0.14, r * 1.05, 1.5 * Ease.outQuad(x), { arms = 9, seed = 3, wide = 0.026, heat = 0.25 + 0.75 * x * x, alpha = 1 - Ease.at(t, two, two + 0.5), t = t, tone = HELL, fire = x })
		end
		if t < one then
			S.rush(d, c, mouth, (t * 1.4) % 1, 18, 1.5, 12, GLOW, 0.9 * x, 3)
			d:light(mouth, GLOW, 26, 3 * x)
			return
		end
		local h, z = t - one, t - two
		Blaze.column(d, at, t, Ease.at(h, 0, 1.15), r * 0.28, r * 2, 1, true, HELL)
		Blaze.blast(d, at + UP, h, r * 1.1, HELL)
		pulse(d, CFrame.new(at + UP * 0.3), Ease.at(h, 0, 0.55), r * 0.3, r * 1.1, 4, 1)
		-- it writes over the crater, and then the writing falls
		local write = Ease.at(t, one + 0.45, two - 0.25)
		if write > 0 and z < 0.05 then
			local fall = Ease.inCubic(Ease.at(t, two - 0.16, two))
			local spot = at + UP * (r * 0.9 * (1 - fall) + 1)
			local eye = S.eye(d, c).Position
			mark(d, CFrame.lookAt(spot, Vector3.new(eye.X, spot.Y, eye.Z)), r * 0.3, write, 1)
		end
		if z > 0 then
			for i = 1, 6 do
				local a = i / 6 * 2 * math.pi + 0.5
				Blaze.column(d, at + Vector3.new(math.cos(a), 0, math.sin(a)) * r * 0.66, t + i, Ease.at(z, 0.02 * i, 0.7 + 0.03 * i), r * 0.13, r * 1.2, i * 3, false, HELL)
			end
			pulse(d, CFrame.new(at + UP * 0.4), Ease.at(z, 0, 0.6), r * 0.2, r * 1.2, 5, 1)
			S.scraps(d, at + UP * 3, z, { n = 16, seed = 5, speed = 34, up = 16, size = 1.4, life = 1.1, color = SOOT, color2 = EMBER, fall = 10 })
		end
		Blaze.crater(d, at, h, r * 0.42, (two - one) + 1.3, 0.4, HELL, true)
	end,
	cues = { { 0.1, "sound", "overlord.rumble" }, { 1.2, "sound", "overlord.breath" }, { "hit", "sound", "overlord.boom" }, { "hit", "shake", 0.9 }, { "hit", "split", 0.5 }, { "last", "sound", "overlord.blast" }, { "last", "shake", 0.8 } },
}

return Overlord
