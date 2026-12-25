--!nocheck
-- Brings the list for Creator Hub up to date: every row gets the name, the price and the text that the game itself shows.
-- Run it after every change in Content/Shop:
--   rojo build default.project.json -o dist/game.rbxl
--   lune run tools/lune/itemlist /mnt/project-files/blank-page-nights-play/CREATOR-HUB-ITEMS.md
local fs = require("@lune/fs")
local process = require("@lune/process")
local Sim = require("./sim")

local path = process.args[1]
assert(path, "say which list: lune run tools/lune/itemlist path/of/the/list.md")

local items = {}
for _, item in Sim.new("dist/game.rbxl"):need("ReplicatedStorage/Shared/Content/Shop") do
	items[item.id] = item
end

local lines, changed = string.split(fs.readFile(path), "\n"), 0
for i, line in lines do
	-- | code name | Name \* | Robux | Text |      the star marks an item that touches chances
	local id, name = string.match(line, "^| (%w+) | ([^|]-) | ")
	local item = items[id or ""]
	if item then
		local star = if string.find(name, "*", 1, true) then " \\*" else ""
		local row = `| {id} | {item.name}{star} | {item.price} | {item.detail} |`
		if row ~= line then
			lines[i], changed = row, changed + 1
			print(`changed: {item.name}`)
		end
		items[id] = nil
	end
end
if changed > 0 then
	fs.writeFile(path, table.concat(lines, "\n"))
end
print(`{path}: {changed} rows changed`)
for _, item in items do
	print(`NOT IN THE LIST: {item.id}, {item.name}, {item.price} Robux`)
end
