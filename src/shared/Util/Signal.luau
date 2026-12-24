--!strict
-- A tiny event. local s = Signal.new(); local off = s:connect(fn); s:fire(...); off()
local Signal = {}
Signal.__index = Signal

export type Signal = typeof(setmetatable({} :: { list: { (...any) -> () } }, Signal))

function Signal.new(): Signal
	return setmetatable({ list = {} :: { (...any) -> () } }, Signal)
end

function Signal.connect(self: Signal, fn: (...any) -> ()): () -> ()
	table.insert(self.list, fn)
	return function()
		local i = table.find(self.list, fn)
		if i then
			table.remove(self.list, i)
		end
	end
end

function Signal.fire(self: Signal, ...: any)
	for _, fn in table.clone(self.list) do
		task.spawn(fn, ...)
	end
end

return Signal
