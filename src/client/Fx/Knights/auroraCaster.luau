--!strict
-- What the Aurora Caster's Cold Light looks like: he paints a stroke in the sky, and the northern light falls out of it and freezes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local GREEN, TEAL, VIOLET = Color3.fromHex("5FD8A0"), Color3.fromHex("56C8E8"), Color3.fromHex("8E6BE8")
local ICE, PALE = Color3.fromHex("8FDCFF"), Color3.fromHex("C9F1FF")
local LIGHTS = { GREEN, TEAL, VIOLET, TEAL }
local SKY = 13 -- how high the stroke is
local PAINT = 0.55 -- seconds a stroke takes

return {
	["auroraCaster.attack"] = {
		length = 3.4,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			for i, spot in c.spots do
				local since = t - c.hit - (i - 1) * a.gap
				local floor = CFrame.new(spot) * CFrame.Angles(0, i * 1.9 + c.seed, 0)
				local sky = floor * CFrame.new(0, SKY, 0)
				if since > -PAINT and since < 0.3 then
					-- the stroke: it gets longer behind a bright wet tip
					local x = math.min(1, 1 + since / PAINT)
					local fade = 1 - Ease.at(since, 0, 0.3)
					d:ring(sky * CFrame.Angles(0, math.pi * x, 0), a.radius * 0.8, 0.9, LIGHTS[1 + i % 3], 0.75 * fade, 350 * x)
					d:ring(sky * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, math.pi * x, 0), a.radius * 0.8 + 0.5, 0.16, PALE, 0.9 * fade, 350 * x)
					d:ball(sky * CFrame.Angles(0, 2 * math.pi * x, 0) * CFrame.new(0, 0, -a.radius * 0.8), 0.7 * fade, PALE, fade)
				end
				if since >= 0 and since < 1.5 then
					local drop = Ease.outQuad(math.min(1, since / 0.1))
					local fade = 1 - Ease.at(since, 0.22, 0.75)
					local n = if d.low then 5 else 12
					if fade > 0 then
						-- the curtain, green at one end and violet at the other
						for k = 1, n do
							local wave = math.sin(k * 1.7 + t * 5)
							local top = SKY * (1 - Ease.at(since, 0.2, 0.7) * (0.5 + 0.4 * Ease.rand(k)))
							local low = SKY * (1 - drop)
							local at = floor * CFrame.Angles(0, k / n * 2 * math.pi + 0.1 * wave, 0) * CFrame.new(0, 0, -a.radius * (0.74 + 0.12 * wave)) * CFrame.Angles(0, 0.4 * wave, 0)
							if top > low then
								d:box(at * CFrame.new(0, (top + low) / 2, 0), Vector3.new(4.9 * a.radius / n, top - low, 0.05), LIGHTS[1 + k % 4], 0.34 * fade)
								d:box(at * CFrame.new(0, low + 0.3, 0), Vector3.new(4.9 * a.radius / n, 0.6, 0.08), PALE, 0.6 * fade)
							end
						end
						d:light((floor * CFrame.new(0, 3, 0)).Position, LIGHTS[1 + i % 3], 16, 0.9 * fade)
					end
					-- where it lands it freezes
					local cold = 1 - Ease.at(since, 1, 1.5)
					d:disc(floor * CFrame.new(0, 0.08, 0), a.radius * drop, ICE, 0.3 * cold)
					d:ring(floor * CFrame.new(0, 0.12, 0), a.radius * Ease.outCubic(math.min(1, since / 0.25)), 0.2, PALE, 0.8 * cold)
					for k = 1, if d.low then 3 else 6 do
						local turn = k * 2.4 + i
						local out = a.radius * (0.2 + 0.6 * Ease.rand(k + i * 7))
						local tall = (1 + 1.7 * Ease.rand(k * 3 + i)) * Ease.back(Ease.at(since, 0.05 + 0.02 * k, 0.2 + 0.02 * k)) * cold
						d:cone(floor * CFrame.new(math.cos(turn) * out, 0, math.sin(turn) * out) * CFrame.Angles(0, -turn, -0.24), 0.42 * math.min(1, tall), tall, if k % 3 == 0 then VIOLET elseif k % 3 == 1 then ICE else TEAL, 0.85 * cold)
					end
				end
			end
		end,
		cues = { { 0.3, "sound", "auroraCaster.chime" }, { "hit", "sound", "auroraCaster.aurora" }, { "each", "sound", "auroraCaster.freeze" }, { "each", "shake", 0.16 } },
	},
}
