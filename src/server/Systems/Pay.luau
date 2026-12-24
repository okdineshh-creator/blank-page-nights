--!strict
-- Hands out what a won round is worth: ink, XP, colour, torn pages, books and collection slots.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Economy = require(Shared.Rules.Economy)
local Rounds = require(Shared.Rules.Rounds)
local Types = require(Shared.Types)
local Blank = require(script.Parent.Blank)
local People = require(script.Parent.People)

type Person = People.Person

local Pay = {}
Pay.rng = math.random :: () -> number -- tests put their own dice here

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

-- Torn pages: later areas and deeper loops hold more, and so does the luck of a clan or an ally. A part of a page
-- becomes a chance of a whole one.
function Pay.torn(person: Person, pages: number, area: Types.Area, loop: number): number
	local V = Config.Vessel
	local whole = pages * (1 + V.perArea * math.max(0, area.order - 2) + V.perLoop * (loop - 1)) * (1 + person.boosts.torn)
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

local function measure(person: Person, ink: number, xp: number, now: number)
	local farm = person.profile.farm
	local seconds = math.clamp(now - person.lastClear, 1, 180)
	if person.lastClear > 0 then
		local blend = if farm.ink <= 0 then 1 else math.clamp(seconds / 240, 0.04, 0.5)
		farm.ink += (ink / seconds - farm.ink) * blend
		farm.xp += (xp / seconds - farm.xp) * blend
	end
	person.lastClear = now
end

export type Won = {
	ink: number, xp: number, torn: number?, levels: number, colour: number, counted: boolean,
	first: boolean, book: { [string]: any }?,
}

-- One won round. Changes the profile and returns what happened.
function Pay.round(person: Person, area: Types.Area, info: Rounds.RoundInfo, now: number): Won
	local profile = person.profile
	local save = Pay.area(profile, area.id)
	local baseXp, baseInk = Rounds.pay(area, info)
	local ink = Pay.ink(profile, baseInk * Economy.inkMultiplier(profile, person.boosts))
	local xp = math.floor(baseXp * Economy.xpMultiplier(person.boosts) + 0.5)
	local levels = Economy.addXp(profile, xp)
	local won: Won = { ink = ink, xp = xp, torn = nil, levels = levels, colour = save.colour, counted = false, first = false, book = nil }
	if info.kind ~= "barrier" then
		measure(person, ink, xp, now)
		if info.recommended >= person.steady * Config.Pay.countShare then
			profile.waves += 1
			won.counted = true
		end
	end
	if info.kind ~= "wild" and info.kind ~= "barrier" and info.loop == 1 then
		save.colour = math.max(save.colour, math.floor(info.index / Rounds.count(area) * 100 + 0.5))
	end
	won.colour = save.colour
	save.depth = math.max(save.depth, info.loop)
	if info.kind == "captain" then
		save.captain += 1
		won.first = save.captain == 1
		Pay.count(profile, "captains")
		if area.order >= 2 then
			won.torn = Pay.torn(person, Config.Vessel.fromCaptain, area, info.loop)
		end
		local boss = Content.boss[info.boss or ""]
		if boss and boss.book then
			save.bookPity += 1
			if save.bookPity >= Config.Altar.captainBookSure or Pay.rng() < Config.Altar.captainBook then
				save.bookPity = 0
				won.book = Pay.book(profile, boss.book)
			end
		end
	elseif info.kind == "wild" and info.beast then
		local before = profile.wild[info.beast] or 0
		profile.wild[info.beast] = before + 1
		won.first = before == 0
		won.torn = Pay.torn(person, if won.first then Config.Vessel.fromWildFirst else Config.Vessel.fromWild, area, info.loop)
		Pay.count(profile, "wild")
	end
	return won
end

-- A lost round pays for the part that was beaten. Returns ink, XP and levels gained.
function Pay.console(person: Person, area: Types.Area, info: Rounds.RoundInfo, share: number): (number, number, number)
	local baseXp, baseInk = Rounds.pay(area, info)
	local part = share * Config.Fight.comfort
	local ink = Pay.ink(person.profile, baseInk * Economy.inkMultiplier(person.profile, person.boosts) * part)
	local xp = math.floor(baseXp * Economy.xpMultiplier(person.boosts) * part + 0.5)
	return ink, xp, Economy.addXp(person.profile, xp)
end

return Pay
