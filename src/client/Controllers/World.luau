--!strict
-- The world as this player sees it. Pages stay blank until waves are cleared, then colour runs out from where the last
-- enemy fell. Also the colours of the terrain, the light of each area and the skyline. The rest is in Looks/Areas: Seals,
-- Motion (scenery), Folk (people), Air (scraps, motes, mist) and Sight (houses that stand before the camera). How the parts
-- are named: src/world/init.luau.
local MaterialService = game:GetService("MaterialService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Ease = require(Shared.Kit.Ease)
local Areas = Shared.Looks.Areas
local Air = require(Areas.Air)
local Folk = require(Areas.Folk)
local Light = require(Areas.Light)
local Motion = require(Areas.Motion)
local Paint = require(Areas.Paint)
local Seals = require(Areas.Seals)
local Sight = require(Areas.Sight)
local Run = require(script.Parent.RunView)
local Sound = require(script.Parent.Sound)
local Stage = require(script.Parent.Stage)
local State = require(script.Parent.State)
local Tempo = require(script.Parent.Tempo)

local START = 1.2 -- seconds before the colour sets out: the wall that bursts at the end of a wave comes first
local WAVE = 95 -- studs a second the colour travels
local SOAK = 0.5 -- seconds one object takes to fill with colour
local STEPS = 4 -- in so many steps, because every change of a part costs time
local HOP = 170 -- studs from the middle of the wave, up to there things hop as the colour hits them
local FADE = 3 -- seconds from one light to the next
local HUB = Content.openAreas[1].id

local World = {}

local home: Instance = nil :: any -- Workspace.World
local skies: Instance? = nil -- ReplicatedStorage.WorldSky
local here = HUB -- the area the player stands in
local shown: { [string]: number } = {} -- how much of each area is painted, 0 to 100
local weak = false -- drop small decoration, lamps and most of what drifts
local dark = false -- after sunset, when windows and lamps are lit
local nightly: { [Instance]: string } = {} -- windows, lamps and motes, and the area they are in

-- the look file of an area: its light and what drifts in its air
local PLAIN = { light = { base = "day" } }
local function planOf(id: string): any
	local file = Areas:FindFirstChild(id)
	return if file then require(file) :: any else PLAIN
end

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
			color = Paint.of(slot :: string, color, mat, true), blank = Paint.of(slot :: string, color, mat, false), neon = mat == "neon" and slot ~= "keep",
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

-- What this phone leaves out: small things if it is weak, and the chains on the gate of a land that is open
local function leftOut(d: Instance, group: Instance): boolean
	local gate = Content.area[string.match(group.Name, "^Lock_(%w+)$") or ""]
	return if gate then gate.open else weak and isSmall(d, group)
end

-- Parts come and go while the player walks, so everything a part needs is done here, each time it arrives
local function dress(d: Instance, id: string)
	local group, at = groupOf(d)
	if not group then
		return
	end
	if at > 0 or nightly[d] then
		paint(d, if at <= Paint.restored(shown[id] or 0, Config.World) then 1 else 0)
	end
	if d:IsA("BasePart") and leftOut(d, group) then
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

type Soak = { from: number, parts: { Instance }, rest: { [Instance]: CFrame }, mix: number }
local soaking: { Soak } = {}

-- Paints area id up to percent, starting at from (world position). It never goes back, except after a rebirth.
function World.colour(id: string, percent: number, from: Vector3?)
	local before = shown[id] or 0
	shown[id] = percent
	if percent <= before or not from or id ~= here then
		if percent ~= before then
			repaint(id)
			if id == here then
				Folk.show(percent)
			end
		end
		return
	end
	-- people come home behind the colour
	task.delay(2.5, function()
		if id == here then
			Folk.show(shown[id])
		end
	end)
	local low, high = Paint.restored(before, Config.World), Paint.restored(percent, Config.World)
	local now = os.clock()
	for _, root in rootsOf(id) do
		for _, group in root:GetDescendants() do
			local at: any = if group:IsA("Model") then group:GetAttribute("At") else nil
			if at and at > low and at <= high then
				local far = ((group :: Model):GetPivot().Position - from).Magnitude
				local soak: Soak = { from = now + START + math.min(far / WAVE, 5), parts = group:GetDescendants(), rest = {}, mix = 0 }
				if far < HOP and group.Parent and group.Parent.Name ~= "Move" and root.Parent == home then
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
			local mix = math.ceil(x * STEPS) / STEPS
			if mix > s.mix then
				s.mix = mix
				for _, d in s.parts do
					paint(d, mix)
				end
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

-- ───────────────────────── the land ─────────────────────────

local ground: any = nil -- the Terrain, if it can be painted here
local painted = -1 -- the percent the land shows now
local flow = -1 -- the percent the colour has reached on its way over the land
local laid = "" -- the place and the mix the terrain has been given
local SPREAD = 3 -- seconds the colour takes to run over the land
local WHOLE = 80 -- from this percent on, the land has all of its colour

-- Paints the terrain for the area the player is in. Its colours belong to this screen only.
local function paintLand(percent: number)
	local land = planOf(here).land
	if not ground or not land or percent == painted then
		return
	end
	painted, flow = percent, percent
	local part = math.min(1, percent / WHOLE)
	if laid == `{here} {part}` then
		return
	end
	laid = `{here} {part}`
	for list, names in land do
		if type(names) == "table" then
			for name, text in names do
				local hex, slot = string.match(text, "^(%x+) (%w+)$")
				local whole = Color3.fromHex(hex :: string)
				local mix = if list == "home" then 1 else part
				ground:SetMaterialColor((Enum.Material :: any)[name], Paint.blank(slot :: string, whole):Lerp(whole, mix))
			end
		end
	end
	if land.water then
		ground.WaterColor = Color3.fromHex("DAD6DC"):Lerp(Color3.fromHex(land.water), if here == HUB then 1 else part)
	end
end

-- twelve small steps instead of one every frame
local function soakLand(dt: number)
	local want = shown[here] or 0
	if painted ~= want then
		local step = 100 * dt / SPREAD
		flow = if math.abs(want - flow) <= step then want else flow + step * math.sign(want - flow)
		if flow == want or math.abs(flow - painted) >= 8 then
			paintLand(flow)
		end
	end
end

-- ───────────────────────── the seals ─────────────────────────

-- Is there a finished seal near this place? Where there is none, the fight draws a plain one.
function World.seal(x: number, z: number): boolean
	return Seals.at(x, z)
end

local function sealFacts(e: any): (number, number)
	local area = Content.area[Run.area or here]
	return e.x or area.origin.x + area.barrier.x, e.z or area.barrier.z
end

-- ───────────────────────── light ─────────────────────────

local ORDER = { "day", "evening", "sunset", "night", "" }
local chosen = "" -- a preset picked by hand. "" lets every area use its own light
local tier = 1 -- how often this land has come back: 1 its own light, 2 golden evening, 3 night
local LATER = { "", "evening", "night" }
local goal = "" -- the light we are heading for, in words
local from: any, to: any, began = nil, nil, 0
local seen: any = nil -- the light on the screen

-- "day", "evening", "sunset" or "night" everywhere on this screen, or "" for each area's own light. Setting the attribute Light on
-- Workspace does the same for everybody. In Studio the L key walks through them.
function World.light(preset: string)
	chosen = if preset ~= "" and Light.presets[preset] then preset else ""
end

-- The same places in other light, to compare them on the screen: a lower sun with longer shadows, and a cooler, darker evening
local TRIES: { any } = {
	false,
	{ clock = 16.4, latitude = 55.3, from = { -0.776, 0.346, 0.527 }, brightness = 4.6, top = "FFB464" },
	{ brightness = 3.4, top = "FFD8A8", ambient = "30344E", outdoor = "48547E", air = { haze = 2.18, glare = 0.45 }, tone = { contrast = 0.14 } },
}
local try = 1

-- 1 = each area's own light, 2 and 3 = the other two. Only on this screen (buttons in the TEST tab)
function World.tryLight(n: number)
	try = math.clamp(n, 1, #TRIES)
end

-- ───────────────────────── wall blocks ─────────────────────────

local variants: { MaterialVariant } = {} -- the block materials
local SIZES = { Paint.BLOCKS.studs, 16, 32, 0 }
local size = 1

-- 0 takes the block materials away on this screen: the walls then show their plain stone
local function showBlocks(studs: number)
	for _, variant in variants do
		variant.Parent = if studs > 0 then MaterialService else nil
		if studs > 0 then
			variant.StudsPerTile = studs
		end
	end
end

-- Goes on to the next size of the wall blocks, and after the last to plain stone. Gives the studs of one picture, 0 for
-- plain stone. Only on this screen (a button in the TEST tab)
function World.tryBlocks(): number
	size = size % #SIZES + 1
	showBlocks(SIZES[size])
	return SIZES[size]
end

-- Studio draws the blocks straight from their pictures. A published game needs a pack that Roblox makes of them, and when
-- that fails (it did for many games from 23 December 2026) such walls are black or bare. So players see plain stone, which
-- always works, until the server sets the attribute Blocks on Workspace
local function startBlocks()
	for _, name in Paint.BLOCKS.names do
		local variant = MaterialService:WaitForChild(name, 30)
		if variant then
			table.insert(variants, variant :: MaterialVariant)
		end
	end
	if RunService:IsStudio() then
		return
	end
	local function read()
		showBlocks(if Workspace:GetAttribute("Blocks") then Paint.BLOCKS.studs else 0)
	end
	Workspace:GetAttributeChangedSignal("Blocks"):Connect(read)
	read()
end

local aimed: { [any]: boolean } = {}
local function lightOf(spec: any): any
	local mood = Light.of(spec, if TRIES[try] and spec ~= "blank" then TRIES[try] else nil)
	if not aimed[mood] then
		aimed[mood] = true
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

-- the forge and the summon show have their own set, light and camera while they are open
local library: any = nil
local function inShow(): boolean
	library = library or require(script.Parent.Parent.Library)
	local open: () -> boolean = library.holds or library.busy
	return open()
end

-- Puts the light of this place back, after a show or a cutscene changed it.
function World.refresh()
	goal = ""
end

-- The square is always whole. Past its barrier the light follows the colour of the page.
local function shine(at: Vector3, now: number)
	local look = planOf(here)
	local square = here == HUB and at.Z > Content.area[HUB].barrier.z
	local percent = if square then 100 else math.round(shown[here] or 0)
	local later = if square then "" else LATER[math.min(tier, 3)]
	local name = `{here} {square} {percent} {chosen} {later} {try}`
	if name ~= goal then
		local whole = lightOf(if chosen ~= "" then chosen elseif square then look.square elseif later ~= "" then later else look.light)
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

-- Roblox moves smoke, motes and mist by itself. When the fight slows down, they have to be told.
local function drift(rate: number)
	for d in nightly do
		if d:IsA("ParticleEmitter") then
			d.TimeScale = rate
		end
	end
	Air.drift(rate)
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

-- the air and the people of this area
local function settle()
	local plan, area = planOf(here), Content.area[here]
	Air.set(plan.life, weak)
	Folk.set(plan, Vector3.new(area.origin.x, 0, area.origin.z), shown[here] or 0, weak)
end

local function goTo(id: string)
	here = id
	skyline(id)
	repaint(id)
	settle()
	Seals.take(home, id, weak)
	painted = -1
	paintLand(shown[id] or 0)
end

local function watch(root: Instance, id: (Instance) -> string)
	local function add(d: Instance)
		if string.sub(d.Name, 1, 5) == "pane " or d:IsA("PointLight") or d:IsA("ParticleEmitter") then
			nightly[d] = id(d)
		end
		dress(d, id(d))
		if d:IsA("BasePart") then
			Motion.add(d)
			Sight.add(d)
		end
	end
	root.DescendantAdded:Connect(add)
	root.DescendantRemoving:Connect(function(d)
		nightly[d] = nil
		Motion.drop(d)
		Sight.drop(d)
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
	Seals.low(on) -- at once: the walk below would hang the small pieces of a broken seal into the air again
	settle()
	goal = ""
	-- A handful of pieces in every picture. All at once, a slow phone would stand still in the middle of its first fight,
	-- and only slow phones come here.
	task.spawn(function()
		local count = 0
		for _, area in home:GetChildren() do
			for _, d in area:GetDescendants() do
				local group = groupOf(d)
				local folder = group and group.Parent
				if not group or not folder or string.match(folder.Name, "^Barrier") then
					-- a seal sees to its own pieces
				elseif d:IsA("PointLight") or d:IsA("ParticleEmitter") then
					dress(d, area.Name)
				elseif d:IsA("BasePart") and isSmall(d, group) then
					d.LocalTransparencyModifier = if leftOut(d, group) then 1 else Sight.how(d)
				end
				count += 1
				if count % 1000 == 0 then
					task.wait()
					if weak ~= on then
						return -- changed again in the settings meanwhile, the newer walk does it
					end
				end
			end
		end
	end)
end

-- where the player stands, or the camera while there is no character
local function place(): Vector3
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return if root then root.CFrame.Position else Workspace.CurrentCamera.CFrame.Position
end

local staged = false -- a great scene has swallowed the place around the player

local function step(now: number)
	local at = place()
	local area = Content.areas[math.clamp(math.round(at.X / 1500) + 1, 1, #Content.areas)]
	if area.id ~= here and home:FindFirstChild(area.id) then
		goTo(area.id)
	end
	if not inShow() then
		shine(at, now)
	end
	soak(now)
	local gate = Run.gate
	if gate then
		local x, z = sealFacts(gate)
		Seals.lock(x, z, gate.shut ~= nil and gate.shut ~= false)
	end
	Seals.step(now, at, Workspace.CurrentCamera.CFrame.Position)
	local scene = Stage.blot() ~= nil
	if scene or staged then
		Seals.hide()
	end
	staged = scene
	-- nobody is fighting: what was broken closes again behind the player
	if not Run.area and Seals.broken() and at.Z > area.barrier.z + 4 then
		Seals.mend()
	end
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
				World.light(ORDER[(table.find(ORDER, chosen) or #ORDER) % #ORDER + 1])
			end
		end)
	end
end

function World.start()
	home = Workspace:WaitForChild("World")
	local terrain = Workspace:FindFirstChildOfClass("Terrain") :: any
	ground = if pcall(function()
		return terrain.SetMaterialColor
	end) then terrain else nil
	skies = ReplicatedStorage:FindFirstChild("WorldSky")
	local far = Instance.new("Folder")
	far.Name = "Skyline"
	far.Parent = Workspace
	for _, area in Content.areas do
		shown[area.id] = Config.World.colour
	end
	Sight.rest = function(part: BasePart): number
		local group = groupOf(part)
		return if group and leftOut(part, group) then 1 else 0
	end
	watch(home, areaOf)
	watch(far, areaOf)
	goTo(HUB)
	handLight()
	task.spawn(startBlocks)
	Motion.sound = function(name: string, at: Vector3, pitch: number)
		Sound.play("world." .. name, { at = at, pitch = pitch })
	end
	Folk.sound = Motion.sound

	State.ready(function()
		local function read()
			for _, area in Content.areas do
				local mine = save(area.id)
				local percent = if mine then mine.colour else Config.World.colour -- a land has no save before its first win
				if percent < shown[area.id] or (percent > shown[area.id] and Run.area ~= area.id) then
					World.colour(area.id, percent)
				end
			end
		end
		State.on("areas", read)
		read()
	end)
	Run.on("clear", function(e)
		if Run.area and e.colour then
			World.colour(Run.area, e.colour, Vector3.new(e.x, 0, e.z))
		end
		Folk.cheer(place(), 5)
	end)
	Run.on("enter", function(e)
		tier = e.tier or 1
		Seals.mend()
	end)
	Run.on("barrier", function(e)
		local x, z = sealFacts(e)
		if Seals.hit(x, z, e.crack or 0, e.hp, place()) and e.hp <= 0 then
			Folk.cheer(place(), 5)
		end
	end)

	local tick, frames, slow, since = 0, 0, 0, os.clock()
	local last = place()
	local clock, rate = since, 1 -- the clock of all that lives out there: it slows down with the lessons of the first fight
	RunService.Heartbeat:Connect(function(dt)
		local now = os.clock()
		clock += dt * Tempo.rate
		if rate ~= Tempo.rate then
			rate = Tempo.rate
			drift(rate)
		end
		step(now)
		-- moving scenery needs no more than 30 pictures a second
		tick += dt
		if tick >= (if weak then 1 / 20 else 1 / 30) then
			local eye, me = Workspace.CurrentCamera.CFrame.Position, place()
			local run = (me - last) * Vector3.new(1, 0, 1) / tick
			local speed = if run.Magnitude < 90 then run.Magnitude else 0 -- a jump to another area is not running
			Motion.step(clock, tick * rate, eye, me, speed, weak)
			Folk.step(clock, tick * rate, eye, me, speed)
			if not inShow() then
				if not Stage.busy() then
					Sight.step(now, eye, me)
				end
				if speed > 9 and not weak then
					Air.kick(me - Vector3.new(0, 2.7, 0), run.Unit * -1, clock)
				end
				Air.step(clock, eye)
			end
			flicker(clock)
			soakLand(tick)
			tick, last = 0, me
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
