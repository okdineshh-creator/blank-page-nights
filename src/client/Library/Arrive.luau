--!strict
-- What the find's own magic does around it: fire burns, water jumps, stones hang in the air, notes climb.
-- One short piece for every element. Each starts with a bang when the colour comes back and then goes on quietly
-- for as long as the find is on show. Everything stays low in front, so nobody's face is covered.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Kit = require(Shared.Kit)
local Theme = require(Shared.Theme)

local Ease = Kit.Ease
type Draw = Kit.Draw

export type Place = {
	s: number, -- seconds since the colour came back
	clock: number, -- never stops, for everything that goes on
	y: number, -- the page it stands on
	r: number, -- the pool of ink around its feet
	top: number, -- how high it reaches above the page
	main: Color3, light: Color3, deep: Color3, glow: Color3,
	calm: boolean, -- no flicker
}

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi, floor = math.sin, math.cos, math.pi, math.floor
local at, lerp, bump, rand = Ease.at, Ease.lerp, Ease.bump, Ease.rand
local WHITE = Theme.Color.white

-- place number i of n around the pool, never perfectly even. back: 1 behind the find, 0 in front of it
local function spot(i: number, n: number): (number, number)
	local a = (i + 0.7 * rand(i * 4.7)) / n * 2 * pi
	return a, (1 + cos(a)) / 2
end
-- the same, but the way to the camera stays open: for everything tall
local function behind(i: number, n: number): (number, number)
	local a = ((i - 0.5 + 0.5 * (rand(i * 4.7) - 0.5)) / n - 0.5) * 4.5
	return a, (1 + cos(a)) / 2
end
local function out(a: number, r: number, y: number): Vector3
	return V3(sin(a) * r, y, cos(a) * r)
end
-- 0 to 1 to 0 over a loop, for things that appear and leave
local function fade(f: number): number
	return math.min(1, f * 6, (1 - f) * 4)
end

-- a drop with a real point: tongues of fire
local function drop(d: Draw, foot: Vector3, tip: Vector3, width: number, color: Color3)
	local up = tip - foot
	local dir = up.Unit
	d:ball(Kit.Draw.along(foot + dir * width * 0.55, up), V3(width, width * 1.3, width), color)
	d:cone(Kit.Draw.along(foot + dir * width * 0.72, up), width * 0.47, math.max(0.05, up.Magnitude - width * 0.72), color)
end

local BY: { [string]: (d: Draw, o: Place) -> () } = {}

-- roars up in a ring, then burns on in small flames
function BY.fire(d: Draw, o: Place)
	local n = if d.low then 7 else 13
	local big = Ease.outCubic(at(o.s, 0, 0.22)) * (1 + 1.9 * math.exp(-o.s * 3.4))
	for i = 1, n do
		local a, back = spot(i, n)
		local q = o.clock * 7 + i * 2.1
		local h = (1.1 + 1.3 * rand(i * 3.1)) * (0.55 + 0.6 * back) * big * (1 + 0.16 * sin(q))
		if h > 0.25 then
			local foot = out(a, o.r * (1.06 + 0.12 * rand(i * 7.3)), o.y)
			local lean = V3(sin(q * 0.6) * 0.2, h, cos(q * 0.5) * 0.2)
			local w = 0.34 + 0.24 * h
			drop(d, foot, foot + lean, w, o.main)
			drop(d, foot + V3(0, 0.05, -w * 0.3), foot + lean * 0.62 + V3(0, 0, -w * 0.3), w * 0.6, o.light)
		end
	end
	d:motes(CF(0, o.y, 0), o.clock, { n = 16, radius = o.r * 1.15, height = o.top * 1.35, color = o.light, size = 0.2, period = 1.9, spin = 0.5, alpha = at(o.s, 0, 0.5), seed = 6 })
end

-- jumps up as a crown and falls back; then rings on the page and bubbles
function BY.water(d: Draw, o: Place)
	local x = o.s / 0.95
	if x > 0 and x < 1 then
		local n = if d.low then 9 else 18
		for i = 1, n do
			local a, back = spot(i, n)
			local r = o.r * (0.95 + 0.6 * x)
			local h = (1.6 + 2.4 * rand(i * 3.3)) * bump(x) * (0.45 + 0.8 * back)
			d:ball(CF(out(a, r, o.y + h * 0.42)) * ANG(cos(a) * 0.42, 0, -sin(a) * 0.42), V3(0.75, h * 1.1 + 0.1, 0.75), if i % 3 == 0 then o.light else o.main, 0.86, "glass")
			d:ball(out(a, r * 1.14, o.y + h * 1.12), 0.12 + 0.42 * bump(x), o.light)
		end
	end
	d:sparks(V3(0, o.y + 0.4, 0), o.s, { n = 26, seed = 31, color = o.main, color2 = o.light, speed = 15, spread = 0.5, gravity = 30, size = 0.36, long = 2, life = 1.1, from = o.r * 0.6 })
	local hold = at(o.s, 0.2, 0.8)
	for k = 0, 1 do
		local f = (o.clock * 0.5 + k * 0.5) % 1
		d:ring(CF(0, o.y + 0.22, 0), o.r * (0.75 + 0.75 * f), 0.18 * (1 - f) + 0.03, o.light, (1 - f) * hold)
	end
	local n = if d.low then 4 else 10
	for i = 1, n do
		local f = (o.clock * (0.15 + 0.1 * rand(i * 2.9)) + rand(i * 3.7)) % 1
		local a = i / n * 2 * pi + 0.25 * sin(o.clock + i)
		local w = (0.4 + 0.65 * rand(i * 5.1)) * hold
		local p = out(a, o.r * (1.02 + 0.3 * rand(i * 8.3)), o.y + 0.3 + f * o.top * 1.2)
		d:ball(p, w, o.main:Lerp(o.light, 0.5), 0.34 * fade(f), "glass")
		d:ball(p + V3(-w * 0.2, w * 0.24, -w * 0.38), w * 0.24, WHITE, 0.9 * fade(f))
	end
end

-- ribbons of wind wrap around it; a little of it stays and carries feathers
function BY.air(d: Draw, o: Place)
	local n = if d.low then 2 else 3
	for k = 1, n do
		local x = at(o.s, k * 0.1, 1.25 + k * 0.1)
		if x > 0 and x < 1 then
			local points = {}
			for q = 0, 11 do
				local f = math.clamp(x * 1.3 - (11 - q) * 0.032, 0, 1)
				points[q + 1] = out(k / n * 2 * pi + f * 9, o.r * (1.2 - 0.35 * f), o.y + 0.3 + f * o.top * 1.45)
			end
			d:path(points, 0.05, 0.26, if k == 2 then o.light else o.main, 0.1, 0.85 * (1 - at(x, 0.75, 1)))
		end
	end
	local hold = at(o.s, 0.4, 1.1)
	for k = 1, if d.low then 2 else 4 do
		local turn = o.clock * (0.9 + 0.3 * k) * (if k % 2 == 0 then -1 else 1)
		local cf = CF(0, o.y + o.top * (0.27 * k - 0.1), 0) * ANG(0.14 * sin(o.clock + k), turn, 0.12 * cos(o.clock * 0.8 + k))
		d:ring(cf, o.r * (1.32 - 0.07 * k), 0.1, if k % 2 == 0 then o.light else o.main, 0.7 * hold, 60 + 18 * k)
	end
	local m = if d.low then 4 else 9
	for i = 1, m do
		local f = (o.clock * 0.13 + rand(i * 3.9)) % 1
		local a = i / m * 2 * pi + o.clock * 0.8
		local cf = CF(out(a, o.r * (1.1 + 0.25 * rand(i * 6.1)), o.y + 0.4 + f * o.top * 1.15)) * ANG(0.6 * sin(o.clock * 2 + i), a + 0.6, 0.5 * cos(o.clock * 1.6 + i))
		local alpha = fade(f) * hold
		d:ball(cf, V3(0.42, 0.09, 1.15), if i % 3 == 0 then o.main else WHITE, alpha, "smooth")
		d:box(cf * CF(0, 0, 0.12), V3(0.06, 0.11, 1.35), o.deep, alpha, "smooth")
	end
end

-- stones break loose and hang in the air, green shoots grow between them
function BY.earth(d: Draw, o: Place)
	d:sparks(V3(0, o.y + 0.3, 0), o.s, { n = 24, seed = 33, color = o.deep, color2 = o.main, speed = 14, spread = 0.7, gravity = 34, size = 0.42, life = 0.9, mat = "smooth", from = o.r * 0.7 })
	local n = if d.low then 5 else 10
	for i = 1, n do
		local a, back = behind(i, n)
		local up = Ease.back(at(o.s, 0.02 * i, 0.36 + 0.02 * i))
		if up > 0 then
			local size = (0.6 + 0.9 * rand(i * 2.3)) * (0.6 + 0.4 * back) * math.min(1, up)
			local y = (0.7 + o.top * 0.75 * rand(i * 7.1) * back) * up + 0.16 * sin(o.clock * 1.5 + i)
			local cf = CF(out(a, o.r * (1.12 + 0.35 * rand(i * 5.3)), o.y + y)) * ANG(0.25 * sin(o.clock * 0.6 + i), i * 2 + o.clock * 0.25, 0.25 * cos(o.clock * 0.5 + i))
			-- a rounded lump, a chip on its side, moss on top and a few crumbs that follow it
			d:ball(cf, V3(size * 1.15, size * 0.85, size), o.deep:Lerp(o.main, 0.1), 1, "stone")
			d:box(cf * CF(size * 0.22, -size * 0.16, size * 0.1) * ANG(0.5, 0.6, 0.4), size * 0.62, o.deep, 1, "stone")
			d:ball(cf * CF(0, size * 0.24, 0), V3(size * 1.08, size * 0.5, size * 0.95), o.main, 1, "smooth")
			d:ball(cf * CF(size * 0.2, -size * 0.75, 0), size * 0.24, o.deep, 1, "stone")
		end
	end
	local m = if d.low then 5 else 11
	for i = 1, m do
		local a, back = spot(i + 0.5, m)
		local grow = Ease.back(at(o.s, 0.25 + 0.04 * i, 0.75 + 0.04 * i))
		if grow > 0 then
			local h = (0.8 + 1.2 * rand(i * 3.9)) * (0.55 + 0.6 * back) * grow
			local foot = out(a, o.r * (0.98 + 0.14 * rand(i * 9.1)), o.y)
			local tip = foot + V3(0.16 * h * sin(o.clock * 1.7 + i), h, 0.1 * h * cos(o.clock * 1.4 + i))
			d:beam(foot, tip, 0.13, o.deep, 1, "smooth")
			for _, side in { -1, 1 } do
				d:ball(CF(tip) * ANG(0, a, side * 0.6) * CF(side * 0.34 * grow, 0, 0), V3(0.72, 0.14, 0.38) * grow, if side == 1 then o.main else o.light, 1, "smooth")
			end
		end
	end
end

-- it rings: waves run out, notes climb
function BY.sound(d: Draw, o: Place)
	for k = 0, 2 do
		local x = at(o.s, k * 0.17, 0.8 + k * 0.17)
		if x > 0 and x < 1 then
			d:ring(CF(0, o.y + o.top * 0.5, 1.5) * ANG(pi / 2, 0, 0), 1 + o.r * 2.8 * Ease.outCubic(x), 0.55 * (1 - x) + 0.05, if k == 1 then o.light else o.main, 1 - x)
		end
	end
	local hold = at(o.s, 0.3, 0.9)
	for k = 0, 1 do
		local f = (o.clock * 0.6 + k * 0.5) % 1
		d:ring(CF(0, o.y + 0.25, 0), o.r * (0.95 + 0.9 * f), 0.24 * (1 - f) + 0.03, o.main, (1 - f) * hold)
	end
	local n = if d.low then 4 else 8
	for i = 1, n do
		local f = (o.clock * 0.17 + rand(i * 2.7)) % 1
		local a = i / n * 2 * pi + 0.3 * sin(o.clock * 0.7 + i)
		local cf = CF(out(a, o.r * 1.22, o.y + 0.7 + f * o.top * 1.15)) * ANG(0, 0, 0.28 * sin(o.clock * 2.4 + i))
		local color, alpha = if i % 2 == 0 then o.main else o.light, fade(f) * hold
		d:ball(cf * ANG(0, 0, 0.4), V3(0.7, 0.5, 0.34), color, alpha)
		d:box(cf * CF(0.29, 0.7, 0), V3(0.12, 1.4, 0.12), color, alpha)
		d:box(cf * CF(0.52, 1.24, 0) * ANG(0, 0, -0.5), V3(0.56, 0.2, 0.12), color, alpha)
	end
end

-- folded planes shoot out and keep circling through slow confetti
function BY.paper(d: Draw, o: Place)
	local n = if d.low then 3 else 7
	for i = 1, n do
		local go = Ease.outCubic(at(o.s, 0.04 * i, 0.7 + 0.04 * i))
		if go > 0 then
			local a = i / n * 2 * pi + o.clock * 1.15
			local p = out(a, lerp(1.2, o.r * (1.25 + 0.25 * rand(i * 4.1)), go), o.y + o.top * (0.2 + 0.85 * rand(i * 3.3)) + 0.5 * sin(o.clock * 1.4 + i * 2))
			-- nose along the circle, leaning into the turn
			local cf = CFrame.lookAt(p, p + V3(cos(a), 0.3 * cos(o.clock * 1.4 + i * 2), -sin(a))) * ANG(0, 0, 0.35)
			for _, side in { -1, 1 } do
				d:box(cf * ANG(0, 0, side * 0.22) * CF(side * 0.36, 0, 0.16) * ANG(0, side * 0.3, 0), V3(0.62, 0.06, 1.5) * go, if side == 1 then WHITE else o.main, 1, "smooth")
			end
			d:box(cf * CF(0, -0.2, 0.1), V3(0.06, 0.4, 1.5) * go, o.deep, 1, "smooth")
		end
	end
	local hold = at(o.s, 0.1, 0.5)
	local m = if d.low then 6 else 16
	for i = 1, m do
		local f = (o.clock * (0.12 + 0.08 * rand(i)) + rand(i * 5.7)) % 1
		local a = i * 2.4 + 0.4 * sin(o.clock * 0.6 + i)
		local cf = CF(out(a, o.r * (0.9 + 0.6 * rand(i * 2.1)), o.y + (1 - f) * o.top * 1.5)) * ANG(o.clock * 2 + i, i, o.clock * 1.6)
		d:box(cf, V3(0.42, 0.05, 0.42), if i % 3 == 0 then o.deep elseif i % 3 == 1 then o.light else o.main, fade(f) * hold, "smooth")
	end
end

-- shards come flying from everywhere and lock into a slow wheel that glitters
function BY.glass(d: Draw, o: Place)
	local n = if d.low then 8 else 18
	local function shard(i: number): CFrame
		local a, back = behind(i, n)
		a += 0.22 * sin(o.clock * 0.55 + i * 0.4)
		local close = Ease.back(at(o.s, 0.012 * i, 0.45 + 0.012 * i))
		local y = o.y + o.top * (0.08 + (0.3 + 0.85 * back) * rand(i * 2.7)) + 0.2 * sin(o.clock * 1.2 + i)
		return CF(out(a, lerp(16, o.r * (1.25 + 0.3 * rand(i * 6.7)), close), y)) * ANG(0, a + 0.6 * sin(o.clock * 0.7 + i), 0) * ANG(0, 0, 0.5 * sin(i * 2.1) + 0.15 * sin(o.clock + i))
	end
	local hold = at(o.s, 0, 0.2)
	for i = 1, n do
		-- a sliver: a slim plate and the same plate turned a little, so it ends in points
		local cf = shard(i)
		local w, h = 0.26 + 0.26 * rand(i * 3.7), 0.9 + 1.1 * rand(i * 4.9)
		local color = if i % 3 == 0 then o.main else o.light
		d:box(cf, V3(w, h, 0.1), color, 0.8 * hold, "glass")
		d:box(cf * CF(0, h * 0.18, 0) * ANG(0, 0, 0.32), V3(w * 0.8, h * 0.95, 0.08), color:Lerp(WHITE, 0.35), 0.6 * hold, "glass")
	end
	for k = 1, if d.low then 1 else 4 do
		local f = (o.clock * 0.8 + k * 0.29) % 1
		if f < 0.3 and o.s > 0.5 then
			local p = shard((floor(o.clock * 0.8 + k * 0.29) * 5 + k * 4) % n + 1).Position + V3(0, 0, -0.4)
			local long = 1.9 * bump(f / 0.3)
			d:box(CF(p), V3(0.1, long, 0.1), WHITE)
			d:box(CF(p), V3(long, 0.1, 0.1), WHITE)
		end
	end
end

-- lightning walks around it, then small arcs keep jumping
function BY.storm(d: Draw, o: Place)
	for k = 1, if o.calm or d.low then 2 else 5 do
		local x = (o.s - (k - 1) * 0.14) / 0.24
		if x > 0 and x < 1 then
			local a = k * 2.4 + 0.5
			local foot = out(a, o.r * 1.3, o.y)
			local top = foot + V3(5 * sin(k * 3.3), 26, 4 + 3 * cos(k * 1.7))
			local seed = k * 31 + (if o.calm then 0 else floor(x * 5))
			d:zap(top, foot, 1.1 * (1 - x) + 0.1, o.main, 0.45 * (1 - x), seed, 0.14)
			d:zap(top, foot, 0.42 * (1 - x) + 0.08, o.light, 1 - x * x, seed, 0.14)
			d:sparks(foot, x * 0.24, { n = 12, seed = k + 40, color = o.light, color2 = o.main, speed = 20, spread = 0.6, gravity = 30, size = 0.3, long = 3, life = 0.4 })
			d:ring(CF(foot + V3(0, 0.2, 0)), 0.6 + 3.4 * x, 0.4 * (1 - x) + 0.04, o.light, 1 - x)
		end
	end
	local hold = at(o.s, 0.6, 1)
	for k = 1, if d.low then 1 else 3 do
		local beat = o.clock * 1.5 + k * 0.37
		local f = beat % 1
		if f < 0.42 and hold > 0 then
			local seed = floor(beat) * 7 + k * 3
			local a = rand(seed) * 2 * pi
			local b = a + 0.5 + 0.7 * rand(seed + 1)
			d:zap(out(a, o.r * 1.1, o.y + 0.3), out(b, o.r * 1.2, o.y + 0.4 + 2.6 * rand(seed + 2) * (1 + cos(b)) / 2), 0.15, o.light, hold * (1 - f / 0.42), if o.calm then seed else seed + floor(f * 9), 0.3)
		end
	end
	d:motes(CF(0, o.y, 0), o.clock, { n = 14, radius = o.r * 1.2, height = o.top * 1.2, color = o.main, size = 0.22, period = 1.5, spin = 1.2, alpha = hold, seed = 8 })
end

-- ice grows out of the page, snow comes down
function BY.frost(d: Draw, o: Place)
	d:sparks(V3(0, o.y + 0.5, 0), o.s, { n = 22, seed = 35, color = o.light, color2 = WHITE, speed = 13, spread = 0.8, gravity = 12, drag = 1.6, size = 0.3, life = 1, from = o.r * 0.7 })
	local n = if d.low then 7 else 15
	for i = 1, n do
		local a, back = spot(i, n)
		local grow = Ease.back(at(o.s, 0.018 * i, 0.4 + 0.018 * i))
		if grow > 0 then
			local h = (0.9 + 2.7 * rand(i * 2.9)) * (0.26 + 1.05 * back) * grow
			local w = (0.4 + 0.45 * rand(i * 5.9)) * math.min(1, grow)
			local cf = CF(out(a, o.r * (1.02 + 0.2 * rand(i * 8.1)), o.y - 0.1)) * ANG(0, a, 0) * ANG(0.2 + 0.28 * rand(i * 6.3), 0, 0.3 * (rand(i * 1.7) - 0.5))
			d:box(cf * CF(0, h * 0.38, 0) * ANG(0, pi / 4, 0), V3(w, h * 0.78, w), o.main:Lerp(o.light, rand(i * 3.3)), 0.94, "ice")
			if h > 1.3 then
				d:cone(cf * CF(0, h * 0.76, 0), w * 0.62, h * 0.36, o.main:Lerp(o.deep, 0.12))
			end
		end
	end
	local hold = at(o.s, 0.2, 0.9)
	local m = if d.low then 8 else 22
	for i = 1, m do
		local f = (o.clock * (0.1 + 0.07 * rand(i * 1.3)) + rand(i * 4.3)) % 1
		local a = i * 2.4 + 0.5 * sin(o.clock * 0.5 + i)
		d:ball(out(a, o.r * (0.7 + 0.9 * rand(i * 2.7)), o.y + (1 - f) * o.top * 1.6), 0.16 + 0.16 * rand(i * 3.1), WHITE, fade(f) * hold)
	end
end

-- arms of ink reach out of the pool and sway, each holding a drop of gold
function BY.ink(d: Draw, o: Place)
	local n = if d.low then 4 else 8
	local big = Ease.back(at(o.s, 0, 0.4)) * (1 + 1.1 * math.exp(-o.s * 2.6))
	for i = 1, n do
		local a, back = behind(i, n)
		local tall = (1.4 + 2.1 * rand(i * 3.1)) * (0.4 + 0.9 * back) * big
		if tall > 0.2 then
			local foot = out(a, o.r * 1.02, o.y)
			local side, away = V3(cos(a), 0, -sin(a)), V3(sin(a), 0, cos(a))
			local points = {}
			for k = 0, 7 do
				local f = k / 7
				points[8 - k] = foot + V3(0, tall * f, 0) + side * (sin(o.clock * 1.6 + i * 2 - f * 3.4) * 0.3 * f * tall) + away * (0.5 * f * f)
			end
			d:path(points, 0.14, 0.7, o.deep, 1, 1, "smooth")
			d:ball(points[1], 0.36, o.light)
		end
	end
	local hold = at(o.s, 0.3, 1)
	local m = if d.low then 5 else 12
	for i = 1, m do
		local f = (o.clock * 0.18 + rand(i * 5.3)) % 1
		local p = out(i * 2.4 + 0.3 * o.clock, o.r * (0.95 + 0.4 * rand(i * 2.3)), o.y + 0.3 + f * o.top * 1.2)
		d:ball(p, (0.24 + 0.3 * rand(i * 3.9)) * fade(f), if i % 3 == 0 then o.light else o.deep, hold, if i % 3 == 0 then "neon" else "smooth")
	end
end

local Arrive = {}

function Arrive.draw(element: string, d: Draw, o: Place)
	if o.s > 0 then
		(BY[element] or BY.ink)(d, o)
	end
end

Arrive.by = BY -- so a test can see that no element is missing

return Arrive
