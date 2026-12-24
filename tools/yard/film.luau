--!nocheck
-- Shows the training yard as phones draw it: the real client controllers on the test machine, with players who train.
--   lune run tools/yard/film out/yard.json still 1.2 2.4 ...        a picture for each of these seconds
--   lune run tools/yard/film out/yard.json film 6                   a film of so many seconds, from second 1
-- then   node tools/view/shoot.js out/yard.json out/yard.jpg        or   tools/view/film.sh out/yard.json out/yard.mp4
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local Sim = require("../lune/sim")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
local CLIENT = "StarterPlayer/StarterPlayerScripts/Client/"

local output, mode = process.args[1], process.args[2]
local sim = Sim.new("dist/look.rbxl", { flags = { IsServer = false }, viewport = roblox.Vector2.new(1280, 720) })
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
}

-- a yard to stand in, until the world's own is there: twenty places around a circle, targets on the outside
local world = sim.game:GetService("Workspace")
local home = world:FindFirstChild("World") or sim.env.Instance.new("Folder", world)
home.Name = "World"
if not home:FindFirstChild("chimewick") then
	local hub = sim.env.Instance.new("Model", home)
	hub.Name = "chimewick"
	local spots = sim.env.Instance.new("Folder", hub)
	spots.Name = "Spots"
	local mid = Vector3.new(150, 0, 84)
	for i = 1, 20 do
		local a = (i - 1) / 20 * 2 * math.pi
		local way = Vector3.new(math.sin(a), 0, -math.cos(a))
		local part = sim.env.Instance.new("Part", spots)
		part.Name = string.format("Train%02d", i)
		part.Transparency, part.Anchored = 1, true
		part.CFrame = CFrame.lookAt(mid + way * 36, mid + way * 60)
		part:SetAttribute("Hit", mid + way * 48 + Vector3.new(0, 5, 0))
		part:SetAttribute("Top", 0)
	end
end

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
scene.env = {
	sky = { "#5f86b8", "#dbe4ea", "#f3e3c2" }, ambient = "#e8ecff", ground = "#b3a58c", ambientPower = 1.3,
	sun = "#fff0d0", sunPower = 2.4, sunDir = { 0.5, 0.8, -0.5 }, floor = { r = 90, color = "#9a917f" }, shadow = 60, bloom = 0.35,
}

for _, name in { "Screen", "Rigs", "Sound", "Pose", "Yard" } do
	sim:need(CLIENT .. "Controllers/" .. name).start()
end
sim:need(CLIENT .. "Fx").start()

-- the players stand behind their beasts
local spots = home.chimewick.Spots
local Standin, Content = sim:need("ReplicatedStorage/Shared/Kit/Standin"), sim:need("ReplicatedStorage/Shared/Content")
local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
for i, who in WHO do
	local spot = spots:FindFirstChild(string.format("Train%02d", who[2]))
	local at = spot.CFrame * CFrame.new(5, 3, 7)
	people[i].Character.HumanoidRootPart.CFrame = at
	local color = Content.element[Content.book[who[5]].element].main
	Rigs.build(Standin(color), { at = at * CFrame.new(0, -3, 0), detail = 2, colour = 1 })
end

local front = spots.Train01.CFrame
local VIEW = {
	wide = { p = front * Vector3.new(0, 15, 30), l = front * Vector3.new(0, 3, -10), f = 60 },
	near = { p = front * Vector3.new(11, 7, 12), l = front * Vector3.new(-1.5, 4, -7), f = 55 },
}
local function camera(name)
	local v = VIEW[name]
	return Shots.look({ v.p.X, v.p.Y, v.p.Z }, { v.l.X, v.l.Y, v.l.Z }, v.f)
end
local view = process.args[#process.args]
local cam = camera(if VIEW[view] then view else "wide")

local now = 0
local function to(t)
	if now < 2 and t >= 2 then -- a golden mark comes up, and the beast learns something
		local clock = world:GetServerTimeNow()
		State.take({ training = { rate = 12000, streak = 2, mark = { id = 4, til = clock + 3.2 } }, beasts = { amberhorn = { train = 26 } } })
	end
	sim:run(t - now, 1 / 30)
	now = t
end
if mode == "film" then
	scene.size, scene.cells = { 1280, 720 }, nil
	for i = 0, (tonumber(process.args[3]) or 6) * 24 do
		to(1 + i / 24)
		shoot("", cam)
		Shots.pictureOf(scene.frames[#scene.frames])
	end
else
	scene.size, scene.columns = { 960, 540 }, 2
	for i = 3, #process.args do
		local t = tonumber(process.args[i])
		if t then
			to(t)
			shoot(string.format("%.2f", t), cam)
			Shots.pictureOf(scene.frames[#scene.frames])
		end
	end
end
print(`{#scene.frames[#scene.frames].fx} pieces on screen, {sim:need(CLIENT .. "Fx").count()} effects playing`)
fs.writeFile(output, serde.encode("json", scene))
