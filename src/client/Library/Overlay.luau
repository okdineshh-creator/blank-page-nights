--!strict
-- The pen the card draws with: labels, boxes and buttons on one ScreenGui, kept and used again every frame.
-- Also listens for taps, so nothing behind the show ever feels them.
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Theme = require(ReplicatedStorage.Shared.Theme)
local Card = require(script.Parent.Card)

type Words = { label: TextLabel, stroke: UIStroke?, scale: UIScale?, on: boolean, last: { [string]: any } }
type Plate = { frame: Frame, stroke: UIStroke?, fade: UIGradient?, corner: UICorner?, on: boolean, last: { [string]: any } }

local Overlay = {}
Overlay.__index = Overlay

export type Overlay = typeof(setmetatable(
	{} :: {
		w: number, -- the paper, in the card's own units
		h: number,
		k: number, -- screen pixels per unit
		edge: number, -- how far buttons stay from the left and right because of a notch
		held: string?, -- the button under a finger
		gui: ScreenGui,
		cover: Frame,
		catch: TextButton,
		words: { Words },
		word_: number,
		plates: { Plate },
		plate_: number,
		zones: { [string]: { button: TextButton, on: boolean } },
		z: number,
		onTap: () -> (),
		onPress: (name: string) -> (),
	},
	Overlay
))

local FADES: { [string]: { spin: number, both: boolean } } = {
	left = { spin = 0, both = false }, right = { spin = 180, both = false }, up = { spin = 90, both = false }, down = { spin = 270, both = false }, both = { spin = 0, both = true },
}
-- Roblox measures a line of text from the top of the tallest letter to the bottom of the lowest one, everybody else
-- (and the card) measures the letter itself. This is how much bigger the first is for each font.
local FONTS: { [string]: { face: Font, line: number } } = {
	title = { face = Font.new(Theme.Font.title.Family, Enum.FontWeight.SemiBold), line = 1.48 },
	label = { face = Font.new(Theme.Font.label.Family, Enum.FontWeight.Medium), line = 1.482 },
	number = { face = Font.new(Theme.Font.label.Family, Enum.FontWeight.SemiBold), line = 1.482 },
	body = { face = Font.new(Theme.Font.body.Family, Enum.FontWeight.Medium), line = 1.2 },
}
local ONE = NumberSequence.new(1, 0)
local TWO = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) })

-- Two empty layers that are only there to be measured: the whole glass, and the part of it that no notch covers.
-- Camera.ViewportSize is only that part, but the camera films the whole glass, and so the show is drawn on all of it.
local glass: ScreenGui? = nil
local safe: ScreenGui? = nil
local function ruler(name: string, insets: Enum.ScreenInsets, parent: Instance): ScreenGui
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ScreenInsets = insets
	gui.ResetOnSpawn = false
	gui.Parent = parent
	return gui
end

function Overlay.new(parent: Instance): Overlay
	glass, safe = ruler("LibraryGlass", Enum.ScreenInsets.None, parent), ruler("LibrarySafe", Enum.ScreenInsets.DeviceSafeInsets, parent)
	local gui = Instance.new("ScreenGui")
	gui.Name = "LibraryShow"
	gui.DisplayOrder = Theme.Layer.reveal
	gui.IgnoreGuiInset = true
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None -- it reaches under the notch by itself, Roblox need not stretch anything
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
	gui.ResetOnSpawn = false
	gui.Enabled = false
	-- the whole screen is one big button: any tap pours
	local catch = Instance.new("TextButton")
	catch.Name = "Tap"
	catch.Text = ""
	catch.AutoButtonColor = false
	catch.Active = true
	catch.BackgroundTransparency = 1
	catch.Size = UDim2.fromScale(1, 1)
	catch.ZIndex = 1
	catch.Parent = gui
	-- closes the picture for good once the strokes of ink have covered it
	local cover = Instance.new("Frame")
	cover.Name = "Curtain"
	cover.BackgroundColor3 = Theme.Color.ink
	cover.BackgroundTransparency = 1
	cover.BorderSizePixel = 0
	cover.Size = UDim2.fromScale(1, 1)
	cover.ZIndex = 9000
	cover.Parent = gui
	gui.Parent = parent
	local self = setmetatable({
		w = 812, h = 375, k = 1, edge = 0, held = nil, gui = gui, cover = cover, catch = catch, words = {}, word_ = 0, plates = {}, plate_ = 0, zones = {}, z = 2,
		onTap = function() end, onPress = function(_) end,
	}, Overlay) :: any
	catch.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			self.onTap()
		end
	end)
	return self
end

-- the whole glass, in pixels
function Overlay.size(): (number, number)
	local size = if glass then glass.AbsoluteSize else Vector2.zero
	if size.X < 10 or size.Y < 10 then -- Roblox has not laid it out yet
		local camera = Workspace.CurrentCamera
		size = if camera then camera.ViewportSize else Vector2.new(812, 375)
	end
	return math.max(1, size.X), math.max(1, size.Y)
end
-- how many pixels a notch takes away on the left or on the right, whichever is more
local function notch(): number
	local all, free = glass, safe
	if not all or not free or free.AbsoluteSize.X < 10 then
		return 0
	end
	local left = free.AbsolutePosition.X - all.AbsolutePosition.X
	return math.max(0, left, all.AbsoluteSize.X - left - free.AbsoluteSize.X)
end

-- start a new frame
function Overlay.begin(self: Overlay)
	local w, h = Overlay.size()
	self.k = math.max(0.2, math.min(h / 375, w / 667))
	self.w, self.h, self.edge = w / self.k, h / self.k, notch() / self.k
	self.word_, self.plate_, self.z = 0, 0, 2
	for _, zone in self.zones do
		zone.on = false
	end
end

function Overlay.finish(self: Overlay)
	for i = self.word_ + 1, #self.words do
		local item = self.words[i]
		if not item.on then
			break
		end
		item.on = false
		item.label.Visible = false
	end
	for i = self.plate_ + 1, #self.plates do
		local item = self.plates[i]
		if not item.on then
			break
		end
		item.on = false
		item.frame.Visible = false
	end
	for name, zone in self.zones do
		if zone.button.Visible ~= zone.on then
			zone.button.Visible = zone.on
			if not zone.on and self.held == name then
				self.held = nil
			end
		end
	end
end

-- write a property only when it changed
local function set(thing: Instance, last: { [string]: any }, name: string, value: any)
	if last[name] ~= value then
		last[name] = value;
		(thing :: any)[name] = value
	end
end

local function near(x: number): number
	return math.floor(x * 50 + 0.5) / 50
end

function Overlay.text(self: Overlay, x: number, y: number, str: string, o: Card.TextStyle)
	local n = self.word_ + 1
	self.word_ = n
	local item = self.words[n]
	if not item then
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.TextYAlignment = Enum.TextYAlignment.Center
		label.Parent = self.gui
		local new: Words = { label = label, stroke = nil, scale = nil, on = true, last = {} }
		self.words[n] = new
		item = new
	end
	local label, last, k = item.label, item.last, self.k
	if not item.on then
		item.on = true
		label.Visible = true
	end
	local font = FONTS[o.font or "label"] or FONTS.label
	-- Roblox stops at size 100, so bigger words are scaled up
	local size = o.size * font.line * k
	local up = math.max(1, size / 100)
	if up > 1 or item.scale then
		local scale = item.scale
		if not scale then
			scale = Instance.new("UIScale")
			scale.Parent = label
			item.scale = scale
		end
		(scale :: UIScale).Scale = up
	end
	local align = o.align or 0
	local wide = o.wrap or self.w * 1.5
	local tall = o.size * font.line * (if o.wrap then 4 else 1.1)
	local clear = 1 - near(o.alpha or 1)
	set(label, last, "Text", str)
	set(label, last, "FontFace", font.face)
	set(label, last, "TextSize", math.floor(size / up * 4 + 0.5) / 4)
	set(label, last, "TextColor3", o.color)
	set(label, last, "TextTransparency", clear)
	set(label, last, "TextWrapped", o.wrap ~= nil)
	set(label, last, "TextXAlignment", if align < 0 then Enum.TextXAlignment.Left elseif align > 0 then Enum.TextXAlignment.Right else Enum.TextXAlignment.Center)
	set(label, last, "AnchorPoint", Vector2.new((align + 1) / 2, 0.5))
	set(label, last, "Position", UDim2.fromOffset(math.floor(x * k + 0.5), math.floor(y * k + 0.5)))
	set(label, last, "Size", UDim2.fromOffset(math.floor(wide * k / up), math.floor(tall * k / up)))
	set(label, last, "Rotation", o.rot or 0)
	self.z += 1
	set(label, last, "ZIndex", self.z)
	if o.line then
		local stroke = item.stroke
		if not stroke then
			local new = Instance.new("UIStroke")
			new.LineJoinMode = Enum.LineJoinMode.Round
			new.Parent = label
			item.stroke = new
			stroke = new
		end
		set(stroke :: UIStroke, last, "Color", o.line)
		set(stroke :: UIStroke, last, "Thickness", math.max(1, (o.width or 1) * k))
		set(stroke :: UIStroke, last, "Transparency", clear)
		set(stroke :: UIStroke, last, "Enabled", true)
	elseif item.stroke then
		set(item.stroke, last, "Enabled", false)
	end
end

function Overlay.box(self: Overlay, x: number, y: number, w: number, h: number, color: Color3, alpha: number, o: Card.BoxStyle?)
	local n = self.plate_ + 1
	self.plate_ = n
	local item = self.plates[n]
	if not item then
		local frame = Instance.new("Frame")
		frame.BorderSizePixel = 0
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Parent = self.gui
		local new: Plate = { frame = frame, stroke = nil, fade = nil, corner = nil, on = true, last = {} }
		self.plates[n] = new
		item = new
	end
	local frame, last, k = item.frame, item.last, self.k
	if not item.on then
		item.on = true
		frame.Visible = true
	end
	local style: Card.BoxStyle = o or {}
	set(frame, last, "BackgroundColor3", color)
	set(frame, last, "BackgroundTransparency", 1 - near(alpha))
	set(frame, last, "Position", UDim2.fromOffset(math.floor(x * k * 2 + 0.5) / 2, math.floor(y * k * 2 + 0.5) / 2))
	set(frame, last, "Size", UDim2.fromOffset(math.max(0, math.floor(w * k + 0.5)), math.max(0, math.floor(h * k + 0.5))))
	set(frame, last, "Rotation", style.rot or 0)
	self.z += 1
	set(frame, last, "ZIndex", self.z)
	-- anything turned gets a corner of one pixel: Roblox leaves its edges jagged without it
	local round = if style.round then math.max(1, math.floor(style.round * k + 0.5)) elseif (style.rot or 0) ~= 0 then 1 else 0
	if round > 0 or item.corner then
		local corner = item.corner
		if not corner then
			corner = Instance.new("UICorner")
			corner.Parent = frame
			item.corner = corner
			last.CornerRadius = nil
		end
		if last.CornerRadius ~= round then
			last.CornerRadius = round;
			(corner :: UICorner).CornerRadius = UDim.new(0, round)
		end
	end
	if style.line and (style.width or 1) > 0.05 then
		local stroke = item.stroke
		if not stroke then
			local new = Instance.new("UIStroke")
			new.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			new.Parent = frame
			item.stroke = new
			stroke = new
		end
		-- a mitred line has square corners in Roblox, even around a circle
		set(stroke :: UIStroke, last, "LineJoinMode", if style.round then Enum.LineJoinMode.Round else Enum.LineJoinMode.Miter)
		set(stroke :: UIStroke, last, "Color", style.line)
		set(stroke :: UIStroke, last, "Transparency", 1 - near(style.lineAlpha or 1))
		set(stroke :: UIStroke, last, "Thickness", math.max(1, (style.width or 1) * k))
		set(stroke :: UIStroke, last, "Enabled", true)
	elseif item.stroke then
		set(item.stroke, last, "Enabled", false)
	end
	local fade = style.fade and FADES[style.fade]
	if fade then
		local gradient = item.fade
		if not gradient then
			local new = Instance.new("UIGradient")
			new.Parent = frame
			item.fade = new
			gradient = new
		end
		if last.fadeName ~= style.fade then
			last.fadeName = style.fade;
			(gradient :: UIGradient).Rotation = fade.spin;
			(gradient :: UIGradient).Transparency = if fade.both then TWO else ONE
		end
		if not last.fadeOn then
			last.fadeOn = true;
			(gradient :: UIGradient).Enabled = true
		end
	elseif item.fade and last.fadeOn then
		last.fadeOn = false
		item.fade.Enabled = false
	end
end

function Overlay.zone(self: Overlay, name: string, x: number, y: number, w: number, h: number)
	local zone = self.zones[name]
	if not zone then
		local button = Instance.new("TextButton")
		button.Name = name
		button.Text = ""
		button.AutoButtonColor = false
		button.BackgroundTransparency = 1
		button.AnchorPoint = Vector2.new(0.5, 0.5)
		button.ZIndex = 8000
		button.Visible = false
		button.Parent = self.gui
		zone = { button = button, on = true }
		self.zones[name] = zone
		button.InputBegan:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				self.held = name
			end
		end)
		button.InputEnded:Connect(function()
			if self.held == name then
				self.held = nil
			end
		end)
		button.Activated:Connect(function()
			self.onPress(name)
		end)
	end
	zone.on = true
	local k = self.k
	zone.button.Position = UDim2.fromOffset(x * k, y * k)
	zone.button.Size = UDim2.fromOffset(w * k, h * k)
end

-- false: taps go to whatever is behind the show
function Overlay.listen(self: Overlay, on: boolean)
	self.catch.Visible = on
end

function Overlay.curtain(self: Overlay, alpha: number)
	self.cover.BackgroundTransparency = 1 - math.clamp(alpha, 0, 1)
end

function Overlay.show(self: Overlay, on: boolean)
	self.gui.Enabled = on
	self.held = nil
end

return Overlay
