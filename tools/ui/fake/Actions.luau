--!nocheck
-- Remembers what the screens asked for. The previews print it.
local Actions = { log = {} }
return setmetatable(Actions, {
	__index = function(_, name)
		return function(...)
			table.insert(Actions.log, { name, ... })
		end
	end,
})
