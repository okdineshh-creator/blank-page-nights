--!strict
-- The forge: what everything costs, every chance of a beast, and what loot sells for.
-- The list from Forge.odds is the list on screen and the list the server rolls. Chances are whole thousandths of a
-- percent, so they always add up to exactly 100%. Roblox asks for this wherever Robux can buy luck.
local Config = require(script.Parent.Parent.Config)
local Content = require(script.Parent.Parent.Content)
local Economy = require(script.Parent.Economy)
local Loot = require(script.Parent.Loot)
local Odds = require(script.Parent.Odds)
local Grind = require(script.Parent.Parent.Content.Grind)
local Ranks = require(script.Parent.Parent.Content.Ranks)
local Recipes = require(script.Parent.Parent.Content.Recipes)

local B = Grind.Beast
local Forge = {}

export type Outcome = { kind: string, id: string, rank: string, units: number, book: string?, devil: boolean? }
type Part = { row: Outcome, rest: number }
type Boosts = { [string]: number }

local recipe: { [string]: Recipes.Recipe } = {}
for _, row in Recipes do
	recipe[row.id] = row
end

-- ───────────────────────── luck ─────────────────────────

-- The number everything counts with: 1 is normal, 2 is double.
function Forge.luck(profile: any, boosts: Boosts): number
	return 1 + math.max(0, boosts.luck or 0)
end

-- Where it comes from, for the screens: { { words = "Luck level 4", amount = 0.2 }, ... }
function Forge.luckFrom(profile: any, boosts: Boosts): { { words: string, amount: number } }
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

-- Lucky Ink and Ultra Luck this player can use now. Bought ones do not count where the law forbids them.
-- A phone is never told what was bought: its view already holds the sum.
function Forge.charms(profile: any, charm: string, paid: boolean): number
	local n = if charm == "ultra" then profile.ultra else profile.lucky
	if paid and profile.bought then
		for id, holds in Grind.Bought do
			if (id == "luckyInk") == (charm == "lucky") then
				n += (profile.bought[id] or 0) * holds - (profile.used[id] or 0)
			end
		end
	end
	return n
end

-- Takes charms away, won ones first. Returns false and changes nothing when there are not enough.
function Forge.spend(profile: any, charm: string, n: number, paid: boolean): boolean
	if Forge.charms(profile, charm, paid) < n then
		return false
	end
	local own = if charm == "ultra" then "ultra" else "lucky"
	local free = math.min(n, profile[own])
	profile[own] -= free
	n -= free
	for id, holds in Grind.Bought do
		if n > 0 and (id == "luckyInk") == (charm == "lucky") then
			local take = math.min(n, (profile.bought[id] or 0) * holds - (profile.used[id] or 0))
			profile.used[id] = (profile.used[id] or 0) + take
			n -= take
		end
	end
	return true
end

-- ───────────────────────── chances ─────────────────────────

-- How lucky one forge is: your luck, how good the loot is, and Lucky Ink.
function Forge.strength(luck: number, recipeId: string, charm: string?): number
	local rank = recipe[recipeId].rank or "F"
	return luck * B.quality[rank] * (if charm == "lucky" then B.lucky else 1)
end

local function ranked(profile: any, strength: number, charm: string?): { [string]: number }
	if charm == "ultra" then
		if profile.ultraDry + 1 >= B.ultraSure then
			return { devil = 1 }
		end
		local U = B.ultra
		local more = 1 - strength ^ -U.pull -- 0 with luck 1, toward 1 the luckier you are
		local devil, ss = U.devil + (U.devilMost - U.devil) * more, U.ss + (U.ssMost - U.ss) * more
		return { devil = devil, SS = ss, S = 100 - devil - ss }
	end
	local out = {}
	for _, row in B.odds do
		-- the very first beast is at least a D
		if profile.forges > 0 or not (row.rank == "F" or row.rank == "E") then
			out[row.rank] = row.chance * strength ^ row.pull
		end
	end
	return out
end

-- Who can come with this rank. A great devil is never one you have, until you have them all.
local function born(profile: any, rank: string): { [string]: number }
	local all = B.born[rank]
	if rank ~= "devil" then
		return all
	end
	local new = {}
	for id, share in all do
		new[id] = if profile.beasts[id] then nil else share
	end
	return if next(new) then new else all
end

-- Every single thing that can come out, best last. charm: nil, "lucky" or "ultra"
function Forge.odds(profile: any, recipeId: string, charm: string?, luck: number?): { Outcome }
	local strength = Forge.strength(luck or profile.luck or 1, recipeId, charm)
	local weights = ranked(profile, strength, charm)
	local sum, shares = 0, {} :: { [string]: number }
	for rank, weight in weights do
		shares[rank] = 0
		for _, share in born(profile, rank) do
			shares[rank] += share
		end
		sum += if shares[rank] > 0 then weight else 0
	end
	local out: { Outcome } = {}
	local parts: { Part } = {}
	local used = 0
	for _, row in B.odds do
		local who = born(profile, row.rank)
		for _, beast in if weights[row.rank] then Content.beasts else {} do
			local share = who[beast.id]
			if share then
				local devil = row.rank == "devil"
				local exact = Odds.Total * weights[row.rank] / sum * share / shares[row.rank]
				local entry: Outcome = {
					kind = "beast", id = beast.id, rank = if devil then B.devil.rank else row.rank, units = math.floor(exact),
					book = if devil then B.great[beast.id] else nil, devil = devil or nil,
				}
				used += entry.units
				table.insert(out, entry)
				table.insert(parts, { row = entry, rest = exact - entry.units })
			end
		end
	end
	-- rounding down leaves a few thousandths over: they go where the most was cut off
	table.sort(parts, function(a: Part, b: Part)
		return a.rest > b.rest
	end)
	for i = 1, Odds.Total - used do
		parts[(i - 1) % #parts + 1].row.units += 1
	end
	return out
end

-- The short list: one row for each rank, the devil beast on its own. { { rank, units, devil? } }, worst first
function Forge.byRank(list: { Outcome }): { { rank: string, units: number, devil: boolean? } }
	local out = {}
	for _, entry in list do
		local last = out[#out]
		if last and last.rank == entry.rank and last.devil == entry.devil then
			last.units += entry.units
		else
			table.insert(out, { rank = entry.rank, units = entry.units, devil = entry.devil })
		end
	end
	return out
end

-- roll: 0 up to (not including) 1
function Forge.pick(list: { Outcome }, roll: number): Outcome
	local at = roll * Odds.Total
	for _, entry in list do
		at -= entry.units
		if at < 0 then
			return entry
		end
	end
	return list[1]
end

-- ───────────────────────── prices ─────────────────────────

function Forge.level(profile: any, recipeId: string): number
	return Loot.level(profile, recipeId)
end

-- Loot this recipe takes right now.
function Forge.needs(profile: any, recipeId: string): Loot.List
	local row = recipe[recipeId]
	if row.kind == "beast" and profile.forges == 0 then
		return { [Loot.piece(Ranks.byId[row.rank :: string].order)] = B.firstPieces }
	elseif row.needs then
		return row.needs
	elseif row.growth then
		return {}
	end
	local L = Grind.Levels
	local level = Loot.level(profile, recipeId)
	local rank = level // L.each + 1
	local n = L.first + L.more * (level % L.each)
	if rank > #Ranks.list then
		n = math.floor((L.first + L.more * (L.each - 1)) * L.growth ^ (level - #Ranks.list * L.each + 1) + 0.5)
	end
	return { [Loot.piece(rank)] = n }
end

-- What will be taken from the chest for it, nil when there is not enough. Beasts want exactly their own loot, because
-- it decides the chances. Everything else also takes better pieces. The second list says how much of each part is there.
function Forge.cost(profile: any, recipeId: string, times: number?): (Loot.List?, Loot.List)
	local needs = Forge.needs(profile, recipeId)
	if recipe[recipeId].kind ~= "beast" then
		return Loot.cover(profile.loot, needs)
	end
	local all: Loot.List, there: Loot.List = {}, {}
	for id, n in needs do
		all[id], there[id] = n * (times or 1), profile.loot[id] or 0
	end
	return if Loot.has(profile.loot, all) then all else nil, there
end

-- Ink this recipe takes right now.
function Forge.ink(profile: any, recipeId: string): number
	local row = recipe[recipeId]
	if not row.growth then
		return 0
	end
	local first = row.price or (row.waves or 0) * Economy.waveInk(profile)
	return math.floor(first * row.growth ^ Loot.level(profile, recipeId) + 0.5)
end

-- What a power-up does now and after one more level.
function Forge.gain(profile: any, recipeId: string): (number, number)
	local level = Loot.level(profile, recipeId)
	return Loot.effect(recipeId, level), Loot.effect(recipeId, level + 1)
end

-- Loot for the next star of a beast, nil when it has them all. Better pieces count here too, see Loot.cover.
function Forge.starNeeds(profile: any, beastId: string): Loot.List?
	local owned = profile.beasts[beastId]
	if not owned or owned.star >= Config.Beast.maxStar then
		return nil
	end
	return { [Loot.piece(Ranks.byId[owned.rank].order)] = B.starPieces * (owned.star + 1) }
end

-- How many beasts can be forged at once. The chances must not change on the way, so the very first beast and an Ultra
-- Luck are always made alone.
function Forge.most(profile: any, recipeId: string, charm: string?, paid: boolean?): number
	local most = if charm == "ultra" or profile.forges == 0 then 1 else B.most
	for id, n in Forge.needs(profile, recipeId) do
		most = math.min(most, (profile.loot[id] or 0) // n)
	end
	if charm then
		most = math.min(most, Forge.charms(profile, charm, paid == true))
	end
	return most
end

-- May this be made now? If not, why, in words for the player. Works from the chest at home.
function Forge.can(profile: any, recipeId: string, times: number?, charm: string?, paid: boolean?): (boolean, string?)
	local row = recipe[recipeId]
	local n = times or 1
	if not row then
		return false, "No such recipe"
	elseif row.most and Loot.level(profile, recipeId) >= row.most then
		return false, "As good as it gets"
	elseif row.book and not Content.book[row.book] then
		return false, "Not yet"
	elseif charm and row.kind ~= "beast" then
		return false, "Luck only helps with beasts"
	elseif not Forge.cost(profile, recipeId, n) then
		return false, "Not enough loot"
	elseif profile.ink < Forge.ink(profile, recipeId) then
		return false, "Not enough ink"
	elseif charm and Forge.charms(profile, charm, paid == true) < n then
		return false, if charm == "ultra" then "No Ultra Luck left" else "No Lucky Ink left"
	end
	return true, nil
end

-- ───────────────────────── selling ─────────────────────────

-- Ink for one piece. It follows your best level, so old loot never turns worthless. A view brings its own boosts.
function Forge.price(profile: any, id: string, boosts: Boosts?): number
	local row = Content.lootItem[id]
	local share = Grind.Price[row.rank] * (if row.trophy then Grind.TrophyPrice else 1)
	return math.max(1, math.floor(Economy.waveInk(profile) * share * Economy.inkMultiplier(profile, boosts or profile.boosts) + 0.5))
end

function Forge.worth(profile: any, list: Loot.List, boosts: Boosts?): number
	local ink = 0
	for id, n in list do
		ink += Forge.price(profile, id, boosts) * n
	end
	return ink
end

return Forge
