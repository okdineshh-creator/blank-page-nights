--!strict
-- A button that carries its price: a word, and beside or below it the loot or the ink it takes. With too little of it the
-- button is dark, shows how far you are, and a tap says why.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)

local C = Theme.Color
local at = Fit.at
local MIDDLE, CENTRE = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)

local Buy = {}

-- ok = there is enough. loot = the pieces that go, there = how many of them you have, or ink = the ink it takes
export type Price = { ok: boolean, why: string?, loot: { [string]: number }?, there: { [string]: number }?, ink: number? }
-- text = size of the word, wide = word and price in one line, sound = when it works, more = a few words behind the price
export type Options = { text: number, wide: boolean?, sound: string?, more: string? }

function Buy.button(parent: Instance, word: string, size: UDim2, spot: UDim2, color: Color3, price: Price, fn: () -> (), o: Options): TextButton
	local b = Button.color(parent, "", size, spot, if price.ok then color else C.ink:Lerp(color, 0.26), function()
		if price.ok then
			fn()
		else
			Link.call(Link.Actions, "toast", price.why or "Not enough yet", "plain")
		end
	end, { sound = if price.ok then o.sound or "ui.pay" else "ui.no" })
	local face = b:FindFirstChild("Paint", true) :: Frame
	local ink, text = Make.over(face.BackgroundColor3), o.text
	local row = Make.box(face, at(1, 0, 0, text), at(0, 0, 0.5, if o.wide then -text / 2 else 0), { ZIndex = 2, Name = "Price" })
	Make.list(row, true, text * 0.2, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	if o.wide then
		Make.word(row, "number", text, word, ink, { LayoutOrder = -2 })
		Make.box(row, at(0, text * 0.35, 0, 1), nil, { LayoutOrder = -1 })
	else
		Make.text(face, "label", text * 0.86, word, ink, { Size = at(1, 0, 0, text), Position = at(0, 0, 0.5, -text * 1.02), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 2 })
	end
	if price.loot then
		local heaps = Piece.heaps(price.loot)
		local small = if #heaps > 1 then text * 0.86 else text
		for i, heap in heaps do
			if i > 2 then
				break
			end
			local back = Content.lootItem[heap.id].color:Lerp(C.ink, 0.6)
			local gem = Make.box(row, at(0, small, 0, small), nil, { LayoutOrder = i * 2 })
			Plate.gem(gem, CENTRE, small * 1.2, back)
			local sign = Piece.sign(gem, heap.id, small * 0.66, back)
			sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, CENTRE, 3
			local words = if price.ok then Fmt.number(heap.n) else `{Fmt.number((price.there or {})[heap.id] or 0)}/{Fmt.number(heap.n)}`
			Make.word(row, "number", small, words, ink, { LayoutOrder = i * 2 + 1 })
			local level = Piece.level(Content.lootItem[heap.id].level)
			if level ~= "" then
				Make.word(row, "label", small * 0.72, level, ink, { LayoutOrder = i * 2 + 1 })
			end
		end
	else
		Icon.draw(row, "ink", text * 0.86, ink, face.BackgroundColor3).LayoutOrder = 1
		Make.word(row, "number", text, Fmt.number(price.ink or 0), ink, { LayoutOrder = 2 })
	end
	if o.more then
		Make.word(row, "label", text * 0.82, o.more, ink, { LayoutOrder = 9 })
	end
	return b
end

return Buy
