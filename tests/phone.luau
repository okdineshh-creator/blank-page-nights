--!nocheck
-- One player with the whole phone side running: first choices, the tutorial, a level to its captain, home, a fall, the lobby.
-- Fails on any error or warning from a script. Usage: tools/bin/lune run tests/phone [minutes]
local Harness = require("./harness")
local process = require("@lune/process")

local minutes = tonumber(process.args[1]) or 8
local check, done = Harness.checks("phone")
local sim = Harness.server()
local player = sim:join("Tester", 101)
sim:run(0.5)
local get = Harness.client(sim, player)
local State, Actions, Run = get("State"), get("Actions"), get("RunView")
local UI = sim:need("StarterPlayer/StarterPlayerScripts/Client/UI")
local Library = sim:need("StarterPlayer/StarterPlayerScripts/Client/Library")
local V3, CF = sim.env.Vector3, sim.env.CFrame

local steps, phases, events = {}, {}, {}
local guide = UI.guide
UI.guide = function(id, info)
	if id and steps[#steps] ~= id then
		table.insert(steps, id)
	end
	return guide(id, info)
end
for _, event in { "enter", "gate", "round", "clear", "captain", "over", "leave" } do
	Run.on(event, function(e)
		events[event] = (events[event] or 0) + 1
		events["last " .. event] = e
	end)
end

local function at()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	return root, if root then V3.new(root.CFrame.Position.X, 0, root.CFrame.Position.Z) else V3.zero
end

-- A few steps toward a place, as fast as a player runs.
local function walk(to, dt)
	local root, here = at()
	local way = V3.new(to.X - here.X, 0, to.Z - here.Z)
	if root and way.Magnitude > 1 then
		local pos = here + way.Unit * math.min(way.Magnitude, 20 * dt)
		root.CFrame = CF.lookAt(V3.new(pos.X, 3, pos.Z), V3.new(pos.X, 3, pos.Z) + way.Unit)
	end
end

local function play(seconds, until_)
	local left = seconds
	while left > 0 and not (until_ and until_()) do
		sim:run(0.1)
		left -= 0.1
		phases[Run.phase] = true
		local _, here = at()
		if Run.phase == "hub" then
			walk(V3.new(0, 0, 24), 0.1)
		elseif Run.phase == "gate" and Run.front() then
			local front = Run.front()
			walk(Run.way(here, front), 0.1)
			if (front - here).Magnitude < 5 then
				Actions.breakWall()
			end
		elseif Run.phase == "fight" and (Run.centre - here).Magnitude > 26 then
			walk(Run.way(here, Run.centre), 0.1)
		end
	end
	return left > 0
end

Actions.chooseElement("fire")
sim:run(1)
Actions.chooseClan("lanternMoths")
sim:run(1)
check("first choices", State.view.book ~= "" and State.view.clan ~= "")
Library.stop()
check("no quest text", State.view.goal.text == "")
check("walking to the wall starts a run", play(20, function()
	return Run.area ~= nil
end))
check("the first wave comes", play(20, function()
	return Run.phase == "fight"
end))
Actions.cheat("power", "9000") -- so standing around is enough
check("the captain falls", play(minutes * 60, function()
	return events.captain ~= nil or Run.phase == "hub"
end) and events.captain ~= nil, `round {Run.index}, phase {Run.phase}`)
sim:run(1)
check("the next level is open", State.view.level == 2, State.view.level)
Actions.leave()
sim:run(2)
check("home with the loot", Run.phase == "hub" and events["last over"].how == "home", Run.phase)
Actions.cheat("power", "200")
sim:run(1)
Actions.cheat("go", "3")
play(12, function()
	return Run.phase == "fight"
end)
play(60, function()
	return Run.phase == "down"
end)
check("too strong an enemy ends the run", Run.phase == "down" and events["last over"].how == "fell", Run.phase)
sim:run(5)
check("back in the lobby", Run.phase == "hub" and Run.area == nil, Run.phase)
-- every page of the book opens and closes, for a new player and for one who has everything
local Menu = sim:need("StarterPlayer/StarterPlayerScripts/Client/UI/Screens/Menu")
local function pages(who)
	local names = {}
	for name in Menu.pages do
		table.insert(names, name)
	end
	table.sort(names)
	for _, name in names do
		local before = #sim.errors
		UI.visit(name)
		sim:run(0.6)
		check(`{who}: page {name}`, #sim.errors == before)
		UI.close()
		sim:run(0.2)
	end
end
pages("new player")
Actions.cheat("level", "20")
Actions.cheat("power", "50000000")
Actions.cheat("ink", "900000")
Actions.cheat("skills", "4")
for _, beast in { "puddle", "overlord", "emberhound" } do
	Actions.cheat("beast", beast)
end
sim:run(1)
pages("rich player")
-- what the VIP pass shows
Actions.cheat("own", "vip")
sim:run(1.5)
check("the server says who is VIP", player:GetAttribute("Vip") == true)
local said = Harness.chatTag({ TextSource = { UserId = 101 }, PrefixText = "Tester:" })
check("VIP in front of the name in the chat", said ~= nil and string.find(said.PrefixText, "VIP") ~= nil)
-- the shortcuts of the TEST tab in Studio
for _, step in { { "loot" }, { "visit", "6" }, { "ready" }, { "win" }, { "stronger", "10" }, { "level", "6" } } do
	Actions.cheat(step[1], step[2])
	sim:run(1.5)
end
check("a jump to level 6", Run.phase ~= "hub", Run.phase)
print("steps: " .. table.concat(steps, " "))
for _, name in { "forge", "barrier", "wave", "choice" } do
	check(`tutorial step {name}`, table.find(steps, name) ~= nil)
end
table.clear(steps)
Actions.cheat("fresh")
sim:run(2)
check("starting over asks for a grimoire", State.view.book == "" and State.view.cleared == 0 and Run.phase == "hub", State.view.book)
Actions.chooseElement("water")
sim:run(1)
Actions.chooseClan("lanternMoths")
sim:run(1)
Library.stop()
check("starting over brings the first wave", play(40, function()
	return Run.phase == "fight"
end))
sim:run(1)
check("the tutorial starts over too", table.find(steps, "forge") ~= nil and table.find(steps, "wave") ~= nil, table.concat(steps, " "))
for i, text in sim.errors do
	if i <= 6 then
		print("  " .. tostring(text))
	end
end
check("no errors", #sim.errors == 0, #sim.errors)
done()
