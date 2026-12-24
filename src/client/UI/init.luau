--!strict
-- The screens. Other scripts only use the functions in this table; everything else in this folder is private.
--   UI.start()  UI.open(page, detail)  UI.close()  UI.visit(where)  UI.toast(text, tone)  UI.hud(visible)  UI.bars(on)
local StarterGui = game:GetService("StarterGui")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Economy = require(Shared:WaitForChild("Rules"):WaitForChild("Economy"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Fit = require(script.Parts.Fit)
local Link = require(script.Parts.Link)
local Menu = require(script.Screens.Menu)
local Prompts = require(script.Screens.Prompts)
local Start = require(script.Screens.Start)
local Toast = require(script.Screens.Toast)

local UI = {}

local ALWAYS = { "Bars", "Hud", "Fight", "BossBar", "RoundCard" }
local clean = Clean.new()
local layers: { ScreenGui } = {}
local covered: { [string]: boolean } = {} -- who is hiding the health bars and buttons right now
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
end
-- the health bars, buttons and numbers, all at once. Used by the library and the cutscenes
function UI.hud(visible: boolean)
	cover("show", not visible)
end
Menu.changed:connect(function(open)
	cover("book", open)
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
	Fit.changed:connect(function()
		build()
		Menu.again(UI)
	end)
	Prompts.start(UI.visit)
	build()
end

return UI
