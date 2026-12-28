--!strict
-- The three leaderboards: highest power, Robux donated and time played. Everything is counted here on the server.
-- The lists change every five minutes, on the full five minutes of Roblox's clock and so in every server together. In
-- between only your own score goes on, and a donation is on its board at once.
local DataStoreService = game:GetService("DataStoreService")
local UserService = game:GetService("UserService")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Titles = require(Shared.Rules.Titles)
local Turns = require(Shared.Rules.Turns)
local Access = require(script.Parent.Access)
local Flags = require(script.Parent.Flags)
local Link = require(script.Parent.Link)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)
local Statues = require(script.Parent.Statues)

type Person = People.Person
type Score = { value: number, feat: number }
export type Row = { rank: number, id: number, name: string, value: number, feat: number } -- feat: Rules/Titles puts it into words
export type Mine = { rank: number?, value: number, beyond: number } -- rank = nil: not among the best `beyond`

local KINDS = { "power", "donated", "time" }
local PAGE = 100 -- the most Roblox gives at once
local ASK = 100 -- names in one request
local LOG = 1e8 -- power is kept as a logarithm with eight digits after the point
local TOP = 9e10 - 1 -- score and achievement together must stay below 2^53, or the last digits get lost

local Boards = {}
local rows: { [string]: { Row } } = { power = {}, donated = {}, time = {} }
local stored: { [string]: { [number]: Score } } = { power = {}, donated = {}, time = {} }
local ranks: { [string]: { [number]: number } } = { power = {}, donated = {}, time = {} } -- user id -> place, further than the list on screen
local known: { [string]: number } = { power = 0, donated = 0, time = 0 } -- how many places we have read
local names: { [number]: string } = {}
local written: { [string]: number } = {}
local counted: { [Player]: number } = {} -- until when a player's time is in the save

-- ───────────────────────── scores ─────────────────────────

-- May this save stand on this board? Test buttons and free items spoil power and time, but every donation was paid for.
-- Legacy test marks remain on disk. The verified owner still ranks on real power.
local function counts(person: Person, kind: string): boolean
	return kind == "donated" or Access.owner(person.player) or (person.profile.stats.tested or 0) == 0
end

local function valueOf(person: Person, kind: string): number
	local p = person.profile
	return if kind == "time" then p.stats.played or 0 elseif kind == "power" then math.max(p.powerBest, person.steady) else p.stats.donated or 0
end

-- Score and achievement in one whole number. The score stands in front, so Roblox sorts by it.
function Boards.encode(kind: string, value: number, feat: number): number
	local score = if kind ~= "power" then math.floor(value) elseif value < 1 then 0 else math.floor(math.log10(value) * LOG + 0.5)
	return math.clamp(score, 0, TOP) * Titles.most + feat
end

function Boards.decode(kind: string, kept: number): Score
	local score = kept // Titles.most
	return { value = if kind == "power" and score > 0 then math.floor(10 ^ (score / LOG) + 0.5) else score, feat = kept % Titles.most }
end

-- A separate ordered index keeps original titles and old offline entries readable.
-- Exact whole units through 2^52, then 42 fractional bits per binary exponent.
-- The largest possible key stays below 2^53, including power at the game cap.
local EXACT, BLOCK = 2 ^ 52, 2 ^ 42
local index: { [number]: number } = {}
local INDEX = "power18"
local STORES = { INDEX, "power", "donated", "time" }

function Boards.powerKey(value: number): number
	if value ~= value or value <= 0 or value == math.huge then return 0 end
	if value < EXACT then return math.floor(value) end
	local m, e = math.frexp(value)
	return EXACT + (e - 53) * BLOCK + math.floor((m * 2 - 1) * BLOCK)
end

function Boards.powerValue(key: number): number
	if key < EXACT then return math.max(0, key) end
	local tail = key - EXACT
	return math.ldexp(1 + tail % BLOCK / BLOCK, 52 + tail // BLOCK)
end

local function precise(id: number, value: number): number
	local saved = index[id]
	-- Do not let a rounded legacy row outrank the precise value of the same score.
	if saved and (saved >= value or Boards.encode("power", saved, 0) == Boards.encode("power", value, 0)) then
		return saved
	end
	return value
end

-- Puts the time since the last look into the save. The clock is the server's own.
function Boards.clock(person: Person)
	local now, stats = os.clock(), person.profile.stats
	stats.played = (stats.played or 0) + math.max(0, now - (counted[person.player] or person.joined))
	counted[person.player] = now
end

-- Robux that Roblox itself has confirmed. The shop calls this together with handing out the goods, so one save holds both.
function Boards.paid(person: Person, robux: any)
	local stats = person.profile.stats
	stats.spent = (stats.spent or 0) + math.max(0, math.floor(tonumber(robux) or 0))
end

-- ───────────────────────── the lists ─────────────────────────

local function sort(kind: string)
	local best = table.clone(stored[kind])
	if kind == "power" then
		for id, v in index do
			local old = best[id]
			best[id] = if old then { value = precise(id, old.value), feat = old.feat } else { value = v, feat = 0 }
		end
	end
	for player, person in People.all() do
		if not counts(person, kind) then
			continue
		end
		local value, old = valueOf(person, kind), best[player.UserId]
		names[player.UserId] = player.DisplayName
		if old and kind == "power" and not index[player.UserId] and Boards.encode(kind, old.value, 0) == Boards.encode(kind, value, 0) then
			old = nil
		end
		best[player.UserId] = { value = if old then math.max(old.value, value) else value, feat = Titles.code(person.profile) }
	end
	local list: { Row } = {}
	for id, score in best do
		if score.value >= 1 then
			table.insert(list, { rank = 0, id = id, name = names[id] or "Someone", value = score.value, feat = score.feat })
		end
	end
	table.sort(list, function(a: Row, b: Row)
		return a.value > b.value or (a.value == b.value and a.id < b.id)
	end)
	local place, shown = {}, {}
	for i, row in list do
		place[row.id] = i
		if i <= Config.Boards.rows then
			row.rank = i
			shown[i] = row
		end
	end
	rows[kind], ranks[kind] = shown, place
end

-- Names for all rows on screen. One request covers everybody we have not met yet.
local function learn()
	local missing: { number } = {}
	for _, kind in KINDS do
		for _, row in rows[kind] do
			if not names[row.id] and not table.find(missing, row.id) then
				table.insert(missing, row.id)
			end
		end
	end
	for from = 1, #missing, ASK do
		local ids = table.move(missing, from, math.min(from + ASK - 1, #missing), 1, {})
		local ok, infos = pcall(function()
			return UserService:GetUserInfosByUserIdsAsync(ids)
		end)
		if ok then
			for _, id in ids do
				names[id] = "Someone" -- an account that is gone, so it is not asked for again
			end
			for _, info in infos do
				names[info.Id] = info.DisplayName
			end
		end
	end
	for _, kind in KINDS do
		for _, row in rows[kind] do
			row.name = names[row.id] or "Someone"
		end
	end
end

-- Where this player stands on each board, and with the lists if they are new to this phone.
local function send(player: Player, lists: boolean)
	local person = People.get(player)
	local mine: { [string]: Mine } = {}
	for _, kind in KINDS do
		local place = ranks[kind][player.UserId]
		mine[kind] = {
			rank = if place and (known[kind] == 0 or place <= known[kind]) then place else nil,
			value = if person then valueOf(person, kind) else 0, beyond = math.max(known[kind], #rows[kind]),
		}
	end
	local out: { [string]: any } = if lists then table.clone(rows) else {}
	out.mine = mine
	Link.send(player, "Boards", out)
end

-- Works out these lists again and tells everybody.
local function renew(kinds: { string })
	for _, kind in kinds do
		sort(kind)
	end
	learn()
	for player in table.clone(People.all()) do
		send(player, true)
	end
	for _, kind in kinds do
		Statues.set(kind, rows[kind])
	end
end

-- For somebody who has just come. Everybody sees the same lists until the next turn, but while there is still room on
-- them a newcomer is on them at once.
function Boards.show(player: Player)
	if #rows.power < Config.Boards.rows then
		task.spawn(renew, KINDS)
	else
		send(player, true)
	end
end

-- The ten strongest carry a title of their own.
local function crown()
	local top: { [number]: boolean } = {}
	for i = 1, math.min(10, #rows.power) do
		top[rows.power[i].id] = true
	end
	for player, person in table.clone(People.all()) do
		local isTop = top[player.UserId] == true
		if person.topRank ~= isTop then
			person.topRank = isTop
			People.changed(person)
		end
	end
end

-- ───────────────────────── the store ─────────────────────────

local function store(kind: string): any
	return DataStoreService:GetOrderedDataStore(Config.StoreName .. "_top_" .. kind .. (if Profiles.mode == "studio" then "_studio" else ""))
end

-- Reads the best players page by page. If Roblox says no in the middle, the pages we have are enough.
local function read(kind: string, count: number)
	local n = 0
	pcall(function()
		local pages = store(kind):GetSortedAsync(false, PAGE)
		for i = 1, count do
			for _, entry in pages:GetCurrentPage() do
				local id = tonumber(entry.key)
				if id and type(entry.value) == "number" and entry.value >= 0 and entry.value < 2 ^ 53 then
					if kind == INDEX then
						local value = Boards.powerValue(entry.value)
						if value < math.huge then index[id] = math.max(index[id] or 0, value) end
					else
						stored[kind][id] = Boards.decode(kind, entry.value)
					end
					n += 1
				end
			end
			if pages.IsFinished or i == count then
				break
			end
			pages:AdvanceToNextPageAsync()
		end
	end)
	local which = if kind == INDEX then "power" else kind
	known[which] = math.max(known[which], n)
end

local function writeOne(person: Person, kind: string)
	if Profiles.mode == "memory" or not counts(person, kind) or (person.profile.book == "" and kind ~= "donated") then
		return
	end
	local id, value = person.player.UserId, valueOf(person, kind)
	if kind == "power" then
		local encoded, name = Boards.powerKey(value), INDEX .. id
		if encoded > 0 and written[name] ~= encoded then
			local ok, saved = pcall(function()
				return store(INDEX):UpdateAsync(tostring(id), function(old: number?)
					return math.max(old or 0, encoded)
				end)
			end)
			if ok and type(saved) == "number" then
				index[id], written[name] = Boards.powerValue(saved), encoded
			end
		end
	end
	local kept, key = Boards.encode(kind, value, Titles.code(person.profile)), kind .. id
	if value >= 1 and written[key] ~= kept then
		local ok = pcall(function()
			store(kind):SetAsync(tostring(id), kept)
		end)
		if ok then
			written[key] = kept
		end
	end
end

local function write(person: Person)
	for _, kind in KINDS do
		writeOne(person, kind)
	end
end

-- Somebody leaves. Their last scores stay on the boards, and the save does not wait for the store.
function Boards.write(person: Person)
	Boards.clock(person)
	for _, kind in KINDS do
		if counts(person, kind) then
			stored[kind][person.player.UserId] = { value = valueOf(person, kind), feat = Titles.code(person.profile) }
		end
	end
	task.spawn(write, person)
end

-- Robux that somebody gave for nothing in return, confirmed by Roblox. This server shows it at once, the others with
-- their next list.
function Boards.donated(person: Person, robux: number)
	local stats = person.profile.stats
	stats.donated = (stats.donated or 0) + robux
	if Flags.on("boards") then
		task.spawn(writeOne, person, "donated")
		task.spawn(renew, { "donated" })
	end
end

-- ───────────────────────── the clock ─────────────────────────

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function waitUntil(moment: number)
	task.wait(math.max(0, moment - now()))
end

-- Shortly before the lists turn everybody's scores go to the store, one player after the other.
local function writeAll()
	for player in counted do
		if not People.get(player) then
			counted[player] = nil
		end
	end
	local people = table.clone(People.all())
	local n = 0
	for _ in people do
		n += 1
	end
	for _, person in people do
		Boards.clock(person)
		task.spawn(write, person)
		task.wait(Config.Boards.early / 2 / n)
	end
end

local function turn()
	if Profiles.mode ~= "memory" then
		for _, name in STORES do
			read(name, 1)
		end
	end
	for _, person in People.all() do
		Boards.clock(person)
	end
	renew(KINDS)
	crown()
end

function Boards.start()
	Profiles.beforeSave(function(player)
		local person = People.get(player)
		if person then
			Boards.clock(person)
		end
	end)
	task.spawn(function()
		if Flags.on("boards") then
			turn()
		end
		local round = 0
		while true do
			local at = Turns.next(now())
			waitUntil(at - Config.Boards.early)
			if Flags.on("boards") then
				writeAll()
			end
			waitUntil(at)
			if Flags.on("boards") then
				turn()
			end
			-- half way to the next turn the best 500 of one board, so that people far down know their place too
			waitUntil(at + Config.Boards.every / 2)
			if Flags.on("boards") and Profiles.mode ~= "memory" then
				read(STORES[round % #STORES + 1], Config.Boards.pages)
			end
			round += 1
		end
	end)
	task.spawn(function()
		while true do
			task.wait(Config.Boards.mine)
			if Flags.on("boards") then
				for player, person in table.clone(People.all()) do
					Boards.clock(person)
					send(player, false)
				end
			end
		end
	end)
end

return Boards
