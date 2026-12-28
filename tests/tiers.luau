--!nocheck
-- The beasts that follow a player home after a boss fight: exact chances that nothing can move, the switch for beasts that
-- are not finished yet, what lands in the save, and the moment on the phone.
-- Usage: tools/bin/lune run tests/tiers
local Harness = require("./harness")
local check, done = Harness.checks("tiers")

local Shared, Systems = "ReplicatedStorage/Shared/", "ServerScriptService/Server/Systems/"
local ROWS = Shared .. "Content/Tiers/"
local ALL = { "ashimp", "cinderhound", "bonecrawler", "gloombat", "hellmaw", "veilstalker", "colossus", "archdrake" }
local FOUR = { "ashimp", "gloombat", "hellmaw", "archdrake" }

-- A game in which exactly these beasts are finished. nil = as the files say
local function game(open, options)
	options = options or {}
	options.quiet = true
	local sim = Harness.new(options)
	for _, row in if open then sim.game:GetService("ReplicatedStorage").Shared.Content.Tiers:GetChildren() else {} do
		local id = row.Name
		sim:need(ROWS .. id).open = table.find(open, id) ~= nil
	end
	return sim
end
local function shares(sim)
	local out, all = {}, 0
	for _, one in sim:need(Shared .. "Rules/Tiers").shares() do
		out[one.id] = one.units
		all += one.units
	end
	return out, all
end
local function listed(sim)
	local n = 0
	for _, beast in sim:need(Shared .. "Content").beasts do
		n += if beast.tier then 1 else 0
	end
	return n
end

-- ───────────── chances ─────────────
do
	local sim = game(ALL)
	local Tiers, Content = sim:need(Shared .. "Rules/Tiers"), sim:need(Shared .. "Content")
	local units, all = shares(sim)
	check("all eight share exactly 100%", all == 100000, all)
	check("60 percent Common", units.ashimp == 30000 and units.cinderhound == 30000)
	check("25 percent Uncommon", units.bonecrawler == 12500 and units.gloombat == 12500)
	check("11 percent Rare", units.hellmaw == 5500 and units.veilstalker == 5500)
	check("4 percent Legendary", units.colossus == 2000 and units.archdrake == 2000)
	check("players can own all eight", listed(sim) == 8)

	-- the roll walks over the same list: every 50th place from 0 to 100%
	local got, at = {}, 0
	for i = 0, 1999 do
		at = i
		local id = Tiers.roll("captain", function()
			return (at + 0.5) / 2000
		end, true)
		got[id] = (got[id] or 0) + 1
	end
	local right = true
	for id, n in units do
		right = right and got[id] == n / 50
	end
	check("the roll gives exactly what the list says", right)

	local comes, order = Tiers.chance("captain") / 100, 0
	local function fixed(value)
		return function()
			return value
		end
	end
	check("just inside the chance somebody comes", Tiers.roll("captain", fixed(comes - 1e-6)) ~= nil)
	check("just outside nobody does", Tiers.roll("captain", fixed(comes)) == nil)
	check("a wave brings nobody", Tiers.roll("light", fixed(0)) == nil and Tiers.roll("heavy", fixed(0)) == nil)
	check("the last boss brings one more often than the one in the middle", Tiers.chance("captain") > Tiers.chance("mid") and Tiers.chance("mid") > 0)

	-- strength between the ranks of the forge, Legendary like S
	local Loot, Grind = sim:need(Shared .. "Rules/Loot"), sim:need(Shared .. "Content/Grind")
	local power = Grind.Beast.power
	local function strong(id)
		return Loot.beastShare(id, { rank = "SS", star = 0, level = 1 }) -- a wrong rank in the save changes nothing
	end
	check("Common between F and E", strong("ashimp") > power.F and strong("ashimp") < power.E)
	check("Uncommon between D and C", strong("gloombat") > power.D and strong("gloombat") < power.C)
	check("Rare between B and A", strong("hellmaw") > power.B and strong("hellmaw") < power.A)
	check("Legendary like S", strong("archdrake") == power.S)
	local colors = {}
	for _, id in FOUR do
		local grade = Loot.grade(id, { rank = "F" })
		colors[grade.color:ToHex()] = true
		check(`{id} shows its tier, {grade.name}`, grade == Content.tier[Content.beast[id].tier] and grade.order > order)
		order = grade.order
	end
	check("a beast from the forge still shows its rank", Loot.grade("emberhound", { rank = "C" }).name == "C" and Loot.grade("overlord", {}).name == "Devil")

	-- they stay out of the forge, and none of them is a devil
	local Mix, clean = sim:need(Shared .. "Rules/Mix"), true
	local profile = Loot.fresh()
	profile.forges, profile.beasts, profile.owned, profile.bought, profile.cleared = 9, {}, {}, {}, 40
	for _, rank in { "scrap", "gem" } do
		for _, luck in { 1, 50 } do
			for _, entry in Mix.odds(profile, { rank, rank, rank, rank, rank }, nil, luck, true) do
				clean = clean and Content.beast[entry.id].tier == nil
			end
		end
	end
	check("the forge never makes one", clean)
	for _, id in ALL do
		clean = clean and not Loot.isDevil(id) and Content.beast[id].rank ~= "DEVIL"
	end
	check("none of them is a devil", clean)
	check("devils stand at the end of the list", Content.beasts[#Content.beasts].rank == "DEVIL")
end

-- ───────────── the switch ─────────────
do
	local four, all = shares(game(FOUR))
	check("one in every tier: it gets the whole share", all == 100000 and four.ashimp == 60000 and four.gloombat == 25000 and four.hellmaw == 11000 and four.archdrake == 4000)
	local three = game({ "ashimp", "cinderhound", "gloombat", "hellmaw" })
	local Tiers = three:need(Shared .. "Rules/Tiers")
	check("a tier with nobody keeps all of them out", not Tiers.open() and listed(three) == 0 and Tiers.chance("captain") == 0)
	check("and nobody ever comes", Tiers.roll("captain", function()
		return 0
	end, true) == nil)

	-- as the files are now: whoever is open has a body and its effects
	local now = game(nil)
	local find = now.game:GetService("ReplicatedStorage").Shared.Looks.Beasts
	local fx = now.game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("Beasts", true)
	local ready, missing = 0, ""
	local weights, total = shares(now)
	local counts, sums = {}, {}
	for _, row in now.game:GetService("ReplicatedStorage").Shared.Content.Tiers:GetChildren() do
		local id = row.Name
		local data = now:need(ROWS .. id)
		if data.open then
			counts[data.tier] = (counts[data.tier] or 0) + 1
			sums[data.tier] = (sums[data.tier] or 0) + (weights[id] or 0)
			ready += 1
			missing ..= if find:FindFirstChild(id) and fx and fx:FindFirstChild(id) then "" else id .. " "
		end
	end
	check(`{ready} finished, each with look and effects`, ready == listed(now) and missing == "", missing)
	check("three of each lower tier plus two legendary", counts.common == 3 and counts.uncommon == 3 and counts.rare == 3 and counts.legendary == 2)
	check("actual roster keeps the exact promised odds", total == 100000 and sums.common == 60000 and sums.uncommon == 25000 and sums.rare == 11000 and sums.legendary == 4000)
end

-- ───────────── on the server ─────────────
local stores = {}
local hooks, said = {}, {}
local function server(jobId)
	hooks, said = {}, {}
	local sim = game(ALL, { stores = stores, jobId = jobId, storeLag = 0.1, flags = { IsStudio = false } })
	local Runs = sim:need(Systems .. "Runs")
	local real = Runs.onKill
	Runs.onKill = function(fn)
		table.insert(hooks, fn)
		real(fn)
	end
	Runs.say = function(person, name, fields)
		if name == "follow" then
			table.insert(said, { person = person, fields = fields })
		end
	end
	sim:start("ServerScriptService/Server")
	sim:run(0.3)
	sim.toasts = {}
	table.insert(sim.taps, function(player, message, words)
		if message == "Toast" then
			table.insert(sim.toasts, { player = player, words = words })
		end
	end)
	return sim, sim:need(Systems .. "People"), sim:need(Systems .. "Pay")
end
local turn = 0 -- how many chances were drawn since a listener was called
local function falls(person, captain, level, phase, soon) -- soon = right after the last one, nil = the rest is over
	person.profile.followAt = if soon then person.profile.followAt else 0
	for _, fn in hooks do
		turn = 0
		fn(person, { kind = "boss", content = "crackbell", role = "boss", boss = true, captain = captain, x = 4, z = -60, last = true }, { level = level, recommended = 1000, bonus = 0, phase = phase or "fight" })
	end
end

do
	local sim, People, Pay = server("tiers-a")
	local poor, rich = sim:join("Poor", 901), sim:join("Rich", 902)
	sim:run(1)
	local a, b = People.get(poor), People.get(rich)
	for _, person in { a, b } do
		person.profile.beasts = { emberhound = { star = 0, rank = "F", aspect = "bright", level = 1 } }
		person.profile.beast = "emberhound"
	end
	-- the rich one has every pass, every charm and all the luck in the world
	for _, item in sim:need(Shared .. "Content").shop do
		b.profile.owned[item.id] = true
		b.profile.bought[item.id] = 50
	end
	b.profile.lucky, b.profile.ultra, b.profile.rebirths = 99, 99, 30
	b.profile.ups["power.luck"], b.profile.ups["power.drops"] = 40, 40
	People.changed(b)

	-- the very first one is sure, at the last boss of a level, and only once
	Pay.rng = function()
		return 0.999
	end
	falls(a, false, 1)
	check("the boss in the middle promises nothing", #said == 0 and a.profile.follows == 0)
	falls(a, true, 1)
	check("the first last boss always brings one", #said == 1 and a.profile.follows == 1)
	falls(a, true, 1)
	check("the second one promises nothing", #said == 1 and a.profile.follows == 1)
	falls(b, true, 1)
	check("the first one is sure for the rich one too", #said == 2 and b.profile.follows == 1)

	-- no luck and nothing bought moves the border by a hair
	local Tiers = sim:need(Shared .. "Rules/Tiers")
	for _, case in { { "captain", true }, { "mid", false } } do
		local border = Tiers.chance(case[1]) / 100
		for _, person in { a, b } do
			local before = person.profile.follows
			Pay.rng = function()
				return border + 1e-9
			end
			falls(person, case[2], 5)
			local none = person.profile.follows == before
			Pay.rng = function()
				return border - 1e-9
			end
			falls(person, case[2], 5)
			check(`{person.player.Name}, {case[1]}: the chance is the same`, none and person.profile.follows == before + 1)
		end
	end

	-- what a beast is worth: from this level, a second one is a star, and a stronger one comes to your side a little later
	a.profile.beasts = { emberhound = { star = 0, rank = "F", aspect = "bright", level = 1 } }
	a.profile.beast = "emberhound"
	Pay.rng = function() -- somebody comes, and it is the last one on the list
		turn += 1
		return if turn == 1 then 0 else 0.9999
	end
	local function legend(level)
		falls(a, true, level)
	end
	table.clear(sim.toasts)
	legend(7)
	local own = a.profile.beasts.colossus
	check("a Legendary beast is in the save at once", own and own.star == 0 and own.level == 7 and own.rank == "S")
	local last = said[#said].fields
	check("the phone hears what it was", last.id == "colossus" and last.tier == "legendary" and last.isNew and last.level == 7 and last.x == 4 and last.z == -60)
	check("the old beast stays until the new one has arrived", a.profile.beast == "emberhound")
	sim:run(5)
	check("then the stronger one walks beside you", a.profile.beast == "colossus" and a.stats.beast == "colossus")
	local heard, self = 0, 0
	for _, toast in sim.toasts do
		if string.find(tostring(toast.words), "Infernal Colossus", 1, true) then
			heard += if toast.player == rich then 1 else 0
			self += if toast.player == poor then 1 else 0
		end
	end
	check("a Legendary one is news for the others", heard == 1 and self == 0, `{heard} {self}`)
	legend(3)
	check("a second one is a star, and the higher level stays", own.star == 1 and own.level == 7 and not said[#said].fields.isNew)
	local most = sim:need(Shared .. "Config").Beast.maxStar
	for _ = 1, most do
		legend(3)
	end
	check("with every star it fills the Ultra Luck bar instead", own.star == most and said[#said].fields.full == true and a.profile.ultraBar > 0)

	-- strong players run through weak levels in seconds: after one has come, all bosses bring nobody for a while
	local rest, came = Tiers.rest, a.profile.follows
	falls(a, true, 3, nil, true)
	falls(a, false, 9, nil, true)
	check("then there is a rest", a.profile.follows == came and Tiers.wait(a.profile, sim.env.workspace:GetServerTimeNow()) > rest - 60)
	a.profile.followAt -= rest - 30
	falls(a, true, 3, nil, true)
	check("nobody comes before it is over", a.profile.follows == came)
	a.profile.followAt -= 31
	falls(a, true, 3, nil, true)
	check("and then the next one can", a.profile.follows == came + 1)
	falls(b, true, 3)
	local other = b.profile.follows
	falls(b, true, 3, nil, true)
	check("nothing bought makes the rest shorter", b.profile.follows == other)

	-- somebody who lies on the ground gets nobody, and falling later takes nobody away
	local count = #said
	legend(3)
	falls(a, true, 3, "down")
	check("nobody comes to somebody who has fallen", #said == count + 1)
	sim:run(2)
	local errors = Harness.real and Harness.real(sim) or sim.errors
	check("no errors", #errors == 0, errors[1])
	a.profile.followAt = 1234567
	sim:leave(poor)
	sim:leave(rich)
	sim:run(6)
end

do
	local sim, People = server("tiers-b")
	local again = sim:join("Poor", 901)
	sim:run(2)
	local p = People.get(again).profile
	check("it is still there on the next server", p.beasts.colossus ~= nil and p.beasts.colossus.level == 7 and p.beast == "colossus" and p.follows > 0)
	check("and so is the rest: coming back does not end it", p.followAt == 1234567, p.followAt)
end

-- ───────────── on the phone ─────────────
do
	local sim = game(ALL)
	sim:start("ServerScriptService/Server")
	sim:run(0.3)
	local player = sim:join("Guest", 7)
	Harness.client(sim, player)
	sim:run(3)
	local Run = sim:need("StarterPlayer/StarterPlayerScripts/Client/Controllers/RunView")
	local Rigs = sim:need("StarterPlayer/StarterPlayerScripts/Client/Controllers/Rigs")
	local spawned, spawn = {}, Rigs.spawn
	Rigs.spawn = function(kind, id, o)
		local rig = spawn(kind, id, o)
		if kind == "Beasts" then
			spawned[id] = rig
		end
		return rig
	end
	check("the moment is there", Run ~= nil)
	local Net = sim:need(Systems .. "Link")
	for _, case in { { "emberhound", "legendary" }, { "tollwing", "common" } } do -- bodies that surely exist
		table.clear(spawned)
		Net.send(player, "Run", { { name = "follow", fields = { id = case[1], tier = case[2], isNew = true, star = 0, level = 1, x = 0, z = -20 } } })
		sim:run(2.2, 1 / 30)
		local rig = spawned[case[1]]
		check(`{case[2]}: the beast climbs out of the light`, rig ~= nil and rig.alive and math.abs(rig.at.Position.Y) < 0.2, rig and rig.at.Position.Y)
		sim:run(3, 1 / 30)
		check(`{case[2]}: and is gone afterwards`, rig ~= nil and not rig.alive)
	end
	Net.send(player, "Run", { { name = "follow", fields = { id = "nobody", tier = "rare", isNew = true, star = 0, level = 1, x = 0, z = -20 } } })
	sim:run(4, 1 / 30)
	check("no errors on the phone", #sim.errors == 0, sim.errors[1])
end
done()
