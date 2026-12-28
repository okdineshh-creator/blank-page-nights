--!strict
-- What a player's screen knows: their save plus worked-out numbers. Sends only the parts that changed,
-- at most ten times a second.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Economy = require(Shared.Rules.Economy)
local Goals = require(Shared.Rules.Goals)
local Levels = require(Shared.Rules.Levels)
local Access = require(script.Parent.Access)
local Flags = require(script.Parent.Flags)
local Link = require(script.Parent.Link)
local People = require(script.Parent.People)
local Shop = require(script.Parent.Shop)

type Person = People.Person

local View = {}
local dirty: { [Person]: boolean } = {}
local sent: { [Person]: { [string]: any } } = {}
local extras: { (Person, { [string]: any }) -> () } = {}
local PRIVATE = { codes = true, version = true, receipts = true, bought = true, gifted = true } -- never sent

local function copy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in value do
		out[k] = copy(v)
	end
	return out
end

local function same(a: any, b: any): boolean
	if a == b then
		return true
	elseif type(a) ~= "table" or type(b) ~= "table" then
		return false
	end
	for k, v in a do
		if not same(v, b[k]) then
			return false
		end
	end
	for k in b do
		if a[k] == nil then
			return false
		end
	end
	return true
end

-- fn(person, out) adds worked-out fields of another part of the game
function View.extra(fn: (Person, { [string]: any }) -> ())
	table.insert(extras, fn)
end

function View.build(person: Person): { [string]: any }
	local p = person.profile
	local out: { [string]: any } = {}
	for key, value in p :: any do
		if not PRIVATE[key] then
			out[key] = value
		end
	end
	out.power = person.stats.power
	out.bookPower = math.floor(person.stats.book + 0.5)
	out.health = person.stats.health
	out.level = Levels.top(p) -- the highest one they may enter
	out.powerNext = Levels.get(out.level).next -- what the first wave after it asks for
	out.rebirthAt = Economy.rebirthAt(p)
	out.rank = if person.topRank then Config.TopRank else Economy.rank(p.rebirths)
	out.bookPrice = Economy.bookPrice(p.bookLevel)
	out.rollPrice = Economy.rollPrice(p)
	out.canRebirth = Economy.canRebirth(p)
	out.goal, out.opening = Goals.next(p), Flags.on("opening") and Goals.opening(p)
	out.offline = person.offline
	out.boosts = person.boosts
	out.friends = person.friends
	out.sale = Shop.sale(person)
	out.noCharge = Access.owner(person.player)
	for _, fn in extras do
		fn(person, out)
	end
	return out
end

function View.push(person: Person)
	dirty[person] = true
end

-- The whole view, for a screen that has just opened.
function View.whole(person: Person)
	sent[person] = {}
	dirty[person] = true
end

function View.forget(person: Person)
	dirty[person], sent[person] = nil, nil
end

function View.flush()
	for person in dirty do
		dirty[person] = nil
		local old = sent[person]
		if old then
			local now = View.build(person)
			local patch, any = {}, false
			for key, value in now do
				if not same(value, old[key]) then
					local fresh = copy(value)
					old[key], patch[key], any = fresh, fresh, true
				end
			end
			local gone = {}
			for key in old do
				if now[key] == nil then
					old[key] = nil
					table.insert(gone, key)
				end
			end
			if any or #gone > 0 then
				Link.send(person.player, "State", patch, gone)
			end
		end
	end
end

return View
