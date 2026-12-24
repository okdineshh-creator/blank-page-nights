--!strict
-- Small things that fly: sparks out of a button, a ring that runs outward, drops that fly to where they are counted.
-- Everything removes itself. Players who asked for less movement see none of it.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Fit = require(script.Parent.Fit)
local Icon = require(script.Parent.Icon)
local Make = require(script.Parent.Make)
local Motion = require(script.Parent.Motion)
local Plate = require(script.Parent.Plate)

local C = Theme.Color
local px = Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)

local Burst = {}

local function gone(tween: Tween, item: Instance)
	tween.Completed:Once(function()
		item:Destroy()
	end)
end

-- diamonds that jump out of a point. options: count, reach and size in units, seconds, z
function Burst.sparks(parent: Instance, place: UDim2, color: Color3, options: { [string]: any }?)
	if Motion.calm() then
		return
	end
	local o: { [string]: any } = options or {}
	local count, reach = o.count or 8, px(o.reach or 46)
	for i = 1, count do
		local angle = (i + math.random() * 0.7) / count * math.pi * 2
		local far = reach * (0.65 + math.random() * 0.5)
		local gem = Plate.gem(parent, place, (o.size or 9) * (0.6 + math.random() * 0.7), if i % 3 == 0 then C.white else color, { ZIndex = o.z or 20, Name = "Spark" })
		gone(Motion.over(gem, (o.seconds or 0.42) * (0.8 + math.random() * 0.4), {
			Position = place + UDim2.fromOffset(math.cos(angle) * far, math.sin(angle) * far), Size = UDim2.new(), Rotation = 165,
		}, Enum.EasingStyle.Quart), gem)
	end
end

-- sparks that drift up through a picture for as long as it is open. They fade before its edges, because Roblox
-- does not cut off turned frames there
function Burst.motes(parent: Instance, color: Color3, count: number)
	if not Motion.idle() then
		return
	end
	for i = 1, count do
		task.delay(math.random() * 3, function()
			if not parent.Parent then
				return
			end
			local x, seconds = (i - 0.5 + (math.random() - 0.5) * 0.6) / count, 5 + math.random() * 4
			local gem = Plate.gem(parent, UDim2.fromScale(x, 0.9), 5 + math.random() * 5, if i % 3 == 0 then C.white else color, { BackgroundTransparency = 1, Name = "Mote" })
			Motion.spin(gem, seconds, { Position = UDim2.fromScale(x + (math.random() - 0.5) * 0.16, 0.08) })
			Motion.sway(gem, seconds / 2, { BackgroundTransparency = 0.15 })
		end)
	end
end

-- a thin ring that runs outward and is gone. from and to are widths in units
function Burst.ring(parent: Instance, place: UDim2, color: Color3, from: number, to: number, seconds: number?, z: number?)
	local r = Make.box(parent, UDim2.fromOffset(px(from), px(from)), place, { AnchorPoint = MIDDLE, ZIndex = z or 0, Name = "Wave" })
	Make.round(r)
	local s = Make.new("UIStroke", r, { Color = color, Thickness = px(6) })
	Motion.over(s, seconds or 0.35, { Transparency = 1, Thickness = 1 })
	gone(Motion.over(r, seconds or 0.35, { Size = UDim2.fromOffset(px(to), px(to)) }), r)
end

-- a number that rises from a place and fades, for "you just got stronger"
function Burst.rise(parent: Instance, place: UDim2, words: string, color: Color3, size: number)
	local label = Make.word(parent, "number", size, words, color, { Position = place, AnchorPoint = Vector2.new(0.5, 1), ZIndex = 21, Name = "Rise" })
	local line = Make.outline(label, C.ink, 2)
	Motion.pop(label, 1.5, "quick")
	Motion.over(line, 0.3, { Transparency = 1 }, nil, nil, 0.75)
	Motion.over(label, 0.3, { TextTransparency = 1 }, nil, nil, 0.75)
	gone(Motion.over(label, 1.05, { Position = place - UDim2.fromOffset(0, px(size * 1.3)) }, Enum.EasingStyle.Quint), label)
end

-- the middle of something on screen, as a place inside a layer
function Burst.placeOf(layer: Instance, item: GuiObject): UDim2
	local corner = (layer :: any).AbsolutePosition :: Vector2
	local middle = item.AbsolutePosition + item.AbsoluteSize / 2 - corner
	return UDim2.fromOffset(middle.X, middle.Y)
end

-- pieces that jump out of one place and fly to another. each(i, count) runs when a piece arrives
function Burst.fly(layer: Instance, from: UDim2, to: UDim2, icon: string?, color: Color3, count: number, each: ((number, number) -> ())?)
	for i = 1, count do
		task.delay(0.035 * (i - 1), function()
			if not layer.Parent then
				return
			end
			local size = 15 + math.random() * 5
			local piece: GuiObject
			if icon then
				local sign = Icon.draw(layer, icon, size, color, C.ink)
				sign.AnchorPoint, sign.Position = MIDDLE, from
				piece = sign
			else
				piece = Plate.gem(layer, from, size * 0.8, color)
				Make.stroke(piece, C.ink, 1.4)
			end
			piece.ZIndex = 30
			local angle = math.random() * math.pi * 2
			local out = from + UDim2.fromOffset(math.cos(angle) * px(44), math.sin(angle) * px(30) - px(10))
			Motion.over(piece, 0.2, { Position = out }, Enum.EasingStyle.Quad).Completed:Wait()
			Motion.over(piece, 0.42, { Position = to }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Wait()
			piece:Destroy()
			if each then
				each(i, count)
			end
		end)
	end
end

return Burst
