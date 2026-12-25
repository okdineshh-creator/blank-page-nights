--!strict
-- Pay, prices, book levels, time away and rebirth. Pure sums, no Roblox calls, so the screens show what the server does.
local Config = require(script.Parent.Parent.Config)
local Boosts = require(script.Parent.Boosts)
local Levels = require(script.Parent.Levels)
local Power = require(script.Parent.Power)
local Rounds = require(script.Parent.Rounds)

local Economy = {}
Economy.pace = Config.Pay.pace -- waves worth of pay a fighting player wins per second

-- ───────────────────────── power ─────────────────────────

-- Everything that makes power grow faster, for fights, training and gifts alike.
function Economy.gain(boosts: Boosts.Boosts): number
	return (1 + boosts.gain) * boosts.timesGain
end

-- After a rebirth fights and training bring the old power back in a fraction of the time. New power is won at the usual pace.
function Economy.again(profile: any): number
	return if profile.might < profile.back then Config.Pay.back * (1 + profile.rebirths) ^ Config.Pay.born else 1
end

-- How much of the usual pay is left on level n: less and less, but never nothing. The climb has no end, and numbers that
-- farm day and night for months still fit into a save. Waves and training stations both use this.
function Economy.far(n: number): number
	local P = Config.Pay
	return math.min(1, P.far / n) * math.min(1, P.deep / n) ^ 1.5 * math.min(1, P.last / n) ^ 4
end

-- The share of its recommended power that a wave of level n pays.
local function share(n: number): number
	return Config.Pay.power * Economy.far(n)
end

-- The power a won round is worth. bonus = the run bonus, 0 to 1
function Economy.roundPower(profile: any, boosts: Boosts.Boosts, info: Rounds.RoundInfo, bonus: number): number
	return share(info.level) * info.recommended * Rounds.worth(info) * Economy.gain(boosts) * Economy.again(profile) * (1 + bonus)
end

-- The power so many won waves would give in the best place for this player: waves as strong as they are, up to the end of
-- their best level.
function Economy.trained(profile: any, boosts: Boosts.Boosts, waves: number): number
	local top = Levels.top(profile)
	return share(top) * math.min(Power.steady(profile, boosts), Levels.get(top).next) * waves * Economy.gain(boosts)
end

-- Adds power to the save: the trained part grows by what is left after all multipliers. Returns what the player
-- sees added, not rounded.
function Economy.learn(profile: any, boosts: Boosts.Boosts, power: number): number
	local times = Power.times(profile, boosts)
	if times <= 0 then
		return 0
	end
	profile.might = math.min(1e290, profile.might + power / times)
	return power * boosts.timesPower
end

-- ───────────────────────── ink ─────────────────────────

function Economy.inkMultiplier(profile: any, boosts: Boosts.Boosts): number
	return (1 + profile.rebirths * Config.Rebirth.inkPer) * (1 + boosts.ink) * boosts.timesInk
end

-- Ink of one plain wave on a level, before boosts and rebirths.
function Economy.inkOn(n: number): number
	local P, early = Config.Pay, math.min(n, Config.Level.rebirth) - 1
	return math.min(1e280, P.ink * P.inkEarly ^ early * P.inkLater ^ (n - 1 - early))
end

-- The same for the best open level. Prices are set in these, so they always cost the same effort.
function Economy.waveInk(profile: any): number
	return Economy.inkOn(Levels.top(profile))
end

function Economy.roundInk(profile: any, boosts: Boosts.Boosts, info: Rounds.RoundInfo, bonus: number): number
	return Economy.inkOn(info.level) * Rounds.worth(info) * Economy.inkMultiplier(profile, boosts) * (1 + bonus)
end

-- One altar roll: a few waves in your best level.
function Economy.rollPrice(profile: any): number
	return math.floor(Config.Altar.waves * Economy.waveInk(profile) * (1 + profile.rebirths * Config.Rebirth.inkPer) + 0.5)
end

-- ───────────────────────── book levels ─────────────────────────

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

-- ───────────────────────── rebirth and time away ─────────────────────────

-- The level at which the next rebirth waits: 6, 12, 18...
function Economy.rebirthAt(profile: any): number
	return Levels.cap(profile.rebirths)
end

function Economy.canRebirth(profile: any): boolean
	return Levels.top(profile) >= Economy.rebirthAt(profile)
end

-- Only the power level starts over. Levels, beasts, books, loot and ink stay. With the pass Keep Your Power it stays too.
function Economy.rebirth(profile: any)
	local before = Power.steady(profile)
	profile.rebirths += 1
	if not Boosts.owns(profile, "keepPower") then
		profile.back = math.max(profile.back, before / Power.times(profile))
		profile.might = Config.Power.base * (if Boosts.perk(profile, "headStart") then Config.Rebirth.headStart else 1)
	end
end

-- seconds away -> ink, power, counted seconds. farm holds the pay per second measured while playing. Power never
-- jumps further than the end of the best open level, or half of what you have if you are beyond it.
function Economy.offline(profile: any, boosts: Boosts.Boosts, seconds: number): (number, number, number)
	local hours = if Boosts.perk(profile, "longSleep") then Config.Offline.longHours else Config.Offline.hours
	local share = Config.Offline.share * (if Boosts.perk(profile, "deepSleep") then 2 else 1)
	local counted = math.clamp(seconds, 0, hours * 3600)
	if seconds < Config.Offline.minSeconds then
		return 0, 0, 0
	end
	local steady, top = Power.steady(profile, boosts), Levels.top(profile)
	local room = math.max(steady * 0.5, Rounds.get(top, Rounds.count(top)).recommended - steady)
	return math.floor(profile.farm.ink * counted * share), math.floor(math.min(profile.farm.power * counted * share, room)), counted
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
