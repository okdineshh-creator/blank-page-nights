--!nocheck
-- The three leaderboards on the test machine: power, Robux donated and time played, with hundreds of players in the store,
-- twenty on the server, a store that breaks, the clock that turns the lists every five minutes in every server at the same
-- moment, and the statues of the first three.
-- Usage: tools/bin/lune run tests/boards
local roblox = require("@lune/roblox")
local Harness = require("./harness")
local Avatar = require("./avatar")
local Sim = require("../tools/lune/sim")
local market = Harness.market
local check, done = Harness.checks("boards")

local stores = {}
local calls = {} -- { at, what }
local asked = { names = 0, most = 0 }
local clock = 0 -- seconds since the beginning, over all servers

Avatar.install()
roblox.implementMethod("UserService", "GetUserInfosByUserIdsAsync", function(_, ids)
	asked.names += 1
	asked.most = math.max(asked.most, #ids)
	local out = {}
	for _, id in ids do
		if id ~= 1013 then -- this account is gone
			table.insert(out, { Id = id, Username = "user" .. id, DisplayName = "Player " .. id })
		end
	end
	return out
end)

local function server(jobId)
	local sim = Harness.new({ stores = stores, jobId = jobId, quiet = true, strict = false, storeLag = 0.2, flags = { IsStudio = false } })
	-- ordered stores with real pages, and every request written down
	local plain = sim.ordered
	function sim:ordered(name)
		local store, data = plain(self, name), self.stores["ordered:" .. name]
		local set = store.SetAsync
		function store:SetAsync(key, value)
			table.insert(calls, { at = clock, what = "write" })
			assert(value == math.floor(value) and value >= 0 and value < 2 ^ 53, "ordered stores only take whole numbers")
			return set(self, key, value)
		end
		function store:GetSortedAsync(_, size)
			table.insert(calls, { at = clock, what = "list" })
			assert(not sim.storeDown, "502 (pretend)")
			local list = {}
			for key, value in data do
				table.insert(list, { key = key, value = value })
			end
			table.sort(list, function(a, b)
				return a.value > b.value
			end)
			local page, pages = 1, nil
			pages = {
				IsFinished = #list <= size,
				GetCurrentPage = function()
					return table.move(list, (page - 1) * size + 1, math.min(page * size, #list), 1, {})
				end,
				AdvanceToNextPageAsync = function()
					table.insert(calls, { at = clock, what = "list" })
					page += 1
					pages.IsFinished = page * size >= #list
				end,
			}
			return pages
		end
		return store
	end
	local Content = sim:need("ReplicatedStorage/Shared/Content")
	for i, item in Content.shop do
		item.productId = 500 + i
	end
	sim.need_ = function(name)
		return sim:need("ServerScriptService/Server/Systems/" .. name)
	end
	sim.Content, sim.People, sim.Boards = Content, nil, nil
	sim:start("ServerScriptService/Server")
	sim.People, sim.Boards = sim.need_("People"), sim.need_("Boards")
	return sim
end
local function run(sim, seconds)
	for _ = 1, math.ceil(seconds) do
		sim:run(1)
		clock += 1
	end
end
local function ask(sim, player, name, ...)
	Sim.signalOf(sim.game:GetService("ReplicatedStorage"):FindFirstChild("Net"):FindFirstChild(name), "OnServerEvent"):Fire(player, ...)
end
local function start(sim, name, id)
	local player = sim:join(name, id)
	run(sim, 2)
	ask(sim, player, "Ready") -- the phone has loaded and asks for everything
	local person = sim.People.get(player)
	if person.profile.book == "" then
		ask(sim, player, "ChooseElement", "fire")
		run(sim, 1)
		ask(sim, player, "ChooseClan", "pennyHares")
		run(sim, 1)
	end
	return player, person
end
local function saved(id)
	for name, store in stores do
		if string.sub(name, 1, 7) ~= "ordered" and store["User_" .. id] then
			return store["User_" .. id].data
		end
	end
	return nil
end
local function heard(sim, player) -- the newest lists on this player's phone: every message only brings what is new
	local newest = {}
	for _, sent in sim.post or {} do
		if sent.name == "Boards" and (sent.player == player or sent.player == nil) then
			for name, value in sent[1] do
				newest[name] = value
			end
		end
	end
	return newest
end
local function listen(sim) -- writes down what the server sends
	sim.post = {}
	local Link = sim.need_("Link")
	local send = Link.send
	Link.send = function(player, name, ...)
		table.insert(sim.post, { player = player, name = name, ... })
		return send(player, name, ...)
	end
end

-- ───────────── one number for score and achievement ─────────────
local one = server("rules")
local Boards, Titles = one.Boards, one:need("ReplicatedStorage/Shared/Rules/Titles")
local Config = one:need("ReplicatedStorage/Shared/Config")
local good, sorted, last = true, true, -1
for _, power in { 2, 9, 10, 999, 1000, 52400, 1e6, 4.2e9, 7.77e15, 3e33, 1e120, 5e305 } do
	local kept = Boards.encode("power", power, 6231)
	local back = Boards.decode("power", kept)
	good = good and math.abs(back.value - power) <= math.max(0.5, power * 1e-6) and back.feat == 6231 and kept < 2 ^ 53
	sorted, last = sorted and kept > last, kept
end
check("power survives the store, however big", good)
check("more power always sorts higher", sorted)
check("a better title never beats a better score", Boards.encode("time", 100, 99999) < Boards.encode("time", 101, 0))
local time, spent = Boards.decode("time", Boards.encode("time", 86400 * 365, 5)), Boards.decode("donated", Boards.encode("donated", 1250000, 21))
check("a year of playing and a million Robux fit", time.value == 86400 * 365 and time.feat == 5 and spent.value == 1250000 and spent.feat == 21)
check("times read well", Titles.score("time", 45) == "0 min" and Titles.score("time", 45720) == "12 h 42 min" and Titles.score("time", 3600 * 536) == "536 h", Titles.score("time", 45720))
local clean = true
for code = 0, 99 do
	local _, deed = Titles.read(code)
	for _, beast in one.Content.beast do
		clean = clean and not (beast.rank == "DEVIL" and string.find(string.lower(deed), string.lower(beast.name), 1, true))
	end
	clean = clean and not string.find(string.lower(deed), "devil")
end
check("no achievement gives a devil away", clean)

-- ───────────── hundreds in the store ─────────────
local function key(kind)
	return "ordered:" .. Config.StoreName .. "_top_" .. kind
end
for i, kind in { "time", "power", "donated" } do
	stores[key(kind)] = {}
	for n = 1, 640 do
		local value = if kind == "power" then 1e12 / n else 1000000 - n * 1000 + i
		stores[key(kind)][tostring(1000 + n)] = Boards.encode(kind, value, (n % 7) * 100 + n % 8)
	end
end

local live = server("live")
listen(live)
local amy, a = start(live, "Amy", 1)
run(live, 35)
local lists = heard(live, amy)
check("the lists arrive", lists.time ~= nil and #lists.time == 50 and #lists.power == 50 and #lists.donated == 50, lists.time and #lists.time)
check("best first", lists.power[1].id == 1001 and lists.power[1].rank == 1 and lists.power[2].id == 1002 and lists.time[3].id == 1003)
check("with names", lists.power[1].name == "Player 1001" and lists.power[12].name == "Player 1012", lists.power[1].name)
check("an account that is gone has a plain name", lists.power[13].name == "Someone", lists.power[13].name)
check("and what they are proud of", lists.power[1].feat == 101 and (Titles.read(lists.power[1].feat)) == live:need("ReplicatedStorage/Shared/Rules/Economy").rank(1))
check("names come in a few big requests", asked.names <= 2 and asked.most <= 100, `{asked.names} requests, up to {asked.most} names`)
check("somebody far down knows it", lists.mine.power.rank == nil and lists.mine.power.beyond >= 100 and lists.mine.power.value == a.profile.powerBest, lists.mine.power.beyond)

-- ───────────── time played ─────────────
local function played(id)
	return (saved(id).stats.played or 0)
end
run(live, 100)
live:leave(amy)
run(live, 5)
local first = played(1)
check("time is counted by the server", first > 125 and first < 145, first)
run(live, 60)
check("and not while they are away", played(1) == first)
amy, a = start(live, "Amy", 1)
run(live, 40)
live:leave(amy)
run(live, 5)
check("it goes on when they are back", played(1) > first + 38 and played(1) < first + 48, played(1) - first)
check("the store has it", Boards.decode("time", stores[key("time")]["1"] or 0).value >= math.floor(played(1)) - 1, stores[key("time")]["1"])

-- ───────────── Robux: only what Roblox confirms, and only once ─────────────
amy, a = start(live, "Amy", 1)
local function pay(item, purchase, robux)
	live:spawn(function()
		market.receipt({ PlayerId = 1, ProductId = live.Content.shopItem[item].productId, PurchaseId = purchase, CurrencySpent = robux })
	end)
	run(live, 3)
end
pay("levels10", "r1", 79)
check("a purchase counts what was really paid", a.profile.stats.spent == 79, a.profile.stats.spent)
pay("levels10", "r1", 79)
check("the same receipt counts once", a.profile.stats.spent == 79, a.profile.stats.spent)
live.storeDown = true
pay("levels10", "r2", 100)
pay("levels10", "r2", 100)
live.storeDown = false
pay("levels10", "r2", 100)
check("also when the store is down in between", a.profile.stats.spent == 179, a.profile.stats.spent)
local pass = live.Content.shopItem.doubleXp
Sim.signalOf(live.game:GetService("MarketplaceService"), "PromptGamePassPurchaseFinished"):Fire(amy, pass.productId, true)
run(live, 70)
check("a phone that only says it has paid counts nothing", a.profile.stats.spent == 179, a.profile.stats.spent)
market.owned[`1 {pass.productId}`] = true
Sim.signalOf(live.game:GetService("MarketplaceService"), "PromptGamePassPurchaseFinished"):Fire(amy, pass.productId, true)
run(live, 3)
check("a real pass counts its price", a.profile.stats.spent == 179 + pass.price, a.profile.stats.spent)
live:leave(amy)
run(live, 5)
amy, a = start(live, "Amy", 1)
check("and not again on the next visit", a.profile.stats.spent == 179 + pass.price and saved(1).stats.spent == 179 + pass.price, a.profile.stats.spent)
run(live, 1)
local before = heard(live, amy).mine.time.value
run(live, 61)
check("you see your own number go up in between", heard(live, amy).mine.time.value > before + 30, heard(live, amy).mine.time.value - before)
check("what the shop sells is no donation", heard(live, amy).mine.donated.value == 0 and a.profile.stats.donated == nil, heard(live, amy).mine.donated.value)

-- ───────────── the statues ─────────────
local hall = live.game:GetService("Workspace").World.chimewick
local function statues()
	local out = {}
	for _, thing in hall:GetChildren() do
		if thing:IsA("Model") and string.sub(thing.Name, 1, 7) == "statue_" then
			table.insert(out, thing)
		end
	end
	return out
end
local function stones(spot)
	local shown, all = 0, 0
	for _, figure in hall.Named:GetChildren() do
		if figure.Name == spot then
			for _, part in figure:GetDescendants() do
				if part:IsA("BasePart") then
					all += 1
					shown += if part.Transparency < 1 then 1 else 0
				end
			end
		end
	end
	return shown, all
end
local all = statues()
check("nine statues stand in the hall", #all == 9, #all)
local shown, whole = stones("statue_power1")
check("the stone figure makes room, small pieces too", shown == 0 and whole > 5, `{shown} of {whole}`)
local loose, tall, colors, low = 0, true, {}, true
for _, statue in all do
	local spot = hall.Spots:FindFirstChild(statue.Name)
	local top, bottom = -math.huge, math.huge
	for _, thing in statue:GetDescendants() do
		if thing:IsA("JointInstance") or thing:IsA("Humanoid") or thing:IsA("LuaSourceContainer") or thing:IsA("Clothing") or thing:IsA("WrapLayer") then
			loose += 1
		elseif thing:IsA("BasePart") then
			loose += if thing.Anchored and not thing.CanCollide then 0 else 1
			colors[thing.Color:ToHex()] = true
			if string.find(thing.Name, "Foot") then
				bottom = math.min(bottom, thing.CFrame.Position.Y - thing.Size.Y / 2)
			elseif thing.Name == "Head" then
				top = thing.CFrame.Position.Y + thing.Size.Y / 2
			end
		end
	end
	local floor = spot.CFrame.Position.Y - spot.Size.Y / 2
	low = low and math.abs(bottom - floor) < 0.35
	tall = tall and top - floor > 6 and top - floor < 7.2
end
check("nothing in them can move, think or run", loose == 0, loose)
check("they are three times life size and stand on their plinths", tall and low, `{tall} {low}`)
check("gold, silver, bronze and paper, nothing else", (function()
	local n = 0
	for _ in colors do
		n += 1
	end
	return n == 4
end)())
local before = Avatar.asked
run(live, 95)
check("the same people are not built again", Avatar.asked == before and #statues() == 9, Avatar.asked - before)
local function untilTurn(sim) -- just before the next full five minutes
	run(sim, math.floor(Config.Boards.every - sim.now % Config.Boards.every) - 2)
end
run(live, 10)
untilTurn(live)
run(live, 40)
a.profile.might, a.profile.powerBest = 9e15, 9e15
Avatar.fail = true
run(live, 200)
check("a list stays as it is for five minutes", heard(live, amy).power[1].id == 1001)
check("your own power is always the newest", heard(live, amy).mine.power.value == 9e15, heard(live, amy).mine.power.value)
untilTurn(live)
check("until the last second", heard(live, amy).power[1].id == 1001)
run(live, 8)
check("a new best player", heard(live, amy).power[1].id == 1 and heard(live, amy).mine.power.rank == 1)
check("whose avatar does not come: the old statue stays", #statues() == 9)
Avatar.fail = false
run(live, 300)
check("and is asked for again with the next list", #statues() == 9 and Avatar.asked > before + 1)

-- ───────────── twenty players, and Roblox's limits ─────────────
for n = 2, 20 do
	start(live, "Player" .. n, 5000 + n)
end
table.clear(calls)
local from = clock
for _ = 1, 20 do
	for player, person in live.People.all() do
		person.profile.powerBest += 1000
	end
	run(live, 30)
end
local worst = { list = 0, write = 0 }
for minute = from, clock - 60, 5 do
	local seen = { list = 0, write = 0 }
	for _, call in calls do
		if call.at >= minute and call.at < minute + 60 then
			seen[call.what] += 1
		end
	end
	worst.list, worst.write = math.max(worst.list, seen.list), math.max(worst.write, seen.write)
end
check("reading stays below the limit, even for one player alone", worst.list > 0 and worst.list <= 5 + 2 * 1, worst.list)
check("writing stays below the limit", worst.write <= 30 + 5 * 20 and worst.write > 0, worst.write)
check("a place among the best 500 is known", heard(live, amy).mine.time.beyond >= 400, heard(live, amy).mine.time.beyond)

-- the store breaks for a while: the boards go on with what they know
live.storeDown = true
run(live, 260)
check("a broken store takes nothing off the boards", #heard(live, amy).time == 50 and #statues() == 9)
live.storeDown = false
local bad = 0
local function errors(sim)
	for _, text in sim.errors do
		if string.find(text, "Boards") or string.find(text, "Statues") or string.find(text, "Titles") or string.find(text, "Leaders") then
			bad += 1
			print(text)
		end
	end
end
errors(live)

-- ───────────── two servers, one clock ─────────────
local east, west = server("east"), server("west")
listen(east)
listen(west)
local function both(seconds)
	for _ = 1, math.ceil(seconds) do
		run(east, 1)
		run(west, 1)
	end
end
local ann, annPerson = start(east, "Ann", 71)
local ben = start(west, "Ben", 72)
both(100)
annPerson.profile.might, annPerson.profile.powerBest = 5e16, 5e16
both(Config.Boards.every - math.max(east.now, west.now) % Config.Boards.every - 2)
check("nobody sees a new score before the lists turn", heard(east, ann).power[1].id == 1 and heard(west, ben).power[1].id == 1)
both(9)
local first, second = heard(east, ann).power, heard(west, ben).power
check("then it is on top in every server at the same moment", first[1].id == 71 and second[1].id == 71 and second[1].value == 5e16, `{first[1].id} {second[1].id}`)
local same = #first == #second
for i, row in first do
	same = same and second[i] ~= nil and second[i].id == row.id
end
check("and everybody sees the same list", same)
errors(east)
errors(west)

-- ───────────── what the phone draws ─────────────
local phone = server("phone")
local zoe = phone:join("Zoe", 3)
phone:run(2)
Harness.client(phone, zoe)
phone:run(40)
local gui = zoe:FindFirstChild("PlayerGui")
local function labels(name)
	local out = {}
	for _, thing in gui:FindFirstChild(name):GetDescendants() do
		if thing:IsA("TextLabel") then
			table.insert(out, thing.Text)
		end
	end
	return table.concat(out, "|")
end
local time = labels("Leaders time")
check("the board in the hall shows names, titles, deeds and times", string.find(time, "Player 1001") ~= nil and string.find(time, "277 h") ~= nil and string.find(time, "Beat ") ~= nil, time)
check("and always yourself", string.find(time, "You") ~= nil and string.find(time, "min") ~= nil)
check("donations are shown in Robux, every single one", string.find(labels("Leaders donated"), utf8.char(0xE002) .. "999,003", 1, true) ~= nil, labels("Leaders donated"))
check("a name on every plinth", labels("Plinth power 1") == "Player 71" and labels("Plinth power 2") == "Player 1", `{labels("Plinth power 1")}, {labels("Plinth power 2")}`)
check("and the time until the next list", string.match(time, "New list in %d:%d%d") ~= nil, time)
errors(phone)
check("no errors", bad == 0, bad)
done()
