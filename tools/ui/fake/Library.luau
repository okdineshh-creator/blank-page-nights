--!nocheck
-- Stands in for the forge of the Endless Library when screens are drawn: the same calls, and the same places on the screen,
-- which it asks from the real scene, but nothing solid.
local Workspace = game:GetService("Workspace")
local Scene, Set = require(script.Parent.Real.Forge), require(script.Parent.Real.Set)
local Library = {}

-- a place in the forge as a place on the screen
local function see(p: Vector3): Vector2
	local size = Workspace.CurrentCamera.ViewportSize
	local x, y = Scene.spot(Scene.open(size.X / size.Y), size.X, size.Y, p)
	return Vector2.new(x, y)
end

function Library.busy()
	return false
end

function Library.forge(ready)
	local forge = { bowls = {} }
	for _, name in { "shelf", "lift", "move", "near", "heat", "lean", "strain", "links", "close" } do
		forge[name] = function() end
	end
	function forge:spot(n)
		return see(if n == "mould" then Vector3.new(0, 4.7, 0) else Set.bowl(n) + Vector3.new(0, 0.8, 0))
	end
	function forge:shelfSpot(n)
		return see(Set.slot(n) + Vector3.new(0, 1.1, 0))
	end
	function forge:take(i)
		forge.bowls[i] = nil
	end
	-- both say how many seconds it takes until the piece hits
	function forge:drop(i)
		if i then
			forge.bowls[i] = true
		end
		return 0.12
	end
	function forge:lay(i, id)
		local there = forge.bowls[i] == id
		forge.bowls[i] = id
		return if there then 0 else 0.24
	end
	task.delay(0.3, ready)
	return forge
end

return Library
