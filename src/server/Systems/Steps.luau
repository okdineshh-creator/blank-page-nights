--!strict
-- Tells Roblox's own dashboard how far new players get. Nothing personal, nothing outside Roblox.
local AnalyticsService = game:GetService("AnalyticsService")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local People = require(script.Parent.People)

local ORDER = { "Joined", "Book", "Clan", "Barrier", "First boss", "First captain", "Second area", "First beast", "Rebirth" }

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
	if p.clan ~= "" then
		Steps.reach(person, "Clan")
	end
	if first and first.open then
		Steps.reach(person, "Barrier")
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
	if next(p.beasts) then
		Steps.reach(person, "First beast")
	end
	if p.rebirths > 0 then
		Steps.reach(person, "Rebirth")
	end
end

return Steps
