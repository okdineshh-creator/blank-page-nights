--!strict
-- Golden Heart: the best station of every level. Twice ringed, crowned, and taller than everything beside it.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Gem = require(script.Parent.Parent.Gem)

return function(s: Kit.Builder)
	Gem(s, { light = "FFE79A", main = "F0B02E", deep = "A86A12", metal = "B07A20", metalTop = "FFD56A", glow = "FFE9A8", size = 1.28, rings = 2, crown = true })
end
