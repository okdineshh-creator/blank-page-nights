--!strict
-- The light of the world: day, sunset, night, and the plain light of a blank page. An area picks one and says what it
-- changes: { base = "day", air = { haze = 2 } }. Every number is a starting point until it has been seen in Studio.
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

export type Mood = { [string]: any }
local Light = {}

-- from points at the sun, or at the moon when night is true. clock and latitude are what puts it there
Light.presets = {
	-- presets begin (tools/world/paste.luau copies this part)
	day = {
		clock = 14.3, latitude = 52, from = { -0.5, 0.72, 0.48 }, night = false, dark = false,
		brightness = 3, exposure = 0.05, shadow = 0.12, diffuse = 0.6, specular = 0.35,
		ambient = "68668A", outdoor = "8C94C4", top = "403016", bottom = "12142C",
		air = { density = 0.28, offset = 0.15, haze = 1.2, glare = 0.15, color = "BFD8F7", decay = "7C9BE0" },
		tone = { brightness = 0.01, contrast = 0.07, saturation = 0.14, tint = "FFFBF1" },
		bloom = { intensity = 0.35, size = 22, threshold = 1.5 },
		rays = { intensity = 0.07, spread = 0.7 },
		blur = { far = 0.1, near = 0, focus = 60, radius = 320 },
		clouds = { cover = 0.58, density = 0.45, color = "FFFFFF" },
		sky = { stars = 0, sun = 13, moon = 9 },
	},
	sunset = {
		clock = 16.3, latitude = 60, from = { -0.72, 0.34, 0.6 }, night = false, dark = true,
		brightness = 2.6, exposure = 0.1, shadow = 0.18, diffuse = 0.55, specular = 0.45,
		ambient = "705882", outdoor = "9678AA", top = "8C4814", bottom = "28183C",
		air = { density = 0.33, offset = 0.1, haze = 2, glare = 0.5, color = "F0B79A", decay = "E07A4E" },
		tone = { brightness = 0.01, contrast = 0.08, saturation = 0.16, tint = "FFF1E2" },
		bloom = { intensity = 0.5, size = 26, threshold = 1.3 },
		rays = { intensity = 0.13, spread = 0.9 },
		blur = { far = 0.12, near = 0, focus = 60, radius = 300 },
		clouds = { cover = 0.5, density = 0.4, color = "FFD3B8" },
		sky = { stars = 0, sun = 18, moon = 9 },
	},
	night = {
		clock = 26.4, latitude = 32, from = { -0.5, 0.68, 0.53 }, night = true, dark = true,
		brightness = 2.2, exposure = 0.25, shadow = 0.25, diffuse = 0.5, specular = 0.5,
		ambient = "54548C", outdoor = "7076BA", top = "283460", bottom = "14142E",
		air = { density = 0.32, offset = 0.2, haze = 1.6, glare = 0, color = "7C86D8", decay = "3A3F8C" },
		tone = { brightness = 0.02, contrast = 0.07, saturation = 0.16, tint = "F0F2FF" },
		bloom = { intensity = 0.7, size = 28, threshold = 1.1 },
		rays = { intensity = 0, spread = 0.5 },
		blur = { far = 0.12, near = 0, focus = 60, radius = 280 },
		clouds = { cover = 0.42, density = 0.3, color = "8C98E0" },
		sky = { stars = 5000, sun = 13, moon = 14 },
	},
	-- presets end
	blank = {
		clock = 14.3, latitude = 52, from = { -0.5, 0.72, 0.48 }, night = false, dark = false,
		brightness = 2, exposure = 0, shadow = 0.4, diffuse = 0.5, specular = 0,
		ambient = "8F8A9A", outdoor = "C9C4D2", top = "000000", bottom = "000000",
		air = { density = 0.34, offset = 0.1, haze = 2.4, glare = 0, color = "F3ECDD", decay = "E5DAC4" },
		tone = { brightness = 0, contrast = 0.1, saturation = -0.1, tint = "FFFDF6" },
		bloom = { intensity = 0.1, size = 20, threshold = 1.8 },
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
	if best > 0.94 then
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
