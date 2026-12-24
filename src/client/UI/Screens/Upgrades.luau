--!strict
-- Power-ups that never end: strength, life, ink and quick mind are paid with loot, luck, bag and reach with ink.
-- Four on the left page, three on the right. Each row says what it does now, what the next level does, and the price.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Rule = require(Rules:WaitForChild("Forge"))
local Loot = require(Rules:WaitForChild("Loot"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)

local C = Theme.Color
local at = Fit.at
local MIDDLE = Vector2.new(0.5, 0.5)
local ELEMENT = Content.element

local Upgrades = {}

-- icon, colour and what it does in two or three words, so that it fits on every phone
local LOOKS: { [string]: { icon: string, color: Color3, line: string } } = {
	strength = { icon = "power", color = ELEMENT.fire.main, line = "Hit harder" },
	life = { icon = "health", color = C.danger, line = "More health" },
	ink = { icon = "ink", color = ELEMENT.ink.main, line = "More ink" },
	gain = { icon = "star", color = ELEMENT.storm.main, line = "Faster power" },
	luck = { icon = "luck", color = Content.rank.E.color, line = "Better beasts, not devils" },
	bag = { icon = "bag", color = ELEMENT.earth.main, line = "Carry more loot" },
	reach = { icon = "reach", color = ELEMENT.water.main, line = "Longer reach" },
}
local LEFT, RIGHT = { "strength", "life", "ink", "gain" }, { "luck", "bag", "reach" }

-- what a power-up does, written the way its recipe asks for
local function amount(recipe: any, value: number): string
	if recipe.unit == "x" then
		return if value >= 100 then "x" .. Fmt.number(value) else string.format("x%.2f", value)
	elseif recipe.unit == "%" then
		return `+{Fmt.percent(value)}`
	end
	return `+{Fmt.number(value)}`
end

type Row = { flash: () -> () }

local function row(page: Frame, x: number, y: number, w: number, h: number, stat: string, roomy: boolean, fn: () -> ()): Row
	local view = Link.State.view
	local recipe = Content.recipe["power." .. stat]
	local look = LOOKS[stat]
	local deep = look.color:Lerp(C.ink, 0.55)
	local panel = Plate.panel(page, at(0, w, 0, h), at(0, x, 0, y), deep)
	panel.Name = recipe.name
	panel.ClipsDescendants = true
	-- the light turns around the stone on the left
	local stone = math.min(h * 0.74, if roomy then 70 else 44)
	Motion.turn(Plate.rays(panel, at(0, w * 2, 0, w * 2), at(0, stone * 0.7 - w, 0.5, -w), look.color, 0.34, 8), 80)
	local sign = Page.sign(panel, look.icon, stone * 0.8, look.color, at(0, stone * 0.12 + (if roomy then 16 else 7), 0.5, -stone * 0.4))
	sign.ZIndex = 2
	if Motion.idle() then
		Motion.sway(sign, 1.2 + #stat * 0.07, { Rotation = 5 })
	end

	-- name, what it does, and the two numbers
	local level = Loot.level(view, recipe.id)
	local now, next_ = Rule.gain(view, recipe.id)
	local narrow = w < 430 -- phones and tablets
	local left = stone + (if not roomy then 17 elseif narrow then 28 else 40)
	local buyW = if roomy then 126 else 84
	local room = w - left - buyW - (if roomy then 22 else 11)
	local big, small = if roomy then 32 else 21, if roomy then 20 else 15
	local tall = h >= (if roomy then 104 else 60)
	local block = big + small * (if tall then 2.2 else 1.1) + 2
	local top = (h - block) / 2
	Page.loud(panel, "title", big, recipe.name, C.white, { Size = at(0, room, 0, big), Position = at(0, left, 0, top), ZIndex = 3 })
	if tall then
		Page.loud(panel, "label", small, look.line, C.parchment, { Size = at(0, room, 0, small + 2), Position = at(0, left, 0, top + big + 1), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3 })
	end
	local line = Make.box(panel, at(0, room, 0, small + 2), at(0, left, 0, top + block - small - 1), { ZIndex = 3 })
	Make.list(line, true, if narrow then 6 else 9)
	local most = recipe.most ~= nil and level >= recipe.most
	for i, words in { `Level {level}`, amount(recipe, now), if most then "" else amount(recipe, next_) } do
		if words ~= "" then
			if i == 3 then
				Icon.draw(line, "right", small * 0.8, C.goldPale, deep).LayoutOrder = i * 2
			end
			Make.outline(Make.word(line, if i == 1 then "label" else "number", small, words, if i == 3 then C.goldPale else C.white, { LayoutOrder = i * 2 + 1 }), C.ink, 1.2)
		end
	end

	-- the price is the button
	local buttonH = math.min(h - (if roomy then 26 else 12), if roomy then 72 else 46)
	local ok, why = Rule.can(view, recipe.id)
	local b: TextButton
	local size, spot = at(0, buyW, 0, buttonH), at(0, w - buyW - (if roomy then 14 else 7), 0.5, -buttonH / 2)
	if most then
		b = Button.ink(panel, "Full", size, spot, function() end, { text = if roomy then 24 else 18 })
		Button.enable(b, false)
	else
		b = Button.color(panel, "", size, spot, if ok then look.color else C.ink:Lerp(look.color, 0.24), function()
			if Rule.can(Link.State.view, recipe.id) then
				fn()
			else
				Link.call(Link.Actions, "toast", why, "plain")
			end
		end, { sound = if ok then "ui.pay" else "ui.no" })
		local face = b:FindFirstChild("Paint", true) :: Frame
		local ink = Make.over(face.BackgroundColor3)
		local text = if roomy then 25 else 18
		Make.text(face, "label", text * 0.8, "Raise", ink, { Size = at(1, 0, 0, text), Position = at(0, 0, 0.5, -text * 1.02), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 2 })
		local row = Make.box(face, at(1, 0, 0, text), at(0, 0, 0.5, 0), { ZIndex = 2 })
		Make.list(row, true, if roomy then 7 else 4, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
		local needs = Rule.needs(view, recipe.id)
		local cost, there = Rule.cost(view, recipe.id)
		if next(needs) then
			-- what will really go: better pieces stand in for missing ones. Not enough yet: how far you are
			local list = Piece.heaps(cost or needs)
			for i, heap in list do
				if i <= 2 then
					local small = if #list > 1 then text * 0.86 else text
					local back = Content.lootItem[heap.id].color:Lerp(C.ink, 0.6)
					local gem = Make.box(row, at(0, small, 0, small), nil, { LayoutOrder = i * 2 })
					Plate.gem(gem, UDim2.fromScale(0.5, 0.5), small * 1.2, back)
					local s = Piece.sign(gem, heap.id, small * 0.66, back)
					s.AnchorPoint, s.Position, s.ZIndex = MIDDLE, UDim2.fromScale(0.5, 0.5), 3
					Make.word(row, "number", small, if cost then Fmt.number(heap.n) else `{Fmt.number(there[heap.id])}/{Fmt.number(heap.n)}`, ink, { LayoutOrder = i * 2 + 1 })
				end
			end
		else
			Icon.draw(row, "ink", text * 0.86, ink, face.BackgroundColor3)
			Make.word(row, "number", text, Fmt.number(Rule.ink(view, recipe.id)), ink, { LayoutOrder = 2 })
		end
	end
	return {
		flash = function()
			Burst.sparks(sign, UDim2.fromScale(0.5, 0.5), look.color:Lerp(C.white, 0.4), { count = 12, reach = stone * 1.2, size = 8 })
			Burst.ring(sign, UDim2.fromScale(0.5, 0.5), C.goldPale, stone * 0.6, stone * 2.2, 0.4, 5)
			Motion.pop(sign, 1.35)
			Motion.beat(b, 1.06)
		end,
	}
end

-- wanted = the power-up to point at, such as "bag"
function Upgrades.build(spread: any, clean: any, api: any, wanted: string?)
	local State = Link.State
	if not State or not State.view then
		return
	end
	local inner = Clean.new()
	clean:add(function()
		inner:clean()
	end)
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local top = Page.tabs(spread.right, Page.lootTabs, "power", w, spread.color, api.open)
	local gap, headH = if roomy then 11 else 6, if roomy then 56 else 33
	local rows: { [string]: Row } = {}

	local function draw()
		inner:clean()
		local view = State.view
		local one, two = inner:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Four" })), inner:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Three" }))
		local function raise(stat: string)
			Link.call(Link.Actions, "ask", "Forge", "power." .. stat, 1, "none")
		end
		local x = if spread.clear > 0 then spread.clear + 8 else pad
		Page.title(one, "Power-ups", x, pad - 3, if roomy then 44 else 29, w)
		local rowH = (h - headH - 3 * gap) / 4
		for i, stat in LEFT do
			rows[stat] = row(one, pad, pad + headH + (i - 1) * (rowH + gap), w, rowH, stat, roomy, function()
				raise(stat)
			end)
		end
		-- where luck comes from, under the three that cost ink
		local small = if roomy then 21 else 16
		local noteH = if roomy then 60 else 42
		local tall = (h + pad - top - noteH - 3 * gap) / 3
		for i, stat in RIGHT do
			rows[stat] = row(two, pad, top + (i - 1) * (tall + gap), w, tall, stat, roomy, function()
				raise(stat)
			end)
		end
		local y = h + pad - noteH
		local mark = Page.sign(two, "luck", noteH * 0.52, Content.rank.E.color, at(0, pad + 4, 0, y + noteH * 0.24))
		mark.Name = "Luck"
		-- as many of its sources as fit in one line
		local textX, words = pad + noteH * 0.86, ""
		for _, from in view.luckFrom or {} do
			local more = (if words == "" then "" else words .. ", ") .. `{from.words} +{Fmt.percent(from.amount)}`
			if from.amount > 0 and #more * small * 0.42 < w - noteH then
				words = more
			end
		end
		Make.text(two, "number", small * 1.2, `Your luck is x{string.format("%.2f", view.luck or 1)}`, C.textOnPage, { Size = at(0, w - noteH, 0, small * 1.2), Position = at(0, textX, 0, y + noteH / 2 - small * 1.2) })
		Make.text(two, "label", small, if words ~= "" then words else "Beat enemies and raise Luck", Page.quiet, { Size = at(0, w - noteH * 0.9, 0, small + 2), Position = at(0, textX, 0, y + noteH / 2 + 1), TextTruncate = Enum.TextTruncate.AtEnd })
	end
	draw()
	if wanted then
		task.delay(0.45, function()
			if spread.right.Parent and rows[wanted] then
				rows[wanted].flash()
			end
		end)
	end
	clean:add(State.on("*", function(_, old)
		if old.ups ~= nil or old.loot ~= nil or old.ink ~= nil or old.luck ~= nil then
			local before, raised = old.ups, nil :: string?
			if before then
				for id, level in State.view.ups do
					if level > (before[id] or 0) then
						raised = string.gsub(id, "^power%.", "")
					end
				end
			end
			draw()
			if raised and rows[raised] then
				rows[raised].flash()
				Link.sound("ui.level")
			end
		end
	end))
end

return Upgrades
