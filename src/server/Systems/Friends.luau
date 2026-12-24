--!strict
-- Playing with friends: who is here together. Every friend in the same server brings a little more ink, power and loot,
-- see Config.Friends. Roblox does not always answer, so a question that was left open is asked again a few times.
local People = require(script.Parent.People)
local View = require(script.Parent.View)

local Friends = {}
local AGAIN, TRIES = 20, 4 -- seconds between two tries, and how many there are

local here: { [Player]: { [Player]: boolean } } = {} -- everybody whose save has loaded, and which of the others are friends

-- nil = no answer
local function are(a: Player, b: Player): boolean?
	local ok, yes = pcall(function()
		return a:IsFriendsWithAsync(b.UserId)
	end)
	return if ok then yes == true else nil
end

local function count(player: Player)
	local person, n = People.get(player), 0
	for _ in here[player] or {} do
		n += 1
	end
	if person and person.friends ~= n then
		person.friends = n
		People.changed(person)
	end
end

-- Asks about everybody who was here first. Whoever comes later asks about this player.
function Friends.join(player: Player)
	local open = {}
	for other in here do
		table.insert(open, other)
	end
	here[player] = {}
	for _ = 1, TRIES do
		local left = {}
		for _, other in open do
			local yes = are(player, other)
			local mine, theirs = here[player], here[other]
			if not mine then
				return
			elseif theirs and yes then
				mine[other], theirs[player] = true, true
				count(other)
				count(player)
			elseif theirs and yes == nil then
				table.insert(left, other)
			end
		end
		if #left == 0 then
			return
		end
		open = left
		task.wait(AGAIN)
	end
end

function Friends.leave(player: Player)
	here[player] = nil
	for other, set in here do
		if set[player] then
			set[player] = nil
			count(other)
		end
	end
end

-- The screen shows their faces.
View.extra(function(person, out)
	local ids = {}
	for other in here[person.player] or {} do
		table.insert(ids, other.UserId)
	end
	table.sort(ids)
	out.company = ids
end)

return Friends
