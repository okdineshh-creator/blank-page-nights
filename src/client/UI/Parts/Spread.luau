--!strict
-- The open book every menu lives in: a cover, two parchment pages and index tabs down the right side.
-- Opening unfolds the pages from the middle. Changing page turns a leaf, and the cover takes the colour of the chapter.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Lighting = game:GetService("Lighting")
local Fit = require(script.Parent.Fit)
local Button = require(script.Parent.Button)
local Icon = require(script.Parent.Icon)
local Link = require(script.Parent.Link)
local Make = require(script.Parent.Make)
local Motion = require(script.Parent.Motion)
local Plate = require(script.Parent.Plate)

local C = Theme.Color
local at, px = Fit.at, Fit.px

local Spread = {}

export type Tab = { id: string, word: string, icon: string, color: Color3 }
export type Spread = {
	w: number, h: number, -- one page, in units
	roomy: boolean, -- tablets and desktops: space for more
	clear: number, -- how far Roblox's own buttons reach into the top of the left page
	color: Color3, -- of the chapter that is open
	left: Frame, right: Frame, -- what is written on the pages. New ones after every turn
	gui: ScreenGui,
	turn: (self: Spread, id: string, back: boolean?) -> (),
	mark: (self: Spread, id: string, on: boolean) -> (),
	close: (self: Spread) -> (),
}

local COVER, TAB = 8, 48

-- how big the book may be on this screen: page width and height in units
function Spread.size(): (number, number)
	local wide = math.min(Fit.w - 12, 1060) - TAB - 2 * COVER
	local high = math.min(Fit.h - 12, 610) - 2 * COVER
	return math.floor(wide / 2), math.floor(math.min(high, wide * 0.62))
end

function Spread.open(tabs: { Tab }, first: string, onTab: (string) -> (), onClose: () -> ()): Spread
	local w, h = Spread.size()
	local behind = Fit.layer("MenuBack", Theme.Layer.menu - 1, true)
	local dim = Make.new("TextButton", behind, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.ink, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Selectable = false, Name = "Dim" })
	Motion.to(dim, "quick", { BackgroundTransparency = 0.38 })
	dim.Activated:Connect(onClose)
	local blur = Make.new("BlurEffect", Lighting, { Name = "MenuBlur", Size = 0 })
	Motion.to(blur, "big", { Size = 14 })

	local gui = Fit.layer("Menu", Theme.Layer.menu)
	local book = Make.box(gui, at(0, 2 * w + 2 * COVER, 0, h + 2 * COVER), at(0.5, -TAB / 2, 0.5, 0), { AnchorPoint = Vector2.new(0.5, 0.5), Name = "Book", Active = true })
	local column = Make.box(book, at(0, TAB + 8, 1, 0), at(1, -8, 0, 0), { Name = "Tabs" })
	local cover = Plate.ink(book, UDim2.fromScale(1, 1), nil, { alpha = 1, inset = 3, gem = 9, corner = 5 })
	Make.stroke(cover, C.ink, 2)
	-- the edges of all the other pages
	for i = 1, 3 do
		Make.box(book, at(1, -2 * COVER + 6 - 2 * i, 0, 1.4), at(0, COVER - 3 + i, 1, -COVER + 4 - 1.6 * i), { BackgroundColor3 = if i % 2 == 0 then C.oldPage else C.goldDeep })
	end
	local middle = COVER + w
	local papers: { [string]: Frame } = {}
	papers.left = Plate.page(book, at(0, w, 0, h), at(0, middle, 0, COVER), "right")
	papers.left.AnchorPoint = Vector2.new(1, 0)
	papers.right = Plate.page(book, at(0, w, 0, h), at(0, middle, 0, COVER), "left")
	local spine = Make.box(book, at(0, 2, 0, h), at(0, middle, 0, COVER), { BackgroundColor3 = C.ink, BackgroundTransparency = 0.55, AnchorPoint = Vector2.new(0.5, 0), ZIndex = 3 })
	spine.Name = "Fold"

	local self: any = { w = w, h = h, gui = gui, roomy = h > 400 }
	local outside = (Fit.w - 2 * w - 2 * COVER - TAB) / 2 + COVER
	self.clear = if (Fit.h - h) / 2 < Fit.top - 8 then math.max(0, Fit.left - outside) else 0
	local function fresh()
		if self.left then
			self.left:Destroy()
			self.right:Destroy()
		end
		self.left = Make.box(book, at(0, w, 0, h), at(0, COVER, 0, COVER), { ZIndex = 4, Name = "Left" })
		self.right = Make.box(book, at(0, w, 0, h), at(0, middle, 0, COVER), { ZIndex = 4, Name = "Right" })
	end
	fresh()

	-- the leather and the thin line around both pages
	local dyed, lines = {}, {}
	for _, piece in cover:GetDescendants() do
		if piece:IsA("Frame") and piece.BackgroundColor3 == C.ink and piece.BackgroundTransparency < 1 then
			table.insert(dyed, piece)
		end
	end
	table.insert(dyed, cover)
	for _, paper in papers do
		table.insert(lines, (paper:FindFirstChild("Rule") :: Frame):FindFirstChildOfClass("UIStroke") :: UIStroke)
	end
	local function dye(color: Color3, feeling: string)
		for _, piece in dyed do
			Motion.to(piece, feeling, { BackgroundColor3 = color:Lerp(C.ink, 0.62) })
		end
		for _, line in lines do
			Motion.to(line, feeling, { Color = color:Lerp(C.ink, 0.15), Transparency = 0.25 })
		end
	end

	-- ───────────── tabs ─────────────
	local looks: { [string]: { on: Frame, off: Frame, gem: Frame, color: Color3 } } = {}
	local top = 46
	local high = math.min(58, (h + 2 * COVER - top - 6) / #tabs)
	for i, tab in tabs do
		-- Leave the visual gap inside the tab so the entire row takes a touch.
		local b = Button.bare(column, at(1, 0, 0, high), at(0, 0, 0, top + (i - 1) * high), function()
			onTab(tab.id)
		end, nil, "ui.page")
		b.Name = tab.word
		-- the chosen one is bright and comes out further, the others rest in the shade of the book
		local function look(selected: boolean): Frame
			local plate = if selected then tab.color else tab.color:Lerp(C.ink, 0.5)
			local sign = if selected then Make.over(plate) else C.parchment
			local f = Make.box(b, UDim2.new(1, if selected then 0 else -px(6), 1, -px(2)), nil, { BackgroundColor3 = plate, Name = if selected then "On" else "Off", Visible = false })
			Make.corner(f, 5)
			Make.stroke(f, C.ink, 2.2)
			Make.round(Make.box(f, at(1, -16, 0, 2), at(0, 11, 0, 2.6), { BackgroundColor3 = C.white, BackgroundTransparency = if selected then 0.45 else 0.75, Name = "Shine" }))
			local icon = Icon.draw(f, tab.icon, math.min(23, high * 0.41), sign, plate)
			icon.AnchorPoint, icon.Position = Vector2.new(0.5, 0), at(0.5, 4, 0, math.max(3, high * 0.1))
			Make.text(f, "number", math.min(17, high * 0.35), tab.word, sign, { Size = at(1, -8, 0, 17), Position = at(0, 8, 1, -18), TextXAlignment = Enum.TextXAlignment.Center })
			return f
		end
		local gem = Plate.gem(b, at(1, -7, 0, 5), 12, C.gold, { ZIndex = 5, Visible = false })
		Make.stroke(gem, C.ink, 1.6)
		looks[tab.id] = { on = look(true), off = look(false), gem = gem, color = tab.color }
	end
	local x = Button.bare(column, at(1, -5, 0, 41), at(0, 0, 0, 0), onClose, nil, "ui.close")
	x.Name = "Close"
	local face = Make.box(x, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink })
	Make.corner(face, 4)
	Make.stroke(face, C.gold, 1.4)
	local cross = Icon.draw(face, "close", 20, C.parchment, C.ink)
	cross.AnchorPoint, cross.Position = Vector2.new(0.5, 0.5), at(0.5, 4, 0.5, 0)

	local function choose(id: string)
		for name, look in looks do
			local on = name == id
			if on and not look.on.Visible then
				look.on.Position = at(0, -14, 0, 0)
				Motion.to(look.on, "normal", { Position = UDim2.new() })
			end
			look.on.Visible, look.off.Visible = on, not on
			if on and self.color ~= look.color then
				dye(look.color, if self.color then "big" else "tap")
				self.color = look.color
			end
		end
	end
	choose(first)

	-- ───────────── motion ─────────────
	local function write()
		for _, side in { self.left, self.right } do
			side.Visible = true
			local place = side.Position
			side.Position = place + at(0, 0, 0, 9)
			Motion.to(side, "normal", { Position = place })
		end
	end
	local calm = Motion.calm()
	self.left.Visible, self.right.Visible = calm, calm
	if not calm then
		Motion.pop(book, 0.9, "normal")
		for name, paper in papers do
			paper.Size = at(0, w * 0.08, 0, h)
			Motion.over(paper, if name == "left" then 0.2 else 0.12, { Size = at(0, w, 0, h) }, Enum.EasingStyle.Quint)
		end
		task.delay(0.1, write)
	end
	Link.sound("ui.open")

	-- a leaf crosses from one side to the other; the words change while it hides them
	function self.turn(_: any, id: string, back: boolean?)
		choose(id)
		if self.leaf then
			self.leaf:Destroy()
		end
		if calm then
			fresh()
			return
		end
		local from, to = if back then "left" else "right", if back then "right" else "left"
		local leaf = Plate.page(book, at(0, w, 0, h), at(0, middle, 0, COVER), if from == "right" then "left" else "right")
		self.leaf = leaf
		leaf.ZIndex = 6
		leaf.AnchorPoint = Vector2.new(if from == "right" then 0 else 1, 0)
		fresh()
		self.left.Visible, self.right.Visible = false, false
		Motion.over(leaf, 0.11, { Size = at(0, 0, 0, h) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Once(function()
			if not leaf.Parent then
				return
			end
			leaf.AnchorPoint = Vector2.new(if to == "right" then 0 else 1, 0)
			Motion.over(leaf, 0.12, { Size = at(0, w, 0, h) }, Enum.EasingStyle.Quad).Completed:Once(function()
				leaf:Destroy()
			end)
		end)
		task.delay(0.15, write)
		Link.sound("ui.turn")
	end
	function self.mark(_: any, id: string, on: boolean)
		if looks[id] then
			looks[id].gem.Visible = on
		end
	end
	function self.close(_: any)
		dim.Active = false
		Motion.to(dim, "leave", { BackgroundTransparency = 1 })
		Motion.to(blur, "leave", { Size = 0 }).Completed:Once(function()
			blur:Destroy()
			behind:Destroy()
		end)
		Link.sound("ui.close")
		if self.left then
			self.left.Visible, self.right.Visible = false, false
		end
		for _, paper in papers do
			Motion.to(paper, "leave", { Size = at(0, 0, 0, h) })
		end
		local out = Motion.to(book, "leave", { Position = at(0.5, -TAB / 2, 1.6, 0) })
		out.Completed:Once(function()
			gui:Destroy()
		end)
	end
	return self
end

return Spread
