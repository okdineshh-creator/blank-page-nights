--!strict
-- Silver Heart: pale and bright, with one ring around it, for the station of 20 Robux.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Gem = require(script.Parent.Parent.Gem)

return function(s: Kit.Builder)
	Gem(s, { light = "F2F6FF", main = "B4BED2", deep = "7884A0", metal = "8E97AC", metalTop = "D8DEEC", glow = "E4EEFF", size = 0.94, rings = 1 })
end
