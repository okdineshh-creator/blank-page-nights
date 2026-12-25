-- Stands in for Controllers/Stroll: the Aura Walk, without a player who walks.
local Signal = require(game:GetService("ReplicatedStorage").Shared.Util.Signal)
local Stroll = { on = false, free = true }
local switched = Signal.new()

function Stroll.can()
	return Stroll.free
end
function Stroll.toggle()
	Stroll.on = not Stroll.on
	switched:fire(Stroll.on)
end
function Stroll.changed(fn)
	return switched:connect(fn)
end

return Stroll
