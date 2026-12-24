--!strict
-- The only server file that touches remotes. Creates them from Net, checks every message with Guard and
-- hands good ones to whoever called Link.on(name, fn(player, ...)).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Net = require(ReplicatedStorage:WaitForChild("Shared").Net)
local Guard = require(script.Parent.Guard)

local Link = {}
local handlers: { [string]: (Player, ...any) -> () } = {}
local guards: { [string]: Guard.Guard } = {}
local requests: { [string]: RemoteEvent } = {}
local events: { [string]: RemoteEvent } = {}
local fast: { [string]: UnreliableRemoteEvent } = {}

Link.refused = 0 -- messages ignored so far, for the self-test

function Link.start()
	local folder = Instance.new("Folder")
	folder.Name = Net.Folder
	for name, spec in Net.Requests :: { [string]: any } do
		if name == "Cheat" and not RunService:IsStudio() then
			continue
		end
		local guard = Guard.new(spec)
		guards[name] = guard
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.OnServerEvent:Connect(function(player: Player, ...: any)
			local args = guard:check(player, os.clock(), ...)
			local handler = handlers[name]
			if not args then
				Link.refused += 1
			elseif handler then
				handler(player, table.unpack(args, 1, #spec.args))
			end
		end)
		remote.Parent = folder
		requests[name] = remote
	end
	for _, name in Net.Events do
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = folder
		events[name] = remote
	end
	for _, name in Net.Unreliable do
		local remote = Instance.new("UnreliableRemoteEvent")
		remote.Name = name
		remote.Parent = folder
		fast[name] = remote
	end
	folder.Parent = ReplicatedStorage
	Players.PlayerRemoving:Connect(function(player)
		for _, guard in guards do
			guard:forget(player)
		end
	end)
end

function Link.on(name: string, fn: (Player, ...any) -> ())
	assert((Net.Requests :: any)[name], `no such request: {name}`)
	assert(not handlers[name], `{name} has two handlers`)
	handlers[name] = fn
end

function Link.send(player: Player, name: string, ...: any)
	if player.Parent == Players then
		events[name]:FireClient(player, ...)
	end
end

function Link.all(name: string, ...: any)
	events[name]:FireAllClients(...)
end

function Link.quick(player: Player, name: string, ...: any)
	if player.Parent == Players then
		fast[name]:FireClient(player, ...)
	end
end

-- tone: good bad plain
function Link.toast(player: Player, text: string, tone: string?)
	Link.send(player, "Toast", text, tone or "plain")
end

return Link
