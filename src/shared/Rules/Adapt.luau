--!strict
-- How strong the enemies of a round are for this player: 1 = as strong as the round says. They never follow somebody who is
-- stronger, so growing is felt. Somebody weaker meets softer ones, and every fall makes the same round easier. Pay and the
-- recommended power never change with it.
local Config = require(script.Parent.Parent.Config)

local A = Config.Adapt
local Adapt = {}

-- falls = how often in a row this very round was lost
function Adapt.times(recommended: number, power: number, falls: number): number
	local share = power / recommended
	local times = if share < 1 then math.max(A.least, share ^ A.down) else 1
	return times * math.max(A.floor, 1 - A.fall * falls)
end

return Adapt
