--!strict
-- Hellmaw Serpent, Rare: its attacks in the fight and its ultimate. Everything it does ends in a mouth: it bites with fire, it drinks
-- the fire of a whole yard and spits it out in lumps, and in The Open Jaw the ground they stand on turns out to be its tongue.
-- See archdrake.luau for how a file like this is read, Steps.luau for the ways of walking, Shapes.luau for the shapes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local G = require(script.Parent.Grimfx)
local Ease, Blaze = Kit.Ease, Kit.Blaze
type D = Kit.Draw

local hex = Color3.fromHex
local PALE, HOT, FLAME, EMBER, DEEP = hex("FFE9BC"), hex("FFB85A"), hex("FF7A1E"), hex("C23A10"), hex("5A160C")
local BLACK, IRON, FANG, ROOT = hex("140A0D"), hex("2A1A20"), hex("CDBC97"), hex("4A2A20")
local UP = Vector3.new(0, 1, 0)
local TAU, HALF = 2 * math.pi, math.pi / 2
local TONE: any = {
	edge = { hex("8A2A10"), hex("4A140C"), hex("1C0A0C"), hex("0C0608") },
	body = { hex("FFC860"), hex("FF7A1E"), hex("B8300E"), hex("2E0A08") },
	heart = { hex("FFF0C4"), hex("FFC860"), hex("FF7A1E") },
	pour = { hex("FFC860"), hex("FF7A1E"), hex("D2420F"), hex("7A1C0C"), hex("1C0A0C") },
	core = { hex("FFDC96"), hex("FF9A3A"), hex("E2500F"), hex("6A180C"), hex("140A0D") },
	rise = { hex("FF7A1E"), hex("D2420F"), hex("8A2410"), hex("4A140C") },
	shine = { hex("FFD07A"), hex("FF9A3A"), hex("F0601A"), hex("B8300E") },
	glow = hex("FF7A24"),
	vein = { hex("3E1208"), hex("C23C10"), hex("FF8A2E"), hex("FFE2A0") },
}
local BLOW: G.Blow = { hot = PALE, light = HOT, main = FLAME, deep = DEEP, points = 7, sparks = 14 }
local SMALL: G.Blow = { hot = PALE, light = HOT, main = FLAME, deep = DEEP, points = 5, sparks = 7, dust = false }

local RUN: { Color3 } = { hex("FFD27A"), hex("FF8A2A"), hex("D2420F"), hex("7A1C0C") }
local GLOW: { Color3 } = { hex("7A2410"), hex("D2541A"), hex("D2541A"), hex("7A2410") }
local LATE, ROUND, TAIL = { 0, 0.9, 0.75 }, { 0, 0.9, 0.9, 0 }, { 0.95, 0.85, 0.5, 0 }

local Maw: { [string]: any } = {}

-- one of its teeth, as large as a man or a house. foot: up is up, it leans toward -z. up: how far it has come out, 0 to 1
local function fang(d: D, foot: CFrame, high: number, up: number, lean: number, heat: number)
	local h = high * math.min(1.1, up)
	if h < 0.3 then
		return
	end
	local w = high * 0.1
	local at = foot * CFrame.new(0, -0.2, 0)
	local n = if d.low then 3 else 5
	for k = 0, n - 1 do
		local far = k / n
		at *= CFrame.Angles(-lean * 1.5 / n, 0, 0)
		d:cone(at, w * (1.08 - 0.95 * far), h * (1 - far) * 0.98, ROOT:Lerp(FLAME, 0.22 * heat):Lerp(FANG, math.min(1, 1.5 * far)), 1)
		at *= CFrame.new(0, h / n, 0)
	end
end
-- a whole ring of them, the tall ones in front and behind. shut: 0 they stand open, 1 their points meet in the middle
local function teeth(d: D, yaw: CFrame, r: number, n: number, high: number, up: (number) -> number, shut: number, heat: number)
	for i = 1, n do
		local a = (i - 0.5) / n * TAU
		local tall = high * (0.72 + 0.28 * math.abs(math.cos(a)) ^ 2)
		fang(d, yaw * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -r) * CFrame.Angles(0, math.pi, 0), tall, up(i), Ease.lerp(-0.35, 0.95, shut), heat)
	end
end

-- a lump of what it swallowed, on its way
local function lump(d: D, on: (number) -> Vector3, x: number, size: number, t: number, seed: number)
	local here, before = on(x), on(math.max(0, x - 0.05))
	local way = here - before
	if way.Magnitude < 0.01 then
		return
	end
	local spin = CFrame.new(here) * CFrame.Angles(t * 9 + seed, t * 6, seed)
	d:ball(here, Vector3.one * size, HOT, 1)
	for k = 1, if d.low then 2 else 5 do
		local a = k * 2.4
		d:box(spin * CFrame.Angles(a, a * 1.7, 0) * CFrame.new(0, 0, size * 0.42), Vector3.new(size * 0.55, size * 0.5, size * 0.2), IRON, 1, "slate")
	end
	d:lick(on(math.max(0, x - 0.3)), on(math.max(0, x - 0.2)), on(math.max(0, x - 0.1)), here, 0.2, size * 1.25, RUN, LATE, 0.95, "soft")
	d:emit("embers", CFrame.new(here), Vector3.new(1, 1, 1) * size, 0.8, 0.8)
	d:light(here, TONE.glow, 7 * size, 1)
end
local function arc(a: Vector3, b: Vector3, high: number): (number) -> Vector3
	return function(x: number): Vector3
		return a:Lerp(b, x) + UP * high * 4 * x * (1 - x)
	end
end
-- it lands, and it is heavy: drops fly up, the floor stays open for a while
local function splash(d: D, c: any, floor: Vector3, h: number, size: number, t: number, seed: number, stay: number)
	if h < 0 or h > stay then
		return
	end
	local on = 1 - Ease.at(h, stay * 0.45, stay)
	Blaze.blast(d, floor + UP * 0.6, h, size, TONE)
	G.blow(d, c, floor + UP * 1.2, UP, h, size * 0.8, SMALL, seed)
	Blaze.veins(d, floor + UP * 0.05, size * 0.85, 1.4 * Ease.outCubic(Ease.at(h, 0, 0.16)), { arms = 5, steps = 2, seed = seed % 4 + 2, heat = 1 - 0.7 * Ease.at(h, 0, stay), alpha = on, t = t, tone = TONE, bare = true })
	for i = 1, if d.low then 2 else 7 do
		local a = i * 2.4 + seed
		local fly = h * (1.5 + 0.5 * Ease.rand(i + seed))
		local at = floor + Vector3.new(math.cos(a), 0, math.sin(a)) * size * 0.75 * fly + UP * (size * 1.7 * fly - 11 * fly * fly)
		if at.Y > floor.Y and fly < 1.4 then
			d:ball(at, Vector3.new(0.5, 0.9, 0.5) * (1.1 - 0.5 * fly), if fly < 0.5 then HOT else FLAME, 1)
		end
	end
	for k = 1, if d.low then 1 else 3 do
		local own = t * 2 + k * 0.33 + seed
		local a = k * 2.1 + seed
		Blaze.tongue(d, floor + Vector3.new(math.cos(a), 0, math.sin(a)) * size * 0.25, UP, size * 0.8 * on * (0.7 + 0.5 * Ease.rand(k + math.floor(own))), 0.1 + 0.8 * (own % 1), t, k * 3 + seed, TONE, k > 1)
	end
end

-- ───── between attacks: it is all around them ─────
Maw["hellmaw.fight"] = {
	length = 1e9,
	clip = "run",
	move = G.prowl({ beat = 2.5, near = 11, far = 17, wide = 104 }),
}

-- ───── Molten Bite ─────
local function glide(t: number, c: any): CFrame
	return G.dash(t, c, 6.4, 7, 0)
end
Maw["hellmaw.basic"] = {
	length = function(c: any): number
		return c.hit + 1.05
	end,
	move = function(t: number, c: any): CFrame?
		return if t < c.hit + 0.42 then glide(math.min(t, c.hit), c) else nil
	end,
	draw = function(d: D, t: number, c: any)
		-- the floor stays soft where it went
		local n = if d.low then 3 else 10
		for i = 1, n do
			local when = c.hit * (0.2 + 0.74 * i / n)
			local own = t - when
			if own > 0 and own < 0.95 then
				local at, w = glide(when, c), 1 - own / 0.95
				local wind = 0.8 * math.sin(i * 1.4)
				d:box(at * CFrame.new(wind, 0.05, 0) * CFrame.Angles(0, 0.5 * math.cos(i * 1.4), 0), Vector3.new(1.5 * w, 0.06, 2.2), BLACK, 0.85 * w, "smooth")
				d:box(at * CFrame.new(wind, 0.09, 0) * CFrame.Angles(0, 0.5 * math.cos(i * 1.4), 0), Vector3.new((0.2 + 0.2 * Ease.rand(i)) * w, 0.06, 1.8), FLAME:Lerp(DEEP, own / 0.9), w)
			end
		end
		local cf = glide(c.hit, c)
		local at = S.chest(c.target())
		local h = t - c.hit
		G.blow(d, c, at, cf.LookVector, h, 5.4, BLOW, 3)
		splash(d, c, S.ground(c, at, 0.05).Position, h, 4.6, t, 3, 1)
		if h > 0 and h < 0.9 then
			Blaze.fire(d, at - UP * 1.6, t, { wide = 1.8, high = 5 * (1 - h / 0.9), seed = 5, tongues = if d.low then 1 else 4, smoke = if d.low then 0 else 0.4, tone = TONE, light = 0.8 })
		end
	end,
	cues = { { 0.02, "sound", "hellmaw.hiss" }, { "hit", "sound", "hellmaw.bite" }, { "hit", "sound", "fire.crackle" }, { "hit", "shake", 0.34 }, { "hit", "burst" }, { "last", "split", 0.22 } },
}

-- ───── Swallowed Fire: everything that burns goes in. Then it comes back, in lumps ─────
local LEAVE = 0.36
local function spit(d: D, t: number, c: any)
	local mouth: Vector3 = c.socket("Mouth").Position
	local mid = S.ground(c, c.to, 0.1).Position
	-- it drinks
	local start, shut = c.hit * 0.12, c.hit * 0.52
	local x = Ease.at(t, start, shut)
	if x > 0 and x < 1 then
		local n = if d.low then 4 else 10
		for i = 1, n do
			local own = (t * 2.7 + i * 0.217) % 1
			local a, r = i * 2.4, 4 + 6 * Ease.rand(i * 3.1)
			local foot = mid + Vector3.new(math.cos(a), 0, math.sin(a)) * r
			local on = arc(foot, mouth, 3 + 3 * Ease.rand(i))
			local go = own ^ 1.5
			local alpha = math.min(1, x * 5) * (1 - Ease.at(x, 0.85, 1))
			d:lick(on(math.max(0, go - 0.34)), on(math.max(0, go - 0.22)), on(math.max(0, go - 0.1)), on(go), 0.15, 1.9 * (1 - 0.5 * go), RUN, LATE, alpha, "soft")
			if i % 2 == 0 then
				Blaze.tongue(d, foot, UP + (mouth - foot).Unit * 1.4, 3.4 * (1 - x), 0.1 + 0.8 * own, t, i, TONE, true)
			end
		end
		d:light(mouth, TONE.glow, 22, 1.4 * x)
	end
	-- it gives
	for i = 1, c.attack.count or 4 do
		local when, spot = G.lands(c, i)
		local floor: Vector3 = S.ground(c, spot, 0.05).Position
		local h = t - when
		if h < -LEAVE then
			c[`from{i}`] = mouth
		elseif h < 0 then
			local from = c[`from{i}`] or mouth
			local y = 1 + h / LEAVE
			lump(d, arc(from, floor, 6 + 2 * (i % 2)), y, 2.3, t, i)
			if y < 0.35 then
				Blaze.tongue(d, from, floor - from + UP * 5, 6, 0.12 + 1.6 * y, t, i, TONE)
			end
			Blaze.veins(d, floor + UP * 0.05, 5, 0.8 * y, { arms = 4, steps = 2, seed = i % 4 + 2, heat = 0.7, t = t, tone = TONE, bare = true })
		else
			splash(d, c, floor, h, 7.4, t, i, 1.4)
		end
	end
end
local function spitEnd(c: any): number
	return c.hit + ((c.attack.count or 4) - 1) * (c.attack.gap or 0.4) + 1.4
end
Maw["hellmaw.special"] = {
	length = spitEnd,
	move = Steps.behind(8, 52, 14, 0.4),
	draw = spit,
	cues = {
		{ 0.08, "sound", "hellmaw.venom" }, { 0.5, "sound", "hellmaw.swallow" }, { 0.52, "shake", 0.2 }, { "hit", "sound", "hellmaw.roar" }, { "each", "sound", "any.boom" }, { "each", "shake", 0.38 }, { "each", "haze", 0.15 },
		{ "hit", "sound", "fire.crackle" }, { "last", "split", 0.4 },
	},
}

-- ───── The Open Jaw ─────
-- 0.0 it stands up out of the floor and drinks every flame there is. 0.5 it goes into the ground, head first. 0.98 the ground opens, and it is a
-- mouth, and they are in it. 1.6 it shuts. 1.98 it does not like the taste
local DIVE, UNDER, HIT, SPEW, OVER = 0.5, 0.92, 1.6, 1.98, 2.8
local GIANT, HUGE = 2.7, 9.4
-- from its lips down
local THROAT: { Color3 } = { hex("1C0A0C"), hex("4A120E"), hex("6E1A10"), hex("8E2410"), hex("AE3210"), hex("CE4612"), hex("E86218"), hex("F68426") }
local JOINT = Vector3.new(0, 7.2, 1.25) -- where its head sits on the neck while it stands upright, in its own units
local function sky(d: D, t: number, c: any)
	local place = c.realm
	if not place then
		return
	end
	local Realm = Kit.Realm
	if place.open > 0.05 then
		local spot, reach = Realm.blot(place, place.open)
		d:post(CFrame.new(spot + UP * 0.1), math.max(1, reach * 2 - 5), 0.24, hex("241418"), 1, "basalt")
	end
	-- the horizon has teeth, above and below. They come together when it bites
	local shut = Ease.inCubic(Ease.at(t, 1.36, HIT)) * (1 - Ease.outCubic(Ease.at(t, SPEW, SPEW + 0.14)))
	local n = if d.low then 9 else 18
	local eye = d.eye.Position
	for i = 1, n do
		local e = Ease.rand(i * 3.3)
		local foot = Realm.edge(place, (i - 0.5) / n * 360, -1, 5)
		if (foot.Position - eye).Magnitude > 26 then
			local high = (17 + 9 * e) * place.sky
			local wide = place.radius * math.pi / n * 0.92
			d:cone(foot, wide * 0.62, high + 13 * shut, hex("1C0E12"), 1)
			d:cone(foot * CFrame.new(0, 0, -1.2), wide * 0.5, (high + 13 * shut) * 0.62, hex("3A1614"), 1)
			local top = Realm.edge(place, i / n * 360, 66 - 13 * shut, 5) * CFrame.Angles(math.pi, 0, 0)
			d:cone(top, wide * 0.6, high * 0.95 + 13 * shut, hex("160B10"), 1)
		end
	end
	-- and behind them it is never dark
	for i = 0, 3 do
		local a = i * 90 + 45
		local function spot(turn: number): Vector3
			return Realm.edge(place, a + turn, 11, 3.4).Position
		end
		d:lick(spot(-52), spot(-18), spot(18), spot(52), 40, 40, GLOW, ROUND, 0.85 * place.sky, "soft")
	end
	-- while it shuts we look at it from the side: there the sky burns up to the top, so that every tooth can be counted
	local show = Ease.at(t, 1.3, 1.42) * (1 - Ease.at(t, SPEW - 0.05, SPEW + 0.1))
	if show > 0 then
		local a0, b0 = Realm.edge(place, 90 - 62, 25, 6).Position, Realm.edge(place, 90 + 62, 25, 6).Position
		local a1, b1 = Realm.edge(place, 270 - 62, 25, 6).Position, Realm.edge(place, 270 + 62, 25, 6).Position
		d:lick(a0, a0:Lerp(b0, 0.33), a0:Lerp(b0, 0.66), b0, 74, 74, GLOW, ROUND, 0.95 * show, "soft")
		d:lick(a1, a1:Lerp(b1, 0.33), a1:Lerp(b1, 0.66), b1, 74, 74, GLOW, ROUND, 0.95 * show, "soft")
	end
	for i = 0, 2 do
		d:emit("soot", Realm.edge(place, 180 + (i - 1) * 62, 30, 9), Vector3.new(30, 10, 3), 8, 0.7 * place.sky)
	end
	d:emit("embers", place.at * CFrame.new(0, 18, 0), Vector3.new(70, 34, 70), 2.2, 3 * place.sky)
	d:light(place.at.Position + UP * 30 + place.at.LookVector * -26, TONE.glow, 100, 1.4 * place.sky)
end

local function body(t: number, c: any): (CFrame, number)
	local f = Steps.stage(c)
	if t < DIVE then
		local x = Ease.outCubic(Ease.at(t, 0, 0.24))
		return f * CFrame.new(0, -22 * (1 - x), 19), GIANT
	elseif t < UNDER then
		-- over and down, all of it through one hole
		local up, down = Ease.at(t, DIVE, 0.66), Ease.at(t, 0.64, UNDER)
		local y = 26 * math.sin(up * HALF) - 84 * down ^ 1.6
		return f * CFrame.new(0, y, 19 - 9 * Ease.smooth(Ease.at(t, DIVE, 0.74))) * CFrame.Angles(-math.pi * Ease.smooth(Ease.at(t, DIVE, 0.75)), 0, 0), GIANT
	end
	-- upright under the floor. What we see of it is the mouth
	local rise = Ease.outCubic(Ease.at(t, 0.96, 1.36))
	local down = Ease.inCubic(Ease.at(t, 2.42, OVER))
	local jolt = 2.4 * Ease.bump(Ease.at(t, HIT - 0.04, HIT + 0.16))
	return f * CFrame.new(-JOINT.X * HUGE, -8.5 - 34 * (1 - rise) - 40 * down + jolt - JOINT.Y * HUGE, 4 - JOINT.Z * HUGE), HUGE
end

local function camera(t: number, c: any): (Vector3, Vector3, number, number?)
	local f = Steps.stage(c)
	local function at(x: number, y: number, z: number): Vector3
		return (f * CFrame.new(x, y, z)).Position
	end
	if t < DIVE then
		-- it opens its mouth in front of us and goes on opening it
		local x = Ease.smooth(Ease.at(t, 0, DIVE))
		return at(-14 + 7 * x, 6 + 1.4 * x, -9 + 3 * x), at(0.5, 11.5 + 2.6 * x, 18), 66 - 4 * x, math.rad(-5 + 4 * x)
	elseif t < UNDER + 0.04 then
		local x = Ease.at(t, DIVE, UNDER)
		return at(-37 + 3 * x, 8 + 3 * x, -9 - 3 * x), at(0, 20 * math.sin(math.min(1, x * 1.35) * math.pi) + 6, 13 - 2 * x), 80, math.rad(5 - 7 * x)
	elseif t < 1.4 then
		-- from above: they stand on something red
		local x = Ease.smooth(Ease.at(t, UNDER, 1.4))
		return at(-7 + 3 * x, 46 + 9 * x, -25 + 2 * x), at(0, 0, 0), 64, math.rad(10 - 14 * x)
	elseif t < SPEW - 0.05 then
		-- from the side, so that we see the two halves of it meet
		local x = Ease.outCubic(Ease.at(t, 1.4, HIT))
		local on = Ease.at(t, HIT, SPEW)
		return at(-50 + 5 * x + 2 * on, 7 - 2 * on, -15), at(0, 12 + 1.5 * on, 1), 70 - 5 * x, math.rad(-4 + 4 * x)
	end
	local x = Ease.outCubic(Ease.at(t, SPEW - 0.05, 2.4))
	return at(-21 - 3 * x, 7 + 5 * x, -39 - 6 * x), at(0, 16 + 4 * x, 2), 78, math.rad(3 - 3 * x)
end

local function openJaw(d: D, t: number, c: any)
	local f = Steps.stage(c)
	local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
	local yaw = CFrame.new(mid) * f.Rotation
	local stand, hole = (yaw * CFrame.new(0, 0, 19)).Position, (yaw * CFrame.new(0, 0, 10)).Position
	-- it is there, and it drinks
	if t < 0.72 then
		local mouth: Vector3 = c.socket("Mouth").Position
		G.rubble(d, stand, t, 10, 1.7, 24, 2, FLAME)
		Blaze.veins(d, stand + UP * 0.3, 13, 1.3 * Ease.outCubic(Ease.at(t, 0, 0.2)), { arms = 7, steps = 3, seed = 4, heat = 0.9, alpha = 1 - Ease.at(t, 0.6, 0.72), t = t, tone = TONE, bare = d.low })
		local x = Ease.at(t, 0.12, DIVE)
		if x > 0 and x < 1 then
			local n = if d.low then 6 else 16
			for i = 1, n do
				local own = (t * 2.9 + i * 0.217) % 1
				local a = i * 2.4
				local r = 7 + 26 * Ease.rand(i * 3.1)
				local foot = mid + Vector3.new(math.cos(a), 0, math.sin(a)) * r + UP * (if i % 3 == 0 then 22 * Ease.rand(i) else 0.4)
				local on = arc(foot, mouth, 6 * Ease.rand(i * 7) + 2)
				local go = own ^ 1.5
				d:lick(on(math.max(0, go - 0.3)), on(math.max(0, go - 0.2)), on(math.max(0, go - 0.09)), on(go), 0.4, 4.2 * (1 - 0.45 * go), RUN, LATE, math.min(1, x * 6), "soft")
			end
			d:emit("embers", CFrame.new(mouth), Vector3.new(7, 6, 7), 1.4, 2 * x)
		end
		d:light(mouth + f.LookVector * 5, HOT, 50, 1.5 * x)
		d:light(stand + UP * 20 + f.LookVector * 13, TONE.glow, 46, 1.1 * Ease.at(t, 0, 0.2))
	end
	-- it goes in
	local g = t - 0.7
	if g > 0 and g < 0.8 then
		Blaze.blast(d, hole + UP, g, 13, TONE)
		G.rubble(d, hole, g, 14, 2, 30, 5, FLAME)
		S.wave(d, CFrame.new(hole + UP * 0.6), Ease.at(g, 0, 0.45), 3, 28, 3, HOT, 0.9, DEEP)
		Blaze.front(d, hole, t, 4 + 14 * Ease.outCubic(Ease.at(g, 0, 0.4)), 6, 1 - Ease.at(g, 0.2, 0.5), TONE)
		if g < 0.26 then
			Blaze.fire(d, hole, t, { wide = 9, high = 16 * (1 - g / 0.3), seed = 3, tongues = if d.low then 4 else 8, smoke = 0.7, tone = TONE, light = 1.2 })
		end
	end
	-- the floor under them gets hot, then it is not a floor
	if t > 0.84 and t < HIT + 0.06 then
		local x = Ease.at(t, 0.84, 1.3)
		Blaze.veins(d, mid + UP * 0.3, 17, 1.5 * Ease.outCubic(x), { arms = 9, steps = 4, seed = 8, wide = 0.04, heat = 0.4 + 0.6 * x, t = t, tone = TONE, bare = d.low })
		G.rubble(d, mid + f.LookVector * 11, t - 1.02, 9, 2.2, 21, 7, FLAME)
		G.rubble(d, mid - f.LookVector * 11, t - 1.04, 9, 2.2, 21, 9, FLAME)
		local open = Ease.at(t, 1.0, 1.34)
		local bite = Ease.inCubic(Ease.at(t, 1.42, HIT))
		teeth(d, yaw, 15.5 - 3.5 * bite, if d.low then 8 else 14, 11, function(i: number): number
			return Ease.back(Ease.at(t, 0.98 + 0.012 * i, 1.2 + 0.012 * i))
		end, bite, 1)
		if open > 0 then
			for k, one in THROAT do
				d:post(CFrame.new(mid + UP * (0.24 + 0.05 * k) + f.LookVector * (-0.55 * k)), 29 * Ease.outCubic(open) * (1 - 0.105 * (k - 1)), 0.1, one, 1, "neon")
			end
			-- its throat
			local down = (yaw * CFrame.new(0, 0.4, 4)).Position
			for i = 1, if d.low then 4 else 9 do
				local own = t * 2.3 + i * 0.31
				local a = i * 2.4
				local r = 9 * math.sqrt(i / 9)
				Blaze.tongue(d, down + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r * 0.7), UP, 6.5 * open * (0.6 + 0.6 * Ease.rand(i + math.floor(own))), 0.1 + 0.8 * (own % 1), t, i * 2, TONE, i % 2 == 0)
			end
			d:emit("blaze", CFrame.new(down), Vector3.new(16, 1, 12), 2.2, 1.8 * open, TONE.pour)
			d:light(mid + UP * 6, HOT, 46, 1.5 * open)
		end
	end
	-- the light that shows us the two halves of it
	if t > 1.3 and t < SPEW + 0.1 then
		d:light((yaw * CFrame.new(-22, 19, -8)).Position, HOT, 46, 1.7)
		d:light((yaw * CFrame.new(-19, 5, 12)).Position, FLAME, 40, 1.6)
	end
	-- shut
	local h = t - HIT
	if h >= 0 then
		local held = 1 - Ease.at(t, SPEW - 0.02, SPEW + 0.04)
		if h < 0.9 then
			S.wave(d, CFrame.new(mid + UP * 0.8), Ease.at(h, 0, 0.42), 9, 44, 3.8, PALE, 0.9, EMBER)
			S.wave(d, CFrame.new(mid + UP * 13), Ease.at(h, 0, 0.26), 4, 27, 2.2, HOT, 0.8, DEEP)
			Blaze.front(d, mid + UP * 0.3, t, 10 + 22 * Ease.outCubic(Ease.at(h, 0, 0.5)), 7, 1 - Ease.at(h, 0.2, 0.5), TONE)
			G.rubble(d, mid, h, 16, 1.9, 34, 11, FLAME)
			for i = 1, if d.low then 2 else 5 do
				local a = i / 5 * TAU + 0.4
				d:sparks(mid + Vector3.new(math.cos(a) * 6, 5 + 2.2 * i, math.sin(a) * 6), h, { n = if d.low then 4 else 8, seed = i * 3, color = PALE, color2 = FLAME, up = Vector3.new(math.cos(a), 0.5, math.sin(a)), speed = 34, spread = 0.9, gravity = 34, size = 0.45, long = 4, life = 0.55 })
			end
		end
		if held > 0 then
			-- something inside is still burning, and it can not decide
			local beat = 0.5 + 0.5 * math.sin(t * 40)
			local swell = Ease.at(t, HIT + 0.08, SPEW)
			d:light(mid + UP * 8 - f.RightVector * 14, TONE.glow, 40, (0.7 + 0.9 * swell * beat) * held)
			d:light(mid + UP * 12 + f.LookVector * 12, HOT, 34, (0.5 + 1 * swell * beat) * held)
			for i = 1, if d.low then 2 else 6 do
				local own = t * 3 + i * 0.37
				local a = i / 6 * TAU
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				Blaze.tongue(d, mid + out * 6.4 + UP * (5 + 5 * Ease.rand(i)), out + UP * 0.5, 5.4 * swell * held, 0.1 + 0.6 * (own % 1), t, i * 3, TONE, true)
			end
			d:emit("mist", CFrame.new(mid + UP * 18), Vector3.new(4, 2, 4), 3, 1.6 * swell * held, TONE.edge)
			Blaze.fire(d, mid + UP * 0.3, t, { wide = 15, high = 5, seed = 4, tongues = if d.low then 4 else 9, smoke = 0.6, tone = TONE, light = 0 })
		end
	end
	-- and out again
	local z = t - SPEW
	if z >= 0 then
		local down = (yaw * CFrame.new(0, 0, 3)).Position
		Blaze.column(d, down, t, Ease.at(z, 0, 1.15), 8.6, 62, 3, not d.low, TONE)
		Blaze.blast(d, mid + UP * 6, z, 21, TONE)
		S.wave(d, CFrame.new(mid + UP * 1.2), Ease.at(z, 0, 0.5), 8, 46, 3.8, HOT, 0.9, EMBER)
		Blaze.front(d, mid + UP * 0.3, t, 6 + 24 * Ease.outCubic(Ease.at(z, 0, 0.55)), 8, 1 - Ease.at(z, 0.3, 0.66), TONE)
		G.rubble(d, mid, z, 16, 1.8, 36, 13, FLAME)
		-- what it spits lands all over the place
		for i = 1, if d.low then 4 else 9 do
			local a = i / 9 * TAU + 0.3
			local r = 13 + 11 * Ease.rand(i * 3)
			local to = mid + Vector3.new(math.cos(a), 0, math.sin(a)) * r
			local x = (z - 0.03 * (i % 3)) / (0.42 + 0.1 * Ease.rand(i))
			if x > 0 and x < 1 then
				lump(d, arc(mid + UP * 14, to, 15 + 5 * Ease.rand(i)), x, 2, t, i)
			elseif x >= 1 then
				Blaze.tongue(d, to, UP, 5 * (1 - Ease.at(t, 2.6, OVER)), 0.12 + 0.8 * ((t * 2 + i * 0.3) % 1), t, i, TONE, true)
			end
		end
		d:light(mid + UP * 16 + f.LookVector * 14, HOT, 80, 1.6 * (1 - Ease.at(z, 0.4, 0.8)))
	end
end

Maw["hellmaw.ultimate"] = {
	hit = HIT,
	length = OVER,
	blows = { 0 },
	scene = {
		realm = { sky = { "8A3014", "521618", "2E0F1E", "160A14" }, floor = { "241418" }, rim = "FF8A2E", things = sky },
		beast = body,
		camera = camera,
		dim = function(t: number): number
			return 0.1 * Ease.at(t, 0, 0.2) * (1 - Ease.at(t, SPEW - 0.1, SPEW))
		end,
		tint = function(t: number): (Color3, number)
			return hex("D2521C"), 0.07 * Ease.at(t, 0.9, 1.3) * (1 - Ease.at(t, 2.3, OVER))
		end,
	},
	draw = openJaw,
	stay = 5,
	-- the place it bit stays a mouth for a while: the teeth stand in a ring, and between them it burns
	after = function(d: D, t: number, c: any, depth: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		local long = if depth then depth.after else 5
		local r = if depth then depth.radius else 16
		local on = Ease.at(t, 0.9, 1.3) * (1 - Ease.at(t, long - 1, long))
		if on <= 0.02 then
			return
		end
		Blaze.field(d, mid, t, r, on, TONE, 0.6)
		local out = 1 - Ease.inCubic(Ease.at(t, long - 0.8, long - 0.1))
		teeth(d, CFrame.new(mid) * f.Rotation, r * 1.02, if d.low then 8 else 12, 6.4, function(i: number): number
			return Ease.back(Ease.at(t, 1 + 0.02 * i, 1.25 + 0.02 * i)) * out
		end, 0.62 + 0.06 * math.sin(t * 2.4), 0.6 + 0.3 * math.sin(t * 3))
	end,
	cues = {
		{ 0.0, "sound", "hellmaw.nest" }, { 0.02, "shake", 0.6 }, { 0.12, "sound", "hellmaw.roar" }, { 0.2, "vignette", 0.6, "1A0608" }, { 0.24, "sound", "hellmaw.venom" }, { 0.42, "split", 0.4 },
		{ DIVE, "sound", "hellmaw.swallow" }, { 0.56, "sound", "any.heave" }, { 0.7, "sound", "any.boom" }, { 0.7, "shake", 0.8 }, { 0.7, "split", 0.4 }, { 0.9, "sound", "any.dig" }, { 0.94, "shake", 0.6 },
		{ 1.0, "sound", "hellmaw.jaws" }, { 1.02, "shake", 0.7 }, { 1.38, "sound", "hush" }, { "hit", "sound", "hellmaw.bite" }, { "hit", "sound", "any.boom.big" }, { "hit", "sound", "hit.land.big" }, { "hit", "impact", 0.07 },
		{ "hit", "stop", 0.1 }, { "hit", "shake", 1.2 }, { "hit", "split", 0.9 }, { 1.74, "shake", 0.3 }, { 1.86, "shake", 0.5 }, { 1.7, "sound", "hellmaw.growl" }, { SPEW, "sound", "hellmaw.cry" }, { SPEW, "sound", "burst.S" }, { SPEW, "impact", 0.04 }, { SPEW, "shake", 1.1 },
		{ SPEW, "split", 0.8 }, { SPEW, "haze", 0.6 }, { SPEW + 0.2, "sound", "fire.crackle" },
	},
}

-- what goes on burning where it was. c.to, c.radius, c.time
Maw["hellmaw.linger"] = {
	length = function(c: any): number
		return (c.time or 6) + 0.4
	end,
	draw = function(d: D, t: number, c: any)
		local r, long = c.radius or 12, c.time or 6
		Blaze.field(d, c.to, t, r, Ease.at(t, 0, 0.4) * (1 - Ease.at(t, long - 0.6, long + 0.2)), TONE, 0.5)
	end,
	cues = { { 0, "sound", "fire.crackle" } },
}

-- ───── when you have to fight it ─────
-- the lane it will come along melts first
Maw["hellmaw.wild1"] = {
	length = function(c: any): number
		return c.hit + 1.2
	end,
	draw = function(d: D, t: number, c: any)
		local range, wide = c.attack.range or 32, c.attack.radius or 5
		local from: CFrame = if t < c.hit * 0.9 then c.root else (c.lane or c.root)
		if t < c.hit * 0.9 then
			c.lane = c.root
		end
		local h = t - c.hit
		local n = if d.low then 6 else 13
		for i = 1, n do
			local far = (i - 0.3) / n
			local x = Ease.at(t, c.hit * 0.5 * far, c.hit * 0.5 * far + 0.16) * (1 - Ease.at(h, 0.3 + 0.4 * far, 0.7 + 0.5 * far))
			if x > 0 then
				local cf = S.ground(c, (from * CFrame.new(1.1 * math.sin(i * 1.5), 0, -range * far)).Position, 0.06) * from.Rotation * CFrame.Angles(0, 0.55 * math.cos(i * 1.5), 0)
				d:box(cf, Vector3.new(wide * 0.5 * x, 0.06, range / n * 1.1), BLACK, 0.85 * x, "smooth")
				d:box(cf * CFrame.new(0, 0.05, 0), Vector3.new(wide * 0.22 * x, 0.06, range / n * 1.1), if h > 0 then HOT else EMBER, x)
				local burst = h - 0.16 * far
				if burst > 0 and burst < 0.6 then
					Blaze.tongue(d, cf.Position, UP, 6 * (1 - burst / 0.6), 0.1 + 0.8 * burst / 0.6, t, i, TONE, i % 2 == 0)
				end
			end
		end
		if h > -0.12 and h < 1.14 then
			local go = Ease.at(h, -0.08, 0.14)
			local at = from * CFrame.new(0, 3, -range * (0.2 + 0.75 * go))
			G.blow(d, c, at.Position, from.LookVector, h - 0.14, wide * 1.1, BLOW, 5)
			splash(d, c, S.ground(c, at.Position, 0.05).Position, h - 0.14, wide * 1.2, t, 6, 1)
		end
	end,
	cues = { { 0.05, "sound", "hellmaw.hiss" }, { "hit", "sound", "hellmaw.strike" }, { "hit", "sound", "hellmaw.bite" }, { "hit", "shake", 0.6 }, { "hit", "split", 0.4 } },
}
Maw["hellmaw.wild2"] = {
	length = spitEnd, draw = spit,
	cues = { { 0.08, "sound", "hellmaw.venom" }, { 0.5, "sound", "hellmaw.swallow" }, { "each", "sound", "any.boom" }, { "each", "shake", 0.4 }, { "last", "split", 0.4 } },
}
-- a mouth in the floor, only as large as the place it is meant for
Maw["hellmaw.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.6
	end,
	draw = function(d: D, t: number, c: any)
		local at: Vector3 = S.ground(c, S.hit(c, 1).at, 0).Position
		local r = c.attack.radius or 14
		local h = t - c.hit
		local yaw = CFrame.new(at) * c.root.Rotation
		local warm = Ease.at(t, 0.2, c.hit)
		Blaze.veins(d, at + UP * 0.2, r, 1.5 * warm, { arms = 8, steps = 3, seed = 8, heat = 0.3 + 0.7 * warm, alpha = 1 - Ease.at(h, 1.1, 1.6), t = t, tone = TONE, bare = d.low })
		-- the points show early: that is the warning
		local out = 0.24 * Ease.at(t, c.hit * 0.3, c.hit * 0.6) + 0.76 * Ease.outCubic(Ease.at(h, -0.16, 0))
		local down = 1 - Ease.inCubic(Ease.at(h, 0.9, 1.4))
		teeth(d, yaw, r * 0.96, if d.low then 8 else 12, r * 0.95, function(): number
			return out * down
		end, Ease.inCubic(Ease.at(h, -0.1, 0.02)), warm)
		if h < 0 then
			d:emit("embers", CFrame.new(at + UP * 2), Vector3.new(r * 1.4, 2, r * 1.4), 1.4, 2 * warm)
			d:light(at + UP * 3, TONE.glow, r * 2, warm)
			return
		end
		S.wave(d, CFrame.new(at + UP * 0.5), Ease.at(h, 0, 0.45), 3, r * 1.3, 2.6, HOT, 0.9, DEEP)
		G.blow(d, c, at + UP * 4, UP, h, r * 0.6, BLOW, 4)
		Blaze.blast(d, at + UP, h - 0.1, r * 0.9, TONE)
		Blaze.column(d, at, t, Ease.at(h, 0.1, 1.05), 4, 24, 3, false, TONE)
		Blaze.front(d, at + UP * 0.2, t, r * Ease.outCubic(Ease.at(h, 0.08, 0.4)), 6, 1 - Ease.at(h, 0.34, 0.76), TONE)
	end,
	cues = { { 0.1, "sound", "hellmaw.roar" }, { "hit", "sound", "hellmaw.jaws" }, { "hit", "sound", "any.boom.big" }, { "hit", "shake", 1 }, { "hit", "split", 0.7 }, { "hit", "haze", 0.4 } },
}

return Maw
