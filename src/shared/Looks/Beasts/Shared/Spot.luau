--!strict
-- An aura is drawn in its beast's own size and travels with it. These two hold on to a place in the world, for whatever a
-- beast leaves behind: paw prints, scraps. Keep the place with Spot.keep, and turn it back with Spot.draw in every later frame.
local Kit = require(script.Parent.Parent.Parent.Parent.Kit)

local Spot = {}

-- where a place of the aura is in the world right now
function Spot.keep(d: Kit.Draw, at: Vector3): Vector3
	local layer: any = d.to
	return if layer.origin and layer.scale then layer.origin + (at - layer.origin) * layer.scale else at
end

-- the place of the aura that lies there now
function Spot.draw(d: Kit.Draw, at: Vector3): Vector3
	local layer: any = d.to
	return if layer.origin and layer.scale then layer.origin + (at - layer.origin) / layer.scale else at
end

return Spot
