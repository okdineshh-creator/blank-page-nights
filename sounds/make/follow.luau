--!nocheck
-- run from the project folder after a build: every sound of the moment in which a beast follows you home, for each of the eight
local Harness = require("../../tests/harness")
local Bot = require("../../tests/bot")
local sim = Harness.new({ quiet = true, strict = false, step = 1 / 60 })
for _, id in { "ashimp", "cinderhound", "bonecrawler", "gloombat", "hellmaw", "veilstalker", "colossus", "archdrake" } do
	sim:need("ReplicatedStorage/Shared/Content/Tiers/" .. id).open = true
end
sim:start("ServerScriptService/Server")
sim:run(0.2)
local bot = Bot.new(sim, "Tester", 101, { kind = "hand", dodge = 0.6, seed = 5, element = "fire" })
sim.localPlayer, sim.game:GetService("Players").LocalPlayer = bot.player, bot.player
local Sounds = sim:need("ReplicatedStorage/Shared/Content/Sounds")
for file in Sounds.files do Sounds.files[file] = "file:" .. file end
local Content = sim:need("ReplicatedStorage/Shared/Content")
local Run = sim:need("StarterPlayer/StarterPlayerScripts/Client/Controllers/RunView")
local heard, on = {}, Run.on
Run.on = function(event, fn) heard[event] = heard[event] or {} table.insert(heard[event], fn) return on(event, fn) end
local get = Harness.client(sim, bot.player)
local Sound = get("Sound")
sim:run(2, 1 / 60)
local real, zero, on_ = Sound.play, 0, false
Sound.play = function(name, o)
	local ok = real(name, o)
	if on_ and not name:find("^step") and not name:find("^me%.") then print(string.format("   %5.2f  %-20s %s", sim.now - zero, name, ok and "plays" or "SILENT")) end
	return ok
end
local at = bot.player.Character.HumanoidRootPart.CFrame.Position
for _, id in { "ashimp", "cinderhound", "bonecrawler", "gloombat", "hellmaw", "veilstalker", "colossus", "archdrake" } do
	zero, on_ = sim.now, true
	print(id)
	for _, fn in heard.follow or {} do
		local ok, why = pcall(fn, { id = id, tier = Content.beast[id].tier, isNew = true, star = 0, level = 1, x = at.X, z = at.Z - 12 })
		if not ok then print("error", why) end
	end
	sim:run(5, 1 / 30)
	on_ = false
	sim:run(2, 1 / 20)
end
print("errors", #sim.errors, sim.errors[1])
