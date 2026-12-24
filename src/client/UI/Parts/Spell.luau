--!strict
-- One attack on a page: the same coloured stamp as its button in a fight, its name and what it does in a few words.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Fit = require(script.Parent.Fit)
local Icon = require(script.Parent.Icon)
local Make = require(script.Parent.Make)
local Page = require(script.Parent.Page)
local Stamp = require(script.Parent.Stamp)
local Words = require(script.Parent.Words)

local C = Theme.Color
local at = Fit.at
local SHUT: Stamp.Paint = { main = C.oldPage, deep = C.goldDeep, sign = Page.quiet }

local Spell = {}

-- slot = the button that casts it. shut = what to do first, for one you cannot cast yet
function Spell.cell(parent: Instance, roomy: boolean, slot: string, attack: any, magic: any, x: number, y: number, w: number, h: number, shut: string?): Frame
	local cell = Make.box(parent, at(0, w, 0, h), at(0, x, 0, y), { Name = attack.name })
	local paint = if shut then SHUT else Stamp.spell(slot, magic)
	local round = Stamp.round(Make.box(cell, at(0, h, 0, h), nil, { Name = "Stamp" }), Fit.px(h), paint)
	local second = if shut then paint.main elseif paint.sign == C.white then magic.light else magic.deep
	local sign = Icon.draw(round.face, if shut then "lock" else Icon.ofAttack(attack), h * 0.54, paint.sign, paint.main, second)
	sign.AnchorPoint, sign.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	local size = if roomy then 23 else 17
	local cut = Enum.TextTruncate.AtEnd
	Make.text(cell, "number", size, attack.name, C.textOnPage, { Size = at(1, -h - 7, 0, size), Position = at(0, h + 7, 0.5, -size), TextTruncate = cut })
	Make.text(cell, "label", size * 0.88, shut or Words.shape(attack), Page.quiet, { Size = at(1, -h - 7, 0, size), Position = at(0, h + 7, 0.5, 1), TextTruncate = cut })
	return cell
end

return Spell
