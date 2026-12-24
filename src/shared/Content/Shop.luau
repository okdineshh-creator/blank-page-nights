--!strict
-- Everything sold for Robux. A pass is bought once and kept forever, a product can be bought again and again.
-- Never sell ink, torn pages, vessels, rolls or luck: Roblox treats those as paid random items.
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
