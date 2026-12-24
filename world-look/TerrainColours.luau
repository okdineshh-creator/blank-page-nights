--!nocheck
-- TerrainColours: the colours of our ground, place by place. Paste all of it into Studio's Command Bar and press Enter.
-- The game sets them by itself while it runs, so this is only for looking at the land while editing. A colour belongs to a
-- material everywhere in the place file, so only one place can be right at a time: write its name into PLACE.
local PLACE = "chimewick" -- or paperwood, kilnDeep, saltstair, kiteReach, mirrorwinter

local COLOURS = {
	chimewick = { water = "2F5661", Cobblestone = "7A746B", Grass = "4F6239", Ground = "64543F", LeafyGrass = "4A5432", Limestone = "81776A", Mud = "4A3E33", Rock = "77726C", Slate = "57565C" },
	paperwood = { water = "101A1E", Grass = "4C5F35", Ground = "5A4A38", LeafyGrass = "6E6A33", Limestone = "8E8469", Mud = "3A342C" },
	kilnDeep = { water = nil, Basalt = "4C484E", CrackedLava = "6A3A24", Ground = "7C6C62", Slate = "6B666C" },
	saltstair = { water = "1E5C68", Cobblestone = "76807C", LeafyGrass = "3F5A48", Limestone = "8C948C", Salt = "CDBDB0", Sand = "6E7E70", Slate = "505E60" },
	kiteReach = { water = nil, Basalt = "5B606A", Grass = "56654A", Ground = "655D50", Slate = "7A7F88" },
	mirrorwinter = { water = nil, Glacier = "7FAACB", Ice = "9DBEDA", Slate = "485468", Snow = "D3DEED" },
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
