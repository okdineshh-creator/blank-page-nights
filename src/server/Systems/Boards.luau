--!strict
-- The three leaderboards: power, ink earned and waves cleared. Reads and writes slowly to stay inside
-- Roblox's limits, and always mixes in the people who are here right now.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Flags = require(script.Parent.Flags)
local Link = require(script.Parent.Link)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)

export type Row = { rank: number, id: number, name: string, value: number }
export type Mine = { rank: number?, value: number, beyond: number } -- rank = nil: not among the best `beyond`

local KINDS = { "power", "ink", "waves" }
local PAGE = 100 -- the most Roblox gives at once
local SCALE = 1e13 -- the store only keeps whole numbers below 2^63, so values are kept as logarithms

local Boards = {}
local rows: { [string]: { Row } } = { power = {}, ink = {}, waves = {} }
local stored: { [string]: { [number]: number } } = { power = {}, ink = {}, waves = {} }
local ranks: { [string]: { [number]: number } } = { power = {}, ink = {}, waves = {} } -- user id -> place, further than the list on screen
local known: { [string]: number } = { power = 0, ink = 0, waves = 0 } -- how many places we have read
local names: { [number]: string } = {}
local written: { [string]: number } = {}

local function valueOf(person: People.Person, kind: string): number
	local p = person.profile
	return if kind == "power" then p.powerBest elseif kind == "ink" then p.inkEver else p.waves
end

function Boards.encode(value: number): number
	return if value < 1 then 0 else math.floor(math.log10(value) * SCALE + 0.5)
end

function Boards.decode(kept: number): number
	return math.floor(10 ^ (kept / SCALE) + 0.5)
end

local function store(kind: string): any
	return DataStoreService:GetOrderedDataStore(Config.StoreName .. "_board_" .. kind .. (if Profiles.mode == "studio" then "_studio" else ""))
end

local function nameOf(id: number): string
	if not names[id] then
		local ok, name = pcall(function()
			return Players:GetNameFromUserIdAsync(id)
		end)
		if not ok then
			return "Someone"
		end
		names[id] = name
	end
	return names[id]
end

local function sort(kind: string)
	local best = table.clone(stored[kind])
	for player, person in People.all() do
		names[player.UserId] = player.Name
		best[player.UserId] = math.max(best[player.UserId] or 0, valueOf(person, kind))
	end
	local list: { Row } = {}
	for id, value in best do
		if value > 0 then
			table.insert(list, { rank = 0, id = id, name = "", value = value })
		end
	end
	table.sort(list, function(a: Row, b: Row)
		return a.value > b.value or (a.value == b.value and a.id < b.id)
	end)
	local place, shown = {}, {}
	for i, row in list do
		place[row.id] = i
		if i <= Config.Boards.rows then
			row.rank, row.name = i, nameOf(row.id)
			shown[i] = row
		end
	end
	rows[kind], ranks[kind] = shown, place
end

-- The three lists, and where this player stands in each of them.
local function send(player: Player)
	local person = People.get(player)
	local mine: { [string]: Mine } = {}
	for _, kind in KINDS do
		local place = ranks[kind][player.UserId]
		mine[kind] = {
			rank = if place and (known[kind] == 0 or place <= known[kind]) then place else nil,
			value = if person then valueOf(person, kind) else 0, beyond = math.max(known[kind], #rows[kind]),
		}
	end
	Link.send(player, "Boards", { power = rows.power, ink = rows.ink, waves = rows.waves, mine = mine })
end

-- Works out the three lists again and tells everybody, or just one player.
function Boards.show(player: Player?)
	if player then
		send(player)
		return
	end
	for _, kind in KINDS do
		sort(kind)
	end
	local top: { [number]: boolean } = {}
	for i = 1, math.min(10, #rows.power) do
		top[rows.power[i].id] = true
	end
	for other, person in People.all() do
		local isTop = top[other.UserId] == true
		if person.topRank ~= isTop then
			person.topRank = isTop
			People.changed(person)
		end
		send(other)
	end
end

-- Reads the best players page by page. If Roblox says no in the middle, the pages we have are enough.
local function best(kind: string): ({ [number]: number }?, number)
	local out: { [number]: number } = {}
	local n = 0
	local ok = pcall(function()
		local pages = store(kind):GetSortedAsync(false, PAGE)
		for i = 1, Config.Boards.pages do
			for _, entry in pages:GetCurrentPage() do
				local id = tonumber(entry.key)
				if id then
					out[id] = Boards.decode(entry.value)
					n += 1
				end
			end
			if pages.IsFinished or i == Config.Boards.pages then
				break
			end
			pages:AdvanceToNextPageAsync()
		end
	end)
	return if ok or n > 0 then out else nil, n
end

local function read()
	for _, kind in KINDS do
		local found, n = best(kind)
		if found then
			stored[kind], known[kind] = found, n
		end
	end
end

function Boards.write(person: People.Person)
	if Profiles.mode == "memory" or person.profile.book == "" then
		return
	end
	local id = person.player.UserId
	for _, kind in KINDS do
		local value = Boards.encode(valueOf(person, kind))
		local key = kind .. id
		if value > 0 and written[key] ~= value then
			local ok = pcall(function()
				store(kind):SetAsync(tostring(id), value)
			end)
			if ok then
				written[key] = value
			end
		end
	end
end

function Boards.start()
	task.spawn(function()
		while true do
			if Flags.on("boards") then
				if Profiles.mode ~= "memory" then
					read()
				end
				Boards.show()
			end
			task.wait(Config.Boards.readEvery)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(Config.Boards.writeEvery)
			if Flags.on("boards") then
				for _, person in table.clone(People.all()) do
					Boards.write(person)
					task.wait(0.5)
				end
			end
		end
	end)
end

return Boards
