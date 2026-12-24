--!strict
-- What appears when you walk up to something: its name, what happens, and the key (or a tap on phones).
-- Draws every ProximityPrompt whose Style is Custom. The attribute Go says what it opens: a page of the book,
-- "area:<id>" for a gate, or "station:<spot>" for a station of Power Level Grinding.
local ProximityPromptService = game:GetService("ProximityPromptService")
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Levels = require(Rules:WaitForChild("Levels"))
local Power = require(Rules:WaitForChild("Power"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Plate = require(Parts.Plate)
local Posts = require(Parts.Posts)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)
local WIDE, HIGH = 218, 58
local WORDS = { Easy = C.easy, Fair = C.fair, Hard = C.hard }
local SIGN: { [string]: string } = { skills = "star" }

local Prompts = {}

export type Look = { box: Frame, fill: (share: number) -> () }

-- a station: how much faster power grows there, and what a press does
local function station(spot: string, name: string): (string, string, Color3, string?)
	local view = Link.State and Link.State.view
	local row = if view then Posts.at(view, spot) else nil
	if not view or not row then
		return name, "", C.goldPale, nil
	end
	local title = `{Posts.times(row)} power`
	local word, color = Posts.state(view, row)
	if Posts.using(view, row) then
		return title, "Stop here", C.goldPale, "train"
	elseif row.open then
		return title, "Start grinding", C.goldPale, "train"
	elseif Posts.sells(view, row) then
		return title, `{word}, yours forever`, color, "crown"
	end
	return title, word, color, "lock"
end

-- the name, the second line and its colour. A gate says how strong you should be
local function wordsOf(go: string, name: string, action: string): (string, string, Color3, string?)
	local spot = string.match(go, "^station:(.+)$")
	if spot then
		return station(spot, name)
	end
	local area = Content.area[string.match(go, "^area:(.+)$") or ""]
	if not area then
		return name, action, C.goldPale, nil
	end
	local view = Link.State and Link.State.view
	local n = if view and area.open then Levels.of(view, area.id) else nil
	if not n then
		return area.name, if area.open then "Win the level before it" else "Still sealed", C.oldPage, "lock"
	end
	local base = Levels.get(n).base
	return Levels.name(n), `Level {n}, power {Fmt.number(base)}`, (WORDS :: any)[Power.word(view.power, base)] or C.goldPale, Icon.ofElement(area.element)
end

-- draws the sign itself. key = what to press, "" on phones
function Prompts.draw(parent: Instance, go: string, name: string, action: string, key: string): Look
	local title, line, color, mark = wordsOf(go, name, action)
	local box = Make.box(parent, at(0, WIDE, 0, HIGH), UDim2.fromScale(0.5, 0.5), { AnchorPoint = MIDDLE, Name = "Sign" })
	Plate.blade(box, WIDE - HIGH, HIGH - 10, UDim2.fromScale(0.5, 0.5), C.gold)
	-- the diamond with the key; it fills with gold while the key is held
	local seal = Make.box(box, at(0, HIGH, 0, HIGH), at(0, 6, 0.5, 0), { AnchorPoint = Vector2.new(0, 0.5), ZIndex = 3, Name = "Seal" })
	Plate.gem(seal, UDim2.fromScale(0.5, 0.5), HIGH, C.gold)
	local dark = Plate.gem(seal, UDim2.fromScale(0.5, 0.5), HIGH - 6, C.ink)
	local gold = Make.box(dark, UDim2.fromScale(0, 0), UDim2.fromScale(0.5, 0.5), { AnchorPoint = MIDDLE, BackgroundColor3 = C.gold })
	Make.smooth(gold)
	if key ~= "" then
		Make.text(seal, "number", if #key > 1 then 17 else 25, key, C.parchment, { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4 })
	else
		local sign = Icon.draw(seal, mark or SIGN[go] or (if Icon.marks[go] then go else "right"), 23, C.parchment, C.ink)
		sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, UDim2.fromScale(0.5, 0.5), 4
	end
	local words = Make.box(box, at(1, -HIGH - 26, 1, 0), at(0, HIGH + 10, 0, 0), { ZIndex = 3, Name = "Words" })
	Make.text(words, "title", 28, title, C.parchment, { Size = at(1, 0, 0, 28), Position = at(0, 0, 0, 7), TextTruncate = Enum.TextTruncate.AtEnd })
	Make.text(words, "label", 16, line, color, { Size = at(1, 0, 0, 17), Position = at(0, 1, 0, 33) })
	return {
		box = box,
		fill = function(share: number)
			gold.Size = UDim2.fromScale(share, share)
		end,
	}
end

local KEYS: { [string]: string } = { ButtonX = "X", ButtonY = "Y", ButtonA = "A", ButtonB = "B", ButtonR1 = "RB", ButtonL1 = "LB" }

local function show(prompt: ProximityPrompt, input: Enum.ProximityPromptInputType)
	local place = prompt.Parent
	if not place then
		return
	end
	local touch = input == Enum.ProximityPromptInputType.Touch
	local key = if touch then ""
		elseif input == Enum.ProximityPromptInputType.Gamepad then KEYS[prompt.GamepadKeyCode.Name] or prompt.GamepadKeyCode.Name
		else prompt.KeyboardKeyCode.Name
	local gui = Make.new("BillboardGui", Players.LocalPlayer:WaitForChild("PlayerGui"), {
		Name = "Walkup", Adornee = place, AlwaysOnTop = true, Active = true, LightInfluence = 0, ResetOnSpawn = false,
		Size = UDim2.fromOffset(px(WIDE + 20), px(HIGH + 16)), StudsOffsetWorldSpace = Vector3.new(0, 1.5, 0), ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local look = Prompts.draw(gui, tostring(prompt:GetAttribute("Go") or ""), prompt.ObjectText, prompt.ActionText, key)
	Motion.pop(look.box, 0.5)
	Link.sound("ui.near")
	local links: { RBXScriptConnection } = {}
	local function keep(link: RBXScriptConnection)
		table.insert(links, link)
	end
	-- on phones, and with a mouse, the sign itself is the button
	local b = Make.new("TextButton", gui, { Size = UDim2.fromScale(1, 1), Text = "", ZIndex = 9, Name = "Tap" })
	keep(b.InputBegan:Connect(function(i: InputObject)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			Motion.press(look.box, true)
			prompt:InputHoldBegin()
		end
	end))
	keep(b.InputEnded:Connect(function(i: InputObject)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			Motion.press(look.box, false)
			prompt:InputHoldEnd()
		end
	end))
	if prompt.HoldDuration > 0 then
		local stop: (() -> ())? = nil
		keep(prompt.PromptButtonHoldBegan:Connect(function()
			stop = Motion.each(look.box, function(_, t)
				look.fill(math.min(1, t / prompt.HoldDuration))
			end)
		end))
		keep(prompt.PromptButtonHoldEnded:Connect(function()
			if stop then
				stop()
			end
			look.fill(0)
		end))
	end
	keep(prompt.Triggered:Connect(function()
		look.fill(1)
		Motion.beat(look.box, 1.12)
	end))
	prompt.PromptHidden:Once(function()
		for _, link in links do
			link:Disconnect()
		end
		Motion.to(look.box:FindFirstChild("Pop") or Make.new("UIScale", look.box), "leave", { Scale = 0 }).Completed:Once(function()
			gui:Destroy()
		end)
	end)
end

-- go(where) is called when a prompt with a Go attribute is used
function Prompts.start(go: (string) -> ())
	ProximityPromptService.PromptShown:Connect(function(prompt, input)
		if prompt.Style == Enum.ProximityPromptStyle.Custom then
			show(prompt, input)
		end
	end)
	ProximityPromptService.PromptTriggered:Connect(function(prompt)
		local where = prompt:GetAttribute("Go")
		if type(where) == "string" and prompt.Style == Enum.ProximityPromptStyle.Custom then
			go(where)
		end
	end)
end

return Prompts
