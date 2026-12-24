--!strict
-- The only door from the screens to the rest of the game. Finds the controllers by name; when one is not there
-- the screens still open and simply show nothing from it.
local UserInputService = game:GetService("UserInputService")
local Client = script.Parent.Parent.Parent
local Controllers = Client:WaitForChild("Controllers")
local need = require :: any

local function find(name: string): any
	local module = Controllers:FindFirstChild(name)
	if not module then
		return nil
	end
	local ok, value = pcall(need, module)
	if not ok then
		warn(`UI: Controllers.{name} did not load: {value}`)
		return nil
	end
	return value
end

local Link = {
	State = find("State"),
	Actions = find("Actions"),
	Run = find("RunView"),
	Input = find("Input"),
	Sound = find("Sound"),
	Screen = find("Screen"),
	Rigs = find("Rigs"),
	Painter = find("Painter"),
}

-- calls a function of another part if both are there
function Link.call(owner: any, name: string, ...: any): any
	local fn = if owner then owner[name] else nil
	if type(fn) == "function" then
		return (fn :: any)(...)
	end
	return nil
end

-- short sounds for the screens. Silent when there is no sound yet
function Link.sound(name: string, options: any?)
	task.spawn(Link.call, Link.Sound, "play", name, options)
end

-- true when the fight is played with thumbs on the screen, false with keys or a pad
function Link.thumbs(): boolean
	local Input, touch = Link.Input, UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	return if Input and Input.device then Input.device == "touch" else touch
end

-- buttons other screens want to point at or fly things to: spots.ink = the purse. Set again after every rebuild
Link.spots = {} :: { [string]: GuiObject }

-- the tutorial tells the town's goal when to wait: Link.changed is replaced by the screen that listens
Link.changed = function() end :: () -> ()

-- true while the Endless Library show is on screen
function Link.showing(): boolean
	local module = Client:FindFirstChild("Library")
	if not module or not module:IsA("ModuleScript") then
		return false
	end
	local ok, library: any = pcall(need, module)
	if not ok or type(library) ~= "table" or type(library.busy) ~= "function" then
		return false
	end
	return (library :: any).busy() == true
end

function Link.setting(name: string, default: string): string
	local view = Link.State and Link.State.view
	local v = view and view.settings and view.settings[name]
	return if v == nil then default else tostring(v)
end

return Link
