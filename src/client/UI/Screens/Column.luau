--!strict
-- The middle of the screen below the strip at the top, where everything that has something to say during a run comes up: the
-- choice at the wall, short messages, the sign of a wave, what it paid, what was found. Each gets a row of its own, and when
-- one leaves, the rows below move up. So nothing lies over anything else, however fast the waves follow each other. A row
-- that would reach down to the health panel waits unseen until there is room.
local Parts = script.Parent.Parent.Parts
local Fit = require(Parts.Fit)
local Motion = require(Parts.Motion)
local Guide = require(script.Parent.Guide)

local FIRST, GAP = 70, 7 -- where the first row begins, and the room between two of them

type Row = { box: GuiObject, high: number, order: number, y: number }

local Column = {}
Column.wall, Column.toast, Column.sign, Column.moment, Column.pay, Column.find = 1, 2, 3, 4, 5, 6 -- from the top down

local rows: { Row } = {}
local top = FIRST

-- the line of the tutorial has the first place
local function start(): number
	return math.max(FIRST, Guide.bottom() + 5)
end

local function spot(box: GuiObject, y: number): UDim2
	return UDim2.new(box.Position.X, UDim.new(0, Fit.px(y)))
end

-- how far down a row may reach: to the health panel, and what was found on a phone only to the round buttons
local function floor(order: number): number
	return Fit.h - Fit.pick(if order == Column.find then 140 else 88, 120, 120)
end

-- gives every row its place. new = the one that has just come: it does not slide there
local function arrange(new: Row?)
	top = start()
	local y = top
	for i = #rows, 1, -1 do
		if not rows[i].box.Parent then
			table.remove(rows, i)
		end
	end
	for _, row in rows do
		if row.y ~= y then
			row.y = y
			if row == new then
				row.box.Position = spot(row.box, y)
			else
				Motion.to(row.box, "quick", { Position = spot(row.box, y) })
			end
		end
		row.box.Visible = y + row.high <= floor(row.order) or row == rows[1]
		y += row.high + GAP
	end
end

-- A box gets a row. high = its height in units, its anchor is at its top. above = it comes down from the edge of the screen
function Column.join(box: GuiObject, high: number, order: number, above: boolean?)
	local row: Row = { box = box, high = high, order = order, y = -1 }
	local i = 1
	while rows[i] and rows[i].order <= order do
		i += 1
	end
	table.insert(rows, i, row)
	arrange(row)
	if above then
		local home = box.Position
		box.Position = home - UDim2.fromOffset(0, Fit.px(170))
		Motion.to(box, "normal", { Position = home })
	end
	Motion.each(box, function()
		if start() ~= top then
			arrange()
		end
	end)
end

-- the box goes its own way from here on, and the others close up
function Column.leave(box: GuiObject)
	for i, row in rows do
		if row.box == box then
			table.remove(rows, i)
			arrange()
			return
		end
	end
end

-- how far down the rows reach right now, 0 without one
function Column.bottom(): number
	local low = 0
	for _, row in rows do
		if row.box.Parent and row.box.Visible then
			low = math.max(low, row.y + row.high)
		end
	end
	return low
end

-- its height has changed
function Column.resize(box: GuiObject, high: number)
	for _, row in rows do
		if row.box == box and row.high ~= high then
			row.high = high
			arrange()
		end
	end
end

return Column
