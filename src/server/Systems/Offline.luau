--!strict
-- Pay for the time away. Worked out when a player comes back and shown until they collect it.
-- If they leave without collecting, it is added anyway, so nothing is ever lost.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Economy = require(Shared.Rules.Economy)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)

type Person = People.Person

local Offline = {}

function Offline.look(person: Person, now: number)
	local ink, power, seconds = Economy.offline(person.profile, person.boosts, now - person.profile.lastSeen)
	if ink > 0 or power > 0 then
		person.offline = { seconds = seconds, ink = ink, power = power }
	end
end

-- Returns whether there was anything to collect.
function Offline.claim(person: Person): boolean
	local waiting = person.offline
	if not waiting then
		return false
	end
	person.offline = nil
	Pay.ink(person.profile, waiting.ink)
	Economy.learn(person.profile, person.boosts, waiting.power)
	return true
end

return Offline
