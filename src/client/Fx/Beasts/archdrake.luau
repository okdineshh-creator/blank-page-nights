--!strict
-- Crimson Archfiend Drake's attacks: Crimson Breath, Shed Flame and The Red Sky, and the three it uses as a wild beast.
-- Its fire is dark red and heavy. It comes out of its throat, off its wings, and in the end the sky itself burns down like a
-- page, the drake falls out of the hole crown first, and nine horns stand up around everybody who is still there.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local G = require(script.Parent.Grimfx)
local Ease, Draw, Blaze = Kit.Ease, Kit.Draw, Kit.Blaze
type D = Kit.Draw

local hex = Color3.fromHex
local PALE, HOT, FLAME, CRIMSON, DEEP = hex("FFE0A8"), hex("FFB65A"), hex("F0481C"), hex("B3121C"), hex("5C0812")
local BLACK, IRON, GOLD = hex("120A0C"), hex("241316"), hex("D9A441")
local UP = Vector3.new(0, 1, 0)
local TAU, HALF = 2 * math.pi, math.pi / 2
local TONE: any = {
	edge = { hex("9A0F18"), hex("5C0812"), hex("22060C"), hex("0E0508") },
	body = { hex("FFB04C"), hex("F0481C"), hex("A30E18"), hex("30040A") },
	heart = { hex("FFE9BC"), hex("FFB65A"), hex("F4541E") },
	pour = { hex("FFB45C"), hex("FF6A26"), hex("CE2018"), hex("7C0E18"), hex("1E060A") },
	core = { hex("FFD092"), hex("FF8636"), hex("D42A18"), hex("620A12"), hex("14070A") },
	rise = { hex("F0561C"), hex("D22A1A"), hex("A01420"), hex("640C1A") },
	shine = { hex("FFC47A"), hex("FF8A3A"), hex("F0521E"), hex("BC261C") },
	glow = hex("FF5A26"),
	vein = { hex("3E060A"), hex("B3121C"), hex("FF7A2E"), hex("FFE0A8") },
}
local BLOW: G.Blow = { hot = PALE, light = HOT, main = FLAME, deep = DEEP, points = 7, sparks = 14 }
local SMALL: G.Blow = { hot = PALE, light = HOT, main = FLAME, deep = DEEP, points = 5, sparks = 7, dust = false }
-- runs of colour and how they fade: the painter knows them by their table
local RUN: { Color3 } = { hex("FFC878"), hex("FF7A2A"), hex("DE2E18"), hex("B3121C") }
local SHADE: { Color3 } = { hex("5C0812"), hex("3A060E"), hex("22060C"), hex("16060A") }
local CORE: { Color3 } = { hex("FFE9BC"), hex("FFC46E"), hex("FF7A2A") }
local FAR: { Color3 } = { hex("FF8A3A"), hex("D22A1A"), hex("7C0E18"), hex("22060C") }
local STREAM, LATE, BELLY, TAIL = { 0.9, 1, 1, 0.55 }, { 0, 0.9, 0.6 }, { 1, 0.95, 0.6, 0 }, { 0.95, 0.9, 0.55, 0 }

local Drake: { [string]: any } = {}

-- ───── what all of its attacks are made of ─────
-- fire from its throat to a place. head: how far the front has come, foot: how far the end has left the mouth
local function stream(d: D, from: Vector3, to: Vector3, wide: number, head: number, foot: number, alpha: number, t: number, seed: number)
	local way = to - from
	if head <= foot + 0.03 or alpha <= 0.03 or way.Magnitude < 1 then
		return
	end
	local dir = way.Unit
	local side = dir:Cross(UP)
	side = if side.Magnitude < 0.05 then Vector3.xAxis else side.Unit
	local up = side:Cross(dir)
	local a, b = from + way * foot, from + way * head
	for i = 1, if d.low then 2 else 4 do
		local s = math.sin(t * (13 + 3 * i) + seed + i * 2.1) * wide * 0.2
		local e = math.cos(t * (10 + 4 * i) + seed * 2 + i) * wide * 0.16
		local off = side * (if i == 2 then 0.18 elseif i == 3 then -0.18 else 0) * wide
		local w = wide * (if i == 1 then 1.7 elseif i == 4 or d.low then 0.55 else 1)
		local colors = if i == 1 then SHADE elseif i == 4 then CORE else RUN
		d:lick(a, a:Lerp(b, 0.33) + side * s + up * e + off, a:Lerp(b, 0.7) - side * s + up * e * 0.5 + off, b + off, w * 0.24, w, colors, STREAM, alpha, if i == 1 then "dark" else "soft")
	end
	local long = (b - a).Magnitude
	d:emit("blaze", Draw.along(a:Lerp(b, 0.6), dir), Vector3.new(wide * 0.7, long * 0.72, wide * 0.7), wide / 3.4, 1.5 * alpha, TONE.pour)
	d:emit("embers", CFrame.new(a:Lerp(b, 0.75)), Vector3.new(wide, wide, wide), 0.9, 1.1 * alpha)
	d:light(b, TONE.glow, 12 + wide * 3, 1.1 * alpha)
end

-- where fire meets the floor it runs on in the same way, as a half-moon. h: since it arrived, stay: how long it burns
local function moon(d: D, c: any, at: Vector3, dir: Vector3, h: number, size: number, stay: number, t: number, seed: number)
	local on = 1 - Ease.at(h, stay * 0.45, stay)
	if h < 0 or on <= 0.03 then
		return
	end
	local floor: Vector3 = S.ground(c, at, 0.05).Position
	local r = size * Ease.outCubic(Ease.at(h, 0, 0.3))
	local n = if d.low then 5 else 10
	for i = 1, n do
		local a = ((i - 0.5) / n - 0.5) * 3
		local out = CFrame.Angles(0, a, 0):VectorToWorldSpace(dir)
		local own = t * (1.9 + 0.6 * Ease.rand(i + seed)) + Ease.rand(i * 3.1 + seed)
		local k = math.floor(own)
		Blaze.tongue(d, floor + out * r * (0.94 + 0.12 * Ease.rand(i * 5 + k)), UP + out * (0.9 - 0.6 * Ease.at(h, 0, 0.5)), size * 0.62 * on * (0.7 + 0.6 * Ease.rand(i * 1.7 + k)) * (1 - 0.3 * math.abs(a) / 1.5), 0.1 + 0.85 * (own % 1), t, i * 1.7 + seed, TONE, d.low or i % 2 == 0)
	end
	Blaze.veins(d, CFrame.lookAt(floor + UP * 0.05, floor + UP * 0.05 + dir) * CFrame.new(0, 0, -size * 0.2), size * 0.86, 1.4 * Ease.outCubic(Ease.at(h, 0, 0.34)), { arms = 5, steps = 2, seed = 2 + seed % 3, heat = 0.95 - 0.7 * Ease.at(h, 0.1, stay), alpha = on, t = t, tone = TONE, bare = true })
end

-- a crescent of fire that flies with its belly first, like a blade somebody has thrown. cf: its belly points along -z
local function crescent(d: D, cf: CFrame, size: number, alpha: number, bend: number?)
	if alpha <= 0.03 or size < 0.2 then
		return
	end
	local back = bend or 0.8
	for k = 1, if d.low then 2 else 3 do
		local wide = size * (if k == 1 then 0.62 elseif k == 2 then 0.4 else 0.17)
		local far = size * (if k == 1 then 1.1 elseif k == 2 then 1 else 0.78)
		local colors = if k == 1 then SHADE elseif k == 2 then RUN else CORE
		for _, e in { 1, -1 } do
			local at = (cf * CFrame.new(0, 0, 0.12 * k * size)).Position
			local b1 = (cf * CFrame.new(e * far * 0.42, 0, 0.02 * size)).Position
			local b2 = (cf * CFrame.new(e * far * 0.84, 0, back * far * 0.36)).Position
			local tip = (cf * CFrame.new(e * far, 0, back * far)).Position
			d:lick(at, b1, b2, tip, wide, wide * 0.08, colors, if k == 3 then LATE else BELLY, alpha, if k == 1 then "dark" else "soft")
		end
	end
end

-- One horn that stands up out of the ground: black rings one on the other, fire in every seam, a tip that glows.
-- foot: on the floor, -z is outward. up: how far it is out. heat: how much it glows. k: which one of the ring
local function horn(d: D, foot: CFrame, high: number, up: number, heat: number, t: number, k: number, burn: number)
	if up <= 0.02 then
		return
	end
	local n = if d.low then 4 else 7
	local floor = foot.Position.Y
	local sink = high * 1.02 * (1 - up)
	local function at(u: number): Vector3
		return (foot * CFrame.new(0, high * u - sink, -high * (0.42 * u - 0.36 * u * u * u))).Position
	end
	local side = foot.RightVector
	local last = at(0)
	for i = 1, n do
		local here = at(i / n)
		local way = here - last
		if here.Y > floor - 0.4 then
			local wide = high * 0.17 * (1 - 0.82 * ((i - 1) / n) ^ 1.15)
			local cf = CFrame.fromMatrix(last + way * 0.5, side, way.Unit)
			local tip = i == n
			if tip then
				d:cone(cf * CFrame.new(0, way.Magnitude * -0.5, 0), wide * 0.52, way.Magnitude * 1.35, BLACK:Lerp(FLAME, 0.25 + 0.7 * heat), 1)
			else
				d:post(cf, wide, way.Magnitude * 1.04, if i % 2 == 0 then BLACK else IRON, 1, "basalt")
				-- the seam to the next one
				d:post(CFrame.fromMatrix(here, side, way.Unit), wide * 0.92, high * 0.016 + 0.08, TONE.vein[2]:Lerp(TONE.vein[3], heat), 1, "neon")
			end
		end
		last = here
	end
	if burn > 0.03 then
		local own = t * 1.5 + k * 0.37
		Blaze.tongue(d, at(0.93), UP - foot.LookVector * 0.1, high * 0.34 * burn * (0.8 + 0.4 * Ease.rand(k + math.floor(own))), own % 1, t, k * 3 + math.floor(own), TONE, d.low)
		Blaze.tongue(d, at(0.9), UP + foot.LookVector * 0.35, high * 0.24 * burn, (own + 0.5) % 1, t, k * 5 + math.floor(own + 0.5), TONE, true)
	end
end

-- its crown, as large as the fight: nine horns on a band. The gap is on the side of whoever looks at it.
-- tall: the one at the back, low: the ones beside the gap. rise(i) 0 to 1, i = 1 is the one at the back
local ORDER = { 0, 1, -1, 2, -2, 3, -3, 4, -4 }
local function crown(d: D, yaw: CFrame, r: number, tall: number, low: number, band: number, heat: number, burn: number, t: number, rise: (number) -> number)
	for i, k in ORDER do
		local a = k * math.rad(36)
		local high = Ease.lerp(tall, low, (math.abs(k) / 4) ^ 0.9)
		horn(d, yaw * CFrame.Angles(0, math.pi + a, 0) * CFrame.new(0, 0, -r), high, rise(i), heat, t, i, burn)
	end
	local up = rise(5)
	if band > 0.05 and up > 0.03 then
		-- the band it stands on. Eighteen stones, a line of gold along the top and fire under it
		local n = if d.low then 12 else 18
		for i = 1, n do
			local a = (i - 0.5) / n * TAU
			local cf = yaw * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -r)
			local wide = 2 * r * math.tan(math.pi / n) * 1.05
			local own = band * up
			d:box(cf * CFrame.new(0, own * 0.5 - 0.1, 0), Vector3.new(wide, own, r * 0.075), if i % 2 == 0 then BLACK else IRON, 1, "basalt")
			d:box(cf * CFrame.new(0, own, 0), Vector3.new(wide, 0.16 + band * 0.05, r * 0.09), GOLD, 1, "steel")
			d:box(cf * CFrame.new(0, own * 0.42, r * 0.04), Vector3.new(wide * 0.86, own * 0.16, 0.1), TONE.vein[2]:Lerp(TONE.vein[3], heat), 1, "neon")
		end
	end
end

local function sway(i: number, x: number): number
	return Ease.back(Ease.at(x, 0, 1)) * (0.98 + 0.04 * Ease.rand(i))
end

-- ───── between attacks: it goes up and down behind them and does not take its eyes off them ─────
Drake["archdrake.fight"] = {
	length = 1e9,
	clip = "walk",
	move = function(t: number, c: any): CFrame
		local turn = 44 * math.sin(t * 0.52) + 15 * math.sin(t * 1.17 + 1)
		return Steps.facing(Steps.beyond(c, turn, 14.5 + 1.5 * math.sin(t * 0.71)), c.target(), c.home)
	end,
}

-- ───── Crimson Breath ─────
Drake["archdrake.basic"] = {
	length = function(c: any): number
		return c.hit + 1.15
	end,
	move = Steps.behind(16, 58, 13, 0.35),
	draw = function(d: D, t: number, c: any)
		local mouth: Vector3 = c.socket("Mouth").Position
		local to = S.chest(c.to)
		local dir = Vector3.new(to.X - mouth.X, 0, to.Z - mouth.Z)
		dir = if dir.Magnitude < 0.5 then c.root.LookVector else dir.Unit
		local h = t - c.hit
		if h < 0 then
			-- it draws in the air, and the fire in its throat with it
			local x = Ease.at(t, 0.05, c.hit)
			for i = 1, if d.low then 2 else 5 do
				local own = (t * 3.4 + i * 0.2) % 1
				local a = i * 2.4 + t * 2
				local from = mouth + dir * 3 * (1 - own) + Vector3.new(-dir.Z * math.cos(a), math.sin(a), dir.X * math.cos(a)) * 3.2 * (1 - own)
				d:lick(from, from:Lerp(mouth, 0.4) + UP * 0.3, from:Lerp(mouth, 0.7), mouth, 0.05, 0.5, FAR, LATE, x * own, "soft")
			end
			d:ball(mouth, Vector3.one * (0.5 + 1.1 * x * x), HOT, 0.9 * x)
			d:light(mouth, TONE.glow, 12, 1.2 * x)
		end
		stream(d, mouth, to + dir * 1.5 - UP * 1.2, 3.1, Ease.outQuad(Ease.at(h, -0.1, 0.02)), Ease.inQuad(Ease.at(h, 0.3, 0.52)), 1 - Ease.at(h, 0.36, 0.54), t, 1)
		moon(d, c, c.to + dir * 0.5, dir, h, 6.4, 1.1, t, 3)
		G.blow(d, c, to, dir, h, 5.6, BLOW, 2)
		if h >= 0 and h < 0.08 then
			d:emit("fireball", CFrame.new(to), Vector3.new(1.6, 0.6, 1.6), 0.8, 0.8, TONE.core)
		end
	end,
	cues = {
		{ 0.04, "sound", "archdrake.growl" }, { "hit", "sound", "archdrake.breath" }, { "hit", "sound", "fire.crackle" }, { "hit", "shake", 0.3 }, { "hit", "burst" }, { "last", "split", 0.2 }, { "last", "haze", 0.12 },
	},
}

-- ───── Shed Flame: the fire comes off its wings and goes looking for them ─────
local LEAVE = 0.3 -- so long before the first blow it claps
local function shed(d: D, t: number, c: any)
	local many = c.attack.count or 6
	local gone = c.hit - LEAVE
	local list = c.shed
	if not list or t < gone then
		list = {}
		for i = 1, many do
			local bone: CFrame = c.bone(`Fin{if i % 2 == 1 then "L" else "R"}{1 + (i - 1) // 2 % 5}`)
			local side = if i % 2 == 1 then -1 else 1
			list[i] = (bone * CFrame.new(side * 4.4, 4.6, 0)).Position
		end
		c.shed = list
	end
	local from = Steps.own(c)
	for i = 1, many do
		local at, spot = G.lands(c, i)
		local floor: Vector3 = S.ground(c, spot, 0.05).Position
		local h = t - at
		local start: Vector3 = list[i] or from.Position
		local side = if i % 2 == 1 then -1 else 1
		if t >= gone and h < 0 then
			-- up and out, it hangs there for a blink, then it dives
			local x = (t - gone) / math.max(0.05, at - gone)
			local go = Ease.lerp(x, x * x, 0.55)
			local right: Vector3 = from.RightVector
			local p1 = start + right * side * (5 + 2 * (i % 3)) + UP * (7 + 1.6 * i)
			local p2 = floor + UP * (15 + 1.5 * i) + right * side * 3
			local function on(k: number): Vector3
				local y = 1 - k
				return start * (y * y * y) + p1 * (3 * y * y * k) + p2 * (3 * y * k * k) + floor * (k * k * k)
			end
			local here, later = on(go), on(math.min(1, go + 0.03))
			local way = later - here
			if way.Magnitude > 0.01 then
				local look = CFrame.lookAt(here, here + way, right) * CFrame.Angles(0, 0, side * (0.5 + 2.2 * x))
				crescent(d, look, 4.2, math.min(1, x * 8), 0.7)
				local tail = on(math.max(0, go - 0.24))
				d:lick(tail, on(math.max(0, go - 0.16)), on(math.max(0, go - 0.08)), here, 0.1, 1.5, FAR, LATE, 0.8, "soft")
				d:emit("embers", CFrame.new(here), Vector3.new(2, 2, 2), 0.8, 0.7)
				if i % 2 == 1 then
					d:light(here, TONE.glow, 15, 0.9)
				end
			end
			-- the place already glows
			if not d.low or i % 2 == 1 then
				Blaze.veins(d, floor + UP * 0.05, 4.6, 0.8 * Ease.at(t, gone, at), { arms = 4, steps = 2, seed = i % 3 + 2, heat = 0.7, t = t, tone = TONE, bare = true })
			end
		elseif h >= 0 and h < 1.25 then
			Blaze.blast(d, floor + UP * 0.6, h, 6, TONE)
			G.blow(d, c, floor + UP * 1.2, UP, h, 5.4, SMALL, i)
			-- a cut that burns, as long as the wing it came from
			local a = i * 1.9
			local along = Vector3.new(math.cos(a), 0, math.sin(a))
			local on = 1 - Ease.at(h, 0.5, 1.2)
			for k = -1, 1, if d.low then 2 else 1 do
				local own = t * 2.1 + k * 0.33 + i * 0.7
				Blaze.tongue(d, floor + along * k * 2.6 * Ease.outCubic(Ease.at(h, 0, 0.16)), UP + along * k * 0.25, (4.8 - 1.3 * math.abs(k)) * on, 0.1 + 0.85 * (own % 1), t, i * 3 + k + math.floor(own), TONE, k ~= 0)
			end
			Blaze.veins(d, floor + UP * 0.05, 4.6, 1.4, { arms = 4, steps = 2, seed = i % 3 + 2, heat = 0.95 - 0.7 * Ease.at(h, 0, 1), alpha = on, t = t, tone = TONE, bare = true })
		end
	end
	-- the clap
	local w = t - gone
	if w > -0.04 and w < 0.4 then
		local chest: Vector3 = c.bone("Chest").Position
		S.wave(d, CFrame.lookAt(chest, chest + from.LookVector) * CFrame.Angles(HALF, 0, 0) * CFrame.new(0, 3, 0), Ease.at(w, 0, 0.36), 2, 11, 1.4, HOT, 0.9, CRIMSON)
	end
end
local function shedEnd(c: any): number
	return c.hit + ((c.attack.count or 6) - 1) * (c.attack.gap or 0.14) + 1.25
end
Drake["archdrake.special"] = {
	length = shedEnd,
	move = Steps.behind(6, 46, 17, 0.4),
	draw = shed,
	cues = {
		{ 0.05, "sound", "archdrake.roar" }, { 0.3, "sound", "archdrake.wings" }, { 0.58, "sound", "archdrake.fan" }, { 0.6, "shake", 0.25 }, { "each", "sound", "archdrake.flare" }, { "each", "shake", 0.28 },
		{ "hit", "sound", "fire.crackle" }, { "hit", "split", 0.25 }, { "last", "split", 0.4 }, { "last", "haze", 0.3 },
	},
}

-- ───── The Red Sky ─────
-- 0.42 it calls. 0.96 it goes up, and the sky catches fire where it went through. 1.42 it comes out again, shut inside its wings,
-- crown first. 2.0 it is down. 2.5 the wings open. 2.7 nine horns stand up around them all. 3.1 everything inside burns.
local CALL, JUMP, BURST, FALL, HIT, OPEN, CROWN, OVER = 0.42, 0.94, 1.18, 1.4, 2.0, 2.5, 3.1, 3.7
local GIANT, BIG = 2, 1.55
local RISE = 2.7 -- the horns come up
local HIGH = 64 -- how high the page of the sky hangs
local BODY = 7.4 -- the middle of its body over its feet, in its own units

-- from the edge of the burn to its middle: charred, one thin line of light, then a red that has no steps in it
local RIM = {
	{ 1, hex("090506") }, { 0.972, hex("3A0A0C") }, { 0.955, hex("FF8A3A") }, { 0.938, hex("D8371A") }, { 0.9, hex("A81C18") }, { 0.84, hex("981819") }, { 0.76, hex("8C161A") }, { 0.66, hex("86161A") },
	{ 0.55, hex("8A181A") }, { 0.44, hex("921C1A") }, { 0.33, hex("9C231A") }, { 0.22, hex("A82C1B") }, { 0.12, hex("B4361C") },
}
local GLOW: { Color3 } = { hex("5C0E14"), hex("C23A1C"), hex("C23A1C"), hex("5C0E14") }
local WALLS: { Color3 } = { hex("C8431E"), hex("A4231A"), hex("7E141A"), hex("84161A") }
local ROUND = { 0, 0.9, 0.9, 0 }
local PEAKS = 13
local function sky(d: D, t: number, c: any)
	local place = c.realm
	if not place then
		return
	end
	local Realm = Kit.Realm
	local mid = place.at.Position
	if place.open > 0.05 then
		local spot, reach = Realm.blot(place, place.open)
		d:post(CFrame.new(spot + UP * 0.1), math.max(1, reach * 2 - 5), 0.24, hex("2A181A"), 1, "basalt")
	end
	-- the last light of a day behind it
	local a0, b0 = Realm.edge(place, 180 - 62, 9, 8).Position, Realm.edge(place, 180 + 62, 9, 8).Position
	d:lick(a0, a0:Lerp(b0, 0.33), a0:Lerp(b0, 0.66), b0, 44, 44, GLOW, ROUND, 0.8 * place.sky, "soft")
	-- black mountains all around, no two alike
	local eye = d.eye.Position
	for i = 1, if d.low then 8 else PEAKS do
		local a, b = Ease.rand(i * 3.7), Ease.rand(i * 5.9)
		local cf = Realm.edge(place, i / PEAKS * 360 + 9 * b, -2, 3)
		if (cf.Position - eye).Magnitude > 38 then
			for k = 1, if d.low or place.sky < 0.8 then 1 else 4 do
				local e = Ease.rand(i * 7 + k * 2.3)
				local high = (if k == 1 then 19 + 21 * a else 8 + 15 * e) * place.sky
				local aside = if k == 1 then 0 else (k - 3) * 5.2 + 3 * (e - 0.5)
				d:cone(cf * CFrame.new(aside, 0, if k == 1 then 0 else -1.5) * CFrame.Angles(0, e * 3, math.rad(20 * (e - 0.5))), 3 + high * (0.12 + 0.08 * e), high, if (i + k) % 2 == 0 then hex("16090C") else hex("220E11"), 1)
			end
		end
	end
	for i = 0, 3 do
		d:emit("soot", Realm.edge(place, 180 + (i - 1.5) * 52, 7, 9), Vector3.new(34, 6, 3), 8, 0.7 * place.sky)
	end
	-- the sky burns away like paper, from the place where it went through. At the end the page closes again
	local x = Ease.at(t, BURST, 1.95)
	if x > 0 and place.sky > 0.03 then
		local r = 58 * (0.12 * math.min(1, x * 12) + 0.88 * Ease.smooth(x)) * place.sky
		local top = c.hole or (mid + UP * HIGH)
		for k, one in RIM do
			local own = r * (one[1] :: number) * (1 + 0.008 * math.sin(t * (4 + k) + k * 2))
			local off = if k > 5 then 0.035 * r * (k - 5) else 0
			d:post(CFrame.new(top - UP * 0.2 * k + Vector3.new(math.cos(k * 1.3 + t), 0, math.sin(k * 1.3 + t)) * off * 0.5), own * 2, 0.16, one[2] :: Color3, 1, "neon")
		end
		if r < 57 then
			-- nothing burns in a clean circle
			local lumps = if d.low then 7 else 15
			for i = 1, lumps do
				local a = (i + 0.9 * Ease.rand(i * 3.3)) / lumps * TAU
				local wide = r * (0.06 + 0.24 * Ease.rand(i * 1.9) ^ 1.6)
				local at = top + Vector3.new(math.cos(a), 0, math.sin(a)) * r * (0.93 + 0.05 * math.sin(t * 9 + i * 2))
				for k = 1, 4 do
					local one = RIM[if k == 4 then 5 else k]
					d:post(CFrame.new(at - UP * (0.2 * (if k == 4 then 5 else k) + 0.02 * i)), wide * 2 - (if k == 1 then 0 elseif k == 2 then 0.05 * r elseif k == 3 then 0.09 * r else 0.13 * r), 0.16, one[2] :: Color3, 1, "neon")
				end
			end
			local n = if d.low then 8 else 24
			for i = 1, n do
				local own = t * (1.6 + 0.5 * Ease.rand(i)) + Ease.rand(i * 3)
				local a = (i + 0.8 * Ease.rand(i + math.floor(own))) / n * TAU
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				Blaze.tongue(d, top + out * r * 0.96 - UP * 3.4, out - UP * 0.4, (7 + 0.3 * r) * (0.6 + 0.8 * Ease.rand(i * 1.9)), 0.12 + 0.5 * (own % 1), t, i, TONE, i % 3 == 0)
			end
			for i = 1, if d.low then 4 else 8 do
				local a = i / 8 * TAU + t
				d:emit("blaze", CFrame.new(top + Vector3.new(math.cos(a), 0, math.sin(a)) * r * 0.95 - UP * 2.6) * CFrame.Angles(0, -a, 0), Vector3.new(3, 1, r * 0.74), 2 + r / 18, 1.8, TONE.pour)
			end
		end
		-- burning scraps of it come down
		d:emit("embers", CFrame.new(top - UP * 16), Vector3.new(r * 1.4, 26, r * 1.4), 2.2, 4 * x)
		d:emit("ash", CFrame.new(top - UP * 26), Vector3.new(70, 30, 70), 2.4, 3 * x)
		-- and then the colour runs down the walls
		local down = Ease.smooth(Ease.at(t, 1.5, 2.0)) * place.sky * place.sky
		if down > 0.02 then
			local n = if d.low then 12 else 20
			local R = place.radius - 1.3
			local wide = 2 * R * math.tan(math.pi / n) * 1.03
			for i = 1, n do
				d:sheet(place.at * CFrame.Angles(0, -i / n * TAU, 0) * CFrame.new(0, place.height / 2, -R) * CFrame.Angles(0, math.pi, 0), wide, place.height, WALLS, 0.94, 1 - down, 1)
			end
		end
		d:light(top - UP * 18, TONE.glow, 110, 1.5 * x)
		d:light(mid + UP * 26 - place.at.LookVector * -20, HOT, 80, 0.9 * x)
	end
end

-- where it is and how large
local function body(t: number, c: any): (CFrame, number)
	local f = Steps.stage(c)
	if t < JUMP then
		-- it drops out of the dark and catches itself
		local x = Ease.outCubic(Ease.at(t, 0, 0.26))
		return f * CFrame.new(0, 26 * (1 - x), 18), GIANT
	elseif t < BURST + 0.06 then
		local x = Ease.at(t, JUMP, BURST)
		return f * CFrame.new(0, (HIGH + 14) * x ^ 1.25, 18 - 12 * x), GIANT
	elseif t < HIT then
		-- head down, with its crown in front
		local x = Ease.at(t, FALL, HIT)
		local y = (HIGH + 6) * (1 - x ^ 1.55)
		return f * CFrame.new(0, y + 6, 5 * (1 - x)) * CFrame.Angles(0, 0.5 + 3.4 * (1 - x), 0) * CFrame.Angles(math.rad(-72), 0, 0) * CFrame.new(0, -BODY * BIG, 0), BIG
	end
	local gone = Ease.inCubic(Ease.at(t, OVER - 0.2, OVER))
	return f * CFrame.new(0, 40 * gone, 0), BIG
end

local function camera(t: number, c: any): (Vector3, Vector3, number, number?)
	local f = Steps.stage(c)
	local function at(x: number, y: number, z: number): Vector3
		return (f * CFrame.new(x, y, z)).Position
	end
	if t < 0.74 then
		-- from behind the enemies, all of it with its wings and its crown. When it calls we are pushed back
		local x = Ease.smooth(Ease.at(t, 0, 0.42))
		local push = Ease.outCubic(Ease.at(t, CALL, 0.74))
		return at(-13 + 7 * x, 3 + 1.6 * x, -17 + 1 * x - 5 * push), at(0.4, 14.5 + 1.2 * x + 1.5 * push, 16), 66 + 7 * push, math.rad(-5 + 5 * x)
	elseif t < BURST then
		-- low at its side: it bends, and then it is gone upward
		local x = Ease.at(t, 0.74, BURST)
		local go = Ease.at(t, JUMP - 0.02, BURST)
		return at(-23 + 1.5 * x, 2.4, -4 - 1 * x), at(0, 12 + (HIGH - 10) * go ^ 1.1, 15 - 5 * go), 80 + 8 * go, math.rad(4 - 6 * go)
	elseif t < 1.6 then
		-- on the ground among them, looking up: the sky burns, and something falls out of it
		local x = Ease.at(t, BURST, 1.6)
		return at(5 - 1.5 * x, 1.6, -19 + 2 * x), at(0, HIGH * 0.9 - 10 * x, 7), 92 - 6 * x, math.rad(-8 + 8 * x)
	elseif t < OPEN - 0.07 then
		-- from the side, all the way down with it
		local x = Ease.at(t, 1.6, HIT)
		local h = Ease.outCubic(Ease.at(t, HIT, OPEN))
		local y = (body(math.min(t, HIT - 0.001), c)).Position.Y - f.Position.Y
		return at(-30 - 2 * h, 12 + 4 * h, -34 - 3 * h), at(1, 4 + 0.62 * math.max(0, y - 6) * (1 - h) + 4 * x, 0), 86 - 8 * x, math.rad(-7 + 7 * x)
	elseif t < 2.74 then
		-- close and low: the wings open over us
		local x = Ease.outCubic(Ease.at(t, OPEN - 0.07, 2.74))
		return at(3.6 - 1.6 * x, 2.4 + 0.8 * x, -15 - 9 * x), at(0, 11.5 + 1 * x, 0), 78 + 6 * x, math.rad(5 - 5 * x)
	end
	-- far back, to see what it is wearing
	local x = Ease.outCubic(Ease.at(t, 2.74, 3.2))
	local on = Ease.at(t, 3.1, OVER)
	return at(0, 8 + 5 * x + 2 * on, -40 - 5 * x), at(0, 13.5 + 2 * x, 3), 78, 0
end

local function redSky(d: D, t: number, c: any)
	local f = Steps.stage(c)
	local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
	local yaw = CFrame.new(mid) * f.Rotation
	c.hole = (yaw * CFrame.new(0, HIGH, 5)).Position
	local stand = (yaw * CFrame.new(0, 0, 18)).Position
	-- it lands. It calls: the fire on its wings runs out over the floor
	S.wave(d, CFrame.new(stand + UP * 0.5), Ease.at(t, 0.22, 0.62), 4, 24, 2.4, HOT, 0.8, DEEP)
	if t > CALL and t < 0.95 then
		local x = Ease.at(t, CALL, 0.9)
		Blaze.front(d, stand, t, 5 + 24 * Ease.outCubic(x), 5.4 * (1 - 0.6 * x), 1 - x, TONE)
		local mouth: Vector3 = c.socket("Mouth").Position
		local high = mouth - f.LookVector * -13 + UP * 40
		stream(d, mouth, high, 6.4, Ease.outQuad(Ease.at(t, CALL - 0.02, CALL + 0.1)), Ease.inQuad(Ease.at(t, 0.62, 0.8)), 1 - Ease.at(t, 0.68, 0.84), t, 2)
		d:light(mouth + f.LookVector * 9, HOT, 60, 1.5 * (1 - Ease.at(t, 0.66, 0.86)))
	end
	if t < 0.95 then
		-- the light of its own wings, so that we see what it is
		d:light(stand + UP * 17 + f.LookVector * 14, TONE.glow, 52, 1.3 * Ease.at(t, 0, 0.2))
		d:light(stand + UP * 26 - f.LookVector * 10, CRIMSON, 70, 1.6)
	end
	-- it goes up
	if t > JUMP - 0.04 and t < 1.6 then
		Blaze.column(d, stand, t, Ease.at(t, JUMP - 0.04, 1.6), 6.4, HIGH - 2, 5, false, TONE)
		S.wave(d, CFrame.new(stand + UP * 0.6), Ease.at(t, JUMP, 1.4), 3, 26, 3, PALE, 0.9, CRIMSON)
		G.rubble(d, stand, t - JUMP, 10, 1.7, 26, 2, FLAME)
	end
	-- it comes down: a tail of fire up to the hole in the sky, and the floor already knows where
	if t > FALL and t < HIT then
		local x = Ease.at(t, FALL, HIT)
		local at: Vector3 = c.bone("Chest").Position
		local head: Vector3 = c.bone("CrownM").Position
		local top: Vector3 = c.hole
		local up = top - at
		local side = f.RightVector
		for i = 1, if d.low then 2 else 4 do
			local s = math.sin(t * (9 + 2 * i) + i * 2) * 2.4
			local far = if i == 4 then 0.5 else 1
			local w = if i == 1 then 21 elseif i == 4 then 5 else 11
			local off = side * (if i == 2 then 2.4 elseif i == 3 then -2.4 else 0)
			d:lick(at - UP * 5 + off * 0.4, at + up * 0.3 * far + side * s + off, at + up * 0.66 * far - side * s + off, at + up * far, w, w * 0.16, if i == 1 then SHADE elseif i == 4 then CORE else FAR, TAIL, 1, if i == 1 then "dark" else "soft")
		end
		-- it parts round the crown and closes again behind the feet
		local nose = head - UP * 6
		d:lick(nose - UP * 2.4, nose + UP * 7 + side * 5, at + UP * 15 + side * 2, at + UP * 26, 5, 15, SHADE, BELLY, 0.9, "dark")
		local n = if d.low then 5 else 11
		for i = 1, n do
			local a = i / n * TAU + t * 5
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			local own = t * 3.4 + i * 0.37
			local e = Ease.rand(i * 3 + math.floor(own))
			Blaze.tongue(d, nose + out * 1.6, UP + out * (0.62 + 0.2 * e), 17 + 7 * e, 0.16 + 0.44 * (own % 1), t, i * 2, TONE, i % 3 ~= 0)
			if not d.low or i % 2 == 0 then
				local late = own + 0.5
				Blaze.tongue(d, at + out * 8.5 + UP * (3 * e - 2), UP - out * 0.12, 20 + 9 * e, 0.14 + 0.5 * (late % 1), t, i * 3 + 1, TONE, true)
			end
		end
		d:emit("blaze", CFrame.new(at + UP * 3), Vector3.new(8, 13, 8), 3, 2.6, TONE.pour)
		d:emit("embers", CFrame.new(at + UP * 12), Vector3.new(9, 22, 9), 2, 3)
		d:light(at - UP * 12 + f.LookVector * 8, HOT, 70, 1.6)
		Blaze.veins(d, mid + UP * 0.3, 19, 0.9 * x, { arms = 7, steps = 4, seed = 3, heat = 0.5 + 0.5 * x, t = t, tone = TONE })
		d:ring(CFrame.new(mid + UP * 0.4), 19 * (1 - 0.72 * x * x), 0.5, TONE.vein[3], x)
	end
	-- 1: it is down
	local h = t - HIT
	if h >= 0 then
		Blaze.crater(d, mid, h, 7.4, 9, 3, TONE, true)
		if h < 1.1 then
			Blaze.blast(d, mid + UP, h, 19, TONE)
			G.blow(d, c, mid + UP * 3, UP, h, 14, BLOW, 2)
			G.rubble(d, mid, h, 16, 2, 33, 3, FLAME)
			local dome = Ease.at(h, 0, 0.26)
			if dome < 1 then
				d:ball(CFrame.new(mid), Vector3.new(1, 0.86, 1) * (12 + 34 * Ease.outCubic(dome)), CRIMSON, 0.5 * (1 - dome))
			end
			local on = 1 - Ease.at(h, 0.24, 0.5)
			Blaze.front(d, mid + UP * 0.3, t, 6 + 25 * Ease.outCubic(Ease.at(h, 0, 0.5)), 9, on, TONE)
			S.wave(d, CFrame.new(mid + UP * 0.7), Ease.at(h, 0.02, 0.5), 5, 36, 3.6, HOT, 0.9, DEEP)
		end
		-- it is still shut, and it glows through
		local shut = Ease.at(h, 0.1, 0.36) * (1 - Ease.at(t, OPEN - 0.02, OPEN + 0.05))
		if shut > 0 then
			Blaze.fire(d, mid + UP * 0.6, t, { wide = 15, high = 13 * shut, seed = 4, tongues = 9, smoke = 0.7, tone = TONE, light = 0 })
			d:light(c.bone("Chest").Position - f.LookVector * -8, TONE.glow, 46, 1.4 * shut * (0.7 + 0.3 * math.sin(t * 46)))
		end
	end
	-- 2: the wings open, and what was in them goes out to both sides
	local w = t - OPEN
	if w >= -0.02 and w < 0.75 then
		local x = Ease.outCubic(Ease.at(w, -0.02, 0.5))
		local on = 1 - Ease.at(w, 0.24, 0.5)
		for _, side in { 1, -1 } do
			for k = 0, if d.low then 0 else 1 do
				local out = 7 + 29 * x - 8 * k * x
				local cf = yaw * CFrame.new(side * out, 9 + 3 * x - 2 * k, -2 - 9 * x) * CFrame.Angles(0, -side * (HALF - 0.35 * x), 0) * CFrame.Angles(0, 0, HALF + side * 0.16)
				crescent(d, cf, 15 + 6 * x - 4 * k, on, 0.62)
			end
		end
		Blaze.front(d, mid + UP * 0.4, t, 7 + 27 * x, 7.5, on, TONE)
		S.wave(d, CFrame.new(mid + UP * 1.1), Ease.at(w, 0, 0.42), 6, 40, 3.4, PALE, 0.85, CRIMSON)
		if w > 0 then
			d:sparks(mid + UP * 9 + f.LookVector * 3, w, { n = if d.low then 8 else 20, seed = 5, color = PALE, color2 = FLAME, up = UP, speed = 34, spread = 1.2, gravity = 30, size = 0.42, long = 4, life = 0.6 })
		end
		if w > 0 and w < 0.1 then
			d:emit("burst", CFrame.new(mid + UP * 7), Vector3.new(9, 6, 3), 1.9, 2)
		end
	end
	if t > OPEN then
		d:light(mid + UP * 13 + f.LookVector * 17, HOT, 54, 1.4 * Ease.at(t, OPEN, OPEN + 0.1) * (1 - Ease.at(t, 3.4, OVER)))
		d:light(mid + UP * 22 - f.LookVector * 14, FLAME, 60, 1.4 * (1 - Ease.at(t, 3.4, OVER)))
	end
	-- 3: the crown
	if t > RISE then
		local z = t - CROWN
		local lit = Ease.at(z, -0.02, 0.08)
		local drop = Ease.inCubic(Ease.at(t, OVER - 0.12, OVER + 0.5))
		crown(d, yaw, 18, 33, 14, 3, 0.35 + 0.65 * lit, lit * (1 - 0.8 * drop), t, function(i: number): number
			return sway(i, (t - RISE - 0.026 * i) / 0.15) * (1 - 0.55 * drop)
		end)
		Blaze.veins(d, mid + UP * 0.34, 18, 1.5 * Ease.outCubic(Ease.at(t, RISE, 3.05)), { arms = 9, steps = 3, seed = 6, wide = 0.03, heat = 0.6 + 0.4 * lit, t = t, tone = TONE })
		if z >= 0 then
			local back = (yaw * CFrame.new(0, 0, 7)).Position
			Blaze.column(d, back, t, Ease.at(z, 0, 1.25), 6.4, HIGH + 6, 3, not d.low, TONE)
			local on = 1 - Ease.at(z, 0.4, 0.75)
			-- fire from wall to wall, lower toward us
			local n = if d.low then 8 else 15
			for i = 1, n do
				local own = t * (2.2 + 0.7 * Ease.rand(i)) + Ease.rand(i * 3)
				local a, r = i * 2.4, 15.6 * math.sqrt((i - 0.3) / n)
				local foot = (yaw * CFrame.new(math.cos(a) * r, 0.3, math.sin(a) * r)).Position
				local far = 0.5 + 0.5 * (math.sin(a) * r + 16) / 32
				Blaze.tongue(d, foot, UP, (8.5 + 13 * far) * on * (0.7 + 0.5 * Ease.rand(i * 5 + math.floor(own))), 0.08 + 0.9 * (own % 1), t, i * 1.3, TONE, i % 3 ~= 0)
			end
			d:emit("blaze", CFrame.new(mid + UP * 2), Vector3.new(24, 3, 24), 2.6, 2.6 * on, TONE.pour)
			Blaze.blast(d, mid + UP, z, 16, TONE)
			S.wave(d, CFrame.new(mid + UP * 1.2), Ease.at(z, 0, 0.5), 17, 46, 3.6, HOT, 0.85, CRIMSON)
			G.rubble(d, mid, z, 14, 1.7, 30, 8, FLAME)
			-- gold sparks from every horn
			for i = 1, 9 do
				if not d.low or i % 3 == 0 then
					local a = (ORDER[i] * 36 + 180) / 360 * TAU
					local tip = (yaw * CFrame.Angles(0, a, 0) * CFrame.new(0, Ease.lerp(33, 14, math.abs(ORDER[i]) / 4), -20)).Position
					d:sparks(tip, z, { n = 7, seed = i * 5, color = PALE, color2 = GOLD, up = UP, speed = 17, spread = 0.7, gravity = 26, size = 0.4, long = 3, life = 0.7 })
				end
			end
			d:light(mid + UP * 9 - f.LookVector * -6, TONE.glow, 90, 1.5 * on)
		end
	end
end

Drake["archdrake.ultimate"] = {
	hit = HIT,
	length = OVER,
	blows = { 0, OPEN - HIT, CROWN - HIT },
	scene = {
		realm = { sky = { "8E2418", "5A141A", "341018", "1E0A12" }, floor = { "2A181A" }, rim = "FF7A2E", things = sky },
		beast = body,
		camera = camera,
		dim = function(t: number): number
			return 0.08 * Ease.at(t, 0, 0.2) * (1 - Ease.at(t, 1.1, 1.3))
		end,
		tint = function(t: number): (Color3, number)
			return hex("C8281C"), 0.08 * Ease.at(t, 1.2, 1.7) * (1 - Ease.at(t, 3.3, OVER))
		end,
	},
	draw = redSky,
	stay = 8,
	-- the ground inside the crown burns on. The horns stand around it, no higher than a man, until the fire goes out
	after = function(d: D, t: number, c: any, depth: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		local long = if depth then depth.after else 8
		local r = if depth then depth.radius else 20
		local on = Ease.at(t, 1.3, 1.8) * (1 - Ease.at(t, long - 1.1, long))
		if on <= 0.02 then
			return
		end
		Blaze.field(d, mid, t, r, on, TONE, 0.6)
		local out = 1 - Ease.inCubic(Ease.at(t, long - 0.9, long - 0.1))
		crown(d, CFrame.new(mid) * f.Rotation, r * 1.02, 6.4, 3.4, 0, 0.55 + 0.25 * math.sin(t * 3.1), 0.8 * on, t, function(i: number): number
			return Ease.back(Ease.at(t, 1.5 + 0.03 * i, 1.75 + 0.03 * i)) * out
		end)
		if t > long - 0.9 then
			for i = 1, 9 do
				local a = (ORDER[i] * 36 + 180) / 360 * TAU
				local at = (CFrame.new(mid) * f.Rotation * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -r * 1.02)).Position
				G.rubble(d, at, t - (long - 0.8), 3, 0.6, 7, i, nil)
			end
		end
	end,
	cues = {
		{ 0.0, "sound", "archdrake.wings" }, { 0.24, "sound", "archdrake.step" }, { 0.24, "shake", 0.5 }, { 0.3, "vignette", 0.6, "1A0608" }, { CALL, "sound", "archdrake.roar" }, { CALL, "shake", 0.7 }, { CALL, "split", 0.5 }, { CALL, "haze", 0.4 },
		{ 0.78, "sound", "any.heave" }, { JUMP, "sound", "archdrake.wings" }, { JUMP, "sound", "archdrake.flare" }, { JUMP, "shake", 0.7 }, { BURST, "sound", "archdrake.sky" }, { BURST, "sound", "any.boom" }, { BURST, "split", 0.5 }, { BURST, "shake", 0.5 },
		{ FALL, "sound", "archdrake.sun" }, { 1.78, "sound", "hush" },
		{ "hit", "sound", "any.boom.big" }, { "hit", "sound", "hit.land.big" }, { "hit", "impact", 0.07 }, { "hit", "stop", 0.09 }, { "hit", "shake", 1.2 }, { "hit", "split", 0.9 }, { "hit", "haze", 0.5 },
		{ OPEN, "sound", "archdrake.roar" }, { OPEN, "sound", "archdrake.flare" }, { OPEN, "impact", 0.04 }, { OPEN, "shake", 0.9 }, { OPEN, "split", 0.8 },
		{ RISE, "sound", "any.dig" }, { RISE, "sound", "colossus.stones" }, { RISE, "shake", 0.6 }, { 2.84, "shake", 0.5 }, { CROWN, "sound", "burst.S" }, { CROWN, "sound", "archdrake.sky" }, { CROWN, "sound", "any.boom.big" }, { CROWN, "impact", 0.06 }, { CROWN, "stop", 0.1 }, { CROWN, "shake", 1.3 }, { CROWN, "split", 1 }, { CROWN, "haze", 0.6 },
		{ CROWN + 0.2, "sound", "fire.crackle" },
	},
}

-- what goes on burning where it was. c.to, c.radius, c.time
Drake["archdrake.linger"] = {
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
-- it breathes at the floor in front of its feet, and the fire runs away from it in rows
Drake["archdrake.wild1"] = {
	length = function(c: any): number
		return c.hit + 1.3
	end,
	draw = function(d: D, t: number, c: any)
		local range, half = c.attack.range or 30, math.rad((c.attack.angle or 70) / 2)
		local mouth: Vector3 = c.socket("Mouth").Position
		local foot: Vector3 = S.ground(c, (c.root * CFrame.new(0, 0, -range * 0.22)).Position, 0.1).Position
		local h = t - c.hit
		if h < 0 then
			local x = Ease.at(t, 0.1, c.hit)
			d:ball(mouth, Vector3.one * (0.5 + 1.3 * x * x), HOT, 0.9 * x)
			d:emit("embers", CFrame.new(mouth), Vector3.new(2, 2, 2), 1, 1.4 * x)
			d:light(mouth, TONE.glow, 14, 1.3 * x)
			Blaze.veins(d, S.ground(c, c.root.Position, 0.1) * CFrame.new(0, 0, -range * 0.1), range * 0.6, 0.8 * x, { arms = 7, steps = 3, seed = 4, heat = 0.6, t = t, tone = TONE, bare = true })
			return
		end
		stream(d, mouth, foot, 3.6, Ease.at(h, 0, 0.05), Ease.inQuad(Ease.at(h, 0.4, 0.62)), 1 - Ease.at(h, 0.46, 0.64), t, 4)
		for row = 0, if d.low then 1 else 3 do
			local x = Ease.outQuad(Ease.at(h - 0.07 * row, 0, 0.42))
			local on = (1 - Ease.at(h, 0.5 + 0.08 * row, 1 + 0.08 * row)) * (1 - 0.17 * row)
			if x > 0 and on > 0.03 then
				local far = range * (0.22 + 0.76 * x) * (1 - 0.13 * row)
				local n = if d.low then 6 else 11
				for i = 1, n do
					local a = ((i - 0.5) / n - 0.5) * 2 * half * (0.6 + 0.4 * x)
					local out = (c.root * CFrame.Angles(0, a, 0)).LookVector
					local own = t * 2.4 + i * 0.37 + row
					Blaze.tongue(d, S.ground(c, c.root.Position + out * far, 0.05).Position, UP + out * 0.6, (5.4 + 1.6 * Ease.rand(i + math.floor(own))) * on, 0.1 + 0.85 * (own % 1), t, i * 1.7 + row * 5, TONE, (i + row) % 2 == 0)
				end
			end
		end
		d:light(foot + UP * 3, TONE.glow, 40, 1.3 * (1 - Ease.at(h, 0.3, 0.9)))
	end,
	cues = { { 0.05, "sound", "archdrake.growl" }, { "hit", "sound", "archdrake.breath" }, { "hit", "sound", "archdrake.fan" }, { "hit", "shake", 0.6 }, { "hit", "split", 0.4 }, { "hit", "haze", 0.3 } },
}
Drake["archdrake.wild2"] = {
	length = shedEnd, draw = shed,
	cues = { { 0.05, "sound", "archdrake.roar" }, { 0.5, "sound", "archdrake.wings" }, { "each", "sound", "archdrake.flare" }, { "each", "shake", 0.35 }, { "last", "split", 0.4 } },
}
-- the nine horns, only as large as the place they are meant for
Drake["archdrake.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.6
	end,
	draw = function(d: D, t: number, c: any)
		local at: Vector3 = S.ground(c, S.hit(c, 1).at, 0).Position
		local r = c.attack.radius or 17
		local h = t - c.hit
		local yaw = CFrame.new(at) * c.root.Rotation
		Blaze.veins(d, at + UP * 0.2, r, 1.5 * Ease.at(t, 0.2, c.hit), { arms = 9, steps = 3, seed = 6, heat = 0.3 + 0.7 * Ease.at(t, 0.2, c.hit), alpha = 1 - Ease.at(h, 1.1, 1.6), t = t, tone = TONE, bare = d.low })
		if h < 0 then
			local x = Ease.at(t, c.hit * 0.4, c.hit)
			d:emit("embers", CFrame.new(at + UP * 2), Vector3.new(r * 1.4, 2, r * 1.4), 1.4, 2 * x)
			d:light(at + UP * 3, TONE.glow, r * 2, x)
			return
		end
		local down = Ease.inCubic(Ease.at(h, 1.0, 1.5))
		crown(d, yaw, r * 0.94, 13, 8, 0, 1 - 0.6 * Ease.at(h, 0.3, 1.2), 1 - Ease.at(h, 0.6, 1.1), t, function(i: number): number
			return sway(i, h / 0.1) * (1 - down)
		end)
		Blaze.column(d, at, t, Ease.at(h, 0, 0.95), 4, 26, 3, false, TONE)
		Blaze.front(d, at + UP * 0.2, t, r * 0.9 * Ease.outCubic(Ease.at(h, 0, 0.3)), 6, 1 - Ease.at(h, 0.3, 0.7), TONE)
		Blaze.blast(d, at + UP, h, r * 0.8, TONE)
		G.blow(d, c, at + UP * 3, UP, h, r * 0.6, BLOW, 4)
		S.wave(d, CFrame.new(at + UP * 0.5), Ease.at(h, 0, 0.45), 3, r * 1.25, 2.6, HOT, 0.9, DEEP)
	end,
	cues = { { 0.1, "sound", "archdrake.roar" }, { "hit", "sound", "archdrake.sky" }, { "hit", "sound", "any.boom.big" }, { "hit", "shake", 1 }, { "hit", "split", 0.7 }, { "hit", "haze", 0.4 } },
}

return Drake
