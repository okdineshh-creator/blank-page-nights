--!strict
-- The receiver never learns who sent it: no message, save or list names the sender (wish of 28 Dec).
-- Gifts from the owner of the game (Rules/Gifts says what there is). Only the owner can send one, checked here for every single
-- one. A player in this server gets it at once. For everybody else it waits in a mailbox of its own in the data store, because a
-- save may only be changed by the server that holds it: whichever server the player is on looks into the mailbox now and then.
-- Every gift has a number that goes into the save together with the gift, and leaves the mailbox only after that save was kept,
-- so nothing is lost and nothing comes twice.
-- Gifts are never counted as Robux spent, and they do not take anybody off the leaderboards.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Boosts = require(Shared.Rules.Boosts)
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Grind = require(Shared.Content.Grind)
local Levels = require(Shared.Rules.Levels)
local Loot = require(Shared.Rules.Loot)
local Parts = require(Shared.Rules.Parts)
local Rules = require(Shared.Rules.Gifts)
local Sale = require(Shared.Rules.Shop)
local Yard = require(Shared.Rules.Yard)
local Access = require(script.Parent.Access)
local Library = require(script.Parent.Library)
local Link = require(script.Parent.Link)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)

type Person = People.Person
type Gift = Rules.Gift

local Gifts = {}

local EVERY = 60 -- seconds between two looks into the mailbox of a player
local FIRST = 4 -- and after somebody's screen has opened
local FULL = 40 -- gifts that can wait for one player
local KEEP = 200 -- numbers remembered in a save
local PIECES = Grind.Beast.pieces // Grind.Forge.sockets -- pieces of loot in one emblem

local store: any = nil
local memory: { [number]: { Gift } } = {} -- the mailbox of a Studio without data stores
local lookAt: { [Player]: number } = {}
local looking: { [Player]: boolean } = {}
local fine: { [Player]: { [string]: boolean } } = {} -- words Roblox's filter let through on this visit

-- ───────────────────────── words ─────────────────────────

-- Everything somebody typed goes through Roblox's filter before anybody else can read it, and again on every visit, because the
-- rules of the filter change. true: allowed, false: not allowed, nil: Roblox did not answer.
local function allowed(text: string, by: number): boolean?
	local ok, out = pcall(function()
		return (TextService:FilterStringAsync(text, by) :: any):GetNonChatStringForBroadcastAsync()
	end)
	return if ok and type(out) == "string" then out == text else nil
end

-- ───────────────────────── what others see ─────────────────────────

local function put(player: Player, name: string, value: any)
	if player:GetAttribute(name) ~= value then
		player:SetAttribute(name, value)
	end
end

local function show(person: Person)
	local player, gift = person.player, (person.profile :: any).gift
	local known = fine[player]
	local title = gift.title ~= "" and known ~= nil and known[gift.title] == true
	put(player, "Title", if title then gift.title else nil)
	put(player, "TitleColor", if title then Rules.color[gift.tint].color else nil)
	local cape = gift.cloak ~= ""
	put(player, "Cloak", if cape then Rules.color[gift.cloak].color else nil)
	put(player, "Trim", if cape then Rules.color[gift.trim].color else nil)
	put(player, "CapeSign", if cape and gift.sign ~= "own" then gift.sign else nil)
end

-- looks at the words in a save again. What is not allowed any more is gone, what Roblox did not answer waits for the next look
local function check(person: Person)
	local player, profile = person.player, person.profile :: any
	local known = fine[player] or {}
	fine[player] = known
	local function ask(text: string): boolean?
		if known[text] then
			return true
		end
		local answer = allowed(text, game.CreatorId)
		if answer then
			known[text] = true
		end
		return answer
	end
	local changed = false
	local title = profile.gift.title
	if title ~= "" and not known[title] then
		local answer = ask(title)
		if answer == false and profile.gift.title == title then
			profile.gift.title = ""
		end
		changed = changed or answer ~= nil
	end
	for _, beast in table.clone(profile.beasts) do
		local name = beast.name
		if name and not known[name] and ask(name) == false and beast.name == name then
			beast.name = nil
			changed = true
		end
	end
	if changed and People.get(player) == person then
		People.changed(person)
	end
end

-- ───────────────────────── handing out ─────────────────────────

local GIVE: { [string]: (Person, any, Gift) -> string? } = {} -- each returns why nothing was given, or nil

function GIVE.title(_, profile, gift)
	profile.gift.title, profile.gift.tint = gift.words, gift.a
	if gift.words == "" then
		profile.gift.tint = "gold"
	end
	return nil
end

function GIVE.cape(_, profile, gift)
	profile.gift.cloak, profile.gift.trim, profile.gift.sign = gift.a, gift.b, if gift.c ~= "" then gift.c else "own"
	return nil
end

function GIVE.beast(person, profile, gift)
	local own = profile.beasts[gift.thing]
	if not own or (gift.words == "" and gift.n <= own.star) then
		profile.wild[gift.thing] = math.max(1, profile.wild[gift.thing] or 0)
		Library.giveBeast(person, gift.thing, "bright")
		Parts.each("repair", profile) -- gives it a rank and a level
		own = profile.beasts[gift.thing]
	end
	own.star = math.max(own.star, gift.n)
	if gift.words ~= "" then
		own.name = gift.words
	end
	return nil
end

function GIVE.station(_, profile, gift)
	for k, paid in Yard.paid do
		if paid.item == gift.thing then
			local id = if paid.kind == "premium" then `L{gift.n}P` else `L{gift.n}R{k}`
			local station = Yard.get(profile, id)
			if not station or station.item ~= gift.thing then
				return "There is no such station"
			elseif station.owned then
				return "They already have this station"
			end
			-- somebody may be paying for the same kind of station at another level at this very moment
			local wants = profile.yard.wants[gift.thing]
			profile.yard.wants[gift.thing] = gift.n
			Yard.give(profile, gift.thing)
			profile.yard.wants[gift.thing] = wants
			return nil
		end
	end
	return "There is no such station"
end

function GIVE.ink(_, profile, gift)
	Pay.ink(profile, gift.n)
	return nil
end

function GIVE.torn(_, profile, gift)
	profile.torn += gift.n
	return nil
end

function GIVE.emblem(_, profile, gift)
	Loot.add(profile.loot, Loot.piece(Content.rank[gift.thing].order, Levels.top(profile)), gift.n * PIECES)
	return nil
end

function GIVE.book(_, profile, gift)
	Pay.book(profile, gift.thing)
	return nil
end

function GIVE.item(_, profile, gift)
	local item = Content.shopItem[gift.thing]
	if item.kind == "pass" and Boosts.owns(profile, item.id) then
		return "They already have this"
	end
	Sale.give(profile, item)
	return nil
end

-- Changes the save of somebody in this server and tells them. Returns why not, or nil.
local function hand(person: Person, gift: Gift): string?
	local profile = person.profile :: any
	local why = GIVE[gift.kind](person, profile, gift)
	profile.gifted[gift.id] = os.time()
	local n, oldest = 0, gift.id
	for id, at in profile.gifted do
		n += 1
		oldest = if at < profile.gifted[oldest] then id else oldest
	end
	if n > KEEP then
		profile.gifted[oldest] = nil
	end
	if why then
		return why
	end
	local taken = (gift.kind == "title" and gift.words == "") or (gift.kind == "cape" and gift.a == "")
	if not taken then
		profile.gift.news = { id = gift.id, line = Rules.say(gift) }
		Link.toast(person.player, `A gift for you: {Rules.say(gift)}`, "good")
	end
	People.changed(person)
	Profiles.soon(person.player)
	return nil
end

-- ───────────────────────── the mailbox ─────────────────────────

local function keyOf(userId: number): string
	return "Gifts_" .. userId
end

-- Puts a gift into the mailbox. Returns why not, or nil
local function post(userId: number, gift: Gift): string?
	if Profiles.mode == "memory" then
		memory[userId] = memory[userId] or {}
		table.insert(memory[userId], gift)
		return nil
	end
	local full = false
	local ok, err = pcall(function()
		store:UpdateAsync(keyOf(userId), function(old: any): (any, any)
			local list: { any } = if old and type(old.list) == "table" then old.list else {}
			full = #list >= FULL
			if full then
				return nil, nil
			end
			for _, other in list do
				if other.id == gift.id then
					return nil, nil -- Roblox asked twice
				end
			end
			table.insert(list, gift)
			return { list = list }, { userId }
		end)
	end)
	if not ok then
		warn(`[Blank Page Nights] a gift could not be posted: {err}`)
		return "Roblox did not answer. Try again"
	end
	return if full then "Too many gifts are waiting for them" else nil
end

-- Gifts from the data store were written by an older version of the game, perhaps
local function read(raw: any): Gift?
	if type(raw) ~= "table" or type(raw.id) ~= "string" then
		return nil
	end
	local ok, gift = pcall(Rules.make, raw.id, raw.kind, raw.words, raw.thing, raw.n, raw.a, raw.b, raw.c)
	return if ok then gift else nil
end

local function collect(person: Person)
	local player = person.player
	local ok, value = true, nil :: any
	if Profiles.mode == "memory" then
		value = { list = memory[player.UserId] or {} }
	else
		ok, value = pcall(function()
			return store:GetAsync(keyOf(player.UserId))
		end)
	end
	local list: { any } = if ok and type(value) == "table" and type(value.list) == "table" then value.list else {}
	if #list == 0 or People.get(player) ~= person then
		return
	end
	local gifted = (person.profile :: any).gifted
	local done: { [string]: boolean } = {}
	for _, raw in list do
		local gift = read(raw)
		if not gift then
			done[tostring(type(raw) == "table" and raw.id)] = true -- nobody can use it, so it does not wait forever
		elseif gifted[gift.id] then
			done[gift.id] = true
		elseif Rules.ready(person.profile, gift) then
			if gift.words ~= "" then
				local known = fine[player] or {}
				fine[player] = known
				local answer = allowed(gift.words, game.CreatorId)
				if People.get(player) ~= person then
					return
				elseif answer == nil then
					continue -- next time
				elseif answer then
					known[gift.words] = true
				else
					gift.words = ""
					if gift.kind == "title" then
						done[gift.id] = true
						continue
					end
				end
			end
			hand(person, gift)
			done[gift.id] = true
		end
	end
	if not next(done) or not Profiles.now(player) then
		return -- they stay in the mailbox until the save is safe
	end
	if Profiles.mode == "memory" then
		local rest = {}
		for _, gift in list do
			if not done[gift.id] then
				table.insert(rest, gift)
			end
		end
		memory[player.UserId] = rest
		return
	end
	pcall(function()
		store:UpdateAsync(keyOf(player.UserId), function(old: any): (any, any)
			local rest: { any } = {}
			local waiting: { any } = if old and type(old.list) == "table" then old.list else {}
			for _, raw in waiting do
				if not done[tostring(type(raw) == "table" and raw.id)] then
					table.insert(rest, raw)
				end
			end
			return { list = rest }, { player.UserId }
		end)
	end)
end

local function look(person: Person)
	local player = person.player
	if looking[player] then
		return
	end
	looking[player] = true
	local ok, err = pcall(function()
		check(person)
		collect(person)
	end)
	looking[player] = nil
	if not ok then
		warn(`[Blank Page Nights] the mailbox could not be opened: {err}`)
	end
end

-- ───────────────────────── sending ─────────────────────────

-- Who is meant: "#123" from the list of the menu, or a Roblox name somebody typed. Returns the number and the name
local function find(who: string): (number?, string)
	local number = tonumber(string.match(who, "^#(%d+)$") or "")
	if number then
		local player = Players:GetPlayerByUserId(number)
		return if player then number else nil, if player then player.DisplayName else "They have left"
	end
	local name = string.gsub(string.gsub(who, "^@", ""), "%s", "")
	if not string.match(name, "^[%w_]+$") or #name < 3 or #name > 20 then
		return nil, "Type their Roblox username"
	end
	for _, player in Players:GetPlayers() do
		if string.lower(player.Name) == string.lower(name) then
			return player.UserId, player.DisplayName
		end
	end
	local ok, id = pcall(function()
		return Players:GetUserIdFromNameAsync(name)
	end)
	if ok and type(id) == "number" and id > 0 then
		return id, name
	end
	return nil, `Nobody on Roblox is called {name}`
end

local function send(player: Player, who: string, kind: string, words: string?, thing: string?, n: number?, a: string?, b: string?, c: string?)
	if not Access.owner(player) then
		return
	end
	local function no(why: string)
		Link.toast(player, why, "bad")
	end
	local gift, wrong = Rules.make(HttpService:GenerateGUID(false), kind, words, thing, n, a, b, c)
	if not gift then
		return no(wrong or "Choose a gift")
	end
	local userId, name = find(who)
	if not userId then
		return no(name)
	end
	if gift.words ~= "" then
		local answer = allowed(gift.words, player.UserId)
		if answer == nil then
			return no("Roblox did not answer. Try again")
		elseif not answer then
			return no("Roblox does not allow these words. Try others")
		end
	end
	local target = Players:GetPlayerByUserId(userId)
	local person = if target then People.get(target) else nil
	if target and person and Rules.ready(person.profile, gift) then
		if gift.words ~= "" then
			local known = fine[target] or {}
			fine[target] = known
			known[gift.words] = true
		end
		local why = hand(person, gift)
		if why then
			return no(why)
		end
		return Link.toast(player, `{name} now has {Rules.say(gift)}`, "good")
	end
	local why = post(userId, gift)
	if why then
		return no(why)
	end
	Link.toast(player, if target then `{name} gets it after the first beast` else `Sent. {name} gets it when they play`, "good")
end

function Gifts.start()
	if Profiles.mode ~= "memory" then
		local ok, err = pcall(function()
			store = DataStoreService:GetDataStore(Config.StoreName .. "_gifts" .. (if Profiles.mode == "studio" then "_studio" else ""))
		end)
		if not ok then
			warn(`[Blank Page Nights] the mailbox for gifts is not available: {err}`)
		end
	end
	Link.on("Gift", send)
	People.onChange(show)
	Players.PlayerRemoving:Connect(function(player)
		lookAt[player], fine[player] = nil, nil
	end)
	task.spawn(function()
		while true do
			task.wait(1)
			local now = os.clock()
			for player, person in People.all() do
				if not person.ready then
					continue
				elseif not lookAt[player] then
					lookAt[player] = now + FIRST
				elseif now >= lookAt[player] then
					lookAt[player] = now + EVERY
					task.spawn(look, person)
				end
			end
		end
	end)
end

return Gifts
