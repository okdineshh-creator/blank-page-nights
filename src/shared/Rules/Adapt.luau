--!strict
-- How strong the enemies of a round are: 1 = as strong as the round says. They never follow the player, so whoever is too
-- weak has to grow and whoever has grown feels it. Only every fall makes the same round a little easier, so that nobody gives
-- up at it. Pay and the recommended power never change with it.
local Config = require(script.Parent.Parent.Config)

local A = Config.Adapt
local Adapt = {}

-- falls = how often in a row this very round was lost
function Adapt.times(falls: number): number
	return math.max(A.floor, 1 - A.fall * falls)
end

return Adapt
