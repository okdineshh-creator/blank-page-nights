--!strict
-- The camera keeps Roblox's own feel, set back far enough to see a whole fight. Also walks the player's
-- character while auto-farm is on, unless they steer themselves: to the enemies, the loot and the next wall.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Try = require(ReplicatedStorage:WaitForChild("Shared").Util.Try)
local Run = require(script.Parent.RunView)

local FAR = 26 -- studs behind the player
local KEEP = 22 -- studs auto-farm stays away from an enemy

local Camera = {}
local me = Players.LocalPlayer
local controls: any = nil
local Drops: any = nil

-- Roblox's own movement code, to see whether the player steers.
local function steering(): boolean
	if not controls then
		local scripts = me:FindFirstChild("PlayerScripts")
		local module = Try.load(scripts, "PlayerModule")
		if module then
			controls = module:GetControls()
		end
	end
	return controls ~= nil and controls:GetMoveVector().Magnitude > 0.1
end

-- Between two rounds: pick up what lies there, then wait in front of the wall.
local function between(at: Vector3): Vector3?
	local near = if Drops then Drops.near else nil
	local loot: Vector3? = if near then near(at) else nil
	local front = loot or Run.front()
	return if front and (front - at).Magnitude > 4 then Run.way(at, front) else nil
end

local function goal(at: Vector3): Vector3?
	local centre = Run.centre
	if Run.phase == "gate" then
		return between(at)
	elseif not centre then
		return nil
	end
	local best: Vector3?, bestFar = nil, math.huge
	for _, foe in Run.enemies do
		local far = (foe.pos - at).Magnitude
		if far < bestFar then
			best, bestFar = foe.pos, far
		end
	end
	local out = Vector3.new(at.X - centre.X, 0, at.Z - centre.Z)
	if out.Magnitude > Run.radius - 6 then
		return Run.way(at, centre)
	elseif best and bestFar > KEEP + 8 then
		return best
	elseif best and bestFar < KEEP - 8 then
		local step = at - best
		return if step.Magnitude > 0.1 then at + step.Unit * 6 else centre
	end
	return nil
end

local function walk()
	local character = me.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not Run.auto or not human or not (root and root:IsA("BasePart")) or Run.phase == "down" or Run.phase == "hub" or steering() then
		return
	end
	local at = Vector3.new(root.CFrame.Position.X, 0, root.CFrame.Position.Z)
	local to = goal(at)
	if to then
		local way = Vector3.new(to.X - at.X, 0, to.Z - at.Z)
		if way.Magnitude > 1 then
			me:Move(way.Unit, false)
		end
	end
end

-- Sets the distance once per life; after that the player may zoom as they like.
local function back()
	me.CameraMaxZoomDistance = FAR
	me.CameraMinZoomDistance = FAR
	task.wait(0.2)
	me.CameraMaxZoomDistance = 40
	me.CameraMinZoomDistance = 10
end

function Camera.start()
	Drops = Try.load(script.Parent, "Drops")
	local camera = Workspace.CurrentCamera
	if camera then
		camera.FieldOfView = 70
	end
	me.CharacterAdded:Connect(back)
	if me.Character then
		task.spawn(back)
	end
	-- just after Roblox's own controls, so auto-farm's step is the one that counts
	RunService:BindToRenderStep("AutoWalk", Enum.RenderPriority.Input.Value + 1, walk)
end

return Camera
