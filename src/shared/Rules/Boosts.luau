--!strict
-- Adds up every boost a player has. One place, so the number on screen is the number used.
-- damage, ink, xp and the like are shares that add up (0.1 = 10% more). timesInk, timesXp and timesPower come from
-- the shop and multiply everything (2 = double).
local Config = require(script.Parent.Parent.Config)
local Content = require(script.Parent.Parent.Content)

local Boosts = {}

export type Boosts = { [string]: number }

-- Has this shop pass?
function Boosts.owns(profile: any, id: string): boolean
	return profile.owned ~= nil and profile.owned[id] == true
end

-- A rebirth perk, from rebirths or from the pass of the same name.
function Boosts.perk(profile: any, id: string): boolean
	if Boosts.owns(profile, id) then
		return true
	end
	for _, perk in Config.Rebirth.perks do
		if perk.id == id then
			return profile.rebirths >= perk.at
		end
	end
	return false
end

function Boosts.allySlots(profile: any): number
	return Config.Ally.slots + (if Boosts.perk(profile, "fourthAlly") then 1 else 0) + (if Boosts.owns(profile, "extraAlly") then 1 else 0)
end

-- What the shop multiplies: passes, the player's own clock, and a party somebody started in this server.
local function bought(profile: any, party: boolean, b: Boosts)
	b.timesInk, b.timesXp, b.timesPower = 1, 1, 1
	local function use(id: string)
		for stat, by in Content.shopItem[id].times or {} do
			local name = "times" .. string.upper(string.sub(stat, 1, 1)) .. string.sub(stat, 2)
			b[name] *= by
		end
	end
	for id in profile.owned or {} do
		if Content.shopItem[id] then
			use(id)
		end
	end
	if profile.timers and (profile.timers.power or 0) > 0 then
		use("power30")
	end
	if party then
		use("party")
	end
end

-- friends = how many friends are in the same server right now, party = an XP Party is on
function Boosts.of(profile: any, friends: number?, party: boolean?): Boosts
	local b: Boosts = { damage = 0, ink = 0, xp = 0, health = 0, speed = 0, luck = 0, torn = 0, ultimate = 0 }
	bought(profile, party == true, b)
	local clan = Content.clan[profile.clan]
	if clan then
		for _, perk in clan.perks do
			b[perk.stat] = (b[perk.stat] or 0) + perk.amount
		end
	end
	local help = if Boosts.perk(profile, "oldFriends") then 2 else 1
	for i, id in profile.squad do
		local knight = Content.knight[id]
		local owned = profile.allies[id]
		if knight and owned and i <= Boosts.allySlots(profile) then
			local perk = knight.ally
			b[perk.stat] = (b[perk.stat] or 0) + perk.amount * (1 + owned.star * Config.Ally.starShare) * help
		end
	end
	local seen = 0
	for _ in profile.seen do
		seen += 1
	end
	b.ink += seen * Config.Collection.ink
	b.ink += math.min(friends or 0, Config.Friends.max) * Config.Friends.ink
	if Boosts.perk(profile, "pageHunter") then
		b.torn += 1
	end
	if Boosts.perk(profile, "quickStudy") then
		b.xp += Config.Rebirth.quickStudy
	end
	b.speed = math.min(b.speed, 0.4) -- waits never drop by more than 40%
	b.ultimate = math.min(b.ultimate, 0.3) + (if Boosts.perk(profile, "calling") then Config.Rebirth.calling else 0)
	return b
end

return Boosts
