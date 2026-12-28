--!strict
-- A UI hint set by the server. Changing it on a device cannot unlock any action.
-- Purchases and test tools separately verify the sender in Server.Systems.Access.
local Developer = {}

function Developer.is(player: Player): boolean
	return player:GetAttribute("TestTools") == true
end

return Developer
