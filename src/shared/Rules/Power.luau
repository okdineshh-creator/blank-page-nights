--!strict
-- The power level: the one number players chase. Damage and health come straight from it.
-- power = might x book x book level x rebirths x boosts x skills x beast, doubled while a bought Double Power runs.
-- Might is the trained part of the save: it starts at 1,000, every fight adds to it and a rebirth sets it back.
local Config = require(script.Parent.Parent.Config)
local Content = require(script.Parent.Parent.Content)
local Bond = require(script.Parent.Bond)
local Boosts = require(script.Parent.Boosts)
local Parts = require(script.Parent.Parts)
local Skills = require(script.Parent.Skills)

local P = Config.Power
local MOST = 1e300 -- as far as a number can count with room to spare
local Power = {}

function Power.bookLevel(level: number): number
	return 1 + P.bookLevel * (level - 1) + P.bookMilestone * math.floor(level / 5)
end

-- How hard one spell hits compared to its first rank.
function Power.spell(profile: any, slot: string, boosts: Boosts.Boosts): number
	return Skills.gain(slot, Skills.rank(profile, slot)) + (boosts[slot] or 0)
end

-- What the ranks of all four spells make of the book's damage. 1 for a new player.
function Power.skills(profile: any, boosts: Boosts.Boosts): number
	local sum = 0
	for _, slot in Skills.slots do
		sum += Skills.weight(slot) * Power.spell(profile, slot, boosts)
	end
	return sum
end

-- The part of your power one beast adds: what it is, its stars and its training.
local function shareOf(id: string, owned: any): number
	local beast = Content.beast[id]
	local rule, trained = Parts.fn("Loot", "beastShare"), Parts.fn("Yard", "beastTimes")
	local share: number = if rule then rule(id, owned) else P.beast[beast.rarity] * Bond.strength(owned.star)
	return share * (if trained then trained(owned) else 1)
end

function Power.beastShare(profile: any): number
	local owned = profile.beasts[profile.beast]
	return if owned and Content.beast[profile.beast] then shareOf(profile.beast, owned) else 0
end

-- The second beast (rebirth perk) fights at half strength: the best one that is not already out.
function Power.secondBeast(profile: any): (string?, number)
	if not Boosts.perk(profile, "secondBeast") then
		return nil, 0
	end
	local bestId, best = nil, 0
	for id, owned in profile.beasts do
		if id ~= profile.beast and Content.beast[id] then
			local share = shareOf(id, owned) / 2
			if share > best or (share == best and bestId and id < bestId) then
				bestId, best = id, share
			end
		end
	end
	return bestId, best
end

-- Everything that multiplies might in the book's damage, without a bought boost that runs out.
local function bookTimes(profile: any, b: Boosts.Boosts): number
	local book = Content.book[profile.book]
	return (if book then P.rarity[book.rarity] else 0)
		* Power.bookLevel(profile.bookLevel)
		* (1 + profile.rebirths * Config.Rebirth.damagePer)
		* (1 + b.damage)
		* b.might
		* Power.skills(profile, b)
end

-- And in the whole power.
function Power.times(profile: any, boosts: Boosts.Boosts?): number
	local b = boosts or Boosts.of(profile)
	local _, second = Power.secondBeast(profile)
	local skills = 1 + Config.Skills.beast.special * b.special + Config.Skills.beast.ultimate * b.beastUltimate
	return bookTimes(profile, b) * (1 + Power.beastShare(profile) * skills + second)
end

-- What the book alone does. Beasts add their share on top.
function Power.book(profile: any, boosts: Boosts.Boosts?): number
	local b = boosts or Boosts.of(profile)
	return math.min(MOST, profile.might * bookTimes(profile, b) * b.timesPower)
end

function Power.of(profile: any, boosts: Boosts.Boosts?): number
	local b = boosts or Boosts.of(profile)
	return math.floor(math.min(MOST, profile.might * Power.times(profile, b) * b.timesPower) + 0.5)
end

-- Power without a bought boost that runs out. Leaderboards and counted waves use this one.
function Power.steady(profile: any, boosts: Boosts.Boosts?): number
	return math.floor(math.min(MOST, profile.might * Power.times(profile, boosts)) + 0.5)
end

function Power.health(profile: any, boosts: Boosts.Boosts?): number
	local b = boosts or Boosts.of(profile)
	return math.floor(math.min(MOST, Power.of(profile, b) * P.healthPerPower * (1 + b.health) * b.life) + 0.5)
end

-- "Easy", "Fair" or "Hard" for a recommended power. Fair = as strong as the round asks for.
function Power.word(power: number, recommended: number): string
	local share = power / math.max(1, recommended)
	return if share >= 1.5 then "Easy" elseif share >= 0.95 then "Fair" else "Hard"
end

return Power
