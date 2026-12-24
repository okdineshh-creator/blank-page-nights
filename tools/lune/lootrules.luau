--!nocheck
-- The loot, forge and luck chapters of docs/RULES.md, written from the real game data. Used by rulespage.luau:
--   require("./lootrules")(w, need)      w(line) adds a line, need("Rules/Forge") loads a shared module
return function(w, need)
	local Content, Loot, Forge, Total = need("Content"), need("Rules/Loot"), need("Rules/Forge"), need("Rules/Odds").Total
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

	w("## Loot and the bag")
	w("Every enemy can leave loot on the ground. Walk over it and it flies into your bag; auto-farm collects by itself. Better loot has a taller light.")
	w("")
	w("| Rank | Loot | | Sells for |")
	w("|---|---|---|---|")
	for _, item in Content.loot do
		if not item.trophy then
			w(`| **{item.rank}** | {item.name} | {item.line} | {G.Price[item.rank]} waves of ink |`)
		end
	end
	w("")
	w(`- Level 1 leaves mostly rank F, and every level is a little better. Strong enemies leave more: a small knight about {D.pieces.light}, a heavy one {D.pieces.heavy}, a boss {D.pieces.mid}, a captain or a wild beast {D.pieces.captain}. Any piece can jump a rank, and again.`)
	w("- Every captain always leaves a **trophy**. That captain's own grimoire is forged from those.")
	w(`- **The bag holds {G.Bag.base} pieces.** Ink buys {G.Bag.step} more places as often as you like. When it is full, a better piece takes the place of the worst one.`)
	w("- **Go home and the bag is safe in your chest. Fall and everything in it is lost.** The chest itself has no limit and is never touched.")
	w("- The merchant in the lobby buys loot for ink. The price follows your best level, so old loot stays worth something. You can let the lower ranks sell by themselves.")
	w("")
	w("## The forge")
	w("### Devils")
	w(`{B.pieces} pieces of one rank make one devil, ranked F to SS. The very first one costs {B.firstPieces} and is at least a D. Better loot counts as more luck. These are the chances with luck 1, before any boost; the forge always shows your own, to the third decimal, before you pay.`)
	w("")
	local start = { forges = 1, ultraDry = 0 }
	local ranks = { "F", "E", "D", "C", "B", "A", "S", "SS" }
	w("| Loot | " .. table.concat(ranks, " | ") .. " | Devil |")
	w("|---|" .. string.rep("---|", #ranks + 1))
	local function row(name, recipe, charm, luck)
		local t = {}
		local list = {}
		for _, entry in Forge.byRank(Forge.odds(start, recipe, charm, luck)) do
			list[if entry.devil then "devil" else entry.rank] = entry.units
		end
		for _, rank in ranks do
			table.insert(t, if list[rank] then percent(list[rank]) else "0%")
		end
		table.insert(t, percent(list.devil or 0))
		w(`| {name} | ` .. table.concat(t, " | ") .. " |")
	end
	for _, rank in ranks do
		row(rank, "beast." .. rank, nil, 1)
	end
	row("**Ultra Luck**, luck 1", "beast.F", "ultra", 1)
	row("**Ultra Luck**, very high luck", "beast.SS", "ultra", 1000)
	w("")
	local great = {}
	for id, book in B.great do
		if Content.beast[id] then
			table.insert(great, `{Content.beast[id].name} with {Content.book[book].name}`)
		end
	end
	table.sort(great)
	w(`- **Ultra Luck** gives S or SS for sure, and a great devil {B.ultra.devil}% to {B.ultra.devilMost}% of the time. Each great devil brings a grimoire: {table.concat(great, ", ")}. You never get one twice until you have them all. If {B.ultraSure - 1} Ultra Lucks bring none, the {B.ultraSure}th does.`)
	w(`- You earn Ultra Luck by playing: every rebirth brings one, and every devil you forge fills a bar that gives one when it is full.`)
	w(`- **Lucky Ink** doubles your luck for one devil. Wild beasts leave one each time you beat them.`)
	local lucky, ultra = Content.recipe["charm.lucky"], Content.recipe["charm.ultra"]
	w(`- Ink buys both as well: a Lucky Ink for {lucky.waves} waves of ink on your best level, an Ultra Luck for {ultra.waves}. Each one costs a little more than the last.`)
	w("- A double lifts your devil to the better rank, or makes your bond stronger. Loot of its rank does that too, and so do rounds won together.")
	w("")
	w("| Rank | F | E | D | C | B | A | S | SS | Great |")
	w("|---|---|---|---|---|---|---|---|---|---|")
	local t = {}
	for _, rank in ranks do
		table.insert(t, `{B.power[rank] * 100}%`)
	end
	w("| Fights with this share of your power | " .. table.concat(t, " | ") .. ` | {B.power.devil * 100}% |`)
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
	w("### Power-ups")
	w("They never end and a rebirth does not touch them. When you run out of the loot they ask for, better pieces count too. That also goes for grimoires and stars.")
	w("")
	w("| Power-up | Each level | Paid with |")
	w("|---|---|---|")
	for _, recipe in Content.recipes do
		if recipe.kind == "power" then
			local gain = if recipe.times then `{math.floor((recipe.times - 1) * 100 + 0.5)}% more, on top of all levels before` elseif recipe.unit == "%" then `{math.floor(recipe.adds * 100 + 0.5)}% more` else `{recipe.adds} more`
			w(`| **{recipe.name}** | {recipe.line}: {gain} | {if recipe.price then "Ink" else "Loot, five levels for each rank"} |`)
		end
	end
	w("")
	w("### Luck")
	w(`Your luck starts at 1. It grows with luck levels bought with ink ({G.Luck.step * 100}% each), with every enemy you beat (100 enemies 1%, 10,000 enemies 10%), with your clan, allies and gifts. The forge lists where it comes from.`)
	w("")
	w("**For Robux:** Big Bag, Giant Bag, Lucky Ink and Ultra Luck. The two luck items change chances, so Roblox counts them as paid random items: the exact numbers stand in the shop and at the forge, and players in countries that forbid them do not see them. Everything they do can also be earned by playing. Loot itself is never sold.")
	w("")
end
