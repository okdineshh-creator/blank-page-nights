--!strict
-- The stone ledge in front of the forge. The pieces on it are solid, the forge shows them; this writes the numbers on
-- them and feels the fingers: how many emblems are left, and how much luck one of them brings.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Button = require(Parts.Button)
local Drag = require(Parts.Drag)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Piece = require(Parts.Piece)

local C = Theme.Color
local at = Fit.at
local MIDDLE = Vector2.new(0.5, 0.5)
local CENTER = Enum.TextXAlignment.Center
local FITS = 6 -- so many pieces lie on the ledge at once

local Shelf = {}

-- what is written on one kind: how many emblems are left, the pieces if there are too few for one, and its luck
export type Tag = { many: number, pieces: number, price: number, gain: string }
type Cell = { id: string, count: TextLabel, worth: TextLabel }

-- hands(id, n) = what a finger can do with an emblem of this kind, lying at place n
function Shelf.new(layer: ScreenGui, s: number, forge: any, hands: (string, number) -> Drag.Hands): any
	local self: any = {}
	local spots = {}
	for n = 1, FITS do
		spots[n] = forge:shelfSpot(n)
	end
	local wide = math.max(44, (spots[2].X - spots[1].X) / Fit.unit)
	local high = math.max(52, 64 * s)
	local row = Make.box(layer, UDim2.fromScale(1, 1), nil, { ZIndex = 5, Name = "Shelf" })
	local cells: { Cell } = {}
	local leaf, ids = 1, {} :: { string }
	local tag: ((string) -> Tag)? = nil

	local function draw()
		row:ClearAllChildren()
		cells = {}
		local more = #ids > FITS
		local each = if more then FITS - 1 else FITS
		leaf = (leaf - 1) % math.max(1, math.ceil(#ids / each)) + 1
		local function button(n: number, fn: () -> (), sound: string): TextButton
			local b = Button.bare(row, at(0, wide, 0, high), UDim2.fromOffset(spots[n].X, spots[n].Y) - at(0, wide / 2, 0, high / 2), fn, nil, sound)
			Motion.arrive(b, 0.03 * n)
			return b
		end
		for n = 1, each do
			local id = ids[(leaf - 1) * each + n]
			if not id then
				break
			end
			local b = button(n, function() end, "")
			b.Name = Content.lootItem[id].name
			Piece.rank(b, Content.lootItem[id].rank, 20 * s, at(0.5, -13 * s, 0, 10 * s), { ZIndex = 3 })
			local count = Page.loud(b, "number", math.max(16, 18 * s), "", C.white, { Size = at(0.5, 10 * s, 0, 20 * s), Position = at(0.5, 0, 0, 0), ZIndex = 4, Name = "Count" })
			local worth = Page.loud(b, "number", math.max(15, 17 * s), "", C.goldPale, { Size = at(1, 20, 0, 18 * s), Position = at(0, -10, 1, -10 * s), TextXAlignment = CENTER, ZIndex = 3, Name = "Worth" })
			Drag.on(layer, b, hands(id, n))
			cells[n] = { id = id, count = count, worth = worth }
		end
		if more then
			local b = button(FITS, function()
				self:turn(1)
			end, "ui.page")
			b.Name = "Next"
			local sign = Icon.draw(b, "right", 28 * s, C.gold, C.ink)
			sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.5)
		end
	end

	-- the numbers, and the pieces themselves. n = 0: too few for an emblem, that one lies there dark
	local function count()
		local rows = {}
		for n, cell in cells do
			local t = (tag :: (string) -> Tag)(cell.id)
			local enough = t.many > 0
			cell.count.Text = if enough or t.price == 1 then Fmt.number(t.many) else `{t.pieces}/{t.price}`
			cell.count.TextColor3 = if enough then C.white else C.textQuiet
			cell.worth.Text, cell.worth.TextTransparency = t.gain, if enough then 0 else 0.5
			rows[n] = { id = cell.id, n = t.many }
		end
		forge:shelf(rows)
	end
	function self:refresh(owned: { [string]: number }, new: (string) -> Tag)
		local now = {}
		for i, heap in Piece.heaps(owned) do
			now[i] = heap.id
		end
		tag = new
		if table.concat(now, " ") ~= table.concat(ids, " ") then
			ids = now
			draw()
		end
		count()
	end
	function self:turn(by: number)
		if #ids > FITS then
			leaf += by
			draw()
			count()
		end
	end
	-- where an emblem lies, or the middle of the ledge while its leaf is not open. In pixels of the screen
	function self:spot(id: string): Vector2
		for n, cell in cells do
			if cell.id == id then
				return spots[n]
			end
		end
		return spots[3]:Lerp(spots[4], 0.5)
	end
	function self:show(on: boolean)
		row.Visible = on
	end
	return self
end

return Shelf
