--!nocheck
-- The loot, forge and luck chapters of docs/RULES.md, written from the real game data. Used by rulespage.luau:
--   require("./lootrules")(w, need)      w(line) adds a line, need("Rules/Forge") loads a shared module
return function(w, need)
	local Content, Forge, Mix, Total = need("Content"), need("Rules/Forge"), need("Rules/Mix"), need("Rules/Odds").Total
	local Chance = need("Util/Chance")
	local G = Content.grind
	local B, D = G.Beast, G.Drop
	local function percent(units)
		local s = string.format("%.3f", units / Total * 100)
		return (string.gsub(string.gsub(s, "0+$", ""), "%.$", "")) .. "%"
	end
	local function things(needs)
		local t = {}
		for _, item in Content.loot do
			if needs[item.id] then
				table.insert(t, `{needs[item.id]} {item.name}`)
			end
		end
		return table.concat(t, ", ")
	end
	local function commas(n)
		return (string.gsub(string.gsub(tostring(n), "(%d)(%d%d%d)$", "%1,%2"), "^,", ""))
	end
	local function whole(n)
		return math.floor(n + 0.5)
	end
	-- "Fire brings Ember Hound, Water brings Drownlight, ..."
	local function firsts()
		local t = {}
		for _, element in { "fire", "water", "earth", "air" } do
			table.insert(t, `{Content.element[element].name} brings {Content.beast[G.First.beast[element]].name}`)
		end
		return table.concat(t, ", ")
	end

	w("## Loot and the bag")
	w("Every enemy can leave loot on the ground. Walk over it and it flies into your bag; auto-farm collects by itself. Better loot has a taller light.")
	w("")
	w("| Rank | Loot | | Calls | Sells for |")
	w("|---|---|---|---|---|")
	for _, item in Content.loot do
		if not item.trophy then
			w(`| **{item.rank}** | {item.name} | {item.line} | {string.lower(Content.element[item.element].name)} | {G.Price[item.rank]} waves of ink |`)
		end
	end
	w("")
	w(`- Level 1 leaves mostly rank F, and every level is a little better. Strong enemies leave more: a small knight about {D.pieces.light}, a heavy one {D.pieces.heavy}, a boss {D.pieces.mid}, a captain or a wild beast {D.pieces.captain}. Any piece can jump a rank, and again.`)
	w("- Every captain leaves a **trophy**. That captain's own grimoire is forged from those.")
	w(`- **Enemies that are no match for you leave less.** Up to {D.easy} times the power a round asks for they leave everything, at {D.easy * 2} times half of it, and never less than {math.floor(D.least * 100 + 0.5)}%. So the speed run brings more loot than a fair fight, but not a hundred bags an hour. What a piece can be stays the same.`)
	w(`- **Loot belongs to the level it dropped on.** Emblems from level 1 only forge at level 1, emblems from level 2 at level 2. You can always go back to an earlier level for more. Beasts fight on every level, and every emblem can be sold.`)
	w(`- From level {G.Beast.devilFrom} on, the last boss of a level leaves a **Devil Emblem** in {D.devil}% of fights, if it is a match for you: with more than {D.easy} times the power it asks for you get none. No luck and no item changes that. After one, no boss leaves you another for {D.devilRest // 60} minutes. It is the only emblem that fits every level.`)
	w(`- **The bag holds {G.Bag.base} pieces.** Ink buys {G.Bag.step} more places as often as you like. When it is full, a better piece takes the place of the worst one.`)
	w("- **Go home and the bag is safe in your chest. Fall and everything in it is lost.** The chest itself has no limit and is never touched.")
	w("- The merchant in the lobby buys loot for ink. The price follows the level the loot is from. You can let the lower ranks sell by themselves.")
	w("")
	w("## The forge")
	w("### Beasts")
	local F = G.Forge
	local H = G.Heat
	w(`The forge has a ring of {F.sockets} sockets. Drag any loot you like into them: that is your emblems. An emblem takes {B.pieces / F.sockets} pieces, a captain's trophy goes in alone.`)
	w("")
	w("**The same emblems with the same luck always make the same beast.** Only the tiny chance of a devil is left to luck. The order in the ring does not matter, and two players with the same luck get the same. The page beside the ring shows who comes before you commit. Three dials move with every emblem, and each one decides one thing:")
	w("")
	w("| Dial | Comes from | Decides |")
	w("|---|---|---|")
	w(`| **Luck, in percent** | how good the emblems are, times your own luck, and {if B.lucky == 2 then "twice" else B.lucky .. " times"} as much with a Lucky Ink | the **rank** of the beast, F to SS |`)
	w(`| **Lean** | the elements of the emblems; a trophy calls {if F.trophy == 2 then "twice" else F.trophy .. " times"} as loud | which **beast** of that rank comes, where there is more than one: the one whose element is called the loudest. Never the rank itself |`)
	w(`| **Forge factor** | {F.link * 100}% for every two neighbours in the ring with the same element, and up to {F.work * 100}% for heating and striking well with your own hands | how **strong** the beast is, for good. Never how rare it is |`)
	w("")
	w(`At the forge you pick the level, and only emblems of that level go in. Every level makes the beast {F.level * 100}% stronger than the level before. When you forge the same beast on a later level, it moves up to that level.`)
	w("")
	local soon = {}
	for i, seconds in H.first do
		table.insert(soon, `{seconds // 60} minutes for the {if i == 1 then "first" else "next"} {H.row}`)
	end
	local new = if #soon > 0 then ` A new player waits less: {table.concat(soon, ", ")}.` else ""
	w(`**{H.row} beasts in a row, then the forge rests.** All {H.row} come back {H.rest // 60} minutes after the last one, also while you are away.{new} The very first beast does not count, and grimoires, skills and stars need no heat. The Hot Forge from the Robux shop takes the rest away {if H.skip.hours == math.huge then "forever" else `for {H.skip.hours} hours`}. While it runs, {H.skip.S} of 100 forges come out as S and {H.skip.SS} as SS where the emblems alone bring less. It never makes a beast worse, and the chance of a devil stays the same. It brings no free Ultra Luck either: only {H.row} beasts between two rests fill that bar, as they do without it.`)
	w("")
	w(`**The very first beast is sure.** Right after the grimoire and the clan the chest holds {G.First.emblems} Paper Scraps, and the forge has only {G.First.emblems} sockets open, one scrap each. It takes four steps by hand: lay in, heat, strike, open. The beast belongs to your grimoire: {firsts()}. It always starts with rank {G.First.rank}, so nobody has a better start than anybody else.`)
	w("")
	local start = { forges = 1, beasts = {}, cleared = B.devilFrom - 1 }
	local ranks = { "F", "E", "D", "C", "B", "A", "S", "SS" }
	w("| Rank | " .. table.concat(ranks, " | ") .. " |")
	w("|---|" .. string.rep("---|", #ranks))
	local asks = {}
	for _, rank in ranks do
		table.insert(asks, `{commas(whole(B.asks[rank] * 100))}%`)
	end
	w("| Level 1 luck | " .. table.concat(asks, " | ") .. " |")
	local advanced = {}
	for _, rank in ranks do
		table.insert(advanced, `{commas(whole(B.advanced[rank] * 100))}%`)
	end
	local last = need("Rules/Levels").cap(0)
	w(`| Levels {B.advancedFrom}–{last} | ` .. table.concat(advanced, " | ") .. " |")
	local later = {}
	for _, rank in ranks do
		table.insert(later, `{commas(whole(B.later[rank] * 100))}%`)
	end
	w(`| Level {last + 1} onward | ` .. table.concat(later, " | ") .. " |")
	w("")
	w("Five matching level 1 emblems give the ranks below as your luck rises.")
	w("")
	local lucks = { 1, 1.5, 2, 3, 5, 10, 20 }
	local head = {}
	for _, luck in lucks do
		table.insert(head, `{commas(whole(luck * 100))}%`)
	end
	w("| Five emblems, and your own luck is | " .. table.concat(head, " | ") .. " |")
	w("|---|" .. string.rep("---|", #lucks))
	local function row(name, mix, charm)
		local t = {}
		for _, luck in lucks do
			table.insert(t, Mix.sure(start, mix, charm, luck).rank)
		end
		w(`| {name} | ` .. table.concat(t, " | ") .. " |")
	end
	for _, item in Content.loot do
		if not item.trophy then
			row(item.name, Mix.same(item.rank))
		end
	end
	row("Paper Scraps with a **Lucky Ink**", Mix.same("F"), "lucky")
	row("Paper Scraps with an **Ultra Luck**", Mix.same("F"), "ultra")
	row("Dawn Gems with an **Ultra Luck**", Mix.same("SS"), "ultra")
	w("")
	w("| Beast | Rank | Called by |")
	w("|---|---|---|")
	local seen = {}
	for _, rank in ranks do
		for id in B.born[rank] or {} do
			local beast = Content.beast[id]
			if not seen[id] and beast then
				seen[id] = true
				local calls = {}
				for _, item in Content.loot do
					if item.element == beast.element then
						table.insert(calls, item.name)
					end
				end
				w(`| **{beast.name}** | {rank} | {if #calls > 0 then table.concat(calls, ", ") else "nothing"} |`)
			end
		end
	end
	w("")
	w(`- **Ultra Luck** gives S for sure, and SS when the luck on the dial is {commas(whole(B.ultra.from * 100))}% or more.`)
	local reborn = G.Luck.rebirth
	w(`- You earn Ultra Luck by playing: every beast you forge fills a bar that gives one when it is full. Your first rebirth fills {reborn.first}% of it, every later one {reborn.later}%.`)
	w(`- **Lucky Ink** doubles your luck for one forge. Wild beasts leave one each time you beat them.`)
	local lucky, ultra = Content.recipe["charm.lucky"], Content.recipe["charm.ultra"]
	w(`- Ink buys both as well: a Lucky Ink for {lucky.waves} waves of ink on your best level, an Ultra Luck for {ultra.waves}. Each one costs a little more than the last.`)
	w("- A beast you have already rises to the better rank, or your bond with it grows, and it keeps the better forge factor. Loot of its rank raises the bond too.")
	w("")
	w("| Rank | F | E | D | C | B | A | S | SS | Devil |")
	w("|---|---|---|---|---|---|---|---|---|---|")
	local t = {}
	for _, rank in ranks do
		table.insert(t, `{B.power[rank] * 100}%`)
	end
	w("| Fights with this share of your power | " .. table.concat(t, " | ") .. ` | {B.power.devil * 100}% |`)
	w("")
	w("### Devils")
	local names = {}
	for _, beast in Content.beasts do
		if B.devils[beast.id] and B.born.devil[beast.id] then
			table.insert(names, if B.books[beast.id] then `{beast.name} with the grimoire {Content.book[B.books[beast.id]].name}` else beast.name)
		end
	end
	local plain, ink = Forge.devil(false) / Total, Forge.devil(true) / Total
	w("Devils are a rank of their own, above SS. Nobody messes with them.")
	w("")
	w(`**Devils are locked in level 1.** Emblems from level 1 never bring one. No luck, no Devil Ink, no Devil Emblem, no rebirth and no Robux changes that, not even for a strong player who comes back to level 1.`)
	w("")
	w("| | Chance of a devil on every forge |")
	w("|---|---|")
	w("| With emblems from level 1, whatever else is used | **0%** |")
	w(`| From level {B.devilFrom} on: everybody, always | **{Chance(plain)}** |`)
	w(`| With Devil Ink from the Robux shop, for {B.devilInk.forges} forges | **{Chance(ink)}** |`)
	w(`| With five Devil Emblems in the forge, {commas(B.rite.luck * 100)}% luck or more, and Devil Ink | **{Chance(B.rite.chance / 100)}** |`)
	w("")
	w(`- All three must come together: five Devil Emblems, {commas(B.rite.luck * 100)}% luck on the dial, and Devil Ink. Without Devil Ink the emblems change nothing. {B.devilInk.forges} such forges bring a devil in about {math.floor((1 - (1 - B.rite.chance / 100) ^ B.devilInk.forges) * 1000 + 0.5) / 10}% of cases.`)
	w("- Nothing you earn or get for free changes this chance by itself: no emblem, luck skill, Lucky Ink, Ultra Luck, hammer work, clan, ally, rebirth or gift. Nothing counts up to a devil and nothing promises one. The tests in tests/loot.luau prove it.")
	w(`- Devil Ink costs Robux and is never given away. All {B.devilInk.forges} forges together bring a devil in about {math.floor((1 - (1 - ink) ^ B.devilInk.forges) * 1000 + 0.5) / 10}% of cases. The shop says so before you pay, and the forge shows the chance that counts right now.`)
	w(`- Nobody pays for nothing: Devil Ink is not sold before a player has reached level {B.devilFrom}, and a forge with emblems from level 1 never uses one up. Five Devil Emblems belong to no level, so for them the highest level a player has reached counts.`)
	w("- In countries that forbid paid random items it is hidden, and everybody there keeps the normal chance.")
	w(`- A devil adds {B.power.devil} times your own power straight from the forge, a beast of rank SS once. It needs no upgrade: even at the last stage of its bond an SS beast adds {B.power.SS * need("Rules/Bond").strength(need("Config").Beast.maxStar)} times.`)
	w(`- So far: {table.concat(names, ", ")}. You never get one twice until you have them all.`)
	w("")
	w("### Beasts that follow you home")
	local often = need("Content/Tiers").chance
	w(`When a boss falls, a beast can follow you home. In the middle of a level that happens in {often.mid}% of fights, after the last boss in {often.captain}%. The first last boss you ever beat always brings one. After one has come, the next needs at least {need("Content/Tiers").rest // 60} minutes. Who it is:`)
	w("")
	w("| Tier | Chance | Beasts | Fights with this share of your power |")
	w("|---|---|---|---|")
	for _, tier in Content.tiers do
		local who = {}
		for _, one in need("Rules/Tiers").shares() do
			if one.tier == tier.id then
				table.insert(who, `**{Content.beast[one.id].name}** {percent(one.units)}`)
			end
		end
		w(`| {tier.name} | {tier.share}% | {if #who > 0 then table.concat(who, ", ") else "opens when every tier has a finished beast"} | {math.floor(tier.power * 100 + 0.5)}% |`)
	end
	w("")
	w("- Luck, inks, clans, passes and Robux change none of these chances, and none of these beasts is a devil. The server decides, and the beast is saved at once.")
	w("- A second one of the same kind makes yours stronger, as in the forge.")
	w("")
	w("### Grimoires")
	w("These always work, no luck needed.")
	w("")
	w("| Grimoire | Rarity | Needs |")
	w("|---|---|---|")
	for _, recipe in Content.recipes do
		if recipe.book then
			local book = Content.book[recipe.book]
			w(`| **{book.name}** | {string.upper(string.sub(book.rarity, 1, 1))}{string.sub(book.rarity, 2)} | {things(recipe.needs)} |`)
		end
	end
	w("")
	w("When you run out of the loot a grimoire or a star asks for, better pieces count too. Grimoires take loot of any level, a star takes loot of the level its beast is from.")
	w("")
	w("### Skills")
	w("You buy them with ink at the Skills stall in the lobby. They never end and a rebirth does not touch them. The price is in waves of ink on your best level.")
	w("")
	w("| Skill | Each level | First price |")
	w("|---|---|---|")
	for _, recipe in Content.recipes do
		if recipe.kind == "power" then
			local gain = if recipe.times then `{math.floor((recipe.times - 1) * 100 + 0.5)}% more, on top of all levels before` elseif recipe.unit == "%" then `{math.floor(recipe.adds * 100 + 0.5)}% more` else `{recipe.adds} more`
			w(`| **{recipe.name}** | {recipe.line}: {gain} | {if recipe.waves then `{recipe.waves} waves of ink` else `{recipe.price} ink`} |`)
		end
	end
	w("")
	w("### What the training stations find")
	w(`Somebody who trains by hand finds an emblem about every {G.Find.every} seconds, always one of the level the station stands on. Robux stations find better ones. The page of a station shows both lists before you pay, and players in countries that forbid paid random items always get the chances of the free ones.`)
	w("")
	local Loot = need("Rules/Loot")
	w("| Station on level 1 | " .. table.concat(ranks, " | ") .. " |")
	w("|---|" .. string.rep("---|", #ranks))
	for _, entry in { { "Free", "free" }, { "10 Robux", "robux10" }, { "20 Robux", "robux20" }, { "30 Robux", "robux30" }, { "59 Robux", "premium" } } do
		local chance, cells = {}, {}
		for _, odd in Loot.foundOdds(1, entry[2]) do
			chance[odd.rank] = (chance[odd.rank] or 0) + odd.units
		end
		for _, rank in ranks do
			table.insert(cells, percent(chance[rank] or 0))
		end
		w(`| {entry[1]} | {table.concat(cells, " | ")} |`)
	end
	w("")
	w("### Luck")
	w(`Your luck starts at 1. It grows with the Luck skill ({G.Luck.step * 100}% each), with every enemy you beat (100 enemies 1%, 10,000 enemies 10%), with your clan, allies and gifts. The forge lists where it comes from.`)
	w("")
	w("**For Robux:** Big Bag, Giant Bag, Loot Magnet, Double Loot, Lucky Ink, Ultra Luck, Devil Ink, Hot Forge, Keep Your Power and the training stations. Double Loot, the three inks and the Hot Forge touch chances, so Roblox counts them as paid random items: the exact numbers stand in the shop and at the forge, and players in countries that forbid them do not see them. Lucky Ink and Ultra Luck can also be earned by playing, Devil Ink can not. Loot itself is never sold.")
	w("")
end
