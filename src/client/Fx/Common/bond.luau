--!strict
-- The bond with your devil grows: "bond1" to "bond4" for Marked, Half armour, Full armour and United. Fx/Bond plays them.
-- c.target() is where the player stands right now, c.body() the middle of the body and the way it looks, c.beast() where the
-- devil is. The times are those of the sounds bond.marks, bond.armour, bond.wings and bond.full.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local S = require(script.Parent.Shapes)

type Draw = S.Draw
type Cast = S.Cast

local Ease = Kit.Ease
local along = Kit.Draw.along
local rand = Ease.rand
local UP = S.UP
local TAU = 2 * math.pi
local COAL, SHADE, SMOKE = Color3.fromHex("0B080D"), Color3.fromHex("251B29"), Color3.fromHex("2E2733")

local function flat(at: Vector3, lift: number?): CFrame
	return CFrame.new(at.X, at.Y + (lift or 0.14), at.Z)
end

local function body(c: Cast): CFrame
	local where: (() -> CFrame)? = c.body
	return if where then where() else CFrame.new(S.chest(c.target()))
end

local function devil(c: Cast): Vector3
	local where: (() -> Vector3?)? = c.beast
	return (if where then where() else nil) or (body(c) * CFrame.new(-4.5, 2.5, 4.5)).Position
end

-- ───────────── the pieces ─────────────

-- Threads of ink that run out of the devil into you. x: how far they got, gone: how much of their tail is already in.
local function threads(d: Draw, c: Cast, t: number, x: number, gone: number, n: number, wide: number)
	if x <= gone then
		return
	end
	local from, to = devil(c), body(c).Position
	local gap = to - from
	local side = gap:Cross(UP)
	side = if side.Magnitude < 0.1 then Vector3.new(1, 0, 0) else side.Unit
	local steps = if d.low then 6 else 11
	for i = 1, n do
		local s = c.seed + i * 3.1
		local points = {}
		for k = 0, steps do
			local y = gone + (x - gone) * k / steps
			local bend = math.sin(y * math.pi)
			local a = y * 6 - t * 5 + i / n * TAU
			table.insert(points, from + gap * y + UP * bend * (1.2 + 2.2 * rand(s)) + (side * math.cos(a) + UP * math.sin(a)) * bend * 1.1)
		end
		d:path(points, wide * 0.5, wide, COAL, 1, 1, "smooth")
		if not d.low then
			d:path(points, wide * 0.12, wide * 0.34, c.color.main, 1, 1)
		end
		d:ball(points[#points], wide * 1.5, c.color.light, 1)
	end
end

-- Our own letters climb around you and burn themselves in, one behind the other.
type Writing = { n: number, radius: number, high: number, first: number, gap: number, size: number }
local function writing(d: Draw, c: Cast, t: number, o: Writing)
	local at: Vector3 = c.target()
	local n = if d.low then math.ceil(o.n * 0.6) else o.n
	local gap = o.gap * o.n / n
	for i = 1, n do
		local s = c.seed + i * 1.7
		local into = o.first + gap * (i - 1)
		local x = Ease.at(t, into - 0.75, into)
		if x > 0 and t < into + 0.26 then
			local a = i * 2.4 + t * 3 + rand(s)
			local r = o.radius * (1 - Ease.inCubic(x)) + 0.9 * Ease.inCubic(x)
			local y = 0.5 + Ease.outQuad(x) * o.high * (0.3 + 0.7 * rand(s + 1))
			local p = at + Vector3.new(math.cos(a) * r, y, math.sin(a) * r)
			if t < into then
				local cf = S.facing(d, c, p, 0.3 * math.sin(t * 6 + s))
				local size = o.size * math.min(1, x * 5)
				S.letter(d, cf * CFrame.new(0, -0.08, 0), size * 1.3, COAL, 1, i * 5)
				S.letter(d, cf, size, c.color.light, 1, i * 5)
			else
				local late = (t - into) / 0.26
				S.star(d, c, p, o.size * 1.9 * Ease.pop(late, 0.2), c.color.light, 1 - late, s, 6, 0.1, c.color.main)
			end
		end
	end
end

-- Black plates fly out of the ground and close around you. side, up, front from the middle of the body, turn, wide, high.
local PLATES: { { number } } = {
	{ -1.5, 1.05, 0, 0.5, 1.5, 0.9 }, { -1.75, -0.55, -0.1, 0.2, 0.8, 1.7 }, { -0.6, -2, -0.35, 0.1, 0.85, 1.7 }, { 0, 0.35, -0.8, 0, 1.6, 1.5 },
	{ 1.5, 1.05, 0, -0.5, 1.5, 0.9 }, { 0.6, -2, -0.35, -0.1, 0.85, 1.7 }, { 1.75, -0.55, -0.1, -0.2, 0.8, 1.7 }, { 0, 0.5, 0.85, 0, 1.7, 1.6 },
}
local function plates(d: Draw, c: Cast, t: number, first: number, gap: number, order: { number }, gone: number)
	local cf = body(c)
	local fade = 1 - Ease.at(t, gone, gone + 0.35)
	for i, which in order do
		local plate = PLATES[which]
		local lands = first + gap * (i - 1)
		local x = Ease.at(t, lands - 0.36, lands)
		if x > 0 and fade > 0 then
			local s = c.seed + i * 5.3
			local side = if plate[1] == 0 then (if i % 2 == 0 then 1 else -1) else math.sign(plate[1])
			local goal = cf * CFrame.new(plate[1], plate[2], plate[3]) * CFrame.Angles(0, plate[4], 0)
			local start = cf * CFrame.new(side * (6 + 3 * rand(s)), -2.6 + 5 * rand(s + 1), -3 + 6 * rand(s + 2)) * CFrame.Angles(4 * rand(s + 3), 4 * rand(s + 4), 2)
			local at = start:Lerp(goal, Ease.inQuad(x))
			local grown = 1 + 1.2 * (1 - x * x)
			local wide, high = plate[5] * grown, plate[6] * grown
			d:box(at, Vector3.new(wide, high, 0.34 * grown), COAL, fade, "smooth")
			d:box(at * CFrame.new(0, high * 0.12, -0.06), Vector3.new(wide * 0.8, high * 0.7, 0.36 * grown), SHADE, fade, "smooth")
			d:box(at * CFrame.new(0, -high * 0.45, -0.04), Vector3.new(wide * 1.02, 0.12 * grown, 0.42 * grown), c.color.main, fade)
			d:box(at * CFrame.new(0, high * 0.05, -0.24 * grown), Vector3.new(0.12 * grown, high * 0.62, 0.08), c.color.light, fade)
			if x < 1 then
				local back = start.Position - goal.Position
				d:cone(along(at.Position, back), wide * 0.3, 4 * x, c.color.main, 0.7 * x)
			end
		end
		local late = t - lands
		S.wave(d, S.facing(d, c, S.chest(c.target())), Ease.at(late, 0, 0.28), 1.6, 3.6, 0.5, c.color.main, 1)
		if late > 0 and late < 0.3 then
			local spot = (cf * CFrame.new(plate[1] * 1.15, plate[2], plate[3] * 1.3)).Position
			S.star(d, c, spot, 3.6 * Ease.pop(late / 0.3, 0.2), c.color.light, 1 - late / 0.3, i, 6, 0.1, c.color.main)
			d:sparks(spot, late, { n = 5, seed = c.seed + i, color = c.color.light, color2 = c.color.main, speed = 15, spread = 0.9, gravity = 40, size = 0.16, long = 4, life = 0.4 })
		end
	end
end

-- Two wings of ink. size: how far they reach. open: 0 folded to 1 wide, beat: -1 to 1, up and down.
local SOLID, TIP = { 1, 1, 1 }, { 0, 1, 1, 0.95, 0.8, 0 }
local BLACK = { COAL, COAL, SHADE }
local rims: { [any]: { Color3 } } = setmetatable({}, { __mode = "k" }) :: any
local function rim(c: Cast): { Color3 }
	local set = rims[c.color]
	if not set then
		set = { c.color.main, c.color.light, c.color.main }
		rims[c.color] = set
	end
	return set
end
local function wings(d: Draw, c: Cast, size: number, open: number, beat: number, alpha: number)
	if open <= 0.02 or alpha <= 0.02 then
		return
	end
	local back = body(c) * CFrame.new(0, 0.5, 0.7)
	local near = (S.eye(d, c).Position - back.Position).Unit * 0.014 * size -- what lies on top stands a little nearer to the camera
	local n = if d.low then 5 else 8
	for side = -1, 1, 2 do
		local function place(x: number, y: number, z: number): Vector3
			return back * Vector3.new(side * size * x * open, size * y * open, size * z * open)
		end
		local root = back * Vector3.new(side * 0.35, 0, 0)
		local wrist = place(0.4 - 0.06 * beat, 0.46 + 0.16 * beat, 0.12)
		local tip = place(0.94, 0.64 + 0.36 * beat, 0.3)
		local arm = 0.13 * size * (0.4 + 0.6 * open)
		for i = 1, n do -- long feathers: the first point up and out, the last ones hang down by the body
			local k = (i - 1) / (n - 1)
			local from = if k < 0.5 then tip:Lerp(wrist, 0.5 + k) else wrist:Lerp(root, k * 2 - 1)
			local a = math.rad(30 - 112 * k) + 0.55 * beat * (1 - 0.6 * k)
			local long = size * (0.7 - 0.2 * k + 0.08 * math.sin(k * math.pi)) * open
			local out = back:VectorToWorldSpace(Vector3.new(side * math.cos(a), math.sin(a), 0.2))
			local drop = back:VectorToWorldSpace(Vector3.new(side * -0.12, -1, 0.1)) * long
			local wide = arm * (1.25 + 0.4 * k)
			local function feather(on: number, reach: number, w0: number, w1: number, colors: { Color3 }, seen: number, look: string)
				local at = from + near * (i * 0.8 + on)
				d:lick(at, at + out * long * 0.4 * reach, at + (out * long * 0.86 + drop * 0.1) * reach, at + (out * long + drop * 0.42) * reach, w0, w1, colors, TIP, seen, look)
			end
			feather(0, 1.03, wide * 1.24, wide * 0.3, rim(c), alpha, "hard")
			feather(1, 1, wide, wide * 0.12, BLACK, alpha, "ink")
			if not d.low then -- the quill
				feather(2, 0.86, wide * 0.09, 0.03, rim(c), alpha * 0.7, "hard")
			end
		end
		-- the arm of the wing, with a hot upper edge
		local top = near * (n * 0.8 + 3)
		local lift = back.UpVector * arm * 0.2
		local elbow, bow = place(0.08, 0.44, 0.1), (tip - root) * 0.16
		for on = 0, 1 do
			local more = if on == 0 then top + lift else top + near
			local colors, look = if on == 0 then rim(c) else BLACK, if on == 0 then "hard" else "ink"
			d:lick(root + more, elbow + more, wrist - bow * 0.6 + more, wrist + more, arm * 0.8, arm * 1.2, colors, SOLID, alpha, look)
			d:lick(wrist + more, wrist + bow + more, tip + more, tip + more, arm * 1.2, arm * 0.1, colors, SOLID, alpha, look)
		end
		d:cone(along(wrist + top - back.UpVector * arm * 0.4, back.UpVector + back.RightVector * side * 0.3), arm * 0.3, arm * 2, c.color.light, alpha) -- a claw on the wrist
	end
end

-- What a great moment does to the ground: rings, cracks, smoke, stones and embers. size 1 for a big one.
local function burst(d: Draw, c: Cast, t: number, size: number)
	if t <= 0 then
		return
	end
	local at: Vector3 = c.target()
	S.wave(d, flat(at, 0.16), Ease.at(t, 0, 0.55), 2, 20 * size, 3.6 * size, c.color.main, 1, COAL)
	S.wave(d, flat(at, 0.24), Ease.at(t, 0.08, 0.6), 1, 12 * size, 1.2 * size, c.color.light, 1)
	S.puffs(d, c, at, t, { n = 14, bunch = 3, size = 3.6 * size, spread = 13 * size, rise = 1.5, life = 0.95, color = SMOKE, seed = c.seed, kind = "dust" })
	S.soft(d, c, t, 0.02, "embers", at + UP, { n = math.floor(60 * size), size = 0.7, colors = { S.white, c.color.light, c.color.main }, wide = Vector3.new(6 * size, 1, 6 * size), speed = { 5, 22 * size }, life = { 0.7, 1.8 }, rise = 14, seed = c.seed })
	if t < 0.32 then
		local x = t / 0.32
		S.split(d, c, 0.5 * (1 - x), 1 - x, function(off, color, alpha)
			S.star(d, c, S.chest(at) + off, 9 * size * Ease.pop(x, 0.25), color, alpha, c.seed, 8, 0.07)
		end)
		S.star(d, c, S.chest(at), 8 * size * Ease.pop(x, 0.25), c.color.light, 1 - x, c.seed, 8, 0.09, c.color.main)
	end
end

-- ───────────── one: marked ─────────────
-- The heart in the sound beats at 0, 0.2, 0.9 and 1.1.
local function marked(d: Draw, t: number, c: Cast)
	local at: Vector3 = c.target()
	local shut = 1 - Ease.inQuad(Ease.at(t, 1.35, 1.75))
	threads(d, c, t, Ease.outQuad(Ease.at(t, 0, 0.4)), Ease.inQuad(Ease.at(t, 0.35, 0.85)), if d.low then 2 else 3, 0.5)
	S.glyph(d, flat(at), 4.6, c.color.main, shut, t, Ease.smooth(Ease.at(t, 0.08, 0.7)), 5)
	d:disc(flat(at, 0.05), 4.9 * Ease.outCubic(Ease.at(t, 0, 0.5)), COAL, 0.55 * shut)
	writing(d, c, t, { n = 13, radius = 5, high = 5.6, first = 0.8, gap = 0.035, size = 2 })
	for i, beat in { 0.9, 1.1 } do
		local x = Ease.at(t, beat, beat + 0.5)
		S.wave(d, S.facing(d, c, S.chest(at)), x, 0.8, 2.6 + 0.5 * i, 0.8, c.color.main, 1, COAL)
		S.wave(d, flat(at, 0.2), x, 1, 7 + 5 * i, 1.4, c.color.main, 1, COAL)
	end
	S.soft(d, c, t, 0.9, "embers", at + UP * 2, { n = 40, size = 0.55, colors = { S.white, c.color.light, c.color.main }, wide = Vector3.new(3, 4, 3), speed = { 2, 9 }, life = { 0.6, 1.3 }, rise = 10, seed = c.seed })
	d:light(S.chest(at), c.color.main, 22, 2.4 * shut * math.min(1, t * 4))
end

-- ───────────── two: half armour ─────────────
-- Six blows of metal from 0.08 on, one every 0.17, and the last, great one at 1.2.
local HALF, FULL = { 2, 1, 3, 4, 2, 1 }, { 3, 6, 2, 7, 1, 5, 8, 4 }
local function half(d: Draw, t: number, c: Cast)
	local at: Vector3 = c.target()
	local shut = 1 - Ease.inQuad(Ease.at(t, 1.8, 2.2))
	threads(d, c, t, Ease.outQuad(Ease.at(t, 0, 0.3)), Ease.inQuad(Ease.at(t, 0.8, 1.15)), if d.low then 2 else 3, 0.6)
	S.glyph(d, flat(at), 5.4, c.color.main, shut, t, Ease.smooth(Ease.at(t, 0, 0.5)), 6)
	plates(d, c, t, 0.08, 0.17, HALF, 1.85)
	burst(d, c, t - 1.2, 0.75)
	d:light(S.chest(at), c.color.main, 26, 2.6 * shut)
end

-- ───────────── three: full armour ─────────────
-- The air tears at 0.36, wings break out at 0.48, their second beat is at 1.1.
local function full(d: Draw, t: number, c: Cast)
	local at: Vector3 = c.target()
	local shut = 1 - Ease.inQuad(Ease.at(t, 2, 2.4))
	S.glyph(d, flat(at), 6.4, c.color.main, shut, t, Ease.smooth(Ease.at(t, 0, 0.45)), 7)
	plates(d, c, t, 0.36, 0.07, FULL, 2)
	if t > 0.2 and t < 0.62 then
		local x = Ease.at(t, 0.2, 0.5)
		local tall = 11 * Ease.outQuint(x)
		local cf = body(c) * CFrame.new(0, 1.5, 1.1)
		local thin = 0.9 * (1 - Ease.at(t, 0.5, 0.62))
		d:ball(cf, Vector3.new(thin * 1.8, tall * 1.06, 0.3), c.color.main, 1)
		d:ball(cf * CFrame.new(0, 0, -0.12), Vector3.new(thin, tall, 0.34), S.white, 1)
	end
	local out = t - 0.48
	if out > 0 then
		local open = Ease.back(math.min(1, out / 0.3)) * (1 - 0.75 * Ease.inQuad(Ease.at(t, 1.95, 2.4)))
		local beat = math.sin(Ease.at(t, 0.8, 1.1) * math.pi) - 0.9 * Ease.bump(Ease.at(t, 1.05, 1.5)) + 0.12 * math.sin(t * 3)
		wings(d, c, 10.5, open, beat, shut)
		burst(d, c, out, 0.95)
		for i = 1, if d.low then 6 else 14 do -- feathers that come loose
			local s = c.seed + i * 2.9
			local y = Ease.at(t, 0.55 + 0.5 * rand(s), 2.3)
			if y > 0 and y < 1 then
				local side = if i % 2 == 0 then 1 else -1
				local p = (body(c) * CFrame.new(side * (2 + 7 * rand(s + 1)) + math.sin(t * 3 + s), 4 * rand(s + 2) + 1.5 - 6 * y, 1 + 2 * rand(s + 3))).Position
				d:ball(CFrame.new(p) * CFrame.Angles(t * 2 + s, s, math.sin(t * 4 + s)), Vector3.new(0.3, 0.08, 1.2), if i % 3 == 0 then c.color.main else COAL, 1 - y * y, "smooth")
			end
		end
	end
	S.wave(d, flat(at, 0.3), Ease.at(t, 1.12, 1.6), 3, 17, 2.4, SMOKE, 0.8)
	d:light(S.chest(at) + UP * 2, c.color.main, 32, 3 * shut)
end

-- ───────────── four: united ─────────────
-- The heart: 0.1, 0.55, 0.92, 1.2, 1.4. Then nothing. Everything at 1.75.
local HEART, HIT = { 0.1, 0.55, 0.92, 1.2, 1.4 }, 1.75
local function united(d: Draw, t: number, c: Cast)
	local at: Vector3 = c.target()
	local chest = S.chest(at)
	local shut = 1 - Ease.inQuad(Ease.at(t, 4.2, 4.9))
	if t < HIT then
		local x = Ease.at(t, 0, 1.55)
		local quiet = 1 - Ease.at(t, 1.5, 1.6)
		d:disc(flat(at, 0.05), 10 * Ease.smooth(x), COAL, 0.7 * quiet)
		S.glyph(d, flat(at), 9.5, c.color.main, quiet, t, Ease.smooth(math.min(1, x * 1.2)), 7)
		-- the devil turns to ink and runs around you, closer and closer
		local n = if d.low then 2 else 3
		for i = 1, n do
			local points = {}
			local steps = if d.low then 8 else 16
			for k = 0, steps do
				local y = math.max(0, x - 0.34 * (1 - k / steps))
				local a = i / n * TAU + y * y * 15
				local r = 8.5 * (1 - Ease.inQuad(y)) + 0.6
				table.insert(points, at + Vector3.new(math.cos(a) * r, 0.6 + 4.6 * y + 0.8 * math.sin(a * 2), math.sin(a) * r))
			end
			d:path(points, 0.15, 1.5, COAL, quiet, quiet, "smooth")
			d:path(points, 0.05, 0.5, c.color.main, quiet, quiet)
			d:ball(points[#points], 1.9 * quiet, COAL, quiet, "smooth")
			d:ball(points[#points] + UP * 0.35, Vector3.new(0.9, 0.3, 0.9) * quiet, c.color.light, quiet)
		end
		for i, beat in HEART do
			S.wave(d, flat(at, 0.25), Ease.at(t, beat, beat + 0.42), 1, 6 + 2.6 * i, 0.9 + 0.3 * i, c.color.main, 1, COAL)
		end
		S.rush(d, c, chest, 1 - x, 3, 17, 16, c.color.light, 0.9 * quiet, c.seed)
		if t > 1.55 then -- one thin line of light in the silence
			local y = Ease.at(t, 1.55, HIT)
			d:post(at + UP * 14, 0.1 + 0.16 * y, 28 * Ease.outQuint(y) + 0.1, S.white, 1)
			d:post(at + UP * 14, 0.4 + 0.3 * y, 28 * Ease.outQuint(y) + 0.1, c.color.main, 0.5)
		end
		d:light(chest, c.color.main, 26, 0.6 + 2 * x * quiet)
		return
	end
	local late = t - HIT
	local high = 64 * Ease.outQuint(math.min(1, late / 0.22))
	local wide = 4.4 * (1 + 0.6 * math.exp(-late * 8) + 0.05 * math.sin(t * 31)) * (1 - Ease.inQuad(Ease.at(late, 0.7, 1.5)))
	if wide > 0.03 then
		d:post(at + UP * high / 2, wide * 1.8, high, COAL, 0.6, "smooth")
		d:post(at + UP * high / 2, wide * 1.3, high * 1.01, c.color.main, 0.85)
		d:post(at + UP * high / 2, wide * 0.55, high * 1.02, S.white, 1)
		local steps = if d.low then 10 else 20
		for i = 1, 2 do
			local points = {}
			for j = 0, steps do
				local y = j / steps
				local a = i * math.pi + y * 9 - t * 9
				table.insert(points, at + Vector3.new(math.cos(a), 0, math.sin(a)) * wide * (1.6 - 0.5 * y) + UP * math.min(high, 26) * y)
			end
			d:path(points, 0.13 * wide, 0.05 * wide, if i == 1 then COAL else c.color.light, 1, 0.8)
		end
	end
	S.cracks(d, at, 15, 9, Ease.outQuint(Ease.at(late, 0, 0.3)), COAL, c.color.main, shut, c.seed)
	S.glyph(d, flat(at, 0.2), 11, c.color.main, shut, t, Ease.outQuint(Ease.at(late, 0, 0.35)), 7)
	S.wave(d, flat(at, 0.3), Ease.at(late, 0, 0.9), 4, 40, 5.5, c.color.main, 1, COAL)
	burst(d, c, late, 1.35)
	for i = 1, if d.low then 6 else 12 do -- stones that rise and hang around you
		local s = c.seed + i * 4.1
		local a = i / 12 * TAU + t * 0.5
		local r = 5 + 5 * rand(s)
		local y = Ease.outCubic(Ease.at(late, 0, 0.8)) * (3 + 6 * rand(s + 1)) + 0.4 * math.sin(t * 2 + s) - 9 * Ease.inQuad(Ease.at(late, 2.3, 3))
		if y > 0 then
			S.rock(d, CFrame.new(at + Vector3.new(math.cos(a) * r, y, math.sin(a) * r)) * CFrame.Angles(t + s, t * 0.7, s), 0.7 + 0.9 * rand(s + 2), COAL, SMOKE, shut)
		end
	end
	local open = Ease.back(math.min(1, late / 0.34)) * (1 - 0.8 * Ease.inQuad(Ease.at(late, 2.4, 3.1)))
	wings(d, c, 14, open, math.sin(Ease.at(late, 0.5, 0.95) * math.pi) - 0.9 * Ease.bump(Ease.at(late, 0.9, 1.4)) + 0.14 * math.sin(t * 2.6), shut)
	local n = if d.low then 7 else 12
	for i = 1, n do -- a crown of our letters
		local a = i / n * TAU - t * 0.9
		local r = 6 * Ease.back(math.min(1, late / 0.4))
		local p = at + Vector3.new(math.cos(a) * r, 9.6 + 0.3 * math.sin(t * 2 + i), math.sin(a) * r)
		local cf = S.facing(d, c, p)
		S.letter(d, cf * CFrame.new(0, -0.1, 0), 2.7, COAL, shut, i * 7)
		S.letter(d, cf, 2.1, c.color.light, shut, i * 7)
	end
	d:light(chest + UP * 3, c.color.light, 52, 3.4 * shut)
end

return {
	bond1 = {
		length = 1.85, draw = marked,
		cues = { { 0, "sound", "bond.marks" }, { 0, "vignette", 0.4 }, { 0.9, "shake", 0.18 }, { 1.1, "shake", 0.12 } },
	},
	bond2 = {
		length = 2.3, draw = half,
		cues = { { 0, "sound", "bond.armour" }, { 0, "vignette", 0.4 }, { 1.2, "shake", 0.45 }, { 1.2, "lines", 0.4 } },
	},
	bond3 = {
		length = 2.5, draw = full,
		cues = { { 0, "sound", "bond.wings" }, { 0, "vignette", 0.45 }, { 0.48, "flash", "light" }, { 0.48, "shake", 0.55 }, { 0.48, "split", 0.6 }, { 1.12, "shake", 0.2 } },
	},
	bond4 = {
		length = 5, draw = united,
		cues = {
			{ 0, "sound", "bond.full" }, { 0, "vignette", 0.6 }, { 0.55, "shake", 0.08 }, { 0.92, "shake", 0.12 }, { 1.2, "shake", 0.18 }, { 1.4, "shake", 0.24 },
			{ HIT, "flash", "light" }, { HIT, "shake", 1 }, { HIT, "split", 1 }, { HIT, "lines", 0.7 }, { HIT, "tint", 0.35 },
		},
	},
}
