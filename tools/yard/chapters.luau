--!nocheck
-- Shows what the Lost Chapters look like: the real client controllers on the test machine.
--   lune run tools/yard/chapters out/c.json mix 1.3 1.5 1.8        both books strike together (hits at 1.45)
--   ... twin | giant | curse | open | page | pen | cut             the other moments. All start at second 1. pen = a seal, cut = a line
--   ... mix film 3 matchbook tideAtlas puddle                      a film, and which books and beast
-- then   node tools/view/shoot.js out/c.json out/c.jpg              or   tools/view/film.sh out/c.json out/c.mp4
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local Sim = require("../lune/sim")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
local CLIENT = "StarterPlayer/StarterPlayerScripts/Client/"

local output, moment = process.args[1], process.args[2]
local words, times = {}, {}
for i = 3, #process.args do
	local n = tonumber(process.args[i])
	table.insert(if n then times else words, n or process.args[i])
end
local film = words[1] == "film"
if film then
	table.remove(words, 1)
end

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

local me = sim:join("Tester", 1)
sim.localPlayer = me
sim.game:GetService("Players").LocalPlayer = me
me:SetAttribute("Book", words[1] or "matchbook")
me:SetAttribute("BookLevel", 12)
me:SetAttribute("Beast", words[3] or "amberhorn")
me:SetAttribute("BeastStar", 1)
me:SetAttribute("Twin", words[2] or "tideAtlas")
local home = CFrame.lookAt(Vector3.new(0, 3, 0), Vector3.new(0, 3, -10))
me.Character.HumanoidRootPart.CFrame = home

local Screen = sim:need(CLIENT .. "Controllers/Screen")
Screen.low = function()
	return false
end
local State, Run = sim:need(CLIENT .. "Controllers/State"), sim:need(CLIENT .. "Controllers/RunView")
State.view = { settings = {}, beasts = {}, rebirths = 4, chapters = { notes = {} } }
local heard = {}
local on = Run.on
Run.on = function(name, fn)
	heard[name] = fn
	return on(name, fn)
end

local Shots = require("../lune/shots")(sim, me)
local scene, shoot = Shots.scene, Shots.shoot
scene.env = {
	sky = { "#5f86b8", "#dbe4ea", "#f3e3c2" }, ambient = "#e8ecff", ground = "#b3a58c", ambientPower = 1.3,
	sun = "#fff0d0", sunPower = 2.4, sunDir = { 0.5, 0.8, -0.5 }, floor = { r = 90, color = "#9a917f" }, shadow = 60, bloom = 0.35,
}
for _, name in { "Screen", "Rigs", "Sound", "Pose", "Chapters" } do
	sim:need(CLIENT .. "Controllers/" .. name).start()
end
sim:need(CLIENT .. "Fx").start()

local Standin, Content = sim:need("ReplicatedStorage/Shared/Kit/Standin"), sim:need("ReplicatedStorage/Shared/Content")
local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
Rigs.build(Standin(Content.element[Content.book[words[1] or "matchbook"].element].main), { at = home * CFrame.new(0, -3, 0), detail = 2, colour = 1 })
for i, p in { { -5, -22 }, { 3, -25 }, { 9, -19 }, { -1, -31 } } do
	Rigs.spawn("Knights", if i % 2 == 0 then "bottler" else "stoker", { at = CFrame.lookAt(Vector3.new(p[1], 0, p[2]), Vector3.zero), detail = 2, colour = 1 })
end

local Rules = sim:need("ReplicatedStorage/Shared/Rules/Chapters")
local function clock()
	return sim.game:GetService("Workspace"):GetServerTimeNow()
end
local START = {
	twin = function()
		heard.strike({ from = "twin", x = 2, z = -23, radius = 5, book = words[2] or "tideAtlas", hitAt = clock() + 0.45 })
	end,
	mix = function()
		heard.strike({ from = "twin", x = 2, z = -23, radius = 13, book = words[2] or "tideAtlas", mix = "Steam", hitAt = clock() + 0.45 })
	end,
	giant = function()
		me:SetAttribute("Giant", clock() + 12)
	end,
	curse = function()
		me:SetAttribute("Curse", 4)
	end,
	open = function()
		State.take({ rebirths = 5 })
	end,
	page = function()
		me:SetAttribute("Page", string.format("%.3f|%.1f|%.1f", clock(), 2, -24))
	end,
	pen = function()
		local line = Rules.scribble(0, 0, { { -5, -22, 2 }, { 3, -25, 2 }, { 9, -19, 2 }, { -1, -31, 2 } })
		me:SetAttribute("Pen", string.format("%.3f|%.1f|%.1f|%s", clock(), 0, 0, Rules.pack(line)))
	end,
	cut = function()
		local line = Rules.even({ { -22, -10 }, { -5, -20 }, { 4, -26 }, { 10, -18 }, { 24, -32 } })
		me:SetAttribute("Pen", string.format("%.3f|%.1f|%.1f|%s", clock(), 0, 0, Rules.pack(line)))
	end,
}
local WIDE = { open = true, giant = true, page = true, pen = true, cut = true }
local cam = if WIDE[moment] then Shots.look({ 6, 13, 30 }, { 2, 7, -8 }, 62) else Shots.look({ 4, 11, 20 }, { 0, 3, -12 }, 60)

local now, begun, struck = 0, false, false
local function to(t)
	while now < t do
		local dt = math.min(1 / 30, t - now)
		sim:run(dt, 1 / 30)
		now += dt
		if not begun and now >= 1 then
			begun = true
			START[moment]()
		elseif moment == "giant" and not struck and now >= 2.6 then
			struck = true
			heard.strike({ from = "giant", x = 2, z = -23, radius = 18, hitAt = clock() + 0.5 })
		end
	end
end
if film then
	scene.size, scene.cells = { 1280, 720 }, nil
	for i = 0, (times[1] or 3) * 24 do
		to(0.6 + i / 24)
		shoot("", cam)
		Shots.pictureOf(scene.frames[#scene.frames])
	end
else
	scene.size, scene.columns = { 960, 540 }, 2
	for _, t in times do
		to(t)
		shoot(string.format("%s %.2f", moment, t), cam)
		Shots.pictureOf(scene.frames[#scene.frames])
		print(`{t}: {#scene.frames[#scene.frames].fx} pieces`)
	end
end
fs.writeFile(output, serde.encode("json", scene))
