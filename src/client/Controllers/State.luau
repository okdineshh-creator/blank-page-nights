--!strict
-- What this phone knows about its player. The server sends the parts that changed; everybody else reads
-- State.view and listens with State.on("ink", fn) or State.on("*", fn).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Net = require(ReplicatedStorage:WaitForChild("Shared").Net)

type Listener = (view: any, old: any) -> ()

local State = {}
State.view = nil :: any -- Types.View once loaded
State.boards = { power = {}, donated = {}, time = {}, mine = {} } :: { [string]: any } -- mine[kind] = { rank?, value, beyond }

local listeners: { [string]: { Listener } } = {}

local function tell(key: string, old: any)
	for _, fn in table.clone(listeners[key] or {}) do
		task.spawn(fn, State.view, old)
	end
end

-- key: a name from the view, "boards", or "*" for any change. Returns a function that stops listening.
function State.on(key: string, fn: Listener): () -> ()
	listeners[key] = listeners[key] or {}
	table.insert(listeners[key], fn)
	return function()
		local i = table.find(listeners[key], fn)
		if i then
			table.remove(listeners[key], i)
		end
	end
end

-- Runs fn(view) now, or as soon as the first view has arrived.
function State.ready(fn: (any) -> ())
	if State.view then
		task.spawn(fn, State.view)
		return
	end
	local stop: () -> ()
	stop = State.on("*", function(view)
		stop()
		fn(view)
	end)
end

function State.take(patch: { [string]: any }, gone: { string }?)
	local view = State.view or {}
	local old: { [string]: any } = {}
	for key, value in patch do
		old[key] = view[key]
		view[key] = value
	end
	for _, key in gone or {} do
		old[key] = view[key]
		view[key] = nil
	end
	State.view = view
	for key in patch do
		tell(key, old[key])
	end
	for _, key in gone or {} do
		tell(key, old[key])
	end
	tell("*", old)
end

-- Shows a change at once, before the server has answered. The server's answer always wins.
function State.guess(key: string, value: any)
	if State.view then
		State.take({ [key] = value })
	end
end

function State.start()
	local folder = ReplicatedStorage:WaitForChild(Net.Folder)
	local state = folder:WaitForChild("State") :: RemoteEvent
	local boards = folder:WaitForChild("Boards") :: RemoteEvent
	local ready = folder:WaitForChild("Ready") :: RemoteEvent
	state.OnClientEvent:Connect(State.take)
	boards.OnClientEvent:Connect(function(new)
		for name, rows in new do
			State.boards[name] = rows
		end
		tell("boards", nil)
	end)
	ready:FireServer()
end

return State
