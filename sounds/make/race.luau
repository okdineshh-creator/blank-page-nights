--!nocheck
-- run from the project folder after a build: lune run sounds/make/race
-- The speed run with the whole game, server and phone: a strong player walks up to the first wall of level 1 and touches
-- nothing any more. Measures the seconds from wave to wave and checks that nothing stands in the way: no wait at a wall, no
-- card, no page, no full bag. It has to end by itself where a round is a fight again.
-- Usage: tools/bin/lune run tests/race            a short one: through level 1 with the power of level 9, then with too little for the next round
--        tools/bin/lune run tests/race 14 [99]    as far as the power of level 14 goes (at most so many levels), with the seconds of every level
local Harness = require("../../tests/harness")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local check, done = Harness.checks("race")
local LONG = process.args[1] ~= nil
local LEVEL, MOST = tonumber(process.args[1]) or 9, tonumber(process.args[2]) or 99

local sim = Harness.server({ quiet = true, strict = false, flags = { IsStudio = false } })
local player = sim:join("Tester", 101)
sim:run(0.5)
local SHARED, SERVER = "ReplicatedStorage/Shared/", "ServerScriptService/Server/Systems/"
local Config, Rounds = sim:need(SHARED .. "Config"), sim:need(SHARED .. "Rules/Rounds")
local People, Cheats, Runs = sim:need(SERVER .. "People"), sim:need(SERVER .. "Cheats"), sim:need(SERVER .. "Runs")
local Sounds = sim:need(SHARED .. "Content/Sounds")
for file in Sounds.files do Sounds.files[file] = "file:" .. file end
local get = Harness.client(sim, player)
local Sound = get("Sound")
local realPlay, realMusic, realLevel, asked, left, topLoud, listen = Sound.play, Sound.music, Sound.level, {}, {}, 0, false
Sound.play = function(name, o)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root then sim.camera.CFrame = roblox.CFrame.new(root.CFrame.Position + roblox.Vector3.new(0, 9, 17)) end
	local ok = realPlay(name, o)
	if sim.now > 13 and sim.now < 22 then asked[name] = (asked[name] or 0) + 1 end
	if sim.now > 13 and sim.now < 22 and not ok then left[name] = (left[name] or 0) + 1 end
	if name:find("^race") or name:find("^win") or name:find("^run%.") or name == "ui.level" or name == "gate.rise" or name:find("voice") then
		print(string.format("  %7.2f  %-12s %-6s pitch %.2f", sim.now, name, ok and "plays" or "SILENT", o and o.pitch or 1))
	end
	return ok
end
Sound.music = function(name, mood) print(string.format("  %7.2f  music %s %s", sim.now, tostring(name), tostring(mood))) return realMusic(name, mood) end
Sound.level = function(name, v, p) if name == "race.wind" then topLoud = math.max(topLoud, v) if math.floor(sim.now * 10) % 10 == 0 then print(string.format("  %7.2f  wind %.2f", sim.now, v)) end end return realLevel(name, v, p) end
local Actions, Run = get("Actions"), get("RunView")
Actions.chooseElement("fire")
sim:run(1.2)
Actions.chooseClan("pennyHares")
sim:run(2)

local person = People.get(player)
local profile = person.profile
if person.run then
	sim:spawn(function()
		Runs.leave(person)
	end)
	sim:run(2)
end
-- somebody who has played for a long time: every level up to LEVEL is open, power and beast to match
Cheats.run(person, "level", tostring(LEVEL))
Cheats.run(person, "beast", "emberhound")
Cheats.run(person, "power", tostring(Rounds.get(LEVEL, 1).recommended))
profile.settings.tutorial, profile.forges, profile.place, profile.tour = "done", 3, 1, nil
profile.bag[sim:need(SHARED .. "Rules/Loot").piece(1, 1)] = 200 -- far more than fits: the bag is full from the first step
People.changed(person, true)
sim:run(9) -- the scene of a rebirth has to be over

local FIRST = sim:need("ReplicatedStorage/Shared/Content").openAreas[1]
local log, pages = {}, 0
local UI = sim:need("StarterPlayer/StarterPlayerScripts/Client/UI")
table.insert(sim.taps, function(who, message, list)
	if who == player and message == "Run" then
		for _, e in list do
			table.insert(log, { at = sim.now, name = e.name, e = e.fields, times = if person.run and person.run.info then person.stats.power / person.run.info.recommended else 0 })
		end
	end
end)
player.Character:FindFirstChild("HumanoidRootPart").CFrame = roblox.CFrame.new(FIRST.origin.x + FIRST.barrier.x, 3, FIRST.barrier.z + 9)
local start, tired = sim.now, false
while sim.now - start < 1800 do
	sim:run(0.1)
	pages += if UI.isOpen() then 1 else 0
	local run = person.run
	if run then
		if (not run.race and run.phase == "gate" and run.info) or run.level > MOST then
			break
		elseif not LONG and not tired and run.level == 2 and run.phase == "fight" then
			tired = true
			Cheats.run(person, "power", tostring(Rounds.get(2, 2).recommended)) -- as strong as the next round asks, no more
		end
	elseif sim.now - start > 5 then
		break
	end
end

-- cleared rounds, seconds from one to the next, seconds between the last enemy and the start of the next round
local waves, last, slowest, idle, clear, byLevel, levels = 0, start, 0, 0, nil, {}, {}
for _, item in log do
	if item.name == "round" and clear then
		idle = math.max(idle, item.at - clear)
	elseif item.name == "clear" then
		waves += 1
		local time = item.at - last
		last, clear = item.at, item.at
		slowest = math.max(slowest, time)
		local l = byLevel[item.e.level]
		if not l then
			l = { n = item.e.level, waves = 0, time = 0, most = 0, times = item.times }
			byLevel[item.e.level] = l
			table.insert(levels, l)
		end
		l.waves, l.time, l.most = l.waves + 1, l.time + time, math.max(l.most, time)
	end
end
for _, l in levels do
	print(`  level {l.n}, {string.format("%.0f", l.times)} times as strong as it asks for: {l.waves} waves in {string.format("%.1f", l.time)} s, {string.format("%.2f", l.time / l.waves)} s a wave, the longest {string.format("%.2f", l.most)} s`)
end
print(`  {waves} waves, {string.format("%.0f", last - start)} s, {string.format("%.2f", (last - start) / math.max(1, waves))} s a wave`)

local function count(name, test)
	local n = 0
	for _, item in log do
		if item.name == name and (not test or test(item.e)) then
			n += 1
		end
	end
	return n
end
check("the race goes through a whole level and on into the next", #levels >= 2, #levels)
check("two seconds a wave at most where the player is far ahead", levels[1] and levels[1].time / levels[1].waves <= 2, levels[1] and levels[1].time / levels[1].waves)
check("nobody waits at a wall, not even between two levels", idle > 0 and idle < 1.6, idle)
check("nobody falls", count("down") == 0 and count("over") == 0)
check("no page opened", pages == 0, pages)
check("the full bag did not stop it", count("bagHome") == 0)
local run = person.run
check("it ends by itself", run ~= nil and not run.race and run.phase == "gate", run and run.phase)
if run and run.ahead then
	check("where a round is a fight again", run.ahead.recommended * Config.Race.ahead > person.stats.power, run.ahead.recommended)
	check("the phone hears how it went", count("raced", function(e)
		return e.waves == waves
	end) == 1)
	sim:run(1)
	check("and shows the choice again", Run.gate ~= nil and Run.race == nil, tostring(Run.gate) .. " " .. tostring(Run.race))
	local human = player.Character:FindFirstChildOfClass("Humanoid")
	check("the player walks at the usual speed again", human.WalkSpeed < 25, human.WalkSpeed)
end

local function list(t) local l = {} for k, n in t do table.insert(l, k .. "×" .. n) end table.sort(l) return table.concat(l, ", ") end
print("ASKED", list(asked))
print("LEFT OUT", list(left))
print("loudest wind", topLoud, "errors", #sim.errors, sim.errors[1])
done()
