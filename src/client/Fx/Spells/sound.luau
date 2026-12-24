--!strict
-- Sound spells. Sound is gold and round: notes on five thin lines, rings of bars that jump like music, and one very large bell.
-- Note sings, Echo rolls outward, Chorus skips from foe to foe up the scale, Great Bell rings over the whole field.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local DrawModule = require(ReplicatedStorage.Shared.Kit.Draw)
local S = require(script.Parent.Parent.Common.Shapes)

local Ease = Kit.Ease
local along = DrawModule.along
local rand = Ease.rand
local TAU = 2 * math.pi
type Draw = DrawModule.Draw
type Fly = (number) -> (Vector3, number)

-- The five lines music is written on, trailing behind something that moves along fly. They sway like a ribbon.
local function staff(d: Draw, c: S.Cast, fly: Fly, t: number, span: number, parts: number, gap: number, alpha: number)
	local lines = if d.low then 3 else 5
	local steps = if d.low then math.ceil(parts / 2) else parts
	local look = S.eye(d, c).LookVector
	for line = 1, lines do
		local off = (line - (lines + 1) / 2) * gap * (if d.low then 1.8 else 1)
		local last: Vector3? = nil
		for i = 0, steps do
			local f = i / steps
			local when = t - span * (1 - f)
			local p, x = fly(when)
			if x > 0 and x < 1.03 then
				local dir = fly(when + 0.02) - fly(when - 0.02)
				local up = dir:Cross(look)
				up = if up.Magnitude < 0.001 then S.UP else up.Unit
				p += up * (off * (0.4 + 0.6 * f) + math.sin(when * 34) * 0.45 * (1 - f * 0.6))
				if last then
					d:beam(last, p, 0.13, if line == 3 then c.color.light else c.color.main, alpha * f)
				end
				last = p
			else
				last = nil
			end
		end
	end
end

-- A ring of bars that jump up and down like the picture of a song.
local function bars(d: Draw, c: S.Cast, cf: CFrame, radius: number, n: number, tall: number, t: number, alpha: number)
	local col = c.color
	local count = if d.low then math.ceil(n * 0.55) else n
	local wide = math.min(1.3, radius * TAU / count * 0.55)
	d:ring(cf * CFrame.new(0, -0.03, 0), radius + 0.35, 1.5, col.deep, alpha)
	d:ring(cf, radius, 0.55, col.light, alpha)
	for i = 1, count do
		local h = tall * (0.25 + 0.75 * math.abs(math.sin(i * 1.9 + t * 17)))
		local at = cf * CFrame.Angles(0, i / count * TAU, 0) * CFrame.new(0, h / 2, -radius)
		d:box(at, Vector3.new(wide, h, 0.35), if i % 3 == 0 then col.deep else col.main, alpha)
	end
end

-- Bell hanging from cf: a round shoulder, a wide skirt and a dark lip. swing in degrees.
local function bell(d: Draw, c: S.Cast, cf: CFrame, size: number, swing: number, alpha: number)
	local col = c.color
	local hang = cf * CFrame.Angles(0, 0, math.rad(swing))
	local front = (S.eye(d, c).Position - (cf * CFrame.new(0, -size * 0.6, 0)).Position).Unit * size * 0.17
	local clap = cf * CFrame.Angles(0, 0, math.rad(-swing * 0.7)) * CFrame.new(0, -size * 1.06, 0)
	d:ball(clap, size * 0.3, col.deep, alpha)
	d:ball(clap + front * 0.6, size * 0.2, col.light, alpha)
	d:ring(hang * CFrame.new(0, size * 0.1, 0) * CFrame.Angles(math.pi / 2, 0, 0), size * 0.17, size * 0.07, col.deep, alpha)
	-- dark outline, then the gold a step nearer to the camera, then a strip of light
	d:ball(hang * CFrame.new(0, -size * 0.42, 0), Vector3.new(size * 0.98, size * 0.94, size * 0.98), col.deep, alpha)
	d:cone(hang * CFrame.new(0, -size * 1.02, 0), size * 0.86, size * 1.02, col.deep, alpha)
	local near = hang + front
	d:ball(near * CFrame.new(0, -size * 0.42, 0), Vector3.new(size * 0.9, size * 0.86, size * 0.9), col.main, alpha)
	d:cone(near * CFrame.new(0, -size * 0.97, 0), size * 0.77, size * 0.94, col.main, alpha)
	d:post(hang * CFrame.new(0, -size * 0.99, 0), size * 1.76, size * 0.09, col.main, alpha)
	d:post(hang * CFrame.new(0, -size * 1.04, 0), size * 1.8, size * 0.05, col.deep, alpha)
	d:post(near * CFrame.new(0, -size * 0.74, 0), size * 1.02, size * 0.05, col.deep, alpha)
	d:post(near * CFrame.new(0, -size * 0.24, 0), size * 0.83, size * 0.045, col.deep, alpha)
	local side = S.eye(d, c).RightVector * -size
	d:ball((hang * CFrame.new(0, -size * 0.45, 0)) + front * 3.3 + side * 0.2, Vector3.new(size * 0.1, size * 0.5, size * 0.1), col.light, alpha)
	d:ball((hang * CFrame.new(0, -size * 0.86, 0)) + front * 4 + side * 0.32, Vector3.new(size * 0.09, size * 0.16, size * 0.09), col.light, alpha)
end

return {
	-- One note rides a ribbon of five lines and leaves round echoes behind.
	["sound.basic"] = {
		length = function(c: S.Cast): number
			return c.hit + 0.24
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col = c.color
			local fly = S.flight(c, 1, S.swing(c, 4.5, 1))
			local big = S.grow(c)
			S.launch(d, c, t, 1.9 * big)
			staff(d, c, fly, t, 0.22, 5, 0.34 * big, 0.95)
			for i = 1, if d.low then 1 else 3 do
				local when = i * 0.07
				local p, x = fly(when)
				if x > 0 and x < 1 then
					local dir = fly(when + 0.02) - p
					S.wave(d, along(p, dir), Ease.at(t, when, when + 0.2), 0.3, 1.9 * big, 0.28 * big, col.light, 0.9, col.deep)
				end
			end
			local p, x = fly(t)
			if x > 0 and x < 1 then
				S.note(d, c, p + S.UP * 0.3 * math.sin(t * 34), 2.3 * big, col.light, col.deep, 1, 0.25 * math.sin(t * 30), big > 1.5)
			end
			S.land(d, c, t, S.hit(c, 1), 3 * big, c.seed)
		end,
		cues = { { 0, "sound", "sound.cast" } },
	},

	-- Three rings of jumping bars roll outward, each quieter than the one before.
	["sound.skill1"] = {
		length = function(c: S.Cast): number
			return S.ringStart(c) + (c.attack.range or 28) / (c.attack.speed or 60) + 0.5
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col = c.color
			local far, speed = c.attack.range or 28, c.attack.speed or 60
			local begin = S.ringStart(c)
			local ground = (c.root :: CFrame) * CFrame.new(0, 0.12, 0)
			S.wave(d, ground, Ease.at(t, 0, 0.3), 1, 7, 1.4, col.light, 1, col.deep)
			for i = 0, if d.low then 1 else 2 do
				local r = (t - begin - i * 0.13) * speed
				if r > 1.5 then
					local over = math.max(0, r - far) / speed
					local fade = 1 - over / 0.22
					if fade > 0 then
						bars(d, c, ground, math.min(r, far + over * 14), 30 - i * 8, (4.2 - i * 1.3) * (0.3 + 0.7 * fade), t + i, math.min(1, fade * 1.6))
					end
				end
			end
			local n = if d.low then 3 else 6
			for i = 1, n do
				local r = math.min(far, (t - begin) * speed) * (0.75 + 0.2 * rand(i + c.seed))
				local gone = Ease.at(t, begin + far / speed * 0.75, begin + far / speed + 0.34)
				if r > 2 and gone < 1 then
					local a = i / n * TAU + c.seed
					local p = ground.Position + Vector3.new(math.cos(a) * r, 3.2 + math.sin(t * 12 + i * 2) * 0.9 + gone * 4, math.sin(a) * r)
					S.note(d, c, p, 1.9 * (1 - gone * gone), if i % 2 == 0 then col.light else col.main, col.deep, 1, 0.3 * math.sin(t * 9 + i), i % 3 == 0)
				end
			end
		end,
		cues = { { 0, "sound", "sound.skill1" }, { "hit", "shake", 0.18 } },
	},

	-- The melody jumps from foe to foe on a ribbon of lines. Every landing is one note higher.
	["sound.skill2"] = {
		length = function(c: S.Cast): number
			return S.last(c) + 0.55
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col = c.color
			S.launch(d, c, t, 2.4)
			local from: Vector3 = c.from.Position
			local begin = 0
			for i = 1, c.attack.count or 7 do
				local h = S.hit(c, i)
				local to = S.chest(h.at)
				local a, start, long = from, begin, math.max(0.06, h.t - begin)
				local high = math.max(3.5, (to - a).Magnitude * 0.32)
				if t > start and t < h.t + 0.24 then
					local function hop(s: number): (Vector3, number)
						local x = (s - start) / long
						local k = math.clamp(x, 0, 1)
						return a:Lerp(to, k) + S.UP * high * 4 * k * (1 - k), x
					end
					staff(d, c, hop, t, 0.22, 5, 0.42, 1)
					local p, x = hop(t)
					if x < 1 then
						S.note(d, c, p, 3, col.light, col.deep, 1, 0.3 * math.sin(t * 26), i % 2 == 0)
					end
				end
				local late = t - h.t
				if late > 0 and late < 0.55 then
					local x = late / 0.55
					S.wave(d, S.facing(d, c, to), Ease.at(late, 0, 0.32), 0.8, 4.4, 0.8, col.light, 1, col.deep)
					S.note(d, c, to + S.UP * (2.5 + 4 * Ease.outQuad(x)), 2 * (1 - x ^ 3) * Ease.back(math.min(1, x * 5)), col.main, col.deep, 1, 0.5 * math.sin(i * 2 + late * 9), i % 2 == 1)
				end
				from, begin = to, h.t
			end
		end,
		cues = { { 0, "sound", "sound.skill2" }, { "each", "sound", "sound.scale" }, { "each", "shake", 0.08 } },
	},

	-- A golden bell the size of a house swings once above the caster. The sound of it knocks the field flat.
	["sound.burst"] = {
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
			local fade = 1 - Ease.inQuad(Ease.at(late, 0.75, 1.3))
			-- the bell: drops in, leans back, swings into the strike and keeps swinging
			local come = Ease.back(Ease.at(t, 0.1, 0.5))
			local lean = if t < hit then 34 * Ease.smooth(Ease.at(t, 0.35, hit - 0.2)) - 62 * Ease.inCubic(Ease.at(t, hit - 0.2, hit)) else -28 * math.cos(late * 7) * math.exp(-late * 1.1)
			if come > 0 and fade > 0 then
				local grow = Ease.outQuad(Ease.at(t, hit - 0.16, hit + 0.1))
				local top = root * CFrame.new(0, 21 + 6 * grow + 14 * (1 - math.min(1, come)) + 16 * (1 - fade), 0)
				bell(d, c, top, (9.5 + 3.5 * grow) * math.min(1.05, come) * fade, lean, 1)
			end
			if t < hit then
				local x = t / hit
				d:glyph(ground, 11, col.main, 0.95, t, Ease.at(x, 0, 0.5), 5)
				-- quiet rings run inward and notes climb toward the bell
				for i = 0, 2 do
					local own = (t * 1.5 + i / 3) % 1
					d:ring(ground * CFrame.new(0, 0.05, 0), 26 * (1 - own) + 2, 0.4, col.light, 0.8 * Ease.bump(own))
				end
				local n = if d.low then 5 else 10
				for i = 1, n do
					local own = (t * 0.9 + rand(i)) % 1
					local a = i / n * TAU + own * 4
					local r = 11 * (1 - own * 0.75)
					S.note(d, c, mid + Vector3.new(math.cos(a) * r, 1 + own * 17, math.sin(a) * r), 1.7 * Ease.bump(own), if i % 2 == 0 then col.light else col.main, col.deep, 1, math.sin(t * 6 + i) * 0.4, i % 3 == 0)
				end
				d:light(mid + Vector3.new(0, 14, 0), col.glow, 40, 2.4 * x)
				return
			end
			local core = mid + Vector3.new(0, 14, 0)
			S.split(d, c, 1.7 * (1 - Ease.at(late, 0, 0.34)), 0.8 * (1 - Ease.at(late, 0, 0.34)), function(off, color, alpha)
				d:ring(ground + off + Vector3.new(0, 0.4, 0), radius * Ease.outCubic(Ease.at(late, 0, 0.45)), 2.4, color, alpha)
				d:ring(S.facing(d, c, core) + off, 26 * Ease.outQuint(Ease.at(late, 0, 0.3)), 1.2, color, alpha)
			end)
			S.star(d, c, core, 30 * Ease.outQuint(Ease.at(late, 0, 0.1)), S.white, 1 - Ease.at(late, 0.08, 0.2), 0.2, 8, 0.08, col.main)
			-- sound you can see: round waves off the bell, rings of bars over the ground
			for i = 0, if d.low then 1 else 3 do
				S.wave(d, S.facing(d, c, core), Ease.at(late, i * 0.12, i * 0.12 + 0.5), 5, 34 - i * 3, 2.4 - i * 0.4, if i % 2 == 0 then col.light else col.main, 0.95, col.deep)
			end
			for i = 0, 2 do
				local x = Ease.at(late, i * 0.16, i * 0.16 + 0.62)
				if x > 0 and x < 1 then
					bars(d, c, ground, 4 + (radius - 4) * Ease.outQuad(x), 44 - i * 10, (11 - i * 2.6) * (1 - x) ^ 0.6, t + i * 2, math.min(1, (1 - x) * 3))
				end
			end
			local n = if d.low then 6 else 14
			for i = 1, n do
				local x = Ease.at(late, 0, 0.9 + 0.4 * rand(i))
				if x > 0 and x < 1 then
					local a = i / n * TAU + rand(i) * 0.5
					local r = 6 + 34 * Ease.outCubic(x) * (0.6 + 0.4 * rand(i * 3))
					local y = 5 + 12 * Ease.outQuad(x) * rand(i * 5) + math.sin(late * 7 + i) * 1.2
					S.note(d, c, mid + Vector3.new(math.cos(a) * r, y, math.sin(a) * r), 3.6 * (1 - x ^ 3), if i % 2 == 0 then col.light else col.main, col.deep, 1, math.sin(late * 8 + i) * 0.5, i % 3 == 0)
				end
			end
			d:light(core, col.glow, 60, 4 * fade)
		end,
		cues = {
			{ 0, "sound", "sound.charge" },
			{ "hit", "sound", "sound.burst" },
			{ "hit", "shake", 0.9 },
			{ "hit", "flash", "light" },
			{ "hit", "split", 0.9 },
		},
		scene = S.scene(1, 17),
	},
}
