--!strict
-- Fire spells. Fire is sharp and hungry: long tongues of flame with a dark red edge and a white-hot heart.
-- Ember flies, Flare falls like a signal, Fire Wheel spins around you, Wildfire takes the whole field.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local DrawModule = require(ReplicatedStorage.Shared.Kit.Draw)
local S = require(script.Parent.Parent.Common.Shapes)

local Ease = Kit.Ease
local along = DrawModule.along
local rand = Ease.rand
local TAU = 2 * math.pi
type Draw = DrawModule.Draw

local UP = Vector3.new(0, 1, 0)

-- A burning spearhead flying along fly. Tongues of flame lick back from it and real fire stays hanging on its way.
local function comet(d: Draw, c: S.Cast, fly: (number) -> (Vector3, number), t: number, width: number, seed: number)
	local col = c.color
	for i = 1, if d.low then 2 else 5 do -- fire left on the way, every 0.05 seconds
		local at = 0.05 * i - 0.02
		local q, qx = fly(at)
		if qx > 0 and qx < 1 then
			S.soft(d, c, t, at, "flame", q, { n = 3, size = width * 1.15, colors = { col.light, col.main, col.deep }, wide = Vector3.new(0.5, 0.5, 0.5) * width, speed = { 0.5, 3 }, rise = 7, seed = i }, seed)
		end
	end
	local p, x = fly(t)
	if x <= 0 or x >= 1 then
		return
	end
	local dir = (p - fly(t - 0.03))
	if dir.Magnitude < 0.01 then
		return
	end
	local back = along(p, -dir)
	local jump = math.floor(t * 30)
	for i = 1, if d.low then 2 else 5 do -- licks that whip about behind the head
		local s = seed + i * 3.1 + jump
		local a = i / 5 * TAU + rand(s) * 1.5
		local cf = back * CFrame.new(math.cos(a) * width * 0.28, width * 0.1, math.sin(a) * width * 0.28) * CFrame.Angles((rand(s + 1) - 0.5) * 0.7, 0, (rand(s + 2) - 0.5) * 0.7)
		d:cone(cf, width * 0.3, width * (1.6 + 1.5 * rand(s + 3)), if i % 2 == 0 then col.deep else col.main, 1)
	end
	S.tongue(d, c, back, width * 1.05, width * 3.6, 1)
	d:cone(along(p, dir), width * 0.5, width * 0.95, col.main, 1)
	d:cone(along(p - dir.Unit * width * 0.1, dir), width * 0.3, width * 1.35, S.white, 1)
	d:light(p, col.glow, 12, 1.4)
end

return {
	["fire.basic"] = {
		length = function(c: S.Cast): number
			return c.hit + 0.14
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local fly = S.flight(c, 1, S.swing(c, 4, 1.5))
			local big = S.grow(c)
			S.launch(d, c, t, 2 * big)
			S.streak(d, fly, t, 0.16, 6, 0.7 * big, c.color.light, 0.7)
			comet(d, c, fly, t, 1.5 * big, c.seed)
			for i = 1, if d.low then 1 else 3 do
				local q, x = fly(t - 0.05 * i)
				if x > 0 and x < 1 then
					d:ball(q + Vector3.new(rand(i + c.seed) - 0.5, 0.4 * i, rand(i * 3 + c.seed) - 0.5), 0.2, c.color.light, 1 - i * 0.22)
				end
			end
			S.land(d, c, t, S.hit(c, 1), 3.2 * big, c.seed)
		end,
		cues = { { 0, "sound", "fire.cast" } },
	},

	-- A spark climbs, turns over and comes down as a pillar of flame.
	["fire.skill1"] = {
		length = function(c: S.Cast): number
			return c.hit + 0.95
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col, radius = c.color, c.attack.radius or 9
			local at: Vector3 = c.to
			local hit = c.hit
			local late = t - hit
			if late < 0 then
				-- the spark goes up and over, the floor lights up where it will land
				local a: Vector3 = c.from.Position
				local top = at + Vector3.new(0, 20, 0)
				local function fly(s: number): (Vector3, number)
					local x = s / hit
					local k = math.clamp(x, 0, 1)
					local mid = a:Lerp(top, 0.5) + Vector3.new(0, 9, 0)
					if k < 0.55 then
						local q = k / 0.55
						return a * ((1 - q) * (1 - q)) + mid * (2 * q * (1 - q)) + top * (q * q), x
					end
					return top:Lerp(at + Vector3.new(0, 1, 0), Ease.inQuad((k - 0.55) / 0.45)), x
				end
				S.launch(d, c, t, 2.4)
				S.streak(d, fly, t, hit * 0.4, 8, 0.8, col.light, 0.9)
				comet(d, c, fly, t, 1.5, c.seed)
				local x = Ease.outQuad(math.clamp(t / hit, 0, 1))
				local ground = S.ground(c, at)
				d:ring(ground, radius * (1.5 - 0.5 * x), 0.35, col.main, x)
				d:ring(ground * CFrame.new(0, -0.02, 0), radius * (1.5 - 0.5 * x) + 0.12, 0.6, col.deep, x)
				d:disc(ground, radius * 0.4 * x, col.main, 0.35 * x)
				return
			end
			local ground = S.ground(c, at)
			local fade = 1 - Ease.at(late, 0.55, 0.95)
			d:disc(ground * CFrame.new(0, -0.04, 0), radius * 0.86 * Ease.outQuint(Ease.at(late, 0, 0.15)), S.ink, 0.6 * fade)
			-- pillar in the middle, then a flower of flames around it
			S.flame(d, c, at, 6.4, 17, Ease.at(late, 0, 0.72), t, c.seed)
			local n = if d.low then 5 else 7
			for i = 1, n do
				local a = i / n * TAU + c.seed
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				local start = 0.05 + 0.02 * (i % 3)
				S.flame(d, c, at + out * radius * 0.52, 2.9, 8 + 2.4 * rand(c.seed + i), Ease.at(late, start, start + 0.56), t, i, out * 0.5)
			end
			S.star(d, c, at + Vector3.new(0, 4, 0), 12 * Ease.outQuint(Ease.at(late, 0, 0.09)), S.white, 1 - Ease.at(late, 0.06, 0.17), 0.3, 8, 0.09, col.main)
			S.wave(d, ground, Ease.at(late, 0, 0.42), 2, radius * 1.35, 1.9, col.main, 1, col.deep)
			S.wave(d, ground, Ease.at(late, 0.09, 0.55), 1, radius * 1.05, 0.8, col.light, 1, col.deep)
			S.puffs(d, c, at + Vector3.new(0, 6, 0), late - 0.2, { n = 8, size = 5, spread = 5.5, rise = 7, life = 0.75, color = S.smoke, seed = c.seed, alpha = 0.85, up = 4 })
			S.soft(d, c, t, hit, "flame", at + Vector3.new(0, 3, 0), { n = 26, size = 5.2, colors = { col.light, col.main, col.deep }, wide = Vector3.new(radius, 4, radius), speed = { 4, 20 }, life = { 0.35, 0.85 }, rise = 26, seed = c.seed })
			S.soft(d, c, t, hit + 0.02, "embers", at + Vector3.new(0, 3, 0), { n = 24, size = 0.75, colors = { col.light, col.main }, wide = Vector3.new(radius, 3, radius), speed = { 8, 30 }, life = { 0.7, 1.7 }, rise = 9, seed = c.seed })
			d:sparks(at + Vector3.new(0, 2, 0), late, { n = 14, seed = c.seed, color = col.light, color2 = col.main, speed = 26, spread = 0.5, gravity = 9, size = 0.42, long = 2.4, life = 0.68, drag = 1.6 })
			d:light(at + Vector3.new(0, 5, 0), col.glow, 34, 3 * fade)
		end,
		cues = { { 0, "sound", "fire.skill1" }, { "hit", "sound", "fire.boom" }, { "hit", "shake", 0.28 } },
	},

	-- Five fireballs chase each other in a ring and throw sparks off the rim, like a pinwheel firework.
	["fire.skill2"] = {
		length = function(c: S.Cast): number
			return c.hit + (c.attack.time or 2.4) + 0.35
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col, radius = c.color, c.attack.radius or 14
			local whole = c.hit + (c.attack.time or 2.4)
			local open = Ease.back(Ease.at(t, 0, 0.32))
			local out = Ease.at(t, whole, whole + 0.35)
			local r = radius * 0.74 * open * (1 + out * 0.8)
			local alpha = 1 - out
			local root: CFrame = c.root
			local spin = -t * 5.4 - 0.5 * t * t * 0.4
			local ground = root * CFrame.new(0, 0.1, 0)
			d:ring(ground * CFrame.new(0, -0.03, 0), r + 0.5, 2.6, col.deep, 0.75 * alpha)
			d:ring(ground, r + 0.1, 1.5, col.main, 0.9 * alpha)
			d:ring(ground * CFrame.new(0, 0.02, 0), r - 0.4, 0.4, col.light, alpha)
			local n = 5
			for i = 1, n do
				local a = spin + i / n * TAU
				local turn = root * CFrame.Angles(0, a, 0)
				local bob = 2.3 + 0.7 * math.sin(t * 7 + i * 2)
				local head = turn * CFrame.new(0, bob, -r)
				-- tail: three arcs behind the head, thinner each time
				for k = 1, if d.low then 1 else 3 do
					local tail = root * CFrame.new(0, bob - 0.12 * k, 0) * CFrame.Angles(0, a + math.rad(9 + 13 * k), 0)
					d:ring(tail, r + 0.2, 1.5 - k * 0.36, if k == 1 then col.light elseif k == 2 then col.main else col.deep, alpha * (1 - k * 0.2), 26)
				end
				local tail = head * CFrame.Angles(0, 0, -math.pi / 2 - 0.15)
				S.tongue(d, c, tail, 2 * alpha, 6.5, alpha)
				d:cone(tail * CFrame.Angles(math.pi, 0, 0), 0.95 * alpha, 1.9, col.main, alpha)
				d:cone(tail * CFrame.new(0, 0.3, 0) * CFrame.Angles(math.pi, 0, 0), 0.55 * alpha, 2.5, S.white, alpha)
				for k = 1, if d.low then 2 else 6 do
					local when = c.hit + (k - 1) * (c.attack.time or 2.4) / 6 + i * 0.04
					if t >= when then
						S.soft(d, c, t, when, "flame", head.Position, { n = 3, size = 2.6, colors = { col.light, col.main, col.deep }, wide = Vector3.new(1.5, 1, 1.5), speed = { 1, 6 }, rise = 14, seed = i + k }, i * 100)
					end
				end
				-- spoke
				d:beam((turn * CFrame.new(0, 1.2, -r * 0.24)).Position, head.Position, 0.3, col.main, 0.55 * alpha)
				-- sparks thrown off the rim
				for k = 1, if d.low then 1 else 3 do
					local life = (t * 2.6 + k / 3 + i * 0.37) % 1
					local from = root * CFrame.Angles(0, a + life * 1.5, 0) * CFrame.new(0, bob, -r)
					local p = from * CFrame.new(-life * 6, life * 2.2 - life * life * 3, -life * 3.5)
					d:ball(p, 0.42 * (1 - life), if k == 1 then col.light else col.main, alpha)
				end
			end
			-- a ring runs out each time the wheel burns
			local gap = c.attack.gap or 0.4
			local beat = (t - c.hit) % gap
			if t > c.hit and t < whole then
				S.wave(d, ground * CFrame.new(0, 0.05, 0), beat / gap, r * 0.8, radius * 1.16, 1.1, col.light, 0.9, col.main)
			end
			d:light((root * CFrame.new(0, 4, 0)).Position, col.glow, 30, 1.6 * alpha)
		end,
		cues = { { 0, "sound", "fire.skill2" }, { "hit", "shake", 0.12 } },
	},

	-- The book breathes in every ember, then the whole field goes up in rings of flame.
	["fire.burst"] = {
		length = function(c: S.Cast): number
			return c.hit + 1.5
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col, radius = c.color, c.attack.radius or 45
			local root: CFrame = c.root
			local mid = root.Position
			local hit = c.hit
			local ground = root * CFrame.new(0, 0.12, 0)
			if t < hit then
				local x = t / hit
				local heart = mid + Vector3.new(0, 6 + 5 * Ease.smooth(x), 0)
				S.glyph(d, ground, 11, col.main, 0.95, t * 1.6, Ease.at(x, 0, 0.55), 5)
				-- embers fall inward to one burning point
				local n = if d.low then 14 else 34
				for i = 1, n do
					local s = i * 1.71 + c.seed
					local own = (t * (1.3 + rand(s)) + rand(s + 1)) % 1
					local a = rand(s + 2) * TAU + own * 3
					local far = 21 * (1 - Ease.inQuad(own))
					local p = heart + Vector3.new(math.cos(a) * far, (rand(s + 3) - 0.62) * 16 * (1 - own), math.sin(a) * far)
					d:ball(p, 0.5 * Ease.bump(own) * (0.4 + x), if i % 3 == 0 then col.light else col.main, Ease.bump(own))
				end
				local w = 1.4 + 4.2 * Ease.inQuad(x) + 0.3 * math.sin(t * 34)
				S.drop(d, c, along(heart, UP), w, w * 1.9, col.deep, col.main, S.white, 1)
				-- the last moment: lines of fire race out over the floor
				local race = Ease.at(t, hit - 0.34, hit)
				if race > 0 then
					local lines = if d.low then 6 else 10
					for i = 1, lines do
						local a = i / lines * TAU + 0.3 * rand(i + c.seed)
						local last = mid + Vector3.new(0, 0.3, 0)
						for k = 1, 4 do
							local r = radius * 0.86 * race * k / 4
							local bend = a + (rand(i * 5 + k) - 0.5) * 0.34
							local p = mid + Vector3.new(math.cos(bend) * r, 0.3, math.sin(bend) * r)
							d:beam(last, p, 1 - k * 0.15, if k > 2 then col.light else col.main, 0.95)
							last = p
						end
					end
				end
				d:light(heart, col.glow, 40, 1 + 3 * x)
				return
			end
			local late = t - hit
			local fade = 1 - Ease.at(late, 0.9, 1.5)
			d:disc(ground * CFrame.new(0, -0.06, 0), radius * 0.94 * Ease.outQuint(Ease.at(late, 0, 0.3)), S.ink, 0.55 * fade)
			S.split(d, c, 1.6 * (1 - Ease.at(late, 0, 0.3)), 0.75 * (1 - Ease.at(late, 0, 0.3)), function(off, color, alpha)
				d:ring(ground + off + Vector3.new(0, 0.2, 0), radius * Ease.outCubic(Ease.at(late, 0, 0.42)), 2.4, color, alpha)
				S.star(d, c, mid + off + Vector3.new(0, 9, 0), 36 * Ease.outQuint(Ease.at(late, 0, 0.1)), color, alpha, 0, 8, 0.06)
			end)
			S.star(d, c, mid + Vector3.new(0, 9, 0), 32 * Ease.outQuint(Ease.at(late, 0, 0.1)), S.white, 1 - Ease.at(late, 0.08, 0.22), 0, 8, 0.075)
			-- the great flame in the middle
			S.flame(d, c, mid, 13, 34, Ease.at(late, 0, 1), t * 0.7, c.seed)
			-- three rings of flames, each a moment later
			for ringNo = 1, 3 do
				local r = radius * (0.08 + 0.27 * ringNo)
				local n = (if d.low then 3 else 4) + ringNo * (if d.low then 1 else 2)
				local start = 0.05 * ringNo
				for i = 1, n do
					local s = ringNo * 13 + i
					local a = (i + ringNo * 0.5) / n * TAU + (rand(s) - 0.5) * 0.3
					local out = Vector3.new(math.cos(a), 0, math.sin(a))
					local x = Ease.at(late, start + 0.08 * rand(s + 2), start + 0.7 + 0.2 * rand(s + 3))
					S.flame(d, c, mid + out * r, 4.6 + 1.5 * rand(s), 12 + 5 * rand(s + 1), x, t, s, out * 0.3, true)
				end
			end
			S.wave(d, ground, Ease.at(late, 0, 0.55), 6, radius * 1.12, 5, col.main, 1, col.deep)
			S.wave(d, ground, Ease.at(late, 0.12, 0.75), 3, radius * 0.95, 2.4, col.light, 1, col.deep)
			S.puffs(d, c, mid + Vector3.new(0, 14, 0), late - 0.4, { n = 18, size = 11, spread = 20, rise = 14, life = 1.05, color = S.smoke, seed = c.seed, alpha = 0.85, up = 10 })
			S.soft(d, c, t, hit, "flame", mid + Vector3.new(0, 4, 0), { n = 46, size = 9, colors = { col.light, col.main, col.deep }, wide = Vector3.new(radius * 1.2, 4, radius * 1.2), speed = { 6, 30 }, life = { 0.4, 1.1 }, rise = 34, seed = c.seed })
			S.soft(d, c, t, hit + 0.05, "embers", mid + Vector3.new(0, 4, 0), { n = 60, size = 1.1, colors = { col.light, col.main }, wide = Vector3.new(radius * 1.4, 6, radius * 1.4), speed = { 10, 46 }, life = { 1, 2.6 }, rise = 9, seed = c.seed })
			d:sparks(mid + Vector3.new(0, 4, 0), late, { n = 22, seed = c.seed, color = col.light, color2 = col.main, speed = 58, spread = 0.75, gravity = 12, size = 0.95, long = 2.2, life = 1.05, drag = 1.5 })
			d:light(mid + Vector3.new(0, 10, 0), col.glow, 60, 4 * fade)
		end,
		cues = {
			{ 0, "sound", "fire.charge" },
			{ "hit", "sound", "fire.burst" },
			{ "hit", "shake", 0.8 },
			{ "hit", "flash", "light" },
			{ "hit", "split", 0.8 },
		},
		scene = S.scene(-1),
	},
}
