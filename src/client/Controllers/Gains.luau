--!strict
-- The numbers of Power Level Grinding: what a blow brings jumps out of the target with the power icon, falls on the
-- stone, bounces and is gone. The better the station, the bigger and the wilder, and at those for Robux small ones fly
-- around it. Only one big number is on each side at a time, so that it can be read. Only for the player at this screen.
-- Together they are what the server really pays.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared.Theme)
local Fmt = require(Shared.Util.Fmt)
local Icon = require(script.Parent.Parent.UI.Parts.Icon)
local Painter = require(script.Parent.Painter)
local Sound = require(script.Parent.Sound)

type Gain = {
	box: Frame, scale: UIScale, icon: Frame, word: TextLabel,
	at: Vector3, speed: Vector3, floor: number, -- where it is, studs a second, and how high the stone lies
	t: number, hop: number, hops: number, -- seconds since it jumped out and since it met the stone, and how often it did
	size: number, side: number, small: boolean, -- how big it is, to which side it leans (-1 to 1), and if it only flies along
}

local Gains = {}

-- For each place in a level, the free stations first: how many small numbers fly along, height of the letters, studs a second.
local WILD = {
	{ more = 0, size = 44, fly = 8 }, { more = 0, size = 50, fly = 8.5 }, { more = 0, size = 56, fly = 9 }, { more = 0, size = 62, fly = 9.5 },
	{ more = 1, size = 72, fly = 10.5 }, { more = 2, size = 80, fly = 11.5 }, { more = 2, size = 90, fly = 12.5 }, { more = 3, size = 104, fly = 14 },
}
local MOST = { full = 12, low = 5 } -- numbers in the air at once
local FALL, UP, HOP = 62, 19, 0.55 -- studs a second more every second, the speed upward at the start, what a bounce leaves of it
local STAY, LEAVE = 1.15, 0.2 -- seconds
local HEAP = 0.12 -- a blow of the beast and a strike of the player so close together make one number
local SMALL = 0.42 -- how big those are that fly along
local TALL = 44 -- the letters are made this high, everything else is scale
local MARK = 0.92 -- how big the icon is beside them
local NEAR = 24 -- studs from the camera at which a number has its own size
local C = Theme.Color

local gains: { Gain } = {}
local heap: { from: CFrame, floor: number, amount: number, wild: number, big: boolean, t: number }? = nil -- won just now
local gui: ScreenGui? = nil
local rand = Random.new()
local turn = 1 -- the side the last big number went to
local top = 0 -- the newest number lies on top

local function make(class: string, parent: Instance, props: { [string]: any }): any
	local item: any = Instance.new(class :: any)
	for name, value in props do
		item[name] = value
	end
	item.Parent = parent
	return item
end

local function fresh(parent: Instance): Gain
	local box: Frame = make("Frame", parent, { Name = "Gain", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(10, 10), Visible = false })
	local icon = Icon.draw(box, "power", 20, C.gold, C.ink)
	icon.AnchorPoint, icon.Size = Vector2.new(0.5, 0.5), UDim2.fromOffset(TALL * MARK, TALL * MARK)
	local word: TextLabel = make("TextLabel", box, {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(400, TALL), FontFace = Theme.Font.label, TextSize = TALL, TextColor3 = C.goldPale,
		TextXAlignment = Enum.TextXAlignment.Left, Text = "",
	})
	make("UIStroke", word, { Color = C.ink, Thickness = 3.5, LineJoinMode = Enum.LineJoinMode.Round })
	return {
		box = box, scale = make("UIScale", box, { Scale = 1 }), icon = icon, word = word,
		at = Vector3.zero, speed = Vector3.zero, floor = 0, t = math.huge, hop = 9, hops = 0, size = 1, side = 0, small = false,
	}
end

-- One that is free, or the one that has been in the air the longest.
local function pick(parent: Instance): Gain
	local old: Gain? = nil
	for _, one in gains do
		if not one.box.Visible then
			return one
		elseif not old or one.t > old.t then
			old = one
		end
	end
	if old and #gains >= (if Painter.low then MOST.low else MOST.full) then
		return old
	end
	local one = fresh(parent)
	table.insert(gains, one)
	return one
end

local function throw(parent: Instance, from: CFrame, floor: number, amount: number, size: number, fly: number, side: number, color: Color3, small: boolean)
	local one = pick(parent)
	local words = "+" .. Fmt.number(amount)
	local wide = #words * TALL * 0.5
	one.word.Text, one.word.TextColor3 = words, color
	one.icon.Visible = not small
	one.icon.Position = UDim2.fromOffset(5 - wide / 2, 5)
	one.word.Position = UDim2.fromOffset(5 - wide / 2 + (if small then 0 else TALL * 0.6), 5)
	-- out of the front of the target and past whoever stands there
	one.at = from.Position
	one.speed = from:VectorToWorldSpace(Vector3.new(side * fly, UP * rand:NextNumber(0.9, 1.15), -fly * rand:NextNumber(0.1, 0.35)))
	one.floor, one.t, one.hop, one.hops = floor + 0.9, 0, 9, 0
	one.size, one.side, one.small = size, side, small
	top += 1
	one.box.ZIndex = top % 10000
	one.box.Visible = true
	Sound.play("train.pop", { at = from.Position, volume = if size > 80 then 1.2 else 1 })
end

-- A blow brings `amount`, a whole number. from: the front of the target looks along it. floor: how high the stone lies.
-- wild: 1 to 8, see Rules/Yard. big: a heavy blow, or a strike that came at the right moment.
function Gains.burst(from: CFrame, floor: number, amount: number, wild: number, big: boolean)
	local had = heap
	if had then
		had.amount += amount
		had.big = had.big or big
	elseif amount >= 1 then
		heap = { from = from, floor = floor, amount = amount, wild = wild, big = big, t = 0 }
	end
end

local function pop(parent: Instance, from: CFrame, floor: number, amount: number, wild: number, big: boolean)
	local look = WILD[math.clamp(wild, 1, #WILD)]
	local more = if Painter.low then 0 else math.min(look.more, amount - 1)
	local size = look.size * (if big then 1.2 else 1)
	turn = -turn -- once to the left, once to the right
	for _, one in gains do -- the last one on this side makes room
		if one.box.Visible and not one.small and one.side * turn > 0 then
			one.t = math.max(one.t, STAY)
		end
	end
	local left = amount
	for i = 1, more do
		local part = math.max(1, math.floor(amount * 0.1))
		left -= part
		throw(parent, from, floor, part, size * SMALL, look.fly * rand:NextNumber(1.2, 1.6), rand:NextNumber(0.4, 1) * (if i % 2 == 0 then -1 else 1), C.gold, true)
	end
	throw(parent, from, floor, left, size, look.fly, turn * rand:NextNumber(0.85, 1.05), if big then C.white else C.goldPale, false)
end

-- Springs up to its size and past it, and shakes itself out.
local function spring(t: number, hard: number): number
	return hard * math.exp(-8 * t) * math.cos(21 * t)
end

local function step(dt: number)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local won = heap
	if won then
		won.t += dt
		if won.t >= HEAP and gui then
			heap = nil
			pop(gui, won.from, won.floor, won.amount, won.wild, won.big)
		end
	end
	local fit = math.clamp(camera.ViewportSize.Y / 720, 0.6, 1.5)
	for _, one in gains do
		if one.box.Visible then
			one.t += dt
			one.hop += dt
			one.speed -= Vector3.new(0, FALL * dt, 0)
			one.at += one.speed * dt
			if one.at.Y < one.floor and one.speed.Y < 0 then
				one.at = Vector3.new(one.at.X, one.floor, one.at.Z)
				one.speed = Vector3.new(one.speed.X * 0.6, -one.speed.Y * HOP, one.speed.Z * 0.6)
				one.hop, one.hops = 0, one.hops + 1
				if one.hops == 1 then
					Sound.play("train.hop", { at = one.at })
				end
			end
			local spot = camera:WorldToViewportPoint(one.at)
			if one.t > STAY + LEAVE or spot.Z < 1 then
				one.box.Visible = false
				continue
			end
			local gone = math.clamp((one.t - STAY) / LEAVE, 0, 1)
			local far = math.clamp(NEAR / spot.Z, 0.55, 1.15)
			one.scale.Scale = math.max(0.01, one.size / TALL * fit * far * (1 - spring(one.t, 1)) * (1 - spring(one.hop, 0.32)) * (1 - gone * gone))
			one.box.Position = UDim2.fromOffset(spot.X, spot.Y)
			one.box.Rotation = one.side * (14 * math.exp(-3 * one.t) * math.cos(12 * one.t) + 4)
		end
	end
end

function Gains.start()
	gui = make("ScreenGui", Players.LocalPlayer:WaitForChild("PlayerGui"), {
		Name = "Gains", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = Theme.Layer.hud - 4, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	Painter.each(3, step)
end

return Gains
