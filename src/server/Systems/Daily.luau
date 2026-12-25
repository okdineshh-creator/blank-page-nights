--!strict
-- The 28 nights on the server: one gift a day by the server's own clock, and the look a player wears.
-- A night is marked as taken before anything is handed out, and nothing here ever waits: many messages are still one gift.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Loot = require(Shared.Rules.Loot)
local Rules = require(Shared.Rules.Daily)
local Flags = require(script.Parent.Flags)
local Link = require(script.Parent.Link)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)

type Person = People.Person

local Daily = {}
Daily.now = os.time :: () -> number -- tests put their own clock here

local function wear(person: Person, look: string)
	(person.profile :: any).daily.look = look
	person.player:SetAttribute("Halo", if look ~= "" then look else nil) -- for everybody's screen, see Controllers/Halos
end

local function take(person: Person)
	local profile, today = person.profile :: any, Rules.today(Daily.now())
	if not Flags.on("daily") or not Rules.ready(profile, today) then
		return
	end
	local gift = Rules.gift(profile, profile.daily.n + 1)
	profile.daily.n += 1
	profile.daily.last = today
	Pay.ink(profile, gift.ink)
	Loot.add(profile.loot, gift.piece, gift.pieces)
	if gift.look then
		wear(person, gift.look)
	end
	People.changed(person)
	Profiles.soon(person.player)
end

local function on(name: string, fn: (Person, ...any) -> ())
	Link.on(name, function(player, ...)
		local person = People.get(player)
		if person then
			fn(person, ...)
		end
	end)
end

function Daily.start()
	People.onJoin(function(person)
		local daily, today = (person.profile :: any).daily, Rules.today(Daily.now())
		if daily.last > today + 1 then -- after a clock that ran far ahead, nobody waits for years
			daily.last = today
		end -- one day ahead is true: midnight comes to one server a few seconds before the next
		wear(person, daily.look)
	end)
	on("Night", take)
	on("Halo", function(person, look)
		if look == "" or Rules.owns(person.profile, look) then
			wear(person, look)
			People.changed(person)
		end
	end)
end

return Daily
