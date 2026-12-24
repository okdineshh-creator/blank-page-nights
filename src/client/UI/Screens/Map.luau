--!strict
-- The map. Right page: the world as an ink drawing that gets its colour back place by place.
-- Left page: the place you tapped, who rules it, what hides there and the way in.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Economy = require(Rules:WaitForChild("Economy"))
local Power = require(Rules:WaitForChild("Power"))
local Rounds = require(Rules:WaitForChild("Rounds"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Bar = require(Parts.Bar)
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Card = require(Parts.Card)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Plate = require(Parts.Plate)
local Show = require(Parts.Show)

local C = Theme.Color
local at = Fit.at
local CENTER = Enum.TextXAlignment.Center
local MIDDLE = Vector2.new(0.5, 0.5)

local Map = {}

-- where each place lies on the page (share of width and height), and how the road bends on the way to it
local PLACES: { [number]: { x: number, y: number, bend: number } } = {
	{ x = 0.17, y = 0.80, bend = 0 }, { x = 0.50, y = 0.86, bend = 0.10 }, { x = 0.83, y = 0.75, bend = 0.12 }, { x = 0.62, y = 0.53, bend = -0.14 },
	{ x = 0.23, y = 0.53, bend = -0.10 }, { x = 0.17, y = 0.23, bend = 0.16 }, { x = 0.50, y = 0.18, bend = -0.10 }, { x = 0.83, y = 0.26, bend = 0.10 },
}
local LAND = { -- small drawings between the places: sign, x, y, size
	{ "hills", 0.39, 0.69, 34 }, { "trees", 0.68, 0.93, 26 }, { "trees", 0.34, 0.95, 22 }, { "peaks", 0.93, 0.55, 34 }, { "flood", 0.44, 0.42, 26 }, { "flood", 0.80, 0.42, 22 },
	{ "clouds", 0.07, 0.40, 30 }, { "peaks", 0.33, 0.09, 30 }, { "hills", 0.68, 0.07, 30 }, { "compass", 0.93, 0.06, 30 },
}

-- ───────────── what the server would say ─────────────
local function captainOf(area: any): any
	for _, round in area.rounds do
		if round.kind == "captain" then
			return Content.boss[round.boss]
		end
	end
	return nil
end

-- what stands in the way of this place, or nothing
local function shut(view: any, area: any): string?
	if not area.open then
		return "Still sealed"
	end
	local before = Content.areas[area.order - 1]
	local save = before and view.areas[before.id]
	if before and not (save and save.captain > 0) then
		return `Beat {captainOf(before).name} first`
	end
	return nil
end

-- the power this place asks for where you would start
local function asks(view: any, area: any): number
	local save = view.areas[area.id]
	if #area.rounds == 0 then
		return area.base
	elseif not save or not save.open then
		return Rounds.barrier(area).recommended
	end
	local n = Rounds.count(area)
	if save.captain == 0 then
		return Rounds.get(area, math.clamp(math.floor(save.colour / 100 * n + 0.5) + 1, 1, n)).recommended
	end
	local best = Rounds.get(area, 1).recommended
	for loop = 2, save.depth do
		local need = Rounds.get(area, (loop - 1) * n + 1).recommended
		if need <= view.power then
			best = need
		end
	end
	return best
end

-- ───────────── left page: one place ─────────────
local function place(page: Frame, spread: any, clean: any, api: any, area: any)
	local view = Link.State.view
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local save = view.areas[area.id]
	local magic = Content.element[area.element]
	local captain = captainOf(area)
	local closed = shut(view, area)
	local tall = math.floor(h * (if roomy then 0.46 else 0.45))

	local panel = Plate.panel(page, at(0, w, 0, tall), at(0, pad, 0, pad), if area.open then magic.deep else C.oldPage)
	panel.ClipsDescendants = true
	if area.open then
		Motion.turn(Plate.rays(panel, UDim2.fromScale(1.5, 1.7), UDim2.fromScale(0, -0.4), magic.main, 0.38, 6), 70)
		Burst.motes(panel, magic.light, 8)
	else
		Plate.hatch(panel, UDim2.fromScale(1, 1), UDim2.new(), C.goldDeep, 0.28, 8, 45)
	end
	if captain then
		local sign = Icon.draw(panel, Icon.ofElement(area.element), tall * 0.92, magic.deep:Lerp(magic.main, 0.5), magic.deep, magic.deep:Lerp(magic.main, 0.25))
		sign.AnchorPoint, sign.Position = MIDDLE, at(1, -tall * 0.5, 0.47, 0)
		-- the captain stays a shadow until you have beaten it once
		local beaten = save ~= nil and save.captain > 0
		clean:add(Show.model(panel, "Bosses", captain.id, at(0, tall * 1.02, 1, 0), at(1, -tall * 0.98, 0, 2), { dark = not beaten, fade = 0.1 }))
	else
		local sign = Icon.draw(panel, "lock", tall * 0.42, C.goldDeep, C.oldPage)
		sign.AnchorPoint, sign.Position = MIDDLE, at(1, -tall * 0.42, 0.44, 0)
	end
	local shade = Make.box(panel, UDim2.fromScale(1, 0.55), UDim2.fromScale(0, 0.45), { BackgroundColor3 = C.ink, ZIndex = 2 })
	Make.fade(shade, 90, { 0, 0, 1, 0.8 })
	local letters = if roomy then 56 else 37
	Page.loud(panel, "title", letters, area.name, C.white, { Size = at(1, -20, 0, letters), Position = at(0, 11, 1, -letters - (if roomy then 32 else 23)), ZIndex = 3 })
	Page.loud(panel, "label", if roomy then 21 else 16, if area.open then area.line else area.sealedText or area.line, C.goldPale, { Size = at(1, -20, 0, 24), Position = at(0, 12, 1, if roomy then -33 else -26), ZIndex = 3 })

	-- power it asks for, and how much colour is back
	local y = pad + tall + (if roomy then 16 else 8)
	local need = asks(view, area)
	local big = if roomy then 40 else 27
	Page.label(page, "Power needed", pad + 1, y, w / 2)
	local number = Make.word(page, "number", big, Fmt.number(need), C.textOnPage, { Position = at(0, pad, 0, y + 15) })
	local word = Power.word(view.power, need)
	local chip = Page.chip(number, word, (C :: any)[string.lower(word)], at(1, 38, 0.5, 0), if roomy then 21 else 17, if roomy then 44 else 36)
	chip.Visible = area.open
	local half = w * 0.44
	local colour = if save then save.colour else 0
	if area.open then
		Page.label(page, if colour >= 100 then "All colour is back" else `{math.floor(colour)}% in colour`, pad + w - half, y, half)
		local bar = Bar.new(page, half, if roomy then 18 else 14, at(0, pad + w - half, 0, y + (if roomy then 26 else 21)), { color = magic.main, light = magic.light })
		bar:set(0, true)
		bar:set(colour / 100)
	end

	-- who and what lives here
	local rowY = y + big + (if roomy then 34 else 21)
	local buttonH = if roomy then 62 else 46
	local rowH = h + pad - buttonH - (if roomy then 16 else 7) - rowY
	local finds: { any } = {}
	if captain then
		local book = Content.book[captain.book]
		table.insert(finds, { kind = "Grimoires", id = book.id, name = book.name, magic = Content.element[book.element], met = view.books[book.id] ~= nil, how = `{captain.name} may drop this book` })
	end
	for _, id in if area.open then area.wild else {} do
		local beast = Content.beast[id]
		table.insert(finds, { kind = "Beasts", id = id, name = beast.name, magic = Content.element[beast.element], met = (view.wild[id] or 0) > 0, how = "A wild beast. It comes after the captain" })
	end
	if area.open and #finds > 0 then
		local each = math.min(rowH * (if roomy then 1.25 else 1.02), (w - 8 * (#finds - 1)) / #finds)
		for i, find in finds do
			Card.new(page, clean, {
				kind = find.kind, id = find.id, x = pad + (i - 1) * (each + 8), y = rowY, w = each, h = rowH, magic = find.magic,
				name = if roomy then find.name else nil, met = find.met, wait = 0.05 * i, still = true,
			}, function()
				api.toast(if find.met then find.name else find.how, "plain")
			end)
		end
		local used = #finds * (each + 8)
		if captain and w - used > 60 then
			local beaten = if save then save.captain else 0
			local x, room = pad + used + 4, w - used - 4
			Make.text(page, "number", if roomy then 24 else 18, captain.name, C.textOnPage, { Size = at(0, room, 0, 24), Position = at(0, x, 0, rowY + rowH / 2 - 23), TextTruncate = Enum.TextTruncate.AtEnd })
			Make.text(page, "label", if roomy then 20 else 16, if beaten > 0 then `Beaten {Fmt.number(beaten)} times` else "Rules this place", Page.quiet, { Size = at(0, room, 0, 20), Position = at(0, x, 0, rowY + rowH / 2 + 1), TextTruncate = Enum.TextTruncate.AtEnd })
		end
	elseif not area.open then
		Make.text(page, "body", if roomy then 22 else 17, "This part of the story opens later.", C.textOnPage, { Size = at(0, w, 0, rowH), Position = at(0, pad, 0, rowY), TextWrapped = true })
	end

	local size, spot = at(0, w, 0, buttonH), at(0, pad, 0, h + pad - buttonH)
	local here = Link.Run and Link.Run.area == area.id
	if closed or here then
		local b = Button.ink(page, if here then "You are here" else closed :: string, size, spot, function()
			if not here then
				Link.sound("ui.no")
			end
		end, { text = if roomy then 26 else 20, icon = if here then "map" else "lock", color = if here then C.gold else C.parchment })
		Button.enable(b, here)
	else
		Button.gold(page, if save and save.open then "Enter" else "Break the barrier", size, spot, function()
			api.enter(area.id)
		end, { text = if roomy then 32 else 24, sound = "ui.take" })
	end
end

-- ───────────── right page: the world ─────────────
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
		local r = size * rng:NextNumber(0.12, 0.24)
		dot(math.cos(a) * size * 0.42, math.sin(a) * size * 0.38, r)
		if i % 2 == 0 then
			dot(math.cos(a) * size * 0.72, math.sin(a) * size * 0.62, size * rng:NextNumber(0.03, 0.07))
		end
	end
end

-- is this spot on the name under a place?
local function onName(x: number, y: number, spot: any, name: string, w: number, h: number, scale: number): boolean
	local dy = y - spot.y * h
	return math.abs(x - spot.x * w) < (#name * 3.2 + 7) * scale and dy > 20 * scale and dy < 44 * scale
end
local function road(parent: Instance, i: number, w: number, h: number, scale: number, done: boolean)
	local a, b, bend = PLACES[i - 1], PLACES[i], PLACES[i].bend
	local from, to = Content.areas[i - 1].name, Content.areas[i].name
	local x1, y1, x2, y2 = a.x * w, a.y * h, b.x * w, b.y * h
	local dx, dy = x2 - x1, y2 - y1
	local mx, my = (x1 + x2) / 2 - dy * bend, (y1 + y2) / 2 + dx * bend
	local long = math.sqrt(dx * dx + dy * dy)
	local steps = math.floor(long / (11 * scale))
	for i = 0, steps do
		local t = (i + 0.5) / (steps + 1)
		local u = 1 - t
		local x, y = u * u * x1 + 2 * u * t * mx + t * t * x2, u * u * y1 + 2 * u * t * my + t * t * y2
		local tx, ty = u * (mx - x1) + t * (x2 - mx), u * (my - y1) + t * (y2 - my)
		if long * t > 24 * scale and long * u > 24 * scale and not onName(x, y, a, from, w, h, scale) and not onName(x, y, b, to, w, h, scale) then
			Make.smooth(Make.box(parent, at(0, 6.5 * scale, 0, 2.2 * scale), at(0, x, 0, y), {
				AnchorPoint = MIDDLE, Rotation = math.deg(math.atan2(ty, tx)), BackgroundColor3 = if done then C.textOnPage else C.goldDeep, BackgroundTransparency = if done then 0 else 0.45,
			}))
		end
	end
end

local function world(spread: any, clean: any, chosen: string, onTap: (string) -> ()): (string) -> ()
	local page, view = spread.right, Link.State.view
	local pad = Page.pad
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local scale = math.clamp(math.min(w / 284, h / 285), 0.9, 1.5)
	local land = Make.box(page, at(0, w, 0, h), at(0, pad, 0, pad), { Name = "World" })
	for _, l in LAND do
		local sign = Icon.draw(land, l[1] :: string, (l[4] :: number) * scale, C.oldPage:Lerp(C.goldDeep, 0.4), C.parchment)
		sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(l[2] :: number, l[3] :: number)
	end
	for i = 2, #Content.areas do
		local save = view.areas[Content.areas[i - 1].id]
		road(land, i, w, h, scale, save ~= nil and save.captain > 0)
	end

	local rims: { [string]: { rim: Frame, blade: Frame, name: TextLabel } } = {}
	for i, area in Content.areas do
		local spot, save, magic = PLACES[i], view.areas[area.id], Content.element[area.element]
		local x, y = spot.x * w, spot.y * h
		local closed = shut(view, area) ~= nil
		if save and save.open then
			stain(land, x, y, (44 + 34 * save.colour / 100) * scale, tint(magic, 0.32 + 0.26 * save.colour / 100), i)
		end
		local b = Button.bare(land, at(0, 92 * scale, 0, 66 * scale), at(0, x - 46 * scale, 0, y - 26 * scale), function()
			onTap(area.id)
		end, nil, "ui.page")
		b.Name = area.name
		local middle = at(0.5, 0, 0.5, -7 * scale)
		local rim = Plate.gem(b, middle, 54 * scale, C.gold, { Visible = false, Name = "Rim" })
		Make.stroke(rim, C.ink, 1.4 * scale)
		local gem = Plate.gem(b, middle, 43 * scale, if closed then C.oldPage else magic.deep, { ZIndex = 2, Name = "Gem" })
		Make.stroke(gem, if closed then C.goldDeep else C.ink, 1.8 * scale)
		local icon = if area.open then Icon.ofElement(area.element) else "lock"
		local sign = Icon.draw(b, icon, 20 * scale, if closed then C.goldDeep else magic.light, if closed then C.oldPage else magic.deep, if closed then C.goldDeep else magic.main)
		sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, middle, 3
		local size = math.min(21, 15 * scale)
		local blade = Plate.blade(b, #area.name * size * 0.4 + 6, size * 1.35, at(0.5, 0, 1, -8 * scale), C.gold, { Visible = false, ZIndex = 3 })
		local name = Make.text(b, "number", size, area.name, if closed then Page.quiet else C.textOnPage, { Size = at(1, 40, 0, size), Position = at(0, -20, 1, -8 * scale - size / 2), TextXAlignment = CENTER, ZIndex = 5 })
		rims[area.id] = { rim = rim, blade = blade, name = name }
		if save and save.colour >= 100 then
			local done = Plate.gem(b, at(0.5, 20 * scale, 0.5, -24 * scale), 13 * scale, C.gold, { ZIndex = 4 })
			Make.stroke(done, C.ink, 1.5 * scale)
		end
		-- a marker over the place you are in
		if Link.Run and Link.Run.area == area.id then
			local flag = Make.box(b, at(0, 24 * scale, 0, 30 * scale), at(0.5, 0, 0.5, -34 * scale), { AnchorPoint = MIDDLE, ZIndex = 6, Name = "You" })
			Icon.draw(flag, "map", 26 * scale, C.danger, C.pageWhite)
			Motion.sway(flag, 0.6, { Position = at(0.5, 0, 0.5, -39 * scale) })
		end
	end
	local function mark(id: string)
		for name, look in rims do
			local on = name == id
			look.rim.Visible, look.blade.Visible = on, on
			local area = Content.area[name]
			look.name.TextColor3 = if on then C.parchment elseif shut(view, area) then C.goldDeep else C.textOnPage
			if on then
				Motion.pop(look.rim, 0.7)
			end
		end
	end
	mark(chosen)
	return mark
end

function Map.build(spread: any, clean: any, api: any, detail: any?)
	local State = Link.State
	if not State or not State.view then
		return
	end
	local here = Link.Run and Link.Run.area
	local chosen: string = if type(detail) == "string" and Content.area[detail] then detail elseif here and Content.area[here] then here else Economy.bestArea(State.view).id
	local mark: (string) -> ()
	local inner = Clean.new()
	clean:add(function()
		inner:clean()
	end)
	local box: Frame? = nil
	local function draw(again: boolean)
		inner:clean()
		if box then
			box:Destroy()
		end
		local new = Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Place" })
		box = new
		place(new, spread, inner, api, Content.area[chosen])
		if again then
			new.Position = at(0, 0, 0, 7)
			Motion.to(new, "normal", { Position = UDim2.new() })
		end
	end
	mark = world(spread, clean, chosen, function(id)
		if id ~= chosen then
			chosen = id
			mark(id)
			draw(true)
		end
	end)
	draw(false)
	clean:add(State.on("areas", function()
		draw(false)
	end))
end

return Map
