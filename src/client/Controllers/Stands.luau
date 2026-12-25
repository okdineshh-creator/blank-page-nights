--!strict
-- What stands on the hill of Power Level Grinding: for every station the player has reached its stone, its target, and on
-- the plate what to do there. The rest of the hill is bare. When a new level is reached its stations come up out of it.
-- Every phone shows the levels of its own player; LocalPlayer's attribute "Courts" (the level before the first one shown)
-- looks back at older ones. Who trains there is drawn by Controllers/Yard, the signs above by UI/Screens/Places.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared.Content)
local Pad = require(Shared.Looks.Pad)
local Levels = require(Shared.Rules.Levels)
local Rules = require(Shared.Rules.Yard)
local Theme = require(Shared.Theme)
local Try = require(Shared.Util.Try)
local Painter = require(script.Parent.Painter)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

export type Stand = {
	spot: string, station: Rules.Station, seen: boolean, -- seen = its level is reached
	at: CFrame, -- where the player stands, looking at the target
	foot: Vector3, hit: Vector3, -- under the target, and where blows land
	far: number, rig: any, pad: any, fine: boolean, -- studs from the camera; fine = drawn with all its parts
	gui: SurfaceGui?, word: string, -- on the plate
	rises: number, -- os.clock of the moment it comes up, 0 = it is there already
}

local Stands = {}

local MOST = { full = 24, low = 12 } -- stations at once, the nearest first
local FAR = { full = 240, low = 120 }
local FINE = { near = 60, far = 84 } -- studs within which a target gets all its parts, and loses them again
local TALL = 5 -- studs above its foot where blows land
local PALE = 0.3 -- how much colour a closed one has
local ONE = 0.16 -- seconds between two that come up side by side
local C, F = Theme.Color, Theme.Font

local me = Players.LocalPlayer
local stands: { [string]: Stand } = {}
local order: { Stand } = {}
local names: { [number]: { title: TextLabel, under: TextLabel } } = {}
local Rigs: any = nil

local function make(class: string, parent: Instance?, props: { [string]: any }): any
	local item: any = Instance.new(class :: any)
	for name, value in props do
		item[name] = value
	end
	item.Parent = parent
	return item
end

local function spots(): Instance?
	local world = Workspace:FindFirstChild("World")
	local hub = world and world:FindFirstChild(Content.areas[1].id)
	return hub and hub:FindFirstChild("Spots")
end

local function courts(): number?
	local round = me:GetAttribute("Courts")
	return if type(round) == "number" then round else nil
end

-- A closed one can be seen but looks like paper. What Robux buy shines as soon as its level is reached.
local function colourOf(station: Rules.Station): number
	return if station.open or station.price then 1 else PALE
end

-- ───────────── places ─────────────

local function standOf(part: BasePart, station: Rules.Station, seen: boolean): Stand
	local at = part.CFrame
	local ground = (at * CFrame.new(0, 0, -Rules.reach)).Position
	local foot = ground + Vector3.new(0, Pad.high(station.kind), 0)
	return {
		spot = part.Name, station = station, seen = seen, at = at, foot = foot, hit = foot + Vector3.new(0, TALL, 0), far = 0, rig = nil, pad = nil, fine = false,
		gui = nil, word = "", rises = 0,
	}
end

-- A walk-up sign at a station nobody can see yet would only confuse.
local function openPrompt(spot: string, on: boolean)
	local home = spots()
	local part = home and home:FindFirstChild(spot)
	local prompt = part and part:FindFirstChildOfClass("ProximityPrompt")
	if prompt and prompt.Enabled ~= on then
		prompt.Enabled = on
	end
end

-- The stand a station belongs to, or nil while that part of the world has not arrived.
function Stands.get(spot: string): Stand?
	local view = State.view
	local home = spots()
	if stands[spot] or not view or not home then
		return stands[spot]
	end
	local part = home:FindFirstChild(spot)
	local station = Rules.at(view, spot, courts())
	if part and part:IsA("BasePart") and station then
		local stand = standOf(part, station, Rules.seen(view, station))
		stands[spot] = stand
		table.insert(order, stand)
		return stand
	end
	return nil
end

-- The one whose plate this place is on. nil: none
function Stands.under(at: Vector3): Stand?
	for _, stand in order do
		local p = stand.at:PointToObjectSpace(at)
		if stand.seen and math.abs(p.X) < Pad.plate.wide / 2 and math.abs(p.Z) < Pad.plate.deep / 2 and p.Y > -2 and p.Y < 8 then
			return stand
		end
	end
	return nil
end

-- ───────────── what to do there ─────────────

-- Two short lines on the plate, and their colour.
local function wordsOf(stand: Stand): (string, string, Color3)
	local station, training = stand.station, State.view and State.view.training
	if training and training.target == station.id then
		return "Strike", "the ring", C.goldPale
	elseif station.open then
		return "Stand", "here", C.white
	elseif station.price then
		return `{station.times}x`, `{station.price} Robux`, C.goldPale
	end
	return "Win", (string.gsub(station.need, "^Win ", "")), C.oldPage
end

local function letters(parent: Instance, size: number, y: number): TextLabel
	local label: TextLabel = make("TextLabel", parent, {
		Name = "Word", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, y), Size = UDim2.new(1, 0, 0, size), BackgroundTransparency = 1, FontFace = F.title, TextSize = size,
	})
	make("UIStroke", label, { Color = C.ink, Thickness = 5 })
	return label
end

local function write(stand: Stand)
	local up, down, color = wordsOf(stand)
	local word = up .. down
	if not stand.gui then
		-- Roblox writes on the top of a part from its back to its front. So the part is turned a quarter, and the words read
		-- from left to right for everybody who comes up the hill
		local p = Pad.plate
		local part: Part = make("Part", Painter.home(), {
			Name = "Plate", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1,
			Size = Vector3.new(p.deep, 0.05, p.wide), CFrame = stand.at * CFrame.new(0, p.high - 0.02, 0) * CFrame.Angles(0, -math.pi / 2, 0),
		})
		local gui: SurfaceGui = make("SurfaceGui", part, {
			Name = "PlateWords", Face = Enum.NormalId.Top, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 30, LightInfluence = 0, MaxDistance = 130,
		})
		letters(gui, 98, 0.3) -- Roblox draws no letters larger than 100
		letters(gui, 80, 0.75)
		stand.gui, stand.word = gui, ""
	end
	if stand.word ~= word and stand.gui then
		stand.word = word
		for i, label in stand.gui:GetChildren() do
			if label:IsA("TextLabel") then
				label.Text, label.TextColor3 = if i == 1 then up else down, color
			end
		end
	end
end

-- ───────────── targets ─────────────

local function clear(stand: Stand)
	for _, rig in { stand.rig, stand.pad } do
		rig:Destroy()
	end
	if stand.gui then
		(stand.gui.Parent :: Instance):Destroy()
	end
	stand.rig, stand.pad, stand.gui = nil, nil, nil
end

local function build(stand: Stand, fine: boolean)
	local rises = stand.rises > 0
	if stand.rig then
		clear(stand)
	end
	stand.fine, stand.rises = fine, 0
	local front = Vector3.new(stand.at.Position.X, stand.foot.Y, stand.at.Position.Z)
	local face, detail = CFrame.lookAt(stand.foot, front), if fine then 2 else 1
	stand.pad = Rigs.build(Pad.sheet(stand.station.kind), { at = face - Vector3.new(0, Pad.high(stand.station.kind), 0), detail = detail, colour = 1, scale = 1 })
	stand.rig = Rigs.spawn("Targets", stand.station.target.id, { at = face, detail = detail, colour = colourOf(stand.station), scale = 1 })
	write(stand)
	if rises then
		stand.pad:play("appear")
		stand.rig:play("appear")
		Sound.play("earth.crack", { at = stand.foot, volume = 0.6 })
	end
end

-- The save has changed: some stations may have opened, a new level may be there, or older ones are shown now.
local function refresh()
	local view = State.view
	if not view then
		return
	end
	local round, now = courts(), os.clock()
	for _, stand in order do
		local station = Rules.at(view, stand.spot, round)
		if station then
			local old, seen = stand.station, Rules.seen(view, station)
			if seen and not stand.seen then
				local place = tonumber(string.match(stand.spot, "%d+$")) or 1
				stand.rises = now + ONE * ((place - 1) % Rules.each)
			end
			stand.station, stand.seen = station, seen
			if stand.rig then
				if not seen then
					clear(stand)
				elseif old.target.id ~= station.target.id then
					build(stand, stand.fine)
				end
			end
			if stand.rig then
				write(stand)
				stand.rig:colour(colourOf(station))
				if station.open and not old.open and station.id == old.id then
					stand.rig:play("appear")
					Sound.play("train.best", { at = stand.hit })
				end
			end
		end
	end
	local first = round or Rules.round(view)
	for i, name in names do
		local level = first + (i + 1) // 2
		if i > Rules.steps then
			name.title.Text, name.under.Text = "Rebirth", ""
		elseif level <= Levels.top(view) then
			name.title.Text, name.under.Text = `Level {level}`, if i % 2 == 1 then "Free stations" else "Robux stations"
		else
			name.title.Text, name.under.Text = "", ""
		end
	end
end

-- Twice a second: which ones are near enough. New ones come one after another, so that no single picture has to wait.
local queue: { Stand } = {}
local function look(eye: Vector3)
	for i = 1, Rules.levels * Rules.each do
		Stands.get(string.format("Station%02d", i))
	end
	for i = 1, Rules.reborn do
		Stands.get(`StationR{i}`)
	end
	for _, stand in order do
		stand.far = (stand.foot - eye).Magnitude
		openPrompt(stand.spot, stand.seen)
	end
	table.sort(order, function(a: Stand, b: Stand)
		return a.far < b.far
	end)
	table.clear(queue)
	local most, far, n = if Painter.low then MOST.low else MOST.full, if Painter.low then FAR.low else FAR.full, 0
	for _, stand in order do
		n += if stand.seen then 1 else 0
		if not stand.seen or n > most or stand.far > far then
			if stand.rig then
				clear(stand)
			end
		elseif not stand.rig or stand.fine and stand.far > FINE.far or not stand.fine and stand.far < FINE.near then
			table.insert(queue, stand)
		end
	end
end

-- ───────────── the names on the stairs ─────────────

local function name(home: Instance)
	for i = 1, Rules.steps + 1 do
		local part = home:FindFirstChild(string.format("Row%02d", i))
		if part and part:IsA("BasePart") and not names[i] then
			local gui = make("SurfaceGui", me:WaitForChild("PlayerGui"), {
				Name = "LevelName", Adornee = part, Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 30,
				LightInfluence = 0, MaxDistance = 220, ResetOnSpawn = false,
			})
			local title, under = letters(gui, 100, 0.36), letters(gui, 58, 0.74)
			title.TextColor3, under.TextColor3 = C.goldPale, C.white
			names[i] = { title = title, under = under }
		end
	end
	refresh()
end

local wait = 0
local function step(dt: number, eye: CFrame)
	wait -= dt
	local home = spots()
	if wait <= 0 and home and State.view then
		wait = 0.5
		look(eye.Position)
		if #names <= Rules.steps then
			name(home)
		end
	end
	local now = os.clock()
	for i, stand in queue do
		if stand.rises <= now then
			table.remove(queue, i)
			build(stand, stand.far < FINE.near)
			break
		end
	end
end

function Stands.start()
	Rigs = Try.load(script.Parent, "Rigs")
	if not Rigs then
		return
	end
	Painter.each(0, step)
	for _, key in { "yard", "cleared", "rebirths", "training" } do
		State.on(key, refresh)
	end
	me:GetAttributeChangedSignal("Courts"):Connect(refresh)
end

return Stands
