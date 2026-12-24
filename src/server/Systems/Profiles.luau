--!strict
-- Loads, locks and saves. One server owns a save at a time, and a save that cannot be read is never replaced
-- by a fresh one. In Studio without data store access progress lives until the test stops.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Types = require(Shared.Types)
local Blank = require(script.Parent.Blank)

type Entry = { profile: Types.Profile, wantAt: number, lastSave: number, saving: boolean, lost: boolean }

local Profiles = {}
Profiles.mode = "live" -- live, studio (own store), memory (nothing is kept)
Profiles.failures = 0

local TRIES = 7
local entries: { [Player]: Entry } = {}
local memory: { [number]: Types.Profile } = {}
local before: { (Player, Types.Profile) -> () } = {}
local store: any
local lockId = if game.JobId ~= "" then game.JobId else "studio"

local function keyOf(player: Player): string
	return "User_" .. player.UserId
end

-- Runs just before every save, for example to add offline pay nobody has collected yet.
function Profiles.beforeSave(fn: (Player, Types.Profile) -> ())
	table.insert(before, fn)
end

-- Somebody who leaves and comes straight back to this server gets the save it still holds, whether or not it has reached
-- the store by now.
local function takeBack(player: Player): Entry?
	for other, entry in entries do
		if other ~= player and other.UserId == player.UserId and not entry.lost then
			entries[other] = nil
			entries[player] = entry
			entry.wantAt = os.clock() + 1 -- the last save may have opened the lock
			return entry
		end
	end
	return nil
end

-- Returns the profile, or nil and why: "left", "busy" (open on another server), "old" (this server runs an older version
-- of the game than the one that wrote the save) or "down".
function Profiles.load(player: Player): (Types.Profile?, string?)
	local entry = entries[player] or takeBack(player)
	if entry then
		return entry.profile, nil
	end
	if Profiles.mode == "memory" then
		local profile = memory[player.UserId] or Blank.new(os.time())
		memory[player.UserId] = profile
		entries[player] = { profile = profile, wantAt = math.huge, lastSave = os.clock(), saving = false, lost = false }
		return profile, nil
	end
	local why = "down"
	for try = 1, TRIES do
		if player.Parent ~= Players then
			return nil, "left"
		end
		local locked, newer = false, false
		local ok, result = pcall(function()
			return store:UpdateAsync(keyOf(player), function(old: any)
				locked, newer = false, false
				local now = os.time()
				if old and type(old.data) == "table" and (tonumber(old.data.version) or 0) > Blank.Version then
					newer = true
					return nil
				end
				local lock = old and old.lock
				if lock and lock.id ~= lockId and now - lock.at < Config.Save.lockStale then
					locked = true
					return nil
				end
				local value = old or {}
				value.lock = { id = lockId, at = now }
				return value, { player.UserId }
			end)
		end)
		if newer then
			return nil, "old"
		elseif ok and result and not locked then
			local now = os.time()
			local profile = if result.data ~= nil then Blank.repair(result.data, now) else Blank.new(now)
			entries[player] = { profile = profile, wantAt = math.huge, lastSave = os.clock(), saving = false, lost = false }
			return profile, nil
		end
		why = if ok then "busy" else "down"
		if not ok then
			Profiles.failures += 1
		end
		task.wait(if locked then 5 else math.min(8, 1.5 * try))
	end
	return nil, why
end

-- A single number that is none, or has no end, would make the store refuse every save from then on.
local function mend(list: any)
	for key, value in list do
		if type(value) == "table" then
			mend(value)
		elseif value ~= value or value == math.huge or value == -math.huge then
			warn(`[Blank Page Nights] a save held the number {value} in {key}`)
			list[key] = if value == math.huge then 1e300 else 0
		end
	end
end

local function write(player: Player, entry: Entry, release: boolean): boolean
	for _, fn in before do
		fn(player, entry.profile)
	end
	mend(entry.profile)
	entry.profile.lastSeen = os.time()
	if Profiles.mode == "memory" then
		entry.lastSave, entry.wantAt = os.clock(), math.huge
		return true
	end
	while entry.saving do
		task.wait(0.1)
	end
	if entries[player] ~= entry then
		return false -- let go while waiting, so this server may not touch the save any more
	end
	entry.saving, entry.wantAt = true, math.huge
	local lost = false
	local ok, err = pcall(function()
		store:UpdateAsync(keyOf(player), function(old: any): (any, any)
			lost = false
			local lock = old and old.lock
			if lock and lock.id ~= lockId and os.time() - lock.at < Config.Save.lockStale then
				lost = true
				return nil, nil
			end
			return { data = entry.profile, lock = if release then nil else { id = lockId, at = os.time() } }, { player.UserId }
		end)
	end)
	entry.saving, entry.lastSave = false, os.clock()
	if lost then
		entry.lost = true -- another server owns this save now, so stop here instead of writing over it
		if player.Parent == Players then
			player:Kick("Your book was opened on another server. Join again to keep playing.")
		end
		return false
	elseif not ok then
		Profiles.failures += 1
		entry.wantAt = os.clock() + 15
		warn(`[Blank Page Nights] a save failed and will be tried again: {err}`)
		return false
	end
	return true
end

function Profiles.get(player: Player): Types.Profile?
	local entry = entries[player]
	return if entry then entry.profile else nil
end

-- Something worth keeping happened: save within a few seconds instead of at the next round.
function Profiles.soon(player: Player)
	local entry = entries[player]
	if entry then
		entry.wantAt = math.min(entry.wantAt, math.max(os.clock() + 3, entry.lastSave + 10))
	end
end

-- Saves at once and says if it worked. Robux were spent, so this may not wait.
function Profiles.now(player: Player): boolean
	for try = 1, 3 do
		local entry = entries[player]
		if not entry or entry.lost then
			return false
		elseif write(player, entry, false) then
			return true
		end
		task.wait(try * 2)
	end
	return false
end

-- Saves one last time and lets other servers open the save.
function Profiles.release(player: Player)
	local entry = entries[player]
	if not entry then
		return
	end
	for try = 1, 10 do -- a good minute, if the store is down
		if entry.lost or write(player, entry, true) or entries[player] ~= entry then
			break
		end
		task.wait(math.min(try * 2, 10))
	end
	if entries[player] == entry then
		entries[player] = nil
	end
end

function Profiles.start()
	local studio = RunService:IsStudio()
	local ok, err = pcall(function()
		store = DataStoreService:GetDataStore(Config.StoreName .. (if studio then "_studio" else ""))
		if studio then
			(store :: any):GetAsync("probe")
		end
	end)
	if studio then
		Profiles.mode = if ok then "studio" else "memory"
	elseif not ok then
		warn(`[Blank Page Nights] saving is not available: {err}`)
	end
	task.spawn(function()
		while true do
			task.wait(1)
			local now = os.clock()
			for player, entry in entries do
				if not entry.saving and not entry.lost and (now >= entry.wantAt or now - entry.lastSave >= Config.Save.every) then
					task.spawn(write, player, entry, false)
				end
			end
		end
	end)
	game:BindToClose(function()
		local open = 0
		for player in table.clone(entries) do
			open += 1
			task.spawn(function()
				Profiles.release(player)
				open -= 1
			end)
		end
		local stop = os.clock() + 25
		while open > 0 and os.clock() < stop do
			task.wait(0.1)
		end
	end)
end

return Profiles
