--!strict
-- The four clans. Perks work from the first minute and are all worth about the same.
local Theme = require(script.Parent.Parent.Theme)
local hex = Theme.hex

return {
	lanternMoths = {
		id = "lanternMoths", order = 1, name = "Lantern Moths", line = "Hits harder",
		perks = { { stat = "damage", amount = 0.10, text = "+10% spell damage" } },
		cloak = hex("3B2A5E"), trim = hex("FFC45C"), emblem = "moth",
	},
	saltHerons = {
		id = "saltHerons", order = 2, name = "Salt Herons", line = "Casts faster",
		perks = { { stat = "speed", amount = 0.10, text = "10% shorter waits" } },
		cloak = hex("1E5C78"), trim = hex("E9F4F2"), emblem = "heron",
	},
	pennyHares = {
		id = "pennyHares", order = 3, name = "Penny Hares", line = "Earns more ink",
		perks = { { stat = "ink", amount = 0.15, text = "+15% ink" } },
		cloak = hex("B4552D"), trim = hex("FFE3A0"), emblem = "hare",
	},
	thornOwls = {
		id = "thornOwls", order = 4, name = "Thorn Owls", line = "Luckier finds",
		perks = {
			{ stat = "luck", amount = 0.15, text = "+15% luck on books" },
			{ stat = "torn", amount = 0.15, text = "+15% torn pages" },
		},
		cloak = hex("2F5D3A"), trim = hex("D9F07A"), emblem = "owl",
	},
}
