--!strict
-- This decision stays on the server. Local unpublished files have no CreatorId.
-- Only that case uses the verified user creator of place 94205355160193.
local RunService = game:GetService("RunService")
local LOCAL_OWNER = 980135679
local Access = {}

function Access.owner(player: Player): boolean
	if game.CreatorType ~= Enum.CreatorType.User or player.UserId <= 0 then
		return false
	end
	if game.CreatorId > 0 then
		return player.UserId == game.CreatorId
	end
	return player.UserId == LOCAL_OWNER and RunService:IsStudio() and game.PlaceId == 0
		and game.GameId == 0 and game.CreatorId == 0
end

return Access
