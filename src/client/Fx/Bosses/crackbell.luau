--!strict
-- What Crackbell's attacks look like: a ghost bell from the sky, jagged tolls, a note that breaks, a clapper on a rope.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parts.blow)
local Ease = Kit.Ease

local GOLD, PALE = Color3.fromHex("F5C542"), Color3.fromHex("E6CB84")
local SHELL = Color3.fromHex("6A4420")
local BRONZE, IRON, ROPE, INK = Color3.fromHex("C08434"), Color3.fromHex("3B3747"), Color3.fromHex("8E7048"), Color3.fromHex("14121A")

local SOLID = { 1, 1 }
local CRACK = { { Color3.fromHex("8A5A12"), GOLD }, { Color3.fromHex("FBEBBE"), PALE } }
local QUIET = { Color3.fromHex("2B7059"), Color3.fromHex("8FE8BC") }
local SWEEP, EDGE = { Color3.fromHex("8A5A12"), Color3.fromHex("D8A03C") }, { Color3.fromHex("F3DDA0") }

-- a bell of dark bronze that lets the player be seen, lip down at `at`
local BELL = { { 1.0, 0.1 }, { 0.88, 0.14 }, { 0.78, 0.2 }, { 0.71, 0.26 }, { 0.66, 0.3 } }
local function ghostBell(d: any, at: CFrame, radius: number, alpha: number)
	local y = 0
	for i, s in BELL do
		local h = s[2] * radius
		d:post(at * CFrame.new(0, y + h / 2, 0), s[1] * radius * 2, h, SHELL, alpha * 0.6, "smooth")
		if i ~= 4 then
			d:ring(at * CFrame.new(0, y, 0), s[1] * radius * 1.01, radius * 0.045, if i == 1 then PALE else BRONZE, alpha)
		end
		y += h
	end
	d:ball(at * CFrame.new(0, y, 0), Vector3.new(1.32, 1.1, 1.32) * radius, SHELL, alpha * 0.6, "smooth")
	d:ring(at * CFrame.new(0, y, 0), radius * 0.67, radius * 0.05, BRONZE, alpha)
	-- its crack
	local a = at * CFrame.new(0.1 * radius, 0, -radius * 0.96)
	local b = at * CFrame.new(-0.12 * radius, radius * 1.25, -radius * 0.62)
	d:zap(a.Position, b.Position, radius * 0.035, PALE, alpha, 4, 0.16)
	-- the loop it hangs from
	d:ring(at * CFrame.new(0, y + radius * 0.7, 0) * CFrame.Angles(math.rad(90), 0, 0), radius * 0.2, radius * 0.07, BRONZE, alpha)
end

-- one toll: a broken wave of sound. It runs outward as a jagged line, and the floor smokes under it.
-- gap: its opening in degrees, where `at` looks
local function toll(d: any, at: CFrame, r: number, reach: number, gap: number?)
	if r <= 1 or r > reach + 1.5 then
		return
	end
	local k = math.clamp((reach + 1.5 - r) / 6, 0, 1)
	Blow.swell(d, at, r, 2.1, "bell", k, 3, gap)
	local n = if d.low then 14 else 26
	local open = math.rad(gap or 0)
	local last = nil
	for i = 0, n do
		local high = (if i % 2 == 0 then 1.2 else 4.6 + 1.6 * math.sin(i % n * 2.7)) * k
		local here = at * CFrame.Angles(0, open / 2 + i / n * (2 * math.pi - open), 0) * Vector3.new(0, high, -r - (if i % 2 == 0 then 0 else 1.4))
		if last then
			d:lick(last, last:Lerp(here, 0.33), last:Lerp(here, 0.66), here, 0.34 * k, 0.34 * k, EDGE, SOLID, k, "hard")
			d:lick(last, last:Lerp(here, 0.33), last:Lerp(here, 0.66), here, 1.5 * k, 1.5 * k, SWEEP, SOLID, 0.8 * k, "soft")
		end
		last = here
	end
end

return {
	["crackbell.drop"] = {
		length = 4.3,
		draw = function(d: any, t: number, c: any)
			local at = CFrame.new(c.to) * c.root.Rotation
			local r = c.attack.radius
			local since = t - c.hit
			if since > -1 and since < 0 then
				-- a shadow that grows, and the bell high above it
				local x = 1 + since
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
				Blow.land(d, c.to, since, r * 1.5, "bell", c.seed)
				Blow.crater(d, c.to, since, r * 0.5, 2.6, "bell", c.seed)
				d:ring(at * CFrame.new(0, 0.2, 0), r * (0.8 + 0.7 * Ease.outQuad(x)), 1.6 * (1 - x) + 0.05, PALE, 1 - x)
				d:sparks(at * CFrame.new(0, 0.5, 0), since, { n = 18, seed = c.seed, color = GOLD, color2 = PALE, from = r * 0.7, speed = 26, spread = 0.8, gravity = 60, size = 0.55, long = 2.6, life = 0.8 })
				d:light(c.to + Vector3.new(0, 6, 0), GOLD, 40, 3 * (1 - x))
			end
		end,
		cues = { { "hit", "sound", "crackbell.clank", after = -0.9 }, { "hit", "sound", "crackbell.fall", after = -0.5 }, { "hit", "sound", "crackbell.bell.big" }, { "hit", "shake", 0.8 }, { "hit", "stop", 0.06 } },
	},
	["crackbell.toll"] = {
		length = 5.6,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			for i, ring in Blow.rings(c) do
				local since = t - c.hit - (i - 1) * a.gap
				if since >= 0 then
					toll(d, ring, since * a.speed, a.range, a.angle)
					if since < 0.55 then
						local x = since / 0.55
						local side = if i % 2 == 1 then 1 else -1
						local spot = c.root * CFrame.new(side * 2.8, 4.8, -4.4)
						Blow.land(d, (c.root * CFrame.new(side * 2.8, 0, -4.4)).Position, since, 7, "bell", c.seed + i)
						for k = 0, 2 do
							local own = Ease.at(x, 0.12 * k, 0.7 + 0.15 * k)
							Blow.hoop(d, spot * CFrame.Angles(math.rad(90), 0, 0), 1.2 + 9 * own, 1.4 * (1 - own), SWEEP, 1 - own, if k == 0 then "hard" else "soft")
						end
						d:sparks(spot, since, { n = 14, seed = c.seed + i, color = PALE, color2 = GOLD, speed = 22, up = (c.root * CFrame.new(side, 0.6, -1)).Position - c.root.Position, spread = 0.4, gravity = 40, size = 0.35, long = 3, life = 0.5 })
						d:light(spot.Position, GOLD, 34, 2.6 * (1 - x))
					end
				end
			end
		end,
		cues = { { "each", "sound", "crackbell.bell" }, { "each", "shake", 0.45 } },
	},
	["crackbell.note"] = {
		length = 2.3,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local crack = c.root * CFrame.new(0, 6.4, -4.2)
			local since = t - c.hit
			if since < 0 then
				-- light is dragged into the crack while he pulls it open
				local x = Ease.at(since, -0.9, 0)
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
			local wide = math.rad(a.angle)
			Blow.land(d, (c.root * CFrame.new(0, 0, -5)).Position, since, 8, "bell", c.seed)
			-- broken fronts chase each other to the edge, and the floor smokes where they passed
			for i = 0, if d.low then 2 else 4 do
				local r = (since - i * 0.06) * 120
				if r > 2 and r < a.range + 3 then
					local k = 1 - x
					local at = c.root * CFrame.new(0, 0.6 + i * 1.5, 0) * CFrame.Angles(0, (i % 2 - 0.5) * 0.3, 0)
					Blow.front(d, at, r, wide * (1 - 0.12 * i), if i % 2 == 0 then 3.4 - 0.4 * i else 0.45, if i % 2 == 0 then SWEEP else EDGE, k, if i % 2 == 0 then "soft" else "hard")
				end
			end
			if since < 0.3 then
				local r = math.min(a.range, 4 + since * 110)
				for i = 1, if d.low then 2 else 4 do
					local way = c.root * CFrame.Angles(0, wide * ((i - 0.5) / 4 - 0.5), 0) * CFrame.new(0, 0.5, -r)
					d:emit("dust", way * CFrame.Angles(-0.9, 0, 0), Vector3.new(8, 0.4, 5), 2, 1.6)
				end
			end
			-- jagged beams
			if since < 0.5 then
				local n = if d.low then 3 else 6
				for i = 1, n do
					local turn = math.rad(-half + a.angle * (i - 0.5) / n)
					local far = c.root * CFrame.Angles(0, turn, 0) * CFrame.new(0, 1.2, -a.range * Ease.outQuad(math.min(1, since / 0.14)))
					Blow.bolt(d, crack.Position, far.Position, 0.4 * (1 - since / 0.5), CRACK, 1, since, c.seed + i)
				end
				d:ball(crack, Vector3.new(2.6, 6.8, 1.6) * (1 - since), PALE, 0.9 * (1 - since / 0.5))
				d:light(crack.Position, GOLD, 40, 3 * (1 - since / 0.5))
			end
		end,
		cues = { { "hit", "sound", "crackbell.crack", after = -0.85 }, { "hit", "sound", "crackbell.scream" }, { "hit", "shake", 0.6 } },
	},
	["crackbell.swing"] = {
		length = 5,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local half = a.angle / 2
			local grip = c.root * CFrame.new(0, 13.5, 0)
			local function weight(at: CFrame, size: number)
				d:ball(at, 4.6 * size, IRON, 1, "smooth")
				d:post(at, 4.8 * size, 0.9 * size, BRONZE, 1, "smooth")
				d:post(at * CFrame.new(0, 2.2 * size, 0), 1.4 * size, 1.6 * size, BRONZE, 1, "smooth")
				d:ball(at * CFrame.new(0, -2.1 * size, 0), 2 * size, IRON, 1, "smooth")
			end
			local since = t - c.hit
			if since < 0 then
				-- faster and wider above his head
				local x = Ease.at(since, -0.9, 0)
				if x > 0 then
					local turn = -(x * x * 2.4 + x * 1.2) * 2 * math.pi + math.rad(half) + 3.6 * 2 * math.pi
					local r = 5 + 9 * x
					local at = c.root * CFrame.Angles(0, -turn, 0) * CFrame.new(0, 17 - 3 * x, -r)
					weight(at, 0.62 + 0.3 * x)
					d:beam(grip.Position, at.Position, 0.32, ROPE, 1, "cloth")
					Blow.arc(d, c.root * CFrame.new(0, 17 - 3 * x, 0), r, turn + 2.4 * x, turn, 4.4, SWEEP, 0.8 * x, "soft")
					Blow.arc(d, c.root * CFrame.new(0, 17 - 3 * x, 0), r, turn + 1.6 * x, turn, 0.8, EDGE, x, "hard")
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
				d:ring(floor * CFrame.new(0, 0.15, 0), 3 + 12 * Ease.outQuad(k), 1.2 * (1 - k) + 0.05, PALE, 1 - k)
				Blow.land(d, floor.Position, slam, 15, "bell", c.seed + 3)
				d:sparks(floor * CFrame.new(0, 0.6, 0), slam, { n = 18, seed = c.seed + 5, color = GOLD, color2 = PALE, speed = 30, spread = 0.7, gravity = 60, size = 0.6, long = 2.6, life = 0.7 })
				d:light(floor.Position + Vector3.new(0, 5, 0), GOLD, 36, 2.8 * (1 - k))
			end
			if slam >= 0 then
				local far = c.root * CFrame.Angles(0, -math.rad(-half), 0) * CFrame.new(0, 0, -a.range)
				Blow.crater(d, Vector3.new(far.X, c.root.Position.Y, far.Z), slam, 6.5, 2.4, "bell", c.seed)
			end
			if since < a.time then
				-- the air is torn open behind it, low over the floor and as high as a house
				local tail = face + math.min(1.5, math.rad(a.angle) * x)
				local mid = c.root * CFrame.new(0, 2.6, 0)
				Blow.arc(d, mid, a.range, tail, face, 11, SWEEP, 0.7, "soft")
				Blow.arc(d, mid, a.range + 1, tail, face, 4.6, SWEEP, 1, "soft")
				Blow.arc(d, mid * CFrame.new(0, 1.2, 0), a.range + 0.4, tail - 0.3, face, 1.1, EDGE, 1, "hard")
				Blow.arc(d, mid * CFrame.new(0, -1.6, 0), a.range * 0.72, tail - 0.2, face + 0.08, 3.4, SWEEP, 0.6, "soft")
				Blow.arc(d, mid * CFrame.new(0, 3.4, 0), a.range * 0.88, tail - 0.4, face + 0.05, 2.4, EDGE, 0.5, "soft")
				local under = CFrame.new(head.X, c.root.Position.Y + 0.3, head.Z)
				d:emit("dust", under, Vector3.new(4, 0.4, 4), 1.4, 2.4)
				d:emit("burst", under, Vector3.new(2, 0.4, 2), 0.9, 0.5)
				d:sparks(head * CFrame.new(0, -2.2, 0), (since * 5 % 1) * 0.3, { n = 8, seed = math.floor(since * 5) + c.seed, color = PALE, color2 = GOLD, speed = 18, spread = 0.6, size = 0.4, long = 2.6, life = 0.35 })
				d:light(head.Position, GOLD, 24, 1.4)
			end
		end,
		cues = { { "hit", "sound", "crackbell.whirl", after = -0.85 }, { "hit", "sound", "crackbell.whirl", after = -0.42 }, { "hit", "sound", "crackbell.swing" }, { "hit", "shake", 0.35 }, { "hit", "sound", "crackbell.bell.big", after = 1.1 }, { "hit", "shake", 0.9, after = 1.1 } },
	},
	-- one of the little bells he shakes off: it drops on the mark that follows the player, rings and rolls away
	["crackbell.bells"] = {
		length = 2.6,
		draw = function(d: any, t: number, c: any)
			local since = t - c.hit
			local r = c.attack.radius
			local n = c.n or 1
			local at = CFrame.new(c.to) * CFrame.Angles(0, n * 2.1, 0)
			if since < 0 then
				local x = Ease.at(since, -0.55, 0)
				if x > 0 then
					ghostBell(d, at * CFrame.new(0, 40 * (1 - x * x), 0) * CFrame.Angles(0.3 * (1 - x), 0, 0.3 * (1 - x)), r * 0.62, 1)
					local top = c.to + Vector3.new(0, 40 * (1 - x * x) + r, 0)
					d:lick(top + Vector3.new(0, 18, 0), top + Vector3.new(0, 12, 0), top + Vector3.new(0, 6, 0), top, 0.3, r * 0.8, SWEEP, SOLID, 0.6 * x, "soft")
				end
				return
			end
			local x = math.min(1, since / 0.5)
			local tilt = Ease.outQuad(math.min(1, since / 0.7)) * 1.3
			local hop = 3 * Ease.bump(math.min(1, since / 0.45))
			ghostBell(d, at * CFrame.new(0, hop, 0) * CFrame.Angles(0, 0, tilt), r * 0.62, 1 - Ease.at(since, 0.45, 0.85))
			Blow.land(d, c.to, since, r * 1.6, "bell", c.seed + n)
			for k = 0, 1 do
				local own = Ease.at(since, 0.08 * k, 0.4 + 0.1 * k)
				Blow.hoop(d, at * CFrame.new(0, 1 + k, 0), r * (0.4 + 0.9 * own), 1.1 * (1 - own), if k == 0 then EDGE else SWEEP, 1 - own, if k == 0 then "hard" else "soft")
			end
			d:sparks(at * CFrame.new(0, 0.4, 0), since, { n = 9, seed = c.seed + n, color = GOLD, color2 = PALE, speed = 19, spread = 0.8, gravity = 50, size = 0.4, long = 2.4, life = 0.5 })
			d:light(c.to + Vector3.new(0, 4, 0), GOLD, 22, 1.8 * (1 - x))
		end,
		cues = { { "hit", "sound", "crackbell.bell" }, { "hit", "shake", 0.22 } },
	},
	-- the bell he broke, as big as the whole circle, comes down over everybody. Only under its three cracks nobody is hurt
	["crackbell.last"] = {
		length = 4.8,
		draw = function(d: any, t: number, c: any)
			local since = t - c.hit
			local floor = CFrame.new(c.centre)
			local wide = c.arena - 2
			if since < 0 then
				local x = t / c.hit
				local fall = Ease.at(since, -0.7, 0)
				d:disc(floor * CFrame.new(0, 0.07, 0), wide * (0.5 + 0.5 * x), INK, 0.4 * x)
				local up = 34 * (1 - fall * fall * fall) + 6 * math.sin(t * 2.2) * (1 - fall)
				ghostBell(d, floor * CFrame.new(0, up, 0) * CFrame.Angles(0.05 * math.sin(t * 2.6) * (1 - fall), 0, 0.07 * math.sin(t * 2.1) * (1 - fall)), wide, 0.55 * math.min(1, x * 2))
				-- his own bell hums louder and louder
				local heart = c.root * CFrame.new(0, 7, 0)
				for i = 0, 1 do
					local k = (t * 1.6 + i * 0.5) % 1
					Blow.hoop(d, heart, 5 + 12 * (1 - k), 0.5 + 0.8 * x, SWEEP, x * k, "soft")
				end
				d:light(heart.Position, GOLD, 20 + 30 * x, 2 * x)
				return
			end
			local shake = 0.03 * math.sin(since * 50) * math.max(0, 1 - since * 1.6)
			ghostBell(d, floor * CFrame.Angles(shake, 0, shake), wide, 0.6 * (1 - Ease.at(since, 0.25, 0.9)))
			for i = 0, if d.low then 1 else 2 do
				toll(d, floor, wide - (since - 0.1 * i) * 70, wide)
			end
			local foot = (c.root * CFrame.new(0, 0, -5)).Position
			Blow.land(d, foot, since, 26, "bell", c.seed)
			Blow.crater(d, foot, since, 11, 1.9, "bell", c.seed)
			for i = 1, if d.low then 3 else 8 do
				local turn = i * 0.785 + c.seed
				Blow.land(d, c.centre + Vector3.new(math.cos(turn) * (wide - 5), 0, math.sin(turn) * (wide - 5)), since - 0.02 * i, 14, "bell", c.seed + i)
			end
			d:light(foot + Vector3.new(0, 8, 0), GOLD, 60, 3.4 * (1 - math.min(1, since / 0.7)))
			for _, spot in c.spots or {} do
				local fade = 1 - Ease.at(since, 0.15, 0.8)
				Blow.hoop(d, CFrame.new(spot + Vector3.new(0, 1.2, 0)), c.attack.radius, 2.2 * fade, QUIET, fade, "soft")
			end
		end,
		cues = {
			{ "hit", "sound", "crackbell.bell", after = -2.1 }, { "hit", "sound", "crackbell.bell", after = -1.3 }, { "hit", "sound", "crackbell.fall", after = -0.6 }, { "hit", "shake", 0.2, after = -1.3 }, { "hit", "shake", 0.3, after = -0.6 },
			{ "hit", "sound", "crackbell.bell.big" }, { "hit", "sound", "any.slam" }, { "hit", "stop", 0.1 }, { "hit", "impact", 0.06 }, { "hit", "flash", 0.22 }, { "hit", "shake", 1 }, { "hit", "sound", "crackbell.bell.big", after = 0.5 },
		},
	},
}
