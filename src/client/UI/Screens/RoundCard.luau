--!strict
-- The ink band that sweeps in when a round starts: "Wave 4" with the power it needs, or a boss with rays and a line.
-- Also the short lines for a cleared round, a fallen captain and getting back up.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Plate = require(Parts.Plate)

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
	Icon.draw(row, "power", size * 0.8, C.gold, C.ink)
	Make.word(row, "label", size, `Power {Fmt.number(round.recommended or 0)}`, C.parchment)
	Make.word(row, "number", size * 1.2, round.word or "", (WORDS :: any)[round.word or ""] or C.fair)
	return row
end

function RoundCard.build(clean: any, _: any): ScreenGui
	local gui = clean:add(Fit.layer("RoundCard", Theme.Layer.bossBar + 1, true))
	local Run = Link.Run
	if not Run then
		return gui
	end
	local current: Instance? = nil
	-- one card at a time. seconds = how long it stays
	local function stage(seconds: number): Frame
		if current then
			current:Destroy()
		end
		local box = Make.box(gui, UDim2.fromScale(1, 1), nil, { Name = "Card" })
		current = box
		task.delay(seconds, function()
			if box.Parent then
				Motion.over(box, 0.2, { Position = UDim2.fromScale(-0.35, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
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
	local function sweep(strip: Frame, words: { GuiObject })
		local full = strip.Size
		strip.Size = UDim2.new(0, 0, full.Y.Scale, full.Y.Offset)
		Motion.over(strip, 0.18, { Size = full }, Enum.EasingStyle.Quint)
		for i, word in words do
			local to = word.Position
			word.Position = to + at(0, 170, 0, 0)
			Motion.over(word, 0.32, { Position = to }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.05 * i)
		end
	end

	local function wave(e: any)
		local box = stage(1.35)
		-- short, so the health and buttons at the sides stay in sight
		local strip = Plate.blade(box, Fit.pick(204, 236, 236), 78, UDim2.fromScale(0.5, 0.33), C.gold, { Rotation = TURN })
		local title = Make.text(strip, "title", 52, `Wave {e.number}`, C.parchment, { Size = at(1, 0, 0, 50), Position = at(0, 0, 0, 3), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3 })
		local power = powerLine(strip, e, 18)
		power.AnchorPoint, power.Position, power.ZIndex = Vector2.new(0.5, 0), at(0.5, 0, 0, 48), 3
		sweep(strip, { title, power })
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
		local power = powerLine(inside, e, 17)
		power.AnchorPoint, power.Position = Vector2.new(0.5, 0), at(0.5, 0, 0, 95)
		sweep(strip, { name, title, power })
		Link.sound(if content.kind == "captain" then "ui.captain" else "ui.boss")
	end
	-- a short line that needs no band
	local function say(text: string, color: Color3, seconds: number, kind: string?, size: number?)
		local box = stage(seconds)
		local label = Make.text(box, kind or "title", size or 46, text, color, { Size = at(1, 0, 0, 60), Position = UDim2.fromScale(0, 0.3), TextXAlignment = Enum.TextXAlignment.Center })
		Make.outline(label, C.ink, 3)
		Motion.pop(label, 1.35, "normal")
	end

	-- what the round paid, right under the boss bar
	local function pay(e: any)
		local row = Make.box(gui, at(0, 320, 0, 30), at(0.5, 0, 0, 74), { AnchorPoint = Vector2.new(0.5, 0), Name = "Pay" })
		Make.list(row, true, 7, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
		local function part(icon: string, amount: number, color: Color3, word: string?)
			if amount <= 0 then
				return
			end
			Icon.draw(row, icon, 19, color, C.ink)
			local label = Make.word(row, "number", 23, "+0", color)
			Make.outline(label, C.ink, 2)
			Motion.roll(label, 0, function(n)
				return "+" .. Fmt.number(n) .. (word or "")
			end)
			Motion.roll(label, amount, function(n)
				return "+" .. Fmt.number(n) .. (word or "")
			end, 0.5)
			Make.box(row, at(0, 6, 0, 4))
		end
		part("ink", e.ink or 0, C.white)
		part("power", e.xp or 0, C.goldPale, " XP")
		part("page", e.torn or 0, C.goldPale)
		Motion.pop(row, 0.7)
		task.delay(1.5, function()
			local far = Motion.over(row, 0.35, { Position = UDim2.new(0, Fit.px(150), 0, Fit.px(110)) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			Motion.over(Make.new("UIScale", row), 0.35, { Scale = 0.3 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			far.Completed:Once(function()
				row:Destroy()
			end)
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
		if e.kind == "wave" then
			wave(e)
		else
			boss(e)
		end
	end)
	on("clear", pay)
	on("captain", function(e)
		local content = Content.boss[e.boss]
		if content then
			say(`{content.name} fell`, C.goldPale, 1.8)
		end
	end)
	on("wild", function(e)
		local beast = Content.beast[e.beast]
		if beast then
			say(if e.first then `{beast.name} trusts you` else `{beast.name} gave up`, Content.element[beast.element].light, 1.8)
		end
	end)
	on("down", function(e)
		say(`Back up in {e.seconds or 3}`, C.parchment, math.max(1, (e.seconds or 3) - 0.3), "number", 34)
	end)
	return gui
end

return RoundCard
