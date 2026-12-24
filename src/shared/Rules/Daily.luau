--!strict
-- The 28 nights: one gift a day. A missed day loses nothing, the next gift simply waits.
-- Pure sums that the server pays with and the screen shows, so the card and the gift always say the same.
local Config = require(script.Parent.Parent.Config)
local Grind = require(script.Parent.Parent.Content.Grind)
local Nights = require(script.Parent.Parent.Content.Daily)
local Ranks = require(script.Parent.Parent.Content.Ranks)
local Economy = require(script.Parent.Economy)
local Levels = require(script.Parent.Levels)
local Loot = require(script.Parent.Loot)

export type Gift = {
	night: number, -- 1 to 28
	ink: number,
	emblems: number, piece: string, pieces: number, -- so many emblems, made of so many pieces of this loot
	look: string?,
}

local DAY = 86400
local EMBLEM = Grind.Beast.pieces // Grind.Forge.sockets -- pieces in one emblem

local Daily = {}
Daily.count = #Nights.nights

-- The number of the day, the same one everywhere in the world, and the seconds until the next begins.
function Daily.today(now: number): number
	return now // DAY
end

function Daily.left(now: number): number
	return DAY - now % DAY
end

-- ───────────────────────── the save ─────────────────────────

-- n = gifts taken so far, last = the day of the last one, look = what the player wears, "" = nothing
function Daily.fresh(): { [string]: any }
	return { daily = { n = 0, last = 0, look = "" } }
end

local function whole(value: any, high: number): number
	return if type(value) == "number" and value == value then math.floor(math.clamp(value, 0, high)) else 0
end

function Daily.repair(profile: any)
	local old = profile.daily
	profile.daily = { n = whole(old.n, 1e6), last = whole(old.last, 1e9), look = "" }
	if Daily.owns(profile, old.look) then
		profile.daily.look = old.look
	end
end

-- ───────────────────────── the gifts ─────────────────────────

-- Nothing before the first run and the first beast: until then the game itself is the gift.
function Daily.open(profile: any): boolean
	return profile.waves > 0 and profile.forges > 0
end

function Daily.ready(profile: any, today: number): boolean
	return Daily.open(profile) and today > profile.daily.last
end

-- What the gift with this number holds for this player now. 29 is the first night again.
function Daily.gift(profile: any, n: number): Gift
	local night = (n - 1) % Daily.count + 1
	local row = Nights.nights[night]
	local new = n <= Daily.count
	local emblems = row.emblems + (if row.look and not new then Nights.instead else 0)
	local level = Levels.top(profile)
	local usual = Loot.range(level)
	return {
		night = night,
		ink = math.floor(row.waves * Economy.waveInk(profile) * (1 + profile.rebirths * Config.Rebirth.inkPer) + 0.5),
		emblems = emblems,
		piece = Loot.piece(Ranks.byId[usual].order + row.up, level),
		pieces = emblems * EMBLEM,
		look = if new then row.look else nil,
	}
end

-- Has this look been won?
function Daily.owns(profile: any, look: any): boolean
	for night, row in Nights.nights do
		if row.look and row.look == look then
			return profile.daily.n >= night
		end
	end
	return false
end

return Daily
