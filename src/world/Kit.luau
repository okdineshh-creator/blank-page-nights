--!strict
-- The builder every area file draws with. It only makes a list of shapes: src/world/init.luau turns the list
-- into parts, tools/world/look.luau turns the same list into pictures.
--
-- Local coordinates: the area's origin, y = 0 is the fight ground, -z is forward from the arrival point.
-- Colours are palette names: w:palette({ wall = "F3E3C3 wall", gold = "E2B04A trim metal", lamp = "FFC861 light neon" })
--   = hex, colour slot, material (smooth when left out).
-- Options (last argument, all optional): r = { x, y, z } turn in degrees, a = 1 solid to 0 gone, m = material,
--   solid = true (players bump into it), shade = false (casts no shadow), tint = -0.1 to 0.1 (darker, lighter)

export type Opts = { r: { number }?, a: number?, m: string?, solid: boolean?, shade: boolean?, tint: number? }

export type Shape = {
	kind: string, -- box ball cyl wedge corner
	size: Vector3, -- cyl: width, height, width
	cf: CFrame,
	color: Color3,
	slot: string,
	mat: string,
	a: number,
	fine: boolean, -- small decoration, dropped on weak phones
	far: boolean, -- part of the skyline, only shown to players in this area
	solid: boolean,
	shade: boolean,
	thing: number, -- which object it belongs to
	mover: number, -- which moving group it belongs to, 0 = none
}
export type Light = { at: Vector3, color: Color3, range: number, power: number, lamp: boolean, fine: boolean, far: boolean, thing: number, mover: number }
export type Spark = { cf: CFrame, size: Vector3, rate: number, thing: number, kind: string } -- kind: motes smoke mist
export type Net = { cf: CFrame, size: number, kind: string, color: Color3, a: number, thing: number, mover: number, fine: boolean } -- kind: water leaves
-- lines = smaller words under the text, in the colour under
export type Sign = { cf: CFrame, w: number, h: number, text: string, color: Color3, font: string, thing: number, mover: number, lines: { string }?, under: Color3? }
export type Mark = { name: string, cf: CFrame, size: Vector3, seal: number }
export type Mover = { kind: string, name: string?, seal: number, cf: CFrame, amount: number, period: number, phase: number, extra: number, path: { Vector3 }? }
export type Thing = { at: Vector3, hub: boolean, last: boolean, first: boolean }

local Kit = {}
Kit.__index = Kit

export type Kit = typeof(setmetatable(
	{} :: {
		shapes: { Shape }, lights: { Light }, sparks: { Spark }, nets: { Net }, signs: { Sign }, marks: { Mark }, movers: { Mover }, things: { Thing },
		colors: { [string]: { color: Color3, slot: string, mat: string } },
		cf: CFrame, isFine: boolean, isFar: boolean, thing: number, mover: number, seed: number, hub: boolean, sealNow: number, letters: number,
	},
	Kit
))

local rad = math.rad

function Kit.new(seed: number?): Kit
	return setmetatable({
		shapes = {}, lights = {}, sparks = {}, nets = {}, signs = {}, marks = {}, movers = {},
		things = { { at = Vector3.zero, hub = false, last = false, first = true } },
		colors = {}, cf = CFrame.new(), isFine = false, isFar = false, thing = 1, mover = 0, seed = seed or 1, hub = false, sealNow = 1, letters = 0,
	}, Kit) :: any
end

-- ───────────── small sums ─────────────
-- the same numbers every time, so an area looks the same on every build
function Kit.rand(self: Kit, a: number?, b: number?): number
	self.seed = (self.seed * 16807 + 11) % 2147483647
	local x = self.seed / 2147483647
	local lo, hi = a or 0, b or (if a then a else 1)
	if a and not b then
		lo, hi = 0, a
	end
	return lo + (hi - lo) * x
end
function Kit.pick(self: Kit, list: { any }): any
	return list[math.min(#list, math.floor(self:rand() * #list) + 1)]
end

local function turn(r: { number }?): CFrame
	if not r then
		return CFrame.new()
	end
	return CFrame.Angles(0, rad(r[2]), 0) * CFrame.Angles(rad(r[1]), 0, 0) * CFrame.Angles(0, 0, rad(r[3] or 0))
end

-- the turn that makes something at x, z look at tx, tz
function Kit.facing(x: number, z: number, tx: number, tz: number): number
	return math.deg(math.atan2(x - tx, z - tz))
end

-- ───────────── where and what ─────────────
function Kit.palette(self: Kit, list: any)
	for name, text in list do
		local hex, slot, mat = string.match(text, "^(%x+)%s+(%w+)%s*(%w*)$")
		assert(hex, `palette: cannot read "{text}" for {name}`)
		self.colors[name] = { color = Color3.fromHex(hex :: string), slot = slot :: string, mat = if mat == "" or not mat then "smooth" else mat }
	end
end

-- everything inside fn is measured from this place. ry turns it, s is only for reading
function Kit.put(self: Kit, x: number, y: number, z: number, ry: number?, fn: () -> (), rx: number?, rz: number?)
	local keep = self.cf
	self.cf = keep * CFrame.new(x, y, z) * turn({ rx or 0, ry or 0, rz or 0 })
	fn()
	self.cf = keep
end

-- one object: a house, a tree, a lamp. Its parts regain colour together
function Kit.object(self: Kit, x: number, y: number, z: number, ry: number?, fn: () -> (), rx: number?, rz: number?)
	local keepThing, keep = self.thing, self.cf
	self.cf = keep * CFrame.new(x, y, z) * turn({ rx or 0, ry or 0, rz or 0 })
	table.insert(self.things, { at = self.cf.Position, hub = self.hub, last = false, first = false })
	self.thing = #self.things
	fn()
	self.cf, self.thing = keep, keepThing
end
-- the object being built gets its colour back at the very end, or with the first wave
function Kit.colourLast(self: Kit)
	self.things[self.thing].last = true
end
function Kit.colourFirst(self: Kit)
	self.things[self.thing].first = true
end

-- the hub never loses its colour
function Kit.alwaysColour(self: Kit, fn: () -> ())
	local keep, keepThing = self.hub, self.thing
	self.hub = true
	table.insert(self.things, { at = self.cf.Position, hub = true, last = false, first = false })
	self.thing = #self.things
	fn()
	self.hub, self.thing = keep, keepThing
end

-- small decoration that weak phones leave out
function Kit.fine(self: Kit, fn: () -> ())
	local keep = self.isFine
	self.isFine = true
	fn()
	self.isFine = keep
end
-- the same, but only where small is true: a thing far too little to miss, or every second one of a row
function Kit.fineIf(self: Kit, small: boolean, fn: () -> ())
	if small then
		self:fine(fn)
	else
		fn()
	end
end

-- the skyline: never touched, no shadows, and only there while the player is in this area
function Kit.far(self: Kit, fn: () -> ())
	local keep = self.isFar
	self.isFar = true
	fn()
	self.isFar = keep
end

-- A group that moves on every phone, around the current place. kind (src/shared/Looks/Areas/Motion.luau does the moving):
--   swing  rocks like a bell (amount degrees)      spin   turns (period seconds a turn)
--   toll   a great bell that rings, then rests (period seconds between peals, extra = seconds for one swing)
--   bob    floats up and down (amount studs)       drift  rides a circle (amount = radius, extra = height wobble)
--   sway   a hanging lantern or sign, swings harder when somebody runs past (amount degrees)
--   leaf   a tree crown that leans with the wind   bend   grass: wind, and it leans away from the player
--   cloth  strip number amount of a hanging banner, extra high      flag  the same, flying toward +x, extra long
--   kite   rides in the wind (amount = 0 the kite, 1 and up the pieces of its tail, extra = how wide it rides)
--   blink  lightning: there for a moment, then gone until the next period
--   pour   lava and water: runs down its own -y by amount, then starts again at the top (period = how long)
--   beat   a heart: pushes out along its own -z by amount, twice, then rests
--   strike a trip hammer: turns up around z by amount degrees and comes down hard at the start of each period
--   travel crosses the whole sky (amount = how far, period = how long)
--   page   turns over like a page around z (amount degrees)         door  opens when somebody is within extra studs
--   press  a plank 20 wide that sinks by amount underfoot, extra = half its depth, period = the pitch of its note
--   hop    jumps amount high when somebody runs within extra studs
--   fly    circles and flaps (extra = 1 left wing, 2 right wing)
--   flee   sits until a player comes near, then flies three rounds (amount = how high, period = how long, extra as fly)
--   wake   stands still, and lights up when somebody is within extra studs (amount = how much of it shows while it sleeps)
-- Inside a named group the new group keeps that name, so a turning ring is still a part of its seal.
function Kit.moving(self: Kit, kind: string, amount: number, period: number, fn: () -> (), extra: number?, phase: number?)
	local keep = self.mover
	local up = self.movers[keep]
	table.insert(self.movers, { kind = kind, name = up and up.name, seal = self.sealNow, cf = self.cf, amount = amount, period = period, phase = phase or self:rand(), extra = extra or 0 })
	self.mover = #self.movers
	fn()
	self.mover = keep
end

-- a number from 0 to 1 that depends on the place, so neighbours never move as one
function Kit.tempo(self: Kit): number
	local p = self.cf.Position
	return (p.X * 0.137 + p.Y * 0.051 + p.Z * 0.211) % 1
end

-- a boat, duck or cart that goes round a closed path of corners { x, y, z }, front first. speed in studs a second,
-- rock = how much it bobs
function Kit.path(self: Kit, points: { { number } }, speed: number, fn: () -> (), rock: number?, phase: number?)
	local path: { Vector3 } = {}
	for i, p in points do
		path[i] = self.cf * Vector3.new(p[1], p[2], p[3])
	end
	local i = #self.movers + 1
	self:moving("path", speed, 2.6, fn, rock or 0, phase or self:tempo())
	self.movers[i].path = path
end

-- the string of a kite, from the ground at a to the kite at b. reach, period and phase are those of the kite
function Kit.tether(self: Kit, a: { number }, b: { number }, wide: number, color: string, reach: number, period: number, phase: number)
	local from, to = self.cf * Vector3.new(a[1], a[2], a[3]), self.cf * Vector3.new(b[1], b[2], b[3])
	local long = (to - from).Magnitude
	local keep = self.cf
	self.cf = CFrame.lookAt(from, to)
	local i = #self.movers + 1
	self:moving("tether", 0, period, function()
		self:box(wide, wide, long, 0, 0, -long / 2, color, { shade = false })
	end, reach, phase)
	self.movers[i].path = { to }
	self.cf = keep
end

-- a group the game looks up by name, such as the barrier's cracks or a gate's lock
function Kit.named(self: Kit, name: string, fn: () -> ())
	local keep = self.mover
	table.insert(self.movers, { kind = "named", name = name, seal = self.sealNow, cf = self.cf, amount = 0, period = 1, phase = 0, extra = 0 })
	self.mover = #self.movers
	fn()
	self.mover = keep
end

-- everything drawn inside fn belongs to seal number n: 1 the great one at the gate, 2 to 4 between the fight circles,
-- 5 the way on
function Kit.seal(self: Kit, n: number, fn: () -> ())
	self.sealNow = n
	fn()
	self.sealNow = 1
end

-- A piece shorter than SMALL that stands still and does not glow is decoration: weak phones leave it out.
local SMALL = 2.6
-- No shadow for short pieces, for thin ones that are not long, and for what lies on the ground (its top under LOW)
local SHORT, THIN, LOW = 3.5, 0.7, 0.75
local function shadow(size: Vector3, cf: CFrame): boolean
	local long = math.max(size.X, size.Y, size.Z)
	local top = cf.Y + (math.abs(cf.RightVector.Y) * size.X + math.abs(cf.UpVector.Y) * size.Y + math.abs(cf.LookVector.Y) * size.Z) / 2
	return top > LOW and long > SHORT and (long > 5 or math.min(size.X, size.Y, size.Z) > THIN)
end

-- Walls are laid in big blocks. What is round, leans or is narrower than WALL is cut from one piece, so it shows plain stone
local WALL = 3.5
local PLAIN = { blocks = "limestone", darkblocks = "slate" }
local function stoneOf(mat: string, kind: string, size: Vector3, cf: CFrame): string
	local wide = size.X + size.Y + size.Z - math.max(size.X, size.Y, size.Z) - math.min(size.X, size.Y, size.Z)
	local laid = kind ~= "cyl" and kind ~= "ball" and wide >= WALL and cf.UpVector.Y > 0.99
	return if PLAIN[mat] and not laid then PLAIN[mat] else mat
end

local function shape(self: Kit, kind: string, size: Vector3, at: CFrame, color: string, o: Opts?)
	local c = self.colors[color]
	assert(c, `unknown colour "{color}"`)
	local opts = (o or {}) :: Opts
	local tone = c.color
	if opts.tint then
		tone = if opts.tint > 0 then tone:Lerp(Color3.new(1, 1, 1), opts.tint) else tone:Lerp(Color3.new(0, 0, 0), -opts.tint)
	end
	local cf = self.cf * at * turn(opts.r)
	local mat = stoneOf(opts.m or c.mat, kind, size, cf)
	local small = mat ~= "neon" and not opts.solid and self.mover == 0 and not self.isFar and math.max(size.X, size.Y, size.Z) < SMALL
	table.insert(self.shapes, {
		kind = kind, size = size, cf = cf, color = tone, slot = c.slot, mat = mat, a = opts.a or 1,
		fine = self.isFine or small, far = self.isFar, solid = opts.solid == true, thing = self.thing, mover = self.mover,
		shade = if opts.shade ~= nil then opts.shade else (not self.isFine and not self.isFar and mat ~= "neon" and (opts.a or 1) > 0.9 and shadow(size, cf)),
	})
end

-- any shape, any way round: box ball cyl wedge corner
function Kit.place(self: Kit, kind: string, sx: number, sy: number, sz: number, at: CFrame, color: string, o: Opts?)
	shape(self, kind, Vector3.new(sx, sy, sz), at, color, o)
end
-- centre at x, y, z
function Kit.box(self: Kit, sx: number, sy: number, sz: number, x: number, y: number, z: number, color: string, o: Opts?)
	shape(self, "box", Vector3.new(sx, sy, sz), CFrame.new(x, y, z), color, o)
end
-- standing on y
function Kit.on(self: Kit, sx: number, sy: number, sz: number, x: number, y: number, z: number, color: string, o: Opts?)
	shape(self, "box", Vector3.new(sx, sy, sz), CFrame.new(x, y + sy / 2, z), color, o)
end
function Kit.ball(self: Kit, sx: number, sy: number, sz: number, x: number, y: number, z: number, color: string, o: Opts?)
	shape(self, "ball", Vector3.new(sx, sy, sz), CFrame.new(x, y, z), color, o)
end
-- upright, centre at y
function Kit.cyl(self: Kit, d: number, h: number, x: number, y: number, z: number, color: string, o: Opts?)
	shape(self, "cyl", Vector3.new(d, h, d), CFrame.new(x, y, z), color, o)
end
-- upright, standing on y
function Kit.post(self: Kit, d: number, h: number, x: number, y: number, z: number, color: string, o: Opts?)
	shape(self, "cyl", Vector3.new(d, h, d), CFrame.new(x, y + h / 2, z), color, o)
end
-- ramp standing on y: tall at the back (+z), slope faces up and forward
function Kit.wedge(self: Kit, sx: number, sy: number, sz: number, x: number, y: number, z: number, color: string, o: Opts?)
	shape(self, "wedge", Vector3.new(sx, sy, sz), CFrame.new(x, y + sy / 2, z), color, o)
end
-- four sided spire standing on y. Four parts
function Kit.spire(self: Kit, sx: number, h: number, sz: number, x: number, y: number, z: number, color: string, o: Opts?)
	for i = 0, 3 do
		local flip = i % 2 == 1
		local a, b = if flip then sz / 2 else sx / 2, if flip then sx / 2 else sz / 2
		-- the corner wedge is tall at its +x, -z corner; that corner meets the middle
		local at = CFrame.new(x, y + h / 2, z) * CFrame.Angles(0, rad(90 * i), 0) * CFrame.new(-a / 2, 0, b / 2)
		shape(self, "corner", Vector3.new(a, h, b), at, color, o)
	end
end
-- gable roof standing on y, ridge along x. Two parts
function Kit.gable(self: Kit, sx: number, h: number, sz: number, x: number, y: number, z: number, color: string, o: Opts?)
	shape(self, "wedge", Vector3.new(sx, h, sz / 2), CFrame.new(x, y + h / 2, z - sz / 4), color, o)
	shape(self, "wedge", Vector3.new(sx, h, sz / 2), CFrame.new(x, y + h / 2, z + sz / 4) * CFrame.Angles(0, math.pi, 0), color, o)
end

-- straight bar between two points: w wide, t thick. round = a pole
function Kit.bar(self: Kit, ax: number, ay: number, az: number, bx: number, by: number, bz: number, w: number, color: string, o: Opts?, round: boolean?, t: number?)
	local a, b = Vector3.new(ax, ay, az), Vector3.new(bx, by, bz)
	local gap = b - a
	local len = gap.Magnitude
	if len < 1e-3 then
		return
	end
	local up = gap / len
	local side = if math.abs(up.Y) > 0.98 then Vector3.new(1, 0, 0) else Vector3.new(0, 1, 0)
	local x = up:Cross(side).Unit
	local at = CFrame.fromMatrix((a + b) / 2, x, up, x:Cross(up))
	if round then
		shape(self, "cyl", Vector3.new(w, len, w), at, color, o)
	else
		shape(self, "box", Vector3.new(w, len, t or w), at, color, o)
	end
end
-- a rope or cable that hangs between two points
function Kit.rope(self: Kit, ax: number, ay: number, az: number, bx: number, by: number, bz: number, sag: number, w: number, color: string, n: number?, each: ((number, number, number, number) -> ())?)
	local count = n or 6
	local lx, ly, lz = ax, ay, az
	for i = 1, count do
		local f = i / count
		local x, y, z = ax + (bx - ax) * f, ay + (by - ay) * f - sag * 4 * f * (1 - f), az + (bz - az) * f
		self:bar(lx, ly, lz, x, y, z, w, color, { shade = false })
		if each and i < count then
			each(x, y, z, i)
		end
		lx, ly, lz = x, y, z
	end
end
-- fn(i, angle in degrees) n times around a circle; inside, -z points outward
function Kit.around(self: Kit, n: number, radius: number, fn: (number, number) -> (), from: number?, to: number?)
	local a0, a1 = from or 0, to or 360
	local whole = math.abs((a1 - a0) - 360) < 0.01
	for i = 1, n do
		local a = a0 + (a1 - a0) * (if whole then (i - 1) / n elseif n == 1 then 0.5 else (i - 1) / (n - 1))
		local keep = self.cf
		self.cf = keep * CFrame.Angles(0, -rad(a), 0) * CFrame.new(0, 0, -radius)
		fn(i, a)
		self.cf = keep
	end
end
-- flat ring of boxes on the ground, or a standing wall: w deep, h high, standing on y
function Kit.ring(self: Kit, n: number, radius: number, w: number, h: number, y: number, color: string, o: Opts?, from: number?, to: number?)
	local a0, a1 = from or 0, to or 360
	local step = (a1 - a0) / n
	local len = 2 * (radius + w / 2) * math.tan(rad(step / 2)) + 0.05
	for i = 1, n do
		local a = a0 + (i - 0.5) * step
		local at = CFrame.Angles(0, -rad(a), 0) * CFrame.new(0, y + h / 2, -radius)
		shape(self, "box", Vector3.new(len, h, w), at, color, o)
	end
end

-- ───────────── lights, signs, marks ─────────────
-- glowing motes that rise inside a box, for ruins and magic places. rate = how many a second
function Kit.motes(self: Kit, sx: number, sy: number, sz: number, x: number, y: number, z: number, rate: number)
	table.insert(self.sparks, { cf = self.cf * CFrame.new(x, y, z), size = Vector3.new(sx, sy, sz), rate = rate, thing = self.thing, kind = "motes" })
end
-- low mist that drifts inside a box. rate = puffs a second, 0.3 to 1.5
function Kit.mist(self: Kit, sx: number, sz: number, x: number, y: number, z: number, rate: number)
	table.insert(self.sparks, { cf = self.cf * CFrame.new(x, y, z), size = Vector3.new(sx, 2, sz), rate = rate, thing = self.thing, kind = "mist" })
end
-- smoke from a chimney. size = how wide a puff gets
function Kit.smoke(self: Kit, x: number, y: number, z: number, size: number)
	table.insert(self.sparks, { cf = self.cf * CFrame.new(x, y, z), size = Vector3.new(size, 1, size), rate = 1, thing = self.thing, kind = "smoke" })
end

function Kit.light(self: Kit, x: number, y: number, z: number, color: string, range: number, power: number)
	local c = self.colors[color]
	assert(c, `unknown colour "{color}"`)
	table.insert(self.lights, { at = (self.cf * CFrame.new(x, y, z)).Position, color = c.color, range = range, power = power, lamp = color == "lamp", fine = self.isFine, far = self.isFar, thing = self.thing, mover = self.mover })
end
-- a pattern of light on the ground, size studs wide, seen from above. kind: water or leaves (see Pattern). a = how strong
function Kit.net(self: Kit, kind: string, size: number, color: string, a: number)
	local c = self.colors[color]
	assert(c, `unknown colour "{color}"`)
	table.insert(self.nets, { cf = self.cf, size = size, kind = kind, color = c.color, a = a, thing = self.thing, mover = self.mover, fine = self.isFine })
end
-- words on a flat board facing -z of the current place. font: title label
function Kit.sign(self: Kit, w: number, h: number, x: number, y: number, z: number, text: string, color: string, font: string?, r: { number }?)
	local c = self.colors[color]
	assert(c, `unknown colour "{color}"`)
	table.insert(self.signs, { cf = self.cf * CFrame.new(x, y, z) * turn(r), w = w, h = h, text = text, color = c.color, font = font or "title", thing = self.thing, mover = self.mover })
end
-- a title with smaller lines under it, on one flat board facing -z
function Kit.page(self: Kit, w: number, h: number, x: number, y: number, z: number, text: string, lines: { string }, color: string, under: string)
	self:sign(w, h, x, y, z, text, color)
	local s = self.signs[#self.signs]
	s.lines, s.under = lines, self.colors[under].color
end
-- a named place other code can find: "altar", "gate_paperwood". Faces -z
function Kit.mark(self: Kit, name: string, x: number, y: number, z: number, size: { number }?, ry: number?)
	local s = size or { 6, 6, 6 }
	table.insert(self.marks, { name = name, seal = self.sealNow, cf = self.cf * CFrame.new(x, y, z) * turn({ 0, ry or 0, 0 }), size = Vector3.new(s[1], s[2], s[3]) })
end
-- an invisible wall along a list of points { x, z }, so nobody walks out of the area
function Kit.fence(self: Kit, points: { { number } })
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local long = math.sqrt(dx * dx + dz * dz)
		local cf = self.cf * CFrame.new((a[1] + b[1]) / 2, 30, (a[2] + b[2]) / 2) * CFrame.Angles(0, -math.atan2(dz, dx), 0)
		table.insert(self.marks, { name = "edge", seal = 1, cf = cf, size = Vector3.new(long + 1, 60, 2) })
	end
end

return Kit
