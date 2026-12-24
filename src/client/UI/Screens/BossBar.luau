--!strict
-- Top centre. In a wave: how far you are in this area and how many are left. With a boss: name, health and power needed.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Bar = require(Parts.Bar)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Plate = require(Parts.Plate)

local C = Theme.Color
local at = Fit.at
local MIDDLE = Vector2.new(0.5, 0.5)
local WORDS = { Easy = C.easy, Fair = C.fair, Hard = C.hard }

local BossBar = {}

local function outlined(parent: Instance, kind: string, size: number, text: string, color: Color3, props: { [string]: any }): TextLabel
	local label = Make.text(parent, kind, size, text, color, props)
	Make.outline(label, C.ink, math.clamp(size * 0.075, 1.1, 2.4))
	return label
end

-- how much room there is between Roblox's buttons on the left and our three on the right
local OURS = 44 + 48 + 44 + 3 * 7 + 6
local function roomWide(): number
	local half = Fit.w / 2 - math.max(Fit.left, OURS) - 8
	return math.clamp(half * 2, 250, 560)
end

-- ───────────── wave: one mark per round of this area ─────────────
local function waveView(parent: Instance): any
	local box = Make.box(parent, UDim2.fromScale(1, 1), nil, { Name = "Wave", Visible = false })
	local words = Make.box(box, at(1, 0, 0, 24), at(0, 0, 0, 2), { Name = "Words" })
	Make.list(words, true, 9, { HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Bottom })
	local title = Make.word(words, "number", 22, "", C.white)
	Make.outline(title, C.ink, 1.7)
	local left = Make.word(words, "label", 17, "", C.goldPale, { Size = at(0, 0, 0, 19) })
	Make.outline(left, C.ink, 1.4)
	local row = Make.box(box, at(1, 0, 0, 20), at(0, 0, 0, 27), { Name = "Marks" })
	Make.list(row, true, 9, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	return { box = box, title = title, left = left, row = row }
end
local function drawMarks(v: any, area: any, index: number)
	v.row:ClearAllChildren()
	Make.list(v.row, true, 9, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	for i, round in area.rounds do
		local big = round.kind ~= "wave"
		local size = if round.kind == "captain" then 26 elseif big then 17 else 11
		local cell = Make.box(v.row, at(0, size, 0, 20), nil, { LayoutOrder = i, Name = round.kind })
		local done, now = i < index, i == index
		local middle = UDim2.fromScale(0.5, 0.5)
		if round.kind == "captain" then
			Plate.gem(cell, middle, 33, if now then C.goldPale else C.goldDeep)
			Plate.gem(cell, middle, 29.5, C.ink)
			local crown = Icon.draw(cell, "crown", 15, if now then C.goldPale elseif done then C.gold else C.oldPage, C.ink)
			crown.AnchorPoint, crown.Position = MIDDLE, middle
		else
			Plate.gem(cell, middle, size + 5, C.ink)
			Plate.gem(cell, middle, size, if now then C.goldPale elseif done then C.gold else C.oldPage)
			if big then
				Plate.gem(cell, middle, size * 0.5, C.ink)
			elseif not done and not now then
				Plate.gem(cell, middle, size - 4, C.ink)
			end
		end
		if now then
			Motion.sway(Make.new("UIScale", cell, { Scale = 1 }), 0.6, { Scale = 1.25 })
		end
	end
end

-- ───────────── boss ─────────────
local function bossView(parent: Instance, width: number): any
	local box = Make.box(parent, UDim2.fromScale(1, 1), nil, { Name = "Boss", Visible = false })
	local name = outlined(box, "title", 28, "", C.white, { Size = at(1, -110, 0, 28), Position = at(0, 30, 0, 0) })
	local right = Make.box(box, at(0, 200, 0, 20), at(1, -10, 0, 9), { AnchorPoint = Vector2.new(1, 0), Name = "Power" })
	Make.list(right, true, 5, { HorizontalAlignment = Enum.HorizontalAlignment.Right })
	local power = Make.word(right, "number", 15, "", C.parchment)
	Make.outline(power, C.ink, 1.8)
	local word = Make.word(right, "number", 17, "", C.fair)
	Make.outline(word, C.ink, 1.8)
	local bar = Bar.new(box, width - 14, 18, at(0, 14, 0, 31), { ghost = true, border = 2.4 })
	-- the seal on the left end shows the boss's magic
	local seal = Plate.gem(box, at(0, 15, 0, 40), 38, C.ink)
	Make.stroke(seal, C.gold, 1.4)
	local sign = Make.box(box, at(0, 20, 0, 20), at(0, 15, 0, 40), { AnchorPoint = MIDDLE, Name = "Magic" })
	return { box = box, name = name, power = power, word = word, bar = bar, sign = sign, marks = {}, id = nil }
end

local function dressBoss(v: any, name: string, element: any, phases: { number }, round: any)
	v.name.Text = name
	v.sign:ClearAllChildren()
	Icon.draw(v.sign, Icon.ofElement(element.id), 20, element.light, C.ink, element.main)
	v.bar:paint(element.main, element.light)
	for _, mark in v.marks do
		mark:Destroy()
	end
	v.marks = {}
	for _, share in phases do
		local mark = v.bar:mark(share, C.ink)
		Plate.gem(mark, UDim2.fromScale(0.5, 0), 9, C.ink, { ZIndex = 6 })
		Plate.gem(mark, UDim2.fromScale(0.5, 0), 5, C.goldPale, { ZIndex = 7 })
		table.insert(v.marks, mark)
	end
	v.power.Text = if round and round.recommended then `Power {Fmt.number(round.recommended)}` else ""
	v.word.Text = if round and round.word then round.word else ""
	v.word.TextColor3 = (WORDS :: any)[v.word.Text] or C.fair
end

function BossBar.build(clean: any, _: any): ScreenGui
	local gui = clean:add(Fit.layer("BossBar", Theme.Layer.bossBar))
	local width = roomWide()
	local box = Make.box(gui, at(0, width, 0, 56), at(0.5, 0, 0, 3), { AnchorPoint = Vector2.new(0.5, 0), Name = "Top" })
	local wave, boss = waveView(box), bossView(box, width)
	local Run = Link.Run
	if not Run then
		return gui
	end
	local mode = "none"
	local alive = 0

	local function show(next: string)
		if next == mode then
			return
		end
		mode = next
		wave.box.Visible, boss.box.Visible = mode == "wave", mode == "boss" or mode == "barrier"
		local shown = if mode == "wave" then wave.box else boss.box
		shown.Position = at(0, 0, 0, -70)
		Motion.to(shown, "normal", { Position = UDim2.new() })
	end
	local function count()
		alive = 0
		for _, foe in Run.enemies do
			alive += if foe.hp > 0 then 1 else 0
		end
		local round = Run.round
		if mode == "wave" and round then
			wave.title.Text = `Wave {round.number}`
			wave.left.Text = if alive > 0 then `{alive} left` else ""
			wave.left.Visible = alive > 0
		end
	end
	local function round(e: any)
		local area = Content.area[Run.area]
		if not area or not e then
			return
		end
		if e.kind == "wave" then
			show("wave")
			drawMarks(wave, area, (e.number - 1) % math.max(1, #area.rounds) + 1)
			count()
			return
		end
		local content = Content.boss[e.boss] or Content.beast[e.beast] :: any
		if content then
			dressBoss(boss, content.name, Content.element[content.element], content.phases or {}, e)
			boss.bar:set(0, true)
			show("boss")
			Motion.over(boss.bar.fill, 0.7, { Size = UDim2.fromOffset(boss.bar.room, boss.bar.inner) }, Enum.EasingStyle.Quint)
			boss.bar.fill.Visible = true
			boss.bar.share = 1
		end
	end
	local function hurt(e: any)
		local foe = e.foe or Run.enemies[e.id]
		if mode == "boss" and foe and (foe.boss or foe == Run.boss) then
			boss.bar:set((e.hp or foe.hp) / math.max(1, foe.max))
			if e.big then
				Motion.beat(boss.box, 1.03)
			end
		end
	end
	local on = function(event: string, fn: (any) -> ())
		clean:add(Run.on(event, fn))
	end
	on("round", round)
	on("spawn", count)
	on("hit", hurt)
	on("die", function(e)
		hurt({ id = e.id, foe = e.foe, hp = 0 })
		task.defer(count)
	end)
	on("phase", function(e)
		local mark = boss.marks[(e.n or 2) - 1]
		if mark then
			mark:Destroy()
		end
		Motion.beat(boss.box, 1.08)
	end)
	on("barrier", function(e)
		local area = Content.area[Run.area]
		if not area or e.crack == 3 then
			show("none")
			return
		end
		if mode ~= "barrier" then
			dressBoss(boss, "The barrier", Content.element[area.element], { 0.66, 0.33 }, Run.round)
			show("barrier")
		end
		boss.bar:set(e.hp / math.max(1, e.max))
	end)
	on("leave", function()
		show("none")
	end)
	on("clear", function()
		if mode ~= "wave" then
			show("none")
		end
	end)
	if Run.area and Run.round then
		round(Run.round)
		if Run.boss then
			boss.bar:set(Run.boss.hp / math.max(1, Run.boss.max), true)
		end
	end
	return gui
end

return BossBar
