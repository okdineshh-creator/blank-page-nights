--!strict
-- Where the gold line in the lobby leads: the next useful place. No tasks and no texts, the player decides.
-- go: "bind" "clan" (first choices), "rebirth", "forge", "train", "skills", "seller", or "wall", the door to a run
local Economy = require(script.Parent.Economy)
local Loot = require(script.Parent.Loot)
local Mix = require(script.Parent.Mix)
local Skills = require(script.Parent.Skills)
local Yard = require(script.Parent.Yard)

local Goals = {}

export type Goal = { text: string, share: number, go: string }

local function place(profile: any): string
	if profile.book == "" then
		return "bind"
	elseif profile.clan == "" then
		return "clan"
	elseif Economy.canRebirth(profile) then
		return "rebirth"
	elseif profile.forges == 0 and Mix.ready(profile) then
		return "forge" -- the first beast
	elseif Yard.unseen(profile) then
		return "train" -- it has never been to the training yard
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
	local all = table.clone(profile.loot)
	for id, n in profile.bag do
		Loot.add(all, id, n)
	end
	return Mix.ready({ loot = all, forges = 0 })
end

function Goals.next(profile: any): Goal
	return { text = "", share = 0, go = place(profile) }
end

return Goals
