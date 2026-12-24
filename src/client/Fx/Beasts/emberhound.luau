--!strict
-- Ember Hound's attacks: Cinder Bite, Three Barks and Gatefall, and the three it uses as a wild beast.
-- It was a gate's watchdog. The gate burned down, the hound kept the fire and the gate.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local G = require(script.Parent.Grimfx)
local Ease, Draw, Blaze = Kit.Ease, Kit.Draw, Kit.Blaze
type D = Kit.Draw

local hex = Color3.fromHex
local WHITE, HOT, FLAME, EMBER, SOOT, IRON, RUST = hex("FFF4D0"), hex("FFC24A"), hex("FF7A1A"), hex("A8320A"), hex("1C1410"), hex("3B3531"), hex("6B3A22")
local TONE: G.Blow = { hot = WHITE, light = HOT, main = FLAME, deep = EMBER, points = 7 }
local UP = Vector3.new(0, 1, 0)
local HELL = Blaze.hellTone

local Emberhound = {}
Emberhound["emberhound.fight"] = { move = G.prowl({ beat = 0.62, near = 5, far = 11, bank = 24 }), clip = "run" }

-- small fires where its paws were. x: how far it has come, gone: how far they have burnt down
local function trail(d: D, c: any, from: Vector3, to: Vector3, t: number, x: number, gone: number, seed: number)
	local way = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	if way.Magnitude < 1 or gone >= 1 then
		return
	end
	local dir = way.Unit
	local across = Vector3.new(-dir.Z, 0, dir.X)
	local n = math.clamp(math.floor(way.Magnitude / 1.7), 2, if d.low then 6 else 13)
	for i = 1, n do
		local k = (i - 0.5) / n
		local on = math.clamp((x - k) * 9, 0, 1) * (1 - Ease.at(gone, 0.55 * k, 0.45 + 0.55 * k))
		if on > 0.03 then
			local spot = S.ground(c, from + way * k + across * (if i % 2 == 0 then 0.55 else -0.55), 0.04)
			d:disc(spot, 0.62, SOOT, on)
			G.flame(d, spot.Position, (1.5 + 1.3 * Ease.rand(i + seed)) * on, 0.15 + 0.3 * ((t * 3 + i * 0.37) % 1), t, i + seed, dir * -0.4)
		end
	end
end

-- ───── Cinder Bite ─────
local function bite(t: number, c: any): CFrame?
	return if t < c.hit + 0.34 then G.dash(math.min(t, c.hit), c, 4.2, 5, 1.6) else nil
end
Emberhound["emberhound.basic"] = {
	length = function(c: any): number
		return c.hit + 0.8
	end,
	move = bite,
	draw = function(d: D, t: number, c: any)
		local cf = bite(math.min(t, c.hit), c) or c.root
		trail(d, c, c.home.Position, cf.Position, t, 1.04 * Ease.at(t, 0, c.hit), Ease.at(t, c.hit + 0.05, c.hit + 0.75), c.seed or 1)
		local at = S.chest(c.target())
		local dir = cf.LookVector
		local shut = Ease.inCubic(Ease.at(t, c.hit - 0.13, c.hit))
		if t > c.hit - 0.13 and t < c.hit + 0.2 then
			local gone = Ease.at(t, c.hit + 0.05, c.hit + 0.2)
			G.jaws(d, CFrame.lookAt(at, at + dir), 1 - shut, 2.7 * (1 + 0.14 * gone), 1 - gone, FLAME, WHITE)
		end
		local h = t - c.hit
		if h >= 0 then
			G.blow(d, c, at, dir, h, 5.2, TONE, c.seed or 1)
			if h < 0.1 then
				d:emit("burst", CFrame.new(at), Vector3.new(1.4, 1.4, 1.4), 0.7, 1)
				d:emit("fireball", CFrame.new(at), Vector3.new(1.2, 1.2, 1.2), 0.8, 0.8)
			end
			for i = 1, if d.low then 4 else 8 do
				local a = i / 8 * 6.283 + (c.seed or 0)
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				G.flame(d, S.ground(c, at + out * (0.8 + 1.8 * Ease.outCubic(Ease.at(h, 0, 0.3))), 0).Position, 3.6 * (1 - Ease.at(h, 0.2, 0.7)), Ease.at(h, 0, 0.7), t, i, out * 0.7)
			end
		end
	end,
	cues = { { 0.02, "sound", "emberhound.run" }, { "hit", "sound", "emberhound.bite" }, { "hit", "shake", 0.22 }, { "hit", "split", 0.22 }, { "hit", "burst" } },
}

-- ───── Three Barks ─────
-- a bark is a wall of fire that runs outward. h: seconds since the bark
local function bark(d: D, c: any, floor: CFrame, h: number, t: number, range: number, angle: number, big: number, seed: number)
	local life = 0.62
	if h < 0 or h > life + 0.25 then
		return
	end
	local x = h / life
	local r = 2 + (range - 2) * Ease.outQuad(math.min(1, x))
	S.wave(d, floor, math.min(0.999, x), 2, range, 2 * big, WHITE, 1, FLAME, angle)
	S.wave(d, floor * CFrame.new(0, 0.1, 0), math.clamp(x - 0.1, 0, 0.999), 2, range, 1.1 * big, HOT, 0.9, EMBER, angle)
	local n = math.ceil((if d.low then 6 else 15) * angle / 90)
	for i = 1, n do
		local a = math.rad(angle * ((i - 0.5) / n - 0.5) + 3 * math.sin(i * 7 + seed))
		local far = r * (0.86 + 0.12 * Ease.rand(i * 1.7 + seed))
		local spot = floor * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -far)
		local tall = (3.6 + 2.4 * Ease.rand(i * 3.1 + seed)) * big * (1 - Ease.at(x, 0.55, 1.35))
		if tall > 0.2 then
			G.flame(d, spot.Position, tall, 0.12 + 0.75 * Ease.at(x, 0, 1.3), t, i + seed * 5, spot.LookVector * 0.55)
		end
	end
	if h < 0.1 then
		d:emit("embers", floor * CFrame.new(0, 1, -range * 0.4), Vector3.new(range * 0.5, 1, range * 0.5), 1, 2)
	end
end
local function barks(d: D, t: number, c: any)
	local n = c.attack.count or 3
	local range, angle = c.attack.range or 18, c.attack.angle or 80
	local from = c.root.Position
	local dir = Steps.toward(c, c.to)
	local floor = Steps.facing(Vector3.new(from.X, S.ground(c, from, 0.12).Y, from.Z), from + dir, c.root)
	local mouth: Vector3 = c.socket("Mouth").Position
	if t < c.hit then
		local x = Ease.at(t, 0, c.hit)
		S.rush(d, c, mouth, (t * 2) % 1, 5, 0.6, 9, HOT, 0.9 * x, 3)
		d:light(mouth, FLAME, 14, 2.4 * x)
	end
	for i = 1, n do
		local h = t - G.lands(c, i)
		if h >= 0 then
			local big = if i == n then 1.45 else 0.82 + 0.12 * i
			bark(d, c, floor, h, t, range * (0.8 + 0.2 * i / n), angle, big, i * 1.7)
			for k = 0, 2 do
				local x = Ease.at(h, 0.035 * k, 0.26 + 0.05 * k)
				d:ring(Draw.along(mouth + dir * (0.4 + 5 * x), dir), (0.5 + 3 * Ease.outQuad(x)) * big, 0.55 * (1 - x) * big, if k == 0 then WHITE elseif k == 1 then HOT else FLAME, 1 - x * x)
			end
			S.star(d, c, mouth + dir * 0.4, 3.8 * big * (1 - Ease.at(h, 0, 0.13)), WHITE, 1, i, 7, 0.11, FLAME)
			d:light(mouth + dir * 5, HOT, 26 * big, 3 * (1 - Ease.at(h, 0, 0.4)))
		end
	end
	-- the last one leaves the floor burning
	local l = t - S.last(c)
	if l > 0.1 then
		Blaze.veins(d, floor.Position + dir * range * 0.5, range * 0.42, 1.1 * Ease.at(l, 0.1, 0.35), { arms = if d.low then 5 else 8, seed = 3, heat = 1 - Ease.at(l, 0.4, 1.2), alpha = 1 - Ease.at(l, 0.7, 1.2), t = t })
	end
end
local function barksEnd(c: any): number
	return S.last(c) + 1.2
end
Emberhound["emberhound.special"] = {
	length = barksEnd,
	draw = barks,
	cues = { { 0.05, "sound", "emberhound.growl" }, { "each", "sound", "emberhound.bark" }, { "each", "shake", 0.26 }, { "last", "split", 0.4 }, { "last", "sound", "emberhound.flare" }, { "last", "haze", 0.2 } },
}

-- ───── Gatefall ─────
-- the gate it guards. cf: middle of the foot, bars across x. heat: how far up it glows
local WIDE, HIGH = 15, 13
local function gate(d: D, cf: CFrame, heat: number, size: number, t: number, alpha: number?)
	local a = alpha or 1
	local n = if d.low then 3 else 4
	local step = WIDE / 2 / n
	for i = -n, n do
		local tall = HIGH - 0.5 * math.abs(i)
		local at = cf * CFrame.new(i * step * size, 0, 0)
		d:box(at * CFrame.new(0, (tall * 0.5 + 0.8) * size, 0), Vector3.new(0.62, tall, 0.62) * size, IRON, a, "rust")
		d:box(at * CFrame.new(0, 0.9 * size, 0) * CFrame.Angles(0, 0, math.rad(45)), Vector3.new(0.92, 0.92, 0.4) * size, if heat > 0.1 then HOT else IRON, a, if heat > 0.1 then "neon" else "rust")
		if heat > 0.02 then
			local up = tall * (0.24 + 0.5 * heat) * (0.8 + 0.3 * Ease.rand(i * 3.7))
			for _, z in { -0.32, 0.32 } do
				d:box(at * CFrame.new(0, (up * 0.5 + 0.8) * size, z * size), Vector3.new(0.4, up, 0.06) * size, HOT:Lerp(FLAME, 0.5 + 0.5 * math.sin(t * 9 + i)), a * heat)
			end
		end
	end
	for k = 1, 3 do
		local y = HIGH * (0.2 + 0.3 * k) - 1
		d:box(cf * CFrame.new(0, y * size, 0), Vector3.new(WIDE + 0.8, 0.8, 0.84) * size, if k == 2 then RUST else IRON, a, "rust")
		if heat > 0.1 and k == 1 then
			d:box(cf * CFrame.new(0, y * size, 0), Vector3.new(WIDE, 0.34, 0.92) * size, FLAME, a * heat)
		end
	end
end
local HIT, OVER, UP_AT = 0.75, 1.6, 0.42
local BIG = 2.1
local function leap(t: number, c: any): (CFrame, number)
	local from: Vector3 = (c.home or c.root).Position
	local dir = Steps.toward(c, c.to)
	local to = Vector3.new(c.to.X, from.Y, c.to.Z) - dir * 4.5
	local x = Ease.at(t, UP_AT, HIT)
	local at = from:Lerp(to, Ease.smooth(x)) + UP * 46 * x * (1 - x) * (if x > 0.5 then 1 - 0.2 * (x - 0.5) else 1)
	local size = 0.72 + (BIG - 0.72) * Ease.smooth(Ease.at(t, 0.1, 0.56))
	size += (0.72 - size) * Ease.smooth(Ease.at(t, 1.2, OVER))
	return Steps.facing(at:Lerp(from, Ease.smooth(Ease.at(t, 1.18, OVER))), at + dir * 9, c.root), size
end
Emberhound["emberhound.ultimate"] = {
	hit = HIT,
	length = OVER,
	scene = {
		beast = leap,
		dim = function(t: number): number
			return 0.26 * Ease.at(t, 0, 0.3) * (1 - Ease.at(t, HIT, HIT + 0.2))
		end,
		tint = function(t: number): (Color3, number)
			return FLAME, 0.24 * (if t >= HIT then 1 - Ease.at(t, HIT, HIT + 0.4) else 0)
		end,
	},
	draw = function(d: D, t: number, c: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		local place = CFrame.new(mid) * f.Rotation
		-- it hangs over them on two chains, and the lower ends start to glow
		local show = Ease.outCubic(Ease.at(t, 0.1, 0.34))
		local fall = Ease.inCubic(Ease.at(t, 0.52, HIT))
		local size = 0.4 + 0.6 * show
		if t > 0.1 then
			local shiver = if t > HIT then 0.5 * math.exp(-9 * (t - HIT)) * math.sin(t * 90) else 0.12 * math.sin(t * 50) * show
			local cf = place * CFrame.new(shiver, 21 * (1 - fall) - 1.1 * fall, 0) * CFrame.Angles(0, 0, math.rad(shiver * 2))
			gate(d, cf, if t < HIT then 0.2 + 0.8 * Ease.at(t, 0.3, HIT) else 1, size, t, show)
			if t < HIT then
				for _, side in { -1, 1 } do
					local foot = (cf * CFrame.new(side * WIDE * 0.4 * size, HIGH * size, 0)).Position
					for i = 0, if d.low then 4 else 8 do
						d:box(CFrame.new(foot + UP * (0.7 + 1.5 * i)) * CFrame.Angles(0, if i % 2 == 0 then 0 else math.pi / 2, 0), Vector3.new(0.75, 1.5, 0.24), RUST, show, "rust")
					end
				end
				if not d.low then
					d:emit("embers", cf * CFrame.new(0, 1, 0), Vector3.new(WIDE * 0.8, 1, 1), 0.8, 0.6)
				end
				d:disc(CFrame.new(mid + UP * 0.08), 2 + 6 * show, SOOT, 0.55 * show)
				d:light(mid + UP * 9, FLAME, 34, 2 * show)
			end
		end
		local h = t - HIT
		if h >= 0 then
			local dir = f.LookVector
			G.blow(d, c, mid + UP * 2.4, UP, h, 6, TONE, 2)
			Blaze.blast(d, mid, h, 9, HELL)
			-- the whole gateway burns once, from post to post
			for i = -2, 2 do
				local own = Ease.at(h, 0.03 * math.abs(i), 0.62 + 0.04 * math.abs(i))
				if own > 0 and own < 1 and not (d.low and i % 2 ~= 0) then
					Blaze.column(d, (place * CFrame.new(i * WIDE * 0.22, 0, 0)).Position, t + i, own, 2.7, 19 - 2.5 * math.abs(i), i * 3 + 9, false, HELL)
				end
			end
			for k = 0, 1 do
				S.wave(d, CFrame.new(mid + UP * (0.2 + 0.3 * k)), Ease.at(h, 0.08 * k, 0.5 + 0.1 * k), 2, 19 - 3 * k, 2.6 - k, if k == 0 then WHITE else HOT, 1, if k == 0 then FLAME else EMBER)
			end
			-- fire shoots up along the whole foot of the gate
			for i = 1, if d.low then 7 else 15 do
				local x = (i - 0.5) / 15 * 2 - 1
				local own = Ease.at(h, 0.05 * math.abs(x), 0.75)
				G.flame(d, (place * CFrame.new(x * WIDE * 0.52, 0, 0.7 * (if i % 2 == 0 then 1 else -1))).Position, (9 + 5 * Ease.rand(i * 2.7)) * (1 - 0.7 * own), own, t, i, dir * (if i % 2 == 0 then -0.35 else 0.35), HELL)
			end
			G.rubble(d, mid, h, 14, 1.3, 20, 3, FLAME)
			d:light(mid + UP * 5, HOT, 60, 3.4 * (1 - Ease.at(h, 0, 0.6)))
		end
	end,
	stay = 3,
	-- the gate stays shut for a moment, glowing, and the ground under it burns
	after = function(d: D, t: number, c: any, depth: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		local long = if depth then depth.after else 3
		local on = 1 - Ease.at(t, long - 0.7, long)
		Blaze.char(d, mid, 8, on * Ease.at(t, 0, 0.15), 3)
		Blaze.veins(d, mid + UP * 0.04, 15, 1.2 * Ease.at(t, 0, 0.25), { arms = if d.low then 6 else 11, seed = 5, heat = 1 - 0.7 * Ease.at(t, 0.6, long), alpha = on, t = t })
		-- it is gone before anybody walks here to pick things up, so its bars never fill the screen
		if t > OVER - HIT and t < 1.7 then
			gate(d, CFrame.new(mid) * f.Rotation * CFrame.new(0, -1.1 - 14 * Ease.inCubic(Ease.at(t, 0.9, 1.7)), 0), 1 - 0.8 * Ease.at(t, 0.6, 1.5), 1, t)
		end
		for i = 1, if d.low then 4 else 9 do
			local a = i * 2.4
			local k = (t * 1.3 + i * 0.31) % 1
			G.flame(d, mid + Vector3.new(math.cos(a), 0, math.sin(a)) * (2 + 5.5 * Ease.rand(i)), 3 * on * Ease.bump(0.15 + 0.7 * k), 0.15 + 0.6 * k, t, i)
		end
	end,
	cues = {
		{ 0.02, "sound", "emberhound.growl" }, { 0.12, "sound", "emberhound.chain" }, { UP_AT, "sound", "emberhound.leap" }, { UP_AT, "shake", 0.2 },
		{ "hit", "sound", "emberhound.flare" }, { "hit", "shake", 0.7 }, { "hit", "stop", 0.05 }, { "hit", "split", 0.6 }, { "hit", "haze", 0.35 },
	},
}

-- ───── wild ─────
Emberhound["emberhound.wild1"] = {
	length = function(c: any): number
		return c.hit + 0.9
	end,
	draw = function(d: D, t: number, c: any)
		local from: Vector3 = (c.home or c.root).Position
		trail(d, c, from, c.root.Position, t, 1.04 * Ease.at(t, 0, c.hit), Ease.at(t, c.hit + 0.1, c.hit + 0.85), 3)
		local h = t - c.hit
		if h > -0.13 and h < 0.2 then
			local at = (c.root * CFrame.new(0, 2.2, -3.6)).Position
			G.jaws(d, CFrame.lookAt(at, at + c.root.LookVector), 1 - Ease.inCubic(Ease.at(h, -0.13, 0)), 2.6, 1 - Ease.at(h, 0.05, 0.2), FLAME, WHITE)
		end
		if h >= 0 then
			G.blow(d, c, (c.root * CFrame.new(0, 2.2, -3.6)).Position, c.root.LookVector, h, 5.6, TONE, 1)
		end
	end,
	cues = { { 0.05, "sound", "emberhound.run" }, { "hit", "sound", "emberhound.bite" }, { "hit", "shake", 0.3 } },
}
Emberhound["emberhound.wild2"] = { length = barksEnd, draw = barks, cues = { { 0.05, "sound", "emberhound.growl" }, { "each", "sound", "emberhound.bark" }, { "each", "shake", 0.28 } } }
Emberhound["emberhound.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.2
	end,
	draw = function(d: D, t: number, c: any)
		local at: Vector3 = S.hit(c, 1).at
		local mid = S.ground(c, at, 0).Position
		local r = c.attack.radius or 8
		local h = t - c.hit
		if h < 0 then
			local x = Ease.at(t, 0, c.hit)
			Blaze.veins(d, mid + UP * 0.05, r, x, { arms = 7, seed = 2, heat = 0.4 + 0.6 * x, alpha = x, t = t })
			return
		end
		Blaze.blast(d, mid, h, r * 0.75)
		S.wave(d, CFrame.new(mid + UP * 0.2), Ease.at(h, 0, 0.4), 1, r * 1.1, 2, WHITE, 1, FLAME)
		for i = 1, if d.low then 6 else 12 do
			local a = i / 12 * 6.283
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			G.flame(d, mid + out * r * 0.8 * Ease.outCubic(Ease.at(h, 0, 0.3)), 4.4 * (1 - Ease.at(h, 0.4, 1.1)), Ease.at(h, 0, 1.1), t, i, out * 0.4)
		end
	end,
	cues = { { 0.05, "sound", "emberhound.growl" }, { "hit", "sound", "emberhound.flare" }, { "hit", "shake", 0.6 }, { "hit", "split", 0.4 } },
}

return Emberhound
