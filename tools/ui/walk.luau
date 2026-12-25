--!nocheck
-- The button of the Aura Walk with the real game behind it: hidden for a new player, then a finger turns the walk on and off
-- in the town. Usage: tools/bin/lune run tools/ui/walk -- phone out/ui/walk
local process = require("@lune/process")
local args = { table.unpack(process.args) }
if args[1] == "--" then
	table.remove(args, 1)
end
local real = require("./real")(args[1] or "phone")
local sim = real.Harness.server()
local check, done = real.Harness.checks("walk")
local player = sim:join("Tester", 101)
sim:run(1)
local People = sim:need("ServerScriptService/Server/Systems/People")
local person = People.get(player)
local profile = person.profile
local get = real.Harness.client(sim, player)
local Stroll = get("Stroll")
sim:run(1)
local button = player.PlayerGui:FindFirstChild("Walk", true)
local box = button and button:FindFirstChildWhichIsA("GuiButton", true)
check("the button is built", box ~= nil)
local function seen()
	local item = box
	while item and not item:IsA("ScreenGui") do
		if item:IsA("GuiObject") and not item.Visible then
			return false
		end
		item = item.Parent
	end
	return true
end
check("a new player does not see it", not seen())
profile.book, profile.clan, profile.settings.tutorial = "matchbook", "saltHerons", "done"
profile.waves, profile.forges = 9, 9
People.changed(person, true)
sim:run(2)
check("later it is there", seen())
real.Sim.signalOf(box, "Activated"):Fire()
sim:run(1.2)
check("a tap starts the walk", Stroll.on == true)
if args[2] then
	real.shoot(args[2] .. ".json")
end
real.Sim.signalOf(box, "Activated"):Fire()
sim:run(0.6)
check("a second tap ends it", Stroll.on == false)
done()
