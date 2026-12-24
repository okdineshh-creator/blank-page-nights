--!strict
-- Water pieces that several creatures and spells share. t is seconds since the piece began.
local Ease = require(script.Parent.Ease)
local DrawModule = require(script.Parent.Draw)

type Draw = DrawModule.Draw
local Water = {}

Water.Main = Color3.fromHex("1FA2FF")
Water.Light = Color3.fromHex("A6E6FF")
Water.Deep = Color3.fromHex("0B4A9E")
Water.Foam = Color3.fromHex("F2FCFF")
local MAIN, LIGHT, DEEP, FOAM = Water.Main, Water.Light, Water.Deep, Water.Foam

-- one bubble, w studs wide
function Water.bubble(d: Draw, at: Vector3, w: number, alpha: number?)
	local a = alpha or 1
	if a <= 0.02 or w < 0.03 then
		return
	end
	d:ball(at, w, LIGHT, 0.75 * a, "field")
	d:ball(at, w * 0.95, LIGHT, 0.16 * a, "smooth")
	if w > 0.25 and not d.low then
		d:ball(at + Vector3.new(w * 0.2, w * 0.27, w * 0.2), w * 0.17, FOAM, a)
		d:ball(at + Vector3.new(-w * 0.2, w * 0.27, -w * 0.2), w * 0.17, FOAM, a)
	end
end

-- bubbles that drift up from a place and pop
function Water.fizz(d: Draw, at: Vector3, t: number, o: { n: number, radius: number, height: number, size: number?, life: number?, seed: number? })
	local n = if d.low then math.ceil(o.n * 0.4) else o.n
	local life = o.life or 1.1
	for i = 1, n do
		local s = (o.seed or 1) * 7.7 + i * 2.3
		local x = (t - Ease.rand(s) * life * 0.4) / (life * (0.5 + 0.5 * Ease.rand(s + 1)))
		if x > 0 and x < 1 then
			local a = Ease.rand(s + 2) * 2 * math.pi
			local r = o.radius * math.sqrt(Ease.rand(s + 3))
			local w = (o.size or 0.6) * (0.4 + 0.8 * Ease.rand(s + 4)) * math.min(1, x * 6) * (if x > 0.9 then 1.35 else 1)
			local spot = at + Vector3.new(math.cos(a) * r + 0.3 * math.sin(t * 5 + s), 0.2 + o.height * Ease.outQuad(x), math.sin(a) * r)
			Water.bubble(d, spot, w, 1 - Ease.at(x, 0.9, 1))
		end
	end
end

-- a splash on the ground. size 1 = about three studs across
function Water.splash(d: Draw, at: Vector3, t: number, size: number, seed: number?)
	if t < 0 or t > 0.95 then
		return
	end
	local floor = CFrame.new(at.X, at.Y + 0.1, at.Z)
	local out = Ease.outCubic(Ease.at(t, 0, 0.42))
	local fade = 1 - Ease.at(t, 0.12, 0.5)
	d:disc(floor, size * 1.9 * out, MAIN, 0.42 * fade)
	d:ring(floor * CFrame.new(0, 0.04, 0), size * 2.4 * out, size * 0.34 * (1 - out * 0.6), FOAM, fade)
	d:ring(floor * CFrame.new(0, 0.02, 0), size * 1.5 * Ease.outCubic(Ease.at(t, 0.08, 0.6)), size * 0.16, LIGHT, 1 - Ease.at(t, 0.3, 0.7))
	-- crown: a ring of tongues that stand up, lean out and drop
	local tongues = if d.low then 6 else 11
	local up = Ease.at(t, 0, 0.5)
	if up < 1 then
		for i = 1, tongues do
			local s = (seed or 1) * 3.1 + i * 1.7
			local a = i / tongues * 2 * math.pi + Ease.rand(s) * 0.4
			local tall = size * (1.5 + 1.1 * Ease.rand(s + 1)) * Ease.bump(up)
			local r = size * (0.7 + 1.1 * up)
			local cf = floor * CFrame.Angles(0, -a, 0) * CFrame.new(0, tall * 0.42, -r) * CFrame.Angles(math.rad(-24 - 26 * up), 0, 0)
			d:ball(cf, Vector3.new(size * 0.62 * (1 - up * 0.6), tall, size * 0.34 * (1 - up * 0.5)), if i % 2 == 0 then LIGHT else MAIN, 0.85 * (1 - up ^ 3), "smooth")
			d:ball(cf * CFrame.new(0, tall * 0.5, 0), size * 0.3 * (1 - up), FOAM, 1 - up ^ 2)
		end
	end
	-- the middle jumps up
	local jump = Ease.bump(Ease.at(t, 0, 0.45))
	d:ball(at + Vector3.new(0, size * 1.4 * jump, 0), Vector3.new(size * 1.1, size * 2.9 * jump, size * 1.1), LIGHT, 0.7 * jump, "smooth")
	d:sparks(at + Vector3.new(0, 0.4, 0), t, { n = 14 + math.floor(size * 5), seed = seed or 1, color = LIGHT, color2 = FOAM, speed = 9 + size * 5, spread = 0.4, gravity = 34, size = 0.2 + size * 0.09, long = 2, life = 0.75, mat = "smooth" })
end

-- One tongue of water: thick at the foot, thin at the tip, dark below and white where it tears off.
-- foot stands on the water, its front (-z) is the way the tongue leans. curl: 0 straight up, 1 hangs over.
-- colors: { deep, main, light, foam } for something else than water
local BLUE = { DEEP, MAIN, LIGHT, FOAM }
function Water.tongue(d: Draw, foot: CFrame, tall: number, wide: number, curl: number, alpha: number, seed: number, colors: { Color3 }?)
	if alpha <= 0.02 or tall < 0.2 then
		return
	end
	local paint = colors or BLUE
	local DEEP, MAIN, LIGHT, FOAM = paint[1], paint[2], paint[3], paint[4]
	local n = if d.low then 3 else 5
	local side = (Ease.rand(seed) - 0.5) * tall * 0.24
	local function at(x: number): Vector3
		return Vector3.new(side * x * x, tall * (x - 0.42 * curl * x ^ 3), -tall * curl * (0.12 * x + 0.62 * x ^ 2.6))
	end
	for i = 1, n do
		local a, b = at((i - 1) / n), at(i / n)
		local x = (i - 0.5) / n
		local w = wide * (1 - x) ^ 0.8 + wide * 0.08
		local color = if x < 0.4 then MAIN:Lerp(DEEP, 0.55 - x) elseif x < 0.75 then MAIN:Lerp(LIGHT, (x - 0.4) * 2.4) else LIGHT:Lerp(FOAM, (x - 0.75) * 4)
		d:ball(foot * DrawModule.along((a + b) / 2, b - a), Vector3.new(w, (b - a).Magnitude * 2.7, w * 0.62), color, alpha, "smooth")
	end
	local tip = at(1)
	d:ball(foot * CFrame.new(tip), wide * 0.24, FOAM, alpha, "smooth")
	if not d.low then
		local off = at(1.12)
		d:ball(foot * CFrame.new(off + Vector3.new(side * 0.1, wide * 0.1, 0)), wide * 0.13, FOAM, alpha, "smooth")
		-- a line of light up its inner side
		d:ball(foot * CFrame.new(at(0.42) + Vector3.new(0, 0, wide * 0.24)) * CFrame.Angles(math.rad(-8 - 24 * curl), 0, 0), Vector3.new(wide * 0.14, tall * 0.5, wide * 0.14), FOAM, alpha * 0.9, "smooth")
	end
end

-- The crown of a big splash. x: 0 it stands up, 1 it is gone. size: how far it reaches. tall: its highest tongues.
function Water.crown(d: Draw, floor: CFrame, x: number, size: number, tall: number, seed: number, n: number?, colors: { Color3 }?)
	if x <= 0 or x >= 1 then
		return
	end
	local many = n or 18
	if d.low then
		many = math.ceil(many * 0.5)
	end
	local up = Ease.bump(0.06 + 0.94 * x ^ 0.72)
	local gone = 1 - Ease.at(x, 0.72, 1)
	for i = 1, many do
		local s = seed * 2.3 + i * 1.93
		local r1, r2 = Ease.rand(s), Ease.rand(s + 0.41)
		local own = 0.5 + 0.5 * r1 + (if i % 3 == 0 then 0.28 else 0)
		local out = size * (0.34 + 0.52 * Ease.outQuad(x) * (0.8 + 0.4 * r2))
		local foot = floor * CFrame.Angles(0, (i + 0.5 * (r1 - 0.5)) / many * 2 * math.pi, 0) * CFrame.new(0, -0.3, -out)
		Water.tongue(d, foot, tall * own * up, size * (0.15 + 0.1 * r2) * (1 - 0.35 * x), 0.25 + 0.75 * x + 0.2 * r2, gone, s, colors)
	end
end

-- A breaking wave as wide as `width`, standing on cf and rolling toward its front (-z). height may change over time.
function Water.wave(d: Draw, cf: CFrame, width: number, height: number, t: number, alpha: number?)
	local a = alpha or 1
	if a <= 0.02 or height < 0.05 then
		return
	end
	-- one smooth hump, dark at the foot and brighter toward the top
	d:ball(cf * CFrame.new(0, height * 0.2, height * 0.42) * CFrame.Angles(math.rad(-24), 0, 0), Vector3.new(width * 1.1, height * 1.2, height * 1.15), DEEP, 0.95 * a, "smooth")
	d:ball(cf * CFrame.new(0, height * 0.42, height * 0.12) * CFrame.Angles(math.rad(-18), 0, 0), Vector3.new(width * 1.06, height * 1.24, height * 0.8), MAIN, 0.95 * a, "smooth")
	local n = math.clamp(math.floor(width / (if d.low then 2.6 else 1.5)), 4, if d.low then 8 else 14)
	local step = width / n
	for i = 1, n do
		local x = (i - 0.5) * step - width / 2
		local edge = math.sqrt(math.max(0.04, 1 - (x / (width * 0.54)) ^ 2)) -- how much of the full height is left here
		local h = height * edge * (0.96 + 0.08 * math.sin(t * 9 + i * 1.3))
		local foot = cf * CFrame.new(x, 0, (1 - edge) * height * 0.3)
		local wob = Ease.rand(i * 3.3 + math.floor(t * 14)) * 0.2
		-- the lip curls over the front
		d:ball(foot * CFrame.new(0, h * 0.9, -h * 0.2) * CFrame.Angles(math.rad(-64), 0, 0), Vector3.new(step * 1.7, h * 0.8, h * 0.3), LIGHT, 0.95 * a, "smooth")
		-- foam along the top, seen from both sides, and on the tip of the lip
		d:ball(foot * CFrame.new(0, h * (1.0 + wob * 0.3), h * 0.1), Vector3.new(step * 1.5, h * (0.22 + wob * 0.5), h * 0.42), FOAM, a, "smooth")
		-- streaks running up the back, which is the side its caster sees
		if not d.low or i % 2 == 0 then
			local share = math.sqrt(math.max(0, 1 - (x / (width * 0.55)) ^ 2))
			local slide = (t * 1.6 + Ease.rand(i * 1.9)) % 1
			for k = 0, if d.low then 0 else 1 do
				local turn = math.rad(28 + 62 * ((slide + k * 0.5) % 1))
				local p = Vector3.new(x, height * (0.2 + 0.62 * share * math.cos(turn)), height * (0.42 + 0.6 * share * math.sin(turn)))
				d:ball(cf * CFrame.new(p) * CFrame.Angles(turn - math.rad(90) + 0.2, 0, 0), Vector3.new(step * 0.34, height * 0.42 * share, 0.24), if (i + k) % 3 == 0 then FOAM else LIGHT, 0.9 * a * Ease.bump((slide + k * 0.5) % 1), "smooth")
			end
		end
		if not d.low then
			d:ball(foot * CFrame.new(step * 0.2, h * (0.86 - wob), -h * 0.54), step * (0.7 + wob), FOAM, a, "smooth")
			if i % 2 == 0 then
				d:ball(foot * CFrame.new(0, step * 0.2, -h * 0.42 - wob), step * (1 - wob), FOAM, 0.9 * a, "smooth")
			end
		end
	end
end

-- The same wave bent into a circle that rolls outward. arc in degrees centred on the front (-z).
-- rough: 1 a rolling wave, 2 to 3 a splash with a torn edge
function Water.swell(d: Draw, cf: CFrame, radius: number, height: number, t: number, alpha: number?, arc: number?, rough: number?)
	local a = alpha or 1
	if a <= 0.02 or height < 0.05 or radius < 0.5 then
		return
	end
	local whole = arc or 360
	local n = math.clamp(math.floor(radius * math.rad(whole) / (if d.low then 8 else 4.5)), 8, if d.low then 14 else 36)
	local step = math.rad(whole) / n
	local wide = 2 * radius * math.tan(step / 2)
	local wild = rough or 1
	local function crest(k: number): number -- how high it stands at this place, the same at both ends of a full circle
		return height * (0.9 + wild * (0.13 * math.sin(k * step * 3 + t * 5) + 0.08 * math.sin(k * step * 7 - t * 8)) + (wild - 1) * 0.16 * math.sin(k * 2.4 + t * 3))
	end
	for i = 1, n do
		local turn = -math.rad(whole) / 2 + (i - 0.5) * step
		local h = crest(i)
		local foot = cf * CFrame.Angles(0, -turn, 0) * CFrame.new(0, 0, -radius)
		local s = i * 3.3 + math.floor(t * 14)
		local r1, r2, own = Ease.rand(s), Ease.rand(s + 0.7), Ease.rand(i * 7.1)
		-- a long back, a bright face, and a lip that breaks into claws of foam
		d:box(foot * CFrame.new(0, h * 0.22, h * 0.52) * CFrame.Angles(math.rad(-46), 0, 0), Vector3.new(wide * 1.13, h * 1.02, h * 0.34), DEEP, 0.95 * a, "smooth")
		d:box(foot * CFrame.new(0, h * 0.46, h * 0.1) * CFrame.Angles(math.rad(-20), 0, 0), Vector3.new(wide * 1.09, h * 0.84, h * 0.4), MAIN, 0.95 * a, "smooth")
		d:ball(foot * CFrame.new(0, h * 0.9, h * 0.02) * CFrame.Angles(math.rad(-56), 0, 0), Vector3.new(wide * 1.5, h * 0.62, h * 0.34), LIGHT, 0.95 * a, "smooth")
		-- the claw: three pieces that curl over the front, the last one white
		local reach = h * (0.34 + 0.4 * own)
		local lean = foot * CFrame.new(wide * (own - 0.5) * 0.7, h * 0.98, -h * 0.16)
		d:ball(lean * CFrame.new(0, reach * 0.12, -reach * 0.42) * CFrame.Angles(math.rad(-78), 0, 0), Vector3.new(wide * 0.5, reach * 1.1, h * 0.2), LIGHT, a, "smooth")
		d:ball(lean * CFrame.new(0, -reach * 0.06, -reach * 0.98) * CFrame.Angles(math.rad(-122), 0, 0), Vector3.new(wide * 0.3, reach * 0.72, h * 0.15), FOAM, a, "smooth")
		-- foam along the top, small and never the same twice
		for k = 0, if d.low then 0 else 2 do
			local r = Ease.rand(s + k * 1.7)
			d:ball(foot * CFrame.new(wide * ((k - 1) * 0.34 + 0.2 * (r - 0.5)), h * (1.02 + 0.12 * r), h * (0.1 - 0.24 * r)), h * (0.13 + 0.12 * r), FOAM, a, "smooth")
		end
		if not d.low and i % 2 == 0 then
			d:ball(foot * CFrame.new(wide * (0.5 - r2), h * (0.72 + 0.6 * r1), -h * (0.7 + 0.5 * r1)), h * (0.06 + 0.07 * r2), FOAM, a, "smooth")
			-- light running down its back
			d:ball(foot * CFrame.new(wide * (own - 0.5) * 0.6, h * (0.42 + 0.1 * r1), h * 0.62) * CFrame.Angles(math.rad(-46), 0, 0), Vector3.new(wide * 0.1, h * 0.7, h * 0.06), LIGHT, 0.8 * a, "smooth")
		end
	end
end

-- Water turning around a hole, wide at the rim and deep in the middle. open 0 to 1. Lies on cf.
function Water.whirl(d: Draw, cf: CFrame, radius: number, t: number, open: number, alpha: number?)
	local a = alpha or 1
	if a <= 0.02 or open <= 0.02 then
		return
	end
	local r = radius * open
	local rim = 2.3 * open
	d:disc(cf * CFrame.new(0, 0.05, 0), r * 1.02, DEEP, 0.85 * a)
	-- rows from the rim down to the middle, each turning faster than the one outside it
	local rows = if d.low then 4 else 7
	for i = 1, rows do
		local f = 1 - (i - 1) / rows
		local here = r * (0.14 + 0.86 * f)
		local y = 0.12 + rim * f * f
		local spin = t * (2.2 + 4.8 * (1 - f)) + i * 0.9
		for k = 0, 1 do
			d:ring(cf * CFrame.new(0, y, 0) * CFrame.Angles(0, -spin + k * math.pi, 0), here, r * 0.15, if (i + k) % 2 == 0 then MAIN else LIGHT, (0.95 - 0.25 * k) * a, 150)
		end
		d:ring(cf * CFrame.new(0, y + 0.06, 0) * CFrame.Angles(0, -spin + 0.5, 0), here * 1.01, 0.16 + 0.12 * f, FOAM, a, 120)
	end
	-- three arms of foam winding in
	local arms = if d.low then 2 else 3
	local bits = if d.low then 6 else 12
	for arm = 1, arms do
		for k = 1, bits do
			local f = 1 - (k - 0.5) / bits
			local ang = -t * 4.2 - arm / arms * 2 * math.pi - (1 - f) * 4.4
			local at = cf * CFrame.new(math.cos(ang) * r * f, 0.35 + rim * f * f, math.sin(ang) * r * f)
			local w = (0.5 + 0.75 * f) * open
			d:ball(at, Vector3.new(w * 1.2, w * 0.7, w * 1.2), if k % 3 == 0 then LIGHT else FOAM, a, "smooth")
		end
	end
	-- the rim itself: a low rolling edge
	local n = if d.low then 9 else 18
	for i = 1, n do
		local ang = -t * 2.2 + i / n * 2 * math.pi
		local h = 0.9 + 0.35 * math.sin(i * 2.4 + t * 6)
		d:ball(cf * CFrame.Angles(0, ang, 0) * CFrame.new(0, rim + 0.1, -r) * CFrame.Angles(0, 0, 0.2), Vector3.new(2 * math.pi * r / n * 1.3, h, 1.3), if i % 3 == 0 then FOAM else MAIN, 0.95 * a, "smooth")
	end
end

-- a turning jet of water from a to b (used for thrown water)
function Water.drill(d: Draw, head: Vector3, dir: Vector3, t: number, size: number, tail: number)
	local cf = DrawModule.along(head, dir)
	d:ball(cf, Vector3.new(size, size * 2.3, size), MAIN, 0.95, "smooth")
	d:ball(cf * CFrame.new(0, size * 0.5, 0), Vector3.new(size * 0.7, size * 1.3, size * 0.7), FOAM, 0.95)
	local n = if d.low then 5 else 9
	for strand = 0, 1 do
		local points = {}
		for k = n, 0, -1 do
			local along = k / n * tail
			local ang = t * 30 + strand * math.pi - along * 1.5
			local r = size * (0.42 + 0.22 * along / tail * 2)
			points[n - k + 1] = (cf * CFrame.new(math.cos(ang) * r, -along - size * 0.4, math.sin(ang) * r)).Position
		end
		d:path(points, size * 0.05, size * 0.4, if strand == 0 then LIGHT else FOAM, 0.1, 0.95)
	end
end

return Water
