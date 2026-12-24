--!strict
-- How strong the enemies of a round are for this player: 1 = as strong as the round says. They follow the player's own
-- strength a little, and every fall makes the same round easier. Pay and the recommended power never change with it.
local Config = require(script.Parent.Parent.Config)

local A = Config.Adapt
local Adapt = {}

-- power = all of it, book = the part without beasts, falls = how often in a row this very round was lost
function Adapt.times(recommended: number, power: number, book: number, falls: number): number
	local own, all = math.min(power, book * (1 + A.beast)) / recommended, power / recommended
	local times = 1
	if own > 1 then
		times = math.min(A.most, own ^ A.up)
	elseif all < 1 then
		times = math.max(A.least, all ^ A.down)
	end
	return times * math.max(A.floor, 1 - A.fall * falls)
end

return Adapt
