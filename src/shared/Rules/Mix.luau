--!strict
-- The emblems in the forge. A mix is what lies in its five sockets, for example { "shard", "shard", "gear", "bone", "gem" },
-- and an empty socket is nil. The emblems and the player's luck decide the rank, their elements call a kind of beast
-- within that rank, and how well they fit together makes the beast stronger. Each of the three moves nothing else.
-- The list from Mix.odds is the list on screen and the list the server rolls, and it always adds up to exactly 100%.
-- Roblox asks for this wherever Robux can buy luck. One unit is a thousandth of a percent; Util/Chance puts it in words.
local Content = require(script.Parent.Parent.Content)
local Grind = require(script.Parent.Parent.Content.Grind)
local Ranks = require(script.Parent.Parent.Content.Ranks)
local Loot = require(script.Parent.Loot)
local Luck = require(script.Parent.Luck)
local Odds = require(script.Parent.Odds)

local B, F = Grind.Beast, Grind.Forge
local STEP = 1 / 64 -- of a unit. Fine enough to share the chance of a devil fairly, and computers add such parts without error
local LOW = 0.01 -- luck of an empty forge, so that nothing is divided by zero
local Mix = {}

export type Mix = { [number]: string }
export type Outcome = { kind: string, id: string, rank: string, units: number, book: string?, devil: boolean? }
export type Kind = { id: string, units: number }
type Share = { key: string, weight: number }

-- ───────────────────────── the emblems ─────────────────────────

-- Five emblems of one rank: what the recipe of that rank stands for.
function Mix.same(rank: string): Mix
	return table.create(F.sockets, Loot.piece(Ranks.byId[rank].order))
end

-- Every socket filled with something that belongs there?
function Mix.full(mix: Mix): boolean
	for i = 1, F.sockets do
		if not Content.lootItem[mix[i]] then
			return false
		end
	end
	return true
end

-- Pieces of loot one emblem is pressed from.
function Mix.pieces(profile: any, id: string): number
	return if Content.lootItem[id].trophy then 1 else (if profile.forges == 0 then B.firstPieces else B.pieces) // F.sockets
end

function Mix.needs(profile: any, mix: Mix): Loot.List
	local out: Loot.List = {}
	for i = 1, F.sockets do
		local id = mix[i]
		if id then
			out[id] = (out[id] or 0) + Mix.pieces(profile, id)
		end
	end
	return out
end

-- The five best emblems the chest can pay for, for people in a hurry. Trophies stay: the great books want them.
-- Fewer than five when there is not enough loot.
function Mix.best(profile: any): Mix
	local out: Mix = {}
	local n = 0
	for order = #Ranks.list, 1, -1 do
		local id = Loot.piece(order)
		local each = Mix.pieces(profile, id)
		for _ = 1, math.min(F.sockets - n, (profile.loot[id] or 0) // each) do
			n += 1
			out[n] = id
		end
	end
	return out
end

-- ───────────────────────── luck and rank ─────────────────────────

-- The luck an emblem brings: the share of 100% that five scraps make together.
function Mix.worth(id: string): number
	return B.quality[Content.lootItem[id].rank] / F.sockets
end

function Mix.quality(mix: Mix): number
	local sum = 0
	for i = 1, F.sockets do
		if mix[i] then
			sum += Mix.worth(mix[i])
		end
	end
	return sum
end

-- The luck of one forge, 1 = 100%: your own luck, times the emblems, times two with Lucky Ink.
function Mix.strength(luck: number, mix: Mix, charm: string?): number
	return luck * Mix.quality(mix) * (if charm == "lucky" then B.lucky else 1)
end

-- What F to SS weigh against each other.
local function ranked(profile: any, strength: number, charm: string?): { Share }
	if charm == "ultra" then
		local U = B.ultra
		local ss = U.ssMost - (U.ssMost - U.ss) * math.max(1, strength) ^ -U.pull -- it grows toward the most, the luckier you are
		return { { key = "S", weight = 100 - ss }, { key = "SS", weight = ss } }
	end
	local out = {}
	for _, row in B.odds do
		-- the very first beast is at least a D
		if profile.forges > 0 or not (row.rank == "F" or row.rank == "E") then
			table.insert(out, { key = row.rank, weight = row.chance * math.max(LOW, strength) ^ row.pull })
		end
	end
	return out
end

-- The chance of a devil in units. It takes no luck, no emblem and no charm on purpose: only Devil Ink from the Robux
-- shop moves it.
function Mix.devil(ink: boolean): number
	return Odds.Total * B.devilChance / 100 * (if ink then B.devilInk.times else 1)
end

-- ───────────────────────── which beast ─────────────────────────

-- How strongly each element is called, 0 to 1. A trophy calls twice as loud.
function Mix.lean(mix: Mix): { [string]: number }
	local out: { [string]: number }, all = {}, 0
	for i = 1, F.sockets do
		local item = if mix[i] then Content.lootItem[mix[i]] else nil
		local loud = if item and item.trophy then F.trophy else 1
		all += loud
		if item then
			out[item.element] = (out[item.element] or 0) + loud
		end
	end
	for element, loud in out do
		out[element] = loud / all
	end
	return out
end

-- The element that is called the loudest, of those that have a beast, and how loud. nil = no beast listens.
function Mix.toward(mix: Mix): (string?, number)
	local lean = Mix.lean(mix)
	local best: string?, most = nil, 0
	for _, rank in Ranks.list do
		for id in B.born[rank.id] do
			local element = Content.beast[id].element
			local share = lean[element] or 0
			if share > most or (share == most and best and element < best) then
				best, most = element, share
			end
		end
	end
	return best, most
end

-- The devils who can come: never one you have, until you have them all. All of them are equally likely.
local function devils(profile: any): { [string]: number }
	local new = {}
	for id, share in B.born.devil do
		new[id] = if profile.beasts[id] then nil else share
	end
	return if next(new) then new else B.born.devil
end

-- ───────────────────────── every chance ─────────────────────────

-- Shares units out by weight, without losing or adding a single one: down to a step first, then the steps that are
-- left over go where the most was cut off.
local function share(units: number, list: { Share }): { number }
	local sum = 0
	for _, one in list do
		sum += one.weight
	end
	local out, rest, order, used = {}, {}, {}, 0
	for i, one in list do
		local exact = units * one.weight / sum
		out[i] = math.floor(exact / STEP) * STEP
		rest[i], order[i] = exact - out[i], i
		used += out[i]
	end
	table.sort(order, function(a, b)
		return if rest[a] == rest[b] then a < b else rest[a] > rest[b]
	end)
	for i = 1, (units - used) / STEP do
		out[order[(i - 1) % #order + 1]] += STEP
	end
	return out
end

-- Every single thing that can come out, best last. charm: nil, "lucky" or "ultra". ink: this forge has Devil Ink. A phone
-- leaves luck and ink out, its view knows both.
function Mix.odds(profile: any, mix: Mix, charm: string?, luck: number?, ink: boolean?): { Outcome }
	local out: { Outcome } = {}
	local function add(units: number, who: { Share }, rank: string, devil: boolean?)
		for i, n in share(units, who) do
			local id = who[i].key
			table.insert(out, { kind = "beast", id = id, rank = rank, units = n, book = if devil then B.books[id] else nil, devil = devil })
		end
	end
	local top = if next(B.born.devil) then Mix.devil(if ink == nil then (profile.devil or 0) > 0 else ink) else 0
	local ranks = ranked(profile, Mix.strength(luck or profile.luck or 1, mix, charm), charm)
	local lean, new = Mix.lean(mix), devils(profile)
	for i, units in share(Odds.Total - top, ranks) do
		local rank = ranks[i].key
		local who: { Share } = {}
		for _, beast in Content.beasts do
			local weight = B.born[rank][beast.id]
			if weight then
				table.insert(who, { key = beast.id, weight = weight * (1 + F.lean * (lean[beast.element] or 0)) })
			end
		end
		add(units, who, rank)
	end
	if top > 0 then
		local who: { Share } = {}
		for _, beast in Content.beasts do
			if new[beast.id] then
				table.insert(who, { key = beast.id, weight = new[beast.id] })
			end
		end
		add(top, who, B.devil.rank, true)
	end
	return out
end

-- The short list: one row for each rank, the devils on their own. { { rank, units, devil? } }, worst first
function Mix.byRank(list: { Outcome }): { { rank: string, units: number, devil: boolean? } }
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

-- The same by beast, the likeliest first and without the devils: what the emblems lean to.
function Mix.kinds(list: { Outcome }): { Kind }
	local out: { Kind } = {}
	local at: { [string]: Kind } = {}
	for _, entry in list do
		if not entry.devil then
			if not at[entry.id] then
				at[entry.id] = { id = entry.id, units = 0 }
				table.insert(out, at[entry.id])
			end
			at[entry.id].units += entry.units
		end
	end
	table.sort(out, function(a: Kind, b: Kind)
		return if a.units == b.units then a.id < b.id else a.units > b.units
	end)
	return out
end

-- roll: 0 up to (not including) 1
function Mix.pick(list: { Outcome }, roll: number): Outcome
	local at = roll * Odds.Total
	for _, entry in list do
		at -= entry.units
		if at < 0 then
			return entry
		end
	end
	return list[1]
end

-- ───────────────────────── the forge factor ─────────────────────────

-- The sockets stand in a ring. Two neighbours of the same element are linked: link n is between socket n and the next.
function Mix.links(mix: Mix): { boolean }
	local out = {}
	for i = 1, F.sockets do
		local a, b = mix[i], mix[i % F.sockets + 1]
		out[i] = a ~= nil and b ~= nil and Content.lootItem[a].element == Content.lootItem[b].element
	end
	return out
end

-- What working the forge by hand adds. points: 0 to 100, how well it went
function Mix.worked(points: number): number
	return F.work * math.clamp(points, 0, 100) / 100
end

-- How many times stronger the beast comes out. It never makes a better rank likelier.
function Mix.factor(mix: Mix, points: number?): number
	local factor = 1 + Mix.worked(points or 0)
	for _, on in Mix.links(mix) do
		factor += if on then F.link else 0
	end
	return factor
end

-- ───────────────────────── may it be made ─────────────────────────

-- How many beasts can be forged at once. The chances must not change on the way, so the very first beast and an Ultra
-- Luck are always made alone, and Devil Ink that is running ends with the last one it covers.
function Mix.most(profile: any, mix: Mix, charm: string?, paid: boolean?): number
	local most = if charm == "ultra" or profile.forges == 0 then 1 else B.most
	local ink = Luck.charms(profile, "devil", paid == true)
	most = if ink > 0 then math.min(most, ink) else most
	for id, n in Mix.needs(profile, mix) do
		most = math.min(most, (profile.loot[id] or 0) // n)
	end
	if charm then
		most = math.min(most, Luck.charms(profile, charm, paid == true))
	end
	return most
end

-- May this be forged now? If not, why, in words for the player. Works from the chest at home.
function Mix.can(profile: any, mix: Mix, times: number?, charm: string?, paid: boolean?): (boolean, string?)
	local n = times or 1
	if not Mix.full(mix) then
		return false, "Fill all five sockets"
	end
	for id, needs in Mix.needs(profile, mix) do
		if (profile.loot[id] or 0) < needs * n then
			return false, "Not enough loot"
		end
	end
	if charm and Luck.charms(profile, charm, paid == true) < n then
		return false, if charm == "ultra" then "No Ultra Luck left" else "No Lucky Ink left"
	end
	return true, nil
end

-- Is there enough loot for any beast at all?
function Mix.ready(profile: any): boolean
	return Mix.full(Mix.best(profile))
end

return Mix
