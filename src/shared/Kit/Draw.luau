--!strict
-- What effects draw with. Every frame an effect says what should be on screen at time t, and nothing else
-- has to be created, moved or cleaned up. The same calls work in the game and in the preview tool.
--
-- at: a Vector3 or a CFrame. color: Color3. alpha: 1 solid, 0 gone. mat: neon (default) smooth glass field metal.
-- d.low is true on weak phones: draw less. Helpers such as sparks already do.

local Ease = require(script.Parent.Ease)

export type Place = any -- Vector3 | CFrame

-- The seven things a backend must be able to show.
export type Backend = {
	shape: (self: any, kind: string, cf: CFrame, size: Vector3, color: Color3, alpha: number, mat: string) -> (), -- ball box
	post: (self: any, cf: CFrame, width: number, height: number, color: Color3, alpha: number, mat: string) -> (), -- upright cylinder
	cone: (self: any, cf: CFrame, radius: number, height: number, color: Color3, alpha: number) -> (), -- base at cf, point up
	ring: (self: any, cf: CFrame, radius: number, inner: number, color: Color3, alpha: number, arc: number) -> (), -- flat, inner = share of radius
	light: (self: any, at: Vector3, color: Color3, range: number, power: number) -> (),
	sheet: (self: any, cf: CFrame, width: number, height: number, colors: { Color3 }, alpha: number, from: number, to: number) -> (), -- painted paper
	ribbon: ((self: any, a: Vector3, bend1: Vector3, bend2: Vector3, b: Vector3, w0: number, w1: number, colors: { Color3 }, fade: { number }, alpha: number, look: string) -> ())?,
	emit: ((self: any, kind: string, at: CFrame, size: Vector3, scale: number, amount: number, colors: { Color3 }?) -> ())?,
	low: boolean,
}

local Draw = {}
Draw.__index = Draw

export type Draw = typeof(setmetatable({} :: { to: Backend, low: boolean, eye: CFrame }, Draw)) -- eye = the camera

function Draw.new(backend: Backend): Draw
	return setmetatable({ to = backend, low = backend.low, eye = CFrame.new(0, 12, 20) }, Draw)
end

local UP = Vector3.new(0, 1, 0)
local function frame(at: Place): CFrame
	return if typeof(at) == "Vector3" then CFrame.new(at) else at
end
local function vec(size: any): Vector3
	return if type(size) == "number" then Vector3.new(size, size, size) else size
end

-- a CFrame at `from` whose up (+y) points along `dir`
function Draw.along(from: Vector3, dir: Vector3): CFrame
	local up = if dir.Magnitude < 1e-4 then UP else dir.Unit
	local side = if math.abs(up.Y) > 0.98 then Vector3.new(1, 0, 0) else UP
	local x = up:Cross(side).Unit
	return CFrame.fromMatrix(from, x, up, x:Cross(up))
end
local along = Draw.along

function Draw.ball(self: Draw, at: Place, size: any, color: Color3, alpha: number?, mat: string?)
	local a = alpha or 1
	if a > 0.01 then
		self.to:shape("ball", frame(at), vec(size), color, math.min(a, 1), mat or "neon")
	end
end
function Draw.box(self: Draw, at: Place, size: any, color: Color3, alpha: number?, mat: string?)
	local a = alpha or 1
	if a > 0.01 then
		self.to:shape("box", frame(at), vec(size), color, math.min(a, 1), mat or "neon")
	end
end
-- upright post: width, height, centre at `at`
function Draw.post(self: Draw, at: Place, width: number, height: number, color: Color3, alpha: number?, mat: string?)
	local a = alpha or 1
	if a > 0.01 and height > 0.01 then
		self.to:post(frame(at), width, height, color, math.min(a, 1), mat or "neon")
	end
end
-- base at `at`, point upward (along the +y of a CFrame)
function Draw.cone(self: Draw, at: Place, radius: number, height: number, color: Color3, alpha: number?)
	local a = alpha or 1
	if a > 0.01 and radius > 0.01 then
		self.to:cone(frame(at), radius, height, color, math.min(a, 1))
	end
end
-- flat ring. width in studs, arc in degrees centred on the front (-z)
function Draw.ring(self: Draw, at: Place, radius: number, width: number, color: Color3, alpha: number?, arc: number?)
	local a = alpha or 1
	if a > 0.01 and radius > 0.02 then
		self.to:ring(frame(at), radius, math.clamp(1 - width / radius, 0, 0.995), color, math.min(a, 1), arc or 360)
	end
end
function Draw.disc(self: Draw, at: Place, radius: number, color: Color3, alpha: number?, arc: number?)
	local a = alpha or 1
	if a > 0.01 and radius > 0.02 then
		self.to:ring(frame(at), radius, 0, color, math.min(a, 1), arc or 360)
	end
end
function Draw.light(self: Draw, at: Place, color: Color3, range: number, power: number)
	if not self.low and power > 0.02 then
		self.to:light(frame(at).Position, color, range, power)
	end
end

-- A sheet of painted paper. Its colours run from the bottom (first) to the top (last) and no light changes them.
-- The painted side is the front (-z). from, to: which part of its height is there, 0 bottom and 1 top, for paper that rolls up.
-- Keep one table of colours and hand over the same one every frame.
function Draw.sheet(self: Draw, at: Place, width: number, height: number, colors: { Color3 }, alpha: number?, from: number?, to: number?)
	local a, low, high = alpha or 1, math.max(0, from or 0), math.min(1, to or 1)
	if a > 0.01 and high - low > 0.002 and width > 0.01 then
		self.to:sheet(frame(at), width, height, colors, math.min(a, 1), low, high)
	end
end

-- straight bar from a to b
function Draw.beam(self: Draw, a: Vector3, b: Vector3, width: number, color: Color3, alpha: number?, mat: string?)
	local gap = b - a
	local len = gap.Magnitude
	if len > 0.02 and width > 0.005 then
		self:box(along((a + b) / 2, gap), Vector3.new(width, len, width), color, alpha, mat)
	end
end

-- bar through many points, thinner and fainter toward the first point: trails, whips, ribbons
function Draw.path(self: Draw, points: { Vector3 }, w0: number, w1: number, color: Color3, a0: number, a1: number, mat: string?)
	local n = #points
	for i = 1, n - 1 do
		local f = i / math.max(1, n - 1)
		self:beam(points[i], points[i + 1], w0 + (w1 - w0) * f, color, a0 + (a1 - a0) * f, mat)
	end
end

-- One soft curved streak from a to b, always turned to the camera: flames, trails, slashes, light. bend1 and bend2 pull the
-- curve like the handles in a drawing program. colors and fade (1 solid, 0 gone) run from a to b: keep one table of each and
-- hand over the same ones every frame. look: soft (glowing, default), hard (glowing, sharp edge), dark (soft, covers), ink (sharp, covers)
function Draw.lick(self: Draw, a: Vector3, bend1: Vector3, bend2: Vector3, b: Vector3, w0: number, w1: number, colors: { Color3 }, fade: { number }, alpha: number?, look: string?)
	local whole = math.min(alpha or 1, 1)
	if whole < 0.02 or w0 + w1 < 0.02 or (b - a).Magnitude < 0.03 then
		return
	end
	local to = self.to
	if to.ribbon then
		(to :: any):ribbon(a, bend1, bend2, b, w0, w1, colors, fade, whole, look or "soft")
		return
	end
	-- a screen or an old preview shows a few bars instead
	local last = a
	for i = 1, 4 do
		local x = i / 4
		local y = 1 - x
		local p = a * (y * y * y) + bend1 * (3 * y * y * x) + bend2 * (3 * y * x * x) + b * (x * x * x)
		local k = (x - 0.125) * (#colors - 1)
		local n = math.min(math.floor(k), #colors - 2)
		local color = if #colors > 1 then colors[n + 1]:Lerp(colors[n + 2], k - n) else colors[1]
		self:beam(last, p, (w0 + (w1 - w0) * (x - 0.125)) * 0.45, color, whole)
		last = p
	end
end

-- Pours out fire, smoke, embers, dust and so on: the names are in Kit/Emits. Call it every frame while it should flow; what is
-- already in the air lives on when you stop. size: the box it comes out of, up is the box's up. amount 0 to 1. For one burst
-- hold it open for a tenth of a second. colors replaces the usual ones: keep one table and hand over the same one.
function Draw.emit(self: Draw, kind: string, at: Place, size: any, scale: number?, amount: number?, colors: { Color3 }?)
	local much = amount or 1
	local to = self.to
	if much > 0.02 and to.emit then
		(to :: any):emit(kind, frame(at), vec(size), scale or 1, math.min(much, 4), colors)
	end
end

-- jagged line, for lightning and cracks. Change seed to make it jump
function Draw.zap(self: Draw, a: Vector3, b: Vector3, width: number, color: Color3, alpha: number, seed: number, wild: number?)
	local n = if self.low then 4 else 7
	local gap = b - a
	local cf = along(a, gap)
	local len = gap.Magnitude
	local amp = (wild or 0.12) * len
	local last = a
	for i = 1, n do
		local f = i / n
		local k = if i == n then 0 else amp
		local p = (cf * CFrame.new((Ease.rand(seed + i * 3.1) - 0.5) * k, f * len, (Ease.rand(seed + i * 7.7) - 0.5) * k)).Position
		self:beam(last, p, width * (1 - f * 0.4), color, alpha)
		last = p
	end
end

-- standing wall in a circle, for shockwaves. arc in degrees centred on the front
function Draw.wall(self: Draw, at: Place, radius: number, height: number, color: Color3, alpha: number, arc: number?, thick: number?, mat: string?)
	local cf = frame(at)
	local whole = arc or 360
	local n = math.max(4, math.floor((if self.low then 14 else 26) * whole / 360))
	local step = math.rad(whole) / n
	local len = 2 * radius * math.tan(step / 2) * 1.04
	for i = 1, n do
		local a = -math.rad(whole) / 2 + (i - 0.5) * step
		local at2 = cf * CFrame.Angles(0, -a, 0) * CFrame.new(0, height / 2, -radius)
		self:box(at2, Vector3.new(len, height, thick or 0.3), color, alpha, mat)
	end
end

export type Sparks = {
	n: number, -- how many (halved on weak phones)
	seed: number?,
	color: Color3,
	color2: Color3?,
	speed: number, -- studs a second at the start
	spread: number?, -- 0 straight along up, 1 every direction
	up: Vector3?, -- main direction, default straight up
	gravity: number?, -- studs per second squared, default 40
	drag: number?, -- 0 none, 3 stops quickly
	size: number?,
	long: number?, -- stretch along movement, 1 = round
	life: number?, -- seconds, default 0.6
	from: number?, -- start this far from the centre
	alpha: number?,
	mat: string?,
	kind: string?, -- ball (default) or box
}

-- A burst of bits. t = seconds since it went off. Same seed, same burst.
function Draw.sparks(self: Draw, at: Place, t: number, o: Sparks)
	local life = o.life or 0.6
	if t < 0 or t > life * 1.35 then
		return
	end
	local origin = frame(at).Position
	local n = if self.low then math.ceil(o.n * 0.45) else o.n
	local cf = along(Vector3.new(), o.up or UP)
	local spread, seed = o.spread or 1, o.seed or 1
	local gravity, drag = o.gravity or 40, o.drag or 0
	local size = o.size or 0.3
	for i = 1, n do
		local s = seed * 17.3 + i * 1.618
		local r1, r2, r3 = Ease.rand(s), Ease.rand(s + 0.37), Ease.rand(s + 0.71)
		local own = life * (0.65 + 0.7 * r3)
		local x = t / own
		if x < 1 then
			local tilt = math.acos(1 - 2 * r2 * spread)
			local spin = r1 * 2 * math.pi
			local dir = cf:VectorToWorldSpace(Vector3.new(math.sin(tilt) * math.cos(spin), math.cos(tilt), math.sin(tilt) * math.sin(spin)))
			local v = o.speed * (0.55 + 0.75 * r3)
			local go = if drag > 0 then (1 - math.exp(-drag * t)) / drag else t
			local p = origin + dir * ((o.from or 0) + v * go) - UP * (0.5 * gravity * t * t)
			local w = size * (0.6 + 0.8 * r1) * (1 - x * x)
			local color = if o.color2 then o.color:Lerp(o.color2, r2) else o.color
			local long = o.long or 1
			local alpha = (o.alpha or 1) * (1 - x ^ 3)
			if long > 1 then
				local vel = dir * (v * math.exp(-drag * t)) - UP * (gravity * t)
				local turn = along(p, vel)
				if o.kind == "box" then
					self:box(turn, Vector3.new(w, w * long, w), color, alpha, o.mat)
				else
					self:ball(turn, Vector3.new(w, w * long, w), color, alpha, o.mat)
				end
			else
				local turn = CFrame.new(p) * CFrame.Angles(t * 7 * r1 + s, t * 9 * r2, 0)
				if o.kind == "box" then
					self:box(turn, w, color, alpha, o.mat)
				else
					self:ball(turn, w, color, alpha, o.mat)
				end
			end
		end
	end
end

-- Small lights drifting up around a place, forever. Every creature's aura can use it.
function Draw.motes(self: Draw, at: Place, t: number, o: { n: number, radius: number, height: number, color: Color3, size: number?, period: number?, seed: number?, alpha: number?, spin: number?, mat: string? })
	local cf = frame(at)
	local n = if self.low then math.ceil(o.n * 0.4) else o.n
	local period = o.period or 2.4
	for i = 1, n do
		local s = (o.seed or 1) * 9.1 + i * 2.39
		local x = (t / period + Ease.rand(s)) % 1
		local a = Ease.rand(s + 0.3) * 2 * math.pi + t * (o.spin or 0.4)
		local r = o.radius * (0.55 + 0.5 * Ease.rand(s + 0.6))
		local w = (o.size or 0.16) * (0.6 + 0.8 * Ease.rand(s + 0.9)) * Ease.bump(x)
		self:ball((cf * CFrame.new(math.cos(a) * r, x * o.height, math.sin(a) * r)).Position, w, o.color, (o.alpha or 1) * Ease.bump(x), o.mat)
	end
end

-- Magic circle: rings, ticks and turning squares. open 0 to 1 draws it in. sides 0 leaves out the star.
function Draw.glyph(self: Draw, at: Place, radius: number, color: Color3, alpha: number, t: number, open: number?, sides: number?)
	local cf = frame(at)
	local o = open or 1
	if o <= 0 then
		return
	end
	local arc = 360 * math.min(1, o)
	local w = math.max(0.06, radius * 0.028)
	self:ring(cf * CFrame.Angles(0, t * 0.6, 0), radius, w * 1.4, color, alpha, arc)
	self:ring(cf * CFrame.new(0, 0.02, 0) * CFrame.Angles(0, -t * 0.4, 0), radius * 0.84, w * 0.8, color, alpha * 0.9, arc)
	self:ring(cf * CFrame.new(0, 0.02, 0) * CFrame.Angles(0, t, 0), radius * 0.42, w, color, alpha * 0.9, arc)
	local ticks = if self.low then 8 else 16
	for i = 1, ticks do
		if i / ticks <= o then
			local a = i / ticks * 2 * math.pi - t * 0.4
			self:box(cf * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.02, -radius * 0.92), Vector3.new(w, 0.03, radius * (if i % 4 == 0 then 0.13 else 0.07)), color, alpha)
		end
	end
	local n = sides or 4
	if n > 0 and o > 0.5 then
		local k = (o - 0.5) * 2
		for turn = 0, 1 do
			for i = 1, n do
				local a0 = (i + turn * 0.5) / n * 2 * math.pi + t * 0.5
				local a1 = (i + 1 + turn * 0.5) / n * 2 * math.pi + t * 0.5
				local r = radius * 0.82 * k
				local p0 = (cf * CFrame.new(math.cos(a0) * r, 0.03, math.sin(a0) * r)).Position
				local p1 = (cf * CFrame.new(math.cos(a1) * r, 0.03, math.sin(a1) * r)).Position
				self:beam(p0, p1, w * 0.7, color, alpha * 0.85)
			end
		end
	end
end

return Draw
