--!strict
-- Real fire for every burning beast: ragged tongues with a hot heart and dark tips, black smoke, embers, burning ground,
-- cracks that creep and glow, and a crater of broken stone. Ribbons give it its shape, the engine's particles its body.
-- Kit.Blaze, for looks, auras and effects alike.
local Ease = require(script.Parent.Ease)
local DrawModule = require(script.Parent.Draw)
local Draw = DrawModule
type D = DrawModule.Draw

local hex = Color3.fromHex
local UP = Vector3.new(0, 1, 0)
local Blaze = {}

-- one table for each run of colours, handed over again every frame
export type Tone = { edge: { Color3 }, body: { Color3 }, heart: { Color3 }, pour: { Color3 }?, core: { Color3 }?, rise: { Color3 }?, shine: { Color3 }?, glow: Color3, vein: { Color3 } }
Blaze.fireTone = {
	edge = { hex("C8380C"), hex("8E1A08"), hex("330B08"), hex("140A0A") },
	body = { hex("FFC256"), hex("FF7A1C"), hex("C62E08"), hex("4A0C04") },
	heart = { hex("FFFBEA"), hex("FFE08A"), hex("FF8A2A") },
	rise = { hex("FFC05A"), hex("FF8A2A"), hex("F0601A"), hex("C83E0E") },
	shine = { hex("FFF2CC"), hex("FFD88A"), hex("FFB04A"), hex("FF8A2E") },
	glow = hex("FF8A34"),
	vein = { hex("5A1206"), hex("E04A10"), hex("FFC45C"), hex("FFF6DC") },
} :: Tone
-- hellfire: redder, with a black edge
Blaze.hellTone = {
	edge = { hex("A01410"), hex("5E0A10"), hex("1E070C"), hex("0C060A") },
	body = { hex("FF9A3A"), hex("F03A14"), hex("9A0E12"), hex("2E0408") },
	heart = { hex("FFF6E2"), hex("FFC46A"), hex("FF5A1E") },
	pour = { hex("FFC070"), hex("FF7A2A"), hex("DE2E14"), hex("8E0E14"), hex("22060A") },
	core = { hex("FFD9A0"), hex("FF9038"), hex("DE3216"), hex("6A0B10"), hex("16080A") },
	rise = { hex("F4701F"), hex("DE3E18"), hex("AE2214"), hex("701014") },
	shine = { hex("FFCB8A"), hex("FF923E"), hex("F05E22"), hex("C4341A") },
	glow = hex("FF5A26"),
	vein = { hex("3E060A"), hex("C41A14"), hex("FF7A2E"), hex("FFE9BE") },
} :: Tone

local EDGE_FADE = { 0.55, 0.95, 0.75, 0 }
local BODY_FADE = { 0.75, 1, 0.6, 0 }
local HEART_FADE = { 0.9, 0.85, 0 }
local STREAK_FADE = { 0, 0.9, 0.9, 0 }

-- one tongue. x: 0 it licks up, 0.55 it tears off, 1 it is gone. foot: where it stands. up: its way (any length)
function Blaze.tongue(d: D, foot: Vector3, up: Vector3, size: number, x: number, t: number, seed: number, tone: Tone, plain: boolean?)
	if x <= 0 or x >= 1 or size < 0.05 then
		return
	end
	local way = up.Unit
	local side = d.eye.RightVector
	side = (side - way * side:Dot(way))
	side = if side.Magnitude < 0.05 then d.eye.UpVector else side.Unit
	local off = math.max(0, (x - 0.5) / 0.5)
	local long = size * math.min(1, 0.3 + x * 1.7) * (1 - 0.6 * off * off)
	local a = foot + way * size * 0.95 * off
	local sway = math.sin(t * (6.2 + 3 * Ease.rand(seed)) + seed * 7)
	local curl = math.sin(t * (9.4 + 3 * Ease.rand(seed + 3)) + seed * 3.1)
	local b1 = a + way * long * 0.34 + side * long * 0.17 * sway
	local b2 = a + way * long * 0.72 - side * long * (0.22 * sway + 0.1 * curl)
	local tip = a + way * long + side * long * (0.14 * curl + 0.1 * sway)
	local w = size * 0.5 * (1 - 0.75 * off) * math.min(1, x * 6)
	local alpha = 1 - off ^ 2.4
	local near = d.eye.LookVector * -0.06 * size
	if not plain then
		d:lick(a - near, b1 - near, b2 - near, tip + way * long * 0.12 - near, w * 1.35, w * 0.36, tone.edge, EDGE_FADE, alpha * 0.92, "dark")
	end
	d:lick(a, b1, b2, tip, w, w * 0.2, tone.body, BODY_FADE, alpha, "soft")
	if not (plain and d.low) then
		d:lick(a + near, a:Lerp(b1, 0.8) + near, a:Lerp(b2, 0.66) + near, a:Lerp(tip, 0.62) + near, w * 0.62, w * 0.12, tone.heart, HEART_FADE, alpha * (1 - off), "soft")
	end
end

export type Fire = { wide: number, high: number, seed: number?, on: number?, tongues: number?, smoke: number?, embers: number?, up: Vector3?, tone: Tone?, body: number?, light: number? }
-- a whole fire standing at a place. high: how far the tongues reach. on 0 to 1. smoke, embers, body: 1 is usual, 0 leaves them out
function Blaze.fire(d: D, at: Vector3, t: number, o: Fire)
	local on = o.on or 1
	if on <= 0.03 then
		return
	end
	local tone, seed, up = o.tone or Blaze.fireTone, o.seed or 1, o.up or UP
	local high, wide = o.high * on, o.wide
	local cf = Draw.along(at, up)
	local scale = high / 3.4
	local body = o.body or 1
	if body > 0 then
		d:emit("blaze", cf * CFrame.new(0, high * 0.06, 0), Vector3.new(wide, high * 0.08, wide), scale, body * on, tone.pour)
		d:emit("heart", cf * CFrame.new(0, high * 0.06, 0), Vector3.new(wide * 0.6, high * 0.05, wide * 0.6), scale * 0.8, body * on * 0.6, tone.core)
	end
	if (o.smoke or 1) > 0 then
		d:emit("soot", cf * CFrame.new(0, high * 0.85, 0), Vector3.new(wide * 0.7, high * 0.2, wide * 0.7), scale * 0.72, (o.smoke or 1) * on)
	end
	if (o.embers or 1) > 0 then
		d:emit("embers", cf * CFrame.new(0, high * 0.3, 0), Vector3.new(wide, high * 0.4, wide), math.max(0.8, scale * 0.6), (o.embers or 1) * on)
	end
	local n = o.tongues or 4
	n = if d.low then math.ceil(n * 0.5) else n
	for i = 1, n do
		local s = seed * 3.7 + i * 1.93
		local own = t * (1.25 + 0.5 * Ease.rand(s)) + Ease.rand(s + 1)
		local x, k = own % 1, math.floor(own)
		local turn, far = Ease.rand(s + k * 2.7) * 2 * math.pi, 0.46 * wide * math.sqrt(Ease.rand(s + k * 5.1))
		local foot = (cf * CFrame.new(math.cos(turn) * far, 0, math.sin(turn) * far)).Position
		local lean = cf:VectorToWorldSpace(Vector3.new(math.cos(turn) * 0.16, 1, math.sin(turn) * 0.16))
		Blaze.tongue(d, foot, lean, high * (0.72 + 0.5 * Ease.rand(s + k * 1.3)) * (1 - 0.5 * far / math.max(wide, 0.1)), x, t, s, tone, i % 2 == 0)
	end
	if (o.light or 1) > 0 then
		d:light(at + up.Unit * high * 0.5, tone.glow, high * 3.4, 0.9 * on * (o.light or 1) * (0.88 + 0.12 * math.sin(t * 19 + seed)))
	end
end

local COLUMN_FADE = { 0.9, 1, 1, 0.75 }
-- a column of fire that goes up through the sky. x 0 it breaks out, 1 it is gone. rich: the big one, with everything
function Blaze.column(d: D, at: Vector3, t: number, x: number, wide: number, high: number, seed: number, rich: boolean, tone: Tone?)
	if x <= 0 or x >= 1 then
		return
	end
	local look = tone or Blaze.hellTone
	local up = Ease.outCubic(math.min(1, x * 6))
	local thin = 1 - Ease.at(x, 0.5, 1) ^ 1.6
	local r = wide * thin
	local h = high * up
	local side = Vector3.new(d.eye.RightVector.X, 0, d.eye.RightVector.Z)
	side = if side.Magnitude < 0.05 then Vector3.xAxis else side.Unit
	local near = Vector3.new(d.eye.LookVector.X, 0, d.eye.LookVector.Z) * -0.2 * r
	-- its body: broad ribbons that sway against each other, dark outside, bright inside
	for i = 1, if d.low then 2 else 4 do
		local sway = side * r * (0.14 + 0.05 * i) * math.sin(t * (5 + 2.3 * i) + seed + i * 2.1)
		local off = side * r * 0.24 * (if i == 2 then 1 elseif i == 3 then -1 else 0) + near * i * 0.25
		local w = r * (if i == 1 then 4.6 elseif i == 4 then 1.7 else 2.7) * (1 + 0.05 * math.sin(t * 37 + i))
		local colors = if i == 1 then look.edge elseif i == 4 or d.low then (look.shine or look.heart) else (look.rise or look.body)
		d:lick(at + off, at + off + UP * h * 0.33 + sway, at + off + UP * h * 0.66 - sway, at + off + UP * h * (if i == 4 then 0.86 else 1), w * 1.15, w * 0.8, colors, COLUMN_FADE, thin * (if i == 4 then 0.9 else 1), if i == 1 then "dark" else "soft")
	end
	-- fire racing up around it
	local n = if d.low then 6 elseif rich then 24 else 9
	for i = 1, n do
		local s = seed + i * 2.17
		local own = t * (2.1 + 0.9 * Ease.rand(s)) + Ease.rand(s + 4)
		local k = own % 1
		local turn = i * 2.4 + t * 1.6 + math.floor(own) * 1.7
		local long = h * (0.2 + 0.16 * Ease.rand(s + 2))
		local y = (h + long) * k - long * 0.6
		local out = Vector3.new(math.cos(turn), 0, math.sin(turn))
		local across = Vector3.new(-out.Z, 0, out.X)
		local a = at + out * r * 0.55 + UP * math.max(0, y)
		local b = at + out * r * (0.85 + 0.6 * k) + across * r * 0.4 + UP * math.min(h, y + long)
		if (b - a).Magnitude > 1 then
			local w = r * (0.9 + 0.4 * Ease.rand(s + 1)) * Ease.bump(math.clamp(0.12 + k * 0.8, 0, 1))
			d:lick(a, a:Lerp(b, 0.33) + out * r * 0.35, a:Lerp(b, 0.7) - across * r * 0.45, b, w, w * 0.4, if i % 3 == 0 then look.edge else look.body, STREAK_FADE, thin, if i % 3 == 0 then "dark" else "soft")
		end
	end
	local scale = wide / 1.9
	d:emit("blaze", CFrame.new(at + UP * h * 0.42), Vector3.new(r * 1.7, h * 0.8, r * 1.7), scale, (if rich then 2.6 else 1) * thin, look.pour)
	d:emit("fireball", CFrame.new(at + UP * wide * 0.3), Vector3.new(r * 1.4, 0.5, r * 1.4), scale * 0.8, (if rich then 0.4 else 0.2) * thin, look.core)
	d:emit("soot", CFrame.new(at + UP * h * 0.75), Vector3.new(r * 2.6, h * 0.45, r * 2.6), scale * 0.95, (if rich then 2.6 else 0.8) * thin)
	d:emit("embers", CFrame.new(at + UP * h * 0.3), Vector3.new(r * 3, h * 0.6, r * 3), scale * 0.7, (if rich then 5 else 1.5) * thin)
	d:light(at + UP * wide, look.glow, wide * 6, 1.5 * thin)
end

-- fire that runs outward over the ground in a ring. r: where it is now. on fades it
function Blaze.front(d: D, mid: Vector3, t: number, r: number, high: number, on: number, tone: Tone?)
	if on <= 0.03 then
		return
	end
	local look = tone or Blaze.hellTone
	local n = if d.low then 7 else 12
	local arc = 2 * r * math.tan(math.pi / n)
	for i = 1, n do
		local cf = CFrame.new(mid) * CFrame.Angles(0, i / n * 2 * math.pi, 0) * CFrame.new(0, high * 0.12, -r)
		d:emit("blaze", cf * CFrame.Angles(math.rad(-24), 0, 0), Vector3.new(arc, high * 0.16, 2.4), high / 3.6, 1.5 * on, look.pour)
		if i % 2 == 0 then
			d:emit("roll", cf * CFrame.new(0, 0, 3), Vector3.new(arc, 0.5, 2), high / 5, 0.22 * on)
		end
	end
	local many = if d.low then 8 else 16
	for i = 1, many do
		local turn = i / many * 2 * math.pi + 0.3 * Ease.rand(i)
		local out = Vector3.new(math.cos(turn), 0, math.sin(turn))
		local own = (t * 3.1 + Ease.rand(i * 3.3)) % 1
		Blaze.tongue(d, mid + out * r, UP + out * 0.55, high * (0.8 + 0.5 * Ease.rand(i * 1.7)) * on, 0.12 + own * 0.8, t, i * 1.31, look, i % 2 == 0)
	end
end

-- ───── cracks ─────
type Vein = { a: Vector3, b: Vector3, from: number, to: number, wide: number, turn: CFrame, long: number, deep: number }
local nets: { [string]: { Vein } } = {}
-- a net of cracks that branch, for a radius of 1. The same seed always breaks the same way
local function net(seed: number, arms: number, steps: number): { Vein }
	local key = `{seed} {arms} {steps}`
	local list = nets[key]
	if list then
		return list
	end
	local out: { Vein } = {}
	local luck = seed * 13.7
	local function roll(): number
		luck += 1.618
		return Ease.rand(luck)
	end
	local function grow(p: Vector3, way: number, far: number, wide: number, deep: number, n: number)
		local at, dir, gone = p, way, far
		for i = 1, n do
			local long = (if deep == 0 then 0.96 / steps else 0.6 / steps) * (0.75 + 0.5 * roll())
			dir += (0.25 + 0.4 * roll()) * (if i % 2 == 0 then 1 else -1)
			local to = at + Vector3.new(math.cos(dir), 0, math.sin(dir)) * long
			local thin = wide * (1 - 0.7 * (i - 1) / n)
			table.insert(out, { a = at, b = to, from = gone, to = gone + long, wide = thin, turn = CFrame.lookAt((at + to) / 2, to), long = long, deep = deep })
			if deep < 2 and i < n and roll() < (if deep == 0 then 0.6 else 0.25) then
				grow(to, dir + (if roll() < 0.5 then 1 else -1) * (0.65 + 0.5 * roll()), gone + long, thin * 0.66, deep + 1, 2 - deep)
			end
			at, gone = to, gone + long
		end
	end
	for i = 1, arms do
		local turn = (i + 0.5 * (roll() - 0.5)) / arms * 2 * math.pi
		grow(Vector3.new(math.cos(turn), 0, math.sin(turn)) * 0.04, turn, 0.04, 1, 0, steps)
	end
	nets[key] = out
	return out
end

local STONE = hex("120D0F")
export type Veins = { arms: number?, steps: number?, seed: number?, wide: number?, heat: number?, alpha: number?, t: number?, tone: Tone?, fire: number?, bare: boolean? }
-- cracks that creep outward and glow. open 0 to 1.5: how far they have come. heat 0 to 1: dark red to white. fire: flames out of them.
-- bare: only the big ones. at: a place on the floor, or a CFrame whose up is the way out of the stone
function Blaze.veins(d: D, at: Vector3 | CFrame, radius: number, open: number, o: Veins)
	local alpha = o.alpha or 1
	if open <= 0.01 or alpha <= 0.03 then
		return
	end
	local base = if typeof(at) == "CFrame" then at else CFrame.new(at :: Vector3)
	local list = net(o.seed or 1, o.arms or 7, o.steps or 5)
	local t, heat = o.t or 0, o.heat or 0.5
	local ramp = (o.tone or Blaze.hellTone).vein
	local wide = (o.wide or 0.028) * radius
	for i, v in list do
		if open > v.from and not ((o.bare or d.low) and v.deep > 0) then
			local own = math.clamp((open - v.from) / (v.to - v.from), 0, 1)
			local fresh = math.clamp(1 - (open - v.to) / 0.22, 0, 1) -- the newest part is the hottest
			local beat = 0.5 + 0.5 * math.sin(t * 7 - v.from * 9)
			local hot = math.clamp(heat * (0.72 + 0.28 * beat) + 0.35 * fresh * (if open < 1.3 then 1 else 0), 0, 1) * (#ramp - 1)
			local k = math.min(math.floor(hot), #ramp - 2)
			local color = ramp[k + 1]:Lerp(ramp[k + 2], hot - k)
			local w = wide * v.wide
			local mid = base * (v.turn.Rotation + v.a:Lerp(v.b, own * 0.5) * radius)
			local long = v.long * radius * own + w * 0.5
			if v.deep == 0 then
				d:box(mid, Vector3.new(w * 1.9, 0.1, long + w * 0.6), STONE, alpha, "basalt")
			end
			d:box(mid * CFrame.new(0, 0.04, 0), Vector3.new(w * (0.5 + 0.32 * heat), 0.1, long), color, alpha)
			if own < 1 and v.deep == 0 then
				d:ball(base * CFrame.new(v.a:Lerp(v.b, own) * radius + UP * 0.1), Vector3.new(w * 2.2, w, w * 2.2), ramp[#ramp], alpha)
			end
			if o.fire and v.deep == 0 and i % 3 == 0 and own >= 1 then
				local x = (t * 1.7 + Ease.rand(i)) % 1
				Blaze.tongue(d, (base * CFrame.new(v.b * radius)).Position, base.UpVector, radius * 0.1 * (o.fire :: number) * (0.7 + 0.7 * Ease.rand(i * 3)), x, t, i, o.tone or Blaze.hellTone, true)
			end
		end
	end
end

-- ───── burnt ground ─────
-- a dark, ragged burn on the floor. lava: the stone itself glows in its seams
function Blaze.char(d: D, at: Vector3, r: number, alpha: number, seed: number, lava: boolean?)
	if r < 0.1 or alpha < 0.03 then
		return
	end
	local mat = if lava then "lava" else "basalt"
	d:post(CFrame.new(at) * CFrame.Angles(0, seed, 0), r * 1.72, 0.1, STONE, alpha, mat)
	local n = if d.low then 3 else 7
	for i = 1, n do
		local turn = i / n * 2 * math.pi + seed
		local far = r * (0.66 + 0.16 * Ease.rand(seed + i * 1.7))
		d:post(CFrame.new(at + Vector3.new(math.cos(turn) * far, -0.004 * i, math.sin(turn) * far)) * CFrame.Angles(0, i, 0), r * (0.5 + 0.34 * Ease.rand(seed + i * 2.3)), 0.1, STONE, alpha, mat)
	end
end

-- ground that keeps burning: charred stone with glowing seams, low ragged flames everywhere and higher ones along the edge
function Blaze.field(d: D, at: Vector3, t: number, r: number, on: number, tone: Tone?, smoke: number?)
	if on <= 0.02 then
		return
	end
	local look = tone or Blaze.hellTone
	Blaze.char(d, at + UP * 0.12, r * (0.4 + 0.6 * on), 1, 0.7, true)
	Blaze.veins(d, at + UP * 0.2, r * 0.98, 1.5 * on, { arms = 5, steps = 4, seed = 4, wide = 0.024, heat = 0.42 + 0.2 * on, t = t, tone = look })
	-- three crossed boxes come close to a circle
	for i = 0, 2 do
		local cf = CFrame.new(at + UP * 0.4) * CFrame.Angles(0, i * math.pi / 3, 0)
		d:emit("blaze", cf, Vector3.new(r * 1.62 * on, 0.4, r * 0.9 * on), math.max(0.9, r / 12), 1.7 * on, look.pour)
	end
	d:emit("embers", CFrame.new(at + UP * 1.5), Vector3.new(r * 1.4, 2, r * 1.4), 1.6, 2.2 * on)
	if (smoke or 1) > 0 then
		d:emit("soot", CFrame.new(at + UP * r * 0.3), Vector3.new(r * 1.3, 1, r * 1.3), r / 9, 0.75 * on * (smoke or 1))
	end
	-- the edge is always plain to see
	local n = if d.low then 8 else 16
	for i = 1, n do
		local s = i * 2.71
		local own = t * (1.3 + 0.5 * Ease.rand(s)) + Ease.rand(s + 1)
		local x, k = own % 1, math.floor(own)
		local turn = (i + 0.8 * Ease.rand(s + k)) / n * 2 * math.pi
		local out = Vector3.new(math.cos(turn), 0, math.sin(turn))
		Blaze.tongue(d, at + out * r * 0.95 * on + UP * 0.1, UP + out * 0.1, r * (0.2 + 0.14 * Ease.rand(s + k * 1.9)) * on, x, t, s, look, i % 2 == 0)
	end
	local seg = if d.low then 4 else 6
	for i = 0, seg - 1 do
		d:ring(CFrame.new(at + UP * 0.3) * CFrame.Angles(0, i / seg * 2 * math.pi + 0.2 * math.sin(t * 0.7 + i), 0), r * on, 0.24 + 0.1 * math.sin(t * 5 + i * 2), look.vein[3], 0.9, 360 / seg * 0.8)
	end
	d:light(at + UP * 5, look.glow, r * 2.4, (0.9 + 0.14 * math.sin(t * 9) + 0.08 * math.sin(t * 23)) * on)
end

-- a hole blown into the floor: broken slabs thrown up around it, a black bowl that cools down. t from the blow.
-- alone: with cracks around it, when no burning field lies there
function Blaze.crater(d: D, at: Vector3, t: number, r: number, stay: number, seed: number, tone: Tone?, alone: boolean?)
	if t <= 0 or t >= stay then
		return
	end
	local look = tone or Blaze.hellTone
	local open = Ease.outQuint(math.min(1, t / 0.18))
	local fade = 1 - Ease.at(t, stay - 1.4, stay)
	local cool = Ease.at(t, 0.5, stay * 0.8)
	Blaze.char(d, at + UP * 0.1, r * 1.5 * open, fade, seed)
	d:post(CFrame.new(at + UP * 0.17), r * 1.36 * open, 0.12, hex("0A0708"), fade, "basalt")
	d:post(CFrame.new(at + UP * 0.21), r * 0.95 * open * (1 - 0.45 * cool), 0.12, look.vein[2]:Lerp(look.vein[1], cool), fade)
	d:post(CFrame.new(at + UP * 0.25), r * 0.6 * open * (1 - 0.6 * cool), 0.12, look.vein[3]:Lerp(look.vein[2], cool), fade)
	if alone then
		Blaze.veins(d, at + UP * 0.24, r * 2.1, 1.5 * open, { arms = 7, steps = 4, seed = seed + 3, wide = 0.026, heat = 0.9 - 0.6 * cool, alpha = fade, t = t, tone = look })
	end
	-- the slabs, in two rows: the inner ones stand up steep
	for row = 1, 2 do
		local n = if d.low then 5 else (if row == 1 then 9 else 12)
		for i = 1, n do
			local s = seed * 7 + row * 31 + i * 1.7
			local turn = (i + 0.5 * Ease.rand(s)) / n * 2 * math.pi
			local out = Vector3.new(math.cos(turn), 0, math.sin(turn))
			local far = r * (if row == 1 then 0.82 else 1.18) * (0.94 + 0.16 * Ease.rand(s + 1))
			local size = r * (if row == 1 then 0.46 else 0.32) * (0.75 + 0.6 * Ease.rand(s + 2))
			local tilt = math.rad((if row == 1 then 52 else 24) + 22 * Ease.rand(s + 3)) * open
			local jump = r * 0.5 * Ease.bump(Ease.at(t, 0, 0.45)) * Ease.rand(s + 4)
			local cf = CFrame.lookAt(at + out * far + UP * (jump - 0.4 * size * (1 - open) - 2 * (1 - fade)), at + UP * jump) * CFrame.Angles(tilt, (Ease.rand(s + 5) - 0.5) * 0.7, (Ease.rand(s + 6) - 0.5) * 0.5)
			d:box(cf * CFrame.new(0, size * 0.18, 0), Vector3.new(size * (0.9 + 0.5 * Ease.rand(s + 7)), size * 0.3, size), hex("2A2224"):Lerp(STONE, Ease.rand(s + 8)), 1, "rock")
			if row == 1 and i % 2 == 0 and not d.low then -- the face that looks into the pit still glows
				d:box(cf * CFrame.new(0, size * 0.18, -size * 0.5), Vector3.new(size * 0.8, size * 0.16, 0.12), look.vein[3]:Lerp(look.vein[1], cool), fade)
			end
		end
	end
	local smoke = (1 - Ease.at(t, stay * 0.6, stay - 0.6))
	d:emit("soot", CFrame.new(at + UP * r * 0.3), Vector3.new(r * 0.9, 1, r * 0.9), r / 5.5, 1.2 * smoke)
end

-- the moment something hits: a rolling fireball, embers and smoke along the floor. t from the blow, size in studs
function Blaze.blast(d: D, at: Vector3, t: number, size: number, tone: Tone?)
	if t < 0 or t > 0.3 then
		return
	end
	local look = tone or Blaze.fireTone
	local cf = CFrame.new(at)
	if t < 0.13 then
		d:emit("fireball", cf, Vector3.new(size * 0.3, size * 0.1, size * 0.3), size / 7, 1, look.core)
		d:emit("burst", cf, Vector3.new(size * 0.3, 0.3, size * 0.3), size / 9, 1)
		d:emit("roll", cf, Vector3.new(size * 0.4, 0.3, size * 0.4), size / 9, 1.4)
	end
	d:light(at + UP * size * 0.2, look.glow, size * 2.6, 1.5 * (1 - t / 0.3))
end

return Blaze
