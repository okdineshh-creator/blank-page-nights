--!strict
-- Levels: 1, 2, 3 and on without end. The open areas come one after another; after the last one they start again
-- as a stronger version, called a tier. Every rebirth opens six more levels.
local Config = require(script.Parent.Parent.Config)
local Content = require(script.Parent.Parent.Content)
local Types = require(script.Parent.Parent.Types)

export type Level = {
	n: number, -- 1, 2, 3... without end
	area: Types.Area,
	tier: number, -- 1 on the first way through the areas, 2 on the second...
	place: number, -- 1 to the number of areas
	base: number, -- recommended power of its first wave
	next: number, -- and of the first wave of the level after it
}

local ROMAN = { "", " II", " III", " IV", " V", " VI", " VII", " VIII", " IX", " X" }

local Levels = {}

local function whole(n: number): number
	return math.max(1, math.floor(n))
end

local function asks(n: number): number
	local L = Config.Level
	return math.min(1e280, L.asks[math.min(n, #L.asks)] * L.later ^ math.max(0, n - #L.asks))
end

function Levels.get(n: number): Level
	n = whole(n)
	local areas = Content.openAreas
	local place = (n - 1) % #areas + 1
	return { n = n, area = areas[place], tier = (n - 1) // #areas + 1, place = place, base = asks(n), next = asks(n + 1) }
end

-- "Kiln Deep", "Kiln Deep II", and from the eleventh time on "Kiln Deep 11"
function Levels.name(n: number): string
	local level = Levels.get(n)
	return level.area.name .. (ROMAN[level.tier] or ` {level.tier}`)
end

-- The last level a player can reach before the next rebirth.
function Levels.cap(rebirths: number): number
	return Config.Level.rebirth * whole(rebirths + 1)
end

-- The highest level this player may enter.
function Levels.top(profile: any): number
	return math.min((profile.cleared or 0) + 1, Levels.cap(profile.rebirths or 0))
end

-- The highest open level whose first wave asks for no more than this power.
function Levels.fair(profile: any, power: number): number
	local best = 1
	for n = Levels.top(profile), 1, -1 do
		if Levels.get(n).base <= power then
			best = n
			break
		end
	end
	return best
end

-- The highest open level in an area, or nil.
function Levels.of(profile: any, areaId: string): number?
	for n = Levels.top(profile), math.max(1, Levels.top(profile) - #Content.openAreas + 1), -1 do
		if Levels.get(n).area.id == areaId then
			return n
		end
	end
	return nil
end

return Levels
