--!strict
-- Luck: where it comes from, and the charms that add to it. The devil's chance never asks this file for anything but
-- the Devil Ink that was bought, see Rules/Mix.
local Grind = require(script.Parent.Parent.Content.Grind)
local Loot = require(script.Parent.Loot)

local Luck = {}

type Boosts = { [string]: number }

-- The number everything counts with: 1 is normal, 2 is double.
function Luck.of(_profile: any, boosts: Boosts): number
	return 1 + math.max(0, boosts.luck or 0)
end

-- Where it comes from, for the screens: { { words = "Luck level 4", amount = 0.2 }, ... }
function Luck.from(profile: any, boosts: Boosts): { { words: string, amount: number } }
	local out = {}
	local rest = boosts.luck or 0
	local function part(words: string, amount: number)
		rest -= amount
		if amount > 0.0005 then
			table.insert(out, { words = words, amount = amount })
		end
	end
	part(`Luck level {Loot.level(profile, "power.luck")}`, Loot.effect("power.luck", Loot.level(profile, "power.luck")))
	part(`{profile.kills} enemies beaten`, Loot.killLuck(profile.kills))
	part("Clan, allies and gifts", rest)
	return out
end

-- What a rebirth brings to the Ultra Luck bar, in percent. n = 1 is the first one: it brings a whole Ultra Luck.
function Luck.reborn(n: number): number
	return if n == 1 then Grind.Luck.rebirth.first else Grind.Luck.rebirth.later
end

-- How many of a charm this player can use now: "lucky", "ultra", or "devil", the forges that Devil Ink still covers.
-- Bought ones do not count where the law forbids them. A save has no "devil" of its own, because it is only ever bought.
-- A phone is never told what was bought: its view already holds the sum.
function Luck.charms(profile: any, charm: string, paid: boolean): number
	local n = profile[charm] or 0
	if paid and profile.bought then
		for id, holds in Grind.Bought do
			if holds.charm == charm then
				n += (profile.bought[id] or 0) * holds.n - (profile.used[id] or 0)
			end
		end
	end
	return n
end

-- Takes charms away, won ones first. Returns false and changes nothing when there are not enough.
function Luck.spend(profile: any, charm: string, n: number, paid: boolean): boolean
	if Luck.charms(profile, charm, paid) < n then
		return false
	end
	local free = math.min(n, profile[charm] or 0)
	if free > 0 then
		profile[charm] -= free
		n -= free
	end
	for id, holds in Grind.Bought do
		if n > 0 and holds.charm == charm then
			local take = math.min(n, (profile.bought[id] or 0) * holds.n - (profile.used[id] or 0))
			profile.used[id] = (profile.used[id] or 0) + take
			n -= take
		end
	end
	return true
end

return Luck
