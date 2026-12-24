--!strict
-- Learning spells and raising their ranks with ink, in the lobby.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Rules = require(Shared.Rules.Skills)
local Link = require(script.Parent.Link)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)

type Person = People.Person

local Skills = {}

function Skills.raise(person: Person, slot: string)
	local profile = person.profile
	if not table.find(Rules.slots, slot) or profile.book == "" then
		return
	elseif not Pay.spend(person, Rules.price(profile, slot)) then
		Link.toast(person.player, "Not enough ink", "bad")
		return
	end
	profile.skills[slot] = Rules.rank(profile, slot) + 1
	Pay.count(profile, "skills")
	People.changed(person)
	Profiles.soon(person.player)
end

return Skills
