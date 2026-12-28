--!nocheck
-- Outside Studio only the owner may use the TEST tab.
-- Each check runs in Studio first, so a shortcut that got another name cannot slip through unseen.
-- Usage: tools/bin/lune run tests/live
local Harness = require("./harness")
local Sim = require("../tools/lune/sim")
local roblox = require("@lune/roblox")
local Key = roblox.Enum.KeyCode
local check, done = Harness.checks("live")

local function game(studio, owner, userId)
	local sim = Harness.server({ quiet = true, strict = false, owner = owner, flags = { IsStudio = studio } })
	local shelf, name = sim.game:GetService("MaterialService"), sim:need("ReplicatedStorage/Shared/Looks/Areas/Paint").BLOCKS.names.blocks
	local block = shelf:FindFirstChild(name) or roblox.Instance.new("MaterialVariant") -- tools/world/bake.luau puts it into the place file
	block.Name, block.Parent = name, shelf
	local player = sim:join("Tester", userId or 101)
	sim:run(0.5)
	local get = Harness.client(sim, player)
	local person = sim:need("ServerScriptService/Server/Systems/People").get(player)
	local Actions = get("Actions")
	Actions.chooseElement("fire")
	sim:run(1.2)
	Actions.chooseClan("pennyHares")
	sim:run(3)
	return { sim = sim, player = player, person = person, block = block, Actions = Actions, World = get("World"), Library = sim:need("StarterPlayer/StarterPlayerScripts/Client/Library"),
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

local studio, live = game(true, 101), nil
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
check("other players have no TEST tab", live.player.PlayerGui:FindFirstChild("Tester") == nil)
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
check("and nobody is marked as a tester", not live.person.profile.stats.tested)

-- The previous exception has no access to commands, zero-ID goods or the TEST tab.
do
	local g = game(false, 101, 9494327869)
	local shop = g.sim:need("ServerScriptService/Server/Systems/Shop")
	local prompts = #Harness.market.prompts
	check("former exception has no test UI", not g.player.PlayerGui:FindFirstChild("Tester"))
	check("unconfigured catalog hidden", next(shop.sale(g.person)) == nil)
	g.Actions.cheat("own", "vip")
	shop.buy(g.person, "vip")
	g.sim:run(0.5)
	check("no free grant or prompt for missing IDs", not g.person.profile.owned.vip and #Harness.market.prompts == prompts)
end

-- the owner of the game in the live game
do
	local mine = game(false, 101)
	local gui = mine.player.PlayerGui:FindFirstChild("Tester")
	check("the owner has the TEST tab", gui ~= nil)
	local texts = {}
	for _, item in if gui then gui:GetDescendants() else {} do
		if item.ClassName == "TextButton" then
			texts[item.Text] = item
		end
	end
	check("without the parts that only work in Studio", texts["Power x10"] ~= nil and not texts["Check the whole game (4 min)"] and not texts["Wall blocks"] and not texts["Light A"])
	local Boards = mine.sim:need("ServerScriptService/Server/Systems/Boards")
	local ink = mine.person.profile.ink
	mine.Actions.cheat("ink", "1e6")
	mine.sim:run(0.5)
	check("the owner's shortcuts work", mine.person.profile.ink > ink)
	check("a save with help is marked", mine.person.profile.stats.tested == 1)
	mine.person.profile.powerBest = 1e15
	local sent
	local Server = mine.sim:need("ServerScriptService/Server/Systems/Link")
	local send = Server.send
	Server.send = function(player, name, value, ...)
		if name == "Boards" then
			sent = value
		end
		return send(player, name, value, ...)
	end
	Boards.show(mine.player)
	mine.sim:run(0.1)
	local listed = false
	for _, row in if sent then sent.power else {} do
		listed = listed or row.id == 101
	end
	check("the owner remains on the power board", sent ~= nil and listed)
	local again = texts["Start over"]
	Sim.signalOf(again, "Activated"):Fire()
	mine.sim:run(0.3)
	check("one press does not erase the save", mine.person.profile.book ~= "")
	Sim.signalOf(again, "Activated"):Fire()
	mine.sim:run(0.5)
	check("the second press starts over", mine.person.profile.book == "")
end
local hidden = true
for _, item in live.Content.shop do
	if item.productId == 0 and (live.sim:need("ServerScriptService/Server/Systems/Shop").sale(live.person) or {})[item.id] then
		hidden = false
	end
end
check("the live game hides items without a number", hidden)

-- the stone blocks of the walls need pictures that Roblox has to get ready, so players see plain stone until the switch is on
local function blocks(on)
	live.sim:need("ReplicatedStorage/Shared/Config").Flags.blocks = on
	live.sim:run(61)
	Sim.signalOf(live.sim.game:GetService("Workspace"), "Attr:Blocks"):Fire()
	return live.block.Parent ~= nil
end
check("Studio shows the stone blocks", studio.block.Parent ~= nil)
check("players see plain stone", live.block.Parent == nil)
check("the switch shows them the blocks", blocks(true))
check("and takes them away again", not blocks(false))

-- idle players stay where they are. With the flag autoRejoin those on auto-farm go on in a fresh server instead
local function idle(g, seconds)
	Sim.signalOf(g.player, "Idled"):Fire(seconds)
	g.sim:run(1)
	return #Harness.teleports
end
check("without auto-farm nobody is moved", idle(live, 1100) == 0)
live.person.profile.stats.captains = 1
live.Actions.setAuto(true)
live.sim:run(12) -- it sets out by itself
check("the phone knows that auto-farm is on", live.sim:need("StarterPlayer/StarterPlayerScripts/Client/Controllers/RunView").auto == true)
check("ten idle minutes are fine", idle(live, 600) == 0)
check("an idle player stays, the switch is off", idle(live, 1100) == 0)
live.sim:need("ReplicatedStorage/Shared/Config").Flags.autoRejoin = true
check("with the switch on, an idle player on auto-farm is moved in time", idle(live, 1100) == 1)
local move = Harness.teleports[1]
check("into the same game, with a note", move ~= nil and move.players[1] == live.player and move.data.auto == true)

local fresh = Harness.server({ quiet = true, strict = false, flags = { IsStudio = false } })
fresh:need("ServerScriptService/Server/Systems/Stay").came = function()
	return true
end
local back = fresh:join("Tester", 101)
fresh:run(0.5)
local person = fresh:need("ServerScriptService/Server/Systems/People").get(back)
local profile = person.profile
profile.book, profile.clan, profile.stats.captains = "matchbook", "saltHerons", 1
Harness.client(fresh, back)
fresh:run(12)
check("auto-farm is on again there", person.auto)
check("and sets out by itself", person.run ~= nil)

-- somebody who trains at the grinding place is not called away by auto-farm, back on the square it goes on
local hill = Harness.server({ quiet = true, strict = false })
local miner = hill:join("Miner", 102)
hill:run(0.5)
local one = hill:need("ServerScriptService/Server/Systems/People").get(miner)
one.ready = true
one.profile.book, one.profile.clan, one.profile.stats.captains = "matchbook", "saltHerons", 1
local V3, CF = hill.env.Vector3, hill.env.CFrame
miner.Character:PivotTo(CF.new(V3.new(119, 10, 84)))
hill:need("ServerScriptService/Server/Systems/Runs").setAuto(one, true)
hill:run(20)
check("auto-farm leaves you at your station", one.auto and one.run == nil)
miner.Character:PivotTo(CF.new(V3.new(0, 3, 60)))
hill:run(12)
check("and goes on when you are back on the square", one.run ~= nil)
done()
