--!strict
-- One attack on a page: its sign in a round well, its name and what it does in a few words.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Fit = require(script.Parent.Fit)
local Icon = require(script.Parent.Icon)
local Make = require(script.Parent.Make)
local Words = require(script.Parent.Words)

local C = Theme.Color
local at = Fit.at

local Spell = {}

-- best = gold rim. opens = the level that opens it, when it is still shut
function Spell.cell(parent: Instance, roomy: boolean, attack: any, magic: any, x: number, y: number, w: number, h: number, best: boolean, opens: number?): Frame
	local cell = Make.box(parent, at(0, w, 0, h), at(0, x, 0, y), { Name = attack.name })
	local well = Make.box(cell, at(0, h, 0, h), nil, { BackgroundColor3 = C.ink })
	Make.round(well)
	Make.stroke(well, if best then C.gold else magic.main, if roomy then 2.4 else 1.8)
	local sign = Icon.draw(well, if opens then "lock" else Icon.ofAttack(attack), h * 0.62, if opens then C.textQuiet else magic.light, C.ink, C.white)
	sign.AnchorPoint, sign.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	local size = if roomy then 23 else 17
	local cut = Enum.TextTruncate.AtEnd
	Make.text(cell, "number", size, attack.name, C.textOnPage, { Size = at(1, -h - 6, 0, size), Position = at(0, h + 6, 0.5, -size), TextTruncate = cut })
	Make.text(cell, "label", size * 0.82, if opens then `Opens at level {opens}` else Words.shape(attack), C.goldDeep, { Size = at(1, -h - 6, 0, size), Position = at(0, h + 6, 0.5, 1), TextTruncate = cut })
	return cell
end

return Spell
