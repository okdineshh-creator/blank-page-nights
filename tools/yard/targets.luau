--!nocheck
-- Pictures of the training targets: at rest, hit, and at three moments of the big blow.
--   lune run tools/yard/targets out/targets.json bell golem ...     then   node tools/view/shoot.js out/targets.json out/targets.jpg
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local Sim = require("../lune/sim")
local capture = require("./capture")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3

local sim = Sim.new("dist/look.rbxl", { flags = { IsServer = false }, viewport = roblox.Vector2.new(1280, 720) })
sim.camera.ViewportSize = roblox.Vector2.new(1280, 720)
local me = sim:join("Tester", 1)
sim.localPlayer = me
sim.game:GetService("Players").LocalPlayer = me
local Rigs = sim:need("StarterPlayer/StarterPlayerScripts/Client/Controllers/Rigs")

local scene = {
	size = { 420, 420 }, shapes = {}, frames = {}, cells = {}, columns = 5, fps = 24, outline = true,
	env = {
		sky = { "#5f86b8", "#dbe4ea", "#f3e3c2" }, ambient = "#e8ecff", ground = "#b3a58c", ambientPower = 1.35,
		sun = "#fff0d0", sunPower = 2.5, sunDir = { 0.5, 0.8, -0.65 }, floor = { r = 16, color = "#9a917f" }, shadow = 20, bloom = 0.35,
	},
}
local world = sim.game:GetService("Workspace")
for i = 2, #process.args do
	local id = process.args[i]
	local rig = Rigs.spawn("Targets", id, { at = CFrame.new(), detail = 3, colour = 1, scale = 1 })
	local tall = math.clamp(rig.height, 6, 15)
	local far = math.max(tall * 1.75, 15)
	local cam = { p = { far * 0.52, tall * 0.62, -far * 0.92 }, l = { 0, tall * 0.47, 0 }, f = 40 }
	sim.camera.CFrame = CFrame.lookAt(Vector3.new(table.unpack(cam.p)), Vector3.new(table.unpack(cam.l)))
	local function shoot(label)
		table.insert(scene.frames, { m = {}, hide = {}, col = {}, fx = capture(world) })
		table.insert(scene.cells, { frame = #scene.frames - 1, cam = cam, label = label })
	end
	sim:run(0.7, 1 / 30)
	shoot(id)
	rig:play("hit")
	sim:run(0.1, 1 / 30)
	shoot(id .. " hit")
	sim:run(1.6, 1 / 30)
	rig:play("big")
	sim:run(0.24, 1 / 30)
	shoot(id .. " big 0.24")
	sim:run(0.4, 1 / 30)
	shoot(id .. " big 0.64")
	sim:run(0.6, 1 / 30)
	shoot(id .. " big 1.24")
	print(`{id}: {#rig.shell.items} parts, height {rig.height}, radius {rig.radius}`)
	rig:Destroy()
	sim:run(0.2, 1 / 30)
end
fs.writeFile(process.args[1], serde.encode("json", scene))
