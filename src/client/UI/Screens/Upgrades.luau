--!strict
-- The skill shop. Two big skills on each page: what you have, what the next level gives, and the price on the button.
-- Strength, luck, bag and drops come first, the other four are behind More. They never run out of levels.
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
local Buy = require(Parts.Buy)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Plate = require(Parts.Plate)

local C = Theme.Color
local at = Fit.at
local ELEMENT = Content.element

local Upgrades = {}

local LOOKS: { [string]: { icon: string, color: Color3, line: string } } = {
	strength = { icon = "damage", color = ELEMENT.fire.main, line = "Hit harder" },
	luck = { icon = "luck", color = Content.rank.E.color, line = "Better beasts, not devils" },
	bag = { icon = "bag", color = ELEMENT.earth.main, line = "Carry more loot" },
	drops = { icon = "chest", color = ELEMENT.glass.main, line = "More loot falls" },
	life = { icon = "health", color = C.danger, line = "More health" },
	ink = { icon = "ink", color = ELEMENT.ink.main, line = "More ink" },
	gain = { icon = "star", color = ELEMENT.storm.main, line = "Faster power" },
	reach = { icon = "reach", color = ELEMENT.water.main, line = "Longer reach" },
}
local LEAVES = { { "strength", "luck", "bag", "drops" }, { "life", "ink", "gain", "reach" } }

-- what a skill does, written the way its recipe asks for
local function amount(recipe: any, value: number): string
	if recipe.unit == "x" then
		return if value >= 100 then "x" .. Fmt.number(value) else string.format("x%.2f", value)
	elseif recipe.unit == "%" then
		return `+{Fmt.percent(value)}`
	end
	return `+{Fmt.number(value)}`
end

type Card = { flash: () -> () }

local function card(page: Frame, x: number, y: number, w: number, h: number, stat: string, roomy: boolean, fn: () -> ()): Card
	local view = Link.State.view
	local recipe = Content.recipe["power." .. stat]
	local look = LOOKS[stat]
	local deep = look.color:Lerp(C.ink, 0.55)
	local panel = Plate.panel(page, at(0, w, 0, h), at(0, x, 0, y), deep)
	panel.Name = recipe.name
	panel.ClipsDescendants = true
	local edge, buyH = if roomy then 20 else 9, if roomy then 64 else 42
	local above = h - buyH - edge
	-- the light turns around the stone on the left
	local stone = above * (if roomy then 0.62 else 0.7)
	Motion.turn(Plate.rays(panel, at(0, w * 2, 0, w * 2), at(0, stone * 0.8 - w, 0, above / 2 - w), look.color, 0.34, 8), 80)
	local sign = Page.sign(panel, look.icon, stone, look.color, at(0, edge * 1.6, 0, (above - stone) / 2))
	sign.ZIndex = 2
	if Motion.idle() then
		Motion.sway(sign, 1.2 + #stat * 0.07, { Rotation = 5 })
	end

	-- its name, and the two numbers as large as they get
	local level = Loot.level(view, recipe.id)
	local now, next_ = Rule.gain(view, recipe.id)
	local most = recipe.most ~= nil and level >= recipe.most
	local left = stone + edge * 3.4
	local room = w - left - edge
	local words = { amount(recipe, now), if most then "" else amount(recipe, next_) }
	local name, small = if roomy then 40 else 25, if roomy then 22 else 16
	local huge = math.min(if roomy then 66 else 38, room / ((#words[1] + #words[2]) * 0.5 + 1.1))
	local top = (above - name - huge - (if roomy then small + 8 else 0)) / 2
	Page.loud(panel, "title", name, recipe.name, C.white, { Size = at(0, room, 0, name), Position = at(0, left, 0, top), ZIndex = 3 })
	Page.loud(panel, "label", small, `Level {level}`, C.parchment, { Size = at(0, room, 0, name), Position = at(0, left, 0, top), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3 })
	local line = Make.box(panel, at(0, room, 0, huge), at(0, left, 0, top + name + 1), { ZIndex = 3, Name = "Numbers" })
	Make.list(line, true, huge * 0.2)
	Make.outline(Make.word(line, "number", huge, words[1], C.white, { LayoutOrder = 1 }), C.ink, 1.8)
	if words[2] ~= "" then
		Icon.draw(line, "right", huge * 0.6, C.goldPale, deep).LayoutOrder = 2
		Make.outline(Make.word(line, "number", huge, words[2], C.gold, { LayoutOrder = 3 }), C.ink, 1.8)
	end
	if roomy then
		Page.loud(panel, "label", small, look.line, C.parchment, { Size = at(0, room, 0, small + 2), Position = at(0, left, 0, top + name + huge + 6), ZIndex = 3 })
	end

	local size, spot = at(0, w - edge * 2, 0, buyH), at(0, edge, 0, above)
	local b: TextButton
	if most then
		b = Button.ink(panel, "Full", size, spot, function() end, { text = if roomy then 28 else 21 })
		Button.enable(b, false)
	else
		local ok, why = Rule.can(view, recipe.id)
		local needs = Rule.needs(view, recipe.id)
		local cost, there = Rule.cost(view, recipe.id)
		b = Buy.button(panel, "Raise", size, spot, look.color, {
			ok = ok, why = why, loot = if next(needs) then cost or needs else nil, there = there, ink = Rule.ink(view, recipe.id),
		}, fn, { text = if roomy then 32 else 24, wide = true })
	end
	return {
		flash = function()
			Burst.sparks(sign, UDim2.fromScale(0.5, 0.5), look.color:Lerp(C.white, 0.4), { count = 14, reach = stone * 1.3, size = 9 })
			Burst.ring(sign, UDim2.fromScale(0.5, 0.5), C.goldPale, stone * 0.6, stone * 2.4, 0.4, 5)
			Motion.pop(sign, 1.35)
			Motion.beat(line, 1.12)
			Motion.beat(b, 1.06)
		end,
	}
end

-- wanted = the skill to point at, such as "bag"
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
	local gap, head = if roomy then 14 else 7, if roomy then 58 else 40
	local leaf = if wanted and table.find(LEAVES[2], wanted) then 2 else 1
	local cards: { [string]: Card } = {}

	local function draw(turned: boolean?)
		inner:clean()
		table.clear(cards)
		local one, two = inner:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "One" })), inner:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Two" }))
		local x = if spread.clear > 0 then spread.clear + 8 else pad
		local moreW, moreH = if roomy then 130 else 92, if roomy then 48 else 40
		if pad + w - moreW - x > 74 then -- a small phone has no room for it beside Roblox's own buttons
			Page.title(one, "Skills", x, pad - 3, if roomy then 44 else 30, w)
		end
		Button.color(one, if leaf == 1 then "More" else "Back", at(0, moreW, 0, moreH), at(0, pad + w - moreW, 0, pad - 6), spread.color, function()
			leaf = 3 - leaf
			draw(true)
		end, { text = if roomy then 24 else 19, icon = if leaf == 1 then "right" else "left", sound = "ui.page" }).Name = "Leaf"
		for i, stat in LEAVES[leaf] do
			local right = i > 2
			local from = if right then top else pad + head
			local tall = (h + pad - from - gap) / 2
			cards[stat] = card(if right then two else one, pad, from + (i - 1) % 2 * (tall + gap), w, tall, stat, roomy, function()
				Link.call(Link.Actions, "ask", "Forge", "power." .. stat, 1, "none")
			end)
			if turned then
				Motion.arrive((if right then two else one):FindFirstChild(Content.recipe["power." .. stat].name) :: Frame, 0.04 * i)
			end
		end
	end
	draw()
	if wanted then
		task.delay(0.45, function()
			if spread.right.Parent and cards[wanted] then
				cards[wanted].flash()
			end
		end)
	end
	clean:add(State.on("*", function(_, old)
		if old.ups == nil and old.loot == nil and old.ink == nil and old.luck == nil then
			return
		end
		local raised = nil :: string?
		for id, level in State.view.ups do
			if old.ups and level > (old.ups[id] or 0) then
				raised = string.gsub(id, "^power%.", "")
			end
		end
		draw()
		if raised and cards[raised] then
			cards[raised].flash()
			Link.sound("ui.level")
		end
	end))
end

return Upgrades
