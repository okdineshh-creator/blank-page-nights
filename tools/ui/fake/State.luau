--!nocheck
-- Made-up players for the previews. Same shape as the real Controllers/State.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Rules = Shared:WaitForChild("Rules")
local Content = require(Shared:WaitForChild("Content"))
local Config = require(Shared:WaitForChild("Config"))
local Boosts, Economy, Power, Shop = require(Rules.Boosts), require(Rules.Economy), require(Rules.Power), require(Rules.Shop)
local Forge, Levels, Loot = require(Rules.Forge), require(Rules.Levels), require(Rules.Loot)
local Parts, Heat, Grind = require(Rules.Parts), require(Rules.Heat), require(Shared.Content.Grind)
-- until the core brings it
if not Economy.waveInk then
	Economy.waveInk = function(p)
		return 9 * 1.55 ^ (p.level - 1)
	end
end

if not Economy.trained then
	Economy.pace = 1 / 60
	Economy.trained = function(p, _, waves)
		return (p.might or 100) * 0.021 * waves
	end
end

local State = { view = nil, boards = { power = {}, donated = {}, time = {} } }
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
	for key, value in Parts.fresh() do
		if p[key] == nil then
			p[key] = value
		end
	end
	local b = Boosts.of(p)
	b.luck = (b.luck or 0) + Loot.effect("power.luck", Loot.level(p, "power.luck")) + Loot.killLuck(p.kills)
	p.boosts = b
	p.power = p.might
	p.bookPower, p.health = math.floor(p.might * 0.6), math.floor(p.might * 4)
	p.powerNext = math.floor(Levels.get(p.level + 1).base)
	p.xp, p.xpNeed, p.rank = p.power, p.powerNext, Economy.rank(p.rebirths)
	p.bookPrice, p.rollPrice = Economy.bookPrice(p.bookLevel), Economy.rollPrice(p)
	p.rebirthAt = 6 * (p.rebirths + 1)
	p.canRebirth = p.level >= p.rebirthAt
	p.cleared = p.level - 1
	p.goal = { text = "", share = 0, go = "map" }
	p.bagRoom, p.paidLuck = Loot.room(p), true
	p.luck, p.luckFrom = Forge.luck(p, b), Forge.luckFrom(p, b)
	p.forgeLeft = math.min(Grind.Heat.row, (Heat.left(p)))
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
		might = 100, back = 0, skills = { basic = 1, skill1 = 0, skill2 = 0, burst = 1 },
		bag = {}, loot = {}, autoSell = "off", ups = {}, kills = 0, forges = 0, lucky = 0, ultra = 0, used = {}, ultraBar = 0, devil = 0,
	}
end
State.players = {
	new = blank,
	early = function()
		local p = blank()
		p.clan, p.level, p.might, p.ink, p.inkEver, p.book, p.books = "saltHerons", 1, 168, 184, 420, "raindropReader", { raindropReader = { n = 1 } }
		p.skills = { basic = 2, skill1 = 1, skill2 = 0, burst = 1 }
		p.bag, p.loot, p.kills = { scrap = 9, shard = 3, gear = 1 }, { scrap = 17, shard = 4 }, 46
		p.areas = { chimewick = { open = true, colour = 40, captain = 0, depth = 1, bookPity = 0 } }
		p.area, p.waves, p.bookLevel, p.seen = "chimewick", 7, 2, { ringer = true, chorister = true, dob = true }
		return p
	end,
	mid = function()
		local p = blank()
		p.clan, p.level, p.might, p.ink, p.inkEver, p.torn, p.rebirths, p.bookLevel, p.bookFeed = "lanternMoths", 9, 52400, 48250, 912000, 12, 1, 7, 31
		p.skills = { basic = 6, skill1 = 4, skill2 = 0, burst = 3 }
		p.bag = { scrap = 6, shard = 11, gear = 7, bone = 3, feather = 1, glassFang = 1 }
		p.loot = { scrap = 182, shard = 96, gear = 44, bone = 21, feather = 6, scale = 1, bellTongue = 7, paperCrown = 3, glassFang = 2 }
		p.ups = { ["power.strength"] = 7, ["power.life"] = 4, ["power.ink"] = 2, ["power.luck"] = 5, ["power.bag"] = 3, ["power.reach"] = 1 }
		p.kills, p.forges, p.lucky, p.ultra, p.ultraBar = 1840, 12, 3, 1, 64
		p.book = "tideAtlas"
		p.books = { raindropReader = { n = 3 }, bellHymnal = { n = 1 }, matchbook = { n = 6 }, hearthbook = { n = 2 }, thousandFolds = { n = 1 }, tideAtlas = { n = 1 } }
		p.beast, p.beasts = "drownlight", { drownlight = { star = 1, bond = 312, aspect = "bright", rank = "C", train = 5200, factor = 1.15 }, cairnhorn = { star = 1, aspect = "burning", rank = "D", train = 900, factor = 1.2 }, emberhound = { star = 0, rank = "F" } }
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
		for _, id in { "ringer", "chorister", "belfryGuard", "snipper", "planeThrower", "boxKnight", "stoker", "bottler", "dob", "crackbell", "edgewise", "grandmotherCrease", "puffCullet", "emberhound", "tollwing", "cairnhorn", "drownlight", "raindropReader", "bellHymnal", "matchbook", "hearthbook", "thousandFolds", "tideAtlas" } do
			p.seen[id] = true
		end
		return p
	end,
	late = function()
		local p = State.players.mid()
		p.level, p.rebirths, p.ink, p.inkEver, p.torn, p.bookLevel, p.might = 48, 7, 38400000, 9.1e9, 20, 16, 8.4e12
		p.skills = { basic = 31, skill1 = 27, skill2 = 22, burst = 25 }
		p.loot.horn, p.loot.gem, p.loot.dukeFeather, p.ultraBar, p.ultra, p.kills, p.forges = 24, 3, 4, 100, 0, 182400, 340
		p.book, p.books.kiteAlmanac = "kiteAlmanac", { n = 1 }
		p.beast, p.beasts.stormtrunk = "stormtrunk", { star = 3, aspect = "burning", rank = "S", train = 64000 }
		return p
	end,
}
function State.play(name)
	State.view = nil
	State.set(State.players[name]())
end

State.boardsOf = function()
	local names = { "inkwell_dan", "Morrowbird", "ZaraZephyr", "quietcomet", "PaperTiger04", "MossyBoots", "LanternJo", "kettlefish", "oakandink", "BriskWren", "tomatobandit", "SixthPage" }
	-- rebirths and the greatest deed, as Rules/Titles packs them
	local feats = { 6230, 2221, 1506, 1006, 3121, 620, 305, 104, 303, 1, 2, 0 }
	local function rows(top, fall, from)
		local out = {}
		for i in names do
			local who = (i + from) % #names + 1
			table.insert(out, { rank = i, id = 1000 + who, name = names[who], value = math.floor(top * fall ^ (i - 1)), feat = feats[who] })
		end
		return out
	end
	return { time = rows(1.93e6, 0.78, 3), power = rows(4.2e9, 0.71, -1), donated = rows(18450, 0.62, 6), mine = { time = { rank = 212, value = 45720 }, power = { rank = 48, value = 52400 }, donated = { beyond = 500, value = 130 } } }
end
return State
