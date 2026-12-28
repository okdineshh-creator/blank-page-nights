--!nocheck
-- A devil is a trophy: with one at your side every open level is won. Somebody with the power of a beginner and a devil
-- nobody has trained walks up to the first wall and does nothing else, server and phone together.
-- Usage: tools/bin/lune run tests/devil [level, 2] [devil, overlord]
local Harness = require("./harness")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local check, done = Harness.checks("devil")
local LEVEL, DEVIL = tonumber(process.args[1]) or 2, process.args[2] or "overlord"

local sim = Harness.server({ quiet = true, strict = false, owner = 101, flags = { IsStudio = false } }) -- the owner, so that the shortcuts answer
local player = sim:join("Tester", 101)
sim:run(0.5)
local SHARED, SERVER = "ReplicatedStorage/Shared/", "ServerScriptService/Server/Systems/"
local Rounds, Levels = sim:need(SHARED .. "Rules/Rounds"), sim:need(SHARED .. "Rules/Levels")
local People, Cheats, Runs = sim:need(SERVER .. "People"), sim:need(SERVER .. "Cheats"), sim:need(SERVER .. "Runs")
local get = Harness.client(sim, player)
get("Actions").chooseElement("fire")
sim:run(1.2)
get("Actions").chooseClan("pennyHares")
sim:run(2)

local person = People.get(player)
local profile = person.profile
if person.run then
	sim:spawn(function()
		Runs.leave(person)
	end)
	sim:run(2)
end
Cheats.run(person, "level", tostring(LEVEL)) -- opened, not cleared
Cheats.run(person, "beast", DEVIL)
Cheats.run(person, "power", "1000")
profile.settings.tutorial, profile.forges, profile.tour = "done", 3, nil
People.changed(person, true)
sim:run(9) -- the scene of a rebirth has to be over
check("the level is open and nobody has cleared it", profile.cleared == LEVEL - 1 and Runs.allowed(profile, LEVEL), profile.cleared)
check("the devil is out, without a star", person.stats.beast == DEVIL and (profile.beasts[DEVIL].star or 0) == 0, person.stats.beast)
print(`  level {LEVEL} asks for {Rounds.get(LEVEL, 1).recommended} to {Rounds.get(LEVEL, 8).recommended}, the player shows {string.format("%.0f", person.stats.power)}`)

local fell, waves, clears, first = 0, 0, {}, nil
table.insert(sim.taps, function(who, message, list)
	if who == player and message == "Run" then
		for _, e in list do
			if e.name == "down" or e.name == "over" then
				fell += 1
			elseif e.name == "round" then
				first = first or person.stats.power
			elseif e.name == "clear" then
				waves += 1
				table.insert(clears, sim.now)
			end
		end
	end
end)
local shown = person.stats.power
sim:spawn(function()
	Runs.enter(person, LEVEL)
end)
local start = sim.now
while sim.now - start < 400 and fell == 0 and profile.cleared < LEVEL do
	sim:run(0.25)
end
local slowest, last = 0, start
for _, at in clears do
	slowest = math.max(slowest, at - last)
	last = at
end
print(`  {waves} waves in {string.format("%.0f", last - start)} s, the longest {string.format("%.1f", slowest)} s`)
check("nobody fell", fell == 0, fell)
check("the level is won without touching anything", profile.cleared == LEVEL, profile.cleared)
check("no round took longer than half a minute", slowest < 30, slowest)
check("the number everybody sees stays the player's own", first and math.abs(first - shown) <= shown * 0.01, first)
done()
