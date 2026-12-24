--!strict
-- Naberius: every attack is a window. He reaches through one, tips a row of them over, drops through the floor and out of the
-- sky, lets it rain through seven, and folds a room out of five. Everything he does is square, black and white, with stars in it.
-- The ultimate is The Smallest Room.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Devil = require(ReplicatedStorage.Shared.Looks.Devil)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local Ease, Draw = Kit.Ease, Kit.Draw
type D = Kit.Draw

local hex = Color3.fromHex
local WHITE, PALE, BLUE, DEEP = hex("F2F7FF"), hex("B4C8F2"), hex("7F9CF0"), hex("3440A8")
local NIGHT, VOID, BLACK, COAL, STONE = hex("0E1236"), hex("070918"), hex("0C0D14"), hex("20232E"), hex("2C2F3C")
local UP = Vector3.new(0, 1, 0)
local HALF, TAU = math.pi / 2, 2 * math.pi

-- colours for soft things, hottest first. These tables never change: painters know them by their address
local STAR: { Color3 } = { hex("F2F7FF"), hex("9DB6FF"), hex("3A46B8") }
local MIST: { Color3 } = { hex("6E86E8"), hex("2A3590"), hex("0C1030") }
local GLASS: { Color3 } = { hex("6E8CFF"), hex("5A48C8"), hex("23276E") }
local COMET: { Color3 } = { hex("F2F7FF"), hex("8FA8FF"), hex("2F3A9E") }
local TAIL, MIDDLE = { 1, 0.7, 0.3, 0 }, { 0, 1, 1, 0 }

local SKY: Devil.Night = { pane = NIGHT, glow = GLASS, frame = PALE, star = WHITE, seed = 3, stars = 9, deep = 2.2, edge = 0.03 }
local BARE: Devil.Night = { pane = NIGHT, glow = GLASS, frame = PALE, star = WHITE, seed = 5, stars = 6, deep = 2.2, bare = true }

-- when and where blow i of an attack comes. (The game's own list of hits has one line for every enemy that is struck.)
local function blow(c: any, i: number): { t: number, at: Vector3 }
	return { t = c.hit + (i - 1) * (c.attack.gap or 0), at = c.spots and c.spots[i] or c.to }
end

local function flat(v: Vector3, spare: Vector3): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude < 0.1 then spare else f.Unit
end

-- the four sides of a square. cf: its middle, y stands up from it. half: from the middle to a side
local function square(d: D, cf: CFrame, half: number, wide: number, color: Color3, alpha: number, tall: number?)
	if half < 0.05 or alpha <= 0.02 then
		return
	end
	for i = 0, 3 do
		d:box(cf * CFrame.Angles(0, i * HALF, 0) * CFrame.new(0, 0, -half), Vector3.new(half * 2 + wide, tall or 0.1, wide), color, alpha)
	end
end

-- a shock that runs outward. Everyone else's are round
local function pulse(d: D, at: CFrame, x: number, r0: number, r1: number, wide: number, alpha: number)
	if x <= 0 or x >= 1 then
		return
	end
	local r = Ease.lerp(r0, r1, Ease.outQuint(x))
	local w = wide * (1 - x) ^ 0.8
	square(d, at, r, math.max(0.08, w * 0.2), PALE, alpha * (1 - x) ^ 0.6)
	square(d, at * CFrame.new(0, -0.03, 0), math.max(0.2, r - w * 0.6), w, DEEP, 0.4 * alpha * (1 - x))
	d:emit("mist", at * CFrame.new(0, 0.6, 0), Vector3.new(r * 1.5, 0.2, r * 1.5), math.max(1, r1 / 9), 0.8 * alpha * (1 - x), MIST)
end

-- what flies when something of his breaks: black cubes with a line of light, and pieces of night with a bright edge
type Chips = { n: number, seed: number, speed: number, up: number, size: number, life: number, fall: number, way: Vector3?, floor: number? }
local function chips(d: D, at: Vector3, h: number, o: Chips)
	if h < 0 then
		return
	end
	for i = 1, if d.low then math.ceil(o.n / 2) else o.n do
		local a, b, e = Ease.rand(o.seed + i * 7), Ease.rand(o.seed + i * 13), Ease.rand(o.seed + i * 29)
		local life = o.life * (0.6 + 0.5 * a)
		if h < life then
			local x = h / life
			local turn = (i + a) / o.n * TAU
			local dir = Vector3.new(math.cos(turn), (e - 0.3) * 0.8, math.sin(turn)) + (o.way or Vector3.zero) * 1.2
			local p = at + dir * o.speed * (0.5 + 0.6 * b) * h * (1 - 0.35 * x) + UP * (o.up * (0.6 + 0.6 * e) * h - o.fall * h * h * 0.5)
			local floor = o.floor or -1e9
			p = Vector3.new(p.X, math.max(p.Y, floor + 0.3), p.Z)
			local size = o.size * (0.4 + 0.8 * e) * (1 - x * x * x)
			local cf = CFrame.new(p) * CFrame.Angles(h * 7 * a + i, h * 6 * b, i * 2)
			if i % 3 == 0 then
				d:box(cf, Vector3.new(size * 1.9, size * 1.7, 0.09), NIGHT, 1)
				d:box(cf * CFrame.new(0, size * 0.85, 0), Vector3.new(size * 1.9, 0.09, 0.12), PALE, 1)
				d:box(cf * CFrame.new(size * 0.95, 0, 0), Vector3.new(0.09, size * 1.7, 0.12), PALE, 1)
			else
				d:box(cf, Vector3.new(size, size, size), BLACK, 1, "smooth")
				d:box(cf, Vector3.new(size * 1.05, size * 0.09, size * 1.05), PALE, 1)
			end
		end
	end
end

-- a long splinter of night. tip: where it points to, back: the way to its other end
local function splinter(d: D, tip: Vector3, back: Vector3, long: number, wide: number, alpha: number)
	if alpha <= 0.02 then
		return
	end
	local cf = Draw.along(tip, back) * CFrame.Angles(0, 0.78, 0)
	d:box(cf * CFrame.new(0, long * 0.11, 0), Vector3.new(wide * 0.36, long * 0.22, wide * 0.36), PALE, alpha)
	d:box(cf * CFrame.new(0, long * 0.4, 0), Vector3.new(wide, long * 0.4, wide), NIGHT, alpha)
	d:box(cf * CFrame.new(0, long * 0.74, 0), Vector3.new(wide * 0.56, long * 0.34, wide * 0.56), COAL, alpha, "smooth")
	if not d.low then
		d:box(cf * CFrame.new(wide * 0.5, long * 0.4, wide * 0.5), Vector3.new(0.07 + wide * 0.05, long * 0.4, 0.07 + wide * 0.05), PALE, alpha)
		d:box(cf * CFrame.new(-wide * 0.5, long * 0.4, -wide * 0.5), Vector3.new(0.07 + wide * 0.05, long * 0.4, 0.07 + wide * 0.05), PALE, alpha)
		d:box(cf * CFrame.new(0, long * 0.6, 0), Vector3.new(wide * 1.04, wide * 0.08, wide * 1.04), PALE, alpha)
	end
end

-- one side of a room. cf: its middle
local function wall(d: D, cf: CFrame, wide: number, high: number, t: number, glass: number, frame: number, thick: number)
	Devil.sash(d, cf, wide, high, t, glass, frame, thick, BLACK, BARE)
end

-- the floor jumps up in squares, ring after ring. cf: the middle of it
local function plates(d: D, cf: CFrame, h: number, rings: number, size: number, jump: number)
	local n = if d.low then math.min(rings, 2) else rings
	for ix = -n, n do
		for iz = -n, n do
			local ring = math.max(math.abs(ix), math.abs(iz))
			if ring > 0 then
				local x = Ease.at(h - 0.045 * ring, 0, 0.62)
				if x > 0 and x < 1 then
					local s = ix * 5.3 + iz * 3.1
					local lift = Ease.bump(x) * jump * (1 - 0.19 * ring) * (0.6 + 0.8 * Ease.rand(s))
					local own = cf * CFrame.new(ix * size * 1.1, lift, iz * size * 1.1) * CFrame.Angles((Ease.rand(s + 1) - 0.5) * lift * 0.4, 0, (Ease.rand(s + 2) - 0.5) * lift * 0.4)
					d:box(own, Vector3.new(size, size * 0.3, size), STONE, 1, "slate")
					d:box(own * CFrame.new(0, -size * 0.04, 0), Vector3.new(size * 1.03, size * 0.035, size * 1.03), if ring == 1 then PALE else BLUE, 1 - x * x)
				end
			end
		end
	end
end

-- a window that lies in the floor or hangs flat in the sky. dir: which way its sides run
local function level(at: Vector3, dir: Vector3): CFrame
	return CFrame.lookAt(at, at + dir) * CFrame.Angles(-HALF, 0, 0)
end

-- light that shoots out of a place in all directions, thin at the end
local function rays(d: D, at: Vector3, long: number, n: number, alpha: number, seed: number, face: CFrame)
	if alpha <= 0.02 then
		return
	end
	for i = 1, if d.low then math.ceil(n / 2) else n do
		local a = (i + 0.6 * Ease.rand(seed + i)) / n * TAU
		local dir = face.RightVector * math.cos(a) + face.UpVector * math.sin(a)
		local far = long * (0.6 + 0.6 * Ease.rand(seed + i * 5))
		d:lick(at + dir * far * 0.06, at + dir * far * 0.35, at + dir * far * 0.7, at + dir * far, long * 0.09, 0.02, COMET, TAIL, alpha, "soft")
	end
end

local Naberius: { [string]: any } = {}

-- ───── between attacks ─────
-- he does not walk round them. He stands still, and then he is one square further
local PLACES = { -50, -12, 34, 64, 22, -30, -66 }
local function stalk(t: number, c: any): CFrame
	local beat = t / 1.9
	local k, x = math.floor(beat), Ease.smooth(math.clamp((beat % 1 - 0.76) / 0.24, 0, 1))
	local turn = Ease.lerp(PLACES[k % #PLACES + 1], PLACES[(k + 1) % #PLACES + 1], x)
	return Steps.facing(Steps.beyond(c, turn, 12.5), c.target(), c.home)
end
Naberius["naberius.fight"] = { length = 1e9, clip = "walk", move = stalk }

-- ───── Long Reach ─────
-- a fist as big as a door, and only as much of the sleeve as has come through the window
local function fist(d: D, cf: CFrame, k: number, reach: number)
	d:box(cf, Vector3.new(k, k * 0.92, k * 0.86), COAL, 1, "smooth")
	for i = -1.5, 1.5 do
		d:box(cf * CFrame.new(i * k * 0.25, k * 0.1, -k * 0.48), Vector3.new(k * 0.22, k * 0.62, k * 0.26), STONE, 1, "smooth")
		d:box(cf * CFrame.new(i * k * 0.25, k * 0.36, -k * 0.6), Vector3.new(k * 0.19, k * 0.05, k * 0.12), PALE, 1)
		d:box(cf * CFrame.new(i * k * 0.25, -k * 0.2, -k * 0.5), Vector3.new(k * 0.2, k * 0.24, k * 0.34), BLACK, 1, "smooth")
	end
	d:box(cf * CFrame.new(-k * 0.26, -k * 0.38, -k * 0.46) * CFrame.Angles(0, 0, 0.2), Vector3.new(k * 0.66, k * 0.26, k * 0.32), STONE, 1, "smooth")
	-- the cuff is wider than the hand, and the sleeve gets narrower behind it
	if reach > k * 0.5 then
		d:box(cf * CFrame.new(0, 0, k * 0.62), Vector3.new(k * 1.34, k * 1.26, k * 0.4), BLACK, 1, "smooth")
		d:box(cf * CFrame.new(0, 0, k * 0.42), Vector3.new(k * 1.4, k * 1.32, k * 0.06), PALE, 1)
		d:box(cf * CFrame.new(0, 0, k * 0.8), Vector3.new(k * 1.37, k * 1.29, k * 0.035), BLUE, 1)
	end
	local long = reach - k * 0.8
	if long > 0.1 then
		local n = if d.low then 1 else 3
		for i = 1, n do
			local own = long / n
			local wide = k * (1.12 - 0.1 * i)
			local arm = cf * CFrame.new(0, 0, k * 0.8 + own * (i - 0.5))
			d:box(arm, Vector3.new(wide, wide * 0.94, own * 1.02), if i % 2 == 0 then STONE else COAL, 1, "smooth")
			d:box(arm * CFrame.new(0, 0, own * 0.5), Vector3.new(wide * 1.05, wide * 0.99, k * 0.05), BLACK, 1, "smooth")
			for side = -1, 1, 2 do
				d:box(arm * CFrame.new(side * wide * 0.5, wide * 0.24, 0), Vector3.new(k * 0.04, k * 0.05, own), PALE, 1)
			end
		end
	end
end

Naberius["naberius.basic"] = {
	length = 1.2,
	move = Steps.behind(18, 74, 12.5, 0.6),
	draw = function(d: D, t: number, c: any)
		local h = t - c.hit
		local at = S.chest(c.target()) + UP * 0.4
		local shut = 1 - Ease.inCubic(Ease.at(h, 0.36, 0.5))
		-- the small window he puts his arm into
		local chest: CFrame = c.bone("Chest")
		local near = Ease.back(Ease.at(t, 0.04, 0.22)) * shut
		if near > 0.02 then
			local cf = chest * CFrame.new(1.7, 1.6, -3.9)
			Devil.window(d, cf, 3.4 * near, 3.4 * near, t, 1, SKY)
			d:light(cf.Position, BLUE, 10, 0.8 * near)
		end
		-- and the big one in the air over his enemies, where we can see it come
		local eye = S.eye(d, c)
		if not c.way then
			local right = flat(eye.RightVector, Vector3.xAxis)
			local mine = (c.root.Position - at):Dot(right)
			c.way = right * (if mine > 0 then -1 else 1) + flat(eye.LookVector, Vector3.zAxis) * 0.25
		end
		local from = at + c.way * 8.4 + UP * 8.2
		local gate = CFrame.lookAt(from, at)
		local wide = 7.4 * Ease.back(Ease.at(t, 0.12, 0.32)) * shut
		if wide > 0.05 then
			wall(d, gate, wide, wide, t, 1, 1, 0.22)
			d:light((gate * CFrame.new(0, 0, -2)).Position, BLUE, 18, 1.1 * shut)
			d:emit("mist", gate * CFrame.new(0, -wide * 0.3, -1), Vector3.new(wide, 1, 1), 1.2, 0.9 * shut, MIST)
			d:emit("sparkle", gate * CFrame.new(0, 0, -1), Vector3.new(wide, wide, 1), 0.6, 2 * shut, STAR)
		end
		local out = Ease.inCubic(Ease.at(t, c.hit - 0.12, c.hit)) * (1 - Ease.smooth(Ease.at(h, 0.16, 0.38)))
		local reach = out * (from - at).Magnitude * 0.92
		if reach > 0.3 then
			local size = 4.3 * math.min(1, reach / 2.6)
			local shake = if h > 0 and h < 0.12 then 0.25 * math.sin(h * 160) else 0
			fist(d, gate * CFrame.new(shake, 0, -reach) * CFrame.Angles(0, 0, 0.35), size, reach)
			if h < 0.06 then
				for i = -1, 1 do
					local a = (gate * CFrame.new(i * 2.2, 0.8 * math.abs(i), 0)).Position
					local b = (gate * CFrame.new(i * 2, 0.8 * math.abs(i), -reach)).Position
					d:lick(b, b:Lerp(a, 0.33), b:Lerp(a, 0.66), a, 1.2, 0.1, COMET, TAIL, 0.8, "soft")
				end
			end
		end
		if h >= 0 then
			local dir = gate.LookVector
			local ground = S.ground(c, c.target(), 0.14)
			local flatDir = flat(dir, Vector3.zAxis)
			local yaw = CFrame.lookAt(ground.Position, ground.Position + flatDir)
			if h < 0.1 then
				d:emit("burst", at, 1.8, 1.6, 1.2, STAR)
				d:emit("dust", ground.Position + UP * 0.4, Vector3.new(7, 0.4, 7), 1.8, 1.6)
			end
			plates(d, yaw, h, 2, 2.3, 2.2)
			rays(d, at, 9, 10, (1 - Ease.at(h, 0.02, 0.2)) * 0.9, 3, eye)
			pulse(d, yaw * CFrame.new(0, 0.1, 0), Ease.at(h, 0, 0.36), 1.4, 11, 2, 1)
			pulse(d, CFrame.lookAt(at, at + dir) * CFrame.Angles(-HALF, 0, 0), Ease.at(h, 0, 0.3), 1.6, 7, 1.6, 0.9)
			chips(d, at, h, { n = 16, seed = 3 + (c.seed or 0), speed = 17, up = 13, size = 1, life = 0.95, fall = 32, way = flatDir * 0.8, floor = c.to.Y })
			d:light(at, PALE, 26, 1.4 * (1 - Ease.at(h, 0, 0.35)))
		end
	end,
	cues = { { 0.05, "sound", "any.mirror" }, { 0.36, "sound", "any.heave" }, { "hit", "sound", "any.slam" }, { "hit", "sound", "glass.break" }, { "hit", "shake", 0.5 }, { "hit", "split", 0.4 }, { "hit", "stop", 0.05 }, { "hit", "burst" }, { 0.94, "sound", "any.shut" } },
}

-- ───── Falling Windows ─────
-- seven stand up in a row, from him to his enemies and past them. He touches the first
local ROW = 7
Naberius["naberius.dominoes"] = {
	length = 1.9,
	move = Steps.behind(24, 62, 17, 0.6),
	draw = function(d: D, t: number, c: any)
		local from = (c.root :: CFrame).Position
		local me = c.bone("Hips").Position
		from = Vector3.new(me.X, from.Y, me.Z)
		if not c.line then
			-- the row stays where it was put
			if t < c.hit * 0.66 then
				local to = c.to
				local gap = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
				c.row = { from = from, dir = flat(gap, Vector3.zAxis), far = gap.Magnitude }
			else
				c.line = c.row
			end
		end
		local row = c.line or c.row
		if not row then
			return
		end
		local dir: Vector3 = row.dir
		local step = math.max(3.6, (row.far + 9 - 3.6) / (ROW - 1))
		local wide, high = 7.6, 8.6
		for i = 1, ROW do
			local foot = row.from + dir * (3.6 + step * (i - 1)) + UP * (0.12 + 0.03 * i)
			local up = Ease.back(Ease.at(t, 0.02 + 0.035 * i, 0.18 + 0.035 * i))
			local fall = c.hit - 0.46 + 0.072 * (i - 1)
			local x = Ease.at(t, fall, fall + 0.26)
			local down = x * x * x
			local h = t - fall - 0.26
			local gone = Ease.inCubic(Ease.at(h, 0.5 + 0.03 * i, 0.72 + 0.03 * i))
			if up > 0.02 and gone < 1 then
				local k = 1 - 0.12 * math.abs(i - 4) / 3
				local cf = CFrame.lookAt(foot, foot + dir) * CFrame.Angles(-math.rad(88) * down, 0, 0) * CFrame.new(0, high * k * up * 0.5 * (1 - gone), 0)
				wall(d, cf, wide * k * (1 - 0.0 * gone), high * k * up * (1 - gone), t, if x <= 0 then 0.72 else 0.95, 1, 0.24)
				if x > 0 and x < 1 then
					-- the air it pushes away
					local top = (cf * CFrame.new(0, high * k * 0.5, 0)).Position
					for side = -1, 1, 2 do
						local a = top + cf.RightVector * side * wide * 0.42
						d:lick(a, a - dir * 1.6 + UP * 0.8, a - dir * 3.2 + UP * 1.0, a - dir * 4.6 + UP * 0.6, 0.7, 0.05, COMET, TAIL, 0.7, "soft")
					end
				end
			end
			if h > 0 and h < 0.6 then
				local mid = foot + dir * high * 0.5
				pulse(d, CFrame.lookAt(mid, mid + dir), Ease.at(h, 0, 0.34), wide * 0.5, wide * 1.05, 1.5, 0.9)
				if i % 2 == 0 or not d.low then
					chips(d, mid, h, { n = 5, seed = i * 11, speed = 15, up = 13, size = 0.85, life = 0.8, fall = 36, way = dir * 0.5, floor = foot.Y })
				end
				if h < 0.08 then
					d:emit("dust", mid, Vector3.new(wide, 0.4, high), 1.6, 1.2)
				end
				d:light(mid + UP * 2, BLUE, 16, 1.0 * (1 - h / 0.6))
			end
		end
	end,
	cues = {
		{ 0.06, "sound", "any.slide" }, { 0.2, "sound", "any.lock" }, { 0.46, "sound", "library.slam" }, { 0.46, "shake", 0.35 }, { 0.6, "sound", "hit.land.big" }, { 0.6, "shake", 0.5 }, { "hit", "split", 0.4 },
		{ 0.74, "sound", "any.boom" }, { 0.74, "shake", 0.6 }, { 0.88, "sound", "glass.burst" }, { 0.88, "shake", 0.7 },
	},
}

-- ───── One Step ─────
-- the floor opens under him. The next thing under his feet is his enemy
local DROP, FALL, LEAVE = 0.32, 0.6, 0.6
Naberius["naberius.step"] = {
	length = 2.2,
	move = function(t: number, c: any): CFrame?
		local from, to: Vector3 = Steps.own(c), c.to
		local h = t - c.hit
		if h > 1.2 then
			return nil
		elseif t < DROP then
			return from * CFrame.new(0, -18 * Ease.inQuad(Ease.at(t, 0.12, DROP)), 0)
		elseif t < FALL then
			return CFrame.new(to.X, c.root.Y - 40, to.Z) * from.Rotation
		elseif h < 0 then
			local x = Ease.at(t, FALL, c.hit)
			return Steps.facing(Vector3.new(to.X, c.root.Y + 27 * (1 - x * x), to.Z), c.root.Position, from)
		elseif h < LEAVE + 0.24 then
			return Steps.facing(Vector3.new(to.X, c.root.Y - 18 * Ease.inQuad(Ease.at(h, LEAVE, LEAVE + 0.22)), to.Z), c.root.Position, from)
		end
		return from * CFrame.new(0, -18 * (1 - Ease.outCubic(Ease.at(h, LEAVE + 0.24, LEAVE + 0.52))), 0)
	end,
	draw = function(d: D, t: number, c: any)
		local own, to = Steps.own(c), c.to
		local h = t - c.hit
		local ground = Vector3.new(to.X, c.root.Y, to.Z)
		local look = flat(own.LookVector, Vector3.zAxis)
		-- the hole under him, twice: when he goes and when he comes back
		local open = Ease.back(Ease.at(t, 0, 0.14)) * (1 - Ease.inCubic(Ease.at(t, DROP + 0.04, DROP + 0.16)))
		local again = Ease.outCubic(Ease.at(h, LEAVE + 0.14, LEAVE + 0.28)) * (1 - Ease.inCubic(Ease.at(h, LEAVE + 0.56, LEAVE + 0.7)))
		local wide = 9 * math.max(open, again)
		if wide > 0.05 then
			local at = Vector3.new(own.X, c.root.Y + 0.14, own.Z)
			Devil.window(d, level(at, look), wide, wide, t, 1, SKY)
			d:emit("mist", CFrame.new(at + UP * 0.5), Vector3.new(wide, 0.3, wide), 1.3, 1, MIST)
			d:light(at + UP * 2, BLUE, 18, 1.1 * wide / 9)
		end
		-- the mark on the ground closes in, and the light goes out inside it
		local warn = Ease.at(t, 0.16, c.hit)
		if warn > 0 and h < 0 then
			local cf = CFrame.lookAt(ground + UP * 0.16, ground + UP * 0.16 + look)
			local r = Ease.lerp(11, 6.4, Ease.outCubic(warn))
			d:box(cf, Vector3.new(r * 2, 0.06, r * 2), VOID, 0.55 * warn, "smooth")
			square(d, cf, r, 0.3, WHITE, warn)
			square(d, cf * CFrame.Angles(0, 0.5 * (1 - warn), 0), r * Ease.lerp(1.5, 1, Ease.inQuad(warn)), 0.16, BLUE, 0.7 * warn)
		end
		-- the hole in the sky
		local above = Ease.back(Ease.at(t, 0.36, 0.54)) * (1 - Ease.inCubic(Ease.at(h, 0.06, 0.24)))
		if above > 0.02 then
			local eye = S.eye(d, c)
			local lean = flat(eye.Position - ground, look)
			local cf = level(ground + UP * 17.5, lean) * CFrame.Angles(math.rad(24), 0, 0)
			Devil.window(d, cf, 13 * above, 13 * above, t, 1, SKY)
			d:light(ground + UP * 14, BLUE, 24, 1.2 * above)
			for i = 1, 4 do
				local a = i / 4 * TAU + 0.6
				local p = ground + UP * 16 + Vector3.new(math.cos(a), 0, math.sin(a)) * 4.4
				local down = 9 * Ease.at(t, FALL - 0.1, c.hit)
				d:lick(p - UP * down, p - UP * down * 0.66, p - UP * down * 0.33, p, 0.2, 1.1, COMET, MIDDLE, 0.6 * above, "soft")
			end
		end
		if h < 0 then
			return
		end
		-- both feet
		local yaw = CFrame.lookAt(ground, ground + look)
		plates(d, yaw, h, 3, 3, 3.6)
		if h < 0.1 then
			d:emit("burst", ground + UP * 1.2, Vector3.new(4, 1, 4), 2.6, 1, STAR)
			d:emit("dust", ground + UP * 0.5, Vector3.new(12, 0.4, 12), 2.6, 2)
		end
		pulse(d, CFrame.new(ground + UP * 0.2) * yaw.Rotation, Ease.at(h, 0, 0.42), 3, 17, 3, 1)
		pulse(d, CFrame.new(ground + UP * 0.24) * yaw.Rotation * CFrame.Angles(0, math.pi / 4, 0), Ease.at(h, 0.06, 0.5), 2, 13, 2, 0.8)
		chips(d, ground + UP * 1, h, { n = 22, seed = 8, speed = 24, up = 17, size = 1.25, life = 1.1, fall = 40, floor = ground.Y })
		rays(d, ground + UP * 2, 13, 11, 0.9 * (1 - Ease.at(h, 0.02, 0.24)), 5, S.eye(d, c))
		d:light(ground + UP * 4, PALE, 34, 1.5 * (1 - Ease.at(h, 0, 0.5)))
		-- and he is gone again before it settles
		local out = Ease.back(Ease.at(h, LEAVE - 0.16, LEAVE - 0.02)) * (1 - Ease.inCubic(Ease.at(h, LEAVE + 0.24, LEAVE + 0.36)))
		if out > 0.02 then
			Devil.window(d, level(ground + UP * 0.2, look), 9 * out, 9 * out, t, 1, SKY)
		end
	end,
	cues = {
		{ 0.02, "sound", "any.mirror" }, { 0.2, "sound", "any.fall" }, { 0.4, "sound", "any.dark" }, { "hit", "sound", "any.stomp" }, { "hit", "sound", "hit.land.big" }, { "hit", "sound", "glass.burst" },
		{ "hit", "shake", 0.9 }, { "hit", "split", 0.6 }, { "hit", "stop", 0.07 }, { "hit", "haze", 0.3 }, { "hit", "burst" }, { 1.56, "sound", "any.shut" },
	},
}

-- ───── Night Rain ─────
-- windows open over them one after another, and through each falls a piece of what is behind it
Naberius["naberius.rain"] = {
	length = function(c: any): number
		return S.last(c) + 1
	end,
	move = Steps.behind(10, 58, 16, 0.5),
	draw = function(d: D, t: number, c: any)
		local eye = S.eye(d, c)
		for i = 1, c.attack.count or 6 do
			local one = blow(c, i)
			local h = t - one.t
			if h > -0.62 and h < 0.95 then
				local at: Vector3 = one.at
				local s = i * 3.7
				local lean = Vector3.new(Ease.rand(s) - 0.5, 0, Ease.rand(s + 1) - 0.5) * 7
				local from = at + UP * 15 + lean
				local back = (from - at).Unit
				-- the square on the ground
				local mark = Ease.at(h, -0.6, 0)
				if h < 0 then
					local cf = CFrame.new(at + UP * 0.16) * CFrame.Angles(0, s, 0)
					local r = Ease.lerp(5.4, 2.6, Ease.outCubic(mark))
					d:box(cf, Vector3.new(r * 2, 0.06, r * 2), VOID, 0.5 * mark, "smooth")
					square(d, cf, r, 0.2, PALE, mark)
				end
				local open = Ease.back(Ease.at(h, -0.56, -0.38)) * (1 - Ease.inCubic(Ease.at(h, 0.08, 0.24)))
				if open > 0.02 then
					local cf = Draw.along(from, back) * CFrame.Angles(HALF, 0, s)
					Devil.window(d, cf, 5.2 * open, 5.2 * open, t, 1, SKY)
				end
				local x = Ease.at(h, -0.17, 0)
				local gone = Ease.at(h, 0.42, 0.62)
				if x > 0 and gone < 1 then
					local tip = from:Lerp(at - back * 1.4, x * x)
					splinter(d, tip, back, 8.5 * Ease.at(x, 0, 0.4), 1.5 * (1 - gone), 1 - gone)
					if h < 0.05 then
						d:lick(tip + back * 2, tip + back * 6, tip + back * 10, tip + back * 15, 1.9, 0.1, COMET, TAIL, 0.9, "soft")
					end
				end
				if h >= 0 then
					local hit = at + UP * 0.6
					if h < 0.08 then
						d:emit("burst", hit, 1.2, 1.1, 1, STAR)
					end
					rays(d, hit, 6, 7, 0.8 * (1 - Ease.at(h, 0.02, 0.18)), i, eye)
					pulse(d, CFrame.new(at + UP * 0.18) * CFrame.Angles(0, s, 0), Ease.at(h, 0, 0.36), 1, 6.4, 1.6, 0.9)
					chips(d, hit, h, { n = 6, seed = i * 9, speed = 15, up = 12, size = 0.8, life = 0.8, fall = 34, floor = at.Y })
					-- it does not stay: it goes out like a lamp
					if gone > 0 and h < 0.9 then
						d:emit("sparkle", at + UP * 3, Vector3.new(1.4, 5, 1.4), 0.5, 3 * (1 - Ease.at(h, 0.5, 0.9)), STAR)
					end
					d:light(hit + UP * 1.4, PALE, 17, 1.1 * (1 - Ease.at(h, 0, 0.4)))
				end
			end
		end
		-- his hand draws them down
		local hand: CFrame = c.socket("HandR")
		local on = Ease.at(t, 0.1, 0.4) * (1 - Ease.at(t, c.hit, c.hit + 0.3))
		if on > 0.02 then
			Devil.wire(d, CFrame.new(hand.Position + UP * 0.8) * CFrame.Angles(t * 3, t * 4, 0), 2 * on, 0.12, WHITE, 1)
			d:light(hand.Position, PALE, 14, 1.0 * on)
		end
	end,
	cues = { { 0.06, "sound", "any.mirror" }, { 0.36, "sound", "any.star" }, { "hit", "shake", 0.45 }, { "hit", "split", 0.3 }, { "hit", "sound", "frost.shatter" }, { "each", "sound", "glass.break" }, { "each", "shake", 0.3 } },
}

-- ───── Shut the Box ─────
-- a floor, four walls and a lid. He builds a room round them, and then there is less and less of it
local function box(d: D, t: number, c: any)
	local one, two = blow(c, 1).t, blow(c, 2).t
	local r = (c.attack.radius or 10) * 0.78
	local at: Vector3 = c.to + UP * 0.16
	local eye = S.eye(d, c)
	local look = flat(eye.Position - at, Vector3.zAxis)
	c.boxLook = c.boxLook or look
	local yaw = CFrame.lookAt(at, at + c.boxLook) * CFrame.Angles(0, math.rad(27), 0)
	local z = t - two
	local press = Ease.inCubic(Ease.at(t, two - 0.24, two))
	local k = 1 - 0.55 * press
	local high = r * 1.5
	if t < two then
		-- the floor
		local floor = Ease.back(Ease.at(t, 0.02, 0.26))
		wall(d, yaw * CFrame.Angles(-HALF, 0, 0), 2 * r * k * floor, 2 * r * k * floor, t, 0.9, 1, 0.2)
		d:light(at + UP * 3, BLUE, r * 2.4, (0.9 + 1.4 * press) * floor)
		-- the walls lie round it and then stand up, all at once
		local fold = Ease.inCubic(Ease.at(t, one - 0.17, one))
		local bounce = if t > one then 0.12 * math.exp(-9 * (t - one)) * math.sin((t - one) * 40) else 0
		for i = 0, 3 do
			local grow = Ease.outCubic(Ease.at(t, 0.16 + 0.05 * i, 0.4 + 0.05 * i))
			if grow > 0.02 then
				local side = yaw * CFrame.Angles(0, i * HALF, 0)
				local cf = side * CFrame.new(0, 0, -r * k) * CFrame.Angles(-HALF * (1 - fold) + bounce, 0, 0) * CFrame.new(0, high * k * grow * 0.5, 0)
				-- what stands between us and them is only a frame and a little light
				local front = side.LookVector:Dot(look) > 0.1
				wall(d, cf, 2 * r * k, high * k * grow, t, if fold > 0.5 and front then 0.14 + 0.3 * press else 0.66, if fold > 0.5 and front then 0.75 else 1, 0.2)
			end
		end
		-- the lid
		local lid = Ease.inCubic(Ease.at(t, one + 0.22, one + 0.42))
		if t > one + 0.12 then
			local cf = yaw * CFrame.new(0, high * k + 13 * (1 - lid), 0) * CFrame.Angles(-HALF, 0, 0.9 * (1 - lid))
			wall(d, cf, 2 * r * k, 2 * r * k, t, 0.6, Ease.at(t, one + 0.12, one + 0.24), 0.2)
		end
		-- edges of light run round it while it is pressed
		if press > 0 then
			square(d, yaw * CFrame.new(0, high * k * press, 0), r * k * 1.02, 0.22, PALE, press)
			d:emit("mist", yaw * CFrame.new(0, 1, 0), Vector3.new(r * 2.4 * k, 1, r * 2.4 * k), 1.6, 2, MIST)
		end
	end
	local h = t - one
	if h >= 0 and h < 0.7 then
		if h < 0.08 then
			d:emit("dust", yaw, Vector3.new(r * 2.6, 0.4, r * 2.6), 2.2, 2)
		end
		pulse(d, yaw, Ease.at(h, 0, 0.36), r, r * 1.7, 2.2, 1)
		for i = 1, 4 do
			local a = yaw * CFrame.Angles(0, (i + 0.5) * HALF, 0) * CFrame.new(0, 0.5, -r * 1.35)
			chips(d, a.Position, h, { n = 4, seed = i * 6, speed = 13, up = 14, size = 0.9, life = 0.8, fall = 36, floor = at.Y })
		end
	end
	local g = t - one - 0.42
	if g >= 0 and g < 0.4 and t < two then
		pulse(d, yaw * CFrame.new(0, high, 0), Ease.at(g, 0, 0.3), r, r * 1.35, 1.4, 1)
	end
	if z >= 0 then
		local mid = at + UP * high * 0.3
		if z < 0.12 then
			d:emit("burst", mid, Vector3.new(r * 0.5, r * 0.5, r * 0.5), r * 0.36, 1.4, STAR)
			d:emit("fireball", mid, r * 0.3, r * 0.22, 1, MIST)
		end
		rays(d, mid, r * 2.5, 15, 1 - Ease.at(z, 0.04, 0.3), 9, eye)
		pulse(d, yaw, Ease.at(z, 0, 0.46), r * 0.4, r * 2.1, 3.4, 1)
		pulse(d, yaw * CFrame.new(0, high * 0.4, 0) * CFrame.Angles(0, math.pi / 4, 0), Ease.at(z, 0.05, 0.5), r * 0.3, r * 1.6, 2.2, 0.8)
		chips(d, mid, z, { n = 30, seed = 17, speed = 30, up = 16, size = 1.5, life = 1.2, fall = 34, floor = at.Y })
		local light = Ease.bump(Ease.at(z, 0, 0.6))
		for i = 1, if d.low then 2 else 4 do
			-- what was in there goes straight up
			local a = i * 1.7
			local p = at + Vector3.new(math.cos(a), 0, math.sin(a)) * r * 0.16
			local top = r * 4.2 * Ease.outCubic(Ease.at(z, 0, 0.3))
			d:lick(p, p + UP * top * 0.33 + Vector3.new(math.sin(z * 9 + i), 0, 0) * 0.8, p + UP * top * 0.66 - Vector3.new(math.sin(z * 8 + i), 0, 0) * 0.8, p + UP * top, r * 0.75 * light, r * 0.16, if i % 2 == 0 then GLASS else COMET, TAIL, light, "soft")
		end
		-- one very small room is left, and it goes out
		local left = 1 - Ease.at(z, 0.5, 1.2)
		if left > 0.02 then
			local cf = CFrame.new(at + UP * (3.4 + z)) * CFrame.Angles(z * 3, z * 4, 0.6)
			Devil.wire(d, cf, 2.4 * left * Ease.outCubic(Ease.at(z, 0.05, 0.2)), 0.12, WHITE, left)
			d:ball(cf, 0.5 * left, WHITE, left)
		end
		d:light(mid, PALE, r * 3.6, 1.6 * (1 - Ease.at(z, 0, 0.6)))
	end
end
Naberius["naberius.special"] = {
	length = function(c: any): number
		return S.last(c) + 1.4
	end,
	move = Steps.behind(0, 46, 18, 0.4),
	draw = box,
	cues = {
		{ 0.03, "sound", "any.slide" }, { 0.3, "sound", "any.lock" }, { "hit", "sound", "any.clang" }, { "hit", "sound", "library.slam" }, { "hit", "shake", 0.7 }, { "hit", "split", 0.4 }, { "hit", "stop", 0.05 },
		{ 1.04, "sound", "porthole.lid" }, { 1.04, "shake", 0.4 }, { 1.16, "sound", "any.tighten" }, { "last", "sound", "library.crush" }, { "last", "sound", "glass.burst" }, { "last", "sound", "any.boom" },
		{ "last", "shake", 1 }, { "last", "split", 0.8 }, { "last", "impact", 0.05 }, { "last", "stop", 0.08 }, { "last", "haze", 0.4 },
	},
}

-- ───── The Smallest Room ─────
-- 0.00 a thin white square draws itself across the sky and turns out to be a window. 0.35 two hands take hold of its frame.
-- 0.58 he stands in it. 1.14 his face turns, click, 1.34 click. 1.52 he holds up both hands and looks at us through them.
-- 2.20 four walls stand up round the whole field. 2.70 the room is turned over, and the lid that shuts it is his face.
-- 3.20 the room lies on his palm. 3.40 it is made smaller. 4.10 he closes his hand. 4.24 he opens it again
local BIG, BACK, SINK = 4.1, 30, -8
local HIT, TURN, PALM, SQUEEZE, SHUT, OPEN, OVER = 2.2, 2.7, 3.2, 3.4, 4.1, 4.24, 4.8
local ROOM, TALL = 27, 46 -- from the middle to a wall, and how high it is
local CLOUD: { Color3 } = { hex("A9C4FF"), hex("6480F0"), hex("2C369A") }
local HAZE: { Color3 } = { hex("9A86FF"), hex("5A48C8"), hex("20246A") }
local CORE: { Color3 } = { hex("F2F7FF"), hex("A9C4FF"), hex("5468DC") }
local PURE: { Color3 } = { WHITE, WHITE, WHITE }
local SPIN, FULL = { 0, 0.95, 0.8, 0 }, { 1, 1, 1, 1 }

-- a black cube as big as a house, with lines of light round it. It turns a quarter at a time
local function block(d: D, cf: CFrame, size: number, t: number, seed: number, alpha: number)
	local beat = t * 0.9 + seed * 0.37
	local click = math.floor(beat) + Ease.back(math.clamp((beat % 1 - 0.6) / 0.4, 0, 1))
	local own = cf * CFrame.Angles(0.5 + seed, click * HALF, 0.35)
	d:box(own, Vector3.new(size, size, size), BLACK, alpha)
	d:box(own * CFrame.new(0, size * 0.17, 0), Vector3.new(size * 1.02, size * 0.028, size * 1.02), PALE, alpha)
	d:box(own * CFrame.new(-size * 0.2, 0, 0), Vector3.new(size * 0.028, size * 1.02, size * 1.02), PALE, alpha)
end

local BLOCKS = { { 58, 10, 24 }, { 80, 13, 40 }, { 100, 9, 12 }, { 122, 11, 50 }, { 238, 11, 46 }, { 260, 9, 14 }, { 281, 13, 38 }, { 303, 10, 20 }, { 20, 11, 34 }, { -28, 12, 22 } }
local function world(d: D, t: number, c: any)
	local place = c.realm
	if not place then
		return
	end
	local Realm = Kit.Realm
	local mid = place.at.Position
	local f = Steps.stage(c)
	-- the floor: dark glass in squares
	if place.open > 0.05 then
		local spot, reach = Realm.blot(place, place.open)
		d:post(CFrame.new(spot + UP * 0.1), math.max(1, reach * 2 - 5), 0.24, hex("0B0E22"), 1, "smooth")
		local n, gap = if d.low then 3 else 5, if d.low then 17 else 10
		for i = -n, n do
			local long = 2 * math.sqrt(math.max(1, 52 * 52 - (i * gap) ^ 2)) * place.open
			d:box(CFrame.new(mid + UP * 0.26) * f.Rotation * CFrame.new(i * gap, 0, 0), Vector3.new(0.22, 0.06, long), DEEP, 0.75)
			d:box(CFrame.new(mid + UP * 0.26) * f.Rotation * CFrame.new(0, 0, i * gap), Vector3.new(long, 0.06, 0.22), DEEP, 0.75)
		end
	end
	-- stars everywhere
	for i = 1, if d.low then 16 else 38 do
		local a, b = Ease.rand(i * 3.3) * 360, Ease.rand(i * 5.1)
		local size = 0.35 + 0.5 * Ease.rand(i * 9) ^ 3
		d:ball(Realm.edge(place, a, 6 + 58 * b, 4), size * (0.8 + 0.3 * math.sin(t * (2 + 3 * b) + i)), WHITE, place.sky)
	end
	-- ── the window. First its outline, one side after the other, then it opens like an eye
	local wide, high = 80, 58
	local frame = Realm.edge(place, 180, 33, 18)
	local open = Ease.outCubic(Ease.at(t, 0.2, 0.44)) * (1 - Ease.inCubic(Ease.at(t, 4.48, 4.68)))
	local line = 1 - Ease.at(t, 4.66, 4.76)
	local h = high * math.max(open, 0.02)
	if open > 0.02 then
		d:box(frame, Vector3.new(wide, h, 0.4), hex("1A2470"), 1)
		local function on(x: number, y: number): Vector3
			return frame * Vector3.new(x * wide, y * h, -0.9)
		end
		-- a cloud of light across it, so that a black shape in front of it stands out
		d:lick(on(-0.46, -0.3), on(-0.16, -0.18), on(0.14, 0.12), on(0.46, 0.34), h * 0.5, h * 0.42, CLOUD, SPIN, 0.95, "soft")
		d:lick(on(0.44, -0.36), on(0.2, -0.1), on(-0.14, 0.06), on(-0.44, 0.36), h * 0.36, h * 0.44, HAZE, SPIN, 0.85, "soft")
		d:lick(on(-0.24, 0.02), on(-0.08, 0.1), on(0.08, 0.04), on(0.24, 0.14), h * 0.42, h * 0.36, CORE, SPIN, 0.8, "soft")
		for i = 1, if d.low then 10 else 30 do
			local x, y = Ease.rand(i * 7.7) - 0.5, Ease.rand(i * 2.9) - 0.5
			d:ball(on(x * 0.94, y * 0.94), 0.4 + 1.1 * Ease.rand(i * 4.1) ^ 4, WHITE, 0.7 + 0.3 * math.sin(t * 5 + i))
		end
	end
	for i = 1, 4 do
		-- top, right, bottom, left
		local x = Ease.outQuad(Ease.at(t, 0.045 * (i - 1), 0.045 * i + 0.03))
		if x > 0 and line > 0 then
			local flatSide = i % 2 == 1
			local way = if i < 3 then 1 else -1
			local long = (if flatSide then wide else h) * x * line
			local cf = if flatSide then frame * CFrame.new(0, way * h / 2, -0.6) else frame * CFrame.new(way * wide / 2, 0, -0.6)
			local dark = 3.2 * open
			if dark > 0.1 then
				d:box(cf * (if flatSide then CFrame.new(0, way * 1.6, 0.4) else CFrame.new(way * 1.6, 0, 0.4)), if flatSide then Vector3.new(long + 6, dark, 2.4) else Vector3.new(dark, long + 6, 2.4), BLACK, 1)
			end
			d:box(cf, if flatSide then Vector3.new(long + 0.7, 0.7, 1.8) else Vector3.new(0.7, long + 0.7, 1.8), if open > 0.5 then PALE else WHITE, 1)
		end
	end
	for i, one in BLOCKS do
		if not (d.low and i > 6) then
			block(d, Realm.edge(place, one[1], (one[3] + 1.4 * math.sin(t * 0.9 + i)) * place.sky, 7 + 2 * (i % 2)), one[2] * place.sky, t, i, 1)
		end
	end
	for i = 0, 3 do
		d:emit("mist", Realm.edge(place, 180 + (i - 1.5) * 52, 5, 8), Vector3.new(30, 4, 4), 7, 1.1 * place.sky, MIST)
	end
	d:emit("sparkle", CFrame.new(mid + UP * 14), Vector3.new(70, 24, 70), 1.4, 5 * place.sky, STAR)
end

-- his hand, palm up, as big as a yard. cf: the middle of the palm, looking to where the fingers point. shut: 0 open, 1 a fist
local function palm(d: D, cf: CFrame, shut: number, k: number)
	d:box(cf * CFrame.new(0, -0.7 * k, 0), Vector3.new(7.6, 1.7, 7.2) * k, STONE, 1, "smooth")
	d:box(cf * CFrame.new(0, -0.1 * k, 0), Vector3.new(7.0, 0.7, 6.4) * k, COAL, 1, "smooth")
	for side = -1, 1, 2 do
		d:box(cf * CFrame.new(side * 3.84 * k, -0.7 * k, 0), Vector3.new(0.12, 0.3, 7.2) * k, PALE, 1)
	end
	d:box(cf * CFrame.new(0, -0.9 * k, 5.4 * k), Vector3.new(10.6, 4.6, 3.6) * k, BLACK, 1, "smooth")
	d:box(cf * CFrame.new(0, -0.9 * k, 3.7 * k), Vector3.new(11.0, 5.0, 0.3) * k, PALE, 1)
	for i = 1, 4 do
		local x = (i - 2.5) * 1.9 * k
		local slow = math.clamp(shut * 1.25 - 0.06 * math.abs(i - 2), 0, 1)
		local long = ({ 2.7, 3.1, 3.0, 2.4 })[i] * k
		local one = cf * CFrame.new(x, -0.5 * k, -3.4 * k) * CFrame.Angles(math.rad(6 + 82 * slow), 0, (i - 2.5) * -0.05)
		d:box(one * CFrame.new(0, 0, -long * 0.5), Vector3.new(1.62 * k, 1.5 * k, long), STONE, 1, "smooth")
		d:box(one * CFrame.new(0, -0.78 * k, -long * 0.5), Vector3.new(0.26 * k, 0.1 * k, long * 0.8), PALE, 1)
		local two = one * CFrame.new(0, 0, -long) * CFrame.Angles(math.rad(16 + 84 * slow), 0, 0)
		d:box(two * CFrame.new(0, 0, -long * 0.45), Vector3.new(1.5 * k, 1.36 * k, long * 0.9), COAL, 1, "smooth")
		d:box(two * CFrame.new(0, 0, 0), Vector3.new(1.66 * k, 1.52 * k, 0.16 * k), PALE, 1)
		local tip = two * CFrame.new(0, 0, -long * 0.9) * CFrame.Angles(math.rad(10 + 40 * slow), 0, 0)
		d:box(tip * CFrame.new(0, 0, -long * 0.28), Vector3.new(1.1 * k, 0.9 * k, long * 0.56), BLACK, 1, "smooth")
	end
	local thumb = cf * CFrame.new(4.0 * k, -0.2 * k, 0.6 * k) * CFrame.Angles(0, math.rad(-38 + 84 * shut), 0) * CFrame.Angles(math.rad(26 + 16 * shut), 0, 0)
	d:box(thumb * CFrame.new(0, 0, -1.5 * k), Vector3.new(1.8, 1.6, 3) * k, STONE, 1, "smooth")
	d:box(thumb * CFrame.new(0, 0, -3 * k) * CFrame.Angles(math.rad(24), math.rad(20 * shut), 0) * CFrame.new(0, 0, -1.1 * k), Vector3.new(1.5, 1.3, 2.2) * k, COAL, 1, "smooth")
	d:box(thumb * CFrame.new(0, 0, -3 * k), Vector3.new(1.94, 1.74, 0.16) * k, PALE, 1)
end

local function smallestRoom(d: D, t: number, c: any)
	local f = Steps.stage(c)
	local mid = f.Position
	local base = (f * CFrame.new(0, 0, BACK)).Position
	local eye = S.eye(d, c)
	-- ── he climbs in. Night runs over the sill and across the floor
	local step = Ease.at(t, 0.3, 0.9)
	if step > 0 and step < 1 then
		d:emit("mist", CFrame.new(base + UP * 5) * f.Rotation * CFrame.new(0, 0, 8), Vector3.new(56, 3, 4), 6, 3 * (1 - step), MIST)
		pulse(d, CFrame.new(base + UP * 0.6) * f.Rotation, Ease.at(t, 0.56, 1.04), 10, 46, 5, 0.9)
		chips(d, (f * CFrame.new(0, 8, BACK + 6)).Position, t - 0.34, { n = 18, seed = 21, speed = 34, up = 34, size = 3, life = 1.2, fall = 46, way = f.LookVector * 0.6, floor = mid.Y })
		d:light(base + UP * 22, BLUE, 60, 1.6 * Ease.bump(step))
	end
	-- ── the dial
	local face: CFrame = c.bone("Face")
	if t > 0.9 and t < 1.56 then
		Devil.window(d, face * CFrame.new(0, 0, -0.35), 1.72 * BIG, 1.72 * BIG, t, 0.0, BARE)
		for i, at in { 1.12, 1.32 } do
			local x = Ease.at(t, at, at + 0.26)
			pulse(d, face * CFrame.new(0, 0, -0.7) * CFrame.Angles(HALF, 0, 0), x, 4, 7.5 + i, 0.9, 1)
		end
		d:light((face * CFrame.new(0, 0, -6)).Position, PALE, 26, 0.9)
	end
	-- ── he measures them. The room is there already, but only its edges
	local plan = Ease.at(t, 1.54, 1.9)
	if plan > 0 and t < HIT + 0.02 then
		local r = Ease.lerp(44, ROOM, Ease.outCubic(plan))
		local floor = CFrame.new(mid + UP * 0.5) * f.Rotation
		square(d, floor, r, 0.5, WHITE, plan)
		d:box(floor * CFrame.new(0, -0.12, 0), Vector3.new(r * 2, 0.06, r * 2), VOID, 0.4 * plan, "smooth")
		local up = TALL * Ease.outCubic(Ease.at(t, 1.7, 2.08))
		for i = 0, 3 do
			local a = floor * CFrame.Angles(0, i * HALF, 0) * CFrame.new(r, up / 2, r)
			d:box(a, Vector3.new(0.34, up, 0.34), WHITE, plan)
		end
		square(d, floor * CFrame.new(0, up, 0), r, 0.34, WHITE, Ease.at(t, 1.9, 2.08))
		d:light(mid + UP * 8, BLUE, 50, 1.3 * plan)
	end
	-- ── four walls
	if t > HIT - 0.08 and t < PALM then
		local up = Ease.back(Ease.at(t, HIT - 0.07, HIT + 0.07))
		local h = t - HIT
		for i = 0, 3 do
			local side = CFrame.new(mid + UP * 0.4) * f.Rotation * CFrame.Angles(0, i * HALF, 0)
			local cf = side * CFrame.new(0, TALL * up * 0.5, -ROOM)
			-- we stand in it. The wall in front of him is thin, so that he is still seen
			local toward = side.LookVector:Dot(f.LookVector)
			local thin = toward < -0.5
			local behind = (cf:PointToObjectSpace(eye.Position)).Z < 0
			if not behind then
				wall(d, cf, ROOM * 2, TALL * up, t, if thin then 0.4 else 0.86, 1, 1.1)
				if not thin and not d.low then
					local function on(x: number, y: number): Vector3
						return cf * Vector3.new(x * ROOM * 2, y * TALL * up, 1.2)
					end
					d:lick(on(-0.42, -0.3), on(-0.14, 0.1), on(0.14, -0.06), on(0.42, 0.3), 17, 20, if i % 2 == 0 then HAZE else GLASS, SPIN, 0.7, "soft")
				end
			end
			if h > 0 and h < 0.8 then
				local foot = (side * CFrame.new(0, 0.4, -ROOM + 1)).Position
				chips(d, foot, h, { n = 7, seed = i * 9 + 2, speed = 30, up = 30, size = 2, life = 0.9, fall = 60, way = -side.LookVector * 0.6, floor = mid.Y })
				if h < 0.1 then
					d:emit("dust", CFrame.new(foot) * side.Rotation, Vector3.new(ROOM * 2, 1, 3), 4, 2)
				end
			end
		end
		pulse(d, CFrame.new(mid + UP * 0.7) * f.Rotation, 1 - Ease.at(h, 0, 0.5), 3, ROOM, 3, if h > 0 then 0.9 else 0)
		d:light(mid + UP * 14, PALE, 60, 0.8 + 1.4 * (1 - Ease.at(h, 0, 0.3)))
		-- what is loose in the room falls, first this way and then that way
		local spill = t - TURN
		if spill > 0 then
			for i = 1, if d.low then 8 else 18 do
				local a, b = Ease.rand(i * 3), Ease.rand(i * 7)
				local p = f * Vector3.new(ROOM * (0.9 - 2.2 * (spill * (0.7 + a)) ^ 1.6), 3 + TALL * 0.8 * b, (Ease.rand(i * 11) - 0.5) * ROOM * 1.6)
				local size = 1.4 + 2 * a
				local cf = CFrame.new(p) * CFrame.Angles(t * 5 * a, i, t * 4)
				d:box(cf, Vector3.new(size, size, size), BLACK, 1, "smooth")
				d:box(cf, Vector3.new(size * 1.05, size * 0.09, size * 1.05), PALE, 1)
			end
		end
		-- ── the lid. There are two eyes in it
		local lid = Ease.inCubic(Ease.at(t, 2.74, 3.0))
		if lid > 0 then
			local cf = CFrame.new(mid + UP * (TALL + 0.6)) * f.Rotation * CFrame.new(0, 0, ROOM * 2.1 * (1 - lid)) * CFrame.Angles(HALF, 0, 0)
			wall(d, cf, ROOM * 2, ROOM * 2, t, 1, 1, 1.2)
			local look = Ease.back(Ease.at(t, 3.0, 3.1))
			if look > 0.02 then
				for side = -1, 1, 2 do
					local function on(x: number, y: number): Vector3
						return cf * Vector3.new(side * x, y, if cf:PointToObjectSpace(eye.Position).Z < 0 then -1.4 else 1.4)
					end
					d:lick(on(3, -5), on(8, -2), on(14, 2), on(21, 7), 13 * look, 5 * look, CLOUD, SPIN, 0.8, "soft")
					d:lick(on(3.4, -5.4), on(8.5, -1.6), on(14, 2.4), on(20.5, 7.4), 8.4 * look, 0.3, PURE, FULL, 1, "hard")
				end
				d:light(mid + UP * 26, WHITE, 60, 1.5 * look)
			end
		end
	end
	-- ── on his palm
	if t >= PALM and t < OPEN + 0.02 then
		local hand: CFrame = c.bone("HandR")
		local near = Ease.back(Ease.at(t, SQUEEZE - 0.05, SQUEEZE + 0.06))
		local last = Ease.inCubic(Ease.at(t, SHUT - 0.09, SHUT))
		local size = 6.6 * (1 - 0.32 * near) * (1 - 0.9 * last)
		local fear = 0.14 * near * (1 - last)
		local cup = CFrame.new(hand.Position + UP * 0.6) * f.Rotation
		palm(d, cup, 0.12 + 0.3 * near + 0.58 * last, 1)
		local at = cup.Position + UP * (1.6 + size * 0.5) + f.LookVector * 0.6 + Vector3.new(math.sin(t * 71), math.sin(t * 57), math.sin(t * 63)) * fear
		local cf = CFrame.new(at) * f.Rotation * CFrame.Angles(0, 0.5 + 0.3 * t, 0)
		if last < 1 then
			d:box(cf, Vector3.new(size, size, size), hex("18206A"), 0.5)
			Devil.wire(d, cf, size, 0.2, WHITE, 1)
			-- they are still in there
			for i = 1, 7 do
				local a = i * 2.4
				local p = cf * Vector3.new(math.cos(a) * size * 0.28, -size * 0.36 + math.abs(math.sin(t * 9 + i)) * size * 0.05, math.sin(a) * size * 0.28)
				d:box(CFrame.new(p), Vector3.new(size * 0.06, size * 0.15, size * 0.06), if i == 1 then PALE else BLACK, 1)
			end
			d:ball(cf, size * 0.1 * (1 + near), WHITE, 1)
			d:light(at, PALE, 26, 1.1 + 0.6 * near)
			d:emit("sparkle", CFrame.new(at), size, 0.8, 3, STAR)
			local h = t - SQUEEZE
			if h >= 0 then
				pulse(d, cf * CFrame.new(0, -size * 0.5, 0), Ease.at(h, 0, 0.3), size * 0.5, size * 1.5, 1.2, 1)
				chips(d, at, h, { n = 10, seed = 44, speed = 13, up = 9, size = 0.8, life = 0.8, fall = 20 })
				rays(d, at, 14, 9, 0.7 * (1 - Ease.at(h, 0.02, 0.25)), 3, eye)
			end
		end
		-- the hand is shut, and light still comes out between the fingers
		local g = t - SHUT
		if g >= 0 then
			rays(d, cup.Position + UP * 2.6 + f.LookVector * 2, 30 * Ease.outQuint(Ease.at(g, 0, 0.1)), 15, 0.85, 13, eye)
			d:light(at + f.LookVector * 5, WHITE, 44, 1.5)
			if g < 0.08 then
				d:emit("burst", cup.Position + UP * 3 + f.LookVector * 3, 2.4, 2.4, 1.1, STAR)
			end
		end
	end
	-- ── he opens it
	local h = t - OPEN
	if h >= 0 then
		local floor = CFrame.new(mid + UP * 0.6) * f.Rotation
		if h < 0.12 then
			d:emit("burst", mid + UP * 6, Vector3.new(16, 8, 16), 8, 1.6, STAR)
			d:emit("fireball", mid + UP * 4, 10, 6, 1, MIST)
			d:emit("dust", mid, Vector3.new(40, 1, 40), 5, 3)
		end
		rays(d, mid + UP * 7, 58, 20, 1 - Ease.at(h, 0.06, 0.42), 23, eye)
		for i = 0, 2 do
			pulse(d, floor * CFrame.new(0, i * 2, 0) * CFrame.Angles(0, i * math.pi / 4, 0), Ease.at(h, 0.05 * i, 0.5 + 0.05 * i), 5, 50 - 8 * i, 6 - i, 1)
		end
		chips(d, mid + UP * 3, h, { n = 42, seed = 61, speed = 50, up = 44, size = 2.3, life = 1.2, fall = 62, way = f.LookVector * -0.35, floor = mid.Y })
		local on = Ease.outQuint(Ease.at(h, 0, 0.14)) * (1 - 0.6 * Ease.at(h, 0.3, 0.56))
		for i = 1, if d.low then 3 else 6 do
			local a = i * 1.1
			local p = mid + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.4
			local sway = Vector3.new(math.sin(t * 9 + i), 0, math.cos(t * 7 + i)) * 2.6
			d:lick(p, p + UP * 24 + sway, p + UP * 46 - sway, p + UP * 74, (if i == 1 then 5 else 13) * on, 3, if i == 1 then CORE elseif i % 2 == 0 then HAZE else GLASS, TAIL, 0.75 * on, "soft")
		end
		d:light(mid + UP * 14, PALE, 60, 1.4 * (1 - Ease.at(h, 0, 0.6)))
	end
end

Naberius["naberius.ultimate"] = {
	hit = HIT,
	length = OVER,
	blows = { 0, TURN - HIT, SQUEEZE - HIT, SHUT - HIT },
	scene = {
		realm = {
			sky = { "3A4AB4", "222C80", "121846", "080B20" },
			floor = { "080A18" },
			rim = "9FB8FF",
			things = world,
		},
		beast = function(t: number, c: any): (CFrame, number)
			local rise = Ease.outCubic(Ease.at(t, 0.14, 0.6))
			local drop = Ease.inCubic(Ease.at(t, OPEN + 0.04, 4.5))
			return Steps.stage(c) * CFrame.new(0, SINK - 62 * (1 - rise) - 88 * drop, BACK + 7 * (1 - Ease.at(t, 0.3, 0.66))), BIG
		end,
		camera = function(t: number, c: any): (Vector3, Vector3, number, number?)
			local f = Steps.stage(c)
			local function at(x: number, y: number, z: number): Vector3
				return (f * CFrame.new(x, y, z)).Position
			end
			if t < 1.0 then
				-- from the ground, behind the enemies: a line in the sky, then hands, then all of him
				local x = Ease.smooth(Ease.at(t, 0, 0.5))
				local out = Ease.outCubic(Ease.at(t, 0.4, 0.95))
				return at(-9 + 4 * x + 4 * out, 2.6 + 0.8 * x, -18 - 26 * out), at(0, 27 + 7 * x - 5 * out, BACK), 76 + 2 * out, math.rad(3 - 3 * out)
			elseif t < 1.5 then
				-- his face. Click, and click
				local x = Ease.at(t, 1.0, 1.5)
				local face = c.bone("Face").Position
				return face + f:VectorToWorldSpace(Vector3.new(-9 + 6 * x, -4 + 2 * x, -29 + 7 * x)), face + UP * 0.6, 54 - 4 * x, 0
			elseif t < 2.06 then
				-- past the enemies: he looks at us between his two hands
				local x = Ease.outCubic(Ease.at(t, 1.5, 2.06))
				return at(5 - 5 * x, 5 + 3 * x, -43 + 4 * x), at(0, 30, 24), 72 - 6 * x, 0
			elseif t < TURN then
				-- from one corner: the walls
				local x = Ease.outCubic(Ease.at(t, 2.06, TURN))
				return at(-20 + 2 * x, 7 + 3 * x, -23 + 2 * x), at(7, 17 + 3 * x, 14), 90, math.rad(2)
			elseif t < PALM then
				-- from the floor, straight up: everything turns, and then the lid
				local x = Ease.at(t, TURN, PALM)
				return at(0, 9.5, -2), at(0, 34, -1.2), 100 - 6 * x, HALF * Ease.back(Ease.at(t, TURN, TURN + 0.2))
			elseif t < OPEN then
				local x = Ease.at(t, PALM, OPEN)
				local hand = c.bone("HandR").Position
				return hand + f:VectorToWorldSpace(Vector3.new(-13 + 5 * x, 13 - 3 * x, -24 + 5 * Ease.smooth(x))), hand + UP * (3.6 - 0.6 * x) + f.LookVector * 1.5, 56 - 7 * x, math.rad(3 - 3 * x)
			end
			-- and back out there, where it all comes out again
			local x = Ease.outCubic(Ease.at(t, OPEN, OVER))
			return at(13 + 7 * x, 13 + 13 * x, -46 + 1 * x), at(0, 20 - 8 * x, 5), 80, 0
		end,
		dim = function(t: number): number
			return 0.16 * Ease.at(t, 0, 0.3) * (1 - Ease.at(t, 4.2, OVER))
		end,
		tint = function(t: number): (Color3, number)
			return hex("4058D8"), 0.06 * Ease.at(t, 0.5, 1.4) * (1 - Ease.at(t, 4.1, OVER))
		end,
	},
	draw = smallestRoom,
	stay = 12,
	-- the floor of the room never came back: a square hole with the sky in it, its tiles still in the air, and the last cube over it
	after = function(d: D, t: number, c: any, depth: any)
		local f = Steps.stage(c)
		local mid = f.Position
		local long = if depth then depth.after else 12
		local r = if depth then depth.radius else 26
		local on = Ease.back(Ease.at(t, 0.5, 0.9)) * (1 - Ease.inCubic(Ease.at(t, long - 0.7, long)))
		if on <= 0.02 then
			return
		end
		local yaw = f.Rotation * CFrame.Angles(0, 0.5, 0)
		local half = r * 0.62
		Devil.window(d, CFrame.new(mid + UP * 0.2) * yaw * CFrame.Angles(-HALF, 0, 0), half * 2 * on, half * 2 * on, t, 1, { pane = NIGHT, glow = GLASS, frame = PALE, star = WHITE, seed = 31, stars = if d.low then 12 else 30, deep = 1.4, bare = true } :: any)
		square(d, CFrame.new(mid + UP * 0.24) * yaw, half * on, 0.22, PALE, on, 0.16)
		square(d, CFrame.new(mid + UP * 0.2) * yaw, (half + 0.7) * on, 1.2, BLACK, on, 0.3)
		for i = 1, if d.low then 2 else 4 do
			-- clouds of light far down in it
			local a = i * 1.7 + t * 0.05
			local p = mid + UP * 0.34 + Vector3.new(math.cos(a), 0, math.sin(a)) * half * 0.4
			local dir = Vector3.new(math.cos(a + 1.3), 0, math.sin(a + 1.3)) * half * 0.55
			d:lick(p - dir, p - dir * 0.3 + UP * 0.02, p + dir * 0.3 + UP * 0.02, p + dir, half * 0.6, half * 0.5, if i % 2 == 0 then HAZE else CLOUD, SPIN, 0.5 * on, "soft")
		end
		for i = 1, if d.low then 10 else 22 do
			local a, b = Ease.rand(i * 3), Ease.rand(i * 5 + 2)
			local side = i % 4
			local along = (a - 0.5) * 2 * half * 1.1
			local out = half * (1.12 + 0.3 * b)
			local cf = CFrame.new(mid) * yaw * CFrame.Angles(0, side * HALF, 0) * CFrame.new(along, (0.4 + 2.8 * b + 0.3 * math.sin(t * 1.2 + i)) * on, -out) * CFrame.Angles((a - 0.5) * 0.9, i, (b - 0.5) * 0.8)
			local w = 2.2 + 1.8 * a
			d:box(cf, Vector3.new(w, 0.6, w), STONE, 1, "slate")
			d:box(cf * CFrame.new(0, -0.05, 0), Vector3.new(w * 1.03, 0.1, w * 1.03), PALE, on)
		end
		for i = 1, if d.low then 3 else 6 do
			-- splinters that came down round it
			local a = i / 6 * TAU + 0.4
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			local in1 = Ease.at(t, 0.3 + 0.06 * i, 0.5 + 0.06 * i)
			if in1 > 0 then
				local tip = mid + out * r * (0.95 + 0.12 * Ease.rand(i)) - UP * (1.2 - 26 * (1 - in1 * in1) + 6 * (1 - on))
				splinter(d, tip, (UP + out * (0.25 + 0.3 * Ease.rand(i * 3))).Unit, 9 + 4 * Ease.rand(i * 7), 1.7, 1)
			end
		end
		Devil.cubes(d, CFrame.new(mid), t, { n = 12, near = r * 0.3, far = r * 0.95, low = 2, high = 15, size = 1.7, dark = BLACK, glow = PALE, seed = 77, spin = 0.14, rise = on } :: any)
		local ghost = Ease.at(t, 0.8, 1.3) * (1 - Ease.at(t, 4, 5.4))
		if ghost > 0.02 then
			local cf = CFrame.new(mid + UP * (11 + 0.6 * math.sin(t * 1.3))) * CFrame.Angles(0.62, t * 0.5, 0.62)
			Devil.wire(d, cf, 8 * ghost, 0.22, PALE, 0.8 * ghost)
			d:box(cf * CFrame.Angles(t * 0.7, 0, t), Vector3.new(2, 2, 2) * ghost, WHITE, ghost)
			d:light(cf.Position, PALE, 30, 1.0 * ghost)
		end
		d:emit("mist", CFrame.new(mid + UP * 0.8), Vector3.new(half * 2.4, 0.4, half * 2.4), 3, 1.4 * on, MIST)
		d:emit("sparkle", CFrame.new(mid + UP * 6), Vector3.new(half * 2, 10, half * 2), 0.9, 4 * on, STAR)
		d:light(mid + UP * 3, BLUE, r * 1.7, 1.4 * on)
	end,
	cues = {
		{ 0.0, "sound", "library.dark" }, { 0.2, "sound", "any.mirror" }, { 0.36, "sound", "any.stomp" }, { 0.36, "shake", 0.5 }, { 0.5, "sound", "devil.choir" }, { 0.62, "shake", 0.6 }, { 0.62, "haze", 0.3 },
		{ 0.8, "vignette", 0.5, "0A0E30" }, { 1.12, "sound", "any.lock" }, { 1.12, "shake", 0.2 }, { 1.32, "sound", "any.lock" }, { 1.32, "shake", 0.2 }, { 1.54, "sound", "any.slide" }, { 1.56, "split", 0.5 },
		{ "hit", "sound", "library.slam" }, { "hit", "sound", "any.boom.big" }, { "hit", "impact", 0.06 }, { "hit", "stop", 0.08 }, { "hit", "shake", 1 }, { "hit", "split", 0.7 },
		{ TURN, "sound", "any.heave" }, { TURN, "shake", 0.8 }, { 3.0, "sound", "porthole.lid" }, { 3.0, "shake", 0.7 }, { 3.02, "sound", "library.eyes" }, { 3.04, "split", 0.5 },
		{ SQUEEZE, "sound", "library.crush" }, { SQUEEZE, "shake", 0.5 }, { SQUEEZE + 0.2, "sound", "any.tighten" }, { SHUT - 0.2, "sound", "hush.long" },
		{ SHUT, "sound", "any.slam" }, { SHUT, "impact", 0.06 }, { SHUT, "stop", 0.12 }, { SHUT, "shake", 0.7 },
		{ OPEN, "sound", "burst.S" }, { OPEN, "sound", "glass.burst" }, { OPEN, "shake", 1 }, { OPEN, "split", 1 }, { OPEN, "haze", 0.6 },
	},
}

-- the hole that stays after him. c.to, c.radius, c.time; c.enemy = it hurts players
Naberius["naberius.linger"] = {
	length = function(c: any): number
		return (c.time or 8) + 0.4
	end,
	draw = function(d: D, t: number, c: any)
		local r, long = c.radius or 12, c.time or 8
		local on = Ease.back(Ease.at(t, 0, 0.4)) * (1 - Ease.inCubic(Ease.at(t, long - 0.4, long + 0.2)))
		if on > 0.02 then
			Devil.window(d, level(c.to + UP * 0.2, Vector3.zAxis), r * 1.7 * on, r * 1.7 * on, t, 1, SKY)
			d:emit("mist", CFrame.new(c.to + UP * 0.6), Vector3.new(r * 2, 0.3, r * 2), 1.6, 1.2 * on, MIST)
			d:light(c.to + UP * 2, BLUE, r * 2, 1.1 * on)
		end
	end,
	cues = { { 0, "sound", "any.mirror" } },
}

-- ───── when you have to fight him ─────
Naberius["naberius.wild1"] = { length = Naberius["naberius.special"].length, draw = box, cues = { { 0.1, "sound", "any.slide" }, { "hit", "sound", "library.slam" }, { "hit", "shake", 0.5 }, { "last", "sound", "library.crush" }, { "last", "sound", "glass.burst" }, { "last", "shake", 0.8 } } }
Naberius["naberius.wild2"] = { length = 2.4, draw = Naberius["naberius.dominoes"].draw, cues = { { 0.1, "sound", "any.slide" }, { "hit", "sound", "library.slam" }, { "hit", "shake", 0.6 }, { "last", "sound", "glass.burst" } } }
Naberius["naberius.wild3"] = { length = Naberius["naberius.rain"].length, draw = Naberius["naberius.rain"].draw, cues = { { 0.1, "sound", "any.mirror" }, { "hit", "shake", 0.45 }, { "hit", "sound", "frost.shatter" }, { "each", "sound", "glass.break" }, { "each", "shake", 0.3 } } }

return Naberius
