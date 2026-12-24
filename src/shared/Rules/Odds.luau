--!strict
-- Altar and vessel chances. The numbers here are the numbers on screen and the numbers rolled.
-- Tables are kept in whole thousandths of a percent, so they always add up to exactly 100%.
-- rng is a function that returns 0 up to (not including) 1.
local Config = require(script.Parent.Parent.Config)
local Content = require(script.Parent.Parent.Content)
local Parts = require(script.Parent.Parts)

local Odds = {}
Odds.Total = 100000

export type Entry = { id: string, units: number }

local ORDER = { "common", "uncommon", "rare", "epic", "legendary", "mythic" }
Odds.Order = ORDER

-- Luck lifts rare and above (never more than double); common and uncommon share what is left.
function Odds.altar(luck: number): { Entry }
	luck = math.clamp(luck, 0, 1)
	local out: { Entry } = {}
	local used, low = 0, 0
	for _, row in Config.Altar.odds do
		if row.rarity == "common" or row.rarity == "uncommon" then
			low += row.chance
		else
			local units = math.floor(row.chance * 1000 * (1 + luck) + 0.5)
			used += units
			table.insert(out, { id = row.rarity, units = units })
		end
	end
	local left = Odds.Total - used
	local uncommon = math.floor(left * Config.Altar.odds[2].chance / low)
	table.insert(out, 1, { id = "uncommon", units = uncommon })
	table.insert(out, 1, { id = "common", units = left - uncommon })
	return out
end

function Odds.pick(entries: { Entry }, roll: number): string
	local total = 0
	for _, e in entries do
		total += e.units
	end
	local at = roll * total
	for i = #entries, 1, -1 do
		at -= entries[i].units
		if at < 0 then
			return entries[i].id
		end
	end
	return entries[1].id
end

-- The altar never gives a book that only comes with a beast.
local function booksOf(rarity: string): { string }
	local out = {}
	for _, book in Content.books do
		if book.rarity == rarity and not (book :: any).withBeast then
			table.insert(out, book.id)
		end
	end
	return out
end

-- Rolls one book and moves the pity counters. counters = profile.bookPity.
function Odds.rollBook(counters: { [string]: number }, luck: number, rng: () -> number): string
	local rarity = Odds.pick(Odds.altar(luck), rng())
	for _, tier in { "epic", "legendary", "mythic" } do
		counters[tier] = (counters[tier] or 0) + 1
	end
	local rank = table.find(ORDER, rarity) :: number
	for _, tier in { "mythic", "legendary", "epic" } do
		if counters[tier] >= Config.Altar.sure[tier] and rank < (table.find(ORDER, tier) :: number) then
			rarity = tier
			rank = table.find(ORDER, tier) :: number
			break
		end
	end
	for _, tier in { "epic", "legendary", "mythic" } do
		if rank >= (table.find(ORDER, tier) :: number) then
			counters[tier] = 0
		end
	end
	local pool = booksOf(rarity)
	return pool[math.floor(rng() * #pool) + 1]
end

-- Beasts you have beaten in the wild. Only these can climb out of a vessel. Once there is a forge, beasts are forged
-- and vessels only hold allies.
function Odds.beastPool(profile: any): { string }
	local out = {}
	if Parts.fn("Forge", "odds") then
		return out
	end
	for _, beast in Content.beasts do
		if (profile.wild[beast.id] or 0) > 0 then
			table.insert(out, beast.id)
		end
	end
	return out
end

local function weighted(ids: { string }, weights: { [string]: number }, rarityOf: (string) -> string): { Entry }
	-- share each rarity's weight between the ids that have it
	local count: { [string]: number } = {}
	for _, id in ids do
		count[rarityOf(id)] = (count[rarityOf(id)] or 0) + 1
	end
	local sum = 0
	for rarity in count do
		sum += weights[rarity] or 0
	end
	local out: { Entry } = {}
	local used = 0
	for i, id in ids do
		local r = rarityOf(id)
		local units = if i == #ids then Odds.Total - used else math.floor(Odds.Total * (weights[r] or 0) / sum / count[r])
		used += units
		table.insert(out, { id = id, units = units })
	end
	return out
end

function Odds.beasts(profile: any): { Entry }
	return weighted(Odds.beastPool(profile), Config.Vessel.beastWeights, function(id)
		return Content.beast[id].rarity
	end)
end

function Odds.allies(profile: any): { Entry }
	local ids = {}
	for _, area in Content.openAreas do
		local save = profile.areas[area.id]
		if save and save.open then
			for id, knight in Content.knight do
				if knight.area == area.id then
					table.insert(ids, id)
				end
			end
		end
	end
	table.sort(ids)
	return weighted(ids, Config.Vessel.allyWeights, function(id)
		return Content.knight[id].rarity
	end)
end

function Odds.beastSure(profile: any): number
	return math.max(1, Config.Vessel.beastSure - profile.beastPity)
end

-- Is there anybody who could climb out?
function Odds.canOpen(profile: any): boolean
	return #Odds.beastPool(profile) > 0 or #Odds.allies(profile) > 0
end

-- Opens one vessel. Changes only the counters; the server grants the result.
function Odds.openVessel(profile: any, rng: () -> number): { kind: string, id: string, aspect: string }
	local pool, allies = Odds.beastPool(profile), Odds.allies(profile)
	local isBeast = #allies == 0
	if #pool > 0 then
		profile.beastPity += 1
		isBeast = isBeast
			or (Config.Vessel.firstIsBeast and next(profile.beasts) == nil)
			or profile.beastPity >= Config.Vessel.beastSure
			or rng() < Config.Vessel.beastChance
	end
	local aspect = if rng() < Config.Vessel.burning then "burning" else "bright"
	if isBeast then
		profile.beastPity = 0
		return { kind = "beast", id = Odds.pick(Odds.beasts(profile), rng()), aspect = aspect }
	end
	return { kind = "ally", id = Odds.pick(allies, rng()), aspect = aspect }
end

return Odds
