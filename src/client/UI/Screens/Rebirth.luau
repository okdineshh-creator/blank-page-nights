--!strict
-- Rebirth. Left page: what doubles, what starts over, what stays, and the button you hold.
-- Right page: the gift every rebirth brings.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Theme = require(Shared:WaitForChild("Theme"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Parts = script.Parent.Parent.Parts
local Bar = require(Parts.Bar)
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
local CENTER = Enum.TextXAlignment.Center
local RIGHT = Enum.TextXAlignment.Right
local MIDDLE = Vector2.new(0.5, 0.5)
local OPENS = Config.Level.rebirth

local Rebirth = {}

-- the big stone with the number of rebirths, and light turning around it
local function stone(panel: Frame, size: number, count: number)
	local box = Make.box(panel, at(0, size, 0, size), at(0.76, 0, 0.5, 0), { AnchorPoint = MIDDLE, Name = "Stone" })
	local ring = Make.box(box, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), { AnchorPoint = MIDDLE, Name = "Ring" })
	for i = 0, 7 do
		local turn = math.rad(i * 45)
		Plate.gem(ring, UDim2.fromScale(0.5 + math.cos(turn) * 0.5, 0.5 + math.sin(turn) * 0.5), size * (if i % 2 == 0 then 0.1 else 0.06), C.gold)
	end
	if not Motion.calm() then
		Motion.spin(ring, 24, { Rotation = 360 })
	end
	Plate.gem(box, UDim2.fromScale(0.5, 0.5), size * 0.8, C.ink)
	Plate.gem(box, UDim2.fromScale(0.5, 0.5), size * 0.72, C.gold)
	local heart = Plate.gem(box, UDim2.fromScale(0.5, 0.5), size * 0.63, C.night)
	Make.blend(heart, 45, C.white, C.oldPage)
	local big = size * 0.36
	Page.loud(box, "number", big, tostring(count), C.goldPale, { TextXAlignment = CENTER, ZIndex = 4 })
	Motion.pop(box, 0.8)
end

local function left(page: Frame, spread: any, api: any)
	local view = Link.State.view
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local ready = view.canRebirth
	local buttonH = if roomy then 72 else 50
	local cellH = if roomy then 84 else 50
	local linesH = if roomy then 84 else 44
	local gap = if roomy then 16 else 8
	local tall = h - buttonH - cellH - linesH - 3 * gap

	local panel = Page.picture(page, roomy, w, tall, { deep = C.night, main = C.gold }, "Rebirth", if ready then "You are ready" else `Opens at level {OPENS}`)
	stone(panel, math.min(tall * 0.9, w * 0.42), view.rebirths)

	-- the two numbers that grow with every rebirth
	local y = pad + tall + gap
	local half = (w - 8) / 2
	local big = if roomy then 38 else 25
	for i, cell in {
		{ icon = "ink", word = "Ink", per = Config.Rebirth.inkPer }, { icon = "power", word = "Damage", per = Config.Rebirth.damagePer },
	} do
		local plate = Plate.ink(page, at(0, half, 0, cellH), at(0, pad + (i - 1) * (half + 8), 0, y), { alpha = 1, inset = 3, gem = 6, lineAlpha = 0.5 })
		local small = big * 0.62
		local top = Make.box(plate, at(1, 0, 0, small), at(0, 0, 0, cellH * 0.12))
		Make.list(top, true, 5, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
		Icon.draw(top, cell.icon, small * 0.9, C.gold, C.ink)
		Make.word(top, "label", small, cell.word, C.gold)
		local row = Make.box(plate, at(1, 0, 0, big), at(0, 0, 1, -big - cellH * 0.09))
		Make.list(row, true, 7, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
		Make.word(row, "number", big * 0.8, `x{1 + view.rebirths * cell.per}`, C.textQuiet)
		Icon.draw(row, "right", big * 0.42, C.gold, C.ink)
		Make.word(row, "number", big, `x{1 + (view.rebirths + 1) * cell.per}`, C.goldPale)
	end

	-- what goes and what stays
	y += cellH + gap
	local size = if roomy then 24 else 17
	local names = if roomy then 118 else 78
	for i, line in { { "Starts over", "Level, XP and ink" }, { "Stays yours", "Books, beasts, knights, map" } } do
		local lineY = y + (i - 1) * linesH / 2
		Make.text(page, "label", size * 0.92, line[1], C.goldDeep, { Size = at(0, names, 0, linesH / 2), Position = at(0, pad, 0, lineY) })
		Make.text(page, "number", size, line[2], C.textOnPage, { Size = at(0, w - names, 0, linesH / 2), Position = at(0, pad + names, 0, lineY), TextXAlignment = RIGHT })
	end

	local box, spot = at(0, w, 0, buttonH), at(0, pad, 0, h + pad - buttonH)
	if ready then
		Button.hold(page, "Hold to be reborn", box, spot, Config.Rebirth.hold, function()
			Link.call(Link.Actions, "rebirth")
			api.close()
		end, { text = if roomy then 32 else 23, icon = "rebirth" })
	else
		local plate = Plate.ink(page, box, spot, { alpha = 1, inset = 3, gem = 6 })
		local text = if roomy then 24 else 18
		Make.text(plate, "number", text, `Level {view.level} of {OPENS}`, C.textOnInk, { Size = at(1, 0, 0, text), Position = at(0, 0, 0, buttonH * 0.16), TextXAlignment = CENTER })
		local bar = Bar.new(plate, w - 60, if roomy then 12 else 9, at(0, 30, 1, -buttonH * 0.33), { color = C.gold, light = C.goldPale, back = C.night, border = 1.4 })
		bar:set(0, true)
		bar:set(view.level / OPENS)
	end
end

local function right(page: Frame, spread: any)
	local view = Link.State.view
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	-- your rank and the next one
	local following: any = nil
	for _, rank in Config.Ranks do
		if rank.rebirths > view.rebirths then
			following = rank
			break
		end
	end
	local size = if roomy then 42 else 29
	Page.title(page, view.rank, pad, pad - 3, size, w * 0.6)
	Make.text(page, "label", if roomy then 20 else 15, if following then `{following.name} at rebirth {following.rebirths}` else "The highest rank", C.goldDeep, { Size = at(0, w * 0.6, 0, 20), Position = at(0, pad + w * 0.4, 0, pad + size * 0.3), TextXAlignment = RIGHT })

	local perks = Config.Rebirth.perks
	local top = pad + size + (if roomy then 18 else 9)
	local gap = if roomy then 9 else 5
	local rowH = (h + pad - top - gap * (#perks - 1)) / #perks
	for i, perk in perks do
		local y = top + (i - 1) * (rowH + gap)
		local mine, coming = view.rebirths >= i, i == view.rebirths + 1
		local row = Make.box(page, at(0, w, 0, rowH), at(0, pad, 0, y), { Name = perk.name })
		if coming then
			Plate.ink(row, UDim2.fromScale(1, 1), nil, { alpha = 1, inset = 3, gem = 6 })
		elseif i > 1 and i ~= view.rebirths + 2 then
			Make.box(row, at(1, 0, 0, 1), at(0, 0, 0, -gap / 2), { BackgroundColor3 = C.goldDeep, BackgroundTransparency = 0.65 })
		end
		local mark = rowH * 0.8
		local spot = at(0, rowH * 0.56, 0.5, 0)
		Plate.gem(row, spot, mark, if coming then C.gold else C.ink)
		Plate.gem(row, spot, mark * 0.8, if mine then C.gold else if coming then C.ink else C.oldPage, { ZIndex = 2 })
		if mine then
			local sign = Icon.draw(row, "check", mark * 0.42, C.ink, C.gold)
			sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, spot, 3
		else
			Make.text(row, "number", mark * 0.44, tostring(i), if coming then C.goldPale else C.goldDeep, { Size = at(0, mark, 0, mark), Position = spot, AnchorPoint = MIDDLE, TextXAlignment = CENTER, ZIndex = 3 })
		end
		local x = rowH * 1.18
		local text = if roomy then 26 else 18
		Make.text(row, "number", text, perk.name, if coming then C.textOnInk else C.textOnPage, { Size = at(1, -x - 6, 0, text), Position = at(0, x, 0.5, -text) })
		Make.text(row, "label", text * 0.8, perk.text, if coming then C.goldPale else C.goldDeep, { Size = at(1, -x - 6, 0, text), Position = at(0, x, 0.5, 0), TextTruncate = Enum.TextTruncate.AtEnd })
		if coming then
			Page.chip(row, "Next", C.gold, at(1, if roomy then -46 else -35, 0.5, 0), if roomy then 19 else 14, if roomy then 60 else 44)
		end
	end
end

function Rebirth.build(spread: any, clean: any, api: any)
	local State = Link.State
	if not State or not State.view then
		return
	end
	local inner = Clean.new()
	clean:add(function()
		inner:clean()
	end)
	local function draw()
		inner:clean()
		left(inner:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Rebirth" })), spread, api)
		right(inner:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Gifts" })), spread)
	end
	draw()
	clean:add(State.on("*", function(_, old)
		if old.level ~= nil or old.rebirths ~= nil or old.rank ~= nil then
			draw()
		end
	end))
end

return Rebirth
