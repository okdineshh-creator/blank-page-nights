--!strict
-- The light of the world: day, evening, sunset, night, and the plain light of a blank page. An area picks one and says what it
-- changes: { base = "day", air = { haze = 2.4 } }.
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

export type Mood = { [string]: any }
local Light = {}

-- How Studio makes a picture of these, measured by others and checked against a picture of our game (25 Dec 2026):
-- * The sun is white at every hour. Only a bright, strong colour in top makes it golden; a dull one does nothing.
-- * Under 2, haze does next to nothing. From 2.2 it paints the sky up from the horizon. Away from the sun that is the light of the
--   blue sky times color squared, toward the sun it is the sun times glare. A dark decay keeps the glare close to the sun.
-- * Density is felt to the fourth power: 0.33 takes a tenth of what is 100 studs away.
-- * Every light sits half a stop under (exposure), which keeps the sky deep. Paint.glow counts on it, so keep it the same.
-- * After half past five the sun is nearly gone, and at night the sky is black and the moon gives a twentieth of its brightness.
-- from points at the sun, or at the moon when night is true. clock and latitude are what puts it there
Light.presets = {
	-- presets begin (tools/world/paste.luau copies this part)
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
	-- presets end
	-- a clean page: white in every direction, soft grey shade
	blank = {
		clock = 15.7, latitude = 52, from = { -0.72, 0.5, 0.48 }, night = false, dark = false,
		brightness = 3.6, exposure = -0.5, shadow = 0.4, diffuse = 0.3, specular = 0,
		ambient = "B8B4C4", outdoor = "D8D4E0", top = "000000", bottom = "000000",
		air = { density = 0.3, offset = 0.3, haze = 3, glare = 0.55, color = "FFC6A8", decay = "FFFFFF" },
		tone = { brightness = 0, contrast = 0.06, saturation = -0.1, tint = "FFFDF6" },
		bloom = { intensity = 0.05, size = 18, threshold = 3 },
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

local made: { [any]: { [any]: Mood } } = {}
local NOTHING = {}

-- spec is the name of a preset, or a table with base and changes. extra = more changes on top
function Light.of(spec: any, extra: any?): Mood
	local change = extra or NOTHING
	local shelf = made[change] or {}
	made[change] = shelf
	if not shelf[spec] then
		local whole = if type(spec) == "string" then Light.presets[spec] else merge(Light.presets[spec.base], spec)
		shelf[spec] = ready(merge(whole, change))
	end
	return shelf[spec]
end

-- Between two lights. Out of the night time runs forward, into the next day.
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
	if a.night and b.clock < a.clock then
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
