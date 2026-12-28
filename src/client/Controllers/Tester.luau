--!strict
-- A tab with shortcuts for trying things out in Studio: jump to a level, look at every beast and grimoire, start over.
-- The version stands in the corner below it, so a screenshot says which file it is from.
-- In the live game only the people in Shared/Developer have it, and the server asks again for every press (Systems/Cheats).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Developer = require(Shared.Developer)
local Theme = require(Shared.Theme)
local Actions = require(script.Parent.Actions)
local Checkup = require(script.Parent.Checkup)
local State = require(script.Parent.State)
local World = require(script.Parent.World)

local Tester = {}

local C, F = Theme.Color, Theme.Font
local WIDE, ROW, GAP = 208, 30, 5

local function make(class: string, parent: Instance, props: { [string]: any }): any
	local item: any = Instance.new(class :: any)
	for name, value in props do
		item[name] = value
	end
	item.Parent = parent
	return item
end

local function button(parent: Instance, text: string, x: number, y: number, wide: number, fn: () -> ()): TextButton
	local b: TextButton = make("TextButton", parent, {
		Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(wide, ROW), BackgroundColor3 = C.night, BorderSizePixel = 0,
		Text = text, TextColor3 = C.textOnInk, FontFace = F.bodyBold, TextSize = 14,
	})
	make("UICorner", b, { CornerRadius = UDim.new(0, 6) })
	make("UIStroke", b, { Color = C.goldDeep, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	b.Activated:Connect(function()
		fn()
	end)
	return b
end

-- the one after this in a list of things with an id
local function after(list: { any }, id: string): any
	for i, item in list do
		if item.id == id then
			return list[i % #list + 1]
		end
	end
	return list[1]
end

type Choice = { text: string, studio: boolean?, fn: (TextButton) -> () } -- studio: not in the live game

local function cheat(name: string, value: string?): (TextButton) -> ()
	return function()
		Actions.cheat(name, value)
	end
end

-- In the live game this throws away a real save, so it takes a second press there.
local sure = 0
local function startOver(b: TextButton)
	if RunService:IsStudio() or os.clock() < sure then
		sure, b.Text = 0, "Start over"
		Actions.cheat("fresh")
		return
	end
	sure, b.Text = os.clock() + 3, "Erase save?"
	task.delay(3, function()
		b.Text = "Start over"
	end)
end

local devils: { any } = {}
for _, beast in Content.beasts do
	if Content.grind.Beast.devils[beast.id] then
		table.insert(devils, beast)
	end
end

local CHOICES: { Choice } = {
	{ text = "Start over", fn = startOver },
	{ text = "Win this wave", fn = cheat("win") },
	{ text = "Speed run", fn = cheat("race") },
	{ text = "Power x10", fn = cheat("stronger", "10") },
	{ text = "Spells ready", fn = cheat("ready") },
	{ text = "Next devil", fn = function(b)
		local devil = after(devils, if State.view then State.view.beast else "")
		Actions.cheat("beast", devil.id)
		b.Text = devil.name
	end },
	{ text = "Next beast", fn = function(b)
		local beast = after(Content.beasts, if State.view then State.view.beast else "")
		Actions.cheat("beast", beast.id)
		b.Text = beast.name
	end },
	{ text = "Next grimoire", fn = function(b)
		local book = after(Content.books, if State.view then State.view.book else "")
		Actions.cheat("book", book.id)
		b.Text = book.name
	end },
	{ text = "10 of all loot", fn = cheat("loot") },
	{ text = "Much ink", fn = cheat("ink", "1e9") },
	{ text = "Rebirth ready", fn = cheat("level", "6") },
	{ text = "VIP looks", fn = cheat("own", "vip") },
	{ text = "Next daily look", fn = cheat("night") },
	{ text = "One more friend", fn = cheat("friend") },
	-- the powers that come with rebirth 5, 10, 15, 20, 25 and 30, one after the other
	{ text = "Next rebirth power", fn = function()
		local now = if State.view then State.view.rebirths else 0
		Actions.cheat("rebirths", tostring((now // 5 + 1) * 5))
	end },
	{ text = "To the grinding", fn = function()
		Actions.ask("Travel", "grind")
	end },
	-- what costs Robux there: the four stations of the newest level, with every press one level more, and the item that keeps
	-- the power through a rebirth
	{ text = "Robux stations", fn = function()
		for _, id in { "station10", "station20", "station30", "station59" } do
			Actions.cheat("own", id)
		end
	end },
	{ text = "Keep Your Power", fn = cheat("own", "keepPower") },
	-- each press shows the next size of the wall blocks, and after the last one plain stone
	{ text = "Wall blocks", studio = true, fn = function(b)
		local try: (() -> number)? = (World :: any).tryBlocks
		local studs = if try then try() else 0
		b.Text = if studs > 0 then `Wall blocks: {studs}` else "Wall blocks: none"
	end },
}
local LEVELS = { 1, 2, 3, 4, 5, 6, 7, 12 }
local LIGHTS = { "Light A", "Light B", "Light C" } -- three evenings to choose from

function Tester.start()
	local player = Players.LocalPlayer
	if player:GetAttribute("TestTools") == nil then
		local connection: RBXScriptConnection?
		connection = player:GetAttributeChangedSignal("TestTools"):Connect(function()
			if connection then connection:Disconnect() end
			Tester.start()
		end)
		return
	end
	if not Developer.is(player) then
		return
	end
	local studio = RunService:IsStudio()
	local choices: { Choice } = {}
	for _, choice in CHOICES do
		if studio or not choice.studio then
			table.insert(choices, choice)
		end
	end
	local gui: ScreenGui = make("ScreenGui", Players.LocalPlayer:WaitForChild("PlayerGui"), { Name = "Tester", ResetOnSpawn = false, DisplayOrder = 90 })
	local rows = (if studio then 2 else 0) + math.ceil(#choices / 2) + math.ceil(#LEVELS / 4)
	local high = 34 + rows * (ROW + GAP) + 26
	local panel: Frame = make("Frame", gui, {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 34, 0.5, 0), Size = UDim2.fromOffset(WIDE + 16, high), BackgroundColor3 = C.ink, BackgroundTransparency = 0.08,
		BorderSizePixel = 0, Visible = false,
	})
	make("UICorner", panel, { CornerRadius = UDim.new(0, 8) })
	local function words(text: string, y: number)
		make("TextLabel", panel, {
			Position = UDim2.fromOffset(8, y), Size = UDim2.fromOffset(WIDE, 20), BackgroundTransparency = 1, Text = text, TextColor3 = C.textQuiet, FontFace = F.body, TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
		})
	end
	words(if studio then "Only in Studio. Players never see it." else "Only developers have this tab.", 8)
	local first = 34
	if studio then
		button(panel, "Check the whole game (4 min)", 8, first, WIDE, function()
			panel.Visible = false
			Checkup.run()
		end)
		first += ROW + GAP
	end
	local half = (WIDE - GAP) / 2
	for i, choice in choices do
		local b: TextButton
		b = button(panel, choice.text, 8 + (i - 1) % 2 * (half + GAP), first + (i - 1) // 2 * (ROW + GAP), half, function()
			choice.fn(b)
		end)
	end
	local top = first + math.ceil(#choices / 2) * (ROW + GAP)
	local third = (WIDE - 2 * GAP) / 3
	for i, text in if studio then LIGHTS else {} do
		button(panel, text, 8 + (i - 1) * (third + GAP), top, third, function()
			local try: ((number) -> ())? = (World :: any).tryLight
			if try then
				try(i)
			end
		end)
	end
	if studio then
		top += ROW + GAP
	end
	words("Go to level", top)
	local quarter = (WIDE - 3 * GAP) / 4
	for i, n in LEVELS do
		button(panel, tostring(n), 8 + (i - 1) % 4 * (quarter + GAP), top + 24 + (i - 1) // 4 * (ROW + GAP), quarter, function()
			Actions.cheat("visit", tostring(n))
		end)
	end
	local tab = button(gui, "TEST", 0, 0, 64, function()
		panel.Visible = not panel.Visible
	end)
	tab.AnchorPoint, tab.Position, tab.Rotation = Vector2.new(0.5, 0.5), UDim2.new(0, 14, 0.5, 0), -90
	-- below it the way to the gifting menu, which is a page of the book
	local gift = button(gui, "GIFT", 0, 0, 64, function()
		panel.Visible = false
		local UI = (require :: any)(script.Parent.Parent.UI)
		UI.open("gifts")
	end)
	gift.AnchorPoint, gift.Position, gift.Rotation = Vector2.new(0.5, 0.5), UDim2.new(0, 14, 0.5, 72), -90
	make("TextLabel", gui, {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -4), Size = UDim2.fromOffset(160, 18), BackgroundTransparency = 1, Text = `Version {Config.Version}`,
		TextColor3 = C.textOnInk, TextStrokeColor3 = C.ink, TextStrokeTransparency = 0.3, FontFace = F.bodyBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
	})
end

return Tester
