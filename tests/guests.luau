--!nocheck
-- A server that stays open for days: players come, play a little and leave in the middle of whatever they are doing, some
-- come back. When everybody is gone, the server has to be as light as it was after the first few: no parts, no timers, no
-- listeners and no memory may stay behind for somebody who has left.
-- Usage: tools/bin/lune run tests/guests [how many]
local Bot = require("./bot")
local Harness = require("./harness")
local Sim = require("../tools/lune/sim")
local process = require("@lune/process")
local check, done = Harness.checks("guests")
local MANY, FIRST, TOGETHER = tonumber(process.args[1]) or 90, 30, 6
local ELEMENTS, CLANS = { "fire", "water", "air", "earth" }, { "lanternMoths", "saltHerons", "pennyHares", "thornOwls" }

local sim = Harness.new({ quiet = true, strict = false, flags = { IsStudio = false } })
-- every event of the game's own, to see how many are still listening to it
local Signal = sim:need("ReplicatedStorage/Shared/Util/Signal")
local events, new = {}, Signal.new
Signal.new = function()
	local s = new()
	table.insert(events, { signal = s, where = `{string.match(debug.info(2, "s"), "([%w]+)[^%w]*$")}:{debug.info(2, "l")}` })
	return s
end
sim:start("ServerScriptService/Server")
sim:run(0.2)

local function census()
	local out = {}
	local function add(name, n)
		out[name] = (out[name] or 0) + n
	end
	for _, name in { "Workspace", "ReplicatedStorage", "ServerStorage", "Players", "Lighting", "SoundService", "Teams" } do
		for _, child in sim.game:GetService(name):GetChildren() do
			add(`{name}/{child.Name}`, 1 + #child:GetDescendants())
		end
	end
	for _, name in { "Heartbeat", "Stepped", "PreSimulation", "PostSimulation" } do
		add("every frame", #Sim.signalOf(sim.game:GetService("RunService"), name).list)
	end
	for _, name in { "PlayerAdded", "PlayerRemoving" } do
		add("listening to " .. name, #Sim.signalOf(sim.game:GetService("Players"), name).list)
	end
	for _, e in events do
		add("event " .. e.where, #e.signal.list)
	end
	add("timers", #sim.queue)
	return out
end

local came, gone, here = 0, 0, {}
math.randomseed(7)
local where = {}
local function come()
	came += 1
	local back = came % 4 == 0 and came > 8 -- somebody who has been here before
	local id = 1000 + if back then came - 7 else came
	for _, one in here do
		if one.bot.id == id then
			id = 5000 + came
		end
	end
	local before = #sim.taps
	local bot = Bot.new(sim, "Guest" .. id, id, { kind = if came % 3 == 0 then "auto" else "hand", element = ELEMENTS[came % 4 + 1], clan = CLANS[came % 4 + 1], seed = came * 7 })
	table.insert(here, { bot = bot, tap = sim.taps[before + 1], till = sim.now + 6 + 44 * math.random() })
end
local function go(i)
	local one = table.remove(here, i)
	local phase = one.bot.phase or "hub"
	where[phase] = (where[phase] or 0) + 1
	sim:leave(one.bot.player)
	table.remove(sim.taps, table.find(sim.taps, one.tap))
	gone += 1
end
local function visit(until_)
	while gone < until_ do
		if #here < TOGETHER and came < until_ then
			come()
		end
		Bot.play(sim, (function()
			local list = {}
			for _, one in here do
				table.insert(list, one.bot)
			end
			return list
		end)(), 0.5)
		for i = #here, 1, -1 do
			if sim.now > here[i].till then
				go(i)
			end
		end
	end
	sim:run(75) -- the last saves are written, and whatever was still running comes to its end
	-- the machine only throws things away while it is making new ones, so it gets some rubbish to work through
	local least = math.huge
	for _ = 1, 3000 do
		local _rubbish = table.create(8192, 0)
		least = math.min(least, gcinfo())
	end
	-- counted a few times: the server's own small jobs (dressing a statue, reading a board) come and go, what stays behind stays
	local fewest = census()
	for _ = 1, 4 do
		sim:run(3.3)
		for name, n in census() do
			fewest[name] = math.min(fewest[name] or 0, n)
		end
	end
	return fewest, least
end

visit(FIRST / 2) -- some things are only made when somebody needs them for the first time
local first, m0 = visit(FIRST)
local last, m1 = visit(MANY)
local ways = {}
for phase, n in where do
	table.insert(ways, `{n} in "{phase}"`)
end
print(`  {came} guests, {TOGETHER} at a time, {string.format("%.0f", sim.now / 60)} minutes. They left {table.concat(ways, ", ")}`)
print(`  memory with nobody there: {string.format("%.1f", m0 / 1024)} MB after {FIRST} guests, {string.format("%.1f", m1 / 1024)} MB after {MANY}`)
local grew, sum0, sum1 = 0, 0, 0
for name, n in last do
	local b = first[name] or 0
	sum0, sum1 = sum0 + b, sum1 + n
	if n > b then
		grew += 1
		print(`    {name}: {b} before, {n} after`)
	end
end
check("nothing stays behind for somebody who left", grew == 0, `{grew} things grew, {sum0} before, {sum1} after`)
check("the memory comes back", (m1 - m0) / (MANY - FIRST) < 60, `{string.format("%.0f", (m1 - m0) / (MANY - FIRST))} KB for every guest`)
check("they left in the middle of things", (where.fight or 0) > 0 and (where.gate or 0) + (where.hub or 0) > 0)
check("no errors", #sim.errors == 0, sim.errors[1])
done()
