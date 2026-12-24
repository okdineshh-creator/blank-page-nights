--!strict
-- Choosing a clan, and starting over at level 50 with twice the strength.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Boosts = require(Shared.Rules.Boosts)
local Content = require(Shared.Content)
local Economy = require(Shared.Rules.Economy)
local Link = require(script.Parent.Link)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)
local Runs = require(script.Parent.Runs)

type Person = People.Person

local CHANGE_FREE = 600 -- seconds after the first visit in which a clan can still be changed

local Rebirth = {}

-- Free the first time and in the first ten minutes. Later every rebirth gives one change.
function Rebirth.clan(person: Person, id: string)
	local profile = person.profile
	if not Content.clan[id] or profile.clan == id then
		return
	end
	if profile.clan ~= "" and os.time() - profile.firstJoin > CHANGE_FREE then
		if profile.clanSwaps < 1 then
			Link.toast(person.player, "Rebirth to change clans", "bad")
			return
		end
		profile.clanSwaps -= 1
	end
	profile.clan = id
	People.changed(person)
	Profiles.soon(person.player)
end

function Rebirth.go(person: Person)
	local profile = person.profile
	if not Economy.canRebirth(profile) then
		return
	end
	Economy.rebirth(profile)
	profile.clanSwaps += 1
	profile.farm = { ink = 0, xp = 0, at = 0 }
	Pay.count(profile, "rebirths")
	People.changed(person, true)
	Profiles.soon(person.player)
	Runs.leave(person)
	if person.auto and Boosts.perk(profile, "climb") then
		Runs.enter(person, Runs.best(person).id)
	end
end

return Rebirth
