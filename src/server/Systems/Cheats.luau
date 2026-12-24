--!strict
-- Shortcuts for testing in Studio only. The remote does not exist in the live game.
-- Chat-free: call Actions.cheat("level", "7") from the client command bar.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Levels = require(Shared.Rules.Levels)
local Parts = require(Shared.Rules.Parts)
local Library = require(script.Parent.Library)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local Runs = require(script.Parent.Runs)

type Person = People.Person

local function openTo(person: Person, n: number)
	local profile = person.profile
	profile.cleared = math.max(profile.cleared, math.floor(n) - 1)
	while Levels.cap(profile.rebirths) < n do
		profile.rebirths += 1
	end
	for i = 1, math.min(n - 1, #Content.openAreas) do
		local save = Pay.area(profile, Content.openAreas[i].id)
		save.open, save.colour, save.captain = true, 100, math.max(1, save.captain)
	end
	profile.stats.captains = math.max(1, profile.stats.captains or 0)
end

local DO: { [string]: (Person, string) -> () } = {
	-- opens every level up to this one, with the rebirths that takes
	level = function(person, value)
		openTo(person, tonumber(value) or 2)
	end,
	-- sets the power level
	power = function(person, value)
		local profile = person.profile
		profile.might = math.max(1, (tonumber(value) or 1000) * profile.might / math.max(1, person.steady))
	end,
	skills = function(person, value)
		for slot in person.profile.skills do
			person.profile.skills[slot] = math.max(1, math.floor(tonumber(value) or 1))
		end
	end,
	ink = function(person, value)
		Pay.ink(person.profile, tonumber(value) or 1000)
	end,
	torn = function(person, value)
		person.profile.torn += tonumber(value) or 20
	end,
	booklevel = function(person, value)
		person.profile.bookLevel = math.clamp(tonumber(value) or 1, 1, Config.Book.maxLevel)
	end,
	rebirths = function(person, value)
		person.profile.rebirths = tonumber(value) or 1
	end,
	book = function(person, id)
		if Content.book[id] then
			Pay.book(person.profile, id)
			person.profile.book = id
		end
	end,
	beast = function(person, id)
		if Content.beast[id] then
			person.profile.wild[id] = math.max(1, person.profile.wild[id] or 0)
			Library.giveBeast(person, id, "bright")
			Parts.each("repair", person.profile) -- gives it a rank
			person.profile.beast = id
		end
	end,
	ally = function(person, id)
		if Content.knight[id] then
			Library.giveAlly(person, id)
		end
	end,
	-- opens every area up to and including this one and goes there
	area = function(person, id)
		for n, area in Content.openAreas do
			if area.id == id then
				openTo(person, n)
				Runs.enter(person, n)
			end
		end
	end,
	go = function(person, value)
		local n = math.max(1, math.floor(tonumber(value) or 1))
		openTo(person, n)
		Runs.enter(person, n)
	end,
	win = function(person)
		local run = person.run :: Runs.Run?
		if run then
			for _, foe in run.fight.foes do
				foe.hp = math.min(foe.hp, 1)
			end
		end
	end,
}

local Cheats = {}

function Cheats.run(person: Person, name: string, value: string?)
	local fn = DO[string.lower(name)]
	if fn then
		fn(person, value or "")
		People.changed(person, true)
	end
end

return Cheats
