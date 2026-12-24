--!strict
-- The screens. Other scripts only use the functions in this table; everything else in this folder is private.
--   UI.start()  UI.open(page, detail)  UI.close()  UI.visit(where)  UI.toast(text, tone)  UI.hud(visible)  UI.bars(on)
--   UI.guide(step, info)
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Economy = require(Shared:WaitForChild("Rules"):WaitForChild("Economy"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Fit = require(script.Parts.Fit)
local Link = require(script.Parts.Link)
local Guide = require(script.Screens.Guide)
local Menu = require(script.Screens.Menu)
local Prompts = require(script.Screens.Prompts)
local Start = require(script.Screens.Start)
local Toast = require(script.Screens.Toast)

local UI = {}

local ALWAYS = { "Bars", "Deck", "Hud", "Fight", "BossBar", "RoundCard", "Moment" }
local clean = Clean.new()
local layers: { ScreenGui } = {}
local covered: { [string]: boolean } = {} -- who is hiding the health bars and buttons right now
local tutorial: ScreenGui? = nil
local started = false

-- names: home map book altar library beasts allies rebirth shop boards collection settings welcome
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

-- takes the player into an area
function UI.enter(id: string)
	if Link.Run and Link.Run.area == id then
		Menu.close()
		Toast.say("You are here", "plain")
		return
	end
	Menu.close()
	Link.call(Link.Actions, "enterArea", id)
end
-- where: a page of the book, "area:<id>", "fight" (your best area), "clan" or "bind"
function UI.visit(where: string)
	local view = Link.State and Link.State.view
	local area = string.match(where, "^area:(.+)$")
	if area then
		UI.enter(area)
	elseif where == "fight" and view then
		UI.enter(Economy.bestArea(view).id)
	elseif Menu.pages[where] then
		Menu.open(UI, where)
	end
end
-- goes where the next goal is
function UI.go()
	local view = Link.State and Link.State.view
	if view then
		UI.visit(view.goal.go)
	end
end

local function cover(who: string, on: boolean)
	covered[who] = if on then true else nil :: any
	for _, gui in layers do
		gui.Enabled = next(covered) == nil
	end
	-- the tutorial stays in front of the book, but not in front of a show
	if tutorial then
		tutorial.Enabled = not covered.show and not covered.start
	end
end
-- the health bars, buttons and numbers, all at once. Used by the library and the cutscenes
function UI.hud(visible: boolean)
	cover("show", not visible)
end
-- the chat window sits where the open book begins, so it waits until the book is closed
local function chat(on: boolean)
	pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Chat, on)
end
Menu.changed:connect(function(open)
	cover("book", open)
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
	cover("none", false)
	tutorial = Guide.build(clean, UI)
	Start.build(clean, function(on)
		cover("start", on)
	end)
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
		window.HeightScale, window.WidthScale = 0.7, 0.8
	end)
	Prompts.start(UI.visit)
	build()
end

return UI
