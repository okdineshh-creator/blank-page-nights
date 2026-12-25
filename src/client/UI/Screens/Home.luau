--!strict
-- The first page of the book. Left: you, your power and what you hold. Right: the lobby as a manga page. The big panel
-- is the next fight, the six below it are everything you can do between two runs.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Boosts = require(Rules:WaitForChild("Boosts"))
local Levels = require(Rules:WaitForChild("Levels"))
local Loot = require(Rules:WaitForChild("Loot"))
local Power = require(Rules:WaitForChild("Power"))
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
	local level = Make.text(levelBox, "number", 24, "", C.textOnPage, { Size = at(1, 0, 0, 26) })
	local way = Bar.new(levelBox, w * 0.44, 12, at(0, 0, 0, 29), { color = C.gold, light = C.goldPale })
	local need = Make.text(levelBox, "label", 16, "", Page.quiet, { Size = at(1, 0, 0, 17), Position = at(0, 2, 0, 43) })

	-- what you hold. Each one opens the place that uses it
	local rowY = y + (if spread.roomy then big + 16 else 68)
	local rowH = if spread.roomy then 66 else h + pad - rowY
	Plate.rule(page, at(0, pad, 0, rowY - 2), w)
	local cells = {}
	for i, item in {
		{ icon = "ink", word = "Ink", go = "skills", color = MAGIC.ink.main }, { icon = "page", word = "Torn pages", go = "library", color = MAGIC.paper.deep },
		{ icon = "luck", word = "Luck", go = "power", color = C.easy },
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
		-- how far your power is on the way to the level after the best open one
		local asks = v.powerNext or v.power
		level.Text = `Level {v.level}`
		way:set(v.power / math.max(1, asks), v.level ~= lastLevel)
		lastLevel = v.level
		need.Text = `Level {v.level + 1} asks {Fmt.number(asks)}`
		Motion.roll(cells[1], v.ink, nil, 0.8, 0)
		cells[2].Text = `{v.torn} / {Config.Vessel.pages}`
		cells[3].Text = string.format("x%.2f", v.luck or 1)
	end
	update(view)
	clean:add(Link.State.on("*", update))
end

-- ───────────── right page: the lobby ─────────────
-- paper between two panels, a little slanted like in a comic
local function gutter(page: Frame, x: number, y: number, h: number, paper: Color3)
	local bar = Make.box(page, at(0, 11, 0, h + 9), at(0, x, 0, y + h / 2), { AnchorPoint = MIDDLE, Rotation = math.deg(math.atan(8 / h)), BackgroundColor3 = paper, ZIndex = 5, Name = "Gutter" })
	Make.smooth(bar)
	for _, side in { 0, 1 } do
		local line = Make.box(bar, at(0, 2.4, 1, -7), UDim2.fromScale(side, 0.5), { AnchorPoint = MIDDLE, BackgroundColor3 = C.ink })
		Make.smooth(line)
	end
end

type Panel = { box: TextButton, art: Frame, note: TextLabel, gem: Frame }
-- a panel that opens a page: its name on top, how far you are at the bottom
local function panel(page: Frame, x: number, y: number, w: number, h: number, color: Color3, name: string, fn: () -> ()): Panel
	local size = if h > 130 then 25 else 19
	local b = Button.bare(page, at(0, w, 0, h), at(0, x, 0, y), fn)
	b.Name = name
	b.ClipsDescendants = true
	b.BackgroundTransparency, b.BackgroundColor3 = 0, color
	local art = Make.box(b, UDim2.fromScale(1, 1), nil, { Name = "Art" })
	Motion.turn(Plate.rays(art, UDim2.fromScale(1.4, 1.4), UDim2.fromScale(-0.2, -0.2), color:Lerp(C.white, 0.42), 0.4, 7), 60)
	local shade = Make.box(b, UDim2.fromScale(1, 0.5), UDim2.fromScale(0, 0.5), { BackgroundColor3 = C.ink, ZIndex = 2 })
	Make.fade(shade, 90, { 0, 0, 1, 0.75 })
	Page.loud(b, "number", size, name, C.white, { Size = at(1, -26, 0, size + 2), Position = at(0, 11, 0, 4), ZIndex = 3 })
	local small = math.min(size - 2, 21)
	local note = Page.loud(b, "label", small, "", C.goldPale, { Size = at(1, -14, 0, small + 2), Position = at(0, 9, 1, -small - 6), ZIndex = 3 })
	-- beats while there is something to do behind this panel
	local gem = Plate.gem(b, at(1, -17, 0, 15), 13, C.gold, { ZIndex = 4, Visible = false })
	Make.stroke(gem, C.ink, 1.8)
	Motion.sway(Make.new("UIScale", gem), 0.45, { Scale = 1.3 })
	return { box = b, art = art, note = note, gem = gem }
end
-- the sign in the middle of a panel. It is never quite still
local function sign(p: Panel, icon: string, size: number, color: Color3, behind: Color3, i: number)
	local mark = Icon.draw(p.art, icon, size, color, behind, C.white)
	mark.AnchorPoint, mark.Position = MIDDLE, UDim2.fromScale(0.5, 0.52)
	if Motion.idle() then
		mark.Rotation = -4
		Motion.sway(mark, 1.1 + 0.17 * i, { Rotation = 5, Position = at(0.5, 0, 0.52, -5) })
	end
end

-- the next fight, with the one gold button of this page
local function fight(page: Frame, api: any, view: any, w: number, h: number)
	local n = Levels.top(view)
	local level = Levels.get(n)
	local magic = Content.element[level.area.element]
	local box = Button.bare(page, at(0, w, 0, h), at(0, Page.pad, 0, Page.pad), function()
		api.open("map")
	end)
	box.Name, box.ClipsDescendants = "Level", true
	box.BackgroundTransparency, box.BackgroundColor3 = 0, magic.deep
	Make.blend(box, 90, C.white, C.oldPage)
	Motion.turn(Plate.rays(box, UDim2.fromScale(1.5, 2), UDim2.fromScale(-0.02, -0.5), magic.main, 0.36, 6), 60)
	Burst.motes(box, magic.light, 8)
	local mark = h * 0.92
	local big = Icon.draw(box, Icon.ofElement(level.area.element), mark, magic.deep:Lerp(magic.main, 0.6), magic.deep, magic.main)
	big.AnchorPoint, big.Position, big.Rotation = MIDDLE, at(1, -mark * 0.62, 0.5, 0), -5
	Motion.sway(big, 2.1, { Rotation = 6, Position = at(1, -mark * 0.62, 0.5, -6) })
	local shade = Make.box(box, UDim2.fromScale(1, 0.6), UDim2.fromScale(0, 0.4), { BackgroundColor3 = C.ink, ZIndex = 2 })
	Make.fade(shade, 90, { 0, 0, 1, 0.75 })
	local roomy = h > 120
	local gw, gh = if roomy then 150 else 104, if roomy then 60 else 46
	-- a long name gets smaller letters, it ends before the button
	local name, small = math.min(if roomy then 54 else 33, (w - gw - 34) / (#Levels.name(n) * 0.275)), if roomy then 26 else 19
	Page.loud(box, "number", small, `Level {n}`, C.white, { Size = at(0.6, 0, 0, small + 2), Position = at(0, 14, 0, 6), ZIndex = 3 })
	Page.loud(box, "title", name, Levels.name(n), C.white, { Size = at(1, -20, 0, name), Position = at(0, 11, 1, -name - small - 9), ZIndex = 3 })
	local word = Power.word(view.power, level.base)
	Page.loud(box, "label", small, `Power {Fmt.number(level.base)}, {word}`, if word == "Hard" then C.hard else C.goldPale, { Size = at(1, -20, 0, small + 2), Position = at(0, 12, 1, -small - 8), ZIndex = 3 })
	local go = Button.gold(box, "Fight", at(0, gw, 0, gh), at(1, -gw - 9, 1, -gh - 8), function()
		api.fight()
	end, { text = if roomy then 32 else 25, sound = "ui.slash" })
	go.ZIndex = 4
end

local function lobby(spread: any, clean: any, api: any)
	local page, view = spread.right, Link.State.view
	local pad = Page.pad
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local top = math.floor(h * 0.34)
	fight(page, api, view, w, top)

	local gap = 9
	local rows = (h - top - 2 * gap) / 2
	local a, b = math.floor(w / 3 + 5), math.floor(w * 2 / 3 - 4)
	local book = Content.book[view.book]
	local ink = Content.element[if book then book.element else "ink"]
	local y1, y2 = pad + top + gap, pad + top + 2 * gap + rows
	local function open(name: string): () -> ()
		return function()
			api.open(name)
		end
	end
	local green, sky, violet = MAGIC.earth, MAGIC.water, MAGIC.storm
	local train = panel(page, pad, y1, a, rows, green.deep, "Train", open("train"))
	local sell = panel(page, pad + a, y1, b - a, rows, C.goldDeep, "Sell", open("loot"))
	local forge = panel(page, pad + b, y1, w - b, rows, MAGIC.fire.deep, "Forge", open("forge"))
	local enhance = panel(page, pad, y2, a, rows, ink.deep, "Enhance", open("book"))
	local skills = panel(page, pad + a, y2, b - a, rows, sky.deep, "Skills", open("skills"))
	local again = panel(page, pad + b, y2, w - b, rows, violet.deep, "Rebirth", open("rebirth"))

	-- your beast at the training post, your book on its page, signs for the rest
	local size = rows * 0.52
	local beast = Content.beast[view.beast]
	if beast then
		clean:add(Show.model(train.art, "Beasts", beast.id, at(1, -6, 1, -14), at(0, 3, 0, 10)))
	else
		sign(train, "train", size, green.light, green.deep, 1)
	end
	sign(sell, "chest", size, C.goldPale, C.goldDeep, 2)
	sign(forge, "forge", size, MAGIC.fire.light, MAGIC.fire.deep, 3)
	Burst.motes(forge.art, MAGIC.fire.light, 5)
	if book then
		local float = Make.box(enhance.art, at(1, -8, 1, -16), at(0, 4, 0, 13), { Name = "Float" })
		clean:add(Show.model(float, "Grimoires", book.id, UDim2.fromScale(1, 1), UDim2.new(), { tier = Show.tier(view.bookLevel) }))
		Motion.sway(float, 1.6, { Position = at(0, 4, 0, 8) })
	end
	sign(skills, "burst", size, sky.light, sky.deep, 4)
	local loop = Icon.draw(again.art, "rebirth", size, C.white, violet.deep)
	loop.AnchorPoint, loop.Position = MIDDLE, UDim2.fromScale(0.5, 0.52)
	if Motion.idle() then
		Motion.spin(loop, 9, { Rotation = 360 })
	end

	for i, y in { pad, y1, y2 } do
		Make.stroke(Make.box(page, at(0, w, 0, if i == 1 then top else rows), at(0, pad, 0, y), { ZIndex = 4, Name = "Border" }), C.ink, 2.6)
		if i > 1 then
			gutter(page, pad + a, y, rows, C.parchment)
			gutter(page, pad + b, y, rows, C.parchment)
		end
	end

	local function update(v: any)
		local ready = Ready.of(v)
		local n = Loot.count(v.loot)
		train.note.Text = if v.training then `+{Fmt.number(v.training.rate or 0)} a minute` else "Gain power here"
		sell.note.Text = if n > 0 then `{Fmt.number(n)} pieces` else "Chest is empty"
		forge.note.Text = if ready.forge then "Ready" else "Beasts, F to SS"
		enhance.note.Text = `Level {v.bookLevel}`
		skills.note.Text = if ready.skills then "Ready" else "Four spells"
		again.note.Text = if v.canRebirth then "Ready" else `Level {v.level} / {v.rebirthAt or 6}`
		forge.gem.Visible, enhance.gem.Visible, again.gem.Visible, skills.gem.Visible = ready.forge == true, ready.book, ready.rebirth, ready.skills == true
	end
	update(view)
	clean:add(Link.State.on("*", update))
end

function Home.build(spread: any, clean: any, api: any)
	if not Link.State or not Link.State.view then
		Make.text(spread.left, "label", 20, "Opening your book", C.textOnPage, { TextXAlignment = CENTER })
		return
	end
	you(spread, clean, api)
	lobby(spread, clean, api)
end

return Home
