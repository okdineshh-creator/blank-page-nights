--!nocheck
-- Runs the game without Roblox. Loads the built place, stands in for the services it uses and keeps its
-- own clock, so a test can play an hour in a few seconds.
--   local Sim = require("./sim")
--   local sim = Sim.new("dist/game.rbxl")
--   local Content = sim:need("ReplicatedStorage/Shared/Content")
--   sim:run(60)            -- one minute of game time
-- Anything it cannot do is an error, never a silent skip: a wrong class or property name fails the test.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local stdio = require("@lune/stdio")

local Sim = {}
Sim.__index = Sim

local active -- the sim whose clock and errors are in use (one at a time)

-- ───────────── signals ─────────────
local Signal = {}
Signal.__index = Signal
local function newSignal()
	return setmetatable({ list = {}, waiting = {}, __type = "RBXScriptSignal" }, Signal)
end
function Signal:Connect(fn)
	assert(type(fn) == "function", "Connect needs a function")
	local c = { Connected = true, fn = fn, __type = "RBXScriptConnection" }
	c.Disconnect = function()
		c.Connected = false
		local i = table.find(self.list, c)
		if i then
			table.remove(self.list, i)
		end
	end
	table.insert(self.list, c)
	return c
end
Signal.connect = Signal.Connect
function Signal:Once(fn)
	local c
	c = self:Connect(function(...)
		c.Disconnect()
		fn(...)
	end)
	return c
end
function Signal:Wait()
	table.insert(self.waiting, coroutine.running())
	return coroutine.yield()
end
function Signal:Fire(...)
	for _, c in table.clone(self.list) do
		if c.Connected then
			active:spawn(c.fn, ...)
		end
	end
	local waiting = self.waiting
	self.waiting = {}
	for _, co in waiting do
		active:resume(co, ...)
	end
end
Sim.newSignal = newSignal

-- one signal per instance per name
local signals = setmetatable({}, { __mode = "k" })
local function signalOf(instance, name)
	local own = signals[instance]
	if not own then
		own = {}
		signals[instance] = own
	end
	if not own[name] then
		own[name] = newSignal()
	end
	return own[name]
end
Sim.signalOf = signalOf

-- values Lune does not know, kept beside the instance
local extra = setmetatable({}, { __mode = "k" })
local function extraOf(instance)
	if not extra[instance] then
		extra[instance] = {}
	end
	return extra[instance]
end
Sim.extraOf = extraOf

local function hasProperty(class, name)
	return (pcall(function()
		local i = roblox.Instance.new(class)
		return i[name]
	end))
end

local function eventOn(class, ...)
	for _, name in { ... } do
		roblox.implementProperty(class, name, function(self)
			return signalOf(self, name)
		end, function()
			error(name .. " is an event")
		end)
	end
end
local function valueOn(class, name, default)
	roblox.implementProperty(class, name, function(self)
		local e = extraOf(self)
		if e[name] == nil then
			return if type(default) == "function" then default(self) else default
		end
		return e[name]
	end, function(self, v)
		extraOf(self)[name] = v
	end)
end
local function method(class, name, fn)
	roblox.implementMethod(class, name, fn)
end

local installed = false
local function install()
	if installed then
		return
	end
	installed = true
	local V2, V3, CF = roblox.Vector2, roblox.Vector3, roblox.CFrame

	-- Instance
	eventOn("Instance", "ChildAdded", "ChildRemoved", "DescendantAdded", "DescendantRemoving", "AncestryChanged", "Destroying", "AttributeChanged", "Changed")
	method("Instance", "WaitForChild", function(self, name, longest)
		local c = self:FindFirstChild(name)
		if not c and not longest then
			error(`WaitForChild: {self:GetFullName()} has no {name}`)
		end
		return c
	end)
	method("Instance", "GetPropertyChangedSignal", function(self, name)
		return signalOf(self, "Prop:" .. name)
	end)
	method("Instance", "GetAttributeChangedSignal", function(self, name)
		return signalOf(self, "Attr:" .. name)
	end)

	-- RunService
	eventOn("RunService", "Heartbeat", "Stepped", "RenderStepped", "PreRender", "PreAnimation", "PreSimulation", "PostSimulation")
	for name, value in { IsStudio = true, IsServer = true, IsClient = true, IsRunning = true, IsRunMode = false, IsEdit = false } do
		method("RunService", name, function()
			local o = active.flags[name]
			return if o == nil then value else o
		end)
	end
	local function unbind(name)
		for i, one in active.renderSteps do
			if one.name == name then
				table.remove(active.renderSteps, i)
				return
			end
		end
	end
	method("RunService", "BindToRenderStep", function(_, name, priority, fn)
		unbind(name)
		table.insert(active.renderSteps, { name = name, priority = priority, fn = fn })
		table.sort(active.renderSteps, function(a, b)
			return a.priority < b.priority
		end)
	end)
	method("RunService", "UnbindFromRenderStep", function(_, name)
		unbind(name)
	end)

	-- Players
	eventOn("Players", "PlayerAdded", "PlayerRemoving")
	eventOn("Player", "CharacterAdded", "CharacterRemoving", "CharacterAppearanceLoaded", "Idled")
	valueOn("Players", "LocalPlayer")
	valueOn("Player", "Character")
	valueOn("Player", "UserId", 0)
	valueOn("Player", "DisplayName", function(self)
		return self.Name
	end)
	valueOn("Player", "MembershipType", roblox.Enum.MembershipType.None)
	method("Players", "GetPlayers", function(self)
		local out = {}
		for _, c in self:GetChildren() do
			if c.ClassName == "Player" then
				table.insert(out, c)
			end
		end
		return out
	end)
	method("Players", "GetPlayerByUserId", function(self, id)
		for _, c in self:GetChildren() do
			if c.ClassName == "Player" and c.UserId == id then
				return c
			end
		end
		return nil
	end)
	method("Players", "GetNameFromUserIdAsync", function(_, id)
		return "User" .. id
	end)
	method("Players", "GetPlayerFromCharacter", function(self, character)
		for _, c in self:GetPlayers() do
			if c.Character == character then
				return c
			end
		end
		return nil
	end)
	method("Player", "Kick", function(self, text)
		active.kicked[self.Name] = text or ""
		active:leave(self)
	end)
	method("Player", "IsFriendsWithAsync", function(self, id)
		return active.friends[self.UserId .. ":" .. id] == true
	end)
	method("Player", "IsFriendsWith", function(self, id)
		return active.friends[self.UserId .. ":" .. id] == true
	end)
	method("Player", "RequestStreamAroundAsync", function() end)
	method("Player", "GetJoinData", function()
		return {}
	end)
	method("Player", "LoadCharacterAsync", function(self)
		active:giveCharacter(self)
	end)
	method("Player", "LoadCharacter", function(self)
		active:giveCharacter(self)
	end)
	method("Player", "GetMouse", function()
		return { X = 0, Y = 0, Move = newSignal(), Button1Down = newSignal() }
	end)
	method("Player", "GetNetworkPing", function()
		return 0.08
	end)

	-- Remotes. Both ends live in this process; tables are copied like the real thing.
	for _, class in { "RemoteEvent", "UnreliableRemoteEvent" } do
		eventOn(class, "OnServerEvent", "OnClientEvent")
		method(class, "FireServer", function(self, ...)
			active:post(self, "OnServerEvent", active.localPlayer, ...)
		end)
		method(class, "FireClient", function(self, player, ...)
			active.sent[self.Name] = (active.sent[self.Name] or 0) + 1
			for _, fn in active.taps do
				fn(player, self.Name, ...)
			end
			if player == active.localPlayer then
				active:post(self, "OnClientEvent", nil, ...)
			end
		end)
		method(class, "FireAllClients", function(self, ...)
			for _, fn in active.taps do
				for _, player in active.game:GetService("Players"):GetPlayers() do
					fn(player, self.Name, ...)
				end
			end
			if active.localPlayer then
				active:post(self, "OnClientEvent", nil, ...)
			end
		end)
	end

	-- Workspace, camera, parts, characters
	method("Workspace", "GetServerTimeNow", function()
		return 1.8e9 + active.now
	end)
	method("Workspace", "BulkMoveTo", function(_, parts, frames)
		assert(#parts == #frames, "BulkMoveTo needs one CFrame for every part")
		if active.moved then -- tools/lune/load.luau counts who moves how much
			local who = string.match(debug.info(2, "s") or "", "([%w_]+)\"?%]?$") or "?"
			active.moved[who] = (active.moved[who] or 0) + #parts
		end
		for i, p in parts do
			pcall(function() -- a destroyed part is passed over, as in Roblox
				p.CFrame = frames[i]
			end)
		end
	end)
	method("Workspace", "Raycast", function(_, from, dir)
		if active.raycast then
			return active.raycast(from, dir)
		end
		-- flat ground at y = 0
		if from.Y > 0 and from.Y + dir.Y <= 0 then
			local t = from.Y / -dir.Y
			return { Position = from + dir * t, Normal = V3.new(0, 1, 0), Distance = dir.Magnitude * t, Instance = nil }
		end
		return nil
	end)
	valueOn("Workspace", "CurrentCamera", function()
		return active.camera
	end)
	valueOn("Camera", "ViewportSize", function()
		return active.viewport
	end)
	method("Camera", "WorldToViewportPoint", function(self, p)
		local rel = self.CFrame:PointToObjectSpace(p)
		local size = active.viewport
		local depth = -rel.Z
		local h = math.tan(math.rad(self.FieldOfView) / 2) * math.max(depth, 1e-3)
		local x = size.X / 2 + rel.X / h * size.Y / 2
		local y = size.Y / 2 - rel.Y / h * size.Y / 2
		return V3.new(x, y, depth), depth > 0 and x >= 0 and y >= 0 and x <= size.X and y <= size.Y
	end)
	method("Camera", "WorldToScreenPoint", function(self, p)
		return self:WorldToViewportPoint(p)
	end)
	method("Camera", "ViewportPointToRay", function(self, x, y)
		local size = active.viewport
		local h = math.tan(math.rad(self.FieldOfView) / 2)
		local d = V3.new((x - size.X / 2) / (size.Y / 2) * h, -(y - size.Y / 2) / (size.Y / 2) * h, -1)
		return { Origin = self.CFrame.Position, Direction = self.CFrame:VectorToWorldSpace(d).Unit }
	end)
	eventOn("BasePart", "Touched", "TouchEnded")
	method("BasePart", "SetNetworkOwner", function() end)
	method("BasePart", "ApplyImpulse", function() end)
	valueOn("BasePart", "LocalTransparencyModifier", 0)
	valueOn("BasePart", "AssemblyLinearVelocity", V3.new(0, 0, 0))
	method("PVInstance", "PivotTo", function(self, cf)
		if self.ClassName == "Model" then
			local pivot = self:GetPivot()
			local move = cf * pivot:Inverse()
			for _, p in self:GetDescendants() do
				if p:IsA("BasePart") then
					p.CFrame = move * p.CFrame
				end
			end
			extraOf(self).pivot = cf
		else
			self.CFrame = cf
		end
	end)
	method("PVInstance", "GetPivot", function(self)
		if self.ClassName == "Model" then
			local e = extraOf(self).pivot
			local root = self.PrimaryPart or self:FindFirstChildWhichIsA("BasePart", true)
			return if self.PrimaryPart then self.PrimaryPart.CFrame elseif e then e elseif root then root.CFrame else CF.new()
		end
		return self.CFrame
	end)
	method("Model", "GetBoundingBox", function(self)
		local lo, hi
		for _, p in self:GetDescendants() do
			if p:IsA("BasePart") then
				local s = p.Size / 2
				for x = -1, 1, 2 do
					for y = -1, 1, 2 do
						for z = -1, 1, 2 do
							local c = p.CFrame * V3.new(s.X * x, s.Y * y, s.Z * z)
							lo = if lo then V3.new(math.min(lo.X, c.X), math.min(lo.Y, c.Y), math.min(lo.Z, c.Z)) else c
							hi = if hi then V3.new(math.max(hi.X, c.X), math.max(hi.Y, c.Y), math.max(hi.Z, c.Z)) else c
						end
					end
				end
			end
		end
		lo, hi = lo or V3.new(), hi or V3.new()
		return CF.new((lo + hi) / 2), hi - lo
	end)
	eventOn("Humanoid", "Died", "StateChanged", "Running", "Seated", "MoveToFinished")
	valueOn("Humanoid", "MoveDirection", V3.new(0, 0, 0))
	valueOn("Humanoid", "RootPart", function(self)
		return self.Parent and self.Parent:FindFirstChild("HumanoidRootPart")
	end)
	method("Humanoid", "SetStateEnabled", function() end)
	method("Humanoid", "ChangeState", function() end)
	method("Humanoid", "Move", function(self, dir)
		self.MoveDirection = dir
	end)
	method("Humanoid", "MoveTo", function() end)
	method("Humanoid", "GetState", function()
		return roblox.Enum.HumanoidStateType.Running
	end)

	-- effects and sound
	for _, class in { "Sound" } do
		eventOn(class, "Ended", "Loaded", "Played", "Stopped")
		method(class, "Play", function(self)
			extraOf(self).playing = true
			active.played[self.Name] = (active.played[self.Name] or 0) + 1
		end)
		method(class, "Stop", function(self)
			extraOf(self).playing = false
		end)
		method(class, "Pause", function() end)
		method(class, "Resume", function() end)
		valueOn(class, "IsPlaying", false)
		valueOn(class, "TimeLength", 1)
		valueOn(class, "IsLoaded", true)
	end
	method("SoundService", "PlayLocalSound", function() end)
	method("ParticleEmitter", "Emit", function(_, n)
		assert(n == nil or type(n) == "number")
	end)
	method("ParticleEmitter", "Clear", function() end)
	method("Trail", "Clear", function() end)
	method("Debris", "AddItem", function(_, item, time)
		active:delay(time or 10, function()
			item:Destroy()
		end)
	end)

	-- tweens finish in game time and really set the values
	method("TweenService", "Create", function(_, instance, info, goals)
		for name in goals do
			local _ = instance[name] -- errors on a wrong name
		end
		local tween = { Completed = newSignal(), PlaybackState = roblox.Enum.PlaybackState.Begin, Instance = instance, __type = "Tween" }
		local token = 0
		function tween:Play()
			token += 1
			local mine = token
			tween.PlaybackState = roblox.Enum.PlaybackState.Playing
			local length = (info.Time + info.DelayTime) * (1 + math.max(info.RepeatCount, 0))
			active:delay(length, function()
				if mine ~= token then
					return
				end
				if not info.Reverses then
					pcall(function() -- the thing may be gone by now
						for name, value in goals do
							instance[name] = value
						end
					end)
				end
				tween.PlaybackState = roblox.Enum.PlaybackState.Completed
				tween.Completed:Fire(roblox.Enum.PlaybackState.Completed)
			end)
		end
		function tween:Cancel()
			token += 1
			tween.PlaybackState = roblox.Enum.PlaybackState.Cancelled
		end
		function tween:Pause()
			token += 1
		end
		function tween:Destroy()
			token += 1
		end
		return tween
	end)
	method("TweenService", "GetValue", function(_, a, style, direction)
		return Sim.ease(a, style.Name, direction.Name)
	end)

	-- screens and input
	for _, class in { "GuiObject" } do
		eventOn(class, "InputBegan", "InputEnded", "InputChanged", "MouseEnter", "MouseLeave", "MouseMoved", "TouchTap", "TouchPan", "TouchSwipe")
	end
	eventOn("GuiButton", "Activated", "MouseButton1Click", "MouseButton1Down", "MouseButton1Up")
	eventOn("TextBox", "FocusLost", "Focused")
	method("TextBox", "CaptureFocus", function() end)
	method("TextBox", "ReleaseFocus", function() end)
	valueOn("GuiBase2d", "AbsoluteSize", function(self)
		return if self:IsA("LayerCollector") then active.viewport else V2.new(100, 100)
	end)
	valueOn("GuiBase2d", "AbsolutePosition", V2.new(0, 0))
	valueOn("ScrollingFrame", "AbsoluteCanvasSize", V2.new(100, 100))
	valueOn("ScrollingFrame", "AbsoluteWindowSize", V2.new(100, 100))
	valueOn("UIGridStyleLayout", "AbsoluteContentSize", V2.new(100, 100))
	valueOn("TextLabel", "TextBounds", V2.new(60, 20))
	valueOn("TextButton", "TextBounds", V2.new(60, 20))
	valueOn("TextLabel", "TextFits", true)
	eventOn("UserInputService", "InputBegan", "InputEnded", "InputChanged", "LastInputTypeChanged", "TouchTap", "TouchTapInWorld", "TouchStarted", "TouchMoved", "TouchEnded", "JumpRequest", "GamepadConnected")
	valueOn("UserInputService", "TouchEnabled", function()
		return active.flags.touch == true
	end)
	valueOn("UserInputService", "KeyboardEnabled", function()
		return active.flags.touch ~= true
	end)
	valueOn("UserInputService", "MouseEnabled", function()
		return active.flags.touch ~= true
	end)
	valueOn("UserInputService", "GamepadEnabled", false)
	method("UserInputService", "GetLastInputType", function()
		return if active.flags.touch then roblox.Enum.UserInputType.Touch else roblox.Enum.UserInputType.Keyboard
	end)
	method("UserInputService", "GetMouseLocation", function()
		return V2.new(0, 0)
	end)
	method("UserInputService", "IsKeyDown", function()
		return false
	end)
	method("UserInputService", "GetFocusedTextBox", function()
		return nil
	end)
	method("ContextActionService", "BindAction", function(_, name, fn, _, ...)
		active.actions[name] = fn
	end)
	method("ContextActionService", "BindActionAtPriority", function(_, name, fn)
		active.actions[name] = fn
	end)
	method("ContextActionService", "UnbindAction", function(_, name)
		active.actions[name] = nil
	end)
	method("GuiService", "GetGuiInset", function()
		return V2.new(0, 36), V2.new(0, 0)
	end)
	method("GuiService", "IsTenFootInterface", function()
		return false
	end)
	valueOn("GuiService", "ReducedMotionEnabled", false)
	valueOn("GuiService", "TopbarInset", roblox.Rect.new(0, 0, 812, 36))
	method("StarterGui", "SetCore", function() end)
	method("StarterGui", "SetCoreGuiEnabled", function() end)
	method("StarterGui", "GetCoreGuiEnabled", function()
		return true
	end)
	method("HapticService", "SetMotor", function() end)
	method("HapticService", "IsVibrationSupported", function()
		return false
	end)
	method("ContentProvider", "PreloadAsync", function() end)
	method("TextService", "GetTextSize", function(_, text, size)
		return V2.new(#text * size * 0.5, size)
	end)
	method("HttpService", "JSONEncode", function(_, v)
		return serde.encode("json", v)
	end)
	method("HttpService", "JSONDecode", function(_, s)
		return serde.decode("json", s)
	end)
	method("HttpService", "GenerateGUID", function()
		active.guid += 1
		return string.format("sim-%d", active.guid)
	end)
	method("CollectionService", "GetTagged", function(_, tag)
		local out = {}
		for _, d in active.game:GetDescendants() do
			if d:HasTag(tag) then
				table.insert(out, d)
			end
		end
		return out
	end)
	method("CollectionService", "GetInstanceAddedSignal", function(self, tag)
		return signalOf(self, "Added:" .. tag)
	end)
	method("CollectionService", "GetInstanceRemovedSignal", function(self, tag)
		return signalOf(self, "Removed:" .. tag)
	end)
	method("SocialService", "CanSendGameInviteAsync", function()
		return true
	end)
	method("SocialService", "PromptGameInvite", function() end)

	-- saving
	method("DataStoreService", "GetDataStore", function(_, name, scope)
		return active:store(name .. (scope or ""))
	end)
	method("DataStoreService", "GetOrderedDataStore", function(_, name)
		return active:ordered(name)
	end)
	method("DataStoreService", "GetRequestBudgetForRequestType", function()
		return 100
	end)
	method("DataModel", "BindToClose", function(_, fn)
		table.insert(active.onClose, fn)
	end)
	pcall(function()
		valueOn("DataModel", "JobId", "sim-server")
		valueOn("DataModel", "PlaceId", 0)
		valueOn("DataModel", "GameId", 0)
		valueOn("DataModel", "CreatorId", 0)
		valueOn("DataModel", "PlaceVersion", 1)
		valueOn("DataModel", "PrivateServerId", "")
	end)
	method("DataModel", "IsLoaded", function() -- a test may say sim.loaded = false
		return active == nil or active.loaded ~= false
	end)
end

-- ───────────── easing, same names as Roblox ─────────────
local function out(style, t)
	if style == "Linear" then
		return t
	elseif style == "Quad" then
		return 1 - (1 - t) ^ 2
	elseif style == "Cubic" then
		return 1 - (1 - t) ^ 3
	elseif style == "Quart" then
		return 1 - (1 - t) ^ 4
	elseif style == "Quint" then
		return 1 - (1 - t) ^ 5
	elseif style == "Sine" then
		return math.sin(t * math.pi / 2)
	elseif style == "Exponential" then
		return if t >= 1 then 1 else 1 - 2 ^ (-10 * t)
	elseif style == "Back" then
		local c = 1.70158
		return 1 + (c + 1) * (t - 1) ^ 3 + c * (t - 1) ^ 2
	elseif style == "Elastic" then
		return if t <= 0 then 0 elseif t >= 1 then 1 else 2 ^ (-10 * t) * math.sin((t * 10 - 0.75) * 2 * math.pi / 3) + 1
	elseif style == "Bounce" then
		local n, d = 7.5625, 2.75
		if t < 1 / d then
			return n * t * t
		elseif t < 2 / d then
			t -= 1.5 / d
			return n * t * t + 0.75
		elseif t < 2.5 / d then
			t -= 2.25 / d
			return n * t * t + 0.9375
		end
		t -= 2.625 / d
		return n * t * t + 0.984375
	end
	return 1 - (1 - t) ^ 2
end
function Sim.ease(t, style, direction)
	t = math.clamp(t, 0, 1)
	if direction == "Out" then
		return out(style, t)
	elseif direction == "In" then
		return 1 - out(style, 1 - t)
	end
	return if t < 0.5 then (1 - out(style, 1 - t * 2)) / 2 else 0.5 + out(style, t * 2 - 1) / 2
end

-- ───────────── clock and threads ─────────────
function Sim:resume(co, ...)
	if coroutine.status(co) ~= "suspended" then
		return
	end
	local ok, err = coroutine.resume(co, ...)
	if not ok then
		self:fail(err, debug.traceback(co))
	end
end
function Sim:fail(err, trace)
	table.insert(self.errors, tostring(err))
	if not self.quiet then
		stdio.ewrite(`\n[game error at {string.format("%.2f", self.now)}s] {err}\n{trace or ""}\n`)
	end
	if self.strict then
		error(`game error: {err}`, 0)
	end
end
function Sim:spawn(fn, ...)
	local co = if type(fn) == "thread" then fn else coroutine.create(fn)
	self:resume(co, ...)
	return co
end
function Sim:at(time, co, ...)
	self.order += 1
	local item = { time = time, order = self.order, co = co, args = table.pack(...) }
	-- sorted insert, newest last among equals
	local q = self.queue
	local lo, hi = 1, #q + 1
	while lo < hi do
		local mid = (lo + hi) // 2
		if q[mid].time <= time then
			lo = mid + 1
		else
			hi = mid
		end
	end
	table.insert(q, lo, item)
end
function Sim:delay(seconds, fn, ...)
	local co = if type(fn) == "thread" then fn else coroutine.create(fn)
	self:at(self.now + math.max(seconds, 0), co, ...)
	return co
end
function Sim:flush()
	local q = self.queue
	while q[1] and q[1].time <= self.now + 1e-9 do
		local item = table.remove(q, 1)
		if not self.cancelled[item.co] then
			local value = item.args
			if item.waited then
				self:resume(item.co, self.now - item.waited)
			else
				self:resume(item.co, table.unpack(value, 1, value.n))
			end
		end
	end
end
-- moves the clock forward in small steps, like real frames
function Sim:run(seconds, step)
	active = self
	step = step or self.step
	local rs = self.game:GetService("RunService")
	local finish = self.now + seconds
	while self.now < finish - 1e-9 do
		local dt = math.min(step, finish - self.now)
		self.now += dt
		self:flush()
		signalOf(rs, "Stepped"):Fire(self.now, dt)
		signalOf(rs, "PreSimulation"):Fire(dt)
		signalOf(rs, "Heartbeat"):Fire(dt)
		signalOf(rs, "PostSimulation"):Fire(dt)
		if self.localPlayer then
			self:limbs()
		end
		for _, one in table.clone(self.renderSteps) do
			self:spawn(one.fn, dt)
		end
		signalOf(rs, "RenderStepped"):Fire(dt)
		signalOf(rs, "PreRender"):Fire(dt)
		self:flush()
	end
end

local function copy(v)
	if type(v) == "table" then
		local o = {}
		for k, x in v do
			if type(x) == "function" then
				error("functions cannot be sent through a remote")
			end
			o[if type(k) == "number" and k % 1 ~= 0 then tostring(k) else k] = copy(x)
		end
		return o
	end
	return v
end
Sim.copy = copy
function Sim:post(remote, event, player, ...)
	local args = table.pack(...)
	for i = 1, args.n do
		args[i] = copy(args[i])
	end
	self:delay(self.lag, function()
		if player then
			signalOf(remote, event):Fire(player, table.unpack(args, 1, args.n))
		else
			signalOf(remote, event):Fire(table.unpack(args, 1, args.n))
		end
	end)
end

-- ───────────── data stores ─────────────
function Sim:store(name)
	self.stores[name] = self.stores[name] or {}
	local data, sim = self.stores[name], self
	local store = {}
	local function gate()
		sim.storeCalls += 1
		if sim.storeDown then
			error("502: API Services rejected request (sim)")
		end
	end
	function store:GetAsync(key)
		gate()
		return copy(data[key])
	end
	function store:SetAsync(key, value)
		gate()
		data[key] = copy(value)
	end
	function store:UpdateAsync(key, fn)
		gate()
		local new = fn(copy(data[key]))
		if new ~= nil then
			serde.encode("json", new) -- must be plain data
			data[key] = copy(new)
		end
		return copy(data[key])
	end
	function store:RemoveAsync(key)
		gate()
		data[key] = nil
	end
	return store
end
function Sim:ordered(name)
	local store = self:store("ordered:" .. name)
	local data = self.stores["ordered:" .. name]
	function store:GetSortedAsync(up, size)
		local rows = {}
		for k, v in data do
			table.insert(rows, { key = k, value = v })
		end
		table.sort(rows, function(a, b)
			return if up then a.value < b.value else a.value > b.value
		end)
		local page = {}
		for i = 1, math.min(size, #rows) do
			page[i] = rows[i]
		end
		return { GetCurrentPage = function()
			return page
		end, IsFinished = true }
	end
	return store
end

-- ───────────── modules ─────────────
function Sim:need(target)
	active = self
	local module = target
	if type(target) == "string" then
		module = self.game
		for name in string.gmatch(target, "[^/]+") do
			local nextOne = if module == self.game then self.game:GetService(name) else module:FindFirstChild(name)
			assert(nextOne, `no {name} in {target}`)
			module = nextOne
		end
	end
	local done = self.modules[module]
	if done then
		if done.loading then
			error(`circular require: {module:GetFullName()}`)
		end
		return done.value
	end
	assert(module.ClassName == "ModuleScript", `{module:GetFullName()} is not a ModuleScript`)
	self.modules[module] = { loading = true }
	local value = self:execute(module)
	assert(value ~= nil, `{module:GetFullName()} returned nothing`)
	self.modules[module] = { value = value }
	return value
end

function Sim:execute(script)
	local env = setmetatable({ script = script }, { __index = self.env })
	local fn = luau.load(script.Source, { debugName = script:GetFullName(), environment = env, injectGlobals = false, codegenEnabled = true })
	return fn()
end

-- runs a Script or LocalScript in its own thread
function Sim:start(path)
	active = self
	local script = self.game
	for name in string.gmatch(path, "[^/]+") do
		script = if script == self.game then self.game:GetService(name) else script:FindFirstChild(name)
		assert(script, `no {name} in {path}`)
	end
	return self:spawn(function()
		self:execute(script)
	end)
end

function Sim:join(name, userId)
	active = self
	local player = roblox.Instance.new("Player")
	player.Name, player.DisplayName = name, name
	player.UserId = userId
	local gui = roblox.Instance.new("PlayerGui")
	gui.Name = "PlayerGui"
	gui.Parent = player
	player.Parent = self.game:GetService("Players")
	self:giveCharacter(player)
	signalOf(self.game:GetService("Players"), "PlayerAdded"):Fire(player)
	return player
end
-- a plain Roblox body: name, size, how far from the middle of the player
local LIMBS = {
	{ "Head", 1.2, 1.2, 1.2, 0, 1.6 }, { "UpperTorso", 2, 1.6, 1, 0, 0.2 }, { "LowerTorso", 2, 0.4, 1, 0, -0.8 },
	{ "RightUpperArm", 1, 1.17, 1, 1.5, 0.37 }, { "LeftUpperArm", 1, 1.17, 1, -1.5, 0.37 }, { "RightLowerArm", 1, 1.05, 1, 1.5, -0.22 },
	{ "LeftLowerArm", 1, 1.05, 1, -1.5, -0.22 }, { "RightHand", 1, 0.3, 1, 1.5, -0.85 }, { "LeftHand", 1, 0.3, 1, -1.5, -0.85 },
	{ "RightUpperLeg", 1, 1.22, 1, 0.5, -1.42 }, { "LeftUpperLeg", 1, 1.22, 1, -0.5, -1.42 }, { "RightLowerLeg", 1, 1.19, 1, 0.5, -2.2 },
	{ "LeftLowerLeg", 1, 1.19, 1, -0.5, -2.2 }, { "RightFoot", 1, 0.3, 1, 0.5, -2.85 }, { "LeftFoot", 1, 0.3, 1, -0.5, -2.85 },
}
-- Nothing joins the parts of a body here, so the limbs follow by hand. Only needed where somebody looks at them.
function Sim:limbs()
	for _, player in self.game:GetService("Players"):GetPlayers() do
		local model = player.Character
		local root = model and model:FindFirstChild("HumanoidRootPart")
		if root then
			local at = root.CFrame
			for _, row in LIMBS do
				local p = model:FindFirstChild(row[1])
				if p then
					p.CFrame = at * roblox.CFrame.new(row[5], row[6], 0)
				end
			end
		end
	end
end
function Sim:giveCharacter(player)
	local model = roblox.Instance.new("Model")
	model.Name = player.Name
	local root = roblox.Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = roblox.Vector3.new(2, 2, 1)
	root.CFrame = roblox.CFrame.new(0, 3, 0)
	root.Parent = model
	for _, row in LIMBS do
		local p = roblox.Instance.new("Part")
		p.Name = row[1]
		p.Size = roblox.Vector3.new(row[2], row[3], row[4])
		p.CFrame = root.CFrame * roblox.CFrame.new(row[5], row[6], 0)
		p.LocalTransparencyModifier = 0 -- cannot be read here before somebody has set it
		p.Parent = model
	end
	local h = roblox.Instance.new("Humanoid")
	-- the real one has these from the start, here reading them unset is an error
	h.MoveDirection, h.Health, h.MaxHealth, h.Sit, h.WalkSpeed = roblox.Vector3.zero, 100, 100, false, 16
	h.Parent = model
	model.PrimaryPart = root
	model.Parent = self.game:GetService("Workspace")
	player.Character = model
	signalOf(player, "CharacterAdded"):Fire(model)
	return model
end
function Sim:leave(player)
	active = self
	signalOf(self.game:GetService("Players"), "PlayerRemoving"):Fire(player)
	if player.Character then
		player.Character:Destroy()
	end
	player.Parent = nil
end
function Sim:close()
	active = self
	for _, fn in self.onClose do
		self:spawn(fn)
	end
	self:run(30)
end

function Sim.new(path, options)
	install()
	options = options or {}
	local self = setmetatable({
		game = roblox.deserializePlace(fs.readFile(path)),
		now = 0, order = 0, queue = {}, cancelled = setmetatable({}, { __mode = "k" }), step = options.step or 1 / 20,
		modules = {}, errors = {}, strict = options.strict ~= false, quiet = options.quiet, lag = options.lag or 0.05,
		flags = options.flags or {}, renderSteps = {}, actions = {}, taps = {}, sent = {}, played = {}, friends = {}, kicked = {},
		stores = options.stores or {}, storeCalls = 0, storeDown = false, onClose = {}, guid = 0,
		viewport = options.viewport or roblox.Vector2.new(812, 375),
	}, Sim)
	active = self
	self.camera = roblox.Instance.new("Camera")
	self.camera.FieldOfView = 70
	self.camera.Parent = self.game:GetService("Workspace")

	local sim = self
	local task = {}
	function task.wait(n)
		local co = coroutine.running()
		sim.order += 1
		sim:at(sim.now + math.max(n or 0, 1 / 60), co)
		for _, item in sim.queue do
			if item.co == co then
				item.waited = sim.now
			end
		end
		return coroutine.yield()
	end
	function task.spawn(fn, ...)
		return sim:spawn(fn, ...)
	end
	function task.defer(fn, ...)
		return sim:delay(0, fn, ...)
	end
	function task.delay(n, fn, ...)
		return sim:delay(n, fn, ...)
	end
	function task.cancel(co)
		sim.cancelled[co] = true
		if coroutine.status(co) == "suspended" then
			coroutine.close(co)
		end
	end
	function task.synchronize() end
	function task.desynchronize() end

	local TweenInfo = {
		new = function(time, style, direction, count, reverses, delayTime)
			return {
				Time = time or 1, EasingStyle = style or roblox.Enum.EasingStyle.Quad, EasingDirection = direction or roblox.Enum.EasingDirection.Out,
				RepeatCount = count or 0, Reverses = reverses or false, DelayTime = delayTime or 0, __type = "TweenInfo",
			}
		end,
	}
	local Random = {
		new = function(seed)
			local state = (seed or sim.seed or 1) % 2147483647
			if state <= 0 then
				state += 2147483646
			end
			local r = {}
			local function nextOne()
				state = state * 16807 % 2147483647
				return (state - 1) / 2147483646
			end
			function r:NextNumber(a, b)
				return (a or 0) + nextOne() * ((b or 1) - (a or 0))
			end
			function r:NextInteger(a, b)
				return a + math.floor(nextOne() * (b - a + 1))
			end
			function r:NextUnitVector()
				local z = nextOne() * 2 - 1
				local a = nextOne() * math.pi * 2
				local s = math.sqrt(1 - z * z)
				return roblox.Vector3.new(math.cos(a) * s, math.sin(a) * s, z)
			end
			function r:Shuffle(t)
				for i = #t, 2, -1 do
					local j = r:NextInteger(1, i)
					t[i], t[j] = t[j], t[i]
				end
			end
			return r
		end,
	}
	local realTypeof = typeof
	self.env = {
		math = math, string = string, table = table, coroutine = coroutine, bit32 = bit32, utf8 = utf8, buffer = buffer, vector = vector,
		debug = { traceback = debug.traceback, info = debug.info, profilebegin = function() end, profileend = function() end, setmemorycategory = function() end },
		print = print, error = error, assert = assert, pcall = pcall, xpcall = xpcall, select = select, type = type, tostring = tostring,
		tonumber = tonumber, next = next, pairs = pairs, ipairs = ipairs, rawget = rawget, rawset = rawset, rawequal = rawequal,
		rawlen = rawlen, setmetatable = setmetatable, getmetatable = getmetatable, unpack = table.unpack, newproxy = newproxy,
		game = self.game,
		workspace = self.game:GetService("Workspace"),
		task = task,
		TweenInfo = TweenInfo,
		Random = Random,
		require = function(m)
			return sim:need(m)
		end,
		typeof = function(v)
			if type(v) == "table" and rawget(v, "__type") then
				return v.__type
			end
			return realTypeof(v)
		end,
		warn = function(...)
			if not sim.quiet then
				print("[warn] " .. table.concat({ ... }, " ")) -- ewrite would stop the thread that warned
			end
			table.insert(sim.errors, "warn: " .. tostring((...)))
		end,
		os = {
			clock = function()
				return sim.now
			end,
			time = function(t)
				return if t then os.time(t) else math.floor(1.8e9 + sim.now)
			end,
			date = os.date,
		},
		tick = function()
			return 1.8e9 + sim.now
		end,
		time = function()
			return sim.now
		end,
		wait = task.wait,
		spawn = task.spawn,
		delay = task.delay,
		Instance = roblox.Instance, Enum = roblox.Enum, Vector3 = roblox.Vector3, Vector2 = roblox.Vector2, CFrame = roblox.CFrame,
		Color3 = roblox.Color3, UDim = roblox.UDim, UDim2 = roblox.UDim2, Font = roblox.Font, BrickColor = roblox.BrickColor, Rect = roblox.Rect,
		ColorSequence = roblox.ColorSequence, ColorSequenceKeypoint = roblox.ColorSequenceKeypoint,
		NumberSequence = roblox.NumberSequence, NumberSequenceKeypoint = roblox.NumberSequenceKeypoint, NumberRange = roblox.NumberRange,
		PhysicalProperties = roblox.PhysicalProperties, Ray = roblox.Ray, Region3 = roblox.Region3,
		RaycastParams = { new = function()
			return { FilterDescendantsInstances = {}, FilterType = nil, __type = "RaycastParams" }
		end },
		OverlapParams = { new = function()
			return { __type = "OverlapParams" }
		end },
	}
	return self
end

return Sim
