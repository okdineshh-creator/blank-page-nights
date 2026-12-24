--!strict
-- Cairnhorn's attacks: Gatebreaker, Raise the Stones and The Old Circle, and the three it uses as a wild beast.
-- It does not throw anything. It wakes up what is already lying under the floor.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local G = require(script.Parent.Grimfx)
local Ease, Draw = Kit.Ease, Kit.Draw
type D = Kit.Draw

local hex = Color3.fromHex
local HOT, PALE, MOSS, GLOW, DEEP, STONE, DUST = hex("F8FFE0"), hex("E3F29A"), hex("9CBF3B"), hex("C6E85A"), hex("4A4420"), hex("4B4D55"), hex("8E8A78")
local TONE: G.Blow = { hot = HOT, light = PALE, main = MOSS, deep = DEEP, points = 6 }
local UP = Vector3.new(0, 1, 0)

local Cairnhorn = {}
Cairnhorn["cairnhorn.fight"] = { move = G.prowl({ beat = 1.5, near = 9, far = 15, bank = 7, wide = 62 }), clip = "walk" }

-- ───── Gatebreaker ─────
local function charge(t: number, c: any): CFrame?
	return if t < c.hit + 0.5 then G.dash(math.min(t, c.hit), c, 5.4, 0, 0) else nil
end
-- the furrow behind a charge: slabs that stand up left and right of the way it came
local function furrow(d: D, c: any, from: Vector3, to: Vector3, x: number, gone: number, wide: number, seed: number)
	local way = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	if way.Magnitude < 1 or gone >= 1 then
		return
	end
	local dir = way.Unit
	local across = Vector3.new(-dir.Z, 0, dir.X)
	local n = math.clamp(math.floor(way.Magnitude / 2.2), 2, if d.low then 6 else 12)
	for i = 1, n do
		local k = (i - 0.5) / n
		local out = Ease.outCubic(math.clamp((x - k) * 7, 0, 1)) * (1 - Ease.at(gone, 0.3 + 0.4 * k, 0.6 + 0.4 * k))
		if out > 0.02 then
			for _, side in { 1, -1 } do
				local seedy = Ease.rand(i * 3.3 + side + seed)
				S.slab(d, S.ground(c, from + way * k + across * side * wide * (0.8 + 0.4 * seedy), 0).Position, across * side + dir * 0.5, 1.5 + seedy, 1.6 + 1.4 * seedy, out, STONE, if i % 3 == 0 then MOSS else DUST, 1, i + side)
			end
		end
	end
end
Cairnhorn["cairnhorn.basic"] = {
	length = function(c: any): number
		return c.hit + 0.9
	end,
	move = charge,
	draw = function(d: D, t: number, c: any)
		local from: Vector3 = c.home.Position
		local cf = charge(math.min(t, c.hit), c) or c.root
		local x = Ease.at(t, 0, c.hit)
		furrow(d, c, from, cf.Position, x * 1.05, Ease.at(t, c.hit + 0.1, c.hit + 0.85), 2.3, c.seed or 1)
		if t < c.hit and t > 0.05 then
			local k = math.floor(t * 12)
			if (t * 12 - k) < 0.4 then
				d:emit("dust", CFrame.new(cf.Position + UP * 0.2), Vector3.new(2.4, 0.2, 2.4), 0.8, 0.8)
			end
			-- the brow pushes the air in front of it
			local front = (cf * CFrame.new(0, 3.2, -4.6)).Position
			S.rush(d, c, front, x, 2, 4.6, 8, PALE, 0.7 * x, 4)
		end
		local h = t - c.hit
		if h >= 0 then
			local dir = cf.LookVector
			local at = (cf * CFrame.new(0, 3, -4.8)).Position
			G.blow(d, c, at, dir, h, 7.4, TONE, c.seed or 1)
			G.rubble(d, at, h, 12, 1.1, 17, 1, GLOW)
			S.cracks(d, S.ground(c, at, 0.05).Position, 6.5, 8, math.min(1, h * 9), DEEP, GLOW, 1 - Ease.at(h, 0.35, 0.85), c.seed or 1)
			local x2 = Ease.at(h, 0, 0.3)
			d:ring(Draw.along(at + dir * 2 * x2, dir), 1.4 + 4.4 * Ease.outCubic(x2), 1.1 * (1 - x2), HOT, 1 - x2)
		end
	end,
	cues = { { 0.05, "sound", "cairnhorn.charge" }, { "hit", "sound", "cairnhorn.ram" }, { "hit", "shake", 0.45 }, { "hit", "split", 0.35 }, { "hit", "burst" }, { "hit", "haze", 0.2 } },
}

-- ───── Raise the Stones ─────
-- rows of standing stones shoot out of the floor, each one bigger, all the way through the enemies
local function rows(d: D, t: number, c: any, range: number, wide: number, n: number)
	local from = c.root.Position
	local dir = Steps.toward(c, c.to)
	local across = Vector3.new(-dir.Z, 0, dir.X)
	local h = t - c.hit
	if h < 0 then
		-- the floor knows it is coming: a line of light runs ahead, and small stones start to float
		local x = Ease.at(t, 0.1, c.hit)
		for i = 1, if d.low then 4 else 8 do
			local k = i / 8
			local own = Ease.at(x, k * 0.6, k * 0.6 + 0.3)
			d:box(S.ground(c, from + dir * (3 + range * 0.92 * k), 0.06), Vector3.new(wide * 0.5 * own, 0.06, 0.24), GLOW, own)
			d:box(CFrame.new(from + dir * (3 + range * 0.9 * k) + across * wide * 0.4 * (if i % 2 == 0 then 1 else -1) + UP * 1.6 * own) * CFrame.Angles(t * 2, i, t), Vector3.new(0.5, 0.4, 0.5), STONE, own, "slate")
		end
		return
	end
	local face = CFrame.lookAt(Vector3.zero, dir)
	for i = 1, n do
		local k = (i - 0.4) / n
		local at = h - 0.055 * i
		if at > 0 then
			local out = Ease.outCubic(math.min(1, at * 7)) + 0.12 * Ease.bump(Ease.at(at, 0.08, 0.3))
			local down = Ease.inCubic(Ease.at(h, 0.95 + 0.03 * i, 1.35 + 0.03 * i))
			local tall = 3.4 + 5.4 * k
			for _, side in (if i % 2 == 0 then { 0.52, -0.6 } else { 0.05 }) do
				local spot = S.ground(c, from + dir * (3.4 + range * 0.95 * k) + across * side * wide, 0).Position
				local lean = face.Rotation * CFrame.Angles(math.rad(-9 - 8 * Ease.rand(i + side)), math.rad(20 * side), math.rad(-12 * side))
				G.stone(d, CFrame.new(spot) * lean, 2 + 1.3 * k, tall * (1 + 0.2 * Ease.rand(i * 2 + side)), out * (1 - down), 1 - Ease.at(h, 0.5, 1.1), GLOW, i + math.floor(side * 3))
				if at < 0.1 then
					d:emit("dust", CFrame.new(spot + UP * 0.3), Vector3.new(2, 0.3, 2), 1, 1.4)
				end
				if at < 0.5 then
					S.wave(d, CFrame.new(spot + UP * 0.12), Ease.at(at, 0, 0.3), 0.8, 4.2, 0.8, PALE, 0.9, DEEP)
				end
			end
			if i % 2 == 0 then
				G.rubble(d, from + dir * (3.4 + range * 0.95 * k), at, 6, 0.8, 13 + 5 * k, i, GLOW)
			end
			if at < 0.4 then
				d:light(from + dir * (3.4 + range * 0.95 * k) + UP * 3, GLOW, 18, 2 * (1 - at / 0.4))
			end
		end
	end
end
local function rowsEnd(c: any): number
	return c.hit + 1.7
end
Cairnhorn["cairnhorn.special"] = {
	length = rowsEnd,
	draw = function(d: D, t: number, c: any)
		rows(d, t, c, c.attack.range or 26, c.attack.radius or 6, 8)
	end,
	cues = { { 0.1, "sound", "cairnhorn.growl" }, { "hit", "sound", "cairnhorn.stones" }, { "hit", "shake", 0.6 }, { "hit", "split", 0.4 }, { "hit", "haze", 0.3 } },
}

-- ───── The Old Circle ─────
-- 0.70 the first blow: nine stones as tall as houses stand up around the enemies. 1.42 they lean in. 1.60 the second blow shuts them.
local FIRST, HIT, OVER = 0.7, 1.6, 2.8
local BIG, BACK, RING = 2.5, 24, 15
local NINE = 9
local function circle(d: D, c: any, t: number)
	local f = Steps.stage(c)
	local n = NINE
	for i = 1, n do
		local own = t - FIRST - 0.05 * ((i * 2) % n)
		if own > 0 then
			local a = (i - 0.5) / n * 2 * math.pi
			local out = Ease.outCubic(math.min(1, own * 5.5))
			local over = 1.1 * Ease.bump(Ease.at(own, 0.1, 0.34))
			local shut = Ease.inCubic(Ease.at(t, HIT - 0.2, HIT))
			local open = Ease.outCubic(Ease.at(t, HIT + 0.24, HIT + 0.75))
			local tall = 11.5 + 4 * Ease.rand(i * 3.1)
			-- closed, they stand like the fingers of one fist
			local far = RING - (RING - 5.2) * shut + (RING - 5.2) * open
			local lean = 34 * shut * (1 - open) - 7 * open
			local foot = f * CFrame.Angles(0, a, 0) * CFrame.new(0, over, far) * CFrame.Angles(math.rad(-lean), 0, 0)
			local lit = Ease.at(t, FIRST + 0.2 + 0.05 * i, FIRST + 0.3 + 0.05 * i)
			G.stone(d, foot, 4.6, tall, out, lit * (0.8 + 0.2 * math.sin(t * 30 + i)), if t > HIT - 0.24 and t < HIT + 0.2 then HOT else GLOW, i * 2)
			if own < 0.12 then
				local spot = (f * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.3, RING)).Position
				d:emit("dust", CFrame.new(spot), Vector3.new(4, 0.4, 4), 2, 3)
			end
			if own < 0.7 and i % 2 == 1 then
				G.rubble(d, (f * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, RING)).Position, own, 6, 1.4, 16, i, GLOW)
			end
		end
	end
end
local function grove(d: D, t: number, c: any)
	local place = c.realm
	if not place then
		return
	end
	local Realm = Kit.Realm
	Realm.round(d, place, 164, 34, 13, PALE, 1)
	Realm.round(d, place, 164, 34, 11, HOT, 1, 0.6)
	for i = 1, if d.low then 8 else 15 do
		local seed = Ease.rand(i * 4.7)
		local high = (15 + 20 * seed) * place.sky
		local cf = Realm.edge(place, i * 24 + 9 * seed, high * 0.5 - 2, 5 + 6 * Ease.rand(i * 1.9)) * CFrame.Angles(0, 0, math.rad(10 * (seed - 0.5)))
		d:box(cf, Vector3.new(7 + 4 * seed, high, 4), hex(if i % 2 == 0 then "3B403C" else "4A4F49"), 1, "slate")
		if i % 2 == 1 and place.sky > 0.6 then
			G.letter(d, cf * CFrame.new(0, high * 0.16, -2.1), i, 6, MOSS, 0.9 * Ease.at(t, 0.3 + 0.05 * i, 0.6 + 0.05 * i), 0.2)
		end
	end
end
Cairnhorn["cairnhorn.ultimate"] = {
	hit = HIT,
	length = OVER,
	blows = { 0 },
	scene = {
		-- nine stones stand up in a ring, a line of light runs through them, and inside it is dark
		page = function(d: D, cf: CFrame, x: number, out: number, t: number)
			for i = 1, 9 do
				local a, own = i / 9 * 6.283, Ease.back(Ease.at(x, i * 0.06, i * 0.06 + 0.3))
				if own > 0.05 then
					local at = cf * CFrame.new(-math.sin(a) * 0.84, math.cos(a) * 0.84, -0.07) * CFrame.Angles(0, 0, a)
					d:box(at, Vector3.new(0.4, 0.6 * own, 0.08), Color3.fromHex(if i % 2 == 0 then "8C9084" else "767A70"), 1, "smooth")
					d:box(at * CFrame.new(0.07, 0.02, -0.03), Vector3.new(0.12, 0.6 * own, 0.05), Color3.fromHex("A9AD9E"), 1, "smooth")
					G.letter(d, at * CFrame.new(0, 0, -0.07), i, 0.36 * own, GLOW, 1, 0.03)
				end
			end
			local ring = cf * CFrame.new(0, 0, -0.1) * CFrame.Angles(math.rad(90), 0, 0)
			d:ring(ring, 0.46 + 0.5 * out, 0.05, PALE, 1, 360 * Ease.at(x, 0.35, 0.85))
			G.spot(d, cf, 0, 0, 1.0 * out, 1.0 * out, Color3.fromHex("090D0E"), 1, 0.12, 0, "smooth")
		end,
		realm = { sky = { "7E6E3E", "3E442C", "18211C", "070B0B" }, floor = { "1C1F1C", "2A2F28", "3A4232" }, rim = "C6E85A", things = grove },
		beast = function(t: number, c: any): (CFrame, number)
			local rise = Ease.outCubic(Ease.at(t, 0, 0.3))
			local gone = Ease.inCubic(Ease.at(t, 2.4, OVER))
			return Steps.stage(c) * CFrame.new(0, -16 * (1 - rise) - 20 * gone, BACK), BIG
		end,
		camera = function(t: number, c: any): (Vector3, Vector3, number, number?)
			local f = Steps.stage(c)
			local function at(x: number, y: number, z: number): Vector3
				return (f * CFrame.new(x, y, z)).Position
			end
			if t < FIRST + 0.06 then
				-- low between the enemies: it stands up until it blocks the moon, and the hooves come down at us
				local x = Ease.smooth(Ease.at(t, 0, FIRST))
				return at(6 - 2 * x, 2.2 + 0.6 * x, 8 - 1.5 * x), at(0, 8 + 6 * x, BACK - 1), 70 - 4 * x, math.rad(-3 * x)
			elseif t < 1.18 then
				-- from above: stone after stone, all the way round
				local x = Ease.outQuad(Ease.at(t, FIRST, 1.18))
				return at(27 - 7 * x, 27 + 3 * x, -21 - 5 * x), at(0, 3, 3), 66, math.rad(4 - 4 * x)
			elseif t < HIT - 0.02 then
				-- from inside the ring. The letters burn, and behind them it goes up a second time
				local x = Ease.at(t, 1.18, HIT)
				return at(-3 + 1.5 * x, 1.8, -7 + 1.4 * x), at(1, 11 + 2 * x, BACK), 74 - 4 * x, math.rad(5 * x)
			end
			local x = Ease.outCubic(Ease.at(t, HIT, OVER))
			return at(-31 - 6 * x, 11 + 9 * x, -19 - 6 * x), at(1, 9 - 2 * x, 5), 70, math.rad(-2 + 2 * x)
		end,
		dim = function(t: number): number
			return 0.18 * Ease.at(t, 0, 0.3) * (1 - Ease.at(t, 2.3, OVER))
		end,
		tint = function(t: number): (Color3, number)
			return MOSS, 0.1 * Ease.at(t, 0.6, 1.4) * (1 - Ease.at(t, 2.2, OVER))
		end,
	},
	draw = function(d: D, t: number, c: any)
		local f = Steps.stage(c)
		local mid = f.Position
		circle(d, c, t)
		-- both blows of the hooves
		for _, b in { FIRST, HIT } do
			local h = t - b
			if h >= 0 and h < 0.9 then
				local at = (f * CFrame.new(0, 0.3, BACK - 9)).Position
				S.wave(d, CFrame.new(at), Ease.at(h, 0, 0.5), 3, 32, 3.4, PALE, 1, DEEP)
				S.wave(d, CFrame.new(at + UP * 0.2), Ease.at(h, 0.08, 0.62), 2, 26, 1.4, HOT, 0.9, MOSS)
				G.rubble(d, at, h, 14, 1.8, 24, b * 9, GLOW)
				if h < 0.12 then
					d:emit("roll", CFrame.new(at), Vector3.new(9, 0.5, 9), 2.2, 2.4)
				end
				d:light(at + UP * 5, PALE, 60, 2.4 * (1 - Ease.at(h, 0, 0.5)))
			end
		end
		-- a circle is drawn from stone to stone
		local draw = Ease.at(t, FIRST + 0.25, FIRST + 0.72)
		if draw > 0 and t < HIT + 0.6 then
			local fade = 1 - Ease.at(t, HIT + 0.1, HIT + 0.6)
			d:ring(f * CFrame.new(0, 0.2, 0) * CFrame.Angles(0, math.rad(180 * draw), 0), RING, 0.7, GLOW, fade, 360 * draw)
			d:ring(f * CFrame.new(0, 0.22, 0), RING * 0.62, 0.36, MOSS, fade * Ease.at(draw, 0.5, 1))
			for i = 1, NINE do
				local a = (i - 0.5) / NINE * 360
				G.letter(d, f * CFrame.Angles(0, math.rad(a), 0) * CFrame.new(0, 0.24, RING * 0.8) * CFrame.Angles(math.rad(90), 0, 0), i * 2, 3.2, PALE, fade * Ease.at(draw, i / 12, i / 12 + 0.2), 0.12)
			end
		end
		local h = t - HIT
		if h > -0.2 and h < 0 then
			S.rush(d, c, mid + UP * 5, (h + 0.2) / 0.2, 24, 3, 22, PALE, 1, 5)
		end
		if h >= 0 then
			-- light bursts out of every gap and straight up through the top of the fist
			local x = Ease.at(h, 0, 0.95)
			local thin = 1 - Ease.at(h, 0.3, 0.95)
			local high = 70 * Ease.outCubic(math.min(1, h * 6))
			for k, one in { { 5.6, MOSS }, { 4, GLOW }, { 2.2, HOT } } do
				d:post(CFrame.new(mid + UP * high * 0.5), (one[1] :: number) * thin * (1 + 0.05 * math.sin(t * 60 + k)), high, one[2] :: Color3, 0.95 * thin)
			end
			for i = 1, NINE do
				local a = i / NINE * 2 * math.pi
				local dir = (f * CFrame.Angles(0, a, 0)):VectorToWorldSpace(Vector3.new(0, 0.34, 1)).Unit
				d:beam(mid + UP * 3 + dir * 4, mid + UP * 3 + dir * (8 + 26 * Ease.outCubic(Ease.at(h, 0, 0.3))), 0.8 * thin * thin, if i % 2 == 0 then PALE else GLOW, 0.8 * thin)
			end
			for k = 0, 2 do
				S.wave(d, CFrame.new(mid + UP * (0.4 + k)), Ease.at(h, 0.07 * k, 0.6 + 0.1 * k), 4, 34 - 4 * k, 3.4 - k, if k == 0 then HOT else PALE, 1, if k == 0 then MOSS else DEEP)
			end
			G.rubble(d, mid + UP * 6, h, 26, 2.2, 30, 7, MOSS)
			G.rubble(d, mid, h - 0.06, 18, 1.2, 30, 3, MOSS)
			if h < 0.14 then
				d:emit("roll", CFrame.new(mid + UP * 0.4), Vector3.new(12, 0.6, 12), 3, 3)
				d:emit("dust", CFrame.new(mid + UP * 4), Vector3.new(8, 6, 8), 2.6, 3)
			end
			d:light(mid + UP * 8, PALE, 70, 3.4 * (1 - x))
		end
	end,
	stay = 5,
	-- the ring stays. Moss light in the cracks, letters that go out one by one, and then the stones go back to sleep
	after = function(d: D, t: number, c: any, depth: any)
		local f = Steps.stage(c)
		local long = if depth then depth.after else 5
		local on = Ease.outCubic(Ease.at(t, 0.1, 0.5)) * (1 - Ease.at(t, long - 0.8, long))
		S.cracks(d, f.Position + UP * 0.05, 15, if d.low then 8 else 14, math.min(1, t * 5), DEEP, GLOW, on, 6)
		if t > OVER - HIT then
			for i = 1, NINE do
				local a = (i - 0.5) / NINE * 2 * math.pi
				local sink = Ease.inCubic(Ease.at(t, long - 1.5 + 0.07 * i, long - 0.5 + 0.05 * i))
				G.stone(d, f * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, 15) * CFrame.Angles(math.rad(7), 0, 0), 2.6, 6 + 2 * Ease.rand(i * 3.1), 1 - sink, 1 - Ease.at(t, 1.6 + 0.22 * i, 2.1 + 0.22 * i), GLOW, i * 2)
			end
		end
		d:motes(CFrame.new(f.Position), t, { n = 14, radius = 15, height = 8, color = GLOW, size = 0.22, period = 2.6, alpha = on })
	end,
	cues = {
		{ 0.04, "sound", "cairnhorn.growl" }, { 0.1, "shake", 0.2 }, { FIRST, "sound", "cairnhorn.stones" }, { FIRST, "shake", 0.7 }, { FIRST, "haze", 0.4 }, { FIRST, "stop", 0.04 },
		{ 1.2, "sound", "cairnhorn.cry" }, { "hit", "sound", "cairnhorn.quake" }, { "hit", "impact", 0.06 }, { "hit", "stop", 0.07 }, { "hit", "shake", 1 }, { "hit", "split", 0.8 }, { "hit", "haze", 0.5 },
	},
}

-- ───── wild ─────
Cairnhorn["cairnhorn.wild1"] = {
	length = function(c: any): number
		return c.hit + 1
	end,
	draw = function(d: D, t: number, c: any)
		local from: Vector3 = (c.home or c.root).Position
		furrow(d, c, from, c.root.Position, Ease.at(t, 0, c.hit), Ease.at(t, c.hit + 0.15, c.hit + 0.95), 2.6, 3)
		if t > c.hit then
			local at = (c.root * CFrame.new(0, 2.6, -4)).Position
			G.blow(d, c, at, c.root.LookVector, t - c.hit, 7, TONE, 2)
			G.rubble(d, at, t - c.hit, 9, 1, 15, 2, GLOW)
		end
	end,
	cues = { { 0.05, "sound", "cairnhorn.charge" }, { "hit", "sound", "cairnhorn.ram" }, { "hit", "shake", 0.5 } },
}
Cairnhorn["cairnhorn.wild2"] = {
	length = rowsEnd,
	draw = function(d: D, t: number, c: any)
		rows(d, t, c, c.attack.range or 24, c.attack.radius or 5, 7)
	end,
	cues = { { 0.1, "sound", "cairnhorn.growl" }, { "hit", "sound", "cairnhorn.stones" }, { "hit", "shake", 0.6 } },
}
Cairnhorn["cairnhorn.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.6
	end,
	draw = function(d: D, t: number, c: any)
		local at: Vector3 = S.hit(c, 1).at
		local r = c.attack.radius or 10
		local h = t - c.hit
		if h < 0 then
			local x = Ease.at(t, 0, c.hit)
			S.cracks(d, S.ground(c, at, 0.05).Position, r, 9, x, DEEP, MOSS, x, 4)
			d:motes(CFrame.new(at), t, { n = 10, radius = r * 0.8, height = 3, color = GLOW, size = 0.24, period = 0.8, alpha = x })
			return
		end
		for i = 1, 8 do
			local a = i / 8 * 2 * math.pi
			local own = h - 0.02 * i
			G.stone(d, CFrame.new(S.ground(c, at, 0).Position) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, r * 0.72) * CFrame.Angles(math.rad(12), 0, 0), 2.6, 7, Ease.outCubic(math.clamp(own * 7, 0, 1)) * (1 - Ease.inCubic(Ease.at(h, 0.9, 1.5))), 1 - Ease.at(h, 0.5, 1.1), GLOW, i * 3)
		end
		G.blow(d, c, at + UP * 2, UP, h, r * 0.9, TONE, 5)
		G.rubble(d, at, h, 14, 1.2, 19, 5, GLOW)
	end,
	cues = { { 0.1, "sound", "cairnhorn.growl" }, { "hit", "sound", "cairnhorn.quake" }, { "hit", "shake", 0.8 }, { "hit", "split", 0.4 } },
}

return Cairnhorn
