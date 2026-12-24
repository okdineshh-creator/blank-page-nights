--!strict
-- What a phone may ask of the training yard. Same words as in Net: see Shared/Net.
return {
	Train = { args = { "id", "id" }, rate = 2, burst = 4 }, -- target and beast. Beast "" = the grimoire, both "" = stop
	Mark = { args = { "int:1:1000000" }, rate = 2, burst = 4 }, -- the number of the golden mark that was tapped
}
