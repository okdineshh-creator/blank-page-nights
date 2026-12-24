--!strict
-- The land of Paperwood: a bowl in an old forest. Its cliffs lie in thin pale layers, like the edge of a shut book, with moss
-- on every shelf, and in the north lies a lake of black ink.
local Land = require(script.Parent.Parent.Land)
local Realm = require(script.Parent.Parent.Realm)

local ramp, hills, ridge, ledge, disc, box, off = Land.ramp, Land.hills, Land.ridge, Land.ledge, Land.disc, Land.box, Land.off
local min, abs = math.min, math.abs

local PATHS = { { { 0, 96 }, { 0, 14 }, { 0, -60 }, { 0, -175 }, { 0, -240 } }, { { -115, -60 }, { 0, -60 }, { 115, -60 } }, { { 0, 72 }, { -34, 82 } }, { { 0, 66 }, { 36, 74 } } }

local function at(x: number, z: number): (number, string, string)
	local d = min(box(x, z, -50, 50, 12, 106, 22), Realm.outside(x, z))
	local rough = hills(x, z, 58, 3)
	if d <= 0 then
		local way = min(off(x, z, PATHS[1]), off(x, z, PATHS[2]), off(x, z, PATHS[3]), off(x, z, PATHS[4])) + hills(x, z, 12, 4) * 7
		local top = if way < 7 then "Ground" elseif hills(x, z, 24, 9) > 0.22 then "LeafyGrass" else "Grass"
		local h = Land.walk(top, hills(x, z, 20, 5))
		for _, r in Realm.RINGS do
			if disc(x, z, r[1], r[2], 0) < 51 then
				h = -1.6
			end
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
	local lake = ramp(-242, -264, z + rough * 6) * (1 - ramp(150, 226, abs(x) + rough * 26))
	up += (-17 - up) * lake
	-- only some of the layers are bare. Roots and soil cover the rest
	local side = if lake > 0.4 then "Mud" elseif hills(x, z, 44, 12) > 0.02 then "Limestone" else "Ground"
	return up, if lake > 0.4 then "Mud" elseif hills(x, z, 34, 8) > 0.12 then "LeafyGrass" else "Grass", side
end

local plot: Land.Plot = { x0 = -404, x1 = 404, z0 = -500, z1 = 260, water = -4, steep = 8, at = at }
return plot
