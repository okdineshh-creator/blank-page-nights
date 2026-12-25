--!nocheck
-- Pacing: one pretend player plays the whole game loop and the times are held against the goals in Config.Milestones.
-- Usage: tools/bin/lune run tests/play [minutes] [hand|new|auto] [seed] [doubleXp,doubleInk,...] [Pay.power=0.05;Level.later=1.6]
-- hand gets out of 7 attacks of 10, new = a beginner out of 3. The goals are made for hand.
-- The last word names shop items the player owns from the start, to see how much faster paying is. It can also hold
-- "devil" (one at your side from the first minute) and "bare" (never forges, buys, learns or trains anything).
local Bot = require("./bot")
local Harness = require("./harness")
local process = require("@lune/process")

local minutes, kind, seed = tonumber(process.args[1]) or 50, process.args[2] or "hand", tonumber(process.args[3]) or 5
local sim = Harness.server()
Harness.change(sim, process.args[5] or "")
local bot = Bot.new(sim, "Tester", 101, { kind = if kind == "new" then "hand" else kind, dodge = if kind == "new" then 0.3 else 0.7, seed = seed })
if (process.args[4] or "") ~= "" then
	sim:run(1)
	local People, Shop = sim:need("ServerScriptService/Server/Systems/People"), sim:need("ReplicatedStorage/Shared/Rules/Shop")
	local person = People.get(bot.player)
	local Content = sim:need("ReplicatedStorage/Shared/Content")
	for id in string.gmatch(process.args[4], "%a+%d*") do
		if id == "devil" then
			person.profile.beast = next(Content.grind.Beast.devils)
			person.profile.beasts[person.profile.beast] = { star = 0, aspect = "bright", rank = "SS" }
		elseif id == "bare" then
			function bot:loaded()
				return self.looter.Loot.count(self.view.bag) >= self.view.bagRoom
			end
			function bot:shop()
				if self.view.canRebirth then
					self:ask("Rebirth")
					self:mark("rebirth " .. self.view.rebirths + 1)
					return true
				end
				return false
			end
		else
			Shop.give(person.profile, Content.shopItem[id])
		end
	end
	People.changed(person, true)
end
Bot.play(sim, { bot }, minutes * 60)

local view = bot.view
print(`{kind} player, {minutes} minutes: level {view.level} open, power {view.power}, rebirths {view.rebirths}, fell {bot.falls} times, went home {bot.homes} times, {bot.hill // 60} minutes on the hill, errors {#sim.errors}`)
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
