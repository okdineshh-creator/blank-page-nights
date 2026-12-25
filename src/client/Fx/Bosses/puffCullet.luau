--!strict
-- Puff Cullet's attacks: slow glass bubbles with fire inside, one long hot breath, the clap that bursts his cheeks, and the
-- day he takes in so much air that he flies.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blaze = require(script.Parent.Parts.blaze)
local Blow = require(script.Parent.Parts.blow)
local Fire = Kit.Blaze
local Ease = Kit.Ease

local PALE, GLASS = Color3.fromHex("E8B48E"), Color3.fromHex("9A4038")
local LIGHT, FIRE, EMBER = Color3.fromHex("FFC469"), Color3.fromHex("E8601F"), Color3.fromHex("8E2A12")
local DRIFT = 0.95 -- how long a bubble is in the air
local FLAME, SPIT = { FIRE, LIGHT }, { 1, 0.9, 0.2 }
local MOLTEN = { { Color3.fromHex("4A1618"), GLASS, FIRE }, { FIRE, LIGHT, Color3.fromHex("FFF0C8") } } -- a splinter of hot glass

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
	-- one bubble for every mark. It leaves the pipe, sails up, thinks about it and drops; the last one is as big as a cart
	["puffCullet.bubbles"] = {
		length = 2.5,
		draw = function(d: any, t: number, c: any)
			local a, i, spot = c.attack, c.n or 1, c.to
			local since = t - c.hit
			local big = if i == a.hunt then 1.5 else 1
			local drift = math.min(DRIFT, c.hit)
			if since < 0 and since > -drift then
				c.tip = c.tip or c.socket("Mouth").Position + c.root.LookVector * 2
				local x = 1 + since / drift
				local rise, drop = Ease.outCubic(math.min(1, x / 0.7)), Ease.at(x, 0.72, 1)
				local flat = c.tip:Lerp(spot, Ease.smooth(math.min(1, x / 0.72)))
				local y = c.tip.Y + (spot.Y + 13 - c.tip.Y) * rise
				y += (spot.Y + 1.4 - y) * drop * drop
				local sway = (1 - drop) * 0.7
				bubble(d, Vector3.new(flat.X + math.sin(t * 3 + i) * sway, y, flat.Z + math.cos(t * 2.6 + i) * sway), (1.2 + 2.6 * Ease.outCubic(math.min(1, x / 0.3))) * big, t + i, 1)
			elseif since >= 0 and since < 1.1 then
				local floor = CFrame.new(spot + Vector3.new(0, 0.1, 0))
				local out = Ease.outCubic(math.min(1, since / 0.3))
				local fade = 1 - Ease.at(since, 0.1, 0.6)
				local warm = 1 - Ease.at(since, 0.5, 1.1)
				-- it bursts: fire rolls out, splinters stand in the floor, the stone stays hot
				Fire.blast(d, spot, since, 6.5 * big)
				Blow.land(d, spot, since, 5.5 * big, "fire", c.seed + i)
				Fire.char(d, spot, a.radius * out * 0.8, 0.9 * warm, i + c.seed, true)
				Blow.hoop(d, floor * CFrame.new(0, 0.6, 0), a.radius * (0.3 + 0.7 * out), 1.6 * fade, FLAME, fade, "soft")
				for k = 1, if d.low then 2 else 4 do
					local way = floor * CFrame.Angles(0, k * 1.57 + i, 0)
					Blow.shards(d, (way * CFrame.new(0, -0.2, -1.2)).Position, way.LookVector, (3 + k % 2) * big, Ease.back(Ease.at(since, 0, 0.12)) * (1 - Ease.at(since, 0.6, 0.9)), MOLTEN, 0.96, k + i, 2)
				end
				d:sparks(floor * CFrame.new(0, 0.8, 0), since, { n = 8, seed = c.seed + i, color = PALE, color2 = GLASS, speed = 19, spread = 0.7, gravity = 34, drag = 1.2, size = 0.5, long = 1.8, life = 0.8, mat = "glass", kind = "box" })
			end
		end,
		cues = { { "hit", "sound", "puffCullet.blow", after = -0.9 }, { "hit", "sound", "puffCullet.burst" }, { "hit", "shake", 0.2 } },
	},
	["puffCullet.breath"] = {
		length = 2.7,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local base = aim(c)
			local since = t - c.hit
			local mouth = base.Rotation + c.socket("Mouth").Position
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
			-- the fire itself: a stream out of the pipe, and a wave of flames over the floor
			Blaze.jet(d, mouth.Position, (floor * CFrame.new(0, 0.8, -a.range * 0.66)).Position, 4.4, t, Ease.at(since, 0, 0.06) * on)
			Blaze.wave(d, floor, since, t, { range = a.range, angle = a.angle, tall = 9, sweep = 0, time = 0.6, lanes = 9, seed = c.seed })
			d:disc(floor, a.range * Ease.outQuad(math.min(1, since / 0.3)), EMBER, 0.3 * (1 - Ease.at(since, 0.7, 1.3)), a.angle)
			if on > 0 then
				local far = (mouth * CFrame.new(0, -0.8, -13)).Position
				d:path({ mouth.Position, mouth.Position:Lerp(far, 0.5), far }, 1.3 * on, 0.2 * on, PALE, 0.9, 0)
				d:light((mouth * CFrame.new(0, 0, -8)).Position, FIRE, 30, 2 * on)
			end
			d:sparks(mouth * CFrame.Angles(-math.pi / 2, 0, 0), since, { n = 14, seed = c.seed, color = LIGHT, color2 = GLASS, speed = 46, spread = 0.26, gravity = 8, drag = 1.5, size = 0.3, long = 2.6, life = 0.9 })
		end,
		cues = { { "hit", "sound", "puffCullet.inhale", after = -0.84 }, { "hit", "sound", "puffCullet.breath" }, { "hit", "flash", 0.14 }, { "hit", "shake", 0.5 } },
	},
	-- he claps his own cheeks, is blown over backwards, and comes down twice. Every blow sends out a ring of fire with one way through
	["puffCullet.pop"] = {
		length = 5,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local rings = Blow.rings(c)
			c.begin = c.begin or c.root
			-- his cheeks light him up from inside while he swells
			local swell = Ease.at(t, 0.25, c.hit - 0.1) * (1 - Ease.at(t, c.hit, c.hit + 0.05))
			if swell > 0 then
				d:ring(c.begin * CFrame.new(0, 0.12, 0), 5 - 2 * swell, 0.4, FIRE, 0.7 * swell)
				d:light((c.begin * CFrame.new(0, 9, -1)).Position, LIGHT, 22, 1.6 * swell)
			end
			for i, at in rings do
				local since = t - c.hit - (i - 1) * a.gap
				local r = a.speed * since
				local floor = at * CFrame.new(0, 0.12, 0)
				if since > 0 and r < a.range + 3 then
					local fade = 1 - Ease.at(r, a.range * 0.55, a.range + 3)
					Blaze.ring(d, floor, t, r, 5.4 * fade, fade, a.angle)
					Blow.swell(d, floor, r + 1, 2.6, "fire", fade, i, a.angle)
					-- a crown of glass splinters runs in it
					local n = if d.low then 6 else 11
					for k = 1, n do
						local way = floor * CFrame.Angles(0, math.rad(a.angle / 2 + (k - 0.5) / n * (360 - a.angle)), 0)
						Blow.shards(d, (way * CFrame.new(0, -0.2, -r)).Position, way.LookVector, 3.4 + (k * 7 % 3), fade, MOLTEN, 0.96, k + i * 5, 2)
					end
				end
				if since > 0 and since < 1 then
					local gone = 1 - Ease.at(since, 0.04, 0.4)
					if i == 1 then
						Blow.land(d, at.Position, since, 11, "fire", c.seed)
						-- the clap: both cheeks burst at once
						local head = c.begin * CFrame.new(0, 11, -1.2)
						for side = -1, 1, 2 do
							local cheek = head * CFrame.new(side * 2.8, 0, 0)
							Fire.blast(d, cheek.Position, since, 9)
							for k = 0, if d.low then 2 else 5 do
								-- tongues of fire and molten glass shoot out of him on both sides
								local out = cheek * CFrame.Angles(k * 1.05, 0, side * -1.57) * CFrame.Angles(0.8, 0, 0)
								local far = (out * CFrame.new(0, 3 + 9 * Ease.outCubic(math.min(1, since / 0.3)), 0)).Position
								local near = cheek.Position:Lerp(far, Ease.at(since, 0.1, 0.4))
								d:lick(near, near:Lerp(far, 0.33), near:Lerp(far, 0.66) + Vector3.new(0, 1, 0), far, 2.4 * gone, 0.2, FLAME, SPIT, gone, "soft")
							end
							d:sparks(cheek * CFrame.Angles(0, 0, side * -1.57), since, { n = 11, seed = c.seed + side, color = PALE, color2 = GLASS, speed = 30, spread = 0.7, gravity = 30, drag = 1.3, size = 0.55, long = 1.9, life = 1, mat = "glass", kind = "box" })
						end
						d:light(head.Position, LIGHT, 40, 3 * gone)
					else
						-- he comes down on the seat of his trousers: dust, and a dent in the floor
						Blow.land(d, at.Position, since, 11, "stone", c.seed + i)
						Blow.crater(d, at.Position, since, 5 + i, 0.9, "fire", c.seed + i)
						d:sparks(floor, since, { n = 10, seed = c.seed + 5 * i, color = LIGHT, color2 = FIRE, speed = 20, spread = 0.6, gravity = 30, drag = 1.4, size = 0.4, life = 0.8 })
					end
				end
			end
		end,
		cues = {
			{ "hit", "sound", "puffCullet.inhale", after = -0.86 }, { "hit", "stop", 0.07 }, { "hit", "impact", 0.06 }, { "hit", "sound", "puffCullet.pop" }, { "hit", "flash", 0.2 }, { "hit", "shake", 0.8 },
			{ "each", "sound", "puffCullet.land" }, { "each", "shake", 0.5 },
		},
	},
	-- all the air of the room goes into him, he sails over like a ball of glass, and where he lands he bursts
	["puffCullet.puff"] = {
		length = 3.2,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local at = CFrame.new(c.to) * c.root.Rotation
			local since = t - c.hit
			if since < 0 then
				local mouth = c.socket("Mouth").Position
				local pull = Ease.at(since, -c.hit + 0.15, -c.hit + 0.4) * (1 - Ease.at(since, -0.62, -0.5))
				for i = 1, if d.low then 6 else 14 do
					local age = (t * 1.7 + i * 0.137) % 1
					local lane = CFrame.new(mouth) * CFrame.Angles(0, i * 2.4, 0) * CFrame.Angles((Ease.rand(i) - 0.3) * 1.1, 0, 0)
					local far = 15 * (1 - age) ^ 1.6
					d:beam((lane * CFrame.new(0, 0, -far)).Position, (lane * CFrame.new(0, 0, -far - 3 * (1 - age))).Position, 0.18, PALE, pull * math.sin(age * math.pi) * 0.8)
				end
				-- the fire inside him shines on the place where he will come down, and it grows
				local near = Ease.at(since, -0.9, 0)
				Fire.char(d, c.to, a.radius * 0.85 * near, 0.8 * near, c.seed, true)
				d:light(c.to + Vector3.new(0, 7, 0), LIGHT, 26, 1.8 * near)
				return
			end
			local out = Ease.outCubic(math.min(1, since / 0.3))
			local gone = 1 - Ease.at(since, 0.25, 0.85)
			local floor = at * CFrame.new(0, 0.12, 0)
			Fire.blast(d, c.to + Vector3.new(0, 1.5, 0), since, 13)
			Blow.land(d, c.to, since, 14, "fire", c.seed)
			Blow.crater(d, c.to, since, 8.5, 1.6, "fire", c.seed)
			if gone <= 0 then
				return
			end
			Blow.swell(d, floor, a.radius * (0.35 + 0.9 * out), 5.4, "fire", gone, c.seed)
			-- the ball of glass he was: it opens like a flower and stands in the floor in long red splinters
			local n = if d.low then 7 else 13
			for k = 1, n do
				local way = floor * CFrame.Angles(0, k / n * 2 * math.pi + c.seed, 0)
				Blow.shards(d, (way * CFrame.new(0, -0.3, -a.radius * (0.3 + 0.34 * out * (0.7 + 0.5 * Ease.rand(k))))).Position, way.LookVector, 5.4 + 2.4 * Ease.rand(k + 3), Ease.back(Ease.at(since, 0, 0.13)) * (1 - Ease.at(since, 0.6, 0.9)), MOLTEN, 0.98, k + c.seed, 3)
			end
			d:sparks(c.to + Vector3.new(0, 4, 0), since, { n = 30, seed = c.seed, color = PALE, color2 = GLASS, speed = 36, spread = 0.8, gravity = 34, drag = 1.2, size = 0.7, long = 2, life = 1.3, mat = "glass", kind = "box" })
			d:light(c.to + Vector3.new(0, 6, 0), LIGHT, 44, 3 * gone)
		end,
		cues = {
			{ "hit", "sound", "puffCullet.inhale", after = -1.2 }, { "hit", "sound", "any.jump", after = -0.52 }, { "hit", "sound", "puffCullet.pop" }, { "hit", "sound", "any.slam" },
			{ "hit", "stop", 0.08 }, { "hit", "impact", 0.06 }, { "hit", "flash", 0.18 }, { "hit", "shake", 0.9 },
		},
	},
}
