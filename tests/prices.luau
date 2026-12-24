--!nocheck
-- Writes the list the owner copies into Creator Hub, straight from Content/Shop, so names and prices cannot differ.
-- Run: tools/bin/lune run tests/prices <file>
local fs = require("@lune/fs")
local process = require("@lune/process")
local Harness = require("./harness")

local sim = Harness.new({ quiet = true })
local Content = sim:need("ReplicatedStorage/Shared/Content")

local HEAD = [[# Shop items for Creator Hub

The game already sells these 20 items. Each one only needs a number that Roblox gives it. An item without its number stays hidden in the live game, so you can start with a few.

## What to do

1. Publish the game to Roblox once. It can stay private. Roblox only lets you make items for a published game.
2. Open create.roblox.com, go to **Creations** and pick the game.
3. For the first table go to **Monetization**, **Passes**, **Create pass**. For the second table go to **Monetization**, **Developer Products**, **Create developer product**.
4. Copy the name, the text and the price from the table, and take the picture with the same code name from the folder `shop-pictures`. Set every pass to be on sale at its price.
5. Hover over the picture of the item, click the three dots and choose **Copy Asset ID**.
6. Send me the numbers in the order of the table, and I build them in. To do it yourself, open `ReplicatedStorage > Shared > Content > ShopIds` in Studio and type each number behind its code name.

]]

local FOOT = [[
## Good to know

- An item with a star touches chances or loot. Roblox calls that a paid random item. The game shows the exact chances before anybody pays, and hides these items from players in countries that do not allow them.
- When Roblox asks in the questionnaire for your game if it sells paid random items, the answer is **yes**.
- The game reads the price from Roblox, so you can change a price later without a new build. The text in the game stays the same.
- Nobody can be charged twice for the same thing, and nothing is handed out twice. That is tested.
]]

local function rows(kind: string): { string }
	local out = {
		"| Code name | Name | Robux | Text |",
		"| --- | --- | --- | --- |",
	}
	for _, item in Content.shop do
		if item.kind == kind then
			local star = if item.random then " \\*" else ""
			table.insert(out, `| {item.id} | {item.name}{star} | {item.price} | {item.detail} |`)
		end
	end
	return out
end

local text = HEAD
	.. "## Passes\n\n" .. table.concat(rows("pass"), "\n")
	.. "\n\n## Developer products\n\n" .. table.concat(rows("product"), "\n")
	.. "\n\n" .. FOOT
fs.writeFile(process.args[1], text)
print("prices written")
