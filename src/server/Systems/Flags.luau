--!strict
-- Off switches. Starts from Config.Flags and reads a live record every minute, so a broken part can be turned
-- off without publishing again. In Studio's command bar, with data store access on:
--   require(game.ServerScriptService.Server.Systems.Flags).set("altar", false)
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)

local Flags = {}
local KEY = "flags"
local live: { [string]: any } = {}

local function record(): any
	return DataStoreService:GetDataStore(Config.StoreName .. "_live")
end

-- Flags.on("altar"), or Flags.on("area:kiteReach") for one area
function Flags.on(name: string): boolean
	local value = live[name]
	if type(value) == "boolean" then
		return value
	end
	local start = (Config.Flags :: any)[name]
	return start == nil or start == true
end

function Flags.set(name: string, on: boolean)
	record():UpdateAsync(KEY, function(old: any)
		local value = old or {}
		value[name] = on
		return value
	end)
	live[name] = on
end

function Flags.start()
	if RunService:IsStudio() then
		return
	end
	task.spawn(function()
		while true do
			local ok, value = pcall(function()
				return record():GetAsync(KEY)
			end)
			if ok then
				live = if type(value) == "table" then value else {}
			end
			Workspace:SetAttribute("Blocks", Flags.on("blocks")) -- for every player's screen: Controllers/World
			task.wait(60)
		end
	end)
end

return Flags
