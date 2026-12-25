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


-- the four looks of the 28 nights on a player: from the front and from behind, as the player sees it
local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
local Painter = sim:need(CLIENT .. "Controllers/Painter")
local Halos = sim:need(CLIENT .. "Controllers/Halos")
local Content = sim:need("ReplicatedStorage/Shared/Content")
local ring = Content.area.chimewick.rings[1]
local spot = CFrame.new(ring.x, 0, ring.z)
scene.world = serde.decode("json", fs.readFile("out/world/chimewick.json"))
scene.focus, scene.shadow = { round(ring.x), 0, round(ring.z) }, 60
Halos.start()
if Painter.start then
	Painter.start()
end
local root = me.Character:FindFirstChild("HumanoidRootPart")
root.CFrame = spot * CFrame.new(0, 3, 0)
local body = Rigs.build(sim:need("ReplicatedStorage/Shared/Kit/Standin")(Content.element.ink.main), { at = spot, detail = 3, colour = 1 })
local film = args[3] == "film"
local head = me.Character:FindFirstChild("Head")
if head then
	head.CFrame = spot * CFrame.new(0, 4.6, 0)
	head.Size = Vector3.new(1.2, 1.2, 1.2)
end
scene.size, scene.columns = { 640, 640 }, 4
scene.env.floor.r = 160
local function at(x, y, z)
	return { round(ring.x + x), y, round(ring.z + z) }
end
local front = look(at(4.4, 4.2, -9.4), at(0, 3.1, 0), 42)
local behind = look(at(-3.2, 7.4, 12.5), at(0, 3.3, 0), 42)
if film then
	scene.cells, scene.fps, scene.size = nil, 24, { 1280, 592 }
end
for _, id in (if args[4] then { args[4] } else { "pages", "ribbons", "stars", "dawn" }) do
	me:SetAttribute("Halo", id)
	sim.camera.CFrame = CFrame.lookAt((spot * CFrame.new(4.4, 4.2, -9.4)).Position, (spot * CFrame.new(0, 3.1, 0)).Position)
	sim:run(1.6, 1 / 30)
	if film then
		for i = 1, 42 do
			sim:run(1 / 24, 1 / 24)
			local a = -0.75 + i / 42 * 1.5
			local far, high = if id == "dawn" then 11 else 9.6, if id == "dawn" then 4.05 else 3.5
			shoot("", look(at(math.sin(a) * far, 3.9, -math.cos(a) * far), at(0, high, 0), 42))
		end
	else
		shoot(id, front)
		sim:run(0.5, 1 / 30)
		shoot(id .. " from behind", behind)
	end
end
local errors = sim.errors
print(`{#errors} errors {errors[1] or ""}`)
fs.writeFile(output, serde.encode("json", scene))
