--!strict
-- Everything sold for Robux. A pass is bought once and kept forever, a product can be bought again and again.
-- random = true: it touches chances (rolls, luck, or money that buys them). Roblox treats that as a paid random item, so
-- the shop hides it where the law forbids it, its text must give the exact numbers, and the forge shows all chances first.
-- Never sell ink, torn pages or loot.
-- price = what we set in Creator Hub. The screens show the price Roblox reports and use this one until it has answered.
local Types = require(script.Parent.Parent.Types)
local Ids = require(script.Parent.ShopIds)

local list: { any } = {
	-- kept forever
	{
		id = "doubleInk", kind = "pass", group = "forever", price = 249, icon = "ink",
		name = "Double Ink", line = "Twice the ink, forever",
		detail = "All the ink you earn is doubled, in fights and while you are away. It does not change the chances at the altar.",
		times = { ink = 2 }, random = true,
	},
	{
		id = "doubleXp", kind = "pass", group = "forever", price = 349, icon = "power",
		name = "Double Growth", line = "Your power grows twice as fast, forever",
		detail = "All the power you earn is doubled, in fights, in training and while you are away.",
		times = { gain = 2 },
	},
	{
		id = "secondBeast", kind = "pass", group = "forever", price = 399, icon = "beast",
		name = "Second Beast", line = "Two beasts fight beside you",
		detail = "The best of your other beasts joins in at half strength. You still win your beasts yourself. Everybody gets this at rebirth 5, the pass gives it now.",
	},
	{
		id = "extraAlly", kind = "pass", group = "forever", price = 199, icon = "allies",
		name = "Extra Ally", line = "One more place in your squad",
		detail = "One more ally fights in your squad, on top of the places you already have.",
	},
	{
		id = "vip", kind = "pass", group = "forever", price = 149, icon = "crown",
		name = "VIP", line = "Gold aura, title and chat name",
		detail = "Gold light around you, VIP above your head and in front of your name in the chat. For looks only, it adds no power.",
	},
	{
		id = "bigBag", kind = "pass", group = "forever", price = 99, icon = "bag",
		name = "Big Bag", line = "50 more places in your bag",
		detail = "Your bag holds 50 more pieces of loot, forever. Places you buy with ink come on top.",
	},
	{
		id = "giantBag", kind = "pass", group = "forever", price = 249, icon = "bag",
		name = "Giant Bag", line = "150 more places in your bag",
		detail = "Your bag holds 150 more pieces of loot, forever. Adds up with the Big Bag and with places you buy with ink.",
	},
	{
		id = "magnet", kind = "pass", group = "forever", price = 149, icon = "bag",
		name = "Loot Magnet", line = "Loot flies to you by itself",
		detail = "Every piece of loot in your fight comes to you, however far away it lies. Auto-farm collects by itself without it, so this helps when you play by hand.",
	},
	{
		id = "doubleLoot", kind = "pass", group = "forever", price = 349, icon = "bag",
		name = "Double Loot", line = "Twice the loot, forever",
		detail = "Every enemy leaves twice as many pieces of loot. How good each piece is stays the same, and so do the chances of every beast at the forge.",
		random = true,
	},
	{
		id = "everything", kind = "pass", group = "forever", price = 799, icon = "gift",
		name = "Hero Pack", line = "Five passes in one",
		detail = "Double Ink, Double Growth, Second Beast, Extra Ally and VIP. The bags and the loot passes are not part of it.",
		gives = { "doubleInk", "doubleXp", "secondBeast", "extraAlly", "vip" }, random = true,
	},
	-- right away
	{
		id = "starter", kind = "product", group = "boost", price = 99, icon = "gift",
		name = "Starter Pack", line = "Power right away and 30 minutes of double power",
		detail = "As much power as 20 minutes of fighting brings you now, and twice the damage and health for 30 minutes. The clock only runs while you are in a fight area. One for each player.",
		minutes = 20, seconds = 1800, limit = 1,
	},
	{
		id = "power30", kind = "product", group = "boost", price = 79, icon = "hourglass",
		name = "Double Power", line = "Double power for 30 minutes",
		detail = "Twice the damage and twice the health. The clock only runs while you are in a fight area.",
		seconds = 1800, times = { power = 2 },
	},
	{
		id = "levels10", kind = "product", group = "levels", price = 49, icon = "power",
		name = "Power Page", line = "20 minutes of power right away",
		detail = "Gives you as much power as 20 minutes of fighting brings you now. The stronger you are, the more it gives. A rebirth resets it like all power.",
		minutes = 20,
	},
	{
		id = "levels30", kind = "product", group = "levels", price = 129, icon = "power",
		name = "Power Tome", line = "One hour of power right away",
		detail = "Gives you as much power as 60 minutes of fighting brings you now. The stronger you are, the more it gives. A rebirth resets it like all power.",
		minutes = 60,
	},
	{
		id = "catchUp", kind = "product", group = "levels", price = 149, icon = "page",
		name = "Catch Up", line = "Strong enough for your best level again",
		detail = "Lifts your power to what your best open level asks for. Good right after a rebirth.",
	},
	{
		id = "luckyInk", kind = "product", group = "luck", price = 99, icon = "luck", random = true,
		name = "10 Lucky Ink", line = "Twice the luck for 10 beast forges",
		detail = "One Lucky Ink doubles your luck for one beast. The forge shows the exact chance of every beast, with and without it, before you use it. You also win Lucky Ink from wild beasts.",
	},
	{
		id = "ultraLuck", kind = "product", group = "luck", price = 149, icon = "luck", random = true,
		name = "Ultra Luck", line = "One beast of rank S or SS, for sure",
		detail = "Your next beast is rank S or SS for sure. 5% to 10% is the chance of a devil beast, which brings its own grimoire, and 20% to 32% of another SS: the more luck you have, the higher. The rest is S. The forge shows your exact chances first. If 14 Ultra Lucks bring no devil, the 15th does. You also earn Ultra Luck by forging.",
	},
	{
		id = "ultraLuck5", kind = "product", group = "luck", price = 599, icon = "luck", random = true,
		name = "5 Ultra Luck", line = "Five beasts of rank S or SS, for sure",
		detail = "Five times Ultra Luck. Each one gives a beast of rank S or SS for sure, 5% to 10% of them a devil beast with its own grimoire. The forge shows your exact chances first. If 14 Ultra Lucks bring no devil, the 15th does.",
	},
	{
		id = "party", kind = "product", group = "server", price = 129, icon = "allies",
		name = "Power Party", line = "Everybody here grows twice as fast",
		detail = "The power of everybody in your server grows twice as fast for 20 minutes, yours too. If you leave, the rest of the time waits for you.",
		seconds = 1200, times = { gain = 2 },
	},
}

for i, item in list do
	item.order = i
	item.productId = Ids[item.id] or 0
end

return list :: { Types.ShopItem }
