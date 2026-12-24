--!strict
-- Puts on screen what Kit.Draw asks for: plain parts that are used again and again, never made and destroyed.
-- Everything that draws gets a layer of its own. Each frame: layer:open(), draw, layer:close().
-- Painter also runs the one frame loop that models, effects and cutscenes share, and moves all their parts in one go.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local DrawModule = require(Shared.Kit.Draw)
local Try = require(Shared.Util.Try)

local Painter = {}

local HIDDEN = CFrame.new(0, 9000, 0) -- where unused parts wait
local LIMIT = { full = 1100, low = 420 } -- most pieces on screen at once
local LAY = CFrame.Angles(0, 0, math.rad(90)) -- Roblox cylinders lie along x
local STAND = CFrame.Angles(math.rad(90), 0, 0) -- drawn rings and cones point along -z
local FLAT = 0.06
local PAPER = Color3.fromHex("E9DDC2") -- the back of a painted sheet

Painter.low = false -- weak phone, or the light effects setting

type Slot = {
	key: string, thing: any, x: number, y: number, z: number, r: number, g: number, b: number, a: number, away: boolean, colors: any?,
}
type Fields = {
	low: boolean, home: Instance?, own: boolean, lists: { [string]: { Slot } }, used: { [string]: number },
	free: { [string]: { Slot } }, origin: Vector3, scale: number,
}

-- ───────────── parts ─────────────
local MATERIAL: { [string]: Enum.Material } = {
	neon = Enum.Material.Neon, field = Enum.Material.ForceField, ice = Enum.Material.SmoothPlastic, metal = Enum.Material.SmoothPlastic,
}
local SHINE: { [string]: number } = { metal = 0.16, foil = 0.28, glass = 0.08, ice = 0.1 }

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

-- shape: ball box cyl wedge
function Painter.part(shape: string, mat: string, shadow: boolean?): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.CastShadow = true, false, false, false, true, shadow == true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Material, p.Reflectance = Painter.material(mat)
	if shape == "cyl" then
		p.Shape = Enum.PartType.Cylinder
	elseif shape == "wedge" then
		p.Shape = Enum.PartType.Wedge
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
local made = 0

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
			made -= 1
			return true
		end
	end
	return false
end

local function make(self: Layer, key: string, kind: string, mat: string): Slot
	local thing: any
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
	end
	return { key = key, thing = thing, x = -1, y = -1, z = -1, r = -1, g = -1, b = -1, a = -1, away = true }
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
		local free = self.free[key]
		local spare = free and table.remove(free)
		if spare then
			slot = spare
		else
			if not self.own then
				if made >= (if Painter.low then LIMIT.low else LIMIT.full) and not giveUp() then
					return nil
				end
				made += 1
			end
			slot = make(self, key, kind, mat)
		end
		list[n] = slot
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
	if thing:IsA("BasePart") then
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
		thing.Color = color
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
	if Screen and Screen.speed then
		speed = (Screen :: any).speed()
	end
	local real = math.min(dt, 0.25)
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

local said: { [any]: boolean } = {}
local function frame(dt: number)
	local pass = Painter.pass(dt)
	passed = nil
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

-- How many pieces exist, for the test overlay.
function Painter.count(): number
	return made
end

return Painter
