--!strict
-- Who can come out of the forge, worked out from Content/Devils and Content/Grimoires, so nobody keeps a second list.
--   A beast has a rank from F to SS. It comes with that rank, and one time in three with the next better one.
--   A devil has the rank "DEVIL", stands above them all and brings the grimoire that names it in withBeast.
--   A rank without a beast takes the nearest ones below it.
-- Everyone joins as soon as the look is there (Looks/Beasts), so the chances on screen are always true.
local Ranks = require(script.Parent.Ranks)

type Row = { [string]: number } -- id -> its share of the row
type Beast = { id: string, rank: string }

local Born = {}

Born.DEVIL = "DEVIL" -- no rank like the others: no piece of loot has it, and nothing leads up to it

-- Devil -> the grimoire it brings
Born.books = {} :: { [string]: string }
for _, book in require(script.Parent.Grimoires) :: { any } do
	if book.withBeast then
		Born.books[book.withBeast] = book.id
	end
end

-- How far a beast is from this rank. Those above count only when there is none below.
local function away(beast: Beast, order: number): number
	local home = Ranks.byId[beast.rank].order
	return if home <= order then order - home else home - order + #Ranks.list
end

local function row(list: { Beast }, order: number): Row
	local near = math.huge
	for _, beast in list do
		near = math.min(near, away(beast, order))
	end
	local out: Row = {}
	for _, beast in list do
		local far = away(beast, order)
		if far == near or far == 1 then
			out[beast.id] = if far == 0 then 2 else 1
		end
	end
	return out
end

local function drawn(id: string): boolean
	local looks = script.Parent.Parent:FindFirstChild("Looks")
	local home = looks and looks:FindFirstChild("Beasts")
	return home == nil or home:FindFirstChild(id) ~= nil
end

-- The table for Grind.Beast.born: rank -> who comes with it. The devils stand under "devil".
function Born.from(all: { any }): { [string]: Row }
	local beasts: { Beast }, devils: Row = {}, {}
	for _, one in all do
		if not drawn(one.id) then
			continue
		elseif one.rank == Born.DEVIL then
			devils[one.id] = 1
		else
			table.insert(beasts, one)
		end
	end
	local out: { [string]: Row } = { devil = devils }
	for _, rank in Ranks.list do
		out[rank.id] = row(beasts, rank.order)
	end
	return out
end

return Born
