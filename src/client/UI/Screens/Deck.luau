--!strict
-- You, at the bottom: clan sign, level, power, health and the way to the next level. It sits on top of the fight
-- buttons when there is a keyboard, and left of them on phones, so Roblox's chat keeps its corner to itself.
-- Also the red edge of the screen when a hit hurts or health runs low.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Bar = require(Parts.Bar)
local Burst = require(Parts.Burst)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Plate = require(Parts.Plate)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local CENTER = UDim2.fromScale(0.5, 0.5)
local LOW = 0.3 -- share of health where the edge starts to beat
local ROW = 116 -- how high the fight buttons reach with a keyboard
local THUMB = 277 -- how far they reach from the right on phones
local HALF = 256 -- half of the longest row of buttons

local Deck = {}

local function outlined(parent: Instance, kind: string, size: number, text: string, color: Color3, props: { [string]: any }): TextLabel
	local label = Make.word(parent, kind, size, text, color, props)
	Make.outline(label, C.ink, math.clamp(size * 0.085, 1.4, 2.6))
	return label
end

-- ───────────── the edge of the screen ─────────────
local function edges(clean: any): { flash: () -> (), low: (boolean) -> () }
	local gui = clean:add(Fit.layer("Edge", Theme.Layer.hud - 2, true))
	local sides = {}
	for i, side in { { UDim2.fromScale(1, 0.24), UDim2.new(), 90 }, { UDim2.fromScale(1, 0.24), UDim2.fromScale(0, 0.76), 270 }, { UDim2.fromScale(0.13, 1), UDim2.new(), 0 }, { UDim2.fromScale(0.13, 1), UDim2.fromScale(0.87, 0), 180 } } do
		local f = Make.box(gui, side[1] :: UDim2, side[2] :: UDim2, { BackgroundColor3 = C.danger, BackgroundTransparency = 1, Name = "Side" .. i })
		Make.fade(f, side[3] :: number, { 0, 0.85, 0.35, 0.3, 1, 0 })
		table.insert(sides, f)
	end
	local beating = false
	local function to(alpha: number, seconds: number)
		for _, f in sides do
			Motion.over(f, seconds, { BackgroundTransparency = 1 - alpha }, Enum.EasingStyle.Sine)
		end
	end
	local calm = Motion.calm() or Link.setting("flashes", "on") == "off"
	return {
		flash = function()
			if not beating and not calm then
				for _, f in sides do
					f.BackgroundTransparency = 0.35
				end
				to(0, 0.4)
			end
		end,
		low = function(on: boolean)
			if on == beating then
				return
			end
			beating = on
			if not on then
				to(0, 0.3)
				return
			end
			if calm then
				to(0.5, 0.3)
				return
			end
			task.spawn(function()
				while beating and gui.Parent do
					to(0.75, 0.16)
					task.wait(0.2)
					to(0.28, 0.6)
					task.wait(0.62)
				end
			end)
		end,
	}
end

-- ───────────── the clan's sign ─────────────
local function crest(parent: Instance): (Frame, (any) -> ())
	local box = Make.box(parent, at(0, 64, 0, 64), at(0, 0, 0, 0), { Name = "Crest", ZIndex = 3 })
	Plate.gem(box, CENTER, 64, C.ink)
	local line = Plate.gem(box, CENTER, 54, C.night)
	Make.stroke(line, C.gold, 1.8)
	local sign: Frame? = nil
	local last = ""
	return box, function(clan: any)
		if (if clan then clan.id else "none") == last then
			return
		end
		last = if clan then clan.id else "none"
		if sign then
			sign:Destroy()
		end
		line.BackgroundColor3 = if clan then clan.cloak else C.night
		local new = Icon.draw(box, if clan then clan.emblem else "you", 30, if clan then clan.trim else C.gold, line.BackgroundColor3, C.pageWhite)
		new.AnchorPoint, new.Position = Vector2.new(0.5, 0.5), CENTER
		sign = new
	end
end

function Deck.build(clean: any, _: any): ScreenGui
	local gui = clean:add(Fit.layer("Deck", Theme.Layer.hud))
	local State, Run = Link.State, Link.Run
	local thumbs = Link.thumbs()
	local wide = Fit.pick(246, 290, 430)
	local middle = if thumbs then math.min(Fit.w / 2, Fit.w - THUMB - wide / 2) else Fit.w / 2
	-- a low, wide window has no height to give away: there it stands beside the buttons
	local beside = not thumbs and Fit.h < 600 and Fit.w >= 2 * (HALF + wide)
	local box = Make.box(gui, at(0, wide, 0, 64), at(0, middle, 1, -8), { AnchorPoint = Vector2.new(0.5, 1), Name = "You" })
	local sign, dress = crest(box)
	local x, room = 66, wide - 50

	local words = Make.box(box, at(1, -x, 0, 24), at(0, x, 0, -3), { Name = "Words" })
	local mine = Make.box(words, UDim2.fromScale(1, 1), nil, { Name = "Power" })
	Make.list(mine, true, 5)
	local stone = Icon.draw(mine, "power", 28, C.gold, C.ink)
	local power = outlined(mine, "number", 27, "0", C.goldPale, {})
	-- the power that the next level asks for
	local level = outlined(words, "label", Fit.pick(16, 18, 19), "", C.white, { AnchorPoint = Vector2.new(1, 0), Position = at(1, 0, 0, 5) })

	local health = Bar.new(box, room, 21, at(0, 50, 0, 22), { color = C.health, light = C.white, ghost = true, border = 2.4 })
	local healthText = Make.text(health.frame, "number", 17, "", C.white, { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8 })
	Make.outline(healthText, C.ink, 1.8)
	local way = Bar.new(box, room, 12, at(0, 50, 0, 45), { color = C.gold, light = C.goldPale, border = 2 })
	local shine = Make.box(way.frame, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.white, BackgroundTransparency = 1, ZIndex = 8, Name = "Shine" })
	Make.corner(shine, 4)
	local edge = edges(clean)
	Link.spots.power, Link.spots.you = power, sign

	-- ───────────── power, and the way to the next level ─────────────
	local lastLevel, lastPower, lastRise = 0, 0, 0
	local function opened(view: any, share: number)
		local clan = Content.clan[view.clan]
		local color = if clan then clan.trim else C.gold
		way:set(1)
		shine.BackgroundTransparency = 0.1
		Motion.over(shine, 0.5, { BackgroundTransparency = 1 })
		Motion.beat(sign, 1.45)
		Motion.beat(level, 1.5)
		Burst.sparks(box, at(0, 32, 0, 32), color, { count = 14, reach = 78, size = 11 })
		Burst.ring(box, at(0, 32, 0, 32), color, 50, 150, 0.5)
		task.delay(0.3, function()
			way:set(0, true)
			way:set(share)
		end)
	end
	local function update(view: any)
		local first = lastLevel == 0
		dress(Content.clan[view.clan])
		Motion.roll(power, view.power)
		local need = view.powerNext or view.power
		local share = math.clamp(view.power / math.max(1, need), 0, 1)
		level.Text = if view.canRebirth then "Rebirth ready" elseif share >= 1 then `Ready for level {view.level + 1}` else `{if wide < 400 then "Next" else `Level {view.level + 1}`} at {Fmt.number(need)}`
		level.TextColor3 = if view.canRebirth or share >= 1 then C.goldPale else C.white
		if not first and view.level > lastLevel then
			opened(view, share)
		else
			way:set(share, first)
		end
		local more = view.power - lastPower
		if not first and more > lastPower * 0.004 and gui.Enabled then
			Motion.beat(power, 1.25)
			Motion.beat(stone, 1.35)
			if os.clock() - lastRise > 0.5 and more >= 1 then
				lastRise = os.clock()
				Burst.rise(box, at(1, -26, 0, -6), "+" .. Fmt.number(more), C.easy, 22)
			end
		end
		lastLevel, lastPower = view.level, view.power
	end
	if State then
		clean:add(State.on("*", update))
		if State.view then
			update(State.view)
		end
	end

	-- ───────────── health, only while there is something to lose ─────────────
	local inFight: boolean? = nil
	local function place(now: boolean?)
		local fight = Run ~= nil and Run.area ~= nil
		if fight == inFight then
			return
		end
		inFight = fight
		health.frame.Visible = fight
		words.Position = at(0, x, 0, if fight then -3 else 9)
		way.frame.Position = at(0, 50, 0, if fight then 45 else 35)
		local to = at(0, middle, 1, if fight and not thumbs then -ROW else -8)
		if fight and beside then
			to = at(0, middle - HALF - wide / 2 - 10, 1, -26)
		end
		if now then
			box.Position = to
		else
			Motion.to(box, "big", { Position = to })
		end
		if not fight then
			edge.low(false)
		end
	end
	local function showHealth(now: boolean?)
		if Run and Run.area and Run.me.max > 0 then
			local share = Run.me.hp / Run.me.max
			health:set(share, now)
			health:paint(if share <= LOW then C.danger else C.health)
			healthText.Text = `{Fmt.number(math.max(0, Run.me.hp))} / {Fmt.number(Run.me.max)}`
			edge.low(share <= LOW and share > 0)
		end
	end
	if Run then
		for _, event in { "enter", "leave", "heal", "up", "down", "round" } do
			clean:add(Run.on(event, function()
				place()
				showHealth()
				if event == "heal" then
					Motion.beat(health.frame, 1.04)
				end
			end))
		end
		clean:add(Run.on("hurt", function()
			showHealth()
			Motion.shake(health.frame, px(5))
			edge.flash()
		end))
	end
	place(true)
	showHealth(true)
	return gui
end

return Deck
