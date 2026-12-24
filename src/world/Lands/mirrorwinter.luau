--!strict
-- The land of Mirrorwinter: a high valley of black rock and snow. The arrival court is a pool of clear ice with a deep blue
-- hollow under it, and behind the last ring lies the frozen sea bed where the great wave stopped.
local Land = require(script.Parent.Parent.Land)
local Realm = require(script.Parent.Parent.Realm)

local ramp, hills, ridge, ledge, disc, box, off = Land.ramp, Land.hills, Land.ridge, Land.ledge, Land.disc, Land.box, Land.off
local min, abs = math.min, math.abs

local PATHS = { { { 0, 14 }, { 0, -60 }, { 0, -175 }, { 0, -240 } }, { { -115, -60 }, { 0, -60 }, { 115, -60 } } }

local function at(x: number, z: number): (number, string, string)
	local pool = box(x, z, -48, 48, 21, 105, 14)
	-- the hollow reaches under the gate, because the gate's mirror image hangs in it
	if pool < -1 or (abs(x) < 62 and z > -7 and z < 28) then
		return -92, "Glacier", "Glacier"
	end
	local court = Realm.outside(x, z)
	local d = min(pool, court)
	local rough = hills(x, z, 64, 4)
	if d <= 0 then
		local way = min(off(x, z, PATHS[1]), off(x, z, PATHS[2])) + hills(x, z, 13, 4) * 7
		local top = if way < 10 or hills(x, z, 24, 9) > 0.34 then "Ice" else "Snow"
		local h = Land.walk(top, hills(x, z, 20, 5))
		for _, r in Realm.RINGS do
			if disc(x, z, r[1], r[2], 0) < 51 then
				h = -1.6
			end
		end
		return h, top, "Slate"
	end
	-- drifts at the foot, then black cliffs in ledges with snow on every step
	local crag = ridge(x, z, 52, 6)
	local up = ramp(0, 9, d) * (3 + 3 * rough) + ramp(6, 17, d + 5 * rough) * (17 + 18 * crag) + ramp(22, 44, d + 12 * rough) * (22 + 26 * crag) + ramp(56, 100, d + 14 * rough) * (30 + 30 * crag) + ramp(110, 230, d) * 60
	if z > -6 and z < 40 and abs(x) < 120 then
		up = min(up, 20 + 7 * crag)
	end
	up = ledge(up + rough * 4, 16, 0.28)
	-- the sea bed in the north, wide open
	local sea = ramp(-222, -262, z) * (1 - ramp(210, 300, abs(x)))
	up += (-3 + 2.4 * hills(x, z, 30, 8) - up) * sea
	-- snow clings to some of the steep faces too
	local side = if sea > 0.6 then "Glacier" elseif up > 13 and hills(x, z, 30, 12) > 0.2 then "Snow" else "Slate"
	return up, if sea > 0.6 and hills(x, z, 40, 10) > -0.05 then "Glacier" else "Snow", side
end

local plot: Land.Plot = { x0 = -404, x1 = 404, z0 = -500, z1 = 260, water = nil, steep = 15, at = at }
return plot
