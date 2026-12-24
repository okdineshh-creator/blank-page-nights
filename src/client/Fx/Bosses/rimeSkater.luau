--!strict
-- What Rime's attacks look like: two bright cuts and walls of snow, a wave from a hard stop, and three rings of flying ice.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local ICE, PALE, DEEP = Color3.fromHex("8FDCFF"), Color3.fromHex("C9F1FF"), Color3.fromHex("3C7FB8")
local RUN = 0.42 -- seconds one glide takes

local function aim(c: any): CFrame
	if not c.begin then
		local from = c.root.Position
		local gap = Vector3.new(c.to.X - from.X, 0, c.to.Z - from.Z)
		c.begin = CFrame.lookAt(from, from + (if gap.Magnitude > 0.1 then gap else c.root.LookVector)) * CFrame.new(0, 0.1, 0)
	end
	return c.begin
end

-- one run down the strip. since = seconds after he left
local function glide(d: any, lane: CFrame, long: number, since: number, seed: number)
	if since < 0 or since > 1.7 then
		return
	end
	local x = math.min(1, since / RUN)
	local fade = 1 - Ease.at(since, 0.9, 1.6)
	for side = -1, 1, 2 do
		d:beam((lane * CFrame.new(side * 0.6, 0.02, 0)).Position, (lane * CFrame.new(side * 0.6, 0.02, -long * x)).Position, 0.12 + 0.3 * math.max(0, 1 - since / 0.5), if side < 0 then PALE else ICE, fade)
	end
	local n = if d.low then 6 else 13
	for i = 1, n do
		local f = (i - 0.5) / n
		local mine = since - f * RUN
		if mine > 0 then
			local side = if i % 2 == 0 then 1 else -1
			local at = lane * CFrame.new(side * (1.3 + 1.2 * Ease.rand(i + seed)), 0, -long * f)
			-- snow is thrown up on both sides, then ice stays standing in the cut
			if mine < 0.5 then
				local up = Ease.outCubic(math.min(1, mine / 0.25))
				d:box(at * CFrame.new(side * 1.2 * up, 1.7 * up, 0) * CFrame.Angles(0, 0, math.rad(side * -(20 + 30 * up))), Vector3.new(0.16, 4 * up, long / n * 1.7), PALE, 0.42 * (1 - mine / 0.5))
			end
			local tall = (2 + 2 * Ease.rand(i * 3 + seed)) * Ease.back(Ease.at(mine, 0.05, 0.2)) * (1 - Ease.at(mine, 0.75, 1))
			d:cone(at * CFrame.Angles(math.rad(-34), 0, math.rad(side * -18)), 0.55 * math.min(1, tall), tall, if i % 3 == 0 then DEEP else ICE, 0.85)
		end
	end
	if since < RUN then
		-- the air he pushes in front of him
		local at = lane * CFrame.new(0, 2.6, -long * x - 2.4)
		for side = -1, 1, 2 do
			d:box(at * CFrame.new(side * 1.5, 0, 0.6) * CFrame.Angles(0, math.rad(side * -52), 0), Vector3.new(4.2, 4.6, 0.1), PALE, 0.4)
		end
		d:light(at.Position, ICE, 20, 1)
	end
	-- the hard stop at the end
	local stop = since - RUN
	if stop > 0 and stop < 0.7 then
		local ending = lane * CFrame.new(0, 0, -long)
		d:wall(ending, 2 + 7 * Ease.outCubic(stop / 0.7), 3.6 * (1 - stop / 0.7), PALE, 0.5 * (1 - stop / 0.7), 150, 0.5)
		d:sparks(ending * CFrame.new(0, 0.6, 0), stop, { n = if d.low then 6 else 16, seed = seed, color = PALE, color2 = ICE, speed = 22, spread = 0.35, up = (lane.LookVector + Vector3.new(0, 0.9, 0)).Unit, gravity = 40, size = 0.5, long = 1, life = 0.7, kind = "ball" })
	end
end

return {
	["rimeSkater.glide"] = {
		length = 4.2,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			if t < c.hit then
				-- the ice under him starts to sing: rings close in on his blades
				local x = Ease.at(t, 0.3, c.hit)
				for i = 0, if d.low then 0 else 2 do
					local f = (t * 1.7 + i / 3) % 1
					d:ring(c.root * CFrame.new(0, 0.1, 0), 1 + 7 * (1 - f), 0.3 * f, if i == 1 then PALE else ICE, 0.8 * f * x)
				end
				d:light((c.root * CFrame.new(0, 1, 0)).Position, ICE, 14, 0.7 * x)
				return
			end
			local lane = aim(c)
			local back = lane * CFrame.new(0, 0, -a.range) * CFrame.Angles(0, math.pi, 0)
			for i = 0, a.count - 1 do
				local since = t - c.hit - i * (RUN + a.gap)
				glide(d, if i % 2 == 0 then lane else back, a.range, since, c.seed + i * 9)
			end
		end,
		cues = {
			{ 0.35, "sound", "rimeSkater.chime" }, { "hit", "sound", "rimeSkater.gust" }, { "hit", "shake", 0.25 }, { 1.37, "shake", 0.4 }, { 1.37, "sound", "rimeSkater.icicle" },
			{ 2.17, "sound", "rimeSkater.gust" }, { 2.17, "shake", 0.25 }, { 2.59, "shake", 0.45 }, { 2.59, "sound", "rimeSkater.icicle" },
		},
	},
	["rimeSkater.spray"] = {
		length = 2.6,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local since = t - c.hit
			if since < 0 then
				local x = Ease.at(t, 0.25, c.hit)
				d:ring(c.root * CFrame.new(0, 0.1, 0) * CFrame.Angles(0, -t * 9, 0), 2.6, 0.3 * x, PALE, 0.8 * x, 200)
				return
			end
			local lane = aim(c)
			-- four waves of snow, each lower and wider than the one before
			for k = 0, if d.low then 1 else 3 do
				local mine = since - k * 0.075
				if mine > 0 and mine < 0.62 then
					local x = Ease.outQuad(mine / 0.62)
					d:wall(lane, 2.5 + (a.range - 2.5) * x, (5.4 - k) * math.sin(math.pi * math.min(1, 0.25 + 0.75 * x)) + 0.2, if k % 2 == 0 then PALE else ICE, 0.55 * (1 - x) + 0.06, a.angle, 0.9 - 0.15 * k)
				end
			end
			for k = 0, if d.low then 0 else 1 do
				d:sparks(lane * CFrame.new(0, 0.8, -2), since - k * 0.09, {
					n = if d.low then 10 else 20, seed = c.seed + k * 5, color = PALE, color2 = ICE, speed = 44 - k * 14, spread = 0.16, up = (lane.LookVector + Vector3.new(0, 0.32 + 0.3 * k, 0)).Unit, gravity = 38, drag = 0.6, size = 0.75, long = 1, life = 0.85, kind = "ball",
				})
			end
			-- the floor stays frozen, and the snow stands up in rows of ice
			local cold = 1 - Ease.at(since, 1, 1.6)
			d:disc(lane, a.range * Ease.outQuad(math.min(1, since / 0.5)), ICE, 0.22 * cold, a.angle)
			for row = 1, 3 do
				local out = a.range * (0.3 * row + 0.02)
				local mine = since - 0.14 * row
				local n = if d.low then row + 1 else 2 + row * 2
				for i = 1, n do
					local turn = math.rad(a.angle * ((i - 0.5) / n - 0.5))
					local pick = Ease.rand(i * 5 + row * 17 + c.seed)
					local tall = (1.8 + 2.2 * pick) * Ease.back(Ease.at(mine, 0, 0.16)) * (1 - Ease.at(mine, 0.6, 1))
					d:cone(lane * CFrame.Angles(0, turn, 0) * CFrame.new(0, -0.1, -out - 1.5 * pick) * CFrame.Angles(math.rad(-38), 0, 0), 0.6 * math.min(1, tall), tall, if i % 3 == 0 then DEEP else ICE, 0.85)
				end
			end
			d:light((lane * CFrame.new(0, 3, -8)).Position, PALE, 28, math.max(0, 1 - since / 0.4))
		end,
		cues = { { 0.62, "sound", "rimeSkater.whoosh" }, { "hit", "sound", "rimeSkater.gust" }, { "hit", "shake", 0.5 }, { "hit", "stop", 0.05 }, { 1.05, "sound", "rimeSkater.icicle" } },
	},
	["rimeSkater.spin"] = {
		length = 4.2,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local floor = c.root * CFrame.new(0, 0.1, 0)
			for i = 1, a.count do
				local since = t - c.hit - (i - 1) * a.gap
				local last = i == a.count
				local seed = c.seed + i * 13
				if since > -0.42 and since < 0 then
					-- a twist of cold air goes up with him
					local x = 1 + since / 0.42
					for k = 0, if d.low then 1 else 4 do
						d:ring(floor * CFrame.new(0, 0.4 + k * 1.5 * x + i, 0) * CFrame.Angles(0, -t * 22 + k * 1.3, 0), 1.4 + 0.45 * k, 0.24, if k % 2 == 0 then PALE else ICE, 0.75 * math.sin(math.pi * x), 210)
					end
				end
				if since >= 0 then
					local radius = a.speed * since
					local fade = 1 - Ease.at(radius, a.range * 0.75, a.range + 2)
					-- cuts in the shape of a star where he lands
					local star = 1 - Ease.at(since, 0.35, 0.9)
					if star > 0 then
						local points = if last then 8 else 5
						for k = 1, points do
							local way = floor * CFrame.Angles(0, k / points * 2 * math.pi + seed, 0)
							d:beam(way.Position, (way * CFrame.new(0, 0.02, -(if last then 15 else 9) * Ease.outQuint(math.min(1, since / 0.14)))).Position, 0.34 * star, if k % 2 == 0 then PALE else ICE, star)
						end
						d:light((floor * CFrame.new(0, 2, 0)).Position, ICE, 26, star)
					end
					if fade > 0 then
						-- the ring is made of flying skate blades that turn as they go out
						d:ring(floor, radius, 0.3, PALE, 0.9 * fade)
						local n = if d.low then 6 else 11
						for k = 1, n do
							local way = floor * CFrame.Angles(0, k / n * 2 * math.pi + since * (if i % 2 == 0 then 2.4 else -2.4) + i, 0)
							d:ring(way * CFrame.new(0, 0.9, 0), radius, 1.5, if k % 2 == 0 then ICE else PALE, 0.8 * fade, 240 / n)
							if not d.low then
								d:cone(way * CFrame.Angles(0, math.rad(120 / n), 0) * CFrame.new(0, 0.9, -radius) * CFrame.Angles(0, 0, math.rad(if i % 2 == 0 then 90 else -90)), 0.7, 3, ICE, 0.85 * fade)
							end
						end
					end
					if last and since < 1.5 then
						-- the last landing: a crown of ice stands up round him
						for k = 1, if d.low then 6 else 14 do
							local pick = Ease.rand(k * 7 + seed)
							local tall = (3.4 + 4.4 * pick) * Ease.back(Ease.at(since, 0.02 + 0.05 * pick, 0.2)) * (1 - Ease.at(since, 0.9, 1.4))
							d:cone(floor * CFrame.Angles(0, k * 0.449, 0) * CFrame.new(0, -0.2, -4.4 - 2.4 * pick) * CFrame.Angles(math.rad(-24 - 16 * pick), 0, 0), 0.9 * math.min(1, tall), tall, if k % 3 == 0 then DEEP else ICE, 0.88)
						end
						d:sparks(floor * CFrame.new(0, 1, 0), since, { n = if d.low then 8 else 24, seed = seed, color = PALE, color2 = ICE, speed = 34, spread = 0.6, up = Vector3.new(0, 1, 0), gravity = 46, size = 0.4, long = 2, life = 1 })
					end
				end
			end
		end,
		cues = {
			{ "each", "sound", "rimeSkater.icicle" }, { "hit", "shake", 0.3 }, { 1.6, "shake", 0.4 }, { 2.2, "sound", "rimeSkater.freeze" }, { 2.2, "flash", 0.5 }, { 2.2, "stop", 0.08 }, { 2.2, "impact", 0.06 }, { 2.2, "shake", 0.9 },
		},
	},
}
