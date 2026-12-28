--!nocheck
-- The check of the TEST tab: it has to walk through the whole game by itself, find nothing wrong here, show what goes
-- wrong, and give the player their own save back. Usage: tools/bin/lune run tests/checkup
local Harness = require("./harness")
local roblox = require("@lune/roblox")
local check, done = Harness.checks("checkup")
local sim = Harness.server({ owner = 101, quiet = true, strict = false, opening = true })
local player = sim:join("Tester", 101)
sim:run(0.5)
Harness.client(sim, player)
local Checkup = sim:need("StarterPlayer/StarterPlayerScripts/Client/Controllers/Checkup")
local person = sim:need("ServerScriptService/Server/Systems/People").get(player)
person.profile.ink = 777
Harness.log = {
	{ message = "Something\n broke", messageType = roblox.Enum.MessageType.MessageError, timestamp = 0 },
	{ message = "only a note", messageType = roblox.Enum.MessageType.MessageOutput, timestamp = 0 },
	{ message = "Failed to upload TexturePack (Reason: 429). PBR textures may not be visible in game.", messageType = roblox.Enum.MessageType.MessageError, timestamp = 0 },
}
local before = #sim.errors
sim:spawn(Checkup.run)
local lasted = 0
while Checkup.running and lasted < 400 do
	sim:run(1)
	lasted += 1
end
check("it comes to an end", not Checkup.running, lasted)
check("no errors on the way", #sim.errors == before, sim.errors[before + 1])
local gui = player.PlayerGui:FindFirstChild("Checkup")
check("the result is on the screen", gui ~= nil)
local all = {}
for _, d in if gui then gui:GetDescendants() else {} do
	if d.ClassName == "TextLabel" then
		table.insert(all, d.Text)
	end
end
local text = table.concat(all, "\n")
for _, name in { "New player", "Lobby", "Power Level Grinding", "Pages of the book", "First forge", "Devil", "Level 1", "Boss", "Level 6", "Infernal Overlord", "Infernal Overlord, ultimate", "Way home" } do
	check(`it measured {name}`, string.find(text, name .. ": %d+") ~= nil)
end
check("every step went well", string.find(text, "Check finished: 1 problem.", 1, true) ~= nil, text)
check("it shows an error from the Output window", string.find(text, "Something broke", 1, true) ~= nil)
check("notes are not problems", string.find(text, "only a note", 1, true) == nil)
check("Roblox's own trouble with pictures is not our problem", string.find(text, "TexturePack", 1, true) == nil)
check("the player's own save is back", person.profile.ink == 777 and person.profile.rebirths == 0, person.profile.ink)
done()
