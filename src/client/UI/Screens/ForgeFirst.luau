--!strict
-- What floats around the very first forging. No numbers, because there is nothing to lose: the shape of the beast that is
-- sure to come, brighter with every emblem, and one short line for each step. The first two steps are here, the blows and
-- the opening belong to the show that follows. It goes on with the same line in the same place.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Plate = require(Parts.Plate)
local Show = require(Parts.Show)
local Dials = require(script.Parent.ForgeDials)

local C = Theme.Color
local at = Fit.at
local MIDDLE, CENTRE = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
local CENTER = Enum.TextXAlignment.Center
local STEPS = { "Drag your emblems in", "Hold to heat it" }
local ALL = 4 -- steps of the first forging, together with the two of the show
local PAPER = 375 -- the show counts the height of the screen like this. Its line: Library/Card, function lesson

local First = {}

-- beast = who comes, count = how many of the bowls are full
export type Now = { beast: string, count: number, of: number }
export type First = { show: (Now, boolean) -> (), slide: (boolean) -> (), strain: (number) -> (), swallow: (Vector2) -> () }

-- the line of the step, and a diamond for each of them. k = units of one unit of the show
local function steps(holder: Frame, k: number): (step: number, loud: boolean) -> ()
	local function spot(i: number): UDim2
		return at(0.5, (i - (ALL + 1) / 2) * 30 * k, 0, 80 * k)
	end
	Make.glow(holder, at(0, 400 * k, 0, 124 * k), at(0.5, 0, 0, 52 * k), C.ink, 0.7, { ZIndex = 0, Name = "Dark" })
	local words = Page.loud(holder, "title", 40 * k, "", C.parchment, { Size = at(1, 0, 0, 44 * k), Position = at(0, 0, 0, 20 * k), TextXAlignment = CENTER, Name = "Step" })
	local gems: { { gem: Frame, grow: UIScale } } = {}
	for i = 1, ALL do
		Plate.gem(holder, spot(i), 18 * k, C.ink)
		local gem = Plate.gem(holder, spot(i), 13 * k, C.textQuiet:Lerp(C.ink, 0.35), { ZIndex = 2 })
		gems[i] = { gem = gem, grow = Make.new("UIScale", gem, { Name = "Pop" }) }
	end
	local before, beat = 0, nil :: Tween?
	return function(step, loud)
		if step == before then
			return
		end
		before = step
		words.Text = STEPS[step]
		if beat then
			beat:Cancel()
		end
		for i, one in gems do
			one.grow.Scale = 1
			one.gem.BackgroundColor3 = if i < step then C.gold elseif i == step then C.white else C.textQuiet:Lerp(C.ink, 0.35)
		end
		beat = Motion.sway(gems[step].grow, 0.45, { Scale = 1.38 })
		if loud then
			Motion.pop(words, 1.5, "quick")
			Burst.ring(holder, spot(step - 1), C.gold, 14 * k, 60 * k, 0.45)
			Link.sound("ui.step")
		end
	end
end

-- the beast as a shadow in front of its own light
local function shape(holder: Frame, s: number, side: number): (Now, boolean) -> ()
	local light: Frame? = nil
	local grow: UIScale? = nil
	return function(now, loud)
		local beast = Content.beast[now.beast]
		local magic = Content.element[beast.element]
		if not grow then
			light = Make.glow(holder, at(0, side * 1.5, 0, side * 1.5), at(0.5, 0, 0, side * 0.5), magic.main, 0.9, { ZIndex = 0, Name = "Light" })
			local box = Make.box(holder, at(0, side, 0, side), at(0.5, 0, 0, side * 0.5), { AnchorPoint = MIDDLE, ZIndex = 2, Name = "Shape" })
			Show.model(box, "Beasts", beast.id, UDim2.fromScale(1, 1), UDim2.new(), { dark = true, fade = 0 })
			grow = Make.new("UIScale", box, { Name = "Pop" })
			Page.loud(holder, "title", 27 * s, "Your first beast", C.parchment, { Size = at(1, 0, 0, 30 * s), Position = at(0, 0, 0, side), TextXAlignment = CENTER, ZIndex = 3 })
			local row = Make.box(holder, at(1, 0, 0, 24 * s), at(0, 0, 0, side + 32 * s), { ZIndex = 3, Name = "Magic" })
			Make.list(row, true, 6 * s, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
			local sign = Make.box(row, at(0, 22 * s, 0, 22 * s))
			local mark = Icon.draw(sign, Icon.ofElement(beast.element), 22 * s, magic.main, C.ink, magic.light)
			mark.AnchorPoint, mark.Position = MIDDLE, CENTRE
			Make.outline(Make.word(row, "label", 19 * s, `{magic.name}, like your grimoire`, magic.light), C.ink, 1.6)
		end
		local share = now.count / now.of
		Motion.over(light :: Frame, 0.3, { Size = at(0, side * (0.9 + 0.9 * share), 0, side * (0.9 + 0.9 * share)) }, Enum.EasingStyle.Back)
		Motion.over(grow :: UIScale, 0.3, { Scale = 0.72 + 0.28 * share }, Enum.EasingStyle.Back)
		if loud and now.count > 0 then
			Burst.ring(holder, at(0.5, 0, 0, side * 0.5), magic.light, side * 0.5, side * 1.4, 0.4)
			Burst.sparks(holder, at(0.5, 0, 0, side * 0.5), magic.light, { count = 12, reach = side * 0.8, size = 10 * s })
		end
	end
end

function First.new(layer: Instance, place: Dials.Place): First
	local s = place.s
	local group = Dials.group(layer)
	local side = math.min(place.side, place.h - Fit.top - 150 * s)
	local left = place.left + 10 + (place.side - side) / 2
	local show = shape(group.holder("Beast", side, side + 60 * s, left, Fit.top + 20 * s, -place.side - 80, 0), s, side)
	-- the line of the steps does not shake and is not swallowed: the show takes it over
	local k = place.h / PAPER
	local line = Make.box(layer, at(0, 460 * k, 0, 110 * k), at(0.5, 0, 0, -120 * k), { AnchorPoint = Vector2.new(0.5, 0), ZIndex = 4, Name = "Steps" })
	local say = steps(line, k)
	Motion.each(line, function()
		line.Visible = not Link.showing()
	end)
	return {
		show = function(now, loud)
			say(if now.count == now.of then 2 else 1, loud)
			show(now, loud)
		end,
		slide = function(on)
			group.slide(on)
			Motion.over(line, 0.3, { Position = at(0.5, 0, 0, if on then 0 else -120 * k) }, Enum.EasingStyle.Quint)
		end,
		strain = group.strain, swallow = group.swallow,
	}
end

return First
