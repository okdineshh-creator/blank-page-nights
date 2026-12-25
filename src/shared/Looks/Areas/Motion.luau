--!strict
-- Everything in the scenery that moves: trees in the wind, banners, bells, boats, birds and clouds, and things that answer
-- the player, such as planks that sink underfoot. Every phone moves its own copy, and only what is near the camera.
-- The kinds are listed in src/world/Kit.luau. Motion.pose is plain sums, so tools/world can draw any moment too.
local Workspace = game:GetService("Workspace")

export type Mover = {
	cf: CFrame, kind: string, amount: number, period: number, phase: number, extra: number, path: { Vector3 }?, long: number?,
	parts: { [BasePart]: CFrame }, home: CFrame, stir: number, since: number,
}
local Motion = {}

local SHY = 20 -- studs, closer than this and a paper bird takes off
local BRUSH = 6 -- closer than this and grass leans out of the way
local PASS = 10 -- closer than this and a lantern swings as the player runs by
-- how far from the camera each kind still moves. The others go on up to FAR
local REACH: { [string]: number } = { leaf = 190, bend = 80, cloth = 190, flag = 200, sway = 160, press = 70, door = 120, hop = 90, page = 200, blink = 2000, wake = 90 }
local FAR = 460
local WEAK: { [string]: number } = { leaf = 0, bend = 0, cloth = 70, flag = 70, sway = 70, press = 40, kite = 460, tether = 460, blink = 2000 } -- on weak phones

-- called with "plank", "wings", "door", "flutter" or "dolour" (the great bell, once a peal), a place and a pitch
Motion.sound = nil :: ((string, Vector3, number) -> ())?

local sin, cos, rad, max, min = math.sin, math.cos, math.rad, math.max, math.min
local TURN = math.pi * 2

-- how hard the wind blows at a place, about 0.4 to 2. Gusts roll over the land, so you see them come
function Motion.wind(now: number, x: number, z: number): number
	local wave = sin((x + z * 0.5) / 60 - now * 0.75)
	return 0.6 + 0.2 * sin(now * 0.9 + z * 0.05) + (if wave > 0 then 1.2 * wave * wave * wave else 0)
end

-- tips something that stands at cf over, toward the world direction x, z
local function lean(cf: CFrame, x: number, z: number): CFrame
	local how = math.sqrt(x * x + z * z)
	if how < 1e-4 then
		return cf
	end
	return CFrame.new(cf.Position) * CFrame.fromAxisAngle(Vector3.new(z / how, 0, -x / how), min(how, 1.3)) * cf.Rotation
end

local function smooth(x: number): number
	return x * x * (3 - 2 * x)
end

-- the place at a distance along a closed path
local function along(path: { Vector3 }, long: number, far: number): Vector3
	local left = far % long
	for i, a in path do
		local b = path[i % #path + 1]
		local step = (b - a).Magnitude
		if left <= step then
			return a:Lerp(b, left / max(step, 0.001))
		end
		left -= step
	end
	return path[1]
end

-- where a kite rides in the wind: a slow figure of eight
local function ride(t: number, reach: number): Vector3
	return Vector3.new(cos(t) * reach, sin(t * 2) * reach * 0.45, sin(t) * reach * 0.3)
end

local POSE: { [string]: (Mover, number, number, Vector3) -> CFrame } = {
	spin = function(m, _, t)
		return m.cf * CFrame.Angles(0, t, 0)
	end,
	swing = function(m, _, t)
		return m.cf * CFrame.Angles(0, 0, rad(m.amount) * sin(t))
	end,
	-- a great bell: a peal that dies away, then a rest
	toll = function(m, now)
		local loud = max(0, 1 - ((now / m.period + m.phase / TURN) % 1) * 1.7)
		return m.cf * CFrame.Angles(0, 0, rad(m.amount) * (0.14 + loud) * sin(now * TURN / m.extra))
	end,
	sway = function(m, now, t)
		local p = m.cf.Position
		local a = rad(m.amount) * (Motion.wind(now, p.X, p.Z) + 2.4 * m.stir)
		return m.cf * CFrame.Angles(a * sin(t), 0, a * 0.8 * sin(t * 0.73 + 1))
	end,
	leaf = function(m, now, t)
		local p = m.cf.Position
		local wind = Motion.wind(now, p.X, p.Z)
		local a = rad(m.amount) * (wind * 0.9 + 0.5 * sin(t) + 0.2 * sin(t * 2.3))
		return lean(m.cf, a, a * 0.4 * cos(t * 0.8))
	end,
	bend = function(m, now, t, me)
		local p = m.cf.Position
		local a = rad(m.amount) * (Motion.wind(now, p.X, p.Z) + 0.35 * sin(t))
		local x, z = a, a * 0.3 * sin(t * 1.3)
		local gx, gz = p.X - me.X, p.Z - me.Z
		local far = math.sqrt(gx * gx + gz * gz)
		if far < BRUSH then
			local push = (1 - far / BRUSH) * 1.2 / max(far, 0.4)
			x += gx * push
			z += gz * push
		end
		return lean(m.cf, x, z)
	end,
	-- one strip of a hanging banner. amount = which strip from the top, extra = how high a strip is
	cloth = function(m, now, t)
		local p = m.cf.Position
		local wind = Motion.wind(now, p.X, p.Z)
		local c = m.cf
		for k = 1, m.amount do
			c = c * CFrame.Angles(rad(4 * wind + (3 + k * 2.2) * wind * sin(t - k * 1.1)), 0, 0)
			if k < m.amount then
				c = c * CFrame.new(0, -m.extra, 0)
			end
		end
		return c * CFrame.new(0, (m.amount - 1) * m.extra, 0)
	end,
	-- one piece of a flag that flies toward +x. amount = which piece from the pole, extra = how long a piece is
	flag = function(m, now, t)
		local p = m.cf.Position
		local wind = Motion.wind(now, p.X, p.Z)
		local c = m.cf
		for k = 1, m.amount do
			c = c * CFrame.Angles(0, rad((8 + k * 4) * min(1.4, wind) * sin(t - k * 1.2)), rad(-9 / (wind + 0.4)) / k)
			if k < m.amount then
				c = c * CFrame.new(m.extra, 0, 0)
			end
		end
		return c * CFrame.new(-(m.amount - 1) * m.extra, 0, 0)
	end,
	bob = function(m, _, t)
		return m.cf + Vector3.new(0, m.amount * sin(t), 0)
	end,
	drift = function(m, _, t)
		return m.cf + Vector3.new(cos(t) * m.amount, sin(t * 2) * m.extra, sin(t) * m.amount * 0.5)
	end,
	-- clouds: across the whole sky, then again from the other side
	travel = function(m, now)
		return m.cf + Vector3.new(((now / m.period + m.phase / TURN) % 1 - 0.5) * m.amount, 2 * sin(now * 0.3 + m.phase), 0)
	end,
	-- boats, ducks and carts: round and round a path. amount = studs a second, extra = how much it bobs
	path = function(m, now)
		local path = m.path :: { Vector3 }
		local long = m.long :: number
		local far = now * m.amount + m.phase / TURN * long
		local at, ahead, behind = along(path, long, far), along(path, long, far + 2), along(path, long, far - 2)
		local up = Vector3.new(0, m.extra * sin(now * TURN / m.period), 0)
		return CFrame.lookAt(at + up, at + up + (ahead - behind)) * CFrame.Angles(0, 0, rad(m.extra * 9) * sin(now * 1.7 + m.phase))
	end,
	-- a kite and the pieces of its tail. amount = how far down the tail, extra = how wide it rides
	kite = function(m, _, t)
		local late = t - m.amount * 0.24
		return (m.cf + ride(late, m.extra)) * CFrame.Angles(0.1 * sin(late * 2), 0, 0.2 * cos(late + 0.6))
	end,
	-- its string, from the ground to path[1], where the kite is at rest
	tether = function(m, _, t)
		return CFrame.lookAt(m.cf.Position, (m.path :: { Vector3 })[1] + ride(t, m.extra))
	end,
	-- lava and water: runs down its own -y, then starts again at the top
	pour = function(m, now)
		return m.cf * CFrame.new(0, -((now / m.period + m.phase / TURN) % 1) * m.amount, 0)
	end,
	-- a heart: pushes out along its own -z, twice, then rests
	beat = function(m, now)
		local x = (now / m.period + m.phase / TURN) % 1
		local a, b = max(0, 1 - math.abs(x - 0.1) / 0.1), max(0, 1 - math.abs(x - 0.32) / 0.1)
		return m.cf * CFrame.new(0, 0, -m.amount * (smooth(a) + 0.6 * smooth(b)))
	end,
	-- a trip hammer: goes up slowly and comes down at once. It hits at the start of its period
	strike = function(m, now)
		local x = (now / m.period + m.phase / TURN) % 1
		local up = if x < 0.14 then 0 elseif x < 0.88 then smooth((x - 0.14) / 0.74) else 1 - ((x - 0.88) / 0.12) ^ 2
		return m.cf * CFrame.Angles(0, 0, rad(m.amount) * up)
	end,
	-- lightning: there for a moment, twice, then gone
	blink = function(m, now)
		local x = (now / m.period + m.phase / TURN) % 1 * m.period
		return if x < 0.12 or (x > 0.22 and x < 0.42) then m.cf else m.cf + Vector3.new(0, -900, 0)
	end,
	-- old writing that lights up when somebody comes near. It stays where it is
	wake = function(m)
		return m.cf
	end,
	-- a page that turns over, from the +x side to the -x side, then waits
	page = function(m, now)
		local x = min(1, ((now / m.period + m.phase / TURN) % 1) / 0.3)
		return m.cf * CFrame.Angles(0, 0, if x < 1 then rad(m.amount) * smooth(x) else 0)
	end,
	door = function(m)
		return m.cf * CFrame.Angles(0, rad(m.amount) * smooth(m.stir), 0)
	end,
	press = function(m)
		return m.cf + Vector3.new(0, -m.amount * m.stir, 0)
	end,
	hop = function(m, now)
		local x = (now - m.since) / m.period
		return if x >= 0 and x < 1 then m.cf * CFrame.new(0, m.amount * math.abs(sin(x * TURN)) * (1 - x), 0) * CFrame.Angles(0, 0, 0.16 * sin(x * TURN * 2) * (1 - x)) else m.cf
	end,
	-- sits with folded wings until somebody comes near, then three rounds in the air
	flee = function(m, now)
		local side = if m.extra == 1 then -1 elseif m.extra == 2 then 1 else 0
		local x = math.clamp((now - m.since) / m.period, 0, 1)
		local up = sin(math.pi * x)
		local fold = 1 - min(1, up * 8)
		local wing = if side == 0 then CFrame.new() else CFrame.Angles(0, side * rad(78) * fold, 0) * CFrame.Angles(rad(35) * fold, 0, side * rad(30 * sin(now * 14)) * (1 - fold))
		return m.cf * CFrame.new(0, m.amount * up, 0) * CFrame.Angles(0, -math.pi * 6 * smooth(x), 0) * CFrame.new(m.amount * 0.7 * up, 0, 0) * wing
	end,
	fly = function(m, now, t)
		local side = if m.extra == 1 then -1 elseif m.extra == 2 then 1 else 0
		-- a few beats, then a glide
		local beat = max(0.12, min(1, 1.2 * sin(now * 0.8 + m.phase) + 0.6))
		return m.cf * CFrame.Angles(0, -t, 0) * CFrame.new(m.amount, sin(t * 3) * 3, 0) * CFrame.Angles(0, 0, side * rad(8 + 34 * beat * sin(now * 7 + m.phase)))
	end,
}

-- where a mover is. me = where the player stands
function Motion.pose(m: Mover, now: number, me: Vector3): CFrame
	return POSE[m.kind](m, now, now / m.period * TURN + m.phase, me)
end

-- a mover from its numbers. path = corners of a closed path
function Motion.new(kind: string, cf: CFrame, amount: number, period: number, phase: number, extra: number, path: { Vector3 }?): Mover
	local long = 0
	if path then
		for i, a in path do
			long += (path[i % #path + 1] - a).Magnitude
		end
	end
	return {
		cf = cf, kind = kind, amount = amount, period = max(0.1, period), phase = phase * TURN, extra = extra, path = path, long = long,
		parts = {}, home = cf, stir = 0, since = -1000,
	}
end

local function call(name: string, at: Vector3, pitch: number)
	if Motion.sound then
		Motion.sound(name, at, pitch)
	end
end

-- Things that answer the player: remembers what m is doing. Returns false while there is nothing to move
function Motion.answer(m: Mover, now: number, dt: number, me: Vector3, speed: number): boolean
	local kind = m.kind
	local gap = m.cf.Position - me
	local far = gap.Magnitude
	if kind == "sway" then
		if far < PASS + math.abs(gap.Y) * 0.6 and speed > 6 then
			m.stir = min(1, m.stir + dt * 4)
		else
			m.stir *= max(0, 1 - dt * 1.1)
		end
	elseif kind == "wake" then
		local awake = far < m.extra
		if awake and m.stir == 0 then
			-- something as big as a hill does not chime
			call(if m.extra > 200 then "dolour" else "windchime", m.cf.Position, if m.extra > 200 then 0.6 else 0.8)
		end
		local stir = math.clamp(m.stir + (if awake then dt * 1.6 else -dt * 0.5), 0, 1)
		if stir ~= m.stir or m.since < 0 then
			m.stir, m.since = stir, 0
			for d in m.parts do
				d.LocalTransparencyModifier = (1 - m.amount) * (1 - smooth(stir))
			end
		end
		return false
	elseif kind == "press" then
		-- a plank is 20 wide, and extra is half its depth
		local on = math.abs(gap.X) < 10 and math.abs(gap.Z) < m.extra and math.abs(gap.Y) < 8
		if on and m.stir < 0.05 then
			call("plank", m.cf.Position, m.period)
		end
		m.stir = math.clamp(m.stir + (if on then dt * 9 else -dt * 3), 0, 1)
	elseif kind == "door" then
		if far < m.extra and m.stir == 0 then
			call("door", m.cf.Position, 1)
		end
		m.stir = math.clamp(m.stir + (if far < m.extra then dt * 2.2 else -dt * 1.4), 0, 1)
	elseif kind == "hop" then
		if far < m.extra and speed > 4 and now - m.since > m.period + 2.5 then
			m.since = now
			call("flutter", m.cf.Position, 1)
		end
		return now - m.since < m.period + 0.2
	elseif kind == "flee" then
		if now - m.since > m.period + 0.2 then
			if now - m.since < m.period + 3 or far > SHY then
				return false
			end
			m.since = now
			if m.extra == 0 then
				call("wings", m.cf.Position, 1)
			end
		end
	elseif kind == "toll" or kind == "strike" then
		local round = math.floor(now / m.period + m.phase / TURN)
		if round ~= m.since then
			if m.since > -1000 then
				call(if kind == "toll" then "dolour" else "hammer", m.cf.Position, if kind == "toll" then 1 else 0.5)
			end
			m.since = round
		end
	end
	return true
end

-- ───────────────────────── in the game ─────────────────────────

local movers: { [Instance]: Mover } = {}
local near: { Mover } = {} -- the ones close enough to move now
local looked = -10

local function read(model: Instance): Mover?
	local kind, pivot = model:GetAttribute("Kind"), model:GetAttribute("Pivot")
	if not kind or not pivot or not POSE[kind :: string] then
		return nil
	end
	local function n(name: string): number
		return (model:GetAttribute(name) :: any) or 0
	end
	local path: { Vector3 }? = nil
	local text = model:GetAttribute("Path") :: string?
	if text then
		local list = {}
		for x, y, z in string.gmatch(text, "(%S+) (%S+) (%S+)") do
			table.insert(list, Vector3.new(tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0))
		end
		path = list
	end
	return Motion.new(kind :: string, pivot :: CFrame, n("Amount"), n("Period"), n("Phase"), n("Extra"), path)
end

function Motion.add(d: BasePart)
	local model = d.Parent
	if not model then
		return
	end
	local m = movers[model]
	if not m then
		m = read(model) :: Mover
		if not m then
			return
		end
		movers[model] = m
		looked = -10
	end
	m.parts[d] = m.home:ToObjectSpace(d.CFrame)
end

function Motion.drop(d: Instance)
	local model = d.Parent
	local m = model and movers[model]
	local rest = m and m.parts[d :: BasePart]
	if m and rest then
		(d :: BasePart).CFrame = m.home * rest -- a phone that loads it again may not put it back by itself
		m.parts[d :: BasePart] = nil
		if next(m.parts) == nil then
			movers[model :: Instance] = nil
		end
	end
end

-- which movers are near enough. Checked twice a second
local function look(eye: Vector3, weak: boolean)
	table.clear(near)
	for model, m in movers do
		local reach = (if weak then WEAK[m.kind] or 150 else REACH[m.kind] or FAR)
		if m.kind == "travel" or m.amount > 400 or model:GetAttribute("Sky") then
			reach = 4000
		end
		if reach > 0 and (m.cf.Position - eye).Magnitude < reach + (if m.kind == "fly" or m.kind == "path" then 200 else 0) then
			table.insert(near, m)
		end
	end
end

local parts: { BasePart }, places: { CFrame } = {}, {}

-- eye = the camera, me = where the player stands, speed = how fast they run
function Motion.step(now: number, dt: number, eye: Vector3, me: Vector3, speed: number, weak: boolean)
	if now - looked > 0.5 then
		looked = now
		look(eye, weak)
	end
	table.clear(parts)
	table.clear(places)
	for _, m in near do
		if Motion.answer(m, now, dt, me, speed) then
			local cf = Motion.pose(m, now, me)
			for d, rel in m.parts do
				table.insert(parts, d)
				table.insert(places, cf * rel)
			end
		end
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- how many things move right now, for tests
function Motion.count(): (number, number)
	local all = 0
	for _ in movers do
		all += 1
	end
	return #near, all
end

return Motion
