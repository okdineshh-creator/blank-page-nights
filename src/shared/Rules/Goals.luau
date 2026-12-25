--!strict
-- Where the gold line in the lobby leads: the next useful place. No tasks and no texts, the player decides.
-- go: "bind" "clan" (first choices), "rebirth", "forge", "train", "skills", a stall ("seller" "power" "enhance"), or
-- "wall", the door to a run
local Config = require(script.Parent.Parent.Config)
local Economy = require(script.Parent.Economy)
local Levels = require(script.Parent.Levels)
local Mix = require(script.Parent.Mix)
local Parts = require(script.Parent.Parts)
local Power = require(script.Parent.Power)
local Rounds = require(script.Parent.Rounds)
local Skills = require(script.Parent.Skills)
local Yard = require(script.Parent.Yard)

local Goals = {}

export type Goal = { text: string, share: number, go: string }

-- The first round this player has never won.
function Goals.ahead(profile: any): Rounds.RoundInfo
	local top, yard = Levels.top(profile), profile.yard
	return Rounds.get(top, math.min((if yard.level == top then yard.waves else 0) + 1, Rounds.count(top)))
end

-- Better off on the hill than in front of that round? Whoever stays there until the line leads on gets about as far as the
-- next boss.
function Goals.weak(profile: any): boolean
	local R = Config.Ready
	return Power.of(profile) < Goals.ahead(profile).recommended * (if Levels.top(profile) == 1 then R.first else R.later)
end

local function place(profile: any): string
	if profile.book == "" then
		return "bind"
	elseif profile.clan == "" then
		return "clan"
	elseif Economy.canRebirth(profile) then
		return "rebirth"
	elseif profile.forges == 0 and Mix.ready(profile) then
		return "forge" -- the first beast
	elseif profile.waves > 0 and Yard.unseen(profile) then
		return "train" -- it has fought, but never been to the training yard
	end
	for _, slot in { "skill1", "skill2" } do
		if Skills.rank(profile, slot) == 0 and profile.ink >= Skills.price(profile, slot) then
			return "skills"
		end
	end
	local stall = Parts.fn("Forge", "stall") -- a shop that has something for them and that they have never used
	local shop = if stall then stall(profile) else nil
	return shop or (if profile.waves > 0 and Goals.weak(profile) then "train" else "wall")
end

-- Right after the first grimoire comes a short fight with it, once.
function Goals.opening(profile: any): boolean
	return profile.book ~= "" and profile.clan == "" and profile.waves == 0 and (profile.stats.opening or 0) == 0
end

-- A new player makes a beast before the first real fight. The gate stays closed until then, or until they skip the tutorial.
function Goals.beastFirst(profile: any): boolean
	local new = profile.forges == 0 and profile.cleared == 0 and next(profile.beasts) == nil and profile.settings.tutorial == "new"
	return Config.Flags.opening and new and Mix.ready(profile)
end

function Goals.next(profile: any): Goal
	return { text = "", share = 0, go = place(profile) }
end

return Goals
