--!strict
-- What Wide Net looks like: the net opens in the air, comes down round everybody, is pulled shut, and holds one old boot.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local ROPE, LEAD, BOOT = Color3.fromHex("F4E6C4"), Color3.fromHex("8FB6C9"), Color3.fromHex("7A4630")
local WATER, FOAM, GLOW = Color3.fromHex("1FA2FF"), Color3.fromHex("A6E6FF"), Color3.fromHex("8CF5E0")
local FLIGHT = 0.22

return {
	["netCaster.attack"] = {
		length = 2.3,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local since = t - c.hit
			if since < -FLIGHT or since > 1.3 then
				return
			end
			c.begin = c.begin or c.root
			local target = c.to + Vector3.new(0, 0.15, 0)
			-- where the net is, how wide it is open, how high its middle stands
			local wide, high, at, turn = a.radius, 0.7, target, 0
			local shut = Ease.at(since, 0.42, 0.72)
			if since < 0 then
				local x = 1 + since / FLIGHT
				local from = (c.begin * CFrame.new(1.2, 6.4, -2.4)).Position
				at = from:Lerp(target, x) + Vector3.new(0, 9 * x * (1 - x) + 1.6 * (1 - x), 0)
				wide = 0.8 + (a.radius * 1.06 - 0.8) * Ease.outCubic(x)
				high = 2.2 - 1.2 * x
				turn = (1 - x) * 5
			else
				-- it slaps the floor, then the rope pulls it together
				wide = a.radius * (1 - 0.86 * shut * shut)
				high = 0.7 + 0.5 * math.sin(since * 30) * (1 - Ease.at(since, 0, 0.3)) + 3.4 * shut
			end
			local gone = 1 - Ease.at(since, 0.86, 1.05)
			local mid = CFrame.new(at) * CFrame.Angles(0, turn, 0)
			local top = (mid * CFrame.new(0, high, 0)).Position
			local n = if d.low then 6 else 10
			local rim = {}
			for i = 1, n do
				local ang = i / n * 2 * math.pi
				rim[i] = (mid * CFrame.new(math.sin(ang) * wide, 0, math.cos(ang) * wide)).Position
			end
			if gone > 0 then
				for i = 1, n do
					local half = top:Lerp(rim[i], 0.55) + Vector3.new(0, high * 0.22, 0)
					d:path({ top, half, rim[i] }, 0.2, 0.2, ROPE, gone, gone, "smooth")
					d:ball(rim[i], 0.62 * gone, LEAD, 1, "metal")
				end
				d:ring(mid * CFrame.new(0, 0.05, 0), wide, 0.24, ROPE, gone)
				d:ring(mid * CFrame.new(0, high * 0.42, 0), wide * 0.68, 0.18, ROPE, gone)
				d:ring(mid * CFrame.new(0, high * 0.8, 0), wide * 0.34, 0.16, ROPE, gone)
			end
			if since > 0 then
				-- wet: a flat splash all round, and drops that jump through the holes
				local out = Ease.outCubic(math.min(1, since / 0.4))
				local fade = 1 - Ease.at(since, 0.1, 0.55)
				d:disc(CFrame.new(target), a.radius * (0.4 + 0.6 * out), WATER, 0.42 * (1 - Ease.at(since, 0.4, 1.1)), 360)
				d:ring(CFrame.new(target), a.radius * (0.6 + 0.6 * out), 0.8 * fade, FOAM, fade)
				for i = 1, if d.low then 4 else 9 do
					local lane = CFrame.new(target) * CFrame.Angles(0, i * 2.4, 0) * CFrame.new(0, 0, a.radius * (0.3 + 0.6 * ((i * 3) % 5) / 5))
					local y = math.min(1, since / 0.55)
					d:cone(lane, 0.42 * (1 - y), 2.6 * math.sin(math.pi * math.min(1, y * 1.6)) + 0.05, if i % 2 == 0 then FOAM else GLOW, 0.85 * (1 - y))
				end
				d:sparks(CFrame.new(target), since, { n = 9, seed = c.seed, color = FOAM, color2 = WATER, speed = 17, spread = 0.7, gravity = 34, size = 0.36, life = 0.7, kind = "ball" })
			end
			if since > 0.7 then
				-- the catch
				local y = (since - 0.7) / 0.6
				local home = target:Lerp((c.begin * CFrame.new(0.5, 4, -1.6)).Position, y) + Vector3.new(0, 14 * y * (1 - y) + 1.6 * (1 - y), 0)
				local tumble = CFrame.new(home) * CFrame.Angles(y * 11, 1, 0)
				d:box(tumble * CFrame.new(0, 0.3, 0.2), Vector3.new(0.5, 0.8, 0.5), BOOT, 1, "smooth")
				d:ball(tumble * CFrame.new(0, -0.15, -0.1), Vector3.new(0.52, 0.46, 0.95), BOOT, 1, "smooth")
				d:sparks(CFrame.new(target + Vector3.new(0, 1, 0)), since - 0.7, { n = 7, seed = c.seed + 3, color = FOAM, color2 = WATER, speed = 13, spread = 0.5, gravity = 30, size = 0.34, life = 0.6, kind = "ball" })
			end
		end,
		cues = { { 0.22, "sound", "netCaster.whirl" }, { 0.78, "sound", "netCaster.throw" }, { "hit", "sound", "netCaster.splash" }, { "hit", "shake", 0.22 }, { 1.42, "sound", "netCaster.pull" }, { 1.72, "sound", "netCaster.boot" } },
	},
}
