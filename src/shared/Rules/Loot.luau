--!strict
-- Loot rules: what enemies drop, how much the bag holds, what lasting levels add, and the loot part of a save.
-- Pure sums that the server and the screens share. Selling, luck and forging are in Rules/Forge.
local Content = require(script.Parent.Parent.Content)
local Grind = require(script.Parent.Parent.Content.Grind)
local Items = require(script.Parent.Parent.Content.Loot)
local Ranks = require(script.Parent.Parent.Content.Ranks)
local Recipes = require(script.Parent.Parent.Content.Recipes)
local Tiers = require(script.Parent.Parent.Content.Tiers)
local Bond = require(script.Parent.Bond)

export type List = { [string]: number } -- loot id -> how many
type Find = { rank: string, units: number } -- 1,000 units are 1%
type Foe = { kind: string, content: string, role: string, boss: boolean, captain: boolean } -- what a fallen enemy was, see Runs.Fallen

local UNITS = 100000 -- of 100%, as in Rules/Odds
local DEVIL = "devilEmblem"
local Loot = { Devil = DEVIL }

local item = Content.lootItem
local byRank: { [number]: string } = {} -- 1 to 8 -> the piece with that rank
local trophyOf: { [string]: string } = {} -- captain -> trophy
for _, row in Items do
	if row.boss then
		trophyOf[row.boss] = row.id
	elseif not row.trophy then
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
		forgeRow = 0, forgeAt = 0, forgeFree = 0, barRow = 0, barAt = 0, -- the heat of the forge, see Rules/Heat
		follows = 0, -- beasts that followed home from a boss so far
		followAt = 0, devilAt = 0, -- the server's clock when the last one did, and when a boss last left a Devil Emblem
		lucky = 0, ultra = 0, -- Lucky Ink and Ultra Luck won by playing
		used = {}, -- how many bought ones are spent; how many were bought is in profile.bought
		ultraBar = 0, -- 0 to 100
		ultraFrom = 0, -- rebirths that have brought theirs
	}
end

-- What every new player finds in the chest: the emblems for the very first beast.
function Loot.starter(): List
	return table.clone(Grind.First.loot)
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
for id in Grind.Beast.devils do
	usual[id] = Grind.Beast.devil.rank
end

local tierOf: { [string]: Tiers.Tier } = {} -- of the beasts that follow a player home
for _, beast in Tiers.beasts do
	tierOf[beast.id] = Tiers.byId[beast.tier]
end

-- The rank of a beast somebody owns. One that came without a rank, like those of the TEST tab, has the usual one of its kind.
function Loot.rankOf(id: string, owned: any): string
	local tier = tierOf[id]
	return if tier then tier.rank elseif Ranks.byId[owned.rank] then owned.rank else usual[id] or "F"
end

-- What a beast shows on every screen: its tier, "Devil", or its rank. All three have a name, three colours and an order.
function Loot.grade(id: string, owned: any): Tiers.Tier | Ranks.Rank
	return if Loot.isDevil(id) then Ranks.devil else tierOf[id] or Ranks.byId[Loot.rankOf(id, owned)]
end

function Loot.repair(profile: any)
	profile.bag, profile.loot = clean(profile.bag, item), clean(profile.loot, item)
	profile.ups = clean(profile.ups, recipe)
	for _, key in { "kills", "forges", "forgeRow", "forgeAt", "barRow", "barAt", "follows", "followAt", "devilAt", "lucky", "ultra", "ultraFrom" } do
		profile[key] = whole(profile[key], 1e12)
	end
	profile.forgeFree = if profile.forgeFree == -1 then -1 else whole(profile.forgeFree, 1e12)
	local bar = profile.ultraBar
	profile.ultraBar = if type(bar) == "number" and bar == bar then math.clamp(bar, 0, 100) else 0
	profile.used = clean(profile.used, Grind.Bought)
	profile.devil = nil -- Devil Ink is only ever bought, see Rules/Forge
	if not Ranks.byId[profile.autoSell] then
		profile.autoSell = "off"
	end
	local best = 1 + Grind.Forge.sockets * Grind.Forge.link + Grind.Forge.work
	for id, owned in profile.beasts do
		owned.rank = Loot.rankOf(id, owned)
		local factor = owned.factor
		owned.factor = if type(factor) == "number" and factor == factor then math.clamp(factor, 1, best) else nil
		owned.level = math.max(1, whole(owned.level, 1e7))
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

function Loot.has(list: List, needs: List): boolean
	for id, n in needs do
		if (list[id] or 0) < n then
			return false
		end
	end
	return true
end

-- The same piece from another level. The Devil Emblem is from no level.
function Loot.at(id: string, level: number?): string
	local row = item[id]
	return if row.devil or not level or level <= 1 then row.plain else `{row.plain}.{level}`
end

-- Which levels there is something from, the lowest first. Devil Emblems belong to every level and do not count.
function Loot.levels(list: List): { number }
	local out, seen = {}, {}
	for id in list do
		local row = item[id]
		if not row.devil and not seen[row.level] then
			seen[row.level] = true
			table.insert(out, row.level)
		end
	end
	table.sort(out)
	return out
end

-- What of this can be used on a level: its own pieces and the Devil Emblems.
function Loot.only(list: List, level: number): List
	local out: List = {}
	for id, n in list do
		if item[id].devil or item[id].level == level then
			out[id] = n
		end
	end
	return out
end

-- What pays a price: the pieces it asks for, and better ones where those run out. Trophies never stand in for others.
-- level: only pieces from there count. Without it they may come from anywhere, the lowest level goes first.
-- Returns what will be taken, nil if it is not enough, and how much of each part is there, for the screens.
function Loot.cover(list: List, needs: List, level: number?): (List?, List)
	local parts = {}
	for id in needs do
		table.insert(parts, id)
	end
	if #parts == 0 then
		return {}, {}
	end
	table.sort(parts, function(a, b) -- the best part first: it has the fewest pieces to choose from
		return Loot.value(a) > Loot.value(b)
	end)
	local have: { [string]: { string } }, all: List = {}, {} -- plain id -> the ids there are of it, and how many pieces
	for id, n in list do
		local row = item[id]
		if not level or row.level == level then
			have[row.plain] = have[row.plain] or {}
			table.insert(have[row.plain], id)
			all[row.plain] = (all[row.plain] or 0) + n
		end
	end
	local used: List, there: List = {}, {}
	local enough = true
	for _, id in parts do
		local plain = item[id].plain
		local left, rank = needs[id], Loot.value(id)
		repeat
			local from = if rank > #Ranks.list then plain else byRank[rank]
			local some = math.min(left, (all[from] or 0) - (used[from] or 0))
			Loot.add(used, from, some)
			left -= some
			rank += 1
		until left <= 0 or rank > #Ranks.list
		there[id] = math.max(all[plain] or 0, needs[id] - left)
		enough = enough and left <= 0
	end
	if not enough then
		return nil, there
	end
	local taken: List = {}
	for plain, n in used do
		table.sort(have[plain], function(a, b)
			return item[a].level < item[b].level
		end)
		for _, id in have[plain] do
			local some = math.min(n, list[id])
			Loot.add(taken, id, some)
			n -= some
		end
	end
	return taken, there
end

-- The plain piece of a rank, 1 to 8, from a level.
function Loot.piece(rank: number, level: number?): string
	return Loot.at(byRank[math.clamp(rank, 1, #Ranks.list)], level)
end

function Loot.trophy(boss: string): string?
	return trophyOf[boss]
end

-- How much a piece matters when the bag is full: the Devil Emblem, then trophies, then by rank.
function Loot.value(id: string): number
	local row = item[id]
	return Ranks.byId[row.rank].order + (if row.devil then 200 elseif row.trophy then 100 else 0)
end

-- The same list in rows, the best first, and the highest level first among equals.
function Loot.rows(list: List): { { id: string, n: number } }
	local out: { { id: string, n: number } } = {}
	local order: List = {}
	for id, n in list do
		order[id] = Loot.value(id) * 1e6 + item[id].level
		table.insert(out, { id = id, n = n })
	end
	table.sort(out, function(a, b)
		return order[a.id] > order[b.id]
	end)
	return out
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

-- Does a piece go into a bag with so many places? A full bag gives up its worst piece for a better one, returned too.
function Loot.fits(list: List, room: number, id: string): (boolean, string?)
	if Loot.count(list) < room then
		return true, nil
	end
	local out = Loot.worst(list)
	if out and Loot.value(out) < Loot.value(id) then
		return true, out
	end
	return false, nil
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
	-- so many more pieces: the skill from the stall, and with the pass from the shop twice of everything
	b.loot = (1 + now(profile, "power.drops")) * (if profile.owned and profile.owned.doubleLoot then 2 else 1) - 1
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

-- How far away loot is picked up, in studs. With the Loot Magnet from the shop: from everywhere.
function Loot.reach(profile: any): number
	return if profile.owned and profile.owned.magnet then math.huge else Grind.Drop.reach + now(profile, "power.reach")
end

-- ───────────────────────── beasts ─────────────────────────

-- Devils stand above SS and bring their own grimoire.
function Loot.isDevil(id: string): boolean
	return Grind.Beast.devils[id] == true
end

-- How many times stronger a beast is for the level its emblems came from.
function Loot.levelTimes(level: number?): number
	return 1 + Grind.Forge.level * ((level or 1) - 1)
end

-- The share of your power a beast adds: its rank, times how well it was forged and on which level, times how far your
-- bond has grown. The star is the stage of the bond.
function Loot.beastShare(id: string, owned: any): number
	local power = Grind.Beast.power
	local tier = tierOf[id]
	local share = if Loot.isDevil(id) then power.devil elseif tier then tier.power else power[Loot.rankOf(id, owned)]
	return share * (owned.factor or 1) * Loot.levelTimes(owned.level) * Bond.strength(owned.star or 0)
end

-- ───────────────────────── drops ─────────────────────────

-- Which row of the drop table an enemy uses.
function Loot.who(foe: Foe): string
	if foe.kind == "beast" then
		return if foe.boss then "wild" else "heavy" -- a small one in a wave counts like a heavy knight
	elseif foe.kind == "boss" then
		return if foe.captain then "captain" else "mid"
	end
	return if Grind.Drop.pieces[foe.role] then foe.role else "light"
end

-- The chance of each rank (1 to 8) for one piece, as shares of 1. better = ranks above the level's own
local function spread(level: number, better: number, climb: number): { number }
	local D = Grind.Drop
	local middle = 1 + D.top * (1 - D.slow ^ (level - 1)) + better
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

-- The same for what an enemy leaves. more: how much likelier a piece climbs, 0.5 = by half.
function Loot.chances(level: number, who: string, more: number?): { number }
	local D = Grind.Drop
	return spread(level, D.better[who], math.min(0.8, D.climb[who] * (1 + (more or 0))))
end

-- And for one player: their luck and the bonus of a run make a piece climb more often. This is the list that is rolled, and
-- the one on the map.
function Loot.falls(level: number, who: string, boosts: { [string]: number }, bonus: number?): { number }
	local D = Grind.Drop
	return Loot.chances(level, who, D.bonus * (bonus or 0) + D.luck * math.max(0, boosts.luck or 0))
end

-- What one find in the grinding place can be: the exact chance of every rank, the worst first, always 100% together. This
-- list is on the station's page before anybody pays, and it is the list that is rolled. level: where the station stands.
-- station: see Grind.Find
function Loot.foundOdds(level: number, station: string): { Find }
	local kind = Grind.Find.stations[station]
	local out: { Find }, left, most = {}, UNITS, 1
	for rank, share in spread(level, kind.better, kind.climb) do
		local units = math.floor(share * UNITS)
		if units > 0 then
			table.insert(out, { rank = Ranks.list[rank].id, units = units })
			most = if units > out[most].units then #out else most
			left -= units
		end
	end
	out[most].units += left -- what rounding left over
	return out
end

-- One find: a loot id from that level. rng gives 0 up to (not including) 1
function Loot.found(level: number, station: string, rng: () -> number): string
	local at, list = rng() * UNITS, Loot.foundOdds(level, station)
	for _, row in list do
		at -= row.units
		if at < 0 then
			return Loot.piece(Ranks.byId[row.rank].order, level)
		end
	end
	return Loot.piece(Ranks.byId[list[1].rank].order, level)
end

-- What a level leaves, in two ranks for the map: what most pieces are, and the best that its captain shows now and then.
function Loot.range(level: number): (string, string)
	local plain, captain = Loot.chances(level, "light"), Loot.chances(level, "captain")
	local usual, best = 1, 1
	for rank = 1, #Ranks.list do
		usual = if plain[rank] > plain[usual] then rank else usual
		best = if captain[rank] >= 0.04 then rank else best
	end
	return Ranks.list[usual].id, Ranks.list[best].id
end

-- Can a boss leave this player a Devil Emblem again? They are rare for the fastest player too. now = the server's clock
function Loot.devilRests(profile: any, now: number): boolean
	local gone = now - (profile.devilAt or 0)
	return gone >= 0 and gone < Grind.Drop.devilRest
end

-- How much of its loot an enemy leaves for somebody with this power, 1 = all of it, see Drop.easy. It counts for pieces and
-- trophies. What a piece can be never changes, so the chances on the map are true for everybody.
function Loot.share(power: number, asked: number): number
	local D = Grind.Drop
	return math.clamp(D.easy * asked / math.max(1, power), D.least, 1)
end

-- What one enemy leaves: a list of loot ids from this level, one entry for each piece. bonus = the run bonus, 0 to 1.
-- share = see above, all of it if left out. devilRests = no Devil Emblem now
function Loot.drops(level: number, foe: Foe, bonus: number, boosts: { [string]: number }, rng: () -> number, share: number?, devilRests: boolean?): { string }
	local D = Grind.Drop
	local who, part = Loot.who(foe), share or 1
	local many = D.pieces[who] * (1 + D.finds * math.max(0, boosts.torn or 0)) * (1 + (boosts.loot or 0)) * part
	local n = math.floor(many) + (if rng() < many % 1 then 1 else 0)
	local chances = Loot.falls(level, who, boosts, bonus)
	local out = {}
	for _ = 1, n do
		local roll, rank = rng(), 1
		while rank < #chances and roll >= chances[rank] do
			roll -= chances[rank]
			rank += 1
		end
		table.insert(out, Loot.piece(rank, level))
	end
	local trophy = Loot.trophy(foe.content)
	if trophy and who == "captain" and (part >= 1 or rng() < part) then
		table.insert(out, Loot.at(trophy, level))
	end
	-- only a boss that is a match leaves a Devil Emblem
	if who == "captain" and level >= Grind.Beast.devilFrom and part >= 1 and not devilRests and rng() < D.devil / 100 then
		table.insert(out, DEVIL)
	end
	return out
end

return Loot
