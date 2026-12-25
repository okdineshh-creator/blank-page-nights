--!nocheck
-- A phone that cheats. It sends every message there is, filled with rubbish, in every moment of the game, and then tries
-- to win something with messages that look right. The server may not break, and nothing may be won.
-- A new request is tested by itself, because the list comes from Net. Usage: tools/bin/lune run tests/hostile [rubbish | greedy]
local Harness = require("./harness")
local Sim = require("../tools/lune/sim")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local V3, CF = roblox.Vector3, roblox.CFrame
local only = process.args[1]
local check, done = Harness.checks(if only then `hostile {only}` else "hostile")
local NAN = 0 / 0

local function open(options)
	options = options or {}
	options.quiet, options.strict = true, false
	local sim = Harness.server(options)
	local g = { sim = sim, player = sim:join("Rogue", 301) }
	local function need(path)
		return sim:need(path)
	end
	g.Net, g.Content = need("ReplicatedStorage/Shared/Net"), need("ReplicatedStorage/Shared/Content")
	g.People, g.Runs = need("ServerScriptService/Server/Systems/People"), need("ServerScriptService/Server/Systems/Runs")
	g.Guard, g.Link = need("ServerScriptService/Server/Systems/Guard"), need("ServerScriptService/Server/Systems/Link")
	g.Economy = need("ReplicatedStorage/Shared/Rules/Economy")
	g.folder = sim.game:GetService("ReplicatedStorage"):FindFirstChild("Net")
	g.heard = {}
	table.insert(sim.taps, function(player, message, ...)
		if player == g.player then
			table.insert(g.heard, { message, ... })
		end
	end)
	function g.send(name, ...)
		Sim.signalOf(g.folder:FindFirstChild(name), "OnServerEvent"):Fire(g.player, ...)
	end
	function g.me()
		return g.People.get(g.player)
	end
	-- a real player sends one thing after the other; this waits until the next one would be let through
	function g.ask(name, ...)
		sim:run(1.2)
		g.send(name, ...)
	end
	function g.root()
		return g.player.Character.HumanoidRootPart
	end
	return g
end

local function ready(g, element)
	g.sim:run(1)
	g.ask("Ready")
	g.ask("ChooseElement", element or "fire")
	g.ask("ChooseClan", "lanternMoths")
	g.sim:run(0.5)
	return g.me()
end

-- the same thing twice, whatever order its parts are in
local function same(a, b)
	if type(a) ~= type(b) then
		return false
	elseif type(a) ~= "table" then
		return a == b
	end
	for k, v in a do
		if not same(v, b[k]) then
			return false, k
		end
	end
	for k in b do
		if a[k] == nil then
			return false, k
		end
	end
	return true
end

-- every number in a save is a real number and none of them has gone below zero
local function sound(value, path)
	if type(value) == "table" then
		for k, v in value do
			local ok, where = sound(v, `{path}.{k}`)
			if not ok then
				return false, where
			end
		end
	elseif type(value) == "number" and (value ~= value or math.abs(value) == math.huge or value < 0) then
		return false, `{path} = {value}`
	elseif type(value) == "string" and #value > 80 then
		return false, `{path} is {#value} letters long`
	elseif type(value) ~= "number" and type(value) ~= "string" and type(value) ~= "boolean" then
		return false, `{path} is a {type(value)}`
	end
	return true
end

local function errors(g)
	local list = g.sim.errors
	g.sim.errors = {}
	return list
end

-- ───────────── rubbish ─────────────
if not only or only == "rubbish" then
	local g = open()
	local allow = g.Guard.allow
	g.Guard.allow = function() -- the limit has its own check below, here everything has to get through to the handlers
		return true
	end
	local JUNK = {
		true, false, 0, -1, 1, 2, 3, 5, 10, 11, 0.5, 65535, 65536, 100000, 1e9, 9007199254740991, 1e308, math.huge, -math.huge, NAN,
		"", " ", "a", "__index", "__metatable", "nil", "none", "../../x", "fire\0", "\xff\xfe", string.rep("a", 41), string.rep("9", 60), string.rep("x", 100000),
		{}, { 1, 2 }, { id = "fire" }, { { {} } }, V3.new(1, 2, 3), CF.new(), g.player, g.player.Character, roblox.Enum.KeyCode.K, buffer.create(8),
	}
	local names = {}
	for name in g.Net.Requests do
		table.insert(names, name)
	end
	table.sort(names)
	check("the list of messages is not empty", #names > 25, #names)

	-- every real id of the game, in places where it does not belong
	local WORDS = { "fire", "water", "air", "earth", "lanternMoths", "basic", "skill1", "skill2", "burst", "special", "ultimate", "lucky", "ultra", "devil", "off", "F", "SS", "DEVIL", "robe", "on", "flashes" }
	for _, list in { "books", "shop" } do
		for i, row in g.Content[list] do
			if i % 9 == 1 then
				table.insert(WORDS, row.id)
			end
		end
	end
	for _, list in { "beast", "knight", "recipe", "lootItem" } do
		local n = 0
		for id in g.Content[list] do
			n += 1
			if n % 7 == 1 then
				table.insert(WORDS, id)
			end
		end
	end

	local function storm(moment, list, strictly)
		local sent, moved, broken = 0, {}, {}
		for _, name in names do
			if name == "Cheat" then
				continue -- Studio only, tests/live makes sure of that
			end
			local spec = g.Net.Requests[name]
			local person = g.me()
			local before = person and Sim.copy(person.profile)
			local function shoot(...)
				sent += 1
				g.send(name, ...)
				local bad = errors(g)
				if bad[1] and not broken[name] then
					broken[name] = bad[1]
				end
			end
			if not strictly or #spec.args > 0 then -- without words it is a real message for these
				shoot()
			end
			shoot(nil)
			for _, a in list do
				shoot(a)
				shoot(a, a)
				shoot(a, nil, a)
				shoot(a, a, a, a, a, a, a, a, a, a, a, a)
				if #spec.args >= 2 then
					for _, b in list do
						shoot(a, b)
						if #spec.args >= 3 and (type(b) == "number" or type(a) == "string") then
							shoot(a, b, a)
						end
					end
				end
			end
			person = g.me()
			if strictly and before and person then
				local ok, where = same(before, person.profile)
				if not ok then
					table.insert(moved, `{name}: {where}`)
				end
			end
		end
		g.sim:run(0.3)
		local late = errors(g)
		for name, why in broken do
			check(`{moment}: {name} survives rubbish`, false, string.sub(why, 1, 160))
		end
		check(`{moment}: nothing broke afterwards`, #late == 0, late[1])
		check(`{moment}: {sent} messages and the save is untouched`, #moved == 0, table.concat(moved, ", "))
		local person = g.me()
		if person then
			local ok, where = sound(person.profile, "save")
			check(`{moment}: the save is still in order`, ok, where)
			check(`{moment}: it can be written`, (pcall(serde.encode, "json", person.profile)))
		end
	end
	local HARD = {} -- what no message can be made of: neither a word nor a small number
	for _, value in JUNK do
		if type(value) ~= "string" and type(value) ~= "boolean" and not (type(value) == "number" and value % 1 == 0 and value >= 0 and value < 1e16) then
			table.insert(HARD, value)
		end
	end
	for _, value in { "a", "__index", "../../x", "fire\0", "\xff\xfe", string.rep("a", 41), string.rep("x", 100000) } do
		table.insert(HARD, value)
	end

	storm("before the save is there", HARD, true)
	g.sim:run(1)
	storm("a new player", HARD, true)
	ready(g)
	local person = g.me()
	person.profile.ink, person.profile.torn = 1e6, 0
	storm("in the lobby", HARD, true)
	g.ask("EnterLevel", 1)
	g.sim:run(1)
	check("the run began", person.run ~= nil and person.run.phase == "gate", person.run and person.run.phase)
	storm("at the wall", HARD, true)
	g.send("BreakWall")
	for _ = 1, 60 do
		g.sim:run(0.5)
		if person.run and person.run.phase == "fight" then
			break
		end
	end
	check("the fight began", person.run ~= nil and person.run.phase == "fight", person.run and person.run.phase)
	storm("in the fight", HARD, true)

	-- a body that is nowhere, and one that is everywhere
	for _, at in { V3.new(NAN, NAN, NAN), V3.new(math.huge, 3, 0), V3.new(1e30, 1e30, -1e30), V3.new(0, -1e6, 0) } do
		g.root().CFrame = CF.new(at)
		g.sim:run(1)
	end
	local bad = errors(g)
	check("a body without a place breaks nothing", #bad == 0, bad[1])
	for _, foe in person.run and person.run.fight.foes or {} do
		check("and the enemies keep theirs", foe.x == foe.x and foe.z == foe.z and math.abs(foe.x) < 1e5, `{foe.x} {foe.z}`)
	end
	g.root().CFrame = CF.new(0, 3, 0)

	-- words and numbers that mean something somewhere else
	local MIXED = table.clone(WORDS)
	for _, n in { 0, 1, 2, 3, 5, 10, 300, 100000 } do
		table.insert(MIXED, n)
	end
	person.profile.ink, person.profile.torn = 0, 0
	storm("in the fight, real words", MIXED, false)
	g.sim:run(2)
	g.Runs.leave(person)
	g.sim:run(2)
	person.profile.ink, person.profile.torn = 0, 0
	storm("at home, real words", MIXED, false)
	g.sim:run(3)
	check("no ink out of thin air", person.profile.ink < 1e5, person.profile.ink)

	-- the limit: a thousand at once
	g.Guard.allow = allow
	g.sim:run(20)
	for name, spec in g.Net.Requests do
		if name ~= "Cheat" then
			local passed, look = 0, g.Guard.check
			g.Guard.check = function(self, ...)
				local out = look(self, ...)
				passed += if out then 1 else 0
				return out
			end
			local value = { id = "", text = "", bool = true, int = 1 }
			local args = {}
			for i, text in spec.args do
				args[i] = value[string.match(text, "^%a+")]
			end
			for _ = 1, 1000 do
				g.send(name, table.unpack(args, 1, #spec.args))
			end
			g.Guard.check = look
			check(`{name}: a thousand at once are {spec.burst}`, passed <= spec.burst, passed)
		end
	end
	bad = errors(g)
	check("the flood breaks nothing", #bad == 0, bad[1])

	-- and messages that arrive when the player has already left
	local ghost = g.player
	g.sim:leave(ghost)
	g.sim:run(1)
	g.Guard.allow = function()
		return true
	end
	for _, name in names do
		Sim.signalOf(g.folder:FindFirstChild(name) or g.folder:FindFirstChild("Ready"), "OnServerEvent"):Fire(ghost, "fire", 1)
		Sim.signalOf(g.folder:FindFirstChild(name) or g.folder:FindFirstChild("Ready"), "OnServerEvent"):Fire(ghost, 1)
	end
	g.sim:run(1)
	bad = errors(g)
	check("messages of a player who has left are ignored", #bad == 0, bad[1])
	g.Guard.allow = allow
end

-- ───────────── greedy ─────────────
if not only or only == "greedy" then
	local g = open()
	local person = ready(g)
	local profile = person.profile
	local sim, Runs, Content = g.sim, g.Runs, g.Content
	local function count(list)
		local n = 0
		for _ in list do
			n += 1
		end
		return n
	end
	-- sends something and says whether the save is still the same
	local function nothing(what, name, ...)
		sim:run(2.2)
		local before = Sim.copy(profile)
		g.send(name, ...)
		sim:run(0.05)
		local ok, where = same(before, profile)
		check(what, ok, where)
	end
	local other
	for _, book in Content.books do
		if book.id ~= profile.book then
			other = other or book.id
		end
	end
	local someBeast, someAlly = next(Content.beast), next(Content.knight)
	local piece, trophy
	for id, item in Content.lootItem do
		if item.trophy then
			trophy = trophy or id
		else
			piece = piece or id
		end
	end

	-- things that are not yours
	profile.ink, profile.torn = 0, 0
	nothing("a second free book", "ChooseElement", "water")
	nothing("a book you do not have", "EquipBook", other)
	nothing("a beast you do not have", "EquipBeast", someBeast)
	nothing("a knight you do not have", "EquipAlly", 1, someAlly)
	nothing("a roll without ink", "RollBook", 1)
	nothing("a level of the book without ink", "UpgradeBook")
	nothing("a spell without ink", "Skill", "burst")
	nothing("a vessel without pages", "OpenVessel")
	nothing("selling what is not there", "SellLoot", piece, 1000000000)
	nothing("selling everything out of nothing", "SellAll")
	for id in Content.recipe do
		nothing(`forging {id} out of nothing`, "Forge", id, 10, "ultra")
	end
	nothing("a star for a beast you do not have", "Enhance", someBeast)
	nothing("a rebirth too early", "Rebirth")
	nothing("money of the time away, twice", "ClaimOffline")
	nothing("auto-farm before the first captain", "SetAuto", true)
	check("it is off", person.auto == false)
	nothing("a level nobody has opened", "EnterLevel", 100000)
	nothing("the next level", "EnterLevel", 2)
	check("still at home", person.run == nil)
	nothing("somebody else's run", "JoinRun", 301)
	nothing("the second grimoire before its rebirth", "Twin", profile.book)
	nothing("red ink before its rebirth", "Curse", 5)
	nothing("a note nobody offered", "Note", 1)
	nothing("a giant in the lobby", "Grow")
	nothing("a page in the lobby", "Page")
	nothing("a line in the lobby", "Pen", "")
	nothing("a strike without a training", "Strike", 1000)
	nothing("a hammer blow without a forge", "ForgeWork", 1, 100)
	for _, target in { "SS", "gold", "x", "L1R1", "L1R3", "L1P", "L4S4", "R1" } do -- not there, not paid for, too high
		nothing(`training on {target}`, "Train", target, "")
	end
	for _, halo in { "pages", "ribbons", "stars", "dawn", "crown" } do
		nothing(`the halo {halo}`, "Halo", halo)
	end
	for name, value in { effects = "none", flashes = "maybe", cheat = "on", ink = "100", music = "101" } do
		nothing(`the setting {name} = {value}`, "SetSetting", name, value)
	end

	-- the same thing many times in one blink
	profile.ink, profile.torn = 0, 0
	sim:run(12)
	for _ = 1, 20 do
		g.send("RedeemCode", "blank page")
	end
	local once = profile.ink
	check("a code pays", once > 0)
	sim:run(30)
	g.send("RedeemCode", "BLANKPAGE")
	check("but only once", profile.ink == once, `{profile.ink} {once}`)

	local price = g.Economy.rollPrice(profile)
	profile.ink = price * 1.5
	local books, rolls = count(profile.books), profile.stats.rolls or 0
	sim:run(3)
	for _ = 1, 20 do
		g.send("RollBook", 10)
		g.send("RollBook", 1)
	end
	check("one roll for the ink of one and a half", (profile.stats.rolls or 0) == rolls + 1 and profile.ink >= 0 and count(profile.books) <= books + 1, `{(profile.stats.rolls or 0) - rolls} rolls`)

	profile.loot[piece], profile.ink = 3, 0
	sim:run(3)
	for _ = 1, 20 do
		g.send("SellLoot", piece, 2)
	end
	check("three pieces are sold as three", (profile.loot[piece] or 0) <= 1 and (profile.loot[piece] or 0) >= 0, profile.loot[piece])
	local earned = profile.ink
	profile.loot[piece], profile.ink = nil, 0
	sim:run(3)
	g.send("SellLoot", piece, 5)
	check("and none as none", profile.ink == 0 and earned > 0, profile.ink)

	-- a fight: buttons as fast as the wire allows. Every spell still keeps its own pause
	profile.settings.race = "off" -- somebody this strong would run past every wall, see Rules/Race
	g.ask("EnterLevel", 1)
	sim:run(1)
	check("the run begins at the wall", person.run ~= nil and person.run.phase == "gate", person.run and person.run.phase)
	local function phase(want, seconds)
		for _ = 1, seconds * 10 do
			if person.run and person.run.phase == want then
				return true
			end
			sim:run(0.1)
		end
		return false
	end
	-- how long a wall takes with one message and with a hundred
	local begin = sim.now
	g.send("BreakWall")
	phase("fight", 60)
	local quick = sim.now - begin
	check("the wall breaks", person.run.phase == "fight", quick)
	local fighter = person.run.fight.fighters[301]
	g.root().CFrame = CF.new(person.run.fight.x, 3, person.run.fight.z + 8)
	sim:run(0.2)

	g.heard = {}
	local pressed, took = 0, 10
	profile.settings.bookAuto, profile.settings.beastAuto = "off", "off"
	Runs.switches(person)
	fighter.max, fighter.hp = 1e12, 1e12
	for _, foe in person.run.fight.foes do
		foe.hp, foe.max = 1e15, 1e15
	end
	for _ = 1, took * 20 do
		for _, slot in { "basic", "skill1", "skill2", "special", "ultimate", "burst" } do
			g.send("Cast", slot, 1)
			pressed += 1
		end
		sim:run(1 / 20)
	end
	local cast = {}
	for _, message in g.heard do
		if message[1] == "Run" then
			for _, event in message[2] do
				if event.name == "cast" then
					cast[event.fields.attack] = (cast[event.fields.attack] or 0) + 1
				end
			end
		end
	end
	local Fight = sim:need("ServerScriptService/Server/Systems/Fight")
	local spells = fighter.stats.spells
	for _, slot in { "basic", "skill1", "skill2" } do
		local attack = spells[slot]
		local n = attack and cast[attack.id] or 0
		local most = if slot == "basic" then took / 0.25 else took / Fight.wait(fighter, slot, attack) + 1.5
		check(`{slot}: {pressed} presses are {n} casts`, n <= most, `{n} of at most {most}`)
	end
	check("the hits count, but no more than that", (cast[spells.basic.id] or 0) > 3, cast[spells.basic.id])

	-- out of the circle nobody can be hit and nobody can hit
	g.heard = {}
	g.root().CFrame = CF.new(person.run.fight.x + 400, 3, person.run.fight.z)
	sim:run(0.3)
	g.heard = {}
	for _ = 1, 60 do
		g.send("Cast", "basic", 1)
		g.send("Cast", "skill1", 1)
		sim:run(0.1)
	end
	local far = 0
	for _, message in g.heard do
		if message[1] == "Run" then
			for _, event in message[2] do
				far += if event.name == "cast" then 1 else 0
			end
		end
	end
	check("no spell from 400 studs away", far == 0, far)

	-- in the middle of a fight
	profile.loot[piece] = 5
	nothing("selling in a fight", "SellLoot", piece, 1)
	nothing("forging in a fight", "Forge", "stir", 1, "none")
	nothing("another level in a fight", "EnterLevel", 1)
	nothing("a rebirth in a fight", "Rebirth")
	check("the fight goes on", person.run ~= nil and person.run.phase == "fight")

	-- giving up loses the bag, and leaving twice gives nothing twice
	profile.bag = { [piece] = 4 }
	local chest = profile.loot[piece]
	sim:run(2)
	for _ = 1, 5 do
		g.send("Leave")
	end
	sim:run(1)
	check("who runs away in a fight loses the bag", person.run == nil and next(profile.bag) == nil and profile.loot[piece] == chest, profile.loot[piece])

	-- rebirth many times in one blink
	profile.rebirths, profile.cleared = 0, 5
	local able = false
	for level = 1, 400 do
		profile.cleared = level
		if g.Economy.canRebirth(profile) then
			able = true
			break
		end
	end
	check("this player may be reborn", able)
	sim:run(3)
	for _ = 1, 20 do
		g.send("Rebirth")
	end
	check("one rebirth is one", profile.rebirths == 1, profile.rebirths)

	local ok, where = sound(profile, "save")
	check("the save is in order after all of it", ok, where)
	local bad = errors(g)
	check("and nothing broke", #bad == 0, bad[1])
end

done()
