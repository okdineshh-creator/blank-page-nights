--!strict
-- The rounds of a level: who waits behind each wall, how strong they are and what they pay.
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
	boss: string?,
	beast: string?,
	enraged: boolean?, -- the mid boss on its second visit
	recommended: number,
	circle: number, -- which of the four circles it is fought in
}

local function short(area: any): boolean
	return #area.rounds <= 6
end

local function stepsFor(area: any): { number }
	return if short(area) then Config.Steps.short else Config.Steps.long
end

function Rounds.count(n: any): number
	n = if type(n) == "table" then n.order else n -- the old map screen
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

-- From the second tier on, the last mid boss makes room for a wild beast.
local function beastInstead(area: any, tier: number, index: number): string?
	local list = Rounds.wildIn(area, tier)
	if tier < 2 or #list == 0 then
		return nil
	end
	for i = index + 1, #area.rounds do
		if area.rounds[i].kind == "mid" then
			return nil
		end
	end
	return list[tier % #list + 1]
end

function Rounds.get(n: any, index: number): RoundInfo
	n = if type(n) == "table" then n.order else n -- the old map screen
	local level = Levels.get(n)
	local area = level.area
	index = math.clamp(math.floor(index), 1, #area.rounds)
	local round = area.rounds[index]
	local info: RoundInfo = {
		level = level.n, index = index, count = #area.rounds, kind = round.kind, knights = round.knights, boss = round.boss,
		recommended = math.floor(level.base * stepsFor(area)[index] + 0.5),
		circle = (if short(area) then Config.Path.short else Config.Path.long)[index],
	}
	if round.kind == "mid" then
		local beast = beastInstead(area, level.tier, index)
		if beast then
			info.kind, info.boss, info.beast = "wild", nil, beast
		else
			for i = 1, index - 1 do
				info.enraged = info.enraged or area.rounds[i].kind == "mid"
			end
		end
	end
	return info
end

-- The extra fight after a captain, while a wild beast that lives here has never been beaten.
function Rounds.wild(n: number, beast: string): RoundInfo
	local last = Rounds.get(n, Rounds.count(n))
	last.kind, last.boss, last.beast, last.enraged = "wild", nil, beast, nil
	last.recommended = math.floor(last.recommended * Config.Steps.wild + 0.5)
	return last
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

-- How many plain waves a round is worth.
function Rounds.worth(info: { kind: string }): number
	return (Config.Pay :: any)[info.kind] or 1
end

-- Seconds the fight should last when power equals recommended.
function Rounds.seconds(info: { kind: string }): number
	return (Config.Fight :: any)[info.kind]
end

-- For the old map screen, goes when the new one is in.
function Rounds.barrier(area: any): RoundInfo
	return Rounds.get(area.order, 1)
end

function Rounds.word(info: RoundInfo): string
	return if info.kind == "wave" then `Wave {info.index}` else "Boss"
end

return Rounds
