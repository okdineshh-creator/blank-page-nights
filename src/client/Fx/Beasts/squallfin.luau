--!strict
-- Colour, gait and contact sounds for squallfin.
-- Breakers synchronizes the marks and impacts with the attack clock.
local build = require(script.Parent.Breakers)
return build({
	id = "squallfin",
	element = "storm",
	main = "49B9B7",
	rim = "FFF4B2",
	deep = "176680",
	start = "any.wind",
	strike = "storm.zap",
	prowl = { beat = 0.73, near = 6, far = 16, bank = 37, high = 2.3 },
})
