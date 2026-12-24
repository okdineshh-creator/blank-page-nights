--!strict
-- The power level: the one number players chase. Damage and health come straight from it.
-- power = 100 x level x book x book level x rebirths x boosts x beast, doubled while a bought Double Power runs
local Config = require(script.Parent.Parent.Config)
local Content = require(script.Parent.Parent.Content)
local Boosts = require(script.Parent.Boosts)

local P = Config.Power
local Power = {}

function Power.bookLevel(level: number): number
	return 1 + P.bookLevel * (level - 1) + P.bookMilestone * math.floor(level / 5)
end

function Power.beastShare(profile: any): number
	local beast = Content.beast[profile.beast]
	local owned = profile.beasts[profile.beast]
	if not beast or not owned then
		return 0
	end
	return P.beast[beast.rarity] * (1 + P.beastStar * owned.star)
end

-- The second beast (rebirth perk) fights at half strength: the best one that is not already out.
function Power.secondBeast(profile: any): (string?, number)
	if not Boosts.perk(profile, "secondBeast") then
		return nil, 0
	end
	local bestId, best = nil, 0
	for id, owned in profile.beasts do
		local beast = Content.beast[id]
		if beast and id ~= profile.beast then
			local share = P.beast[beast.rarity] * (1 + P.beastStar * owned.star) / 2
			if share > best or (share == best and bestId and id < bestId) then
				bestId, best = id, share
			end
		end
	end
	return bestId, best
end

-- What the book alone does. Beasts add their share on top.
function Power.book(profile: any, boosts: Boosts.Boosts?): number
	local b = boosts or Boosts.of(profile)
	local book = Content.book[profile.book]
	local rarity = if book then P.rarity[book.rarity] else 0
	return P.base
		* P.perLevel ^ (profile.level - 1)
		* rarity
		* Power.bookLevel(profile.bookLevel)
		* (1 + profile.rebirths * Config.Rebirth.damagePer)
		* (1 + b.damage)
		* b.timesPower
end

function Power.of(profile: any, boosts: Boosts.Boosts?): number
	local _, second = Power.secondBeast(profile)
	return math.floor(Power.book(profile, boosts) * (1 + Power.beastShare(profile) + second) + 0.5)
end

-- Power without a bought boost that runs out. Leaderboards and counted waves use this one.
function Power.steady(profile: any, boosts: Boosts.Boosts?): number
	local b = boosts or Boosts.of(profile)
	return math.floor(Power.of(profile, b) / b.timesPower + 0.5)
end

function Power.health(profile: any, boosts: Boosts.Boosts?): number
	local b = boosts or Boosts.of(profile)
	return math.floor(Power.of(profile, b) * P.healthPerPower * (1 + b.health) + 0.5)
end

-- "Easy", "Fair" or "Hard" for a recommended power.
function Power.word(power: number, recommended: number): string
	local share = power / math.max(1, recommended)
	return if share >= 1 then "Easy" elseif share >= 0.6 then "Fair" else "Hard"
end

return Power
