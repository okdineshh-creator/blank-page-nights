--!nocheck
-- Writes docs/RULES.md from the real game data, so the page can never disagree with the game.
-- Run: rojo build default.project.json -o dist/game.rbxl && lune run tools/lune/rulespage
local fs = require("@lune/fs")
local Sim = require("./sim")
local sim = Sim.new("dist/game.rbxl")
local function need(p)
	return sim:need("ReplicatedStorage/Shared/" .. p)
end
local Config, Content, Rounds, Odds, Fmt, Theme = need("Config"), need("Content"), need("Rules/Rounds"), need("Rules/Odds"), need("Util/Fmt"), need("Theme")
local out = {}
local function w(s)
	table.insert(out, s or "")
end
local function cap(s)
	return string.upper(string.sub(s, 1, 1)) .. string.sub(s, 2)
end
local function list(attacks)
	local names = {}
	for _, a in attacks do
		table.insert(names, a.name)
	end
	return table.concat(names, ", ")
end

w("# Blank Page Nights: the rules")
w("")
w("*Draft 1, 24 Dec 2026. Written straight from the game's data. Numbers may still move while a test bot plays the game; names and rules are settled unless you change them. Every name, knight, boss, beast and book here is our own.*")
w("")
w("## The game in one minute")
w("1. The Unwriter wiped the colour out of the world. You are an ink knight with one blank book.")
w("2. Pick fire, water, air or earth and press your hand on the page. You get **one free grimoire**, common (75%) or uncommon (25%). Then choose a clan.")
w("3. Break the barrier of an area. Clear waves of drained knights. **After every second wave a boss appears.**")
w("4. You attack only with your **grimoire** and your **beast**. Hold to cast, aim is automatic, dodge the floor warnings.")
w("5. Every win pours colour back into the area, and it never leaves again.")
w("6. Ink buys stronger books and book levels. Torn pages from beasts and bosses open the **Endless Library**, where beasts and ally knights climb out of a vessel.")
w("7. At **level 50** you can be reborn: twice the damage and ink, then three times, then four.")
w("")
w("## Clans")
w("| Clan | What it gives |")
w("|---|---|")
for _, c in Content.clans do
	local t = {}
	for _, p in c.perks do
		table.insert(t, p.text)
	end
	w(`| **{c.name}** | {c.line}. {table.concat(t, ", ")} |`)
end
w("")
w("## Areas, knights and bosses")
for _, area in Content.openAreas do
	local first, last = Rounds.get(area, 1).recommended, Rounds.get(area, #area.rounds).recommended
	w("")
	w(`### {area.order}. {area.name}`)
	w(`*{area.line}.* {cap(area.element)} magic. Recommended power {Fmt.number(first)} to {Fmt.number(last)}. {#area.rounds} rounds, then it loops and gets harder.`)
	w("")
	w("| Who | What | Fights with | As your ally |")
	w("|---|---|---|---|")
	local ks = {}
	for _, k in Content.knight do
		if k.area == area.id then
			table.insert(ks, k)
		end
	end
	table.sort(ks, function(a, b)
		return Theme.Rarity[a.rarity].order < Theme.Rarity[b.rarity].order
	end)
	for _, k in ks do
		w(`| **{k.name}** | {cap(k.role)} knight. {k.about} | {k.attack.name} | {k.ally.text} ({k.rarity}) |`)
	end
	for _, kind in { "mid", "captain" } do
		for _, r in area.rounds do
			if r.kind == kind then
				local b = Content.boss[r.boss]
				w(`| **{b.name}** | {if kind == "mid" then "Mid boss" else "Captain"}. {b.title} | {list(b.attacks)} | {if b.book then "Can drop the " .. Content.book[b.book].name else ""} |`)
				break
			end
		end
	end
	if #area.wild > 0 then
		local n = {}
		for _, id in area.wild do
			table.insert(n, Content.beast[id].name)
		end
		w("")
		w(`Wild beasts here: {table.concat(n, ", ")}.`)
	end
end
w("")
w("### Sealed at launch, seen from far away")
for _, area in Content.areas do
	if not area.open then
		w(`- **{area.name}** ({area.element}). {area.line}. {if area.id == "sleepingGiant" then "Bosses: Burr the Roller, Baron Flea. First update." else "Bosses: The Red Pen, The Unwriter. The ending."}`)
	end
end
w("")
w("## Beasts")
w("Beat it in the wild first, then it can climb out of a vessel. Each one fights beside you on its own, has a special with its own button and an ultimate with a cutscene.")
w("")
w("| Beast | | Lives in | On its own | Special | Ultimate |")
w("|---|---|---|---|---|---|")
for _, b in Content.beasts do
	w(`| **{b.name}** | {cap(b.rarity)}, {b.element}. {b.about} | {Content.area[b.area].name} | {b.basic.name} | {b.special.name} | {b.ultimate.name} |`)
end
w("")
w("## Grimoires")
w("| Book | Rarity | Magic | | Where from |")
w("|---|---|---|---|---|")
for _, b in Content.books do
	w(`| **{b.name}** | {cap(b.rarity)} | {cap(b.element)} | {b.about} | {if b.starter then "Starter or altar" elseif b.area then "Altar, or its captain in " .. Content.area[b.area].name else "Altar only"} |`)
end
w("")
w("## Spells")
w(`Skill 1 opens at level {Config.Skill.skill1}, skill 2 at level {Config.Skill.skill2}. The burst is your ultimate until you own a beast.`)
w("")
w("| Magic | Hold to cast | Skill 1 | Skill 2 | Burst |")
w("|---|---|---|---|---|")
for _, id in { "fire", "water", "air", "earth", "sound", "paper", "glass", "storm", "frost", "ink" } do
	local s = Content.spells[id]
	w(`| **{Content.element[id].name}** | {s.basic.name} | {s.skill1.name} | {s.skill2.name} | {s.burst.name} |`)
end
w("")
w("## Power and levels")
w("- **Power** is the one big number: level x book x book level x rebirths x boosts x beast. It is exactly the damage you do.")
w(`- Each level adds {math.floor((Config.Power.perLevel - 1) * 100 + 0.5)}%. Book rarity multiplies: common 1, uncommon {Config.Power.rarity.uncommon}, rare {Config.Power.rarity.rare}, epic {Config.Power.rarity.epic}, legendary {Config.Power.rarity.legendary}, mythic {Config.Power.rarity.mythic}.`)
w("- Each round shows its recommended power as **Easy**, **Fair** or **Hard**.")
w(`- Book levels go to {Config.Book.maxLevel} and belong to you, so a new book is never weaker. The cover changes at 5, 10, 15 and 20.`)
w("- Losing costs nothing. You are up again in three seconds, same round.")
w("- The ultimate waits 60 seconds; every hit makes it shorter.")
w("")
w("## Rebirth")
w(`At level {Config.Level.rebirth}, always. You lose your level and ink. You keep books, book level, beasts, allies, areas and colour. Damage and ink become x2, then x3, x4 and on.`)
w("")
for i, p in Config.Rebirth.perks do
	w(`{i}. **{p.name}.** {p.text}.`)
end
w("")
w("Ranks: " .. (function()
	local t = {}
	for _, r in Config.Ranks do
		table.insert(t, if r.rebirths == 0 then r.name else `{r.name} ({r.rebirths})`)
	end
	return table.concat(t, ", ")
end)() .. `. The ten strongest are called {Config.TopRank}.`)
w("")
w("## Farming while away")
w("- **Auto-farm** opens after your first captain. Full pay. It never dodges and saves the ultimate for bosses, so playing yourself is still faster.")
w(`- **Offline pay** is {Config.Offline.share * 100}% of your farm speed for up to {Config.Offline.hours} hours. Roblox disconnects idle players after 20 minutes, so this takes over from there.`)
w("")
w("## Chances, shown in the game too")
w(`**Altar** (one roll costs about {Config.Altar.waves} waves of ink, no Robux):`)
w("")
w("| Common | Uncommon | Rare | Epic | Legendary | Mythic |")
w("|---|---|---|---|---|---|")
local row = {}
for _, r in Config.Altar.odds do
	table.insert(row, r.chance .. "%")
end
w("| " .. table.concat(row, " | ") .. " |")
w("")
w(`Certain by: epic {Config.Altar.sure.epic} rolls, legendary {Config.Altar.sure.legendary}, mythic {Config.Altar.sure.mythic}. A captain drops its own book {Config.Altar.captainBook * 100}% of the time, and always by the {Config.Altar.captainBookSure}th win.`)
w("")
w(`**Endless Library** ({Config.Vessel.pages} torn pages fill one vessel). Captains from area 2 give {Config.Vessel.fromCaptain}, a wild beast gives {Config.Vessel.fromWild}, the first win over each wild beast gives {Config.Vessel.fromWildFirst}.`)
w("")
w(`- Your **first vessel always holds a beast**. After that a beast comes {Config.Vessel.beastChance * 100}% of the time and always by the {Config.Vessel.beastSure}th vessel. The counter is on screen.`)
w("- Otherwise an ally knight climbs out. Allies follow you home and give the boosts listed above. Three at a time.")
w("- Only beasts you have beaten can appear. Between them, rare counts 60, epic 30, legendary 9.")
w("- A double makes the one you have stronger, up to five stars.")
w("")
w("## What the council kept, cut and added")
w("**Kept:** clans, one free starter grimoire, the breakable barrier, waves with a boss after every second one, automatic aim, a dodge, ultimates with a cutscene, beasts at your side, the altar, book levels, rebirth at 50, auto-farm, offline pay, colour that comes back for good, ranks, codes, three leaderboards (power, ink earned, waves cleared), friends bonus, an effects setting for weak phones.")
w("")
w("**Changed:** you pick the magic of your first book and luck only decides common or uncommon. Everyone fights their own waves, so nobody steals kills. The briar maze became a sleeping giant. The ice boss breaks into shards instead of making copies.")
w("")
w("**Cut:** trading (scams), duels (a second combat system), skill trees (homework), potions (timers), anything sold for Robux.")
w("")
w("**Later:** daily reward, clan war, joining a friend's fight, the last two areas.")
w("")
w("**Added:** losing costs nothing, a collection that gives 1% more ink for each new thing you meet, ally knights, a huge shadow beast that lands and leaves after your first captain, switches to turn off any broken part without publishing again.")
w("")
fs.writeFile("docs/RULES.md", table.concat(out, "\n"))
print(`docs/RULES.md: {#out} lines`)
