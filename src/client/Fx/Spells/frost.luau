--!strict
-- Frost spells. Frost has six sides: snow stars, long icicles with a blue edge, and flat white puffs of cold breath.
-- Icicle flies, Cold Ring grows a crown of ice, Hail drops, White Out covers the whole field.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local DrawModule = require(ReplicatedStorage.Shared.Kit.Draw)
local S = require(script.Parent.Parent.Common.Shapes)

local Ease = Kit.Ease
local along = DrawModule.along
local rand = Ease.rand
local TAU = 2 * math.pi
type Draw = DrawModule.Draw

local ICE = Color3.fromHex("7FD3F7")
local PALE = Color3.fromHex("A9D8EE") -- large shapes: pure white would glare
local SNOW = Color3.fromHex("D3ECF6")
local NIGHT = Color3.fromHex("1D4C80") -- the dark edge, so ice also shows on white ground

-- Ice standing on the floor: up 0 to 1 is how far it has grown.
local function pillar(d: Draw, c: S.Cast, at: Vector3, width: number, height: number, lean: Vector3, up: number)
	if up > 0.02 then
		S.gem(d, c, along(at - S.UP * 0.2, S.UP + lean), width, height * up, NIGHT, ICE, S.white, 1, 0)
	end
end

-- Snow star that faces the camera.
local function star(d: Draw, c: S.Cast, at: Vector3, radius: number, turn: number, open: number, alpha: number)
	S.flake(d, S.facing(d, c, at, turn), radius, radius * 0.1, PALE, alpha, open, c.color.deep)
end

-- Loose snow that drifts and turns.
local function snow(d: Draw, at: Vector3, t: number, n: number, radius: number, height: number, size: number, seed: number, alpha: number, wind: number)
	local count = if d.low then math.ceil(n * 0.4) else n
	for i = 1, count do
		local s = seed + i * 2.13
		local own = (t * (0.5 + 0.4 * rand(s)) + rand(s + 1)) % 1
		local a = rand(s + 2) * TAU + t * wind + own * 1.4
		local r = radius * (0.25 + 0.75 * rand(s + 3))
		local p = at + Vector3.new(math.cos(a) * r, height * (1 - own), math.sin(a) * r)
		local w = size * (0.5 + 0.8 * rand(s + 4)) * Ease.bump(own)
		d:ball(CFrame.new(p) * CFrame.Angles(t * 3 + s, s, t * 2), Vector3.new(w, w * 0.3, w), if i % 4 == 0 then ICE else S.white, alpha)
	end
end

return {
	-- An icicle flies point first in a cloud of cold breath and ends in a snow star.
	["frost.basic"] = {
		length = function(c: S.Cast): number
			return c.hit + 0.34
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col, big = c.color, S.grow(c)
			local fly = S.flight(c, 1, S.swing(c, 3, 1))
			S.launch(d, c, t, 1.9 * big)
			S.streak(d, fly, t, 0.17, 4, 0.55 * big, SNOW, 0.75)
			for i = 1, if d.low then 2 else 5 do -- cold breath hangs on its way, with splinters falling out of it
				local when = 0.045 * i - 0.02
				local q, x = fly(when)
				if x > 0 and x < 1 then
					S.soft(d, c, t, when, "mist", q, { n = 3, size = 1.9 * big, colors = { S.white, SNOW, ICE }, wide = Vector3.new(0.6, 0.6, 0.6), speed = { 0.5, 3 }, rise = -1, seed = i })
					d:sparks(q, t - when, { n = 2, seed = c.seed + i * 3, color = S.white, color2 = ICE, speed = 4, gravity = 18, size = 0.32 * big, long = 2.4, life = 0.3 })
				end
			end
			local p, x = fly(t)
			if x > 0 and x < 1 then
				local dir = p - fly(t - 0.02)
				if dir.Magnitude > 0.01 then
					S.gem(d, c, along(p, dir) * CFrame.Angles(0, t * 14, 0), 1.25 * big, 3.6 * big, NIGHT, ICE, S.white, 1, 0.16)
				end
			end
			local h = S.hit(c, 1)
			local late = t - h.t
			if late > 0 and late < 0.34 then
				star(d, c, S.chest(h.at), 2.7 * big, c.seed + late * 2, Ease.outQuint(Ease.at(late, 0, 0.1)), 1 - Ease.at(late, 0.16, 0.34))
			end
			S.land(d, c, t, h, 2.6 * big, c.seed)
			if late > 0 then
				S.puffs(d, c, S.chest(h.at) - S.UP, late, { n = 4, size = 1.5 * big, spread = 2 * big, rise = 1, life = 0.32, color = SNOW, rim = col.deep, seed = c.seed })
			end
		end,
		cues = { { 0, "sound", "frost.cast" } },
	},

	-- Cold runs over the floor as a snow star, and a crown of ice stands up where it passes.
	["frost.skill1"] = {
		length = function(c: S.Cast): number
			return S.ringStart(c) + (c.attack.range or 26) / (c.attack.speed or 50) + 0.62
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col = c.color
			local far, speed = c.attack.range or 26, c.attack.speed or 50
			local begin = S.ringStart(c)
			local whole = begin + far / speed
			local ground = (c.root :: CFrame) * CFrame.new(0, 0.12, 0)
			local r = math.clamp((t - begin) * speed, 0, far)
			local fade = 1 - Ease.at(t, whole + 0.3, whole + 0.6)
			S.wave(d, ground, Ease.at(t, 0, 0.28), 1, 6, 1.2, SNOW, 1, col.deep)
			if r > 0.5 and fade > 0 then
				d:disc(ground * CFrame.new(0, -0.05, 0), r, ICE, 0.28 * fade)
				S.flake(d, ground, far, 0.6, PALE, fade, r / far)
				local front = 1 - Ease.at(t, whole, whole + 0.16)
				d:ring(ground * CFrame.new(0, 0.02, 0), r + 0.5, 1.9, col.deep, front)
				d:ring(ground * CFrame.new(0, 0.05, 0), r + 0.2, 1.1, SNOW, front)
			end
			for ringNo = 1, 3 do
				local at = far * (0.06 + 0.3 * ringNo)
				local n = if d.low then 2 + ringNo * 2 else 3 + ringNo * 3
				local start = begin + at / speed
				for i = 1, n do
					local s = ringNo * 9 + i
					local a = (i + ringNo * 0.5) / n * TAU
					local out = Vector3.new(math.cos(a), 0, math.sin(a))
					local up = Ease.back(Ease.at(t, start, start + 0.12)) * (1 - Ease.inQuad(Ease.at(t, start + 0.4 + 0.1 * rand(s), start + 0.62)))
					pillar(d, c, ground.Position + out * at, 1.7 + 0.8 * rand(s), 3.4 + 2.4 * rand(s + 1) + ringNo * 0.5, out * 0.42, up)
				end
			end
		end,
		cues = { { 0, "sound", "frost.skill1" }, { "hit", "sound", "frost.grow" }, { "hit", "shake", 0.16 } },
	},

	-- Ten lumps of ice fall in a row, break, and leave snow stars on the floor.
	["frost.skill2"] = {
		length = function(c: S.Cast): number
			return S.last(c) + 0.36
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col = c.color
			local radius = c.attack.radius or 5
			for i = 1, c.attack.count or 10 do
				local h = S.hit(c, i)
				local late = t - h.t
				local s = c.seed + i * 1.7
				local ground = S.ground(c, h.at)
				if late > -0.34 and late < 0 then
					local x = 1 + late / 0.34
					local p = h.at + Vector3.new(5 * (1 - x), 32 * (1 - x) + 1, 2 * (1 - x))
					local dir = Vector3.new(-5, -32, -2)
					d:ring(ground, radius * (1.3 - 0.5 * x), 0.3, col.main, x)
					S.gem(d, c, along(p, dir) * CFrame.Angles(0, s, 0), 1.9 + 0.7 * rand(s), 4 + rand(s + 1), NIGHT, ICE, S.white, 1, 0.5)
					d:beam(p - dir.Unit * 8, p - dir.Unit * 1.5, 0.7, SNOW, 0.7)
				elseif late >= 0 and late < 0.36 then
					local fade = 1 - Ease.at(late, 0.2, 0.36)
					S.flake(d, ground * CFrame.Angles(0, s, 0), radius * 0.8, 0.34, SNOW, fade, Ease.outQuint(Ease.at(late, 0, 0.12)), nil, 1)
					S.wave(d, ground, Ease.at(late, 0, 0.3), 0.8, radius, 0.9, SNOW, 1, col.deep)
					for k = 1, 2 do
						local a = k / 2 * TAU + s
						local out = Vector3.new(math.cos(a), 0, math.sin(a))
						pillar(d, c, h.at + out * 1.1, 0.9, 2.2 + rand(s + k), out * 0.7, Ease.back(Ease.at(late, 0, 0.09)) * fade)
					end
				end
			end
		end,
		cues = { { 0, "sound", "frost.skill2" }, { "each", "sound", "frost.crack" }, { "each", "shake", 0.08 } },
	},

	-- A snow star as wide as the field freezes into the floor. One white breath, and ice stands everywhere.
	["frost.burst"] = {
		length = function(c: S.Cast): number
			return c.hit + 1.5
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col, radius = c.color, c.attack.radius or 45
			local root: CFrame = c.root
			local mid = root.Position
			local ground = root * CFrame.new(0, 0.12, 0)
			local hit = c.hit
			local late = t - hit
			local fade = 1 - Ease.at(late, 0.95, 1.5)
			S.flake(d, ground * CFrame.Angles(0, 0.2, 0), radius * 0.95, 1, PALE, fade, Ease.smooth(Ease.at(t, 0.05, hit)), if late > 0 then col.deep else nil)
			if t < hit then
				local x = t / hit
				d:disc(ground * CFrame.new(0, -0.06, 0), radius * 0.9 * x, ICE, 0.3 * x)
				-- a great snow star turns behind the caster
				star(d, c, (root * CFrame.new(0, 10, 7)).Position, 10, t * 0.7, Ease.outCubic(Ease.at(t, 0.15, 0.85)), 1)
				snow(d, mid, t * 1.6, 34, 20, 18, 0.7, c.seed, 1, 2.4 * x)
				-- breath gathers at the feet
				S.puffs(d, c, mid, t * 0.5, { n = 6, size = 3, spread = 7, rise = 1, life = 0.6, color = SNOW, rim = col.deep, seed = 2 })
				d:light(mid + S.UP * 6, col.glow, 36, 1.2 * x)
				return
			end
			S.split(d, c, 1.6 * (1 - Ease.at(late, 0, 0.32)), 0.75 * (1 - Ease.at(late, 0, 0.32)), function(off, color, alpha)
				d:ring(ground + off + Vector3.new(0, 0.4, 0), radius * Ease.outCubic(Ease.at(late, 0, 0.42)), 2.4, color, alpha)
				S.star(d, c, mid + off + S.UP * 8, 36 * Ease.outQuint(Ease.at(late, 0, 0.1)), color, alpha, 0, 12, 0.05)
			end)
			S.star(d, c, mid + S.UP * 8, 32 * Ease.outQuint(Ease.at(late, 0, 0.1)), S.white, 1 - Ease.at(late, 0.08, 0.22), 0, 12, 0.06, col.main)
			-- the white breath rolls out as a low wall
			local roll = Ease.at(late, 0, 0.5)
			if roll < 1 then
				local n = if d.low then 9 else 18
				local r = 4 + (radius - 4) * Ease.outQuad(roll)
				for i = 1, n do -- splinters of ice driven in front of it
					local a = i / n * TAU + rand(i) * 0.3
					local out = Vector3.new(math.cos(a), 0, math.sin(a))
					d:cone(along(mid + out * r + S.UP * (0.6 + 1.4 * rand(i * 7)), out + S.UP * 0.15), 0.5 * (1 - roll), 5 + 4 * rand(i * 3), if i % 2 == 0 then ICE else S.white, 1 - roll * roll)
				end
			end
			S.puffs(d, c, mid, late, { n = 26, bunch = 1, size = 8, spread = radius * 0.92, rise = 1.5, life = 0.8, color = SNOW, seed = c.seed, up = 1.6, kind = "mist" })
			S.soft(d, c, t, hit, "mist", mid + S.UP * 2, { n = 30, size = 11, colors = { S.white, SNOW, ICE }, wide = Vector3.new(radius * 1.2, 2, radius * 1.2), speed = { 4, 16 }, life = { 0.8, 1.6 }, rise = 0.5, seed = c.seed })
			S.wave(d, ground, Ease.at(late, 0.06, 0.65), 5, radius * 1.1, 3, S.white, 1, col.deep)
			-- the ice: small in front, tall at the edge. It breaks from the middle outward
			for ringNo = 1, 3 do
				local at = radius * (0.02 + 0.28 * ringNo)
				local n = if d.low then 2 + ringNo * 2 else 3 + ringNo * 3
				local start = 0.05 + 0.07 * ringNo
				local stop = 0.8 + 0.09 * ringNo
				for i = 1, n do
					local s = ringNo * 13 + i
					local a = (i + ringNo * 0.37) / n * TAU + rand(s) * 0.2
					local out = Vector3.new(math.cos(a), 0, math.sin(a))
					local up = Ease.back(Ease.at(late, start, start + 0.16))
					local spot = mid + out * at
					local tall = 7 + 5 * rand(s + 1) + ringNo * 1.6
					if late < stop then
						pillar(d, c, spot, 3 + 1.2 * rand(s + 2), tall, out * 0.32, up)
						if i % 2 == 0 or ringNo == 1 then
							pillar(d, c, spot + Vector3.new(-out.Z, 0, out.X) * 2, 1.7, tall * 0.5, out * 0.5 + Vector3.new(-out.Z, 0, out.X) * 0.5, up)
						end
					elseif late < stop + 0.42 then
						d:sparks(spot + S.UP * tall * 0.4, late - stop, { n = 5, seed = s, color = S.white, color2 = ICE, speed = 17, gravity = 30, size = 1.1, life = 0.31, kind = "box" })
					end
				end
			end
			snow(d, mid, t * 1.6, 30, radius * 0.8, 24, 1.2, c.seed + 4, fade, 1.2)
			d:light(mid + S.UP * 10, col.glow, 60, 1.8 * fade)
		end,
		cues = {
			{ 0, "sound", "frost.charge" },
			{ "hit", "sound", "frost.burst" },
			{ "hit", "shake", 0.8 },
			{ "hit", "flash", "light" },
			{ "hit", "split", 0.8 },
		},
		scene = S.scene(1, 5),
	},
}
