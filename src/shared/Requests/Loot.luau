--!strict
-- What a phone may ask about loot. Same words as in Net.
return {
	SellLoot = { args = { "id", "int:1:1000000000" }, rate = 8, burst = 24 }, -- loot id, how many
	SellAll = { args = {}, rate = 1, burst = 2 }, -- the whole chest, only trophies stay
	AutoSell = { args = { "id" }, rate = 3, burst = 6 }, -- "off", or a rank: it and everything below is sold at home
}
