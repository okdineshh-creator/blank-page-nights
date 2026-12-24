--!nocheck
-- LightSwitcher: evening, day, sunset and night for any Roblox place. It is one file and needs nothing else.
--   While editing: paste all of it into Studio's Command Bar and press Enter. The place takes the light named in START.
--   While playing: put it in a LocalScript in StarterPlayer > StarterPlayerScripts. Then press L, use the four buttons
--   (Studio only), or set an attribute called Light on Workspace to "evening", "day", "sunset" or "night".
-- Blank Page Nights has this built in already, so do not add it there. All numbers are starting points: change them here,
-- look, and keep what works. (Made by tools/world/paste.luau from src/shared/Looks/Areas/Light.luau.)
local START = "evening"
local FADE = 3 -- seconds from one light to the next

local PRESETS = {
	day = {
		clock = 15.5, latitude = 44, from = { -0.74, 0.58, 0.36 }, night = false, dark = false,
		brightness = 4.6, exposure = -0.5, shadow = 0.15, diffuse = 0.35, specular = 0.4,
		ambient = "46486A", outdoor = "6A76A4", top = "FFDCA8", bottom = "000000",
		air = { density = 0.26, offset = 0.2, haze = 2.15, glare = 0.3, color = "FFE4D8", decay = "B8A8A0" },
		tone = { brightness = 0, contrast = 0.08, saturation = 0.06, tint = "FFFCF4" },
		bloom = { intensity = 0.2, size = 24, threshold = 1.6 },
		rays = { intensity = 0.06, spread = 0.75 },
		blur = { far = 0.08, near = 0, focus = 60, radius = 340 },
		clouds = { cover = 0.55, density = 0.45, color = "FFF4E8" },
		sky = { stars = 0, sun = 13, moon = 9 },
	},
	-- the low golden sun of the lobby: long shadows over the square, a violet horizon
	evening = {
		clock = 15.7, latitude = 52, from = { -0.72, 0.5, 0.48 }, night = false, dark = true,
		brightness = 4.2, exposure = -0.5, shadow = 0.15, diffuse = 0.25, specular = 0.4,
		ambient = "3A3856", outdoor = "565E8C", top = "FFBE74", bottom = "000000",
		air = { density = 0.26, offset = 0.25, haze = 2.25, glare = 0.6, color = "FFB4AC", decay = "B88878" },
		tone = { brightness = 0, contrast = 0.08, saturation = 0.06, tint = "FFF9F0" },
		bloom = { intensity = 0.22, size = 24, threshold = 1.4 },
		rays = { intensity = 0.1, spread = 0.9 },
		blur = { far = 0.08, near = 0, focus = 60, radius = 340 },
		clouds = { cover = 0.55, density = 0.45, color = "FFDCC4" },
		sky = { stars = 0, sun = 17, moon = 9 },
	},
	-- the last light over the war fields. The shade stays bright enough to see enemies and warning marks on a phone
	sunset = {
		clock = 14.4, latitude = 51, from = { -0.52, 0.72, 0.46 }, night = false, dark = true,
		brightness = 3.8, exposure = -0.5, shadow = 0.15, diffuse = 0.3, specular = 0.4,
		ambient = "4A3E5E", outdoor = "6C6094", top = "FFAA60", bottom = "000000",
		air = { density = 0.3, offset = 0.25, haze = 2.4, glare = 0.6, color = "F4A0A0", decay = "A87070" },
		tone = { brightness = 0, contrast = 0.08, saturation = 0.06, tint = "FFF6EE" },
		bloom = { intensity = 0.26, size = 24, threshold = 1.4 },
		rays = { intensity = 0.1, spread = 0.9 },
		blur = { far = 0.1, near = 0, focus = 60, radius = 320 },
		clouds = { cover = 0.6, density = 0.5, color = "FFC4AC" },
		sky = { stars = 0, sun = 18, moon = 9 },
	},
	night = {
		clock = 26.4, latitude = 32, from = { -0.5, 0.68, 0.53 }, night = true, dark = true,
		brightness = 10, exposure = -0.5, shadow = 0.25, diffuse = 0.5, specular = 0.5,
		ambient = "465084", outdoor = "7084C8", top = "B8CCFF", bottom = "000000",
		air = { density = 0.3, offset = 0.12, haze = 2.3, glare = 0.2, color = "FFFFFF", decay = "FFFFFF" },
		tone = { brightness = 0.02, contrast = 0.08, saturation = 0.04, tint = "EEF2FF" },
		bloom = { intensity = 0.3, size = 24, threshold = 1.4 },
		rays = { intensity = 0, spread = 0.5 },
		blur = { far = 0.1, near = 0, focus = 60, radius = 300 },
		clouds = { cover = 0.5, density = 0.35, color = "A8B4E0" },
		sky = { stars = 5000, sun = 13, moon = 15 },
	},
}

local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- colour text becomes a Color3
local function ready(raw)
	if type(raw) == "string" then
		return Color3.fromHex(raw)
	elseif type(raw) ~= "table" then
		return raw
	end
	local out = {}
	for k, v in raw do
		out[k] = ready(v)
	end
	return out
end

-- Between two lights. Out of the night time runs forward, into the next day
local function mix(a, b, x)
	if typeof(a) == "Color3" then
		return a:Lerp(b, x)
	elseif type(a) == "number" then
		return a + (b - a) * x
	elseif type(a) ~= "table" then
		return if x < 0.5 then a else b
	end
	local out = {}
	for k, v in a do
		out[k] = mix(v, b[k], x)
	end
	if a.night and b.clock < a.clock then
		out.clock = a.clock + (b.clock + 24 - a.clock) * x
	end
	return out
end

-- uses the effect the place already has, so effects never pile up
local function child(parent, class)
	local c = parent:FindFirstChildOfClass(class)
	if not c then
		c = Instance.new(class)
		c.Parent = parent
	end
	return c
end

local function set(object, values)
	for name, value in values do
		object[name] = value
	end
end

local function show(l)
	set(Lighting, {
		ClockTime = l.clock % 24, GeographicLatitude = l.latitude, Brightness = l.brightness, ExposureCompensation = l.exposure,
		ShadowSoftness = l.shadow, EnvironmentDiffuseScale = l.diffuse, EnvironmentSpecularScale = l.specular, GlobalShadows = true,
		Ambient = l.ambient, OutdoorAmbient = l.outdoor, ColorShift_Top = l.top, ColorShift_Bottom = l.bottom,
	})
	set(child(Lighting, "Atmosphere"), {
		Density = l.air.density, Offset = l.air.offset, Haze = l.air.haze, Glare = l.air.glare, Color = l.air.color, Decay = l.air.decay,
	})
	set(child(Lighting, "ColorCorrectionEffect"), {
		Brightness = l.tone.brightness, Contrast = l.tone.contrast, Saturation = l.tone.saturation, TintColor = l.tone.tint,
	})
	set(child(Lighting, "BloomEffect"), { Intensity = l.bloom.intensity, Size = l.bloom.size, Threshold = l.bloom.threshold })
	set(child(Lighting, "SunRaysEffect"), { Intensity = l.rays.intensity, Spread = l.rays.spread })
	set(child(Lighting, "DepthOfFieldEffect"), {
		FarIntensity = l.blur.far, NearIntensity = l.blur.near, FocusDistance = l.blur.focus, InFocusRadius = l.blur.radius,
	})
	set(child(Lighting, "Sky"), { StarCount = math.floor(l.sky.stars), SunAngularSize = l.sky.sun, MoonAngularSize = l.sky.moon })
	-- clouds only show when they are inside Terrain
	set(child(workspace.Terrain, "Clouds"), { Cover = l.clouds.cover, Density = l.clouds.density, Color = l.clouds.color })
end

for name, preset in PRESETS do
	PRESETS[name] = ready(preset)
end

if not RunService:IsRunning() then
	-- editing: set it once. Technology cannot be set by a script any more, LightingStyle can
	show(PRESETS[START])
	pcall(function()
		Lighting.LightingStyle = Enum.LightingStyle.Realistic
		Lighting.PrioritizeLightingQuality = true
	end)
	game:GetService("ChangeHistoryService"):SetWaypoint("Light: " .. START)
	print("Light set to " .. START)
	return
end

local ORDER = { "evening", "day", "sunset", "night" }
local now, seen, from, to, began = START, PRESETS[START], nil, nil, 0
show(seen)

local function go(name)
	if PRESETS[name] and name ~= now then
		now, from, to, began = name, seen, PRESETS[name], os.clock()
	end
end

RunService.Heartbeat:Connect(function()
	if from then
		local x = math.min(1, (os.clock() - began) / FADE)
		seen = if x < 1 then mix(from, to, x * x * (3 - 2 * x)) else to
		show(seen)
		if x >= 1 then
			from = nil
		end
	end
end)
workspace:GetAttributeChangedSignal("Light"):Connect(function()
	go(workspace:GetAttribute("Light"))
end)
go(workspace:GetAttribute("Light"))
UserInputService.InputBegan:Connect(function(input, busy)
	if not busy and input.KeyCode == Enum.KeyCode.L then
		go(ORDER[table.find(ORDER, now) % #ORDER + 1])
	end
end)

if RunService:IsStudio() then
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn = "LightSwitcher", false
	for i, name in ORDER do
		local b = Instance.new("TextButton")
		b.Size, b.Position = UDim2.fromOffset(84, 34), UDim2.new(0, 12 + (i - 1) * 92, 1, -46)
		b.BackgroundColor3, b.TextColor3 = Color3.fromHex("2B2433"), Color3.fromHex("FFE3A0")
		b.Text, b.TextSize, b.Font = string.upper(string.sub(name, 1, 1)) .. string.sub(name, 2), 16, Enum.Font.BuilderSansBold
		local corner = Instance.new("UICorner")
		corner.Parent = b
		b.Activated:Connect(function()
			go(name)
		end)
		b.Parent = gui
	end
	gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
end
