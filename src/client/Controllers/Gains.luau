--!strict
-- The numbers of Power Level Grinding: what a blow brings jumps out of the target with the power icon, falls on the
-- stone, bounces and is gone. The better the station, the more of them, the bigger and the wilder, and those of Robux
-- stations look the strongest. Only for the player at this screen. Together they are what the server really pays.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared.Theme)
local Fmt = require(Shared.Util.Fmt)
local Icon = require(script.Parent.Parent.UI.Parts.Icon)
local Painter = require(script.Parent.Painter)

type Gain = {
	box: Frame, scale: UIScale, icon: Frame, word: TextLabel,
	at: Vector3, speed: Vector3, floor: number, -- where it is, studs a second, and how high the stone lies
	t: number, hop: number, hops: number, -- seconds since it jumped out and since it met the stone, and how often it did
	size: number, side: number, -- how big it is, and to which side it leans, -1 to 1
}

local Gains = {}

-- For each place in a level, the free stations first: numbers in one blow, height of the letters, studs a second.
local WILD = {
	{ n = 1, size = 34, fly = 7 }, { n = 1, size = 42, fly = 8 }, { n = 2, size = 42, fly = 9 }, { n = 2, size = 50, fly = 10 },
	{ n = 3, size = 54, fly = 12 }, { n = 3, size = 62, fly = 13 }, { n = 4, size = 68, fly = 14 }, { n = 5, size = 80, fly = 16 },
}
local MOST = { full = 16, low = 6 } -- numbers in the air at once
local FALL, UP, HOP = 46, 17, 0.52 -- studs a second more every second, the speed upward at the start, what a bounce leaves of it
local STAY, LEAVE = 1.05, 0.2 -- seconds
local TALL = 44 -- the letters are made this high, everything else is scale
local NEAR = 24 -- studs from the camera at which a number has its own size
local C = Theme.Color

local gains: { Gain } = {}
local gui: ScreenGui? = nil
local rand = Random.new()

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
	icon.AnchorPoint, icon.Size = Vector2.new(0.5, 0.5), UDim2.fromOffset(TALL * 1.1, TALL * 1.1)
	local word: TextLabel = make("TextLabel", box, {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(400, TALL), FontFace = Theme.Font.label, TextSize = TALL, TextColor3 = C.goldPale,
		TextXAlignment = Enum.TextXAlignment.Left, Text = "",
	})
	make("UIStroke", word, { Color = C.ink, Thickness = 3.5, LineJoinMode = Enum.LineJoinMode.Round })
	return {
		box = box, scale = make("UIScale", box, { Scale = 1 }), icon = icon, word = word,
		at = Vector3.zero, speed = Vector3.zero, floor = 0, t = math.huge, hop = 9, hops = 0, size = 1, side = 0,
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

local function throw(parent: Instance, from: CFrame, floor: number, amount: number, size: number, fly: number, side: number, color: Color3)
	local one = pick(parent)
	local words = "+" .. Fmt.number(amount)
	local wide = #words * TALL * 0.5
	one.word.Text, one.word.TextColor3 = words, color
	one.icon.Position = UDim2.fromOffset(5 - wide / 2, 5)
	one.word.Position = UDim2.fromOffset(5 - wide / 2 + TALL * 0.6, 5)
	-- out of the front of the target, toward whoever stands there
	one.at = from.Position
	one.speed = from:VectorToWorldSpace(Vector3.new(side * fly, UP * rand:NextNumber(0.85, 1.15), -fly * rand:NextNumber(0.1, 0.45)))
	one.floor, one.t, one.hop, one.hops = floor + 0.9, 0, 9, 0
	one.size, one.side = size, side
	one.box.Visible = true
end

-- A blow brings `amount`, a whole number. from: the front of the target looks along it. floor: how high the stone lies.
-- wild: 1 to 8, see Rules/Yard. big: a heavy blow, or a strike that came at the right moment.
function Gains.burst(from: CFrame, floor: number, amount: number, wild: number, big: boolean)
	local parent = gui
	if not parent or amount < 1 then
		return
	end
	local look = WILD[math.clamp(wild, 1, #WILD)]
	local n = math.min(if big then look.n + 1 else look.n, if Painter.low then 2 else 6, amount)
	local size = look.size * (if big then 1.3 else 1)
	local left = amount
	for i = 1, n do
		-- the first one carries the most and is the biggest
		local part = if i == n then left else math.max(1, math.floor(left * (if i == 1 then 0.5 else 1 / (n - i + 1))))
		left -= part
		local side = if n == 1 then rand:NextNumber(-0.7, 0.7) else (i - (n + 1) / 2) / ((n - 1) / 2) * (if i % 2 == 0 then 1 else 0.8) + rand:NextNumber(-0.15, 0.15)
		throw(parent, from, floor, part, size * (if i == 1 then 1 else rand:NextNumber(0.62, 0.8)), look.fly, side, if big then C.white else C.goldPale)
	end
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
			end
			local spot = camera:WorldToViewportPoint(one.at)
			if one.t > STAY + LEAVE or spot.Z < 1 then
				one.box.Visible = false
				continue
			end
			local gone = math.clamp((one.t - STAY) / LEAVE, 0, 1)
			local far = math.clamp(NEAR / spot.Z, 0.55, 1.35)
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
