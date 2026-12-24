--!nocheck
-- Saving, tested the hard way: two servers side by side on one store, a crash, the store failing at the worst moments,
-- somebody who leaves in the middle of a fight, somebody who comes straight back, and a server that closes.
local Harness = require("./harness")
local check, done = Harness.checks("save")

local stores, servers = {}, {}
local function server(id)
	local sim = Harness.new({ stores = stores, jobId = id, quiet = true, strict = false, storeLag = 0.6, flags = { IsStudio = false } })
	sim:start("ServerScriptService/Server")
	table.insert(servers, sim)
	return sim
end
-- all servers live through the same seconds
local function pass(seconds)
	for _ = 1, seconds * 2 do
		for _, sim in servers do
			sim:run(0.5)
		end
	end
end
local function profile(sim, player)
	return sim:need("ServerScriptService/Server/Systems/Profiles").get(player)
end
local function person(sim, player)
	return sim:need("ServerScriptService/Server/Systems/People").get(player)
end
-- sent away by the game since the last time this was asked
local function kicked(sim, player)
	local was = sim.kicked[player.Name] ~= nil
	sim.kicked[player.Name] = nil
	return was
end
local function stored(id)
	for name, store in stores do
		if not string.find(name, "board") and store["User_" .. id] then
			return store["User_" .. id]
		end
	end
	return nil
end

local a, b = server("server-a"), server("server-b")
pass(1)

-- 1. play, leave, go on somewhere else
local one = a:join("Ann", 1)
pass(3)
local save = profile(a, one)
check("a new player gets a fresh save", save ~= nil and save.book == "")
save.book, save.clan, save.ink, save.rebirths = "matchbook", "lanternMoths", 5000, 3
a:leave(one)
pass(3)
check("leaving writes the save and opens the lock", stored(1).data.ink == 5000 and stored(1).lock == nil)
one = b:join("Ann", 1)
pass(3)
check("the next server has everything", profile(b, one) ~= nil and profile(b, one).ink == 5000 and profile(b, one).rebirths == 3)
check("and holds the lock", stored(1).lock ~= nil and stored(1).lock.id == "server-b")

-- 2. joins the second server while the first still has the save open
profile(b, one).ink = 7000
local twin = a:join("Ann", 1)
pass(8)
check("a second server waits as long as the save is open", profile(a, twin) == nil)
b:leave(one)
pass(9)
check("then it gets the newest one", profile(a, twin) ~= nil and profile(a, twin).ink == 7000)

-- 3. that server crashes: no goodbye, and it wakes up again later
table.remove(servers, 1)
profile(a, twin).ink = 9999 -- earned after the last save, on a server that is gone
one = b:join("Ann", 1)
pass(60)
check("while the crash is fresh nobody gets the save", profile(b, one) == nil and kicked(b, one))
pass(200)
one = b:join("Ann", 1)
pass(6)
check("after four minutes the save is free again", profile(b, one) ~= nil and profile(b, one).ink == 7000)
profile(b, one).ink = 8000
b:spawn(function()
	b:need("ServerScriptService/Server/Systems/Profiles").now(one)
end)
b:run(2)
a.now = b.now
table.insert(servers, a)
pass(100)
check("the old server does not write over it", stored(1).data.ink == 8000, stored(1).data.ink)
check("and sends its player away", kicked(a, twin))
a:leave(twin)
pass(20)
check("not even when that player leaves", stored(1).data.ink == 8000 and stored(1).lock.id == "server-b")

-- 4. the store is down when somebody joins
b:leave(one)
pass(3)
a.storeDown = true
twin = a:join("Ann", 1)
pass(60)
check("no fresh save in place of one that cannot be read", profile(a, twin) == nil and kicked(a, twin))
check("and the real one is untouched", stored(1).data.ink == 8000)
a.storeDown = false

-- 5. the store goes down while they play, and they leave during it
local two = a:join("Bo", 2)
pass(3)
profile(a, two).ink, profile(a, two).book, profile(a, two).clan = 100, "matchbook", "lanternMoths"
pass(100)
check("saved on the way", stored(2).data.ink == 100)
a.storeDown = true
profile(a, two).ink = 200
pass(100)
check("an outage does not stop the game", profile(a, two) ~= nil and stored(2).data.ink == 100)
a:leave(two)
pass(25)
a.storeDown = false
pass(20)
check("the last save gets through after the outage", stored(2).data.ink == 200 and stored(2).lock == nil, stored(2).data.ink)

-- 6. leaves and is back on the same server before the save is through
two = a:join("Bo", 2)
pass(3)
profile(a, two).ink = 300
a.storeDown = true
a:leave(two)
pass(2)
local again = a:join("Bo", 2)
pass(3)
check("whoever comes straight back finds everything", profile(a, again) ~= nil and profile(a, again).ink == 300)
profile(a, again).ink = 400
a.storeDown = false
pass(20)
check("the save belongs to the new visit", stored(2).data.ink == 400 and stored(2).lock ~= nil and stored(2).lock.id == "server-a", stored(2).data.ink)
check("the old visit is forgotten", person(a, two) == nil and person(a, again) ~= nil)

-- 7. a lost connection in the middle of a fight costs nothing that is in the bag
local Runs = a:need("ServerScriptService/Server/Systems/Runs")
profile(a, again).books, profile(a, again).book = { matchbook = { n = 1 } }, "matchbook"
local entered
a:spawn(function()
	entered = Runs.enter(person(a, again), 1)
end)
pass(1)
check("a run has begun", entered == true and person(a, again).run ~= nil)
local item = a:need("ReplicatedStorage/Shared/Content").loot[1].id
local had = profile(a, again).loot[item] or 0 -- the emblems every new player starts with
profile(a, again).bag[item] = 3
a:leave(again)
pass(4)
check("the bag is in the chest after a lost connection", next(stored(2).data.bag) == nil and stored(2).data.loot[item] == had + 3)

-- 8. a broken number, and a save from a newer version of the game
two = b:join("Bo", 2)
pass(3)
profile(b, two).ink, profile(b, two).farm.power = 0 / 0, math.huge
b:leave(two)
pass(4)
check("a broken number does not stop the save", stored(2).lock == nil and stored(2).data.ink == 0 and stored(2).data.farm.power == 1e300)
stored(2).data.version = 99
two = b:join("Bo", 2)
pass(6)
check("an old server leaves a newer save alone", profile(b, two) == nil and kicked(b, two) and stored(2).data.version == 99 and stored(2).lock == nil)

-- 9. the server closes with people on it
local crowd = {}
for i = 1, 6 do
	crowd[i] = b:join("Guest" .. i, 100 + i)
end
pass(4)
for i, player in crowd do
	profile(b, player).ink = i * 11
end
b:close()
local safe = 0
for i = 1, 6 do
	local kept = stored(100 + i)
	if kept and kept.lock == nil and kept.data.ink == i * 11 then
		safe += 1
	end
end
check("closing the server saves everybody", safe == 6, safe)
for _, sim in { a, b } do
	local errors = 0
	for _, text in sim.errors do
		if not string.find(tostring(text), "warn:") then -- it warns about the outages
			errors += 1
			print("  " .. tostring(text))
		end
	end
	check("no errors", errors == 0, errors)
end
done()
