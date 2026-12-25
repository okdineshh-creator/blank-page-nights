--!nocheck
-- Stands in for the forge of the Endless Library when screens are drawn: the same calls, and the same places on the screen,
-- which it asks from the real scene, but nothing solid. It writes down every call with its time, so that the real scene
-- can be filmed doing the same (tools/ui/forgefilm.py).
local Players = game:GetService("Players")
local Scene, Set = require(script.Parent.Real.Forge), require(script.Parent.Real.Set)
local Library = { calls = {} }
local lit = false -- the emblems have run into the mould: from here on its show has the screen

-- the whole glass, also what lies under a notch
local function glass(): Vector2
	return Players.LocalPlayer.PlayerGui.Glass.AbsoluteSize
end
-- a place in the forge as a place on the screen
local function see(p: Vector3): Vector2
	local size = glass()
	local x, y = Scene.spot(Scene.open(size.X / size.Y), size.X, size.Y, p)
	return Vector2.new(x, y)
end

function Library.busy()
	return lit
end

function Library.forge(ready)
	local forge, bowls = {}, {}
	local function note(name, a, b)
		table.insert(Library.calls, { os.clock(), name, a, b })
	end
	for _, name in { "shelf", "lift", "near", "heat", "lean", "links", "first", "close" } do
		forge[name] = function(_, a)
			note(name, a)
		end
	end
	function forge:move(spot)
		local size = glass()
		note("move", spot.X / size.X, spot.Y / size.Y)
	end
	function forge:strain(share)
		note("strain", share)
		if share >= 1 then
			task.delay(0.25, function()
				lit = true
			end)
		end
	end
	function forge:spot(n)
		return see(if n == "mould" then Vector3.new(0, 4.7, 0) else Set.bowl(n) + Vector3.new(0, 0.8, 0))
	end
	function forge:shelfSpot(n)
		return see(Set.slot(n) + Vector3.new(0, 1.1, 0))
	end
	function forge:take(i)
		note("take", i)
		bowls[i] = nil
	end
	-- both say how many seconds it takes until the piece hits
	function forge:drop(i)
		note("drop", i)
		if i then
			bowls[i] = true
		end
		return 0.12
	end
	function forge:lay(i, id)
		note("lay", i, id)
		local there = id ~= nil and bowls[i] == id
		bowls[i] = id
		return if there then 0 else 0.24
	end
	task.delay(0.3, ready)
	return forge
end

return Library
