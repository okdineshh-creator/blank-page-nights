--!strict
-- The world as this player sees it. Pages stay blank until waves are cleared, then colour runs out from where the last
-- enemy fell. Also the barrier, the light of each area, falling scraps, the skyline, and everything that swings or floats.
-- Nothing here is sent to anybody. How the parts are named: src/world/init.luau.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared.Content)
local Ease = require(Shared.Kit.Ease)
local Areas = Shared.Looks.Areas
local Paint = require(Areas.Paint)
local Run = require(script.Parent.RunView)
local State = require(script.Parent.State)

local WAVE = 95 -- studs a second the colour travels
local SOAK = 0.5 -- seconds one object takes to fill with colour
local SEE = 420 -- studs, things further away do not move
local HUB = Content.openAreas[1].id

local World = {}

local home: Instance = nil :: any -- Workspace.World
local skies: Instance? = nil -- ReplicatedStorage.WorldSky
local here = HUB -- the area the player stands in
local shown: { [string]: number } = {} -- how much of each area is painted, 0 to 100
local weak = false -- drop small decoration, lamps and scraps

local function save(id: string): any
	local view = State.view
	return view and view.areas and view.areas[id]
end

-- ───────────────────────── paint ─────────────────────────

type Look = { color: Color3, blank: Color3, neon: boolean, flat: boolean }
local looks: { [string]: Look } = {}

-- "wall F6E6C8" -> its colours, whole and blank
local function lookOf(name: string): Look?
	local look = looks[name]
	if not look then
		local slot, hex, mat = string.match(name, "^(%w+) (%x%x%x%x%x%x) ?(%w*)$")
		if not slot then
			return nil
		end
		local color = Color3.fromHex(hex :: string)
		look = {
			color = color, blank = Paint.blank(slot :: string, color), neon = mat == "neon" and slot ~= "keep",
			flat = slot == "ground" or slot == "path" or slot == "water",
		}
		looks[name] = look
	end
	return look
end

-- mix: 0 blank, 1 whole
local function paint(d: Instance, mix: number)
	if d:IsA("PointLight") then
		d.Enabled = mix > 0.5 and not weak
		return
	end
	local look = lookOf(d.Name)
	if not look then
		return
	elseif d:IsA("BasePart") then
		d.Color = look.blank:Lerp(look.color, mix)
		if look.neon then
			d.Material = if mix > 0.5 then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
	elseif d:IsA("TextLabel") then
		d.TextColor3 = look.blank:Lerp(look.color, mix)
	end
end

-- the small model a part belongs to, and the percent at which it gets its colour
local function groupOf(d: Instance): (Instance?, number)
	local up: Instance? = d.Parent
	while up and up ~= home and up ~= skies do
		local at = up:GetAttribute("At")
		if at ~= nil then
			return up, at :: number
		end
		up = up.Parent
	end
	return nil, 0
end

local function isSmall(d: Instance, group: Instance): boolean
	local folder = group.Parent
	return group:GetAttribute("Fine") == true or (folder ~= nil and folder.Name == "Detail")
end

local function dress(d: Instance, id: string)
	local group, at = groupOf(d)
	if not group then
		return
	end
	if at > 0 or (weak and d:IsA("PointLight")) then
		paint(d, if at <= (shown[id] or 0) then 1 else 0)
	end
	if weak and d:IsA("BasePart") and isSmall(d, group) then
		d.LocalTransparencyModifier = 1
	end
end

local function rootsOf(id: string): { Instance }
	local out = {}
	for _, root in { home, skies, Workspace:FindFirstChild("Skyline") } :: { any } do
		local area = root and root:FindFirstChild(id)
		if area then
			table.insert(out, area)
		end
	end
	return out
end

local function repaint(id: string)
	for _, root in rootsOf(id) do
		for _, d in root:GetDescendants() do
			dress(d, id)
		end
	end
end

-- ───────────────────────── the colour wave ─────────────────────────

type Soak = { from: number, parts: { Instance }, rest: { [Instance]: CFrame } }
local soaking: { Soak } = {}

-- Paints area id up to percent, starting at from (world position). It never goes back, except after a rebirth.
function World.colour(id: string, percent: number, from: Vector3?)
	local before = shown[id] or 0
	shown[id] = percent
	if percent <= before or not from or id ~= here then
		if percent ~= before then
			repaint(id)
		end
		return
	end
	local now = os.clock()
	for _, root in rootsOf(id) do
		for _, group in root:GetDescendants() do
			local at: any = if group:IsA("Model") then group:GetAttribute("At") else nil
			if at and at > before and at <= percent then
				local far = ((group :: Model):GetPivot().Position - from).Magnitude
				local soak: Soak = { from = now + math.min(far / WAVE, 5), parts = group:GetDescendants(), rest = {} }
				if group.Parent and group.Parent.Name ~= "Move" and root.Parent == home then
					for _, d in soak.parts do
						local look = lookOf(d.Name)
						if d:IsA("BasePart") and look and not look.flat then
							soak.rest[d] = d.CFrame
						end
					end
				end
				table.insert(soaking, soak)
			end
		end
	end
end

local function soak(now: number)
	for i = #soaking, 1, -1 do
		local s = soaking[i]
		local t = (now - s.from) / SOAK
		if t >= 0 then
			local x = math.min(1, t)
			for _, d in s.parts do
				paint(d, Ease.outQuad(x))
			end
			-- everything hops a little as the colour hits it, like a page popping up
			for d, rest in s.rest do
				(d :: BasePart).CFrame = rest + Vector3.new(0, Ease.bump(x) * 1.3, 0)
			end
			if t >= 1 then
				table.remove(soaking, i)
			end
		end
	end
end

-- ───────────────────────── the barrier ─────────────────────────

type Piece = { model: Model, rest: CFrame, push: Vector3, turn: Vector3 }
local cracks: { [string]: number } = {}
local falling: { from: number, pieces: { Piece }, id: string }? = nil

local function wallOf(id: string): Instance?
	local area = home:FindFirstChild(id)
	return area and area:FindFirstChild("Barrier")
end

local function see(model: Instance, on: boolean)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = if on then 0 else 1
		end
	end
end

-- Shows the barrier of an area as it is for this player: whole, cracked or gone.
local function setWall(id: string)
	local wall = wallOf(id)
	if not wall or (falling and falling.id == id) then
		return
	end
	local mine = save(id)
	local gone = mine ~= nil and mine.open == true
	local crack = cracks[id] or 0
	for _, d in wall:GetChildren() do
		if d:IsA("BasePart") then
			d.CanCollide = not gone
		else
			local stage = tonumber(string.match(d.Name, "^Crack(%d)$"))
			see(d, not gone and (stage == nil or crack >= stage))
		end
	end
end

local function breakWall(id: string)
	local wall = wallOf(id)
	if not wall then
		return
	end
	local pieces: { Piece } = {}
	for _, d in wall:GetChildren() do
		if d:IsA("BasePart") then
			d.CanCollide = false
		elseif d.Name == "Piece" or d.Name == "Seal" then
			local rest = (d :: Model):GetPivot()
			table.insert(pieces, {
				model = d :: Model, rest = rest,
				push = Vector3.new((rest.Position.X - Content.area[id].origin.x) * 0.9, 10 + math.random() * 22, -34 - math.random() * 40),
				turn = Vector3.new(math.random() * 6 - 3, math.random() * 6 - 3, math.random() * 6 - 3),
			})
		else
			see(d, false)
		end
	end
	falling = { from = os.clock(), pieces = pieces, id = id }
end

local function fall(now: number)
	local f = falling
	if not f then
		return
	end
	local t = now - f.from
	local over = t > 1.5
	for _, p in f.pieces do
		if over then
			see(p.model, false)
			p.model:PivotTo(p.rest)
		else
			local at = p.rest.Position + p.push * t + Vector3.new(0, -38 * t * t, 0)
			p.model:PivotTo(CFrame.new(at) * p.rest.Rotation * CFrame.Angles(p.turn.X * t, p.turn.Y * t, p.turn.Z * t))
		end
	end
	if over then
		falling = nil
		setWall(f.id)
	end
end

-- ───────────────────────── gates in the square ─────────────────────────

local function gates()
	local hub = home:FindFirstChild(HUB)
	local named = hub and hub:FindFirstChild("Named")
	if not named then
		return
	end
	for _, area in Content.areas do
		local lock = named:FindFirstChild("Lock_" .. area.id)
		if lock then
			see(lock, not area.open)
		end
	end
end

-- ───────────────────────── light ─────────────────────────

local function hex(h: string): Color3
	return Color3.fromHex(h)
end

local function child(class: string): any
	local name = "World" .. class
	local c = Lighting:FindFirstChild(name)
	if not c then
		c = Instance.new(class :: any)
		c.Name = name
		c.Parent = Lighting
	end
	return c
end

-- The time of day and latitude at which the light comes from direction want. Roblox only lets us set the clock.
local function clockFor(want: Vector3, night: boolean): (number, number)
	local best, clock, latitude = -2, 14, 40
	for lat = -80, 80, 8 do
		Lighting.GeographicLatitude = lat
		for half = 0, 47 do
			Lighting.ClockTime = half / 2
			local sun = Lighting:GetSunDirection()
			local light = if night then Lighting:GetMoonDirection() else sun
			local score = light:Dot(want)
			if score > best and (sun.Y < -0.05) == night then
				best, clock, latitude = score, half / 2, lat
			end
		end
	end
	return clock, latitude
end

local clocks: { [any]: { number } } = {}
local function clockOf(mood: any): (number, number)
	local c = clocks[mood]
	if not c then
		local clock, latitude = clockFor(Vector3.new(mood.sun[1], mood.sun[2], mood.sun[3]).Unit, mood.night == true)
		c = { clock, latitude }
		clocks[mood] = c
	end
	return c[1], c[2]
end

local function moodOf(id: string): any
	local look = Areas:FindFirstChild(id)
	return if look then require(look) :: any else nil
end

local lit: { area: string, mix: number } = { area = "", mix = -1 }

-- mix: 0 the light of a blank page, 1 the light of the finished area
local function shine(id: string, mix: number)
	local look = moodOf(id)
	if not look or (lit.area == id and math.abs(lit.mix - mix) < 0.002) then
		return
	end
	lit = { area = id, mix = mix }
	local a, b = look.wiped, look.full
	local function num(key: string): number
		return Ease.lerp(a[key], b[key], mix)
	end
	local function col(key: string): Color3
		return hex(a[key]):Lerp(hex(b[key]), mix)
	end
	local t0, lat0 = clockOf(a)
	local t1, lat1 = clockOf(b)
	if b.night and t1 < 12 then
		t1 += 24 -- past midnight
	end
	Lighting.ClockTime, Lighting.GeographicLatitude = Ease.lerp(t0, t1, mix) % 24, Ease.lerp(lat0, lat1, mix)
	Lighting.Brightness, Lighting.ShadowSoftness = num("brightness"), num("shadow")
	Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.ColorShift_Top = col("ambient"), col("outdoor"), col("shift")
	local air = child("Atmosphere")
	local x, y = a.air, b.air
	air.Density, air.Offset = Ease.lerp(x.density, y.density, mix), Ease.lerp(x.offset, y.offset, mix)
	air.Glare, air.Haze = Ease.lerp(x.glare, y.glare, mix), Ease.lerp(x.haze, y.haze, mix)
	air.Color, air.Decay = hex(x.color):Lerp(hex(y.color), mix), hex(x.decay):Lerp(hex(y.decay), mix)
	local bloom = child("BloomEffect")
	bloom.Intensity, bloom.Size, bloom.Threshold = num("bloom"), 24, 1.6
	bloom.Enabled = not weak
	local tone = child("ColorCorrectionEffect")
	tone.TintColor, tone.Saturation, tone.Contrast = col("tint"), num("saturation"), num("contrast")
	child("Sky").StarCount = math.floor(5000 * mix)
end

-- the square is always whole; past its barrier the light follows the colour of the page
local function wanted(at: Vector3): number
	if here == HUB and at.Z > Content.area[HUB].barrier.z then
		return 1
	end
	return (shown[here] or 0) / 100
end

-- ───────────────────────── things that move ─────────────────────────

type Mover = {
	cf: CFrame, kind: string, amount: number, period: number, phase: number, extra: number, parts: { [BasePart]: CFrame }, near: boolean,
}
local movers: { [Instance]: Mover } = {}

local function addMoving(d: BasePart)
	local model = d.Parent
	local kind = model and model:GetAttribute("Kind")
	local pivot = model and model:GetAttribute("Pivot")
	if not model or not kind or not pivot then
		return
	end
	local m = movers[model]
	if not m then
		local function n(name: string): number
			return (model:GetAttribute(name) :: any) or 0
		end
		m = {
			cf = pivot :: CFrame, kind = kind :: string, amount = n("Amount"), period = math.max(0.1, n("Period")),
			phase = n("Phase") * math.pi * 2, extra = n("Extra"), parts = {}, near = true,
		}
		movers[model] = m
	end
	m.parts[d] = m.cf:ToObjectSpace(d.CFrame)
end

local function dropMoving(d: Instance)
	local model = d.Parent
	local m = model and movers[model]
	if m then
		m.parts[d :: BasePart] = nil
		if next(m.parts) == nil then
			movers[model :: Instance] = nil
		end
	end
end

local function poseOf(m: Mover, now: number): CFrame
	local t = now / m.period * math.pi * 2 + m.phase
	local a = m.amount
	if m.kind == "spin" then
		return m.cf * CFrame.Angles(0, t, 0)
	elseif m.kind == "swing" then
		return m.cf * CFrame.Angles(0, 0, math.rad(a) * math.sin(t))
	elseif m.kind == "sway" then
		return m.cf * CFrame.Angles(math.rad(a) * math.sin(t), 0, math.rad(a * 0.7) * math.sin(t * 0.73))
	elseif m.kind == "bob" then
		return m.cf + Vector3.new(0, a * math.sin(t), 0)
	elseif m.kind == "drift" then
		return m.cf + Vector3.new(math.cos(t) * a, math.sin(t * 2) * m.extra, math.sin(t) * a * 0.5)
	end
	-- fly: round a circle, wings beating. extra 1 and 2 are the left and right wing
	local side = if m.extra == 1 then -1 elseif m.extra == 2 then 1 else 0
	return m.cf * CFrame.Angles(0, -t, 0) * CFrame.new(a, math.sin(t * 3) * 3, 0) * CFrame.Angles(0, 0, side * math.rad(8 + 34 * math.sin(now * 5 + m.phase)))
end

local moveParts: { BasePart }, moveTo: { CFrame } = {}, {}
local function moveAll(now: number, eye: Vector3)
	table.clear(moveParts)
	table.clear(moveTo)
	local reach = if weak then 140 else SEE
	for model, m in movers do
		if model.Parent and (m.cf.Position - eye).Magnitude < (if model.Parent.Parent == home or model:FindFirstAncestor("World") then reach else 2000) then
			local cf = poseOf(m, now)
			for d, rel in m.parts do
				table.insert(moveParts, d)
				table.insert(moveTo, cf * rel)
			end
		end
	end
	if #moveParts > 0 then
		Workspace:BulkMoveTo(moveParts, moveTo, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- ───────────────────────── scraps in the air ─────────────────────────

type Scrap = { part: Part, at: Vector3, speed: number, spin: Vector3 }
local scraps: { Scrap } = {}
local weather: any = nil
local BOX = Vector3.new(70, 40, 70)

local function setWeather(id: string)
	for _, s in scraps do
		s.part:Destroy()
	end
	table.clear(scraps)
	local look = moodOf(id)
	weather = look and look.weather
	if not weather or weak then
		return
	end
	for i = 1, weather.count do
		local p = Instance.new("Part")
		p.Name = "Scrap"
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Material = if weather.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.Color = hex(weather.colors[(i - 1) % #weather.colors + 1])
		p.Size = Vector3.new(weather.size[1], weather.size[2], weather.size[3]) * (0.7 + math.random() * 0.6)
		p.Parent = Workspace.CurrentCamera
		table.insert(scraps, {
			part = p, at = Vector3.new(math.random(), math.random(), math.random()) * BOX, speed = 0.7 + math.random() * 0.6,
			spin = Vector3.new(math.random() * 3, math.random() * 3, math.random() * 3),
		})
	end
end

local function moveScraps(now: number, eye: Vector3)
	if #scraps == 0 then
		return
	end
	table.clear(moveParts)
	table.clear(moveTo)
	for i, s in scraps do
		local x = s.at.X + math.sin(now * 0.7 + i) * weather.drift + now * weather.wind
		local y = s.at.Y - now * weather.fall * s.speed
		-- keep them in a box around the eye
		local at = Vector3.new(
			(x - eye.X) % BOX.X + eye.X - BOX.X / 2, (y - eye.Y) % BOX.Y + eye.Y - BOX.Y / 2, (s.at.Z - eye.Z) % BOX.Z + eye.Z - BOX.Z / 2
		)
		table.insert(moveParts, s.part)
		table.insert(moveTo, CFrame.new(at) * CFrame.Angles(s.spin.X * now, s.spin.Y * now, s.spin.Z * now))
	end
	Workspace:BulkMoveTo(moveParts, moveTo, Enum.BulkMoveMode.FireCFrameChanged)
end

-- ───────────────────────── coming and going ─────────────────────────

local function skyline(id: string)
	local far = Workspace:FindFirstChild("Skyline") :: Folder
	for _, old in far:GetChildren() do
		if old.Name ~= id then
			old.Parent = skies
		end
	end
	local sky = skies and skies:FindFirstChild(id)
	if sky then
		sky.Parent = far
	end
end

local function goTo(id: string)
	here = id
	skyline(id)
	repaint(id)
	setWeather(id)
	setWall(id)
end

local function watch(root: Instance, id: (Instance) -> string)
	local function add(d: Instance)
		dress(d, id(d))
		if d:IsA("BasePart") then
			addMoving(d)
		end
	end
	root.DescendantAdded:Connect(add)
	root.DescendantRemoving:Connect(dropMoving)
	for _, d in root:GetDescendants() do
		add(d)
	end
end

local function areaOf(d: Instance): string
	local up: Instance? = d
	while up and up.Parent and up.Parent ~= home and up.Parent.Name ~= "Skyline" do
		up = up.Parent
	end
	return if up then up.Name else HUB
end

-- Weak phones: chosen by the player, or found out by counting frames for a while.
local function setWeak(on: boolean)
	if on == weak then
		return
	end
	weak = on
	for _, area in home:GetChildren() do
		for _, d in area:GetDescendants() do
			if d:IsA("PointLight") then
				local _, at = groupOf(d)
				d.Enabled = not weak and at <= (shown[area.Name] or 0)
			elseif d:IsA("BasePart") then
				local group = groupOf(d)
				if group and isSmall(d, group) then
					d.LocalTransparencyModifier = if weak then 1 else 0
				end
			end
		end
	end
	setWeather(here)
	lit.mix = -1
end

local function step(now: number, dt: number, mix: number): number
	local camera = Workspace.CurrentCamera
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local eye = camera.CFrame.Position
	local at = if root then root.CFrame.Position else eye
	local area = Content.areas[math.clamp(math.round(at.X / 1500) + 1, 1, #Content.areas)]
	if area.id ~= here and home:FindFirstChild(area.id) then
		goTo(area.id)
		mix = wanted(at)
	end
	local want = wanted(at)
	mix = if math.abs(want - mix) < 0.004 then want else mix + (want - mix) * math.min(1, dt * 1.8)
	shine(here, mix)
	soak(now)
	fall(now)
	return mix
end

function World.start()
	home = Workspace:WaitForChild("World")
	skies = ReplicatedStorage:FindFirstChild("WorldSky")
	local far = Instance.new("Folder")
	far.Name = "Skyline"
	far.Parent = Workspace
	for _, area in Content.areas do
		shown[area.id] = 0
	end
	watch(home, areaOf)
	watch(far, areaOf)
	goTo(HUB)
	gates()

	State.ready(function()
		local function read()
			for _, area in Content.areas do
				local mine = save(area.id)
				local percent = if mine then mine.colour else 0
				if percent < shown[area.id] or (percent > shown[area.id] and Run.area ~= area.id) then
					World.colour(area.id, percent)
				end
				setWall(area.id)
			end
			gates()
		end
		State.on("areas", read)
		read()
	end)
	Run.on("clear", function(e)
		if Run.area and e.colour then
			World.colour(Run.area, e.colour, Vector3.new(e.x, 0, e.z))
		end
	end)
	Run.on("barrier", function(e)
		local id = Run.area
		if not id then
			return
		end
		cracks[id] = e.crack
		if e.hp <= 0 then
			breakWall(id)
		else
			setWall(id)
		end
	end)

	local mix, tick, frames, slow, since = 1, 0, 0, 0, os.clock()
	RunService.Heartbeat:Connect(function(dt)
		local now = os.clock()
		mix = step(now, dt, mix)
		-- moving scenery needs no more than 30 pictures a second
		tick += dt
		if tick >= (if weak then 1 / 15 else 1 / 30) then
			tick = 0
			local eye = Workspace.CurrentCamera.CFrame.Position
			moveAll(now, eye)
			moveScraps(now, eye)
		end
		frames += 1
		if now - since > 5 then
			slow = if frames / (now - since) < 27 then slow + 1 else 0
			frames, since = 0, now
			local choice = State.view and State.view.settings.effects
			setWeak(choice == "light" or (choice ~= "full" and (weak or slow >= 3)))
		end
	end)
end

return World
