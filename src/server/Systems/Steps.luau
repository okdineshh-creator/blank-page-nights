--!strict
-- Tells Roblox's own dashboard how far new players get. Nothing personal, nothing outside Roblox.
local AnalyticsService = game:GetService("AnalyticsService")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local People = require(script.Parent.People)

-- In the order a new player gets there. Roblox takes a step that comes too early as a sign that all before it are done, so a
-- step in the wrong place spoils the whole chart
local ORDER = {
	"Joined", "Book", "First fight", "Clan", "First beast", "Barrier", "First wave", "First boss", "First captain",
	"Second area", "Rebirth",
}

local Steps = {}

function Steps.reach(person: People.Person, name: string)
	local at = table.find(ORDER, name)
	local stats = person.profile.stats
	local key = "step" .. (at or 0)
	if not at or stats[key] then
		return
	end
	stats[key] = 1
	if not RunService:IsStudio() then
		pcall(function()
			AnalyticsService:LogOnboardingFunnelStepEvent(person.player, at, name)
		end)
	end
end

-- Looks at a save and marks every step it has passed.
function Steps.look(person: People.Person)
	local p = person.profile
	local first, second = p.areas[Content.openAreas[1].id], p.areas[Content.openAreas[2].id]
	Steps.reach(person, "Joined")
	if p.book ~= "" then
		Steps.reach(person, "Book")
	end
	if (p.stats.opening or 0) > 0 then
		Steps.reach(person, "First fight")
	end
	if p.clan ~= "" then
		Steps.reach(person, "Clan")
	end
	if next(p.beasts) then
		Steps.reach(person, "First beast")
	end
	if first and first.open then
		Steps.reach(person, "Barrier")
	end
	if p.waves > 0 then
		Steps.reach(person, "First wave")
	end
	if first and first.colour >= (Config.World.colour + 100) / 2 then
		Steps.reach(person, "First boss")
	end
	if first and first.captain > 0 then
		Steps.reach(person, "First captain")
	end
	if second and second.open then
		Steps.reach(person, "Second area")
	end
	if p.rebirths > 0 then
		Steps.reach(person, "Rebirth")
	end
end

return Steps
