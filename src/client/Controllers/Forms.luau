--!strict
-- A devil has two bodies: the Kid that floats behind its player in peace and the Adult that fights. The server says which
-- one it is (attribute Form on the Player, see server/Systems/Forms), every phone plays the change by itself, drawn by
-- Kit/Change. Pose and everybody else get one stand-in that answers like a rig and need not know about any of it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared.Content)
local Kit = require(Shared.Kit)
local ChangeModule = require(Shared.Kit.Change)
local SheetModule = require(Shared.Kit.Sheet)
local Sounds = require(Shared.Content.Sounds)
local Try = require(Shared.Util.Try)
local Painter = require(script.Parent.Painter)
local Rigs = require(script.Parent.Rigs)
local Stage = require(script.Parent.Stage)

type Cast = ChangeModule.Cast
type Style = ChangeModule.Style
-- a change on its way. The bodies are ready at Times.stand or Times.back, the marks on the ground live longer
type Turn = { up: boolean, t: number, cast: Cast, curled: boolean, shut: boolean, out: boolean, said: number, stop: (() -> ())? }
-- what a devil may add to its own change: Fx/Devils/<id>.luau returns { change = fn(d, t, c), back = fn(d, t, c) }
type Own = { change: ((any, number, any) -> ())?, back: ((any, number, any) -> ())?, whole: boolean? } -- whole: it draws all of it, nothing of Kit/Change

local Ease = Kit.Ease
local Change = Kit.Change
local T = Change.Times
local me = Players.LocalPlayer
local UP = Vector3.new(0, 1, 0)
local SHOULDER = Vector3.new(3.6, 0, 2.4) -- the Kid hangs behind the right shoulder; the book floats on the left
local HIGH = 2.1 -- and this far above the ground
-- the Adult stands on the right of the picture, a little ahead. The other places are for when there is no room
local BESIDE = { Vector3.new(10, 0, -2), Vector3.new(-10, 0, -2), Vector3.new(8, 0, 8), Vector3.new(-8, 0, 8) }
local TURNS = { 24, 58, -24, 98, -58, 145, -98, -145 } -- where the camera of the scene may stand, in degrees beside its front, on the side without the player first
local CURL = 0.15 -- the Kid looks into the camera first, then it curls up
local JUMP = 80 -- studs at once: the player was taken to another place
local FAR = 170 -- further away nobody sees a change
local FEW = 4 -- so many devils of other players are drawn in full
-- what the pieces of the shell sound like
local NOISE = { rock = "any.dig", plate = "devil.plate", scale = "astaroth.coil", feather = "lilith.feathers", swarm = "beelzebub.swarm" }

local Forms = {}
local Two = {}
Two.__index = Two

export type Two = typeof(setmetatable({} :: {
	player: Player, id: string, kind: string, mine: boolean, tier: number, colour: number,
	kid: any, adult: any, form: string, turn: Turn?, cooling: { Turn }, wait: number, -- wait: before it changes back
	at: CFrame, was: CFrame, foot: Vector3, kidAt: CFrame, still: number, stood: number, clock: number, slide: number, from: CFrame,
	scale: number, height: number, radius: number, side: Vector3, yaw: number, turning: boolean,
	mutter: number, hum: number, trick: number, -- seconds until its next word, until the sound of its fire runs out, until it shows its trick again
	shown: boolean, close: boolean, base: string, layer: Painter.Layer, d: any, drawn: boolean, alive: boolean, style: Style, own: Own,
}, Two))

local live: { Two } = {}
local lately = 0 -- how long the last picture took
local Sound: any, Screen: any, RunView: any, Presence: any = nil, nil, nil, nil
local loaded = false

local function load()
	if not loaded then
		loaded = true
		Sound, Screen = Try.load(script.Parent, "Sound"), Try.load(script.Parent, "Screen")
		local fx = script.Parent.Parent:FindFirstChild("Fx")
		Presence = fx and Try.load(fx, "Presence")
	end
end

-- ───────────── small helpers ─────────────
local function kids(): Instance?
	local looks = Shared:FindFirstChild("Looks")
	return looks and looks:FindFirstChild("Kids")
end

-- A beast with a model in Looks/Kids has two bodies.
function Forms.has(id: string): boolean
	local folder = kids()
	return folder ~= nil and id ~= "" and folder:FindFirstChild(id) ~= nil
end

local function colorOf(sheet: any, value: any, other: Color3): Color3
	if typeof(value) == "Color3" then
		return value
	elseif type(value) == "string" then
		local ok, color = pcall(function(): Color3
			return if #value == 6 then Color3.fromHex(value) else SheetModule.color(sheet, value)
		end)
		return if ok then color else other
	end
	return other
end

-- how this devil changes: the Kid's sheet says it in info.change, its element fills the gaps
local function styleOf(id: string, sheet: any): Style
	local says: any = sheet.info.change or {}
	local beast = Content.beast[id]
	local element: any = beast and Content.element[beast.element]
	local glow = colorOf(sheet, says.glow, if element then element.glow else Color3.fromHex("FF5A2A"))
	return {
		shell = says.shell or "rock", glow = glow, dark = colorOf(sheet, says.dark, Color3.fromHex("15111A")),
		hot = colorOf(sheet, says.hot, glow:Lerp(Color3.new(1, 1, 1), 0.55)), title = says.title, still = says.still,
	}
end

local function rootOf(player: Player): CFrame?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root.CFrame else nil
end

local function yawOf(look: Vector3): number
	return math.atan2(-look.X, -look.Z)
end

local sight = RaycastParams.new()
local function cast(from: Vector3, way: Vector3): RaycastResult?
	local hide: { Instance } = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(hide, player.Character)
		end
	end
	sight.FilterType = Enum.RaycastFilterType.Exclude
	sight.FilterDescendantsInstances = hide
	return Workspace:Raycast(from, way, sight)
end

local function floorAt(at: Vector3): number
	local hit = cast(at + UP * 3, UP * -14)
	return if hit then hit.Position.Y else at.Y
end

local function say(name: string, at: any, more: any?)
	if Sound then
		local o = more or {}
		o.at = at
		Sound.play(name, o)
	end
end

-- The ten devils have a sound of their own for the change, run up to the burst and shut at 1.0. The others share one.
local function voice(self: Two, word: string, usual: string): string
	local own = `{self.id}.{word}`
	return if Sounds.list[own] then own else usual
end

local function wanted(self: Two): string
	return if self.player:GetAttribute("Form") == "adult" then "adult" else "kid"
end

-- ───────────── the two bodies ─────────────
local function detailOf(self: Two): number
	return if self.mine then 3 elseif #live <= FEW then 2 else 1
end

local function kidOf(self: Two): any
	if not self.kid then
		local small = Rigs.sheet("Kids", self.id, self.tier).info.size -- one that is drawn larger than it is
		local rig = Rigs.spawn("Kids", self.id, { at = self.kidAt, detail = detailOf(self), colour = 1, tier = self.tier, scale = small, clip = self.base })
		self.kid = rig
	end
	return self.kid
end

local function adultOf(self: Two): any
	if not self.adult then
		self.adult = Rigs.spawn("Beasts", self.id, { at = self.at, detail = math.min(detailOf(self), 2), colour = 1, tier = self.tier, scale = self.scale, clip = self.base })
	end
	return self.adult
end

-- the body that is there now
local function body(self: Two): any
	local turn = self.turn
	local adult = if turn then turn.up == turn.out else self.form == "adult"
	return if adult then adultOf(self) else kidOf(self)
end

-- Shows the right one of the two. Our own second body waits out of sight, so that a change never has to build it first.
local function dress(self: Two)
	local turn = self.turn
	local on = self.shown and not self.close
	local kid = on and (if turn then (if turn.up then not turn.shut else turn.out) else self.form == "kid")
	local adult = on and (if turn then (if turn.up then turn.out else not turn.out) else self.form == "adult")
	if kid or self.kid then
		kidOf(self):show(kid)
	end
	if adult or self.adult then
		adultOf(self):show(adult)
	end
end

local function spare(self: Two) -- other people's second body goes back into the stock
	if self.mine then
		return
	end
	if self.form == "adult" and self.kid then
		self.kid:Destroy()
		self.kid = nil
	elseif self.form == "kid" and self.adult then
		self.adult:Destroy()
		self.adult = nil
	end
end

-- ───────────── the change ─────────────
-- The way out of a scene that no longer fits: everything stands as if it was long over.
local function settle(self: Two, form: string)
	local turn = self.turn
	if turn and turn.stop then
		turn.stop()
	end
	self.turn, self.form, self.slide, self.wait = nil, form, 1, 0
	table.clear(self.cooling)
	if form == "kid" then
		self.kidAt = self.at * CFrame.new(0, HIGH, 0)
	end
	dress(self)
	spare(self)
end

local function castFor(self: Two, root: CFrame): Cast
	local calm, low = Screen ~= nil and Screen.calm(), Painter.low
	local kid = Rigs.sheet("Kids", self.id, self.tier)
	return {
		root = root, from = self.kidAt, tall = self.height, kid = kid.height * (kid.info.size or 1), seed = math.random(1, 60),
		mine = self.mine, calm = calm, low = low or not self.mine and #live > FEW, turn = TURNS[1], reach = 1, style = self.style, tone = Change.tone(self.style),
	}
end

-- where there is room for a giant beside the player
local function placeFor(self: Two): CFrame
	local root = rootOf(self.player) or self.at + UP * 3
	local yaw = if self.mine then self.yaw else yawOf(root.LookVector)
	local frame = CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0)
	self.side = BESIDE[1]
	for _, side in BESIDE do
		if not cast(root.Position + UP, frame:VectorToWorldSpace(side)) then
			self.side = side
			break
		end
	end
	local spot = frame * self.side
	return CFrame.new(spot.X, floorAt(Vector3.new(spot.X, root.Position.Y - 3, spot.Z)), spot.Z) * CFrame.Angles(0, yawOf(root.LookVector), 0)
end

-- the camera looks from where nothing is in the way
local function aim(c: Cast, side: number)
	local best, from = 0, Change.heart(c)
	for _, one in TURNS do
		local turn = -side * one
		c.turn = turn
		local eye = Change.view(T.stand, c).eye
		local way = eye - from
		local hit = cast(from, way)
		local free = if hit then (hit.Position - from).Magnitude / math.max(way.Magnitude, 0.1) else 1
		if free > best + 0.02 then
			best, c.reach = free, turn
		end
		if free >= 0.99 then
			break
		end
	end
	c.turn = c.reach
	c.reach = math.clamp(best * 0.92, 0.5, 1)
	if best >= 0.99 then
		c.reach = 1
	end
end

local function begin(self: Two, form: string, eye: CFrame)
	local up = form == "adult"
	if not self.shown or (self.at.Position - eye.Position).Magnitude > FAR then
		settle(self, form)
		return
	end
	if self.mine then
		self.yaw = yawOf(eye.LookVector)
	end
	local c = castFor(self, if up then placeFor(self) else self.at)
	local turn: Turn = { up = up, t = 0, cast = c, curled = false, shut = false, out = false, said = 0, stop = nil }
	self.turn = turn
	table.insert(self.cooling, turn)
	adultOf(self)
	if up then
		say(voice(self, "transform", "devil.turn"), self.kidAt.Position, { pitch = 1.28 }) -- ends exactly at the burst
		-- the camera goes along once, not every time the player farms by himself
		if self.mine and not (RunView and RunView.auto) then
			aim(c, math.sign(self.side.X))
			local beast = Content.beast[self.id]
			turn.stop = Stage.scene({
				length = T.stand, title = if beast then beast.name else "", under = self.style.title or "Devil", color = self.style.hot,
				view = function(): any -- the camera is set before the bodies move, so it looks one picture ahead
					return Change.view(math.min(turn.t + lately, T.stand), c)
				end,
			})
		end
	else
		adultOf(self):play("fold")
		say("devil.back", Change.heart(c), { pitch = 1.5 })
	end
	dress(self)
end

local function goUp(self: Two, turn: Turn)
	local c = turn.cast
	if not turn.curled and turn.t >= CURL then
		turn.curled = true
		kidOf(self):play("turn")
	end
	if turn.t < T.shut then
		self.kidAt = Change.kid(turn.t, c)
		kidOf(self):move(self.kidAt)
	elseif not turn.shut then
		turn.shut = true
		dress(self)
	end
	if turn.said == 0 and turn.t >= 0.1 then
		turn.said = 1
		say(NOISE[c.style.shell] or NOISE.rock, Change.heart(c), { volume = 0.6 })
	elseif turn.said == 1 and turn.t >= 1.8 then
		turn.said = 2
		say(`{self.id}.roar`, c.root.Position + UP * c.tall * 0.8)
	end
	if turn.t >= T.burst and not turn.out then
		turn.out = true
		local adult = adultOf(self)
		adult:move(c.root)
		adult:play("rise")
		dress(self)
		say(voice(self, "risen", "devil.risen"), Change.heart(c))
		if self.mine then
			if Sound then
				Sound.duck(2.2)
			end
			if Screen then
				Screen.shake(0.8)
				Screen.buzz(0.8)
			end
		end
	end
	if turn.t >= T.stand then
		self.turn, self.form, self.from, self.slide, self.stood = nil, "adult", c.root, 0, 0
		dress(self)
		spare(self)
	end
end

local function goDown(self: Two, turn: Turn)
	local c = turn.cast
	if not turn.out then
		adultOf(self):move(c.root)
	end
	if turn.t >= T.pop and not turn.out then
		turn.out = true
		self.kidAt = CFrame.new(Change.heart(c) - UP * c.kid * 0.5) * c.root.Rotation
		local kid = kidOf(self)
		kid:move(self.kidAt)
		kid:play("back")
		dress(self)
	end
	if turn.t >= T.back then
		self.turn, self.form = nil, "kid"
		dress(self)
		spare(self)
	end
end

-- ───────────── every frame ─────────────
-- The Kid never stands still in the air. When its player does, it turns round and looks at whoever looks at it.
local function hover(self: Two, dt: number, eye: CFrame)
	local now = self.clock
	local frame = self.at * CFrame.new(0.28 * math.sin(now * 0.9), HIGH + 0.24 * math.sin(now * 1.7) + 0.12 * math.sin(now * 0.63), 0.22 * math.cos(now * 0.71))
	if self.still > 1.1 then
		local to: Vector3? = eye.Position
		if not self.mine then
			local root = rootOf(self.player)
			to = root and root.Position
		end
		local way = if to then to - frame.Position else frame.LookVector
		if Vector3.new(way.X, 0, way.Z).Magnitude > 0.5 then
			frame = CFrame.new(frame.Position) * CFrame.Angles(0, yawOf(way) + 0.22 * math.sin(now * 0.5), 0)
		end
	end
	local quick = 1 - math.exp(-(if self.still > 1.1 then 4 else 9) * dt)
	self.kidAt = self.kidAt:Lerp(frame, quick)
	kidOf(self):move(self.kidAt)
	-- one that knows a trick shows it when it is summoned, and now and then while its player stands
	self.trick -= dt
	if self.trick <= 0 and self.shown and self.still > 0.4 and self.kid:has("trick") then
		self.trick = 14 + 10 * math.random()
		self.kid:play("trick")
	end
	-- it mutters to its own player now and then, and its fire is never quite silent
	if self.mine and self.shown then
		self.mutter -= dt
		if self.mutter <= 0 then
			self.mutter = 10 + 10 * math.random()
			say(`{self.id}.kid`, self.kidAt.Position)
		end
		self.hum -= dt
		if self.hum <= 0 then
			self.hum = 30
			say(`{self.id}.aura`, function(): Vector3 -- a devil without a hum of its own gets the one they all share
				return self.kidAt.Position
			end, { seconds = 30 })
		end
	end
end

local function stand(self: Two, dt: number, eye: CFrame)
	local at = self.at
	if self.slide < 1 then -- from where it burst out to where it walks now
		self.slide = math.min(1, self.slide + dt / 0.5)
		at = self.from:Lerp(at, Ease.smooth(self.slide))
	end
	adultOf(self):move(at)
	if self.mine then
		self.stood += dt
		if Presence and self.shown then -- the light goes down when our own devil has risen, and stays a little lower as long as it stands
			Presence.hold(self.style.glow, 0.3 + 0.35 * math.exp(-self.stood / 1.4))
		end
		-- it goes round with the camera, but does not trip over every small look aside
		local gap = (yawOf(eye.LookVector) - self.yaw + math.pi) % (2 * math.pi) - math.pi
		if math.abs(gap) > 0.7 then
			self.turning = true
		elseif math.abs(gap) < 0.08 then
			self.turning = false
		end
		if self.turning then
			self.yaw += gap * (1 - math.exp(-4 * dt))
		end
	end
	-- somebody else's giant gets out of the lens
	local flat = eye.Position - at.Position
	local close = not self.mine and Vector3.new(flat.X, 0, flat.Z).Magnitude < self.radius + 2 and flat.Y < self.height + 2
	if close ~= self.close then
		self.close = close
		dress(self)
	end
end

local function paint(self: Two, eye: CFrame, dt: number)
	local list = self.cooling
	if #list == 0 then
		if self.drawn then
			self.drawn = false
			self.layer:clear()
		end
		return
	end
	local layer, d = self.layer, self.d
	layer:open()
	self.drawn = true
	for i = #list, 1, -1 do
		local turn = list[i]
		local c, own = turn.cast, self.own
		d.eye, d.low = eye, c.low or layer.low
		if turn.up then
			if not own.whole then
				Change.draw(d, turn.t, c)
			end
			if own.change then
				own.change(d, turn.t, c)
			end
		else
			if not own.whole then
				Change.undo(d, turn.t, c)
			end
			if own.back then
				own.back(d, turn.t, c)
			end
		end
		if turn.t >= (if turn.up then T.cool else T.back) then
			table.remove(list, i)
		end
	end
	layer:close()
end

local function frame(self: Two, dt: number, eye: CFrame)
	self.clock += dt
	local gone = (self.at.Position - self.was.Position).Magnitude
	self.was = self.at
	local root = rootOf(self.player) -- its player, not itself: it also moves when the camera turns
	local foot = if root then root.Position else self.at.Position
	self.still = if (foot - self.foot).Magnitude > 1.5 * dt then 0 else self.still + dt
	self.foot = foot
	local want = wanted(self)
	local turn = self.turn
	if gone > JUMP then
		if turn and not turn.up or not turn and self.form == "adult" and want == "kid" then
			-- home again: it arrives as the Adult and changes back here, where the others can see it
			settle(self, "adult")
			self.wait = 0.35
			want = "adult"
		else
			settle(self, want)
		end
		turn = nil
	end
	if turn and turn.up and not turn.out and want == "kid" then
		-- called off before it was out: the shell opens again and the Kid falls out of it
		if turn.stop then
			turn.stop()
		end
		self.cooling = {}
		local back: Turn = { up = false, t = if turn.t > 0.45 then T.fold else T.back, cast = turn.cast, curled = true, shut = false, out = false, said = 0, stop = nil }
		self.turn, turn = back, back
		table.insert(self.cooling, back)
		if self.adult then
			self.adult:show(false)
		end
	end
	if self.wait > 0 then
		self.wait -= dt
	elseif not turn and want ~= self.form then
		begin(self, want, eye)
	end
	for _, one in self.cooling do
		one.t += dt
	end
	turn = self.turn
	if turn then
		if turn.up then
			goUp(self, turn)
		else
			goDown(self, turn)
		end
	elseif self.form == "adult" then
		stand(self, dt, eye)
	else
		hover(self, dt, eye)
	end
	paint(self, eye, dt)
end

local broken: { [string]: boolean } = {}
local function step(dt: number, eye: CFrame)
	lately = dt
	for i = #live, 1, -1 do
		local self = live[i]
		local ok, why = pcall(frame, self, dt, eye)
		if not ok then -- one bad devil must not stop the others, and must not stay half changed
			if not broken[self.id] then
				broken[self.id] = true
				warn(`[Blank Page Nights] change of {self.id}: {why}`)
			end
			self.own = {}
			pcall(settle, self, wanted(self))
		end
	end
end

-- ───────────── what others call, the same as on a rig ─────────────
-- Where it wants to be beside its player: x to the right, z behind. Pose walks it there.
function Two.spot(self: Two): Vector3
	local turn = self.turn
	local root = if self.mine then rootOf(self.player) else nil
	if turn and turn.up or not turn and self.form == "adult" then
		if root then -- ours keeps to one side of the picture, so it never stands in front of the camera
			return root.Rotation:Inverse() * (CFrame.Angles(0, self.yaw, 0) * self.side)
		end
		return self.side
	end
	local camera = Workspace.CurrentCamera
	if root and camera then -- the closer the camera, the less there is room behind the shoulder
		local far = (camera.CFrame.Position - root.Position).Magnitude
		return Vector3.new(SHOULDER.X, 0, math.clamp((far - 4) * 0.45, -0.5, SHOULDER.Z))
	end
	return SHOULDER
end

-- on the ground, turned the way it goes
function Two.move(self: Two, at: CFrame)
	self.at = at
end

function Two.play(self: Two, clip: string, o: any?): boolean
	local sheet = Rigs.sheet("Beasts", self.id, self.tier)
	local info = sheet.clips[clip]
	if clip == "idle" or clip == "walk" or info and info.loop then
		self.base = if clip == "idle" then "idle" else "walk"
		if self.kid then
			self.kid:play(self.base)
		end
		if self.adult then
			self.adult:play(clip)
		end
		return true
	end
	local turn = self.turn
	if self.form == "adult" and not turn then
		return adultOf(self):play(clip, o)
	elseif not turn and self.kid and self.kid:has(clip) then
		return self.kid:play(clip, o)
	end
	return false -- it changes, or it is a Kid that has never learned this
end

function Two.stop(self: Two, clip: string, fade: number?)
	body(self):stop(clip, fade)
end

function Two.has(self: Two, clip: string): boolean
	return Rigs.sheet("Beasts", self.id, self.tier).clips[clip] ~= nil
end

function Two.bone(self: Two, name: string): CFrame
	return body(self):bone(name)
end

function Two.socket(self: Two, name: string?): CFrame
	return body(self):socket(name)
end

function Two.colour(self: Two, amount: number)
	self.colour = amount
	if self.kid then
		self.kid:colour(amount)
	end
	if self.adult then
		self.adult:colour(amount)
	end
end

function Two.flash(self: Two, color: Color3?)
	body(self):flash(color)
end

function Two.shove(self: Two, dir: Vector3, power: number?)
	body(self):shove(dir, power)
end

function Two.freeze(self: Two, seconds: number, shake: number?)
	body(self):freeze(seconds, shake)
end

function Two.launch(self: Two, dir: Vector3, height: number, time: number, rest: number?, flips: number?)
	body(self):launch(dir, height, time, rest, flips)
end

function Two.watch(self: Two, at: any)
	body(self):watch(at)
end

function Two.mood(self: Two, face: string?)
	body(self):mood(face)
end

-- While it trains or fills the whole scene of its ultimate, the one beside the player is away.
function Two.show(self: Two, on: boolean)
	if self.shown ~= on then
		self.shown = on
		if self.turn then
			settle(self, wanted(self))
		else
			dress(self)
		end
	end
end

-- Only the Adult grows with the powers of its player.
function Two.resize(self: Two, scale: number)
	local adult = adultOf(self)
	adult:resize(scale)
	self.scale, self.height, self.radius = scale, adult.height, adult.radius
end

function Two.Destroy(self: Two)
	if not self.alive then
		return
	end
	self.alive = false
	local i = table.find(live, self)
	if i then
		table.remove(live, i)
	end
	local turn = self.turn
	if turn and turn.stop then
		turn.stop()
	end
	self.layer:clear()
	for _, rig in { self.kid or false, self.adult or false } :: { any } do
		if rig then
			rig:Destroy()
		end
	end
	self.kid, self.adult, self.turn = nil, nil, nil
end

-- The stand-in for one player's devil. options as for Rigs.spawn. It starts in the form the server says, without a scene.
function Forms.rig(player: Player, id: string, options: any): Two
	load()
	RunView = RunView or Try.load(script.Parent, "RunView")
	local o = options or {}
	local tier: number = o.tier or 0
	local sheet = Rigs.sheet("Beasts", id, tier)
	local at: CFrame = o.at or CFrame.new()
	local scale: number = o.scale or 1
	local layer = Painter.layer()
	local camera = Workspace.CurrentCamera
	local folder = script.Parent.Parent:FindFirstChild("Fx")
	local self: Two = setmetatable({
		player = player, id = id, kind = "Beasts", mine = player == me, tier = tier, colour = o.colour or 1,
		kid = nil, adult = nil, form = "kid", turn = nil, cooling = {}, wait = 0,
		at = at, was = at, foot = at.Position, kidAt = at * CFrame.new(0, HIGH, 0), still = 0, stood = 9, clock = math.random() * 50, slide = 1, from = at,
		scale = scale, height = sheet.height * scale, radius = sheet.radius * scale, side = BESIDE[1], yaw = if camera then yawOf(camera.CFrame.LookVector) else 0, turning = false,
		mutter = 6, hum = 1, trick = 0.5, shown = true, close = false, base = "idle", layer = layer, d = layer:draw(), drawn = false, alive = true,
		style = styleOf(id, Rigs.sheet("Kids", id, tier)), own = Try.load(folder and folder:FindFirstChild("Devils"), id) or {},
	}, Two) :: any
	self.form = wanted(self)
	table.insert(live, self)
	if self.mine then -- both are built now, before anything happens
		kidOf(self)
		adultOf(self)
	end
	dress(self)
	return self
end

-- For tests: how many there are and how many are changing.
function Forms.count(): (number, number)
	local changing = 0
	for _, one in live do
		if one.turn then
			changing += 1
		end
	end
	return #live, changing
end

Painter.each(0, step)

return Forms
