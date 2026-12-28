--!strict
-- The emblems in the forge. A mix is what lies in its five sockets, for example { "shard", "shard", "gear", "bone", "gem" },
-- and an empty socket is nil. The emblems and the player's luck decide the rank, their elements call a kind of beast
-- within that rank, and how well they fit together makes the beast stronger. Each of the three moves nothing else.
-- Only the very first forge is different: four emblems, and the beast is sure (Grind.First).
-- The list from Mix.odds is the list on screen and the list the server rolls, and it always adds up to exactly 100%.
-- Roblox asks for this wherever Robux can buy luck. One unit is a thousandth of a percent; Util/Chance puts it in words.
local Content = require(script.Parent.Parent.Content)
local Grind = require(script.Parent.Parent.Content.Grind)
local Ranks = require(script.Parent.Parent.Content.Ranks)
local Fmt = require(script.Parent.Parent.Util.Fmt)
local Heat = require(script.Parent.Heat)
local Levels = require(script.Parent.Levels)
local Loot = require(script.Parent.Loot)
local Luck = require(script.Parent.Luck)
local Odds = require(script.Parent.Odds)

local B, F, First = Grind.Beast, Grind.Forge, Grind.First
local STEP = 1 / 64 -- of a unit. Fine enough to share the chance of a devil fairly, and computers add such parts without error
local LOW = 0.01 -- luck of an empty forge, so that nothing is divided by zero
local MORE = { "S", "SS" } -- the ranks that the item for a hot forge brings, see Grind.Heat.skip
local Mix = {}

export type Mix = { [number]: string }
export type Outcome = { kind: string, id: string, rank: string, units: number, book: string?, devil: boolean? }
export type Kind = { id: string, units: number }
type Share = { key: string, weight: number }

-- ───────────────────────── the emblems ─────────────────────────

-- How many sockets are open for this player.
function Mix.sockets(profile: any): number
	return if profile.forges == 0 then First.emblems else F.sockets
end

-- The level the emblems are from. nil = none yet, or only Devil Emblems, which belong to every level. The second answer
-- is false when they are from different levels: those do not work together.
function Mix.level(mix: Mix): (number?, boolean)
	local level: number? = nil
	for i = 1, F.sockets do
		local item = Content.lootItem[mix[i]]
		if item and not item.devil then
			if level and level ~= item.level then
				return nil, false
			end
			level = item.level
		end
	end
	return level, true
end

-- Emblems of one rank in every socket: what the recipe of that rank stands for. Five of them, unless a player is named.
function Mix.same(rank: string, profile: any, level: number?): Mix
	return table.create(if profile then Mix.sockets(profile) else F.sockets, Loot.piece(Ranks.byId[rank].order, level))
end

-- Every open socket filled with something that belongs there, and nothing in the others?
function Mix.full(mix: Mix, profile: any): boolean
	local open = Mix.sockets(profile)
	for i = 1, F.sockets do
		if (Content.lootItem[mix[i]] ~= nil) ~= (i <= open) then
			return false
		end
	end
	return true
end

-- Pieces of loot one emblem is pressed from.
function Mix.pieces(profile: any, id: string): number
	return if Content.lootItem[id].trophy or profile.forges == 0 then 1 else B.pieces // F.sockets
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
local function ranked(strength: number, charm: string?): { Share }
	if charm == "ultra" then
		local U = B.ultra
		local ss = U.ssMost - (U.ssMost - U.ss) * math.max(1, strength) ^ -U.pull -- it grows toward the most, the luckier you are
		return { { key = "S", weight = 100 - ss }, { key = "SS", weight = ss } }
	end
	local out = {}
	for _, row in B.odds do
		table.insert(out, { key = row.rank, weight = row.chance * math.max(LOW, strength) ^ row.pull })
	end
	return out
end

-- Use the actual ingredients. An empty preview may use the selected shelf. A mixed-level set or
-- a set made only of trophies cannot borrow the lower thresholds from a shelf.
function Mix.asks(mix: Mix, charm: string?, shelf: number?): { [string]: number }
	if charm == "ultra" then return { S = 0, SS = B.ultra.from } end
	local level = if next(mix) then Mix.level(mix) else shelf
	if not level or level < B.advancedFrom then return B.asks end
	return if level <= Levels.cap(0) then B.advanced else B.later
end

-- The sure forge: the rank the luck dial has reached, the luck where this rank begins, and where the next one does (nil = there
-- is none). It counts in the whole percents that the dial shows, so nobody misses a rank by a digit that cannot be seen.
local function reached(strength: number, asks: { [string]: number }): (string, number, number?)
	local rank, from, to = "", 0, nil :: number?
	for _, one in Ranks.list do
		local ask = asks[one.id]
		if ask and math.floor(strength * 100 + 0.5) >= math.floor(ask * 100 + 0.5) then
			rank, from = one.id, ask
		elseif ask then
			to = ask
			break
		end
	end
	return rank, from, to
end

-- The best emblems of one level that the chest can pay for, for people in a hurry. Trophies stay: the great books want
-- them. Fewer than there are sockets when there is not enough loot. Without a level: prefer a complete set,
-- then its base power including the level bonus. Resolve ties by level, independent of inventory order.
function Mix.best(profile: any, level: number?): Mix
	if not level then
		local each, open = Mix.pieces(profile, "scrap"), Mix.sockets(profile)
		local emblems: { [number]: number } = {} -- level -> how many could be pressed there
		for id, n in profile.loot do
			local row = Content.lootItem[id]
			if not row.trophy then
				emblems[row.level] = (emblems[row.level] or 0) + n // each
			end
		end
		local best, most, power = 1, 0, 0
		for from, n in emblems do
			local fit = math.min(n, open)
			if fit < most then continue end
			local score = 0
			if fit == open and profile.forges ~= 0 and F.sure then
				local mix = Mix.best(profile, from)
				local rank = reached(Mix.strength(profile.luck or 1, mix), Mix.asks(mix))
				score = B.power[rank] * Loot.levelTimes(from)
			end
			if fit > most or score > power or (score == power and from > best) then
				best, most, power = from, fit, score
			end
		end
		return Mix.best(profile, best)
	end
	local out: Mix = {}
	local n, open = 0, Mix.sockets(profile)
	for order = #Ranks.list, 1, -1 do
		local id = Loot.piece(order, level)
		local each = Mix.pieces(profile, id)
		for _ = 1, math.min(open - n, (profile.loot[id] or 0) // each) do
			n += 1
			out[n] = id
		end
	end
	return out
end

-- How many Devil Emblems lie in the sockets.
function Mix.devils(mix: Mix): number
	local n = 0
	for i = 1, F.sockets do
		local item = Content.lootItem[mix[i]]
		n += if item and item.devil then 1 else 0
	end
	return n
end

-- Can a devil come out of these emblems at all? With emblems from level 1 never, whoever forges and whatever they paid.
-- Devil Emblems belong to no level, so for five of them the highest level the player has reached counts.
-- level: the one that is open on the forge, for sockets that are still empty
function Mix.devilOpen(profile: any, mix: Mix, level: number?): boolean
	local from = Mix.level(mix) or (if Mix.devils(mix) == 0 then level else nil)
	return (from or Levels.top(profile)) >= B.devilFrom
end

-- The chance of a devil in units, where one can come at all. No luck, no emblem and no charm moves it on purpose: only Devil Ink from the Robux shop
-- does. The Devil Emblems are for that ink: five of them and enough luck on the dial make it a real chance (B.rite), and
-- without the ink they do nothing either. strength: what the luck dial shows, 1 = 100%
function Mix.devil(ink: boolean, mix: Mix?, strength: number?): number
	if ink and mix and Mix.devils(mix) == F.sockets and (strength or 0) >= B.rite.luck then
		return Odds.Total * B.rite.chance / 100
	end
	return Odds.Total * B.devilChance / 100 * (if ink then B.devilInk.times else 1)
end

-- ───────────────────────── which beast ─────────────────────────

-- The very first beast: the one that belongs to the player's grimoire.
function Mix.first(profile: any): string
	local book = Content.book[profile.book]
	local id = if book then First.beast[book.element] else nil
	return if id and Content.beast[id] then id else First.beast.fire
end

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
-- The very first beast is called by the grimoire, louder with every emblem.
function Mix.toward(mix: Mix, profile: any?): (string?, number)
	if profile and profile.forges == 0 then
		local n = 0
		for i = 1, First.emblems do
			n += if mix[i] then 1 else 0
		end
		local book = Content.book[profile.book]
		return if n > 0 then (if book then book.element else "fire") else nil, n / First.emblems
	end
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

-- The sure forge: who answers in this rank. The beasts of the rank listen, and the emblems choose the one whose element they
-- call the loudest. Where nobody is called louder than the others the recipe decides, always in the same way: one emblem
-- of the next better rank, and it is the next one's turn. The order of the sockets never matters.
local function answers(rank: string, mix: Mix): string
	local lean, home, turn = Mix.lean(mix), 0, 0
	for _, weight in B.born[rank] do
		home = math.max(home, weight)
	end
	for i = 1, F.sockets do
		turn += if mix[i] then Ranks.byId[Content.lootItem[mix[i]].rank].order else 0
	end
	local called: { string }, loudest = {}, -1
	for _, beast in Content.beasts do
		if B.born[rank][beast.id] == home then
			local loud = lean[beast.element] or 0
			if loud > loudest + 1e-9 then
				called, loudest = {}, loud
			end
			if loud > loudest - 1e-9 then
				table.insert(called, beast.id)
			end
		end
	end
	return called[turn % #called + 1]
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

-- What the sure forge makes of these emblems, as long as no devil comes: the rank, the beast, the luck on the dial, the luck where
-- this rank begins and where the next one does. The same emblems and the same luck always give the same answer.
-- bonus: so many of 100 forges come out as S or SS instead, only for those who bought the item that keeps the forge hot, and
-- only where paid chances are allowed. The server says so with skip, a phone leaves it out.
export type Sure = { rank: string, id: string, luck: number, from: number, to: number?, bonus: number }
function Mix.sure(profile: any, mix: Mix, charm: string?, luck: number?, skip: boolean?): Sure
	if profile.forges == 0 then
		return { rank = First.rank, id = Mix.first(profile), luck = 0, from = 0, bonus = 0 }
	end
	local strength = Mix.strength(luck or profile.luck or 1, mix, charm)
	local rank, from, to = reached(strength, Mix.asks(mix, charm))
	local bonus = 0
	if if skip == nil then profile.paidLuck == true and Heat.free(profile) else skip then
		for _, one in MORE do
			bonus += if Ranks.byId[one].order > Ranks.byId[rank].order then Grind.Heat.skip[one] else 0
		end
	end
	return { rank = rank, id = answers(rank, mix), luck = strength, from = from, to = to, bonus = bonus }
end

-- Every single thing that can come out, best last. charm: nil, "lucky" or "ultra". ink: this forge has Devil Ink. A phone
-- leaves luck, ink and skip out, its view knows all three. level: the one that is open on the forge, for sockets that are
-- still empty. skip: see Mix.sure
function Mix.odds(profile: any, mix: Mix, charm: string?, luck: number?, ink: boolean?, level: number?, skip: boolean?): { Outcome }
	if profile.forges == 0 then
		return { { kind = "beast", id = Mix.first(profile), rank = First.rank, units = Odds.Total } }
	end
	local out: { Outcome } = {}
	local function add(units: number, who: { Share }, rank: string, devil: boolean?)
		for i, n in share(units, who) do
			local id = who[i].key
			table.insert(out, { kind = "beast", id = id, rank = rank, units = n, book = if devil then B.books[id] else nil, devil = devil })
		end
	end
	local strength = Mix.strength(luck or profile.luck or 1, mix, charm)
	local open = next(B.born.devil) ~= nil and Mix.devilOpen(profile, mix, level)
	local top = if open then Mix.devil(if ink == nil then (profile.devil or 0) > 0 else ink, mix, strength) else 0
	local lean, new = Mix.lean(mix), devils(profile)
	if F.sure then
		local sure = Mix.sure(profile, mix, charm, luck, skip)
		add(Odds.Total - top - Odds.Total * sure.bonus / 100, { { key = sure.id, weight = 1 } }, sure.rank)
		for _, rank in if sure.bonus > 0 then MORE else {} do
			if Ranks.byId[rank].order > Ranks.byId[sure.rank].order then
				add(Odds.Total * Grind.Heat.skip[rank] / 100, { { key = answers(rank, mix), weight = 1 } }, rank)
			end
		end
	end
	local ranks = if F.sure then {} else ranked(strength, charm)
	for i, units in if F.sure then {} else share(Odds.Total - top, ranks) do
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

-- How many beasts can be forged at once, as long as the forge is hot. The chances must not change on the way, so the very first
-- beast and an Ultra Luck are always made alone, and Devil Ink that is running ends with the last one it covers, where it
-- does anything. now: only for a clock of your own, see Rules/Heat
function Mix.most(profile: any, mix: Mix, charm: string?, paid: boolean?, now: number?): number
	local most = if charm == "ultra" or profile.forges == 0 then 1 else math.min(B.most, (Heat.left(profile, now)))
	local ink = if Mix.devilOpen(profile, mix) then Luck.charms(profile, "devil", paid == true) else 0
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
function Mix.can(profile: any, mix: Mix, times: number?, charm: string?, paid: boolean?, now: number?): (boolean, string?)
	local n = times or 1
	local left, wait = Heat.left(profile, now)
	if profile.forges > 0 and left < n then
		return false, if left == 0 then `The forge has to cool down, {Fmt.time(wait)} left` else `Hot enough for {left} more`
	elseif not Mix.full(mix, profile) then
		return false, if profile.forges == 0 then "Fill all four sockets" else "Fill all five sockets"
	elseif charm and profile.forges == 0 then
		return false, "Your first beast needs no ink"
	elseif not select(2, Mix.level(mix)) then
		return false, "All emblems must be from one level"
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

-- Is the forge hot, and is there enough loot for any beast at all?
function Mix.ready(profile: any, now: number?): boolean
	return (profile.forges == 0 or Heat.left(profile, now) > 0) and Mix.full(Mix.best(profile), profile)
end

Mix.levelTimes = Loot.levelTimes -- how much stronger a beast from this level is

return Mix
