--!strict
-- A rebirth as a scene in the world (how it looks: Fx/Yard/reborn). Whoever is reborn hangs in the well of light under the
-- Rebirth Bell: the robe loses its colour, blank pages close around them and burst, and the robe is painted again.
-- Every fifth rebirth a giant grimoire opens behind them, and the new chapter is written into it.
-- Everybody nearby sees it, but only the one who is reborn has the camera.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared.Content)
local Ease = require(Shared.Kit.Ease)
local Rules = require(Shared.Rules.Chapters)
local Try = require(Shared.Util.Try)
local Pose: any = require(script.Parent.Pose)
local Robes = require(script.Parent.Robes)
local Stage = require(script.Parent.Stage)

local BURST, BOOK = Rules.reborn.burst, Rules.reborn.book
local UP = Vector3.yAxis
local LIGHT = 1.75 -- how high the light stands in the well
local WELL = 10 -- studs from the place in front of the bell to the middle of the well
local HANG = 0.9 -- studs between the light and the feet

local Reborn = {}
local me = Players.LocalPlayer
local Sound: any = nil

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function town(): Instance?
	local world = Workspace:FindFirstChild("World")
	return world and world:FindFirstChild(Content.areas[1].id)
end

-- The ground in front of the nearest bell, facing the way people come from. One hangs in the town, one on the hill of
-- Power Level Grinding. The map marks both places, see src/world/init.luau.
local function bell(from: Vector3): CFrame?
	local here = town()
	local spots = here and here:FindFirstChild("Spots")
	local best: BasePart?, near = nil, math.huge
	for _, name in { "rebirth", "rebirthHill" } do
		local mark = spots and spots:FindFirstChild(name)
		if mark and mark:IsA("BasePart") and (mark.CFrame.Position - from).Magnitude < near then
			best, near = mark, (mark.CFrame.Position - from).Magnitude
		end
	end
	return if best then best.CFrame * CFrame.new(0, -best.Size.Y / 2, 0) else nil
end

-- The shafts of light above the well. They would wash out the colours of whoever hangs in them.
local function shafts(well: CFrame): { BasePart }
	local found: { BasePart } = {}
	local here = town()
	for _, part in if here then here:GetDescendants() else {} do
		if part:IsA("BasePart") and part.Material == Enum.Material.Neon and part.Transparency > 0.5 then
			local off = part.CFrame.Position - well.Position
			if Vector2.new(off.X, off.Z).Magnitude < 1 then
				table.insert(found, part)
			end
		end
	end
	return found
end

-- First close, and lower than the player. When the pages burst it stands wide, with the player on the right side of the
-- picture and room for words on the left. For the giant book it goes further back.
local function viewOf(well: CFrame, length: number, chapter: boolean): (number) -> any
	return function(t: number): any
		local late = Ease.at(t, BURST, length)
		local eye, look, fov = Vector3.new(4.9 - 0.8 * late, 2.4 + 0.6 * late, -10.3 - 1.1 * late), Vector3.new(4.9 - 0.8 * late, 4.9, 0), 74
		if t < BURST then
			local x = Ease.smooth(t / BURST)
			eye, look, fov = Vector3.new(5.4 - 4.2 * x, 0.9 + 2.3 * x, -10.8), Vector3.new(0, 2.8 + 1.3 * x, 0), 62 - 4 * x
		elseif chapter then
			local x, side = Ease.smooth(Ease.at(t, BOOK - 0.5, BOOK + 0.6)), 4.3 - 0.4 * late
			eye += (Vector3.new(side, 3.1 + 0.5 * late, -11.4 - 1.2 * late) - eye) * x
			look += (Vector3.new(side, 5.6, 0) - look) * x
		end
		return {
			eye = well * eye, look = well * look, fov = fov, roll = 0,
			dim = 0.45 * Ease.at(t, 0, 0.8) * (1 - 0.5 * Ease.at(t, BURST, BURST + 0.5)),
			tint = Color3.fromHex("FFE3B0"), tintPower = 0.25 * Ease.at(t, 1.4, BURST),
			flash = 0.45 * Ease.at(t, BURST - 0.06, BURST) * (1 - Ease.at(t, BURST, BURST + 0.3)), name = 0, nameAlpha = 0,
		}
	end
end

-- The player hangs in the light until the camera cuts back, and stands in front of the bell then. An anchored body does not
-- travel to the other phones, so it is anchored only when it has arrived in the well.
local function hang(root: BasePart, well: CFrame, after: CFrame, length: number)
	local info, light = Pose.info(me), shafts(well)
	local mine: { any } = { info.rig or false, info.bookRig or false }
	local function others(gone: boolean) -- nothing but the player in the picture
		for _, rig in mine do
			if rig then
				rig:show(not gone)
			end
		end
		for _, part in light do
			part.LocalTransparencyModifier = if gone then 1 else 0
		end
	end
	others(true)
	local began = os.clock()
	local link: RBXScriptConnection
	link = RunService.RenderStepped:Connect(function()
		local t = os.clock() - began
		if t < length - 0.2 and Stage.busy() then
			root.AssemblyLinearVelocity = Vector3.zero
			root.CFrame = well + UP * (3 + HANG * Ease.smooth(Ease.at(t, 0.4, 1.9)) + 0.12 * math.sin(t * 2.2))
			root.Anchored = t > 0.25
			return
		end
		link:Disconnect()
		if Sound and t < Rules.reborn.length - 0.4 then -- skipped
			Sound.stop("reborn.scene")
		end
		root.Anchored = false
		root.CFrame = after + UP * 3
		others(false)
	end)
end

local function paint(player: Player, amount: number)
	local robe = Robes.of(player)
	if robe then
		robe:colour(amount)
	end
end

local function say(player: Player, name: string)
	local root = rootOf(player)
	if Sound and root then
		Sound.play(name, if player == me then nil else { at = root.CFrame.Position, volume = 0.5 })
	end
end

-- draw starts the effect. Its word is the number of quills that open, and the number of a new chapter.
function Reborn.play(player: Player, rebirths: number, draw: (string) -> ())
	local root = rootOf(player)
	if not root then
		return
	end
	local front = bell(root.CFrame.Position)
	local quills, length = Rules.step(rebirths), Rules.scene(rebirths)
	local chapter = quills == Rules.every
	local filmed = false
	if player == me and front then
		local well = front * CFrame.new(0, LIGHT, WELL)
		if Stage.scene({ length = length, view = viewOf(well, length, chapter) }) then
			filmed = true
			root.CFrame = well + UP * 3
			hang(root, well, front, length)
		end
	end
	draw(if chapter then `{quills} {Rules.roman(rebirths / Rules.every)}` else tostring(quills))
	local function later(seconds: number, name: string)
		task.delay(seconds, function()
			if not filmed or Stage.busy() then
				say(player, name)
			end
		end)
	end
	say(player, "reborn.scene")
	for i = 1, quills do
		later(BURST + 0.1 + Rules.reborn.quill * (i + 1), "reborn.quill")
	end
	task.delay(0.15, paint, player, 0)
	local function lift()
		Pose.cast(player, "book", { id = "chapter.ultimate" }, { hit = 0.2 })
		Robes.blow(player, UP * 26)
	end
	task.delay(BURST, function()
		paint(player, 0) -- a new rank has brought a new robe meanwhile
		lift()
	end)
	task.delay(BURST + 0.35, paint, player, 1)
	if chapter then
		later(BOOK, "unlock.big")
		task.delay(BOOK, lift)
		for i = 0, 2 do
			later(Rules.reborn.write + 0.3 * i, "ink.stroke")
		end
	end
end

function Reborn.start()
	Sound = Try.load(script.Parent, "Sound")
end

return Reborn
