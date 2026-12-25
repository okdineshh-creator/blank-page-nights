--!nocheck
-- A devil is unbeatable, like a trophy (the owner's rule, 25 December). Beginners who own nothing but an untrained devil go
-- through the levels alone, one beginner for each level, and only watch: no dodging, no pressing, no skills, no luck.
-- Every wave and both bosses have to fall, and nobody may go down once.
-- Usage: tools/bin/lune run tests/unbeatable [devil] [last level]      without words: every devil, levels 2 to 12
local Bot = require("./bot")
local Harness = require("./harness")
local process = require("@lune/process")
local check, done = Harness.checks("unbeatable")

local MOST = 420 -- seconds a level may take before the test gives up on it
local last = tonumber(process.args[2]) or 12
local sim = Harness.server()
local Content, Config = sim:need("ReplicatedStorage/Shared/Content"), sim:need("ReplicatedStorage/Shared/Config")
local People = sim:need("ServerScriptService/Server/Systems/People")

local function beginner(devil, level, id)
	local bot = Bot.new(sim, `Level{level}`, id, { dodge = 0, seed = level })
	bot.level, bot.won = level, 0
	function bot:press() end
	function bot:think()
		if not self.set or self.finished then
			return
		elseif self.phase == "hub" then
			self:ask("EnterLevel", level)
		elseif self.phase == "gate" then
			self:ask("BreakWall")
		end
	end
	local onClear, onCaptain = bot.on_clear, bot.on_captain
	function bot:on_clear(e)
		if e.level == level then
			self.won += 1
		end
		onClear(self, e)
	end
	function bot:on_captain(e)
		if e.level == level then
			self.finished = sim.now
		end
		onCaptain(self, e)
	end
	return bot
end

-- nothing but the devil: the power everybody starts with, the first book as it comes, no stars
local function bare(bot, devil)
	local person = People.get(bot.player)
	local p = person.profile
	p.beasts, p.beast = { [devil] = { star = 0, rank = "SS", factor = 1 } }, devil
	p.cleared, p.rebirths = bot.level - 1, math.ceil(bot.level / Config.Level.rebirth) - 1
	People.changed(person, true)
	bot.set, bot.since = true, sim.now
	return person
end

local id = 900
for devil in Content.grind.Beast.devils do
	if Content.beast[devil].open == false or (process.args[1] and process.args[1] ~= devil) then
		continue
	end
	local bots = {}
	for level = Content.grind.Beast.devilFrom, last do
		id += 1
		table.insert(bots, beginner(devil, level, id))
	end
	sim:run(2)
	local start = 0
	for _, bot in bots do
		bot:ask("ChooseElement", "fire")
	end
	sim:run(1.5)
	for _, bot in bots do
		bot:ask("ChooseClan", "lanternMoths")
	end
	sim:run(1.5)
	for _, bot in bots do
		bare(bot, devil)
		start = sim.now
	end
	local open = #bots
	while open > 0 and sim.now < start + MOST do
		sim:run(0.05)
		open = 0
		for _, bot in bots do
			if not bot.finished then
				open += 1
				bot:step(0.05)
			end
		end
	end
	local name = Content.beast[devil].name
	for _, bot in bots do
		local time = if bot.finished then string.format("%.0f s", bot.finished - bot.since) else "not done"
		local story = `{bot.won} rounds won, fell {bot.falls} times, {time}`
		print(`  {name}, level {bot.level}: {story}`)
		check(`{name} wins level {bot.level}`, bot.finished ~= nil and bot.falls == 0, story)
		bot:ask("Leave")
	end
	sim:run(1)
	for _, bot in bots do
		sim:leave(bot.player)
	end
	sim:run(1)
end
check("no errors", #sim.errors == 0, sim.errors[1])
done()
