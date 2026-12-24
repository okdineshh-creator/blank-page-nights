--!strict
-- The land of Kiln Deep: the inside of a burning mountain. The courts are islands of black rock in a moat of lava, and in
-- the north the lava opens into a lake.
local Land = require(script.Parent.Parent.Land)
local Realm = require(script.Parent.Parent.Realm)

local ramp, hills, ridge, ledge, disc, box, off = Land.ramp, Land.hills, Land.ridge, Land.ledge, Land.disc, Land.box, Land.off
local min, abs = math.min, math.abs

local PATHS = { { { 0, 96 }, { 0, 14 }, { 0, -60 }, { 0, -175 }, { 0, -240 } }, { { -115, -60 }, { 0, -60 }, { 115, -60 } }, { { 0, 72 }, { -34, 82 } }, { { 0, 66 }, { 36, 74 } } }

local function at(x: number, z: number): (number, string, string)
	local d = min(box(x, z, -50, 50, 12, 106, 22), Realm.outside(x, z))
	local rough = hills(x, z, 50, 7)
	if d <= 0 then
		local way = min(off(x, z, PATHS[1]), off(x, z, PATHS[2]), off(x, z, PATHS[3]), off(x, z, PATHS[4])) + hills(x, z, 12, 4) * 7
		local top = if way < 8 then "Ground" elseif hills(x, z, 22, 9) > 0.1 then "Slate" else "Basalt"
		local h = Land.walk(top, hills(x, z, 18, 5))
		for _, r in Realm.RINGS do
			if disc(x, z, r[1], r[2], 0) < 51 then
				h = -1.6
			end
		end
		return h, top, "Basalt"
	end
	-- a broken rim, the moat, then black cliffs in tall steps
	local crag = ridge(x, z, 46, 8)
	local shore = d + 5 * rough
	local up = ramp(0, 5, d) * (0.1 + 1.4 * crag) + ramp(26, 37, shore) * (17 + 19 * crag) + ramp(42, 68, d + 13 * rough) * (22 + 30 * crag) + ramp(86, 160, d + 12 * rough) * (30 + 34 * crag) + ramp(180, 300, d) * 60
	if z > -6 and z < 44 and abs(x) < 120 then
		up = min(up, 14 + 7 * crag)
	end
	up = ledge(up + rough * 3, 13, 0.2)
	local moat = ramp(4, 9, shore) * (1 - ramp(22, 30, shore))
	local lake = ramp(-236, -254, z + rough * 7) * (1 - ramp(190, 262, abs(x) + rough * 30))
	local low = math.max(moat, lake)
	up += (-19 - up) * low
	return up, if low > 0.25 or (d < 40 and hills(x, z, 15, 11) > 0.46) then "CrackedLava" else "Basalt", if hills(x, z, 40, 12) > 0.24 then "Slate" else "Basalt"
end

local plot: Land.Plot = { x0 = -404, x1 = 404, z0 = -500, z1 = 260, water = nil, steep = 9, at = at }
return plot
