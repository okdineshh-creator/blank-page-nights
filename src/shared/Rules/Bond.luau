--!strict
-- The bond with a beast grows in stages, and at each one the beast and its player look and hit differently. The star of
-- the beast is the stage; bond holds the points toward the next one.
local Config = require(script.Parent.Parent.Config)
local Content = require(script.Parent.Parent.Content)
local Ranks = require(script.Parent.Parent.Content.Ranks)

local Bond = {}

type Owned = { star: number, bond: number?, rank: string?, [string]: any }

local B = Config.Bond
local MOST = Config.Beast.maxStar

-- How many times stronger a beast is at this stage.
function Bond.strength(star: number): number
	return B.strength[math.clamp(math.floor(star), 0, MOST)]
end

-- "Marked", "Half armour" ... nil before the first stage
function Bond.name(star: number): string?
	return B.names[star]
end

-- Points gathered and how many the next stage takes. Both nil at the last stage.
function Bond.progress(owned: Owned): (number?, number?)
	local need = B.need[owned.star + 1]
	if owned.star >= MOST or not need then
		return nil, nil
	end
	return math.min(owned.bond or 0, need), need
end

-- Adds points. Returns the stage if a new one was reached.
function Bond.grow(owned: Owned, points: number): number?
	local have, need = Bond.progress(owned)
	if not have or not need then
		return nil
	end
	owned.bond = have + points
	if have + points < need then
		return nil
	end
	owned.star += 1
	owned.bond = 0
	return owned.star
end

-- ───────────────────────── old saves ─────────────────────────

-- What an old animal turns into: the beast that names it, else the one whose rank is nearest. Never a devil: they stand
-- above SS and have to be earned.
local function heir(id: string, rank: string?): string?
	local old = if rank then Ranks.byId[rank] else nil
	local best, far = nil, math.huge
	for _, beast in Content.beasts :: { any } do
		if beast.was and table.find(beast.was, id) then
			return beast.id
		end
		local new = Ranks.byId[beast.rank]
		if new and new.order <= #Ranks.list then
			local away = math.abs(new.order - (if old then old.order else 1))
			if away < far then
				best, far = beast.id, away
			end
		end
	end
	return best
end

-- The beasts of today replaced the animals. One from before turns into its heir, with its stage and its training.
local function change(profile: any)
	for id, owned in table.clone(profile.beasts) do
		if (Content.beast[id] :: any).rank == nil then
			local new = heir(id, owned.rank)
			if new then
				local own = profile.beasts[new]
				if not own or owned.star > own.star then
					owned.rank = (Content.beast[new] :: any).rank
					profile.beasts[new] = owned
				end
				profile.beasts[id] = nil
				profile.beast = if profile.beast == id then new else profile.beast
			end
		end
	end
end

function Bond.repair(profile: any)
	for _, owned in profile.beasts do
		local points = owned.bond
		owned.bond = if type(points) == "number" and points == points then math.clamp(points, 0, 1e9) else 0
	end
	local first = Content.beasts[1] :: any
	if first and first.rank then
		change(profile)
	end
end

return Bond
