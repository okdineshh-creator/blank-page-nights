--!strict
-- Paper spells. Paper is white and folded, with red seals and a dashed line that shows where it flew.
-- Paper Dart loops, Crane Flock hunts, Paper Storm walls you in, Thousand Cranes unfolds one giant crane and lets the rest loose.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local DrawModule = require(ReplicatedStorage.Shared.Kit.Draw)
local S = require(script.Parent.Parent.Common.Shapes)

local Ease = Kit.Ease
local rand = Ease.rand
local TAU = 2 * math.pi
type Draw = DrawModule.Draw
type Fly = (number) -> (Vector3, number)

local FOLD = Color3.fromHex("D9C9A8") -- the shaded side of a fold
local LINE = Color3.fromHex("5C4F6B") -- written lines

-- Paper plane: two wings that meet at the nose, a keel, and red undersides that work as its outline.
local function dart(d: Draw, c: S.Cast, cf: CFrame, size: number)
	local col = c.color
	for side = -1, 1, 2 do
		local wing = cf * CFrame.Angles(0, side * -0.27, side * 0.24)
		d:box(wing * CFrame.new(side * size * 0.27, 0, 0), Vector3.new(size * 0.5, size * 0.05, size * 1.3), col.main:Lerp(S.smoke, 0.12), 1)
		d:box(wing * CFrame.new(side * size * 0.29, -size * 0.07, size * 0.05), Vector3.new(size * 0.62, size * 0.05, size * 1.42), col.deep, 1)
	end
	d:box(cf * CFrame.new(0, -size * 0.16, size * 0.1), Vector3.new(size * 0.06, size * 0.34, size * 1.15), FOLD, 1, "smooth")
	d:cone(cf * CFrame.new(0, 0, -size * 0.5) * CFrame.Angles(-math.pi / 2, 0, 0), size * 0.1, size * 0.5, col.deep, 1)
end

-- Dashes along the way something flew, oldest ones fade first.
local function dashes(d: Draw, c: S.Cast, fly: Fly, t: number, span: number, n: number, width: number)
	local count = if d.low then math.ceil(n / 2) else n
	for i = 1, count do
		local when = math.floor((t - span * i / count) * 60) / 60
		local p, x = fly(when)
		if x > 0 and x < 1 then
			local dir = fly(when + 0.012) - p
			if dir.Magnitude > 0.01 then
				d:beam(p, p + dir.Unit * 1.2, width * (1 - i / (count + 2)), if i % 2 == 0 then c.color.light else c.color.deep, 1)
			end
		end
	end
end

-- Loose page with written lines and a red seal, curled a little.
local function page(d: Draw, c: S.Cast, cf: CFrame, size: number, alpha: number, plain: boolean?)
	if size < 0.06 then
		return
	end
	d:box(cf * CFrame.new(-size * 0.2, 0, 0) * CFrame.Angles(0, 0, 0.22), Vector3.new(size * 0.44, size * 0.04, size * 1.1), c.color.light, alpha, "smooth")
	d:box(cf * CFrame.new(size * 0.2, 0, 0) * CFrame.Angles(0, 0, -0.22), Vector3.new(size * 0.44, size * 0.04, size * 1.1), c.color.main, alpha, "smooth")
	if plain or d.low then
		return
	end
	d:box(cf * CFrame.new(size * 0.22, size * 0.02, size * 0.3) * CFrame.Angles(0, 0, -0.22), Vector3.new(size * 0.24, size * 0.09, size * 0.24), c.color.deep, alpha, "smooth")
	d:box(cf * CFrame.new(-size * 0.2, size * 0.01, -size * 0.1) * CFrame.Angles(0, 0, 0.22), Vector3.new(size * 0.06, size * 0.07, size * 0.7), LINE, alpha, "smooth")
end

-- Red seal pressed on the floor: ring, disc and a folded star cut out of it.
local function seal(d: Draw, c: S.Cast, cf: CFrame, radius: number, alpha: number)
	d:disc(cf, radius, c.color.deep, alpha)
	d:ring(cf * CFrame.new(0, 0.04, 0), radius * 0.92, radius * 0.06, c.color.light, alpha)
	for i = 0, 3 do
		local turn = cf * CFrame.new(0, 0.05, 0) * CFrame.Angles(0, i * math.pi / 4, 0)
		d:box(turn, Vector3.new(radius * (if i % 2 == 0 then 0.16 else 0.08), 0.05, radius * (if i % 2 == 0 then 1.35 else 0.9)), c.color.light, alpha)
	end
	d:disc(cf * CFrame.new(0, 0.08, 0), radius * 0.2, c.color.deep, alpha)
end

return {
	-- A paper plane that makes one small loop on the way and leaves a dashed line.
	["paper.basic"] = {
		length = function(c: S.Cast): number
			return c.hit + 0.42
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local big = S.grow(c)
			local straight = S.flight(c, 1, S.swing(c, 4.5, 1.5))
			local right = (c.root :: CFrame).RightVector * (if c.step == 2 then -1 else 1)
			local function fly(s: number): (Vector3, number)
				local p, x = straight(s)
				local k = math.clamp(x, 0, 1)
				local turn = k * TAU
				local wide = 1.1 * math.sin(k * math.pi)
				return p + S.UP * math.sin(turn) * wide + right * (1 - math.cos(turn)) * wide * 0.7, x
			end
			S.launch(d, c, t, 1.8 * big)
			dashes(d, c, fly, t, 0.36, 10, 0.42 * big)
			local p, x = fly(t)
			if x > 0 and x < 1 then
				local dir = fly(t + 0.012) - p
				dart(d, c, CFrame.lookAt(p, p + dir) * CFrame.Angles(0, 0, math.sin(x * TAU) * 1.2), 3 * big)
			end
			local h = S.hit(c, 1)
			S.scraps(d, S.chest(h.at), t - h.t, { n = 5, seed = c.seed, speed = 7, up = 5, size = 0.6 * big, life = 0.42, color = c.color.light, color2 = c.color.deep })
			S.land(d, c, t, h, 2.8 * big, c.seed)
		end,
		cues = { { 0, "sound", "paper.cast" } },
	},

	-- Six folded cranes take off one after another and swing in from both sides.
	["paper.skill1"] = {
		length = function(c: S.Cast): number
			return S.last(c) + 0.5
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col = c.color
			S.launch(d, c, t, 2.6)
			for i = 1, c.attack.count or 6 do
				local h = S.hit(c, i)
				local side = if i % 2 == 0 then 1 else -1
				local fly = S.flight(c, i, { bend = side * (8 + 5 * rand(c.seed + i)), lift = 5 + 4 * rand(c.seed + i * 2) })
				local p, x = fly(t)
				S.streak(d, fly, t, 0.2, 4, 0.3, if i % 3 == 0 then col.deep else col.light, 0.9)
				if x > 0 and x < 1 then
					local dir = fly(t + 0.02) - p
					if dir.Magnitude > 0.01 then
						local size = 3.4 * Ease.back(math.min(1, x * 5))
						S.crane(d, CFrame.lookAt(p, p + dir) * CFrame.Angles(0, 0, side * -0.5 * (1 - x)), size, math.sin(t * 24 + i * 1.3), col.main, col.deep, 1)
					end
				end
				S.scraps(d, S.chest(h.at), t - h.t, { n = 4, seed = c.seed + i, speed = 8, up = 6, size = 0.65, life = 0.48, color = col.light, color2 = col.deep })
				S.land(d, c, t, h, 2.4, i)
			end
		end,
		cues = { { 0, "sound", "paper.skill1" }, { "each", "sound", "paper.flap" } },
	},

	-- Pages with red seals circle the caster in three layers and cut whatever stands in them.
	["paper.skill2"] = {
		length = function(c: S.Cast): number
			return c.hit + (c.attack.time or 2.4) + 0.4
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col, radius = c.color, c.attack.radius or 15
			local whole = c.hit + (c.attack.time or 2.4)
			local open = Ease.back(Ease.at(t, 0, 0.4))
			local out = Ease.at(t, whole, whole + 0.4)
			if out >= 1 then
				return
			end
			local root: CFrame = c.root
			local ground = root * CFrame.new(0, 0.1, 0)
			local r = radius * open * (1 + out * 0.7)
			d:ring(ground * CFrame.new(0, -0.03, 0), r * 0.98 + 0.3, 1.1, col.deep, 0.9 * (1 - out))
			d:ring(ground, r * 0.98, 0.4, col.light, 1 - out)
			for tier = 1, 3 do
				local n = if d.low then 3 else 6
				local far = r * ({ 0.92, 0.66, 0.84 })[tier]
				local speed = ({ 4.4, -3.4, 5.4 })[tier]
				for i = 1, n do
					local s = tier * 7 + i
					local a = i / n * TAU + t * speed
					local bob = math.sin(t * 5 + s) * 0.5
					local at = root * CFrame.Angles(0, a, 0) * CFrame.new(0, 1.2 + (tier - 1) * 1.9 + bob + out * 3, -far)
					local lead = if speed > 0 then 1 else -1
					page(d, c, at * CFrame.Angles(0, lead * math.pi / 2, 0) * CFrame.Angles(0.5 * math.sin(t * 6 + s), 0, lead * (1.15 + 0.25 * math.sin(t * 8 + s))), 2.5 * (1 - out * out), 1, i % 2 == 0)
				end
				if not d.low then
					S.blade(d, root * CFrame.new(0, 0.9 + (tier - 1) * 1.9, 0) * CFrame.Angles(0, t * speed * 1.2 + tier * 2, 0), far, 95, 0.7, if tier == 2 then col.deep else col.light, 1 - out, nil, 2)
				end
			end
			S.scraps(d, root.Position + S.UP, t - whole, { n = 14, seed = c.seed, speed = 26, up = 10, size = 0.9, life = 0.4, color = col.light, color2 = col.deep })
		end,
		cues = { { 0, "sound", "paper.skill2" }, { "each", "sound", "paper.cut" } },
	},

	-- The floor becomes one big page, folds itself into a giant crane, and one beat of its wings sets the flock free.
	["paper.burst"] = {
		length = function(c: S.Cast): number
			return c.hit + 1.5
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col, radius = c.color, c.attack.radius or 45
			local root: CFrame = c.root
			local mid = root.Position
			local ground = root * CFrame.new(0, 0.1, 0)
			local hit = c.hit
			local late = t - hit
			if t < hit then
				local x = t / hit
				local lay = Ease.back(Ease.at(t, 0, 0.3))
				local fold = Ease.smooth(Ease.at(t, 0.4, 0.72))
				-- the page on the floor with the lines it will be folded on
				local w = 21 * lay * (1 - 0.6 * fold)
				d:box(ground * CFrame.new(0, -0.08, 0), Vector3.new(w + 1, 0.05, w + 1), col.deep, 1, "smooth")
				d:box(ground, Vector3.new(w, 0.06, w), col.light, 1, "smooth")
				for i = 0, 3 do
					local turn = ground * CFrame.Angles(0, i * math.pi / 4, 0)
					d:box(turn * CFrame.new(0, 0.05, 0), Vector3.new(0.18, 0.05, w * (if i % 2 == 0 then 1 else 1.38)), col.deep, 0.9)
				end
				local n = if d.low then 6 else 12
				for i = 1, n do
					local own = (t * 1.1 + rand(i)) % 1
					local a = i / n * TAU + own * 5
					local r = 16 * (1 - Ease.inQuad(own)) + 1
					page(d, c, CFrame.new(mid + Vector3.new(math.cos(a) * r, 1 + 10 * own, math.sin(a) * r)) * CFrame.Angles(own * 7, a, own * 5 + i), 1.6 * Ease.bump(own), 1, true)
				end
				-- the crane stands up out of it
				local rise = Ease.back(Ease.at(t, 0.6, 0.95))
				if rise > 0 then
					S.crane(d, root * CFrame.new(0, 5 + 7 * rise, 1), 11 * rise, 0.9 * Ease.at(t, 0.8, hit - 0.1), col.main, col.deep, 1)
				end
				d:light(mid + Vector3.new(0, 10, 0), col.glow, 34, 1.8 * x)
				return
			end
			local fade = 1 - Ease.at(late, 0.95, 1.5)
			S.split(d, c, 1.6 * (1 - Ease.at(late, 0, 0.32)), 0.75 * (1 - Ease.at(late, 0, 0.32)), function(off, color, alpha)
				d:ring(ground + off + Vector3.new(0, 0.4, 0), radius * Ease.outCubic(Ease.at(late, 0, 0.42)), 2.3, color, alpha)
				S.star(d, c, mid + off + Vector3.new(0, 10, 0), 34 * Ease.outQuint(Ease.at(late, 0, 0.1)), color, alpha, 0.2, 8, 0.06)
			end)
			-- the great crane beats its wings once and goes up
			local gone = Ease.at(late, 0.3, 0.8)
			if gone < 1 then
				local flap = if late < 0.14 then 0.9 - 1.9 * Ease.outQuad(late / 0.14) else -1 + 1.6 * Ease.smooth(Ease.at(late, 0.14, 0.5))
				S.crane(d, root * CFrame.new(0, 12 + 24 * Ease.inQuad(gone), 1 - 20 * Ease.inQuad(gone)) * CFrame.Angles(0.5 * gone, 0, 0), 14 * (1 - gone * gone), flap, col.main, col.deep, 1)
			end
			-- its seal on the floor
			seal(d, c, ground * CFrame.new(0, 0.05, 0), 13 * Ease.back(Ease.at(late, 0, 0.16)) * (0.3 + 0.7 * fade), math.min(1, fade * 2))
			S.wave(d, ground, Ease.at(late, 0, 0.5), 8, radius * 1.1, 3.6, col.light, 1, col.deep)
			S.wave(d, ground, Ease.at(late, 0.14, 0.7), 4, radius * 0.9, 1.6, col.deep, 1)
			-- the flock
			local n = if d.low then 14 else 40
			for i = 1, n do
				local s = c.seed + i * 1.61
				local x = Ease.at(late, 0.03 * rand(s), 0.85 + 0.5 * rand(s + 1))
				if x > 0 and x < 1 then
					local turn = 1.5 + rand(s + 2)
					local function spot(k: number): Vector3
						local a = i / n * TAU + turn * k * 1.7
						local r = 5 + (radius - 4) * Ease.outQuad(k) * (0.45 + 0.55 * rand(s + 3))
						return mid + Vector3.new(math.cos(a) * r, 7 + 3 * math.sin(k * 5 + i) + (10 + 14 * rand(s + 4)) * k * k, math.sin(a) * r)
					end
					local p = spot(x)
					S.bird(d, CFrame.lookAt(p, spot(x + 0.02)) * CFrame.Angles(0, 0, 0.4), (2.4 + 1.6 * rand(s + 5)) * (1 - x ^ 5), math.sin(t * 21 + i * 2), col.main, col.deep, 1)
				end
			end
			S.scraps(d, mid + Vector3.new(0, 8, 0), late, { n = 34, seed = c.seed, speed = 60, up = 16, size = 1.5, life = 1.45, color = col.light, color2 = col.deep, fall = 9 })
			d:light(mid + Vector3.new(0, 10, 0), col.glow, 60, 2.6 * fade)
		end,
		cues = {
			{ 0, "sound", "paper.charge" },
			{ "hit", "sound", "paper.burst" },
			{ "hit", "shake", 0.7 },
			{ "hit", "flash", "light" },
			{ "hit", "split", 0.8 },
		},
		scene = S.scene(-1, 9),
	},
}
