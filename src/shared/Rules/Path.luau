--!strict
-- Where the circles and barriers of a level are, and the way through them. A level is one straight line: the start, then a
-- circle for every round, each behind its own barrier, and the last barrier leads into the next level. All places are local.
-- Lands that still have the old shape (four circles around a middle one) work too: they have fewer circles than rounds.
local Config = require(script.Parent.Parent.Config)
local Content = require(script.Parent.Parent.Content)
local Shapes = require(script.Parent.Shapes)

export type Wall = { x: number, z: number, width: number, face: number } -- face = the way in, 0 is toward -z

local W = Config.Walls
local LINE = 14 -- studs in front of a gap to line up, and behind it to be through
local SLACK = 8 -- this far off its middle line you still fit through a gap of the old shape
local WIDE, LAST = 22, 26 -- how wide the barriers between two circles are, and the last one
local BEHIND = 51 -- studs from the middle of the last circle to the last barrier

local Path = {}

local function straight(area: any): boolean
	return #area.rings >= #area.rounds
end

-- The circle a round is fought in.
function Path.circle(area: any, index: number): number
	return if straight(area) then index else Config.Path[index]
end

-- The barrier in front of a round. One more than there are rounds: the way on to the next level.
function Path.wall(area: any, index: number): Wall
	if index <= 1 then
		return W[1]
	elseif straight(area) then
		local before, after = area.rings[index - 1], if index <= #area.rounds then area.rings[index] else nil
		if not after then
			return { x = before.x, z = before.z - BEHIND, width = LAST, face = 0 }
		end
		return { x = (before.x + after.x) / 2, z = (before.z + after.z) / 2, width = WIDE, face = 0 }
	elseif index > #area.rounds then
		return W[5]
	end
	local from, to = Config.Path[index - 1], Config.Path[index]
	if to == 1 then -- out of a side circle, back into the middle
		local wall = W[from]
		return { x = wall.x, z = wall.z, width = wall.width, face = (wall.face + 180) % 360 }
	end
	return W[to]
end

-- ───────────────────────── the way in the old shape ─────────────────────────

-- Which circle a place belongs to: 1 middle, 2 left, 3 right, 4 far. In front of the first wall counts as the middle.
function Path.part(x: number, z: number): number
	return if z < W[4].z then 4 elseif x < W[2].x then 2 elseif x > W[3].x then 3 else 1
end

-- way = 1 into the circle behind the wall, -1 out of it
local function through(circle: number, x: number, z: number, way: number): (number, number)
	local wall = W[circle]
	local dx, dz = Shapes.dir(wall.face)
	dx, dz = dx * way, dz * way
	local off = math.abs((x - wall.x) * dz - (z - wall.z) * dx)
	local far = if off <= math.min(SLACK, wall.width) then LINE else -LINE
	return wall.x + dx * far, wall.z + dz * far
end

local function around(x: number, z: number, toX: number, toZ: number): (number, number)
	local from, to = Path.part(x, z), Path.part(toX, toZ)
	if z > W[1].z and toZ < W[1].z and math.abs(x) > W[1].width / 2 - 6 then
		return 0, W[1].z + LINE
	elseif from ~= to and from ~= 1 then
		return through(from, x, z, -1)
	elseif from ~= to then
		return through(to, x, z, 1)
	end
	return toX, toZ
end

-- ───────────────────────── the way ─────────────────────────

-- Where to walk next to get from x, z to a goal: through the next gap on the way there, lined up with it first.
function Path.next(x: number, z: number, toX: number, toZ: number, area: any?): (number, number)
	local land = area or Content.areas[1]
	if not straight(land) then
		return around(x, z, toX, toZ)
	end
	local way = if toZ < z then -1 else 1
	local gap: Wall?, near = nil, math.huge
	for i = 1, #land.rounds + 1 do
		local wall = Path.wall(land, i)
		local far = (wall.z - z) * way
		if far > 0 and (toZ - wall.z) * way > 0 and far < near then
			gap, near = wall, far
		end
	end
	if not gap then
		return toX, toZ
	end
	local fits = math.abs(x - gap.x) <= gap.width / 2 - 4
	return if fits and gap.width > 40 then x else gap.x, gap.z + way * (if fits then LINE else -LINE)
end

return Path
