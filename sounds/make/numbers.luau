--!nocheck
-- run from the project folder: lune run sounds/make/numbers <place.rbxl ...>: do the eleven sound numbers stand in this file, and how many boss blows?
local fs, process, roblox = require("@lune/fs"), require("@lune/process"), require("@lune/roblox")
for _, path in process.args do
	local game = roblox.deserializePlace(fs.readFile(path))
	for _, one in game:GetDescendants() do
		if one.ClassName == "ModuleScript" and one.Name == "Sounds" and one.Parent.Name == "Content" then
			local _, count = string.gsub(one.Source, "rbxassetid://%d+", "")
			print(string.match(path, "[^/]+$"), "numbers", count, "boss blows", string.find(one.Source, 'blow.slam', 1, true) ~= nil, "characters", #one.Source)
		end
	end
end
