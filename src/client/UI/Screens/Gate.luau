--!strict
-- Between two waves: go home with the loot, or walk on through the barrier that has just burst. In the middle the seconds
-- until the last enemies come back, below it what a fall would cost. Small and at the top, because the player walks around
-- meanwhile and picks up loot.
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Forge = require(Rules:WaitForChild("Forge"))
local Loot = require(Rules:WaitForChild("Loot"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Might = require(Parts.Might)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)
local Ring = require(Parts.Ring)
local Column = require(script.Parent.Column)
local Guide = require(script.Parent.Guide)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)
local CENTER = Enum.TextXAlignment.Center
local HOME = Content.element.air.deep:Lerp(Content.element.air.main, 0.35)
local HURRY = 5 -- the last seconds are red

local Gate = {}

-- the round clock between the two buttons, wait = the seconds of a full round. Returns a function that shows how many
-- are left
local function clock(parent: Instance, size: number, wait: number): (number) -> ()
	local box = Make.box(parent, at(0, size, 0, size), UDim2.fromScale(0.5, 0.5), { AnchorPoint = MIDDLE, Name = "Clock" })
	local plate = Make.box(box, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink })
	Make.round(plate)
	local ring = Ring.new(box, px(size - 5), 5, C.goldPale)
	ring.frame.ZIndex = 2
	local label = Make.text(box, "number", size * 0.5, "", C.white, { TextXAlignment = CENTER, ZIndex = 3 })
	local last = -1
	return function(left: number)
		ring:set(left / wait)
		local whole = math.ceil(left)
		if whole ~= last then
			last = whole
			label.Text = tostring(whole)
			local hurry = whole <= HURRY
			ring:paint(if hurry then C.danger else C.goldPale)
			label.TextColor3 = if hurry then C.danger else C.white
			if hurry then
				Motion.beat(box, 1.18)
				Link.sound("ui.step")
			end
		end
	end
end

local function keep(n: number): string
	return if n > 0 then `Keep {n} {if n == 1 then "piece" else "pieces"}` else "End the run"
end

-- what a fall would cost: the best pieces in the bag and what all of them are worth. false = it is not shown
local function risk(parent: Instance, view: any, y: number): boolean
	local heaps = Piece.heaps(view.bag or {})
	if #heaps == 0 or Guide.bottom() > 100 then
		return false -- nothing to lose, or no room for it on a small phone in the tutorial
	end
	local row = Make.box(parent, at(0, 0, 0, 30), at(0.5, 0, 0, y), { AnchorPoint = Vector2.new(0.5, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = C.ink, BackgroundTransparency = 0.12, Name = "Risk" })
	Make.corner(row, 6)
	Make.pad(row, 11, 0, 12, 0)
	Make.list(row, true, 11)
	Make.word(row, "number", 18, "At risk", C.danger, { LayoutOrder = 1 })
	Piece.row(row, heaps, 4, 20, 2)
	local worth = Make.box(row, at(0, 0, 0, 24), nil, { AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 20, Name = "Worth" })
	Make.list(worth, true, 4)
	Icon.draw(worth, "ink", 17, Content.element.ink.glow, C.ink, C.white)
	Make.word(worth, "number", 18, Fmt.number(Forge.worth(view, view.bag)), C.goldPale)
	return true
end

-- what waits behind the barrier that has just burst. Nothing to press: you simply walk on, or you are told that you should not
local function ahead(bar: Instance, view: any, e: any, size: UDim2, place: UDim2, text: number)
	local word, color = Might.word(view.power, e.recommended or 0)
	local plate = Plate.ink(bar, size, place, { inset = 3, gem = 6, alpha = 1 })
	if e.shut then
		Make.text(plate, "label", 18, e.shut, C.goldPale, { Size = at(1, -20, 1, 0), Position = at(0, 10, 0, 0), TextXAlignment = CENTER, TextWrapped = true, ZIndex = 3 })
		return
	end
	local lines = Make.box(plate, UDim2.fromScale(1, 1), nil, { ZIndex = 3, Name = "Lines" })
	Make.list(lines, false, 0, { VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Center })
	local top = Make.box(lines, at(1, 0, 0, text * 1.08), nil, { LayoutOrder = 1, Name = "Top" })
	Make.list(top, true, 7, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	local low = Make.box(lines, at(1, 0, 0, text * 0.92), nil, { LayoutOrder = 2, Name = "Low" })
	Make.list(low, true, 6, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	local boss = e.boss or e.beast
	if e.weak then
		Make.word(top, "number", text, "Too strong", C.hard)
		Might.row(low, text * 0.74, e.recommended or 0, C.hard)
		Make.word(low, "label", text * 0.7, "needed", C.parchment, { LayoutOrder = 2 })
	else
		if boss then
			Icon.draw(top, "crown", text * 0.9, C.danger, C.ink)
		end
		Make.word(top, "number", text, if e.next then `On to level {e.level}` elseif boss then "Boss ahead" else "Walk on", C.white, { LayoutOrder = 2 })
		Might.row(low, text * 0.74, e.recommended or 0, color)
		Make.word(low, "number", text * 0.74, word, color, { LayoutOrder = 2 })
	end
	if (e.bonus or 0) > 0 and not e.weak then
		Page.chip(plate, `Bonus +{Fmt.percent(e.bonus)}`, C.easy, at(0.5, 0, 1, 5), 14, nil, { ZIndex = 5 })
	end
end

function Gate.build(clean: any, _: any): ScreenGui
	local gui = clean:add(Fit.layer("Gate", Theme.Layer.bossBar + 1))
	local State, Run, Actions = Link.State, Link.Run, Link.Actions
	if not State or not Run then
		return gui
	end
	local strip: Frame? = nil
	local bagChanged: (() -> ())? = nil -- writes the numbers of the bag on the strip again
	local wait = 0 -- the seconds this wall gives you

	local function hide()
		local old = strip
		strip, bagChanged = nil, nil
		if old then
			Column.leave(old)
			Motion.to(old, "leave", { Position = old.Position - at(0, 0, 0, 170) }).Completed:Once(function()
				old:Destroy()
			end)
		end
	end
	local function show(e: any)
		hide()
		local view = State.view
		if not view or not Run.area or (view.chapters and view.chapters.offer) then
			return -- the cards of a new chapter come first
		end
		if e.back == nil and not e.shut then
			return -- the first barrier of a level: its sign says everything
		end
		-- narrow enough to stay beside the chat, and on a phone beside the ink you own
		local first = e.back == nil
		local w, h, middle = Fit.pick(150, 178, 230), Fit.pick(56, 60, 64), if first then 0 else Fit.pick(62, 68, 72)
		local box = Make.box(gui, at(0, 2 * w + middle + 20, 0, h + 46), at(0.5, 0, 0, 0), { AnchorPoint = Vector2.new(0.5, 0), Name = "Gate" })
		Column.join(box, h, Column.wall, true)
		strip = box
		local bar = Make.box(box, at(1, 0, 0, h), nil, { Name = "Buttons" })
		local text = Fit.pick(24, 25, 27)
		ahead(bar, view, e, at(0, w, 0, h), at(0.5, if first then -w / 2 else middle / 2 + 8, 0, 0), text)
		if first then
			return
		end

		local size, place = at(0, w, 0, h), at(0.5, -middle / 2 - 8 - w, 0, 0)
		local function leave()
			Link.call(Actions, "leave")
		end
		-- gold when going home is the better choice
		local way = if e.weak then Button.gold(bar, "", size, place, leave, { sound = "ui.slash" }) else Button.color(bar, "", size, place, HOME, leave)
		local _, kept = Button.lines(way, "Go home", "", text, { icon = "leave" })
		Link.spots.home = way
		local tick = clock(bar, middle, wait)
		local function count()
			local old = box:FindFirstChild("Risk")
			if old then
				old:Destroy()
			end
			kept.Text = keep(Loot.count(State.view.bag))
			-- with the line of the tutorial above it, a phone has no room for a third row
			local room = not (Guide.on() and Fit.kind == "phone")
			Column.resize(box, if room and risk(box, State.view, h + 13) then h + 43 else h)
		end
		count()
		bagChanged = count
		local line = Guide.on()
		Motion.each(box, function()
			tick(math.max(0, e.back - Workspace:GetServerTimeNow()))
			if Guide.on() ~= line then
				line = Guide.on()
				count()
			end
		end)
	end

	local function on(event: string, fn: (any) -> ())
		clean:add(Run.on(event, fn))
	end
	on("gate", function(e)
		if e.race then
			hide() -- nobody waits here, see Screens/Race
			return
		end
		-- a moment for the reward first
		if e.back then
			wait = math.max(1, math.ceil(e.back - Workspace:GetServerTimeNow()))
			task.delay(1.2, function()
				if Run.gate == e then
					show(e)
				end
			end)
		else
			show(e)
		end
	end)
	for _, event in { "round", "leave", "over" } do
		on(event, hide)
	end
	-- the last pieces may still fly into the bag
	clean:add(State.on("bag", function()
		if bagChanged then
			bagChanged()
		end
	end))
	clean:add(State.on("chapters", function(view: any)
		local offer = view.chapters and view.chapters.offer
		if offer then
			hide()
		elseif Run.gate and not Run.race and not strip then
			local e = Run.gate
			task.delay(0.35, function() -- the cards go first
				if Run.gate == e and not strip then
					show(e)
				end
			end)
		end
	end))
	if Run.gate and not Run.race then
		show(Run.gate)
	end
	return gui
end

return Gate
