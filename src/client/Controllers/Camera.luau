--!strict
-- The camera keeps Roblox's own feel, set back far enough to see a whole fight. Also walks the player's
-- character while auto-farm is on, unless they steer themselves: to the enemies, the loot and the next wall. In a race
-- (Rules/Race) it dashes from circle to circle for everybody, and whoever steers is just as fast.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Ease = require(Shared.Kit.Ease)
local Try = require(Shared.Util.Try)
local Run = require(script.Parent.RunView)
local Tempo = require(script.Parent.Tempo)

local FAR = 26 -- studs behind the player
local KEEP = 22 -- studs auto-farm stays away from an enemy
local THERE = 14 -- this close to the middle of the circle a dash is over
local LENS, CLOSER = 70, 58 -- how wide the camera sees, and while the world is slow
local EAVES, NEAR = 7, 45 -- the roof of the smithy ends this far in front of its sign; further away than NEAR it hides nothing

local Camera = {}
local me = Players.LocalPlayer
local controls: any = nil
local Drops: any, Stage: any, Sound: any = nil, nil, nil
local pace = 0 -- the walking speed the character has now
local slow = 0 -- 0 to 1, how far the camera has moved in on a lesson
local onward = Vector3.new(0, 0, -1) -- the way of the last step of a dash
local held = false -- a scene had the camera in the last frame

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

-- Where a race leads right now, nil = there. While the next level is on its way, straight on.
local function dash(at: Vector3): Vector3?
	local race = Run.race
	if not race then
		return nil
	elseif not race.x or not race.z then
		return at + onward * 20
	end
	local to = Vector3.new(race.x, 0, race.z)
	return if (to - at).Magnitude > THERE then Run.way(at, to) else nil
end

local function hurry(human: Humanoid, on: boolean)
	local want = (if on then Config.Race.speed else StarterPlayer.CharacterWalkSpeed) * math.max(Tempo.rate, 0.1)
	if want ~= pace then
		pace = want
		human.WalkSpeed = want
	end
end

-- While the world is slow the camera moves in a little. A scene has the camera for itself.
local function lens(dt: number)
	local want = if Tempo.rate < 1 then 1 else 0
	if slow ~= want and not (Stage and Stage.busy()) then
		slow += math.clamp(want - slow, -dt * 5, dt * 4)
		local camera = Workspace.CurrentCamera
		if camera then
			camera.FieldOfView = LENS + (CLOSER - LENS) * Ease.smooth(slow)
		end
	end
end

-- The forge gives the camera back to where it stood, and for somebody in front of the smithy that may be under its roof, behind
-- the posts. Then the camera turns, no further than it has to, until it stands outside.
function Camera.clear(camera: Camera, root: BasePart)
	local world = Workspace:FindFirstChild("World")
	local town = world and world:FindFirstChild(Content.areas[1].id)
	local spots = town and town:FindFirstChild("Spots")
	local smithy = spots and spots:FindFirstChild("forge")
	if not (smithy and smithy:IsA("BasePart")) or (smithy.CFrame.Position - root.CFrame.Position).Magnitude > NEAR then
		return
	end
	local head, front = root.CFrame.Position + Vector3.new(0, 1.5, 0), smithy.CFrame.LookVector
	local look, far = camera.CFrame.LookVector, math.clamp((camera.CFrame.Position - head).Magnitude, 10, 40)
	for i = 0, 24 do
		local turn = (i + 1) // 2 * (if i % 2 == 0 then -15 else 15) -- 0, 15, -15, 30, -30 ...
		local way = CFrame.Angles(0, math.rad(turn), 0) * look
		local at = head - way * far
		if (at - smithy.CFrame.Position):Dot(front) > EAVES then
			if i > 0 then
				camera.CFrame = CFrame.lookAt(at, head)
			end
			return
		end
	end
end

local function walk(dt: number)
	lens(dt)
	local camera = Workspace.CurrentCamera
	local taken = camera ~= nil and camera.CameraType == Enum.CameraType.Scriptable
	local given = held and not taken
	held = taken
	if Tempo.rate < 1 and Sound then
		Sound.lesson()
	end
	local character = me.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not human or not (root and root:IsA("BasePart")) then
		return
	end
	if given and camera and Run.phase == "hub" then
		Camera.clear(camera, root)
	end
	local still = Run.phase == "down" or Run.phase == "hub"
	local at = Vector3.new(root.CFrame.Position.X, 0, root.CFrame.Position.Z)
	local ahead = if still then nil else dash(at)
	hurry(human, ahead ~= nil)
	if still or not (Run.auto or Run.race) or steering() then
		return
	end
	local to = ahead or goal(at)
	if ahead and (ahead - at).Magnitude > 1 then
		onward = (ahead - at).Unit
	end
	if to then
		local way = Vector3.new(to.X - at.X, 0, to.Z - at.Z)
		if way.Magnitude > 1 then
			me:Move(way.Unit, false)
		end
	end
end

-- Sets the distance once per life; after that the player may zoom as they like.
local function back()
	pace = StarterPlayer.CharacterWalkSpeed -- a new body walks at the usual speed
	me.CameraMaxZoomDistance = FAR
	me.CameraMinZoomDistance = FAR
	task.wait(0.2)
	me.CameraMaxZoomDistance = 40
	me.CameraMinZoomDistance = 10
end

function Camera.start()
	Drops, Stage, Sound = Try.load(script.Parent, "Drops"), Try.load(script.Parent, "Stage"), Try.load(script.Parent, "Sound")
	local camera = Workspace.CurrentCamera
	if camera then
		camera.FieldOfView = LENS
	end
	me.CharacterAdded:Connect(back)
	if me.Character then
		task.spawn(back)
	end
	-- just after Roblox's own controls, so auto-farm's step is the one that counts
	RunService:BindToRenderStep("AutoWalk", Enum.RenderPriority.Input.Value + 1, walk)
end

return Camera
