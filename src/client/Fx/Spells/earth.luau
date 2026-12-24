--!strict
-- Earth spells. Earth is heavy and angular: dark rock with moss on top, cracks that glow green, low dust.
-- Pebble tumbles, Stone Teeth bite, Boulder Rain drops, Landslide turns the ground over.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local DrawModule = require(ReplicatedStorage.Shared.Kit.Draw)
local S = require(script.Parent.Parent.Common.Shapes)

local Ease = Kit.Ease
local rand = Ease.rand
local TAU = 2 * math.pi
type Draw = DrawModule.Draw

local STONE = Color3.fromHex("6B5733")
local FACE = Color3.fromHex("A98C5A") -- the side the light falls on
local DUST = Color3.fromHex("C9B78C")

-- One rock tooth: dark rim, stone body and a light face.
local function tooth(d: Draw, c: S.Cast, at: Vector3, width: number, height: number, lean: Vector3, up: number)
	if up > 0.01 then
		S.spike(d, c, at, width, height * up, 1, lean, S.ink, STONE, FACE, 1)
	end
end

return {
	["earth.basic"] = {
		length = function(c: S.Cast): number
			return c.hit + 0.26
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col = c.color
			local fly = S.flight(c, 1, S.swing(c, 3, 4))
			local big = S.grow(c)
			S.launch(d, c, t, 1.8 * big)
			S.streak(d, fly, t, 0.13, 4, 0.9 * big, DUST, 0.6)
			local p, x = fly(t)
			if x > 0 and x < 1 then
				local cf = CFrame.new(p) * CFrame.Angles(t * 16, t * 9, c.seed)
				S.rock(d, cf, 2.3 * big, STONE, col.main)
			end
			for i = 1, if d.low then 2 else 5 do
				local age = t - 0.05 * i
				local q, qx = fly(age)
				if qx > 0 and qx < 1 then
					local w = 0.75 * (1 - i / 6.5)
					d:ball(q + Vector3.new(rand(i + c.seed) - 0.5, -0.25 * i * 0.4, rand(i * 2 + c.seed) - 0.5), w, DUST, 0.85 - i * 0.12, "smooth")
				end
			end
			S.land(d, c, t, S.hit(c, 1), 2.8 * big, c.seed)
		end,
		cues = { { 0, "sound", "earth.cast" } },
	},

	-- Two rows of stone teeth close along a line, front to back.
	["earth.skill1"] = {
		length = function(c: S.Cast): number
			return c.hit + 1
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col = c.color
			local far, half = c.attack.range or 40, c.attack.radius or 5
			local root: CFrame = c.root
			local begin = math.max(0, c.hit - 0.24)
			local reach = Ease.at(t, 0, c.hit)
			local fade = 1 - Ease.at(t, c.hit + 0.62, c.hit + 1)
			-- the crack runs ahead
			local steps = if d.low then 4 else 6
			local last = (root * CFrame.new(0, 0.08, -2)).Position
			for i = 1, steps do
				local f = i / steps
				if f <= reach + 0.12 then
					local p = (root * CFrame.new((rand(c.seed + i) - 0.5) * 2.6, 0.08, -2 - (far - 2) * f)).Position
					local mid = CFrame.lookAt((last + p) / 2, p)
					local long = (p - last).Magnitude
					d:box(mid, Vector3.new(1.5, 0.06, long + 0.4), S.ink, fade, "smooth")
					d:box(mid * CFrame.new(0, 0.05, 0), Vector3.new(0.55, 0.06, long), col.glow, fade)
					last = p
				end
			end
			local count = if d.low then 5 else 8
			local ahead, right = root.LookVector, root.RightVector
			for i = 1, count do
				local f = (i - 0.4) / count
				local start = begin + f * 0.3
				local rise = Ease.back(Ease.at(t, start, start + 0.13))
				local sink = Ease.at(t, c.hit + 0.5 + f * 0.16, c.hit + 0.78 + f * 0.16)
				local up = math.max(0, rise * (1 - sink * sink))
				local z = -3 - (far - 4) * f
				local s = c.seed + i * 1.9
				local side = if i % 2 == 0 then 1 else -1
				-- a big tooth, then two small ones on the open side
				tooth(d, c, (root * CFrame.new(side * half * 0.22, -0.2, z)).Position, 3.9, 7 + 3.2 * rand(s), ahead * 0.28 + right * side * 0.12, up)
				tooth(d, c, (root * CFrame.new(-side * half * 0.62, -0.2, z + 1.3)).Position, 2.5, 4 + 1.8 * rand(s + 1), ahead * 0.2 - right * side * 0.4, up)
				if not d.low then
					tooth(d, c, (root * CFrame.new(side * half * 0.86, -0.2, z - 1)).Position, 2, 2.8 + 1.4 * rand(s + 2), ahead * 0.1 + right * side * 0.6, up)
				end
				-- dust and chips where it breaks through
				local age = t - start
				if age > 0 and age < 0.6 then
					local at = (root * CFrame.new(0, 0.1, z)).Position
					S.puffs(d, c, at, age, { n = 1, size = 3.8, spread = half * 0.9, rise = 1.8, life = 0.46, color = DUST, seed = i })
					if i % 2 == 0 then
						d:sparks(at, age, { n = 3, seed = i, color = STONE, color2 = col.main, speed = 19, spread = 0.4, gravity = 46, size = 0.7, life = 0.44, kind = "box", mat = "smooth" })
					end
				end
			end
		end,
		cues = { { 0, "sound", "earth.skill1" }, { "hit", "sound", "earth.crack" }, { "hit", "shake", 0.3 } },
	},

	-- Boulders drop one after another. Each one shows its shadow first and leaves a cracked dent.
	["earth.skill2"] = {
		length = function(c: S.Cast): number
			return S.last(c) + 0.54
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col = c.color
			local radius = c.attack.radius or 7
			for i = 1, c.attack.count or 6 do
				local h = S.hit(c, i)
				local fall = 0.42
				local s = c.seed + i * 2.3
				local at = h.at
				local late = t - h.t
				local size = 5 + 1.4 * rand(s)
				if late > -fall and late < 0 then
					local x = 1 + late / fall
					local ground = CFrame.new(at.X, at.Y + 0.1, at.Z)
					d:disc(ground, radius * (0.25 + 0.6 * x), S.ink, 0.5 * x)
					d:ring(ground * CFrame.new(0, 0.03, 0), radius * (0.25 + 0.6 * x), 0.3, col.main, 0.9 * x)
					local y = 34 * (1 - x * x) + size * 0.35
					local p = at + Vector3.new(0, y, 0)
					S.rock(d, CFrame.new(p) * CFrame.Angles(t * 5 + s, s, t * 4), size, STONE, col.main)
					d:beam(p + Vector3.new(0, 10, 0), p, size * 0.5, col.light, 0.35)
				elseif late >= 0 and late < 0.54 then
					local fade = 1 - Ease.at(late, 0.3, 0.54)
					S.cracks(d, at, radius, 3, Ease.outQuint(Ease.at(late, 0, 0.1)), S.ink, col.glow, fade, s, 2)
					S.rock(d, CFrame.new(at + Vector3.new(0, size * (0.22 - 0.5 * Ease.at(late, 0.26, 0.54)), 0)) * CFrame.Angles(s, s * 2, s * 3), size * (0.7 + 0.3 * fade), STONE, col.main)
					S.wave(d, CFrame.new(at.X, at.Y + 0.14, at.Z), Ease.at(late, 0, 0.36), size * 0.4, radius * 1.15, 1, col.light, 0.95, col.deep)
					S.puffs(d, c, at, late, { n = 3, size = 3.4, spread = radius * 0.8, rise = 1.6, life = 0.42, color = DUST, seed = s, alpha = 0.75 })
					d:sparks(at, late, { n = 4, seed = s, color = STONE, color2 = col.main, speed = 20, spread = 0.45, gravity = 50, size = 0.8, life = 0.4, kind = "box", mat = "smooth" })
				end
			end
		end,
		cues = {
			{ 0, "sound", "earth.skill2" },
			{ "each", "sound", "earth.thud" },
			{ "each", "shake", 0.14 },
		},
	},

	-- Stones lift off the floor, then three rings of ground tip up like a flower and slam back.
	["earth.burst"] = {
		length = function(c: S.Cast): number
			return c.hit + 1.5
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col, radius = c.color, c.attack.radius or 45
			local root: CFrame = c.root
			local mid = root.Position
			local ground = root * CFrame.new(0, 0.1, 0)
			local hit = c.hit
			local open = Ease.at(t, 0.1, hit)
			local fade = 1 - Ease.at(t, hit + 0.95, hit + 1.5)
			S.cracks(d, mid, radius * (0.3 + 0.7 * Ease.at(t, hit - 0.12, hit + 0.1)), 9, Ease.outQuad(open), S.ink, col.glow, fade, c.seed)
			if t < hit then
				local x = t / hit
				S.glyph(d, ground, 11, col.main, 0.95, t * 0.8, Ease.at(x, 0, 0.5), 4)
				local n = if d.low then 6 else 12
				local eye = S.eye(d, c).Position
				for i = 1, n do
					local s = i * 1.9 + c.seed
					local a = i / n * TAU + t * (0.5 + 0.5 * x)
					local r = 7 + 12 * rand(s)
					local lift = Ease.smooth(Ease.at(x, 0.12 * rand(s + 1), 0.8)) * (4 + 11 * rand(s + 2))
					local shake = 0.18 * x * math.sin(t * 60 + i)
					local p = mid + Vector3.new(math.cos(a) * r + shake, lift - 0.4, math.sin(a) * r)
					local size = 1.6 + 2 * rand(s + 3)
					if (p - eye).Magnitude > size + 5 then -- none of them in the lens
						S.rock(d, CFrame.new(p) * CFrame.Angles(t * 2 + s, t * 1.4, s), size, STONE, col.main)
					end
				end
				d:motes(mid, t, { n = 14, radius = 14, height = 12, color = col.glow, size = 0.5, period = 1.1, alpha = x })
				d:light(mid + Vector3.new(0, 3, 0), col.glow, 34, 2.4 * x)
				return
			end
			local late = t - hit
			S.split(d, c, 1.6 * (1 - Ease.at(late, 0, 0.3)), 0.75 * (1 - Ease.at(late, 0, 0.3)), function(off, color, alpha)
				d:ring(ground + off + Vector3.new(0, 0.4, 0), radius * Ease.outCubic(Ease.at(late, 0, 0.42)), 2.6, color, alpha)
				S.star(d, c, mid + off + Vector3.new(0, 6, 0), 34 * Ease.outQuint(Ease.at(late, 0, 0.1)), color, alpha, 0.4, 8, 0.07)
			end)
			S.star(d, c, mid + Vector3.new(0, 6, 0), 28 * Ease.outQuint(Ease.at(late, 0, 0.1)), col.light, 1 - Ease.at(late, 0.08, 0.2), 0.4, 8, 0.1)
			for ringNo = 1, 3 do
				local r = radius * (0.05 + 0.27 * ringNo)
				local n = (if d.low then 4 else 5) + ringNo * (if d.low then 2 else 3)
				local start = 0.075 * (ringNo - 1)
				for i = 1, n do
					local s = ringNo * 11 + i
					local a = (i + ringNo * 0.5) / n * TAU
					local dir = Vector3.new(math.cos(a), 0, math.sin(a))
					local wide = r * TAU / n * 0.82
					local rise = Ease.back(Ease.at(late, start, start + 0.16))
					local drop = Ease.inCubic(Ease.at(late, 0.72 + start, 1.05 + start))
					S.slab(d, mid + dir * r * (0.94 + 0.12 * rand(s + 1)), dir, wide * (0.8 + 0.4 * rand(s + 2)), 6 + 6 * rand(s) + ringNo, rise * (1 - drop), if i % 2 == 0 then STONE else FACE, if i % 3 == 0 then col.light else col.main, 1, s)
				end
				local at = CFrame.new(mid.X, mid.Y + 0.16, mid.Z)
				S.wave(d, at, Ease.at(late, start, start + 0.45), r * 0.6, r * 1.35, 2.6, DUST, 0.95, col.deep)
			end
			S.puffs(d, c, mid, late, { n = 14, size = 10, spread = radius * 0.86, rise = 5, life = 1.2, color = DUST, seed = c.seed, alpha = 0.7 })
			d:sparks(mid + Vector3.new(0, 1, 0), late, { n = 22, seed = c.seed, color = STONE, color2 = col.main, speed = 62, spread = 0.62, gravity = 62, size = 2, life = 1.05, kind = "box", mat = "smooth" })
			d:light(mid + Vector3.new(0, 8, 0), col.glow, 60, 3.4 * fade)
		end,
		cues = {
			{ 0, "sound", "earth.charge" },
			{ "hit", "sound", "earth.burst" },
			{ "hit", "shake", 1 },
			{ "hit", "flash", "light" },
			{ "hit", "split", 0.8 },
		},
		scene = S.scene(1),
	},
}
