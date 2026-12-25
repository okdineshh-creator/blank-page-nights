--!nocheck
-- run from the project folder after a build: lune run sounds/make/lent
-- every borrowed name plays, at its pitch, and stands in with something as long as its file is not there
local Bot = require("../../tests/bot")
local Harness = require("../../tests/harness")
local roblox = require("@lune/roblox")
local sim = Harness.server({ quiet = true, strict = false, step = 1 / 60 })
local bot = Bot.new(sim, "Tester", 101, { kind = "hand", dodge = 0.6, seed = 5, element = "earth" })
local Sounds = sim:need("ReplicatedStorage/Shared/Content/Sounds")
for file in Sounds.files do Sounds.files[file] = "file:" .. file end
local get = Harness.client(sim, bot.player)
local Sound = get("Sound")
sim:run(12)
local good, bad = 0, {}
for _, who in { "cinderhound", "ashimp", "bonecrawler", "gloombat", "hellmaw", "veilstalker", "archdrake", "colossus", "hivecrown", "ground" } do
	local line = {}
	for _, where in { Sounds.list, Sounds.words } do
		for name in where do
			if string.match(name, "^" .. who .. "%.") then
				sim:run(0.5)
				local ok = Sound.play(name, { at = sim.camera.CFrame.Position + roblox.Vector3.new(0, 0, -8), seconds = 1 })
				if ok then good += 1 table.insert(line, (string.gsub(name, who .. ".", ""))) else table.insert(bad, name) end
			end
		end
	end
	table.sort(line)
	print(who, table.concat(line, " "))
end
print("good", good, "silent", table.concat(bad, " "), "errors", #sim.errors, sim.errors[1])
