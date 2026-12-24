--!strict
-- The four spells of your grimoire. Skills are learned here and every spell is raised with ink, without an end.
-- What a spell learned stays when you change books: the next book casts its own spell in the same place, just as strong.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Skills = require(Shared:WaitForChild("Rules"):WaitForChild("Skills"))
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
local Plate = require(Parts.Plate)

local C = Theme.Color
local at = Fit.at
local MIDDLE = Vector2.new(0.5, 0.5)

local Spells = {}

local WORDS = { basic = "Casts itself", skill1 = "First skill", skill2 = "Second skill", burst = "Your big one" }

local function times(value: number): string
	return if value >= 100 then "x" .. Fmt.number(value) else string.format("x%.2f", value)
end

type Cell = { flash: () -> () }

-- one spell on its own panel: the drawing of what it does, its rank and the button that raises it
local function cell(page: Frame, y: number, w: number, h: number, index: number, roomy: boolean, fn: (string) -> ()): Cell
	local view = Link.State.view
	local slot = Skills.slots[index]
	local book = Content.book[view.book]
	local magic = Content.element[book.element]
	local spell = (Content.spellsOf(view.book) :: any)[slot]
	local rank, price = Skills.rank(view, slot), Skills.price(view, slot)
	local known = rank > 0
	local main = if slot == "burst" then C.gold else magic.main
	local deep = if known then magic.deep:Lerp(magic.main, 0.06 * index) else C.night
	local panel = Plate.panel(page, at(0, w, 0, h), at(0, Page.pad, 0, y), deep)
	panel.Name = spell.name
	panel.ClipsDescendants = true
	local stone = h * 0.46
	local middle = at(0, stone * 0.62 + (if roomy then 14 else 7), 0, h * 0.355)
	local rays = Plate.rays(panel, at(0, w * 2, 0, w * 2), middle - at(0, w, 0, w), main, if known then 0.32 else 0.1, 8)
	Motion.turn(rays, 80)

	-- the spell casts itself again and again, one after the other
	local sign = Make.box(panel, at(0, stone, 0, stone), middle, { AnchorPoint = MIDDLE, Name = "Spell", ZIndex = 3 })
	Plate.gem(sign, UDim2.fromScale(0.5, 0.5), stone * 1.16, C.ink)
	Plate.gem(sign, UDim2.fromScale(0.5, 0.5), stone * 1.02, if known then main else C.ink:Lerp(C.goldDeep, 0.4), { ZIndex = 2 })
	local drawn = Icon.draw(sign, if known then Icon.ofAttack(spell) else "lock", stone * 0.58, if known then Make.over(main) else C.parchment, main, magic.light)
	drawn.AnchorPoint, drawn.Position, drawn.ZIndex = MIDDLE, UDim2.fromScale(0.5, 0.5), 3
	if known then
		Burst.motes(panel, magic.light, 4)
		if Motion.idle() then
			local waited = 2.4 - index * 0.6
			Motion.each(sign, function(dt)
				waited += dt
				if waited > 2.8 then
					waited = 0
					Motion.pop(drawn, 1.35)
					Burst.ring(panel, middle, magic.light, stone * 0.9, stone * 2.3, 0.6, 2)
				end
			end)
		end
	end

	-- its name and how often it comes
	local big, small = if roomy then 44 else 27, if roomy then 23 else 17
	local left = stone * 1.24 + (if roomy then 30 else 15)
	local room = w - left - 8
	local top = h * 0.355 - (big + small) / 2 - 2
	Page.loud(panel, "title", math.min(big, room / math.max(1, #spell.name) / 0.42), spell.name, C.white, { Size = at(0, room, 0, big), Position = at(0, left, 0, top), ZIndex = 3 })
	Page.loud(panel, "label", small, `{(WORDS :: any)[slot]}, every {spell.cooldown} s`, C.parchment, { Size = at(0, room, 0, small + 2), Position = at(0, left, 0, top + big + 1), ZIndex = 3 })

	-- what it does now, what the next rank brings, and the price
	local rowH = if roomy then 66 else 42
	local rowY = h - rowH - (if roomy then 14 else 8)
	local shade = Make.box(panel, UDim2.fromScale(1, 0.55), UDim2.fromScale(0, 0.45), { BackgroundColor3 = C.ink, ZIndex = 2 })
	Make.fade(shade, 90, { 0, 0, 1, 0.55 })
	local buyW = if roomy then 170 else 116
	local x = if roomy then 20 else 11
	local text = if roomy then 27 else 20
	if known then
		Page.loud(panel, "label", small, `Rank {rank}`, C.goldPale, { Size = at(0, 120, 0, small), Position = at(0, x, 0, rowY + rowH / 2 - small - 1), ZIndex = 3 })
		local line = Make.box(panel, at(0, w - buyW - x, 0, text), at(0, x, 0, rowY + rowH / 2 + 1), { ZIndex = 3 })
		Make.list(line, true, 7)
		Make.outline(Make.word(line, "number", text, times(Skills.gain(slot, rank)), C.white, { LayoutOrder = 1 }), C.ink, 1.4)
		Icon.draw(line, "right", text * 0.72, C.goldPale, deep).LayoutOrder = 2
		Make.outline(Make.word(line, "number", text, times(Skills.gain(slot, rank + 1)), C.goldPale, { LayoutOrder = 3 }), C.ink, 1.4)
	else
		Page.loud(panel, "number", text, "A new button for you", C.white, { Size = at(0, w - buyW - x - 14, 0, text), Position = at(0, x, 0, rowY + rowH / 2 - text / 2), ZIndex = 3, TextTruncate = Enum.TextTruncate.AtEnd })
	end
	local enough = view.ink >= price
	local color = if not enough then C.ink:Lerp(main, 0.24) elseif known then main:Lerp(C.ink, if slot == "burst" then 0.12 else 0) else C.gold
	local size, spot = at(0, buyW, 0, rowH), at(0, w - buyW - (if roomy then 14 else 8), 0, rowY)
	local function press()
		if Link.State.view.ink >= price then
			fn(slot)
		else
			Link.call(Link.Actions, "toast", "Not enough ink", "plain")
		end
	end
	local b = if enough and not known then Button.gold(panel, "", size, spot, press, { sound = "ui.pay" }) else Button.color(panel, "", size, spot, color, press, { sound = if enough then "ui.pay" else "ui.no" })
	b.ZIndex = 4
	Button.lines(b, if known then "Raise" else "Learn", Fmt.number(price), if roomy then 28 else 20, { subIcon = "ink" })
	return {
		flash = function()
			Burst.sparks(sign, UDim2.fromScale(0.5, 0.5), magic.light, { count = 16, reach = stone * 1.5, size = 9 })
			Burst.ring(panel, middle, C.goldPale, stone, stone * 3.6, 0.5, 5)
			Motion.pop(sign, 1.3)
			Motion.beat(b, 1.06)
		end,
	}
end

function Spells.build(spread: any, clean: any, api: any)
	local State = Link.State
	if not State or not State.view or not Content.book[State.view.book] then
		return
	end
	local inner = Clean.new()
	clean:add(function()
		inner:clean()
	end)
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local top = Page.tabs(spread.right, Page.bookTabs, "skills", w, spread.color, api.open)
	local gap, headH = if roomy then 12 else 7, if roomy then 56 else 33
	local cells: { [string]: Cell } = {}
	local function draw()
		inner:clean()
		local pages = { inner:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "One" })), inner:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Two" })) }
		local x = if spread.clear > 0 then spread.clear + 8 else pad
		Page.title(pages[1], "Your spells", x, pad - 3, if roomy then 44 else 29, w)
		local starts = { pad + headH, top }
		for i, slot in Skills.slots do
			local side = (i - 1) // 2 + 1
			local tall = (h + pad - starts[side] - gap) / 2
			cells[slot] = cell(pages[side], starts[side] + (i - 1) % 2 * (tall + gap), w, tall, i, roomy, function(which: string)
				Link.call(Link.Actions, "skill", which)
			end)
		end
	end
	draw()
	clean:add(State.on("*", function(_, old)
		if old.skills ~= nil or old.ink ~= nil or old.book ~= nil then
			local raised: string? = nil
			if old.skills then
				for _, slot in Skills.slots do
					if Skills.rank(State.view, slot) > (old.skills[slot] or 0) then
						raised = slot
					end
				end
			end
			draw()
			if raised then
				cells[raised].flash()
				Link.sound(if (old.skills[raised] or 0) == 0 then "ui.unlock" else "ui.level")
			end
		end
	end))
end

return Spells
