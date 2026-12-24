--!strict
-- The way through a level. The side circles and the far one only touch the middle one, so every way between two of them
-- leads through the gaps where their walls stood. All places are local, the same in every area.
local Config = require(script.Parent.Parent.Config)
local Shapes = require(script.Parent.Shapes)

local W = Config.Walls
local LINE = 14 -- studs in front of a gap to line up, and behind it to be through
local SLACK = 8 -- this far off its middle line you still fit through

local Path = {}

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

-- Where to walk next to get from x, z to a goal.
function Path.next(x: number, z: number, toX: number, toZ: number): (number, number)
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

return Path
