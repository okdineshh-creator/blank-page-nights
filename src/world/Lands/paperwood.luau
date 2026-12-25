--!strict
-- The land of Paperwood: a bowl in an old forest. Its cliffs lie in thin pale layers, like the edge of a shut book, with moss
-- on every shelf, and in the north lies a lake of black ink.
local Land = require(script.Parent.Parent.Land)
local Realm = require(script.Parent.Parent.Realm)

local ramp, hills, ridge, ledge, box, off = Land.ramp, Land.hills, Land.ridge, Land.ledge, Land.box, Land.off
local min, abs = math.min, math.abs

local PATHS = { { { 0, 96 }, { 0, -930 } }, { { 0, 72 }, { -34, 82 } }, { { 0, 66 }, { 36, 74 } } }

local function at(x: number, z: number): (number, string, string)
	local d = min(box(x, z, -50, 50, 12, 106, 22), Realm.clear(x, z))
	local rough = hills(x, z, 58, 3)
	if d <= 0 then
		local way = min(off(x, z, PATHS[1]), off(x, z, PATHS[2]), off(x, z, PATHS[3])) + hills(x, z, 12, 4) * 7
		local top = if way < 7 then "Ground" elseif hills(x, z, 24, 9) > 0.22 then "LeafyGrass" else "Grass"
		local h = Land.walk(top, hills(x, z, 20, 5))
		if Realm.far(x, z) < 51 then
			h = -1.6
		end
		return h, top, "Limestone"
	end
	-- banks of roots and moss, then shelves of old pages, one on top of the other
	local crag = ridge(x, z, 58, 4)
	local up = ramp(0, 12, d) * (2 + 3 * rough) + ramp(8, 24, d + 7 * rough) * (13 + 17 * crag) + ramp(32, 66, d + 15 * rough) * (22 + 24 * crag) + ramp(84, 170, d + 12 * rough) * (30 + 30 * crag) + ramp(200, 320, d) * 44
	if z > -6 and z < 40 and abs(x) < 120 then
		up = min(up, 15 + 6 * crag)
	end
	up = ledge(up + rough * 4, 9, 0.34)
	local lake = ramp(-932, -954, z + rough * 6) * (1 - ramp(150, 226, abs(x) + rough * 26))
	up += (-17 - up) * lake
	-- only some of the layers are bare. Roots and soil cover the rest
	local side = if lake > 0.4 then "Mud" elseif hills(x, z, 44, 12) > 0.02 then "Limestone" else "Ground"
	return up, if lake > 0.4 then "Mud" elseif hills(x, z, 34, 8) > 0.12 then "LeafyGrass" else "Grass", side
end

local plot: Land.Plot = { x0 = -308, x1 = 308, z0 = -1190, z1 = 260, water = -4, steep = 8, at = at }
return plot
