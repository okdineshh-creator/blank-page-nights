--!strict
-- Collects things to undo. local c = Clean.new(); c:add(connection / instance / function); c:clean()
local Clean = {}
Clean.__index = Clean

export type Clean = typeof(setmetatable({} :: { list: { any } }, Clean))

function Clean.new(): Clean
	return setmetatable({ list = {} :: { any } }, Clean)
end

function Clean.add<T>(self: Clean, item: T): T
	table.insert(self.list, item)
	return item
end

function Clean.clean(self: Clean)
	for i = #self.list, 1, -1 do
		local item = self.list[i]
		self.list[i] = nil
		local kind = typeof(item)
		if kind == "function" then
			item()
		elseif kind == "RBXScriptConnection" then
			item:Disconnect()
		elseif kind == "Instance" then
			item:Destroy()
		elseif kind == "table" and type((item :: any).Destroy) == "function" then
			(item :: any):Destroy()
		end
	end
end

return Clean
