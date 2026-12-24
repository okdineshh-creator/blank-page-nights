--!strict
-- One ultimate from the tap to the moment the camera comes back. Numbers only: the game's Stage and the preview tool
-- both ask it where the camera stands, how dark the world is and what to draw, so a film shows exactly what players get.
-- How long the book part takes depends on how deep the ultimate goes (Kit/Depth). For the deepest:
--
--   0.00  the camera drops low in front of the caster, the bars slide in, the book snaps open
--   0.12  pages tear out and wind up around the caster, the camera climbs with them
--   0.46  everything stops. One page hangs in front of the camera and an eye opens in it. The beast's name is written
--   0.66  the camera dives into the eye
--   0.80  the beast's own scene begins (the scene of its effect file)
--
-- Common and uncommon beasts have no camera work: a scene without `camera` plays in the world while the player runs on.
local Ease = require(script.Parent.Ease)
local DrawModule = require(script.Parent.Draw)

type Draw = DrawModule.Draw
type Look = { eye: Vector3, look: Vector3, fov: number, roll: number }
export type Line = {
	entry: any, -- the effect with a scene
	c: any,
	opening: number, -- length of the book part, 0 for a book's own burst and for scenes without a camera
	hit: number, -- seconds after the tap
	begin: number, -- where in the scene it starts
	late: number, -- seconds before it starts, when there is no book part
	rate: number, -- how fast the scene runs up to its hit
	length: number,
	side: number, -- which shoulder the camera starts at
}
export type View = {
	clock: number?, -- time inside the beast's own scene, nil while the book opens
	camera: boolean, -- false: leave the player's camera alone, eye and the rest mean nothing
	eye: Vector3, look: Vector3, fov: number, roll: number,
	dim: number, tint: Color3, tintPower: number,
	bars: number, name: number, nameAlpha: number, flash: number,
	beast: CFrame?, scale: number,
}

local UP = Vector3.new(0, 1, 0)
local TAU = 2 * math.pi
local PAPER, INK = Color3.fromHex("FBF8F0"), Color3.fromHex("14121A")
local WHITE = Color3.new(1, 1, 1)
local OLD, SLATE = Color3.fromHex("B9AC92"), Color3.fromHex("15121B") -- paper of a beast that draws its own page

local Cutscene = {}
Cutscene.Opening = 0.8
Cutscene.Stop = 0.46 -- the picture stands still from here
Cutscene.Dive = 0.66

-- opening: seconds the book part takes, from Kit.Depth. 0 without one. c.hit counts from the tap.
-- Without the book part a scene waits until it fits, or skips its beginning and hurries (the short version in waves).
function Cutscene.new(entry: any, c: any, opening: number, side: number?): Line
	local first = math.min(opening, c.hit * 0.4)
	local hit: number = c.hit
	local real = math.max(0.05, hit - first)
	local own: number = entry.hit or real
	local long: any = entry.length
	local length: number = if type(long) == "function" then (long :: any)(c) else long
	local rate, begin, late = own / real, 0, 0
	-- scene.page = function(d, cf, x, out, t, c): what is drawn on the page that stops, instead of the eye.
	-- x 0 to 1: how much of it is there. out 0 to 1: the camera dives into it. cf: middle of the page, its face along -z
	c.page = if entry.scene then entry.scene.page else nil
	if first <= 0 then
		rate = math.clamp(rate, 1, 2)
		begin = math.max(0, own - real * rate)
		late = math.max(0, real - own)
	end
	return {
		entry = entry, c = c, opening = first, hit = hit, begin = begin, late = late, rate = rate,
		length = hit + math.max(0.3, length - own), side = side or -1,
	}
end

-- time in the scene's own clock, nil before it starts
function Cutscene.clock(line: Line, t: number): number?
	local s = t - line.opening - line.late
	if s < 0 then
		return nil
	elseif t < line.hit then
		return line.begin + s * line.rate
	end
	return (line.entry.hit or line.hit - line.opening) + t - line.hit
end

-- ───────────── the book part ─────────────
local function still(t: number): number -- a clock that stops while the page hangs in the air
	return math.min(t, Cutscene.Stop) + 0.05 * math.max(0, math.min(t, Cutscene.Dive) - Cutscene.Stop) + math.max(0, t - Cutscene.Dive)
end

local function lens(t: number, c: any, side: number): Look
	local root: CFrame = c.root
	local x = Ease.outCubic(Ease.at(t, 0, Cutscene.Stop))
	local dive = Ease.inCubic(Ease.at(t, Cutscene.Dive, Cutscene.Opening))
	local eye = Vector3.new(side * (3.6 - 1.2 * x), 1.2 + 3.4 * x, -5.4 - 2.2 * x)
	local look = Vector3.new(side * -0.9, 3.2 + 0.7 * x, 0.4)
	local from, to = (root * CFrame.new(eye)).Position, (root * CFrame.new(look)).Position
	local up = Ease.smooth(Ease.at(t, 0.12, 0.42))
	local pages: (() -> Vector3)? = c.pages
	if up < 1 and pages then -- the book first, the camera climbs from there
		local book = pages()
		local by = if (root:Inverse() * book).X < 0 then -1 else 1 -- it floats at this side
		from = (book + root:VectorToWorldSpace(Vector3.new(by * 1.2, -1.1, -4.8))):Lerp(from, up)
		to = (book + root:VectorToWorldSpace(Vector3.new(by * -0.9, 0.3, 0))):Lerp(to, up)
	end
	local go = (to - from).Unit
	return { eye = from + go * 1.9 * dive, look = to, fov = 58 - 6 * x + 34 * dive, roll = side * (9 - 7 * x) }
end

local function pageAt(t: number, c: any, side: number): CFrame -- the page that stops in front of the camera
	local v = lens(math.min(t, Cutscene.Dive), c, side)
	local go = (v.look - v.eye).Unit
	local come = Ease.back(Ease.at(t, 0.26, Cutscene.Stop))
	local at = v.eye + go * (9 - 5.6 * come) + UP * (0.15 + 2 * (1 - come))
	return CFrame.lookAt(at, v.eye) * CFrame.Angles(0, (1 - come) * 7, math.rad(-7) + (1 - come) * 3)
end

-- t: seconds since the tap. long: how long this book part is.
function Cutscene.opening(d: Draw, now0: number, c: any, side: number?, long: number?)
	local t = now0 * Cutscene.Opening / (long or Cutscene.Opening) -- all times below are those of the longest one
	local s = side or -1
	local col = c.color
	local own: any = c.page
	local paper = if own then OLD else PAPER
	local root: CFrame = c.root
	local now = still(t)
	local mid = root.Position
	local floor = root * CFrame.new(0, 0.1, 0)
	local go = Ease.at(now, 0.04, Cutscene.Stop)
	-- light bursts out of the book
	local mouth: Vector3 = c.from.Position
	local pop = Ease.at(now, 0.03, 0.26)
	if pop > 0 and pop < 1 then
		d:ball(mouth, 0.3 + 1.7 * Ease.outQuint(pop), WHITE, 0.8 * (1 - pop) ^ 2)
		for i = 1, if d.low then 5 else 12 do
			local a = i / 12 * TAU + 0.4
			local dir = (root.RightVector * math.cos(a) + UP * math.sin(a) + root.LookVector * 0.5).Unit
			d:beam(mouth + dir * (1 + 5 * pop), mouth + dir * (2.4 + 9 * pop), 0.16 * (1 - pop), if i % 2 == 0 then WHITE else col.light, 1 - pop)
		end
	end
	d:light(mouth, col.light, 18, 2.6 * (1 - 0.5 * go))
	-- a circle writes itself under the caster and its light climbs
	d:glyph(floor, 6.4, col.main, 0.95, now * 3, Ease.at(now, 0, 0.3), 5)
	for i = 0, 2 do
		local x = (now * 2.4 + i / 3) % 1
		d:ring(floor * CFrame.new(0, 7 * x, 0) * CFrame.Angles(0, now * 5 + i * 2, 0), 5.6 - 1.5 * x, 0.22, if i == 1 then WHITE else col.light, 0.85 * (1 - x) * go, 210)
	end
	-- pages wind up around the caster
	local n = if d.low then 9 else 30
	for i = 1, n do
		local start = (i / n) * 0.3
		local x = Ease.at(now, 0.05 + start * 0.7, 0.05 + start * 0.7 + 0.42)
		if x > 0 then
			local r1, r2 = Ease.rand(i * 3.1), Ease.rand(i * 5.7)
			local a = i * 2.4 + now * 9 * (0.7 + 0.5 * r1)
			local r = (2.6 + 2.6 * r1) * Ease.outQuad(x)
			local y = 0.6 + 7.4 * x * (0.5 + 0.6 * r2)
			local spot = mid + root.RightVector * math.cos(a) * r + UP * y + root.LookVector * math.sin(a) * r
			spot = mouth:Lerp(spot, math.min(1, x * 2.2))
			local cf = CFrame.lookAt(spot, Vector3.new(mid.X, spot.Y, mid.Z)) * CFrame.Angles(math.sin(now * 15 + i) * 0.7, math.cos(now * 12 + i * 2) * 0.5, a)
			local w = 0.85 + 0.35 * r2
			d:box(cf, Vector3.new(w, w * 1.35, 0.05), paper, 1, "smooth")
			if not d.low then
				d:box(cf * CFrame.new(0, w * 0.25, -0.03), Vector3.new(w * 0.66, 0.08, 0.05), if i % 3 == 0 then col.main else INK, 1, "smooth")
				d:box(cf * CFrame.new(-w * 0.08, 0, -0.03), Vector3.new(w * 0.5, 0.08, 0.05), INK, 1, "smooth")
			end
		end
	end
	-- the page that stops
	if t > 0.24 then
		local cf = pageAt(t, c, s)
		d:box(cf, Vector3.new(2.5, 3.2, 0.06), if own then SLATE else PAPER, 1, "smooth")
		for side2 = -1, 1, 2 do
			d:box(cf * CFrame.new(side2 * 1.12, 0, -0.04), Vector3.new(0.05, 2.9, 0.05), if own then col.main else col.deep, 1, "smooth")
			d:box(cf * CFrame.new(0, side2 * 1.46, -0.04), Vector3.new(2.28, 0.05, 0.05), if own then col.main else col.deep, 1, "smooth")
		end
		if own then
			(own :: any)(d, cf, Ease.at(t, 0.3, Cutscene.Dive - 0.02), Ease.at(t, Cutscene.Dive - 0.04, Cutscene.Opening - 0.03), t, c)
		else
			local open = Ease.back(Ease.at(t, Cutscene.Stop + 0.02, Cutscene.Stop + 0.1)) -- it snaps open
			local wake = math.max(0.045, open)
			-- lashes, white, iris, slit
			d:ball(cf * CFrame.new(0, 0, -0.05), Vector3.new(2.06, 1.24 * wake + 0.12, 0.08), INK, 1, "smooth")
			d:ball(cf * CFrame.new(0, 0, -0.08), Vector3.new(1.84, 1.04 * wake, 0.09), WHITE, 1, "smooth")
			if open > 0.1 then
				local look = 0.16 * (1 - Ease.back(Ease.at(t, Cutscene.Stop + 0.1, Cutscene.Dive - 0.03)))
				local iris = cf * CFrame.new(look, 0, -0.12)
				d:ball(iris, Vector3.new(0.98, 0.98 * open, 0.09), col.deep, 1, "smooth")
				d:ball(iris * CFrame.new(0, 0, -0.03), Vector3.new(0.86, 0.86 * open, 0.08), col.main, 1)
				d:ball(iris * CFrame.new(0, -0.12 * open, -0.05), Vector3.new(0.56, 0.4 * open, 0.07), col.light, 1)
				local slit = 0.26 - 0.13 * Ease.at(t, Cutscene.Stop + 0.08, Cutscene.Stop + 0.16) + 1.2 * Ease.inCubic(Ease.at(t, Cutscene.Dive, Cutscene.Opening))
				d:ball(iris * CFrame.new(0, 0, -0.07), Vector3.new(slit, 0.76 * open, 0.07), INK, 1, "smooth")
				d:ball(iris * CFrame.new(-0.2, 0.22, -0.1), Vector3.new(0.2, 0.2 * open, 0.06), WHITE, 1)
				for i = -2, 2 do
					d:cone(cf * CFrame.new(i * 0.38, (0.6 - 0.05 * i * i) * open, -0.05) * CFrame.Angles(0, 0, math.rad(-16 * i)), 0.07, 0.42 * open, INK, 1)
				end
			end
		end
		local ring = Ease.at(t, Cutscene.Stop + 0.02, Cutscene.Stop + 0.2)
		if ring > 0 and ring < 1 then
			d:ring(cf * CFrame.new(0, 0, -0.1) * CFrame.Angles(math.rad(90), 0, 0), 1 + 2.4 * Ease.outCubic(ring), 0.16 * (1 - ring), col.main, 1 - ring)
		end
	end
end

-- The short version for quick beasts: the book flashes, a ring jumps out under the caster, a few pages fly.
Cutscene.Spark = 0.5
function Cutscene.spark(d: Draw, t: number, c: any)
	local x = t / Cutscene.Spark
	if x >= 1 then
		return
	end
	local col = c.color
	local mouth: Vector3 = c.from.Position
	local floor = c.root * CFrame.new(0, 0.14, 0)
	d:ball(mouth, 0.5 + 2.6 * Ease.outQuint(x), WHITE, 0.9 * (1 - x) ^ 2)
	d:ring(floor, 1 + 6 * Ease.outCubic(x), 0.5 * (1 - x) + 0.05, col.light, 1 - x)
	d:glyph(floor, 4.2, col.main, 1 - x * x, t * 5, Ease.at(x, 0, 0.5), 0)
	for i = 1, if d.low then 3 else 8 do
		local s = i * 2.7
		local dir = Vector3.new(Ease.rand(s) - 0.5, 0.7 + 0.5 * Ease.rand(s + 1), Ease.rand(s + 2) - 0.5).Unit
		d:box(CFrame.new(mouth + dir * 5 * Ease.outQuad(x)) * CFrame.Angles(t * 9 + s, t * 7, s), Vector3.new(0.6, 0.8, 0.05), PAPER, 1 - x ^ 3, "smooth")
	end
end

-- ───────────── everything at time t ─────────────
function Cutscene.view(line: Line, t: number): View
	local c: any, scene: any = line.c, line.entry.scene
	local clock = Cutscene.clock(line, t)
	local first = line.opening
	if not clock then
		if first <= 0 then -- it still waits for its turn
			return { clock = nil, camera = false, eye = Vector3.zero, look = UP, fov = 70, roll = 0, dim = 0, tint = WHITE, tintPower = 0, bars = 0, name = 0, nameAlpha = 0, flash = 0, beast = nil, scale = 1 } :: View
		end
		t *= Cutscene.Opening / first
		first = Cutscene.Opening
		local l = lens(t, c, line.side)
		return {
			clock = nil, camera = true, eye = l.eye, look = l.look, fov = l.fov, roll = l.roll,
			dim = 0.62 * Ease.at(t, 0, 0.16), tint = c.color.light, tintPower = 0.35 * Ease.at(t, 0.05, 0.3),
			bars = Ease.outCubic(Ease.at(t, 0, 0.16)), name = Ease.at(t, Cutscene.Stop + 0.03, Cutscene.Dive), nameAlpha = 1,
			flash = 0.85 * Ease.inCubic(Ease.at(t, 0.73, first)), beast = nil, scale = 1,
		} :: View
	end
	local eye: any, look: any, fov: any, roll: any = Vector3.zero, UP, 70, 0
	if scene.camera then
		eye, look, fov, roll = (scene.camera :: any)(clock, c)
	end
	local tint: any, power: any = WHITE, 0
	if scene.tint then
		tint, power = (scene.tint :: any)(clock, c)
	end
	local beast: any, scale: any = nil, 1
	if scene.beast then
		beast, scale = (scene.beast :: any)(clock, c)
	end
	local dim: any = if scene.dim then (scene.dim :: any)(clock, c) else 0
	return {
		clock = clock, camera = scene.camera ~= nil, eye = eye, look = look, fov = fov or 60, roll = roll or 0,
		dim = dim, tint = tint, tintPower = power or 0,
		bars = (if first > 0 then 1 else Ease.outCubic(Ease.at(t, 0, 0.2))) * (1 - Ease.smooth(Ease.at(t, line.length - 0.4, line.length - 0.1))),
		name = 1, nameAlpha = if first > 0 then 1 - Ease.at(t, first + 0.75, first + 1) else 0,
		flash = if first > 0 then 0.85 * (1 - Ease.outQuad(Ease.at(t, first, first + 0.16))) else 0, beast = beast, scale = scale or 1,
	} :: View
end

return Cutscene
