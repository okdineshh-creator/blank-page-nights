--!strict
-- Everything for players without a touch screen: the little signs that name a key, the key that opens the book,
-- and a gold frame that walks from button to button with a controller.
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Fit = require(script.Parent.Fit)
local Link = require(script.Parent.Link)
local Make = require(script.Parent.Make)

local C = Theme.Color
local at = Fit.at

local Keys = {}
Keys.frame = nil :: Frame? -- the gold frame around the chosen button

local BOOK = { [Enum.KeyCode.M] = true, [Enum.KeyCode.DPadDown] = true } -- opens the book and closes it
local OWN: { [string]: { [string]: string } } = { keys = { book = "M", stroll = "V" }, pad = { book = "Down", stroll = "Up" } }
local ABOVE = Enum.ContextActionPriority.High.Value + 1

local function device(): string
	return if Link.Input then Link.Input.device or "touch" else "touch"
end

-- what to press for something, "" on phones
function Keys.name(slot: string): string
	local own = OWN[device()]
	return if own and own[slot] then own[slot] else Link.call(Link.Input, "label", slot) or ""
end

-- a small white key with its name. Nothing on phones
function Keys.sign(parent: Instance, slot: string, size: number, position: UDim2?, props: { [string]: any }?): Frame?
	local name = Keys.name(slot)
	if name == "" then
		return nil
	end
	local sign = Make.box(parent, at(0, size * 0.7, 0, size), position, { BackgroundColor3 = C.pageWhite, AutomaticSize = Enum.AutomaticSize.X, Name = "Key" })
	Make.corner(sign, 5)
	Make.stroke(sign, C.ink, 2.2)
	Make.pad(sign, size * 0.29, 0, size * 0.29, 0)
	Make.word(sign, "number", size * 0.75, name, C.ink, { Size = UDim2.new(0, 0, 1, 0) })
	for key, value in props or {} do
		(sign :: any)[key] = value
	end
	return sign
end

local function middle(b: GuiObject): Vector2
	return b.AbsolutePosition + b.AbsoluteSize / 2
end

-- the button closest to a place, or the gold one: it matters most on every page
local function nearest(gui: Instance, place: Vector2?): GuiObject?
	local best, reach = nil :: GuiObject?, math.huge
	for _, b in gui:GetDescendants() do
		if b:IsA("GuiButton") and b.Visible and b.Selectable and b.AbsoluteSize.X > 1 then
			local far = if place then (middle(b) - place).Magnitude elseif b.Name == "Gold" then 0 else 1
			if far < reach then
				best, reach = b, far
			end
		end
	end
	return best
end

-- Keeps one button of a screen chosen while a controller is in use. Pages draw themselves again all the time, so when
-- the chosen button is gone, the one nearest to its place takes over. Ends with the screen or with the returned function
function Keys.walk(gui: Instance): () -> ()
	local place: Vector2? = nil
	local wait = 0.3 -- until the page is written
	local link: RBXScriptConnection
	local function stop()
		link:Disconnect()
		if device() == "pad" then
			GuiService.SelectedObject = nil
		end
	end
	link = RunService.Heartbeat:Connect(function(dt)
		wait -= dt
		if not gui.Parent then
			stop()
		elseif wait <= 0 and device() == "pad" then
			wait = 0.1
			local chosen = GuiService.SelectedObject
			if chosen and chosen:IsDescendantOf(gui) then
				place = middle(chosen)
				return
			end
			local next_ = nearest(gui, place)
			if next_ then
				GuiService.SelectedObject = next_
			else
				place = nil -- this screen has nothing to press right now
			end
		end
	end)
	return stop
end

-- shoulder buttons and B belong to the book while it is open. turn(-1) and turn(1) go to the chapter before and after
function Keys.hold(turn: (number) -> (), close: () -> ()): () -> ()
	ContextActionService:BindActionAtPriority("BookKeys", function(_, state: Enum.UserInputState, input: InputObject)
		if state == Enum.UserInputState.Begin then
			if input.KeyCode == Enum.KeyCode.ButtonB then
				close()
			else
				turn(if input.KeyCode == Enum.KeyCode.ButtonL1 then -1 else 1)
			end
		end
		return Enum.ContextActionResult.Sink
	end, false, ABOVE, Enum.KeyCode.ButtonB, Enum.KeyCode.ButtonL1, Enum.KeyCode.ButtonR1)
	return function()
		ContextActionService:UnbindAction("BookKeys")
	end
end

-- once, at the start. book() opens the book or closes it
function Keys.start(book: () -> ())
	UserInputService.InputBegan:Connect(function(input, used)
		if not used and BOOK[input.KeyCode] then
			book()
		end
	end)
	-- the frame around the chosen button, the same everywhere
	local frame = Make.box(nil, at(1, 10, 1, 10), at(0, -5, 0, -5), { Name = "Chosen" })
	Make.corner(frame, 8)
	Make.stroke(frame, C.gold, 4)
	Keys.frame = frame
	pcall(function()
		(Players.LocalPlayer:WaitForChild("PlayerGui") :: any).SelectionImageObject = frame
	end)
end

return Keys
