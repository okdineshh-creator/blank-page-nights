--!strict
-- The 28 nights: a sky in which every day lights one more star. A week is seven stars, and the seventh brings a look to
-- wear. Opens by itself once a day in the town, and from the gift in the corner.
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Nights = require(Shared.Content:WaitForChild("Daily"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = require(Shared:WaitForChild("Rules"):WaitForChild("Daily"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Keys = require(Parts.Keys)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)
local Stamp = require(Parts.Stamp)

local C = Theme.Color
local E = Content.element
local at, px = Fit.at, Fit.px
local MIDDLE, CENTER, MID = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), Enum.TextXAlignment.Center
local WEEK = 7
local SHAPE = { -- how high the stars of each week stand, -1 to 1
	{ 0.7, -0.6, 0.45, -0.9, 0.3, -0.5, 0.05 }, { -0.6, 0.2, 0.9, 0.1, -0.8, 0.4, 0 },
	{ 0.8, 0, -0.9, 0.2, 0.9, -0.5, 0.05 }, { 0.6, -0.8, 0.5, -1, 0.5, -0.7, 0 },
}
local CALM = 60 -- seconds after a fall in which nothing opens by itself

local Daily = {}
local seen = "" -- the day and the night it last opened by itself
local open = false -- survives a new screen size

local function now(): number
	return Workspace:GetServerTimeNow()
end

-- which gift the sky shows as tonight's, and whether it is still to be taken
local function tonight(view: any): (number, boolean)
	local ready = Rules.ready(view, Rules.today(now()))
	return if ready then view.daily.n + 1 else math.max(1, view.daily.n), ready
end

-- Roblox writes its chat over everything, so it waits until the sky is closed
local function chat(on: boolean)
	pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Chat, on)
end

-- "in 5h 12m"
local function wait(): string
	return "Next star in " .. Fmt.time(Rules.left(now()) + 1)
end

-- ───────────── the player with a look on ─────────────

local function dot(parent: Instance, size: number, color: Color3): Frame
	local d = Make.box(parent, at(0, size, 0, size), CENTER, { AnchorPoint = MIDDLE, BackgroundColor3 = color })
	Make.round(d)
	return d
end

-- things that circle a head: in front of it on the way there, behind it on the way back
local function circle(box: Frame, size: number, things: { any }, speed: number, place: (number, number) -> (number, number))
	local function put(t: number)
		for i, thing in things do
			local a = t * speed + i / #things * math.pi * 2
			local x, y = place(a, i)
			thing.Position = at(0.5, x * size, 0.5, y * size)
			thing.ZIndex = if math.sin(a) > 0 then 6 else 1 -- in front of the head or behind it
		end
	end
	put(0)
	if Motion.idle() then
		Motion.each(box, function(_, t)
			put(t)
		end)
	end
end

local WEAR: { [string]: (Frame, number) -> () } = {
	pages = function(box, size)
		local sheets = {}
		for i = 1, 6 do
			local sheet = Icon.draw(box, "page", size * 0.2, if i % 2 == 0 then C.parchment else C.goldPale, C.night)
			sheet.AnchorPoint, sheet.Rotation = MIDDLE, (i % 3 - 1) * 16
			sheets[i] = sheet
		end
		circle(box, size, sheets, 0.8, function(a, i)
			return math.cos(a) * 0.58, math.sin(a) * 0.4 + math.cos(a + i) * 0.07
		end)
	end,
	ribbons = function(box, size)
		for side = -1, 1, 2 do
			local beads = {}
			for i = 1, 34 do -- thick in front and thin at the end, like a stroke of the pen
				beads[i] = dot(box, (0.012 + 0.055 * (i / 34) ^ 1.6) * size, if side > 0 then E.ink.main else E.ink.glow)
			end
			circle(box, size, beads, 1.1, function(a)
				return math.cos(a) * 0.5 * side, math.sin(a) * 0.15 + math.cos(a) * 0.21
			end)
		end
	end,
	stars = function(box, size)
		local stars = {}
		for i = 1, 9 do
			local star = Icon.draw(box, "burst", size * (0.1 + i % 3 * 0.045), if i % 2 == 0 then C.white else C.goldPale, C.night)
			star.AnchorPoint = MIDDLE
			stars[i] = star
		end
		circle(box, size, stars, 0.5, function(a, i)
			return math.cos(a) * (0.44 + i % 2 * 0.1), math.sin(a * 2 + i) * 0.36
		end)
	end,
	dawn = function(box, size)
		local crown = Icon.draw(box, "crown", size * 0.44, C.gold, C.night)
		crown.AnchorPoint, crown.Position, crown.ZIndex = MIDDLE, at(0.5, 0, 0.5, -size * 0.42), 6
		Motion.sway(crown, 1.6, { Position = at(0.5, 0, 0.5, -size * 0.47) })
		local sparks = {}
		for i = 1, 8 do
			sparks[i] = Plate.gem(box, CENTER, size * 0.055, if i % 2 == 0 then C.white else C.goldPale)
		end
		circle(box, size, sparks, 0.9, function(a)
			return math.cos(a) * 0.42, math.sin(a) * 0.09 - 0.3
		end)
	end,
}

-- the player's own face with a look around it
local function portrait(parent: Instance, look: string, size: number): Frame
	local box = Make.box(parent, at(0, size, 0, size), CENTER, { AnchorPoint = MIDDLE, ZIndex = 3, Name = "Portrait" })
	dot(box, size * 0.8, C.ink).ZIndex = 2
	dot(box, size * 0.75, C.gold).ZIndex = 2
	local face = dot(box, size * 0.69, E.ink.deep)
	face.ZIndex = 2
	-- a head and shoulders, until the picture has loaded
	local tone = E.ink.main:Lerp(C.night, 0.45)
	dot(face, size * 0.24, tone).Position = UDim2.fromScale(0.5, 0.4)
	local shoulders = dot(face, 1, tone)
	shoulders.Size, shoulders.Position = UDim2.fromScale(0.56, 0.3), UDim2.fromScale(0.5, 0.76)
	local photo = Make.new("ImageLabel", face, { Size = UDim2.fromScale(1, 1), ZIndex = 2, Image = `rbxthumb://type=AvatarHeadShot&id={Players.LocalPlayer.UserId}&w=150&h=150` })
	Make.round(photo)
	WEAR[look](box, size)
	return box
end

-- ───────────── one star ─────────────

type Star = { box: Frame, size: number, x: number, y: number }

-- light that runs out of a star in both directions
local function flare(parent: Instance, size: number, color: Color3, beams: number, alpha: number)
	for i = 1, beams do
		local beam = Make.box(parent, at(0, size, 0, 3.4), CENTER, { AnchorPoint = MIDDLE, Rotation = (i - 1) * 180 / beams, BackgroundColor3 = color, ZIndex = 0, Name = "Beam" })
		Make.fade(beam, 0, { 0, 0, 0.5, alpha, 1, 0 })
	end
end

local function amount(parent: Instance, ink: number, size: number, y: number)
	local row = Make.box(parent, at(0, 200, 0, size), at(0.5, 0, 0.5, y), { AnchorPoint = Vector2.new(0.5, 0), ZIndex = 6, Name = "Ink" })
	Make.list(row, true, size * 0.28, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	Icon.draw(row, "ink", size * 0.92, E.ink.glow, C.night, C.white)
	Make.outline(Make.word(row, "number", size, Fmt.number(ink), C.white), C.ink, 1.6)
end

-- how = "lit" (taken), "now" (tonight's) or "far" (still to come)
local function fill(star: Star, gift: Rules.Gift, how: string)
	local box, size = star.box, star.size
	local item = Content.lootItem[gift.piece]
	local letters = math.clamp(size * 0.24, 15, 34)
	if how == "lit" then
		Make.glow(box, at(0, size * 2, 0, size * 2), CENTER, C.gold, 0.42, { ZIndex = 0 })
		flare(box, size * 2, C.goldPale, 2, 0.9)
	elseif how == "now" then
		local glow = Make.glow(box, at(0, size * 2.7, 0, size * 2.7), CENTER, C.goldPale, 0.62, { ZIndex = 0 })
		Motion.sway(glow, 0.9, { Size = at(0, size * 3.2, 0, size * 3.2) })
		local turning = Make.box(box, UDim2.fromScale(1, 1), CENTER, { AnchorPoint = MIDDLE, ZIndex = 0, Name = "Flare" })
		flare(turning, size * 2.7, C.goldPale, 4, 0.95)
		if Motion.idle() then
			Motion.spin(turning, 24, { Rotation = 360 })
		end
	end
	if gift.look then
		portrait(box, gift.look, size)
	else
		local rim = if how == "far" then item.color:Lerp(C.ink, 0.35) else C.gold
		local deep = if how == "lit" then C.gold else item.color:Lerp(C.ink, 0.66)
		Plate.gem(box, CENTER, size, C.ink)
		Plate.gem(box, CENTER, size * 0.94, if how == "now" then C.goldPale else rim)
		Plate.gem(box, CENTER, size * 0.82, deep)
		if how ~= "lit" then
			local sign = Piece.sign(box, gift.piece, size * 0.46, deep)
			sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, CENTER, 3
		end
	end
	if how == "lit" then
		local check = Icon.draw(box, "check", size * (if gift.look then 0.3 else 0.44), C.ink, C.gold)
		check.AnchorPoint, check.ZIndex = MIDDLE, 8
		check.Position = if gift.look then at(0.5, size * 0.3, 0.5, size * 0.3) else CENTER
		if gift.look then
			Plate.gem(box, check.Position, size * 0.44, C.gold, { ZIndex = 7 })
		end
		return
	end
	Piece.rank(box, item.rank, letters * 1.35, at(0.5, -size * 0.3, 0.5, -size * 0.3), { ZIndex = 7 })
	Page.loud(box, "number", letters, if gift.emblems > 1 then `x{gift.emblems}` else "", C.white, { Size = at(0, 60, 0, letters), Position = at(0.5, size * 0.27, 0.5, size * 0.2), AnchorPoint = MIDDLE, TextXAlignment = MID, ZIndex = 7 })
	amount(box, gift.ink, letters, size * 0.5 + 3)
end

-- a line from star to star, thin while the way is still ahead
local function thread(parent: Instance, a: Star, b: Star, lit: boolean): Frame
	local way = Vector2.new(b.x - a.x, b.y - a.y)
	local line = Make.box(parent, at(0, way.Magnitude, 0, if lit then 3 else 1.6), at(0, (a.x + b.x) / 2, 0, (a.y + b.y) / 2), {
		AnchorPoint = MIDDLE, Rotation = math.deg(math.atan2(way.Y, way.X)), BackgroundColor3 = if lit then C.gold else C.parchment,
		BackgroundTransparency = if lit then 0 else 0.62, ZIndex = 0, Name = "Thread",
	})
	Make.smooth(line)
	return line
end

-- ───────────── the sky ─────────────

-- far = how near the last night is, 0 to 1: with every night it gets a little lighter at the edge of the sky
local function backdrop(far: number): ScreenGui
	local gui = Fit.layer("NightSky", Theme.Layer.menu, true)
	local sky = Make.box(gui, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.white, Active = true, Name = "Sky" })
	Make.new("UIGradient", sky, {
		Rotation = 90, Transparency = NumberSequence.new(0.02, 0.08),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C.ink:Lerp(E.ink.main, 0.08)), ColorSequenceKeypoint.new(0.55, C.ink:Lerp(E.ink.main, 0.3)),
			ColorSequenceKeypoint.new(1, C.ink:Lerp(E.ink.main, 0.62)),
		}),
	})
	Make.glow(sky, UDim2.fromScale(1.5, 0.9 + far * 0.7), UDim2.fromScale(0.5, 1.06), C.gold:Lerp(E.fire.main, 0.35), 0.3 + far * 0.5)
	for i = 1, 30 do -- far away stars, always the same ones
		local x, y = (i * 0.618) % 1, (i * 0.381 + 0.13 * (i % 4)) % 1
		local star = Plate.gem(sky, UDim2.fromScale(x, y), 3 + i % 3 * 1.6, if i % 4 == 0 then C.goldPale else C.white, { BackgroundTransparency = 0.35 })
		if i % 2 == 0 and Motion.idle() then
			Motion.sway(star, 0.8 + i % 5 * 0.4, { BackgroundTransparency = 0.9 })
		end
	end
	sky.BackgroundTransparency = 1
	Motion.over(sky, 0.25, { BackgroundTransparency = 0 })
	return gui
end

-- the seven places of a week, in units
local function places(stage: Frame, week: number, chosen: number?, top: number, room: number): { Star }
	local edge = if Fit.w > 900 then Fit.w * 0.045 else 16 -- air at both ends
	local k = math.clamp(math.min(room / 206, (Fit.w - 2 * edge) / 740), 0.72, 2.1)
	local sizes, total = {}, 0
	for i = 1, WEEK do
		sizes[i] = k * (if i == WEEK then 104 elseif i == chosen then 84 else 64)
		total += sizes[i]
	end
	local gap = math.min(46 * k, (Fit.w - 2 * edge - total) / (WEEK - 1))
	local x = (Fit.w - total - gap * (WEEK - 1)) / 2
	local swing = math.max(0, math.min(52 * k, (room - 128 * k) / 2))
	local stars: { Star } = {}
	for i, size in sizes do
		local y = top + room / 2 - 10 * k + SHAPE[week][i] * swing
		local box = Make.box(stage, at(0, size, 0, size), at(0, x + size / 2, 0, y), { AnchorPoint = MIDDLE, ZIndex = 2, Name = `Star{i}` })
		stars[i] = { box = box, size = size, x = x + size / 2, y = y }
		x += size + gap
	end
	return stars
end

local close: () -> () = function() end

local function show(api: any)
	local State = Link.State
	if open or not State or not State.view then
		return
	end
	open = true
	api.cover("daily", true)
	chat(false)
	Link.sound("ui.open")
	local n = tonight(State.view)
	local back, gui = backdrop(((n - 1) % Rules.count) / (Rules.count - 1)), Fit.layer("Nights", Theme.Layer.menu + 1)
	local big = Fit.h > 480
	local crestY = if big then 58 else 31
	local footH = if big then 74 else 56
	local head, stage, foot = Make.box(gui, UDim2.fromScale(1, 1), nil, { ZIndex = 3, Name = "Head" }), nil :: Frame?, Make.box(gui, at(1, 0, 0, footH), at(0, 0, 1, -footH - (if big then 26 else 9)), { ZIndex = 4, Name = "Foot" })
	local week = (n - 1) % Rules.count // WEEK + 1
	local taking = false
	local stops: { () -> () } = {}
	local draw: (boolean?) -> ()

	-- what is in the purse, so the ink has somewhere to go
	local purse = Make.box(gui, at(0, 0, 0, 34), at(1, -70, 0, crestY - 17), { AnchorPoint = Vector2.new(1, 0), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 5, Name = "Purse" })
	Make.list(purse, true, 6)
	local drop = Icon.draw(purse, "ink", 21, E.ink.glow, C.ink, C.white)
	local ink = Make.word(purse, "number", 23, Fmt.number(State.view.ink), C.white)
	Make.outline(ink, C.ink, 1.8)
	Motion.roll(ink, State.view.ink)
	local cross = Button.bare(gui, at(0, 50, 0, 50), at(1, -58, 0, crestY - 25), function()
		close()
	end, nil, "ui.close")
	cross.Name, cross.ZIndex = "Close", 6
	local sign = Icon.draw(cross, "close", 24, C.parchment, C.ink)
	sign.AnchorPoint, sign.Position = MIDDLE, CENTER

	local function turn(to: number)
		if to >= 1 and to <= Rules.count // WEEK and to ~= week and not taking then
			week = to
			draw()
		end
	end

	-- the four weeks: a stone for each with the look it ends in, two on each side of the title
	local function crest(night: number, home: number)
		head:ClearAllChildren()
		local room = if big then 640 else math.min(440, Fit.room(170))
		local words = if week == home then `Night {night}` else `Week {week}`
		local size, step = room / 440 * 38, math.max(room * 0.125, 42) -- the stones stay wide enough for a thumb
		Make.outline(Make.text(head, "title", size, words, C.goldPale, { Size = at(0, room, 0, size), Position = at(0.5, 0, 0, crestY), AnchorPoint = MIDDLE, TextXAlignment = MID, Name = "Title" }), C.ink, 2.4)
		for i, look in Nights.looks do
			local x = (if i <= 2 then i - 3.55 else i - 1.45) * step
			local has, on = Rules.owns(State.view, look.id), i == week
			local wide = room * (if on then 0.108 else 0.086)
			local b = Button.bare(head, at(0, step, 0, 50), at(0.5, x - step / 2, 0, crestY - 25), function()
				turn(i)
			end, nil, "ui.page")
			b.Name = `Week{i}`
			local paint = if has then C.gold else E.ink.main:Lerp(C.ink, if on then 0.1 else 0.45)
			Plate.gem(b, CENTER, wide * 1.12, if on then C.goldPale else C.ink)
			Plate.gem(b, CENTER, wide, paint)
			local mark = Icon.draw(b, look.icon, wide * 0.46, Make.over(paint), paint)
			mark.AnchorPoint, mark.Position, mark.ZIndex = MIDDLE, CENTER, 3
		end
	end

	-- one gold button in the middle, and beside it the look, to put on or take off
	local function buttons(night: number, ready: boolean, home: number)
		foot:ClearAllChildren()
		local look = Nights.looks[week]
		local has = Rules.owns(State.view, look.id)
		local wide, letters = if big then 290 else 206, if big then 34 else 26
		local shift = if has then wide * 0.36 else 0
		local spot, size = at(0.5, -wide / 2 - shift, 0, 0), at(0, wide, 0, footH)
		if week ~= home then
			Button.gold(foot, "Tonight", size, spot, function()
				turn(home)
			end, { text = letters, sound = "ui.page" })
		elseif ready then
			local gold: TextButton
			gold = Button.gold(foot, "Take it", size, spot, function()
				if not taking then
					taking = true
					Button.enable(gold, false)
					Link.call(Link.Actions, "ask", "Night")
					task.delay(4, function() -- no answer: it can be pressed again
						if taking and gui.Parent then
							taking = false
							draw(true)
						end
					end)
				end
			end, { text = letters, sound = "ui.take" })
			Motion.sway(gold, 0.8, { Position = gold.Position + at(0, 0, 0, -3) })
		else
			local gold = Button.gold(foot, "", size, spot, function()
				close()
			end)
			local _, sub = Button.lines(gold, "Play on", wait(), letters * 0.84)
			local later = 1
			Motion.each(gold, function(dt)
				later -= dt
				if later < 0 then
					later = 1
					sub.Text = wait()
					if select(2, tonight(State.view)) then -- the next day has begun
						draw()
						return false
					end
				end
				return true
			end)
		end
		if has then
			local on = State.view.daily.look == look.id
			Button.color(foot, if on then "Take off" else "Wear it", at(0, wide * 0.62, 0, footH), at(0.5, wide / 2 - shift + 14, 0, 0), if on then E.ink.main else E.water.main, function()
				Link.call(Link.Actions, "ask", "Halo", if on then "" else look.id)
			end, { text = letters * 0.86, icon = look.icon })
		end
	end

	-- still = everything stands there at once
	function draw(still: boolean?)
		if stage then
			stage:Destroy()
		end
		local view = State.view
		local gift, ready = tonight(view)
		local home = (gift - 1) % Rules.count // WEEK + 1
		local first = (gift - 1) // Rules.count * Rules.count + (week - 1) * WEEK -- gifts before this week
		local chosen = if ready and week == home then gift - first else nil
		local top = crestY * 2 + (if big then 8 else 1)
		local new = Make.box(gui, UDim2.fromScale(1, 1), nil, { Name = "Stage", ZIndex = 2 })
		stage = new
		local stars = places(new, week, chosen, top, Fit.h - top - footH - (if big then 40 else 13))
		for i, star in stars do
			local g = first + i
			fill(star, Rules.gift(view, g), if g <= view.daily.n then "lit" elseif i == chosen then "now" else "far")
			if i > 1 then
				thread(new, stars[i - 1], star, g <= view.daily.n)
			end
			if not still then
				Motion.arrive(star.box, 0.05 * i)
			end
		end
		local look = Nights.looks[week]
		local last = stars[WEEK]
		Page.loud(new, "label", if big then 24 else 16, look.name, C.goldPale, {
			Size = at(0, 200, 0, 26), Position = at(0, last.x, 0, last.y - last.size * 0.7 - (if big then 20 else 10)), AnchorPoint = MIDDLE, TextXAlignment = MID, ZIndex = 6, Name = "Look",
		})
		crest((gift - 1) % Rules.count + 1, home)
		buttons(gift, ready, home)
	end

	-- the server has said yes: the star lights up and its ink flies into the purse
	local function won(n: number)
		local gift = Rules.gift(State.view, n)
		local star = stage and stage:FindFirstChild(`Star{(n - 1) % WEEK + 1}`) :: Frame?
		if star then
			local place = star.Position
			Link.sound(if gift.look then "ui.perfect" else "ui.unlock")
			local label = (stage :: Frame):FindFirstChild("Look")
			if gift.look and label then -- its name, large, where the button was
				label:Destroy()
				foot:ClearAllChildren()
				Motion.pop(Page.loud(foot, "title", if big then 72 else 52, Nights.looks[week].name, C.goldPale, {
					Size = at(0, 700, 0, footH), Position = CENTER, AnchorPoint = MIDDLE, TextXAlignment = MID, Name = "Won",
				}), 0.3)
			end
			Burst.ring(gui, place, C.goldPale, 60, if gift.look then 620 else 340, 0.7, 6)
			Burst.sparks(gui, place, C.gold, { count = if gift.look then 34 else 20, reach = if gift.look then 210 else 130, size = 15, seconds = 0.9 })
			Motion.beat(star, 1.35)
			Burst.rise(gui, place - at(0, 0, 0, 26), "+" .. Fmt.number(gift.ink), C.white, if big then 40 else 28)
			Burst.fly(gui, place, Burst.placeOf(gui, drop), "ink", E.ink.glow, 9, function(i)
				if i == 1 then
					Link.sound("ui.pay")
					Motion.roll(ink, State.view.ink, nil, 0.8)
				end
				Motion.beat(drop, 1.4)
			end)
		end
		task.delay(if gift.look then 2.1 else 1.05, function()
			taking = false
			if gui.Parent then
				draw(true)
			end
		end)
	end

	stops[1] = State.on("daily", function(view, old)
		if taking and view.daily.n > (if old then old.n else 0) then
			won(view.daily.n)
		elseif not taking then
			draw(true)
		end
	end)
	stops[2] = Keys.walk(gui)
	stops[3] = Keys.hold(function(way)
		turn(week + way)
	end, function()
		close()
	end)
	close = function()
		close = function() end
		open = false
		for _, stop in stops do
			stop()
		end
		api.cover("daily", false)
		chat(true)
		Motion.over(back:FindFirstChild("Sky") :: Frame, 0.2, { BackgroundTransparency = 1 })
		gui:Destroy()
		task.delay(0.2, back.Destroy, back)
	end
	draw()
end

-- ───────────── the gift in the corner of the town ─────────────

function Daily.build(clean: any, api: any): ScreenGui
	local gui = clean:add(Fit.layer("Daily", Theme.Layer.hud))
	local State, Run = Link.State, Link.Run
	local stamp = Stamp.square(gui, 58, 50, at(1, -198, 0, math.max(4, (Fit.top - 50) / 2) + 57), "gift", "Daily", Button.paint(E.ink.main), function()
		show(api)
	end)
	stamp.button.Visible = false
	local mark = Plate.gem(stamp.button, at(1, -4, 0, 4), 18, C.gold, { ZIndex = 9, Visible = false, Name = "Mark" })
	Make.stroke(mark, C.ink, 2)

	local function town(): boolean
		return not (Run ~= nil and Run.area ~= nil)
	end
	local quiet, free, beat = 0, 0, 0
	local function look()
		local view = State and State.view
		-- not while the first lesson still shows the way, see Controllers/Guide
		local on = view ~= nil and view.daily ~= nil and town() and Rules.open(view) and view.settings.tutorial ~= "new"
		stamp.button.Visible = on
		if not on then
			free = 0
			return
		end
		local today = Rules.today(now())
		local ready = Rules.ready(view, today)
		mark.Visible = ready
		beat = (beat + 1) % 8
		if ready and beat == 0 and gui.Enabled then
			Motion.beat(mark, 1.7)
			Motion.shake(stamp.face, px(2.5), 0.4)
		end
		-- it opens by itself once a day, when nothing else has been going on for a moment
		local calm = gui.Enabled and not view.offline and not Link.showing() and os.clock() > quiet
		free = if calm then free + 0.5 else 0
		local this = `{today} {view.daily.n}`
		if ready and seen ~= this and free >= 2.5 then
			seen = this
			show(api)
		end
	end
	local waited = 0
	Motion.each(stamp.button, function(dt)
		waited += dt
		if waited >= 0.5 then
			waited = 0
			look()
		end
	end)
	if Run then
		clean:add(Run.on("enter", function()
			close()
		end))
		clean:add(Run.on("over", function(e)
			if e.how == "fell" then
				quiet = os.clock() + CALM
			end
		end))
	end
	clean:add(function()
		if open then -- the screen has a new size: the sky comes back with it
			close()
			task.defer(show, api)
		end
	end)
	return gui
end

return Daily
