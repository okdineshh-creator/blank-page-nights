--!strict
-- The land of Saltstair Harbor: stone quays in a drowned town. The sea stands between the courts and the streets, cliffs of
-- salt climb behind them in steps, and in the north there is only water.
local Land = require(script.Parent.Parent.Land)
local Realm = require(script.Parent.Parent.Realm)

local ramp, hills, ridge, ledge, disc, box, off = Land.ramp, Land.hills, Land.ridge, Land.ledge, Land.disc, Land.box, Land.off
local min, max, abs = math.min, math.max, math.abs

local PATHS = { { { 0, 96 }, { 0, 14 }, { 0, -60 }, { 0, -175 }, { 0, -240 } }, { { -115, -60 }, { 0, -60 }, { 115, -60 } }, { { 0, 72 }, { -34, 82 } }, { { 0, 66 }, { 36, 74 } } }

-- the salt stairs: x, z of the lowest step, the place it looks at, how wide, how many steps of 12 up and 13 back
local STAIRS = { { -250, -72, -115, -60, 56, 5 }, { 250, -40, 115, -60, 58, 5 }, { -122, 108, 0, 62, 38, 4 }, { 126, 98, 0, 62, 38, 4 }, { -134, -222, 0, -175, 42, 4 }, { 172, -188, 0, -160, 40, 4 } }

local function at(x: number, z: number): (number, string, string)
	local d = min(box(x, z, -50, 50, 12, 106, 22), Realm.outside(x, z))
	local rough = hills(x, z, 50, 3)
	if d <= 0 then
		local way = min(off(x, z, PATHS[1]), off(x, z, PATHS[2]), off(x, z, PATHS[3]), off(x, z, PATHS[4])) + hills(x, z, 12, 4) * 7
		local top = if way < 8 then "Cobblestone" elseif hills(x, z, 20, 9) > 0.24 then "LeafyGrass" else "Limestone"
		local h = Land.walk(top, hills(x, z, 18, 5))
		for _, r in Realm.RINGS do
			if disc(x, z, r[1], r[2], 0) < 51 then
				h = -1.6
			end
		end
		return h, top, "Slate"
	end
	-- the harbour floor with its reefs, two or three steps of salt, then dark cliffs
	local crag = ridge(x, z, 44, 8)
	local shore = d + 9 * rough
	local reef = ramp(0.7, 0.92, ridge(x, z, 30, 21)) * ramp(16, 30, d)
	local floor = -19 + 4 * hills(x, z, 34, 6) + 15 * reef
	local edge = d + 15 * rough
	local up = ramp(74, 88, shore) * 13 + ramp(92, 102, edge) * 12 + ramp(108, 118, edge) * 12 + ramp(128, 156, edge) * (24 + 40 * crag) + ramp(176, 240, edge) * (26 + 44 * crag) + ramp(260, 340, d) * 50
	if z > -6 and z < 44 and abs(x) < 134 then
		up = min(up, 14 + 7 * crag)
	end
	local salt = edge < 126 + 14 * hills(x, z, 24, 12)
	up = ledge(up + rough * 2, 12, if salt then 0.04 else 0.2) + (if salt then 0.3 else 1) * hills(x, z, 14, 2)
	-- room for the stairs
	for _, s in STAIRS do
		local ux, uz = s[1] - s[3], s[2] - s[4]
		local long = math.sqrt(ux * ux + uz * uz)
		local back, side = ((x - s[1]) * ux + (z - s[2]) * uz) / long, abs((x - s[1]) * uz - (z - s[2]) * ux) / long
		if back > -40 and back < s[6] * 13 + 10 and side < s[5] / 2 + 6 then
			up = min(up, max(-14, back * 12 / 13 - 6))
		end
	end
	-- the open sea
	local sea = ramp(-232, -262, z + rough * 14) * (1 - ramp(224, 326, abs(x) + rough * 34))
	local low = max(1 - ramp(66, 78, shore), sea)
	local h = up + (floor - up) * low
	if d < 7 then
		h = -0.8 + (h + 0.8) * ramp(0.5, 7, d)
	end
	local top = if h < -1 then "Sand" elseif d < 7 then "Limestone" elseif salt then "Salt" elseif hills(x, z, 42, 14) > -0.2 then "LeafyGrass" else "Slate"
	return h, top, if salt and h > 2.5 then "Salt" else "Slate"
end

local plot: Land.Plot = { x0 = -404, x1 = 404, z0 = -500, z1 = 260, water = -2.4, steep = 9, at = at, spots = STAIRS }
return plot
