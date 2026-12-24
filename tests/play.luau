--!nocheck
-- Pacing: one pretend player plays the whole game loop and the times are held against the goals in Config.Milestones.
-- Usage: tools/bin/lune run tests/play [minutes] [hand|auto] [seed] [doubleXp,doubleInk,...]
-- The last word names shop items the player owns from the start, to see how much faster paying is.
local Bot = require("./bot")
local Harness = require("./harness")
local process = require("@lune/process")

local minutes, kind, seed = tonumber(process.args[1]) or 50, process.args[2] or "hand", tonumber(process.args[3]) or 5
local sim = Harness.server()
local bot = Bot.new(sim, "Tester", 101, { kind = kind, dodge = 0.7, seed = seed })
if process.args[4] then
	sim:run(1)
	local People, Shop = sim:need("ServerScriptService/Server/Systems/People"), sim:need("ReplicatedStorage/Shared/Rules/Shop")
	local person = People.get(bot.player)
	for id in string.gmatch(process.args[4], "%a+%d*") do
		Shop.give(person.profile, sim:need("ReplicatedStorage/Shared/Content").shopItem[id])
	end
	People.changed(person, true)
end
Bot.play(sim, { bot }, minutes * 60)

local view = bot.view
print(`{kind} player, {minutes} minutes: level {view.level} open, power {view.power}, rebirths {view.rebirths}, fell {bot.falls} times, went home {bot.homes} times, errors {#sim.errors}`)
for i = 1, math.min(3, #sim.errors) do
	print("  " .. tostring(sim.errors[i]))
end
local list = {}
for what, at in bot.times do
	table.insert(list, { what, at })
end
table.sort(list, function(a, b)
	return a[2] < b[2]
end)
for _, one in list do
	print(string.format("  %5.1f min  %s", one[2], one[1]))
end

local Milestones = sim:need("ReplicatedStorage/Shared/Config").Milestones
local bad = #sim.errors
bot.times.firstRebirth = bot.times["rebirth 1"]
for name, goal in Milestones do
	local at = bot.times[name]
	if type(goal) == "number" and at then
		local off = math.abs(at - goal) / goal
		local ok = at <= goal * (1 + Milestones.margin)
		print(string.format("  %s %-13s %5.1f min, goal %4.1f (%s%d%%)", if ok then "OK  " else "LATE", name, at, goal, if at < goal then "-" else "+", off * 100))
		bad += if ok then 0 else 1
	end
end
process.exit(if bad == 0 then 0 else 1)
