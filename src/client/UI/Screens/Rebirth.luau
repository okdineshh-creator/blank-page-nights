--!strict
-- Rebirth. Left page: what grows, the little that starts over, and the button you hold. Right page: the Lost Chapters,
-- a new way to play every fifth rebirth, and the gift that every single one brings.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Boosts = require(Rules:WaitForChild("Boosts"))
local Chapters = require(Rules:WaitForChild("Chapters"))
local Luck = require(Rules:WaitForChild("Luck"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Bar = require(Parts.Bar)
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Chapter = require(Parts.Chapter)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Plate = require(Parts.Plate)
local Price = require(Parts.Price)

local C, E = Theme.Color, Content.element
local at = Fit.at
local CENTER = Enum.TextXAlignment.Center
local RIGHT = Enum.TextXAlignment.Right
local MIDDLE = Vector2.new(0.5, 0.5)
local SHOWN = 6 -- chapters side by side
local STEP = Config.Level.rebirth -- levels for one rebirth

local Rebirth = {}

local chosen: number? = nil -- the chapter you look at, by its place in the list

-- ───────────── left page ─────────────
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

-- the pass that keeps the power through every rebirth, for the players who can buy it
local function keeper(view: any): any?
	for _, item in Content.shop :: { any } do
		if item.id == "keepPower" and view.sale and view.sale.keepPower and not (view.owned and view.owned.keepPower) then
			return item
		end
	end
	return nil
end

-- the power is what starts over. Beside it the way to keep it: one tap shows exactly what that is
local function startsOver(page: Frame, y: number, w: number, h: number, size: number, words: string, item: any, api: any)
	local pad = Page.pad
	Page.sign(page, "power", h * 0.62, C.danger, at(0, pad + h * 0.12, 0, y + h * 0.19))
	Make.text(page, "label", size * 0.92, "Power starts over", Page.quiet, { Size = at(0, w, 0, size), Position = at(0, pad + h, 0, y + h / 2 - size - 1) })
	Make.text(page, "number", size, words, C.textOnPage, { Size = at(0, w, 0, size), Position = at(0, pad + h, 0, y + h / 2 + 1) })
	local wide = w * 0.44
	local b = Button.color(page, "Keep it", at(0, wide, 0, h), at(0, pad + w - wide, 0, y), E.glass.main, function()
		api.open("shop", item.id)
	end, { text = size * 1.12, sound = "ui.page" })
	b.Name = "Keep"
	local label = b:FindFirstChild("Words", true) :: TextLabel
	Price.of(item, function(robux)
		if label.Parent then
			label.Text = `Keep it  {Price.word(robux)}`
		end
	end)
end

type Grow = { icon: string, word: string, from: string, to: string, color: Color3 }
-- one number that grows: what it is now and what it will be
local function grow(page: Frame, x: number, y: number, w: number, h: number, big: number, one: Grow)
	local plate = Plate.ink(page, at(0, w, 0, h), at(0, x, 0, y), { alpha = 1, inset = 3, gem = 6, lineAlpha = 0.5, color = one.color:Lerp(C.ink, 0.6) })
	local small = big * 0.62
	local top = Make.box(plate, at(1, 0, 0, small), at(0, 0, 0, h * 0.12))
	Make.list(top, true, 5, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	Icon.draw(top, one.icon, small * 0.9, C.gold, C.ink)
	Make.word(top, "label", small, one.word, C.gold)
	local row = Make.box(plate, at(1, 0, 0, big), at(0, 0, 1, -big - h * 0.09))
	Make.list(row, true, 6, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	if one.from ~= "" then
		Make.word(row, "number", big * 0.8, one.from, C.textQuiet)
		Icon.draw(row, "right", big * 0.42, C.gold, C.ink)
	end
	Make.word(row, "number", big, one.to, C.goldPale)
end

local function left(page: Frame, spread: any, api: any)
	local view = Link.State.view
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local ready, goal = view.canRebirth, view.rebirthAt
	local buttonH, cellH, lineH = if roomy then 72 else 50, if roomy then 84 else 50, if roomy then 34 else 20
	local gap = if roomy then 16 else 8
	local offer = keeper(view)
	local kept = view.owned ~= nil and view.owned.keepPower == true
	local offerH, count = if offer then (if roomy then 62 else 42) else 0, if offer or kept then 2 else 3
	local tall = h - buttonH - cellH - offerH - count * lineH - 3 * gap

	local panel = Page.picture(page, roomy, w, tall, E.storm, "Rebirth", if ready then "You are ready" else `Opens at level {goal}`)
	stone(panel, math.min(tall * 0.9, w * 0.42), view.rebirths)

	-- the numbers that grow, and the chapter this very rebirth would open
	local y = pad + tall + gap
	local cells: { Grow } = {}
	for _, one in { { icon = "ink", word = "Ink", per = Config.Rebirth.inkPer }, { icon = "damage", word = "Damage", per = Config.Rebirth.damagePer } } do
		table.insert(cells, { icon = one.icon, word = one.word, from = `x{1 + view.rebirths * one.per}`, to = `x{1 + (view.rebirths + 1) * one.per}`, color = spread.color })
	end
	local coming = Chapters.next(view)
	if coming.at == view.rebirths + 1 then
		local look = Chapter.look(coming.id)
		table.insert(cells, { icon = look.icon, word = coming.name, from = "", to = `Power x{coming.times}`, color = look.magic.main })
	end
	local each = (w - 8 * (#cells - 1)) / #cells
	for i, one in cells do
		grow(page, pad + (i - 1) * (each + 8), y, each, cellH, if roomy then 38 elseif #cells > 2 then 20 else 25, one)
	end

	-- what goes, what stays, and what comes with it
	y += cellH + gap
	local again = Config.Power.base * (if Boosts.perk(view, "headStart") then Config.Rebirth.headStart else 1)
	local luck = Luck.reborn(view.rebirths + 1)
	local size, names = if roomy then 24 else 17, if roomy then 118 else 78
	local lines: { { any } } = {
		{ "Stays yours", if kept then "Everything, your power too" else "Everything else", C.easy }, { "Comes with it", if luck >= 100 then "1 Ultra Luck" else `{luck}% of an Ultra Luck`, C.gold },
	}
	if offer then
		startsOver(page, y - gap / 2, w, offerH, size, `{Fmt.number(view.power)} to {Fmt.number(again)}`, offer, api)
		y += offerH
	elseif not kept then
		table.insert(lines, 1, { "Starts over", `Power, {Fmt.number(view.power)} to {Fmt.number(again)}`, C.danger })
	end
	for i, line in lines do
		local lineY = y + (i - 1) * lineH
		Plate.gem(page, at(0, pad + size * 0.35, 0, lineY + lineH / 2), size * 0.6, C.ink)
		Plate.gem(page, at(0, pad + size * 0.35, 0, lineY + lineH / 2), size * 0.42, line[3], { ZIndex = 2 })
		Make.text(page, "label", size * 0.92, line[1], Page.quiet, { Size = at(0, names + 20, 0, lineH), Position = at(0, pad + size, 0, lineY) })
		Make.text(page, "number", size, line[2], C.textOnPage, { Size = at(0, w - names, 0, lineH), Position = at(0, pad + names, 0, lineY), TextXAlignment = RIGHT })
	end

	local box, spot = at(0, w, 0, buttonH), at(0, pad, 0, h + pad - buttonH)
	if ready then
		Button.hold(page, "Hold to be reborn", box, spot, Config.Rebirth.hold, function()
			Link.call(Link.Actions, "rebirth")
			api.close()
		end, { text = if roomy then 32 else 23, icon = "rebirth" })
	else
		-- the way there leads over the map
		local b = Button.bare(page, box, spot, function()
			api.open("map")
		end, nil, "ui.page")
		b.Name = "Way"
		local plate = Plate.ink(b, UDim2.fromScale(1, 1), nil, { alpha = 1, inset = 3, gem = 6 })
		local text = if roomy then 24 else 18
		Make.text(plate, "number", text, `Level {view.level} of {goal}`, C.textOnInk, { Size = at(1, 0, 0, text), Position = at(0, 0, 0, buttonH * 0.16), TextXAlignment = CENTER })
		local bar = Bar.new(plate, w - 60, if roomy then 12 else 9, at(0, 30, 1, -buttonH * 0.33), { color = C.gold, light = C.goldPale, back = C.night, border = 1.4 })
		bar:set(0, true)
		bar:set(math.clamp((view.level - (goal - STEP)) / STEP, 0, 1))
	end
end

-- ───────────── right page ─────────────
-- one chapter as a small seal in the row
local function seal(page: Frame, view: any, n: number, x: number, y: number, w: number, h: number, on: boolean, fn: () -> ())
	local chapter = Chapters.get(n)
	local look = Chapter.look(chapter.id)
	local open, coming = view.rebirths >= chapter.at, Chapters.count(view) + 1 == n
	local b = Button.bare(page, at(0, w, 0, h), at(0, x, 0, y), fn)
	b.Name = chapter.name
	local color = if open then look.magic.deep:Lerp(look.magic.main, 0.55) elseif coming then look.magic.deep else C.oldPage
	local panel = Plate.panel(b, UDim2.fromScale(1, 1), UDim2.new(), color, 2)
	panel.ClipsDescendants = true
	local edge = panel:FindFirstChildOfClass("UIStroke") :: UIStroke
	if open or coming then
		Plate.rays(panel, UDim2.fromScale(1.6, 1.6), UDim2.fromScale(-0.3, -0.42), look.magic.main, if open then 0.6 else 0.3, 6)
	else
		Plate.hatch(panel, UDim2.fromScale(1, 1), UDim2.new(), C.goldDeep, 0.13, 6, 45)
	end
	if on then
		edge.Color, edge.Thickness = C.gold, math.max(2, 3.2 * Fit.unit)
		b.ZIndex = 3
	end
	local dark = not (open or coming)
	local sign = Icon.draw(panel, look.icon, h * 0.42, if dark then C.oldPage:Lerp(C.ink, 0.4) else C.white, color, if dark then nil else look.magic.light)
	sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, UDim2.fromScale(0.5, 0.36), 2
	local size = h * 0.3
	if dark then
		Make.text(panel, "number", size, `x{chapter.times}`, C.oldPage:Lerp(C.ink, 0.55), { Size = at(1, 0, 0, size), Position = at(0, 0, 1, -size - h * 0.06), TextXAlignment = CENTER, ZIndex = 3 })
	else
		Page.loud(panel, "number", size, `x{chapter.times}`, if open then C.goldPale else C.white, { Size = at(1, 0, 0, size), Position = at(0, 0, 1, -size - h * 0.06), TextXAlignment = CENTER, ZIndex = 3 })
	end
	if coming and Motion.idle() then
		Motion.sway(sign, 0.8, { Position = UDim2.fromScale(0.5, 0.31) })
	end
end

-- the chosen chapter: what it does, how much stronger it makes you, and the five rebirths that lead to it
local function chapterPlate(page: Frame, view: any, n: number, y: number, w: number, h: number, roomy: boolean, api: any)
	local chapter = Chapters.get(n)
	local look = Chapter.look(chapter.id)
	local open = view.rebirths >= chapter.at
	local plate = Plate.panel(page, at(0, w, 0, h), at(0, Page.pad, 0, y), look.magic.deep:Lerp(C.ink, 0.35), 2.4)
	plate.ClipsDescendants = true
	plate.Name = "Chapter"
	Plate.rays(plate, UDim2.fromScale(2.4, 5), UDim2.fromScale(-1.05, -2), look.magic.main, 0.3, 9)
	local size = if roomy then 78 else 48
	local mark = Page.sign(plate, look.icon, size, look.magic.main, at(0, size * 0.36, 0.5, -size / 2))
	mark.ZIndex = 2
	if Motion.idle() then
		Motion.sway(mark, 1.4, { Position = at(0, size * 0.36, 0.5, -size / 2 - 3) })
	end
	local x = size * 1.72
	local big, small = if roomy then 34 else 23, if roomy then 21 else 16
	local top = (h - big - small - (if roomy then 34 else 23)) / 2
	Page.loud(plate, "title", big, chapter.name, C.white, { Size = at(1, -x, 0, big), Position = at(0, x, 0, top), ZIndex = 3 })
	Page.loud(plate, "label", small, if chapter.sealed then `Power x{chapter.times}, the rest is not written yet` else chapter.text, C.parchment, { Size = at(1, -x - 6, 0, small + 2), Position = at(0, x, 0, top + big + 1), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3 })
	if not chapter.sealed then
		Page.loud(plate, "number", big * 0.94, `Power x{chapter.times}`, C.goldPale, { Size = at(0, 150, 0, big), Position = at(1, -160, 0, top), TextXAlignment = RIGHT, ZIndex = 3 })
	end
	local low = top + big + small + (if roomy then 10 else 6)
	if open then
		if look.go then
			local wide, high = if roomy then 190 else 124, if roomy then 44 else 40
			Button.color(plate, look.word :: string, at(0, wide, 0, high), at(1, -wide - 8, 1, -high - 7), look.magic.main, function()
				api.open(look.go)
			end, { text = small * 1.12, sound = "ui.page" }).ZIndex = 4
		end
		Page.chip(plate, "Open", C.easy, at(0, x + small * 1.5, 0, low + small * 0.7), small, small * 2.6, { ZIndex = 3 })
	else
		-- one stone for each rebirth on the way
		local stoneSize = if roomy then 22 else 15
		local from = chapter.at - Chapters.every
		for i = 1, Chapters.every do
			local spot = at(0, x + (i - 0.5) * stoneSize * 1.5, 0, low + stoneSize * 0.55)
			Plate.gem(plate, spot, stoneSize, C.ink, { ZIndex = 3 })
			local done = view.rebirths >= from + i
			local gem = Plate.gem(plate, spot, stoneSize * 0.72, if done then C.gold else C.night, { ZIndex = 4 })
			if view.rebirths + 1 == from + i and Motion.idle() then
				Motion.sway(gem, 0.6, { BackgroundColor3 = C.goldPale })
			end
		end
		Page.loud(plate, "label", small, `Rebirth {chapter.at}`, C.goldPale, { Size = at(0.5, 0, 0, stoneSize * 1.1), Position = at(0, x + Chapters.every * stoneSize * 1.5 + 6, 0, low), ZIndex = 3 })
	end
	Burst.motes(plate, look.magic.light, 5)
end

-- the gifts: the next one and the one after it, and with enough room also the last one you got
local function gifts(page: Frame, view: any, spread: any, y: number, w: number, h: number)
	local pad, roomy = Page.pad, spread.roomy
	local perks = Config.Rebirth.perks :: { any }
	local coming = #perks + 1
	for i, perk in perks do
		if perk.at > view.rebirths then
			coming = i
			break
		end
	end
	local count = if h > 180 then 3 else 2
	local first = math.clamp(if count == 3 then coming - 1 else coming, 1, math.max(1, #perks - count + 1))
	local gap = if roomy then 8 else 5
	local rowH = (h - gap * (count - 1)) / count
	for i = first, math.min(#perks, first + count - 1) do
		local perk = perks[i]
		local mine, now = i < coming, i == coming
		local row = Make.box(page, at(0, w, 0, rowH), at(0, pad, 0, y + (i - first) * (rowH + gap)), { Name = perk.name })
		if now then
			Motion.pop(Plate.ink(row, UDim2.fromScale(1, 1), nil, { alpha = 1, inset = 3, gem = 6, color = spread.color:Lerp(C.ink, 0.45) }), 0.94)
		end
		local mark, spot = rowH * 0.8, at(0, rowH * 0.56, 0.5, 0)
		Plate.gem(row, spot, mark, C.ink)
		Plate.gem(row, spot, mark * 0.84, if mine then C.easy elseif now then C.gold else C.oldPage, { ZIndex = 2 })
		if mine then
			local sign = Icon.draw(row, "check", mark * 0.42, C.ink, C.easy)
			sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, spot, 3
		else
			Make.text(row, "number", mark * 0.46, tostring(perk.at), if now then C.ink else Page.quiet, { Size = at(0, mark, 0, mark), Position = spot, AnchorPoint = MIDDLE, TextXAlignment = CENTER, ZIndex = 3 })
		end
		local x, text = rowH * 1.18, if roomy then 26 else 18
		Make.text(row, "number", text, perk.name, if now then C.textOnInk else C.textOnPage, { Size = at(1, -x - 6, 0, text), Position = at(0, x, 0.5, -text) })
		Make.text(row, "label", text * 0.88, perk.text, if now then C.goldPale else Page.quiet, { Size = at(1, -x - 6, 0, text), Position = at(0, x, 0.5, 0), TextTruncate = Enum.TextTruncate.AtEnd })
		if now then
			Page.chip(row, "Next", C.gold, at(1, if roomy then -46 else -32, 0.5, -text * 0.5), if roomy then 20 else 14, if roomy then 60 else 40)
		end
	end
end

local function right(page: Frame, spread: any, api: any, change: () -> ())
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
	local small = if roomy then 21 else 16
	for i, words in { if following then `{following.name} at rebirth {following.rebirths}` else "The highest rank", "Your robe grows with your rank" } do
		Make.text(page, "label", small, words, if i == 1 then C.textOnPage else Page.quiet, { Size = at(0, w * 0.6, 0, small), Position = at(0, pad + w * 0.4, 0, pad - 3 + (i - 1) * (small + 1)), TextXAlignment = RIGHT })
	end

	-- the chapters in a row, the next one always among them
	local coming = Chapters.count(view) + 1
	local n = chosen or coming
	local first = math.max(1, math.min(coming - 2, n))
	first = math.max(first, n - SHOWN + 1)
	local gap = if roomy then 9 else 5
	local y = pad + size + (if roomy then 16 else 7)
	local cw = (w - gap * (SHOWN - 1)) / SHOWN
	local ch = math.min(cw * 1.08, if roomy then 90 else 50)
	for i = first, first + SHOWN - 1 do
		seal(page, view, i, pad + (i - first) * (cw + gap), y, cw, ch, i == n, function()
			if n ~= i then
				chosen = i
				change()
			end
		end)
	end
	y += ch + gap + 1
	local plateH = if roomy then 148 else 88
	chapterPlate(page, view, n, y, w, plateH, roomy, api)
	y += plateH + (if roomy then 16 else 7)
	gifts(page, view, spread, y, w, h + pad - y)
end

function Rebirth.build(spread: any, clean: any, api: any)
	local State = Link.State
	if not State or not State.view then
		return
	end
	chosen = nil
	local whole, half = Clean.new(), Clean.new()
	clean:add(function()
		whole:clean()
		half:clean()
	end)
	local function drawRight()
		half:clean()
		right(half:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Chapters" })), spread, api, drawRight)
	end
	local function draw()
		whole:clean()
		left(whole:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Rebirth" })), spread, api)
		drawRight()
	end
	draw()
	clean:add(State.on("*", function(_, old)
		if old.level ~= nil or old.rebirths ~= nil or old.rank ~= nil or old.canRebirth ~= nil or old.owned ~= nil or old.sale ~= nil then
			draw()
		end
	end))
end

return Rebirth
