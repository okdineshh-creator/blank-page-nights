--!strict
-- How things move. Name the feeling (tap quick normal big leave), the times come from Theme.
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Link = require(script.Parent.Link)

local Motion = {}

-- true when the player asked Roblox for less movement
function Motion.calm(): boolean
	local ok, on = pcall(function()
		return GuiService.ReducedMotionEnabled
	end)
	return ok and on
end

-- true when there is room for movement that goes on by itself: turning light, drifting sparks.
-- Weak phones and the light effects setting go without it
function Motion.idle(): boolean
	return not Motion.calm() and not (Link.Painter and Link.Painter.low)
end

function Motion.to(item: Instance, feeling: string, goal: { [string]: any }): Tween
	local tween = TweenService:Create(item, (Theme.Tween :: any)[feeling], goal)
	tween:Play()
	return tween
end
function Motion.over(item: Instance, seconds: number, goal: { [string]: any }, style: Enum.EasingStyle?, direction: Enum.EasingDirection?, wait: number?): Tween
	local info = TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out, 0, false, wait or 0)
	local tween = TweenService:Create(item, info, goal)
	tween:Play()
	return tween
end
-- movement without end stops when its item goes, or it would keep the item in memory for ever
local function endless(item: Instance, info: TweenInfo, goal: { [string]: any }): Tween
	local tween = TweenService:Create(item, info, goal)
	tween:Play()
	item.Destroying:Once(function()
		tween:Cancel()
	end)
	return tween
end
-- back and forth
function Motion.sway(item: Instance, seconds: number, goal: { [string]: any }): Tween
	return endless(item, TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), goal)
end
-- round and round
function Motion.spin(item: Instance, seconds: number, goal: { [string]: any }): Tween
	return endless(item, TweenInfo.new(seconds, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), goal)
end

-- lets the light behind a picture turn slowly. rays = what Plate.rays gave back
function Motion.turn(rays: Frame?, seconds: number)
	local light = if rays then rays:FindFirstChildOfClass("UIGradient") else nil
	if light and Motion.idle() then
		Motion.spin(light, seconds, { Rotation = light.Rotation + 360 })
	end
end

local function scaleOf(item: Instance): UIScale
	local s = item:FindFirstChild("Pop")
	if not s then
		local new = Instance.new("UIScale")
		new.Name = "Pop"
		new.Parent = item
		return new
	end
	return s :: UIScale
end
-- arrives with a small overshoot
function Motion.pop(item: Instance, from: number?, feeling: string?)
	local s = scaleOf(item)
	s.Scale = if Motion.calm() then 1 else (from or 0.86)
	Motion.to(s, feeling or "normal", { Scale = 1 })
end
-- shrinks to nothing and is gone
function Motion.vanish(item: Instance, seconds: number?)
	Motion.over(scaleOf(item), seconds or 0.2, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In).Completed:Once(function()
		item:Destroy()
	end)
end
-- arrives a moment later, for things that come one after another
function Motion.arrive(item: GuiObject, wait: number)
	if Motion.calm() then
		return
	end
	item.Visible = false
	task.delay(wait, function()
		if item.Parent then
			item.Visible = true
			Motion.pop(item, 0.7)
		end
	end)
end
-- a quick swell, for "something good happened here"
function Motion.beat(item: Instance, size: number?)
	local s = scaleOf(item)
	s.Scale = size or 1.14
	Motion.to(s, "normal", { Scale = 1 })
end
function Motion.press(item: Instance, down: boolean)
	Motion.to(scaleOf(item), if down then "tap" else "quick", { Scale = if down then 0.94 else 1 })
end

-- a short shake around the place it belongs to
local homes: { [Instance]: UDim2 } = setmetatable({}, { __mode = "k" }) :: any
function Motion.shake(item: GuiObject, pixels: number, seconds: number?)
	if Motion.calm() or homes[item] then
		return
	end
	local home, length = item.Position, seconds or 0.26
	homes[item] = home
	Motion.each(item, function(_, t)
		if t >= length then
			item.Position = home
			homes[item] = nil
			return false
		end
		local left = pixels * (1 - t / length)
		item.Position = home + UDim2.fromOffset(math.sin(t * 68) * left, math.cos(t * 51) * left * 0.6)
		return true
	end)
end

-- runs every frame until fn returns false or the item is gone. Returns a way to stop it
function Motion.each(item: Instance, fn: (dt: number, t: number) -> ...any): () -> ()
	local t = 0
	local link: RBXScriptConnection
	link = RunService.RenderStepped:Connect(function(dt)
		t += dt
		if not item.Parent or fn(dt, t) == false then
			link:Disconnect()
		end
	end)
	return function()
		link:Disconnect()
	end
end

-- numbers roll to their new value. The first time they simply stand there, or count up from start
local rolling: { [Instance]: { at: number, stop: () -> () } } = setmetatable({}, { __mode = "k" }) :: any
function Motion.roll(label: TextLabel, to: number, write: ((number) -> string)?, seconds: number?, start: number?)
	local show = write or Fmt.number
	local old = rolling[label]
	local from = if old then old.at elseif start and not Motion.calm() then start else to
	if old then
		old.stop()
	end
	if from == to then
		label.Text = show(to)
		rolling[label] = { at = to, stop = function() end }
		return
	end
	local length = seconds or 0.6
	local entry = { at = from, stop = function() end }
	rolling[label] = entry
	entry.stop = Motion.each(label, function(_, t)
		local x = 1 - (1 - math.min(1, t / length)) ^ 3
		entry.at = from + (to - from) * x
		label.Text = show(entry.at)
		return t < length
	end)
end

return Motion
