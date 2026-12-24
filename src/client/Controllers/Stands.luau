--!strict
-- What stands on the stations of Power Level Grinding: a target on each of them, pale while its level is closed, and the
-- names of the levels on the stairs. Every phone shows the six levels of its own player; LocalPlayer's attribute "Courts"
-- (the level before the first one shown) looks back at older ones. Who trains there is drawn by Controllers/Yard.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared.Content)
local Rules = require(Shared.Rules.Yard)
local Theme = require(Shared.Theme)
local Try = require(Shared.Util.Try)
local Painter = require(script.Parent.Painter)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

export type Stand = {
	spot: string, station: Rules.Station,
	at: CFrame, -- where the first beast stands, looking at the target
	foot: Vector3, hit: Vector3, -- under the target, and where blows land
	far: number, rig: any, fine: boolean, -- studs from the camera; fine = drawn with all its parts
	opened: number, -- os.clock of the moment it opened in front of the player
}

local Stands = {}

local MOST = { full = 52, low = 14 } -- targets at once, the nearest first
local FAR = { full = 240, low = 110 }
local FINE = { near = 46, far = 70 } -- studs within which a target gets all its parts, and loses them again
local PAD = { free = 0.36, bought = 0.9 } -- how high the stone under the target is
local TALL = 5 -- studs above its foot where blows land
local PALE = 0.22 -- how much colour a closed one has

local me = Players.LocalPlayer
local stands: { [string]: Stand } = {}
local order: { Stand } = {}
local names: { [number]: TextLabel } = {}
local Rigs: any = nil

local function spots(): Instance?
	local world = Workspace:FindFirstChild("World")
	local hub = world and world:FindFirstChild(Content.areas[1].id)
	return hub and hub:FindFirstChild("Spots")
end

local function courts(): number?
	local round = me:GetAttribute("Courts")
	return if type(round) == "number" then round else nil
end

-- A closed station can be seen but looks like paper. What Robux buy shines as soon as its level is reached.
local function colourOf(station: Rules.Station): number
	return if station.open or station.price and string.sub(station.need, 1, 5) ~= "Level" then 1 else PALE
end

-- ───────────── places ─────────────

local function standOf(part: BasePart, station: Rules.Station): Stand
	local at = part.CFrame
	local ground = (at * CFrame.new(0, 0, -Rules.reach)).Position
	local foot = ground + Vector3.new(0, if station.price then PAD.bought else PAD.free, 0)
	return { spot = part.Name, station = station, at = at, foot = foot, hit = foot + Vector3.new(0, TALL, 0), far = 0, rig = nil, fine = false, opened = 0 }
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
		local stand = standOf(part, station)
		stands[spot] = stand
		table.insert(order, stand)
		return stand
	end
	return nil
end

-- ───────────── targets ─────────────

local function build(stand: Stand, fine: boolean)
	if stand.rig then
		stand.rig:Destroy()
	end
	stand.fine = fine
	local front = Vector3.new(stand.at.Position.X, stand.foot.Y, stand.at.Position.Z)
	stand.rig = Rigs.spawn("Targets", stand.station.target.id, {
		at = CFrame.lookAt(stand.foot, front), detail = if fine then 2 else 1, colour = colourOf(stand.station), scale = 1,
	})
end

-- The save has changed: some stations may have opened, or show another level now.
local function refresh()
	local view = State.view
	if not view then
		return
	end
	local round = courts()
	for _, stand in order do
		local station = Rules.at(view, stand.spot, round)
		if station then
			local old = stand.station
			stand.station = station
			if stand.rig then
				if old.target.id ~= station.target.id then
					build(stand, stand.fine)
				end
				stand.rig:colour(colourOf(station))
				if station.open and not old.open and station.id == old.id then
					stand.opened = os.clock()
					stand.rig:play("appear")
					Sound.play("train.best", { at = stand.hit })
				end
			end
		end
	end
	local first = round or Rules.round(view)
	for i, label in names do
		label.Text = if i <= Rules.levels then `Level {first + i}` else "Rebirth"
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
	end
	table.sort(order, function(a: Stand, b: Stand)
		return a.far < b.far
	end)
	table.clear(queue)
	local most, far = if Painter.low then MOST.low else MOST.full, if Painter.low then FAR.low else FAR.full
	for i, stand in order do
		if i > most or stand.far > far then
			if stand.rig then
				stand.rig:Destroy()
				stand.rig = nil
			end
		elseif not stand.rig or stand.fine and stand.far > FINE.far or not stand.fine and stand.far < FINE.near then
			table.insert(queue, stand)
		end
	end
end

-- ───────────── the names on the stairs ─────────────

local function write(home: Instance)
	for i = 1, Rules.levels + 1 do
		local part = home:FindFirstChild(string.format("Row%02d", i))
		if part and part:IsA("BasePart") and not names[i] then
			local gui = Instance.new("SurfaceGui")
			gui.Name, gui.Adornee, gui.Face = "LevelName", part, Enum.NormalId.Front
			gui.SizingMode, gui.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, 30
			gui.LightInfluence, gui.MaxDistance, gui.ResetOnSpawn = 0, 220, false
			local label = Instance.new("TextLabel")
			label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
			label.FontFace, label.TextSize, label.TextColor3 = Theme.Font.title, 100, Theme.Color.goldPale
			local edge = Instance.new("UIStroke")
			edge.Color, edge.Thickness = Theme.Color.ink, 6
			edge.Parent = label
			label.Parent = gui
			gui.Parent = me:WaitForChild("PlayerGui")
			names[i] = label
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
		if #names <= Rules.levels then
			write(home)
		end
	end
	local next = table.remove(queue, 1)
	if next then
		build(next, next.far < FINE.near)
	end
end

function Stands.start()
	Rigs = Try.load(script.Parent, "Rigs")
	if not Rigs then
		return
	end
	Painter.each(0, step)
	for _, key in { "yard", "cleared", "rebirths" } do
		State.on(key, refresh)
	end
	me:GetAttributeChangedSignal("Courts"):Connect(refresh)
end

return Stands
