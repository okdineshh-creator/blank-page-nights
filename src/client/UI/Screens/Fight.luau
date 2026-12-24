--!strict
-- The six fight buttons. Round ink wells with a gold ring that fills while a spell gets ready.
-- On phones they sit under the right thumb (Theme.Buttons), with a keyboard they stand in a row at the bottom.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Parts = script.Parent.Parent.Parts
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Ring = require(Parts.Ring)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)
local CENTER = UDim2.fromScale(0.5, 0.5)
local SLOTS = { "basic", "skill1", "skill2", "special", "ultimate", "dodge" }
-- where they stand with a keyboard: middle of each button from the middle of the screen, and its size
local ROW = {
	skill1 = { x = -186, size = 62 }, skill2 = { x = -112, size = 62 }, basic = { x = -28, size = 78 },
	special = { x = 54, size = 62 }, ultimate = { x = 140, size = 84 }, dodge = { x = 222, size = 58 },
}

local Fight = {}

type Well = {
	slot: string, button: TextButton, face: Frame, ring: Ring.Ring, veil: Frame, seconds: TextLabel, sign: Frame?, signBox: Frame,
	glow: Frame, lock: Frame, lockText: TextLabel, key: string, locked: boolean, cooling: boolean, color: Color3, star: { Frame }, name: TextLabel?,
}

-- what a slot casts for this player: the attack, its colours, and why it is locked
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
	local need = (Config.Skill :: any)[slot]
	return spells[slot], element, if need and view.level < need then `Lv {need}` else nil
end

local function well(parent: Instance, slot: string, size: number, position: UDim2): Well
	local s = px(size)
	local self: any = { slot = slot, key = "", locked = false, cooling = false, color = C.gold, star = {} }
	local button = Make.new("TextButton", parent, {
		Name = slot, Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(math.max(s, px(52)), math.max(s, px(52))), Position = position, AnchorPoint = MIDDLE,
	})
	local face = Make.box(button, UDim2.fromOffset(s, s), CENTER, { AnchorPoint = MIDDLE, Name = "Face" })
	if slot == "ultimate" then
		-- the big one sits on a gold star made of two squares
		for i = 1, 2 do
			local square = Make.box(face, UDim2.fromOffset(math.round(s * 0.88), math.round(s * 0.88)), CENTER, { AnchorPoint = MIDDLE, Rotation = i * 45, BackgroundColor3 = C.ink, Name = "Star" })
			Make.smooth(square)
			Make.stroke(square, C.gold, 1.6)
			table.insert(self.star, square)
		end
	end
	local base = Make.box(face, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink, BackgroundTransparency = 0.12, Name = "Base" })
	Make.round(base)
	local glow = Make.box(base, UDim2.new(1, -px(12), 1, -px(12)), CENTER, { AnchorPoint = MIDDLE, BackgroundColor3 = C.night, Name = "Color" })
	Make.round(glow)
	Make.fade(glow, 90, { 0, 0.25, 0.5, 0.6, 1, 1 })
	-- the quiet ring that is always there, then the bright one on top of it
	local t = 3
	local track = Make.box(base, UDim2.new(1, -px(2 * t), 1, -px(2 * t)), CENTER, { AnchorPoint = MIDDLE, Name = "Track" })
	Make.round(track)
	Make.new("UIStroke", track, { Color = C.goldDeep, Thickness = math.max(2, px(t)), Transparency = 0.45 })
	local signBox = Make.box(face, UDim2.fromScale(0.54, 0.54), CENTER, { AnchorPoint = MIDDLE, Name = "Sign" })
	local veil = Make.box(face, UDim2.new(1, -px(12), 1, -px(12)), CENTER, { AnchorPoint = MIDDLE, BackgroundColor3 = C.ink, BackgroundTransparency = 0.42, Name = "Veil", Visible = false })
	Make.round(veil)
	self.ring = Ring.new(face, s, t, C.gold)
	local seconds = Make.text(face, "number", math.min(30, size * 0.38), "", C.white, { TextXAlignment = Enum.TextXAlignment.Center, Visible = false })
	Make.outline(seconds, C.ink, 2)
	local lock = Make.box(face, UDim2.fromScale(1, 1), nil, { Name = "Lock", Visible = false })
	local lockSign = Icon.draw(lock, "lock", size * 0.34, C.oldPage, C.ink)
	lockSign.AnchorPoint, lockSign.Position = MIDDLE, UDim2.fromScale(0.5, 0.38)
	local lockText = Make.text(lock, "number", math.max(13, size * 0.23), "", C.oldPage, { TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromScale(0, 0.56), Size = UDim2.fromScale(1, 0.28) })
	Make.outline(lockText, C.ink, 1.5)
	self.button, self.face, self.glow, self.veil, self.seconds, self.signBox, self.lock, self.lockText = button, face, glow, veil, seconds, signBox, lock, lockText
	return self
end

-- a ring that runs outward from a button and is gone
local function ripple(w: Well, color: Color3)
	local r = Make.box(w.button, UDim2.fromScale(1, 1), CENTER, { AnchorPoint = MIDDLE, ZIndex = 0, Name = "Ripple" })
	Make.round(r)
	local s = Make.new("UIStroke", r, { Color = color, Thickness = px(5) })
	Motion.over(s, 0.35, { Transparency = 1, Thickness = 1 })
	Motion.over(r, 0.35, { Size = UDim2.fromScale(1.5, 1.5) }).Completed:Once(function()
		r:Destroy()
	end)
end

local function dress(w: Well, view: any)
	local attack, element, locked = slotOf(view, w.slot)
	local key = (if attack then attack.id else w.slot) .. (locked or "")
	if key == w.key then
		return
	end
	local fresh = w.locked and not locked and w.key ~= ""
	w.key, w.locked = key, locked ~= nil
	w.color = if element then element.main else C.parchment
	w.glow.BackgroundColor3 = if locked then C.night elseif element then element.deep else C.night
	if w.sign then
		w.sign:Destroy()
		w.sign = nil
	end
	w.lock.Visible = locked ~= nil
	w.lockText.Text = locked or ""
	if not locked then
		local name = if w.slot == "dodge" then "dodge" else Icon.ofAttack(attack)
		local behind = if element then element.deep:Lerp(C.ink, 0.4) else C.ink
		local sign = Icon.draw(w.signBox, name, w.signBox.Size.X.Scale * (w.face.Size.X.Offset / Fit.unit), if element then element.light else C.parchment, behind, C.white)
		sign.Size = UDim2.fromScale(1, 1)
		w.sign = sign
	end
	if fresh then
		Motion.pop(w.face, 0.3, "big")
		ripple(w, C.goldPale)
		Link.sound("ui.unlock")
	end
end

function Fight.build(clean: any, api: any): ScreenGui
	local gui = clean:add(Fit.layer("Fight", Theme.Layer.hud))
	local State, Run, Actions, Input = Link.State, Link.Run, Link.Actions, Link.Input
	local thumbs = not Input or Input.device == "touch" or (Input.device == nil and Fit.touch)
	local holder = Make.box(gui, UDim2.fromScale(1, 1), nil, { Name = "Buttons" })
	local wells: { [string]: Well } = {}

	for _, slot in SLOTS do
		local place = (Theme.Buttons :: any)[slot]
		local w = if thumbs
			then well(holder, slot, place.size, at(1, -place.x, 1, -place.y))
			else well(holder, slot, (ROW :: any)[slot].size, at(0.5, (ROW :: any)[slot].x, 1, -64))
		wells[slot] = w
		local label = Link.call(Input, "label", slot) or ""
		if not thumbs and label ~= "" then
			local chip = Make.box(w.face, UDim2.fromOffset(px(14), px(19)), UDim2.fromScale(0.5, 1), { AnchorPoint = MIDDLE, BackgroundColor3 = C.ink, AutomaticSize = Enum.AutomaticSize.X, Name = "Key" })
			Make.corner(chip, 3)
			Make.stroke(chip, C.gold, 1, 0.8)
			Make.pad(chip, 6, 0, 6, 0)
			Make.word(chip, "number", 14, label, C.textOnInk, { Size = UDim2.new(0, 0, 1, 0) })
		end
		w.button.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			Motion.press(w.face, true)
			if w.locked then
				api.toast(if slot == "special" then "Beat a wild beast to earn one" else `Opens at level {(Config.Skill :: any)[slot]}`, "plain")
				return
			end
			if not w.cooling then
				ripple(w, w.color)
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
				Motion.press(w.face, false)
				Link.call(Input, "release", slot)
			end
		end)
	end

	-- the star behind the ultimate turns slowly while it is ready
	Motion.each(holder, function(dt)
		if not Run or not gui.Enabled then
			return
		end
		local now = os.clock()
		for slot, w in wells do
			local cool = Run.cool and Run.cool[slot]
			local left = if cool then cool.ready - now else 0
			local cooling = left > 0.02 and not w.locked
			if cooling then
				w.ring:set(1 - left / math.max(0.05, cool.length))
				local long = cool.length > 1
				w.veil.Visible, w.seconds.Visible = long, long
				local text = if left >= 1 then tostring(math.ceil(left)) else string.format("%.1f", left)
				if w.seconds.Text ~= text then
					w.seconds.Text = text
				end
			elseif w.cooling then
				w.ring:set(1)
				w.veil.Visible, w.seconds.Visible = false, false
				if cool and cool.length > 1 then
					Motion.beat(w.face, 1.16)
					ripple(w, C.goldPale)
					Link.sound(if slot == "ultimate" then "ui.ultimateReady" else "ui.ready")
				end
			end
			w.cooling = cooling
			if slot == "ultimate" and not cooling and not Motion.calm() then
				for _, square in w.star do
					square.Rotation = (square.Rotation + dt * 14) % 360
				end
			end
		end
	end)
	for _, w in wells do
		w.ring:set(if w.locked then 0 else 1)
	end

	local function update()
		local view = State and State.view
		if view then
			for _, w in wells do
				dress(w, view)
				if w.locked then
					w.ring:set(0)
				elseif not w.cooling then
					w.ring:set(1)
				end
			end
		end
	end
	local shown = false
	local function place(now: boolean?)
		local fighting = Run ~= nil and Run.area ~= nil
		if fighting == shown and not now then
			return
		end
		shown = fighting
		if fighting then
			holder.Visible = true
			holder.Position = at(0, 0, 0, if now then 0 else 220)
			Motion.to(holder, "big", { Position = UDim2.new() })
		else
			local tween = Motion.to(holder, "leave", { Position = at(0, 0, 0, 260) })
			tween.Completed:Once(function()
				holder.Visible = shown
			end)
			holder.Visible = not now
		end
	end
	if State then
		clean:add(State.on("*", update))
	end
	if Run then
		clean:add(Run.on("enter", function()
			update()
			place()
		end))
		clean:add(Run.on("leave", function()
			place()
		end))
		clean:add(Run.on("cast", function(e: any)
			if e.by ~= Players.LocalPlayer.UserId or not State or not State.view then
				return
			end
			for slot, w in wells do
				local attack = slotOf(State.view, slot)
				if attack and attack.id == e.attack and slot ~= "basic" then
					ripple(w, w.color)
				end
			end
		end))
	end
	update()
	place(true)
	return gui
end

return Fight
