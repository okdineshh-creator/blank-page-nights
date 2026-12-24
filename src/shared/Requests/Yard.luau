--!strict
-- What a phone may ask of Power Level Grinding. Same words as in Net: see Shared/Net.
return {
	Train = { args = { "id", "id" }, rate = 2, burst = 4 }, -- station and beast, see Rules/Yard. Beast "" = your own choice of before, both "" = stop
	Strike = { args = { "int:0:2147483647" }, rate = 3, burst = 5 }, -- milliseconds of the server's clock since the training began
	BuyStation = { args = { "id" }, rate = 1, burst = 2 }, -- opens Roblox's payment window for this station
	Travel = { args = { "id" }, rate = 0.5, burst = 2 }, -- "grind" or "square"
}
