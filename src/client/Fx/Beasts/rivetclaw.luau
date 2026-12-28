--!strict
-- Colour, gait and contact sounds for rivetclaw.
-- Breakers synchronizes the marks and impacts with the attack clock.
local build = require(script.Parent.Breakers)
return build({
	id = "rivetclaw",
	element = "earth",
	main = "DF7F39",
	rim = "B5FFF1",
	deep = "603521",
	start = "any.scuttle",
	strike = "any.clang",
	prowl = { beat = 0.47, near = 5, far = 12, bank = 14 },
})
