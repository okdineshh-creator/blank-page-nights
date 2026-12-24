--!strict
-- The stone shelf at the bottom of the forge: every kind of emblem the player owns, how many are left, and the buttons
-- that light the fire. What happens to an emblem is up to the scene.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Button = require(Parts.Button)
local Drag = require(Parts.Drag)
local Emblem = require(Parts.Emblem)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)

local C = Theme.Color
local at = Fit.at
local MIDDLE = Vector2.new(0.5, 0.5)
local CENTER, RIGHT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right

local Shelf = {}

export type Place = { w: number, h: number, x: number, left: number, right: number, s: number, ledge: number }
type Cell = { count: TextLabel, worth: TextLabel, shade: Frame }
-- what the shelf writes on one kind: how many emblems are left, the pieces if there are too few for one, and its luck
export type Tag = { many: number, pieces: number, price: number, gain: string }

-- hands(id) = what a finger can do with an emblem of this kind
function Shelf.new(layer: ScreenGui, place: Place, hands: (string) -> Drag.Hands): any
	local s = place.s
	local self: any = { cells = {} :: { [string]: Cell } }
	local high = place.h - place.ledge
	local home, away = at(0, 0, 0, place.ledge), at(0, 0, 0, place.h + 10)
	local ledge = Make.box(layer, at(1, 0, 0, high), away, { ZIndex = 5, Name = "Shelf" })
	Make.box(ledge, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink, BackgroundTransparency = 0.12, Name = "Stone" })
	Make.box(ledge, at(1, 0, 0, 2), nil, { BackgroundColor3 = C.goldDeep })
	Plate.gem(ledge, at(0, place.x, 0, 1), 11, C.gold)

	-- the right end belongs to the buttons
	local goldW, manyW, gap = 172 * s, 58 * s, 8 * s
	local edge = place.w - place.right - 10 * s
	self.buttons = Make.box(ledge, at(0, goldW, 0, 62 * s), at(0, edge - goldW, 0, 8 * s), { Name = "Light" })
	self.many = Make.box(ledge, at(0, manyW, 0, 62 * s), at(0, edge - goldW - gap - manyW, 0, 8 * s), { Name = "Many" })

	-- the emblems, the best first. When there are more kinds than fit, the last place turns the shelf
	local from, to = place.left + 10 * s, edge - goldW - gap - manyW - gap
	local cell, size = 58 * s, 47 * s
	local fits = math.floor((to - from) / cell)
	local row = Make.box(ledge, at(0, to - from, 1, 0), at(0, from, 0, 0), { Name = "Emblems" })
	local leaf, ids = 1, {} :: { string }

	local function draw()
		row:ClearAllChildren()
		self.cells = {}
		local more = #ids > fits
		local each = if more then fits - 1 else fits
		local leaves = math.ceil(#ids / each)
		leaf = (leaf - 1) % math.max(1, leaves) + 1
		for i = 1, each do
			local id = ids[(leaf - 1) * each + i]
			if not id then
				break
			end
			local item = Content.lootItem[id]
			local b = Button.bare(row, at(0, cell, 0, 74 * s), at(0, (i - 1) * cell, 0, 3 * s), function() end, nil, "")
			b.Name = item.name
			local seal = Emblem.draw(b, id, size, at(0.5, 0, 0, 29 * s), nil, true)
			local shade = Make.box(seal, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink, BackgroundTransparency = 0.35, ZIndex = 6, Visible = false, Name = "Dark" })
			Make.round(shade)
			local count = Page.loud(b, "number", math.max(16, 17 * s), "", C.white, { Size = at(1, -3 * s, 0, 18 * s), Position = at(0, 0, 0, 1 * s), TextXAlignment = RIGHT, ZIndex = 4, Name = "Count" })
			local worth = Page.loud(b, "number", math.max(15, 15 * s), "", C.goldPale, { Size = at(1, 0, 0, 16 * s), Position = at(0, 0, 0, 60 * s), TextXAlignment = CENTER, ZIndex = 3, Name = "Worth" })
			Drag.on(b, hands(id))
			Motion.arrive(b, 0.03 * i)
			self.cells[id] = { count = count, worth = worth, shade = shade }
		end
		if more then
			local b = Button.bare(row, at(0, cell - 8 * s, 0, 62 * s), at(0, each * cell + 4 * s, 0, 8 * s), function()
				self:turn(1)
			end, nil, "ui.page")
			b.Name = "Next"
			Plate.ink(b, UDim2.fromScale(1, 1), nil, { inset = 3, gems = false, alpha = 0.9 })
			local sign = Icon.draw(b, "right", 22 * s, C.gold, C.ink)
			sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.5)
		end
	end

	-- too few pieces for an emblem: dark, and it says how many of how many
	local function write(one: Cell, tag: Tag)
		local enough = tag.many > 0
		one.count.Text = if enough then Fmt.number(tag.many) else `{tag.pieces}/{tag.price}`
		one.count.TextColor3 = if enough then C.white else C.textQuiet
		one.worth.Text, one.worth.TextTransparency = tag.gain, if enough then 0 else 0.5
		one.shade.Visible = not enough
	end
	local tags: ((string) -> Tag)? = nil
	local function count()
		if tags then
			for id, one in self.cells do
				write(one, tags(id))
			end
		end
	end
	function self:refresh(owned: { [string]: number }, tag: (string) -> Tag)
		local new = {}
		for i, heap in Piece.heaps(owned) do
			new[i] = heap.id
		end
		tags = tag
		if table.concat(new, " ") ~= table.concat(ids, " ") then
			ids = new
			draw()
		end
		count()
	end
	function self:turn(by: number)
		if #ids > fits then
			leaf += by
			draw()
			count()
		end
	end
	-- the middle of an emblem, or of the whole row while its leaf is not open. In pixels of the layer
	function self:spot(id: string): Vector2
		local one = self.cells[id]
		local item: GuiObject = if one then one.shade else row
		return item.AbsolutePosition + item.AbsoluteSize / 2 - layer.AbsolutePosition
	end
	function self:slide(on: boolean, seconds: number?)
		Motion.over(ledge, seconds or (if on then 0.45 else 0.2), { Position = if on then home else away }, if on then Enum.EasingStyle.Quint else Enum.EasingStyle.Quad, if on then Enum.EasingDirection.Out else Enum.EasingDirection.In)
	end
	return self
end

return Shelf
