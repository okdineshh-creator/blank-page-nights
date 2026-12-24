--!strict
-- The forge: what everything costs, and what loot sells for. Beasts are made from five emblems, see Rules/Mix; a recipe
-- of kind "beast" is the short word for five emblems of one rank.
local Config = require(script.Parent.Parent.Config)
local Content = require(script.Parent.Parent.Content)
local Economy = require(script.Parent.Economy)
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

local function five(recipeId: string): Mix.Mix
	return Mix.same(recipe[recipeId].rank or "F")
end

function Forge.strength(luck: number, recipeId: string, charm: string?): number
	return Mix.strength(luck, five(recipeId), charm)
end

function Forge.odds(profile: any, recipeId: string, charm: string?, luck: number?, ink: boolean?): { Mix.Outcome }
	return Mix.odds(profile, five(recipeId), charm, luck, ink)
end

function Forge.most(profile: any, recipeId: string, charm: string?, paid: boolean?): number
	return Mix.most(profile, five(recipeId), charm, paid)
end

-- ───────────────────────── prices ─────────────────────────

function Forge.level(profile: any, recipeId: string): number
	return Loot.level(profile, recipeId)
end

-- Loot this recipe takes right now.
function Forge.needs(profile: any, recipeId: string): Loot.List
	local row = recipe[recipeId]
	if row.kind == "beast" then
		return Mix.needs(profile, five(recipeId))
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
	return { [Loot.piece(Ranks.byId[owned.rank].order)] = Grind.Beast.starPieces * (owned.star + 1) }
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
		return Mix.can(profile, five(recipeId), n, charm, paid)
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
