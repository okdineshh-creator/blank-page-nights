--!strict
-- For looking at the show in Studio without playing for it: every finished beast, knight and book in turn, and
-- ten books at once. Nothing is won and nothing is saved.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Wins = require(script.Parent.Wins)

local LAP = { 3, 1, 4, 2, 5, 6 } -- rarities in this order, so a few presses show the whole range
local FOLDER = { beast = "Beasts", ally = "Knights", book = "Grimoires" }

local Samples = {}
local list: { { Wins.Item } }? = nil
local turn = 0

local function gather(): { { Wins.Item } }
	local looks = Shared:WaitForChild("Looks")
	local ranks: { { Wins.Item } } = { {}, {}, {}, {}, {}, {} }
	for kind, all in { beast = Content.beast, ally = Content.knight, book = Content.book } :: { [string]: { [string]: any } } do
		local home = looks:FindFirstChild(FOLDER[kind])
		for id in all do
			if home and home:FindFirstChild(id) then
				local item: Wins.Item = { kind = kind, id = id, isNew = true, star = 0 }
				local rank = ranks[Wins.read(item).order]
				if rank then
					table.insert(rank, item)
				end
			end
		end
	end
	for _, rank in ranks do
		table.sort(rank, function(a: Wins.Item, b: Wins.Item): boolean
			return a.id < b.id
		end)
	end
	local out: { { Wins.Item } }, books: { Wins.Item } = {}, {}
	repeat
		local found = false
		for _, order in LAP do
			local item = table.remove(ranks[order], 1)
			if item then
				found = true
				table.insert(out, { item })
				if item.kind == "book" and #books < 10 then
					table.insert(books, item)
				end
			end
		end
	until not found
	if #books > 1 then
		table.insert(out, math.min(#out, 6) + 1, books)
	end
	return out
end

-- long: the version that a player only sees once
function Samples.next(long: boolean): any
	local all = list or gather()
	list = all
	turn += 1
	local items = all[(turn - 1) % #all + 1]
	local vessel = items[1].kind ~= "book"
	return {
		source = if vessel then "vessel" elseif long and #items == 1 then "starter" else "altar",
		items = items,
		aspect = if turn % 2 == 1 then "bright" else "burning",
		before = 7, pity = if items[1].kind == "beast" then Config.Vessel.beastSure else 6,
		long = long,
	}
end

function Samples.count(): number
	list = list or gather()
	return #(list :: any)
end

return Samples
