--!strict
-- For looking at the show in Studio without playing for it: every finished beast, knight and book in turn, the devils
-- with their grimoires, ten beasts and ten books at once. Nothing is won and nothing is saved.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared.Content)
local Born = require(Shared.Content.Born)
local Grind = require(Shared.Content.Grind)
local Ranks = require(script.Parent.Ranks)
local Wins = require(script.Parent.Wins)

local LAP = { 3, 1, 4, 2, 5, 6 } -- how rare they are, in this order, so a few presses show the whole range
-- the ten devils in the order they are made. The one that was finished last is the first thing that K shows
local TEN = { "deadweight", "halfpast", "strikethrough", "quillflock", "bottomwell", "rimejaw", "snuffwick", "blockquote", "proofglare", "lastword" }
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

local function finished(kind: string, id: string): boolean
	local home = Shared:WaitForChild("Looks"):FindFirstChild(FOLDER[kind])
	return home ~= nil and home:FindFirstChild(id) ~= nil
end

-- every devil that is drawn, with the grimoire it brings. The one that everybody knows comes first
local function devils(): { { Wins.Item } }
	local ids: { string } = {}
	for id in Grind.Beast.devils do
		if finished("beast", id) then
			table.insert(ids, id)
		end
	end
	table.sort(ids, function(a: string, b: string): boolean
		local first = Grind.Beast.devil.beast
		return if a == first or b == first then a == first and b ~= first else a < b
	end)
	local out: { { Wins.Item } } = {}
	for i, id in ids do
		out[i] = { { kind = "beast", id = id, rank = Grind.Beast.devil.rank, devil = true, isNew = true, star = 0 } :: Wins.Item }
		local book = Born.books[id]
		if book and finished("book", book) then
			table.insert(out[i], { kind = "book", id = book, isNew = true, star = 0 })
		end
	end
	return out
end

local function gather(): { Sample }
	-- the ranks each beast can be born with, worst first
	local born: { [string]: { string } } = {}
	for _, rank in Ranks.beast do
		for id in Grind.Beast.born[rank.id] or {} do
			born[id] = born[id] or {}
			table.insert(born[id], rank.id)
		end
	end
	local sizes: { { Wins.Item } } = { {}, {}, {}, {}, {}, {} }
	for kind, all in { beast = Content.beast, ally = Content.knight, book = Content.book } :: { [string]: { [string]: any } } do
		local ids = {}
		for id in all do
			-- of the beasts only those that come out of the forge: some are enemies only, some follow a player home after a boss
			if finished(kind, id) and not Grind.Beast.devils[id] and not all[id].withBeast and (kind ~= "beast" or born[id]) then
				table.insert(ids, id)
			end
		end
		table.sort(ids)
		for i, id in ids do
			local item: Wins.Item = { kind = kind, id = id, isNew = true, star = 0 }
			if kind == "beast" then
				item.rank = born[id][i % #born[id] + 1]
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
	local great, new = devils(), {} :: { [string]: { Wins.Item } }
	local old = 0
	for _, pair in great do
		if table.find(TEN, pair[1].id) then
			new[pair[1].id] = pair
		else
			old += 1
			table.insert(out, math.min(#out, old * 6 - 5) + 1, forged(pair))
		end
	end
	if great[1] then
		-- and ten at once, with a devil among them
		local ten = table.clone(great[1])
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
	for _, id in TEN do
		if new[id] then
			table.insert(out, 1, forged(new[id]))
		end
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
		long = long,
		first = if long and pick.source == "forge" and #pick.items == 1 then true else nil,
	}
end

-- One of each kind for the check of the whole game in Studio, about the biggest there is. nil if it is not drawn yet
function Samples.named(name: string): any
	local function one(source: string, kind: string, id: string, more: { [string]: any }): any
		more.source, more.items = source, { { kind = kind, id = id, rank = more.rank, isNew = true, star = 0 } }
		return if finished(kind, id) then more else nil
	end
	local function emblems(ids: { string }): { any }
		local out = {}
		for i, id in ids do
			out[i] = { id = id, n = Grind.Beast.pieces }
		end
		return out
	end
	if name == "First forge" then
		return one("forge", "beast", "emberhound", { rank = "F", sure = "F", first = true, lean = "fire", loot = emblems({ "scrap", "scrap", "scrap", "scrap" }) })
	elseif name == "Forge" then
		return one("forge", "beast", "gatewarden", { rank = "S", luck = "none", lean = "storm", factor = 1.1, loot = emblems({ "gem", "horn", "gem", "gear", "gem" }) })
	elseif name == "Devil" then
		local pair = devils()[1]
		return if pair then { source = "forge", items = pair, luck = "none", lean = "fire", factor = 1.1, loot = emblems({ "gem", "horn", "gem", "gear", "gem" }) } else nil
	elseif name == "Vessel" then
		return one("vessel", "ally", "furnaceGuard", { aspect = "burning", long = true })
	end
	return one("altar", "book", "tideAtlas", { aspect = "bright", long = true })
end

function Samples.count(): number
	list = list or gather()
	return #(list :: any)
end

return Samples
