--!nocheck
-- A player at the forge with the real server and the whole phone side running. The very first beast: four emblems by hand,
-- the heat, the blows, the chains. Then a usual one: fills the bowls, takes one emblem out, lets go of the button too early,
-- then holds it, sees the show to its end and stands at the forge again with a new beast.
-- Fails on any error or warning from a script.
--   tools/bin/rojo build -o dist/game.rbxl && tools/bin/lune run tools/ui/playforge
local roblox = require("@lune/roblox")
local Sim = require("../lune/sim")
local Harness = require("../../tests/harness")

local check, done = Harness.checks("playforge")
local sim = Harness.server()
local player = sim:join("Tester", 101)
sim:run(0.5)
local get = Harness.client(sim, player)
local State, Actions = get("State"), get("Actions")
local CLIENT = "StarterPlayer/StarterPlayerScripts/Client/"
local UI, Library = sim:need(CLIENT .. "UI"), sim:need(CLIENT .. "Library")
local Forge = sim:need(CLIENT .. "UI/Screens/Forge")
local TOUCH = { UserInputType = roblox.Enum.UserInputType.Touch, Position = roblox.Vector3.new(0, 0, 0), KeyCode = {} }

-- a button of the forge, or of anything else that is on the screen
local function button(name)
	local gui = player.PlayerGui
	for _, place in { gui:FindFirstChild("Forge") or gui, gui } do
		for _, item in place:GetDescendants() do
			if item.Name == name and item:IsA("GuiButton") then
				return item
			end
		end
	end
	return nil
end
local function tap(name)
	local b = button(name)
	check(`button {name}`, b ~= nil)
	if b then
		Sim.signalOf(b, "Activated"):Fire()
	end
end
local function hold(name, seconds)
	local b = button(name)
	check(`button {name}`, b ~= nil)
	Sim.signalOf(b, "InputBegan"):Fire(TOUCH)
	sim:run(seconds)
	if b.Parent then
		Sim.signalOf(b, "InputEnded"):Fire(TOUCH)
	end
end
local function lying()
	local n = 0
	for _ in Forge.now() do
		n += 1
	end
	return n
end
local function beasts()
	local n = 0
	for _ in State.view.beasts do
		n += 1
	end
	return n
end
-- one show from its first picture to the last button. Returns how long it took
local function watch()
	local seconds = 0
	while Library.busy() and seconds < 60 do
		sim:run(0.5)
		seconds += 0.5
		local on = button("close")
		if on and on.Visible then
			Sim.signalOf(on, "Activated"):Fire()
		end
	end
	return seconds
end

Actions.chooseElement("fire")
sim:run(1)
sim:need("ServerScriptService/Server/Systems/People").get(player).profile.loot = { scrap = 4 } -- as every new player has it
Actions.chooseClan("lanternMoths")
sim:run(1)
Library.stop()
sim:run(0.5)

-- ───────────── the very first beast ─────────────

UI.open("forge")
sim:run(1.2)
check("the first forge has four bowls", button("Socket4") ~= nil and button("Socket5") == nil)
check("and no gold button before they are full", player.PlayerGui.Forge:FindFirstChild("Gold", true) == nil)
for i = 1, 4 do
	tap("Paper Scrap")
	sim:run(0.7)
	check(`emblem {i} lies in its bowl`, lying() == i, lying())
end
hold("Gold", 1.4)
sim:run(0.5)
check("the first beast is forged", State.view.forges == 1 and beasts() == 1, State.view.forges)
check("it has the magic of the grimoire", State.view.beasts.emberhound ~= nil)
local spent = 0
while Library.busy() and spent < 90 do
	local catch = button("Tap")
	if catch then
		Sim.signalOf(catch, "InputBegan"):Fire(TOUCH)
		Sim.signalOf(catch, "Activated"):Fire()
	end
	sim:run(0.3)
	spent += 0.3
end
print(string.format("  the first show took %.1f s", spent))
check("its show ends", spent < 90)
sim:run(1.5)
check("the forge closes by itself", button("Socket1") == nil and not UI.isOpen())
check("the lobby is back after the first beast", player.PlayerGui.Hud.Enabled == true)

-- ───────────── every other one ─────────────

Actions.cheat("loot")
Actions.cheat("level", "8")
sim:run(1.5)
if State.view.offline then
	UI.close()
end

UI.open("forge")
sim:run(1.2)
check("the forge is open", UI.isOpen and UI.isOpen() ~= false and button("Socket1") ~= nil)
tap("Gold")
sim:run(1.6)
check("five emblems lie in the bowls", lying() == 5, lying())
tap("Socket2")
sim:run(0.6)
check("a tap takes one out again", lying() == 4, lying())
tap("Gold")
sim:run(1)
check("and fills it again", lying() == 5, lying())

-- pages of the book lie over it and go away again
tap("Details")
sim:run(0.6)
check("the long list is open", button("Socket1") ~= nil and player.PlayerGui.Forge.Enabled == false)
UI.close()
sim:run(0.4)
check("and the forge is back", player.PlayerGui.Forge.Enabled == true)

local before, had = State.view.forges, beasts()
hold("Gold", 0.5)
sim:run(1)
check("letting go early costs nothing", State.view.forges == before and not Library.busy())
for round = 1, 2 do
	hold("Gold", 1.4)
	sim:run(1)
	check(`round {round}: the server has forged`, State.view.forges == before + round, State.view.forges)
	check(`round {round}: the show runs`, Library.busy())
	UI.close() -- nothing can close it now
	local seconds = watch()
	print(string.format("  the show took %.1f s", seconds))
	check(`round {round}: the show ends`, seconds < 60)
	sim:run(1)
	check(`round {round}: back at the forge`, button("Socket1") ~= nil and player.PlayerGui.Forge.Enabled == true)
	if lying() < 5 then
		tap("Gold")
		sim:run(1.6)
	end
	check(`round {round}: the bowls are full again`, lying() == 5, lying())
end
check("there is a new beast", beasts() > had, beasts())
tap("Close")
sim:run(1)
check("the forge is closed", button("Socket1") == nil)
check("the lobby is back", player.PlayerGui.Hud.Enabled == true)
UI.open("forge")
sim:run(1)
check("it opens again", button("Socket1") ~= nil and lying() == 5, lying())
UI.close()
sim:run(1)
for i, text in sim.errors do
	if i <= 6 then
		print("  " .. tostring(text))
	end
end
check("no errors", #sim.errors == 0, #sim.errors)
done()
