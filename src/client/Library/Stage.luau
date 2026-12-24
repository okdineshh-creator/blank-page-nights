--!strict
-- The stage in the game: builds the library far above the world, moves it as the show asks (it is the show's "Hand"),
-- and takes over camera and light while it plays. close() puts everything back exactly as it was.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Theme = require(ReplicatedStorage.Shared.Theme)
local Canvas = require(script.Parent.Canvas)
local Set = require(script.Parent.Set)
local Show = require(script.Parent.Show)
local Wins = require(script.Parent.Wins)

type Sheet = Kit.Sheet
type Canvas = Canvas.Canvas
type Rigid = { root: BasePart, coats: { [string]: { BasePart } }, plain: { [string]: Color3 }, mats: { [BasePart]: Enum.Material }, paint: string, themes: { [string]: Set.Paint }, away: boolean }
type Limb = { part: BasePart, bone: number, offset: CFrame, shape: any, color: Color3, blank: Color3, seen: boolean }
type Body = { sheet: Sheet, limbs: { Limb }, model: Model, line: Highlight?, away: boolean }
-- somebody on stage: the winner, or the grimoire that came with a devil
type Actor = {
	body: Body,
	pose: any,
	kind: string,
	zoom: Canvas.Zoom, -- the model and its aura may be shown larger than life
	near: Kit.Draw, -- draws through the zoom
	root: CFrame?,
	colour: number,
	power: number,
	shade: Color3?,
}

-- In Roblox welded parts follow their block at once. A machine without welds, like the one that films the whole loop, sets
-- this on Workspace, and they are carried one by one
local CARRY = Workspace:GetAttribute("CarryWelds") == true
-- Tuning for the real engine in one place. Change these after the first look in Studio, not the show.
local TUNE = { sun = 1.15, ambient = 1, bloom = 0.7, bloomSize = 26, bloomFrom = 1.35 }

local ORIGIN = Vector3.new(0, 3000, 0)
local HIDE = Canvas.Away
local LIE = Canvas.Lie
local LIGHTS = { "Ambient", "OutdoorAmbient", "Brightness", "ColorShift_Top", "ColorShift_Bottom", "ClockTime", "GeographicLatitude", "FogStart", "FogEnd", "FogColor", "ExposureCompensation", "EnvironmentDiffuseScale", "EnvironmentSpecularScale" }

local Stage = {}
Stage.__index = Stage

export type Stage = typeof(setmetatable(
	{} :: {
		low: boolean,
		detail: number,
		folder: Folder,
		canvas: Canvas,
		draw: Kit.Draw,
		ready: boolean,
		building: boolean,
		broken: string?, -- why the set could not be built
		open: boolean,
		budget: number, -- seconds of building per frame
		rings: { Rigid },
		pieces: { [string]: Rigid },
		bottle: Body?,
		winner: Actor?,
		extra: Actor?,
		walls: { BasePart },
		undo: { () -> () },
		grade: ColorCorrectionEffect?,
		glow: BloomEffect?,
		shaking: number,
		shake: boolean, -- the player's setting
		calm: boolean,
		flash: { color: Color3, alpha: number, at: number }?,
		flashes: { number }, -- when the last ones were
		onCue: ((kind: string, a: any, b: any, c: any) -> ())?, -- sounds and screen effects
	},
	Stage
))

function Stage.new(low: boolean, detail: number): Stage
	local folder = Instance.new("Folder")
	folder.Name = "EndlessLibrary"
	local canvas = Canvas.new(folder, ORIGIN, low)
	return setmetatable({
		low = low, detail = detail, folder = folder, canvas = canvas, draw = Kit.Draw.new(canvas :: any), ready = false, building = false, broken = nil, open = false, budget = 0.002,
		rings = {}, pieces = {}, bottle = nil, winner = nil, extra = nil, walls = {}, undo = {},
		grade = nil, glow = nil, shaking = 0, shake = true, calm = false, flash = nil, flashes = {}, onCue = nil,
	}, Stage) :: any
end

-- ───────────────────────── building ─────────────────────────
local mark = 0
local function breathe(self: Stage)
	if os.clock() - mark > self.budget then
		task.wait()
		mark = os.clock()
	end
end

local function places(sheet: Sheet): { CFrame }
	local world: { CFrame } = {}
	for i, rest in sheet.rest do
		world[i] = if sheet.parent[i] == 0 then rest else world[sheet.parent[i]] * rest
	end
	return world
end

local function dress(part: BasePart, shape: any, color: Color3)
	part.Size = if shape.kind == "cyl" then Vector3.new(shape.size.Y, shape.size.X, shape.size.Z) else shape.size
	part.Color = if shape.mat == "neon" then Canvas.shine(color) else color
	part.Transparency = 1 - shape.a
end

-- a piece that moves as one: every part is welded to a single anchored block
local function rigid(self: Stage, name: string, sheet: Sheet, themes: { [string]: Set.Paint }?, shadow: boolean): Rigid
	local model = Instance.new("Model")
	model.Name = name
	local root = Canvas.part("box", "smooth")
	root.Name = "Root"
	root.Size = Vector3.new(1, 1, 1)
	root.Transparency = 1
	root.CFrame = HIDE + ORIGIN
	root.Parent = model
	local piece: Rigid = { root = root, coats = {}, plain = {}, mats = {}, paint = "", themes = themes or {}, away = true }
	local world = places(sheet)
	for _, s in sheet.shapes do
		if s.d <= self.detail then
			local color = sheet.colors[s.color] or Color3.fromHex(s.color)
			local part = Canvas.part(s.kind, s.mat)
			dress(part, s, color)
			part.CastShadow = shadow and s.shadow and s.mat ~= "neon"
			local offset = world[s.bone] * s.offset
			if s.kind == "cyl" then
				offset *= LIE
			end
			part.CFrame = root.CFrame * offset
			part.Massless = true
			local weld = Instance.new("Weld")
			weld.Part0, weld.Part1, weld.C0 = root, part, offset
			weld.Parent = part
			part.Parent = model
			part.Anchored = false
			if themes then
				local coat = piece.coats[s.color]
				if not coat then
					coat = {}
					piece.coats[s.color] = coat
					piece.plain[s.color] = color
				end
				table.insert(coat, part)
				piece.mats[part] = part.Material
			end
			breathe(self)
		end
	end
	model.Parent = self.folder
	return piece
end

local function paint(piece: Rigid, name: string?)
	local theme = piece.themes[name or ""]
	if piece.paint == name or (not theme and piece.paint == "") then
		return
	end
	piece.paint = if theme then name :: string else ""
	for color, parts in piece.coats do
		local coat = theme and theme[color]
		local c = if coat then coat.color else piece.plain[color]
		local lit = Canvas.shine(c)
		for _, part in parts do
			local mat = if coat and coat.neon then Enum.Material.Neon else piece.mats[part]
			local own = if mat == Enum.Material.Neon then lit else c
			if part.Color == own and part.Material == mat then
				break -- already wears it, and so do the others
			end
			part.Color = own
			part.Material = mat
		end
	end
end

local function put(piece: Rigid, cf: CFrame?)
	if not cf and piece.away then
		return
	end
	piece.away = cf == nil
	local root = piece.root
	local at = (cf or HIDE) + ORIGIN
	if root.CFrame == at then
		return
	end
	root.CFrame = at
	if CARRY then
		for _, part in (root.Parent :: Instance):GetChildren() do
			local weld = part:FindFirstChildOfClass("Weld")
			if weld then
				(part :: BasePart).CFrame = at * weld.C0
			end
		end
	end
end

-- something with bones: the vessel, and whoever climbs out
local function body(self: Stage, name: string, sheet: Sheet, detail: number, scale: number): Body
	local model = Instance.new("Model")
	model.Name = name
	local limbs: { Limb } = {}
	for _, s in sheet.shapes do
		if s.d <= detail then
			local color = sheet.colors[s.color] or Color3.fromHex(s.color)
			local part = Canvas.part(s.kind, s.mat)
			dress(part, s, color)
			if s.kind == "cone" then
				part.Size = Vector3.new(s.size.X * 1.7, s.size.Y * 1.15, s.size.Z * 1.7)
			end
			if scale ~= 1 then
				part.Size *= scale
			end
			part.CastShadow = s.shadow and s.mat ~= "neon"
			part.CFrame = HIDE + ORIGIN
			part.Parent = model
			local offset = if s.kind == "cyl" then s.offset * LIE elseif s.kind == "cone" then s.offset * CFrame.new(0, s.size.Y * 0.4, 0) else s.offset
			if scale ~= 1 then
				offset += offset.Position * (scale - 1)
			end
			local blank = sheet.blank[s.color] or Kit.Sheet.drain(color)
			table.insert(limbs, { part = part, bone = s.bone, offset = offset, shape = s, color = color, blank = if s.mat == "neon" then color else blank, seen = true })
			breathe(self)
		end
	end
	local line: Highlight? = nil
	if not self.low then
		local h = Instance.new("Highlight")
		h.FillTransparency = 1
		h.OutlineColor = Theme.Color.ink
		h.OutlineTransparency = 0.1
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Adornee = model
		h.Parent = model
		line = h
	end
	model.Parent = self.folder
	return { sheet = sheet, limbs = limbs, model = model, line = line, away = true }
end

local function build(self: Stage)
	mark = os.clock()
	local count = if self.low then Show.RingsLow else Show.Rings
	for i = 1, count do
		local far = math.abs(i - (count + 1) / 2) > (if self.low then 1 else 2)
		self.rings[i] = rigid(self, "Shelves" .. i, Set.ring(i, far), Set.Paints, false)
	end
	self.pieces.desk = rigid(self, "Desk", Set.desk(), nil, true)
	self.pieces.hall = rigid(self, "Hall", Set.hall(), nil, true)
	self.pieces.book = rigid(self, "Book", Set.book(false), nil, true)
	self.pieces.altar = rigid(self, "Altar", Set.book(true), Set.BookPaints, true)
	self.pieces.bright = rigid(self, "Bright", Set.bright(), nil, false)
	self.pieces.burning = rigid(self, "Burning", Set.burning(), Set.BurnPaints, false)
	self.pieces.forge = rigid(self, "Forge", Set.forge(), Set.ForgePaints, true)
	self.pieces.hammer = rigid(self, "Hammer", Set.hammer(), nil, true)
	self.pieces.ledge = rigid(self, "Ledge", Set.ledge(), nil, true)
	self.pieces.core = rigid(self, "Core", Set.core(), nil, true)
	self.pieces.tearup = rigid(self, "TearUp", Set.tear(true), nil, false)
	self.pieces.teardown = rigid(self, "TearDown", Set.tear(false), nil, false)
	self.bottle = body(self, "Vessel", Set.vessel(), self.detail, 1)
	-- a plain box around it all, so sky and weather outside never show through a gap
	local high = count * Set.Tall / 2 + 14
	for i = 0, 3 do
		local wall = Canvas.part("box", "neon")
		wall.Size = Vector3.new(190, high * 2, 2)
		wall.CFrame = CFrame.new(ORIGIN) * CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(0, 0, -95)
		wall.Parent = self.folder
		table.insert(self.walls, wall)
	end
	for _, side in { -1, 1 } do
		local cap = Canvas.part("box", "neon")
		cap.Size = Vector3.new(192, 2, 192)
		cap.CFrame = CFrame.new(ORIGIN + Vector3.new(0, side * high, 0))
		cap.Parent = self.folder
		table.insert(self.walls, cap)
	end
end

-- Builds the whole set, a little every frame. Safe to call again; the second call waits for the first.
function Stage.prepare(self: Stage)
	if not self.building then
		self.building = true
		local ok, why = pcall(build, self)
		if ok then
			self.ready = true
		else
			self.broken = tostring(why)
		end
	end
	while not self.ready do
		if self.broken then
			error("the set could not be built: " .. self.broken)
		end
		task.wait()
	end
end

local function actor(self: Stage, name: string, win: Wins.Win, detail: number): Actor
	local sheet = Wins.sheet(win)
	local zoom = Canvas.zoom(self.canvas)
	zoom.k = win.scale
	local pose = Kit.Pose.new(sheet)
	pose:play("idle", { fade = 0 })
	Wins.clip(win.kind, "arrive", sheet) -- worked out now, so that nothing stutters at the big moment
	return { body = body(self, name, sheet, detail, win.scale), pose = pose, kind = win.kind, zoom = zoom, near = Kit.Draw.new(zoom :: any), root = nil, colour = 0, power = 0, shade = nil }
end
local function dismiss(self: Stage)
	for _, someone in { self.winner, self.extra } :: { any } do
		someone.body.model:Destroy()
	end
	self.winner, self.extra = nil, nil
end

-- the models of this show, still without colour
function Stage.cast(self: Stage, win: Wins.Win, gift: Wins.Win?)
	dismiss(self)
	local keep = self.budget
	self.budget = 0.006
	-- a weak phone shows two at once without their smallest parts
	local detail = if not self.low then 3 elseif gift then 1 else 2
	self.winner = actor(self, "Winner", win, detail)
	self.extra = if gift then actor(self, "Gift", gift, detail) else nil
	self.budget = keep
end

-- ───────────────────────── what the show calls ─────────────────────────
function Stage.ring(self: Stage, i: number, cf: CFrame, coat: string)
	local ring = self.rings[i]
	put(ring, cf)
	paint(ring, coat)
end

function Stage.piece(self: Stage, name: string, cf: CFrame?, coat: string?)
	local piece = self.pieces[name]
	put(piece, cf)
	if cf then
		paint(piece, coat)
	end
end

local function clear(self: Stage, b: Body)
	if not b.away then
		b.away = true
		for _, limb in b.limbs do
			self.canvas:move(limb.part, HIDE)
		end
	end
end

function Stage.vessel(self: Stage, root: CFrame?, bones: { [string]: CFrame })
	local bottle = self.bottle :: Body
	if not root then
		clear(self, bottle)
		return
	end
	bottle.away = false
	local sheet = bottle.sheet
	local world: { CFrame } = {}
	for i, rest in sheet.rest do
		local own = bones[sheet.names[i]]
		local from = if sheet.parent[i] == 0 then root else world[sheet.parent[i]]
		world[i] = if own then from * rest * own else from * rest
	end
	for _, limb in bottle.limbs do
		self.canvas:move(limb.part, world[limb.bone] * limb.offset)
	end
end

local function act(someone: Actor?, root: CFrame?, colour: number, power: number, shade: Color3?)
	if not someone then
		return
	end
	someone.root, someone.power = root, power
	if colour ~= someone.colour or shade ~= someone.shade then
		someone.colour, someone.shade = colour, shade
		for _, limb in someone.body.limbs do
			if limb.shape.mat ~= "neon" and (shade or limb.blank ~= limb.color) then
				limb.part.Color = (shade or limb.blank):Lerp(limb.color, colour)
			end
		end
	end
end
function Stage.creature(self: Stage, root: CFrame?, colour: number, power: number, shade: Color3?)
	act(self.winner, root, colour, power, shade)
end
function Stage.gift(self: Stage, root: CFrame?, colour: number, power: number)
	act(self.extra, root, colour, power)
end

local function perform(someone: Actor?, moment: string)
	if not someone then
		return
	end
	local pose = someone.pose
	local clip, from = Wins.clip(someone.kind, moment, pose.sheet)
	if not clip then
		return
	elseif moment == "climb" then
		pose:play("idle", { fade = 0 })
		pose:play(clip, { fade = 0 })
	elseif moment == "joy" or moment == "calm" then
		pose:play(clip, { fade = 0.2 })
	else
		pose:play("idle", { fade = 0.12 })
		if not pose:play(clip, { fade = 0.12, from = from }) then
			pose:play("happy", { fade = 0.12 })
		end
	end
end

function Stage.cue(self: Stage, kind: string, a: any, b: any, c: any)
	if kind == "clip" then
		perform(self.winner, a)
	elseif kind == "giftclip" then
		perform(self.extra, a)
	elseif kind == "shake" then
		self.shaking = math.max(self.shaking, a)
	elseif kind == "flash" then
		-- never more than three in one second, whatever the show asks for
		local now, times = os.clock(), self.flashes
		while times[1] and now - times[1] > 1 do
			table.remove(times, 1)
		end
		if #times < 3 then
			table.insert(times, now)
			self.flash = { color = a, alpha = b, at = now }
		end
	end
	if self.onCue then
		self.onCue(kind, a, b, c)
	end
end

-- ───────────────────────── light ─────────────────────────
-- turns the sun until it shines over the camera's left shoulder, whatever the place's own settings are
local function aimSun()
	local want = Vector3.new(-30, 64, -52).Unit
	local best, worst, clock, lat = -2, 2, 14, 0
	for _, c in { 12.6, 13.2, 13.8, 10.2, 10.8, 11.4 } do
		for l = -70, 70, 10 do
			Lighting.ClockTime = c
			Lighting.GeographicLatitude = l
			local dot = Lighting:GetSunDirection():Dot(want)
			worst = math.min(worst, dot)
			if dot > best then
				best, clock, lat = dot, c, l
			end
		end
	end
	if best - worst < 0.01 then
		clock, lat = 14, 0 -- the sun did not answer: plain afternoon light
	end
	Lighting.ClockTime = clock
	Lighting.GeographicLatitude = lat
end

local function takeLight(self: Stage)
	local saved: { [string]: any } = {}
	for _, name in LIGHTS do
		saved[name] = (Lighting :: any)[name]
	end
	table.insert(self.undo, function()
		for name, value in saved do
			(Lighting :: any)[name] = value
		end
	end)
	local camera = Workspace.CurrentCamera
	local parked: { [Instance]: boolean } = {}
	for _, place in { Lighting :: Instance, camera :: Instance } do
		for _, thing in place:GetChildren() do
			if thing:IsA("PostEffect") and thing.Enabled then
				thing.Enabled = false
				table.insert(self.undo, function()
					thing.Enabled = true
				end)
			elseif thing:IsA("Atmosphere") then
				-- our own haze is plain fog, and Roblox draws none while an Atmosphere is about
				thing.Parent = nil
				parked[thing] = true
				table.insert(self.undo, function()
					-- one that somebody made meanwhile would be a second one
					for _, other in place:GetChildren() do
						if other:IsA("Atmosphere") and not parked[other] then
							other:Destroy()
						end
					end
					thing.Parent = place
				end)
			end
		end
	end
	Lighting.FogStart = Show.Near
	Lighting.ExposureCompensation = 0
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = 0, 0.25
	Lighting.ColorShift_Bottom = Color3.new()
	aimSun()
	local grade = Instance.new("ColorCorrectionEffect")
	grade.Name = "LibraryGrade"
	grade.Parent = Lighting
	local glow = Instance.new("BloomEffect")
	glow.Name = "LibraryGlow"
	glow.Size = TUNE.bloomSize
	glow.Threshold = TUNE.bloomFrom
	glow.Parent = Lighting
	self.grade, self.glow = grade, glow
	table.insert(self.undo, function()
		grade:Destroy()
		glow:Destroy()
		self.grade, self.glow = nil, nil
	end)
end

local function light(self: Stage, mood: Show.Mood, contrast: number, saturation: number)
	Lighting.Ambient = mood.ambient
	Lighting.OutdoorAmbient = mood.ambient
	Lighting.Brightness = mood.sunPower * TUNE.sun
	Lighting.ColorShift_Top = Color3.new():Lerp(mood.sun, 0.3)
	Lighting.FogColor, Lighting.FogEnd = mood.back, mood.far
	local grade, glow = self.grade, self.glow
	if grade then
		grade.Contrast = contrast
		grade.Saturation = saturation
		grade.TintColor = mood.tint
	end
	if glow then
		glow.Intensity = mood.bloom * TUNE.bloom
	end
	for _, wall in self.walls do
		wall.Color = Canvas.shine(mood.back)
	end
end

-- ───────────────────────── camera ─────────────────────────
local function takeCamera(self: Stage)
	local camera = Workspace.CurrentCamera :: Camera
	local kind, view, cf = camera.CameraType, camera.FieldOfView, camera.CFrame
	table.insert(self.undo, function()
		local now = Workspace.CurrentCamera :: Camera
		now.CameraType = if kind == Enum.CameraType.Scriptable then Enum.CameraType.Custom else kind
		now.FieldOfView = view
		now.CFrame = cf
	end)
end

local function aim(self: Stage, shot: Show.Shot, dt: number)
	local camera = Workspace.CurrentCamera :: Camera
	camera.CameraType = Enum.CameraType.Scriptable
	local cf = CFrame.lookAt(shot.pos + ORIGIN, shot.look + ORIGIN) * CFrame.Angles(0, 0, math.rad(shot.roll))
	self.shaking *= math.exp(-dt * 7)
	if self.shake and not self.calm and self.shaking > 0.004 then
		local t, s = os.clock() * 23, self.shaking * self.shaking * 0.06 + self.shaking * 0.012
		cf *= CFrame.Angles(math.noise(t, 1.5) * s, math.noise(t, 7.5) * s, math.noise(t, 13.5) * s * 1.6)
	end
	camera.CFrame = cf
	camera.Focus = CFrame.new(shot.look + ORIGIN)
	camera.FieldOfView = math.clamp(shot.fov, 20, 110)
	self.draw.eye = cf - ORIGIN
end

-- ───────────────────────── playing ─────────────────────────
function Stage.begin(self: Stage)
	if self.open then
		return
	end
	self.open = true
	self.undo = {}
	self.folder.Parent = Workspace
	takeCamera(self)
	takeLight(self)
end

-- puts one model where the show wants it
-- rests = its limbs stay where they were in the last frame
local function stand(self: Stage, someone: Actor, dt: number, rests: boolean)
	local canvas, pose, who, root = self.canvas, someone.pose, someone.body, someone.root
	pose:update(root or CFrame.new(), dt)
	if not root then
		clear(self, who)
		return
	end
	who.away = false
	local full = someone.colour >= 0.5 or someone.shade ~= nil
	local zoom, near = someone.zoom, someone.near
	zoom.at, zoom.low = root.Position, canvas.low
	near.low, near.eye = canvas.low, self.draw.eye
	for _, limb in if rests then {} else who.limbs do
		local seen = pose:sees(limb.shape, full)
		if seen then
			local bone = pose.world[limb.bone]
			canvas:move(limb.part, (if zoom.k ~= 1 then zoom:grow(bone) else bone) * limb.offset)
		elseif limb.seen then
			canvas:move(limb.part, HIDE)
		end
		limb.seen = seen
	end
	if someone.power > 0.05 and not canvas:rests(if someone == self.winner then "winner" else "extra", 0) then
		local around = pose:context(CFrame.new(root.X, root.Y, root.Z), someone.power, canvas.low)
		for _, aura in who.sheet.auras do
			aura(near, pose.clock, around)
		end
	end
end

-- one frame: the show has already moved on by dt
function Stage.frame(self: Stage, show: Show.Show, dt: number)
	local canvas = self.canvas
	canvas:begin()
	show:draw(self.draw)
	-- a phone moves the devil and its grimoire by turns once both stand there
	local both = self.detail < 3 and self.winner ~= nil and self.extra ~= nil and (self.winner :: any).root ~= nil and (self.extra :: any).root ~= nil
	for i, someone in { self.winner, self.extra } :: { any } do
		canvas:on(if i == 1 then "winner" else "extra")
		stand(self, someone, dt, both and (canvas.tick + i) % 2 == 0)
	end
	canvas:finish()
	light(self, show.mood, show:picture())
	aim(self, show.shot, dt)
end

-- Everything back as it was. Never fails half way: each step runs on its own.
function Stage.close(self: Stage)
	if not self.open then
		return
	end
	self.open = false
	for i = #self.undo, 1, -1 do
		local ok, why = pcall(self.undo[i])
		if not ok then
			warn("Library: could not restore something: " .. tostring(why))
		end
	end
	self.undo = {}
	self.folder.Parent = nil
	dismiss(self)
	self.shaking, self.flash = 0, nil
end

return Stage
