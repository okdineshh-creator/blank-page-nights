--!strict
-- Loot rules: what enemies drop, how much the bag holds, what lasting levels add, and the loot part of a save.
-- Pure sums that the server and the screens share. Selling, luck and forging are in Rules/Forge.
local Config = require(script.Parent.Parent.Config)
local Content = script.Parent.Parent.Content
local Beasts = require(Content.Beasts)
local Grind = require(Content.Grind)
local Items = require(Content.Loot)
local Ranks = require(Content.Ranks)
local Recipes = require(Content.Recipes)

export type List = { [string]: number } -- loot id -> how many

local Loot = {}

local item: { [string]: Items.Item } = {}
local byRank: { [number]: string } = {} -- 1 to 8 -> the piece with that rank
local trophyOf: { [string]: string } = {} -- captain -> trophy
for _, row in Items do
	item[row.id] = row
	if row.boss then
		trophyOf[row.boss] = row.id
	else
		byRank[Ranks.byId[row.rank].order] = row.id
	end
end

local recipe: { [string]: Recipes.Recipe } = {}
for _, row in Recipes do
	recipe[row.id] = row
end

-- ───────────────────────── the save ─────────────────────────

-- The loot part of a new save.
function Loot.fresh(): { [string]: any }
	return {
		bag = {}, -- carried in a run, lost when you fall
		loot = {}, -- the chest at home
		autoSell = "off", -- or a rank: it and everything below is sold when the bag comes home
		ups = {}, -- power-up -> level
		kills = 0,
		forges = 0, -- beasts forged so far
		lucky = 0, ultra = 0, -- Lucky Ink and Ultra Luck won by playing
		used = {}, -- how many bought ones are spent; how many were bought is in profile.bought
		ultraBar = 0, -- 0 to 100
		ultraDry = 0, -- Ultra Lucks since the last devil beast
		ultraFrom = 0, -- rebirths that have brought theirs
	}
end

local function whole(value: any, high: number): number
	return if type(value) == "number" and value == value then math.floor(math.clamp(value, 0, high)) else 0
end

local function clean(list: any, has: { [string]: any }): List
	local out: List = {}
	for id, n in if type(list) == "table" then list else {} do
		if type(id) == "string" and has[id] and whole(n, 1e9) > 0 then
			out[id] = whole(n, 1e9)
		end
	end
	return out
end

-- A beast from before there were ranks gets the best one of its kind that is not a stroke of luck.
local usual: { [string]: string } = {}
for _, rank in Ranks.list do
	for id in Grind.Beast.born[rank.id] do
		local plain = rank.id ~= "SS" and rank.id ~= "A"
		usual[id] = if plain or not usual[id] then rank.id else usual[id]
	end
end
usual[Grind.Beast.devil.beast] = Grind.Beast.devil.rank

function Loot.repair(profile: any)
	profile.bag, profile.loot = clean(profile.bag, item), clean(profile.loot, item)
	profile.ups = clean(profile.ups, recipe)
	for _, key in { "kills", "forges", "lucky", "ultra", "ultraDry", "ultraFrom" } do
		profile[key] = whole(profile[key], 1e12)
	end
	local bar = profile.ultraBar
	profile.ultraBar = if type(bar) == "number" and bar == bar then math.clamp(bar, 0, 100) else 0
	profile.used = clean(profile.used, Grind.Bought)
	if not Ranks.byId[profile.autoSell] then
		profile.autoSell = "off"
	end
	for id, owned in profile.beasts do
		if not Ranks.byId[owned.rank] then
			owned.rank = usual[id] or "F"
		end
	end
end

-- ───────────────────────── lists of loot ─────────────────────────

function Loot.count(list: List?): number
	local n = 0
	for _, some in list or {} do
		n += some
	end
	return n
end

function Loot.add(list: List, id: string, n: number)
	local left = (list[id] or 0) + n
	list[id] = if left > 0 then left else nil
end

function Loot.has(list: List, needs: List, times: number?): boolean
	for id, n in needs do
		if (list[id] or 0) < n * (times or 1) then
			return false
		end
	end
	return true
end

-- The plain piece of a rank, 1 to 8.
function Loot.piece(rank: number): string
	return byRank[math.clamp(rank, 1, #Ranks.list)]
end

function Loot.trophy(boss: string): string?
	return trophyOf[boss]
end

-- How much a piece matters when the bag is full: trophies first, then by rank.
function Loot.value(id: string): number
	local row = item[id]
	return Ranks.byId[row.rank].order + (if row.trophy then 100 else 0)
end

function Loot.worst(list: List): string?
	local worst: string? = nil
	for id in list do
		if not worst or Loot.value(id) < Loot.value(worst) then
			worst = id
		end
	end
	return worst
end

-- ───────────────────────── lasting levels ─────────────────────────

function Loot.level(profile: any, recipeId: string): number
	return profile.ups[recipeId] or 0
end

-- What a power-up does at a level: a factor (1.04 = 4% more) or an amount to add.
function Loot.effect(recipeId: string, level: number): number
	local row = recipe[recipeId]
	return if row.times then row.times ^ level else (row.adds or 0) * level
end

local function now(profile: any, recipeId: string): number
	return Loot.effect(recipeId, Loot.level(profile, recipeId))
end

-- The more you have beaten, the luckier you are: 100 enemies 1%, 10,000 enemies 10%.
function Loot.killLuck(kills: number): number
	return math.sqrt(kills / Grind.Luck.kills) / 100
end

-- Adds everything from this file to the player's boosts. Called by Rules/Boosts.
function Loot.boost(profile: any, b: { [string]: number })
	b.might *= now(profile, "power.strength")
	b.life *= now(profile, "power.life")
	b.timesInk *= now(profile, "power.ink")
	b.timesGain *= now(profile, "power.gain")
	b.luck += now(profile, "power.luck") + Loot.killLuck(profile.kills)
end

-- Pieces the bag can hold.
function Loot.room(profile: any): number
	local room = Grind.Bag.base + now(profile, "power.bag")
	for _, pass in { "bigBag", "giantBag" } do
		if profile.owned and profile.owned[pass] then
			room += (Grind.Bag :: any)[pass]
		end
	end
	return room
end

function Loot.reach(profile: any): number
	return Grind.Drop.reach + now(profile, "power.reach")
end

-- ───────────────────────── beasts ─────────────────────────

local devil: { [string]: boolean } = { [Grind.Beast.devil.beast] = true }

function Loot.isDevil(id: string): boolean
	return devil[id] == true
end

-- The share of your power a beast adds: its rank, and 20% more for each star.
function Loot.beastShare(id: string, owned: any): number
	local power = Grind.Beast.power
	local share = if devil[id] then power.devil else power[owned.rank or usual[id] or "F"]
	return share * (1 + Config.Power.beastStar * (owned.star or 0))
end

-- ───────────────────────── drops ─────────────────────────

-- Which row of the drop table an enemy uses.
function Loot.who(foe: { [string]: any }): string
	if foe.kind == "beast" then
		return "wild"
	elseif foe.kind == "boss" then
		return if foe.captain then "captain" else "mid"
	end
	return if Grind.Drop.pieces[foe.role or ""] then foe.role else "light"
end

-- The chance of each rank (1 to 8) for one piece, as shares of 1. more: how much likelier a piece climbs, 0.5 = by half.
function Loot.chances(level: number, who: string, more: number?): { number }
	local D = Grind.Drop
	local middle = 1 + D.top * (1 - D.slow ^ (level - 1)) + D.better[who]
	local climb = math.min(0.8, D.climb[who] * (1 + (more or 0)))
	local best = #Ranks.list
	local out = table.create(best, 0)
	local low = math.floor(middle)
	for step, share in { 1 - (middle - low), middle - low } do -- start on the lower or the higher of the two ranks
		local at, left = low + step - 1, share
		while left > 0 do
			local rank = math.min(at, best)
			if rank == best then
				out[best] += left
				break
			end
			out[rank] += left * (1 - climb)
			left *= climb
			at += 1
		end
	end
	return out
end

-- What one enemy leaves: a list of loot ids, one entry for each piece. bonus = the run bonus, 0 to 1
function Loot.drops(level: number, foe: { [string]: any }, bonus: number, boosts: { [string]: number }, rng: () -> number): { string }
	local D = Grind.Drop
	local who = Loot.who(foe)
	local many = D.pieces[who] * (1 + D.finds * math.max(0, boosts.torn or 0))
	local n = math.floor(many) + (if rng() < many % 1 then 1 else 0)
	local chances = Loot.chances(level, who, D.bonus * bonus + D.luck * math.max(0, boosts.luck or 0))
	local out = {}
	for _ = 1, n do
		local roll, rank = rng(), 1
		while rank < #chances and roll >= chances[rank] do
			roll -= chances[rank]
			rank += 1
		end
		table.insert(out, Loot.piece(rank))
	end
	local trophy = Loot.trophy(foe.content or "")
	if trophy and who == "captain" then
		table.insert(out, trophy)
	end
	return out
end

-- Every beast the forge knows, for the collection page and the tests.
function Loot.beasts(): { string }
	local out = {}
	for _, beast in Beasts :: { any } do
		table.insert(out, beast.id)
	end
	return out
end

return Loot
