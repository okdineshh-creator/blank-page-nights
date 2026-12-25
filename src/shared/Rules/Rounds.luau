--!strict
-- The rounds of a level: who waits behind each barrier, how strong they are and what they pay.
-- A level is the list of its area, from the first wave to the captain. Levels go on without end, see Rules/Levels.
local Config = require(script.Parent.Parent.Config)
local Content = require(script.Parent.Parent.Content)
local Levels = require(script.Parent.Levels)

local Rounds = {}

export type RoundInfo = {
	level: number,
	index: number, -- 1 to count, its place in the level
	count: number,
	kind: string, -- wave mid captain wild
	knights: { [string]: number }?,
	beasts: { [string]: number }?, -- animals that run with them
	boss: string?,
	beast: string?,
	enraged: boolean?, -- the mid boss, once a player meets it for the second time
	recommended: number,
	circle: number, -- which circle of the line it is fought in
}

function Rounds.count(n: number): number
	return #Levels.get(n).area.rounds
end

-- The wild beasts that show themselves in an area. Some live deep and wait for a later tier.
function Rounds.wildIn(area: any, tier: number): { string }
	local out = {}
	for _, id in area.wild do
		local beast = Content.beast[id]
		if beast and tier >= (beast.fromLoop or 1) then
			table.insert(out, id)
		end
	end
	return out
end

-- In every second tier the mid boss makes room for a wild beast.
local function beastInstead(area: any, tier: number): string?
	local list = Rounds.wildIn(area, tier)
	return if tier % 2 == 0 and #list > 0 then list[(tier // 2) % #list + 1] else nil
end

-- The animal that runs with the knights from the second wave on. New players meet the first one after their first mid boss.
local function animals(area: any, level: number, index: number): { [string]: number }?
	local list = Config.Animals[area.id]
	if not list or index < (if level == 1 then 5 else 2) then
		return nil
	end
	return { [list[(index + level) % #list + 1]] = 1 }
end

-- Three digits are enough for the sign on a barrier.
local function nice(x: number): number
	local size = 10 ^ math.max(0, math.floor(math.log10(x)) - 2)
	return math.floor(x / size + 0.5) * size
end

-- The recommended power. Level 1 has its own list, every other level climbs evenly to where the next one begins.
local function asked(level: Levels.Level, index: number): number
	local S = Config.Steps
	return nice(level.base * (if level.n == 1 then S.first[index] else (level.next / level.base) ^ S.rise[index]))
end

function Rounds.get(n: number, index: number): RoundInfo
	local level = Levels.get(n)
	local area = level.area
	index = math.clamp(math.floor(index), 1, #area.rounds)
	local round = area.rounds[index]
	local info: RoundInfo = {
		level = level.n, index = index, count = #area.rounds, kind = round.kind, knights = round.knights, boss = round.boss,
		recommended = asked(level, index),
		circle = index,
	}
	if round.kind == "wave" then
		info.beasts = animals(area, level.n, index)
	elseif round.kind == "mid" then
		local beast = beastInstead(area, level.tier)
		if beast then
			info.kind, info.boss, info.beast = "wild", nil, beast
		else
			info.enraged = level.tier > 1 or nil
		end
	end
	return info
end

-- A wild beast in the place of the mid boss.
function Rounds.wild(n: number, beast: string): RoundInfo
	local rounds = Levels.get(n).area.rounds
	local index = #rounds
	for i, round in rounds do
		if round.kind == "mid" then
			index = i
		end
	end
	local info = Rounds.get(n, index)
	info.kind, info.boss, info.beast, info.enraged = "wild", nil, beast, nil
	info.recommended = nice(info.recommended * Config.Steps.wild)
	return info
end

function Rounds.unbeaten(profile: any, n: number): string?
	local level = Levels.get(n)
	for _, id in Rounds.wildIn(level.area, level.tier) do
		if (profile.wild[id] or 0) == 0 then
			return id
		end
	end
	return nil
end

-- What this player meets there: in a level they have beaten, a wild beast that they have never beaten takes the place of the
-- mid boss.
function Rounds.meet(profile: any, n: number, index: number): RoundInfo
	local info = Rounds.get(n, index)
	local beast = if info.kind == "mid" and n <= profile.cleared then Rounds.unbeaten(profile, n) else nil
	return if beast then Rounds.wild(n, beast) else info
end

-- A wave of few enemies is still a fight: so many times as hard each of them hits, and so many times as big it is.
function Rounds.few(count: number): (number, number)
	local few = Config.Fight.few
	return math.clamp(few.of / count, 1, few.most), 1 + few.size * math.max(0, few.of - count)
end

-- How many plain waves a round is worth.
function Rounds.worth(info: { kind: string }): number
	return (Config.Pay :: any)[info.kind] or 1
end

-- Seconds the fight should last when power equals recommended.
function Rounds.seconds(info: { kind: string }): number
	return (Config.Fight :: any)[info.kind]
end

function Rounds.word(info: RoundInfo): string
	return if info.kind == "wave" then `Wave {info.index}` else "Boss"
end

return Rounds
