--!strict
-- The scene when the bond between a player and their devil reaches its next stage, 1 to 4. Controllers/Pose calls it for
-- everybody nearby. The pictures and sounds are in Common/bond.luau.
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Content = require(ReplicatedStorage.Shared.Content)
local Feel = require(script.Parent.Common.Feel)
local Pose = require(script.Parent.Parent.Controllers.Pose)

local Bond = {}

function Bond.play(player: Player, beast: string, stage: number)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root or stage < 1 then
		return
	end
	local human = (character :: Model):FindFirstChildOfClass("Humanoid")
	local down = root.Size.Y / 2 + (if human then math.max(human.HipHeight, 0) else 2)
	local last = root.CFrame
	local function middle(): CFrame -- stays where it was if the player leaves
		last = if root.Parent then root.CFrame else last
		return last
	end
	local function feet(): Vector3
		return middle().Position - Vector3.new(0, down, 0)
	end
	local eye = Workspace.CurrentCamera
	local mine = player == Players.LocalPlayer
	if not mine and (not eye or (eye.CFrame.Position - last.Position).Magnitude > 150) then
		return
	end
	local row = Content.beast[beast]
	local color = Content.element[if row then row.element else "ink"]
	Feel.at(`bond{math.clamp(stage, 1, 4)}`, feet(), color, {
		mine = mine,
		target = feet,
		now = feet,
		body = middle,
		beast = function(): Vector3?
			local ok, at = pcall(Pose.from, player, "beast", "Chest")
			return if ok then at.Position else nil
		end,
	})
end

return Bond
