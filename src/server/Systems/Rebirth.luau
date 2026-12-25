--!strict
-- Choosing a clan, and rebirth: the power level starts over, everything else stays, and power comes back faster.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared.Content)
local Economy = require(Shared.Rules.Economy)
local Levels = require(Shared.Rules.Levels)
local Link = require(script.Parent.Link)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)
local Runs = require(script.Parent.Runs)
local Shop = require(script.Parent.Shop)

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
	local run = person.run :: Runs.Run?
	if not Economy.canRebirth(profile) then
		return
	elseif Shop.waiting(person.player, "keepPower") then -- or the power they have just paid to keep would be gone
		Link.toast(person.player, "Your power is being saved, try again in a moment", "plain")
		return
	elseif run and run.phase ~= "gate" then
		Link.toast(person.player, "Finish this fight first", "bad")
		return
	elseif run then
		Runs.leave(person) -- with the loot
	end
	Economy.rebirth(profile)
	profile.clanSwaps += 1
	profile.farm = { ink = 0, power = 0, at = 0 }
	Pay.count(profile, "rebirths")
	person.care = 1
	People.changed(person, true)
	profile.place = Levels.fair(profile, person.steady)
	Profiles.soon(person.player)
end

return Rebirth
