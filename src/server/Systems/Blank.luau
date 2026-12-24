--!strict
-- What a brand new save looks like, and how an old or odd one is put right. Never trusts what the store returns.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Net = require(Shared.Net)
local Types = require(Shared.Types)

local Blank = {}
Blank.Version = 1

local SETTINGS = { effects = "auto", flashes = "on", shake = "on", music = "50", sound = "75", buzz = "on", guide = "on", tutorial = "new" }

function Blank.new(now: number): Types.Profile
	return {
		version = Blank.Version,
		clan = "", clanSwaps = 0,
		level = 1, xp = 0, ink = 0, inkEver = 0, torn = 0, rebirths = 0,
		bookLevel = 1, bookFeed = 0, books = {}, book = "",
		beasts = {}, beast = "", allies = {}, squad = { "", "", "", "", "" },
		wild = {}, vessels = 0, beastPity = 0, bookPity = {},
		areas = {}, area = "chimewick",
		waves = 0, powerBest = 0, seen = {}, codes = {},
		settings = table.clone(SETTINGS) :: { [string]: any },
		farm = { ink = 0, xp = 0, at = 0 }, stats = {},
		owned = {}, timers = {}, bought = {}, receipts = {},
		firstJoin = now, lastSeen = now,
	}
end

function Blank.area(): Types.AreaSave
	return { open = false, colour = 0, captain = 0, depth = 1, bookPity = 0 }
end

local function number(value: any, low: number, high: number, other: number): number
	if type(value) ~= "number" or value ~= value then
		return other
	end
	return math.clamp(value, low, high)
end

-- keeps entries of `list` whose id still exists in the game
local function known(list: any, has: { [string]: any }, fix: (any) -> any): { [string]: any }
	local out = {}
	if type(list) == "table" then
		for id, value in list do
			if type(id) == "string" and has[id] and type(value) == "table" then
				out[id] = fix(value)
			end
		end
	end
	return out
end

-- keeps the numbers of an "id = number" list
local function numbers(list: any): { [string]: number }
	local out: { [string]: number } = {}
	for id, value in list do
		if type(id) == "string" then
			out[id] = number(value, 0, 1e12, 0)
		end
	end
	return out
end

-- Older versions change here: MIGRATE[1] turns a version 1 save into version 2, and so on.
local MIGRATE: { [number]: (any) -> any } = {}

function Blank.repair(data: any, now: number): Types.Profile
	if type(data) ~= "table" then
		return Blank.new(now)
	end
	while type(data.version) == "number" and MIGRATE[data.version] do
		data = MIGRATE[data.version](data)
	end
	local p = Blank.new(now) :: any
	for key, start in p do
		if type(data[key]) == type(start) then
			p[key] = data[key]
		end
	end
	p.version = Blank.Version
	p.level = math.floor(number(p.level, 1, Config.Level.max, 1))
	p.bookLevel = math.floor(number(p.bookLevel, 1, Config.Book.maxLevel, 1))
	for _, key in { "xp", "ink", "inkEver", "torn", "rebirths", "bookFeed", "vessels", "beastPity", "waves", "powerBest", "clanSwaps", "lastSeen", "firstJoin" } do
		p[key] = number(p[key], 0, 1e300, 0)
	end
	p.books = known(p.books, Content.book, function(b)
		return { n = math.max(1, number(b.n, 1, 1e9, 1)) }
	end)
	p.beasts = known(p.beasts, Content.beast, function(b)
		return { star = math.floor(number(b.star, 0, Config.Beast.maxStar, 0)), aspect = if b.aspect == "burning" then "burning" else "bright" }
	end)
	p.allies = known(p.allies, Content.knight, function(a)
		return { star = math.floor(number(a.star, 0, Config.Ally.maxStar, 0)) }
	end)
	p.areas = known(p.areas, Content.area, function(a)
		return {
			open = a.open == true, colour = number(a.colour, 0, 100, 0), captain = math.floor(number(a.captain, 0, 1e9, 0)),
			depth = math.floor(number(a.depth, 1, 1e6, 1)), bookPity = math.floor(number(a.bookPity, 0, 1e6, 0)),
		}
	end)
	if not p.books[p.book] then
		p.book = ""
		for id in p.books do
			p.book = id
		end
	end
	if not p.beasts[p.beast] then
		p.beast = ""
	end
	if not Content.clan[p.clan] then
		p.clan = ""
	end
	if not (Content.area[p.area] and Content.area[p.area].open) then
		p.area = "chimewick"
	end
	local squad = { "", "", "", "", "" }
	for i = 1, #squad do
		local id = p.squad[i]
		if type(id) == "string" and p.allies[id] and not table.find(squad, id) then
			squad[i] = id
		end
	end
	p.squad = squad
	for name, start in SETTINGS :: { [string]: string } do
		local allowed = (Net.Settings :: any)[name]
		if not table.find(allowed, p.settings[name]) then
			p.settings[name] = start
		end
	end
	p.farm = { ink = number(p.farm.ink, 0, 1e300, 0), xp = number(p.farm.xp, 0, 1e300, 0), at = number(p.farm.at, 0, 1e12, 0) }
	p.timers, p.bought, p.receipts, p.stats = numbers(p.timers), numbers(p.bought), numbers(p.receipts), numbers(p.stats)
	for id, has in p.owned do
		p.owned[id] = if has == true then true else nil
	end
	return p
end

return Blank
