--!strict
-- Infernal Colossus, Legendary: its attacks in the fight and its ultimate. Its weapon is what they tied it down with. In the fight it
-- swings its own chain with a lump of iron at the end. In The Mountain Roars the hill on the horizon opens its eyes, tears its chains
-- out of the ground and hits with the right fist, with the left, and with both.
-- See archdrake.luau for how a file like this is read, Steps.luau for the ways of walking, Shapes.luau for the shapes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local G = require(script.Parent.Grimfx)
local Ease, Blaze = Kit.Ease, Kit.Blaze
type D = Kit.Draw

local hex = Color3.fromHex
local PALE, HOT, FLAME, EMBER, DEEP = hex("FFF0CC"), hex("FFC46A"), hex("FF8E22"), hex("CC4C10"), hex("5E2410")
local STONE, SHADE, ASHEN, IRON, STEEL = hex("4F433D"), hex("322925"), hex("7C6E63"), hex("4C4A53"), hex("75727E")
local UP = Vector3.new(0, 1, 0)
local TAU, HALF = 2 * math.pi, math.pi / 2
local TONE: any = {
	edge = { hex("8C3A10"), hex("4C2010"), hex("241613"), hex("100B0A") },
	body = { hex("FFD070"), hex("FF8E22"), hex("C24A10"), hex("38140A") },
	heart = { hex("FFF2CC"), hex("FFD070"), hex("FF8E22") },
	pour = { hex("FFD070"), hex("FF8E22"), hex("DC5A10"), hex("84280C"), hex("241613") },
	core = { hex("FFE2A0"), hex("FFAA40"), hex("EA6414"), hex("74240C"), hex("180E0C") },
	rise = { hex("FF8E22"), hex("DC5A10"), hex("8C3A10"), hex("4C2010") },
	shine = { hex("FFD88A"), hex("FFAA40"), hex("F4701C"), hex("C24A10") },
	glow = hex("FF8E22"),
	vein = { hex("40180A"), hex("CC4C10"), hex("FF9A32"), hex("FFE8B0") },
}
local BLOW: G.Blow = { hot = PALE, light = HOT, main = FLAME, deep = DEEP, points = 7, sparks = 16 }
local RUN: { Color3 } = { hex("FFD88A"), hex("FF9A32"), hex("D2540F"), hex("7A260C") }
local GLOW: { Color3 } = { hex("5E2A12"), hex("C2601C"), hex("C2601C"), hex("5E2A12") }
local DUST: { Color3 } = { hex("A08E7E"), hex("7C6E63"), hex("4F433D"), hex("322925") }
local LATE, ROUND = { 0, 0.9, 0.75 }, { 0, 0.9, 0.9, 0 }

local Col: { [string]: any } = {}

-- a chain. on: where it is, for 0 to 1. n links, each so thick. heat: how much of it glows, from its far end on
local function links(d: D, on: (number) -> Vector3, n: number, size: number, heat: number)
	local many = if d.low then math.ceil(n * 0.55) else n
	local last = on(0)
	for i = 1, many do
		local x = i / many
		local here = on(x)
		local way = here - last
		if way.Magnitude > 0.03 then
			local cf = CFrame.lookAt(last:Lerp(here, 0.5), here) * CFrame.Angles(0, 0, if i % 2 == 0 then HALF else 0)
			local long = way.Magnitude * 1.34
			local warm = math.clamp(heat * 1.6 - (1 - x) * 1.2, 0, 1)
			local color = (if i % 2 == 0 then IRON else STEEL):Lerp(if warm > 0.6 then HOT else FLAME, warm)
			local mat = if warm > 0.55 then nil else "metal"
			if d.low then
				d:box(cf, Vector3.new(size, size * 0.34, long), color, 1, mat)
			else
				d:box(cf * CFrame.new(size * 0.36, 0, 0), Vector3.new(size * 0.27, size * 0.32, long), color, 1, mat)
				d:box(cf * CFrame.new(size * -0.36, 0, 0), Vector3.new(size * 0.27, size * 0.32, long), color, 1, mat)
				if n < 16 then
					d:box(cf * CFrame.new(0, 0, long * 0.42), Vector3.new(size * 0.9, size * 0.32, size * 0.27), color, 1, mat)
				end
			end
		end
		last = here
	end
end

-- the lump of iron at its end, with bent spikes
local function weight(d: D, at: Vector3, size: number, t: number, heat: number)
	local cf = CFrame.new(at) * CFrame.Angles(t * 11, t * 7, 0)
	d:box(cf, Vector3.new(size, size * 0.86, size * 0.92), IRON:Lerp(EMBER, 0.4 * heat), 1, "metal")
	d:box(cf * CFrame.Angles(0.78, 0.4, 0.78), Vector3.new(size * 0.84, size * 0.8, size * 0.84), SHADE:Lerp(FLAME, 0.5 * heat), 1, "metal")
	d:box(cf, Vector3.new(size * 1.03, size * 0.16, size * 0.96), HOT, 0.4 + 0.6 * heat)
	for i = 1, if d.low then 3 else 6 do
		local a = i * 2.4
		d:cone(cf * CFrame.Angles(a, a * 0.7, 0) * CFrame.new(0, size * 0.36, 0), size * 0.2, size * 0.62, STEEL:Lerp(FLAME, 0.6 * heat), 1, "metal")
	end
end

-- slabs of the floor get up where the blow goes through and lie down again
local function slabs(d: D, floor: Vector3, h: number, r: number, seed: number, size: number, rows: number)
	if h < 0 or h > 1.2 then
		return
	end
	for row = 1, rows do
		local far = r * (0.24 + 0.72 * row / rows)
		local when = 0.02 + 0.09 * row
		local up = Ease.outCubic(Ease.at(h, when, when + 0.11)) * (1 - Ease.inCubic(Ease.at(h, when + 0.26, when + 0.62)))
		if up > 0.02 then
			local n = if d.low then 5 else 6 + 2 * row
			for i = 1, n do
				local e = Ease.rand(i * 3.1 + row * 7 + seed)
				local a = (i + 0.4 * e) / n * TAU + seed
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				local w = size * (0.8 + 0.5 * e) * (0.75 + 0.25 * row / rows)
				local cf = CFrame.lookAt(floor + out * far * (0.94 + 0.12 * e), floor) * CFrame.Angles(math.rad(16 + 34 * up), 0, 0.3 * (e - 0.5))
				d:box(cf * CFrame.new(0, w * (1.1 * up - 0.78), 0), Vector3.new(w * 1.15, w * 1.7, w * 0.42), if i % 3 == 0 then ASHEN elseif i % 2 == 0 then STONE else SHADE, 1, "basalt")
				if i % 2 == 0 and not d.low then
					d:box(cf * CFrame.new(0, w * (1.1 * up - 0.95), -w * 0.2), Vector3.new(w * 0.86, w * 0.5, w * 0.1), FLAME, 0.9 * up)
				end
			end
		end
	end
end

-- the ground takes a blow
local function quake(d: D, c: any, floor: Vector3, h: number, r: number, t: number, seed: number)
	if h < 0 then
		local x = 1 + h / 0.6
		if x > 0 then
			Blaze.veins(d, floor + UP * 0.05, r * 0.62, 0.6 * x, { arms = 6, steps = 2, seed = seed + 2, heat = 0.6, t = t, tone = TONE, bare = true })
			d:emit("dust", CFrame.new(floor + UP * 0.2), Vector3.new(r, 0.3, r), 1.2, 1.4 * x)
		end
		return
	elseif h > 1.5 then
		return
	end
	S.wave(d, CFrame.new(floor + UP * 0.5), Ease.at(h, 0, 0.46), 2, r * 1.2, 2, HOT, 0.8, DEEP)
	Blaze.veins(d, floor + UP * 0.06, r, 1.4 * Ease.outCubic(Ease.at(h, 0, 0.2)), { arms = 7, steps = 3, seed = seed + 2, heat = 1 - 0.75 * Ease.at(h, 0.1, 1.4), alpha = 1 - Ease.at(h, 1, 1.5), t = t, tone = TONE, bare = d.low })
	slabs(d, floor, h, r, seed, r * 0.2, if d.low then 1 else 2)
	G.rubble(d, floor, h, 10, r * 0.1, 20, seed, FLAME)
	d:emit("dust", CFrame.new(floor + UP * 0.6), Vector3.new(r * 1.4, 0.8, r * 1.4), 2, 4 * (1 - Ease.at(h, 0, 0.6)), DUST)
	Blaze.blast(d, floor + UP * 0.8, h, r * 0.42, TONE)
	G.blow(d, c, floor + UP * 1.4, UP, h, r * 0.4, BLOW, seed)
end

-- a lump of lava out of the crater
local function bomb(d: D, a: Vector3, b: Vector3, high: number, x: number, size: number, t: number, seed: number)
	if x <= 0 or x >= 1.5 then
		return
	end
	local function on(k: number): Vector3
		return a:Lerp(b, k) + UP * high * 4 * k * (1 - k)
	end
	if x < 1 then
		local here = on(x)
		d:box(CFrame.new(here) * CFrame.Angles(t * 8 + seed, t * 6, seed), Vector3.one * size, SHADE, 1, "basalt")
		d:ball(here, Vector3.one * size * 1.12, HOT, 1)
		d:lick(on(math.max(0, x - 0.24)), on(math.max(0, x - 0.16)), on(math.max(0, x - 0.08)), here, 0.2, size * 1.3, RUN, LATE, 0.95, "soft")
	else
		local own = (x - 1) / 0.5
		Blaze.tongue(d, b, UP, size * 3.2 * (1 - own), 0.1 + 0.8 * own, t, seed, TONE, true)
		G.rubble(d, b, own * 0.6, 4, size * 0.4, 12, seed, FLAME)
	end
end

-- ───── between attacks: it walks round them, and it is never in a hurry ─────
Col["colossus.fight"] = {
	length = 1e9,
	clip = "run",
	move = G.prowl({ beat = 3.6, near = 11, far = 16, wide = 86 }),
}

-- ───── Iron Fist: the chain goes out, and there is something at its end ─────
local function flail(d: D, t: number, c: any, at: Vector3, size: number)
	local hand: Vector3 = c.socket("ClawR").Position
	local h = t - c.hit
	local out, back = Ease.at(t, c.hit - 0.24, c.hit), Ease.at(h, 0.2, 0.56)
	if out > 0 and back < 1 then
		local x = if h < 0 then out * out else 1 - Ease.smooth(back)
		local way = at - hand
		local side = way:Cross(UP)
		side = if side.Magnitude > 0.1 then side.Unit else Vector3.new(1, 0, 0)
		local bow = 5.5 * (1 - out) + 1.6 * back
		local function on(k: number): Vector3
			return hand + way * k * x + side * bow * math.sin(k * math.pi) + UP * (0.7 * math.sin(k * 11 - t * 26) * back - 1.2 * math.sin(k * math.pi) * (1 - back))
		end
		local heat = if h < 0 then 0.35 + 0.4 * out else 1 - 0.8 * Ease.at(h, 0, 0.4)
		links(d, on, 11, size * 0.42, heat)
		weight(d, on(1), size, t, heat)
		if h < 0.05 then
			d:lick(on(0.35), on(0.6), on(0.82), on(1), 0.2, size * 1.6, RUN, LATE, 0.9 * out, "soft")
		end
	end
end
Col["colossus.basic"] = {
	length = function(c: any): number
		return c.hit + 1.1
	end,
	move = Steps.behind(16, 66, 11, 0.5),
	draw = function(d: D, t: number, c: any)
		local at = S.chest(c.target())
		local h = t - c.hit
		flail(d, t, c, at, 1.7)
		G.blow(d, c, at, (at - c.root.Position).Unit, h, 5.6, BLOW, 4)
		local floor = S.ground(c, at, 0.05).Position
		if h > 0 and h < 1.1 then
			Blaze.veins(d, floor, 4.6, 1.3 * Ease.outCubic(Ease.at(h, 0, 0.16)), { arms = 5, steps = 2, seed = 3, heat = 1 - 0.7 * Ease.at(h, 0, 1), alpha = 1 - Ease.at(h, 0.6, 1.1), t = t, tone = TONE, bare = true })
			if not d.low then
				slabs(d, floor, h, 4.4, 3, 1.1, 1)
			end
			G.rubble(d, floor, h, 7, 0.6, 15, 3, FLAME)
		end
	end,
	cues = { { 0.02, "sound", "colossus.chain" }, { "hit", "sound", "colossus.fist" }, { "hit", "shake", 0.4 }, { "hit", "burst" }, { "last", "split", 0.24 } },
}

-- ───── Chain Quake: first it roars, then both chains come down, one after the other ─────
local function chainQuake(d: D, t: number, c: any)
	-- the roar can be seen
	local r = Ease.at(t, 0.3, 0.72)
	if r > 0 and r < 1 then
		local mouth: CFrame = c.socket("Mouth")
		for k = 0, if d.low then 0 else 2 do
			S.wave(d, mouth * CFrame.new(0, 0, -1) * CFrame.Angles(HALF, 0, 0), math.clamp(r * 1.5 - 0.25 * k, 0, 1), 0.6, 7, 0.7, HOT, 0.6, EMBER)
		end
		Blaze.blast(d, c.socket("Crater").Position, t - 0.34, 3.4, TONE)
	end
	for i = 1, c.attack.count or 2 do
		local when, spot = G.lands(c, i)
		local floor: Vector3 = S.ground(c, spot, 0.05).Position
		local h = t - when
		quake(d, c, floor, h, (c.attack.radius or 14) * (0.78 + 0.12 * i), t, i * 2)
		-- the chain itself, a bow in the air, then flat on the ground
		if h > -0.26 and h < 0.62 then
			local hand: Vector3 = c.socket(if i % 2 == 1 then "ClawR" else "ClawL").Position
			local fall, gone = Ease.inCubic(Ease.at(h, -0.26, 0)), Ease.at(h, 0.3, 0.62)
			local over = floor + (floor - hand) * 0.12
			links(d, function(k: number): Vector3
				local far = k * (1 - gone)
				local at = hand:Lerp(over, far)
				return Vector3.new(at.X, math.max(floor.Y + 0.35, at.Y), at.Z) + UP * 13 * (1 - fall) * math.sin(math.min(1, far * 1.1) * HALF) * (if far > 0 then 1 else 0)
			end, if d.low then 14 else 18, 0.85, if h < 0 then 0.5 else 1.1 - Ease.at(h, 0, 0.5))
		end
	end
end
local function chainEnd(c: any): number
	return c.hit + ((c.attack.count or 2) - 1) * (c.attack.gap or 0.6) + 1.5
end
Col["colossus.special"] = {
	length = chainEnd,
	move = Steps.behind(6, 48, 13, 0.7),
	draw = chainQuake,
	cues = {
		{ 0.1, "sound", "colossus.roar" }, { 0.36, "shake", 0.3 }, { 0.36, "split", 0.3 }, { 0.6, "sound", "colossus.chains" }, { "each", "sound", "colossus.fist" }, { "each", "sound", "any.boom" }, { "each", "shake", 0.7 },
		{ "each", "haze", 0.2 }, { "last", "split", 0.5 }, { "last", "sound", "colossus.stones" },
	},
}

-- ───── The Mountain Roars ─────
-- 0.0 there is a hill on the horizon, and it smokes. 0.36 it opens its eyes. 0.96 the first chain tears, 1.12 the others. 1.34 it roars.
-- 2.0 the right fist, 2.5 the left, 3.1 both
local HIT, OVER = 2.0, 3.7
local BLOWS = { 0, 0.5, 1.1 }
local GIANT, FAR = 4.6, 25.5
-- where the chains go into the ground: which hand, across, along, and when it tears
local ANCHORS = { { "ClawR", 15, 1, 0.94 }, { "ClawL", -15, 1, 1.1 }, { "ClawR", 9, 11, 1.0 }, { "ClawL", -9, 11, 1.14 } }

local function ridge(d: D, t: number, c: any)
	local place = c.realm
	if not place then
		return
	end
	local Realm = Kit.Realm
	if place.open > 0.05 then
		local spot, reach = Realm.blot(place, place.open)
		d:post(CFrame.new(spot + UP * 0.1), math.max(1, reach * 2 - 5), 0.24, hex("2C2320"), 1, "basalt")
	end
	-- pillars of basalt all round, like the pipes of an organ
	local eye = d.eye.Position
	local n = if d.low then 16 else 34
	for i = 1, n do
		local e = Ease.rand(i * 3.3)
		local a = (i - 0.5) / n * 360
		local foot = Realm.edge(place, a, -2, 3 + 5 * Ease.rand(i * 1.7))
		if (foot.Position - eye).Magnitude > 30 then
			local behind = math.abs((a + 180) % 360 - 180) -- 180 is the place behind it: there they stay low
			local high = (8 + 20 * e * e + 7 * math.sin(i * 0.9)) * (if behind > 150 then 0.5 else 1) * place.sky
			if high > 1 then
				local w = place.radius * TAU / n * (0.62 + 0.3 * Ease.rand(i * 5.1))
				d:box(foot * CFrame.new(0, high / 2, 0) * CFrame.Angles(0, e * 1.4, 0), Vector3.new(w, high, w), if i % 3 == 0 then hex("2A211E") else hex("1C1614"), 1, "basalt")
				if i % 4 == 1 then
					d:box(foot * CFrame.new(0, high * 0.42, -w * 0.62), Vector3.new(0.5, high * 0.7, 0.3), EMBER, 0.8 * place.sky)
				end
			end
		end
	end
	-- the sky behind them burns low
	for i = 0, 3 do
		local a = i * 90 + 45
		local function spot(turn: number): Vector3
			return Realm.edge(place, a + turn, 14, 3).Position
		end
		d:lick(spot(-52), spot(-18), spot(18), spot(52), 46, 46, GLOW, ROUND, 0.9 * place.sky, "soft")
	end
	-- its own smoke hangs behind it and is lit from below, so that it never stands black in front of black
	local up = Ease.at(t, 0.5, 1.2) * place.sky
	if up > 0 then
		local low, top = Realm.edge(place, 180, 4, 6).Position, Realm.edge(place, 180, 66, 6).Position
		d:lick(low, low:Lerp(top, 0.33), low:Lerp(top, 0.66), top, 78, 60, GLOW, ROUND, 0.85 * up, "soft")
	end
	-- and while we look from the side, the wall across from us burns higher
	local show = Ease.at(t, 1.84, 1.94) * (1 - Ease.at(t, 2.96, 3.06))
	if show > 0 then
		local a = if (Realm.edge(place, 90, 10, 3).Position - eye).Magnitude > (Realm.edge(place, 270, 10, 3).Position - eye).Magnitude then 90 else 270
		local function far(turn: number): Vector3
			return Realm.edge(place, a + turn, 30, 2).Position
		end
		d:lick(far(-60), far(-20), far(20), far(60), 74, 74, GLOW, ROUND, 0.95 * show, "soft")
	end
	d:emit("ash", place.at * CFrame.new(0, 26, 0), Vector3.new(80, 40, 80), 1.6, 3 * place.sky)
	d:light(place.at.Position + UP * 32 + place.at.LookVector * -22, TONE.glow, 100, 1.3 * place.sky)
end

local function body(t: number, c: any): (CFrame, number)
	local f = Steps.stage(c)
	local up = Ease.smooth(Ease.at(t, 0.5, 1.28))
	local down = Ease.inCubic(Ease.at(t, 3.46, OVER))
	local jolt = if t < 1.3 and t > 0.4 then 0.24 * math.sin(t * 70) else 0
	return f * CFrame.new(jolt, -8.6 * (1 - up) - 46 * down, FAR), GIANT
end

local function camera(t: number, c: any): (Vector3, Vector3, number, number?)
	local f = Steps.stage(c)
	local function at(x: number, y: number, z: number): Vector3
		return (f * CFrame.new(x, y, z)).Position
	end
	if t < 0.62 then
		-- they stand in front of a hill. Then the hill looks at them
		local x = Ease.smooth(Ease.at(t, 0, 0.62))
		return at(-11 + 6 * x, 3.4, -25 + 5 * x), at(0, 9 + 3 * x, 22), 62 - 6 * x, math.rad(3 - 3 * x)
	elseif t < 1.34 then
		local x = Ease.smooth(Ease.at(t, 0.62, 1.34))
		return at(12 - 5 * x, 2.2 + x, -17 - 4 * x), at(0, 12 + 13 * x, 20), 74, math.rad(-5 + 7 * x)
	elseif t < 1.9 then
		-- from down there
		local x = Ease.smooth(Ease.at(t, 1.34, 1.9))
		return at(-10 + 3 * x, 3.6, -17 - 2 * x), at(1, 21 + 6 * x, 14), 80, math.rad(4 - 7 * x)
	elseif t < 3.0 then
		-- from the side: that is how large the fist is
		local x = Ease.at(t, 1.9, 3.0)
		return at(-47 - 4 * x, 11 + 3 * x, -14 - 3 * x), at(0, 17 + 3 * x, 9), 74, math.rad(-3 + 3 * x)
	end
	local x = Ease.outCubic(Ease.at(t, 3.0, 3.6))
	return at(-13 - 4 * x, 7 + 5 * x, -36 - 9 * x), at(0, 19 + 5 * x, 14), 76, math.rad(3 - 3 * x)
end

local function mountain(d: D, t: number, c: any)
	local f = Steps.stage(c)
	local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
	local yaw = CFrame.new(mid) * f.Rotation
	local foot = (yaw * CFrame.new(0, 0, FAR - 2)).Position
	local crater: Vector3 = c.socket("Crater").Position
	-- the hill smokes
	local fire = 0.5 + 0.7 * Ease.at(t, 0.9, 1.3) + 1.3 * Ease.at(t, 3.05, 3.15)
	for i = 1, if d.low then 2 else 5 do
		local own = t * 1.9 + i * 0.37
		local a = i * 2.4
		Blaze.tongue(d, crater + Vector3.new(math.sin(a), -0.6, math.cos(a)) * 1.8, UP + Vector3.new(0.2 * math.sin(a), 0, 0.2 * math.cos(a)), 11 * fire, 0.1 + 0.8 * (own % 1), t, i * 3 + math.floor(own), TONE, i > 3)
	end
	d:emit("soot", CFrame.new(crater + UP * 3), Vector3.new(4, 2, 4), 5, 2)
	d:emit("embers", CFrame.new(crater), Vector3.new(5, 3, 5), 2, 2.4)
	d:light(crater + UP * 5, TONE.glow, 40, 1.2)
	-- light in front of it, so that every slab can be seen
	d:light((yaw * CFrame.new(-17, 20, FAR - 20)).Position, HOT, 54, 1.7)
	d:light((yaw * CFrame.new(19, 34, FAR - 17)).Position, HOT, 54, 1.5)
	-- it gets up, and what lay on it falls down
	local g = Ease.at(t, 0.44, 1.3)
	if g > 0 and g < 1 then
		G.rubble(d, foot - f.RightVector * 9 + UP * 6, t - 0.5, 9, 3, 17, 3, FLAME)
		G.rubble(d, foot + f.RightVector * 9 + UP * 6, t - 0.6, 9, 3, 17, 5, FLAME)
		G.rubble(d, foot + UP * 12, t - 0.72, 10, 2.4, 20, 7)
		d:emit("dust", CFrame.new(foot + UP), Vector3.new(34, 2, 14), 6, 5 * (1 - g), DUST)
		slabs(d, foot, (t - 0.46) * 0.8, 19, 4, 5, 2)
	end
	if t < 1.6 then
		Blaze.veins(d, foot + UP * 0.3, 21, 1.4 * Ease.outCubic(Ease.at(t, 0.4, 0.9)), { arms = 9, steps = 3, seed = 5, heat = 0.9, alpha = 1 - Ease.at(t, 1.35, 1.6), t = t, tone = TONE, bare = d.low })
	end
	-- the chains, tight, tighter, gone
	for i, one in ANCHORS do
		local at: Vector3 = (yaw * CFrame.new(one[2] :: number, 0.3, one[3] :: number)).Position
		local tear = one[4] :: number
		local hand: Vector3 = c.socket(one[1] :: string).Position
		local gone = Ease.at(t, tear, tear + 0.42)
		local pull = Ease.at(t, 0.4, tear)
		if gone < 1 and not (d.low and i > 2) then
			local shiver = 0.5 * pull * math.sin(t * 90 + i)
			local reach = 1 - Ease.smooth(gone)
			links(d, function(k: number): Vector3
				local base = hand:Lerp(at, k * reach)
				local whip = if gone > 0 then 9 * math.sin(k * 2.6) * gone * (1 - gone * 0.4) else 0
				return base + UP * (whip - 3 * (1 - pull) * math.sin(k * math.pi)) + f.RightVector * shiver * math.sin(k * math.pi)
			end, 15, 1.7, 0.2 + 0.75 * pull)
		end
		if t < tear + 0.2 then -- the ring that holds it
			G.stone(d, CFrame.new(at) * f.Rotation, 2.6, 3 * (1 - 0.5 * pull), 1, 0, HOT, i)
		end
		local b = t - tear
		if b > 0 then
			G.rubble(d, at, b, 8, 1.6, 24, i, FLAME)
			slabs(d, at, b, 6, i, 2.6, 1)
			Blaze.blast(d, at + UP, b, 8, TONE)
		end
	end
	-- the roar can be seen
	for k = 0, if d.low then 0 else 2 do
		local x = Ease.at(t, 1.34 + 0.09 * k, 1.8 + 0.09 * k)
		if x > 0 and x < 1 then
			S.wave(d, CFrame.new(c.socket("Mouth").Position) * f.Rotation * CFrame.new(0, 0, -5) * CFrame.Angles(HALF, 0, 0), x, 3, 30, 2.4, HOT, 0.55, EMBER)
		end
	end
	-- the ground under them is afraid
	if t > 1.4 and t < HIT then
		Blaze.veins(d, mid + UP * 0.2, 12, 0.7 * Ease.at(t, 1.4, HIT), { arms = 7, steps = 3, seed = 9, heat = 0.7, t = t, tone = TONE, bare = true })
	end
	for i, late in BLOWS do
		local h = t - HIT - late
		if h >= 0 and h < 1.6 then
			local last = i == #BLOWS
			local at = (yaw * CFrame.new(if last then 0 elseif i == 1 then 3.4 else -3.4, 0, 0)).Position
			local size = if last then 1.3 else 0.85 + 0.12 * i
			S.wave(d, CFrame.new(at + UP * 0.9), Ease.at(h, 0, 0.46), 6, 40 * size, 3.6, HOT, 0.85, DEEP)
			slabs(d, at, h, 26 * size, i * 3, 5 * size, if d.low then 1 else 3)
			G.rubble(d, at, h, 16, 2.2 * size, 33 * size, i * 5, FLAME)
			Blaze.blast(d, at + UP * 2.5, h, 15 * size, TONE)
			d:emit("dust", CFrame.new(at + UP * 1.5), Vector3.new(30, 3, 30), 6, 6 * (1 - Ease.at(h, 0, 0.4)), DUST)
			for k = 1, if d.low then 2 else 5 do
				local a = k / 5 * TAU + i
				d:sparks(at + Vector3.new(math.cos(a) * 6, 3, math.sin(a) * 6), h, { n = if d.low then 4 else 9, seed = i * 9 + k, color = PALE, color2 = FLAME, up = Vector3.new(math.cos(a), 0.8, math.sin(a)), speed = 36, spread = 0.8, gravity = 40, size = 0.5, long = 3, life = 0.7 })
			end
			d:light(at + UP * 9 - f.LookVector * -9, HOT, 52, 1.6 * (1 - Ease.at(h, 0.1, 0.45)))
		end
	end
	-- what is under the floor wants to come up
	if t >= HIT then
		local open = 0.75 * Ease.outCubic(Ease.at(t, HIT, 2.12)) + 0.35 * Ease.outCubic(Ease.at(t, 2.5, 2.62)) + 0.4 * Ease.outCubic(Ease.at(t, 3.1, 3.2))
		Blaze.veins(d, mid + UP * 0.34, 25, open, { arms = 9, steps = 4, seed = 9, heat = 0.7 + 0.3 * Ease.at(t, 3.1, 3.2), alpha = 1 - Ease.at(t, 3.5, OVER), t = t, tone = TONE, bare = d.low })
	end
	-- and now the mountain does what mountains do
	local z = t - HIT - BLOWS[3]
	if z >= 0 then
		Blaze.column(d, crater, t, Ease.at(z, 0, 0.75), 6.5, 40, 5, not d.low, TONE)
		Blaze.front(d, mid + UP * 0.4, t, 8 + 24 * Ease.outCubic(Ease.at(z, 0, 0.5)), 8, 1 - Ease.at(z, 0.26, 0.6), TONE)
		for i = 1, if d.low then 5 else 11 do
			local a = i / 11 * TAU + 0.5
			local r = 14 + 15 * Ease.rand(i * 3)
			bomb(d, crater, mid + Vector3.new(math.cos(a), 0, math.sin(a)) * r, 13 + 7 * Ease.rand(i), (z - 0.02 * (i % 4)) / (0.42 + 0.12 * Ease.rand(i * 5)), 2.4, t, i)
		end
		for k = 0, if d.low then 0 else 2 do
			local x = Ease.at(z, 0.2 + 0.08 * k, 0.58 + 0.08 * k)
			if x > 0 and x < 1 then
				S.wave(d, CFrame.new(c.socket("Mouth").Position) * f.Rotation * CFrame.new(0, 0, -5) * CFrame.Angles(HALF, 0, 0), x, 3, 34, 2.6, PALE, 0.5, EMBER)
			end
		end
		d:light(crater + UP * 12 + f.LookVector * 10, HOT, 80, 1.6 * (1 - Ease.at(z, 0.3, 0.6)))
	end
end

Col["colossus.ultimate"] = {
	hit = HIT,
	length = OVER,
	blows = BLOWS,
	scene = {
		realm = { sky = { "8A4A1E", "4C2614", "2A1713", "15100F" }, floor = { "2C2320" }, rim = "FF9A32", things = ridge },
		beast = body,
		camera = camera,
		dim = function(t: number): number
			return 0.08 * Ease.at(t, 0, 0.2) * (1 - Ease.at(t, 1.9, HIT))
		end,
		tint = function(t: number): (Color3, number)
			return hex("D2741C"), 0.06 * Ease.at(t, 1.9, 2.1) * (1 - Ease.at(t, 3.4, OVER))
		end,
	},
	draw = mountain,
	stay = 8,
	-- a hole, broken floor all round it, and the ends of its chains
	after = function(d: D, t: number, c: any, depth: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		local long = if depth then depth.after else 8
		local r = if depth then depth.radius else 20
		local now = t - (BLOWS[3] - 0.1)
		if now <= 0 then
			return
		end
		Blaze.crater(d, mid, now, r * 0.42, long - 1, 5, TONE, not d.low)
		local on = Ease.at(now, 0.1, 0.5) * (1 - Ease.at(t, long - 1.4, long - 0.2))
		Blaze.field(d, mid, t, r, on * 0.9, TONE, 0.4)
		for i, one in ANCHORS do
			if d.low and i > 2 then
				break
			end
			local a = i * 1.57 + 0.6
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			local foot = mid + out * r * 0.78
			local side = out:Cross(UP)
			local high = 5.5 * Ease.outCubic(Ease.at(now, 0.05 * i, 0.3 + 0.05 * i)) * (1 - Ease.inCubic(Ease.at(t, long - 1.2, long - 0.3)))
			if high > 0.4 then
				links(d, function(k: number): Vector3
					return foot + UP * high * math.sin(k * 2.5) + side * 5 * k * k + out * 0.4 * math.sin(k * 5 + t * 1.4)
				end, 9, 0.95, 1.1 - 0.9 * Ease.at(now, 0.4, long * 0.7))
			end
		end
	end,
	cues = {
		{ 0.0, "sound", "colossus.rumble" }, { 0.04, "shake", 0.4 }, { 0.2, "vignette", 0.6, "1C100A" }, { 0.36, "sound", "colossus.growl" }, { 0.46, "sound", "colossus.grind" }, { 0.5, "shake", 0.8 }, { 0.5, "sound", "any.dig" },
		{ 0.94, "sound", "colossus.chain" }, { 0.94, "shake", 0.7 }, { 0.94, "split", 0.4 }, { 1.1, "sound", "colossus.chains" }, { 1.1, "shake", 0.8 }, { 1.12, "sound", "any.boom" }, { 1.34, "sound", "colossus.roar" }, { 1.36, "shake", 0.7 }, { 1.36, "split", 0.7 },
		{ 1.4, "haze", 0.4 }, { 1.78, "sound", "hush" }, { 1.9, "sound", "colossus.quake" }, { "hit", "sound", "colossus.fist" }, { "hit", "sound", "any.boom.big" }, { "hit", "impact", 0.06 }, { "hit", "stop", 0.08 }, { "hit", "shake", 1.2 }, { "hit", "split", 0.8 },
		{ 2.5, "sound", "colossus.fist" }, { 2.5, "sound", "hit.land.big" }, { 2.5, "shake", 1.3 }, { 2.5, "split", 0.8 }, { 2.5, "impact", 0.04 }, { 3.1, "sound", "any.boom.big" }, { 3.1, "sound", "burst.S" }, { 3.1, "impact", 0.06 }, { 3.1, "stop", 0.08 },
		{ 3.1, "shake", 1.6 }, { 3.1, "split", 1 }, { 3.12, "haze", 0.8 }, { 3.24, "sound", "colossus.cry" }, { 3.4, "sound", "colossus.stones" }, { 3.4, "sound", "fire.crackle" },
	},
}

-- the hole it leaves. c.to, c.radius, c.time
Col["colossus.linger"] = {
	length = function(c: any): number
		return (c.time or 6) + 0.4
	end,
	draw = function(d: D, t: number, c: any)
		local r, long = c.radius or 12, c.time or 6
		Blaze.crater(d, c.to, t, r * 0.4, long, 3, TONE, not d.low)
		if not d.low then
			Blaze.field(d, c.to, t, r, 0.9 * Ease.at(t, 0, 0.4) * (1 - Ease.at(t, long - 0.6, long + 0.2)), TONE, 0.4)
		end
	end,
	cues = { { 0, "sound", "fire.crackle" } },
}

-- ───── when you have to fight it ─────
Col["colossus.wild1"] = {
	length = function(c: any): number
		return c.hit + 1.5
	end,
	draw = function(d: D, t: number, c: any)
		local at: Vector3 = S.ground(c, S.hit(c, 1).at, 0.05).Position
		local h = t - c.hit
		quake(d, c, at, h, c.attack.radius or 8, t, 3)
		flail(d, t, c, at + UP * 1.2, 2.2)
	end,
	cues = { { 0.05, "sound", "colossus.growl" }, { 0.4, "sound", "colossus.chain" }, { "hit", "sound", "colossus.fist" }, { "hit", "sound", "any.boom" }, { "hit", "shake", 0.8 }, { "hit", "split", 0.4 } },
}
Col["colossus.wild2"] = {
	length = chainEnd, draw = chainQuake,
	cues = { { 0.1, "sound", "colossus.roar" }, { 0.6, "sound", "colossus.chains" }, { "each", "sound", "colossus.fist" }, { "each", "sound", "any.boom" }, { "each", "shake", 0.7 }, { "last", "split", 0.5 } },
}
-- the whole mountain, as large as the place it is meant for
Col["colossus.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.7
	end,
	draw = function(d: D, t: number, c: any)
		local at: Vector3 = S.ground(c, S.hit(c, 1).at, 0.05).Position
		local r = c.attack.radius or 17
		local h = t - c.hit
		local warm = Ease.at(t, 0.3, c.hit)
		if h < 0 then
			Blaze.veins(d, at + UP * 0.1, r, 1.1 * warm, { arms = 9, steps = 3, seed = 6, heat = 0.3 + 0.6 * warm, t = t, tone = TONE, bare = d.low })
			d:emit("dust", CFrame.new(at + UP * 0.3), Vector3.new(r * 1.5, 0.4, r * 1.5), 1.6, 2.4 * warm, DUST)
			d:light(at + UP * 3, TONE.glow, r * 2, warm)
			return
		end
		quake(d, c, at, h, r, t, 4)
		slabs(d, at, h - 0.06, r * 1.02, 8, r * 0.24, 1)
		local crater: Vector3 = c.socket("Crater").Position
		Blaze.column(d, crater, t, Ease.at(h, 0.04, 0.95), 2.4, 17, 3, false, TONE)
		for i = 1, if d.low then 3 else 7 do
			local a = i / 7 * TAU
			bomb(d, crater, at + Vector3.new(math.cos(a), 0, math.sin(a)) * r * (0.55 + 0.4 * Ease.rand(i)), 9, (h - 0.05 * (i % 3)) / 0.7, 1.3, t, i)
		end
	end,
	cues = { { 0.1, "sound", "colossus.rumble" }, { 0.5, "sound", "colossus.roar" }, { "hit", "sound", "colossus.fist" }, { "hit", "sound", "any.boom.big" }, { "hit", "shake", 1.2 }, { "hit", "split", 0.8 }, { "hit", "haze", 0.4 }, { "last", "sound", "colossus.stones" } },
}

return Col
