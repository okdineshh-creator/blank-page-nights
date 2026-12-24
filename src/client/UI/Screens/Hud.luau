--!strict
-- Always on screen. Top left: level, power, health, ink and the next goal. Top right: leave, auto and your book.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Bar = require(Parts.Bar)
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Plate = require(Parts.Plate)
local Ready = require(Parts.Ready)

local C = Theme.Color
local at = Fit.at

local Hud = {}

local function outlined(parent: Instance, kind: string, size: number, text: string, color: Color3, props: { [string]: any }): TextLabel
	local label = Make.word(parent, kind, size, text, color, props)
	Make.outline(label, C.ink, math.clamp(size * 0.075, 1.1, 2.4))
	return label
end

-- ───────────── top left ─────────────
local function crest(parent: Instance): (TextLabel, Frame)
	local box = Make.box(parent, at(0, 64, 0, 64), nil, { Name = "Crest" })
	local middle = UDim2.fromScale(0.5, 0.5)
	Plate.gem(box, middle, 64, C.ink)
	local line = Plate.gem(box, middle, 55, C.ink)
	Make.stroke(line, C.gold, 1.4)
	local cloak = Plate.gem(box, middle, 46, C.night)
	Make.fade(cloak, 45, { 0, 1, 1, 0.55 })
	local level = Make.text(box, "number", 23, "1", C.white, { TextXAlignment = Enum.TextXAlignment.Center })
	Make.outline(level, C.ink, 1.6)
	return level, cloak
end

local function topLeft(gui: Instance, clean: any, api: any)
	local box = Make.box(gui, at(0, 240, 0, 140), at(0, 6, 0, Fit.top + 3), { Name = "You" })
	local level, cloak = crest(box)
	local x = 70
	local powerRow = Make.box(box, at(0, 180, 0, 30), at(0, x, 0, -4), { Name = "Power" })
	Make.list(powerRow, true, 6, { VerticalAlignment = Enum.VerticalAlignment.Bottom })
	local power = outlined(powerRow, "number", 29, "0", C.goldPale, {})
	outlined(powerRow, "label", 14, "power", C.parchment, { Size = at(0, 0, 0, 20) })

	local health = Bar.new(box, 156, 13, at(0, x - 4, 0, 28), { color = C.health, ghost = true })
	local healthText = outlined(box, "number", 13, "", C.white, { Position = at(0, x + 158, 0, 28) })
	local xp = Bar.new(box, 156, 7, at(0, x - 4, 0, 43), { color = C.gold, border = 1.4 })

	local purse = Make.box(box, at(0, 220, 0, 20), at(0, x, 0, 53), { Name = "Purse" })
	Make.list(purse, true, 5)
	Icon.draw(purse, "ink", 15, C.parchment, C.ink)
	local ink = outlined(purse, "number", 17, "0", C.white, {})
	Make.box(purse, at(0, 5, 0, 5))
	Icon.draw(purse, "page", 14, C.parchment, C.ink)
	local torn = outlined(purse, "number", 17, "0", C.white, {})

	-- the next goal: tap to go there
	local goal = Button.bare(box, at(0, 226, 0, 41), at(0, 2, 0, 79), function()
		api.go()
	end)
	goal.Name = "Goal"
	Plate.ink(goal, UDim2.fromScale(1, 1), nil, { alpha = 0.88, inset = 3, gem = 6, gems = false, lineAlpha = 0.45 })
	Plate.gem(goal, at(0, 17, 0.5, 0), 11, C.gold)
	local words = Make.text(goal, "label", 17, "", C.textOnInk, { Position = at(0, 30, 0, 0), Size = at(1, -52, 1, -4), TextTruncate = Enum.TextTruncate.AtEnd })
	local arrow = Icon.draw(goal, "right", 13, C.gold, C.ink)
	arrow.AnchorPoint, arrow.Position = Vector2.new(1, 0.5), at(1, -9, 0.5, 0)
	local track = Make.box(goal, at(1, -44, 0, 2), at(0, 30, 1, -8), { BackgroundColor3 = C.gold, BackgroundTransparency = 0.75 })
	local fill = Make.box(track, UDim2.fromScale(0, 1), nil, { BackgroundColor3 = C.gold })

	local shownGoal, lastPower, lastLevel = "", 0, 0
	local function update(view: any)
		local first = lastLevel == 0
		level.Text = tostring(view.level)
		local clan = Content.clan[view.clan]
		cloak.BackgroundColor3 = if clan then clan.cloak else C.night
		Motion.roll(power, view.power)
		Motion.roll(ink, view.ink)
		torn.Text = tostring(view.torn)
		xp:set(view.xp / math.max(1, view.xpNeed), view.level ~= lastLevel)
		if not first and view.power > lastPower * 1.001 then
			Motion.beat(power, 1.16)
		end
		if not first and view.level > lastLevel then
			Motion.beat(level, 1.5)
		end
		lastPower, lastLevel = view.power, view.level
		if view.goal.text ~= shownGoal then
			shownGoal = view.goal.text
			words.Text = shownGoal
			if not first then
				words.Position = at(0, 44, 0, 0)
				Motion.to(words, "normal", { Position = at(0, 30, 0, 0) })
			end
		end
		Motion.to(fill, "big", { Size = UDim2.fromScale(math.clamp(view.goal.share, 0, 1), 1) })
	end
	local State, Run = Link.State, Link.Run
	if State then
		clean:add(State.on("*", update))
		if State.view then
			update(State.view)
		end
	end

	-- health is only shown while there is something to lose
	local function showHealth(now: boolean?)
		local inFight = Run ~= nil and Run.area ~= nil
		health.frame.Visible = inFight
		healthText.Visible = inFight
		xp.frame.Position = if inFight then at(0, x - 4, 0, 43) else at(0, x - 4, 0, 32)
		if inFight and Run.me and Run.me.max > 0 then
			health:set(Run.me.hp / Run.me.max, now)
			healthText.Text = Fmt.number(math.max(0, Run.me.hp))
		end
	end
	if Run then
		for _, event in { "enter", "leave", "hurt", "heal", "up", "down", "round" } do
			clean:add(Run.on(event, function()
				showHealth()
				if event == "hurt" then
					Motion.beat(health.frame, 1.06)
				end
			end))
		end
	end
	showHealth(true)
end

-- ───────────── top right ─────────────
local function topRight(gui: Instance, clean: any, api: any)
	local row = Make.box(gui, at(0, 260, 0, 44), at(1, -6, 0, math.max(6, (Fit.top - 44) / 2)), { AnchorPoint = Vector2.new(1, 0), Name = "Buttons" })
	Make.list(row, true, 7, { HorizontalAlignment = Enum.HorizontalAlignment.Right })
	local State, Run, Actions = Link.State, Link.Run, Link.Actions

	local leave = Button.icon(row, "leave", 44, UDim2.new(), function()
		if Actions then
			Actions.leave()
		end
	end, { name = "Leave" })

	local auto = Button.bare(row, at(0, 48, 0, 44), nil, function()
		if Actions and Run then
			Actions.setAuto(not Run.auto)
		end
	end)
	auto.Name = "Auto"
	local off = Make.box(auto, UDim2.fromScale(1, 1), nil, { Name = "OffLook" })
	local on = Make.box(auto, UDim2.fromScale(1, 1), nil, { Name = "OnLook" })
	local function look(box: Frame, plate: Color3, line: Color3, words: Color3): Frame
		Plate.ink(box, UDim2.fromScale(1, 1), nil, { alpha = 0.92, inset = 3, gem = 6, color = plate, line = line, lineAlpha = 0.7 })
		local sign = Icon.draw(box, "auto", 18, words, plate)
		sign.AnchorPoint, sign.Position = Vector2.new(0.5, 0.5), at(0.5, 0, 0, 15)
		Make.text(box, "number", 15, "Auto", words, { Position = at(0, 0, 0, 24), Size = at(1, 0, 0, 15), TextXAlignment = Enum.TextXAlignment.Center })
		return sign
	end
	look(off, C.ink, C.gold, C.parchment)
	local sign = look(on, C.gold, C.goldDeep, C.ink)
	Motion.sway(sign, 0.5, { Position = at(0.5, 4, 0, 15) })

	local book = Button.icon(row, "book", 44, UDim2.new(), function()
		api.open("home")
	end, { name = "Book", scale = 0.56, color = C.goldPale })
	local mark = Plate.gem(book, at(1, -4, 0, 4), 14, C.gold)
	Make.stroke(mark, C.ink, 2)

	local function update()
		local view = State and State.view
		leave.Visible = Run ~= nil and Run.area ~= nil
		auto.Visible = Run ~= nil and Ready.auto(view)
		on.Visible, off.Visible = Run ~= nil and Run.auto == true, not (Run and Run.auto)
		local ready = false
		for _, yes in Ready.of(view) do
			ready = ready or yes
		end
		mark.Visible = ready
	end
	if State then
		clean:add(State.on("*", update))
	end
	if Run then
		for _, event in { "enter", "leave", "auto" } do
			clean:add(Run.on(event, update))
		end
	end
	update()
end

function Hud.build(clean: any, api: any): ScreenGui
	local gui = clean:add(Fit.layer("Hud", Theme.Layer.hud))
	topLeft(gui, clean, api)
	topRight(gui, clean, api)
	return gui
end

return Hud
