--!strict
-- What Hot Shovel looks like: a slice of fire from right to left, and a shovelful of live coals after it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local FIRE, LIGHT, DEEP = Color3.fromHex("E8601F"), Color3.fromHex("FFC469"), Color3.fromHex("8E2A12")
local COAL, SMOKE = Color3.fromHex("2B2434"), Color3.fromHex("4E4650")
local SWEEP = 0.15

return {
	["stoker.attack"] = {
		length = 1.9,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local since = t - c.hit
			if since < 0 then
				-- the shovel heats up in the stove
				local heat = Ease.at(t, 0.15, c.hit - 0.15)
				d:light(c.from.Position, FIRE, 5 + 7 * heat, 1.4 * heat)
				for i = 1, if d.low then 2 else 5 do
					local age = (t * 2 + i * 0.23) % 1
					d:ball(c.from.Position + Vector3.new(math.sin(i * 2.4) * 0.5, age * 1.8, math.cos(i * 1.9) * 0.5), 0.26 * (1 - age), LIGHT, heat)
				end
				return
			end
			c.begin = c.begin or c.root
			local floor = c.begin * CFrame.new(0, 0.12, 0)
			local cut = Ease.outQuad(math.min(1, since / SWEEP))
			local fade = 1 - Ease.at(since, 0.1, 0.42)
			local arc = math.max(2, a.angle * cut)
			local turn = math.rad(-a.angle / 2 + arc / 2)
			if fade > 0 then
				local air = c.begin * CFrame.new(0, 1.7, 0) * CFrame.Angles(0, turn, 0)
				d:ring(air, a.range * 0.92, 0.9 * fade, LIGHT, fade, arc)
				d:ring(air * CFrame.new(0, -0.2, 0), a.range * 0.8, 2.6 * fade, FIRE, 0.75 * fade, arc * 0.96)
				d:ring(air * CFrame.new(0, -0.45, 0), a.range * 0.56, 2.2 * fade, DEEP, 0.4 * fade, arc * 0.86)
			end
			-- the ground stays hot for a moment
			local warm = 1 - Ease.at(since, 0.25, 0.8)
			d:ring(floor * CFrame.Angles(0, turn, 0), a.range * 0.7, a.range * 0.55, DEEP, 0.3 * warm, arc)
			local n = if d.low then 5 else 10
			for i = 1, n do
				local x = (i - 0.5) / n
				local s = since - x * SWEEP
				local reach = a.range * (0.5 + 0.5 * Ease.rand(c.seed + i))
				local lane = c.begin * CFrame.Angles(0, math.rad(a.angle * (x - 0.5)), 0)
				if s > 0 and s < 0.34 then
					local function place(at: number): Vector3
						local p = math.clamp(at / 0.34, 0, 1)
						return (lane * CFrame.new(0, 1.6 + 5.5 * p * (1 - p) - 1.3 * p, -2 - (reach - 2) * p)).Position
					end
					d:ball(place(s), 0.62, if i % 3 == 0 then COAL else FIRE, 1, if i % 3 == 0 then "smooth" else nil)
					d:path({ place(s), place(s - 0.04), place(s - 0.09) }, 0.42, 0.05, LIGHT, 0.8, 0)
				elseif s >= 0.34 and s < 0.9 then
					local y = (s - 0.34) / 0.56
					local spot = lane * CFrame.new(0, 0.1, -reach)
					d:ring(spot, 0.5 + 1.1 * Ease.outCubic(y), 0.3 * (1 - y), FIRE, 1 - y)
					d:cone(spot * CFrame.new(0, 0, 0), 0.42 * (1 - y), 1.5 * math.sin(math.pi * math.min(1, y * 1.6)) + 0.05, if i % 2 == 0 then LIGHT else FIRE, 0.9 * (1 - y))
				end
			end
			d:sparks(c.begin * CFrame.new(0, 1.4, -a.range * 0.45), since, { n = 12, seed = c.seed, color = LIGHT, color2 = FIRE, speed = 17, spread = 0.7, gravity = 22, drag = 2, size = 0.24, long = 1.6, life = 0.8 })
			for i = 1, if d.low then 1 else 3 do
				local y = Ease.at(since, 0.1, 1)
				d:ball((c.begin * CFrame.Angles(0, (i - 2) * 0.5, 0) * CFrame.new(0, 1 + 3 * y, -a.range * 0.55)).Position, 1.2 + 1.8 * y, SMOKE, 0.34 * (1 - y), "smooth")
			end
			d:light((c.begin * CFrame.new(0, 2, -5)).Position, FIRE, 18, 2 * fade)
		end,
		cues = { { 0.24, "sound", "stoker.dig" }, { "hit", "sound", "stoker.swing" }, { "hit", "flash", 0.1 }, { "hit", "shake", 0.2 } },
	},
}
