--!strict
-- The screens. Other scripts only use the functions in this table; everything else in this folder is private.
--   UI.start()  UI.open(page, detail)  UI.close()  UI.visit(where)  UI.toast(text, tone)  UI.hud(visible)  UI.bars(on)
--   UI.guide(step, info)
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Levels = require(Shared:WaitForChild("Rules"):WaitForChild("Levels"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Fit = require(script.Parts.Fit)
local Keys = require(script.Parts.Keys)
local Link = require(script.Parts.Link)
local Posts = require(script.Parts.Posts)
local Forge = require(script.Screens.Forge)
local Guide = require(script.Screens.Guide)
local Menu = require(script.Screens.Menu)
local Prompts = require(script.Screens.Prompts)
local Start = require(script.Screens.Start)
local Toast = require(script.Screens.Toast)

local UI = {}

local ALWAYS = { "Places", "Walls", "Tags", "Bars", "Deck", "Hud", "Fight", "BossBar", "Gate", "Lesson", "Race", "RoundCard", "Moment", "RunEnd", "Walk", "Chapters", "Daily", "Company" }
local clean = Clean.new()
local layers: { ScreenGui } = {}
local covered: { [string]: boolean } = {} -- who is hiding the health bars and buttons right now
local tutorial: ScreenGui? = nil
local AGAIN: { [string]: boolean } = { altar = true, library = true, pages = true }
local back: string? = nil -- the page to open again after a show
local started = false

-- names: home map book altar library beasts allies rebirth shop boards donate collection settings welcome
function UI.open(name: string, detail: any?)
	Menu.open(UI, name, detail)
end
function UI.close()
	Menu.close()
end
function UI.isOpen(): boolean
	return Menu.isOpen()
end

-- tone: good bad plain
UI.toast = Toast.say
-- one step of the tutorial: UI.guide("dodge", { count = 4, of = 6 }), and UI.guide() to end it
UI.guide = Guide.show
-- the two dark bands of a cutscene
UI.bars = Toast.bars

-- starts a run in a level, the highest one when n is left out
function UI.fight(n: number?)
	local view, Run = Link.State and Link.State.view, Link.Run
	Menu.close()
	if not view then
		return
	elseif Run and Run.area then
		Toast.say("Go home first", "plain")
		return
	end
	Link.call(Link.Actions, "enterLevel", n or Levels.top(view))
end
-- the best open level in an area
local function levelIn(view: any, id: string): number?
	local best: number? = nil
	for n = 1, Levels.top(view) do
		if Levels.get(n).area.id == id then
			best = n
		end
	end
	return best
end
-- takes the player into an area
function UI.enter(id: string)
	local view = Link.State and Link.State.view
	local n = if view then levelIn(view, id) else nil
	if n then
		UI.fight(n)
	elseif Content.area[id] then
		Menu.open(UI, "map", id)
	end
end
-- a stall in the lobby can have a name of its own for a page
local STALLS = { sell = "loot", bag = "loot" }
-- to Power Level Grinding ("grind") or back to the town ("square")
function UI.travel(where: string)
	Menu.close()
	Link.call(Link.Actions, "ask", "Travel", where)
end
-- where: a page of the book, a stall, "area:<id>", "station:<spot>", "grind", "square" or "fight" (your best area)
function UI.visit(where: string)
	where = (STALLS :: any)[where] or where
	local view = Link.State and Link.State.view
	local area, station = string.match(where, "^area:(.+)$"), string.match(where, "^station:(.+)$")
	if area then
		UI.enter(area)
	elseif station then
		Posts.use(UI, station)
	elseif where == "grind" or where == "square" then
		UI.travel(where)
	elseif where == "fight" and view then
		UI.fight()
	elseif Menu.pages[where] then
		Menu.open(UI, where)
	end
end

-- hides the health bars, buttons and numbers for as long as anybody asks for it
function UI.cover(who: string, on: boolean)
	covered[who] = if on then true else nil :: any
	for _, gui in layers do
		gui.Enabled = next(covered) == nil
	end
	-- the tutorial stays in front of the book, but not in front of a show or the forge, where a finger shows how it works
	if tutorial then
		tutorial.Enabled = not (covered.show or covered.start or covered.reborn or Forge.isOpen())
	end
end
-- The same for the library and the cutscenes. After a grimoire or a knight the page it came from is open again, for one
-- more, and after a beast the player stands at the forge again
function UI.hud(visible: boolean)
	if visible then
		Forge.back(UI)
	else
		if Forge.isOpen() then
			Menu.away()
		end
		back = if AGAIN[Menu.last or ""] and os.clock() - Menu.lastAt < 0.5 then Menu.last else nil
	end
	UI.cover("show", not visible)
	local page = back
	if visible and page then
		back = nil
		task.delay(0.35, function()
			if not Menu.current() and not covered.show and (Forge.isOpen() or next(covered) == nil) then
				UI.open(page)
			end
		end)
	end
end
-- the chat window sits where the open book begins, so it waits until the book is closed
local function chat(on: boolean)
	pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Chat, on)
end
Menu.changed:connect(function(open)
	UI.cover("book", open)
	chat(not open)
	Guide.again()
end)

local function build()
	clean:clean()
	table.clear(layers)
	for _, name in ALWAYS do
		local module: any = script.Screens:FindFirstChild(name)
		local ok, result = pcall(function()
			return (require :: any)(module).build(clean, UI)
		end)
		if ok then
			table.insert(layers, result)
		else
			warn(`UI: {name} could not be shown: {result}`)
		end
	end
	UI.cover("none", false)
	tutorial = Guide.build(clean, UI)
	Start.build(clean, function(on)
		UI.cover("start", on)
	end)
end

-- what was earned while the player was away is shown once, as soon as they stand in the town with nothing in front of them
local function greet()
	repeat
		task.wait(0.5)
		local view, Run = Link.State and Link.State.view, Link.Run
		if view and view.offline and next(covered) == nil and not (Run and Run.area) and not Link.showing() then
			UI.open("welcome")
			return
		end
	until view and not view.offline
end

function UI.start()
	if started then
		return
	end
	started = true
	for _, kind in { Enum.CoreGuiType.Health, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.PlayerList } do
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, kind, false)
	end
	local function again()
		build()
		Menu.again(UI)
	end
	Fit.changed:connect(again)
	-- other buttons are shown for thumbs than for keys, and keys have names
	Link.call(Link.Input, "on", "device", again)
	-- the chat may talk, but not over half the screen
	pcall(function()
		local window: any = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
		window.HeightScale, window.WidthScale = 0.7, if Fit.kind == "tablet" then 0.7 else 0.8
	end)
	Prompts.start(UI.visit)
	Keys.start(function()
		if Menu.isOpen() then
			UI.close()
		elseif next(covered) == nil then
			UI.open("home")
		end
	end)
	build()
	task.spawn(greet)
end

return UI
