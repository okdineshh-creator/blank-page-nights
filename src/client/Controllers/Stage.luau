--!strict
-- Ultimates and bursts as a scene. The one who casts sees it through a moving camera: the book bursts open, an eye opens
-- in a page, the beast comes out as big as a house. Everybody else sees the same beast in the world and keeps their camera.
-- What happens when is decided in Kit/Cutscene and in the effect's own `scene`. Here it only becomes picture.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared.Content)
local Kit = require(Shared.Kit)
local Theme = require(Shared.Theme)
local Try = require(Shared.Util.Try)
local Painter = require(script.Parent.Painter)
local Rigs = require(script.Parent.Rigs)

type Line = Kit.Line
type Show = {
	c: any, book: any, info: any, entry: any, line: Line, t: number,
	camera: boolean, hold: number, back: number?, -- back: seconds since the camera started to return
	beast: any?, began: boolean, away: boolean, layer: Painter.Layer, d: any, cue: number,
}

local RETURN = 0.34 -- seconds the camera needs to get back behind the player
local C = Theme.Color
local Ease = Kit.Ease

local Stage = {}
local Fx: any, UI: any, Sound: any, Screen: any = nil, nil, nil, nil
local me = Players.LocalPlayer
local shows: { Show } = {}
local held: Show? = nil -- the one that has the camera
local usual: CFrame? = nil -- where Roblox wants the camera
local lens = 70 -- and its normal field of view
local side = 1

-- ───────────── screen ─────────────
local gui: ScreenGui? = nil
local flash: Frame, title: TextLabel, under: TextLabel, skip: TextButton
local wipes: { UIGradient } = {}
local grade: ColorCorrectionEffect

local function make(class: string, parent: Instance, props: { [string]: any }): any
	local it: any = Instance.new(class :: any)
	for key, value in props do
		it[key] = value
	end
	it.Parent = parent
	return it
end

local function writing(parent: Instance) -- words appear from left to right, like ink
	table.insert(wipes, make("UIGradient", parent, {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.45, 0), NumberSequenceKeypoint.new(0.55, 1), NumberSequenceKeypoint.new(1, 1),
		}),
	}))
end

local function build()
	local screen = make("ScreenGui", me:WaitForChild("PlayerGui"), {
		Name = "Cutscene", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = Theme.Layer.cutscene, Enabled = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	flash = make("Frame", screen, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3 })
	local function words(font: Font, y: number, height: number, color: Color3, stroke: number): TextLabel
		local label = make("TextLabel", screen, {
			BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0.06, y), Size = UDim2.fromScale(0.7, height), FontFace = font,
			TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = color, Text = "", ZIndex = 2,
		})
		local line = make("UIStroke", label, { Color = C.ink, Thickness = stroke, LineJoinMode = Enum.LineJoinMode.Round })
		writing(label)
		writing(line)
		return label
	end
	title = words(Theme.Font.title, 0.84, 0.2, C.pageWhite, 4)
	under = words(Theme.Font.label, 0.63, 0.06, C.goldPale, 2.5)
	skip = make("TextButton", screen, {
		AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(0.95, 0, 1, -2), Size = UDim2.fromOffset(96, 44), BackgroundTransparency = 1, Text = "Skip",
		FontFace = Theme.Font.label, TextSize = 20, TextColor3 = C.textOnInk, ZIndex = 4, AutoButtonColor = false,
	})
	skip.Activated:Connect(function()
		Stage.release()
	end)
	grade = make("ColorCorrectionEffect", Lighting, { Name = "Cutscene", Enabled = false })
	gui = screen
end

-- ───────────── the player stands still meanwhile ─────────────
local controls: any = nil
local function steer(on: boolean)
	pcall(function()
		if not controls then
			local module = Try.load(me:FindFirstChild("PlayerScripts"), "PlayerModule")
			controls = if module then module:GetControls() else nil
		end
		if controls then
			if on then
				controls:Enable()
			else
				controls:Disable()
			end
		end
	end)
end

local function call(part: any, name: string, ...: any)
	local fn = if part then part[name] else nil
	if type(fn) == "function" then
		pcall(fn, ...)
	end
end

local function openCurtain(show: Show)
	local screen = gui
	if not screen then
		return
	end
	local attack = show.c.attack
	local beast = Content.beast[show.info.beast or ""]
	title.Text = attack.name or ""
	under.Text = if beast and show.line.opening > 0 then beast.name else ""
	under.TextColor3 = show.c.color.light
	screen.Enabled = true
	steer(false)
	call(UI, "hud", false)
	call(UI, "bars", true)
	call(Sound, "duck", show.hold)
end

local function closeCurtain()
	held = nil
	steer(true)
	call(UI, "bars", false)
	call(UI, "hud", true)
	if gui then
		(gui :: ScreenGui).Enabled = false
		grade.Enabled = false
	end
	local camera = Workspace.CurrentCamera
	if camera then
		camera.FieldOfView = lens
	end
end

-- ───────────── the beast ─────────────
local function form(show: Show, at: CFrame?, scale: number, clock: number)
	local info = show.info
	local rig = show.beast
	if not at then
		if rig then
			rig:show(false)
		end
		return
	end
	if not rig then
		rig = Rigs.spawn("Beasts", info.beast, { at = at, detail = 3, big = true, scale = scale, colour = 1, clip = "idle" })
		show.beast = rig
		local c = show.c
		c.socket = function(name: string?): CFrame
			return (rig :: any):socket(name or "Mouth")
		end
		c.bone = function(name: string): CFrame
			return (rig :: any):bone(name)
		end
	end
	local body = rig :: any
	if not show.began then
		show.began = true
		body:play("ultimate", { speed = show.line.rate, from = clock })
	end
	body:show(true)
	body:resize(scale)
	body:move(at)
	rawset(show.c, "from", body:socket("Mouth"))
end

local function finish(show: Show)
	if held == show then
		closeCurtain()
	end
	if show.beast then
		(show.beast :: any):Destroy()
		show.beast = nil
	end
	local small = show.info.rig
	if small and show.away then
		call(small, "show", small, true)
		call(small, "play", small, "appear")
	end
	show.layer:clear()
end

-- ───────────── every frame, after Roblox and before anything is drawn ─────────────
local OPEN = { { 0, "ultimate.open" }, { Kit.Cutscene.Stop, "ultimate.eye" }, { Kit.Cutscene.Dive, "ultimate.dive" } } :: { { any } }

local function look(show: Show, view: any, camera: Camera)
	local own = usual or camera.CFrame
	local k = 0
	if show.back then
		k = Ease.smooth(math.min(1, (show.back :: number) / RETURN))
	end
	local cf = CFrame.lookAt(view.eye, view.look) * CFrame.Angles(0, 0, math.rad(view.roll))
	camera.CFrame = if k > 0 then cf:Lerp(own, k) else cf
	camera.FieldOfView = view.fov + (lens - view.fov) * k
	local calm = Screen ~= nil and Screen.calm()
	grade.Enabled = true
	grade.Brightness, grade.Contrast, grade.Saturation = -0.3 * view.dim * (1 - k), 0.26 * view.dim * (1 - k), -0.22 * view.dim * (1 - k)
	grade.TintColor = C.white:Lerp(view.tint, view.tintPower * 0.8 * (1 - k))
	flash.BackgroundColor3 = if calm then C.ink else C.pageWhite
	flash.BackgroundTransparency = 1 - view.flash * (if calm then 0.55 else 1) * (1 - k)
	for _, wipe in wipes do
		wipe.Offset = Vector2.new(-0.6 + 1.2 * view.name, 0)
	end
	local ink = 1 - view.nameAlpha * (1 - k)
	title.TextTransparency, under.TextTransparency = ink, ink
	for _, label in { title, under } do
		(label:FindFirstChildOfClass("UIStroke") :: UIStroke).Transparency = ink
	end
end

local function step(dt: number)
	local camera = Workspace.CurrentCamera
	if #shows == 0 or not camera then
		return
	end
	local pass = Painter.pass(dt)
	usual = camera.CFrame
	for i = #shows, 1, -1 do
		local show = shows[i]
		show.t += pass
		local t, line = show.t, show.line
		local ok, view = pcall(Kit.Cutscene.view, line, t)
		if not ok then
			warn(`[Blank Page Nights] scene of {show.c.attack.id}: {view}`)
			table.remove(shows, i)
			finish(show)
			continue
		end
		local v: any = view
		if show.info.beast and show.entry.scene.beast then
			if v.clock and not show.away then -- the small one at the player's side is the big one now
				show.away = true
				call(show.info.rig, "show", show.info.rig, false)
			end
			form(show, if t < line.length then v.beast else nil, v.scale, v.clock or 0)
		end
		if show.camera then
			if not show.back and t > show.hold - RETURN then
				show.back = 0
			end
			if show.back then
				show.back += dt
			end
			look(show, v, camera)
			local layer = show.layer
			layer:open()
			if t < line.opening then
				show.d.low, show.d.eye = layer.low, camera.CFrame
				pcall(Kit.Cutscene.opening, show.d, t, show.book, line.side)
			end
			layer:close()
			local cue = OPEN[show.cue]
			if cue and line.opening > 0 and t >= cue[1] then
				show.cue += 1
				call(Sound, "play", cue[2], {})
			end
			if show.back and show.back >= RETURN then
				show.camera = false
				closeCurtain()
			end
		end
		if t > line.length and not show.camera then
			table.remove(shows, i)
			finish(show)
		end
	end
end

-- Before Roblox moves its camera it gets it back where it left it, or it would aim from our place.
local function giveBack()
	local camera = Workspace.CurrentCamera
	if held and usual and camera then
		camera.CFrame = usual
	end
end

-- ───────────── what others call ─────────────

-- c: the cast as for Fx.play. info: { beast, rig, bookRig, book, tier, star, aspect, hold }. False = there is no scene for it.
function Stage.ultimate(c: any, info: any): boolean
	local id: string = c.attack.fx or c.attack.id
	local entry = if Fx then Fx.entry(id) else nil
	if not entry or not entry.scene or not entry.scene.camera then
		return false
	end
	local camera = c.mine == true and not c.short and not held and gui ~= nil
	local beast = string.find(c.attack.id, "%.ultimate$") ~= nil
	local ours = table.clone(info)
	if not beast then
		ours.beast, ours.rig = nil, nil
	end
	side = -side
	local line = Kit.Cutscene.new(entry, c, camera and beast, side)
	local layer = Painter.layer()
	local book = setmetatable({}, {
		__index = function(_, key)
			if key == "from" and info.bookRig then
				return info.bookRig:socket("Pages")
			end
			return c[key]
		end,
	})
	local show: Show = {
		c = c, book = book, info = ours, entry = entry, line = line, t = 0, camera = camera, hold = info.hold or (if beast then 4 else 1.9), back = nil,
		beast = nil, began = false, away = false, layer = layer, d = layer:draw(), cue = 1,
	}
	Fx.play(id, c, line)
	table.insert(shows, show)
	if camera then
		held = show
		local view = Workspace.CurrentCamera
		lens = if view then view.FieldOfView else 70
		if beast and info.bookRig then
			call(info.bookRig, "play", info.bookRig, "open", { hit = 0.14 })
		end
		openCurtain(show)
	end
	return true
end

-- Is the camera ours right now?
function Stage.busy(): boolean
	return held ~= nil
end

-- Gives the camera back early. The attack goes on in the world.
function Stage.release()
	local show = held
	if show and not show.back then
		show.back = 0
	end
end

-- Ends everything, for leaving an area.
function Stage.clear()
	for _, show in shows do
		finish(show)
	end
	table.clear(shows)
	if held then
		closeCurtain()
	end
end

function Stage.start()
	local client = script.Parent.Parent
	Fx, UI = Try.load(client, "Fx"), Try.load(client, "UI")
	Sound, Screen = Try.load(script.Parent, "Sound"), Try.load(script.Parent, "Screen")
	build()
	RunService:BindToRenderStep("StageBack", Enum.RenderPriority.Camera.Value - 2, giveBack)
	RunService:BindToRenderStep("StageView", Enum.RenderPriority.Camera.Value + 50, step)
end

return Stage
