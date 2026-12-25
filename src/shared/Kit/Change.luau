--!strict
-- How a devil changes its form. The Kid is caught by its own power, pieces of its element fly up and shut it into a shell,
-- the shell beats twice and bursts, and the Adult rises out of it. The way back is short: the Adult folds itself up and
-- what is left over is the Kid again. Numbers and drawing only, so the game (Controllers/Forms) and films show the same.
--
--   0.00  the eyes flare, light is pulled in from all sides, the ground begins to crack
--   0.30  pieces tear loose and spiral in: rock, plate, scale, feather or swarm
--   1.00  the shell is shut. It beats, light breaks through the seams
--   1.25  it bursts. Shock ring, crater, the Adult breaks out (its clip "rise" starts here)
--   2.60  the Adult stands, the camera is back. The ground cools for a while longer
local Ease = require(script.Parent.Ease)
local Blaze = require(script.Parent.Blaze)
local DrawModule = require(script.Parent.Draw)

type D = DrawModule.Draw
export type Style = { shell: string, dark: Color3, glow: Color3, hot: Color3, title: string?, still: boolean? } -- still: the Kid does not spin into it
export type Cast = {
	root: CFrame, -- on the ground where the Adult stands, turned the way it looks
	from: CFrame, -- where the Kid hung when it began
	tall: number, kid: number, -- how high the Adult and the Kid are
	seed: number, mine: boolean, calm: boolean, low: boolean,
	turn: number, reach: number, -- degrees beside the front where the camera stands, and how much of its distance is free (0.5 to 1)
	style: Style, tone: Blaze.Tone,
}

local UP = Vector3.new(0, 1, 0)
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.fromHex("08060A")
local sin, cos, rad = math.sin, math.cos, math.rad
local TAU = 2 * math.pi

local Change = {}
Change.Times = { shut = 1, burst = 1.25, stand = 2.6, cool = 5.8, fold = 0.62, pop = 0.74, back = 1.2 }
local T = Change.Times

-- fire, cracks and light in the devil's own colours
function Change.tone(style: Style): Blaze.Tone
	local dark, glow, hot = style.dark, style.glow, style.hot
	local deep = glow:Lerp(BLACK, 0.55)
	return {
		edge = { glow:Lerp(BLACK, 0.3), deep, dark:Lerp(BLACK, 0.4), BLACK },
		body = { hot, glow, deep, dark:Lerp(BLACK, 0.5) },
		heart = { hot:Lerp(WHITE, 0.75), hot, glow },
		pour = { hot:Lerp(WHITE, 0.6), hot, glow, deep, dark:Lerp(BLACK, 0.5) },
		core = { hot:Lerp(WHITE, 0.7), hot, glow, deep, BLACK },
		glow = glow,
		vein = { deep:Lerp(BLACK, 0.4), glow:Lerp(BLACK, 0.2), glow:Lerp(hot, 0.5), hot:Lerp(WHITE, 0.6) },
	}
end

-- the middle of the shell
function Change.heart(c: Cast): Vector3
	return c.root.Position + UP * c.tall * 0.42
end

-- where the Kid is, until the shell shuts at 1.0
function Change.kid(t: number, c: Cast): CFrame
	local x = Ease.smooth(Ease.at(t, 0.12, 0.72))
	local a = c.from.Position
	local b = Change.heart(c) - UP * c.kid * 0.5
	local lift = UP * c.tall * 0.22 * Ease.bump(x)
	local shiver = math.max(0, t - 0.3) * 0.08
	local p = a:Lerp(b, x) + lift + Vector3.new(sin(t * 61) * shiver, 0, cos(t * 53) * shiver)
	return CFrame.new(p) * c.from.Rotation:Lerp(c.root.Rotation, Ease.smooth(Ease.at(t, 0, 0.3))) * CFrame.Angles(0, if c.style.still then 0 else TAU * Ease.inCubic(Ease.at(t, 0.5, 1)), 0)
end

-- ───── the shell ─────
type Kind = { many: number, few: number, size: Vector3, mat: string, long: number }
local KINDS: { [string]: Kind } = {
	rock = { many = 34, few = 14, size = Vector3.new(0.62, 0.5, 0.34), mat = "rock", long = 1.15 },
	plate = { many = 30, few = 14, size = Vector3.new(0.68, 0.52, 0.09), mat = "steel", long = 1.2 },
	scale = { many = 46, few = 18, size = Vector3.new(0.46, 0.56, 0.08), mat = "smooth", long = 1.3 },
	feather = { many = 40, few = 16, size = Vector3.new(0.24, 1.05, 0.05), mat = "smooth", long = 1.35 },
	swarm = { many = 84, few = 26, size = Vector3.new(0.13, 0.13, 0.2), mat = "smooth", long = 1.1 },
}

-- where piece i sits on the shell of radius 1, and which way is out
local function seat(i: number, n: number, long: number): (Vector3, Vector3)
	local y = 1 - 2 * (i - 0.5) / n
	local r = math.sqrt(math.max(0, 1 - y * y))
	local a = i * 2.39996
	return Vector3.new(cos(a) * r, y * long, sin(a) * r), Vector3.new(cos(a) * r, y, sin(a) * r).Unit
end

local function shell(d: D, t: number, c: Cast)
	local style = c.style
	local kind = KINDS[style.shell] or KINDS.rock
	local n = if d.low then kind.few else kind.many
	local heart, ground = Change.heart(c), c.root.Position
	local tall = c.tall
	local r = tall * 0.27
	-- it beats, draws itself together and goes
	local beat = Ease.at(t, T.shut, T.burst)
	local swell = 1 + 0.08 * sin(beat * TAU * 2) * beat + 0.09 * Ease.at(t, 0.85, T.burst - 0.07) - 0.2 * Ease.inCubic(Ease.at(t, T.burst - 0.07, T.burst))
	local out = t - T.burst
	local swarm, soft = style.shell == "swarm", style.shell == "feather"
	for i = 1, n do
		local s = c.seed * 3.1 + i * 1.7
		local r1, r2, r3 = Ease.rand(s), Ease.rand(s + 0.4), Ease.rand(s + 0.8)
		local place, away = seat(i, n, kind.long)
		-- the shell closes from the feet up, the face goes last
		local begins = 0.22 + 0.34 * (1 - i / n) + 0.05 * r1
		local x = Ease.at(t, begins, begins + 0.38)
		if x <= 0 then
			continue
		end
		local size = kind.size * r * (0.8 + 0.45 * r2) * (1 - 0.08 * Ease.at(t, 0.85, T.burst)) -- the seams open before it bursts
		local rest = CFrame.lookAt(heart + place * r * swell, heart + place * r * swell + away)
		local cf: CFrame
		local alpha = 1
		if out < 0 then
			local e = Ease.inQuad(x) * 0.55 + Ease.smooth(x) * 0.45
			-- from the broken ground, the light ones out of the air
			local turn = r1 * TAU
			local far = tall * (0.75 + 0.75 * r2)
			local start = ground + Vector3.new(cos(turn) * far, if swarm or soft then tall * (0.2 + 0.9 * r3) else 0.2, sin(turn) * far)
			local p = start:Lerp(rest.Position, e) + UP * tall * 0.2 * Ease.bump(e)
			local arm = p - heart
			arm = CFrame.Angles(0, (1 - e) * (1.6 + r3), 0) * arm
			local spin = (1 - e) * 7
			cf = CFrame.new(heart + arm) * rest.Rotation * CFrame.Angles(spin * r1, spin * r2, spin * r3)
			size *= 0.35 + 0.65 * math.min(1, x * 2.5)
			if swarm then -- flies never sit still
				local w = t * (5 + 4 * r1) + s
				cf = CFrame.new(heart + arm + Vector3.new(sin(w), sin(w * 1.3 + 1), cos(w * 0.9)) * r * 0.16) * CFrame.Angles(w, w * 0.7, 0)
			end
		else
			local life = if soft then 1.7 elseif swarm then 1 else 0.95 + 0.4 * r3
			if out >= life then
				continue
			end
			local speed = tall * (1.5 + 1.5 * r2)
			local go = if soft or swarm then (1 - math.exp(-3.4 * out)) / 3.4 * 1.5 else out
			local fall = if soft then UP * (1.6 * out * out) elseif swarm then UP * -2 * out else UP * (0.5 * 46 * out * out)
			local p = rest.Position + (away + UP * 0.35) * speed * go - fall
			if p.Y < ground.Y + 0.2 then -- it lies on the floor and sinks away
				p = Vector3.new(p.X, ground.Y + 0.2, p.Z)
			end
			local spin = out * (if soft then 3 else 9)
			cf = CFrame.new(p) * rest.Rotation * CFrame.Angles(spin * (r1 + 0.3), spin * r2, spin * r3)
			local gone = Ease.at(out, life * 0.6, life)
			if soft or swarm then
				alpha = 1 - gone
			else
				size *= 1 - gone * 0.95
			end
		end
		local lit = i % 7 == 0
		if swarm then
			d:ball(cf, size, if lit then style.glow else style.dark, alpha, if lit then "neon" else "smooth")
			if not d.low and i % 3 == 0 and out < 0.1 then -- a glint of wings
				d:box(cf * CFrame.new(0, size.Y * 0.6, 0) * CFrame.Angles(0, 0, sin(t * 90 + i)), Vector3.new(size.X * 2.6, 0.02, size.Z * 0.7), style.glow, 0.35 * alpha)
			end
			continue
		end
		local color = style.dark:Lerp(if i % 2 == 0 then WHITE else style.glow, if i % 2 == 0 then 0.13 else 0.16)
		d:box(cf, size, color, alpha, kind.mat)
		if style.shell == "rock" then
			if i % 2 == 0 then -- broken faces still glow
				d:box(cf * CFrame.new(size.X * 0.1, 0, size.Z * 0.34), Vector3.new(size.X * 0.16, size.Y * 1.02, size.Z * 0.36), style.glow, alpha)
			end
		elseif style.shell == "plate" then
			d:box(cf * CFrame.new(0, -size.Y * 0.47, -0.02), Vector3.new(size.X * 1.02, size.Y * 0.08, size.Z * 1.6), style.hot, alpha)
		elseif style.shell == "scale" then
			d:box(cf * CFrame.new(0, -size.Y * 0.36, -size.Z * 0.6) * CFrame.Angles(rad(14), 0, 0), Vector3.new(size.X * 0.5, size.Y * 0.3, size.Z), if i % 3 == 0 then style.glow else color, alpha)
		else -- the quill
			d:box(cf * CFrame.new(0, 0, -size.Z * 0.6), Vector3.new(size.X * 0.14, size.Y, size.Z), if lit then style.glow else style.dark:Lerp(WHITE, 0.16), alpha)
		end
	end
	-- what is inside: dark, then light through every seam
	if out < 0 then
		local full = Ease.smooth(Ease.at(t, 0.45, T.shut))
		if full > 0.02 then
			local w = r * 1.84 * full
			local heat = Ease.at(t, 0.62, T.burst)
			d:ball(heart, Vector3.new(w, w * kind.long, w), style.dark:Lerp(style.glow, Ease.smooth(math.min(1, heat * 1.8))):Lerp(style.hot, 0.85 * heat ^ 8), 1, "neon")
		end
	end
end

local FADE = { 0, 0.9, 0 }
local RAY = { 0.95, 0.5, 0 }

-- everything around the change. t from 0 to Times.cool
function Change.draw(d: D, t: number, c: Cast)
	local style, tone = c.style, c.tone
	local heart, ground, tall = Change.heart(c), c.root.Position, c.tall
	local floor = ground + UP * 0.14
	local out = t - T.burst
	local soft = if c.calm then 0.45 else 1

	-- the ground gives way under it
	local open = 0.85 * Ease.smooth(Ease.at(t, 0.15, T.burst)) + 0.65 * Ease.outQuint(Ease.at(out, 0, 0.3))
	local fade = 1 - Ease.at(t, T.cool - 1.2, T.cool)
	local heat = if out < 0 then 0.35 + 0.5 * Ease.at(t, 0.3, T.burst) else 1 - 0.75 * Ease.at(out, 0.2, 3)
	Blaze.veins(d, floor + UP * 0.05, tall * 1.2, open, { arms = 8, steps = 4, seed = c.seed % 40 + 2, wide = 0.026, heat = heat, alpha = fade, t = t, tone = tone })
	if out >= 0 then
		Blaze.crater(d, floor, out, tall * 0.34, T.cool - T.burst, c.seed % 17 + 1, tone)
	end

	if out < 0 then
		local at = Change.kid(math.min(t, T.shut), c).Position + UP * c.kid * 0.6
		-- the eyes flare: a thin cross of light and a ring that jumps out
		local x = Ease.at(t, 0, 0.34)
		if x < 1 then
			local toEye = d.eye.Rotation + at
			d:ring(toEye * CFrame.Angles(rad(90), 0, 0), c.kid * (0.3 + 2.4 * Ease.outCubic(x)), 0.12 * (1 - x) + 0.03, style.hot, (1 - x) * soft)
			local long = c.kid * 0.95 * Ease.bump(x)
			for k, way in { toEye.RightVector, toEye.UpVector * 0.45 } do
				local a, b = at - way * long, at + way * long
				d:lick(a, a:Lerp(b, 0.33), a:Lerp(b, 0.66), b, 0.16 / k, 0.16 / k, tone.heart, FADE, 0.95 * soft)
			end
		end
		-- light is pulled in from everywhere
		local n = if d.low then 6 else 16
		local pull = Ease.at(t, 0.1, 0.4) * (1 - Ease.at(t, T.burst - 0.1, T.burst))
		for i = 1, n do
			local s = c.seed + i * 2.3
			local own = (t * (1.5 + Ease.rand(s)) + Ease.rand(s + 1)) % 1
			local turn, high = Ease.rand(s + math.floor(t * 2)) * TAU, (Ease.rand(s + 2) - 0.25) * tall * 0.9
			local way = Vector3.new(cos(turn) * tall, high, sin(turn) * tall)
			local side = Vector3.new(-sin(turn), 0, cos(turn)) * tall * 0.3
			local a, b = heart + way * (1 - own) ^ 1.4, heart + way * math.max(0, 0.8 - own) ^ 1.4
			d:lick(a, a:Lerp(b, 0.33) + side * (1 - own) * 0.5, a:Lerp(b, 0.66) + side * (1 - own) * 0.3, b, 0.1, 0.3, tone.body, FADE, pull * Ease.bump(own) * 0.9)
		end
		-- small stones lose their weight
		local stones = if d.low then 5 else 14
		for i = 1, stones do
			local s = c.seed * 1.9 + i * 3.7
			local r1, r2 = Ease.rand(s), Ease.rand(s + 1)
			local rise = Ease.at(t, 0.15 + 0.35 * r1, T.burst)
			if rise > 0 then
				local turn, far = r2 * TAU, tall * (0.45 + 0.75 * Ease.rand(s + 2))
				local size = (0.022 + 0.042 * Ease.rand(s + 3)) * tall
				local at = CFrame.new(ground + Vector3.new(cos(turn) * far, 0.2 + rise * rise * tall * (0.2 + 0.4 * r1), sin(turn) * far)) * CFrame.Angles(t * 2 * r1, s, t * 1.5)
				d:box(at, Vector3.new(size, size * 0.8, size * 0.9), style.dark:Lerp(WHITE, 0.22), 1, "rock")
				if i % 3 == 0 then
					d:box(at * CFrame.new(0, -size * 0.3, 0), Vector3.new(size * 0.8, size * 0.26, size * 1.02), style.glow, 1)
				end
			end
		end
	end

	-- rings of light close in around the shell and are blown wide again
	for k = 1, 2 do
		local close = Ease.smooth(Ease.at(t, 0.2 + 0.1 * k, T.shut + 0.05))
		local wide = Ease.outQuint(Ease.at(out, 0, 0.7))
		local r = tall * (1.1 - 0.72 * close) + tall * 1.1 * wide
		local a = Ease.at(t, 0.15, 0.4) * (1 - Ease.at(out, 0.1, 0.6))
		local lean = CFrame.new(heart) * CFrame.Angles(rad(if k == 1 then 24 else -31), t * (if k == 1 then 5 else -6.5), rad(if k == 1 then 16 else -22))
		d:ring(lean, r, tall * 0.014, style.glow, a, 250)
		d:ring(lean * CFrame.Angles(0, 2, 0), r * 1.04, tall * 0.006, style.hot, a, 160)
	end

	shell(d, t, c)

	-- light through the seams, then the burst
	local seams = Ease.at(t, 0.85, T.burst)
	if out < 0 and seams > 0 then
		local n = if d.low then 5 else 11
		for i = 1, n do
			local _, away = seat(i, n, 1)
			local s = c.seed + i
			local long = tall * (0.35 + 0.75 * seams) * (0.7 + 0.6 * Ease.rand(s))
			local a, b = heart + away * tall * 0.2, heart + away * long
			d:lick(a, a:Lerp(b, 0.33), a:Lerp(b, 0.66), b, tall * 0.02, tall * 0.1 * seams, tone.heart, RAY, seams * 0.8 * soft)
		end
	end
	d:light(heart, style.glow, tall * 4, if out < 0 then 0.5 + 1.6 * Ease.at(t, 0.3, T.burst) else 4 * soft * (1 - Ease.at(out, 0, 0.9)))
	if not d.low then -- from below, on the side of whoever looks: the cracks light the shell
		local toEye = Vector3.new(d.eye.Position.X - ground.X, 0, d.eye.Position.Z - ground.Z)
		local near = ground + (if toEye.Magnitude > 1 then toEye.Unit * tall * 0.5 else Vector3.zero) + UP * tall * 0.08
		d:light(near, style.hot, tall * 2.4, (if out < 0 then 2.2 * Ease.at(t, 0.2, 0.9) else 2.2 * (1 - Ease.at(out, 0.4, 2.6))) * soft)
	end
	if out >= 0 then
		Blaze.blast(d, heart, out, tall * 0.8, tone)
		local x = Ease.at(out, 0, 0.62)
		if x < 1 then
			local r = tall * 2.1 * Ease.outQuint(x)
			d:ring(floor + UP * 0.25, r, tall * 0.16 * (1 - x), style.hot, 1 - x)
			d:ring(floor + UP * 0.2, r * 0.86, tall * 0.05, style.glow, 0.8 * (1 - x))
			d:wall(floor, r * 0.94, tall * 0.2 * (1 - x) ^ 2, style.glow, 0.3 * (1 - x), 360, 0.2, "neon")
			-- a pillar of its power goes up through the sky
			local w = tall * 0.34 * (1 - x) ^ 1.5
			local high = tall * 4.5 * Ease.outCubic(math.min(1, out / 0.14))
			d:post(floor + UP * high * 0.5, w * 0.5, high, style.hot:Lerp(WHITE, 0.6), 0.95 * soft)
			d:post(floor + UP * high * 0.5, w, high, style.glow, 0.45 * soft)
		end
		-- licks of it run up around the one who stands there now
		local n = if d.low then 4 else 9
		local wane = 1 - Ease.at(out, 0.5, 1.3)
		if wane > 0 then
			for i = 1, n do
				local s = c.seed + i * 5.1
				local own = (out * (1.4 + 0.6 * Ease.rand(s)) + Ease.rand(s + 1)) % 1
				local turn = i / n * TAU + own * 2
				local side = Vector3.new(cos(turn), 0, sin(turn))
				Blaze.tongue(d, floor + side * tall * (0.24 + 0.1 * Ease.rand(s + 2)), UP - side * 0.15, tall * 0.42 * wane, own, t, s, tone, i % 2 == 0)
			end
		end
	end
end

-- ───── the way back ─────
-- foot: where the Adult stood. t from 0 to Times.back. The Kid is out from Times.pop on
function Change.undo(d: D, t: number, c: Cast)
	local style, tone = c.style, c.tone
	local ground, tall = c.root.Position, c.tall
	local heart = Change.heart(c)
	local x = Ease.at(t, 0, T.pop)
	if x < 1 then
		-- dark ribbons wind it up from the feet to the horns
		local n = if d.low then 4 else 9
		local tight = 1 - Ease.inCubic(x)
		for i = 1, n do
			local s = c.seed + i * 1.9
			local turn = i / n * TAU + t * 9
			local function at(k: number): Vector3
				local r = tall * (0.1 + 0.34 * tight) * (1 - 0.35 * k)
				local a = turn + k * 3
				local y = tall * (0.05 + 0.9 * k)
				return Vector3.new(cos(a) * r, y + (tall * 0.42 - y) * (1 - tight), sin(a) * r) + ground
			end
			local on = Ease.at(t, 0.04 * Ease.rand(s), 0.24)
			d:lick(at(0), at(0.33 * on), at(0.66 * on), at(on), tall * 0.05, tall * 0.13 * on, if i % 2 == 0 then tone.edge else tone.body, FADE, on, if i % 2 == 0 then "dark" else "soft")
		end
		local ball = Ease.at(t, 0.3, T.fold)
		if ball > 0 then
			local w = tall * 0.44 * Ease.smooth(ball) * (1 - 0.7 * Ease.inCubic(Ease.at(t, T.fold, T.pop)))
			d:ball(heart, w, BLACK, 1)
			d:ball(heart, w * 1.1, style.glow, 0.45, "field")
		end
		d:light(heart, style.glow, tall * 2, 1.4 * x)
	else
		local p = Ease.at(t, T.pop, T.back)
		d:ring(CFrame.new(heart) * d.eye.Rotation * CFrame.Angles(rad(90), 0, 0), tall * 0.4 * Ease.outCubic(p), tall * 0.03 * (1 - p), style.hot, 1 - p)
		d:sparks(heart, t - T.pop, { n = 14, seed = c.seed, color = style.hot, color2 = style.glow, speed = tall * 0.9, gravity = 6, drag = 3, size = 0.26, life = 0.45 })
	end
end

-- ───── the camera, only for the one it belongs to ─────
export type View = { eye: Vector3, look: Vector3, fov: number, roll: number, dim: number, tint: Color3, tintPower: number, flash: number, name: number, nameAlpha: number }

function Change.view(t: number, c: Cast): View
	local tall, heart, ground = c.tall, Change.heart(c), c.root.Position
	local eye: Vector3, look: Vector3, fov: number, roll: number
	local function front(turn: number): Vector3
		return (c.root.Rotation * CFrame.Angles(0, rad(turn), 0)).LookVector
	end
	if t < 0.56 then -- its face, close, until it curls up
		local x = Ease.at(t, 0, 0.56)
		local face = Change.kid(t, c).Position + UP * c.kid * (0.66 - 0.22 * Ease.smooth(Ease.at(t, 0.28, 0.56)))
		eye = face + front(if c.turn < 0 then -38 else 38) * c.kid * (1.75 - 0.5 * Ease.smooth(x)) - UP * c.kid * 0.16
		look, fov, roll = face, 46 - 8 * x, -3 + 5 * x
	elseif t < T.burst then -- the shell from the ground
		local x = Ease.at(t, 0.56, T.burst)
		eye = ground + front(c.turn) * tall * (1.72 - 0.24 * Ease.smooth(x)) * c.reach + UP * tall * 0.2
		look, fov, roll = heart, 58 - 8 * Ease.inQuad(x), 3 * sin(t * 40) * x * x * 0.5
	else -- thrown back by the blast, then slowly round the giant
		local x = Ease.at(t, T.burst, T.stand)
		local thrown = Ease.outQuint(Ease.at(t, T.burst, T.burst + 0.4))
		eye = ground + front(c.turn + (if c.turn < 0 then -16 else 16) * x) * tall * (1.48 + 0.16 * thrown - 0.22 * Ease.smooth(x)) * c.reach + UP * tall * (0.2 - 0.09 * thrown)
		look = heart:Lerp(ground + UP * tall * 0.6, thrown)
		local quake = (1 - Ease.at(t, T.burst, T.burst + 0.5)) ^ 2
		fov = 50 + 18 * thrown - 5 * x
		roll = 4 * quake * sin(t * 47)
		look += Vector3.new(sin(t * 71), cos(t * 83), 0) * quake * tall * 0.03
	end
	local after = t - T.burst
	return {
		eye = eye, look = look, fov = fov, roll = roll,
		dim = if after < 0 then 0.12 + 0.2 * Ease.at(t, 0.1, T.shut) else 0.25 * (1 - Ease.at(after, 0.2, 1.2)),
		tint = c.style.glow:Lerp(WHITE, 0.6), tintPower = 0.25 * Ease.at(t, 0, 0.4),
		flash = if after < 0 then 0 else 0.8 * (1 - Ease.outQuad(Ease.at(after, 0, 0.24))),
		name = Ease.smooth(Ease.at(t, T.burst + 0.2, T.burst + 0.6)), nameAlpha = Ease.at(t, T.burst + 0.15, T.burst + 0.25),
	}
end

return Change
