--!strict
-- Shows what Kit.Draw asks for with real parts. Everything is kept and used again, so once the pools are
-- full a frame creates nothing. begin(), draw, finish(): whatever was not asked for this time disappears.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Emits: { [string]: any } = require(ReplicatedStorage.Shared.Kit.Emits) :: any
local Paint = require(ReplicatedStorage.Shared.Looks.Areas.Paint)

local ANG = CFrame.Angles
local LIE = ANG(0, 0, math.pi / 2) -- cylinder parts lie along x, ours stand
local STAND = ANG(math.pi / 2, 0, 0) -- handle adornments run along z and cones point to -z, ours stand
local AWAY = CFrame.new(0, 2500, 0)

local MATERIAL: { [string]: Enum.Material } = {
	smooth = Enum.Material.SmoothPlastic, neon = Enum.Material.Neon, metal = Enum.Material.Metal, foil = Enum.Material.Foil,
	cloth = Enum.Material.Fabric, wood = Enum.Material.Wood, stone = Enum.Material.Slate, sand = Enum.Material.Sand, ice = Enum.Material.Ice,
	glass = Enum.Material.SmoothPlastic, -- the Glass material hides see-through things behind it, and ours has glowing ink inside
	field = Enum.Material.ForceField,
	-- only for the big scenery (Set.luau)
	limestone = Enum.Material.Limestone, slate = Enum.Material.Slate, cobble = Enum.Material.Cobblestone, granite = Enum.Material.Granite, marble = Enum.Material.Marble,
	basalt = Enum.Material.Basalt, lava = Enum.Material.CrackedLava, planks = Enum.Material.WoodPlanks, leather = Enum.Material.Leather,
}

type Item = { part: BasePart, size: Vector3, color: Color3, clear: number }
type Pool = { list: { Item }, used: number, shown: number }
type Flat = { thing: any, on: boolean, radius: number, more: number, arc: number, color: Color3, clear: number }
type Flats = { class: string, list: { Flat }, used: number, last: number }
type Paper = { part: BasePart, paint: Frame, run: UIGradient, size: Vector3, clear: number, colors: any, low: number, high: number }
type Ribbon = { beam: Beam, a: Attachment, b: Attachment, on: boolean, w0: number, w1: number, colors: any, fade: any, step: number }
type Ribbons = { [string]: { list: { Ribbon }, used: number, last: number } }
type Pour = { part: BasePart, emitter: ParticleEmitter, fresh: boolean, rate: number, size: Vector3 }
type Pours = { [string]: { list: { Pour }, used: number, last: number } }
-- Pieces are handed out in the order they are drawn, and a part that changes its role needs a new size and colour.
-- So what comes and goes is drawn on a layer of its own, and everything else keeps the parts it has.
type Layer = {
	pools: { [string]: { [string]: Pool } }, cones: Flats, rings: Flats, ribbons: Ribbons, pours: Pours,
	lamps: { { any } }, before: { { any } }, -- on a weak phone: the lamps asked for in this frame, and in the one before
}
type Lamp = { light: PointLight, spot: Attachment, on: boolean, power: number }

-- A lamp in Roblox does not fade with distance: it is at full strength out to 70% of its range and then drops to
-- nothing, so a few of them side by side turn paper pure white. Powers in the show are written for a soft lamp
-- seen from ten studs. They are brought down here, and all lamps together never pass a limit.
local LAMP, MOST = 0.085, 0.9

local Canvas = {}
Canvas.__index = Canvas
Canvas.Lie = LIE
Canvas.Away = AWAY

export type Canvas = typeof(setmetatable(
	{} :: {
		folder: Instance,
		base: BasePart, -- the middle of the stage; every place is measured from it
		origin: Vector3,
		low: boolean,
		layers: { [string]: Layer },
		layer: Layer, -- the one that is drawn on right now
		papers: { Paper },
		paper_: number,
		lamps: { Lamp },
		lamp_: number,
		power: number, -- of all lamps asked for in this frame
		parts: { BasePart },
		frames: { CFrame },
		n: number,
		sets: number, -- how many properties were changed since the start, for tests
		tick: number, -- frames so far
	},
	Canvas
))

-- one part of a given shape. ball = any oval, cyl stands upright once turned by Canvas.Lie
function Canvas.part(kind: string, mat: string): BasePart
	local part: BasePart
	if kind == "wedge" then
		part = Instance.new("WedgePart")
	elseif kind == "corner" then
		part = Instance.new("CornerWedgePart")
	else
		local p = Instance.new("Part")
		if kind == "cyl" then
			p.Shape = Enum.PartType.Cylinder
		elseif kind == "ball" or kind == "cone" then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = p
		end
		part = p
	end
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Material = MATERIAL[mat] or Enum.Material.SmoothPlastic
	return part
end
function Canvas.material(mat: string): Enum.Material
	return MATERIAL[mat] or Enum.Material.SmoothPlastic
end

function Canvas.new(folder: Instance, origin: Vector3, low: boolean): Canvas
	local base = Canvas.part("box", "smooth")
	base.Name = "Middle"
	base.Size = Vector3.new(1, 1, 1)
	base.Transparency = 1
	base.CFrame = CFrame.new(origin)
	base.Parent = folder
	local self = setmetatable({
		folder = folder, base = base, origin = origin, low = low, layers = {}, papers = {}, paper_ = 0,
		lamps = {}, lamp_ = 0, power = 0, parts = {}, frames = {}, n = 0, sets = 0, tick = 0,
	}, Canvas) :: any
	self:on("main")
	return self
end

-- from here on, draw on this layer
function Canvas.on(self: Canvas, name: string)
	local layer = self.layers[name]
	if not layer then
		layer = { pools = {}, cones = { class = "ConeHandleAdornment", list = {}, used = 0, last = 0 }, rings = { class = "CylinderHandleAdornment", list = {}, used = 0, last = 0 }, ribbons = {}, pours = {}, lamps = {}, before = {} }
		self.layers[name] = layer
	end
	self.layer = layer
end

function Canvas.begin(self: Canvas)
	for _, layer in self.layers do
		for _, mats in layer.pools do
			for _, pool in mats do
				pool.used = 0
			end
		end
		for _, flats in { layer.cones, layer.rings } do
			flats.last, flats.used = flats.used, 0
		end
		for _, kinds in { layer.ribbons :: any, layer.pours :: any } do
			for _, pool in kinds do
				pool.last, pool.used = pool.used, 0
			end
		end
		if self.low then
			layer.lamps, layer.before = layer.before, layer.lamps
			table.clear(layer.lamps)
		end
	end
	self.tick += 1
	self.lamp_, self.paper_, self.n, self.power = 0, 0, 0, 0
	self:on("main")
end

-- What is far away or hardly moves is drawn in every second frame only on a weak phone (turn 0 or 1: in which one).
-- True if this layer rests now: it keeps what it showed, and nothing may be drawn on it.
function Canvas.rests(self: Canvas, name: string, turn: number): boolean
	self:on(name)
	if not self.low or (self.tick + turn) % 2 == 0 then
		return false
	end
	local layer = self.layer
	for _, mats in layer.pools do
		for _, pool in mats do
			pool.used = pool.shown
		end
	end
	layer.cones.used, layer.rings.used = layer.cones.last, layer.rings.last
	for _, kinds in { layer.ribbons :: any, layer.pours :: any } do
		for _, pool in kinds do
			pool.used = pool.last
		end
	end
	for _, lamp in layer.before do
		self:light(lamp[1], lamp[2], lamp[3], lamp[4])
	end
	return true
end

-- move any part of ours together with the rest, once per frame. cf is measured from the middle of the stage
function Canvas.move(self: Canvas, part: BasePart, cf: CFrame)
	local n = self.n + 1
	self.n = n
	self.parts[n] = part
	self.frames[n] = cf + self.origin
end
local move = Canvas.move

function Canvas.finish(self: Canvas)
	for _, layer in self.layers do
		for _, mats in layer.pools do
			for _, pool in mats do
				for i = pool.used + 1, pool.shown do
					move(self, pool.list[i].part, AWAY)
				end
				pool.shown = pool.used
			end
		end
		for _, flats in { layer.cones, layer.rings } do
			for i = flats.used + 1, #flats.list do
				local flat = flats.list[i]
				if not flat.on then
					break
				end
				flat.on = false
				flat.thing.Visible = false
			end
		end
	end
	for _, layer in self.layers do
		for _, pool in layer.ribbons do
			for i = pool.used + 1, #pool.list do
				local item = pool.list[i]
				if not item.on then
					break
				end
				item.on = false
				item.beam.Enabled = false
			end
		end
		for _, pool in layer.pours do
			for i = pool.used + 1, #pool.list do
				local item = pool.list[i]
				if item.fresh then
					break
				end
				item.fresh = true
				item.emitter.Enabled = false -- what is in the air lives on where it is
			end
		end
	end
	for i = self.paper_ + 1, #self.papers do
		move(self, self.papers[i].part, AWAY)
	end
	local level = Canvas.level(self.power)
	for i, lamp in self.lamps do
		if i <= self.lamp_ then
			lamp.light.Brightness = lamp.power * level * Canvas.Lamp
		elseif lamp.on then
			lamp.on = false
			lamp.light.Enabled = false
		end
	end
	for i = #self.parts, self.n + 1, -1 do
		self.parts[i] = nil
		self.frames[i] = nil
	end
	if self.n > 0 then
		Workspace:BulkMoveTo(self.parts, self.frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- ───────────────────────── the light of Studio ─────────────────────────
-- The films of the show are the plan. Studio makes a picture out of light in its own way (measured, see Looks/Areas/Light.luau
-- and Paint.luau): a curve presses dark things to black, neon burns out, materials swallow light, and the sun is white at every
-- hour. Here all of that is turned round, so that the game looks like its films. To see it without Studio: a plan for
-- tools/library/play.luau with studio = true.
local EXPOSED = 2 ^ -0.125 -- Paint.glow counts on half a stop less light than this scene has
local SOFT = 0.6 -- the light of the films to this power is the light that gives the same picture in Studio
-- how much light makes a colour that is seen this bright
local function light(want: number): number
	return 13.286 * (Paint.glow(Color3.new(want, want, want)).R * EXPOSED) ^ 4
end
local GLOW: { [number]: number }, LIFT: { [number]: number } = {}, {} -- for every step of a colour: painted on neon, and on anything else
for i = 0, 255 do
	GLOW[i] = math.round(255 * (light(math.min(1, i / 255 * 1.05)) / 13.286) ^ 0.25)
	LIFT[i] = math.min(1, math.sqrt(light(i / 255 * 0.73) / 0.66))
end
local function step(n: number): number
	return math.clamp(math.round(n * 255), 0, 255)
end

function Canvas.shine(color: Color3): Color3
	return Color3.fromRGB(GLOW[step(color.R)], GLOW[step(color.G)], GLOW[step(color.B)])
end

-- What a part is painted so that it looks like the colour in the plan. What stone, wood, cloth and iron swallow is given back
-- by the same rule as for every creature, robe and book in the game
function Canvas.paint(color: Color3, mat: string): Color3
	if mat == "neon" then
		return Canvas.shine(color)
	end
	local c = Paint.body(Color3.new(LIFT[step(color.R)], LIFT[step(color.G)], LIFT[step(color.B)]), mat)
	return Color3.fromRGB(step(c.R), step(c.G), step(c.B)) -- in whole steps, so that a part gives back exactly the colour it was given
end

-- lamps: how much stronger they are than in the films, and a colour that is not washed out
Canvas.Lamp = 3.2
function Canvas.tint(color: Color3): Color3
	return Color3.new(color.R ^ 0.66, color.G ^ 0.66, color.B ^ 0.66)
end

-- one of the three colours: the light in the shade, and what the sun adds
local function channel(ambient: number, sun: number, power: number): (number, number)
	local shade = 0.86 * ambient ^ 2.2
	return 1.2 * shade ^ SOFT, 1.54 * ((shade + 0.245 * power * sun ^ 2.2) ^ SOFT - shade ^ SOFT)
end
local function root(n: number): number
	return math.min(1, math.sqrt(math.max(n, 0)))
end
export type Lit = { ambient: Color3, brightness: number, top: Color3, fog: Color3, wall: Color3, bloom: number, from: number }
-- what Lighting is told for a mood of the show
function Canvas.lighting(mood: any): Lit
	local a, s, back = mood.ambient, mood.sun, mood.back
	local shadeR, sunR = channel(a.R, s.R, mood.sunPower)
	local shadeG, sunG = channel(a.G, s.G, mood.sunPower)
	local shadeB, sunB = channel(a.B, s.B, mood.sunPower)
	-- the sun itself is white. Only the difference between the three parts of ColorShift_Top gives it a colour
	local mean, least = math.max((sunR + sunG + sunB) / 3, 0.001), math.min(sunR, sunG, sunB)
	local part = mean * math.sqrt(3)
	return {
		ambient = Color3.new(root(shadeR), root(shadeG), root(shadeB)),
		brightness = mean / 0.50625,
		top = Color3.new(root((sunR - least) / part), root((sunG - least) / part), root((sunB - least) / part)),
		-- the haze, and the wall far behind everything, are seen in the same colour
		fog = Color3.new(root(light(back.R)), root(light(back.G)), root(light(back.B))),
		wall = Color3.new((light(back.R) / 13.286) ^ 0.25, (light(back.G) / 13.286) ^ 0.25, (light(back.B) / 13.286) ^ 0.25),
		bloom = math.min(1, mood.bloom * 1.3),
		from = 0.95,
	}
end

local function put(self: Canvas, kind: string, mat: string, cf: CFrame, size: Vector3, color: Color3, alpha: number)
	local mats = self.layer.pools[kind]
	if not mats then
		mats = {}
		self.layer.pools[kind] = mats
	end
	local pool = mats[mat]
	if not pool then
		pool = { list = {}, used = 0, shown = 0 }
		mats[mat] = pool
	end
	local n = pool.used + 1
	pool.used = n
	local item = pool.list[n]
	if not item then
		local part = Canvas.part(kind, mat)
		part.Size = size
		part.Color = Canvas.paint(color, mat)
		part.Parent = self.folder
		item = { part = part, size = size, color = color, clear = 0 }
		pool.list[n] = item
	end
	if item.size ~= size then
		self.sets += 1
		item.size = size
		item.part.Size = size
	end
	if item.color ~= color then
		self.sets += 1
		item.color = color
		item.part.Color = Canvas.paint(color, mat)
	end
	local clear = math.floor((1 - alpha) * 40 + 0.5) / 40
	if item.clear ~= clear then
		self.sets += 1
		item.clear = clear
		item.part.Transparency = clear
	end
	move(self, item.part, cf)
end

-- ───────────────────────── what Kit.Draw calls ─────────────────────────
function Canvas.shape(self: Canvas, kind: string, cf: CFrame, size: Vector3, color: Color3, alpha: number, mat: string)
	put(self, kind, mat, cf, size, color, alpha)
end

function Canvas.post(self: Canvas, cf: CFrame, width: number, height: number, color: Color3, alpha: number, mat: string)
	put(self, "cyl", mat, cf * LIE, Vector3.new(height, width, width), color, alpha)
end

-- a cone or a ring. Only what changed is passed on to the engine
local function flat(self: Canvas, flats: Flats, cf: CFrame, radius: number, color: Color3, alpha: number): Flat
	local n = flats.used + 1
	flats.used = n
	local item = flats.list[n]
	if not item then
		local thing = (Instance.new :: any)(flats.class)
		thing.Adornee = self.base
		thing.AlwaysOnTop = false
		thing.AdornCullingMode = Enum.AdornCullingMode.Never -- the part it hangs on is often behind the camera
		thing.ZIndex = 0
		if flats == self.layer.rings then
			thing.Height = 0.06
		end
		thing.Parent = self.base
		item = { thing = thing, on = true, radius = -1, more = -1, arc = -1, color = Color3.new(), clear = -1 }
		thing.Color3 = item.color
		flats.list[n] = item
	end
	local thing = item.thing
	if not item.on then
		self.sets += 1
		item.on = true
		thing.Visible = true
	end
	self.sets += 1
	thing.CFrame = cf * STAND
	if item.radius ~= radius then
		self.sets += 1
		item.radius = radius
		thing.Radius = radius
	end
	if item.color ~= color then
		self.sets += 1
		item.color = color
		thing.Color3 = color
	end
	local clear = math.floor((1 - alpha) * 40 + 0.5) / 40
	if item.clear ~= clear then
		self.sets += 1
		item.clear = clear
		thing.Transparency = clear
	end
	return item
end

function Canvas.cone(self: Canvas, cf: CFrame, radius: number, height: number, color: Color3, alpha: number)
	local item = flat(self, self.layer.cones, cf, radius, color, alpha)
	if item.more ~= height then
		self.sets += 1
		item.more = height
		item.thing.Height = height
	end
end

function Canvas.ring(self: Canvas, cf: CFrame, radius: number, inner: number, color: Color3, alpha: number, arc: number)
	local item = flat(self, self.layer.rings, cf, radius, color, alpha)
	local hole = radius * inner
	if item.more ~= hole then
		self.sets += 1
		item.more = hole
		item.thing.InnerRadius = hole
	end
	if item.arc ~= arc then
		self.sets += 1
		item.arc = arc
		item.thing.Angle = arc
	end
end

-- Painted paper: its colours run from the bottom to the top and no light changes them. low, high = the part that is there
function Canvas.sheet(self: Canvas, cf: CFrame, width: number, height: number, colors: { Color3 }, alpha: number, low: number, high: number)
	local n = self.paper_ + 1
	if n > 24 then
		return
	end
	self.paper_ = n
	local item = self.papers[n]
	if not item then
		local part = Canvas.part("box", "smooth")
		part.Color = Color3.fromHex("E9DDC2") -- its back
		local face = Instance.new("SurfaceGui")
		face.Face, face.LightInfluence, face.Brightness, face.MaxDistance = Enum.NormalId.Front, 0, 1, 2000
		face.SizingMode, face.CanvasSize = Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(64, 256)
		face.Active, face.ResetOnSpawn = false, false
		local paint = Instance.new("Frame")
		paint.Size, paint.BorderSizePixel, paint.BackgroundColor3 = UDim2.fromScale(1, 1), 0, Color3.new(1, 1, 1)
		local run = Instance.new("UIGradient")
		run.Rotation = 90
		run.Parent = paint
		paint.Parent = face
		face.Parent = part
		part.Parent = self.folder
		item = { part = part, paint = paint, run = run, size = Vector3.zero, clear = 0, colors = nil, low = 0, high = 1 }
		self.papers[n] = item
	end
	local size = Vector3.new(width, height * (high - low), 0.1)
	if item.size ~= size then
		self.sets += 1
		item.size = size
		item.part.Size = size
	end
	local clear = math.floor((1 - alpha) * 24 + 0.5) / 24
	if item.clear ~= clear then
		self.sets += 2
		item.clear = clear
		item.part.Transparency, item.paint.BackgroundTransparency = clear, clear
	end
	if item.colors ~= colors or item.low ~= low or item.high ~= high then
		self.sets += 1
		item.colors, item.low, item.high = colors, low, high
		-- Roblox wants the colours from top to bottom
		local keys, last = {}, #colors - 1
		for i = 0, 5 do
			local x = (high + (low - high) * i / 5) * last
			local k = math.min(math.floor(x), math.max(last - 1, 0))
			keys[i + 1] = ColorSequenceKeypoint.new(i / 5, colors[k + 1]:Lerp(colors[k + 2] or colors[k + 1], x - k))
		end
		item.run.Color = ColorSequence.new(keys)
	end
	move(self, item.part, cf * CFrame.new(0, height * ((low + high) / 2 - 0.5), 0))
end

-- ───────────────────────── soft light, fire and smoke ─────────────────────────
-- The same pictures and rules as in Controllers/Painter, so that everything drawn with Kit.Blaze looks alike here.
local PARTICLES = "rbxasset://textures/particles/"
local PICTURE: { [string]: string } = {
	fire = PARTICLES .. "fire_main.dds", smoke = PARTICLES .. "smoke_main.dds", spark = PARTICLES .. "sparkles_main.dds",
	glow = PARTICLES .. "explosion01_implosion_main.dds", core = PARTICLES .. "explosion01_core_main.dds", ring = PARTICLES .. "explosion01_shockwave_main.dds",
}
local FACE: { [string]: Enum.ParticleOrientation } = {
	camera = Enum.ParticleOrientation.FacingCamera, up = Enum.ParticleOrientation.FacingCameraWorldUp, fly = Enum.ParticleOrientation.VelocityParallel,
}
local STEPS = 16 -- how finely a ribbon fades
local runs: { [any]: ColorSequence } = setmetatable({}, { __mode = "k" }) :: any
local fades: { [any]: { NumberSequence } } = setmetatable({}, { __mode = "k" }) :: any

local function keys(list: { { number } }, scale: number): NumberSequence
	local out = {}
	for i, k in list do
		out[i] = NumberSequenceKeypoint.new(k[1], k[2] * scale, (k[3] or 0) * scale)
	end
	return NumberSequence.new(out)
end
local function runOf(colors: { Color3 }): ColorSequence
	local seq = runs[colors]
	if not seq then
		local out = {}
		for i, c in colors do
			out[i] = ColorSequenceKeypoint.new((i - 1) / math.max(1, #colors - 1), c)
		end
		seq = if #colors == 1 then ColorSequence.new(colors[1]) else ColorSequence.new(out)
		runs[colors] = seq
	end
	return seq
end
local function fadesOf(fade: { number }): { NumberSequence }
	local list = fades[fade]
	if not list then
		list = {}
		for i = 1, STEPS do
			local out = {}
			for k, v in fade do
				out[k] = NumberSequenceKeypoint.new((k - 1) / (#fade - 1), 1 - math.clamp(v * i / STEPS, 0, 1))
			end
			list[i] = NumberSequence.new(out)
		end
		fades[fade] = list
	end
	return list
end

-- a soft curved streak that always turns to the camera (Kit.Draw.lick)
function Canvas.ribbon(self: Canvas, a: Vector3, bend1: Vector3, bend2: Vector3, b: Vector3, w0: number, w1: number, colors: { Color3 }, fade: { number }, alpha: number, look: string)
	local step = math.ceil(alpha * STEPS)
	if step < 1 then
		return
	end
	local pool = self.layer.ribbons[look]
	if not pool then
		pool = { list = {}, used = 0, last = 0 }
		self.layer.ribbons[look] = pool
	end
	local n = pool.used + 1
	pool.used = n
	local item = pool.list[n]
	if not item then
		local beam = Instance.new("Beam")
		local light = look == "soft" or look == "hard"
		beam.FaceCamera, beam.LightInfluence, beam.Segments = true, 0, 10
		beam.LightEmission, beam.Brightness = if light then 1 else 0, if light then 2 else 1
		beam.Texture = if look == "soft" or look == "dark" then PICTURE.glow else ""
		beam.TextureMode, beam.TextureLength, beam.TextureSpeed = Enum.TextureMode.Stretch, 1, 0
		local from, to = Instance.new("Attachment"), Instance.new("Attachment")
		from.Parent, to.Parent = self.base, self.base
		beam.Attachment0, beam.Attachment1 = from, to
		beam.Parent = self.folder
		item = { beam = beam, a = from, b = to, on = true, w0 = -1, w1 = -1, colors = nil, fade = nil, step = -1 }
		pool.list[n] = item
	end
	self.sets += 4
	for i = 1, 2 do
		local way = if i == 1 then bend1 - a else b - bend2
		if way.Magnitude < 0.01 then
			way = b - a
		end
		local x = way.Unit
		local up = if math.abs(x.Y) > 0.95 then Vector3.new(0, 0, 1) else Vector3.new(0, 1, 0)
		local z = x:Cross(up).Unit;
		(if i == 1 then item.a else item.b).CFrame = CFrame.fromMatrix(if i == 1 then a else b, x, z:Cross(x), z)
	end
	local beam = item.beam
	beam.CurveSize0, beam.CurveSize1 = (bend1 - a).Magnitude, (b - bend2).Magnitude
	if math.abs(item.w0 - w0) + math.abs(item.w1 - w1) > 0.01 then
		self.sets += 2
		item.w0, item.w1 = w0, w1
		beam.Width0, beam.Width1 = w0, w1
	end
	if item.colors ~= colors then
		self.sets += 1
		item.colors = colors
		beam.Color = runOf(colors)
	end
	local list = fadesOf(fade)
	if item.fade ~= list or item.step ~= step then
		self.sets += 1
		item.fade, item.step = list, step
		beam.Transparency = list[step]
	end
	if not item.on then
		self.sets += 1
		item.on = true
		beam.Enabled = true
	end
end

-- fire, smoke, embers, mist (Kit.Draw.emit). The engine moves the particles itself
local titles: { [string]: { [any]: string } } = {}
local titles_ = 0
function Canvas.title(kind: string, scale: number, colors: any): (string, number)
	local grade = math.round(math.log(math.max(scale, 0.05)) / 0.2) -- the same kind in nearly the same size shares its emitters
	local key = `{kind} {grade}`
	local list = titles[key]
	if not list then
		list = setmetatable({}, { __mode = "k" }) :: any
		titles[key] = list
	end
	local name = list[colors]
	if not name then
		titles_ += 1
		name = `{key} {titles_}`
		list[colors] = name
	end
	return name, math.exp(grade * 0.2)
end

function Canvas.emit(self: Canvas, kind: string, at: CFrame, size: Vector3, scale: number, amount: number, colors: { Color3 }?)
	local k = Emits[kind]
	if not k then
		return
	end
	local tint = colors or k.colors
	local name, big = Canvas.title(kind, scale, tint)
	local pool = self.layer.pours[name]
	if not pool then
		pool = { list = {}, used = 0, last = 0 }
		self.layer.pours[name] = pool
	end
	local n = pool.used + 1
	pool.used = n
	local item = pool.list[n]
	if not item then
		local part = Canvas.part("box", "smooth")
		part.Transparency = 1
		local e = Instance.new("ParticleEmitter")
		e.Texture = PICTURE[k.tex]
		e.LightEmission, e.LightInfluence, e.Brightness = k.glow, k.lit or 0, k.bright or 1
		e.Lifetime, e.Speed = NumberRange.new(k.life[1], k.life[2]), NumberRange.new(k.speed[1] * big, k.speed[2] * big)
		e.SpreadAngle = Vector2.new(k.spread, k.spread)
		e.Acceleration, e.Drag = (k.push or Vector3.zero) * big, k.drag or 0
		e.Size = keys(k.size, big)
		if k.tall then
			e.Squash = keys(k.tall, 1)
		end
		if k.turn then
			e.Rotation = NumberRange.new(k.turn[1], k.turn[2])
		end
		if k.spin then
			e.RotSpeed = NumberRange.new(k.spin[1], k.spin[2])
		end
		e.Orientation, e.EmissionDirection = FACE[k.face or "camera"], Enum.NormalId.Top
		e.Color = runOf(tint)
		local solid: { NumberSequenceKeypoint } = {}
		for i, v in k.fade :: { { number } } do
			solid[i] = NumberSequenceKeypoint.new(v[1], 1 - v[2])
		end
		e.Transparency, e.ZOffset = NumberSequence.new(solid), (k.near or 0) * big
		e.Enabled = false
		e.Parent = part
		part.Parent = self.folder
		item = { part = part, emitter = e, fresh = true, rate = -1, size = Vector3.zero }
		pool.list[n] = item
	end
	local e = item.emitter
	local rate = math.min(k.rate * amount * (if self.low then 0.5 else 1), 400)
	if math.abs(rate - item.rate) > item.rate * 0.04 then
		self.sets += 1
		item.rate = rate
		e.Rate = rate
	end
	size = Vector3.new(math.max(size.X, 0.05), math.max(size.Y, 0.05), math.max(size.Z, 0.05))
	if (item.size - size).Magnitude > 0.05 then
		self.sets += 1
		item.size = size
		item.part.Size = size
	end
	move(self, item.part, at)
	-- it opens one frame after it was put there, so nothing comes out where it was before
	if item.fresh then
		item.fresh = false
	elseif not e.Enabled then
		self.sets += 1
		e.Enabled = true
	end
end

-- how much of its power each lamp really gets, when all of them together ask for this much
function Canvas.level(power: number): number
	return math.min(LAMP, MOST / math.max(power, 0.001))
end

-- pale light fills all three colours at once and burns paper out much sooner than candle light
function Canvas.soften(color: Color3, power: number): number
	local pale = 0.3 * color.R + 0.6 * color.G + 0.1 * color.B
	return power * math.min(1, (0.79 / math.max(pale, 0.01)) ^ 3)
end

function Canvas.light(self: Canvas, at: Vector3, color: Color3, range: number, power: number)
	if self.low then
		table.insert(self.layer.lamps, { at, color, range, power })
	end
	local n = self.lamp_ + 1
	if n > 8 then
		return
	end
	self.lamp_ = n
	local lamp = self.lamps[n]
	if not lamp then
		local spot = Instance.new("Attachment")
		spot.Parent = self.base
		local light = Instance.new("PointLight")
		light.Shadows = false
		light.Parent = spot
		lamp = { light = light, spot = spot, on = true, power = 0 }
		self.lamps[n] = lamp
	end
	if not lamp.on then
		lamp.on = true
		lamp.light.Enabled = true
	end
	lamp.spot.Position = at
	lamp.light.Color = Canvas.tint(color)
	lamp.light.Range = math.min(range, 60)
	lamp.power = Canvas.soften(color, power)
	self.power += lamp.power
end

-- ───────────────────────── a magnifying glass ─────────────────────────
-- Passes everything on, k times larger around one point. For models shown bigger than life with their own aura.
local Zoom = {}
Zoom.__index = Zoom
export type Zoom = typeof(setmetatable({} :: { to: any, at: Vector3, k: number, low: boolean }, Zoom))

function Canvas.zoom(to: any): Zoom
	return setmetatable({ to = to, at = Vector3.zero, k = 1, low = to.low == true }, Zoom)
end
function Zoom.grow(self: Zoom, cf: CFrame): CFrame
	return cf + (cf.Position - self.at) * (self.k - 1)
end
-- the camera in the model's own measure: an aura asks it what is in front of the body and what behind
function Zoom.eye(self: Zoom, eye: CFrame): CFrame
	return if self.k == 1 then eye else eye.Rotation + (self.at + (eye.Position - self.at) / self.k)
end
function Zoom.shape(self: Zoom, kind: string, cf: CFrame, size: Vector3, color: Color3, alpha: number, mat: string)
	self.to:shape(kind, self:grow(cf), size * self.k, color, alpha, mat)
end
function Zoom.post(self: Zoom, cf: CFrame, width: number, height: number, color: Color3, alpha: number, mat: string)
	self.to:post(self:grow(cf), width * self.k, height * self.k, color, alpha, mat)
end
function Zoom.cone(self: Zoom, cf: CFrame, radius: number, height: number, color: Color3, alpha: number)
	self.to:cone(self:grow(cf), radius * self.k, height * self.k, color, alpha)
end
function Zoom.ring(self: Zoom, cf: CFrame, radius: number, inner: number, color: Color3, alpha: number, arc: number)
	self.to:ring(self:grow(cf), radius * self.k, inner, color, alpha, arc)
end
function Zoom.sheet(self: Zoom, cf: CFrame, width: number, height: number, colors: { Color3 }, alpha: number, low: number, high: number)
	self.to:sheet(self:grow(cf), width * self.k, height * self.k, colors, alpha, low, high)
end
function Zoom.ribbon(self: Zoom, a: Vector3, bend1: Vector3, bend2: Vector3, b: Vector3, w0: number, w1: number, colors: { Color3 }, fade: { number }, alpha: number, look: string)
	local at, k = self.at, self.k
	self.to:ribbon(at + (a - at) * k, at + (bend1 - at) * k, at + (bend2 - at) * k, at + (b - at) * k, w0 * k, w1 * k, colors, fade, alpha, look)
end
function Zoom.emit(self: Zoom, kind: string, cf: CFrame, size: Vector3, scale: number, amount: number, colors: { Color3 }?)
	self.to:emit(kind, self:grow(cf), size * self.k, scale * self.k, amount, colors)
end
function Zoom.light(self: Zoom, at: Vector3, color: Color3, range: number, power: number)
	self.to:light(at + (at - self.at) * (self.k - 1), color, range * self.k, power)
end

-- parts on show right now, for tests
function Canvas.count(self: Canvas): number
	local n = self.paper_
	for _, layer in self.layers do
		n += layer.cones.used + layer.rings.used
		for _, kinds in { layer.ribbons :: any, layer.pours :: any } do
			for _, pool in kinds do
				n += pool.used
			end
		end
		for _, mats in layer.pools do
			for _, pool in mats do
				n += pool.used
			end
		end
	end
	return n
end

return Canvas
