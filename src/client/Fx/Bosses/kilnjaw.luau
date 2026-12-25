--!strict
-- Old Kilnjaw's attacks: a river of molten glass, a floor that bites, a furnace roar, fists that make the ground grow teeth,
-- and the door of the kiln itself, thrown open.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blaze = require(script.Parent.Parts.blaze)
local Blow = require(script.Parent.Parts.blow)
local Fire = Kit.Blaze
local S = require(script.Parent.Parent.Common.Shapes)
local Ease = Kit.Ease

local PALE, GLASS = Color3.fromHex("E8B48E"), Color3.fromHex("9A4038")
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

local FLAME = { FIRE, LIGHT }
local SLAG = Color3.fromHex("473A3E")
local BEAT = 0.3 -- a fist lands so long before the glass breaks out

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
				d:disc(CFrame.new(low), 4.4 * on, FIRE, 0.9 * on)
				d:disc(CFrame.new(low + Vector3.new(0, 0.2, 0)), 2.6 * on, LIGHT, 0.9 * on)
				d:sparks(CFrame.new(low), (t * 2.2) % 1, { n = 8, seed = c.seed + 2, color = LIGHT, color2 = FIRE, speed = 17, spread = 0.6, gravity = 36, drag = 0.5, size = 0.55, life = 0.7, kind = "ball" })
				d:light(low, FIRE, 34, 2.4 * on)
			end
			-- the river: a dark bank, hot glass inside it, a bright thread in the middle. It cools from the far end to the mouth
			local n = if d.low then 6 else 11
			local step = (a.range - 9) / n
			for i = 1, n do
				local far = 8 + step * (i - 0.5)
				if front > far - step / 2 then
					local age = since - 0.26 * far / a.range
					local cool = math.clamp((age - 0.35 - 0.3 * (1 - i / n)) / 1, 0, 1)
					local wide = a.radius * (1.72 + 0.3 * math.sin(i * 2.3)) * Ease.back(math.min(1, age / 0.16)) * (1 - 0.5 * gone)
					local at = base * CFrame.new(math.sin(i * 1.9) * 0.7, -0.1 - 0.7 * gone, -far) * CFrame.Angles(0, 0.2 * math.cos(i * 1.9), 0)
					d:box(at, Vector3.new(wide, 0.5, step * 1.2), CRUST, 1 - gone, "smooth")
					d:box(at * CFrame.new(0, 0.14, 0), Vector3.new(wide * 0.76, 0.5, step * 1.12), heat(0.42 + 0.58 * cool), 1 - gone, if cool < 0.6 then "neon" else "smooth")
					d:box(at * CFrame.new(0.3 * math.sin(i), 0.26, 0), Vector3.new(wide * (0.32 + 0.1 * math.sin(t * 9 - i * 1.3)) * (1 - cool), 0.5, step * 1.08), heat(0.1 + 0.6 * cool), 1 - gone)
					-- plates of black glass swim on it, and close it in the end
					for k = -1, if d.low then -1 else 1, 2 do
						local swim = (t * 0.7 + i * 0.37 + k * 0.2) % 1 - 0.5
						d:box(at * CFrame.new(k * wide * (0.3 - 0.08 * cool), 0.48, swim * step * (1 - cool)) * CFrame.Angles(0.12 * math.sin(t * 5 + i), i * 0.8 + k, k * -0.12), Vector3.new(wide * (0.2 + 0.24 * cool), 0.3, step * (0.36 + 0.4 * cool)), CRUST, 1 - gone, "smooth")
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
				for k = -1, 1 do
					S.tongue(d, { color = { deep = EMBER, main = FIRE, light = LIGHT }, root = c.root }, head * CFrame.new(k * a.radius * 0.55, -0.8, math.abs(k) * 2) * CFrame.Angles(-0.9, k * -0.3, 0), 4, 7 - math.abs(k) * 1.6, 1)
				end
				d:sparks(head * CFrame.Angles(-1, 0, 0), since, { n = 10, seed = c.seed + 7, color = LIGHT, color2 = FIRE, speed = 26, spread = 0.5, gravity = 30, size = 0.6, life = 0.6, kind = "ball" })
			end
		end,
		cues = { { "hit", "sound", "kilnjaw.gargle", after = -0.86 }, { "hit", "sound", "kilnjaw.river" }, { "hit", "flash", 0.12 }, { "hit", "shake", 0.6 }, { "hit", "sound", "kilnjaw.shut", after = 0.82 }, { "hit", "shake", 0.25, after = 0.82 } },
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
				Fire.char(d, mid.Position, a.radius * rise, rise * left, c.seed, true)
				Fire.fire(d, mid.Position, t, { on = rise * left, high = 4, wide = a.radius * 0.7, seed = c.seed, smoke = 0.4, embers = 1, body = 0.6 })
				d:light(mid.Position + Vector3.new(0, 4, 0), FIRE, 26, 1.2 * rise * left)
			end
			if since > 0 and since < 0.7 then
				-- the bite: fire is squeezed out between the teeth on all sides
				local out = Ease.outCubic(math.min(1, since / 0.3))
				local fade = 1 - Ease.at(since, 0.05, 0.5)
				Fire.blast(d, mid * Vector3.new(0, 3, 0), since, 15)
				Blow.land(d, mid.Position, since, 13, "fire", c.seed)
				Fire.front(d, mid.Position, t, a.radius * (0.8 + 0.9 * out), 7 * fade, fade, Fire.fireTone)
				Blow.hoop(d, mid * CFrame.new(0, 3.4, 0), a.radius * (0.8 + 0.9 * out), 3 * fade, FLAME, fade, "soft")
				d:sparks(mid * CFrame.new(0, 3.4, 0), since, { n = 16, seed = c.seed, color = LIGHT, color2 = FIRE, speed = 40, spread = 1, gravity = 26, drag = 1.6, size = 0.42, long = 3, life = 0.7 })
			end
			-- what is left of the teeth rains down
			if since > 0.3 then
				d:sparks(mid * CFrame.new(0, 4, 0), since - 0.3, { n = 20, seed = c.seed + 4, color = PALE, color2 = GLASS, speed = 22, spread = 0.9, gravity = 38, drag = 1, size = 0.8, long = 1.7, life = 1.1, from = 6, mat = "glass", kind = "box" })
			end
		end,
		cues = {
			{ "hit", "sound", "kilnjaw.open", after = -0.9 }, { "hit", "sound", "kilnjaw.jump", after = -0.5 }, { "hit", "stop", 0.07 }, { "hit", "impact", 0.06 }, { "hit", "sound", "kilnjaw.bite" }, { "hit", "sound", "any.slam" }, { "hit", "flash", 0.16 }, { "hit", "shake", 0.85 },
			{ "hit", "sound", "kilnjaw.bite", after = 0.15 }, { "hit", "shake", 0.4, after = 0.15 }, { "hit", "sound", "kilnjaw.crumble", after = 0.3 },
		},
	},
	["kilnjaw.roar"] = {
		length = 3,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local base = aim(c)
			local since = t - c.hit
			local mouth = base.Rotation + c.socket("Mouth").Position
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
			-- the shout itself: the air shakes, one ring behind the other
			for i = 0, if d.low then 1 else 2 do
				local age = (since - i * 0.16) / 0.4
				if age > 0 and age < 1 then
					d:ring(floor * CFrame.new(0, 0.3, 0), 5 + (a.range - 5) * Ease.outQuad(age), 0.7 * (1 - age) + 0.1, LIGHT, 0.6 * (1 - age), a.angle)
				end
			end
			-- fire pours out of his mouth, from his right side to his left one, and the floor burns where it goes
			local turn = math.rad(a.angle * 0.44 * (2 * math.clamp(since / 0.8, 0, 1) - 1))
			local aimed = floor * CFrame.Angles(0, turn, 0)
			Blaze.jet(d, mouth.Position, (aimed * CFrame.new(0, 0.6, -21)).Position, 6.4, t, Ease.at(since, 0, 0.06) * (1 - Ease.at(since, 0.8, 1)))
			Blaze.wave(d, floor, since, t, { range = a.range, angle = a.angle, tall = 12, sweep = 0.72, time = 0.55, lanes = 15, seed = c.seed })
			-- glass spat out with it
			d:sparks(mouth * CFrame.Angles(-math.pi / 2, 0, 0), since, { n = if d.low then 8 else 18, seed = c.seed, color = PALE, color2 = GLASS, speed = 56, spread = 0.42, gravity = 16, drag = 1.4, size = 0.8, long = 2.4, life = 1, mat = "glass", kind = "box" })
			d:disc(floor, a.range * Ease.outQuad(math.min(1, since / 0.3)), EMBER, 0.35 * (1 - Ease.at(since, 0.9, 1.6)), a.angle)
			d:light((mouth * CFrame.new(0, 0, -9)).Position, FIRE, 42, 2.8 * (1 - Ease.at(since, 0.7, 1)))
		end,
		cues = { { "hit", "sound", "kilnjaw.inhale", after = -0.9 }, { "hit", "sound", "kilnjaw.roar" }, { "hit", "flash", 0.18 }, { "hit", "shake", 0.8 }, { "hit", "shake", 0.4, after = 0.4 } },
	},
	-- his fists beat the floor in turn. Every beat sends a crack to where the player stands, and there the glass breaks out
	["kilnjaw.shatter"] = {
		length = 2.8,
		draw = function(d: any, t: number, c: any)
			local a, i, spot = c.attack, c.n or 1, c.to
			c.begin = c.begin or c.root
			local since = t - c.hit
			local beat = since + BEAT
			local both = i == 1 or i == a.hunt
			local big = if both then 1 else 0.55
			local fist = c.begin * CFrame.new(if both then 0 elseif i % 2 == 0 then 3.6 else -3.6, 0.12, -8)
			local hot = Ease.at(beat, -0.5, -0.1) * (1 - Ease.at(beat, -0.02, 0.03))
			if hot > 0 then
				d:light((fist * CFrame.new(0, 13, 4)).Position, FIRE, 26, 2 * hot * big)
			end
			if beat > 0 and beat < 0.7 then
				local out = Ease.outCubic(math.min(1, beat / 0.45))
				Blow.land(d, fist.Position, beat, 14 * big, "fire", c.seed + i)
				Fire.blast(d, fist.Position, beat, 13 * big)
				Blow.swell(d, fist, 2 + 15 * big * out, 5 * big, "stone", 1 - Ease.at(beat, 0.1, 0.6), c.seed + i)
				d:sparks(fist, beat, { n = if both then 14 else 6, seed = c.seed + i, color = LIGHT, color2 = FIRE, speed = 34 * big, spread = 0.55, gravity = 40, drag = 1, size = 0.7, long = 1.6, life = 0.8 })
			end
			if both then
				Blow.crater(d, fist.Position, beat, 6.5, 0.9, "fire", c.seed + i)
			end
			if beat > 0 and since < 0.5 then
				-- the crack races over the floor
				local run = Ease.at(beat, 0, BEAT - 0.02)
				local from = fist.Position
				local to = from:Lerp(Vector3.new(spot.X, from.Y, spot.Z), run)
				local thin = 1 - Ease.at(since, 0.1, 0.5)
				d:zap(from, to, 1.3 * thin, CRUST, 1, c.seed + i * 11, 0.09)
				d:zap(from + Vector3.new(0, 0.3, 0), to + Vector3.new(0, 0.3, 0), 0.6 * thin, if since < 0 then LIGHT else FIRE, 1, c.seed + i * 11, 0.09)
				if since < 0 then
					Fire.tongue(d, to, Vector3.yAxis, 4.4, 0.35 + 0.3 * run, t, c.seed + i, Fire.fireTone, true)
				end
			end
			if since > 0 and since < 1.3 then
				local ground = CFrame.new(spot + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, i * 1.3, 0)
				local up = Ease.back(math.min(1, since / 0.1))
				local left = 1 - Ease.at(since, 0.42, 0.56)
				local tall = if i == a.hunt then 1.4 else 1
				if left > 0 then
					tooth(d, ground * CFrame.new(0, -0.5, 0) * CFrame.Angles(0.06, 0, 0.05), 2.1 * left * tall, (10 + i % 3) * up * left * tall, 1)
					for k = 1, if d.low then 2 else 4 do
						local lean = ground * CFrame.Angles(0, k * 1.57, 0) * CFrame.new(0, -0.4, -2.3) * CFrame.Angles(-0.5, 0, 0)
						d:cone(lean, 1.4 * left * tall, (5.4 + 1.8 * (k % 2)) * up * left * tall, if k % 2 == 0 then GLASS else PALE, 0.8, "glass")
					end
				end
				local fade = 1 - Ease.at(since, 0.08, 0.5)
				Blow.land(d, spot, since, 6 * tall, "fire", c.seed + i)
				Fire.blast(d, spot, since, 5 * tall)
				Fire.char(d, spot, a.radius * 0.9 * Ease.outCubic(math.min(1, since / 0.2)), 1 - Ease.at(since, 0.6, 1.3), c.seed + i, true)
				Blow.hoop(d, ground * CFrame.new(0, 0.5, 0), a.radius * (0.3 + 0.7 * Ease.outCubic(math.min(1, since / 0.25))), 1.4 * fade, FLAME, fade, "soft")
				if since > 0.42 then
					-- it cannot hold that shape for long
					d:sparks(ground * CFrame.new(0, 3.6, 0), since - 0.42, { n = 9, seed = c.seed + i * 3, color = PALE, color2 = GLASS, speed = 21, spread = 0.9, gravity = 36, drag = 1, size = 0.85, long = 1.8, life = 0.85, from = 1.4, mat = "glass", kind = "box" })
				end
			end
		end,
		cues = { { "hit", "sound", "any.slam", after = -BEAT }, { "hit", "shake", 0.45, after = -BEAT }, { "hit", "sound", "kilnjaw.spire" }, { "hit", "shake", 0.25 } },
	},
	-- the whole floor is a kiln, and he throws its door open: the stone cracks, boils, and goes up. Three cold stones hold
	["kilnjaw.open"] = {
		length = 5,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local since = t - c.hit
			local x = math.min(1, t / c.hit)
			local floor = CFrame.new(c.centre + Vector3.new(0, 0.12, 0))
			local spots = c.spots or {}
			if not c.boil then
				-- places that boil: anywhere but near a cold stone
				c.boil = {}
				for i = 1, 30 do
					local turn, far = i * 2.4 + c.seed, c.arena * math.sqrt((i - 0.5) / 30) * 0.94
					local at = floor * Vector3.new(math.cos(turn) * far, 0, math.sin(turn) * far)
					local free = true
					for _, spot in spots do
						free = free and (Vector3.new(spot.X, at.Y, spot.Z) - at).Magnitude > a.radius + 3
					end
					if free then
						table.insert(c.boil, at)
					end
				end
			end
			local gone = Ease.at(since, 0.7, 1.9)
			Fire.veins(d, floor * CFrame.Angles(0, c.seed, 0), c.arena, 1.05 * Ease.outQuad(x), { arms = 9, steps = 5, seed = 4, wide = 0.013 * (1 + 0.6 * x), heat = 0.25 + 0.75 * x - 0.6 * gone, alpha = 1 - gone, t = t, tone = Fire.fireTone, fire = 0.7 * x * (1 - Ease.at(since, 0.2, 0.7)), bare = true })
			for i, spot in spots do
				-- the cold stones: a low wall of slag round each of them, and it holds
				local up = Ease.back(Ease.at(t, 0.25 + 0.1 * i, 0.6 + 0.1 * i)) * (1 - Ease.at(since, 1.2, 1.8))
				local n = if d.low then 6 else 11
				for k = 1, if up > 0.03 then n else 0 do
					local tall = 1.5 + 1.2 * Ease.rand(k + i * 7)
					local way = CFrame.new(spot) * CFrame.Angles(0, k / n * 2 * math.pi, 0) * CFrame.new(0, tall * (up - 0.55), -a.radius - 0.5)
					d:box(way * CFrame.Angles(0.24, 0, 0.12 * math.sin(k * 3)), Vector3.new(a.radius * 5 / n, tall, 1), if k % 2 == 0 then CRUST else SLAG, 1, "slate")
				end
			end
			if since < 0 then
				-- blisters of hot glass swell and burst, more and more of them
				for i, at in c.boil do
					local own = (t * (0.8 + 0.5 * Ease.rand(i)) + Ease.rand(i * 3)) % 1
					if i / #c.boil < x * 1.2 and (not d.low or i % 3 == 0) then
						local size = 4.6 * math.sqrt(own) * (0.5 + 0.5 * x)
						if own < 0.86 then
							d:ball(at, Vector3.new(size, size * 0.8, size), heat(0.62 - 0.4 * x), 1)
						else
							d:ring(CFrame.new(at + Vector3.new(0, 0.5, 0)), size * (0.5 + 2 * (own - 0.86)), 0.5, LIGHT, 1 - (own - 0.86) * 7)
						end
						if i % 4 == 0 then
							d:emit("embers", CFrame.new(at), Vector3.new(6, 2, 6), 1.2, 1.4 * x)
						end
					end
				end
				-- and all the heat goes into him first
				local core = c.root * CFrame.new(0, 7, -2)
				for i = 1, if d.low then 5 else 12 do
					local age = (t * (1 + x) + i * 0.137) % 1
					local lane = core * CFrame.Angles(0, i * 2.4, 0) * CFrame.Angles(-0.35 * Ease.rand(i), 0, 0)
					local far = 24 * (1 - age) ^ 1.5
					d:beam((lane * CFrame.new(0, 0, -far)).Position, (lane * CFrame.new(0, 0, -far - 4 * (1 - age))).Position, 0.34, if i % 3 == 0 then LIGHT else FIRE, x * math.sin(age * math.pi))
				end
				d:light(core.Position, FIRE, 24 + 22 * x, 2.6 * x)
				return
			end
			-- it all goes up at once, from him to the wall
			local out = Ease.outQuad(math.min(1, since / 0.45))
			local fade = 1 - Ease.at(since, 0.3, 0.75)
			local foot = c.root.Position
			Fire.front(d, foot, t, 4 + c.arena * 1.1 * out, 11 * fade, fade, Fire.fireTone)
			Blow.swell(d, CFrame.new(foot + Vector3.new(0, 0.12, 0)), 6 + c.arena * 1.1 * out, 7, "fire", fade, c.seed)
			Blow.land(d, foot, since, 26, "fire", c.seed)
			Fire.blast(d, foot + Vector3.new(0, 6, 0), since, 20)
			for i, at in c.boil do
				local late = since - 0.4 * (at - foot).Magnitude / c.arena
				if i % 4 == 1 and i < (if d.low then 9 else 26) then
					Fire.column(d, at, late, late / 0.95, 4.4, 24, c.seed + i, false, Fire.fireTone)
				elseif i % 2 == 0 and not d.low then
					Blow.land(d, at, late, 9, "fire", c.seed + i)
				end
			end
			for i, spot in spots do
				-- the fire breaks on the cold stones and flies up around them
				local late = since - 0.1
				Blow.teeth(d, CFrame.new(spot + Vector3.new(0, 1, 0)) * CFrame.Angles(0, i, 0), a.radius + 1.6, 14, 8 * fade * math.min(1, late * 8), 0.3, 2.4, FLAME, if late > 0 then fade else 0, c.seed + i)
			end
			d:light(foot + Vector3.new(0, 9, 0), LIGHT, 60, 3.4 * fade)
		end,
		cues = {
			{ "hit", "sound", "kilnjaw.gargle", after = -2.3 }, { "hit", "sound", "kilnjaw.inhale", after = -1.5 }, { "hit", "sound", "kilnjaw.gargle", after = -0.8 }, { "hit", "shake", 0.15, after = -1.7 }, { "hit", "shake", 0.25, after = -1.1 }, { "hit", "shake", 0.35, after = -0.5 },
			{ "hit", "sound", "kilnjaw.roar" }, { "hit", "sound", "any.slam" }, { "hit", "sound", "any.boom.big" }, { "hit", "stop", 0.09 }, { "hit", "impact", 0.06 }, { "hit", "flash", 0.22 }, { "hit", "shake", 1 }, { "hit", "sound", "kilnjaw.crumble", after = 1.2 },
		},
	},
}
