--!strict
-- Roblox disconnects everybody who touches nothing for 20 minutes. Shortly before that, a player whose auto-farm is on or
-- whose beast trains asks to be sent into a fresh server, where it goes on (Systems/Stay).
local Players = game:GetService("Players")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Config)
local Actions = require(script.Parent.Actions)
local Run = require(script.Parent.RunView)
local State = require(script.Parent.State)

local Stay = {}

function Stay.start()
	Players.LocalPlayer.Idled:Connect(function(seconds)
		local view: any = State.view
		if (Run.auto or (view and view.training)) and seconds >= Config.Auto.rejoin then
			Actions.ask("Stay")
		end
	end)
end

return Stay
