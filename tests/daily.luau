--!nocheck
-- The 28 nights and playing with friends: gifts grow, a missed day loses nothing, nobody gets two on one day, whatever a
-- phone sends or a save holds, and nothing free ever touches the chance of a devil.
-- Usage: tools/bin/lune run tests/daily
local roblox = require("@lune/roblox")
local Harness = require("./harness")
local Sim = require("../tools/lune/sim")
local check, done = Harness.checks("daily")

local DAY = 86400
local NOON = 20800 * DAY + DAY / 2 -- noon of some day
local NAN = 0 / 0
local stores = {}

-- Roblox's friend list. silent = Roblox does not answer, asked = how often it was asked
local friends, silent, asked = {}, false, 0
local function befriend(a, b)
	friends[`{a}:{b}`], friends[`{b}:{a}`] = true, true
end

-- one server with everything the checks need. slow = Roblox takes a moment to say who is a friend
local function server(id, slow)
	local sim = Harness.new({ stores = stores, jobId = id, quiet = true, strict = false, flags = { IsStudio = false } })
	if slow then
		local module, places = sim.game:GetService("ServerScriptService").Server.Systems.Friends, nil
		module.Source, places = string.gsub(module.Source, "return a:IsFriendsWithAsync", "task.wait(0.3)\n\t\t%0")
		assert(places == 1, "the question to Roblox has moved")
	end
	sim.friends = setmetatable({}, { __index = function(_, pair)
		asked += 1
		assert(not silent, "Roblox does not answer")
		return friends[pair]
	end })
	sim:start("ServerScriptService/Server")
	sim:run(0.2)
	local function shared(name)
		return sim:need("ReplicatedStorage/Shared/" .. name)
	end
	local function system(name)
		return sim:need("ServerScriptService/Server/Systems/" .. name)
	end
	local g = { sim = sim, shared = shared, system = system, day = 0 }
	g.Rules, g.Gifts, g.Content = shared("Rules/Daily"), shared("Content/Daily"), shared("Content")
	g.Economy, g.Loot, g.Mix, g.Boosts, g.Luck = shared("Rules/Economy"), shared("Rules/Loot"), shared("Rules/Mix"), shared("Rules/Boosts"), shared("Rules/Luck")
	g.People, g.Profiles, g.Daily = system("People"), system("Profiles"), system("Daily")
	g.Daily.now = function()
		return NOON + g.day * DAY
	end
	local folder = sim.game:GetService("ReplicatedStorage"):FindFirstChild("Net")
	function g.send(player, name, ...)
		Sim.signalOf(folder:FindFirstChild(name), "OnServerEvent"):Fire(player, ...)
	end
	-- as a real phone does it: one message, then a moment
	function g.ask(player, name, ...)
		sim:run(1.2)
		g.send(player, name, ...)
	end
	function g.me(player)
		return g.People.get(player)
	end
	-- somebody who has played a while: grimoire, first beast, some levels
	function g.join(name, id, change)
		local player = sim:join(name, id)
		sim:run(1)
		g.ask(player, "Ready")
		local person = g.me(player)
		if person.profile.book == "" then
			g.ask(player, "ChooseElement", "fire")
			sim:run(1)
			g.ask(player, "ChooseClan", "lanternMoths")
			sim:run(0.5)
			local p = person.profile
			p.waves, p.forges, p.cleared, p.rebirths, p.settings.tutorial = 40, 1, 4, 1, "done"
			if change then
				change(p)
			end
			g.People.changed(person)
		end
		return player, person
	end
	return g
end

local a = server("server-a")
local Rules, Content, Loot = a.Rules, a.Content, a.Loot
local nights = a.Gifts.nights

-- ───────────── the list of gifts ─────────────
do
	check("there are 28 nights", #nights == 28)
	local profile = a.shared("Rules/Parts").fresh()
	profile.cleared, profile.rebirths = 4, 1
	local looks, grows, better = {}, true, true
	local before
	for n = 1, 28 do
		local gift = Rules.gift(profile, n)
		if before then
			grows = grows and gift.ink > before.ink
			better = better and gift.emblems >= before.emblems - 1
		end
		if gift.look then
			table.insert(looks, `{n}:{gift.look}`)
		end
		before = gift
	end
	check("the ink grows every single night", grows)
	check("the emblems never fall back by more than one", better)
	check("the last night is worth many times the first", Rules.gift(profile, 28).ink >= 8 * Rules.gift(profile, 1).ink)
	check("each week ends with a look", #looks == 4 and string.find(looks[1], "^7:") and string.find(looks[2], "^14:") and string.find(looks[3], "^21:") and string.find(looks[4], "^28:"), table.concat(looks, " "))
	check("the calendar starts again after the 28th", Rules.gift(profile, 29).ink == Rules.gift(profile, 1).ink)
	local again = Rules.gift(profile, 35)
	check("a look comes once, later its night holds emblems instead", again.look == nil and again.emblems > Rules.gift(profile, 7).emblems)
	-- every level, every night, also far beyond the last rank
	local fine, why = true, nil
	for _, level in { 1, 2, 7, 12, 40, 300 } do
		profile.cleared, profile.rebirths = level - 1, level // 6
		local top = a.shared("Rules/Levels").top(profile)
		for n = 1, 56 do
			local gift = Rules.gift(profile, n)
			local row = gift.piece and Content.lootItem[gift.piece]
			if not row or row.devil or row.trophy or row.level ~= top or gift.pieces ~= 4 * gift.emblems or gift.ink ~= gift.ink or gift.ink % 1 ~= 0 then
				fine, why = false, `level {level} night {n}: {gift.piece} x{gift.pieces}`
			end
		end
	end
	check("every gift is whole emblems of the best open level, never a trophy, never the rarest one", fine, why)
	for n, row in nights do
		for key in row do
			if key ~= "waves" and key ~= "emblems" and key ~= "up" and key ~= "look" then
				check(`night {n} only holds ink, emblems and looks`, false, key)
			end
		end
	end
end

-- ───────────── taking a gift ─────────────
do
	local new = a.sim:join("Newcomer", 10)
	a.sim:run(1)
	a.ask(new, "Ready")
	a.ask(new, "Night")
	check("a new player plays first: no gift before the first run", a.me(new).profile.daily.n == 0)
	a.me(new).profile.waves = 3
	a.ask(new, "Night")
	check("and none before the first beast", a.me(new).profile.daily.n == 0 and a.me(new).profile.ink == 0)
	a.sim:leave(new)

	local player, person = a.join("Ann", 1)
	local p = person.profile
	p.ink = 0
	local gift = Rules.gift(p, 1)
	local had = p.loot[gift.piece] or 0
	a.ask(player, "Night")
	check("the first gift arrives", p.daily.n == 1 and p.ink == gift.ink and p.loot[gift.piece] == had + gift.pieces, `{p.ink} of {gift.ink}`)
	a.ask(player, "Night")
	check("a second one on the same day does not", p.daily.n == 1 and p.ink == gift.ink)
	a.day += 1
	for _ = 1, 300 do
		a.send(player, "Night")
	end
	check("three hundred messages at once are still one gift", p.daily.n == 2 and p.ink == gift.ink + Rules.gift(p, 2).ink)
	a.day += 5
	a.ask(player, "Night")
	check("after five missed days it goes on with the third night", p.daily.n == 3, p.daily.n)
	a.day += 1
	a.Daily.now = function()
		return NOON + (a.day - 40) * DAY
	end
	a.ask(player, "Night")
	check("a clock that runs backwards gives nothing", p.daily.n == 3)
	a.Daily.now = function()
		return NOON + a.day * DAY
	end
	a.ask(player, "Night")
	check("and costs nothing", p.daily.n == 4)

	-- the numbers do not depend on boosts, so the card and the gift always agree
	a.day += 1
	local plain = Rules.gift(p, 5).ink
	person.friends = 3
	a.People.changed(person)
	local ink = p.ink
	a.ask(player, "Night")
	check("the gift is exactly what the card says", p.ink - ink == plain)
	person.friends = 0

	-- on to the end of the calendar
	while p.daily.n < 7 do
		a.day += 1
		a.ask(player, "Night")
	end
	local first = nights[7].look
	check("the seventh night brings its look and puts it on", p.daily.look == first and player:GetAttribute("Halo") == first)
	a.ask(player, "Halo", nights[14].look)
	check("a look that is not won yet can't be worn", p.daily.look == first)
	a.ask(player, "Halo", "")
	check("a look can be taken off", p.daily.look == "" and player:GetAttribute("Halo") == nil)
	a.ask(player, "Halo", first)
	check("and put on again", player:GetAttribute("Halo") == first)
	for _, odd in { "nonsense", "__index", string.rep("x", 40) } do
		a.ask(player, "Halo", odd)
	end
	check("nonsense changes nothing", p.daily.look == first)
	while p.daily.n < 30 do
		a.day += 1
		a.ask(player, "Night")
	end
	check("after the 28th it starts again and keeps the looks", p.daily.n == 30 and Rules.owns(p, nights[28].look) and Rules.owns(p, first))

	-- the same save on another server
	a.day += 1
	a.ask(player, "Night")
	local count, purse = p.daily.n, p.ink
	a.sim:leave(player)
	a.sim:run(3)
	local b = server("server-b")
	b.day = a.day
	local later, other = b.join("Ann", 1)
	check("another server knows the night", other.profile.daily.n == count and other.profile.ink >= purse)
	b.ask(later, "Night")
	check("and gives no second gift on the same day", other.profile.daily.n == count)
	check("the look is on at once", later:GetAttribute("Halo") == other.profile.daily.look and other.profile.daily.look ~= "")
	b.day += 1
	b.ask(later, "Night")
	check("the next day it does", other.profile.daily.n == count + 1)
	b.sim:leave(later)
	b.sim:run(2)
	check("no errors on the second server", #b.sim.errors == 0, b.sim.errors[1])
end

-- ───────────── saves with rubbish in them ─────────────
do
	local Blank = a.system("Blank")
	local bad = {
		"text", 5, true, {}, { n = "x", last = {}, look = 7 }, { n = NAN, last = NAN }, { n = -5, last = -1 }, { n = math.huge, last = math.huge },
		{ n = 1.5, last = 3.7 }, { n = 3, last = 2, look = "nonsense" }, { n = 3, last = 2, look = nights[28].look }, { [1] = 2 },
	}
	local fine, why = true, nil
	for i, daily in bad do
		local data = Blank.new(0)
		data.daily = daily
		local ok, p = pcall(Blank.repair, data, 0)
		local d = ok and p.daily
		if not ok or type(d) ~= "table" or d.n ~= d.n or d.n < 0 or d.n % 1 ~= 0 or d.n > 1e6 or d.last ~= d.last or d.last < 0 or d.last % 1 ~= 0 or d.last > 1e9 or type(d.look) ~= "string" or (d.look ~= "" and not Rules.owns(p, d.look)) then
			fine, why = false, `number {i}: {if ok then `{d.n} {d.last} {d.look}` else p}`
		elseif not pcall(Rules.gift, p, d.n + 1) then
			fine, why = false, `number {i}: no gift`
		end
	end
	check("a broken calendar in a save is put right", fine, why)
	local old = Blank.new(0)
	old.daily = nil
	check("a save from before the calendar gets one", Blank.repair(old, 0).daily.n == 0)

	-- somebody claimed while a server's clock was wrong and far ahead
	local player, person = a.join("Tim", 2)
	person.profile.daily = { n = 6, last = Rules.today(a.Daily.now()) + 4000, look = "" }
	a.sim:leave(player)
	a.sim:run(3)
	player = a.sim:join("Tim", 2)
	a.sim:run(1)
	a.ask(player, "Ready")
	a.ask(player, "Night")
	local d = a.me(player).profile.daily
	check("a day from the future gives nothing today", d.n == 6)
	a.day += 1
	a.ask(player, "Night")
	check("but is forgotten by tomorrow", d.n == 7)
	a.sim:leave(player)
end

-- ───────────── friends in the same server ─────────────
do
	befriend(21, 22)
	befriend(21, 23)
	befriend(21, 24)
	befriend(21, 25)
	local function gains(person)
		return { ink = person.boosts.ink, gain = person.boosts.gain, loot = person.boosts.loot, luck = person.boosts.luck }
	end
	local one, me = a.join("One", 21)
	local alone = gains(me)
	local two, you = a.join("Two", 22)
	a.sim:run(1)
	local each = a.shared("Config").Friends.each
	local near = function(x, y)
		return math.abs(x - y) < 1e-6
	end
	check("one friend: a little more ink, power and loot", me.friends == 1 and near(me.boosts.ink, alone.ink + each) and near(me.boosts.gain, alone.gain + each) and near(me.boosts.loot, alone.loot + each))
	check("for both of them", you.friends == 1)
	check("luck stays what it was", near(me.boosts.luck, alone.luck))
	local stranger, them = a.join("Stranger", 29)
	a.sim:run(1)
	check("a stranger changes nothing", me.friends == 1 and them.friends == 0)
	for i, id in { 23, 24, 25 } do
		a.join("Friend" .. i, id)
	end
	a.sim:run(1)
	check("the bonus ends at three friends", me.friends == 4 and near(me.boosts.ink, alone.ink + 3 * each) and near(me.boosts.loot, alone.loot + 3 * each), me.boosts.ink)
	check("the bonus stays small enough to play alone", 3 * each <= 0.3 + 1e-9)
	local view = a.system("View").build(me)
	check("the screen hears who they are", type(view.company) == "table" and #view.company == 4 and table.find(view.company, 22) ~= nil)
	a.sim:leave(two)
	a.sim:run(1)
	check("a friend who leaves is counted out", me.friends == 3 and table.find(a.system("View").build(me).company, 22) == nil)

	-- the test tab in Studio, where nobody has friends: one more with every press, and nobody again after the third
	local Friends, counts = a.system("Friends"), {}
	for _ = 1, 4 do
		Friends.pretend(them)
		table.insert(counts, `{them.friends}/{#a.system("View").build(them).company}`)
	end
	check("the test tab can show one, two and three friends", table.concat(counts, " ") == "1/1 2/2 3/3 0/0", table.concat(counts, " "))

	-- Roblox does not answer at first
	silent = true
	befriend(31, 29)
	local late, newer = a.join("Late", 31)
	a.sim:run(1)
	check("no answer from Roblox: no bonus, no error", newer.friends == 0 and them.friends == 0)
	silent = false
	a.sim:run(90)
	check("it is asked again a little later", newer.friends == 1 and them.friends == 1, newer.friends)
	asked = 0
	a.sim:run(600, 0.25)
	check("and nobody is asked for ever", asked == 0, asked)
	silent = true
	local never, last = a.join("Never", 32)
	asked = 0
	a.sim:run(1200, 0.25)
	check("if Roblox never answers, it stops asking", asked < 60 and last.friends == 0, asked)
	silent = false
	for _, player in { one, stranger, late, never } do
		a.sim:leave(player)
	end
	a.sim:run(1)
end

-- ───────────── two servers, midnight and days away ─────────────
do
	local d, e = server("server-d"), server("server-e")
	local MIDNIGHT = NOON + DAY / 2
	local function pass(seconds) -- both live through the same seconds
		for _ = 1, seconds * 2 do
			d.sim:run(0.5)
			e.sim:run(0.5)
		end
	end
	local function clock(g, at)
		g.Daily.now = function()
			return at
		end
	end
	local function stored(id)
		for name, store in stores do
			if not string.find(name, "board") and store["User_" .. id] then
				return store["User_" .. id].data
			end
		end
		return nil
	end

	-- the same player comes to a second server while the first one still holds the save
	local one, here = d.join("Bo", 61)
	d.ask(one, "Night")
	local twin = e.sim:join("Bo", 61)
	for _ = 1, 4 do
		pass(1)
		e.send(twin, "Night")
	end
	check("a save is open on one server only, the other one gives nothing", here.profile.daily.n == 1 and e.me(twin) == nil)
	d.sim:leave(one)
	pass(9)
	e.ask(twin, "Ready")
	e.ask(twin, "Night")
	local there = e.me(twin)
	check("and then it knows that today's gift is taken", there ~= nil and there.profile.daily.n == 1)
	e.sim:leave(twin)

	-- a server stops dead right after the gift, before anything is saved, and wakes up again much later
	local two, asleep = d.join("Cy", 62)
	d.sim:run(100, 0.25) -- long enough for one save
	local gift = Rules.gift(asleep.profile, 1)
	local had = asleep.profile.loot[gift.piece] or 0
	d.ask(two, "Night")
	check("the gift is taken but not saved yet", asleep.profile.daily.n == 1 and stored(62).daily.n == 0)
	e.sim:run(400, 0.25)
	local again, awake = e.join("Cy", 62)
	e.ask(again, "Night")
	e.ask(again, "Night")
	check("what was never saved can be taken once more, and only once", awake.profile.daily.n == 1 and awake.profile.loot[gift.piece] == had + gift.pieces, awake.profile.daily.n)
	d.sim:run(30)
	e.sim:leave(again)
	e.sim:run(3)
	check("the first server wakes up and writes nothing over it", stored(62).daily.n == 1 and stored(62).loot[gift.piece] == had + gift.pieces)

	-- two clocks are never quite the same: here the new day has begun, over there it has not
	clock(d, MIDNIGHT + 2)
	clock(e, MIDNIGHT - 5)
	local early = d.join("Ed", 63)
	d.ask(early, "Night")
	d.sim:leave(early)
	pass(3)
	local late, person = e.join("Ed", 63)
	local p = person.profile
	e.ask(late, "Night")
	clock(e, MIDNIGHT + 1)
	e.ask(late, "Night")
	check("a server whose clock is a little behind gives no second gift", p.daily.n == 1, p.daily.n)

	-- midnight
	p.daily = { n = 1, last = Rules.today(MIDNIGHT), look = "" }
	clock(e, MIDNIGHT + DAY - 1)
	e.ask(late, "Night")
	local before = p.daily.n
	clock(e, MIDNIGHT + DAY)
	e.ask(late, "Night")
	e.ask(late, "Night")
	check("the day changes at midnight and not a second earlier", before == 1 and p.daily.n == 2, `{before} {p.daily.n}`)

	-- one missed day, a whole week, more than a year
	local day, fine = 1, true
	for i, away in { 2, 8, 400 } do
		day += away
		clock(e, MIDNIGHT + day * DAY)
		local next = Rules.gift(p, p.daily.n + 1)
		local pieces = p.loot[next.piece] or 0
		for _ = 1, 4 do
			e.ask(late, "Night")
		end
		fine = fine and p.daily.n == 2 + i and next.night == 2 + i and p.loot[next.piece] == pieces + next.pieces
	end
	check("after a missed day, week or year the next gift in the row is waiting, one of it", fine, p.daily.n)

	p.cleared = 40
	local count = p.daily.n
	e.ask(late, "Rebirth")
	e.ask(late, "Night")
	check("a rebirth keeps the row and brings no second gift", p.rebirths == 2 and p.daily.n == count, `{p.rebirths} {p.daily.n}`)
	check("no errors on both servers", #d.sim.errors == 0 and #e.sim.errors == 0, d.sim.errors[1] or e.sim.errors[1])
end

-- ───────────── a friend leaves in the middle of a fight ─────────────
do
	befriend(71, 72)
	befriend(71, 73)
	local f = server("server-f", true)
	local sim, Runs = f.sim, f.system("Runs")
	local hero, me = f.join("Hero", 71)
	local ink, gain, loot = me.boosts.ink, me.boosts.gain, me.boosts.loot
	local function bonus(n) -- exactly what n friends bring, and not a bit of health
		local each = f.shared("Config").Friends.each * n
		return me.friends == n and math.abs(me.boosts.ink - ink - each) < 1e-6 and math.abs(me.boosts.gain - gain - each) < 1e-6 and math.abs(me.boosts.loot - loot - each) < 1e-6
	end
	local pal, other = f.join("Pal", 72)
	sim:run(1)
	for _, person in { me, other } do
		sim:spawn(function()
			Runs.enter(person, 2)
		end)
		sim:run(3)
		Harness.onward(sim, person)
		for _ = 1, 40 do
			if person.run.phase == "fight" then
				break
			end
			sim:run(0.25)
		end
	end
	local run = me.run
	check("both are fighting, with the bonus", run.phase == "fight" and other.run.phase == "fight" and bonus(1), `{run.phase} {other.run.phase} {me.friends}`)
	local fighter, piece = run.fight.fighters[71], f.Loot.piece(1, 2)
	me.profile.bag[piece] = 3
	fighter.hp = fighter.max * 0.6
	local hp, index, power = fighter.hp, run.index, me.stats.power
	sim:leave(pal)
	check("the friend leaves: the bonus goes at once", bonus(0), me.friends)
	check("the fight does not notice", me.run == run and run.phase == "fight" and run.index == index and fighter.hp == hp and me.stats.power == power, `{run.phase} {fighter.hp} of {hp}`)
	check("what is in the bag stays", me.profile.bag[piece] == 3)
	local waves = me.profile.waves
	for _ = 1, 60 do
		if run.phase ~= "fight" then
			break
		end
		fighter.hp = fighter.max
		for _, foe in run.fight.foes do
			foe.hp = math.min(foe.hp, 1)
		end
		hero.Character.HumanoidRootPart.CFrame = roblox.CFrame.new(run.fight.x, 3, run.fight.z)
		sim:run(0.5)
	end
	check("and the round can be won", me.run == run and me.profile.waves == waves + 1, `{run.phase} {me.profile.waves}`)
	pal = f.join("Pal", 72)
	sim:run(1)
	check("a friend who comes back counts once", bonus(1), me.friends)

	-- Roblox takes a moment to answer, and at every possible moment of that somebody is gone again
	befriend(72, 73)
	for wait = 0, 14 do
		local short = sim:join("Short", 73)
		sim:run(wait * 0.05)
		sim:leave(short)
	end
	sim:run(5)
	check("a friend who is gone before the answer comes leaves nothing behind", bonus(1) and #f.system("View").build(me).company == 1, me.friends)
	local wrong = nil
	for wait = 0, 14 do
		local short = sim:join("Short", 73)
		sim:run(wait * 0.05)
		sim:leave(pal)
		sim:run(1)
		if f.me(short).friends ~= 1 or not bonus(1) then
			wrong = wrong or `{wait * 0.05} s: {f.me(short).friends} {me.friends}`
		end
		sim:leave(short)
		pal = sim:join("Pal", 72)
		sim:run(1)
	end
	check("nor does one who was here first and goes while Roblox is being asked", wrong == nil and bonus(1), wrong or me.friends)
	check("no errors when friends come and go", #sim.errors == 0, sim.errors[1])
end

-- ───────────── the rarest beasts of all ─────────────
do
	local player, person = a.join("Lucky", 40, function(p)
		p.cleared, p.rebirths = 11, 1
	end)
	local p = person.profile
	-- what the forge would really use now, with everything this save holds
	local function chance()
		return a.Mix.devil(a.Luck.charms(p, "devil", true) > 0, nil, a.Luck.of(p, person.boosts))
	end
	local function charms()
		local out = {}
		for _, name in { "lucky", "ultra", "devil" } do
			table.insert(out, a.Luck.charms(p, name, true))
		end
		return table.concat(out, " ")
	end
	local before, had, luck = chance(), charms(), person.boosts.luck
	for _ = 1, 28 do
		a.day += 1
		a.ask(player, "Night")
	end
	person.friends = 3
	a.People.changed(person)
	local held = false
	for id in p.loot do
		held = held or Content.lootItem[id].devil == true
	end
	check("28 gifts were taken", p.daily.n == 28)
	check("28 nights and three friends leave that chance alone", chance() == before and charms() == had and person.boosts.luck == luck and not held, `{before} {chance()} | {had} | {charms()}`)
	a.sim:leave(player)
end

-- ───────────── the same on a phone ─────────────
do
	local g = server("server-c")
	local sim = g.sim
	-- two of Roblox's services in the test's own hands: the clock, and the window for invites
	local may, invites = nil, 0 -- may: true, false, or nil = no answer
	local fakes = {
		Daily = { Workspace = { GetServerTimeNow = function()
			return g.Daily.now()
		end } },
		Company = { SocialService = {
			CanSendGameInviteAsync = function()
				assert(may ~= nil, "Roblox does not answer")
				return may
			end,
			PromptGameInvite = function()
				invites += 1
			end,
		} },
	}
	local execute, real = sim.execute, sim.env.game
	function sim:execute(script)
		local fake = if script.Parent.Name == "Screens" then fakes[script.Name] else nil
		if fake then
			sim.env.game = { GetService = function(_, name)
				return fake[name] or real:GetService(name)
			end }
		end
		local value = execute(self, script)
		sim.env.game = real
		return value
	end
	local player = sim:join("Eve", 51)
	sim:run(0.5)
	local get = Harness.client(sim, player)
	local State, Actions, Run = get("State"), get("Actions"), get("RunView")
	local screen = player:FindFirstChild("PlayerGui")
	local person = g.me(player)
	local p = person.profile
	local function find(root, name)
		for _, thing in if root then root:GetDescendants() else {} do
			if thing.Name == name then
				return thing
			end
		end
		return nil
	end
	local function sky()
		return screen:FindFirstChild("Nights")
	end
	local function press(root, name)
		local button = find(root, name)
		if button then
			Sim.signalOf(button, "Activated"):Fire()
			sim:run(0.3)
		end
		return button ~= nil
	end
	-- everything written on a piece of the screen
	local function words(root)
		local all = {}
		for _, thing in if root then root:GetDescendants() else {} do
			if thing:IsA("TextLabel") and thing.Text ~= "" then
				table.insert(all, thing.Text)
			end
		end
		return table.concat(all, " | ")
	end
	local function stamp()
		local button = find(screen:FindFirstChild("Daily"), "Daily")
		return button ~= nil and button.Visible, button and find(button, "Mark").Visible
	end
	local function friendsBox()
		return find(screen:FindFirstChild("Company"), "Friends")
	end

	Actions.chooseElement("fire")
	sim:run(1)
	Actions.chooseClan("lanternMoths")
	sim:run(1)
	sim:need("StarterPlayer/StarterPlayerScripts/Client/Library").stop()
	sim:run(5)
	check("a new player sees no gift", not stamp() and not sky())
	p.waves, p.forges, p.beast = 2, 1, "emberhound" -- home from the first run: now the lesson leads to the training place
	g.system("Library").giveBeast(person, "emberhound", "bright")
	g.shared("Rules/Parts").each("repair", p)
	g.People.changed(person)
	sim:run(8)
	check("the first lesson still goes on", p.settings.tutorial == "new" and State.view.goal.go == "train", `{p.settings.tutorial} {State.view.goal.go}`)
	check("nothing opens over it", not stamp() and not sky(), `{stamp()} {sky() ~= nil}`)
	p.waves, p.forges, p.cleared, p.rebirths, p.settings.tutorial = 40, 1, 4, 1, "done"
	person.friends = 0
	g.People.changed(person)
	sim:run(1)
	check("the gift stands in the corner, with a mark", stamp() and select(2, stamp()))
	check("the sky does not jump up at once", not sky())
	sim:run(16) -- the scene of the rebirth comes first
	check("a calm moment later it opens by itself", sky() ~= nil)
	local gift, had = Rules.gift(p, 1), p.ink
	check("it says which night this is and what it holds", string.find(words(sky()), "Night 1") ~= nil and string.find(words(sky()), g.shared("Util/Fmt").number(gift.ink), 1, true) ~= nil, words(sky()))
	check("few words", select(2, string.gsub(words(sky()), "%a%a+", "")) <= 12, words(sky()))
	check("the first star can be taken", press(sky(), "Gold"))
	press(sky(), "Gold")
	press(sky(), "Gold")
	sim:run(2)
	check("one gift, however often it is pressed", p.daily.n == 1 and p.ink == had + gift.ink, p.daily.n)
	check("then it says when the next one comes", string.find(words(sky()), "Next star in") ~= nil, words(sky()))
	for week = 1, 4 do
		press(sky(), "Week" .. week)
	end
	check("the weeks ahead can be looked at", string.find(words(sky()), "Dawn Crown") ~= nil)
	check("and tonight is one press away", press(sky(), "Gold") and string.find(words(sky()), "Drifting Pages") ~= nil)
	press(sky(), "Close")
	check("it closes", not sky())
	sim:run(6)
	check("and stays closed for the day", not sky() and stamp() and not select(2, stamp()))
	press(screen:FindFirstChild("Daily"), "Daily")
	check("the gift in the corner opens it again", sky() ~= nil)
	press(sky(), "Gold")
	check("the gold button leads back to the game", not sky())

	-- the next day, in the middle of a fight
	local Runs = g.system("Runs")
	Actions.enterLevel(1)
	sim:run(2)
	check("a run is on", Run.area ~= nil)
	g.day += 1
	sim:run(5)
	check("nothing opens in a run", not sky() and not stamp())
	Actions.leave()
	sim:run(6)
	check("back home the next gift waits", sky() ~= nil and string.find(words(sky()), "Night 2") ~= nil)
	Actions.enterLevel(1)
	sim:run(2)
	check("a run that starts closes the sky", Run.area ~= nil and not sky())
	-- after a fall nothing jumps up, the mark is enough
	g.day += 1
	Runs.say(person, "over", { how = "fell", level = 1, index = 1, ink = 0, power = 0, seconds = 9 })
	sim:run(0.5)
	Actions.leave()
	sim:run(12)
	check("after a fall nothing opens by itself, the mark is enough", Run.area == nil and not sky() and stamp() and select(2, stamp()))
	check("closed without taking: nothing is lost", p.daily.n == 1)

	-- the look of the seventh night, on and off
	p.daily.n = 6
	g.People.changed(person)
	sim:run(0.5)
	press(screen:FindFirstChild("Daily"), "Daily")
	press(sky(), "Gold")
	sim:run(2.5)
	check("the seventh night is worn at once", player:GetAttribute("Halo") == "pages" and string.find(words(sky()), "Take off") ~= nil, words(sky()))
	press(sky(), "Color")
	sim:run(1)
	check("it can be taken off", player:GetAttribute("Halo") == nil and string.find(words(sky()), "Wear it") ~= nil, words(sky()))
	press(sky(), "Color")
	sim:run(1)
	check("and put on again", player:GetAttribute("Halo") == "pages")
	press(sky(), "Close")

	-- the test tab in Studio makes the next gift ready on the same day: the sky comes back by itself, look after look
	local worn = {}
	sim:run(60, 0.1) -- the quiet minute after the fall
	for week = 1, 4 do
		p.daily.n, p.daily.last = week * 7 - 1, 0
		g.People.changed(person)
		sim:run(5)
		if sky() then
			press(sky(), "Gold")
			sim:run(3)
			table.insert(worn, tostring(player:GetAttribute("Halo")))
			press(sky(), "Close")
		end
	end
	check("a gift that is ready again opens the sky again", table.concat(worn, " ") == "pages ribbons stars dawn", table.concat(worn, " "))
	sim:run(6)
	check("and after it was taken the sky stays closed", not sky())

	-- midnight comes while the sky is open, to a phone whose clock is two seconds ahead of the server's
	local clocks, noon = fakes.Daily.Workspace, g.Daily.now
	local usual, midnight = clocks.GetServerTimeNow, NOON + DAY / 2 + g.day * DAY
	local server = midnight - 1
	g.Daily.now = function()
		return server
	end
	clocks.GetServerTimeNow = function()
		return server + 2
	end
	p.daily.n, p.daily.last = 2, Rules.today(server)
	g.People.changed(person)
	sim:run(5)
	check("midnight turns the sky to the next gift by itself", sky() ~= nil and find(sky(), "Gold") ~= nil and string.find(words(sky()), "Night 3") ~= nil, words(sky()))
	press(sky(), "Gold")
	sim:run(1)
	check("a second too early the server gives nothing", p.daily.n == 2)
	server = midnight + 1
	sim:run(5)
	press(sky(), "Gold")
	press(sky(), "Gold")
	sim:run(2)
	check("a moment later the same button gives it, once", p.daily.n == 3, p.daily.n)
	press(sky(), "Close")
	g.day += 1
	g.Daily.now, clocks.GetServerTimeNow = noon, usual

	-- home after a week: first the pay for the time away, then the gift
	sim:run(12) -- the last gift is saved by now: a save collects that pay by itself
	g.day += 7
	person.offline = { seconds = 7 * DAY, ink = 5, power = 5 }
	g.People.changed(person)
	sim:run(8)
	check("the pay for the time away comes first", not sky())
	Actions.claimOffline()
	sim:run(8)
	check("then the next gift in the row, after seven missed days", sky() ~= nil and string.find(words(sky()), "Night 4") ~= nil, words(sky()))
	press(sky(), "Close")

	p.daily.n, p.daily.look = 7, "pages"
	player:SetAttribute("Halo", "pages")
	g.People.changed(person)
	sim:run(0.5)

	-- every look is drawn around the player, and gone when it is taken off
	local Painter, layers = get("Painter"), {}
	local new = Painter.layer
	Painter.layer = function(...)
		table.insert(layers, new(...))
		return layers[#layers]
	end
	local function pieces()
		local n = 0
		for _, layer in layers do
			for _, list in layer.lists do
				n += #list
			end
		end
		return n
	end
	for _, look in g.Gifts.looks do
		player:SetAttribute("Halo", nil)
		sim:run(1.5)
		check(`nothing is drawn without a look, before {look.name}`, pieces() == 0, pieces())
		player:SetAttribute("Halo", look.id)
		sim:run(1.5)
		check(`{look.name}: seen around the player, in few pieces`, pieces() >= 7 and pieces() <= 40, pieces())
	end
	player:SetAttribute("Halo", "nonsense")
	sim:run(1.5)
	check("a look nobody knows draws nothing", pieces() == 0, pieces())

	-- friends
	check("no answer from Roblox: no invite button", find(friendsBox(), "Invite") == nil and not friendsBox().Visible)
	befriend(51, 52)
	local UI, said = sim:need("StarterPlayer/StarterPlayerScripts/Client/UI"), {}
	UI.toast = function(text)
		table.insert(said, text)
	end
	local friend = g.join("Finn", 52)
	sim:run(1)
	check("a friend's face appears", find(friendsBox(), "Friend") ~= nil and friendsBox().Visible)
	check("with what that brings", string.find(words(friendsBox()), "+10%", 1, true) ~= nil, words(friendsBox()))
	check("and one line says who it is, once", #said == 1 and string.find(said[1], "^Finn is here") ~= nil, table.concat(said, " | "))
	sim:leave(friend)
	sim:run(1)
	check("the face goes when the friend goes", find(friendsBox(), "Friend") == nil)

	-- the invite button, as Roblox allows it or not
	local path = "StarterPlayer/StarterPlayerScripts/Client/UI/Screens/Company"
	local module = find(sim.game:GetService("StarterPlayer"), "Company")
	local function fresh(answer)
		may = answer
		sim.modules[module] = nil
		local old = screen:FindFirstChild("Company")
		old.Name, old.Enabled = "Old", false -- it still listens, so it can't be destroyed
		sim:need(path).build({ add = function(_, thing)
			return thing
		end }, UI)
		sim:run(1)
	end
	local function invite()
		return friendsBox().Visible and find(friendsBox(), "Invite") ~= nil
	end
	fresh(false)
	check("a player who may not invite sees no button", not invite())
	fresh(true)
	check("a player who may sees it in the town", invite())
	local before = `{p.ink} {p.power}`
	press(friendsBox(), "Invite")
	check("it opens Roblox's own window, once", invites == 1)
	check("and brings nothing by itself", `{p.ink} {p.power}` == before and person.friends == 0)
	local rest = friendsBox().Position
	person.profile.settings.race = "off" -- in a speed run nothing comes up, see tests/race
	Actions.enterLevel(1)
	sim:run(3)
	local away = friendsBox().Position
	check("in a run it is out of the way", away.X.Offset < 0 and rest.X.Offset > 0)
	Runs.say(person, "captain", {})
	sim:run(2)
	check("after a captain it does not come at once", friendsBox().Position == away)
	sim:run(5)
	check("but a moment later", friendsBox().Position == rest)
	sim:run(11)
	check("and it goes again by itself", friendsBox().Position == away)
	friend = g.join("Finn", 52)
	Runs.say(person, "captain", {})
	sim:run(7)
	check("after the next captain the friend is in the row", friendsBox().Position == rest and find(friendsBox(), "Friend") ~= nil)
	sim:leave(friend)
	sim:run(1)
	check("the friend leaves in the middle of the run: the face goes, the run goes on", find(friendsBox(), "Friend") == nil and Run.area ~= nil and person.run ~= nil and person.friends == 0)
	sim:run(11)
	check("and the row goes as always", friendsBox().Position == away)
	check("nobody is asked twice", invites == 1)
	Actions.leave()
	sim:run(1)
	local wrong = {}
	for _, text in sim.errors do
		if not string.find(text, "DisplayName") then -- the test machine gives a new player their name a moment too late
			table.insert(wrong, text)
		end
	end
	check("no errors on the phone", #wrong == 0, wrong[1])
end

check("no errors", #a.sim.errors == 0, a.sim.errors[1])
done()
