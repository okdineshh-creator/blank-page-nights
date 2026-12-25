--!strict
-- Which beast follows a player home when a boss falls: the exact chances and the roll. Nothing about the player comes in
-- here, so no luck, no charm and nothing from the shop can move a chance. The screens show the list the server rolls.
local Content = require(script.Parent.Parent.Content.Tiers)

export type Follower = { id: string, tier: string, units: number }

local Tiers = {}
Tiers.Total = 100000 -- units that make 100%, as in Rules/Odds
Tiers.rest = Content.rest -- seconds from one to the next at the least

-- Is there anybody who could follow? Only while every tier has at least one finished beast.
function Tiers.open(): boolean
	return #Content.beasts > 0
end

-- How likely it is, in percent, that one follows when a boss falls. who: "mid" in the middle of a level, "captain" at its end
function Tiers.chance(who: string): number
	return if Tiers.open() then Content.chance[who] or 0 else 0
end

-- Seconds until the next one can follow this player, 0 = with the next boss. now = the server's clock
function Tiers.wait(profile: any, now: number): number
	local gone = now - (profile.followAt or 0)
	return if gone < 0 then 0 else math.max(0, Content.rest - gone)
end

-- And if one does, who it is: always 100% together, the common ones first.
function Tiers.shares(): { Follower }
	local many: { [string]: number } = {}
	for _, beast in Content.beasts do
		many[beast.tier] = (many[beast.tier] or 0) + 1
	end
	local out: { Follower }, nth = {}, {} :: { [string]: number }
	for _, beast in Content.beasts do
		local all, n = Content.byId[beast.tier].share / 100 * Tiers.Total, many[beast.tier]
		local i = (nth[beast.tier] or 0) + 1
		nth[beast.tier] = i
		table.insert(out, { id = beast.id, tier = beast.tier, units = math.floor(all * i / n + 0.5) - math.floor(all * (i - 1) / n + 0.5) })
	end
	return out
end

-- Who follows after this boss, nil = nobody. sure: somebody does, but who it is stays open. rng gives 0 up to (not including) 1
function Tiers.roll(who: string, rng: () -> number, sure: boolean?): string?
	if not Tiers.open() or not (sure or rng() * 100 < Tiers.chance(who)) then
		return nil
	end
	local at, list = rng() * Tiers.Total, Tiers.shares()
	for _, one in list do
		at -= one.units
		if at < 0 then
			return one.id
		end
	end
	return list[1].id
end

return Tiers
