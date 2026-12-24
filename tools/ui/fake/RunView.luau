--!nocheck
-- A made-up fight. Scenes fill it in and send events with Run.fire.
local Run = { area = nil, phase = "none", round = nil, me = { hp = 100, max = 100 }, enemies = {}, boss = nil, cool = {}, auto = false }
local listeners = {}
function Run.on(event, fn)
	local entry = { event = event, fn = fn }
	table.insert(listeners, entry)
	return function()
		local i = table.find(listeners, entry)
		if i then
			table.remove(listeners, i)
		end
	end
end
function Run.fire(event, e)
	for _, l in table.clone(listeners) do
		if l.event == event or l.event == "*" then
			task.spawn(l.fn, e or {})
		end
	end
end
return Run
