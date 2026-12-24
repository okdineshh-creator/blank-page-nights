--!strict
-- Loot on screen: the letter of a rank on a cut stone, a piece on a card in its own colours, and a row of small pieces.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Loot = require(Shared:WaitForChild("Rules"):WaitForChild("Loot"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Button = require(script.Parent.Button)
local Fit = require(script.Parent.Fit)
local Icon = require(script.Parent.Icon)
local Make = require(script.Parent.Make)
local Motion = require(script.Parent.Motion)
local Page = require(script.Parent.Page)
local Plate = require(script.Parent.Plate)
local Tier = require(script.Parent.Tier)

local C = Theme.Color
local at = Fit.at
local MIDDLE, CENTER = Vector2.new(0.5, 0.5), Enum.TextXAlignment.Center

local Piece = {}

-- what is in a bag: Content id and how many
export type Heap = { id: string, n: number }

-- a bag as a list, the best first, and the highest level first among equals
function Piece.heaps(bag: { [string]: number }): { Heap }
	local list: { Heap } = {}
	for _, heap in Loot.rows(bag) do
		if heap.n > 0 then
			table.insert(list, heap)
		end
	end
	return list
end

-- better pieces that stand in for ones you do not have, in words. nil when it takes just what it asks for. From which
-- level they are does not matter here
function Piece.instead(cost: { [string]: number }?, needs: { [string]: number }): string?
	local taken: { [string]: number }, words = {}, {}
	for id, n in cost or {} do
		Loot.add(taken, Content.lootItem[id].plain, n)
	end
	for _, heap in Piece.heaps(taken) do
		local more = heap.n - (needs[heap.id] or 0)
		if more > 0 then
			table.insert(words, `{more} {Content.lootItem[heap.id].name}`)
		end
	end
	return if #words == 0 then nil elseif #words > 2 then "Better loot fills the gaps" else "Takes " .. table.concat(words, " and ")
end

-- "Lv 3" for something from a higher level than the first, "" for everything else
function Piece.level(level: number?): string
	return if level and level > 1 then `Lv {level}` else ""
end

-- the stone a beast wears: its tier, the eye of a devil, or its rank
function Piece.seal(id: string, own: any): string
	return Loot.grade(id, own).id
end

-- the letter of a rank on a stone in its colour, an eye for "devil", small stones for a tier. position = its middle, size =
-- from tip to tip
function Piece.rank(parent: Instance, id: string, size: number, position: UDim2, props: { [string]: any }?): Frame
	local all: { [string]: any } = { AnchorPoint = MIDDLE, Name = "Rank" }
	for name, value in props or {} do
		all[name] = value
	end
	local box, middle = Make.box(parent, at(0, size, 0, size), position, all), UDim2.fromScale(0.5, 0.5)
	if Tier.stone(box, id, size) then
		return box
	end
	Plate.gem(box, middle, size, C.ink)
	if id == "devil" then
		Plate.gem(box, middle, size * 0.92, Content.devil.light)
		Plate.gem(box, middle, size * 0.84, C.ink)
		Plate.gem(box, middle, size * 0.76, Content.devil.color)
		local sign = Icon.draw(box, "devil", size * 0.5, C.ink, Content.devil.color, C.ink)
		sign.AnchorPoint, sign.Position = MIDDLE, middle
		return box
	end
	local rank = Content.rank[id]
	if rank.order >= 7 then
		Plate.gem(box, middle, size * 0.92, C.goldPale)
		Plate.gem(box, middle, size * 0.84, C.ink)
	end
	Plate.gem(box, middle, size * (if rank.order >= 7 then 0.78 else 0.86), rank.color)
	Make.text(box, "number", size * (if #rank.name > 1 then 0.36 else 0.46), rank.name, Make.over(rank.color), { TextXAlignment = CENTER, ZIndex = 3 })
	return box
end

-- the picture of a piece alone, size units wide. behind = the colour under it
function Piece.sign(parent: Instance, id: string, size: number, behind: Color3): Frame
	local item = Content.lootItem[id]
	return Icon.draw(parent, "loot" .. item.shape, size, item.color, behind, item.light)
end

export type Card = { box: TextButton, count: TextLabel, on: (boolean) -> () }
-- a piece on a card, with how many there are. n = nil leaves the number out
function Piece.card(parent: Instance, id: string, n: number?, x: number, y: number, w: number, h: number, fn: (() -> ())?, wait: number?): Card
	local item = Content.lootItem[id]
	local deep = item.color:Lerp(C.ink, 0.62)
	local b = Button.bare(parent, at(0, w, 0, h), at(0, x, 0, y), fn or function() end)
	b.Name, b.Active = item.name, fn ~= nil
	local panel = Plate.panel(b, UDim2.fromScale(1, 1), UDim2.new(), deep, 2)
	panel.ClipsDescendants = true
	local edge = panel:FindFirstChildOfClass("UIStroke") :: UIStroke
	Plate.rays(panel, UDim2.fromScale(1.5, 1.5), UDim2.fromScale(-0.25, -0.3), item.color, 0.3, 7)
	local low = if n then math.clamp(h * 0.26, 15, 26) else 0
	local size = math.min(w * 0.7, (h - low) * 0.82)
	if item.trophy then
		Plate.gem(panel, UDim2.new(0.5, 0, 0, Fit.px((h - low) / 2 + 2)), size * 1.5, C.goldDeep)
		Plate.gem(panel, UDim2.new(0.5, 0, 0, Fit.px((h - low) / 2 + 2)), size * 1.36, deep)
	end
	local sign = Piece.sign(panel, id, size, deep)
	sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, UDim2.new(0.5, 0, 0, Fit.px((h - low) / 2 + 2)), 2
	local shade = Make.box(panel, UDim2.fromScale(1, 0.5), UDim2.fromScale(0, 0.5), { BackgroundColor3 = C.ink, ZIndex = 2 })
	Make.fade(shade, 90, { 0, 0, 1, 0.75 })
	local count = Page.loud(panel, "number", math.max(low, 12), if n then Fmt.number(n) else "", C.white, {
		Size = at(1, -8, 0, low), Position = at(0, 4, 1, -low - 2), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4, Name = "Count",
	})
	local seal = math.clamp(math.min(w, h) * 0.36, 17, 34)
	Piece.rank(panel, item.rank, seal, at(0, seal / 2 + 2, 0, seal / 2 + 2), { ZIndex = 4 })
	local small = math.clamp(math.min(w, h) * 0.24, 14, 20)
	Page.loud(panel, "number", small, Piece.level(item.level), C.goldPale, { Size = at(1, -7, 0, small + 2), Position = at(0, 3, 0, 3), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4, Name = "Level" })
	if wait then
		Motion.arrive(b, wait)
	end
	return {
		box = b, count = count,
		on = function(chosen: boolean)
			edge.Color = if chosen then C.gold else C.ink
			edge.Thickness = math.max(1, (if chosen then 3.4 else 2) * Fit.unit)
			b.ZIndex = if chosen then 3 else 1
		end,
	}
end

-- small pieces side by side with their numbers, the best first, and "+4" when there are more kinds than fit.
-- They go straight into a row that has a list. Returns the pieces
function Piece.row(row: Instance, list: { Heap }, most: number, size: number, order: number): { Frame }
	local cells = {}
	for i, heap in list do
		if i > most then
			Make.word(row, "number", size * 0.78, `+{#list - most}`, C.parchment, { LayoutOrder = order + i })
			break
		end
		local item = Content.lootItem[heap.id]
		local deep = item.color:Lerp(C.ink, 0.5)
		local cell = Make.box(row, at(0, 0, 0, size), nil, { LayoutOrder = order + i, AutomaticSize = Enum.AutomaticSize.X, Name = item.name })
		Make.list(cell, true, size * 0.22)
		local stone = Make.box(cell, at(0, size, 0, size), nil, { Name = "Stone" })
		Plate.gem(stone, UDim2.fromScale(0.5, 0.5), size * 1.32, item.color)
		Plate.gem(stone, UDim2.fromScale(0.5, 0.5), size * 1.14, deep)
		local sign = Piece.sign(stone, heap.id, size * 0.68, deep)
		sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, UDim2.fromScale(0.5, 0.5), 3
		Make.word(cell, "number", size * 0.78, Fmt.number(heap.n), C.white)
		table.insert(cells, cell)
	end
	return cells
end

return Piece
