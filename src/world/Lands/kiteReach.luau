--!strict
-- The land of Kite Reach: a storm plateau so high that its cliffs end in the clouds. Four duel courts on the open top, horns
-- of rock where the storm broke it, and nothing but air on every side.
local Land = require(script.Parent.Parent.Land)
local Realm = require(script.Parent.Parent.Realm)

local ramp, hills, ridge, ledge, disc, box, off = Land.ramp, Land.hills, Land.ridge, Land.ledge, Land.disc, Land.box, Land.off
local min, max = math.min, math.max

local PATHS = { { { 0, 96 }, { 0, 14 }, { 0, -60 }, { 0, -175 }, { 0, -240 } }, { { -115, -60 }, { 0, -60 }, { 115, -60 } }, { { 0, 70 }, { -34, 82 } } }
-- horns of rock: x, z, how wide the foot is, how high
local HORNS = {
	{ -212, -62, 62, 92 }, { -186, -150, 50, 58 }, { 206, -118, 60, 104 }, { 190, 6, 46, 50 }, { -104, -222, 56, 72 }, { 104, -228, 54, 88 },
	{ -84, 22, 44, 26 }, { 84, 22, 44, 30 }, { -92, 96, 46, 40 }, { 96, 74, 50, 56 }, { 0, 150, 70, 34 }, { -150, 44, 40, 34 },
}

local function at(x: number, z: number): (number, string, string)
	local d = min(box(x, z, -46, 46, 8, 104, 22), Realm.outside(x, z))
	local rough = hills(x, z, 60, 2)
	if d <= 0 then
		local way = min(off(x, z, PATHS[1]), off(x, z, PATHS[2]), off(x, z, PATHS[3])) + hills(x, z, 13, 4) * 6
		local top = if way < 8 then "Slate" elseif hills(x, z, 26, 9) > 0.3 then "Ground" else "Grass"
		local h = Land.walk(top, hills(x, z, 22, 5))
		for _, r in Realm.RINGS do
			if disc(x, z, r[1], r[2], 0) < 51 then
				h = -1.6
			end
		end
		return h, top, "Basalt"
	end
	-- the edge: a lip of broken rock, then a cliff that falls into the clouds in long steps
	local crag = ridge(x, z, 46, 3)
	local lip = ramp(1, 7, d) * (2 + 7 * crag * max(0, rough + 0.4))
	local fall = ramp(9, 30, d + 9 * rough) * (30 + 12 * crag) + ramp(30, 84, d + 14 * rough) * 64
	local h = lip - ledge(fall, 15, 0.35)
	-- the horns rise out of it, sharp on the side of the storm
	for _, p in HORNS do
		local far = disc(x, z, p[1], p[2], 0) + rough * 14 + (0.55 - crag) * 26
		if far < p[3] * 1.2 then
			local up = (1 - ramp(-6, p[3], far)) * p[4] * (0.7 + 0.4 * crag)
			h = max(h, min(d * 2.6, ledge(up, 19, 0.4)) + lip)
		end
	end
	-- two mesas nearby, over the clouds
	for _, m in { { -330, 90, 70, -6 }, { 316, -300, 86, 10 }, { -300, -330, 62, -20 } } do
		local far = disc(x, z, m[1], m[2], m[3]) + rough * 14
		h = max(h, m[4] - ledge(ramp(-4, 40, far) * 90, 18, 0.3) + crag * 6)
	end
	return max(h, -96), if h < -40 then "Ground" else "Grass", "Basalt"
end

local plot: Land.Plot = { x0 = -404, x1 = 404, z0 = -420, z1 = 260, water = nil, at = at }
return plot
