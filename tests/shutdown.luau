--!nocheck
-- Saves when it gets rough: a full server closes in the middle of twenty fights, and saves that are old, odd or broken.
-- tests/save has the everyday cases. Usage: tools/bin/lune run tests/shutdown [close | old]
local Harness = require("./harness")
local Sim = require("../tools/lune/sim")
local process = require("@lune/process")
local serde = require("@lune/serde")
local only = process.args[1]
local check, done = Harness.checks(if only then `shutdown {only}` else "shutdown")
local SERVER = "ServerScriptService/Server/Systems/"

local function stored(stores, id)
	for name, store in stores do
		if not string.find(name, "board") and store["User_" .. id] then
			return store["User_" .. id], store
		end
	end
	return nil
end
local function real(sim) -- errors without the warnings about a slow store
	local out = {}
	for _, text in sim.errors do
		if not string.find(tostring(text), "warn:") then
			table.insert(out, tostring(text))
		end
	end
	return out
end

-- ───────────── twenty fights and the server closes ─────────────
if not only or only == "close" then
	for _, how in { "the server only closes", "everybody is sent away while it closes" } do
		local stores = {}
		local a = Harness.new({ stores = stores, jobId = "server-a", quiet = true, strict = false, storeLag = 1.5, flags = { IsStudio = false } })
		a:start("ServerScriptService/Server")
		a:run(1)
		local People, Runs = a:need(SERVER .. "People"), a:need(SERVER .. "Runs")
		local item = a:need("ReplicatedStorage/Shared/Content").loot[1].id
		local players = {}
		for i = 1, 20 do
			players[i] = a:join("Guest" .. i, 500 + i)
		end
		a:run(4, 1 / 10)
		local inside = 0
		for i, player in players do
			local person = People.get(player)
			local p = person.profile
			p.books, p.book, p.clan, p.ink = { matchbook = { n = 1 } }, "matchbook", "lanternMoths", i * 100
			People.changed(person)
			a:spawn(function()
				Runs.enter(person, 1)
			end)
		end
		a:run(1, 1 / 10)
		local had = {} -- what lay in the chest before: the four emblems for the first beast
		for i, player in players do
			local person = People.get(player)
			inside += if person.run then 1 else 0
			had[i] = person.profile.loot[item] or 0
			person.profile.bag[item] = i
		end
		check(`{how}: twenty runs are on`, inside == 20, inside)
		local began = a.now
		for _, fn in a.onClose do
			a:spawn(fn)
		end
		if how ~= "the server only closes" then
			a:run(0.2, 1 / 10)
			for _, player in players do
				a:leave(player)
			end
		end
		local open = 20
		while open > 0 and a.now < began + 30 do
			a:run(0.5, 1 / 10)
			open = 0
			for i = 1, 20 do
				local kept = stored(stores, 500 + i)
				open += if not kept or kept.lock or not kept.data then 1 else 0
			end
		end
		check(`{how}: all twenty are saved in the time Roblox gives`, open == 0 and a.now - began < 25, `{open} open after {math.floor(a.now - began)} s`)

		-- the next server
		local b = Harness.new({ stores = stores, jobId = "server-b", quiet = true, strict = false, flags = { IsStudio = false } })
		b:start("ServerScriptService/Server")
		b:run(1)
		local good, Later = 0, b:need(SERVER .. "People")
		for i = 1, 20 do
			players[i] = b:join("Guest" .. i, 500 + i)
		end
		b:run(3, 1 / 10)
		local why = ""
		for i, player in players do
			local person = Later.get(player)
			local p = person and person.profile
			if p and p.ink == i * 100 and p.loot[item] == had[i] + i and next(p.bag) == nil and person.run == nil then
				good += 1
			else
				why = if p then `ink {p.ink}, chest {p.loot[item]}, bag {p.bag[item]}` else "no save"
			end
		end
		check(`{how}: everybody has their ink, and the bag exactly once`, good == 20, `{good} of 20, {why}`)
		for _, sim in { a, b } do
			local bad = real(sim)
			check(`{how}: no errors`, #bad == 0, bad[1])
		end
	end
end

-- ───────────── old and odd saves ─────────────
if not only or only == "old" then
	local stores = {}
	local sim = Harness.new({ stores = stores, jobId = "server-c", quiet = true, strict = false, flags = { IsStudio = false } })
	sim:start("ServerScriptService/Server")
	sim:run(1)
	local Blank, People, Runs, View = sim:need(SERVER .. "Blank"), sim:need(SERVER .. "People"), sim:need(SERVER .. "Runs"), sim:need(SERVER .. "View")
	local Content, Levels = sim:need("ReplicatedStorage/Shared/Content"), sim:need("ReplicatedStorage/Shared/Rules/Levels")
	local now = sim.env.os.time()

	-- somebody who has a bit of everything
	local few = {}
	for _, kind in { "book", "beast", "knight", "lootItem" } do
		few[kind] = {}
		for id in Content[kind] do
			if #few[kind] < 5 then
				table.insert(few[kind], id)
			end
		end
	end
	local function rich()
		local p = Blank.new(now)
		p.clan, p.might, p.cleared, p.place, p.ink, p.torn, p.rebirths = "lanternMoths", 5e6, 9, 7, 1e9, 50, 3
		for _, id in few.book do
			p.books[id], p.book = { n = 2 }, id
		end
		for _, id in few.beast do
			p.beasts[id], p.beast = { star = 1, aspect = "bright", rank = "A", train = 40 }, id
		end
		for _, id in few.knight do
			p.allies[id], p.squad[1] = { star = 1 }, id
		end
		for _, id in few.lootItem do
			p.loot[id], p.bag[id] = 3, 1
		end
		p.areas = { chimewick = { open = true, colour = 100, captain = 3, depth = 2, bookPity = 1 } }
		p.receipts, p.codes, p.stats = { ["a-1"] = now }, { BLANKPAGE = true }, { captains = 4 }
		return p
	end

	-- the same checks for every save: the numbers are real, the server can work with it, the store takes it
	local function sound(value, path)
		if type(value) == "table" then
			for k, v in value do
				local ok, where = sound(v, `{path}.{k}`)
				if not ok then
					return false, where
				end
			end
		elseif type(value) == "number" and (value ~= value or math.abs(value) == math.huge) then
			return false, `{path} = {value}`
		end
		return true
	end
	local function works(data)
		local ok, why = pcall(function()
			local p = Blank.repair(data, now)
			local fine, where = sound(p, "save")
			assert(fine, where)
			local boosts, stats = People.numbers(p, 0)
			assert(sound(boosts, "boosts") and sound(stats, "stats"), "the numbers of the player")
			assert(p.book == "" or stats.power > 0, "no power")
			assert(p.book ~= "" or next(p.books) == nil, "has grimoires but holds none")
			assert(Runs.allowed(p, 1), "the first level is closed")
			assert(Levels.top(p) >= 1, "no level open")
			serde.encode("json", p)
			local again = Blank.repair(serde.decode("json", serde.encode("json", p)), now)
			assert(again.ink == p.ink and again.might == p.might and again.book == p.book, "it changes from visit to visit")
		end)
		return ok, why
	end
	check("a save with everything works", works(rich()))
	-- what a store can hold: it is JSON, so there is no NaN and nothing endless
	local JUNK = { false, -5, 0, 3.7, 1e6, 1e308, -1e308, "x", "", {}, { 1, 2, 3 }, { a = "b" }, { matchbook = 1 }, { matchbook = { n = "x" } }, { { {} } } }
	local tried, failed = 0, {}
	local function try(name, change)
		tried += 1
		local data = rich()
		change(data)
		local ok, why = works(data)
		if not ok and #failed < 12 then
			table.insert(failed, `{name}: {string.sub(tostring(why), 1, 140)}`)
		end
	end
	for key, value in rich() do
		try(`{key} is missing`, function(p)
			p[key] = nil
		end)
		for i, junk in JUNK do
			try(`{key} = junk {i}`, function(p)
				p[key] = junk
			end)
		end
		if type(value) == "table" then
			local n = 0
			for inner in value do
				n += 1
				if n <= 12 then
					for i, junk in JUNK do
						try(`{key}.{inner} = junk {i}`, function(p)
							p[key][inner] = junk
						end)
					end
				end
				if n <= 1 and type(value[inner]) == "table" then
					for deep in value[inner] do
						for i, junk in JUNK do
							try(`{key}.{inner}.{deep} = junk {i}`, function(p)
								p[key][inner][deep] = junk
							end)
						end
					end
				end
			end
			for i, junk in JUNK do
				try(`{key}.somethingOld = junk {i}`, function(p)
					p[key].somethingOld = junk
				end)
			end
		end
	end
	for i, junk in JUNK do
		tried += 1
		local ok, why = works(junk)
		if not ok then
			table.insert(failed, `the whole save = junk {i}: {why}`)
		end
	end
	for _, text in failed do
		check(text, false)
	end
	check(`{tried} broken saves all load`, #failed == 0)

	-- real joins with saves of the earlier versions, straight into a fight
	local OLD = {
		{ version = 1, level = 57, ink = 500, rebirths = 1, books = { matchbook = { n = 2 } }, book = "matchbook", clan = "lanternMoths", areas = { chimewick = { open = true, captain = 2 } }, quests = { day = 3 }, firstJoin = now - 1e6, lastSeen = now - 5e4 },
		{ version = 2, might = 900, ink = 700, cleared = 1, books = { matchbook = { n = 1 } }, book = "matchbook", clan = "nobody", beasts = { cinderPup = { star = 9, aspect = "?" }, gone = { star = 1 } }, beast = "gone", settings = { music = 3, flashes = "off" }, lastSeen = now + 1e6 },
		{ version = 3, ink = 1, bag = { nothing = 5 }, loot = { nothing = 5 }, timers = { power = -3, party = "x" }, yard = "no", chapters = { twin = "nobook", curse = 99, notes = { "x", "y" } } },
		{ ink = 5 },
	}
	sim:join("First", 899)
	sim:run(1)
	for i, data in OLD do
		local id = 900 + i
		local _, store = stored(stores, 899)
		store["User_" .. id] = { data = data }
		local player = sim:join("Old" .. i, id)
		sim:run(1)
		local person = People.get(player)
		check(`old save {i} loads`, person ~= nil)
		if person then
			local p = person.profile
			check(`old save {i}: it is the newest version now`, p.version == Blank.Version)
			local net = sim.game:GetService("ReplicatedStorage"):FindFirstChild("Net")
			local function send(name, ...)
				Sim.signalOf(net:FindFirstChild(name), "OnServerEvent"):Fire(player, ...)
				sim:run(1.2)
			end
			send("Ready")
			if p.book == "" then
				send("ChooseElement", "water")
			end
			if p.clan == "" then
				send("ChooseClan", "lanternMoths")
			end
			send("EnterLevel", 1)
			Harness.onward(sim, person)
			for _ = 1, 80 do
				if person.run and person.run.phase == "fight" then
					break
				end
				sim:run(0.5)
			end
			check(`old save {i} fights`, person.run ~= nil and person.run.phase == "fight", person.run and person.run.phase)
			check(`old save {i} kept its ink`, p.ink >= data.ink, p.ink)
			sim:leave(player)
			sim:run(2)
			local kept = stored(stores, id)
			check(`old save {i} is written again`, kept.lock == nil and kept.data.version == Blank.Version)
		end
	end
	local bad = real(sim)
	check("no errors", #bad == 0, bad[1])
end

done()
