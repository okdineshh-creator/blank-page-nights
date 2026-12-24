--!strict
-- Works out where every bone is at a moment. No parts here, so tools can use it too.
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
	return setmetatable({
		sheet = sheet, base = {}, act = {}, world = table.clone(sheet.rest), chan = chan, sways = sways,
		clock = 0, root = CFrame.new(), face = "open", big = false, mood = nil, blinkAt = 1.5,
		shoveX = 0, shoveZ = 0, shoveVX = 0, shoveVZ = 0, onCue = nil,
		still = 0, shake = 0, beat = 0, air = nil, height = 0, lastRoot = nil, drift = Vector3.new(),
		leanX = 0, leanZ = 0, leanVX = 0, leanVZ = 0, slashes = {}, tips = {},
	}, Pose) :: any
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
	table.insert(list, {
		clip = clip, time = opts.from or 0, speed = opts.speed or 1, weight = 0, target = 1, fade = opts.fade or clip.fade, done = false,
		real = opts.from or 0, want = if clip.hit then opts.hit else nil, power = opts.power or 1, mirror = opts.mirror == true,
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

local scratch = { 0, 0, 0, 0, 0, 0 }
local waveSum: { { number } } = {}

local FLIP = { 1, -1, -1, -1, 1, 1 } -- turning a move into its mirror picture

local function apply(self: Pose, track: Track)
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
		row[wave.channel] += wave.amp * math.sin((track.time / wave.period + wave.phase) * 2 * math.pi)
	end
	for b in clip.touched do
		local keys = clip.keys[b]
		if keys then
			sample(keys, track.time, scratch)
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
	for _, track in self.base do
		apply(self, track)
	end
	for _, track in self.act do
		apply(self, track)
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
	end
	if self.shake > 0.002 then
		base = CFrame.new(math.sin(self.beat * 91) * self.shake, 0, math.cos(self.beat * 73) * self.shake) * base
		self.shake = if self.still > 0 then self.shake else self.shake * 0.8
	end
	for i = 1, #rest do
		local c = chan[i]
		local p = parent[i]
		local at = if p == 0 then base else world[p]
		if c[1] == 0 and c[2] == 0 and c[3] == 0 and c[4] == 0 and c[5] == 0 and c[6] == 0 then
			world[i] = at * rest[i]
		else
			world[i] = at * rest[i] * CFrame.new(c[4], c[5], c[6]) * CFrame.fromEulerAnglesYXZ(math.rad(c[1]), math.rad(c[2]), math.rad(c[3]))
		end
	end
	if #sheet.trails > 0 then
		self:mark(dt)
	end
end

-- Remembers where every blade has just been. Called by update.
local KEEP = 0.15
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
		while #list > 12 or (list[1] and self.clock - list[1].at > KEEP) do
			table.remove(list, 1)
		end
	end
end

-- Draws those slashes. paint(name) turns a palette name into the colour it has right now.
function Pose.ribbons(self: Pose, d: any, paint: (string) -> Color3)
	for i, trail in self.sheet.trails do
		local list = self.slashes[i]
		if list and #list > 1 then
			local color = paint(trail.color)
			for k = 2, #list do
				local p, q = list[k - 1], list[k]
				local alpha = math.min(p.heat, q.heat) * (1 - (self.clock - q.at) / KEEP)
				if alpha > 0.05 then
					local a0, a1 = p.a:Lerp(p.b, 0.3), q.a:Lerp(q.b, 0.3)
					local blade = (q.b - a1 + p.b - a0) / 2
					local x = blade.Unit
					local go = (q.b + a1) / 2 - (p.b + a0) / 2
					local y = go - x * go:Dot(x)
					local reach = (q.b - p.b).Magnitude
					if y.Magnitude > 0.02 then
						local cf = CFrame.fromMatrix((p.b + a0 + q.b + a1) / 4, x, y.Unit)
						local wide = blade.Magnitude * (0.4 + 0.6 * alpha)
						d:box(cf * CFrame.new((blade.Magnitude - wide) / 2, 0, 0), Vector3.new(wide, math.max(y.Magnitude, reach * 0.8) * 1.2, 0.05), color, 0.75 * alpha)
						d:box(cf * CFrame.new(blade.Magnitude * 0.46, 0, 0), Vector3.new(blade.Magnitude * 0.1, reach * 1.15, 0.09), Color3.new(1, 1, 1), alpha)
					end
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
