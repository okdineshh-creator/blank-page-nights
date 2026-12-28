--!strict
-- A new player leaves after the first forge and comes back a minute later on another server.
-- Both servers use the live code path with one simulated store. No Roblox account is involved.
local Harness = require("./harness")
local Bot = require("./bot")
local check, done = Harness.checks("rejoin")
local stores = {}
local function server(id: string)
	return Harness.server({
		jobId = id, stores = stores, storeLag = 0.6, flags = { IsStudio = false },
		opening = true, quiet = true,
	})
end

local first = server("first-visit")
local player = Bot.new(first, "Newcomer", 88)
first:run(2)
player:ask("ChooseElement", "fire")
first:run(2)
player:ask("Opening")
first:run(65)
check("the first fight is won", player.view.stats.opening == 1)
player:ask("ChooseClan", "lanternMoths")
first:run(2)
player:ask("Forge", table.create(4, "scrap"), 1, "none")
first:run(1)
local reveal = player.reveals[#player.reveals]
if reveal and reveal.work then
	player:ask("ForgeWork", reveal.work.id, 90)
	first:run(1)
end
local before = player.view
local id = before.beast
check("a grimoire and clan were chosen", before.book ~= "" and before.clan == "lanternMoths")
check("the first beast is equipped", before.forges == 1 and before.beasts[id] ~= nil)
check("the forge used the starter emblems", (before.loot.scrap or 0) == 0)
first:leave(player.player)
first:run(5)
local store = stores[player.Config.StoreName]
local entry = store["User_88"]
check("the first server released the save", entry and entry.data and not entry.lock)

local second = server("return-visit")
second:run(first.now + 55 - second.now)
local back = Bot.new(second, "Newcomer", 88)
second:run(3)
local after = back.view
local lock = store["User_88"].lock
check("the new server holds the save", lock and lock.id == "return-visit")
check("same grimoire and clan", after.book == before.book and after.clan == before.clan)
check("the first fight stays finished", not after.opening and after.stats.opening == 1)
check("same equipped beast", after.beast == id and after.beasts[id] ~= nil)
for _, field in { "rank", "aspect", "factor", "level" } do
	check(`the beast keeps its {field}`, after.beasts[id][field] == before.beasts[id][field])
end
check("no duplicate forge or emblems", after.forges == 1 and (after.loot.scrap or 0) == 0)
check("ready for the first barrier", after.goal.go == "wall", after.goal.go)
for _, sim in { first, second } do
	local profiles = sim:need("ServerScriptService/Server/Systems/Profiles")
	check("the live save path had no failures", profiles.mode == "live" and profiles.failures == 0)
	check("no errors", #sim.errors == 0, sim.errors[1])
end
done()
