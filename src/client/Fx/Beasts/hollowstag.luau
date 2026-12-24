--!strict
-- Hollow Stag's attacks: Antler Lance, Ghost Herd and The Last Winter, and the three it uses as a wild beast.
-- Wherever it strikes, a bare tree grows. None of them ever had a leaf.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local G = require(script.Parent.Grimfx)
local Ease, Draw = Kit.Ease, Kit.Draw
type D = Kit.Draw

local hex = Color3.fromHex
local SNOW, PALE, ICE, GLOW, DEEP, NIGHT = hex("FAFEFF"), hex("D3F4FF"), hex("9FE8FF"), hex("5FC4FF"), hex("2F6FA8"), hex("0C1622")
local TONE: G.Blow = { hot = SNOW, light = PALE, main = GLOW, deep = DEEP, points = 6, dust = false }
local UP = Vector3.new(0, 1, 0)

-- one limb of ice, thick at a and thin at b
local function limb(d: D, a: Vector3, b: Vector3, wide: number, color: Color3, alpha: number)
	local way = b - a
	local long = way.Magnitude
	if long < 0.05 then
		return
	end
	local cf = Draw.along(a + way * 0.46, way)
	d:ball(cf, Vector3.new(wide, long * 1.12, wide), color, alpha)
	d:ball(cf * CFrame.new(0, -long * 0.06, 0), Vector3.new(wide * 0.45, long * 0.94, wide * 1.12), SNOW, alpha)
end
-- a bare tree that shoots out of a place along dir. grow 0 to 1
local function tree(d: D, foot: Vector3, dir: Vector3, high: number, grow: number, seed: number, alpha: number, twigs: number?)
	if grow <= 0.02 or alpha <= 0.02 then
		return
	end
	local up = dir.Unit
	local side = if math.abs(up.Y) > 0.9 then Vector3.new(math.cos(seed), 0, math.sin(seed)) else up:Cross(UP).Unit
	local other = up:Cross(side).Unit
	local bend = foot + (up + side * 0.12) * high * 0.5 * math.min(1, grow * 1.7)
	limb(d, foot, bend, high * 0.075, GLOW, alpha)
	local tip = bend + (up - side * 0.1) * high * 0.5 * math.clamp(grow * 1.7 - 0.7, 0, 1)
	limb(d, bend, tip, high * 0.05, ICE, alpha)
	local n = if d.low then 3 else (twigs or 6)
	for i = 1, n do
		local k = 0.3 + 0.6 * i / n
		local own = math.clamp(grow * 2.2 - k * 1.3, 0, 1)
		if own > 0.02 then
			local at = if k < 0.5 then foot:Lerp(bend, k * 2) else bend:Lerp(tip, k * 2 - 1)
			local a = i * 2.4 + seed
			local out = (side * math.cos(a) + other * math.sin(a) + up * 0.75).Unit
			local long = high * (0.42 - 0.24 * k) * own
			limb(d, at, at + out * long, high * 0.032, if i % 2 == 0 then ICE else GLOW, alpha)
			if not d.low and high > 5 and i % 2 == 0 then
				local m = at + out * long * 0.55
				limb(d, m, m + (out + up * 0.9 + side * 0.5).Unit * long * 0.5, high * 0.02, PALE, alpha)
			end
		end
	end
end
-- frost that runs over the floor: arms with twigs, always six ways apart. open 0 to 1
local function frost(d: D, at: Vector3, r: number, open: number, alpha: number, seed: number, arms: number?)
	if open <= 0.02 or alpha <= 0.02 then
		return
	end
	local n = if d.low then 5 else (arms or 9)
	for i = 1, n do
		local a = i / n * 2 * math.pi + seed + 0.24 * math.sin(i * 5 + seed)
		local arm = CFrame.new(at) * CFrame.Angles(0, a, 0)
		local long = r * (0.7 + 0.3 * Ease.rand(i * 3.3 + seed)) * open
		d:box(arm * CFrame.new(0, 0, -long * 0.5), Vector3.new(0.03 * r, 0.05, long), SNOW, alpha)
		for k = 1, if d.low then 1 else 3 do
			local far = 0.26 + 0.22 * k
			if open > far then
				local own = long * 0.34 * (1.1 - far) * math.min(1, (open - far) * 6)
				for _, side in { 1, -1 } do
					d:box(arm * CFrame.new(side * own * 0.34, 0.01, -long * far - own * 0.34) * CFrame.Angles(0, -side * 0.8, 0), Vector3.new(0.02 * r, 0.05, own), if k == 2 then ICE else PALE, alpha)
				end
			end
		end
	end
end
-- pieces of ice that fly and fall
local function burst(d: D, at: Vector3, h: number, n: number, size: number, speed: number, seed: number)
	if h < 0 or h > 1.1 then
		return
	end
	for i = 1, if d.low then math.ceil(n * 0.45) else n do
		local a, k = i * 2.4 + seed, Ease.rand(i * 3.1 + seed)
		local go = Vector3.new(math.cos(a), 0.5 + 0.9 * Ease.rand(i * 1.7), math.sin(a)) * speed * (0.4 + 0.7 * k)
		local w = size * (0.5 + 0.8 * k) * (1 - Ease.at(h, 0.6, 1.1))
		d:box(CFrame.new(at + go * h - UP * 26 * h * h) * CFrame.Angles(h * 9 + i, h * 7 * k, i), Vector3.new(w * 0.4, w, w * 0.3), if i % 3 == 0 then SNOW elseif i % 3 == 1 then ICE else GLOW, 0.95)
	end
end
-- a stag made of nothing but light. run: its place in the gallop
local function ghost(d: D, cf: CFrame, run: number, size: number, alpha: number)
	if alpha <= 0.03 then
		return
	end
	local s = size
	local bob = 0.3 * math.sin(run * 2 * math.pi)
	local body = cf * CFrame.new(0, (3.4 + bob) * s, 0) * CFrame.Angles(math.rad(8 * math.cos(run * 2 * math.pi)), 0, 0)
	d:ball(body, Vector3.new(1.1, 1.4, 3.4) * s, GLOW, alpha * 0.85)
	d:ball(body * CFrame.new(0, 0.1 * s, -0.9 * s), Vector3.new(1.0, 1.5, 1.4) * s, ICE, alpha)
	d:ball(body * CFrame.new(0, 1.1 * s, -2.0 * s) * CFrame.Angles(math.rad(-46), 0, 0), Vector3.new(0.62, 2.1, 0.7) * s, ICE, alpha)
	d:ball(body * CFrame.new(0, 1.74 * s, -2.9 * s) * CFrame.Angles(math.rad(-14), 0, 0), Vector3.new(0.46, 0.5, 1.2) * s, SNOW, alpha)
	for _, side in { 1, -1 } do
		local root = (body * CFrame.new(side * 0.2 * s, 2.0 * s, -2.5 * s)).Position
		local bend = (body * CFrame.new(side * 1.1 * s, 3.1 * s, -1.9 * s)).Position
		local tip = (body * CFrame.new(side * 1.2 * s, 4.5 * s, -2.5 * s)).Position
		limb(d, root, bend, 0.22 * s, PALE, alpha)
		limb(d, bend, tip, 0.17 * s, PALE, alpha)
		if not d.low then
			limb(d, bend, (body * CFrame.new(side * 0.6 * s, 3.9 * s, -3.0 * s)).Position, 0.14 * s, PALE, alpha)
			limb(d, bend, (body * CFrame.new(side * 2.0 * s, 3.9 * s, -1.8 * s)).Position, 0.14 * s, PALE, alpha)
		end
		for k, z in { -1.1, 1.3 } do
			local swing = math.sin((run + (if k == 1 then 0 else 0.45) + side * 0.06) * 2 * math.pi)
			local hip = body * CFrame.new(side * 0.4 * s, -0.4 * s, z * s) * CFrame.Angles(math.rad(48 * swing), 0, 0)
			d:ball(hip * CFrame.new(0, -1.2 * s, 0), Vector3.new(0.34, 2.5, 0.4) * s, GLOW, alpha * 0.9)
		end
	end
end

local Hollowstag = {}
Hollowstag["hollowstag.fight"] = { move = G.prowl({ beat = 0.95, near = 8, far = 15, bank = 12, wide = 94 }), clip = "run" }

-- ───── Antler Lance ─────
local function lance(t: number, c: any): CFrame?
	return if t < c.hit + 0.45 then G.dash(math.min(t, c.hit), c, 5.6, 4, 0) else nil
end
Hollowstag["hollowstag.basic"] = {
	length = function(c: any): number
		return c.hit + 1
	end,
	move = lance,
	draw = function(d: D, t: number, c: any)
		local cf = lance(math.min(t, c.hit), c) or c.root
		-- every hoof leaves a small tree
		local from: Vector3 = c.home.Position
		local way = cf.Position - from
		local n = math.clamp(math.floor(way.Magnitude / 2.4), 1, if d.low then 4 else 8)
		for i = 1, n do
			local k = (i - 0.5) / n
			local begin = c.hit * math.sqrt(k)
			local own = Ease.outCubic(Ease.at(t, begin, begin + 0.16)) * (1 - Ease.at(t, c.hit + 0.2 + 0.3 * k, c.hit + 0.45 + 0.3 * k))
			local side = if i % 2 == 0 then 0.9 else -0.9
			local spot = S.ground(c, from + way * k + cf.RightVector * side, 0).Position
			tree(d, spot, UP + cf.LookVector * 0.5 + cf.RightVector * side * 0.3, 2.6 + 0.8 * Ease.rand(i), own, i, 1, 3)
		end
		local h = t - c.hit
		if h >= 0 then
			local at = S.chest(c.target())
			local dir = cf.LookVector
			G.blow(d, c, at, dir, h, 6.4, TONE, c.seed or 1)
			burst(d, at, h, 16, 1, 15, c.seed or 1)
			-- the antlers go on growing on the other side
			local grow = Ease.outCubic(Ease.at(h, 0, 0.14))
			local gone = 1 - Ease.at(h, 0.4, 0.7)
			local across = Vector3.new(-dir.Z, 0, dir.X)
			for k, side in { 1, -1 } do
				tree(d, at - dir * 1.4 + across * side * 0.7 - UP * 1.2, dir * 1.1 + UP * 0.75 + across * side * 0.55, 8.4, grow, k * 2 + (c.seed or 0), gone, 6)
			end
			frost(d, S.ground(c, at, 0.07).Position, 6, Ease.outCubic(Ease.at(h, 0, 0.25)), 1 - Ease.at(h, 0.6, 1), c.seed or 1)
		end
	end,
	cues = { { 0.02, "sound", "hollowstag.gallop" }, { "hit", "sound", "hollowstag.antler" }, { "hit", "shake", 0.3 }, { "hit", "split", 0.3 }, { "hit", "burst" } },
}

-- ───── Ghost Herd ─────
local HERD = { { 0, 0, 1.25 }, { -3.4, 4.5, 1.0 }, { 3.6, 5.5, 1.05 }, { -1.3, 10, 1.1 }, { 4.6, 12.5, 0.9 }, { -4.8, 13.5, 0.95 }, { 1.4, 17, 1.0 } }
local function herd(d: D, t: number, c: any)
	local range, wide = c.attack.range or 34, c.attack.radius or 7
	local from = c.root.Position
	local dir = Steps.toward(c, c.to)
	local floor = Steps.facing(Vector3.new(from.X, S.ground(c, from, 0).Y, from.Z), from + dir, c.root)
	local h = t - c.hit
	if h < 0 then
		local x = Ease.at(t, 0.1, c.hit)
		frost(d, floor.Position + UP * 0.08, 5 + 3 * x, x, 1, 1)
		d:light(floor.Position + UP * 4, GLOW, 24, 2.4 * x)
		d:motes(floor, t, { n = 16, radius = 6, height = 8, color = SNOW, size = 0.2, period = 0.9, alpha = x, spin = 2 })
	end
	local speed = range / 0.52
	for i, one in HERD do
		if not (d.low and i > 4) then
			local gone = (h + 0.22) * speed - one[2]
			if gone > -4 and gone < range + 15 then
				local alpha = Ease.at(gone, -4, 3) * (1 - Ease.at(gone, range - 1, range + 13))
				local place = floor * CFrame.new(one[1] * wide / 7, 0, -gone + 5)
				ghost(d, place, t * 3.1 + i * 0.27, one[3], alpha)
				if h > -0.2 and i % 2 == 1 then
					d:emit("mist", place * CFrame.new(0, 0.6, 1), Vector3.new(1.6, 0.4, 2), 0.7, 0.7 * alpha)
				end
			end
		end
	end
	if h >= -0.1 then
		-- where they ran, trees stand
		local n = if d.low then 6 else 13
		for i = 1, n do
			local k = (i - 0.5) / n
			local own = Ease.outCubic(Ease.at(h, 0.5 * k, 0.5 * k + 0.16)) * (1 - Ease.at(h, 0.95 + 0.2 * k, 1.15 + 0.2 * k))
			local side = (if i % 2 == 0 then 1 else -1) * wide * (0.62 + 0.3 * Ease.rand(i * 2.7))
			tree(d, (floor * CFrame.new(side, 0, -range * k - 2)).Position, UP + dir * 0.35 + floor.RightVector * side * 0.04, 4.6 + 2.6 * Ease.rand(i * 1.9), own, i, 1, 4)
		end
		local x = Ease.at(h, 0, 0.55)
		if x > 0 and x < 1 then
			for i = 1, if d.low then 2 else 4 do
				local z = -range * math.min(1, x * 1.05) + i * 2.6
				S.wave(d, floor * CFrame.new(0, 0.12, z), Ease.at(x, 0.1 * i, 0.4 + 0.1 * i), 1, wide * 0.9, 1, SNOW, 0.9, GLOW)
			end
			d:light((floor * CFrame.new(0, 4, -range * x)).Position, PALE, 34, 2.6 * (1 - x * 0.5))
		end
	end
end
local function herdEnd(c: any): number
	return c.hit + 1.4
end
Hollowstag["hollowstag.special"] = { length = herdEnd, draw = herd, cues = { { 0.08, "sound", "hollowstag.breath" }, { "hit", "sound", "hollowstag.ghosts" }, { "hit", "shake", 0.55 }, { "hit", "split", 0.4 } } }

-- ───── The Last Winter ─────
-- 0.10 it breathes in, and takes every colour with it. 1.00 the frost reaches them. 1.80 one hoof: a forest. 2.35 one call: no forest.
local HIT, CALL, OVER = 1.8, 2.35, 3.2
local BIG, BACK = 1.9, 25
local WOOD = {}
for i = 1, 17 do
	local a = i * 2.39996
	local r = if i <= 6 then 5 + 1.4 * (i % 2) else 9 + 6.5 * Ease.rand(i * 2.7)
	WOOD[i] = { math.cos(a) * r, math.sin(a) * r, (if i <= 6 then 15 else 12) + 6 * Ease.rand(i * 4.1), r }
end
local function field(d: D, t: number, c: any)
	local place = c.realm
	if not place then
		return
	end
	local Realm = Kit.Realm
	-- the moon stands exactly behind it
	Realm.round(d, place, 0, 30, 24, hex("5F8CAA"), 0.9)
	Realm.round(d, place, 0, 30, 21, hex("DDF1FA"), 1, 0.8)
	Realm.round(d, place, 176, 26, 13, hex("9CC4DC"), 0.9)
	-- hills of snow, and a wood that lost its leaves a hundred years ago
	for i = 1, if d.low then 6 else 11 do
		Realm.round(d, place, i / 11 * 360 + 12, -9 + 3 * (i % 3), 17 + 5 * (i % 2), hex(if i % 2 == 0 then "1A2C3E" else "223A50"), 1, 1 + 0.6 * (i % 3))
	end
	for i = 1, if d.low then 10 else 26 do
		local seed = Ease.rand(i * 3.9)
		local angle = i / 26 * 360 + 6 * seed
		if math.abs((angle + 180) % 360 - 180) > 16 then
			local high = (20 + 15 * seed) * place.sky
			local cf = Realm.edge(place, angle, high * 0.5 - 2, 6 + 5 * Ease.rand(i * 1.7))
			d:ball(cf * CFrame.Angles(0, 0, 0.1 * (seed - 0.5)), Vector3.new(1.3, high, 1.3), NIGHT, 1, "smooth")
			if not d.low then
				for k = 1, 3 do
					local side = if (k + i) % 2 == 0 then 1 else -1
					d:ball(cf * CFrame.new(side * high * 0.1, high * (0.02 + 0.13 * k), 0) * CFrame.Angles(0, 0, math.rad(-side * 42)), Vector3.new(0.7, high * (0.36 - 0.06 * k), 0.7), NIGHT, 1, "smooth")
				end
			end
		end
	end
end
Hollowstag["hollowstag.ultimate"] = {
	hit = HIT,
	length = OVER,
	blows = { 0, CALL - HIT },
	scene = {
		-- antlers grow over the page until they hold the moon
		page = function(d: D, cf: CFrame, x: number, out: number, t: number)
			local moon = Ease.outCubic(Ease.at(x, 0.2, 0.7))
			G.spot(d, cf, 0, 0.62, (0.86 + 1.5 * out) * moon, (0.86 + 1.5 * out) * moon, PALE, 0.9, 0.05)
			for side = -1, 1, 2 do
				local function arm(points: { { number } }, from: number, wide: number)
					local own: { { number } } = {}
					for i, p in points do
						own[i] = { p[1] * side, p[2], p[3] }
					end
					G.path(d, cf, own, Ease.at(x, from, from + 0.4), wide, GLOW, 1, 0.09)
				end
				arm({ { 0.1, -0.5 }, { 0.36, -0.16 }, { 0.66, 0.2 }, { 0.82, 0.68, 0.8 }, { 0.72, 1.2, 0.6 } }, 0.02, 0.1)
				arm({ { 0.36, -0.16 }, { 0.74, -0.2 }, { 1.0, 0.04, 0.7 } }, 0.2, 0.08)
				arm({ { 0.66, 0.2 }, { 0.92, 0.3 }, { 1.05, 0.62, 0.7 } }, 0.34, 0.07)
				arm({ { 0.8, 0.62 }, { 0.5, 0.86 }, { 0.46, 1.16, 0.7 } }, 0.46, 0.07)
			end
			local skull = Ease.back(Ease.at(x, 0, 0.3))
			G.spot(d, cf, 0, -0.66, 0.5 * skull, 0.56 * skull, Color3.fromHex("CFC6B0"), 1, 0.1, 0, "smooth")
			G.spot(d, cf, 0, -1.02, 0.28 * skull, 0.62 * skull, Color3.fromHex("B9AE94"), 1, 0.11, 0, "smooth")
			for side = -1, 1, 2 do
				G.spot(d, cf, side * 0.13, -0.66, 0.15 * skull, 0.19 * skull, NIGHT, 1, 0.14, side * 14, "smooth")
				G.spot(d, cf, side * 0.13, -0.66, 0.05 * skull, 0.06 * skull, GLOW, Ease.at(x, 0.7, 0.9), 0.17)
			end
		end,
		realm = { sky = { "35566E", "1A3349", "0B1726", "04080E" }, floor = { "4C6A80", "68879C", "33495C" }, rim = "F2FDFF", things = field },
		beast = function(t: number, c: any): (CFrame, number)
			local rise = Ease.outCubic(Ease.at(t, 0, 0.26))
			return Steps.stage(c) * CFrame.new(0, -12 * (1 - rise) - 22 * Ease.inCubic(Ease.at(t, 2.86, OVER)), BACK), BIG
		end,
		camera = function(t: number, c: any): (Vector3, Vector3, number, number?)
			local f = Steps.stage(c)
			local function at(x: number, y: number, z: number): Vector3
				return (f * CFrame.new(x, y, z)).Position
			end
			if t < 0.66 then
				-- it stands in the moon. The snow falls up, into its ribs
				local x = Ease.smooth(Ease.at(t, 0, 0.66))
				return at(3.5 - 2 * x, 2.6 + 0.8 * x, 6 - 1 * x), at(0, 11.5 + 1.5 * x, BACK), 62 - 5 * x, math.rad(-3 * x)
			elseif t < 1.2 then
				-- over their heads: the frost comes across the floor
				local x = Ease.smooth(Ease.at(t, 0.66, 1.2))
				return at(-21 + 5 * x, 21 - 2 * x, -20 + 2 * x), at(1, 1, 5 - 3 * x), 62 - 3 * x, math.rad(6 - 6 * x)
			elseif t < 1.72 then
				-- the head, from below. It rears up out of the picture
				local x = Ease.at(t, 1.2, 1.72)
				local look = (c.bone("Head") * CFrame.new(0, 0.6, -0.4)).Position
				return look + f:VectorToWorldSpace(Vector3.new(8 - 6 * x, -2.5 + 1.5 * x, -14 + 2.5 * x)), look + UP * (2.2 - 0.4 * x), 58, math.rad(-7 + 5 * x)
			elseif t < CALL - 0.02 then
				-- on the floor with them, and the wood shoots up all around
				local x = Ease.outCubic(Ease.at(t, 1.72, CALL))
				return at(-30 - 3 * x, 3.4 + 2 * x, -17 - 2 * x), at(0, 8 + 3 * x, 2), 74, math.rad(-4 + 2 * x)
			end
			local x = Ease.outCubic(Ease.at(t, CALL, OVER))
			return at(27 + 6 * x, 9 + 9 * x, -25 - 5 * x), at(0, 9 - 3 * x, 4), 72, math.rad(3 - 3 * x)
		end,
		dim = function(t: number): number
			return 0.16 * Steps.span(t, 0, 0.3, 2.7, OVER)
		end,
		tint = function(t: number): (Color3, number)
			return PALE, 0.16 * Ease.at(t, 0.2, 1) * (1 - Ease.at(t, 2.6, OVER))
		end,
	},
	draw = function(d: D, t: number, c: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		-- it breathes in
		local breath = Steps.span(t, 0.08, 0.3, 1.1, 1.4)
		if breath > 0 then
			local heart = c.socket("Heart").Position
			for i = 1, if d.low then 12 else 34 do
				local x = (t * 1.5 + i * 0.139) % 1
				local a = i * 2.4 + x * 2
				local r = 15 * (1 - x) ^ 1.3 + 0.6
				local at = heart + Vector3.new(math.cos(a) * r, (i % 7 - 2) * 2.2 * (1 - x), math.sin(a) * r * 0.8)
				d:ball(Draw.along(at, heart - at + UP * 0.01), Vector3.new(0.16, 0.5 + 1.6 * x, 0.16), if i % 3 == 0 then SNOW else ICE, breath * math.min(1, x * 5))
			end
			d:light(heart, PALE, 40, 2.4 * breath)
		end
		-- the frost comes for them
		local open = Ease.smooth(Ease.at(t, 0.6, 1.25))
		local fade = 1 - Ease.at(t, 2.9, OVER)
		if open > 0 then
			local from = (f * CFrame.new(0, 0, BACK)).Position
			local lead = Vector3.new(from.X, mid.Y, from.Z):Lerp(mid, open)
			for i = 1, if d.low then 6 else 12 do
				local k = i / 12
				if k <= open then
					local at = Vector3.new(from.X, mid.Y + 0.5, from.Z):Lerp(mid + UP * 0.5, k) + f.RightVector * 5 * math.sin(i * 2.3)
					frost(d, at, 5, Ease.at(open, k, k + 0.2), fade, i, 5)
				end
			end
			frost(d, mid + UP * 0.55, 19, Ease.at(t, 1, 1.5), fade, 0.3, 12)
			d:emit("mist", CFrame.new(lead + UP), Vector3.new(8, 0.6, 3), 1.2, if t < 1.3 then 1.2 else 0)
		end
		-- the wood
		for i, one in WOOD do
			if not (d.low and i % 2 == 0) then
				local foot = mid + f:VectorToWorldSpace(Vector3.new(one[1], 0, one[2]))
				local out = Vector3.new(foot.X - mid.X, 0, foot.Z - mid.Z).Unit
				local small = 0.16 * Ease.at(t, 1.1 + 0.02 * i, 1.3 + 0.02 * i)
				local grow = math.max(small, Ease.outCubic(Ease.at(t, HIT + 0.006 * one[4], HIT + 0.15 + 0.008 * one[4])))
				if t < CALL then
					local shake = 0.02 * math.sin(t * 60 + i) * Ease.at(t, HIT + 0.2, CALL)
					tree(d, foot, UP + out * (0.16 + shake) - out * (if i <= 6 then 0.3 else 0), one[3], grow, i, 1, 6)
				end
			end
		end
		local h = t - HIT
		if h >= 0 then
			local at = (f * CFrame.new(0, 0.4, BACK - 7)).Position
			for k = 0, 1 do
				S.wave(d, CFrame.new(mid + UP * (0.7 + 0.4 * k)), Ease.at(h, 0.05 * k, 0.45 + 0.1 * k), 3, 32 - 5 * k, 3 - k, SNOW, 1, if k == 0 then GLOW else DEEP)
			end
			S.wave(d, CFrame.new(at), Ease.at(h, 0, 0.4), 2, 20, 2, SNOW, 1, GLOW)
			burst(d, mid + UP, h, 26, 1.7, 25, 2)
			G.blow(d, c, mid + UP * 4, UP, h, 13, TONE, 2)
			if h < 0.12 then
				d:emit("mist", CFrame.new(mid + UP), Vector3.new(16, 1, 16), 2.6, 3)
			end
			d:light(mid + UP * 9, PALE, 70, 3 * (1 - Ease.at(h, 0, 0.6)))
		end
		-- the call
		local z = t - CALL
		if z >= 0 then
			local mouth = c.socket("Mouth").Position
			for k = 0, 3 do
				local x = Ease.at(z, 0.05 * k, 0.45 + 0.07 * k)
				d:ring(Draw.along(mouth, f.LookVector - UP * 0.25) * CFrame.new(0, 26 * x, 0), 1.4 + 15 * Ease.outQuad(x), 1.5 * (1 - x), if k % 2 == 0 then SNOW else GLOW, 1 - x)
			end
			for i, one in WOOD do
				if not (d.low and i % 2 == 0) then
					local foot = mid + f:VectorToWorldSpace(Vector3.new(one[1], 0, one[2]))
					for k = 1, 3 do
						burst(d, foot + UP * one[3] * (0.24 * k), z - 0.012 * i, 4, 2.1, 15, i * 3 + k)
					end
				end
			end
			S.star(d, c, mid + UP * 9, 26 * Ease.outQuint(Ease.at(z, 0, 0.18)), SNOW, 0.9 * (1 - Ease.at(z, 0.05, 0.32)), 0.2, 6, 0.06)
			for k = 0, 1 do
				S.wave(d, CFrame.new(mid + UP * (0.9 + k)), Ease.at(z, 0.06 * k, 0.55 + 0.1 * k), 4, 36 - 6 * k, 3.4 - k, SNOW, 1, GLOW)
			end
			if z < 0.12 then
				d:emit("mist", CFrame.new(mid + UP * 5), Vector3.new(18, 8, 18), 3, 3)
			end
			d:light(mid + UP * 10, SNOW, 70, 3.2 * (1 - Ease.at(z, 0, 0.6)))
		end
		d:motes(CFrame.new(mid + UP * 14) * CFrame.Angles(math.pi, 0, 0), t, { n = if d.low then 12 else 34, radius = 26, height = 20, color = SNOW, size = 0.34, period = 2.2, alpha = Ease.at(t, 0.2, 0.8) })
	end,
	stay = 6,
	-- it goes on snowing for a while. Stumps, and a white floor
	after = function(d: D, t: number, c: any, depth: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		local long = if depth then depth.after else 6
		local on = Ease.at(t, 0.2, 0.7) * (1 - Ease.at(t, long - 1.2, long))
		for i = 1, if d.low then 4 else 8 do
			local a = i / 8 * 6.283
			d:disc(CFrame.new(mid + Vector3.new(math.cos(a), 0, math.sin(a)) * 7.6 + UP * (0.03 + 0.004 * i)), 6.4 * (0.8 + 0.3 * Ease.rand(i * 3.3)) * on, hex("BCD8E6"), 0.95)
		end
		d:disc(CFrame.new(mid + UP * 0.07), 9.6 * on, hex("D4E8F1"), 0.95)
		frost(d, mid + UP * 0.12, 15, Ease.at(t, 0.1, 0.5), on, 0.3, 10)
		if t > OVER - HIT then
			for i, one in WOOD do
				if i % 2 == 1 and not (d.low and i > 8) then
					tree(d, mid + f:VectorToWorldSpace(Vector3.new(one[1], 0, one[2])), UP + Vector3.new(math.cos(i), 0, math.sin(i)) * 0.3, 3.4 * on, 1, i, on, 2)
				end
			end
		end
		d:motes(CFrame.new(mid + UP * 9) * CFrame.Angles(math.pi, 0, 0), t, { n = 20, radius = 16, height = 10, color = SNOW, size = 0.24, period = 2.6, alpha = on })
	end,
	cues = {
		{ 0.06, "sound", "hollowstag.breath" }, { 0.3, "vignette", 0.5, "2F6FA8" }, { 1.0, "sound", "hollowstag.growl" }, { 1.5, "sound", "hollowstag.cry" },
		{ "hit", "sound", "hollowstag.winter" }, { "hit", "impact", 0.06 }, { "hit", "stop", 0.08 }, { "hit", "shake", 0.9 }, { "hit", "split", 0.8 }, { "hit", "haze", 0.4 },
		{ CALL, "sound", "hollowstag.roar" }, { CALL, "impact", 0.05 }, { CALL, "shake", 0.9 }, { CALL, "split", 0.8 }, { CALL, "haze", 0.4 },
	},
}

-- ───── wild ─────
Hollowstag["hollowstag.wild1"] = {
	length = function(c: any): number
		return c.hit + 1
	end,
	draw = function(d: D, t: number, c: any)
		local h = t - c.hit
		if h >= 0 then
			local at = (c.root * CFrame.new(0, 3, -4.4)).Position
			local dir = c.root.LookVector
			G.blow(d, c, at, dir, h, 6.4, TONE, 2)
			burst(d, at, h, 16, 1, 15, 2)
			for k, side in { 1, -1 } do
				tree(d, at - dir * 1.4 + c.root.RightVector * side * 0.7 - UP * 1.4, dir * 1.1 + UP * 0.75 + c.root.RightVector * side * 0.55, 8, Ease.outCubic(Ease.at(h, 0, 0.14)), k, 1 - Ease.at(h, 0.5, 0.85), 6)
			end
		end
	end,
	cues = { { 0.05, "sound", "hollowstag.gallop" }, { "hit", "sound", "hollowstag.antler" }, { "hit", "shake", 0.45 } },
}
Hollowstag["hollowstag.wild2"] = { length = herdEnd, draw = herd, cues = { { 0.08, "sound", "hollowstag.breath" }, { "hit", "sound", "hollowstag.ghosts" }, { "hit", "shake", 0.6 } } }
Hollowstag["hollowstag.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.5
	end,
	draw = function(d: D, t: number, c: any)
		local at = S.ground(c, S.hit(c, 1).at, 0).Position
		local r = c.attack.radius or 14
		local h = t - c.hit
		frost(d, at + UP * 0.08, r, Ease.at(t, 0.1, c.hit), 1 - Ease.at(h, 1, 1.5), 0.4, 10)
		if h >= 0 then
			for i = 1, if d.low then 6 else 12 do
				local a, far = i * 2.4, r * (0.3 + 0.6 * Ease.rand(i * 1.9))
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				tree(d, at + out * far, UP + out * 0.2, 7 + 4 * Ease.rand(i), Ease.outCubic(Ease.at(h, 0.01 * i, 0.16 + 0.01 * i)) * (1 - Ease.at(h, 0.95, 1.4)), i, 1, 5)
			end
			G.blow(d, c, at + UP * 2, UP, h, r * 0.8, TONE, 4)
			burst(d, at + UP, h, 22, 1.4, 20, 4)
		end
	end,
	cues = { { 0.1, "sound", "hollowstag.breath" }, { "hit", "sound", "hollowstag.winter" }, { "hit", "shake", 0.7 }, { "hit", "split", 0.4 } },
}

return Hollowstag
