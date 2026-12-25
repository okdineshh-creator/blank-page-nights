--!strict
-- Puts on screen what Kit.Draw asks for: plain parts that are used again and again, never made and destroyed.
-- Everything that draws gets a layer of its own. Each frame: layer:open(), draw, layer:close().
-- Painter also runs the one frame loop that models, effects and cutscenes share, and moves all their parts in one go.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local DrawModule = require(Shared.Kit.Draw)
local Emits = require(Shared.Kit.Emits)
local Paint = require(Shared.Looks.Areas.Paint)
local Try = require(Shared.Util.Try)
local Tempo = require(script.Parent.Tempo)

local Painter = {}

local HIDDEN = CFrame.new(0, 9000, 0) -- where unused parts wait
local PIECES = { full = { 1500, 1800, 3000 }, low = { 420, 420, 600 } } -- of effects, on screen at once: least, at the start, most
local SPARE = 1.3 -- so many times the most may exist, with those that wait in the pile
local LAY = CFrame.Angles(0, 0, math.rad(90)) -- Roblox cylinders lie along x
local STAND = CFrame.Angles(math.rad(90), 0, 0) -- drawn rings and cones point along -z
local FLAT = 0.06
local PAPER = Color3.fromHex("E9DDC2") -- the back of a painted sheet

Painter.low = false -- weak phone, or the light effects setting
Painter.steady = false -- true while a scene must keep step with its sound: no hit pause and no slow motion then
Painter.real = 0 -- how long the last picture took, which no pause and no slow motion touches
Painter.missed = 0 -- pieces that found no room, for tests
-- How many parts all figures together may move in one picture. Yours and your enemies come first, everybody else takes turns
-- with the rest (Rigs). It follows the device: less while pictures come late, more while there is time.
local ROOM = { full = { 600, 1400, 2200 }, low = { 260, 420, 600 } } -- least, at the start, most
Painter.room = ROOM.full[2]
Painter.limit = PIECES.full[2] -- the same for the pieces of effects: a great scene wants 3,000, a tired device gets half

type Slot = {
	key: string, thing: any, x: number, y: number, z: number, r: number, g: number, b: number, a: number, away: boolean, colors: any?,
	extra: { any }?, -- the two ends of a ribbon
	mat: string?, -- what it is made of: Paint.body corrects its colour. Neon inside a screen needs that not
	pace: number?, -- how fast its particles fly, if not as usual
}
type Fields = {
	low: boolean, home: Instance?, own: boolean, lists: { [string]: { Slot } }, used: { [string]: number },
	free: { [string]: { Slot } }, origin: Vector3, scale: number,
}

-- ───────────── parts ─────────────
local MATERIAL: { [string]: Enum.Material } = {
	neon = Enum.Material.Neon, field = Enum.Material.ForceField, ice = Enum.Material.Ice, metal = Enum.Material.Metal, rust = Enum.Material.CorrodedMetal,
	stone = Enum.Material.Slate, marble = Enum.Material.Marble, brick = Enum.Material.Brick, sand = Enum.Material.Sand,
	wood = Enum.Material.Wood, cloth = Enum.Material.Fabric, leather = Enum.Material.Leather,
	-- the same with other grain: for serious creatures and broken ground
	basalt = Enum.Material.Basalt, rock = Enum.Material.Rock, slate = Enum.Material.Slate, lava = Enum.Material.CrackedLava, limestone = Enum.Material.Limestone,
	steel = Enum.Material.Metal, hide = Enum.Material.Leather, weave = Enum.Material.Fabric, bark = Enum.Material.Wood, glacier = Enum.Material.Glacier,
	granite = Enum.Material.Granite, snow = Enum.Material.Snow, mud = Enum.Material.Mud, concrete = Enum.Material.Concrete,
}
local SHINE: { [string]: number } = { metal = 0.16, foil = 0.28, glass = 0.08, ice = 0.1, marble = 0.06, rust = 0.05 }

function Painter.material(name: string): (Enum.Material, number)
	return MATERIAL[name] or Enum.Material.SmoothPlastic, SHINE[name] or 0
end

-- Roblox lamps shine at full strength out to about 70% of their range, so effects would burn out everything near them.
-- All lamps of one frame together never get brighter than this.
local LAMP, LAMPS = 0.085, 0.9
local lit, dimmer = 0, 1

local folder: Folder? = nil
function Painter.home(): Instance
	local f = folder
	if not f or not f.Parent then
		f = Instance.new("Folder")
		f.Name = "Painted"
		f.Parent = Workspace
		folder = f
	end
	return f :: Folder
end

-- shape: ball box cyl wedge corner
function Painter.part(shape: string, mat: string, shadow: boolean?): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.CastShadow = true, false, false, false, true, shadow == true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Material, p.Reflectance = Painter.material(mat)
	if shape == "cyl" then
		p.Shape = Enum.PartType.Cylinder
	elseif shape == "wedge" then
		p.Shape = Enum.PartType.Wedge
	elseif shape == "corner" then
		p.Shape = Enum.PartType.CornerWedge
	elseif shape == "ball" then
		if mat == "field" then
			p.Shape = Enum.PartType.Ball
		else
			-- a sphere mesh follows the part's size, so it can be an oval
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = p
		end
	end
	return p
end

-- ───────────── moving everything at once ─────────────
local movers: { BasePart }, places: { CFrame } = {}, {}
local count = 0
function Painter.put(part: BasePart, at: CFrame)
	count += 1
	movers[count] = part
	places[count] = at
end
local function flush()
	for i = #movers, count + 1, -1 do
		movers[i] = nil
		places[i] = nil
	end
	if count > 0 then
		Workspace:BulkMoveTo(movers, places, Enum.BulkMoveMode.FireCFrameChanged)
		count = 0
	end
end

-- ───────────── layers ─────────────
local Layer = {}
Layer.__index = Layer
export type Layer = typeof(setmetatable({} :: Fields, Layer))

local shared: { [string]: { Slot } } = {} -- parts nobody uses right now
local made = 0 -- pieces of effects that exist
local held = 0 -- and those on screen

-- keys are words made once, so drawing never builds strings
local KEYS: { [string]: { [string]: string } } = {}
local function keyOf(kind: string, mat: string): string
	local row = KEYS[kind]
	if not row then
		row = {}
		KEYS[kind] = row
	end
	local key = row[mat]
	if not key then
		key = kind .. " " .. mat
		row[mat] = key
	end
	return key
end

-- home: a WorldModel for models inside a screen. Leave it out for the world.
function Painter.layer(home: Instance?): Layer
	return setmetatable({
		low = Painter.low, home = home, own = home ~= nil, lists = {}, used = {}, free = if home then {} else shared, origin = Vector3.zero, scale = 1,
	} :: Fields, Layer)
end

-- The pile is full of other kinds: one of them makes room.
local function giveUp(): boolean
	for _, pile in shared do
		local spare = table.remove(pile)
		if spare then
			spare.thing:Destroy()
			for _, one in spare.extra or {} do
				one:Destroy()
			end
			made -= 1
			return true
		end
	end
	return false
end

-- pictures every Roblox player already has
local PARTICLES = "rbxasset://textures/particles/"
local PICTURE = {
	fire = PARTICLES .. "fire_main.dds", smoke = PARTICLES .. "smoke_main.dds", spark = PARTICLES .. "sparkles_main.dds",
	glow = PARTICLES .. "explosion01_implosion_main.dds", core = PARTICLES .. "explosion01_core_main.dds", ring = PARTICLES .. "explosion01_shockwave_main.dds",
}
local FACE = { camera = Enum.ParticleOrientation.FacingCamera, up = Enum.ParticleOrientation.FacingCameraWorldUp, fly = Enum.ParticleOrientation.VelocityParallel }

local function keys(list: { { number } }, scale: number): NumberSequence
	local out = {}
	for i, k in list do
		out[i] = NumberSequenceKeypoint.new(k[1], k[2] * scale, (k[3] or 0) * scale)
	end
	return NumberSequence.new(out)
end
local function colorKeys(list: { Color3 }): ColorSequence
	if #list == 1 then
		return ColorSequence.new(list[1])
	end
	local out = {}
	for i, c in list do
		out[i] = ColorSequenceKeypoint.new((i - 1) / (#list - 1), c)
	end
	return ColorSequence.new(out)
end

local function makeRibbon(look: string): (Instance, { Attachment })
	local beam = Instance.new("Beam")
	local light = look == "soft" or look == "hard"
	beam.FaceCamera, beam.LightInfluence, beam.Segments = true, 0, 10
	beam.LightEmission, beam.Brightness = if light then 1 else 0, if light then 2 else 1
	beam.Texture = if look == "soft" or look == "dark" then PICTURE.glow else ""
	beam.TextureMode, beam.TextureLength, beam.TextureSpeed = Enum.TextureMode.Stretch, 1, 0
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Parent, b.Parent = Workspace.Terrain, Workspace.Terrain
	beam.Attachment0, beam.Attachment1 = a, b
	beam.Parent = Painter.home()
	return beam, { a, b }
end

local function make(self: Layer, key: string, kind: string, mat: string): Slot
	local thing: any
	local stuff: string? = nil
	if kind == "ribbon" then
		local beam, ends = makeRibbon(mat)
		return { key = key, thing = beam, x = -1, y = -1, z = -1, r = -1, g = -1, b = -1, a = -1, away = true, extra = ends }
	elseif kind == "emit" then
		thing = Painter.part("box", "smooth")
		thing.Transparency = 1
		thing.Parent = Painter.home()
		return { key = key, thing = thing, x = -1, y = -1, z = -1, r = -1, g = -1, b = -1, a = -1, away = true }
	end
	if kind == "ring" or kind == "cone" then
		thing = Instance.new(if kind == "ring" then "CylinderHandleAdornment" else "ConeHandleAdornment")
		thing.Adornee = Workspace.Terrain
		thing.AlwaysOnTop = false
		thing.Parent = Painter.home()
	elseif kind == "sheet" then
		thing = Painter.part("box", "smooth")
		thing.Color = PAPER -- its back
		local face = Instance.new("SurfaceGui")
		face.Face, face.LightInfluence, face.Brightness, face.MaxDistance = Enum.NormalId.Front, 0, 1, 2000
		face.SizingMode, face.CanvasSize, face.ClipsDescendants = Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(64, 256), true
		face.Active, face.ResetOnSpawn = false, false
		local paint = Instance.new("Frame")
		paint.Size, paint.BorderSizePixel, paint.BackgroundColor3 = UDim2.fromScale(1, 1), 0, Color3.new(1, 1, 1)
		local run = Instance.new("UIGradient")
		run.Rotation = 90
		run.Parent = paint
		paint.Parent = face
		face.Parent = thing
		thing.Parent = Painter.home()
	elseif kind == "light" then
		thing = Instance.new("Attachment")
		local glow = Instance.new("PointLight")
		glow.Shadows = false
		glow.Parent = thing
		thing.Parent = Workspace.Terrain
	else
		thing = Painter.part(kind, mat)
		thing.Parent = self.home or Painter.home()
		stuff = if self.own and mat == "neon" then nil else mat
	end
	return { key = key, thing = thing, x = -1, y = -1, z = -1, r = -1, g = -1, b = -1, a = -1, away = true, mat = stuff }
end

local function take(self: Layer, kind: string, mat: string): Slot?
	local key = keyOf(kind, mat)
	local list = self.lists[key]
	if not list then
		list = {}
		self.lists[key] = list
		self.used[key] = 0
	end
	local n = self.used[key] + 1
	local slot = list[n]
	if not slot then
		if not self.own and held >= Painter.limit then
			Painter.missed += 1
			return nil
		end
		local free = self.free[key]
		local spare = free and table.remove(free)
		if spare then
			slot = spare
		else
			if not self.own then
				if made >= (if Painter.low then PIECES.low else PIECES.full)[3] * SPARE then
					giveUp()
				end
				made += 1
			end
			slot = make(self, key, kind, mat)
		end
		list[n] = slot
		if not self.own then
			held += 1
		end
	end
	self.used[key] = n
	return slot
end

local function hide(self: Layer, slot: Slot)
	if slot.away then
		return
	end
	slot.away = true
	local thing = slot.thing
	local pours = thing:FindFirstChildOfClass("ParticleEmitter")
	if pours then
		pours.Enabled = false -- what is in the air lives on where it is
		if slot.pace then
			slot.pace, pours.TimeScale = nil, 1
		end
	elseif thing:IsA("Beam") then
		thing.Enabled = false
	elseif thing:IsA("BasePart") then
		if self.own then
			thing.CFrame = HIDDEN
		else
			Painter.put(thing, HIDDEN)
		end
	elseif thing:IsA("Attachment") then
		(thing:FindFirstChildOfClass("PointLight") :: PointLight).Enabled = false
	else
		(thing :: any).Visible = false
	end
end

function Layer.open(self: Layer)
	self.low = Painter.low
	for key in self.used do
		self.used[key] = 0
	end
end

-- Whatever was not drawn this frame goes back to the pile.
function Layer.close(self: Layer)
	for key, list in self.lists do
		local n = self.used[key]
		for i = #list, n + 1, -1 do
			local slot = list[i]
			hide(self, slot)
			list[i] = nil
			if not self.own then
				held -= 1
			end
			local free = self.free[key]
			if not free then
				free = {}
				self.free[key] = free
			end
			table.insert(free, slot)
		end
	end
end

function Layer.clear(self: Layer)
	self:open()
	self:close()
end

-- small differences are not worth telling the engine about
local function tint(slot: Slot, color: Color3, alpha: number)
	local r, g, b = color.R, color.G, color.B
	local thing = slot.thing
	if math.abs(r - slot.r) + math.abs(g - slot.g) + math.abs(b - slot.b) > 0.02 then
		slot.r, slot.g, slot.b = r, g, b
		thing.Color = if slot.mat then Paint.body(color, slot.mat) else color
	end
	local a = math.floor(alpha * 24 + 0.5) / 24
	if a ~= slot.a then
		slot.a = a
		thing.Transparency = 1 - a
	end
end
local function near(new: number, old: number): boolean
	return math.abs(new - old) <= old * 0.025 + 0.003
end
local function sized(slot: Slot, x: number, y: number, z: number)
	if not (near(x, slot.x) and near(y, slot.y) and near(z, slot.z)) then
		slot.x, slot.y, slot.z = x, y, z
		slot.thing.Size = Vector3.new(math.max(x, 0.02), math.max(y, 0.02), math.max(z, 0.02))
	end
end
local function place(self: Layer, slot: Slot, at: CFrame)
	slot.away = false
	local cf = at
	if self.scale ~= 1 then
		cf = at.Rotation + self.origin + (at.Position - self.origin) * self.scale
	end
	if self.own then
		slot.thing.CFrame = cf
	else
		Painter.put(slot.thing, cf)
	end
end

function Layer.shape(self: Layer, kind: string, cf: CFrame, size: Vector3, color: Color3, alpha: number, mat: string)
	local slot = take(self, kind, mat)
	if not slot then
		return
	end
	local s = self.scale
	if kind == "ball" and mat == "field" then
		local d = (size.X + size.Y + size.Z) / 3 * s
		sized(slot, d, d, d)
	else
		sized(slot, size.X * s, size.Y * s, size.Z * s)
	end
	tint(slot, color, alpha)
	place(self, slot, cf)
end

function Layer.post(self: Layer, cf: CFrame, width: number, height: number, color: Color3, alpha: number, mat: string)
	local slot = take(self, "cyl", mat)
	if slot then
		local s = self.scale
		sized(slot, height * s, width * s, width * s)
		tint(slot, color, alpha)
		place(self, slot, cf * LAY)
	end
end

-- drawings that need no part: colours stay flat and bright, and they can change every frame for free
local function adorn(self: Layer, slot: Slot, at: CFrame, color: Color3, alpha: number)
	local thing = slot.thing
	if slot.away then
		slot.away = false
		thing.Visible = true
	end
	if self.scale ~= 1 then
		at = at.Rotation + self.origin + (at.Position - self.origin) * self.scale
	end
	thing.CFrame = at
	local r, g, b = color.R, color.G, color.B
	if math.abs(r - slot.r) + math.abs(g - slot.g) + math.abs(b - slot.b) > 0.02 then
		slot.r, slot.g, slot.b = r, g, b
		thing.Color3 = color
	end
	local a = math.floor(alpha * 24 + 0.5) / 24
	if a ~= slot.a then
		slot.a = a
		thing.Transparency = 1 - a
	end
end

function Layer.cone(self: Layer, cf: CFrame, radius: number, height: number, color: Color3, alpha: number)
	if self.own then
		-- a screen shows no drawings, so a cone becomes three slices
		for i = 0, 2 do
			self:post(cf * CFrame.new(0, height * (i + 0.5) / 3, 0), radius * 2 * (1 - (i + 0.4) / 3), height / 3, color, alpha, "neon")
		end
		return
	end
	local slot = take(self, "cone", "flat")
	if slot then
		local s = self.scale
		local thing = slot.thing
		thing.Radius, thing.Height = radius * s, height * s
		adorn(self, slot, cf * STAND, color, alpha)
	end
end

-- a flat triangle with its corner at cf's origin, both sides `reach` long, turned `half` to each side of the front
local function slice(self: Layer, cf: CFrame, reach: number, half: number, color: Color3, alpha: number, mat: string)
	local long, wide = reach * math.cos(half), reach * math.sin(half)
	for side = -1, 1, 2 do
		local slot = take(self, "wedge", mat)
		if not slot then
			return
		end
		-- a wedge is tall at its back (+z) and slopes down to nothing at its front: laid on its side it fills one half
		local s = self.scale
		sized(slot, FLAT, wide * s, long * s)
		tint(slot, color, alpha)
		place(self, slot, cf * CFrame.new(side * wide / 2, 0, -long / 2) * CFrame.fromMatrix(Vector3.zero, Vector3.new(0, side, 0), Vector3.new(side, 0, 0), Vector3.new(0, 0, -1)))
	end
end

function Layer.ring(self: Layer, cf: CFrame, radius: number, inner: number, color: Color3, alpha: number, arc: number)
	if arc < 359 and inner < 0.02 then
		-- a slice of a disc: floor warnings must be exact, so it is built from triangles
		local n = math.max(1, math.ceil(arc / (if self.low then 30 else 20)))
		local step = math.rad(arc) / n
		for i = 1, n do
			slice(self, cf * CFrame.Angles(0, math.rad(arc) / 2 - (i - 0.5) * step, 0), radius / math.cos(step / 2), step / 2, color, alpha, "neon")
		end
		return
	end
	if self.own or arc < 200 then
		local width = radius * (1 - inner)
		local n = math.clamp(math.ceil(arc / (if self.low then 24 else 14)), 3, 30)
		local step = math.rad(arc) / n
		local middle = radius - width / 2
		local size = Vector3.new(2 * radius * math.tan(step / 2) * 1.03, FLAT, width)
		for i = 1, n do
			self:shape("box", cf * CFrame.Angles(0, math.rad(arc) / 2 - (i - 0.5) * step, 0) * CFrame.new(0, 0, -middle), size, color, alpha, "neon")
		end
		return
	end
	local slot = take(self, "ring", "flat")
	if slot then
		local thing = slot.thing
		local s = self.scale
		thing.Radius, thing.InnerRadius, thing.Height = radius * s, radius * inner * s, FLAT
		thing.Angle = math.min(arc, 360)
		adorn(self, slot, cf * CFrame.Angles(0, math.rad(90 + arc / 2), 0) * STAND, color, alpha)
	end
end

-- the colours of a sheet from `low` to `high`, as Roblox wants them: from top to bottom
local whole: { [any]: ColorSequence } = setmetatable({}, { __mode = "k" }) :: any
local function run(colors: { Color3 }, low: number, high: number): ColorSequence
	local n = #colors
	if n == 1 then
		return ColorSequence.new(colors[1])
	end
	local function at(y: number): Color3
		local x = math.clamp(y, 0, 1) * (n - 1)
		local i = math.min(math.floor(x), n - 2)
		return colors[i + 1]:Lerp(colors[i + 2], x - i)
	end
	local keys = { ColorSequenceKeypoint.new(0, at(high)) }
	for i = n - 2, 1, -1 do
		local y = i / (n - 1)
		if y < high - 0.004 and y > low + 0.004 then
			table.insert(keys, ColorSequenceKeypoint.new((high - y) / (high - low), colors[i + 1]))
		end
	end
	table.insert(keys, ColorSequenceKeypoint.new(1, at(low)))
	return ColorSequence.new(keys)
end

function Layer.sheet(self: Layer, cf: CFrame, width: number, height: number, colors: { Color3 }, alpha: number, low: number, high: number)
	if self.own then
		return
	end
	local slot = take(self, "sheet", "paper")
	if not slot then
		return
	end
	local s = self.scale
	sized(slot, width * s, height * (high - low) * s, 0.2)
	local a = math.floor(alpha * 24 + 0.5) / 24
	local paint = slot.thing.SurfaceGui.Frame
	if a ~= slot.a then
		slot.a = a
		slot.thing.Transparency, paint.BackgroundTransparency = 1 - a, 1 - a
	end
	local full = low <= 0 and high >= 1
	if not full or slot.colors ~= colors then
		local seq = if full then whole[colors] else run(colors, low, high)
		if full and not seq then
			seq = run(colors, 0, 1)
			whole[colors] = seq
		end
		paint.UIGradient.Color = seq
		slot.colors = if full then colors else nil
	end
	place(self, slot, cf * CFrame.new(0, height * ((low + high) / 2 - 0.5), 0))
end

function Layer.light(self: Layer, at: Vector3, color: Color3, range: number, power: number)
	if self.own or self.low then
		return
	end
	local slot = take(self, "light", "glow")
	if slot then
		local spot = slot.thing :: Attachment
		local glow = spot:FindFirstChildOfClass("PointLight") :: PointLight
		if slot.away then
			slot.away = false
			glow.Enabled = true
		end
		spot.WorldPosition = if self.scale ~= 1 then self.origin + (at - self.origin) * self.scale else at
		lit += power
		glow.Color, glow.Range, glow.Brightness = color, math.min(range * self.scale, 60), power * LAMP * dimmer
	end
end

-- ───────────── ribbons and particles ─────────────
local runs: { [any]: ColorSequence } = setmetatable({}, { __mode = "k" }) :: any
local fades: { [any]: { NumberSequence } } = setmetatable({}, { __mode = "k" }) :: any
local function runOf(colors: { Color3 }): ColorSequence
	local seq = runs[colors]
	if not seq then
		seq = colorKeys(colors)
		runs[colors] = seq
	end
	return seq
end
local STEPS = 16 -- how finely a ribbon fades

function Layer.ribbon(self: Layer, a: Vector3, bend1: Vector3, bend2: Vector3, b: Vector3, w0: number, w1: number, colors: { Color3 }, fade: { number }, alpha: number, look: string)
	if self.own then
		return
	end
	local step = math.ceil(alpha * STEPS)
	local slot = take(self, "ribbon", look)
	if not slot or step < 1 then
		return
	end
	local beam, ends = slot.thing :: Beam, slot.extra :: { Attachment }
	local s, o = self.scale, self.origin
	if s ~= 1 then
		a, bend1, bend2, b = o + (a - o) * s, o + (bend1 - o) * s, o + (bend2 - o) * s, o + (b - o) * s
	end
	for i = 1, 2 do
		local from, to = if i == 1 then a else bend2, if i == 1 then bend1 else b
		local way = to - from
		if way.Magnitude < 0.01 then
			way = b - a
		end
		local x = way.Unit
		local up = if math.abs(x.Y) > 0.95 then Vector3.new(0, 0, 1) else Vector3.new(0, 1, 0)
		local z = x:Cross(up).Unit
		ends[i].CFrame = CFrame.fromMatrix(if i == 1 then a else b, x, z:Cross(x), z)
	end
	beam.CurveSize0, beam.CurveSize1 = (bend1 - a).Magnitude, (b - bend2).Magnitude
	if not (near(w0 * s, slot.x) and near(w1 * s, slot.y)) then
		slot.x, slot.y = w0 * s, w1 * s
		beam.Width0, beam.Width1 = slot.x, slot.y
	end
	if slot.colors ~= colors then
		slot.colors = colors
		beam.Color = runOf(colors)
	end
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
	if (slot :: any).fade ~= list or slot.a ~= step then
		(slot :: any).fade, slot.a = list, step
		beam.Transparency = list[step]
	end
	if slot.away then
		slot.away = false
		beam.Enabled = true
	end
end

-- the same fire in nearly the same size shares its emitters
local names: { [string]: { [number]: { [any]: string } } } = {}
local count2 = 0
local function nameOf(kind: string, size: number, colors: any): string
	local a = names[kind]
	if not a then
		a = {}
		names[kind] = a
	end
	local b = a[size]
	if not b then
		b = setmetatable({}, { __mode = "k" }) :: any
		a[size] = b
	end
	local name = b[colors]
	if not name then
		count2 += 1
		name = `{kind} {size} {count2}`
		b[colors] = name
	end
	return name
end

function Layer.emit(self: Layer, kind: string, at: CFrame, size: Vector3, scale: number, amount: number, colors: { Color3 }?)
	local k = Emits[kind]
	if self.own or not k then
		return
	end
	local tint = colors or k.colors
	local grade = math.round(math.log(math.max(scale * self.scale, 0.05)) / 0.2) -- steps of about a fifth
	local slot = take(self, "emit", nameOf(kind, grade, tint))
	if not slot then
		return
	end
	local part = slot.thing :: Part
	local pours = part:FindFirstChildOfClass("ParticleEmitter") :: ParticleEmitter?
	if not pours then
		local big = math.exp(grade * 0.2)
		local e = Instance.new("ParticleEmitter")
		e.Texture = (PICTURE :: any)[k.tex]
		e.LightEmission, e.LightInfluence, e.Brightness = k.glow, k.lit or 0, k.bright or 1
		e.Lifetime = NumberRange.new(k.life[1], k.life[2])
		e.Speed = NumberRange.new(k.speed[1] * big, k.speed[2] * big)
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
		e.Orientation = (FACE :: any)[k.face or "camera"]
		e.EmissionDirection = Enum.NormalId.Top
		e.Color = runOf(tint)
		local solid = {}
		for i, v in k.fade do
			solid[i] = NumberSequenceKeypoint.new(v[1], 1 - v[2])
		end
		e.Transparency = NumberSequence.new(solid)
		e.ZOffset = (k.near or 0) * big
		e.Enabled = false
		e.Parent = part
		pours = e
	end
	local e = pours :: ParticleEmitter
	local rate = math.min(k.rate * amount * (if self.low then 0.5 else 1), 400)
	if not near(rate, slot.a) then
		slot.a = rate
		e.Rate = rate
	end
	if (slot.pace or 1) ~= Tempo.rate then -- while the first fight stands still, its sparks do too
		slot.pace, e.TimeScale = Tempo.rate, Tempo.rate
	end
	sized(slot, size.X * self.scale, size.Y * self.scale, size.Z * self.scale)
	local fresh = slot.away
	place(self, slot, at)
	-- it opens one frame after it was put there, so nothing comes out where it was before
	if not fresh and not e.Enabled then
		e.Enabled = true
	end
end

-- a drawing tool for this layer
function Layer.draw(self: Layer): DrawModule.Draw
	return DrawModule.new(self :: any)
end

-- ───────────── the frame loop ─────────────
type Step = { order: number, run: (number, CFrame) -> () }
local steps: { Step } = {}
local running = false
local Screen: any = nil

local frames = 0
local late = 0 -- seconds the picture has fallen behind in a hit-stop. It catches up a little faster than time runs
local passed: number? = nil

-- How much time goes by in the picture during this frame: less in a hit-stop or in slow motion.
function Painter.pass(dt: number): number
	if passed then
		return passed
	end
	local speed: number = 1
	if Painter.steady then
		late = 0
	elseif Screen and Screen.speed then
		speed = (Screen :: any).speed()
	end
	local real = math.min(dt, 0.25) * Tempo.rate
	local pass = real * speed
	if speed < 1 then
		late = math.min(late + real - pass, 0.2)
	else
		local catch = math.min(late, real * 0.35)
		late -= catch
		pass += catch
	end
	passed = pass
	return pass
end

-- of: least, at the start, most. speed: pictures a second.
local function follow(now: number, of: { number }, speed: number): number
	if speed < 45 then
		return math.max(of[1], now * 0.8)
	elseif speed > 55 then
		return math.min(of[3], now * 1.06)
	end
	return now
end

local since, pictures, wasLow = 0, 0, false
local function measure(dt: number)
	local room = if Painter.low then ROOM.low else ROOM.full
	local pieces = if Painter.low then PIECES.low else PIECES.full
	if Painter.low ~= wasLow then
		wasLow = Painter.low
		Painter.room, Painter.limit, since, pictures = room[2], pieces[2], 0, 0
	end
	since += dt
	pictures += 1
	if since >= 1 then
		local speed = pictures / since
		since, pictures = 0, 0
		Painter.room, Painter.limit = follow(Painter.room, room, speed), follow(Painter.limit, pieces, speed)
	end
end

local said: { [any]: boolean } = {}
local function frame(dt: number)
	local pass = Painter.pass(dt)
	passed = nil
	Painter.real = math.min(dt, 0.25)
	measure(dt)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	dimmer = if lit * LAMP > LAMPS then LAMPS / (lit * LAMP) else 1 -- from the frame before
	lit = 0
	frames += 1
	if frames % 40 == 1 and Screen and Screen.low then
		Painter.low = (Screen :: any).low()
	end
	local eye = camera.CFrame
	for _, step in steps do
		local ok, why = pcall(step.run, pass, eye)
		if not ok and not said[step] then
			said[step] = true
			warn(`[Blank Page Nights] drawing stopped for a frame: {why}`)
		end
	end
	flush()
end

-- Runs fn(dt, camera) every frame. Smaller order first. dt is slowed by hit-stops.
function Painter.each(order: number, fn: (number, CFrame) -> ())
	table.insert(steps, { order = order, run = fn })
	table.sort(steps, function(a: Step, b: Step)
		return a.order < b.order
	end)
	if not running then
		running = true
		local controllers = script.Parent
		Screen = Try.load(controllers, "Screen")
		RunService:BindToRenderStep("Painter", Enum.RenderPriority.Last.Value, frame)
	end
end

-- How many pieces of effects exist, and how many of them are on screen.
function Painter.count(): (number, number)
	return made, held
end

return Painter
