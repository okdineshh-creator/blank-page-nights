--!strict
-- What the Belfry Guard's Bell Slam looks like: the tower comes down, the floor cracks, one thick ring rolls out.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Ease = Kit.Ease

local GOLD, PALE, TEAL = Color3.fromHex("F5C542"), Color3.fromHex("E6CB84"), Color3.fromHex("2F7F86")
local FALL, GROW = { Color3.fromHex("8A5A12"), PALE }, { 0, 0.9 }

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
					local top, foot = (c.root * CFrame.new(0, 10, 0.5)).Position, (spot * CFrame.new(0, 9 - 8 * fall, 0)).Position
					d:lick(top, top:Lerp(foot, 0.33), top:Lerp(foot, 0.66), foot, 0.4, 3.6, FALL, GROW, 0.8 * fall, "soft")
				end
				return
			end
			local r = since * a.speed
			if r < a.range + 1 then
				local k = math.clamp((a.range + 1.5 - r) / 5, 0, 1)
				Blow.swell(d, c.root, r, 3.2, "bell", k, c.seed)
			end
			local x = math.min(1, since / 0.5)
			Blow.land(d, spot.Position, since, 8, "bell", c.seed)
			Blow.crater(d, spot.Position, since, 4.2, 0.9, "bell", c.seed)
			-- tiles jump off the roof
			d:sparks(spot * CFrame.new(0, 1, 0), since, { n = 10, seed = c.seed, color = TEAL, color2 = TEAL, speed = 15, spread = 0.8, gravity = 44, size = 0.5, life = 0.75, mat = "smooth" })
			d:sparks(spot * CFrame.new(0, 0.4, 0), since, { n = 12, seed = c.seed + 4, color = GOLD, color2 = PALE, speed = 20, spread = 0.8, gravity = 50, size = 0.4, long = 2.6, life = 0.5 })
			d:light((spot * CFrame.new(0, 2, 0)).Position, GOLD, 24, 2.4 * (1 - x))
		end,
		cues = { { 0.3, "sound", "belfryGuard.heave" }, { 0.8, "sound", "belfryGuard.clang" }, { "hit", "sound", "belfryGuard.crash" }, { "hit", "shake", 0.45 } },
	},
}
