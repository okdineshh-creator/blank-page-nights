--!strict
-- Hands out what a won round is worth: power, ink, colour, torn pages, books and collection slots.
-- Every other part of the game that gives or takes ink or power also comes through here.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Economy = require(Shared.Rules.Economy)
local Levels = require(Shared.Rules.Levels)
local Loot = require(Shared.Rules.Loot)
local Rounds = require(Shared.Rules.Rounds)
local Types = require(Shared.Types)
local Blank = require(script.Parent.Blank)
local People = require(script.Parent.People)

type Person = People.Person

local Pay = {}
Pay.rng = math.random :: () -> number -- tests put their own dice here
Pay.onTrain = nil :: ((person: Person, waves: number) -> ())? -- the bond grows with training, see Systems/Bond

function Pay.area(profile: Types.Profile, id: string): Types.AreaSave
	local save = profile.areas[id]
	if not save then
		save = Blank.area()
		profile.areas[id] = save
	end
	return save
end

function Pay.ink(profile: Types.Profile, amount: number): number
	amount = math.floor(amount + 0.5)
	profile.ink += amount
	profile.inkEver += amount
	return amount
end

-- Takes ink, or takes nothing and says false.
function Pay.spend(person: Person, amount: number): boolean
	local profile = person.profile
	if amount ~= amount or amount < 0 or profile.ink < amount then
		return false
	end
	profile.ink -= amount
	return true
end

-- The power so many won waves would give in the best open level. Returns what the player sees added, not rounded.
function Pay.train(person: Person, waves: number): number
	local profile, boosts = person.profile, person.boosts
	if Pay.onTrain then
		Pay.onTrain(person, waves)
	end
	return Economy.learn(profile, boosts, Economy.trained(profile, boosts, waves))
end

function Pay.seen(profile: Types.Profile, id: string): boolean
	if id == "" or profile.seen[id] then
		return false
	end
	profile.seen[id] = true
	return true
end

function Pay.count(profile: Types.Profile, name: string, by: number?)
	profile.stats[name] = (profile.stats[name] or 0) + (by or 1)
end

-- Torn pages: later levels hold more, and so does the luck of a clan or an ally. A part of a page becomes a chance of
-- a whole one.
function Pay.torn(person: Person, pages: number, level: number): number
	local V = Config.Vessel
	local whole = pages * math.min(V.perLevelMost, 1 + V.perLevel * math.max(0, level - 2)) * (1 + person.boosts.torn)
	local n = math.floor(whole)
	if Pay.rng() < whole - n then
		n += 1
	end
	person.profile.torn += n
	return n
end

-- Gives a book. A double feeds the book level instead. Returns what to show.
function Pay.book(profile: Types.Profile, id: string): { [string]: any }
	local own = profile.books[id]
	local book = Content.book[id]
	if own then
		own.n += 1
		return { kind = "book", id = id, isNew = false, star = 0, feed = Config.Book.feed[book.rarity], levels = Economy.feedBook(profile, book.rarity) }
	end
	profile.books[id] = { n = 1 }
	Pay.seen(profile, id)
	-- a rarer book is always stronger, so it goes straight into your hand
	local held = Content.book[profile.book]
	if not held or Config.Power.rarity[book.rarity] > Config.Power.rarity[held.rarity] then
		profile.book = id
	end
	return { kind = "book", id = id, isNew = true, star = 0 }
end

-- What this player earns in a second, for the pay while they are away.
local function measure(person: Person, ink: number, power: number, now: number)
	local farm = person.profile.farm
	local seconds = math.clamp(now - person.lastClear, 1, 180)
	if person.lastClear > 0 then
		local blend = if farm.ink <= 0 then 1 else math.clamp(seconds / 240, 0.04, 0.5)
		farm.ink += (ink / seconds - farm.ink) * blend
		farm.power += (power / seconds - farm.power) * blend
	end
	person.lastClear = now
end

export type Won = {
	ink: number, power: number, torn: number?, colour: number,
	first: boolean, book: { [string]: any }?,
}

-- Books and torn pages are things for weeks. In a race hundreds of bosses fall in an hour, so those that are no match give
-- less of them, like their loot. The first time one falls it always gives everything.
local function torn(person: Person, info: Rounds.RoundInfo, pages: number): number?
	local n = Pay.torn(person, pages, info.level)
	return if n > 0 then n else nil
end

local function captain(person: Person, info: Rounds.RoundInfo, won: Won)
	local profile = person.profile
	local save = Pay.area(profile, Levels.get(info.level).area.id)
	save.captain += 1
	won.first = info.level > profile.cleared
	profile.cleared = math.max(profile.cleared, info.level)
	Pay.count(profile, "captains")
	local share = if won.first then 1 else Loot.share(person.stats.power, info.recommended)
	if info.level >= 2 then
		won.torn = torn(person, info, Config.Vessel.fromCaptain * share)
	end
	local boss = Content.boss[info.boss or ""]
	if boss and boss.book then
		save.bookPity += share
		if save.bookPity >= Config.Altar.captainBookSure or Pay.rng() < Config.Altar.captainBook * share then
			save.bookPity = 0
			won.book = Pay.book(profile, boss.book)
		end
	end
end

local function wild(person: Person, info: Rounds.RoundInfo, won: Won)
	local profile, id = person.profile, info.beast :: string
	local before = profile.wild[id] or 0
	profile.wild[id] = before + 1
	won.first = before == 0
	won.torn = torn(person, info, if won.first then Config.Vessel.fromWildFirst else Config.Vessel.fromWild * Loot.share(person.stats.power, info.recommended))
	Pay.count(profile, "wild")
end

-- Ink out of a burst small enemy: a small share of what the wave pays.
function Pay.drop(person: Person, info: Rounds.RoundInfo, race: boolean): number
	local share = Config.Fight.swarm.ink * (if race then Config.Race.pay else 1)
	return Pay.ink(person.profile, math.max(1, Economy.roundInk(person.profile, person.boosts, info, 0) * share))
end

-- One won round. bonus = what the run adds, 0 to 1. Changes the save and returns what happened.
function Pay.round(person: Person, info: Rounds.RoundInfo, bonus: number, now: number, race: boolean): Won
	local profile, boosts = person.profile, person.boosts
	local level = Levels.get(info.level)
	local save = Pay.area(profile, level.area.id)
	local share = if race then Config.Race.pay else 1
	local power = Economy.roundPower(profile, boosts, info, bonus) * share
	local ink = Pay.ink(profile, Economy.roundInk(profile, boosts, info, bonus) * share)
	local won: Won = {
		ink = ink, power = math.floor(Economy.learn(profile, boosts, power) + 0.5), torn = nil,
		colour = 0, first = false, book = nil,
	}
	measure(person, ink, power, now)
	profile.waves += 1
	if info.kind ~= "wild" and level.tier == 1 then
		local first = Config.World.colour
		save.colour = math.max(save.colour, math.floor(first + info.index / info.count * (100 - first) + 0.5))
	end
	save.depth = math.max(save.depth, level.tier)
	won.colour = save.colour
	if info.kind == "captain" then
		captain(person, info, won)
	elseif info.kind == "wild" and info.beast then
		wild(person, info, won)
	end
	return won
end

return Pay
