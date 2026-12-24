--!nocheck
-- The live game next to Studio: everything that is only for testing has to be gone outside Studio.
-- Each check runs in Studio first, so a shortcut that got another name cannot slip through unseen.
-- Usage: tools/bin/lune run tests/live
local Harness = require("./harness")
local Sim = require("../tools/lune/sim")
local roblox = require("@lune/roblox")
local Key = roblox.Enum.KeyCode
local check, done = Harness.checks("live")

local function game(studio)
	local sim = Harness.server({ quiet = true, strict = false, flags = { IsStudio = studio } })
	local player = sim:join("Tester", 101)
	sim:run(0.5)
	local get = Harness.client(sim, player)
	local person = sim:need("ServerScriptService/Server/Systems/People").get(player)
	local Actions = get("Actions")
	Actions.chooseElement("fire")
	sim:run(1.2)
	Actions.chooseClan("pennyHares")
	sim:run(3)
	return { sim = sim, player = player, person = person, Actions = Actions, World = get("World"), Library = sim:need("StarterPlayer/StarterPlayerScripts/Client/Library"),
		Content = sim:need("ReplicatedStorage/Shared/Content") }
end
local function press(g, key)
	Sim.signalOf(g.sim.game:GetService("UserInputService"), "InputBegan"):Fire({ KeyCode = key, UserInputType = roblox.Enum.UserInputType.Keyboard }, false)
	g.sim:run(0.3)
end
local function net(g)
	return g.sim.game:GetService("ReplicatedStorage"):FindFirstChild("Net")
end
-- does the big summon scene start when this key is pressed?
local function plays(g, key)
	local before = g.played or 0
	if not g.watched then
		g.watched = true
		local play = g.Library.play
		g.Library.play = function(...)
			g.played = (g.played or 0) + 1
			return play(...)
		end
	end
	g.Library.stop() -- the welcome scene may still run
	g.sim:run(1)
	press(g, key)
	local started = (g.played or 0) > before
	g.Library.stop()
	return started
end

local studio, live = game(true), nil
check("Studio has the test remote", net(studio):FindFirstChild("Cheat") ~= nil)
check("Studio has the TEST tab", studio.player.PlayerGui:FindFirstChild("Tester") ~= nil)
check("K plays a sample summon in Studio", plays(studio, Key.K))
check("J plays the long summon in Studio", plays(studio, Key.J))
local ink = studio.person.profile.ink
studio.Actions.cheat("ink", "1e6")
studio.sim:run(0.5)
check("a shortcut works in Studio", studio.person.profile.ink > ink)
check("Studio shows items without a number", studio.person.player ~= nil and next(studio.sim:need("ServerScriptService/Server/Systems/Shop").sale(studio.person) or {}) ~= nil)

live = game(false)
check("the live game has no test remote", net(live):FindFirstChild("Cheat") == nil)
check("the live game has no TEST tab", live.player.PlayerGui:FindFirstChild("Tester") == nil)
for _, key in { Key.K, Key.J } do
	check(`{key.Name} does nothing in the live game`, not plays(live, key))
end
local before = {}
for _, field in { "ink", "power", "rebirths", "cleared" } do
	before[field] = live.person.profile[field]
end
local beasts = 0
for _ in live.person.profile.beasts do
	beasts += 1
end
for _, name in { "ink", "power", "level", "beast", "rebirth", "own", "visit", "loot" } do
	pcall(live.Actions.cheat, name, "1e9")
end
live.sim:run(1)
for field, value in before do
	check(`shortcuts leave {field} alone in the live game`, live.person.profile[field] == value, `{value} became {live.person.profile[field]}`)
end
local now = 0
for _ in live.person.profile.beasts do
	now += 1
end
check("no beast comes from a shortcut", now == beasts)
local hidden = true
for _, item in live.Content.shop do
	if item.productId == 0 and (live.sim:need("ServerScriptService/Server/Systems/Shop").sale(live.person) or {})[item.id] then
		hidden = false
	end
end
check("the live game hides items without a number", hidden)
done()
