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
		name = "Double XP", line = "Twice the XP, forever",
		detail = "All the XP you earn is doubled, in fights and while you are away.",
		times = { xp = 2 },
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
		id = "everything", kind = "pass", group = "forever", price = 799, icon = "gift",
		name = "Everything Pack", line = "All five passes in one",
		detail = "Double Ink, Double XP, Second Beast, Extra Ally and VIP.",
		gives = { "doubleInk", "doubleXp", "secondBeast", "extraAlly", "vip" }, random = true,
	},
	-- right away
	{
		id = "starter", kind = "product", group = "boost", price = 99, icon = "gift",
		name = "Starter Pack", line = "10 levels and 30 minutes of double power",
		detail = "10 levels right away, and twice the damage and health for 30 minutes. The clock only runs while you are in a fight area. One for each player.",
		levels = 10, seconds = 1800, limit = 1,
	},
	{
		id = "power30", kind = "product", group = "boost", price = 79, icon = "hourglass",
		name = "Double Power", line = "Double power for 30 minutes",
		detail = "Twice the damage and twice the health. The clock only runs while you are in a fight area.",
		seconds = 1800, times = { power = 2 },
	},
	{
		id = "levels10", kind = "product", group = "levels", price = 49, icon = "power",
		name = "10 Levels", line = "10 levels right away",
		detail = "Lifts you 10 levels at once. Rebirth opens at level 50.",
		levels = 10,
	},
	{
		id = "levels30", kind = "product", group = "levels", price = 129, icon = "power",
		name = "30 Levels", line = "30 levels right away",
		detail = "Lifts you 30 levels at once. Rebirth opens at level 50.",
		levels = 30,
	},
	{
		id = "catchUp", kind = "product", group = "levels", price = 149, icon = "page",
		name = "Catch Up", line = "Strong enough for your best area again",
		detail = "Lifts you to the level your best open area asks for, up to level 49. Good right after a rebirth.",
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
		name = "XP Party", line = "Double XP for everybody here",
		detail = "Everybody in your server gets double XP for 20 minutes, you too. If you leave, the rest of the time waits for you.",
		seconds = 1200, times = { xp = 2 },
	},
}

for i, item in list do
	item.order = i
	item.productId = Ids[item.id] or 0
end

return list :: { Types.ShopItem }
