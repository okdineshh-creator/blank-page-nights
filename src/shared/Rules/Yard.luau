--!strict
-- Power Level Grinding: its stations, what opens them, what they pay, and how a beast grows by training.
-- Pure sums. The server pays with them and the phone shows them, so both always say the same number.
--
-- Every level has eight stations of its own: four free ones in front, and on the step behind them three for Robux and one
-- very special one. The place shows three levels at once, and of those only what the player has reached: a new player sees
-- eight stations. One that is bought for a level stays forever.
local Config = require(script.Parent.Parent.Config)
local Content = require(script.Parent.Parent.Content)
local Theme = require(script.Parent.Parent.Theme)
local Boosts = require(script.Parent.Boosts)
local Economy = require(script.Parent.Economy)
local Levels = require(script.Parent.Levels)
local Power = require(script.Parent.Power)
local Rounds = require(script.Parent.Rounds)

-- what stands on a station and gets hit
export type Target = {
	id: string, name: string,
	every: number, big: number, -- every so many hits, one counts as much as `big` hits
	beat: number, -- seconds between two hits
}
export type Station = {
	id: string, -- L3S2 = the second free one of level 3, L3R1 = its first for Robux, L3P = its golden one, R2 = of rebirth 2
	spot: string, -- the part in the world's Spots folder. Its front is where the beast stands
	kind: string, -- free robux10 robux20 robux30 premium rebirth
	level: number, rebirth: number, -- where it belongs. The other one is 0
	times: number, -- the number on its sign: 40x pays exactly twice as much as 20x
	target: Target,
	price: number?, item: string?, -- Robux, and its row in Content/Shop
	owned: boolean, open: boolean,
	need: string, -- what opens it, "" when it is open
}

local Yard = {}

Yard.levels = 3 -- levels the place shows at once
Yard.free = 4
Yard.each = 8 -- stations of a level
Yard.across = 4 -- and of one step: a level has two of them
Yard.steps = Yard.levels * Yard.each / Yard.across
Yard.ends = { 20, 100, 500, 2000, 8000, 25000, 50000 } -- the best free station of the first levels. After them they grow like the levels
Yard.paid = { -- what Robux buys for one level: so many times its best free station
	{ kind = "robux10", item = "station10", price = 10, by = 2, target = "iron" },
	{ kind = "robux20", item = "station20", price = 20, by = 3, target = "silver" },
	{ kind = "robux30", item = "station30", price = 30, by = 4, target = "ruby" },
	{ kind = "premium", item = "station59", price = 59, by = 5, target = "golden" },
}
Yard.unit = 1.5 -- the power 1x pays in a second while nobody strikes
Yard.reach = 8 -- studs from the middle of a station to its target
Yard.reborn = 4 -- places for the stations of rebirths, on the top

-- Strike in time: a ring closes around the target. A strike when it meets the stone warms the training up, and warm
-- training pays up to `most` times as much. Alone the beast trains on, slowly.
Yard.heat = {
	steps = 8, most = 3,
	perfect = 0.12, good = 0.26, -- seconds beside the right moment
	up = { perfect = 2, good = 1, miss = -2 } :: { [string]: number }, -- steps
	rest = 2, -- rings a player may let pass. Then it cools down, one step with every ring
}

-- Whoever trains so many seconds without a break gets an aura, in four steps. It looks strong and gives nothing.
Yard.aura = { 60, 120, 180, 270 }
Yard.auraRest = 6 -- seconds they may be away from their station before it is gone

Yard.bookShare = 0.5 -- the grimoire trains alone while a player has no beast
Yard.helpers = { 2, 8 } -- at these rebirths one more of your beasts joins the training by itself
Yard.helper = 0.1 -- what each of them adds to the pay. They all learn
Yard.friend, Yard.friends = 0.03, 10 -- each other player who trains adds this much, up to so many
Yard.point = 0.7 -- training points a beast earns in a second
Yard.step = 25 -- points for the first training level. Every level asks for as much more
Yard.perLevel = 0.03 -- what one training level adds to a beast's strength
Yard.away = 0.25 -- a beast goes on training at this pace while its player is away

local targets: { [string]: Target } = {
	post = { id = "post", name = "War Post", every = 10, big = 3, beat = 1.3 },
	bell = { id = "bell", name = "Watch Bell", every = 8, big = 8, beat = 1.3 },
	flock = { id = "flock", name = "Paper Flock", every = 12, big = 4, beat = 0.9 },
	golem = { id = "golem", name = "Stone Golem", every = 20, big = 20, beat = 1.2 },
	iron = { id = "iron", name = "Iron Heart", every = 10, big = 6, beat = 1.1 },
	silver = { id = "silver", name = "Silver Heart", every = 10, big = 8, beat = 1 },
	ruby = { id = "ruby", name = "Ruby Heart", every = 9, big = 9, beat = 1 },
	golden = { id = "golden", name = "Golden Heart", every = 7, big = 10, beat = 0.9 },
	stars = { id = "stars", name = "Falling Stars", every = 9, big = 6, beat = 1.5 },
	giant = { id = "giant", name = "Giant's Foot", every = 6, big = 5, beat = 2.6 },
	quill = { id = "quill", name = "Broken Quill", every = 10, big = 10, beat = 1.1 },
}
Yard.targets = targets
local FREE = { "post", "bell", "flock", "golem" }
local REBORN = { "stars", "giant", "quill" }

-- ───────────── stations ─────────────

-- Two leading digits are enough for a sign.
local function nice(x: number): number
	local size = 10 ^ math.max(0, math.floor(math.log10(x)) - 1)
	return math.floor(x / size + 0.5) * size
end

-- What the best free station of a level multiplies by. Far up it grows as slowly as the pay of the waves does.
function Yard.top(level: number): number
	local ends = Yard.ends
	return nice(Economy.far(level) * (if level <= #ends then ends[math.max(1, level)] else ends[#ends] * Config.Level.later ^ (level - #ends)))
end

local function freeTimes(level: number, k: number): number
	local before = if level > 1 then Yard.top(level - 1) else 0
	return nice(before + (Yard.top(level) - before) * k / Yard.free)
end

-- The levels that stand there now: 1 to 3, then 4 to 6... Returns the one before the first.
function Yard.round(view: any): number
	return (Levels.top(view) - 1) // Yard.levels * Yard.levels
end

-- Waves of a level that have to be won for its k-th free station.
local function waves(level: number, k: number): number
	return math.ceil(Rounds.count(level) * (k - 1) / Yard.free)
end

local function won(view: any, level: number): number
	local yard = view.yard
	return if level < Levels.top(view) or level <= view.cleared then math.huge elseif yard.level == level then yard.waves or 0 else 0
end

local function levelStation(view: any, level: number, k: number): Station
	local place = (level - 1) % Yard.levels * Yard.each + k
	local reached = level <= Levels.top(view)
	local s: Station = {
		id = "", spot = string.format("Station%02d", place), kind = "free", level = level, rebirth = 0, times = 0, target = targets.post,
		price = nil, item = nil, owned = false, open = false, need = if reached then "" else `Level {level}`,
	}
	local paid = Yard.paid[k - Yard.free]
	if paid then
		s.id = if paid.kind == "premium" then `L{level}P` else `L{level}R{k - Yard.free}`
		s.kind, s.item, s.price, s.target = paid.kind, paid.item, paid.price, targets[paid.target]
		s.times = Yard.top(level) * paid.by
		s.owned = view.yard.own ~= nil and view.yard.own[s.id] == true
		s.open = reached and s.owned
		s.need = if s.open or s.need ~= "" then s.need else `{paid.price} Robux`
	else
		s.id, s.times, s.target = `L{level}S{k}`, freeTimes(level, k), targets[FREE[k]]
		s.open = reached and won(view, level) >= waves(level, k)
		s.need = if s.open or s.need ~= "" then s.need else `Win wave {waves(level, k)}`
	end
	return s
end

-- A rebirth's own station is stronger than all free ones of the first new level, so the lost power is back soon.
local function rebirthStation(view: any, rebirth: number, place: number): Station
	local open = view.rebirths >= rebirth
	return {
		id = `R{rebirth}`, spot = `StationR{place}`, kind = "rebirth", level = 0, rebirth = rebirth, times = Yard.top(rebirth * Config.Level.rebirth + 2),
		target = targets[REBORN[(rebirth - 1) % #REBORN + 1]], price = nil, item = nil, owned = false, open = open, need = if open then "" else `Rebirth {rebirth}`,
	}
end

-- One station by its name, or nil if there is no such thing. view = a save or what the phone knows.
function Yard.get(view: any, id: string): Station?
	local level, kind, k = string.match(id, "^L(%d+)([SRP])(%d*)$")
	local n, i = tonumber(level or ""), tonumber(k or "")
	if n and n >= 1 and n < 1e6 then
		if kind == "P" and k == "" then
			return levelStation(view, n, Yard.each)
		elseif kind == "S" and i and i >= 1 and i <= Yard.free then
			return levelStation(view, n, i)
		elseif kind == "R" and i and i >= 1 and i < #Yard.paid then
			return levelStation(view, n, Yard.free + i)
		end
		return nil
	end
	local rebirth = tonumber(string.match(id, "^R(%d+)$") or "")
	if rebirth and rebirth >= 1 and rebirth < 1e6 then
		-- four of them stand there at once. One from long ago shares the first place
		return rebirthStation(view, rebirth, math.clamp(rebirth - math.max(1, view.rebirths) + 1, 1, Yard.reborn))
	end
	return nil
end

-- Does it stand there for this player? What belongs to later levels and rebirths is not even hinted at.
function Yard.seen(view: any, s: Station): boolean
	return if s.kind == "rebirth" then s.open else s.level <= Levels.top(view)
end

-- The station a place in the world stands for. round = the level before the first one shown, the newest ones without it.
function Yard.at(view: any, spot: string, round: number?): Station?
	local place = tonumber(string.match(spot, "^Station(%d+)$") or "")
	if place and place >= 1 and place <= Yard.levels * Yard.each then
		return levelStation(view, (round or Yard.round(view)) + (place - 1) // Yard.each + 1, (place - 1) % Yard.each + 1)
	end
	local side = tonumber(string.match(spot, "^StationR(%d)$") or "")
	return if side and side >= 1 and side <= Yard.reborn then rebirthStation(view, math.max(1, view.rebirths) + side - 1, side) else nil
end

-- All of them, in the order in which they stand: the levels with eight each, then those of the rebirths.
function Yard.stations(view: any, round: number?): { Station }
	local out: { Station } = {}
	for place = 1, Yard.levels * Yard.each do
		out[place] = Yard.at(view, string.format("Station%02d", place), round) :: Station
	end
	for side = 1, Yard.reborn do
		table.insert(out, Yard.at(view, `StationR{side}`, round) :: Station)
	end
	return out
end

-- The strongest station that is open, bought ones too.
function Yard.best(view: any): Station
	local level = Levels.top(view)
	local best = levelStation(view, level, 1)
	local function look(s: Station)
		if s.open and s.times > best.times then
			best = s
		end
	end
	for k = 2, Yard.each do
		look(levelStation(view, level, k))
	end
	for n = math.max(1, level - 4), level - 1 do -- five times as strong as the free ones: worth more than those of four levels later
		look(levelStation(view, n, Yard.free))
		for k = Yard.free + 1, Yard.each do
			look(levelStation(view, n, k))
		end
	end
	if view.rebirths >= 1 then
		look(rebirthStation(view, view.rebirths, 1))
	end
	return best
end

-- ───────────── buying one ─────────────

-- The payment window knows only the price, so the level is written down first. Returns the row in Content/Shop.
function Yard.want(profile: any, id: string): string?
	local s = Yard.get(profile, id)
	if not s or not s.item or s.owned or s.level > Levels.top(profile) then
		return nil
	end
	profile.yard.wants[s.item] = s.level
	return s.item
end

-- A payment came in. It goes to the level the player asked for. Is that one theirs already, it goes to their highest
-- level without one, so that nobody ever pays for nothing.
function Yard.give(profile: any, item: string): Station?
	local level = Levels.top(profile)
	local function of(n: number): Station
		for k, paid in Yard.paid do
			if paid.item == item then
				return levelStation(profile, n, Yard.free + k)
			end
		end
		error(`{item} is not a station`)
	end
	local s = of(profile.yard.wants[item] or level)
	if s.owned then
		s = of(level)
		while s.owned and s.level > 1 do
			s = of(s.level - 1)
		end
		while s.owned do
			level += 1
			s = of(level)
		end
	end
	profile.yard.own[s.id] = true
	profile.yard.wants[item] = nil
	return Yard.get(profile, s.id)
end

-- ───────────── who trains ─────────────

local function rank(id: string, owned: any): number
	return (Theme.Rarity :: any)[Content.beast[id].rarity].order * 1e12 + math.min(owned.train or 0, 1e11)
end

-- The chosen beast first, then its helpers: the player's best other beasts. {} = the grimoire trains alone.
function Yard.team(profile: any, lead: string): { string }
	local team = if profile.beasts[lead] and Content.beast[lead] then { lead } else {}
	if #team == 0 then
		return team
	end
	local others = {}
	for id in profile.beasts do
		if id ~= lead and Content.beast[id] then
			table.insert(others, id)
		end
	end
	table.sort(others, function(a, b)
		local x, y = rank(a, profile.beasts[a]), rank(b, profile.beasts[b])
		return if x == y then a < b else x > y
	end)
	for i, at in Yard.helpers do
		if profile.rebirths >= at and others[i] then
			table.insert(team, others[i])
		end
	end
	return team
end

-- ───────────── what it pays ─────────────

function Yard.together(trainers: number): number
	return 1 + Yard.friend * math.clamp(trainers - 1, 0, Yard.friends)
end

-- The power so many seconds at a station with this number are worth, with everything that makes power grow faster.
-- beasts = how many train, 0 = the grimoire alone. Whoever is weaker than their level, as after a rebirth, hits softer.
function Yard.pay(profile: any, boosts: Boosts.Boosts, times: number, beasts: number, seconds: number): number
	local team = if beasts == 0 then Yard.bookShare else 1 + Yard.helper * (beasts - 1)
	local strong = math.min(1, Power.steady(profile, boosts) / Levels.get(Levels.top(profile)).base) ^ 0.5
	local faster = Economy.gain(boosts) * Economy.again(profile)
	return Yard.unit * times * team * strong * seconds * faster
end

-- What the warmth of the striking multiplies the pay by. heat = 0 to Yard.heat.steps
function Yard.warm(heat: number): number
	return 1 + (Yard.heat.most - 1) * heat / Yard.heat.steps
end

-- How far the aura has come after so many seconds: 0 to 4.
function Yard.auraOf(seconds: number): number
	local n = 0
	for i, at in Yard.aura do
		n = if seconds >= at then i else n
	end
	return n
end

-- How wild the numbers of a station look, 1 to 8: its place in its level, so those for Robux are the wildest.
function Yard.wild(s: Station): number
	return if s.kind == "rebirth" then Yard.free + 2 else ((tonumber(string.match(s.spot, "%d+$")) or 1) - 1) % Yard.each + 1
end

-- Seconds between two rings. Fast targets get one for every second blow.
function Yard.pulse(target: Target): number
	return if target.beat < 1.5 then target.beat * 2 else target.beat
end

-- How good a strike at this server time is: "perfect", "good" or "miss", and the number of the ring it belongs to.
function Yard.grade(target: Target, now: number): (string, number)
	local pulse = Yard.pulse(target)
	local ring = math.floor(now / pulse + 0.5)
	local off = math.abs(now - ring * pulse)
	return if off <= Yard.heat.perfect then "perfect" elseif off <= Yard.heat.good then "good" else "miss", ring
end

-- Power a minute at a station while its player does nothing and nobody else trains. beastId "" = the beast at the player's side.
function Yard.rate(view: any, id: string, beastId: string): number
	local s = Yard.get(view, id)
	return if s then Yard.pay(view, view.boosts, s.times, #Yard.team(view, if beastId ~= "" then beastId else view.beast), 60) * view.boosts.timesPower else 0
end

-- Has a beast, and no beast of this player ever trained: time to see the place. The gold line leads there.
function Yard.unseen(profile: any): boolean
	if profile.yard.target ~= "" or not next(profile.beasts) then
		return false
	end
	for _, owned in profile.beasts do
		if (owned.train or 0) > 0 then
			return false
		end
	end
	return true
end

-- ───────────── how a beast grows ─────────────

local function pointsFor(level: number): number
	return Yard.step * level * (level + 1) / 2
end

-- owned = profile.beasts[id]. Returns the training level, the points inside it, and the points the next one asks for.
function Yard.beastLevel(owned: any): (number, number, number)
	local points = owned.train or 0
	local level = math.floor((math.sqrt(1 + 8 * points / Yard.step) - 1) / 2)
	return level, points - pointsFor(level), Yard.step * (level + 1)
end

-- What training multiplies this beast's strength by. It stays after a rebirth and has no end.
function Yard.beastTimes(owned: any): number
	return 1 + Yard.perLevel * (Yard.beastLevel(owned))
end

-- ───────────── the save ─────────────

-- target: the station that is used whenever the player is in the lobby, "" = none. beast: who trains, "" = the one at
-- the player's side. marks: perfect strikes so far. own: bought stations. wants: the level a payment is meant for.
-- level and waves: how many waves of the highest level are won.
function Yard.fresh(): { [string]: any }
	return { yard = { target = "", beast = "", marks = 0, own = {}, wants = {}, level = 1, waves = 0 } }
end

local function whole(x: any): number
	return if type(x) == "number" and x >= 0 and x < 1e6 then math.floor(x) else 0
end

function Yard.repair(profile: any)
	local yard = profile.yard
	yard.own = if type(yard.own) == "table" then yard.own else {}
	yard.wants = if type(yard.wants) == "table" then yard.wants else {}
	yard.level, yard.waves = math.max(1, whole(yard.level)), whole(yard.waves)
	local s = if type(yard.target) == "string" then Yard.get(profile, yard.target) else nil
	if not s or not s.open then
		yard.target = ""
	end
	if type(yard.beast) ~= "string" or not profile.beasts[yard.beast] then
		yard.beast = ""
	end
	yard.marks = if type(yard.marks) == "number" and yard.marks >= 0 then yard.marks else 0
	for _, owned in profile.beasts do
		local points = owned.train
		if points ~= nil and (type(points) ~= "number" or points ~= points or points < 0 or points == math.huge) then
			owned.train = 0
		end
	end
end

return Yard
