--!strict
-- What each round of an area is, how strong it is and what it pays.
-- Rounds count 1, 2, 3... forever. The area's list repeats; each pass is one loop.
local Config = require(script.Parent.Parent.Config)

local Rounds = {}

export type RoundInfo = {
	number: number, -- 1, 2, 3... without end
	index: number, -- place in the area's list
	loop: number, -- 1 on the first pass
	kind: string, -- wave mid captain wild barrier
	knights: { [string]: number }?,
	boss: string?,
	beast: string?,
	enraged: boolean?, -- the mid boss on its second visit in a loop
	recommended: number,
	step: number,
}

local function stepsFor(area: any): { number }
	return if #area.rounds <= 6 then Config.Steps.short else Config.Steps.long
end

function Rounds.count(area: any): number
	return #area.rounds
end

-- wildBeaten: how often each wild beast was beaten, so a first visit can be told apart.
function Rounds.get(area: any, number: number, loopsWild: string?): RoundInfo
	local list, steps = area.rounds, stepsFor(area)
	local n = #list
	local index = (number - 1) % n + 1
	local loop = (number - 1) // n + 1
	local round = list[index]
	local step = if loop == 1
		then steps[index]
		else steps[n] * (0.6 + 0.4 * steps[index] / steps[n]) * Config.Steps.loopHealth ^ (number - n)
	local info: RoundInfo = {
		number = number, index = index, loop = loop, kind = round.kind, knights = round.knights, boss = round.boss,
		step = step, recommended = math.floor(area.base * step + 0.5),
	}
	if round.kind == "mid" then
		local mids, seen = 0, 0
		for i, r in list do
			if r.kind == "mid" then
				mids += 1
				if i <= index then
					seen += 1
				end
			end
		end
		info.enraged = seen > 1
		if loopsWild and loop > 1 and seen == mids then
			info.kind, info.boss, info.beast, info.enraged = "wild", nil, loopsWild, nil
		end
	end
	return info
end

-- The extra fight after a captain when a wild beast here has never been beaten.
function Rounds.wild(area: any, afterNumber: number, beast: string): RoundInfo
	local base = Rounds.get(area, afterNumber)
	local step = base.step * Config.Steps.wild
	return {
		number = afterNumber, index = base.index, loop = base.loop, kind = "wild", beast = beast,
		step = step, recommended = math.floor(area.base * step + 0.5),
	}
end

function Rounds.barrier(area: any): RoundInfo
	local step = stepsFor(area)[1]
	return { number = 0, index = 0, loop = 1, kind = "barrier", step = step, recommended = math.floor(area.base * step + 0.5) }
end

local function worth(info: RoundInfo): number
	local kind = info.kind
	return if kind == "mid" then Config.Pay.mid
		elseif kind == "captain" then Config.Pay.captain
		elseif kind == "wild" then Config.Pay.wild
		elseif kind == "barrier" then Config.Pay.barrier
		else 1
end

local function depth(area: any, info: RoundInfo): number
	local past = math.max(0, info.number - #area.rounds)
	local first = if info.loop == 1 then info.step else stepsFor(area)[#area.rounds]
	return first ^ Config.Pay.stepPower * Config.Steps.loopPay ^ past
end

-- XP and ink of one plain wave in an area: a stronger area pays more.
function Rounds.wavePay(area: any): (number, number)
	local strength = area.base / Config.Power.base
	return Config.Pay.xp * strength ^ Config.Pay.xpPower, Config.Pay.ink * strength ^ Config.Pay.inkPower
end

-- Before boosts and rebirth.
function Rounds.pay(area: any, info: RoundInfo): (number, number)
	local w = worth(info) * depth(area, info)
	local xp, ink = Rounds.wavePay(area)
	return xp * w, ink * w
end

-- Seconds the fight should last when power equals recommended.
function Rounds.seconds(info: RoundInfo): number
	return (Config.Fight :: any)[info.kind]
end

function Rounds.word(info: RoundInfo): string
	return if info.kind == "wave" then `Wave {info.number}` else "Boss"
end

return Rounds
