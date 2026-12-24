--!strict
-- Storm spells. Storm is violet, crooked and never still: every bolt has a dark edge and a white heart and changes shape as you look.
-- Spark cracks, Fork jumps, Thunder Rain falls from its own small cloud, Kite Storm calls the sky down on six strings.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local DrawModule = require(ReplicatedStorage.Shared.Kit.Draw)
local S = require(script.Parent.Parent.Common.Shapes)

local Ease = Kit.Ease
local rand = Ease.rand
local TAU = 2 * math.pi
type Draw = DrawModule.Draw

local CLOUD = Color3.fromHex("4A4066")

-- Lightning from a to b: dark edge, violet body, white heart. It takes a new shape about 20 times a second.
local function bolt(d: Draw, c: S.Cast, a: Vector3, b: Vector3, width: number, t: number, seed: number, alpha: number, wild: number?)
	if width < 0.03 or alpha < 0.02 then
		return
	end
	local shape = seed + math.floor(t * 20) * 7.3
	local bend = wild or 0.13
	local near = (S.eye(d, c).Position - (a + b) / 2).Unit * width -- each layer sits a little closer to the camera
	if not d.low then
		d:zap(a, b, width * 1.75, c.color.deep, alpha, shape, bend)
	end
	d:zap(a + near * 0.7, b + near * 0.7, width * 1.1, c.color.main, alpha, shape, bend)
	d:zap(a + near * 1.3, b + near * 1.3, width * 0.5, S.white, alpha, shape, bend)
end

-- Short side branches that leave a bolt.
local function branches(d: Draw, c: S.Cast, a: Vector3, b: Vector3, width: number, t: number, seed: number, n: number, long: number)
	if d.low then
		return
	end
	local shape = seed + math.floor(t * 20) * 3.7
	for i = 1, n do
		local p = a:Lerp(b, 0.2 + 0.6 * i / (n + 1))
		local dir = (b - a).Unit + Vector3.new(rand(shape + i) - 0.5, rand(shape + i * 2) - 0.6, rand(shape + i * 3) - 0.5) * 2.4
		local q = p + dir.Unit * long * (0.6 + 0.6 * rand(shape + i * 4))
		local mid = p:Lerp(q, 0.5) + Vector3.new(rand(shape + i * 5) - 0.5, 0, rand(shape + i * 6) - 0.5) * long * 0.4
		d:beam(p, mid, width, c.color.main, 1)
		d:beam(mid, q, width * 0.55, c.color.light, 1)
	end
end

-- Thunder cloud: heavy dark layers without hard edges, with real smoke in between. grow 0 to 1. long: seconds it stays.
local function cloud(d: Draw, c: S.Cast, at: Vector3, wide: number, t: number, grow: number, n: number, flash: number, long: number)
	for i = 0, 2 do -- the smoke comes in three breaths
		S.soft(d, c, t, 0.05 + i * long * 0.28, "smoke", at, {
			n = n * 2, size = wide * 1.05, colors = { CLOUD:Lerp(S.ink, 0.25), CLOUD, CLOUD:Lerp(S.ink, 0.4) }, wide = Vector3.new(wide * 1.8, wide * 0.16, wide * 1.3),
			life = { long * 0.4, long * 0.6 }, speed = { 0.5, 2.5 }, rise = 0, see = 1.2, seed = i + 1,
		})
	end
	if grow <= 0 then
		return
	end
	local count = if d.low then math.ceil(n * 0.6) else n
	for i = 1, count do
		local a = i / count * TAU + rand(i) * 0.6
		local r = wide * (0.25 + 0.7 * rand(i * 3.1)) * grow
		local p = at + Vector3.new(math.cos(a) * r, math.sin(t * 2 + i) * 0.4 + rand(i * 5) * 1.6, math.sin(a) * r * 0.7)
		local size = wide * (0.34 + 0.26 * rand(i * 7)) * grow
		local cf = S.facing(d, c, p, i + t * 0.1)
		local lit = flash * (0.35 + 0.5 * rand(i * 11 + math.floor(t * 24)))
		-- several thin layers, each wider and fainter, so the edge melts away
		local body = CLOUD:Lerp(S.ink, 0.35 * rand(i)):Lerp(c.color.main, lit)
		d:disc(cf - cf.UpVector * wide * 0.5, size * 1.45, S.ink:Lerp(c.color.deep, 0.4), 0.13)
		d:disc(cf - cf.UpVector * wide * 0.4, size * 1.2, S.ink:Lerp(c.color.deep, 0.5), 0.22)
		d:disc(cf, size * 0.95, body, 0.36)
		if not d.low then
			d:disc(cf * CFrame.new(-size * 0.08, 0.05, -size * 0.1), size * 0.68, body, 0.4)
			d:disc(cf * CFrame.new(-size * 0.2, 0.1, -size * 0.24), size * 0.4, CLOUD:Lerp(c.color.light, 0.05 + lit * 0.8), 0.32)
		end
	end
end

-- Kite: a long diamond with a cross, a tail of bows and a string to the hand.
local function kite(d: Draw, c: S.Cast, cf: CFrame, size: number, hand: Vector3, t: number, seed: number, lit: number)
	local col = c.color
	if size < 0.1 then
		return
	end
	local back = cf * CFrame.new(0, 0, -size * 0.1)
	d:cone(back, size * 0.46, size * 0.62, col.deep, 1)
	d:cone(back * CFrame.Angles(math.pi, 0, 0), size * 0.46, size * 1.02, col.deep, 1)
	local face = col.main:Lerp(S.white, lit * 0.7)
	d:cone(cf, size * 0.37, size * 0.5, face, 1)
	d:cone(cf * CFrame.Angles(math.pi, 0, 0), size * 0.37, size * 0.84, face, 1)
	d:box(cf * CFrame.new(0, -size * 0.14, size * 0.2), Vector3.new(size * 0.07, size * 1.2, size * 0.07), S.gold, 1)
	d:box(cf * CFrame.new(0, 0, size * 0.3), Vector3.new(size * 0.76, size * 0.07, size * 0.07), S.gold, 1)
	if not d.low then
		for i = 1, 3 do
			local p = cf * CFrame.new(math.sin(t * 6 + seed + i) * size * 0.22, -size * (0.85 + i * 0.34), 0)
			d:box(p * CFrame.Angles(0, 0, math.sin(t * 7 + i) * 0.6), Vector3.new(size * 0.3, size * 0.12, size * 0.06), if i % 2 == 0 then S.gold else col.light, 1)
		end
	end
	d:beam(hand, cf.Position, 0.1, col.light, 0.9)
end

return {
	-- A crooked spark. For a moment its whole path hangs in the air.
	["storm.basic"] = {
		length = function(c: S.Cast): number
			return c.hit + 0.24
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col, big = c.color, S.grow(c)
			local fly = S.flight(c, 1, S.swing(c, 3))
			local h = S.hit(c, 1)
			S.launch(d, c, t, 2 * big)
			local head, x = fly(t)
			if x > 0 and x < 1 then
				local tail = fly(math.max(0, t - 0.1))
				bolt(d, c, tail, head, 0.42 * big, t, c.seed, 1, 0.2)
				branches(d, c, tail, head, 0.16 * big, t, c.seed, 2, 2.4 * big)
				d:ball(head, 1.1 * big, col.main, 1)
				d:ball(head, 0.6 * big, S.white, 1)
			end
			local late = t - h.t
			if late > 0 and late < 0.16 then
				local k = 1 - late / 0.16
				d:zap(c.from.Position, S.chest(h.at), 0.34 * big * k, col.main, k, c.seed, 0.08)
				d:zap(c.from.Position, S.chest(h.at), 0.14 * big * k, S.white, k, c.seed, 0.08)
			end
			S.land(d, c, t, h, 3.4 * big, c.seed)
		end,
		cues = { { 0, "sound", "storm.cast" } },
	},

	-- One bolt that never finds the ground: it leaps from foe to foe and forks on the way.
	["storm.skill1"] = {
		length = function(c: S.Cast): number
			return S.last(c) + 0.36
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col = c.color
			S.launch(d, c, t, 2.8)
			local from: Vector3 = c.from.Position
			for i = 1, c.attack.count or 5 do
				local h = S.hit(c, i)
				local to = S.chest(h.at)
				local late = t - h.t
				if late > -0.03 and late < 0.24 then
					local k = 1 - Ease.at(late, 0.08, 0.24)
					bolt(d, c, from, to, 0.62 * k, t, c.seed + i * 11, 1, 0.16)
					if late < 0.12 then
						branches(d, c, from, to, 0.24, t, c.seed + i * 5, 3, 4.5)
					end
				end
				if late > 0 and late < 0.36 then
					S.star(d, c, to, 4.6 * Ease.outQuint(Ease.at(late, 0, 0.07)), S.white, 1 - Ease.at(late, 0.05, 0.16), i, 6, 0.12, col.main)
					S.wave(d, S.ground(c, h.at), Ease.at(late, 0, 0.32), 0.8, 5, 0.8, col.main, 1, col.deep)
				end
				from = to
			end
		end,
		cues = { { 0, "sound", "storm.skill1" }, { "each", "sound", "storm.zap" }, { "each", "shake", 0.09 } },
	},

	-- A small cloud slides in and drops eight bolts. Each place glows before it is struck.
	["storm.skill2"] = {
		length = function(c: S.Cast): number
			return S.last(c) + 0.5
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col = c.color
			local last = S.last(c)
			local sky = c.to + Vector3.new(0, 25, 0)
			local grow = Ease.back(Ease.at(t, 0, 0.3)) * (1 - Ease.inQuad(Ease.at(t, last + 0.12, last + 0.5)))
			local flash = 0
			for i = 1, c.attack.count or 8 do
				local h = S.hit(c, i)
				local late = t - h.t
				local ground = S.ground(c, h.at)
				local radius = c.attack.radius or 6
				if late > -0.32 and late < 0 then
					local x = 1 + late / 0.32
					d:ring(ground, radius * (1.35 - 0.55 * x), 0.35, col.main, x)
					d:disc(ground, radius * 0.5 * x, col.deep, 0.5 * x)
				elseif late >= 0 and late < 0.5 then
					local k = 1 - Ease.at(late, 0.07, 0.19)
					flash = math.max(flash, k)
					if k > 0 then
						local top = Vector3.new(h.at.X * 0.75 + sky.X * 0.25, sky.Y, h.at.Z * 0.75 + sky.Z * 0.25)
						bolt(d, c, top, h.at, 1.05 * k, t, i * 13 + c.seed, 1, 0.12)
						branches(d, c, top, h.at, 0.3, t, i * 5 + c.seed, 1, 6)
					end
					d:disc(ground, radius * 0.62, S.ink, 0.6 * (1 - Ease.at(late, 0.25, 0.5)))
					S.star(d, c, h.at + S.UP * 1.5, 6 * Ease.outQuint(Ease.at(late, 0, 0.07)), S.white, 1 - Ease.at(late, 0.05, 0.15), i, 6, 0.1, col.main)
					S.wave(d, ground, Ease.at(late, 0, 0.36), 1, radius * 1.2, 1.3, col.main, 1, col.deep)
					d:sparks(h.at + S.UP * 0.4, late, { n = 4, seed = i, color = col.light, color2 = col.main, speed = 22, spread = 0.5, gravity = 44, size = 0.3, long = 3, life = 0.36 })
				end
			end
			cloud(d, c, sky, 11, t, grow, 8, if c.calm then flash * 0.3 else flash, last + 0.4)
		end,
		cues = { { 0, "sound", "storm.skill2" }, { "each", "sound", "storm.thunder" }, { "each", "shake", 0.13 } },
	},

	-- Six kites climb into a black sky. The sky strikes all of them at once and runs down the strings.
	["storm.burst"] = {
		length = function(c: S.Cast): number
			return c.hit + 1.4
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col, radius = c.color, c.attack.radius or 45
			local root: CFrame = c.root
			local mid = root.Position
			local ground = root * CFrame.new(0, 0.12, 0)
			local hit = c.hit
			local late = t - hit
			local gone = Ease.inQuad(Ease.at(late, 0.55, 1.05))
			local strike = if late > 0 then 1 - Ease.at(late, 0.16, 0.42) else 0
			local flicker = if c.calm then 0.5 else 0.6 + 0.4 * math.sin(t * 70)
			-- sky
			local grow = Ease.outCubic(Ease.at(t, 0.05, 0.7)) * (1 - gone)
			cloud(d, c, mid + S.UP * 33, 26, t, grow, 12, strike * 0.8 * flicker, hit + 0.9)
			-- kites
			local kites = if d.low then 4 else 5
			local hand = mid + S.UP * 5.5
			for i = 1, kites do
				local s = i * 2.3 + c.seed
				local a = i / kites * TAU + 0.4 + t * 0.35
				local climb = Ease.back(Ease.at(t, 0.1 + 0.05 * i, 0.55 + 0.05 * i))
				local far = 5 + 9 * climb
				local p = mid + Vector3.new(math.cos(a) * far, 4 + 14 * climb + math.sin(t * 5 + s) * 0.8 + 10 * gone, math.sin(a) * far)
				local face = S.facing(d, c, p) * CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.Angles(0, 0, 0.35 * math.sin(t * 4 + s) + 0.3)
				kite(d, c, face, 4.6 * math.min(1, climb) * (1 - gone), hand, t, s, strike)
				if t < hit then
					-- little lights run up the string
					local own = (t * 2.2 + rand(s)) % 1
					d:ball(hand:Lerp(p, own), 0.7 * Ease.bump(own) * climb, S.white, 1)
				elseif strike > 0 then
					local b = i / kites * TAU + 0.4
					local reach = radius * (0.5 + 0.36 * rand(s))
					local foot = mid + Vector3.new(math.cos(b) * reach, 0, math.sin(b) * reach)
					local shape = s * 7 + math.floor(t * 20) * 7.3
					d:beam(p + S.UP * 16 + Vector3.new(rand(shape) - 0.5, 0, rand(shape + 1) - 0.5) * 7, p, 0.8 * strike, col.light, 1)
					local near = S.eye(d, c).LookVector * -1.2
					d:zap(p, foot, 1.6 * strike, col.main, 1, shape + 5, 0.13)
					d:zap(p + near, foot + near, 0.6 * strike, S.white, 1, shape + 5, 0.13)
				end
				if late > 0 then
					local b = i / kites * TAU + 0.4
					local reach = radius * (0.5 + 0.36 * rand(s))
					local spot = CFrame.new(mid + Vector3.new(math.cos(b) * reach, 0.14, math.sin(b) * reach))
					S.wave(d, spot, Ease.at(late, 0.02, 0.45), 1, 13, 1.8, col.light, 1, col.deep)
					d:disc(spot * CFrame.new(0, -0.05, 0), 5, S.ink, 0.6 * (1 - Ease.at(late, 0.6, 1.2)))
				end
			end
			if t < hit then
				local x = t / hit
				S.glyph(d, ground, 11, col.main, 0.95, t * 1.8, Ease.at(x, 0, 0.5), 3)
				-- crackle over the floor
				local n = if d.low then 3 else 6
				for i = 1, n do
					local s = i * 3.7 + math.floor(t * 14) * 5.1
					local a = rand(s) * TAU
					local p = mid + Vector3.new(math.cos(a) * 9, 0.3, math.sin(a) * 9) * (0.5 + rand(s + 1))
					d:zap(p, p + Vector3.new(rand(s + 2) - 0.5, rand(s + 3) * 0.8, rand(s + 4) - 0.5) * 9 * x, 0.2, col.light, x, s, 0.3)
				end
				d:light(mid + S.UP * 12, col.glow, 40, (1 + 2 * x) * flicker)
				return
			end
			-- the great bolt
			S.split(d, c, 1.8 * (1 - Ease.at(late, 0, 0.32)), 0.8 * (1 - Ease.at(late, 0, 0.32)), function(off, color, alpha)
				d:ring(ground + off + Vector3.new(0, 0.4, 0), radius * Ease.outCubic(Ease.at(late, 0, 0.4)), 2.4, color, alpha)
				d:zap(mid + off + S.UP * 40, mid + off, 3.4 * strike, color, alpha, c.seed + math.floor(t * 20) * 7.3, 0.1)
			end)
			bolt(d, c, mid + S.UP * 40, mid, 4.4 * strike, t, c.seed, 1, 0.1)
			S.star(d, c, mid + S.UP * 3, 34 * Ease.outQuint(Ease.at(late, 0, 0.09)), S.white, 1 - Ease.at(late, 0.07, 0.2), 0, 8, 0.07, col.main)
			S.wave(d, ground, Ease.at(late, 0, 0.5), 5, radius * 1.12, 4.4, col.light, 1, col.deep)
			S.wave(d, ground, Ease.at(late, 0.14, 0.75), 4, radius * 0.95, 2, col.main, 1, col.deep)
			S.cracks(d, mid, radius * 0.55, 6, Ease.outQuint(Ease.at(late, 0, 0.1)), S.ink, col.glow, 1 - Ease.at(late, 0.8, 1.4), c.seed)
			S.soft(d, c, t, hit, "embers", mid + S.UP * 3, { n = 50, size = 1, colors = { S.white, col.light, col.main }, wide = Vector3.new(radius, 4, radius), speed = { 20, 70 }, life = { 0.4, 1.3 }, rise = 6, seed = c.seed })
			S.puffs(d, c, mid, late, { n = 20, size = 8, spread = radius * 0.7, rise = 5, life = 1, color = CLOUD:Lerp(S.white, 0.25), seed = c.seed, up = 2, kind = "dust" })
			d:sparks(mid + S.UP * 2, late, { n = 20, seed = c.seed, color = col.light, color2 = col.main, speed = 70, spread = 0.7, gravity = 40, size = 0.7, long = 3.4, life = 0.8, drag = 1 })
			d:light(mid + S.UP * 10, col.glow, 60, 4.5 * (1 - gone) * flicker)
		end,
		cues = {
			{ 0, "sound", "storm.charge" },
			{ "hit", "sound", "storm.burst" },
			{ "hit", "shake", 1 },
			{ "hit", "flash", "light" },
			{ "hit", "split", 1 },
		},
		scene = S.scene(-1, 13),
	},
}
