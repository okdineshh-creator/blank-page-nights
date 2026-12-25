--!strict
-- Where the circles and barriers of a level are, and the way through them. A level is one straight line: the start, then a
-- circle for every round, each behind its own barrier, and the last barrier leads into the next level. All places are local,
-- and the line runs toward -z.
local Content = require(script.Parent.Parent.Content)

export type Wall = { x: number, z: number, width: number, face: number } -- face = the way in, 0 is toward -z

local LINE = 14 -- studs in front of a gap to line up, and behind it to be through
local WIDE, LAST = 22, 26 -- how wide the barriers between two circles are, and the last one
local BEHIND = 51 -- studs from the middle of the last circle to the last barrier

local Path = {}

-- The barrier in front of a round. One more than there are rounds: the way on to the next level.
function Path.wall(area: any, index: number): Wall
	if index <= 1 then
		return { x = area.barrier.x, z = area.barrier.z, width = area.barrier.width, face = 0 }
	end
	local before, after = area.rings[index - 1], if index <= #area.rounds then area.rings[index] else nil
	if not after then
		return { x = before.x, z = before.z - BEHIND, width = LAST, face = 0 }
	end
	return { x = (before.x + after.x) / 2, z = (before.z + after.z) / 2, width = WIDE, face = 0 }
end

-- Where to walk next to get from x, z to a goal: through the next gap on the way there, lined up with it first.
function Path.next(x: number, z: number, toX: number, toZ: number, area: any?): (number, number)
	local land = area or Content.areas[1]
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
