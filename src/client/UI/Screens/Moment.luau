--!strict
-- "You got stronger." A star with a ribbon for every new level, a richer one when it brings a spell,
-- and a whole blank page for a rebirth.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Plate = require(Parts.Plate)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)
local CENTER = UDim2.fromScale(0.5, 0.5)
local MID = Enum.TextXAlignment.Center

local Moment = {}

-- a twelve-pointed star with an ink heart and a number in it
local function star(parent: Instance, position: UDim2, size: number, color: Color3, number: string): (Frame, TextLabel)
	local box = Make.box(parent, at(0, size, 0, size), position, { AnchorPoint = MIDDLE, Name = "Star" })
	for i = 1, 3 do
		local square = Make.box(box, at(0, size * 0.76, 0, size * 0.76), CENTER, { AnchorPoint = MIDDLE, Rotation = i * 30, BackgroundColor3 = color, Name = "Point" })
		Make.smooth(square)
		Make.stroke(square, C.ink, 2.6)
		Motion.spin(square, 14, { Rotation = i * 30 + 360 })
	end
	local plate = Make.box(box, at(0, size * 0.68, 0, size * 0.68), CENTER, { AnchorPoint = MIDDLE, BackgroundColor3 = C.ink, ZIndex = 2 })
	Make.round(plate)
	local ring = Make.new("UIStroke", plate, { Color = C.pageWhite, Thickness = px(3) })
	ring.Name = "Ring"
	local label = Make.text(box, "number", size * (if #number > 2 then 0.32 else 0.42), number, C.white, { TextXAlignment = MID, ZIndex = 3 })
	return box, label
end

-- a ribbon that opens from its middle
local function ribbon(parent: Instance, position: UDim2, w: number, h: number, edge: Color3, words: string, size: number, color: Color3, icon: string?): Frame
	local blade = Plate.blade(parent, w, h, position, edge, { Name = "Ribbon" })
	local row = Make.box(blade, UDim2.fromScale(1, 1), nil, { ZIndex = 3, Name = "Row" })
	Make.list(row, true, 7, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	if icon then
		Icon.draw(row, icon, size, color, C.ink)
	end
	Make.word(row, "number", size, words, color)
	local full = blade.Size
	blade.Size = UDim2.new(0, 0, full.Y.Scale, full.Y.Offset)
	row.Visible = false
	Motion.over(blade, 0.24, { Size = full }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.12)
	task.delay(0.2, function()
		row.Visible = true
	end)
	return blade
end

-- the spell a level brings, if it brings one
local function gift(view: any, from: number): any
	for slot, need in Config.Skill :: any do
		if from < need and view.level >= need and Content.book[view.book] then
			return (Content.spellsOf(view.book) :: any)[slot]
		end
	end
	return nil
end

-- ───────────── rebirth: the page goes white and is written anew ─────────────
local function reborn(view: any)
	local gui = Fit.layer("Reborn", Theme.Layer.reveal, true)
	local halves = {}
	for i = 0, 1 do
		local half = Make.box(gui, UDim2.new(0.5, 1, 1, 0), UDim2.fromScale(i * 0.5, 0), { BackgroundColor3 = C.pageWhite, Active = true, Name = "Half" .. i })
		half.Position = UDim2.fromScale(i * 1.5 - 0.5, 0)
		Motion.over(half, 0.28, { Position = UDim2.fromScale(i * 0.5, 0) }, Enum.EasingStyle.Quint)
		halves[i + 1] = half
	end
	Link.sound("ui.reborn")
	local closed = false
	local box = Make.box(gui, UDim2.fromScale(1, 1), nil, { ZIndex = 5, Name = "Page", Visible = false })
	local function close()
		if closed then
			return
		end
		closed = true
		box:Destroy()
		for i, half in halves do
			Motion.over(half, 0.5, { Position = UDim2.fromScale(if i == 1 then -0.6 else 1.1, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		end
		task.delay(0.55, gui.Destroy, gui)
	end
	task.delay(0.55, function()
		if closed then
			return
		end
		box.Visible = true
		local rays = Plate.rays(box, UDim2.fromScale(1.5, 1.5), UDim2.fromScale(-0.25, -0.38), C.gold, 0.3, 9)
		if rays then
			Motion.sway(rays, 6, { Rotation = 14 })
		end
		local clan = Content.clan[view.clan]
		local color = if clan then clan.cloak else C.gold
		local big = star(box, UDim2.fromScale(0.5, 0.3), 128, C.gold, tostring(view.rebirths))
		Motion.pop(big, 0.1, "reveal")
		Burst.sparks(box, UDim2.fromScale(0.5, 0.3), color, { count = 26, reach = 260, size = 18, seconds = 1.1 })
		Burst.ring(box, UDim2.fromScale(0.5, 0.3), C.gold, 100, 620, 0.9)
		local title = Make.text(box, "title", 74, "Reborn", C.ink, { Size = at(1, 0, 0, 74), Position = UDim2.fromScale(0.5, 0.53), AnchorPoint = MIDDLE, TextXAlignment = MID })
		Motion.pop(title, 2.2, "big")
		ribbon(box, at(0.5, 0, 0.655, 0), 260, 40, C.gold, view.rank, 25, C.goldPale, "crown")
		-- what this rebirth brings
		local perk: any = nil
		for i, p in Config.Rebirth.perks :: any do
			perk = if (p.at or i) == view.rebirths then p else perk
		end
		local more = Config.Rebirth.damagePer * 100
		local words = if perk then `{perk.name}: {perk.text}` else `+{more}% damage and ink`
		Make.text(box, "body", 23, words, C.textOnPage, { Size = at(1, 0, 0, 26), Position = UDim2.fromScale(0.5, 0.755), AnchorPoint = MIDDLE, TextXAlignment = MID })
		local go = Button.gold(box, "Begin again", at(0, 190, 0, 50), UDim2.fromScale(0.5, 0.87), close, { text = 23 })
		go.AnchorPoint = MIDDLE
		Motion.pop(go, 0.4)
	end)
	task.delay(8, close)
end

function Moment.build(clean: any, _: any): ScreenGui
	local gui = clean:add(Fit.layer("Moment", Theme.Layer.menu - 2))
	local State = Link.State
	if not State then
		return gui
	end
	local now: { box: Frame, label: TextLabel, star: Frame, ends: number }? = nil

	local function leave(card: any)
		if now == card then
			now = nil
		end
		-- it shrinks into the clan sign, where the level is kept
		local target = Link.spots.you
		local to = if target and target.Parent then Burst.placeOf(gui, target) else UDim2.fromScale(0.5, 1)
		Motion.over(card.box, 0.3, { Position = to }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		Motion.over(Make.new("UIScale", card.box), 0.3, { Scale = 0.1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Once(function()
			card.box:Destroy()
			if target and target.Parent then
				Motion.beat(target, 1.3)
			end
		end)
	end
	local function levelUp(view: any, from: number)
		local spell = gift(view, from)
		if now and not spell then
			-- another level while the card is still up: count on
			now.label.Text = tostring(view.level)
			now.ends = os.clock() + 1.1
			Motion.beat(now.star, 1.3)
			return
		elseif now then
			now.box:Destroy()
		end
		local book = Content.book[view.book]
		local element = if book then Content.element[book.element] else nil
		local color = if spell and element then element.main else C.gold
		local box = Make.box(gui, at(0, 10, 0, 10), UDim2.fromScale(0.5, 0.345), { AnchorPoint = MIDDLE, Name = "Level" })
		local badge, label = star(box, at(0.5, 0, 0.5, -18), 88, color, tostring(view.level))
		Motion.pop(badge, 0.1, "big")
		Burst.sparks(box, at(0.5, 0, 0.5, -18), color, { count = 18, reach = 120, size = 13, seconds = 0.6, z = 0 })
		Burst.ring(box, at(0.5, 0, 0.5, -18), color, 70, 230, 0.5)
		if spell and element then
			ribbon(box, at(0.5, 0, 0.5, 43), 190, 36, element.main, "New spell", 24, C.white)
			ribbon(box, at(0.5, 0, 0.5, 80), 230, 34, element.main, spell.name or "", 22, element.light, Icon.ofAttack(spell))
		else
			ribbon(box, at(0.5, 0, 0.5, 43), 150, 36, color, "Level up", 24, C.white)
		end
		Link.sound(if spell then "ui.spell" else "ui.level")
		local card = { box = box, label = label, star = badge, ends = os.clock() + (if spell then 2.4 else 1.3) }
		now = card
		task.spawn(function()
			while card.box.Parent and os.clock() < card.ends do
				task.wait(0.1)
			end
			if card.box.Parent then
				leave(card)
			end
		end)
	end

	clean:add(State.on("*", function(view: any, old: any)
		if old.rebirths ~= nil and view.rebirths > old.rebirths then
			reborn(view)
		elseif old.level ~= nil and view.level > old.level and gui.Enabled then
			levelUp(view, old.level)
		end
	end))
	return gui
end

return Moment
