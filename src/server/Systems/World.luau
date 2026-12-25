--!strict
-- Moves players between areas. Built areas are models in Workspace.World named after the area id; one that is missing
-- from the place file is built here, and an area without scenery gets a plain floor. Local x and z are the same in every area.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared.Content)
local Shapes = require(Shared.Rules.Shapes)
local Types = require(Shared.Types)

type Area = Types.Area

local World = {}
World.plain = {} :: { string } -- areas that only have the plain floor

local function floor(area: Area): Model
	local model = Instance.new("Model")
	model.Name = area.id
	local function slab(name: string, x: number, z: number, w: number, d: number, y: number, color: Color3)
		local p = Instance.new("Part")
		p.Name, p.Anchored = name, true
		p.Size = Vector3.new(w, 4, d)
		p.CFrame = CFrame.new(area.origin.x + x, y - 2, area.origin.z + z)
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = model
	end
	slab("Ground", 0, -50, 420, 420, 0, Color3.fromHex("EFE7D3"))
	for i, ring in area.rings do
		slab("Circle" .. i, ring.x, ring.z, area.ringRadius * 2, area.ringRadius * 2, 0.05, Color3.fromHex("DCD0B4"))
	end
	return model
end

local function folder(parent: Instance, name: string): Instance
	local found = parent:FindFirstChild(name)
	if found then
		return found
	end
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

function World.start()
	for _, service in { Workspace, StarterGui } :: { Instance } do -- what the place file shows before Play: tools/world/first.luau
		local first = service:FindFirstChild("FirstLook")
		if first then
			first:Destroy()
		end
	end
	local home = folder(Workspace, "World")
	local build = ServerStorage:FindFirstChild("WorldBuild")
	if build and build:IsA("ModuleScript") then
		local ok, why = pcall(function()
			(require :: any)(build).missing(home, folder(ReplicatedStorage, "WorldSky"))
		end)
		if not ok then
			warn(`[Blank Page Nights] an area could not be built: {why}`)
		end
	end
	for _, area in Content.areas do
		if area.open and not home:FindFirstChild(area.id) then
			floor(area).Parent = home
			table.insert(World.plain, area.id)
		end
	end
end

function World.root(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

-- Where a player stands: world x, z, and the way they face in degrees.
function World.where(player: Player): (number?, number, number)
	local root = World.root(player)
	if not root then
		return nil, 0, 0
	end
	local at, look = root.CFrame.Position, root.CFrame.LookVector
	return at.X, at.Z, Shapes.faceTo(0, 0, look.X, look.Z)
end

-- Loads a place where the player will be soon.
function World.ahead(player: Player, area: Area, x: number, z: number)
	task.spawn(function()
		pcall(function()
			player:RequestStreamAroundAsync(Vector3.new(area.origin.x + x, area.arrive.y, area.origin.z + z), 8)
		end)
	end)
end

-- Loads the place around the goal first, then moves, so nobody drops through a floor that is not there yet.
function World.move(player: Player, area: Area, x: number, z: number, face: number, done: (() -> ())?)
	task.spawn(function()
		local goal = CFrame.new(area.origin.x + x, area.arrive.y + 1, area.origin.z + z) * CFrame.Angles(0, math.rad(face), 0)
		pcall(function()
			player:RequestStreamAroundAsync(goal.Position, 4)
		end)
		local character = player.Character
		local root = World.root(player)
		if character and root then
			root.AssemblyLinearVelocity = Vector3.zero
			character:PivotTo(goal)
		end
		if done then
			done()
		end
	end)
end

-- To where people arrive in an area, a little apart so they do not stand in each other.
function World.arrive(player: Player, area: Area, done: (() -> ())?)
	local side = (player.UserId % 7 - 3) * 3
	World.move(player, area, area.arrive.x + side, area.arrive.z, area.arrive.face, done)
end

return World
