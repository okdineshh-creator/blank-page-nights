--!strict
-- Shapes every effect can reuse: stars, blades, crystals, smoke, cranes, tuning forks, cracks, blots, magic circles in our
-- own writing and colour-split copies.
-- Like Kit.Draw, each call only says what is on screen in this one frame.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local DrawModule = require(ReplicatedStorage.Shared.Kit.Draw)
local Letters = require(ReplicatedStorage.Shared.Looks.Areas.Letters)
local Soft = require(script.Parent.Soft)

local Ease = Kit.Ease
local along = DrawModule.along
local rand = Ease.rand

export type Draw = DrawModule.Draw
export type Hit = { t: number, at: Vector3, big: boolean? }
export type Cast = any -- see docs/INTERFACES.md, "Effects"

local S = {}

local UP = Vector3.new(0, 1, 0)
local TAU = 2 * math.pi
S.UP = UP
S.white = Color3.new(1, 1, 1)
S.ink = Color3.fromHex("14121A")
S.smoke = Color3.fromHex("3A3346")
S.gold = Color3.fromHex("E2B04A")
S.paper = Color3.fromHex("FBF8F0")

-- ───────────── where things are ─────────────
function S.chest(at: Vector3): Vector3
	return at + Vector3.new(0, 2.7, 0)
end

-- Blow number i of an attack: when and where it lands. Bolts and chains have one line in c.hits for each of them. For all
-- other shapes the game lists every enemy that is struck, so there a blow is found by its place and its time.
function S.hit(c: Cast, i: number): Hit
	local list, a = c.hits, c.attack
	local when, spot = c.hit + (i - 1) * (a.gap or 0), c.spots and c.spots[i]
	local own = a.shape == nil or a.shape == "bolt" or a.shape == "chain"
	if list and list[i] and (own or i == 1 and not spot) then
		return list[i]
	elseif not own and not spot then
		for _, h in list or {} do
			if math.abs(h.t - when) < 0.05 then
				return { t = when, at = h.at, big = h.big }
			end
		end
	end
	return { t = when, at = spot or c.to, big = false }
end

-- where the camera is, so flat shapes can turn to it
function S.eye(d: Draw, c: Cast): CFrame
	return (d :: any).eye or c.eye or CFrame.lookAt((c.root * CFrame.new(0, 15, 22)).Position, (c.root * CFrame.new(0, 2, -12)).Position)
end

-- a frame at `at` that faces the camera: rings and discs drawn on it look round, their front is up on screen
function S.facing(d: Draw, c: Cast, at: Vector3, roll: number?): CFrame
	local eye = S.eye(d, c)
	local toEye = eye.Position - at
	local y = if toEye.Magnitude < 0.1 then UP else toEye.Unit
	local x = eye.RightVector
	x = (x - y * x:Dot(y)).Unit
	return CFrame.fromMatrix(at, x, y, x:Cross(y)) * CFrame.Angles(0, roll or 0, 0)
end

-- flat on the ground, turned the way the caster looks
function S.ground(c: Cast, at: Vector3, lift: number?): CFrame
	return CFrame.new(at.X, at.Y + (lift or 0.1), at.Z) * c.root.Rotation
end

-- Camera for a book's own burst: first right at the book while it wakes, then on the caster while the magic gathers,
-- then thrown back so the whole field shows.
-- side: which shoulder (-1 or 1). tall: how far up the camera looks while it waits, for things that form overhead.
-- See "Ultimates" in docs/INTERFACES.md.
function S.scene(side: number, tall: number?)
	local up = tall or 0
	return {
		camera = function(t: number, c: Cast): (Vector3, Vector3, number, number)
			local root: CFrame = c.root
			local hit = c.hit
			local x = Ease.smooth(Ease.at(t, 0, hit - 0.12))
			local pull = Ease.outQuint(Ease.at(t, hit - 0.16, hit + 0.2))
			local near = (root * CFrame.new(side * (8 - 1.5 * x), 2 + 1.6 * x + up * 0.2 * x, -11 + 1.5 * x - up * 1.15 * x)).Position
			local far = (root * CFrame.new(side * 3, 30, 47)).Position
			local lookNear = (root * CFrame.new(0, 4.2 + (1 + up * 0.55) * x, 0)).Position
			local lookFar = (root * CFrame.new(0, 4, -8)).Position
			local go = Ease.smooth(Ease.at(t, hit * 0.36, hit * 0.62)) -- from the book to the caster
			if go < 1 then
				local book: Vector3 = c.from.Position
				local by = if (root:Inverse() * CFrame.new(book)).X < 0 then -1 else 1 -- it floats at this side
				local come = Ease.outCubic(Ease.at(t, 0, hit * 0.45))
				local close = book + root:VectorToWorldSpace(Vector3.new(by * (2.6 - 1.8 * come), -1.2 + 0.5 * come, -5.4 + 0.5 * come))
				local beside = book + root:VectorToWorldSpace(Vector3.new(by * -0.9, 0.25, 0))
				near = close:Lerp(near, go)
				lookNear = beside:Lerp(lookNear, go)
			end
			local swing = root:VectorToWorldSpace(Vector3.new(side * 20 * math.sin(pull * math.pi), 0, 0)) -- around what hangs overhead, not through it
			return near:Lerp(far, pull) + swing, lookNear:Lerp(lookFar, pull), 52 - 6 * x + 14 * pull, side * 5 * (1 - pull)
		end,
		dim = function(t: number, c: Cast): number
			return 0.55 * Ease.at(t, 0, 0.25) * (1 - Ease.at(t, c.hit, c.hit + 0.35))
		end,
	}
end

-- ───────────── flight ─────────────
-- Path of shot number i from the book to its target. Returns fly(t) -> place, share of the way (0 to 1, more once it landed)
export type Path = { bend: number?, lift: number?, start: number? }
function S.flight(c: Cast, i: number, o: Path?): (number) -> (Vector3, number)
	local opts = (o or {}) :: any
	local h = S.hit(c, i)
	local begin = opts.start or (i - 1) * (c.attack.gap or 0)
	local a: Vector3 = c.from.Position
	local b = S.chest(h.at)
	local long = math.max(0.08, h.t - begin)
	local side = (c.root :: CFrame).RightVector
	local mid = a:Lerp(b, 0.45) + side * (opts.bend or 0) + UP * (opts.lift or 0)
	return function(t: number)
		local x = (t - begin) / long
		local k = math.clamp(x, 0, 1)
		return a * ((1 - k) * (1 - k)) + mid * (2 * k * (1 - k)) + b * (k * k), x
	end
end

-- tapered streak behind something that moves along fly
function S.streak(d: Draw, fly: (number) -> (Vector3, number), t: number, span: number, n: number, width: number, color: Color3, alpha: number, mat: string?)
	local count = if d.low then math.max(2, math.ceil(n / 2)) else n
	local last: Vector3? = nil
	for i = 0, count do
		local f = i / count
		local p, x = fly(t - span * (1 - f))
		if x > 0 and x < 1.02 then
			if last then
				d:beam(last, p, width * (0.15 + 0.85 * f), color, alpha * f, mat)
			end
			last = p
		else
			last = nil
		end
	end
end

-- Short flash where a shot lands, so it never just disappears. The full hit comes from the fight itself.
function S.land(d: Draw, c: Cast, t: number, h: Hit, size: number, roll: number?)
	local x = Ease.at(t, h.t, h.t + 0.13)
	if x > 0 and x < 1 then
		S.star(d, c, S.chest(h.at), size * (0.6 + 0.4 * x), S.white, 1 - x, roll, 8, 0.12, c.color.main)
	end
end

-- Spark at the book when a spell leaves it.
function S.launch(d: Draw, c: Cast, t: number, size: number)
	local x = Ease.at(t, 0, 0.16)
	if x < 1 then
		local at = c.from.Position
		S.wave(d, S.facing(d, c, at), x, size * 0.2, size, size * 0.3, c.color.light, 1, c.color.deep)
		d:ball(at, size * 0.6 * (1 - x), S.white, 1)
	end
end

-- Basic spells come in combos of three. The third one is heavy: bigger, thrown high, and it splashes.
function S.heavy(c: Cast): boolean
	return c.heavy == true or c.step == 3
end

-- How big each step of a combo is drawn.
function S.grow(c: Cast): number
	return if S.heavy(c) then 2 elseif c.step == 2 then 1.4 else 1.15
end

-- Path of each step, for S.flight: the first curves in from the right, the second from the left, the heavy one from above.
function S.swing(c: Cast, wide: number, high: number?): Path
	local lift = high or 0
	if S.heavy(c) then
		return { bend = 0, lift = lift + 6 }
	end
	return { bend = (if c.step == 2 then -wide else wide) * (0.8 + 0.4 * rand(c.seed)), lift = lift }
end

-- Which way a sweeping arm points at time t: from the caster's right to the left, the same way the fight tests it.
function S.arm(c: Cast, t: number): CFrame
	local a = c.attack
	local x = math.clamp((t - c.hit) / math.max(0.05, a.time or 0.5), 0, 1)
	return c.root * CFrame.Angles(0, math.rad((a.angle or 180) * (x - 0.5)), 0)
end

-- When a growing ring leaves the caster, worked out from the first enemy it reaches.
function S.ringStart(c: Cast): number
	local h: Hit? = c.hits and c.hits[1]
	if not h then
		return c.hit
	end
	local gap = h.at - (c.root :: CFrame).Position
	return math.max(0, h.t - Vector3.new(gap.X, 0, gap.Z).Magnitude / (c.attack.speed or 60))
end

-- When the last hit of an attack lands.
function S.last(c: Cast): number
	local a = c.attack
	local list = c.hits
	local late = c.hit + ((a.count or 1) - 1) * (a.gap or 0)
	if list and #list > 0 then
		late = math.max(late, list[#list].t)
	end
	return late
end

-- ───────────── flashes and rings ─────────────
-- Pointed flash that faces the camera: long points at the four sides, short ones between.
-- edge adds a wider star of that colour behind it, so a white flash also shows on white ground.
function S.star(d: Draw, c: Cast, at: Vector3, radius: number, color: Color3, alpha: number, roll: number?, points: number?, thin: number?, edge: Color3?)
	if radius < 0.05 or alpha < 0.02 then
		return
	end
	local cf = S.facing(d, c, at, roll)
	local n = points or 8
	local w = radius * (thin or 0.085)
	for i = 1, n do
		local r = if i % 2 == 0 then radius else radius * 0.46
		local a = i / n * TAU
		local dir = cf:VectorToWorldSpace(Vector3.new(math.sin(a), 0, -math.cos(a)))
		d:cone(along(at, dir), w, r, color, alpha)
		if edge and i % 2 == 0 then
			d:cone(along(at - cf.UpVector * w * 1.4, dir), w * 1.9, r * 1.16, edge, alpha)
		end
	end
end

-- One ring that runs outward and thins away. x is its life from 0 to 1. edge asks for a strong wave: a hot line with a veil behind it.
function S.wave(d: Draw, at: any, x: number, r0: number, r1: number, width: number, color: Color3, alpha: number, edge: Color3?, arc: number?)
	if x <= 0 or x >= 1 then
		return
	end
	local r = r0 + (r1 - r0) * Ease.outCubic(x)
	local w = math.max(0.05, width * (1 - x) ^ 0.7)
	local a = alpha * (1 - x * x)
	if edge then -- a strong wave: a thin hot line in front, its colour as a veil behind it
		local under = (if typeof(at) == "Vector3" then CFrame.new(at) else at) * CFrame.new(0, -0.03, 0)
		d:ring(under, r, w * 1.2, color, a * 0.16, arc)
		d:ring(at, r, math.max(0.1, w * 0.3), color:Lerp(S.white, 0.4), a, arc)
		return
	end
	d:ring(at, r, w, color, a, arc)
end

-- Blade shape: full in the middle, pointed at both ends. Lies flat on cf, middle toward the front.
-- edge draws a dark line along the outside. steps makes big blades smoother.
function S.blade(d: Draw, cf: CFrame, radius: number, arc: number, width: number, color: Color3, alpha: number, edge: Color3?, steps: number?)
	local n = if d.low then 2 else steps or 3
	if edge then
		d:ring(cf * CFrame.new(0, -0.02, 0), radius + width * 0.14, width * 0.3, edge, alpha, arc * 1.03)
	end
	for i = 1, n do
		d:ring(cf * CFrame.new(0, 0.01 * i, 0), radius, width * i / n, color, alpha, arc * math.sqrt(1 - (i - 0.6) / n))
	end
end

-- 0 when something is right in front of the camera, 1 from a comfortable distance on.
function S.clear(d: Draw, c: Cast, at: Vector3, close: number?): number
	local gap = (S.eye(d, c).Position - at).Magnitude
	local near = close or 9
	return math.clamp((gap - near) / near, 0, 1)
end

-- Straight cut across the screen, thick in the middle.
function S.cut(d: Draw, c: Cast, at: Vector3, length: number, width: number, angle: number, color: Color3, alpha: number)
	local cf = S.facing(d, c, at, angle)
	d:ball(cf, Vector3.new(width, width * 0.5, length), color, alpha)
end

-- Thin lines rushing toward or away from a place, like the lines around a big moment on a comic page.
function S.rush(d: Draw, c: Cast, at: Vector3, x: number, r0: number, r1: number, n: number, color: Color3, alpha: number, seed: number)
	local cf = S.facing(d, c, at)
	local count = if d.low then math.ceil(n / 2) else n
	for i = 1, count do
		local a = (i + rand(seed + i) * 0.8) / count * TAU
		local dir = cf:VectorToWorldSpace(Vector3.new(math.sin(a), 0, -math.cos(a)))
		local far = r0 + (r1 - r0) * math.min(1, x * (0.7 + 0.6 * rand(seed + i * 2.3)))
		local long = (r1 - r0) * (0.22 + 0.3 * rand(seed + i * 5.1)) * Ease.bump(x)
		d:cone(along(at + dir * far, dir), 0.12 + long * 0.02, long, color, alpha * (1 - x))
	end
end

-- Colour split: draws the same thing three times, a little apart, in red, green and blue. Nothing when flashes are off.
function S.split(d: Draw, c: Cast, gap: number, alpha: number, fn: (offset: Vector3, color: Color3, alpha: number) -> ())
	if c.calm or gap < 0.02 or alpha < 0.02 then
		return
	end
	local right = S.eye(d, c).RightVector
	fn(right * -gap, Color3.fromRGB(255, 48, 80), alpha)
	fn(right * gap, Color3.fromRGB(40, 200, 255), alpha)
	if not d.low then
		fn(UP * gap * 0.6, Color3.fromRGB(120, 255, 90), alpha * 0.8)
	end
end

-- Colours that run along a ray of light, one table for each colour set.
local RAY = { 0, 1, 0.8, 0 }
S.RAY = RAY
local runs: { [any]: { Color3 } } = setmetatable({}, { __mode = "k" }) :: any
function S.run(c: Cast): { Color3 }
	local set = runs[c.color]
	if not set then
		set = { c.color.main, c.color.light, c.color.light:Lerp(S.white, 0.6), c.color.main }
		runs[c.color] = set
	end
	return set
end

-- A bright place: a soft round glow, a thin star, and its colours coming apart just behind it. Give it the height of the
-- floor, and the glow comes toward the camera (and gets smaller to match) as far as it must, so the floor never cuts it off.
function S.flare(d: Draw, c: Cast, at: Vector3, size: number, gap: number, roll: number, floor: number?)
	if size < 0.1 then
		return
	end
	local eye = S.eye(d, c)
	local look, far = eye.LookVector, math.max(1, (eye.Position - at).Magnitude)
	local room = math.clamp((far - 6) / 20, 0, 1) -- right in front of the camera it must not fill the picture
	size *= 0.35 + 0.65 * room
	local under = size * 0.75 * eye.UpVector.Y - (at.Y - (floor or -1e6))
	local near = if under > 0 then math.min(under / math.max(0.15, -look.Y), far * 0.5) else -1
	local fit = (far - near) / far
	local middle, right = at - look * near, eye.RightVector * size * 0.8 * fit
	d:lick(middle - right, middle - right * 0.35, middle + right * 0.35, middle + right, size * 1.5 * fit, size * 1.5 * fit, S.run(c), RAY, (if c.calm then 0.25 else 0.55) * (0.3 + 0.7 * room))
	S.split(d, c, gap * room, 0.7 * room, function(off, color, alpha)
		S.star(d, c, at + off + look * (gap + 0.5), size, color, alpha, roll, 8, 0.03)
	end)
	S.star(d, c, at, size, S.white, 1, roll, 8, 0.034)
end

-- Light that runs out over the floor in long soft streaks. wide: the angle it fills, in radians, around the front of `facing`.
function S.flood(d: Draw, c: Cast, at: Vector3, t: number, o: { n: number, wide: number, from: number, to: number, width: number, facing: CFrame })
	local n = if d.low then math.ceil(o.n * 0.45) else o.n
	local colors, low = S.run(c), at + UP * 0.7
	for i = 1, n do
		local s = c.seed + i * 9.3
		local a = ((i - 0.5) / n - 0.5) * o.wide + (rand(s) - 0.5) * 0.3
		local dir = o.facing:VectorToWorldSpace(Vector3.new(math.sin(a), 0, -math.cos(a)))
		local x = Ease.at(t, 0.04 + 0.1 * rand(s + 1), 0.8 + 0.5 * rand(s + 2))
		if x > 0 and x < 1 then
			local from = low + dir * o.from * (0.25 + 0.65 * o.to / o.from * x * x)
			local to = low + dir * (o.from + (o.to - o.from) * Ease.outCubic(x))
			d:lick(from, from:Lerp(to, 0.33), from:Lerp(to, 0.66), to, o.width / 6, o.width, colors, RAY, 0.8 * (1 - x))
		end
	end
end

-- ───────────── solid things ─────────────
-- Drawn blob: dark rim, body and a bright core, turned to the camera so all three always show.
function S.glob(d: Draw, c: Cast, at: Vector3, width: number, rim: Color3, body: Color3, core: Color3?, alpha: number, mat: string?)
	if width < 0.06 or alpha < 0.02 then
		return
	end
	local gap = S.eye(d, c).Position - at
	local to = if gap.Magnitude < 0.1 then UP else gap.Unit
	d:ball(at, width * 1.22, rim, alpha, mat)
	d:ball(at + to * width * 0.21, width, body, alpha, mat)
	if core then
		d:ball(at + to * width * 0.48, width * 0.54, core, alpha, mat)
	end
end

-- Teardrop with its tip along the up of cf: flames, drops, fireballs. rim outside, then body, then a bright core.
function S.drop(d: Draw, c: Cast, cf: CFrame, width: number, length: number, rim: Color3, body: Color3, core: Color3?, alpha: number, mat: string?)
	if width < 0.06 or alpha < 0.02 then
		return
	end
	local gap = S.eye(d, c).Position - cf.Position
	local to = if gap.Magnitude < 0.1 then UP else gap.Unit
	local tall = math.max(0.1, length - width * 0.5)
	if not d.low then
		d:ball(cf, width * 1.2, rim, alpha, mat)
		d:cone(cf * CFrame.new(0, width * 0.14, 0), width * 0.59, tall * 1.1, rim, alpha)
	end
	local near = cf + to * width * 0.24
	d:ball(near, width, body, alpha, mat)
	d:cone(near * CFrame.new(0, width * 0.12, 0), width * 0.485, tall * 0.92, body, alpha)
	if core then
		d:ball(cf * CFrame.new(0, width * 0.06, 0) + to * width * 0.52, Vector3.new(width * 0.5, width * 0.72, width * 0.5), core, alpha, mat)
	end
end

-- One pointed tongue of flame along the up of cf: dark behind, then the body, then a short hot heart.
function S.tongue(d: Draw, c: Cast, cf: CFrame, width: number, length: number, alpha: number)
	if width < 0.05 or length < 0.1 or alpha < 0.02 then
		return
	end
	local col = c.color
	local gap = S.eye(d, c).Position - cf.Position
	local to = if gap.Magnitude < 0.1 then UP else gap.Unit
	if not d.low then
		d:cone(cf - to * width * 0.25, width * 0.66, length * 1.12, col.deep, alpha)
	end
	d:cone(cf, width * 0.5, length, col.main, alpha)
	d:cone(cf + to * width * 0.3, width * 0.26, length * 0.62, col.light, alpha)
end

-- Flame standing on `at`: one tall tongue with a hot heart and a small one on each side.
-- x is its life 0 to 1: it shoots up, licks and lets go of the ground. `small` leaves out what only a close look shows.
function S.flame(d: Draw, c: Cast, at: Vector3, width: number, height: number, x: number, t: number, seed: number, lean: Vector3?, small: boolean?)
	if x <= 0 or x >= 1 then
		return
	end
	local col = c.color
	local up = Ease.outQuint(math.min(1, x * 3.2))
	local out = Ease.at(x, 0.55, 1)
	local w = width * (0.5 + 0.5 * up) * (1 - out * out)
	local h = height * up * (1 - out * 0.4)
	local sway = Vector3.new(math.sin(t * 13 + seed * 5), 0, math.cos(t * 11 + seed * 3)) * 0.16
	local foot = at + Vector3.new(0, w * 0.06 + out * height * 0.3, 0)
	local dir = UP + sway + (lean or Vector3.zero)
	S.drop(d, c, along(foot, dir), w, h, col.deep, col.main, nil, 1)
	local gap = S.eye(d, c).Position - at
	local to = if gap.Magnitude < 0.1 then UP else gap.Unit
	local heart = along(foot + to * w * 0.5, dir)
	d:ball(heart, w * 0.56, col.light, 1)
	d:cone(heart * CFrame.new(0, w * 0.06, 0), w * 0.27, h * 0.46, col.light, 1)
	if small and d.low then
		return
	end
	local right = S.eye(d, c).RightVector
	for side = -1, 1, 2 do
		local tall = h * (0.5 + 0.13 * math.sin(t * 17 + side * 2 + seed) + side * 0.12 * (rand(seed) - 0.5) * 2)
		local cf = along(foot + right * side * w * 0.42, UP + right * side * 0.42 - sway + (lean or Vector3.zero))
		if not d.low and not small then
			d:cone(cf, w * 0.36, tall * 1.12, col.deep, 1)
		end
		d:cone(cf + to * w * 0.16, w * 0.27, tall, col.main, 1)
	end
end

-- Real particles, thrown once when t passes `when`: "smoke", "dust", "mist", "flame" or "embers", see Soft.luau.
-- key tells apart calls of one effect that have the same kind and the same moment.
function S.soft(d: Draw, c: Cast, t: number, when: number, kind: string, at: Vector3, o: Soft.Options, key: number?)
	local since = t - when
	if since < 0 then
		return
	end
	local show = (d.to :: any).soft :: ((any, string, Vector3, Soft.Options, number) -> ())?
	if show then -- a preview that can show them
		show(d.to, kind, at, o, since)
		return
	elseif not Soft.real or since > 0.25 then
		return
	end
	local done: { [string]: { [number]: boolean } } = c.soft or {}
	c.soft = done
	local own: { [number]: boolean } = done[kind] or {}
	done[kind] = own
	local id = when + (key or 0)
	if own[id] then
		return
	end
	own[id] = true
	local plan = Soft.plan(kind, o, d.low)
	if plan then
		local ok, why = pcall(Soft.play, kind, at, plan)
		if not ok then
			Soft.real = false
			warn(`[Blank Page Nights] soft effects: {why}`)
		end
	end
end

-- Cloud of smoke or dust. t in seconds. In the game it is made of real particles, in our previews of soft round layers.
-- kind: "smoke" hangs in the air, "dust" rolls out over the ground. Without it dark clouds are smoke and pale ones dust.
-- bunch: how many puffs stay together in one small cloud (previews only).
type Puffs = { n: number, size: number, spread: number, rise: number?, life: number?, color: Color3, rim: Color3?, seed: number?, alpha: number?, up: number?, bunch: number?, kind: string? }
function S.puffs(d: Draw, c: Cast, at: Vector3, t: number, o: Puffs)
	local life = o.life or 0.8
	if t <= 0 or t >= life * (if (d.to :: any).soft then 1.4 else 1) then
		return
	end
	local seed = o.seed or 1
	local rise = o.rise or 1
	if Soft.real or (d.to :: any).soft then
		if t < 0.25 or not Soft.real then
			local dark = o.color.R + o.color.G + o.color.B < 1.2
			local kind = o.kind or (if dark then "smoke" else "dust")
			local flat = o.spread * 0.55
			S.soft(d, c, t, 0, kind, at + Vector3.new(0, o.size * 0.3 + (o.up or 0) * 0.5, 0), {
				n = o.n * 1.2, size = o.size * 1.5, colors = { o.color, o.color:Lerp(if dark then S.ink else S.white, 0.25) }, wide = Vector3.new(flat, math.max(0.5, o.up or 0.5), flat),
				life = { life * 0.75, life * 1.4 }, speed = { o.spread * 0.4, o.spread * 1.7 }, rise = rise * 1.2 / (life * life), see = o.alpha, seed = seed,
			}, seed * 131 + o.size * 17 + o.spread * 7 + math.floor(at.X / 3) * 3.1 + math.floor(at.Z / 3) * 5.3)
		end
		return
	end
	local n = if d.low then math.ceil(o.n * 0.5) else o.n
	local bunch = o.bunch or 1
	local shade = o.color:Lerp(S.ink, 0.22)
	for i = 1, n do
		local s = seed * 3.7 + i * 1.93
		local own = life * (0.72 + 0.28 * rand(s))
		local x = t / own
		if x < 1 then
			local group = math.ceil(i / bunch)
			local a = (group + rand(seed * 2.3 + group) * 0.7) / math.ceil(n / bunch) * TAU + (if bunch > 1 then (rand(s + 1) - 0.5) * 0.8 else 0)
			local go = Ease.outCubic(x) * o.spread * (0.55 + 0.5 * rand(s + 2))
			local r = 0.5 * o.size * (0.75 + 0.6 * rand(s + 3)) * (0.45 + 0.8 * Ease.outCubic(math.min(1, x * 1.6)))
			local alpha = (o.alpha or 1) * math.min(1, x * 9) * (1 - x) ^ 1.3
			local p = at + Vector3.new(math.cos(a) * go, rise * x + (o.up or 0) * rand(s + 4) + r * 0.6, math.sin(a) * go)
			local cf = S.facing(d, c, p, s)
			d:disc(cf, r * 1.25, shade, alpha * 0.2)
			d:disc(cf * CFrame.new(0, 0.04, -r * 0.05), r * 0.95, o.color, alpha * 0.32)
			if not d.low then
				d:disc(cf * CFrame.new(r * 0.12, 0.08, -r * 0.14), r * 0.6, o.color, alpha * 0.4)
			end
		end
	end
end

-- A gem or icicle: dark edge, coloured body, a line of light. Long point along the up of cf, foot is the length of the short point (0 to 1).
function S.gem(d: Draw, c: Cast, cf: CFrame, width: number, height: number, rim: Color3, body: Color3, light: Color3, alpha: number, foot: number?)
	if height < 0.08 or alpha < 0.02 then
		return
	end
	local gap = S.eye(d, c).Position - cf.Position
	local to = if gap.Magnitude < 0.1 then UP else gap.Unit
	local low = height * (foot or 0.36)
	local flip = CFrame.Angles(math.pi, 0, 0)
	if not d.low then
		d:cone(cf - to * width * 0.3, width * 0.62, height * 1.08, rim, alpha)
		if low > 0 then
			d:cone((cf - to * width * 0.3) * flip, width * 0.62, low * 1.15, rim, alpha)
		end
	end
	d:cone(cf, width * 0.5, height, body, alpha)
	if low > 0 then
		d:cone(cf * flip, width * 0.5, low, body, alpha)
	end
	d:cone(cf + to * width * 0.34, width * 0.13, height * 0.72, light, alpha)
end

-- Spike standing on the ground, leaning by lean radians toward dir. rim is the dark outside, then body, then a bright core.
function S.spike(d: Draw, c: Cast, at: Vector3, width: number, height: number, lean: number, dir: Vector3, rim: Color3, body: Color3, core: Color3?, alpha: number)
	if height < 0.05 then
		return
	end
	local cf = along(at, UP + dir * lean)
	local gap = S.eye(d, c).Position - at
	local to = Vector3.new(gap.X, 0, gap.Z)
	to = if to.Magnitude < 0.1 then Vector3.new(0, 0, 1) else to.Unit
	d:cone(cf, width * 0.5, height, rim, alpha)
	d:cone(cf + to * width * 0.14, width * 0.4, height * 0.88, body, alpha)
	if core and not d.low then
		d:cone(cf + to * width * 0.36, width * 0.17, height * 0.7, core, alpha)
	end
end

-- Rough rock from three turned blocks.
function S.rock(d: Draw, cf: CFrame, size: number, color: Color3, top: Color3, alpha: number?)
	local a = alpha or 1
	d:box(cf, Vector3.new(size, size * 0.8, size * 0.9), color, a, "smooth")
	d:box(cf * CFrame.Angles(0.6, 0.7, 0.3), Vector3.new(size * 0.85, size * 0.85, size * 0.85), color, a, "smooth")
	d:box(cf * CFrame.new(0, size * 0.18, 0) * CFrame.Angles(0.2, 0.5, -0.3), Vector3.new(size * 0.8, size * 0.66, size * 0.8), top, a, "smooth")
end

-- Slab of ground that tips up. dir points outward, up 0 to 1. Every seed breaks a little differently.
function S.slab(d: Draw, at: Vector3, dir: Vector3, width: number, height: number, up: number, side: Color3, top: Color3, alpha: number, seed: number)
	if up <= 0.01 or alpha < 0.02 then
		return
	end
	local r1, r2 = rand(seed) - 0.5, rand(seed + 1) - 0.5
	local cf = CFrame.lookAt(at, at + dir) * CFrame.new(0, height * (up - 1) * 0.5, 0) * CFrame.Angles(-0.42 * up + r1 * 0.3, r2 * 0.5, r1 * 0.45)
	d:box(cf * CFrame.new(0, height * 0.3, 0), Vector3.new(width, height, width * 0.36), side, alpha, "stone")
	d:box(cf * CFrame.new(r2 * width * 0.1, height * 0.82, 0), Vector3.new(width * 1.05, height * 0.11, width * 0.44), top, alpha, "stone")
	if not d.low then
		d:box(cf * CFrame.new(width * 0.34, height * 0.12, -width * 0.05) * CFrame.Angles(0, 0.2, 0.2 + r2 * 0.4), Vector3.new(width * 0.5, height * 0.86, width * 0.4), side:Lerp(S.ink, 0.35), alpha, "stone")
	end
end

-- Cracks running out over the ground. open 0 to 1 is how far they got. bends: pieces in each crack.
function S.cracks(d: Draw, at: Vector3, radius: number, n: number, open: number, dark: Color3, glow: Color3, alpha: number, seed: number, bends: number?, thin: number?)
	if open <= 0 or alpha < 0.02 then
		return
	end
	local count = if d.low then math.ceil(n * 0.6) else n
	local parts = bends or 3
	for i = 1, count do
		local s = seed + i * 4.7
		local a = (i + (rand(s) - 0.5) * 0.7) / count * TAU
		local long = radius * (0.6 + 0.4 * rand(s + 1)) * open
		local last = at + Vector3.new(0, 0.07, 0)
		for k = 1, parts do
			a += (rand(s + k * 2.1) - 0.5) * 0.9
			local p = last + Vector3.new(math.cos(a), 0, math.sin(a)) * (long / parts)
			local w = radius * 0.06 * (thin or 1) * (1.15 - k * 0.9 / parts)
			local mid = CFrame.lookAt((last + p) / 2, p)
			d:box(mid, Vector3.new(w * 2, 0.06, long / parts + w), dark, alpha, "smooth")
			if glow ~= dark and k < parts then
				d:box(mid * CFrame.new(0, 0.04, 0), Vector3.new(w * 0.7, 0.05, long / parts), glow, alpha)
			end
			last = p
		end
	end
end

-- Ink spot on the ground: a pool, thick arms and loose drops.
function S.blot(d: Draw, at: Vector3, radius: number, color: Color3, alpha: number, seed: number, arms: number?)
	if radius < 0.05 or alpha < 0.02 then
		return
	end
	local y = at + Vector3.new(0, 0.08, 0)
	d:ball(y, Vector3.new(radius * 1.5, 0.1, radius * 1.4), color, alpha, "smooth")
	local n = if d.low then math.ceil((arms or 9) * 0.6) else (arms or 9)
	for i = 1, n do
		local s = seed + i * 2.71
		local a = (i + rand(s) * 0.7) / n * TAU
		local long = radius * (0.7 + 0.75 * rand(s + 1))
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local turn = CFrame.lookAt(y, y + dir)
		d:ball(turn * CFrame.new(0, 0, -long * 0.55), Vector3.new(radius * (0.2 + 0.2 * rand(s + 2)), 0.09, long * 1.1), color, alpha, "smooth")
		if i % 2 == 0 then
			local w = radius * (0.1 + 0.16 * rand(s + 3))
			d:ball(y + dir * long * 1.28, Vector3.new(w, 0.09, w), color, alpha, "smooth")
		end
	end
end

-- ───────────── folded, written and frozen things ─────────────
-- Folded paper crane, all sharp triangles. flap -1 to 1, nose toward -z. accent shows under the wings and at the tips.
function S.crane(d: Draw, cf: CFrame, size: number, flap: number, color: Color3, accent: Color3, alpha: number)
	local s = size
	if s < 0.06 then
		return
	end
	local shade = color:Lerp(S.smoke, 0.32)
	local lit = color:Lerp(S.smoke, 0.16)
	for side = -1, 1, 2 do
		local wing = cf * CFrame.new(side * s * 0.05, s * 0.1, s * 0.03) * CFrame.Angles(0, 0, side * (flap * 0.85 - math.pi / 2 + 0.12)) * CFrame.Angles(0.12, 0, 0)
		d:cone(wing, s * 0.25, s * 1.02, lit, alpha)
		d:cone(wing * CFrame.new(side * s * 0.07, 0, s * 0.04), s * 0.28, s * 1.12, accent, alpha)
	end
	d:cone(cf * CFrame.new(0, s * 0.02, -s * 0.05) * CFrame.Angles(-0.72, 0, 0), s * 0.13, s * 0.86, shade, alpha)
	d:cone(cf * CFrame.new(0, s * 0.02, s * 0.05) * CFrame.Angles(0.95, 0, 0), s * 0.13, s * 0.92, shade, alpha)
	d:cone(cf * CFrame.new(0, s * 0.65, -s * 0.6) * CFrame.Angles(-1.95, 0, 0), s * 0.075, s * 0.26, accent, alpha)
	d:cone(cf * CFrame.new(0, s * 0.14, 0) * CFrame.Angles(math.pi, 0, 0), s * 0.2, s * 0.36, lit, alpha)
end

-- Small paper crane for flocks: two wings, a neck and a red tail.
function S.bird(d: Draw, cf: CFrame, size: number, flap: number, color: Color3, accent: Color3, alpha: number)
	if size < 0.06 then
		return
	end
	local lit = color:Lerp(S.smoke, 0.16)
	for side = -1, 1, 2 do
		d:cone(cf * CFrame.Angles(0, 0, side * (flap * 0.8 - math.pi / 2 + 0.15)), size * 0.24, size, if side == 1 then lit else color:Lerp(S.smoke, 0.32), alpha)
	end
	d:cone(cf * CFrame.Angles(0.95, 0, 0), size * 0.14, size * 0.85, accent, alpha)
	if not d.low then
		d:cone(cf * CFrame.Angles(-0.72, 0, 0), size * 0.13, size * 0.8, lit, alpha)
	end
end

-- Torn bits of paper: thrown out and up, then they rock down slowly.
function S.scraps(d: Draw, at: Vector3, t: number, o: { n: number, seed: number, speed: number, up: number, size: number, life: number, color: Color3, color2: Color3?, fall: number? })
	if t <= 0 or t >= o.life then
		return
	end
	local n = if d.low then math.ceil(o.n * 0.45) else o.n
	for i = 1, n do
		local s = o.seed * 5.3 + i * 1.71
		local x = t / (o.life * (0.65 + 0.35 * rand(s)))
		if x < 1 then
			local a = (i + rand(s + 1)) / n * TAU
			local out = o.speed * (0.35 + 0.65 * rand(s + 2)) * (1 - math.exp(-3.4 * t)) / 3.4
			local high = o.up * (0.4 + 0.6 * rand(s + 3)) * (1 - math.exp(-5 * t)) - (o.fall or 3) * t * t
			local rock = math.sin(t * 7 + s) * 0.5 * math.min(1, t * 3)
			local p = at + Vector3.new(math.cos(a) * out + rock, high, math.sin(a) * out + rock * 0.6)
			local w = o.size * (0.6 + 0.7 * rand(s + 4)) * (1 - x ^ 4)
			local color = if o.color2 and i % 3 == 0 then o.color2 else o.color
			d:box(CFrame.new(p) * CFrame.Angles(math.sin(t * 6 + s) * 0.9, s + t * 2, math.cos(t * 5 + s) * 0.9), Vector3.new(w, 0.05, w * 0.7), color, 1, "smooth")
		end
	end
end

-- The mark of sound magic: a golden tuning fork that faces the camera and shivers, with a dark edge. double: a ring hums around it.
function S.note(d: Draw, c: Cast, at: Vector3, size: number, color: Color3, rim: Color3, alpha: number, roll: number?, double: boolean?)
	if size < 0.05 or alpha < 0.02 then
		return
	end
	local flat = S.facing(d, c, at, (roll or 0) * 0.6)
	local front = flat * CFrame.Angles(-math.pi / 2, 0, 0) -- now x is right and y is up on screen
	local s = size
	local hum = 0.035 * math.sin((at.X + at.Y + at.Z) * 9)
	for layer = if d.low then 2 else 1, 2 do
		local cf = if layer == 1 then front * CFrame.new(0, 0, -s * 0.25) else front
		local g = if layer == 1 then s * 0.13 else 0
		local tone = if layer == 1 then rim else color
		for side = -1, 1, 2 do -- the two prongs
			d:box(cf * CFrame.new(side * s * (0.2 + hum), s * 0.3, 0), Vector3.new(s * 0.1 + g, s * 1.02 + g, s * 0.1), tone, alpha)
		end
		d:box(cf * CFrame.new(0, -s * 0.24, 0), Vector3.new(s * 0.5 + g, s * 0.11 + g, s * 0.1), tone, alpha)
		d:cone(cf * CFrame.new(0, -s * 0.24, 0) * CFrame.Angles(math.pi, 0, 0), s * 0.09 + g * 0.5, s * 0.72 + g, tone, alpha)
	end
	if double and not d.low then
		d:ring(flat, s * 0.78, s * 0.07, color, alpha * 0.8)
	end
end

-- One letter of our own ink script lying on cf, its head towards -Z. size: how high it is. which: any number.
function S.letter(d: Draw, cf: CFrame, size: number, color: Color3, alpha: number, which: number)
	local k = size / 1.6
	for _, mark in Letters[math.floor(math.abs(which)) % #Letters + 1] do
		local at = cf * CFrame.new(mark[2] * k, 0, -mark[3] * k)
		local wide = mark[4] * k
		if mark[1] == "drop" then
			d:disc(at, wide / 2, color, alpha)
		elseif mark[1] == "leaf" then
			d:box(at * CFrame.Angles(0, math.pi / 4, 0), Vector3.new(wide * 0.75, 0.04, wide * 0.75), color, alpha)
		else
			d:box(at, Vector3.new(wide, 0.04, mark[5] * k), color, alpha)
		end
	end
end

-- Magic circle: a band of our own writing between two rings, and a star that turns inside it. open 0 to 1 writes it.
-- Takes the same as d:glyph, so either can stand in for the other. sides 0 leaves out the star.
function S.glyph(d: Draw, at: CFrame, radius: number, color: Color3, alpha: number, t: number, open: number?, sides: number?)
	local o = math.min(1, open or 1)
	if o <= 0 or alpha < 0.02 or radius < 0.1 then
		return
	end
	local arc = 360 * o
	local w = math.max(0.06, radius * 0.026)
	local turn = -t * 0.35
	d:ring(at * CFrame.Angles(0, t * 0.6, 0), radius, w * 1.5, color, alpha, arc)
	d:ring(at * CFrame.new(0, 0.02, 0) * CFrame.Angles(0, turn, 0), radius * 0.79, w, color, alpha * 0.9, arc)
	d:ring(at * CFrame.new(0, 0.02, 0) * CFrame.Angles(0, t, 0), radius * 0.4, w, color, alpha * 0.9, arc)
	local n = if d.low then 8 else 14
	for i = 1, n do
		local x = Ease.at(o, i / n * 0.85, i / n * 0.85 + 0.15) -- one letter after the other
		if x > 0 then
			local cf = at * CFrame.Angles(0, turn - i / n * TAU, 0) * CFrame.new(0, 0.03, -radius * 0.895)
			if d.low then
				d:box(cf, Vector3.new(w * 1.2, 0.03, radius * (if i % 2 == 0 then 0.13 else 0.07)), color, alpha * x)
			else
				S.letter(d, cf, radius * 0.125 * (1.6 - 0.6 * x), color, alpha * x, i * 7 + (sides or 0))
			end
		end
	end
	local points = sides or 4
	if points > 0 and o > 0.5 then
		local r = radius * 0.77 * (o - 0.5) * 2
		for layer = 0, 1 do
			for i = 1, points do
				local a = (i + layer * 0.5) / points * TAU + t * 0.5
				local b = a + TAU / points
				d:beam(at * Vector3.new(math.cos(a) * r, 0.03, math.sin(a) * r), at * Vector3.new(math.cos(b) * r, 0.03, math.sin(b) * r), w * 0.7, color, alpha * 0.85)
			end
		end
	end
end

-- Six armed snow star lying on cf. open 0 to 1 grows the arms. edge is a darker line under it. twigs: pairs on each arm (2).
function S.flake(d: Draw, cf: CFrame, radius: number, width: number, color: Color3, alpha: number, open: number, edge: Color3?, twigs: number?)
	if open <= 0 or alpha < 0.02 then
		return
	end
	local r = radius * open
	for i = 1, 6 do
		local arm = cf * CFrame.Angles(0, i / 6 * TAU, 0)
		if edge then
			d:box(arm * CFrame.new(0, -0.04, -r / 2), Vector3.new(width * 2, width * 0.3, r + width), edge, alpha)
		end
		d:box(arm * CFrame.new(0, 0, -r / 2), Vector3.new(width, width * 0.3, r), color, alpha)
		if open > 0.5 then
			local k = (open - 0.5) * 2
			for step = 1, if d.low then 1 else twigs or 2 do
				local z = -r * (0.36 + step * 0.22)
				local long = radius * (0.36 - step * 0.09) * k
				for side = -1, 1, 2 do
					local twig = arm * CFrame.new(0, 0, z) * CFrame.Angles(0, side * -0.95, 0)
					d:box(twig * CFrame.new(0, 0, -long / 2), Vector3.new(width * 0.9, width * 0.28, long), if edge and step == 2 then edge else color, alpha)
				end
			end
		end
	end
end

return S
