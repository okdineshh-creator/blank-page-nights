--!strict
-- Infernal Overlord's attacks: Black Claw, Crown and Burn the Page, the three it uses as a wild beast,
-- and the ground it leaves burning.
-- It fights like something that has all the time in the world: hauls itself forward on two fists, and strikes once.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local Ease, Draw = Kit.Ease, Kit.Draw
type D = Kit.Draw

local hex = Color3.fromHex
local WHITE, HOT, GLOW, FIRE, EMBER, BLOOD = hex("FFF8E2"), hex("FFE09A"), hex("FFAA3A"), hex("FF6A1E"), hex("E8361F"), hex("8E1226")
local INK, SOOT, SMOKE, GOLD = hex("120A12"), hex("2B1820"), hex("4A2C34"), hex("E8B450")
local ASH = hex("3A1420")
local UP = Vector3.new(0, 1, 0)

-- hellfire is redder than the fire of the other beasts
local HELL = { main = FIRE, light = HOT, deep = BLOOD, glow = GLOW }
local function hell(c: any): any
	if not c.hellish then
		c.hellish = setmetatable({ color = HELL }, { __index = c }) :: any
	end
	return c.hellish
end

-- ───── pieces ─────
-- flat directions of the picture at a place: toward the lens, and to its right
local function lens(d: D, c: any, at: Vector3): (Vector3, Vector3)
	local gap = S.eye(d, c).Position - at
	local flat = Vector3.new(gap.X, 0, gap.Z)
	local to = if flat.Magnitude < 0.1 then Vector3.zAxis else flat.Unit
	return to, UP:Cross(to)
end

-- one tongue of hellfire: crimson edge, orange body, a hot heart. Three pieces
local function tongue(d: D, at: Vector3, to: Vector3, dir: Vector3, width: number, height: number, plain: boolean?)
	if height < 0.1 or width < 0.05 then
		return
	end
	d:cone(Draw.along(at, dir), width * 0.5, height, BLOOD, 1)
	d:cone(Draw.along(at + to * width * 0.24, dir), width * 0.38, height * 0.84, FIRE, 1)
	if not plain then
		d:cone(Draw.along(at + to * width * 0.44, dir), width * 0.22, height * 0.58, HOT, 1)
	end
end

-- a column of hellfire that goes up through the sky. Drawn like ink: a crimson rim, then hotter and hotter to a white heart.
-- x = 0 it breaks out of the ground, 1 gone. rich: tongues along the sides and rings that race up it
local function pillar(d: D, c: any, at: Vector3, t: number, x: number, wide: number, high: number, seed: number, rich: boolean)
	if x <= 0 or x >= 1 then
		return
	end
	local up = Ease.outCubic(math.min(1, x * 5))
	local thin = 1 - Ease.at(x, 0.55, 1) ^ 1.5
	local r = wide * thin * (1 + 0.05 * math.sin(t * 37 + seed))
	if r < 0.05 then
		return
	end
	local to, right = lens(d, c, at)
	local h = high * up
	local layers = if d.low then { { BLOOD, 1 }, { FIRE, 0.7 }, { HOT, 0.34 } } else { { BLOOD, 1 }, { EMBER, 0.82 }, { FIRE, 0.64 }, { GLOW, 0.44 }, { WHITE, 0.22 } }
	for i, layer in layers do
		local own = r * layer[2] :: number
		local sway = right * math.sin(t * 15 + i * 1.3 + seed) * r * 0.05
		d:post(at + to * (r - own + 0.12 * i) + sway + UP * h * 0.5, own * 2, h * (1 + 0.01 * i), layer[1] :: Color3, 1)
	end
	-- fire that tears off the sides on the way up
	local n = if d.low then 4 elseif rich then 14 else 5
	for i = 1, n do
		local k = (t * 1.55 + i / n + Ease.rand(seed + i * 1.7) * 0.4) % 1
		local side = if i % 2 == 0 then 1 else -1
		local foot = at + UP * h * 0.9 * k + right * side * r * 0.72 + to * r * 0.5
		local dir = UP + right * side * (0.42 + 0.3 * Ease.rand(seed + i))
		local grow = Ease.bump(math.min(1, k * 1.1 + 0.08))
		tongue(d, foot, to, dir, wide * 0.86 * grow * thin, wide * (1.9 + 0.8 * Ease.rand(i)) * grow * thin, true)
	end
	if rich then
		for i = 0, 2 do
			local k = (t * 1.9 + i / 3) % 1
			d:ring(CFrame.new(at + UP * h * k), r * (1.25 + 0.5 * k), r * 0.22 * (1 - k) + 0.1, HOT, 0.95 * (1 - k))
		end
	end
	d:light(at + UP * wide, FIRE, wide * 9, 4 * thin)
end

-- a pen nib of fire that stabs up out of the ground. lean > 0 outward along dir
local function nib(d: D, c: any, at: Vector3, dir: Vector3, up: number, width: number, height: number, lean: number, hot: number, alpha: number)
	if up <= 0.02 or alpha <= 0.02 then
		return
	end
	local h = height * up
	local axis = (UP + dir * lean).Unit
	local cf = Draw.along(at, axis)
	d:cone(cf, width * 0.56, h, BLOOD:Lerp(EMBER, hot), alpha)
	local gap = S.eye(d, c).Position - at
	local to = Vector3.new(gap.X, 0, gap.Z)
	to = if to.Magnitude < 0.1 then Vector3.zAxis else to.Unit
	d:cone(cf + to * width * 0.16, width * 0.44, h * 0.93, GOLD:Lerp(WHITE, hot * 0.7), alpha)
	-- the slit and the breather hole
	d:beam((cf * CFrame.new(0, h * 0.28, 0)).Position + to * width * 0.52, (cf * CFrame.new(0, h * 0.9, 0)).Position + to * width * 0.2, width * 0.07, INK, alpha, "smooth")
	d:ball((cf * CFrame.new(0, h * 0.26, 0)).Position + to * width * 0.5, width * 0.2, INK, alpha, "smooth")
	if not d.low then
		d:ball(at + UP * 0.2, Vector3.new(width * 1.7, 0.5, width * 1.7), GLOW, 0.8 * alpha)
	end
end

-- the mark it signs with: its own face, written with a pen. A nib with its slit, two horns up, two horns down, one flame.
-- write = how much of it is written, 0 to 1
local MARK: { { Vector2 } } = {}
do
	local function stroke(points: { { number } }, n: number, flip: number)
		-- a smooth line through the points
		local out: { Vector2 } = {}
		local function p(i: number): { number }
			return points[math.clamp(i, 1, #points)]
		end
		for i = 1, #points - 1 do
			for k = 0, n - 1 do
				local f = k / n
				local a, b, e, g = p(i - 1), p(i), p(i + 1), p(i + 2)
				local function at(j: number): number
					return 0.5 * (2 * b[j] + (e[j] - a[j]) * f + (2 * a[j] - 5 * b[j] + 4 * e[j] - g[j]) * f * f + (3 * b[j] - a[j] - 3 * e[j] + g[j]) * f * f * f)
				end
				table.insert(out, Vector2.new(at(1) * flip, at(2)))
			end
		end
		table.insert(out, Vector2.new(points[#points][1] * flip, points[#points][2]))
		table.insert(MARK, out)
	end
	for _, flip in { -1, 1 } do
		stroke({ { 0, -1.16 }, { 0.32, -0.46 }, { 0.5, 0.02 }, { 0.38, 0.4 }, { 0.1, 0.54 } }, 2, flip)
	end
	stroke({ { 0, -1 }, { 0, -0.04 } }, 2, 1)
	for _, flip in { -1, 1 } do
		stroke({ { 0.24, 0.6 }, { 0.7, 0.7 }, { 1.0, 1.12 }, { 0.92, 1.6 }, { 0.66, 1.9 }, { 0.82, 2.36 } }, 2, flip)
	end
	for _, flip in { -1, 1 } do
		stroke({ { 0.54, 0.24 }, { 0.94, 0.16 }, { 1.16, -0.2 }, { 1.06, -0.62 }, { 0.78, -0.98 } }, 2, flip)
	end
	stroke({ { 0, 0.8 }, { -0.22, 1.08 }, { -0.06, 1.42 }, { 0.05, 1.78 }, { 0.13, 1.4 }, { 0.22, 1.08 }, { 0, 0.8 } }, 2, 1)
end
local function mark(d: D, cf: CFrame, size: number, write: number, alpha: number, hot: number, char: number?, plain: boolean?, thin: number?)
	if alpha < 0.02 or write <= 0 then
		return
	end
	local n = #MARK
	local body, halo = GLOW:Lerp(WHITE, hot):Lerp(INK, char or 0), BLOOD:Lerp(EMBER, hot):Lerp(INK, char or 0)
	local flat = CFrame.Angles(math.rad(90), 0, 0)
	for i, line in MARK do
		local start = (i - 1) / n * 0.72
		local x = Ease.at(write, start, start + 0.28)
		if x > 0 then
			local legs = #line - 1
			local step = if d.low or plain then 2 else 1
			for k = 1, legs, step do
				local own = math.clamp((x * legs - (k - 1)) / step, 0, 1)
				if own > 0 then
					local p, q = line[k], line[math.min(legs + 1, k + step)]
					q = p:Lerp(q, own)
					-- thick in the middle of a stroke and thin at both ends, like a real pen
					local w = (thin or 1) * size * (0.028 + 0.075 * math.sin(math.pi * math.clamp((k - 0.5 + (step - 1) / 2) / legs, 0, 1)))
					local along = (q - p)
					local over = if along.Magnitude > 0.01 then along.Unit * (w / size) * 0.42 else Vector2.zero
					p, q = p - over, q + over
					local a, b2 = Vector3.new(p.X, p.Y, 0) * size, Vector3.new(q.X, q.Y, 0) * size
					local mid = (a + b2) / 2
					local gap = b2 - a
					local turn = cf * CFrame.new(mid) * CFrame.Angles(0, 0, math.atan2(gap.Y, gap.X))
					if not d.low then
						d:box(turn * CFrame.new(0, 0, -0.035 * size), Vector3.new(gap.Magnitude + w * 0.7, w + 0.075 * size * (thin or 1), 0.03 * size), halo, alpha)
					end
					d:box(turn, Vector3.new(gap.Magnitude, w, 0.05 * size), body, alpha)
					if own < 1 or (x < 1 and k + step > legs) then
						d:ball((cf * CFrame.new(q.X * size, q.Y * size, 0)).Position, size * 0.2, WHITE, alpha) -- the point that writes
					end
				end
			end
		end
	end
	if write > 0.4 then
		d:post(cf * CFrame.new(0, -0.02 * size, -0.035 * size) * flat, 0.3 * size, 0.03 * size, halo, alpha)
		d:post(cf * CFrame.new(0, -0.02 * size, 0) * flat, 0.2 * size, 0.05 * size, body, alpha)
	end
end

-- black smoke with a red edge
local function smoke(d: D, c: any, at: Vector3, t: number, n: number, size: number, spread: number, rise: number, life: number, seed: number)
	S.puffs(d, c, at, t, { n = n, size = size, spread = spread, rise = rise, life = life, color = INK, rim = ASH, seed = seed, alpha = 0.92 })
end

-- ground that has been burnt through. t from the moment it is hit
local function crater(d: D, c: any, at: Vector3, t: number, radius: number, stay: number, seed: number)
	if t <= 0 or t >= stay then
		return
	end
	local open = Ease.outQuint(math.min(1, t / 0.22))
	local fade = 1 - Ease.at(t, stay - 1.6, stay)
	local cool = Ease.at(t, 0.4, stay * 0.75)
	local floor = CFrame.new(at + UP * 0.07) * CFrame.Angles(0, seed, 0)
	d:disc(floor, radius * open * 1.06, EMBER:Lerp(BLOOD, cool), 0.9 * fade * (1 - cool * 0.5))
	d:disc(floor * CFrame.new(0, 0.04, 0), radius * open, INK, 0.94 * fade)
	d:disc(floor * CFrame.new(0, 0.08, 0), radius * 0.5 * (1 - cool * 0.6) * open, BLOOD, 0.9 * fade)
	d:disc(floor * CFrame.new(0, 0.12, 0), radius * 0.3 * (1 - cool * 0.8) * open, GLOW:Lerp(EMBER, cool), fade)
	S.cracks(d, at + UP * 0.1, radius * 1.45, 7, open, INK, HOT:Lerp(EMBER, math.min(1, cool * 2)), fade * (1 - 0.4 * cool), seed, 2)
	for i = 1, if d.low then 4 else 8 do
		local a = i / 8 * 2 * math.pi + seed
		local out = Vector3.new(math.cos(a), 0, math.sin(a))
		S.slab(d, at + out * radius * (0.92 + 0.1 * Ease.rand(seed + i)), out, radius * (0.24 + 0.1 * Ease.rand(i)), radius * (0.24 + 0.16 * Ease.rand(i + 4)), open * fade, SOOT, SMOKE, fade, seed + i)
	end
end

-- ───── ways to move ─────
-- comes on in surges: fists down, haul, fists down, haul. Always half turned to the enemy
local SURGE = 0.9
local function stalk(t: number, c: any): CFrame
	local k = math.floor(t / SURGE)
	local go = k + Ease.smooth(Ease.at(t / SURGE - k, 0.04, 0.86))
	local turn = -46 + 29 * go
	local far = 10.5 + 2.4 * math.sin(go * 0.8)
	local to = c.target()
	local at = Steps.around(c, turn, far)
	local soon = Steps.around(c, turn + 14, far - 0.6)
	local look = (soon - at).Unit * 0.9 + Vector3.new(to.X - at.X, 0, to.Z - at.Z).Unit * 0.75
	return Steps.facing(at, at + look * 9, c.home)
end

-- slides over the ground like a shadow, and is suddenly in front of the enemy
local REACH = 6
local function glide(t: number, c: any): CFrame
	local to = c.target()
	local dir, far = Steps.toward(c, to)
	local x = Ease.at(t, c.hit * 0.16, c.hit * 0.94)
	local go = x * x * (3 - 2 * x)
	local base = Vector3.new(to.X, c.root.Y, to.Z)
	return Steps.facing(base - dir * (far + (math.min(REACH, far) - far) * go), to, c.root)
end

local Overlord = {}
Overlord["overlord.fight"] = { move = stalk, clip = "haul" }

-- ───── Black Claw ─────
-- three black gashes in the air, and the edges of the cut burn
local function gashes(d: D, c: any, at: Vector3, h: number, size: number, tilt: number)
	if h < 0 or h > 0.5 then
		return
	end
	local grow = Ease.outQuint(Ease.at(h, 0, 0.1))
	local gone = Ease.at(h, 0.16, 0.5)
	local eye = S.eye(d, c)
	for i = -1, 1 do
		local off = eye.RightVector * i * size * 0.32 + eye.UpVector * i * size * 0.13
		local long = size * (1.75 - 0.2 * math.abs(i)) * grow
		S.cut(d, c, at + off, long * 1.08, size * 0.3 * (1 - gone), tilt, EMBER, 1 - gone * gone)
		S.cut(d, c, at + off + (eye.Position - at).Unit * 0.12, long * 1.02, size * 0.21 * (1 - gone), tilt, HOT, 1 - gone * gone)
		S.cut(d, c, at + off + (eye.Position - at).Unit * 0.26, long, size * 0.14 * (1 - gone * 0.7), tilt, INK, 1 - gone * gone)
	end
end

Overlord["overlord.basic"] = {
	length = function(c: any): number
		return c.hit + 0.8
	end,
	move = function(t: number, c: any): CFrame?
		return if t < c.hit + 0.36 then glide(math.min(t, c.hit), c) else nil
	end,
	draw = function(d: D, t: number, c: any)
		-- where it passed the ground is torn open
		local n = if d.low then 5 else 10
		for i = 1, n do
			local when = c.hit * (0.2 + 0.7 * i / n)
			local own = t - when
			if own > 0 and own < 0.75 then
				local at = glide(when, c)
				local w = 1 - own / 0.75
				d:box(at * CFrame.new(0, 0.05, 0.4), Vector3.new(1.9 * w, 0.06, 2.6), INK, 0.9 * w, "smooth")
				d:box(at * CFrame.new(0, 0.09, 0.4), Vector3.new(0.7 * w, 0.06, 2.6), FIRE:Lerp(BLOOD, own / 0.75), w)
				if i % 3 == 0 then
					S.flame(d, hell(c), (at * CFrame.new(if i % 2 == 0 then 0.8 else -0.8, 0, 0)).Position, 1.1, 2.2, own / 0.6, t, i)
				end
			end
		end
		local cf = glide(c.hit, c)
		local at = S.chest(c.target())
		local h = t - c.hit
		-- the sweep of the hand
		local swing = Ease.at(t, c.hit - 0.08, c.hit + 0.14)
		if swing > 0 and swing < 1 then
			for i = 0, 2 do
				local arc = cf * CFrame.new(0.6, 3.4 - i * 0.7, -1) * CFrame.Angles(0, math.rad(Ease.lerp(-70, 46, Ease.outCubic(swing))), math.rad(24))
				S.blade(d, arc, 6.4 + i * 0.4, 40 + 90 * Ease.bump(swing), 0.9, if i == 1 then HOT else GLOW, 1 - swing ^ 3, BLOOD, 2)
			end
		end
		if h >= 0 then
			gashes(d, c, at, h, 5.4, 0.72)
			S.split(d, c, 0.8 * (1 - Ease.at(h, 0, 0.2)), 0.8 * (1 - Ease.at(h, 0, 0.2)), function(off, color, alpha)
				S.star(d, c, at + off, 7 * Ease.outQuint(Ease.at(h, 0, 0.12)), color, alpha, 0.2, 6, 0.07)
			end)
			S.scraps(d, at, h, { n = 9, seed = 3 + (c.seed or 0), speed = 15, up = 6, size = 0.7, life = 0.75, color = SOOT, color2 = EMBER, fall = 7 })
			d:sparks(at, h, { n = 14, seed = c.seed, color = HOT, color2 = EMBER, up = cf.LookVector - cf.RightVector * 0.8 + UP * 0.5, speed = 30, spread = 0.26, gravity = 34, size = 0.28, long = 4, life = 0.55 })
			S.wave(d, S.ground(c, c.target(), 0.14), Ease.at(h, 0, 0.32), 1, 8, 1.3, GLOW, 1, BLOOD)
			d:light(at, FIRE, 20, 3 * (1 - Ease.at(h, 0, 0.35)))
		end
	end,
	cues = { { 0.1, "sound", "overlord.glide" }, { "hit", "sound", "overlord.claw" }, { "hit", "shake", 0.28 }, { "hit", "split", 0.3 }, { "hit", "burst" } },
}

-- ───── Crown ─────
-- six burning nibs stab up around the enemy like a crown; then the crown closes
local function crown(d: D, t: number, c: any)
	local at: Vector3 = S.hit(c, 1).at
	local r = c.attack.radius or 11
	local one, two = S.hit(c, 1).t, S.last(c)
	local eyeSide = Steps.toward(c, at)
	-- the ground knows it first
	if t < one then
		local x = Ease.at(t, one * 0.25, one)
		S.cracks(d, at, r * 0.95, 6, Ease.outCubic(x), INK, EMBER:Lerp(HOT, x), x, 5, 2)
		for i = 1, 6 do
			local a = i / 6 * 2 * math.pi + 0.3
			d:ball(at + Vector3.new(math.cos(a), 0.02, math.sin(a)) * r * 0.66, Vector3.new(1.6, 0.4, 1.6) * x, HOT, x)
		end
		d:light(at + UP * 2, EMBER, r * 2, 2 * x)
		return
	end
	local h, z = t - one, t - two
	local up = Ease.outQuint(Ease.at(h, 0, 0.13))
	local shut = Ease.inCubic(Ease.at(t, two - 0.13, two))
	local gone = Ease.at(z, 0.16, 0.5)
	for i = 1, 6 do
		local a = i / 6 * 2 * math.pi + 0.3
		local out = Vector3.new(math.cos(a), 0, math.sin(a))
		nib(d, c, at + out * r * 0.66, out, up * (1 - gone), r * 0.3, r * (1.02 + 0.16 * (i % 2)), 0.42 - 0.98 * shut, math.max(1 - Ease.at(h, 0, 0.4), shut), 1 - gone * gone)
	end
	if h < 0.6 then
		S.wave(d, CFrame.new(at + UP * 0.18), Ease.at(h, 0, 0.36), r * 0.4, r * 1.25, 2.4, HOT, 1, BLOOD)
		d:sparks(at + UP, h, { n = 22, seed = 2, color = HOT, color2 = EMBER, speed = 26, spread = 0.5, gravity = 40, size = 0.3, long = 4, life = 0.55 })
		smoke(d, c, at, h, 5, 2.8, r * 0.8, 1.6, 0.55, 4)
	end
	if z >= 0 then
		pillar(d, c, at, t, Ease.at(z, 0, 0.62), r * 0.24, r * 1.9, 3, false)
		S.split(d, c, 1.4 * (1 - Ease.at(z, 0, 0.24)), 0.8 * (1 - Ease.at(z, 0, 0.24)), function(off, color, alpha)
			S.star(d, c, at + UP * r * 0.7 + off, r * 1.3 * Ease.outQuint(Ease.at(z, 0, 0.14)), color, alpha, 0.3, 9, 0.06)
		end)
		S.wave(d, CFrame.new(at + UP * 0.2), Ease.at(z, 0, 0.42), r * 0.3, r * 1.5, 3, GLOW, 1, BLOOD)
		S.scraps(d, at + UP * 2, z, { n = 14, seed = 9, speed = 24, up = 12, size = 1.1, life = 1, color = SOOT, color2 = EMBER, fall = 9 })
	end
	local _ = eyeSide
end
local function crownEnd(c: any): number
	return S.last(c) + 0.95
end
Overlord["overlord.special"] = {
	length = crownEnd,
	-- drags itself a little closer, then brings both fists down where it stands
	move = function(t: number, c: any): CFrame?
		local last = S.last(c)
		if t > last + 0.35 then
			return nil
		end
		local dir, far = Steps.toward(c, c.to)
		local near = math.clamp(far - 13, 0, 14) * Ease.smooth(Ease.at(t, 0, c.hit * 0.62))
		return Steps.facing(c.root.Position + dir * near, c.root.Position + dir * 99, c.root)
	end,
	draw = function(d: D, t: number, c: any)
		crown(d, t, c)
		-- the fists
		for _, hit in { S.hit(c, 1).t, S.last(c) } do
			local x = Ease.at(t, hit, hit + 0.3)
			for _, hand in { "ClawL", "ClawR" } do
				S.wave(d, S.ground(c, c.socket(hand).Position, 0.14), x, 0.8, 5, 1, HOT, 1, BLOOD)
			end
		end
	end,
	cues = { { 0.1, "sound", "overlord.breath" }, { "hit", "sound", "overlord.crown" }, { "hit", "shake", 0.45 }, { "last", "sound", "overlord.slam" }, { "last", "stop", 0.07 }, { "last", "impact", 0.05 }, { "last", "split", 0.4 }, { "last", "shake", 0.55 } },
}

-- ground that burns: a dark field with a bright, moving edge, so it is always plain to see where it hurts.
-- on 0 to 1. many: tongues of fire that go out in one place and come up in another
local function burning(d: D, c: any, at: Vector3, t: number, r: number, on: number, many: number)
	if on <= 0.01 then
		return
	end
	local fire = hell(c)
	local floor = CFrame.new(at + UP * 0.1)
	d:disc(floor, r * on, SOOT, 0.8)
	d:disc(floor * CFrame.new(0, 0.03, 0), r * 0.97 * on, BLOOD, 0.4 + 0.14 * math.sin(t * 8.4))
	local n = if d.low then 3 else 6
	for i = 0, n - 1 do
		d:ring(floor * CFrame.new(0, 0.08, 0) * CFrame.Angles(0, i / n * 2 * math.pi + t * 0.22, 0), r * on, 0.55 + 0.2 * math.sin(t * 6 + i * 2), if i % 2 == 0 then GLOW else EMBER, 0.95, 360 / n * 0.86)
	end
	-- a wreath along the edge, always burning
	local rim = if d.low then 8 else 20
	for i = 1, rim do
		local a = i / rim * 2 * math.pi + 0.2 * math.sin(i * 5.1)
		local out = Vector3.new(math.cos(a), 0, math.sin(a))
		local spot = at + out * r * (0.97 - 0.05 * (i % 2)) * on
		local flick = 0.6 + 0.26 * math.sin(t * 9 + i * 2.4) + 0.14 * math.sin(t * 23 + i)
		tongue(d, spot, (lens(d, c, spot)), UP + Vector3.new(math.sin(t * 4 + i), 0, math.cos(t * 3.4 + i)) * 0.2, r * 0.085 * on, r * (0.15 + 0.13 * Ease.rand(i * 3)) * flick * on, i % 2 == 0)
	end
	local count = if d.low then math.ceil(many * 0.45) else many
	for i = 1, count do
		local own = t * 0.72 + i * 0.618
		local x, k = own % 1, math.floor(own)
		local a, far = Ease.rand(k * 1.7 + i * 3.3) * 2 * math.pi, math.sqrt(Ease.rand(k * 2.9 + i * 5.1)) * 0.84
		S.flame(d, fire, at + Vector3.new(math.cos(a), 0, math.sin(a)) * r * far + UP * 0.2, r * 0.17, r * (0.27 + 0.15 * Ease.rand(i)) * on, x, t, i)
	end
	d:light(at + UP * 4, FIRE, r * 2.4, (1.5 + 0.3 * math.sin(t * 9)) * on)
end

-- ───── Burn the Page ─────
-- the clock of the scene:
-- 0.00 a hole burns through the page of the world, and it climbs out: horns first
-- 0.72 and 0.86 its hands find the ground. Dark red cracks run out under everyone
-- 1.30 the horns turn white, every spark goes into the slit of its face; 1.95 it roars
-- 2.20 the pillar; 2.70 the shockwave; it signs the air, and at 3.40 the signature comes down
local BIG = 4.7
local BACK = 27
local HIT, SHOCK, LAST, OVER = 2.2, 2.7, 3.4, 4.3
local LEAVE, GONE = 3.52, 3.9 -- the player has the camera back at 4.2, and must not find a giant in front of it
local SIGN = Vector3.new(15, 33, 4) -- where the right hand writes

local function burnThePage(d: D, t: number, c: any)
	local f = Steps.stage(c)
	local mid = f.Position
	local base = (f * CFrame.new(0, 0, BACK)).Position
	-- ── the hole it climbs out of, and falls back into at the end
	if t < 1.5 or t > LEAVE - 0.08 then
		local late = t > LEAVE - 0.08
		local open = if late then Ease.outCubic(Ease.at(t, LEAVE - 0.08, LEAVE + 0.1)) else Ease.outCubic(Ease.at(t, 0, 0.45))
		local close = if late then 1 - Ease.at(t, GONE, GONE + 0.24) else 1 - Ease.at(t, 1.1, 1.5)
		local r = 16 * open
		d:disc(CFrame.new(base + UP * 0.3), r * 1.08, HOT, close)
		d:disc(CFrame.new(base + UP * 0.34), r * 1.03, EMBER, close)
		d:disc(CFrame.new(base + UP * 0.38), r * 0.96, INK, close)
		for i = 1, if d.low then 6 else 13 do
			local a = i / 13 * 2 * math.pi + 0.2
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			local spot = base + out * r
			local flick = 0.75 + 0.25 * math.sin(t * 21 + i * 2.3)
			tongue(d, spot, (lens(d, c, spot)), UP + out * 0.3 + Vector3.new(math.sin(t * 13 + i), 0, math.cos(t * 11 + i)) * 0.12, 4.6 * open * close, (9 + 6 * Ease.rand(i)) * open * close * flick)
		end
		d:motes(CFrame.new(base), t + 2, { n = 30, radius = 19, height = 46, color = GLOW, size = 0.9, period = 0.9, alpha = Ease.at(t, 0, 0.2) * close })
		S.scraps(d, base + UP * 2, if late then t - LEAVE else t - 0.12, { n = 16, seed = 21, speed = 60, up = 52, size = 2.4, life = 1.3, color = SOOT, color2 = EMBER, fall = 20 })
		d:light(base + UP * 8, FIRE, 70, 3 * open * close)
	end
	-- ── its hands land
	for k, when in { 0.72, 0.86 } do
		local side = if k == 1 then -1 else 1
		local hand = (f * CFrame.new(side * 12, 0.3, BACK - 10)).Position
		S.wave(d, CFrame.new(hand), Ease.at(t, when, when + 0.42), 2, 19, 3.4, HOT, 1, BLOOD)
		S.puffs(d, c, hand, t - when, { n = 5, size = 5, spread = 11, rise = 3, life = 0.6, color = SMOKE, rim = INK, seed = k * 7 })
	end
	-- ── the whole field is marked: dark red cracks, brighter and brighter
	local spread = Ease.outQuad(Ease.at(t, 0.74, 1.5))
	if spread > 0 and t < LAST + 0.5 then
		local heat = Ease.at(t, 1.0, HIT)
		local glow = if heat < 0.6 then BLOOD:Lerp(EMBER, heat / 0.6) else EMBER:Lerp(HOT, (heat - 0.6) / 0.4)
		local pulse = 0.8 + 0.2 * math.sin(t * 24)
		local alpha = 1 - Ease.at(t, LAST, LAST + 0.5)
		S.cracks(d, mid + UP * 0.28, 46, 11, spread, INK, glow:Lerp(EMBER, 1 - pulse), alpha, 2, 3)
		if t < HIT then
			for i = 0, 3 do
				d:ring(CFrame.new(mid + UP * 0.42) * CFrame.Angles(0, i * math.pi / 2 + t * 0.5, 0), 40 * spread, 1.1 + heat, glow, 0.9 * spread * pulse, 62)
			end
			d:disc(CFrame.new(mid + UP * 0.32), 40 * spread, BLOOD, 0.3 * spread * pulse)
		end
	end
	-- ── breathes in: every spark on the field goes into the slit of its face
	local mouth = c.socket("Mouth").Position
	local inhale = Ease.at(t, 1.25, 1.95)
	if inhale > 0 and t < 1.97 then
		S.rush(d, c, mouth, inhale, 40, 3, 20, GLOW, 0.95 * inhale, 6)
		S.rush(d, c, mouth, (inhale * 1.7) % 1, 30, 2, 12, WHITE, 0.8 * inhale, 14)
		d:light(mouth, GLOW, 46, 4 * inhale)
	end
	-- ── roars
	local roar = t - 1.98
	if roar > 0 and roar < 0.8 then
		local dir = (mid + UP * 4 - mouth).Unit
		for i = 0, 4 do
			local x = Ease.at(roar, i * 0.05, 0.3 + i * 0.05)
			if x > 0 and x < 1 then
				d:ring(Draw.along(mouth + dir * 40 * Ease.outQuad(x), dir), 4 + 19 * Ease.outQuad(x), 2.4 * (1 - x), if i % 2 == 0 then HOT else EMBER, 0.9 * (1 - x * x))
			end
		end
		S.split(d, c, 3 * (1 - Ease.at(roar, 0, 0.26)), 0.8 * (1 - Ease.at(roar, 0, 0.26)), function(off, color, alpha)
			S.star(d, c, mouth + off, 24 * Ease.outQuint(Ease.at(roar, 0, 0.16)), color, alpha, 0.1, 10, 0.05)
		end)
	end
	-- ── the pillar
	local h = t - HIT
	if h > 0 then
		pillar(d, c, mid, t, Ease.at(h, 0, 0.92), 9, 84, 1, true)
		if h < 0.9 then
			local gone = 1 - Ease.at(h, 0.5, 0.9)
			for i = 1, if d.low then 5 else 11 do
				local a = i / 11 * 2 * math.pi + 0.5
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				local spot = mid + out * (9 + 7 * Ease.outQuad(Ease.at(h, 0, 0.5)))
				tongue(d, spot, (lens(d, c, spot)), UP + out * 0.75, 7.4 * gone, (19 + 9 * Ease.rand(i)) * Ease.outQuint(Ease.at(h, 0, 0.12)) * gone * (0.86 + 0.14 * math.sin(t * 23 + i)))
			end
			S.wave(d, CFrame.new(mid + UP * 0.5), Ease.at(h, 0, 0.45), 6, 34, 7, WHITE, 1, EMBER)
			d:sparks(mid + UP * 3, h, { n = 34, seed = 5, color = HOT, color2 = EMBER, speed = 62, spread = 0.42, gravity = 46, size = 0.8, long = 5, life = 0.95 })
			S.scraps(d, mid + UP * 2, h, { n = 14, seed = 31, speed = 60, up = 60, size = 2.4, life = 0.95, color = SOOT, color2 = EMBER, fall = 30 })
		end
		if not c.calm and h < 0.1 then
			d:ball(mid + UP * 8, 34 * Ease.outQuad(h / 0.1), WHITE, 0.9 * (1 - h / 0.1))
		end
		-- black smoke where it goes through the sky, and around its foot
		S.puffs(d, c, mid + UP * 52, h - 0.12, { n = 16, size = 15, spread = 25, rise = 6, life = 1.05, color = INK, rim = ASH, seed = 20, bunch = 4 })
		S.puffs(d, c, mid + UP * 1, h - 0.16, { n = 12, size = 9, spread = 27, rise = 5, life = 0.8, color = SOOT, rim = ASH, seed = 27, bunch = 3 })
	end
	-- ── the shockwave: a wall of fire that runs over the whole field, and over us
	local s = Ease.at(t, SHOCK, SHOCK + 0.62)
	if s > 0 and s < 1 then
		local r = 9 + 50 * Ease.outQuad(s)
		local high = 15 * (1 - s) ^ 0.55
		for i = 1, if d.low then 9 else 24 do
			local a = i / 24 * 2 * math.pi
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			local spot = mid + out * r
			tongue(d, spot, (lens(d, c, spot)), UP + out * 0.8, 0.16 * r + 3.4, high * (0.75 + 0.5 * Ease.rand(i * 1.3)) * (0.85 + 0.15 * math.sin(t * 27 + i * 2)))
		end
		S.wave(d, CFrame.new(mid + UP * 0.5), s, 9, 62, 8, WHITE, 1, EMBER)
		S.scraps(d, mid + UP * 4, t - SHOCK, { n = 16, seed = 4, speed = 90, up = 26, size = 2.6, life = 1.2, color = SOOT, color2 = EMBER, fall = 14 })
	end
	-- ── it signs its name in the air, takes it, and brings it down
	local write = Ease.at(t, SHOCK + 0.04, SHOCK + 0.48)
	if write > 0 and t < LAST + 0.04 then
		local fall = Ease.inCubic(Ease.at(t, LAST - 0.14, LAST))
		local spot = SIGN:Lerp(Vector3.new(0, 1.2, 0), fall)
		local at = f * CFrame.new(spot) * CFrame.Angles(0, math.pi - 0.2 * (1 - fall), 0) * CFrame.Angles(-math.pi / 2 * fall, 0, 0)
		mark(d, at, 9.5 + 7 * fall, write, 1, 0.2 + 0.8 * Ease.at(t, SHOCK + 0.4, LAST))
		d:light(at.Position, EMBER, 50, 3 * write)
	end
	-- ── the second blast: six pillars around the first, like horns out of the ground
	local z = t - LAST
	if z > 0 then
		for i = 1, 6 do
			local a = i / 6 * 2 * math.pi + 0.52
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			pillar(d, c, mid + out * 23, t + i, Ease.at(z, 0.02 * i, 0.62 + 0.03 * i), 3.5, 84, i * 3, false)
		end
		local up = Ease.outQuint(Ease.at(z, 0, 0.12)) * (1 - Ease.at(z, 0.4, 0.85))
		for i = 1, if d.low then 6 else 14 do
			local a = i / 14 * 2 * math.pi
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			local spot = mid + out * 11
			tongue(d, spot, (lens(d, c, spot)), UP + out * (0.5 + 0.4 * (i % 2)), 8.5 * up, (24 + 10 * (i % 2)) * up)
		end
		if not c.calm and z < 0.12 then
			d:ball(mid + UP * 5, 52 * Ease.outQuad(z / 0.12), HOT, 0.85 * (1 - z / 0.12))
		end
		S.wave(d, CFrame.new(mid + UP * 0.6), Ease.at(z, 0, 0.6), 8, 60, 9, WHITE, 1, EMBER)
		S.wave(d, CFrame.new(mid + UP * 5), Ease.at(z, 0.06, 0.7), 6, 46, 5, GLOW, 0.9, BLOOD)
		S.puffs(d, c, mid + UP * 8, z - 0.06, { n = 18, size = 13, spread = 34, rise = 16, life = 0.95, color = INK, rim = ASH, seed = 40, bunch = 3 })
		S.scraps(d, mid + UP * 5, z, { n = 20, seed = 12, speed = 70, up = 40, size = 2.8, life = 0.95, color = SOOT, color2 = EMBER, fall = 20 })
		d:light(mid + UP * 10, GLOW, 100, 5 * (1 - Ease.at(z, 0, 0.9)))
	end
end

-- ───── its own world: a page of the sky that is on fire ─────
-- a hole burns open behind it, with a charred edge; in front of that stand the books of the first library, leaning on each other
local HOLE = { { 0, 0, 0.8 }, { -0.5, 0.26, 0.6 }, { 0.5, 0.3, 0.58 }, { -0.14, 0.62, 0.5 }, { 0.26, -0.5, 0.6 }, { -0.42, -0.42, 0.52 }, { 0.8, -0.14, 0.36 }, { -0.86, -0.08, 0.32 }, { 0.36, 0.8, 0.28 } }
local BOOKS = { { 128, 15, 40, 6 }, { 141, 13, 30, -9 }, { 152, 16, 47, 4 }, { 208, 15, 44, -5 }, { 219, 17, 32, 10 }, { 233, 14, 50, -4 }, { 105, 16, 34, -6 }, { 256, 16, 36, 7 }, { 40, 17, 42, 5 }, { 0, 15, 34, -7 }, { -38, 17, 46, 4 } }
local function world(d: D, t: number, c: any)
	local place = c.realm
	if not place then
		return
	end
	local Realm = Kit.Realm
	local open = Ease.outCubic(Ease.at(t, 0.05, 0.7)) * (1 + 0.16 * Ease.at(t, 0.7, OVER))
	local size = 25 * open * place.sky
	if size > 0.3 then
		local plane = Realm.edge(place, 180, 28, 13)
		local stand = CFrame.Angles(math.rad(90), 0, 0)
		-- while his horns heat up they drink the light out of the sky: a black sun is left, with a burning rim
		local drink = Ease.smooth(Ease.at(t, 1.2, 1.5))
		for k, layer in { { INK, 1.13 }, { BLOOD, 1.04 }, { EMBER, 0.96 }, { FIRE, 0.85 }, { GLOW, 0.66 }, { HOT, 0.62 }, { WHITE, 0.36 }, { HOT, 0.79 * drink }, { INK, 0.765 * drink } } do
			for i, one in HOLE do
				if (layer[2] :: number) > 0.02 and not (d.low and i > 5) and not ((k == 6 or k == 7) and i > 1) and not (drink > 0.98 and k > 4 and k < 8) then
					local r = size * one[3] * (layer[2] :: number + 0.03 * math.sin(t * 9 + i * 2.1 + (if k > 7 then 8 else k)))
					d:post(plane * CFrame.new(one[1] * size * 0.8, one[2] * size * 0.8, -0.35 * k - 0.02 * i) * stand, r * 2, 0.2, layer[1] :: Color3, 1, "neon")
				end
			end
		end
		-- the edge burns outward
		for i = 1, if d.low then 9 else 20 do
			local a = i / 20 * 2 * math.pi + 0.05 * math.sin(t * 3 + i)
			local dir = Vector3.new(math.cos(a), math.sin(a), 0)
			local flick = 0.7 + 0.3 * math.sin(t * 15 + i * 2.7)
			local foot = plane * CFrame.new(dir * size * 1.06 + Vector3.new(0, 0, -0.2))
			local up = plane:VectorToWorldSpace(dir + Vector3.new(0, 0.7, 0))
			d:cone(Draw.along(foot.Position, up), size * 0.13, size * (0.42 + 0.3 * Ease.rand(i * 1.9)) * flick, if i % 3 == 0 then FIRE else EMBER, 1)
		end
	end
	for i, one in BOOKS do
		if not (d.low and i > 6) then
			local wide, high = one[2], one[3] * place.sky
			local cf = Realm.edge(place, one[1], high * 0.5 - 2, 6 + 2 * (i % 2)) * CFrame.Angles(0, 0, math.rad(one[4]))
			d:box(cf, Vector3.new(wide, high, 5), hex("1B0B14"), 1, "smooth")
			for k = -1, 1, 2 do
				d:box(cf * CFrame.new(0, high * (0.3 * k + 0.06), -2.6), Vector3.new(wide * 1.03, high * 0.045, 0.4), if (i + k) % 3 == 0 then EMBER else BLOOD, 1)
			end
			if not d.low then
				d:box(cf * CFrame.new(0, high * 0.07, -2.6), Vector3.new(wide * 0.5, high * 0.2, 0.4), hex("3A1420"), 1, "smooth")
				local top = (cf * CFrame.new(0, high * 0.48, -1)).Position
				local to = lens(d, c, top)
				for k = -1, 1 do
					local flick = 0.7 + 0.3 * math.sin(t * 14 + i * 3 + k * 2)
					tongue(d, (cf * CFrame.new(k * wide * 0.3, high * 0.46, 0)).Position, to, UP + Vector3.new(0.12 * math.sin(t * 7 + i), 0, 0), wide * 0.46, (9 + 5 * Ease.rand(i + k)) * flick * place.sky, true)
				end
			end
		end
	end
end

Overlord["overlord.ultimate"] = {
	hit = HIT,
	length = OVER,
	blows = { 0, SHOCK - HIT, LAST - HIT },
	scene = {
		realm = {
			sky = { "7A1A24", "4A1020", "260A18", "0E060E" },
			floor = { "170B12", "2A0F18", "3A1218" },
			rim = "FFAA3A",
			things = world,
		},
		beast = function(t: number, c: any): (CFrame, number)
			local rise = Ease.outCubic(Ease.at(t, 0.1, 0.84))
			local settle = -1.4 * Ease.bump(Ease.at(t, 0.8, 1.05))
			local tremble = if t < 0.8 then 0.35 * math.sin(t * 61) * (1 - rise) else 0
			local drop = Ease.inCubic(Ease.at(t, LEAVE, GONE))
			return Steps.stage(c) * CFrame.new(tremble, -46 * (1 - rise) + settle - 60 * drop, BACK), BIG
		end,
		camera = function(t: number, c: any): (Vector3, Vector3, number, number?)
			local f = Steps.stage(c)
			local function at(x: number, y: number, z: number): Vector3
				return (f * CFrame.new(x, y, z)).Position
			end
			if t < 0.9 then
				-- from the ground, between the enemies: it keeps getting taller, and we are pulled in
				local x = Ease.smooth(Ease.at(t, 0, 0.9))
				return at(11 - 6 * x, 2.4 + 1 * x, -31 + 12 * x), at(1, 7 + 20 * Ease.outQuad(Ease.at(t, 0.1, 0.85)), 24), 66 - 6 * x, math.rad(-3 * x)
			elseif t < 1.32 then
				-- over its horns, straight down: the cracks run out under everyone
				local x = Ease.outQuad(Ease.at(t, 0.9, 1.32))
				return at(17 - 3 * x, 56 - 4 * x, 33 - 3 * x), at(0, 0, -7), 66 - 4 * x, math.rad(5 - 4 * x)
			elseif t < 1.9 then
				-- the face. The horns turn white
				local x = Ease.at(t, 1.32, 1.9)
				local look = (c.bone("Head") * CFrame.new(0, 0.4, -0.4)).Position
				return look + f:VectorToWorldSpace(Vector3.new(12 - 6 * x, 4 + 5 * x, -36 + 6 * x)), look + UP * (4.5 - 1 * x), 58 - 4 * x, math.rad(4)
			elseif t < SHOCK - 0.02 then
				-- from the side: how big it is, and how much bigger the pillar
				local x = Ease.outQuad(Ease.at(t, 1.9, SHOCK))
				return at(46 + 3 * x, 7 + 2 * x, -9 + 2 * x), at(0, 24 + 4 * x, 13), 76, math.rad(-2)
			elseif t < LAST - 0.06 then
				-- in front, low: the wall of fire goes over us, and behind it the hand writes
				local x = Ease.at(t, SHOCK, LAST)
				return at(-15 - 3 * x, 5 + 4 * x, -40 - 3 * x), at(5, 23 + 2 * x, 8), 72, math.rad(2)
			end
			-- and out, over the burning field
			local x = Ease.outCubic(Ease.at(t, LAST - 0.06, OVER))
			return at(-19 - 9 * x, 13 + 19 * x, -39 - 2 * x), at(0, 18 - 5 * x, 6), 72 + 4 * x, 0
		end,
		dim = function(t: number): number
			return 0.2 * Ease.at(t, 0, 0.3) * (1 - Ease.at(t, 3.7, OVER))
		end,
		tint = function(t: number): (Color3, number)
			return hex("C01830"), 0.12 * Ease.at(t, 0.8, 1.9) * (1 - Ease.at(t, 3.6, OVER))
		end,
	},
	draw = burnThePage,
	stay = 10,
	-- a burnt crater with the signature in it, ground that burns, sparks that hang in the air, and the ghost of the mark
	after = function(d: D, t: number, c: any, depth: any)
		local f = Steps.stage(c)
		local mid = f.Position
		local long = if depth then depth.after else 10
		local r = if depth then depth.radius else 22
		crater(d, c, mid, t - 0.05, 13, long, 0.7)
		local last = LAST - HIT
		local on = Ease.outCubic(Ease.at(t, 0.5, 1)) * (1 - Ease.at(t, long - 0.7, long))
		burning(d, c, mid, t, r, on, 11)
		local fade = 1 - Ease.at(t, long - 1.8, long)
		d:motes(CFrame.new(mid), t + 3, { n = 24, radius = r, height = 26, color = GLOW, size = 0.42, period = 3.4, alpha = Ease.at(t, 0.3, 1.2) * fade })
		if not d.low then
			for i = 1, 9 do
				local x = (t * 0.2 + i / 9) % 1
				local a = i * 2.1
				local spot = mid + Vector3.new(math.cos(a) * r * 0.62 + 7 * x, 3 + 30 * x, math.sin(a) * r * 0.62)
				local big = (2.4 + 7 * x) * Ease.bump(math.min(1, 0.18 + x * 0.9))
				d:ball(spot, big, if i % 2 == 0 then INK else ASH, 0.62 * (1 - x) * fade * Ease.at(t, 0.8, 1.6), "smooth")
			end
		end
		local since = t - last
		if since > 0 then
			-- branded into the floor, cooling down
			mark(d, f * CFrame.new(0, 0.8, 0) * CFrame.Angles(-math.pi / 2, 0, 0), 9, 1, fade, 0.7 * (1 - Ease.at(since, 0, 1)), Ease.at(since, 2.4, 6), true)
		end
		if since > 0.35 and since < 3.6 then
			local x = (since - 0.35) / 3.25
			local flick = 0.8 + 0.2 * math.sin(t * 31)
			mark(d, f * CFrame.new(0, 11 + 4 * x, 0) * CFrame.Angles(0, 0.05 * math.sin(t * 3), 0), 5.4 + 1.2 * x, 1, 1, 0.5 * (1 - x), 0, false, (1 - x) ^ 0.7 * flick * Ease.at(x, 0, 0.1))
			d:motes(f * CFrame.new(0, 9 + 4 * x, 0), t, { n = 16, radius = 7, height = 20, color = GLOW, size = 0.5, period = 1.3, alpha = 1 - x })
		end
	end,
	cues = {
		{ 0.02, "sound", "overlord.burn" }, { 0.1, "shake", 0.25 }, { 0.72, "sound", "overlord.hand" }, { 0.72, "shake", 0.5 }, { 0.86, "sound", "overlord.hand" }, { 0.86, "shake", 0.5 },
		{ 0.95, "sound", "overlord.rumble" }, { 1.0, "vignette", 0.6, "C01830" }, { 1.3, "sound", "overlord.breath" }, { 1.96, "sound", "overlord.roar" }, { 1.96, "shake", 0.7 }, { 1.98, "split", 1 },
		{ "hit", "sound", "overlord.boom" }, { "hit", "impact", 0.07 }, { "hit", "stop", 0.09 }, { "hit", "shake", 1 }, { "hit", "haze", 0.6 },
		{ SHOCK, "sound", "overlord.wave" }, { SHOCK, "shake", 0.6 }, { SHOCK + 0.05, "sound", "overlord.write" },
		{ LAST, "sound", "overlord.blast" }, { LAST, "impact", 0.06 }, { LAST, "stop", 0.08 }, { LAST, "shake", 1 }, { LAST, "split", 0.8 }, { LAST, "haze", 0.5 },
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
		burning(d, c, c.to, t, r, on, 11)
		d:motes(CFrame.new(c.to :: Vector3), t, { n = 14, radius = r * 0.9, height = r * 0.7, color = GLOW, size = 0.28, period = 1.8, alpha = on })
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
				S.flame(d, hell(c), root.Position + dir * r, 2.4, 5.4 + i, Ease.at(h, 0.2 * own, 0.6 + 0.2 * own), t, k + i * 4, UP * 0.1)
			end
		end
		if swing < 1 then
			for i = 0, 2 do
				S.blade(d, root * CFrame.new(0, 5 - i * 1.2, 0) * CFrame.Angles(0, math.rad(Ease.lerp(-angle / 2, angle / 2, swing)), 0.2), range * 0.66 + i, 70, 2.2, HOT, 1 - swing ^ 3, BLOOD, 2)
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
			S.cracks(d, at, r * 1.05, 9, Ease.outQuad(x), INK, if x < 0.7 then BLOOD:Lerp(EMBER, x / 0.7) else EMBER:Lerp(HOT, (x - 0.7) / 0.3), 1 - Ease.at(t, two, two + 0.5), 3, 3)
		end
		if t < one then
			S.rush(d, c, mouth, (t * 1.4) % 1, 18, 1.5, 12, GLOW, 0.9 * x, 3)
			d:light(mouth, GLOW, 26, 3 * x)
			return
		end
		local h, z = t - one, t - two
		pillar(d, c, at, t, Ease.at(h, 0, 1.15), r * 0.3, r * 2, 1, true)
		S.wave(d, CFrame.new(at + UP * 0.3), Ease.at(h, 0, 0.55), r * 0.3, r * 1.1, 4, HOT, 1, BLOOD)
		smoke(d, c, at + UP * r * 0.9, h - 0.1, 6, r * 0.26, r * 0.6, 5, 1.1, 8)
		-- it writes over the crater, and then the writing falls
		local write = Ease.at(t, one + 0.45, two - 0.25)
		if write > 0 and z < 0.05 then
			local fall = Ease.inCubic(Ease.at(t, two - 0.16, two))
			local spot = at + UP * (r * 0.9 * (1 - fall) + 1)
			local eye = S.eye(d, c).Position
			mark(d, CFrame.lookAt(spot, Vector3.new(eye.X, spot.Y, eye.Z)), r * 0.3, write, 1, write)
		end
		if z > 0 then
			for i = 1, 6 do
				local a = i / 6 * 2 * math.pi + 0.5
				pillar(d, c, at + Vector3.new(math.cos(a), 0, math.sin(a)) * r * 0.66, t + i, Ease.at(z, 0.02 * i, 0.7 + 0.03 * i), r * 0.13, r * 1.2, i * 3, false)
			end
			S.wave(d, CFrame.new(at + UP * 0.4), Ease.at(z, 0, 0.6), r * 0.2, r * 1.2, 5, WHITE, 1, EMBER)
			S.scraps(d, at + UP * 3, z, { n = 16, seed = 5, speed = 34, up = 16, size = 1.4, life = 1.1, color = SOOT, color2 = EMBER, fall = 10 })
		end
		crater(d, c, at, h, r * 0.42, (two - one) + 1.3, 0.4)
	end,
	cues = { { 0.1, "sound", "overlord.rumble" }, { 1.2, "sound", "overlord.breath" }, { "hit", "sound", "overlord.boom" }, { "hit", "shake", 0.9 }, { "hit", "split", 0.5 }, { "last", "sound", "overlord.blast" }, { "last", "shake", 0.8 } },
}

return Overlord
