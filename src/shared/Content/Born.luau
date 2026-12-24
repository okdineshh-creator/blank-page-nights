--!strict
-- Who can come out of the forge, worked out from Content/Devils and Content/Grimoires, so nobody keeps a second list.
--   A devil comes with its own rank, and one time in three one rank better.
--   A great devil is one that a grimoire names in withBeast. It has a row of its own and brings that grimoire.
--   A rank without a devil takes the nearest ones below it.
-- A devil joins as soon as its look is there (Looks/Beasts), so the chances on screen are always true.
local Ranks = require(script.Parent.Ranks)

type Row = { [string]: number } -- devil -> its share of the row
type Devil = { id: string, rank: string }

local Born = {}

-- Great devil -> the grimoire it brings
Born.great = {} :: { [string]: string }
for _, book in require(script.Parent.Grimoires) :: { any } do
	if book.withBeast then
		Born.great[book.withBeast] = book.id
	end
end

-- How far a devil is from this rank. Those above count only when there is none below.
local function away(devil: Devil, order: number): number
	local home = Ranks.byId[devil.rank].order
	return if home <= order then order - home else home - order + #Ranks.list
end

local function row(list: { Devil }, order: number): Row
	local near = math.huge
	for _, devil in list do
		near = math.min(near, away(devil, order))
	end
	local out: Row = {}
	for _, devil in list do
		local far = away(devil, order)
		if far == near or far == 1 then
			out[devil.id] = if far == 0 then 2 else 1
		end
	end
	return out
end

local function drawn(id: string): boolean
	local looks = script.Parent.Parent:FindFirstChild("Looks")
	local home = looks and looks:FindFirstChild("Beasts")
	return home == nil or home:FindFirstChild(id) ~= nil
end

-- The table for Grind.Beast.born: rank -> who comes with it. The great devils stand under "devil".
function Born.from(devils: { any }): { [string]: Row }
	local list: { Devil }, great: Row = {}, {}
	for _, devil in devils do
		if not drawn(devil.id) then
			continue
		elseif Born.great[devil.id] then
			great[devil.id] = 1
		else
			table.insert(list, devil)
		end
	end
	local out: { [string]: Row } = { devil = great }
	for _, rank in Ranks.list do
		out[rank.id] = row(list, rank.order)
	end
	return out
end

return Born
