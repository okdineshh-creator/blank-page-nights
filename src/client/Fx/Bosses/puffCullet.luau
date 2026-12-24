--!strict
-- Puff Cullet's three attacks: slow glass bubbles with fire inside, one long hot breath, and the clap that bursts his cheeks.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blaze = require(script.Parent.Parts.blaze)
local Blow = require(script.Parent.Parts.blow)
local Fire = Kit.Blaze
local Ease = Kit.Ease

local PALE, GLASS = Color3.fromHex("E8B48E"), Color3.fromHex("9A4038")
local LIGHT, FIRE, EMBER = Color3.fromHex("FFC469"), Color3.fromHex("E8601F"), Color3.fromHex("8E2A12")
local DRIFT = 1.15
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
					-- it bursts: fire rolls out, splinters stand in the floor, the stone stays hot
					Fire.blast(d, spot, since, 6.5)
					Blow.land(d, spot, since, 5.5, "fire", c.seed + i)
					Fire.char(d, spot, a.radius * out * 0.8, 0.9 * warm, i + c.seed, true)
					Blow.hoop(d, floor * CFrame.new(0, 0.6, 0), a.radius * (0.3 + 0.7 * out), 1.6 * fade, FLAME, fade, "soft")
					for k = 1, if d.low then 2 else 4 do
						local way = floor * CFrame.Angles(0, k * 1.57 + i, 0)
						Blow.shards(d, (way * CFrame.new(0, -0.2, -1.2)).Position, way.LookVector, 3 + (k % 2), Ease.back(Ease.at(since, 0, 0.12)) * (1 - Ease.at(since, 0.6, 0.9)), MOLTEN, 0.96, k + i, 2)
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
					-- fire runs outward, with a crown of glass splinters in it
					Fire.front(d, c.begin.Position, t, r, 5.4 * fade, fade, Fire.fireTone)
					Blow.swell(d, floor, r + 1, 2.6, "fire", fade, i)
					local n = if d.low then 7 else 14
					for k = 1, n do
						local way = floor * CFrame.Angles(0, k / n * 2 * math.pi + i * 0.15, 0)
						Blow.shards(d, (way * CFrame.new(0, -0.2, -r)).Position, way.LookVector, 3.4 + (k * 7 % 3), fade, MOLTEN, 0.96, k + i * 5, 2)
					end
				end
				if since > 0 and since < 1 then
					local gone = 1 - Ease.at(since, 0.04, 0.4)
					if i == 0 then
						Blow.land(d, c.begin.Position, since, 11, "fire", c.seed)
						-- the clap: both cheeks burst at once
						local head = c.begin * CFrame.new(0, 9.2, -1.2)
						for side = -1, 1, 2 do
							local at = head * CFrame.new(side * 2.8, 0, 0)
							Fire.blast(d, at.Position, since, 9)
							for k = 0, if d.low then 2 else 5 do
								-- tongues of fire and molten glass shoot out of him on both sides
								local out = at * CFrame.Angles(k * 1.05, 0, side * -1.57) * CFrame.Angles(0.8, 0, 0)
								local far = (out * CFrame.new(0, 3 + 9 * Ease.outCubic(math.min(1, since / 0.3)), 0)).Position
								local near = at.Position:Lerp(far, Ease.at(since, 0.1, 0.4))
								d:lick(near, near:Lerp(far, 0.33), near:Lerp(far, 0.66) + Vector3.new(0, 1, 0), far, 2.4 * gone, 0.2, FLAME, SPIT, gone, "soft")
							end
							d:sparks(at * CFrame.Angles(0, 0, side * -1.57), since, { n = 11, seed = c.seed + side, color = PALE, color2 = GLASS, speed = 30, spread = 0.7, gravity = 30, drag = 1.3, size = 0.55, long = 1.9, life = 1, mat = "glass", kind = "box" })
						end
						d:light(head.Position, LIGHT, 40, 3 * gone)
					else
						-- the landing: dust, and a dent in the floor
						Blow.land(d, c.begin.Position, since, 10, "stone", c.seed)
						Blow.crater(d, c.begin.Position, since, 7, 1.2, "fire", c.seed)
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
