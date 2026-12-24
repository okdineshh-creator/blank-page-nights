--!strict
-- The world as this player sees it. Pages stay blank until waves are cleared, then colour runs out from where the last
-- enemy fell. Also the barrier, the light of each area, falling scraps, the skyline, and everything that swings or floats.
-- Nothing here is sent to anybody. How the parts are named: src/world/init.luau.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared.Content)
local Ease = require(Shared.Kit.Ease)
local Areas = Shared.Looks.Areas
local Air = require(Areas.Air)
local Light = require(Areas.Light)
local Paint = require(Areas.Paint)
local Run = require(script.Parent.RunView)
local State = require(script.Parent.State)

local WAVE = 95 -- studs a second the colour travels
local SOAK = 0.5 -- seconds one object takes to fill with colour
local SEE = 420 -- studs, things further away do not move
local FADE = 3 -- seconds from one light to the next
local SHY = 20 -- studs, closer than this and a paper crane takes off
local HUB = Content.openAreas[1].id

local World = {}

local home: Instance = nil :: any -- Workspace.World
local skies: Instance? = nil -- ReplicatedStorage.WorldSky
local here = HUB -- the area the player stands in
local shown: { [string]: number } = {} -- how much of each area is painted, 0 to 100
local weak = false -- drop small decoration, lamps and most of what drifts
local dark = false -- after sunset, when windows and lamps are lit
local nightly: { [Instance]: string } = {} -- windows, lamps and motes, and the area they are in

local function save(id: string): any
	local view = State.view
	return view and view.areas and view.areas[id]
end

-- ───────────────────────── paint ─────────────────────────

type Look = { color: Color3, blank: Color3, neon: boolean, flat: boolean, pane: boolean }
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
			flat = slot == "ground" or slot == "path" or slot == "water", pane = slot == "pane",
		}
		looks[name] = look
	end
	return look
end

-- mix: 0 blank, 1 whole
local function paint(d: Instance, mix: number)
	if d:IsA("PointLight") then
		d.Enabled = mix > 0.5 and not weak and (dark or d.Name ~= "Lamp")
		return
	elseif d:IsA("ParticleEmitter") then
		d.Enabled = mix > 0.5 and not weak
		return
	end
	local look = lookOf(d.Name)
	if not look then
		return
	elseif d:IsA("BasePart") then
		local lit = look.pane and dark
		d.Color = look.blank:Lerp(if lit then Paint.LIT else look.color, mix)
		if look.neon or look.pane then
			d.Material = if mix > 0.5 and (lit or look.neon) then Enum.Material.Neon else Enum.Material.SmoothPlastic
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
	if at > 0 or nightly[d] then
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

local ORDER = { "day", "sunset", "night", "" }
local chosen = "" -- a preset picked by hand. "" lets every area use its own light
local goal = "" -- the light we are heading for, in words
local from: any, to: any, began = nil, nil, 0
local seen: any = nil -- the light on the screen

-- "day", "sunset" or "night" everywhere on this screen, or "" for each area's own light. Setting the attribute Light on
-- Workspace does the same for everybody. In Studio the L key walks through them.
function World.light(preset: string)
	chosen = if preset ~= "" and Light.presets[preset] then preset else ""
end

local aimed: { [any]: boolean } = {}
local function lightOf(spec: any): any
	local mood = Light.of(spec)
	if not aimed[spec] then
		aimed[spec] = true
		Light.aim(mood)
	end
	return mood
end

local function setDark(on: boolean)
	if on ~= dark then
		dark = on
		for d, id in nightly do
			dress(d, id)
		end
	end
end

-- The square is always whole. Past its barrier the light follows the colour of the page.
local function shine(at: Vector3, now: number)
	local look = require((Areas :: any)[here]) :: any
	local square = here == HUB and at.Z > Content.area[HUB].barrier.z
	local percent = if square then 100 else math.round(shown[here] or 0)
	local name = `{here} {square} {percent} {chosen}`
	if name ~= goal then
		local whole = lightOf(if chosen ~= "" then chosen elseif square then look.square else look.light)
		local new = if percent >= 100 then whole else Light.mix(lightOf("blank"), whole, percent / 100)
		-- a new area shows its light at once, everything else fades
		local jump = seen == nil or string.split(goal, " ")[1] ~= here
		goal, from, to, began = name, if jump then new else seen, new, now
	end
	if from then
		local x = math.min(1, (now - began) / FADE)
		seen = if x < 1 then Light.mix(from, to, Ease.smooth(x)) else to
		Light.show(seen, weak)
		setDark(seen.dark)
		if x >= 1 then
			from = nil
		end
	end
end

-- ───────────────────────── things that move ─────────────────────────

type Mover = {
	cf: CFrame, kind: string, amount: number, period: number, phase: number, extra: number, parts: { [BasePart]: CFrame },
	since: number, -- when a shy one took off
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
			phase = n("Phase") * math.pi * 2, extra = n("Extra"), parts = {}, since = -1000,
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
	-- fly and flee beat their wings. extra 1 and 2 are the left and right wing
	local side = if m.extra == 1 then -1 elseif m.extra == 2 then 1 else 0
	if m.kind == "flee" then
		-- three rounds in the air, then back to where it sat
		local x = math.clamp((now - m.since) / m.period, 0, 1)
		local up = math.sin(math.pi * x)
		local flap = if x > 0 and x < 1 then math.rad(30 * math.sin(now * 14)) else 0
		return m.cf * CFrame.new(0, a * up, 0) * CFrame.Angles(0, -math.pi * 6 * Ease.smooth(x), 0) * CFrame.new(a * 0.7 * up, 0, 0) * CFrame.Angles(0, 0, side * flap)
	end
	return m.cf * CFrame.Angles(0, -t, 0) * CFrame.new(a, math.sin(t * 3) * 3, 0) * CFrame.Angles(0, 0, side * math.rad(8 + 34 * math.sin(now * 5 + m.phase)))
end

local moveParts: { BasePart }, moveTo: { CFrame } = {}, {}
local function moveAll(now: number, eye: Vector3, me: Vector3)
	table.clear(moveParts)
	table.clear(moveTo)
	local reach = if weak then 140 else SEE
	for model, m in movers do
		if m.kind == "flee" and now - m.since > m.period + 0.2 then
			if now - m.since < m.period + 3 or (m.cf.Position - me).Magnitude > SHY then
				continue -- it sits still
			end
			m.since = now
		end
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

-- ───────────────────────── lanterns ─────────────────────────

local flames: { [PointLight]: number } = {} -- lamps near the player, and how bright they are at rest

-- finds the lamps near the player, every few seconds
local function findFlames(eye: Vector3)
	for lamp, rest in flames do
		lamp.Brightness = rest
	end
	table.clear(flames)
	if weak or not dark then
		return
	end
	local n = 0
	for d in nightly do
		if d.Name == "Lamp" and n < 12 and ((d.Parent :: BasePart).CFrame.Position - eye).Magnitude < 90 then
			flames[d :: PointLight] = (d :: PointLight).Brightness
			n += 1
		end
	end
end

local function flicker(now: number)
	local i = 0
	for lamp, rest in flames do
		i += 1
		lamp.Brightness = rest * (0.92 + 0.1 * math.sin(now * 5 + i * 1.7) * math.sin(now * 3.1 + i))
	end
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
	Air.set((require((Areas :: any)[id]) :: any).life, weak)
	setWall(id)
end

local function watch(root: Instance, id: (Instance) -> string)
	local function add(d: Instance)
		if string.sub(d.Name, 1, 5) == "pane " or d:IsA("PointLight") or d:IsA("ParticleEmitter") then
			nightly[d] = id(d)
		end
		dress(d, id(d))
		if d:IsA("BasePart") then
			addMoving(d)
		end
	end
	root.DescendantAdded:Connect(add)
	root.DescendantRemoving:Connect(function(d)
		nightly[d] = nil
		dropMoving(d)
	end)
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
			if d:IsA("PointLight") or d:IsA("ParticleEmitter") then
				dress(d, area.Name)
			elseif d:IsA("BasePart") then
				local group = groupOf(d)
				if group and isSmall(d, group) then
					d.LocalTransparencyModifier = if weak then 1 else 0
				end
			end
		end
	end
	Air.set((require((Areas :: any)[here]) :: any).life, weak)
	goal = ""
end

-- where the player stands, or the camera while there is no character
local function place(): Vector3
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return if root then root.CFrame.Position else Workspace.CurrentCamera.CFrame.Position
end

local function step(now: number)
	local at = place()
	local area = Content.areas[math.clamp(math.round(at.X / 1500) + 1, 1, #Content.areas)]
	if area.id ~= here and home:FindFirstChild(area.id) then
		goTo(area.id)
	end
	shine(at, now)
	soak(now)
	fall(now)
end

-- the light can be picked by hand, to look at the presets
local function handLight()
	local function read()
		World.light(tostring(Workspace:GetAttribute("Light") or ""))
	end
	Workspace:GetAttributeChangedSignal("Light"):Connect(read)
	read()
	if RunService:IsStudio() then
		UserInputService.InputBegan:Connect(function(input, busy)
			if not busy and input.KeyCode == Enum.KeyCode.L then
				World.light(ORDER[(table.find(ORDER, chosen) or 4) % 4 + 1])
			end
		end)
	end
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
	handLight()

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

	local tick, frames, slow, since = 0, 0, 0, os.clock()
	RunService.Heartbeat:Connect(function(dt)
		local now = os.clock()
		step(now)
		-- moving scenery needs no more than 30 pictures a second
		tick += dt
		if tick >= (if weak then 1 / 15 else 1 / 30) then
			tick = 0
			local eye = Workspace.CurrentCamera.CFrame.Position
			moveAll(now, eye, place())
			Air.step(now, eye)
			flicker(now)
		end
		frames += 1
		if now - since > 5 then
			slow = if frames / (now - since) < 27 then slow + 1 else 0
			frames, since = 0, now
			findFlames(Workspace.CurrentCamera.CFrame.Position)
			local choice = State.view and State.view.settings.effects
			setWeak(choice == "light" or (choice ~= "full" and (weak or slow >= 3)))
		end
	end)
end

return World
