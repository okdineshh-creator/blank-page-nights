--!nocheck
-- Shows the training yard in the lobby as phones draw it: the real client controllers on the test machine, with players
-- who train. Usage: tools/yard/film.sh out/yard.jpg still 1.2 2.4 ... [ring near row high]   or   tools/yard/film.sh out/yard.mp4 film 6 [camera]
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local Sim = require("../lune/sim")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
local CLIENT = "StarterPlayer/StarterPlayerScripts/Client/"

local output, mode = process.args[1], process.args[2]
local sim = Sim.new("dist/game.rbxl", { flags = { IsServer = false }, viewport = roblox.Vector2.new(1280, 720) })
sim.camera.ViewportSize = roblox.Vector2.new(1280, 720)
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

-- who trains: name, place, target, beasts (first one is at their side as well), book
local WHO = {
	{ "Tester", 1, "golem", "amberhorn", "matchbook" },
	{ "Ada", 2, "bell", "puddle", "tideAtlas" },
	{ "Bo", 3, "stars", "candlehorn", "windbound" },
	{ "Cy", 20, "giant", "smokestack", "moltenLedger" },
	{ "Di", 19, "flock", "", "looseLeaf" },
	{ "Eli", 4, "quill", "candlehorn,puddle,amberhorn", "hearthbook" },
	{ "Fay", 18, "post", "puddle", "raindropReader" },
	{ "Gus", 5, "golem", "smokestack", "moltenLedger" },
	{ "Hal", 17, "post", "amberhorn", "hearthbook" },
	{ "Ivy", 6, "bell", "candlehorn", "windbound" },
	{ "Jo", 16, "stars", "puddle", "tideAtlas" },
	{ "Kit", 7, "post", "amberhorn", "matchbook" },
}
local home = sim.game:GetService("Workspace").World
local hub = home:FindFirstChild("chimewick")

local people = {}
for i, who in WHO do
	local player = sim:join(who[1], i)
	people[i] = player
	player:SetAttribute("Book", who[5])
	player:SetAttribute("BookLevel", 12)
	player:SetAttribute("Beast", string.split(who[4], ",")[1])
	player:SetAttribute("BeastStar", 1)
	player:SetAttribute("Train", `{who[2]}|{who[3]}|{who[4]}`)
end
local me = people[1]
sim.localPlayer = me
sim.game:GetService("Players").LocalPlayer = me
sim:need(CLIENT .. "Controllers/Screen").low = function()
	return false
end
local State = sim:need(CLIENT .. "Controllers/State")
State.view = { training = { rate = 12000 }, settings = {}, beasts = { amberhorn = { train = 20 } } }

local Shots = require("../lune/shots")(sim, me)
local scene, shoot = Shots.scene, Shots.shoot
-- the lobby around them comes from the world's own picture tool
scene.world = serde.decode("json", fs.readFile("out/world/chimewick.json"))
local hubFrames = scene.world.frames
scene.world.frames = nil
scene.focus, scene.shadow = { 150, 0, 60 }, 90

for _, name in { "Screen", "Rigs", "Sound", "Pose", "Yard" } do
	sim:need(CLIENT .. "Controllers/" .. name).start()
end
sim:need(CLIENT .. "Fx").start()

-- the players stand behind their beasts
local spots = hub.Spots
local Standin, Content = sim:need("ReplicatedStorage/Shared/Kit/Standin"), sim:need("ReplicatedStorage/Shared/Content")
local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
for i, who in WHO do
	local spot = spots:FindFirstChild(string.format("Train%02d", who[2]))
	local at = spot.CFrame * CFrame.new(5, 3, 7)
	people[i].Character.HumanoidRootPart.CFrame = at
	local color = Content.element[Content.book[who[5]].element].main
	Rigs.build(Standin(color), { at = at * CFrame.new(0, -3, 0), detail = 2, colour = 1 })
end

-- the yard master stands inside the ring, between the trainers and the great sword
do
	local moving = {}
	for _, moved in hubFrames[1].moved do
		moving[moved[1] + 1] = true
	end
	for i, shape in scene.world.shapes do
		if moving[i] and math.abs(shape[9] - 156) < 14 and math.abs(shape[11] - 39) < 9 then
			shape[9] -= 10
			shape[11] += 22
		end
	end
end

-- where another target stands, the straw fighter of the world has stepped aside
do
	local gone, left = {}, {}
	for _, who in WHO do
		if who[3] ~= "post" then
			table.insert(gone, spots:FindFirstChild(string.format("Train%02d", who[2])):GetAttribute("Hit"))
		end
	end
	for _, shape in scene.world.shapes do
		local x, y, z, keep = shape[9], shape[10], shape[11], true
		for _, hit in gone do
			if math.abs(x - hit.X) < 4.6 and math.abs(z - hit.Z) < 4.6 and y > 0 and y < 11 then
				keep = false
			end
		end
		if keep then
			table.insert(left, shape)
		end
	end
	scene.world.shapes = left
end

local VIEW = {
	ring = { p = { 106, 17, 104 }, l = { 156, 11, 48 }, f = 62 },
	near = { p = { 163, 8, 56 }, l = { 147, 5, 34 }, f = 60 },
	row = { p = { 132, 9, 58 }, l = { 165, 6, 32 }, f = 62 },
	high = { p = { 150, 46, 150 }, l = { 150, 8, 50 }, f = 58 },
}
local name = process.args[#process.args]
local v = VIEW[name]

-- without a named camera it walks along the inside of the ring, looking out at the trainers
local function camera(share)
	if v then
		return Shots.look(v.p, v.l, v.f)
	end
	local a = math.rad(-64 + 128 * share * share * (3 - 2 * share))
	local b = a + math.rad(9)
	return Shots.look({ 150 + 19 * math.sin(a), 8.5, 84 - 19 * math.cos(a) }, { 150 + 50 * math.sin(b), 5.5, 84 - 50 * math.cos(b) }, 60)
end

local now = 0
local function to(t)
	if now < 2 and t >= 2 then -- a golden mark comes up, and the beast learns something
		local clock = sim.game:GetService("Workspace"):GetServerTimeNow()
		State.take({ training = { rate = 12000, streak = 2, mark = { id = 4, til = clock + 3.2 } }, beasts = { amberhorn = { train = 26 } } })
	end
	sim:run(t - now, 1 / 30)
	now = t
end
if mode == "film" then
	scene.size, scene.cells = { 1280, 720 }, nil
	local count = (tonumber(process.args[3]) or 6) * 24
	for i = 0, count do
		to(1 + i / 24)
		shoot("", camera(i / count))
		Shots.pictureOf(scene.frames[#scene.frames])
	end
else
	scene.size, scene.columns = { 960, 540 }, 2
	for i = 3, #process.args do
		local t = tonumber(process.args[i])
		if t then
			to(t)
			shoot(string.format("%.2f", t), camera(math.clamp((t - 1) / 8, 0, 1)))
			Shots.pictureOf(scene.frames[#scene.frames])
		end
	end
end
print(`{#scene.frames[#scene.frames].fx} pieces on screen, {sim:need(CLIENT .. "Fx").count()} effects playing`)
fs.writeFile(output, serde.encode("json", scene))
