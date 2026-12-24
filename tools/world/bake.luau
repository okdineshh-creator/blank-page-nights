--!nocheck
-- Puts the finished areas into a built place file, so they are there when Studio opens it. Safe to run twice.
--   rojo build default.project.json -o dist/game.rbxl && lune run tools/world/bake dist/game.rbxl
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local load = require("./load")

local file = process.args[1] or "dist/game.rbxl"
local place = roblox.deserializePlace(fs.readFile(file))
local Build = load("src/world")

local function home(parent, name)
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local f = roblox.Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

local world = home(place:GetService("Workspace"), "World")
local skies = home(place:GetService("ReplicatedStorage"), "WorldSky")
local made = Build.missing(world, skies)

-- the daylight of the square, so the place looks right before anybody presses Play. The game sets it again for every area
local lighting = place:GetService("Lighting")
lighting:ClearAllChildren()
load.place = place
local Light = load("src/shared/Looks/Areas/Light")
Light.show(Light.of("day"), false)
local day = Light.presets.day
lighting.TimeOfDay = string.format("%02d:%02d:00", day.clock // 1, math.round(day.clock % 1 * 60)) -- ClockTime is not saved in files
lighting.GlobalShadows = true
for name, value in { LightingStyle = roblox.Enum.LightingStyle.Realistic, PrioritizeLightingQuality = true } do
	pcall(function()
		lighting[name] = value
	end)
end

-- how the terrain and its water look. The server writes the land itself when it starts
local workspace = place:GetService("Workspace")
local terrain = workspace:FindFirstChildOfClass("Terrain")
if not terrain then
	terrain = roblox.Instance.new("Terrain")
	terrain.Parent = workspace
end
local Color3 = roblox.Color3
local set, missing = 0, {}
for name, value in { Decoration = true, GrassLength = 0.18, WaterColor = Color3.fromHex("2F5661"), WaterTransparency = 0.35, WaterReflectance = 0.45, WaterWaveSize = 0.12, WaterWaveSpeed = 7 } do
	if pcall(function()
		terrain[name] = value
	end) then
		set += 1
	else
		table.insert(missing, name)
	end
end
pcall(function()
	place:GetService("MaterialService").Use2022Materials = true
end)
print(`terrain: {set} settings` .. (if #missing > 0 then `, not known here: {table.concat(missing, " ")}` else ""))

fs.writeFile(file, roblox.serializePlace(place))
local function count(root)
	local n = 0
	for _, d in root:GetDescendants() do
		n += if d:IsA("BasePart") then 1 else 0
	end
	return n
end
for _, id in made do
	print(`{id}: {count(world:FindFirstChild(id))} parts, skyline {count(skies:FindFirstChild(id))}`)
end
print(`baked {#made} areas into {file}`)
