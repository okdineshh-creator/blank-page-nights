--!strict
-- Basic spells come in rows of three: two quick ones, then a heavy one and a short breath.
-- The phone uses this to time its presses, the server to check them.
local Cast = require(script.Parent.Parent.Config).Cast

local Combo = {}

-- Which one of the row comes next. last = the one before, since = seconds after it.
function Combo.step(last: number, since: number): number
	return if since <= Cast.comboGap then last % #Cast.combo + 1 else 1
end

-- Seconds until the next press. speed = how much shorter waits are, 0 to 0.4.
function Combo.wait(step: number, speed: number): number
	return Cast.comboWait[step] * (1 - speed)
end

return Combo
