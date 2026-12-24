--!strict
-- What a phone may ask at the forge. Same words as in Net.
return {
	Forge = { args = { "ids:1:5", "int:1:10", "id?" }, rate = 3, burst = 5 }, -- recipe or five emblems, how many, "none" "lucky" or "ultra"
	ForgeWork = { args = { "int:1:4294967295", "int:0:100" }, rate = 1, burst = 3 }, -- Reveal.work.id, how well it was worked by hand
	Enhance = { args = { "id" }, rate = 4, burst = 8 }, -- beast: one more star
}
