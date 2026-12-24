--!strict
-- The forge: what everything costs, and what loot sells for. Beasts are made from five emblems, see Rules/Mix; a recipe
-- of kind "beast" is the short word for five emblems of one rank.
local Config = require(script.Parent.Parent.Config)
local Content = require(script.Parent.Parent.Content)
local Economy = require(script.Parent.Economy)
local Levels = require(script.Parent.Levels)
local Loot = require(script.Parent.Loot)
local Luck = require(script.Parent.Luck)
local Mix = require(script.Parent.Mix)
local Grind = require(script.Parent.Parent.Content.Grind)
local Ranks = require(script.Parent.Parent.Content.Ranks)
local Recipes = require(script.Parent.Parent.Content.Recipes)

local Forge = {}

type Boosts = { [string]: number }

local recipe: { [string]: Recipes.Recipe } = {}
for _, row in Recipes do
	recipe[row.id] = row
end

Forge.luck, Forge.luckFrom, Forge.charms, Forge.spend = Luck.of, Luck.from, Luck.charms, Luck.spend
Forge.byRank, Forge.pick, Forge.devil = Mix.byRank, Mix.pick, Mix.devil

-- ───────────────────────── five of one rank ─────────────────────────

local function five(recipeId: string, profile: any): Mix.Mix
	return Mix.same(recipe[recipeId].rank or "F", profile)
end

function Forge.strength(luck: number, recipeId: string, charm: string?): number
	return Mix.strength(luck, five(recipeId, nil), charm)
end

function Forge.odds(profile: any, recipeId: string, charm: string?, luck: number?, ink: boolean?): { Mix.Outcome }
	return Mix.odds(profile, five(recipeId, profile), charm, luck, ink)
end

function Forge.most(profile: any, recipeId: string, charm: string?, paid: boolean?): number
	return Mix.most(profile, five(recipeId, profile), charm, paid)
end

-- ───────────────────────── prices ─────────────────────────

function Forge.level(profile: any, recipeId: string): number
	return Loot.level(profile, recipeId)
end

-- Loot this recipe takes right now.
function Forge.needs(profile: any, recipeId: string): Loot.List
	local row = recipe[recipeId]
	if row.kind == "beast" then
		return Mix.needs(profile, five(recipeId, profile))
	end
	return row.needs or {} -- skills and charms cost ink
end

-- What will be taken from the chest for it, nil when there is not enough. Beasts want exactly their own loot, because
-- it decides the chances. A grimoire takes pieces from every level, and better ones where they run out. The second list
-- says how much of each part is there.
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

-- Loot for the next star of a beast, nil when it has them all: pieces of its rank from the level it was forged on.
function Forge.starNeeds(profile: any, beastId: string): Loot.List?
	local owned = profile.beasts[beastId]
	if not owned or owned.star >= Config.Beast.maxStar then
		return nil
	end
	return { [Loot.piece(Ranks.byId[Loot.rankOf(beastId, owned)].order, owned.level)] = Grind.Beast.starPieces * (owned.star + 1) }
end

-- What will be taken from the chest for that star, nil when there is not enough. Better pieces from the same level count
-- too. Then how much of it is there, and what it asks for, nil when the beast has every star.
function Forge.starCost(profile: any, beastId: string): (Loot.List?, Loot.List, Loot.List?)
	local needs = Forge.starNeeds(profile, beastId)
	if not needs then
		return nil, {}, nil
	end
	local cost, there = Loot.cover(profile.loot, needs, profile.beasts[beastId].level or 1)
	return cost, there, needs
end

-- May this be made now? If not, why, in words for the player. Works from the chest at home.
function Forge.can(profile: any, recipeId: string, times: number?, charm: string?, paid: boolean?): (boolean, string?)
	local row = recipe[recipeId]
	local n = times or 1
	if not row then
		return false, "No such recipe"
	elseif row.most and Loot.level(profile, recipeId) >= row.most then
		return false, "As good as it gets"
	elseif row.kind == "beast" then
		return Mix.can(profile, five(recipeId, profile), n, charm, paid)
	elseif row.book and not Content.book[row.book] then
		return false, "Not yet"
	elseif charm then
		return false, "Luck only helps with beasts"
	elseif not Forge.cost(profile, recipeId, n) then
		return false, "Not enough loot"
	elseif profile.ink < Forge.ink(profile, recipeId) then
		return false, "Not enough ink"
	end
	return true, nil
end

-- ───────────────────────── selling ─────────────────────────

-- How many pieces of this may be sold. The emblems for the very first beast stay: without them nobody could make it.
function Forge.spare(profile: any, id: string): number
	return math.max(0, (profile.loot[id] or 0) - (if profile.forges == 0 then Grind.First.loot[id] or 0 else 0))
end

-- Ink for one piece: so many waves on the level it is from. A view brings its own boosts.
function Forge.price(profile: any, id: string, boosts: Boosts?): number
	local row = Content.lootItem[id]
	local share = Grind.Price[row.rank] * (if row.trophy then Grind.TrophyPrice else 1)
	local level = if row.devil then Levels.top(profile) else row.level
	return math.max(1, math.floor(Economy.inkOn(level) * share * Economy.inkMultiplier(profile, boosts or profile.boosts) + 0.5))
end

function Forge.worth(profile: any, list: Loot.List, boosts: Boosts?): number
	local ink = 0
	for id, n in list do
		ink += Forge.price(profile, id, boosts) * n
	end
	return ink
end

-- ───────────────────────── the stalls in the lobby ─────────────────────────

-- The stall the gold line shows next: the first one that this player has never used although there is something to do
-- there. "seller", "power" (skills), "enhance", or nil. Somebody without a beast belongs to the forge first.
function Forge.stall(profile: any): string?
	if profile.forges == 0 then
		return nil
	elseif not next(profile.ups) then
		if not (profile.stats and profile.stats.sold) and next(profile.loot) then
			return "seller" -- ink for the first skill
		end
		for _, row in Recipes do
			if row.kind == "power" and Forge.can(profile, row.id) then
				return "power"
			end
		end
	end
	local owned = profile.beasts[profile.beast]
	return if owned and owned.star == 0 and Forge.starCost(profile, profile.beast) then "enhance" else nil
end

return Forge
