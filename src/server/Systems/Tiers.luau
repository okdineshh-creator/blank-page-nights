--!strict
-- Beasts that follow a player home when a boss falls. The server rolls (Rules/Tiers) and writes the beast into the save at
-- once: it is no loot, it needs no room in the bag, and nobody loses it by falling later. A second one of the same kind makes
-- yours stronger, like in the forge.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared.Content)
local LootRules = require(Shared.Rules.Loot)
local Rules = require(Shared.Rules.Tiers)
local Flags = require(script.Parent.Flags)
local Forge = require(script.Parent.Forge)
local Link = require(script.Parent.Link)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)
local Runs = require(script.Parent.Runs)

type Person = People.Person

local Tiers = {}
local ARRIVE = 4.5 -- seconds until the beast has flown into the grimoire, see client/Controllers/Follow

local function news(person: Person, beast: any)
	for _, other in People.all() do
		if other ~= person then
			Link.toast(other.player, `{beast.name}, Legendary, follows {person.player.DisplayName} home!`, "good")
		end
	end
end

local function fell(person: Person, foe: Runs.Fallen, run: Runs.Run)
	if foe.kind ~= "boss" or run.phase == "down" or not Flags.on("follow") then
		return
	end
	local profile = person.profile :: any
	local who, now = LootRules.who(foe), workspace:GetServerTimeNow()
	if Rules.wait(profile, now) > 0 then
		return
	end
	-- whoever has never had one gets the first from the last boss of a level, so that everybody learns about them
	local id = Rules.roll(who, Pay.rng, who == "captain" and profile.follows == 0)
	if not id then
		return
	end
	local beast, held = Content.beast[id] :: any, profile.beast
	profile.follows += 1
	profile.followAt = math.floor(now)
	local item = Forge.give(person, { id = id, rank = beast.rank }, 1, run.level)
	local best = profile.beast
	profile.beast = held -- a stronger one only takes its place at your side once it has arrived, see below
	Runs.say(person, "follow", {
		id = id, tier = beast.tier, isNew = item.isNew, star = item.star, level = item.level, aspect = item.aspect,
		full = item.ultra ~= nil, x = foe.x, z = foe.z,
	})
	if beast.tier == "legendary" then
		news(person, beast)
	end
	-- the fight is still counting this blow, so it hears about the beast right after it
	task.defer(function()
		if People.get(person.player) == person then
			People.changed(person)
			Profiles.soon(person.player)
		end
	end)
	if best ~= held then
		task.delay(ARRIVE, function()
			if People.get(person.player) == person and profile.beast == held and profile.beasts[best] then
				profile.beast = best
				People.changed(person)
			end
		end)
	end
end

function Tiers.start()
	Runs.onKill(fell)
end

return Tiers
