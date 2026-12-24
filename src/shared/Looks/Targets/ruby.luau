--!strict
-- Ruby Heart: a red cut stone in dark gold, for the station of 30 Robux.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Gem = require(script.Parent.Parent.Gem)

return function(s: Kit.Builder)
	Gem(s, { light = "FF6A72", main = "C81E38", deep = "760C22", metal = "8A6428", metalTop = "D2A24A", glow = "FF8088", mat = "smooth", size = 1.02, rings = 1 })
end
