--!nocheck
-- Runs the real screens from src/client/UI outside Roblox with made-up data and writes what is on screen to JSON.
--   rojo build default.project.json -o dist/ui.rbxl
--   lune run tools/ui/stage <scene> <size> <out.json> [film]      scenes: tools/ui/scenes.luau, sizes: below
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local V2 = roblox.Vector2

local SIZES = {
	phone = { w = 812, h = 375, touch = true, left = 44, right = 44, bottom = 21, top = 58 },
	small = { w = 667, h = 375, touch = true, left = 0, right = 0, bottom = 0, top = 58 },
	tablet = { w = 1024, h = 768, touch = true, left = 0, right = 0, bottom = 0, top = 58 },
	desktop = { w = 1920, h = 1080, touch = false, left = 0, right = 0, bottom = 0, top = 58 },
	studio = { w = 1362, h = 460, touch = false, left = 0, right = 0, bottom = 0, top = 58 }, -- the low window of Studio's play test
	film = { w = 1280, h = 720, touch = false, left = 0, right = 0, bottom = 0, top = 58 },
}

-- The simulator, with three stand-ins swapped: tweens that really move, screen sizes with safe areas, text sizes.
local source = fs.readFile("tools/lune/sim.luau")
local function swap(from, to)
	local a, b = string.find(source, from, 1, true)
	assert(a, "tools/lune/sim.luau changed, update tools/ui/stage.luau: " .. from)
	source = string.sub(source, 1, a - 1) .. to .. string.sub(source, b + 1)
end
swap('method("TweenService", "Create", function(_, instance, info, goals)', 'method("TweenService", "Create", function(_, i, f, g) return Sim.tween(i, f, g) end)\n\tlocal _ = (function(_, instance, info, goals)')
swap('return if self:IsA("LayerCollector") then active.viewport else V2.new(100, 100)', "return Sim.areaOf(self)[2]")
swap('valueOn("GuiBase2d", "AbsolutePosition", V2.new(0, 0))', 'valueOn("GuiBase2d", "AbsolutePosition", function(self) return Sim.areaOf(self)[1] - Sim.origin end)')
-- the camera of a phone with a notch counts from the corner of the safe area, though it fills the whole glass
swap("return V3.new(x, y, depth), depth > 0 and x >= 0", "return V3.new(x - Sim.origin.X, y, depth), depth > 0 and x >= 0")
swap('eventOn("GuiButton", "Activated"', 'eventOn("ProximityPromptService", "PromptShown", "PromptTriggered")\n\tmethod("MarketplaceService", "GetProductInfoAsync", function(_, id) return { PriceInRobux = ({ 199, 249, 149, 399, 499, 49, 79, 249, 199, 299 })[id - 1000], IsForSale = true } end)\n\teventOn("GuiButton", "Activated"')
swap('method("StarterGui", "SetCoreGuiEnabled", function() end)', 'method("StarterGui", "SetCoreGuiEnabled", function(_, kind, on) if kind.Name == "Chat" then Sim.noChat = not on end end)')
local Sim = luau.load(source, { debugName = "sim", environment = setmetatable({ require = function(name)
	return ({ ["@lune/fs"] = fs, ["@lune/luau"] = luau, ["@lune/roblox"] = roblox, ["@lune/serde"] = serde, ["@lune/stdio"] = require("@lune/stdio") })[name]
end }, { __index = getfenv and getfenv() or _G }) })()

-- Roblox counts AbsolutePosition and fingers from the corner of the area that is left below its top bar and beside a notch,
-- so the corner of the glass is at -44, -58. Sim.like(true) does the same; tools that only draw pictures count from the glass
Sim.origin = V2.new(0, 0)
local size
function Sim.like(roblox_)
	Sim.origin = if roblox_ then V2.new(size.left, size.top) else V2.new(0, 0)
end
-- the part of the glass that the camera's numbers are about: without notch and home bar
function Sim.safe()
	return V2.new(size.w - size.left - size.right, size.h - size.bottom)
end
local function lerp(a, b, t)
	local k = typeof(a)
	if k == "number" then
		return a + (b - a) * t
	elseif k == "UDim2" or k == "Vector2" or k == "Color3" or k == "Vector3" or k == "CFrame" then
		return a:Lerp(b, t)
	elseif k == "UDim" then
		return roblox.UDim.new(a.Scale + (b.Scale - a.Scale) * t, a.Offset + (b.Offset - a.Offset) * t)
	elseif k == "Rect" then
		return if t < 1 then a else b
	end
	return if t < 0.5 then a else b
end

local running = {}
function Sim.tween(instance, info, goals)
	local tween = { Completed = Sim.newSignal(), PlaybackState = roblox.Enum.PlaybackState.Begin, Instance = instance, __type = "Tween" }
	for name in goals do
		local _ = instance[name]
	end
	local job
	function tween:Play()
		if job then
			running[job] = nil
		end
		-- a new tween of the same property takes over, as in Roblox
		for other in running do
			if other.instance == instance then
				for name in goals do
					other.goals[name] = nil
				end
			end
		end
		job = { instance = instance, goals = table.clone(goals), from = {}, start = nil, info = info, tween = tween }
		running[job] = true
		tween.PlaybackState = roblox.Enum.PlaybackState.Playing
	end
	local function stop(state)
		if job and running[job] then
			running[job] = nil
			tween.PlaybackState = state
			tween.Completed:Fire(state)
		end
	end
	function tween:Cancel()
		stop(roblox.Enum.PlaybackState.Cancelled)
	end
	function tween:Pause()
		stop(roblox.Enum.PlaybackState.Paused)
	end
	function tween:Destroy()
		stop(roblox.Enum.PlaybackState.Cancelled)
	end
	return tween
end
local function moveTweens(now)
	for job in table.clone(running) do
		-- a removed thing stops moving; in Roblox its tween ends quietly
		if not pcall(function()
			return job.instance.Parent
		end) then
			running[job] = nil
			continue
		end
		job.start = job.start or now
		local info = job.info
		local t = now - job.start - info.DelayTime
		if t >= 0 then
			local whole = math.max(info.Time, 1e-4) * (if info.Reverses then 2 else 1)
			local turn = math.floor(t / whole + 1e-6)
			local done = info.RepeatCount >= 0 and turn > info.RepeatCount
			local x = if done then (if info.Reverses then 0 else 1) else (t % whole) / math.max(info.Time, 1e-4)
			if not done and x > 1 then
				x = 2 - x
			end
			local e = Sim.ease(x, info.EasingStyle.Name, info.EasingDirection.Name)
			for name, goal in job.goals do
				pcall(function() -- what it moves may be gone already
					if job.from[name] == nil then
						job.from[name] = job.instance[name]
					end
					job.instance[name] = lerp(job.from[name], goal, e)
				end)
			end
			if done and running[job] then
				running[job] = nil
				job.tween.PlaybackState = roblox.Enum.PlaybackState.Completed
				job.tween.Completed:Fire(roblox.Enum.PlaybackState.Completed)
			end
		end
	end
end

-- where a ScreenGui sits on this device
local function insideOf(item)
	if not item.Parent or not (item:IsA("GuiObject") and (item.Parent:IsA("GuiBase2d"))) then
		return { V2.new(0, 0), V2.new(100, 100) }
	end
	local box = Sim.areaOf(item.Parent)
	local function sizeOf(i)
		local w, h = i.Size.X.Scale * box[2].X + i.Size.X.Offset, i.Size.Y.Scale * box[2].Y + i.Size.Y.Offset
		if i:IsA("TextLabel") and i.AutomaticSize.Name == "X" then
			w = math.max(w, #i.Text * i.TextSize * 0.45) -- near enough
		end
		return w, h
	end
	local w, h = sizeOf(item)
	local x = box[1].X + item.Position.X.Scale * box[2].X + item.Position.X.Offset - item.AnchorPoint.X * w
	local y = box[1].Y + item.Position.Y.Scale * box[2].Y + item.Position.Y.Offset - item.AnchorPoint.Y * h
	local list = item.Parent:FindFirstChildOfClass("UIListLayout")
	if list and list.FillDirection.Name == "Horizontal" then
		local all, total, gap = {}, 0, list.Padding.Offset
		for _, c in item.Parent:GetChildren() do
			if c:IsA("GuiObject") and c.Visible then
				table.insert(all, c)
				total += sizeOf(c) + gap
			end
		end
		total -= gap
		local side = list.HorizontalAlignment.Name
		x = box[1].X + (if side == "Right" then box[2].X - total elseif side == "Center" then (box[2].X - total) / 2 else 0)
		for _, c in all do
			if c == item then
				break
			end
			x += sizeOf(c) + gap
		end
		y = box[1].Y + (box[2].Y - h) / 2
	end
	return { V2.new(x, y), V2.new(w, h) }
end
-- works out where everything is right now, for whatever flies from one place to another
function Sim.place(root)
	for _, item in root:GetDescendants() do
		if item:IsA("GuiObject") or item:IsA("ScreenGui") then
			local area = Sim.areaOf(item)
			item.AbsolutePosition, item.AbsoluteSize = area[1] - Sim.origin, area[2]
		end
	end
end
-- where something is, corner and size
function Sim.areaOf(gui)
	if not gui:IsA("ScreenGui") then
		return insideOf(gui)
	end
	local kind = gui.ScreenInsets.Name
	if kind == "None" then
		return { V2.new(0, 0), V2.new(size.w, size.h) }
	elseif kind == "DeviceSafeInsets" then
		return { V2.new(size.left, 0), V2.new(size.w - size.left - size.right, size.h - size.bottom) }
	elseif kind == "TopbarSafeInsets" then
		return { V2.new(size.left + 170, 0), V2.new(size.w - size.left - size.right - 170, size.top) }
	end
	return { V2.new(size.left, size.top), V2.new(size.w - size.left - size.right, size.h - size.bottom - size.top) }
end

-- ───────────── writing down what is on screen ─────────────
local SHOWN = { Frame = 1, TextLabel = 1, TextButton = 1, TextBox = 1, ImageLabel = 1, ImageButton = 1, ScrollingFrame = 1, CanvasGroup = 1, ViewportFrame = 1 }
local GUI = { "Size", "Position", "AnchorPoint", "Rotation", "ZIndex", "Visible", "LayoutOrder", "BackgroundColor3", "BackgroundTransparency", "AutomaticSize", "SizeConstraint", "ClipsDescendants", "Active" }
local TEXT = { "Text", "TextSize", "TextColor3", "TextTransparency", "TextXAlignment", "TextYAlignment", "TextWrapped", "TextTruncate", "RichText", "LineHeight", "MaxVisibleGraphemes", "FontFace" }
local PROPS = {
	TextBox = { "PlaceholderText", "PlaceholderColor3" },
	ImageLabel = { "Image", "ImageColor3", "ImageTransparency", "ScaleType" },
	ScrollingFrame = { "CanvasSize", "AutomaticCanvasSize", "CanvasPosition", "ScrollBarThickness", "ScrollBarImageColor3", "ScrollBarImageTransparency" },
	CanvasGroup = { "GroupTransparency", "GroupColor3" },
	ViewportFrame = { "ImageTransparency", "ImageColor3" },
	UIStroke = { "Thickness", "Color", "Transparency", "LineJoinMode", "ApplyStrokeMode", "Enabled" },
	UICorner = { "CornerRadius" },
	UIGradient = { "Color", "Transparency", "Rotation", "Offset", "Type", "Scale", "TileMode", "Enabled" },
	UIPadding = { "PaddingLeft", "PaddingRight", "PaddingTop", "PaddingBottom" },
	UIScale = { "Scale" },
	UISizeConstraint = { "MinSize", "MaxSize" },
	UIAspectRatioConstraint = { "AspectRatio" },
	UIListLayout = { "FillDirection", "HorizontalAlignment", "VerticalAlignment", "Padding", "Wraps", "HorizontalFlex", "VerticalFlex", "ItemLineAlignment" },
	UIGridLayout = { "CellSize", "CellPadding", "FillDirectionMaxCells", "HorizontalAlignment", "VerticalAlignment" },
	UIFlexItem = { "FlexMode", "GrowRatio", "ItemLineAlignment" },
}
PROPS.ImageButton = PROPS.ImageLabel
local function plain(v)
	local k = typeof(v)
	if k == "UDim2" then
		return { v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset }
	elseif k == "UDim" then
		return { v.Scale, v.Offset }
	elseif k == "Vector2" then
		return { v.X, v.Y }
	elseif k == "Color3" then
		return { v.R, v.G, v.B }
	elseif k == "EnumItem" then
		return v.Name
	elseif k == "Font" then
		return { string.match(v.Family, "([%w]+)%.json$") or v.Family, v.Weight.Name }
	elseif k == "ColorSequence" or k == "NumberSequence" then
		local out = {}
		for i, p in v.Keypoints do
			out[i] = { p.Time, plain(p.Value) }
		end
		return out
	end
	return v
end
-- some values have no default outside Roblox; those are left out and the drawing uses its own
local function try(inst, name)
	local ok, v = pcall(function()
		return inst[name]
	end)
	return if ok then v else nil
end
local blank = {}
local function read(node, inst, names)
	local class = inst.ClassName
	blank[class] = blank[class] or roblox.Instance.new(class)
	for _, name in names do
		local v = try(inst, name)
		if v ~= nil and (v ~= try(blank[class], name) or name == "Text" or name == "FontFace" or name == "Size") then
			node.p[name] = plain(v)
		end
	end
end
local function write(inst)
	local class = inst.ClassName
	if not SHOWN[class] and not PROPS[class] then
		return nil
	end
	if SHOWN[class] and not inst.Visible then
		return nil
	end
	local node = { c = class, n = inst.Name, p = {}, k = {} }
	if SHOWN[class] then
		read(node, inst, GUI)
		if class == "TextLabel" or class == "TextButton" or class == "TextBox" then
			read(node, inst, TEXT)
		end
		local preview = inst:GetAttribute("Preview")
		if preview then
			node.a = { Preview = preview }
		end
	end
	if PROPS[class] then
		read(node, inst, PROPS[class])
	end
	for _, child in inst:GetChildren() do
		local c = write(child)
		if c then
			table.insert(node.k, c)
		end
	end
	if #node.k == 0 then
		node.k = nil
	end
	return node
end
local function snapshot(playerGui)
	local out = {}
	for _, gui in playerGui:GetChildren() do
		if gui.ClassName == "ScreenGui" and gui.Enabled then
			local area = Sim.areaOf(gui)
			local node = { c = "ScreenGui", n = gui.Name, o = gui.DisplayOrder, r = { area[1].X, area[1].Y, area[2].X, area[2].Y }, p = { x = 0 }, k = {} }
			for _, child in gui:GetChildren() do
				local c = write(child)
				if c then
					table.insert(node.k, c)
				end
			end
			if #node.k > 0 then
				table.insert(out, node)
			end
		end
	end
	table.sort(out, function(a, b)
		return a.o < b.o
	end)
	return out
end

-- ───────────── run ─────────────
local sceneName, sizeName, outPath, film = process.args[1], process.args[2], process.args[3], process.args[4]
size = assert(SIZES[sizeName], "sizes: phone small tablet desktop studio film")
Sim.like(true)
local scenes = luau.load(fs.readFile("tools/ui/scenes.luau"), { debugName = "scenes" })()
local scene = assert(scenes[sceneName], "no such scene: " .. tostring(sceneName))

local sim = Sim.new("dist/ui.rbxl", { flags = { touch = size.touch }, viewport = V2.new(size.w, size.h), step = 1 / 30, strict = false })
sim.camera.ViewportSize = Sim.safe()
local gui = sim.game:GetService("GuiService")
gui.TopbarInset = roblox.Rect.new(170, 0, Sim.safe().X, size.top)
local pads = sim.game:GetService("UserInputService")
pads.TouchEnabled, pads.MouseEnabled, pads.KeyboardEnabled, pads.GamepadEnabled = size.touch, not size.touch, not size.touch, false
-- sizes the simulator cannot know: a screen is as big as the safe part of this device
sim.env.Instance = { new = function(class, parent)
	local i = roblox.Instance.new(class)
	if i:IsA("ScreenGui") then
		i.AbsolutePosition, i.AbsoluteSize = V2.new(size.left, 0) - Sim.origin, Sim.safe()
	elseif i:IsA("GuiObject") then
		i.AbsolutePosition, i.AbsoluteSize = V2.new(0, 0), V2.new(100, 100)
	end
	if parent then
		i.Parent = parent
	end
	return i
end }
local player = sim:join("PaperTiger04", 101)
sim.localPlayer = player
player.DisplayName = "PaperTiger04"
sim.game:GetService("Players").LocalPlayer = player

-- made-up State, Actions, RunView and the rest, in place of the real ones
local client = sim.game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts"):FindFirstChild("Client")
local controllers = client:FindFirstChild("Controllers")
for _, name in { "State", "Actions", "RunView", "Input", "Sound", "Screen", "Rigs", "Stroll" } do
	local old = controllers:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local m = roblox.Instance.new("ModuleScript")
	m.Name = name
	m.Source = fs.readFile(`tools/ui/fake/{name}.luau`)
	m.Parent = controllers
end
do -- and the place of the forge, without its stone and fire. It asks the real one where everything stands
	client:FindFirstChild("Library").Name = "Real"
	local m = roblox.Instance.new("ModuleScript")
	m.Name, m.Source, m.Parent = "Library", fs.readFile("tools/ui/fake/Library.luau"), client
end
local function need(path)
	return sim:need("StarterPlayer/StarterPlayerScripts/Client/" .. path)
end
sim.env.script = nil
local stage = {
	sim = sim, size = size, need = need, player = player, roblox = roblox,
	corner = Sim.origin, -- from the corner of the glass to where Roblox begins to count
	shared = function(path)
		return sim:need("ReplicatedStorage/Shared/" .. path)
	end,
	tap = function(button)
		Sim.place(player:FindFirstChild("PlayerGui"))
		Sim.signalOf(button, "Activated"):Fire()
	end,
	place = function()
		Sim.place(player:FindFirstChild("PlayerGui"))
	end,
	-- a finger takes a button and carries it somewhere, or with to = nil only holds it, for so many seconds
	drag = function(button, to, seconds)
		local playerGui = player:FindFirstChild("PlayerGui")
		Sim.place(playerGui)
		local service = sim.game:GetService("UserInputService")
		local from = button.AbsolutePosition + button.AbsoluteSize / 2
		local finger = { UserInputType = roblox.Enum.UserInputType.Touch, Position = roblox.Vector3.new(from.X, from.Y, 0) }
		-- a round spot shows where it is
		local layer = need("UI/Parts/Fit").layer("Finger", 200, true)
		local spot = roblox.Instance.new("Frame")
		spot.Size, spot.AnchorPoint = roblox.UDim2.fromOffset(size.h / 9, size.h / 9), V2.new(0.5, 0.5)
		spot.BackgroundColor3, spot.BackgroundTransparency = roblox.Color3.new(1, 1, 1), 0.55
		local round = roblox.Instance.new("UICorner")
		round.CornerRadius, round.Parent = roblox.UDim.new(0.5, 0), spot
		local function show(place)
			finger.Position = roblox.Vector3.new(place.X, place.Y, 0)
			spot.Position = roblox.UDim2.fromOffset(place.X + Sim.origin.X, place.Y + Sim.origin.Y)
		end
		show(from)
		spot.Parent = layer
		Sim.signalOf(button, "InputBegan"):Fire(finger)
		local count = math.floor(seconds * 30)
		for i = 1, count + 1 do
			sim.env.task.delay(i / 30, function()
				if to then
					local t = math.min(1, i / count)
					show(from:Lerp(to, t * t * (3 - 2 * t)) - V2.new(0, math.sin(t * math.pi) * size.h / 14))
					Sim.signalOf(service, "InputChanged"):Fire(finger)
				end
				if i > count then
					Sim.signalOf(service, "InputEnded"):Fire(finger)
					if button.Parent then
						Sim.signalOf(button, "InputEnded"):Fire(finger)
					end
					layer:Destroy()
				end
			end)
		end
	end,
	later = function(seconds, fn)
		sim.env.task.delay(seconds, fn)
	end,
	service = function(name)
		return sim.game:GetService(name)
	end,
	State = need("Controllers/State"), Run = need("Controllers/RunView"), Actions = need("Controllers/Actions"), Input = need("Controllers/Input"),
	Keys = need("UI/Parts/Keys"),
}
-- a layer that reaches under the notch starts at the edge of the screen
local Fit = need("UI/Parts/Fit")
Sim.place(player:FindFirstChild("PlayerGui")) -- the two empty layers that Fit measures with
local plain = Fit.layer
function Fit.layer(...)
	local layer = plain(...)
	local area = Sim.areaOf(layer)
	layer.AbsolutePosition, layer.AbsoluteSize = area[1] - Sim.origin, area[2]
	return layer
end

local frames = {}
local step = 1 / 30
local function run(seconds, keep)
	for _ = 1, math.max(1, math.floor(seconds / step + 0.5)) do
		moveTweens(sim.now + step)
		sim:run(step, step)
		if keep then
			table.insert(frames, snapshot(player:FindFirstChild("PlayerGui")))
		end
	end
end
stage.run = run
stage.UI = need("UI")
local info = scene.play(stage) or {}
local began = sim.now -- the first picture of a film
if film then
	run(info.film or 3, true)
else
	run(info.settle or 1.5)
	frames = { snapshot(player:FindFirstChild("PlayerGui")) }
end
fs.writeFile(outPath, serde.encode("json", {
	size = { size.w, size.h }, touch = size.touch, frames = frames, world = info.world, fps = 30, notes = info.notes and info.notes(began),
	device = if info.bare then nil else { left = size.left, bottom = size.bottom, noChat = Sim.noChat },
}))
for _, e in sim.errors do
	print("ERROR", e)
end
if #sim.errors > 0 then
	process.exit(1)
end
