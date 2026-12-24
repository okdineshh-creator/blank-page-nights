--!strict
-- The four spells of a player and their ranks, bought with ink in the lobby. The first spell and the big one are there
-- from the start, the two skills are learned. There is no highest rank.
local Config = require(script.Parent.Parent.Config)

local S = Config.Skills
local Skills = {}
Skills.slots = { "basic", "skill1", "skill2", "burst" }

function Skills.fresh(): { [string]: number }
	return table.clone(S.start)
end

-- 0 = not learned yet
function Skills.rank(profile: any, slot: string): number
	local ranks = profile.skills
	return if ranks and ranks[slot] then ranks[slot] else S.start[slot] or 0
end

-- What the next rank costs.
function Skills.price(profile: any, slot: string): number
	return math.floor(S.price[slot] * S.growth ^ (Skills.rank(profile, slot) - S.start[slot]) + 0.5)
end

-- How much harder the spell hits at a rank: 1 = as at the start, 1.1 = 10% more.
function Skills.gain(slot: string, rank: number): number
	return 1 + S.gain * math.max(0, rank - S.start[slot])
end

-- The share of all book damage that comes from a spell. Adds up to 1.
function Skills.weight(slot: string): number
	return S.weight[slot]
end

return Skills
