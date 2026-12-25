--!strict
-- Top centre. In a wave: how far you are in this level and how many are left. Between waves: the level and what comes next.
-- With a boss: name, health and power needed.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Power = require(Shared:WaitForChild("Rules"):WaitForChild("Power"))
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
local Guide = require(script.Parent.Guide)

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

local OURS = 54 + 54 + 58 + 2 * 7 + 6 -- our three buttons on the right

-- ───────────── wave: one mark per round of this area ─────────────
local MARK = { wave = 14, mid = 21, captain = 30 }
local BETWEEN = 11

local function waveView(parent: Instance): any
	local box = Make.box(parent, UDim2.fromScale(1, 1), nil, { Name = "Wave", Visible = false })
	local blade = Plate.blade(box, 216, 34, at(0.5, 0, 0, 18), C.gold, { Name = "Words" })
	local words = Make.box(blade, at(1, -8, 1, 0), at(0, 4, 0, 0), { ZIndex = 3 })
	Make.list(words, true, 12, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	local title = Make.word(words, "number", 24, "", C.white)
	local left = Make.word(words, "number", 20, "", C.goldPale)
	local row = Make.box(box, at(1, 0, 0, 30), at(0, 0, 0, 35), { Name = "Marks" })
	return { box = box, blade = blade, title = title, left = left, row = row }
end
local function drawMarks(v: any, area: any, index: number)
	v.row:ClearAllChildren()
	local element = Content.element[area.element]
	v.left.TextColor3 = element.light
	for _, f in v.blade:GetChildren() do
		if f:IsA("Frame") and f.ZIndex == 1 then
			f.BackgroundColor3 = element.main
		end
	end
	local total = -BETWEEN
	for _, round in area.rounds do
		total += ((MARK :: any)[round.kind] or MARK.mid) + BETWEEN
	end
	-- the road to the captain, coloured as far as you have come
	local x = -total / 2
	local road = Make.box(v.row, at(0, total, 0, 5), at(0.5, 0, 0.5, 0), { AnchorPoint = MIDDLE, BackgroundColor3 = C.ink, Name = "Road" })
	Make.round(road)
	local walked = Make.box(v.row, at(0, 0, 0, 2.4), at(0.5, x, 0.5, 0), { AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = C.goldPale, Name = "Walked" })
	for i, round in area.rounds do
		local size = (MARK :: any)[round.kind] or MARK.mid
		local cell = Make.box(v.row, at(0, size, 0, size), at(0.5, x + size / 2, 0.5, 0), { AnchorPoint = MIDDLE, Name = round.kind, ZIndex = 2 })
		local done, now = i < index, i == index
		local middle = UDim2.fromScale(0.5, 0.5)
		local color = if now then C.white elseif done then C.gold elseif round.kind == "wave" then C.textQuiet else C.danger
		Plate.gem(cell, middle, size + 6, C.ink)
		Plate.gem(cell, middle, size, color)
		if round.kind == "captain" then
			Plate.gem(cell, middle, size - 5, C.ink)
			local crown = Icon.draw(cell, "crown", 16, color, C.ink)
			crown.AnchorPoint, crown.Position = MIDDLE, middle
		elseif round.kind ~= "wave" then
			Plate.gem(cell, middle, size * 0.42, C.ink)
		end
		if now then
			Motion.sway(Make.new("UIScale", cell, { Scale = 1 }), 0.55, { Scale = 1.28 })
			Motion.to(walked, "reveal", { Size = at(0, x + size / 2 + total / 2, 0, 2.4) })
		end
		x += size + BETWEEN
	end
end

-- ───────────── boss ─────────────
local function bossView(parent: Instance, width: number): any
	local box = Make.box(parent, UDim2.fromScale(1, 1), nil, { Name = "Boss", Visible = false })
	local name = outlined(box, "title", 31, "", C.white, { Size = at(1, -110, 0, 31), Position = at(0, 40, 0, -2) })
	local right = Make.box(box, at(0, 200, 0, 24), at(1, -10, 0, 6), { AnchorPoint = Vector2.new(1, 0), Name = "Power" })
	Make.list(right, true, 6, { HorizontalAlignment = Enum.HorizontalAlignment.Right })
	Icon.draw(right, "power", 21, C.gold, C.ink).LayoutOrder = -1
	local power = Make.word(right, "number", 18, "", C.parchment)
	Make.outline(power, C.ink, 1.8)
	local word = Make.word(right, "number", 21, "", C.fair)
	Make.outline(word, C.ink, 1.8)
	local bar = Bar.new(box, width - 18, 23, at(0, 18, 0, 31), { ghost = true, border = 2.6 })
	local flash = Make.box(bar.frame, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.white, BackgroundTransparency = 1, ZIndex = 8, Name = "Flash" })
	Make.corner(flash, 6)
	-- the seal on the left end shows the boss's magic
	local seal = Plate.gem(box, at(0, 19, 0, 42), 50, C.ink)
	local face = Plate.gem(box, at(0, 19, 0, 42), 42, C.gold)
	local sign = Make.box(box, at(0, 23, 0, 23), at(0, 19, 0, 42), { AnchorPoint = MIDDLE, Name = "Magic" })
	return { box = box, width = width, name = name, power = power, word = word, bar = bar, sign = sign, seal = seal, face = face, flash = flash, marks = {} }
end

local function dressBoss(v: any, name: string, element: any, phases: { number }, round: any)
	v.name.Text = name
	v.sign:ClearAllChildren()
	v.face.BackgroundColor3 = element.main
	Icon.draw(v.sign, Icon.ofElement(element.id), 23, C.white, element.main, element.deep)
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
	v.power.Text = if round and round.recommended then Fmt.number(round.recommended) else ""
	v.power.Parent.Visible = v.power.Text ~= ""
	v.word.Text = if round and round.recommended and Link.State then Power.word(Link.State.view.power, round.recommended) else ""
	v.word.TextColor3 = (WORDS :: any)[v.word.Text] or C.fair
	-- a long name gets smaller. A letter takes about 0.3 of its height
	local room = v.width - 40 - 24 - 27 - 5.5 * #v.power.Text - 6.5 * #v.word.Text
	v.name.TextSize = Fit.px(math.min(31, room / (0.29 * #name)))
end

-- The boss is out of breath: every blow counts more for a moment. The bar burns gold, one line says so, and the bar below
-- that line shows how long it lasts
local function breathless(v: any, seconds: number)
	local old = v.box:FindFirstChild("Breathless")
	if old then
		old:Destroy()
	end
	local all = Make.box(v.box, UDim2.fromScale(1, 1), nil, { ZIndex = 0, Name = "Breathless" })
	local edge = Make.box(all, at(0, v.width - 18, 0, 23), at(0, 18, 0, 31), { Name = "Edge" })
	Make.corner(edge, 6)
	local fire = Make.stroke(edge, C.gold, 3.4)
	Motion.sway(fire, 0.16, { Thickness = Fit.px(6.5), Color = C.goldPale })
	local line = Make.box(all, at(0, 170, 0, 34), at(0.5, 0, 0, 80), { AnchorPoint = MIDDLE, Name = "Line" })
	Plate.blade(line, 146, 34, UDim2.fromScale(0.5, 0.5), C.ink, nil, C.gold)
	Make.text(line, "number", 24, "Strike now", C.ink, { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4 })
	local time = Make.box(all, at(0, 146, 0, 5), at(0.5, 0, 0, 103), { AnchorPoint = MIDDLE, BackgroundColor3 = C.goldPale, Name = "Time" })
	Make.stroke(time, C.ink, 2)
	Motion.pop(line, 1.7, "quick")
	Motion.over(time, seconds, { Size = at(0, 0, 0, 5) }, Enum.EasingStyle.Linear)
	Burst.sparks(all, at(0.5, 0, 0, 42), C.goldPale, { count = 16, reach = v.width * 0.4, size = 11 })
	task.delay(seconds, function()
		if all.Parent then
			fire:Destroy()
			time:Destroy()
			Motion.vanish(line, 0.18)
			task.delay(0.2, all.Destroy, all)
		end
	end)
end

function BossBar.build(clean: any, _: any): ScreenGui
	local gui = clean:add(Fit.layer("BossBar", Theme.Layer.bossBar))
	local width = math.clamp(Fit.room(OURS), 250, 560)
	local box = Make.box(gui, at(0, width, 0, 66), at(0.5, 0, 0, 3), { AnchorPoint = Vector2.new(0.5, 0), Name = "Top" })
	local wave, boss = waveView(box), bossView(box, width)
	local Run = Link.Run
	if not Run then
		return gui
	end
	local mode = "none"
	local alive, shownAlive = 0, 0

	local function show(next: string)
		if next == mode then
			return
		end
		mode = next
		wave.box.Visible, boss.box.Visible = mode == "wave", mode == "boss"
		local shown = if mode == "wave" then wave.box else boss.box
		shown.Position = at(0, 0, 0, -90)
		Motion.to(shown, "normal", { Position = UDim2.new() })
	end
	local function count()
		alive = 0
		for _, foe in Run.enemies do
			alive += if foe.hp > 0 then 1 else 0
		end
		local round = Run.round
		if mode == "wave" and round and not Run.gate then
			wave.title.Text = `Wave {round.index}`
			wave.left.Text = if alive == 0 then "" elseif Run.inside then `{alive} left` else "Go in"
			if wave.left.Visible and alive < shownAlive and alive > 0 then
				Motion.beat(wave.left, 1.4)
			end
			shownAlive = alive
			wave.left.Visible = alive > 0
		end
	end
	-- a wall stands: which level this is and what waits behind it
	local function gate(e: any)
		local area = Content.area[Run.area]
		if not area or not e then
			return
		end
		show("wave")
		drawMarks(wave, area, e.index or 1)
		wave.title.Text = `Level {Run.level or e.level or 1}`
		wave.left.Text = if e.shut then "Cleared" elseif e.next then `Level {e.level} next` elseif e.boss or e.beast then "Boss next" else `Wave {e.index} next`
		wave.left.Visible, shownAlive = true, 0
	end
	local function round(e: any)
		local area = Content.area[Run.area]
		if not area or not e then
			return
		elseif e.opening then
			show("none")
			return
		end
		if e.kind == "wave" then
			show("wave")
			drawMarks(wave, area, e.index)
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
			if e.stagger or e.big then
				boss.flash.BackgroundTransparency = if e.stagger then 0 else 0.35
				Motion.over(boss.flash, 0.3, { BackgroundTransparency = 1 })
				Motion.shake(boss.box, Fit.px(if e.stagger then 9 else 4), if e.stagger then 0.45 else 0.22)
			end
		end
	end
	-- at a wall the tutorial has this place for itself
	local function room()
		box.Visible = not (Run.phase == "gate" and Guide.on())
	end
	clean:add(Guide.changed:connect(room))
	room()
	local on = function(event: string, fn: (any) -> ())
		clean:add(Run.on(event, fn))
	end
	on("round", round)
	on("gate", gate)
	on("spawn", count)
	on("inside", count)
	on("hit", hurt)
	on("die", function(e)
		hurt({ id = e.id, foe = e.foe, hp = 0 })
		task.defer(count)
	end)
	on("open", function(e)
		if mode == "boss" and e.foe and (e.foe.boss or e.foe == Run.boss) then
			breathless(boss, e.time or 2)
		end
	end)
	on("phase", function(e)
		local mark = boss.marks[(e.n or 2) - 1]
		if mark then
			Burst.sparks(mark, UDim2.fromScale(0.5, 0.5), C.goldPale, { count = 12, reach = 60 })
			task.delay(0.6, mark.Destroy, mark)
		end
		Motion.beat(boss.box, 1.08)
	end)
	on("leave", function()
		show("none")
	end)
	on("clear", function()
		if mode ~= "wave" then
			show("none")
		end
	end)
	if Run.area and Run.gate then
		gate(Run.gate)
	elseif Run.area and Run.round then
		round(Run.round)
		if Run.boss then
			boss.bar:set(Run.boss.hp / math.max(1, Run.boss.max), true)
		end
	end
	return gui
end

return BossBar
