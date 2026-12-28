--!nocheck
-- Writes docs/RULES.md from the real game data, so the page can never disagree with the game.
-- Run: rojo build default.project.json -o dist/game.rbxl && lune run tools/lune/rulespage
local fs = require("@lune/fs")
local Sim = require("./sim")
local sim = Sim.new("dist/game.rbxl")
local function need(p)
	return sim:need("ReplicatedStorage/Shared/" .. p)
end
local Config, Content, Theme, Fmt = need("Config"), need("Content"), need("Theme"), need("Util/Fmt")
local Rounds, Levels, Skills, Yard, Chapters, Depth =
	need("Rules/Rounds"), need("Rules/Levels"), need("Rules/Skills"), need("Rules/Yard"), need("Rules/Chapters"), need("Kit/Depth")

local out = {}
local function w(s)
	table.insert(out, s or "")
end
local function head(level, title)
	w("")
	w(string.rep("#", level) .. " " .. title)
end
-- rows of a table; the first row names the columns
local function grid(rows)
	w("")
	for i, row in rows do
		w("| " .. table.concat(row, " | ") .. " |")
		if i == 1 then
			w("|" .. string.rep("---|", #row))
		end
	end
end
local function cap(s)
	return string.upper(string.sub(s, 1, 1)) .. string.sub(s, 2)
end
local function percent(x)
	return `{math.floor(x * 100 + 0.5)}%`
end
local function names(items)
	local t = {}
	for _, item in items do
		table.insert(t, item.name)
	end
	return table.concat(t, ", ")
end
local RARITIES = { "common", "uncommon", "rare", "epic", "legendary", "mythic" }
local B, few = Config.Bonus, Config.Fight.few
local rounds = Content.openAreas[1].rounds
-- waves before the first boss of a level
local waves = 0
while rounds[waves + 1].kind == "wave" do
	waves += 1
end
local WORDS = { "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten" }
local function count(round)
	local n = 0
	for _, k in round.knights or {} do
		n += k
	end
	return n
end

-- ───────────── the short version ─────────────

w("# Blank Page Nights: the rules")
w("")
w(`*Version {Config.Version}. This page comes from the game data. The target is {Config.MaxPlayers} players per server. Roblox enforces the limit set in Creator Hub.*`)
head(2, "The game in one minute")
w("1. The Unwriter wiped the colour out of the world. You are an ink knight with one blank book.")
w(`2. Pick fire, water, air or earth and press your hand on the page. You get **one free grimoire**, uncommon {percent(Config.Starter.uncommon)} of the time and otherwise common.`)
w("3. Your first fight begins at once. Time nearly stands still while it teaches you to attack, to dash and to use your ultimate, and you always win it. Then choose a clan and **forge your first beast**.")
w(`4. Go through the gate into **Level 1**. Beat the wave, collect the loot. The barrier behind it bursts with the last enemy. **After {WORDS[waves]} waves comes a boss, after {WORDS[waves]} more the main boss of the level.**`)
w("5. After every fight you choose: go on and earn more with every wave, or **go home and keep your bag**. If you fall, the bag is lost.")
w("6. You attack only with your **grimoire** and your **beast**. They fight by themselves; your own taps go first. Nothing dodges for you, and a boss asks for it.")
w("7. The first wave is easy to win. After it you have to grow: train at Power Level Grinding, sell loot, forge grimoires and beasts, raise your spells.")
w(`8. After Level {Config.Level.rebirth} you can be **reborn**. Your power starts again, everything else stays, and you grow faster than ever.`)

-- ───────────── a run ─────────────

head(2, "A run")
w(`- **One straight line.** A level is {WORDS[#rounds]} circles behind each other, with a barrier between them. The first barrier opens when you walk up to it.`)
w("- **The barrier** cracks while the enemies before it lose health, and bursts with the last of them. Nobody has to hit it. It shows the power the next round asks for, and its colour says whether you are strong enough.")
w(`- **Few enemies, each a real opponent.** The first wave of the game has {WORDS[count(rounds[1])]}. The fewer they are, the harder each one hits, up to {few.most} times.`)
w(`- **The clock.** After a win a clock runs for {Config.Fight.back} seconds. Walk on, go home, or wait: then the same enemies come back, so you can stay in one place and farm.`)
w("- **The way on.** Behind the last barrier of a level lies the next level. The run goes on, with the same bag.")
w(`- **Enemies never grow with you.** A round is as strong as its number says, so every bit of power is felt. Whoever has {Config.Race.ahead} times the power the next round asks for runs through without a stop.`)
w(`- **Too weak for the number?** Then grow first: train at Power Level Grinding, forge, raise your spells. Every fall in the same round takes {percent(Config.Adapt.fall)} off its enemies, down to {percent(Config.Adapt.floor)}, so nobody is stuck for good.`)
w(`- **Run bonus.** Every new wave in a run adds {percent(B.step)} to power, ink and loot luck, up to {percent(B.most)}. It ends with the run.`)
w("- **Falling** ends the run. You lose the bag, your place in the level and the run bonus. Power, ink, grimoires, beasts, allies, forged upgrades and opened levels stay. Three seconds later you are in the lobby.")
w("- Everybody fights their own waves, so nobody steals kills, and friends nearby raise your ink.")

-- ───────────── loot, forge, luck ─────────────

w("")
require("./lootrules")(w, need)

-- ───────────── grimoires and spells ─────────────

head(2, "Grimoires")
local rows = { { "Book", "Rarity", "Magic", "" } }
for _, b in Content.books do
	table.insert(rows, { `**{b.name}**`, cap(b.rarity), cap(b.element), b.about .. (if b.starter then " *(a first grimoire)*" else "") })
end
grid(rows)
w("")
do
	local t = {}
	for _, rarity in RARITIES do
		if Config.Power.rarity[rarity] then
			table.insert(t, `{rarity} {Config.Power.rarity[rarity]}`)
		end
	end
	w(`Rarity multiplies your power: {table.concat(t, ", ")}. Ink raises the book level, and that level belongs to you, so a new book is never weaker. The cover changes at book level {table.concat(Config.Book.lookLevels, ", ")}.`)
end

head(2, "Spells")
rows = { { "Magic", "Basic", "Skill 1", "Skill 2", "Burst" } }
for _, id in { "fire", "water", "air", "earth", "sound", "paper", "glass", "storm", "frost", "ink" } do
	local s = Content.spells[id]
	table.insert(rows, { `**{Content.element[id].name}**`, s.basic.name, s.skill1.name, s.skill2.name, s.burst.name })
end
grid(rows)
w("")
w(`- The basic spell and the burst are yours from the start. The two skills are learned in the lobby for {Config.Skills.price.skill1} and {Config.Skills.price.skill2} ink.`)
w(`- Every rank makes a spell hit {percent(Config.Skills.gain)} harder. There is no highest rank.`)
w("- The burst is your ultimate until you own a beast. An ultimate waits 60 seconds, and every hit makes it shorter.")

-- ───────────── beasts and ultimates ─────────────

head(2, "Beasts")
w("One beast walks at your side and fights by itself. Its special and its ultimate have their own buttons.")
rows = { { "Beast", "Rarity", "Magic", "", "Special", "Ultimate" } }
for _, b in Content.beasts do
	table.insert(rows, { `**{b.name}**`, cap(b.rarity), cap(b.element), b.about, b.special.name, b.ultimate.name })
end
grid(rows)

head(3, "The rarer the beast, the bigger the ultimate")
rows = { { "Rarity", "First blow after", "Blows", "The ground stays marked", "It burns enemies", "Camera scene", "The arena turns into its world" } }
for _, rarity in RARITIES do
	local d = Depth.By[rarity]
	if d then
		table.insert(rows, {
			cap(rarity), `{d.hit} s`, tostring(#d.blows), `{d.after} s`, if d.burn > 0 then "Yes" else "No",
			if d.camera then "Yes" else "No", if d.realm then "Yes" else "No",
		})
	end
end
grid(rows)

-- ───────────── training ─────────────

head(2, "Power Level Grinding")
w(`A hill beside the square with stations where your beast attacks a target for power. Every level has eight stations of its own, and every rebirth has one. The hill shows {WORDS[Yard.levels]} levels at a time.`)
local Grind, fresh = need("Content/Grind"), { cleared = 0, rebirths = 0, yard = Yard.fresh().yard }
rows = { { "Station", "Number on level 1", "On level 2", "Opens" } }
for k = 1, Yard.each do
	local first, second = Yard.at(fresh, string.format("Station%02d", k)), Yard.at(fresh, string.format("Station%02d", Yard.each + k))
	table.insert(rows, { `**{first.target.name}**`, `{first.times}x`, `{second.times}x`, if first.price then `{first.price} Robux, for this level, forever` elseif first.open then "The start" else first.need })
end
grid(rows)
w("")
w(`- A ring closes around the target. A strike when it meets the stone warms the training up, to {Yard.heat.most} times the power. Alone the beast trains on slowly.`)
w(`- One emblem turns up every {Grind.Find.every} seconds, twice as often when the training is hot. Stations for Robux find better ones, with the exact chances on their page. Where paid chances are not allowed, they find what a free station finds.`)
w(`- The beast itself gets better too: {percent(Yard.perLevel)} stronger for each training level, for good.`)
w(`- Others who train at the same time help: {percent(Yard.friend)} more for each, up to {Yard.friends}.`)

-- ───────────── levels, knights, bosses ─────────────

head(2, "Levels")
w(`Levels go on without end. Levels 1 to {#Content.openAreas} are the areas below; after that they start again, stronger each time. Beating the main boss of a level opens the next one. Every rebirth opens {Config.Level.rebirth} more.`)
for i, area in Content.openAreas do
	local list = {}
	for n = 1, #area.rounds do
		table.insert(list, Rounds.get(i, n).recommended)
	end
	head(3, `Level {i}: {area.name}`)
	w(`*{area.line}.* {cap(area.element)} magic. Power asked: {Fmt.number(math.min(table.unpack(list)))} to {Fmt.number(math.max(table.unpack(list)))}.`)
	rows = { { "Who", "", "Fights with", "As your ally" } }
	local knights = {}
	for _, k in Content.knight do
		if k.area == area.id then
			table.insert(knights, k)
		end
	end
	table.sort(knights, function(a, b)
		local x, y = Theme.Rarity[a.rarity].order, Theme.Rarity[b.rarity].order
		return if x == y then a.name < b.name else x < y
	end)
	for _, k in knights do
		table.insert(rows, { `**{k.name}**`, `{cap(k.role)} knight. {k.about}`, k.attack.name, `{k.ally.text} ({k.rarity})` })
	end
	for _, kind in { "mid", "captain" } do
		for _, r in area.rounds do
			if r.kind == kind then
				local b = Content.boss[r.boss]
				table.insert(rows, { `**{b.name}**`, `{if kind == "mid" then "Boss" else "Captain"}. {b.title}`, names(b.attacks), if b.book then `Forge its trophies into {Content.book[b.book].name}` else "" })
				break
			end
		end
	end
	grid(rows)
	if #area.wild > 0 then
		local wild = {}
		for _, id in area.wild do
			table.insert(wild, Content.beast[id])
		end
		w("")
		w(`Wild beasts here: {names(wild)}.`)
	end
end
head(3, "Sealed for now, seen from far away")
for _, area in Content.areas do
	if not area.open then
		w(`- **{area.name}** ({area.element}). {area.line}.`)
	end
end

-- ───────────── rebirth ─────────────

head(2, "Rebirth")
w(`Ready as soon as you have opened the last level: {Levels.cap(0)}, then {Levels.cap(1)}, then {Levels.cap(2)} and on. **Only your power starts again.** Ink, loot, grimoires, beasts, allies, forged upgrades and levels stay. Damage and ink become x2, then x3, then x4, without end.`)
rows = { { "Rebirth", "You also get", "" } }
for _, p in Config.Rebirth.perks do
	table.insert(rows, { tostring(p.at), `**{p.name}**`, p.text })
end
grid(rows)

head(3, "The Lost Chapters")
w(`Every {Chapters.every} rebirths a Lost Chapter opens. Each one adds a new way to play and multiplies your power for good, by more than the one before.`)
rows = { { "Rebirth", "Chapter", "", "All power" } }
for n = 1, #Chapters.list do
	local chapter = Chapters.get(n)
	table.insert(rows, { tostring(chapter.at), `**{chapter.name}**`, chapter.text .. (if chapter.sealed then " *(sealed until an update)*" else ""), `x{chapter.times}` })
end
grid(rows)
w("")
do
	local notes = {}
	for _, note in Chapters.notes do
		table.insert(notes, note)
	end
	table.sort(notes, function(a, b)
		return a.name < b.name
	end)
	local t = {}
	for _, note in notes do
		table.insert(t, `{note.name} ({string.lower(string.sub(note.text, 1, 1))}{string.sub(note.text, 2)})`)
	end
	w(`- **Margin Notes** last until the run ends: {table.concat(t, ", ")}.`)
	w(`- **Red Ink** has {Chapters.curses} steps. Each makes enemies {percent(Chapters.harder)} stronger and power, ink and luck {percent(Chapters.richer)} better.`)
end

-- ───────────── clans, allies, away, boards ─────────────

head(2, "Clans")
rows = { { "Clan", "", "What it gives" } }
for _, c in Content.clans do
	local t = {}
	for _, p in c.perks do
		table.insert(t, p.text)
	end
	table.insert(rows, { `**{c.name}**`, c.line, table.concat(t, ", ") })
end
grid(rows)

head(2, "The Endless Library")
w(`Captains and wild beasts leave torn pages. {Config.Vessel.pages} of them fill a vessel in the Endless Library, and an **ally knight** climbs out of it. Beasts never come from a vessel, they are forged.`)
w("")
w(`Allies stand in your squad and give the boosts from the tables above, {Config.Ally.slots} at a time. A double gives a star, up to {Config.Ally.maxStar}.`)

head(2, "Farming while away")
w("- **Auto-farm** plays the runs for you: it walks on through the barriers, uses the ultimate, collects loot, goes home where the next round is too strong and trains on the hill until it is strong enough. It never dodges, so playing yourself is still faster.")
w("- **Training** goes on in the lobby for as long as you are in the game.")
w(`- **Offline pay** is {percent(Config.Offline.share)} of your farm speed for up to {Config.Offline.hours} hours. Roblox disconnects idle players after 20 minutes, so this takes over from there.`)

head(2, "Leaderboards and ranks")
w(`Three big boards stand in the lobby: most power, most Robux donated and most time played. Each shows the best eight with face, name, title and greatest deed, and statues of the first three stand in front. The lists change every {Config.Boards.every // 60} minutes in all servers at the same moment, a donation is on its board at once.`)
w("")
w(`Donations: {table.concat(Config.Donate.amounts, ", ")} Robux, or any number from {Config.Donate.least} to {Fmt.whole(Config.Donate.most)}. They bring nothing in the game. How it works: docs/DONATIONS.md.`)
w("")
do
	local t = {}
	for _, r in Config.Ranks do
		table.insert(t, if r.rebirths == 0 then r.name else `{r.name} ({r.rebirths})`)
	end
	w(`Your title grows with your rebirths: {table.concat(t, ", ")}. The ten strongest are called {Config.TopRank}.`)
end

-- ───────────── Robux ─────────────

head(2, "For Robux")
w("Everything that makes you stronger can also be earned by playing. Ink, torn pages and loot are never sold.")
rows = { { "Item", "", "Robux", "" } }
for _, item in Content.shop do
	table.insert(rows, { `**{item.name}**`, item.line, tostring(item.price), if item.kind == "pass" then "Once, forever" elseif item.limit then "Once" else "As often as you like" })
end
grid(rows)
w("")
w("Items that change chances show the exact numbers first and are hidden where Roblox does not allow them.")
w("")

fs.writeFile("docs/RULES.md", table.concat(out, "\n"))
print(`docs/RULES.md: {#out} lines`)
