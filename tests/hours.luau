--!nocheck
-- Left on for hours: auto-farm runs with the whole game, server and phone, and nobody touches anything. Then every page is
-- opened again and again. Nothing may pile up: no parts, no screens, no sounds, no timers, nobody still listening.
-- Usage: tools/bin/lune run tests/hours              farming for 5 minutes and every page 5 times, about a minute
--        tools/bin/lune run tests/hours farm 60      an hour of farming, with a line for everything that grew
--        tools/bin/lune run tests/hours pages 60     every page sixty times
local Harness = require("./harness")
local process = require("@lune/process")
local check, done = Harness.checks("hours")
local only, much = process.args[1], tonumber(process.args[2])

local sim = Harness.server({ quiet = true, strict = false, owner = 101, flags = { IsStudio = false } }) -- the owner, so that the shortcuts answer
local player = sim:join("Tester", 101)
sim:run(0.5)
local SHARED, SERVER = "ReplicatedStorage/Shared/", "ServerScriptService/Server/Systems/"

-- every event of the game's own that the phone makes, to see how many are listening to it
local Signal = sim:need(SHARED .. "Util/Signal")
local events, new = {}, Signal.new
Signal.new = function()
	local s = new()
	table.insert(events, { signal = s, where = string.match(debug.info(2, "s"), "([%w]+)[^%w]*$") .. ":" .. debug.info(2, "l") })
	return s
end

local Rounds, Config = sim:need(SHARED .. "Rules/Rounds"), sim:need(SHARED .. "Config")
local People, Cheats, Runs = sim:need(SERVER .. "People"), sim:need(SERVER .. "Cheats"), sim:need(SERVER .. "Runs")
local get = Harness.client(sim, player)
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
Cheats.run(person, "level", "3")
Cheats.run(person, "beast", "emberhound")
Cheats.run(person, "power", tostring(1.3 * Rounds.get(3, 1).recommended))
profile.settings.tutorial, profile.forges, profile.tour = "done", 3, nil
profile.stats.captains = math.max(profile.stats.captains or 0, 3)
People.changed(person, true)
sim:run(9) -- the scene of a rebirth has to be over

-- ───────────── counting ─────────────
local signalOf = getmetatable(sim).signalOf
local BEATS = { "Heartbeat", "RenderStepped", "PreRender", "Stepped", "PreSimulation", "PostSimulation", "PreAnimation" }
local HEARS = {
	UserInputService = { "InputBegan", "InputEnded", "InputChanged", "LastInputTypeChanged", "WindowFocused", "WindowFocusReleased", "JumpRequest" },
	Players = { "PlayerAdded", "PlayerRemoving" }, GuiService = { "MenuOpened", "MenuClosed" }, ProximityPromptService = { "PromptShown", "PromptHidden" },
}
local function listening(instance, names)
	local n = 0
	for _, name in names do
		n += #signalOf(instance, name).list
	end
	return n
end
-- how much there is of everything, by place
local function census()
	local out = {}
	local function add(name, n)
		out[name] = (out[name] or 0) + n
	end
	for _, name in { "Workspace", "Lighting", "SoundService", "ReplicatedStorage", "Players", "StarterGui", "ServerStorage" } do
		local service = sim.game:GetService(name)
		for _, child in service:GetChildren() do
			local many = if child:IsA("Player") then child:GetChildren() else { child }
			for _, one in many do
				local inner = if one.Name == "PlayerGui" then one:GetChildren() else { one }
				for _, it in inner do
					add(`{name}/{it.Name}`, 1 + #it:GetDescendants())
				end
			end
		end
	end
	add("every frame", listening(sim.game:GetService("RunService"), BEATS) + #sim.renderSteps)
	for name, list in HEARS do
		add("listening to " .. name, listening(sim.game:GetService(name), list))
	end
	for _, e in events do
		add("event " .. e.where, #e.signal.list)
	end
	add("timers", #sim.queue)
	return out
end
-- the middle of several looks at different moments: one look alone can fall into the middle of an ultimate
local function calm(step, seconds, times)
	local all = {}
	for _ = 1, times do
		step(seconds)
		for name, n in census() do
			all[name] = all[name] or {}
			table.insert(all[name], n)
		end
	end
	local out = {}
	for name, list in all do
		while #list < times do
			table.insert(list, 0)
		end
		table.sort(list)
		out[name] = list[math.ceil(#list / 2)]
	end
	return out
end
-- what is there more of than before. A few more of something small is chance, a tenth more of everything is not
local function grown(title, before, after, spare)
	local list, sum0, sum1 = {}, 0, 0
	for name, n in after do
		local b = before[name] or 0
		sum0, sum1 = sum0 + b, sum1 + n
		if n > b * 1.08 + spare then
			table.insert(list, { name = name, b = b, n = n })
		end
	end
	table.sort(list, function(a, b)
		return a.n - a.b > b.n - b.b
	end)
	for i = 1, math.min(#list, 14) do
		print(`    {list[i].name}: {list[i].b} before, {list[i].n} after`)
	end
	check(`{title}: nothing piles up`, #list == 0, `{#list} things grew, {sum0} pieces before, {sum1} after`)
	return sum0, sum1
end

-- ───────────── farming ─────────────
if only ~= "pages" then
	local minutes = much or 5
	local waves, runs, bosses = 0, 0, 0
	Run.on("clear", function()
		waves += 1
	end)
	Run.on("enter", function()
		runs += 1
	end)
	Run.on("captain", function()
		bosses += 1
	end)
	Runs.setAuto(person, true)
	check("farming is on", person.auto)
	local function farm(seconds)
		-- the same strength from the first minute to the last, so every look is at the same kind of fight
		profile.might = math.min(profile.might, 1.6 * Rounds.get(3, 8).recommended)
		sim:run(seconds, 0.1)
	end
	farm(90)
	-- the least memory seen in a stretch: in between, things wait to be thrown away
	local least = math.huge
	local function farmed(seconds)
		farm(seconds)
		least = math.min(least, gcinfo())
	end
	local w0, clock = waves, os.clock()
	local first, m0 = calm(farmed, 7, 9), least
	farm(math.max(0, minutes * 60 - 90 - 2 * 63))
	least = math.huge
	local last = calm(farmed, 7, 9)
	print(`  {minutes} minutes: {runs} runs, {waves} waves, {bosses} last bosses, {string.format("%.0f", os.clock() - clock)} s of work, memory {m0 // 1024} MB and at the end {least // 1024} MB`)
	check("it goes on by itself", waves - w0 >= minutes, waves - w0)
	local a, b = grown("farming", first, last, 40) -- a screen that is only made when it is needed may appear once
	print(`  {a} pieces after two minutes, {b} at the end`)
	Runs.setAuto(person, false)
	if person.run then
		sim:spawn(function()
			Runs.leave(person)
		end)
	end
	sim:run(6)
end

-- ───────────── pages ─────────────
if only ~= "farm" then
	local UI = sim:need("StarterPlayer/StarterPlayerScripts/Client/UI")
	local Menu = sim:need("StarterPlayer/StarterPlayerScripts/Client/UI/Screens/Menu")
	local names = {}
	for name in Menu.pages do
		table.insert(names, name)
	end
	table.sort(names)
	local clock = os.clock()
	local function round(times)
		for _ = 1, times do
			for _, name in names do
				UI.open(name)
				sim:run(0.5, 0.1)
			end
			for _ = 1, 3 do -- the forge waits below the book, so it takes a second time to close that too
				UI.close()
				sim:run(1.2, 0.1)
			end
		end
	end
	local function still(seconds)
		sim:run(seconds, 0.1)
	end
	round(2)
	still(8)
	local first = calm(still, 1, 5)
	local times = much or 5
	round(times)
	still(8)
	local last = calm(still, 1, 5)
	print(`  {#names} pages, each {times} times, {string.format("%.0f", os.clock() - clock)} s of work`)
	local a, b = grown("pages", first, last, 3)
	print(`  {a} pieces before, {b} after`)
	check("the book is closed", not UI.isOpen())
end
check("no errors", #sim.errors == 0, sim.errors[1])
done()
