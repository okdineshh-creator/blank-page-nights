--!strict
-- What auto-farm dares to do: which rounds it takes on, and which level pays it best.
local Config = require(script.Parent.Parent.Config)
local Levels = require(script.Parent.Levels)
local Rounds = require(script.Parent.Rounds)

local A = Config.Auto
local Farm = {}

-- Would it win this round? care = 1 at first, more after every fall.
function Farm.sure(info: Rounds.RoundInfo, power: number, care: number): boolean
	return power >= info.recommended * A.need[info.kind] * care
end

-- Pay per second on a level, from the first round to the one it will not take on.
local function rate(n: number, power: number, care: number): number
	local pay, time = 0, A.home
	for i = 1, Rounds.count(n) do
		local info = Rounds.get(n, i)
		if not Farm.sure(info, power, care) then
			break
		end
		pay += info.recommended * Rounds.worth(info)
		time += Rounds.seconds(info) * info.recommended / power + A.look + A.walk
	end
	return pay / time
end

-- The open level that pays best. The highest one it can begin is often not it: there it has to turn back too soon.
function Farm.level(profile: any, power: number, care: number): number
	local high = Levels.fair(profile, power / (A.need.wave * care))
	local best, most = high, rate(high, power, care)
	for n = high - 1, math.max(1, high - 4), -1 do
		local pays = rate(n, power, care)
		if pays > most then
			best, most = n, pays
		end
	end
	return best
end

return Farm
