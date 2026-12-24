--!strict
-- What a hit looks like for each kind of magic. Every kind has its own shape, so you can tell it without colour:
-- fire flares, water splashes, air slices, earth cracks, sound ripples, paper flutters, glass shatters, storm forks, frost snaps, ink blots.
-- impact(d, t, c, at, size, seed): t seconds since the hit, at = middle of the body, size 1 for a normal knight.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local DrawModule = require(ReplicatedStorage.Shared.Kit.Draw)
local S = require(script.Parent.Shapes)

local Ease = Kit.Ease
local along = DrawModule.along
local rand = Ease.rand
local TAU = 2 * math.pi
type Draw = DrawModule.Draw
type Impact = (d: Draw, t: number, c: S.Cast, at: Vector3, size: number, seed: number) -> ()

local Impacts = { length = 0.6 }
local BY: { [string]: Impact } = {} -- by magic id

local function floor(at: Vector3): Vector3
	return Vector3.new(at.X, math.max(0.1, at.Y - 2.6), at.Z)
end

-- Fire: tongues of flame flare out like the points of a star, bend upward and burn away from the root.
BY.fire = function(d: Draw, t: number, c: S.Cast, at: Vector3, size: number, seed: number)
	local col = c.color
	local face = S.facing(d, c, at)
	local n = if d.low then 5 else 8
	for i = 1, n do
		local s = seed * 2.3 + i * 1.7
		local x = Ease.at(t, 0.012 * (i % 3), 0.3 + 0.16 * rand(s))
		if x > 0 and x < 1 then
			local a = (i + (rand(s + 1) - 0.5) * 0.7) / n * TAU + seed
			local reach = (2.6 + 2.1 * rand(s + 2)) * size
			local out = face:VectorToWorldSpace(Vector3.new(math.sin(a), 0, -math.cos(a)))
			local root = at + out * reach * (0.12 + 0.8 * x * x) + Vector3.new(0, reach * 0.55 * x * x, 0)
			S.tongue(d, c, along(root, out + Vector3.new(0, 0.25 + 1.1 * x, 0)), 1.25 * size * (1 - x * x), reach * Ease.outQuint(math.min(1, x * 5)) * (1 - x * x * 0.7), 1)
		end
	end
	S.star(d, c, at, 4 * size * Ease.outQuint(Ease.at(t, 0, 0.07)), S.white, 1 - Ease.at(t, 0.05, 0.12), seed, 8, 0.12, col.main)
	S.wave(d, floor(at), Ease.at(t, 0, 0.34), 0.6 * size, 4.4 * size, 0.7 * size, col.main, 0.95, col.deep)
	d:sparks(at, t, { n = 7, seed = seed, color = col.light, color2 = col.main, speed = 17 * size, gravity = 14, size = 0.24 * size, long = 2.6, life = 0.5, drag = 2 })
	S.soft(d, c, t, 0, "flame", at, { n = 9, size = 2.3 * size, colors = { col.light, col.main, col.deep }, wide = Vector3.new(1.6, 2.2, 1.6) * size, speed = { 3 * size, 11 * size }, seed = seed })
	S.soft(d, c, t, 0.02, "embers", at, { n = 9, size = 0.5 * size, colors = { col.light, col.main }, speed = { 5 * size, 18 * size }, seed = seed })
	S.puffs(d, c, at, t - 0.12, { n = 4, size = 1.9 * size, spread = 1.7 * size, rise = 3, life = 0.5, color = S.smoke, seed = seed, alpha = 0.8 })
end

-- Water: a crown of drops jumps up, a ring runs over the floor.
BY.water = function(d: Draw, t: number, c: S.Cast, at: Vector3, size: number, seed: number)
	local col = c.color
	local x = Ease.at(t, 0, 0.42)
	S.star(d, c, at, 2.6 * size * Ease.outQuint(Ease.at(t, 0, 0.08)), S.white, 1 - Ease.at(t, 0.04, 0.12), seed, 8, 0.14, col.main)
	local n = if d.low then 6 else 10
	for i = 1, n do
		local a = i / n * TAU + rand(seed) * 6
		local out = Vector3.new(math.cos(a), 0, math.sin(a))
		local up = Ease.bump(x) * (1.6 + 1.1 * rand(seed + i)) * size
		local p = at + out * (0.8 + 2.3 * Ease.outCubic(x)) * size + Vector3.new(0, up - 0.6 * size - x * x * 1.8, 0)
		local w = 0.5 * size * (1 - x * x)
		d:ball(along(p, out * 0.8 + Vector3.new(0, 1 - 2.2 * x, 0)), Vector3.new(w, w * 2.2, w), if i % 2 == 0 then col.main else col.light, 1)
	end
	d:ball(at, 1.9 * size * (0.5 + x), col.light, 0.6 * (1 - x), "field")
	S.wave(d, floor(at), x, 0.5 * size, 3.8 * size, 0.55 * size, col.light, 0.95, col.deep)
	S.wave(d, floor(at), Ease.at(t, 0.1, 0.55), 0.4 * size, 2.8 * size, 0.35 * size, col.main, 0.8)
	S.soft(d, c, t, 0, "mist", at, { n = 5, size = 2.2 * size, colors = { S.white, col.light }, wide = Vector3.new(1.2, 1.6, 1.2) * size, rise = -4, seed = seed })
end

-- Air: two crossing cuts and thin blades that spin off.
BY.air = function(d: Draw, t: number, c: S.Cast, at: Vector3, size: number, seed: number)
	local col = c.color
	local tilt = (rand(seed) - 0.5) * 1.2
	for i = 0, 1 do
		local x = Ease.at(t, i * 0.07, i * 0.07 + 0.3)
		if x > 0 and x < 1 then
			local angle = tilt + (if i == 0 then 0.75 else -0.75)
			local long = 8 * size * Ease.outQuint(math.min(1, x * 2))
			local back = (at - S.eye(d, c).Position).Unit
			S.cut(d, c, at + back * 0.4, long * 1.12, 1.15 * size * (1 - x), angle, col.deep, 0.9 * (1 - x))
			S.cut(d, c, at + back * 0.15, long * 1.05, 0.8 * size * (1 - x), angle, col.main, 1 - x)
			S.cut(d, c, at, long, 0.42 * size * (1 - x), angle, S.white, 1 - x * x)
		end
	end
	local x = Ease.at(t, 0.05, 0.56)
	if x > 0 and x < 1 then
		for i = 0, 2 do
			local cf = CFrame.new(at + Vector3.new(0, (i - 1.2) * 1.1 * size + x * 1.6, 0)) * CFrame.Angles(0.25, -t * 15 + i * 2.1, 0.12)
			S.blade(d, cf, (1.4 + 2.2 * Ease.outCubic(x) - i * 0.25) * size, 170 * (1 - x * 0.5), 0.8 * size * (1 - x), col.light, 1 - x * x, col.deep)
		end
	end
	d:sparks(at, t, { n = 5, seed = seed, color = col.light, speed = 15 * size, gravity = 0, drag = 3, size = 0.15 * size, long = 8, life = 0.36 })
	S.soft(d, c, t, 0.03, "mist", at, { n = 5, size = 2 * size, colors = { S.white, col.light }, speed = { 5 * size, 14 * size }, see = 0.7, seed = seed })
end

-- Earth: the floor splits under the target, chips fly, dust rolls out low.
BY.earth = function(d: Draw, t: number, c: S.Cast, at: Vector3, size: number, seed: number)
	local col = c.color
	local ground = floor(at)
	local fade = 1 - Ease.at(t, 0.35, 0.6)
	S.cracks(d, ground, 3.4 * size, 6, Ease.outQuint(Ease.at(t, 0, 0.14)), S.ink, col.glow, fade, seed)
	S.star(d, c, at, 2.4 * size * Ease.outQuint(Ease.at(t, 0, 0.07)), col.light, 1 - Ease.at(t, 0.05, 0.13), seed, 6, 0.2)
	local n = if d.low then 4 else 7
	for i = 1, n do
		local s = seed * 1.9 + i * 2.2
		local a = i / n * TAU + rand(s)
		local v = Vector3.new(math.cos(a) * (6 + 5 * rand(s + 1)), 10 + 8 * rand(s + 2), math.sin(a) * (6 + 5 * rand(s + 1))) * size
		local p = at + v * t - Vector3.new(0, 34 * t * t, 0) * size
		local w = (0.45 + 0.45 * rand(s + 3)) * size * fade
		if p.Y > 0.1 then
			d:box(CFrame.new(p) * CFrame.Angles(t * 9 + s, t * 7, s), Vector3.new(w, w * 0.8, w), if i % 3 == 0 then col.main else col.deep, 1, "smooth")
		end
	end
	S.puffs(d, c, ground, t, { n = 8, size = 2 * size, spread = 3.6 * size, rise = 0.9, life = 0.6, color = Color3.fromHex("BFAE86"), seed = seed, alpha = 0.95, up = 0.8 })
end

-- Sound: rings facing you, one inside the other, and lines that shiver like a struck string.
BY.sound = function(d: Draw, t: number, c: S.Cast, at: Vector3, size: number, seed: number)
	local col = c.color
	for i = 0, 2 do
		local x = Ease.at(t, i * 0.07, i * 0.07 + 0.36)
		S.wave(d, S.facing(d, c, at), x, 0.3 * size, (3.6 - i * 0.5) * size, (0.5 - i * 0.1) * size, if i == 1 then col.light else col.main, 1, col.deep)
	end
	d:ball(at, 1.3 * size * (1 - Ease.at(t, 0, 0.16)), S.white, 1)
	S.wave(d, floor(at), Ease.at(t, 0.04, 0.5), 0.5 * size, 4.4 * size, 0.3 * size, col.main, 0.8)
	S.soft(d, c, t, 0, "embers", at, { n = 7, size = 0.5 * size, colors = { S.white, col.light, col.main }, rise = 2, seed = seed })
	-- the tone itself: thin lines that stand up around the body and shiver
	local x = Ease.at(t, 0.02, 0.5)
	local n = if d.low then 3 else 6
	if x < 1 then
		local right = S.eye(d, c).RightVector
		for i = 1, n do
			local off = (i - (n + 1) / 2) * 0.95 * size * (0.4 + 0.8 * Ease.outCubic(x))
			local tall = (3.4 - 1.1 * math.abs(i - (n + 1) / 2)) * size * (0.6 + 0.4 * math.sin(t * 46 + i * 1.9)) * Ease.bump(math.min(1, 0.12 + x * 0.88))
			d:box(CFrame.new(at + right * off), Vector3.new(0.13 * size, math.max(0.1, tall), 0.13 * size), if i % 2 == 0 then S.white else col.light, 1 - x * x)
		end
	end
end

-- Paper: torn squares flutter down and a red stamp is pressed on the spot.
BY.paper = function(d: Draw, t: number, c: S.Cast, at: Vector3, size: number, seed: number)
	local col = c.color
	local n = if d.low then 6 else 12
	for i = 1, n do
		local s = seed * 1.3 + i * 1.9
		local x = Ease.at(t, 0, 0.42 + 0.18 * rand(s))
		if x < 1 then
			local a = i / n * TAU + rand(s + 1)
			local go = (1 + 2.4 * rand(s + 2)) * size * Ease.outQuint(math.min(1, x * 1.6))
			local p = at + Vector3.new(math.cos(a) * go + math.sin(t * 11 + s) * 0.3, (rand(s + 3) - 0.3) * 3 * size + Ease.bump(x) * 0.8 - x * x * 2.4, math.sin(a) * go)
			local w = (0.5 + 0.4 * rand(s + 4)) * size * (1 - x ^ 4)
			d:box(CFrame.new(p) * CFrame.Angles(t * 8 + s, s, t * 10 * (rand(s + 5) - 0.5)), Vector3.new(w, 0.04, w * 1.3), if i % 3 == 0 then col.deep elseif i % 3 == 1 then col.main else S.ink, 1, "smooth")
		end
	end
	-- the stamp: a red square seal, pressed on at an angle
	local fade = 1 - Ease.at(t, 0.3, 0.5)
	if fade > 0 then
		local r = (3.4 - 2 * Ease.outQuint(Ease.at(t, 0, 0.1))) * size
		local cf = S.facing(d, c, at, 0.18)
		for side = -1, 1, 2 do
			d:box(cf * CFrame.new(side * r, 0, 0), Vector3.new(0.24 * size, 0.06, r * 2.2), col.deep, fade)
			d:box(cf * CFrame.new(0, 0, side * r), Vector3.new(r * 2.2, 0.06, 0.24 * size), col.deep, fade)
			d:box(cf * CFrame.new(side * r * 0.42, 0, 0), Vector3.new(0.2 * size, 0.06, r * 1.2), col.deep, fade)
		end
		d:box(cf, Vector3.new(r * 1.2, 0.06, 0.2 * size), col.deep, fade)
	end
end

-- Glass: splinters burst out in straight lines and glints blink where they were.
BY.glass = function(d: Draw, t: number, c: S.Cast, at: Vector3, size: number, seed: number)
	local col = c.color
	S.star(d, c, at, 4 * size * Ease.outQuint(Ease.at(t, 0, 0.09)), S.white, 1 - Ease.at(t, 0.07, 0.2), 0.4 + seed, 8, 0.07, col.main)
	local n = if d.low then 6 else 11
	for i = 1, n do
		local s = seed * 2.1 + i * 1.33
		local x = Ease.at(t, 0, 0.36 + 0.2 * rand(s))
		if x < 1 then
			local a, b = rand(s + 1) * TAU, (rand(s + 2) - 0.35) * 2
			local dir = Vector3.new(math.cos(a), b, math.sin(a)).Unit
			local p = at + dir * (0.5 + 3.8 * Ease.outCubic(x)) * size - Vector3.new(0, 3 * x * x, 0)
			local w = (0.34 + 0.3 * rand(s + 3)) * size * (1 - x ^ 3)
			local cf = along(p, dir) * CFrame.Angles(0, t * 14, 0)
			d:cone(cf, w * 0.6, w * 3.4, if i % 3 == 0 then col.light else col.main, 1)
			d:cone(cf * CFrame.Angles(math.pi, 0, 0), w * 0.6, w * 1.2, col.deep, 1)
		end
	end
	for i = 1, 2 do
		local x = Ease.at(t, 0.12 + i * 0.09, 0.3 + i * 0.09)
		if x > 0 and x < 1 then
			local p = at + Vector3.new((rand(seed + i) - 0.5) * 4, (rand(seed + i * 3) - 0.2) * 3, (rand(seed + i * 5) - 0.5) * 3) * size
			S.star(d, c, p, 1.1 * size * Ease.bump(x), S.white, 1, 0, 4, 0.1)
		end
	end
	S.wave(d, floor(at), Ease.at(t, 0, 0.3), 0.6 * size, 3.4 * size, 0.3 * size, col.light, 0.95, col.deep)
	S.soft(d, c, t, 0, "embers", at, { n = 8, size = 0.55 * size, colors = { S.white, col.light }, rise = -5, seed = seed })
end

-- Storm: forked arcs jump from the body to the floor and keep moving.
BY.storm = function(d: Draw, t: number, c: S.Cast, at: Vector3, size: number, seed: number)
	local col = c.color
	local fade = 1 - Ease.at(t, 0.2, 0.48)
	d:ball(at, 2.3 * size * (1 - Ease.at(t, 0, 0.18)), S.white, 1)
	d:ball(at, 3.3 * size * (1 - Ease.at(t, 0, 0.26)), col.main, 0.5)
	if fade > 0 then
		local jump = math.floor(t * 24)
		local n = if d.low then 2 else 4
		for i = 1, n do
			local a = i / n * TAU + rand(seed + jump) * 1.4
			local out = Vector3.new(math.cos(a), 0, math.sin(a)) * (2.2 + 1.4 * rand(seed + jump + i)) * size
			local tip = if i % 2 == 0 then floor(at) + out else at + out + Vector3.new(0, 1.8 * size, 0)
			d:zap(at, tip, 0.26 * size, if i % 2 == 0 then S.white else col.light, fade, seed + jump * 1.7 + i, 0.34)
		end
	end
	S.wave(d, floor(at), Ease.at(t, 0, 0.3), 0.4 * size, 3.6 * size, 0.4 * size, col.main, 0.95, col.deep)
	S.soft(d, c, t, 0, "embers", at, { n = 8, size = 0.5 * size, colors = { S.white, col.main }, speed = { 10 * size, 26 * size }, life = { 0.25, 0.6 }, rise = 0, seed = seed })
	S.soft(d, c, t, 0.06, "smoke", at, { n = 3, size = 1.9 * size, colors = { col.deep, S.ink }, see = 0.7, seed = seed })
	d:light(at, col.glow, 16, 2 * fade)
end

-- Frost: a snow star snaps open on the floor and ice points stand up around the feet.
BY.frost = function(d: Draw, t: number, c: S.Cast, at: Vector3, size: number, seed: number)
	local col = c.color
	local ground = floor(at)
	local fade = 1 - Ease.at(t, 0.36, 0.6)
	S.star(d, c, at, 3 * size * Ease.outQuint(Ease.at(t, 0, 0.07)), S.white, 1 - Ease.at(t, 0.05, 0.14), 0, 6, 0.12, col.deep)
	S.flake(d, CFrame.new(ground) * CFrame.Angles(0, rand(seed) * TAU, 0), 3.6 * size, 0.26 * size, col.light, fade, Ease.outQuint(Ease.at(t, 0, 0.16)), col.deep)
	local n = if d.low then 3 else 5
	for i = 1, n do
		local a = i / n * TAU + rand(seed) * TAU
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local grow = Ease.back(Ease.at(t, 0.02 + 0.015 * i, 0.15 + 0.015 * i)) * fade
		S.spike(d, c, ground + dir * 1.5 * size, 1.05 * size, (2.2 + 1.6 * rand(seed + i)) * size * grow, 0.45, dir, col.deep, col.main, S.white, 1)
	end
	d:sparks(at, t, { n = 7, seed = seed, color = S.white, color2 = col.main, speed = 9 * size, gravity = 12, size = 0.2 * size, life = 0.5, kind = "box", drag = 2 })
	S.soft(d, c, t, 0, "mist", ground + Vector3.new(0, 0.6, 0), { n = 7, size = 2.4 * size, colors = { S.white, col.light }, wide = Vector3.new(2.4, 0.6, 2.4) * size, rise = -1, seed = seed })
end

-- Ink: a wet black spot, drops thrown wide, gold flecks in between.
BY.ink = function(d: Draw, t: number, c: S.Cast, at: Vector3, size: number, seed: number)
	local col = c.color
	local fade = 1 - Ease.at(t, 0.36, 0.6)
	local open = Ease.back(Ease.at(t, 0, 0.13))
	S.blot(d, floor(at), 2.5 * size * open, col.deep, fade, seed, 9)
	local x = Ease.at(t, 0, 0.3)
	if x < 1 then
		d:ball(at, 2.4 * size * (1 - x), col.deep, 1, "smooth")
		d:ball(at, 2.9 * size * (1 - x), col.main, 0.4)
	end
	d:sparks(at, t, { n = 9, seed = seed, color = col.deep, color2 = col.main, speed = 14 * size, gravity = 38, size = 0.5 * size, long = 1.9, life = 0.5, mat = "smooth" })
	d:sparks(at, t, { n = 6, seed = seed + 4, color = col.light, speed = 11 * size, gravity = 14, size = 0.17 * size, life = 0.55, drag = 2 })
	S.wave(d, floor(at), Ease.at(t, 0, 0.34), 0.5 * size, 4 * size, 0.26 * size, col.light, 0.95, col.deep)
	S.soft(d, c, t, 0, "smoke", at, { n = 6, size = 2 * size, colors = { S.ink, col.deep }, speed = { 3 * size, 9 * size }, rise = -2, seed = seed })
	S.soft(d, c, t, 0.02, "embers", at, { n = 5, size = 0.45 * size, colors = { col.light, col.main }, seed = seed })
end

-- The hit for whatever magic the effect carries. It is drawn a step toward the camera so the body never hides it.
-- lite draws the phone version: for many hits at the same moment.
function Impacts.play(d: Draw, t: number, c: S.Cast, at: Vector3, size: number, seed: number, lite: boolean?)
	if t <= 0 or t >= Impacts.length then
		return
	end
	local impact = BY[c.color.id] or BY.ink
	local gap = S.eye(d, c).Position - at
	local flat = Vector3.new(gap.X, 0, gap.Z)
	local front = if flat.Magnitude > 3 then at + flat.Unit * 1.4 * size else at
	local was = d.low
	d.low = was or lite == true
	impact(d, t, c, front, size, seed)
	d.low = was
end

return Impacts
