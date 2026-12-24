--!nocheck
-- TerrainColours: the colours of our ground, place by place. Paste all of it into Studio's Command Bar and press Enter.
-- The game sets them by itself while it runs, so this is only for looking at the land while editing. A colour belongs to a
-- material everywhere in the place file, so only one place can be right at a time: write its name into PLACE.
local PLACE = "chimewick" -- or paperwood, kilnDeep, saltstair, kiteReach, mirrorwinter

local COLOURS = {
	--COLOURS--
}

local terrain = workspace.Terrain
for name, value in COLOURS[PLACE] do
	if name == "water" then
		terrain.WaterColor = Color3.fromHex(value)
	else
		terrain:SetMaterialColor(Enum.Material[name], Color3.fromHex(value))
	end
end
terrain.WaterTransparency, terrain.WaterReflectance = 0.35, 0.45
terrain.WaterWaveSize, terrain.WaterWaveSpeed = 0.12, 7
-- short moving grass. If this does nothing, tick Decoration on Terrain by hand
pcall(function()
	terrain.Decoration, terrain.GrassLength = true, 0.18
end)
game:GetService("ChangeHistoryService"):SetWaypoint("Ground colours")
print("Ground colours set for " .. PLACE)
