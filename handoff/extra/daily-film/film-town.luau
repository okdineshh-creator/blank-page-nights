--!nocheck
-- Shows what the game itself builds, part by part, not what the previewer draws from the sheets. Runs the real
-- client controllers on the test machine and turns every part, drawing and light into a scene for the viewer.
--   lune run tools/lune/ingame -- models <scene.json> knights/ringer beasts/puddle ...
--   lune run tools/lune/ingame -- fx <scene.json> water.skill1 !dob.attack1      (! = done by an enemy, with floor warning)
--   lune run tools/lune/ingame -- fx <scene.json> deep fire.burst                 marks and later blows of a top ultimate
--   lune run tools/lune/ingame -- stage <scene.json> puddle.ultimate [film]      the ultimate camera, the big beast, bars and name
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local Sim = require("./sim")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3

local args = { table.unpack(process.args) }
if args[1] == "--" then
	table.remove(args, 1)
end
local mode, output = args[1], args[2]
local sim = Sim.new("dist/look.rbxl", { flags = { IsServer = false }, viewport = roblox.Vector2.new(1280, 720) })
sim.camera.ViewportSize = roblox.Vector2.new(1280, 720)
-- the machine does not lay screens out, so every new piece of a screen gets a size to work with
sim.env.Instance = { new = function(class, parent)
	local i = roblox.Instance.new(class)
	if i:IsA("ScreenGui") or i:IsA("GuiObject") then
		i.AbsolutePosition, i.AbsoluteSize = roblox.Vector2.new(0, 0), if i:IsA("ScreenGui") then roblox.Vector2.new(1280, 720) else roblox.Vector2.new(100, 100)
	end
	if parent then
		i.Parent = parent
	end
	return i
end }
local CLIENT = "StarterPlayer/StarterPlayerScripts/Client/"
local me = sim:join("Tester", 1)
sim.localPlayer = me
sim.game:GetService("Players").LocalPlayer = me

do
	local pads, gui = sim.game:GetService("UserInputService"), sim.game:GetService("GuiService")
	pads.TouchEnabled, pads.MouseEnabled, pads.KeyboardEnabled, pads.GamepadEnabled = false, true, true, false
	gui.TopbarInset, gui.ReducedMotionEnabled, gui.TouchControlsEnabled = roblox.Rect.new(170, 0, 1280, 58), false, false
end

-- a film has 24 pictures a second, which the game would take for a weak phone
do
	local Screen = sim:need(CLIENT .. "Controllers/Screen")
	Screen.low = function()
		return false
	end
end

local Shots = require("./shots")(sim, me)
local scene, round, frame, capture, look, shoot, pictureOf = Shots.scene, Shots.round, Shots.frame, Shots.capture, Shots.look, Shots.shoot, Shots.pictureOf


-- the town as the player sees it: first alone, then two friends appear, each in the look of a finished week
local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
local Halos = sim:need(CLIENT .. "Controllers/Halos")
local Content = sim:need("ReplicatedStorage/Shared/Content")
local Standin = sim:need("ReplicatedStorage/Shared/Kit/Standin")
local ring = Content.area.chimewick.rings[1]
local spot = CFrame.new(ring.x, 0, ring.z)
scene.world = serde.decode("json", fs.readFile("out/world/chimewick.json"))
scene.focus, scene.shadow = { round(ring.x), 0, round(ring.z) }, 60
scene.env.floor.r = 160
local function stand(who, at, element, halo)
	local root, head = who.Character:FindFirstChild("HumanoidRootPart"), who.Character:FindFirstChild("Head")
	root.CFrame = at * CFrame.new(0, 3, 0)
	head.CFrame, head.Size = at * CFrame.new(0, 4.6, 0), Vector3.new(1.2, 1.2, 1.2)
	Rigs.build(Standin((Content.element[element] or Content.element.ink).main), { at = at, detail = 3, colour = 1 })
	who:SetAttribute("Halo", halo)
	for _, part in who.Character:GetDescendants() do -- the test machine's plain body stays out of the picture
		if part:IsA("BasePart") then
			part.Transparency = 1
		end
	end
end
local function point(x, y, z)
	return { round(ring.x + x), round(y), round(ring.z + z) }
end
local function eye(x, y, z, lx, ly, lz, fov)
	sim.camera.CFrame = CFrame.lookAt((spot * CFrame.new(x, y, z)).Position, (spot * CFrame.new(lx, ly, lz)).Position)
	return look(point(x, y, z), point(lx, ly, lz), fov)
end
local still = args[3] == "still"
local ALONE, FIRST, SECOND, LAST = 27, 9, 57, 111
scene.size, scene.columns = { 1280, 592 }, 1
eye(0, 6.4, 12.5, 0, 3.6, -3, 46)
stand(me, spot, "ink", "")
Halos.start()
sim:run(1, 1 / 30)
if not still then
	scene.cells, scene.fps = nil, 30
end
local all = ALONE + LAST
for i = 1, all do
	local n = i - ALONE
	if n == 1 then
		me:SetAttribute("Halo", "pages")
	elseif n == FIRST then
		stand(sim:join("Ann", 156), spot * CFrame.new(-5.3, 0, -2.4) * CFrame.Angles(0, -0.22, 0), "water", "ribbons")
	elseif n == SECOND then
		stand(sim:join("Ben", 261), spot * CFrame.new(5.0, 0, -2.8) * CFrame.Angles(0, 0.22, 0), "fire", "dawn")
	end
	sim:run(1 / 30, 1 / 30)
	local a = math.sin(i / all * 2.4 - 1.2) * 0.16
	local view = eye(math.sin(a) * 12.6, 6.2, math.cos(a) * 12.6, 0, 3.5, -3, 46)
	if not still or i == ALONE or i == all then
		shoot("", view)
	end
end
print(`{#sim.errors} errors {sim.errors[1] or ""}`)
fs.writeFile(output, serde.encode("json", scene))
