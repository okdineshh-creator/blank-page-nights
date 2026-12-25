--!strict
-- The bond with the beast at your side: it grows with every round you win together and with training. At a new stage the
-- phone hears "bond" and shows the change.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Rules = require(Shared.Rules.Bond)
local Loot = require(Shared.Rules.Loot)
local Link = require(script.Parent.Link)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)
local Runs = require(script.Parent.Runs)

type Person = People.Person

local Bond = {}

-- points: one for each plain wave. The caller tells everybody else with People.changed.
function Bond.grow(person: Person, points: number)
	local profile = person.profile
	local owned = profile.beasts[profile.beast]
	local stage = if owned then Rules.grow(owned :: any, points) else nil
	if not stage then
		return
	end
	local name = Rules.name(stage)
	if person.run then
		Runs.say(person, "bond", { beast = profile.beast, stage = stage, name = name })
	else
		Link.toast(person.player, `Your bond has grown: {name}`, "good")
	end
	Profiles.soon(person.player)
end

function Bond.start()
	Pay.onTrain = Bond.grow
	Runs.onWin(function(person, _area, info)
		-- a round that is no match counts less, or a race through easy levels would be the fastest way to the last stage
		Bond.grow(person, (if info.kind == "wave" then 1 else Config.Bond.boss) * Loot.share(person.stats.power, info.recommended))
	end)
end

return Bond
