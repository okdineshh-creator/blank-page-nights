--!nocheck
-- Marks a ViewportFrame with the picture that stands in for the 3D model (tools/ui/pictures).
local Rigs = {}
function Rigs.show(_, id, frame, options)
	local tier = options and options.tier or 0
	frame:SetAttribute("Preview", if tier > 0 then `{id}_{tier}` else id)
	local rig = {}
	return setmetatable(rig, { __index = function()
		return function() end
	end })
end
return Rigs
