--!strict
-- Plain stand-ins, so the game can be played before the finished models, effects and screens arrive.
-- Anything the real parts do not cover yet falls back to this. Nothing here is meant to look good.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Fmt = require(Shared.Util.Fmt)
local Power = require(Shared.Rules.Power)
local Shapes = require(Shared.Rules.Shapes)
local Theme = require(Shared.Theme)
local Types = require(Shared.Types)
local Actions = require(script.Parent.Actions)
local State = require(script.Parent.State)

local Plain = {}
local C = Theme.Color

local folder: Folder? = nil
local function home(): Folder
	if not folder then
		local f = Instance.new("Folder")
		f.Name = "PlainThings"
		f.Parent = Workspace
		folder = f
	end
	return folder :: Folder
end

local function block(size: Vector3, color: Color3, alpha: number?, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Material = Enum.Material.SmoothPlastic
	p.Shape = shape or Enum.PartType.Block
	p.Size, p.Color, p.Transparency = size, color, alpha or 0
	p.Parent = home()
	return p
end

local function make(class: string, parent: Instance?, props: { [string]: any }): any
	local i = Instance.new(class)
	for name, value in props do
		(i :: any)[name] = value
	end
	i.Parent = parent
	return i
end

-- ───────────────────────── stand-in models ─────────────────────────

local SIZE = {
	light = Vector3.new(2.4, 5, 2), caster = Vector3.new(2, 5.5, 2), heavy = Vector3.new(4, 6.6, 3),
	mid = Vector3.new(6, 11, 5), captain = Vector3.new(8, 15, 7), beast = Vector3.new(6, 7, 9), pet = Vector3.new(3, 3.6, 4.4),
	book = Vector3.new(1.3, 1.7, 0.4),
}

local PlainRig = {}
PlainRig.__index = PlainRig

-- kind: knight boss beast pet book. Answers to the same calls as a real rig.
function Plain.rig(kind: string, id: string, at: CFrame): any
	local size, color = SIZE.light, C.oldPage
	if kind == "knight" then
		local k = Content.knight[id]
		size, color = (SIZE :: any)[k.role], Content.element[Content.area[k.area].element].main
	elseif kind == "boss" then
		local b = Content.boss[id]
		size, color = (SIZE :: any)[b.kind], Content.element[b.element].main
	elseif kind == "book" then
		size, color = SIZE.book, Content.element[Content.book[id].element].main
	else
		size, color = (SIZE :: any)[kind], Content.element[Content.beast[id].element].main
	end
	local body = block(size, color)
	local face = block(Vector3.new(size.X * 0.6, size.Y * 0.16, 0.2), C.ink)
	local self = setmetatable({ body = body, face = face, size = size, color = color, at = at, lean = 0, floats = kind == "book" }, PlainRig)
	self:move(at)
	return self
end

function PlainRig.move(self: any, at: CFrame)
	self.at = at
	local up = if self.floats then 0 else self.size.Y / 2
	local frame = at * CFrame.new(0, up, 0) * CFrame.Angles(math.rad(self.lean), 0, 0)
	self.body.CFrame = frame
	self.face.CFrame = frame * CFrame.new(0, self.size.Y * 0.28, -self.size.Z / 2 - 0.05)
end
function PlainRig.play(self: any, clip: string)
	self.lean = if clip == "fall" then 80 elseif clip == "walk" then -6 else 0
	self:move(self.at)
end
function PlainRig.stop(_self: any) end
function PlainRig.socket(self: any): CFrame
	return self.at * CFrame.new(0, self.size.Y * (if self.floats then 0 else 0.6), -self.size.Z / 2)
end
PlainRig.bone = PlainRig.socket
function PlainRig.colour(_self: any) end
function PlainRig.mood(_self: any) end
function PlainRig.shove(_self: any) end
function PlainRig.flash(self: any)
	self.body.Color = C.white
	task.delay(0.08, function()
		self.body.Color = self.color
	end)
end
function PlainRig.Destroy(self: any)
	self.body:Destroy()
	self.face:Destroy()
end

-- ───────────────────────── stand-in effects ─────────────────────────

local LIFT = 0.15

-- floor marks for one piece of an attack
local function mark(p: Shapes.Piece, color: Color3): { Part }
	local floor = CFrame.new(p.x, LIFT, p.z) * CFrame.Angles(0, math.rad(p.face), 0)
	local lying = CFrame.Angles(0, 0, math.rad(90))
	local out = {}
	local function disc(x: number, z: number, radius: number, tint: Color3, alpha: number)
		local d = block(Vector3.new(0.12, radius * 2, radius * 2), tint, alpha, Enum.PartType.Cylinder)
		d.CFrame = CFrame.new(x, LIFT, z) * lying
		table.insert(out, d)
	end
	if p.kind == "circle" then
		disc(p.x, p.z, p.radius, color, 0.55)
	elseif p.kind == "flood" then
		disc(p.x, p.z, p.range, color, 0.7)
		for _, spot in p.spots or {} do
			disc(spot[1], spot[2], p.radius, C.easy, 0.3)
			out[#out].CFrame += Vector3.new(0, 0.1, 0)
		end
	elseif p.kind == "ring" then
		disc(p.x, p.z, p.range, color, 0.8)
	elseif p.kind == "cone" or p.kind == "arm" then
		local n = math.max(3, math.ceil(p.angle / 15))
		for i = 1, n do
			local s = block(Vector3.new(p.range * 2 * math.sin(math.rad(p.angle / n / 2)) + 0.4, 0.12, p.range), color, 0.6)
			s.CFrame = floor * CFrame.Angles(0, math.rad(-p.angle / 2 + (i - 0.5) * p.angle / n), 0) * CFrame.new(0, 0, -p.range / 2)
			table.insert(out, s)
		end
	else
		local s = block(Vector3.new(p.radius * 2, 0.12, p.range), color, 0.55)
		s.CFrame = floor * CFrame.new(0, 0, -p.range / 2)
		table.insert(out, s)
	end
	return out
end

local function away(parts: { Part }, seconds: number)
	task.delay(seconds, function()
		for _, p in parts do
			p:Destroy()
		end
	end)
end

-- A "!" that pops up over somebody who has just seen the player.
function Plain.alert(at: Vector3, big: boolean?)
	local spot = Instance.new("Attachment")
	spot.Parent = Workspace.Terrain
	spot.WorldPosition = at
	local gui = make("BillboardGui", spot, { Size = UDim2.fromScale(1.4, 2.2), Adornee = spot, AlwaysOnTop = true, LightInfluence = 0, MaxDistance = 160 })
	local mark = make("TextLabel", gui, {
		Size = UDim2.fromScale(1, 1), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), BackgroundTransparency = 1,
		Text = "!", TextScaled = true, FontFace = Theme.Font.title, TextColor3 = Theme.Color.gold, TextStrokeTransparency = 0, TextStrokeColor3 = Theme.Color.ink,
	})
	local size = make("UIScale", mark, { Scale = 0.2 })
	TweenService:Create(size, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = if big then 1.6 else 1 }):Play()
	task.delay(0.7, function()
		TweenService:Create(mark, TweenInfo.new(0.2), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		task.wait(0.25)
		spot:Destroy()
	end)
end

function Plain.effect(attack: Types.Attack, c: any)
	local now = Workspace:GetServerTimeNow()
	if not c.enemy and (attack.shape == "bolt" or attack.shape == "chain") then
		for i, at in c.spots or { c.to } do
			local ball = block(Vector3.one * (if (c.step or 1) == 3 then 2.6 else 1.6), c.color.light, 0, Enum.PartType.Ball)
			ball.Material = Enum.Material.Neon
			ball.CFrame = CFrame.new(c.from.Position)
			local time = c.hit + (i - 1) * (attack.gap or 0.08)
			local goal = if i == 1 then c.target() else at
			local fly = TweenService:Create(ball, TweenInfo.new(math.max(0.05, time), Enum.EasingStyle.Linear), { CFrame = CFrame.new(goal + Vector3.new(0, 3, 0)) })
			fly.Completed:Once(function()
				ball:Destroy()
			end)
			fly:Play()
		end
		return
	end
	local spots: { { number } }? = nil
	if c.spots then
		spots = {}
		for i, s in c.spots do
			(spots :: any)[i] = { s.X, s.Z }
		end
	end
	local at = c.root.Position
	local look = c.root.LookVector
	local aim: Shapes.Aim = { x = at.X, z = at.Z, face = Shapes.faceTo(0, 0, look.X, look.Z), tx = c.to.X, tz = c.to.Z, hitAt = now + c.hit, spots = spots, arena = 54 }
	for _, p in Shapes.pieces(attack, aim) do
		local parts = mark(p, if c.enemy then C.danger else c.color.main)
		away(parts, math.max(0.1, p.till - now) + (if c.enemy then 0 else 0.25))
	end
end

-- ───────────────────────── stand-in screens ─────────────────────────

local function label(parent: Instance, text: string, size: UDim2, place: UDim2, height: number): TextLabel
	return make("TextLabel", parent, {
		BackgroundTransparency = 1, Text = text, Size = size, Position = place, TextSize = height, TextColor3 = C.textOnInk,
		FontFace = Theme.Font.bodyBold, TextXAlignment = Enum.TextXAlignment.Left, TextStrokeTransparency = 0.4,
	})
end

local function button(parent: Instance, text: string, press: () -> ()): TextButton
	local b = make("TextButton", parent, {
		Text = text, Size = UDim2.fromOffset(150, 34), BackgroundColor3 = C.night, TextColor3 = C.textOnInk, TextSize = 15,
		FontFace = Theme.Font.bodyBold, AutoButtonColor = true,
	})
	make("UICorner", b, { CornerRadius = UDim.new(0, 8) })
	b.Activated:Connect(press)
	return b
end

local function bar(parent: Instance, size: UDim2, place: UDim2, color: Color3): (Frame, Frame)
	local back = make("Frame", parent, { Size = size, Position = place, BackgroundColor3 = C.ink, BorderSizePixel = 0 })
	local fill = make("Frame", back, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = color, BorderSizePixel = 0 })
	return back, fill
end

local function list(gui: Instance, name: string, place: UDim2, anchor: Vector2): Frame
	local f = make("Frame", gui, { Name = name, BackgroundTransparency = 1, Position = place, AnchorPoint = anchor, AutomaticSize = Enum.AutomaticSize.XY })
	make("UIListLayout", f, { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	return f
end

-- Four cards in the middle: the first book, then the clan.
local function choices(gui: Instance, title: string, options: { { text: string, pick: () -> () } }): Frame
	local f = list(gui, "Choice", UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
	label(f, title, UDim2.fromOffset(320, 34), UDim2.new(), 24)
	for _, o in options do
		button(f, o.text, o.pick).Size = UDim2.fromOffset(320, 42)
	end
	return f
end

local function firstMinute(gui: Instance)
	local open: Frame? = nil
	local step = ""
	State.on("*", function(view)
		local want = if view.book == "" then "book" elseif view.clan == "" then "clan" else ""
		if want == step then
			return
		end
		step = want
		if open then
			open:Destroy()
			open = nil
		end
		local options = {}
		if want == "book" then
			for _, id in Config.Starter.elements do
				table.insert(options, { text = Content.element[id].name, pick = function()
					Actions.chooseElement(id)
				end })
			end
			open = choices(gui, "Choose your magic", options)
		elseif want == "clan" then
			for _, clan in Content.clans do
				table.insert(options, { text = `{clan.name}: {clan.line}`, pick = function()
					Actions.chooseClan(clan.id)
				end })
			end
			open = choices(gui, "Choose your clan", options)
		end
	end)
end

local function menu(gui: Instance, Run: any)
	local left = list(gui, "Menu", UDim2.new(0, 12, 0, 96), Vector2.zero)
	local go = button(left, "", function()
		local view = State.view
		local goal = view and view.goal.go or ""
		if string.sub(goal, 1, 5) == "area:" then
			Actions.enterArea(string.sub(goal, 6))
		elseif goal == "rebirth" then
			Actions.rebirth()
		elseif goal == "library" then
			Actions.openVessel()
		elseif view then
			local best = "chimewick"
			for _, area in Content.openAreas do
				if view.areas[area.id] and view.areas[area.id].open and view.power >= area.base * 0.75 then
					best = area.id
				end
			end
			Actions.enterArea(best)
		end
	end)
	go.Size = UDim2.fromOffset(210, 34)
	local up = button(left, "", Actions.upgradeBook)
	local roll = button(left, "", function()
		Actions.rollBook(1)
	end)
	local vessel = button(left, "", Actions.openVessel)
	local auto = button(left, "", function()
		Actions.setAuto(not Run.auto)
	end)
	local back = button(left, "Back to town", Actions.leave)
	local function draw(view: any)
		if not view then
			return
		end
		go.Text = view.goal.text
		up.Text = `Book level {view.bookLevel}: {Fmt.number(view.bookPrice)} ink`
		roll.Text = `Roll a book: {Fmt.number(view.rollPrice)} ink`
		vessel.Text = `Vessel: {view.torn}/{Config.Vessel.pages} pages`
		auto.Text = if Run.auto then "Auto is on" else "Auto is off"
		auto.Visible = (view.stats.captains or 0) >= Config.Auto.unlockCaptains
		back.Visible = Run.area ~= nil
		for _, b in { up, roll, vessel, back } do
			b.Size = UDim2.fromOffset(210, 30)
		end
	end
	State.on("*", draw)
	Run.on("auto", function()
		draw(State.view)
	end)
	Run.on("enter", function()
		draw(State.view)
	end)
	Run.on("leave", function()
		draw(State.view)
	end)
end

local SLOT_NAME = { basic = "Cast", skill1 = "1", skill2 = "2", special = "Beast", ultimate = "ULT", dodge = "Dodge" }

local function fightButtons(gui: Instance, Run: any, Input: any)
	for slot, place in Theme.Buttons :: { [string]: { x: number, y: number, size: number } } do
		local b = make("TextButton", gui, {
			Text = (SLOT_NAME :: any)[slot], AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -place.x, 1, -place.y),
			Size = UDim2.fromOffset(place.size, place.size), BackgroundColor3 = C.night, TextColor3 = C.goldPale, TextSize = 15,
			FontFace = Theme.Font.bodyBold, AutoButtonColor = false,
		})
		make("UICorner", b, { CornerRadius = UDim.new(1, 0) })
		b.InputBegan:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				Input.press(slot)
			end
		end)
		b.InputEnded:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				Input.release(slot)
			end
		end)
		RunService.Heartbeat:Connect(function()
			local cool = Run.cool[slot]
			local left = if cool then cool.ready - os.clock() else 0
			b.Text = if left > 0.1 and slot ~= "basic" then tostring(math.ceil(left)) else (SLOT_NAME :: any)[slot]
			b.BackgroundTransparency = if left > 0.1 then 0.6 else 0.2
		end)
	end
end

local function fightBars(gui: Instance, Run: any)
	local top = make("Frame", gui, { Size = UDim2.fromOffset(420, 44), Position = UDim2.new(0.5, -210, 0, 8), BackgroundTransparency = 1 })
	local title = label(top, "", UDim2.fromOffset(420, 24), UDim2.new(), 20)
	title.TextXAlignment = Enum.TextXAlignment.Center
	local bossBack, bossFill = bar(top, UDim2.fromOffset(420, 14), UDim2.fromOffset(0, 26), C.danger)
	local health, fill = bar(gui, UDim2.fromOffset(240, 14), UDim2.new(0.5, -120, 1, -28), C.health)
	local small: { [number]: BillboardGui } = {}
	RunService.RenderStepped:Connect(function()
		local boss, wall = Run.boss, Run.barrier
		local target = boss or (Run.phase == "barrier" and wall) or nil
		bossBack.Visible = target ~= nil
		if target then
			bossFill.Size = UDim2.fromScale(math.clamp(target.hp / target.max, 0, 1), 1)
			title.Text = if boss then boss.name else "Break the barrier"
		else
			local round = Run.round
			local view = State.view
			title.Text = if round and Run.area and view then `{round.word}  {Power.word(view.power, round.recommended)}  Power {Fmt.number(round.recommended)}` else ""
		end
		health.Visible = Run.area ~= nil
		fill.Size = UDim2.fromScale(math.clamp(Run.me.hp / Run.me.max, 0, 1), 1)
		for id, foe in Run.enemies do
			if not foe.boss then
				local g = small[id]
				if not g then
					g = make("BillboardGui", gui, { Size = UDim2.fromOffset(60, 8), AlwaysOnTop = true, Adornee = foe.rig.body or foe.rig.root })
					bar(g, UDim2.fromScale(1, 1), UDim2.new(), C.danger)
					small[id] = g
				end
				(g :: any).Frame.Frame.Size = UDim2.fromScale(math.clamp(foe.hp / foe.max, 0, 1), 1)
			end
		end
		for id, g in small do
			if not Run.enemies[id] then
				g:Destroy()
				small[id] = nil
			end
		end
	end)
end

-- The barrier as one plain block, while the real places are missing.
function Plain.wall(Run: any)
	local part: Part? = nil
	RunService.Heartbeat:Connect(function()
		local wall = if Run.phase == "barrier" and Run.area then Run.barrier else nil
		if not wall then
			if part then
				part:Destroy()
				part = nil
			end
			return
		end
		local spot = Content.area[Run.area].barrier
		local p = part or block(Vector3.new(spot.width, spot.height, 3), C.night)
		part = p
		p.CanCollide = true
		p.Transparency = 0.1 + 0.6 * (1 - wall.hp / wall.max)
		p.CFrame = CFrame.new(wall.pos + Vector3.new(0, spot.height / 2, 0)) * CFrame.Angles(0, math.rad(spot.face), 0)
	end)
end

-- A bare screen: numbers, choices, menu and fight buttons.
function Plain.start(Run: any, Input: any)
	local player = Players.LocalPlayer
	local gui = make("ScreenGui", player:WaitForChild("PlayerGui"), { Name = "PlainScreen", ResetOnSpawn = false, DisplayOrder = Theme.Layer.hud })
	local power = label(gui, "", UDim2.fromOffset(300, 34), UDim2.fromOffset(12, 8), 28)
	local info = label(gui, "", UDim2.fromOffset(420, 20), UDim2.fromOffset(12, 44), 16)
	local text = label(gui, "", UDim2.fromOffset(420, 20), UDim2.fromOffset(12, 66), 14)
	State.on("*", function(view)
		power.Text = `Power {Fmt.number(view.power)}`
		info.Text = `Level {view.level}   {Fmt.number(view.ink)} ink   {view.rank}`
	end)
	firstMinute(gui)
	menu(gui, Run)
	fightButtons(gui, Run, Input)
	fightBars(gui, Run)
	function Plain.toast(words: string)
		text.Text = words
	end
	function Plain.reveal(result: any)
		local words = {}
		for _, item in result.items do
			local thing = if item.kind == "book" then Content.book[item.id] elseif item.kind == "beast" then Content.beast[item.id] else Content.knight[item.id]
			table.insert(words, `{thing.name} ({thing.rarity}{if item.isNew then ", new" else ""})`)
		end
		text.Text = "You got " .. table.concat(words, ", ")
	end
end

function Plain.toast(_words: string) end
function Plain.reveal(_result: any) end

return Plain
