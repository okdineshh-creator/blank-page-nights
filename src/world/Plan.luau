--!strict
-- Decides when each object of an area gets its colour back: a number from 0 to 100, compared with the area's colour percent.
-- Near the first fight circle comes first, far away later, big landmarks marked colourLast at the very end.
local Kit = require(script.Parent.Kit)

type Item = { i: number, far: number, n: number }

local Plan = {}

local START = Vector3.new(0, 0, -60)

function Plan.order(w: Kit.Kit): { number }
	local count: { [number]: number } = {}
	for _, s in w.shapes do
		count[s.thing] = (count[s.thing] or 0) + 1
	end
	local list: { Item } = {}
	local total = 0
	for i, thing in w.things do
		if not (thing.hub or thing.last or thing.first) then
			local flat = Vector3.new(thing.at.X, 0, thing.at.Z)
			table.insert(list, { i = i, far = (flat - START).Magnitude + math.max(0, thing.at.Y) * 0.5, n = (count[i] or 0) + 4 })
			total += (count[i] or 0) + 4
		end
	end
	table.sort(list, function(a: Item, b: Item): boolean
		return if a.far == b.far then a.i < b.i else a.far < b.far
	end)
	local at: { number } = {}
	for i, thing in w.things do
		at[i] = if thing.hub then 0 elseif thing.last then 100 else 1
	end
	local seen = 0
	for _, item in list do
		seen += item.n
		at[item.i] = math.clamp(math.ceil(seen / total * 96), 1, 96)
	end
	return at
end

return Plan
