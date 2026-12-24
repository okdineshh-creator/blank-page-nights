--!strict
-- Works out where every bone is at a moment. No parts here, so tools can use it too.
local Cloth = require(script.Parent.Cloth)
local Ease = require(script.Parent.Ease)
local SheetModule = require(script.Parent.Sheet)

type Sheet = SheetModule.Sheet
type Clip = SheetModule.Clip

local Pose = {}
Pose.__index = Pose

type Track = {
	clip: Clip, time: number, speed: number, weight: number, target: number, fade: number, done: boolean,
	real: number, want: number?, power: number, mirror: boolean,
}
type SwayState = { ax: number, az: number, vx: number, vz: number, last: Vector3?, velocity: Vector3 }

type Air = { t: number, time: number, height: number, from: number, tilt: number, turn: number, rest: number, x: number, z: number, landed: boolean, stay: boolean }
type Slash = { a: Vector3, b: Vector3, at: number, heat: number }
-- A body's own small habits. x y z: how far the head is turned, w: where it wants to be, v: how fast it goes there.
type Life = {
	seed: number, tempo: number, head: number?, neck: number?, chest: number?, much: number, hops: boolean,
	x: number, y: number, z: number, wx: number, wy: number, wz: number, vx: number, vy: number, vz: number,
	turn: number, turnAt: number, follow: boolean, hop: number, hopAt: number,
}

export type Pose = typeof(setmetatable(
	{} :: {
		sheet: Sheet,
		base: { Track }, -- idle, walk
		act: { Track }, -- attack, hurt and so on, on top
		world: { CFrame },
		chan: { { number } },
		sways: { SwayState },
		clock: number,
		root: CFrame,
		face: string,
		big: boolean, -- true for the beast's ultimate form
		mood: string?,
		blinkAt: number,
		shoveX: number,
		shoveZ: number,
		shoveVX: number,
		shoveVZ: number,
		onCue: ((string, any) -> ())?,
		still: number, -- hit-stop: seconds left in which time barely moves
		shake: number,
		beat: number,
		air: Air?, -- thrown into the air by a heavy hit
		height: number, -- how high it is right now
		lastRoot: Vector3?,
		drift: Vector3,
		leanX: number,
		leanZ: number,
		leanVX: number,
		leanVZ: number,
		slashes: { { Slash } },
		tips: { Vector3 },
		life: Life?,
		watching: Vector3?, -- a place in the world this body looks at
		held: { [number]: CFrame }?, -- bones that something else moves: a robe follows the limbs of an avatar
		cloths: { Cloth.State },
		wind: Vector3?, -- how the air moves here, for cloth. nil: the breeze of the whole place
		spring: { [string]: { number } }, -- memory for drives, see Pose.chase
	},
	Pose
))

function Pose.new(sheet: Sheet): Pose
	local chan, sways = {}, {}
	for i = 1, #sheet.names do
		chan[i] = { 0, 0, 0, 0, 0, 0 }
	end
	for i = 1, #sheet.sways do
		sways[i] = { ax = 0, az = 0, vx = 0, vz = 0, last = nil, velocity = Vector3.new() }
	end
	local cloths = {}
	for i, def in sheet.cloths do
		cloths[i] = Cloth.new(def)
	end
	return setmetatable({
		sheet = sheet, base = {}, act = {}, world = table.clone(sheet.rest), chan = chan, sways = sways,
		clock = 0, root = CFrame.new(), face = "open", big = false, mood = nil, blinkAt = 1.5,
		shoveX = 0, shoveZ = 0, shoveVX = 0, shoveVZ = 0, onCue = nil,
		still = 0, shake = 0, beat = 0, air = nil, height = 0, lastRoot = nil, drift = Vector3.new(),
		leanX = 0, leanZ = 0, leanVX = 0, leanVZ = 0, slashes = {}, tips = {}, life = nil, watching = nil,
		held = nil, cloths = cloths, wind = nil, spring = {},
	}, Pose) :: any
end

-- For drives: a number that runs after `want` like something on a spring, so that cloth swings on when the leg has stopped.
function Pose.chase(self: Pose, name: string, want: number, dt: number, stiff: number?, damp: number?): number
	local s = self.spring[name]
	if not s then
		s = { want, 0 }
		self.spring[name] = s
	end
	local h = math.min(dt, 1 / 20)
	s[2] += ((stiff or 220) * (want - s[1]) - (damp or 16) * s[2]) * h
	s[1] += s[2] * h
	return s[1]
end

-- A sudden push on a spring of chase: a spell throws wings open.
function Pose.kick(self: Pose, name: string, push: number)
	local s = self.spring[name]
	if s then
		s[2] += push
	end
end

-- A push of air against every cloth on this body: a spell going off, a landing, a blow. In the world, studs a second.
function Pose.blow(self: Pose, push: Vector3)
	for _, state in self.cloths do
		state.gust += push
	end
end

-- layer: nothing = base for looping clips, act for the rest
-- hit: seconds until the blow really lands. The clip winds up, holds, and then strikes at full speed exactly then.
-- power: 1 as drawn, 1.5 a bigger swing. mirror: the same move from the other side, so a combo never repeats itself.
function Pose.play(self: Pose, name: string, o: { speed: number?, fade: number?, base: boolean?, from: number?, hit: number?, power: number?, mirror: boolean? }?): boolean
	local clip = self.sheet.clips[name]
	if not clip then
		return false
	end
	local opts = (o or {}) :: any
	local list = if opts.base or (opts.base == nil and clip.loop) then self.base else self.act
	local top = list[#list]
	if top and top.clip == clip and clip.loop then
		top.speed = opts.speed or 1
		top.target = 1
		return true
	end
	for _, track in list do
		track.target = 0
		track.fade = opts.fade or clip.fade
	end
	local from, speed = opts.from or 0, opts.speed or 1
	local life = self.life
	if life and clip.loop and not opts.from then -- nobody marches or breathes in step with the one next to him
		from = Ease.rand(life.seed * 7.3 + #self.act) * clip.length
		speed *= if name == "idle" then life.tempo else 1
	end
	table.insert(list, {
		clip = clip, time = from, speed = speed, weight = 0, target = 1, fade = opts.fade or clip.fade, done = false,
		real = from, want = if clip.hit then opts.hit else nil, power = opts.power or 1, mirror = opts.mirror == true,
	})
	if #list > 4 then
		table.remove(list, 1)
	end
	return true
end

function Pose.stop(self: Pose, name: string, fade: number?)
	for _, list in { self.base, self.act } do
		for _, track in list do
			if track.clip.name == name then
				track.target = 0
				track.fade = fade or 0.15
			end
		end
	end
end

function Pose.playing(self: Pose, name: string): boolean
	for _, list in { self.base, self.act } do
		for _, track in list do
			if track.clip.name == name and track.target == 1 then
				return true
			end
		end
	end
	return false
end

-- How far into a clip the model is, in seconds. nil when it is not playing. For auras that react to a move.
function Pose.time(self: Pose, name: string): number?
	for _, list in { self.act, self.base } do
		for i = #list, 1, -1 do
			if list[i].clip.name == name then
				return list[i].time
			end
		end
	end
	return nil
end

-- Should this shape be seen right now? full = colour has returned
function Pose.sees(self: Pose, s: SheetModule.Shape, full: boolean): boolean
	if s.face and not s.face[self.face] then
		return false
	end
	local on = s.on
	if on == nil then
		return true
	elseif on == "drained" then
		return not full
	elseif on == "full" then
		return full
	elseif on == "small" then
		return not self.big
	end
	return self.big
end

-- What an aura gets to work with.
function Pose.context(self: Pose, ground: CFrame, power: number, low: boolean): any
	return {
		root = ground, power = power, low = low, face = self.face, big = self.big,
		bone = function(name: string)
			return self:bone(name)
		end,
		socket = function(name: string)
			return self:socket(name)
		end,
		clip = function(name: string)
			return self:time(name)
		end,
	}
end

-- Hit-stop. The model holds still for a moment, trembling by `shake` studs. 0.04 for a light blow, 0.12 for a huge one.
function Pose.freeze(self: Pose, seconds: number, shake: number?)
	self.still = math.max(self.still, seconds)
	self.shake = math.max(self.shake, shake or 0)
end

-- Throws the body into the air: up, over, down on its back, one bounce, and up again. dir is in the world.
-- A second blow in the air throws it again from where it is. rest = seconds it stays down.
function Pose.launch(self: Pose, dir: Vector3, height: number, time: number, rest: number?, flips: number?)
	local v = self.root:VectorToObjectSpace(Vector3.new(dir.X, 0, dir.Z))
	v = if v.Magnitude > 0.01 then v.Unit else Vector3.new(0, 0, 1)
	local old = self.air
	self.air = {
		t = 0, time = time, height = height, from = self.height, tilt = if old then old.turn % 360 else 0, turn = 0,
		rest = rest or 0.25, x = v.X, z = v.Z, landed = false, stay = false,
	}
	local air = self.air :: Air
	air.turn = 84 + 360 * (flips or 0)
	if air.tilt > air.turn then
		air.tilt -= 360
	end
end

-- Where a thrown body is: a turn about its middle and a height. Ends by itself.
local function fly(self: Pose, dt: number): CFrame
	local air = self.air
	if not air then
		self.height = 0
		return CFrame.new()
	end
	air.t += dt
	local tall = self.sheet.height
	local flat = math.min(tall * 0.24, math.max(self.sheet.radius * 0.6, 0.5)) -- how thick it is lying down
	local tilt, y = 0, 0
	local down = air.t - air.time
	if down < 0 then
		local x = air.t / air.time
		y = air.from * (1 - x) + 4 * air.height * x * (1 - x)
		tilt = air.tilt + (air.turn - air.tilt) * (1 - (1 - x) ^ 1.6)
	else
		if not air.landed then
			air.landed = true
			if self.onCue then
				self.onCue("land", air.height)
			end
		end
		tilt = 84
		local hop = down / 0.26
		if hop < 1 then
			y = air.height * 0.4 * hop * (1 - hop)
			tilt = 84 - 14 * math.sin(hop * math.pi)
		end
		local up = (down - air.rest) / 0.3
		if up > 0 and not air.stay then
			tilt = 84 * (1 - Ease.back(math.min(up, 1)))
			if up >= 1 then
				self.air = nil
				self.height = 0
				return CFrame.new()
			end
		end
	end
	self.height = y
	local lying = math.abs(math.cos(math.rad(tilt)))
	local middle = flat + (tall / 2 - flat) * lying
	return CFrame.new(0, y + middle, 0) * CFrame.fromAxisAngle(Vector3.new(air.z, 0, -air.x), math.rad(tilt)) * CFrame.new(0, -tall / 2, 0)
end

-- A knock: the whole body tips away and springs back. x and z are in the world.
function Pose.shove(self: Pose, x: number, z: number, power: number)
	local v = self.root:VectorToObjectSpace(Vector3.new(x, 0, z))
	self.shoveVX += v.X * power
	self.shoveVZ += v.Z * power
end

local function sample(keys: { any }, t: number, out: { number })
	local n = #keys
	local a, b = keys[1], keys[1]
	if t >= keys[n][1] then
		a, b = keys[n], keys[n]
	else
		for i = 2, n do
			if keys[i][1] > t then
				a, b = keys[i - 1], keys[i]
				break
			end
		end
	end
	if a == b or t <= a[1] then
		out[1], out[2], out[3], out[4], out[5], out[6] = a[2] or 0, a[3] or 0, a[4] or 0, a.x or 0, a.y or 0, a.z or 0
		return
	end
	local x = (Ease.By[b.e or "smooth"])((t - a[1]) / (b[1] - a[1]))
	out[1] = (a[2] or 0) + ((b[2] or 0) - (a[2] or 0)) * x
	out[2] = (a[3] or 0) + ((b[3] or 0) - (a[3] or 0)) * x
	out[3] = (a[4] or 0) + ((b[4] or 0) - (a[4] or 0)) * x
	out[4] = (a.x or 0) + ((b.x or 0) - (a.x or 0)) * x
	out[5] = (a.y or 0) + ((b.y or 0) - (a.y or 0)) * x
	out[6] = (a.z or 0) + ((b.z or 0) - (a.z or 0)) * x
end

local scratch, stance = { 0, 0, 0, 0, 0, 0 }, { 0, 0, 0, 0, 0, 0 }
local waveSum: { { number } } = {}

local FLIP = { 1, -1, -1, -1, 1, 1 } -- turning a move into its mirror picture

-- quiet: 0 to 1, an idle that has to hold its habits back because something else is going on
local function apply(self: Pose, track: Track, quiet: number)
	local clip, w, power = track.clip, track.weight, track.power
	if w <= 0.001 then
		return
	end
	local chan = self.chan
	for b in clip.touched do
		local row = waveSum[b]
		if not row then
			row = { 0, 0, 0, 0, 0, 0 }
			waveSum[b] = row
		end
		row[1], row[2], row[3], row[4], row[5], row[6] = 0, 0, 0, 0, 0, 0
	end
	for _, wave in clip.waves do
		local row = waveSum[wave.bone]
		row[wave.channel] += wave.amp * (1 - 0.55 * quiet) * math.sin((track.time / wave.period + wave.phase) * 2 * math.pi)
	end
	for b in clip.touched do
		local keys = clip.keys[b]
		if keys then
			sample(keys, track.time, scratch)
			if quiet > 0.01 then
				sample(keys, 0, stance)
				for i = 1, 6 do
					scratch[i] += (stance[i] - scratch[i]) * quiet
				end
			end
		else
			scratch[1], scratch[2], scratch[3], scratch[4], scratch[5], scratch[6] = 0, 0, 0, 0, 0, 0
		end
		local row = waveSum[b]
		if track.mirror then
			local c = chan[self.sheet.twin[b] or b]
			for i = 1, 6 do
				c[i] += ((scratch[i] + row[i]) * power * FLIP[i] - c[i]) * w
			end
		else
			local c = chan[b]
			for i = 1, 6 do
				c[i] += ((scratch[i] + row[i]) * power - c[i]) * w
			end
		end
	end
end

-- Real seconds since the start -> place in the clip, when the blow has to land at `want`.
-- The strike itself is never slowed down: all extra time goes into the wind-up, which rushes back and then holds.
local STRIKE = 0.13
local function warp(hit: number, want: number, real: number): number
	if real >= want then
		return hit + real - want
	elseif want <= hit then
		return real * hit / math.max(want, 0.01)
	end
	local strike = math.min(STRIKE, hit * 0.5)
	if real >= want - strike then
		return hit + real - want
	end
	return (hit - strike) * (1 - (1 - real / (want - strike)) ^ 2.4)
end

local function advance(self: Pose, list: { Track }, dt: number, isBase: boolean)
	for i = #list, 1, -1 do
		local track = list[i]
		local clip = track.clip
		local before = track.time
		track.real += dt * track.speed
		if track.want and clip.hit then
			track.time = warp(clip.hit, track.want, track.real)
			-- a long wind-up trembles more and more
			local left = track.want - track.real
			if left > 0 and track.want - clip.hit > 0.2 and track.target == 1 then
				self.shake = math.max(self.shake, 0.05 * (track.real / track.want) ^ 2)
			end
		else
			track.time += dt * track.speed
		end
		if clip.loop then
			if track.time >= clip.length then
				track.time %= clip.length
				before = -1
			end
		elseif track.time >= clip.length and not track.done then
			track.done = true
			if not clip.hold then
				track.target = 0
				track.fade = math.max(track.fade, 0.12)
			end
		end
		if self.onCue then
			for _, cue in clip.cues do
				if cue[1] > before and cue[1] <= track.time then
					self.onCue(cue[2], cue[3])
				end
			end
		end
		local step = if track.fade <= 0 then 1 else dt / track.fade
		track.weight = if track.target > track.weight then math.min(track.target, track.weight + step) else math.max(track.target, track.weight - step)
		if track.target == 0 and track.weight <= 0 then
			table.remove(list, i)
		end
	end
	if isBase and #list == 1 and list[1].target == 1 then
		list[1].weight = 1
	end
end

local function faceOf(self: Pose): string
	for i = #self.act, 1, -1 do
		local track = self.act[i]
		if track.target == 1 or not track.done then
			local face
			for _, f in track.clip.faces do
				if track.time >= f[1] then
					face = f[2]
				end
			end
			if face then
				return face
			end
		end
	end
	if self.mood then
		return self.mood
	end
	if self.sheet.info.blinks and self.clock > self.blinkAt then
		if self.clock > self.blinkAt + 0.12 then
			self.blinkAt = self.clock + 2 + Ease.rand(self.clock) * 3.5
		end
		return "blink"
	end
	return "open"
end

-- ───────────── life ─────────────
-- Nobody stands like a statue: each body has a pace of its own, turns its head, looks at whoever comes near, shifts its
-- weight and now and then hops on its toes. The tools leave this out, so their pictures stay the same.
-- seed: any number, another one for every body. hops: for light bodies on two feet
function Pose.live(self: Pose, seed: number, hops: boolean?)
	local index = self.sheet.index
	local much = self.sheet.info.gaze
	self.life = {
		seed = seed, tempo = 0.9 + 0.24 * Ease.rand(seed * 3.1), head = index.Head, neck = index.Neck, chest = index.Chest or index.Body,
		much = if much == nil then 1 else much, hops = hops == true, x = 0, y = 0, z = 0, wx = 0, wy = 0, wz = 0, vx = 0, vy = 0, vz = 0,
		turn = 0, turnAt = self.clock + 2 * Ease.rand(seed * 1.7), follow = false, hop = 9, hopAt = self.clock + 2 + 7 * Ease.rand(seed * 2.3),
	}
end

local function alive(self: Pose, root: CFrame, dt: number, calm: number)
	local l = self.life :: Life
	local chan, tall = self.chan, self.sheet.height
	local free = (1 - calm) * l.much
	if self.clock >= l.turnAt then -- time to look somewhere else
		l.turn += 1
		local s = l.seed * 13.7 + l.turn * 2.9
		local r = Ease.rand(s)
		l.follow = self.watching ~= nil and r < 0.7
		if l.follow then
			l.turnAt = self.clock + 1.6 + 2.6 * Ease.rand(s + 0.3)
		elseif r < 0.3 then
			l.wx, l.wy, l.wz = 0, 0, 0
			l.turnAt = self.clock + 0.8 + 1.6 * Ease.rand(s + 0.3)
		else
			l.wx, l.wy = 16 * (Ease.rand(s + 0.5) - 0.42), (if Ease.rand(s + 0.6) < 0.5 then -1 else 1) * (12 + 26 * Ease.rand(s + 0.7))
			l.wz = 16 * (Ease.rand(s + 0.8) - 0.5)
			l.turnAt = self.clock + (if self.watching then 0.5 else 0.7) + 1.5 * Ease.rand(s + 0.3)
		end
	end
	local at = self.watching
	if l.follow and at then
		local v = root:PointToObjectSpace(at)
		local yaw = math.deg(math.atan2(-v.X, -v.Z))
		if math.abs(yaw) < 110 then
			l.wy = math.clamp(yaw, -56, 56)
			l.wx = math.clamp(math.deg(math.atan2(v.Y - tall * 0.75, math.max(1, math.sqrt(v.X * v.X + v.Z * v.Z)))), -26, 40)
		else
			l.wx, l.wy = 0, 0
		end
		l.wz = 0
	end
	-- big heads turn slowly
	local h = math.min(dt, 1 / 20)
	local pull = 85 * math.clamp(6.5 / math.max(tall, 1), 0.28, 1)
	local brake = 1.3 * math.sqrt(pull)
	l.vx += (pull * (l.wx * free - l.x) - brake * l.vx) * h
	l.vy += (pull * (l.wy * free - l.y) - brake * l.vy) * h
	l.vz += (pull * (l.wz * free - l.z) - brake * l.vz) * h
	l.x += l.vx * h
	l.y += l.vy * h
	l.z += l.vz * h
	local head, neck, chest = l.head, l.neck, l.chest
	local share = if neck and head then 0.62 else 1
	if head then
		local c = chan[head]
		c[1] += l.x * share
		c[2] += l.y * share
		c[3] += l.z * share
	end
	if neck then
		local c = chan[neck]
		c[1] += l.x * (1 - share)
		c[2] += l.y * (1 - share)
	end
	if chest and chest ~= head then -- the body follows the head a little and leans from one foot to the other
		local c = chan[chest]
		c[2] += l.y * 0.16
		c[3] += 2.6 * free * math.sin(self.clock * 0.9 * l.tempo + l.seed * 5)
	end
end

-- how high it hops right now
local function hop(self: Pose, dt: number, calm: number): number
	local l = self.life
	if not l or not l.hops then
		return 0
	end
	local base = self.base[#self.base]
	local ready = calm <= 0 and base ~= nil and base.clip.name == "idle" and self.drift.Magnitude < 0.6
	if self.clock >= l.hopAt then
		l.hopAt = self.clock + 4 + 8 * Ease.rand(l.seed + self.clock)
		if ready then
			l.hop = 0
		end
	end
	l.hop += dt / 0.27
	if l.hop >= 2 then
		return 0
	end
	return Ease.bump(l.hop % 1) * (if l.hop < 1 then 0.09 else 0.055) * self.sheet.height
end

-- Moves time on by dt and works out every bone for a body standing at root.
function Pose.update(self: Pose, root: CFrame, dt: number)
	local sheet = self.sheet
	self.beat += dt
	if self.still > 0 then
		self.still -= dt
		dt *= 0.06
	end
	self.clock += dt
	self.root = root
	advance(self, self.base, dt, true)
	advance(self, self.act, dt, false)
	local chan = self.chan
	for i = 1, #chan do
		local c = chan[i]
		c[1], c[2], c[3], c[4], c[5], c[6] = 0, 0, 0, 0, 0, 0
	end
	local calm = 0
	for _, track in self.act do
		calm = math.max(calm, track.weight)
	end
	for _, track in self.base do
		apply(self, track, if track.clip.name == "idle" then calm else 0)
	end
	for _, track in self.act do
		apply(self, track, 0)
	end
	if self.life then
		alive(self, root, dt, calm)
	end
	self.face = faceOf(self)

	-- knock back spring
	local h = math.min(dt, 1 / 20)
	self.shoveVX += (-140 * self.shoveX - 13 * self.shoveVX) * h
	self.shoveVZ += (-140 * self.shoveZ - 13 * self.shoveVZ) * h
	self.shoveX = math.clamp(self.shoveX + self.shoveVX * h, -0.6, 0.6)
	self.shoveZ = math.clamp(self.shoveZ + self.shoveVZ * h, -0.6, 0.6)

	-- leaning into its own movement, and back when it stops
	local size = math.clamp(6 / math.max(sheet.height, 1), 0.25, 1)
	if self.lastRoot and dt > 0 then
		local v = (root.Position - self.lastRoot) / dt
		if v.Magnitude > 160 then
			v = Vector3.new()
		end
		self.drift += (v - self.drift) * math.min(1, dt * 14)
	end
	self.lastRoot = root.Position
	if sheet.info.lean ~= false and not sheet.info.floats then
		local v = root:VectorToObjectSpace(self.drift)
		local wantX, wantZ = math.clamp(v.Z * 0.55, -13, 13) * size, math.clamp(v.X * -0.6, -13, 13) * size
		self.leanVX += (150 * (wantX - self.leanX) - 13 * self.leanVX) * h
		self.leanVZ += (150 * (wantZ - self.leanZ) - 13 * self.leanVZ) * h
		self.leanX += self.leanVX * h
		self.leanZ += self.leanVZ * h
	end

	-- trailing cloth and tails
	for i, sway in sheet.sways do
		local st = self.sways[i]
		local at = (self.world[sheet.parent[sway.bones[1]]] or root).Position
		if st.last and dt > 0 then
			local v = (at - st.last) / dt
			if v.Magnitude > 120 then
				v = Vector3.new() -- moved in one jump, not a run
			end
			st.velocity += (v - st.velocity) * math.min(1, dt * 12)
		end
		st.last = at
		local v = root:VectorToObjectSpace(st.velocity)
		local wantX = math.clamp(v.Z * 2.6 + v.Y * 1.5, -sway.lift, sway.lift) - sway.hang + sway.wind * math.sin(self.clock * 2.1 + i * 1.7)
		local wantZ = math.clamp(v.X * -2.2, -sway.lift * 0.7, sway.lift * 0.7) + sway.wind * 0.6 * math.sin(self.clock * 1.6 + i)
		st.vx += (sway.stiff * (wantX - st.ax) - sway.damp * st.vx) * h
		st.vz += (sway.stiff * (wantZ - st.az) - sway.damp * st.vz) * h
		st.ax += st.vx * h
		st.az += st.vz * h
		local n = #sway.bones
		for k, b in sway.bones do
			local share = (0.55 + 0.45 * k / n) / math.sqrt(n)
			chan[b][1] += st.ax * share + sway.wind * 0.5 * math.sin(self.clock * 3 - k * 0.9 + i)
			chan[b][3] += st.az * share
		end
	end

	-- bones, parents first
	local world, rest, parent = self.world, sheet.rest, sheet.parent
	local base = root * CFrame.fromEulerAnglesYXZ(self.shoveZ + math.rad(self.leanX), 0, math.rad(self.leanZ) - self.shoveX)
	if self.air then
		base = root * fly(self, dt)
	else
		self.height = 0
		local up = hop(self, dt, calm)
		if up > 0 then
			base *= CFrame.new(0, up, 0)
		end
	end
	if self.shake > 0.002 then
		base = CFrame.new(math.sin(self.beat * 91) * self.shake, 0, math.cos(self.beat * 73) * self.shake) * base
		self.shake = if self.still > 0 then self.shake else self.shake * 0.8
	end
	local held, laid = self.held, sheet.laid
	if held then
		for i, at in held do
			world[i] = at
		end
	end
	if #sheet.drives > 0 then
		local function turn(name: string, rx: number, ry: number, rz: number)
			local c = chan[sheet.index[name]]
			c[1] += rx
			c[2] += ry
			c[3] += rz
		end
		for _, fn in sheet.drives do
			fn(self, turn, dt)
		end
	end
	for i = 1, #rest do
		if laid[i] or held and held[i] then
			continue
		end
		local c = chan[i]
		local p = parent[i]
		local at = if p == 0 then base else world[p]
		if c[1] == 0 and c[2] == 0 and c[3] == 0 and c[4] == 0 and c[5] == 0 and c[6] == 0 then
			world[i] = at * rest[i]
		else
			world[i] = at * rest[i] * CFrame.new(c[4], c[5], c[6]) * CFrame.fromEulerAnglesYXZ(math.rad(c[1]), math.rad(c[2]), math.rad(c[3]))
		end
	end
	for i, def in sheet.cloths do
		Cloth.step(def, self.cloths[i], world, dt, self.wind, self.cloths[def.over], sheet.cloths[def.over])
	end
	if #sheet.trails > 0 then
		self:mark(dt)
	end
end

-- Remembers where every blade has just been. Called by update.
local KEEP = 0.19
function Pose.mark(self: Pose, dt: number)
	for i, trail in self.sheet.trails do
		local list = self.slashes[i]
		if not list then
			list = {}
			self.slashes[i] = list
		end
		local cf = self.world[trail.bone]
		local a, b = cf * trail.a, cf * trail.b
		local tip = self.root:PointToObjectSpace(b) -- without the walk
		local last = self.tips[i]
		self.tips[i] = tip
		local speed = if last and dt > 0 then (tip - last).Magnitude / dt else 0
		local size = math.max(1, self.sheet.height / 6)
		table.insert(list, { a = a, b = b, at = self.clock, heat = math.clamp((speed / size - 15) / 22, 0, 1) })
		while #list > 24 or (list[1] and self.clock - list[1].at > KEEP) do
			table.remove(list, 1)
		end
	end
end

-- a smooth line through four places, between the middle two
local function bend(a: Vector3, b: Vector3, c: Vector3, e: Vector3, u: number): Vector3
	local u2, u3 = u * u, u * u * u
	return (b * 2 + (c - a) * u + (a * 2 - b * 5 + c * 4 - e) * u2 + (b * 3 - a - c * 3 + e) * u3) * 0.5
end

-- a place on such a path. f: which mark, with parts in between, share: 0 at the foot of the blade, 1 at its tip
local function path(list: { Slash }, f: number, share: number): Vector3
	local n = #list
	local k = math.clamp(math.floor(f), 1, n - 1)
	local o, p, q, r = list[math.max(1, k - 1)], list[k], list[k + 1], list[math.min(n, k + 2)]
	local tip = bend(o.b, p.b, q.b, r.b, f - k)
	return if share >= 1 then tip else bend(o.a, p.a, q.a, r.a, f - k):Lerp(tip, share)
end

-- the colours of a slash, kept so that the same colour always hands over the same tables
type Tint = { body: { Color3 }, edge: { Color3 } }
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local tints: { [number]: Tint } = {}
local function tintOf(color: Color3): Tint
	local r, g, b = math.floor(color.R * 24 + 0.5), math.floor(color.G * 24 + 0.5), math.floor(color.B * 24 + 0.5)
	local key = r * 625 + g * 25 + b
	local tint = tints[key]
	if not tint then
		tint = { body = { color:Lerp(BLACK, 0.45), color }, edge = { color, color:Lerp(WHITE, 0.75) } }
		tints[key] = tint
	end
	return tint
end

-- Draws those slashes: a curved blade of light that always shows its full side, nothing where it began and wide where
-- the weapon is now, with a hard bright line along the tip. paint(name) turns a palette name into the colour it has right now.
local PARTS = 3
local GROW: { { number } } = {}
for j = 1, PARTS do
	GROW[j] = { ((j - 1) / PARTS) ^ 1.3, (j / PARTS) ^ 1.3 }
end
function Pose.ribbons(self: Pose, d: any, paint: (string) -> Color3)
	for i, trail in self.sheet.trails do
		local list = self.slashes[i]
		local n = if list then #list else 0
		local hot = 0
		for k = 1, n do
			hot = math.max(hot, list[k].heat)
		end
		if hot > 0.05 and n > 2 then
			local tint = tintOf(paint(trail.color))
			local long = (list[n].b - list[n].a).Magnitude
			for j = 1, PARTS do
				local from, to = 1 + (j - 1) / PARTS * (n - 1), 1 + j / PARTS * (n - 1)
				local heat = math.max(list[math.floor(from)].heat, list[math.floor(to)].heat)
				local w0, w1 = GROW[j][1], GROW[j][2]
				for k = 1, if heat < 0.05 then 0 elseif d.low then 1 else 2 do
					-- first the broad body in the middle of the blade, then the line its tip cuts
					local share = if k == 1 then 0.55 else 1
					local p, q = path(list, from, share), path(list, to, share)
					local x, y = path(list, from + (to - from) / 3, share), path(list, to - (to - from) / 3, share)
					local bend1, bend2 = (p * -5 + x * 18 - y * 9 + q * 2) / 6, (p * 2 - x * 9 + y * 18 - q * 5) / 6
					local wide = if k == 1 then long * 1.15 else 0.05 + long * 0.13
					d:lick(p, bend1, bend2, q, wide * w0, wide * w1, if k == 1 then tint.body else tint.edge, GROW[j], heat, if k == 1 then "soft" else "hard")
				end
			end
		end
	end
end

function Pose.bone(self: Pose, name: string): CFrame
	local i = self.sheet.index[name]
	return if i then self.world[i] else self.root
end

function Pose.socket(self: Pose, name: string): CFrame
	local s = self.sheet.sockets[name]
	if s then
		return self.world[s.bone] * s.offset
	end
	return self:bone(name)
end

return Pose
