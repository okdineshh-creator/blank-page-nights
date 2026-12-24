--!strict
-- The land of Vigil Hold and the war fields of Chimewick: a stronghold on a cliff over a deep valley, and four old duel
-- courts among the crags. The lobby has its own materials, because it never loses its colour.
local Land = require(script.Parent.Parent.Land)
local Realm = require(script.Parent.Parent.Realm)

local ramp, hills, ridge, ledge, disc, box, off = Land.ramp, Land.hills, Land.ridge, Land.ledge, Land.disc, Land.box, Land.off
local min, max = math.min, math.max

-- worn ways across the grass of the lobby
local WAYS = { { { 0, 160 }, { 2, 112 }, { 0, 70 }, { 0, 16 } }, { { 0, 70 }, { -34, 48 }, { -56, 36 } }, { { 0, 70 }, { 38, 48 }, { 58, 34 } }, { { 0, 70 }, { 56, 78 }, { 96, 84 }, { 150, 84 } }, { { 0, 70 }, { -44, 92 }, { -62, 98 } }, { { 0, 80 }, { 36, 96 }, { 60, 106 } }, { { 0, 90 }, { -30, 112 }, { -54, 122 } } }
-- the paved way from the square to Power Level Grinding, which the lobby builds on it
local ROAD = { { 34, 92 }, { 54, 86.5 }, { 67, 79.6 }, { 85, 81 } }
-- and through the courts
local PATHS = { { { 0, 14 }, { 0, -60 }, { 0, -175 }, { 0, -240 } }, { { -115, -60 }, { 0, -60 }, { 115, -60 } } }
local RIVER = { { -420, -160 }, { -330, -60 }, { -300, 60 }, { -330, 170 }, { -270, 320 } }

local function at(x: number, z: number): (number, string, string)
	local lobby = min(disc(x, z, 0, 70, 95), box(x, z, 84, 286, 17, 151, 8), box(x, z, 70, 120, 62, 106, 8))
	local court = Realm.outside(x, z)
	local d = min(lobby, court)
	local home = lobby < court
	local rough = hills(x, z, 70, 1)

	if d <= 0 then
		local roll = hills(x, z, 22, 3)
		if home then
			local way = 99
			for _, line in WAYS do
				way = min(way, off(x, z, line))
			end
			way += hills(x, z, 14, 8) * 5
			local near = disc(x, z, 0, 70, 0)
			local top = if near < 46 or way < 7 then "Cobblestone" elseif way < 11 or hills(x, z, 26, 12) > 0.42 then "Ground" else "Grass"
			-- the paving of the square and of the road has a bed of its own
			return if near < 42 or off(x, z, ROAD) < 5 then -1.9 else Land.walk(top, roll), top, "Rock"
		end
		local way = min(off(x, z, PATHS[1]), off(x, z, PATHS[2])) + hills(x, z, 13, 4) * 6
		local top = if way < 9 then "Limestone" elseif hills(x, z, 30, 6) > 0.12 then "Mud" else "LeafyGrass"
		local h = Land.walk(top, roll)
		for _, r in Realm.RINGS do
			if disc(x, z, r[1], r[2], 0) < 51 then
				h = -1.6
			end
		end
		return h, top, "Slate"
	end

	-- up: cliffs in ledges, then a high shoulder with forest
	local crag = ridge(x, z, 58, 2)
	local up = ramp(1, 10, d) * (22 + 18 * crag) + ramp(13, 26, d + 7 * rough) * (20 + 24 * crag) + ramp(34, 60, d + 12 * rough) * (22 + 26 * crag) + ramp(80, 230, d) * (60 + 40 * rough)
	-- the ridge between lobby and courts carries the curtain wall, so it is even and not too high
	if z > -8 and z < 40 and math.abs(x) < 118 then
		up = min(up, 22 + 6 * crag)
	end
	-- behind the grinding hill and behind the keep the cliffs stand higher
	up += ramp(270, 350, x) * ramp(-60, 40, z) * 44 + ramp(168, 235, z) * ramp(-150, -60, x) * 26
	up = ledge(up + rough * 5, 17, 0.3)
	-- the terrace the old keep stands on
	up += (33 - up) * (1 - ramp(0, 30, box(x, z, -76, 76, 168, 262, 14)))
	-- down: the valley to the west, under the lobby and under the left court
	local down = -ramp(2, 15, d) * (32 + 14 * crag) - ramp(17, 60, d + 8 * rough) * (36 + 8 * rough)
	local bed = off(x, z, RIVER)
	down = max(down, -76 + 5 * rough) - (1 - ramp(14, 34, bed)) * 9
	local west = max(ramp(-60, -100, x) * ramp(4, 34, z), ramp(-176, -206, x)) * (1 - ramp(-150, -250, z))
	-- the hill of the war bell, north of the last court
	local bell = 1 - ramp(20, 110, disc(x, z, 0, -345, 42))
	up = up * (1 - bell) + bell * (24 + 8 * crag)
	local h = up + (down - up) * west

	if home or (x < -60 and z > 0) then
		return h, if h < -72 then "Ground" else "Grass", "Rock"
	end
	return h, if h < -72 or rough > 0.3 then "Mud" else "LeafyGrass", "Slate"
end

local plot: Land.Plot & { road: { { number } } } = { x0 = -404, x1 = 404, z0 = -468, z1 = 300, water = -73, at = at, road = ROAD }
return plot
