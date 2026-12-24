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
local look = load("src/shared/Looks/Areas/chimewick").full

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

-- the light of the hub, so the place looks right before anybody presses Play. The game sets it again for every area
local function hex(h)
	return roblox.Color3.fromHex(h)
end
local light = place:GetService("Lighting")
light:ClearAllChildren()
light.ClockTime, light.GeographicLatitude = 2.5, 40
light.Brightness, light.Ambient, light.OutdoorAmbient = look.brightness, hex(look.ambient), hex(look.outdoor)
light.ColorShift_Top, light.ShadowSoftness, light.GlobalShadows = hex(look.shift), look.shadow, true
light.EnvironmentDiffuseScale, light.EnvironmentSpecularScale = 0.4, 0.4
pcall(function()
	light.LightingStyle = roblox.Enum.LightingStyle.Soft
end)
local function child(class, values)
	local c = roblox.Instance.new(class)
	c.Name = "World" .. class
	for k, v in values do
		c[k] = v
	end
	c.Parent = light
end
local air = look.air
child("Atmosphere", { Density = air.density, Offset = air.offset, Color = hex(air.color), Decay = hex(air.decay), Glare = air.glare, Haze = air.haze })
child("BloomEffect", { Intensity = look.bloom, Size = 24, Threshold = 1.6 })
child("ColorCorrectionEffect", { TintColor = hex(look.tint), Saturation = look.saturation, Contrast = look.contrast })
child("Sky", { StarCount = 5000, CelestialBodiesShown = false })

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
