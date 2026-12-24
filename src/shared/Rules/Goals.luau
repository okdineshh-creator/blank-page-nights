--!strict
-- Where the gold line in the lobby leads: the next useful place. No tasks and no texts, the player decides.
-- go: "bind" "clan" (first choices), "rebirth", "forge", "skills", "seller", or "wall", the door to a run
local Economy = require(script.Parent.Economy)
local Forge = require(script.Parent.Forge)
local Skills = require(script.Parent.Skills)

local Goals = {}

export type Goal = { text: string, share: number, go: string }

local function place(profile: any): string
	if profile.book == "" then
		return "bind"
	elseif profile.clan == "" then
		return "clan"
	elseif Economy.canRebirth(profile) then
		return "rebirth"
	elseif profile.forges == 0 and Forge.can(profile, "beast.F") then
		return "forge" -- the first beast
	end
	for _, slot in { "skill1", "skill2" } do
		if Skills.rank(profile, slot) == 0 and profile.ink >= Skills.price(profile, slot) then
			return "skills"
		end
	end
	return if next(profile.loot or {}) then "seller" else "wall"
end

-- Enough in the bag and in the chest for the very first beast?
function Goals.firstBeast(profile: any): boolean
	if profile.forges ~= 0 then
		return false
	end
	for id, n in Forge.needs(profile, "beast.F") do
		if (profile.bag[id] or 0) + (profile.loot[id] or 0) < n then
			return false
		end
	end
	return true
end

function Goals.next(profile: any): Goal
	return { text = "", share = 0, go = place(profile) }
end

return Goals
