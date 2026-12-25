--!strict
-- What Rime's attacks look like: two bright cuts and walls of snow, a wave from a hard stop, rings of flying ice with a way through,
-- and the Axel, which breaks the ice open where he lands.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parts.blow)
local Sea = require(script.Parent.Parts.sea)
local Ease = Kit.Ease

local ICE, PALE, DEEP = Color3.fromHex("6FB4CC"), Color3.fromHex("A6D0DE"), Color3.fromHex("3C7FB8")
local SHARD = { { Color3.fromHex("1F4470"), DEEP, ICE }, { ICE, PALE, Color3.fromHex("F0F7FF") } }
local CUT, WAKE = { PALE, Color3.fromHex("F0F7FF") }, { DEEP, ICE, PALE }
local TAIL, LINE = { 0, 0.5, 1 }, { 0.25, 1, 1 }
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
	if since < 0 or since > 1.9 then
		return
	end
	local x = math.min(1, since / RUN)
	local ending = lane * CFrame.new(0, 0, -long)
	local head = (lane * CFrame.new(0, 0, -long * x)).Position
	-- two cuts that glow in the floor behind his blades
	local fade = 1 - Ease.at(since, 0.8, 1.6)
	for side = -1, 1, 2 do
		local a, b = (lane * CFrame.new(side * 0.6, 0.1, 0)).Position, head + lane.RightVector * side * 0.6 + Vector3.new(0, 0.1, 0)
		d:lick(a, a:Lerp(b, 0.33), a:Lerp(b, 0.66), b, 0.16 * fade, 0.3 * fade + 0.5 * math.max(0, 1 - since / 0.5), CUT, LINE, fade, "hard")
	end
	-- snow curls up on both sides of him and falls over outward
	local n = if d.low then 4 else 7
	for i = 1, n do
		local f = (i - 0.5) / n
		local mine = since - f * RUN
		if mine > 0 and mine < 0.62 then
			local tall = (3.6 + 1.4 * math.sin(i * 2.3 + seed)) * Ease.outCubic(math.min(1, mine / 0.12)) * (1 - Ease.inQuad(Ease.at(mine, 0.26, 0.62)))
			for side = -1, 1, 2 do
				Sea.surf(d, lane * CFrame.new(side * (1.7 + 3.4 * mine), 0, -long * f) * CFrame.Angles(0, side * -1.9, 0), long / n, tall, i, 1, Sea.snow)
			end
		end
		-- then ice stands in the cut, bent the way he went
		local up = Ease.back(Ease.at(mine, 0.1, 0.24)) * (1 - Ease.at(mine, 0.95, 1.2))
		local side = if i % 2 == 0 then 1 else -1
		Blow.shards(d, (lane * CFrame.new(side * 1.9, -0.2, -long * f)).Position, lane.LookVector + lane.RightVector * side * 0.7, 3.6 + 1.6 * Ease.rand(i * 3 + seed), up, SHARD, 0.96, seed + i, 3)
	end
	Blow.lane(d, lane.Position, ending.Position, since, 3, "ice")
	if since < RUN then
		-- the air he pushes in front of him, and the cold that he drags along
		local at = CFrame.new(head) * lane.Rotation * CFrame.new(0, 2.4, 1)
		for i = 0, 1 do
			Blow.front(d, at * CFrame.Angles(0, 0, 0.5 - i), 3.6 + i * 1.6, 2.1, 1.3 - 0.4 * i, CUT, 0.9 - 0.3 * i, "soft")
		end
		local back = (lane * CFrame.new(0, 2.6, -math.max(0, long * x - 15))).Position
		d:lick(back, back:Lerp(at.Position, 0.33), back:Lerp(at.Position, 0.66), at.Position, 0.4, 3.4, WAKE, TAIL, 0.8, "soft")
		d:light(at.Position, ICE, 20, 1)
	end
	-- the hard stop at the end: everything he pushed goes on without him
	local stop = since - RUN
	if stop > 0 then
		Blow.land(d, ending.Position, stop, 6, "ice", seed)
		if stop < 0.6 then
			for k = -1, 1 do
				local tall = (5.2 - 1.2 * math.abs(k)) * math.sin(math.pi * math.min(1, 0.3 + stop / 0.6))
				Sea.surf(d, ending * CFrame.Angles(0, k * -0.62, 0) * CFrame.new(0, 0, -2 - 9 * Ease.outCubic(stop / 0.6)), 6, tall, k + 3, 2, Sea.snow)
			end
		end
	end
end

return {
	["rimeSkater.glide"] = {
		length = 3.1,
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
			glide(d, aim(c), a.range, t - c.hit, c.seed)
		end,
		cues = {
			{ "hit", "sound", "rimeSkater.chime", after = -0.6 }, { "hit", "sound", "rimeSkater.gust" }, { "hit", "shake", 0.3 }, { "hit", "shake", 0.45, after = 0.42 }, { "hit", "sound", "rimeSkater.icicle", after = 0.42 },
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
			-- three waves of snow run out, each lower than the one before
			local wide = math.rad(a.angle)
			for k = 0, if d.low then 1 else 2 do
				local mine = since - k * 0.1
				if mine > 0 and mine < 0.66 then
					local x = Ease.outQuad(mine / 0.66)
					local r = 3 + (a.range - 3 - k * 3) * x
					local n = if d.low then 4 else 7 - k
					local tall = (7.4 - 1.8 * k) * math.sin(math.pi * math.min(1, 0.3 + 0.7 * x))
					for i = 1, n do
						Sea.surf(d, lane * CFrame.Angles(0, wide * ((i - 0.5) / n - 0.5), 0) * CFrame.new(0, 0, -r), r * wide / n * 1.15, tall * (0.8 + 0.2 * math.sin(i * 2.7 + k)), i + k, 1, Sea.snow)
					end
				end
			end
			if since < 0.3 then
				d:emit("mist", lane * CFrame.new(0, 1, -8) * CFrame.Angles(-1.2, 0, 0), Vector3.new(14, 0.6, 14), 2.2, 2)
				d:emit("sparkle", lane * CFrame.new(0, 1, -7) * CFrame.Angles(-1, 0, 0), Vector3.new(12, 0.6, 12), 1.4, 2)
			end
			-- the blade itself: one bright cut from side to side
			local cut = Ease.at(since, 0, 0.09)
			local gone = 1 - Ease.at(since, 0.09, 0.34)
			Blow.arc(d, lane * CFrame.new(0, 1.8, 0), 7, wide / 2, wide / 2 - wide * cut, 2.2 * gone, CUT, gone, "hard")
			-- the floor stays frozen, and the snow stands up in rows of ice
			local cold = 1 - Ease.at(since, 1, 1.6)
			d:disc(lane, a.range * Ease.outQuad(math.min(1, since / 0.5)), ICE, 0.16 * cold, a.angle)
			for row = 1, 3 do
				local out = a.range * (0.3 * row + 0.02)
				local mine = since - 0.14 * row
				local n = if d.low then row else 1 + row
				for i = 1, n do
					local pick = Ease.rand(i * 5 + row * 17 + c.seed)
					local way = lane * CFrame.Angles(0, wide * ((i - 0.5) / n - 0.5), 0)
					Blow.shards(d, (way * CFrame.new(0, -0.2, -out - 1.5 * pick)).Position, way.LookVector, 3.4 + 2.6 * pick, Ease.back(Ease.at(mine, 0, 0.14)) * (1 - Ease.at(mine, 0.8, 1.1)), SHARD, 0.96, i + row * 7, 4)
				end
			end
			d:light((lane * CFrame.new(0, 3, -8)).Position, PALE, 28, math.max(0, 1 - since / 0.4))
		end,
		cues = { { "hit", "sound", "rimeSkater.whoosh", after = -0.28 }, { "hit", "sound", "rimeSkater.gust" }, { "hit", "shake", 0.5 }, { "hit", "stop", 0.05 }, { "hit", "sound", "rimeSkater.icicle", after = 0.15 } },
	},
	["rimeSkater.spin"] = {
		length = 5.4,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local gap = math.rad(a.angle)
			for i, at in Blow.rings(c) do
				local since = t - c.hit - (i - 1) * a.gap
				local last = i == a.count
				local seed = c.seed + i * 13
				local floor = at * CFrame.new(0, 0.1, 0)
				if since > -0.42 and since < 0 then
					-- a twist of cold air goes up with him
					local x = 1 + since / 0.42
					for k = 0, if d.low then 1 else 4 do
						d:ring(floor * CFrame.new(0, 0.4 + k * 1.5 * x + i, 0) * CFrame.Angles(0, -t * 22 + k * 1.3, 0), 1.4 + 0.45 * k, 0.24, if k % 2 == 0 then PALE else ICE, 0.75 * math.sin(math.pi * x), 210)
					end
				end
				if since >= 0 then
					local radius = a.speed * since
					Blow.land(d, floor.Position, since, if last then 9 else 6, "ice", seed)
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
						-- the ring is a wave of cold with skate blades flying in it. It leaves one way open
						Blow.hoop(d, floor * CFrame.new(0, 0.7, 0), radius, 1.5, WAKE, 0.8 * fade, "soft", a.angle)
						Blow.teeth(d, floor, radius, 14, 3.2 * fade, 0.8, 1.6, WAKE, 0.8 * fade, seed, a.angle)
						local n = if d.low then 5 else 9
						for k = 1, n do
							local on = (k / n + since * (if i % 2 == 0 then 0.42 else -0.42)) % 1
							local tip = gap / 2 + on * (2 * math.pi - gap)
							Blow.arc(d, floor * CFrame.new(0, 1.1, 0), radius, math.max(gap / 2, tip - 9 / math.max(6, radius)), tip, 0.5 * fade, CUT, fade, "hard")
						end
					end
					if last and since < 1.5 then
						-- the last landing: a crown of ice stands up round him
						for k = 1, if d.low then 5 else 9 do
							local pick = Ease.rand(k * 7 + seed)
							local way = floor * CFrame.Angles(0, k * 0.698, 0)
							Blow.shards(d, (way * CFrame.new(0, -0.2, -4.6 - 2 * pick)).Position, way.LookVector, 5.4 + 3.6 * pick, Ease.back(Ease.at(since, 0.02 + 0.05 * pick, 0.18)) * (1 - Ease.at(since, 1, 1.4)), SHARD, 0.96, k + seed, 4)
						end
						d:sparks(floor * CFrame.new(0, 1, 0), since, { n = if d.low then 8 else 24, seed = seed, color = PALE, color2 = ICE, speed = 34, spread = 0.6, up = Vector3.new(0, 1, 0), gravity = 46, size = 0.4, long = 2, life = 1 })
					end
				end
			end
		end,
		cues = {
			{ "each", "sound", "rimeSkater.icicle" }, { "each", "shake", 0.35 }, { "last", "sound", "rimeSkater.freeze" }, { "last", "flash", 0.24 }, { "last", "stop", 0.08 }, { "last", "impact", 0.06 }, { "last", "shake", 0.9 },
		},
	},
	-- the Axel: four times round high over the ring, and down on one blade. The ice opens round it like a flower
	["rimeSkater.axel"] = {
		length = 2.8,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local floor = CFrame.new(c.to + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, c.seed, 0)
			local since = t - c.hit
			if since < 0 then
				-- the cuts of his blade are on the floor before he is: they wind themselves up on the place where he comes down
				local x = Ease.at(t, 0.35, c.hit)
				for i = 0, if d.low then 1 else 2 do
					local turn = t * (4 + 5 * x) + i * 2.094
					Blow.arc(d, floor * CFrame.new(0, 0.4, 0), (a.radius - 0.6) * (1 - 0.6 * x) + 0.3 * i, turn, turn + 1.8, 0.8 * x, CUT, x, "hard")
				end
				local fall = Ease.at(since, -0.34, 0)
				for k = 0, if d.low then 2 else 5 do
					d:ring(floor * CFrame.new(0, (3 + k * 3) * (1 - fall) + 0.6 * k, 0) * CFrame.Angles(0, -t * 24 + k, 0), 2.6 - 0.25 * k, 0.32, if k % 2 == 0 then PALE else ICE, 0.85 * fall, 220)
				end
				return
			end
			local out = Ease.outCubic(math.min(1, since / 0.42))
			local radius = a.radius - 0.6
			Blow.land(d, floor.Position, since, 13, "ice", c.seed)
			local flash = 1 - Ease.at(since, 0.05, 0.4)
			d:light((floor * CFrame.new(0, 3, 0)).Position, PALE, 40, 1.4 * flash)
			-- long cuts run out from the blade
			local star = 1 - Ease.at(since, 0.5, 1.1)
			for k = 1, if d.low then 6 else 11 do
				local way = floor * CFrame.Angles(0, k * 0.571 + 0.2 * Ease.rand(k), 0)
				local long = radius * (if k % 2 == 0 then 1 else 0.62) * Ease.outQuint(math.min(1, since / 0.13))
				d:lick(way.Position, (way * CFrame.new(0.4, 0, -long * 0.33)).Position, (way * CFrame.new(-0.3, 0, -long * 0.66)).Position, (way * CFrame.new(0, 0, -long)).Position, 0.7 * star, 0.1, CUT, LINE, star, "hard")
			end
			if since < 0.62 then
				-- the snow round him is thrown up in a wreath and falls over outward
				local n = if d.low then 6 else 11
				local r = 2.4 + (radius - 3.4) * out
				local tall = 6.4 * math.sin(math.pi * math.min(1, 0.26 + since / 0.8))
				for i = 1, n do
					Sea.surf(d, floor * CFrame.Angles(0, i / n * 2 * math.pi, 0) * CFrame.new(0, 0, -r), 2 * math.pi * r / n * 1.2, tall * (0.8 + 0.3 * Ease.rand(i * 3 + c.seed)), i, 1, Sea.snow)
				end
				Blow.hoop(d, floor * CFrame.new(0, 0.6, 0), 1 + radius * out, 2 * (1 - since / 0.62), WAKE, 1 - since / 0.62, "soft")
				d:emit("sparkle", floor * CFrame.new(0, 1, 0), Vector3.new(9, 0.6, 9), 1.5, 2)
			end
			-- then the ice stands open like petals: a low wreath inside, a high one outside
			local stay = 1 - Ease.at(since, 0.7, 1.05)
			for row = 1, if d.low then 1 else 2 do
				local n = 5 + 3 * row
				for i = 1, n do
					local pick = Ease.rand(i * 5 + row * 17 + c.seed)
					local way = floor * CFrame.Angles(0, (i + 0.5 * row) / n * 2 * math.pi, 0)
					Blow.shards(d, (way * CFrame.new(0, -0.2, -radius * (0.24 + 0.32 * row))).Position, way.LookVector, 2.6 + 2.2 * row + 1.8 * pick, Ease.back(Ease.at(since, 0.03 * row + 0.05 * pick, 0.12 + 0.08 * row)) * stay, SHARD, 0.96, i + row * 7, 3)
				end
			end
			d:sparks(floor * CFrame.new(0, 1, 0), since, { n = if d.low then 8 else 20, seed = c.seed, color = PALE, color2 = ICE, speed = 30, spread = 0.6, up = Vector3.new(0, 1, 0), gravity = 44, size = 0.4, long = 2, life = 0.9 })
		end,
		cues = {
			{ "hit", "sound", "rimeSkater.whoosh", after = -0.7 }, { "hit", "sound", "rimeSkater.chime", after = -0.4 }, { "hit", "sound", "rimeSkater.icebreak" }, { "hit", "sound", "rimeSkater.gust" }, { "hit", "stop", 0.07 }, { "hit", "impact", 0.06 }, { "hit", "flash", 0.2 }, { "hit", "shake", 0.8 },
			{ "hit", "sound", "rimeSkater.icicle", after = 0.1 },
		},
	},
}
