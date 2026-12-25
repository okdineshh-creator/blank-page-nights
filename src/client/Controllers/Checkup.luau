--!strict
-- Plays through the whole game by itself in Studio and shows on one page what went wrong and how smooth it ran:
-- the lobby, every page of the book, a fight in every level, a boss, and every devil with its change and its ultimate.
-- One screenshot of that page tells everything. The button is in the TEST tab (Controllers/Tester).
local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Mix = require(Shared.Rules.Mix)
local Theme = require(Shared.Theme)
local Try = require(Shared.Util.Try)
local Actions = require(script.Parent.Actions)
local Input = require(script.Parent.Input)
local Run = require(script.Parent.RunView)
local State = require(script.Parent.State)

local Checkup = { running = false }

type Row = { name: string, rate: number, slow: number, draws: number, triangles: number } -- pictures a second, the longest pause in milliseconds, the most the engine had to draw

local LEVELS = 6
local rows: { Row } = {}
local problems: { string } = {}
local frames: { number }? = nil
local draws, triangles = 0, 0

RunService.Heartbeat:Connect(function(dt)
	if frames then
		table.insert(frames, dt)
		draws, triangles = math.max(draws, Stats.SceneDrawcallCount), math.max(triangles, Stats.SceneTriangleCount)
	end
end)

-- one short line out of a long message
local function short(text: string): string
	return string.sub(string.gsub(text, "%s+", " "), 1, 150)
end

-- waits until test is true, at most this many seconds
local function hold(longest: number, test: () -> boolean): boolean
	local left = longest
	while left > 0 and not test() do
		left -= task.wait(0.1)
	end
	return test()
end

-- Does something and measures the pictures meanwhile. fn returns what went wrong, if anything did.
local function measure(name: string, fn: () -> string?)
	local taken: { number } = {}
	frames, draws, triangles = taken, 0, 0
	local ok, note = pcall(fn)
	frames = nil
	local all, slow = 0, 0
	for _, dt in taken do
		all += dt
		slow = math.max(slow, dt)
	end
	table.insert(rows, { name = name, rate = if all > 0 then #taken / all else 0, slow = slow * 1000, draws = draws, triangles = triangles })
	if not ok or note then
		table.insert(problems, `{name}: {short(tostring(note))}`)
	end
end

local function stand(at: Vector3)
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		root.CFrame = CFrame.new(at.X, root.CFrame.Position.Y, at.Z)
	end
end

-- walks through the barrier in front and waits for the wave behind it
local function toFight(): string?
	local came = hold(15, function()
		local front = Run.front()
		if Run.phase == "gate" and front then
			stand(front)
		end
		return Run.phase == "fight"
	end)
	if not came then
		return `the fight did not start ({Run.phase})`
	end
	local centre = Run.centre
	if centre then
		stand(centre + Vector3.new(0, 0, 26))
	end
	return nil
end

local function visit(level: number)
	Actions.cheat("visit", tostring(level))
	hold(4, function()
		return Run.area ~= nil and Run.level == level
	end)
	Actions.cheat("stronger", "3")
	task.wait(1.5)
end

local function fight(level: number): string?
	visit(level)
	local wrong = toFight()
	task.wait(3.5)
	return wrong
end

local function boss(): string?
	for _ = 1, 3 do
		if Run.boss then
			break
		end
		Actions.cheat("win")
		hold(6, function()
			return Run.phase == "gate" or Run.boss ~= nil
		end)
		if not Run.boss then
			toFight()
			hold(2, function()
				return Run.boss ~= nil
			end)
		end
	end
	task.wait(4)
	return if Run.boss then nil else "no boss came"
end

local function ultimate(): string?
	Actions.cheat("ready")
	task.wait(0.3)
	Input.press("ultimate")
	Input.release("ultimate")
	task.wait(5)
	return nil
end

-- the start of a new player: the grimoire, the first fight with nobody at the buttons, the clan and the first beast
local function begin(): string?
	Actions.cheat("fresh")
	hold(3, function()
		return State.view.book == ""
	end)
	Actions.chooseElement("fire")
	hold(3, function()
		return Run.phase == "fight"
	end)
	hold(75, function()
		return Run.phase == "hub" and not State.view.opening
	end)
	Actions.chooseClan(Content.clans[1].id)
	hold(3, function()
		return State.view.clan ~= ""
	end)
	Actions.ask("Forge", Mix.best(State.view), 1, "none")
	local born = hold(5, function()
		return next(State.view.beasts) ~= nil
	end)
	task.wait(3) -- the birth
	local Library: any = Try.load(script.Parent.Parent, "Library")
	if Library then
		Library.stop()
	end
	return if born then nil else "the first beast was not born"
end

-- To the grinding place, a few seconds of training on its first station, and back.
local function grinding(): string?
	Actions.ask("Travel", "grind")
	task.wait(2)
	Actions.ask("Train", "L1S1", "")
	local trains = hold(4, function()
		return Players.LocalPlayer:GetAttribute("Train") ~= nil
	end)
	task.wait(5)
	Actions.ask("Train", "", "")
	Actions.ask("Travel", "square")
	task.wait(1)
	return if trains then nil else "nobody trains there"
end

local function pages(UI: any, Menu: any): string?
	local names: { string } = {}
	for name in Menu.pages do
		table.insert(names, name)
	end
	table.sort(names)
	for _, name in names do
		UI.visit(name)
		task.wait(0.5)
		if not UI.isOpen() then
			return `the page {name} did not open`
		end
	end
	UI.close()
	return nil
end

-- errors and warnings of the phone side and, through the test remote, of the server
local function listen()
	local seen: { [string]: boolean } = {}
	local function add(who: string, text: string)
		-- Roblox's own trouble with the pictures of the wall blocks (startBlocks in Controllers/World), not ours
		if string.find(text, "TexturePack", 1, true) or string.find(text, "PBR textures", 1, true) then
			return
		end
		local line = short(text)
		if not seen[line] then
			seen[line] = true
			table.insert(problems, `{who}: {line}`)
		end
	end
	for _, entry in LogService:GetLogHistory() do
		if entry.messageType == Enum.MessageType.MessageError or entry.messageType == Enum.MessageType.MessageWarning then
			add("Phone", entry.message)
		end
	end
	Actions.cheat("report")
	hold(3, function()
		return Workspace:GetAttribute("Report") ~= nil
	end)
	for line in string.gmatch(tostring(Workspace:GetAttribute("Report") or "no answer from the server"), "[^\n]+") do
		add("Server", line)
	end
end

local function facts(): string
	local camera = Workspace.CurrentCamera
	local size = if camera then camera.ViewportSize else Vector2.zero
	local kind = if UserInputService.TouchEnabled then "touch" else "no touch"
	return `Version {Config.Version}, screen {math.floor(size.X)} x {math.floor(size.Y)}, {kind}, {math.floor(Stats:GetTotalMemoryUsageMb())} MB, saving: {Workspace:GetAttribute("Saving") or "?"}`
end

local C, F = Theme.Color, Theme.Font

local function make(class: string, parent: Instance, props: { [string]: any }): any
	local item: any = Instance.new(class :: any)
	for name, value in props do
		item[name] = value
	end
	item.Parent = parent
	return item
end

local function words(parent: Instance, text: string, at: UDim2, size: UDim2, color: Color3, big: number)
	make("TextLabel", parent, {
		Position = at, Size = size, BackgroundTransparency = 1, Text = text, TextColor3 = color, FontFace = F.body, TextSize = big, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
	})
end

local function show(gui: ScreenGui)
	local page: TextButton = make("TextButton", gui, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.ink, BorderSizePixel = 0, Text = "", AutoButtonColor = false })
	words(page, `Check finished: {#problems} problem{if #problems == 1 then "" else "s"}. Please send a screenshot of this page.`, UDim2.fromOffset(24, 12), UDim2.new(1, -48, 0, 24), C.gold, 20)
	words(page, facts() .. ". Click anywhere to close.", UDim2.fromOffset(24, 38), UDim2.new(1, -48, 0, 18), C.textQuiet, 13)
	local left, right = { "Pictures a second (longest pause), drawn at most: calls of 500, thousand triangles of 500" }, { "Problems" }
	for _, row in rows do
		table.insert(left, string.format("%s: %d (%d ms), %d, %dk", row.name, math.floor(row.rate + 0.5), row.slow, row.draws, row.triangles // 1000))
	end
	for i, line in problems do
		if i <= 14 then
			table.insert(right, `{i}. {line}`)
		end
	end
	if #problems == 0 then
		table.insert(right, "None")
	end
	words(page, table.concat(left, "\n"), UDim2.fromOffset(24, 64), UDim2.new(0.34, -30, 1, -76), C.textOnInk, 14)
	words(page, table.concat(right, "\n"), UDim2.new(0.34, 10, 0, 64), UDim2.new(0.66, -34, 1, -76), C.textOnInk, 13)
	print(`[Check] {facts()}\n{table.concat(left, "\n")}\n{table.concat(right, "\n")}`)
	page.Activated:Connect(function()
		gui:Destroy()
	end)
end

-- About four minutes. The player's own save comes back at the end.
function Checkup.run()
	if Checkup.running then
		return
	end
	Checkup.running = true
	table.clear(rows)
	table.clear(problems)
	local gui: ScreenGui = make("ScreenGui", Players.LocalPlayer:WaitForChild("PlayerGui"), { Name = "Checkup", ResetOnSpawn = false, DisplayOrder = 95, IgnoreGuiInset = true })
	local bar: TextLabel = make("TextLabel", gui, {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(330, 26), BackgroundColor3 = C.ink, BackgroundTransparency = 0.15,
		BorderSizePixel = 0, TextColor3 = C.gold, FontFace = F.bodyBold, TextSize = 14,
	})
	local function step(name: string, fn: () -> string?)
		bar.Text = `Checking, please wait: {name}`
		measure(name, fn)
	end
	Actions.cheat("keep")
	step("New player", begin)
	step("Lobby", function()
		task.wait(3)
		return nil
	end)
	step("Power Level Grinding", grinding)
	local UI: any = Try.load(script.Parent.Parent, "UI")
	if UI then
		step("Pages of the book", function()
			return pages(UI, (require :: any)(script.Parent.Parent.UI.Screens.Menu))
		end)
	end
	-- the forge and the summon scene are the heaviest pictures of the game
	local Library: any = Try.load(script.Parent.Parent, "Library")
	for _, name in if Library then Library.checks or {} else {} do
		Library.stop() -- the forge page leaves its hearth burning for a moment
		step(name, function(): string?
			return Library.check(name)
		end)
	end
	step("Level 1", function()
		return fight(1)
	end)
	step("Boss", boss)
	for level = 2, LEVELS do
		step(`Level {level}`, function()
			return fight(level)
		end)
	end
	for _, beast in Content.beasts do
		local devil = Content.grind.Beast.devils[beast.id]
		Actions.cheat("beast", beast.id)
		if devil then
			step(beast.name, function()
				return fight(3)
			end)
		elseif Run.phase ~= "fight" then
			toFight()
		end
		step(`{beast.name}, ultimate`, ultimate)
	end
	step("Way home", function()
		Actions.leave()
		task.wait(3)
		return if Run.phase == "hub" then nil else `still in {Run.phase}`
	end)
	Actions.cheat("restore")
	listen()
	bar:Destroy()
	show(gui)
	Checkup.running = false
end

return Checkup
