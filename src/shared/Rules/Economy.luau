--!strict
-- XP, ink, prices, book levels, offline pay and rebirth. Pure sums, no Roblox calls.
local Config = require(script.Parent.Parent.Config)
local Content = require(script.Parent.Parent.Content)
local Boosts = require(script.Parent.Boosts)
local Rounds = require(script.Parent.Rounds)

local Economy = {}

function Economy.xpNeed(level: number, rebirths: number): number
	local L = Config.Level
	return math.floor(L.xpFirst * L.xpGrowth ^ (level - 1) * (1 + rebirths / L.rebirthEase) ^ L.rebirthClimb + 0.5)
end

-- Adds XP and returns how many levels were gained.
function Economy.addXp(profile: any, amount: number): number
	profile.xp += amount
	local gained = 0
	while profile.level < Config.Level.max do
		local need = Economy.xpNeed(profile.level, profile.rebirths)
		if profile.xp < need then
			break
		end
		profile.xp -= need
		profile.level += 1
		gained += 1
	end
	return gained
end

function Economy.inkMultiplier(profile: any, boosts: Boosts.Boosts): number
	return (1 + profile.rebirths * Config.Rebirth.inkPer) * (1 + boosts.ink) * boosts.timesInk
end

function Economy.xpMultiplier(boosts: Boosts.Boosts): number
	return (1 + boosts.xp) * boosts.timesXp
end

function Economy.bestArea(profile: any): any
	local best = Content.areas[1]
	for _, area in Content.openAreas do
		local save = profile.areas[area.id]
		if save and save.open then
			best = area
		end
	end
	return best
end

-- One altar roll always costs the same effort: a few waves in your best area.
function Economy.rollPrice(profile: any): number
	local _, ink = Rounds.wavePay(Economy.bestArea(profile))
	return math.floor(Config.Altar.waves * ink * (1 + profile.rebirths * Config.Rebirth.inkPer) + 0.5)
end

function Economy.bookPrice(level: number): number
	return math.floor(Config.Book.price * Config.Book.priceGrowth ^ (level - 1) + 0.5)
end

function Economy.feedNeed(level: number): number
	local B = Config.Book
	return math.floor(B.feedNeed * level * B.feedGrowth ^ math.max(0, level - B.feedSteep) + 0.5)
end

-- A double feeds the book bar. Returns levels gained.
function Economy.feedBook(profile: any, rarity: string): number
	local gained = 0
	profile.bookFeed += Config.Book.feed[rarity]
	while profile.bookLevel < Config.Book.maxLevel and profile.bookFeed >= Economy.feedNeed(profile.bookLevel) do
		profile.bookFeed -= Economy.feedNeed(profile.bookLevel)
		profile.bookLevel += 1
		gained += 1
	end
	return gained
end

function Economy.canRebirth(profile: any): boolean
	return profile.level >= Config.Level.rebirth
end

function Economy.rebirth(profile: any)
	profile.rebirths += 1
	profile.level = if Boosts.perk(profile, "headStart") then Config.Rebirth.headStart else 1
	profile.xp = 0
	profile.ink = 0
end

-- seconds away -> ink and XP. farm holds the pay per second measured while playing.
function Economy.offline(profile: any, seconds: number): (number, number, number)
	local hours = if Boosts.perk(profile, "longSleep") then Config.Offline.longHours else Config.Offline.hours
	local share = Config.Offline.share * (if Boosts.perk(profile, "deepSleep") then 2 else 1)
	local counted = math.clamp(seconds, 0, hours * 3600)
	if seconds < Config.Offline.minSeconds then
		return 0, 0, 0
	end
	return math.floor(profile.farm.ink * counted * share), math.floor(profile.farm.xp * counted * share), counted
end

function Economy.rank(rebirths: number): string
	local name = Config.Ranks[1].name
	for _, rank in Config.Ranks do
		if rebirths >= rank.rebirths then
			name = rank.name
		end
	end
	return name
end

return Economy
