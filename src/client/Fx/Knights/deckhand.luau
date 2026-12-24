--!strict
-- What Hook Swing looks like: the hook drags a curl of sea water round from right to left, and the curl breaks.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local WATER, SPRAY, FOAM, DEEP = Color3.fromHex("1FA2FF"), Color3.fromHex("8FDCFF"), Color3.fromHex("E4FAFF"), Color3.fromHex("0B4A9E")

return {
	["deckhand.attack"] = {
		length = 2.2,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local since = t - c.hit
			if since < 0 then
				-- water flies off the hook while it goes round
				local spin = Ease.at(t, 0.2, 0.35)
				for i = 1, if d.low then 3 else 7 do
					local age = (t * 3 + i * 0.143) % 1
					local out = (c.from.Position - c.root.Position) * Vector3.new(1, 0, 1)
					d:ball(c.from.Position + out * 0.25 * age - Vector3.new(0, 3 * age * age, 0), 0.34 * (1 - age), if i % 2 == 0 then FOAM else WATER, spin * (1 - age))
				end
				return
			end
			c.begin = c.begin or c.root
			local floor = c.begin * CFrame.new(0, 0.12, 0)
			local x = math.min(1, since / a.time)
			local head = -a.angle / 2 + a.angle * x
			local fade = 1 - Ease.at(since, a.time, a.time + 0.3)
			local arc = math.max(2, math.min(a.angle * x, 95) * (0.4 + 0.6 * fade))
			local back = CFrame.Angles(0, math.rad(head - arc / 2), 0)
			if fade > 0 then
				-- the curl: a low deep body, a bright face and a foam lip over it
				d:wall(floor * back, a.range * 0.9, 1.5 * fade, WATER, 0.7 * fade, arc, 0.9)
				d:ring(floor * back * CFrame.new(0, 1.7 * fade, 0), a.range * 0.94, 0.7 * fade, FOAM, fade, arc)
				d:ring(floor * back * CFrame.new(0, 0.7, 0), a.range * 0.68, 2 * fade, WATER, 0.5 * fade, arc * 0.8)
				d:ring(floor * back, a.range * 0.6, a.range * 0.5, DEEP, 0.3 * fade, arc * 0.7)
				local tip = floor * CFrame.Angles(0, math.rad(head), 0) * CFrame.new(0, 1.3, -a.range * 0.9)
				for k = 1, if d.low then 2 else 5 do
					d:ball(tip * CFrame.new(math.sin(k * 2.1 + t * 20) * 0.7, math.cos(k * 1.7 + t * 16) * 0.7, k * 0.3 - 0.8), (1.5 - k * 0.14) * fade, if k % 2 == 0 then FOAM else WATER, 0.85 * fade, if k % 2 == 0 then "smooth" else nil)
				end
				d:sparks(tip * CFrame.Angles(0, 0, math.pi / 2.6), (t * 4) % 1 * 0.5, { n = 5, seed = c.seed, color = FOAM, color2 = WATER, speed = 14, spread = 0.5, gravity = 30, size = 0.4, life = 0.5, kind = "ball" })
			end
			-- where the curl has passed it breaks, drop by drop
			local n = if d.low then 6 else 13
			for i = 1, n do
				local at = (i - 0.5) / n
				local s = since - at * a.time - 0.05
				if s > 0 and s < 0.7 then
					local lane = floor * CFrame.Angles(0, math.rad(a.angle * (at - 0.5)), 0)
					local far = a.range * (0.62 + 0.4 * Ease.rand(c.seed + i))
					local y = s / 0.7
					d:cone(lane * CFrame.new(0, 0, -far), 0.6 * (1 - y), 3.4 * math.sin(math.pi * math.min(1, y * 1.7)) + 0.05, if i % 2 == 0 then SPRAY else WATER, 0.9 * (1 - y))
					d:ring(lane * CFrame.new(0, 0.04, -far), 0.4 + 1.5 * Ease.outCubic(y), 0.24 * (1 - y), FOAM, 1 - y)
				end
			end
		end,
		cues = { { 0.24, "sound", "deckhand.whirl" }, { "hit", "sound", "deckhand.splash" }, { "hit", "shake", 0.2 } },
	},
}
