--!strict
-- Puff Cullet's three attacks: slow glass bubbles with fire inside, one long hot breath, and the clap that bursts his cheeks.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local PALE, GLASS, DEEP = Color3.fromHex("E8B48E"), Color3.fromHex("9A4038"), Color3.fromHex("4A1618")
local LIGHT, FIRE, EMBER = Color3.fromHex("FFC469"), Color3.fromHex("E8601F"), Color3.fromHex("8E2A12")
local DRIFT = 1.15

local function aim(c: any): CFrame
	if not c.begin then
		local from = c.root.Position
		local gap = Vector3.new(c.to.X - from.X, 0, c.to.Z - from.Z)
		c.begin = CFrame.lookAt(from, from + (if gap.Magnitude > 0.1 then gap else c.root.LookVector))
	end
	return c.begin
end

-- a blown bubble: thin skin, a flame inside, one bright spot
local function bubble(d: any, at: Vector3, size: number, t: number, alpha: number)
	d:ball(CFrame.new(at) * CFrame.Angles(0, t, 0), Vector3.new(size * (1 + 0.05 * math.sin(t * 9)), size * (1 - 0.05 * math.sin(t * 9)), size), GLASS, 0.5 * alpha, "glass")
	d:ball(at - Vector3.new(0, size * 0.12, 0), size * 0.42, FIRE, alpha)
	d:cone(CFrame.new(at - Vector3.new(0, size * 0.07, 0)), size * 0.195, size * (0.44 + 0.08 * math.sin(t * 17)), FIRE, alpha)
	d:ball(at - Vector3.new(0, size * 0.17, size * 0.1), size * 0.24, LIGHT, alpha)
	d:ball(at + Vector3.new(-0.3, 0.26, -0.24) * size, size * 0.11, PALE, 0.8 * alpha, "smooth")
end

return {
	["puffCullet.bubbles"] = {
		length = 4.5,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			for i, spot in c.spots do
				local since = t - (c.hit + (i - 1) * a.gap)
				if since < 0 and since > -DRIFT then
					-- leaves the pipe, sails up, thinks about it, drops
					local tip = (c.root * CFrame.new(0.4, 6.4, -7)).Position
					local x = 1 + since / DRIFT
					local rise = Ease.outCubic(math.min(1, x / 0.72))
					local drop = Ease.at(x, 0.76, 1)
					local flat = tip:Lerp(spot, Ease.smooth(math.min(1, x / 0.76)))
					local y = tip.Y + (spot.Y + 13 - tip.Y) * rise
					y += (spot.Y + 1.4 - y) * drop * drop
					local sway = (1 - drop) * 0.7
					bubble(d, Vector3.new(flat.X + math.sin(t * 3 + i) * sway, y, flat.Z + math.cos(t * 2.6 + i) * sway), 1.2 + 2.6 * Ease.outCubic(math.min(1, x / 0.3)), t + i, 1)
				elseif since >= 0 and since < 1.1 then
					local floor = CFrame.new(spot + Vector3.new(0, 0.1, 0))
					local out = Ease.outCubic(math.min(1, since / 0.3))
					local fade = 1 - Ease.at(since, 0.1, 0.6)
					local warm = 1 - Ease.at(since, 0.5, 1.1)
					d:disc(floor, a.radius * out * 0.86, DEEP, 0.75 * warm, 360)
					d:disc(floor * CFrame.new(0, 0.05, 0), a.radius * out * 0.6, FIRE, 0.8 * warm * warm, 360)
					d:ring(floor * CFrame.new(0, 0.08, 0), a.radius * (0.3 + 0.7 * out), 0.9 * fade, PALE, fade)
					for k = 0, if d.low then 3 else 6 do
						local lean = floor * CFrame.Angles(0, k * 0.9 + i, 0) * CFrame.Angles(-0.9, 0, 0)
						d:cone(lean * CFrame.new(0, 1 + 3 * out, 0), 0.42 * fade, 2.8 * fade + 0.05, if k % 2 == 0 then GLASS else LIGHT, fade)
					end
					d:sparks(floor * CFrame.new(0, 0.8, 0), since, { n = 8, seed = c.seed + i, color = PALE, color2 = GLASS, speed = 19, spread = 0.7, gravity = 34, drag = 1.2, size = 0.5, long = 1.8, life = 0.8, mat = "glass", kind = "box" })
				end
			end
		end,
		cues = { { 0.5, "sound", "puffCullet.blow" }, { "each", "sound", "puffCullet.burst" }, { "each", "shake", 0.18 } },
	},
	["puffCullet.breath"] = {
		length = 2.7,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local base = aim(c)
			local since = t - c.hit
			local mouth = base * CFrame.new(0, 4.2, -4)
			if since < 0 then
				-- the air of the whole room goes in
				local pull = Ease.at(t, 0.3, 0.6) * (1 - Ease.at(since, -0.12, 0))
				for i = 1, if d.low then 5 else 11 do
					local age = (t * 1.5 + i * 0.137) % 1
					local lane = mouth * CFrame.Angles((Ease.rand(i) - 0.5) * 1.1, (Ease.rand(i + 40) - 0.5) * 1.5, 0)
					local far = 17 * (1 - age) ^ 1.6
					d:beam((lane * CFrame.new(0, 0, -far)).Position, (lane * CFrame.new(0, 0, -far - 2.6 * (1 - age))).Position, 0.16, PALE, pull * math.sin(age * math.pi) * 0.8)
				end
				return
			end
			local on = 1 - Ease.at(since, 0.62, 0.85)
			local floor = base * CFrame.new(0, 0.12, 0)
			-- wave after wave of hot air
			for i = 0, if d.low then 2 else 4 do
				local age = (since - i * 0.13) / 0.42
				if age > 0 and age < 1 then
					local r = 4 + (a.range - 4) * Ease.outQuad(age)
					local fade = 1 - age * age
					d:ring(floor * CFrame.new(0, 1.2 + age, 0), r, 1.6 * fade + 0.3, if i % 2 == 0 then LIGHT else GLASS, 0.85 * fade, a.angle)
					d:ring(floor * CFrame.new(0, 3.4 + 1.2 * age, 0), r * 0.94, 0.7 * fade, PALE, 0.6 * fade, a.angle * 0.8)
				end
			end
			-- fire carried along by it, curling as it goes
			local n = if d.low then 12 else 28
			for i = 1, n do
				local age = (since - (i - 1) / n * 0.6) / 0.42
				if age > 0 and age < 1 then
					local r1, r2 = Ease.rand(c.seed + i * 3), Ease.rand(c.seed + i * 5 + 1)
					local lane = mouth * CFrame.Angles(0, math.rad((r1 - 0.5) * a.angle * 0.9), 0)
					local far = a.range * (0.7 + 0.3 * r2) * Ease.outQuad(age) - 1
					local curl = age * 9 + i
					local at = lane * CFrame.new(math.cos(curl) * 1.6 * age, -2 * age + math.sin(curl) * 1.6 * age, -far)
					local size = 0.8 + 2.6 * age
					local tint = if age < 0.4 then LIGHT:Lerp(FIRE, age / 0.4) else FIRE:Lerp(EMBER, (age - 0.4) / 0.6)
					if i % 3 == 0 then
						d:cone(at * CFrame.Angles(-math.pi / 2, 0, 0), size * 0.5, size * 2.6, tint, 0.85 * (1 - age * age))
					else
						d:ball(at, Vector3.new(size * 0.8, size * 0.8, size * 1.8), tint, 0.8 * (1 - age * age))
					end
				end
			end
			d:disc(floor, a.range * Ease.outQuad(math.min(1, since / 0.3)), EMBER, 0.3 * (1 - Ease.at(since, 0.7, 1.3)), a.angle)
			if on > 0 then
				local far = (mouth * CFrame.new(0, -0.8, -13)).Position
				d:path({ mouth.Position, mouth.Position:Lerp(far, 0.5), far }, 1.3 * on, 0.2 * on, PALE, 0.9, 0)
				d:light((mouth * CFrame.new(0, 0, -8)).Position, FIRE, 30, 2 * on)
			end
			d:sparks(mouth * CFrame.Angles(-math.pi / 2, 0, 0), since, { n = 14, seed = c.seed, color = LIGHT, color2 = GLASS, speed = 46, spread = 0.26, gravity = 8, drag = 1.5, size = 0.3, long = 2.6, life = 0.9 })
		end,
		cues = { { 0.36, "sound", "puffCullet.inhale" }, { "hit", "sound", "puffCullet.breath" }, { "hit", "flash", 0.14 }, { "hit", "shake", 0.5 } },
	},
	["puffCullet.pop"] = {
		length = 3.4,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			c.begin = c.begin or c.root
			local floor = c.begin * CFrame.new(0, 0.12, 0)
			-- his cheeks light him up from inside while he swells
			local swell = Ease.at(t, 0.25, c.hit - 0.1) * (1 - Ease.at(t, c.hit, c.hit + 0.05))
			if swell > 0 then
				d:ring(floor, 5 - 2 * swell, 0.4, FIRE, 0.7 * swell)
				d:light((c.begin * CFrame.new(0, 9, -1)).Position, LIGHT, 22, 1.6 * swell)
			end
			for i = 0, a.count - 1 do
				local since = t - c.hit - i * a.gap
				local r = a.speed * since
				if since > 0 and r < a.range + 3 then
					local fade = 1 - Ease.at(r, a.range * 0.55, a.range + 3)
					d:ring(floor * CFrame.new(0, 0.3, 0), r, 1.5 * fade + 0.2, PALE, fade)
					d:ring(floor, r - 1.4, 2.6 * fade, if i == 0 then FIRE else GLASS, 0.7 * fade)
					-- a crown of glass teeth runs with the wave
					local n = if d.low then 9 else 20
					for k = 1, n do
						local turn = floor * CFrame.Angles(0, k / n * 2 * math.pi + i * 0.15, 0) * CFrame.new(0, 0, -r)
						local h = (2 + 1.6 * ((k * 7) % 3) / 2) * fade
						d:cone(turn * CFrame.Angles(-0.5, 0, 0), 0.55 * fade, h, if k % 2 == 0 then GLASS else LIGHT, 0.9 * fade, if k % 2 == 0 then "glass" else nil)
					end
				end
				if since > 0 and since < 1 then
					local gone = 1 - Ease.at(since, 0.04, 0.4)
					if i == 0 then
						-- the clap: both cheeks burst at once
						local head = c.begin * CFrame.new(0, 9.2, -1.2)
						for side = -1, 1, 2 do
							local at = head * CFrame.new(side * 2.8, 0, 0)
							d:ball(at.Position, 1.5 + 7 * Ease.outCubic(math.min(1, since / 0.16)), LIGHT, 0.65 * (1 - Ease.at(since, 0.02, 0.2)))
							for k = 0, if d.low then 2 else 5 do
								local out = at * CFrame.Angles(k * 1.05, 0, side * -1.57) * CFrame.Angles(0.8, 0, 0)
								d:cone(out * CFrame.new(0, 1.5 + 6 * Ease.outCubic(math.min(1, since / 0.3)), 0), 0.6 * gone, 3.6 * gone + 0.05, if k % 2 == 0 then GLASS else FIRE, gone)
							end
							d:sparks(at * CFrame.Angles(0, 0, side * -1.57), since, { n = 11, seed = c.seed + side, color = PALE, color2 = GLASS, speed = 30, spread = 0.7, gravity = 30, drag = 1.3, size = 0.55, long = 1.9, life = 1, mat = "glass", kind = "box" })
						end
						d:light(head.Position, LIGHT, 40, 3 * gone)
					else
						-- the landing: dust, and a dent in the floor
						for k = 1, if d.low then 4 else 9 do
							local y = Ease.outCubic(since)
							d:ball((floor * CFrame.Angles(0, k * 0.7, 0) * CFrame.new(0, 0.6 + y, -3 - 4 * y)).Position, 1.8 + 1.6 * y, EMBER:Lerp(PALE, 0.45), 0.5 * (1 - since), "smooth")
						end
						d:sparks(floor, since, { n = 10, seed = c.seed + 5, color = LIGHT, color2 = FIRE, speed = 20, spread = 0.6, gravity = 30, drag = 1.4, size = 0.4, life = 0.8 })
					end
				end
			end
		end,
		cues = {
			{ 0.24, "sound", "puffCullet.inhale" }, { "hit", "stop", 0.07 }, { "hit", "impact", 0.06 }, { "hit", "sound", "puffCullet.pop" }, { "hit", "flash", 0.22 }, { "hit", "shake", 0.8 },
			{ 1.8, "sound", "puffCullet.land" }, { 1.8, "shake", 0.6 },
		},
	},
}
