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
	local profile = person.profile
	local ink, xp, seconds = Economy.offline(profile, now - profile.lastSeen)
	if ink > 0 or xp > 0 then
		person.offline = { seconds = seconds, ink = ink, xp = xp }
	end
end

-- Returns levels gained.
function Offline.claim(person: Person): number
	local waiting = person.offline
	if not waiting then
		return 0
	end
	person.offline = nil
	Pay.ink(person.profile, waiting.ink)
	return Economy.addXp(person.profile, waiting.xp)
end

return Offline
