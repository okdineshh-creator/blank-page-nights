--!strict
-- What a phone may ask at the forge. Same words as in Net.
return {
	Forge = { args = { "id", "int:1:10", "id?" }, rate = 3, burst = 5 }, -- recipe, how many, "none" "lucky" or "ultra"
	Enhance = { args = { "id" }, rate = 4, burst = 8 }, -- beast: one more star
}
