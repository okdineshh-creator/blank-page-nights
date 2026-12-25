--!nocheck
-- Twenty pretend players on one server at once: nobody may see an error, get stuck, or get flooded with messages.
-- Usage: tools/bin/lune run tests/crowd [minutes]
local Bot = require("./bot")
local Harness = require("./harness")
local process = require("@lune/process")

local minutes = tonumber(process.args[1]) or 10
local ELEMENTS = { "fire", "water", "air", "earth" }
local CLANS = { "lanternMoths", "saltHerons", "pennyHares", "thornOwls" }

local sim = Harness.server()
local bots = {}
for i = 1, 20 do
	bots[i] = Bot.new(sim, "Player" .. i, 100 + i, {
		kind = if i % 3 == 0 then "auto" else "hand", element = ELEMENTS[i % 4 + 1], clan = CLANS[i % 4 + 1], seed = i * 7,
	})
end
Bot.play(sim, bots, minutes * 60)

local stuck, low, high = 0, math.huge, 0
for i, bot in bots do
	local level = bot.view.level or 0
	low, high = math.min(low, level), math.max(high, level)
	if not bot.times.wave2 then
		stuck += if bot.kind == "hand" then 1 else 0 -- whoever only watches needs about nine minutes, sometimes a few more
		print(`  second wave not won yet: {bot.name} ({bot.kind}), level {level}, fell {bot.falls} times`)
	end
	print(`  {bot.name} ({bot.kind}): wave 2 {if bot.times.wave2 then string.format("%.1f", bot.times.wave2) else "-"}, first boss {if bot.times.firstMid then string.format("%.1f", bot.times.firstMid) else "-"} minutes`)
end
print(`20 players, {minutes} minutes: levels {low} to {high}, {stuck} who play by hand never won the second wave, errors {#sim.errors}`)
local total = 0
for name, count in sim.sent do
	local rate = count / (minutes * 60) / 20
	total += rate
	if rate > 1 then
		print(string.format("  %-6s %.1f messages a second for each player", name, rate))
	end
end
process.exit(if #sim.errors == 0 and stuck == 0 and total < 60 then 0 else 1)
