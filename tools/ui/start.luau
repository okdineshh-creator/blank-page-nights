--!nocheck
-- What a new player sees, picture by picture: tests/first plays the start of the real game (server, phone side, screens),
-- and every few seconds the screens are written down. Only the screens, the world behind them is a plain backdrop.
--   tools/bin/lune run tools/ui/start -- phone 2.5 out/ui/start       writes out/ui/start-01.json and so on, for tools/ui/shoot.js
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local stdio = require("@lune/stdio")
local V2 = roblox.Vector2

local args = { table.unpack(process.args) }
if args[1] == "--" then
	table.remove(args, 1)
end
local sizeName, every, output = args[1] or "phone", tonumber(args[2]) or 2.5, args[3] or "out/ui/start"
local STEP = 1 / 30

local LUNE = { ["@lune/fs"] = fs, ["@lune/luau"] = luau, ["@lune/process"] = process, ["@lune/roblox"] = roblox, ["@lune/serde"] = serde, ["@lune/stdio"] = stdio }
local function open(source, name, more)
	return luau.load(source, { debugName = name, environment = setmetatable({ require = function(what)
		return more[what] or LUNE[what] or error(`{name} wants {what}`)
	end }, { __index = getfenv() }) })()
end
-- the first part of the preview tool knows how a screen is laid out and how things on it move
local tool = fs.readFile("tools/ui/stage.luau")
local top = string.sub(tool, 1, assert(string.find(tool, "-- ───────────── run ─────────────", 1, true)) - 1)
local screens = open(top .. "\nreturn { Sim = Sim, move = moveTweens, snapshot = snapshot, sizes = SIZES, use = function(s) size = s end }", "screens", {})
local size = assert(screens.sizes[sizeName], "sizes: phone small tablet desktop studio film")
screens.use(size)
-- both tools teach the machine the same few things; the second time is not an error here
local calm = setmetatable({ implementProperty = function(...)
	pcall(roblox.implementProperty, ...)
end, implementMethod = function(...)
	pcall(roblox.implementMethod, ...)
end }, { __index = roblox })
local machine = { ["../tools/lune/sim"] = screens.Sim, ["@lune/roblox"] = calm }
local Harness = open(fs.readFile("tests/harness.luau"), "harness", machine)

local sim, player
local shots = 0
local function shoot()
	shots += 1
	local Run = sim:need("StarterPlayer/StarterPlayerScripts/Client/Controllers/RunView")
	fs.writeFile(string.format("%s-%02d.json", output, shots), serde.encode("json", {
		size = { size.w, size.h }, touch = size.touch, frames = { screens.snapshot(player:FindFirstChild("PlayerGui")) },
		world = if Run.phase == "hub" then "town" else { element = "sound", colour = 0.8 },
		device = { left = size.left, bottom = size.bottom, noChat = screens.Sim.noChat },
	}))
end

local server, client = Harness.server, Harness.client
function Harness.server(options)
	options.viewport, options.flags = V2.new(size.w, size.h), { touch = size.touch }
	sim = server(options)
	sim.camera.ViewportSize = options.viewport
	sim.game:GetService("GuiService").TopbarInset = roblox.Rect.new(size.left + 170, 0, size.w - size.right, size.top)
	local pads = sim.game:GetService("UserInputService")
	pads.TouchEnabled, pads.MouseEnabled, pads.KeyboardEnabled, pads.GamepadEnabled = size.touch, not size.touch, not size.touch, false
	sim.env.Instance = { new = function(class, parent)
		local i = roblox.Instance.new(class)
		if i:IsA("ScreenGui") then
			i.AbsolutePosition, i.AbsoluteSize = V2.new(size.left, 0), V2.new(size.w - size.left - size.right, size.h - size.bottom)
		elseif i:IsA("GuiObject") then
			i.AbsolutePosition, i.AbsoluteSize = V2.new(0, 0), V2.new(100, 100)
		end
		if parent then
			i.Parent = parent
		end
		return i
	end }
	return sim
end
function Harness.client(...)
	player = select(2, ...)
	local get = client(...)
	local tester = player.PlayerGui:FindFirstChild("Tester") -- the test tab is only there in Studio
	if tester then
		tester:Destroy()
	end
	-- from here on time goes in small steps, and every few seconds there is a picture
	local run, last = sim.run, sim.now
	function sim:run(seconds)
		for _ = 1, math.max(1, math.floor(seconds / STEP + 0.5)) do
			screens.move(self.now + STEP)
			run(self, STEP, STEP)
		end
		if self.now - last >= every then
			last = self.now
			shoot()
		end
	end
	return get
end
machine["./harness"] = Harness
open(fs.readFile("tests/first.luau"), "first", machine)
