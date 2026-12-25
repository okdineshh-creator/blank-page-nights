--!strict
-- What a brand new save looks like, and how an old or odd one is put right. Never trusts what the store returns.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Net = require(Shared.Net)
local Parts = require(Shared.Rules.Parts)
local Skills = require(Shared.Rules.Skills)
local Types = require(Shared.Types)

local Blank = {}
Blank.Version = 3

local SETTINGS = { effects = "auto", flashes = "on", shake = "on", music = "50", sound = "75", buzz = "on", guide = "on", tutorial = "new", bookAuto = "on", beastAuto = "on", robe = "on" }

-- The four emblems for the very first beast lie in the chest until it is forged, so nobody can get stuck without them.
local function firstBeast(profile: any)
	local starter = Parts.fn("Loot", "starter")
	if starter and profile.forges == 0 then
		for id, n in starter() do
			profile.loot[id] = math.max(profile.loot[id] or 0, n)
		end
	end
end

function Blank.new(now: number): Types.Profile
	local new: Types.Profile = {
		version = Blank.Version,
		clan = "", clanSwaps = 0,
		might = Config.Power.base, back = 0, cleared = 0, place = 1, skills = Skills.fresh(), ink = 0, inkEver = 0, torn = 0, rebirths = 0,
		bookLevel = 1, bookFeed = 0, books = {}, book = "",
		beasts = {}, beast = "", allies = {}, squad = { "", "", "", "", "" },
		wild = {}, vessels = 0, beastPity = 0, bookPity = {},
		areas = {}, area = "chimewick",
		waves = 0, powerBest = 0, seen = {}, codes = {},
		settings = table.clone(SETTINGS) :: { [string]: any },
		farm = { ink = 0, power = 0, at = 0 }, stats = {},
		owned = {}, timers = {}, bought = {}, receipts = {},
		firstJoin = now, lastSeen = now,
	}
	for key, value in Parts.fresh() do
		(new :: any)[key] = value
	end
	firstBeast(new)
	return new
end

function Blank.area(): Types.AreaSave
	return { open = false, colour = Config.World.colour, captain = 0, depth = 1, bookPity = 0 }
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

-- A beast whose id has changed since keeps all it has learned: its row names the old id in `was`.
local function renamed(p: any)
	for _, beast in Content.beasts :: { any } do
		for _, old in beast.was or {} do
			if not Content.beast[old] and type(p.beasts[old]) == "table" then
				if type(p.beasts[beast.id]) ~= "table" then
					p.beasts[beast.id] = p.beasts[old]
				end
				p.beast = if p.beast == old then beast.id else p.beast
			end
		end
	end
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

-- Version 1 had character levels: 7% more power each, two spells that opened on the way, and a captain in every area.
MIGRATE[1] = function(old)
	local level = number(old.level, 1, 200, 1)
	old.might = 100 * 1.07 ^ (level - 1)
	old.cleared = 0
	for i, area in Content.openAreas do
		local save = type(old.areas) == "table" and old.areas[area.id]
		if type(save) == "table" and number((save :: any).captain, 0, 1e9, 0) > 0 and old.cleared == i - 1 then
			old.cleared = i
		end
	end
	local born = number(old.rebirths, 0, 1e6, 0) > 0
	old.skills = { basic = 1, skill1 = if born or level >= 3 then 1 else 0, skill2 = if born or level >= 10 then 1 else 0, burst = 1 }
	if type(old.farm) == "table" then
		old.farm.power = 0
	end
	old.version = 2
	return old
end

-- In version 2 everybody started with 100 power. Now it is 1,000, and so are all other numbers.
MIGRATE[2] = function(old)
	for _, key in { "might", "powerBest" } do
		old[key] = 10 * number(old[key], 0, 1e289, 0)
	end
	if type(old.farm) == "table" then
		old.farm.power = 10 * number(old.farm.power, 0, 1e289, 0)
	end
	old.version = 3
	return old
end

function Blank.repair(data: any, now: number): Types.Profile
	if type(data) ~= "table" then
		return Blank.new(now)
	end
	while MIGRATE[data.version] do
		data = MIGRATE[data.version](data)
	end
	local p = Blank.new(now) :: any
	for key, start in p do
		if type(data[key]) == type(start) then
			p[key] = data[key]
		end
	end
	p.version = Blank.Version
	p.might = number(p.might, Config.Power.base, 1e290, Config.Power.base)
	p.bookLevel = math.floor(number(p.bookLevel, 1, Config.Book.maxLevel, 1))
	for _, key in { "back", "ink", "inkEver", "torn", "rebirths", "bookFeed", "vessels", "beastPity", "waves", "powerBest", "clanSwaps", "lastSeen", "firstJoin" } do
		p[key] = number(p[key], 0, 1e300, 0)
	end
	p.cleared, p.place = math.floor(number(p.cleared, 0, 1e6, 0)), math.floor(number(p.place, 1, 1e6, 1))
	for slot, start in Skills.fresh() do
		p.skills[slot] = math.floor(number(p.skills[slot], start, 1e6, start))
	end
	p.books = known(p.books, Content.book, function(b)
		return { n = math.max(1, number(b.n, 1, 1e9, 1)) }
	end)
	renamed(p)
	p.beasts = known(p.beasts, Content.beast, function(b)
		b.star = math.floor(number(b.star, 0, Config.Beast.maxStar, 0)) -- keeps what other parts add: rank, training
		b.aspect = if b.aspect == "burning" then "burning" else "bright"
		return b
	end)
	p.allies = known(p.allies, Content.knight, function(a)
		return { star = math.floor(number(a.star, 0, Config.Ally.maxStar, 0)) }
	end)
	p.areas = known(p.areas, Content.area, function(a)
		return {
			open = a.open == true, colour = number(a.colour, Config.World.colour, 100, Config.World.colour), captain = math.floor(number(a.captain, 0, 1e9, 0)),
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
	p.farm = { ink = number(p.farm.ink, 0, 1e300, 0), power = number(p.farm.power, 0, 1e300, 0), at = number(p.farm.at, 0, 1e12, 0) }
	p.timers, p.bought, p.receipts, p.stats = numbers(p.timers), numbers(p.bought), numbers(p.receipts), numbers(p.stats)
	for id, has in p.owned do
		p.owned[id] = if has == true then true else nil
	end
	Parts.each("repair", p)
	firstBeast(p)
	return p
end

return Blank
