--!strict
-- Power Level Grinding. Right page: the stations of one level, four free ones above, below them three for a little Robux and
-- the golden one, each with its number as large as it gets. Left page: the chosen one, the power it earns, what it finds, and
-- one button.
-- Numbers come from Rules/Yard, the words on the signs from Parts/Posts.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Gifts = require(Shared:WaitForChild("Rules"):WaitForChild("Gifts"))
local Yard = require(Shared:WaitForChild("Rules"):WaitForChild("Yard"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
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
local Posts = require(Parts.Posts)
local Price = require(Parts.Price)
local Show = require(Parts.Show)
local Places = require(script.Parent.Places)

local C = Theme.Color
local at = Fit.at
local MIDDLE, CENTER, RIGHT = Vector2.new(0.5, 0.5), Enum.TextXAlignment.Center, Enum.TextXAlignment.Right


local Train = {}

-- the stations side by side: one group for every level, and one for the rebirths at the end
type Group = { word: string, rows: { Posts.Row } }
local function groups(view: any): { Group }
	local list: { Group } = {}
	local of: { [string]: Group } = {}
	for _, row in Posts.all(view) do
		local word = if row.kind == "rebirth" then "Rebirths" else `Level {row.level}`
		if not of[word] then
			of[word] = { word = word, rows = {} }
			table.insert(list, of[word])
		end
		table.insert(of[word].rows, row)
	end
	return list
end

-- ───────────── left page: the chosen station ─────────────
-- whoever fights for you there runs against the number again and again
local function scene(panel: Frame, inner: any, view: any, row: Posts.Row, wide: number, tall: number)
	local magic, size, now = Posts.look(row).magic, math.min(tall * 0.9, wide * 0.52), Posts.using(view, row)
	local words = Posts.times(row)
	local big = math.min(tall * 0.5, wide * 0.94 / #words)
	local number = Page.loud(panel, "number", big, words, if now then C.goldPale else C.white, { Size = at(0.62, 0, 0, tall * 0.5), Position = UDim2.fromScale(0.7, 0.38), AnchorPoint = MIDDLE, TextXAlignment = CENTER, ZIndex = 3, Name = "Times" })
	Motion.pop(number, 1.2)
	local fighter = Make.box(panel, at(0, size, 0, size), UDim2.fromScale(0.24, 0.42), { AnchorPoint = MIDDLE, Name = "Fighter", ZIndex = 2 })
	local beast = Content.beast[view.beast]
	inner:add(Show.model(fighter, if beast then "Beasts" else "Grimoires", if beast then view.beast else view.book, UDim2.fromScale(1, 1), UDim2.new(), {}))
	if not now or not Motion.idle() then
		return
	end
	local waited = 0
	Motion.each(fighter, function(dt)
		waited += dt
		if waited > Yard.pulse(row.target) then
			waited = 0
			Motion.to(fighter, "quick", { Position = UDim2.fromScale(0.4, 0.4) })
			task.delay(0.13, function()
				if fighter.Parent then
					Burst.sparks(panel, UDim2.fromScale(0.6, 0.4), magic.light, { count = 8, reach = size * 0.55, size = 8, z = 4 })
					Motion.beat(number, 1.14)
					Motion.to(fighter, "normal", { Position = UDim2.fromScale(0.24, 0.42) })
				end
			end)
		end
	end)
end

-- Three numbers below the picture: the power of a minute, of an hour (or since you began, that one runs), and the rank of
-- the emblem that turns up every minute. A tap on the last one shows every exact chance
local function earns(page: Frame, view: any, api: any, row: Posts.Row, y: number, w: number, h: number, roomy: boolean)
	local here, now = Posts.using(view, row), view.training
	local magic, gap = Posts.look(row).magic, if roomy then 10 else 5
	local rate = if here then now.rate or 0 else Yard.rate(view, row.id, "")
	local big, small = if roomy then 38 else 25, if roomy then 20 else 15
	local each = (w - 2 * gap) / 3
	local likely: Posts.Find
	for _, one in Posts.finds(view, row) do
		likely = if not likely or one.units > likely.units then one else likely
	end
	local rank = Content.rank[likely.rank]
	local function cell(i: number, word: string, text: string, color: Color3, fill: Color3, parent: Instance): TextLabel
		local box = Plate.panel(parent, if i == 3 then UDim2.fromScale(1, 1) else at(0, each, 0, h), if i == 3 then UDim2.new() else at(0, Page.pad + (i - 1) * (each + gap), 0, y), fill, 1.6)
		box.Name = word
		Page.loud(box, "label", math.min(small, each / #word / 0.44), word, C.parchment, { Size = at(1, 0, 0, small + 1), Position = at(0, 7, 0.5, -small - (if roomy then 9 else 6)) })
		-- the burning stone stands before every number that is power
		local stone = if i < 3 then big * 0.86 else 0
		local letters = math.min(big, (each - stone - 12) / #text / 0.5)
		if i < 3 then
			Icon.draw(box, "power", stone, C.gold, C.ink).Position = at(0, 4, 0.5, -5 + (big - stone) / 2)
		end
		return Page.loud(box, "number", letters, text, color, { Size = at(1, 0, 0, big), Position = at(0, 7 + stone, 0.5, -5) })
	end
	cell(1, "Power / min", "+" .. Fmt.number(rate), C.goldPale, magic.deep, page)
	local sum = if here then now.earned or 0 else rate * 60
	local running = cell(2, if here then "Power earned" else "Power / hour", "+" .. Fmt.number(sum), C.white, C.ink, page)
	if here then
		Motion.each(running, function(_, t)
			running.Text = "+" .. Fmt.number(sum + t * rate / 60)
		end)
	end
	local b = Button.bare(page, at(0, each, 0, h), at(0, Page.pad + 2 * (each + gap), 0, y), function()
		api.open("chances", "station:" .. row.id)
	end, nil, "ui.page")
	b.Name = "Details"
	local found = if here and now.found then now.found.n else 0
	cell(3, if found > 0 then "Emblems" else "Likely loot", if found > 0 then tostring(found) else `Rank {rank.name}`, if found > 0 then C.white else rank.color, C.ink, b)
	local info = Icon.draw(b, "info", if roomy then 22 else 15, C.goldPale, C.ink)
	info.AnchorPoint, info.Position, info.ZIndex = Vector2.new(1, 0), at(1, -6, 0, 6), 5
end

-- a ring around the target asks for a strike in time. This says how much that brings, and glows with it
local function warmth(panel: Frame, view: any, row: Posts.Row, roomy: boolean)
	local heat, size = if Posts.using(view, row) then view.training.heat or 0 else 0, if roomy then 20 else 15
	local words = if Posts.using(view, row) then string.format("Training  ×%.2f", Yard.warm(heat)) elseif row.open then "Ready to train" else "Preview"
	local wide = #words * size * 0.42 + size * 0.7
	Page.chip(panel, words, if heat > 0 then C.gold:Lerp(C.danger, heat / Yard.heat.steps * 0.6) else C.goldPale, at(1, -wide / 2 - size, 0, size * 1.1), size, wide, { ZIndex = 4 })
end

-- how well the beast at your side is trained by now
local function trained(page: Frame, view: any, row: Posts.Row, y: number, w: number, roomy: boolean)
	local pad, small = Page.pad, if roomy then 21 else 16
	local beast, own = Content.beast[view.beast], view.beasts[view.beast]
	if not beast or not own then
		Make.text(page, "label", small, "Your book can train alone", Page.quiet, { Size = at(0, w, 0, small + 2), Position = at(0, pad, 0, y) })
		return
	end
	local level, have, need = Yard.beastLevel(own)
	Make.text(page, "label", small, `{Gifts.beastName(beast.id, own)}, trained to {level}`, C.textOnPage, { Size = at(0, w * 0.8, 0, small + 2), Position = at(0, pad, 0, y), TextTruncate = Enum.TextTruncate.AtEnd })
	Make.text(page, "number", small, string.format("x%.2f", Yard.beastTimes(own)), Page.quiet, { Size = at(0, w * 0.2, 0, small + 2), Position = at(0, pad + w * 0.8, 0, y), TextXAlignment = RIGHT })
	Bar.new(page, w, if roomy then 17 else 12, at(0, pad, 0, y + small + (if roomy then 9 else 4)), { color = Posts.look(row).magic.main, border = 1.8 }):set(have / need, true)
end

local function left(page: Frame, spread: any, inner: any, api: any, row: Posts.Row)
	local view = Link.State.view
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local look = Posts.look(row)
	local buttonH, gap = if roomy then 70 else 50, if roomy then 12 else 6
	local infoH, trainH = if roomy then 84 else 54, if roomy then 54 else 34
	local tall = h - buttonH - infoH - trainH - 3 * gap
	local place = if row.kind == "rebirth" then `Rebirth {row.rebirth}` else `Level {row.level}`
	local hint = if Posts.using(view,row) then `Match the rings for up to {Yard.heat.most}x power`
		elseif row.open then "Earn power automatically"
		elseif row.price then place .. "  •  Optional" else row.need
	local panel = Page.picture(page, roomy, w, tall, look.magic, Posts.name(row), hint)
	scene(panel, inner, view, row, w, tall)
	warmth(panel, view, row, roomy)
	local y = pad + tall + gap
	earns(page, view, api, row, y, w, infoH, roomy)
	y += infoH + gap
	trained(page, view, row, y, w, roomy)

	local size, spot, text = at(0, w, 0, buttonH), at(0, pad, 0, h + pad - buttonH), if roomy then 32 else 24
	local word = Posts.state(view, row)
	if Posts.using(view, row) then
		local half = (w - gap) / 2
		Button.gold(page, if Places.grinding() then "See rings" else "Visit yard", at(0,half,0,buttonH), spot, function()
			if Places.grinding() then api.close() else api.visit("grind") end
		end, { text = text, icon = "train" })
		Button.color(page, "Stop", at(0,half,0,buttonH), spot + at(0,half+gap,0,0), C.danger, function()
			Link.call(Link.Actions, "ask", "Train", "", "")
		end, { text = text })
	elseif row.open then
		-- far away from the stations a second button leads to them
		local half = if Places.grinding() then w else (w - gap) / 2
		Button.gold(page, if view.training then "Switch" else "Start training", at(0, half, 0, buttonH), spot, function()
			Link.sound("ui.perfect")
			Link.call(Link.Actions, "ask", "Train", row.id, "")
		end, { text = text, icon = if half == w then "train" else nil })
		if half < w then
			Button.color(page, "Visit yard", at(0, half, 0, buttonH), spot + at(0, half + gap, 0, 0), spread.color, function()
				api.visit("grind")
			end, { text = text })
		end
	elseif Posts.sells(view, row) then
		local b = Button.gold(page, "Buy", size, spot, function()
			Link.call(Link.Actions, "ask", "BuyStation", row.id)
		end, { text = text })
		local words = b:FindFirstChild("Words", true) :: TextLabel
		Price.of(Content.shopItem[row.item :: string], function(robux)
			words.Text = if view.noCharge then "Claim free" else `Buy for {Price.word(robux)}`
		end)
	else
		Button.enable(Button.ink(page, word, size, spot, function() end, { text = text, icon = "lock" }), false)
	end
end

-- ───────────── right page: one level ─────────────
local function cell(page: Frame, view: any, row: Posts.Row, x: number, y: number, w: number, h: number, on: boolean, wait: number, fn: () -> ())
	local look, now = Posts.look(row), Posts.using(view, row)
	local bright = row.open or Posts.sells(view, row)
	local b = Button.bare(page, at(0, w, 0, h), at(0, x, 0, y), fn)
	b.Name = row.id
	local face = if now or on then look.magic.deep else C.ink:Lerp(if bright then look.magic.deep else C.night,0.45)
	local panel = Plate.panel(b, UDim2.fromScale(1, 1), UDim2.new(), face, 2)
	panel.ClipsDescendants = true
	local accent = if on or now then C.goldPale elseif bright then look.color else C.textQuiet
	if on or now then
		Plate.rays(panel, at(0,w*3,0,w*3),at(0.5,-w*1.5,0.45,-w*1.5),look.magic.main,0.2,7)
	end
	Make.box(panel, at(1,-10,0,1), at(0,5,0,4), {BackgroundColor3=accent,BackgroundTransparency=0.36})
	local size = math.clamp(h*0.21,13,24)
	local symbol = if now then "train" elseif row.open then (if on then "check" else "power") elseif bright then "crown" else "lock"
	local stamp = Icon.draw(panel,symbol,size,accent,face)
	stamp.AnchorPoint,stamp.Position = MIDDLE,at(0.5,0,0.21,0)
	local edge = panel:FindFirstChildOfClass("UIStroke") :: UIStroke
	if on then
		edge.Color, edge.Thickness = C.gold, math.max(2, 3.6 * Fit.unit)
		b.ZIndex = 3
	end
	local words = Posts.times(row)
	local big = math.min(h * 0.32, w * 0.4, w / #words / 0.52)
	local number = Page.loud(panel, "number", big, words, if now then C.gold elseif bright then C.white else C.oldPage, { Size = at(1, 0, 0, big), Position = at(0, 0, 0.49, -big / 2), TextXAlignment = CENTER, ZIndex = 3 })
	if now and Motion.idle() then
		Motion.sway(number, 0.5, { TextSize = Fit.px(big * 1.12) })
	end
	local word, tone = Posts.state(view, row)
	local small = math.clamp(h * 0.19, 13, 22)
	if now then
		word = "Training"
	elseif word == "" then
		word, tone = if on then "Selected" else "Free", C.goldPale
	end
	Page.loud(panel, "label", math.min(small, (w - 4) / #word / 0.48), word, tone, { Size = at(1, 0, 0, small), Position = at(0, 0, 1, -small - h * 0.09), TextXAlignment = CENTER, ZIndex = 3 })
	if wait > 0 then
		Motion.arrive(b, wait)
	end
end

function Train.build(spread: any, clean: any, api: any, detail: any?)
	local State = Link.State
	if not State or not State.view then
		return
	end
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local top = Page.tabs(spread.right, Page.teamTabs, "train", w, spread.color, api.open)

	-- the one that was asked for, the one in use, or the best one you can use
	local list = groups(State.view)
	local open, chosen = 1, list[1].rows[1]
	local wanted = if type(detail) == "string" then detail elseif State.view.training then State.view.training.target else nil
	local here = false -- does it stand there now?
	for _, group in list do
		for _, row in group.rows do
			here = here or row.id == wanted
		end
	end
	for i, group in list do
		for _, row in group.rows do
			if row.id == wanted or (not here and row.open and row.times >= chosen.times) then
				open, chosen = i, row
			end
		end
	end

	local one, two = Clean.new(), Clean.new()
	clean:add(function()
		one:clean()
		two:clean()
	end)
	local first = true
	local function draw()
		one:clean()
		two:clean()
		local view = State.view
		list = groups(view)
		chosen = Posts.get(view, chosen.id) or chosen
		left(one:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Now" })), spread, one, api, chosen)
		local page = two:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Stations" }))
		local group = list[open]
		local size = if roomy then 58 else 42
		Page.turner(page, group.word .. " stations", pad, top, w, size, spread.color, list[open - 1] ~= nil, list[open + 1] ~= nil, function(way)
			open += way
			chosen = list[open].rows[1]
			for _, choice in list[open].rows do
				if choice.open and choice.times >= chosen.times then chosen = choice end
			end
			first = true
			draw()
		end)
		local gap = if roomy then 9 else 6
		local from = top + size + gap
		local across = if #group.rows > 4 then 4 else math.min(2, #group.rows)
		local rows = math.ceil(#group.rows / across)
		local band = if roomy then 29 else 21
		local cw, ch = (w - gap * (across - 1)) / across, (h + pad - from - gap * (rows - 1)) / rows - band
		for i, row in group.rows do
			local y = from + (i - 1) // across * (ch + band + gap)
			if (i-1) % across == 0 then
				local title = if row.price then "Optional  •  Robux" elseif row.kind == "rebirth" then "Rebirth rewards" else "Choose a free station"
				local rule = Plate.rule(page,at(0,pad+w*0.69,0,y+band*0.4),w*0.29,C.goldDeep)
				rule.AnchorPoint=Vector2.new(0,0.5)
				Make.text(page,"label",if roomy then 19 else 15,title,Page.quiet,{Size=at(0,w*0.68,0,band-2),Position=at(0,pad,0,y-2)})
			end
			cell(page, view, row, pad + (i - 1) % across * (cw + gap), y+band, cw, ch, row.id == chosen.id, if first then 0.03 * i else 0, function()
				if chosen.id ~= row.id then
					chosen = row
					draw()
				end
			end)
		end
		first = false
	end
	draw()
	local before = State.view.training
	clean:add(State.on("*", function(view, old)
		if old.training ~= nil or view.training ~= before or old.beasts ~= nil or old.beast ~= nil or old.level ~= nil or old.rebirths ~= nil or old.yard ~= nil or old.sale ~= nil then
			before = view.training
			draw()
		end
	end))
end

return Train
