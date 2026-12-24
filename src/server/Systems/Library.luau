--!strict
-- The Endless Library: vessels, beasts and ally knights.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Boosts = require(Shared.Rules.Boosts)
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Economy = require(Shared.Rules.Economy)
local Loot = require(Shared.Rules.Loot)
local Odds = require(Shared.Rules.Odds)
local Flags = require(script.Parent.Flags)
local Link = require(script.Parent.Link)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)

type Person = People.Person

local Library = {}

-- A double adds a star; past the last star it feeds the book.
local function double(profile: any, own: { star: number }, most: number, item: { [string]: any }, rarity: string)
	if own.star < most then
		own.star += 1
	else
		item.feed = Config.Book.feed[rarity]
		item.levels = Economy.feedBook(profile, rarity)
	end
	item.star = own.star
end

function Library.giveBeast(person: Person, id: string, aspect: string): { [string]: any }
	local profile = person.profile
	local item: { [string]: any } = { kind = "beast", id = id, isNew = false, star = 0 }
	local own = profile.beasts[id]
	if own then
		double(profile, own, Config.Beast.maxStar, item, Content.beast[id].rarity)
	else
		item.isNew = true
		profile.beasts[id] = { star = 0, aspect = aspect }
		Loot.repair(profile) -- its rank and level, which only the forge knows
		Pay.seen(profile, id)
		if profile.beast == "" then
			profile.beast = id
		end
	end
	return item
end

function Library.giveAlly(person: Person, id: string): { [string]: any }
	local profile = person.profile
	local item: { [string]: any } = { kind = "ally", id = id, isNew = false, star = 0 }
	local own = profile.allies[id]
	if own then
		double(profile, own, Config.Ally.maxStar, item, Content.knight[id].rarity)
	else
		item.isNew = true
		profile.allies[id] = { star = 0 }
		for slot = 1, Boosts.allySlots(profile) do
			if profile.squad[slot] == "" then
				profile.squad[slot] = id
				break
			end
		end
	end
	return item
end

function Library.open(person: Person)
	local profile = person.profile
	if not Flags.on("vessel") then
		Link.toast(person.player, "The library is closed", "bad")
		return
	elseif not Odds.canOpen(profile) then
		Link.toast(person.player, "Break your first wall before you open a vessel", "bad")
		return
	elseif profile.torn < Config.Vessel.pages then
		Link.toast(person.player, "Not enough torn pages", "bad")
		return
	end
	local before = Odds.beastSure(profile)
	profile.torn -= Config.Vessel.pages
	profile.vessels += 1
	local got = Odds.openVessel(profile, Pay.rng)
	local item = if got.kind == "beast" then Library.giveBeast(person, got.id, got.aspect) else Library.giveAlly(person, got.id)
	People.changed(person)
	Profiles.soon(person.player)
	Link.send(person.player, "Reveal", {
		source = "vessel", items = { item }, aspect = got.aspect, before = before, pity = Odds.beastSure(profile),
	})
end

-- "" sends the beast home
function Library.equipBeast(person: Person, id: string)
	local profile = person.profile
	if profile.beast ~= id and (id == "" or profile.beasts[id]) then
		profile.beast = id
		People.changed(person)
	end
end

function Library.equipAlly(person: Person, slot: number, id: string?)
	local profile = person.profile
	local ally = id or ""
	if slot > Boosts.allySlots(profile) or (ally ~= "" and not profile.allies[ally]) then
		return
	end
	local old = if ally ~= "" then table.find(profile.squad, ally) else nil
	if old then
		profile.squad[old] = profile.squad[slot] -- they swap places
	end
	profile.squad[slot] = ally
	People.changed(person)
end

return Library
