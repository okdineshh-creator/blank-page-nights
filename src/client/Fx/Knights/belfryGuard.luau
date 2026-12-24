--!strict
-- What the Belfry Guard's Bell Slam looks like: the tower comes down, the floor cracks, one thick ring rolls out.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local GOLD, PALE, TEAL = Color3.fromHex("F5C542"), Color3.fromHex("FFF0B3"), Color3.fromHex("2F7F86")

return {
	["belfryGuard.attack"] = {
		length = 2.3,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local spot = c.root * CFrame.new(0, 0, -5.4)
			local since = t - c.hit
			if since < 0 then
				-- a shadow where the roof will land
				local x = Ease.at(t, 0.6, c.hit)
				d:disc(spot * CFrame.new(0, 0.07, 0), 1 + 1.4 * x, Color3.fromHex("14121A"), 0.4 * x)
				local fall = Ease.at(since, -0.14, 0)
				if fall > 0 then
					for i = -1, 1 do
						d:beam((c.root * CFrame.new(i * 0.9, 9, 0.5)).Position, (spot * CFrame.new(i * 0.9, 9 - 8 * fall, 0)).Position, 0.14, PALE, 0.7 * fall)
					end
				end
				return
			end
			local r = since * a.speed
			if r < a.range + 1 then
				local k = math.clamp((a.range + 1.5 - r) / 5, 0, 1)
				local ground = c.root * CFrame.new(0, 0.12, 0)
				d:ring(ground, r, 1, PALE, k)
				d:ring(ground, r - 1.5, 0.4, GOLD, 0.8 * k)
				d:wall(c.root, r, 2.4 * k, GOLD, 0.38 * k, 360, 0.25)
			end
			local x = math.min(1, since / 0.5)
			d:ring(spot * CFrame.new(0, 0.14, 0), 2 + 5 * Ease.outQuad(x), 0.9 * (1 - x) + 0.03, PALE, 1 - x)
			for i = 1, if d.low then 3 else 6 do
				local turn = i / 6 * 2 * math.pi + c.seed
				local far = (3 + 3 * Ease.rand(c.seed + i)) * Ease.outQuint(math.min(1, since / 0.2))
				d:zap((spot * CFrame.new(0, 0.14, 0)).Position, (spot * CFrame.new(math.cos(turn) * far, 0.14, math.sin(turn) * far)).Position, 0.26, GOLD, 1 - Ease.at(since, 0.35, 0.8), c.seed + i, 0.12)
			end
			-- tiles jump off the roof
			d:sparks(spot * CFrame.new(0, 1, 0), since, { n = 10, seed = c.seed, color = TEAL, color2 = TEAL, speed = 15, spread = 0.8, gravity = 44, size = 0.5, life = 0.75, mat = "smooth" })
			d:sparks(spot * CFrame.new(0, 0.4, 0), since, { n = 12, seed = c.seed + 4, color = GOLD, color2 = PALE, speed = 20, spread = 0.8, gravity = 50, size = 0.4, long = 2.6, life = 0.5 })
			d:light((spot * CFrame.new(0, 2, 0)).Position, GOLD, 24, 2.4 * (1 - x))
		end,
		cues = { { 0.3, "sound", "belfryGuard.heave" }, { 0.8, "sound", "belfryGuard.clang" }, { "hit", "sound", "belfryGuard.crash" }, { "hit", "shake", 0.45 } },
	},
}
