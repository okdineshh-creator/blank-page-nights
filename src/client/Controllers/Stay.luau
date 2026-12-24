--!strict
-- Roblox disconnects everybody who touches nothing for 20 minutes. Shortly before that, a player whose auto-farm is on
-- asks to be sent into a fresh server, where it goes on (Systems/Stay).
local Players = game:GetService("Players")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Config)
local Actions = require(script.Parent.Actions)
local Run = require(script.Parent.RunView)

local Stay = {}

function Stay.start()
	Players.LocalPlayer.Idled:Connect(function(seconds)
		if Run.auto and seconds >= Config.Auto.rejoin then
			Actions.ask("Stay")
		end
	end)
end

return Stay
