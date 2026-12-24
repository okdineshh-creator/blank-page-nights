--!strict
-- The light of the world: day, evening, sunset, night, and the plain light of a blank page. An area picks one and says what it
-- changes: { base = "day", air = { haze = 2 } }. Every number is a starting point until it has been seen in Studio.
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

export type Mood = { [string]: any }
local Light = {}

-- from points at the sun, or at the moon when night is true. clock and latitude are what puts it there
Light.presets = {
	-- presets begin (tools/world/paste.luau copies this part)
	day = {
		clock = 15.5, latitude = 44, from = { -0.74, 0.58, 0.36 }, night = false, dark = false,
		brightness = 2.6, exposure = 0, shadow = 0.12, diffuse = 0.45, specular = 0.35,
		ambient = "3E4056", outdoor = "5C6484", top = "3A2812", bottom = "101428",
		air = { density = 0.33, offset = 0.12, haze = 1.5, glare = 0.25, color = "C4CEDA", decay = "8C9AB4" },
		tone = { brightness = 0, contrast = 0.12, saturation = 0.02, tint = "FFF8EC" },
		bloom = { intensity = 0.3, size = 24, threshold = 1.8 },
		rays = { intensity = 0.09, spread = 0.75 },
		blur = { far = 0.08, near = 0, focus = 60, radius = 340 },
		clouds = { cover = 0.62, density = 0.5, color = "F4EEE6" },
		sky = { stars = 0, sun = 13, moon = 9 },
	},
	-- the low golden sun of the lobby: long shadows over the square
	evening = {
		clock = 15.7, latitude = 52, from = { -0.72, 0.5, 0.48 }, night = false, dark = true,
		brightness = 2.7, exposure = 0, shadow = 0.12, diffuse = 0.5, specular = 0.4,
		ambient = "474660", outdoor = "686C92", top = "5A3A14", bottom = "14162C",
		air = { density = 0.33, offset = 0.1, haze = 2.1, glare = 0.4, color = "E8C3A0", decay = "B08A80" },
		tone = { brightness = 0, contrast = 0.11, saturation = 0.04, tint = "FFF6E8" },
		bloom = { intensity = 0.34, size = 24, threshold = 1.7 },
		rays = { intensity = 0.14, spread = 0.9 },
		blur = { far = 0.08, near = 0, focus = 60, radius = 340 },
		clouds = { cover = 0.6, density = 0.5, color = "FFE2C0" },
		sky = { stars = 0, sun = 17, moon = 9 },
	},
	-- the last light over the war fields. The shade stays bright enough to see enemies and warning marks on a phone
	sunset = {
		clock = 14.4, latitude = 51, from = { -0.52, 0.72, 0.46 }, night = false, dark = true,
		brightness = 2.3, exposure = 0, shadow = 0.15, diffuse = 0.55, specular = 0.45,
		ambient = "5A4C6E", outdoor = "7A7496", top = "64380F", bottom = "241838",
		air = { density = 0.36, offset = 0.06, haze = 2.6, glare = 0.3, color = "D9A38C", decay = "70527C" },
		tone = { brightness = 0, contrast = 0.12, saturation = 0.04, tint = "FFF0E2" },
		bloom = { intensity = 0.4, size = 24, threshold = 1.6 },
		rays = { intensity = 0.12, spread = 0.9 },
		blur = { far = 0.1, near = 0, focus = 60, radius = 320 },
		clouds = { cover = 0.62, density = 0.55, color = "F0B896" },
		sky = { stars = 0, sun = 18, moon = 9 },
	},
	night = {
		clock = 26.4, latitude = 32, from = { -0.5, 0.68, 0.53 }, night = true, dark = true,
		brightness = 1.7, exposure = 0, shadow = 0.25, diffuse = 0.5, specular = 0.5,
		ambient = "3E4268", outdoor = "5C6698", top = "1A2648", bottom = "14162E",
		air = { density = 0.36, offset = 0.12, haze = 2, glare = 0, color = "7686C0", decay = "343C74" },
		tone = { brightness = 0, contrast = 0.1, saturation = 0.04, tint = "EEF2FF" },
		bloom = { intensity = 0.42, size = 24, threshold = 1.6 },
		rays = { intensity = 0, spread = 0.5 },
		blur = { far = 0.1, near = 0, focus = 60, radius = 300 },
		clouds = { cover = 0.5, density = 0.35, color = "7F8CC4" },
		sky = { stars = 5000, sun = 13, moon = 15 },
	},
	-- presets end
	blank = {
		clock = 15.7, latitude = 52, from = { -0.72, 0.5, 0.48 }, night = false, dark = false,
		brightness = 1.4, exposure = 0, shadow = 0.4, diffuse = 0.4, specular = 0,
		ambient = "6A6674", outdoor = "8E8A98", top = "000000", bottom = "000000",
		air = { density = 0.34, offset = 0.1, haze = 2.4, glare = 0, color = "F3ECDD", decay = "E5DAC4" },
		tone = { brightness = 0, contrast = 0.1, saturation = -0.1, tint = "FFFDF6" },
		bloom = { intensity = 0.05, size = 18, threshold = 2 },
		rays = { intensity = 0, spread = 0.5 },
		blur = { far = 0, near = 0, focus = 60, radius = 320 },
		clouds = { cover = 0.4, density = 0.2, color = "FFFFFF" },
		sky = { stars = 0, sun = 0, moon = 9 },
	},
} :: { [string]: any }

-- ───────────────────────── making a light ─────────────────────────

local function merge(base: any, change: any): any
	local out = table.clone(base)
	for k, v in change do
		if k ~= "base" then
			out[k] = if type(v) == "table" and type(base[k]) == "table" then merge(base[k], v) else v
		end
	end
	return out
end

-- colour text becomes a Color3
local function ready(raw: any): any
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

local made: { [any]: Mood } = {}

-- spec is the name of a preset, or a table with base and changes
function Light.of(spec: any): Mood
	local mood = made[spec]
	if not mood then
		mood = ready(if type(spec) == "string" then Light.presets[spec] else merge(Light.presets[spec.base], spec))
		made[spec] = mood
	end
	return mood
end

-- Between two lights. Time only runs forward, so night comes after sunset and day comes after night.
function Light.mix(a: any, b: any, x: number): any
	if typeof(a) == "Color3" then
		return (a :: any):Lerp(b, x)
	elseif type(a) == "number" then
		return a + (b - a) * x
	elseif type(a) ~= "table" then
		return if x < 0.5 then a else b
	end
	local out = {}
	for k, v in a do
		out[k] = Light.mix(v, b[k], x)
	end
	if a.clock and b.clock < a.clock then
		out.clock = a.clock + (b.clock + 24 - a.clock) * x
	end
	return out
end

-- Roblox only lets us set the clock. This checks that the light comes from where the preset wants it, and looks for a
-- better clock if it does not.
function Light.aim(mood: Mood)
	local want = Vector3.new(mood.from[1], mood.from[2], mood.from[3]).Unit
	local function score(clock: number, latitude: number): number
		Lighting.ClockTime, Lighting.GeographicLatitude = clock % 24, latitude
		return (if mood.night then Lighting:GetMoonDirection() else Lighting:GetSunDirection()):Dot(want)
	end
	local best = score(mood.clock, mood.latitude)
	if best > 0.97 then
		return
	end
	for latitude = -80, 80, 8 do
		for half = 0, 47 do
			local found = score(half / 2, latitude)
			if found > best and (Lighting:GetSunDirection().Y < 0) == mood.night then
				best, mood.latitude, mood.clock = found, latitude, half / 2 + (if mood.night and half < 24 then 24 else 0)
			end
		end
	end
end

-- ───────────────────────── showing it ─────────────────────────

local function child(parent: Instance, class: string): any
	local name = "World" .. class
	local c = parent:FindFirstChild(name)
	if not c then
		c = Instance.new(class :: any)
		c.Name = name
		c.Parent = parent
	end
	return c
end

function Light.show(l: Mood, weak: boolean)
	local g = Lighting
	g.ClockTime, g.GeographicLatitude = l.clock % 24, l.latitude
	g.Brightness, g.ExposureCompensation, g.ShadowSoftness = l.brightness, l.exposure, l.shadow
	g.EnvironmentDiffuseScale, g.EnvironmentSpecularScale = l.diffuse, l.specular
	g.Ambient, g.OutdoorAmbient, g.ColorShift_Top, g.ColorShift_Bottom = l.ambient, l.outdoor, l.top, l.bottom
	local air = child(g, "Atmosphere")
	air.Density, air.Offset, air.Haze, air.Glare = l.air.density, l.air.offset, l.air.haze, l.air.glare
	air.Color, air.Decay = l.air.color, l.air.decay
	local tone = child(g, "ColorCorrectionEffect")
	tone.Brightness, tone.Contrast, tone.Saturation, tone.TintColor = l.tone.brightness, l.tone.contrast, l.tone.saturation, l.tone.tint
	local bloom = child(g, "BloomEffect")
	bloom.Intensity, bloom.Size, bloom.Threshold, bloom.Enabled = l.bloom.intensity, l.bloom.size, l.bloom.threshold, not weak
	local rays = child(g, "SunRaysEffect")
	rays.Intensity, rays.Spread, rays.Enabled = l.rays.intensity, l.rays.spread, not weak and l.rays.intensity > 0
	local blur = child(g, "DepthOfFieldEffect")
	blur.FarIntensity, blur.NearIntensity, blur.FocusDistance, blur.InFocusRadius = l.blur.far, l.blur.near, l.blur.focus, l.blur.radius
	blur.Enabled = not weak
	local sky = child(g, "Sky")
	sky.StarCount, sky.SunAngularSize, sky.MoonAngularSize = math.floor(l.sky.stars), l.sky.sun, l.sky.moon
	-- clouds only show under Terrain
	local ground = Workspace:FindFirstChildOfClass("Terrain")
	if ground then
		local clouds = child(ground, "Clouds")
		clouds.Cover, clouds.Density, clouds.Color = l.clouds.cover, l.clouds.density, l.clouds.color
	end
end

return Light
