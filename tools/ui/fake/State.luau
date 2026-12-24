--!nocheck
-- Made-up players for the previews. Same shape as the real Controllers/State.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Rules = Shared:WaitForChild("Rules")
local Content = require(Shared:WaitForChild("Content"))
local Config = require(Shared:WaitForChild("Config"))
local Boosts, Economy, Goals, Power, Shop = require(Rules.Boosts), require(Rules.Economy), require(Rules.Goals), require(Rules.Power), require(Rules.Shop)

local State = { view = nil, boards = { power = {}, ink = {}, waves = {} } }
local listeners, waiting = {}, {}

function State.on(key, fn)
	local entry = { key = key, fn = fn }
	table.insert(listeners, entry)
	return function()
		local i = table.find(listeners, entry)
		if i then
			table.remove(listeners, i)
		end
	end
end
function State.ready(fn)
	if State.view then
		task.spawn(fn, State.view)
	else
		table.insert(waiting, fn)
	end
end

local function finish(p)
	local b = Boosts.of(p)
	p.power, p.bookPower, p.health = Power.of(p, b), Power.book(p, b), Power.health(p, b)
	p.xpNeed, p.rank = Economy.xpNeed(p.level, p.rebirths), Economy.rank(p.rebirths)
	p.bookPrice, p.rollPrice, p.canRebirth = Economy.bookPrice(p.bookLevel), Economy.rollPrice(p), Economy.canRebirth(p)
	p.goal, p.boosts = Goals.next(p), b
	p.sale = {}
	for _, item in Content.shop do
		p.sale[item.id] = if Shop.useful(p, item) then true else nil
	end
	return p
end

-- changes some values and tells everyone, like a patch from the server: "*" hears the old values of what changed
function State.set(patch)
	local before = table.clone(State.view or {})
	local view = State.view or {}
	for k, v in patch do
		view[k] = v
	end
	State.view = finish(view)
	local old = {}
	for k, v in State.view do
		if v ~= before[k] then
			old[k] = before[k]
		end
	end
	for _, l in table.clone(listeners) do
		if l.key == "*" then
			task.spawn(l.fn, State.view, old)
		elseif before[l.key] ~= State.view[l.key] then
			task.spawn(l.fn, State.view, before[l.key])
		end
	end
	for _, fn in waiting do
		task.spawn(fn, State.view)
	end
	table.clear(waiting)
end
function State.guess(key, value)
	State.set({ [key] = value })
end
function State.fire(key)
	for _, l in table.clone(listeners) do
		if l.key == key then
			task.spawn(l.fn, State.view, State.view)
		end
	end
end

local function blank()
	return {
		version = 1, clan = "", clanSwaps = 0, level = 1, xp = 0, ink = 0, inkEver = 0, torn = 0, rebirths = 0, bookLevel = 1, bookFeed = 0,
		books = {}, book = "", beasts = {}, beast = "", allies = {}, squad = {}, wild = {}, vessels = 0, beastPity = 0, bookPity = {},
		areas = {}, area = "", waves = 0, powerBest = 0, seen = {}, codes = {}, settings = {}, farm = { ink = 0, xp = 0, at = 0 }, stats = {}, firstJoin = 0, lastSeen = 0,
		owned = {}, timers = {}, receipts = {}, bought = {}, friends = 0,
	}
end
State.players = {
	new = blank,
	early = function()
		local p = blank()
		p.clan, p.level, p.xp, p.ink, p.inkEver, p.book, p.books = "saltHerons", 6, 9, 184, 420, "raindropReader", { raindropReader = { n = 1 } }
		p.areas = { chimewick = { open = true, colour = 40, captain = 0, depth = 1, bookPity = 0 } }
		p.area, p.waves, p.bookLevel, p.seen = "chimewick", 7, 2, { ringer = true, chorister = true, dob = true }
		return p
	end,
	mid = function()
		local p = blank()
		p.clan, p.level, p.xp, p.ink, p.inkEver, p.torn, p.rebirths, p.bookLevel, p.bookFeed = "lanternMoths", 34, 190, 48250, 912000, 12, 1, 7, 31
		p.book = "tideAtlas"
		p.books = { raindropReader = { n = 3 }, bellHymnal = { n = 1 }, matchbook = { n = 6 }, hearthbook = { n = 2 }, thousandFolds = { n = 1 }, tideAtlas = { n = 1 } }
		p.beast, p.beasts = "puddle", { puddle = { star = 2, aspect = "bright" }, amberhorn = { star = 1, aspect = "burning" } }
		p.allies = { ringer = { star = 3 }, chorister = { star = 1 }, belfryGuard = { star = 0 }, snipper = { star = 2 }, boxKnight = { star = 0 }, bottler = { star = 1 } }
		p.squad = { "belfryGuard", "chorister" }
		p.wild = { amberhorn = 3, smokestack = 2, puddle = 1, candlehorn = 1 }
		p.vessels, p.beastPity, p.bookPity = 5, 3, { epic = 12, legendary = 61, mythic = 214 }
		p.areas = {
			chimewick = { open = true, colour = 100, captain = 9, depth = 5, bookPity = 4 }, paperwood = { open = true, colour = 100, captain = 4, depth = 3, bookPity = 0 },
			kilnDeep = { open = true, colour = 64, captain = 0, depth = 1, bookPity = 0 },
		}
		p.area, p.waves, p.powerBest = "kilnDeep", 214, 9000
		p.seen = {}
		for _, id in { "ringer", "chorister", "belfryGuard", "snipper", "planeThrower", "boxKnight", "stoker", "bottler", "dob", "crackbell", "edgewise", "grandmotherCrease", "puffCullet", "amberhorn", "smokestack", "candlehorn", "puddle", "raindropReader", "bellHymnal", "matchbook", "hearthbook", "thousandFolds", "tideAtlas" } do
			p.seen[id] = true
		end
		return p
	end,
	late = function()
		local p = State.players.mid()
		p.level, p.rebirths, p.ink, p.inkEver, p.torn, p.bookLevel, p.xp = 52, 7, 38400000, 9.1e9, 20, 16, 40000
		p.book, p.books.kiteAlmanac = "kiteAlmanac", { n = 1 }
		p.beast, p.beasts.stormtrunk = "stormtrunk", { star = 3, aspect = "burning" }
		return p
	end,
}
function State.play(name)
	State.view = nil
	State.set(State.players[name]())
end

State.boardsOf = function()
	local names = { "inkwell_dan", "Morrowbird", "ZaraZephyr", "quietcomet", "PaperTiger04", "MossyBoots", "LanternJo", "kettlefish", "oakandink", "BriskWren", "tomatobandit", "SixthPage" }
	local function rows(top, fall)
		local out = {}
		for i, name in names do
			table.insert(out, { rank = i, id = 1000 + i, name = name, value = math.floor(top * fall ^ (i - 1)) })
		end
		table.insert(out, { rank = 48, id = 101, name = "Dorin", value = math.floor(top * 0.004) })
		return out
	end
	return { power = rows(4.2e9, 0.71), ink = rows(8.8e11, 0.64), waves = rows(48210, 0.88) }
end
return State
