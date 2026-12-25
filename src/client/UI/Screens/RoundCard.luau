--!strict
-- The ink band that sweeps in when a round starts: "Wave 4" with the power it needs, or a boss with rays and a line.
-- Also what a round paid, a perfect dodge, a fallen captain and getting back up.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Power = require(Shared:WaitForChild("Rules"):WaitForChild("Power"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Plate = require(Parts.Plate)
local Column = require(script.Parent.Column)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)
local WORDS = { Easy = C.easy, Fair = C.fair, Hard = C.hard }
local TURN = -4

local RoundCard = {}

-- a band from edge to edge, a little crooked. Returns it and the box the words go in
local function band(gui: Instance, y: number, height: number, color: Color3): (Frame, Frame)
	local long = UDim2.new(1, px(200), 0, px(height))
	local strip = Make.box(gui, long, UDim2.new(0.5, 0, y, 0), { AnchorPoint = MIDDLE, Rotation = TURN, BackgroundColor3 = C.ink, BackgroundTransparency = 0.04, Name = "Band" })
	Make.smooth(strip)
	for _, side in { 0, 1 } do
		local edge = Make.box(strip, UDim2.new(1, 0, 0, px(2)), UDim2.new(0, 0, side, px(if side == 0 then 5 else -7)), { BackgroundColor3 = color })
		Make.smooth(edge)
	end
	return strip, Make.box(strip, UDim2.new(1, -px(200), 1, 0), at(0, 100, 0, 0), { Name = "Words" })
end
local function powerLine(parent: Instance, round: any, size: number): Frame
	local row = Make.box(parent, at(0, 300, 0, size + 4), nil, { Name = "Power" })
	Make.list(row, true, 8, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	Icon.draw(row, "power", size * 1.3, C.gold, C.ink)
	local need = round.recommended or 0
	Make.word(row, "label", size, `Power {Fmt.number(need)}`, C.parchment)
	if Link.State then
		local word = Power.word(Link.State.view.power, need)
		Make.word(row, "number", size * 1.2, word, (WORDS :: any)[word] or C.fair)
	end
	return row
end

function RoundCard.build(clean: any, _: any): ScreenGui
	local gui = clean:add(Fit.layer("RoundCard", Theme.Layer.bossBar + 1, true))
	local Run = Link.Run
	if not Run then
		return gui
	end
	local current: Instance? = nil
	-- One card at a time. seconds = how long it stays, high = its height: then it has a row in the column in the middle.
	-- Without one it fills the whole screen
	local function stage(seconds: number, high: number?): Frame
		if current then
			current:Destroy()
		end
		local box: Frame
		if high then
			box = Make.box(gui, at(0, 480, 0, high), at(0.5, 0, 0, 0), { AnchorPoint = Vector2.new(0.5, 0), Name = "Card" })
			Column.join(box, high, Column.sign)
		else
			box = Make.box(gui, UDim2.fromScale(1, 1), nil, { Name = "Card" })
		end
		current = box
		task.delay(seconds, function()
			if box.Parent then
				Column.leave(box)
				Motion.over(box, 0.2, { Position = box.Position - UDim2.fromScale(0.35, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				for _, item in box:GetDescendants() do
					if item:IsA("TextLabel") then
						Motion.over(item, 0.16, { TextTransparency = 1 })
					elseif item:IsA("UIStroke") then
						Motion.over(item, 0.16, { Transparency = 1 })
					elseif item:IsA("Frame") and item.BackgroundTransparency < 1 then
						Motion.over(item, 0.16, { BackgroundTransparency = 1 })
					end
				end
				task.wait(0.24)
				box:Destroy()
			end
		end)
		return box
	end
	-- far = how far the words come from the right
	local function sweep(strip: Frame, words: { GuiObject }, far: number)
		local full = strip.Size
		strip.Size = UDim2.new(0, 0, full.Y.Scale, full.Y.Offset)
		Motion.over(strip, 0.18, { Size = full }, Enum.EasingStyle.Quint)
		for i, word in words do
			local to = word.Position
			word.Position = to + at(0, far, 0, 0)
			Motion.over(word, 0.32, { Position = to }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.05 * i)
		end
	end

	local function wave(e: any)
		local box = stage(1.35, 86)
		local area = Content.area[Run.area]
		local element = Content.element[if area then area.element else "sound"]
		-- short, so the health and buttons at the sides stay in sight
		local strip = Plate.blade(box, Fit.pick(204, 236, 236), 78, UDim2.fromScale(0.5, 0.5), element.main, { Rotation = TURN })
		local title = Make.text(strip, "title", 52, `Wave {e.index}`, C.parchment, { Size = at(1, 0, 0, 50), Position = at(0, 0, 0, 3), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3 })
		local power = powerLine(strip, e, 19)
		power.AnchorPoint, power.Position, power.ZIndex = Vector2.new(0.5, 0), at(0.5, 0, 0, 48), 3
		sweep(strip, { title, power }, 44)
		Link.sound("ui.wave")
	end
	local function boss(e: any)
		local content = Content.boss[e.boss] or Content.beast[e.beast] :: any
		if not content then
			return
		end
		local element = Content.element[content.element]
		local box = stage(2.1)
		local rays = Plate.rays(box, UDim2.fromScale(1.6, 1.6), UDim2.fromScale(-0.3, -0.4), C.ink, 0.62, 7)
		if rays and not Motion.calm() then
			Motion.sway(rays, 0.09, { Rotation = 1.6 })
		end
		-- low, so the boss itself stays in sight above it
		local strip, inside = band(box, 0.68, 128, element.main)
		Make.fade(Make.box(strip, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = element.deep }), 0, { 0, 0.9, 0.3, 0.2, 0.7, 0.2, 1, 0.9 })
		local seal = Make.box(inside, at(0, 92, 0, 92), at(0.5, 0, 0.5, 0), { AnchorPoint = MIDDLE, Name = "Seal" })
		Icon.draw(seal, Icon.ofElement(content.element), 118, element.deep, C.ink, element.deep).Position = at(0, -13, 0, -13)
		local name = Make.text(inside, "title", 72, content.name, C.white, { Size = at(1, 0, 0, 70), Position = at(0, 0, 0, 8), TextXAlignment = Enum.TextXAlignment.Center })
		Make.outline(name, C.ink, 3)
		local title = Make.text(inside, "label", 20, content.title, element.light, { Size = at(1, 0, 0, 22), Position = at(0, 0, 0, 72), TextXAlignment = Enum.TextXAlignment.Center })
		local power = powerLine(inside, e, 19)
		power.AnchorPoint, power.Position = Vector2.new(0.5, 0), at(0.5, 0, 0, 95)
		sweep(strip, { name, title, power }, 170)
		Link.sound(if content.kind == "captain" then "ui.captain" else "ui.boss")
	end
	-- a short line that needs no band
	local function say(text: string, color: Color3, seconds: number, kind: string?, size: number?)
		local label = Make.text(stage(seconds, 60), kind or "title", size or 46, text, color, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
		Make.outline(label, C.ink, 3)
		Motion.pop(label, 1.35, "normal")
	end

	-- what the round paid: it counts up below the choice at the wall, then flies to where it is kept
	local paid: Frame? = nil
	local function pay(e: any)
		if paid then
			paid:Destroy()
		end
		local row = Make.box(gui, at(0, 360, 0, 36), at(0.5, 0, 0, 0), { AnchorPoint = Vector2.new(0.5, 0), Name = "Pay" })
		paid = row
		Make.list(row, true, 8, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
		local parts: { any } = {}
		local function part(icon: string, amount: number, color: Color3, spot: string)
			if amount <= 0 then
				return
			end
			Icon.draw(row, icon, 24, color, C.ink, C.white)
			local label = Make.word(row, "number", 28, "+0", C.white)
			Make.outline(label, C.ink, 2.4)
			local function write(n: number): string
				return "+" .. Fmt.number(n)
			end
			Motion.roll(label, 0, write)
			Motion.roll(label, amount, write, 0.5)
			Make.box(row, at(0, 6, 0, 4))
			table.insert(parts, { label = label, icon = icon, color = color, spot = spot })
		end
		part("ink", e.ink or 0, Content.element.ink.glow, "ink")
		part("power", e.power or 0, C.goldPale, "power")
		part("page", e.torn or 0, C.goldPale, "torn")
		if #parts == 0 then
			row:Destroy()
			return
		end
		Column.join(row, 36, Column.pay)
		Motion.pop(row, 0.6)
		Link.sound("ui.pay")
		task.delay(1.1, function()
			for _, p in parts do
				local target = Link.spots[p.spot]
				if target and target.Parent and p.label.Parent and gui.Enabled then
					Burst.fly(gui, Burst.placeOf(gui, p.label), Burst.placeOf(gui, target), if p.spot == "power" then nil else p.icon, p.color, if p.spot == "torn" then math.min(5, e.torn) else 9, function(i)
						Motion.beat(target, if p.spot == "power" then 1.12 else 1.35)
						if i % 2 == 1 then
							Link.sound(if p.spot == "ink" then "ui.drop" else "ui.spark")
						end
					end)
				end
			end
			if row.Parent then
				Column.leave(row)
				Motion.vanish(row)
			end
		end)
	end

	local function on(event: string, fn: (any) -> ())
		clean:add(Run.on(event, function(e)
			if gui.Enabled then
				fn(e or {})
			end
		end))
	end
	on("round", function(e)
		local book = if e.opening and Link.State then Content.book[Link.State.view.book] else nil
		if book then -- the first fight of the game introduces the new grimoire
			say(book.name, Content.element[book.element].light, 1.8, "title", 58)
		elseif e.race and (e.kind == "wave" or e.known) then
			return -- a race shows only bosses it has not met yet, see Screens/Race for the clock
		elseif e.kind == "wave" then
			task.delay(0.16, function() -- the choice at the wall goes first
				if Run.round == e and gui.Parent and gui.Enabled then
					wave(e)
				end
			end)
		else
			boss(e)
		end
	end)
	on("raced", function(e)
		if e.waves >= 3 then
			say(`{e.waves} waves in {Fmt.time(e.seconds)}`, C.goldPale, 2.6)
			Link.sound("ui.level")
		end
	end)
	-- the last enemy falls first, then the reward comes
	on("clear", function(e)
		if Run.race then
			return -- ink and power simply count up
		end
		task.delay(0.6, function()
			if gui.Parent and gui.Enabled then
				pay(e)
			end
		end)
	end)
	on("miss", function(e)
		if e.perfect then
			local wind = Content.element.air
			Burst.rise(gui, UDim2.fromScale(0.5, 0.42), "Perfect dodge", wind.light, 34)
			Burst.sparks(gui, UDim2.fromScale(0.5, 0.5), wind.main, { count = 14, reach = 120, size = 12, seconds = 0.6 })
			Link.sound("ui.perfect")
		end
	end)
	on("captain", function(e)
		local content = Content.boss[e.boss]
		if content and not Run.race then
			say(`{content.name} fell`, C.goldPale, 1.8)
		end
	end)
	on("wild", function(e)
		local beast = Content.beast[e.beast]
		if beast and not Run.race then
			say(`{beast.name} gave up`, Content.element[beast.element].light, 1.8)
		end
	end)
	on("down", function(e)
		say(`Back up in {e.seconds or 3}`, C.parchment, math.max(1, (e.seconds or 3) - 0.3), "number", 34)
	end)
	return gui
end

return RoundCard
