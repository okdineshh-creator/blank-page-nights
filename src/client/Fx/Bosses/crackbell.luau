--!strict
-- What Crackbell's attacks look like: a ghost bell from the sky, jagged tolls, a note that breaks, a clapper on a rope.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local GOLD, PALE = Color3.fromHex("F5C542"), Color3.fromHex("FFF0B3")
local BRONZE, IRON, ROPE, INK = Color3.fromHex("C08434"), Color3.fromHex("3B3747"), Color3.fromHex("CDA66C"), Color3.fromHex("14121A")

-- a bell of light, lip down at `at`
local BELL = { { 1.0, 0.1 }, { 0.88, 0.14 }, { 0.78, 0.2 }, { 0.71, 0.26 }, { 0.66, 0.3 } }
local function ghostBell(d: any, at: CFrame, radius: number, alpha: number)
	local y = 0
	for i, s in BELL do
		local h = s[2] * radius
		d:post(at * CFrame.new(0, y + h / 2, 0), s[1] * radius * 2, h, GOLD, alpha * 0.42, "glass")
		if i ~= 4 then
			d:ring(at * CFrame.new(0, y, 0), s[1] * radius * 1.01, radius * 0.045, PALE, alpha)
		end
		y += h
	end
	d:ball(at * CFrame.new(0, y, 0), Vector3.new(1.32, 1.1, 1.32) * radius, GOLD, alpha * 0.42, "glass")
	d:ring(at * CFrame.new(0, y, 0), radius * 0.67, radius * 0.05, PALE, alpha)
	-- its crack
	local a = at * CFrame.new(0.1 * radius, 0, -radius * 0.96)
	local b = at * CFrame.new(-0.12 * radius, radius * 1.25, -radius * 0.62)
	d:zap(a.Position, b.Position, radius * 0.035, PALE, alpha, 4, 0.16)
	-- the loop it hangs from
	d:ring(at * CFrame.new(0, y + radius * 0.7, 0) * CFrame.Angles(math.rad(90), 0, 0), radius * 0.2, radius * 0.07, GOLD, alpha)
end

-- cracks that run out over the floor
local function floorCracks(d: any, at: Vector3, reach: number, x: number, alpha: number, seed: number)
	local n = if d.low then 5 else 7
	for i = 1, n do
		local a = i / n * 2 * math.pi + Ease.rand(seed + i) * 0.5
		local far = reach * (0.55 + 0.45 * Ease.rand(seed + i * 5)) * x
		d:zap(at + Vector3.new(0, 0.14, 0), at + Vector3.new(math.cos(a) * far, 0.14, math.sin(a) * far), 0.42, GOLD, alpha, seed + i, 0.1)
	end
end

-- a toll: a ring with a broken, toothed edge
local function toll(d: any, at: CFrame, r: number, reach: number)
	if r <= 0.6 or r > reach + 2 then
		return
	end
	local k = math.clamp((reach + 2 - r) / 7, 0, 1)
	local n = if d.low then 16 else 30
	local wide = 2 * r * math.tan(math.pi / n) * 1.03
	for i = 1, n do
		local a = i / n * 2 * math.pi
		local tall = (if i % 2 == 0 then 3.4 else 1.5) * k
		local lean = if i % 2 == 0 then 0.22 else -0.22
		d:box(at * CFrame.Angles(0, a, 0) * CFrame.new(0, tall / 2, -r) * CFrame.Angles(0, 0, lean), Vector3.new(wide * 0.92, tall, 0.2), GOLD, 0.4 * k)
	end
	local ground = at * CFrame.new(0, 0.12, 0)
	d:ring(ground, r, 0.8, PALE, k)
	d:ring(ground, r - 1.6, 0.3, GOLD, 0.7 * k)
	d:ring(ground, r - 2.9, 0.18, GOLD, 0.45 * k)
end

return {
	["crackbell.drop"] = {
		length = 2.7,
		draw = function(d: any, t: number, c: any)
			local at = CFrame.new(c.to) * c.root.Rotation
			local r = c.attack.radius
			local since = t - c.hit
			if t > 0.5 and since < 0 then
				-- a shadow that grows, and the bell high above it
				local x = Ease.at(t, 0.5, c.hit)
				d:disc(at * CFrame.new(0, 0.07, 0), r * (0.35 + 0.65 * x), INK, 0.5 * x)
				local fall = Ease.at(since, -0.62, 0)
				if fall > 0 then
					ghostBell(d, at * CFrame.new(0, 58 * (1 - fall * fall), 0) * CFrame.Angles(0, 0, 0.12 * (1 - fall)), r * 0.86, math.min(1, fall * 2))
				end
			elseif since >= 0 then
				local x = math.min(1, since / 0.5)
				local fade = 1 - Ease.at(since, 0.35, 0.9)
				local shake = 0.05 * math.sin(since * 60) * (1 - x)
				ghostBell(d, at * CFrame.Angles(shake, 0, shake), r * 0.86, fade)
				d:ring(at * CFrame.new(0, 0.2, 0), r * (0.8 + 0.7 * Ease.outQuad(x)), 1.6 * (1 - x) + 0.05, PALE, 1 - x)
				d:wall(at, r * (0.86 + 0.5 * Ease.outQuad(x)), 4.5 * (1 - x), GOLD, 0.5 * (1 - x), 360, 0.3)
				floorCracks(d, c.to, r * 1.05, Ease.outQuint(math.min(1, since / 0.25)), 1 - Ease.at(since, 0.4, 1.05), c.seed)
				d:sparks(at * CFrame.new(0, 0.5, 0), since, { n = 18, seed = c.seed, color = GOLD, color2 = PALE, from = r * 0.7, speed = 26, spread = 0.8, gravity = 60, size = 0.55, long = 2.6, life = 0.8 })
				d:light(c.to + Vector3.new(0, 6, 0), GOLD, 40, 3 * (1 - x))
			end
		end,
		cues = { { 0.55, "sound", "crackbell.clank" }, { 1.0, "sound", "crackbell.fall" }, { "hit", "sound", "crackbell.bell.big" }, { "hit", "shake", 0.8 } },
	},
	["crackbell.toll"] = {
		length = 4.7,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			for i = 0, a.count - 1 do
				local since = t - c.hit - i * a.gap
				if since >= 0 then
					toll(d, c.root, since * a.speed, a.range)
					if since < 0.55 then
						local x = since / 0.55
						local side = if i == 0 then 1 else -1
						local spot = c.root * CFrame.new(side * 2.8, 4.8, -4.4)
						d:ball(spot, 3.4 * Ease.pop(x, 0.12), PALE, 0.8 * (1 - x))
						for k = 1, 3 do
							d:ring(spot * CFrame.Angles(math.rad(90), 0, 0), k * 1.4 + 9 * x, 0.22, if k == 1 then PALE else GOLD, (1 - x) * 0.9)
						end
						d:sparks(spot, since, { n = 14, seed = c.seed + i, color = PALE, color2 = GOLD, speed = 22, up = (c.root * CFrame.new(side, 0.6, -1)).Position - c.root.Position, spread = 0.4, gravity = 40, size = 0.35, long = 3, life = 0.5 })
						d:light(spot.Position, GOLD, 34, 2.6 * (1 - x))
					end
				end
			end
		end,
		cues = { { "hit", "sound", "crackbell.bell" }, { "hit", "shake", 0.45 }, { 2.4, "sound", "crackbell.bell" }, { 2.4, "shake", 0.45 } },
	},
	["crackbell.note"] = {
		length = 2.3,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local crack = c.root * CFrame.new(0, 6.4, -4.2)
			local since = t - c.hit
			if since < 0 then
				-- light is dragged into the crack while he pulls it open
				local x = Ease.at(t, 0.35, c.hit)
				if x > 0 then
					for i = 1, if d.low then 5 else 10 do
						local s = (t * 1.6 + i * 0.37) % 1
						local turn = math.rad((Ease.rand(i + c.seed) - 0.5) * a.angle)
						local far = 14 * (1 - s)
						local p = (crack * CFrame.Angles((Ease.rand(i * 3) - 0.5) * 0.8, -turn, 0) * CFrame.new(0, 0, -far)).Position
						d:ball(p, 0.34 * (0.4 + s), GOLD, x * s)
					end
					d:ball(crack, Vector3.new(0.8, 4.6, 0.6) * x, PALE, 0.7 * x)
				end
				return
			end
			local x = math.min(1, since / 0.7)
			local half = a.angle / 2
			d:disc(c.root * CFrame.new(0, 0.1, 0), a.range * Ease.outQuad(math.min(1, since / 0.18)), GOLD, 0.34 * (1 - x), a.angle)
			-- three broken fronts chase each other to the edge
			for i = 0, 2 do
				local r = (since - i * 0.09) * 120
				if r > 2 and r < a.range + 3 then
					local k = 1 - x
					d:ring(c.root * CFrame.new(0, 0.14, 0), r, 1.2 - i * 0.3, if i == 0 then PALE else GOLD, k, a.angle)
					local n = if d.low then 5 else 9
					for j = 1, n do
						local turn = math.rad(-half + a.angle * (j - 0.5) / n)
						local tall = if j % 2 == 0 then 5.5 else 3
						d:box(c.root * CFrame.Angles(0, turn, 0) * CFrame.new(0, tall / 2, -r) * CFrame.Angles(0, 0, if j % 2 == 0 then 0.3 else -0.3), Vector3.new(r * math.rad(a.angle) / n * 0.8, tall, 0.25), GOLD, 0.42 * k)
					end
				end
			end
			-- jagged beams
			if since < 0.5 then
				local n = if d.low then 3 else 6
				for i = 1, n do
					local turn = math.rad(-half + a.angle * (i - 0.5) / n)
					local far = c.root * CFrame.Angles(0, turn, 0) * CFrame.new(0, 1.2, -a.range * Ease.outQuad(math.min(1, since / 0.14)))
					d:zap(crack.Position, far.Position, 0.62 * (1 - since / 0.5), PALE, 1, c.seed + i + math.floor(since * 24) * 7, 0.07)
				end
				d:ball(crack, Vector3.new(2.6, 6.8, 1.6) * (1 - since), PALE, 0.9 * (1 - since / 0.5))
				d:light(crack.Position, GOLD, 40, 3 * (1 - since / 0.5))
			end
		end,
		cues = { { 0.4, "sound", "crackbell.crack" }, { "hit", "sound", "crackbell.scream" }, { "hit", "shake", 0.6 } },
	},
	["crackbell.swing"] = {
		length = 3.4,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local half = a.angle / 2
			local grip = c.root * CFrame.new(0, 13.5, 0)
			local function weight(at: CFrame, size: number)
				d:ball(at, 4.4 * size, IRON, 1, "metal")
				d:post(at, 4.55 * size, 0.8 * size, BRONZE, 1, "metal")
				d:ball(at * CFrame.new(0, -1.9 * size, 0), 1.7 * size, IRON, 1, "metal")
				d:ball(at * CFrame.new(0, 0, 0), 5.2 * size, GOLD, 0.22, "field")
			end
			local since = t - c.hit
			if since < 0 then
				-- faster and wider above his head
				local x = Ease.at(t, 0.5, c.hit)
				if t > 0.5 then
					local turn = -(x * x * 2.4 + x * 1.2) * 2 * math.pi + math.rad(half) + 3.6 * 2 * math.pi
					local r = 5 + 9 * x
					local at = c.root * CFrame.Angles(0, -turn, 0) * CFrame.new(0, 17 - 3 * x, -r)
					weight(at, 0.62 + 0.3 * x)
					d:beam(grip.Position, at.Position, 0.32, ROPE, 1, "cloth")
					d:ring(c.root * CFrame.new(0, 17 - 3 * x, 0) * CFrame.Angles(0, -turn + 0.9, 0), r, 0.9, PALE, 0.55 * x, 100)
				end
				return
			end
			local x = math.min(1, since / a.time)
			local face = math.rad(half - a.angle * x)
			local back = Ease.at(since, a.time + 0.35, a.time + 0.75)
			local slam = since - a.time
			local r = a.range * (1 - 0.86 * Ease.smooth(back))
			local y = 2.6 + 9 * back - 0.6 * Ease.at(slam, 0, 0.06) * (1 - back)
			-- the rope lags behind the weight a little
			local points = {}
			for i = 0, 6 do
				local f = i / 6
				local lag = math.sin(f * math.pi) * 0.1
				local p = c.root * CFrame.Angles(0, -(face - lag), 0) * CFrame.new(0, 10.5 + (y - 10.5) * f ^ 0.7, -r * f)
				points[i + 1] = p.Position
			end
			d:path(points, 0.5, 0.36, ROPE, 1, 1, "cloth")
			local head = c.root * CFrame.Angles(0, -face, 0) * CFrame.new(0, y, -r)
			weight(head, 1)
			-- it ends with a crash that splits the floor
			if slam >= 0 and slam < 0.9 then
				local k = math.min(1, slam / 0.5)
				local floor = CFrame.new(head.X, c.root.Position.Y, head.Z)
				d:ring(floor * CFrame.new(0, 0.15, 0), 3 + 12 * Ease.outQuad(k), 1.8 * (1 - k) + 0.05, PALE, 1 - k)
				d:wall(floor, 3 + 9 * Ease.outQuad(k), 5 * (1 - k), GOLD, 0.45 * (1 - k), 360, 0.3)
				floorCracks(d, floor.Position, 13, Ease.outQuint(math.min(1, slam / 0.2)), 1 - Ease.at(slam, 0.4, 0.9), c.seed + 3)
				d:sparks(floor * CFrame.new(0, 0.6, 0), slam, { n = 18, seed = c.seed + 5, color = GOLD, color2 = PALE, speed = 30, spread = 0.7, gravity = 60, size = 0.6, long = 2.6, life = 0.7 })
				d:light(floor.Position + Vector3.new(0, 5, 0), GOLD, 36, 2.8 * (1 - k))
			end
			if since < a.time then
				local arc = math.min(70, a.angle * x)
				local mid = face + math.rad(arc / 2)
				local at = c.root * CFrame.Angles(0, -mid, 0)
				d:ring(at * CFrame.new(0, 0.14, 0), a.range + 2, 5.5, GOLD, 0.34, arc)
				d:ring(at * CFrame.new(0, 2.6, 0), a.range + 0.5, 1.2, PALE, 0.8, arc)
				d:ring(at * CFrame.new(0, 2.2, 0), a.range * 0.8, 0.4, PALE, 0.5, arc * 0.8)
				d:ring(at * CFrame.new(0, 2.0, 0), a.range * 0.55, 0.3, GOLD, 0.4, arc * 0.7)
				d:sparks(head * CFrame.new(0, -2.2, 0), (since * 5 % 1) * 0.3, { n = 8, seed = math.floor(since * 5) + c.seed, color = PALE, color2 = GOLD, speed = 18, spread = 0.6, size = 0.4, long = 2.6, life = 0.35 })
				d:light(head.Position, GOLD, 24, 1.4)
			end
		end,
		cues = { { 0.5, "sound", "crackbell.whirl" }, { 0.95, "sound", "crackbell.whirl" }, { "hit", "sound", "crackbell.swing" }, { "hit", "shake", 0.35 }, { 2.5, "sound", "crackbell.bell.big" }, { 2.5, "shake", 0.9 } },
	},
}
