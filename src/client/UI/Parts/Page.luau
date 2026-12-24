--!strict
-- Small things most pages of the book share: loud words on pictures, page names, sister links and word chips.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Fit = require(script.Parent.Fit)
local Button = require(script.Parent.Button)
local Make = require(script.Parent.Make)
local Plate = require(script.Parent.Plate)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local CENTER = Enum.TextXAlignment.Center

local Page = { pad = 18 } -- space between the edge of a page and what is written on it

type Props = { [string]: any }

-- words with an ink edge, readable on any picture
function Page.loud(parent: Instance, kind: string, size: number, text: string, color: Color3, props: Props?): TextLabel
	local label = Make.text(parent, kind, size, text, color, props)
	Make.outline(label, C.ink, math.clamp(size * 0.075, 1.1, 3))
	return label
end

-- a word on a small ink blade, for Hard, Rare, Yours. position = its middle
function Page.chip(parent: Instance, word: string, color: Color3, position: UDim2, size: number, width: number?, props: Props?): (Frame, TextLabel)
	local blade = Plate.blade(parent, width or (#word * size * 0.42 + size * 0.7), size * 1.36, position, color, props)
	blade.Name = "Chip"
	return blade, Make.text(blade, "number", size, word, color, { TextXAlignment = CENTER, ZIndex = 3 })
end

export type Sister = { page: string, word: string }
-- links between the pages that share a tab, across the top of a page. Returns the height they take
function Page.sisters(parent: Instance, api: any, list: { Sister }, current: string, width: number): number
	local high, each = 28, width / #list
	for i, item in list do
		local on = item.page == current
		local b = Button.bare(parent, at(0, each, 0, 40), at(0, Page.pad + (i - 1) * each, 0, 5), function()
			api.open(item.page)
		end, nil, "ui.page")
		b.Name = item.word
		if on then
			Plate.blade(b, each - high, high - 3, UDim2.fromScale(0.5, 0.5), C.gold)
		end
		Make.text(b, "number", 17, item.word, if on then C.parchment else C.goldDeep, { TextXAlignment = CENTER, ZIndex = 3 })
	end
	return 48
end

-- the name of a page
function Page.title(parent: Instance, words: string, x: number, y: number, size: number, width: number): TextLabel
	return Make.text(parent, "title", size, words, C.textOnPage, { Size = at(0, width, 0, size), Position = at(0, x, 0, y) })
end

-- a small quiet label above a number or a row
function Page.label(parent: Instance, words: string, x: number, y: number, width: number, props: Props?): TextLabel
	local all: Props = { Size = at(0, width, 0, 17), Position = at(0, x, 0, y) }
	for name, value in props or {} do
		all[name] = value
	end
	return Make.text(parent, "label", 15, words, C.goldDeep, all)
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
