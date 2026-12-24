--!strict
-- Adds up every boost a player has. One place, so the number on screen is the number used.
local Config = require(script.Parent.Parent.Config)
local Content = require(script.Parent.Parent.Content)

local Boosts = {}

export type Boosts = { [string]: number }

function Boosts.perk(profile: any, id: string): boolean
	for i, perk in Config.Rebirth.perks do
		if perk.id == id then
			return profile.rebirths >= i
		end
	end
	return false
end

function Boosts.allySlots(profile: any): number
	return Config.Ally.slots + (if Boosts.perk(profile, "fourthAlly") then 1 else 0)
end

-- friends = how many friends are in the same server right now
function Boosts.of(profile: any, friends: number?): Boosts
	local b: Boosts = { damage = 0, ink = 0, xp = 0, health = 0, speed = 0, luck = 0, torn = 0, ultimate = 0 }
	local clan = Content.clan[profile.clan]
	if clan then
		for _, perk in clan.perks do
			b[perk.stat] = (b[perk.stat] or 0) + perk.amount
		end
	end
	for i, id in profile.squad do
		local knight = Content.knight[id]
		local owned = profile.allies[id]
		if knight and owned and i <= Boosts.allySlots(profile) then
			local perk = knight.ally
			b[perk.stat] = (b[perk.stat] or 0) + perk.amount * (1 + owned.star * Config.Ally.starShare)
		end
	end
	local seen = 0
	for _ in profile.seen do
		seen += 1
	end
	b.ink += seen * Config.Collection.ink
	b.ink += math.min(friends or 0, Config.Friends.max) * Config.Friends.ink
	b.speed = math.min(b.speed, 0.4) -- waits never drop by more than 40%
	b.ultimate = math.min(b.ultimate, 0.3)
	return b
end

return Boosts
