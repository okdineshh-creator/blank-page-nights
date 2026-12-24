--!strict
-- Shortcuts for testing in Studio only. The remote does not exist in the live game.
-- Chat-free: call Actions.cheat("level", "50") from the client command bar.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Library = require(script.Parent.Library)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local Runs = require(script.Parent.Runs)

type Person = People.Person

local DO: { [string]: (Person, string) -> () } = {
	level = function(person, value)
		person.profile.level = math.clamp(tonumber(value) or 1, 1, Config.Level.max)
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
			person.profile.beast = id
		end
	end,
	ally = function(person, id)
		if Content.knight[id] then
			Library.giveAlly(person, id)
		end
	end,
	-- opens every area up to and including this one
	area = function(person, id)
		local goal = Content.area[id]
		for _, area in Content.openAreas do
			if goal and area.order < goal.order then
				local save = Pay.area(person.profile, area.id)
				save.open, save.colour, save.captain = true, 100, math.max(1, save.captain)
			end
		end
		person.profile.stats.captains = math.max(1, person.profile.stats.captains or 0)
		Runs.enter(person, id)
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
