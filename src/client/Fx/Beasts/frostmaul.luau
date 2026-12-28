--!strict
-- Colour, gait and contact sounds for frostmaul.
-- Breakers synchronizes the marks and impacts with the attack clock.
local build = require(script.Parent.Breakers)
return build({
	id = "frostmaul",
	element = "frost",
	main = "50ADDD",
	rim = "CAFFFF",
	deep = "37427A",
	start = "any.swing",
	strike = "frost.crack",
	prowl = { beat = 0.87, near = 5, far = 10, bank = 9 },
})
