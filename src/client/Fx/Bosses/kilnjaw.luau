--!strict
-- Old Kilnjaw's four attacks: a river of molten glass, a floor that bites, a furnace roar, and the blow that makes the ground grow teeth.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local PALE, GLASS, DEEP = Color3.fromHex("E8B48E"), Color3.fromHex("9A4038"), Color3.fromHex("4A1618")
local LIGHT, FIRE, EMBER, CRUST = Color3.fromHex("FFC469"), Color3.fromHex("E8601F"), Color3.fromHex("8E2A12"), Color3.fromHex("2E1D1C")

local function aim(c: any): CFrame
	if not c.begin then
		local from = c.root.Position
		local gap = Vector3.new(c.to.X - from.X, 0, c.to.Z - from.Z)
		c.begin = CFrame.lookAt(from, from + (if gap.Magnitude > 0.1 then gap else c.root.LookVector))
	end
	return c.begin
end

-- hot glass cools from yellow over orange to a black crust
local function heat(x: number): Color3
	if x < 0.35 then
		return LIGHT:Lerp(FIRE, x / 0.35)
	elseif x < 0.7 then
		return FIRE:Lerp(EMBER, (x - 0.35) / 0.35)
	end
	return EMBER:Lerp(CRUST, math.min(1, (x - 0.7) / 0.3))
end

-- one tooth of glass with fire inside; the point looks along +y
local function tooth(d: any, at: CFrame, r: number, h: number, alpha: number)
	d:cone(at, r, h, GLASS, 0.7 * alpha, "glass")
	d:cone(at, r * 0.55, h * 0.72, LIGHT, alpha)
end

return {
	["kilnjaw.river"] = {
		length = 3.6,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local base = aim(c)
			local since = t - c.hit
			local mouth = (base * CFrame.new(0, 6.6, -5.6)).Position
			if since < 0 then
				-- it bubbles over while he gargles
				local x = Ease.at(t, 0.35, 0.6)
				local lip = (base * CFrame.new(0, 11.4, 1)).Position
				d:sparks(CFrame.new(lip), (t * 1.6) % 1, { n = 9, seed = c.seed, color = LIGHT, color2 = FIRE, speed = 13 * x, spread = 0.45, gravity = 30, drag = 0.6, size = 0.6, life = 0.9, kind = "ball" })
				d:light(lip, FIRE, 20, 1.2 * x)
				return
			end
			local front = a.range * Ease.outQuad(math.min(1, since / 0.26))
			local gone = Ease.at(since, 1.5, 2.2)
			-- the pour: thick, and it swings a little
			local on = 1 - Ease.at(since, 0.66, 0.82)
			if on > 0 then
				local wag = math.sin(t * 17) * 0.4
				local mid = (base * CFrame.new(wag, 5.4, -8.6)).Position
				local low = (base * CFrame.new(wag * 0.4, 0.3, -11)).Position
				d:path({ mouth, mid, low }, 3 * on, 4 * on, FIRE, 1, 1)
				d:path({ mouth, mid, low }, 1.7 * on, 2.4 * on, LIGHT, 1, 1)
				d:ball(low, Vector3.new(7, 1.6, 7) * on, LIGHT, 0.9 * on)
				d:sparks(CFrame.new(low), (t * 2.2) % 1, { n = 8, seed = c.seed + 2, color = LIGHT, color2 = FIRE, speed = 17, spread = 0.6, gravity = 36, drag = 0.5, size = 0.55, life = 0.7, kind = "ball" })
				d:light(low, FIRE, 34, 2.4 * on)
			end
			-- the river: fat lumps that melt into each other and cool from the far end to the mouth
			local n = if d.low then 7 else 12
			for i = 1, n do
				local far = 8 + (a.range - 11) * (i - 0.5) / n
				if front > far then
					local age = since - 0.26 * far / a.range
					local cool = math.clamp((age - 0.35 - 0.3 * (1 - i / n)) / 1, 0, 1)
					local wide = a.radius * (1.7 + 0.24 * math.sin(i * 2.3)) * Ease.back(math.min(1, age / 0.16)) * (1 - 0.3 * gone)
					local long = (a.range - 8) / n * 1.9
					local at = base * CFrame.new(math.sin(i * 1.9) * 0.7, 0.05 - 0.6 * gone, -far)
					local beat = 1 + 0.07 * math.sin(t * 13 - i * 1.4) * (1 - cool)
					d:ball(at, Vector3.new(wide * beat, 1.1, long), heat(0.45 + 0.55 * cool), 1 - gone, "smooth")
					d:ball(at * CFrame.new(0, 0.22, 0), Vector3.new(wide * 0.72 * beat, 1.1, long * 0.95), heat(0.2 + 0.8 * cool), 1 - gone, if cool < 0.5 then "neon" else "smooth")
					if cool < 0.75 then
						-- brighter lumps swim down the middle
						local swim = (t * 3 + i * 0.37) % 1
						d:ball(at * CFrame.new(math.sin(i) * 0.8, 0.5, long * (0.5 - swim)), Vector3.new(wide * 0.3, 0.9, long * 0.5), LIGHT, math.sin(swim * math.pi) * (1 - cool / 0.75))
					end
				end
			end
			-- glass teeth crack out of both banks as it passes
			local m = if d.low then 8 else 18
			for i = 1, m do
				local far = 9 + (a.range - 11) * i / m
				local age = since - 0.26 * far / a.range - 0.03
				if age > 0 and age < 1.5 then
					local side = if i % 2 == 0 then 1 else -1
					local size = Ease.back(math.min(1, age / 0.14)) * (1 - Ease.at(age, 0.9, 1.4))
					local at = base * CFrame.new(side * a.radius * 0.94, -0.2, -far) * CFrame.Angles(-0.3 + 0.5 * Ease.rand(i), 0, side * -0.55)
					d:cone(at, 0.75 * size, (3 + 2.4 * Ease.rand(i + 9)) * size, if i % 3 == 0 then PALE else GLASS, 0.9, "glass")
				end
			end
			if front < a.range then
				local head = base * CFrame.new(0, 0.8, -front)
				d:ball(head, Vector3.new(a.radius * 1.7, 3, 4), LIGHT, 0.95)
				d:sparks(head * CFrame.Angles(-1, 0, 0), since, { n = 10, seed = c.seed + 7, color = LIGHT, color2 = FIRE, speed = 26, spread = 0.5, gravity = 30, size = 0.6, life = 0.6, kind = "ball" })
			end
		end,
		cues = { { 0.34, "sound", "kilnjaw.gargle" }, { "hit", "sound", "kilnjaw.river" }, { "hit", "flash", 0.12 }, { "hit", "shake", 0.6 }, { 2.02, "sound", "kilnjaw.shut" }, { 2.02, "shake", 0.25 } },
	},
	["kilnjaw.bite"] = {
		length = 2.8,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local mid = CFrame.new(c.to + Vector3.new(0, 0.1, 0))
			local since = t - c.hit
			local n = if d.low then 6 else 11
			-- a second jaw opens in the floor and in the air over it
			local rise = Ease.at(t, 0.3, 0.75)
			local shut = Ease.at(since, -0.1, 0) ^ 2
			local again = if since > 0 then math.sin(Ease.at(since, 0.02, 0.15) * math.pi) else 0
			local gap = (13 + 0.5 * math.sin(t * 40) * rise) * (1 - shut) + 3.4 * again
			local crumble = Ease.at(since, 0.3, 0.62)
			if rise > 0 and crumble < 1 then
				local left = 1 - crumble
				for i = 1, n do
					local turn = CFrame.Angles(0, i / n * 2 * math.pi, 0)
					local grow = Ease.back(math.clamp(rise * 1.7 - 0.7 * ((i * 5) % n) / n, 0, 1))
					local r = a.radius * 0.86
					-- lower teeth lean in, upper teeth hang between them
					tooth(d, mid * turn * CFrame.new(0, -1.4 - 2.4 * (1 - grow) - 3 * crumble, -r) * CFrame.Angles(0.42, 0, 0), 1.9 * left, (6 + 1.4 * (i % 2)) * left * grow, rise)
					local over = mid * CFrame.Angles(0, (i + 0.5) / n * 2 * math.pi, 0) * CFrame.new(0, 7.4 + gap - 5 * crumble, -r) * CFrame.Angles(math.pi - 0.42, 0, 0)
					tooth(d, over, 1.9 * left, (6.4 + 1.2 * (i % 2)) * left * grow, rise)
				end
				d:ring(mid * CFrame.new(0, 7.6 + gap - 5 * crumble, 0), a.radius * 0.88, 1.5 * left * rise, EMBER, rise * left)
				d:ring(mid, a.radius * 0.9, 1.4 * left * rise, FIRE, rise * left)
				d:disc(mid, a.radius * 0.8, EMBER, 0.55 * rise * left, 360)
				d:light(mid.Position + Vector3.new(0, 4, 0), FIRE, 26, 1.2 * rise * left)
			end
			if since > 0 and since < 0.7 then
				local out = Ease.outCubic(math.min(1, since / 0.3))
				local fade = 1 - Ease.at(since, 0.05, 0.45)
				d:ring(mid * CFrame.new(0, 3.4, 0), a.radius * (0.8 + 0.9 * out), 1.3 * fade, PALE, fade)
				d:ball(mid * CFrame.new(0, 3.2, 0), Vector3.new(16, 5, 16) * (0.5 + 0.5 * out), LIGHT, 0.7 * (1 - Ease.at(since, 0, 0.14)))
				d:sparks(mid * CFrame.new(0, 3.4, 0), since, { n = 16, seed = c.seed, color = LIGHT, color2 = FIRE, speed = 40, spread = 1, gravity = 26, drag = 1.6, size = 0.42, long = 3, life = 0.7 })
			end
			-- what is left of the teeth rains down
			if since > 0.3 then
				d:sparks(mid * CFrame.new(0, 4, 0), since - 0.3, { n = 20, seed = c.seed + 4, color = PALE, color2 = GLASS, speed = 22, spread = 0.9, gravity = 38, drag = 1, size = 0.8, long = 1.7, life = 1.1, from = 6, mat = "glass", kind = "box" })
			end
		end,
		cues = {
			{ 0.3, "sound", "kilnjaw.open" }, { "hit", "stop", 0.05 }, { "hit", "sound", "kilnjaw.bite" }, { "hit", "flash", 0.16 }, { "hit", "shake", 0.75 },
			{ 1.35, "sound", "kilnjaw.bite" }, { 1.35, "shake", 0.4 }, { 1.5, "sound", "kilnjaw.crumble" },
		},
	},
	["kilnjaw.roar"] = {
		length = 3,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local base = aim(c)
			local since = t - c.hit
			local mouth = base * CFrame.new(0, 8.4, -4)
			if since < 0 then
				-- the fire is pulled in through every gap he has
				local pull = Ease.at(t, 0.3, 0.6) * (1 - Ease.at(since, -0.1, 0))
				local core = base * CFrame.new(0, 5, -2)
				for i = 1, if d.low then 6 else 14 do
					local age = (t * 1.7 + i * 0.137) % 1
					local lane = core * CFrame.Angles(0, i * 2.4, 0) * CFrame.Angles((Ease.rand(i) - 0.2) * 0.9, 0, 0)
					local far = 15 * (1 - age) ^ 1.5
					d:beam((lane * CFrame.new(0, 0, -far)).Position, (lane * CFrame.new(0, 0, -far - 3 * (1 - age))).Position, 0.26, if i % 3 == 0 then LIGHT else FIRE, pull * math.sin(age * math.pi))
				end
				d:light(core.Position, FIRE, 24, 1.8 * pull)
				return
			end
			local floor = base * CFrame.new(0, 0.12, 0)
			-- the shout itself: hard arcs, one behind the other
			for i = 0, if d.low then 3 else 6 do
				local age = (since - i * 0.12) / 0.4
				if age > 0 and age < 1 then
					local r = 5 + (a.range - 5) * Ease.outQuad(age)
					local fade = 1 - age * age
					d:ring(floor * CFrame.new(0, 1 + 0.6 * age, 0), r, 2.2 * fade + 0.3, if i % 2 == 0 then LIGHT else FIRE, 0.9 * fade, a.angle)
					d:ring(floor * CFrame.new(0, 5.5 + age, 0), r * 0.92, 1 * fade, if i % 2 == 0 then PALE else GLASS, 0.75 * fade, a.angle * 0.86)
				end
			end
			-- the flame follows his head from right to left
			local n = if d.low then 14 else 34
			for i = 1, n do
				local start = (i - 1) / n * 0.8
				local age = (since - start) / 0.46
				if age > 0 and age < 1 then
					local r1, r2 = Ease.rand(c.seed + i * 3), Ease.rand(c.seed + i * 5 + 1)
					local yaw = a.angle * (0.46 * (start / 0.4 - 1) + (r1 - 0.5) * 0.3)
					local far = a.range * (0.72 + 0.26 * r2) * Ease.outQuad(age)
					local at = mouth * CFrame.Angles(0, math.rad(yaw), 0) * CFrame.new(math.sin(age * 8 + i) * 1.2 * age, -5.6 * age + 2.4 * r2 * age, -far)
					local size = 1.4 + 3.4 * age
					if i % 4 == 0 then
						d:ball(at, Vector3.new(size * 0.9, size * 0.9, size * 1.9), heat(age), 0.8 * (1 - age * age))
					else
						d:cone(at * CFrame.new(0, 0, size) * CFrame.Angles(-math.pi / 2, 0, 0), size * 0.62, size * 3.2, heat(age * 0.75), 0.9 * (1 - age * age))
					end
				end
			end
			-- glass spat out with it
			d:sparks(mouth * CFrame.Angles(-math.pi / 2, 0, 0), since, { n = if d.low then 8 else 18, seed = c.seed, color = PALE, color2 = GLASS, speed = 56, spread = 0.42, gravity = 16, drag = 1.4, size = 0.8, long = 2.4, life = 1, mat = "glass", kind = "box" })
			d:disc(floor, a.range * Ease.outQuad(math.min(1, since / 0.3)), EMBER, 0.35 * (1 - Ease.at(since, 0.9, 1.6)), a.angle)
			d:light((mouth * CFrame.new(0, 0, -9)).Position, FIRE, 42, 2.8 * (1 - Ease.at(since, 0.7, 1)))
		end,
		cues = { { 0.4, "sound", "kilnjaw.inhale" }, { "hit", "sound", "kilnjaw.roar" }, { "hit", "flash", 0.18 }, { "hit", "shake", 0.8 }, { 1.7, "shake", 0.4 } },
	},
	["kilnjaw.shatter"] = {
		length = 4.6,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			c.begin = c.begin or c.root
			local floor = c.begin * CFrame.new(0, 0.12, 0)
			local since = t - c.hit
			local fists = floor * CFrame.new(0, 0, -8)
			-- both fists light up over his head
			local hot = Ease.at(t, 0.5, 0.95) * (1 - Ease.at(since, -0.02, 0.03))
			if hot > 0 then
				d:light((floor * CFrame.new(0, 14, 0)).Position, FIRE, 26, 2 * hot)
				d:ring(fists, 9 - 5 * hot, 0.5, FIRE, 0.8 * hot)
			end
			-- he beats the floor four times: a hard ring each time
			for i, at in { 0, 0.44, 0.82, 1.22 } do
				local age = since - at
				if age > 0 and age < 0.7 then
					local big = if i == 1 then 1 elseif i == 4 then 0.8 else 0.5
					local out = Ease.outCubic(math.min(1, age / 0.45))
					local fade = 1 - Ease.at(age, 0.1, 0.6)
					d:ring(fists * CFrame.new(0, 0.2, 0), 2 + 15 * big * out, 1.6 * fade * big + 0.2, PALE, fade)
					d:ring(fists, 1 + 11 * big * out, 3 * fade * big, FIRE, 0.8 * fade)
					d:sparks(fists, age, { n = if i == 1 then 16 else 7, seed = c.seed + i, color = LIGHT, color2 = FIRE, speed = 34 * big, spread = 0.55, gravity = 40, drag = 1, size = 0.7, long = 1.6, life = 0.8 })
				end
			end
			for i, spot in c.spots do
				local age = since - (i - 1) * a.gap
				local from = fists.Position
				if age > -0.3 and age < 0.5 then
					-- a crack runs out of his fists to the place that will break
					local run = Ease.at(age, -0.3, -0.02)
					local to = from:Lerp(Vector3.new(spot.X, from.Y, spot.Z), run)
					d:zap(from, to, 0.7 * (1 - Ease.at(age, 0.1, 0.5)), if age < 0 then LIGHT else FIRE, 1, c.seed + i * 11, 0.09)
				end
				if age > 0 and age < 1.3 then
					local ground = CFrame.new(spot + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, i * 1.3, 0)
					local up = Ease.back(math.min(1, age / 0.1))
					local left = 1 - Ease.at(age, 0.42, 0.56)
					if left > 0 then
						tooth(d, ground * CFrame.new(0, -0.5, 0) * CFrame.Angles(0.06, 0, 0.05), 2.1 * left, (10 + (i % 3)) * up * left, 1)
						for k = 1, if d.low then 2 else 4 do
							local lean = ground * CFrame.Angles(0, k * 1.57, 0) * CFrame.new(0, -0.4, -2.3) * CFrame.Angles(-0.5, 0, 0)
							d:cone(lean, 1.4 * left, (5.4 + 1.8 * (k % 2)) * up * left, if k % 2 == 0 then GLASS else PALE, 0.8, "glass")
						end
					end
					local fade = 1 - Ease.at(age, 0.08, 0.5)
					d:ring(ground * CFrame.new(0, 0.1, 0), a.radius * (0.3 + 0.7 * Ease.outCubic(math.min(1, age / 0.25))), 1.1 * fade, PALE, fade)
					d:disc(ground, a.radius * 0.9 * Ease.outCubic(math.min(1, age / 0.2)), if age < 0.5 then FIRE else DEEP, 0.55 * (1 - Ease.at(age, 0.4, 1.3)), 360)
					if age > 0.42 then
						-- it cannot hold that shape for long
						d:sparks(ground * CFrame.new(0, 3.6, 0), age - 0.42, { n = 9, seed = c.seed + i * 3, color = PALE, color2 = GLASS, speed = 21, spread = 0.9, gravity = 36, drag = 1, size = 0.85, long = 1.8, life = 0.85, from = 1.4, mat = "glass", kind = "box" })
					end
				end
			end
		end,
		cues = {
			{ 0.62, "sound", "kilnjaw.jump" }, { "hit", "stop", 0.08 }, { "hit", "impact", 0.06 }, { "hit", "sound", "kilnjaw.slam" }, { "hit", "flash", 0.24 }, { "hit", "shake", 1 },
			{ 1.54, "shake", 0.5 }, { 1.92, "shake", 0.5 }, { 2.32, "sound", "kilnjaw.slam" }, { 2.32, "shake", 0.7 }, { "each", "sound", "kilnjaw.spire" }, { "each", "shake", 0.2 },
		},
	},
}
