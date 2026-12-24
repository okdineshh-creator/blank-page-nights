--!strict
-- Seconds left on every bought boost. The server sends the numbers when they change, this counts down in between.
local Link = require(script.Parent.Link)

local Timers = {}

local list: { [string]: { left: number, at: number } } = {}

local function read(view: any)
	table.clear(list)
	for id, seconds in view.timers or {} do
		list[id] = { left = seconds, at = os.clock() }
	end
end
if Link.State then
	Link.State.on("timers", read)
	Link.State.ready(read)
end

function Timers.left(id: string): number
	local entry = list[id]
	return if entry then math.max(0, entry.left - (os.clock() - entry.at)) else 0
end

-- ids of the boosts that are running, the one that ends first at the front
function Timers.running(): { string }
	local out = {}
	for id in list do
		if Timers.left(id) > 0 then
			table.insert(out, id)
		end
	end
	table.sort(out, function(a, b)
		return Timers.left(a) < Timers.left(b)
	end)
	return out
end

return Timers
