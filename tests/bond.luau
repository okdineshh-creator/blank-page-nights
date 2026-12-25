--!nocheck
-- The bond with a beast on a real server, animals that run with the knights, and small enemies that shy away from a devil.
-- Usage: tools/bin/lune run tests/bond
local roblox = require("@lune/roblox")
local Harness = require("./harness")
local check, done = Harness.checks("bond")

local sim = Harness.server()
local function need(path)
	return sim:need("ReplicatedStorage/Shared/" .. path)
end
local Config, Content, Net, Rounds, Bond = need("Config"), need("Content"), need("Net"), need("Rules/Rounds"), need("Rules/Bond")
local Fight = sim:need("ServerScriptService/Server/Systems/Fight")
local Pay = sim:need("ServerScriptService/Server/Systems/Pay")
local People = sim:need("ServerScriptService/Server/Systems/People")
local Runs = sim:need("ServerScriptService/Server/Systems/Runs")

-- ───────────── one player and one beast ─────────────

local player = sim:join("Ann", 1)
sim:run(1)
local person = People.get(player)
local profile = person.profile
profile.book, profile.books, profile.clan, profile.might, profile.cleared = "matchbook", { matchbook = { n = 1 } }, "lanternMoths", 1e6, 3
profile.beasts, profile.beast = { puddle = { star = 0, aspect = "bright", rank = "F" } }, "puddle"
profile.settings.race = "off" -- so that every round waits for the test
People.changed(person)
sim:run(0.3)

local said = {}
local say = Runs.say
Runs.say = function(who, event, fields, ...)
	if event == "bond" then
		table.insert(said, fields)
	end
	return say(who, event, fields, ...)
end
local own = profile.beasts.puddle
sim:spawn(function()
	Runs.enter(person, 2)
end)
sim:run(3)
local function round() -- through the wall and into the circle. Returns everybody who waits there
	Harness.onward(sim, person)
	for _ = 1, 40 do
		if person.run.phase == "fight" then
			break
		end
		sim:run(0.25)
	end
	local run, foes = person.run, {}
	player.Character.HumanoidRootPart.CFrame = roblox.CFrame.new(run.fight.x, 3, run.fight.z)
	for _, foe in run.fight.foes do
		table.insert(foes, foe)
	end
	return foes
end
local function win(foes) -- one touch is enough for each of them
	for _ = 1, 40 do
		if person.run.phase ~= "fight" then
			break
		end
		for _, foe in foes do
			foe.hp = math.min(foe.hp, 1)
		end
		sim:run(0.5)
	end
end
own.bond = Config.Bond.need[1] - 0.2 -- the player here is far ahead of level 1, so a wave counts a quarter
local before = person.stats.share
local crowd = round()
check("a round is on", person.run.phase == "fight" and #crowd >= 3, person.run.phase)
win(crowd)
check("a won wave fills the bond", own.star == 1 and own.bond == 0, `{own.star} {own.bond}`)
check("the phone hears it", #said == 1 and said[1].beast == "puddle" and said[1].stage == 1 and said[1].name == Config.Bond.names[1], #said)
check("and everybody sees it", player:GetAttribute("Bond") == 1 and player:GetAttribute("BeastStar") == 1)
check("a stage makes the beast stronger", math.abs(person.stats.share / before - Bond.strength(1)) < 0.001, person.stats.share / before)
own.bond = Config.Bond.need[2] - 5
Pay.train(person, 5)
check("training counts as well", own.star == 2)
sim:run(0.3)

-- ───────────── animals among the knights ─────────────

local met, small = 0, 0
for _ = 1, 8 do
	for _ = 1, 40 do
		if not person.run or person.run.phase == "gate" then
			break
		end
		sim:run(0.25)
	end
	if person.run and person.run.phase == "gate" then
		local foes = round()
		local info = Rounds.get(person.run.level, person.run.index)
		local animals = {}
		for _, foe in foes do
			if foe.kind == "beast" and not foe.boss then
				table.insert(animals, foe)
			end
		end
		local want = 0
		for _, n in info.beasts or {} do
			want += n
		end
		if want > 0 and info.kind == "wave" then
			met += 1
			small += #animals
			check("as many animals as announced", #animals == want, `{#animals} of {want}`)
			local wild = Content.beast[animals[1].content].wild
			check("with two lighter attacks", #animals[1].attacks == 2 and animals[1].attacks[1].damage < wild.attacks[1].damage)
		end
		win(foes)
		sim:run(3)
	end
end
check("animals join the waves", met >= 2, met)

-- ───────────── near a devil ─────────────

local function fear(beast)
	local fight = Fight.new({ x = 0, z = 0, radius = 48, now = 0, rng = function() return 0.5 end, emit = function() end })
	local stats = table.clone(person.stats)
	stats.beast, stats.health = beast, 1e12
	local f = fight:join(7, stats)
	f.auto, f.bookAuto, f.beastAuto = false, false, false
	fight:begin({ kind = "wave", knights = { [next(Content.knight)] = 4 } }, 100, 1e9)
	local clock, backed, near = 0, 0, 0
	for _ = 1, 30 * 20 do
		clock += 0.05
		fight:place(7, 0, 0, 0)
		fight:step(clock, 0.05)
		for _, foe in fight.foes do
			near += 1
			backed += if clock < foe.dreadTill then 1 else 0
		end
	end
	return backed / near
end
local devil = next(Content.grind.Beast.devils)
check("nobody backs away from a small beast", fear("puddle") == 0)
local share = fear(devil)
check("small enemies back away from a devil now and then", share > 0.03 and share < 0.35, share)

for _, e in sim.errors do
	check("no errors", string.sub(tostring(e), 1, 5) == "warn:", e)
end
done()
