--!strict
-- For looking at the show in Studio without playing for it: every finished beast, knight and book in turn, a devil
-- beast with its grimoire, ten beasts and ten books at once. Nothing is won and nothing is saved.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Grind = require(Shared.Content.Grind)
local Ranks = require(script.Parent.Ranks)
local Wins = require(script.Parent.Wins)

local LAP = { 3, 1, 4, 2, 5, 6 } -- how rare they are, in this order, so a few presses show the whole range
local FOLDER = { beast = "Beasts", ally = "Knights", book = "Grimoires" }
type Sample = { source: string, items: { Wins.Item }, luck: string?, sure: string?, loot: { any }? }

local Samples = {}
local list: { Sample }? = nil
local turn = 0

-- the piece of loot that wears this rank
local function piece(rank: string?): { any }
	for _, item in Content.loot do
		if item.rank == rank and not item.trophy then
			return { { id = item.id, n = Grind.Beast.pieces } }
		end
	end
	return {}
end

local function forged(items: { Wins.Item }): Sample
	local best = items[1].rank
	local great = best == "S" or best == "SS"
	if items[1].devil then
		return { source = "forge", items = items, loot = piece("C"), luck = "none", sure = nil } -- a devil comes out of any forge, nothing gives it away
	end
	return {
		source = "forge", items = items, loot = piece(best),
		luck = if great then "ultra" elseif best == "A" then "lucky" else "none",
		sure = if great then "S" else nil,
	}
end

local function gather(): { Sample }
	local looks = Shared:WaitForChild("Looks")
	-- the ranks each beast can be born with, worst first
	local born: { [string]: { string } } = {}
	for _, rank in Ranks.beast do
		for id in Grind.Beast.born[rank.id] or {} do
			born[id] = born[id] or {}
			table.insert(born[id], rank.id)
		end
	end
	local sizes: { { Wins.Item } } = { {}, {}, {}, {}, {}, {} }
	local function finished(kind: string, id: string): boolean
		local home = looks:FindFirstChild(FOLDER[kind])
		return home ~= nil and home:FindFirstChild(id) ~= nil
	end
	local fire: { beast: string?, book: string? } = {}
	for kind, all in { beast = Content.beast, ally = Content.knight, book = Content.book } :: { [string]: { [string]: any } } do
		local ids = {}
		for id in all do
			if finished(kind, id) and id ~= Grind.Beast.devil.beast and id ~= Grind.Beast.devil.book then
				table.insert(ids, id)
			end
		end
		table.sort(ids)
		for i, id in ids do
			local item: Wins.Item = { kind = kind, id = id, isNew = true, star = 0 }
			if kind == "beast" then
				local can = born[id] or { "C" }
				item.rank = can[i % #can + 1]
			end
			if all[id].element == "fire" then
				(fire :: any)[kind] = id
			end
			local size = sizes[Wins.read(item).order]
			if size then
				table.insert(size, item)
			end
		end
	end
	local out: { Sample }, books: { Wins.Item }, beasts: { Wins.Item } = {}, {}, {}
	repeat
		local found = false
		for _, order in LAP do
			local item = table.remove(sizes[order], 1)
			if item then
				found = true
				if item.kind == "beast" then
					table.insert(out, forged({ item }))
					table.insert(beasts, item)
				elseif item.kind == "ally" then
					table.insert(out, { source = "vessel", items = { item } })
				else
					table.insert(out, { source = "altar", items = { item } })
					if #books < 10 then
						table.insert(books, item)
					end
				end
			end
		end
	until not found
	if #books > 1 then
		table.insert(out, math.min(#out, 6) + 1, { source = "altar", items = books })
	end
	-- the devil. Until it is drawn, a finished beast of fire stands in for it
	local devil = Grind.Beast.devil
	local beast = if finished("beast", devil.beast) then devil.beast else fire.beast
	local book = if finished("book", devil.book) then devil.book else fire.book
	if beast and book then
		local pair: { Wins.Item } = { { kind = "beast", id = beast, rank = devil.rank, devil = true, isNew = true, star = 0 }, { kind = "book", id = book, isNew = true, star = 0 } }
		table.insert(out, math.min(#out, 1) + 1, forged(pair))
		-- and ten at once, with a devil among them
		local ten = table.clone(pair)
		while #beasts > 0 and #ten < 11 do
			local from = beasts[(#ten - 2) % #beasts + 1]
			local copy = table.clone(from)
			copy.isNew = #ten % 3 == 0
			if not copy.isNew then
				copy.ultra = 3
			end
			table.insert(ten, copy)
		end
		table.insert(out, math.min(#out, 4) + 1, forged(ten))
	end
	return out
end

-- long: the version that a player only sees once
function Samples.next(long: boolean): any
	local all = list or gather()
	list = all
	turn += 1
	local pick = all[(turn - 1) % #all + 1]
	return {
		source = if long and pick.source == "altar" and #pick.items == 1 then "starter" else pick.source,
		items = pick.items, luck = pick.luck, sure = pick.sure, loot = pick.loot,
		aspect = if turn % 2 == 1 then "bright" else "burning",
		before = 7, pity = if pick.source == "vessel" then 6 else Config.Vessel.beastSure,
		long = long,
		first = if long and pick.source == "forge" and #pick.items == 1 then true else nil,
	}
end

function Samples.count(): number
	list = list or gather()
	return #(list :: any)
end

return Samples
