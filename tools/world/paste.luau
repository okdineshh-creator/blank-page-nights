--!nocheck
-- Writes the files people can paste into Studio, and the value tables for WORLD_LOOK.md, from the game's own presets.
--   lune run tools/world/paste out/look
local fs = require("@lune/fs")
local process = require("@lune/process")
local load = require("./load")

local out = process.args[1] or "out/look"
fs.writeDir(out)
local source = fs.readFile("src/shared/Looks/Areas/Light.luau")
local first, last = string.find(source, "\tday = {", 1, true), string.find(source, "\t-- presets end", 1, true)
local block = string.gsub(string.sub(source, first, last - 1), "%s+$", "")
local file = fs.readFile("tools/world/paste/LightSwitcher.luau")
local at, stop = string.find(file, "\t--PRESETS--", 1, true)
fs.writeFile(out .. "/LightSwitcher.luau", string.sub(file, 1, at - 1) .. block .. string.sub(file, stop + 1))
fs.copy("tools/world/paste/AmbientAir.luau", out .. "/AmbientAir.luau", true)

-- the colours of the ground, place by place
local PLACES = { "chimewick", "paperwood", "kilnDeep", "saltstair", "kiteReach", "mirrorwinter" }
local ground = {}
for _, id in PLACES do
	local land = load("src/shared/Looks/Areas/" .. id).land
	local list = {}
	for _, half in { land.home or {}, land.page } do
		for name, colour in half do
			table.insert(list, `{name} = "{string.sub(colour, 1, 6)}"`)
		end
	end
	table.sort(list)
	table.insert(ground, `\t{id} = \{ water = {if land.water then `"{land.water}"` else "nil"}, {table.concat(list, ", ")} \},`)
end
local terrain = fs.readFile("tools/world/paste/TerrainColours.luau")
local open, close = string.find(terrain, "\t--COLOURS--", 1, true)
fs.writeFile(out .. "/TerrainColours.luau", string.sub(terrain, 1, open - 1) .. table.concat(ground, "\n") .. string.sub(terrain, close + 1))

-- the tables
local presets = load("src/shared/Looks/Areas/Light").presets
local ORDER = { "evening", "day", "sunset", "night" }
local function rgb(h)
	return `{tonumber(string.sub(h, 1, 2), 16)}, {tonumber(string.sub(h, 3, 4), 16)}, {tonumber(string.sub(h, 5, 6), 16)}`
end
local function clock(n)
	return string.format("%.1f (%02d:%02d)", n % 24, n % 24 // 1, math.round(n % 1 * 60))
end
local TABLES = {
	{ "Lighting", {
		{ "ClockTime", "clock", clock }, { "GeographicLatitude", "latitude" }, { "Brightness", "brightness" }, { "ExposureCompensation", "exposure" },
		{ "Ambient", "ambient", rgb }, { "OutdoorAmbient", "outdoor", rgb }, { "ColorShift_Top", "top", rgb }, { "ColorShift_Bottom", "bottom", rgb },
		{ "ShadowSoftness", "shadow" }, { "EnvironmentDiffuseScale", "diffuse" }, { "EnvironmentSpecularScale", "specular" },
	} },
	{ "Atmosphere", { { "Density", "air.density" }, { "Offset", "air.offset" }, { "Haze", "air.haze" }, { "Glare", "air.glare" }, { "Color", "air.color", rgb }, { "Decay", "air.decay", rgb } } },
	{ "ColorCorrectionEffect", { { "Brightness", "tone.brightness" }, { "Contrast", "tone.contrast" }, { "Saturation", "tone.saturation" }, { "TintColor", "tone.tint", rgb } } },
	{ "BloomEffect", { { "Intensity", "bloom.intensity" }, { "Size", "bloom.size" }, { "Threshold", "bloom.threshold" } } },
	{ "SunRaysEffect", { { "Intensity", "rays.intensity" }, { "Spread", "rays.spread" } } },
	{ "DepthOfFieldEffect", { { "FarIntensity", "blur.far" }, { "NearIntensity", "blur.near" }, { "FocusDistance", "blur.focus" }, { "InFocusRadius", "blur.radius" } } },
	{ "Sky", { { "StarCount", "sky.stars" }, { "SunAngularSize", "sky.sun" }, { "MoonAngularSize", "sky.moon" } } },
	{ "Clouds (inside Terrain)", { { "Cover", "clouds.cover" }, { "Density", "clouds.density" }, { "Color", "clouds.color", rgb } } },
}
local lines = {}
for _, t in TABLES do
	table.insert(lines, `\n**{t[1]}**\n\n| Property | Evening | Day | Sunset | Night |\n|---|---|---|---|---|`)
	for _, row in t[2] do
		local cells = {}
		for _, name in ORDER do
			local v = presets[name]
			for key in string.gmatch(row[2], "%w+") do
				v = v[key]
			end
			table.insert(cells, if row[3] then row[3](v) else tostring(v))
		end
		table.insert(lines, `| {row[1]} | {table.concat(cells, " | ")} |`)
	end
end
local page = fs.readFile("tools/world/paste/WORLD_LOOK.md")
local from, to = string.find(page, "<!--TABLES-->", 1, true)
fs.writeFile(out .. "/WORLD_LOOK.md", string.sub(page, 1, from - 1) .. table.concat(lines, "\n") .. string.sub(page, to + 1))
print("written to " .. out)
