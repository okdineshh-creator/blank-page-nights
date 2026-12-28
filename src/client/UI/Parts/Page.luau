--!strict
-- Small things most pages of the book share: loud words on pictures, page names, sister links and word chips.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Developer = require(Shared:WaitForChild("Developer"))
local Theme = require(Shared:WaitForChild("Theme"))
local Burst = require(script.Parent.Burst)
local Fit = require(script.Parent.Fit)
local Button = require(script.Parent.Button)
local Icon = require(script.Parent.Icon)
local Make = require(script.Parent.Make)
local Motion = require(script.Parent.Motion)
local Plate = require(script.Parent.Plate)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local CENTER = Enum.TextXAlignment.Center

local Page = {
	pad = 18, -- space between the edge of a page and what is written on it
	quiet = C.goldDeep:Lerp(C.ink, 0.4), -- small brown words on paper, dark enough to read on a phone
	-- pages that share a tab
	lootTabs = { { id = "loot", word = "Sell" }, { id = "enhance", word = "Enhance" }, { id = "power", word = "Skills" }, { id = "forge", word = "Forge" }, { id = "pages", word = "Books" } },
	bookTabs = { { id = "book", word = "Grimoire" }, { id = "skills", word = "Spells" }, { id = "altar", word = "Altar" }, { id = "library", word = "Vessel" } },
	bondSigns = { "marked", "halfArmour", "armour", "united" }, -- the sign of each step of the bond with a beast
	teamTabs = { { id = "beasts", word = "Beasts" }, { id = "train", word = "Grind" }, { id = "allies", word = "Knights" } },
	moreTabs = { { id = "boards", word = "Leaders" }, { id = "collection", word = "Found" }, { id = "settings", word = "Settings" } },
}

type Props = { [string]: any }

-- the last chapter has one page more for the owner of the game
function Page.more(): { { id: string, word: string } }
	local list = table.clone(Page.moreTabs)
	if Developer.is(Players.LocalPlayer) then
		table.insert(list, { id = "gifts", word = "Gifts" })
	end
	return list
end

-- how many cards go in a row, so that they come out as big as they can: columns, width, height
function Page.grid(count: number, w: number, h: number, gap: number): (number, number, number)
	local columns, cw, ch = 1, 0, 0
	for n = 3, count do
		local rows = math.ceil(count / n)
		local wide, high = (w - gap * (n - 1)) / n, (h - gap * (rows - 1)) / rows
		if math.min(wide, high) > math.min(cw, ch) then
			columns, cw, ch = n, wide, high
		end
	end
	return columns, cw, ch
end

-- words with an ink edge, readable on any picture
function Page.loud(parent: Instance, kind: string, size: number, text: string, color: Color3, props: Props?): TextLabel
	local label = Make.text(parent, kind, size, text, color, props)
	Make.outline(label, C.ink, math.clamp(size * 0.075, 1.1, 3))
	return label
end

-- the big picture at the top of a left page: the colours of a magic, a name and one line under it.
-- The light behind it turns and small sparks drift up. Models put on it stay behind the words
function Page.picture(parent: Instance, roomy: boolean, w: number, h: number, magic: any, title: string, line: string): Frame
	local panel = Plate.panel(parent, at(0, w, 0, h), at(0, Page.pad, 0, Page.pad), magic.deep)
	panel.Name = "Picture"
	panel.ClipsDescendants = true
	Motion.turn(Plate.rays(panel, UDim2.fromScale(1.4, 1.6), UDim2.fromScale(-0.2, -0.42), magic.main, 0.36, 7), 70)
	Burst.motes(panel, magic.light, 7)
	local shade = Make.box(panel, UDim2.fromScale(1, 0.5), UDim2.fromScale(0, 0.5), { BackgroundColor3 = C.ink, ZIndex = 2 })
	Make.fade(shade, 90, { 0, 0, 1, 0.8 })
	local letters = math.min(if roomy then 54 else 35, (w - 24) / math.max(1, #title) / 0.43)
	Page.loud(panel, "title", letters, title, C.white, { Size = at(1, -20, 0, letters), Position = at(0, 11, 1, -letters - (if roomy then 31 else 23)), ZIndex = 3, Name = "Title" })
	Page.loud(panel, "label", if roomy then 21 else 16, line, C.goldPale, { Size = at(1, -20, 0, 24), Position = at(0, 12, 1, if roomy then -33 else -26), ZIndex = 3, Name = "Line" })
	return panel
end

-- how rare something is, always as a word too, in the top right corner of a picture
function Page.rarity(panel: Instance, id: string, roomy: boolean)
	local rarity = (Theme.Rarity :: any)[id]
	local size = if roomy then 21 else 16
	local wide = #rarity.name * size * 0.42 + size * 0.7
	Page.chip(panel, rarity.name, rarity.color, at(1, -wide / 2 - size, 0, size * 1.1), size, wide, { ZIndex = 3 })
end

-- stars and what something is worth to you, under the rarity in the right corner of a picture. from = where it starts
function Page.worth(panel: Instance, roomy: boolean, star: number, most: number, number: string, words: string, yours: boolean, from: number?)
	local size, top = if roomy then 15 else 11, from or (if roomy then 58 else 41)
	Page.stars(panel, star, most, at(1, -size * 1.25 * most - (if roomy then 14 else 10), 0, top), size)
	local big, right = if roomy then 32 else 22, Enum.TextXAlignment.Right
	Page.loud(panel, "number", big, number, if yours then C.goldPale else C.parchment, { Size = at(0, 120, 0, big), Position = at(1, -132, 0, top + size), TextXAlignment = right, ZIndex = 3 })
	Page.loud(panel, "label", big * 0.68, words, C.parchment, { Size = at(0, 120, 0, big * 0.7), Position = at(1, -132, 0, top + size + big), TextXAlignment = right, ZIndex = 3 })
end

-- a word on a small ink blade, for Hard, Rare, Yours. position = its middle
function Page.chip(parent: Instance, word: string, color: Color3, position: UDim2, size: number, width: number?, props: Props?): (Frame, TextLabel)
	local blade = Plate.blade(parent, width or (#word * size * 0.42 + size * 0.7), size * 1.36, position, color, props)
	blade.Name = "Chip"
	return blade, Make.text(blade, "number", size, word, color, { TextXAlignment = CENTER, ZIndex = 3 })
end

-- a word on a coloured ribbon that starts at x, for rows that belong to a rarity or a magic. It slides in after wait seconds
function Page.ribbon(parent: Instance, word: string, color: Color3, x: number, middle: number, size: number, width: number, wait: number?)
	local tip = size * 0.75
	local home = at(0, x + width / 2, 0, middle)
	local blade = Plate.blade(parent, width - 2 * tip, size * 1.5, home, C.ink, { Name = "Ribbon" }, color)
	Make.text(blade, "number", size, word, Make.over(color), { TextXAlignment = CENTER, ZIndex = 3 })
	if wait and not Motion.calm() then
		blade.Position = home - at(0, 26, 0, 0)
		Motion.over(blade, 0.3, { Position = home }, Enum.EasingStyle.Back, nil, wait)
	end
end

export type Tab = { id: string, word: string }
-- a row of words across the top of a page, the chosen one on a ribbon in the colour of the chapter. Returns where the space below starts
function Page.tabs(parent: Instance, list: { Tab }, current: string, width: number, color: Color3, fn: (string) -> ()): number
	local each, size = width / #list, if width > 340 then 24 else 18
	if #list > 3 then
		size *= if #list > 4 then 0.88 else 0.94 -- all of them have to fit
	end
	for i, tab in list do
		local on = tab.id == current
		local b = Button.bare(parent, at(0, each, 0, math.max(40, size + 22)), at(0, Page.pad + (i - 1) * each, 0, if size > 20 then 10 else 6), function()
			if not on then
				fn(tab.id)
			end
		end, nil, "ui.page")
		b.Name = tab.word
		if on then
			local ribbon = Plate.blade(b, each - size * (if #list > 4 then 0.8 elseif #list > 3 then 1.35 else 1.7), size * 1.5, UDim2.fromScale(0.5, 0.5), C.ink, nil, color)
			Motion.pop(ribbon, 0.8)
		end
		Make.text(b, "number", size, tab.word, if on then Make.over(color) else Page.quiet, { TextXAlignment = CENTER, ZIndex = 3 })
	end
	return if size > 20 then 66 else 50
end

-- a sign on a coloured stone, size units wide
function Page.sign(parent: Instance, icon: string, size: number, color: Color3, position: UDim2?): Frame
	local box, middle = Make.box(parent, at(0, size, 0, size), position, { Name = "Sign" }), UDim2.fromScale(0.5, 0.5)
	Plate.gem(box, middle, size * 1.26, C.ink)
	Plate.gem(box, middle, size * 1.08, color, { ZIndex = 2 })
	local sign = Icon.draw(box, icon, size * 0.56, Make.over(color), color)
	sign.AnchorPoint, sign.Position, sign.ZIndex = Vector2.new(0.5, 0.5), middle, 3
	return box
end

-- opens the full list of chances. Sits at the right edge of a page
function Page.details(parent: Instance, roomy: boolean, color: Color3, middle: number, w: number, fn: () -> ())
	local wide, high = if roomy then 124 else 86, if roomy then 46 else 42
	Button.color(parent, "Details", at(0, wide, 0, high), at(0, Page.pad + w - wide, 0, middle - high / 2), color, fn, { text = if roomy then 23 else 18, sound = "ui.page" })
end

-- the name of a page
function Page.title(parent: Instance, words: string, x: number, y: number, size: number, width: number): TextLabel
	return Make.text(parent, "title", size, words, C.textOnPage, { Size = at(0, width, 0, size), Position = at(0, x, 0, y) })
end

-- "< Level 2 >": the name of what lies open, with an arrow to the one before and the one after. step(-1 or 1)
function Page.turner(parent: Instance, words: string, x: number, y: number, width: number, size: number, color: Color3, back: boolean, on: boolean, step: (number) -> ())
	local sides: { string } = if back or on then { "left", "right" } else {} -- a single leaf needs no arrows
	for i, side in sides do
		local b = Button.color(parent, "", at(0, size, 0, size), at(0, if i == 1 then x else x + width - size, 0, y), color, function()
			step(if i == 1 then -1 else 1)
		end, { sound = "ui.page" })
		b.Name = side
		local sign = Icon.draw(b:FindFirstChild("Paint", true) :: Frame, side, size * 0.42, Make.over(color), color)
		sign.AnchorPoint, sign.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
		Button.enable(b, if i == 1 then back else on)
	end
	local text = math.min(size * 0.72, (width - 2 * size - 10) / (#words * 0.46))
	Make.text(parent, "title", text, words, C.textOnPage, { Size = at(0, width, 0, size), Position = at(0, x, 0, y), TextXAlignment = CENTER })
end

-- a small quiet label above a number or a row
function Page.label(parent: Instance, words: string, x: number, y: number, width: number, props: Props?): TextLabel
	local all: Props = { Size = at(0, width, 0, 17), Position = at(0, x, 0, y) }
	for name, value in props or {} do
		all[name] = value
	end
	return Make.text(parent, "label", 16, words, Page.quiet, all)
end

-- small diamonds for stars, the first few filled. Returns a function that shows another number
function Page.stars(parent: Instance, count: number, most: number, position: UDim2, size: number, color: Color3?): (number) -> ()
	local gems = {}
	for i = 1, most do
		local place = position + UDim2.fromOffset(px((i - 0.5) * size * 1.25), 0)
		local rim = Plate.gem(parent, place, size, C.ink, { ZIndex = 5 })
		gems[i] = Plate.gem(rim, UDim2.fromScale(0.5, 0.5), size * 0.66, color or C.gold, { Rotation = 0, ZIndex = 6 })
	end
	local function show(n: number)
		for i, gem in gems do
			gem.BackgroundColor3 = if i <= n then color or C.gold else C.night
		end
	end
	show(count)
	return show
end

return Page
