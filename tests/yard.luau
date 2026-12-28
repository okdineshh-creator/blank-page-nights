--!nocheck
-- Power Level Grinding and the Lost Chapters on a running server: pay, strikes in time, finds, bought stations, twenty
-- trainers at once, and every way to play that rebirths open. Usage: tools/bin/lune run tests/yard [phone]
-- With "phone" the whole phone side runs too, for one player among other trainers: does anything there go wrong?
local Bot = require("./bot")
local Harness = require("./harness")
local Sim = require("../tools/lune/sim")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local check, done = Harness.checks("yard")
local stores = {}
local sim = Harness.server({ owner = 101, stores = stores })
local V3, CF, new = sim.env.Vector3, sim.env.CFrame, sim.env.Instance.new
local Content, Yard, Rules = sim:need("ReplicatedStorage/Shared/Content"), sim:need("ReplicatedStorage/Shared/Rules/Yard"), sim:need("ReplicatedStorage/Shared/Rules/Chapters")
local People = sim:need("ServerScriptService/Server/Systems/People")
local Levels, Rounds = sim:need("ReplicatedStorage/Shared/Rules/Levels"), sim:need("ReplicatedStorage/Shared/Rules/Rounds")

-- ───────────── the place ─────────────

-- The world stands in the build already. Without it, a row of parts does.
local function child(parent, class, name)
	local found = parent:FindFirstChild(name)
	if not found then
		found = new(class)
		found.Name, found.Parent = name, parent
	end
	return found
end
local world = child(sim.game:GetService("Workspace"), "Folder", "World")
local spots = child(child(world, "Model", Content.areas[1].id), "Folder", "Spots")
local function spot(name, at)
	local part = spots:FindFirstChild(name)
	if not part then
		part = child(spots, "Part", name)
		part.CFrame = CF.new(at)
	end
	return part.CFrame.Position
end
for i = 1, Yard.levels * Yard.each do
	spot(string.format("Station%02d", i), V3.new(121 + (i - 1) // Yard.each * 22, 7, 20 + (i - 1) % Yard.each * 14))
end
for i = 1, Yard.reborn do
	spot(`StationR{i}`, V3.new(260, 50, 40 + i * 20))
end
spot("Way03", V3.new(160, 21, 84))
local FIRST, FOOT = spot("Station01"), spot("Grind", V3.new(97, 0, 84))

-- ───────────── helpers ─────────────

local function near(a, b, share)
	return math.abs(a - b) <= math.abs(b) * share
end
local function personOf(bot)
	return People.get(bot.player)
end
local function stand(bot, at)
	local root = bot.player.Character and bot.player.Character:FindFirstChild("HumanoidRootPart")
	if root then
		root.CFrame = CF.new(at)
	end
end
-- picks grimoire and clan, and walks to the first station
local function begin(bot)
	for _ = 1, 3 do
		bot:think()
		sim:run(1)
	end
	stand(bot, FIRST)
end
-- lets the time run until the next ring of a player's station has closed, or so many seconds later
local function strikeIn(bot, late)
	local target = Yard.get(bot.view, bot.view.training.target).target
	local pulse, now = Yard.pulse(target), bot:clock()
	local left = pulse - now % pulse
	sim:run(if left < 0.3 then left + pulse + late else left + late)
end
-- strikes at this moment, or tells the server that it was so many seconds ago
local function strike(bot, ago)
	bot:ask("Strike", math.floor((bot:clock() - (ago or 0) - bot.view.training.since) * 1000 + 0.5))
end
local function stay() -- instead of Bot.loaded: a full bag is no reason to go home here
	return false
end
local function give(bot, change)
	local person = personOf(bot)
	change(person.profile)
	People.changed(person, true)
	sim:run(0.3)
end

if process.args[1] == "phone" then
	local bots = {}
	for i = 1, 4 do
		bots[i] = Bot.new(sim, "Trainer" .. i, 200 + i, { seed = i * 5, element = ({ "fire", "water", "air", "earth" })[i] })
	end
	sim:run(0.5)
	for _, bot in bots do
		begin(bot)
		stand(bot, FIRST + V3.new(0, 0, 9)) -- on the plate the training would begin by itself
	end
	local top = 19 * 6 + 1 -- one more than 19 rebirths need. It is won, so all its free stations are open
	local BEASTS = { "emberhound", "tollwing", "cairnhorn", "shardtail" }
	for i, bot in bots do
		give(bot, function(profile)
			profile.rebirths, profile.cleared, profile.settings.tutorial = 19, top, "done"
			profile.yard.own = { [`L{top}P`] = true }
			profile.books.tideAtlas = { n = 1 }
			for _, id in BEASTS do
				profile.beasts[id] = { star = 0, aspect = "", rank = "F", level = 1 }
			end
			profile.beast = BEASTS[i]
		end)
		bot:ask("Train", `L{top}S{i}`, BEASTS[i])
	end
	local me, Workspace = bots[1], sim.game:GetService("Workspace")
	local get = Harness.client(sim, me.player)
	local State, Actions, Run = get("State"), get("Actions"), get("RunView")
	local clock = os.clock()
	sim:run(3)
	check("the phone sees the training", State.view.training ~= nil and State.view.training.target == `L{top}S1`, State.view.training and State.view.training.target)
	check("the ring closes around the target", sim.actions.GrindStrike ~= nil)
	-- Roblox writes on the top of a part along its look direction, and the next line lies on its right side
	local Stands, plates, turned = get("Stands"), 0, 0
	for i = 1, Yard.levels * Yard.each do
		local one = Stands.get(string.format("Station%02d", i))
		if one and one.gui then
			local plate = one.gui.Parent.CFrame
			plates += 1
			turned += if plate.LookVector:Dot(one.at.RightVector) > 0.99 and plate.RightVector:Dot(one.at.LookVector) < -0.99 then 0 else 1
		end
	end
	check("the words on the plates can be read by who comes from the town", plates > 0 and turned == 0, `{turned} of {plates} turned`)
	local usual = get("Pose").info(me.player)
	check("beasts that train do not walk beside their player as well", usual.rig and not usual.rig.shown and usual.secondRig and not usual.secondRig.shown, `{usual.beast} and {usual.second}`)
	for _ = 1, 6 do
		strikeIn(me, 0)
		sim.actions.GrindStrike("GrindStrike", sim.env.Enum.UserInputState.Begin)
		sim:run(0.2)
	end
	check("strikes in time warm it up", State.view.training.heat == Yard.heat.steps, State.view.training.heat)
	check("the board knows me", State.boards.mine ~= nil and State.boards.mine.power.value > 0)
	for _, id in { `L{top}S2`, `L{top}S3`, `L{top}S4`, `L{top}P`, "R19", "R18", "R17" } do
		Actions.ask("Train", id, "emberhound")
		sim:run(3)
		check(id .. " on the phone", State.view.training and State.view.training.target == id)
	end
	print(string.format("  45 s at the stations took %.1f s", os.clock() - clock))
	-- twenty on the hill, everybody strikes: the phone draws only the nearest ones
	local Painter = get("Painter")
	local function busy(seconds) -- machine time for one second, and the most pieces of light and stone at once
		local began, most = os.clock(), 0
		for _ = 1, seconds * 4 do
			sim:run(0.25)
			most = math.max(most, (select(2, Painter.count())))
			for _, bot in bots do
				if bot ~= me and bot.view.training then
					strike(bot)
				end
			end
		end
		return (os.clock() - began) / seconds, most
	end
	local few, fewPieces = busy(6)
	local late = {}
	for i = 5, 20 do
		late[i] = Bot.new(sim, "Trainer" .. i, 200 + i, { seed = i * 5, element = ({ "fire", "water", "air", "earth" })[i % 4 + 1] })
		bots[i] = late[i]
	end
	for _ = 1, 3 do
		sim:run(1)
		for _, bot in late do
			bot:think()
		end
	end
	for i, bot in late do
		stand(bot, FIRST)
		local profile = personOf(bot).profile
		profile.rebirths, profile.cleared, profile.settings.tutorial, profile.beast = 19, top, "done", BEASTS[i % 4 + 1]
		for _, id in BEASTS do
			profile.beasts[id] = { star = 0, aspect = "", rank = "F", level = 1 }
		end
		People.changed(personOf(bot), true)
		bot:ask("Train", ({ "R19", "R18", "R17", `L{top}S1`, `L{top}S2` })[i % 5 + 1], profile.beast)
	end
	sim:run(3)
	local many, manyPieces = busy(6)
	check("twenty on the hill", (function()
		local n = 0
		for _, bot in bots do
			n += if bot.view.training then 1 else 0
		end
		return n
	end)() == 20)
	check("the phone keeps up with them", manyPieces < 3000 and #sim.errors == 0, `{manyPieces} pieces, {sim.errors[1]}`)
	print(string.format("  a second with 4 trainers takes the machine %.2f s and %d pieces, with 20 trainers %.2f s and %d pieces", few, fewPieces, many, manyPieces))
	for i, bot in late do
		sim:leave(bot.player)
		bots[i] = nil
	end
	sim:run(2)
	give(me, function(profile)
		profile.rebirths = 20
	end)
	sim:run(5) -- the chapter opens in front of the player
	Actions.ask("Twin", "tideAtlas")
	Actions.ask("Curse", 3)
	sim:run(1)
	Actions.ask("EnterLevel", 1)
	sim:run(0.5)
	give(me, function(profile)
		profile.might = 22000 * profile.might / personOf(me).steady -- the first boss is a real fight, so the gauge fills
		profile.settings.race = "off" -- a speed run takes the middle note by itself, and here the cards are looked at
	end)
	me.train = function() end -- it stays this weak
	local strikes, seen, think = { twin = 0, giant = 0 }, {}, me.think
	me.loaded = stay
	Run.on("strike", function(e)
		strikes[e.from] = (strikes[e.from] or 0) + 1
	end)
	function me:think()
		local mine = State.view.chapters
		seen.offer = seen.offer or mine.offer ~= nil
		seen.giant = seen.giant or mine.giant ~= nil
		think(self)
	end
	clock = os.clock()
	local function play(seconds) -- goes back in when the bot thinks it is time to go home
		for _ = 1, seconds / 3 do
			if not personOf(me).run then
				Actions.ask("EnterLevel", 1)
			end
			Bot.play(sim, { me }, 3)
		end
	end
	play(60)
	if not seen.giant or not seen.offer then
		play(60)
	end
	check("strikes reach the phone", strikes.twin > 5, strikes.twin)
	check("cards after the first boss", seen.offer)
	check("the beast grew", seen.giant)
	print(string.format("  the fighting took %.1f s: %d strikes, %d giant blows", os.clock() - clock, strikes.twin, strikes.giant))
	give(me, function(profile)
		profile.rebirths, profile.settings.bookAuto = 30, "off"
	end)
	give(me, function(profile)
		profile.might = 3000 * profile.might / personOf(me).steady -- weak enough that the enemies live long
	end)
	sim:run(5) -- two chapters open
	local Pen, text = get("Pen"), nil
	roblox.implementMethod("Camera", "ScreenPointToRay", function(self, x, y)
		return self:ViewportPointToRay(x, y)
	end)
	for _ = 1, 4 do -- a wave can end while the line is still being drawn, then the next one has to do
		for _ = 1, 15 do
			play(3)
			if personOf(me).run and personOf(me).run.phase == "fight" then
				break
			end
		end
		Workspace.CurrentCamera.CFrame = CF.new(Run.centre + V3.new(0, 40, 40), Run.centre)
		Pen.down(500, 300)
		for i = 1, 30 do
			Pen.to(500 + math.sin(i / 30 * math.pi * 2) * 120, 200 + math.cos(i / 30 * math.pi * 2) * 100)
			sim:run(0.03)
		end
		text = Pen.up()
		Actions.ask("Page")
		Actions.ask("Pen", text)
		sim:run(0.5)
		if me.player:GetAttribute("Pen") then
			break
		end
	end
	check("a finger draws a line", text ~= nil and #text >= 20, text)
	check("the server takes it", me.player:GetAttribute("Pen") ~= nil and me.player:GetAttribute("Page") ~= nil)
	Bot.play(sim, { me }, 9)
	Actions.ask("Leave")
	sim:run(5)
	check("no errors on the phone", #sim.errors == 0, sim.errors[1])
	done()
end

-- ───────────── one trainer ─────────────

local Grind = sim:need("ReplicatedStorage/Shared/Content/Grind")
local Loot = sim:need("ReplicatedStorage/Shared/Rules/Loot")
local one = Bot.new(sim, "One", 101, { seed = 3 })
sim:run(0.5)
begin(one)
local FLAME = "emberhound"
local function own(profile, id)
	profile.beasts[id] = { star = 0, aspect = "", rank = "F", level = 1 }
end
check("nobody trains before they ask", one.view.training == nil)
give(one, function(profile)
	profile.beasts, profile.beast, profile.forges = {}, "", 0
end)
one:ask("Train", "L1S1", "")
sim:run(1.2)
local t = one.view.training
check("the grimoire trains alone", t and t.target == "L1S1" and t.beast == "", t and t.target)
check("everybody sees it", one.player:GetAttribute("Train") == "L1S1|", one.player:GetAttribute("Train"))
local rate, power, earned = t.rate, one.view.power, t.earned
sim:run(60)
check("a minute pays what the sign says", near(one.view.training.earned - earned, rate, 0.12), `{one.view.training.earned - earned} of {rate}`)
check("the power level went up", one.view.power > power, `{power} to {one.view.power}`)
for _, id in { "L1S4", "L1P", "L2S1", "R1", "L9", "nonsense" } do
	one:ask("Train", id, "")
end
sim:run(0.5)
check("a closed station stays closed", one.view.training.target == "L1S1", one.view.training.target)
one:ask("Train", "L1S1", FLAME)
sim:run(0.5)
check("a beast you do not own cannot train", one.view.training.beast == "")
give(one, function(profile)
	own(profile, FLAME)
end)
one:ask("Train", "L1S1", FLAME)
sim:run(1.5)
check("the beast trains", one.view.training.beast == FLAME and #one.view.training.team == 1)
check("a beast is worth twice a grimoire", near(one.view.training.rate, rate * 2, 0.35), one.view.training.rate)
sim:run(25)
check("the beast learns", (one.view.beasts[FLAME].train or 0) > 5, one.view.beasts[FLAME].train)

-- ───────────── strikes in time ─────────────

rate = one.view.training.rate
strikeIn(one, 0)
strike(one)
strike(one)
sim:run(0.2)
check("every ring counts once", one.view.training.heat == 2, one.view.training.heat)
strikeIn(one, 0.2)
strike(one)
sim:run(0.2)
check("a good strike is worth less", one.view.training.heat == 3, one.view.training.heat)
strikeIn(one, 0)
strike(one, 5)
one:ask("Strike", 2147483647)
sim:run(0.2)
check("no strikes from another time", one.view.training.heat == 3, one.view.training.heat)
strikeIn(one, 0.6)
strike(one)
sim:run(0.2)
check("a miss cools it down", one.view.training.heat == 1, one.view.training.heat)
for _ = 1, 5 do
	strikeIn(one, 0)
	strike(one)
	sim:run(0.2)
end
check("fully warm pays three times as much", near(one.view.training.rate, rate * Yard.heat.most, 0.02), one.view.training.rate / rate)
check("others see how warm it is", one.player:GetAttribute("Heat") == Yard.heat.steps, one.player:GetAttribute("Heat"))
sim:run(Yard.pulse(Yard.targets.post) * (Yard.heat.steps + Yard.heat.rest + 2))
check("alone it cools down", one.view.training.heat == 0, one.view.training.heat)
stand(one, V3.new(0, 3, 150))
strikeIn(one, 0)
strike(one)
earned = one.view.training.earned
sim:run(6)
check("nobody strikes from far away", one.view.training.heat == 0)
check("it goes on training while they are elsewhere in the lobby", one.view.training.earned > earned)
stand(one, FIRST)

-- ───────────── finds ─────────────

local kinds, found = {}, Loot.found
Loot.found = function(level, kind, rng)
	table.insert(kinds, `{level} {kind}`)
	return found(level, kind, rng)
end
local function pieces(profile)
	local n = 0
	for _, count in profile.loot do
		n += count
	end
	return n
end
sim:run(Grind.Find.every + 2)
check("no finds before the first forge", #kinds == 0, #kinds)
give(one, function(profile)
	profile.forges = 1
end)
local had = pieces(personOf(one).profile)
sim:run(Grind.Find.every + 2)
check("then one a minute", #kinds == 1 and kinds[1] == "1 free", table.concat(kinds, ", "))
check("a find is one emblem", pieces(personOf(one).profile) == had + 4, pieces(personOf(one).profile) - had)
check("its player sees it", one.view.training.found and one.view.training.found.n == 1 and Content.lootItem[one.view.training.found.id] ~= nil)

-- ───────────── stations open and are bought ─────────────

local function waves(n)
	give(one, function(profile)
		profile.yard.level, profile.yard.waves = 1, n
	end)
	sim:run(0.6)
end
waves(Rounds.count(1))
check("won waves open the free ones, and the beast moves up", one.view.training.target == "L1S4", one.view.training.target)
one:ask("Train", "L1S2", FLAME)
sim:run(0.5)
check("a weaker one can be picked", one.view.training.target == "L1S2")
local gives = one.view.training.rate
one:ask("BuyStation", "L2P")
one:ask("BuyStation", "L1S3")
sim:run(0.5)
check("no station of a level that is not reached yet", next(personOf(one).profile.yard.own) == nil)
sim:run(2)
check("signs and page may sell all four", one.view.sale.station10 and one.view.sale.station20 and one.view.sale.station30 and one.view.sale.station59)
one:ask("BuyStation", "L1P")
sim:run(1)
check("the golden one is bought and the beast moves there", one.view.yard.own.L1P == true and one.view.training.target == "L1P", one.view.training.target)
check("100x pays ten times as much as 10x", near(one.view.training.rate, gives * 10, 0.05), one.view.training.rate / gives)
sim:run(2)
one:ask("BuyStation", "L1P")
sim:run(0.5)
check("nobody buys it twice", personOf(one).profile.yard.wants.station59 == nil)
sim:run(Grind.Find.every + 2)
check("it finds as a golden one", kinds[#kinds] == "1 premium", kinds[#kinds])

-- a payment that comes in much later: for the level it was meant for, never for nothing
local save = personOf(one).profile
save.cleared = 2
check("three levels are open", Levels.top(save) == 3)
check("asked for level 2", Yard.want(save, "L2R1") == "station10")
save.cleared = 4
check("the payment goes to level 2", Yard.give(save, "station10").id == "L2R1" and save.yard.own.L2R1 == true)
check("without a wish to the highest level", Yard.give(save, "station10").id == "L5R1")
check("then to the next one without it", Yard.give(save, "station10").id == "L4R1")
check("the same twice in a row", Yard.give(save, "station10").id == "L3R1" and Yard.give(save, "station10").id == "L1R1")
check("and in the end to a level that is still to come", Yard.give(save, "station10").id == "L6R1")
save.rebirths, save.cleared = 1, 6
check("bought stations stay after a rebirth", Yard.get(save, "L1P").open and Yard.get(save, "L2R1").open and not Yard.get(save, "L7P").owned)
check("a rebirth opens its own station", Yard.get(save, "R1").open and not Yard.get(save, "R2").open)
save.rebirths, save.cleared, save.yard.own = 0, 0, { L1P = true }
People.changed(personOf(one), true)

-- where paid chances are forbidden, a bought station finds what a free one does
Harness.market.restricted = true
local two = Bot.new(sim, "Two", 102, { seed = 4 })
sim:run(0.5)
begin(two)
give(two, function(profile)
	own(profile, FLAME)
	profile.forges, profile.yard.own = 1, { L1P = true }
end)
two:ask("Train", "L1P", FLAME)
one:ask("Train", "", "")
sim:run(1)
table.clear(kinds)
sim:run(Grind.Find.every + 2)
check("no paid chances where they are forbidden", two.view.training.target == "L1P" and #kinds == 1 and kinds[1] == "1 free", table.concat(kinds, ", "))
Harness.market.restricted = false
sim:leave(two.player)
Loot.found = found

-- ───────────── the way there ─────────────

local function gap(bot, at)
	local p = bot.player.Character.HumanoidRootPart.CFrame.Position
	return V3.new(p.X - at.X, 0, p.Z - at.Z).Magnitude
end
one:ask("Travel", "square")
sim:run(0.5)
check("back to the square", gap(one, FOOT) > 40, gap(one, FOOT))
one:ask("Travel", "grind")
sim:run(0.5)
check("to the foot of the hill", gap(one, FOOT) < 14, gap(one, FOOT))

-- ───────────── a run in between ─────────────

one:ask("Train", "L1P", FLAME)
sim:run(0.5)
one:ask("EnterLevel", 1)
sim:run(1)
check("training rests during a run", one.view.training == nil and one.player:GetAttribute("Train") == nil)
one:ask("Travel", "grind")
sim:run(0.3)
check("nobody travels out of a run", personOf(one).run ~= nil and gap(one, FOOT) > 100, gap(one, FOOT))
one:ask("Leave")
sim:run(3)
check("and goes on at home", one.view.training ~= nil and one.view.training.target == "L1P")
one:ask("Train", "", "")
sim:run(0.5)
check("it can be stopped", one.view.training == nil)

-- ───────────── away and back ─────────────

one:ask("Train", "L1P", FLAME)
sim:run(2)
sim:leave(one.player)
sim:run(3)
check("no errors so far", #sim.errors == 0, sim.errors[1])

-- ───────────── paying and leaving ─────────────

-- The money can arrive when its player has gone. Roblox asks again when they are back: then the station is there, for
-- the level it was meant for, once and no more.
local market, golden = Harness.market, Content.shopItem.station59
golden.productId = 959
local function pay(purchase)
	local answer = { word = "none" }
	sim:spawn(function()
		answer.word = market.receipt({ PlayerId = 103, ProductId = golden.productId, PurchaseId = purchase, CurrencySpent = 59 }).Name
	end)
	return answer
end
local three
local function come()
	three = Bot.new(sim, "Three", 103, { seed = 6 })
end
local function owned() -- "L1P L2P"
	local list = {}
	for id in personOf(three).profile.yard.own do
		table.insert(list, id)
	end
	table.sort(list)
	return table.concat(list, " ")
end
come()
sim:run(0.5)
begin(three)
give(three, function(profile)
	own(profile, FLAME)
	profile.cleared, profile.forges = 3, 1
end)
three:ask("BuyStation", "L2P")
sim:run(1)
local window = market.prompts[#market.prompts]
check("the payment window opens, nothing is given yet", window and window.number == golden.productId and owned() == "", owned())
sim:leave(three.player)
sim:run(3)
local answer = pay("s1")
sim:run(2)
check("not granted while they are away", answer.word == "NotProcessedYet", answer.word)
come()
answer = pay("s1") -- Roblox asks before the save has loaded
sim:run(3)
check("back again, the station of level 2 is theirs", answer.word == "PurchaseGranted" and owned() == "L2P", `{answer.word} {owned()}`)
pay("s1")
sim:run(2)
check("the same payment gives nothing twice", owned() == "L2P", owned())
pay("s2")
sim:run(2)
check("a second payment is never for nothing", owned() == "L2P L4P", owned())
answer = pay("s3") -- and they leave in the same moment
sim:leave(three.player)
sim:run(5)
come()
if answer.word ~= "PurchaseGranted" then
	pay("s3")
end
sim:run(3)
check("paid and gone at once: it is there, and only once", owned() == "L2P L3P L4P", owned())
golden.productId = 0

-- ───────────── rebirth, with and without the item that keeps the power ─────────────

local function rebirth()
	three:ask("Rebirth")
	sim:run(2.5)
	return personOf(three).profile
end
local function ready(rebirths) -- strong, and at the level where this rebirth waits
	give(three, function(profile)
		profile.cleared, profile.might = Levels.cap(rebirths - 1) - 1, 5e6
	end)
end
stand(three, FIRST)
three:ask("Train", "L2P", FLAME)
ready(1)
local kept = rebirth()
check("a rebirth starts the power over", kept.rebirths == 1 and kept.might < 5e5, kept.might)
check("levels, beasts and stations stay", kept.cleared == 5 and kept.beasts[FLAME] ~= nil and owned() == "L2P L3P L4P", owned())
check("the training goes on, at the station the rebirth has opened", three.view.training and three.view.training.target == "R1" and three.view.training.rate > 0)
check("the next one waits six levels higher", rebirth().rebirths == 1)

local keeper = Content.shopItem.keepPower
keeper.productId = 960
ready(2)
Sim.signalOf(sim.game:GetService("MarketplaceService"), "PromptGamePassPurchaseFinished"):Fire(three.player, keeper.productId, true)
sim:run(0.5)
kept = rebirth()
check("no rebirth while the item is still being booked", kept.rebirths == 1 and kept.might >= 5e6, kept.might)
market.owned[`103 {keeper.productId}`] = true
sim:run(5)
check("then it is theirs", kept.owned.keepPower == true)
local before = personOf(three).steady
kept = rebirth()
check("with it the power stays and grows", kept.rebirths == 2 and kept.might >= 5e6 and personOf(three).steady > before, kept.might)
check("the next one waits six levels higher with it too", rebirth().rebirths == 2)
sim:leave(three.player)
sim:run(3)
come()
sim:run(2)
kept = personOf(three).profile
check("and it is still so on another day", kept.rebirths == 2 and kept.might >= 5e6 and kept.owned.keepPower == true, kept.might)
keeper.productId = 0
sim:leave(three.player)

-- power that is never lost must not run away from the levels: what a chapter gives stays far below what its levels ask for
local L = sim:need("ReplicatedStorage/Shared/Config").Level
local most = L.later ^ (L.rebirth * Rules.every)
for n = 1, 400 do
	if Rules.get(n).times > most / 10 or Rules.get(n).times <= (if n == 1 then 1 else Rules.get(n - 1).times) then
		check(`chapter {n} gives more than the last one and less than the levels ask for`, false, Rules.get(n).times)
	end
end
check("no errors after paying and rebirths", #sim.errors == 0, sim.errors[1])

-- ───────────── twenty at once ─────────────

local crowd = {}
for i = 1, 20 do
	crowd[i] = Bot.new(sim, "Trainer" .. i, 200 + i, { seed = i * 5, element = ({ "fire", "water", "air", "earth" })[i % 4 + 1] })
end
sim:run(0.5)
for _ = 1, 3 do
	for _, bot in crowd do
		bot:think()
	end
	sim:run(1)
end
local BEASTS = { "emberhound", "tollwing", "cairnhorn", "shardtail" }
for i, bot in crowd do
	stand(bot, FIRST)
	local profile = personOf(bot).profile
	profile.rebirths, profile.cleared, profile.forges = 8, 20, 1
	for _, id in BEASTS do
		own(profile, id)
	end
	People.changed(personOf(bot), true)
	bot:ask("Train", ({ "L21S1", "L20S4", "L19S4", "R8", "R7" })[i % 5 + 1], BEASTS[i % 4 + 1])
end
sim:run(5)
local all = 0
for _, bot in crowd do
	all += if bot.view.training then 1 else 0
end
check("twenty train at five stations", all == 20, all)
check("two helpers at rebirth 8", #crowd[1].view.training.team == 3, #crowd[1].view.training.team)
table.clear(sim.sent)
local clock = os.clock()
for _ = 1, 24 do -- everybody strikes all the time
	sim:run(2.5)
	for _, bot in crowd do
		strike(bot)
	end
end
local worked = os.clock() - clock
local total = 0
for name, count in sim.sent do
	total += count / 60 / 20
end
check("few messages", total < 6, string.format("%.1f a second for each player", total))
print(string.format("  20 trainers: %.1f messages a second for each player, a minute of server time took %.1f s", total, worked))
check("no errors with twenty", #sim.errors == 0, sim.errors[1])
for _, bot in crowd do
	sim:leave(bot.player)
end
sim:run(2)

-- ───────────── the Lost Chapters in a real run ─────────────

local hero = Bot.new(sim, "Hero", 301, { seed = 9, element = "fire" })
sim:run(0.5)
begin(hero)
hero:ask("Twin", "tideAtlas")
hero:ask("Curse", 2)
sim:run(0.5)
check("nothing is open before the rebirths", hero.view.chapters.twin == "" and hero.view.chapters.curse == 0 and hero.view.chapters.gauge == nil)

local function strength(profile, power) -- in hundredths of what level 1 asks for
	profile.might = power * 10 * profile.might / personOf(hero).steady
end
give(hero, function(profile)
	profile.rebirths, profile.cleared = 20, 1
	profile.settings.race = "off" -- a speed run takes the middle note by itself, and here the cards are looked at
	profile.books.tideAtlas = { n = 1 }
	profile.beasts.emberhound = { star = 0, aspect = "", rank = "F", level = 1 }
	profile.beast = "emberhound"
end)
check("power is multiplied for good", near(personOf(hero).boosts.might, 3 * 5 * 8 * 13, 0.001), personOf(hero).boosts.might)
give(hero, function(profile)
	strength(profile, 3500) -- enough for all of level 1, with the curse
end)
hero:ask("Twin", hero.view.book)
sim:run(0.3)
check("the same book cannot be both", hero.view.chapters.twin == "")
local gain, luck = hero.view.boosts.gain, hero.view.boosts.luck
hero:ask("Twin", "tideAtlas")
hero:ask("Curse", 2)
sim:run(0.5)
check("second book chosen", hero.view.chapters.twin == "tideAtlas" and hero.player:GetAttribute("Twin") == "tideAtlas")
check("curse chosen", hero.view.chapters.curse == 2 and hero.player:GetAttribute("Curse") == 2)
check("a curse pays", near(hero.view.boosts.gain - gain, 0.6, 0.01) and near(hero.view.boosts.luck - luck, 0.6, 0.01), hero.view.boosts.gain)

local strikes, twins, mixes, blows, hits, offers, notesMost, giants, wasGiant = {}, 0, 0, 0, 0, 0, 0, 0, false
function hero:on_strike(e)
	table.insert(strikes, e)
	if e.from == "twin" then
		twins += 1
		mixes += if e.mix then 1 else 0
	elseif e.from == "giant" then
		blows += 1
	end
end
function hero:on_hit(e)
	hits += e.n or 0
end
local asked, cursed = nil, false
hero.loaded = stay
local think = hero.think
function hero:think()
	local mine = self.view.chapters
	if mine.offer and mine.til ~= asked then
		asked = mine.til
		offers += 1
		if offers == 1 then
			self:ask("Note", 1) -- the second time nobody picks, so the middle one is taken
		end
	end
	notesMost = math.max(notesMost, #mine.notes)
	if mine.giant and not wasGiant then
		giants += 1
	end
	wasGiant = mine.giant ~= nil
	if self.run and not cursed then
		cursed = true
		self:ask("Curse", 0)
	end
	think(self)
end
hero:ask("EnterLevel", 1)
Bot.play(sim, { hero }, 150)
check("no change of the curse during a run", hero.view.chapters.curse == 2, hero.view.chapters.curse)
check("the second grimoire strikes", twins > 20, twins)
check("every fourth strike mixes", math.abs(mixes - twins // 4) <= 1, `{mixes} of {twins}`)
check("fire and water make Steam", strikes[1] and (function()
	for _, e in strikes do
		if e.mix then
			return e.mix == "Steam" and e.book == "tideAtlas" and e.hitAt ~= nil and e.x ~= nil
		end
	end
	return false
end)())
if notesMost < 2 or blows < 5 then
	Bot.play(sim, { hero }, 120)
end
check("notes after bosses", offers >= 2 and notesMost >= 2, `{offers} offers, {notesMost} notes`)
check("the beast grows", giants >= 1 and blows >= 5, `{giants} times, {blows} blows`)
print(`  a long run: {twins} strikes of the second grimoire, {mixes} mixed, giant {giants} times with {blows} blows, {notesMost} notes, fell {hero.falls} times`)
hero:ask("Leave")
hero.think = function() end
sim:run(4)
check("notes end with the run", #hero.view.chapters.notes == 0 and hero.view.chapters.offer == nil)
check("the giant is small again", hero.player:GetAttribute("Giant") == nil and hero.view.chapters.giant == nil)
check("no errors in the run", #sim.errors == 0, sim.errors[1])

-- ───────────── the page and the pen ─────────────

local might = personOf(hero).boosts.might
give(hero, function(profile)
	profile.rebirths, profile.chapters.curse, profile.settings.bookAuto = 30, 0, "off"
end)
check("power is multiplied for good again", near(personOf(hero).boosts.might, might * 21 * 34, 0.001), personOf(hero).boosts.might)
give(hero, function(profile)
	strength(profile, 110)
end)
local from = { page = 0, pen = 0 }
function hero:on_strike(e)
	if from[e.from] then
		from[e.from] += 1
	end
end
hero.think = think
hero:ask("EnterLevel", 1)
local function fighting() -- plays on until enough enemies stand there
	for _ = 1, 60 do
		local run, root = personOf(hero).run, hero.player.Character.HumanoidRootPart.CFrame.Position
		local n = 0
		for _, foe in if run and run.phase == "fight" then run.fight.foes else {} do
			n += if foe.kind ~= "barrier" and (foe.x - root.X) ^ 2 + (foe.z - root.Z) ^ 2 < 45 ^ 2 then 1 else 0
		end
		if n >= 2 then
			return run.fight
		end
		Bot.play(sim, { hero }, 0.5)
	end
	return personOf(hero).run.fight
end
local fight = fighting()
hero:ask("Page")
sim:run(0.2)
local where = hero.player:GetAttribute("Page")
check("a page falls down", where ~= nil and hero.view.chapters.page ~= nil, where)
sim:run(0.8)
local slowed, walked = 0, 0
for _, foe in fight.foes do
	slowed += if foe.slow == Rules.page.slow and foe.slowUntil > fight.now then 1 else 0
end
check("enemies on it are slow", slowed >= 1, slowed)
hero:ask("Page")
sim:run(0.3)
check("one page at a time", hero.player:GetAttribute("Page") == where)
Bot.play(sim, { hero }, Rules.page.lie + 1)
check("it shuts over them", from.page == 1, from.page)

give(hero, function(profile)
	strength(profile, 500)
end)
local ring, square = {}, {}
for i = 0, 13 do
	ring[i + 1] = { math.cos(i / 13 * math.pi * 2) * 11, math.sin(i / 13 * math.pi * 2) * 11 }
end
for i = 1, 5 do
	square[i] = { 200 + i * 5, 0 }
end
fighting()
for _, odd in { "zz$!", "a", Rules.pack(square), string.rep("z", 56) } do
	hero:ask("Pen", odd)
end
sim:run(0.3)
check("odd lines are refused", hero.player:GetAttribute("Pen") == nil and from.pen == 0)
sim:run(1)
fighting()
hero:ask("Pen", Rules.pack(ring))
sim:run(0.2)
local script = Rules.script(Rules.even(ring))
check("the pen writes what was drawn", hero.player:GetAttribute("Pen") ~= nil and hero.view.chapters.pen ~= nil)
check("a closed line has a seal", script.seal ~= nil and from.pen == #script.blows + 1, `{from.pen} strikes`)
hero:ask("Pen", "")
sim:run(0.3)
check("the pen rests", from.pen == #script.blows + 1, from.pen)
give(hero, function(profile)
	profile.settings.bookAuto = "on"
end)
local laid = { Page = {}, Pen = {} }
local function count(name)
	local n = 0
	for _ in laid[name] do
		n += 1
	end
	return n
end
function hero:think()
	for name, seen in laid do
		seen[self.player:GetAttribute(name) or "none"] = true
	end
	think(self)
end
Bot.play(sim, { hero }, 50)
local pages, lines = count("Page") - 1, count("Pen") - 1
check("both work by themselves", pages >= 1 and lines >= 1, `{pages} pages, {lines} lines`)
print(`  50 s by themselves: {pages} pages, {lines} lines, fell {hero.falls} times`)
hero:ask("Leave")
hero.think = function() end
sim:run(4)
check("nothing stays after the run", hero.player:GetAttribute("Page") == nil and hero.player:GetAttribute("Pen") == nil)
check("no errors with the page and the pen", #sim.errors == 0, sim.errors[1])

done()
