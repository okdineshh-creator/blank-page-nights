--!strict
-- Farming past Roblox's limit of 20 idle minutes. The player is sent into a fresh server of the same game with a note
-- whether auto-farm was on, and the new server turns it on again. Training goes on by itself: the save knows the station.
-- If that fails nothing is lost: Roblox disconnects them
-- as usual and offline pay takes over. Switched off by the flag autoRejoin (docs/DECISIONS.md).
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local Flags = require(script.Parent.Flags)
local People = require(script.Parent.People)

local Stay = {}

function Stay.go(person: People.Person)
	local trains = (person.profile :: any).yard.target ~= ""
	if not (person.auto or trains) or RunService:IsStudio() or not Flags.on("autoRejoin") then
		return
	end
	local options = Instance.new("TeleportOptions")
	options:SetTeleportData({ auto = person.auto })
	local ok, why = pcall(function()
		TeleportService:TeleportAsync(game.PlaceId, { person.player }, options)
	end)
	if not ok then
		warn(`[Blank Page Nights] an idle player could not be moved: {why}`)
	end
end

-- Whether this player was sent here with auto-farm on.
function Stay.came(player: Player): boolean
	local note: any = player:GetJoinData().TeleportData
	return type(note) == "table" and note.auto == true
end

return Stay
