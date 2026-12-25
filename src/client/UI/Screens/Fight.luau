--!strict
-- The fight buttons. Every one has its own strong colour, sinks when pressed and answers every cast.
-- Under the right thumb on phones (Theme.Buttons), in a row with key names when there is a keyboard or pad.
-- Only what you can cast is shown, plus the next spell to learn. The book and the beast cast by themselves:
-- a small switch beside each of the two turns that off.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Skills = require(Shared:WaitForChild("Rules"):WaitForChild("Skills"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Keys = require(Parts.Keys)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Plate = require(Parts.Plate)
local Ring = require(Parts.Ring)
local Stamp = require(Parts.Stamp)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)
local CENTER = UDim2.fromScale(0.5, 0.5)
local SLOTS = { "basic", "skill1", "skill2", "special", "ultimate", "dodge" }
local WIDE = { basic = 84, skill1 = 70, skill2 = 70, special = 70, ultimate = 82, dodge = 66 } -- with a keyboard
local GAP = 14

local Fight = {}

-- the first fight shows only the attack. The other buttons appear when their lesson comes
local taught: { [string]: boolean } = { basic = true }

type Well = {
	slot: string, button: TextButton, holder: Frame, round: Stamp.Round, ring: Ring.Ring, veil: Frame, seconds: TextLabel, sign: Frame?, signBox: Frame,
	lock: TextLabel, key: string, shown: boolean, locked: boolean, cooling: boolean, color: Color3, star: { Frame }, size: number,
}

-- what a slot casts for this player: the attack, its magic, and what it is waiting for
local function slotOf(view: any, slot: string): (any, any, string?)
	local book = Content.book[view.book]
	if slot == "dodge" then
		return nil, nil, nil
	elseif not book then
		return nil, nil, "" -- nothing to cast with yet
	end
	local spells, beast = Content.spellsOf(view.book) :: any, Content.beast[view.beast]
	local element = Content.element[book.element]
	if slot == "special" then
		if beast then
			return beast.special, Content.element[beast.element], nil
		end
		return nil, nil, "Beast"
	elseif slot == "ultimate" then
		if beast then
			return beast.ultimate, Content.element[beast.element], nil
		end
		return spells.burst, element, nil
	end
	return spells[slot], element, if Skills.rank(view, slot) == 0 then "Learn" else nil
end

-- the three spells of a book share its magic but not their colour: main, deep and light.
-- Dodge is the colour of wind, or water when wind is already taken
local function paintOf(view: any, slot: string, element: any): Stamp.Paint
	if slot == "dodge" then
		local book, beast = Content.book[view.book], Content.beast[view.beast]
		local taken = (book and book.element == "air") or (beast and beast.element == "air")
		local wind = if taken then Content.element.water else Content.element.air
		return { main = wind.main, deep = wind.deep, sign = C.ink }
	end
	return Stamp.spell(slot, element)
end

local function well(parent: Instance, slot: string, size: number, position: UDim2): Well
	local s = px(size)
	local self: any = { slot = slot, key = "", shown = false, locked = false, cooling = false, color = C.gold, star = {}, size = size }
	local button = Make.new("TextButton", parent, {
		Name = slot, Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(math.max(s, px(52)), math.max(s, px(52))), Position = position, AnchorPoint = MIDDLE, Visible = false,
	})
	local holder = Make.box(button, UDim2.fromOffset(s, s), CENTER, { AnchorPoint = MIDDLE, Name = "Face" })
	if slot == "ultimate" then
		-- the big one sits on a gold star made of two squares
		for i = 1, 2 do
			local square = Make.box(holder, UDim2.fromOffset(math.round(s * 0.9), math.round(s * 0.9)), CENTER, { AnchorPoint = MIDDLE, Rotation = i * 45, BackgroundColor3 = C.goldPale, Name = "Star" })
			Make.smooth(square)
			Make.stroke(square, C.ink, 2.6)
			table.insert(self.star, square)
		end
	end
	self.round = Stamp.round(holder, s, { main = C.oldPage, deep = C.goldDeep, sign = C.ink })
	self.signBox = Make.box(self.round.face, UDim2.fromScale(0.62, 0.62), CENTER, { AnchorPoint = MIDDLE, Name = "Sign" })
	self.veil = Make.box(holder, UDim2.new(1, -px(6), 1, -px(6)), CENTER, { AnchorPoint = MIDDLE, BackgroundColor3 = C.ink, BackgroundTransparency = 0.5, Name = "Veil", Visible = false })
	Make.round(self.veil)
	self.ring = Ring.new(holder, s, 4.4, C.white)
	self.ring.frame.Visible = false
	self.seconds = Make.text(holder, "number", math.min(34, size * 0.44), "", C.white, { TextXAlignment = Enum.TextXAlignment.Center, Visible = false })
	Make.outline(self.seconds, C.ink, 2.4)
	self.lock = Make.text(self.round.face, "number", 17, "", C.ink, { TextXAlignment = Enum.TextXAlignment.Center, Visible = false, TextWrapped = true })
	self.button, self.holder = button, holder
	return self
end

-- the colour, the sign and whether it waits for something
local function dress(w: Well, view: any): boolean
	local attack, element, locked = slotOf(view, w.slot)
	local key = `{if attack then attack.id else w.slot}{locked or ""}{view.book}{view.beast}`
	if key == w.key then
		return false
	end
	local fresh = w.key ~= "" and w.locked and not locked
	w.key, w.locked = key, locked ~= nil
	if w.sign then
		w.sign:Destroy()
		w.sign = nil
	end
	w.lock.Visible = locked ~= nil
	local paint: Stamp.Paint
	if locked then
		paint = { main = C.oldPage, deep = C.goldDeep, sign = C.ink }
		w.lock.Text = string.gsub(locked, " ", "\n")
	else
		paint = paintOf(view, w.slot, element)
		local name = if w.slot == "dodge" then "dodge" else Icon.ofAttack(attack)
		local second = if w.slot == "ultimate" and element then element.deep elseif paint.sign == C.white and element then element.light else paint.main
		local sign = Icon.draw(w.signBox, name, w.size * 0.55, paint.sign, paint.main, second)
		sign.Size = UDim2.fromScale(1, 1)
		w.sign = sign
	end
	w.color = if w.slot == "ultimate" then C.gold else paint.main
	w.round.face.BackgroundColor3, w.round.lip.BackgroundColor3 = paint.main, paint.deep
	w.holder.Size = UDim2.fromOffset(px(w.size) * (if locked then 0.84 else 1), px(w.size) * (if locked then 0.84 else 1))
	return fresh
end

-- a small switch on the edge of a button: gold while the book or the beast casts by itself
local function auto(w: Well, setting: string, who: string, api: any)
	local reach = w.size * 0.42
	local b = Button.bare(w.button, at(0, 44, 0, 44), at(0.5, -reach - 22, 0.5, -reach - 22), function()
		local on = Link.setting(setting, "on") ~= "on"
		Link.call(Link.Actions, "setting", setting, if on then "on" else "off")
		api.toast(if on then `{who} attacks by itself` else `{who} waits for you`, "plain")
	end)
	b.Name, b.ZIndex = "Auto", 7
	Plate.gem(b, CENTER, 33, C.ink)
	local stone = Plate.gem(b, CENTER, 27, C.gold, { ZIndex = 2 })
	local sign: Frame? = nil
	return function()
		b.Visible = not Link.first
		local on = Link.setting(setting, "on") == "on"
		stone.BackgroundColor3 = if on then C.gold else C.night
		if sign then
			sign:Destroy()
		end
		local new = Icon.draw(b, "auto", 14, if on then C.ink else C.textQuiet, stone.BackgroundColor3)
		new.AnchorPoint, new.Position, new.ZIndex = MIDDLE, CENTER, 3
		sign = new
	end
end

local function earned(w: Well)
	Motion.pop(w.holder, 0.2, "big")
	Burst.ring(w.button, CENTER, w.color, w.size, w.size * 2.6, 0.6)
	Burst.sparks(w.button, CENTER, w.color, { count = 16, reach = w.size * 1.2, size = 12, seconds = 0.6 })
	Link.sound("ui.unlock")
end

function Fight.build(clean: any, api: any): ScreenGui
	local gui = clean:add(Fit.layer("Fight", Theme.Layer.hud + 1))
	local State, Run, Actions, Input = Link.State, Link.Run, Link.Actions, Link.Input
	local thumbs = Link.thumbs()
	local row = Make.box(gui, UDim2.fromScale(1, 1), nil, { Name = "Buttons" })
	local wells: { [string]: Well } = {}

	for _, slot in SLOTS do
		local place = (Theme.Buttons :: any)[slot]
		local w = if thumbs
			then well(row, slot, place.size, at(1, -place.x, 1, -place.y))
			else well(row, slot, (WIDE :: any)[slot], at(0.5, 0, 1, -62))
		wells[slot] = w
		Link.spots[slot] = w.button
		if not thumbs then
			Keys.sign(w.holder, slot, 24, UDim2.fromScale(0.5, 1), { AnchorPoint = MIDDLE, ZIndex = 6 })
		end
		w.button.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			Stamp.press(w.round, true)
			if w.locked then
				api.toast(if slot == "special" then "Forge a beast to fight with you" else "Learn this spell in the lobby", "plain")
				Motion.shake(w.holder, px(4))
				return
			end
			if not w.cooling then
				Burst.ring(w.button, CENTER, w.color, w.size, w.size * 1.6)
				Burst.sparks(w.button, CENTER, w.color, { count = if slot == "ultimate" then 14 else 7, reach = w.size * 0.85, z = 0 })
			end
			if Input then
				Link.call(Input, "press", slot)
			elseif Actions then
				if slot == "dodge" then
					Actions.dodge()
				else
					Actions.cast(slot)
				end
			end
		end)
		w.button.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				Stamp.press(w.round, false)
				Link.call(Input, "release", slot)
			end
		end)
	end

	local showBook = auto(wells.basic, "bookAuto", "Your grimoire", api)
	local showBeast = auto(wells.special, "beastAuto", "Your beast", api)

	-- with a keyboard the row stays in the middle, however many buttons there are
	local function spread(now: boolean?)
		if thumbs then
			return
		end
		local total = -GAP
		for _, slot in SLOTS do
			total += if wells[slot].shown then wells[slot].size + GAP else 0
		end
		local x = -total / 2
		for _, slot in SLOTS do
			local w = wells[slot]
			if w.shown then
				local to = at(0.5, x + w.size / 2, 1, -62)
				if now or not w.button.Visible then
					w.button.Position = to
				else
					Motion.to(w.button, "big", { Position = to })
				end
				x += w.size + GAP
			end
		end
	end
	local function update(now: any)
		local view = State and State.view
		if not view then
			return
		end
		Link.spots.beast = if Content.beast[view.beast] then wells.special.button else nil
		showBook()
		showBeast()
		local waiting, changed = false, false
		for _, slot in SLOTS do
			local w = wells[slot]
			local fresh = dress(w, view)
			-- only the next one to earn is shown
			local show = (view.book ~= "" and not (w.locked and waiting) or slot == "dodge") and (taught[slot] or not Link.first)
			waiting = waiting or w.locked
			if show ~= w.shown then
				w.shown, changed = show, true
			end
			if fresh then
				task.delay(0.1, earned, w)
			end
		end
		if changed then
			spread(now == true)
			for _, w in wells do
				w.button.Visible = w.shown
			end
		end
	end

	Motion.each(row, function(dt)
		if not Run or not gui.Enabled then
			return
		end
		local now = os.clock()
		for slot, w in wells do
			local cool = Run.cool and Run.cool[slot]
			local left = if cool then cool.ready - now else 0
			local cooling = left > 0.02 and not w.locked
			local long = cooling and cool.length > 0.8
			if cooling then
				if long then
					w.ring:set(1 - left / cool.length)
					local text = if left >= 1 then tostring(math.ceil(left)) else string.format("%.1f", left)
					if w.seconds.Text ~= text then
						w.seconds.Text = text
					end
				end
			elseif w.cooling and cool and cool.length > 0.8 then
				Motion.beat(w.holder, 1.2)
				Burst.ring(w.button, CENTER, C.white, w.size, w.size * 1.7, 0.4)
				if slot == "ultimate" then
					Burst.sparks(w.button, CENTER, C.goldPale, { count = 14, reach = w.size, size = 12 })
				end
				Link.sound(if slot == "ultimate" then "ui.ultimateReady" else "ui.ready")
			end
			w.veil.Visible, w.seconds.Visible, w.ring.frame.Visible = long, long, long
			w.cooling = cooling
			if slot == "ultimate" and not cooling and not Motion.calm() then
				for _, square in w.star do
					square.Rotation = (square.Rotation + dt * 22) % 360
				end
			end
		end
	end)

	local shown = false
	local function place(now: boolean?)
		local fighting = Run ~= nil and Run.area ~= nil
		if fighting == shown and not now then
			return
		end
		shown = fighting
		if fighting then
			row.Visible = true
			row.Position = at(0, 0, 0, if now then 0 else 220)
			Motion.to(row, "big", { Position = UDim2.new() })
		else
			local tween = Motion.to(row, "leave", { Position = at(0, 0, 0, 260) })
			tween.Completed:Once(function()
				row.Visible = shown
			end)
			row.Visible = not now
		end
	end
	if State then
		clean:add(State.on("*", update))
	end
	if Run then
		clean:add(Run.on("enter", function()
			update(true)
			place()
		end))
		clean:add(Run.on("leave", function()
			place()
		end))
		clean:add(Run.on("lesson", function(e: any)
			if e.slot and not taught[e.slot] then
				taught[e.slot] = true
				update()
				earned(wells[e.slot])
			end
		end))
		-- the boss is out of breath: the best moment for the ultimate, so its button calls for it
		clean:add(Run.on("open", function(e: any)
			local w, stop = wells.ultimate, os.clock() + (e.time or 2)
			while os.clock() < stop - 0.2 and w.button.Parent and w.shown and not w.cooling and not w.locked do
				Motion.beat(w.holder, 1.2)
				Burst.ring(w.button, CENTER, C.goldPale, w.size, w.size * 2.1, 0.4)
				task.wait(0.4)
			end
		end))
		-- the button kicks with every cast, also when a key or the auto switch did it
		clean:add(Run.on("cast", function(e: any)
			if e.by ~= Players.LocalPlayer.UserId or not State or not State.view or not gui.Enabled then
				return
			end
			for slot, w in wells do
				local attack = slotOf(State.view, slot)
				if attack and attack.id == e.attack then
					Motion.beat(w.holder, if slot == "basic" then 0.9 else 1.14)
					if slot ~= "basic" then
						Burst.ring(w.button, CENTER, w.color, w.size, w.size * 1.8, 0.45)
					end
				end
			end
		end))
	end
	update(true)
	place(true)
	return gui
end

return Fight
