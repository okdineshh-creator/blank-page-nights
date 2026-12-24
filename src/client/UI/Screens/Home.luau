--!strict
-- The dashboard. Left page: you. Right page: your next goal, then a manga page whose panels show how far everything is.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Boosts = require(Shared:WaitForChild("Rules"):WaitForChild("Boosts"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Bar = require(Parts.Bar)
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Plate = require(Parts.Plate)
local Ready = require(Parts.Ready)
local Show = require(Parts.Show)

local C = Theme.Color
local at = Fit.at
local CENTER = Enum.TextXAlignment.Center
local MIDDLE = Vector2.new(0.5, 0.5)
local MAGIC = Content.element

local Home = {}

-- ───────────── left page: you ─────────────
-- free = how much of the top left corner Roblox's buttons cover
local function portrait(page: Frame, view: any, x: number, y: number, w: number, h: number, free: number)
	local player = Players.LocalPlayer
	local clan = Content.clan[view.clan]
	local cloak, trim = if clan then clan.cloak else C.night, if clan then clan.trim else C.gold
	local panel = Plate.panel(page, at(0, w, 0, h), at(0, x, 0, y), cloak)
	Motion.turn(Plate.rays(panel, UDim2.fromScale(1, 1), UDim2.new(), trim, 0.2, 8), 80)
	Burst.motes(panel, trim, 6)
	-- shade at the bottom, drawn as hatching
	local shade = Make.box(panel, UDim2.fromScale(1, 0.4), UDim2.fromScale(0, 0.6), { BackgroundColor3 = C.ink })
	Make.fade(shade, 90, { 0, 0, 1, 0.7 })
	-- the sign moves to the other corner when Roblox's buttons are in the way
	local size = h * 0.46
	if clan then
		local sign = Icon.draw(panel, clan.emblem, size, trim, cloak, C.pageWhite)
		sign.Position = if free > 0 then at(1, -size - 8, 0, 9) else at(0, 10, 0, 9)
	end
	local face = Make.new("ImageLabel", panel, {
		Size = at(0, h * 1.02, 0, h * 1.02), Position = at(1, if free > 0 then -size + 2 else -6, 1, 0), AnchorPoint = Vector2.new(1, 1), Name = "Portrait",
		Image = `rbxthumb://type=AvatarHeadShot&id={player.UserId}&w=420&h=420`,
	})
	task.spawn(function()
		local ok, picture = pcall(function()
			return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.AvatarBust, Enum.ThumbnailSize.Size420x420)
		end)
		if ok and face.Parent then
			face.Image = picture
		end
	end)
	local letters = if h > 180 then 46 else 34
	Page.loud(panel, "title", letters, if player.DisplayName ~= "" then player.DisplayName else player.Name, C.white, { Size = at(1, -20, 0, letters), Position = at(0, 11, 1, -letters - 22) })
	Page.loud(panel, "label", 17, if clan then `{view.rank} of the {clan.name}` else view.rank, C.goldPale, { Size = at(1, -20, 0, 18), Position = at(0, 12, 1, -25) })
end

-- the knights who help you, on screens with room for them
local function squad(page: Frame, clean: any, api: any, view: any, x: number, y: number, w: number, h: number)
	local slots = Boosts.allySlots(view)
	local gap = 8
	local cw = (w - gap * (slots - 1)) / slots
	for i = 1, slots do
		local id = view.squad[i]
		local knight = if id then Content.knight[id] else nil
		local magic = if knight then Content.element[Content.area[knight.area].element] else nil
		local b = Button.bare(page, at(0, cw, 0, h), at(0, x + (i - 1) * (cw + gap), 0, y), function()
			api.open("allies")
		end)
		b.Name = "Ally"
		local panel = Plate.panel(b, UDim2.fromScale(1, 1), UDim2.new(), if magic then magic.deep else C.oldPage, 2.4)
		panel.ClipsDescendants = true
		if knight and magic then
			Plate.rays(panel, UDim2.fromScale(1.4, 1.4), UDim2.fromScale(-0.2, -0.2), magic.main, 0.35, 7)
			clean:add(Show.model(panel, "Knights", knight.id, at(1, -4, 1, -16), at(0, 2, 0, 4), { wait = 0.05 * i }))
			local shade = Make.box(panel, UDim2.fromScale(1, 0.45), UDim2.fromScale(0, 0.55), { BackgroundColor3 = C.ink, ZIndex = 2 })
			Make.fade(shade, 90, { 0, 0, 1, 0.8 })
			Page.loud(panel, "label", 17, knight.name, C.white, { Size = at(1, -12, 0, 20), Position = at(0, 6, 1, -25), TextXAlignment = CENTER, ZIndex = 3 })
		else
			local none = Icon.draw(panel, "allies", h * 0.3, C.goldDeep, C.oldPage)
			none.AnchorPoint, none.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.42)
			Make.text(panel, "label", 17, "Pick an ally", Page.quiet, { Size = at(1, 0, 0, 20), Position = at(0, 0, 1, -27), TextXAlignment = CENTER })
		end
	end
end

local function you(spread: any, clean: any, api: any)
	local page, view = spread.left, Link.State.view
	local pad = Page.pad
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local tall = math.floor(h * (if spread.roomy then 0.36 else 0.42))
	portrait(page, view, pad, pad, w, tall, spread.clear)

	-- power: the number everything else is about
	local y = pad + tall + 8
	local big = if spread.roomy then 80 else 49
	local power = Make.text(page, "number", big, Fmt.number(view.power), C.textOnPage, { Size = at(0, w * 0.58, 0, big), Position = at(0, pad, 0, y + 7) })
	Make.text(page, "label", 17, "Power", Page.quiet, { Size = at(0, 100, 0, 18), Position = at(0, pad + 1, 0, y) })
	local levelBox = Make.box(page, at(0, w * 0.44, 0, 64), at(0, pad + w * 0.56, 0, y + (if spread.roomy then 14 else 0)), { Name = "Level" })
	local level = Make.text(levelBox, "number", 24, `Level {view.level}`, C.textOnPage, { Size = at(1, 0, 0, 26) })
	local xp = Bar.new(levelBox, w * 0.44, 12, at(0, 0, 0, 29), { color = C.gold, light = C.goldPale })
	local need = Make.text(levelBox, "label", 16, "", Page.quiet, { Size = at(1, 0, 0, 17), Position = at(0, 2, 0, 43) })

	-- what you hold. Each one opens the place that uses it
	local rowY = y + (if spread.roomy then big + 16 else 68)
	local rowH = if spread.roomy then 66 else h + pad - rowY
	Plate.rule(page, at(0, pad, 0, rowY - 2), w)
	local cells = {}
	for i, item in {
		{ icon = "ink", word = "Ink", go = "altar", color = MAGIC.ink.main }, { icon = "page", word = "Torn pages", go = "library", color = MAGIC.paper.deep },
		{ icon = "rebirth", word = "Rebirths", go = "rebirth", color = MAGIC.air.deep },
	} do
		local cw = w / 3
		local b = Button.bare(page, at(0, cw, 0, rowH), at(0, pad + (i - 1) * cw, 0, rowY), function()
			api.open(item.go)
		end)
		b.Name = item.word
		local row = Make.box(b, at(1, 0, 0, 26), at(0, 0, 0.5, -21), {})
		Make.list(row, true, 7, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
		Page.sign(row, item.icon, 24, item.color)
		cells[i] = Make.word(row, "number", 23, "", C.textOnPage)
		Make.text(b, "label", 16, item.word, Page.quiet, { Size = at(1, 0, 0, 17), Position = at(0, 0, 0.5, 8), TextXAlignment = CENTER })
		if i > 1 then
			Make.box(page, at(0, 1, 0, rowH * 0.6), at(0, pad + (i - 1) * cw, 0, rowY + rowH * 0.2), { BackgroundColor3 = C.goldDeep, BackgroundTransparency = 0.55 })
		end
	end
	if spread.roomy then
		local top = rowY + rowH + 8
		squad(page, clean, api, view, pad, top, w, h + pad - top)
	end

	local lastLevel = 0
	local function update(v: any)
		Motion.roll(power, v.power, nil, 0.8, 0)
		level.Text = `Level {v.level}`
		xp:set(v.xp / math.max(1, v.xpNeed), v.level ~= lastLevel)
		lastLevel = v.level
		need.Text = `{Fmt.number(v.xpNeed - v.xp)} XP to go`
		Motion.roll(cells[1], v.ink, nil, 0.8, 0)
		cells[2].Text = `{v.torn} / {Config.Vessel.pages}`
		cells[3].Text = tostring(v.rebirths)
	end
	update(view)
	clean:add(Link.State.on("*", update))
end

-- ───────────── right page: goal and panels ─────────────
-- paper between two panels, a little slanted like in a comic
local function gutter(page: Frame, x: number, y: number, h: number, paper: Color3)
	local bar = Make.box(page, at(0, 12, 0, h + 9), at(0, x, 0, y + h / 2), { AnchorPoint = Vector2.new(0.5, 0.5), Rotation = math.deg(math.atan(9 / h)), BackgroundColor3 = paper, ZIndex = 5, Name = "Gutter" })
	Make.smooth(bar)
	for _, side in { 0, 1 } do
		local line = Make.box(bar, at(0, 2.4, 1, -7), UDim2.fromScale(side, 0.5), { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = C.ink })
		Make.smooth(line)
	end
end

type Panel = { box: TextButton, art: Frame, note: TextLabel, gem: Frame }
local function panel(page: Frame, x: number, y: number, w: number, h: number, color: Color3, name: string, fn: () -> ()): Panel
	local size = if h > 150 then 23 else 18
	local b = Button.bare(page, at(0, w, 0, h), at(0, x, 0, y), fn)
	b.Name = name
	b.ClipsDescendants = true
	b.BackgroundTransparency, b.BackgroundColor3 = 0, color
	local art = Make.box(b, UDim2.fromScale(1, 1), nil, { Name = "Art" })
	local shade = Make.box(b, UDim2.fromScale(1, 0.5), UDim2.fromScale(0, 0.5), { BackgroundColor3 = C.ink, ZIndex = 2 })
	Make.fade(shade, 90, { 0, 0, 1, 0.72 })
	Page.loud(b, "number", size, name, C.white, { Size = at(1, -30, 0, size + 2), Position = at(0, 14, 0, 6), ZIndex = 3 })
	local note = Page.loud(b, "label", size - 2, "", C.goldPale, { Size = at(1, -24, 0, size), Position = at(0, 10, 1, -size - 5), ZIndex = 3 })
	-- beats while there is something to do behind this panel
	local gem = Plate.gem(b, at(1, -18, 0, 16), 13, C.gold, { ZIndex = 4, Visible = false })
	Make.stroke(gem, C.ink, 1.8)
	Motion.sway(Make.new("UIScale", gem), 0.45, { Scale = 1.3 })
	return { box = b, art = art, note = note, gem = gem }
end

local function tonight(spread: any, clean: any, api: any)
	local page = spread.right
	local pad = Page.pad
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local State = Link.State
	local view = State.view

	-- the next goal carries the one gold button of this screen
	local goalH = math.clamp(h * 0.23, 62, 96)
	local goal = Plate.ink(page, at(0, w, 0, goalH), at(0, pad, 0, pad), { alpha = 1, inset = 4, gem = 8 })
	Make.text(goal, "label", 16, "Next", C.gold, { Size = at(0, 60, 0, 17), Position = at(0, 14, 0, 7) })
	local textSize = if spread.roomy then 28 else 21
	local words = Make.text(goal, "number", textSize, "", C.textOnInk, { Size = at(1, -112, 0, textSize + 2), Position = at(0, 14, 0.5, -textSize * 0.5 + 2), TextTruncate = Enum.TextTruncate.AtEnd })
	local bar = Bar.new(goal, w - 118, 8, at(0, 12, 1, -17), { color = C.gold, back = C.night, border = 1.4 })
	Button.gold(goal, "Go", at(0, 78, 0, math.min(48, goalH - 16)), at(1, -88, 0.5, -math.min(48, goalH - 16) / 2), function()
		api.go()
	end, { text = 24 })

	-- panels
	local top = pad + goalH + 11
	local rows = (h + pad - top - 10) / 2
	local paper = C.parchment
	local split = math.floor(w * 0.6)
	local area = Content.area[view.area ~= "" and view.area or "chimewick"] or Content.areas[1]
	local magic = Content.element[area.element]

	local map = panel(page, pad, top, split, rows, magic.deep, "Map", function()
		api.open("map")
	end)
	Make.blend(map.box, 90, C.white, C.oldPage)
	Motion.turn(Plate.rays(map.art, UDim2.fromScale(1.5, 1.8), UDim2.fromScale(-0.02, -0.4), magic.main, 0.36, 6), 60)
	Burst.motes(map.art, magic.light, 6)
	local big = Icon.draw(map.art, Icon.ofElement(area.element), rows * 0.62, magic.light, magic.deep, magic.main)
	big.AnchorPoint, big.Position, big.Rotation = MIDDLE, at(1, -22 - rows * 0.31, 0.5, -2), -5
	Motion.sway(big, 2.1, { Rotation = 7, Position = at(1, -22 - rows * 0.31, 0.5, -6) })
	local nameSize = if spread.roomy then 42 else 27
	Page.loud(map.box, "title", nameSize, area.name, C.white, { Size = at(1, -16, 0, nameSize), Position = at(0, 10, 1, -nameSize - (if spread.roomy then 27 else 22)), ZIndex = 3 })

	local book = Content.book[view.book]
	local bookMagic = Content.element[if book then book.element else "ink"]
	local grimoire = panel(page, pad + split, top, w - split, rows, bookMagic.deep, "Grimoire", function()
		api.open("book")
	end)
	Motion.turn(Plate.rays(grimoire.art, UDim2.fromScale(1.4, 1.4), UDim2.fromScale(-0.2, -0.2), bookMagic.main, 0.36, 6), 60)
	if book then
		local float = Make.box(grimoire.art, at(1, -10, 1, -18), at(0, 6, 0, 17), { Name = "Float" })
		clean:add(Show.model(float, "Grimoires", book.id, UDim2.fromScale(1, 1), UDim2.new(), { tier = Show.tier(view.bookLevel) }))
		Motion.sway(float, 1.6, { Position = at(0, 6, 0, 11) })
	end

	local second = top + rows + 10
	local a, b = math.floor(w * 0.38), math.floor(w * 0.69)
	local beast = Content.beast[view.beast]
	local beastMagic = Content.element[if beast then beast.element else "ink"]
	local pet = panel(page, pad, second, a, rows, if beast then beastMagic.main else C.night, "Beast", function()
		api.open("beasts")
	end)
	if beast then
		Motion.turn(Plate.rays(pet.art, UDim2.fromScale(1.4, 1.4), UDim2.fromScale(-0.2, -0.2), beastMagic.light, 0.35, 7), 60)
		clean:add(Show.model(pet.art, "Beasts", beast.id, at(1, -8, 1, -14), at(0, 4, 0, 12)))
	else
		local none = Icon.draw(pet.art, "beast", rows * 0.42, C.textQuiet, C.night)
		none.AnchorPoint, none.Position = MIDDLE, UDim2.fromScale(0.5, 0.48)
	end
	local altar = panel(page, pad + a, second, b - a, rows, C.goldDeep, "Altar", function()
		api.open("altar")
	end)
	Motion.turn(Plate.rays(altar.art, UDim2.fromScale(1.4, 1.4), UDim2.fromScale(-0.2, -0.2), C.gold, 0.4, 7), 60)
	Burst.motes(altar.art, C.goldPale, 5)
	local candle = Icon.draw(altar.art, "altar", rows * 0.46, C.goldPale, C.goldDeep)
	candle.AnchorPoint, candle.Position = MIDDLE, UDim2.fromScale(0.5, 0.5)
	local storm = MAGIC.storm
	local again = panel(page, pad + b, second, w - b, rows, storm.deep, "Rebirth", function()
		api.open("rebirth")
	end)
	Motion.turn(Plate.rays(again.art, UDim2.fromScale(1.4, 1.4), UDim2.fromScale(-0.2, -0.2), storm.main, 0.4, 7), 60)
	local loop = Icon.draw(again.art, "rebirth", rows * 0.44, C.white, storm.deep)
	loop.AnchorPoint, loop.Position = MIDDLE, UDim2.fromScale(0.5, 0.5)
	if Motion.idle() then
		Motion.spin(loop, 9, { Rotation = 360 })
	end

	for i, y in { top, second } do
		Make.stroke(Make.box(page, at(0, w, 0, rows), at(0, pad, 0, y), { ZIndex = 4, Name = "Border" }), C.ink, 2.6)
		if i == 1 then
			gutter(page, pad + split, y, rows, paper)
		else
			gutter(page, pad + a, y, rows, paper)
			gutter(page, pad + b, y, rows, paper)
		end
	end

	local function update(v: any)
		words.Text = v.goal.text
		bar:set(v.goal.share)
		local save = v.areas[area.id]
		map.note.Text = if save then `{math.floor(save.colour)}% in colour` else "Locked"
		grimoire.note.Text = `Level {v.bookLevel}`
		local owned = v.beasts[v.beast]
		pet.note.Text = if beast then (if owned and owned.star > 0 then `{beast.name}, star {owned.star}` else beast.name) else "Not yet"
		altar.note.Text = `{Fmt.number(v.rollPrice)} ink`
		again.note.Text = `Level {math.min(v.level, Config.Level.rebirth)} / {Config.Level.rebirth}`
		local ready = Ready.of(v)
		grimoire.gem.Visible, altar.gem.Visible, again.gem.Visible, pet.gem.Visible = ready.book, ready.altar, ready.rebirth, ready.beasts
	end
	update(view)
	clean:add(State.on("*", update))
end

function Home.build(spread: any, clean: any, api: any)
	if not Link.State or not Link.State.view then
		Make.text(spread.left, "label", 20, "Opening your book", C.textOnPage, { TextXAlignment = CENTER })
		return
	end
	you(spread, clean, api)
	tonight(spread, clean, api)
end

return Home
