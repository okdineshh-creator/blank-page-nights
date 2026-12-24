--!strict
-- Water spells. Water is heavy and round: it gathers, holds its breath, and comes down all at once.
-- Droplet hits like a fist, Long Wave carries everyone off, Whirlpool drags them in and throws them up, High Water takes the field.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local DrawModule = require(ReplicatedStorage.Shared.Kit.Draw)
local S = require(script.Parent.Parent.Common.Shapes)

local Ease, Water = Kit.Ease, Kit.Water
local rand, along = Ease.rand, DrawModule.along
local MAIN, LIGHT, DEEP, FOAM = Water.Main, Water.Light, Water.Deep, Water.Foam
local UP = Vector3.new(0, 1, 0)
local TAU = 2 * math.pi
type Draw = DrawModule.Draw

-- the way the caster faces, flat on the ground
local function front(c: S.Cast): CFrame
	local from: Vector3 = c.root.Position
	local flat = Vector3.new(c.to.X - from.X, 0, c.to.Z - from.Z)
	if flat.Magnitude < 1 then
		return c.root
	end
	return CFrame.lookAt(from, from + flat)
end

return {
	-- One fat drop, wound up behind the book and thrown hard. It wobbles in the air and bursts open.
	["water.basic"] = {
		length = function(c: S.Cast): number
			return c.hit + 0.6
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local fly = S.flight(c, 1, { lift = 1.6, bend = (rand(c.seed) - 0.5) * 5 })
			S.launch(d, c, t, 1.9)
			local p, x = fly(t)
			if x > 0 and x < 1 then
				local dir = fly(t + 0.02) - p
				local wob = 1 + 0.16 * math.sin(t * 46)
				S.drop(d, c, along(p, -dir), 1.6 * wob, 3.5 / wob, DEEP, MAIN, FOAM, 1, "smooth")
				for i = 1, if d.low then 2 else 5 do
					local q, y = fly(t - i * 0.028)
					if y > 0 then
						local w = 0.72 - i * 0.1
						d:ball(q + Vector3.new(math.sin(i * 4 + t * 20) * 0.4, math.cos(i * 3 + t * 17) * 0.4, 0), w, if i % 2 == 0 then FOAM else LIGHT, 0.95, "smooth")
					end
				end
			end
			S.streak(d, fly, t, 0.16, 5, 0.5, LIGHT, 0.7, "smooth")
			local h = S.hit(c, 1)
			S.land(d, c, t, h, 3, c.seed)
			if t > h.t then
				Water.splash(d, h.at, t - h.t, 1, c.seed)
			end
		end,
		cues = { { 0, "sound", "water.cast" }, { "hit", "sound", "water.splash" } },
	},

	-- The ground dries out in front of the caster, the water stands up, leans, and runs.
	["water.skill1"] = {
		length = function(c: S.Cast): number
			return c.hit + 1.15
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local far, wide = c.attack.range or 44, (c.attack.radius or 7) * 2
			local way = front(c)
			local hit = c.hit
			S.launch(d, c, t, 2.6)
			local rise = Ease.back(Ease.at(t, 0.04, hit))
			-- wind-up: thin lines of water are pulled back to the caster
			if t < hit then
				local x = t / hit
				for i = 1, if d.low then 5 else 11 do
					local s = c.seed + i * 1.9
					local own = math.clamp(x * 1.3 - 0.3 * rand(s), 0, 1)
					local z = -(6 + far * 0.7 * rand(s + 1)) * (1 - Ease.inQuad(own))
					d:ball(way * CFrame.new((rand(s + 2) - 0.5) * wide, 0.16, z - 3), Vector3.new(0.4, 0.14, 5 * Ease.bump(own)), if i % 2 == 0 then FOAM else LIGHT, Ease.bump(own), "smooth")
				end
			end
			local go = Ease.at(t, hit - 0.05, hit + 0.55)
			local z = -3.4 - (far - 4) * (1 - (1 - go) ^ 1.7)
			local tall = 7.6 * rise * (1 - 0.35 * go) * (1 - Ease.inQuad(Ease.at(t, hit + 0.5, hit + 0.78)))
			if tall > 0.1 then
				local lean = 1 - 0.5 * Ease.at(t, 0, hit)
				Water.wave(d, way * CFrame.new(0, -0.2, z + 2 * lean), wide * (0.75 + 0.25 * rise), tall, t, 1)
			end
			-- wet floor and two lines of foam where it ran
			if go > 0 then
				local dry = 1 - Ease.at(t, hit + 0.55, hit + 1.1)
				local long = math.abs(z)
				d:box(way * CFrame.new(0, 0.06, -long / 2), Vector3.new(wide * 0.94, 0.06, long), MAIN, 0.42 * dry, "smooth")
				for side = -1, 1, 2 do
					for k = 1, if d.low then 4 else 9 do
						local f = (k - 0.5) / 9
						local w = (1.4 - 0.9 * f) * dry * (0.7 + 0.5 * rand(k * 3.1 + side))
						d:ball(way * CFrame.new(side * wide * (0.47 + 0.04 * math.sin(k * 2.2)), 0.2, -long * (1 - f * 0.7)), Vector3.new(w, w * 0.45, w * 2.2), FOAM, dry, "smooth")
					end
				end
				-- spray flying off the crest
				local seed = math.floor(t * 9)
				d:sparks(way * CFrame.new((rand(seed) - 0.5) * wide * 0.7, tall, z - 1), (t * 9 - seed) * 0.4, { n = 9, seed = seed, color = FOAM, color2 = LIGHT, speed = 14, spread = 0.4, up = way.LookVector * 0.8 + UP, gravity = 40, size = 0.4, long = 1.7, life = 0.42, mat = "smooth", alpha = 1 - go * 0.4 })
			end
			-- it breaks at the end
			if t > hit + 0.5 then
				for side = -1, 1 do
					Water.splash(d, (way * CFrame.new(side * wide * 0.36, 0, -far)).Position, t - hit - 0.5 - 0.05 * math.abs(side), 1.8, c.seed + side)
				end
			end
			for i, h in c.hits or {} do
				if i <= 6 and t > h.t then
					Water.splash(d, h.at, t - h.t, 1.2, c.seed + i)
				end
			end
		end,
		cues = { { 0, "sound", "water.skill1" }, { "hit", "sound", "water.wave" }, { "hit", "shake", 0.28 } },
	},

	-- A hole opens in the water. Everything slides to the middle, and at the end the middle jumps up.
	["water.skill2"] = {
		length = function(c: S.Cast): number
			return c.hit + (c.attack.time or 2.4) + 0.9
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local radius, time = c.attack.radius or 13, c.attack.time or 2.4
			local ground = S.ground(c, c.to, 0)
			local over = c.hit + time
			S.launch(d, c, t, 2.2)
			if t < over + 0.2 then
				local open = Ease.back(Ease.at(t, 0.05, c.hit + 0.1)) * (1 - Ease.inQuad(Ease.at(t, over - 0.12, over + 0.2)))
				Water.whirl(d, ground, radius, t, open, 1)
				-- rings that close in on every beat, so the pull is easy to read
				local gap = c.attack.gap or 0.4
				local beat = ((t - c.hit) % gap) / gap
				if t > c.hit then
					d:ring(ground * CFrame.new(0, 3, 0), radius * (1.12 - 0.85 * beat), 0.5 * beat, FOAM, Ease.bump(beat))
				end
				-- lines of spray thrown off the rim
				for i = 1, if d.low then 4 else 10 do
					local s = i * 2.13
					local x = (t * 1.9 + rand(s)) % 1
					local a = -t * 3 + i / 10 * TAU
					local r = radius * open * (1 + 0.16 * x)
					d:ball(ground * CFrame.new(math.cos(a) * r, 2.2 + 3.4 * x * (1 - x) * 2, math.sin(a) * r) * CFrame.Angles(0, -a, 0), Vector3.new(0.26, 0.26, 1.7) * (1 - x), if i % 2 == 0 then FOAM else LIGHT, 1 - x, "smooth")
				end
			end
			-- the finish: a column stands up out of the hole
			local late = t - over
			if late > 0 then
				local x = Ease.at(late, 0, 0.75)
				local tall = 19 * Ease.outQuint(Ease.at(late, 0, 0.26)) * (1 - Ease.inCubic(Ease.at(late, 0.3, 0.75)))
				local w = 6.4 * (1 - 0.55 * x)
				if tall > 0.2 then
					-- a trunk of twisted water, white where it breaks at the top
					local n = if d.low then 5 else 9
					for i = 0, n - 1 do
						local f = i / (n - 1)
						local wide = w * (0.92 - 0.34 * f + 0.3 * f ^ 6) * (1 + 0.06 * math.sin(late * 30 + i * 1.7))
						local swing = Vector3.new(math.sin(late * 13 + f * 5), 0, math.cos(late * 13 + f * 5)) * f * 0.7
						d:ball(ground * CFrame.new(swing + Vector3.new(0, tall * f, 0)), Vector3.new(wide, tall / n * 2.6, wide), if f < 0.25 then DEEP elseif f < 0.75 then MAIN else LIGHT, 0.95, "smooth")
					end
					for i = 1, if d.low then 4 else 8 do
						local a = i / 8 * TAU + late * 6
						local r = w * (0.34 + 0.5 * x)
						d:ball(ground * CFrame.new(math.cos(a) * r, tall * (1.02 + 0.05 * math.sin(i * 5)), math.sin(a) * r), w * (0.42 + 0.14 * math.sin(i * 3)), FOAM, 1, "smooth")
					end
					d:ball(ground * CFrame.new(0, tall * 1.1, 0), w * 0.7, FOAM, 1, "smooth")
					for i = 0, if d.low then 2 else 5 do
						local f = (i / 5 + late * 1.6) % 1
						d:ring(ground * CFrame.new(0, tall * f, 0) * CFrame.Angles(0.12, t * 11 + i, 0), w * (0.66 - 0.2 * f), 0.5 * (1 - f), FOAM, 1 - x, 200)
					end
				end
				Water.splash(d, c.to, late, 3.4, c.seed)
				S.wave(d, ground * CFrame.new(0, 0.2, 0), Ease.at(late, 0, 0.5), 3, radius * 1.5, 2.2, LIGHT, 1, DEEP)
			end
			d:light(c.to + Vector3.new(0, 3, 0), LIGHT, 24, 1.1)
		end,
		cues = { { 0, "sound", "water.skill2" }, { "hit", "shake", 0.14 } },
	},

	-- The tide runs out from under everyone and stands over the caster as one round sea. Then it drops.
	["water.burst"] = {
		length = function(c: S.Cast): number
			return c.hit + 1.7
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local radius, hit = c.attack.radius or 45, c.hit
			local root: CFrame = c.root
			local mid = root.Position
			local ground = root * CFrame.new(0, 0.1, 0)
			local sky = mid + Vector3.new(0, 13, 0)
			if t < hit then
				local x = t / hit
				d:glyph(ground, 11, MAIN, 0.95, t * 1.5, Ease.at(x, 0, 0.5), 5)
				-- the tide going out: rings run inward over the floor
				for i = 0, if d.low then 1 else 3 do
					local own = (x * 2.2 + i / 4) % 1
					d:ring(ground * CFrame.new(0, 0.05 + 0.03 * i, 0), 3 + radius * 0.9 * (1 - Ease.inQuad(own)), 0.3 + 1.1 * own, if i % 2 == 0 then FOAM else LIGHT, Ease.bump(own))
				end
				-- ribbons of water climb to the ball overhead
				local w = 1 + 12.5 * Ease.inQuad(x)
				local arms = if d.low then 3 else 6
				local eye = S.eye(d, c).Position
				for i = 1, arms do
					local points = {}
					for k = 0, if d.low then 5 else 9 do
						local f = k / 9
						local a = i / arms * TAU + t * 5 + f * 3.6
						local r = 13 * (1 - f) ^ 1.4 + w * 0.42 * f
						local p = mid + Vector3.new(math.cos(a) * r, 0.3 + 12.5 * f * f, math.sin(a) * r)
						if (p - eye).Magnitude < 8 then -- it begins behind the lens, not in it
							table.clear(points)
						else
							table.insert(points, p)
						end
					end
					if #points > 1 then
						d:path(points, 0.2, 0.9 * math.min(1, x * 2.5), if i % 2 == 0 then LIGHT else MAIN, 0.2, 0.95, "smooth")
					end
				end
				-- the sea overhead holds its breath in the last moment
				local still = Ease.at(t, hit - 0.22, hit - 0.04)
				local wob = 0.09 * math.sin(t * 24) * (1 - still)
				local size = Vector3.new(w * (1 + wob), w * (1 - wob - 0.1 * still), w * (1 + wob))
				d:ball(sky, size * 1.05, DEEP, 0.45, "smooth")
				d:ball(sky, size, MAIN, 0.8, "smooth")
				d:ball(sky + Vector3.new(-w * 0.17, w * 0.22, w * 0.2), Vector3.new(w * 0.36, w * 0.2, w * 0.26), FOAM, 0.95, "smooth")
				for i = 0, 1 do
					d:ring(CFrame.new(sky) * CFrame.Angles(0.5 - i, t * (4 - 8 * i), 0.4), w * 0.62, 0.25 + 0.5 * x, if i == 0 then FOAM else LIGHT, 0.95, 160)
				end
				d:light(sky, LIGHT, 44, 0.6 + 2.6 * x)
				return
			end
			local late = t - hit
			local fade = 1 - Ease.at(late, 1.0, 1.6)
			-- the drop
			local fall = Ease.at(late, 0, 0.1)
			if fall < 1 then
				d:ball(sky - Vector3.new(0, 11 * fall, 0), Vector3.new(13 + 12 * fall, 13 - 10 * fall, 13 + 12 * fall), MAIN, 0.95, "smooth")
			end
			S.split(d, c, 1.8 * (1 - Ease.at(late, 0, 0.32)), 0.75 * (1 - Ease.at(late, 0, 0.32)), function(off, color, alpha)
				d:ring(ground + off + Vector3.new(0, 0.3, 0), radius * Ease.outCubic(Ease.at(late, 0, 0.42)), 2.4, color, alpha)
			end)
			S.star(d, c, mid + Vector3.new(0, 7, 0), 30 * Ease.outQuint(Ease.at(late, 0, 0.1)), S.white, 1 - Ease.at(late, 0.07, 0.2), 0.2, 8, 0.075)
			-- the sea floods the field, then drains away
			local flood = Ease.outCubic(Ease.at(late, 0, 0.5))
			local deep = 1.5 * Ease.bump(Ease.at(late, 0, 1.5))
			d:post(ground * CFrame.new(0, deep / 2, 0), radius * 2 * flood, math.max(0.1, deep), MAIN, 0.6 * fade, "smooth")
			-- one great wave rolls out to the edge, a smaller one chases it
			local run = Ease.outQuad(Ease.at(late, 0, 0.72))
			Water.swell(d, ground, 5 + (radius - 6) * run, 11 * (1 - 0.45 * run) * (1 - Ease.inQuad(Ease.at(late, 0.6, 0.98))), t, 1)
			local second = Ease.outQuad(Ease.at(late, 0.2, 0.95))
			if second > 0 then
				Water.swell(d, ground, 3 + (radius * 0.62) * second, 5.5 * (1 - second * 0.5) * (1 - Ease.inQuad(Ease.at(late, 0.8, 1.15))), t + 3, 1)
			end
			-- the middle leaps back up
			Water.splash(d, mid, late - 0.06, 6.5, c.seed)
			for i, h in c.hits or {} do
				if i <= (if d.low then 4 else 9) and t > h.t then
					Water.splash(d, h.at, t - h.t - 0.05 * (i % 3), 2.1, c.seed + i)
				end
			end
			S.wave(d, ground * CFrame.new(0, 1.8, 0), Ease.at(late, 0.05, 0.7), 4, radius * 1.1, 3, FOAM, 1, DEEP)
			-- rain coming down after it
			for i = 1, if d.low then 10 else 30 do
				local s = i * 1.71
				local x = (late * 1.5 + rand(s)) % 1
				local a, r = rand(s + 1) * TAU, radius * 0.8 * math.sqrt(rand(s + 2))
				d:ball(mid + Vector3.new(math.cos(a) * r, 24 * (1 - x), math.sin(a) * r), Vector3.new(0.16, 2.2, 0.16), LIGHT, fade * Ease.at(late, 0.25, 0.5) * 0.9, "smooth")
			end
			d:light(mid + Vector3.new(0, 8, 0), LIGHT, 60, 3 * fade)
		end,
		cues = {
			{ 0, "sound", "water.charge" },
			{ "hit", "sound", "water.burst" },
			{ "hit", "shake", 0.8 },
			{ "hit", "flash", "light" },
			{ "hit", "split", 0.8 },
		},
		scene = S.scene(1),
	},
}
