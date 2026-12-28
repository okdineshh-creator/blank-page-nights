--!nocheck
-- From the first emblem to the new beast: the real page, the real server and the real show, pressed by a pretend player.
--   tools/bin/lune run tests/forging
local Harness = require("./harness")
local roblox = require("@lune/roblox")
local Sim = require("../tools/lune/sim")
local Enum = roblox.Enum
local sim = Harness.server({ owner = 77, strict = false })
local bad, good = 0, 0
local function check(what, ok, more)
	good, bad = good + (if ok then 1 else 0), bad + (if ok then 0 else 1)
	print(`{if ok then "  OK  " else "  FAIL"} {what}{if ok or more == nil then "" else ` ({more})`}`)
end

local player = sim:join("Smith", 77)
sim:run(0.5)
local get = Harness.client(sim, player)
local State, Actions = get("State"), get("Actions")
local Library = sim:need("StarterPlayer/StarterPlayerScripts/Client/Library")
local UI = sim:need("StarterPlayer/StarterPlayerScripts/Client/UI")
local People = sim:need("ServerScriptService/Server/Systems/People")
sim:run(1)
Actions.chooseElement("fire")
sim:run(1)
Actions.chooseClan("saltHerons")
sim:run(2)
Library.stop()
sim:run(1)

local function button(name)
	for _, item in player:FindFirstChild("PlayerGui"):GetDescendants() do
		if item.Name == name and item:IsA("TextButton") then
			return item
		end
	end
	return nil
end
local function touch(item, event)
	Sim.signalOf(item, event):Fire({ UserInputType = Enum.UserInputType.Touch, UserInputState = Enum.UserInputState.Begin, KeyCode = Enum.KeyCode.F15, Position = roblox.Vector3.new() })
end
local function count(list)
	local n = 0
	for _, one in list do
		n += one.count or 1
	end
	return n
end

local profile = People.get(player).profile

-- three times: the first forge with its four emblems, which closes by itself, and the shorter ones after it
for round = 1, 3 do
	local before, forges = count(profile.beasts), profile.forges or 0
	sim:spawn(function()
		UI.visit("forge")
	end)
	sim:run(1.5)
	local gold = button(if round == 1 then "Paper Scrap" else "Gold")
	check(`{round}: the forge is open and shows what to press`, gold ~= nil)
	if not gold then
		break
	end
	if round == 1 then
		for _ = 1, 4 do
			local emblem = button("Paper Scrap")
			if emblem then
				touch(emblem, "Activated")
			end
			sim:run(0.7)
		end
	else
		Sim.signalOf(gold, "Activated"):Fire() -- Fill it
	end
	sim:run(2.5)
	local hold = button("Gold")
	check(`{round}: all emblems lie in it`, hold ~= nil and hold:FindFirstChild("Light", true) ~= nil)
	touch(hold, "InputBegan")
	sim:run(3)
	check(`{round}: the server took the emblems`, (profile.forges or 0) > forges, profile.forges)
	check(`{round}: the show runs`, Library.busy())
	local taps = 0
	for _ = 1, 400 do
		if not Library.busy() then
			break
		end
		sim:run(0.25)
		taps += 1
		local catch = button("Tap")
		if catch then
			touch(catch, "InputBegan")
		end
	end
	check(`{round}: it comes to an end`, not Library.busy(), taps / 4)
	print(string.format("       %.1f seconds, %d beasts before, %d after", taps / 4, before, count(profile.beasts)))
	check(`{round}: the beast is the player's`, count(profile.beasts) > before or (profile.forges or 0) > forges and next(profile.beasts) ~= nil)
	sim:run(1.5)
	if round == 1 then
		sim:run(4)
		check("1: the forge closes by itself, so the way to the gate is free", not UI.isOpen())
		Actions.cheat("loot")
		sim:run(0.5)
	else
		check(`{round}: back at the forge`, UI.isOpen())
	end
end
check("no errors", #sim.errors == 0, sim.errors[1])
print(`forging: {good} checks passed{if bad > 0 then `, {bad} FAILED` else ""}`)

require("@lune/process").exit(if bad > 0 then 1 else 0)
