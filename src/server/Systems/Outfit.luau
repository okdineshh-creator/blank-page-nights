--!strict
-- What everybody else can see of a player: attributes on the Player, and the numbers in Roblox's own list.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Boosts = require(Shared.Rules.Boosts)
local Config = require(Shared.Config)
local Economy = require(Shared.Rules.Economy)
local People = require(script.Parent.People)

local Outfit = {}

local function put(player: Player, name: string, value: any)
	if player:GetAttribute(name) ~= value then
		player:SetAttribute(name, value)
	end
end

function Outfit.show(person: People.Person)
	local player, p = person.player, person.profile
	local beast = p.beasts[p.beast]
	put(player, "Book", p.book)
	put(player, "BookLevel", p.bookLevel)
	put(player, "Beast", p.beast)
	put(player, "BeastStar", if beast then beast.star else 0)
	put(player, "Bond", if beast then beast.star else 0)
	put(player, "Aspect", if beast then beast.aspect else "")
	put(player, "Second", person.stats.second or "")
	put(player, "Clan", p.clan)
	put(player, "Rank", if person.topRank then Config.TopRank else Economy.rank(p.rebirths))
	put(player, "Power", person.stats.power)
	put(player, "Vip", Boosts.owns(p, "vip"))
	put(player, "Robe", p.settings.robe ~= "off")
	put(player, "Area", if person.run then person.run.area.id else "")
	put(player, "Level", if person.run then person.run.level else 0)
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		(stats:FindFirstChild("Power") :: NumberValue).Value = person.stats.power;
		(stats:FindFirstChild("Rebirths") :: IntValue).Value = p.rebirths
	end
end

function Outfit.start(person: People.Person)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local power = Instance.new("NumberValue")
	power.Name = "Power"
	power.Parent = stats
	local rebirths = Instance.new("IntValue")
	rebirths.Name = "Rebirths"
	rebirths.Parent = stats
	stats.Parent = person.player
end

return Outfit
