--!strict
-- Ink spells. Ink is wet, black and alive, with violet light on it and gold leaf: drops, blots with eyes, and one long stroke of a brush.
-- Inkdrop splats, Blot swallows, Strike Through crosses out the front, Blank Page empties the world and writes one word.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local DrawModule = require(ReplicatedStorage.Shared.Kit.Draw)
local S = require(script.Parent.Parent.Common.Shapes)

local Ease = Kit.Ease
local along = DrawModule.along
local rand = Ease.rand
local TAU = 2 * math.pi
type Draw = DrawModule.Draw

-- Drops thrown up in a ring that fall back down, like a crown.
local function crown(d: Draw, c: S.Cast, at: Vector3, x: number, n: number, radius: number, height: number, size: number, seed: number)
	if x <= 0 or x >= 1 then
		return
	end
	local count = if d.low then math.ceil(n * 0.5) else n
	for i = 1, count do
		local s = seed + i * 1.9
		local a = (i + rand(s) * 0.6) / count * TAU
		local out = Vector3.new(math.cos(a), 0, math.sin(a))
		local high = height * (0.6 + 0.6 * rand(s + 1))
		local p = at + out * radius * (0.35 + 0.8 * Ease.outQuad(x)) + S.UP * high * 4 * x * (1 - x)
		local w = size * (0.6 + 0.7 * rand(s + 2)) * (1 - x ^ 3)
		local dir = out * radius * 0.6 + S.UP * high * 4 * (1 - 2 * x)
		if i % 4 == 0 then
			d:ball(p, w * 0.55, c.color.light, 1)
		else
			S.drop(d, c, along(p, -dir), w, w * 2.4, c.color.main, c.color.deep, nil, 1)
		end
	end
end

-- Two gold eyes that open in the dark.
local function eyes(d: Draw, c: S.Cast, at: Vector3, size: number, open: number, turn: CFrame)
	if open <= 0.03 then
		return
	end
	local face = CFrame.new(at) * turn
	for side = -1, 1, 2 do
		local e = face * CFrame.new(side * size * 0.62, 0, 0) * CFrame.Angles(0, side * 0.3, 0)
		d:ball(e, Vector3.new(size * 0.72, size * 0.12, size * 0.5 * open), c.color.light, 1)
		d:ball(e * CFrame.new(0, size * 0.05, 0), Vector3.new(size * 0.13, size * 0.1, size * 0.44 * open), c.color.deep, 1)
	end
end

-- Pen nib with its point down at cf: gold, split in the middle, wet at the tip.
local function nib(d: Draw, c: S.Cast, cf: CFrame, size: number, alpha: number)
	local down = cf * CFrame.new(0, size * 1.02, 0) * CFrame.Angles(math.pi, 0, 0)
	local near = (S.eye(d, c).Position - cf.Position).Unit * size * 0.1
	d:cone(down, size * 0.4, size * 1.08, c.color.deep, alpha)
	d:cone(down + near, size * 0.33, size * 0.98, S.gold, alpha)
	d:post(cf * CFrame.new(0, size * 1.28, 0), size * 0.62, size * 0.56, c.color.deep, alpha)
	d:post(cf * CFrame.new(0, size * 1.28, 0) + near, size * 0.5, size * 0.52, S.gold, alpha)
	d:post(cf * CFrame.new(0, size * 2.3, 0), size * 0.5, size * 1.6, c.color.main, alpha)
	d:post(cf * CFrame.new(0, size * 1.62, 0), size * 0.66, size * 0.12, c.color.light, alpha)
	d:beam((cf + near * 3.4).Position, (cf * CFrame.new(0, size * 0.72, 0) + near * 3.4).Position, size * 0.035, c.color.deep, alpha)
	d:ball(cf * CFrame.new(0, size * 0.76, 0) + near * 3.3, size * 0.12, c.color.deep, alpha)
end

return {
	-- A fat drop of ink that drips on the way and leaves its mark on the floor.
	["ink.basic"] = {
		length = function(c: S.Cast): number
			return c.hit + 0.45
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col, big = c.color, S.grow(c)
			local fly = S.flight(c, 1, S.swing(c, 4, 3))
			S.launch(d, c, t, 1.9 * big)
			S.streak(d, fly, t, 0.17, 4, 1.5 * big, col.main, 1)
			S.streak(d, fly, t, 0.14, 4, 1.05 * big, col.deep, 1)
			for i = 1, if d.low then 2 else 5 do
				local when = 0.045 * i
				local q, x = fly(when)
				local age = t - when
				if x > 0 and x < 1 and age > 0 and age < 0.35 then
					d:ball(q - S.UP * 22 * age * age, 0.6 * big * (1 - age / 0.35), if i % 3 == 0 then col.light else col.deep, 1)
				end
			end
			local p, x = fly(t)
			if x > 0 and x < 1 then
				local dir = p - fly(t - 0.02)
				if dir.Magnitude > 0.01 then
					local wobble = 1 + 0.12 * math.sin(t * 50)
					S.drop(d, c, along(p, -dir), 2.1 * big * wobble, 3.8 * big, col.glow, col.deep, nil, 1)
					S.glob(d, c, p + (S.eye(d, c).Position - p).Unit * 1.3 * big, 0.6 * big, col.main, col.light, nil, 1)
				end
			end
			local h = S.hit(c, 1)
			local late = t - h.t
			if late > 0 then
				local spread = 2.4 * big * Ease.back(Ease.at(late, 0, 0.12)) * (1 - Ease.inQuad(Ease.at(late, 0.25, 0.45)))
				S.blot(d, h.at, spread * 1.12, col.main, 1, c.seed, 6)
				S.blot(d, h.at + S.UP * 0.05, spread, col.deep, 1, c.seed, 6)
			end
			S.land(d, c, t, h, 2.8 * big, c.seed)
		end,
		cues = { { 0, "sound", "ink.cast" } },
	},

	-- A drop as big as a cart falls and spreads. Something in the puddle opens its eyes.
	["ink.skill1"] = {
		length = function(c: S.Cast): number
			return c.hit + 1.15
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col, radius = c.color, c.attack.radius or 11
			local at: Vector3 = c.to
			local ground = S.ground(c, at)
			local late = t - c.hit
			if late < 0 then
				local x = t / c.hit
				S.launch(d, c, t, 2.4)
				d:ring(ground, radius * (1.4 - 0.4 * x), 0.35, col.main, x)
				d:disc(ground, radius * 0.55 * x, col.deep, 0.5 * x)
				local w = 4.6 * Ease.back(Ease.at(x, 0, 0.45))
				local y = 17 * (1 - Ease.inQuad(Ease.at(x, 0.45, 1))) + 1.5
				S.drop(d, c, CFrame.new(at + S.UP * y), w, w * (1.3 + 0.9 * x), col.main, col.deep, nil, 1)
				d:ball(CFrame.new(at + S.UP * (y + w * 0.1)) + S.eye(d, c).LookVector * -w * 0.62 - S.eye(d, c).RightVector * w * 0.18, Vector3.new(w * 0.16, w * 0.34, w * 0.16), S.white, 1)
				return
			end
			local shrink = 1 - Ease.inQuad(Ease.at(late, 0.75, 1.15))
			local open = Ease.back(Ease.at(late, 0, 0.16)) * shrink
			d:ball(ground * CFrame.new(0, -0.02, 0), Vector3.new(radius * 1.72 * open, 0.16, radius * 1.6 * open), col.main, shrink)
			S.blot(d, at + S.UP * 0.06, radius * 0.92 * open, col.deep, 1, c.seed, 11)
			crown(d, c, at, Ease.at(late, 0, 0.55), 14, radius * 0.8, 6.5, 1.5, c.seed)
			S.wave(d, ground * CFrame.new(0, 0.12, 0), Ease.at(late, 0, 0.42), 2, radius * 1.3, 1.6, col.main, 1, col.deep)
			S.wave(d, ground * CFrame.new(0, 0.16, 0), Ease.at(late, 0.08, 0.5), 1, radius * 1.05, 0.5, col.light, 1)
			local blink = Ease.at(late, 0.2, 0.32) * (1 - Ease.at(late, 0.68, 0.78)) * (if late > 0.46 and late < 0.52 then 0.15 else 1)
			eyes(d, c, (ground * CFrame.new(0, 0.3, 0)).Position, radius * 0.3, blink, (c.root :: CFrame).Rotation)
		end,
		cues = { { 0, "sound", "ink.skill1" }, { "hit", "sound", "ink.splat" }, { "hit", "shake", 0.24 } },
	},

	-- One stroke of a giant brush from right to left. What it covers is crossed out.
	["ink.skill2"] = {
		length = function(c: S.Cast): number
			return c.hit + (c.attack.time or 0.7) + 0.55
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col = c.color
			local far, whole, wide = c.attack.range or 40, c.attack.time or 0.7, c.attack.angle or 180
			local done = c.hit + whole
			local arm = S.arm(c, t)
			local swept = wide * math.clamp((t - c.hit) / whole, 0, 1)
			local dry = Ease.at(t, done + 0.08, done + 0.55)
			if swept > 2 and dry < 1 then
				-- the stroke: wet bands with ragged ends, thinner as they dry
				local bands = if d.low then 5 else 10
				for i = 1, bands do
					local s = c.seed + i * 3.3
					local outer = far * (0.16 + 0.84 * i / bands)
					local thick = far * 0.84 / bands * (1.12 - 0.5 * dry * rand(s)) * (1 - dry * dry)
					local arc = swept * (1 - 0.14 * rand(s + 1) - 0.5 * dry * rand(s + 2))
					local cf = arm * CFrame.new(0, 0.1 + i * 0.012, 0) * CFrame.Angles(0, -math.rad(arc / 2), 0)
					d:ring(cf, outer, thick, if i % 4 == 2 then col.main:Lerp(col.deep, 0.45) else col.deep, 1, arc)
				end
				d:ring(arm * CFrame.new(0, 0.26, 0) * CFrame.Angles(0, -math.rad(swept * 0.47), 0), far * 1.015, 0.55 * (1 - dry), col.light, 1, swept * 0.94)
				d:ring(arm * CFrame.new(0, 0.26, 0) * CFrame.Angles(0, -math.rad(swept * 0.4), 0), far * 0.66, 0.22 * (1 - dry), col.light, 1, swept * 0.7)
			end
			-- the brush itself
			local come = Ease.back(Ease.at(t, 0, c.hit)) * (1 - Ease.inQuad(Ease.at(t, done, done + 0.2)))
			if come > 0.02 then
				local tip = arm * CFrame.new(0, 0.4 + 5 * (1 - math.min(1, come)), -far * 0.6) * CFrame.Angles(-0.35, 0, -0.75)
				local flip = CFrame.Angles(math.pi, 0, 0)
				d:cone(tip * CFrame.new(0, 7, 0) * flip, 3.5 * come, 7.2, col.main, 1)
				d:cone(tip * CFrame.new(0, 7, 0.5) * flip, 3.1 * come, 6.8, col.deep, 1)
				d:post(tip * CFrame.new(0, 7.8, 0), 5.8 * come, 1.8, col.light, 1)
				d:post(tip * CFrame.new(0, 15, 0), 2.6 * come, 13, col.deep, 1)
				d:ball(tip * CFrame.new(0, 21.6, 0), 3.4 * come, col.main, 1)
				-- ink thrown off the front edge
				if t > c.hit and t < done then
					for i = 1, if d.low then 3 else 8 do
						local own = (t * 5 + i / 8) % 1
						local p = arm * CFrame.Angles(0, -own * 0.25, 0) * CFrame.new(0, 1 + 5 * own * (1 - own) * 3, -far * (0.2 + 0.8 * rand(i * 3)))
						d:ball(p, 1.1 * (1 - own), if i % 4 == 0 then col.light else col.deep, 1)
					end
				end
			end
			-- crossed out
			for i, h in c.hits or {} do
				local late = t - h.t
				if late > 0 and late < 0.4 then
					local x = late / 0.4
					local at = S.chest(h.at)
					local long = 7.5 * Ease.outQuint(math.min(1, x * 3))
					S.cut(d, c, at, long, 1.1 * (1 - x), 0.62, col.deep, 1)
					S.cut(d, c, at, long, 1.1 * (1 - x), -0.62, col.deep, 1)
					S.cut(d, c, at + S.eye(d, c).LookVector * -0.8, long * 0.9, 0.34 * (1 - x), 0.62, col.light, 1)
					S.cut(d, c, at + S.eye(d, c).LookVector * -0.8, long * 0.9, 0.34 * (1 - x), -0.62, col.light, 1)
				end
				if i >= 6 then
					break
				end
			end
		end,
		cues = { { 0, "sound", "ink.skill2" }, { "hit", "sound", "ink.stroke" }, { "hit", "shake", 0.3 } },
	},

	-- All colour leaves the field. On the empty page a giant pen comes down, and black spreads from the point.
	["ink.burst"] = {
		length = function(c: S.Cast): number
			return c.hit + 1.5
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col, radius = c.color, c.attack.radius or 45
			local root: CFrame = c.root
			local mid = root.Position
			local ground = root * CFrame.new(0, 0.06, 0)
			local hit = c.hit
			local late = t - hit
			-- the empty page
			local spread = Ease.outCubic(Ease.at(t, 0.05, 0.75))
			local leave = Ease.inQuad(Ease.at(late, 0.85, 1.4))
			local r = radius * spread * (1 - leave)
			if r > 0.5 then
				d:disc(ground, r + 1.1, col.deep, 1)
				d:disc(ground * CFrame.new(0, 0.05, 0), r, S.paper, 1)
				d:ring(ground * CFrame.new(0, 0.08, 0), r * 0.95, 0.35, S.gold, 1)
			end
			-- lines write themselves, stop when the pen comes down
			local rows = if d.low then 6 else 11
			for i = 1, rows do
				local z = (i - (rows + 1) / 2) * radius * 1.5 / rows
				local half = math.sqrt(math.max(0, (r * 0.86) ^ 2 - z * z))
				local write = Ease.at(t, 0.3 + 0.04 * i, 0.62 + 0.04 * i)
				if half > 2 and write > 0 and math.abs(z) > 5 then
					local long = half * 2 * write * (0.75 + 0.25 * rand(i))
					d:box(ground * CFrame.new(-half + long / 2, 0.12, z), Vector3.new(long, 0.05, 0.45), col.main:Lerp(S.paper, 0.35), 1 - leave)
				end
			end
			if t < hit then
				local x = t / hit
				S.glyph(d, ground * CFrame.new(0, 0.14, 0), 11, col.main, 0.95, t * 0.7, Ease.at(x, 0, 0.5), 5)
				-- the last colour is pulled up into the pen
				local drop = Ease.inCubic(Ease.at(t, hit - 0.24, hit))
				local come = Ease.back(Ease.at(t, 0.3, 0.7))
				local point = mid + Vector3.new(0, 0.3 + 15 * (1 - drop), 0)
				if come > 0 then
					nib(d, c, CFrame.new(point) * CFrame.Angles(0.16 * (1 - drop), t, 0.14 * (1 - drop)), 9.5 * come, 1)
				end
				local n = if d.low then 9 else 22
				for i = 1, n do
					local s = i * 1.71 + c.seed
					local own = (t * (1 + 0.6 * rand(s)) + rand(s + 1)) % 1
					local a = rand(s + 2) * TAU + own * 4
					local far = 20 * (1 - own) ^ 1.4
					local tone = Color3.fromHSV(rand(s + 3), 0.65, 1)
					d:ball(mid + Vector3.new(math.cos(a) * far, 1 + (point.Y + 6) * own, math.sin(a) * far), 0.75 * Ease.bump(own), tone, 1)
				end
				d:light(mid + S.UP * 10, col.glow, 36, 2 * x)
				return
			end
			local wet = Ease.outQuint(Ease.at(late, 0, 0.3)) * (1 - leave)
			S.blot(d, mid + S.UP * 0.2, radius * 0.62 * wet, col.deep, 1, c.seed, if d.low then 8 else 15)
			d:ring(ground * CFrame.new(0, 0.42, 0), radius * 0.42 * wet, 0.8, col.main, 1 - Ease.at(late, 0.4, 0.8))
			d:ring(ground * CFrame.new(0, 0.44, 0), radius * 0.27 * wet, 0.4, col.light, 1 - Ease.at(late, 0.4, 0.8))
			local lift = Ease.inQuad(Ease.at(late, 0.3, 0.75))
			if lift < 1 then
				nib(d, c, CFrame.new(mid + S.UP * (0.3 + 34 * lift)) * CFrame.Angles(0, late * 2, 0), 9.5 * (1 - lift * 0.6), 1)
			end
			S.split(d, c, 1.8 * (1 - Ease.at(late, 0, 0.36)), 0.9 * (1 - Ease.at(late, 0, 0.36)), function(off, color, alpha)
				d:ring(ground + off + Vector3.new(0, 0.6, 0), radius * Ease.outCubic(Ease.at(late, 0, 0.42)), 2.6, color, alpha)
				S.star(d, c, mid + off + S.UP * 4, 38 * Ease.outQuint(Ease.at(late, 0, 0.1)), color, alpha, 0.2, 10, 0.055)
			end)
			S.star(d, c, mid + S.UP * 4, 36 * Ease.outQuint(Ease.at(late, 0, 0.1)), col.deep, 1 - Ease.at(late, 0.1, 0.26), 0.2, 10, 0.085, col.main)
			S.wave(d, ground * CFrame.new(0, 0.5, 0), Ease.at(late, 0, 0.55), 5, radius * 1.12, 4.6, col.deep, 1, col.main)
			S.wave(d, ground * CFrame.new(0, 0.55, 0), Ease.at(late, 0.12, 0.72), 4, radius * 0.95, 1.4, col.light, 1, col.deep)
			S.puffs(d, c, mid, late, { n = 24, size = 9, spread = radius * 0.7, rise = 9, life = 1.05, color = Color3.fromHex("241B36"), seed = c.seed, up = 2, alpha = 0.8, kind = "smoke" })
			S.soft(d, c, t, hit, "embers", mid + S.UP * 4, { n = 40, size = 0.9, colors = { col.light, col.main }, wide = Vector3.new(radius, 6, radius), speed = { 10, 40 }, life = { 0.6, 1.5 }, rise = 6, seed = c.seed })
			crown(d, c, mid, Ease.at(late, 0, 0.8), 26, radius * 0.72, 15, 3.2, c.seed)
			crown(d, c, mid, Ease.at(late, 0.06, 0.62), 12, radius * 0.34, 22, 2.4, c.seed + 5)
			S.rush(d, c, mid + S.UP * 5, Ease.at(late, 0, 0.4), 14, 60, 20, col.deep, 1, c.seed)
			d:light(mid + S.UP * 10, col.glow, 60, 3 * (1 - leave))
		end,
		cues = {
			{ 0, "sound", "ink.charge" },
			{ "hit", "sound", "ink.burst" },
			{ "hit", "shake", 1 },
			{ "hit", "flash", "light" },
			{ "hit", "split", 1 },
		},
		scene = S.scene(-1, 12),
	},
}
