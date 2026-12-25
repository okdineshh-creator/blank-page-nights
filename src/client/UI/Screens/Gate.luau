--!strict
-- Between two waves: go home with the loot, or break the wall and meet the next wave. In the middle the seconds until
-- the last enemies come back, below it what a fall would cost. Small and at the top, because the player walks around
-- meanwhile and picks up loot.
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Forge = require(Rules:WaitForChild("Forge"))
local Loot = require(Rules:WaitForChild("Loot"))
local Power = require(Rules:WaitForChild("Power"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Keys = require(Parts.Keys)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)
local Ring = require(Parts.Ring)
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

-- what a fall would cost: the best pieces in the bag and what all of them are worth
local function risk(parent: Instance, view: any, y: number)
	local heaps = Piece.heaps(view.bag or {})
	if #heaps == 0 or Guide.bottom() > 100 then
		return -- nothing to lose, or no room for it on a small phone in the tutorial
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
end

local function boss(e: any): any
	return Content.boss[e.boss or ""] or Content.beast[e.beast or ""]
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
		local first = e.back == nil
		local w, h, middle = Fit.pick(178, 178, 230), Fit.pick(56, 60, 64), if first then 0 else Fit.pick(62, 68, 72) -- narrow enough to stay beside the chat
		local function rest(): UDim2 -- under the marks, or under the line of the tutorial
			return at(0.5, 0, 0, math.max(70, Guide.bottom() + 5))
		end
		local home = rest()
		local box = Make.box(gui, at(0, 2 * w + middle + 20, 0, h + 40), home - at(0, 0, 0, 170), { AnchorPoint = Vector2.new(0.5, 0), Name = "Gate" })
		strip = box
		local bar = Make.box(box, at(1, 0, 0, h), nil, { Name = "Buttons" })
		local text = Fit.pick(24, 25, 27)

		local function onward()
			Link.call(Actions, "breakWall")
		end
		local function button(gold: boolean, x: number, color: Color3, words: string, sub: string, icon: string, fn: () -> ()): (TextButton, TextLabel)
			local size, place = at(0, w, 0, h), at(0.5, x, 0, 0)
			local b = if gold then Button.gold(bar, "", size, place, fn, { sound = "ui.slash" }) else Button.color(bar, "", size, place, color, fn)
			local _, second = Button.lines(b, words, sub, text, { icon = icon })
			if gold then
				Link.spots.wall = b
				Keys.sign(b, "wall", 24, at(1, -9, 0, 1), { AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 6 })
			end
			return b, second
		end
		-- onward
		local next = boss(e)
		local word = Power.word(view.power, e.recommended or 0)
		local bonus = if (e.bonus or 0) > 0 then `, bonus +{Fmt.percent(e.bonus)}` else ""
		local x = if first then -w / 2 else middle / 2 + 8
		if e.shut then
			local plate = Plate.ink(bar, at(0, w, 0, h), at(0.5, x, 0, 0), { inset = 3, gem = 6, alpha = 1 })
			Make.text(plate, "label", 18, e.shut, C.goldPale, { Size = at(1, -20, 1, 0), Position = at(0, 10, 0, 0), TextXAlignment = CENTER, TextWrapped = true, ZIndex = 3 })
		elseif first then
			button(true, x, C.gold, "Break the wall", if next then next.name else `Power {Fmt.number(e.recommended or 0)}, {word}`, "wall", onward)
		elseif e.next then
			local usual, best = Loot.range(e.level)
			button(true, x, C.gold, `Level {e.level}`, `Loot {usual} to {best}` .. bonus, "wall", onward)
		elseif next then
			button(true, x, C.gold, "Fight the boss", word .. bonus, "crown", onward)
		else
			button(true, x, C.gold, "Next wave", word .. bonus, "wall", onward)
		end
		if not first then
			local way, kept = button(false, -middle / 2 - 8 - w, HOME, "Go home", "", "leave", function()
				Link.call(Actions, "leave")
			end)
			Link.spots.home = way
			local tick = clock(bar, middle, wait)
			local function count()
				local old = box:FindFirstChild("Risk")
				if old then
					old:Destroy()
				end
				kept.Text = keep(Loot.count(State.view.bag))
				risk(box, State.view, h + 7)
			end
			count()
			bagChanged = count
			Motion.each(box, function()
				tick(math.max(0, e.back - Workspace:GetServerTimeNow()))
			end)
		end
		Motion.to(box, "normal", { Position = home })
		-- it makes room when the tutorial has something to say
		Motion.each(box, function()
			local now = rest()
			if now ~= home and strip == box then
				home = now
				Motion.to(box, "normal", { Position = home })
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
	on("barrier", function(e)
		if e.crack == 3 then
			hide()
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
			show(Run.gate)
		end
	end))
	if Run.gate and not Run.race then
		show(Run.gate)
	end
	return gui
end

return Gate
