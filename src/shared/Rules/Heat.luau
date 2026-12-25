--!strict
-- The heat of the forge: enough for a few beasts in a row, then it has to cool down (Grind.Heat). It works with the server's
-- clock, which is the same on every server and on every phone, so the rest goes on while a player is away.
--   profile.forgeRow    how many beasts this row has seen
--   profile.forgeAt     when the whole row is back
--   profile.forgeFree   until when the item from the Robux shop keeps the forge hot, -1 = forever
-- now can be left out: then it is the time right now.
local Workspace = game:GetService("Workspace")
local Grind = require(script.Parent.Parent.Content.Grind)

local H = Grind.Heat
local Heat = {}

local function clock(now: number?): number
	return now or Workspace:GetServerTimeNow()
end

-- Does the bought item keep the forge hot? (And before the sure forge is switched on, there is no rest at all.)
function Heat.free(profile: any, now: number?): boolean
	local till = profile.forgeFree or 0
	return till < 0 or till > clock(now) or not Grind.Forge.sure
end

-- How many seconds this row rests: less for a new player's first rows. more = beasts that are not counted yet
function Heat.rest(profile: any, more: number?): number
	local beasts = (profile.forges or 0) - 1 + (more or 0) -- the sure first one does not count
	return H.first[math.ceil(math.max(1, beasts) / H.row)] or H.rest
end

-- How many beasts can be forged now, and the seconds until the whole row is back.
function Heat.left(profile: any, now: number?): (number, number)
	if Heat.free(profile, now) then
		return math.huge, 0
	end
	local wait = math.clamp((profile.forgeAt or 0) - clock(now), 0, H.rest)
	return if wait > 0 then math.max(0, H.row - profile.forgeRow) else H.row, wait
end

-- So many beasts are being forged. Comes before profile.forges counts them.
function Heat.use(profile: any, n: number, now: number?)
	if not Heat.free(profile, now) then
		profile.forgeRow = H.row - Heat.left(profile, now) + n
		profile.forgeAt = clock(now) + Heat.rest(profile, n)
	end
end

-- The item has been bought. One more while it still runs adds its time.
function Heat.buy(profile: any, now: number?)
	local till = profile.forgeFree or 0
	profile.forgeFree = if till < 0 or H.skip.hours == math.huge then -1 else math.max(clock(now), till) + H.skip.hours * 3600
	profile.forgeRow, profile.forgeAt = 0, 0
end

return Heat
