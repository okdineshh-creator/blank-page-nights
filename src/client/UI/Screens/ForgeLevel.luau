--!strict
-- Whose emblems lie on the ledge. Emblems only work together with others from their own level, and a higher level makes a
-- stronger beast: this says which level it is and what it adds, with an arrow to the one before and the one after.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Loot = require(Rules:WaitForChild("Loot"))
local Mix = require(Rules:WaitForChild("Mix"))
local Parts = script.Parent.Parent.Parts
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)

local C = Theme.Color
local at = Fit.at

local Level = {}

-- the level to begin with: the one of the emblems that lie in the bowls, else the highest one that fills them all
function Level.first(view: any, mix: Mix.Mix, last: number?): number
	local levels = Loot.levels(view.loot)
	local now = (Mix.level(mix)) or last
	if now and table.find(levels, now) then
		return now
	end
	return (Mix.level(Mix.best(view))) or levels[#levels] or 1
end

-- right, bottom = its corner. choose(level) = an arrow was pressed. Returns what draws it again
function Level.new(layer: Instance, s: number, right: number, bottom: number, choose: (number) -> ()): (any, number) -> ()
	local k = math.max(1, s)
	local high = 44 * k
	local box = Make.box(layer, at(0, 168 * k, 0, high), at(0, right, 0, bottom), { AnchorPoint = Vector2.new(1, 1), Name = "Level" })
	local before: string? = nil
	return function(view, level)
		local levels = Loot.levels(view.loot)
		local key = `{level}|{table.concat(levels, " ")}`
		if key == before then
			return
		end
		local jump = before ~= nil
		before = key
		box:ClearAllChildren()
		local here = table.find(levels, level) or 0
		local many = #levels > 1
		box.Visible = many or level > 1
		for i, side in if many then { "left", "right" } else {} do
			local to = levels[here + (if i == 1 then -1 else 1)]
			local b = Button.ink(box, "", at(0, high, 0, high), at(i - 1, if i == 1 then 0 else -high, 0, 0), function()
				if to then
					choose(to)
				end
			end, { alpha = 0.8, sound = "ui.page" })
			b.Name = if i == 1 then "LevelDown" else "LevelUp"
			local sign = Icon.draw(b, side, 17 * k, if to then C.gold else C.textQuiet, C.ink)
			sign.AnchorPoint, sign.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
			Button.enable(b, to ~= nil)
		end
		local side = if many then Enum.TextXAlignment.Center else Enum.TextXAlignment.Right
		local word = Page.loud(box, "title", 25 * k, `Level {level}`, C.goldPale, { Size = at(1, 0, 0, 25 * k), TextXAlignment = side, Name = "Word" })
		Page.loud(box, "label", 15 * k, string.format("Beasts x%.2f", Mix.levelTimes(level)), C.parchment, { Size = at(1, 0, 0, 16 * k), Position = at(0, 0, 0, 27 * k), TextXAlignment = side, Name = "Adds" })
		if jump then
			Motion.beat(word, 1.25)
		end
	end
end

return Level
