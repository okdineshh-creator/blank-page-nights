--!strict
-- What the Aurora Caster's Cold Light looks like: he paints a stroke in the sky, and the northern light falls out of it and freezes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Ease = Kit.Ease

local GREEN, TEAL, VIOLET = Color3.fromHex("5FD8A0"), Color3.fromHex("56C8E8"), Color3.fromHex("8E6BE8")
local ICE, PALE = Color3.fromHex("6FB4CC"), Color3.fromHex("A6D0DE")
local GLOWS = { { GREEN, PALE }, { TEAL, PALE }, { VIOLET, PALE } } -- the colours a stroke can have
local FALLS = { { VIOLET, TEAL, GREEN }, { GREEN, TEAL, PALE }, { TEAL, VIOLET, PALE } } -- each curtain, from the sky down
local HANG = { 0, 0.5, 0.95 }
local SHARD = { { Color3.fromHex("1F3F70"), TEAL, GREEN }, { ICE, PALE, Color3.fromHex("F0F7FF") } }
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
					local glow = GLOWS[i % 3 + 1]
					Blow.arc(d, sky, a.radius * 0.8, 0, 6 * x, 1.7 * fade, glow, 0.9 * fade, "soft")
					Blow.arc(d, sky * CFrame.new(0, 0.3, 0), a.radius * 0.8 + 0.3, 0, 6 * x, 0.3 * fade, glow, fade, "hard")
				end
				if since >= 0 and since < 1.5 then
					local drop = Ease.outQuad(math.min(1, since / 0.1))
					local fade = 1 - Ease.at(since, 0.22, 0.75)
					if fade > 0 then
						-- the curtain: a few soft ribbons that sway while they fall, bright where they touch the floor
						for k = 1, if d.low then 3 else 5 do
							local turn = k * 1.257 + i
							local foot = (floor * CFrame.new(math.cos(turn) * a.radius * 0.6, SKY * (1 - drop) + 0.2, math.sin(turn) * a.radius * 0.6)).Position
							local top = (floor * CFrame.new(math.cos(turn + 0.5) * a.radius * 0.8, SKY, math.sin(turn + 0.5) * a.radius * 0.8)).Position
							local sway = Vector3.new(math.sin(t * 6 + k), 0, math.cos(t * 5 + k)) * 1.3
							d:lick(top, top:Lerp(foot, 0.33) + sway, top:Lerp(foot, 0.66) - sway, foot, 0.7 * fade, 1.9 * fade, FALLS[(k + i) % 3 + 1], HANG, 0.85 * fade, "soft")
						end
						d:light((floor * CFrame.new(0, 3, 0)).Position, TEAL, 16, 0.9 * fade)
					end
					Blow.land(d, spot, since, 5, "ice", c.seed + i)
					-- where it lands it freezes
					local cold = 1 - Ease.at(since, 1, 1.5)
					d:disc(floor * CFrame.new(0, 0.08, 0), a.radius * drop, ICE, 0.3 * cold)
					Blow.hoop(d, floor * CFrame.new(0, 0.3, 0), a.radius * Ease.outCubic(math.min(1, since / 0.25)), 0.4 * cold, GLOWS[2], 0.8 * cold, "soft")
					for k = 1, if d.low then 2 else 4 do
						local way = floor * CFrame.Angles(0, k * 1.571 + i, 0)
						Blow.shards(d, (way * CFrame.new(0, -0.2, -a.radius * 0.45)).Position, way.LookVector, 2.6 + 1.6 * Ease.rand(k * 3 + i), Ease.back(Ease.at(since, 0.05, 0.2)) * cold, SHARD, 0.96, k + i, 2)
					end
				end
			end
		end,
		cues = { { 0.3, "sound", "auroraCaster.chime" }, { "hit", "sound", "auroraCaster.aurora" }, { "each", "sound", "auroraCaster.freeze" }, { "each", "shake", 0.16 } },
	},
}
