--!strict
-- Drownlight's attacks: Deep Bite, Undertow and What the Lamp Was For, and the three it uses as a wild beast.
-- The light is always warm and small. Everything around it is cold and much bigger than you thought.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local G = require(script.Parent.Grimfx)
local Ease, Draw = Kit.Ease, Kit.Draw
type D = Kit.Draw

local hex = Color3.fromHex
local FOAM, PALE, SEA, GLOW, DEEP, BLACK = hex("F2FBFF"), hex("A6E6FF"), hex("1F8FE0"), hex("4CC3FF"), hex("0B3A73"), hex("061320")
local TOOTH, ROOT, GUM, LAMP, CORE = hex("E6DFC8"), hex("8C8878"), hex("2A3A48"), hex("FFC45E"), hex("FFF0C4")
local TONE: G.Blow = { hot = FOAM, light = PALE, main = GLOW, deep = DEEP, points = 8, dust = false }
local UP = Vector3.new(0, 1, 0)

-- drops that fly up and fall back. h: seconds since
local function spray(d: D, at: Vector3, h: number, n: number, wide: number, high: number, size: number, seed: number)
	if h < 0 or h > 1.3 then
		return
	end
	for i = 1, if d.low then math.ceil(n * 0.45) else n do
		local a, k = i / n * 6.283 * 3 + seed, Ease.rand(i * 2.7 + seed)
		local y = high * (1.6 + 1.6 * k) * h - 26 * h * h
		if y > -0.2 then
			local out = wide * (0.3 + 0.9 * Ease.rand(i * 4.1 + seed)) * h * 1.7
			local w = size * (0.5 + 0.8 * k) * (1 - 0.5 * Ease.at(h, 0.6, 1.3))
			local fast = math.abs(high * (1.6 + 1.6 * k) - 52 * h) * 0.012
			d:ball(CFrame.new(at + Vector3.new(math.cos(a) * out, y, math.sin(a) * out)), Vector3.new(w, w * (1 + math.min(1.6, fast)), w), if i % 3 == 0 then FOAM elseif i % 3 == 1 then PALE else GLOW, 0.92)
		end
	end
end
-- a column of black water with a bright skin: one tall jet, and short ones that lean away from it. x 0 to 1 over its life
local function column(d: D, c: any, at: Vector3, x: number, wide: number, high: number, t: number)
	if x <= 0 or x >= 1 then
		return
	end
	local up = Ease.outCubic(math.min(1, x * 3.4)) * (1 - Ease.inCubic(Ease.at(x, 0.45, 1)))
	local tall = high * up
	if tall < 0.3 then
		return
	end
	local eye = S.eye(d, c).Position - at
	local to = Vector3.new(eye.X, 0, eye.Z).Unit
	-- a bundle of jets, none as high as its neighbour
	local jets = if d.low then 7 else 20
	for i = 1, jets do
		local a = i * 2.4 + t * 0.8
		local far = wide * 0.44 * math.sqrt((i - 1) / jets)
		local k = (1.12 - 0.62 * (i - 1) / jets) * (0.92 + 0.12 * math.sin(t * 17 + i * 2.7))
		local lean = (UP + Vector3.new(math.cos(a), 0, math.sin(a)) * 0.05 * i / jets * 3).Unit
		local front = to * (if i % 2 == 0 then 0.12 * wide else 0)
		d:ball(Draw.along(at + Vector3.new(math.cos(a), 0, math.sin(a)) * far + front + lean * tall * k * 0.42, lean), Vector3.new(wide * 0.22, tall * k * 1.24, wide * 0.22), if i % 3 == 0 then GLOW elseif i % 3 == 1 then SEA else DEEP, 0.95)
	end
	for i = 1, if d.low then 3 else 9 do
		local a = i * 2.4 + t * 0.8
		local out = Vector3.new(math.cos(a), 0, math.sin(a)) * wide * 0.07 * math.sqrt(i)
		local long = tall * (1.02 - 0.07 * i) * (0.9 + 0.14 * math.sin(t * 23 + i * 3.1))
		d:ball(CFrame.new(at + out + to * wide * 0.2 + UP * long * 0.44), Vector3.new(wide * 0.05, long * 1.1, wide * 0.05), FOAM, 0.95)
	end
	local n = if d.low then 6 else 13
	for i = 1, n do
		local a = i / n * 6.283 + t * 3
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local k = (i * 0.37 + t * 1.9) % 1
		local w = wide * 0.5 * math.sqrt(math.max(0, 1 - (1.28 * k - 0.1) ^ 2))
		d:ball(Draw.along(at + dir * w + UP * tall * k, UP + dir * 0.12), Vector3.new(0.07 * wide, 0.3 * tall * (1 - 0.5 * k), 0.07 * wide), if i % 2 == 0 then FOAM else GLOW, 0.92)
		-- the crown at its foot
		local lean = (UP + dir * (0.75 + 0.3 * Ease.rand(i * 3.1))).Unit
		local long = tall * (0.24 + 0.2 * Ease.rand(i * 5.7))
		d:ball(Draw.along(at + dir * wide * 0.46 + lean * long * 0.42, lean), Vector3.new(wide * 0.13, long, wide * 0.13), if i % 3 == 0 then FOAM elseif i % 3 == 1 then PALE else GLOW, 0.92)
	end
end
-- the mouth that comes from below. up: how far the teeth are out of the floor, shut: how far they have closed
local function maw(d: D, mid: Vector3, r: number, up: number, shut: number, alpha: number, size: number, seed: number)
	if up <= 0.02 or alpha <= 0.02 then
		return
	end
	local n = if d.low then 10 else 18
	d:disc(CFrame.new(mid + UP * 0.06), r * (1 - 0.3 * shut), BLACK, 0.96 * alpha)
	d:ring(CFrame.new(mid + UP * 0.14), r * (1.04 - 0.3 * shut), size * 0.24, GUM, alpha, 360, "smooth")
	d:ring(CFrame.new(mid + UP * 0.2), r * (1.18 - 0.3 * shut), size * 0.07, GLOW, alpha)
	for i = 1, n do
		local a = i / n * 2 * math.pi + seed
		local long = size * (0.72 + 0.5 * Ease.rand(i * 3.9 + seed)) * (if i % 3 == 0 then 1.3 else 1)
		local far = r * (1 - 0.46 * shut)
		local lean = math.rad(-6 + 50 * shut)
		local foot = CFrame.new(mid) * CFrame.Angles(0, a, 0) * CFrame.new(0, -long * (1 - up), far) * CFrame.Angles(-lean, 0, 0)
		d:ball(foot * CFrame.new(0, long * 0.44, 0), Vector3.new(long * 0.2, long * 1.12, long * 0.17), ROOT, alpha, "slate")
		d:ball(foot * CFrame.new(0, long * 0.52, -long * 0.03), Vector3.new(long * 0.15, long, long * 0.15), TOOTH, alpha, "smooth")
	end
end
-- ripples
local function rings(d: D, at: Vector3, t: number, r: number, alpha: number, n: number?)
	for i = 0, (n or 3) - 1 do
		local x = (t * 0.7 + i / (n or 3)) % 1
		d:ring(CFrame.new(at + UP * 0.08), 0.6 + r * x, 0.34 * (1 - x) + 0.04, if i % 2 == 0 then PALE else GLOW, alpha * (1 - x))
	end
end

local Drownlight = {}
Drownlight["drownlight.fight"] = { move = G.prowl({ beat = 1.25, near = 8, far = 14, high = 1.6, bank = 16, wide = 100 }), clip = "walk" }

-- ───── Deep Bite ─────
local function lunge(t: number, c: any): CFrame?
	return if t < c.hit + 0.42 then G.dash(math.min(t, c.hit), c, 5.2, 6, 0) else nil
end
Drownlight["drownlight.basic"] = {
	length = function(c: any): number
		return c.hit + 0.9
	end,
	move = lunge,
	draw = function(d: D, t: number, c: any)
		local cf = lunge(math.min(t, c.hit), c) or c.root
		local at = S.chest(c.target())
		local dir = cf.LookVector
		-- two ribbons of water stay in the air where it swam
		if t < c.hit + 0.35 then
			local n = if d.low then 5 else 11
			for i = 1, n do
				local then_ = math.min(t, c.hit) - 0.028 * i
				if then_ > 0 then
					local was = lunge(then_, c) :: CFrame
					local thin = (1 - i / n) * (1 - Ease.at(t, c.hit, c.hit + 0.35))
					for _, side in { 1, -1 } do
						d:ball(was * CFrame.new(side * 1.7, 3.6 + 0.5 * math.sin(i + t * 14), 1.4), Vector3.new(0.5, 0.5, 1.9) * thin, if i % 2 == 0 then GLOW else PALE, 0.85)
					end
				end
			end
		end
		local h = t - c.hit
		if h > -0.15 and h < 0.24 then
			G.jaws(d, CFrame.lookAt(at, at + dir), 1 - Ease.inCubic(Ease.at(h, -0.15, 0)), 3.5 * (1 + 0.12 * Ease.at(h, 0.05, 0.24)), 1 - Ease.at(h, 0.08, 0.24), SEA, FOAM, 3)
		end
		if h >= 0 then
			G.blow(d, c, at, dir, h, 6.6, TONE, c.seed or 1)
			spray(d, at, h, 22, 6, 7, 0.6, c.seed or 1)
			if h < 0.1 then
				d:emit("spray", CFrame.new(at), Vector3.new(1.6, 1.6, 1.6), 1, 1)
			end
			rings(d, S.ground(c, at, 0.06).Position, h * 1.4, 6, 1 - Ease.at(h, 0.3, 0.85))
		end
	end,
	cues = { { 0.02, "sound", "drownlight.dive" }, { "hit", "sound", "drownlight.jaws" }, { "hit", "shake", 0.32 }, { "hit", "split", 0.3 }, { "hit", "burst" } },
}

-- ───── Undertow ─────
local function whirl(d: D, t: number, c: any)
	local at: Vector3 = S.hit(c, 1).at
	local mid = S.ground(c, at, 0).Position
	local r = c.attack.radius or 13
	local h = t - c.hit
	local x = Ease.at(t, 0, c.hit)
	local on = Ease.outCubic(Ease.at(t, 0, c.hit * 0.4)) * (1 - Ease.at(h, 0.15, 0.6))
	if on > 0.02 then
		d:disc(CFrame.new(mid + UP * 0.05), r * on, BLACK, 0.7 * on)
		-- arms of water that turn in, faster and faster
		local spin = -(t * 3 + 6 * x * x)
		local arms, steps = if d.low then 3 else 6, if d.low then 5 else 9
		for i = 1, arms do
			local last: Vector3? = nil
			for k = 0, steps do
				local own = 0.1 + 0.9 * k / steps
				local a = i / arms * 2 * math.pi + spin + own * 3.4
				local far = r * own * on * (1 - 0.16 * x)
				local spot = mid + Vector3.new(math.cos(a) * far, 0.2 + 1.3 * own * x, math.sin(a) * far)
				if last then
					d:beam(last, spot, (0.24 + 0.8 * own) * (1 + 0.3 * x), if i % 3 == 0 then FOAM elseif i % 2 == 0 then GLOW else SEA, 0.95 * on)
					if i % 2 == 0 and not d.low then
						d:beam(last * 0.5 + spot * 0.5 + UP * 0.3, spot + UP * 0.3, 0.2 + 0.2 * own, FOAM, on)
					end
				end
				last = spot
			end
		end
		d:ring(CFrame.new(mid + UP * 0.1), r * on, 0.4, PALE, on)
		S.rush(d, c, mid + UP * 1.4, (t * 1.6) % 1, r * 1.1, 1.4, 14, PALE, 0.8 * x * on, 4)
	end
	-- and at the bottom of it there are teeth
	local up = Ease.outCubic(Ease.at(t, c.hit - 0.34, c.hit - 0.12)) * (1 - Ease.at(h, 0.3, 0.62))
	maw(d, mid, r * 0.42, up, Ease.inCubic(Ease.at(t, c.hit - 0.12, c.hit)), 1, r * 0.42, 1)
	if h >= 0 then
		column(d, c, mid, Ease.at(h, 0, 0.95), r * 0.44, r * 1.15, t)
		spray(d, mid + UP * 2, h, 34, r * 0.8, 13, 0.9, 3)
		G.blow(d, c, mid + UP * 3, UP, h, r * 0.75, TONE, 2)
		for k = 0, 1 do
			S.wave(d, CFrame.new(mid + UP * (0.2 + 0.5 * k)), Ease.at(h, 0.08 * k, 0.5 + 0.1 * k), 2, r * 1.15, 2 - 0.7 * k, FOAM, 1, if k == 0 then SEA else DEEP)
		end
		if h < 0.12 then
			d:emit("spray", CFrame.new(mid + UP), Vector3.new(r * 0.5, 1, r * 0.5), 1.6, 2)
		end
	end
end
local function whirlEnd(c: any): number
	return c.hit + 1.25
end
Drownlight["drownlight.special"] = { length = whirlEnd, draw = whirl, cues = { { 0.05, "sound", "drownlight.sonar" }, { 0.3, "sound", "drownlight.dive" }, { "hit", "sound", "drownlight.jaws" }, { "hit", "shake", 0.6 }, { "hit", "split", 0.4 } } }

-- ───── What the Lamp Was For ─────
-- 0.55 it goes under and leaves the lamp behind. 1.10 something is below them. 1.80 it comes up. 2.35 it falls back into the sea.
local HIT, SLAM, OVER = 1.8, 2.35, 3.2
local BIG, BACK = 3.9, 27
local function lantern(d: D, at: Vector3, t: number, on: number, size: number)
	if on <= 0.02 then
		return
	end
	local swing = CFrame.new(at) * CFrame.Angles(0.1 * math.sin(t * 2.2), 0, 0.12 * math.sin(t * 1.7))
	local iron = hex("3E3A36")
	d:post(swing * CFrame.new(0, 0.9 * size, 0), 1.3 * size, 0.24 * size, iron, on, "rust")
	d:post(swing * CFrame.new(0, 1.16 * size, 0), 0.7 * size, 0.34 * size, iron, on, "rust")
	d:post(swing * CFrame.new(0, -0.9 * size, 0), 1.4 * size, 0.24 * size, iron, on, "rust")
	for i = 0, 3 do
		d:box(swing * CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(0.55 * size, 0, 0), Vector3.new(0.14, 1.7, 0.14) * size, iron, on, "rust")
	end
	d:ball(swing, Vector3.new(0.86, 1.3, 0.86) * size * (0.94 + 0.06 * math.sin(t * 23)), CORE, on)
	for k = 1, 3 do
		d:ball(at, size * (1.5 + 1.5 * k), LAMP, (0.26 - 0.06 * k) * on)
	end
	d:light(at, LAMP, 34, 2.6 * on)
end
local function sea(d: D, t: number, c: any)
	local place = c.realm
	if not place then
		return
	end
	local Realm = Kit.Realm
	Realm.round(d, place, 200, 24, 9, hex("7FB4D0"), 0.9)
	-- ribs of ships that followed the lamp
	for w, one in { { 158, 30, 7 }, { 224, 24, 6 }, { 98, 26, 6 }, { 286, 32, 7 } } do
		for i = 1, if d.low then 4 else one[3] do
			local k = (i - 0.5) / one[3]
			local high = one[2] * (0.55 + 0.45 * math.sin(k * math.pi)) * place.sky
			local cf = Realm.edge(place, one[1] + 17 * (k - 0.5), high * 0.36 - 3 + 0.5 * math.sin(t * 1.2 + w), 5 + w % 2)
			d:ball(cf * CFrame.Angles(0, 0, math.rad(24 * (0.5 - k) + 8)), Vector3.new(1.9, high, 1.9), hex(if i % 2 == 0 then "1D2C38" else "243644"), 1, "slate")
		end
	end
	-- slow black swell all the way round
	for i = 1, if d.low then 8 else 20 do
		local cf = Realm.edge(place, i / 20 * 360, 0.4 + 1.3 * math.sin(t * 1.5 + i * 1.9), 3 + 5 * (i % 3))
		d:ball(cf, Vector3.new(21, 5.4, 5), hex(if i % 2 == 0 then "0E2A42" else "123650"), 1, "smooth")
		d:ball(cf * CFrame.new(0, 2.3, -1.1), Vector3.new(13, 0.6, 1.4), GLOW, 0.4)
	end
end
Drownlight["drownlight.ultimate"] = {
	hit = HIT,
	length = OVER,
	blows = { 0, SLAM - HIT },
	scene = {
		-- a lamp comes down in the dark. Then you see the teeth
		page = function(d: D, cf: CFrame, x: number, out: number, t: number)
			local hang = Ease.outCubic(Ease.at(x, 0, 0.5))
			local y = 0.95 - 0.8 * hang + 0.03 * math.sin(t * 9)
			G.path(d, cf, { { -0.75, 1.42 }, { -0.35, 1.3 }, { -0.08, 1.02 }, { 0, y + 0.2 } }, hang, 0.07, Color3.fromHex("2F6FA8"), 1, 0.07)
			for k, one in { { 1.0, 0.16 }, { 0.68, 0.32 }, { 0.36, 1 } } do
				G.spot(d, cf, 0, y, one[1] * hang * (1 + 1.6 * out), one[1] * hang * (1 + 1.6 * out), Color3.fromHex(if k == 3 then "FFF2C8" else "FFC65A"), one[2], 0.06 + 0.02 * k)
			end
			local jaw = Ease.outCubic(Ease.at(x, 0.42, 0.85))
			for i = -3, 3 do
				local long = (0.62 - 0.06 * i * i + 0.1 * Ease.rand(i + 9)) * jaw
				for side = -1, 1, 2 do
					local edge = side * (1.48 - 0.05 * i * i - 0.42 * out)
					G.spot(d, cf, i * 0.32 + 0.08 * side, edge - side * long * 0.45, 0.19, long * 1.25, Color3.fromHex(if side > 0 then "D9CBA4" else "F2E7C8"), jaw, 0.12, 0, "smooth")
				end
			end
		end,
		realm = { sky = { "35607C", "17344B", "0A1826", "04090F" }, floor = { "081420", "0B1E30", "0E2C46" }, rim = "4CC3FF", things = sea },
		beast = function(t: number, c: any): (CFrame, number)
			local f = Steps.stage(c)
			if t < 0.62 then
				-- drifts toward us, and sinks
				local sink = Ease.inCubic(Ease.at(t, 0.36, 0.62))
				return f * CFrame.new(0, -5 - 34 * sink, BACK - 5 * Ease.at(t, 0, 0.6)), BIG
			end
			-- straight up, mouth first, and over
			local y = if t < HIT then -62 + 41 * Ease.at(t, 1.34, HIT) ^ 1.6 elseif t < 2.12 then -21 + 31 * Ease.outQuad(Ease.at(t, HIT, 2.12)) else 10 - 74 * Ease.at(t, 2.12, 2.52) ^ 2
			return f * CFrame.new(0, y, 5 - 12 * Ease.at(t, 2, 2.5)), BIG
		end,
		camera = function(t: number, c: any): (Vector3, Vector3, number, number?)
			local f = Steps.stage(c)
			local function at(x: number, y: number, z: number): Vector3
				return (f * CFrame.new(x, y, z)).Position
			end
			if t < 0.56 then
				-- the lamp comes out of the dark first. Then what is behind it
				local x = Ease.smooth(Ease.at(t, 0, 0.56))
				return at(9 - 3 * x, 4 + 1 * x, 3 + 1 * x), at(0, 10 - 1.5 * x, BACK - 3), 66 - 5 * x, math.rad(4 - 4 * x)
			elseif t < 1.3 then
				-- from high above: one small light on a black sea, and a shape under it
				local x = Ease.smooth(Ease.at(t, 0.56, 1.3))
				return at(3 - 3 * x, 47 - 9 * x, 9 - 3 * x), at(0, 0, 0), 60 - 4 * x, math.rad(-14 + 14 * x)
			elseif t < 1.66 then
				-- on the water with them. The teeth are already higher than their heads
				local x = Ease.at(t, 1.3, 1.66)
				return at(-3 + 1 * x, 1.7, -4.5 + 0.8 * x), at(2, 6 + 2 * x, 8), 80 - 5 * x, math.rad(5 * x)
			end
			local x = Ease.outCubic(Ease.at(t, 1.66, OVER))
			return at(-37 - 6 * x, 6 + 7 * x, -25 - 5 * x), at(0, 17 - 11 * Ease.smooth(Ease.at(t, 2.05, 2.6)), 2), 72, math.rad(-3 + 3 * x)
		end,
		dim = function(t: number): number
			return 0.42 * Steps.span(t, 0, 0.4, 1.7, 1.85) + 0.12 * Steps.span(t, 1.7, 1.85, 2.8, OVER)
		end,
		tint = function(t: number): (Color3, number)
			return DEEP, 0.2 * Ease.at(t, 0.3, 0.9) * (1 - Ease.at(t, 2.6, OVER))
		end,
	},
	draw = function(d: D, t: number, c: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		-- where it went under
		local w = t - 0.5
		if w > 0 and w < 0.8 then
			local at = (f * CFrame.new(0, 0, BACK - 5)).Position
			S.wave(d, CFrame.new(at.X, mid.Y + 0.2, at.Z), Ease.at(w, 0, 0.7), 3, 20, 2, PALE, 0.9, DEEP)
			spray(d, Vector3.new(at.X, mid.Y, at.Z), w, 20, 9, 8, 1, 4)
		end
		-- the lamp hangs over them all by itself
		local on = Ease.at(t, 0.44, 0.66) * (1 - Ease.at(t, HIT - 0.16, HIT - 0.1)) * (if t > 1.42 and math.sin(t * 60) > 0.3 then 0.4 else 1)
		lantern(d, mid + UP * (9 + 0.4 * math.sin(t * 3)), t, on, 1.5)
		if on > 0 then
			rings(d, mid + UP * 0.5, t, 13, 0.8 * on, 4)
			d:disc(CFrame.new(mid + UP * 0.72), 9, LAMP, 0.14 * on)
		end
		-- below: two eyes and a mouth that keeps getting bigger
		local near = Ease.at(t, 0.86, 1.36)
		if near > 0 and t < 1.4 then
			local r = 5 + 8.5 * near * near
			d:ball(CFrame.new(mid + UP * 0.42) * f.Rotation * CFrame.new(0, 0, r * 0.5), Vector3.new(r * 2.5, 0.08, r * 3.3), hex("0B2D4A"), 0.9 * near)
			d:disc(CFrame.new(mid + UP * 0.5), r * 0.96, BLACK, near)
			for i = 1, if d.low then 10 else 18 do
				local a = i / 18 * 2 * math.pi
				local long = r * (0.34 + 0.16 * Ease.rand(i * 3.9))
				d:ball(CFrame.new(mid + UP * 0.6) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, r * 0.98 - long * 0.42), Vector3.new(long * 0.24, 0.1, long), TOOTH, 0.85 * near)
			end
			for _, side in { 1, -1 } do
				d:ball(CFrame.new(mid + UP * 0.6) * f.Rotation * CFrame.new(side * r * 0.9, 0, r * 1.36), Vector3.new(r * 0.2, 0.1, r * 0.2), PALE, near)
			end
		end
		-- the teeth come out of the sea on every side
		local up = Ease.outCubic(Ease.at(t, 1.3, 1.62)) * (1 - Ease.at(t, HIT + 0.2, HIT + 0.42))
		maw(d, mid + UP * 0.4, 11.5, up, Ease.inCubic(Ease.at(t, HIT - 0.16, HIT)), 1, 12, 2)
		local h = t - HIT
		if h > -0.3 then
			column(d, c, mid, Ease.at(h, -0.12, 1.1), 13, 23, t)
		end
		if h >= 0 then
			spray(d, mid + UP * 4, h, 64, 20, 24, 1.15, 5)
			G.blow(d, c, mid + UP * 6, UP, h, 15, TONE, 2)
			for k = 0, 2 do
				S.wave(d, CFrame.new(mid + UP * (0.3 + 0.7 * k)), Ease.at(h, 0.07 * k, 0.6 + 0.1 * k), 5, 34 - 4 * k, 3.6 - k, if k == 0 then FOAM else PALE, 1, if k == 1 then SEA else DEEP)
			end
			if h < 0.14 then
				d:emit("spray", CFrame.new(mid + UP * 3), Vector3.new(12, 4, 12), 3, 3)
			end
			d:light(mid + UP * 12, GLOW, 70, 3 * (1 - Ease.at(h, 0, 0.6)))
		end
		-- and all of it falls back
		local z = t - SLAM
		if z >= 0 then
			local at = (f * CFrame.new(0, 0, -9)).Position
			at = Vector3.new(at.X, mid.Y, at.Z)
			spray(d, at, z, 60, 27, 20, 1.2, 8)
			local x = Ease.at(z, 0, 0.8)
			d:wall(CFrame.new(at), 4 + 36 * Ease.outCubic(x), 5 * (1 - x), SEA, 0.55 * (1 - x))
			d:wall(CFrame.new(at), 4.6 + 36 * Ease.outCubic(x), 1.3 * (1 - x), FOAM, 0.9 * (1 - x))
			for i = 1, 5 do
				local a = i / 5 * 6.283 + 0.4
				column(d, c, at + Vector3.new(math.cos(a), 0, math.sin(a)) * 13, Ease.at(z, 0.03 * i, 0.8), 4.6, 15, t + i)
			end
			if z < 0.14 then
				d:emit("spray", CFrame.new(at + UP), Vector3.new(18, 2, 18), 3, 3)
				d:emit("mist", CFrame.new(at + UP * 2), Vector3.new(24, 3, 24), 3, 2)
			end
			d:light(at + UP * 6, PALE, 70, 2.8 * (1 - Ease.at(z, 0, 0.6)))
		end
	end,
	stay = 6,
	-- the floor stays wet and black for a while. Far down, a lamp goes on again
	after = function(d: D, t: number, c: any, depth: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		local long = if depth then depth.after else 6
		local on = Ease.at(t, 0.1, 0.6) * (1 - Ease.at(t, long - 1.2, long))
		for i = 1, if d.low then 4 else 8 do
			local a = i / 8 * 6.283
			d:disc(CFrame.new(mid + Vector3.new(math.cos(a), 0, math.sin(a)) * 7.4 + UP * (0.03 + 0.004 * i)), 6.6 * (0.8 + 0.3 * Ease.rand(i * 3.3)) * on, BLACK, 0.95)
		end
		d:disc(CFrame.new(mid + UP * 0.075), 9.4 * on, hex("0B2438"), 0.95)
		rings(d, mid, t * 0.6, 13, 0.75 * on, 3)
		local lit = Ease.at(t, 1.5, 2.6) * (1 - Ease.at(t, long - 1.6, long - 0.8))
		if lit > 0 then
			local spot = mid + Vector3.new(3 * math.sin(t * 0.7), 0.13, 2 * math.cos(t * 0.5))
			for k = 0, 2 do
				d:disc(CFrame.new(spot + UP * 0.01 * k), 2.4 - 0.8 * k, if k == 2 then CORE else LAMP, (0.2 + 0.3 * k) * lit)
			end
			d:light(spot + UP, LAMP, 14, 1.4 * lit)
		end
	end,
	cues = {
		{ 0.05, "sound", "drownlight.lure" }, { 0.5, "sound", "drownlight.dive" }, { 0.86, "sound", "drownlight.sonar" }, { 0.9, "vignette", 0.8, "04090F" }, { 1.3, "shake", 0.35 }, { 1.3, "sound", "drownlight.growl" },
		{ "hit", "sound", "drownlight.jaws" }, { "hit", "impact", 0.06 }, { "hit", "stop", 0.08 }, { "hit", "shake", 1 }, { "hit", "split", 0.8 }, { SLAM, "sound", "drownlight.flood" }, { SLAM, "shake", 0.9 }, { SLAM, "haze", 0.4 },
	},
}

-- ───── wild ─────
Drownlight["drownlight.wild1"] = {
	length = function(c: any): number
		return c.hit + 1
	end,
	draw = function(d: D, t: number, c: any)
		local h = t - c.hit
		local at = (c.root * CFrame.new(0, 3.4, -4.4)).Position
		if h > -0.15 and h < 0.24 then
			G.jaws(d, CFrame.lookAt(at, at + c.root.LookVector), 1 - Ease.inCubic(Ease.at(h, -0.15, 0)), 3.8, 1 - Ease.at(h, 0.08, 0.24), SEA, FOAM, 3)
		end
		if h >= 0 then
			G.blow(d, c, at, c.root.LookVector, h, 6.8, TONE, 2)
			spray(d, at, h, 20, 6, 7, 0.6, 2)
		end
	end,
	cues = { { 0.05, "sound", "drownlight.dive" }, { "hit", "sound", "drownlight.jaws" }, { "hit", "shake", 0.45 } },
}
Drownlight["drownlight.wild2"] = { length = whirlEnd, draw = whirl, cues = { { 0.05, "sound", "drownlight.sonar" }, { "hit", "sound", "drownlight.jaws" }, { "hit", "shake", 0.6 } } }
Drownlight["drownlight.wild3"] = {
	length = function(c: any): number
		return S.last(c) + 0.6
	end,
	draw = function(d: D, t: number, c: any)
		-- walls of black water that run outward, one after the other
		local n, gap = c.attack.count or 2, c.attack.gap or 0.7
		local range, speed = c.attack.range or 42, c.attack.speed or 26
		local floor = S.ground(c, c.root.Position, 0)
		for k = 1, n do
			local begin = S.ringStart(c) + (k - 1) * gap
			local r = (t - begin) * speed
			if r > 0 and r < range + 4 then
				local fade = 1 - Ease.at(r, range - 4, range + 4)
				d:wall(floor, r, 4.4 * fade, DEEP, 0.95 * fade, 360, 1.4, "smooth")
				d:wall(floor * CFrame.new(0, 3.4 * fade, 0), r + 0.2, 1.2 * fade, FOAM, fade)
				d:ring(floor * CFrame.new(0, 0.1, 0), r - 1.6, 1, GLOW, 0.8 * fade)
				for i = 1, if d.low then 8 else 20 do
					local a = i / 20 * 6.283 + k
					d:ball(floor.Position + Vector3.new(math.cos(a) * r, 4.4 * fade + 0.8 * math.sin(t * 20 + i * 2), math.sin(a) * r), 0.6 * fade, PALE, 0.9)
				end
			end
		end
	end,
	cues = { { 0.1, "sound", "drownlight.growl" }, { "hit", "sound", "drownlight.flood" }, { "hit", "shake", 0.5 } },
}

return Drownlight
