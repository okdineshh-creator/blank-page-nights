--!nocheck
-- The training yard and the Lost Chapters on a running server: pay, golden marks, twenty trainers at once, and every way
-- to play that rebirths open. Usage: tools/bin/lune run tests/yard [phone]
-- With "phone" the whole phone side runs too, for one player among other trainers: does anything there go wrong?
local Bot = require("./bot")
local Harness = require("./harness")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local check, done = Harness.checks("yard")
local stores = {}
local sim = Harness.server({ stores = stores })
local V3, CF, new = sim.env.Vector3, sim.env.CFrame, sim.env.Instance.new
local Content, Yard, Rules = sim:need("ReplicatedStorage/Shared/Content"), sim:need("ReplicatedStorage/Shared/Rules/Yard"), sim:need("ReplicatedStorage/Shared/Rules/Chapters")
local People = sim:need("ServerScriptService/Server/Systems/People")

-- ───────────── a yard to train in ─────────────

local MIDDLE = V3.new(150, 0, 84)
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
for i = 1, Yard.places do
	local part = child(spots, "Part", string.format("Train%02d", i))
	part.CFrame = CF.new(MIDDLE + V3.new(math.cos(i / 20 * math.pi * 2) * 40, 0, math.sin(i / 20 * math.pi * 2) * 40))
end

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
-- picks grimoire and clan, and walks into the yard
local function begin(bot)
	for _ = 1, 3 do
		bot:think()
		sim:run(1)
	end
	stand(bot, MIDDLE)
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
	end
	local BEASTS = { "puddle", "amberhorn", "smokestack", "candlehorn" }
	for i, bot in bots do
		give(bot, function(profile)
			profile.rebirths, profile.cleared, profile.settings.tutorial = 19, 30, "done"
			profile.books.tideAtlas = { n = 1 }
			for _, id in BEASTS do
				profile.beasts[id] = { star = 0, aspect = "" }
			end
			profile.beast = BEASTS[i]
		end)
		bot:ask("Train", Yard.targets[i * 2 - 1].id, BEASTS[i])
	end
	local me, Workspace = bots[1], sim.game:GetService("Workspace")
	local get = Harness.client(sim, me.player)
	local State, Actions, Run = get("State"), get("Actions"), get("RunView")
	local clock = os.clock()
	local taps = 0
	for _ = 1, 40 do
		sim:run(0.5)
		local training = State.view.training
		if training and training.mark and training.mark.id ~= taps then
			taps = training.mark.id
			Actions.ask("Mark", taps)
		end
	end
	check("the phone sees the training", State.view.training ~= nil and State.view.training.target == "post")
	check("marks were tapped", taps >= 2, taps)
	check("the board knows me", State.boards.mine ~= nil and State.boards.mine.power.value > 0)
	for _, target in Yard.targets do
		Actions.ask("Train", target.id, "puddle")
		sim:run(3)
		check(target.id .. " on the phone", State.view.training and State.view.training.target == target.id)
	end
	print(string.format("  38 s in the yard took %.1f s", os.clock() - clock))
	give(me, function(profile)
		profile.rebirths = 20
	end)
	sim:run(5) -- the chapter opens in front of the player
	give(me, function(profile)
		profile.might = 15000 * profile.might / personOf(me).steady
	end)
	Actions.ask("Twin", "tideAtlas")
	Actions.ask("Curse", 3)
	sim:run(1)
	Actions.ask("EnterLevel", 1)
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
	check("strikes reach the phone", strikes.twin > 5, strikes.twin)
	check("cards after the first boss", seen.offer)
	check("the beast grew", seen.giant)
	print(string.format("  60 s of fighting took %.1f s: %d strikes, %d giant blows", os.clock() - clock, strikes.twin, strikes.giant))
	give(me, function(profile)
		profile.rebirths, profile.settings.bookAuto = 30, "off"
	end)
	give(me, function(profile)
		profile.might = 3000 * profile.might / personOf(me).steady -- weak enough that the enemies live long
	end)
	sim:run(5) -- two chapters open
	for _ = 1, 15 do
		play(3)
		if personOf(me).run and personOf(me).run.phase == "fight" then
			break
		end
	end
	local Pen, middle = get("Pen"), Run.centre
	roblox.implementMethod("Camera", "ScreenPointToRay", function(self, x, y)
		return self:ViewportPointToRay(x, y)
	end)
	Workspace.CurrentCamera.CFrame = CF.new(middle + V3.new(0, 40, 40), middle)
	Pen.down(500, 300)
	for i = 1, 30 do
		Pen.to(500 + math.sin(i / 30 * math.pi * 2) * 120, 200 + math.cos(i / 30 * math.pi * 2) * 100)
		sim:run(0.03)
	end
	local text = Pen.up()
	check("a finger draws a line", text ~= nil and #text >= 20, text)
	Actions.ask("Page")
	Actions.ask("Pen", text)
	sim:run(0.5)
	check("the server takes it", me.player:GetAttribute("Pen") ~= nil and me.player:GetAttribute("Page") ~= nil)
	Bot.play(sim, { me }, 9)
	Actions.ask("Leave")
	sim:run(5)
	check("no errors on the phone", #sim.errors == 0, sim.errors[1])
	done()
end

-- ───────────── one trainer ─────────────

local one = Bot.new(sim, "One", 101, { seed = 3 })
sim:run(0.5)
begin(one)
check("nobody trains before they ask", one.view.training == nil)
give(one, function(profile)
	profile.might, profile.cleared = 50000, 5 -- big enough for whole numbers
end)
one:ask("Train", "post", "")
sim:run(1.2)
local t = one.view.training
check("the grimoire trains alone", t and t.target == "post" and t.beast == "" and t.place == 1, t and t.beast)
check("everybody sees it", one.player:GetAttribute("Train") == "1|post|", one.player:GetAttribute("Train"))
local rate, power, earned = t.rate, one.view.power, t.earned
sim:run(60)
check("a minute pays what the sign says", near(one.view.training.earned - earned, rate, 0.12), `{one.view.training.earned - earned} of {rate}`)
check("the power level went up", one.view.power > power, `{power} to {one.view.power}`)

one:ask("Train", "quill", "")
sim:run(0.5)
check("a sealed target stays sealed", one.view.training.target == "post")
one:ask("Train", "post", "puddle")
sim:run(0.5)
check("a beast you do not own cannot train", one.view.training.beast == "")

give(one, function(profile)
	profile.beasts.puddle = { star = 0, aspect = "" }
	profile.beasts.amberhorn = { star = 0, aspect = "" }
end)
one:ask("Train", "post", "puddle")
sim:run(1.5)
check("the beast trains", one.view.training.beast == "puddle" and #one.view.training.team == 1)
check("a beast is worth twice a grimoire", near(one.view.training.rate, rate * 2, 0.35), one.view.training.rate)
sim:run(25)
check("the beast learns", (one.view.beasts.puddle.train or 0) > 5, one.view.beasts.puddle.train)

-- ───────────── golden marks ─────────────

local function mark()
	for _ = 1, 80 do
		if one.view.training and one.view.training.mark then
			return one.view.training.mark
		end
		sim:run(0.25)
	end
	return nil
end
local m = mark()
check("a golden mark comes up", m ~= nil)
local before = one.view.training.earned
one:ask("Mark", m.id + 1)
sim:run(0.3)
check("a wrong mark pays nothing", one.view.training.mark ~= nil and one.view.training.streak == 0)
one:ask("Mark", m.id)
one:ask("Mark", m.id)
sim:run(0.3)
check("a tap pays once", one.view.training.streak == 1 and one.view.training.mark == nil, one.view.training.streak)
m = mark()
one:ask("Mark", m.id)
sim:run(0.3)
check("a second one in a row is worth more", one.view.training.streak == 2, one.view.training.streak)
m = mark()
sim:run(Yard.mark.stay + 1)
one:ask("Mark", m.id)
sim:run(0.3)
check("too late ends the streak", one.view.training.streak == 0, one.view.training.streak)
stand(one, V3.new(0, 3, 150))
sim:run(12)
check("no marks far from the yard", one.view.training.mark == nil)
check("it goes on training while they are elsewhere in the lobby", one.view.training.earned > before)

-- ───────────── a run in between ─────────────

one:ask("EnterLevel", 1)
sim:run(1)
check("training rests during a run", one.view.training == nil and one.player:GetAttribute("Train") == nil)
one:ask("Leave")
sim:run(3)
check("and goes on at home", one.view.training ~= nil and one.view.training.target == "post")
one:ask("Train", "", "")
sim:run(0.5)
check("it can be stopped", one.view.training == nil)

-- ───────────── away and back ─────────────

one:ask("Train", "post", "puddle")
sim:run(2)
local learned = one.view.beasts.puddle.train
sim:leave(one.player)
sim:run(3)
check("no errors so far", #sim.errors == 0, sim.errors[1])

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
local BEASTS = { "puddle", "amberhorn", "smokestack", "candlehorn" }
for i, bot in crowd do
	stand(bot, MIDDLE)
	local profile = personOf(bot).profile
	profile.rebirths, profile.cleared = 8, 20
	for _, id in BEASTS do
		if Content.beast[id] then
			profile.beasts[id] = { star = 0, aspect = "" }
		end
	end
	People.changed(personOf(bot), true)
	bot:ask("Train", Yard.targets[i % 6 + 1].id, BEASTS[i % 4 + 1])
end
sim:run(5)
local places, all = {}, 0
for _, bot in crowd do
	local training = bot.view.training
	if training and not places[training.place] then
		places[training.place] = true
		all += 1
	end
end
check("twenty trainers, twenty places", all == 20, all)
check("two helpers at rebirth 8", #crowd[1].view.training.team == 3, #crowd[1].view.training.team)
table.clear(sim.sent)
local clock = os.clock()
sim:run(60)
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
	profile.books.tideAtlas = { n = 1 }
	profile.beasts.puddle = { star = 0, aspect = "" }
	profile.beast = "puddle"
end)
check("power is multiplied for good", near(personOf(hero).boosts.might, 3 * 5 * 8 * 13, 0.001), personOf(hero).boosts.might)
give(hero, function(profile)
	strength(profile, 700)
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
if notesMost < 2 then
	Bot.play(sim, { hero }, 30)
end
check("notes after bosses", offers >= 2 and notesMost >= 2, `{offers} offers, {notesMost} notes`)
check("the beast grows", giants >= 1 and blows >= 5, `{giants} times, {blows} blows`)
print(`  a run of 150 s: {twins} strikes of the second grimoire, {mixes} mixed, giant {giants} times with {blows} blows, {notesMost} notes, fell {hero.falls} times`)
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
