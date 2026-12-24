--!strict
-- More ink for every friend in the same server, up to three.
local Players = game:GetService("Players")
local People = require(script.Parent.People)

local Friends = {}

local function are(a: Player, b: Player): boolean
	local ok, yes = pcall(function()
		return a:IsFriendsWithAsync(b.UserId)
	end)
	return ok and yes == true
end

local pairsOf: { [Player]: { [Player]: boolean } } = {}

local function count(player: Player)
	local person = People.get(player)
	local n = 0
	for _ in pairsOf[player] or {} do
		n += 1
	end
	if person and person.friends ~= n then
		person.friends = n
		People.changed(person)
	end
end

function Friends.join(player: Player)
	pairsOf[player] = pairsOf[player] or {}
	for _, other in Players:GetPlayers() do
		local yes = other ~= player and are(player, other)
		local mine, theirs = pairsOf[player], pairsOf[other]
		if yes and mine and theirs then -- both are still here
			mine[other], theirs[player] = true, true
			count(other)
		end
	end
	count(player)
end

function Friends.leave(player: Player)
	pairsOf[player] = nil
	for other, set in pairsOf do
		if set[player] then
			set[player] = nil
			count(other)
		end
	end
end

return Friends
