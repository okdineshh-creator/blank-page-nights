--!strict
-- What an ultimate leaves behind. The ground stays marked for a while, deeper beasts leave it burning, and the later
-- blows of an epic or better one hit again. Every element has its own mark, so an effect only draws its own when it
-- wants something better: `after = function(d, t, c) end` with `stay`, and `blows = { 0, 0.5, 1.1 }` if it draws them all.
-- t is always seconds since the first blow.
local Ease = require(script.Parent.Ease)
local DrawModule = require(script.Parent.Draw)
local DepthModule = require(script.Parent.Depth)
local Water = require(script.Parent.Water)

type Draw = DrawModule.Draw
type Depth = DepthModule.Depth
type Mark = (d: Draw, t: number, floor: CFrame, r: number, a: number, c: any, burn: boolean) -> ()

local After = {}
local TAU = 2 * math.pi
local UP = Vector3.new(0, 1, 0)
local function hex(code: string): Color3
	return Color3.fromHex(code)
end
local WHITE, SOOT, SMOKE, ASH = Color3.new(1, 1, 1), hex("1B1518"), hex("3A3238"), hex("6B6068")
local rand = Ease.rand

-- ───────────── pieces to build with ─────────────

-- A stain with a ragged edge, n blobs around a middle. It is never see-through, so the blobs read as one shape: it
-- spreads when it lands (a rises) and dries up from its edge when it leaves (a falls). rim: a thin bright border.
function After.stain(d: Draw, floor: CFrame, r: number, color: Color3, a: number, seed: number, n: number?, mat: string?, rim: Color3?, wide: number?)
	local many = if d.low then 6 else n or 11
	for layer = if rim then 1 else 2, 2 do
		for i = 0, many do
			local s = seed * 1.7 + i * 3.1
			local out, w = 0, r * 1.5
			if i > 0 then
				out, w = r * (0.62 + 0.3 * rand(s + 1)), r * (0.32 + 0.36 * rand(s + 2))
			end
			local k = math.clamp(a * 1.9 - (if i == 0 then 0 else 0.9 * (0.3 + 0.7 * rand(s + 3))), 0, 1)
			local size = w * Ease.outQuad(k)
			if size > 0.1 then
				local ang = (i + rand(s) * 0.8) / many * TAU
				local spot = floor * CFrame.new(math.cos(ang) * out, if layer == 1 then 0.03 else 0.07, math.sin(ang) * out)
				if layer == 1 then
					d:post(spot, size + 2 * (wide or 0.4), 0.1, rim :: Color3, 1)
				else
					d:post(spot, size, 0.1, color, 1, mat or "smooth")
				end
			end
		end
	end
end

-- cracks that run out from the middle. grow 0 to 1
function After.cracks(d: Draw, floor: CFrame, r: number, color: Color3, a: number, seed: number, grow: number, wide: number?, n: number?)
	if grow <= 0.02 or a <= 0.02 then
		return
	end
	local many = if d.low then 4 else n or 8
	for i = 1, many do
		local s = seed * 2.3 + i * 5.9
		local ang = (i + (rand(s) - 0.5) * 0.7) / many * TAU
		local p, reach = floor * CFrame.new(0, 0.16, 0), r * (0.75 + 0.45 * rand(s + 1)) * grow
		local last, turn = p.Position, ang
		for k = 1, 4 do
			turn = ang + (rand(s + k * 1.3) - 0.5) * 0.9
			local nxt = last + (floor:VectorToWorldSpace(Vector3.new(math.cos(turn), 0, math.sin(turn)))) * reach / 4
			local w = (wide or 0.9) * (1 - (k - 1) / 4.4)
			d:box(CFrame.lookAt((last + nxt) / 2, nxt), Vector3.new(w, 0.07, (nxt - last).Magnitude + w * 0.4), color, a)
			last = nxt
		end
	end
end

-- which way the camera is. Shapes that lie inside each other are moved a little toward it, so the inner one shows
local function near(d: Draw, at: Vector3): Vector3
	local gap = d.eye.Position - at
	return if gap.Magnitude < 0.1 then UP else gap.Unit
end

-- one flame: a teardrop with a hot heart on the side that faces the camera
function After.flame(d: Draw, foot: CFrame, wide: number, tall: number, low: Color3, tip: Color3, a: number?)
	if wide < 0.08 then
		return
	end
	d:ball(foot * CFrame.new(0, wide * 0.42, 0), wide, low, a)
	d:cone(foot * CFrame.new(0, wide * 0.5, 0), wide * 0.485, tall, low, a)
	if not d.low then
		local heart = foot + near(d, foot.Position) * wide * 0.34
		d:ball(heart * CFrame.new(0, wide * 0.34, 0), wide * 0.56, tip, a)
		d:cone(heart * CFrame.new(0, wide * 0.38, 0), wide * 0.27, tall * 0.52, tip, a)
	end
end

-- Small flames over a whole circle. Each one licks up, lets go and comes back a step away.
function After.flames(d: Draw, t: number, floor: CFrame, r: number, low: Color3, tip: Color3, a: number, n: number, tall: number, seed: number)
	local many = if d.low then math.ceil(n * 0.5) else n
	for i = 1, many do
		local s = seed + i * 3.7
		local beat = t * (0.9 + 0.5 * rand(s + 2)) + rand(s + 4)
		local hop, x = math.floor(beat), beat % 1
		local ang, out = i * 2.399 + rand(s), r * math.sqrt((i - 0.4) / many)
		local foot = floor * CFrame.new(math.cos(ang) * out + (rand(s + hop * 1.3) - 0.5) * 3, 0, math.sin(ang) * out + (rand(s + hop * 1.7) - 0.5) * 3)
		local h = tall * (0.55 + 0.75 * rand(s + 1 + hop)) * math.sqrt(math.max(0, Ease.bump(x))) * a
		After.flame(d, foot * CFrame.Angles(math.sin(t * 7 + s) * 0.2, 0, math.cos(t * 6 + s) * 0.2), h * 0.46, h, low, tip)
	end
end

-- slow puffs of smoke
function After.smoke(d: Draw, t: number, floor: CFrame, r: number, color: Color3, a: number, n: number, tall: number, seed: number)
	for i = 1, if d.low then math.ceil(n * 0.4) else n do
		local s = seed + i * 4.3
		local x = (t * (0.28 + 0.14 * rand(s)) + rand(s + 1)) % 1
		local ang, out = rand(s + 2) * TAU, r * rand(s + 3)
		local w = (1.4 + 3.4 * x) * (0.7 + 0.6 * rand(s + 4))
		d:ball(floor * CFrame.new(math.cos(ang) * out + math.sin(t + s) * 0.8, 0.6 + tall * x, math.sin(ang) * out), w, color, 0.34 * a * Ease.bump(math.min(1, x * 1.15)), "smooth")
	end
end

-- ───────────── one mark for each element ─────────────
local Marks: { [string]: Mark } = {}

Marks.fire = function(d: Draw, t: number, floor: CFrame, r: number, a: number, c: any, burn: boolean)
	local heat = if burn then a else 1 - Ease.at(t, 0.2, 2)
	After.stain(d, floor, r * 0.8, SOOT, a, c.seed, nil, nil, if heat > 0.05 then c.color.main else nil, 0.42 * heat * (0.8 + 0.2 * math.sin(t * 6)))
	After.cracks(d, floor, r * 0.86, c.color.main:Lerp(c.color.light, 0.4 + 0.3 * math.sin(t * 5)), heat, c.seed, Ease.outQuint(Ease.at(t, 0, 0.25)), if burn then 0.8 else 0.5)
	if burn then
		After.flames(d, t, floor, r, c.color.main, c.color.light, a, 18, 4.6, c.seed)
		d:ring(floor * CFrame.new(0, 0.18, 0), r, 0.4, c.color.main, 0.7 * a)
		d:light(floor.Position + UP * 3, c.color.main, r * 1.6, 1.6 * a)
	end
	After.smoke(d, t, floor, r * 0.6, if burn then SMOKE else ASH, a, if burn then 7 else 4, 11, c.seed)
	d:motes(floor, t, { n = if burn then 18 else 8, radius = r * 0.8, height = 10, color = c.color.light, size = 0.26, period = 2.1, seed = c.seed, alpha = a })
end

Marks.water = function(d: Draw, t: number, floor: CFrame, r: number, a: number, c: any)
	local body = c.color.main:Lerp(c.color.light, 0.28)
	After.stain(d, floor, r * 0.72, body, a, c.seed, 10, nil, c.color.deep, 0.34)
	for i = 1, if d.low then 1 else 4 do -- small puddles beside the big one
		local s = c.seed + i * 5.3
		local ang = i / 4 * TAU + rand(s)
		After.stain(d, floor * CFrame.new(math.cos(ang) * r * 1.02, 0, math.sin(ang) * r * 1.02), r * (0.1 + 0.08 * rand(s + 1)), body, a, s, 4, nil, c.color.deep, 0.3)
	end
	for i = 1, if d.low then 3 else 9 do -- light lies on it in short strokes, and drops fall into it
		local s = c.seed + i * 3.3
		local ang, out = i * 2.4 + rand(s), r * 0.62 * math.sqrt((i - 0.5) / 9)
		local spot = floor * CFrame.new(math.cos(ang) * out, 0.15, math.sin(ang) * out)
		d:ring(spot * CFrame.Angles(0, s, 0), 1 + rand(s + 1) * 1.4, 0.2, WHITE, 0.85 * a, 46 + 14 * math.sin(t * 2 + s))
		local k = (t * 0.7 + rand(s + 2)) % 1
		d:ring(spot, 2.4 * k, 0.12, WHITE, 0.8 * (1 - k) * a)
	end
	d:motes(floor, t, { n = 12, radius = r * 0.8, height = 7, color = c.color.light, size = 0.55, period = 2.6, seed = c.seed, alpha = 0.8 * a, mat = "field" })
end

Marks.frost = function(d: Draw, t: number, floor: CFrame, r: number, a: number, c: any)
	After.stain(d, floor, r * 0.86, hex("E6F6FF"), a, c.seed, 13, nil, c.color.main, 0.3)
	After.cracks(d, floor, r * 0.8, c.color.main, 0.8 * a, c.seed, Ease.outQuint(Ease.at(t, 0, 0.3)), 0.34)
	for i = 1, if d.low then 5 else 13 do -- small icicles that grew out of the ground
		local s = c.seed + i * 2.7
		local ang, out = i * 2.399, r * (0.45 + 0.5 * rand(s))
		local h = (1 + 2.6 * rand(s + 1)) * Ease.back(Ease.at(t, 0.05 + 0.02 * i, 0.4 + 0.02 * i)) * (0.3 + 0.7 * a)
		d:cone(floor * CFrame.new(math.cos(ang) * out, 0, math.sin(ang) * out) * CFrame.Angles(math.sin(ang) * 0.3, 0, -math.cos(ang) * 0.3), 0.3 + h * 0.14, h, if i % 2 == 0 then c.color.light else hex("EAF8FF"), 0.92 * a)
	end
	d:motes(floor, t, { n = 14, radius = r, height = 5, color = WHITE, size = 0.2, period = 3, seed = c.seed, alpha = a })
end

Marks.earth = function(d: Draw, t: number, floor: CFrame, r: number, a: number, c: any)
	After.stain(d, floor, r * 0.6, hex("4A3626"), a, c.seed, 9)
	After.cracks(d, floor, r, hex("2E2018"), 0.95 * a, c.seed, Ease.outQuint(Ease.at(t, 0, 0.2)), 0.7)
	local up = Ease.outQuint(Ease.at(t, 0, 0.16)) * (1 - Ease.inQuad(1 - math.min(1, a * 1.4)))
	for i = 1, if d.low then 6 else 14 do -- slabs that stand up around the hole
		local s = c.seed + i * 4.1
		local ang = i / 14 * TAU + rand(s) * 0.3
		local w = r * (0.13 + 0.1 * rand(s + 1))
		local cf = floor * CFrame.Angles(0, ang, 0) * CFrame.new(0, w * (0.55 * up - 0.45), -r * (0.62 + 0.12 * rand(s + 2))) * CFrame.Angles(math.rad(38 + 24 * rand(s + 3)), 0, rand(s) * 0.5)
		d:box(cf, Vector3.new(w * 1.3, w * 1.5, w * 0.6), if i % 3 == 0 then hex("8A6A48") else hex("6B5038"), a * 2, "smooth")
	end
	d:motes(floor, t, { n = 8, radius = r * 0.8, height = 5, color = c.color.light, size = 0.22, period = 3, seed = c.seed, alpha = a })
end

Marks.air = function(d: Draw, t: number, floor: CFrame, r: number, a: number, c: any)
	for i = 1, 4 do -- the wind is still turning here
		local k = (t * 0.45 + i / 4) % 1
		d:ring(floor * CFrame.new(0, 0.3 + 5 * k, 0) * CFrame.Angles(0, -t * (3 - k) + i * 1.6, 0), r * (0.35 + 0.55 * k), 0.5, if i % 2 == 0 then WHITE else c.color.light, 0.8 * (1 - k) * a, 150)
	end
	for i = 1, if d.low then 1 else 3 do -- small whirlwinds walk around it
		local ang = i / 3 * TAU - t * 0.7
		local out = r * (0.55 + 0.16 * math.sin(t * 1.3 + i * 2))
		local foot = floor * CFrame.new(math.cos(ang) * out, 0, math.sin(ang) * out)
		local h = 6.5 * a
		for k = 0, 1 do -- a cone that stands on its point, one inside the other
			local spin = foot * CFrame.new(0.4 * math.sin(t * 3 + i), h, 0) * CFrame.Angles(math.rad(180) + 0.08 * math.sin(t * 4 + i), 0, 0)
			d:cone(spin, (1.9 - 0.8 * k) * a, h * (1 - 0.1 * k), if k == 0 then c.color.main else WHITE, 0.34 * a)
		end
		for k = 1, 3 do
			d:ring(foot * CFrame.new(0.13 * k * math.sin(t * 3 + i), h * (0.24 + 0.25 * k), 0) * CFrame.Angles(0, -t * 13 + k * 1.3, 0), (0.6 + 0.5 * k) * a, 0.4, WHITE, 0.9 * a, 230)
		end
	end
	for i = 1, if d.low then 4 else 11 do -- leaves and feathers go round with it
		local s = c.seed + i * 3.9
		local ang, out = i * 2.4 - t * (1.8 + rand(s)), r * (0.3 + 0.6 * rand(s + 1))
		local cf = floor * CFrame.new(math.cos(ang) * out, 1 + 4 * rand(s + 2) + math.sin(t * 2 + s), math.sin(ang) * out) * CFrame.Angles(t * 2 + s, -ang, math.sin(t * 3 + s))
		d:ball(cf, Vector3.new(0.5, 0.08, 1.3), if i % 3 == 0 then c.color.main else hex("F4FBF4"), a, "smooth")
	end
end

Marks.storm = function(d: Draw, t: number, floor: CFrame, r: number, a: number, c: any)
	After.stain(d, floor, r * 0.55, hex("20202E"), a, c.seed, 9, nil, c.color.main, 0.26 * (0.6 + 0.4 * rand(math.floor(t * 9))))
	After.cracks(d, floor, r * 0.95, hex("20202E"), 0.85 * a, c.seed, 1, 0.5, 10)
	for i = 1, if d.low then 2 else 5 do -- left-over sparks jump between the cracks
		local beat = math.floor(t * 7 + i * 1.37)
		if rand(beat * 3.1 + i) > 0.45 then
			local s = beat * 1.9 + i * 7
			local a1, a2 = rand(s) * TAU, rand(s + 1) * TAU
			local p = floor * CFrame.new(math.cos(a1) * r * 0.8, 0.3, math.sin(a1) * r * 0.8)
			local q = floor * CFrame.new(math.cos(a2) * r * 0.7, 0.4 + 3 * rand(s + 2), math.sin(a2) * r * 0.7)
			d:zap(p.Position, q.Position, 0.22, if i % 2 == 0 then WHITE else c.color.main, a, s, 0.2)
		end
	end
	d:light(floor.Position + UP * 3, c.color.main, r, (0.5 + 0.9 * rand(math.floor(t * 9))) * a)
end

Marks.sound = function(d: Draw, t: number, floor: CFrame, r: number, a: number, c: any)
	for i = 0, if d.low then 2 else 4 do -- the ground is still humming
		local k = (t * 0.55 + i / 5) % 1
		local w = 1 + 0.02 * math.sin(t * 30 + i)
		d:ring(floor * CFrame.new(0, 0.16 + 0.01 * i, 0), r * k * w, 0.5 * (1 - k) + 0.1, if i % 2 == 0 then c.color.main else c.color.light, 0.85 * (1 - k) * a)
	end
	After.cracks(d, floor, r * 0.7, c.color.deep, 0.7 * a, c.seed, 1, 0.3)
	d:motes(floor, t, { n = 9, radius = r * 0.7, height = 6, color = c.color.light, size = 0.3, period = 2.2, seed = c.seed, alpha = a })
end

Marks.paper = function(d: Draw, t: number, floor: CFrame, r: number, a: number, c: any)
	for i = 1, if d.low then 7 else 20 do -- torn sheets that settle, some still lift at a corner
		local s = c.seed + i * 2.9
		local ang, out = i * 2.399, r * math.sqrt((i - 0.5) / 20)
		local drop = Ease.outQuad(Ease.at(t, 0.1 * rand(s), 0.9 + rand(s + 1)))
		local flap = math.max(0, math.sin(t * 2.2 + s * 3)) ^ 6 * 0.5
		local cf = floor * CFrame.new(math.cos(ang) * out, 0.1 + 0.006 * i + 7 * (1 - drop), math.sin(ang) * out) * CFrame.Angles((1 - drop) * 4 + flap, s, (1 - drop) * 3)
		d:box(cf, Vector3.new(1.7, 0.05, 2.3), if i % 4 == 0 then c.color.main else hex("FBF6E8"), a, "smooth")
	end
end

Marks.glass = function(d: Draw, t: number, floor: CFrame, r: number, a: number, c: any)
	local cool = Ease.at(t, 0.5, 4)
	After.stain(d, floor, r * 0.62, hex("FFC76A"):Lerp(hex("6B3A2E"), cool), a, c.seed, 10, if cool < 0.7 then "neon" else "smooth", hex("FF7A2E"):Lerp(hex("4A2420"), cool), 0.4)
	for i = 1, if d.low then 6 else 15 do -- shards that stick in the ground
		local s = c.seed + i * 3.1
		local ang, out = i * 2.399, r * (0.4 + 0.55 * rand(s))
		local h = 0.8 + 2.4 * rand(s + 1)
		local cf = floor * CFrame.new(math.cos(ang) * out, h * 0.3, math.sin(ang) * out) * CFrame.Angles(math.sin(ang) * 0.6, s, -math.cos(ang) * 0.6)
		d:box(cf, Vector3.new(h * 0.5, h, 0.12), if i % 2 == 0 then c.color.light else c.color.main, 0.75 * a, "glass")
		local glint = math.max(0, math.sin(t * 3 + s * 5)) ^ 12
		d:ball(cf * CFrame.new(0, h * 0.4, 0), 0.6 * glint, WHITE, glint * a)
	end
end

Marks.ink = function(d: Draw, t: number, floor: CFrame, r: number, a: number, c: any)
	After.stain(d, floor, r * 0.85, hex("14121A"), a, c.seed, 15, nil, c.color.main, 0.24)
	d:ring(floor * CFrame.new(0, 0.14, 0), r * (0.5 + 0.02 * math.sin(t * 3)), 0.16, c.color.main, 0.7 * a)
	for i = 1, if d.low then 4 else 10 do -- drops let go of the ground and climb
		local s = c.seed + i * 3.7
		local x = (t * 0.4 + rand(s)) % 1
		local ang, out = rand(s + 1) * TAU, r * 0.7 * math.sqrt(rand(s + 2))
		local w = 0.8 * (1 - x) * (0.5 + rand(s + 3))
		d:ball(floor * CFrame.new(math.cos(ang) * out, 6 * x * x, math.sin(ang) * out), Vector3.new(w, w * (1 + 2 * x), w), if i % 3 == 0 then c.color.main else hex("14121A"), a, "smooth")
	end
end

-- ───────────── what the game calls ─────────────

-- The place it happens: flat on the ground, facing away from the caster.
function After.floor(c: any): CFrame
	local from, to: Vector3 = c.root.Position, c.to
	local flat = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	return if flat.Magnitude < 1 then CFrame.new(to) else CFrame.lookAt(to, to + flat)
end

-- how clear the mark still is. It comes with the blow and leaves in the last third
function After.fade(t: number, stay: number): number
	return Ease.at(t, 0.02, 0.2) * (1 - Ease.smooth(Ease.at(t, stay * 0.66, stay)))
end

function After.draw(d: Draw, t: number, c: any, depth: Depth)
	local a = After.fade(t, depth.after)
	if a <= 0.01 then
		return
	end
	local mark = Marks[c.color.id] or Marks.earth
	mark(d, t, After.floor(c), depth.radius * (if depth.burn > 0 then 1 else 0.8), a, c, depth.burn > 0)
	-- the deepest ones leave their sign hanging in the air for a moment
	if depth.level >= 5 then
		local s = Ease.bump(Ease.at(t, 0.7, 3.4))
		if s > 0 then
			local cf = After.floor(c) * CFrame.new(0, 15 + 2 * t, 0) * CFrame.Angles(math.rad(90), 0, 0)
			d:glyph(cf, 9 + t, c.color.light, 0.55 * s, t * 0.5, 1, 5)
		end
	end
end

-- The late blast of each element. t seconds since it went off, x 0 to 1 over its life.
type Blast = (d: Draw, t: number, x: number, floor: CFrame, r: number, c: any) -> ()
local Blasts: { [string]: Blast } = {}

Blasts.fire = function(d: Draw, t: number, x: number, floor: CFrame, r: number, c: any)
	local up, out = Ease.outQuint(Ease.at(t, 0, 0.2)), Ease.at(x, 0.5, 1)
	local w = r * 0.8 * (1 - out ^ 2)
	local to = near(d, floor.Position + UP * 8)
	for i = 0, 3 do -- a column of fire out of four big flames, one in front of the other
		local lick = 1 + 0.08 * math.sin(t * 31 + i * 2)
		local color = if i == 0 then c.color.deep elseif i == 1 then c.color.main elseif i == 2 then c.color.light else WHITE
		local wide = w * (1 - 0.23 * i) * lick
		local foot = floor * CFrame.new(0, 14 * out, 0) + to * w * 0.17 * i
		d:ball(foot * CFrame.new(0, wide * 0.36, 0), wide, color, 1 - out ^ 3)
		d:cone(foot * CFrame.new(0, wide * 0.4, 0), wide * 0.485, (40 - 8 * i) * up * lick, color, 1 - out ^ 3)
	end
	for i = 1, if d.low then 4 else 9 do
		local s = c.seed + i * 2.7
		local h = 11 * (0.6 + 0.6 * rand(s)) * Ease.bump(math.min(1, 0.1 + x * 1.1))
		local cf = floor * CFrame.Angles(0, i / 9 * TAU + rand(s), 0) * CFrame.new(0, 0, -r * (0.4 + 0.5 * Ease.outCubic(x))) * CFrame.Angles(math.rad(-26), 0, 0)
		After.flame(d, cf, h * 0.4, h, c.color.main, c.color.light)
	end
	for i = 1, if d.low then 3 else 9 do -- black smoke rolls off it
		local s = c.seed + i * 5.1
		local ang, go = i * 2.4, Ease.outCubic(x)
		d:ball(floor * CFrame.new(math.cos(ang) * r * 0.5 * (0.4 + go), 8 + 26 * go * rand(s) + i, math.sin(ang) * r * 0.5 * (0.4 + go)), r * 0.5 * (0.3 + 0.7 * go) * (0.6 + 0.6 * rand(s + 1)) * (1 - 0.4 * x), SMOKE, 0.8 * Ease.bump(0.15 + 0.85 * x), "smooth")
	end
end

Blasts.water = function(d: Draw, t: number, x: number, floor: CFrame, r: number, c: any)
	local up = Ease.outQuint(Ease.at(t, 0, 0.22)) * (1 - Ease.inQuad(Ease.at(x, 0.45, 1)))
	local tall = 32 * up
	local to = near(d, floor.Position + UP * 8)
	for i = 0, 2 do -- a geyser
		local w = r * (0.62 - 0.21 * i) * (1 + 0.05 * math.sin(t * 24 + i * 2))
		d:post(floor * CFrame.new(0, tall / 2, 0) + to * r * 0.14 * i, w, tall + i * 0.6, if i == 0 then c.color.deep elseif i == 1 then c.color.main else c.color.light, 1, "smooth")
	end
	for i = 1, if d.low then 4 else 10 do -- its head breaks into foam
		local s = c.seed + i * 3.1
		local ang = i / 10 * TAU + t * 2
		d:ball(floor * CFrame.new(math.cos(ang) * r * 0.36, tall + 1.6 * rand(s), math.sin(ang) * r * 0.36), r * (0.26 + 0.2 * rand(s + 1)) * up, if i % 3 == 0 then c.color.light else WHITE, 1, "smooth")
	end
	Water.crown(d, floor, x, r * 1.5, 15, c.seed, 15)
end

Blasts.frost = function(d: Draw, t: number, x: number, floor: CFrame, r: number, c: any)
	local gone = 1 - Ease.at(x, 0.72, 1)
	for i = 0, if d.low then 6 else 13 do -- spears of ice stand out of the ground to every side
		local s = c.seed + i * 2.3
		local tall = (if i == 0 then 30 else 13 + 11 * rand(s)) * Ease.back(Ease.at(t, 0.012 * i, 0.16 + 0.012 * i))
		local cf = floor * CFrame.Angles(0, i * 2.399, 0) * CFrame.Angles(math.rad(if i == 0 then 0 else -(24 + 38 * rand(s + 1))), 0, 0)
		local w = tall * 0.12
		local to = near(d, (cf * CFrame.new(0, tall * 0.5, 0)).Position)
		d:cone(cf * CFrame.new(0, -1, 0), w * 1.24, tall * 1.04, c.color.deep, gone)
		d:cone(cf * CFrame.new(0, -0.9, 0) + to * w * 0.42, w, tall * 0.96, if i % 2 == 0 then c.color.main else c.color.light, gone)
		d:cone(cf * CFrame.new(w * 0.2, -0.8, 0) + to * w * 1.1, w * 0.3, tall * 0.74, WHITE, gone)
	end
end

Blasts.earth = function(d: Draw, t: number, x: number, floor: CFrame, r: number, c: any)
	local drop = Ease.inQuad(Ease.at(x, 0.62, 1))
	for i = 0, if d.low then 5 else 10 do -- pillars of rock push up, the tallest in the middle
		local s = c.seed + i * 3.7
		local out = if i == 0 then 0 else r * (0.34 + 0.4 * rand(s))
		local tall = (if i == 0 then 26 else 8 + 12 * rand(s + 1) * (1 - out / r * 0.6)) * Ease.back(Ease.at(t, 0.02 * i, 0.18 + 0.02 * i)) * (1 - drop)
		local w = r * (if i == 0 then 0.36 else 0.2 + 0.1 * rand(s + 2))
		local cf = floor * CFrame.Angles(0, i * 2.399, 0) * CFrame.new(0, 0, -out) * CFrame.Angles(math.rad(-16 * out / r), rand(s) * 3, 0)
		d:box(cf * CFrame.new(0, tall / 2 - 0.5, 0), Vector3.new(w, tall, w), if i % 3 == 0 then hex("8A6A48") else hex("6B5038"), 1, "smooth")
		d:box(cf * CFrame.new(0, tall - 0.3, 0) * CFrame.Angles(0.2, 0.4, 0.1), Vector3.new(w * 1.12, w * 0.4, w * 1.12), c.color.main:Lerp(hex("5C7A3A"), 0.5), 1, "smooth")
	end
	for i = 1, if d.low then 5 else 14 do
		local s = c.seed + i * 4.9
		local go = Ease.outCubic(x)
		d:ball(floor * CFrame.Angles(0, i / 14 * TAU, 0) * CFrame.new(0, 1 + 3 * go * rand(s), -r * (0.5 + 0.8 * go)), Vector3.new(1, 0.62, 1) * r * 0.26 * (0.6 + 0.6 * rand(s + 1)) * (1 - 0.3 * x), hex("CDB79A"), 0.6 * (1 - x ^ 2), "smooth")
	end
end

Blasts.air = function(d: Draw, t: number, x: number, floor: CFrame, r: number, c: any)
	local up, out = Ease.outQuint(Ease.at(t, 0, 0.25)), Ease.at(x, 0.6, 1)
	local n = if d.low then 7 else 14
	for i = 0, 2 do -- a whirlwind, narrow at the foot
		local h = 36 * up
		local spin = floor * CFrame.new(math.sin(t * 9 + i), h, math.cos(t * 8 + i)) * CFrame.Angles(math.rad(180), 0, 0)
		d:cone(spin, r * (0.72 - 0.2 * i) * (1 + 0.8 * out), h, if i == 0 then c.color.main elseif i == 1 then c.color.light else WHITE, (0.26 + 0.12 * i) * (1 - out))
	end
	for i = 1, n do
		local k = i / n
		local wide = r * (0.14 + 0.66 * k ^ 1.5) * (1 + 0.8 * out)
		local sway = 1.6 * k * math.sin(t * 9 + k * 4)
		local cf = floor * CFrame.new(sway, 34 * k * up, sway * 0.6) * CFrame.Angles(0, -t * (30 - 12 * k) + i * 1.1, 0)
		d:ring(cf, wide, 0.9 + 1.5 * k, if i % 3 == 0 then WHITE elseif i % 3 == 1 then c.color.main else c.color.light, 0.95 * (1 - out), 235)
	end
	for i = 1, if d.low then 6 else 18 do
		local s = c.seed + i * 3.3
		local k = (rand(s) + x * 0.9) % 1
		local ang = i * 2.4 - t * 11
		local far = r * (0.3 + 0.7 * k)
		d:ball(floor * CFrame.new(math.cos(ang) * far, 30 * k, math.sin(ang) * far) * CFrame.Angles(t * 8 + s, -ang, s), Vector3.new(0.8, 0.12, 2), if i % 3 == 0 then c.color.main else hex("F4FBF4"), 1 - out, "smooth")
	end
end

Blasts.storm = function(d: Draw, t: number, x: number, floor: CFrame, r: number, c: any)
	for i = 0, if d.low then 2 else 5 do -- bolts come down one after another
		local own = Ease.at(t, 0.05 * i, 0.05 * i + 0.34)
		if own > 0 and own < 1 then
			local s = c.seed + i * 7 + math.floor(t * 24)
			local ang, out = i * 2.399, if i == 0 then 0 else r * (0.35 + 0.4 * rand(c.seed + i))
			local foot = (floor * CFrame.new(math.cos(ang) * out, 0.3, math.sin(ang) * out)).Position
			local from = foot + Vector3.new((rand(c.seed + i * 3) - 0.5) * 18, 52, (rand(c.seed + i * 5) - 0.5) * 18)
			local w = (if i == 0 then 3.4 else 1.9) * (1 - own ^ 2)
			local to = near(d, foot + UP * 14) * w * 1.3
			d:zap(from, foot, w * 1.9, c.color.main, 0.9, s, 0.1)
			d:zap(from + to, foot + to, w, WHITE, 1, s, 0.1)
			d:disc(CFrame.new(foot), w * 2.4 * (1 + own), WHITE, 1 - own)
			d:ring(CFrame.new(foot + UP * 0.1), 2 + r * 0.6 * Ease.outCubic(own), 0.7 * (1 - own) + 0.1, c.color.light, 1 - own)
		end
	end
	for i = 1, if d.low then 3 else 8 do -- and run off over the ground
		local ang = i / 8 * TAU + rand(c.seed + i)
		local far = r * (0.5 + 0.9 * Ease.outCubic(x))
		d:zap(floor.Position + UP * 0.4, (floor * CFrame.new(math.cos(ang) * far, 0.4, math.sin(ang) * far)).Position, 0.6 * (1 - x), if i % 2 == 0 then WHITE else c.color.main, 1 - x, c.seed + i + math.floor(t * 20), 0.24)
	end
end

Blasts.sound = function(d: Draw, t: number, x: number, floor: CFrame, r: number, c: any)
	for i = 0, if d.low then 4 else 8 do -- a bell of rings: it swells from the foot to the mouth and rings out
		local k = i / 8
		local own = Ease.at(t, 0.03 * i, 0.45 + 0.03 * i)
		if own > 0 and own < 1 then
			local bell = 0.3 + 0.62 * (1 - k) ^ 1.6
			local wide = r * bell * (0.5 + 0.85 * Ease.outCubic(own)) * (1 + 0.04 * math.sin(t * 60 + i))
			d:ring(floor * CFrame.new(0, 0.4 + 24 * k * Ease.outCubic(math.min(1, own * 2)), 0), wide, 1.8 * (1 - own) + 0.3, if i % 3 == 0 then WHITE elseif i % 3 == 1 then c.color.light else c.color.main, 1 - own ^ 2)
		end
	end
	local hum = Ease.at(t, 0, 0.3)
	d:post(floor * CFrame.new(0, 12, 0), r * 0.3 * (1 - hum), 24, WHITE, 1 - hum)
	for i = 1, if d.low then 5 else 14 do -- bars of sound stand around it
		local s = c.seed + i * 2.1
		local h = 9 * math.abs(math.sin(t * 17 + s * 3)) * (1 - x)
		d:box(floor * CFrame.Angles(0, i / 14 * TAU, 0) * CFrame.new(0, h / 2, -r * 0.95), Vector3.new(1.1, h, 0.5), if i % 2 == 0 then c.color.main else c.color.light, 1)
	end
end

Blasts.paper = function(d: Draw, t: number, x: number, floor: CFrame, r: number, c: any)
	local up = Ease.outCubic(x)
	for i = 1, if d.low then 14 else 40 do -- a tower of pages whirls up
		local s = c.seed + i * 1.93
		local k = (i / 40 + up * 0.35) % 1
		local ang = i * 0.62 - t * 8
		local wide = r * (0.2 + 0.36 * k + 0.5 * Ease.at(x, 0.5, 1))
		local cf = floor * CFrame.new(math.cos(ang) * wide, 36 * k * Ease.outQuint(Ease.at(t, 0, 0.22)), math.sin(ang) * wide) * CFrame.Angles(0, -ang, 0) * CFrame.Angles(math.sin(t * 12 + s) * 0.5, 0, 0.5)
		d:box(cf, Vector3.new(0.08, 4.8, 3.6), if i % 5 == 0 then c.color.deep elseif i % 2 == 0 then hex("FFFDF5") else hex("EADFC6"), 1 - Ease.at(x, 0.75, 1), "smooth")
	end
	for i = 1, if d.low then 4 else 10 do -- sharp folds shoot out below
		local far = r * (0.3 + 1.1 * Ease.outCubic(x))
		local cf = floor * CFrame.Angles(0, i / 10 * TAU, 0) * CFrame.new(0, 1.4 + 3 * x, -far) * CFrame.Angles(math.rad(-90), 0, 0)
		d:cone(cf, 0.9 * (1 - x), 6 * (1 - 0.5 * x), if i % 2 == 0 then WHITE else c.color.main, 1 - x ^ 2)
	end
end

Blasts.glass = function(d: Draw, t: number, x: number, floor: CFrame, r: number, c: any)
	local gone = 1 - Ease.at(x, 0.74, 1)
	local glow = hex("FFC76A")
	for i = 0, if d.low then 6 else 12 do -- a flower of blades
		local s = c.seed + i * 2.9
		local tall = (if i == 0 then 26 else 12 + 10 * rand(s)) * Ease.back(Ease.at(t, 0.012 * i, 0.17 + 0.012 * i))
		local w = tall * 0.11
		local cf = floor * CFrame.Angles(0, i * 2.399, 0) * CFrame.Angles(math.rad(if i == 0 then 0 else -(22 + 40 * rand(s + 1))), 0, 0)
		local color = if i % 3 == 0 then glow elseif i % 3 == 1 then c.color.main else c.color.light
		local waist = cf * CFrame.new(0, tall * 0.34, 0)
		local to = near(d, waist.Position)
		for k = 0, 1 do -- a crystal is two cones foot to foot. The dark one behind it is its outline
			local ink, big = if k == 0 then hex("2A1226") else color, if k == 0 then 1.16 else 1
			local at = waist + to * w * 0.5 * k
			d:cone(at, w * big, tall * 0.64 * big, ink, gone)
			d:cone(at * CFrame.Angles(math.rad(180), 0, 0), w * big, tall * 0.36 * big, ink, gone)
		end
		d:cone(waist * CFrame.new(-w * 0.25, -tall * 0.1, 0) + to * w * 1.4, w * 0.2, tall * 0.5, WHITE, gone)
	end
	d:sparks(floor.Position + UP * 5, t - 0.32, { n = 40, seed = c.seed + 9, color = c.color.light, color2 = c.color.main, speed = 30, spread = 0.8, gravity = 46, size = 0.8, long = 1.8, life = 0.7, kind = "box", mat = "glass" })
end

Blasts.ink = function(d: Draw, t: number, x: number, floor: CFrame, r: number, c: any)
	local black = hex("14121A")
	local up = Ease.outQuint(Ease.at(t, 0, 0.2)) * (1 - Ease.inQuad(Ease.at(x, 0.5, 1)))
	local to = near(d, floor.Position + UP * 8)
	for i = 0, 1 do -- one thick jet, its violet edge behind it
		local w = r * (if i == 0 then 0.74 else 0.62) * (0.4 + 0.6 * up)
		local foot = floor + to * r * 0.12 * i
		d:ball(foot * CFrame.new(0, w * 0.2, 0), w, if i == 0 then c.color.main else black, 1, if i == 0 then "neon" else "smooth")
		d:cone(foot * CFrame.new(0, w * 0.24, 0) * CFrame.Angles(0.07 * math.sin(t * 9), 0, 0.07 * math.cos(t * 8)), w * 0.485, 38 * up * (if i == 0 then 1.05 else 1), if i == 0 then c.color.main else black, 1)
	end
	for i = 1, if d.low then 3 else 9 do -- it tears into drops
		local s = c.seed + i * 3.1
		local k = Ease.outCubic(math.min(1, x * 1.4)) * (0.6 + 0.4 * rand(s))
		local ang = i * 2.399 + t * 3
		local w = r * 0.14 * (0.6 + 0.8 * rand(s + 1)) * (1 - x)
		local at = floor * CFrame.new(math.cos(ang) * r * 0.5 * k, 34 * k * (1 - 0.5 * x), math.sin(ang) * r * 0.5 * k)
		d:ball(at, w * 1.3, c.color.main, 1)
		d:ball(at + to * w * 0.4, w, black, 1, "smooth")
	end
	Water.crown(d, floor, x, r * 1.5, 15, c.seed, 13, { black, black, c.color.deep, c.color.main })
end

-- The second blow is a ring of force, the third one the element's own late blast from the same place. t: seconds since this blow,
-- below 0 while it gathers. Returns false when it is over.
function After.blow(d: Draw, t: number, c: any, number: number, r: number)
	local floor, col = After.floor(c), c.color
	if number == 2 then
		local x = Ease.at(t, 0, 0.6)
		if t < 0 or x >= 1 then
			return
		end
		local reach, fade = r * (0.4 + 1.5 * Ease.outCubic(x)), 1 - x
		d:wall(floor, reach, 5.5 * (1 - 0.6 * x), col.main, 0.5 * fade, 360, 0.6)
		d:ring(floor * CFrame.new(0, 0.3, 0), reach, 1.6 * fade + 0.2, col.light, fade)
		d:ring(floor * CFrame.new(0, 0.26, 0), reach * 0.8, 0.8 * fade, WHITE, 0.8 * fade)
		for i = 1, if d.low then 6 else 16 do
			local cf = floor * CFrame.Angles(0, i / 16 * TAU, 0) * CFrame.new(0, 1 + 2 * x, -reach)
			d:ball(cf, 2.6 * (0.6 + 0.7 * rand(i * 3.1)) * (1 - 0.5 * x), hex("D9CFC0"), 0.5 * fade, "smooth")
		end
		return
	end
	if t < 0 then -- light is pulled back into the middle
		local x = Ease.at(t, -0.32, 0)
		if x > 0 then
			d:ball(floor.Position + UP * 4, 1 + 5 * x, col.light, 0.9 * x)
			for i = 0, 2 do
				local k = (x * 1.6 + i / 3) % 1
				d:ring(floor * CFrame.new(0, 0.3 + i * 0.02, 0), r * (1 - k) + 1, 0.5, col.light, k)
			end
		end
		return
	end
	local x = Ease.at(t, 0, 0.95)
	if x >= 1 then
		return
	end
	local blast = Blasts[col.id] or Blasts.earth
	blast(d, t, x, floor, r, c)
	local flash = 1 - Ease.at(t, 0, 0.1)
	d:ball(floor.Position + UP * 3, r * 0.9 * (1.2 - flash * 0.4), WHITE, 0.9 * flash)
	d:ring(floor * CFrame.new(0, 0.3, 0), r * (0.4 + 1.1 * Ease.outCubic(x)), 2 * (1 - x) + 0.2, WHITE, 1 - x)
	d:sparks(floor.Position + UP, t, { n = 46, seed = c.seed + 40, color = col.light, color2 = col.main, speed = 46, spread = 0.55, gravity = 44, size = 0.9, long = 2.4, life = 0.8 })
	d:light(floor.Position + UP * 6, col.light, r * 2, 3 * (1 - x))
end

return After
