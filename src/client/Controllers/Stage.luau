--!strict
-- Ultimates and bursts as a scene. The one who casts sees it through a moving camera: the book bursts open, an eye opens
-- in a page, painted paper rolls down around the fight and it is the beast's own world, the beast comes out as big as a
-- house. Everybody else sees the same beast in the real place and keeps their camera. Common and uncommon beasts leave
-- the camera alone. What happens when is decided in Kit/Depth, Kit/Cutscene and in the effect's own `scene`.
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
type Thing = { it: any, x: number, z: number, gone: boolean }
type Show = {
	cut: boolean?, -- the camera jumps back instead of flying (scene.cut: its last shot looks at the beast from the front)
	c: any, book: any, info: any, entry: any, line: Line, depth: Kit.Depth, t: number,
	camera: boolean, hold: number, back: number?, -- back: seconds since the camera started to return
	left: boolean, -- the player asked for it to end early
	beast: any?, began: boolean, away: boolean, layer: Painter.Layer, d: any, cue: number,
	realm: any?, place: any?, rolls: number, things: { Thing }, -- the beast's own world, and what of the real one stands inside it
	view: ((number) -> any)?, -- a plain scene: only a camera, see Stage.scene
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
local grade: ColorCorrectionEffect, wash: ColorCorrectionEffect, blur: BlurEffect
local rims: { Frame } = {} -- the four dark sides of the vignette
local lensOf: ScreenGui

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
	-- colour that runs in from the sides, a coloured flash over everything, air that shakes with heat
	lensOf = make("ScreenGui", me:WaitForChild("PlayerGui"), {
		Name = "Lens", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = Theme.Layer.hud - 1, Enabled = false,
	})
	for i, side2 in { { 0, 0, 1, 0.42, 90 }, { 0, 0.58, 1, 0.42, 270 }, { 0, 0, 0.32, 1, 0 }, { 0.68, 0, 0.32, 1, 180 } } do
		local rim = make("Frame", lensOf, {
			Position = UDim2.fromScale(side2[1], side2[2]), Size = UDim2.fromScale(side2[3], side2[4]), BorderSizePixel = 0, BackgroundTransparency = 1,
		})
		make("UIGradient", rim, {
			Rotation = side2[5],
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.45, 0.62), NumberSequenceKeypoint.new(1, 1) }),
		})
		rims[i] = rim
	end
	wash = make("ColorCorrectionEffect", Lighting, { Name = "Lens", Enabled = false })
	blur = make("BlurEffect", Lighting, { Name = "Lens", Enabled = false, Size = 0 })
end

-- ───────────── the glass in front of the camera ─────────────
local LASTS = { vignette = 1.1, tint = 0.55, haze = 1.5 }
type Wash = { power: number, color: Color3, t: number }
local washes: { [string]: Wash } = {}

-- kind: vignette tint haze. power 0 to 1. A new one of the same kind takes over from the old one.
function Stage.wash(kind: string, power: number, color: Color3)
	washes[kind] = { power = power, color = color, t = 0 }
end

-- Time stands still: the colours leave the picture for so many seconds and come back with the blow (cue "still").
-- much: 1 = all of them, 0.5 = what is red is still red
local halt = { t = 0, long = 0, much = 1 }
function Stage.still(seconds: number, much: number?)
	halt = { t = 0, long = seconds, much = much or 1 }
end

local function strength(kind: string): (number, Color3)
	local one = washes[kind]
	if not one then
		return 0, C.white
	end
	return one.power * Ease.at(one.t, 0, 0.07) * (1 - Ease.smooth(Ease.at(one.t, LASTS[kind] * 0.25, LASTS[kind]))), one.color
end

local function washing(dt: number): number -- how strong the haze is, for the camera
	if not gui then
		return 0
	end
	for kind, one in washes do
		one.t += dt
		if one.t > LASTS[kind] then
			washes[kind] = nil
		end
	end
	local calm = Screen ~= nil and Screen.calm()
	local dark, color = strength("vignette")
	lensOf.Enabled = dark > 0.01
	if dark > 0.01 then
		for _, rim in rims do
			rim.BackgroundColor3, rim.BackgroundTransparency = color, 1 - dark
		end
	end
	local power, tone = strength("tint")
	halt.t += dt
	local grey = if halt.t < halt.long then halt.much * Ease.at(halt.t, 0, 0.06) * (1 - Ease.at(halt.t, halt.long - 0.1, halt.long)) else 0
	wash.Enabled = power > 0.01 or grey > 0.01
	if wash.Enabled then
		wash.TintColor, wash.Saturation, wash.Contrast = C.white:Lerp(tone, power), -0.96 * grey, 0.1 * grey
	end
	local heat = if calm then 0 else strength("haze")
	blur.Enabled = heat > 0.02 and not Painter.low
	if blur.Enabled then
		blur.Size = 7 * heat * (0.55 + 0.45 * math.sin(os.clock() * 26))
	end
	return heat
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

local function openCurtain(words: string, below: string, color: Color3, hold: number)
	local screen = gui
	if not screen then
		return
	end
	title.Text, under.Text, under.TextColor3 = words, below, color
	screen.Enabled = true
	steer(false)
	Rigs.room(5)
	call(UI, "hud", false)
	call(UI, "bars", true)
	call(Sound, "duck", hold)
end

local function closeCurtain()
	held = nil
	steer(true)
	Rigs.room(0)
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

-- ───────────── the beast's own world ─────────────
-- Everything of the real place that stands inside it is swallowed by the ink as it runs out, and given back as it leaves.
-- Looking through a whole area takes a few frames, there is time for it while the book opens.
local function gather(show: Show)
	local place = show.place
	local home = Workspace:FindFirstChild("World")
	if not home or not place then
		return
	end
	local mid: Vector3 = place.at.Position
	local near: Instance? = nil
	for id, area in Content.area do
		if math.abs(area.origin.x - mid.X) < 700 and math.abs(area.origin.z - mid.Z) < 700 then
			near = home:FindFirstChild(id)
		end
	end
	if not near then
		return
	end
	local from = near
	task.spawn(function()
		local seen = 0
		for _, d in from:GetDescendants() do
			seen += 1
			if seen % 500 == 0 then
				task.wait()
				if not show.place then
					return
				end
			end
			if d:IsA("BasePart") and d.Transparency < 1 then
				local cf, size = d.CFrame, d.Size
				local at = cf.Position
				local tall = math.abs(cf.RightVector.Y) * size.X + math.abs(cf.UpVector.Y) * size.Y + math.abs(cf.LookVector.Y) * size.Z
				if Vector2.new(at.X - mid.X, at.Z - mid.Z).Magnitude < place.radius + 2 + size.Magnitude * 0.25 and at.Y + tall / 2 > mid.Y + 0.17 then
					table.insert(show.things, { it = d, x = at.X, z = at.Z, gone = false })
				end
			elseif d:IsA("SurfaceGui") and d.Enabled and d.Parent and d.Parent:IsA("BasePart") then
				local at = d.Parent.CFrame.Position
				if Vector2.new(at.X - mid.X, at.Z - mid.Z).Magnitude < place.radius + 2 then
					table.insert(show.things, { it = d, x = at.X, z = at.Z, gone = false })
				end
			end
		end
	end)
end

local function hideThing(thing: Thing, gone: boolean)
	thing.gone = gone
	if thing.it:IsA("SurfaceGui") then
		thing.it.Enabled = not gone
	else
		thing.it.LocalTransparencyModifier = if gone then 1 else 0
	end
end

local function swallow(show: Show, share: number)
	local mid, reach = Kit.Realm.blot(show.place, share)
	for _, thing in show.things do
		local gone = share > 0 and (thing.x - mid.X) ^ 2 + (thing.z - mid.Z) ^ 2 < reach * reach
		if gone ~= thing.gone then
			hideThing(thing, gone)
		end
	end
end

local function leaveRealm(show: Show)
	for _, thing in show.things do
		if thing.gone then
			hideThing(thing, false)
		end
	end
	show.place = nil
	table.clear(show.things)
end

-- The middle of it is the middle of the fight circle, so every enemy is inside.
local function placeFor(c: any): any
	local to: Vector3, from: Vector3 = c.to, c.root.Position
	local mid, best = from:Lerp(to, 0.5), 70
	for _, area in Content.area do
		for _, ring in area.rings do
			local at = Vector3.new(area.origin.x + ring.x, to.Y, area.origin.z + ring.z)
			local far = (at - to).Magnitude
			if far < best then
				mid, best = at, far
			end
		end
	end
	mid = Vector3.new(mid.X, math.min(from.Y, to.Y), mid.Z)
	local flat = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	return Kit.Realm.place(if flat.Magnitude < 1 then CFrame.new(mid) else CFrame.lookAt(mid, mid + flat), from)
end

local function realm(show: Show, t: number, clock: number?)
	local place = show.place
	if not place then
		return
	end
	local since = t - show.line.opening + 0.06
	local left = show.hold - t
	if show.left and show.back then
		left = math.min(left, (1 - (show.back :: number) / RETURN) * Kit.Realm.Close)
	end
	if since < 0 then
		return
	elseif left <= 0 then
		leaveRealm(show)
		return
	end
	if show.rolls == 0 or (show.rolls == 1 and left < Kit.Realm.Close) then -- the paper rolls down, and up again
		show.rolls += 1
		call(Sound, "play", "ultimate.paper", {})
	end
	local d = show.d
	Kit.Realm.draw(d, show.realm, place, since, left)
	swallow(show, place.open)
	show.c.realm = place
	if show.realm.things and clock and place.open > 0.02 then
		(show.realm.things :: any)(d, clock, show.c)
	end
end

-- Nobody looks at the painted paper from behind, or stands inside the things in front of it. An enemy at the rim of the
-- arena would otherwise push the camera in there.
local RIM = 14
local function inside(place: any, eye: Vector3): Vector3
	local mid: Vector3 = place.at.Position
	local flat = Vector3.new(eye.X - mid.X, 0, eye.Z - mid.Z)
	local far = place.radius - RIM
	if flat.Magnitude > far then
		flat = flat.Unit * far
	end
	return Vector3.new(mid.X + flat.X, math.clamp(eye.Y, mid.Y + 0.7, mid.Y + place.height - 5), mid.Z + flat.Z)
end

-- ───────────── the beast ─────────────
local function form(show: Show, at: CFrame?, scale: number, clock: number)
	local info = show.info
	local rig = show.beast
	if not at then
		if rig then
			rig:show(false)
		end
		Rigs.spectacle(nil)
		return
	end
	if show.depth.camera then -- every head turns to it
		Rigs.spectacle(at.Position + Vector3.new(0, 1.6 * scale, 0))
	end
	if not rig then
		rig = Rigs.spawn("Beasts", info.beast, { at = at, detail = 3, tier = info.bond, big = true, scale = scale, colour = 1, clip = "idle" })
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
	if show.view then
		Painter.steady = false
		return
	end
	if show.beast then
		(show.beast :: any):Destroy()
		show.beast = nil
	end
	Rigs.spectacle(nil)
	local small = show.info.rig
	if small and show.away then
		call(small, "show", small, true)
		call(small, "play", small, "appear")
	end
	if show.place then
		leaveRealm(show)
	end
	show.layer:clear()
end

-- ───────────── every frame, after Roblox and before anything is drawn ─────────────
local OPEN = { { 0, "ultimate.open" }, { Kit.Cutscene.Stop, "ultimate.eye" }, { Kit.Cutscene.Dive, "ultimate.dive" } } :: { { any } }

local function look(show: Show, view: any, camera: Camera, heat: number)
	local own = usual or camera.CFrame
	local k = 0
	if show.back then
		k = Ease.smooth(math.min(1, (show.back :: number) / RETURN))
	end
	local eye: Vector3 = view.eye
	local place = show.place
	if place and view.clock then
		eye = eye:Lerp(inside(place, eye), place.open)
	end
	local now = os.clock()
	local cf = CFrame.lookAt(eye, view.look) * CFrame.Angles(0, 0, math.rad(view.roll + 0.5 * heat * math.sin(now * 31)))
	if k > 0 and (show.cut or (own.Position - eye).Magnitude > 150) then
		k = if k > 0.4 then 1 else 0 -- the player was taken to another place meanwhile, or a giant stands in the way: cut, do not fly through it
	end
	camera.CFrame = if k > 0 then cf:Lerp(own, k) else cf
	camera.FieldOfView = view.fov + (lens - view.fov) * k + 1.3 * heat * math.sin(now * 23)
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

-- a scene that is only a camera
local function plain(show: Show, dt: number, camera: Camera, heat: number)
	if show.back then
		show.back += dt
	elseif show.t > show.hold - RETURN then
		show.back = 0
	end
	local ok, view = pcall(show.view :: any, show.t)
	if ok then
		look(show, view, camera, heat)
	else
		warn(`[Blank Page Nights] camera of a scene: {view}`)
		show.back = RETURN
	end
end

local function step(dt: number)
	local camera = Workspace.CurrentCamera
	local pass = Painter.pass(dt)
	local heat = washing(pass)
	if #shows == 0 or not camera then
		usual = nil -- or the next scene would begin by turning the player's view to where it was in this one
		return
	end
	usual = camera.CFrame
	for i = #shows, 1, -1 do
		local show = shows[i]
		show.t += pass
		if show.view then
			plain(show, dt, camera, heat)
			if show.back and show.back >= RETURN then
				table.remove(shows, i)
				finish(show)
			end
			continue
		end
		local t, line = show.t, show.line
		local ok, view = pcall(Kit.Cutscene.view, line, t)
		if not ok then
			warn(`[Blank Page Nights] scene of {show.c.attack.id}: {view}`)
			table.remove(shows, i)
			finish(show)
			continue
		end
		local v: any = view
		local layer = show.layer
		layer:open()
		show.d.low, show.d.eye = layer.low, camera.CFrame
		if show.info.beast and show.entry.scene.beast then
			if v.clock and v.beast and not show.away then -- the small one at the player's side is the big one now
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
			look(show, v, camera, heat)
			if t < line.opening then
				pcall(Kit.Cutscene.opening, show.d, t, show.book, line.side, line.opening)
			end
			local fine, why = pcall(realm, show, t, v.clock)
			if not fine then
				warn(`[Blank Page Nights] world of {show.c.attack.id}: {why}`)
				leaveRealm(show)
			end
			local cue = OPEN[show.cue]
			if cue and line.opening > 0 and t >= cue[1] * line.opening / Kit.Cutscene.Opening then
				show.cue += 1
				call(Sound, "play", cue[2], {})
			end
			if show.back and show.back >= RETURN then
				show.camera = false
				if show.place then
					leaveRealm(show)
				end
				closeCurtain()
			end
		elseif not show.depth.camera and show.info.beast then
			Kit.Cutscene.spark(show.d, t, show.book)
		end
		layer:close()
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
-- info.hold: when the camera must be back. Leave it out and Kit.Depth decides.
function Stage.ultimate(c: any, info: any): boolean
	local id: string = c.attack.fx or c.attack.id
	local entry = if Fx then Fx.entry(id) else nil
	local scene = if entry then entry.scene else nil
	if not scene or not (scene.camera or scene.beast) then
		return false
	end
	local depth = Kit.Depth.of(c.attack.id, c.short)
	local camera = c.mine == true and depth.camera and scene.camera ~= nil and not held and gui ~= nil
	local beast = string.find(c.attack.id, "%.ultimate$") ~= nil
	local ours = table.clone(info)
	if not beast then
		ours.beast, ours.rig = nil, nil
	end
	side = -side
	local line = Kit.Cutscene.new(entry, c, if camera and beast then depth.open else 0, side)
	local layer = Painter.layer()
	local book = setmetatable({}, {
		__index = function(_, key)
			if key == "from" and info.bookRig then
				return info.bookRig:socket("Pages")
			end
			return c[key]
		end,
	})
	if info.bookRig then
		rawset(c, "pages", function(): Vector3 -- where the book floats, for the camera
			return info.bookRig:socket("Pages").Position
		end)
	end
	local show: Show = {
		c = c, book = book, info = ours, entry = entry, line = line, depth = depth, t = 0, camera = camera, hold = info.hold or depth.hold, back = nil, left = false,
		cut = scene.cut, beast = nil, began = false, away = false, layer = layer, d = layer:draw(), cue = 1, realm = scene.realm, place = nil, rolls = 0, things = {},
	}
	Fx.play(id, c, line)
	table.insert(shows, show)
	if camera then
		held = show
		local character = me.Character
		local body = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if body and body:IsA("BasePart") then -- the camera is set for somebody who looks at the enemy
			body.CFrame = c.root.Rotation + body.CFrame.Position
		end
		if show.realm and not Painter.low then
			show.place = placeFor(c)
			gather(show)
		end
		local view = Workspace.CurrentCamera
		lens = if view then view.FieldOfView else 70
		if beast and info.bookRig then
			call(info.bookRig, "play", info.bookRig, "open", { hit = 0.14 })
		end
		local own = Content.beast[ours.beast or ""]
		openCurtain(c.attack.name or "", if own and line.opening > 0 then own.name else "", c.color.light, show.hold)
	end
	return true
end

export type Scene = { length: number, view: (number) -> any, title: string?, under: string?, color: Color3? }
-- A short scene that is only a camera, for something that happens in the world by itself, such as a devil that changes.
-- view(t) returns eye, look, fov, roll, dim, tint, tintPower, flash, name and nameAlpha. It gives back a function that ends
-- the scene early, or nothing if the camera is busy.
function Stage.scene(o: Scene): (() -> ())?
	if held or not gui then
		return nil
	end
	local show: any = { view = o.view, hold = o.length, t = 0, camera = true, back = nil, left = false, cut = true }
	table.insert(shows, show)
	held = show
	Painter.steady = true
	local view = Workspace.CurrentCamera
	lens = if view then view.FieldOfView else 70
	openCurtain(o.title or "", o.under or "", o.color or C.goldPale, o.length)
	return function()
		if held == show and not show.back then
			show.back, show.left = 0, true
		end
	end
end

-- Is the camera ours right now?
function Stage.busy(): boolean
	return held ~= nil
end

-- Gives the camera back early. The attack goes on in the world.
function Stage.release()
	local show = held
	if show and not show.back then
		show.back, show.left = 0, true
	end
end

-- The circle of the real place that is painted over right now, for films and tests.
function Stage.blot(): (Vector3?, number)
	local show = held
	if show and show.place then
		return Kit.Realm.blot(show.place, show.place.open)
	end
	return nil, 0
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
