--!strict
-- What happens to the whole picture: hit pause, slow motion, shake, flash, colour split, ink-and-paper frames, speed
-- lines, a buzz in the hand and the damage numbers. Every call obeys the player's settings, so callers never check them.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Ease = require(Shared.Kit.Ease)
local Fmt = require(Shared.Util.Fmt)
local Theme = require(Shared.Theme)
local State = require(script.Parent.State)

local HOLD = 0.02 -- how fast time runs while a heavy blow lands
local SLOW = 0.25 -- and in slow motion
local BACK = 0.16 -- seconds to come back from slow motion
local FLASHES = 2 -- at most this many in one second
local RED, BLUE = Color3.fromRGB(255, 48, 80), Color3.fromRGB(40, 200, 255)

local Screen = {
	fast = false, -- a speed run: a great blow every second. The picture has to stay clear, so each does less to it
}
local C = Theme.Color

-- ───────────────────────── settings ─────────────────────────

local struggling = false -- the phone cannot keep up, so "auto" means light

local function setting(name: string): string
	local view = State.view
	return if view and view.settings then tostring(view.settings[name]) else ""
end

-- Draw less?
function Screen.low(): boolean
	local effects = setting("effects")
	return effects == "light" or (effects ~= "full" and struggling)
end

-- No flashes at all?
function Screen.calm(): boolean
	return setting("flashes") == "off"
end

local watched, frames, slowSpells = 0, 0, 0
local function watchSpeed(dt: number)
	watched += dt
	frames += 1
	if watched < 2 then
		return
	end
	local perSecond = frames / watched
	watched, frames = 0, 0
	slowSpells = math.clamp(slowSpells + (if perSecond < 34 then 1 elseif perSecond > 52 then -0.34 else 0), 0, 4)
	if slowSpells >= 2 then
		struggling = true
	elseif slowSpells == 0 then
		struggling = false
	end
end

-- ───────────────────────── time ─────────────────────────

local holdTill, restTill, slowTill = 0, 0, -9

-- How fast the picture runs: 1 normally, almost 0 during a hit pause, a quarter in slow motion. Only the picture
-- on this phone slows down. The server and everybody else go on.
function Screen.speed(): number
	local now = os.clock()
	if now < holdTill then
		return HOLD
	elseif now < slowTill then
		return SLOW
	end
	return SLOW + (1 - SLOW) * Ease.smooth(math.clamp((now - slowTill) / BACK, 0, 1))
end

-- Hit pause: everything stands still for a blink. Blows that come right after it do not stop time again.
function Screen.stop(seconds: number)
	local now = os.clock()
	if now > restTill then
		holdTill = now + math.clamp(seconds, 0, 0.14)
		restTill = holdTill + 0.22
	end
end

function Screen.slow(seconds: number)
	slowTill = math.max(slowTill, os.clock() + math.clamp(seconds, 0, 1.5))
end

-- ───────────────────────── shake ─────────────────────────

local shaking = 0 -- 0 to 1
local clean: CFrame?, moved: CFrame? = nil, nil

-- power 0 to 1. Several shakes add up a little, never past 1.
function Screen.shake(power: number)
	if Screen.fast then
		power *= 0.7
	end
	if setting("shake") ~= "off" then
		shaking = math.min(1, math.max(shaking, power) + math.min(shaking, power) * 0.25)
	end
end

-- Before Roblox moves the camera: give back the place it left it in, or the shake would creep into its own aim.
local function steady()
	local camera = Workspace.CurrentCamera
	if camera and clean and camera.CFrame == moved then
		camera.CFrame = clean
	end
	clean, moved = nil, nil
end

local function shakeCamera(dt: number)
	local camera = Workspace.CurrentCamera
	if shaking <= 0.01 or not camera then
		shaking = 0
		return
	end
	local k = shaking ^ 1.5
	local t = os.clock() * 22
	local function wave(row: number): number
		return math.clamp(math.noise(t, row * 7.3) * 2, -1, 1) * k
	end
	local before = camera.CFrame
	local after = before * CFrame.new(wave(1) * 1.5, wave(2) * 1.5, wave(3) * 0.6) * CFrame.Angles(wave(4) * 0.02, wave(5) * 0.02, wave(6) * 0.05)
	camera.CFrame = after
	clean, moved = before, camera.CFrame
	shaking = math.max(0, shaking - dt * (1 + 1.6 * shaking))
end

-- ───────────────────────── the picture itself ─────────────────────────

local gui: ScreenGui? = nil
local sheet: Frame, left: Frame, right: Frame -- whole-screen flash or dim, and the two colour-split edges
local grade: ColorCorrectionEffect
local rays: { Frame } = {}

local flashed = {} :: { number } -- times of the last flashes
local tintPower, tintLeft, tintLength = 0, 0, 1
local splitPower = 0
local inkFrom, inkTill = 0, 0
local rayTill, rayLength, rayTurn = 0, 1, 0

-- May there be another flash right now? Counts it if so.
local function mayFlash(): boolean
	local now = os.clock()
	while flashed[1] and now - flashed[1] > 1 do
		table.remove(flashed, 1)
	end
	if #flashed >= FLASHES then
		return false
	end
	table.insert(flashed, now)
	return true
end

local function wash(color: Color3, power: number, seconds: number)
	tintPower, tintLeft, tintLength = power, seconds, seconds
	if sheet then
		sheet.BackgroundColor3 = color
	end
end

-- One soft flash over everything. With flashes off the picture dims for a moment instead.
function Screen.flash(color: Color3, alpha: number?)
	if Screen.calm() then
		wash(C.ink, 0.22, 0.4)
	elseif mayFlash() then
		wash(color, math.clamp(alpha or 0.45, 0, 0.6) * (if Screen.fast then 0.5 else 1), 0.22)
	end
end

-- Red and blue pull apart at the edges, and the colours jump. For ultimates, boss falls and barrier breaks.
function Screen.split(power: number)
	if not Screen.calm() then
		splitPower = math.max(splitPower, math.clamp(power, 0, 1) * (if Screen.fast then 0.3 else 1))
	end
end

-- Lines rushing in from the edges, like a big moment on a comic page.
function Screen.lines(seconds: number)
	local now = os.clock()
	if gui and not Screen.calm() and now > rayTill then
		rayTill, rayLength = now + seconds, seconds
	end
end

-- One frame of pure ink and paper: no colour, only black and white, turned inside out halfway. For finishing blows.
function Screen.impact(seconds: number?)
	if Screen.calm() then
		Screen.shake(0.2)
	elseif Screen.fast and (seconds or 0) < 0.08 then
		return -- only bosses
	elseif mayFlash() then
		inkFrom = os.clock()
		inkTill = inkFrom + math.clamp(seconds or 0.06, 0.04, 0.12)
	end
end

local function drawRays(now: number, size: Vector2)
	local on = now < rayTill
	local share = if on then (rayTill - now) / rayLength else 0
	local turn = math.floor(now * 22)
	for i, ray in rays do
		ray.Visible = on
		if on and turn ~= rayTurn then
			local a = (i + Ease.rand(i + turn) * 0.8) / #rays * 2 * math.pi
			local far = size.Magnitude * 0.5
			local long = far * (0.34 + 0.24 * Ease.rand(i * 3 + turn))
			local reach = far * 1.02 - long * 0.5 + (1 - share) * far * 0.2
			ray.Position = UDim2.new(0.5, math.cos(a) * reach, 0.5, math.sin(a) * reach)
			ray.Size = UDim2.fromOffset(long, (3 + 9 * Ease.rand(i * 5 + turn)) * size.Y / 720)
			ray.Rotation = math.deg(a)
		end
	end
	rayTurn = if on then turn else -1
end

local function drawPicture(dt: number, size: Vector2)
	local now = os.clock()
	if tintLeft > 0 then
		tintLeft = math.max(0, tintLeft - dt)
		sheet.BackgroundTransparency = 1 - tintPower * (tintLeft / tintLength)
	elseif sheet.BackgroundTransparency < 1 then
		sheet.BackgroundTransparency = 1
	end

	local ink = now < inkTill
	splitPower = math.max(0, splitPower - dt * (0.8 + 3 * splitPower))
	local k = splitPower
	local shown = 1 - 0.6 * k
	left.BackgroundTransparency, right.BackgroundTransparency = shown, shown
	left.Position = UDim2.fromScale(-0.12 * (1 - k), 0)
	right.Position = UDim2.fromScale(1 + 0.12 * (1 - k), 0)
	left.Visible, right.Visible = k > 0.01, k > 0.01
	grade.Enabled = ink or k > 0.01
	if ink then
		-- more contrast than there is room for leaves only black and white; below -1 it turns inside out
		grade.Saturation, grade.TintColor = -1, C.pageWhite
		grade.Contrast = if now - inkFrom < (inkTill - inkFrom) / 2 then 5 else -7
	else
		grade.Saturation, grade.Contrast, grade.TintColor = 0.5 * k, 0.22 * k, C.white
	end
	drawRays(now, size)
end

-- ───────────────────────── a buzz in the hand ─────────────────────────

local buzzer: HapticEffect? = nil

-- power 0 to 1. Only phones and gamepads that can shake do anything.
function Screen.buzz(power: number)
	if buzzer and setting("buzz") ~= "off" then
		buzzer.Type = if power > 0.6 then Enum.HapticEffectType.GameplayExplosion else Enum.HapticEffectType.GameplayCollision
		buzzer:Play()
	end
end

-- ───────────────────────── damage numbers ─────────────────────────
-- One number for each enemy. New hits add to it and make it jump and grow. It leaves when nothing lands for a while,
-- or after a combo's worth of time, and the next hit starts a new one.
-- Numbers that would lie on top of each other move apart.

-- kind: "hurt" or "heal", nothing for damage. "total" is one large number in the upper middle of the screen, `at` is not used
export type Look = { big: boolean?, color: Color3?, kind: string?, sign: string? }

type Count = {
	box: Frame, scale: UIScale, main: TextLabel, red: TextLabel, blue: TextLabel,
	key: any, at: any, total: number, shown: number, blows: number, born: number, last: number, big: number, side: number, sign: string, fixed: boolean,
	x: number, y: number, wide: number, high: number, -- where it wants to be and its size, in pixels
	place: number, goX: number, goY: number, dx: number, dy: number, fresh: boolean, -- the place it got instead
}
-- Places around its own spot for a number that finds its spot taken, in its own widths and heights, nearest first
local PLACES = {
	{ 0, 0 }, { 0, -1 }, { 1, -0.5 }, { -1, -0.5 }, { 1, 0.5 }, { -1, 0.5 }, { 0, -2 }, { 1, -1.5 }, { -1, -1.5 }, { 0, 1 },
	{ 2, 0 }, { -2, 0 }, { 2, -1 }, { -2, -1 }, { 0, -3 }, { 1, -2.5 }, { -1, -2.5 }, { 2, -2 }, { -2, -2 }, { 0, -4 },
	{ 1, 1.5 }, { -1, 1.5 }, { 0, 2 },
}

local STAY, LEAVE, OLD = 0.75, 0.22, 1.7 -- seconds
local TOP = 0.13 -- the upper part of the screen that belongs to the boss bar and the round, no number goes there
local counts: { Count } = {}
local room = 1 -- all numbers get smaller when many are on screen
local roof = 0 -- where that upper part ends, in pixels

local function make(class: string, parent: Instance, props: { [string]: any }): any
	local it: any = Instance.new(class :: any)
	for key, value in props do
		it[key] = value
	end
	it.Parent = parent
	return it
end

local function newCount(parent: Instance): Count
	local box = make("Frame", parent, { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(260, 60), Visible = false })
	local function text(color: Color3, layer: number, stroke: boolean): TextLabel
		local label = make("TextLabel", box, {
			BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			FontFace = Theme.Font.label, TextSize = 34, TextColor3 = color, Text = "", ZIndex = layer,
		})
		if stroke then
			make("UIStroke", label, { Color = C.ink, Thickness = 3, LineJoinMode = Enum.LineJoinMode.Round })
		end
		return label
	end
	return {
		box = box, scale = make("UIScale", box, { Scale = 1 }), red = text(RED, 1, false), blue = text(BLUE, 1, false), main = text(C.white, 2, true),
		key = nil, at = nil, total = 0, shown = 0, blows = 0, born = 0, last = -9, big = -9, side = 0, sign = "", fixed = false,
		x = 0, y = 0, wide = 0, high = 0, place = 1, goX = 0, goY = 0, dx = 0, dy = 0, fresh = true,
	}
end

-- The number this key already has, or a free one, or the one that has been quiet the longest.
local function pick(key: any, now: number): Count?
	local free: Count? = nil
	for _, one in counts do
		if one.key == key and now - one.last < STAY and now - one.born < OLD then
			return one
		end
	end
	local most = if Screen.low() then 7 else 14
	for i, one in counts do
		if i <= most and (not free or one.last < free.last) then
			free = one
		end
	end
	if gui and #counts < most and (not free or now - free.last < STAY + LEAVE) then
		free = newCount(gui)
		table.insert(counts, free :: Count)
	end
	if free then
		free.key, free.total, free.shown, free.blows, free.big = key, 0, 0, 0, -9
		free.place, free.fresh, free.born = 1, true, now
		free.side = (Ease.rand(now * 7) - 0.5) * 2
	end
	return free
end

-- key: who was hit, anything that stays the same for them. at: a Vector3, or a function that returns where it is now.
function Screen.number(key: any, at: any, amount: number, look: Look?)
	local now = os.clock()
	local one = pick(key, now)
	if not one or amount <= 0 then
		return
	end
	local kind = if look then look.kind else nil
	one.at, one.last = at, now
	one.total += amount
	one.blows += 1
	one.sign = if look and look.sign then look.sign elseif kind == "heal" then "+" elseif kind == "hurt" then "-" else ""
	one.fixed = kind == "total"
	one.main.TextColor3 = if kind == "heal" then C.health elseif kind == "hurt" then C.danger else (look and look.color) or C.white
	if look and look.big then
		one.big = now
	end
end

local function drawCount(one: Count, camera: Camera, now: number, dt: number, fit: number)
	local since = now - one.last
	if since > STAY + LEAVE then
		one.box.Visible = false
		return
	end
	local gone = Ease.at(since, STAY, STAY + LEAVE)
	if one.fixed then
		local size = camera.ViewportSize
		one.box.Visible = true
		one.x, one.y = size.X * 0.5, size.Y * (0.3 - 0.03 * gone)
	else
		local at: Vector3 = if type(one.at) == "function" then (one.at :: any)() else one.at
		local spot = camera:WorldToViewportPoint(at + Vector3.new(0, 1.2 * Ease.outCubic(math.min(1, since / 0.3)) + 3 * gone, 0))
		one.box.Visible = spot.Z > 0
		if spot.Z <= 0 then
			return
		end
		one.x, one.y = spot.X + one.side * 14 * fit, spot.Y
	end
	one.shown += (one.total - one.shown) * math.min(1, dt * 24)
	if one.total - one.shown < one.total * 0.01 then
		one.shown = one.total
	end
	local fresh = now - one.big -- seconds since a heavy blow
	local jump = 0.5 * (1 - Ease.outCubic(math.min(1, since / 0.18))) + (if fresh < 0.3 then 0.45 * (1 - fresh / 0.3) else 0)
	local grown = math.min(0.75, 0.09 * (one.blows - 1)) + (if one.big > 0 then 0.25 else 0)
	local scale = fit * (if one.fixed then 1.7 + 0.5 * jump else (1 + grown + jump) * room) * (1 - Ease.inQuad(gone))
	one.scale.Scale = scale
	one.box.Rotation = if one.fixed then 0 else one.side * 5 * (1 + 2 * jump)
	local words = one.sign .. Fmt.number(math.max(1, one.shown))
	one.main.Text = words
	-- its size without the jump, so that neighbours do not twitch with every hit
	local calm = fit * (if one.fixed then 1.7 else (1 + grown) * room)
	one.wide, one.high = (#words * 17 + 10) * calm, 34 * calm
	one.y = math.max(one.y, roof + one.high / 2) -- a tall boss stands with its head up there
	local apart = fresh < 0.24 and not Screen.calm()
	one.red.Visible, one.blue.Visible = apart, apart
	if apart then
		local gap = 5 * (1 - fresh / 0.24)
		one.red.Text, one.blue.Text = words, words
		one.red.Position, one.blue.Position = UDim2.new(0.5, -gap, 0.5, 0), UDim2.new(0.5, gap, 0.5, 0)
	end
end

local function taken(one: Count, x: number, y: number, before: { Count }): boolean
	if one.y + y < roof + one.high / 2 then
		return true
	end
	for _, other in before do
		if math.abs(one.x + x - other.x - other.goX) < (one.wide + other.wide) / 2 and math.abs(one.y + y - other.y - other.goY) < (one.high + other.high) / 2 then
			return true
		end
	end
	return false
end

-- Each number keeps its place as long as it is free, so nothing swaps back and forth.
local before: { Count } = {}
local function spread(now: number, dt: number)
	table.clear(before)
	local many = 0
	for _, one in counts do
		if one.box.Visible and not one.fixed and now - one.last < STAY then
			many += 1
		end
	end
	room += ((if many > 5 then 0.68 elseif many > 3 then 0.84 else 1) - room) * math.min(1, dt * 12)
	for _, one in counts do
		if one.box.Visible and one.fixed then
			one.goX, one.goY, one.dx, one.dy = 0, 0, 0, 0
			one.box.Position = UDim2.fromOffset(one.x, one.y)
			table.insert(before, one)
		end
	end
	for _, one in counts do
		if one.box.Visible and not one.fixed then
			local own = PLACES[one.place]
			if taken(one, own[1] * one.wide, own[2] * one.high, before) then
				for i, place in PLACES do
					one.place = i
					if not taken(one, place[1] * one.wide, place[2] * one.high, before) then
						break
					end
				end
			end
			one.goX, one.goY = PLACES[one.place][1] * one.wide, PLACES[one.place][2] * one.high
			local step = if one.fresh then 1 else 1 - math.exp(-16 * dt)
			one.fresh = false
			one.dx += (one.goX - one.dx) * step
			one.dy += (one.goY - one.dy) * step
			one.box.Position = UDim2.fromOffset(one.x + one.dx, math.max(one.y + one.dy, roof + one.high / 2))
			if now - one.last < STAY then -- one that is leaving takes no room
				table.insert(before, one)
			end
		end
	end
end

-- ───────────────────────── start ─────────────────────────

local function edge(parent: Instance, color: Color3, side: number): Frame
	local frame = make("Frame", parent, {
		BackgroundColor3 = color, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(0.42, 1), AnchorPoint = Vector2.new(side, 0),
		Position = UDim2.fromScale(side, 0), Visible = false,
	})
	make("UIGradient", frame, { Transparency = if side == 0 then NumberSequence.new(0, 1) else NumberSequence.new(1, 0) })
	return frame
end

local function build()
	local screen = make("ScreenGui", Players.LocalPlayer:WaitForChild("PlayerGui"), {
		Name = "ScreenEffects", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = Theme.Layer.hud - 5, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	sheet = make("Frame", screen, { BackgroundColor3 = C.white, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1) })
	left, right = edge(screen, RED, 0), edge(screen, BLUE, 1)
	for i = 1, 22 do
		local ray = make("Frame", screen, { BackgroundColor3 = if i % 2 == 0 then C.ink else C.pageWhite, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Visible = false })
		make("UIGradient", ray, { Transparency = NumberSequence.new(1, 0) })
		rays[i] = ray
	end
	grade = make("ColorCorrectionEffect", Lighting, { Name = "ScreenEffects", Enabled = false })
	gui = screen
	pcall(function() -- machines without a motor may not know this one
		buzzer = make("HapticEffect", Workspace, { Name = "Buzz" })
	end)
end

local function drawAll(dt: number)
	watchSpeed(dt)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local size = camera.ViewportSize
	drawPicture(dt, size)
	local now, fit = os.clock(), math.clamp(size.Y / 640, 0.62, 1.4)
	roof = size.Y * TOP
	for _, one in counts do
		if one.box.Visible or now - one.last < STAY then
			drawCount(one, camera, now, dt, fit)
		end
	end
	spread(now, dt)
	shakeCamera(dt)
end

function Screen.start()
	build()
	RunService:BindToRenderStep("ScreenSteady", Enum.RenderPriority.Camera.Value - 1, steady)
	RunService:BindToRenderStep("ScreenDraw", Enum.RenderPriority.Camera.Value + 60, drawAll)
end

return Screen
