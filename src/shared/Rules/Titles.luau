--!strict
-- What a player can be proud of, as one small whole number: how often they were reborn and their greatest deed.
-- The leaderboards keep it in the same number as the score, so showing it costs no extra request to Roblox.
local Content = require(script.Parent.Parent.Content)
local Fmt = require(script.Parent.Parent.Util.Fmt)
local Economy = require(script.Parent.Economy)

local Titles = {}
Titles.most = 100000 -- every code is smaller than this

-- Saved leaderboards remember the places in these lists, so never change the order. New ones go to the end.
local AREAS = { "chimewick", "paperwood", "kilnDeep", "saltstair", "kiteReach", "mirrorwinter", "sleepingGiant" } -- deeds 1 to 19
local FORGED = { S = 20, SS = 21 }
local DEVIL = 30

-- Devils are a secret: the boards only hint at them and never say the word.
local words: { [number]: string } = { [20] = "Forged an S beast", [21] = "Forged an SS beast", [DEVIL] = "Found the last secret" }
for _, boss in Content.boss do
	local place = table.find(AREAS, boss.area)
	if place and boss.kind == "captain" then
		words[place] = "Beat " .. string.gsub(boss.name, "^The ", "the ")
	end
end

-- The greatest deed in this save: a devil, then a beast of rank SS or S, then the captain of the farthest land.
local function deed(profile: any): number
	local best = 0
	for i, id in AREAS do
		local area = profile.areas[id]
		if area and area.captain > 0 then
			best = i
		end
	end
	for id in profile.beasts do
		local rank = if Content.beast[id] then (Content.beast[id] :: any).rank else nil
		if rank == "DEVIL" then
			best = DEVIL
		elseif rank then
			best = math.max(best, FORGED[rank] or 0)
		end
	end
	return best
end

function Titles.code(profile: any): number
	return math.clamp(math.floor(profile.rebirths), 0, 999) * 100 + deed(profile)
end

-- The title and the deed in words: "Star Knight", "Beat the Kite Duke"
function Titles.read(code: number): (string, string)
	local rebirths = code // 100
	local plain = if rebirths == 0 then "First steps" elseif rebirths == 1 then "Reborn once" else `Reborn {rebirths} times`
	return Economy.rank(rebirths), words[code % 100] or plain
end

-- A score as players read it: "12 h 30 min", "48.2K", or every Robux with Roblox's own sign for them.
function Titles.score(kind: string, value: number): string
	if kind == "donated" then
		return utf8.char(0xE002) .. (if value < 1e6 then Fmt.whole(value) else Fmt.number(value))
	elseif kind ~= "time" then
		return Fmt.number(value)
	end
	local minutes = value // 60
	if minutes < 60 then
		return `{minutes} min`
	end
	return if minutes < 6000 then `{minutes // 60} h {minutes % 60} min` else `{Fmt.number(minutes // 60)} h`
end

return Titles
