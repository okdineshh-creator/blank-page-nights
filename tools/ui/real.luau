--!nocheck
-- The real game with its screens, for tools that look at what a player sees: the server, the phone side and the screens run
-- together, and only the world behind the screens is a plain backdrop. Used by start.luau and race.luau.
--   local real = require("./real")("phone")       sizes: phone small tablet desktop studio film
--   real.Harness        like tests/harness, but the screen has the size of that device and everything moves in small steps
--   real.Sim            the machine: signalOf(thing, "InputBegan"), place(gui) works out where everything is
--   real.load(path)     runs a file of tests/ with it
--   real.each = fn      called after every small step
--   real.shoot(path)    writes the screens of this moment down, for tools/ui/shoot.js and clash.js
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local stdio = require("@lune/stdio")
local V2 = roblox.Vector2
local STEP = 1 / 30
local LUNE = { ["@lune/fs"] = fs, ["@lune/luau"] = luau, ["@lune/process"] = process, ["@lune/roblox"] = roblox, ["@lune/serde"] = serde, ["@lune/stdio"] = stdio }

local function open(source, name, more)
	return luau.load(source, { debugName = name, environment = setmetatable({ require = function(what)
		return more[what] or LUNE[what] or error(`{name} wants {what}`)
	end }, { __index = getfenv() }) })()
end

return function(sizeName)
	-- the first part of the preview tool knows how a screen is laid out and how things on it move
	local tool = fs.readFile("tools/ui/stage.luau")
	local top = string.sub(tool, 1, assert(string.find(tool, "-- ───────────── run ─────────────", 1, true)) - 1)
	local screens = open(top .. "\nreturn { Sim = Sim, move = moveTweens, snapshot = snapshot, sizes = SIZES, use = function(s) size = s end }", "screens", {})
	local size = assert(screens.sizes[sizeName], "sizes: phone small tablet desktop studio film")
	screens.use(size)
	screens.Sim.like(true) -- places are counted as Roblox does
	-- both tools teach the machine the same few things; the second time is not an error here
	local calm = setmetatable({ implementProperty = function(...)
		pcall(roblox.implementProperty, ...)
	end, implementMethod = function(...)
		pcall(roblox.implementMethod, ...)
	end }, { __index = roblox })
	local machine = { ["../tools/lune/sim"] = screens.Sim, ["@lune/roblox"] = calm }
	local Harness = open(fs.readFile("tests/harness.luau"), "harness", machine)
	machine["./harness"] = Harness

	local real = { Harness = Harness, Sim = screens.Sim, sim = nil, player = nil, each = nil }
	function real.load(path)
		return open(fs.readFile(path), path, machine)
	end
	function real.lend(name, path) -- for tests that ask for another file beside them
		machine[name] = real.load(path)
		return machine[name]
	end
	function real.shoot(path)
		local Run = real.sim:need("StarterPlayer/StarterPlayerScripts/Client/Controllers/RunView")
		fs.writeFile(path, serde.encode("json", {
			size = { size.w, size.h }, touch = size.touch, frames = { screens.snapshot(real.player:FindFirstChild("PlayerGui")) },
			world = if Run.phase == "hub" then "town" else { element = "sound", colour = 0.8 },
			device = { left = size.left, bottom = size.bottom, noChat = screens.Sim.noChat },
		}))
	end

	local server, client = Harness.server, Harness.client
	function Harness.server(options)
		options = options or {}
		options.viewport, options.flags = V2.new(size.w, size.h), { touch = size.touch }
		local sim = server(options)
		real.sim = sim
		sim.camera.ViewportSize = screens.Sim.safe()
		sim.game:GetService("GuiService").TopbarInset = roblox.Rect.new(170, 0, screens.Sim.safe().X, size.top)
		local pads = sim.game:GetService("UserInputService")
		pads.TouchEnabled, pads.MouseEnabled, pads.KeyboardEnabled, pads.GamepadEnabled = size.touch, not size.touch, not size.touch, false
		sim.env.Instance = { new = function(class, parent)
			local i = roblox.Instance.new(class)
			if i:IsA("ScreenGui") then
				i.AbsolutePosition, i.AbsoluteSize = V2.new(size.left, 0) - screens.Sim.origin, screens.Sim.safe()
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
	function Harness.client(sim, player)
		real.player = player
		local get = client(sim, player)
		local tester = player.PlayerGui:FindFirstChild("Tester") -- the test tab is only there in Studio
		if tester then
			tester:Destroy()
		end
		screens.Sim.place(player.PlayerGui)
		local run, steps = sim.run, 0
		function sim:run(seconds)
			for _ = 1, math.max(1, math.floor(seconds / STEP + 0.5)) do
				screens.move(self.now + STEP)
				run(self, STEP, STEP)
				steps += 1
				if steps % 6 == 0 then -- where everything is now, for what flies from one thing to another
					screens.Sim.place(player.PlayerGui)
				end
				if real.each then
					real.each()
				end
			end
		end
		return get
	end
	return real
end
