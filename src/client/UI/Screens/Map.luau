--!strict
-- The map. Right page: six levels at a time as a road through an ink drawing, with the rebirth at its end.
-- Left page: the level you tapped, the power it asks for, the loot that falls there, and the button that starts it.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Chapters = require(Rules:WaitForChild("Chapters"))
local Levels = require(Rules:WaitForChild("Levels"))
local Loot = require(Rules:WaitForChild("Loot"))
local Power = require(Rules:WaitForChild("Power"))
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
local Show = require(Parts.Show)

local C = Theme.Color
local at = Fit.at
local CENTER = Enum.TextXAlignment.Center
local MIDDLE = Vector2.new(0.5, 0.5)
local EACH = Config.Level.rebirth -- levels on one page: those between two rebirths

local Map = {}

-- where each level lies on the page (share of width and height), and how the road bends on the way to it.
-- The last place is the rebirth
local PLACES: { { x: number, y: number, bend: number } } = {
	{ x = 0.16, y = 0.80, bend = 0 }, { x = 0.50, y = 0.86, bend = 0.10 }, { x = 0.84, y = 0.75, bend = 0.12 }, { x = 0.63, y = 0.48, bend = -0.14 },
	{ x = 0.22, y = 0.48, bend = -0.10 }, { x = 0.34, y = 0.14, bend = 0.18 }, { x = 0.80, y = 0.14, bend = -0.10 },
}
local LAND = { -- small drawings between the places: sign, x, y, size
	{ "hills", 0.38, 0.66, 34 }, { "trees", 0.68, 0.96, 26 }, { "trees", 0.33, 0.97, 22 }, { "peaks", 0.93, 0.50, 34 }, { "flood", 0.43, 0.38, 26 },
	{ "clouds", 0.07, 0.30, 30 }, { "hills", 0.58, 0.05, 28 }, { "compass", 0.06, 0.05, 30 },
}

local function captainOf(area: any): any
	for _, round in area.rounds do
		if round.kind == "captain" then
			return Content.boss[round.boss]
		end
	end
	return nil
end

-- why this level cannot be entered yet, or nothing
local function shut(view: any, n: number): string?
	if n <= Levels.top(view) then
		return nil
	elseif n > Levels.cap(view.rebirths) then
		return if n <= Levels.cap(view.rebirths) + EACH then "Rebirth to open it" else "Two rebirths away"
	end
	return `Clear level {Levels.top(view)} first`
end

-- ───────────── left page: one level ─────────────

-- the ranks of loot that fall here, the most common ones, each on its stone with its share
local function falls(page: Frame, y: number, w: number, h: number, n: number, captain: any, open: boolean, roomy: boolean)
	local size = if roomy then 21 else 16
	Page.label(page, "Loot that falls here", Page.pad + 1, y, w)
	local shares: { { id: string, share: number } } = {}
	for rank, share in Loot.chances(n, "light") do
		table.insert(shares, { id = Content.ranks[rank].id, share = share })
	end
	table.sort(shares, function(a: any, b: any)
		return a.share > b.share
	end)
	local trophy = if captain then Loot.trophy(captain.id) else nil
	local count = if trophy then 3 else 4
	local cell = w / 4
	local top = y + (if roomy then 24 else 18)
	local tall = h - (if roomy then 24 else 18)
	for i = 1, count do
		local one = shares[i]
		if one and one.share >= 0.005 then
			local x = Page.pad + (i - 1) * cell
			Piece.rank(page, one.id, size * 1.6, at(0, x + size * 0.86, 0, top + tall / 2))
			Make.text(page, "number", size * 1.12, `{math.floor(one.share * 100 + 0.5)}%`, C.textOnPage, { Size = at(0, cell - size * 1.8, 0, tall), Position = at(0, x + size * 1.85, 0, top) })
		end
	end
	if trophy then
		-- what its captain leaves for sure
		local item = Content.lootItem[trophy]
		local x = Page.pad + 3 * cell
		local stone = Make.box(page, at(0, size * 1.7, 0, size * 1.7), at(0, x, 0, top + tall / 2 - size * 0.85), { Name = item.name })
		local deep = item.color:Lerp(C.ink, 0.55)
		Plate.gem(stone, UDim2.fromScale(0.5, 0.5), size * 1.9, C.goldDeep)
		Plate.gem(stone, UDim2.fromScale(0.5, 0.5), size * 1.7, deep, { ZIndex = 2 })
		local sign = Piece.sign(stone, trophy, size * 1.05, deep)
		sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, UDim2.fromScale(0.5, 0.5), 3
		Make.text(page, "label", size, item.name, if open then C.textOnPage else Page.quiet, { Size = at(0, cell - size * 1.9, 0, tall), Position = at(0, x + size * 1.95, 0, top), TextWrapped = true })
	end
end

-- how much Red Ink goes into the next run, from 0 to 5
local function redInk(page: Frame, y: number, w: number, h: number, roomy: boolean)
	local view = Link.State.view
	local now = view.chapters and view.chapters.curse or 0
	local size = if roomy then 21 else 16
	local red = Content.element.fire.main:Lerp(C.danger, 0.6)
	Make.text(page, "number", size, "Red Ink", C.textOnPage, { Size = at(0, w * 0.3, 0, size), Position = at(0, Page.pad, 0, y + h / 2 - size) })
	Make.text(page, "label", size * 0.92, if now == 0 then "No curse" else `+{math.floor(Chapters.richer * now * 100 + 0.5)}% loot luck`, Page.quiet, { Size = at(0, w * 0.4, 0, size), Position = at(0, Page.pad, 0, y + h / 2 + 1) })
	local each = math.min(h, (w * 0.64) / (Chapters.curses + 1))
	for n = 0, Chapters.curses do
		local b = Button.bare(page, at(0, each, 0, h), at(0, Page.pad + w - (Chapters.curses + 1 - n) * each, 0, y), function()
			Link.call(Link.Actions, "ask", "Curse", n)
		end)
		b.Name = "Curse" .. n
		local on = n <= now and (n > 0 or now == 0)
		Plate.gem(b, UDim2.fromScale(0.5, 0.5), each * 0.94, C.ink)
		Plate.gem(b, UDim2.fromScale(0.5, 0.5), each * 0.78, if on then (if n == 0 then C.goldDeep else red) else C.oldPage)
		Make.text(b, "number", each * 0.42, tostring(n), if on then C.white else Page.quiet, { TextXAlignment = CENTER, ZIndex = 3 })
	end
end

local function place(page: Frame, spread: any, clean: any, api: any, n: number)
	local view = Link.State.view
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local level = Levels.get(n)
	local area = level.area
	local magic = Content.element[area.element]
	local captain = captainOf(area)
	local closed = shut(view, n)
	local cleared = n <= (view.cleared or 0)
	local red = Chapters.open(view, "red")
	local gap = if roomy then 14 else 7
	local buttonH, askH, fallH, redH = if roomy then 66 else 47, if roomy then 58 else 41, if roomy then 66 else 42, if red then (if roomy then 54 else 40) else 0
	local tall = h - buttonH - askH - fallH - redH - (if red then 4 else 3) * gap

	local panel = Page.picture(page, roomy, w, tall, magic, Levels.name(n), if cleared then "Cleared. Its loot falls again" elseif closed then closed else area.line)
	if captain then
		local sign = Icon.draw(panel, Icon.ofElement(area.element), tall * 0.92, magic.deep:Lerp(magic.main, 0.5), magic.deep, magic.deep:Lerp(magic.main, 0.25))
		sign.AnchorPoint, sign.Position = MIDDLE, at(1, -tall * 0.5, 0.47, 0)
		-- the captain stays a shadow until you have beaten it here
		clean:add(Show.model(panel, "Bosses", captain.id, at(0, tall * 1.02, 1, 0), at(1, -tall * 0.98, 0, 2), { dark = not cleared, fade = 0.1 }))
	end
	local seal = if roomy then 25 else 18
	Page.chip(panel, `Level {n}`, C.goldPale, at(1, -seal * 2.5, 0, seal * 1.05), seal, seal * 3.6, { ZIndex = 4 })

	-- the power its first wave asks for
	local y = pad + tall + gap
	local need = level.base * Config.Steps.first
	local big = if roomy then 40 else 26
	Page.label(page, "Power needed", pad + 1, y, w / 2)
	local number = Make.word(page, "number", big, Fmt.number(need), C.textOnPage, { Position = at(0, pad, 0, y + (if roomy then 18 else 15)) })
	local word = Power.word(view.power, need)
	Page.chip(number, word, (C :: any)[string.lower(word)], at(1, if roomy then 48 else 38, 0.5, 0), if roomy then 21 else 17, if roomy then 44 else 36)
	Page.label(page, "Yours", pad + w * 0.62, y, w * 0.38)
	Make.word(page, "number", big, Fmt.number(view.power), if view.power >= need then C.easy:Lerp(C.ink, 0.45) else C.textOnPage, { Position = at(0, pad + w * 0.62, 0, y + (if roomy then 18 else 15)) })

	falls(page, y + askH + gap, w, fallH, n, captain, closed == nil, roomy)
	if red then
		redInk(page, y + askH + fallH + 2 * gap, w, redH, roomy)
	end

	local size, spot, text = at(0, w, 0, buttonH), at(0, pad, 0, h + pad - buttonH), if roomy then 32 else 24
	local Run = Link.Run
	if Run and Run.area and Run.level == n then
		Button.enable(Button.ink(page, "You are here", size, spot, function() end, { text = text, icon = "map", color = C.gold }), true)
	elseif closed and n > Levels.cap(view.rebirths) and view.canRebirth then
		Button.gold(page, "Rebirth", size, spot, function()
			api.open("rebirth")
		end, { text = text, icon = "rebirth" })
	elseif closed then
		Button.enable(Button.ink(page, closed, size, spot, function() end, { text = text * 0.85, icon = "lock", color = C.parchment }), false)
	else
		Button.gold(page, "Fight", size, spot, function()
			api.fight(n)
		end, { text = text, sound = "ui.slash" })
	end
end

-- ───────────── right page: the road ─────────────

-- the colour a place gives back to the page. Paper is too pale to see, its red shows instead
local function tint(magic: any, share: number): Color3
	return C.parchment:Lerp(if magic.id == "paper" then magic.deep else magic.main, share)
end
-- an uneven stain of colour with a few drops around it
local function stain(parent: Instance, x: number, y: number, size: number, color: Color3, seed: number)
	local rng = Random.new(seed)
	local function dot(dx: number, dy: number, r: number)
		Make.round(Make.box(parent, at(0, 2 * r, 0, 2 * r), at(0, x + dx, 0, y + dy), { AnchorPoint = MIDDLE, BackgroundColor3 = color }))
	end
	dot(0, 0, size / 2)
	for i = 1, 7 do
		local a = i / 7 * 6.28 + rng:NextNumber(-0.3, 0.3)
		dot(math.cos(a) * size * 0.42, math.sin(a) * size * 0.38, size * rng:NextNumber(0.12, 0.24))
		if i % 2 == 0 then
			dot(math.cos(a) * size * 0.72, math.sin(a) * size * 0.62, size * rng:NextNumber(0.03, 0.07))
		end
	end
end

-- the steps from one place to the next, dark where you have been
local function road(parent: Instance, i: number, w: number, h: number, scale: number, done: boolean)
	local a, b = PLACES[i - 1], PLACES[i]
	local x1, y1, x2, y2 = a.x * w, a.y * h, b.x * w, b.y * h
	local dx, dy = x2 - x1, y2 - y1
	local mx, my = (x1 + x2) / 2 - dy * b.bend, (y1 + y2) / 2 + dx * b.bend
	local long = math.sqrt(dx * dx + dy * dy)
	local steps = math.floor(long / (11 * scale))
	for step = 0, steps do
		local t = (step + 0.5) / (steps + 1)
		local u = 1 - t
		local x, y = u * u * x1 + 2 * u * t * mx + t * t * x2, u * u * y1 + 2 * u * t * my + t * t * y2
		local tx, ty = u * (mx - x1) + t * (x2 - mx), u * (my - y1) + t * (y2 - my)
		-- not under a stone and not under a name
		local clear = long * t > 28 * scale and long * u > 28 * scale
		for _, spot in { a, b } do
			clear = clear and not (math.abs(x - spot.x * w) < 44 * scale and y - spot.y * h > 18 * scale and y - spot.y * h < 46 * scale)
		end
		if clear then
			Make.smooth(Make.box(parent, at(0, 6.5 * scale, 0, 2.4 * scale), at(0, x, 0, y), {
				AnchorPoint = MIDDLE, Rotation = math.deg(math.atan2(ty, tx)), BackgroundColor3 = if done then C.textOnPage else C.goldDeep, BackgroundTransparency = if done then 0 else 0.45,
			}))
		end
	end
end

type Look = { rim: Frame, blade: Frame, name: TextLabel, open: boolean }

-- six levels and the rebirth after them. Returns what marks one of them
local function world(page: Frame, spread: any, top: number, first: number, onTap: (number) -> (), onRebirth: () -> ()): (number) -> ()
	local view = Link.State.view
	local pad = Page.pad
	local w, h = spread.w - 2 * pad, spread.h - pad - top
	local scale = math.clamp(math.min(w / 284, h / 250), 0.88, 1.55)
	local land = Make.box(page, at(0, w, 0, h), at(0, pad, 0, top), { Name = "World" })
	for _, l in LAND do
		local sign = Icon.draw(land, l[1] :: string, (l[4] :: number) * scale, C.oldPage:Lerp(C.goldDeep, 0.4), C.parchment)
		sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(l[2] :: number, l[3] :: number)
	end
	local cleared = view.cleared or 0
	for i = 2, #PLACES do
		road(land, i, w, h, scale, first + i - 2 <= cleared)
	end

	local looks: { [number]: Look } = {}
	for i = 1, EACH do
		local n = first + i - 1
		local level = Levels.get(n)
		local spot, magic = PLACES[i], Content.element[level.area.element]
		local x, y = spot.x * w, spot.y * h
		local open, done, newest = shut(view, n) == nil, n <= cleared, n == Levels.top(view)
		if open then
			stain(land, x, y, (if done then 80 else 52) * scale, tint(magic, if done then 0.55 else 0.36), i + first)
		end
		local b = Button.bare(land, at(0, 88 * scale, 0, 66 * scale), at(0, x - 44 * scale, 0, y - 26 * scale), function()
			onTap(n)
		end, nil, "ui.page")
		b.Name = `Level{n}`
		local middle = at(0.5, 0, 0.5, -7 * scale)
		local rim = Plate.gem(b, middle, 57 * scale, C.gold, { Visible = false, Name = "Rim" })
		Make.stroke(rim, C.ink, 1.4 * scale)
		local gem = Plate.gem(b, middle, 46 * scale, if open then magic.deep else C.oldPage, { ZIndex = 2, Name = "Gem" })
		Make.stroke(gem, if open then C.ink else C.goldDeep, 1.8 * scale)
		if open then
			Plate.gem(b, middle, 37 * scale, magic.main, { ZIndex = 2 })
		end
		local number = Make.text(b, "number", 21 * scale, tostring(n), if open then C.white else C.goldDeep, { Size = at(0, 60 * scale, 0, 24 * scale), Position = middle, AnchorPoint = MIDDLE, TextXAlignment = CENTER, ZIndex = 4 })
		if open then
			Make.outline(number, C.ink, 1.8)
		end
		local text = math.min(20, 15 * scale)
		local words = level.area.name
		local blade = Plate.blade(b, #words * text * 0.4 + 6, text * 1.35, at(0.5, 0, 1, -7 * scale), C.gold, { Visible = false, ZIndex = 3 })
		local name = Make.text(b, "number", text, words, if open then C.textOnPage else Page.quiet, { Size = at(1, 40, 0, text), Position = at(0, -20, 1, -7 * scale - text / 2), TextXAlignment = CENTER, ZIndex = 5 })
		looks[n] = { rim = rim, blade = blade, name = name, open = open }
		if done then
			local mark = Plate.gem(b, at(0.5, 22 * scale, 0.5, -25 * scale), 15 * scale, C.gold, { ZIndex = 4 })
			Make.stroke(mark, C.ink, 1.5 * scale)
		elseif newest then
			-- the one to beat next breathes
			Motion.sway(gem, 0.7, { BackgroundColor3 = C.gold })
			Burst.motes(b, magic.main, 3)
		end
		-- a flag over the level you are in
		local Run = Link.Run
		if Run and Run.area and Run.level == n then
			local flag = Make.box(b, at(0, 24 * scale, 0, 30 * scale), at(0.5, 0, 0.5, -34 * scale), { AnchorPoint = MIDDLE, ZIndex = 6, Name = "You" })
			Icon.draw(flag, "map", 26 * scale, C.danger, C.pageWhite)
			Motion.sway(flag, 0.6, { Position = at(0.5, 0, 0.5, -39 * scale) })
		end
	end

	-- the rebirth closes the page
	local last = PLACES[EACH + 1]
	local past, ready = first + EACH - 1 < Levels.cap(view.rebirths), view.canRebirth == true and first + EACH - 1 == Levels.cap(view.rebirths)
	local gate = Button.bare(land, at(0, 88 * scale, 0, 70 * scale), at(0, last.x * w - 44 * scale, 0, last.y * h - 28 * scale), onRebirth, nil, "ui.page")
	gate.Name = "Rebirth"
	local middle = at(0.5, 0, 0.5, -8 * scale)
	if ready then
		stain(land, last.x * w, last.y * h, 80 * scale, C.parchment:Lerp(C.gold, 0.6), first)
		gate.ZIndex = 2
		Burst.motes(gate, C.gold, 5)
	end
	Plate.gem(gate, middle, 60 * scale, C.ink)
	Plate.gem(gate, middle, 52 * scale, if past or ready then C.gold else C.oldPage, { ZIndex = 2 })
	local sign = Icon.draw(gate, "rebirth", 27 * scale, if past or ready then C.ink else C.goldDeep, if past or ready then C.gold else C.oldPage)
	sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, middle, 3
	if ready and Motion.idle() then
		Motion.sway(sign, 0.8, { Rotation = 12 })
	end
	local text = math.min(20, 15 * scale)
	Make.text(gate, "number", text, if past then "Reborn" else "Rebirth", if ready then C.textOnPage else Page.quiet, { Size = at(1, 40, 0, text), Position = at(0, -20, 1, -7 * scale - text / 2), TextXAlignment = CENTER, ZIndex = 5 })

	return function(chosen: number)
		for n, look in looks do
			local on = n == chosen
			look.rim.Visible, look.blade.Visible = on, on
			look.name.TextColor3 = if on then C.parchment elseif look.open then C.textOnPage else Page.quiet
			if on then
				Motion.pop(look.rim, 0.7)
			end
		end
	end
end

function Map.build(spread: any, clean: any, api: any, detail: any?)
	local State, Run = Link.State, Link.Run
	if not State or not State.view then
		return
	end
	local view = State.view
	local chosen: number = if type(detail) == "number" then detail
		elseif Run and Run.area and Run.level then Run.level
		elseif type(detail) == "string" and Content.area[detail] then Levels.of(view, detail) or Levels.top(view)
		else Levels.top(view)
	local sheet = (chosen - 1) // EACH -- 0 = levels 1 to 6
	local left, right = Clean.new(), Clean.new()
	clean:add(function()
		left:clean()
		right:clean()
	end)
	local mark: (number) -> () = function() end

	local function draw(again: boolean)
		left:clean()
		local new = left:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Level" }))
		place(new, spread, left, api, chosen)
		if again then
			new.Position = at(0, 0, 0, 7)
			Motion.to(new, "normal", { Position = UDim2.new() })
		end
	end
	local pad, roomy = Page.pad, spread.roomy
	local w = spread.w - 2 * pad
	local function turn()
		right:clean()
		local page = right:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Road" }))
		local first = sheet * EACH + 1
		-- the levels on this page, and the way to the others
		local size, arrow = if roomy then 42 else 28, if roomy then 54 else 42
		local top = if roomy then 74 else 46
		Page.title(page, `Levels {first} to {first + EACH - 1}`, pad, if roomy then 18 else 10, size, w - 2 * arrow)
		local last = Levels.cap(State.view.rebirths) // EACH -- one page past what is open, to look ahead
		for i, side in { "left", "right" } do
			local to = sheet + (if i == 1 then -1 else 1)
			local b = Button.color(page, "", at(0, arrow - 6, 0, arrow - 4), at(0, pad + w - (3 - i) * arrow + 6, 0, if roomy then 13 else 5), spread.color, function()
				sheet = to
				turn()
			end, { sound = "ui.page" })
			b.Name = side
			local face = b:FindFirstChild("Paint", true) :: Frame
			local sign = Icon.draw(face, side, arrow * 0.42, Make.over(spread.color), spread.color)
			sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.5)
			Button.enable(b, to >= 0 and to <= last)
		end
		mark = world(page, spread, top, first, function(n: number)
			if n ~= chosen then
				chosen = n
				mark(n)
				draw(true)
			end
		end, function()
			api.open("rebirth")
		end)
		mark(chosen)
	end
	turn()
	draw(false)
	clean:add(State.on("*", function(_, old)
		if old.cleared ~= nil or old.level ~= nil or old.rebirths ~= nil or old.canRebirth ~= nil then
			turn()
			draw(false)
		elseif old.power ~= nil or old.chapters ~= nil then
			draw(false)
		end
	end))
end

return Map
