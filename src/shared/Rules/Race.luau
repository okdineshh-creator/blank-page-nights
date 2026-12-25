--!strict
-- The speed run. Somebody far stronger than the next round asks for never waits: the last enemy falls, book and beast burst
-- the wall with one blow, the player dashes into the next circle, and so on from level to level, until a round is a fight again.
local Config = require(script.Parent.Parent.Config)

local R = Config.Race
local Race = {}

-- power = the player's, asked = the recommended power of the round
function Race.easy(power: number, asked: number): boolean
	return power >= asked * R.ahead
end

return Race
