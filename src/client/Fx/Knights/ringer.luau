--!strict
-- What the Ringer's Hand Bell looks like: a ghost bell of sound hangs over the spot, drops with him and bursts.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Ease = Kit.Ease

local GOLD, PALE, BRONZE = Color3.fromHex("F5C542"), Color3.fromHex("E6CB84"), Color3.fromHex("8A5A12")
local HUM = { BRONZE, GOLD }

-- the outline of a bell, from the mouth up: { height, width }, both parts of the attack's radius
local BELL = { { 0, 1 }, { 0.16, 0.84 }, { 0.42, 0.66 }, { 0.68, 0.56 }, { 0.9, 0.4 }, { 1, 0.14 } }

local function ghost(d: any, at: CFrame, size: number, thick: number, alpha: number)
	for i, step in BELL do
		if not d.low or i % 2 == 1 then
			d:ring(at * CFrame.new(0, step[1] * size, 0), step[2] * size, thick * (if i == 1 then 2 else 1), if i % 2 == 1 then PALE else GOLD, alpha)
		end
	end
end

return {
	["ringer.attack"] = {
		length = 2,
		draw = function(d: any, t: number, c: any)
			local size = c.attack.radius
			local floor = CFrame.new(c.to + Vector3.new(0, 0.12, 0))
			local since = t - c.hit
			if since < 0 then
				-- sound runs up the bell while it turns overhead
				local x = Ease.at(t, 0.3, c.hit)
				if x > 0 then
					local k = (t * 3.4) % 1
					d:ring(c.from, 0.4 + 1.5 * (1 - k), 0.1, PALE, k * x)
					ghost(d, floor * CFrame.new(0, 7 * (1 - Ease.inCubic(Ease.at(since, -0.34, 0))), 0) * CFrame.Angles(0, t * 3, 0), size * (0.5 + 0.5 * x), 0.07, 0.45 * x)
				end
				return
			end
			-- the ghost bell bursts outward
			local x = math.min(1, since / 0.5)
			local gone = 1 - x
			ghost(d, floor, size * (1 + 0.22 * Ease.outCubic(x)), 0.34 * gone + 0.02, gone)
			Blow.land(d, c.to, since, 7, "bell", c.seed)
			Blow.hoop(d, floor * CFrame.new(0, 0.8, 0), size * (0.3 + 0.7 * Ease.outQuint(math.min(1, since / 0.16))), 2.2 * gone, HUM, gone, "soft")
			d:disc(floor, size * 0.95, GOLD, 0.3 * gone * gone)
			-- ripples run to the edge of the ring and stop there
			for i = 0, 2 do
				local y = (since - i * 0.11) / 0.42
				if y > 0 and y < 1 then
					d:ring(floor, size * Ease.outQuad(y), 0.5 * (1 - y) + 0.05, if i == 1 then GOLD else PALE, 1 - y)
				end
			end
			-- spikes of sound along the floor, and the floor cracks between them
			local n = if d.low then 5 else 10
			local reach = Ease.outQuint(math.min(1, since / 0.14))
			for i = 1, n do
				local lane = floor * CFrame.Angles(0, (i / n) * 2 * math.pi + c.seed, 0)
				local far = size * (0.7 + 0.34 * Ease.rand(c.seed + i)) * reach
				if i % 2 == 0 then
					d:path({ (lane * CFrame.new(0, 0.1, -size * 0.2)).Position, (lane * CFrame.new(0, 0.3, -far * 0.6)).Position, (lane * CFrame.new(0, 0.5 + x, -far)).Position }, 0.5 * gone, 0.03, PALE, gone, gone)
				else
					d:zap((lane * CFrame.new(0, 0, -0.4)).Position, (lane * CFrame.new(0, 0, -far)).Position, 0.24, BRONZE, 1 - Ease.at(since, 0.4, 0.9), c.seed + i, 0.14)
				end
			end
			d:sparks(floor * CFrame.new(0, 0.4, 0), since, { n = 14, seed = c.seed, color = PALE, color2 = GOLD, speed = 19, spread = 0.7, gravity = 46, size = 0.34, long = 2.6, life = 0.55 })
			d:light(floor.Position + Vector3.new(0, 2, 0), GOLD, 16, 1.6 * gone)
		end,
		cues = { { 0.3, "sound", "ringer.whirl" }, { "hit", "sound", "ringer.toll" }, { "hit", "shake", 0.25 } },
	},
}
