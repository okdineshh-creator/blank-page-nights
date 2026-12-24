--!strict
-- Iron Heart: the first of the four hearts, blue steel, for the station of 10 Robux.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Gem = require(script.Parent.Parent.Gem)

return function(s: Kit.Builder)
	Gem(s, { light = "8FB4D8", main = "4F749C", deep = "2C4566", metal = "3E434F", metalTop = "6E7686", glow = "A8D4FF", size = 0.86, rings = 0 })
end
