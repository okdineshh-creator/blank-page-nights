--!nocheck
-- TerrainColours: painted colours for Roblox terrain. Paste all of it into Studio's Command Bar and press Enter.
-- The place keeps them. These are starting points: change a number, run it again, look.
local COLOURS = {
	Grass = { 132, 168, 82 }, LeafyGrass = { 112, 150, 72 }, Ground = { 156, 118, 84 }, Mud = { 116, 90, 72 },
	Sand = { 232, 208, 162 }, Sandstone = { 214, 176, 128 }, Limestone = { 226, 214, 188 }, Salt = { 240, 234, 226 },
	Rock = { 164, 154, 152 }, Slate = { 124, 126, 150 }, Basalt = { 76, 72, 96 }, CrackedLava = { 236, 108, 52 },
	Cobblestone = { 190, 174, 152 }, Pavement = { 208, 192, 166 }, Brick = { 190, 108, 82 }, Concrete = { 198, 190, 182 },
	Asphalt = { 98, 96, 114 }, WoodPlanks = { 168, 122, 82 }, Snow = { 240, 244, 255 }, Ice = { 180, 216, 242 }, Glacier = { 152, 198, 238 },
}
local ground = workspace.Terrain
for name, c in COLOURS do
	ground:SetMaterialColor(Enum.Material[name], Color3.fromRGB(c[1], c[2], c[3]))
end
ground.WaterColor = Color3.fromRGB(64, 150, 206)
ground.WaterTransparency, ground.WaterReflectance = 0.35, 0.4
ground.WaterWaveSize, ground.WaterWaveSpeed = 0.12, 8
workspace.GlobalWind = Vector3.new(8, 0, 3) -- bends grass, moves clouds
-- moving grass: short and even reads as painted. If this line does nothing, tick Decoration on Terrain by hand
pcall(function()
	ground.Decoration, ground.GrassLength = true, 0.35
end)
game:GetService("ChangeHistoryService"):SetWaypoint("Painted terrain")
print("Terrain colours set")
