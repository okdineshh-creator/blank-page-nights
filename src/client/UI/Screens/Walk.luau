--!strict
-- The button for the Aura Walk: slow steps with both hands in the pockets, just to look good. Round and dark, with a ring in
-- the colour of the grimoire that fills while you walk like that. The walk itself lives in Controllers/Stroll, which also
-- ends it when you attack or dodge. In the town it has the corner of the fight buttons for itself, during a run the edge.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Try = require(Shared:WaitForChild("Util"):WaitForChild("Try"))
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
local Ring = require(Parts.Ring)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE, CENTRE = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
local CENTER = Enum.TextXAlignment.Center
local LOOK = 0.25 -- seconds between two looks at whether the walk is possible

local Walk = {}

function Walk.build(clean: any, _: any): ScreenGui
	local gui = clean:add(Fit.layer("Walk", Theme.Layer.hud))
	local Stroll: any = Try.load(script.Parent.Parent.Parent:FindFirstChild("Controllers"), "Stroll")
	local State, Run = Link.State, Link.Run
	if not Stroll or not State then
		return gui
	end
	local thumbs = Link.thumbs()
	local size = Fit.pick(58, 62, 58)
	local box = Button.bare(gui, at(0, size, 0, size + 18), nil, function()
		if Link.call(Stroll, "can") ~= false or Stroll.on then
			Link.call(Stroll, "toggle")
		else
			Link.sound("ui.no")
		end
	end)
	box.AnchorPoint, box.Name, box.Visible = MIDDLE, "Aura Walk", false
	local face = Make.box(box, at(0, size, 0, size), at(0.5, 0, 0, size / 2), { AnchorPoint = MIDDLE, Name = "Face" })
	local light = Make.glow(face, UDim2.fromScale(2.3, 2.3), CENTRE, C.gold, 0.75, { ZIndex = 0, Name = "Light", Visible = false })
	local disc = Make.box(face, UDim2.fromScale(1, 1), CENTRE, { AnchorPoint = MIDDLE, BackgroundColor3 = C.ink, BackgroundTransparency = 0.12, ZIndex = 1, Name = "Disc" })
	Make.round(disc)
	local track = Ring.new(face, px(size), 4, C.oldPage)
	track:set(1)
	track.frame.ZIndex = 2
	for _, line in track.strokes do
		line.Transparency = 0.6
	end
	local ring = Ring.new(face, px(size), 4, C.gold)
	ring:set(0)
	ring.frame.ZIndex = 3
	local sign = Make.box(face, UDim2.fromScale(0.62, 0.62), CENTRE, { AnchorPoint = MIDDLE, ZIndex = 4, Name = "Sign" })
	local word = Page.loud(box, "number", 15, "Aura Walk", C.parchment, { Size = at(1, 40, 0, 16), Position = at(0, -20, 0, size + 2), TextXAlignment = CENTER })
	if not thumbs then
		Keys.sign(face, "stroll", 20, at(1, -3, 0, 3), { AnchorPoint = MIDDLE, ZIndex = 6 })
	end

	local magic: any = nil
	local full = 0 -- how far the ring is
	local function paint()
		local book = State.view and Content.book[State.view.book] -- the save arrives a moment after the screens
		magic = Content.element[if book then book.element else "paper"]
		local on = Stroll.on == true
		light.BackgroundColor3, light.Visible = magic.main, on
		ring:paint(magic.main)
		word.TextColor3 = if on then magic.light else C.parchment
		sign:ClearAllChildren()
		local man = Icon.draw(sign, "stroll", size * 0.62, if on then magic.light else C.parchment, C.ink)
		man.Size = UDim2.fromScale(1, 1)
	end
	local function switch()
		paint()
		if Stroll.on then
			Motion.beat(face, 1.2)
			Burst.ring(box, at(0.5, 0, 0, size / 2), magic.light, size, size * 2.6, 0.5)
			Burst.sparks(box, at(0.5, 0, 0, size / 2), magic.light, { count = 12, reach = size * 1.1, size = 10 })
			Link.sound("ui.spell")
		else
			Link.sound("ui.close")
		end
	end
	clean:add(Link.call(Stroll, "changed", switch))
	clean:add(State.on("book", paint))
	paint()

	-- where it stands, and whether it is there at all: not while a wave is fought on a phone
	local shown, spot = false, UDim2.new()
	local function place()
		local run = Run ~= nil and Run.area ~= nil
		local view = State.view
		local show = view ~= nil and view.book ~= "" and not view.opening and view.waves > 0 and not (run and thumbs and Run.phase ~= "gate")
		local to = if run and thumbs then at(0, 13 + size / 2, 0.5, -10) else at(1, -58, 1, -52)
		if show and (not shown or to ~= spot) then
			box.Visible, box.Position = true, to
			Motion.pop(box, 0.2)
		elseif shown and not show then
			box.Visible = false
		end
		shown, spot = show, to
	end
	local wait = 0
	Motion.each(box, function(dt, t)
		full = math.clamp(full + (if Stroll.on then dt / 0.5 else -dt / 0.22), 0, 1)
		ring:set(full)
		if Stroll.on and Motion.idle() then
			light.BackgroundTransparency = 0.3 + 0.14 * math.sin(t * 3)
		end
		wait -= dt
		if wait <= 0 then
			wait = LOOK
			place()
			local can = Stroll.on or not shown or Link.call(Stroll, "can") ~= false
			disc.BackgroundTransparency = if can then 0.12 else 0.55
			sign.Visible = can
			word.TextTransparency = if can then 0 else 0.5
		end
	end)
	Link.spots.stroll = box
	return gui
end

return Walk
