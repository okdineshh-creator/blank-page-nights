--!strict
-- Living models in the game. A rig is a model sheet from shared/Looks turned into parts that only this phone has.
-- Rigs.spawn for the world, Rigs.show for a model inside a screen. See docs/INTERFACES.md.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Kit = require(Shared.Kit)
local Paint = require(Shared.Looks.Areas.Paint)
local PoseModule = require(Shared.Kit.Pose)
local SheetModule = require(Shared.Kit.Sheet)
local Try = require(Shared.Util.Try)
local Painter = require(script.Parent.Painter)

type Sheet = SheetModule.Sheet
export type Options = {
	at: CFrame?, detail: number?, tier: number?, scale: number?, big: boolean?,
	colour: number?, -- 0 paper and ink, 1 in full colour
	clip: string?, still: boolean?, turn: number?, parent: Instance?,
	worn: ((rig: any) -> ())?, -- called before every move, to hold bones that belong to something else. See Robes
	loose: boolean?, -- one of a kind: its parts are thrown away in the end instead of kept for the next one
}

-- one part of a body, and what it currently looks like
type Item = {
	part: BasePart, bone: number, offset: CFrame, size: Vector3, shape: SheetModule.Shape,
	full: Color3, blank: Color3, glows: boolean, seen: boolean, r: number, g: number, b: number,
}
type Shell = { model: Model, glow: Highlight?, items: { Item }, scale: number, rest: number }

local LAY = CFrame.Angles(0, 0, math.rad(90))
local HIDDEN = CFrame.new(0, 9000, 0)
local INK = Color3.fromHex("14121A")
local DUST = Color3.fromHex("CFC4B4")
local WILD = 2.1 -- a beast you fight is this much bigger than one that follows you
local KEEP = 8 -- finished bodies of one kind that wait to be used again
local WAIT, WAIT_LOW = 4000, 1500 -- and how many pieces may wait in all. Whoever farms for hours meets every kind there is
local SHARE = 0.5 -- of all pieces (Painter.limit): what the drawings in other people's books and around their beasts may take at most
local me = Players.LocalPlayer

local Rigs = {}
local Rig = {}
Rig.__index = Rig

export type Rig = typeof(setmetatable({} :: {
	id: string, kind: string, sheet: Sheet, pose: PoseModule.Pose, shell: Shell, key: string,
	at: CFrame, scale: number, detail: number, height: number, radius: number,
	colourNow: number, colourTo: number, flashLeft: number, face: string, full: boolean, big: boolean,
	layer: Painter.Layer, d: any, context: any, own: boolean, shown: boolean, alive: boolean, wait: number, turn: number,
	dust: { at: Vector3, t: number, size: number }?, thrown: boolean, order: number,
	eyes: any, -- where it was told to look: a place, false for nowhere, nil to decide for itself
	lens: CFrame?, -- the camera of the screen it stands in
	worn: ((rig: any) -> ())?, loose: boolean,
	runs: boolean, -- it is worn by somebody who is moving
	pieces: number, -- parts of its aura at the moment
	guest: boolean, draws: boolean, near: number, -- a book or beast of somebody else, whether its drawings have room, how far away it is
}, Rig))

-- ───────────── sheets ─────────────
local sheets: { [string]: Sheet } = {}

local function build(kind: string, id: string, tier: number): Sheet
	local looks = Shared:FindFirstChild("Looks")
	local group = looks and looks:FindFirstChild(kind)
	local module = group and group:FindFirstChild(id)
	if module then
		local ok, made = pcall(function(): Sheet
			local s = Kit.Sheet.new(id);
			(require :: any)(module)(s, tier)
			return s:finish()
		end)
		if ok then
			return made
		end
		warn(`[Blank Page Nights] look {kind}/{id}: {made}`)
	end
	return Kit.Generic.sheet(kind, id, tier)
end

-- The finished sheet of a creature or book. Made once, then kept.
function Rigs.sheet(kind: string, id: string, tier: number?): Sheet
	local level = if kind == "Grimoires" or kind == "Beasts" or kind == "Kids" then tier or 0 else 0 -- a rank of the book, a stage of the bond with the beast
	local key = `{kind}/{id}/{level}`
	local s = sheets[key]
	if not s then
		s = build(kind, id, level)
		sheets[key] = s
	end
	return s
end

-- ───────────── parts ─────────────
local home: Folder? = nil
local function bodies(): Instance
	local h = home
	if not h or not h.Parent then
		h = Instance.new("Folder")
		h.Name = "Bodies"
		h.Parent = Workspace
		home = h
	end
	return h :: Folder
end

local patterns: { [string]: Part } = {}
local function newPart(shape: string, mat: string): Part
	local key = shape .. mat
	local p = patterns[key]
	if not p then
		p = Painter.part(shape, mat)
		patterns[key] = p
	end
	return p:Clone()
end

local function makeShell(sheet: Sheet, detail: number, scale: number, parent: Instance): Shell
	local model = Instance.new("Model")
	model.Name = sheet.id
	local items: { Item } = {}
	local shadows = detail >= 2 and not Painter.low
	local world = parent:IsDescendantOf(Workspace)

	-- what glows comes out brighter than its colour in the world, and stone, cloth and iron darker everywhere, on cards too
	local function shown(color: Color3, mat: string): Color3
		return if world or mat ~= "neon" then Paint.body(color, mat) else color
	end
	local function add(shape: string, s: SheetModule.Shape, size: Vector3, offset: CFrame)
		local part = newPart(shape, s.mat)
		local full = SheetModule.color(sheet, s.color)
		part.CastShadow = shadows and s.shadow
		part.Transparency = 1 - s.a
		part.Size = size * scale
		part.CFrame = HIDDEN
		part.Parent = model
		local item: Item = {
			part = part, bone = s.bone, offset = offset, size = size, shape = s, full = shown(full, s.mat),
			blank = shown(if s.mat == "neon" then full else sheet.blank[s.color] or SheetModule.drain(full), s.mat),
			glows = s.mat == "neon", seen = true, r = -1, g = -1, b = -1,
		}
		table.insert(items, item)
	end

	for _, s in sheet.shapes do
		if s.d <= detail then
			local size = s.size
			if s.kind == "cyl" then
				add("cyl", s, Vector3.new(size.Y, size.X, size.Z), s.offset * LAY)
			elseif s.kind == "cone" then
				-- Roblox has no cone part: a few slices, each smaller than the last. size = radius, height
				local n = math.clamp(math.ceil(size.Y / math.max(size.X, 0.05) * 2.2), 3, if detail >= 2 then 7 else 4)
				for i = 1, n do
					local wide = size.X * 2 * (1 - (i - 0.62) / n)
					add("cyl", s, Vector3.new(size.Y / n * 1.02, wide, wide), s.offset * CFrame.new(0, size.Y * (i - 0.5) / n, 0) * LAY)
				end
			else
				add(s.kind, s, size, s.offset)
			end
		end
	end
	model.Parent = parent
	return { model = model, glow = nil, items = items, scale = scale, rest = 0 }
end

local stock: { [string]: { Shell } } = {}
local parked, rests = 0, 0 -- pieces of all the bodies that wait, and how many have ever been put there

local function takeShell(key: string, sheet: Sheet, detail: number, scale: number): Shell
	local list = stock[key]
	local shell = list and table.remove(list)
	if shell then
		parked -= #shell.items
	end
	return shell or makeShell(sheet, detail, scale, bodies())
end

-- Puts a finished body aside for the next one of its kind. When too much waits, the body that has waited longest goes.
local function park(key: string, shell: Shell)
	local list = stock[key] or {}
	if #list >= KEEP then
		shell.model:Destroy()
		return
	end
	stock[key] = list
	if shell.glow then
		shell.glow.Enabled = false
		shell.glow.FillTransparency = 1
	end
	for _, item in shell.items do
		Painter.put(item.part, HIDDEN)
	end
	rests += 1
	shell.rest = rests
	parked += #shell.items
	table.insert(list, shell)
	while parked > (if Painter.low then WAIT_LOW else WAIT) do
		local old: Shell?, of = nil, ""
		for name, waiting in stock do
			local first = waiting[1]
			if first and (not old or first.rest < old.rest) then
				old, of = first, name
			end
		end
		if not old then
			break
		end
		table.remove(stock[of], 1)
		if #stock[of] == 0 then
			stock[of] = nil
		end
		parked -= #old.items
		old.model:Destroy()
	end
end

-- outline and hit flash in one. Only bodies that matter get one, because Roblox shows a limited number.
local function glowOf(shell: Shell): Highlight
	local glow = shell.glow
	if not glow then
		glow = Instance.new("Highlight")
		glow.FillTransparency = 1
		glow.OutlineColor = INK
		glow.OutlineTransparency = 0
		glow.DepthMode = Enum.HighlightDepthMode.Occluded
		glow.Adornee = shell.model
		glow.Enabled = false
		glow.Parent = shell.model
		shell.glow = glow
	end
	return glow :: Highlight
end

-- ───────────── colour and faces ─────────────
local function recolour(self: Rig)
	local mix = self.colourNow
	for _, item in self.shell.items do
		if not item.glows then
			local c = if mix >= 1 then item.full elseif mix <= 0 then item.blank else item.blank:Lerp(item.full, mix)
			if math.abs(c.R - item.r) + math.abs(c.G - item.g) + math.abs(c.B - item.b) > 0.004 then
				item.r, item.g, item.b = c.R, c.G, c.B
				item.part.Color = c
			end
		elseif item.r < 0 then
			item.r = 1
			item.part.Color = item.full
		end
	end
end

local function reveal(self: Rig)
	local pose = self.pose
	self.face, self.full, self.big = pose.face, self.colourNow >= 0.5, pose.big
	for _, item in self.shell.items do
		local s = item.shape
		if s.face or s.on then
			local seen = pose:sees(s, self.full)
			if seen ~= item.seen then
				item.seen = seen
				item.part.Transparency = if seen then 1 - s.a else 1
			end
		end
	end
end

-- ───────────── one frame ─────────────
local soundOf: ((name: string, o: any) -> ())? = nil
local shakeOf: ((power: number) -> ())? = nil

local function put(self: Rig)
	local world, root, scale = self.pose.world, self.at.Position, self.scale
	local own = self.own
	for _, item in self.shell.items do
		local cf = world[item.bone] * item.offset
		if scale ~= 1 then
			cf = cf.Rotation + root + (cf.Position - root) * scale
		end
		if own then
			item.part.CFrame = cf
		else
			Painter.put(item.part, cf)
		end
	end
end

local function away(self: Rig) -- out of the picture
	for _, item in self.shell.items do
		if self.own then
			item.part.CFrame = HIDDEN
		else
			Painter.put(item.part, HIDDEN)
		end
	end
	self.layer:clear()
end

local function paintAura(self: Rig, dt: number, eye: CFrame, light: boolean?)
	local layer, pose, sheet = self.layer, self.pose, self.sheet
	local d = self.d
	layer:open()
	layer.origin, layer.scale = self.at.Position, self.scale
	local c = self.context
	local at = self.at
	c.root = if sheet.info.floats then at else CFrame.new(at.X, at.Y, at.Z) * at.Rotation
	c.face, c.big = pose.face, pose.big
	-- who looks, and from where. Other people's books and everything else in low detail gets the light version
	-- (auras think in the size the model was drawn in, so the camera is brought to the same measure)
	local from = self.lens or eye
	if self.scale ~= 1 then
		from = from.Rotation + at.Position + (from.Position - at.Position) / self.scale
	end
	c.eye, c.low = from, light or layer.low or self.detail < 2
	d.eye, d.low = c.eye, c.low
	c.power = 0.35 + 0.65 * self.colourNow
	for _, fn in sheet.auras do
		fn(d, pose.clock, c)
	end
	pose:ribbons(d, function(name: string): Color3
		return SheetModule.color(sheet, name)
	end)
	local dust = self.dust
	if dust then
		dust.t += dt
		layer.scale = 1
		Kit.Feel.dust(d, dust.at, dust.t, dust.size, DUST, self.order)
		if dust.t > 0.6 then
			self.dust = nil
		end
	end
	layer:close()
	local pieces = 0
	for _, n in layer.used do
		pieces += n
	end
	self.pieces = pieces
end

local live: { Rig } = {}
local frames, orders = 0, 0
local SEES = { Knights = 48, Bosses = 120, Beasts = 60, Kids = 40 } -- from how far they notice you
local spectacle: Vector3? = nil -- something so big that everybody looks at it
local room = 0 -- studs around the camera that enemies leave free
local squeeze = 1 -- how much less often other people's figures move while there are too many for this device
local load = { figures = 0, parts = 0, moved = 0 } -- for tests and the speed report

-- What this body looks at: what it was told to, the spectacle, or the player when he is near. Friends look around.
local function watch(rig: Rig, you: Vector3?)
	local far = SEES[rig.kind]
	if rig.eyes ~= nil then
		rig.pose.watching = rig.eyes or nil
	elseif not far or rig.own then
		rig.pose.watching = nil
	else
		local at = spectacle or (if rig.colourTo < 1 or rig.kind == "Bosses" then you else nil)
		rig.pose.watching = if at and (at - rig.at.Position).Magnitude < (if spectacle then 160 else far) then at else nil
	end
end

-- Twenty people with open books want many times the pieces there are. Yours and the fights come first. Of what is left the nearest
-- people get their whole picture, the others show plain pages. Without this the first to come take everything, and your own book
-- stands half empty.
local guests: { Rig } = {}
local needs: { [string]: number } = {} -- the most pieces such a book or beast has asked for
local peak = 0 -- what everything else took lately: a great attack is felt at once and forgotten slowly
local function share(eye: Vector3, look: Vector3)
	table.clear(guests)
	local _, held = Painter.count()
	for _, rig in live do
		if rig.guest then
			held -= rig.pieces
			local to = rig.at.Position - eye
			rig.near = to.Magnitude * (if rig.draws then 0.85 else 1) -- who has it keeps it, or two at the same distance would flicker
			if rig.shown and to.Magnitude < 45 and to:Dot(look) > -rig.radius - 2 then
				table.insert(guests, rig)
			else
				rig.draws = false
			end
		end
	end
	table.sort(guests, function(a: Rig, b: Rig)
		return a.near < b.near
	end)
	peak = math.max(held, peak * 0.97)
	local free, sum = math.clamp(Painter.limit * 0.92 - peak, 0, Painter.limit * SHARE), 0
	for _, rig in guests do
		sum += needs[rig.key] or 60
		rig.draws = sum <= (if rig.draws then free else free * 0.85)
	end
end

local function step(dt: number, eye: CFrame)
	frames += 1
	local body = me and me.Character
	local head = body and body:FindFirstChild("Head")
	local you = if head and head:IsA("BasePart") then head.CFrame.Position else nil
	local eyeAt, look = eye.Position, eye.LookVector
	local first, others, parts, moved = 0, 0, 0, 0 -- parts a picture
	if frames % 12 == 0 then
		share(eyeAt, look)
	end
	for i = #live, 1, -1 do
		local rig = live[i]
		if rig.own and not rig.shell.model.Parent then -- its screen was closed without telling us
			rig:Destroy()
			continue
		end
		rig.wait += if rig.worn then Painter.real else dt -- a robe follows a real body, which no hit-stop holds
		local to = rig.at.Position - eyeAt
		local far = to.Magnitude
		local reach = math.max(rig.radius, rig.height)
		local ahead = to:Dot(look) > -reach - 2
		-- how often: what is far away or behind you moves less. A robe has to keep up with a running body
		local every = if not rig.shown then 8 elseif not ahead then 10 elseif far > 180 then 6 elseif far > 100 then 3 elseif far > 45 and (Painter.low or rig.worn) then 2 else 1
		if rig.worn and rig.detail < 3 and not rig.runs then -- a cape that only breathes needs less, but nobody near may see steps
			every *= if far < 30 and rig.detail == 2 then 1 elseif far < 45 then 2 else 3
		end
		local weight = #rig.shell.items + rig.pieces
		parts += weight
		if rig.shown and ahead then
			if rig.own or rig.detail >= 2 or rig.worn and far < 45 then
				first += weight / every
			else
				others += weight / every
				every = math.ceil(every * squeeze)
			end
		end
		if (frames + rig.order) % every == 0 or rig.own then
			moved += weight
			local passed = math.min(rig.wait, 0.25)
			rig.wait = 0
			if rig.turn ~= 0 then
				rig.at *= CFrame.Angles(0, math.rad(rig.turn) * passed, 0)
			end
			watch(rig, you)
			if rig.worn then
				local was = rig.at.Position
				rig.worn(rig)
				rig.runs = (rig.at.Position - was).Magnitude > 2 * passed
			end
			rig.pose:update(rig.at, passed)
			if rig.colourNow ~= rig.colourTo then
				local go = passed / 0.4
				rig.colourNow = if rig.colourNow < rig.colourTo then math.min(rig.colourTo, rig.colourNow + go) else math.max(rig.colourTo, rig.colourNow - go)
				recolour(rig)
			end
			if rig.pose.face ~= rig.face or rig.pose.big ~= rig.big or (rig.colourNow >= 0.5) ~= rig.full then
				reveal(rig)
			end
			if rig.shown and room > 0 and (rig.kind == "Knights" or rig.kind == "Bosses") and not rig.own and Vector2.new(to.X, to.Z).Magnitude < room + rig.radius * 0.5 then
				away(rig)
			elseif rig.shown then
				put(rig)
				-- a weak phone leaves out the glow of the many, not the one of a beast, a boss or a book
				local draws = far < 130 and ahead and (rig.detail >= 2 or far < 45) and (not Painter.low or rig.detail >= 3 or rig.kind ~= "Knights" and far < 60)
				if rig.own then -- on a screen it does not matter where the player stands, and a book without its drawings is an empty book
					draws = not Painter.low or rig.detail >= 3 or rig.kind ~= "Knights"
				end
				if (draws and (rig.draws or not rig.guest)) or rig.dust then
					paintAura(rig, passed, eye)
					if rig.guest and rig.pieces > (needs[rig.key] or 0) then
						needs[rig.key] = rig.pieces
					end
				else
					rig.layer:clear()
					rig.pieces = 0
				end
			end
		end
		if rig.flashLeft > 0 then
			rig.flashLeft -= dt
			if rig.flashLeft <= 0 then
				local glow = rig.shell.glow
				if glow then
					glow.FillTransparency = 1
					glow.Enabled = rig.detail >= 2 and not Painter.low
				end
			end
		end
	end
	-- everybody else's figures share what yours leave free, but always get a fifth
	local want = math.clamp(others / math.max(Painter.room - first, Painter.room * 0.2), 1, 8)
	squeeze += (want - squeeze) * math.min(dt * 4, 1)
	load.figures, load.parts, load.moved = #live, parts, load.moved + (moved - load.moved) * 0.05
end

-- How many figures there are, their parts, and how many of these move in one picture.
function Rigs.load(): (number, number, number)
	return load.figures, load.parts, load.moved
end
-- how many pieces wait in finished bodies
function Rigs.parked(): number
	return parked
end

-- ───────────── what others call ─────────────

-- Where the feet are (books: the middle) and which way it looks. Call it every frame or only when it changes.
function Rig.move(self: Rig, at: CFrame)
	self.at = at
end

function Rig.has(self: Rig, clip: string): boolean
	return self.sheet.clips[clip] ~= nil
end

-- For a clip this model lacks, the closest one it has.
local INSTEAD: { [string]: { string } } = {
	attack2 = { "attack1", "attack" }, attack3 = { "attack1", "attack" }, attack4 = { "attack1", "attack" }, attack1 = { "attack" }, attack = { "attack1" },
	special = { "attack" }, ultimate = { "special", "attack" }, skill1 = { "basic" }, skill2 = { "basic" }, burst = { "skill2", "basic" }, open = { "appear" },
	spawn = { "appear" }, intro = { "spawn", "appear" }, roar = { "intro" }, stagger = { "hurt" }, cheer = { "happy" }, wild1 = { "attack" }, wild2 = { "special", "attack" },
	wild3 = { "special", "attack" },
}

-- o.hit: seconds until the blow lands. o.mirror, o.power, o.speed, o.fade: see Kit/Pose
function Rig.play(self: Rig, clip: string, o: any?): boolean
	local pose = self.pose
	if clip == "fall" and pose.air then
		pose.air.stay = true -- beaten in the air: it lands and lies still
		pose.mood = "blink"
		return true
	end
	if self.sheet.clips[clip] then
		return pose:play(clip, o)
	end
	for _, other in INSTEAD[clip] or {} do
		if self.sheet.clips[other] then
			return pose:play(other, o)
		end
	end
	return false
end

function Rig.stop(self: Rig, clip: string, fade: number?)
	self.pose:stop(clip, fade)
end

local function grown(self: Rig, cf: CFrame): CFrame
	if self.scale == 1 then
		return cf
	end
	local root = self.at.Position
	return cf.Rotation + root + (cf.Position - root) * self.scale
end

function Rig.bone(self: Rig, name: string): CFrame
	return grown(self, self.pose:bone(name))
end

-- A named place such as "Mouth" or "Hand". Unknown names give the front of the body.
function Rig.socket(self: Rig, name: string?): CFrame
	local sheet = self.sheet
	if name and (sheet.sockets[name] or sheet.index[name]) then
		return grown(self, self.pose:socket(name))
	end
	for _, other in { "Mouth", "Hand", "Pages", "Blow" } do
		if sheet.sockets[other] then
			return grown(self, self.pose:socket(other))
		end
	end
	return self.at * CFrame.new(0, if sheet.info.floats then 0 else self.height * 0.6, -self.radius)
end

-- 0 paper and ink, 1 full colour. It flows in over a moment.
function Rig.colour(self: Rig, amount: number)
	self.colourTo = math.clamp(amount, 0, 1)
end

-- strength: 1 = all white for a moment. A boss is hit all the time and must still be seen.
function Rig.flash(self: Rig, color: Color3?, strength: number?)
	if self.detail < 2 then
		return
	end
	local glow = glowOf(self.shell)
	glow.FillColor = (color or Color3.new(1, 1, 1)):Lerp(Color3.new(1, 1, 1), 0.55)
	glow.FillTransparency = 1 - 0.88 * (strength or 1)
	glow.Enabled = true
	self.flashLeft = 0.075
end

-- dir: Vector3 in the world. power: 1 light to 20 heavy
function Rig.shove(self: Rig, dir: Vector3, power: number?)
	self.pose:shove(dir.X, dir.Z, power or 5)
end

function Rig.freeze(self: Rig, seconds: number, shake: number?)
	self.pose:freeze(seconds, shake)
end

function Rig.launch(self: Rig, dir: Vector3, height: number, time: number, rest: number?, flips: number?)
	self.thrown = true
	self.pose:launch(dir, height / self.scale, time, rest, flips)
end

-- Where it turns its head: a place in the world, false for nowhere, nil to decide for itself.
function Rig.watch(self: Rig, at: any)
	self.eyes = at
end

function Rig.mood(self: Rig, face: string?)
	self.pose.mood = face
end

function Rig.show(self: Rig, on: boolean)
	if self.shown == on then
		return
	end
	self.shown = on
	if not on then
		away(self)
	end
	local glow = self.shell.glow
	if glow then
		glow.Enabled = on and self.detail >= 2 and not Painter.low
	end
end

-- Grows or shrinks a living body, for a beast that bursts out of a book.
function Rig.resize(self: Rig, scale: number)
	self.scale = scale
	local shell = self.shell
	if math.abs(scale - shell.scale) > shell.scale * 0.03 or scale == 1 and shell.scale ~= 1 then
		shell.scale = scale
		for _, item in shell.items do
			item.part.Size = item.size * scale
		end
	end
	self.height, self.radius = self.sheet.height * scale, self.sheet.radius * scale
end

function Rig.Destroy(self: Rig)
	if not self.alive then
		return
	end
	self.alive = false
	local i = table.find(live, self)
	if i then
		live[i] = live[#live]
		live[#live] = nil
	end
	self.layer:clear()
	local shell = self.shell
	if self.own or self.loose then
		shell.model:Destroy()
		return
	end
	park(self.key, shell)
end

-- ───────────── making them ─────────────
local function onCue(self: Rig, name: string, value: any)
	local say = if self.own then nil else soundOf -- models on a screen make no noise
	if name == "land" and self.thrown then
		self.thrown = false -- a throw ends in Common/Feel's slam
	elseif name == "land" and type(value) == "number" then
		local at = self.at.Position
		self.dust = { at = Vector3.new(at.X, at.Y, at.Z), t = 0, size = math.clamp(self.radius * 0.8, 0.8, 3) }
		if say then
			say(if value > 6 then "hit.land.big" else "hit.land", { at = at })
		end
	elseif name == "shake" and type(value) == "number" then
		if shakeOf and self.detail >= 2 and not self.own then
			shakeOf(value)
		end
	elseif say and self.detail >= 2 then
		say(if name == "sound" then tostring(value) else name, { at = self.at.Position })
	end
end

local function create(sheet: Sheet, kind: string, key: string, o: Options, view: Instance?): Rig
	local detail, scale = o.detail or 2, o.scale or 1
	if Painter.low then
		detail = math.min(detail, if detail >= 3 then 2 else 1)
	end
	local full = `{key}/{detail}/{if o.big then "big" else ""}{math.floor(scale * 20)}`
	local pose = Kit.Pose.new(sheet)
	pose.big = o.big == true
	orders += 1
	local layer = Painter.layer(view)
	local shell = if view then makeShell(sheet, detail, scale, view) else takeShell(full, sheet, detail, scale)
	local colour = o.colour or 1
	local rig: Rig = setmetatable({
		id = sheet.id, kind = kind, sheet = sheet, pose = pose, shell = shell, key = full,
		at = o.at or CFrame.new(), scale = scale, detail = o.detail or 2, height = sheet.height * scale, radius = sheet.radius * scale,
		colourNow = colour, colourTo = colour, flashLeft = 0, face = "", full = false, big = pose.big,
		layer = layer, d = layer:draw(), context = pose:context(CFrame.new(), 1, false), own = view ~= nil, shown = true, alive = true,
		wait = 0, turn = o.turn or 0, dust = nil, thrown = false, order = orders, eyes = nil, worn = o.worn, loose = o.loose == true, runs = false, pieces = 0,
		guest = view == nil and (o.detail or 2) < 2 and scale <= 1 and (kind == "Grimoires" or kind == "Beasts" or kind == "Kids"), draws = false, near = 0,
	}, Rig) :: any
	pose.onCue = function(name: string, value: any)
		onCue(rig, name, value)
	end
	if not o.still then
		pose:live(math.random() * 100, kind == "Knights" and sheet.height < 9)
	end
	pose:play(o.clip or "idle", { base = true })
	if rig.worn then
		rig.worn(rig)
	end
	pose:update(rig.at, 0)
	recolour(rig)
	reveal(rig)
	put(rig)
	if not view and rig.detail >= 2 then
		local glow = glowOf(shell)
		local line: any = sheet.info.line -- a look may choose the colour of its rim: devils glow
		glow.OutlineColor = if line then Color3.fromHex(line) else INK
		glow.OutlineTransparency = if line then 0.25 else 0
		glow.FillTransparency = 1
		glow.Enabled = not Painter.low
	end
	return rig
end

-- While something enormous goes on, every head near it turns there. nil: over.
function Rigs.spectacle(at: Vector3?)
	spectacle = at
end

-- While a scene has the camera, enemies closer to it than this are not drawn: nobody's helmet in the lens. 0: over.
function Rigs.room(studs: number)
	room = studs
end

-- From now on it moves with every frame.
local function wake(rig: Rig): Rig
	table.insert(live, rig)
	return rig
end

-- kind: Knights Bosses Beasts Kids Grimoires Targets
function Rigs.spawn(kind: string, id: string, options: Options?): Rig
	local o: Options = options or {}
	local sheet = Rigs.sheet(kind, id, o.tier)
	if kind == "Beasts" and o.colour == 0 and not o.scale then
		o = table.clone(o)
		o.scale = sheet.info.wild or WILD
	end
	return wake(create(sheet, kind, `{kind}/{id}/{o.tier or 0}`, o, nil))
end

-- The same from any finished Kit sheet.
function Rigs.build(sheet: Sheet, options: Options?): Rig
	return wake(create(sheet, "Own", `own/{sheet.id}`, options or {}, nil))
end

-- A model inside a screen. still = one picture that never moves, for pages with many cards.
function Rigs.show(kind: string, id: string, view: ViewportFrame, options: Options?): Rig
	local o: Options = if options then table.clone(options) else {}
	local sheet = Rigs.sheet(kind, id, o.tier)
	local floats = sheet.info.floats ~= nil
	o.at = CFrame.new()
	o.detail = o.detail or 2
	o.scale = 1
	local world = Instance.new("WorldModel")
	world.Parent = view
	local rig = create(sheet, kind, "view", o, world)
	-- the camera stands so that the whole body fits
	local low: number = math.huge
	local high: number = -math.huge
	local wide: number = 0.5
	for _, item in rig.shell.items do
		if item.shape.a > 0.3 and item.seen then
			local p = item.part.CFrame.Position
			local r = math.min(item.size.X, item.size.Y, item.size.Z) / 2
			low = math.min(low, p.Y - r)
			high = math.max(high, p.Y + r)
			wide = math.max(wide, math.abs(p.X) + r, math.abs(p.Z) * 0.8 + r)
		end
	end
	local size = view.AbsoluteSize
	local shape = if size.Y > 0 then math.clamp(size.X / size.Y, 0.4, 3) else 1
	local tall, middle = (high - low) / 2, (high + low) / 2
	local fov = 30
	local half = math.tan(math.rad(fov / 2))
	local far = math.max(tall / half, wide / (half * shape)) * 1.12 + wide
	local camera = Instance.new("Camera")
	camera.FieldOfView = fov
	local turn = if floats then math.rad(-22) else math.rad(-26)
	local from = Vector3.new(math.sin(turn) * far, middle + far * 0.14, -math.cos(turn) * far)
	camera.CFrame = CFrame.lookAt(from, Vector3.new(0, middle, 0))
	camera.Parent = view
	view.CurrentCamera = camera
	rig.lens = camera.CFrame
	view.Ambient = Color3.fromHex("9A92B8")
	view.LightColor = Color3.fromHex("FFF3DC")
	view.LightDirection = Vector3.new(0.5, -0.9, 0.75)
	if o.still then
		-- one picture: what glows and moves around it is painted once. A weak phone only needs it for the pages of a book
		rig.pose.clock = sheet.info.moment or 0 -- when its picture is at its best
		if not Painter.low or kind == "Grimoires" and not (o :: any).dark then
			paintAura(rig, 0, camera.CFrame, true)
		end
		return rig
	end
	return wake(rig)
end

function Rigs.start()
	local sound: any, screen: any = Try.load(script.Parent, "Sound"), Try.load(script.Parent, "Screen")
	soundOf = if sound then sound.play else nil
	shakeOf = if screen then screen.shake else nil
end

Painter.each(1, step)

return Rigs
