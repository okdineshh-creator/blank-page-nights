--!strict
-- Buttons, keys and pads, all turned into the same few presses. Hold basic to keep casting; aim is automatic,
-- and tapping an enemy makes it the target until it falls.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Combo = require(Shared.Rules.Combo)
local Try = require(Shared.Util.Try)
local Actions = require(script.Parent.Actions)
local Run = require(script.Parent.RunView)
local State = require(script.Parent.State)

local KEYS: { [Enum.KeyCode]: string } = {
	[Enum.KeyCode.F] = "basic", [Enum.KeyCode.One] = "skill1", [Enum.KeyCode.Two] = "skill2", [Enum.KeyCode.Three] = "special",
	[Enum.KeyCode.Four] = "ultimate", [Enum.KeyCode.Q] = "skill1", [Enum.KeyCode.E] = "skill2", [Enum.KeyCode.R] = "special",
	[Enum.KeyCode.G] = "ultimate", [Enum.KeyCode.Space] = "dodge", [Enum.KeyCode.LeftShift] = "dodge",
	[Enum.KeyCode.ButtonR2] = "basic", [Enum.KeyCode.ButtonX] = "skill1", [Enum.KeyCode.ButtonY] = "skill2",
	[Enum.KeyCode.ButtonR1] = "special", [Enum.KeyCode.ButtonL1] = "ultimate", [Enum.KeyCode.ButtonA] = "dodge", [Enum.KeyCode.ButtonB] = "dodge",
}
local LABEL = {
	keys = { basic = "Click", skill1 = "Q", skill2 = "E", special = "R", ultimate = "G", dodge = "Space", stroll = "V" }, -- stroll: Controllers/Stroll
	pad = { basic = "RT", skill1 = "X", skill2 = "Y", special = "RB", ultimate = "LB", dodge = "A", stroll = "Up" },
}
local TAP = 60 -- pixels around an enemy that still count as tapping it

local Input = {}
Input.device = "touch" -- touch keys pad
Input.target = nil :: number?

local held: { [string]: boolean } = {}
local listeners: { [string]: { (string) -> () } } = { press = {}, device = {} }
local combo, lastBasic, nextBasic = 0, 0, 0
local Library: any, Stage: any = nil, nil
local dashUntil, dashDir = 0, Vector3.zero

-- event: "press" fn(slot), "device" fn(device). Returns a function that stops listening.
function Input.on(event: string, fn: (string) -> ()): () -> ()
	table.insert(listeners[event], fn)
	return function()
		local i = table.find(listeners[event], fn)
		if i then
			table.remove(listeners[event], i)
		end
	end
end

local function tell(event: string, value: string)
	for _, fn in table.clone(listeners[event]) do
		task.spawn(fn, value)
	end
end

-- What is written on a button: a key, a pad button, or nothing on phones.
function Input.label(slot: string): string
	return ((LABEL :: any)[Input.device] or {})[slot] or ""
end

local function fighting(): boolean
	return (Run.phase == "fight" or Run.phase == "gate") and not (Library and Library.busy()) and not (Stage and Stage.busy())
end

local function target(): number?
	local id = Input.target
	if id and not Run.enemies[id] then
		Input.target = nil
		return nil
	end
	return id
end

local function dodge(lesson: boolean)
	local cool = Run.cool.dodge
	if cool and cool.ready > os.clock() then
		return
	end
	local player = Players.LocalPlayer
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local human = character and character:FindFirstChildOfClass("Humanoid")
	if root and human and Run.phase ~= "down" then
		local way = human.MoveDirection
		dashDir = if way.Magnitude > 0.1 then way.Unit elseif lesson then root.CFrame.RightVector else root.CFrame.LookVector * -1
		dashUntil = os.clock() + 0.24
		Run.cool.dodge = { ready = os.clock() + Config.Cast.dodge, length = Config.Cast.dodge }
		Actions.dodge()
	end
end

-- Holding the button casts again and again, in the rhythm of the combo.
local function basic(now: number)
	local view = State.view
	combo = Combo.step(combo, now - lastBasic)
	lastBasic, nextBasic = now, now + Combo.wait(combo, if view then view.boosts.speed else 0)
	Actions.cast("basic", target())
end

function Input.press(slot: string)
	local lesson = Run.lesson
	if lesson and lesson.slot ~= slot then
		return
	end
	held[slot] = true
	Run.learned(slot)
	if slot == "dodge" then
		dodge(lesson ~= nil)
	elseif slot == "basic" then
		if fighting() and os.clock() >= nextBasic then
			basic(os.clock())
		end
	elseif fighting() then
		Actions.cast(slot, target())
	end
	tell("press", slot)
end

function Input.release(slot: string)
	held[slot] = nil
end

-- The enemy nearest to the finger. Fingers and WorldToScreenPoint count from the same corner on every screen, also beside a
-- notch, so nothing may be added here.
local function pick(at: Vector2)
	local camera = Workspace.CurrentCamera
	local best, bestFar = nil :: number?, TAP
	for id, foe in Run.enemies do
		local p, seen = camera:WorldToScreenPoint(foe.pos + Vector3.new(0, if foe.boss then 7 else 3, 0))
		local far = (Vector2.new(p.X, p.Y) - at).Magnitude
		if seen and far < bestFar then
			best, bestFar = id, far
		end
	end
	if best then
		Input.target = best
	end
end

local function setDevice(kind: Enum.UserInputType)
	local device = if kind == Enum.UserInputType.Touch then "touch"
		elseif string.find(kind.Name, "Gamepad") then "pad"
		elseif kind == Enum.UserInputType.Keyboard or string.find(kind.Name, "Mouse") then "keys"
		else Input.device
	if device ~= Input.device then
		Input.device = device
		tell("device", device)
	end
end

function Input.start()
	Library, Stage = Try.load(script.Parent.Parent, "Library"), Try.load(script.Parent, "Stage")
	setDevice(UserInputService:GetLastInputType())
	UserInputService.LastInputTypeChanged:Connect(setDevice)
	UserInputService.InputBegan:Connect(function(input, used)
		local slot = KEYS[input.KeyCode]
		if slot and not used then
			Input.press(slot)
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 and not used then
			pick(Vector2.new(input.Position.X, input.Position.Y))
			Input.press("basic")
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		local slot = KEYS[input.KeyCode]
		if slot then
			Input.release(slot)
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			Input.release("basic")
		end
	end)
	UserInputService.TouchTap:Connect(function(places, used)
		if not used and places[1] then
			pick(places[1])
		end
	end)
	UserInputService.WindowFocusReleased:Connect(function()
		table.clear(held)
	end)
	Run.on("lesson", function(e)
		if e.step then
			table.clear(held) -- a button that is still held down is no answer
			if e.slot == "basic" then
				nextBasic = 0
			elseif e.slot == "dodge" then
				Run.cool.dodge = nil
			end
			local lesson = Run.lesson
			task.delay(e.seconds, function()
				if lesson and Run.lesson == lesson then -- nobody has pressed: the game shows it
					Input.press(lesson.slot)
					Input.release(lesson.slot)
				end
			end)
		end
	end)
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if held.basic and fighting() and now >= nextBasic then
			basic(now)
		end
		if now < dashUntil then
			local character = Players.LocalPlayer.Character
			local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if root then
				root.AssemblyLinearVelocity = dashDir * 62 + Vector3.new(0, root.AssemblyLinearVelocity.Y, 0)
			end
		end
	end)
end

return Input
