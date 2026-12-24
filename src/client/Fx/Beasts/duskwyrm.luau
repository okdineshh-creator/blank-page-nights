--!strict
-- Duskwyrm's attacks: Dusk Breath, Falling Night and The First Night, and the three it uses as a wild beast.
-- It never burns anything. Where it breathes, the day is over.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local G = require(script.Parent.Grimfx)
local Ease, Draw, Blaze = Kit.Ease, Kit.Draw, Kit.Blaze
type D = Kit.Draw

local hex = Color3.fromHex
local WHITE, LIGHT, GOLD, EMBER = hex("FFF9E6"), hex("FFE7A6"), hex("FFC24A"), hex("E8862E")
local PALE, VIOLET, DEEP, INK, NIGHT = hex("D9CCFF"), hex("8E75FF"), hex("3B2498"), hex("0B0816"), hex("171030")
local DUSK: any = {
	edge = { hex("5A3CC0"), hex("2E1C78"), hex("140C3A"), hex("080614") },
	body = { hex("EBDCFF"), hex("9A7BFF"), hex("5430C8"), hex("1E1060") },
	heart = { hex("FFF6DC"), hex("FFD27A"), hex("B98CFF") },
	pour = { hex("FFF0C0"), hex("C9A8FF"), hex("7A58F0"), hex("3A2498"), hex("120A34") },
	core = { hex("FFF6DC"), hex("FFC24A"), hex("8E75FF"), hex("2E1C78"), hex("0B0816") },
	glow = hex("8E75FF"),
	vein = { hex("1E1060"), hex("6A48E0"), hex("FFC24A"), hex("FFF4D0") },
}
local TONE: G.Blow = { hot = WHITE, light = LIGHT, main = GOLD, deep = DEEP, points = 7, dust = false }
local UP = Vector3.new(0, 1, 0)

-- a black sun with a burning rim, seen from the camera's side
local function sun(d: D, c: any, at: Vector3, r: number, alpha: number, t: number, rays: number)
	if alpha <= 0.02 or r <= 0.05 then
		return
	end
	local to = (S.eye(d, c).Position - at).Unit
	local face = CFrame.lookAt(at, at + to)
	d:ball(at - to * r * 0.3, Vector3.one * r * 2.34, EMBER, alpha * 0.6)
	d:ball(at - to * r * 0.12, Vector3.one * r * 2.14, GOLD, alpha)
	d:ball(at + to * r * 0.06, Vector3.one * r * 2, INK, math.min(1, alpha * 1.2), "smooth")
	local n = if d.low then math.ceil(rays / 2) else rays
	for i = 1, n do
		local a = i / n * 2 * math.pi + 0.14 * t
		local long = r * (0.3 + 0.5 * Ease.rand(i * 1.7) + 0.2 * math.sin(t * 5 + i * 2.1))
		d:ball(face * CFrame.Angles(0, 0, a) * CFrame.new(0, r * 1.02 + long * 0.45, r * 0.1), Vector3.new(r * 0.12, long * 1.3, r * 0.08), if i % 3 == 0 then WHITE else GOLD, alpha)
	end
end
-- a pool of night with its own stars in it
local function pool(d: D, at: Vector3, r: number, on: number, seed: number, t: number, many: number?)
	if on <= 0.02 then
		return
	end
	local n = if d.low then 4 else 8
	for i = 1, n do
		local a = i / n * 6.283 + seed
		d:disc(CFrame.new(at + Vector3.new(math.cos(a), 0, math.sin(a)) * r * 0.42 * on + UP * 0.004 * i), r * (0.5 + 0.12 * Ease.rand(i * 3.1 + seed)) * on, if i % 2 == 0 then INK else NIGHT, 0.94 * math.min(1, on * 1.5))
	end
	local m = if d.low then 6 else (many or 14)
	for i = 1, m do
		local a, k = i * 2.4 + seed, r * 0.86 * math.sqrt(i / m) * on
		local shine = 0.5 + 0.5 * math.sin(t * 3 + i * 1.9)
		local size = (0.1 + 0.022 * r) * (0.6 + 0.7 * shine)
		d:ball(CFrame.new(at + Vector3.new(math.cos(a) * k, 0.06, math.sin(a) * k)), Vector3.new(size, 0.08, size), if i % 4 == 0 then PALE else GOLD, on)
	end
end
-- what it breathes: violet outside, gold inside, ink at the edges. x 0 to 1: how far it has come. on: how strong it still is
local function breath(d: D, from: Vector3, to: Vector3, wide: number, x: number, on: number, t: number, seed: number)
	if on <= 0.03 or x <= 0.02 then
		return
	end
	local way = (to - from)
	local dir = way.Unit
	local long = way.Magnitude * x
	local side = dir:Cross(UP)
	side = if side.Magnitude < 0.1 then Vector3.new(1, 0, 0) else side.Unit
	local other = dir:Cross(side).Unit
	local n = if d.low then 9 else 20
	for i = 1, n do
		local k = ((i - 0.5) / n + t * 2.6) % 1
		local r = wide * (0.16 + 0.84 * k) * on
		local a = i * 2.4 + t * 9
		local at = from + dir * long * k + (side * math.cos(a) + other * math.sin(a)) * r * 0.46
		d:ball(Draw.along(at, dir), Vector3.new(r * 0.8, math.max(2, long * 0.2), r * 0.8), if i % 3 == 0 then DEEP elseif i % 3 == 1 then VIOLET else INK, 0.92)
	end
	for i = 1, if d.low then 4 else 8 do
		local k = ((i - 0.5) / 8 + t * 3.4) % 1
		d:ball(Draw.along(from + dir * long * k, dir), Vector3.new(wide * (0.14 + 0.3 * k) * on, long * 0.26, wide * (0.14 + 0.3 * k) * on), if i % 2 == 0 then WHITE else GOLD, 1)
	end
	for i = 1, if d.low then 3 else 8 do
		local a = i * 2.4 + seed
		local k = Ease.rand(i * 1.9 + seed) * 0.8 + 0.1
		G.flame(d, from + dir * long * k, wide * (1 + 1.1 * k) * on, (t * 2.4 + i * 0.3) % 1, t, i + seed, (dir * 1.6 + side * math.cos(a) + other * math.sin(a)) - UP * 0.6, DUSK)
	end
	d:light(from + dir * long * 0.7, VIOLET, 30 + wide * 5, 2.8 * on)
end

local Duskwyrm = {}
Duskwyrm["duskwyrm.fight"] = { move = G.prowl({ beat = 1.35, near = 12, far = 20, high = 2.2, bank = 18, wide = 100 }), clip = "run" }

-- ───── Dusk Breath ─────
local function dusk(d: D, t: number, c: any, at: Vector3, wide: number)
	local mouth = c.socket("Mouth").Position
	local h = t - c.hit
	if h < 0 then
		local x = Ease.at(t, 0.04, c.hit)
		for i = 1, if d.low then 4 else 9 do
			local k = (x * 2.2 + i * 0.11) % 1
			local a = i * 2.4 + t * 6
			local from = mouth + Vector3.new(math.cos(a), math.sin(a * 1.3), math.sin(a)) * 3.4 * (1 - k)
			d:ball(Draw.along(from, mouth - from + UP * 0.01), Vector3.new(0.14, 0.9, 0.14), if i % 2 == 0 then GOLD else VIOLET, x * k)
		end
		sun(d, c, mouth, 0.5 + 0.7 * x * x, x, t, 8)
		return
	end
	local on = 1 - Ease.at(h, 0.28, 0.5)
	breath(d, mouth, at, wide, Ease.outCubic(Ease.at(h, 0, 0.07)), on, t, c.seed or 1)
	local floor = S.ground(c, at, 0.09).Position
	pool(d, floor, wide * 1.35, Ease.outCubic(Ease.at(h, 0.02, 0.24)) * (1 - Ease.at(h, 0.8, 1.15)), c.seed or 1, t, 10)
	G.blow(d, c, at, (at - mouth).Unit, h, wide * 1.45, TONE, c.seed or 1)
	for i = 1, if d.low then 3 else 7 do
		local a = i / 7 * 6.283
		local x = Ease.at(h, 0.02 * i, 0.5 + 0.02 * i)
		if x > 0 and x < 1 then
			G.flame(d, floor + Vector3.new(math.cos(a), 0, math.sin(a)) * wide * 0.7, wide * 0.9, x, t, i, Vector3.new(math.cos(a), 0, math.sin(a)) * 0.4, DUSK)
		end
	end
end
Duskwyrm["duskwyrm.basic"] = {
	length = function(c: any): number
		return c.hit + 1.2
	end,
	draw = function(d: D, t: number, c: any)
		dusk(d, t, c, S.chest(c.target()), 4.4)
	end,
	cues = { { 0.05, "sound", "duskwyrm.growl" }, { "hit", "sound", "duskwyrm.breath" }, { "hit", "shake", 0.4 }, { "hit", "split", 0.4 }, { "hit", "burst" } },
}

-- ───── Falling Night ─────
local FALL = 0.34
local function rain(d: D, t: number, c: any)
	local r = c.attack.radius or 6
	-- it calls
	local call = Steps.span(t, 0.2, 0.5, c.hit + 0.2, c.hit + 0.5)
	if call > 0 then
		local mouth = c.socket("Mouth").Position
		for k = 0, 2 do
			local x = (t * 1.5 + k / 3) % 1
			d:ring(CFrame.new(mouth + UP * (2 + 20 * x)), 0.8 + 6 * x, 0.6 * (1 - x), if k == 1 then PALE else GOLD, call * (1 - x))
		end
		d:light(mouth, GOLD, 26, 2 * call)
	end
	for i = 1, c.attack.count or 1 do
		if not (d.low and i % 2 == 0 and i > 4) then
			local when, where = G.lands(c, i)
			local at = S.ground(c, where, 0.08).Position
			local h = t - when
			local from = at + UP * 46 + Vector3.new(9 * math.sin(i * 2), 0, 9 * math.cos(i * 2))
			if h > -FALL and h < 0 then
				local x = 1 + h / FALL
				local now = from:Lerp(at + UP * 1.4, x * x)
				local way = (at - from).Unit
				sun(d, c, now, 1.5, 1, t + i, 9)
				for k = 1, if d.low then 2 else 4 do
					d:ball(Draw.along(now - way * (2 + 3.4 * k), way), Vector3.new(2.2 - 0.42 * k, 6, 2.2 - 0.42 * k), if k % 2 == 0 then VIOLET else INK, 0.9 - 0.14 * k)
				end
				d:ball(Draw.along(now - way * 6, way), Vector3.new(0.5, 13, 0.5), GOLD, 1)
			end
			-- a shadow, where there will be more
			if h > -0.9 and h < 0 then
				d:ring(CFrame.new(at), r * (1 - 0.4 * Ease.at(h, -0.9, 0)), 0.24, GOLD, 0.8 * Ease.at(h, -0.9, -0.5))
			end
			if h >= 0 then
				G.blow(d, c, at + UP * 1.4, UP, h, r * 1.05, TONE, i)
				pool(d, at, r * 0.8, Ease.outCubic(Ease.at(h, 0, 0.14)) * (1 - Ease.at(h, 0.7, 1.1)), i, t, 9)
				-- what splashes is ink, with gold along the edge
				for k = 1, if d.low then 4 else 8 do
					local a = k / 8 * 6.283 + i
					local up = Ease.outCubic(Ease.at(h, 0, 0.13)) * (1 - Ease.at(h, 0.2, 0.5))
					local out = Vector3.new(math.cos(a), 0, math.sin(a))
					local lean = (UP * 1.5 + out).Unit
					local high = r * (0.7 + 0.4 * Ease.rand(k * 1.7 + i)) * up
					if high > 0.1 then
						d:ball(Draw.along(at + out * r * 0.36 + lean * high * 0.4, lean), Vector3.new(r * 0.15, high * 1.2, r * 0.15), INK, 1, "smooth")
						d:ball(Draw.along(at + out * r * 0.44 + lean * high * 0.42, lean), Vector3.new(r * 0.05, high * 1.16, r * 0.05), if k % 2 == 0 then GOLD else VIOLET, 1)
					end
				end
			end
		end
	end
end
Duskwyrm["duskwyrm.special"] = {
	length = function(c: any): number
		return S.last(c) + 1.2
	end,
	draw = rain,
	cues = { { 0.2, "sound", "duskwyrm.roar" }, { "each", "sound", "duskwyrm.dusk" }, { "each", "shake", 0.35 }, { "last", "split", 0.4 }, { "hit", "haze", 0.25 } },
}

-- ───── The First Night ─────
-- 0.0 the last of the sun. 0.9 the moon goes in front of it. 1.5 it is up there somewhere. 2.2 breath. 2.7 the sky closes like a hand. 3.4 the sun comes down.
local HIT, CLOSE, DOWN, OVER = 2.2, 2.7, 3.4, 4.2
local BIG = 1.7
-- how far behind the fight it can stand before it touches the painted sky, and how high it has to hang there instead
local function perch(c: any): (number, number)
	local place = c.realm
	if not place then
		return 24, 2
	end
	local f = Steps.stage(c)
	local p: Vector3, w: Vector3 = place.at:PointToObjectSpace(f.Position), place.at:VectorToObjectSpace(-f.LookVector)
	local b, k = p.X * w.X + p.Z * w.Z, p.X * p.X + p.Z * p.Z - 47 * 47
	local back = math.clamp(-b + math.sqrt(math.max(0, b * b - k)) - 17, 13, 24)
	return back, 2 + 0.45 * (24 - back)
end
-- the sun stands where the line from the camera through the wyrm meets the sky, wherever in the arena they fight
local function behind(place: any, c: any): (number, number)
	local f = Steps.stage(c)
	local back, rise = perch(c)
	local eye: Vector3 = place.at:PointToObjectSpace((f * CFrame.new(-1.6, 1.8, 5)).Position)
	local way = place.at:PointToObjectSpace((f * CFrame.new(-0.4, 12 + rise, back + 2)).Position) - eye
	local far = place.radius - 11
	local a, b, k = way.X * way.X + way.Z * way.Z, eye.X * way.X + eye.Z * way.Z, eye.X * eye.X + eye.Z * eye.Z - far * far
	local hit = eye + way * ((-b + math.sqrt(math.max(0, b * b - a * k))) / math.max(0.01, a))
	return math.deg(math.atan2(hit.X, -hit.Z)), math.clamp(hit.Y, 15, 34)
end
local function field(d: D, t: number, c: any)
	local place = c.realm
	if not place then
		return
	end
	local Realm = Kit.Realm
	local sky = place.sky
	local slide = Ease.smooth(Ease.at(t, 0.9, 1.42))
	local dir, high0 = behind(place, c)
	-- evening goes out from the edges
	d:wall(CFrame.new(place.at.Position), place.radius - 1.4, 62 * sky, NIGHT, 0.86 * Ease.at(t, 1.0, 1.5), 360, 0.3)
	if t < DOWN - 0.36 then
		Realm.round(d, place, dir, high0, 53, hex("7A1E12"), 0.7 - 0.2 * slide)
		Realm.round(d, place, dir, high0, 43, hex("9C2A10"), 1, 4.6)
		local many = if d.low then 5 else 11
		for k = 1, many do
			local wide = 43 - 35 * k / many
			local u = k / many
			local color = if u < 0.5 then hex("9C2A10"):Lerp(hex("E4601C"), u * 2) else hex("E4601C"):Lerp(hex("FFC272"), u * 2 - 1)
			Realm.round(d, place, dir, high0, wide, color, 1, 4.9 + 0.16 * k + math.sqrt(place.radius ^ 2 - wide * wide / 4) - math.sqrt(place.radius ^ 2 - 441))
		end
		if not d.low then
			for k, one in { { -40, 9, 22 }, { 36, 7, 26 }, { 50, 30, 17 }, { -56, 27, 15 } } do
				Realm.cloud(d, place, dir + one[1] + t * (2 + k), one[2], one[3], hex(if k % 2 == 0 then "2A0E26" else "431526"), 1 - 0.7 * slide, 7.6)
			end
		end
		if t > 0.86 then
			Realm.round(d, place, dir - 46 * (1 - slide), high0 + 5 * (1 - slide), 44, INK, 1, 7.4)
		end
		if slide > 0.8 then
			local on = Ease.at(slide, 0.8, 1)
			local mid = Realm.edge(place, dir, high0, 12.4)
			for i = 1, if d.low then 14 else 34 do
				local long = (2.5 + 13 * Ease.rand(i * 1.7) ^ 2 + 1.6 * math.sin(t * 6 + i)) * on
				d:ball(mid * CFrame.Angles(0, 0, (i + 0.5 * Ease.rand(i * 5.1)) / 34 * 6.283) * CFrame.new(0, 21.4 + long * 0.4, 0), Vector3.new(0.7 + 0.7 * Ease.rand(i * 2.3), long * 1.5, 0.5), if i % 4 == 0 then WHITE elseif i % 4 == 2 then EMBER else GOLD, 1)
			end
		end
	end
	-- a country of old spires. Every one of them has already seen this
	for i = 1, if d.low then 12 else 24 do
		local seed = Ease.rand(i * 3.7)
		local angle = i / 24 * 360 + 7 * seed
		if math.abs((angle - dir + 180) % 360 - 180) > 26 then
			local high = (13 + 20 * seed) * sky
			local cf = Realm.edge(place, angle, high * 0.5 - 2, 3.4 + 3 * Ease.rand(i * 1.3))
			d:ball(cf, Vector3.new(4.4 + 2 * seed, high, 2.6), hex(if i % 2 == 0 then "140A24" else "1C0F30"), 1, "smooth")
			d:ball(cf * CFrame.new(0, high * 0.42, 0), Vector3.new(0.9, high * 0.42, 0.9), hex("140A24"), 1, "smooth")
		end
	end
	for i = 1, if d.low then 4 else 8 do
		Realm.cloud(d, place, i * 45 + 22 + t * 3, 9 + 5 * (i % 3), 18 + 5 * (i % 2), hex(if i % 2 == 0 then "3C1430" else "5A1E2C"), 1 - 0.8 * slide, 2.8)
	end
	-- stars, one after another
	for i = 1, if d.low then 14 else 40 do
		local on = Ease.at(t, 1.05 + 0.02 * i, 1.15 + 0.02 * i)
		if on > 0 then
			local shine = 0.7 + 0.3 * math.sin(t * 7 + i * 2.3)
			d:ball(Realm.edge(place, i * 137.5, (14 + 44 * Ease.rand(i * 2.9)) * sky, 2), Vector3.new(0.7, 0.7, 0.3) * (0.7 + Ease.rand(i)) * shine, if i % 4 == 0 then PALE else LIGHT, on)
		end
	end
end
-- the night as a hand: claws taller than houses that lean in from every side. x 0 to 1
local CLAW = { { 0, 3.7 }, { 0.24, 3.5 }, { 0.46, 2.9 }, { 0.66, 2.1 }, { 0.84, 1.2 }, { 1, 0.3 } }
local function hand(d: D, mid: Vector3, x: number, alpha: number, seed: number)
	local n = if d.low then 7 else 11
	for i = 1, n do
		local a = i / n * 6.283 + seed
		local out = Vector3.new(math.cos(a), 0, math.sin(a))
		local side = Vector3.new(-out.Z, 0, out.X)
		local r = 29 - 19.5 * x
		local high = 27 * Ease.outCubic(math.min(1, x * 1.8)) * (0.82 + 0.3 * Ease.rand(i * 2.3))
		local p0, p1, p2 = mid + out * r - UP * 1.5, mid + out * (r * 1.12 + 5) + UP * high * 0.72, mid + out * r * (0.62 - 0.54 * x) + side * 2.4 * math.sin(i * 2.1) + UP * high * (1.02 - 0.2 * x)
		local last: Vector3? = nil
		for k, one in CLAW do
			local u = one[1]
			local at = p0 * (1 - u) ^ 2 + p1 * 2 * u * (1 - u) + p2 * u * u
			if last then
				local way = at - last
				local wide = (CLAW[k - 1][2] + one[2]) / 2
				local cf = CFrame.fromMatrix(last + way * 0.5, side, way.Unit)
				d:ball(cf, Vector3.new(wide, way.Magnitude * 1.4, wide * 0.62), if i % 2 == 0 then INK else NIGHT, alpha, "smooth")
				-- gold along both edges, where it is sharp
				for _, e in { 1, -1 } do
					if not d.low or e == 1 then
						d:ball(cf * CFrame.new(e * wide * 0.44, 0, 0), Vector3.new(0.34, way.Magnitude * 1.24, 0.5), if k > 4 then WHITE else GOLD, alpha)
					end
				end
			end
			last = at
		end
	end
end
Duskwyrm["duskwyrm.ultimate"] = {
	hit = HIT,
	length = OVER,
	blows = { 0, CLOSE - HIT, DOWN - HIT },
	scene = {
		-- a sun, and something black that slides in front of it
		page = function(d: D, cf: CFrame, x: number, out: number, t: number)
			local on = Ease.outCubic(Ease.at(x, 0, 0.3))
			for i = 1, 20 do
				local a = i / 20 * 6.283
				local long = (0.18 + 0.34 * Ease.rand(i * 1.7)) * on
				G.stroke(d, cf, math.sin(a) * 0.7, math.cos(a) * 0.7, math.sin(a) * (0.7 + long), math.cos(a) * (0.7 + long), 0.05, if i % 3 == 0 then LIGHT else GOLD, 1, 0.07)
			end
			G.spot(d, cf, 0, 0, 1.36 * on, 1.36 * on, EMBER, 1, 0.06)
			G.spot(d, cf, 0, 0, 1.2 * on, 1.2 * on, GOLD, 1, 0.08)
			local come = Ease.smooth(Ease.at(x, 0.2, 0.9))
			G.spot(d, cf, 1.5 * (1 - come), 1.1 * (1 - come), 1.24 + 2.4 * out, 1.24 + 2.4 * out, INK, Ease.at(x, 0.12, 0.3), 0.13, 0, "smooth")
		end,
		realm = { sky = { "8E3418", "521632", "220E3E", "080518" }, floor = { "2A1E34", "382842", "1A1226" }, rim = "FFC24A", things = field },
		beast = function(t: number, c: any): (CFrame, number)
			local f = Steps.stage(c)
			if t < 1.5 then
				local up = Ease.smooth(Ease.at(t, 1.04, 1.6))
				local back, rise = perch(c)
				return f * CFrame.new(0, -28 * (1 - Ease.outCubic(Ease.at(t, 0, 0.3))) + rise * Ease.outCubic(Ease.at(t, 0, 0.4)) + 18 * up, back) * CFrame.Angles(math.rad(42) * Ease.smooth(Ease.at(t, 0.12, 0.5)), 0, 0), BIG
			elseif t < 2.1 then
				local x = Ease.at(t, 1.5, 2.1)
				local from, to = Vector3.new(-34, 19, 9), Vector3.new(27, 15, 15)
				local at = from:Lerp(to, x)
				return f * CFrame.lookAt(at, at + (to - from)) * CFrame.Angles(0, 0, math.rad(16)), BIG
			end
			local rise = 5 * Ease.smooth(Ease.at(t, 2.86, 3.2)) - 4 * Ease.inCubic(Ease.at(t, 3.24, DOWN)) + 34 * Ease.inCubic(Ease.at(t, 3.86, OVER))
			return f * CFrame.new(0, 14.5 + rise, 23) * CFrame.Angles(math.rad(-6), 0, 0), BIG
		end,
		camera = function(t: number, c: any): (Vector3, Vector3, number, number?)
			local f = Steps.stage(c)
			local function at(x: number, y: number, z: number): Vector3
				return (f * CFrame.new(x, y, z)).Position
			end
			if t < 0.92 then
				-- wings in front of the last sun
				local x = Ease.smooth(Ease.at(t, 0, 0.92))
				local back, rise = perch(c)
				return at(-3.6 + 2.4 * x, 1.4 + 0.3 * x, 5 - 2.4 * x), at(-0.4, 7.5 + 2 * x + rise, back), 80 - 4 * x, math.rad(-3 + 3 * x)
			elseif t < 1.5 then
				-- the moon goes in front of it, and the light goes
				local x = Ease.smooth(Ease.at(t, 0.92, 1.5))
				local dir, up = 180, 23
				if c.realm then
					dir, up = behind(c.realm, c)
				end
				return at(-7 + 5 * x, 2.4 + 1.6 * x, 9 + 1 * x), if c.realm then Kit.Realm.edge(c.realm, dir, up, 8).Position else at(0, 20 + 2 * x, 42), 72 - 6 * x, math.rad(5 - 5 * x)
			elseif t < 2.1 then
				-- they look up
				local x = Ease.at(t, 1.5, 2.1)
				return at(3, 1.6, -13 + 1 * x), at(-10 + 19 * x, 17 - 2 * x, 9 + 3 * x), 78, math.rad(-9 + 14 * x)
			elseif t < 2.94 then
				local x = Ease.outCubic(Ease.at(t, 2.1, 2.94))
				return at(-28 - 3 * x, 6 + 2 * x, -6 - 3 * x), at(0, 11.5 - 1.5 * x, 9), 72, math.rad(-3 + 2 * x)
			end
			local x = Ease.outCubic(Ease.at(t, 2.94, OVER))
			return at(24 + 7 * x, 9 + 9 * x, -25 - 6 * x), at(0, 12 - 3 * x, 3), 74, math.rad(4 - 4 * x)
		end,
		dim = function(t: number): number
			return 0.12 * Steps.span(t, 0, 0.3, 3.8, OVER) + 0.05 * Steps.span(t, 1.0, 1.5, 2.1, 2.3)
		end,
		tint = function(t: number): (Color3, number)
			return if t < 1.1 then EMBER else VIOLET, 0.16 * Ease.at(t, 0.1, 0.4) * (1 - Ease.at(t, 3.6, OVER))
		end,
	},
	draw = function(d: D, t: number, c: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		local floor = CFrame.new(mid) * f.Rotation
		-- wind under the wings
		for _, beat in { 0.6, 1.14, 3.4 } do
			if t > beat and t < beat + 0.4 then
				local x = Ease.at(t, beat, beat + 0.4)
				S.wave(d, floor * CFrame.new(0, 0.6, 18), x, 5, 26, 1.6, LIGHT, 0.8, DEEP)
			end
		end
		local night = Ease.outCubic(Ease.at(t, 1.1, 1.8))
		if night > 0 and t < OVER then
			pool(d, mid + UP * 0.45, 17, night, 0.4, t, 30)
		end
		-- what it has in its throat, seen from below
		if t > 1.5 and t < HIT then
			sun(d, c, c.socket("Mouth").Position, 0.8 + 2.2 * Ease.at(t, 1.7, HIT) ^ 2, 1, t, 12)
			-- the stars in the ground light it from below
			d:light(c.socket("Heart").Position - UP * 9 - f.LookVector * -4, GOLD, 60, 3)
			d:light(c.socket("Heart").Position + UP * 4 + f.LookVector * 10, VIOLET, 60, 3)
		end
		local h = t - HIT
		if h >= 0 and h < 0.9 then
			local on = 1 - Ease.at(h, 0.5, 0.74)
			local mouth = c.socket("Mouth").Position
			breath(d, mouth, mid + UP, 9.5, Ease.outCubic(Ease.at(h, 0, 0.09)), on, t, 2)
			local r = 4 + 15 * Ease.outCubic(Ease.at(h, 0.05, 0.5))
			Blaze.front(d, mid + UP * 0.5, t, r, 7, on, DUSK)
			S.wave(d, CFrame.new(mid + UP * 0.7), Ease.at(h, 0.02, 0.45), 3, 32, 3, WHITE, 1, VIOLET)
			G.blow(d, c, mid + UP * 2.5, UP, h, 14, TONE, 2)
			d:light(mid + UP * 6, VIOLET, 80, 3.2 * on)
		end
		-- the sky closes
		if t > CLOSE - 0.42 and t < DOWN + 0.1 then
			local x = Ease.inCubic(Ease.at(t, CLOSE - 0.42, CLOSE))
			local hold = 0.02 * math.sin(t * 50) * Ease.at(t, CLOSE, CLOSE + 0.1)
			hand(d, mid, x + hold, 1, 0.3)
		end
		local z = t - CLOSE
		if z >= 0 and z < 0.7 then
			for k = 0, 1 do
				S.wave(d, CFrame.new(mid + UP * (0.8 + 0.5 * k)), Ease.at(z, 0.04 * k, 0.45 + 0.1 * k), 4, 34 - 6 * k, 3 - k, if k == 0 then WHITE else GOLD, 1, DEEP)
			end
			G.blow(d, c, mid + UP * 8, UP, z, 15, TONE, 6)
			for i = 1, if d.low then 5 else 12 do
				local a = i / 12 * 6.283
				local x = Ease.at(z, 0.01 * i, 0.5 + 0.01 * i)
				if x > 0 and x < 1 then
					G.flame(d, mid + Vector3.new(math.cos(a), 0, math.sin(a)) * 8 + UP * 0.4, 9, x, t, i, Vector3.new(math.cos(a), 0, math.sin(a)) * 0.3, DUSK)
				end
			end
		end
		-- and the sun comes down, black, still burning at the rim
		if t > DOWN - 0.36 and t < DOWN + 0.04 then
			local x = Ease.at(t, DOWN - 0.36, DOWN)
			local at = mid + UP * (7 + 52 * (1 - x * x))
			sun(d, c, at, 8.4, 1, t, 20)
			d:light(at, GOLD, 90, 3)
			for i = 1, if d.low then 5 else 12 do
				local a = i / 12 * 6.283
				d:ball(CFrame.new(at + Vector3.new(math.cos(a) * 7.5, 11 + 4 * Ease.rand(i), math.sin(a) * 7.5)), Vector3.new(0.7, 17, 0.7), if i % 2 == 0 then GOLD else VIOLET, x)
			end
		end
		local y = t - DOWN
		if y >= 0 then
			Blaze.blast(d, mid + UP, y, 3.4, DUSK)
			for k = 0, 2 do
				S.wave(d, CFrame.new(mid + UP * (0.8 + 0.6 * k)), Ease.at(y, 0.05 * k, 0.5 + 0.1 * k), 5, 44 - 8 * k, 4.4 - k, if k == 1 then GOLD else WHITE, 1, if k == 0 then DEEP else VIOLET)
			end
			S.star(d, c, mid + UP * 9, 34 * Ease.outQuint(Ease.at(y, 0, 0.16)), LIGHT, 1 - Ease.at(y, 0.06, 0.36), 0.1, 8, 0.07)
			sun(d, c, mid + UP * 9, 8.4 + 5 * Ease.outQuad(Ease.at(y, 0, 0.12)), 1 - Ease.at(y, 0.02, 0.12), t, 20)
			G.rays(d, CFrame.new(mid + UP * 1.2), 4, 36 * Ease.outCubic(Ease.at(y, 0, 0.25)), 14, 1.3, GOLD, 1 - Ease.at(y, 0.15, 0.5), t)
			-- what is left of the day hangs in the air for a moment
			for i = 1, if d.low then 16 else 48 do
				local a, k = i * 2.4, Ease.rand(i * 3.1)
				local way = Vector3.new(math.cos(a), 0.35 + 1.1 * Ease.rand(i * 1.7), math.sin(a))
				local at = mid + UP * 6 + way * (30 * (0.35 + 0.65 * k)) * Ease.outQuint(Ease.at(y, 0, 0.5)) - UP * 3.4 * y * y
				d:ball(at, Vector3.one * (0.3 + 0.55 * k) * (1 - 0.6 * Ease.at(y, 0.4, 0.8)), if i % 4 == 0 then PALE elseif i % 4 == 1 then WHITE else GOLD, 1)
			end
			d:light(mid + UP * 10, GOLD, 100, 3.6 * (1 - Ease.at(y, 0, 0.7)))
		end
	end,
	stay = 10,
	-- it stays evening there for a while. You can see stars in the ground
	after = function(d: D, t: number, c: any, depth: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		local long = if depth then depth.after else 10
		local on = Ease.at(t, 0.8, 1.3) * (1 - Ease.at(t, long - 1.8, long))
		pool(d, mid + UP * 0.08, 16, on, 0.4, t * 0.6, 30)
		d:ring(CFrame.new(mid + UP * 0.2), 14.6 * on, 0.4, GOLD, on)
		d:ring(CFrame.new(mid + UP * 0.2), 15.5 * on, 0.2, VIOLET, 0.8 * on)
		for i = 1, if d.low then 6 else 14 do
			local a = i / 14 * 6.283 + 0.1 * t
			local x = (t * 0.8 + i * 0.37) % 1
			G.flame(d, mid + Vector3.new(math.cos(a), 0, math.sin(a)) * 14.6, 4.2 * on * (0.6 + 0.6 * Ease.rand(i)), x, t, i, nil, DUSK)
		end
		d:motes(CFrame.new(mid + UP * 0.3), t, { n = if d.low then 8 else 26, radius = 14, height = 11, color = GOLD, size = 0.26, period = 4, alpha = on, spin = 0.2 })
		d:light(mid + UP * 4, VIOLET, 40, 1.6 * on)
	end,
	cues = {
		{ 0.04, "sound", "duskwyrm.growl" }, { 0.55, "sound", "duskwyrm.wings" }, { 0.6, "shake", 0.4 }, { 0.9, "sound", "duskwyrm.dusk" }, { 1.1, "vignette", 0.7, "120D26" }, { 1.14, "sound", "duskwyrm.wings" }, { 1.7, "sound", "duskwyrm.cry" },
		{ "hit", "sound", "duskwyrm.breath" }, { "hit", "impact", 0.06 }, { "hit", "stop", 0.08 }, { "hit", "shake", 1 }, { "hit", "split", 0.8 }, { "hit", "haze", 0.4 },
		{ CLOSE, "sound", "duskwyrm.claw" }, { CLOSE, "impact", 0.05 }, { CLOSE, "shake", 1.1 }, { CLOSE, "split", 0.8 },
		{ DOWN - 0.34, "sound", "duskwyrm.roar" }, { DOWN, "sound", "duskwyrm.dusk" }, { DOWN, "impact", 0.08 }, { DOWN, "stop", 0.1 }, { DOWN, "flash", 0.5, "FFE7A6" }, { DOWN, "shake", 1.4 }, { DOWN, "split", 1 }, { DOWN, "haze", 0.6 },
	},
}

-- ───── wild ─────
Duskwyrm["duskwyrm.wild1"] = {
	length = function(c: any): number
		return c.hit + 1.2
	end,
	draw = function(d: D, t: number, c: any)
		local range = c.attack.range or 30
		local at = (c.root * CFrame.new(0, 0, -range * 0.72)).Position
		dusk(d, t, c, S.ground(c, at, 1).Position, 8)
		local h = t - c.hit
		if h >= 0 then
			-- it sweeps from one side to the other
			local swing = math.rad((c.attack.angle or 70) * (Ease.smooth(Ease.at(h, 0, 0.4)) - 0.5))
			local far = (c.root * CFrame.Angles(0, swing, 0) * CFrame.new(0, 0, -range)).Position
			breath(d, c.socket("Mouth").Position, S.ground(c, far, 0.5).Position, 7, Ease.at(h, 0, 0.08), 1 - Ease.at(h, 0.4, 0.62), t, 5)
		end
	end,
	cues = { { 0.05, "sound", "duskwyrm.growl" }, { "hit", "sound", "duskwyrm.breath" }, { "hit", "shake", 0.6 }, { "hit", "split", 0.4 } },
}
Duskwyrm["duskwyrm.wild2"] = { length = Duskwyrm["duskwyrm.special"].length, draw = rain, cues = { { 0.2, "sound", "duskwyrm.roar" }, { "each", "sound", "duskwyrm.dusk" }, { "each", "shake", 0.4 } } }
Duskwyrm["duskwyrm.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.5
	end,
	draw = function(d: D, t: number, c: any)
		local at = S.ground(c, S.hit(c, 1).at, 0).Position
		local r = c.attack.radius or 18
		local h = t - c.hit
		pool(d, at + UP * 0.08, r, Ease.at(t, 0.1, c.hit) * (1 - Ease.at(h, 1, 1.5)), 0.4, t, 26)
		if h < 0 then
			local x = Ease.at(t, c.hit - 0.5, c.hit)
			if x > 0 then
				sun(d, c, at + UP * (5 + 44 * (1 - x * x)), 5.4, 1, t, 16)
			end
		else
			sun(d, c, at + UP * 5, 5.4 + 6 * Ease.at(h, 0, 0.2), 1 - Ease.at(h, 0.02, 0.2), t, 16)
			Blaze.blast(d, at + UP, h, 2.4, DUSK)
			S.wave(d, CFrame.new(at + UP * 0.6), Ease.at(h, 0, 0.45), 3, r * 1.3, 3, WHITE, 1, DEEP)
			G.rays(d, CFrame.new(at + UP), 2, r * 1.3, 12, 1, GOLD, 1 - Ease.at(h, 0.15, 0.5), t)
			G.blow(d, c, at + UP * 2, UP, h, r * 0.8, TONE, 4)
		end
	end,
	cues = { { 0.1, "sound", "duskwyrm.growl" }, { "hit", "sound", "duskwyrm.dusk" }, { "hit", "shake", 1 }, { "hit", "split", 0.6 }, { "hit", "haze", 0.3 } },
}

return Duskwyrm
