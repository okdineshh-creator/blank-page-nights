--!strict
-- The training yard. Left page: your beast and its target, what it earns a minute, counted live, and how well it is
-- trained. Right page: all targets. Without a beast the grimoire trains alone. Numbers come from Rules/Yard.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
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
local Show = require(Parts.Show)

local C = Theme.Color
local at = Fit.at
local MIDDLE = Vector2.new(0.5, 0.5)
local RIGHT = Enum.TextXAlignment.Right

local Train = {}

-- each target in the colours of a magic
local MAGIC = { post = "fire", bell = "sound", flock = "paper", golem = "earth", stars = "storm", giant = "frost", quill = "ink" }
local function magicOf(id: string): any
	return Content.element[(MAGIC :: any)[id] or "ink"]
end

-- what you looked at last stays until you leave the game
local target: string?, beast: string? = nil, nil

local function owned(view: any): { string }
	local list = {}
	for _, one in Content.beasts do
		if view.beasts[one.id] then
			table.insert(list, one.id)
		end
	end
	return list
end

-- a minute at a target. 0 while the rules cannot tell yet
local function rate(view: any, id: string, who: string): number
	local ok, n = pcall(Yard.rate, view, id, who)
	return if ok and type(n) == "number" then n else 0
end

local function left(page: Frame, spread: any, inner: any, api: any, change: () -> ())
	local view = Link.State.view
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local id, who = target :: string, beast :: string
	local spot, magic = Yard.get(id) :: Yard.Target, magicOf(id)
	local now = view.training
	local here = now ~= nil and now.target == id and (now.beast or "") == who
	local open, lock = Yard.isOpen(view, id)

	local buttonH, gap = if roomy then 66 else 48, if roomy then 12 else 6
	local infoH, levelH = if roomy then 74 else 46, if roomy then 54 else 34
	local tall = h - buttonH - infoH - levelH - 3 * gap
	local mine = if who ~= "" then Content.beast[who] else nil
	local panel = Page.picture(page, roomy, w, tall, magic, spot.name, if open then spot.line else `Opens at {string.lower(string.sub(lock, 1, 1))}{string.sub(lock, 2)}`)

	-- the target on the right, whoever attacks it on the left
	local size = tall * 0.86
	local sign = Icon.draw(panel, spot.icon, size * 0.8, magic.deep:Lerp(magic.main, 0.62), magic.deep, magic.light)
	sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.76, 0.42)
	local box = Make.box(panel, at(0, size * 1.05, 0, size), UDim2.fromScale(0.76, 0.44), { AnchorPoint = MIDDLE, Name = "Target" })
	inner:add(Show.model(box, "Targets", id, UDim2.fromScale(1, 1), UDim2.new(), { dark = not open, wait = 0.05 }))
	local fighter = Make.box(panel, at(0, size * 1.05, 0, size), UDim2.fromScale(0.34, 0.42), { AnchorPoint = MIDDLE, Name = "Fighter", ZIndex = 2 })
	inner:add(Show.model(fighter, if mine then "Beasts" else "Grimoires", if mine then who else view.book, UDim2.fromScale(1, 1), UDim2.new(), {}))
	if here and Motion.idle() then
		-- it jumps at the target again and again
		local waited = 0
		Motion.each(fighter, function(dt)
			waited += dt
			if waited > spot.beat then
				waited = 0
				Motion.to(fighter, "quick", { Position = UDim2.fromScale(0.52, 0.4) })
				task.delay(0.13, function()
					if fighter.Parent then
						Burst.sparks(panel, UDim2.fromScale(0.72, 0.42), magic.light, { count = 7, reach = size * 0.5, size = 8, z = 3 })
						Motion.pop(sign, 1.12)
						Motion.shake(box, 5, 0.2)
						Motion.to(fighter, "normal", { Position = UDim2.fromScale(0.34, 0.42) })
					end
				end)
			end
		end)
	end
	-- another beast
	local all = owned(view)
	if #all > 1 then
		local place = table.find(all, who) or 1
		for i, side in { "left", "right" } do
			local wide = if roomy then 46 else 40
			local b = Button.bare(panel, at(0, wide, 0, wide), at(if i == 1 then 0.1 else 0.55, -wide / 2, if roomy then 0.42 else 0.36, -wide / 2), function()
				beast = all[(place - 1 + (if i == 1 then -1 else 1)) % #all + 1]
				change()
			end, nil, "ui.page")
			b.Name, b.ZIndex = side, 5
			Plate.gem(b, UDim2.fromScale(0.5, 0.5), wide * 0.86, C.ink, { BackgroundTransparency = 0.25 })
			local arrow = Icon.draw(b, side, wide * 0.4, C.goldPale, C.ink)
			arrow.AnchorPoint, arrow.Position, arrow.ZIndex = MIDDLE, UDim2.fromScale(0.5, 0.5), 3
		end
	end

	-- what it earns, and what it has earned since it went there
	local y = pad + tall + gap
	local big, small = if roomy then 40 else 26, if roomy then 21 else 16
	local perMinute = if here then now.rate or rate(view, id, who) else rate(view, id, who)
	for i, one in {
		{ word = "Power a minute", n = perMinute, live = false },
		{ word = if here then "Earned so far" else "In one hour", n = if here then now.earned or 0 else perMinute * 60, live = here },
	} do
		local half = (w - gap) / 2
		local cell = Plate.panel(page, at(0, half, 0, infoH), at(0, pad + (i - 1) * (half + gap), 0, y), if i == 1 then magic.deep else C.ink, 1.6)
		cell.Name = one.word
		Page.loud(cell, "label", small, one.word, C.parchment, { Size = at(1, 0, 0, small + 1), Position = at(0, 9, 0.5, -small - (if roomy then 8 else 5)) })
		local number = Page.loud(cell, "number", big, "+" .. Fmt.number(one.n), if i == 1 then C.goldPale else C.white, { Size = at(1, 0, 0, big), Position = at(0, 9, 0.5, -(if roomy then 5 else 4)) })
		if one.live then
			Motion.each(number, function(_, t)
				number.Text = "+" .. Fmt.number(one.n + t * perMinute / 60)
			end)
		end
	end

	-- how well this beast is trained
	y += infoH + gap
	if mine then
		local level, have, need = Yard.beastLevel(view.beasts[who])
		-- from the second rebirth on, more of your beasts come along
		local team = #Yard.team(view, who)
		Make.text(page, "label", small, `{mine.name}, trained to {level}` .. (if team > 1 then `, {team} train` else ""), C.textOnPage, { Size = at(0, w * 0.8, 0, small + 2), Position = at(0, pad, 0, y), TextTruncate = Enum.TextTruncate.AtEnd })
		Make.text(page, "number", small, string.format("x%.2f", Yard.beastTimes(view.beasts[who])), Page.quiet, { Size = at(0, w * 0.2, 0, small + 2), Position = at(0, pad + w * 0.8, 0, y), TextXAlignment = RIGHT })
		local rail = Bar.new(page, w, if roomy then 17 else 12, at(0, pad, 0, y + small + (if roomy then 9 else 4)), { color = magic.main, border = 1.8 })
		rail:set(have / need, true)
	else
		Make.text(page, "label", small, "Your grimoire trains alone for half the power. A beast doubles it.", Page.quiet, { Size = at(0, w, 0, levelH), Position = at(0, pad, 0, y), TextWrapped = true })
	end

	-- the button
	local place, spotAt, text = at(0, w, 0, buttonH), at(0, pad, 0, h + pad - buttonH), if roomy then 30 else 22
	if not open then
		Button.enable(Button.ink(page, lock, place, spotAt, function() end, { text = text, icon = "lock" }), false)
	elseif here then
		Button.color(page, "Stop training", place, spotAt, C.danger, function()
			Link.call(Link.Actions, "ask", "Train", "", "")
		end, { text = text })
	else
		Button.gold(page, if now then "Move here" else "Train here", place, spotAt, function()
			Link.sound("ui.perfect")
			Link.call(Link.Actions, "ask", "Train", id, who)
		end, { text = text, icon = "train" })
	end
end

-- one target of the list
local function cell(page: Frame, view: any, one: Yard.Target, x: number, y: number, w: number, h: number, roomy: boolean, wait: number, fn: () -> ())
	local open, lock = Yard.isOpen(view, one.id)
	local magic = magicOf(one.id)
	local b = Button.bare(page, at(0, w, 0, h), at(0, x, 0, y), fn)
	b.Name = one.name
	local deep = if open then magic.deep else C.night
	local panel = Plate.panel(b, UDim2.fromScale(1, 1), UDim2.new(), deep, 2)
	panel.ClipsDescendants = true
	local narrow = roomy and w < 215 -- a tablet
	local stone = math.min(h * 0.72, if narrow then 54 elseif roomy then 74 else 34)
	local mid = at(0, stone * 0.66 + (if narrow then 5 elseif roomy then 10 else 3), 0.5, 0)
	Plate.rays(panel, at(0, w * 2, 0, w * 2), mid - at(0, w, 0, w), magic.main, if open then 0.32 else 0.08, 8)
	local edge = panel:FindFirstChildOfClass("UIStroke") :: UIStroke
	if one.id == target then
		edge.Color, edge.Thickness = C.gold, math.max(2, 3.4 * Fit.unit)
		b.ZIndex = 3
	end
	local sign = Page.sign(panel, if open then one.icon else "lock", stone * 0.82, if open then magic.main else C.ink:Lerp(C.goldDeep, 0.4), mid)
	sign.AnchorPoint, sign.ZIndex = MIDDLE, 2
	local training = view.training ~= nil and view.training.target == one.id
	if training and Motion.idle() then
		Motion.sway(sign, 0.45, { Rotation = 9 })
	end
	local big, small = if roomy then 29 else 19, if roomy then 21 else 16
	local textX = stone * 1.32 + (if narrow then 11 elseif roomy then 20 else 7)
	local room = w - textX - 4
	Page.loud(panel, "title", math.min(big, room / #one.name / 0.42), one.name, if open then C.white else C.parchment, { Size = at(0, room, 0, big), Position = at(0, textX, 0.5, -big), ZIndex = 3 })
	Page.loud(panel, "label", small, if training then "Training now" elseif open then string.format("x%.3g power", one.gain) else lock, if training then C.goldPale else C.parchment, { Size = at(0, room, 0, small + 1), Position = at(0, textX, 0.5, 2), ZIndex = 3 })
	Motion.arrive(b, wait)
end

function Train.build(spread: any, clean: any, api: any, detail: any?)
	local State = Link.State
	if not State or not State.view then
		return
	end
	local start = State.view
	if type(detail) == "string" and Yard.get(detail) then
		target = detail
	elseif start.training then
		target = start.training.target
	elseif not target or not Yard.isOpen(start, target) then
		target = Yard.best(start)
	end
	if start.training then
		beast = start.training.beast or ""
	elseif not beast or beast == "" or not start.beasts[beast] then
		beast = if start.beasts[start.beast] then start.beast else owned(start)[1] or ""
	end
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local top = Page.tabs(spread.right, Page.teamTabs, "train", w, spread.color, api.open)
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
		left(one:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Now" })), spread, one, api, draw)
		local page = two:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Targets" }))
		local gap = if roomy then 9 else 6
		local cw, ch = (w - gap) / 2, (h + pad - top - 3 * gap) / 4
		for i, spot in Yard.targets do
			cell(page, view, spot, pad + (i - 1) % 2 * (cw + gap), top + (i - 1) // 2 * (ch + gap), cw, ch, roomy, if first then 0.03 * i else 0, function()
				if target ~= spot.id then
					target = spot.id
					draw()
				end
			end)
		end
		-- the last place says why friends help
		local size = if roomy then 22 else 16
		local x, y = pad + cw + gap, top + 3 * (ch + gap)
		local mark = Page.sign(page, "allies", size * 1.7, spread.color, at(0, x + (if roomy then 14 else 6), 0, y + ch / 2 - size * 0.85))
		mark.Name = "Together"
		Make.text(page, "label", size, `+{Fmt.percent(Yard.friend)} for every\nplayer in the yard`, Page.quiet, { Size = at(0, cw - size * 2.9, 0, ch), Position = at(0, x + size * 2.7, 0, y), TextWrapped = true })
		first = false
	end
	draw()
	clean:add(State.on("*", function(_, old)
		if old.training ~= nil or old.beasts ~= nil or old.level ~= nil or old.rebirths ~= nil or (old.training == nil and State.view.training ~= start.training) then
			start = State.view
			draw()
		end
	end))
end

return Train
