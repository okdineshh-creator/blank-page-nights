--!strict
-- What the Glacier Guard's Ice Slam looks like: the floor cracks under the maul and rows of ice run out from him in a circle.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Ease = Kit.Ease

local ICE, PALE, DEEP = Color3.fromHex("6FB4CC"), Color3.fromHex("A6D0DE"), Color3.fromHex("3C7FB8")
local SHARD = { { Color3.fromHex("1F4470"), DEEP, ICE }, { ICE, PALE, Color3.fromHex("F0F7FF") } }
local ROWS = 3

return {
	["glacierGuard.attack"] = {
		length = 3,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local since = t - c.hit
			local floor = c.root * CFrame.new(0, 0.1, 0)
			if since < 0 then
				-- frost is pulled in from all sides while the maul goes up
				local x = Ease.at(t, 0.3, c.hit)
				if x > 0 then
					for i = 0, if d.low then 0 else 2 do
						local f = (t * 1.3 + i / 3) % 1
						d:ring(floor, 1.5 + 9 * (1 - f), 0.5 * f, ICE, 0.5 * f * x)
					end
					d:light(c.from.Position, ICE, 12, 0.7 * x)
				end
				return
			end
			local radius = a.speed * since
			local cold = 1 - Ease.at(since, 1.1, 1.8)
			local wide = math.min(radius, a.range)
			if cold > 0 then
				d:disc(floor, wide, DEEP, 0.24 * cold)
				-- cracks from the place where the maul came down
				for i = 1, if d.low then 4 else 9 do
					local turn = i / 9 * 2 * math.pi + Ease.rand(i + c.seed)
					local long = math.min(radius, a.range * (0.5 + 0.45 * Ease.rand(i * 3)))
					d:zap((floor * CFrame.Angles(0, turn, 0) * CFrame.new(0, 0.02, -1.5)).Position, (floor * CFrame.Angles(0, turn, 0) * CFrame.new(0, 0.02, -1.5 - long)).Position, 0.2 * cold, PALE, 0.9 * cold, i + c.seed, 0.12)
				end
			end
			if radius < a.range + 2 then
				local fade = 1 - Ease.at(radius, a.range * 0.8, a.range + 2)
				Blow.swell(d, floor, radius, 2.6, "ice", fade, c.seed)
			end
			-- each row shoots up as the wave goes by, leans outward and sinks again
			for row = 1, ROWS do
				local out = a.range * (row - 0.35) / ROWS
				local mine = since - out / a.speed
				if mine > 0 and mine < 0.85 then
					local n = if d.low then 3 + row else 4 + row * 2
					local up = Ease.back(math.min(1, mine / 0.13)) * (1 - Ease.at(mine, 0.45, 0.85))
					for i = 1, n do
						local pick = Ease.rand(i * 7 + row * 31 + c.seed)
						local way = floor * CFrame.Angles(0, (i + 0.5 * (row % 2) + 0.3 * pick) / n * 2 * math.pi, 0)
						Blow.shards(d, (way * CFrame.new(0, -0.2, -out - 1.2 * pick)).Position, way.LookVector, 3 + 2.4 * pick, up, SHARD, 0.96, i + row, i % 2 + 1)
					end
				end
			end
			Blow.land(d, floor.Position + c.root.LookVector * 3, since, 8, "ice", c.seed)
			d:sparks(c.from.Position, since, { n = if d.low then 6 else 16, seed = c.seed, color = PALE, color2 = ICE, speed = 20, spread = 0.6, up = Vector3.new(0, 1, 0), gravity = 40, size = 0.34, long = 1.6, life = 0.8 })
			d:light((floor * CFrame.new(0, 3, 0)).Position, ICE, 26, math.max(0, 1 - since / 0.6))
		end,
		cues = { { 0.25, "sound", "glacierGuard.creak" }, { "hit", "sound", "glacierGuard.iceslam" }, { "hit", "shake", 0.6 }, { "hit", "stop", 0.05 }, { 1.74, "sound", "glacierGuard.creak" } },
	},
}
