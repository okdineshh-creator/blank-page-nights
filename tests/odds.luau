--!nocheck
-- Every chance a player reads is the chance the server rolls. A pretend player opens the real pages, the test reads every
-- row of them, sends the real request and compares the rows with the list the server has just rolled with.
-- Usage: tools/bin/lune run tests/odds
local Harness = require("./harness")
local Sim = require("../tools/lune/sim")
local check, done = Harness.checks("odds")
local SERVER, RULES, PHONE = "ServerScriptService/Server/Systems/", "ReplicatedStorage/Shared/Rules/", "StarterPlayer/StarterPlayerScripts/Client/"
local sim = Harness.new()
for _, id in { "ashimp", "cinderhound", "bonecrawler", "gloombat", "hellmaw", "veilstalker", "colossus", "archdrake" } do
	sim:need("ReplicatedStorage/Shared/Content/Tiers/" .. id).open = true -- also those whose look is not finished yet
end
sim:start("ServerScriptService/Server")
sim:run(0.2)
local player = sim:join("Reader", 101)
sim:run(0.5)
local get = Harness.client(sim, player)
local State, Actions = get("State"), get("Actions")
local UI, Library = sim:need(PHONE .. "UI"), sim:need(PHONE .. "Library")
local Anvil, Posts = sim:need(PHONE .. "UI/Screens/Forge"), sim:need(PHONE .. "UI/Parts/Posts")
local People, Pay, Shop = sim:need(SERVER .. "People"), sim:need(SERVER .. "Pay"), sim:need(SERVER .. "Shop")
local Content, Grind = sim:need("ReplicatedStorage/Shared/Content"), sim:need("ReplicatedStorage/Shared/Content/Grind")
local Loot, Mix, Odds, Tiers = sim:need(RULES .. "Loot"), sim:need(RULES .. "Mix"), sim:need(RULES .. "Odds"), sim:need(RULES .. "Tiers")
sim:run(1)
Actions.chooseElement("fire")
sim:run(1)
Actions.chooseClan("lanternMoths")
sim:run(1)
Library.stop()
sim:run(0.5)
local person = People.get(player)
local profile = person.profile

-- the server takes over what the test has changed, and the phone hears about it
local function fresh()
	People.changed(person)
	sim:run(0.6)
end

-- ───────────── reading a page ─────────────

local function inside(name)
	return player.PlayerGui:FindFirstChild(name, true)
end
-- "12.5%" and everything that stands in the same row, for the leaf that is open. Beside the forge the right side says what
-- more luck would bring: "Gatewarden, New, 1,500%". Those rows go into ladder
local function leaf(rows, ladder)
	for _, side in { "First", "Second" } do
		local box = inside(side)
		local words = {}
		for _, item in if box then box:GetChildren() else {} do
			if item:IsA("TextLabel") then
				local name, word = words[#words - 1], words[#words]
				local share, each = string.match(item.Text, "^([%d%.]+)%%(.*)$")
				if word == "New" or word == "Yours" then
					table.insert(ladder, { name = name, luck = tonumber((string.gsub(item.Text, "[%%,]", ""))) or 0 })
				elseif name and share and each == "" then
					table.insert(rows, { name = name, word = word, share = tonumber(share) })
				elseif name and share and each == " each" then -- "2 unknown devils, Devil, 0.005% each"
					table.insert(rows, { name = "Unknown devil", word = word, share = tonumber(share) * tonumber(string.match(name, "^%d+")) })
				end
				table.insert(words, item.Text)
			end
		end
	end
	return rows, ladder
end
-- opens the Details page of a place and reads all its leaves
local function read(from)
	UI.close()
	sim:run(0.2)
	UI.open("chances", from)
	sim:run(0.3)
	local rows, ladder = leaf({}, {})
	local of = nil
	for _, item in player.PlayerGui:GetDescendants() do
		of = of or (item:IsA("TextLabel") and string.match(item.Text, "^1 of (%d+)$"))
	end
	for _ = 2, tonumber(of) or 1 do
		local arrows = {}
		for _, item in inside("Second"):GetDescendants() do
			if item:IsA("TextButton") and item.Name ~= "Back" and not string.find(item.Name, "Back") then
				table.insert(arrows, item)
			end
		end
		Sim.signalOf(arrows[#arrows], "Activated"):Fire()
		sim:run(0.2)
		leaf(rows, ladder)
	end
	return rows, ladder
end

-- name -> percent. Two rows of the same name (a beast that comes with two ranks) stay apart by their word
local function byName(rows)
	local out, sum = {}, 0
	for _, row in rows do
		local key = `{row.name}, {row.word}`
		out[key] = (out[key] or 0) + row.share
		sum += row.share
	end
	return out, sum
end
-- the page and the server agree about every row
local function same(what, rows, real)
	local shown, sum = byName(rows)
	local wrong
	for key, percent in real do
		if math.abs((shown[key] or -1) - percent) > 2e-6 then
			wrong = `{key}: the page says {shown[key]}, the server rolls {percent}`
		end
	end
	for key, percent in shown do
		if not real[key] and percent > 0 then
			wrong = `{key}: only on the page, {percent}`
		end
	end
	check(`{what}: every row is what the server rolls`, wrong == nil and #rows > 0, wrong or "the page is empty")
	check(`{what}: together 100%`, math.abs(sum - 100) < 1e-4, sum)
end

-- ───────────── the forge ─────────────

local saw = {}
do
	local pick = Mix.pick
	Mix.pick = function(list, at)
		table.insert(saw, list)
		return pick(list, at)
	end
end
Pay.rng = function()
	return 0.3
end
local now = { mix = {}, charm = nil, level = 1 }
Anvil.now = function()
	return now.mix, now.charm, now.level
end
local ask = get("Actions").ask
local function forge(what, mix, charm, level)
	now.mix, now.charm, now.level = mix, charm, level or Mix.level(mix) or 1
	for _, id in mix do
		profile.loot[id] = 40
	end
	profile.forgeAt = 0 -- hot again, see tests/heat
	fresh()
	local rows, ladder = read("forge")
	saw = {}
	UI.close()
	ask("Forge", mix, 1, charm or "none")
	sim:run(1)
	Library.stop()
	sim:run(0.3)
	local real = {}
	for _, one in saw[1] or {} do
		local devil = one.devil and not profile.beasts[one.id]
		local name = if devil then "Unknown devil" else Content.beast[one.id].name
		local key = `{name}, {if one.devil then Content.devil.name else "Rank " .. Content.rank[one.rank].name}`
		real[key] = (real[key] or 0) + one.units / Odds.Total * 100
	end
	check(`{what}: one forge, one roll`, #saw == 1, #saw)
	same(what, rows, real)
	-- with exactly the luck the page names the beast it names comes, and with one percent less it does not
	local wrong, each = nil, Mix.strength(1, mix, charm)
	for i, step in ladder do
		local there = Mix.sure(profile, mix, charm, step.luck / 100 / each)
		local short = step.luck > 0 and Mix.sure(profile, mix, charm, (step.luck - 1) / 100 / each).rank == there.rank
		if Content.beast[there.id].name ~= step.name or math.floor(there.from * 100 + 0.5) ~= step.luck or short or (i > 1 and step.luck >= ladder[i - 1].luck) then
			wrong = `{step.name} for {step.luck}%, the server makes {there.id}`
		end
	end
	check(`{what}: more luck brings what the page says`, wrong == nil and #ladder == (if charm == "ultra" then 2 else #Content.ranks), wrong or #ladder)
	local devils = 0
	for _, row in rows do
		devils += if row.word == Content.devil.name or string.find(row.word, "From level") then row.share else 0
	end
	return devils
end
local function near(a, b)
	return math.abs(a - b) < 1e-6
end

profile.forges, profile.loot = 3, {}
profile.cleared = 1
local five = function(id)
	return table.create(5, id)
end
check("a new player on level 1: no devil", near(forge("scraps from level 1", five("scrap")), 0))
check("level 2: 1 in 10,000", near(forge("scraps from level 2", five("scrap.2")), 0.01))
profile.lucky, profile.ultra = 20, 20
check("Lucky Ink: 1 in 10,000", near(forge("with Lucky Ink", five("gem.2"), "lucky"), 0.01))
check("Ultra Luck: 1 in 10,000", near(forge("with Ultra Luck", { "gem.2", "horn.2", "frostTear.2", "bellTongue.2", "scrap.2" }, "ultra"), 0.01))
profile.ups["power.luck"], profile.kills = 60, 90000
check("a lucky player: 1 in 10,000", near(forge("with a lot of luck", { "bone.2", "shard.2", "shard.2", "gear.2", "scale.2" }), 0.01))
profile.bought.devilInk = 5
check("Devil Ink: 1 in 1,000", near(forge("with Devil Ink", five("horn.2"), "lucky"), 0.1))
local before = profile.used.devilInk
check("Devil Ink on level 1: still none", near(forge("Devil Ink on level 1", five("gem"), "lucky"), 0) and profile.used.devilInk == before)
profile.ups["power.luck"] = 900
check("the rite: 1 in 10", near(forge("five Devil Emblems", five("devilEmblem"), "lucky"), 10))
profile.beasts.overlord = { star = 0, rank = "SS", level = 2, aspect = "bright" }
check("the rite when one devil is already there: 1 in 10", near(forge("five Devil Emblems, one devil owned", five("devilEmblem"), "lucky"), 10))

-- the item that keeps the forge hot makes some of 100 forges better, and never touches a devil
local skip = Grind.Heat.skip
local function better() -- the percent of S and of SS in the list of the last roll
	local out = { S = 0, SS = 0 }
	for _, one in saw[1] do
		if not one.devil then
			out[one.rank] = (out[one.rank] or 0) + one.units / Odds.Total * 100
		end
	end
	return out
end
profile.ups["power.luck"], profile.kills, profile.bought.devilInk, profile.used.devilInk, profile.forgeFree = 0, 0, nil, nil, -1
check("the Hot Forge: a devil stays 1 in 10,000", near(forge("scraps in the Hot Forge", five("scrap.2")), 0.01))
check("and its text says how much S and SS it brings", better().S == skip.S and better().SS == skip.SS and string.find(Content.shopItem.hotForge.detail, `{skip.S}% S and {skip.SS}% SS`, 1, true) ~= nil, better().S)
check("the Hot Forge on level 1: no devil", near(forge("scraps from level 1 in the Hot Forge", five("scrap")), 0))
profile.ups["power.luck"] = 20
check("where the emblems make an S already, only SS comes on top", near(forge("gems in the Hot Forge", five("gem.2")), 0.01) and better().SS == skip.SS and better().S > 98.9, better().SS)
profile.ups["power.luck"] = 900
check("and an SS stays an SS", near(forge("the best of all in the Hot Forge", five("gem.2")), 0.01) and better().S == 0 and near(better().SS, 99.99), better().SS)

Harness.market.restricted = true
Shop.join(person)
profile.ups["power.luck"], profile.bought.devilInk = 0, 5
check("where paid chances are forbidden: 1 in 10,000", near(forge("bought ink that does not count", five("horn.2")), 0.01))
check("five level two Storm Horns earn S without a paid boost", near(better().S, 99.99) and better().SS == 0)
check("the restricted Hot Forge adds no S or SS to scrap", near(forge("restricted scrap", five("scrap.2")), 0.01) and better().S == 0 and better().SS == 0)
profile.forgeFree, profile.ups["power.luck"] = 0, 900

-- ───────────── the stations ─────────────

do
	local asked
	local found = Loot.found
	Loot.found = function(level, kind, rng)
		asked = { level = level, kind = kind }
		return found(level, kind, rng)
	end
	-- what the page says, and what the first find of a minute there is rolled with
	local function station(id, restricted)
		Harness.market.restricted = restricted
		Shop.join(person)
		profile.yard.own[id] = true
		fresh()
		local rows = read("station:" .. id)
		UI.close()
		asked = nil
		ask("Train", id, "")
		sim:run(Grind.Find.every + 5, 0.25)
		ask("Train", "", "")
		local real = {}
		for _, one in if asked then Loot.foundOdds(asked.level, asked.kind) else {} do
			real[`{Content.lootItem[Loot.piece(Content.rank[one.rank].order, asked.level)].name}, Rank {Content.rank[one.rank].name}`] = one.units / Odds.Total * 100
		end
		same(`{id}{if restricted then " where paid chances are forbidden" else ""}`, rows, real)
		return if asked then asked.kind else "no find"
	end
	local free, premium
	for _, row in Posts.all(State.view) do
		free = if row.level == 1 and not row.price then row.id else free
		premium = if row.level == 1 and row.kind == "premium" then row.id else premium
	end
	check("a free station", station(free, false) == "free")
	check("the golden station", station(premium, false) == "premium")
	check("the golden station finds like a free one where paid chances are forbidden", station(premium, true) == "free")
	Loot.found = found
end

-- ───────────── the altar and the vessel ─────────────

do
	local rollBook, luck = Odds.rollBook, nil
	Odds.rollBook = function(counters, with, rng)
		luck = with
		return rollBook(counters, with, rng)
	end
	for _, level in { 0, 3 } do
		profile.ups["power.luck"], profile.kills, profile.ink, profile.bookPity = level, 0, 1e15, {}
		fresh()
		local rows = read("altar")
		UI.close()
		ask("RollBook", 1)
		sim:run(0.5)
		Library.stop()
		sim:run(0.3)
		local many, real = {}, {}
		for _, book in Content.books do
			many[book.rarity] = (many[book.rarity] or 0) + (if book.withBeast then 0 else 1)
		end
		for _, entry in Odds.altar(luck) do
			for _, book in Content.books do
				if book.rarity == entry.id and not book.withBeast then
					real[`{book.name}, {sim:need("ReplicatedStorage/Shared/Theme").Rarity[book.rarity].name}`] = entry.units / many[entry.id] / Odds.Total * 100
				end
			end
		end
		same(`the altar with luck level {level}`, rows, real)
		-- and the roll follows the list: every place from 0 to 100%, with fresh counters
		local got, n = {}, 5000
		for i = 0, n - 1 do
			local id = rollBook({}, luck, function()
				return (i + 0.5) / n
			end)
			got[Content.book[id].rarity] = (got[Content.book[id].rarity] or 0) + 1
		end
		local fits = true
		for _, entry in Odds.altar(luck) do
			fits = fits and math.abs(got[entry.id] / n - entry.units / Odds.Total) <= 1 / n
		end
		check(`the altar with luck level {level}: the roll follows the list`, fits)
	end
	Odds.rollBook = rollBook

	local allies, list = Odds.allies, nil
	Pay.area(profile, Content.openAreas[1].id).open = true
	profile.torn = 1000
	fresh()
	local rows = read("library")
	UI.close()
	local openVessel = Odds.openVessel
	Odds.openVessel = function(who, rng)
		list = allies(who)
		return openVessel(who, rng)
	end
	ask("OpenVessel")
	sim:run(0.5)
	Library.stop()
	sim:run(0.3)
	local real = {}
	for _, one in list or {} do
		local knight = Content.knight[one.id]
		real[`{knight.name}, {sim:need("ReplicatedStorage/Shared/Theme").Rarity[knight.rarity].name}`] = one.units / Odds.Total * 100
	end
	same("the vessel", rows, real)
	Odds.openVessel = openVessel
end

-- ───────────── after a boss, and the loot on the map ─────────────

do
	local rows = read("boss")
	local real = {}
	for _, one in Tiers.shares() do
		real[`{Content.beast[one.id].name}, {Content.tier[one.tier].name}`] = one.units / Tiers.Total * 100
	end
	same("who follows after a boss", rows, real)
	local line = ""
	for _, item in inside("First"):GetChildren() do
		line = if item:IsA("TextLabel") and string.find(item.Text, "last boss") then item.Text else line
	end
	local said = string.gmatch(line, "([%d%.]+)%%")
	for _, who in { "mid", "captain" } do
		local comes, percent = 0, said()
		for i = 0, 999 do
			comes += if Tiers.roll(who, function()
				return (i + 0.5) / 1000
			end) then 1 else 0
		end
		check(`the page says how often after this boss: {who}, {comes / 10}%`, tonumber(percent) == comes / 10, line)
	end

	-- the map shows the likeliest ranks in whole percent: against 20,000 small enemies there, without luck and with a lot of it
	local top = sim:need(RULES .. "Levels").top(profile)
	for _, level in { 0, 400 } do
		profile.ups["power.luck"] = level
		fresh()
		UI.close()
		sim:run(0.2)
		UI.open("map")
		sim:run(0.3)
		local dice, seen, n, all = sim.env.Random.new(7), {}, 20000, 0
		for _ = 1, n do
			for _, id in Loot.drops(top, { kind = "knight", role = "light" }, 0, person.boosts, function()
				return dice:NextNumber()
			end) do
				local rank = Content.lootItem[id].rank
				seen[rank], all = (seen[rank] or 0) + 1, all + 1
			end
		end
		local texts, real = {}, {}
		for _, item in player.PlayerGui:GetDescendants() do
			if item:IsA("TextLabel") and string.match(item.Text, "^%d+%%$") then
				table.insert(texts, tonumber(string.sub(item.Text, 1, -2)))
			end
		end
		for _, times in seen do
			table.insert(real, times / all * 100)
		end
		table.sort(texts, function(a, b)
			return a > b
		end)
		table.sort(real, function(a, b)
			return a > b
		end)
		local fits = #texts >= 3
		for i, text in texts do
			fits = fits and math.abs(text - (real[i] or 0)) < 1.6
		end
		check(`the map with luck level {level}: {math.floor(real[1] + 0.5)}% and {math.floor(real[2] + 0.5)}%`, fits, table.concat(texts, " "))
	end
end
UI.close()
sim:run(0.3)
check("no errors", #sim.errors == 0, sim.errors[1])
done()
